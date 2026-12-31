import Foundation
import Testing

/// Quality gate for the bundled curriculum: structure, references, and that the code actually works.
@Suite("Bundled content", .serialized)
struct ContentTests {
    static let root = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
    static let library = ContentLoader.load(sources: [ContentSource(url: root.appendingPathComponent("Resources/Content"), name: "Built-in", isBuiltIn: true)])
    static let datasets = DatasetStore(directory: root.appendingPathComponent("Resources/Datasets"))
    static let practiceServer: Void = {
        WebLibraries.directory = root.appendingPathComponent("Resources/WebLibs")
        // Optional packs (NumPy, PyTorch) for content tests live in build/, never in the learner's data.
        PythonEnvironment.root = root.appendingPathComponent("build/Environments", isDirectory: true)
        let graphQL = try? String(contentsOf: root.appendingPathComponent("Resources/WebLibs/graphql.js"), encoding: .utf8)
        let done = DispatchSemaphore(value: 0)
        Task.detached { try? await PracticeServer.shared.start(graphQLLibrary: graphQL); done.signal() }
        done.wait()
    }()
    static let registry = RuntimeRegistry()

    init() { _ = Self.practiceServer }

    /// `TEST_RUNNER_DP_COURSE=<course id>` limits the slow checks to one course while authoring content.
    static let courseFilter = ProcessInfo.processInfo.environment["DP_COURSE"]
    static func included(courseID: String?) -> Bool { courseFilter == nil || courseFilter == courseID }

    @Test func contentLoadsWithoutErrors() {
        let errors = Self.library.issues.filter { $0.severity == .error }
        #expect(errors.isEmpty, "\(errors.map { "\($0.location): \($0.message)" }.joined(separator: "\n"))")
        #expect(Self.library.technologies.count >= 40)
    }

    @Test func foundationalPathsHaveRealCourses() {
        for tech in ["fundamentals", "python", "javascript", "html", "css", "typescript", "sql", "git"] {
            let courses = Self.library.courses(for: tech)
            #expect(!courses.isEmpty, "\(tech) has no course")
            #expect(courses.allSatisfy { !$0.lessons.isEmpty }, "\(tech) course without lessons")
        }
    }

    @Test func everyLessonHasSubstance() {
        for lesson in Self.library.lessons.values {
            let words = lesson.searchableText.split(whereSeparator: \.isWhitespace).count
            #expect(words >= 150, "\(lesson.id) is too short (\(words) words)")
            #expect(!lesson.questions.isEmpty, "\(lesson.id) has no knowledge check")
        }
    }

    @Test func everySolutionPassesAndEveryStarterFails() async throws {
        let evaluator = ExerciseEvaluator(registry: Self.registry) { Self.datasets.sql(named: $0, runtime: $1) }
        for exercise in Self.library.exerciseList where exercise.runtime != "web" && Self.included(courseID: exercise.courseID) {
            guard await Self.registry.status(exercise.runtime).isAvailable else { continue }
            let solution = await evaluator.evaluate(exercise, files: exercise.solution, limits: .default, mode: .sandboxed)
            #expect(solution.duration > 0, "\(exercise.id): evaluation duration not recorded")
            #expect(solution.passed, "\(exercise.id) solution fails: \(solution.tests.filter { !$0.passed }.map { "\($0.name): \($0.message ?? "")" }) \(solution.failedChecks) \(solution.compileError ?? "") \(solution.unavailable ?? "")")
            if exercise.kind != .project || exercise.starter != exercise.solution {
                let starter = await evaluator.evaluate(exercise, files: exercise.starter, limits: .default, mode: .sandboxed)
                #expect(!starter.passed, "\(exercise.id) starter already passes")
            }
        }
    }

    @MainActor
    @Test func webSolutionsPassAndStartersFail() async throws {
        for exercise in Self.library.exerciseList where exercise.runtime == "web" && Self.included(courseID: exercise.courseID) {
            let solution = await WebExerciseEvaluator.evaluate(exercise, files: exercise.solution)
            #expect(solution.passed, "\(exercise.id) solution fails: \(solution.tests.filter { !$0.passed }.map { "\($0.name): \($0.message ?? "")" }) \(solution.failedChecks) \(solution.unavailable ?? "")")
            let starter = await WebExerciseEvaluator.evaluate(exercise, files: exercise.starter)
            #expect(!starter.passed, "\(exercise.id) starter already passes")
        }
    }

    @Test func predictTheOutputAnswersMatchRealOutput() async throws {
        for question in Self.library.allQuestions where question.kind == .predict
            && Self.included(courseID: Self.library.course(containing: question.lessonID)?.id) {
            guard let code = question.code, let language = question.codeLanguage,
                  let runtimeID = RuntimeCatalog.runtimeID(forLanguage: language), runtimeID != "web",
                  let runtime = Self.registry.runtime(runtimeID), await runtime.detect().isAvailable else { continue }
            let entry = runtime.defaultEntry
            let result = await runtime.execute(ExecutionRequest(files: [SourceFile(name: entry, language: language, contents: code)], entry: entry)) { _ in }
            #expect(question.accepts(text: result.stdout), "\(question.id): expected \(question.acceptedAnswers) but the program printed \(result.stdout.debugDescription) \(result.stderr)")
        }
    }

