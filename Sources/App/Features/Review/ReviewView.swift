import SwiftUI

struct ReviewView: View {
    @Environment(AppModel.self) private var model
    @State private var session: [ReviewItem] = []
    @State private var position = 0
    @State private var revealed = false
    @State private var answeredCorrectly: Bool?
    @State private var tab = Tab.queue

    enum Tab: String, CaseIterable { case queue = "Due now", mistakes = "Incorrect answers", upcoming = "Schedule" }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            VStack(alignment: .leading, spacing: Spacing.m) {
                PageHeader(title: "Review", subtitle: "Spaced repetition: items come back just before you would forget them.")
                Picker("View", selection: $tab) { ForEach(Tab.allCases, id: \.self) { Text(L($0.rawValue)) } }
                    .pickerStyle(.segmented).fixedSize()
            }
            .padding(Spacing.xl)
            Group {
                switch tab {
                case .queue: queue
                case .mistakes: mistakes
                case .upcoming: upcoming
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .navigationTitle("Review")
        .studySession("review", technologyID: nil)
        .onAppear(perform: startSession)
    }

    private func startSession() {
        session = ((try? model.database.reviewItems(dueBefore: Date())) ?? []).filter(model.reviewItemExists)
        position = 0
        revealed = false
        answeredCorrectly = nil
    }

    // MARK: Queue

    @ViewBuilder
    private var queue: some View {
        if session.isEmpty || position >= session.count {
            ContentUnavailableView {
                Label(session.isEmpty ? "Nothing due" : "Session complete", systemImage: "checkmark.circle")
            } description: {
                Text(session.isEmpty ? "Reviews are scheduled from wrong answers, completed lessons' flashcards, and exercises solved with help." : "You reviewed \(session.count) items. The next ones are scheduled automatically.")
            } actions: {
                if !session.isEmpty { Button("Check for more") { startSession() } }
            }
        } else {
            let item = session[position]
            ScrollView {
                VStack(alignment: .leading, spacing: Spacing.l) {
                    HStack {
                        Text("Item \(position + 1) of \(session.count)").font(.callout).foregroundStyle(.secondary)
                        Spacer()
                        Badge(text: item.kind.rawValue.capitalized, color: .accentColor)
                    }
                    ProgressBar(value: Double(position) / Double(session.count), height: 4)
                    card(for: item)
                }
                .padding(.horizontal, Spacing.xl)
                .padding(.bottom, Spacing.xl)
                .readableWidth(760)
            }
            .id(item.id)
        }
    }

    @ViewBuilder
    private func card(for item: ReviewItem) -> some View {
        switch item.kind {
        case .question:
            if let q = model.library.question(item.refID) {
                QuizView(question: q, context: "review", onGraded: { answeredCorrectly = $0 })
                if let correct = answeredCorrectly {
                    gradeButtons(item, suggested: correct ? .good : .again)
                }
            }
        case .flashcard:
            if let card = model.library.flashcard(item.refID) {
                VStack(alignment: .leading, spacing: Spacing.l) {
                    MarkdownText(card.front, font: .title3.weight(.medium))
                    if revealed {
                        Divider()
                        MarkdownDocument(source: card.back)
                    }
                }
                .frame(maxWidth: .infinity, minHeight: 160, alignment: .topLeading)
                .surface(padding: Spacing.xl)
                if revealed {
                    gradeButtons(item, suggested: nil)
                } else {
                    Button("Show answer") { revealed = true }.keyboardShortcut(.space, modifiers: []).buttonStyle(.borderedProminent)
                }
            }
        case .exercise:
            if let e = model.library.exercise(item.refID) {
                VStack(alignment: .leading, spacing: Spacing.m) {
                    Text("Solve again without hints").font(.headline)
                    Text("You completed “\(e.title)” with help. Solving it again from memory consolidates the skill.").foregroundStyle(.secondary)
                    Button("Open exercise") { model.open(.exercise(e.id)) }.buttonStyle(.borderedProminent)
                }
                .surface()
                gradeButtons(item, suggested: model.progress.passedExercises.contains(e.id) ? nil : .again)
            }
        }
    }

    private func gradeButtons(_ item: ReviewItem, suggested: ReviewGrade?) -> some View {
        VStack(alignment: .leading, spacing: Spacing.s) {
            Text("How well did you remember?").font(.callout).foregroundStyle(.secondary)
            HStack {
                ForEach(ReviewGrade.allCases) { grade in
                    let next = SpacedRepetition.next(item.state, grade: grade)
                    Button {
                        model.grade(item, grade)
                        revealed = false
                        answeredCorrectly = nil
                        position += 1
                    } label: {
                        VStack(spacing: 2) {
                            Text(grade.title)
                            Text(next.due.formatted(.relative(presentation: .numeric))).font(.caption2).foregroundStyle(.secondary)
                        }
                        .frame(minWidth: 80)
                    }
                    .buttonStyle(.bordered)
                    .tint(grade == suggested ? .accentColor : nil)
                    .keyboardShortcut(KeyEquivalent(Character("\(ReviewGrade.allCases.firstIndex(of: grade)! + 1)")), modifiers: [])
                }
            }
            Text("Shortcut: 1–4").font(.caption).foregroundStyle(.tertiary)
        }
    }

    // MARK: Mistakes

    @ViewBuilder
    private var mistakes: some View {
        let ids = (try? model.database.incorrectQuestionIDs()) ?? []
        let questions = ids.compactMap(model.library.question)
        if questions.isEmpty {
            ContentUnavailableView("No incorrect answers", systemImage: "hand.thumbsup", description: Text("Questions whose latest answer was wrong are listed here."))
        } else {
            ScrollView {
                VStack(alignment: .leading, spacing: Spacing.l) {
                    ForEach(questions) { q in
                        VStack(alignment: .leading, spacing: Spacing.xs) {
                            Button(model.library.lesson(q.lessonID)?.title ?? "") { model.open(.lesson(q.lessonID)) }
                                .buttonStyle(.link).font(.caption)
                            QuizView(question: q, context: "practice")
                        }
                    }
                }
                .padding(.horizontal, Spacing.xl)
                .padding(.bottom, Spacing.xl)
                .readableWidth(760)
            }
        }
    }

    // MARK: Schedule

    @ViewBuilder
    private var upcoming: some View {
        let items = ((try? model.database.reviewItems()) ?? []).filter(model.reviewItemExists)
        if items.isEmpty {
            ContentUnavailableView("Nothing scheduled", systemImage: "calendar")
        } else {
            List(items) { item in
                HStack {
                    Image(systemName: item.kind == .question ? "questionmark.circle" : item.kind == .flashcard ? "rectangle.on.rectangle" : "pencil.and.outline")
                        .foregroundStyle(.secondary)
                    Text(title(item)).lineLimit(1)
                    Spacer()
                    Text("ease \(String(format: "%.2f", item.state.ease)) · \(item.state.repetitions) reps").font(.caption).foregroundStyle(.secondary)
                    Text(item.state.due <= Date() ? "due" : item.state.due.formatted(.relative(presentation: .named)))
                        .font(.callout).foregroundStyle(item.state.due <= Date() ? Palette.warning : .secondary)
                        .frame(width: 110, alignment: .trailing)
                }
                .contextMenu {
                    Button("Remove from review", role: .destructive) {
                        try? model.database.deleteReviewItem(item.id)
                        model.refreshProgress()
                    }
                }
            }
            .listStyle(.inset)
        }
    }

    private func title(_ item: ReviewItem) -> String {
        switch item.kind {
        case .question: model.library.question(item.refID)?.prompt ?? item.refID
        case .flashcard: model.library.flashcard(item.refID)?.front ?? item.refID
        case .exercise: model.library.exercise(item.refID)?.title ?? item.refID
        }
    }
}
