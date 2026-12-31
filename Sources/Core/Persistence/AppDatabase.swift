import Foundation

enum DatabaseError: Error, CustomStringConvertible {
    case newerSchema(found: Int, supported: Int)
    case invalidBackup(String)
    case invalidExport(String)

    var description: String {
        switch self {
        case .newerSchema(let f, let s): "The data was written by a newer version of Dev Playground (schema \(f), this version supports \(s))."
        case .invalidBackup(let m): "Not a valid Dev Playground backup: \(m)"
        case .invalidExport(let m): "Not a valid Dev Playground export: \(m)"
        }
    }
}

/// The learner's local database. Schema changes are append-only migrations tracked with `PRAGMA user_version`.
final class AppDatabase: @unchecked Sendable {
    let db: SQLiteConnection

    /// `path == nil` → in-memory (tests, previews).
    init(path: String?) throws {
        db = try SQLiteConnection(path: path)
        if path != nil { try db.execute("PRAGMA journal_mode = WAL") }
        try db.execute("PRAGMA foreign_keys = ON")
        try migrate()
    }

    static var schemaVersion: Int { migrations.count }

    func migrate() throws {
        let current = try db.scalar("PRAGMA user_version").int ?? 0
        guard current <= Self.migrations.count else {
            throw DatabaseError.newerSchema(found: current, supported: Self.migrations.count)
        }
        for (index, sql) in Self.migrations.enumerated() where index >= current {
            try db.transaction {
                try db.execute(sql)
                try db.execute("PRAGMA user_version = \(index + 1)")
            }
        }
    }

    /// Tables included in export/import, in dependency order.
    static let dataTables = [
        "preferences", "lesson_progress", "question_attempts", "exercise_attempts", "exercise_state",
        "activity", "study_sessions", "review_items", "review_log", "snippets", "project_progress",
    ]

    static let migrations: [String] = [
        // v1 — initial schema
        """
        CREATE TABLE preferences (key TEXT PRIMARY KEY, value TEXT NOT NULL);
        CREATE TABLE lesson_progress (
            lesson_id TEXT PRIMARY KEY, course_id TEXT NOT NULL, status TEXT NOT NULL,
            started_at REAL NOT NULL, completed_at REAL);
        CREATE TABLE question_attempts (
            id INTEGER PRIMARY KEY, question_id TEXT NOT NULL, lesson_id TEXT, correct INTEGER NOT NULL,
            answer TEXT, context TEXT NOT NULL DEFAULT 'lesson', answered_at REAL NOT NULL);
        CREATE INDEX idx_question_attempts ON question_attempts(question_id, answered_at);
        CREATE TABLE exercise_attempts (
            id INTEGER PRIMARY KEY, exercise_id TEXT NOT NULL, passed INTEGER NOT NULL, score REAL NOT NULL,
            tests_passed INTEGER NOT NULL, tests_total INTEGER NOT NULL, hints_used INTEGER NOT NULL,
            solution_viewed INTEGER NOT NULL, code TEXT NOT NULL, created_at REAL NOT NULL);
        CREATE INDEX idx_exercise_attempts ON exercise_attempts(exercise_id, created_at);
        CREATE TABLE exercise_state (
            exercise_id TEXT PRIMARY KEY, files TEXT NOT NULL, hints_revealed INTEGER NOT NULL DEFAULT 0,
            solution_viewed INTEGER NOT NULL DEFAULT 0, updated_at REAL NOT NULL);
        CREATE TABLE activity (
            id INTEGER PRIMARY KEY, kind TEXT NOT NULL, ref_id TEXT NOT NULL, technology_id TEXT,
            title TEXT NOT NULL, created_at REAL NOT NULL);
        CREATE INDEX idx_activity_time ON activity(created_at);
        CREATE TABLE study_sessions (
            id INTEGER PRIMARY KEY, day TEXT NOT NULL, context TEXT NOT NULL, technology_id TEXT,
            seconds REAL NOT NULL, started_at REAL NOT NULL);
        CREATE INDEX idx_study_sessions_day ON study_sessions(day);
        CREATE TABLE review_items (
            id TEXT PRIMARY KEY, kind TEXT NOT NULL, ref_id TEXT NOT NULL, ease REAL NOT NULL,
            interval_days REAL NOT NULL, repetitions INTEGER NOT NULL, lapses INTEGER NOT NULL,
            due_at REAL NOT NULL, last_reviewed_at REAL, created_at REAL NOT NULL);
        CREATE INDEX idx_review_due ON review_items(due_at);
        CREATE TABLE review_log (id INTEGER PRIMARY KEY, item_id TEXT NOT NULL, grade TEXT NOT NULL, reviewed_at REAL NOT NULL);
        CREATE TABLE snippets (
            id TEXT PRIMARY KEY, kind TEXT NOT NULL, title TEXT NOT NULL, summary TEXT NOT NULL,
            technology_id TEXT, language TEXT NOT NULL, tags TEXT NOT NULL, code TEXT NOT NULL,
            favorite INTEGER NOT NULL, created_at REAL NOT NULL, updated_at REAL NOT NULL);
        CREATE TABLE project_progress (
            project_id TEXT PRIMARY KEY, files TEXT NOT NULL, current_milestone INTEGER NOT NULL,
            started_at REAL NOT NULL, completed_at REAL, updated_at REAL NOT NULL);
        """,
    ]
}

// MARK: - Preferences (JSON values)

extension AppDatabase {
    func preference<T: Decodable>(_ key: String, as type: T.Type) -> T? {
        guard let json = try? db.scalar("SELECT value FROM preferences WHERE key = ?", [.text(key)]).string else { return nil }
        return try? JSONDecoder.devPlayground.decode(T.self, from: Data(json.utf8))
    }

    func setPreference<T: Encodable>(_ key: String, _ value: T) throws {
        let json = String(decoding: try JSONEncoder.devPlayground.encode(value), as: UTF8.self)
        try db.run("INSERT INTO preferences(key, value) VALUES (?, ?) ON CONFLICT(key) DO UPDATE SET value = excluded.value", [.text(key), .text(json)])
    }

    var profile: LearnerProfile? { preference("profile", as: LearnerProfile.self) }
    func save(profile: LearnerProfile) throws { try setPreference("profile", profile) }

    var settings: AppSettings { preference("settings", as: AppSettings.self) ?? AppSettings() }
    func save(settings: AppSettings) throws { try setPreference("settings", settings) }
}

extension JSONEncoder {
    static var devPlayground: JSONEncoder {
        let e = JSONEncoder()
        e.dateEncodingStrategy = .secondsSince1970
        e.outputFormatting = [.sortedKeys]
        return e
    }
}

extension JSONDecoder {
    static var devPlayground: JSONDecoder {
        let d = JSONDecoder()
        d.dateDecodingStrategy = .secondsSince1970
        return d
    }
}

enum DayKey {
    static func string(_ date: Date, calendar: Calendar = .current) -> String {
        let c = calendar.dateComponents([.year, .month, .day], from: date)
        return String(format: "%04d-%02d-%02d", c.year!, c.month!, c.day!)
    }

    static func date(_ key: String, calendar: Calendar = .current) -> Date? {
        let parts = key.split(separator: "-").compactMap { Int($0) }
        guard parts.count == 3 else { return nil }
        return calendar.date(from: DateComponents(year: parts[0], month: parts[1], day: parts[2]))
    }
}
