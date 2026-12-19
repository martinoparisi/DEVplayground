import AppKit
import SwiftUI

/// Lightweight native highlighter for read-only code (lessons, solutions, library).
/// Editable code uses CodeMirror; this avoids a web view per static snippet.
enum SyntaxHighlighter {
    private struct Grammar {
        let keywords: Set<String>
        let lineComment: [String]
        let blockComment: (String, String)?
        let stringDelimiters: [Character]
    }

    private static func cLike(_ kw: Set<String>) -> Grammar {
        Grammar(keywords: kw, lineComment: ["//"], blockComment: ("/*", "*/"), stringDelimiters: ["\"", "'"])
    }

    private static func grammar(_ language: String) -> Grammar? {
        switch language.lowercased() {
        case "python", "py":
            return Grammar(keywords: ["False", "None", "True", "and", "as", "assert", "async", "await", "break", "class", "continue", "def", "del", "elif", "else", "except", "finally", "for", "from", "global", "if", "import", "in", "is", "lambda", "nonlocal", "not", "or", "pass", "raise", "return", "try", "while", "with", "yield", "match", "case", "self", "print", "len", "range", "int", "str", "float", "list", "dict", "set", "tuple", "bool", "input"], lineComment: ["#"], blockComment: nil, stringDelimiters: ["\"", "'"])
        case "javascript", "js", "typescript", "ts", "jsx", "tsx":
            return Grammar(keywords: ["async", "await", "break", "case", "catch", "class", "const", "continue", "default", "delete", "do", "else", "export", "extends", "false", "finally", "for", "function", "if", "import", "in", "instanceof", "let", "new", "null", "of", "return", "static", "super", "switch", "this", "throw", "true", "try", "typeof", "undefined", "var", "void", "while", "yield", "interface", "type", "enum", "implements", "readonly", "private", "public", "protected", "as", "number", "string", "boolean", "any", "unknown", "never", "keyof", "console"], lineComment: ["//"], blockComment: ("/*", "*/"), stringDelimiters: ["\"", "'", "`"])
        case "c", "cpp", "c++", "h":
            return cLike(["auto", "bool", "break", "case", "char", "class", "const", "constexpr", "continue", "default", "delete", "do", "double", "else", "enum", "extern", "false", "float", "for", "if", "include", "inline", "int", "long", "namespace", "new", "nullptr", "NULL", "private", "public", "return", "short", "signed", "sizeof", "static", "std", "struct", "switch", "template", "this", "true", "typedef", "unsigned", "using", "void", "while", "size_t", "printf", "scanf", "malloc", "free"])
        case "java", "kotlin", "kt":
            return cLike(["abstract", "boolean", "break", "case", "catch", "class", "continue", "default", "do", "double", "else", "enum", "extends", "final", "for", "if", "implements", "import", "int", "interface", "long", "new", "null", "package", "private", "protected", "public", "return", "static", "String", "super", "switch", "this", "throw", "throws", "true", "false", "try", "void", "while", "var", "val", "fun", "when", "record"])
        case "swift":
            return cLike(["actor", "as", "async", "await", "break", "case", "catch", "class", "continue", "default", "defer", "do", "else", "enum", "extension", "false", "for", "func", "guard", "if", "import", "in", "init", "let", "nil", "private", "protocol", "public", "return", "self", "static", "struct", "switch", "throw", "throws", "true", "try", "var", "where", "while", "some", "any", "Int", "String", "Double", "Bool", "print"])
        case "go":
            return cLike(["break", "case", "chan", "const", "continue", "default", "defer", "else", "fallthrough", "for", "func", "go", "goto", "if", "import", "interface", "map", "package", "range", "return", "select", "struct", "switch", "type", "var", "nil", "true", "false", "int", "string", "error"])
        case "rust", "rs":
            return cLike(["as", "break", "const", "continue", "crate", "else", "enum", "false", "fn", "for", "if", "impl", "in", "let", "loop", "match", "mod", "move", "mut", "pub", "ref", "return", "self", "Self", "static", "struct", "trait", "true", "type", "use", "where", "while", "String", "Vec", "Option", "Some", "None", "Ok", "Err", "println"])
        case "php":
            return Grammar(keywords: ["echo", "function", "return", "if", "else", "elseif", "foreach", "for", "while", "as", "class", "new", "public", "private", "true", "false", "null", "array"], lineComment: ["//", "#"], blockComment: ("/*", "*/"), stringDelimiters: ["\"", "'"])
        case "bash", "sh", "shell", "zsh":
            return Grammar(keywords: ["if", "then", "else", "elif", "fi", "for", "in", "do", "done", "while", "case", "esac", "function", "return", "echo", "export", "local", "read", "cd", "ls", "git", "mkdir", "rm", "cp", "mv", "cat", "grep", "sudo", "docker", "kubectl", "npm", "brew"], lineComment: ["#"], blockComment: nil, stringDelimiters: ["\"", "'"])
        case "sql", "sqlite":
            return Grammar(keywords: Set(["SELECT", "FROM", "WHERE", "AND", "OR", "NOT", "INSERT", "INTO", "VALUES", "UPDATE", "SET", "DELETE", "CREATE", "TABLE", "PRIMARY", "KEY", "FOREIGN", "REFERENCES", "JOIN", "LEFT", "RIGHT", "INNER", "OUTER", "ON", "GROUP", "BY", "ORDER", "HAVING", "LIMIT", "OFFSET", "AS", "DISTINCT", "COUNT", "SUM", "AVG", "MIN", "MAX", "NULL", "IS", "IN", "LIKE", "BETWEEN", "CASE", "WHEN", "THEN", "ELSE", "END", "INDEX", "DROP", "ALTER", "ADD", "INTEGER", "TEXT", "REAL", "DEFAULT", "UNIQUE", "CHECK", "WITH", "UNION", "ALL", "DESC", "ASC", "EXISTS", "BEGIN", "COMMIT", "ROLLBACK", "VIEW"].flatMap { [$0, $0.lowercased()] }), lineComment: ["--"], blockComment: ("/*", "*/"), stringDelimiters: ["'", "\""])
        case "html", "xml", "css", "asm", "s", "assembly", "yaml", "yml", "json", "dockerfile", "graphql":
            return Grammar(keywords: [], lineComment: language == "css" ? [] : (language == "asm" || language == "s" ? ["//", ";"] : ["#"]), blockComment: language == "html" || language == "xml" ? ("<!--", "-->") : ("/*", "*/"), stringDelimiters: ["\"", "'"])
        default:
            return nil
        }
    }

