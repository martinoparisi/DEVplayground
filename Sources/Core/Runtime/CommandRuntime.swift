import Foundation

struct CommandStep: Sendable {
    enum Phase: Sendable { case compile, run }
    var phase: Phase
    /// `{tool}` (the resolved toolchain executable), `{work}/main` (a build product) or `@name` (another tool to locate).
    var executable: String
    /// Templates: `{tool}` `{work}` `{entry}` `{entryBase}` `{sdk}` and `{sources:ext}` (expands to every file with that extension).
    var arguments: [String]
}

struct ToolchainVariant: Sendable {
    var label: String
    var candidates: [String]
    var versionArguments: [String] = ["--version"]
    var steps: [CommandStep]
    var environment: [String: String] = [:]
    /// Shown in runtime management, e.g. limitations of this toolchain.
    var note: String? = nil
    /// Set for Docker-backed variants: `candidates[0]` and the steps then refer to tools inside the image.
    var container: ContainerSpec? = nil
}

/// A runtime backed by external command-line tools (interpreters and compilers).
/// New languages are added as data in `RuntimeCatalog`, not by editing this type.
struct CommandRuntime: LanguageRuntime {
    let id: String
    let displayName: String
    let editorLanguage: String
    let defaultEntry: String
    let helloWorld: String
    let install: InstallGuide
    let variants: [ToolchainVariant]
    var usesProcesses: Bool { true }
    var container: ContainerSpec? { variants.lazy.compactMap(\.container).first }

    func detect() async -> RuntimeAvailability {
        if let resolved = await ToolchainCache.shared.resolve(self) {
            return .available(version: resolved.version, path: resolved.path)
        }
        guard let container else { return .notInstalled }
        switch await Docker.state() {
        case .notInstalled: return .notInstalled
        case .notRunning: return .dockerNotRunning
        case .ready: return .imageMissing(container)
        }
    }

    /// Performs the uncached lookup; `ToolchainCache` memoizes the result.
    func resolveUncached() async -> ResolvedToolchain? {
        for (index, variant) in variants.enumerated() {
            if let container = variant.container {
                guard case .ready = await Docker.state(), await Docker.hasImage(container.image) else { continue }
                let output = await Docker.run(["run", "--rm", "--network", "none", container.image, variant.candidates[0]] + variant.versionArguments, timeout: 30)
                let version = output?.split(whereSeparator: \.isNewline).first.map(String.init) ?? container.image
                return ResolvedToolchain(variantIndex: index, path: "Docker image " + container.image, version: String(version.prefix(120)) + " (Docker)", sdk: nil)
            }
            for candidate in variant.candidates {
                guard let path = await ToolLocator.locate(candidate),
                      let output = await ToolLocator.capture(path, variant.versionArguments, timeout: 15) else { continue }
                let version = output.split(whereSeparator: \.isNewline).first.map(String.init)?
                    .trimmingCharacters(in: .whitespaces) ?? "unknown"
                return ResolvedToolchain(variantIndex: index, path: path, version: String(version.prefix(120)), sdk: await ToolLocator.sdkPath())
            }
        }
        return nil
    }

