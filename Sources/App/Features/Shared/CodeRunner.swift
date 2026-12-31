import AppKit
import SwiftUI

struct ConsoleLine: Identifiable, Hashable {
    enum Kind { case stdout, stderr, status, input }
    let id = UUID()
    let kind: Kind
    var text: String
}

/// Runs code for any view (lesson examples, playground, exercise "Run") and streams the output.
@MainActor
@Observable
final class CodeRunner {
    private(set) var lines: [ConsoleLine] = []
    private(set) var isRunning = false
    private(set) var lastResult: ExecutionResult?
    private(set) var runtimeID: String?
    @ObservationIgnored private var task: Task<Void, Never>?
    @ObservationIgnored private var input: InputChannel?

    var acceptsInput: Bool { isRunning && input != nil }

    func run(runtimeID: String, files: [SourceFile], entry: String, stdin: String = "", interactive: Bool = true, model: AppModel) {
        stop()
        lines = []
        lastResult = nil
        isRunning = true
        self.runtimeID = runtimeID
        let channel = interactive ? InputChannel() : nil
        input = channel
        let request = ExecutionRequest(files: files, entry: entry, stdin: stdin, limits: model.settings.limits,
                                       mode: model.executionMode, input: channel)
        let registry = model.registry
        task = Task { [weak self] in
            let result = await registry.execute(runtimeID: runtimeID, request: request) { event in
                Task { @MainActor in self?.append(event) }
            }
            // Let streamed chunks scheduled above land before the summary.
            await Task.yield()
            guard let self else { return }
            self.finish(result)
        }
    }

    func send(_ text: String) {
        input?.send(text + "\n")
        lines.append(ConsoleLine(kind: .input, text: text))
    }

    func stop() {
        task?.cancel()
        input?.close()
    }

    func clear() {
        lines = []
        lastResult = nil
    }

    private func append(_ event: OutputEvent) {
        switch event {
        case .stdout(let s): appendText(s, kind: .stdout)
        case .stderr(let s): appendText(s, kind: .stderr)
        case .status(let s): lines.append(ConsoleLine(kind: .status, text: s))
        }
    }

    private func appendText(_ s: String, kind: ConsoleLine.Kind) {
        guard !s.isEmpty else { return }
        if let last = lines.last, last.kind == kind, !last.text.hasSuffix("\n") {
            lines[lines.count - 1].text += s
        } else {
            lines.append(ConsoleLine(kind: kind, text: s))
        }
        // Keep the console bounded; the runner already caps total output.
        if lines.count > 2000 { lines.removeFirst(lines.count - 2000) }
    }

    private func finish(_ result: ExecutionResult) {
        // Compile output is not streamed; show it once.
        if !result.compileOutput.isEmpty && !lines.contains(where: { $0.text == result.compileOutput }) {
            lines.append(ConsoleLine(kind: result.outcome == .compileError ? .stderr : .status, text: result.compileOutput))
        }
        if case .unavailable(let message) = result.outcome { lines.append(ConsoleLine(kind: .stderr, text: message)) }
        if case .internalError(let message) = result.outcome { lines.append(ConsoleLine(kind: .stderr, text: message)) }
        lastResult = result
        isRunning = false
        input = nil
        task = nil
    }
}

/// Console output with a status footer and optional stdin field.
struct ConsoleView: View {
    let runner: CodeRunner
    var limits: ExecutionLimits = .default
    var emptyMessage = String(localized: "Run the code to see its output.")
    @State private var inputText = ""

