import Foundation
import Testing

@Suite("Markdown & exercise parsing")
struct ParsingTests {
    @Test func parsesLessonBlocks() throws {
        let md = """
        # Variables

        A **variable** is a name
        bound to a value.

        > [!TIP] Naming
        > Use `snake_case`.

        - one
        - two
          continued

        | Type | Example |
        |------|---------|
        | int  | `3`     |

        ```python
        x = 1
        print(x)
        ```

        ```python norun
        bad syntax
        ```

        ```quiz id=q1 type=single skill=s1
        ? What prints?
        ~~~
        print(1 + 1)
        ~~~
        - 11
        + 2
        > Integers add.
        ```

        ```quiz type=truefalse
        ? Python is compiled to bytecode.
        = true
        > CPython compiles to bytecode first.
        ```

        ```exercise
        ex-1
        ```
        """
        var parser = MarkdownParser(fileName: "t.md", lessonID: "l1") { RuntimeCatalog.runtimeID(forLanguage: $0) != nil }
        let blocks = try parser.parse(md)
        #expect(blocks.count == 10)
        #expect(blocks[1] == .paragraph("A **variable** is a name bound to a value."))
        guard case .callout(let kind, let title, let body) = blocks[2] else { Issue.record("callout"); return }
        #expect(kind == .tip && title == "Naming" && body == [.paragraph("Use `snake_case`.")])
        #expect(blocks[3] == .list(items: ["one", "two continued"], ordered: false))
        #expect(blocks[4] == .table(header: ["Type", "Example"], rows: [["int", "`3`"]]))
        guard case .code(let runnable) = blocks[5], case .code(let static_) = blocks[6] else { Issue.record("code"); return }
        #expect(runnable.runnable && !static_.runnable)
        guard case .quiz(let q) = blocks[7] else { Issue.record("quiz"); return }
        #expect(q.id == "q1" && q.code == "print(1 + 1)" && q.correctOptions == [1] && q.skills == ["s1"] && q.codeLanguage == "python")
        guard case .quiz(let tf) = blocks[8] else { Issue.record("tf"); return }
        #expect(tf.kind == .truefalse && tf.correctOptions == [0] && tf.id == "l1-q2")
    }

    @Test func rejectsUnclosedFence() {
        var parser = MarkdownParser(fileName: "t.md", lessonID: "l") { _ in true }
        #expect(throws: ContentParseError.self) { try parser.parse("```python\nx = 1\n") }
    }

    @Test func gradesFreeTextAnswers() {
        let q = Question(id: "q", kind: .predict, prompt: "?", code: nil, codeLanguage: nil, options: [], correctOptions: [],
                         acceptedAnswers: ["Hello  world\n42"], explanation: "", skills: [], lessonID: "l")
        #expect(q.accepts(text: "  Hello world \n42\n"))
        #expect(!q.accepts(text: "hello world\n42"))
    }

    @Test func parsesExerciseFile() throws {
        let md = """
        ---
        id: ex-1
        title: Add
        kind: write
        difficulty: beginner
        runtime: python
        skills: a, b
        ---
        ## Description
        Write `add`.

        ## Starter
        ```python
        def add(a, b):
            pass
        ```

        ## Solution
        ```python
        def add(a, b):
            return a + b
        ```

        ## Hints
        1. Think about `return`.
        2. Use `+`
           on both.

        ## Tests
        ```test name="adds"
        @@append
        print(add(2, 3))
        @@expect
        5
        ```
        ```test name="hidden" hidden
        @@stdin
        x
        @@contains
        ok
        ```

        ## Checks
        - require `return` Use return.
        - forbid `print\\(` Do not print inside the function.
        """
        let e = try ExerciseParser.parse(md, fileName: "e.md", technologyID: "python", courseID: "c")
        #expect(e.id == "ex-1" && e.skills == ["a", "b"] && e.entryFile == "main.py")
        #expect(e.starter.first?.contents.contains("pass") == true)
        #expect(e.hints == ["Think about `return`.", "Use `+` on both."])
        #expect(e.tests.count == 2)
        #expect(e.tests[0].append == "print(add(2, 3))" && e.tests[0].expected == "5")
        #expect(e.tests[1].hidden && e.tests[1].stdin == "x" && e.tests[1].expectContains == ["ok"])
        #expect(e.checks == [CodeCheck(kind: .require, pattern: "return", message: "Use return."),
                             CodeCheck(kind: .forbid, pattern: "print\\(", message: "Do not print inside the function.")])
    }
}

