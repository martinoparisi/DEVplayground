import SwiftUI

struct PlaygroundView: View {
    @Environment(AppModel.self) private var model
    @AppStorage("playground.mode") private var mode = Mode.code

    enum Mode: String, CaseIterable, Identifiable {
        case code = "Code", web = "Web", sql = "SQL", api = "API", git = "Git Lab"
        var id: String { rawValue }
        var symbol: String {
            switch self {
            case .code: "chevron.left.forwardslash.chevron.right"
            case .web: "globe"
            case .sql: "cylinder.split.1x2"
            case .api: "network"
            case .git: "arrow.triangle.branch"
            }
        }
    }

    var body: some View {
        Group {
            switch mode {
            case .code: CodePlaygroundView(store: model.playground)
            case .web: WebPlaygroundView(store: model.webPlayground)
            case .sql: SQLPlaygroundView(store: model.sqlPlayground)
            case .api: APIPlaygroundView(store: model.apiPlayground)
            case .git: GitLabView(store: model.gitLab)
            }
        }
        .navigationTitle("Playground")
        .toolbar {
            ToolbarItem(placement: .navigation) {
                Picker("Mode", selection: $mode) {
                    ForEach(Mode.allCases) { Label(L($0.rawValue), systemImage: $0.symbol).tag($0) }
                }
                .pickerStyle(.segmented)
                .labelStyle(.titleOnly)
            }
        }
        .studySession("playground", technologyID: nil)
    }
}

struct CodePlaygroundView: View {
    @Bindable var store: PlaygroundStore
    @Environment(AppModel.self) private var model
    @State private var bottomTab = BottomTab.output
    @State private var newWorkspace = false
    @State private var newFile = false
    @State private var renaming: String?
    @State private var nameField = ""
    @State private var controller = CodeEditorController()
    @State private var cursor = (1, 1)
    @State private var formatMessage: String?

    enum BottomTab: String, CaseIterable { case output = "Console", problems = "Problems", terminal = "Terminal" }

