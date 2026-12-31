import Foundation
import JavaScriptCore
import Network

/// Local practice API for the REST, WebSocket and GraphQL lessons and the API playground.
///
/// - Listens on 127.0.0.1 only (random ports), so nothing outside this Mac can reach it.
/// - Data lives in memory and is reset with `POST /reset` (exercise checks reset it before every test).
/// - Sandboxed learner programs may connect to these two ports and nothing else (`SandboxPolicy`);
///   they find them in the `PRACTICE_API` / `PRACTICE_WS` environment variables.
final class PracticeServer: @unchecked Sendable {
    static let shared = PracticeServer()

    private let queue = DispatchQueue(label: "devplayground.practice-server")
    private let lock = NSLock()
    private var http: NWListener?
    private var socket: NWListener?
    private var ports: (http: UInt16, ws: UInt16) = (0, 0)
    private var store = PracticeStore()
    private var clients: [ObjectIdentifier: NWConnection] = [:]
    private var graphQLLibrary: String?
    private var graphQL: JSContext?

    var baseURL: String? { let p = currentPorts.http; return p == 0 ? nil : "http://127.0.0.1:\(p)" }
    var webSocketURL: String? { let p = currentPorts.ws; return p == 0 ? nil : "ws://127.0.0.1:\(p)" }
    var currentPorts: (http: UInt16, ws: UInt16) { lock.lock(); defer { lock.unlock() }; return ports }
    var loopbackPorts: [UInt16] { let p = currentPorts; return [p.http, p.ws].filter { $0 != 0 } }

    /// Environment variables given to learner programs.
    var environment: [String: String] {
        var env: [String: String] = [:]
        if let baseURL { env["PRACTICE_API"] = baseURL }
        if let webSocketURL { env["PRACTICE_WS"] = webSocketURL }
        return env
    }

    /// Starts both listeners (idempotent). `graphQLLibrary` is the bundled graphql-js source.
    func start(graphQLLibrary: String? = nil) async throws {
        let running = lock.withLock {
            if graphQLLibrary != nil { self.graphQLLibrary = graphQLLibrary }
            return http != nil
        }
        guard !running else { return }

        let parameters = NWParameters.tcp
        parameters.requiredLocalEndpoint = NWEndpoint.hostPort(host: "127.0.0.1", port: .any)
        parameters.allowLocalEndpointReuse = true
        let httpListener = try NWListener(using: parameters)
        httpListener.newConnectionHandler = { [weak self] in self?.acceptHTTP($0) }

        let wsParameters = NWParameters.tcp
        wsParameters.requiredLocalEndpoint = NWEndpoint.hostPort(host: "127.0.0.1", port: .any)
        let wsOptions = NWProtocolWebSocket.Options()
        wsOptions.autoReplyPing = true
        wsParameters.defaultProtocolStack.applicationProtocols.insert(wsOptions, at: 0)
        let wsListener = try NWListener(using: wsParameters)
        wsListener.newConnectionHandler = { [weak self] in self?.acceptWebSocket($0) }

        let httpPort = try await Self.ready(httpListener, queue: queue)
        let wsPort = try await Self.ready(wsListener, queue: queue)
        lock.withLock { http = httpListener; socket = wsListener; ports = (httpPort, wsPort) }
    }

    func stop() {
        lock.lock()
        http?.cancel(); socket?.cancel(); http = nil; socket = nil; ports = (0, 0)
        lock.unlock()
    }

    /// Restores the sample data (REST and GraphQL).
    func reset() {
        queue.sync {
            store = PracticeStore()
            graphQL?.evaluateScript("__dpReset()")
        }
    }

