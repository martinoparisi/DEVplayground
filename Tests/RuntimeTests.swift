import Foundation
import Testing

private func run(_ runtime: some LanguageRuntime, _ code: String, file: String? = nil, stdin: String = "",
                 limits: ExecutionLimits = .default, mode: ExecutionMode = .sandboxed) async -> ExecutionResult {
    let name = file ?? runtime.defaultEntry
    let request = ExecutionRequest(files: [SourceFile(name: name, language: runtime.editorLanguage, contents: code)],
                                   entry: name, stdin: stdin, limits: limits, mode: mode)
    return await runtime.execute(request) { _ in }
}

private func available(_ runtime: some LanguageRuntime) async -> Bool { await runtime.detect().isAvailable }

@Suite("Language runtimes")
struct LanguageRuntimeTests {
    @Test func pythonRunsAndReadsStdin() async throws {
        try #require(await available(RuntimeCatalog.python))
        let result = await run(RuntimeCatalog.python, "name = input()\nprint(f'Hello, {name}!')", stdin: "Ada\n")
        #expect(result.outcome == .success)
        #expect(result.stdout == "Hello, Ada!\n")
        #expect(result.exitCode == 0)
    }

    @Test func pythonRuntimeErrorProducesDiagnostic() async throws {
        try #require(await available(RuntimeCatalog.python))
        let result = await run(RuntimeCatalog.python, "x = 1\nprint(y)\n")
        #expect(result.outcome == .exitFailure)
        #expect(result.stderr.contains("NameError"))
        #expect(result.diagnostics.first?.line == 2)
        #expect(ErrorExplainer.explain(result.stderr) != nil)
    }

    @Test func nodeRuns() async throws {
        try #require(await available(RuntimeCatalog.node))
        let result = await run(RuntimeCatalog.node, "const xs = [1, 2, 3];\nconsole.log(xs.map(x => x * 2).join(','));")
        #expect(result.outcome == .success)
        #expect(result.stdout == "2,4,6\n")
    }

    @Test func nodeErrorLocatesLine() async throws {
        try #require(await available(RuntimeCatalog.node))
        let result = await run(RuntimeCatalog.node, "const a = 1;\nconsole.log(b);\n")
        #expect(result.outcome == .exitFailure)
        #expect(result.diagnostics.first?.line == 2)
    }

    @Test func typescriptRuns() async throws {
        try #require(await available(RuntimeCatalog.typescript))
        let result = await run(RuntimeCatalog.typescript, "function double(n: number): number { return n * 2 }\nconsole.log(double(21))\n")
        #expect(result.outcome == .success)
        #expect(result.stdout == "42\n")
    }

    @Test func cCompilesAndRuns() async throws {
        try #require(await available(RuntimeCatalog.c))
        let result = await run(RuntimeCatalog.c, "#include <stdio.h>\nint main(void){ int a, b; scanf(\"%d %d\", &a, &b); printf(\"%d\\n\", a + b); return 0; }", stdin: "2 3")
        #expect(result.outcome == .success)
        #expect(result.stdout == "5\n")
        #expect(result.compileDuration > 0)
    }

    @Test func cCompileErrorHasDiagnostics() async throws {
        try #require(await available(RuntimeCatalog.c))
        let result = await run(RuntimeCatalog.c, "#include <stdio.h>\nint main(void) {\n  printf(\"hi\")\n  return 0;\n}\n")
        #expect(result.outcome == .compileError)
        #expect(result.diagnostics.contains { $0.severity == .error && $0.file == "main.c" })
        #expect(!result.compileOutput.contains("DevPlaygroundRuns"), "temporary paths are stripped")
    }

    @Test func cSegfaultIsReportedAsSignal() async throws {
        try #require(await available(RuntimeCatalog.c))
        let result = await run(RuntimeCatalog.c, "int main(void){ volatile int *p = 0; return *p; }")
        if case .signaled = result.outcome {} else { Issue.record("expected a signal, got \(result.outcome)") }
    }

    @Test func cppRuns() async throws {
        try #require(await available(RuntimeCatalog.cpp))
        let result = await run(RuntimeCatalog.cpp, "#include <iostream>\n#include <vector>\nint main(){ std::vector<int> v{1,2,3}; int s=0; for(int x: v) s+=x; std::cout << s << \"\\n\"; }")
        #expect(result.outcome == .success)
        #expect(result.stdout == "6\n")
    }

    @Test func javaRuns() async throws {
        try #require(await available(RuntimeCatalog.java))
        let result = await run(RuntimeCatalog.java, RuntimeCatalog.java.helloWorld)
        #expect(result.outcome == .success)
        #expect(result.stdout == "Hello from Java!\n")
    }

