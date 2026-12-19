import Foundation

struct ContentIssue: Hashable, Sendable, Identifiable {
    enum Severity: String, Sendable { case error, warning }
    let severity: Severity
    let location: String
    let message: String
    var id: String { "\(severity.rawValue)|\(location)|\(message)" }
}

/// A folder containing `technologies.json` and/or `courses/<course>/…`. The app bundle ships one;
/// extra packs live in `~/Library/Application Support/Dev Playground/ContentPacks/<pack>/`.
struct ContentSource: Sendable, Hashable {
    let url: URL
    let name: String
    let isBuiltIn: Bool
}

/// Immutable, fully parsed and validated content.
struct ContentLibrary: Sendable {
    private(set) var technologies: [Technology] = []
    private(set) var courses: [Course] = []
    private(set) var lessons: [String: Lesson] = [:]
    private(set) var exerciseList: [Exercise] = []
    private(set) var projects: [GuidedProject] = []
    private(set) var issues: [ContentIssue] = []
    private(set) var sources: [ContentSource] = []
    private var exerciseIndex: [String: Exercise] = [:]
    private var technologyIndex: [String: Technology] = [:]
    private var questionIndex: [String: Question] = [:]
    private var flashcardIndex: [String: Flashcard] = [:]
    private var lessonOrder: [String] = []

    static let empty = ContentLibrary()

    init() {}

    init(technologies: [Technology], courses: [Course], lessons: [Lesson], exercises: [Exercise],
         projects: [GuidedProject], issues: [ContentIssue], sources: [ContentSource]) {
        self.technologies = technologies
        self.courses = courses
        self.lessons = Dictionary(lessons.map { ($0.id, $0) }, uniquingKeysWith: { a, _ in a })
        self.exerciseList = exercises
        self.projects = projects
        self.issues = issues
        self.sources = sources
        exerciseIndex = Dictionary(exercises.map { ($0.id, $0) }, uniquingKeysWith: { a, _ in a })
        technologyIndex = Dictionary(technologies.map { ($0.id, $0) }, uniquingKeysWith: { a, _ in a })
        questionIndex = Dictionary(lessons.flatMap(\.questions).map { ($0.id, $0) }, uniquingKeysWith: { a, _ in a })
        flashcardIndex = Dictionary(courses.flatMap(\.flashcards).map { ($0.id, $0) }, uniquingKeysWith: { a, _ in a })
        lessonOrder = courses.flatMap { $0.lessons.map(\.id) }
    }

    func technology(_ id: String) -> Technology? { technologyIndex[id] }
    func course(_ id: String) -> Course? { courses.first { $0.id == id } }
    func lesson(_ id: String) -> Lesson? { lessons[id] }
    func exercise(_ id: String) -> Exercise? { exerciseIndex[id] }
    func project(_ id: String) -> GuidedProject? { projects.first { $0.id == id } }
    func question(_ id: String) -> Question? { questionIndex[id] }
    func flashcard(_ id: String) -> Flashcard? { flashcardIndex[id] }

    func courses(for technologyID: String) -> [Course] {
        courses.filter { $0.technology == technologyID }
    }

    func exercises(inCourse courseID: String) -> [Exercise] {
        exerciseList.filter { $0.courseID == courseID && $0.projectID == nil }
    }

    func exercises(for technologyID: String) -> [Exercise] {
        exerciseList.filter { $0.technologyID == technologyID && $0.projectID == nil }
    }

    func projects(for technologyID: String) -> [GuidedProject] {
        projects.filter { $0.technology == technologyID }
    }

    var allQuestions: [Question] { Array(questionIndex.values) }

    func course(containing lessonID: String) -> Course? {
        guard let lesson = lessons[lessonID] else { return nil }
        return course(lesson.courseID)
    }

    func module(containing lessonID: String) -> CourseModule? {
        guard let lesson = lessons[lessonID] else { return nil }
        return course(lesson.courseID)?.modules.first { $0.id == lesson.moduleID }
    }

    /// The following lesson in the same course, if any.
    func nextLesson(after lessonID: String) -> Lesson? {
        guard let course = course(containing: lessonID) else { return nil }
        let ids = course.lessons.map(\.id)
        guard let i = ids.firstIndex(of: lessonID), i + 1 < ids.count else { return nil }
        return lessons[ids[i + 1]]
    }

    func previousLesson(before lessonID: String) -> Lesson? {
        guard let course = course(containing: lessonID) else { return nil }
        let ids = course.lessons.map(\.id)
        guard let i = ids.firstIndex(of: lessonID), i > 0 else { return nil }
        return lessons[ids[i - 1]]
    }

    func skill(_ id: String) -> Skill? {
        for c in courses { if let s = c.skills.first(where: { $0.id == id }) { return s } }
        return nil
    }

    /// Technologies whose prerequisites include `id` (used for "what comes next").
    func dependents(of id: String) -> [Technology] {
        technologies.filter { $0.prerequisites.contains(id) }
    }

    func status(of technology: Technology) -> ContentStatus {
        let cs = courses(for: technology.id)
        if cs.isEmpty { return .outline }
        return cs.allSatisfy { $0.status == .complete } ? .complete : .inProgress
    }
}
