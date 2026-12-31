import Foundation
import Testing

@Suite("SQL script splitting")
struct SQLSplitterTests {
    @Test func splitsOnSemicolonsOutsideQuotesAndComments() throws {
        let script = """
            -- comment; not a statement
            CREATE TABLE t (a text);
            INSERT INTO t VALUES ('x;y'), ('it''s');
            /* block; comment */ SELECT "we;ird" FROM t;
            """
        let parts = try SQLScriptSplitter.split(script, dialect: .postgres)
        #expect(parts.count == 3)
        #expect(parts[1] == "INSERT INTO t VALUES ('x;y'), ('it''s')")
    }

    @Test func handlesDollarQuotingAndNestedComments() throws {
        let script = "CREATE FUNCTION f() RETURNS int AS $body$ BEGIN RETURN 1; END; $body$ LANGUAGE plpgsql; /* a /* b; */ c; */ SELECT $1;"
        let parts = try SQLScriptSplitter.split(script, dialect: .postgres)
        #expect(parts.count == 2)
        #expect(parts[0].hasSuffix("LANGUAGE plpgsql"))
    }

    @Test func mysqlBackslashEscapesAndHashComments() throws {
        let parts = try SQLScriptSplitter.split("# c;\nSELECT 'a\\';b'; SELECT `x;y`;", dialect: .mysql)
        #expect(parts == ["# c;\nSELECT 'a\\';b'", "SELECT `x;y`"])
    }

    @Test func rejectsClientCommands() {
        #expect(throws: SQLScriptSplitter.Failure.self) { try SQLScriptSplitter.split("SELECT 1; \\! ls", dialect: .postgres) }
        #expect(throws: SQLScriptSplitter.Failure.self) { try SQLScriptSplitter.split("system ls;", dialect: .mysql) }
        #expect((try? SQLScriptSplitter.split("SELECT E'a\\nb';", dialect: .postgres)) == ["SELECT E'a\\nb'"])
    }

    @Test func csvParsesQuotedFields() {
        #expect(CSV.parse("a,b\n1,\"x,\"\"y\"\"\nz\"\n2,\n") == [["a", "b"], ["1", "x,\"y\"\nz"], ["2", ""]])
    }
}

private func dockerImageReady(_ image: String) async -> Bool {
    guard case .ready = await Docker.state() else { return false }
    return await Docker.hasImage(image)
}

/// These run only when Docker is running and the images were downloaded (otherwise they are skipped).
@Suite("Docker runtimes", .serialized)
struct DockerRuntimeTests {
    private func hello(_ runtime: CommandRuntime, variantImage image: String) async throws {
        try #require(await dockerImageReady(image))
        guard let variant = runtime.variants.first(where: { $0.container?.image == image }), let container = variant.container else {
            Issue.record("no container variant"); return
        }
        let request = ExecutionRequest(files: [SourceFile(name: runtime.defaultEntry, language: runtime.editorLanguage, contents: runtime.helloWorld)],
                                       entry: runtime.defaultEntry)
        let result = await runtime.executeInContainer(request, variant: variant, container: container) { _ in }
        #expect(result.outcome == .success, "\(result.stderr) \(result.compileOutput)")
        #expect(result.stdout.contains("Hello from"))
    }

    @Test func goRunsInContainer() async throws { try await hello(RuntimeCatalog.go, variantImage: "golang:1-alpine") }
    @Test func rustRunsInContainer() async throws { try await hello(RuntimeCatalog.rust, variantImage: "rust:1-alpine") }
    @Test func phpRunsInContainer() async throws { try await hello(RuntimeCatalog.php, variantImage: "php:8-cli-alpine") }

    @Test func containerHasNoNetworkAndTimesOut() async throws {
        try #require(await dockerImageReady("php:8-cli-alpine"))
        let runtime = RuntimeCatalog.php
        let variant = runtime.variants.first { $0.container != nil }!
        let net = ExecutionRequest(files: [SourceFile(name: "main.php", language: "php",
                                                      contents: "<?php var_dump(@fsockopen('1.1.1.1', 80, $e, $s, 2));")], entry: "main.php")
        let netResult = await runtime.executeInContainer(net, variant: variant, container: variant.container!) { _ in }
        #expect(netResult.stdout.contains("bool(false)"))

        var limits = ExecutionLimits.default
        limits.wallSeconds = 2
        let loop = ExecutionRequest(files: [SourceFile(name: "main.php", language: "php", contents: "<?php while (true) {}")],
                                    entry: "main.php", limits: limits)
        let loopResult = await runtime.executeInContainer(loop, variant: variant, container: variant.container!) { _ in }
        #expect(loopResult.outcome == .timedOut || loopResult.outcome == .signaled(SIGKILL) || loopResult.outcome == .exitFailure)
        let leftovers = await Docker.run(["ps", "-q", "--filter", "name=devplayground-run-"]) ?? ""
        #expect(leftovers.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty, "containers left running")
    }
}