    private static func ready(_ listener: NWListener, queue: DispatchQueue) async throws -> UInt16 {
        try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<UInt16, Error>) in
            let once = OnceFlag()
            listener.stateUpdateHandler = { state in
                switch state {
                case .ready: if once.take() { continuation.resume(returning: listener.port?.rawValue ?? 0) }
                case .failed(let error): if once.take() { continuation.resume(throwing: error) }
                case .cancelled: if once.take() { continuation.resume(throwing: CancellationError()) }
                default: break
                }
            }
            listener.start(queue: queue)
        }
    }

    // MARK: HTTP

    private func acceptHTTP(_ connection: NWConnection) {
        connection.start(queue: queue)
        receive(connection, buffer: Data())
    }

    private func receive(_ connection: NWConnection, buffer: Data) {
        connection.receive(minimumIncompleteLength: 1, maximumLength: 65_536) { [weak self] data, _, complete, error in
            guard let self else { return }
            var buffer = buffer
            if let data { buffer.append(data) }
            if buffer.count > 2_000_000 {
                self.send(HTTPResponse.json(413, ["error": "Request too large (limit 2 MB)."]), on: connection); return
            }
            switch HTTPRequest.parse(buffer) {
            case .complete(let request): self.dispatch(request, on: connection)
            case .invalid: self.send(HTTPResponse.json(400, ["error": "Malformed HTTP request."]), on: connection)
            case .incomplete:
                if complete || error != nil { connection.cancel() } else { self.receive(connection, buffer: buffer) }
            }
        }
    }

    private func dispatch(_ request: HTTPRequest, on connection: NWConnection) {
        if request.path.hasPrefix("/delay/"), let ms = Int(request.path.dropFirst(7)) {
            let wait = min(max(ms, 0), 10_000)
            queue.asyncAfter(deadline: .now() + .milliseconds(wait)) {
                self.send(HTTPResponse.json(200, ["delayedMs": wait]), on: connection)
            }
            return
        }
        send(handle(request), on: connection)
    }

    private func send(_ response: HTTPResponse, on connection: NWConnection) {
        connection.send(content: response.serialized(), completion: .contentProcessed { _ in connection.cancel() })
    }

    /// Routes one request. Runs on `queue`.
    func handle(_ request: HTTPRequest) -> HTTPResponse {
        if request.method == "OPTIONS" { return HTTPResponse(status: 204, body: Data()) }
        let parts = request.path.split(separator: "/").map(String.init)
        switch (request.method, parts.first ?? "") {
        case ("GET", ""):
            return .json(200, ["name": "Dev Playground practice API", "resources": PracticeStore.collections,
                               "endpoints": ["GET /todos", "GET /todos/1", "POST /todos", "PUT /todos/1", "PATCH /todos/1", "DELETE /todos/1",
                                             "GET /users/1/todos", "GET /posts/1/comments", "GET /echo", "GET /status/404",
                                             "GET /delay/1000", "GET /secure (Authorization: Bearer letmein)", "POST /graphql", "POST /reset"]])
        case ("GET", "health"): return .json(200, ["status": "ok"])
        case ("POST", "reset"):
            store = PracticeStore(); graphQL?.evaluateScript("__dpReset()")
            return .json(200, ["reset": true])
        case (_, "echo"):
            return .json(200, ["method": request.method, "path": request.path, "query": request.query,
                               "headers": request.headers, "body": request.jsonBody ?? (String(data: request.body, encoding: .utf8) ?? "")])
        case ("GET", "status"):
            guard parts.count == 2, let code = Int(parts[1]), (100...599).contains(code) else { return .json(400, ["error": "Use /status/<100-599>."]) }
            return .json(code, ["status": code])
        case (_, "secure"):
            guard request.headers["authorization"] == "Bearer letmein" else {
                var response = HTTPResponse.json(401, ["error": "Missing or invalid token. Send the header Authorization: Bearer letmein"])
                response.headers["WWW-Authenticate"] = "Bearer"
                return response
            }
            return .json(200, ["secret": "You are authenticated.", "user": "learner"])
        case (_, "graphql"):
            return handleGraphQL(request)
        default:
            return store.handle(request, parts: parts)
        }
    }

    private func handleGraphQL(_ request: HTTPRequest) -> HTTPResponse {
        guard request.method == "POST" else { return .json(405, ["error": "Send a POST with JSON {\"query\": \"…\"}."]) }
        guard let context = graphQLContext() else { return .json(503, ["error": "GraphQL is not available (library not bundled)."]) }
        guard let body = String(data: request.body, encoding: .utf8), request.jsonBody != nil else {
            return .json(400, ["errors": [["message": "Body must be JSON: {\"query\": \"…\", \"variables\": {…}}"]]])
        }
        let result = context.objectForKeyedSubscript("__dpExecute")?.call(withArguments: [body])?.toString() ?? "{}"
        return HTTPResponse(status: 200, body: Data(result.utf8))
    }

    private func graphQLContext() -> JSContext? {
        if let graphQL { return graphQL }
        lock.lock(); let library = graphQLLibrary; lock.unlock()
        guard let library, let context = JSContext() else { return nil }
        context.evaluateScript(library)
        context.evaluateScript(Self.graphQLSchema)
        guard context.exception == nil, context.objectForKeyedSubscript("__dpExecute")?.isUndefined == false else { return nil }
        graphQL = context
        return context
    }

    static let graphQLSchema = """
    var __dpSeed = function () { return {
      authors: [
        { id: "1", name: "Ada Lovelace", born: 1815 },
        { id: "2", name: "Alan Turing", born: 1912 },
        { id: "3", name: "Grace Hopper", born: 1906 }
      ],
      books: [
        { id: "1", title: "Notes on the Analytical Engine", year: 1843, authorId: "1" },
        { id: "2", title: "On Computable Numbers", year: 1936, authorId: "2" },
        { id: "3", title: "Computing Machinery and Intelligence", year: 1950, authorId: "2" },
        { id: "4", title: "The Education of a Computer", year: 1952, authorId: "3" }
      ] }; };
    var __dpData = __dpSeed();
    function __dpReset() { __dpData = __dpSeed(); }
    var __dpSchema = graphql.buildSchema(`
      "A person who wrote at least one book."
      type Author { id: ID!  name: String!  born: Int  books: [Book!]! }
      type Book { id: ID!  title: String!  year: Int  author: Author! }
      type Query {
        books(authorId: ID, since: Int): [Book!]!
        book(id: ID!): Book
        authors: [Author!]!
        author(id: ID!): Author
      }
      input NewBook { title: String!  year: Int  authorId: ID! }
      type Mutation {
        addBook(input: NewBook!): Book!
        deleteBook(id: ID!): Boolean!
      }
    `);
    function __dpAuthor(a) { return a && { id: a.id, name: a.name, born: a.born,
      books: function () { return __dpData.books.filter(function (b) { return b.authorId === a.id; }).map(__dpBook); } }; }
    function __dpBook(b) { return b && { id: b.id, title: b.title, year: b.year,
      author: function () { return __dpAuthor(__dpData.authors.find(function (a) { return a.id === b.authorId; })); } }; }
    var __dpRoot = {
      books: function (args) { return __dpData.books.filter(function (b) {
        return (!args.authorId || b.authorId === args.authorId) && (args.since == null || b.year >= args.since); }).map(__dpBook); },
      book: function (args) { return __dpBook(__dpData.books.find(function (b) { return b.id === args.id; })); },
      authors: function () { return __dpData.authors.map(__dpAuthor); },
      author: function (args) { return __dpAuthor(__dpData.authors.find(function (a) { return a.id === args.id; })); },
      addBook: function (args) {
        var input = args.input;
        if (!__dpData.authors.some(function (a) { return a.id === input.authorId; })) throw new Error("No author with id " + input.authorId);
        if (!input.title.trim()) throw new Error("Title must not be empty");
        var book = { id: String(__dpData.books.reduce(function (m, b) { return Math.max(m, Number(b.id)); }, 0) + 1),
                     title: input.title, year: input.year == null ? null : input.year, authorId: input.authorId };
        __dpData.books.push(book);
        return __dpBook(book);
      },
      deleteBook: function (args) {
        var before = __dpData.books.length;
        __dpData.books = __dpData.books.filter(function (b) { return b.id !== args.id; });
        return __dpData.books.length < before;
      }
    };
    function __dpExecute(body) {
      var request = JSON.parse(body);
      var result = graphql.graphqlSync({ schema: __dpSchema, source: String(request.query || ""), rootValue: __dpRoot,
        variableValues: request.variables || undefined, operationName: request.operationName || undefined });
      return JSON.stringify(result);
    }
    """

    // MARK: WebSocket

    /// Every message is sent to every connected client (including the sender): one client = an echo server,
    /// several = a chat room. `/time` replies with the server time, `/clients` with the number of clients,
    /// and JSON messages with a `delayMs` field are broadcast after that delay.
    private func acceptWebSocket(_ connection: NWConnection) {
        let id = ObjectIdentifier(connection)
        connection.stateUpdateHandler = { [weak self] state in
            switch state {
            case .ready:
                self?.clients[id] = connection
                self?.broadcast("{\"type\":\"joined\",\"clients\":\(self?.clients.count ?? 0)}")
            case .failed, .cancelled:
                self?.clients[id] = nil
            default: break
            }
        }
        connection.start(queue: queue)
        receiveMessage(connection)
    }

    private func receiveMessage(_ connection: NWConnection) {
        connection.receiveMessage { [weak self] data, context, _, error in
            guard let self, error == nil else { connection.cancel(); return }
            let metadata = context?.protocolMetadata(definition: NWProtocolWebSocket.definition) as? NWProtocolWebSocket.Metadata
            if metadata?.opcode == .close { connection.cancel(); return }
            if let data, let text = String(data: data, encoding: .utf8) {
                switch text {
                case "/time": self.sendText(ISO8601DateFormatter().string(from: Date()), to: connection)
                case "/clients": self.sendText(String(self.clients.count), to: connection)
                default:
                    // A JSON message with "delayMs" is held back that long (≤ 5 s): handy for practising timeouts.
                    if let object = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
                       let delay = (object["delayMs"] as? NSNumber)?.intValue, delay > 0 {
                        self.queue.asyncAfter(deadline: .now() + .milliseconds(min(delay, 5_000))) { self.broadcast(text) }
                    } else {
                        self.broadcast(text)
                    }
                }
            }
            self.receiveMessage(connection)
        }
    }

    private func broadcast(_ text: String) {
        for connection in clients.values { sendText(text, to: connection) }
    }

    private func sendText(_ text: String, to connection: NWConnection) {
        let metadata = NWProtocolWebSocket.Metadata(opcode: .text)
        let context = NWConnection.ContentContext(identifier: "text", metadata: [metadata])
        connection.send(content: Data(text.utf8), contentContext: context, isComplete: true, completion: .idempotent)
    }
}

