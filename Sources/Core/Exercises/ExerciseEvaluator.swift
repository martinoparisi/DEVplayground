import Foundation

struct TestOutcome: Sendable, Hashable, Identifiable {
    let id: Int
    let name: String
    let hidden: Bool
    let passed: Bool
    let input: String
    let expected: String?
    let actual: String
    /// Error output or explanation shown under a failed test.
    let message: String?
}

struct EvaluationReport: Sendable, Hashable {
    var exerciseID: String
    var tests: [TestOutcome] = []
    var failedChecks: [String] = []
    /// Set when the code could not be compiled/parsed; every test fails with it.
    var compileError: String?
    var unavailable: String?
    var explanation: String?
    var duration: TimeInterval = 0

    var passedCount: Int { tests.filter(\.passed).count }
    var total: Int { tests.count }
    var passed: Bool { unavailable == nil && compileError == nil && total > 0 && passedCount == total && failedChecks.isEmpty }
    /// 0–100; static checks count as one extra test each.
    var score: Double {
        let totalItems = total + failedChecks.count
        guard totalItems > 0, unavailable == nil else { return 0 }
        return (Double(passedCount) / Double(totalItems) * 100).rounded()
    }
}

/// Grades exercises by running real code. Web exercises are graded in the app (WebKit) with the same report type.
struct ExerciseEvaluator: Sendable {
    let registry: RuntimeRegistry
    /// Returns the SQL that creates a named dataset for a runtime (`sqlite`, `postgres`, `mysql`).
    let datasetSQL: @Sendable (_ name: String, _ runtime: String) -> String?

    func evaluate(_ exercise: Exercise, files: [SourceFile], limits: ExecutionLimits, mode: ExecutionMode) async -> EvaluationReport {
        var report = EvaluationReport(exerciseID: exercise.id)
        let start = Date()
        report.failedChecks = Self.failedChecks(exercise.checks, files: files)

        switch exercise.runtime {
        case "sqlite":
            evaluateSQL(exercise, files: files, into: &report)
        case let id where SQLServer.named(id) != nil:
            await evaluateServerSQL(exercise, server: SQLServer.named(id)!, files: files, limits: limits, into: &report)
        case "config":
            evaluateConfig(exercise, files: files, into: &report)
        case "web":
            report.unavailable = String(localized: "Web exercises are graded in the app's preview.")
        default:
            await evaluateProcess(exercise, files: files, limits: limits, mode: mode, into: &report)
        }
        // Set before returning: a `defer` would run after the struct was already copied out.
        report.duration = Date().timeIntervalSince(start)
        return report
    }

    static func failedChecks(_ checks: [CodeCheck], files: [SourceFile]) -> [String] {
        let code = files.map(\.contents).joined(separator: "\n")
        return checks.compactMap { check in
            guard let regex = try? Regex(check.pattern) else { return nil }
            let found = code.contains(regex)
            switch check.kind {
            case .require: return found ? nil : check.message
            case .forbid: return found ? check.message : nil
            }
        }
    }

    // MARK: Process runtimes

    private func evaluateProcess(_ exercise: Exercise, files: [SourceFile], limits: ExecutionLimits, mode: ExecutionMode,
                                 into report: inout EvaluationReport) async {
        guard let runtime = registry.runtime(exercise.runtime) else {
            report.unavailable = String(localized: "Unknown runtime '\(exercise.runtime)'"); return
        }
        let availability = await registry.status(exercise.runtime)
        guard availability.isAvailable else {
            report.unavailable = "\(runtime.displayName) is not installed. \(runtime.install.summary)"; return
        }
        let entry = exercise.entryFile

        for (index, test) in exercise.tests.enumerated() {
            if Task.isCancelled { return }
            PracticeServer.shared.reset()  // practice API data starts fresh for every test
            var testFiles = files
            if !test.append.isEmpty, let i = testFiles.firstIndex(where: { $0.name == entry }) {
                testFiles[i].contents += "\n" + test.append + "\n"
            }
            let request = ExecutionRequest(files: testFiles, entry: entry, stdin: test.stdin, limits: limits, mode: mode)
            let result = await runtime.execute(request) { _ in }

            if case .unavailable(let message) = result.outcome { report.unavailable = message; return }
            if result.outcome == .compileError {
                report.compileError = result.compileOutput
                report.explanation = ErrorExplainer.explain(result.compileOutput)
                report.tests = exercise.tests.enumerated().map { i, t in
                    TestOutcome(id: i, name: t.name, hidden: t.hidden, passed: false, input: t.stdin, expected: t.expected,
                                actual: "", message: "Compilation failed")
                }
                return
            }

            var passed = result.outcome == .success
            var message: String?
            if passed {
                if let expected = test.expected, OutputMatcher.normalize(result.stdout) != OutputMatcher.normalize(expected) {
                    passed = false
                    message = OutputMatcher.firstDifference(expected: expected, actual: result.stdout)
                }
                for needle in test.expectContains where !result.stdout.contains(needle) {
                    passed = false
                    message = String(localized: "Output should contain “\(needle)”.")
                }
            } else {
                let detail = ErrorExplainer.explain(result.outcome, limits: limits) ?? ErrorExplainer.explain(result.stderr)
                message = [result.outcome.title, detail, result.stderr.isEmpty ? nil : String(result.stderr.suffix(1500))]
                    .compactMap { $0 }.joined(separator: "\n")
                if report.explanation == nil { report.explanation = detail }
            }
            report.tests.append(TestOutcome(id: index, name: test.name, hidden: test.hidden, passed: passed,
                                            input: test.stdin, expected: test.expected, actual: result.stdout, message: message))
        }
    }

