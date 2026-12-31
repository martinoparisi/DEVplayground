import AppKit
import SwiftUI

/// Multi-file code workspaces stored as real folders (Application Support/Dev Playground/Workspaces,
/// or a folder the learner opened). Runs copy the files into a sandboxed temporary directory, so a run
/// can never modify the workspace itself.
@MainActor
@Observable
final class PlaygroundStore {
    private weak var model: AppModel?
    private(set) var workspaces: [URL] = []
    private(set) var workspace: URL?
    private(set) var files: [String] = []
    private(set) var contents: [String: String] = [:]
    private(set) var dirty: Set<String> = []
    var openTabs: [String] = []
    var activeFile: String?
    /// Runtime chosen explicitly; nil = inferred from the entry file's extension.
    var runtimeOverride: String?
    var entryOverride: String?
    var stdin = ""
    let runner = CodeRunner()
    let terminal = TerminalSession()
    var errorMessage: String?
    @ObservationIgnored private var saveTask: Task<Void, Never>?

    static let maxFileBytes = 512 * 1024

    init(model: AppModel) {
        self.model = model
        model.terminationFlushers.append { [weak self] in self?.saveAll() }
        reloadWorkspaces()
        if let last = model.database.preference("playground.lastWorkspace", as: String.self).map({ URL(fileURLWithPath: $0) }),
           FileManager.default.fileExists(atPath: last.path) {
            open(last)
        } else if let first = workspaces.first {
            open(first)
        }
    }

    var recentExternal: [URL] {
        (model?.database.preference("playground.recent", as: [String].self) ?? []).map { URL(fileURLWithPath: $0) }
            .filter { FileManager.default.fileExists(atPath: $0.path) }
    }

    func reloadWorkspaces() {
        guard let model else { return }
        let fm = FileManager.default
        let owned = ((try? fm.contentsOfDirectory(at: model.paths.workspaces, includingPropertiesForKeys: [.contentModificationDateKey])) ?? [])
            .filter { $0.hasDirectoryPath }
            .sorted { $0.lastPathComponent.localizedStandardCompare($1.lastPathComponent) == .orderedAscending }
        workspaces = owned + recentExternal.filter { !owned.contains($0) }
    }

    // MARK: Workspace lifecycle

    func createWorkspace(runtimeID: String, name: String) {
        guard let model, let runtime = model.registry.runtime(runtimeID) else { return }
        let safe = name.trimmingCharacters(in: .whitespacesAndNewlines).replacingOccurrences(of: "/", with: "-")
        guard !safe.isEmpty else { return }
        var dir = model.paths.workspaces.appendingPathComponent(safe, isDirectory: true)
        var n = 2
        while FileManager.default.fileExists(atPath: dir.path) {
            dir = model.paths.workspaces.appendingPathComponent("\(safe) \(n)", isDirectory: true); n += 1
        }
        do {
            try FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
            try runtime.helloWorld.write(to: dir.appendingPathComponent(runtime.defaultEntry), atomically: true, encoding: .utf8)
            reloadWorkspaces()
            open(dir)
        } catch { errorMessage = error.localizedDescription }
    }

    func openFolderPanel() {
        let panel = NSOpenPanel()
        panel.canChooseDirectories = true
        panel.canChooseFiles = false
        panel.allowsMultipleSelection = false
        panel.prompt = String(localized: "Open")
        panel.message = String(localized: "Choose a folder to edit in the Playground. Runs use a sandboxed copy; edits are saved to this folder.")
        guard panel.runModal() == .OK, let url = panel.url else { return }
        var recent = model?.database.preference("playground.recent", as: [String].self) ?? []
        recent.removeAll { $0 == url.path }
        recent.insert(url.path, at: 0)
        try? model?.database.setPreference("playground.recent", Array(recent.prefix(8)))
        reloadWorkspaces()
        open(url)
    }

    func open(_ url: URL) {
        saveAll()
        workspace = url
        contents = [:]
        dirty = []
        openTabs = []
        activeFile = nil
        runtimeOverride = nil
        entryOverride = nil
        runner.clear()
        rescan()
        if let first = files.first(where: { RuntimeCatalog.editorLanguage(forFile: $0) != "plaintext" }) ?? files.first {
            openFile(first)
        }
        try? model?.database.setPreference("playground.lastWorkspace", url.path)
    }

    func rescan() {
        guard let workspace else { files = []; return }
        let fm = FileManager.default
        var result: [String] = []
        if let enumerator = fm.enumerator(at: workspace, includingPropertiesForKeys: [.isRegularFileKey, .fileSizeKey],
                                          options: [.skipsHiddenFiles, .skipsPackageDescendants]) {
            for case let url as URL in enumerator {
                let rel = url.path.replacingOccurrences(of: workspace.path + "/", with: "")
                if ["node_modules", "build", "target", "__pycache__", ".git"].contains(where: { rel.hasPrefix($0 + "/") || rel == $0 }) {
                    enumerator.skipDescendants(); continue
                }
                let values = try? url.resourceValues(forKeys: [.isRegularFileKey, .fileSizeKey])
                if values?.isRegularFile == true, (values?.fileSize ?? 0) <= Self.maxFileBytes { result.append(rel) }
                if result.count >= 300 { break }
            }
        }
        files = result.sorted { $0.localizedStandardCompare($1) == .orderedAscending }
        // Files changed or deleted outside the editor (e.g. from the Terminal) are reloaded,
        // unless they have unsaved edits — those win, as in any editor.
        for (path, cached) in contents where !dirty.contains(path) {
            let disk = try? String(contentsOf: workspace.appendingPathComponent(path), encoding: .utf8)
            if let disk {
                if disk != cached { contents[path] = disk }
            } else if !fm.fileExists(atPath: workspace.appendingPathComponent(path).path) {
                contents[path] = nil
                openTabs.removeAll { $0 == path }
                if activeFile == path { activeFile = openTabs.last }
            }
        }
    }

