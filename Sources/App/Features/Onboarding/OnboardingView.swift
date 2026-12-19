import SwiftUI

struct OnboardingView: View {
    @Environment(AppModel.self) private var model
    @State private var step = 0
    @State private var draft = LearnerProfile()

    private let steps = ["Welcome", "Experience", "Goals", "Style", "Technologies", "Background", "Ready"]

    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: Spacing.xs) {
                ForEach(steps.indices, id: \.self) { i in
                    Capsule()
                        .fill(i <= step ? Color.accentColor : Color.secondary.opacity(0.2))
                        .frame(height: 3)
                }
            }
            .padding(.horizontal, Spacing.xxl)
            .padding(.top, Spacing.xl)
            .accessibilityElement()
            .accessibilityLabel("Step \(step + 1) of \(steps.count): \(steps[step])")

            ScrollView {
                Group {
                    switch step {
                    case 0: welcome
                    case 1: experience
                    case 2: goals
                    case 3: style
                    case 4: technologies
                    case 5: background
                    default: summary
                    }
                }
                .frame(maxWidth: 720, alignment: .leading)
                .frame(maxWidth: .infinity)
                .padding(.horizontal, Spacing.xxl)
                .padding(.vertical, Spacing.xl)
            }

            Divider()
            HStack {
                if step > 0 {
                    Button("Back") { withAnimation(model.animation()) { step -= 1 } }
                        .keyboardShortcut(.cancelAction)
                }
                Spacer()
                if step == 4 && draft.technologies.isEmpty {
                    Text("Pick at least one technology").font(.callout).foregroundStyle(.secondary)
                }
                Button(step == steps.count - 1 ? "Start learning" : "Continue") {
                    if step == steps.count - 1 { finish() } else { withAnimation(model.animation()) { step += 1 } }
                }
                .keyboardShortcut(.defaultAction)
                .buttonStyle(.borderedProminent)
                .disabled(step == 4 && draft.technologies.isEmpty)
                .accessibilityIdentifier("onboarding.primary")
            }
            .padding(Spacing.l)
        }
        .background(Palette.canvas)
        .onAppear { draft = model.profile }
    }

    private func finish() {
        draft.onboardedAt = Date()
        model.profile = draft
        model.selection = .home
    }

    // MARK: Steps

    private var welcome: some View {
        VStack(alignment: .leading, spacing: Spacing.l) {
            AppMark(size: 64)
            Text("Welcome to \(Brand.name)").font(.largeTitle.weight(.semibold))
            Text("A personal environment for learning programming: structured courses, real code execution, automatically checked exercises and progress that reflects what you have actually done.")
                .font(.title3).foregroundStyle(.secondary)
            VStack(alignment: .leading, spacing: Spacing.m) {
                feature("books.vertical", String(localized: "Curated courses"), String(localized: "Explanations, examples and knowledge checks, stored locally on this Mac."))
                feature("terminal", String(localized: "Real execution"), String(localized: "Your code runs with the toolchains installed on this Mac, inside a sandbox."))
                feature("checkmark.seal", String(localized: "Honest progress"), String(localized: "Skill scores are computed only from lessons, answers and exercises you complete."))
            }
            .padding(.top, Spacing.s)
            Text("The next steps take about a minute. You can change every answer later in Settings.")
                .font(.callout).foregroundStyle(.secondary)
        }
    }

    private func feature(_ symbol: String, _ title: String, _ text: String) -> some View {
        HStack(alignment: .top, spacing: Spacing.m) {
            Image(systemName: symbol).font(.title3).foregroundStyle(Color.accentColor).frame(width: 28)
            VStack(alignment: .leading, spacing: 2) {
                Text(title).font(.headline)
                Text(text).foregroundStyle(.secondary)
            }
        }
    }

    private var experience: some View {
        VStack(alignment: .leading, spacing: Spacing.l) {
            stepTitle(String(localized: "How much programming have you done?"), String(localized: "This sets where recommendations start."))
            VStack(spacing: Spacing.s) {
                ForEach(LearnerProfile.Experience.allCases) { option in
                    choiceRow(option.title, selected: draft.experience == option) { draft.experience = option }
                }
            }
            Text("Current skill level").font(.headline).padding(.top, Spacing.s)
            Picker("Current skill level", selection: $draft.level) {
                ForEach(Difficulty.allCases) { Text($0.title).tag($0) }
            }
            .pickerStyle(.segmented)
            .labelsHidden()
        }
    }

    private var goals: some View {
        VStack(alignment: .leading, spacing: Spacing.l) {
            stepTitle(String(localized: "Why are you learning?"), String(localized: "Select all that apply."))
            FlowLayout(spacing: Spacing.s) {
                ForEach(LearnerProfile.Reason.allCases) { reason in
                    SelectableChip(title: reason.title, symbol: reason.symbol, isOn: draft.reasons.contains(reason)) {
                        if draft.reasons.contains(reason) { draft.reasons.remove(reason) } else { draft.reasons.insert(reason) }
                    }
                }
            }
            Text("Your goals").font(.headline).padding(.top, Spacing.s)
            TextField("e.g. Build my own web apps, pass my databases exam, automate my file chores…", text: $draft.goals, axis: .vertical)
                .lineLimit(3...6)
                .textFieldStyle(.roundedBorder)
        }
    }

    private var style: some View {
        VStack(alignment: .leading, spacing: Spacing.l) {
            stepTitle(String(localized: "How do you like to learn?"), String(localized: "Lessons always mix explanation and practice; this changes what is suggested first."))
            VStack(spacing: Spacing.s) {
                ForEach(LearnerProfile.LearningStyle.allCases) { option in
                    choiceRow(option.title, selected: draft.style == option) { draft.style = option }
                }
            }
            Text("Daily goal").font(.headline).padding(.top, Spacing.s)
            Picker("Daily goal", selection: $draft.dailyMinutes) {
                ForEach([10, 15, 20, 30, 45, 60, 90], id: \.self) { Text("\($0) min").tag($0) }
            }
            .pickerStyle(.segmented)
            .labelsHidden()
        }
    }

    private var technologies: some View {
        VStack(alignment: .leading, spacing: Spacing.l) {
            stepTitle(String(localized: "What do you want to learn?"), String(localized: "These appear in your sidebar. Courses marked “Outline only” have a planned curriculum but no lessons yet."))
            TechnologyPicker(selection: $draft.technologies)
        }
    }

    private var background: some View {
        VStack(alignment: .leading, spacing: Spacing.l) {
            stepTitle(String(localized: "Anything you already know?"), String(localized: "Used to mark prerequisites you can skip. Optional."))
            TechnologyPicker(selection: $draft.knownTechnologies)
        }
    }

    private var summary: some View {
        VStack(alignment: .leading, spacing: Spacing.l) {
            stepTitle(String(localized: "You're set"), String(localized: "Here is your starting point."))
            VStack(alignment: .leading, spacing: Spacing.s) {
                InfoRow(label: "Experience", value: draft.experience.title)
                InfoRow(label: "Level", value: draft.level.title)
                InfoRow(label: "Daily goal", value: String(localized: "\(draft.dailyMinutes) minutes"))
                InfoRow(label: "Learning style", value: draft.style.title)
                if !draft.reasons.isEmpty {
                    InfoRow(label: "Reasons", value: draft.reasons.map(\.title).sorted().joined(separator: ", "))
                }
            }
            .surface()
            Text("Technologies").font(.headline)
            FlowLayout(spacing: Spacing.s) {
                ForEach(draft.technologies, id: \.self) { id in
                    if let tech = model.library.technology(id) {
                        HStack(spacing: 6) {
                            TechIcon(technology: tech, size: 18)
                            Text(tech.name)
                            StatusBadge(status: model.library.status(of: tech))
                        }
                        .padding(6)
                        .background(Palette.surface, in: RoundedRectangle(cornerRadius: Radius.s))
                    }
                }
            }
        }
    }

    private func stepTitle(_ title: String, _ subtitle: String) -> some View {
        VStack(alignment: .leading, spacing: Spacing.xs) {
            Text(title).font(.title.weight(.semibold))
            Text(subtitle).foregroundStyle(.secondary)
        }
    }

    private func choiceRow(_ title: String, selected: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack {
                Text(title)
                Spacer()
                Image(systemName: selected ? "checkmark.circle.fill" : "circle")
                    .foregroundStyle(selected ? Color.accentColor : .secondary)
            }
            .padding(Spacing.m)
            .contentShape(Rectangle())
            .background(selected ? Color.accentColor.opacity(0.08) : Palette.surface, in: RoundedRectangle(cornerRadius: Radius.m))
            .overlay(RoundedRectangle(cornerRadius: Radius.m).strokeBorder(selected ? Color.accentColor.opacity(0.5) : Palette.border.opacity(0.6), lineWidth: 0.5))
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(selected ? .isSelected : [])
    }
}