private final class OnceFlag: @unchecked Sendable {
    private let lock = NSLock()
    private var used = false
    func take() -> Bool { lock.lock(); defer { lock.unlock() }; if used { return false }; used = true; return true }
}

struct HTTPRequest {
    enum ParseResult { case complete(HTTPRequest), incomplete, invalid }

    var method: String
    var path: String
    var query: [String: String]
    var headers: [String: String]
    var body: Data

    var jsonBody: Any? { body.isEmpty ? nil : try? JSONSerialization.jsonObject(with: body, options: [.fragmentsAllowed]) }

    static func parse(_ data: Data) -> ParseResult {
        guard let end = data.range(of: Data("\r\n\r\n".utf8)) else { return data.count > 64_000 ? .invalid : .incomplete }
        guard let head = String(data: data[..<end.lowerBound], encoding: .utf8) else { return .invalid }
        let lines = head.components(separatedBy: "\r\n")
        let requestLine = lines[0].split(separator: " ")
        guard requestLine.count >= 2 else { return .invalid }
        var headers: [String: String] = [:]
        for line in lines.dropFirst() {
            guard let colon = line.firstIndex(of: ":") else { continue }
            headers[line[..<colon].lowercased()] = line[line.index(after: colon)...].trimmingCharacters(in: .whitespaces)
        }
        let length = Int(headers["content-length"] ?? "0") ?? 0
        let bodyStart = end.upperBound
        guard data.count - bodyStart >= length else { return .incomplete }
        let target = String(requestLine[1])
        let components = URLComponents(string: target)
        var query: [String: String] = [:]
        for item in components?.queryItems ?? [] { query[item.name] = item.value ?? "" }
        let path = components?.percentEncodedPath.removingPercentEncoding ?? target
        return .complete(HTTPRequest(method: requestLine[0].uppercased(), path: path.isEmpty ? "/" : path, query: query,
                                     headers: headers, body: data[bodyStart..<(bodyStart + length)]))
    }
}

