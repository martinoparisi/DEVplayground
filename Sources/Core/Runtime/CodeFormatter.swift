import Foundation

/// Formats code with tools already on the Mac (never downloads anything). Web languages and SQL are
/// formatted inside the editor with Prettier / sql-formatter; this covers the rest.
/// The tools run in the sandbox like learner code: they only read the text from stdin.
enum CodeFormatter {
    struct Tool: Sendable {
        let candidates: [String]
        let arguments: [String]
    }

    static func tools(for language: String) -> [Tool] {
        let clang = ["--style={BasedOnStyle: LLVM, IndentWidth: 4, ColumnLimit: 100}"]
        switch language {
        case "c": return [Tool(candidates: ["xcrun:clang-format", "clang-format"], arguments: clang + ["--assume-filename=main.c"])]
        case "cpp": return [Tool(candidates: ["xcrun:clang-format", "clang-format"], arguments: clang + ["--assume-filename=main.cpp"])]
        case "java": return [Tool(candidates: ["xcrun:clang-format", "clang-format"], arguments: clang + ["--assume-filename=Main.java"])]
        case "swift": return [Tool(candidates: ["xcrun:swift-format", "swift-format"], arguments: ["format"])]
        case "go": return [Tool(candidates: ["gofmt"], arguments: [])]
        case "rust": return [Tool(candidates: ["rustfmt"], arguments: ["--edition", "2021", "--emit", "stdout", "--quiet"])]
        case "python": return [Tool(candidates: ["ruff"], arguments: ["format", "-"]), Tool(candidates: ["black"], arguments: ["-q", "-"])]
        case "shell": return [Tool(candidates: ["shfmt"], arguments: ["-i", "4"])]
        default: return []
        }
    }

    enum Outcome: Equatable, Sendable {
        case formatted(String)
        /// No formatter is installed for this language.
        case unavailable(String)
        case failed(String)
    }

    static func format(_ text: String, language: String) async -> Outcome {
        let options = tools(for: language)
        for tool in options {
            for candidate in tool.candidates {
                guard let path = await ToolLocator.locate(candidate) else { continue }
                return await run(path, tool.arguments, input: text)
            }
        }
        let names = options.flatMap(\.candidates).map { $0.replacingOccurrences(of: "xcrun:", with: "") }
        return .unavailable(names.isEmpty
            ? String(localized: "No formatter for \(language); the file was re-indented instead.")
            : String(localized: "Install \(Array(Set(names)).sorted().joined(separator: " or ")) to format \(language); the file was re-indented instead."))
    }

    private static func run(_ path: String, _ arguments: [String], input: String) async -> Outcome {
        guard let workspace = try? ExecutionWorkspace.create(files: []) else { return .failed(String(localized: "Could not prepare the formatter.")) }
        defer { workspace.remove() }
        let wrapped = SandboxPolicy.wrap(executable: path, arguments: arguments, mode: .sandboxed, workDirectory: workspace.path, cpuSeconds: 10)
        var environment = CommandRuntime.baseEnvironment(work: workspace.path, toolDirectory: (path as NSString).deletingLastPathComponent, sdk: nil)
        environment["RUFF_CACHE_DIR"] = workspace.path + "/.ruff"
        let spec = ProcessSpec(executable: wrapped.executable, arguments: wrapped.arguments, environment: environment,
                               directory: workspace.path, stdin: input)
        guard let outcome = try? await ProcessRunner.run(spec, limits: ProcessLimits(wallSeconds: 15, memoryBytes: 1 << 30, outputBytes: 4 << 20)) else {
            return .failed(String(localized: "The formatter could not be started."))
        }
        guard outcome.termination == .exited(0), !outcome.stdout.isEmpty || input.isEmpty else {
            let message = workspace.clean(outcome.stderr).split(whereSeparator: \.isNewline).first.map(String.init) ?? String(localized: "The formatter reported an error.")
            return .failed(String(localized: "Not formatted: \(message)"))
        }
        return .formatted(outcome.stdout)
    }
}
