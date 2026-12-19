import Foundation

/// Loads content packs from disk, parses lessons and exercises, and validates cross-references.
enum ContentLoader {
    /// `language`: when set (e.g. `"it"`), translations found next to the original files are applied
    /// (see `ContentTranslation`); anything without a translation stays in English.
    static func load(sources: [ContentSource], language: String? = nil) -> ContentLibrary {
        var technologies: [Technology] = []
        var courses: [Course] = []
        var lessons: [Lesson] = []
        var exercises: [Exercise] = []
        var projects: [GuidedProject] = []
        var issues: [ContentIssue] = []
        let fm = FileManager.default
        let decoder = JSONDecoder()

        func report(_ location: String, _ message: String) {
            issues.append(ContentIssue(severity: .error, location: location, message: message))
        }

        for source in sources {
            let techURL = source.url.appendingPathComponent("technologies.json")
            if fm.fileExists(atPath: techURL.path) {
                do {
                    var loaded = try decoder.decode([Technology].self, from: Data(contentsOf: techURL))
                    let overlayURL = source.url.appendingPathComponent("technologies.\(language ?? "").json")
                    if let language, fm.fileExists(atPath: overlayURL.path) {
                        do {
                            let texts = try decoder.decode([String: ContentTranslation.TechnologyText].self, from: Data(contentsOf: overlayURL))
                            for i in loaded.indices { if let t = texts[loaded[i].id] { ContentTranslation.apply(t, to: &loaded[i]) } }
                            for id in texts.keys where !loaded.contains(where: { $0.id == id }) {
                                report("\(source.name)/technologies.\(language).json", "Unknown technology '\(id)'")
                            }
                        } catch { report("\(source.name)/technologies.\(language).json", describe(error)) }
                    }
                    technologies += loaded
                } catch {
                    report("\(source.name)/technologies.json", describe(error))
                }
            }

            let coursesURL = source.url.appendingPathComponent("courses", isDirectory: true)
            let courseDirs = ((try? fm.contentsOfDirectory(at: coursesURL, includingPropertiesForKeys: nil)) ?? [])
                .filter { $0.hasDirectoryPath }.sorted { $0.lastPathComponent < $1.lastPathComponent }

            for dir in courseDirs {
                let label = "\(source.name)/courses/\(dir.lastPathComponent)"
                var course: Course
                do {
                    course = try decoder.decode(Course.self, from: Data(contentsOf: dir.appendingPathComponent("course.json")))
                } catch {
                    report("\(label)/course.json", describe(error)); continue
                }
                course.directory = dir
                if let language {
                    let overlayURL = dir.appendingPathComponent("course.\(language).json")
                    if fm.fileExists(atPath: overlayURL.path) {
                        do {
                            let text = try decoder.decode(ContentTranslation.CourseText.self, from: Data(contentsOf: overlayURL))
                            for id in ContentTranslation.apply(text, to: &course) {
                                report("\(label)/course.\(language).json", "Unknown id '\(id)'")
                            }
                        } catch { report("\(label)/course.\(language).json", describe(error)) }
                    }
                }
                courses.append(course)

                for module in course.modules {
                    for ref in module.lessons {
                        var fileURL = dir.appendingPathComponent(ref.file)
                        if let language {
                            let translated = fileURL.deletingLastPathComponent().appendingPathComponent(language)
                                .appendingPathComponent(fileURL.lastPathComponent)
                            if fm.fileExists(atPath: translated.path) { fileURL = translated }
                        }
                        guard let text = try? String(contentsOf: fileURL, encoding: .utf8) else {
                            report("\(label)/\(ref.file)", "Lesson file not found for lesson '\(ref.id)'"); continue
                        }
                        var parser = MarkdownParser(fileName: "\(label)/\(ref.file)", lessonID: ref.id) {
                            RuntimeCatalog.runtimeID(forLanguage: $0) != nil
                        }
                        do {
                            let blocks = try parser.parse(text)
                            lessons.append(Lesson(ref: ref, courseID: course.id, moduleID: module.id, technologyID: course.technology, blocks: blocks))
                        } catch {
                            report("\(label)/\(ref.file)", describe(error))
                        }
                    }
                }

                for file in markdownFiles(in: dir.appendingPathComponent("exercises")) {
                    do {
                        let text = try String(contentsOf: file, encoding: .utf8)
                        var exercise = try ExerciseParser.parse(text, fileName: "\(label)/exercises/\(file.lastPathComponent)",
                                                                technologyID: course.technology, courseID: course.id)
                        if let language {
                            let translated = file.deletingLastPathComponent().appendingPathComponent(language).appendingPathComponent(file.lastPathComponent)
                            if fm.fileExists(atPath: translated.path) {
                                let name = "\(label)/exercises/\(language)/\(file.lastPathComponent)"
                                let overlay = try ContentTranslation.parseExercise(String(contentsOf: translated, encoding: .utf8), fileName: name)
                                if let names = overlay.testNames, names.count != exercise.tests.count {
                                    report(name, "\(names.count) test names for \(exercise.tests.count) tests")
                                }
                                if overlay.id == exercise.id { ContentTranslation.apply(overlay, to: &exercise) }
                                else { report(name, "Translation id '\(overlay.id)' doesn't match '\(exercise.id)'") }
                            }
                        }
                        exercises.append(exercise)
                    } catch {
                        report("\(label)/exercises/\(file.lastPathComponent)", describe(error))
                    }
                }

                let projectsDir = dir.appendingPathComponent("projects")
                for file in ((try? fm.contentsOfDirectory(at: projectsDir, includingPropertiesForKeys: nil)) ?? [])
                    .filter({ $0.pathExtension == "json" }).sorted(by: { $0.lastPathComponent < $1.lastPathComponent }) {
                    do {
                        var project = try decoder.decode(GuidedProject.self, from: Data(contentsOf: file))
                        if let language {
                            let translated = projectsDir.appendingPathComponent(language).appendingPathComponent(file.lastPathComponent)
                            if fm.fileExists(atPath: translated.path) {
                                ContentTranslation.apply(try decoder.decode(ContentTranslation.ProjectText.self, from: Data(contentsOf: translated)), to: &project)
                            }
                        }
                        projects.append(project)
                    } catch {
                        report("\(label)/projects/\(file.lastPathComponent)", describe(error))
                    }
                }
            }
        }

        let draft = ContentLibrary(technologies: technologies, courses: courses, lessons: lessons, exercises: exercises,
                                   projects: projects, issues: [], sources: sources)
        issues += ContentValidator.validate(draft, technologies: technologies, courses: courses, lessons: lessons,
                                            exercises: exercises, projects: projects)
        return ContentLibrary(technologies: technologies, courses: courses, lessons: lessons, exercises: exercises,
                              projects: projects, issues: issues, sources: sources)
    }

