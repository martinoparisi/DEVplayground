import Foundation

typealias SourceFile = ExerciseFile

/// Lets the UI feed text to a running program's stdin (interactive `input()` / `scanf`).
final class InputChannel: @unchecked Sendable {
    private let lock = NSLock()
    private var fd: Int32 = -1
    private var pending: [String] = []
    private var closed = false

    init() {}

    func send(_ text: String) {
        lock.lock(); defer { lock.unlock() }
        guard !closed else { return }
        if fd >= 0 { Self.write(text, to: fd) } else { pending.append(text) }
    }

    func close() {
        lock.lock(); defer { lock.unlock() }
        closed = true
        if fd >= 0 { Darwin.close(fd); fd = -1 }
    }

    func attach(_ descriptor: Int32) {
        lock.lock(); defer { lock.unlock() }
        guard !closed else { Darwin.close(descriptor); return }
        fd = descriptor
        pending.forEach { Self.write($0, to: descriptor) }
        pending.removeAll()
    }

    func detach() {
        lock.lock(); defer { lock.unlock() }
        if fd >= 0 { Darwin.close(fd); fd = -1 }
        closed = true
    }

    private static func write(_ text: String, to fd: Int32) {
        let data = Array(text.utf8)
        var offset = 0
        while offset < data.count {
            let n = data.withUnsafeBytes { Darwin.write(fd, $0.baseAddress! + offset, $0.count - offset) }
            if n <= 0 { return }
            offset += n
        }
    }
}

struct ExecutionRequest: Sendable {
    var files: [SourceFile]
    var entry: String
    var stdin: String = ""
    var limits: ExecutionLimits = .default
    var mode: ExecutionMode = .sandboxed
    var input: InputChannel? = nil
}

enum OutputEvent: Sendable, Equatable {
    case stdout(String)
    case stderr(String)
    case status(String)
}

struct Diagnostic: Hashable, Sendable, Codable {
    enum Severity: String, Codable, Sendable { case error, warning }
    var file: String?
    var line: Int
    var column: Int?
    var severity: Severity
    var message: String
}

struct ExecutionResult: Sendable, Equatable {
    enum Outcome: Sendable, Equatable {
        case success
        case exitFailure
        case compileError
        case timedOut
        case memoryLimit
        case outputLimit
        case cancelled
        case signaled(Int32)
        case unavailable(String)
        case internalError(String)

        var title: String {
            switch self {
            case .success: L("Finished")
            case .exitFailure: L("Exited with an error")
            case .compileError: L("Compilation failed")
            case .timedOut: L("Time limit exceeded")
            case .memoryLimit: L("Memory limit exceeded")
            case .outputLimit: L("Output limit exceeded")
            case .cancelled: L("Stopped")
            case .signaled(let s): String(localized: "Crashed (\(SignalName.describe(s)))")
            case .unavailable: L("Runtime unavailable")
            case .internalError: L("Internal error")
            }
        }
    }

    var outcome: Outcome
    var exitCode: Int32? = nil
    var stdout = ""
    var stderr = ""
    var compileOutput = ""
    var compileDuration: TimeInterval = 0
    var runDuration: TimeInterval = 0
    var peakMemoryBytes: UInt64 = 0
    var diagnostics: [Diagnostic] = []
    var mode: ExecutionMode = .sandboxed
    /// PNG images the program wrote into its working folder (e.g. Matplotlib plots), shown under the output.
    var images: [Data] = []

    var succeeded: Bool { outcome == .success }

    static func failure(_ outcome: Outcome, mode: ExecutionMode = .sandboxed) -> ExecutionResult {
        ExecutionResult(outcome: outcome, mode: mode)
    }
}

enum SignalName {
    static func describe(_ signal: Int32) -> String {
        switch signal {
        case SIGSEGV: String(localized: "SIGSEGV — invalid memory access")
        case SIGBUS: String(localized: "SIGBUS — misaligned or invalid memory access")
        case SIGABRT: String(localized: "SIGABRT — the program aborted (assertion or runtime check)")
        case SIGFPE: String(localized: "SIGFPE — arithmetic error such as integer division by zero")
        case SIGILL: String(localized: "SIGILL — illegal instruction")
        case SIGKILL: "SIGKILL"
        case SIGTERM: "SIGTERM"
        case SIGTRAP: String(localized: "SIGTRAP — runtime trap (e.g. Swift overflow or force-unwrap of nil)")
        default: "signal \(signal)"
        }
    }
}

enum RuntimeAvailability: Sendable, Equatable {
    case available(version: String, path: String)
    case notInstalled
    case unsupported(String)
    case misconfigured(String)
    /// The toolchain is missing locally; Docker is installed but its engine is not running.
    case dockerNotRunning
    /// Docker is ready but the runtime's image has not been downloaded (needs the learner's consent).
    case imageMissing(ContainerSpec)

    var isAvailable: Bool { if case .available = self { true } else { false } }

    var title: String {
        switch self {
        case .available: L("Available")
        case .notInstalled: L("Installation required")
        case .unsupported: L("Unsupported")
        case .misconfigured: L("Configuration error")
        case .dockerNotRunning: L("Docker not running")
        case .imageMissing: L("Download required")
        }
    }

    /// One-line explanation for places that cannot show the full runtime settings row.
    var hint: String? {
        switch self {
        case .dockerNotRunning: "Install the toolchain, or start Docker (Docker Desktop, or `colima start`) to use its container image."
        case .imageMissing(let spec): String(localized: "Download the \(spec.image) image (\(spec.approximateSize)) in Settings › Runtimes, or install the toolchain.")
        case .unsupported(let reason), .misconfigured(let reason): reason
        default: nil
        }
    }
}

struct InstallGuide: Sendable, Hashable {
    var summary: String
    var commands: [String]
    var url: URL?
    var dependencies: [String] = []
}

/// A language execution backend. Implementations must be safe to call concurrently.
protocol LanguageRuntime: Sendable {
    var id: String { get }
    var displayName: String { get }
    var editorLanguage: String { get }
    var defaultEntry: String { get }
    var install: InstallGuide { get }
    /// Minimal program used by the runtime "Test" button and new playground files.
    var helloWorld: String { get }
    /// Whether this runtime runs code through `ProcessRunner` (and therefore through the sandbox).
    var usesProcesses: Bool { get }
    /// Docker image used when the toolchain is not installed locally.
    var container: ContainerSpec? { get }

    func detect() async -> RuntimeAvailability
    func execute(_ request: ExecutionRequest, onOutput: @escaping @Sendable (OutputEvent) -> Void) async -> ExecutionResult
}

extension LanguageRuntime {
    var container: ContainerSpec? { nil }
}