    @Test func swiftCompilesAndRuns() async throws {
        try #require(await available(RuntimeCatalog.swift))
        let result = await run(RuntimeCatalog.swift, "let xs = [3, 1, 2]\nprint(xs.sorted())\n")
        #expect(result.outcome == .success)
        #expect(result.stdout == "[1, 2, 3]\n")
    }

    @Test func bashRuns() async throws {
        let result = await run(RuntimeCatalog.bash, "for i in 1 2 3; do echo \"line $i\"; done")
        #expect(result.outcome == .success)
        #expect(result.stdout == "line 1\nline 2\nline 3\n")
    }

    @Test func helloWorldsOfAvailableRuntimesWork() async throws {
        for runtime in RuntimeCatalog.all where await available(runtime) {
            let result = await run(runtime, runtime.helloWorld)
            #expect(result.outcome == .success, "\(runtime.id): \(result.stderr) \(result.compileOutput)")
            #expect(result.stdout.contains("Hello from") || result.stdout.contains("Hello"), "\(runtime.id) printed \(result.stdout)")
        }
    }
}

@Suite("Execution limits and sandbox")
struct SandboxTests {
    @Test func infiniteLoopTimesOut() async throws {
        var limits = ExecutionLimits.default
        limits.wallSeconds = 1
        let start = Date()
        let result = await run(RuntimeCatalog.python, "while True:\n    pass\n", limits: limits)
        #expect(result.outcome == .timedOut || result.outcome == .signaled(SIGXCPU))
        #expect(Date().timeIntervalSince(start) < 5)
    }

    @Test func memoryLimitKillsProcess() async throws {
        var limits = ExecutionLimits.default
        limits.memoryMB = 64
        let result = await run(RuntimeCatalog.python, "data = []\nwhile True:\n    data.append(bytearray(10_000_000))\n", limits: limits)
        #expect(result.outcome == .memoryLimit)
    }

    @Test func outputLimitStopsFlood() async throws {
        var limits = ExecutionLimits.default
        limits.outputKB = 16
        let result = await run(RuntimeCatalog.python, "while True:\n    print('x' * 100)\n", limits: limits)
        #expect(result.outcome == .outputLimit)
        #expect(result.stdout.utf8.count <= 16 * 1024)
    }

    @Test func cancellationStopsTheProcessTree() async throws {
        let task = Task { await run(RuntimeCatalog.bash, "sleep 30 & sleep 30; echo never") }
        try await Task.sleep(for: .milliseconds(400))
        task.cancel()
        let result = await task.value
        #expect(result.outcome == .cancelled)
        #expect(!result.stdout.contains("never"))
    }

    @Test func homeFolderIsNotReadable() async throws {
        let code = "import os\ntry:\n    os.listdir(os.path.join('\(NSHomeDirectory())', 'Documents'))\n    print('READ')\nexcept PermissionError:\n    print('DENIED')\n"
        let result = await run(RuntimeCatalog.python, code)
        #expect(result.stdout == "DENIED\n")
    }

    @Test func writesOutsideWorkspaceAreBlocked() async throws {
        let target = NSHomeDirectory() + "/devplayground-sandbox-probe.txt"
        let code = "try:\n    open('\(target)', 'w').write('x')\n    print('WROTE')\nexcept PermissionError:\n    print('DENIED')\nopen('local.txt', 'w').write('ok')\nprint(open('local.txt').read())\n"
        let result = await run(RuntimeCatalog.python, code)
        #expect(result.stdout == "DENIED\nok\n")
        #expect(!FileManager.default.fileExists(atPath: target))
    }

    @Test func networkIsBlocked() async throws {
        let code = "import socket\ntry:\n    socket.create_connection(('1.1.1.1', 80), 2)\n    print('ONLINE')\nexcept OSError:\n    print('OFFLINE')\n"
        let result = await run(RuntimeCatalog.python, code)
        #expect(result.stdout == "OFFLINE\n")
    }

    @Test func workspaceIsRemovedAfterRun() async throws {
        // Printed reversed so the output path-cleaning does not rewrite it.
        let result = await run(RuntimeCatalog.python, "import os\nprint(os.getcwd()[::-1])")
        let dir = String(result.stdout.trimmingCharacters(in: .whitespacesAndNewlines).reversed())
        #expect(dir.contains("DevPlaygroundRuns"))
        #expect(!dir.isEmpty)
        #expect(!FileManager.default.fileExists(atPath: dir))
    }

    @Test func fileNamesCannotEscapeWorkspace() async throws {
        let request = ExecutionRequest(files: [SourceFile(name: "../escape.py", language: "python", contents: "")], entry: "../escape.py")
        let result = await RuntimeCatalog.python.execute(request) { _ in }
        if case .internalError = result.outcome {} else { Issue.record("expected rejection, got \(result.outcome)") }
    }

