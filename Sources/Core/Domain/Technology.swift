import Foundation

enum TechnologyCategory: String, Codable, CaseIterable, Sendable, Identifiable {
    case language
    case web
    case backend
    case appDevelopment = "app-development"
    case database
    case dataAI = "data-ai"
    case tooling

    var id: String { rawValue }

    var title: String {
        switch self {
        case .language: L("Programming Languages")
        case .web: L("Web")
        case .backend: L("Backend Frameworks")
        case .appDevelopment: L("Application Development")
        case .database: L("Databases")
        case .dataAI: L("Data Science & AI")
        case .tooling: L("Developer Tools & Infrastructure")
        }
    }

    var symbol: String {
        switch self {
        case .language: "chevron.left.forwardslash.chevron.right"
        case .web: "globe"
        case .backend: "server.rack"
        case .appDevelopment: "macwindow"
        case .database: "cylinder.split.1x2"
        case .dataAI: "function"
        case .tooling: "wrench.and.screwdriver"
        }
    }
}

enum Difficulty: String, Codable, CaseIterable, Sendable, Comparable, Identifiable {
    case beginner, intermediate, advanced, expert

    var id: String { rawValue }
    var title: String { L(rawValue.capitalized) }
    private var rank: Int { Self.allCases.firstIndex(of: self)! }
    static func < (lhs: Difficulty, rhs: Difficulty) -> Bool { lhs.rank < rhs.rank }
}

/// Honest authoring state of a piece of content, shown in the UI.
enum ContentStatus: String, Codable, Sendable {
    case complete
    case inProgress = "in-progress"
    case outline

    var title: String {
        switch self {
        case .complete: L("Complete")
        case .inProgress: L("In progress")
        case .outline: L("Outline only")
        }
    }
}

struct ResourceLink: Codable, Hashable, Sendable {
    let title: String
    let url: URL
}

struct OutlineModule: Codable, Hashable, Sendable {
    var title: String
    var topics: [String]
}

struct Technology: Codable, Identifiable, Hashable, Sendable {
    let id: String
    var name: String
    let category: TechnologyCategory
    var summary: String
    let difficulty: Difficulty
    let prerequisites: [String]
    let related: [String]
    var objectives: [String]
    let estimatedHours: Int
    /// Runtime IDs (see `RuntimeCatalog`) able to execute code for this technology.
    let runtimes: [String]
    let exerciseKinds: [ExerciseKind]
    let resources: [ResourceLink]
    var completionCriteria: [String]
    /// Planned curriculum. Shown when no course is authored yet, and as a roadmap otherwise.
    var outline: [OutlineModule]
    let symbol: String

    enum CodingKeys: String, CodingKey {
        case id, name, category, summary, difficulty, prerequisites, related, objectives
        case estimatedHours, runtimes, exerciseKinds, resources, completionCriteria, outline, symbol
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        id = try c.decode(String.self, forKey: .id)
        name = try c.decode(String.self, forKey: .name)
        category = try c.decode(TechnologyCategory.self, forKey: .category)
        summary = try c.decode(String.self, forKey: .summary)
        difficulty = try c.decodeIfPresent(Difficulty.self, forKey: .difficulty) ?? .beginner
        prerequisites = try c.decodeIfPresent([String].self, forKey: .prerequisites) ?? []
        related = try c.decodeIfPresent([String].self, forKey: .related) ?? []
        objectives = try c.decodeIfPresent([String].self, forKey: .objectives) ?? []
        estimatedHours = try c.decodeIfPresent(Int.self, forKey: .estimatedHours) ?? 0
        runtimes = try c.decodeIfPresent([String].self, forKey: .runtimes) ?? []
        exerciseKinds = try c.decodeIfPresent([ExerciseKind].self, forKey: .exerciseKinds) ?? []
        resources = try c.decodeIfPresent([ResourceLink].self, forKey: .resources) ?? []
        completionCriteria = try c.decodeIfPresent([String].self, forKey: .completionCriteria) ?? []
        outline = try c.decodeIfPresent([OutlineModule].self, forKey: .outline) ?? []
        symbol = try c.decodeIfPresent(String.self, forKey: .symbol) ?? "curlybraces"
    }
}
