import SwiftUI

/// One knowledge check. Records every submission; wrong answers go to the review queue.
struct QuizView: View {
    let question: Question
    var context = "lesson"
    var onAnswer: (String) -> Void = { _ in }
    var onGraded: ((Bool) -> Void)? = nil
    @Environment(AppModel.self) private var model
    @State private var selected: Set<Int> = []
    @State private var text = ""
    @State private var result: Bool?

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.m) {
            HStack {
                Label(question.kind.title, systemImage: "checklist").font(.caption.weight(.semibold)).foregroundStyle(Color.accentColor)
                Spacer()
                if context == "lesson", result == nil, let previous = model.progress.latestAnswers[question.id] {
                    Text(previous ? "Answered correctly before" : "Answered incorrectly before")
                        .font(.caption).foregroundStyle(.secondary)
                }
            }
            MarkdownText(question.prompt, font: .body.weight(.medium))
            if let code = question.code {
                CodeBlockView(sample: CodeSample(language: question.codeLanguage ?? "plaintext", code: code, runnable: false))
            }

            switch question.kind {
            case .single, .multiple, .truefalse:
                VStack(alignment: .leading, spacing: Spacing.xs) {
                    ForEach(Array(question.options.enumerated()), id: \.offset) { index, option in
                        optionRow(index, option)
                    }
                }
            case .predict, .fill:
                TextField(question.kind == .predict ? "Type the exact output" : "Your answer", text: $text, axis: .vertical)
                    .font(.system(.body, design: .monospaced))
                    .textFieldStyle(.roundedBorder)
                    .lineLimit(1...6)
                    .disabled(result == true)
                    .onSubmit(check)
            }

            HStack(spacing: Spacing.m) {
                if result == nil {
                    Button("Check answer", action: check)
                        .buttonStyle(.borderedProminent)
                        .disabled(question.kind.isChoice ? selected.isEmpty : text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                } else {
                    Label(result == true ? "Correct" : "Not quite", systemImage: result == true ? "checkmark.circle.fill" : "xmark.circle.fill")
                        .foregroundStyle(result == true ? Palette.success : Palette.failure)
                        .font(.callout.weight(.semibold))
                    if result == false {
                        Button("Try again") { result = nil; selected = []; }
                        Button("Show answer") { reveal() }
                    }
                }
            }

            if let result, !question.explanation.isEmpty, result || revealed {
                MarkdownText(question.explanation, font: .callout)
                    .padding(Spacing.s)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(Palette.codeBackground, in: RoundedRectangle(cornerRadius: Radius.s))
            }
            if revealed, !question.kind.isChoice, let answer = question.acceptedAnswers.first {
                Text("Expected: ").font(.callout.weight(.semibold)) + Text(answer).font(.system(.callout, design: .monospaced))
            }
        }
        .padding(Spacing.l)
        .background(Palette.surface, in: RoundedRectangle(cornerRadius: Radius.l, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: Radius.l, style: .continuous).strokeBorder(borderColor, lineWidth: result == nil ? 0.5 : 1.2))
        .animation(model.animation(), value: result)
    }

    @State private var revealed = false

    private var borderColor: Color {
        switch result {
        case true?: Palette.success.opacity(0.7)
        case false?: Palette.failure.opacity(0.7)
        case nil: Palette.border.opacity(0.6)
        }
    }

    private func optionRow(_ index: Int, _ option: String) -> some View {
        let isSelected = selected.contains(index)
        let isCorrect = question.correctOptions.contains(index)
        let showTruth = revealed || result == true
        return Button {
            guard result == nil else { return }
            if question.kind == .multiple {
                if isSelected { selected.remove(index) } else { selected.insert(index) }
            } else {
                selected = [index]
            }
        } label: {
            HStack(alignment: .firstTextBaseline, spacing: Spacing.s) {
                Image(systemName: question.kind == .multiple ? (isSelected ? "checkmark.square.fill" : "square") : (isSelected ? "largecircle.fill.circle" : "circle"))
                    .foregroundStyle(isSelected ? Color.accentColor : .secondary)
                MarkdownText(option)
                Spacer()
                if showTruth && isCorrect { Image(systemName: "checkmark").foregroundStyle(Palette.success) }
                if result == false && isSelected && !isCorrect { Image(systemName: "xmark").foregroundStyle(Palette.failure) }
            }
            .padding(.horizontal, Spacing.m)
            .padding(.vertical, Spacing.s)
            .contentShape(Rectangle())
            .background(isSelected ? Color.accentColor.opacity(0.08) : Color.clear, in: RoundedRectangle(cornerRadius: Radius.s))
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }

    private func check() {
        guard result == nil else { return }
        let correct: Bool
        let answer: String
        if question.kind.isChoice {
            guard !selected.isEmpty else { return }
            correct = question.accepts(options: selected)
            answer = selected.sorted().map { question.options[$0] }.joined(separator: " | ")
        } else {
            guard !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return }
            correct = question.accepts(text: text)
            answer = text
        }
        result = correct
        model.recordAnswer(question, correct: correct, answer: answer, context: context)
        onAnswer(question.id)
        onGraded?(correct)
    }

    private func reveal() {
        revealed = true
        if question.kind.isChoice { selected = question.correctOptions }
    }
}

extension Question.Kind {
    var isChoice: Bool { self == .single || self == .multiple || self == .truefalse }
}
