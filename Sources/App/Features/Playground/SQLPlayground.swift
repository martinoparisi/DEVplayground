import AppKit
import SwiftUI

/// SQL playground backed by isolated SQLite databases (a scratch in-memory DB or files the learner creates),
/// or by the optional PostgreSQL/MySQL servers running in Docker (`server` set).
@MainActor
@Observable
final class SQLPlaygroundStore {
    private weak var model: AppModel?
    private(set) var databases: [URL] = []
    /// nil = scratch in-memory database.
    private(set) var current: URL?
    private(set) var engine: SQLEngine
    var script = ""
    private(set) var output: SQLRunOutput?
    private(set) var isRunning = false
    private(set) var schema: [TableSchema] = []
    var selectedResult = 0
    var errorMessage: String?
    /// Non-nil when a PostgreSQL/MySQL server is the active engine.
    private(set) var server: SQLServer?
    private(set) var serverDatabases: [String] = []
    private(set) var serverDatabase: String?
    private(set) var isStartingServer = false
    private var runTask: Task<Void, Never>?

    init(model: AppModel) {
        self.model = model
        engine = try! SQLEngine()
        script = model.database.preference("sql.script.scratch", as: String.self)
            ?? "-- Load a sample dataset from the toolbar, or create your own tables.\nSELECT sqlite_version();\n"
        model.terminationFlushers.append { [weak self] in self?.persistScript() }
        reloadDatabases()
        refreshSchema()
    }

    var currentName: String {
        if let server { return serverDatabase.map { Self.displayName($0) } ?? server.displayName }
        return current?.deletingPathExtension().lastPathComponent ?? "Scratch (in memory)"
    }
    private var scriptKey: String {
        if let server { return "sql.script.\(server.id).\(serverDatabase ?? "")" }
        return "sql.script." + (current?.lastPathComponent ?? "scratch")
    }
    var engineID: String { server?.id ?? "sqlite" }

    static func displayName(_ database: String) -> String { String(database.dropFirst(3)) }

    /// Switches between SQLite and a Docker database server.
    func selectEngine(_ id: String) {
        guard id != engineID, let model else { return }
        persistScript()
        guard let target = SQLServer.named(id) else {
            server = nil; serverDatabase = nil; serverDatabases = []
            select(nil)
            return
        }
        if let status = model.status(ofRuntime: id), !status.isAvailable {
            errorMessage = status.hint ?? "\(target.displayName) needs Docker. Open Settings › Runtimes."
            return
        }
        server = target
        serverDatabase = nil
        output = nil
        schema = []
        isStartingServer = true
        Task {
            do {
                try await SQLServerManager.shared.ensureRunning(target)
                var names = await SQLServerManager.shared.databases(target)
                if names.isEmpty {
                    try await SQLServerManager.shared.createDatabase(target, name: "dp_playground")
                    names = ["dp_playground"]
                }
                guard self.server == target else { return }
                self.serverDatabases = names.filter { !$0.hasPrefix("dp_tmp_") }
                self.isStartingServer = false
                self.selectServerDatabase(self.serverDatabases.first ?? "dp_playground")
            } catch {
                self.isStartingServer = false
                self.errorMessage = "\(error)"
                self.server = nil
            }
        }
    }

    func selectServerDatabase(_ name: String) {
        persistScript()
        serverDatabase = name
        output = nil
        script = model?.database.preference(scriptKey, as: String.self)
            ?? (server?.dialect == .postgres ? "SELECT version();\n" : "SELECT VERSION();\n")
        refreshSchema()
    }

    func reloadDatabases() {
        guard let model else { return }
        databases = ((try? FileManager.default.contentsOfDirectory(at: model.paths.sqlDatabases, includingPropertiesForKeys: nil)) ?? [])
            .filter { $0.pathExtension == "sqlite" }
            .sorted { $0.lastPathComponent < $1.lastPathComponent }
    }

    func select(_ url: URL?) {
        persistScript()
        do {
            engine = try SQLEngine(path: url?.path)
            current = url
            output = nil
            script = model?.database.preference(scriptKey, as: String.self) ?? "SELECT name FROM sqlite_schema WHERE type = 'table';\n"
            refreshSchema()
        } catch { errorMessage = String(localized: "Could not open \(url?.lastPathComponent ?? "database"): \(error.localizedDescription)") }
    }