    // MARK: SQL

    private func evaluateSQL(_ exercise: Exercise, files: [SourceFile], into report: inout EvaluationReport) {
        let learnerSQL = files.first { $0.name == exercise.entryFile }?.contents ?? files.first?.contents ?? ""
        let solutionSQL = exercise.solution.first?.contents ?? ""
        let seed = exercise.dataset.flatMap { datasetSQL($0, "sqlite") } ?? ""
        if exercise.dataset != nil && seed.isEmpty { report.unavailable = String(localized: "Dataset '\(exercise.dataset!)' is missing."); return }

        for (index, test) in exercise.tests.enumerated() {
            do {
                let expectedEngine = try SQLEngine(), actualEngine = try SQLEngine()
                if !seed.isEmpty {
                    _ = expectedEngine.run(seed, timeout: 10, maxRows: 0)
                    _ = actualEngine.run(seed, timeout: 10, maxRows: 0)
                }
                let expectedRun = expectedEngine.run(solutionSQL)
                let actualRun = actualEngine.run(learnerSQL)
                if let error = actualRun.error {
                    let explanation = ErrorExplainer.explain(error.message)
                    report.explanation = report.explanation ?? explanation
                    report.tests.append(TestOutcome(id: index, name: test.name, hidden: test.hidden, passed: false, input: "",
                                                    expected: nil, actual: "", message: ["Error: \(error.message)", explanation].compactMap { $0 }.joined(separator: "\n")))
                    continue
                }
                let expected: SQLStatementResult?
                let actual: SQLStatementResult?
                if let query = test.query {
                    expected = expectedEngine.run(query).lastQuery
                    actual = actualEngine.run(query).lastQuery
                } else {
                    expected = expectedRun.lastQuery
                    actual = actualRun.lastQuery
                }
                guard let expected else {
                    report.tests.append(TestOutcome(id: index, name: test.name, hidden: test.hidden, passed: false, input: "", expected: nil,
                                                    actual: "", message: String(localized: "Exercise error: the reference solution produced no result.")))
                    continue
                }
                let comparison = ResultSetComparator.compare(expected: expected, actual: actual, ordered: exercise.ordered)
                report.tests.append(TestOutcome(
                    id: index, name: test.name, hidden: test.hidden, passed: comparison == nil, input: test.query ?? "",
                    expected: SQLTableFormatter.format(columns: expected.columns, rows: expected.rows, limit: 15),
                    actual: actual.map { SQLTableFormatter.format(columns: $0.columns, rows: $0.rows, limit: 15) } ?? "(no result set)",
                    message: comparison
                ))
            } catch {
                report.unavailable = "\(error)"; return
            }
        }
    }
}

