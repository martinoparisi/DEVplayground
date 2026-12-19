import SwiftUI

struct HomeView: View {
    @Environment(AppModel.self) private var model

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Spacing.xl) {
                PageHeader(title: "Home", subtitle: Date().formatted(date: .complete, time: .omitted)) {
                    customizeMenu
                }
                if model.selectedTechnologies.isEmpty {
                    ContentUnavailableView {
                        Label("No technologies selected", systemImage: "square.grid.2x2")
                    } description: {
                        Text("Pick what you want to learn and your dashboard will fill with real progress.")
                    } actions: {
                        Button("Explore Technologies") { model.selection = .explore }.buttonStyle(.borderedProminent)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, Spacing.xxl)
                }
                let sections = model.settings.dashboardSections
                if sections.contains(.continueLearning) { ContinueLearningCard() }
                LazyVGrid(columns: [GridItem(.adaptive(minimum: 300), spacing: Spacing.l, alignment: .top)], alignment: .leading, spacing: Spacing.l) {
                    ForEach(sections.filter { $0 != .continueLearning }) { section in
                        card(for: section)
                    }
                }
            }
            .padding(Spacing.xl)
        }
        .navigationTitle("Home")
    }

    private var customizeMenu: some View {
        Menu {
            ForEach(DashboardSection.allCases) { section in
                Toggle(section.title, isOn: Binding(
                    get: { model.settings.dashboardSections.contains(section) },
                    set: { on in
                        if on {
                            let order = DashboardSection.allCases
                            model.settings.dashboardSections = order.filter { $0 == section || model.settings.dashboardSections.contains($0) }
                        } else {
                            model.settings.dashboardSections.removeAll { $0 == section }
                        }
                    }
                ))
            }
        } label: {
            Label("Customize", systemImage: "slider.horizontal.3")
        }
        .fixedSize()
    }

    @ViewBuilder
    private func card(for section: DashboardSection) -> some View {
        switch section {
        case .dailyGoal: DailyGoalCard()
        case .review: ReviewSummaryCard()
        case .recommended: RecommendedCard()
        case .activeCourses: ActiveCoursesCard()
        case .weakSkills: WeakSkillsCard()
        case .projects: ProjectsInProgressCard()
        case .recentActivity: RecentActivityCard()
        case .statistics: StatisticsSummaryCard()
        case .continueLearning: EmptyView()
        }
    }
}

private struct DashboardCard<Content: View>: View {
    let title: String
    var symbol: String
    @ViewBuilder var content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.m) {
            Label(L(title), systemImage: symbol).font(.headline)
            content
        }
        .frame(maxWidth: .infinity, minHeight: 120, alignment: .topLeading)
        .surface()
    }
}

private struct ContinueLearningCard: View {
    @Environment(AppModel.self) private var model

    var body: some View {
        if let lesson = model.recommendedLesson, let course = model.library.course(lesson.courseID) {
            let p = Recommender.courseProgress(course, progress: model.progress)
            HStack(alignment: .center, spacing: Spacing.l) {
                if let tech = model.library.technology(course.technology) { TechIcon(technology: tech, size: 44) }
                VStack(alignment: .leading, spacing: Spacing.xs) {
                    Text(model.progress.lessons[lesson.id] == .started ? "Continue where you left off" : "Up next")
                        .font(.callout).foregroundStyle(.secondary)
                    Text(lesson.title).font(.title3.weight(.semibold))
                    Text("\(course.title) · \(model.library.module(containing: lesson.id)?.title ?? "")")
                        .font(.callout).foregroundStyle(.secondary)
                    HStack(spacing: Spacing.s) {
                        ProgressBar(value: p.ratio ?? 0).frame(maxWidth: 220)
                        Text("\(p.done)/\(p.total) lessons").font(.caption).foregroundStyle(.secondary).monospacedDigit()
                    }
                }
                Spacer()
                Button {
                    model.open(.lesson(lesson.id))
                } label: {
                    Label("Continue", systemImage: "play.fill").padding(.horizontal, Spacing.s)
                }
                .buttonStyle(.borderedProminent)
                .controlSize(.large)
            }
            .surface(padding: Spacing.l)
        } else if !model.selectedTechnologies.isEmpty {
            HStack {
                VStack(alignment: .leading, spacing: Spacing.xs) {
                    Text("No lessons left in your selected technologies").font(.headline)
                    Text("Either everything is complete or your technologies only have an outline so far.").foregroundStyle(.secondary)
                }
                Spacer()
                Button("Browse courses") { model.selection = .courses }
            }
            .surface()
        }
    }
}

private struct DailyGoalCard: View {
    @Environment(AppModel.self) private var model

