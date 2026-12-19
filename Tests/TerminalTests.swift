import Foundation
import Testing

private final class Collector: @unchecked Sendable {
    private let lock = NSLock()
    private var data = Data()
    var exitCode: Int32?
    func append(_ d: Data) { lock.withLock { data.append(d) } }
    var text: String { lock.withLock { String(decoding: data, as: UTF8.self) } }
    func wait(for needle: String, timeout: Double = 8) async -> Bool {
        let deadline = Date().addingTimeInterval(timeout)
        while Date() < deadline {
            if text.contains(needle) { return true }
            try? await Task.sleep(for: .milliseconds(50))
        }
        return false
    }
}

@Suite("Terminal", .serialized)
struct TerminalTests {
    @Test func interactiveShellRunsCommandsAndHandlesControlC() async throws {
        let dir = FileManager.default.temporaryDirectory.appendingPathComponent("dp-term-\(UUID().uuidString)")
        try FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: dir) }
        let out = Collector()
        let terminal = PseudoTerminal(onOutput: { out.append($0) }, onExit: { out.exitCode = $0 })
        try terminal.start(directory: dir.path, mode: .sandboxed, limits: .default)
        defer { terminal.terminate() }

        terminal.write("echo $((6 * 7)) > answer.txt && cat answer.txt\n")
        #expect(await out.wait(for: "42\r\n"))
        #expect(FileManager.default.fileExists(atPath: dir.appendingPathComponent("answer.txt").path))

        terminal.write("sleep 30\n")
        try await Task.sleep(for: .milliseconds(400))
        terminal.write("\u{3}")
        terminal.write("echo after-interrupt\n")
        #expect(await out.wait(for: "after-interrupt\r\n", timeout: 5), "Ctrl-C did not stop sleep: \(out.text.suffix(300))")

        terminal.write("ls \(NSHomeDirectory())/Documents 2>&1 | head -1; echo done-home\n")
        #expect(await out.wait(for: "done-home"))
        #expect(out.text.contains("Operation not permitted"))

        terminal.write("exit 3\n")
        let deadline = Date().addingTimeInterval(5)
        while out.exitCode == nil && Date() < deadline { try await Task.sleep(for: .milliseconds(50)) }
        try? out.text.write(toFile: "/private/tmp/claude-501/-Users-mar7yyy-Documents--SITI-DEVplayground/5672ec55-350c-4ff0-b65a-8fda58c01d37/scratchpad/term.txt", atomically: true, encoding: .utf8)
        #expect(out.exitCode == 3, "\(out.text.suffix(400))")
    }
}
