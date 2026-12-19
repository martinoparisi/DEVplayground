import SwiftUI

struct CoursesView: View {
    @Environment(AppModel.self) private var model
    @State private var scope = Scope.mine
    @State private var query = ""

    enum Scope: String, CaseIterable { case mine = "My technologies", all = "All courses" }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Spacing.xl) {
                PageHeader(title: "Courses", subtitle: "Structured paths: course → module → lesson → exercise")
                HStack {
                    Picker("Scope", selection: $scope) {
                        ForEach(Scope.allCases, id: \.self) { Text(L($0.rawValue)) }
                    }
                    .pickerStyle(.segmented)
                    .fixedSize()
                    TextField("Filter", text: $query).textFieldStyle(.roundedBorder).frame(maxWidth: 240)
                }
                let groups = groupedCourses
                if groups.isEmpty {
                    ContentUnavailableView {
                        Label("No courses", systemImage: "books.vertical")
                    } description: {
                        Text(scope == .mine ? "Your selected technologies have no authored courses yet. Switch to “All courses” or add technologies." : "No course matches the filter.")
                    }
                }
                ForEach(groups, id: \.0.id) { tech, courses in
                    VStack(alignment: .leading, spacing: Spacing.m) {
                        Button { model.open(.technology(tech.id)) } label: {
                            HStack(spacing: Spacing.s) {
                                TechIcon(technology: tech, size: 22)
                                Text(tech.name).font(.headline)
                                Image(systemName: "chevron.right").font(.caption).foregroundStyle(.tertiary)
                            }
                        }
                        .buttonStyle(.plain)
                        ForEach(courses) { CourseRow(course: $0) }
                    }
                }
                let outlines = model.selectedTechnologies.filter { model.library.courses(for: $0.id).isEmpty }
                if scope == .mine && !outlines.isEmpty {
                    VStack(alignment: .leading, spacing: Spacing.s) {
                        SectionHeader("Not written yet")
                        Text("These technologies have a planned curriculum (see their page) but no lessons in this version.")
                            .font(.callout).foregroundStyle(.secondary)
                        FlowLayout {
                            ForEach(outlines) { t in
                                Button(t.name) { model.open(.technology(t.id)) }
                            }
                        }
                    }
                }
            }
            .padding(Spacing.xl)
        }
        .navigationTitle("Courses")
    }

    private var groupedCourses: [(Technology, [Course])] {
        let techs = scope == .mine ? model.selectedTechnologies : model.library.technologies
        return techs.compactMap { tech in
            let courses = model.library.courses(for: tech.id).filter {
                query.isEmpty || $0.title.localizedCaseInsensitiveContains(query) || tech.name.localizedCaseInsensitiveContains(query)
            }
            return courses.isEmpty ? nil : (tech, courses)
        }
    }
}

struct CourseDetailView: View {
    let courseID: String
    @Environment(AppModel.self) private var model

    var body: some View {
        if let course = model.library.course(courseID) {
            content(course)
        } else {
            ContentUnavailableView("Course not found", systemImage: "questionmark.folder")
        }
    }

