import Foundation

enum SQLDialect: String, Sendable, Hashable {
    case postgres, mysql
}

/// A database server Dev Playground can run in a Docker container (optional, see `Docker`).
struct SQLServer: Sendable, Hashable, Identifiable {
    let id: String
    let dialect: SQLDialect
    let displayName: String
    let container: ContainerSpec
    let processName: String

    var containerName: String { "devplayground-\(id)" }
    var volumeName: String { "devplayground-\(id)-data" }

    static let postgres = SQLServer(id: "postgres", dialect: .postgres, displayName: "PostgreSQL",
                                    container: ContainerSpec(image: "postgres:16-alpine", approximateSize: "≈ 410 MB"),
                                    processName: "postgres")
    static let mysql = SQLServer(id: "mysql", dialect: .mysql, displayName: "MySQL",
                                 container: ContainerSpec(image: "mysql:8.4", approximateSize: "≈ 1.1 GB"),
                                 processName: "mysqld")
    static let all = [postgres, mysql]

    static func named(_ id: String) -> SQLServer? { all.first { $0.id == id } }

    /// Databases learners use are always prefixed, so the `learner` account can only reach them.
    static func isValidDatabaseName(_ name: String) -> Bool {
        name.wholeMatch(of: /dp_[a-z0-9_]{1,48}/) != nil
    }
}

/// Splits a script into statements, respecting quotes, comments and PostgreSQL dollar quoting.
/// Client meta-commands (psql `\…`, mysql `system`/`source`…) are rejected: only SQL reaches the server.
enum SQLScriptSplitter {
    struct Failure: Error, Equatable { let message: String }

    static func split(_ script: String, dialect: SQLDialect) throws -> [String] {
        let chars = Array(script)
        var statements: [String] = []
        var current = ""
        var hasContent = false
        var i = 0

        func peek(_ offset: Int) -> Character? { i + offset < chars.count ? chars[i + offset] : nil }
        func flush() throws {
            let text = current.trimmingCharacters(in: .whitespacesAndNewlines)
            if hasContent && !text.isEmpty {
                if dialect == .mysql, let first = text.split(whereSeparator: { $0.isWhitespace }).first?.lowercased(),
                   ["system", "source", "tee", "notee", "delimiter", "connect", "pager", "edit"].contains(first) {
                    throw Failure(message: "“\(first)” is a mysql client command, not SQL. Only SQL statements are supported here.")
                }
                statements.append(text)
            }
            current = ""
            hasContent = false
        }
        func consumeQuoted(_ quote: Character, backslashEscapes: Bool) {
            current.append(chars[i]); i += 1
            while i < chars.count {
                let c = chars[i]
                current.append(c); i += 1
                if backslashEscapes && c == "\\", i < chars.count { current.append(chars[i]); i += 1; continue }
                if c == quote {
                    if i < chars.count && chars[i] == quote { current.append(chars[i]); i += 1; continue }
                    return
                }
            }
        }

        while i < chars.count {
            let c = chars[i]
            if (c == "-" && peek(1) == "-") || (dialect == .mysql && c == "#") {
                while i < chars.count && chars[i] != "\n" { current.append(chars[i]); i += 1 }
                continue
            }
            if c == "/" && peek(1) == "*" {
                var depth = 0
                while i < chars.count {
                    if chars[i] == "/" && peek(1) == "*" && (depth == 0 || dialect == .postgres) {
                        depth += 1; current += "/*"; i += 2; continue
                    }
                    if chars[i] == "*" && peek(1) == "/" {
                        depth -= 1; current += "*/"; i += 2
                        if depth == 0 { break }
                        continue
                    }
                    current.append(chars[i]); i += 1
                }
                continue
            }
            switch c {
            case "'":
                let escaped = dialect == .mysql || (i > 0 && "eE".contains(chars[i - 1]) && (i < 2 || !(chars[i - 2].isLetter || chars[i - 2].isNumber || chars[i - 2] == "_")))
                hasContent = true
                consumeQuoted("'", backslashEscapes: escaped)
            case "\"":
                hasContent = true
                consumeQuoted("\"", backslashEscapes: dialect == .mysql)
            case "`" where dialect == .mysql:
                hasContent = true
                consumeQuoted("`", backslashEscapes: false)
            case "$" where dialect == .postgres:
                // $tag$ … $tag$ (tag may be empty); `$1` parameters are not dollar quotes.
                var j = i + 1
                while j < chars.count, chars[j].isLetter || chars[j] == "_" || (j > i + 1 && chars[j].isNumber) { j += 1 }
                if j < chars.count, chars[j] == "$", !(i > 0 && (chars[i - 1].isLetter || chars[i - 1].isNumber || chars[i - 1] == "_")) {
                    let tag = String(chars[i...j])
                    current += tag; i = j + 1
                    hasContent = true
                    while i < chars.count {
                        if chars[i] == "$", String(chars[i..<min(chars.count, i + tag.count)]) == tag {
                            current += tag; i += tag.count; break
                        }
                        current.append(chars[i]); i += 1
                    }
                } else {
                    current.append(c); i += 1
                }
            case ";":
                i += 1
                try flush()
            case "\\":
                throw Failure(message: dialect == .postgres
                    ? "psql meta-commands such as \\d aren't supported here. Query information_schema (or the schema panel) instead."
                    : "mysql client commands such as \\G aren't supported here. End statements with a semicolon.")
            default:
                if !c.isWhitespace { hasContent = true }
                current.append(c); i += 1
            }
        }
        try flush()
        return statements
    }
}

