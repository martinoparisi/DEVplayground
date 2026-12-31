import SwiftUI

struct ExerciseView: View {
    let exerciseID: String
    @Environment(AppModel.self) private var model

    var body: some View {
        if let exercise = model.library.exercise(exerciseID) {
            ExerciseWorkspace(exercise: exercise, project: exercise.projectID.flatMap { model.library.project($0) }, model: model)
        } else if model.isLoadingContent {
            ProgressView()
        } else {
            ContentUnavailableView("Exercise not found", systemImage: "questionmark.square.dashed")
        }
    }
}

struct ExerciseWorkspace: View {
    @State private var session: ExerciseSession
    @Environment(AppModel.self) private var model
    @State private var bottomTab = BottomTab.results
    @State private var confirmSolution = false
    @State private var confirmReset = false

    enum BottomTab: String, CaseIterable { case results = "Test results", output = "Run output" }

    init(exercise: Exercise, project: GuidedProject?, model: AppModel) {
        _session = State(initialValue: ExerciseSession(exercise: exercise, project: project, model: model))
    }

    private var exercise: Exercise { session.exercise }

    var body: some View {
        HSplitView {
            instructions
                .frame(minWidth: 300, idealWidth: 380, maxWidth: 520)
            VSplitView {
                editor.frame(minHeight: 200)
                bottomPanel.frame(minHeight: 140, idealHeight: 240)
            }
            .frame(minWidth: 420)
        }
        .navigationTitle(exercise.title)
        .toolbar { toolbar }
        .focusedSceneValue(\.runCommands, RunCommands(
            run: { bottomTab = .output; session.run() },
            stop: { session.runner.stop(); session.cancelEvaluation() },
            clear: { session.runner.clear() },
            isRunning: session.runner.isRunning || session.isEvaluating
        ))
        .studySession("exercise", technologyID: exercise.technologyID)
        .onDisappear { session.save() }
        .confirmationDialog("Reveal the solution?", isPresented: $confirmSolution) {
            Button("Show solution") { session.revealSolution() }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("Trying a bit longer helps memory. Viewing the solution is recorded and the exercise will come back in your review queue.")
        }
        .confirmationDialog("Reset your code to the starter?", isPresented: $confirmReset) {
            Button("Reset", role: .destructive) { session.reset() }
        }
    }

    @ToolbarContentBuilder
    private var toolbar: some ToolbarContent {
        ToolbarItemGroup {
            Button { confirmReset = true } label: { Label("Reset", systemImage: "arrow.uturn.backward") }
                .help("Restore the starter code")
            if exercise.runtime != "web" {
                Button { bottomTab = .output; session.run() } label: { Label("Run", systemImage: "play") }
                    .help("Run your code (⌘R)")
                    .disabled(session.runner.isRunning)
            }
            Button {
                bottomTab = .results
                session.evaluate()
            } label: {
                Label(session.isEvaluating ? "Checking…" : "Check", systemImage: "checkmark.seal")
                    .labelStyle(.titleAndIcon)
            }
            .keyboardShortcut(.return, modifiers: [.command, .shift])
            .help("Run all automated tests (⇧⌘↩)")
            .disabled(session.isEvaluating)
            .accessibilityIdentifier("exercise.check")
        }
    }

    // MARK: Instructions

