import AppKit
import SwiftUI

struct WebTemplate: Identifiable {
    let id: String
    let title: String
    let summary: String
    let needsInternet: Bool
    let files: [String: String]
}

/// HTML/CSS/JS projects saved as folders, with a live WebKit preview.
@MainActor
@Observable
final class WebPlaygroundStore {
    private weak var model: AppModel?
    private(set) var projects: [URL] = []
    private(set) var project: URL?
    private(set) var files: [String] = []
    private(set) var contents: [String: String] = [:]
    var activeFile = "index.html"
    var device = Device.desktop
    var console: [WebConsoleMessage] = []
    private(set) var revision = 0
    var errorMessage: String?
    @ObservationIgnored private var reloadTask: Task<Void, Never>?

    enum Device: String, CaseIterable, Identifiable {
        case desktop = "Desktop", tablet = "Tablet", mobile = "Mobile"
        var id: String { rawValue }
        var width: CGFloat? { switch self { case .desktop: nil; case .tablet: 768; case .mobile: 390 } }
        var symbol: String { switch self { case .desktop: "desktopcomputer"; case .tablet: "ipad"; case .mobile: "iphone" } }
    }

    init(model: AppModel) {
        self.model = model
        reload()
        if let first = projects.first { open(first) }
    }

    func reload() {
        guard let model else { return }
        projects = ((try? FileManager.default.contentsOfDirectory(at: model.paths.webProjects, includingPropertiesForKeys: nil)) ?? [])
            .filter(\.hasDirectoryPath).sorted { $0.lastPathComponent < $1.lastPathComponent }
    }

    func create(from template: WebTemplate, name: String) {
        guard let model else { return }
        var dir = model.paths.webProjects.appendingPathComponent(name.isEmpty ? template.title : name, isDirectory: true)
        var n = 2
        while FileManager.default.fileExists(atPath: dir.path) {
            dir = model.paths.webProjects.appendingPathComponent("\(name.isEmpty ? template.title : name) \(n)", isDirectory: true); n += 1
        }
        do {
            try FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
            for (file, text) in template.files { try text.write(to: dir.appendingPathComponent(file), atomically: true, encoding: .utf8) }
            reload()
            open(dir)
        } catch { errorMessage = error.localizedDescription }
    }

    func open(_ url: URL) {
        project = url
        let names = ((try? FileManager.default.contentsOfDirectory(atPath: url.path)) ?? [])
            .filter { WebPlaygroundStore.editableExtensions.contains(($0 as NSString).pathExtension) }
            .sorted { order($0) < order($1) }
        files = names
        contents = Dictionary(uniqueKeysWithValues: names.compactMap { n in
            (try? String(contentsOf: url.appendingPathComponent(n), encoding: .utf8)).map { (n, $0) }
        })
        activeFile = names.first ?? "index.html"
        revision += 1
    }

    /// Files shown in the editor: page, styles, scripts (including JSX/TypeScript for the bundled JSX runner) and data.
    static let editableExtensions: Set<String> = ["html", "css", "js", "mjs", "jsx", "ts", "tsx", "json"]

    private func order(_ name: String) -> Int {
        name == "index.html" ? 0 : name.hasSuffix(".html") ? 1 : name.hasSuffix(".css") ? 2 : 3
    }

    func update(_ file: String, _ text: String) {
        guard let project, contents[file] != text else { return }
        contents[file] = text
        do { try text.write(to: project.appendingPathComponent(file), atomically: true, encoding: .utf8) } catch {
            errorMessage = error.localizedDescription
        }
        reloadTask?.cancel()
        reloadTask = Task { [weak self] in
            try? await Task.sleep(for: .milliseconds(450))
            guard !Task.isCancelled else { return }
            self?.revision += 1
        }
    }

