import AppKit
import SwiftUI

struct HTTPHeaderField: Codable, Hashable, Identifiable {
    var id = UUID()
    var name: String
    var value: String
    var enabled = true
}

struct APIRequestDraft: Codable, Hashable, Identifiable {
    var id = UUID()
    var method: String
    var url: String
    var headers: [HTTPHeaderField]
    var body: String
    var sentAt = Date()
}

struct APIResponseInfo {
    var status: Int
    var headers: [(String, String)]
    var body: Data
    var duration: TimeInterval

    var bodyText: String {
        if let object = try? JSONSerialization.jsonObject(with: body, options: [.fragmentsAllowed]),
           let pretty = try? JSONSerialization.data(withJSONObject: object, options: [.prettyPrinted, .sortedKeys, .withoutEscapingSlashes, .fragmentsAllowed]) {
            return String(decoding: pretty, as: UTF8.self)
        }
        return String(data: body, encoding: .utf8) ?? "<\(body.count) bytes of binary data>"
    }
    var isJSON: Bool { (try? JSONSerialization.jsonObject(with: body, options: [.fragmentsAllowed])) != nil }
}

struct WebSocketLogEntry: Identifiable, Hashable {
    enum Kind { case sent, received, info, error }
    let id = UUID()
    let kind: Kind
    let text: String
    let date = Date()
}

/// HTTP and WebSocket client. Requests go out only when the learner presses Send/Connect;
/// the examples target the local practice server (127.0.0.1), which works offline.
@MainActor
@Observable
final class APIPlaygroundStore {
    enum Mode: String, CaseIterable { case http = "HTTP", webSocket = "WebSocket" }
    static let methods = ["GET", "POST", "PUT", "PATCH", "DELETE", "HEAD", "OPTIONS"]

    private weak var model: AppModel?
    var mode = Mode.http
    var method = "GET"
    var url = ""
    var headers: [HTTPHeaderField] = [HTTPHeaderField(name: "Accept", value: "application/json")]
    var body = ""
    private(set) var isSending = false
    private(set) var response: APIResponseInfo?
    private(set) var errorMessage: String?
    private(set) var history: [APIRequestDraft] = []
    private var task: Task<Void, Never>?

    var socketURL = ""
    var socketMessage = ""
    private(set) var socketLog: [WebSocketLogEntry] = []
    private(set) var socket: URLSessionWebSocketTask?
    private let session = URLSession(configuration: .ephemeral)

    init(model: AppModel) {
        self.model = model
        history = model.database.preference("api.history", as: [APIRequestDraft].self) ?? []
        url = (PracticeServer.shared.baseURL ?? "http://127.0.0.1") + "/todos"
        socketURL = PracticeServer.shared.webSocketURL ?? ""
    }

    var practiceBase: String { PracticeServer.shared.baseURL ?? "http://127.0.0.1" }

    struct Example: Identifiable {
        let id: String
        let method: String
        let path: String
        var body = ""
        var headers: [(String, String)] = []
    }

