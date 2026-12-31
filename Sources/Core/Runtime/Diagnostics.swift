import Foundation

/// Extracts line-level diagnostics from compiler and interpreter output so the editor can mark them.
enum DiagnosticParser {
    // clang / gcc / swiftc / javac:  main.c:3:5: error: message   |   Main.java:3: error: message
    nonisolated(unsafe) private static let compiler = /^(?<file>[^\s:][^:\n]*):(?<line>\d+):(?:(?<col>\d+):)?\s*(?<sev>fatal error|error|warning):\s*(?<msg>.+)$/
    // go:  ./main.go:5:2: undefined: x
    nonisolated(unsafe) private static let go = /^(?:\.\/)?(?<file>[\w.\/-]+\.go):(?<line>\d+):(?<col>\d+):\s*(?<msg>.+)$/
    // python traceback frame
    nonisolated(unsafe) private static let pythonFrame = /^\s*File "(?<file>[^"]+)", line (?<line>\d+)/
    // rust:  --> main.rs:3:5
    nonisolated(unsafe) private static let rustLocation = /^\s*-->\s*(?<file>[\w.\/-]+):(?<line>\d+):(?<col>\d+)/
    nonisolated(unsafe) private static let rustHeader = /^(?<sev>error|warning)(?:\[\w+\])?:\s*(?<msg>.+)$/
    // node / deno stack frames:  at foo (main.js:3:9)   |   at file:///…/main.ts:3:9
    nonisolated(unsafe) private static let stackFrame = /at (?:.*?\()?(?:file:\/\/)?(?<file>[\w.\/-]+\.(?:js|mjs|cjs|ts)):(?<line>\d+):(?<col>\d+)\)?/
    // node syntax error header:  main.js:3
    nonisolated(unsafe) private static let nodeHeader = /^(?<file>[\w.\/-]+\.(?:js|mjs|cjs|ts)):(?<line>\d+)$/
    nonisolated(unsafe) private static let errorLine = /^(?:Uncaught )?(?<msg>(?:\w+Error|Error|TS\d+ \[ERROR\]|error)\b.*)$/

    static func parse(_ output: String, files: [String]) -> [Diagnostic] {
        let known = Set(files)
        func isUserFile(_ f: String) -> Bool {
            let name = f.hasPrefix("./") ? String(f.dropFirst(2)) : f
            return known.isEmpty || known.contains(name) || known.contains((name as NSString).lastPathComponent)
        }
        func normalize(_ f: String) -> String { f.hasPrefix("./") ? String(f.dropFirst(2)) : f }

        let lines = output.components(separatedBy: "\n")
        var result: [Diagnostic] = []
        var rustPending: (Diagnostic.Severity, String)?
        var pyFrame: (String, Int)?
        var stackLocation: (String, Int, Int)?
        var headerLocation: (String, Int)?
        var errorMessage: String?

        for line in lines {
            if let m = line.wholeMatch(of: compiler), isUserFile(String(m.file)) {
                result.append(Diagnostic(file: normalize(String(m.file)), line: Int(m.line) ?? 1, column: m.col.flatMap { Int($0) },
                                         severity: m.sev == "warning" ? .warning : .error, message: String(m.msg)))
                continue
            }
            if let m = line.wholeMatch(of: go), isUserFile(String(m.file)) {
                result.append(Diagnostic(file: normalize(String(m.file)), line: Int(m.line) ?? 1, column: Int(m.col), severity: .error, message: String(m.msg)))
                continue
            }
            if let m = line.wholeMatch(of: rustHeader) { rustPending = (m.sev == "warning" ? .warning : .error, String(m.msg)); continue }
            if let m = line.firstMatch(of: rustLocation), let pending = rustPending, isUserFile(String(m.file)) {
                result.append(Diagnostic(file: normalize(String(m.file)), line: Int(m.line) ?? 1, column: Int(m.col), severity: pending.0, message: pending.1))
                rustPending = nil
                continue
            }
            if let m = line.firstMatch(of: pythonFrame), isUserFile(String(m.file)) {
                pyFrame = (normalize(String(m.file)), Int(m.line) ?? 1)
                continue
            }
            if let m = line.wholeMatch(of: nodeHeader), isUserFile(String(m.file)), headerLocation == nil {
                headerLocation = (normalize(String(m.file)), Int(m.line) ?? 1)
                continue
            }
            if let m = line.firstMatch(of: stackFrame), isUserFile(String(m.file)), stackLocation == nil {
                stackLocation = (normalize(String(m.file)), Int(m.line) ?? 1, Int(m.col) ?? 1)
                continue
            }
            let trimmed = line.trimmingCharacters(in: .whitespaces)
            if errorMessage == nil, let m = trimmed.wholeMatch(of: errorLine) { errorMessage = String(m.msg) }
        }

        // Interpreted languages report one location per failure.
        let message = errorMessage ?? lines.last { !$0.trimmingCharacters(in: .whitespaces).isEmpty }?.trimmingCharacters(in: .whitespaces) ?? "Error"
        if let frame = pyFrame {
            let last = lines.last { !$0.trimmingCharacters(in: .whitespaces).isEmpty && !$0.hasPrefix(" ") } ?? message
            result.append(Diagnostic(file: frame.0, line: frame.1, column: nil, severity: .error, message: last))
        } else if let loc = headerLocation ?? stackLocation.map({ ($0.0, $0.1) }) {
            result.append(Diagnostic(file: loc.0, line: loc.1, column: stackLocation?.2, severity: .error, message: message))
        }
        return result
    }
}

