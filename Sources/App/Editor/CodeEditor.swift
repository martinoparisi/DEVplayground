import SwiftUI
import WebKit

/// CodeMirror 6 editor hosted in a WKWebView. Keeps one editor state per `documentID`
/// (so switching tabs preserves undo history) and reports every edit through `onChange`.
struct CodeEditor: NSViewRepresentable {
    let documentID: String
    let language: String
    let text: String
    var diagnostics: [Diagnostic] = []
    var readOnly = false
    var sqlSchema: [String: [String]]? = nil
    var onChange: (_ documentID: String, _ text: String) -> Void
    var onRun: (() -> Void)? = nil
    var onSave: (() -> Void)? = nil
    var onCursor: ((Int, Int) -> Void)? = nil
    /// Lets the owner trigger editor commands (find, format, focus, insert).
    var controller: CodeEditorController? = nil
    /// Called after Format: nil when the file was formatted, otherwise an explanation.
    var onFormat: ((String?) -> Void)? = nil


    @Environment(AppModel.self) private var model
    @Environment(\.colorScheme) private var colorScheme

    func makeCoordinator() -> Coordinator { Coordinator() }

    func makeNSView(context: Context) -> WKWebView {
        let configuration = WKWebViewConfiguration()
        configuration.userContentController.add(WeakScriptHandler(context.coordinator), name: "editor")
        configuration.websiteDataStore = .nonPersistent()
        let web = WKWebView(frame: .zero, configuration: configuration)
        web.setValue(false, forKey: "drawsBackground")
        web.allowsMagnification = false
        context.coordinator.webView = web
        if let url = Bundle.main.url(forResource: "editor", withExtension: "html", subdirectory: "Editor") {
            web.loadFileURL(url, allowingReadAccessTo: url.deletingLastPathComponent())
        }
        return web
    }

    func updateNSView(_ web: WKWebView, context: Context) {
        controller?.coordinator = context.coordinator
        context.coordinator.update(self, theme: model.editorTheme(colorScheme), settings: model.settings)
    }

    static func dismantleNSView(_ web: WKWebView, coordinator: Coordinator) {
        web.configuration.userContentController.removeScriptMessageHandler(forName: "editor")
    }

    @MainActor
    final class Coordinator: NSObject, WKScriptMessageHandler {
        weak var webView: WKWebView?
        private var parent: CodeEditor?
        private var ready = false
        private var pending: [String] = []
        private var currentID: String?
        private var currentLanguage: String?
        private var knownText: [String: String] = [:]
        private var lastConfig: [String: AnyHashable] = [:]
        private var lastDiagnostics: [Diagnostic]?
        private var lastSchema: [String: [String]]?

        func update(_ editor: CodeEditor, theme: String, settings: AppSettings) {
            parent = editor
            let config: [String: AnyHashable] = [
                "theme": theme, "fontSize": settings.editorFontSize, "tabSize": settings.tabSize,
                "wrap": settings.lineWrapping, "readOnly": editor.readOnly,
            ]
            if config != lastConfig {
                lastConfig = config
                call("configure", config)
            }
            if editor.documentID != currentID || editor.language != currentLanguage {
                currentID = editor.documentID
                currentLanguage = editor.language
                knownText[editor.documentID] = editor.text
                lastDiagnostics = nil
                call("open", ["id": editor.documentID, "text": editor.text, "language": editor.language])
            } else if knownText[editor.documentID] != editor.text {
                knownText[editor.documentID] = editor.text
                call("setText", ["id": editor.documentID, "text": editor.text])
            }
            if editor.diagnostics != lastDiagnostics {
                lastDiagnostics = editor.diagnostics
                let items = editor.diagnostics.map { d -> [String: Any] in
                    var item: [String: Any] = ["line": d.line, "severity": d.severity.rawValue, "message": d.message]
                    if let c = d.column { item["column"] = c }
                    return item
                }
                call("setDiagnostics", ["id": editor.documentID, "items": items])
            }
            if let schema = editor.sqlSchema, schema != lastSchema {
                lastSchema = schema
                call("setSQLSchema", ["schema": schema])
            }
        }

        func call(_ method: String, _ argument: Any = [String: Any]()) {
            guard let data = try? JSONSerialization.data(withJSONObject: argument),
                  let json = String(data: data, encoding: .utf8) else { return }
            let script = "window.DP && window.DP.\(method)(\(json));"
            if ready { webView?.evaluateJavaScript(script) } else { pending.append(script) }
        }

        func userContentController(_ controller: WKUserContentController, didReceive message: WKScriptMessage) {
            guard let body = message.body as? [String: Any], let type = body["type"] as? String else { return }
            switch type {
            case "ready":
                ready = true
                pending.forEach { webView?.evaluateJavaScript($0) }
                pending.removeAll()
            case "change":
                guard let id = body["id"] as? String, let text = body["text"] as? String else { return }
                knownText[id] = text
                parent?.onChange(id, text)
            case "run": parent?.onRun?()
            case "save": parent?.onSave?()
            case "cursor":
                if let line = body["line"] as? Int, let column = body["column"] as? Int { parent?.onCursor?(line, column) }
            case "formatResult":
                parent?.onFormat?(body["message"] as? String)
            case "formatRequest":
                guard let id = body["id"] as? String, let text = body["text"] as? String, let language = body["language"] as? String else { return }
                Task { @MainActor in
                    switch await CodeFormatter.format(text, language: language) {
                    case .formatted(let output):
                        self.call("applyFormatted", ["id": id, "text": output])
                        self.parent?.onFormat?(nil)
                    case .unavailable(let message):
                        self.call("reindent")
                        self.parent?.onFormat?(message)
                    case .failed(let message):
                        self.parent?.onFormat?(message)
                    }
                }
            default: break
            }
        }
    }
}

@MainActor
final class CodeEditorController {
    fileprivate weak var coordinator: CodeEditor.Coordinator?
    func find() { coordinator?.call("find") }
    func format() { coordinator?.call("format") }
    func focus() { coordinator?.call("focus") }
    func insert(_ text: String) { coordinator?.call("insert", ["text": text]) }
    func goToLine(_ line: Int) { coordinator?.call("goToLine", ["line": line]) }
}

/// Breaks the retain cycle WKUserContentController → handler → web view.
final class WeakScriptHandler: NSObject, WKScriptMessageHandler {
    private weak var target: (any WKScriptMessageHandler)?
    init(_ target: any WKScriptMessageHandler) { self.target = target }
    func userContentController(_ controller: WKUserContentController, didReceive message: WKScriptMessage) {
        target?.userContentController(controller, didReceive: message)
    }
}
