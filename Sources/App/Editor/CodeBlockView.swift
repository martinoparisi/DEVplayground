import AppKit
import SwiftUI

/// Read-only highlighted code with copy and save-to-library actions.
struct CodeBlockView: View {
    let sample: CodeSample
    var title: String? = nil
    var trailing: AnyView? = nil
    @Environment(AppModel.self) private var model
    @State private var copied = false

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(spacing: Spacing.s) {
                Text(title ?? sample.language.uppercased())
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.secondary)
                Spacer()
                if let trailing { trailing }
                Button {
                    NSPasteboard.general.clearContents()
                    NSPasteboard.general.setString(sample.code, forType: .string)
                    copied = true
                    Task { try? await Task.sleep(for: .seconds(1.5)); copied = false }
                } label: {
                    Label(copied ? "Copied" : "Copy", systemImage: copied ? "checkmark" : "doc.on.doc")
                }
                .buttonStyle(.borderless)
                .help("Copy code")
                Menu {
                    Button("Save to Code Library") { saveToLibrary() }
                } label: {
                    Label("More", systemImage: "ellipsis").labelStyle(.iconOnly)
                }
                .menuStyle(.borderlessButton)
                .menuIndicator(.hidden)
                .fixedSize()
            }
            .font(.caption)
            .padding(.horizontal, Spacing.m)
            .padding(.vertical, 6)
            Divider().opacity(0.5)
            ScrollView(.horizontal, showsIndicators: false) {
                Text(SyntaxHighlighter.highlight(sample.code, language: sample.language))
                    .font(.system(size: model.settings.editorFontSize, design: .monospaced))
                    .lineSpacing(2)
                    .textSelection(.enabled)
                    .padding(Spacing.m)
                    .fixedSize(horizontal: true, vertical: false)
            }
        }
        .background(Palette.codeBackground, in: RoundedRectangle(cornerRadius: Radius.m, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: Radius.m, style: .continuous).strokeBorder(Palette.border.opacity(0.6), lineWidth: 0.5))
        .contextMenu {
            Button("Copy") {
                NSPasteboard.general.clearContents()
                NSPasteboard.general.setString(sample.code, forType: .string)
            }
            Button("Save to Code Library") { saveToLibrary() }
        }
    }

    private func saveToLibrary() {
        var snippet = Snippet()
        snippet.kind = .example
        snippet.title = title ?? "\(sample.language.capitalized) example"
        snippet.language = RuntimeCatalog.editorLanguage(forFile: "x." + fileExtension)
        snippet.technologyID = RuntimeCatalog.runtimeID(forLanguage: sample.language).flatMap { rid in
            model.library.technologies.first { $0.runtimes.first == rid }?.id
        }
        snippet.code = sample.code
        do {
            try model.database.save(snippet)
            model.reloadSnippets()
        } catch { model.report(error) }
    }

    private var fileExtension: String {
        switch sample.language.lowercased() {
        case "python": "py"
        case "javascript": "js"
        case "typescript": "ts"
        case "bash", "shell": "sh"
        case "rust": "rs"
        case "kotlin": "kt"
        default: sample.language.lowercased()
        }
    }
}
