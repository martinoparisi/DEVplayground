import SwiftUI

struct ExploreView: View {
    @Environment(AppModel.self) private var model
    @State private var query = ""
    @State private var category: TechnologyCategory?
    @State private var onlyWithCourses = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Spacing.xl) {
                PageHeader(title: "Explore Technologies", subtitle: String(localized: "\(model.library.technologies.count) technologies · \(model.library.courses.count) courses"))
                HStack(spacing: Spacing.m) {
                    TextField("Search technologies", text: $query).textFieldStyle(.roundedBorder).frame(maxWidth: 280)
                    Picker("Category", selection: $category) {
                        Text("All categories").tag(TechnologyCategory?.none)
                        ForEach(TechnologyCategory.allCases) { Text($0.title).tag(Optional($0)) }
                    }
                    .fixedSize()
                    Toggle("With lessons only", isOn: $onlyWithCourses).toggleStyle(.checkbox)
                }
                ForEach(TechnologyCategory.allCases) { cat in
                    let techs = filtered(cat)
                    if !techs.isEmpty {
                        VStack(alignment: .leading, spacing: Spacing.m) {
                            Label(cat.title, systemImage: cat.symbol).font(.headline)
                            LazyVGrid(columns: [GridItem(.adaptive(minimum: 260), spacing: Spacing.m)], spacing: Spacing.m) {
                                ForEach(techs) { TechnologyCard(technology: $0) }
                            }
                        }
                    }
                }
            }
            .padding(Spacing.xl)
        }
        .navigationTitle("Explore")
    }

    private func filtered(_ cat: TechnologyCategory) -> [Technology] {
        model.library.technologies.filter { t in
            t.category == cat && (category == nil || category == cat)
                && (query.isEmpty || t.name.localizedCaseInsensitiveContains(query) || t.summary.localizedCaseInsensitiveContains(query))
                && (!onlyWithCourses || !model.library.courses(for: t.id).isEmpty)
        }
    }
}

struct TechnologyCard: View {
    let technology: Technology
    @Environment(AppModel.self) private var model

    var body: some View {
        let selected = model.profile.technologies.contains(technology.id)
        Button { model.open(.technology(technology.id)) } label: {
            VStack(alignment: .leading, spacing: Spacing.s) {
                HStack(spacing: Spacing.s) {
                    TechIcon(technology: technology, size: 30)
                    Text(technology.name).font(.headline)
                    Spacer()
                    if selected { Image(systemName: "checkmark.circle.fill").foregroundStyle(Color.accentColor).help("In My Technologies") }
                }
                Text(technology.summary).font(.callout).foregroundStyle(.secondary).lineLimit(3)
                    .frame(maxWidth: .infinity, alignment: .leading)
                Spacer(minLength: 0)
                HStack(spacing: Spacing.xs) {
                    DifficultyBadge(difficulty: technology.difficulty)
                    StatusBadge(status: model.library.status(of: technology))
                    Spacer()
                    if technology.estimatedHours > 0 {
                        Text("~\(technology.estimatedHours) h").font(.caption).foregroundStyle(.secondary)
                    }
                }
            }
            .frame(maxWidth: .infinity, minHeight: 130, alignment: .topLeading)
            .surface(padding: Spacing.m)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .contextMenu {
            Button(selected ? "Remove from My Technologies" : "Add to My Technologies") { model.toggleTechnology(technology.id) }
        }
    }
}

struct TechnologyDetailView: View {
    let technologyID: String
    @Environment(AppModel.self) private var model
    @Environment(\.openURL) private var openURL

    var body: some View {
        if let tech = model.library.technology(technologyID) {
            content(tech)
        } else if model.isLoadingContent {
            ProgressView()
        } else {
            ContentUnavailableView("Technology not found", systemImage: "questionmark.square.dashed")
        }
    }

