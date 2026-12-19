import SwiftUI
import WebKit

/// One shell session for the Code playground's Terminal panel. The shell outlives the view; when the
/// panel is shown again the recent output is replayed into the new xterm.js instance.
@MainActor
@Observable
final class TerminalSession {
    private(set) var isRunning = false
    private(set) var status: String?
    private(set) var directory: URL?
    @ObservationIgnored private var terminal: PseudoTerminal?
    @ObservationIgnored weak var webView: WKWebView?
    @ObservationIgnored private var pending = Data()
    @ObservationIgnored private var replay = Data()
    @ObservationIgnored private var flushScheduled = false
    @ObservationIgnored private var size = (columns: 80, rows: 24)

    func start(directory: URL, mode: ExecutionMode, limits: ExecutionLimits) {
        stop()
        self.directory = directory
        replay = Data()
        status = nil
        let terminal = PseudoTerminal(
            onOutput: { [weak self] data in Task { @MainActor in self?.receive(data) } },
            onExit: { [weak self] code in Task { @MainActor in self?.exited(code) } })
        do {
            try terminal.start(directory: directory.path, mode: mode, limits: limits, columns: size.columns, rows: size.rows)
            self.terminal = terminal
            isRunning = true
            let note = mode == .sandboxed
                ? String(localized: "Sandboxed shell in \(directory.lastPathComponent): no network, files outside this folder are read-only or hidden.")
                : String(localized: "Host shell in \(directory.lastPathComponent): commands run with your user permissions.")
            receive(Data("\u{1B}[2m\(note)\u{1B}[0m\r\n".utf8))
        } catch {
            status = "\(error)"
        }
    }

    func stop() {
        terminal?.terminate()
        terminal = nil
        isRunning = false
    }

    func input(_ text: String) { terminal?.write(text) }

    func resize(columns: Int, rows: Int) {
        size = (columns, rows)
        terminal?.resize(columns: columns, rows: rows)
    }

    /// Re-sends recent output to a freshly created web view.
    func attach(_ web: WKWebView) {
        webView = web
        if !replay.isEmpty { send(replay) }
    }

    private func exited(_ code: Int32) {
        isRunning = false
        terminal = nil
        status = String(localized: "Shell exited (\(code)). Press Restart to open a new one.")
        receive(Data("\r\n\u{1B}[2m[process exited with code \(code)]\u{1B}[0m\r\n".utf8))
    }

    private func receive(_ data: Data) {
        replay.append(data)
        if replay.count > 256_000 { replay = replay.suffix(200_000) }
        pending.append(data)
        guard !flushScheduled else { return }
        flushScheduled = true
        Task { @MainActor in
            try? await Task.sleep(for: .milliseconds(12))
            self.flushScheduled = false
            let chunk = self.pending
            self.pending = Data()
            self.send(chunk)
        }
    }

    private func send(_ data: Data) {
        guard let webView, !data.isEmpty else { return }
        webView.evaluateJavaScript("window.DPTerm && DPTerm.write('\(data.base64EncodedString())')")
    }
}

struct TerminalView: NSViewRepresentable {
    let session: TerminalSession
    @Environment(\.colorScheme) private var colorScheme

    func makeCoordinator() -> Coordinator { Coordinator(session: session) }

    func makeNSView(context: Context) -> WKWebView {
        let configuration = WKWebViewConfiguration()
        configuration.websiteDataStore = .nonPersistent()
        configuration.userContentController.add(WeakScriptHandler(context.coordinator), name: "terminal")
        let web = WKWebView(frame: .zero, configuration: configuration)
        web.setValue(false, forKey: "drawsBackground")
        context.coordinator.webView = web
        if let url = Bundle.main.url(forResource: "terminal", withExtension: "html", subdirectory: "Terminal") {
            web.loadFileURL(url, allowingReadAccessTo: url.deletingLastPathComponent())
        }
        return web
    }

    func updateNSView(_ web: WKWebView, context: Context) {
        context.coordinator.dark = colorScheme == .dark
        if context.coordinator.ready { context.coordinator.configure() }
    }

    static func dismantleNSView(_ web: WKWebView, coordinator: Coordinator) {
        web.configuration.userContentController.removeScriptMessageHandler(forName: "terminal")
    }

    @MainActor
    final class Coordinator: NSObject, WKScriptMessageHandler {
        let session: TerminalSession
        weak var webView: WKWebView?
        var ready = false
        var dark = false
        private var configuredDark: Bool?

        init(session: TerminalSession) { self.session = session }

        func configure() {
            guard configuredDark != dark else { return }
            configuredDark = dark
            webView?.evaluateJavaScript("DPTerm.configure({ dark: \(dark) })")
        }

        func userContentController(_ controller: WKUserContentController, didReceive message: WKScriptMessage) {
            guard let body = message.body as? [String: Any], let type = body["type"] as? String else { return }
            switch type {
            case "ready":
                ready = true
                configure()
                if let web = webView { session.attach(web) }
                if let cols = body["cols"] as? Int, let rows = body["rows"] as? Int { session.resize(columns: cols, rows: rows) }
                webView?.evaluateJavaScript("DPTerm.focus()")
            case "input":
                if let data = body["data"] as? String { session.input(data) }
            case "resize":
                if let cols = body["cols"] as? Int, let rows = body["rows"] as? Int { session.resize(columns: cols, rows: rows) }
            default: break
            }
        }
    }
}
