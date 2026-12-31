import AppKit
import SwiftUI

enum SidebarItem: Hashable {
    case home, myLearning, explore, courses, practice, projects, playground, library, review, progress, settings
    case technology(String)

    static let primary: [SidebarItem] = [.home, .myLearning, .explore, .courses, .practice, .projects, .playground, .library, .review, .progress, .settings]

    var title: String {
        switch self {
        case .home: "Home"
        case .myLearning: "My Learning"
        case .explore: "Explore Technologies"
        case .courses: "Courses"
        case .practice: "Practice"
        case .projects: "Projects"
        case .playground: "Playground"
        case .library: "Code Library"
        case .review: "Review"
        case .progress: "Progress & Statistics"
        case .settings: "Settings"
        case .technology(let id): id
        }
    }

    var symbol: String {
        switch self {
        case .home: "house"
        case .myLearning: "graduationcap"
        case .explore: "square.grid.2x2"
        case .courses: "books.vertical"
        case .practice: "dumbbell"
        case .projects: "hammer"
        case .playground: "terminal"
        case .library: "tray.full"
        case .review: "arrow.counterclockwise.circle"
        case .progress: "chart.bar.xaxis"
        case .settings: "gearshape"
        case .technology: "circle"
        }
    }
}

enum Route: Hashable {
    case technology(String)
    case course(String)
    case lesson(String)
    case exercise(String)
    case project(String)
}

/// Root application state. Owns persistence, content, runtimes and navigation; features read it from the environment.
@MainActor
@Observable
final class AppModel {
    let paths: AppPaths
    let database: AppDatabase
    let registry: RuntimeRegistry
    let datasets: DatasetStore
    let studyTimer: StudyTimer

    private(set) var library: ContentLibrary = .empty
    private(set) var isLoadingContent = true
    private(set) var searchIndex = SearchIndex(library: .empty, snippets: [])
    private(set) var progress = ProgressSnapshot()
    private(set) var recentActivity: [ActivityEntry] = []
    private(set) var dueReviewCount = 0
    private(set) var snippets: [Snippet] = []
    private(set) var runtimeStatuses: [String: RuntimeAvailability] = [:]
    private(set) var isDetectingRuntimes = false

    var settings: AppSettings { didSet { if settings != oldValue { persistSettings() } } }
    var profile: LearnerProfile { didSet { if profile != oldValue { persistProfile() } } }

    var selection: SidebarItem? = .home { didSet { if selection != oldValue { path = [] } } }
    var path: [Route] = []
    var showSearch = false
    var alert: AppAlert?
    /// Present when the database could not be opened and the app runs on a temporary in-memory store.
    private(set) var storageWarning: String?

    @ObservationIgnored lazy var playground = PlaygroundStore(model: self)
    @ObservationIgnored lazy var sqlPlayground = SQLPlaygroundStore(model: self)
    @ObservationIgnored lazy var webPlayground = WebPlaygroundStore(model: self)
    @ObservationIgnored lazy var gitLab = GitLabStore()
    @ObservationIgnored lazy var apiPlayground = APIPlaygroundStore(model: self)
    /// Called when the app quits, so edits still waiting in an autosave delay are written to disk.
    @ObservationIgnored var terminationFlushers: [() -> Void] = []
    @ObservationIgnored weak var activeExerciseSession: ExerciseSession?

    init(paths: AppPaths = LaunchOptions.dataDirectory.map(AppPaths.init(root:)) ?? .standard) {
        self.paths = paths
        paths.createDirectories()
        PythonEnvironment.root = paths.root.appendingPathComponent("Environments", isDirectory: true)
        ExecutionWorkspace.purgeStale()
        var warning: String?
        let database: AppDatabase
        do {
            database = try AppDatabase(path: paths.database.path)
        } catch {
            warning = "Your learning data could not be opened (\(error)). Dev Playground is running on a temporary store; nothing was overwritten."
            database = try! AppDatabase(path: nil)
        }
        self.database = database
        storageWarning = warning
        registry = RuntimeRegistry()
        datasets = DatasetStore(directory: AppPaths.bundledDatasets)
        settings = database.settings
        profile = database.profile ?? LearnerProfile()
        studyTimer = StudyTimer(database: database)
        refreshProgress()
        reloadSnippets()
        LaunchOptions.applyProfile(to: self)
        Task { await loadContent(); LaunchOptions.applyNavigation(to: self) }
        Task { await detectRuntimes(force: false) }
        WebLibraries.directory = AppPaths.bundledWebLibraries
        let graphQL = try? String(contentsOf: AppPaths.bundledWebLibraries.appendingPathComponent("graphql.js"), encoding: .utf8)
        Task.detached { try? await PracticeServer.shared.start(graphQLLibrary: graphQL) }
        NotificationCenter.default.addObserver(forName: NSApplication.willTerminateNotification, object: nil, queue: .main) { [weak self] _ in
            MainActor.assumeIsolated {
                self?.terminationFlushers.forEach { $0() }
                self?.activeExerciseSession?.save()
            }
        }
    }

