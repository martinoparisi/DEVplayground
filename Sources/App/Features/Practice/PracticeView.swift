import SwiftUI

struct PracticeView: View {
    @Environment(AppModel.self) private var model
    @State private var technology: String?
    @State private var kind: ExerciseKind?
    @State private var difficulty: Difficulty?
    @State private var status = Status.all
    @State private var tab = Tab.exercises

    enum Status: String, CaseIterable { case all = "All", todo = "To do", passed = "Passed" }
    enum Tab: String, CaseIterable { case exercises = "Exercises", checks = "Knowledge checks" }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            VStack(alignment: .leading, spacing: Spacing.m) {
                PageHeader(title: "Practice", subtitle: "Every exercise is graded by running real tests.")
                HStack(spacing: Spacing.m) {
                    Picker("View", selection: $tab) { ForEach(Tab.allCases, id: \.self) { Text(L($0.rawValue)) } }
                        .pickerStyle(.segmented).fixedSize()
                    Picker("Technology", selection: $technology) {
                        Text("All technologies").tag(String?.none)
                        ForEach(model.library.technologies.filter { !model.library.exercises(for: $0.id).isEmpty }) { Text($0.name).tag(Optional($0.id)) }
                    }
                    .fixedSize()
                    if tab == .exercises {
                        Picker("Type", selection: $kind) {
                            Text("All types").tag(ExerciseKind?.none)
                            ForEach(ExerciseKind.allCases.filter { $0 != .project && $0 != .choice && $0 != .predict }) { Text($0.title).tag(Optional($0)) }
                        }
                        .fixedSize()
                        Picker("Difficulty", selection: $difficulty) {
                            Text("Any level").tag(Difficulty?.none)
                            ForEach(Difficulty.allCases) { Text($0.title).tag(Optional($0)) }
                        }
                        .fixedSize()
                        Picker("Status", selection: $status) { ForEach(Status.allCases, id: \.self) { Text(L($0.rawValue)) } }
                            .fixedSize()
                    }
                }
            }
            .padding(Spacing.xl)
            switch tab {
            case .exercises: exerciseList
            case .checks: checksList
            }
        }
        .navigationTitle("Practice")
    }

    private var exercises: [Exercise] {
        model.library.exerciseList.filter { e in
            e.projectID == nil
                && (technology == nil || e.technologyID == technology)
                && (kind == nil || e.kind == kind)
                && (difficulty == nil || e.difficulty == difficulty)
                && (status == .all || (status == .passed) == model.progress.passedExercises.contains(e.id))
        }
    }

    @ViewBuilder
    private var exerciseList: some View {
        let list = exercises
        if list.isEmpty {
            ContentUnavailableView("No exercises match", systemImage: "line.3.horizontal.decrease.circle")
        } else {
            List(list) { e in
                Button { model.open(.exercise(e.id)) } label: {
                    HStack(spacing: Spacing.m) {
                        Image(systemName: model.progress.passedExercises.contains(e.id) ? "checkmark.seal.fill" : model.progress.attemptedExercises.contains(e.id) ? "circle.lefthalf.filled" : e.kind.symbol)
                            .foregroundStyle(model.progress.passedExercises.contains(e.id) ? Palette.success : .secondary)
                            .frame(width: 22)
                        VStack(alignment: .leading, spacing: 2) {
                            Text(e.title).font(.callout.weight(.medium))
                            Text("\(model.technologyName(e.technologyID)) · \(e.kind.title) · \(e.tests.count) tests")
                                .font(.caption).foregroundStyle(.secondary)
                        }
                        Spacer()
                        DifficultyBadge(difficulty: e.difficulty)
                        RuntimeAvailabilityDot(runtimeID: e.runtime)
                    }
                    .padding(.vertical, 3)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }
            .listStyle(.inset)
        }
    }

    @ViewBuilder
    private var checksList: some View {
        let lessons = model.library.lessons.values
            .filter { technology == nil || $0.technologyID == technology }
            .filter { !$0.questions.isEmpty }
            .sorted { ($0.courseID, $0.ref.id) < ($1.courseID, $1.ref.id) }
        if lessons.isEmpty {
            ContentUnavailableView("No knowledge checks", systemImage: "checklist")
        } else {
            List(lessons) { lesson in
                let qs = lesson.questions
                let correct = qs.filter { model.progress.latestAnswers[$0.id] == true }.count
                Button { model.open(.lesson(lesson.id)) } label: {
                    HStack {
                        VStack(alignment: .leading, spacing: 2) {
                            Text(lesson.title).font(.callout.weight(.medium))
                            Text(model.library.course(lesson.courseID)?.title ?? "").font(.caption).foregroundStyle(.secondary)
                        }
                        Spacer()
                        Text("\(correct)/\(qs.count) correct").font(.caption).foregroundStyle(.secondary).monospacedDigit()
                        ProgressBar(value: Double(correct) / Double(qs.count), height: 4).frame(width: 80)
                    }
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }
            .listStyle(.inset)
        }
    }
}

struct RuntimeAvailabilityDot: View {
    let runtimeID: String
    @Environment(AppModel.self) private var model

    var body: some View {
        let available = model.status(ofRuntime: runtimeID)?.isAvailable
        Circle()
            .fill(available == true ? Palette.success : available == false ? Palette.warning : Color.secondary.opacity(0.4))
            .frame(width: 7, height: 7)
            .help(available == false ? "\(model.registry.runtime(runtimeID)?.displayName ?? runtimeID) is not installed" : "Runtime available")
    }
}