struct HTTPResponse {
    var status: Int
    var headers: [String: String] = ["Content-Type": "application/json; charset=utf-8"]
    var body: Data

    init(status: Int, headers: [String: String]? = nil, body: Data) {
        self.status = status
        if let headers { self.headers = headers }
        self.body = body
    }

    static func json(_ status: Int, _ object: Any) -> HTTPResponse {
        let data = (try? JSONSerialization.data(withJSONObject: object, options: [.prettyPrinted, .sortedKeys, .fragmentsAllowed])) ?? Data("{}".utf8)
        return HTTPResponse(status: status, body: data)
    }

    func serialized() -> Data {
        let reason = HTTPURLResponse.localizedString(forStatusCode: status).capitalized
        var head = "HTTP/1.1 \(status) \(reason)\r\n"
        var all = headers
        all["Content-Length"] = String(body.count)
        all["Connection"] = "close"
        all["Access-Control-Allow-Origin"] = "*"
        all["Access-Control-Allow-Methods"] = "GET, POST, PUT, PATCH, DELETE, OPTIONS"
        all["Access-Control-Allow-Headers"] = "Content-Type, Authorization"
        all["Access-Control-Expose-Headers"] = "Location"
        for (k, v) in all.sorted(by: { $0.key < $1.key }) { head += "\(k): \(v)\r\n" }
        return Data((head + "\r\n").utf8) + body
    }
}