    func addFile(_ raw: String) {
        guard let project else { return }
        let name = raw.trimmingCharacters(in: .whitespaces)
        guard PlaygroundStore.isValidRelativePath(name), !name.contains("/"), Self.editableExtensions.contains((name as NSString).pathExtension) else {
            errorMessage = String(localized: "Use a name ending in .html, .css, .js, .jsx, .ts or .json."); return
        }
        try? "".write(to: project.appendingPathComponent(name), atomically: true, encoding: .utf8)
        open(project)
        activeFile = name
    }

    func trashProject() {
        guard let project else { return }
        try? FileManager.default.trashItem(at: project, resultingItemURL: nil)
        self.project = nil
        files = []
        contents = [:]
        reload()
        if let first = projects.first { open(first) }
    }

    func refresh() { revision += 1 }

    static let templates: [WebTemplate] = [
        WebTemplate(id: "empty", title: String(localized: "Empty page"), summary: String(localized: "A minimal HTML5 document with a stylesheet and a script."), needsInternet: false, files: [
            "index.html": """
            <!doctype html>
            <html lang="en">
            <head>
              <meta charset="utf-8">
              <meta name="viewport" content="width=device-width, initial-scale=1">
              <title>My page</title>
              <link rel="stylesheet" href="style.css">
            </head>
            <body>
              <h1>Hello, web!</h1>
              <p>Edit <code>index.html</code>, <code>style.css</code> and <code>script.js</code>.</p>
              <script src="script.js"></script>
            </body>
            </html>
            """,
            "style.css": "body {\n  font-family: system-ui, sans-serif;\n  margin: 2rem;\n  line-height: 1.5;\n}\n",
            "script.js": "console.log(\"The page loaded\");\n",
        ]),
        WebTemplate(id: "landing", title: String(localized: "Landing page"), summary: String(localized: "Responsive hero, feature grid and call to action using Flexbox and Grid."), needsInternet: false, files: [
            "index.html": """
            <!doctype html>
            <html lang="en">
            <head>
              <meta charset="utf-8">
              <meta name="viewport" content="width=device-width, initial-scale=1">
              <title>Focus — a calmer to-do app</title>
              <link rel="stylesheet" href="style.css">
            </head>
            <body>
              <header class="nav">
                <strong>Focus</strong>
                <nav><a href="#features">Features</a><a href="#pricing">Pricing</a></nav>
              </header>
              <main>
                <section class="hero">
                  <h1>Do less. Finish more.</h1>
                  <p>Focus shows only the three tasks that matter today.</p>
                  <a class="button" href="#signup">Get started</a>
                </section>
                <section id="features" class="features">
                  <article><h2>Three a day</h2><p>A hard limit that forces real priorities.</p></article>
                  <article><h2>Offline first</h2><p>Your list lives on your device.</p></article>
                  <article><h2>No streaks</h2><p>Progress without guilt.</p></article>
                </section>
              </main>
              <footer>Made while learning HTML & CSS.</footer>
            </body>
            </html>
            """,
            "style.css": """
            :root { --accent: #0e8f7e; --text: #1d1f23; --muted: #5c6470; }
            * { box-sizing: border-box; }
            body { margin: 0; font-family: system-ui, sans-serif; color: var(--text); line-height: 1.5; }
            .nav { display: flex; justify-content: space-between; align-items: center; padding: 1rem 2rem; }
            .nav nav { display: flex; gap: 1.5rem; }
            .nav a { color: var(--muted); text-decoration: none; }
            .hero { text-align: center; padding: 5rem 1.5rem; }
            .hero h1 { font-size: clamp(2rem, 6vw, 3.5rem); margin: 0 0 1rem; }
            .hero p { color: var(--muted); font-size: 1.2rem; }
            .button { display: inline-block; margin-top: 1.5rem; padding: .8rem 1.6rem; border-radius: 999px; background: var(--accent); color: white; text-decoration: none; }
            .features { display: grid; grid-template-columns: repeat(auto-fit, minmax(220px, 1fr)); gap: 1.5rem; padding: 2rem; max-width: 1000px; margin: 0 auto; }
            .features article { padding: 1.5rem; border: 1px solid #e3e5e8; border-radius: 12px; }
            footer { text-align: center; padding: 3rem; color: var(--muted); }
            """,
            "script.js": "document.querySelector('.button').addEventListener('click', () => console.log('CTA clicked'));\n",
        ]),
        WebTemplate(id: "portfolio", title: "Portfolio", summary: String(localized: "Personal portfolio with semantic sections and a project grid."), needsInternet: false, files: [
            "index.html": """
            <!doctype html>
            <html lang="en">
            <head>
              <meta charset="utf-8">
              <meta name="viewport" content="width=device-width, initial-scale=1">
              <title>Your Name — Developer</title>
              <link rel="stylesheet" href="style.css">
            </head>
            <body>
              <header>
                <h1>Your Name</h1>
                <p>Student developer learning the web, Python and SQL.</p>
              </header>
              <main>
                <section aria-labelledby="projects-title">
                  <h2 id="projects-title">Projects</h2>
                  <ul class="projects"></ul>
                </section>
                <section aria-labelledby="contact-title">
                  <h2 id="contact-title">Contact</h2>
                  <p><a href="mailto:you@example.com">you@example.com</a></p>
                </section>
              </main>
              <script src="script.js"></script>
            </body>
            </html>
            """,
            "style.css": """
            body { max-width: 760px; margin: 0 auto; padding: 3rem 1.5rem; font-family: system-ui, sans-serif; line-height: 1.6; }
            header p { color: #5c6470; }
            .projects { list-style: none; padding: 0; display: grid; grid-template-columns: repeat(auto-fill, minmax(200px, 1fr)); gap: 1rem; }
            .projects li { border: 1px solid #e3e5e8; border-radius: 10px; padding: 1rem; }
            .projects h3 { margin: 0 0 .3rem; font-size: 1rem; }
            """,
            "script.js": """
            const projects = [
              { name: "Password generator", tech: "Python" },
              { name: "Landing page", tech: "HTML & CSS" },
              { name: "Shop queries", tech: "SQL" },
            ];
            const list = document.querySelector(".projects");
            for (const p of projects) {
              const item = document.createElement("li");
              item.innerHTML = `<h3>${p.name}</h3><span>${p.tech}</span>`;
              list.append(item);
            }
            """,
        ]),
        WebTemplate(id: "todo", title: "To-do app", summary: "Vanilla JavaScript: events, DOM updates and localStorage.", needsInternet: false, files: [
            "index.html": """
            <!doctype html>
            <html lang="en">
            <head>
              <meta charset="utf-8">
              <meta name="viewport" content="width=device-width, initial-scale=1">
              <title>To-do</title>
              <link rel="stylesheet" href="style.css">
            </head>
            <body>
              <main>
                <h1>To-do</h1>
                <form id="new-task">
                  <label for="task" class="visually-hidden">New task</label>
                  <input id="task" placeholder="What needs doing?" autocomplete="off" required>
                  <button>Add</button>
                </form>
                <ul id="tasks"></ul>
                <p id="summary"></p>
              </main>
              <script src="script.js"></script>
            </body>
            </html>
            """,
            "style.css": """
            body { font-family: system-ui, sans-serif; display: grid; place-items: start center; padding: 3rem 1rem; }
            main { width: min(460px, 100%); }
            form { display: flex; gap: .5rem; }
            input { flex: 1; padding: .6rem; border: 1px solid #ccd; border-radius: 8px; }
            button { padding: .6rem 1rem; border: 0; border-radius: 8px; background: #0e8f7e; color: white; }
            li { display: flex; gap: .5rem; align-items: center; padding: .4rem 0; }
            li.done span { text-decoration: line-through; color: #999; }
            .visually-hidden { position: absolute; width: 1px; height: 1px; overflow: hidden; clip: rect(0 0 0 0); }
            """,
            "script.js": """
            const form = document.querySelector("#new-task");
            const input = document.querySelector("#task");
            const list = document.querySelector("#tasks");
            let tasks = [];

            function render() {
              list.innerHTML = "";
              tasks.forEach((task, index) => {
                const li = document.createElement("li");
                li.className = task.done ? "done" : "";
                const box = document.createElement("input");
                box.type = "checkbox";
                box.checked = task.done;
                box.addEventListener("change", () => { task.done = box.checked; render(); });
                const text = document.createElement("span");
                text.textContent = task.title;
                li.append(box, text);
                list.append(li);
              });
              const left = tasks.filter(t => !t.done).length;
              document.querySelector("#summary").textContent = `${left} task${left === 1 ? "" : "s"} left`;
            }

            form.addEventListener("submit", event => {
              event.preventDefault();
              tasks.push({ title: input.value.trim(), done: false });
              input.value = "";
              render();
            });

            render();
            """,
        ]),
        WebTemplate(id: "react", title: "React", summary: String(localized: "React 19 with JSX and hooks — bundled, works offline."), needsInternet: false, files: [
            "index.html": """
            <!doctype html>
            <html lang="en">
            <head>
              <meta charset="utf-8">
              <title>React playground</title>
              <link rel="stylesheet" href="style.css">
              <script src="dplib://react.js"></script>
              <script src="dplib://jsx.js"></script>
            </head>
            <body>
              <div id="root"></div>
              <script type="text/jsx" src="App.jsx"></script>
            </body>
            </html>
            """,
            "style.css": "body { font-family: system-ui, sans-serif; padding: 2rem; }\nbutton { font-size: 1rem; padding: .4rem 1rem; }\nli.done { text-decoration: line-through; color: gray; }\n",
            "App.jsx": """
            import { useState } from "react";
            import { createRoot } from "react-dom/client";

            function TodoList() {
              const [items, setItems] = useState([{ id: 1, text: "Learn JSX", done: true }]);
              const [text, setText] = useState("");

              function add(event) {
                event.preventDefault();
                if (!text.trim()) return;
                setItems([...items, { id: Date.now(), text, done: false }]);
                setText("");
              }

              return (
                <main>
                  <h1>{items.filter(i => !i.done).length} things to do</h1>
                  <form onSubmit={add}>
                    <input value={text} onChange={e => setText(e.target.value)} placeholder="New task" />
                    <button>Add</button>
                  </form>
                  <ul>
                    {items.map(item => (
                      <li key={item.id} className={item.done ? "done" : ""}
                          onClick={() => setItems(items.map(i => i.id === item.id ? { ...i, done: !i.done } : i))}>
                        {item.text}
                      </li>
                    ))}
                  </ul>
                </main>
              );
            }

            createRoot(document.getElementById("root")).render(<TodoList />);
            """,
        ]),
        WebTemplate(id: "react-native", title: String(localized: "React Native (web)"), summary: String(localized: "React Native components (View, Text, StyleSheet, Pressable, FlatList) rendered with React Native for Web."), needsInternet: false, files: [
            "index.html": """
            <!doctype html>
            <html lang="en">
            <head>
              <meta charset="utf-8">
              <title>React Native</title>
              <style>html, body, #root { height: 100%; margin: 0; } #root { display: flex; }</style>
              <script src="dplib://react.js"></script>
              <script src="dplib://react-native.js"></script>
              <script src="dplib://jsx.js"></script>
            </head>
            <body>
              <div id="root"></div>
              <script type="text/jsx" src="App.jsx"></script>
            </body>
            </html>
            """,
            "App.jsx": """
            import { useState } from "react";
            import { AppRegistry, FlatList, Pressable, StyleSheet, Text, View } from "react-native";

            const fruits = ["Apple", "Banana", "Cherry", "Mango"];

            function App() {
              const [selected, setSelected] = useState(null);
              return (
                <View style={styles.screen}>
                  <Text style={styles.title}>Pick a fruit</Text>
                  <FlatList
                    data={fruits}
                    keyExtractor={item => item}
                    renderItem={({ item }) => (
                      <Pressable onPress={() => setSelected(item)} style={[styles.row, selected === item && styles.selected]}>
                        <Text>{item}</Text>
                      </Pressable>
                    )}
                  />
                  <Text style={styles.footer}>{selected ? `You picked ${selected}` : "Nothing selected"}</Text>
                </View>
              );
            }

            const styles = StyleSheet.create({
              screen: { flex: 1, padding: 24, backgroundColor: "#f6f7fb" },
              title: { fontSize: 24, fontWeight: "700", marginBottom: 12 },
              row: { padding: 14, backgroundColor: "white", borderRadius: 10, marginBottom: 8 },
              selected: { backgroundColor: "#c7f0e8" },
              footer: { marginTop: 12, color: "#555" },
            });

            AppRegistry.registerComponent("App", () => App);
            AppRegistry.runApplication("App", { rootTag: document.getElementById("root") });
            """,
        ]),
        WebTemplate(id: "tailwind", title: "Tailwind CSS", summary: String(localized: "Utility-first styling with the Tailwind v4 browser build — bundled, works offline."), needsInternet: false, files: [
            "index.html": """
            <!doctype html>
            <html lang="en">
            <head>
              <meta charset="utf-8">
              <meta name="viewport" content="width=device-width, initial-scale=1">
              <title>Tailwind playground</title>
              <script src="dplib://tailwind.js"></script>
            </head>
            <body class="min-h-screen bg-slate-100 p-8 font-sans">
              <div class="mx-auto max-w-md rounded-2xl bg-white p-6 shadow-lg">
                <h1 class="text-2xl font-bold text-slate-900">Hello, Tailwind</h1>
                <p class="mt-2 text-slate-600">Every class is a single CSS property. Resize the preview to see <span class="font-semibold text-teal-600">md:</span> breakpoints.</p>
                <div class="mt-6 grid grid-cols-1 gap-3 md:grid-cols-2">
                  <button class="rounded-lg bg-teal-600 px-4 py-2 text-white hover:bg-teal-700">Primary</button>
                  <button class="rounded-lg border border-slate-300 px-4 py-2 hover:bg-slate-50">Secondary</button>
                </div>
              </div>
            </body>
            </html>
            """,
        ]),
        WebTemplate(id: "api-client", title: String(localized: "REST + WebSocket client"), summary: "fetch() and WebSocket against the local practice server (PRACTICE_API, PRACTICE_WS).", needsInternet: false, files: [
            "index.html": """
            <!doctype html>
            <html lang="en">
            <head>
              <meta charset="utf-8">
              <title>API client</title>
              <link rel="stylesheet" href="style.css">
            </head>
            <body>
              <h1>Todos from the practice API</h1>
              <form id="add"><input name="title" placeholder="New todo" required> <button>Add</button></form>
              <ul id="list"></ul>
              <h2>Chat (WebSocket)</h2>
              <form id="chat"><input name="message" placeholder="Say something"> <button>Send</button></form>
              <ol id="messages"></ol>
              <script src="script.js"></script>
            </body>
            </html>
            """,
            "style.css": "body { font-family: system-ui, sans-serif; padding: 1.5rem; max-width: 40rem; }\nli.done { color: gray; text-decoration: line-through; }\n",
            "script.js": """
            // PRACTICE_API and PRACTICE_WS are provided by Dev Playground (a local server on 127.0.0.1).
            const list = document.querySelector("#list");

            async function load() {
              const response = await fetch(`${PRACTICE_API}/todos?userId=1`);
              if (!response.ok) throw new Error(`HTTP ${response.status}`);
              const todos = await response.json();
              list.innerHTML = "";
              for (const todo of todos) {
                const li = document.createElement("li");
                li.textContent = todo.title;
                li.className = todo.completed ? "done" : "";
                list.append(li);
              }
            }

            document.querySelector("#add").addEventListener("submit", async event => {
              event.preventDefault();
              const title = new FormData(event.target).get("title");
              const response = await fetch(`${PRACTICE_API}/todos`, {
                method: "POST",
                headers: { "Content-Type": "application/json" },
                body: JSON.stringify({ title, userId: 1 }),
              });
              console.log("POST /todos →", response.status);
              event.target.reset();
              load();
            });

            const socket = new WebSocket(PRACTICE_WS);
            socket.addEventListener("message", event => {
              const li = document.createElement("li");
              li.textContent = event.data;
              document.querySelector("#messages").append(li);
            });
            document.querySelector("#chat").addEventListener("submit", event => {
              event.preventDefault();
              socket.send(new FormData(event.target).get("message"));
              event.target.reset();
            });

            load().catch(error => console.error(error.message));
            """,
        ]),
    ]
}