@Suite("Database servers", .serialized)
struct DatabaseServerTests {
    private func check(_ server: SQLServer) async throws {
        try #require(await dockerImageReady(server.container.image))
        let runtime = ServerSQLRuntime(server: server)
        let text = server.dialect == .postgres ? "text" : "VARCHAR(20)"
        let script = """
            CREATE TABLE t (a INT, b \(text));
            INSERT INTO t VALUES (1, 'x,y'), (2, NULL), (3, 'it''s');
            SELECT * FROM t WHERE a > 10;
            SELECT a, b FROM t ORDER BY a;
            """
        let result = await runtime.execute(ExecutionRequest(files: [SourceFile(name: "query.sql", language: "sql", contents: script)], entry: "query.sql")) { _ in }
        #expect(result.outcome == .success, "\(result.stderr)")
        #expect(result.stdout.contains("3 rows affected"))
        #expect(result.stdout.contains("| 2 | NULL"))
        #expect(result.stdout.contains("it's"))

        let failing = await runtime.execute(ExecutionRequest(files: [SourceFile(name: "query.sql", language: "sql", contents: "SELECT 1; SELECT * FROM nope;")], entry: "query.sql")) { _ in }
        #expect(failing.outcome == .exitFailure)
        #expect(failing.stderr.contains("nope"))
        #expect(failing.stderr.contains("In statement: SELECT * FROM nope"))

        // Learner SQL cannot reach other databases or the superuser.
        let escape = server.dialect == .postgres ? "SET ROLE postgres;" : "CREATE DATABASE other;"
        let denied = await runtime.execute(ExecutionRequest(files: [SourceFile(name: "query.sql", language: "sql", contents: escape)], entry: "query.sql")) { _ in }
        #expect(denied.outcome == .exitFailure, "\(denied.stdout)")
    }

    @Test func postgresRunsScripts() async throws { try await check(.postgres) }
    @Test func mysqlRunsScripts() async throws { try await check(.mysql) }

    @Test func postgresSchemaAndScratchDatabasesAreDropped() async throws {
        try #require(await dockerImageReady(SQLServer.postgres.container.image))
        let manager = SQLServerManager.shared
        let tables = try await manager.withScratchDatabase(.postgres) { db in
            _ = await manager.run(.postgres, database: db, script: "CREATE TABLE a (id int PRIMARY KEY); CREATE TABLE b (id int, a_id int REFERENCES a(id)); INSERT INTO a VALUES (1),(2);", timeout: 10)
            return await manager.schema(.postgres, database: db)
        }
        #expect(tables.map(\.name) == ["a", "b"])
        #expect(tables.first?.rowCount == 2)
        #expect(tables.first?.columns.first?.primaryKey == true)
        #expect(tables.last?.foreignKeys.first?.table == "a")
        let leftover = await manager.databases(.postgres).filter { $0.hasPrefix("dp_tmp_") }
        #expect(leftover.isEmpty)
    }
}

@Suite("Configuration checker")
struct ConfigRuntimeTests {
    static let manifest = """
        apiVersion: apps/v1
        kind: Deployment   # a comment
        metadata:
          name: web
          labels: {}
        spec:
          replicas: 3
          template:
            spec:
              containers:
                - name: nginx
                  image: "nginx:1.27"
                  ports:
                    - containerPort: 80
                  args: [--port, "8080"]
        ---
        kind: Service
        """

    @Test func parsesKubernetesManifest() throws {
        let docs = try YAMLParser.parseDocuments(Self.manifest)
        #expect(docs.count == 2)
        #expect(docs[0].value(at: "spec.replicas") == .scalar("3"))
        #expect(docs[0].value(at: "spec.template.spec.containers[0].image") == .scalar("nginx:1.27"))
        #expect(docs[0].value(at: "spec.template.spec.containers[0].ports[0].containerPort") == .scalar("80"))
        #expect(docs[0].value(at: "spec.template.spec.containers[0].args") == .list([.scalar("--port"), .scalar("8080")]))
        #expect(ConfigRuntime.check("kind == Deployment", in: docs) == nil)
        #expect(ConfigRuntime.check("spec.template.spec.containers[0].image ~ ^nginx:1\\.", in: docs) == nil)
        #expect(ConfigRuntime.check("spec.template.spec.containers count 1", in: docs) == nil)
        #expect(ConfigRuntime.check("doc[1] kind == Service", in: docs) == nil)
        #expect(ConfigRuntime.check("spec.replicas == 2", in: docs) != nil)
    }

    @Test func sequencesAtKeyIndentationAndBlockScalars() throws {
        let docs = try YAMLParser.parseDocuments("on:\n  push:\n    branches: [main]\njobs:\n  test:\n    steps:\n    - uses: actions/checkout@v4\n    - name: Test\n      run: |\n        npm ci\n        npm test\n")
        #expect(docs[0].value(at: "jobs.test.steps[1].run") == .scalar("npm ci\nnpm test"))
        #expect(docs[0].value(at: "on.push.branches[0]") == .scalar("main"))
    }

    @Test func reportsErrorsWithLines() {
        #expect(throws: YAMLError.self) { try YAMLParser.parseDocuments("a: 1\n\tb: 2\n") }
        do { _ = try YAMLParser.parseDocuments("a:\n  b: 1\n   c: 2\n"); Issue.record("should fail") } catch let e as YAMLError { #expect(e.line == 3) } catch {}
    }

    @Test func dockerfileInstructions() async {
        let text = "# build\nFROM python:3.13-slim\nRUN pip install \\\n    flask\nCMD [\"python\", \"app.py\"]\n"
        #expect(ConfigRuntime.dockerInstructions(text).map(\.keyword) == ["FROM", "RUN", "CMD"])
        let bad = await ConfigRuntime().execute(ExecutionRequest(files: [SourceFile(name: "Dockerfile", language: "dockerfile", contents: "RUN ls")], entry: "Dockerfile")) { _ in }
        #expect(bad.outcome == .exitFailure)
    }
}