    private var instructions: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Spacing.l) {
                VStack(alignment: .leading, spacing: Spacing.s) {
                    HStack(spacing: Spacing.xs) {
                        Badge(text: exercise.kind.title, color: .accentColor, symbol: exercise.kind.symbol)
                        DifficultyBadge(difficulty: exercise.difficulty)
                        if model.progress.passedExercises.contains(exercise.id) {
                            Badge(text: "Passed", color: Palette.success, symbol: "checkmark")
                        }
                    }
                    Text(exercise.title).font(.title2.weight(.semibold))
                    if let project = session.project, let i = project.milestones.firstIndex(of: exercise.id) {
                        Text("\(project.title) · milestone \(i + 1) of \(project.milestones.count)").font(.callout).foregroundStyle(.secondary)
                    }
                }
                if !exercise.objective.isEmpty {
                    Label { MarkdownText(exercise.objective, font: .callout) } icon: { Image(systemName: "target").foregroundStyle(Color.accentColor) }
                }
                MarkdownDocument(source: exercise.description)

                let visible = exercise.tests.filter { !$0.hidden }
                if !exercise.tests.isEmpty {
                    VStack(alignment: .leading, spacing: Spacing.s) {
                        Text("Evaluation").font(.headline)
                        Text([String(localized: "\(exercise.tests.count) automated tests"),
                              exercise.tests.count > visible.count ? String(localized: "\(exercise.tests.count - visible.count) hidden") : nil,
                              exercise.checks.isEmpty ? nil : String(localized: "\(exercise.checks.count) code checks")].compactMap { $0 }.joined(separator: " · "))
                            .font(.callout).foregroundStyle(.secondary)
                        ForEach(Array(visible.prefix(3).enumerated()), id: \.offset) { _, test in
                            TestPreview(test: test, runtime: exercise.runtime)
                        }
                        ForEach(exercise.checks, id: \.pattern) { check in
                            Label(check.message, systemImage: check.kind == .require ? "checkmark.circle" : "nosign").font(.callout)
                        }
                    }
                }

                hints
                solution
                attempts
            }
            .padding(Spacing.l)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .background(Palette.canvas)
    }

    private var hints: some View {
        VStack(alignment: .leading, spacing: Spacing.s) {
            HStack {
                Text("Hints").font(.headline)
                Spacer()
                Text("\(session.hintsRevealed)/\(exercise.hints.count)").font(.caption).foregroundStyle(.secondary)
            }
            ForEach(Array(exercise.hints.prefix(session.hintsRevealed).enumerated()), id: \.offset) { index, hint in
                VStack(alignment: .leading, spacing: 2) {
                    Text(["Direction", "Guidance", "Approach"][min(index, 2)]).font(.caption.weight(.semibold)).foregroundStyle(Palette.warning)
                    MarkdownText(hint, font: .callout)
                }
                .padding(Spacing.s)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Palette.warning.opacity(0.08), in: RoundedRectangle(cornerRadius: Radius.s))
            }
            if session.hintsRevealed < exercise.hints.count {
                Button("Show hint \(session.hintsRevealed + 1)", systemImage: "lightbulb") { withAnimation(model.animation()) { session.revealHint() } }
            }
        }
    }

    @ViewBuilder
    private var solution: some View {
        VStack(alignment: .leading, spacing: Spacing.s) {
            Text("Solution").font(.headline)
            if session.solutionViewed {
                ForEach(exercise.solution, id: \.name) { file in
                    CodeBlockView(sample: CodeSample(language: RuntimeCatalog.editorLanguage(forFile: file.name), code: file.contents, runnable: false), title: file.name)
                }
                if !exercise.explanation.isEmpty { MarkdownDocument(source: exercise.explanation) }
                Button("Copy solution into the editor") { session.loadSolution() }
            } else {
                Text(session.hintsRevealed < exercise.hints.count ? "Available after the hints — or reveal it now if you are stuck." : "Ready when you are.")
                    .font(.callout).foregroundStyle(.secondary)
                Button("Reveal solution", systemImage: "eye") {
                    if session.hintsRevealed >= exercise.hints.count { session.revealSolution() } else { confirmSolution = true }
                }
            }
        }
    }

    @ViewBuilder
    private var attempts: some View {
        let history = (try? model.database.exerciseAttempts(exercise.id, limit: 5)) ?? []
        if !history.isEmpty {
            VStack(alignment: .leading, spacing: Spacing.xs) {
                Text("Your attempts").font(.headline)
                ForEach(history) { a in
                    HStack {
                        Image(systemName: a.passed ? "checkmark.circle.fill" : "xmark.circle").foregroundStyle(a.passed ? Palette.success : Palette.failure)
                        Text("\(a.testsPassed)/\(a.testsTotal) tests · \(Int(a.score))%")
                        Spacer()
                        Text(a.createdAt.formatted(.relative(presentation: .named))).foregroundStyle(.secondary)
                    }
                    .font(.caption)
                }
            }
        }
    }

    // MARK: Editor

    private var editor: some View {
        VStack(spacing: 0) {
            if session.files.count > 1 {
                HStack(spacing: 0) {
                    ForEach(session.files, id: \.name) { file in
                        Button { session.activeFile = file.name } label: {
                            Text(file.name).font(.callout)
                                .padding(.horizontal, Spacing.m).padding(.vertical, 6)
                                .background(session.activeFile == file.name ? Palette.textBackground : Color.clear)
                        }
                        .buttonStyle(.plain)
                    }
                    Spacer()
                }
                .background(Palette.surface)
                Divider()
            }
            CodeEditor(
                documentID: "\(exercise.id)/\(session.activeFile)",
                language: session.activeLanguage,
                text: session.activeContents,
                diagnostics: (session.runner.lastResult?.diagnostics ?? []).filter { $0.file == nil || $0.file == session.activeFile },
                onChange: { id, text in session.update(String(id.dropFirst(exercise.id.count + 1)), text) },
                onRun: { bottomTab = .output; session.run() },
                onSave: { session.save() }
            )
        }
    }

    // MARK: Bottom panel

    private var bottomPanel: some View {
        VStack(spacing: 0) {
            HStack {
                Picker("Panel", selection: $bottomTab) {
                    ForEach(BottomTab.allCases, id: \.self) { tab in
                        Text(L(tab == .output && exercise.runtime == "web" ? "Preview" : tab.rawValue))
                    }
                }
                .pickerStyle(.segmented)
                .labelsHidden()
                .fixedSize()
                Spacer()
                if bottomTab == .output, exercise.runtime != "web", exercise.runtime != "sqlite" {
                    TextField("stdin for Run (optional)", text: $session.customInput)
                        .textFieldStyle(.roundedBorder)
                        .font(.system(size: 12, design: .monospaced))
                        .frame(maxWidth: 260)
                }
            }
            .padding(Spacing.s)
            Divider()
            switch bottomTab {
            case .results: ResultsPanel(session: session)
            case .output:
                if exercise.runtime == "web" {
                    ExercisePreview(session: session)
                } else {
                    ConsoleView(runner: session.runner, limits: model.settings.limits, emptyMessage: String(localized: "Press Run (⌘R) to execute your code without grading it."))
                }
            }
        }
    }
}

