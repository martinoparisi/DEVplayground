import Foundation
import SQLite3

enum SQLValue: Hashable, Sendable, Codable, CustomStringConvertible {
    case null
    case integer(Int64)
    case real(Double)
    case text(String)
    case blob(Data)

    var description: String {
        switch self {
        case .null: "NULL"
        case .integer(let v): String(v)
        case .real(let v): v == v.rounded() && abs(v) < 1e15 ? String(format: "%.1f", v) : String(v)
        case .text(let v): v
        case .blob(let d): "<\(d.count) bytes>"
        }
    }

    var string: String? { if case .text(let s) = self { s } else { nil } }
    var int: Int? {
        switch self {
        case .integer(let v): Int(v)
        case .real(let v): Int(v)
        default: nil
        }
    }
    var double: Double? {
        switch self {
        case .integer(let v): Double(v)
        case .real(let v): v
        default: nil
        }
    }
    var bool: Bool { (int ?? 0) != 0 }
    var date: Date? { double.map { Date(timeIntervalSince1970: $0) } }

    /// Equality used when grading SQL: 2 == 2.0, reals compared with a tolerance.
    func gradingEquals(_ other: SQLValue) -> Bool {
        if let a = double, let b = other.double { return abs(a - b) < 1e-6 }
        return self == other
    }
}

struct SQLiteError: Error, CustomStringConvertible, Sendable, Equatable {
    let code: Int32
    let message: String
    var description: String { message }
}

struct SQLRow: Sendable {
    let columns: [String]
    let values: [SQLValue]

    subscript(_ name: String) -> SQLValue {
        guard let i = columns.firstIndex(of: name) else { return .null }
        return values[i]
    }
}

private let SQLITE_TRANSIENT = unsafeBitCast(-1, to: sqlite3_destructor_type.self)

/// Thin, thread-safe wrapper over a SQLite connection (all calls serialized by a lock).
final class SQLiteConnection: @unchecked Sendable {
    let handle: OpaquePointer
    private let lock = NSRecursiveLock()

    /// `path == nil` opens a private in-memory database.
    init(path: String?) throws {
        var db: OpaquePointer?
        let flags = SQLITE_OPEN_READWRITE | SQLITE_OPEN_CREATE | SQLITE_OPEN_NOMUTEX
        let rc = sqlite3_open_v2(path ?? ":memory:", &db, flags, nil)
        guard rc == SQLITE_OK, let db else {
            let message = db.map { String(cString: sqlite3_errmsg($0)) } ?? "Cannot open database"
            sqlite3_close_v2(db)
            throw SQLiteError(code: rc, message: message)
        }
        handle = db
        sqlite3_busy_timeout(db, 2000)
    }

    deinit { sqlite3_close_v2(handle) }

    func synchronized<T>(_ body: () throws -> T) rethrows -> T {
        lock.lock(); defer { lock.unlock() }
        return try body()
    }

    var lastError: SQLiteError {
        SQLiteError(code: sqlite3_errcode(handle), message: String(cString: sqlite3_errmsg(handle)))
    }

    /// Executes one or more statements without results.
    func execute(_ sql: String) throws {
        try synchronized {
            var error: UnsafeMutablePointer<CChar>?
            let rc = sqlite3_exec(handle, sql, nil, nil, &error)
            if rc != SQLITE_OK {
                let message = error.map { String(cString: $0) } ?? "SQLite error \(rc)"
                sqlite3_free(error)
                throw SQLiteError(code: rc, message: message)
            }
        }
    }

    @discardableResult
    func run(_ sql: String, _ params: [SQLValue] = []) throws -> Int {
        try synchronized {
            _ = try query(sql, params)
            return Int(sqlite3_changes(handle))
        }
    }

    func query(_ sql: String, _ params: [SQLValue] = []) throws -> [SQLRow] {
        try synchronized {
            var stmt: OpaquePointer?
            guard sqlite3_prepare_v2(handle, sql, -1, &stmt, nil) == SQLITE_OK, let stmt else { throw lastError }
            defer { sqlite3_finalize(stmt) }
            try bind(params, to: stmt)
            let columns = Self.columnNames(stmt)
            var rows: [SQLRow] = []
            while true {
                let rc = sqlite3_step(stmt)
                if rc == SQLITE_ROW {
                    rows.append(SQLRow(columns: columns, values: (0..<Int32(columns.count)).map { Self.value(stmt, $0) }))
                } else if rc == SQLITE_DONE {
                    break
                } else {
                    throw lastError
                }
            }
            return rows
        }
    }

    func scalar(_ sql: String, _ params: [SQLValue] = []) throws -> SQLValue {
        try query(sql, params).first?.values.first ?? .null
    }

    func transaction<T>(_ body: () throws -> T) throws -> T {
        try synchronized {
            try execute("BEGIN IMMEDIATE")
            do {
                let result = try body()
                try execute("COMMIT")
                return result
            } catch {
                try? execute("ROLLBACK")
                throw error
            }
        }
    }

    func bind(_ params: [SQLValue], to stmt: OpaquePointer) throws {
        for (i, p) in params.enumerated() {
            let idx = Int32(i + 1)
            let rc: Int32
            switch p {
            case .null: rc = sqlite3_bind_null(stmt, idx)
            case .integer(let v): rc = sqlite3_bind_int64(stmt, idx, v)
            case .real(let v): rc = sqlite3_bind_double(stmt, idx, v)
            case .text(let v): rc = sqlite3_bind_text(stmt, idx, v, -1, SQLITE_TRANSIENT)
            case .blob(let d): rc = d.withUnsafeBytes { sqlite3_bind_blob(stmt, idx, $0.baseAddress, Int32(d.count), SQLITE_TRANSIENT) }
            }
            if rc != SQLITE_OK { throw lastError }
        }
    }

    static func columnNames(_ stmt: OpaquePointer) -> [String] {
        (0..<sqlite3_column_count(stmt)).map { String(cString: sqlite3_column_name(stmt, $0)) }
    }

    static func value(_ stmt: OpaquePointer, _ i: Int32) -> SQLValue {
        switch sqlite3_column_type(stmt, i) {
        case SQLITE_INTEGER: return .integer(sqlite3_column_int64(stmt, i))
        case SQLITE_FLOAT: return .real(sqlite3_column_double(stmt, i))
        case SQLITE_TEXT: return .text(String(cString: sqlite3_column_text(stmt, i)))
        case SQLITE_BLOB:
            let n = Int(sqlite3_column_bytes(stmt, i))
            guard n > 0, let p = sqlite3_column_blob(stmt, i) else { return .blob(Data()) }
            return .blob(Data(bytes: p, count: n))
        default: return .null
        }
    }
}

// Convenience conversions for repositories.
extension SQLValue {
    init(_ s: String?) { self = s.map { .text($0) } ?? .null }
    init(_ i: Int) { self = .integer(Int64(i)) }
    init(_ b: Bool) { self = .integer(b ? 1 : 0) }
    init(_ d: Date?) { self = d.map { .real($0.timeIntervalSince1970) } ?? .null }
    init(_ v: Double) { self = .real(v) }
}