    var body: some View {
        let minutes = model.minutesToday
        let goal = max(1, model.profile.dailyMinutes)
        DashboardCard(title: "Daily goal", symbol: "target") {
            HStack(spacing: Spacing.l) {
                ZStack {
                    Circle().stroke(Color.secondary.opacity(0.15), lineWidth: 8)
                    Circle().trim(from: 0, to: min(1, Double(minutes) / Double(goal)))
                        .stroke(Color.accentColor, style: StrokeStyle(lineWidth: 8, lineCap: .round))
                        .rotationEffect(.degrees(-90))
                    Text("\(min(100, minutes * 100 / goal))%").font(.callout.weight(.semibold)).monospacedDigit()
                }
                .frame(width: 64, height: 64)
                .accessibilityElement()
                .accessibilityLabel("\(minutes) of \(goal) minutes studied today")
                VStack(alignment: .leading, spacing: Spacing.xs) {
                    Text("\(minutes) of \(goal) min today").font(.callout.weight(.medium))
                    let streak = model.currentStreak
                    Label(streak == 0 ? "No active streak" : "\(streak)-day streak", systemImage: "flame")
                        .foregroundStyle(streak > 0 ? Palette.warning : .secondary)
                        .font(.callout)
                    Text("Time counts while a lesson, exercise or playground is open and you are active.")
                        .font(.caption).foregroundStyle(.secondary)
                }
            }
        }
    }
}

private struct ReviewSummaryCard: View {
    @Environment(AppModel.self) private var model

    var body: some View {
        DashboardCard(title: "Upcoming review", symbol: "arrow.counterclockwise.circle") {
            let items = ((try? model.database.reviewItems()) ?? []).filter(model.reviewItemExists)
            let due = items.filter { $0.state.due <= Date() }.count
            if items.isEmpty {
                Text("Nothing scheduled yet. Wrong answers, lesson flashcards and exercises solved with help appear here.")
                    .font(.callout).foregroundStyle(.secondary)
            } else {
                HStack(alignment: .firstTextBaseline) {
                    Text("\(due)").font(.title.weight(.semibold)).monospacedDigit()
                    Text(due == 1 ? "item due now" : "items due now").foregroundStyle(.secondary)
                }
                if let next = items.first(where: { $0.state.due > Date() }) {
                    Text("Next: \(next.state.due.formatted(.relative(presentation: .named)))").font(.callout).foregroundStyle(.secondary)
                }
                Button("Start review") { model.selection = .review }.disabled(due == 0)
            }
        }
    }
}

private struct RecommendedCard: View {
    @Environment(AppModel.self) private var model

