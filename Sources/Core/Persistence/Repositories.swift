import Foundation

enum LessonStatus: String, Codable, Sendable { case started, completed }

struct ExerciseAttempt: Sendable, Hashable, Identifiable {
    let id: Int
    let exerciseID: String
    let passed: Bool
    let score: Double
    let testsPassed: Int
    let testsTotal: Int
    let hintsUsed: Int
    let solutionViewed: Bool
    let code: String
    let createdAt: Date
}

struct ExerciseWorkState: Sendable, Hashable {
    var files: [SourceFile]
    var hintsRevealed: Int
    var solutionViewed: Bool
}

struct ProjectState: Sendable, Hashable {
    var projectID: String
    var files: [SourceFile]
    var currentMilestone: Int
    var startedAt: Date
    var completedAt: Date?
}

struct ActivityEntry: Sendable, Hashable, Identifiable {
    enum Kind: String, Sendable {
        case lessonStarted = "lesson-started", lessonCompleted = "lesson-completed"
        case exercisePassed = "exercise-passed", exerciseAttempted = "exercise-attempted"
        case questionAnswered = "question-answered", reviewDone = "review-done"
        case projectMilestone = "project-milestone", projectCompleted = "project-completed"
        case playgroundRun = "playground-run"
    }
    let id: Int
    let kind: Kind
    let refID: String
    let technologyID: String?
    let title: String
    let createdAt: Date
}

/// Everything the learning engine needs to compute mastery, recommendations and statistics.
struct ProgressSnapshot: Sendable, Equatable {
    var lessons: [String: LessonStatus] = [:]
    /// Latest answer per question (true = correct).
    var latestAnswers: [String: Bool] = [:]
    var totalAnswers = 0
    var correctAnswers = 0
    var passedExercises: Set<String> = []
    var attemptedExercises: Set<String> = []

    func isCompleted(_ lessonID: String) -> Bool { lessons[lessonID] == .completed }
}

// MARK: - Learning progress

extension AppDatabase {
    func snapshot() throws -> ProgressSnapshot {
        var s = ProgressSnapshot()
        for row in try db.query("SELECT lesson_id, status FROM lesson_progress") {
            if let id = row["lesson_id"].string, let st = LessonStatus(rawValue: row["status"].string ?? "") { s.lessons[id] = st }
        }
        // Latest attempt per question (ties broken by insertion order).
        for row in try db.query("""
            SELECT question_id, correct FROM question_attempts qa
            WHERE id = (SELECT MAX(id) FROM question_attempts WHERE question_id = qa.question_id)
            """) {
            if let id = row["question_id"].string { s.latestAnswers[id] = row["correct"].bool }
        }
        let totals = try db.query("SELECT COUNT(*) AS n, COALESCE(SUM(correct), 0) AS c FROM question_attempts").first
        s.totalAnswers = totals?["n"].int ?? 0
        s.correctAnswers = totals?["c"].int ?? 0
        for row in try db.query("SELECT exercise_id, MAX(passed) AS passed FROM exercise_attempts GROUP BY exercise_id") {
            guard let id = row["exercise_id"].string else { continue }
            s.attemptedExercises.insert(id)
            if row["passed"].bool { s.passedExercises.insert(id) }
        }
        return s
    }

    func startLesson(_ lessonID: String, courseID: String, at date: Date = Date()) throws {
        try db.run("INSERT OR IGNORE INTO lesson_progress(lesson_id, course_id, status, started_at) VALUES (?, ?, 'started', ?)",
                   [.text(lessonID), .text(courseID), SQLValue(date)])
    }

    func completeLesson(_ lessonID: String, courseID: String, at date: Date = Date()) throws {
        try db.run("""
            INSERT INTO lesson_progress(lesson_id, course_id, status, started_at, completed_at) VALUES (?, ?, 'completed', ?, ?)
            ON CONFLICT(lesson_id) DO UPDATE SET status = 'completed', completed_at = COALESCE(completed_at, excluded.completed_at)
            """, [.text(lessonID), .text(courseID), SQLValue(date), SQLValue(date)])
    }

    func lessonCompletionDates() throws -> [String: Date] {
        var result: [String: Date] = [:]
        for row in try db.query("SELECT lesson_id, completed_at FROM lesson_progress WHERE completed_at IS NOT NULL") {
            if let id = row["lesson_id"].string, let d = row["completed_at"].date { result[id] = d }
        }
        return result
    }

