import Foundation

/// Optional third-party Python packages for the data-science and machine-learning courses.
/// They live in one virtual environment inside Dev Playground's own folder, created only when the
/// learner asks for it (Settings › Runtimes). Nothing is installed system-wide.
enum PythonPack: String, CaseIterable, Sendable {
    case data, torch

    var runtimeID: String { "python-\(rawValue)" }

    var displayName: String {
        switch self {
        case .data: "Python + NumPy, pandas, Matplotlib, scikit-learn"
        case .torch: "Python + PyTorch"
        }
    }

    var packages: [String] {
        switch self {
        case .data: ["numpy", "pandas", "matplotlib", "scikit-learn"]
        case .torch: ["torch"]
        }
    }

    var approximateSize: String {
        switch self {
        case .data: "≈ 250 MB"
        case .torch: "≈ 450 MB"
        }
    }

    /// Imports that must work for the pack to count as installed.
    var probe: String {
        switch self {
        case .data: "import numpy, pandas, matplotlib, sklearn; print('numpy', numpy.__version__, '· pandas', pandas.__version__)"
        case .torch: "import torch; print('torch', torch.__version__)"
        }
    }

    var helloWorld: String {
        switch self {
        case .data: "import numpy as np\n\nx = np.arange(1, 6)\nprint(\"Hello from NumPy!\", x * 2)\n"
        case .torch: "import torch\n\nt = torch.tensor([1.0, 2.0, 3.0])\nprint(\"Hello from PyTorch!\", (t * 2).tolist())\n"
        }
    }
}

enum PythonEnvironment {
    /// `<app data>/Environments`; the app points it at its data folder at launch.
    nonisolated(unsafe) static var root: URL = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
        .appendingPathComponent("Dev Playground/Environments", isDirectory: true)

    static var directory: URL { root.appendingPathComponent("python", isDirectory: true) }
    static var python: String { directory.appendingPathComponent("bin/python3").path }

    static func marker(_ pack: PythonPack) -> URL { directory.appendingPathComponent(".devplayground-\(pack.rawValue)") }

    static func isInstalled(_ pack: PythonPack) -> Bool {
        FileManager.default.isExecutableFile(atPath: python) && FileManager.default.fileExists(atPath: marker(pack).path)
    }

    /// Python version used for new environments when uv is available (wheels for the newest Python can lag behind).
    static let preferredVersion = "3.13"

    /// Creates the environment if needed and installs the pack. Only called from an explicit user action.
    /// Runs on the host (it needs the network to reach PyPI), never with learner code.
    static func install(_ pack: PythonPack, onOutput: @escaping @Sendable (String) -> Void) async -> Bool {
        let fm = FileManager.default
        try? fm.createDirectory(at: root, withIntermediateDirectories: true)
        let uv = await ToolLocator.locate("uv")
        let env = ["PATH": ToolLocator.searchPaths.joined(separator: ":"), "HOME": NSHomeDirectory(), "LANG": "en_US.UTF-8",
                   "PIP_DISABLE_PIP_VERSION_CHECK": "1"]

        func step(_ executable: String, _ arguments: [String]) async -> Bool {
            onOutput("$ " + ([(executable as NSString).lastPathComponent] + arguments).joined(separator: " ") + "\n")
            let spec = ProcessSpec(executable: executable, arguments: arguments, environment: env, directory: root.path)
            let outcome = try? await ProcessRunner.run(spec, limits: ProcessLimits(wallSeconds: 3600, memoryBytes: nil, outputBytes: 8 << 20)) { event in
                switch event {
                case .stdout(let s), .stderr(let s): onOutput(s)
                case .status: break
                }
            }
            return outcome?.termination == .exited(0)
        }

        if !fm.isExecutableFile(atPath: python) {
            try? fm.removeItem(at: directory)
            let created: Bool
            if let uv {
                created = await step(uv, ["venv", "--python", preferredVersion, directory.path])
            } else if let system = await ToolLocator.locate("python3") {
                created = await step(system, ["-m", "venv", directory.path])
            } else {
                onOutput(String(localized: "Python 3 is not installed.\n")); return false
            }
            guard created else { return false }
        }
        let installed = uv != nil
            ? await step(uv!, ["pip", "install", "--python", python] + pack.packages)
            : await step(python, ["-m", "pip", "install"] + pack.packages)
        guard installed else { return false }
        guard let check = await ToolLocator.capture(python, ["-c", pack.probe], timeout: 120) else {
            onOutput(String(localized: "The packages were installed but could not be imported.\n")); return false
        }
        try? check.write(to: marker(pack), atomically: true, encoding: .utf8)
        onOutput(check)
        return true
    }

    /// Deletes the whole environment (all packs).
    static func remove() {
        try? FileManager.default.removeItem(at: directory)
    }
}

