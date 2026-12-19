import SwiftUI

/// Renders inline Markdown (bold, italic, `code`, links) with code spans styled as code.
struct MarkdownText: View {
    let source: String
    var font: Font = .body

    init(_ source: String, font: Font = .body) {
        self.source = source
        self.font = font
    }

    var body: some View {
        Text(Self.attributed(source))
            .font(font)
            .lineSpacing(3)
            .fixedSize(horizontal: false, vertical: true)
            .textSelection(.enabled)
    }

    static func attributed(_ source: String) -> AttributedString {
        let options = AttributedString.MarkdownParsingOptions(interpretedSyntax: .inlineOnlyPreservingWhitespace)
        var result = (try? AttributedString(markdown: source, options: options)) ?? AttributedString(source)
        for run in result.runs where run.inlinePresentationIntent?.contains(.code) == true {
            result[run.range].font = .system(.body, design: .monospaced).weight(.medium)
            result[run.range].foregroundColor = Palette.inlineCode
        }
        return result
    }
}

/// Renders a Markdown document (exercise descriptions, notes) using the lesson block parser.
struct MarkdownDocument: View {
    let source: String

    var body: some View {
        var parser = MarkdownParser(fileName: "inline", lessonID: "inline") { _ in false }
        let blocks = (try? parser.parse(source)) ?? [.paragraph(source)]
        VStack(alignment: .leading, spacing: Spacing.m) {
            ForEach(Array(blocks.enumerated()), id: \.offset) { _, block in
                StaticBlockView(block: block)
            }
        }
    }
}

/// Non-interactive rendering of a lesson block (used in descriptions and callout bodies).
struct StaticBlockView: View {
    let block: LessonBlock

    var body: some View {
        switch block {
        case .heading(let level, let text):
            Text(MarkdownText.attributed(text))
                .font(level <= 1 ? .title2.weight(.semibold) : level == 2 ? .title3.weight(.semibold) : .headline)
                .padding(.top, level <= 2 ? Spacing.s : Spacing.xs)
        case .paragraph(let text):
            MarkdownText(text)
        case .list(let items, let ordered):
            VStack(alignment: .leading, spacing: Spacing.xs) {
                ForEach(Array(items.enumerated()), id: \.offset) { index, item in
                    HStack(alignment: .firstTextBaseline, spacing: Spacing.s) {
                        Text(ordered ? "\(index + 1)." : "•").foregroundStyle(.secondary).monospacedDigit()
                            .frame(minWidth: 14, alignment: .trailing)
                        MarkdownText(item)
                    }
                }
            }
        case .code(let sample):
            CodeBlockView(sample: sample)
        case .callout(let kind, let title, let body):
            CalloutView(kind: kind, title: title) {
                ForEach(Array(body.enumerated()), id: \.offset) { _, b in StaticBlockView(block: b) }
            }
        case .table(let header, let rows):
            MarkdownTable(header: header, rows: rows)
        case .divider:
            Divider()
        case .quiz, .exercise:
            EmptyView()
        }
    }
}

struct MarkdownTable: View {
    let header: [String]
    let rows: [[String]]

    var body: some View {
        Grid(alignment: .leading, horizontalSpacing: Spacing.l, verticalSpacing: Spacing.s) {
            GridRow {
                ForEach(Array(header.enumerated()), id: \.offset) { _, h in
                    Text(MarkdownText.attributed(h)).font(.callout.weight(.semibold))
                }
            }
            Divider()
            ForEach(Array(rows.enumerated()), id: \.offset) { _, row in
                GridRow {
                    ForEach(Array(row.enumerated()), id: \.offset) { _, cell in
                        Text(MarkdownText.attributed(cell)).font(.callout).textSelection(.enabled)
                    }
                }
            }
        }
        .padding(Spacing.m)
        .background(Palette.codeBackground, in: RoundedRectangle(cornerRadius: Radius.m))
    }
}

struct CalloutView<Content: View>: View {
    let kind: CalloutKind
    let title: String
    @ViewBuilder var content: Content
    @State private var expanded = false

    private var tint: Color {
        switch kind {
        case .tip: Palette.success
        case .warning: Palette.warning
        case .mistake: Palette.failure
        case .summary, .practice: Color.accentColor
        case .definition: Color(nsColor: .systemPurple)
        case .note, .details: Palette.info
        }
    }

    private var symbol: String {
        switch kind {
        case .tip: "lightbulb"
        case .warning: "exclamationmark.triangle"
        case .mistake: "xmark.octagon"
        case .summary: "list.bullet.rectangle"
        case .details: "text.magnifyingglass"
        case .definition: "character.book.closed"
        case .practice: "wrench.and.screwdriver"
        case .note: "info.circle"
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.s) {
            if kind == .details {
                Button {
                    expanded.toggle()
                } label: {
                    HStack {
                        Label(title, systemImage: symbol).font(.callout.weight(.semibold))
                        Spacer()
                        Image(systemName: "chevron.right").rotationEffect(.degrees(expanded ? 90 : 0))
                    }
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .foregroundStyle(tint)
                .accessibilityHint(expanded ? "Collapse" : "Expand")
                if expanded { content }
            } else {
                Label(title, systemImage: symbol).font(.callout.weight(.semibold)).foregroundStyle(tint)
                content
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(Spacing.m)
        .background(tint.opacity(0.07), in: RoundedRectangle(cornerRadius: Radius.m, style: .continuous))
        .overlay(alignment: .leading) {
            UnevenRoundedRectangle(topLeadingRadius: Radius.m, bottomLeadingRadius: Radius.m).fill(tint.opacity(0.8)).frame(width: 3)
        }
    }
}