/// Category-grouped technology chips with search.
struct TechnologyPicker: View {
    @Environment(AppModel.self) private var model
    @Binding var selection: [String]
    @State private var query = ""

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.l) {
            TextField("Filter technologies", text: $query)
                .textFieldStyle(.roundedBorder)
                .frame(maxWidth: 320)
            ForEach(TechnologyCategory.allCases) { category in
                let techs = model.library.technologies.filter {
                    $0.category == category && (query.isEmpty || $0.name.localizedCaseInsensitiveContains(query))
                }
                if !techs.isEmpty {
                    VStack(alignment: .leading, spacing: Spacing.s) {
                        Label(category.title, systemImage: category.symbol).font(.headline)
                        FlowLayout(spacing: Spacing.s) {
                            ForEach(techs) { tech in
                                SelectableChip(title: tech.name, isOn: selection.contains(tech.id)) {
                                    if let i = selection.firstIndex(of: tech.id) { selection.remove(at: i) } else { selection.append(tech.id) }
                                }
                                .help(tech.summary)
                                .accessibilityIdentifier("tech.\(tech.id)")
                            }
                        }
                    }
                }
            }
            if model.library.technologies.isEmpty {
                ProgressView()
            }
        }
    }
}

/// The app mark drawn in SwiftUI (matches the app icon).
struct AppMark: View {
    var size: CGFloat = 48

    var body: some View {
        RoundedRectangle(cornerRadius: size * 0.23, style: .continuous)
            .fill(LinearGradient(colors: [Color(red: 0.16, green: 0.18, blue: 0.21), Color(red: 0.09, green: 0.10, blue: 0.12)], startPoint: .top, endPoint: .bottom))
            .overlay(
                HStack(spacing: size * 0.04) {
                    Image(systemName: "chevron.right").font(.system(size: size * 0.36, weight: .bold))
                    RoundedRectangle(cornerRadius: size * 0.02).frame(width: size * 0.26, height: size * 0.07).offset(y: size * 0.13)
                }
                .foregroundStyle(Color(red: 0.24, green: 0.81, blue: 0.71))
            )
            .frame(width: size, height: size)
            .shadow(color: .black.opacity(0.18), radius: size * 0.06, y: size * 0.03)
            .accessibilityHidden(true)
    }
}