/// Turns common error messages into short beginner-friendly explanations.
enum ErrorExplainer {
    nonisolated(unsafe) private static let rules: [(pattern: Regex<AnyRegexOutput>, explanation: String)] = [
        (#"NameError: name '(\w+)' is not defined"#, "Python does not know the name used here. Check the spelling, and make sure the variable is assigned (or the function defined) before this line runs."),
        (#"IndentationError|TabError"#, "Python uses indentation to group code. Lines in the same block must be indented by the same amount, and a block is expected after a line ending with a colon."),
        (#"SyntaxError"#, "The code is not valid syntax, so it could not even start. Look at the marked line and the one before it for a missing bracket, colon, quote or comma."),
        (#"TypeError: can only concatenate str"#, "You tried to join text with a number using +. Convert the number first, e.g. str(n), or use an f-string."),
        (#"TypeError: unsupported operand type"#, "The operator does not work with these two types. Check the type of each value, e.g. with type(x)."),
        (#"TypeError: .* is not a function"#, "You are calling something that is not a function. Check the name and what the variable actually contains."),
        (#"TypeError: Cannot read properties of (undefined|null)"#, "You accessed a property on undefined/null. The object you expected does not exist at this point — log it to see its value."),
        (#"ReferenceError: (\w+) is not defined"#, "JavaScript cannot find this name. Check the spelling and that it is declared (let/const/function) in a scope visible here."),
        (#"ZeroDivisionError"#, "A division by zero happened. Check the divisor before dividing."),
        (#"IndexError"#, "An index is outside the valid range. Valid indexes go from 0 to len(sequence) - 1."),
        (#"KeyError"#, "The dictionary has no such key. Use `key in d` or `d.get(key)` to check first."),
        (#"AttributeError"#, "The object has no attribute or method with this name. Check its type and the spelling."),
        (#"ValueError: invalid literal for int\(\)"#, "int() received text that is not a whole number. Check the input, or strip spaces first."),
        (#"RecursionError|Maximum call stack size exceeded"#, "A function kept calling itself without reaching a base case."),
        (#"undeclared identifier|use of undeclared"#, "The compiler does not know this name: declare the variable (or include the right header) before using it."),
        (#"implicit declaration of function"#, "A function is used before it is declared. Add the right #include or a prototype above main."),
        (#"expected ';'"#, "A statement is missing its terminating semicolon — usually on the line before the marked one."),
        (#"cannot find .* in scope"#, "Swift cannot find this name in the current scope. Check the spelling and where it is declared."),
        (#"Type '.*' is not assignable to type"#, "TypeScript found a value whose type does not match the declared type."),
        (#"no such table"#, "The table does not exist in this database. Check the name, or create it first."),
        (#"no such column"#, "The column does not exist in the table you are querying. Inspect the schema panel for the exact names."),
        (#"UNIQUE constraint failed"#, "A row with the same unique value (often the primary key) already exists."),
        (#"FOREIGN KEY constraint failed"#, "The referenced row does not exist, or other rows still depend on the row you are deleting."),
        (#"NOT NULL constraint failed"#, "A required column was left empty."),
    ].compactMap { pattern, text in (try? Regex(pattern)).map { ($0, text) } }

    static func explain(_ output: String) -> String? {
        rules.first { output.contains($0.pattern) }.map { L($0.explanation) }
    }

    static func explain(_ outcome: ExecutionResult.Outcome, limits: ExecutionLimits) -> String? {
        switch outcome {
        case .timedOut: String(localized: "The program ran longer than \(Int(limits.wallSeconds)) s. Look for a loop whose condition never becomes false, or a program waiting for input.")
        case .memoryLimit: String(localized: "The program used more than \(limits.memoryMB) MB of memory — often a list or string growing inside an endless loop.")
        case .outputLimit: String(localized: "The program printed more than \(limits.outputKB) KB. A print inside an endless loop is the usual cause.")
        case .signaled(let s): String(localized: "The program crashed: \(SignalName.describe(s)).")
        default: nil
        }
    }
}
