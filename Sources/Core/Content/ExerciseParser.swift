import Foundation

/// Parses an exercise Markdown file:
///
///     ---
///     id: py-greeting
///     title: Personal greeting
///     kind: write
///     difficulty: beginner
///     runtime: python
///     skills: py-io, py-strings
///     lesson: py-input-output
///     ---
///     ## Description / ## Objective / ## Starter / ## Solution / ## Explanation / ## Hints / ## Tests / ## Checks
enum ExerciseParser {
    static func parse(_ source: String, fileName: String, technologyID: String, courseID: String?) throws -> Exercise {
        let lines = source.replacingOccurrences(of: "\r\n", with: "\n").components(separatedBy: "\n")
        func fail(_ message: String, _ line: Int = 1) -> ContentParseError {
            ContentParseError(file: fileName, line: line, message: message)
        }

        // Front matter
        guard lines.first == "---", let end = lines.dropFirst().firstIndex(of: "---") else {
            throw fail("Missing front matter")
        }
        var meta: [String: String] = [:]
        for l in lines[1..<end] {
            guard let colon = l.firstIndex(of: ":") else { continue }
            var value = l[l.index(after: colon)...].trimmingCharacters(in: .whitespaces)
            // YAML-style quoting: `title: "Part 1: setup"`.
            if value.count >= 2, value.hasPrefix("\""), value.hasSuffix("\"") { value = String(value.dropFirst().dropLast()) }
            meta[l[..<colon].trimmingCharacters(in: .whitespaces)] = value
        }
        guard let id = meta["id"], !id.isEmpty else { throw fail("Missing id") }
        guard let title = meta["title"] else { throw fail("Missing title") }
        guard let kind = ExerciseKind(rawValue: meta["kind"] ?? "write") else { throw fail("Unknown kind '\(meta["kind"] ?? "")'") }
        guard let difficulty = Difficulty(rawValue: meta["difficulty"] ?? "beginner") else { throw fail("Unknown difficulty") }
        guard let runtime = meta["runtime"], !runtime.isEmpty else { throw fail("Missing runtime") }

        // Sections
        var sections: [String: [String]] = [:]
        var current: String?
        for l in lines[(end + 1)...] {
            if l.hasPrefix("## ") {
                current = l.dropFirst(3).trimmingCharacters(in: .whitespaces).lowercased()
                sections[current!] = []
            } else if let c = current {
                sections[c, default: []].append(l)
            }
        }
        func text(_ name: String) -> String {
            (sections[name] ?? []).joined(separator: "\n").trimmingCharacters(in: .whitespacesAndNewlines)
        }

        let defaultEntry = RuntimeCatalog.defaultEntry(forRuntime: runtime)
        func files(_ name: String) throws -> [ExerciseFile] {
            try fences(sections[name] ?? [], fileName: fileName).map { info, body in
                let language = info.language.isEmpty ? RuntimeCatalog.editorLanguage(forFile: defaultEntry) : info.language
                return ExerciseFile(name: info.attributes["file"] ?? defaultEntry, language: language, contents: body)
            }
        }

        let tests: [TestCase] = try fences(sections["tests"] ?? [], fileName: fileName)
            .filter { $0.0.language == "test" }
            .enumerated()
            .map { index, fence in parseTest(fence.0, body: fence.1, index: index, runtime: runtime) }

        let checks: [CodeCheck] = listItems(sections["checks"] ?? []).compactMap { item in
            let parts = item.split(separator: "`", maxSplits: 2, omittingEmptySubsequences: false)
            guard parts.count == 3, let kind = CodeCheck.Kind(rawValue: parts[0].trimmingCharacters(in: .whitespaces)) else { return nil }
            return CodeCheck(kind: kind, pattern: String(parts[1]), message: parts[2].trimmingCharacters(in: .whitespaces))
        }

        return Exercise(
            id: id, title: title, kind: kind, difficulty: difficulty, runtime: runtime,
            technologyID: meta["technology"] ?? technologyID, courseID: courseID,
            lessonID: meta["lesson"], projectID: meta["project"],
            skills: (meta["skills"] ?? "").split(separator: ",").map { $0.trimmingCharacters(in: .whitespaces) }.filter { !$0.isEmpty },
            description: text("description"),
            objective: text("objective"),
            starter: try files("starter"),
            solution: try files("solution"),
            explanation: text("explanation"),
            hints: listItems(sections["hints"] ?? []),
            tests: tests,
            checks: checks,
            dataset: meta["dataset"],
            ordered: meta["ordered"] == "true"
        )
    }

    private static func fences(_ lines: [String], fileName: String) throws -> [(FenceInfo, String)] {
        var result: [(FenceInfo, String)] = []
        var i = 0
        while i < lines.count {
            let t = lines[i].trimmingCharacters(in: .whitespaces)
            if t.hasPrefix("```") {
                let info = FenceInfo(String(t.dropFirst(3)))
                var body: [String] = []
                i += 1
                while i < lines.count, lines[i].trimmingCharacters(in: .whitespaces) != "```" { body.append(lines[i]); i += 1 }
                guard i < lines.count else { throw ContentParseError(file: fileName, line: i, message: "Unclosed fence") }
                result.append((info, body.joined(separator: "\n")))
            }
            i += 1
        }
        return result
    }

    static func listItems(_ lines: [String]) -> [String] {
        var items: [String] = []
        for l in lines {
            let t = l.trimmingCharacters(in: .whitespaces)
            if let m = t.wholeMatch(of: /^(?:[-*+]|\d+[.)])\s+(.*)$/) {
                items.append(String(m.1))
            } else if !t.isEmpty, !items.isEmpty {
                items[items.count - 1] += " " + t
            }
        }
        return items
    }

    /// Test body sections: `@@stdin`, `@@append`, `@@expect`, `@@contains`, `@@query`, `@@assert`.
    /// Without markers the whole body is the expected output (or query / assertion for sqlite / web).
    static func parseTest(_ info: FenceInfo, body: String, index: Int, runtime: String) -> TestCase {
        var test = TestCase(name: info.attributes["name"] ?? "Test \(index + 1)", hidden: info.flags.contains("hidden"))
        let lines = body.components(separatedBy: "\n")
        guard lines.contains(where: { $0.hasPrefix("@@") }) else {
            let isEmpty = body.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            switch runtime {
            case let r where RuntimeCatalog.sqlRuntimeIDs.contains(r): test.query = isEmpty ? nil : body  // empty: compare the learner's last result set
            case "web": test.assertion = body
            default: test.expected = body
            }
            return test
        }
        var section = ""
        var buffers: [String: [String]] = [:]
        for l in lines {
            if l.hasPrefix("@@") { section = String(l.dropFirst(2)).trimmingCharacters(in: .whitespaces); buffers[section] = [] }
            else { buffers[section, default: []].append(l) }
        }
        func joined(_ k: String) -> String? { buffers[k].map { $0.joined(separator: "\n") } }
        test.stdin = joined("stdin") ?? ""
        test.append = joined("append") ?? ""
        test.expected = joined("expect")
        test.expectContains = (buffers["contains"] ?? []).filter { !$0.isEmpty }
        test.query = joined("query")
        test.assertion = joined("assert")
        let nonEmpty = { (k: String) in (buffers[k] ?? []).map { $0.trimmingCharacters(in: .whitespaces) }.filter { !$0.isEmpty } }
        test.matches = nonEmpty("match")
        test.rejects = nonEmpty("nomatch")
        test.yamlChecks = nonEmpty("yaml")
        return test
    }
}