    var body: some View {
        HSplitView {
            explorer.frame(minWidth: 180, idealWidth: 210, maxWidth: 280, maxHeight: .infinity, alignment: .top)
            VSplitView {
                editorArea.frame(maxWidth: .infinity, minHeight: 200, maxHeight: .infinity)
                bottomPanel.frame(maxWidth: .infinity, minHeight: 120, idealHeight: 220)
            }
            .frame(minWidth: 420, maxWidth: .infinity, maxHeight: .infinity)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .toolbar { toolbar }
        .focusedSceneValue(\.runCommands, RunCommands(run: store.run, stop: store.runner.stop, clear: store.runner.clear, isRunning: store.runner.isRunning))
        .focusedSceneValue(\.fileCommands, FileCommands(newFile: { nameField = ""; newFile = true }, save: store.saveAll, openFolder: store.openFolderPanel))
        .sheet(isPresented: $newWorkspace) { NewWorkspaceSheet(store: store) }
        .alert("New file", isPresented: $newFile) {
            TextField("name.py", text: $nameField)
            Button("Create") { store.createFile(named: nameField) }
            Button("Cancel", role: .cancel) {}
        } message: { Text("Use a path like src/utils.py to create folders.") }
        .alert("Rename", isPresented: Binding(get: { renaming != nil }, set: { if !$0 { renaming = nil } })) {
            TextField("New name", text: $nameField)
            Button("Rename") { if let r = renaming { store.rename(r, to: nameField) }; renaming = nil }
            Button("Cancel", role: .cancel) { renaming = nil }
        }
        .alert("Playground", isPresented: Binding(get: { store.errorMessage != nil }, set: { if !$0 { store.errorMessage = nil } })) {
            Button("OK") { store.errorMessage = nil }
        } message: { Text(store.errorMessage ?? "") }
        .onDisappear { store.saveAll() }
        // Leaving the Terminal: pick up files it created or changed.
        .onChange(of: bottomTab) { old, _ in if old == .terminal { store.rescan() } }
    }

    @ToolbarContentBuilder
    private var toolbar: some ToolbarContent {
        ToolbarItemGroup {
            Picker("Runtime", selection: $store.runtimeOverride) {
                Text(store.runtimeOverride == nil ? "Auto (\(autoRuntimeName))" : "Auto").tag(String?.none)
                Divider()
                ForEach(model.registry.runtimes, id: \.id) { r in
                    Text(r.displayName + (model.runtimeStatuses[r.id]?.isAvailable == false ? String(localized: " — not installed") : "")).tag(Optional(r.id))
                }
            }
            .frame(width: 210)
            .help("Language runtime used by Run")
            if store.runner.isRunning {
                Button { store.runner.stop() } label: { Label("Stop", systemImage: "stop.fill") }
            } else {
                Button { bottomTab = .output; store.run() } label: { Label("Run", systemImage: "play.fill") }
                    .disabled(store.entryFile == nil)
                    .help("Run \(store.entryFile ?? "") (⌘R)")
            }
        }
    }

    private var autoRuntimeName: String {
        guard let id = store.runtimeID else { return String(localized: "none") }
        return model.registry.runtime(id)?.displayName ?? id
    }

    // MARK: Explorer

    private var explorer: some View {
        VStack(spacing: 0) {
            HStack {
                Menu {
                    ForEach(store.workspaces, id: \.self) { url in
                        Button(url.lastPathComponent) { store.open(url) }
                    }
                    Divider()
                    Button("New Workspace…") { newWorkspace = true }
                    Button("Open Folder…") { store.openFolderPanel() }
                    if let ws = store.workspace {
                        Divider()
                        Button("Show in Finder") { NSWorkspace.shared.activateFileViewerSelecting([ws]) }
                        Button(ws.path.hasPrefix(model.paths.workspaces.path) ? "Move Workspace to Trash" : "Remove from List", role: .destructive) { store.trashWorkspace(ws) }
                    }
                } label: {
                    Label(store.workspace?.lastPathComponent ?? String(localized: "No workspace"), systemImage: "folder")
                        .font(.callout.weight(.semibold))
                }
                .menuStyle(.borderlessButton)
                Spacer()
                Button { nameField = ""; newFile = true } label: { Label("New file", systemImage: "doc.badge.plus").labelStyle(.iconOnly) }
                    .buttonStyle(.borderless).help("New file (⌘N)").disabled(store.workspace == nil)
                Button { store.rescan() } label: { Label("Refresh", systemImage: "arrow.clockwise").labelStyle(.iconOnly) }
                    .buttonStyle(.borderless).help("Refresh").disabled(store.workspace == nil)
            }
            .padding(Spacing.s)
            Divider()
            if store.workspace == nil {
                ContentUnavailableView {
                    Label("No workspace", systemImage: "folder.badge.plus")
                } description: {
                    Text("Create a workspace from a language template or open a folder.")
                } actions: {
                    Button("New Workspace…") { newWorkspace = true }
                }
            } else {
                List(selection: Binding(get: { store.activeFile }, set: { if let f = $0 { store.openFile(f) } })) {
                    ForEach(store.files, id: \.self) { path in
                        HStack(spacing: 6) {
                            Image(systemName: icon(for: path)).foregroundStyle(.secondary).frame(width: 16)
                            Text(path).lineLimit(1).truncationMode(.middle)
                            Spacer()
                            if store.entryOverride == path { Image(systemName: "play.circle").foregroundStyle(Color.accentColor).help("Entry file") }
                            if store.dirty.contains(path) { Circle().fill(.secondary).frame(width: 6, height: 6) }
                        }
                        .tag(path)
                        .contextMenu {
                            Button("Set as Entry File") { store.entryOverride = path }
                            Button("Rename…") { nameField = path; renaming = path }
                            Button("Move to Trash", role: .destructive) { store.trash(path) }
                        }
                    }
                }
                .listStyle(.sidebar)
                .dropDestination(for: URL.self) { urls, _ in
                    for url in urls where !url.hasDirectoryPath {
                        if let text = try? String(contentsOf: url, encoding: .utf8) {
                            store.createFile(named: url.lastPathComponent)
                            store.update(url.lastPathComponent, text)
                            store.saveAll()
                        }
                    }
                    return true
                }
            }
        }
        .background(Palette.canvas)
    }

    private func icon(for path: String) -> String {
        switch RuntimeCatalog.editorLanguage(forFile: path) {
        case "plaintext", "markdown": "doc.text"
        case "json", "yaml": "curlybraces"
        case "html": "globe"
        case "sql": "cylinder"
        default: "chevron.left.forwardslash.chevron.right"
        }
    }

    // MARK: Editor

    private var editorArea: some View {
        VStack(spacing: 0) {
            if !store.openTabs.isEmpty {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 0) {
                        ForEach(store.openTabs, id: \.self) { tab in
                            HStack(spacing: 6) {
                                Text((tab as NSString).lastPathComponent).font(.callout)
                                if store.dirty.contains(tab) { Circle().fill(.secondary).frame(width: 6, height: 6) }
                                Button { store.closeTab(tab) } label: { Label("Close tab", systemImage: "xmark").labelStyle(.iconOnly).font(.caption2) }
                                    .buttonStyle(.borderless)
                                    .help("Close tab")
                            }
                            .padding(.horizontal, Spacing.m).padding(.vertical, 6)
                            .background(store.activeFile == tab ? Palette.textBackground : Color.clear)
                            .contentShape(Rectangle())
                            .onTapGesture { store.activeFile = tab }
                            Divider()
                        }
                    }
                }
                .frame(height: 30)
                .background(Palette.surface)
                Divider()
            }
            if let file = store.activeFile, let text = store.contents[file] {
                CodeEditor(
                    documentID: (store.workspace?.path ?? "") + "/" + file,
                    language: RuntimeCatalog.editorLanguage(forFile: file),
                    text: text,
                    diagnostics: (store.runner.lastResult?.diagnostics ?? []).filter { $0.file == nil || $0.file == file },
                    onChange: { _, t in store.update(file, t) },
                    onRun: { bottomTab = .output; store.run() },
                    onSave: store.saveAll,
                    onCursor: { cursor = ($0, $1) },
                    controller: controller,
                    onFormat: { message in
                        formatMessage = message
                        if message != nil { Task { try? await Task.sleep(for: .seconds(6)); formatMessage = nil } }
                    }
                )
                HStack(spacing: Spacing.m) {
                    Text("Ln \(cursor.0), Col \(cursor.1)")
                    Text(RuntimeCatalog.editorLanguage(forFile: file).capitalized)
                    Spacer()
                    if let formatMessage { Text(formatMessage).lineLimit(1).truncationMode(.tail) }
                    Button("Find") { controller.find() }.buttonStyle(.borderless)
                    Button("Format") { controller.format() }.buttonStyle(.borderless)
                        .help("Format the file (⇧⌥F): Prettier for web languages and JSON, sql-formatter for SQL, clang-format, swift-format, gofmt, rustfmt or ruff/black when installed")
                    Label(model.executionMode == .sandboxed ? "Sandboxed" : "Host execution", systemImage: model.executionMode == .sandboxed ? "lock.shield" : "exclamationmark.shield")
                        .foregroundStyle(model.executionMode == .sandboxed ? Color.secondary : Palette.warning)
                }
                .font(.caption)
                .foregroundStyle(.secondary)
                .padding(.horizontal, Spacing.s)
                .padding(.vertical, 3)
                .background(Palette.surface)
            } else {
                ContentUnavailableView("No file open", systemImage: "doc", description: Text("Select a file in the explorer."))
            }
        }
    }

    // MARK: Bottom

    private func startTerminal() {
        guard let workspace = store.workspace else { return }
        store.saveAll()
        store.terminal.start(directory: workspace, mode: model.executionMode, limits: model.settings.limits)
    }

    private var bottomPanel: some View {
        VStack(spacing: 0) {
            HStack {
                Picker("Panel", selection: $bottomTab) {
                    ForEach(BottomTab.allCases, id: \.self) { tab in
                        let count = store.runner.lastResult?.diagnostics.count ?? 0
                        Text(tab == .problems && count > 0 ? String(localized: "Problems (\(count))") : L(tab.rawValue))
                    }
                }
                .pickerStyle(.segmented).labelsHidden().fixedSize()
                Spacer()
                if bottomTab == .terminal {
                    if let status = store.terminal.status { Text(status).font(.caption).foregroundStyle(.secondary).lineLimit(1) }
                    Button { startTerminal() } label: { Label("Restart", systemImage: "arrow.clockwise") }
                        .help("Close this shell and open a new one in the workspace folder")
                    Button { store.rescan() } label: { Label("Refresh", systemImage: "arrow.triangle.2.circlepath").labelStyle(.iconOnly) }
                        .buttonStyle(.borderless).help("Refresh the file list after creating files in the terminal")
                } else {
                    TextField("stdin (optional)", text: $store.stdin)
                        .textFieldStyle(.roundedBorder)
                        .font(.system(size: 12, design: .monospaced))
                        .frame(maxWidth: 360)
                    Button { store.runner.clear() } label: { Label("Clear Output", systemImage: "trash").labelStyle(.iconOnly) }
                        .buttonStyle(.borderless).help("Clear output (⌥⌘K)")
                }
            }
            .padding(Spacing.s)
            Divider()
            switch bottomTab {
            case .terminal:
                TerminalView(session: store.terminal)
                    .onAppear { if !store.terminal.isRunning || store.terminal.directory != store.workspace { startTerminal() } }
                    .onDisappear { store.rescan() }
            case .output:
                ConsoleView(runner: store.runner, limits: model.settings.limits)
            case .problems:
                let diagnostics = store.runner.lastResult?.diagnostics ?? []
                if diagnostics.isEmpty {
                    Text("No problems reported by the last run.").foregroundStyle(.secondary).frame(maxWidth: .infinity, maxHeight: .infinity)
                } else {
                    List(Array(diagnostics.enumerated()), id: \.offset) { _, d in
                        Button {
                            if let f = d.file, store.files.contains(f) { store.openFile(f) }
                            controller.goToLine(d.line)
                        } label: {
                            HStack(alignment: .firstTextBaseline) {
                                Image(systemName: d.severity == .error ? "xmark.octagon.fill" : "exclamationmark.triangle.fill")
                                    .foregroundStyle(d.severity == .error ? Palette.failure : Palette.warning)
                                Text(d.message).lineLimit(2)
                                Spacer()
                                Text("\(d.file ?? ""):\(d.line)").foregroundStyle(.secondary).monospacedDigit()
                            }
                            .font(.callout)
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
        }
    }
}

private struct NewWorkspaceSheet: View {
    let store: PlaygroundStore
    @Environment(AppModel.self) private var model
    @Environment(\.dismiss) private var dismiss
    @State private var runtimeID = "python"
    @State private var name = ""

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.l) {
            Text("New Workspace").font(.title2.weight(.semibold))
            Form {
                TextField("Name", text: $name, prompt: Text("My experiment"))
                Picker("Language", selection: $runtimeID) {
                    ForEach(model.registry.runtimes, id: \.id) { r in
                        Text(r.displayName + (model.runtimeStatuses[r.id]?.isAvailable == false ? String(localized: " (not installed)") : "")).tag(r.id)
                    }
                }
            }
            if let runtime = model.registry.runtime(runtimeID), model.runtimeStatuses[runtimeID]?.isAvailable == false {
                Label("\(runtime.displayName) is not installed. \(runtime.install.summary) \(runtime.install.commands.joined(separator: " "))", systemImage: "info.circle")
                    .font(.callout).foregroundStyle(.secondary)
            }
            HStack {
                Spacer()
                Button("Cancel") { dismiss() }.keyboardShortcut(.cancelAction)
                Button("Create") {
                    store.createWorkspace(runtimeID: runtimeID, name: name.isEmpty ? "\(model.registry.runtime(runtimeID)?.displayName ?? runtimeID) scratch" : name)
                    dismiss()
                }
                .keyboardShortcut(.defaultAction)
                .buttonStyle(.borderedProminent)
            }
        }
        .padding(Spacing.xl)
        .frame(width: 460)
    }
}
