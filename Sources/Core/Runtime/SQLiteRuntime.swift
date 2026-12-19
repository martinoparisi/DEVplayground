import Foundation
import SQLite3

/// Built-in SQL runtime: runs a script against a fresh in-memory SQLite database inside the app process.
/// It needs no external tools and cannot touch other files (see `SQLEngine` hardening).
struct SQLiteRuntime: LanguageRuntime {
    let id = "sqlite"
    let displayName = "SQL (SQLite, built-in)"
    let editorLanguage = "sql"
    let defaultEntry = "query.sql"
    let helloWorld = "CREATE TABLE greetings (id INTEGER PRIMARY KEY, message TEXT);\nINSERT INTO greetings (message) VALUES ('Hello from SQL!');\nSELECT * FROM greetings;\n"
    let install = InstallGuide(summary: String(localized: "Built into Dev Playground. PostgreSQL and MySQL can run through Docker."), commands: [], url: URL(string: "https://www.sqlite.org/lang.html"))
    var usesProcesses: Bool { false }
    static let setupFile = "setup.sql"

    func detect() async -> RuntimeAvailability {
        .available(version: "SQLite " + String(cString: sqlite3_libversion()), path: "built-in")
    }

    func execute(_ request: ExecutionRequest, onOutput: @escaping @Sendable (OutputEvent) -> Void) async -> ExecutionResult {
        let script = request.files.first { $0.name == request.entry }?.contents ?? ""
        let engine: SQLEngine
        do { engine = try SQLEngine() } catch { return .failure(.internalError("\(error)")) }
        // A `setup.sql` file (sample dataset) runs first and silently.
        if let setup = request.files.first(where: { $0.name == Self.setupFile }), setup.name != request.entry {
            let prepared = engine.run(setup.contents, timeout: 20, maxRows: 0)
            if let error = prepared.error { return .failure(.internalError(String(localized: "Dataset failed to load: \(error.message)"))) }
        }
        onOutput(.status("Running…"))
        let output = await withTaskCancellationHandler {
            await Task.detached { engine.run(script, timeout: request.limits.wallSeconds) }.value
        } onCancel: {
            engine.interrupt()
        }
        var result = ExecutionResult(outcome: .success, mode: request.mode)
        result.runDuration = output.duration
        result.stdout = Self.render(output)
        if !result.stdout.isEmpty { onOutput(.stdout(result.stdout + "\n")) }
        if let error = output.error {
            result.outcome = output.interrupted ? (Task.isCancelled ? .cancelled : .timedOut) : .exitFailure
            result.exitCode = 1
            result.stderr = "Error: \(error.message)" + (output.failedStatement.map { "\nIn statement: \($0)" } ?? "")
            onOutput(.stderr(result.stderr + "\n"))
        } else {
            result.exitCode = 0
        }
        return result
    }

    static func render(_ output: SQLRunOutput) -> String {
        output.results.map { r in
            r.isQuery ? SQLTableFormatter.format(columns: r.columns, rows: r.rows)
                : "\(r.changes) row\(r.changes == 1 ? "" : "s") affected"
        }.joined(separator: "\n\n")
    }
}
