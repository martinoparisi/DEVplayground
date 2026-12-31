import Foundation

struct ContentParseError: Error, CustomStringConvertible, Sendable {
    let file: String
    let line: Int
    let message: String
    var description: String { "\(file):\(line): \(message)" }
}

/// Info string of a fenced block: ```` ```python norun file=main.py name="A test" ````.
struct FenceInfo: Equatable, Sendable {
    var language: String
    var flags: Set<String> = []
    var attributes: [String: String] = [:]

    init(_ raw: String) {
        var tokens: [String] = []
        var current = ""
        var inQuotes = false
        for ch in raw {
            if ch == "\"" { inQuotes.toggle(); continue }
            if ch.isWhitespace && !inQuotes {
                if !current.isEmpty { tokens.append(current); current = "" }
            } else {
                current.append(ch)
            }
        }
        if !current.isEmpty { tokens.append(current) }
        language = tokens.first?.lowercased() ?? ""
        for token in tokens.dropFirst() {
            if let eq = token.firstIndex(of: "=") {
                attributes[String(token[..<eq])] = String(token[token.index(after: eq)...])
            } else {
                flags.insert(token)
            }
        }
    }
}

/// Line-based Markdown block parser for lesson content.
/// Supports headings, paragraphs, lists, tables, fenced code, callouts (`> [!TIP] Title`),
/// ` ```quiz ` knowledge checks and ` ```exercise ` embeds. Inline formatting is left to the renderer.
struct MarkdownParser {
    let fileName: String
    let lessonID: String
    /// Decides whether a fenced code block gets a Run button.
    let isRunnable: @Sendable (String) -> Bool
    private var questionCounter = 0
    private var lastCodeLanguage = "plaintext"

    init(fileName: String, lessonID: String, isRunnable: @escaping @Sendable (String) -> Bool) {
        self.fileName = fileName
        self.lessonID = lessonID
        self.isRunnable = isRunnable
    }

    mutating func parse(_ text: String) throws -> [LessonBlock] {
        let lines = text.replacingOccurrences(of: "\r\n", with: "\n").components(separatedBy: "\n")
        return try parseLines(lines[...], lineOffset: 0)
    }

