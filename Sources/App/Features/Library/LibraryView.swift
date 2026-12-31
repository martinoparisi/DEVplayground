import SwiftUI

struct LibraryView: View {
    @Environment(AppModel.self) private var model
    @State private var selection: String?
    @State private var query = ""
    @State private var kind: Snippet.Kind?
    @State private var favoritesOnly = false
    @State private var confirmDelete: Snippet?

    var body: some View {
        HSplitView {
            VStack(spacing: 0) {
                VStack(spacing: Spacing.s) {
                    TextField("Search title, tags, code", text: $query).textFieldStyle(.roundedBorder)
                    HStack {
                        Picker("Kind", selection: $kind) {
                            Text("All").tag(Snippet.Kind?.none)
                            ForEach(Snippet.Kind.allCases) { Text($0.title).tag(Optional($0)) }
                        }
                        .labelsHidden()
                        Toggle(isOn: $favoritesOnly) { Label("Favorites only", systemImage: "star").labelStyle(.iconOnly) }.toggleStyle(.button).help("Favorites only")
                    }
                }
                .padding(Spacing.s)
                Divider()
                if filtered.isEmpty {
                    ContentUnavailableView {
                        Label(model.snippets.isEmpty ? "Your library is empty" : "No matches", systemImage: "tray")
                    } description: {
                        Text(model.snippets.isEmpty ? "Save snippets, notes and commands here — or use “Save to Code Library” on any lesson example." : "")
                    } actions: {
                        if model.snippets.isEmpty { Button("New snippet") { create() } }
                    }
                } else {
                    List(filtered, selection: $selection) { s in
                        VStack(alignment: .leading, spacing: 2) {
                            HStack {
                                Image(systemName: s.kind.symbol).foregroundStyle(.secondary)
                                Text(s.title.isEmpty ? "Untitled" : s.title).font(.callout.weight(.medium)).lineLimit(1)
                                Spacer()
                                if s.favorite { Image(systemName: "star.fill").font(.caption).foregroundStyle(.yellow) }
                            }
                            Text([model.technologyName(s.technologyID), s.tags.joined(separator: ", ")].filter { !$0.isEmpty }.joined(separator: " · "))
                                .font(.caption).foregroundStyle(.secondary).lineLimit(1)
                        }
                        .tag(s.id)
                        .contextMenu {
                            Button(s.favorite ? "Remove from Favorites" : "Add to Favorites") { var c = s; c.favorite.toggle(); save(c) }
                            Button("Delete…", role: .destructive) { confirmDelete = s }
                        }
                    }
                    .listStyle(.inset)
                }
            }
            .frame(minWidth: 240, idealWidth: 280, maxWidth: 380, maxHeight: .infinity, alignment: .top)

            Group {
                if let id = selection, let snippet = model.snippets.first(where: { $0.id == id }) {
                    SnippetEditor(snippet: snippet, onSave: save, onDelete: { confirmDelete = snippet })
                        .id(snippet.id)
                } else {
                    ContentUnavailableView("Select an item", systemImage: "curlybraces", description: Text("Or create a new snippet, note or command."))
                }
            }
            .frame(minWidth: 420, maxWidth: .infinity, maxHeight: .infinity)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .navigationTitle("Code Library")
        .toolbar {
            ToolbarItem {
                Button { create() } label: { Label("New snippet", systemImage: "plus") }
            }
        }
        .onAppear {
            if let focus = model.libraryFocus { selection = focus; model.libraryFocus = nil }
        }
        .confirmationDialog("Delete “\(confirmDelete?.title ?? "")”?", isPresented: Binding(get: { confirmDelete != nil }, set: { if !$0 { confirmDelete = nil } })) {
            Button("Delete", role: .destructive) {
                if let s = confirmDelete {
                    try? model.database.deleteSnippet(s.id)
                    if selection == s.id { selection = nil }
                    model.reloadSnippets()
                }
                confirmDelete = nil
            }
        }
    }

    private var filtered: [Snippet] {
        model.snippets.filter { s in
            (kind == nil || s.kind == kind) && (!favoritesOnly || s.favorite)
                && (query.isEmpty || [s.title, s.summary, s.code, s.tags.joined(separator: " ")].contains { $0.localizedCaseInsensitiveContains(query) })
        }
    }

    private func create() {
        var s = Snippet()
        s.title = "New snippet"
        s.technologyID = model.profile.technologies.first
        s.language = model.profile.technologies.first.flatMap { model.library.technology($0)?.runtimes.first }
            .flatMap { model.registry.runtime($0)?.editorLanguage } ?? "plaintext"
        save(s)
        selection = s.id
    }

    private func save(_ s: Snippet) {
        var s = s
        s.updatedAt = Date()
        do { try model.database.save(s); model.reloadSnippets() } catch { model.report(error) }
    }
}

private struct SnippetEditor: View {
    @State var snippet: Snippet
    let onSave: (Snippet) -> Void
    let onDelete: () -> Void
    @Environment(AppModel.self) private var model
    @State private var tagsText = ""