private struct TestPreview: View {
    let test: TestCase
    let runtime: String

    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(test.name).font(.caption.weight(.semibold))
            if !test.stdin.isEmpty { code("input", test.stdin) }
            if !test.append.isEmpty { code("runs", test.append) }
            if let expected = test.expected { code("expects", expected) }
            if RuntimeCatalog.sqlRuntimeIDs.contains(runtime), test.query != nil { Text("Compares the database state after your SQL").font(.caption).foregroundStyle(.secondary) }
        }
        .padding(Spacing.s)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Palette.codeBackground, in: RoundedRectangle(cornerRadius: Radius.s))
    }

    private func code(_ label: String, _ text: String) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: Spacing.s) {
            Text(L(label)).font(.caption).foregroundStyle(.secondary).frame(width: 52, alignment: .trailing)
            Text(text).font(.system(size: 11, design: .monospaced)).textSelection(.enabled)
        }
    }
}

private struct ResultsPanel: View {
    let session: ExerciseSession

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Spacing.s) {
                if session.isEvaluating {
                    HStack { ProgressView().controlSize(.small); Text("Running tests…").foregroundStyle(.secondary) }
                } else if let report = session.report {
                    summary(report)
                    if let unavailable = report.unavailable {
                        Label(unavailable, systemImage: "exclamationmark.triangle").foregroundStyle(Palette.warning)
                    }
                    if let compile = report.compileError {
                        Text("Compilation failed").font(.headline).foregroundStyle(Palette.failure)
                        Text(compile).font(.system(size: 12, design: .monospaced)).textSelection(.enabled)
                    }
                    if let explanation = report.explanation {
                        Label(explanation, systemImage: "lightbulb").font(.callout)
                    }
                    ForEach(report.failedChecks, id: \.self) { message in
                        Label(message, systemImage: "xmark.circle.fill").foregroundStyle(Palette.failure).font(.callout)
                    }
                    ForEach(report.tests) { TestOutcomeRow(outcome: $0) }
                } else {
                    Text("Press Check (⇧⌘↩) to run the automated tests.").foregroundStyle(.secondary)
                }
            }
            .padding(Spacing.m)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .background(Palette.codeBackground)
    }

    private func summary(_ report: EvaluationReport) -> some View {
        HStack(spacing: Spacing.m) {
            Image(systemName: report.passed ? "checkmark.seal.fill" : "xmark.seal.fill")
                .font(.title2)
                .foregroundStyle(report.passed ? Palette.success : Palette.failure)
            VStack(alignment: .leading, spacing: 2) {
                Text(report.passed ? "All tests passed" : "\(report.passedCount) of \(report.total) tests passed").font(.headline)
                Text(String(localized: "Score \(Int(report.score))% · \(report.duration.durationString)")).font(.caption).foregroundStyle(.secondary)
            }
            Spacer()
            if report.passed, !session.solutionViewed {
                Text(session.hintsRevealed == 0 ? "Solved independently" : session.hintsRevealed == 1 ? "Solved with 1 hint" : "Solved with \(session.hintsRevealed) hints")
                    .font(.callout).foregroundStyle(.secondary)
            }
        }
        .padding(.bottom, Spacing.xs)
    }
}

