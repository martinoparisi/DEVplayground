import Darwin
import Foundation

struct ProcessSpec: Sendable {
    var executable: String
    var arguments: [String]
    var environment: [String: String]
    var directory: String
    var stdin: String = ""
    var input: InputChannel? = nil
}

struct ProcessLimits: Sendable {
    var wallSeconds: Double
    var memoryBytes: UInt64?
    var outputBytes: Int
}

struct ProcessOutcome: Sendable, Equatable {
    enum Termination: Sendable, Equatable {
        case exited(Int32)
        case signaled(Int32)
        case timedOut
        case memoryLimit
        case outputLimit
        case cancelled
    }

    var termination: Termination
    var stdout: String
    var stderr: String
    var duration: TimeInterval
    var peakMemoryBytes: UInt64
}

enum ProcessRunnerError: Error, CustomStringConvertible {
    case spawnFailed(String, Int32)
    var description: String {
        switch self {
        case .spawnFailed(let exe, let code): String(localized: "Could not launch \(exe): \(String(cString: strerror(code)))")
        }
    }
}

/// Spawns a child in its own process group (so the whole tree can be killed), streams its output,
/// and enforces wall-clock, memory and output limits.
enum ProcessRunner {
    static func run(
        _ spec: ProcessSpec,
        limits: ProcessLimits,
        onOutput: (@Sendable (OutputEvent) -> Void)? = nil
    ) async throws -> ProcessOutcome {
        let supervisor = ProcessSupervisor(spec: spec, limits: limits, onOutput: onOutput)
        try supervisor.launch()
        return await withTaskCancellationHandler {
            await withCheckedContinuation { continuation in
                supervisor.wait(continuation)
            }
        } onCancel: {
            supervisor.terminate(.cancelled)
        }
    }
}

private final class ProcessSupervisor: @unchecked Sendable {
    private let spec: ProcessSpec
    private let limits: ProcessLimits
    private let onOutput: (@Sendable (OutputEvent) -> Void)?
    // All mutable state below is only touched on `queue`.
    private let queue = DispatchQueue(label: "devplayground.process")
    private var pid: pid_t = 0
    private var stdoutData = Data()
    private var stderrData = Data()
    private var pendingOut = Data()
    private var pendingErr = Data()
    private var totalBytes = 0
    private var forced: ProcessOutcome.Termination?
    private var exitStatus: Int32?
    private var openStreams = 2
    private var continuation: CheckedContinuation<ProcessOutcome, Never>?
    private var finished = false
    private var readSources: [DispatchSourceRead] = []
    private var watchdog: DispatchSourceTimer?
    private var peak: UInt64 = 0
    private var started = Date()
    private var ended: Date?

    init(spec: ProcessSpec, limits: ProcessLimits, onOutput: (@Sendable (OutputEvent) -> Void)?) {
        self.spec = spec
        self.limits = limits
        self.onOutput = onOutput
    }