    func execute(_ request: ExecutionRequest, onOutput: @escaping @Sendable (OutputEvent) -> Void) async -> ExecutionResult {
        let mode = request.mode
        guard let resolved = await ToolchainCache.shared.resolve(self) else {
            return .failure(.unavailable("\(displayName) is not installed. \(install.summary)"), mode: mode)
        }
        if mode == .sandboxed && !SandboxPolicy.isSupported {
            return .failure(.unavailable("sandbox-exec is not available on this system; enable host execution in Settings to run code unsandboxed."), mode: mode)
        }
        let variant = variants[resolved.variantIndex]
        if let container = variant.container {
            return await executeInContainer(request, variant: variant, container: container, onOutput: onOutput)
        }

        let workspace: ExecutionWorkspace
        do { workspace = try ExecutionWorkspace.create(files: request.files) } catch {
            return .failure(.internalError("\(error)"), mode: mode)
        }
        defer { workspace.remove() }
        let work = workspace.path

        let entryBase = (request.entry as NSString).deletingPathExtension
        let vars = ["tool": resolved.path, "work": work, "entry": request.entry, "entryBase": entryBase, "sdk": resolved.sdk ?? ""]
        func expand(_ template: String) -> [String] {
            if template.hasPrefix("{sources:"), template.hasSuffix("}") {
                let ext = String(template.dropFirst(9).dropLast())
                return request.files.map(\.name).filter { $0.hasSuffix("." + ext) }
            }
            var s = template
            for (k, v) in vars { s = s.replacingOccurrences(of: "{\(k)}", with: v) }
            return [s]
        }

        var environment = Self.baseEnvironment(work: work, toolDirectory: (resolved.path as NSString).deletingLastPathComponent, sdk: resolved.sdk)
        for (k, v) in variant.environment { environment[k] = expand(v).first }

        var result = ExecutionResult(outcome: .success, mode: mode)
        let limits = request.limits

        for step in variant.steps {
            var executable = expand(step.executable).first ?? step.executable
            if executable.hasPrefix("@") {
                guard let located = await ToolLocator.locate(String(executable.dropFirst())) else {
                    return .failure(.unavailable(String(localized: "Missing tool \(executable.dropFirst()). \(install.summary)")), mode: mode)
                }
                executable = located
            }
            let arguments = step.arguments.flatMap(expand)
            let isCompile = step.phase == .compile
            let wrapped = SandboxPolicy.wrap(
                executable: executable, arguments: arguments, mode: mode, workDirectory: work,
                cpuSeconds: isCompile ? Int(limits.compileSeconds) : limits.cpuSeconds
            )
            let spec = ProcessSpec(
                executable: wrapped.executable, arguments: wrapped.arguments, environment: environment,
                directory: work, stdin: isCompile ? "" : request.stdin, input: isCompile ? nil : request.input
            )
            let processLimits = ProcessLimits(
                wallSeconds: isCompile ? limits.compileSeconds : limits.wallSeconds,
                memoryBytes: UInt64(isCompile ? max(limits.memoryMB, 2048) : limits.memoryMB) * 1_048_576,
                outputBytes: limits.outputKB * 1024
            )
            onOutput(.status(isCompile ? String(localized: "Compiling…") : String(localized: "Running…")))

            let outcome: ProcessOutcome
            do {
                outcome = try await ProcessRunner.run(spec, limits: processLimits, onOutput: isCompile ? nil : onOutput)
            } catch {
                return .failure(.internalError("\(error)"), mode: mode)
            }
            let clean = { (s: String) in workspace.clean(s) }

            if isCompile {
                result.compileDuration += outcome.duration
                result.compileOutput += clean(outcome.stdout + outcome.stderr)
                if outcome.termination != .exited(0) {
                    result.outcome = Self.map(outcome.termination, compile: true)
                    result.diagnostics = DiagnosticParser.parse(result.compileOutput, files: request.files.map(\.name))
                    return result
                }
            } else {
                result.runDuration += outcome.duration
                result.stdout = clean(outcome.stdout)
                result.stderr = clean(outcome.stderr)
                result.peakMemoryBytes = max(result.peakMemoryBytes, outcome.peakMemoryBytes)
                if case .exited(let code) = outcome.termination { result.exitCode = code }
                result.outcome = Self.map(outcome.termination, compile: false)
                if !result.succeeded { break }
            }
        }
        result.diagnostics = DiagnosticParser.parse(result.compileOutput + "\n" + result.stderr, files: request.files.map(\.name))
        result.images = workspace.images(excluding: request.files.map(\.name))
        return result
    }

    static func map(_ termination: ProcessOutcome.Termination, compile: Bool) -> ExecutionResult.Outcome {
        switch termination {
        case .exited(0): .success
        case .exited: compile ? .compileError : .exitFailure
        case .signaled(let s): .signaled(s)
        case .timedOut: .timedOut
        case .memoryLimit: .memoryLimit
        case .outputLimit: .outputLimit
        case .cancelled: .cancelled
        }
    }

    static func baseEnvironment(work: String, toolDirectory: String, sdk: String?) -> [String: String] {
        let realHome = NSHomeDirectory()
        var env: [String: String] = [
            "PATH": ([toolDirectory] + ToolLocator.searchPaths).joined(separator: ":"),
            "HOME": work,
            "TMPDIR": work + "/.tmp/",
            "LANG": "en_US.UTF-8",
            "LC_ALL": "en_US.UTF-8",
            "TERM": "dumb",
            "NO_COLOR": "1",
            "PYTHONUNBUFFERED": "1",
            "PYTHONDONTWRITEBYTECODE": "1",
            "PYTHONIOENCODING": "utf-8",
            "DENO_DIR": work + "/.deno",
            "DENO_NO_UPDATE_CHECK": "1",
            "GOCACHE": work + "/.gocache",
            "GOPATH": work + "/.go",
            "GOTELEMETRY": "off",
            "GOTOOLCHAIN": "local",
        ]
        if let sdk, !sdk.isEmpty { env["SDKROOT"] = sdk }
        env.merge(PracticeServer.shared.environment) { $1 }
        for (key, folder) in [("RUSTUP_HOME", ".rustup"), ("CARGO_HOME", ".cargo")] {
            let path = realHome + "/" + folder
            if FileManager.default.fileExists(atPath: path) { env[key] = path }
        }
        return env
    }
}