    var needsOnboarding: Bool { profile.onboardedAt == nil }

    // MARK: Content

    var contentSources: [ContentSource] {
        var sources = [ContentSource(url: AppPaths.bundledContent, name: String(localized: "Built-in"), isBuiltIn: true)]
        let packs = (try? FileManager.default.contentsOfDirectory(at: paths.contentPacks, includingPropertiesForKeys: nil)) ?? []
        for pack in packs where pack.hasDirectoryPath {
            sources.append(ContentSource(url: pack, name: pack.lastPathComponent, isBuiltIn: false))
        }
        return sources
    }

    func loadContent() async {
        isLoadingContent = true
        let sources = contentSources
        // Course text follows the interface language when a translation exists.
        let language = Bundle.main.preferredLocalizations.first.flatMap { $0 == "en" ? nil : $0 }
        let loaded = await Task.detached(priority: .userInitiated) { ContentLoader.load(sources: sources, language: language) }.value
        library = loaded
        isLoadingContent = false
        rebuildSearchIndex()
        refreshProgress()
    }

    func rebuildSearchIndex() {
        searchIndex = SearchIndex(library: library, snippets: snippets)
    }

    // MARK: Runtimes

    func detectRuntimes(force: Bool) async {
        isDetectingRuntimes = true
        runtimeStatuses = force ? await registry.refresh() : await registry.allStatuses()
        isDetectingRuntimes = false
    }

    func status(ofRuntime id: String) -> RuntimeAvailability? {
        id == "web" ? .available(version: "WebKit", path: "built-in") : runtimeStatuses[id]
    }

    var executionMode: ExecutionMode { settings.effectiveExecutionMode }

    // MARK: Persistence helpers

    private func persistSettings() {
        do { try database.save(settings: settings) } catch { report(error) }
    }

    private func persistProfile() {
        do { try database.save(profile: profile) } catch { report(error) }
    }

    func report(_ error: Error, title: String = String(localized: "Something went wrong")) {
        alert = AppAlert(title: title, message: "\(error)")
    }

    func refreshProgress() {
        do {
            progress = try database.snapshot()
            recentActivity = try database.recentActivity(limit: 30)
            dueReviewCount = try database.reviewItems(dueBefore: Date()).filter { reviewItemExists($0) }.count
        } catch {
            report(error)
        }
    }

    func reviewItemExists(_ item: ReviewItem) -> Bool {
        switch item.kind {
        case .question: library.question(item.refID) != nil || library.lessons.isEmpty
        case .flashcard: library.flashcard(item.refID) != nil || library.lessons.isEmpty
        case .exercise: library.exercise(item.refID) != nil || library.lessons.isEmpty
        }
    }

    func reloadSnippets() {
        snippets = (try? database.snippets()) ?? []
        rebuildSearchIndex()
    }

    // MARK: Navigation

    func open(_ route: Route) {
        switch selection {
        case .settings?, .playground?, .library?, nil:
            selection = .courses
        default:
            break
        }
        if path.last != route { path.append(route) }
    }

    func open(_ result: SearchResult) {
        showSearch = false
        switch result.kind {
        case .technology: open(.technology(result.refID))
        case .course: open(.course(result.refID))
        case .lesson: open(.lesson(result.refID))
        case .exercise: open(.exercise(result.refID))
        case .project: open(.project(result.refID))
        case .snippet:
            selection = .library
            libraryFocus = result.refID
        case .documentation:
            if let url = URL(string: result.refID) { NSWorkspace.shared.open(url) }
        }
    }