    func launch() throws {
        var inPipe: [Int32] = [0, 0], outPipe: [Int32] = [0, 0], errPipe: [Int32] = [0, 0]
        guard pipe(&inPipe) == 0, pipe(&outPipe) == 0, pipe(&errPipe) == 0 else {
            throw ProcessRunnerError.spawnFailed(spec.executable, errno)
        }

        var actions: posix_spawn_file_actions_t?
        posix_spawn_file_actions_init(&actions)
        defer { posix_spawn_file_actions_destroy(&actions) }
        posix_spawn_file_actions_adddup2(&actions, inPipe[0], 0)
        posix_spawn_file_actions_adddup2(&actions, outPipe[1], 1)
        posix_spawn_file_actions_adddup2(&actions, errPipe[1], 2)
        posix_spawn_file_actions_addchdir_np(&actions, spec.directory)

        var attributes: posix_spawnattr_t?
        posix_spawnattr_init(&attributes)
        defer { posix_spawnattr_destroy(&attributes) }
        posix_spawnattr_setflags(&attributes, Int16(POSIX_SPAWN_SETPGROUP | POSIX_SPAWN_CLOEXEC_DEFAULT | POSIX_SPAWN_SETSIGDEF | POSIX_SPAWN_SETSIGMASK))
        posix_spawnattr_setpgroup(&attributes, 0)
        var allSignals = sigset_t(), noSignals = sigset_t()
        sigfillset(&allSignals); sigemptyset(&noSignals)
        posix_spawnattr_setsigdefault(&attributes, &allSignals)
        posix_spawnattr_setsigmask(&attributes, &noSignals)

        let argv = ([spec.executable] + spec.arguments).map { strdup($0) } + [nil]
        let envp = spec.environment.map { strdup("\($0.key)=\($0.value)") } + [nil]
        defer { argv.forEach { free($0) }; envp.forEach { free($0) } }

        started = Date()
        let rc = posix_spawn(&pid, spec.executable, &actions, &attributes, argv, envp)
        close(inPipe[0]); close(outPipe[1]); close(errPipe[1])
        guard rc == 0 else {
            close(inPipe[1]); close(outPipe[0]); close(errPipe[0])
            throw ProcessRunnerError.spawnFailed(spec.executable, rc)
        }

        // Writing to a pipe whose reader exited must not raise SIGPIPE in the app.
        _ = fcntl(inPipe[1], F_SETNOSIGPIPE, 1)
        let stdinFD = inPipe[1]
        let initialInput = spec.stdin
        if let channel = spec.input {
            if !initialInput.isEmpty { channel.send(initialInput) }
            channel.attach(stdinFD)
        } else {
            DispatchQueue.global(qos: .userInitiated).async {
                let bytes = Array(initialInput.utf8)
                var offset = 0
                while offset < bytes.count {
                    let n = bytes.withUnsafeBytes { write(stdinFD, $0.baseAddress! + offset, $0.count - offset) }
                    if n <= 0 { break }
                    offset += n
                }
                close(stdinFD)
            }
        }

        queue.sync {
            readSources = [makeReader(outPipe[0], isStdout: true), makeReader(errPipe[0], isStdout: false)]
            startWatchdog()
        }

        let child = pid
        Thread.detachNewThread { [self] in
            var status: Int32 = 0
            while waitpid(child, &status, 0) == -1 && errno == EINTR {}
            let exitStatus = status
            queue.async { self.processExited(exitStatus) }
        }
    }

    func wait(_ continuation: CheckedContinuation<ProcessOutcome, Never>) {
        queue.async {
            if self.finished { continuation.resume(returning: self.outcome()) } else { self.continuation = continuation }
        }
    }

    func terminate(_ reason: ProcessOutcome.Termination) {
        queue.async { self.kill(reason) }
    }

    // MARK: - Queue-confined

    private func kill(_ reason: ProcessOutcome.Termination) {
        guard pid > 0, exitStatus == nil else { return }
        if forced == nil { forced = reason }
        Darwin.kill(-pid, SIGKILL)
        Darwin.kill(pid, SIGKILL)
    }

    private func makeReader(_ fd: Int32, isStdout: Bool) -> DispatchSourceRead {
        _ = fcntl(fd, F_SETFL, fcntl(fd, F_GETFL) | O_NONBLOCK)
        let source = DispatchSource.makeReadSource(fileDescriptor: fd, queue: queue)
        source.setEventHandler { [self] in
            var buffer = [UInt8](repeating: 0, count: 65_536)
            let n = read(fd, &buffer, buffer.count)
            if n > 0 {
                self.received(Data(buffer[0..<n]), isStdout: isStdout)
            } else if n == 0 || (errno != EAGAIN && errno != EINTR) {
                source.cancel()
            }
        }
        source.setCancelHandler { [self] in
            close(fd)
            self.openStreams -= 1
            self.finishIfDone()
        }
        source.resume()
        return source
    }

    private func received(_ chunk: Data, isStdout: Bool) {
        var data = chunk
        let remaining = limits.outputBytes - totalBytes
        if data.count > remaining {
            data = data.prefix(max(0, remaining))
            kill(.outputLimit)
        }
        totalBytes += data.count
        if isStdout { stdoutData.append(data) } else { stderrData.append(data) }
        guard let onOutput, !data.isEmpty else { return }
        if isStdout {
            pendingOut.append(data)
            let text = UTF8Splitter.takeValidPrefix(&pendingOut)
            if !text.isEmpty { onOutput(.stdout(text)) }
        } else {
            pendingErr.append(data)
            let text = UTF8Splitter.takeValidPrefix(&pendingErr)
            if !text.isEmpty { onOutput(.stderr(text)) }
        }
    }