    nonisolated(unsafe) private static let listItem = /^(\s*)([-*+]|\d+[.)])\s+(.*)$/
    nonisolated(unsafe) private static let calloutHeader = /^\[!([A-Za-z]+)\]\s*(.*)$/

    private mutating func parseLines(_ lines: ArraySlice<String>, lineOffset: Int) throws -> [LessonBlock] {
        var blocks: [LessonBlock] = []
        var i = lines.startIndex

        func startsBlock(_ line: String) -> Bool {
            let t = line.trimmingCharacters(in: .whitespaces)
            return t.hasPrefix("```") || t.hasPrefix("#") || t.hasPrefix(">") || t.hasPrefix("|")
                || t == "---" || line.wholeMatch(of: Self.listItem) != nil
        }

        while i < lines.endIndex {
            let line = lines[i]
            let trimmed = line.trimmingCharacters(in: .whitespaces)

            if trimmed.isEmpty { i += 1; continue }

            // Fenced block
            if trimmed.hasPrefix("```") {
                let info = FenceInfo(String(trimmed.dropFirst(3)))
                let start = i
                var body: [String] = []
                i += 1
                while i < lines.endIndex, lines[i].trimmingCharacters(in: .whitespaces) != "```" {
                    body.append(lines[i]); i += 1
                }
                guard i < lines.endIndex else {
                    throw ContentParseError(file: fileName, line: lineOffset + start + 1, message: "Unclosed code fence")
                }
                i += 1
                blocks.append(try fencedBlock(info, body: body, line: lineOffset + start + 1))
                continue
            }

            // Heading
            if trimmed.hasPrefix("#") {
                let level = trimmed.prefix(while: { $0 == "#" }).count
                let text = trimmed.dropFirst(level).trimmingCharacters(in: .whitespaces)
                blocks.append(.heading(level: min(level, 4), text: text))
                i += 1; continue
            }

            if trimmed == "---" || trimmed == "***" {
                blocks.append(.divider); i += 1; continue
            }

            // Callout / blockquote
            if trimmed.hasPrefix(">") {
                var body: [String] = []
                let start = i
                while i < lines.endIndex, lines[i].trimmingCharacters(in: .whitespaces).hasPrefix(">") {
                    var l = lines[i].trimmingCharacters(in: .whitespaces).dropFirst()
                    if l.hasPrefix(" ") { l = l.dropFirst() }
                    body.append(String(l)); i += 1
                }
                var kind = CalloutKind.note
                var title = ""
                if let first = body.first, let m = first.wholeMatch(of: Self.calloutHeader) {
                    guard let k = CalloutKind(rawValue: m.1.lowercased()) else {
                        throw ContentParseError(file: fileName, line: lineOffset + start + 1, message: "Unknown callout kind [!\(m.1)]")
                    }
                    kind = k
                    title = String(m.2)
                    body.removeFirst()
                }
                let inner = try parseLines(body[...], lineOffset: lineOffset + start + 1)
                blocks.append(.callout(kind: kind, title: title.isEmpty ? kind.defaultTitle : title, body: inner))
                continue
            }

            // Table
            if trimmed.hasPrefix("|") {
                var rows: [[String]] = []
                while i < lines.endIndex, lines[i].trimmingCharacters(in: .whitespaces).hasPrefix("|") {
                    let row = lines[i].trimmingCharacters(in: .whitespaces)
                    let cells = row.dropFirst().split(separator: "|", omittingEmptySubsequences: false)
                        .map { $0.trimmingCharacters(in: .whitespaces) }
                    let trimmedCells = cells.last == "" ? Array(cells.dropLast()) : cells
                    let isSeparator = trimmedCells.allSatisfy { $0.allSatisfy { "-: ".contains($0) } && !$0.isEmpty }
                    if !isSeparator { rows.append(trimmedCells) }
                    i += 1
                }
                if let header = rows.first {
                    blocks.append(.table(header: header, rows: Array(rows.dropFirst())))
                }
                continue
            }

            // List
            if let first = line.wholeMatch(of: Self.listItem) {
                let ordered = first.2.first?.isNumber ?? false
                var items: [String] = []
                while i < lines.endIndex {
                    let l = lines[i]
                    if let m = l.wholeMatch(of: Self.listItem) {
                        let indent = m.1.count
                        if indent >= 2, !items.isEmpty {
                            items[items.count - 1] += "\n" + String(repeating: "  ", count: indent / 2) + "• " + m.3
                        } else {
                            items.append(String(m.3))
                        }
                        i += 1
                    } else if !l.trimmingCharacters(in: .whitespaces).isEmpty, l.hasPrefix("  "), !items.isEmpty {
                        items[items.count - 1] += " " + l.trimmingCharacters(in: .whitespaces)
                        i += 1
                    } else {
                        break
                    }
                }
                blocks.append(.list(items: items, ordered: ordered))
                continue
            }

            // Paragraph
            var paragraph: [String] = []
            while i < lines.endIndex {
                let l = lines[i]
                if l.trimmingCharacters(in: .whitespaces).isEmpty || (!paragraph.isEmpty && startsBlock(l)) { break }
                paragraph.append(l.trimmingCharacters(in: .whitespaces))
                i += 1
            }
            blocks.append(.paragraph(paragraph.joined(separator: " ")))
        }
        return blocks
    }

    private mutating func fencedBlock(_ info: FenceInfo, body: [String], line: Int) throws -> LessonBlock {
        switch info.language {
        case "quiz":
            return .quiz(try parseQuiz(info, body: body, line: line))
        case "exercise":
            let id = body.joined().trimmingCharacters(in: .whitespacesAndNewlines)
            guard !id.isEmpty else { throw ContentParseError(file: fileName, line: line, message: "Empty exercise embed") }
            return .exercise(id: id)
        default:
            let language = info.language.isEmpty ? "plaintext" : info.language
            lastCodeLanguage = language
            let runnable = !info.flags.contains("norun") && isRunnable(language)
            return .code(CodeSample(language: language, code: body.joined(separator: "\n"), runnable: runnable,
                                    expectsError: info.flags.contains("error"),
                                    sampleInput: info.attributes["stdin"]?.replacingOccurrences(of: "\\n", with: "\n"),
                                    dataset: info.attributes["dataset"], runtime: info.attributes["runtime"]))
        }
    }

    /// Quiz mini-syntax:
    /// `? prompt` · `~~~` code `~~~` · `+ correct option` · `- wrong option` · `= answer line` (consecutive lines form one