    static let examples: [Example] = [
        Example(id: String(localized: "List todos"), method: "GET", path: "/todos"),
        Example(id: String(localized: "Filter: completed todos of user 1"), method: "GET", path: "/todos?userId=1&completed=true"),
        Example(id: String(localized: "Sort and paginate"), method: "GET", path: "/todos?_sort=title&_order=asc&_limit=5&_page=1"),
        Example(id: String(localized: "One todo"), method: "GET", path: "/todos/1"),
        Example(id: String(localized: "Nested: todos of user 2"), method: "GET", path: "/users/2/todos"),
        Example(id: String(localized: "Create a todo"), method: "POST", path: "/todos", body: "{\n  \"title\": \"Learn REST\",\n  \"userId\": 1\n}"),
        Example(id: String(localized: "Invalid body (422)"), method: "POST", path: "/todos", body: "{\n  \"title\": \"\",\n  \"userId\": \"one\"\n}"),
        Example(id: String(localized: "Replace a todo (PUT)"), method: "PUT", path: "/todos/1", body: "{\n  \"title\": \"Read the HTTP chapter again\",\n  \"userId\": 1,\n  \"completed\": true\n}"),
        Example(id: String(localized: "Update one field (PATCH)"), method: "PATCH", path: "/todos/2", body: "{\n  \"completed\": true\n}"),
        Example(id: String(localized: "Delete a todo"), method: "DELETE", path: "/todos/3"),
        Example(id: String(localized: "Not found (404)"), method: "GET", path: "/todos/999"),
        Example(id: String(localized: "Protected route without token (401)"), method: "GET", path: "/secure"),
        Example(id: String(localized: "Protected route with Bearer token"), method: "GET", path: "/secure", headers: [("Authorization", "Bearer letmein")]),
        Example(id: String(localized: "Echo your request"), method: "POST", path: "/echo?lang=en", body: "{\n  \"hello\": \"world\"\n}", headers: [("X-Custom", "42")]),
        Example(id: String(localized: "Slow response (1.5 s)"), method: "GET", path: "/delay/1500"),
        Example(id: String(localized: "GraphQL query"), method: "POST", path: "/graphql",
                body: "{\n  \"query\": \"{ authors { name books { title year } } }\"\n}"),
        Example(id: String(localized: "GraphQL mutation with variables"), method: "POST", path: "/graphql",
                body: "{\n  \"query\": \"mutation Add($book: NewBook!) { addBook(input: $book) { id title author { name } } }\",\n  \"variables\": { \"book\": { \"title\": \"Compilers\", \"year\": 1959, \"authorId\": \"3\" } }\n}"),
        Example(id: String(localized: "Reset practice data"), method: "POST", path: "/reset"),
    ]

    func apply(_ example: Example) {
        method = example.method
        url = practiceBase + example.path
        body = example.body
        headers = [HTTPHeaderField(name: "Accept", value: "application/json")]
        if !example.body.isEmpty { headers.append(HTTPHeaderField(name: "Content-Type", value: "application/json")) }
        for (k, v) in example.headers { headers.append(HTTPHeaderField(name: k, value: v)) }
        mode = .http
    }

    func restore(_ draft: APIRequestDraft) {
        method = draft.method; url = draft.url; headers = draft.headers; body = draft.body; mode = .http
    }

    func send() {
        guard !isSending else { return }
        let trimmed = url.trimmingCharacters(in: .whitespacesAndNewlines)
        guard let target = URL(string: trimmed), let scheme = target.scheme?.lowercased(), ["http", "https"].contains(scheme), target.host() != nil else {
            errorMessage = String(localized: "Enter a full http:// or https:// URL."); return
        }
        var request = URLRequest(url: target, cachePolicy: .reloadIgnoringLocalCacheData, timeoutInterval: 30)
        request.httpMethod = method
        for header in headers where header.enabled && !header.name.trimmingCharacters(in: .whitespaces).isEmpty {
            request.setValue(header.value, forHTTPHeaderField: header.name.trimmingCharacters(in: .whitespaces))
        }
        if !["GET", "HEAD"].contains(method), !body.isEmpty { request.httpBody = Data(body.utf8) }
        isSending = true
        errorMessage = nil
        recordHistory()
        let start = Date()
        task = Task {
            do {
                let (data, raw) = try await session.data(for: request)
                let http = raw as? HTTPURLResponse
                let headerPairs = (http?.allHeaderFields ?? [:]).map { ("\($0.key)", "\($0.value)") }.sorted { $0.0 < $1.0 }
                self.response = APIResponseInfo(status: http?.statusCode ?? 0, headers: headerPairs, body: data, duration: Date().timeIntervalSince(start))
            } catch is CancellationError {
                self.errorMessage = "Cancelled."
            } catch {
                self.response = nil
                self.errorMessage = (error as? URLError)?.code == .cancelled ? "Cancelled." : error.localizedDescription
            }
            self.isSending = false
        }
    }

