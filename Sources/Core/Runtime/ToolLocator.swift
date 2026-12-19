import Foundation

/// Finds toolchain executables. GUI apps do not inherit the shell PATH, so well-known install
/// locations are searched explicitly.
enum ToolLocator {
    static var searchPaths: [String] {
        let home = NSHomeDirectory()
        return [
            "/opt/homebrew/bin", "/usr/local/bin",
            "/opt/homebrew/opt/openjdk/bin", "/usr/local/opt/openjdk/bin",
            "\(home)/.cargo/bin", "\(home)/go/bin", "/usr/local/go/bin",
            "\(home)/.local/bin", "\(home)/.deno/bin", "\(home)/.bun/bin",
            "/usr/bin", "/bin",
        ]
    }

    /// `name` may be an absolute path, a bare executable name, or `xcrun:<tool>` for Xcode toolchain tools.
    static func locate(_ name: String) async -> String? {
        if name.hasPrefix("xcrun:") {
            return await xcrunFind(String(name.dropFirst(6)))
        }
        if name.hasPrefix("env:") {
            let path = PythonEnvironment.root.appendingPathComponent(String(name.dropFirst(4))).path
            return FileManager.default.isExecutableFile(atPath: path) ? path : nil
        }
        if name.hasPrefix("/") {
            return FileManager.default.isExecutableFile(atPath: name) ? name : nil
        }
        for dir in searchPaths {
            let candidate = "\(dir)/\(name)"
            // /usr/bin shims for developer tools pop an install dialog when the tools are missing.
            if dir == "/usr/bin", XcodeShims.names.contains(name) { continue }
            if FileManager.default.isExecutableFile(atPath: candidate) { return candidate }
        }
        return nil
    }

    static func xcrunFind(_ tool: String) async -> String? {
        guard await developerToolsInstalled() else { return nil }
        let path = await capture("/usr/bin/xcrun", ["--find", tool])?.trimmingCharacters(in: .whitespacesAndNewlines)
        guard let path, !path.isEmpty, FileManager.default.isExecutableFile(atPath: path) else { return nil }
        return path
    }

    static func sdkPath() async -> String? {
        guard await developerToolsInstalled() else { return nil }
        return await capture("/usr/bin/xcrun", ["--show-sdk-path"])?.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    static func developerToolsInstalled() async -> Bool {
        guard let out = await capture("/usr/bin/xcode-select", ["-p"]) else { return false }
        return FileManager.default.fileExists(atPath: out.trimmingCharacters(in: .whitespacesAndNewlines))
    }

    /// Runs a trusted tool (never learner code) and returns stdout+stderr when it exits with 0.
    static func capture(_ executable: String, _ arguments: [String], timeout: Double = 10) async -> String? {
        let spec = ProcessSpec(
            executable: executable, arguments: arguments,
            environment: ["PATH": searchPaths.joined(separator: ":"), "HOME": NSHomeDirectory(), "LANG": "en_US.UTF-8"],
            directory: NSTemporaryDirectory()
        )
        guard let outcome = try? await ProcessRunner.run(spec, limits: ProcessLimits(wallSeconds: timeout, memoryBytes: nil, outputBytes: 1 << 20)),
              outcome.termination == .exited(0) else { return nil }
        return outcome.stdout + outcome.stderr
    }
}

enum XcodeShims {
    static let names: Set<String> = [
        "python3", "pip3", "clang", "clang++", "cc", "c++", "gcc", "g++", "swift", "swiftc", "git", "make", "ld", "lldb",
    ]
}
