import Foundation

/// A knowledge-check question embedded in a lesson (` ```quiz ` fence).
struct Question: Hashable, Sendable, Identifiable, Codable {
    enum Kind: String, Codable, Sendable {
        case single, multiple, truefalse, predict, fill

        var title: String {
            switch self {
            case .single: L("Multiple choice")
            case .multiple: L("Select all that apply")
            case .truefalse: L("True or false")
            case .predict: L("Predict the output")
            case .fill: L("Fill in the blank")
            }
        }
    }

    let id: String
    let kind: Kind
    let prompt: String
    let code: String?
    let codeLanguage: String?
    let options: [String]
    let correctOptions: Set<Int>
    /// Accepted free-text answers for `predict` / `fill`.
    let acceptedAnswers: [String]
    let explanation: String
    let skills: [String]
    var lessonID: String

    /// Grades a free-text answer. Whitespace-insensitive per line, case-sensitive for code output.
    func accepts(text: String) -> Bool {
        let normalized = Self.normalize(text)
        return acceptedAnswers.contains { Self.normalize($0) == normalized }
    }

    func accepts(options selected: Set<Int>) -> Bool { selected == correctOptions }

    static func normalize(_ s: String) -> String {
        // macOS smart quotes/dashes may rewrite what the learner types: treat them as the ASCII characters.
        let plain = String(s.map { c -> Character in
            switch c {
            case "“", "”", "„", "″": "\""
            case "‘", "’", "‚", "′": "'"
            case "–", "—": "-"
            default: c
            }
        })
        return plain.split(separator: "\n", omittingEmptySubsequences: false)
            .map { $0.split(whereSeparator: \.isWhitespace).joined(separator: " ") }
            .joined(separator: "\n")
            .trimmingCharacters(in: .whitespacesAndNewlines)
    }
}

struct CodeSample: Hashable, Sendable {
    let language: String
    let code: String
    /// `false` for fences marked `norun`, or languages without a runtime.
    let runnable: Bool
    /// Fence flag `error`: the example intentionally fails (used by content tests).
    var expectsError = false
    /// Fence attribute `stdin="…"` (`\n` for new lines): input used when content tests run the example.
    var sampleInput: String? = nil
    /// Fence attribute `dataset=shop`: SQL examples run against this sample database.
    var dataset: String? = nil
    /// Fence attribute `runtime=python-data`: overrides the runtime chosen from the language.
    var runtime: String? = nil
}

enum CalloutKind: String, Sendable, CaseIterable {
    case note, tip, warning, mistake, summary, details, definition, practice

    var defaultTitle: String {
        switch self {
        case .note: L("Note")
        case .tip: L("Tip")
        case .warning: L("Watch out")
        case .mistake: L("Common mistake")
        case .summary: L("Summary")
        case .details: L("More details")
        case .definition: L("Definition")
        case .practice: L("In practice")
        }
    }
}

indirect enum LessonBlock: Hashable, Sendable {
    case heading(level: Int, text: String)
    case paragraph(String)
    case list(items: [String], ordered: Bool)
    case code(CodeSample)
    case callout(kind: CalloutKind, title: String, body: [LessonBlock])
    case table(header: [String], rows: [[String]])
    case quiz(Question)
    case exercise(id: String)
    case divider
}

/// A fully parsed lesson with its position inside a course.
struct Lesson: Hashable, Sendable, Identifiable {
    let ref: LessonRef
    let courseID: String
    let moduleID: String
    let technologyID: String
    let blocks: [LessonBlock]

    var id: String { ref.id }
    var title: String { ref.title }

    var questions: [Question] {
        func collect(_ blocks: [LessonBlock]) -> [Question] {
            blocks.flatMap { block -> [Question] in
                switch block {
                case .quiz(let q): [q]
                case .callout(_, _, let body): collect(body)
                default: []
                }
            }
        }
        return collect(blocks)
    }

    var exerciseIDs: [String] {
        blocks.compactMap { if case .exercise(let id) = $0 { id } else { nil } }
    }

    /// Plain text used by global search.
    var searchableText: String {
        func text(_ blocks: [LessonBlock]) -> String {
            blocks.map { block -> String in
                switch block {
                case .heading(_, let t), .paragraph(let t): t
                case .list(let items, _): items.joined(separator: " ")
                case .code(let sample): sample.code
                case .callout(_, let title, let body): title + " " + text(body)
                case .table(let header, let rows): (header + rows.flatMap { $0 }).joined(separator: " ")
                case .quiz(let q): q.prompt
                case .exercise, .divider: ""
                }
            }.joined(separator: " ")
        }
        return text(blocks)
    }
}
