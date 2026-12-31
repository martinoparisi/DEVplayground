import SwiftUI

/// ⌘K: search technologies, courses, lessons, exercises, projects, documentation and the Code Library.
struct SearchPalette: View {
    @Environment(AppModel.self) private var model
    @Environment(\.dismiss) private var dismiss
    @State private var query = ""
    @State private var highlighted = 0
    @FocusState private var focused: Bool

    var body: some View {
        // Display order (grouped by kind), so ↑↓ moves through rows as they appear.
        let found = model.searchIndex.search(query)
        let results = SearchResult.Kind.allCases.flatMap { k in found.filter { $0.kind == k } }
        VStack(spacing: 0) {
            HStack(spacing: Spacing.s) {
                Image(systemName: "magnifyingglass").foregroundStyle(.secondary)
                TextField("Search lessons, exercises, technologies, snippets…", text: $query)
                    .textFieldStyle(.plain)
                    .font(.title3)
                    .focused($focused)
                    .onSubmit { open(results) }
                    .onKeyPress(.downArrow) { highlighted = min(highlighted + 1, max(0, results.count - 1)); return .handled }
                    .onKeyPress(.upArrow) { highlighted = max(highlighted - 1, 0); return .handled }
                    .onKeyPress(.escape) { dismiss(); return .handled }
            }
            .padding(Spacing.l)
            Divider()
            if query.isEmpty {
                Text("Type to search. ↑↓ to move, ↩ to open, esc to close.")
                    .font(.callout).foregroundStyle(.secondary).frame(maxWidth: .infinity, minHeight: 120)
            } else if results.isEmpty {
                Text("No results for “\(query)”").foregroundStyle(.secondary).frame(maxWidth: .infinity, minHeight: 120)
            } else {
                ScrollViewReader { proxy in
                    List {
                        ForEach(SearchResult.Kind.allCases, id: \.self) { kind in
                            let group = results.enumerated().filter { $0.element.kind == kind }
                            if !group.isEmpty {
                                Section(kind.title) {
                                    ForEach(group, id: \.element.id) { index, result in
                                        Button { model.open(result); dismiss() } label: {
                                            HStack {
                                                Image(systemName: symbol(kind)).foregroundStyle(.secondary).frame(width: 18)
                                                VStack(alignment: .leading, spacing: 1) {
                                                    Text(result.title).lineLimit(1)
                                                    if !result.subtitle.isEmpty { Text(result.subtitle).font(.caption).foregroundStyle(.secondary).lineLimit(1) }
                                                }
                                                Spacer()
                                            }
                                            .padding(.vertical, 2)
                                            .contentShape(Rectangle())
                                        }
                                        .buttonStyle(.plain)
                                        .listRowBackground(index == highlighted ? Color.accentColor.opacity(0.15) : Color.clear)
                                        .id(index)
                                    }
                                }
                            }
                        }
                    }
                    .listStyle(.inset)
                    .onChange(of: highlighted) { _, i in proxy.scrollTo(i) }
                }
            }
        }
        .frame(width: 640, height: 440, alignment: .top)
        .onAppear { focused = true }
        .onChange(of: query) { _, _ in highlighted = 0 }
    }

    /// Opens the highlighted result in display order (grouped by kind).
    private func open(_ results: [SearchResult]) {
        guard let match = results.indices.contains(highlighted) ? results[highlighted] : results.first else { return }
        model.open(match)
        dismiss()
    }

    private func symbol(_ kind: SearchResult.Kind) -> String {
        switch kind {
        case .technology: "square.grid.2x2"
        case .course: "books.vertical"
        case .lesson: "book"
        case .exercise: "pencil.and.outline"
        case .project: "hammer"
        case .snippet: "curlybraces"
        case .documentation: "arrow.up.right.square"
        }
    }
}
