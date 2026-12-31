import Darwin
import Foundation

/// An interactive shell on a pseudo-terminal, confined by the same Seatbelt sandbox as program runs
/// (or run on the host after the learner's consent). Used by the Terminal panel.
///
/// The working directory is the playground workspace; HOME points there too, so no personal shell
/// configuration is loaded. A watchdog sums the memory of every process attached to the terminal and
/// stops programs that exceed the limit (the shell itself keeps running).
final class PseudoTerminal: @unchecked Sendable {
    private let lock = NSLock()
    private var master: Int32 = -1
    private(set) var pid: pid_t = 0
    private var readSource: DispatchSourceRead?
    private var watchdog: DispatchSourceTimer?
    private var exited = false
    private let queue = DispatchQueue(label: "devplayground.terminal")
    private let onOutput: @Sendable (Data) -> Void
    private let onExit: @Sendable (Int32) -> Void

    init(onOutput: @escaping @Sendable (Data) -> Void, onExit: @escaping @Sendable (Int32) -> Void) {
        self.onOutput = onOutput
        self.onExit = onExit
    }

    deinit { terminate() }

    /// Prefers Homebrew bash (bash 5), then the system bash.
    static var shell: String {
        ["/opt/homebrew/bin/bash", "/usr/local/bin/bash", "/bin/bash"].first { FileManager.default.isExecutableFile(atPath: $0) } ?? "/bin/sh"
    }

    struct StartError: Error, CustomStringConvertible { let description: String }

    func start(directory: String, mode: ExecutionMode, limits: ExecutionLimits, columns: Int = 80, rows: Int = 24) throws {
        guard let real = realpath(directory, nil) else { throw StartError(description: String(localized: "The workspace folder does not exist.")) }
        let work = String(cString: real)
        free(real)
        let tmp = work + "/.tmp"
        try? FileManager.default.createDirectory(atPath: tmp, withIntermediateDirectories: true)
        if mode == .sandboxed && !SandboxPolicy.isSupported { throw StartError(description: "sandbox-exec is not available on this system.") }

        let shell = Self.shell
        let rc = tmp + "/.devplayground_bashrc"
        try? "PS1='\\[\\e[36m\\]\\W\\[\\e[0m\\] \\$ '\nalias ls='ls -G'\nalias ll='ls -lG'\n".write(toFile: rc, atomically: true, encoding: .utf8)
        let wrapped = SandboxPolicy.wrap(executable: shell, arguments: ["--noprofile", "--rcfile", rc, "-i"], mode: mode,
                                         workDirectory: work, cpuSeconds: max(limits.cpuSeconds, 60))
        var environment = CommandRuntime.baseEnvironment(work: work, toolDirectory: "/opt/homebrew/bin", sdk: nil)
        environment["TERM"] = "xterm-256color"
        environment["COLORTERM"] = "truecolor"
        environment.removeValue(forKey: "NO_COLOR")
        environment["TMPDIR"] = tmp + "/"
        environment["BASH_SILENCE_DEPRECATION_WARNING"] = "1"
        environment["CLICOLOR"] = "1"
        environment["HISTFILE"] = work + "/.tmp/.bash_history"

        // Everything the child needs is prepared before fork: only async-signal-safe calls happen in between.
        let argv = ([wrapped.executable] + wrapped.arguments).map { strdup($0) } + [nil]
        let envp = environment.map { strdup("\($0.key)=\($0.value)") } + [nil]
        let path = strdup(wrapped.executable)
        let cwd = strdup(work)
        defer {
            argv.forEach { free($0) }; envp.forEach { free($0) }; free(path); free(cwd)
        }
        var size = winsize(ws_row: UInt16(rows), ws_col: UInt16(columns), ws_xpixel: 0, ws_ypixel: 0)
        var fd: Int32 = -1
        let child = forkpty(&fd, nil, nil, &size)
        if child < 0 { throw StartError(description: String(localized: "Could not create a terminal: \(String(cString: strerror(errno)))")) }
        if child == 0 {
            // Ignored signals and the signal mask survive exec: give the shell the defaults so Ctrl-C/Ctrl-Z work.
            // (No arrays here: nothing may allocate between fork and exec.)
            signal(SIGINT, SIG_DFL); signal(SIGQUIT, SIG_DFL); signal(SIGTSTP, SIG_DFL); signal(SIGTTIN, SIG_DFL)
            signal(SIGTTOU, SIG_DFL); signal(SIGCHLD, SIG_DFL); signal(SIGPIPE, SIG_DFL); signal(SIGHUP, SIG_DFL); signal(SIGTERM, SIG_DFL)
            var none = sigset_t()
            sigemptyset(&none)
            sigprocmask(SIG_SETMASK, &none, nil)
            _ = chdir(cwd)
            execve(path, argv, envp)
            _exit(127)
        }
        lock.withLock { master = fd; pid = child }
        _ = fcntl(fd, F_SETFD, FD_CLOEXEC)
        _ = fcntl(fd, F_SETFL, fcntl(fd, F_GETFL) | O_NONBLOCK)

        let source = DispatchSource.makeReadSource(fileDescriptor: fd, queue: queue)
        source.setEventHandler { [weak self] in self?.drain() }
        readSource = source
        source.resume()
        startWatchdog(limitBytes: UInt64(max(limits.memoryMB, 256)) * 1_048_576)

        Thread.detachNewThread { [weak self] in
            var status: Int32 = 0
            while waitpid(child, &status, 0) < 0 && errno == EINTR {}
            let code: Int32 = (status & 0x7f) == 0 ? (status >> 8) & 0xff : 128 + (status & 0x7f)
            guard let self else { return }
            self.queue.async { self.finish(code) }
        }
    }