    func recordAnswer(questionID: String, lessonID: String?, correct: Bool, answer: String, context: String = "lesson", at date: Date = Date()) throws {
        try db.run("INSERT INTO question_attempts(question_id, lesson_id, correct, answer, context, answered_at) VALUES (?, ?, ?, ?, ?, ?)",
                   [.text(questionID), SQLValue(lessonID), SQLValue(correct), .text(answer), .text(context), SQLValue(date)])
    }

    /// Question IDs whose most recent answer was wrong, newest first.
    func incorrectQuestionIDs() throws -> [String] {
        try db.query("""
            SELECT question_id FROM question_attempts qa
            WHERE id = (SELECT MAX(id) FROM question_attempts WHERE question_id = qa.question_id) AND correct = 0
            ORDER BY answered_at DESC
            """).compactMap { $0["question_id"].string }
    }

    @discardableResult
    func recordExerciseAttempt(exerciseID: String, passed: Bool, score: Double, testsPassed: Int, testsTotal: Int,
                               hintsUsed: Int, solutionViewed: Bool, code: String, at date: Date = Date()) throws -> Int {
        try db.run("""
            INSERT INTO exercise_attempts(exercise_id, passed, score, tests_passed, tests_total, hints_used, solution_viewed, code, created_at)
            VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)
            """, [.text(exerciseID), SQLValue(passed), .real(score), SQLValue(testsPassed), SQLValue(testsTotal),
                  SQLValue(hintsUsed), SQLValue(solutionViewed), .text(code), SQLValue(date)])
        return Int(try db.scalar("SELECT last_insert_rowid()").int ?? 0)
    }

    func exerciseAttempts(_ exerciseID: String? = nil, limit: Int = 50) throws -> [ExerciseAttempt] {
        let rows = try exerciseID.map {
            try db.query("SELECT * FROM exercise_attempts WHERE exercise_id = ? ORDER BY id DESC LIMIT ?", [.text($0), SQLValue(limit)])
        } ?? db.query("SELECT * FROM exercise_attempts ORDER BY id DESC LIMIT ?", [SQLValue(limit)])
        return rows.map {
            ExerciseAttempt(id: $0["id"].int ?? 0, exerciseID: $0["exercise_id"].string ?? "", passed: $0["passed"].bool,
                            score: $0["score"].double ?? 0, testsPassed: $0["tests_passed"].int ?? 0, testsTotal: $0["tests_total"].int ?? 0,
                            hintsUsed: $0["hints_used"].int ?? 0, solutionViewed: $0["solution_viewed"].bool,
                            code: $0["code"].string ?? "", createdAt: $0["created_at"].date ?? Date())
        }
    }

    func exerciseState(_ exerciseID: String) -> ExerciseWorkState? {
        guard let row = try? db.query("SELECT * FROM exercise_state WHERE exercise_id = ?", [.text(exerciseID)]).first,
              let json = row["files"].string,
              let files = try? JSONDecoder.devPlayground.decode([SourceFile].self, from: Data(json.utf8)) else { return nil }
        return ExerciseWorkState(files: files, hintsRevealed: row["hints_revealed"].int ?? 0, solutionViewed: row["solution_viewed"].bool)
    }

    func saveExerciseState(_ exerciseID: String, _ state: ExerciseWorkState) throws {
        let json = String(decoding: try JSONEncoder.devPlayground.encode(state.files), as: UTF8.self)
        try db.run("""
            INSERT INTO exercise_state(exercise_id, files, hints_revealed, solution_viewed, updated_at) VALUES (?, ?, ?, ?, ?)
            ON CONFLICT(exercise_id) DO UPDATE SET files = excluded.files, hints_revealed = excluded.hints_revealed,
              solution_viewed = excluded.solution_viewed, updated_at = excluded.updated_at
            """, [.text(exerciseID), .text(json), SQLValue(state.hintsRevealed), SQLValue(state.solutionViewed), SQLValue(Date())])
    }

    func deleteExerciseState(_ exerciseID: String) throws {
        try db.run("DELETE FROM exercise_state WHERE exercise_id = ?", [.text(exerciseID)])
    }

    // MARK: Projects

    func projectState(_ projectID: String) -> ProjectState? {
        guard let row = try? db.query("SELECT * FROM project_progress WHERE project_id = ?", [.text(projectID)]).first,
              let json = row["files"].string,
              let files = try? JSONDecoder.devPlayground.decode([SourceFile].self, from: Data(json.utf8)) else { return nil }
        return ProjectState(projectID: projectID, files: files, currentMilestone: row["current_milestone"].int ?? 0,
                            startedAt: row["started_at"].date ?? Date(), completedAt: row["completed_at"].date)
    }