/// In-memory REST resources with validation, filtering, sorting and pagination.
struct PracticeStore {
    static let collections = ["users", "todos", "posts", "comments"]

    private var data: [String: [[String: Any]]]

    /// Field name → expected type ("string", "int", "bool") and whether it is required on create.
    private static let schema: [String: [(String, String, Bool)]] = [
        "users": [("name", "string", true), ("username", "string", true), ("email", "string", true), ("city", "string", false)],
        "todos": [("title", "string", true), ("completed", "bool", false), ("userId", "int", true)],
        "posts": [("title", "string", true), ("body", "string", true), ("userId", "int", true)],
        "comments": [("postId", "int", true), ("name", "string", true), ("email", "string", true), ("body", "string", true)],
    ]
    private static let parents: [String: [String: String]] = [
        "users": ["todos": "userId", "posts": "userId"],
        "posts": ["comments": "postId"],
    ]

    init() {
        let users: [[String: Any]] = [
            ["id": 1, "name": "Ada Lovelace", "username": "ada", "email": "ada@example.com", "city": "London"],
            ["id": 2, "name": "Alan Turing", "username": "alan", "email": "alan@example.com", "city": "Manchester"],
            ["id": 3, "name": "Grace Hopper", "username": "grace", "email": "grace@example.com", "city": "New York"],
            ["id": 4, "name": "Linus Torvalds", "username": "linus", "email": "linus@example.com", "city": "Portland"],
            ["id": 5, "name": "Margaret Hamilton", "username": "margaret", "email": "margaret@example.com", "city": "Boston"],
        ]
        let titles = ["Read the HTTP chapter", "Write a fetch wrapper", "Handle 404 errors", "Add a loading state", "Paginate results",
                      "Validate the form", "Write unit tests", "Deploy the API", "Refactor the router", "Document endpoints",
                      "Learn about CORS", "Try PATCH vs PUT", "Cache responses", "Add authentication", "Review the pull request"]
        let todos: [[String: Any]] = titles.enumerated().map { i, title in
            ["id": i + 1, "userId": i % 5 + 1, "title": title, "completed": i % 3 == 0]
        }
        let posts: [[String: Any]] = [
            ["id": 1, "userId": 1, "title": "Notes on engines", "body": "The engine might compose elaborate pieces of music."],
            ["id": 2, "userId": 2, "title": "Can machines think?", "body": "I propose to consider the question."],
            ["id": 3, "userId": 3, "title": "Bugs", "body": "We found a moth in relay 70."],
            ["id": 4, "userId": 4, "title": "Just a hobby", "body": "It won't be big and professional."],
            ["id": 5, "userId": 5, "title": "Software engineering", "body": "Software deserves the same rigor as hardware."],
            ["id": 6, "userId": 1, "title": "Poetical science", "body": "Imagination is the discovering faculty."],
        ]
        var comments: [[String: Any]] = []
        for post in posts {
            for n in 1...2 {
                let id = comments.count + 1
                comments.append(["id": id, "postId": post["id"]!, "name": "Comment \(n) on post \(post["id"]!)",
                                 "email": "reader\(id)@example.com", "body": n == 1 ? "Great read!" : "Thanks for sharing."])
            }
        }
        data = ["users": users, "todos": todos, "posts": posts, "comments": comments]
    }

