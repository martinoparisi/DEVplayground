import Foundation

/// Answers collected during onboarding. Editable at any time from Settings.
struct LearnerProfile: Codable, Hashable, Sendable {
    enum Experience: String, Codable, CaseIterable, Sendable, Identifiable {
        case none, someTutorials = "some-tutorials", hobbyist, professional
        var id: String { rawValue }
        var title: String {
            switch self {
            case .none: L("I have never programmed")
            case .someTutorials: L("I followed some tutorials")
            case .hobbyist: L("I build small projects")
            case .professional: L("I program for work or study")
            }
        }
    }

    enum Reason: String, Codable, CaseIterable, Sendable, Identifiable {
        case school, personalProjects = "personal-projects", career, curiosity
        var id: String { rawValue }
        var title: String {
            switch self {
            case .school: L("School / university")
            case .personalProjects: L("Personal projects")
            case .career: L("Career development")
            case .curiosity: L("Curiosity")
            }
        }
        var symbol: String {
            switch self {
            case .school: "graduationcap"
            case .personalProjects: "hammer"
            case .career: "briefcase"
            case .curiosity: "sparkle.magnifyingglass"
            }
        }
    }

    enum LearningStyle: String, Codable, CaseIterable, Sendable, Identifiable {
        case reading, handsOn = "hands-on", projects, mixed
        var id: String { rawValue }
        var title: String {
            switch self {
            case .reading: L("Read first, then practice")
            case .handsOn: L("Learn by writing code")
            case .projects: L("Learn by building projects")
            case .mixed: L("A balanced mix")
            }
        }
    }

    var experience: Experience = .none
    var level: Difficulty = .beginner
    var goals: String = ""
    var reasons: Set<Reason> = []
    var style: LearningStyle = .mixed
    var dailyMinutes: Int = 30
    /// Technologies the learner wants to study (sidebar "My Technologies").
    var technologies: [String] = []
    /// Technologies the learner already knows (used for prerequisite hints).
    var knownTechnologies: [String] = []
    var pinned: [String] = []
    var onboardedAt: Date?
}

enum AppearanceMode: String, Codable, CaseIterable, Sendable, Identifiable {
    case system, light, dark
    var id: String { rawValue }
    var title: String { L(rawValue.capitalized) }
}

enum ExecutionMode: String, Codable, CaseIterable, Sendable, Identifiable {
    /// Process confined by a macOS Seatbelt profile (no network, writes only in a throwaway directory).
    case sandboxed
    /// Plain child process with the learner's permissions. Requires explicit consent.
    case host

    var id: String { rawValue }
    var title: String {
        switch self {
        case .sandboxed: L("Sandboxed")
        case .host: L("Host (unrestricted)")
        }
    }
}

struct ExecutionLimits: Codable, Hashable, Sendable {
    var wallSeconds: Double = 10
    var cpuSeconds: Int = 10
    var memoryMB: Int = 512
    var outputKB: Int = 512
    var compileSeconds: Double = 60

    static let `default` = ExecutionLimits()
}

enum DashboardSection: String, Codable, CaseIterable, Sendable, Identifiable {
    case continueLearning, dailyGoal, review, recommended, activeCourses, weakSkills, projects, recentActivity, statistics
    var id: String { rawValue }
    var title: String {
        switch self {
        case .continueLearning: L("Continue learning")
        case .dailyGoal: L("Daily goal & streak")
        case .review: L("Upcoming review")
        case .recommended: L("Recommended next")
        case .activeCourses: L("Active courses")
        case .weakSkills: L("Skills to strengthen")
        case .projects: L("Projects in progress")
        case .recentActivity: L("Recent activity")
        case .statistics: L("Learning statistics")
        }
    }
}

struct AppSettings: Codable, Hashable, Sendable {
    var appearance: AppearanceMode = .system
    var editorFontSize: Double = 13
    var editorTheme: String = "auto"
    var tabSize: Int = 4
    var lineWrapping: Bool = false
    var reduceMotion: Bool = false
    var executionMode: ExecutionMode = .sandboxed
    /// Set when the learner explicitly accepted the risks of host execution.
    var hostExecutionConsentAt: Date?
    var limits: ExecutionLimits = .default
    var dailyReminderEnabled: Bool = false
    var dailyReminderHour: Int = 18
    var dailyReminderMinute: Int = 0
    var dashboardSections: [DashboardSection] = DashboardSection.allCases
    var autosave: Bool = true

    init() {}

    // Tolerant decoding: settings written by an older version keep working when fields are added.
    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        let d = AppSettings()
        appearance = (try? c.decode(AppearanceMode.self, forKey: .appearance)) ?? d.appearance
        editorFontSize = (try? c.decode(Double.self, forKey: .editorFontSize)) ?? d.editorFontSize
        editorTheme = (try? c.decode(String.self, forKey: .editorTheme)) ?? d.editorTheme
        tabSize = (try? c.decode(Int.self, forKey: .tabSize)) ?? d.tabSize
        lineWrapping = (try? c.decode(Bool.self, forKey: .lineWrapping)) ?? d.lineWrapping
        reduceMotion = (try? c.decode(Bool.self, forKey: .reduceMotion)) ?? d.reduceMotion
        executionMode = (try? c.decode(ExecutionMode.self, forKey: .executionMode)) ?? d.executionMode
        hostExecutionConsentAt = try? c.decode(Date.self, forKey: .hostExecutionConsentAt)
        limits = (try? c.decode(ExecutionLimits.self, forKey: .limits)) ?? d.limits
        dailyReminderEnabled = (try? c.decode(Bool.self, forKey: .dailyReminderEnabled)) ?? d.dailyReminderEnabled
        dailyReminderHour = (try? c.decode(Int.self, forKey: .dailyReminderHour)) ?? d.dailyReminderHour
        dailyReminderMinute = (try? c.decode(Int.self, forKey: .dailyReminderMinute)) ?? d.dailyReminderMinute
        dashboardSections = (try? c.decode([DashboardSection].self, forKey: .dashboardSections)) ?? d.dashboardSections
        autosave = (try? c.decode(Bool.self, forKey: .autosave)) ?? d.autosave
    }

    /// Host execution is only honoured when consent was recorded.
    var effectiveExecutionMode: ExecutionMode {
        executionMode == .host && hostExecutionConsentAt != nil ? .host : .sandboxed
    }
}

/// A personal Code Library entry.
struct Snippet: Codable, Hashable, Sendable, Identifiable {
    enum Kind: String, Codable, CaseIterable, Sendable, Identifiable {
        case snippet, note, command, template, example
        var id: String { rawValue }
        var title: String { L(rawValue.capitalized) }
        var symbol: String {
            switch self {
            case .snippet: "curlybraces"
            case .note: "note.text"
            case .command: "terminal"
            case .template: "doc.on.doc"
            case .example: "lightbulb"
            }
        }
    }

    var id: String = UUID().uuidString
    var kind: Kind = .snippet
    var title: String = ""
    var summary: String = ""
    var technologyID: String?
    var language: String = "plaintext"
    var tags: [String] = []
    var code: String = ""
    var favorite: Bool = false
    var createdAt: Date = Date()
    var updatedAt: Date = Date()
}