@Suite("Persistence")
struct PersistenceTests {
    @Test func migratesAndStoresProgress() throws {
        let db = try AppDatabase(path: nil)
        #expect(try db.db.scalar("PRAGMA user_version").int == AppDatabase.schemaVersion)
        try db.startLesson("l1", courseID: "c")
        try db.completeLesson("l1", courseID: "c")
        try db.recordAnswer(questionID: "q1", lessonID: "l1", correct: false, answer: "a")
        try db.recordAnswer(questionID: "q1", lessonID: "l1", correct: true, answer: "b")
        try db.recordAnswer(questionID: "q2", lessonID: "l1", correct: false, answer: "c")
        try db.recordExerciseAttempt(exerciseID: "e1", passed: false, score: 50, testsPassed: 1, testsTotal: 2, hintsUsed: 0, solutionViewed: false, code: "")
        try db.recordExerciseAttempt(exerciseID: "e1", passed: true, score: 100, testsPassed: 2, testsTotal: 2, hintsUsed: 1, solutionViewed: false, code: "")
        let s = try db.snapshot()
        #expect(s.isCompleted("l1"))
        #expect(s.latestAnswers == ["q1": true, "q2": false])
        #expect(s.totalAnswers == 3 && s.correctAnswers == 1)
        #expect(s.passedExercises == ["e1"])
        #expect(try db.incorrectQuestionIDs() == ["q2"])
    }

    @Test func preferencesRoundTrip() throws {
        let db = try AppDatabase(path: nil)
        var profile = LearnerProfile()
        profile.technologies = ["python", "sql"]
        profile.reasons = [.career]
        try db.save(profile: profile)
        #expect(db.profile == profile)
        var settings = AppSettings()
        settings.editorFontSize = 15
        try db.save(settings: settings)
        #expect(db.settings.editorFontSize == 15)
    }

    @Test func refusesNewerSchema() throws {
        let path = NSTemporaryDirectory() + "dp-newer-\(UUID().uuidString).sqlite"
        defer { try? FileManager.default.removeItem(atPath: path) }
        do {
            let c = try SQLiteConnection(path: path)
            try c.execute("PRAGMA user_version = 999")
        }
        #expect(throws: DatabaseError.self) { try AppDatabase(path: path) }
    }

    @Test func backupAndRestoreRoundTrip() throws {
        let dir = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        try FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: dir) }
        let db = try AppDatabase(path: dir.appendingPathComponent("live.sqlite").path)
        try db.completeLesson("l1", courseID: "c")
        let backupURL = dir.appendingPathComponent("backup.sqlite")
        try BackupService.backup(db, to: backupURL)
        try db.completeLesson("l2", courseID: "c")
        try BackupService.restore(db, from: backupURL)
        let s = try db.snapshot()
        #expect(s.isCompleted("l1") && !s.isCompleted("l2"))
    }

    @Test func restoreRejectsForeignFiles() throws {
        let path = NSTemporaryDirectory() + "dp-foreign-\(UUID().uuidString).sqlite"
        defer { try? FileManager.default.removeItem(atPath: path) }
        do { let c = try SQLiteConnection(path: path); try c.execute("CREATE TABLE x(y)") }
        let db = try AppDatabase(path: nil)
        #expect(throws: DatabaseError.self) { try BackupService.restore(db, from: URL(fileURLWithPath: path)) }
    }

    @Test func jsonExportImportRoundTrip() throws {
        let source = try AppDatabase(path: nil)
        try source.completeLesson("l1", courseID: "c")
        var snippet = Snippet()
        snippet.title = "List comprehension"
        snippet.code = "[x * 2 for x in xs]"
        snippet.tags = ["python", "lists"]
        try source.save(snippet)
        try source.recordAnswer(questionID: "q", lessonID: nil, correct: true, answer: "it's \"quoted\"")
        let data = try BackupService.exportJSON(source)

        let target = try AppDatabase(path: nil)
        try target.completeLesson("other", courseID: "c")
        try BackupService.importJSON(target, data: data)
        #expect(try target.snapshot() == source.snapshot())
        #expect(try target.snippets().first?.tags == ["python", "lists"])
        #expect(throws: DatabaseError.self) { try BackupService.importJSON(target, data: Data("{\"format\":\"x\",\"schemaVersion\":1,\"exportedAt\":0,\"tables\":{}}".utf8)) }
    }

    @Test func reviewItemsAndStudyTime() throws {
        let db = try AppDatabase(path: nil)
        let now = Date()
        try db.upsert(ReviewItem(kind: .question, refID: "q1", state: ReviewState(due: now.addingTimeInterval(-60))))
        try db.upsert(ReviewItem(kind: .flashcard, refID: "f1", state: ReviewState(due: now.addingTimeInterval(86_400))))
        #expect(try db.reviewItems(dueBefore: now).map(\.refID) == ["q1"])
        try db.addStudyTime(seconds: 120, context: "lesson", technologyID: "python", startedAt: now)
        #expect(try db.studySecondsByDay()[DayKey.string(now)] == 120)
        #expect(try db.activeDays().contains(DayKey.string(now)))
    }
}

