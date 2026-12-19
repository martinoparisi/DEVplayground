import Foundation
import Testing
import WebKit

@Suite("Code formatting")
struct FormatterTests {
    @Test func clangFormatFormatsC() async throws {
        let result = await CodeFormatter.format("int main(){int x=1;if(x){return 0;}}", language: "c")
        guard case .formatted(let text) = result else { Issue.record("\(result)"); return }
        #expect(text.contains("int main() {\n    int x = 1;"))
    }

    @Test func swiftFormatFormatsSwift() async throws {
        let result = await CodeFormatter.format("let x=[1,2,3]\nfor i in x{print(i)}\n", language: "swift")
        guard case .formatted(let text) = result else { Issue.record("\(result)"); return }
        #expect(text.contains("let x = [1, 2, 3]"))
    }

    @Test func syntaxErrorsAreReportedNotApplied() async {
        let result = await CodeFormatter.format("let x = [1, 2\n", language: "swift")
        if case .formatted = result { Issue.record("should not format invalid code") }
    }

    @Test func languagesWithoutToolsFallBack() async {
        #expect(await CodeFormatter.format("x", language: "asm") == .unavailable("No formatter for asm; the file was re-indented instead."))
    }

    @MainActor
    @Test func prettierBundleLoadsUnderEditorCSP() async throws {
        let editor = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent().appendingPathComponent("Resources/Editor")
        let web = WKWebView(frame: .zero, configuration: WKWebViewConfiguration())
        web.loadFileURL(editor.appendingPathComponent("editor.html"), allowingReadAccessTo: editor)
        for _ in 0..<100 where web.isLoading { try await Task.sleep(for: .milliseconds(50)) }
        let script = """
            await new Promise((resolve, reject) => { const s = document.createElement('script'); s.src = 'formatter.js'; s.onload = resolve; s.onerror = reject; document.head.append(s); });
            const js = await DPFormat.format('const a={b:1,c:[1,2]}', 'javascript', 2);
            const sql = await DPFormat.format('select a,b from t where a>1', 'sql', 2);
            return js + '|' + sql;
            """
        let value = try await web.callAsyncJavaScript(script, arguments: [:], contentWorld: .page) as? String
        #expect(value?.hasPrefix("const a = { b: 1, c: [1, 2] };\n|SELECT") == true, "\(value ?? "nil")")
    }
}