    func cancel() { task?.cancel() }

    private func recordHistory() {
        let draft = APIRequestDraft(method: method, url: url, headers: headers, body: body)
        history.removeAll { $0.method == draft.method && $0.url == draft.url && $0.body == draft.body }
        history.insert(draft, at: 0)
        history = Array(history.prefix(30))
        try? model?.database.setPreference("api.history", history)
    }

    func clearHistory() {
        history = []
        try? model?.database.setPreference("api.history", history)
    }

    /// The same request as a shell command (copied, never executed).
    var curlCommand: String {
        func quote(_ s: String) -> String { "'" + s.replacingOccurrences(of: "'", with: "'\\''") + "'" }
        var parts = ["curl", "-i", "-X", method, quote(url)]
        for h in headers where h.enabled && !h.name.isEmpty { parts += ["-H", quote("\(h.name): \(h.value)")] }
        if !["GET", "HEAD"].contains(method), !body.isEmpty { parts += ["--data", quote(body)] }
        return parts.joined(separator: " ")
    }

    // MARK: WebSocket

    func connect() {
        guard let target = URL(string: socketURL.trimmingCharacters(in: .whitespaces)), ["ws", "wss"].contains(target.scheme?.lowercased() ?? "") else {
            log(.error, String(localized: "Enter a ws:// or wss:// URL.")); return
        }
        disconnect()
        let socket = session.webSocketTask(with: target)
        self.socket = socket
        socket.resume()
        log(.info, String(localized: "Connecting to \(target.absoluteString)…"))
        receive(on: socket)
    }

    private func receive(on socket: URLSessionWebSocketTask) {
        socket.receive { [weak self] result in
            Task { @MainActor in
                guard let self, self.socket === socket else { return }
                switch result {
                case .success(.string(let text)): self.log(.received, text); self.receive(on: socket)
                case .success(.data(let data)): self.log(.received, "<\(data.count) bytes>"); self.receive(on: socket)
                case .success: self.receive(on: socket)
                case .failure(let error):
                    self.log(.error, String(localized: "Connection closed: \(error.localizedDescription)"))
                    self.socket = nil
                }
            }
        }
    }

    func sendSocketMessage() {
        guard let socket, !socketMessage.isEmpty else { return }
        let text = socketMessage
        socket.send(.string(text)) { [weak self] error in
            Task { @MainActor in if let error { self?.log(.error, error.localizedDescription) } }
        }
        log(.sent, text)
        socketMessage = ""
    }

    func disconnect() {
        guard let socket else { return }
        socket.cancel(with: .normalClosure, reason: nil)
        self.socket = nil
        log(.info, "Disconnected.")
    }

    func clearLog() { socketLog = [] }

    private func log(_ kind: WebSocketLogEntry.Kind, _ text: String) {
        socketLog.append(WebSocketLogEntry(kind: kind, text: text))
        if socketLog.count > 500 { socketLog.removeFirst(socketLog.count - 500) }
    }
}

