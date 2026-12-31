import Foundation
import Testing

@Suite("Practice server", .serialized)
struct PracticeServerTests {
    init() { _ = ContentTests.practiceServer }

    private func request(_ method: String, _ path: String, body: String? = nil, headers: [String: String] = [:]) async throws -> (Int, Any?) {
        let base = try #require(PracticeServer.shared.baseURL)
        var request = URLRequest(url: URL(string: base + path)!)
        request.httpMethod = method
        if let body { request.httpBody = Data(body.utf8); request.setValue("application/json", forHTTPHeaderField: "Content-Type") }
        for (k, v) in headers { request.setValue(v, forHTTPHeaderField: k) }
        let (data, response) = try await URLSession(configuration: .ephemeral).data(for: request)
        return ((response as! HTTPURLResponse).statusCode, try? JSONSerialization.jsonObject(with: data, options: [.fragmentsAllowed]))
    }

    @Test func restCrudWithValidation() async throws {
        PracticeServer.shared.reset()
        let (status, list) = try await request("GET", "/todos?userId=1")
        #expect(status == 200)
        #expect((list as? [[String: Any]])?.count == 3)
        let (created, todo) = try await request("POST", "/todos", body: #"{"title": "Learn HTTP", "userId": 2}"#)
        #expect(created == 201)
        #expect((todo as? [String: Any])?["id"] as? Int == 16)
        #expect((todo as? [String: Any])?["completed"] as? Bool == false)
        let (invalid, error) = try await request("POST", "/todos", body: #"{"title": 5, "userId": 2}"#)
        #expect(invalid == 422)
        #expect(((error as? [String: Any])?["error"] as? String)?.contains("title") == true)
        let (patched, updated) = try await request("PATCH", "/todos/16", body: #"{"completed": true}"#)
        #expect(patched == 200 && (updated as? [String: Any])?["completed"] as? Bool == true)
        #expect(try await request("DELETE", "/todos/16").0 == 204)
        #expect(try await request("GET", "/todos/16").0 == 404)
        #expect(try await request("GET", "/secure").0 == 401)
        #expect(try await request("GET", "/secure", headers: ["Authorization": "Bearer letmein"]).0 == 200)
        let (_, page) = try await request("GET", "/todos?_sort=title&_order=desc&_limit=2&_page=1")
        #expect((page as? [[String: Any]])?.first?["title"] as? String == "Write unit tests")
    }

    @Test func graphQLQueriesAndMutations() async throws {
        PracticeServer.shared.reset()
        let query = #"{"query": "{ author(id: \"2\") { name books { title year } } }"}"#
        let (status, result) = try await request("POST", "/graphql", body: query)
        #expect(status == 200)
        let books = (((result as? [String: Any])?["data"] as? [String: Any])?["author"] as? [String: Any])?["books"] as? [[String: Any]]
        #expect(books?.count == 2, "\(String(describing: result))")
        let mutation = #"{"query": "mutation($b: NewBook!) { addBook(input: $b) { id title author { name } } }", "variables": {"b": {"title": "Nanoseconds", "authorId": "3"}}}"#
        let (_, added) = try await request("POST", "/graphql", body: mutation)
        #expect(String(describing: added).contains("Grace Hopper"))
        let (_, bad) = try await request("POST", "/graphql", body: #"{"query": "{ nope }"}"#)
        #expect((bad as? [String: Any])?["errors"] != nil)
    }

    @Test func webSocketBroadcastsToEveryClient() async throws {
        let url = try #require(PracticeServer.shared.webSocketURL.flatMap(URL.init(string:)))
        let session = URLSession(configuration: .ephemeral)
        let a = session.webSocketTask(with: url), b = session.webSocketTask(with: url)
        a.resume(); b.resume()
        func text(_ task: URLSessionWebSocketTask) async throws -> String {
            if case .string(let s) = try await task.receive() { return s }
            return ""
        }
        _ = try await text(a)           // joined (a)
        _ = try await text(a); _ = try await text(b)  // joined (b) goes to both
        try await a.send(.string("hello"))
        #expect(try await text(a) == "hello")
        #expect(try await text(b) == "hello")
        try await b.send(.string("/clients"))
        #expect(try await text(b) == "2")
        a.cancel(with: .goingAway, reason: nil); b.cancel(with: .goingAway, reason: nil)
    }

    @Test func sandboxedProgramsReachOnlyThePracticeServer() async throws {
        try #require(await RuntimeCatalog.python.detect().isAvailable)
        let code = """
            import os, json, urllib.request
            with urllib.request.urlopen(os.environ["PRACTICE_API"] + "/users/1") as r:
                print(json.load(r)["name"])
            try:
                urllib.request.urlopen("http://1.1.1.1", timeout=3)
                print("internet reachable")
            except Exception:
                print("internet blocked")
            """
        let result = await RuntimeCatalog.python.execute(ExecutionRequest(files: [SourceFile(name: "main.py", language: "python", contents: code)], entry: "main.py")) { _ in }
        #expect(result.stdout == "Ada Lovelace\ninternet blocked\n", "\(result.stderr)")
    }

    @Test func nodeServesHTTPOverUnixSocketInsideSandbox() async throws {
        try #require(await RuntimeCatalog.node.detect().isAvailable)
        let code = """
            const http = require('node:http');
            const sock = require('node:path').join(process.cwd(), 'app.sock');
            const server = http.createServer((req, res) => res.end('hi ' + req.url));
            server.listen(sock, () => http.get({ socketPath: sock, path: '/x' }, res => {
              res.on('data', d => console.log(String(d))); res.on('end', () => server.close());
            }));
            """
        let result = await RuntimeCatalog.node.execute(ExecutionRequest(files: [SourceFile(name: "main.js", language: "javascript", contents: code)], entry: "main.js")) { _ in }
        #expect(result.stdout == "hi /x\n", "\(result.stderr)")
    }

    @MainActor
    @Test func webPreviewLoadsBundledLibrariesAndJSX() async throws {
        let html = """
            <div id="root"></div>
            <script src="dplib://react.js"></script>
            <script src="dplib://jsx.js"></script>
            <script type="text/jsx">
              import { useState } from "react";
              import { createRoot } from "react-dom/client";
              function Counter() { const [n, setN] = useState(41); return <button onClick={() => setN(n + 1)}>{n}</button>; }
              createRoot(document.getElementById("root")).render(<Counter />);
            </script>
            """
        let exercise = Exercise(id: "t", title: "t", kind: .write, difficulty: .beginner, runtime: "web", technologyID: "react", courseID: nil,
                                lessonID: nil, projectID: nil, skills: [], description: "", objective: "", starter: [],
                                solution: [ExerciseFile(name: "index.html", language: "html", contents: html)], explanation: "", hints: [],
                                tests: [TestCase(name: "renders", assertion: "(async () => { document.querySelector('button').click(); await new Promise(r => setTimeout(r, 20)); return document.querySelector('button').textContent === '42'; })()"),
                                        TestCase(name: "api", assertion: "fetch(PRACTICE_API + '/users/2').then(r => r.json()).then(u => u.username === 'alan')")],
                                checks: [], dataset: nil, ordered: false)
        let report = await WebExerciseEvaluator.evaluate(exercise, files: exercise.solution)
        #expect(report.passed, "\(report.tests.map { "\($0.name): \($0.message ?? "ok")" }) \(report.unavailable ?? "")")
    }
}

/// Opt-in (downloads packages): `TEST_RUNNER_DP_INSTALL_PACKS=1 xcodebuild … test -only-testing:DevPlaygroundTests/PythonPackTests`
@Suite("Python packs", .serialized, .enabled(if: ProcessInfo.processInfo.environment["DP_INSTALL_PACKS"] != nil))
struct PythonPackTests {
    init() { _ = ContentTests.practiceServer }

    @Test(arguments: PythonPack.allCases)
    func installsAndRunsInSandbox(_ pack: PythonPack) async throws {
        if !PythonEnvironment.isInstalled(pack) {
            let ok = await PythonEnvironment.install(pack) { print($0, terminator: "") }
            #expect(ok)
        }
        let runtime = PythonPackRuntime(pack: pack)
        #expect(await runtime.detect().isAvailable)
        let code = pack == .data
            ? "import matplotlib.pyplot as plt, numpy as np\nplt.plot(np.arange(5))\nplt.savefig('plot.png')\nprint(np.arange(3).sum())\n"
            : "import torch\nprint(int(torch.tensor([1, 2, 3]).sum()))\n"
        let result = await runtime.execute(ExecutionRequest(files: [SourceFile(name: "main.py", language: "python", contents: code)], entry: "main.py")) { _ in }
        #expect(result.succeeded, "\(result.stderr)")
        #expect(result.stdout == (pack == .data ? "3\n" : "6\n"))
        if pack == .data { #expect(result.images.count == 1) }
    }

    @Test func kotlinCompilerDownloadsVerifiesAndRuns() async throws {
        if !KotlinCompilerPack.isInstalled {
            #expect(await KotlinCompilerPack.install { print($0, terminator: "") })
        }
        await ToolchainCache.shared.invalidate()
        let runtime = RuntimeCatalog.kotlin
        let result = await runtime.execute(ExecutionRequest(files: [SourceFile(name: "main.kt", language: "kotlin", contents: runtime.helloWorld)], entry: "main.kt")) { _ in }
        #expect(result.succeeded, "\(result.compileOutput) \(result.stderr)")
        #expect(result.stdout == "Hello from Kotlin!\n")
    }
}