    mutating func handle(_ request: HTTPRequest, parts: [String]) -> HTTPResponse {
        guard let collection = parts.first, Self.collections.contains(collection) else {
            return .json(404, ["error": "No route for \(request.method) \(request.path). GET / lists the endpoints."])
        }
        let id = parts.count > 1 ? Int(parts[1]) : nil
        if parts.count > 1 && id == nil { return .json(400, ["error": "The id must be a number."]) }

        // Nested: /users/1/todos, /posts/1/comments
        if parts.count == 3, let id, let child = Self.parents[collection]?[parts[2]] {
            guard request.method == "GET" else { return .json(405, ["error": "Only GET is allowed here."]) }
            guard find(collection, id) != nil else { return .json(404, ["error": "\(collection.dropLast().capitalized) \(id) not found."]) }
            return list(parts[2], request: request, extra: [child: String(id)])
        }
        guard parts.count <= 2 else { return .json(404, ["error": "No route for \(request.path)."]) }

        switch (request.method, id) {
        case ("GET", nil): return list(collection, request: request)
        case ("GET", let id?):
            guard let item = find(collection, id) else { return .json(404, ["error": "\(collection.dropLast().capitalized) \(id) not found."]) }
            return .json(200, item)
        case ("POST", nil):
            switch validate(collection, request.jsonBody, partial: false) {
            case .failure(let message): return .json(message.status, ["error": message.text])
            case .success(var item):
                let next = (data[collection]?.compactMap { $0["id"] as? Int }.max() ?? 0) + 1
                item["id"] = next
                if collection == "todos", item["completed"] == nil { item["completed"] = false }
                data[collection, default: []].append(item)
                var response = HTTPResponse.json(201, item)
                response.headers["Location"] = "/\(collection)/\(next)"
                return response
            }
        case ("PUT", let id?), ("PATCH", let id?):
            guard let index = data[collection]?.firstIndex(where: { $0["id"] as? Int == id }) else {
                return .json(404, ["error": "\(collection.dropLast().capitalized) \(id) not found."])
            }
            switch validate(collection, request.jsonBody, partial: request.method == "PATCH") {
            case .failure(let message): return .json(message.status, ["error": message.text])
            case .success(let fields):
                var item: [String: Any] = request.method == "PUT" ? [:] : data[collection]![index]
                for (k, v) in fields { item[k] = v }
                item["id"] = id
                if collection == "todos", item["completed"] == nil { item["completed"] = false }
                data[collection]![index] = item
                return .json(200, item)
            }
        case ("DELETE", let id?):
            guard let index = data[collection]?.firstIndex(where: { $0["id"] as? Int == id }) else {
                return .json(404, ["error": "\(collection.dropLast().capitalized) \(id) not found."])
            }
            data[collection]!.remove(at: index)
            return HTTPResponse(status: 204, body: Data())
        case ("POST", _?), ("PUT", nil), ("PATCH", nil), ("DELETE", nil):
            return .json(405, ["error": "\(request.method) is not allowed on \(request.path)."])
        default:
            return .json(405, ["error": "Method \(request.method) is not supported."])
        }
    }

