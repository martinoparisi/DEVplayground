import SwiftUI

/// State of one exercise attempt: the learner's files, hints, evaluation and runs. Autosaves to the database.
@MainActor
@Observable
final class ExerciseSession {
    let exercise: Exercise
    let project: GuidedProject?
    private weak var model: AppModel?
    private(set) var files: [SourceFile] = []
    var activeFile: String = ""
    private(set) var hintsRevealed = 0
    private(set) var solutionViewed = false
    private(set) var report: EvaluationReport?
    private(set) var isEvaluating = false
    /// Bumped whenever the web preview files are rewritten (web exercises only).
    private(set) var previewRevision = 0
    let runner = CodeRunner()
    var customInput = ""
    @ObservationIgnored private var saveTask: Task<Void, Never>?
    @ObservationIgnored private var evaluationTask: Task<Void, Never>?

    init(exercise: Exercise, project: GuidedProject? = nil, model: AppModel) {
        self.exercise = exercise
        self.project = project
        self.model = model
        model.activeExerciseSession = self
        let saved = model.database.exerciseState(exercise.id)
        if let project, let state = model.database.projectState(project.id), !state.files.isEmpty {
            files = Self.merge(state.files, with: exercise.starter)
        } else if let saved, !saved.files.isEmpty {
            files = saved.files
        } else {
            files = exercise.starter.isEmpty ? [SourceFile(name: exercise.entryFile, language: RuntimeCatalog.editorLanguage(forFile: exercise.entryFile), contents: "")] : exercise.starter
        }
        hintsRevealed = saved?.hintsRevealed ?? 0
        solutionViewed = saved?.solutionViewed ?? false
        activeFile = Self.initialFile(files) ?? exercise.entryFile
        customInput = exercise.tests.first { !$0.hidden }?.stdin ?? ""
    }

    /// React exercises: the component file is where the work happens, not the HTML shell that loads it.
    private static func initialFile(_ files: [SourceFile]) -> String? {
        (files.first { $0.name.hasSuffix(".jsx") || $0.name.hasSuffix(".tsx") } ?? files.first)?.name
    }

    /// Project milestones keep the learner's files and add any new starter files.
    private static func merge(_ existing: [SourceFile], with starter: [SourceFile]) -> [SourceFile] {
        existing + starter.filter { s in !existing.contains { $0.name == s.name } }
    }

    var activeContents: String { files.first { $0.name == activeFile }?.contents ?? "" }
    var activeLanguage: String {
        files.first { $0.name == activeFile }.map { RuntimeCatalog.editorLanguage(forFile: $0.name) } ?? "plaintext"
    }

    func update(_ name: String, _ text: String) {
        guard let i = files.firstIndex(where: { $0.name == name }), files[i].contents != text else { return }
        files[i].contents = text
        scheduleSave()
    }

    func revealHint() {
        guard hintsRevealed < exercise.hints.count else { return }
        hintsRevealed += 1
        save()
    }

    func revealSolution() {
        solutionViewed = true
        save()
    }

    func reset() {
        files = exercise.starter
        activeFile = Self.initialFile(files) ?? exercise.entryFile
        report = nil
        runner.clear()
        save()
        if exercise.runtime == "web" { writePreview() }
    }

    func loadSolution() {
        solutionViewed = true
        files = exercise.solution
        activeFile = Self.initialFile(files) ?? exercise.entryFile
        save()
        if exercise.runtime == "web" { writePreview() }
    }

    private func scheduleSave() {
        saveTask?.cancel()
        saveTask = Task { [weak self] in
            try? await Task.sleep(for: .milliseconds(600))
            guard !Task.isCancelled, let self else { return }
            self.save()
            if self.exercise.runtime == "web" { _ = self.writePreview() }
        }
    }

    /// Web exercises: the learner's files written to a scratch folder that the live preview loads.
    var previewDirectory: URL {
        FileManager.default.temporaryDirectory.appendingPathComponent("DevPlayground-Preview/\(exercise.id)", isDirectory: true)
    }