struct WebPlaygroundView: View {
    @Bindable var store: WebPlaygroundStore
    @Environment(AppModel.self) private var model
    @State private var newProject = false
    @State private var newFile = false
    @State private var nameField = ""

    var body: some View {
        Group {
            if let project = store.project {
                HSplitView {
                    VStack(spacing: 0) {
                        fileTabs
                        Divider()
                        CodeEditor(documentID: project.path + "/" + store.activeFile,
                                   language: RuntimeCatalog.editorLanguage(forFile: store.activeFile),
                                   text: store.contents[store.activeFile] ?? "",
                                   onChange: { id, t in store.update((id as NSString).lastPathComponent, t) },
                                   onRun: store.refresh)
                    }
                    .frame(minWidth: 360)
                    VSplitView {
                        preview(project).frame(minHeight: 240)
                        VStack(spacing: 0) {
                            HStack {
                                Text("Console").font(.caption.weight(.semibold))
                                Spacer()
                                Button("Clear") { store.console = [] }.buttonStyle(.borderless).font(.caption)
                            }
                            .padding(.horizontal, Spacing.s).padding(.vertical, 4)
                            Divider()
                            if store.console.isEmpty {
                                Text("console.log output and page errors appear here.").font(.callout).foregroundStyle(.tertiary)
                                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                            } else {
                                WebConsoleList(messages: store.console)
                            }
                        }
                        .frame(minHeight: 80, idealHeight: 140)
                    }
                    .frame(minWidth: 360)
                }
            } else {
                ContentUnavailableView {
                    Label("No web project", systemImage: "globe")
                } description: {
                    Text("Start from a template: HTML, CSS and JavaScript with a live preview.")
                } actions: {
                    Button("New Project…") { newProject = true }.buttonStyle(.borderedProminent)
                }
            }
        }
        .toolbar {
            ToolbarItemGroup {
                Menu {
                    ForEach(store.projects, id: \.self) { url in Button(url.lastPathComponent) { store.open(url) } }
                    Divider()
                    Button("New Project…") { newProject = true }
                    if let p = store.project {
                        Button("Open in Browser") { NSWorkspace.shared.open(p.appendingPathComponent("index.html")) }
                        Button("Show in Finder") { NSWorkspace.shared.activateFileViewerSelecting([p]) }
                        Button("Move Project to Trash", role: .destructive) { store.trashProject() }
                    }
                } label: { Label(store.project?.lastPathComponent ?? String(localized: "Projects"), systemImage: "folder").labelStyle(.titleAndIcon) }
                Picker("Device", selection: $store.device) {
                    ForEach(WebPlaygroundStore.Device.allCases) { Label(L($0.rawValue), systemImage: $0.symbol).tag($0) }
                }
                .pickerStyle(.segmented)
                .help("Preview width")
                Button { store.refresh() } label: { Label("Reload", systemImage: "arrow.clockwise") }
                    .help("Reload the preview (it also reloads automatically while you type)")
            }
        }
        .focusedSceneValue(\.runCommands, RunCommands(run: store.refresh, stop: {}, clear: { store.console = [] }, isRunning: false))
        .sheet(isPresented: $newProject) { NewWebProjectSheet(store: store) }
        .alert("New file", isPresented: $newFile) {
            TextField("about.html", text: $nameField)
            Button("Create") { store.addFile(nameField) }
            Button("Cancel", role: .cancel) {}
        }
        .alert("Web playground", isPresented: Binding(get: { store.errorMessage != nil }, set: { if !$0 { store.errorMessage = nil } })) {
            Button("OK") { store.errorMessage = nil }
        } message: { Text(store.errorMessage ?? "") }
    }

