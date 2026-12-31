import AppKit
import SwiftUI

struct RootView: View {
    @Environment(AppModel.self) private var model
    @SceneStorage("sidebarVisibility") private var sidebarVisible = true

    var body: some View {
        @Bindable var model = model
        Group {
            if model.needsOnboarding {
                OnboardingView()
            } else {
                NavigationSplitView(columnVisibility: Binding(
                    get: { sidebarVisible ? .all : .detailOnly },
                    set: { sidebarVisible = $0 != .detailOnly }
                )) {
                    Sidebar()
                        .navigationSplitViewColumnWidth(min: 200, ideal: 236, max: 320)
                } detail: {
                    NavigationStack(path: $model.path) {
                        SectionRootView(item: model.selection ?? .home)
                            .navigationDestination(for: Route.self) { RouteView(route: $0) }
                    }
                }
            }
        }
        .overlay {
            if model.isLoadingContent && !model.needsOnboarding {
                ProgressView("Loading courses…").controlSize(.large).padding(Spacing.xl).background(.regularMaterial, in: RoundedRectangle(cornerRadius: Radius.l))
            }
        }
        .sheet(isPresented: $model.showSearch) { SearchPalette() }
        .alert(item: $model.alert) { alert in
            Alert(title: Text(alert.title), message: Text(alert.message))
        }
        .safeAreaInset(edge: .top, spacing: 0) {
            if let warning = model.storageWarning {
                Label(warning, systemImage: "exclamationmark.triangle.fill")
                    .font(.callout).padding(Spacing.s).frame(maxWidth: .infinity)
                    .background(Palette.warning.opacity(0.15))
            }
        }
        .onAppear { applyAppearance(model.settings.appearance) }
        .onChange(of: model.settings.appearance) { _, mode in applyAppearance(mode) }
    }

    private func applyAppearance(_ mode: AppearanceMode) {
        NSApp.appearance = switch mode {
        case .system: nil
        case .light: NSAppearance(named: .aqua)
        case .dark: NSAppearance(named: .darkAqua)
        }
    }
}

struct SectionRootView: View {
    let item: SidebarItem

    var body: some View {
        switch item {
        case .home: HomeView()
        case .myLearning: MyLearningView()
        case .explore: ExploreView()
        case .courses: CoursesView()
        case .practice: PracticeView()
        case .projects: ProjectsView()
        case .playground: PlaygroundView()
        case .library: LibraryView()
        case .review: ReviewView()
        case .progress: StatisticsView()
        case .settings: SettingsView()
        case .technology(let id): TechnologyDetailView(technologyID: id)
        }
    }
}

struct RouteView: View {
    let route: Route

    var body: some View {
        switch route {
        case .technology(let id): TechnologyDetailView(technologyID: id)
        case .course(let id): CourseDetailView(courseID: id)
        case .lesson(let id): LessonView(lessonID: id).id(id)
        case .exercise(let id): ExerciseView(exerciseID: id).id(id)
        case .project(let id): ProjectDetailView(projectID: id)
        }
    }
}

struct Sidebar: View {
    @Environment(AppModel.self) private var model

    var body: some View {
        @Bindable var model = model
        List(selection: $model.selection) {
            Section {
                ForEach(SidebarItem.primary, id: \.self) { item in
                    Label(L(item.title), systemImage: item.symbol)
                        .badge(item == .review && model.dueReviewCount > 0 ? model.dueReviewCount : 0)
                        .tag(item)
                }
            }
            Section("My Technologies") {
                if model.selectedTechnologies.isEmpty {
                    Button("Choose technologies…") { model.selection = .explore }
                        .buttonStyle(.link)
                        .font(.callout)
                } else {
                    ForEach(model.selectedTechnologies) { tech in
                        Label {
                            HStack {
                                Text(tech.name)
                                if model.profile.pinned.contains(tech.id) {
                                    Spacer()
                                    Image(systemName: "pin.fill").font(.caption2).foregroundStyle(.secondary)
                                }
                            }
                        } icon: {
                            TechIcon(technology: tech, size: 18)
                        }
                        .tag(SidebarItem.technology(tech.id))
                        .contextMenu {
                            Button(model.profile.pinned.contains(tech.id) ? "Unpin" : "Pin to Top") { model.togglePin(tech.id) }
                            Button("Remove from My Technologies", role: .destructive) { model.toggleTechnology(tech.id) }
                        }
                    }
                }
            }
        }
        .listStyle(.sidebar)
        .safeAreaInset(edge: .bottom) {
            Button {
                model.showSearch = true
            } label: {
                HStack {
                    Image(systemName: "magnifyingglass")
                    Text("Search")
                    Spacer()
                    Text("⌘K").foregroundStyle(.tertiary)
                }
                .font(.callout)
                .foregroundStyle(.secondary)
                .padding(.horizontal, Spacing.s)
                .padding(.vertical, 6)
                .background(Palette.surface.opacity(0.6), in: RoundedRectangle(cornerRadius: Radius.s))
            }
            .buttonStyle(.plain)
            .padding(Spacing.s)
        }
    }
}