    func allProjectStates() -> [ProjectState] {
        let ids = (try? db.query("SELECT project_id FROM project_progress"))?.compactMap { $0["project_id"].string } ?? []
        return ids.compactMap(projectState)
    }

    func saveProjectState(_ state: ProjectState) throws {
        let json = String(decoding: try JSONEncoder.devPlayground.encode(state.files), as: UTF8.self)
        try db.run("""
            INSERT INTO project_progress(project_id, files, current_milestone, started_at, completed_at, updated_at) VALUES (?, ?, ?, ?, ?, ?)
            ON CONFLICT(project_id) DO UPDATE SET files = excluded.files, current_milestone = excluded.current_milestone,
              completed_at = excluded.completed_at, updated_at = excluded.updated_at
            """, [.text(state.projectID), .text(json), SQLValue(state.currentMilestone), SQLValue(state.startedAt),
                  SQLValue(state.completedAt), SQLValue(Date())])
    }

    func deleteProjectState(_ projectID: String) throws {
        try db.run("DELETE FROM project_progress WHERE project_id = ?", [.text(projectID)])
    }
}

// MARK: - Activity & study time

extension AppDatabase {
    func log(_ kind: ActivityEntry.Kind, refID: String, technologyID: String?, title: String, at date: Date = Date()) throws {
        try db.run("INSERT INTO activity(kind, ref_id, technology_id, title, created_at) VALUES (?, ?, ?, ?, ?)",
                   [.text(kind.rawValue), .text(refID), SQLValue(technologyID), .text(title), SQLValue(date)])
    }

    func recentActivity(limit: Int = 20) throws -> [ActivityEntry] {
        try db.query("SELECT * FROM activity ORDER BY created_at DESC, id DESC LIMIT ?", [SQLValue(limit)]).compactMap {
            guard let kind = ActivityEntry.Kind(rawValue: $0["kind"].string ?? "") else { return nil }
            return ActivityEntry(id: $0["id"].int ?? 0, kind: kind, refID: $0["ref_id"].string ?? "", technologyID: $0["technology_id"].string,
                                 title: $0["title"].string ?? "", createdAt: $0["created_at"].date ?? Date())
        }
    }

    func addStudyTime(seconds: Double, context: String, technologyID: String?, startedAt: Date) throws {
        guard seconds >= 1 else { return }
        try db.run("INSERT INTO study_sessions(day, context, technology_id, seconds, started_at) VALUES (?, ?, ?, ?, ?)",
                   [.text(DayKey.string(startedAt)), .text(context), SQLValue(technologyID), .real(seconds), SQLValue(startedAt)])
    }

    /// Seconds studied per day key (yyyy-MM-dd).
    func studySecondsByDay() throws -> [String: Double] {
        var result: [String: Double] = [:]
        for row in try db.query("SELECT day, SUM(seconds) AS s FROM study_sessions GROUP BY day") {
            if let day = row["day"].string { result[day] = row["s"].double ?? 0 }
        }
        return result
    }

    func studySecondsByTechnology() throws -> [String: Double] {
        var result: [String: Double] = [:]
        for row in try db.query("SELECT technology_id, SUM(seconds) AS s FROM study_sessions WHERE technology_id IS NOT NULL GROUP BY technology_id") {
            if let id = row["technology_id"].string { result[id] = row["s"].double ?? 0 }
        }
        return result
    }

    /// Days with any learning activity (completed work or at least a minute of study).
    func activeDays() throws -> Set<String> {
        var days = Set(try studySecondsByDay().filter { $0.value >= 60 }.keys)
        for row in try db.query("SELECT DISTINCT created_at FROM activity") {
            if let d = row["created_at"].date { days.insert(DayKey.string(d)) }
        }
        return days
    }

    func activityCountByDay() throws -> [String: Int] {
        var result: [String: Int] = [:]
        for row in try db.query("SELECT created_at FROM activity") {
            if let d = row["created_at"].date { result[DayKey.string(d), default: 0] += 1 }
        }
        return result
    }
}

// MARK: - Spaced repetition

struct ReviewItem: Sendable, Hashable, Identifiable {
    enum Kind: String, Sendable { case question, flashcard, exercise }
    var id: String { "\(kind.rawValue):\(refID)" }
    let kind: Kind
    let refID: String
    var state: ReviewState
    var lastReviewedAt: Date?
}

extension AppDatabase {
    func reviewItem(kind: ReviewItem.Kind, refID: String) -> ReviewItem? {
        let id = "\(kind.rawValue):\(refID)"
        return (try? db.query("SELECT * FROM review_items WHERE id = ?", [.text(id)]))?.first.flatMap(Self.reviewItem)
    }