    @discardableResult
    func writePreview() -> URL {
        let fm = FileManager.default
        try? fm.createDirectory(at: previewDirectory, withIntermediateDirectories: true)
        for file in files where !file.name.contains("..") && !file.name.hasPrefix("/") {
            let url = previewDirectory.appendingPathComponent(file.name)
            try? fm.createDirectory(at: url.deletingLastPathComponent(), withIntermediateDirectories: true)
            try? file.contents.write(to: url, atomically: true, encoding: .utf8)
        }
        previewRevision += 1
        return previewDirectory.appendingPathComponent(exercise.entryFile)
    }

    func save() {
        guard let model else { return }
        do {
            try model.database.saveExerciseState(exercise.id, ExerciseWorkState(files: files, hintsRevealed: hintsRevealed, solutionViewed: solutionViewed))
            if let project {
                var state = model.database.projectState(project.id)
                    ?? ProjectState(projectID: project.id, files: files, currentMilestone: 0, startedAt: Date(), completedAt: nil)
                state.files = files
                try model.database.saveProjectState(state)
            }
        } catch { model.report(error) }
    }

    func run() {
        guard let model, exercise.runtime != "web" else { return }
        if RuntimeCatalog.sqlRuntimeIDs.contains(exercise.runtime) {
            let seed = exercise.dataset.flatMap { model.datasets.sql(named: $0, runtime: exercise.runtime) } ?? ""
            runner.run(runtimeID: exercise.runtime, files: [SourceFile(name: SQLiteRuntime.setupFile, language: "sql", contents: seed),
                                                    SourceFile(name: "query.sql", language: "sql", contents: files.first?.contents ?? "")],
                       entry: "query.sql", model: model)
            return
        }
        runner.run(runtimeID: exercise.runtime, files: files, entry: exercise.entryFile, stdin: customInput, interactive: customInput.isEmpty, model: model)
    }

    func evaluate() {
        guard let model, !isEvaluating else { return }
        save()
        isEvaluating = true
        let exercise = exercise, files = files, project = project
        let hints = hintsRevealed, viewed = solutionViewed
        evaluationTask = Task { [weak self] in
            let report: EvaluationReport
            if exercise.runtime == "web" {
                report = await WebExerciseEvaluator.evaluate(exercise, files: files)
            } else {
                let datasets = model.datasets
                let evaluator = ExerciseEvaluator(registry: model.registry) { datasets.sql(named: $0, runtime: $1) }
                report = await evaluator.evaluate(exercise, files: files, limits: model.settings.limits, mode: model.executionMode)
            }
            guard !Task.isCancelled else { return }
            // Recorded even if the learner already left the exercise: the attempt happened.
            if report.unavailable == nil {
                model.recordEvaluation(report, exercise: exercise, files: files, hintsUsed: hints, solutionViewed: viewed)
                if report.passed, let project { Self.advanceProject(project, exercise: exercise, files: files, model: model) }
            }
            guard let self else { return }
            self.report = report
            self.isEvaluating = false
        }
    }

    func cancelEvaluation() {
        evaluationTask?.cancel()
        isEvaluating = false
    }

    private static func advanceProject(_ project: GuidedProject, exercise: Exercise, files: [SourceFile], model: AppModel) {
        guard let index = project.milestones.firstIndex(of: exercise.id) else { return }
        var state = model.database.projectState(project.id)
            ?? ProjectState(projectID: project.id, files: files, currentMilestone: 0, startedAt: Date(), completedAt: nil)
        state.files = files
        state.currentMilestone = max(state.currentMilestone, index + 1)
        if state.currentMilestone >= project.milestones.count && state.completedAt == nil {
            state.completedAt = Date()
            try? model.database.log(.projectCompleted, refID: project.id, technologyID: project.technology, title: project.title)
        }
        do { try model.database.saveProjectState(state) } catch { model.report(error) }
        model.refreshProgress()
    }
}