    /// Snippet to reveal when the Code Library opens.
    var libraryFocus: String?

    var selectedTechnologies: [Technology] {
        let pinned = profile.pinned.compactMap(library.technology)
        let rest = profile.technologies.filter { !profile.pinned.contains($0) }.compactMap(library.technology)
        return pinned + rest
    }

    func toggleTechnology(_ id: String) {
        if let i = profile.technologies.firstIndex(of: id) {
            profile.technologies.remove(at: i)
            profile.pinned.removeAll { $0 == id }
        } else {
            profile.technologies.append(id)
        }
    }

    func togglePin(_ id: String) {
        if let i = profile.pinned.firstIndex(of: id) { profile.pinned.remove(at: i) } else { profile.pinned.append(id) }
    }

    func animation(_ animation: Animation? = .snappy(duration: 0.25)) -> Animation? {
        settings.reduceMotion || NSWorkspace.shared.accessibilityDisplayShouldReduceMotion ? nil : animation
    }

    var editorTheme: (ColorScheme) -> String {
        { scheme in
            let t = self.settings.editorTheme
            return t == "auto" ? (scheme == .dark ? "graphite" : "light") : t
        }
    }
}

struct AppAlert: Identifiable {
    let id = UUID()
    let title: String
    let message: String
}

/// Developer launch arguments (e.g. `-DPDataDirectory /tmp/dp -DPProfile python,sql -DPOpen lesson:py-intro`) used to
/// inspect screens against a throwaway data folder. The profile shortcut only works with a custom data directory,
/// so it can never alter real learning data.
@MainActor
enum LaunchOptions {
    static var dataDirectory: URL? {
        UserDefaults.standard.string(forKey: "DPDataDirectory").map { URL(fileURLWithPath: $0, isDirectory: true) }
    }

    static func applyProfile(to model: AppModel) {
        guard dataDirectory != nil, model.needsOnboarding,
              let techs = UserDefaults.standard.string(forKey: "DPProfile") else { return }
        var profile = LearnerProfile()
        profile.technologies = techs.split(separator: ",").map(String.init)
        profile.onboardedAt = Date()
        model.profile = profile
    }

    static func applyNavigation(to model: AppModel) {
        guard let target = UserDefaults.standard.string(forKey: "DPOpen"), let colon = target.firstIndex(of: ":") else { return }
        let kind = target[..<colon], id = String(target[target.index(after: colon)...])
        switch kind {
        case "section":
            let all: [SidebarItem] = SidebarItem.primary
            model.selection = all.first { $0.title.lowercased().hasPrefix(id) } ?? .home
        case "lesson": model.open(.lesson(id))
        case "exercise": model.open(.exercise(id))
        case "course": model.open(.course(id))
        case "technology": model.open(.technology(id))
        case "project": model.open(.project(id))
        default: break
        }
        switch UserDefaults.standard.string(forKey: "DPAction") {
        case "run" where model.selection == .playground:
            model.playground.run()
        case "search":
            model.showSearch = true
        case "check":
            // The exercise view (and its session) appears on the next layout pass.
            Task { @MainActor in
                try? await Task.sleep(for: .seconds(1))
                model.activeExerciseSession?.evaluate()
            }
        case "sql-demo":
            model.sqlPlayground.loadDataset("shop")
            model.sqlPlayground.script = "SELECT p.category, COUNT(*) AS lines, ROUND(SUM(oi.quantity * oi.unit_price), 2) AS revenue\nFROM order_items AS oi\nJOIN products AS p ON p.id = oi.product_id\nGROUP BY p.category\nORDER BY revenue DESC;\n"
            model.sqlPlayground.run()
        case "git-demo":
            for line in ["git init", "echo \"# Demo\" > README.md", "git add .", "git commit -m \"Add README\"",
                         "git switch -c feature", "echo \"search\" > search.txt", "git add .", "git commit -m \"Add search\"",
                         "git switch main", "echo \"v2\" >> README.md", "git commit -am \"Update README\"", "git merge feature", "git log --oneline"] {
                model.gitLab.command = line
                model.gitLab.submit()
            }
        default:
            break
        }
    }
}
