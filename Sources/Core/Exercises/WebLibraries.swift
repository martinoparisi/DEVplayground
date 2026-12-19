import Foundation
import WebKit

/// Serves the bundled, offline web libraries to previews as `dplib://<name>.js`
/// (React, React Native for Web, JSX via Sucrase, GraphQL, Tailwind). Nothing is downloaded.
@MainActor
final class WebLibraries: NSObject, WKURLSchemeHandler {
    static let scheme = "dplib"
    static let shared = WebLibraries()
    /// Resources/WebLibs; set by the app (bundle) and the tests (source tree).
    nonisolated(unsafe) static var directory: URL?

    static let catalog: [(file: String, summary: String)] = [
        ("react.js", "React 19 + ReactDOM (globals React, ReactDOM)"),
        ("jsx.js", "Runs <script type=\"text/jsx\"> with JSX, TypeScript and imports"),
        ("react-native.js", "React Native for Web (global ReactNative; needs react.js)"),
        ("graphql.js", "graphql-js (global graphql)"),
        ("tailwind.js", "Tailwind CSS v4 browser build: utility classes compiled in the page"),
    ]

    /// Installs the scheme handler and the practice-server globals on a configuration.
    static func configure(_ configuration: WKWebViewConfiguration) {
        configuration.setURLSchemeHandler(shared, forURLScheme: scheme)
        let api = PracticeServer.shared.baseURL.map { "'\($0)'" } ?? "null"
        let ws = PracticeServer.shared.webSocketURL.map { "'\($0)'" } ?? "null"
        configuration.userContentController.addUserScript(WKUserScript(
            source: "window.PRACTICE_API = \(api); window.PRACTICE_WS = \(ws);",
            injectionTime: .atDocumentStart, forMainFrameOnly: false))
        // Lets <script type="text/jsx" src="app.jsx"> read sibling files; WebKit still limits reads to the project folder.
        configuration.preferences.setValue(true, forKey: "allowFileAccessFromFileURLs")
    }

    func webView(_ webView: WKWebView, start task: any WKURLSchemeTask) {
        guard let url = task.request.url, let host = url.host(), let directory = Self.directory,
              Self.catalog.contains(where: { $0.file == host }),
              let data = try? Data(contentsOf: directory.appendingPathComponent(host)) else {
            task.didFailWithError(URLError(.fileDoesNotExist))
            return
        }
        let response = HTTPURLResponse(url: url, statusCode: 200, httpVersion: "HTTP/1.1",
                                       headerFields: ["Content-Type": "text/javascript; charset=utf-8", "Access-Control-Allow-Origin": "*"])!
        task.didReceive(response)
        task.didReceive(data)
        task.didFinish()
    }

    func webView(_ webView: WKWebView, stop task: any WKURLSchemeTask) {}
}