    func createDatabase(named raw: String) {
        if let server {
            let slug = raw.lowercased().map { $0.isLetter || $0.isNumber ? $0 : "_" }
            let name = "dp_" + String(String(slug).prefix(40))
            guard SQLServer.isValidDatabaseName(name) else { errorMessage = String(localized: "Use letters, digits and underscores."); return }
            Task {
                do {
                    try await SQLServerManager.shared.createDatabase(server, name: name)
                    self.serverDatabases = Array(Set(self.serverDatabases + [name])).sorted()
                    self.selectServerDatabase(name)
                } catch { self.errorMessage = "\(error)" }
            }
            return
        }
        guard let model else { return }
        let name = raw.trimmingCharacters(in: .whitespacesAndNewlines).replacingOccurrences(of: "/", with: "-")
        guard !name.isEmpty else { return }
        let url = model.paths.sqlDatabases.appendingPathComponent(name + ".sqlite")
        guard !FileManager.default.fileExists(atPath: url.path) else { errorMessage = String(localized: "A database named \(name) already exists."); return }
        reloadDatabases()
        select(url)
        reloadDatabases()
    }

    func loadDataset(_ name: String) {
        if let server, let database = serverDatabase {
            guard let sql = model?.datasets.sql(named: name, runtime: server.id) else { return }
            Task {
                let result = await SQLServerManager.shared.run(server, database: database, script: sql, timeout: 60, maxRows: 0)
                if let error = result.error { self.errorMessage = String(localized: "Loading \(name) failed: \(error.message)") }
                self.refreshSchema()
            }
            return
        }
        guard let sql = model?.datasets.sql(named: name) else { return }
        let result = engine.run(sql, timeout: 20, maxRows: 0)
        if let error = result.error { errorMessage = String(localized: "Loading \(name) failed: \(error.message)") }
        refreshSchema()
    }

    /// Drops every table, view, index and trigger in the current database.
    func reset() {
        if let server, let database = serverDatabase {
            Task {
                await SQLServerManager.shared.dropDatabase(server, name: database)
                do { try await SQLServerManager.shared.createDatabase(server, name: database) } catch { self.errorMessage = "\(error)" }
                self.output = nil
                self.refreshSchema()
            }
            return
        }
        if current == nil {
            engine = (try? SQLEngine()) ?? engine
        } else {
            let objects = (try? engine.connection.query("SELECT type, name FROM sqlite_schema WHERE name NOT LIKE 'sqlite_%' AND type IN ('view','table')")) ?? []
            _ = engine.run("PRAGMA foreign_keys = OFF;")
            for row in objects {
                guard let type = row["type"].string, let name = row["name"].string else { continue }
                _ = engine.run("DROP \(type == "view" ? "VIEW" : "TABLE") IF EXISTS \"\(name.replacingOccurrences(of: "\"", with: "\"\""))\";")
            }
            _ = engine.run("PRAGMA foreign_keys = ON; VACUUM;")
        }
        output = nil
        refreshSchema()
    }

    func trashCurrent() {
        if let server, let database = serverDatabase {
            Task {
                await SQLServerManager.shared.dropDatabase(server, name: database)
                self.serverDatabases.removeAll { $0 == database }
                if let next = self.serverDatabases.first { self.selectServerDatabase(next) } else { self.serverDatabase = nil; self.schema = [] }
            }
            return
        }
        guard let url = current else { return }
        engine = (try? SQLEngine()) ?? engine
        try? FileManager.default.trashItem(at: url, resultingItemURL: nil)
        for suffix in ["-wal", "-shm"] { try? FileManager.default.removeItem(atPath: url.path + suffix) }
        current = nil
        reloadDatabases()
        select(nil)
    }

    func run(_ sql: String? = nil) {
        guard !isRunning else { return }
        persistScript()
        isRunning = true
        let engine = engine
        let text = sql ?? script
        let timeout = model?.settings.limits.wallSeconds ?? 10
        if let server {
            guard let database = serverDatabase else { isRunning = false; return }
            runTask = Task {
                let result = await SQLServerManager.shared.run(server, database: database, script: text, timeout: timeout)
                self.output = result
                self.selectedResult = max(0, (result.results.lastIndex(where: \.isQuery) ?? result.results.count - 1))
                self.isRunning = false
                self.refreshSchema()
            }
            return
        }
        Task {
            let result = await Task.detached { engine.run(text, timeout: timeout) }.value
            self.output = result
            self.selectedResult = max(0, (result.results.lastIndex(where: \.isQuery) ?? result.results.count - 1))
            self.isRunning = false
            self.refreshSchema()
        }
    }

    func stop() {
        if server != nil { runTask?.cancel(); return }
        engine.interrupt()
    }

    func refreshSchema() {
        if let server {
            guard let database = serverDatabase else { schema = []; return }
            Task {
                let tables = await SQLServerManager.shared.schema(server, database: database)
                if self.server == server, self.serverDatabase == database { self.schema = tables }
            }
            return
        }
        schema = engine.schema()
    }

    func persistScript() { try? model?.database.setPreference(scriptKey, script) }

    var completionSchema: [String: [String]] {
        Dictionary(uniqueKeysWithValues: schema.map { ($0.name, $0.columns.map(\.name)) })
    }
}

