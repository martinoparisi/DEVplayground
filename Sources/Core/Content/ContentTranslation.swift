import Foundation

/// Translated text laid over the original (English) content. Code, tests, answers and ids always come
/// from the original files, so a translation can't change what is executed or graded.
///
/// Layout inside a course folder, for language `it`:
/// - `course.it.json` — titles, summaries, lesson objectives, skill names, flashcards (by id);
/// - `lessons/it/<file>.md` — the whole lesson, translated (same quiz ids, code and answers);
/// - `exercises/it/<file>.md` — front matter `id`/`title` and the sections Description, Objective, Explanation, Hints;
/// - `projects/it/<file>.json` — title, summary, objectives, requirements, review.
/// At the content root, `technologies.it.json` maps technology ids to summary, objectives, completion criteria and outline.
enum ContentTranslation {
    struct CourseText: Decodable {
        var title: String?
        var summary: String?
        var modules: [String: ModuleText]?
        var lessons: [String: LessonText]?
        var skills: [String: String]?
        var flashcards: [String: CardText]?

        struct ModuleText: Decodable { var title: String?; var summary: String? }
        struct LessonText: Decodable { var title: String?; var objectives: [String]? }
        struct CardText: Decodable { var front: String; var back: String }
    }

    struct ProjectText: Decodable {
        var title: String?
        var summary: String?
        var objectives: [String]?
        var requirements: [String]?
        var review: [String]?
    }

    struct TechnologyText: Decodable {
        var name: String?
        var summary: String?
        var objectives: [String]?
        var completionCriteria: [String]?
        var outline: [OutlineModule]?
    }

    struct ExerciseText {
        var id: String
        var title: String?
        var description: String?
        var objective: String?
        var explanation: String?
        var hints: [String]?
        /// Test names in the order of the original tests.
        var testNames: [String]?
    }

    /// Applies `text` to `course`; returns the ids that don't exist in the course.
    static func apply(_ text: CourseText, to course: inout Course) -> [String] {
        var unknown: [String] = []
        if let t = text.title { course.title = t }
        if let s = text.summary { course.summary = s }
        let moduleIDs = Set(course.modules.map(\.id)), lessonIDs = Set(course.lessons.map(\.id))
        unknown += (text.modules ?? [:]).keys.filter { !moduleIDs.contains($0) }
        unknown += (text.lessons ?? [:]).keys.filter { !lessonIDs.contains($0) }
        for m in course.modules.indices {
            if let mt = text.modules?[course.modules[m].id] {
                if let t = mt.title { course.modules[m].title = t }
                if let s = mt.summary { course.modules[m].summary = s }
            }
            for l in course.modules[m].lessons.indices {
                guard let lt = text.lessons?[course.modules[m].lessons[l].id] else { continue }
                if let t = lt.title { course.modules[m].lessons[l].title = t }
                if let o = lt.objectives { course.modules[m].lessons[l].objectives = o }
            }
        }
        let skillIDs = Set(course.skills.map(\.id)), cardIDs = Set(course.flashcards.map(\.id))
        unknown += (text.skills ?? [:]).keys.filter { !skillIDs.contains($0) }
        unknown += (text.flashcards ?? [:]).keys.filter { !cardIDs.contains($0) }
        for i in course.skills.indices { if let n = text.skills?[course.skills[i].id] { course.skills[i].name = n } }
        for i in course.flashcards.indices {
            if let c = text.flashcards?[course.flashcards[i].id] {
                course.flashcards[i].front = c.front
                course.flashcards[i].back = c.back
            }
        }
        return unknown.sorted()
    }

    static func apply(_ text: ProjectText, to project: inout GuidedProject) {
        if let t = text.title { project.title = t }
        if let s = text.summary { project.summary = s }
        if let o = text.objectives { project.objectives = o }
        if let r = text.requirements { project.requirements = r }
        if let r = text.review { project.review = r }
    }

    static func apply(_ text: TechnologyText, to technology: inout Technology) {
        if let n = text.name { technology.name = n }
        if let s = text.summary { technology.summary = s }
        if let o = text.objectives { technology.objectives = o }
        if let c = text.completionCriteria { technology.completionCriteria = c }
        if let o = text.outline { technology.outline = o }
    }

    static func apply(_ text: ExerciseText, to exercise: inout Exercise) {
        if let t = text.title { exercise.title = t }
        if let d = text.description { exercise.description = d }
        if let o = text.objective { exercise.objective = o }
        if let e = text.explanation { exercise.explanation = e }
        if let h = text.hints { exercise.hints = h }
        if let names = text.testNames, names.count == exercise.tests.count {
            for i in exercise.tests.indices { exercise.tests[i].name = names[i] }
        }
    }

    /// Parses an exercise translation: front matter with `id` (required) and `title`, then `## Description`,
    /// `## Objective`, `## Explanation`, `## Hints` and `## Test names` (lists, in the original order). Missing sections keep the original.
    static func parseExercise(_ source: String, fileName: String) throws -> ExerciseText {
        let lines = source.replacingOccurrences(of: "\r\n", with: "\n").components(separatedBy: "\n")
        guard lines.first == "---", let end = lines.dropFirst().firstIndex(of: "---") else {
            throw ContentParseError(file: fileName, line: 1, message: "Missing front matter")
        }
        var meta: [String: String] = [:]
        for l in lines[1..<end] {
            guard let colon = l.firstIndex(of: ":") else { continue }
            var value = l[l.index(after: colon)...].trimmingCharacters(in: .whitespaces)
            if value.count >= 2, value.hasPrefix("\""), value.hasSuffix("\"") { value = String(value.dropFirst().dropLast()) }
            meta[l[..<colon].trimmingCharacters(in: .whitespaces)] = value
        }
        guard let id = meta["id"], !id.isEmpty else { throw ContentParseError(file: fileName, line: 1, message: "Missing id") }
        var sections: [String: [String]] = [:]
        var current: String?
        var inFence = false
        for l in lines[(end + 1)...] {
            if l.trimmingCharacters(in: .whitespaces).hasPrefix("```") { inFence.toggle() }
            if !inFence, l.hasPrefix("## ") {
                current = l.dropFirst(3).trimmingCharacters(in: .whitespaces).lowercased()
                sections[current!] = []
            } else if let c = current {
                sections[c, default: []].append(l)
            }
        }
        func text(_ name: String) -> String? {
            sections[name].map { $0.joined(separator: "\n").trimmingCharacters(in: .whitespacesAndNewlines) }
        }
        let hints = sections["hints"].map(ExerciseParser.listItems)
        return ExerciseText(id: id, title: meta["title"], description: text("description"), objective: text("objective"),
                            explanation: text("explanation"), hints: hints, testNames: sections["test names"].map(ExerciseParser.listItems))
    }
}
