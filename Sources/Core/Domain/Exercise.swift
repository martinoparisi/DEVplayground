import Foundation

enum ExerciseKind: String, Codable, CaseIterable, Sendable, Identifiable {
    case write, complete, fix, predict, refactor, choice, debug, project

    var id: String { rawValue }

    var title: String {
        switch self {
        case .write: L("Write code")
        case .complete: L("Complete the code")
        case .fix: L("Fix the bugs")
        case .predict: L("Predict the output")
        case .refactor: L("Refactor")
        case .choice: L("Multiple choice")
        case .debug: L("Debugging")
        case .project: L("Project milestone")
        }
    }

    var symbol: String {
        switch self {
        case .write: "pencil.and.outline"
        case .complete: "text.badge.plus"
        case .fix: "ant"
        case .predict: "eye"
        case .refactor: "arrow.triangle.2.circlepath"
        case .choice: "list.bullet.circle"
        case .debug: "ladybug"
        case .project: "hammer"
        }
    }
}

struct ExerciseFile: Hashable, Sendable, Codable {
    var name: String
    var language: String
    var contents: String
}

/// One automated check. Which fields matter depends on the exercise runtime:
/// process runtimes use stdin/append/expected; `sqlite` uses `query`; `web` uses `assertion`.
struct TestCase: Hashable, Sendable, Codable {
    var name: String
    var hidden: Bool = false
    var stdin: String = ""
    /// Code appended to the learner's entry file for this test (e.g. calls a function they wrote).
    var append: String = ""
    var expected: String?
    var expectContains: [String] = []
    var query: String?
    var assertion: String?
    /// `config` runtime: regexes the file must / must not match, and `@@yaml` path assertions.
    var matches: [String] = []
    var rejects: [String] = []
    var yamlChecks: [String] = []
}

struct CodeCheck: Hashable, Sendable, Codable {
    enum Kind: String, Codable, Sendable { case require, forbid }
    var kind: Kind
    var pattern: String
    var message: String
}

struct Exercise: Hashable, Sendable, Identifiable, Codable {
    let id: String
    var title: String
    let kind: ExerciseKind
    let difficulty: Difficulty
    /// Runtime ID: a process runtime (`python`, `node`, `c`...), `sqlite`, or `web`.
    let runtime: String
    var technologyID: String
    var courseID: String?
    let lessonID: String?
    let projectID: String?
    let skills: [String]
    var description: String
    var objective: String
    let starter: [ExerciseFile]
    let solution: [ExerciseFile]
    var explanation: String
    var hints: [String]
    var tests: [TestCase]
    let checks: [CodeCheck]
    /// Dataset file name (without extension) loaded before SQL exercises.
    let dataset: String?
    /// SQL: whether row order matters when comparing result sets.
    let ordered: Bool

    var entryFile: String { starter.first?.name ?? solution.first?.name ?? "main" }
}