    var body: some View {
        DashboardCard(title: "Recommended next", symbol: "sparkles") {
            let lessons = model.selectedTechnologies.compactMap { tech in
                model.library.courses(for: tech.id).lazy.compactMap { Recommender.firstIncomplete($0, library: model.library, progress: model.progress) }.first
            }
            if lessons.isEmpty {
                Text("Select technologies with authored courses to get recommendations.").font(.callout).foregroundStyle(.secondary)
            } else {
                ForEach(lessons.prefix(4)) { lesson in
                    Button { model.open(.lesson(lesson.id)) } label: {
                        HStack {
                            VStack(alignment: .leading, spacing: 2) {
                                Text(lesson.title).font(.callout.weight(.medium))
                                Text(model.library.course(lesson.courseID)?.title ?? "").font(.caption).foregroundStyle(.secondary)
                            }
                            Spacer()
                            Image(systemName: "chevron.right").foregroundStyle(.tertiary)
                        }
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }
}

private struct ActiveCoursesCard: View {
    @Environment(AppModel.self) private var model

    var body: some View {
        DashboardCard(title: "Active courses", symbol: "books.vertical") {
            let courses = model.activeCourses
            if courses.isEmpty {
                Text("Courses you start appear here.").font(.callout).foregroundStyle(.secondary)
            } else {
                ForEach(courses.prefix(4)) { course in
                    let p = Recommender.courseProgress(course, progress: model.progress)
                    Button { model.open(.course(course.id)) } label: {
                        VStack(alignment: .leading, spacing: 4) {
                            HStack {
                                Text(course.title).font(.callout.weight(.medium))
                                Spacer()
                                Text((p.ratio ?? 0).percentString).font(.caption).foregroundStyle(.secondary).monospacedDigit()
                            }
                            ProgressBar(value: p.ratio ?? 0, height: 4)
                        }
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }
}

private struct WeakSkillsCard: View {
    @Environment(AppModel.self) private var model

    var body: some View {
        DashboardCard(title: "Skills to strengthen", symbol: "chart.line.downtrend.xyaxis") {
            let weak = MasteryCalculator.weakSkills(library: model.library, progress: model.progress, technologies: model.profile.technologies)
            if weak.isEmpty {
                Text("No weak spots detected. Skills appear here when your answers or exercises show gaps.")
                    .font(.callout).foregroundStyle(.secondary)
            } else {
                ForEach(weak.prefix(4)) { score in
                    Button { model.open(.course(score.courseID)) } label: {
                        VStack(alignment: .leading, spacing: 4) {
                            HStack {
                                Text(score.skill.name).font(.callout.weight(.medium))
                                Spacer()
                                MasteryBadge(level: score.level)
                            }
                            ProgressBar(value: score.score, tint: Palette.tint(for: score.level), height: 4)
                        }
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }
}

private struct ProjectsInProgressCard: View {
    @Environment(AppModel.self) private var model

    var body: some View {
        DashboardCard(title: "Projects in progress", symbol: "hammer") {
            let states = model.database.allProjectStates().filter { $0.completedAt == nil }
            if states.isEmpty {
                Text("Start a guided project from the Projects section.").font(.callout).foregroundStyle(.secondary)
            } else {
                ForEach(states, id: \.projectID) { state in
                    if let project = model.library.project(state.projectID) {
                        Button { model.open(.project(project.id)) } label: {
                            VStack(alignment: .leading, spacing: 4) {
                                Text(project.title).font(.callout.weight(.medium))
                                Text("Milestone \(min(state.currentMilestone + 1, project.milestones.count)) of \(project.milestones.count)")
                                    .font(.caption).foregroundStyle(.secondary)
                                ProgressBar(value: Double(state.currentMilestone) / Double(max(1, project.milestones.count)), height: 4)
                            }
                            .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
        }
    }
}

private struct RecentActivityCard: View {
    @Environment(AppModel.self) private var model

    var body: some View {
        DashboardCard(title: "Recent activity", symbol: "clock") {
            if model.recentActivity.isEmpty {
                Text("Your completed lessons and exercises will be listed here.").font(.callout).foregroundStyle(.secondary)
            } else {
                ForEach(model.recentActivity.prefix(6)) { entry in
                    ActivityRow(entry: entry)
                }
            }
        }
    }
}

struct ActivityRow: View {
    let entry: ActivityEntry

    var body: some View {
        HStack(spacing: Spacing.s) {
            Image(systemName: symbol).foregroundStyle(tint).frame(width: 18)
            VStack(alignment: .leading, spacing: 1) {
                Text(entry.title).font(.callout).lineLimit(1)
                Text("\(L(label)) · \(entry.createdAt.formatted(.relative(presentation: .named)))").font(.caption).foregroundStyle(.secondary)
            }
        }
    }

    private var symbol: String {
        switch entry.kind {
        case .lessonStarted: "book"
        case .lessonCompleted: "checkmark.circle"
        case .exercisePassed: "checkmark.seal"
        case .exerciseAttempted: "pencil"
        case .questionAnswered: "questionmark.circle"
        case .reviewDone: "arrow.counterclockwise"
        case .projectMilestone, .projectCompleted: "hammer"
        case .playgroundRun: "terminal"
        }
    }

    private var tint: Color {
        switch entry.kind {
        case .lessonCompleted, .exercisePassed, .projectCompleted: Palette.success
        case .exerciseAttempted: Palette.warning
        default: .secondary
        }
    }

    private var label: String {
        switch entry.kind {
        case .lessonStarted: "Started lesson"
        case .lessonCompleted: "Completed lesson"
        case .exercisePassed: "Passed exercise"
        case .exerciseAttempted: "Attempted exercise"
        case .questionAnswered: "Answered"
        case .reviewDone: "Reviewed"
        case .projectMilestone: "Project milestone"
        case .projectCompleted: "Completed project"
        case .playgroundRun: "Playground"
        }
    }
}

private struct StatisticsSummaryCard: View {
    @Environment(AppModel.self) private var model

    var body: some View {
        DashboardCard(title: "Learning statistics", symbol: "chart.bar") {
            let p = model.progress
            let completed = p.lessons.values.filter { $0 == .completed }.count
            Grid(alignment: .leading, horizontalSpacing: Spacing.l, verticalSpacing: Spacing.s) {
                GridRow { stat("Lessons completed", "\(completed)"); stat("Exercises passed", "\(p.passedExercises.count)") }
                GridRow {
                    stat("Answer accuracy", p.totalAnswers == 0 ? "—" : (Double(p.correctAnswers) / Double(p.totalAnswers)).percentString)
                    stat("Time studied", ((try? model.database.studySecondsByDay().values.reduce(0, +)) ?? 0).studyTimeString)
                }
            }
            Button("All statistics") { model.selection = .progress }.buttonStyle(.link)
        }
    }

    private func stat(_ title: String, _ value: String) -> some View {
        VStack(alignment: .leading, spacing: 1) {
            Text(value).font(.title3.weight(.semibold)).monospacedDigit()
            Text(L(title)).font(.caption).foregroundStyle(.secondary)
        }
    }
}