/// Starts, bootstraps and talks to the PostgreSQL/MySQL containers.
///
/// Learner SQL runs as the unprivileged `learner` account, which can only use `dp_…` databases.
/// The servers have no network (`--network none`); the app reaches them with `docker exec` and the
/// official command-line clients, whose shell-escape commands are disabled or rejected.
actor SQLServerManager {
    static let shared = SQLServerManager()

    private var ready: Set<String> = []
    private var starting: [String: Task<Void, Error>] = [:]

    struct ServerError: Error, CustomStringConvertible { let description: String }

    func isRunning(_ server: SQLServer) async -> Bool {
        await Docker.run(["inspect", "-f", "{{.State.Running}}", server.containerName], timeout: 10)?
            .trimmingCharacters(in: .whitespacesAndNewlines) == "true"
    }

    func ensureRunning(_ server: SQLServer) async throws {
        if ready.contains(server.id), await isRunning(server) { return }
        ready.remove(server.id)
        if let task = starting[server.id] { return try await task.value }
        let task = Task { try await self.start(server) }
        starting[server.id] = task
        defer { starting[server.id] = nil }
        try await task.value
        ready.insert(server.id)
    }

    private func start(_ server: SQLServer) async throws {
        guard case .ready = await Docker.state() else { throw ServerError(description: String(localized: "Docker is not running.")) }
        guard await Docker.hasImage(server.container.image) else {
            throw ServerError(description: String(localized: "The \(server.container.image) image has not been downloaded. Open Settings › Runtimes."))
        }
        let state = await Docker.run(["inspect", "-f", "{{.State.Running}}", server.containerName], timeout: 10)?
            .trimmingCharacters(in: .whitespacesAndNewlines)
        switch state {
        case "true": break
        case "false":
            guard await Docker.run(["start", server.containerName]) != nil else { throw ServerError(description: String(localized: "Could not start \(server.displayName).")) }
        default:
            var args = ["run", "-d", "--name", server.containerName, "--network", "none", "--memory", "1024m", "--memory-swap", "1024m",
                        "--cpus", "2", "--pids-limit", "512", "--security-opt", "no-new-privileges",
                        "--label", "devplayground=server"]
            switch server.dialect {
            case .postgres:
                args += ["-e", "POSTGRES_HOST_AUTH_METHOD=trust", "-v", "\(server.volumeName):/var/lib/postgresql/data", server.container.image]
            case .mysql:
                args += ["-e", "MYSQL_ALLOW_EMPTY_PASSWORD=yes", "-v", "\(server.volumeName):/var/lib/mysql", server.container.image,
                         "--performance-schema=OFF", "--innodb-buffer-pool-size=64M", "--skip-name-resolve"]
            }
            guard await Docker.run(args, timeout: 120) != nil else { throw ServerError(description: String(localized: "Could not create the \(server.displayName) container.")) }
        }
        // The official images run a temporary server while initialising; the real one is PID 1.
        let deadline = Date().addingTimeInterval(120)
        while Date() < deadline {
            let comm = await Docker.run(["exec", server.containerName, "cat", "/proc/1/comm"], timeout: 10)?
                .trimmingCharacters(in: .whitespacesAndNewlines)
            if comm == server.processName {
                let ping = server.dialect == .postgres
                    ? ["exec", server.containerName, "pg_isready", "-q", "-U", "postgres"]
                    : ["exec", server.containerName, "mysqladmin", "ping", "--silent", "-uroot"]
                if await Docker.run(ping, timeout: 10) != nil { break }
            }
            try await Task.sleep(for: .milliseconds(400))
        }
        guard await admin(server, server.dialect == .postgres
            ? "DO $$ BEGIN IF NOT EXISTS (SELECT FROM pg_roles WHERE rolname = 'learner') THEN CREATE ROLE learner LOGIN; END IF; END $$;"
            : "CREATE USER IF NOT EXISTS 'learner'@'localhost'; GRANT ALL ON `dp\\_%`.* TO 'learner'@'localhost';") != nil else {
            throw ServerError(description: "\(server.displayName) did not become ready.")
        }
    }

    func stop(_ server: SQLServer) async {
        ready.remove(server.id)
        await Docker.run(["stop", server.containerName], timeout: 60)
    }

    /// Deletes the container and its data volume.
    func reset(_ server: SQLServer) async {
        ready.remove(server.id)
        await Docker.run(["rm", "-f", server.containerName], timeout: 60)
        await Docker.run(["volume", "rm", "-f", server.volumeName], timeout: 60)
    }

    /// Runs administrative SQL as the server's superuser (only fixed, app-written statements).
    @discardableResult
    private func admin(_ server: SQLServer, _ sql: String) async -> String? {
        switch server.dialect {
        case .postgres:
            await Docker.run(["exec", "-u", "postgres", server.containerName, "psql", "-X", "-q", "-At", "-U", "postgres",
                              "-v", "ON_ERROR_STOP=1", "-c", sql], timeout: 60)
        case .mysql:
            await Docker.run(["exec", server.containerName, "mysql", "-uroot", "--batch", "--skip-column-names", "-e", sql], timeout: 60)
        }
    }

    func createDatabase(_ server: SQLServer, name: String) async throws {
        guard SQLServer.isValidDatabaseName(name) else { throw ServerError(description: String(localized: "Invalid database name.")) }
        try await ensureRunning(server)
        let sql = server.dialect == .postgres ? "CREATE DATABASE \(name) OWNER learner" : "CREATE DATABASE IF NOT EXISTS \(name)"
        guard await admin(server, sql) != nil else { throw ServerError(description: String(localized: "Could not create database \(name).")) }
    }

    func dropDatabase(_ server: SQLServer, name: String) async {
        guard SQLServer.isValidDatabaseName(name) else { return }
        await admin(server, server.dialect == .postgres ? "DROP DATABASE IF EXISTS \(name) WITH (FORCE)" : "DROP DATABASE IF EXISTS \(name)")
    }

    func databases(_ server: SQLServer) async -> [String] {
        guard (try? await ensureRunning(server)) != nil else { return [] }
        let sql = server.dialect == .postgres
            ? "SELECT datname FROM pg_database WHERE datname LIKE 'dp\\_%' ORDER BY 1"
            : "SELECT schema_name FROM information_schema.schemata WHERE schema_name LIKE 'dp\\_%' ORDER BY 1"
        return (await admin(server, sql) ?? "").split(whereSeparator: \.isNewline).map(String.init).filter(SQLServer.isValidDatabaseName)
    }

    /// Creates a throwaway database, runs `body`, and drops it.
    func withScratchDatabase<T: Sendable>(_ server: SQLServer, _ body: @Sendable (String) async throws -> T) async throws -> T {
        let name = "dp_tmp_" + UUID().uuidString.prefix(12).lowercased().replacingOccurrences(of: "-", with: "")
        try await createDatabase(server, name: name)
        do {
            let value = try await body(name)
            await dropDatabase(server, name: name)
            return value
        } catch {
            await dropDatabase(server, name: name)
            throw error
        }
    }

    // MARK: Learner SQL

    func run(_ server: SQLServer, database: String, script: String, timeout: TimeInterval, maxRows: Int = 2_000) async -> SQLRunOutput {
        var output = SQLRunOutput()
        let start = Date()
        defer { output.duration = Date().timeIntervalSince(start) }
        let statements: [String]
        do { statements = try SQLScriptSplitter.split(script, dialect: server.dialect) } catch let failure as SQLScriptSplitter.Failure {
            output.error = SQLiteError(code: 1, message: failure.message); return output
        } catch { output.error = SQLiteError(code: 1, message: "\(error)"); return output }
        guard !statements.isEmpty else { return output }
        guard SQLServer.isValidDatabaseName(database) else { output.error = SQLiteError(code: 1, message: String(localized: "Invalid database name.")); return output }
        do { try await ensureRunning(server) } catch { output.error = SQLiteError(code: 1, message: "\(error)"); return output }
        guard let cli = await Docker.cli() else { output.error = SQLiteError(code: 1, message: String(localized: "Docker is not installed.")); return output }

        let marker = "__dp_" + UUID().uuidString.prefix(8).lowercased().replacingOccurrences(of: "-", with: "") + "__"
        let nullMarker = "\u{2400}NULL\u{2400}"
        let milliseconds = Int(timeout * 1000)
        var arguments: [String]
        var stdin = ""
        switch server.dialect {
        case .postgres:
            arguments = ["exec", "-i", "-u", "postgres", "-e", "PGOPTIONS=-c statement_timeout=\(milliseconds)", server.containerName,
                         "psql", "-X", "-U", "learner", "-d", database, "-v", "ON_ERROR_STOP=1", "--csv", "-P", "null=" + nullMarker]
            for statement in statements { arguments += ["-c", statement, "-c", "\\echo " + marker] }
        case .mysql:
            arguments = ["exec", "-i", "-u", "mysql", server.containerName, "mysql", "-ulearner", "--batch", "--database=" + database,
                         "--system-command=OFF", "--init-command=SET SESSION max_execution_time=\(milliseconds)"]
            stdin = statements.map { $0 + ";\nSELECT ROW_COUNT() AS \(marker);\n" }.joined()
        }
        let spec = ProcessSpec(executable: cli, arguments: arguments, environment: Docker.environment,
                               directory: NSTemporaryDirectory(), stdin: stdin)
        guard let outcome = try? await ProcessRunner.run(spec, limits: ProcessLimits(wallSeconds: timeout + 15, memoryBytes: nil, outputBytes: 32 << 20)) else {
            output.error = SQLiteError(code: 1, message: String(localized: "Could not reach \(server.displayName).")); return output
        }

        let parsed = server.dialect == .postgres
            ? Self.parsePostgres(outcome.stdout, marker: marker, nullMarker: nullMarker, statements: statements, maxRows: maxRows)
            : Self.parseMySQL(outcome.stdout, marker: marker, statements: statements, maxRows: maxRows)
        output.results = parsed
        if outcome.termination == .timedOut {
            output.error = SQLiteError(code: 1, message: String(localized: "Time limit exceeded."))
            output.interrupted = true
        } else if outcome.termination != .exited(0) {
            let message = Self.cleanError(outcome.stderr, dialect: server.dialect)
            output.error = SQLiteError(code: 1, message: message.isEmpty ? String(localized: "The server reported an error.") : message)
            output.interrupted = message.contains("statement timeout") || message.contains("maximum statement execution time")
            if parsed.count < statements.count { output.failedStatement = statements[parsed.count] }
        }
        return output
    }

    static func cleanError(_ stderr: String, dialect: SQLDialect) -> String {
        let lines = stderr.split(whereSeparator: \.isNewline).map(String.init)
        switch dialect {
        case .postgres:
            guard let first = lines.firstIndex(where: { $0.contains("ERROR:") }) else { return stderr.trimmingCharacters(in: .whitespacesAndNewlines) }
            let head = lines[first].replacing(/^.*?ERROR:\s+/, with: "")
            return ([head] + lines[(first + 1)...]).joined(separator: "\n")
        case .mysql:
            return lines.filter { $0.hasPrefix("ERROR") }
                .map { $0.replacing(#/ at line \d+/#, with: "") }
                .joined(separator: "\n")
        }
    }

    static func parsePostgres(_ stdout: String, marker: String, nullMarker: String, statements: [String], maxRows: Int) -> [SQLStatementResult] {
        let segments = stdout.components(separatedBy: marker + "\n").dropLast()
        return segments.enumerated().map { index, segment in
            let text = segment.hasSuffix("\n") ? String(segment.dropLast()) : segment
            let sql = index < statements.count ? statements[index] : ""
            if text.isEmpty || text.wholeMatch(of: /[A-Z][A-Z ]*( \d+)*/) != nil {
                let affected = ["INSERT", "UPDATE", "DELETE", "MERGE", "COPY"].contains { text.hasPrefix($0) }
                    ? Int(text.split(separator: " ").last ?? "") ?? 0 : 0
                return SQLStatementResult(id: index, sql: sql, columns: [], rows: [], changes: affected, truncated: false)
            }
            let records = CSV.parse(text)
            let rows = records.dropFirst().prefix(maxRows).map { $0.map { $0 == nullMarker ? SQLValue.null : .text($0) } }
            return SQLStatementResult(id: index, sql: sql, columns: records.first ?? [], rows: Array(rows), changes: 0,
                                      truncated: records.count - 1 > maxRows, returnsRows: true)
        }
    }

    static func parseMySQL(_ stdout: String, marker: String, statements: [String], maxRows: Int) -> [SQLStatementResult] {
        let lines = stdout.split(separator: "\n", omittingEmptySubsequences: false).map(String.init)
        var results: [SQLStatementResult] = []
        var segment: [String] = []
        var i = 0
        while i < lines.count {
            if lines[i] == marker, i + 1 < lines.count, let count = Int(lines[i + 1]) {
                let index = results.count
                let sql = index < statements.count ? statements[index] : ""
                if segment.isEmpty {
                    // ROW_COUNT() is -1 after a query: an empty result set (mysql prints no header for it).
                    results.append(SQLStatementResult(id: index, sql: sql, columns: [], rows: [], changes: max(count, 0),
                                                      truncated: false, returnsRows: count == -1))
                } else {
                    let columns = segment[0].components(separatedBy: "\t").map(unescapeMySQL)
                    let rows = segment.dropFirst().prefix(maxRows).map { line in
                        line.components(separatedBy: "\t").map { $0 == "NULL" ? SQLValue.null : .text(unescapeMySQL($0)) }
                    }
                    results.append(SQLStatementResult(id: index, sql: sql, columns: columns, rows: Array(rows), changes: 0,
                                                      truncated: segment.count - 1 > maxRows, returnsRows: true))
                }
                segment = []
                i += 2
                continue
            }
            if !(lines[i].isEmpty && i == lines.count - 1) { segment.append(lines[i]) }
            i += 1
        }
        return results
    }

    static func unescapeMySQL(_ value: String) -> String {
        guard value.contains("\\") else { return value }
        var out = ""
        var escaping = false
        for c in value {
            if escaping {
                switch c { case "n": out.append("\n"); case "t": out.append("\t"); case "0": out.append("\0"); default: out.append(c) }
                escaping = false
            } else if c == "\\" { escaping = true } else { out.append(c) }
        }
        return out
    }

    // MARK: Schema

    func schema(_ server: SQLServer, database: String) async -> [TableSchema] {
        let scope = server.dialect == .postgres ? "'public'" : "DATABASE()"
        let pk = server.dialect == .postgres
            ? """
              EXISTS (SELECT 1 FROM information_schema.table_constraints tc JOIN information_schema.key_column_usage k
                ON tc.constraint_name = k.constraint_name AND tc.table_schema = k.table_schema AND tc.table_name = k.table_name
                WHERE tc.constraint_type = 'PRIMARY KEY' AND tc.table_schema = c.table_schema AND tc.table_name = c.table_name
                AND k.column_name = c.column_name)
              """
            : "c.column_key = 'PRI'"
        let fks = server.dialect == .postgres
            ? """
              SELECT kcu.table_name, kcu.column_name, ccu.table_name, ccu.column_name FROM information_schema.table_constraints tc
              JOIN information_schema.key_column_usage kcu ON tc.constraint_name = kcu.constraint_name AND tc.table_schema = kcu.table_schema
              JOIN information_schema.constraint_column_usage ccu ON ccu.constraint_name = tc.constraint_name AND ccu.table_schema = tc.table_schema
              WHERE tc.constraint_type = 'FOREIGN KEY' AND tc.table_schema = 'public'
              """
            : """
              SELECT table_name, column_name, referenced_table_name, referenced_column_name FROM information_schema.key_column_usage
              WHERE table_schema = DATABASE() AND referenced_table_name IS NOT NULL
              """
        let script = """
            SELECT c.table_name, t.table_type, c.column_name, c.data_type, c.is_nullable, \(pk) AS pk
            FROM information_schema.columns c JOIN information_schema.tables t
              ON t.table_schema = c.table_schema AND t.table_name = c.table_name
            WHERE c.table_schema = \(scope) ORDER BY c.table_name, c.ordinal_position;
            \(fks);
            """
        let output = await run(server, database: database, script: script, timeout: 20, maxRows: 10_000)
        guard output.error == nil, output.results.count == 2 else { return [] }
        let columnRows = output.results[0].rows.map { $0.map(\.description) }
        let fkRows = output.results[1].rows.map { $0.map(\.description) }
        var order: [String] = []
        var grouped: [String: (kind: String, columns: [TableSchema.Column])] = [:]
        for row in columnRows where row.count == 6 {
            if grouped[row[0]] == nil { order.append(row[0]); grouped[row[0]] = (row[1].contains("VIEW") ? "view" : "table", []) }
            grouped[row[0]]?.columns.append(TableSchema.Column(name: row[2], type: row[3], primaryKey: row[5] == "t" || row[5] == "1",
                                                               notNull: row[4] == "NO"))
        }
        let quote: (String) -> String = server.dialect == .postgres
            ? { "\"" + $0.replacingOccurrences(of: "\"", with: "\"\"") + "\"" }
            : { "`" + $0.replacingOccurrences(of: "`", with: "``") + "`" }
        var counts: [String: Int] = [:]
        if !order.isEmpty {
            let countSQL = order.map { "SELECT '\($0.replacingOccurrences(of: "'", with: "''"))', COUNT(*) FROM \(quote($0))" }
                .joined(separator: " UNION ALL ")
            for row in await run(server, database: database, script: countSQL, timeout: 20).lastQuery?.rows ?? [] where row.count == 2 {
                counts[row[0].description] = Int(row[1].description) ?? 0
            }
        }
        return order.map { name in
            TableSchema(name: name, kind: grouped[name]?.kind ?? "table", columns: grouped[name]?.columns ?? [],
                        foreignKeys: fkRows.filter { $0.count == 4 && $0[0] == name }
                            .map { TableSchema.ForeignKey(column: $0[1], table: $0[2], target: $0[3]) },
                        rowCount: counts[name] ?? 0)
        }
    }
}

/// Minimal RFC 4180 reader (psql `--csv` output).
enum CSV {
    static func parse(_ text: String) -> [[String]] {
        var records: [[String]] = []
        var record: [String] = []
        var field = ""
        var inQuotes = false
        var chars = text.makeIterator()
        var pending: Character? = nil
        while let c = pending ?? chars.next() {
            pending = nil
            if inQuotes {
                if c == "\"" {
                    if let next = chars.next() {
                        if next == "\"" { field.append("\"") } else { inQuotes = false; pending = next }
                    } else { inQuotes = false }
                } else { field.append(c) }
            } else {
                switch c {
                case "\"": inQuotes = true
                case ",": record.append(field); field = ""
                case "\n": record.append(field); records.append(record); record = []; field = ""
                case "\r": break
                default: field.append(c)
                }
            }
        }
        if !field.isEmpty || !record.isEmpty { record.append(field); records.append(record) }
        return records
    }
}

/// PostgreSQL / MySQL as a runtime for lessons and exercises: each run gets a fresh database that is dropped afterwards.
struct ServerSQLRuntime: LanguageRuntime {
    let server: SQLServer
    var id: String { server.id }
    var displayName: String { server.displayName + " (Docker)" }
    let editorLanguage = "sql"
    let defaultEntry = "query.sql"
    var helloWorld: String {
        server.dialect == .postgres
            ? "CREATE TABLE greetings (id serial PRIMARY KEY, message text NOT NULL);\nINSERT INTO greetings (message) VALUES ('Hello from PostgreSQL!');\nSELECT * FROM greetings;\n"
            : "CREATE TABLE greetings (id INT AUTO_INCREMENT PRIMARY KEY, message VARCHAR(100) NOT NULL);\nINSERT INTO greetings (message) VALUES ('Hello from MySQL!');\nSELECT * FROM greetings;\n"
    }
    var install: InstallGuide {
        InstallGuide(summary: String(localized: "Runs in a Docker container. Install Docker Desktop, OrbStack or Colima, start it, then download the \(server.container.image) image here."),
                     commands: ["brew install colima docker", "colima start"],
                     url: URL(string: server.dialect == .postgres ? "https://www.postgresql.org/docs/current/" : "https://dev.mysql.com/doc/refman/8.4/en/"),
                     dependencies: ["Docker"])
    }
    var usesProcesses: Bool { false }
    var container: ContainerSpec? { server.container }

    func detect() async -> RuntimeAvailability {
        switch await Docker.state() {
        case .notInstalled: return .notInstalled
        case .notRunning: return .dockerNotRunning
        case .ready(let version):
            guard await Docker.hasImage(server.container.image) else { return .imageMissing(server.container) }
            return .available(version: "\(server.displayName) — \(server.container.image) (Docker \(version))", path: "Docker image " + server.container.image)
        }
    }

    func execute(_ request: ExecutionRequest, onOutput: @escaping @Sendable (OutputEvent) -> Void) async -> ExecutionResult {
        let script = request.files.first { $0.name == request.entry }?.contents ?? ""
        let setup = request.files.first { $0.name == SQLiteRuntime.setupFile && $0.name != request.entry }?.contents
        onOutput(.status(String(localized: "Starting \(server.displayName)…")))
        let manager = SQLServerManager.shared
        do {
            return try await manager.withScratchDatabase(server) { database in
                if let setup {
                    let prepared = await manager.run(server, database: database, script: setup, timeout: 30, maxRows: 0)
                    if let error = prepared.error { return .failure(.internalError(String(localized: "Dataset failed to load: \(error.message)"))) }
                }
                onOutput(.status("Running…"))
                let output = await manager.run(server, database: database, script: script, timeout: request.limits.wallSeconds)
                var result = ExecutionResult(outcome: .success, mode: request.mode)
                result.runDuration = output.duration
                result.stdout = SQLiteRuntime.render(output)
                if !result.stdout.isEmpty { onOutput(.stdout(result.stdout + "\n")) }
                if let error = output.error {
                    result.outcome = output.interrupted ? .timedOut : .exitFailure
                    result.exitCode = 1
                    result.stderr = "Error: \(error.message)" + (output.failedStatement.map { "\nIn statement: \($0)" } ?? "")
                    onOutput(.stderr(result.stderr + "\n"))
                } else {
                    result.exitCode = 0
                }
                return result
            }
        } catch {
            return .failure(.unavailable("\(error)"))
        }
    }
}
