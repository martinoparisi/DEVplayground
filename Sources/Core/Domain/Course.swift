import Foundation

/// A measurable skill inside a course. Lessons, questions and exercises are tagged with skill IDs;
/// mastery is computed from the activities attached to each skill.
struct Skill: Codable, Hashable, Sendable, Identifiable {
    let id: String
    var name: String
}

struct Flashcard: Codable, Hashable, Sendable, Identifiable {
    let id: String
    /// The card enters the review queue once this lesson is completed.
    let lesson: String
    var front: String
    var back: String
}

struct LessonRef: Codable, Hashable, Sendable, Identifiable {
    let id: String
    var title: String
    let file: String
    let minutes: Int
    var objectives: [String]
    let skills: [String]

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        id = try c.decode(String.self, forKey: .id)
        title = try c.decode(String.self, forKey: .title)
        file = try c.decode(String.self, forKey: .file)
        minutes = try c.decodeIfPresent(Int.self, forKey: .minutes) ?? 10
        objectives = try c.decodeIfPresent([String].self, forKey: .objectives) ?? []
        skills = try c.decodeIfPresent([String].self, forKey: .skills) ?? []
    }

    private enum CodingKeys: String, CodingKey { case id, title, file, minutes, objectives, skills }
}

struct CourseModule: Codable, Hashable, Sendable, Identifiable {
    let id: String
    var title: String
    var summary: String
    var lessons: [LessonRef]

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        id = try c.decode(String.self, forKey: .id)
        title = try c.decode(String.self, forKey: .title)
        summary = try c.decodeIfPresent(String.self, forKey: .summary) ?? ""
        lessons = try c.decodeIfPresent([LessonRef].self, forKey: .lessons) ?? []
    }

    private enum CodingKeys: String, CodingKey { case id, title, summary, lessons }
}

struct Course: Codable, Hashable, Sendable, Identifiable {
    let id: String
    let technology: String
    var title: String
    var summary: String
    let level: Difficulty
    let status: ContentStatus
    var skills: [Skill]
    var modules: [CourseModule]
    var flashcards: [Flashcard]
    /// Directory the course was loaded from (lesson and exercise files are relative to it).
    var directory: URL?

    var lessons: [LessonRef] { modules.flatMap(\.lessons) }
    var estimatedMinutes: Int { lessons.reduce(0) { $0 + $1.minutes } }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        id = try c.decode(String.self, forKey: .id)
        technology = try c.decode(String.self, forKey: .technology)
        title = try c.decode(String.self, forKey: .title)
        summary = try c.decodeIfPresent(String.self, forKey: .summary) ?? ""
        level = try c.decodeIfPresent(Difficulty.self, forKey: .level) ?? .beginner
        status = try c.decodeIfPresent(ContentStatus.self, forKey: .status) ?? .inProgress
        skills = try c.decodeIfPresent([Skill].self, forKey: .skills) ?? []
        modules = try c.decodeIfPresent([CourseModule].self, forKey: .modules) ?? []
        flashcards = try c.decodeIfPresent([Flashcard].self, forKey: .flashcards) ?? []
        directory = nil
    }

    private enum CodingKeys: String, CodingKey {
        case id, technology, title, summary, level, status, skills, modules, flashcards
    }
}

/// A guided, multi-milestone project. Each milestone is an exercise; code carries over between milestones.
struct GuidedProject: Codable, Hashable, Sendable, Identifiable {
    let id: String
    var title: String
    let technology: String
    let level: Difficulty
    var summary: String
    var objectives: [String]
    var requirements: [String]
    let milestones: [String]
    var review: [String]
    let skills: [String]

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        id = try c.decode(String.self, forKey: .id)
        title = try c.decode(String.self, forKey: .title)
        technology = try c.decode(String.self, forKey: .technology)
        level = try c.decodeIfPresent(Difficulty.self, forKey: .level) ?? .beginner
        summary = try c.decodeIfPresent(String.self, forKey: .summary) ?? ""
        objectives = try c.decodeIfPresent([String].self, forKey: .objectives) ?? []
        requirements = try c.decodeIfPresent([String].self, forKey: .requirements) ?? []
        milestones = try c.decodeIfPresent([String].self, forKey: .milestones) ?? []
        review = try c.decodeIfPresent([String].self, forKey: .review) ?? []
        skills = try c.decodeIfPresent([String].self, forKey: .skills) ?? []
    }

    private enum CodingKeys: String, CodingKey {
        case id, title, technology, level, summary, objectives, requirements, milestones, review, skills
    }
}
