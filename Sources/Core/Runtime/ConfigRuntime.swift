import Foundation

/// A parsed YAML value (the subset used by Kubernetes manifests, Compose files and CI workflows).
indirect enum YAMLValue: Equatable, Sendable, CustomStringConvertible {
    case scalar(String)
    case list([YAMLValue])
    case map([(String, YAMLValue)])

    static func == (a: YAMLValue, b: YAMLValue) -> Bool {
        switch (a, b) {
        case (.scalar(let x), .scalar(let y)): x == y
        case (.list(let x), .list(let y)): x == y
        case (.map(let x), .map(let y)): x.count == y.count && zip(x, y).allSatisfy { $0.0 == $1.0 && $0.1 == $1.1 }
        default: false
        }
    }

    subscript(key: String) -> YAMLValue? {
        if case .map(let pairs) = self { return pairs.last { $0.0 == key }?.1 }
        return nil
    }

    var description: String { render(indent: 0) }

    private func render(indent: Int) -> String {
        let pad = String(repeating: "  ", count: indent)
        switch self {
        case .scalar(let s): return s.isEmpty ? "\"\"" : s
        case .list(let items):
            if items.isEmpty { return "[]" }
            return items.map { item -> String in
                if case .scalar = item { return pad + "- " + item.render(indent: 0) }
                return pad + "-\n" + item.render(indent: indent + 1)
            }.joined(separator: "\n")
        case .map(let pairs):
            if pairs.isEmpty { return "{}" }
            return pairs.map { key, value -> String in
                if case .scalar = value { return pad + key + ": " + value.render(indent: 0) }
                if case .list(let l) = value, l.isEmpty { return pad + key + ": []" }
                if case .map(let m) = value, m.isEmpty { return pad + key + ": {}" }
                return pad + key + ":\n" + value.render(indent: indent + 1)
            }.joined(separator: "\n")
        }
    }

    /// Follows a path such as `spec.template.spec.containers[0].image`.
    func value(at path: String) -> YAMLValue? {
        var current: YAMLValue? = self
        for part in path.split(separator: ".") {
            var name = Substring(part)
            var indexes: [Int] = []
            while let open = name.lastIndex(of: "["), name.hasSuffix("]"), let i = Int(name[name.index(after: open)..<name.index(before: name.endIndex)]) {
                indexes.insert(i, at: 0)
                name = name[..<open]
            }
            if !name.isEmpty { current = current?[String(name)] }
            for i in indexes {
                guard case .list(let items)? = current, i < items.count else { return nil }
                current = items[i]
            }
        }
        return current
    }
}

struct YAMLError: Error, Equatable, CustomStringConvertible {
    let line: Int
    let message: String
    var description: String { "Line \(line): \(message)" }
}

/// Indentation-based YAML reader for block mappings, block sequences, scalars, quoted strings,
/// flow lists (`[a, b]`), comments and multiple documents (`---`). Anchors and multi-line scalars
/// other than `|` / `>` blocks are not supported — enough for the configuration files taught here.
enum YAMLParser {
    private struct Line { let number: Int; let indent: Int; let text: String }

    static func parseDocuments(_ text: String) throws -> [YAMLValue] {
        var documents: [[Line]] = [[]]
        let raw = text.replacingOccurrences(of: "\r\n", with: "\n").components(separatedBy: "\n")
        var blockScalarIndent: Int? = nil
        for (index, rawLine) in raw.enumerated() {
            if rawLine.contains("\t") && rawLine.prefix(while: { $0 == " " || $0 == "\t" }).contains("\t") {
                throw YAMLError(line: index + 1, message: "Tabs are not allowed for indentation in YAML; use spaces.")
            }
            let indent = rawLine.prefix(while: { $0 == " " }).count
            if let block = blockScalarIndent {
                if rawLine.trimmingCharacters(in: .whitespaces).isEmpty { continue }  // shortcut: blank lines inside | blocks are dropped
                if indent > block {
                    documents[documents.count - 1].append(Line(number: index + 1, indent: indent, text: String(rawLine.dropFirst(min(indent, block + 2)))))
                    continue
                }
                blockScalarIndent = nil
            }
            let stripped = stripComment(rawLine)
            let trimmed = stripped.trimmingCharacters(in: .whitespaces)
            if trimmed == "---" { documents.append([]); continue }
            if trimmed.isEmpty || trimmed == "..." { continue }
            documents[documents.count - 1].append(Line(number: index + 1, indent: indent, text: trimmed))
            if trimmed.hasSuffix("|") || trimmed.hasSuffix(">") || trimmed.hasSuffix("|-") || trimmed.hasSuffix(">-") { blockScalarIndent = indent }
        }
        return try documents.filter { !$0.isEmpty }.map { lines in
            var i = 0
            let value = try parseBlock(lines, &i, indent: lines[0].indent)
            if i < lines.count { throw YAMLError(line: lines[i].number, message: "Unexpected indentation.") }
            return value
        }
    }