extension ExerciseEvaluator {
    fileprivate func evaluateConfig(_ exercise: Exercise, files: [SourceFile], into report: inout EvaluationReport) {
        let text = files.first { $0.name == exercise.entryFile }?.contents ?? files.first?.contents ?? ""
        var documents: [YAMLValue] = []
        if ConfigRuntime.isYAML(exercise.entryFile) {
            do { documents = try YAMLParser.parseDocuments(text) } catch {
                report.compileError = String(localized: "YAML error — \(String(describing: error))")
                report.explanation = String(localized: "The file is not valid YAML, so nothing else can be checked. Look at the line mentioned: indentation must use spaces and be consistent.")
                report.tests = exercise.tests.enumerated().map { i, t in
                    TestOutcome(id: i, name: t.name, hidden: t.hidden, passed: false, input: "", expected: nil, actual: "", message: String(localized: "Invalid YAML"))
                }
                return
            }
        }
        for (index, test) in exercise.tests.enumerated() {
            var problems: [String] = []
            for pattern in test.matches {
                guard let regex = try? Regex(pattern) else { problems.append(String(localized: "Invalid pattern in exercise.")); continue }
                if !text.contains(regex) { problems.append(String(localized: "Missing: \(test.name).")) }
            }
            for pattern in test.rejects {
                guard let regex = try? Regex(pattern) else { problems.append(String(localized: "Invalid pattern in exercise.")); continue }
                if text.contains(regex) { problems.append(String(localized: "Not allowed: \(test.name).")) }
            }
            problems += test.yamlChecks.compactMap { ConfigRuntime.check($0, in: documents) }
            report.tests.append(TestOutcome(id: index, name: test.name, hidden: test.hidden, passed: problems.isEmpty, input: "",
                                            expected: nil, actual: "", message: problems.isEmpty ? nil : problems.joined(separator: "\n")))
        }
    }

    /// Same grading as SQLite, against fresh PostgreSQL/MySQL databases (solution and learner each get their own).
    fileprivate func evaluateServerSQL(_ exercise: Exercise, server: SQLServer, files: [SourceFile], limits: ExecutionLimits,
                                       into report: inout EvaluationReport) async {
        let availability = await registry.status(server.id)
        guard availability.isAvailable else {
            report.unavailable = availability.hint ?? "\(server.displayName) needs Docker. Open Settings › Runtimes."; return
        }
        let learnerSQL = files.first { $0.name == exercise.entryFile }?.contents ?? files.first?.contents ?? ""
        let solutionSQL = exercise.solution.first?.contents ?? ""
        let seed = exercise.dataset.flatMap { datasetSQL($0, server.id) } ?? ""
        if exercise.dataset != nil && seed.isEmpty { report.unavailable = String(localized: "Dataset '\(exercise.dataset!)' is missing."); return }
        let manager = SQLServerManager.shared
        let timeout = limits.wallSeconds

        do {
            report.tests = try await manager.withScratchDatabase(server) { expectedDB in
                try await manager.withScratchDatabase(server) { actualDB in
                    var outcomes: [TestOutcome] = []
                    for (index, test) in exercise.tests.enumerated() {
                        if index > 0 {
                            // Each test starts from fresh databases.
                            for db in [expectedDB, actualDB] {
                                await manager.dropDatabase(server, name: db)
                                try await manager.createDatabase(server, name: db)
                            }
                        }
                        if !seed.isEmpty {
                            _ = await manager.run(server, database: expectedDB, script: seed, timeout: 30, maxRows: 0)
                            _ = await manager.run(server, database: actualDB, script: seed, timeout: 30, maxRows: 0)
                        }
                        let expectedRun = await manager.run(server, database: expectedDB, script: solutionSQL, timeout: timeout)
                        let actualRun = await manager.run(server, database: actualDB, script: learnerSQL, timeout: timeout)
                        if let error = actualRun.error {
                            outcomes.append(TestOutcome(id: index, name: test.name, hidden: test.hidden, passed: false, input: "",
                                                        expected: nil, actual: "", message: "Error: \(error.message)"))
                            continue
                        }
                        var expected = expectedRun.lastQuery, actual = actualRun.lastQuery
                        if let query = test.query {
                            expected = await manager.run(server, database: expectedDB, script: query, timeout: timeout).lastQuery
                            actual = await manager.run(server, database: actualDB, script: query, timeout: timeout).lastQuery
                        }
                        guard let expected else {
                            outcomes.append(TestOutcome(id: index, name: test.name, hidden: test.hidden, passed: false, input: "", expected: nil,
                                                        actual: "", message: String(localized: "Exercise error: the reference solution produced no result. \(expectedRun.error?.message ?? "")")))
                            continue
                        }
                        let comparison = ResultSetComparator.compare(expected: expected, actual: actual, ordered: exercise.ordered)
                        outcomes.append(TestOutcome(
                            id: index, name: test.name, hidden: test.hidden, passed: comparison == nil, input: test.query ?? "",
                            expected: SQLTableFormatter.format(columns: expected.columns, rows: expected.rows, limit: 15),
                            actual: actual.map { SQLTableFormatter.format(columns: $0.columns, rows: $0.rows, limit: 15) } ?? "(no result set)",
                            message: comparison))
                    }
                    return outcomes
                }
            }
        } catch {
            report.unavailable = "\(error)"
        }
    }
}