    @Test func runnableExamplesBehaveAsDeclared() async throws {
        for lesson in Self.library.lessons.values where Self.included(courseID: lesson.courseID) {
            for sample in Self.samples(lesson.blocks) where sample.runnable {
                guard let runtimeID = RuntimeCatalog.runtimeID(for: sample), runtimeID != "web",
                      let runtime = Self.registry.runtime(runtimeID), await runtime.detect().isAvailable else { continue }
                let entry = RuntimeCatalog.defaultEntry(forRuntime: runtimeID, language: sample.language)
                var files = [SourceFile(name: entry, language: sample.language, contents: sample.code)]
                if let dataset = sample.dataset {
                    let sql = try #require(Self.datasets.sql(named: dataset, runtime: runtimeID), "\(lesson.id) uses unknown dataset \(dataset)")
                    files.append(SourceFile(name: SQLiteRuntime.setupFile, language: "sql", contents: sql))
                }
                let request = ExecutionRequest(files: files, entry: entry, stdin: sample.sampleInput ?? "")
                let result = await runtime.execute(request) { _ in }
                #expect(result.succeeded != sample.expectsError,
                        "\(lesson.id) example \(sample.expectsError ? "should fail" : "failed"): \(sample.code.prefix(80))… \(result.stderr) \(result.compileOutput)")
            }
        }
    }

    static func samples(_ blocks: [LessonBlock]) -> [CodeSample] {
        blocks.flatMap { block -> [CodeSample] in
            switch block {
            case .code(let s): [s]
            case .callout(_, _, let body): samples(body)
            default: []
            }
        }
    }

    @Test func datasetsLoadCleanly() throws {
        for name in Self.datasets.names {
            let engine = try SQLEngine()
            let out = engine.run(Self.datasets.sql(named: name) ?? "", timeout: 10, maxRows: 0)
            #expect(out.error == nil, "\(name): \(out.error?.message ?? "")")
        }
    }

    @Test func datasetsLoadOnDatabaseServers() async throws {
        for server in SQLServer.all where await Self.registry.status(server.id).isAvailable {
            for name in Self.datasets.names {
                let sql = try #require(Self.datasets.sql(named: name, runtime: server.id))
                let output = try await SQLServerManager.shared.withScratchDatabase(server) { db in
                    await SQLServerManager.shared.run(server, database: db, script: sql, timeout: 30, maxRows: 0)
                }
                #expect(output.error == nil, "\(name) on \(server.id): \(output.error?.message ?? "")")
            }
        }
    }

    /// Translations may only change prose: code, quiz answers, ids and exercise files must equal the original,
    /// so everything the tests above verified stays true in every language.
    @Test(arguments: ["it"]) func translationsMatchTheOriginals(language: String) throws {
        let translated = ContentLoader.load(sources: [ContentSource(url: Self.root.appendingPathComponent("Resources/Content"), name: "Built-in", isBuiltIn: true)],
                                            language: language)
        let errors = translated.issues.filter { $0.severity == .error }
        #expect(errors.isEmpty, "\(errors.map { "\($0.location): \($0.message)" }.joined(separator: "\n"))")
        #expect(translated.lessons.count == Self.library.lessons.count)
        // Every piece of built-in content ships translated: a missing overlay shows up here, not as English mid-course.
        var untranslated: [String] = Self.library.lessons.filter { translated.lessons[$0.key]?.blocks == $0.value.blocks }.keys.sorted()
        untranslated += Self.library.exerciseList.filter { translated.exercise($0.id)?.description == $0.description }.map(\.id)
        untranslated += zip(Self.library.courses, translated.courses).filter { $0.0.summary == $0.1.summary }.map { $0.0.id }
        untranslated += zip(Self.library.projects, translated.projects).filter { $0.0.summary == $0.1.summary }.map { $0.0.id }
        untranslated += zip(Self.library.technologies, translated.technologies).filter { $0.0.summary == $0.1.summary }.map { $0.0.id }
        #expect(untranslated.isEmpty, "\(language): not translated: \(untranslated.joined(separator: ", "))")
        for (id, lesson) in Self.library.lessons {
            let other = try #require(translated.lessons[id])
            #expect(Self.signature(lesson.blocks) == Self.signature(other.blocks), "\(language)/\(id): code, quizzes or exercises differ from the original")
        }
        for exercise in Self.library.exerciseList {
            let other = try #require(translated.exercise(exercise.id))
            let unnamed = { (tests: [TestCase]) in tests.map { var t = $0; t.name = ""; return t } }
            #expect(unnamed(other.tests) == unnamed(exercise.tests) && other.starter == exercise.starter && other.solution == exercise.solution && other.checks == exercise.checks,
                    "\(language)/\(exercise.id): files or tests differ")
            #expect(other.hints.count == exercise.hints.count, "\(language)/\(exercise.id): \(other.hints.count) hints instead of \(exercise.hints.count)")
        }
    }

    static func signature(_ blocks: [LessonBlock]) -> [String] {
        blocks.flatMap { block -> [String] in
            switch block {
            case .code(let c):
                ["code \(c.language) \(c.runnable) \(c.expectsError) \(c.dataset ?? "-") \(c.runtime ?? "-") \(c.sampleInput ?? "-")\n\(c.code)"]
            case .quiz(let q):
                ["quiz \(q.id) \(q.kind) \(q.correctOptions.sorted()) \(q.options.count) \(q.acceptedAnswers) \(q.code ?? "-") \(q.skills)"]
            case .exercise(let id): ["exercise \(id)"]
            case .callout(_, _, let body): signature(body)
            default: []
            }
        }
    }

    @Test func searchFindsLessons() {
        let index = SearchIndex(library: Self.library, snippets: [])
        #expect(index.search("dictionary").contains { $0.kind == .lesson })
        #expect(index.search("python").first?.kind == .technology)
    }
}