    private static func stripComment(_ line: String) -> String {
        var inSingle = false, inDouble = false
        var previous: Character = " "
        for (offset, c) in line.enumerated() {
            if c == "'" && !inDouble { inSingle.toggle() }
            if c == "\"" && !inSingle { inDouble.toggle() }
            if c == "#" && !inSingle && !inDouble && (previous == " " || offset == 0) {
                return String(line.prefix(offset))
            }
            previous = c
        }
        return line
    }

    private static func parseBlock(_ lines: [Line], _ i: inout Int, indent: Int) throws -> YAMLValue {
        guard i < lines.count else { return .scalar("") }
        if lines[i].text.hasPrefix("- ") || lines[i].text == "-" {
            var items: [YAMLValue] = []
            while i < lines.count, lines[i].indent == indent, lines[i].text.hasPrefix("- ") || lines[i].text == "-" {
                let line = lines[i]
                let rest = line.text == "-" ? "" : String(line.text.dropFirst(2)).trimmingCharacters(in: .whitespaces)
                i += 1
                if rest.isEmpty {
                    items.append(i < lines.count && lines[i].indent > indent ? try parseBlock(lines, &i, indent: lines[i].indent) : .scalar(""))
                } else if splitKey(rest) != nil {
                    // "- key: value" starts a mapping whose other keys are indented to the key's column.
                    let column = indent + 2 + line.text.dropFirst(2).prefix(while: { $0 == " " }).count
                    var sub = [Line(number: line.number, indent: column, text: rest)]
                    while i < lines.count, lines[i].indent >= column { sub.append(lines[i]); i += 1 }
                    var j = 0
                    items.append(try parseBlock(sub, &j, indent: column))
                    if j < sub.count { throw YAMLError(line: sub[j].number, message: "Unexpected indentation.") }
                } else {
                    items.append(try scalar(rest, line: line.number))
                }
            }
            return .list(items)
        }
        var pairs: [(String, YAMLValue)] = []
        while i < lines.count, lines[i].indent == indent {
            let line = lines[i]
            guard let (key, rest) = splitKey(line.text) else {
                if pairs.isEmpty && i == lines.count - 1 { i += 1; return try scalar(line.text, line: line.number) }
                throw YAMLError(line: line.number, message: "Expected “key: value”.")
            }
            if pairs.contains(where: { $0.0 == key }) { throw YAMLError(line: line.number, message: "Duplicate key “\(key)”.") }
            i += 1
            if rest.isEmpty {
                if i < lines.count, lines[i].indent > indent {
                    pairs.append((key, try parseBlock(lines, &i, indent: lines[i].indent)))
                } else if i < lines.count, lines[i].indent == indent, lines[i].text.hasPrefix("- ") {
                    pairs.append((key, try parseBlock(lines, &i, indent: indent)))  // sequences may sit at the key's indentation
                } else {
                    pairs.append((key, .scalar("")))
                }
            } else if ["|", ">", "|-", ">-"].contains(rest) {
                var text: [String] = []
                while i < lines.count, lines[i].indent > indent { text.append(lines[i].text); i += 1 }
                pairs.append((key, .scalar(text.joined(separator: rest.hasPrefix("|") ? "\n" : " "))))
            } else {
                pairs.append((key, try scalar(rest, line: line.number)))
            }
        }
        if i < lines.count, lines[i].indent > indent { throw YAMLError(line: lines[i].number, message: "Unexpected indentation.") }
        return .map(pairs)
    }