    private func startWatchdog() {
        let timer = DispatchSource.makeTimerSource(queue: queue)
        timer.schedule(deadline: .now() + 0.1, repeating: 0.2)
        timer.setEventHandler { [self] in
            guard self.exitStatus == nil else { return }
            if Date().timeIntervalSince(self.started) > self.limits.wallSeconds {
                self.kill(.timedOut)
                return
            }
            let footprint = ProcessGroupMemory.footprint(ofGroup: self.pid)
            self.peak = max(self.peak, footprint)
            if let max = self.limits.memoryBytes, footprint > max { self.kill(.memoryLimit) }
        }
        timer.resume()
        watchdog = timer
    }

    private func processExited(_ status: Int32) {
        exitStatus = status
        ended = Date()
        watchdog?.cancel()
        // Grandchildren may still hold the pipes open; reap the group and stop reading shortly after.
        Darwin.kill(-pid, SIGKILL)
        queue.asyncAfter(deadline: .now() + 0.3) { [self] in
            readSources.forEach { if !$0.isCancelled { $0.cancel() } }
        }
        finishIfDone()
    }

    private func finishIfDone() {
        guard !finished, exitStatus != nil, openStreams == 0 else { return }
        finished = true
        if let continuation {
            continuation.resume(returning: outcome())
            self.continuation = nil
        }
        spec.input?.detach()
    }

    private func outcome() -> ProcessOutcome {
        let status = exitStatus ?? 0
        let termination: ProcessOutcome.Termination
        if let forced {
            termination = forced
        } else if status & 0x7f == 0 {
            termination = .exited((status >> 8) & 0xff)
        } else {
            termination = .signaled(status & 0x7f)
        }
        return ProcessOutcome(
            termination: termination,
            stdout: String(decoding: stdoutData, as: UTF8.self),
            stderr: String(decoding: stderrData, as: UTF8.self),
            duration: (ended ?? Date()).timeIntervalSince(started),
            peakMemoryBytes: peak
        )
    }
}

enum UTF8Splitter {
    /// Removes and returns the longest prefix of `data` that does not end inside a multi-byte sequence.
    static func takeValidPrefix(_ data: inout Data) -> String {
        var cut = data.count
        let bytes = [UInt8](data.suffix(3))
        for back in 1...max(1, bytes.count) where back <= bytes.count {
            let byte = bytes[bytes.count - back]
            if byte & 0xC0 == 0x80 { continue }
            let length = byte >= 0xF0 ? 4 : byte >= 0xE0 ? 3 : byte >= 0xC0 ? 2 : 1
            if length > back { cut = data.count - back }
            break
        }
        let prefix = data.prefix(cut)
        data = Data(data.dropFirst(cut))
        return String(decoding: prefix, as: UTF8.self)
    }
}

enum ProcessGroupMemory {
    /// Sum of physical footprints of every process in the group.
    static func footprint(ofGroup pgid: pid_t) -> UInt64 {
        var pids = [pid_t](repeating: 0, count: 256)
        let bytes = proc_listpids(UInt32(PROC_PGRP_ONLY), UInt32(pgid), &pids, Int32(pids.count * MemoryLayout<pid_t>.size))
        guard bytes > 0 else { return 0 }
        let count = Int(bytes) / MemoryLayout<pid_t>.size
        return pids.prefix(count).reduce(0) { total, pid in
            guard pid > 0 else { return total }
            var info = rusage_info_v4()
            let rc = withUnsafeMutablePointer(to: &info) {
                $0.withMemoryRebound(to: rusage_info_t?.self, capacity: 1) { proc_pid_rusage(pid, RUSAGE_INFO_V4, $0) }
            }
            return rc == 0 ? total + info.ri_phys_footprint : total
        }
    }
}