    func upsert(_ item: ReviewItem) throws {
        try db.run("""
            INSERT INTO review_items(id, kind, ref_id, ease, interval_days, repetitions, lapses, due_at, last_reviewed_at, created_at)
            VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
            ON CONFLICT(id) DO UPDATE SET ease = excluded.ease, interval_days = excluded.interval_days,
              repetitions = excluded.repetitions, lapses = excluded.lapses, due_at = excluded.due_at,
              last_reviewed_at = excluded.last_reviewed_at
            """, [.text(item.id), .text(item.kind.rawValue), .text(item.refID), .real(item.state.ease), .real(item.state.intervalDays),
                  SQLValue(item.state.repetitions), SQLValue(item.state.lapses), SQLValue(item.state.due), SQLValue(item.lastReviewedAt), SQLValue(Date())])
    }

    func logReview(_ item: ReviewItem, grade: ReviewGrade, at date: Date = Date()) throws {
        try db.run("INSERT INTO review_log(item_id, grade, reviewed_at) VALUES (?, ?, ?)", [.text(item.id), .text(grade.rawValue), SQLValue(date)])
    }

    func reviewItems(dueBefore date: Date? = nil) throws -> [ReviewItem] {
        let rows = try date.map { try db.query("SELECT * FROM review_items WHERE due_at <= ? ORDER BY due_at", [SQLValue($0)]) }
            ?? db.query("SELECT * FROM review_items ORDER BY due_at")
        return rows.compactMap(Self.reviewItem)
    }

    func reviewCountByDay(since: Date) throws -> [String: Int] {
        var result: [String: Int] = [:]
        for row in try db.query("SELECT reviewed_at FROM review_log WHERE reviewed_at >= ?", [SQLValue(since)]) {
            if let d = row["reviewed_at"].date { result[DayKey.string(d), default: 0] += 1 }
        }
        return result
    }

    func deleteReviewItem(_ id: String) throws {
        try db.run("DELETE FROM review_items WHERE id = ?", [.text(id)])
    }

    private static func reviewItem(_ row: SQLRow) -> ReviewItem? {
        guard let kind = ReviewItem.Kind(rawValue: row["kind"].string ?? ""), let ref = row["ref_id"].string else { return nil }
        return ReviewItem(kind: kind, refID: ref, state: ReviewState(
            ease: row["ease"].double ?? 2.5, intervalDays: row["interval_days"].double ?? 0,
            repetitions: row["repetitions"].int ?? 0, lapses: row["lapses"].int ?? 0, due: row["due_at"].date ?? Date()
        ), lastReviewedAt: row["last_reviewed_at"].date)
    }
}

// MARK: - Code library

extension AppDatabase {
    func snippets() throws -> [Snippet] {
        try db.query("SELECT * FROM snippets ORDER BY favorite DESC, updated_at DESC").map {
            Snippet(id: $0["id"].string ?? UUID().uuidString, kind: Snippet.Kind(rawValue: $0["kind"].string ?? "") ?? .snippet,
                    title: $0["title"].string ?? "", summary: $0["summary"].string ?? "", technologyID: $0["technology_id"].string,
                    language: $0["language"].string ?? "plaintext",
                    tags: ($0["tags"].string ?? "").split(separator: ",").map { $0.trimmingCharacters(in: .whitespaces) }.filter { !$0.isEmpty },
                    code: $0["code"].string ?? "", favorite: $0["favorite"].bool,
                    createdAt: $0["created_at"].date ?? Date(), updatedAt: $0["updated_at"].date ?? Date())
        }
    }

    func save(_ s: Snippet) throws {
        try db.run("""
            INSERT INTO snippets(id, kind, title, summary, technology_id, language, tags, code, favorite, created_at, updated_at)
            VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
            ON CONFLICT(id) DO UPDATE SET kind = excluded.kind, title = excluded.title, summary = excluded.summary,
              technology_id = excluded.technology_id, language = excluded.language, tags = excluded.tags, code = excluded.code,
              favorite = excluded.favorite, updated_at = excluded.updated_at
            """, [.text(s.id), .text(s.kind.rawValue), .text(s.title), .text(s.summary), SQLValue(s.technologyID), .text(s.language),
                  .text(s.tags.joined(separator: ",")), .text(s.code), SQLValue(s.favorite), SQLValue(s.createdAt), SQLValue(s.updatedAt)])
    }

    func deleteSnippet(_ id: String) throws {
        try db.run("DELETE FROM snippets WHERE id = ?", [.text(id)])
    }
}