struct ResolvedToolchain: Sendable {
    let variantIndex: Int
    let path: String
    let version: String
    let sdk: String?
}

/// Memoizes toolchain lookups (they spawn `xcrun` and version checks).
actor ToolchainCache {
    static let shared = ToolchainCache()
    private var cache: [String: ResolvedToolchain?] = [:]

    func resolve(_ runtime: CommandRuntime) async -> ResolvedToolchain? {
        if let hit = cache[runtime.id] { return hit }
        let resolved = await runtime.resolveUncached()
        cache[runtime.id] = resolved
        return resolved
    }

    func invalidate() { cache.removeAll() }
}

/// Throwaway directory holding one run's files.
struct ExecutionWorkspace {
    let path: String

    static var root: URL {
        URL(fileURLWithPath: NSTemporaryDirectory()).appendingPathComponent("DevPlaygroundRuns", isDirectory: true)
    }

    static func create(files: [SourceFile], in base: URL = root) throws -> ExecutionWorkspace {
        let fm = FileManager.default
        let dir = base.appendingPathComponent(UUID().uuidString, isDirectory: true)
        try fm.createDirectory(at: dir.appendingPathComponent(".tmp"), withIntermediateDirectories: true,
                               attributes: [.posixPermissions: 0o700])
        // Seatbelt matches fully resolved paths (/var → /private/var); URL.resolvingSymlinksInPath strips /private.
        guard let resolved = realpath(dir.path, nil) else { throw WorkspaceError.invalidFileName(dir.path) }
        defer { free(resolved) }
        let workspace = ExecutionWorkspace(path: String(cString: resolved))
        for file in files {
            let target = try workspace.safeURL(for: file.name)
            try fm.createDirectory(at: target.deletingLastPathComponent(), withIntermediateDirectories: true)
            try file.contents.write(to: target, atomically: false, encoding: .utf8)
        }
        return workspace
    }

    /// Rejects absolute paths and `..` so learner-provided file names cannot escape the workspace.
    func safeURL(for name: String) throws -> URL {
        let components = name.split(separator: "/")
        guard !name.isEmpty, !name.hasPrefix("/"), !components.contains(".."), !components.isEmpty else {
            throw WorkspaceError.invalidFileName(name)
        }
        return URL(fileURLWithPath: path).appendingPathComponent(name)
    }

    func remove() { try? FileManager.default.removeItem(atPath: path) }

    /// New PNG files in the top level of the workspace (at most 4, 5 MB each).
    func images(excluding inputs: [String]) -> [Data] {
        let names = ((try? FileManager.default.contentsOfDirectory(atPath: path)) ?? [])
            .filter { $0.lowercased().hasSuffix(".png") && !inputs.contains($0) }.sorted()
        return names.prefix(4).compactMap { name in
            let url = URL(fileURLWithPath: path).appendingPathComponent(name)
            guard let size = (try? url.resourceValues(forKeys: [.fileSizeKey]))?.fileSize, size < 5_000_000 else { return nil }
            return try? Data(contentsOf: url)
        }
    }

    /// The same files as seen inside a container (mounted at /work).
    static let containerPath = "/work"

    /// Strips the temporary directory from tool output so messages read `main.c:3:5` instead of a long path.
    func clean(_ text: String) -> String {
        let unresolved = path.replacingOccurrences(of: "/private/var/", with: "/var/")
        return text
            .replacingOccurrences(of: "file://" + path + "/", with: "")
            .replacingOccurrences(of: path + "/", with: "")
            .replacingOccurrences(of: unresolved + "/", with: "")
            .replacingOccurrences(of: path, with: ".")
            .replacingOccurrences(of: Self.containerPath + "/", with: "")
    }

    /// Removes directories left behind by a crash.
    static func purgeStale() {
        try? FileManager.default.removeItem(at: root)
        try? FileManager.default.removeItem(at: Docker.runsRoot)
    }
}

enum WorkspaceError: Error, CustomStringConvertible {
    case invalidFileName(String)
    var description: String {
        switch self { case .invalidFileName(let n): String(localized: "Invalid file name '\(n)'") }
    }
}

// MARK: Docker-backed execution