    private static func splitKey(_ text: String) -> (String, String)? {
        var inSingle = false, inDouble = false
        let chars = Array(text)
        for (index, c) in chars.enumerated() {
            if c == "'" && !inDouble { inSingle.toggle() }
            if c == "\"" && !inSingle { inDouble.toggle() }
            if c == ":" && !inSingle && !inDouble && (index == chars.count - 1 || chars[index + 1] == " ") {
                var key = String(chars[..<index]).trimmingCharacters(in: .whitespaces)
                if key.count >= 2, (key.hasPrefix("\"") && key.hasSuffix("\"")) || (key.hasPrefix("'") && key.hasSuffix("'")) {
                    key = String(key.dropFirst().dropLast())
                }
                guard !key.isEmpty, !key.hasPrefix("[") , !key.hasPrefix("{") else { return nil }
                return (key, String(chars[(index + 1)...]).trimmingCharacters(in: .whitespaces))
            }
        }
        return nil
    }

    private static func scalar(_ text: String, line: Int) throws -> YAMLValue {
        if text.hasPrefix("[") {
            guard text.hasSuffix("]") else { throw YAMLError(line: line, message: "Unclosed “[”.") }
            let inner = text.dropFirst().dropLast().trimmingCharacters(in: .whitespaces)
            if inner.isEmpty { return .list([]) }
            return .list(try inner.split(separator: ",").map { try scalar($0.trimmingCharacters(in: .whitespaces), line: line) })
        }
        if text == "{}" { return .map([]) }
        if text.count >= 2, text.hasPrefix("\""), text.hasSuffix("\"") {
            return .scalar(String(text.dropFirst().dropLast()).replacingOccurrences(of: "\\\"", with: "\"").replacingOccurrences(of: "\\n", with: "\n"))
        }
        if text.count >= 2, text.hasPrefix("'"), text.hasSuffix("'") {
            return .scalar(String(text.dropFirst().dropLast()).replacingOccurrences(of: "''", with: "'"))
        }
        if text.hasPrefix("\"") || text.hasPrefix("'") { throw YAMLError(line: line, message: "Unclosed quote.") }
        return .scalar(text)
    }
}

/// Checks configuration files (YAML, Dockerfile…) without running anything.
/// "Run" shows how the file is understood; exercises assert on parsed paths or patterns.
struct ConfigRuntime: LanguageRuntime {
    let id = "config"
    let displayName = "Configuration files (built-in checker)"
    let editorLanguage = "yaml"
    let defaultEntry = "config.yaml"
    let helloWorld = "greeting: Hello from YAML!\nreplicas: 2\nports:\n  - 80\n  - 443\n"
    let install = InstallGuide(summary: "Built in: YAML and Dockerfile files are parsed and checked, not executed.", commands: [])
    var usesProcesses: Bool { false }

    func detect() async -> RuntimeAvailability { .available(version: "YAML / Dockerfile checker", path: "built-in") }

    func execute(_ request: ExecutionRequest, onOutput: @escaping @Sendable (OutputEvent) -> Void) async -> ExecutionResult {
        let file = request.files.first { $0.name == request.entry } ?? request.files.first
        var result = ExecutionResult(outcome: .success, mode: request.mode)
        guard let file else { return result }
        if Self.isYAML(file.name) {
            do {
                let documents = try YAMLParser.parseDocuments(file.contents)
                result.stdout = "Valid YAML: \(documents.count) document\(documents.count == 1 ? "" : "s")\n\n"
                    + documents.enumerated().map { "# document \($0.offset + 1)\n\($0.element)" }.joined(separator: "\n---\n") + "\n"
                result.exitCode = 0
            } catch let error as YAMLError {
                result.outcome = .exitFailure
                result.exitCode = 1
                result.stderr = "YAML error — \(error)\n"
                result.diagnostics = [Diagnostic(file: file.name, line: error.line, severity: .error, message: error.message)]
            } catch {}
        } else {
            let instructions = Self.dockerInstructions(file.contents)
            result.stdout = "\(instructions.count) instruction\(instructions.count == 1 ? "" : "s")\n"
                + instructions.enumerated().map { "\($0.offset + 1). \($0.element.keyword) \($0.element.arguments)" }.joined(separator: "\n") + "\n"
            if let first = instructions.first, !["FROM", "ARG"].contains(first.keyword) {
                result.stderr = "A Dockerfile must start with FROM (only ARG may come before it).\n"
                result.outcome = .exitFailure
                result.exitCode = 1
            } else { result.exitCode = 0 }
        }
        if !result.stdout.isEmpty { onOutput(.stdout(result.stdout)) }
        if !result.stderr.isEmpty { onOutput(.stderr(result.stderr)) }
        return result
    }