    private var fileTabs: some View {
        HStack(spacing: 0) {
            ForEach(store.files, id: \.self) { file in
                Button { store.activeFile = file } label: {
                    Text(file).font(.callout)
                        .padding(.horizontal, Spacing.m).padding(.vertical, 6)
                        .background(store.activeFile == file ? Palette.textBackground : Color.clear)
                }
                .buttonStyle(.plain)
            }
            Button { nameField = ""; newFile = true } label: { Label("Add a file", systemImage: "plus").labelStyle(.iconOnly) }
                .buttonStyle(.borderless).padding(.horizontal, Spacing.s).help("Add a file")
            Spacer()
        }
        .background(Palette.surface)
    }

    private func preview(_ project: URL) -> some View {
        let entry = store.files.contains("index.html") ? "index.html" : (store.files.first { $0.hasSuffix(".html") } ?? "index.html")
        return ZStack {
            Color(nsColor: .underPageBackgroundColor)
            WebPreview(source: .file(project.appendingPathComponent(entry), root: project, revision: store.revision), console: $store.console)
                .frame(maxWidth: store.device.width ?? .infinity)
                .overlay(store.device == .desktop ? nil : RoundedRectangle(cornerRadius: 4).strokeBorder(Palette.border))
                .padding(store.device == .desktop ? 0 : Spacing.m)
        }
    }
}

