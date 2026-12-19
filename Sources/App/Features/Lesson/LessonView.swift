import SwiftUI

struct LessonView: View {
    let lessonID: String
    @Environment(AppModel.self) private var model
    @State private var showInspector = true
    @State private var answered: Set<String> = []

    var body: some View {
        if let lesson = model.library.lesson(lessonID) {
            content(lesson)
        } else if model.isLoadingContent {
            ProgressView()
        } else {
            ContentUnavailableView("Lesson not found", systemImage: "book.closed")
        }
    }

    private func content(_ lesson: Lesson) -> some View {
        let course = model.library.course(lesson.courseID)
        let module = model.library.module(containing: lesson.id)
        let questions = lesson.questions
        let allAnswered = questions.allSatisfy { answered.contains($0.id) || model.progress.latestAnswers[$0.id] != nil }
        let completed = model.progress.isCompleted(lesson.id)

        return ScrollView {
            VStack(alignment: .leading, spacing: Spacing.l) {
                // Header
                VStack(alignment: .leading, spacing: Spacing.s) {
                    Text([course?.title, module?.title].compactMap { $0 }.joined(separator: "  ›  "))
                        .font(.callout).foregroundStyle(.secondary)
                    Text(lesson.title).font(.largeTitle.weight(.semibold))
                    HStack(spacing: Spacing.s) {
                        Badge(text: "\(lesson.ref.minutes) min", symbol: "clock")
                        if !questions.isEmpty { Badge(text: String(localized: "\(questions.count) knowledge checks"), symbol: "checklist") }
                        if completed { Badge(text: "Completed", color: Palette.success, symbol: "checkmark") }
                    }
                }
                if !lesson.ref.objectives.isEmpty {
                    VStack(alignment: .leading, spacing: Spacing.xs) {
                        Text("Learning objectives").font(.callout.weight(.semibold))
                        ForEach(lesson.ref.objectives, id: \.self) { objective in
                            Label { MarkdownText(objective, font: .callout) } icon: {
                                Image(systemName: "target").foregroundStyle(Color.accentColor)
                            }
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .surface(padding: Spacing.m)
                }

                ForEach(Array(lesson.blocks.enumerated()), id: \.offset) { _, block in
                    LessonBlockView(block: block, lesson: lesson) { answered.insert($0) }
                }

                Divider().padding(.vertical, Spacing.s)
                footer(lesson, allAnswered: allAnswered, completed: completed, remaining: questions.filter { !answered.contains($0.id) && model.progress.latestAnswers[$0.id] == nil }.count)
            }
            .padding(.horizontal, Spacing.xxl)
            .padding(.vertical, Spacing.xl)
            .readableWidth(800)
        }
        .navigationTitle(lesson.title)
        .toolbar {
            ToolbarItemGroup {
                if let prev = model.library.previousLesson(before: lesson.id) {
                    Button { replace(with: prev.id) } label: { Label("Previous lesson", systemImage: "chevron.left") }
                        .keyboardShortcut(.leftArrow, modifiers: [.command, .option])
                        .help("Previous: \(prev.title) (⌥⌘←)")
                }
                if let next = model.library.nextLesson(after: lesson.id) {
                    Button { replace(with: next.id) } label: { Label("Next lesson", systemImage: "chevron.right") }
                        .keyboardShortcut(.rightArrow, modifiers: [.command, .option])
                        .help("Next: \(next.title) (⌥⌘→)")
                }
                Button { showInspector.toggle() } label: { Label("Lesson info", systemImage: "sidebar.right") }
                    .keyboardShortcut("i", modifiers: [.command, .option])
            }
        }
        .inspector(isPresented: $showInspector) {
            LessonInspector(lesson: lesson, answered: answered)
                .inspectorColumnWidth(min: 220, ideal: 260, max: 340)
        }
        .onAppear { model.lessonOpened(lesson) }
        .studySession("lesson", technologyID: lesson.technologyID)
    }

    private func footer(_ lesson: Lesson, allAnswered: Bool, completed: Bool, remaining: Int) -> some View {
        HStack(alignment: .center, spacing: Spacing.m) {
            if completed {
                Label("Lesson completed", systemImage: "checkmark.seal.fill").foregroundStyle(Palette.success)
            } else {
                Button {
                    withAnimation(model.animation()) { model.completeLesson(lesson) }
                } label: {
                    Label("Complete lesson", systemImage: "checkmark")
                }
                .buttonStyle(.borderedProminent)
                .disabled(!allAnswered)
                if !allAnswered {
                    Text(remaining == 1 ? "Answer the last knowledge check to complete the lesson." : "Answer the \(remaining) remaining knowledge checks to complete the lesson.")
                        .font(.callout).foregroundStyle(.secondary)
                }
            }
            Spacer()
            if let next = model.library.nextLesson(after: lesson.id) {
                Button {
                    replace(with: next.id)
                } label: {
                    VStack(alignment: .trailing, spacing: 2) {
                        Text("Next lesson").font(.caption).foregroundStyle(.secondary)
                        Text(next.title).font(.callout.weight(.medium))
                    }
                }
                .buttonStyle(.bordered)
                .controlSize(.large)
            } else if let course = model.library.course(lesson.courseID) {
                Button("Back to \(course.title)") { model.open(.course(course.id)) }
            }
        }
    }

    private func replace(with lessonID: String) {
        if case .lesson? = model.path.last { model.path.removeLast() }
        model.path.append(.lesson(lessonID))
    }
}

struct LessonBlockView: View {
    let block: LessonBlock
    let lesson: Lesson
    let onAnswer: (String) -> Void

    var body: some View {
        switch block {
        case .code(let sample) where sample.runnable:
            RunnableCodeView(sample: sample, technologyID: lesson.technologyID)
        case .quiz(let question):
            QuizView(question: question, onAnswer: onAnswer)
        case .exercise(let id):
            ExerciseEmbedCard(exerciseID: id)
        case .callout(let kind, let title, let body):
            CalloutView(kind: kind, title: title) {
                ForEach(Array(body.enumerated()), id: \.offset) { _, b in
                    LessonBlockView(block: b, lesson: lesson, onAnswer: onAnswer)
                }
            }
        default:
            StaticBlockView(block: block)
        }
    }
}

private struct LessonInspector: View {
    let lesson: Lesson
    let answered: Set<String>
    @Environment(AppModel.self) private var model

    var body: some View {
        let course = model.library.course(lesson.courseID)
        List {
            Section("Lesson") {
                InfoRow(label: "Course", value: course?.title ?? "")
                InfoRow(label: "Estimated time", value: "\(lesson.ref.minutes) min")
                InfoRow(label: "Status", value: model.progress.isCompleted(lesson.id) ? String(localized: "Completed") : model.progress.lessons[lesson.id] == .started ? String(localized: "In progress") : String(localized: "Not started"))
            }
            let questions = lesson.questions
            if !questions.isEmpty {
                Section("Knowledge checks") {
                    ForEach(Array(questions.enumerated()), id: \.element.id) { index, q in
                        HStack {
                            Text("Check \(index + 1)").font(.callout)
                            Spacer()
                            switch model.progress.latestAnswers[q.id] {
                            case true?: Image(systemName: "checkmark.circle.fill").foregroundStyle(Palette.success)
                            case false?: Image(systemName: "xmark.circle.fill").foregroundStyle(Palette.failure)
                            case nil: Image(systemName: "circle").foregroundStyle(.secondary)
                            }
                        }
                    }
                }
            }
            if !lesson.ref.skills.isEmpty, let course {
                Section("Skills practised") {
                    ForEach(lesson.ref.skills, id: \.self) { sid in
                        Text(course.skills.first { $0.id == sid }?.name ?? sid).font(.callout)
                    }
                }
            }
            let exercises = model.library.exerciseList.filter { $0.lessonID == lesson.id || lesson.exerciseIDs.contains($0.id) }
            if !exercises.isEmpty {
                Section("Exercises") {
                    ForEach(exercises) { e in
                        Button { model.open(.exercise(e.id)) } label: {
                            HStack {
                                Image(systemName: model.progress.passedExercises.contains(e.id) ? "checkmark.seal.fill" : e.kind.symbol)
                                    .foregroundStyle(model.progress.passedExercises.contains(e.id) ? Palette.success : .secondary)
                                Text(e.title).font(.callout)
                            }
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
            if let next = model.library.nextLesson(after: lesson.id) {
                Section("Recommended next") {
                    Text(next.title).font(.callout)
                }
            }
        }
        .listStyle(.sidebar)
    }
}

struct ExerciseEmbedCard: View {
    let exerciseID: String
    @Environment(AppModel.self) private var model

    var body: some View {
        if let exercise = model.library.exercise(exerciseID) {
            let passed = model.progress.passedExercises.contains(exercise.id)
            HStack(spacing: Spacing.m) {
                Image(systemName: exercise.kind.symbol)
                    .font(.title2)
                    .foregroundStyle(Color.accentColor)
                    .frame(width: 40, height: 40)
                    .background(Color.accentColor.opacity(0.1), in: RoundedRectangle(cornerRadius: Radius.m))
                VStack(alignment: .leading, spacing: 2) {
                    Text("Exercise · \(exercise.kind.title)").font(.caption).foregroundStyle(.secondary)
                    Text(exercise.title).font(.headline)
                    Text(String(localized: "\(exercise.tests.count) automated tests") + " · " + String(localized: "\(exercise.hints.count) hints"))
                        .font(.caption).foregroundStyle(.secondary)
                }
                Spacer()
                if passed { Label("Passed", systemImage: "checkmark.seal.fill").foregroundStyle(Palette.success).font(.callout) }
                Button(passed ? "Open" : "Start exercise") { model.open(.exercise(exercise.id)) }
                    .buttonStyle(.borderedProminent)
            }
            .surface(padding: Spacing.m)
        } else {
            Label("Missing exercise \(exerciseID)", systemImage: "exclamationmark.triangle").foregroundStyle(Palette.warning)
        }
    }
}