    @Test func interactiveInputReachesProgram() async throws {
        let channel = InputChannel()
        let request = ExecutionRequest(files: [SourceFile(name: "main.py", language: "python", contents: "a = input('a? ')\nb = input('b? ')\nprint(int(a) + int(b))")],
                                       entry: "main.py", input: channel)
        let task = Task { await RuntimeCatalog.python.execute(request) { _ in } }
        try await Task.sleep(for: .milliseconds(200))
        channel.send("4\n")
        channel.send("5\n")
        let result = await task.value
        #expect(result.stdout.hasSuffix("9\n"))
    }
}

@Suite("SQL engine")
struct SQLEngineTests {
    @Test func runsScriptsAndCollectsResults() throws {
        let engine = try SQLEngine()
        let out = engine.run("CREATE TABLE t(a INTEGER, b TEXT); INSERT INTO t VALUES (1,'x'),(2,'y'); SELECT * FROM t ORDER BY a;")
        #expect(out.error == nil)
        #expect(out.results.count == 3)
        #expect(out.results[1].changes == 2)
        #expect(out.lastQuery?.rows == [[.integer(1), .text("x")], [.integer(2), .text("y")]])
    }

    @Test func attachAndVacuumIntoAreDenied() throws {
        let engine = try SQLEngine()
        let path = NSTemporaryDirectory() + "dp-attach-probe.sqlite"
        #expect(engine.run("ATTACH DATABASE '\(path)' AS other").error != nil)
        _ = engine.run("CREATE TABLE t(x)")
        #expect(engine.run("VACUUM INTO '\(path)'").error != nil)
        #expect(!FileManager.default.fileExists(atPath: path))
    }

    @Test func runawayQueryIsInterrupted() throws {
        let engine = try SQLEngine()
        let out = engine.run("WITH RECURSIVE c(x) AS (SELECT 1 UNION ALL SELECT x + 1 FROM c) SELECT COUNT(*) FROM c;", timeout: 0.5)
        #expect(out.interrupted)
    }

    @Test func reportsErrorsWithStatement() throws {
        let engine = try SQLEngine()
        let out = engine.run("SELECT 1; SELECT * FROM missing;")
        #expect(out.results.count == 1)
        #expect(out.error?.message.contains("no such table") == true)
        #expect(out.failedStatement == "SELECT * FROM missing;")
    }

    @Test func schemaIntrospection() throws {
        let engine = try SQLEngine()
        _ = engine.run("CREATE TABLE a(id INTEGER PRIMARY KEY, name TEXT NOT NULL); CREATE TABLE b(id INTEGER PRIMARY KEY, a_id INTEGER REFERENCES a(id)); INSERT INTO a(name) VALUES ('x');")
        let schema = engine.schema()
        #expect(schema.map(\.name) == ["a", "b"])
        #expect(schema[0].rowCount == 1)
        #expect(schema[0].columns.first?.primaryKey == true)
        #expect(schema[1].foreignKeys.first?.table == "a")
    }

    @Test func sqlRuntimeFormatsTables() async throws {
        let result = await run(RuntimeCatalog.sqlite, "SELECT 1 AS one, 'two' AS two;")
        #expect(result.outcome == .success)
        #expect(result.stdout.contains("| one | two |"))
    }
}

@Suite("Diagnostics")
struct DiagnosticTests {
    @Test func parsesClangJavacGoRust() {
        let output = """
        main.c:4:3: error: expected ';' after expression
        Main.java:3: error: ';' expected
        ./main.go:5:2: undefined: x
        error[E0425]: cannot find value `y` in this scope
         --> main.rs:3:13
        """
        let d = DiagnosticParser.parse(output, files: ["main.c", "Main.java", "main.go", "main.rs"])
        #expect(d.map(\.line) == [4, 3, 5, 3])
        #expect(d.map(\.file) == ["main.c", "Main.java", "main.go", "main.rs"])
    }

    @Test func ignoresFilesThatAreNotTheLearners() {
        let d = DiagnosticParser.parse("/usr/include/stdio.h:10:1: warning: something", files: ["main.c"])
        #expect(d.isEmpty)
    }

    @Test func utf8SplitterKeepsIncompleteSequences() {
        var data = Data("ciao è".utf8)
        let tail = data.removeLast()
        var buffer = data
        let first = UTF8Splitter.takeValidPrefix(&buffer)
        #expect(first == "ciao ")
        buffer.append(tail)
        #expect(UTF8Splitter.takeValidPrefix(&buffer) == "è")
    }
}