@Suite("Git simulator")
struct GitSimulatorTests {
    private func run(_ sim: inout GitSimulator, _ lines: [String]) throws {
        for l in lines { _ = try sim.execute(l) }
    }

    @Test func commitAndStatus() throws {
        var sim = GitSimulator()
        #expect(throws: GitSimulator.Failure.self) { try sim.execute("git status") }
        try run(&sim, ["git init", "echo \"# Hi\" > README.md"])
        #expect(sim.state(of: "README.md") == .untracked)
        try run(&sim, ["git add README.md"])
        #expect(sim.state(of: "README.md") == .staged)
        let out = try sim.execute("git commit -m \"Add README\"")
        #expect(out.contains("Add README"))
        #expect(sim.state(of: "README.md") == .clean)
        #expect(try sim.execute("git status").contains("working tree clean"))
        #expect(GitMission.all[0].isComplete(sim))
    }

    @Test func fastForwardMerge() throws {
        var sim = GitSimulator()
        try run(&sim, ["git init", "echo a > f.txt", "git add .", "git commit -m one",
                       "git switch -c feature", "echo b >> f.txt", "git commit -am two",
                       "git switch main"])
        #expect(sim.working["f.txt"] == "a\n")
        let out = try sim.execute("git merge feature")
        #expect(out.contains("Fast-forward"))
        #expect(sim.working["f.txt"] == "a\nb\n")
        #expect(GitMission.all[1].isComplete(sim))
    }

    @Test func conflictResolution() throws {
        var sim = GitSimulator()
        try run(&sim, ["git init", "echo base > s.txt", "git add .", "git commit -m base",
                       "git switch -c idea", "echo blue > s.txt", "git commit -am blue",
                       "git switch main", "echo red > s.txt", "git commit -am red"])
        let out = try sim.execute("git merge idea")
        #expect(out.contains("CONFLICT"))
        #expect(sim.working["s.txt"]?.contains("<<<<<<< HEAD") == true)
        #expect(throws: GitSimulator.Failure.self) { try sim.execute("git commit -m merge") }
        try run(&sim, ["echo purple > s.txt", "git add s.txt", "git commit -m \"Merge idea\""])
        #expect(sim.commits.values.contains { $0.parents.count == 2 })
        #expect(GitMission.all[2].isComplete(sim))
    }

    @Test func checkoutProtectsLocalChanges() throws {
        var sim = GitSimulator()
        try run(&sim, ["git init", "echo 1 > a.txt", "git add .", "git commit -m one", "git branch other",
                       "echo 2 > a.txt", "git commit -am two", "echo 3 > a.txt"])
        #expect(throws: GitSimulator.Failure.self) { try sim.execute("git checkout other") }
        try run(&sim, ["git restore a.txt", "git checkout other"])
        #expect(sim.working["a.txt"] == "1\n")
    }

    @Test func automaticThreeWayMerge() throws {
        var sim = GitSimulator()
        try run(&sim, ["git init", "echo a > a.txt", "echo b > b.txt", "git add .", "git commit -m base",
                       "git switch -c x", "echo A > a.txt", "git commit -am x",
                       "git switch main", "echo B > b.txt", "git commit -am main", "git merge x"])
        #expect(sim.working == ["a.txt": "A\n", "b.txt": "B\n"])
        #expect(sim.orderedCommits.first?.parents.count == 2)
    }

    @Test func tokenizerHandlesQuotesAndRedirects() {
        #expect(GitSimulator.tokenize("echo \"hello world\">>f.txt") == ["echo", "hello world", ">>", "f.txt"])
        #expect(GitSimulator.tokenize("git commit -m 'fix: x'") == ["git", "commit", "-m", "fix: x"])
    }
}