    private static let languages = ["plaintext", "python", "javascript", "typescript", "html", "css", "sql", "c", "cpp", "java", "swift", "kotlin", "go", "rust", "php", "shell", "json", "yaml", "markdown", "dockerfile"]

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.m) {
            HStack {
                TextField("Title", text: $snippet.title).font(.title3.weight(.semibold)).textFieldStyle(.plain)
                Button { snippet.favorite.toggle() } label: { Label(snippet.favorite ? "Remove from Favorites" : "Add to Favorites", systemImage: snippet.favorite ? "star.fill" : "star").labelStyle(.iconOnly).foregroundStyle(snippet.favorite ? .yellow : .secondary) }
                    .buttonStyle(.borderless).help("Favorite")
                Menu {
                    Button("Copy code") { NSPasteboard.general.clearContents(); NSPasteboard.general.setString(snippet.code, forType: .string) }
                    Button("Delete…", role: .destructive, action: onDelete)
                } label: { Label("More", systemImage: "ellipsis.circle").labelStyle(.iconOnly) }
                .menuStyle(.borderlessButton).fixedSize()
            }
            TextField("Description", text: $snippet.summary, axis: .vertical).lineLimit(1...4).textFieldStyle(.roundedBorder)
            HStack {
                Picker("Kind", selection: $snippet.kind) { ForEach(Snippet.Kind.allCases) { Text($0.title).tag($0) } }.fixedSize()
                Picker("Technology", selection: $snippet.technologyID) {
                    Text("None").tag(String?.none)
                    ForEach(model.library.technologies) { Text($0.name).tag(Optional($0.id)) }
                }
                .fixedSize()
                Picker("Language", selection: $snippet.language) { ForEach(Self.languages, id: \.self) { Text($0).tag($0) } }.fixedSize()
            }
            TextField("Tags, comma separated", text: $tagsText).textFieldStyle(.roundedBorder)
            CodeEditor(documentID: "snippet/" + snippet.id, language: snippet.language, text: snippet.code,
                       onChange: { _, t in snippet.code = t }, onSave: commit)
                .clipShape(RoundedRectangle(cornerRadius: Radius.s))
                .overlay(RoundedRectangle(cornerRadius: Radius.s).strokeBorder(Palette.border))
            HStack {
                Text("Created \(snippet.createdAt.formatted(date: .abbreviated, time: .shortened)) · edited \(snippet.updatedAt.formatted(.relative(presentation: .named)))")
                    .font(.caption).foregroundStyle(.secondary)
                Spacer()
                Text("Saved automatically").font(.caption).foregroundStyle(.tertiary)
            }
        }
        .padding(Spacing.l)
        .onAppear { tagsText = snippet.tags.joined(separator: ", ") }
        .onChange(of: snippet) { _, _ in commit() }
        .onChange(of: tagsText) { _, t in
            snippet.tags = t.split(separator: ",").map { $0.trimmingCharacters(in: .whitespaces) }.filter { !$0.isEmpty }
        }
    }

    private func commit() { onSave(snippet) }
}
