import Foundation

/// An image a runtime can use when its toolchain is not installed locally.
struct ContainerSpec: Sendable, Hashable {
    var image: String
    /// Shown before the learner agrees to download the image.
    var approximateSize: String
    var environment: [String: String] = [:]
}

/// Optional container backend (Docker Desktop, Colima, OrbStack…).
///
/// Dev Playground never starts Docker and never pulls an image on its own: images are downloaded only
/// from an explicit action in Settings › Runtimes. Containers run with no network, all capabilities
/// dropped, a read-only root file system, and memory/CPU/process limits.
enum Docker {
    enum State: Sendable, Equatable {
        case notInstalled
        case notRunning
        case ready(version: String)
    }

    static func cli() async -> String? { await ToolLocator.locate("docker") }

    static func state() async -> State {
        guard let cli = await cli() else { return .notInstalled }
        guard let version = await ToolLocator.capture(cli, ["info", "--format", "{{.ServerVersion}}"], timeout: 8)?
            .trimmingCharacters(in: .whitespacesAndNewlines), !version.isEmpty else { return .notRunning }
        return .ready(version: version)
    }

    static func hasImage(_ image: String) async -> Bool {
        guard let cli = await cli() else { return false }
        return await ToolLocator.capture(cli, ["image", "inspect", "--format", "{{.Id}}", image], timeout: 10) != nil
    }

    /// Runs a trusted docker command (never learner code directly) and returns its output on success.
    @discardableResult
    static func run(_ arguments: [String], timeout: Double = 60) async -> String? {
        guard let cli = await cli() else { return nil }
        return await ToolLocator.capture(cli, arguments, timeout: timeout)
    }

    /// Downloads an image. Only called from an explicit user action.
    static func pull(_ image: String, onOutput: @escaping @Sendable (String) -> Void) async -> Bool {
        guard let cli = await cli() else { return false }
        let spec = ProcessSpec(executable: cli, arguments: ["pull", image], environment: environment, directory: NSTemporaryDirectory())
        let outcome = try? await ProcessRunner.run(spec, limits: ProcessLimits(wallSeconds: 3600, memoryBytes: nil, outputBytes: 4 << 20)) { event in
            switch event {
            case .stdout(let s), .stderr(let s): onOutput(s)
            case .status: break
            }
        }
        return outcome?.termination == .exited(0)
    }

    static var environment: [String: String] {
        ["PATH": ToolLocator.searchPaths.joined(separator: ":"), "HOME": NSHomeDirectory(), "LANG": "en_US.UTF-8"]
    }

    /// Run folders live in the home folder: Docker Desktop and Colima share it with their VM by default,
    /// while Colima does not share the system temporary folder.
    static var runsRoot: URL {
        FileManager.default.urls(for: .cachesDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("Dev Playground/ContainerRuns", isDirectory: true)
    }

    /// Hardening flags shared by every learner container.
    static func isolationFlags(memoryMB: Int, cpus: Int = 2, pids: Int = 256) -> [String] {
        ["--network", "none", "--memory", "\(memoryMB)m", "--memory-swap", "\(memoryMB)m", "--cpus", "\(cpus)",
         "--pids-limit", "\(pids)", "--cap-drop", "ALL", "--security-opt", "no-new-privileges"]
    }
}
