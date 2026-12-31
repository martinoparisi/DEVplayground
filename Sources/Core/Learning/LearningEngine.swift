import Foundation

// MARK: - Spaced repetition (SM-2 variant)

enum ReviewGrade: String, Sendable, CaseIterable, Identifiable {
    case again, hard, good, easy
    var id: String { rawValue }
    var title: String { L(rawValue.capitalized) }
}

struct ReviewState: Sendable, Hashable {
    var ease: Double = 2.5
    var intervalDays: Double = 0
    var repetitions: Int = 0
    var lapses: Int = 0
    var due: Date = Date()
}

enum SpacedRepetition {
    static let minimumEase = 1.3

    static func next(_ s: ReviewState, grade: ReviewGrade, now: Date = Date()) -> ReviewState {
        var n = s
        switch grade {
        case .again:
            n.repetitions = 0
            n.lapses += 1
            n.intervalDays = 0
            n.ease = max(minimumEase, s.ease - 0.2)
            n.due = now.addingTimeInterval(10 * 60)
            return n
        case .hard:
            n.intervalDays = s.repetitions == 0 ? 1 : max(1, s.intervalDays * 1.2)
            n.ease = max(minimumEase, s.ease - 0.15)
        case .good:
            n.intervalDays = s.repetitions == 0 ? 1 : s.repetitions == 1 ? 3 : (s.intervalDays * s.ease).rounded()
        case .easy:
            n.intervalDays = s.repetitions == 0 ? 3 : (s.intervalDays * s.ease * 1.3).rounded()
            n.ease = s.ease + 0.15
        }
        n.repetitions += 1
        n.due = now.addingTimeInterval(n.intervalDays * 86_400)
        return n
    }
}

// MARK: - Mastery

enum MasteryLevel: Int, Sendable, Comparable, CaseIterable {
    case notStarted, introduced, practicing, proficient, mastered

    static func < (a: MasteryLevel, b: MasteryLevel) -> Bool { a.rawValue < b.rawValue }

    var title: String {
        switch self {
        case .notStarted: L("Not started")
        case .introduced: L("Introduced")
        case .practicing: L("Practicing")
        case .proficient: L("Proficient")
        case .mastered: L("Mastered")
        }
    }
}

struct Evidence: Sendable, Hashable {
    var done = 0
    var total = 0
    var ratio: Double? { total == 0 ? nil : Double(done) / Double(total) }
}

struct SkillScore: Sendable, Hashable, Identifiable {
    var id: String { skill.id }
    let skill: Skill
    let courseID: String
    let technologyID: String
    let score: Double
    let level: MasteryLevel
    let lessons: Evidence
    let questions: Evidence
    let exercises: Evidence
    var hasActivity: Bool { lessons.done + questions.done + exercises.done > 0 || questionsAttempted > 0 || exercisesAttempted > 0 }
    let questionsAttempted: Int
    let exercisesAttempted: Int
}

/// Skill scores derive only from completed activities:
/// lessons completed (20%), latest knowledge-check answers correct (35%), exercises passed (45%).
/// Components with no items for a skill are dropped and the remaining weights renormalized.
enum MasteryCalculator {
    static let weights = (lessons: 0.20, questions: 0.35, exercises: 0.45)

    static func scores(for course: Course, library: ContentLibrary, progress: ProgressSnapshot) -> [SkillScore] {
        course.skills.map { skill in
            let lessonRefs = course.lessons.filter { $0.skills.contains(skill.id) }
            var lessons = Evidence(done: lessonRefs.filter { progress.isCompleted($0.id) }.count, total: lessonRefs.count)

            let questions = course.lessons.flatMap { ref in
                (library.lesson(ref.id)?.questions ?? []).filter { q in
                    q.skills.isEmpty ? ref.skills.contains(skill.id) : q.skills.contains(skill.id)
                }
            }
            let answered = questions.filter { progress.latestAnswers[$0.id] != nil }
            let questionEvidence = Evidence(done: questions.filter { progress.latestAnswers[$0.id] == true }.count, total: questions.count)

            let exercises = library.exercises(inCourse: course.id).filter { $0.skills.contains(skill.id) }
            let exerciseEvidence = Evidence(done: exercises.filter { progress.passedExercises.contains($0.id) }.count, total: exercises.count)
            let attempted = exercises.filter { progress.attemptedExercises.contains($0.id) }.count

            if lessons.total == 0 && questionEvidence.total == 0 && exerciseEvidence.total == 0 { lessons = Evidence() }
            let parts: [(Double, Double?)] = [
                (weights.lessons, lessons.ratio), (weights.questions, questionEvidence.ratio), (weights.exercises, exerciseEvidence.ratio),
            ]
            let present = parts.compactMap { w, r in r.map { (w, $0) } }
            let weightSum = present.reduce(0) { $0 + $1.0 }
            let score = weightSum == 0 ? 0 : present.reduce(0) { $0 + $1.0 * $1.1 } / weightSum
            let active = lessons.done + answered.count + attempted > 0
            return SkillScore(skill: skill, courseID: course.id, technologyID: course.technology, score: score,
                              level: level(score: score, active: active), lessons: lessons, questions: questionEvidence,
                              exercises: exerciseEvidence, questionsAttempted: answered.count, exercisesAttempted: attempted)
        }
    }

