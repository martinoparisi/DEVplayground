import SwiftUI
import WebKit

struct WebConsoleMessage: Identifiable, Hashable {
    enum Level: String { case log, info, warn, error }
    let id = UUID()
    let level: Level
    let text: String
}

/// Renders HTML in a WKWebView and forwards console output and uncaught errors.
/// WebKit runs page scripts in its own sandboxed content process.
struct WebPreview: NSViewRepresentable {
    enum Source: Equatable {
        case html(String)
        /// A file inside a project folder; `root` grants read access for relative links.
        case file(URL, root: URL, revision: Int)
    }

    let source: Source
    @Binding var console: [WebConsoleMessage]

    static let bridgeScript = """
    (function() {
      const send = (level, args) => {
        try {
          const text = Array.from(args).map(a => {
            if (typeof a === 'string') return a;
            try { return JSON.stringify(a); } catch (e) { return String(a); }
          }).join(' ');
          window.webkit.messageHandlers.console.postMessage({ level, text });
        } catch (e) {}
      };
      ['log', 'info', 'warn', 'error'].forEach(level => {
        const original = console[level];
        console[level] = function() { send(level, arguments); original.apply(console, arguments); };
      });
      window.addEventListener('error', e => send('error', [e.message + (e.lineno ? ' (line ' + e.lineno + ')' : '')]));
      window.addEventListener('unhandledrejection', e => send('error', ['Unhandled promise rejection: ' + (e.reason && e.reason.message || e.reason)]));
    })();
    """

    func makeCoordinator() -> Coordinator { Coordinator(console: $console) }

    func makeNSView(context: Context) -> WKWebView {
        let configuration = WKWebViewConfiguration()
        configuration.websiteDataStore = .nonPersistent()
        WebLibraries.configure(configuration)
        configuration.userContentController.addUserScript(WKUserScript(source: Self.bridgeScript, injectionTime: .atDocumentStart, forMainFrameOnly: false))
        configuration.userContentController.add(WeakScriptHandler(context.coordinator), name: "console")
        let web = WKWebView(frame: .zero, configuration: configuration)
        web.isInspectable = true
        return web
    }

    func updateNSView(_ web: WKWebView, context: Context) {
        context.coordinator.console = $console
        guard context.coordinator.lastSource != source else { return }
        context.coordinator.lastSource = source
        console = []
        switch source {
        case .html(let html):
            web.loadHTMLString(html, baseURL: nil)
        case .file(let url, let root, _):
            web.loadFileURL(url, allowingReadAccessTo: root)
        }
    }

    static func dismantleNSView(_ web: WKWebView, coordinator: Coordinator) {
        web.configuration.userContentController.removeScriptMessageHandler(forName: "console")
    }

    @MainActor
    final class Coordinator: NSObject, WKScriptMessageHandler {
        var console: Binding<[WebConsoleMessage]>
        var lastSource: Source?
        init(console: Binding<[WebConsoleMessage]>) { self.console = console }

        func userContentController(_ controller: WKUserContentController, didReceive message: WKScriptMessage) {
            guard let body = message.body as? [String: Any], let text = body["text"] as? String else { return }
            let level = WebConsoleMessage.Level(rawValue: body["level"] as? String ?? "log") ?? .log
            if console.wrappedValue.count < 500 { console.wrappedValue.append(WebConsoleMessage(level: level, text: text)) }
        }
    }
}

struct WebConsoleList: View {
    let messages: [WebConsoleMessage]

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 2) {
                ForEach(messages) { m in
                    HStack(alignment: .firstTextBaseline, spacing: Spacing.s) {
                        Image(systemName: m.level == .error ? "xmark.octagon.fill" : m.level == .warn ? "exclamationmark.triangle.fill" : "chevron.right")
                            .foregroundStyle(m.level == .error ? Palette.failure : m.level == .warn ? Palette.warning : .secondary)
                            .font(.caption)
                        Text(m.text).textSelection(.enabled)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
            }
            .font(.system(size: 12, design: .monospaced))
            .padding(Spacing.s)
        }
        .background(Palette.codeBackground)
    }
}