extension CommandRuntime {
    /// Runs the variant's steps with `docker exec` in a throwaway container (no network, dropped capabilities,
    /// read-only root, memory/CPU/process limits). The container is removed afterwards, even on timeout or Stop.
    func executeInContainer(_ request: ExecutionRequest, variant: ToolchainVariant, container: ContainerSpec,
                            onOutput: @escaping @Sendable (OutputEvent) -> Void) async -> ExecutionResult {
        let mode = request.mode
        guard let cli = await Docker.cli() else { return .failure(.unavailable(String(localized: "Docker is not installed.")), mode: mode) }
        let workspace: ExecutionWorkspace
        do { workspace = try ExecutionWorkspace.create(files: request.files, in: Docker.runsRoot) } catch {
            return .failure(.internalError("\(error)"), mode: mode)
        }
        defer { workspace.remove() }

        let limits = request.limits
        let hasCompile = variant.steps.contains { $0.phase == .compile }
        let memoryMB = hasCompile ? max(limits.memoryMB, 1536) : limits.memoryMB
        let name = "devplayground-run-" + UUID().uuidString.prefix(12).lowercased()
        var create = ["run", "-d", "--rm", "--name", name] + Docker.isolationFlags(memoryMB: memoryMB)
        create += ["--read-only", "--tmpfs", "/tmp:rw,exec,size=512m", "-v", "\(workspace.path):\(ExecutionWorkspace.containerPath)",
                   "-w", ExecutionWorkspace.containerPath, "-e", "HOME=/tmp", "-e", "LANG=C.UTF-8", "-e", "NO_COLOR=1"]
        for (key, value) in container.environment.sorted(by: { $0.key < $1.key }) { create += ["-e", "\(key)=\(value)"] }
        // The container removes itself when this safety timer ends, even if the app quits mid-run.
        create += [container.image, "sleep", String(Int(limits.wallSeconds + limits.compileSeconds) + 60)]
        onOutput(.status(String(localized: "Starting container…")))
        guard await Docker.run(create, timeout: 60) != nil else {
            return .failure(.unavailable(String(localized: "Could not start a \(container.image) container. Is Docker running?")), mode: mode)
        }
        // Colima/Docker Desktop file sharing can lag behind files written just before the container started.
        _ = await Docker.run(["exec", name, "sh", "-c", "i=0; while [ ! -e \"$1\" ] && [ $i -lt 50 ]; do sleep 0.1; i=$((i+1)); done", "sh", request.entry], timeout: 10)

        let tool = variant.candidates[0]
        let vars = ["tool": tool, "work": ExecutionWorkspace.containerPath, "entry": request.entry,
                    "entryBase": (request.entry as NSString).deletingPathExtension, "sdk": ""]
        func expand(_ template: String) -> [String] {
            if template.hasPrefix("{sources:"), template.hasSuffix("}") {
                let ext = String(template.dropFirst(9).dropLast())
                return request.files.map(\.name).filter { $0.hasSuffix("." + ext) }
            }
            var s = template
            for (k, v) in vars { s = s.replacingOccurrences(of: "{\(k)}", with: v) }
            return [s]
        }

        var result = ExecutionResult(outcome: .success, mode: mode)
        for step in variant.steps {
            let isCompile = step.phase == .compile
            let cpu = isCompile ? Int(limits.compileSeconds) : limits.cpuSeconds
            let command = ["exec", "-i", name, "sh", "-c", "ulimit -t \(cpu) 2>/dev/null; exec \"$@\"", "sh"]
                + expand(step.executable) + step.arguments.flatMap(expand)
            let spec = ProcessSpec(executable: cli, arguments: command, environment: Docker.environment, directory: workspace.path,
                                   stdin: isCompile ? "" : request.stdin, input: isCompile ? nil : request.input)
            let processLimits = ProcessLimits(wallSeconds: isCompile ? limits.compileSeconds : limits.wallSeconds,
                                              memoryBytes: nil, outputBytes: limits.outputKB * 1024)
            onOutput(.status(isCompile ? "Compiling…" : "Running…"))
            guard let outcome = try? await ProcessRunner.run(spec, limits: processLimits, onOutput: isCompile ? nil : onOutput) else {
                result = .failure(.internalError(String(localized: "Could not run docker")), mode: mode); break
            }
            // 137 = SIGKILL inside the container: the cgroup memory limit is the usual cause.
            let termination: ProcessOutcome.Termination = outcome.termination == .exited(137) ? .memoryLimit : outcome.termination
            if isCompile {
                result.compileDuration += outcome.duration
                result.compileOutput += workspace.clean(outcome.stdout + outcome.stderr)
                if termination != .exited(0) {
                    result.outcome = Self.map(termination, compile: true)
                    break
                }
            } else {
                result.runDuration += outcome.duration
                result.stdout = workspace.clean(outcome.stdout)
                result.stderr = workspace.clean(outcome.stderr)
                if case .exited(let code) = termination { result.exitCode = code }
                result.outcome = Self.map(termination, compile: false)
                if !result.succeeded { break }
            }
        }
        result.images = workspace.images(excluding: request.files.map(\.name))
        await Docker.run(["rm", "-f", name], timeout: 30)
        result.diagnostics = DiagnosticParser.parse(result.compileOutput + "\n" + result.stderr, files: request.files.map(\.name))
        return result
    }
}