    private func content(_ course: Course) -> some View {
        let p = Recommender.courseProgress(course, progress: model.progress)
        let next = Recommender.firstIncomplete(course, library: model.library, progress: model.progress)
        return ScrollView {
            VStack(alignment: .leading, spacing: Spacing.xl) {
                VStack(alignment: .leading, spacing: Spacing.s) {
                    if let tech = model.library.technology(course.technology) {
                        Button { model.open(.technology(tech.id)) } label: {
                            HStack(spacing: 6) { TechIcon(technology: tech, size: 18); Text(tech.name) }
                        }
                        .buttonStyle(.plain).foregroundStyle(.secondary)
                    }
                    Text(course.title).font(.title2.weight(.semibold))
                    Text(course.summary).font(.title3).foregroundStyle(.secondary).fixedSize(horizontal: false, vertical: true)
                    HStack(spacing: Spacing.s) {
                        DifficultyBadge(difficulty: course.level)
                        StatusBadge(status: course.status)
                        Badge(text: "~\(course.estimatedMinutes / 60) h \(course.estimatedMinutes % 60) min", symbol: "clock")
                    }
                }

                HStack(spacing: Spacing.l) {
                    VStack(alignment: .leading, spacing: Spacing.xs) {
                        Text("\(p.done) of \(p.total) lessons completed").font(.callout)
                        ProgressBar(value: p.ratio ?? 0).frame(width: 260)
                    }
                    Spacer()
                    if let next {
                        Button {
                            model.open(.lesson(next.id))
                        } label: {
                            Label(p.done == 0 ? "Start course" : "Continue: \(next.title)", systemImage: "play.fill")
                        }
                        .buttonStyle(.borderedProminent)
                        .controlSize(.large)
                    } else if p.total > 0 {
                        Label("Course completed", systemImage: "checkmark.seal.fill").foregroundStyle(Palette.success)
                    }
                }
                .surface()

                ForEach(Array(course.modules.enumerated()), id: \.element.id) { index, module in
                    VStack(alignment: .leading, spacing: Spacing.s) {
                        HStack(alignment: .firstTextBaseline) {
                            Text("Module \(index + 1)").font(.caption.weight(.semibold)).foregroundStyle(.secondary)
                            Text(module.title).font(.headline)
                            Spacer()
                            let done = module.lessons.filter { model.progress.isCompleted($0.id) }.count
                            Text("\(done)/\(module.lessons.count)").font(.caption).foregroundStyle(.secondary).monospacedDigit()
                        }
                        if !module.summary.isEmpty { Text(module.summary).font(.callout).foregroundStyle(.secondary) }
                        VStack(spacing: 0) {
                            ForEach(module.lessons) { ref in
                                LessonRow(ref: ref, isNext: ref.id == next?.id)
                                if ref.id != module.lessons.last?.id { Divider().padding(.leading, 40) }
                            }
                        }
                        .background(Palette.surface, in: RoundedRectangle(cornerRadius: Radius.m))
                        .overlay(RoundedRectangle(cornerRadius: Radius.m).strokeBorder(Palette.border.opacity(0.6), lineWidth: 0.5))
                    }
                }

                let projects = model.library.projects(for: course.technology)
                if !projects.isEmpty {
                    VStack(alignment: .leading, spacing: Spacing.s) {
                        SectionHeader("Guided projects")
                        ForEach(projects) { ProjectRow(project: $0) }
                    }
                }

                if !course.skills.isEmpty {
                    VStack(alignment: .leading, spacing: Spacing.s) {
                        SectionHeader(title: "Skills") {
                            Button("Details") { model.selection = .progress }.buttonStyle(.link)
                        }
                        SkillGrid(scores: MasteryCalculator.scores(for: course, library: model.library, progress: model.progress))
                    }
                }
            }
            .padding(Spacing.xl)
            .readableWidth(900)
        }
        .navigationTitle(course.title)
    }
}

private struct LessonRow: View {
    let ref: LessonRef
    let isNext: Bool
    @Environment(AppModel.self) private var model

    var body: some View {
        let status = model.progress.lessons[ref.id]
        Button { model.open(.lesson(ref.id)) } label: {
            HStack(spacing: Spacing.m) {
                Image(systemName: status == .completed ? "checkmark.circle.fill" : status == .started ? "circle.lefthalf.filled" : "circle")
                    .foregroundStyle(status == .completed ? Palette.success : status == .started ? Color.accentColor : .secondary)
                    .frame(width: 20)
                VStack(alignment: .leading, spacing: 2) {
                    Text(ref.title).font(.callout.weight(isNext ? .semibold : .regular))
                    if let lesson = model.library.lesson(ref.id) {
                        let q = lesson.questions.count, e = lesson.exerciseIDs.count
                        Text([q > 0 ? String(localized: "\(q) checks") : nil,
                              e == 1 ? String(localized: "1 exercise") : e > 1 ? String(localized: "\(e) exercises") : nil,
                              "\(ref.minutes) min"].compactMap { $0 }.joined(separator: " · "))
                            .font(.caption).foregroundStyle(.secondary)
                    }
                }
                Spacer()
                if isNext { Badge(text: "Next up", color: .accentColor) }
            }
            .padding(.horizontal, Spacing.m)
            .padding(.vertical, Spacing.s)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}

struct SkillGrid: View {
    let scores: [SkillScore]

    var body: some View {
        LazyVGrid(columns: [GridItem(.adaptive(minimum: 220), spacing: Spacing.m)], spacing: Spacing.m) {
            ForEach(scores) { score in
                VStack(alignment: .leading, spacing: Spacing.xs) {
                    HStack {
                        Text(score.skill.name).font(.callout.weight(.medium)).lineLimit(1)
                        Spacer()
                        Text(score.score.percentString).font(.callout).monospacedDigit()
                    }
                    ProgressBar(value: score.score, tint: Palette.tint(for: score.level), height: 5)
                    HStack {
                        MasteryBadge(level: score.level)
                        Spacer()
                        Text(evidence(score)).font(.caption2).foregroundStyle(.secondary)
                    }
                }
                .surface(padding: Spacing.m)
                .help("Lessons \(score.lessons.done)/\(score.lessons.total) · checks correct \(score.questions.done)/\(score.questions.total) · exercises passed \(score.exercises.done)/\(score.exercises.total)")
            }
        }
    }

    private func evidence(_ s: SkillScore) -> String {
        [s.lessons.total > 0 ? String(localized: "L \(s.lessons.done)/\(s.lessons.total)") : nil,
         s.questions.total > 0 ? String(localized: "Q \(s.questions.done)/\(s.questions.total)") : nil,
         s.exercises.total > 0 ? String(localized: "E \(s.exercises.done)/\(s.exercises.total)") : nil].compactMap { $0 }.joined(separator: " · ")
    }
}

struct MyLearningView: View {
    @Environment(AppModel.self) private var model
    @State private var editing = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Spacing.xl) {
                PageHeader(title: "My Learning", subtitle: model.profile.goals.isEmpty ? String(localized: "Your technologies and learning path") : model.profile.goals) {
                    Button("Edit technologies", systemImage: "slider.horizontal.3") { editing = true }
                }
                if model.selectedTechnologies.isEmpty {
                    ContentUnavailableView {
                        Label("Nothing selected", systemImage: "graduationcap")
                    } actions: {
                        Button("Choose technologies") { editing = true }.buttonStyle(.borderedProminent)
                    }
                }
                ForEach(model.selectedTechnologies) { tech in
                    TechnologyPathSection(technology: tech)
                }
            }
            .padding(Spacing.xl)
        }
        .navigationTitle("My Learning")
        .sheet(isPresented: $editing) {
            VStack(alignment: .leading, spacing: Spacing.l) {
                Text("My Technologies").font(.title2.weight(.semibold))
                ScrollView { TechnologyPicker(selection: Bindable(model).profile.technologies) }
                HStack { Spacer(); Button("Done") { editing = false }.keyboardShortcut(.defaultAction) }
            }
            .padding(Spacing.xl)
            .frame(width: 720, height: 600)
        }
    }
}

