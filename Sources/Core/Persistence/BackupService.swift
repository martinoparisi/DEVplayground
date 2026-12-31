import Foundation
import SQLite3

/// Backup (binary SQLite copy), restore, and portable JSON export/import of the learner database.
enum BackupService {
    static let exportFormat = "dev-playground-export"

    /// Consistent online copy of the live database using the SQLite backup API.
    static func backup(_ database: AppDatabase, to url: URL) throws {
        try? FileManager.default.removeItem(at: url)
        let destination = try SQLiteConnection(path: url.path)
        try copy(from: database.db, to: destination)
    }

    /// Validates `url` and replaces the live database content with it, then runs pending migrations.
    static func restore(_ database: AppDatabase, from url: URL) throws {
        let source = try SQLiteConnection(path: url.path)
        guard (try? source.scalar("PRAGMA integrity_check").string) == "ok" else {
            throw DatabaseError.invalidBackup("integrity check failed")
        }
        let version = try source.scalar("PRAGMA user_version").int ?? 0
        guard version > 0 else { throw DatabaseError.invalidBackup("no Dev Playground schema found") }
        guard version <= AppDatabase.schemaVersion else {
            throw DatabaseError.newerSchema(found: version, supported: AppDatabase.schemaVersion)
        }
        let tables = Set(try source.query("SELECT name FROM sqlite_schema WHERE type = 'table'").compactMap { $0["name"].string })
        guard tables.contains("preferences"), tables.contains("lesson_progress") else {
            throw DatabaseError.invalidBackup("required tables are missing")
        }
        try copy(from: source, to: database.db)
        try database.migrate()
    }

    private static func copy(from source: SQLiteConnection, to destination: SQLiteConnection) throws {
        try destination.synchronized {
            try source.synchronized {
                guard let backup = sqlite3_backup_init(destination.handle, "main", source.handle, "main") else {
                    throw destination.lastError
                }
                let rc = sqlite3_backup_step(backup, -1)
                sqlite3_backup_finish(backup)
                guard rc == SQLITE_DONE else { throw SQLiteError(code: rc, message: "Backup failed (\(rc))") }
            }
        }
    }

    // MARK: JSON

    static func exportJSON(_ database: AppDatabase) throws -> Data {
        var tables: [String: [[String: JSONValue]]] = [:]
        for table in AppDatabase.dataTables {
            tables[table] = try database.db.query("SELECT * FROM \(table)").map { row in
                Dictionary(uniqueKeysWithValues: zip(row.columns, row.values.map(JSONValue.init)))
            }
        }
        let document = ExportDocument(format: exportFormat, schemaVersion: AppDatabase.schemaVersion, exportedAt: Date(), tables: tables)
        let encoder = JSONEncoder.devPlayground
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        return try encoder.encode(document)
    }

    /// Replaces all learner data with the export's content (in one transaction).
    static func importJSON(_ database: AppDatabase, data: Data) throws {
        let document: ExportDocument
        do { document = try JSONDecoder.devPlayground.decode(ExportDocument.self, from: data) } catch {
            throw DatabaseError.invalidExport("unreadable JSON (\(error.localizedDescription))")
        }
        guard document.format == exportFormat else { throw DatabaseError.invalidExport("unknown format '\(document.format)'") }
        guard document.schemaVersion <= AppDatabase.schemaVersion else {
            throw DatabaseError.newerSchema(found: document.schemaVersion, supported: AppDatabase.schemaVersion)
        }
        try database.db.transaction {
            for table in AppDatabase.dataTables {
                let columns = Set(try database.db.query("PRAGMA table_info(\(table))").compactMap { $0["name"].string })
                try database.db.run("DELETE FROM \(table)")
                for row in document.tables[table] ?? [] {
                    let pairs = row.filter { columns.contains($0.key) }.sorted { $0.key < $1.key }
                    guard !pairs.isEmpty else { continue }
                    let names = pairs.map { "\"\($0.key)\"" }.joined(separator: ", ")
                    let marks = Array(repeating: "?", count: pairs.count).joined(separator: ", ")
                    try database.db.run("INSERT INTO \(table) (\(names)) VALUES (\(marks))", pairs.map(\.value.sqlValue))
                }
            }
        }
    }
}

struct ExportDocument: Codable {
    let format: String
    let schemaVersion: Int
    let exportedAt: Date
    let tables: [String: [[String: JSONValue]]]
}

enum JSONValue: Codable, Hashable {
    case null, int(Int64), double(Double), string(String)

    init(_ v: SQLValue) {
        switch v {
        case .null: self = .null
        case .integer(let i): self = .int(i)
        case .real(let d): self = .double(d)
        case .text(let s): self = .string(s)
        case .blob(let d): self = .string(d.base64EncodedString())
        }
    }

    var sqlValue: SQLValue {
        switch self {
        case .null: .null
        case .int(let i): .integer(i)
        case .double(let d): .real(d)
        case .string(let s): .text(s)
        }
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.singleValueContainer()
        if c.decodeNil() { self = .null }
        else if let i = try? c.decode(Int64.self) { self = .int(i) }
        else if let d = try? c.decode(Double.self) { self = .double(d) }
        else { self = .string(try c.decode(String.self)) }
    }

    func encode(to encoder: Encoder) throws {
        var c = encoder.singleValueContainer()
        switch self {
        case .null: try c.encodeNil()
        case .int(let i): try c.encode(i)
        case .double(let d): try c.encode(d)
        case .string(let s): try c.encode(s)
        }
    }
}