private struct NewWebProjectSheet: View {
    let store: WebPlaygroundStore
    @Environment(\.dismiss) private var dismiss
    @State private var template = WebPlaygroundStore.templates[0].id
    @State private var name = ""

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.l) {
            Text("New Web Project").font(.title2.weight(.semibold))
            TextField("Project name", text: $name).textFieldStyle(.roundedBorder)
            VStack(spacing: Spacing.xs) {
                ForEach(WebPlaygroundStore.templates) { t in
                    Button { template = t.id } label: {
                        HStack(alignment: .top) {
                            Image(systemName: template == t.id ? "largecircle.fill.circle" : "circle").foregroundStyle(template == t.id ? Color.accentColor : .secondary)
                            VStack(alignment: .leading, spacing: 2) {
                                HStack {
                                    Text(t.title).font(.callout.weight(.medium))
                                    if t.needsInternet { Badge(text: "Needs internet", color: Palette.warning, symbol: "wifi") }
                                }
                                Text(t.summary).font(.caption).foregroundStyle(.secondary)
                            }
                            Spacer()
                        }
                        .padding(Spacing.s)
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                }
            }
            Text("Angular, Astro and Next.js need their own build tooling (Node.js projects) and are not executable inside this preview yet.")
                .font(.caption).foregroundStyle(.secondary)
            HStack {
                Spacer()
                Button("Cancel") { dismiss() }.keyboardShortcut(.cancelAction)
                Button("Create") {
                    if let t = WebPlaygroundStore.templates.first(where: { $0.id == template }) { store.create(from: t, name: name) }
                    dismiss()
                }
                .keyboardShortcut(.defaultAction).buttonStyle(.borderedProminent)
            }
        }
        .padding(Spacing.xl)
        .frame(width: 520)
    }
}