    private func content(_ tech: Technology) -> some View {
        let courses = model.library.courses(for: tech.id)
        let selected = model.profile.technologies.contains(tech.id)
        return ScrollView {
            VStack(alignment: .leading, spacing: Spacing.xl) {
                HStack(alignment: .top, spacing: Spacing.l) {
                    TechIcon(technology: tech, size: 56)
                    VStack(alignment: .leading, spacing: Spacing.xs) {
                        Text(tech.name).font(.title2.weight(.semibold))
                        Text(tech.category.title).foregroundStyle(.secondary)
                        HStack(spacing: Spacing.xs) {
                            DifficultyBadge(difficulty: tech.difficulty)
                            StatusBadge(status: model.library.status(of: tech))
                            if tech.estimatedHours > 0 { Badge(text: String(localized: "~\(tech.estimatedHours) hours"), symbol: "clock") }
                        }
                    }
                    Spacer()
                    Button(selected ? "In My Technologies" : "Add to My Technologies", systemImage: selected ? "checkmark" : "plus") {
                        model.toggleTechnology(tech.id)
                    }
                    .buttonStyle(.bordered)
                    if selected {
                        Button(model.profile.pinned.contains(tech.id) ? "Unpin" : "Pin", systemImage: "pin") { model.togglePin(tech.id) }
                    }
                }

                Text(tech.summary).font(.title3).foregroundStyle(.secondary).fixedSize(horizontal: false, vertical: true)

                if !courses.isEmpty {
                    VStack(alignment: .leading, spacing: Spacing.m) {
                        SectionHeader("Courses")
                        ForEach(courses) { CourseRow(course: $0) }
                        let score = MasteryCalculator.technologyScore(tech.id, library: model.library, progress: model.progress)
                        HStack {
                            Text("Mastery").foregroundStyle(.secondary)
                            ProgressBar(value: score).frame(maxWidth: 240)
                            Text(score.percentString).monospacedDigit()
                        }
                        .font(.callout)
                    }
                }

                HStack(alignment: .top, spacing: Spacing.xl) {
                    if !tech.objectives.isEmpty {
                        bulletSection(String(localized: "What you will learn"), tech.objectives, symbol: "checkmark")
                    }
                    if !tech.completionCriteria.isEmpty {
                        bulletSection(String(localized: "You're done when you can"), tech.completionCriteria, symbol: "flag.checkered")
                    }
                }

                if !tech.outline.isEmpty {
                    VStack(alignment: .leading, spacing: Spacing.m) {
                        SectionHeader(title: "Curriculum roadmap") {
                            Text(courses.isEmpty ? "Planned — lessons not written yet" : "Planned modules beyond the current course")
                                .foregroundStyle(.secondary)
                        }
                        LazyVGrid(columns: [GridItem(.adaptive(minimum: 240), alignment: .top)], alignment: .leading, spacing: Spacing.m) {
                            ForEach(Array(tech.outline.enumerated()), id: \.offset) { index, module in
                                VStack(alignment: .leading, spacing: Spacing.xs) {
                                    Text("\(index + 1). \(module.title)").font(.callout.weight(.semibold))
                                    ForEach(module.topics, id: \.self) { Text("• \($0)").font(.callout).foregroundStyle(.secondary) }
                                }
                                .frame(maxWidth: .infinity, alignment: .topLeading)
                                .surface(padding: Spacing.m)
                            }
                        }
                    }
                }

                HStack(alignment: .top, spacing: Spacing.xl) {
                    relatedSection("Prerequisites", tech.prerequisites)
                    relatedSection("Related", tech.related)
                    relatedSection(String(localized: "Leads to"), model.library.dependents(of: tech.id).map(\.id))
                }

                VStack(alignment: .leading, spacing: Spacing.s) {
                    SectionHeader("Code execution")
                    if tech.runtimes.isEmpty {
                        Text("Concept-focused: no code runtime is needed for this technology.").foregroundStyle(.secondary)
                    }
                    ForEach(tech.runtimes, id: \.self) { rid in
                        RuntimeStatusRow(runtimeID: rid)
                    }
                }

                if !tech.resources.isEmpty {
                    VStack(alignment: .leading, spacing: Spacing.s) {
                        SectionHeader(title: "Documentation") { Text("Opens in your browser").foregroundStyle(.secondary) }
                        ForEach(tech.resources, id: \.url) { r in
                            Button { openURL(r.url) } label: {
                                Label(r.title, systemImage: "arrow.up.right.square")
                            }
                            .buttonStyle(.link)
                        }
                    }
                }
            }
            .padding(Spacing.xl)
            .readableWidth(980)
        }
        .navigationTitle(tech.name)
    }