/// Runs Python with the packages of a `PythonPack` (same sandbox as plain Python).
struct PythonPackRuntime: LanguageRuntime {
    let pack: PythonPack
    var id: String { pack.runtimeID }
    var displayName: String { pack.displayName }
    let editorLanguage = "python"
    let defaultEntry = "main.py"
    var helloWorld: String { pack.helloWorld }
    var install: InstallGuide {
        InstallGuide(summary: String(localized: "Optional packages (\(pack.packages.joined(separator: ", ")), \(pack.approximateSize)) installed into Dev Playground's own Python environment when you ask. Nothing is installed system-wide."),
                     commands: [], url: URL(string: pack == .data ? "https://numpy.org/doc/stable/" : "https://pytorch.org/docs/stable/"),
                     dependencies: [String(localized: "Python 3 (uv recommended: brew install uv)")])
    }
    var usesProcesses: Bool { true }

    private var base: CommandRuntime {
        CommandRuntime(
            id: id, displayName: displayName, editorLanguage: editorLanguage, defaultEntry: defaultEntry, helloWorld: helloWorld,
            install: install,
            variants: [ToolchainVariant(
                label: "Dev Playground environment", candidates: [PythonEnvironment.python],
                steps: [CommandStep(phase: .run, executable: "{tool}", arguments: ["-u", "{entry}"])],
                environment: ["MPLBACKEND": "Agg", "MPLCONFIGDIR": "{work}/.mpl", "OMP_NUM_THREADS": "2"]
            )]
        )
    }

    func detect() async -> RuntimeAvailability {
        guard PythonEnvironment.isInstalled(pack) else { return .notInstalled }
        let status = await base.detect()
        if case .available(let version, let path) = status {
            let packages = (try? String(contentsOf: PythonEnvironment.marker(pack), encoding: .utf8))?
                .trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
            return .available(version: version + (packages.isEmpty ? "" : " — " + packages), path: path)
        }
        return status
    }

    func execute(_ request: ExecutionRequest, onOutput: @escaping @Sendable (OutputEvent) -> Void) async -> ExecutionResult {
        guard PythonEnvironment.isInstalled(pack) else {
            return .failure(.unavailable("\(displayName) is not installed. Open Settings › Runtimes to install the packages."), mode: request.mode)
        }
        return await base.execute(request, onOutput: onOutput)
    }
}

/// The Kotlin compiler (a JVM program) downloaded into Dev Playground's folder on request:
/// a pinned release whose SHA-256 is checked before anything is unpacked.
enum KotlinCompilerPack {
    static let version = "2.4.21"
    static let url = URL(string: "https://github.com/JetBrains/kotlin/releases/download/v2.4.21/kotlin-compiler-2.4.21.zip")!
    static let sha256 = "7cc140e76daf416a0424a5557f99afd7ca89ebd463ea1101261e3e01c33e75cd"
    static let approximateSize = "≈ 90 MB"

    static var directory: URL { PythonEnvironment.root.appendingPathComponent("kotlinc", isDirectory: true) }
    /// Candidate understood by `ToolLocator` (resolved against the current environment root).
    static let candidate = "env:kotlinc/bin/kotlinc"
    static var isInstalled: Bool { FileManager.default.isExecutableFile(atPath: directory.appendingPathComponent("bin/kotlinc").path) }

    static func install(onOutput: @escaping @Sendable (String) -> Void) async -> Bool {
        let fm = FileManager.default
        try? fm.createDirectory(at: PythonEnvironment.root, withIntermediateDirectories: true)
        let zip = PythonEnvironment.root.appendingPathComponent("kotlin-compiler-\(version).zip")
        defer { try? fm.removeItem(at: zip) }
        onOutput(String(localized: "Downloading Kotlin \(version)…\n"))
        do {
            let (downloaded, response) = try await URLSession(configuration: .ephemeral).download(from: url)
            guard (response as? HTTPURLResponse)?.statusCode == 200 else { onOutput(String(localized: "Download failed.\n")); return false }
            try? fm.removeItem(at: zip)
            try fm.moveItem(at: downloaded, to: zip)
        } catch {
            onOutput(String(localized: "Download failed: \(error.localizedDescription)\n")); return false
        }
        guard let digest = await ToolLocator.capture("/usr/bin/shasum", ["-a", "256", zip.path], timeout: 60)?.split(separator: " ").first,
              digest == sha256 else {
            onOutput(String(localized: "Checksum mismatch: the download was discarded.\n")); return false
        }
        onOutput(String(localized: "Checksum verified. Unpacking…\n"))
        let staging = PythonEnvironment.root.appendingPathComponent("kotlinc-staging", isDirectory: true)
        try? fm.removeItem(at: staging)
        guard await ToolLocator.capture("/usr/bin/ditto", ["-x", "-k", zip.path, staging.path], timeout: 300) != nil else {
            onOutput(String(localized: "Could not unpack the archive.\n")); return false
        }
        try? fm.removeItem(at: directory)
        do { try fm.moveItem(at: staging.appendingPathComponent("kotlinc"), to: directory) } catch {
            onOutput(String(localized: "Unexpected archive layout.\n")); return false
        }
        try? fm.removeItem(at: staging)
        onOutput(String(localized: "Kotlin \(version) installed.\n"))
        return isInstalled
    }

    static func remove() { try? FileManager.default.removeItem(at: directory) }
}