/// multi-line answer) · `== alternative answer` · `> explanation`
    private mutating func parseQuiz(_ info: FenceInfo, body: [String], line: Int) throws -> Question {
        questionCounter += 1
        let id = info.attributes["id"] ?? "\(lessonID)-q\(questionCounter)"
        let kindRaw = info.attributes["type"] ?? "single"
        guard let kind = Question.Kind(rawValue: kindRaw) else {
            throw ContentParseError(file: fileName, line: line, message: "Unknown quiz type '\(kindRaw)'")
        }
        var prompt: [String] = []
        var code: [String]? = nil
        var inCode = false
        var options: [String] = []
        var correct: Set<Int> = []
        var answerLines: [String] = []
        var alternatives: [String] = []
        var explanation: [String] = []

        for raw in body {
            if raw.trimmingCharacters(in: .whitespaces) == "~~~" {
                inCode.toggle()
                if inCode { code = [] }
                continue
            }
            if inCode { code?.append(raw); continue }
            let t = raw.trimmingCharacters(in: .whitespaces)
            if t.hasPrefix("? ") { prompt.append(String(t.dropFirst(2))) }
            else if t.hasPrefix("+ ") { correct.insert(options.count); options.append(String(t.dropFirst(2))) }
            else if t.hasPrefix("- ") { options.append(String(t.dropFirst(2))) }
            else if t.hasPrefix("== ") { alternatives.append(String(t.dropFirst(3))) }
            else if t.hasPrefix("= ") || t == "=" { answerLines.append(String(t.dropFirst(min(2, t.count)))) }
            else if t.hasPrefix("> ") { explanation.append(String(t.dropFirst(2))) }
            else if !t.isEmpty, !prompt.isEmpty, options.isEmpty, answerLines.isEmpty { prompt.append(t) }
        }
        // Consecutive `= …` lines form one (possibly multi-line) answer; `== …` lines add alternatives.
        var accepted = (answerLines.isEmpty ? [] : [answerLines.joined(separator: "\n")]) + alternatives

        if kind == .truefalse {
            let answer = accepted.first?.lowercased() ?? ""
            guard answer == "true" || answer == "false" else {
                throw ContentParseError(file: fileName, line: line, message: "truefalse quiz \(id) needs '= true' or '= false'")
            }
            options = ["True", "False"]
            correct = [answer == "true" ? 0 : 1]
            accepted = []
        }

        let skills = (info.attributes["skill"] ?? info.attributes["skills"] ?? "")
            .split(separator: ",").map { $0.trimmingCharacters(in: .whitespaces) }.filter { !$0.isEmpty }

        return Question(
            id: id, kind: kind,
            prompt: prompt.joined(separator: " "),
            code: code?.joined(separator: "\n"),
            codeLanguage: code == nil ? nil : (info.attributes["lang"] ?? lastCodeLanguage),
            options: options, correctOptions: correct, acceptedAnswers: accepted,
            explanation: explanation.joined(separator: " "),
            skills: skills, lessonID: lessonID
        )
    }
}
