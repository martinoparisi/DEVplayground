import Foundation
import SQLite3

struct SQLStatementResult: Sendable, Identifiable, Equatable {
    let id: Int
    let sql: String
    let columns: [String]
    let rows: [[SQLValue]]
    let changes: Int
    let truncated: Bool
    /// Set by server engines, which can return an empty result set without column names (MySQL).
    var returnsRows: Bool? = nil
    var isQuery: Bool { returnsRows ?? !columns.isEmpty }
}

struct SQLRunOutput: Sendable, Equatable {
    var results: [SQLStatementResult] = []
    var error: SQLiteError?
    /// SQL text of the statement that failed.
    var failedStatement: String?
    var duration: TimeInterval = 0
    var interrupted = false

    var lastQuery: SQLStatementResult? { results.last(where: \.isQuery) }
}

struct TableSchema: Sendable, Identifiable, Hashable {
    struct Column: Sendable, Hashable { let name: String; let type: String; let primaryKey: Bool; let notNull: Bool }
    struct ForeignKey: Sendable, Hashable { let column: String; let table: String; let target: String }
    var id: String { name }
    let name: String
    let kind: String
    let columns: [Column]
    let foreignKeys: [ForeignKey]
    let rowCount: Int
}

/// Executes learner SQL against an isolated SQLite database.
///
/// Hardening: ATTACH/DETACH are denied and the attached-database limit is 0 (no access to other files,
/// which also blocks `VACUUM INTO`), extension loading stays disabled, untrusted schema functions are off,
/// and a progress handler enforces a time limit / Stop.
final class SQLEngine: @unchecked Sendable {
    let connection: SQLiteConnection
    private let lock = NSLock()
    private var deadline = Date.distantFuture
    private var cancelled = false

    init(path: String? = nil) throws {
        connection = try SQLiteConnection(path: path)
        let db = connection.handle
        sqlite3_limit(db, SQLITE_LIMIT_ATTACHED, 0)
        sqlite3_limit(db, SQLITE_LIMIT_LENGTH, 50_000_000)
        sqlite3_set_authorizer(db, { _, action, _, _, _, _ in
            (action == SQLITE_ATTACH || action == SQLITE_DETACH) ? SQLITE_DENY : SQLITE_OK
        }, nil)
        // Extension loading is off by default in the C API and never enabled here.
        try connection.execute("PRAGMA foreign_keys = ON; PRAGMA trusted_schema = OFF")
        sqlite3_progress_handler(db, 5_000, { context in
            let engine = Unmanaged<SQLEngine>.fromOpaque(context!).takeUnretainedValue()
            return engine.shouldInterrupt() ? 1 : 0
        }, Unmanaged.passUnretained(self).toOpaque())
    }

    deinit { sqlite3_progress_handler(connection.handle, 0, nil, nil) }

    private func shouldInterrupt() -> Bool {
        lock.lock(); defer { lock.unlock() }
        return cancelled || Date() > deadline
    }

    /// Thread-safe: stops the statement currently running.
    func interrupt() {
        lock.lock(); cancelled = true; lock.unlock()
        sqlite3_interrupt(connection.handle)
    }