struct APIPlaygroundView: View {
    @Bindable var store: APIPlaygroundStore
    @State private var requestTab = "Body"
    @State private var responseTab = "Body"

    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: Spacing.s) {
                Picker("Protocol", selection: $store.mode) {
                    ForEach(APIPlaygroundStore.Mode.allCases, id: \.self) { Text(L($0.rawValue)).tag($0) }
                }
                .pickerStyle(.segmented).labelsHidden().fixedSize()
                if store.mode == .http { httpBar } else { socketBar }
            }
            .padding(Spacing.s)
            Divider()
            if store.mode == .http { httpBody } else { socketBody }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .toolbar {
            ToolbarItemGroup {
                Menu {
                    ForEach(APIPlaygroundStore.examples) { example in
                        Button("\(example.method)  \(example.id)") { store.apply(example) }
                    }
                } label: { Label("Examples", systemImage: "list.bullet.rectangle") }
                .help("Requests against the local practice API (works offline)")
                Menu {
                    if store.history.isEmpty { Text("No requests yet") }
                    ForEach(store.history) { draft in
                        Button("\(draft.method)  \(draft.url)") { store.restore(draft) }
                    }
                    if !store.history.isEmpty {
                        Divider()
                        Button("Clear History", role: .destructive) { store.clearHistory() }
                    }
                } label: { Label("History", systemImage: "clock.arrow.circlepath") }
                Button {
                    NSPasteboard.general.clearContents()
                    NSPasteboard.general.setString(store.curlCommand, forType: .string)
                } label: { Label("Copy as cURL", systemImage: "doc.on.doc") }
                .help("Copies the request as a curl command")
            }
        }
    }

    private var httpBar: some View {
        Group {
            Picker("Method", selection: $store.method) {
                ForEach(APIPlaygroundStore.methods, id: \.self) { Text($0).tag($0) }
            }
            .labelsHidden().frame(width: 100)
            TextField("https://…", text: $store.url)
                .textFieldStyle(.roundedBorder)
                .font(.system(.body, design: .monospaced))
                .onSubmit { store.send() }
            if store.isSending {
                Button("Cancel", systemImage: "xmark") { store.cancel() }
            } else {
                Button("Send", systemImage: "paperplane.fill") { store.send() }
                    .keyboardShortcut(.return, modifiers: .command)
                    .buttonStyle(.borderedProminent)
            }
        }
    }

    private var httpBody: some View {
        HSplitView {
            VStack(spacing: 0) {
                Picker("Request", selection: $requestTab) {
                    Text("Body").tag("Body"); Text("Headers (\(store.headers.filter(\.enabled).count))").tag("Headers")
                }
                .pickerStyle(.segmented).labelsHidden().padding(Spacing.s)
                Divider()
                if requestTab == "Body" {
                    CodeEditor(documentID: "api/body", language: "json", text: store.body,
                               onChange: { _, t in store.body = t }, onRun: { store.send() })
                } else {
                    headersEditor
                }
            }
            .frame(minWidth: 280, idealWidth: 380, maxHeight: .infinity)
            responsePane.frame(minWidth: 320, maxHeight: .infinity)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private var headersEditor: some View {
        VStack(alignment: .leading, spacing: Spacing.s) {
            ForEach($store.headers) { $header in
                HStack {
                    Toggle("", isOn: $header.enabled).labelsHidden()
                    TextField("Name", text: $header.name).textFieldStyle(.roundedBorder).frame(width: 150)
                    TextField("Value", text: $header.value).textFieldStyle(.roundedBorder)
                    Button { store.headers.removeAll { $0.id == header.id } } label: { Label("Remove header", systemImage: "minus.circle").labelStyle(.iconOnly) }
                        .buttonStyle(.borderless).help("Remove header")
                }
            }
            Button("Add Header", systemImage: "plus") { store.headers.append(HTTPHeaderField(name: "", value: "")) }
                .buttonStyle(.borderless)
            Spacer()
        }
        .padding(Spacing.m)
    }

    @ViewBuilder
    private var responsePane: some View {
        VStack(spacing: 0) {
            if let response = store.response {
                HStack(spacing: Spacing.m) {
                    Text("\(response.status) \(HTTPURLResponse.localizedString(forStatusCode: response.status).capitalized)")
                        .font(.callout.weight(.semibold).monospacedDigit())
                        .foregroundStyle(response.status < 300 ? Palette.success : response.status < 400 ? Palette.warning : Palette.failure)
                    Text(response.duration.durationString).font(.caption).foregroundStyle(.secondary)
                    Text(ByteCountFormatter.string(fromByteCount: Int64(response.body.count), countStyle: .file)).font(.caption).foregroundStyle(.secondary)
                    Spacer()
                    Picker("Response", selection: $responseTab) {
                        Text("Body").tag("Body"); Text("Headers (\(response.headers.count))").tag("Headers")
                    }
                    .pickerStyle(.segmented).labelsHidden().fixedSize()
                }
                .padding(Spacing.s)
                Divider()
                if responseTab == "Body" {
                    ScrollView([.vertical, .horizontal]) {
                        Text(SyntaxHighlighter.highlight(response.bodyText, language: response.isJSON ? "json" : "plaintext"))
                            .font(.system(size: 12, design: .monospaced))
                            .textSelection(.enabled)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(Spacing.m)
                    }
                    .background(Palette.codeBackground)
                } else {
                    List(response.headers, id: \.0) { pair in
                        HStack(alignment: .firstTextBaseline) {
                            Text(pair.0).font(.callout.weight(.medium)).frame(width: 220, alignment: .leading)
                            Text(pair.1).font(.callout.monospaced()).textSelection(.enabled)
                        }
                    }
                }
            } else if let error = store.errorMessage {
                ContentUnavailableView("Request failed", systemImage: "exclamationmark.triangle", description: Text(error))
            } else if store.isSending {
                ProgressView("Waiting for the response…").frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                ContentUnavailableView("No response yet", systemImage: "paperplane",
                                       description: Text("Press Send (⌘↩). Try the Examples menu: they use the local practice API at \(store.practiceBase), which works offline."))
            }
        }
    }

    private var socketBar: some View {
        Group {
            TextField("ws://…", text: $store.socketURL)
                .textFieldStyle(.roundedBorder)
                .font(.system(.body, design: .monospaced))
                .onSubmit { store.connect() }
            if store.socket == nil {
                Button("Connect", systemImage: "bolt.horizontal") { store.connect() }.buttonStyle(.borderedProminent)
            } else {
                Button("Disconnect", systemImage: "bolt.horizontal.fill") { store.disconnect() }
            }
        }
    }

    private var socketBody: some View {
        VStack(spacing: 0) {
            ScrollViewReader { proxy in
                List(store.socketLog) { entry in
                    HStack(alignment: .firstTextBaseline, spacing: Spacing.s) {
                        Image(systemName: icon(entry.kind)).foregroundStyle(color(entry.kind)).frame(width: 16)
                        Text(entry.text).font(.system(size: 12, design: .monospaced)).textSelection(.enabled)
                        Spacer()
                        Text(entry.date, style: .time).font(.caption2).foregroundStyle(.secondary)
                    }
                    .id(entry.id)
                }
                .onChange(of: store.socketLog.count) { if let last = store.socketLog.last { proxy.scrollTo(last.id) } }
                .overlay {
                    if store.socketLog.isEmpty {
                        ContentUnavailableView("WebSocket", systemImage: "bolt.horizontal",
                                               description: Text("Connect to the practice server: every message is sent to every connected client (one client = echo, several = chat). Send /time or /clients for server replies."))
                    }
                }
            }
            Divider()
            HStack {
                TextField("Message", text: $store.socketMessage)
                    .textFieldStyle(.roundedBorder)
                    .onSubmit { store.sendSocketMessage() }
                Button("Send", systemImage: "paperplane") { store.sendSocketMessage() }.disabled(store.socket == nil)
                Button("Clear") { store.clearLog() }
            }
            .padding(Spacing.s)
        }
    }

    private func icon(_ kind: WebSocketLogEntry.Kind) -> String {
        switch kind { case .sent: "arrow.up.circle"; case .received: "arrow.down.circle"; case .info: "info.circle"; case .error: "xmark.octagon" }
    }
    private func color(_ kind: WebSocketLogEntry.Kind) -> Color {
        switch kind { case .sent: .accentColor; case .received: Palette.success; case .info: .secondary; case .error: Palette.failure }
    }
}