    private func bulletSection(_ title: String, _ items: [String], symbol: String) -> some View {
        VStack(alignment: .leading, spacing: Spacing.s) {
            SectionHeader(title)
            ForEach(items, id: \.self) { item in
                Label { Text(item).fixedSize(horizontal: false, vertical: true) } icon: { Image(systemName: symbol).foregroundStyle(Color.accentColor) }
                    .font(.callout)
            }
        }
        .frame(maxWidth: .infinity, alignment: .topLeading)
    }

    @ViewBuilder
    private func relatedSection(_ title: String, _ ids: [String]) -> some View {
        if !ids.isEmpty {
            VStack(alignment: .leading, spacing: Spacing.s) {
                SectionHeader(title)
                FlowLayout(spacing: Spacing.xs) {
                    ForEach(ids, id: \.self) { id in
                        if let t = model.library.technology(id) {
                            Button { model.open(.technology(id)) } label: {
                                HStack(spacing: 4) {
                                    TechIcon(technology: t, size: 16)
                                    Text(t.name)
                                    if model.profile.knownTechnologies.contains(id) {
                                        Image(systemName: "checkmark").foregroundStyle(Palette.success).help("You know this")
                                    }
                                }
                                .font(.callout)
                                .padding(.horizontal, 8).padding(.vertical, 4)
                                .background(Palette.surface, in: Capsule())
                                .overlay(Capsule().strokeBorder(Palette.border, lineWidth: 0.5))
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
            }
            .frame(maxWidth: .infinity, alignment: .topLeading)
        }
    }
}

struct RuntimeStatusRow: View {
    let runtimeID: String
    @Environment(AppModel.self) private var model

    var body: some View {
        let name = runtimeID == "web" ? String(localized: "Web preview (WebKit)") : (model.registry.runtime(runtimeID)?.displayName ?? runtimeID)
        HStack {
            Text(name)
            Spacer()
            switch model.status(ofRuntime: runtimeID) {
            case .available(let version, _)?:
                Label(version, systemImage: "checkmark.circle.fill").foregroundStyle(Palette.success).lineLimit(1)
            case .notInstalled?:
                Label("Not installed", systemImage: "arrow.down.circle").foregroundStyle(Palette.warning)
                    .help(model.registry.runtime(runtimeID)?.install.commands.joined(separator: "\n") ?? "")
            case .unsupported(let r)?, .misconfigured(let r)?:
                Label(r, systemImage: "exclamationmark.triangle").foregroundStyle(Palette.failure)
            case let status? where status.hint != nil:
                Label(status.title, systemImage: "shippingbox").foregroundStyle(Palette.warning).help(status.hint ?? "")
            case .some:
                EmptyView()
            case nil:
                ProgressView().controlSize(.small)
            }
        }
        .font(.callout)
        .padding(.vertical, 2)
    }
}

struct CourseRow: View {
    let course: Course
    @Environment(AppModel.self) private var model

    var body: some View {
        let p = Recommender.courseProgress(course, progress: model.progress)
        Button { model.open(.course(course.id)) } label: {
            HStack(spacing: Spacing.m) {
                VStack(alignment: .leading, spacing: Spacing.xs) {
                    HStack(spacing: Spacing.s) {
                        Text(course.title).font(.headline)
                        DifficultyBadge(difficulty: course.level)
                        StatusBadge(status: course.status)
                    }
                    Text(course.summary).font(.callout).foregroundStyle(.secondary).lineLimit(2)
                    Text("\(course.modules.count) modules · \(course.lessons.count) lessons · \(model.library.exercises(inCourse: course.id).count) exercises · ~\(course.estimatedMinutes / 60) h \(course.estimatedMinutes % 60) min")
                        .font(.caption).foregroundStyle(.secondary)
                }
                Spacer()
                VStack(alignment: .trailing, spacing: Spacing.xs) {
                    Text("\(p.done)/\(p.total)").font(.callout.weight(.medium)).monospacedDigit()
                    ProgressBar(value: p.ratio ?? 0, height: 4).frame(width: 90)
                }
                Image(systemName: "chevron.right").foregroundStyle(.tertiary)
            }
            .surface(padding: Spacing.m)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}