    /// Runs every statement in `script`, collecting result sets. Stops at the first error.
    func run(_ script: String, timeout: TimeInterval = 5, maxRows: Int = 2_000) -> SQLRunOutput {
        lock.lock(); deadline = Date().addingTimeInterval(timeout); cancelled = false; lock.unlock()
        let start = Date()
        var output = SQLRunOutput()
        connection.synchronized {
            let db = connection.handle
            let utf8 = Array(script.utf8CString)
            utf8.withUnsafeBufferPointer { buffer in
                var tail: UnsafePointer<CChar>? = buffer.baseAddress
                var index = 0
                while let current = tail, current.pointee != 0 {
                    var stmt: OpaquePointer?
                    var next: UnsafePointer<CChar>?
                    let rc = sqlite3_prepare_v2(db, current, -1, &stmt, &next)
                    let sqlText = next.map { String(decoding: UnsafeRawBufferPointer(start: current, count: $0 - current), as: UTF8.self) } ?? String(cString: current)
                    tail = next
                    guard rc == SQLITE_OK else {
                        output.error = connection.lastError
                        output.failedStatement = sqlText.trimmingCharacters(in: .whitespacesAndNewlines)
                        return
                    }
                    guard let stmt else { continue } // whitespace or comment only
                    defer { sqlite3_finalize(stmt) }
                    let columns = SQLiteConnection.columnNames(stmt)
                    var rows: [[SQLValue]] = []
                    var truncated = false
                    var stepRC = sqlite3_step(stmt)
                    while stepRC == SQLITE_ROW {
                        if rows.count < maxRows {
                            rows.append((0..<Int32(columns.count)).map { SQLiteConnection.value(stmt, $0) })
                        } else {
                            truncated = true
                        }
                        stepRC = sqlite3_step(stmt)
                    }
                    if stepRC != SQLITE_DONE {
                        output.error = connection.lastError
                        output.failedStatement = sqlText.trimmingCharacters(in: .whitespacesAndNewlines)
                        output.interrupted = stepRC == SQLITE_INTERRUPT
                        return
                    }
                    output.results.append(SQLStatementResult(
                        id: index, sql: sqlText.trimmingCharacters(in: .whitespacesAndNewlines), columns: columns,
                        rows: rows, changes: columns.isEmpty ? Int(sqlite3_changes(db)) : 0, truncated: truncated
                    ))
                    index += 1
                }
            }
        }
        output.duration = Date().timeIntervalSince(start)
        return output
    }

    func schema() -> [TableSchema] {
        guard let tables = try? connection.query(
            "SELECT name, type FROM sqlite_schema WHERE type IN ('table','view') AND name NOT LIKE 'sqlite_%' ORDER BY type, name"
        ) else { return [] }
        return tables.compactMap { row in
            guard let name = row["name"].string else { return nil }
            let quoted = "\"" + name.replacingOccurrences(of: "\"", with: "\"\"") + "\""
            let columns = (try? connection.query("PRAGMA table_info(\(quoted))"))?.map {
                TableSchema.Column(name: $0["name"].string ?? "", type: $0["type"].string ?? "",
                                   primaryKey: ($0["pk"].int ?? 0) > 0, notNull: $0["notnull"].bool)
            } ?? []
            let fks = (try? connection.query("PRAGMA foreign_key_list(\(quoted))"))?.map {
                TableSchema.ForeignKey(column: $0["from"].string ?? "", table: $0["table"].string ?? "", target: $0["to"].string ?? "")
            } ?? []
            let count = (try? connection.scalar("SELECT COUNT(*) FROM \(quoted)"))?.int ?? 0
            return TableSchema(name: name, kind: row["type"].string ?? "table", columns: columns, foreignKeys: fks, rowCount: count)
        }
    }
}

enum SQLTableFormatter {
    /// Renders a result set as a plain-text table (used by the SQL runtime and test messages).
    static func format(columns: [String], rows: [[SQLValue]], limit: Int = 50) -> String {
        guard !columns.isEmpty else { return rows.isEmpty ? "(0 rows)" : "" }
        let shown = rows.prefix(limit).map { $0.map(\.description) }
        var widths = columns.map(\.count)
        for row in shown { for (i, cell) in row.enumerated() { widths[i] = min(40, max(widths[i], cell.count)) } }
        func line(_ cells: [String]) -> String {
            "| " + cells.enumerated().map { i, c in
                let t = c.count > widths[i] ? String(c.prefix(widths[i] - 1)) + "…" : c
                return t.padding(toLength: widths[i], withPad: " ", startingAt: 0)
            }.joined(separator: " | ") + " |"
        }
        let separator = "+" + widths.map { String(repeating: "-", count: $0 + 2) }.joined(separator: "+") + "+"
        var out = [separator, line(columns), separator] + shown.map(line) + [separator]
        if rows.count > limit { out.append("… \(rows.count - limit) more rows") }
        out.append("(\(rows.count) row\(rows.count == 1 ? "" : "s"))")
        return out.joined(separator: "\n")
    }
}
