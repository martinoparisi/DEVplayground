import Foundation

struct SearchResult: Sendable, Hashable, Identifiable {
    enum Kind: String, Sendable, CaseIterable {
        case technology, course, lesson, exercise, project, snippet, documentation
        var title: String {
            switch self {
            case .technology: L("Technologies")
            case .course: L("Courses")
            case .lesson: L("Lessons")
            case .exercise: L("Exercises")
            case .project: L("Projects")
            case .snippet: L("Code Library")
            case .documentation: L("Documentation")
            }
        }
    }
    var id: String { "\(kind.rawValue):\(refID)" }
    let kind: Kind
    let refID: String
    let title: String
    let subtitle: String
    let score: Int
}

/// In-memory search over content and the learner's library. Small enough to scan on every keystroke.
struct SearchIndex: Sendable {
    private struct Entry: Sendable {
        let kind: SearchResult.Kind
        let refID: String
        let title: String
        let subtitle: String
        // Lower-cased once here instead of on every keystroke.
        let titleKey: String
        let subtitleKey: String
        let bodyKey: String

        init(kind: SearchResult.Kind, refID: String, title: String, subtitle: String, body: String) {
            self.kind = kind
            self.refID = refID
            self.title = title
            self.subtitle = subtitle
            titleKey = title.lowercased()
            subtitleKey = subtitle.lowercased()
            bodyKey = body.lowercased()
        }
    }
    private let entries: [Entry]

    init(library: ContentLibrary, snippets: [Snippet]) {
        var e: [Entry] = []
        for t in library.technologies {
            e.append(Entry(kind: .technology, refID: t.id, title: t.name, subtitle: t.category.title, body: t.summary + " " + t.objectives.joined(separator: " ")))
            for r in t.resources {
                e.append(Entry(kind: .documentation, refID: r.url.absoluteString, title: r.title, subtitle: t.name, body: r.url.host() ?? ""))
            }
        }
        for c in library.courses {
            e.append(Entry(kind: .course, refID: c.id, title: c.title, subtitle: library.technology(c.technology)?.name ?? "", body: c.summary))
        }
        for l in library.lessons.values {
            let course = library.course(l.courseID)?.title ?? ""
            e.append(Entry(kind: .lesson, refID: l.id, title: l.title, subtitle: course, body: l.ref.objectives.joined(separator: " ") + " " + l.searchableText))
        }
        for x in library.exerciseList {
            e.append(Entry(kind: .exercise, refID: x.id, title: x.title, subtitle: "\(x.kind.title) · \(library.technology(x.technologyID)?.name ?? "")", body: x.description))
        }
        for p in library.projects {
            e.append(Entry(kind: .project, refID: p.id, title: p.title, subtitle: library.technology(p.technology)?.name ?? "", body: p.summary))
        }
        for s in snippets {
            e.append(Entry(kind: .snippet, refID: s.id, title: s.title, subtitle: s.kind.title + (s.tags.isEmpty ? "" : " · " + s.tags.joined(separator: ", ")),
                           body: s.summary + " " + s.code))
        }
        entries = e
    }

    /// Every whitespace-separated term must match; title matches rank above body matches.
    func search(_ query: String, limit: Int = 60) -> [SearchResult] {
        let terms = query.lowercased().split(whereSeparator: \.isWhitespace).map(String.init)
        guard !terms.isEmpty else { return [] }
        var results: [SearchResult] = []
        for entry in entries {
            let title = entry.titleKey
            let subtitle = entry.subtitleKey
            let body = entry.bodyKey
            var score = 0
            var all = true
            for term in terms {
                if title == term { score += 100 }
                else if title.hasPrefix(term) { score += 60 }
                else if title.contains(term) { score += 40 }
                else if subtitle.contains(term) { score += 15 }
                else if body.contains(term) { score += 5 }
                else { all = false; break }
            }
            guard all else { continue }
            if entry.kind == .technology || entry.kind == .course { score += 10 }
            results.append(SearchResult(kind: entry.kind, refID: entry.refID, title: entry.title, subtitle: entry.subtitle, score: score))
        }
        return Array(results.sorted { $0.score != $1.score ? $0.score > $1.score : $0.title < $1.title }.prefix(limit))
    }
}