    private func find(_ collection: String, _ id: Int) -> [String: Any]? {
        data[collection]?.first { $0["id"] as? Int == id }
    }

    private func list(_ collection: String, request: HTTPRequest, extra: [String: String] = [:]) -> HTTPResponse {
        var items = data[collection] ?? []
        let filters = request.query.merging(extra) { $1 }
        for (key, value) in filters where !key.hasPrefix("_") && key != "q" {
            items = items.filter { item in item[key].map { "\($0)" == value || (($0 as? Bool).map { String($0) == value } ?? false) } ?? false }
        }
        if let q = filters["q"]?.lowercased(), !q.isEmpty {
            items = items.filter { $0.values.contains { "\($0)".lowercased().contains(q) } }
        }
        if let sort = filters["_sort"] {
            let descending = filters["_order"]?.lowercased() == "desc"
            func lessThan(_ a: [String: Any], _ b: [String: Any]) -> Bool {
                if let x = a[sort] as? Int, let y = b[sort] as? Int { return x < y }
                return "\(a[sort] ?? "")" < "\(b[sort] ?? "")"
            }
            items.sort { descending ? lessThan($1, $0) : lessThan($0, $1) }
        }
        var response: HTTPResponse
        let total = items.count
        if let limit = filters["_limit"].flatMap(Int.init), limit > 0 {
            let page = max(1, filters["_page"].flatMap(Int.init) ?? 1)
            items = Array(items.dropFirst((page - 1) * limit).prefix(limit))
        }
        response = .json(200, items)
        response.headers["X-Total-Count"] = String(total)
        return response
    }

    private enum Validation { case success([String: Any]), failure((status: Int, text: String)) }

    private func validate(_ collection: String, _ body: Any?, partial: Bool) -> Validation {
        guard let object = body as? [String: Any] else {
            return .failure((400, "The body must be a JSON object (and the Content-Type header application/json)."))
        }
        var clean: [String: Any] = [:]
        for (field, type, required) in Self.schema[collection] ?? [] {
            guard let value = object[field], !(value is NSNull) else {
                if required && !partial { return .failure((422, "“\(field)” is required.")) }
                continue
            }
            switch type {
            case "string":
                guard let s = value as? String, !s.trimmingCharacters(in: .whitespaces).isEmpty else { return .failure((422, "“\(field)” must be a non-empty string.")) }
                clean[field] = s
            case "int":
                guard let n = value as? NSNumber, CFGetTypeID(n) != CFBooleanGetTypeID(), n.doubleValue == n.doubleValue.rounded() else {
                    return .failure((422, "“\(field)” must be an integer."))
                }
                clean[field] = n.intValue
            default:
                guard let n = value as? NSNumber, CFGetTypeID(n) == CFBooleanGetTypeID() else { return .failure((422, "“\(field)” must be true or false.")) }
                clean[field] = n.boolValue
            }
        }
        let unknown = Set(object.keys).subtracting((Self.schema[collection] ?? []).map(\.0)).subtracting(["id"])
        if !unknown.isEmpty { return .failure((422, "Unknown field(s): \(unknown.sorted().joined(separator: ", ")).")) }
        return .success(clean)
    }
}