    var body: some View {
        VStack(spacing: 0) {
            ScrollViewReader { proxy in
                ScrollView {
                    VStack(alignment: .leading, spacing: 0) {
                        if runner.lines.isEmpty && !runner.isRunning {
                            Text(emptyMessage).foregroundStyle(.tertiary).padding(.vertical, Spacing.xs)
                        }
                        ForEach(runner.lines.filter { $0.kind != .status || runner.isRunning }) { line in
                            Text(line.kind == .input ? "› " + line.text : line.text)
                                .foregroundStyle(color(line.kind))
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .textSelection(.enabled)
                                .id(line.id)
                        }
                        ForEach(Array((runner.lastResult?.images ?? []).enumerated()), id: \.offset) { _, data in
                            if let image = NSImage(data: data) {
                                Image(nsImage: image)
                                    .resizable().scaledToFit()
                                    .frame(maxWidth: min(image.size.width, 640), alignment: .leading)
                                    .clipShape(RoundedRectangle(cornerRadius: 6))
                                    .padding(.vertical, Spacing.xs)
                                    .accessibilityLabel("Image written by the program")
                            }
                        }
                    }
                    .font(.system(size: 12, design: .monospaced))
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(Spacing.s)
                }
                .onChange(of: runner.lines.last?.text) { _, _ in
                    if let id = runner.lines.last?.id { proxy.scrollTo(id, anchor: .bottom) }
                }
            }
            if runner.acceptsInput {
                HStack(spacing: Spacing.s) {
                    Image(systemName: "arrow.right.circle").foregroundStyle(.secondary)
                    TextField("Type input for the program and press Return", text: $inputText)
                        .textFieldStyle(.plain)
                        .font(.system(size: 12, design: .monospaced))
                        .onSubmit { runner.send(inputText); inputText = "" }
                }
                .padding(.horizontal, Spacing.s).padding(.vertical, 6)
                .background(Palette.surface)
            }
            if runner.isRunning || runner.lastResult != nil {
                Divider()
                ResultFooter(result: runner.lastResult, isRunning: runner.isRunning, limits: limits)
            }
        }
        .background(Palette.codeBackground)
    }

    private func color(_ kind: ConsoleLine.Kind) -> Color {
        switch kind {
        case .stdout: .primary
        case .stderr: Palette.failure
        case .status: .secondary
        case .input: .accentColor
        }
    }
}

struct ResultFooter: View {
    let result: ExecutionResult?
    let isRunning: Bool
    let limits: ExecutionLimits

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack(spacing: Spacing.m) {
                if isRunning {
                    ProgressView().controlSize(.small)
                    Text("Running…").foregroundStyle(.secondary)
                } else if let result {
                    Label(result.outcome.title, systemImage: result.succeeded ? "checkmark.circle.fill" : "xmark.octagon.fill")
                        .foregroundStyle(result.succeeded ? Palette.success : Palette.failure)
                    if let code = result.exitCode { Text("exit \(code)").foregroundStyle(.secondary) }
                    if result.compileDuration > 0 { Text("compile \(result.compileDuration.durationString)").foregroundStyle(.secondary) }
                    if result.runDuration > 0 { Text("run \(result.runDuration.durationString)").foregroundStyle(.secondary) }
                    if result.peakMemoryBytes > 0 {
                        Text(ByteCountFormatter.string(fromByteCount: Int64(result.peakMemoryBytes), countStyle: .memory)).foregroundStyle(.secondary)
                    }
                    Spacer()
                    Label(result.mode == .sandboxed ? "Sandboxed" : "Host", systemImage: result.mode == .sandboxed ? "lock.shield" : "exclamationmark.shield")
                        .foregroundStyle(result.mode == .sandboxed ? Color.secondary : Palette.warning)
                        .help(result.mode == .sandboxed ? "No network, no access to your files, limited time and memory." : "Ran with your user permissions.")
                }
            }
            if let result, !result.succeeded,
               let explanation = ErrorExplainer.explain(result.outcome, limits: limits) ?? ErrorExplainer.explain(result.stderr + result.compileOutput) {
                Label(explanation, systemImage: "lightbulb").font(.callout).foregroundStyle(.primary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .font(.caption)
        .padding(.horizontal, Spacing.s)
        .padding(.vertical, 6)
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}
