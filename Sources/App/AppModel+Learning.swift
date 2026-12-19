import Foundation

/// Learning actions: every write goes to the database first, then derived state is refreshed.
extension AppModel {
    func lessonOpened(_ lesson: Lesson) {
        guard progress.lessons[lesson.id] == nil else { return }
        do {
            try database.startLesson(lesson.id, courseID: lesson.courseID)
            try database.log(.lessonStarted, refID: lesson.id, technologyID: lesson.technologyID, title: lesson.title)
            refreshProgress()
        } catch { report(error) }
    }

    func completeLesson(_ lesson: Lesson) {
        guard !progress.isCompleted(lesson.id) else { return }
        do {
            try database.completeLesson(lesson.id, courseID: lesson.courseID)
            try database.log(.lessonCompleted, refID: lesson.id, technologyID: lesson.technologyID, title: lesson.title)
            // Flashcards for this lesson enter the review queue.
            for card in library.course(lesson.courseID)?.flashcards.filter({ $0.lesson == lesson.id }) ?? [] where database.reviewItem(kind: .flashcard, refID: card.id) == nil {
                try database.upsert(ReviewItem(kind: .flashcard, refID: card.id, state: ReviewState(due: Date())))
            }
            refreshProgress()
        } catch { report(error) }
    }

    /// Records a knowledge-check answer. Wrong answers are scheduled for spaced review.
    func recordAnswer(_ question: Question, correct: Bool, answer: String, context: String = "lesson") {
        do {
            try database.recordAnswer(questionID: question.id, lessonID: question.lessonID, correct: correct, answer: answer, context: context)
            if !correct {
                let existing = database.reviewItem(kind: .question, refID: question.id)
                let state = existing.map { SpacedRepetition.next($0.state, grade: .again) } ?? ReviewState(due: Date())
                try database.upsert(ReviewItem(kind: .question, refID: question.id, state: state, lastReviewedAt: existing?.lastReviewedAt))
            }
            refreshProgress()
        } catch { report(error) }
    }

    func recordEvaluation(_ report: EvaluationReport, exercise: Exercise, files: [SourceFile], hintsUsed: Int, solutionViewed: Bool) {
        let wasPassed = progress.passedExercises.contains(exercise.id)
        do {
            try database.recordExerciseAttempt(
                exerciseID: exercise.id, passed: report.passed, score: report.score, testsPassed: report.passedCount,
                testsTotal: report.total, hintsUsed: hintsUsed, solutionViewed: solutionViewed,
                code: files.map { "// \($0.name)\n\($0.contents)" }.joined(separator: "\n\n")
            )
            if report.passed && !wasPassed {
                try database.log(exercise.projectID == nil ? .exercisePassed : .projectMilestone, refID: exercise.id,
                                 technologyID: exercise.technologyID, title: exercise.title)
                // Solved with heavy help → practise it again in a few days.
                if solutionViewed || hintsUsed >= 2 {
                    try database.upsert(ReviewItem(kind: .exercise, refID: exercise.id,
                                                   state: ReviewState(intervalDays: 3, due: Date().addingTimeInterval(3 * 86_400))))
                }
            } else if !report.passed && !wasPassed {
                try database.log(.exerciseAttempted, refID: exercise.id, technologyID: exercise.technologyID, title: exercise.title)
            }
            refreshProgress()
        } catch { self.report(error) }
    }

    func grade(_ item: ReviewItem, _ grade: ReviewGrade) {
        var updated = item
        updated.state = SpacedRepetition.next(item.state, grade: grade)
        updated.lastReviewedAt = Date()
        do {
            try database.upsert(updated)
            try database.logReview(updated, grade: grade)
            refreshProgress()
        } catch { report(error) }
    }

    func technologyName(_ id: String?) -> String {
        id.flatMap { library.technology($0)?.name } ?? ""
    }

    /// Courses with at least one started lesson, most recent first.
    var activeCourses: [Course] {
        var seen = Set<String>()
        var result: [Course] = []
        for entry in recentActivity {
            guard let lesson = library.lesson(entry.refID), let course = library.course(lesson.courseID), seen.insert(course.id).inserted else { continue }
            result.append(course)
        }
        for course in library.courses where !seen.contains(course.id) && course.lessons.contains(where: { progress.lessons[$0.id] != nil }) {
            result.append(course)
        }
        return result
    }

    var recommendedLesson: Lesson? {
        Recommender.nextLesson(library: library, progress: progress, technologies: profile.technologies,
                               recentCourseIDs: activeCourses.map(\.id))
    }

    var activeDays: Set<String> { (try? database.activeDays()) ?? [] }
    var currentStreak: Int { StreakCalculator.current(activeDays: activeDays) }

    var minutesToday: Int {
        let seconds = (try? database.studySecondsByDay()[DayKey.string(Date())]) ?? 0
        return Int((seconds + studyTimer.unsavedSeconds) / 60)
    }
}