private struct TechnologyPathSection: View {
    let technology: Technology
    @Environment(AppModel.self) private var model

    var body: some View {
        let courses = model.library.courses(for: technology.id)
        VStack(alignment: .leading, spacing: Spacing.m) {
            HStack(spacing: Spacing.m) {
                TechIcon(technology: technology, size: 32)
                VStack(alignment: .leading, spacing: 2) {
                    Text(technology.name).font(.headline)
                    let missing = technology.prerequisites.filter { pid in
                        !model.profile.knownTechnologies.contains(pid) && !model.library.courses(for: pid).allSatisfy { c in
                            Recommender.courseProgress(c, progress: model.progress).ratio == 1
                        }
                    }
                    if !missing.isEmpty {
                        Text(String(localized: "Recommended first: ") + missing.compactMap { model.library.technology($0)?.name }.joined(separator: ", "))
                            .font(.caption).foregroundStyle(Palette.warning)
                    }
                }
                Spacer()
                let score = MasteryCalculator.technologyScore(technology.id, library: model.library, progress: model.progress)
                if !courses.isEmpty {
                    Text("Mastery \(score.percentString)").font(.callout).foregroundStyle(.secondary).monospacedDigit()
                }
                Button("Open") { model.open(.technology(technology.id)) }
            }
            if courses.isEmpty {
                Text("Outline only — the curriculum is planned but lessons are not written yet.").font(.callout).foregroundStyle(.secondary)
            } else {
                ForEach(courses) { course in
                    // Learning path: each module as a step with completion state.
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: Spacing.s) {
                            ForEach(course.modules) { module in
                                let done = module.lessons.filter { model.progress.isCompleted($0.id) }.count
                                let complete = done == module.lessons.count && done > 0
                                Button {
                                    if let first = module.lessons.first(where: { !model.progress.isCompleted($0.id) }) ?? module.lessons.first {
                                        model.open(.lesson(first.id))
                                    }
                                } label: {
                                    VStack(alignment: .leading, spacing: 4) {
                                        Image(systemName: complete ? "checkmark.circle.fill" : done > 0 ? "circle.lefthalf.filled" : "circle")
                                            .foregroundStyle(complete ? Palette.success : done > 0 ? Color.accentColor : .secondary)
                                        Text(module.title).font(.callout.weight(.medium)).lineLimit(2).multilineTextAlignment(.leading)
                                        Text("\(done)/\(module.lessons.count) lessons").font(.caption).foregroundStyle(.secondary)
                                    }
                                    .frame(width: 150, height: 82, alignment: .topLeading)
                                    .surface(padding: Spacing.s)
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }
                }
            }
        }
        .padding(.bottom, Spacing.s)
    }
}