@Suite("Learning engine")
struct LearningTests {
    @Test func spacedRepetitionGrowsIntervals() {
        let now = Date(timeIntervalSince1970: 1_000_000)
        var s = ReviewState(due: now)
        s = SpacedRepetition.next(s, grade: .good, now: now)
        #expect(s.intervalDays == 1 && s.repetitions == 1)
        s = SpacedRepetition.next(s, grade: .good, now: now)
        #expect(s.intervalDays == 3)
        s = SpacedRepetition.next(s, grade: .good, now: now)
        #expect(s.intervalDays == 8)
        let lapsed = SpacedRepetition.next(s, grade: .again, now: now)
        #expect(lapsed.repetitions == 0 && lapsed.lapses == 1 && lapsed.due == now.addingTimeInterval(600))
        #expect(lapsed.ease < s.ease)
        var hard = ReviewState(ease: 1.35)
        for _ in 0..<5 { hard = SpacedRepetition.next(hard, grade: .hard, now: now) }
        #expect(hard.ease >= SpacedRepetition.minimumEase)
    }

    @Test func streaks() {
        let cal = Calendar(identifier: .gregorian)
        let today = cal.date(from: DateComponents(year: 2026, month: 3, day: 10, hour: 12))!
        let days: Set<String> = ["2026-03-09", "2026-03-08", "2026-03-07", "2026-03-01", "2026-03-02"]
        #expect(StreakCalculator.current(activeDays: days, today: today, calendar: cal) == 3)
        #expect(StreakCalculator.current(activeDays: days.union(["2026-03-10"]), today: today, calendar: cal) == 4)
        #expect(StreakCalculator.current(activeDays: ["2026-03-05"], today: today, calendar: cal) == 0)
        #expect(StreakCalculator.longest(activeDays: days, calendar: cal) == 3)
    }

    @Test func masteryLevels() {
        #expect(MasteryCalculator.level(score: 0, active: false) == .notStarted)
        #expect(MasteryCalculator.level(score: 0.1, active: true) == .introduced)
        #expect(MasteryCalculator.level(score: 0.5, active: true) == .practicing)
        #expect(MasteryCalculator.level(score: 0.8, active: true) == .proficient)
        #expect(MasteryCalculator.level(score: 0.95, active: true) == .mastered)
    }

    @Test func outputMatcherIgnoresTrailingWhitespace() {
        #expect(OutputMatcher.normalize("a  \nb\n\n") == "a\nb")
        #expect(OutputMatcher.firstDifference(expected: "a\nb", actual: "a\nc").contains("Line 2"))
    }

    @Test func freeTextAnswersIgnoreSmartPunctuation() {
        #expect(Question.normalize("print(“hi”)  ") == Question.normalize("print(\"hi\")"))
        #expect(Question.normalize("it’s 3 – 1") == "it's 3 - 1")
        #expect(Question.normalize("a  b\n c ") == "a b\nc")
    }

    @Test func resultSetComparison() {
        let e = SQLStatementResult(id: 0, sql: "", columns: ["a"], rows: [[.integer(1)], [.integer(2)]], changes: 0, truncated: false)
        let a = SQLStatementResult(id: 0, sql: "", columns: ["x"], rows: [[.real(2.0)], [.integer(1)]], changes: 0, truncated: false)
        #expect(ResultSetComparator.compare(expected: e, actual: a, ordered: false) == nil)
        #expect(ResultSetComparator.compare(expected: e, actual: a, ordered: true) != nil)
    }
}