    private func drain() {
        var buffer = [UInt8](repeating: 0, count: 65_536)
        let fd = lock.withLock { master }
        guard fd >= 0 else { return }
        let n = read(fd, &buffer, buffer.count)
        if n > 0 { onOutput(Data(buffer[0..<n])) }
        else if n == 0 || (n < 0 && errno != EAGAIN && errno != EINTR) { readSource?.cancel() }
    }

    private func finish(_ code: Int32) {
        guard !exited else { return }
        exited = true
        drain()
        watchdog?.cancel()
        readSource?.cancel()
        lock.withLock {
            if master >= 0 { close(master); master = -1 }
        }
        onExit(code)
    }

    func write(_ text: String) { write(Data(text.utf8)) }

    func write(_ data: Data) {
        let fd = lock.withLock { master }
        guard fd >= 0 else { return }
        data.withUnsafeBytes { raw in
            var offset = 0
            while offset < raw.count {
                let n = Darwin.write(fd, raw.baseAddress! + offset, raw.count - offset)
                if n > 0 { offset += n } else if errno == EAGAIN || errno == EINTR { usleep(1000) } else { return }
            }
        }
    }

    func resize(columns: Int, rows: Int) {
        let fd = lock.withLock { master }
        guard fd >= 0, columns > 0, rows > 0 else { return }
        var size = winsize(ws_row: UInt16(rows), ws_col: UInt16(columns), ws_xpixel: 0, ws_ypixel: 0)
        _ = ioctl(fd, TIOCSWINSZ, &size)
    }

    /// Kills every process attached to the terminal and closes it.
    func terminate() {
        let (fd, child) = lock.withLock { (master, pid) }
        guard child > 0 else { return }
        for p in attachedProcesses() { kill(p, SIGKILL) }
        kill(child, SIGKILL)
        if fd >= 0 {
            lock.withLock { if master == fd { close(fd); master = -1 } }
        }
    }

    /// Processes whose controlling terminal is this pty (the shell, its jobs and their children).
    func attachedProcesses() -> [pid_t] {
        let fd = lock.withLock { master }
        guard fd >= 0, let name = ptsname(fd) else { return [] }
        var info = stat()
        guard stat(name, &info) == 0 else { return [] }
        let tty = UInt32(truncatingIfNeeded: info.st_rdev)
        let count = proc_listpids(UInt32(PROC_TTY_ONLY), tty, nil, 0)
        guard count > 0 else { return [] }
        var pids = [pid_t](repeating: 0, count: Int(count) / MemoryLayout<pid_t>.size + 16)
        let bytes = proc_listpids(UInt32(PROC_TTY_ONLY), tty, &pids, Int32(pids.count * MemoryLayout<pid_t>.size))
        return Array(pids.prefix(Int(bytes) / MemoryLayout<pid_t>.size)).filter { $0 > 0 }
    }

    private func startWatchdog(limitBytes: UInt64) {
        let timer = DispatchSource.makeTimerSource(queue: queue)
        timer.schedule(deadline: .now() + 0.5, repeating: 0.25)
        timer.setEventHandler { [weak self] in
            guard let self else { return }
            let shellPID = self.lock.withLock { self.pid }
            let processes = self.attachedProcesses()
            var total: UInt64 = 0
            for p in processes {
                var usage = rusage_info_v4()
                let ok = withUnsafeMutablePointer(to: &usage) {
                    $0.withMemoryRebound(to: rusage_info_t?.self, capacity: 1) { proc_pid_rusage(p, RUSAGE_INFO_V4, $0) }
                }
                if ok == 0 { total += usage.ri_phys_footprint }
            }
            guard total > limitBytes else { return }
            // Stop the programs, keep the shell (and the sandbox-exec/sh wrappers it replaced).
            for p in processes where p != shellPID { kill(p, SIGKILL) }
            self.onOutput(Data("\r\n\u{1B}[31m[Dev Playground] Memory limit (\(limitBytes / 1_048_576) MB) exceeded — the running program was stopped.\u{1B}[0m\r\n".utf8))
        }
        watchdog = timer
        timer.resume()
    }
}