    static func highlight(_ code: String, language: String) -> AttributedString {
        var result = AttributedString(code)
        guard let grammar = grammar(language) else { return result }
        let chars = Array(code)
        var tokens: [(Range<Int>, Color)] = []
        var i = 0

        func matches(_ s: String, at index: Int) -> Bool {
            let pattern = Array(s)
            guard index + pattern.count <= chars.count else { return false }
            return Array(chars[index..<index + pattern.count]) == pattern
        }

        while i < chars.count {
            let c = chars[i]
            if let lc = grammar.lineComment.first(where: { matches($0, at: i) }), !(lc == "#" && language.lowercased() == "css") {
                let start = i
                while i < chars.count, chars[i] != "\n" { i += 1 }
                tokens.append((start..<i, comment))
                continue
            }
            if let (open, close) = grammar.blockComment, matches(open, at: i) {
                let start = i
                i += open.count
                while i < chars.count, !matches(close, at: i) { i += 1 }
                i = min(chars.count, i + close.count)
                tokens.append((start..<i, comment))
                continue
            }
            if grammar.stringDelimiters.contains(c) {
                let start = i
                i += 1
                while i < chars.count, chars[i] != c {
                    if chars[i] == "\\" { i += 1 }
                    if chars[i < chars.count ? i : chars.count - 1] == "\n" && c != "`" { break }
                    i += 1
                }
                i = min(chars.count, i + 1)
                tokens.append((start..<i, string))
                continue
            }
            if c.isNumber, i == 0 || !(chars[i - 1].isLetter || chars[i - 1] == "_") {
                let start = i
                while i < chars.count, chars[i].isNumber || chars[i] == "." || chars[i] == "_" || chars[i].isHexDigit || chars[i] == "x" { i += 1 }
                tokens.append((start..<i, number))
                continue
            }
            if c.isLetter || c == "_" {
                let start = i
                while i < chars.count, chars[i].isLetter || chars[i].isNumber || chars[i] == "_" { i += 1 }
                let word = String(chars[start..<i])
                if grammar.keywords.contains(word) {
                    tokens.append((start..<i, keyword))
                } else if i < chars.count, chars[i] == "(" {
                    tokens.append((start..<i, function))
                } else if word.first?.isUppercase == true, language != "sql" {
                    tokens.append((start..<i, type))
                }
                continue
            }
            if c == "<", language == "html" || language == "xml" {
                let start = i
                i += 1
                if i < chars.count, chars[i] == "/" { i += 1 }
                while i < chars.count, chars[i].isLetter || chars[i].isNumber || chars[i] == "-" { i += 1 }
                tokens.append((start..<i, keyword))
                continue
            }
            i += 1
        }

        // Map character offsets to AttributedString indices.
        let indices = Array(result.characters.indices) + [result.endIndex]
        for (range, color) in tokens where range.upperBound <= chars.count {
            result[indices[range.lowerBound]..<indices[range.upperBound]].foregroundColor = color
        }
        return result
    }

    private static func dynamic(_ light: NSColor, _ dark: NSColor) -> Color {
        Color(nsColor: NSColor(name: nil) { $0.bestMatch(from: [.darkAqua, .aqua]) == .darkAqua ? dark : light })
    }

    private static let keyword = dynamic(NSColor(srgbRed: 0.61, green: 0.14, blue: 0.58, alpha: 1), NSColor(srgbRed: 1, green: 0.48, blue: 0.7, alpha: 1))
    private static let string = dynamic(NSColor(srgbRed: 0.77, green: 0.1, blue: 0.09, alpha: 1), NSColor(srgbRed: 1, green: 0.51, blue: 0.44, alpha: 1))
    private static let comment = dynamic(NSColor(srgbRed: 0.44, green: 0.5, blue: 0.55, alpha: 1), NSColor(srgbRed: 0.5, green: 0.55, blue: 0.6, alpha: 1))
    private static let number = dynamic(NSColor(srgbRed: 0.11, green: 0, blue: 0.81, alpha: 1), NSColor(srgbRed: 0.85, green: 0.79, blue: 0.49, alpha: 1))
    private static let function = dynamic(NSColor(srgbRed: 0.2, green: 0.43, blue: 0.45, alpha: 1), NSColor(srgbRed: 0.4, green: 0.72, blue: 0.64, alpha: 1))
    private static let type = dynamic(NSColor(srgbRed: 0.04, green: 0.31, blue: 0.47, alpha: 1), NSColor(srgbRed: 0.36, green: 0.85, blue: 1, alpha: 1))
}