private struct TestOutcomeRow: View {
    let outcome: TestOutcome
    @State private var expanded = false

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.xs) {
            Button { expanded.toggle() } label: {
                HStack {
                    Image(systemName: outcome.passed ? "checkmark.circle.fill" : "xmark.circle.fill")
                        .foregroundStyle(outcome.passed ? Palette.success : Palette.failure)
                    Text(outcome.hidden ? String(localized: "Hidden test") : outcome.name).font(.callout.weight(.medium))
                    Spacer()
                    if !outcome.hidden { Image(systemName: "chevron.right").rotationEffect(.degrees(expanded ? 90 : 0)).foregroundStyle(.tertiary) }
                }
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            if let message = outcome.message, !outcome.passed {
                // Hidden tests must not reveal their input or expected output, only that a case is missed.
                Text(outcome.hidden ? String(localized: "This hidden test checks another case, often an edge case. Re-read the description and test your code with unusual input.") : message)
                    .font(.callout).foregroundStyle(.secondary).textSelection(.enabled).lineLimit(expanded ? nil : 3)
            }
            if expanded && !outcome.hidden {
                HStack(alignment: .top, spacing: Spacing.m) {
                    if let expected = outcome.expected { pane("Expected", expected) }
                    pane("Actual", outcome.actual.isEmpty ? "(no output)" : outcome.actual)
                }
                if !outcome.input.isEmpty { pane("Input", outcome.input) }
            }
        }
        .padding(Spacing.s)
        .background(Palette.surface, in: RoundedRectangle(cornerRadius: Radius.s))
    }

    private func pane(_ title: String, _ text: String) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(title).font(.caption.weight(.semibold)).foregroundStyle(.secondary)
            Text(text).font(.system(size: 12, design: .monospaced)).textSelection(.enabled)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(Spacing.s)
                .background(Palette.codeBackground, in: RoundedRectangle(cornerRadius: Radius.s))
        }
    }
}

/// Live preview of a web exercise: reloads a moment after the learner stops typing; console output below.
private struct ExercisePreview: View {
    let session: ExerciseSession
    @State private var entry: URL?
    @State private var console: [WebConsoleMessage] = []

    var body: some View {
        VSplitView {
            Group {
                if let entry {
                    WebPreview(source: .file(entry, root: session.previewDirectory, revision: session.previewRevision), console: $console)
                } else {
                    Color.clear
                }
            }
            .frame(minHeight: 120, maxHeight: .infinity)
            if !console.isEmpty {
                WebConsoleList(messages: console).frame(minHeight: 50, idealHeight: 80)
            }
        }
        .onAppear { entry = session.writePreview() }
    }
}
