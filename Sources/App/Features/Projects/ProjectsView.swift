import SwiftUI

struct ProjectsView: View {
    @Environment(AppModel.self) private var model

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Spacing.xl) {
                PageHeader(title: "Projects", subtitle: "Guided builds: each milestone is checked by automated tests and your code carries over.")
                if model.library.projects.isEmpty {
                    ContentUnavailableView("No guided projects", systemImage: "hammer")
                }
                let groups = Dictionary(grouping: model.library.projects, by: \.technology)
                ForEach(groups.keys.sorted(), id: \.self) { techID in
                    VStack(alignment: .leading, spacing: Spacing.m) {
                        if let tech = model.library.technology(techID) {
                            HStack(spacing: Spacing.s) { TechIcon(technology: tech, size: 22); Text(tech.name).font(.headline) }
                        }
                        ForEach(groups[techID] ?? []) { ProjectRow(project: $0) }
                    }
                }
                VStack(alignment: .leading, spacing: Spacing.s) {
                    SectionHeader("Free-form projects")
                    Text("For your own ideas use the Playground: multi-file workspaces for any installed language, web projects with live preview, and SQL databases.")
                        .font(.callout).foregroundStyle(.secondary)
                    Button("Open Playground") { model.selection = .playground }
                }
            }
            .padding(Spacing.xl)
        }
        .navigationTitle("Projects")
    }
}

struct ProjectRow: View {
    let project: GuidedProject
    @Environment(AppModel.self) private var model

    var body: some View {
        let state = model.database.projectState(project.id)
        let done = min(state?.currentMilestone ?? 0, project.milestones.count)
        Button { model.open(.project(project.id)) } label: {
            HStack(spacing: Spacing.m) {
                Image(systemName: state?.completedAt != nil ? "checkmark.seal.fill" : "hammer")
                    .font(.title3)
                    .foregroundStyle(state?.completedAt != nil ? Palette.success : Color.accentColor)
                    .frame(width: 36)
                VStack(alignment: .leading, spacing: Spacing.xs) {
                    HStack { Text(project.title).font(.headline); DifficultyBadge(difficulty: project.level) }
                    Text(project.summary).font(.callout).foregroundStyle(.secondary).lineLimit(2)
                }
                Spacer()
                VStack(alignment: .trailing, spacing: 4) {
                    Text("\(done)/\(project.milestones.count) milestones").font(.caption).foregroundStyle(.secondary).monospacedDigit()
                    ProgressBar(value: Double(done) / Double(max(1, project.milestones.count)), height: 4).frame(width: 110)
                }
            }
            .surface(padding: Spacing.m)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}

struct ProjectDetailView: View {
    let projectID: String
    @Environment(AppModel.self) private var model
    @State private var confirmRestart = false

    var body: some View {
        if let project = model.library.project(projectID) {
            content(project)
        } else {
            ContentUnavailableView("Project not found", systemImage: "hammer")
        }
    }

    private func content(_ project: GuidedProject) -> some View {
        let state = model.database.projectState(project.id)
        let current = min(state?.currentMilestone ?? 0, project.milestones.count)
        return ScrollView {
            VStack(alignment: .leading, spacing: Spacing.xl) {
                VStack(alignment: .leading, spacing: Spacing.s) {
                    Text(model.technologyName(project.technology)).foregroundStyle(.secondary)
                    Text(project.title).font(.title2.weight(.semibold))
                    Text(project.summary).font(.title3).foregroundStyle(.secondary).fixedSize(horizontal: false, vertical: true)
                    HStack { DifficultyBadge(difficulty: project.level); Badge(text: String(localized: "\(project.milestones.count) milestones"), symbol: "flag") }
                }
                HStack(alignment: .top, spacing: Spacing.xl) {
                    list("Objectives", project.objectives, "target")
                    list("Requirements", project.requirements, "checklist")
                }
                VStack(alignment: .leading, spacing: Spacing.s) {
                    SectionHeader("Milestones")
                    ForEach(Array(project.milestones.enumerated()), id: \.offset) { index, id in
                        MilestoneRow(exerciseID: id, index: index, current: current)
                    }
                }
                if state?.completedAt != nil && !project.review.isEmpty {
                    VStack(alignment: .leading, spacing: Spacing.s) {
                        SectionHeader("Final review")
                        Text("Project complete. Before moving on, check your code against this list:").font(.callout).foregroundStyle(.secondary)
                        list("", project.review, "checkmark.circle")
                    }
                }
                if state != nil {
                    Button("Restart project…", role: .destructive) { confirmRestart = true }
                }
            }
            .padding(Spacing.xl)
            .readableWidth(860)
        }
        .navigationTitle(project.title)
        .confirmationDialog("Restart “\(project.title)”? Your project code will be discarded; past attempts stay in your history.", isPresented: $confirmRestart) {
            Button("Restart", role: .destructive) {
                try? model.database.deleteProjectState(project.id)
                for id in project.milestones { try? model.database.deleteExerciseState(id) }
                model.refreshProgress()
            }
        }
    }

    @ViewBuilder
    private func list(_ title: String, _ items: [String], _ symbol: String) -> some View {
        if !items.isEmpty {
            VStack(alignment: .leading, spacing: Spacing.s) {
                if !title.isEmpty { SectionHeader(title) }
                ForEach(items, id: \.self) { item in
                    Label { MarkdownText(item, font: .callout) } icon: { Image(systemName: symbol).foregroundStyle(Color.accentColor) }
                }
            }
            .frame(maxWidth: .infinity, alignment: .topLeading)
        }
    }
}

private struct MilestoneRow: View {
    let exerciseID: String
    let index: Int
    let current: Int
    @Environment(AppModel.self) private var model

    var body: some View {
        if let exercise = model.library.exercise(exerciseID) {
            let unlocked = index <= current
            let passed = model.progress.passedExercises.contains(exerciseID)
            HStack(spacing: Spacing.m) {
                badge(unlocked: unlocked, passed: passed)
                VStack(alignment: .leading, spacing: 2) {
                    Text(exercise.title).font(.callout.weight(.medium))
                    Text("\(exercise.tests.count) tests").font(.caption).foregroundStyle(.secondary)
                }
                Spacer()
                if unlocked {
                    if index == current && !passed {
                        Button("Work on it") { model.open(.exercise(exerciseID)) }.buttonStyle(.borderedProminent)
                    } else {
                        Button("Open") { model.open(.exercise(exerciseID)) }.buttonStyle(.bordered)
                    }
                } else {
                    Label("Locked", systemImage: "lock").font(.caption).foregroundStyle(.secondary)
                }
            }
            .surface(padding: Spacing.m)
        }
    }

    private func badge(unlocked: Bool, passed: Bool) -> some View {
        let fill: Color = passed ? Palette.success : unlocked ? Color.accentColor : Color.secondary.opacity(0.2)
        return ZStack {
            Circle().fill(fill).frame(width: 26, height: 26)
            if passed {
                Image(systemName: "checkmark").font(.caption.weight(.bold)).foregroundStyle(.white)
            } else {
                Text("\(index + 1)").font(.caption.weight(.bold)).foregroundStyle(unlocked ? Color.white : Color.secondary)
            }
        }
    }
}