struct SQLPlaygroundView: View {
    @Bindable var store: SQLPlaygroundStore
    @Environment(AppModel.self) private var model
    @State private var newDatabase = false
    @State private var nameField = ""
    @State private var showDiagram = false
    @State private var confirmReset = false

    var body: some View {
        HSplitView {
            schemaSidebar.frame(minWidth: 200, idealWidth: 240, maxWidth: 340, maxHeight: .infinity, alignment: .top)
            VSplitView {
                CodeEditor(documentID: "sql/" + store.currentName, language: "sql", text: store.script,
                           sqlSchema: store.completionSchema,
                           onChange: { _, t in store.script = t }, onRun: { store.run() }, onSave: store.persistScript)
                    .frame(maxWidth: .infinity, minHeight: 160, maxHeight: .infinity)
                resultsArea.frame(maxWidth: .infinity, minHeight: 160, idealHeight: 280)
            }
            .frame(minWidth: 420, maxWidth: .infinity, maxHeight: .infinity)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .toolbar {
            ToolbarItemGroup {
                Picker("Engine", selection: Binding(get: { store.engineID }, set: { store.selectEngine($0) })) {
                    Text("SQLite").tag("sqlite")
                    ForEach(SQLServer.all) { server in Text(server.displayName).tag(server.id) }
                }
                .help("SQLite is built in. PostgreSQL and MySQL run in Docker (Settings › Runtimes).")
                if store.isStartingServer {
                    ProgressView().controlSize(.small).help("Starting the database server…")
                }
                Menu {
                    if store.server != nil {
                        ForEach(store.serverDatabases, id: \.self) { name in
                            Button(SQLPlaygroundStore.displayName(name)) { store.selectServerDatabase(name) }
                        }
                    } else {
                        Button("Scratch (in memory)") { store.select(nil) }
                        ForEach(store.databases, id: \.self) { url in
                            Button(url.deletingPathExtension().lastPathComponent) { store.select(url) }
                        }
                    }
                    Divider()
                    Button("New Database…") { nameField = ""; newDatabase = true }
                    if store.current != nil && store.server == nil {
                        Button("Show in Finder") { NSWorkspace.shared.activateFileViewerSelecting([store.current!]) }
                        Button("Move Database to Trash", role: .destructive) { store.trashCurrent() }
                    }
                    if store.server != nil && store.serverDatabase != nil {
                        Button("Delete Database", role: .destructive) { store.trashCurrent() }
                    }
                } label: { Label(store.currentName, systemImage: "cylinder.split.1x2").labelStyle(.titleAndIcon) }
                .disabled(store.isStartingServer)
                Menu {
                    ForEach(model.datasets.names, id: \.self) { name in
                        Button(name.capitalized) { store.loadDataset(name) }
                    }
                } label: { Label("Load dataset", systemImage: "square.and.arrow.down.on.square") }
                .help("Create the sample tables in the current database")
                Button { confirmReset = true } label: { Label("Reset", systemImage: "arrow.counterclockwise") }
                    .help("Drop every table in this database")
                if store.isRunning {
                    Button { store.stop() } label: { Label("Stop", systemImage: "stop.fill") }
                } else {
                    Button { store.run() } label: { Label("Run", systemImage: "play.fill") }
                        .help("Run all statements (⌘R or ⌘↩ in the editor)")
                }
            }
        }
        .focusedSceneValue(\.runCommands, RunCommands(run: { store.run() }, stop: store.stop, clear: { }, isRunning: store.isRunning))
        .alert("New database", isPresented: $newDatabase) {
            TextField("Name", text: $nameField)
            Button("Create") { store.createDatabase(named: nameField) }
            Button("Cancel", role: .cancel) {}
        }
        .alert("SQL", isPresented: Binding(get: { store.errorMessage != nil }, set: { if !$0 { store.errorMessage = nil } })) {
            Button("OK") { store.errorMessage = nil }
        } message: { Text(store.errorMessage ?? "") }
        .confirmationDialog("Drop every table in “\(store.currentName)”?", isPresented: $confirmReset) {
            Button("Reset database", role: .destructive) { store.reset() }
        }
        .sheet(isPresented: $showDiagram) { SchemaDiagram(schema: store.schema) }
        .onDisappear { store.persistScript() }
    }

    private var schemaSidebar: some View {
        VStack(spacing: 0) {
            HStack {
                Text("Schema").font(.headline)
                Spacer()
                Button { showDiagram = true } label: { Label("Schema diagram", systemImage: "rectangle.connected.to.line.below").labelStyle(.iconOnly) }
                    .buttonStyle(.borderless).help("Schema diagram").disabled(store.schema.isEmpty)
                Button { store.refreshSchema() } label: { Label("Refresh", systemImage: "arrow.clockwise").labelStyle(.iconOnly) }.buttonStyle(.borderless).help("Refresh")
            }
            .padding(Spacing.s)
            Divider()
            if store.schema.isEmpty {
                ContentUnavailableView("No tables", systemImage: "tablecells", description: Text("Load a dataset or run CREATE TABLE."))
            } else {
                List {
                    ForEach(store.schema) { table in
                        DisclosureGroup {
                            ForEach(table.columns, id: \.name) { col in
                                HStack(spacing: 4) {
                                    Image(systemName: col.primaryKey ? "key.fill" : table.foreignKeys.contains { $0.column == col.name } ? "link" : "circle.fill")
                                        .font(.system(size: col.primaryKey || table.foreignKeys.contains { $0.column == col.name } ? 10 : 4))
                                        .foregroundStyle(col.primaryKey ? Palette.warning : .secondary)
                                        .frame(width: 14)
                                    Text(col.name).font(.callout)
                                    Spacer()
                                    Text(col.type).font(.caption).foregroundStyle(.secondary)
                                }
                            }
                        } label: {
                            HStack {
                                Image(systemName: table.kind == "view" ? "eye" : "tablecells")
                                Text(table.name)
                                Spacer()
                                Text("\(table.rowCount)").font(.caption).foregroundStyle(.secondary).monospacedDigit()
                            }
                            .contextMenu {
                                Button("Select first 50 rows") {
                                    let q = store.server?.dialect == .mysql ? "`" : "\""
                                    store.run("SELECT * FROM \(q)\(table.name)\(q) LIMIT 50;")
                                }
                                Button("Insert SELECT into editor") { store.script += "\nSELECT * FROM \(table.name) LIMIT 50;\n" }
                            }
                        }
                    }
                }
                .listStyle(.sidebar)
            }
        }
        .background(Palette.canvas)
    }

    @ViewBuilder
    private var resultsArea: some View {
        VStack(spacing: 0) {
            if let output = store.output {
                HStack(spacing: Spacing.s) {
                    if output.results.count > 1 {
                        Picker("Result", selection: $store.selectedResult) {
                            ForEach(output.results) { r in
                                Text("\(r.id + 1). \(r.sql.prefix(28))\(r.sql.count > 28 ? "…" : "")").tag(r.id)
                            }
                        }
                        .frame(maxWidth: 300)
                    }
                    Spacer()
                    Text(output.results.count == 1 ? "1 statement · \(output.duration.durationString)" : "\(output.results.count) statements · \(output.duration.durationString)")
                        .font(.caption).foregroundStyle(.secondary)
                }
                .padding(Spacing.s)
                Divider()
                if let error = output.error {
                    VStack(alignment: .leading, spacing: Spacing.s) {
                        Label(output.interrupted ? String(localized: "Stopped: the query exceeded the time limit or was cancelled.") : error.message, systemImage: "xmark.octagon.fill")
                            .foregroundStyle(Palette.failure)
                        if let statement = output.failedStatement {
                            Text(statement).font(.system(size: 12, design: .monospaced)).foregroundStyle(.secondary)
                        }
                        if let explanation = ErrorExplainer.explain(error.message) {
                            Label(explanation, systemImage: "lightbulb").font(.callout)
                        }
                    }
                    .padding(Spacing.m)
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
                if output.results.indices.contains(store.selectedResult) {
                    let r = output.results[store.selectedResult]
                    if r.isQuery {
                        ResultGrid(result: r)
                    } else {
                        Text(r.changes == 1 ? "1 row affected" : "\(r.changes) rows affected").foregroundStyle(.secondary)
                            .frame(maxWidth: .infinity, maxHeight: .infinity)
                    }
                } else if output.error == nil {
                    Text("Done.").foregroundStyle(.secondary).frame(maxWidth: .infinity, maxHeight: .infinity)
                }
            } else {
                Text("Results appear here. ⌘R runs every statement in the editor.")
                    .foregroundStyle(.secondary)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
        }
        .background(Palette.codeBackground)
    }
}

struct ResultGrid: View {
    let result: SQLStatementResult

    var body: some View {
        let widths = columnWidths
        ScrollView([.horizontal, .vertical]) {
            LazyVStack(alignment: .leading, spacing: 0, pinnedViews: [.sectionHeaders]) {
                Section {
                    ForEach(Array(result.rows.enumerated()), id: \.offset) { index, row in
                        HStack(spacing: 0) {
                            ForEach(Array(row.enumerated()), id: \.offset) { i, value in
                                Text(value.description)
                                    .foregroundStyle(value == .null ? .secondary : .primary)
                                    .italic(value == .null)
                                    .lineLimit(1)
                                    .frame(width: widths[i], alignment: value.double != nil ? .trailing : .leading)
                                    .padding(.horizontal, 6)
                            }
                        }
                        .font(.system(size: 12, design: .monospaced))
                        .padding(.vertical, 3)
                        .background(index % 2 == 0 ? Color.clear : Color.secondary.opacity(0.05))
                        .textSelection(.enabled)
                    }
                } header: {
                    HStack(spacing: 0) {
                        ForEach(Array(result.columns.enumerated()), id: \.offset) { i, c in
                            Text(c).font(.system(size: 12, weight: .semibold, design: .monospaced))
                                .lineLimit(1)
                                .frame(width: widths[i], alignment: .leading).padding(.horizontal, 6)
                        }
                    }
                    .padding(.vertical, 5)
                    .background(.bar)
                }
            }
        }
        .overlay(alignment: .bottomTrailing) {
            Text("\(result.rows.count)\(result.truncated ? "+" : "") rows").font(.caption).padding(6)
                .background(.regularMaterial, in: Capsule()).padding(Spacing.s)
        }
    }

    private var columnWidths: [CGFloat] {
        result.columns.enumerated().map { i, name in
            let longest = result.rows.prefix(200).map { $0[i].description.count }.max() ?? 0
            return CGFloat(min(48, max(name.count, longest, 4))) * 8 + 8
        }
    }
}

/// Table cards with their foreign-key relationships.
private struct SchemaDiagram: View {
    let schema: [TableSchema]
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.m) {
            HStack {
                Text("Schema").font(.title2.weight(.semibold))
                Spacer()
                Button("Done") { dismiss() }.keyboardShortcut(.defaultAction)
            }
            ScrollView {
                LazyVGrid(columns: [GridItem(.adaptive(minimum: 220), alignment: .top)], alignment: .leading, spacing: Spacing.l) {
                    ForEach(schema) { table in
                        VStack(alignment: .leading, spacing: 0) {
                            HStack {
                                Text(table.name).font(.headline)
                                Spacer()
                                Text("\(table.rowCount) rows").font(.caption).foregroundStyle(.secondary)
                            }
                            .padding(Spacing.s)
                            .background(Color.accentColor.opacity(0.12))
                            ForEach(table.columns, id: \.name) { col in
                                HStack {
                                    Text(col.name).font(.system(.callout, design: .monospaced)).fontWeight(col.primaryKey ? .bold : .regular)
                                    Spacer()
                                    Text(col.type + (col.notNull ? " NOT NULL" : "")).font(.caption).foregroundStyle(.secondary)
                                }
                                .padding(.horizontal, Spacing.s).padding(.vertical, 3)
                            }
                            ForEach(table.foreignKeys, id: \.self) { fk in
                                Label("\(fk.column) → \(fk.table).\(fk.target)", systemImage: "arrow.right")
                                    .font(.caption).foregroundStyle(Color.accentColor)
                                    .padding(.horizontal, Spacing.s).padding(.vertical, 3)
                            }
                        }
                        .background(Palette.surface)
                        .clipShape(RoundedRectangle(cornerRadius: Radius.m))
                        .overlay(RoundedRectangle(cornerRadius: Radius.m).strokeBorder(Palette.border))
                    }
                }
            }
        }
        .padding(Spacing.xl)
        .frame(minWidth: 720, minHeight: 480)
    }
}