    static func level(score: Double, active: Bool) -> MasteryLevel {
        guard active else { return .notStarted }
        switch score {
        case ..<0.35: return .introduced
        case ..<0.65: return .practicing
        case ..<0.9: return .proficient
        default: return .mastered
        }
    }

    /// Technology mastery: average of its skill scores (0 when nothing is authored yet).
    static func technologyScore(_ technologyID: String, library: ContentLibrary, progress: ProgressSnapshot) -> Double {
        let all = library.courses(for: technologyID).flatMap { scores(for: $0, library: library, progress: progress) }
        guard !all.isEmpty else { return 0 }
        return all.reduce(0) { $0 + $1.score } / Double(all.count)
    }

    /// Skills with real activity and a low score, weakest first.
    static func weakSkills(library: ContentLibrary, progress: ProgressSnapshot, technologies: [String]) -> [SkillScore] {
        technologies.flatMap { library.courses(for: $0) }
            .flatMap { scores(for: $0, library: library, progress: progress) }
            .filter { ($0.questionsAttempted > 0 || $0.exercisesAttempted > 0) && $0.score < 0.5 }
            .sorted { $0.score < $1.score }
    }
}

// MARK: - Streaks

enum StreakCalculator {
    /// Consecutive active days ending today (or yesterday, so the streak survives until the day ends).
    static func current(activeDays: Set<String>, today: Date = Date(), calendar: Calendar = .current) -> Int {
        var day = calendar.startOfDay(for: today)
        if !activeDays.contains(DayKey.string(day, calendar: calendar)) {
            day = calendar.date(byAdding: .day, value: -1, to: day)!
        }
        var count = 0
        while activeDays.contains(DayKey.string(day, calendar: calendar)) {
            count += 1
            day = calendar.date(byAdding: .day, value: -1, to: day)!
        }
        return count
    }

    static func longest(activeDays: Set<String>, calendar: Calendar = .current) -> Int {
        let dates = activeDays.compactMap { DayKey.date($0, calendar: calendar) }.sorted()
        var best = 0, run = 0
        var previous: Date?
        for d in dates {
            if let p = previous, calendar.dateComponents([.day], from: p, to: d).day == 1 { run += 1 } else { run = 1 }
            best = max(best, run)
            previous = d
        }
        return best
    }
}

// MARK: - Recommendations

enum Recommender {
    /// Next lesson to study: continue the most recently active course, otherwise start the first
    /// unfinished course of the learner's technologies (in the order they chose them).
    static func nextLesson(library: ContentLibrary, progress: ProgressSnapshot, technologies: [String], recentCourseIDs: [String]) -> Lesson? {
        for courseID in recentCourseIDs {
            if let course = library.course(courseID), let lesson = firstIncomplete(course, library: library, progress: progress) {
                return lesson
            }
        }
        for tech in technologies {
            for course in library.courses(for: tech).sorted(by: { $0.level < $1.level }) {
                if let lesson = firstIncomplete(course, library: library, progress: progress) { return lesson }
            }
        }
        return nil
    }

    static func firstIncomplete(_ course: Course, library: ContentLibrary, progress: ProgressSnapshot) -> Lesson? {
        course.lessons.first { !progress.isCompleted($0.id) }.flatMap { library.lesson($0.id) }
    }

    static func courseProgress(_ course: Course, progress: ProgressSnapshot) -> Evidence {
        Evidence(done: course.lessons.filter { progress.isCompleted($0.id) }.count, total: course.lessons.count)
    }
}
