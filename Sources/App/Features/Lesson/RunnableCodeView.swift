import SwiftUI

/// A lesson code example: read-only until “Try it”, then editable and runnable in place.
struct RunnableCodeView: View {
    let sample: CodeSample
    let technologyID: String
    @Environment(AppModel.self) private var model
    @State private var editing = false
    @State private var code = ""
    @State private var runner = CodeRunner()
    @State private var editorID = UUID().uuidString
    @State private var webConsole: [WebConsoleMessage] = []

    private var runtimeID: String { RuntimeCatalog.runtimeID(for: sample) ?? "" }
    private var isWeb: Bool { runtimeID == "web" }

    var body: some View {
        if !editing {
            CodeBlockView(sample: sample, trailing: AnyView(
                Button {
                    code = sample.code
                    editing = true
                    if !isWeb { run() }
                } label: {
                    Label(isWeb ? "Preview" : "Try it", systemImage: "play.fill")
                }
                .buttonStyle(.borderless)
                .foregroundStyle(Color.accentColor)
                .help("Edit and run this example")
            ))
        } else {
            VStack(alignment: .leading, spacing: 0) {
                HStack(spacing: Spacing.s) {
                    Text(sample.language.uppercased()).font(.caption.weight(.semibold)).foregroundStyle(.secondary)
                    runtimeNote
                    Spacer()
                    Button("Reset") { code = sample.code; editorID = UUID().uuidString; runner.clear() }
                        .help("Restore the original example")
                    if runner.isRunning {
                        Button("Stop", systemImage: "stop.fill") { runner.stop() }
                    } else if !isWeb {
                        Button("Run", systemImage: "play.fill", action: run)
                            .keyboardShortcut(.return, modifiers: .command)
                            .buttonStyle(.borderedProminent)
                    }
                    Button { editing = false; runner.stop() } label: { Label("Close the editor", systemImage: "xmark").labelStyle(.iconOnly) }
                        .buttonStyle(.borderless)
                        .help("Close the editor")
                }
                .controlSize(.small)
                .padding(.horizontal, Spacing.m)
                .padding(.vertical, 6)
                Divider()
                CodeEditor(documentID: editorID, language: RuntimeCatalog.editorLanguage(forFile: "x." + ext), text: code,
                           diagnostics: runner.lastResult?.diagnostics ?? [],
                           onChange: { _, t in code = t }, onRun: run)
                    .frame(height: min(420, max(110, CGFloat(code.split(separator: "\n", omittingEmptySubsequences: false).count) * 20 + 30)))
                Divider()
                if isWeb {
                    WebPreview(source: .html(code), console: $webConsole)
                        .frame(height: 260)
                    if !webConsole.isEmpty { WebConsoleList(messages: webConsole).frame(maxHeight: 120) }
                } else {
                    ConsoleView(runner: runner, limits: model.settings.limits)
                        .frame(minHeight: 70, maxHeight: 220)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            .background(Palette.codeBackground)
            .clipShape(RoundedRectangle(cornerRadius: Radius.m, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: Radius.m, style: .continuous).strokeBorder(Color.accentColor.opacity(0.5), lineWidth: 1))
        }
    }

    @ViewBuilder
    private var runtimeNote: some View {
        if !isWeb, let status = model.status(ofRuntime: runtimeID), !status.isAvailable {
            Label("\(model.registry.runtime(runtimeID)?.displayName ?? runtimeID) not installed", systemImage: "exclamationmark.triangle")
                .font(.caption).foregroundStyle(Palette.warning)
                .help(model.registry.runtime(runtimeID)?.install.commands.joined(separator: "\n") ?? "")
        }
    }

    private var ext: String {
        (RuntimeCatalog.defaultEntry(forRuntime: runtimeID, language: sample.language) as NSString).pathExtension
    }

    private func run() {
        guard !isWeb else { return }
        let entry = RuntimeCatalog.defaultEntry(forRuntime: runtimeID, language: sample.language)
        var files = [SourceFile(name: entry, language: sample.language, contents: code)]
        if let dataset = sample.dataset, let sql = model.datasets.sql(named: dataset, runtime: runtimeID) {
            files.append(SourceFile(name: SQLiteRuntime.setupFile, language: "sql", contents: sql))
        }
        runner.run(runtimeID: runtimeID, files: files, entry: entry, model: model)
    }
}