    // MARK: Files

    func openFile(_ path: String) {
        guard let workspace else { return }
        if contents[path] == nil {
            let url = workspace.appendingPathComponent(path)
            guard let text = try? String(contentsOf: url, encoding: .utf8) else {
                errorMessage = String(localized: "\(path) is not a UTF-8 text file.")
                return
            }
            contents[path] = text
        }
        if !openTabs.contains(path) { openTabs.append(path) }
        activeFile = path
    }

    func closeTab(_ path: String) {
        if dirty.contains(path) { save(path) }
        openTabs.removeAll { $0 == path }
        if activeFile == path { activeFile = openTabs.last }
    }

    func update(_ path: String, _ text: String) {
        guard contents[path] != text else { return }
        contents[path] = text
        dirty.insert(path)
        if model?.settings.autosave == true {
            saveTask?.cancel()
            saveTask = Task { [weak self] in
                try? await Task.sleep(for: .seconds(1))
                guard !Task.isCancelled else { return }
                self?.saveAll()
            }
        }
    }

    func save(_ path: String) {
        guard let workspace, let text = contents[path] else { return }
        do {
            try text.write(to: workspace.appendingPathComponent(path), atomically: true, encoding: .utf8)
            dirty.remove(path)
        } catch { errorMessage = String(localized: "Could not save \(path): \(error.localizedDescription)") }
    }

    func saveAll() { dirty.forEach(save) }

    func createFile(named raw: String) {
        guard let workspace else { return }
        let name = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        guard Self.isValidRelativePath(name) else { errorMessage = String(localized: "“\(name)” is not a valid file name."); return }
        let url = workspace.appendingPathComponent(name)
        guard !FileManager.default.fileExists(atPath: url.path) else { errorMessage = String(localized: "\(name) already exists."); return }
        do {
            try FileManager.default.createDirectory(at: url.deletingLastPathComponent(), withIntermediateDirectories: true)
            try "".write(to: url, atomically: true, encoding: .utf8)
            rescan()
            openFile(name)
        } catch { errorMessage = error.localizedDescription }
    }

    func rename(_ path: String, to raw: String) {
        guard let workspace else { return }
        let name = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        guard Self.isValidRelativePath(name), name != path else { return }
        save(path)
        do {
            let target = workspace.appendingPathComponent(name)
            try FileManager.default.createDirectory(at: target.deletingLastPathComponent(), withIntermediateDirectories: true)
            try FileManager.default.moveItem(at: workspace.appendingPathComponent(path), to: target)
            contents[name] = contents.removeValue(forKey: path)
            openTabs = openTabs.map { $0 == path ? name : $0 }
            if activeFile == path { activeFile = name }
            if entryOverride == path { entryOverride = name }
            rescan()
        } catch { errorMessage = error.localizedDescription }
    }

    /// Moves the file to the Trash (recoverable), never deletes outright.
    func trash(_ path: String) {
        guard let workspace else { return }
        do {
            try FileManager.default.trashItem(at: workspace.appendingPathComponent(path), resultingItemURL: nil)
            contents[path] = nil
            dirty.remove(path)
            openTabs.removeAll { $0 == path }
            if activeFile == path { activeFile = openTabs.last }
            rescan()
        } catch { errorMessage = error.localizedDescription }
    }

    func trashWorkspace(_ url: URL) {
        guard let model else { return }
        if url.path.hasPrefix(model.paths.workspaces.path) {
            try? FileManager.default.trashItem(at: url, resultingItemURL: nil)
        } else {
            var recent = model.database.preference("playground.recent", as: [String].self) ?? []
            recent.removeAll { $0 == url.path }
            try? model.database.setPreference("playground.recent", recent)
        }
        if workspace == url { workspace = nil; files = []; openTabs = []; activeFile = nil }
        reloadWorkspaces()
    }

    static func isValidRelativePath(_ name: String) -> Bool {
        !name.isEmpty && !name.hasPrefix("/") && !name.split(separator: "/").contains("..") && !name.contains("\0")
    }

    // MARK: Running

    var entryFile: String? { entryOverride ?? activeFile }

    var runtimeID: String? {
        if let runtimeOverride { return runtimeOverride }
        guard let entry = entryFile else { return nil }
        return RuntimeCatalog.runtimeID(forLanguage: RuntimeCatalog.editorLanguage(forFile: entry) == "shell" ? "bash" : RuntimeCatalog.editorLanguage(forFile: entry))
    }

    func run() {
        guard let model, let entry = entryFile else { return }
        guard let runtimeID, runtimeID != "web" else {
            errorMessage = String(localized: "No runtime runs “\(entry)”. Choose a runtime in the toolbar, or open HTML in the Web playground.")
            return
        }
        saveAll()
        var sources: [SourceFile] = []
        for path in files {
            if let text = contents[path] ?? workspace.flatMap({ try? String(contentsOf: $0.appendingPathComponent(path), encoding: .utf8) }) {
                sources.append(SourceFile(name: path, language: RuntimeCatalog.editorLanguage(forFile: path), contents: text))
            }
        }
        runner.run(runtimeID: runtimeID, files: sources, entry: entry, stdin: stdin, interactive: stdin.isEmpty, model: model)
        try? model.database.log(.playgroundRun, refID: workspace?.lastPathComponent ?? "", technologyID: nil, title: String(localized: "Ran \(entry)"))
    }
}