    static func markdownFiles(in dir: URL) -> [URL] {
        ((try? FileManager.default.contentsOfDirectory(at: dir, includingPropertiesForKeys: nil)) ?? [])
            .filter { $0.pathExtension == "md" }
            .sorted { $0.lastPathComponent < $1.lastPathComponent }
    }

    private static func describe(_ error: Error) -> String {
        switch error {
        case let e as DecodingError:
            switch e {
            case .keyNotFound(let key, let ctx): "Missing key '\(key.stringValue)' at \(path(ctx))"
            case .typeMismatch(_, let ctx), .valueNotFound(_, let ctx): "\(ctx.debugDescription) at \(path(ctx))"
            case .dataCorrupted(let ctx): "Invalid JSON: \(ctx.debugDescription) \(ctx.underlyingError.map { "\($0)" } ?? "")"
            @unknown default: "\(e)"
            }
        case let e as ContentParseError: e.message + " (line \(e.line))"
        default: "\(error)"
        }
    }

    private static func path(_ ctx: DecodingError.Context) -> String {
        ctx.codingPath.map { $0.intValue.map(String.init) ?? $0.stringValue }.joined(separator: ".")
    }
}

enum ContentValidator {
    static func validate(_ library: ContentLibrary, technologies: [Technology], courses: [Course], lessons: [Lesson],
                         exercises: [Exercise], projects: [GuidedProject]) -> [ContentIssue] {
        var issues: [ContentIssue] = []
        func error(_ loc: String, _ msg: String) { issues.append(ContentIssue(severity: .error, location: loc, message: msg)) }
        func warn(_ loc: String, _ msg: String) { issues.append(ContentIssue(severity: .warning, location: loc, message: msg)) }

        func duplicates(_ ids: [String], kind: String) {
            var seen = Set<String>()
            for id in ids {
                if id.isEmpty { error(kind, "Empty \(kind) ID") }
                if !seen.insert(id).inserted { error(kind, "Duplicate \(kind) ID '\(id)'") }
            }
        }
        duplicates(technologies.map(\.id), kind: "technology")
        duplicates(courses.map(\.id), kind: "course")
        duplicates(courses.flatMap { $0.modules.map(\.id) }, kind: "module")
        duplicates(courses.flatMap { $0.lessons.map(\.id) }, kind: "lesson")
        duplicates(exercises.map(\.id), kind: "exercise")
        duplicates(lessons.flatMap { $0.questions.map(\.id) }, kind: "question")
        duplicates(courses.flatMap { $0.flashcards.map(\.id) }, kind: "flashcard")
        duplicates(projects.map(\.id), kind: "project")

        let techIDs = Set(technologies.map(\.id))
        let runtimeIDs = RuntimeCatalog.knownIDs
        for t in technologies {
            for p in t.prerequisites where !techIDs.contains(p) { error("technology \(t.id)", "Unknown prerequisite '\(p)'") }
            for r in t.related where !techIDs.contains(r) { error("technology \(t.id)", "Unknown related technology '\(r)'") }
            for r in t.runtimes where !runtimeIDs.contains(r) { error("technology \(t.id)", "Unsupported runtime '\(r)'") }
            if t.objectives.isEmpty { warn("technology \(t.id)", "No learning objectives") }
            if courses.allSatisfy({ $0.technology != t.id }) && t.outline.isEmpty { warn("technology \(t.id)", "No course and no outline") }
        }

        let lessonIDs = Set(lessons.map(\.id))
        let exerciseIDs = Set(exercises.map(\.id))
        for c in courses {
            if !techIDs.contains(c.technology) { error("course \(c.id)", "Unknown technology '\(c.technology)'") }
            let skillIDs = Set(c.skills.map(\.id))
            for ref in c.lessons {
                for s in ref.skills where !skillIDs.contains(s) { error("lesson \(ref.id)", "Unknown skill '\(s)'") }
                if ref.objectives.isEmpty { warn("lesson \(ref.id)", "No learning objectives") }
            }
            for f in c.flashcards where !lessonIDs.contains(f.lesson) { error("flashcard \(f.id)", "Unknown lesson '\(f.lesson)'") }
            if c.status == .complete && c.lessons.isEmpty { error("course \(c.id)", "Marked complete but has no lessons") }
        }

        for lesson in lessons {
            for id in lesson.exerciseIDs where !exerciseIDs.contains(id) { error("lesson \(lesson.id)", "Embeds unknown exercise '\(id)'") }
            let skillIDs = Set(courses.first { $0.id == lesson.courseID }?.skills.map(\.id) ?? [])
            for q in lesson.questions {
                let loc = "question \(q.id)"
                for s in q.skills where !skillIDs.contains(s) { error(loc, "Unknown skill '\(s)'") }
                switch q.kind {
                case .single, .truefalse:
                    if q.correctOptions.count != 1 { error(loc, "Needs exactly one correct option") }
                    if q.options.count < 2 { error(loc, "Needs at least two options") }
                case .multiple:
                    if q.correctOptions.isEmpty { error(loc, "Needs at least one correct option") }
                case .predict, .fill:
                    if q.acceptedAnswers.isEmpty { error(loc, "Needs at least one accepted answer ('= …')") }
                }
                if q.prompt.isEmpty { error(loc, "Empty prompt") }
                if q.explanation.isEmpty { warn(loc, "No explanation") }
            }
        }

        for e in exercises {
            let loc = "exercise \(e.id)"
            if !runtimeIDs.contains(e.runtime) { error(loc, "Unsupported runtime '\(e.runtime)'") }
            if !techIDs.contains(e.technologyID) { error(loc, "Unknown technology '\(e.technologyID)'") }
            if let l = e.lessonID, !lessonIDs.contains(l) { error(loc, "Unknown lesson '\(l)'") }
            if let p = e.projectID, !projects.contains(where: { $0.id == p }) { error(loc, "Unknown project '\(p)'") }
            if e.tests.isEmpty { error(loc, "No test cases") }
            if e.solution.isEmpty { error(loc, "No solution") }
            if e.hints.isEmpty { warn(loc, "No hints") }
            if e.description.isEmpty { error(loc, "No description") }
            if e.runtime == "sqlite" && e.dataset == nil && e.tests.contains(where: { $0.query == nil }) {
                warn(loc, "SQL exercise without dataset")
            }
            for check in e.checks where (try? Regex(check.pattern)) == nil { error(loc, "Invalid check pattern '\(check.pattern)'") }
            if let courseID = e.courseID, let course = courses.first(where: { $0.id == courseID }) {
                let skillIDs = Set(course.skills.map(\.id))
                for s in e.skills where !skillIDs.contains(s) { error(loc, "Unknown skill '\(s)'") }
            }
        }

        for p in projects {
            if !techIDs.contains(p.technology) { error("project \(p.id)", "Unknown technology '\(p.technology)'") }
            if p.milestones.isEmpty { error("project \(p.id)", "No milestones") }
            for m in p.milestones where !exerciseIDs.contains(m) { error("project \(p.id)", "Unknown milestone exercise '\(m)'") }
        }
        return issues
    }
}