enum OutputMatcher {
    /// Ignores trailing spaces on each line and trailing blank lines.
    static func normalize(_ s: String) -> String {
        s.replacingOccurrences(of: "\r\n", with: "\n")
            .split(separator: "\n", omittingEmptySubsequences: false)
            .map { $0.replacing(/\s+$/, with: "") }
            .joined(separator: "\n")
            .trimmingCharacters(in: .newlines)
    }

    static func firstDifference(expected: String, actual: String) -> String {
        let e = normalize(expected).components(separatedBy: "\n")
        let a = normalize(actual).components(separatedBy: "\n")
        for i in 0..<max(e.count, a.count) {
            let el = i < e.count ? e[i] : nil
            let al = i < a.count ? a[i] : nil
            if el != al {
                switch (el, al) {
                case (let x?, let y?): return String(localized: "Line \(i + 1) differs: expected “\(x)” but got “\(y)”.")
                case (let x?, nil): return String(localized: "Output ended early: line \(i + 1) should be “\(x)”.")
                case (nil, let y?): return String(localized: "Unexpected extra output on line \(i + 1): “\(y)”.")
                default: break
                }
            }
        }
        return String(localized: "Output differs.")
    }
}

enum ResultSetComparator {
    /// Returns nil when equal, otherwise a human-readable reason.
    static func compare(expected: SQLStatementResult, actual: SQLStatementResult?, ordered: Bool) -> String? {
        guard let actual else { return "Your SQL did not return a result set (the last statement should be a SELECT)." }
        if actual.columns.isEmpty && actual.rows.isEmpty && !expected.rows.isEmpty {
            return String(localized: "Your query returned no rows; expected \(expected.rows.count).")
        }
        if expected.columns.isEmpty && expected.rows.isEmpty { return actual.rows.isEmpty ? nil : String(localized: "Expected no rows but got \(actual.rows.count).") }
        if expected.columns.count != actual.columns.count {
            return String(localized: "Expected \(expected.columns.count) column(s) (\(expected.columns.joined(separator: ", "))) but got \(actual.columns.count).")
        }
        if expected.rows.count != actual.rows.count {
            return String(localized: "Expected \(expected.rows.count) row(s) but got \(actual.rows.count).")
        }
        func rowsEqual(_ a: [SQLValue], _ b: [SQLValue]) -> Bool { zip(a, b).allSatisfy { $0.gradingEquals($1) } }
        if ordered {
            for (i, (e, a)) in zip(expected.rows, actual.rows).enumerated() where !rowsEqual(e, a) {
                return String(localized: "Row \(i + 1) differs (check the values and the ORDER BY).")
            }
            return nil
        }
        var remaining = actual.rows
        for row in expected.rows {
            guard let i = remaining.firstIndex(where: { rowsEqual(row, $0) }) else {
                return String(localized: "Missing row: (\(row.map(\.description).joined(separator: ", "))).")
            }
            remaining.remove(at: i)
        }
        return nil
    }
}

/// Bundled sample databases (`Resources/Datasets/<name>.sql`).
struct DatasetStore: Sendable {
    let directory: URL

    var names: [String] {
        ((try? FileManager.default.contentsOfDirectory(at: directory, includingPropertiesForKeys: nil)) ?? [])
            .filter { $0.pathExtension == "sql" }.map { $0.deletingPathExtension().lastPathComponent }
            .filter { !$0.contains(".") }.sorted()
    }

    /// `shop.mysql.sql` overrides `shop.sql` for the `mysql` runtime, and so on.
    func sql(named name: String, runtime: String = "sqlite") -> String? {
        guard name.allSatisfy({ $0.isLetter || $0.isNumber || $0 == "-" || $0 == "_" }) else { return nil }
        func load(_ file: String) -> String? { try? String(contentsOf: directory.appendingPathComponent(file + ".sql"), encoding: .utf8) }
        if runtime != "sqlite", let variant = load(name + "." + runtime) { return variant }
        return load(name)
    }
}