    static func isYAML(_ name: String) -> Bool { name.hasSuffix(".yml") || name.hasSuffix(".yaml") }

    /// Dockerfile instructions with line continuations joined.
    static func dockerInstructions(_ text: String) -> [(keyword: String, arguments: String)] {
        var out: [(String, String)] = []
        var pending = ""
        for raw in text.components(separatedBy: "\n") {
            let line = raw.trimmingCharacters(in: .whitespaces)
            if pending.isEmpty && (line.isEmpty || line.hasPrefix("#")) { continue }
            if line.hasSuffix("\\") { pending += line.dropLast() + " "; continue }
            let full = (pending + line).trimmingCharacters(in: .whitespaces)
            pending = ""
            guard let space = full.firstIndex(where: \.isWhitespace) else { out.append((full.uppercased(), "")); continue }
            out.append((full[..<space].uppercased(), full[space...].trimmingCharacters(in: .whitespaces)))
        }
        return out
    }

    /// One `@@yaml` assertion: `path == value`, `path != value`, `path ~ regex`, `path exists`, `path count N`.
    static func check(_ assertion: String, in documents: [YAMLValue]) -> String? {
        var text = assertion.trimmingCharacters(in: .whitespaces)
        var docIndex = 0
        if let m = text.firstMatch(of: /^doc\[(\d+)\]\s+/) { docIndex = Int(m.1) ?? 0; text = String(text[m.range.upperBound...]) }
        guard docIndex < documents.count else { return String(localized: "Expected at least \(docIndex + 1) YAML document(s).") }
        let doc = documents[docIndex]
        let parts = text.split(separator: " ", maxSplits: 2).map(String.init)
        guard parts.count >= 2 else { return String(localized: "Invalid check “\(assertion)”.") }
        let path = parts[0], op = parts[1], expected = parts.count > 2 ? parts[2] : ""
        let value = doc.value(at: path)
        switch op {
        case "exists": return value == nil ? String(localized: "Missing “\(path)”.") : nil
        case "missing": return value == nil ? nil : "“\(path)” should not be set."
        case "count":
            let n: Int? = switch value { case .list(let l)?: l.count; case .map(let m)?: m.count; default: nil }
            return n == Int(expected) ? nil : "“\(path)” should have \(expected) item(s)\(n.map { ", found \($0)" } ?? "")."
        case "==", "!=", "~":
            guard case .scalar(let actual)? = value else { return String(localized: "Missing “\(path)” (expected \(expected)).") }
            let unquoted = expected.count >= 2 && expected.hasPrefix("\"") && expected.hasSuffix("\"") ? String(expected.dropFirst().dropLast()) : expected
            switch op {
            case "==": return actual == unquoted ? nil : "“\(path)” is “\(actual)”, expected “\(unquoted)”."
            case "!=": return actual != unquoted ? nil : "“\(path)” should not be “\(unquoted)”."
            default:
                guard let regex = try? Regex(unquoted) else { return String(localized: "Invalid pattern in check.") }
                return actual.contains(regex) ? nil : "“\(path)” is “\(actual)”, which doesn't match what's required."
            }
        default: return String(localized: "Unknown operator “\(op)”.")
        }
    }
}
