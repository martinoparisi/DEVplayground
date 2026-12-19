import SwiftUI

@MainActor
@Observable
final class GitLabStore {
    private(set) var simulator = GitSimulator()
    private(set) var transcript: [Entry] = []
    var command = ""
    private var history: [String] = []
    private var historyIndex: Int?

    struct Entry: Identifiable {
        let id = UUID()
        let command: String
        let output: String
        let isError: Bool
    }

    init() {
        transcript = [Entry(command: "", output: String(localized: "Git Lab — a simulated repository. Nothing here touches a real Git repository or your files.\nType `help`, or follow a mission on the right."), isError: false)]
    }

    func submit() {
        let line = command.trimmingCharacters(in: .whitespaces)
        command = ""
        historyIndex = nil
        guard !line.isEmpty else { return }
        history.append(line)
        if line == "clear" { transcript = []; return }
        do {
            let output = try simulator.execute(line)
            transcript.append(Entry(command: line, output: output, isError: false))
        } catch let failure as GitSimulator.Failure {
            transcript.append(Entry(command: line, output: failure.message, isError: true))
        } catch {
            transcript.append(Entry(command: line, output: "\(error)", isError: true))
        }
    }

    func recall(up: Bool) {
        guard !history.isEmpty else { return }
        let i = historyIndex.map { up ? max(0, $0 - 1) : min(history.count - 1, $0 + 1) } ?? history.count - 1
        historyIndex = i
        command = history[i]
    }

    func resetRepository() {
        simulator = GitSimulator()
        transcript = [Entry(command: "", output: String(localized: "Repository reset. Start with `git init`."), isError: false)]
    }
}

struct GitLabView: View {
    @Bindable var store: GitLabStore
    @FocusState private var inputFocused: Bool

    var body: some View {
        HSplitView {
            VStack(spacing: 0) {
                terminal
                Divider()
                areas.frame(height: 190)
            }
            .frame(minWidth: 440)
            VStack(spacing: 0) {
                graph.frame(minHeight: 220)
                Divider()
                missions
            }
            .frame(minWidth: 300, idealWidth: 360)
        }
        .toolbar {
            ToolbarItem {
                Button { store.resetRepository() } label: { Label("Reset repository", systemImage: "arrow.counterclockwise") }
            }
        }
        .onAppear { inputFocused = true }
    }

    private var terminal: some View {
        VStack(spacing: 0) {
            ScrollViewReader { proxy in
                ScrollView {
                    VStack(alignment: .leading, spacing: Spacing.xs) {
                        ForEach(store.transcript) { entry in
                            VStack(alignment: .leading, spacing: 2) {
                                if !entry.command.isEmpty {
                                    Text("$ " + entry.command).foregroundStyle(Color.accentColor)
                                }
                                if !entry.output.isEmpty {
                                    Text(entry.output).foregroundStyle(entry.isError ? Palette.failure : .primary)
                                }
                            }
                            .id(entry.id)
                        }
                    }
                    .font(.system(size: 12, design: .monospaced))
                    .textSelection(.enabled)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(Spacing.m)
                }
                .onChange(of: store.transcript.count) { _, _ in
                    if let id = store.transcript.last?.id { proxy.scrollTo(id, anchor: .bottom) }
                }
            }
            HStack(spacing: Spacing.s) {
                Text(store.simulator.currentBranch.map { "(\($0)) $" } ?? "$").font(.system(size: 12, design: .monospaced)).foregroundStyle(.secondary)
                TextField("git status", text: $store.command)
                    .textFieldStyle(.plain)
                    .font(.system(size: 12, design: .monospaced))
                    .focused($inputFocused)
                    .onSubmit { store.submit(); inputFocused = true }
                    .onKeyPress(.upArrow) { store.recall(up: true); return .handled }
                    .onKeyPress(.downArrow) { store.recall(up: false); return .handled }
            }
            .padding(Spacing.s)
            .background(Palette.surface)
        }
        .background(Palette.codeBackground)
    }

    private var areas: some View {
        let sim = store.simulator
        return HStack(alignment: .top, spacing: 0) {
            area(String(localized: "Working directory"), files: sim.working.keys.sorted()) { f in
                switch sim.state(of: f) {
                case .untracked: ("untracked", Palette.failure)
                case .modified, .stagedModified: ("modified", Palette.warning)
                case .conflicted: ("conflict", Palette.failure)
                default: ("", .secondary)
                }
            }
            Divider()
            area(String(localized: "Staging area"), files: sim.index.keys.sorted()) { f in
                sim.index[f] != sim.headTree[f] ? (sim.headTree[f] == nil ? "new" : "staged", Palette.success) : ("", .secondary)
            }
            Divider()
            area(String(localized: "Repository (HEAD)"), files: sim.headTree.keys.sorted()) { _ in ("", .secondary) }
        }
    }

    private func area(_ title: String, files: [String], status: @escaping (String) -> (String, Color)) -> some View {
        VStack(alignment: .leading, spacing: Spacing.xs) {
            Text(title).font(.caption.weight(.semibold)).foregroundStyle(.secondary)
            if files.isEmpty {
                Text("empty").font(.caption).foregroundStyle(.tertiary)
            }
            ScrollView {
                VStack(alignment: .leading, spacing: 3) {
                    ForEach(files, id: \.self) { f in
                        let (label, color) = status(f)
                        HStack {
                            Image(systemName: "doc").foregroundStyle(.secondary)
                            Text(f).font(.system(size: 12, design: .monospaced))
                            Spacer()
                            if !label.isEmpty { Text(label).font(.caption2.weight(.semibold)).foregroundStyle(color) }
                        }
                    }
                }
            }
        }
        .padding(Spacing.m)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
    }

    // MARK: Commit graph

    private var graph: some View {
        let sim = store.simulator
        let commits = sim.orderedCommits
        let lanes = laneMap(commits)
        let rowHeight: CGFloat = 34, laneWidth: CGFloat = 18
        return VStack(alignment: .leading, spacing: 0) {
            Text("Commit graph").font(.headline).padding(Spacing.m)
            if commits.isEmpty {
                Text(sim.initialized ? "No commits yet." : "Run `git init` to create a repository.")
                    .foregroundStyle(.secondary).padding(.horizontal, Spacing.m)
                Spacer()
            } else {
                ScrollView {
                    ZStack(alignment: .topLeading) {
                        Canvas { context, _ in
                            let rows = Dictionary(uniqueKeysWithValues: commits.enumerated().map { ($1.id, $0) })
                            for (row, c) in commits.enumerated() {
                                let from = CGPoint(x: CGFloat(lanes[c.branch] ?? 0) * laneWidth + 14, y: CGFloat(row) * rowHeight + rowHeight / 2)
                                for p in c.parents {
                                    guard let pr = rows[p], let parent = sim.commits[p] else { continue }
                                    let to = CGPoint(x: CGFloat(lanes[parent.branch] ?? 0) * laneWidth + 14, y: CGFloat(pr) * rowHeight + rowHeight / 2)
                                    var path = Path()
                                    path.move(to: from)
                                    path.addCurve(to: to, control1: CGPoint(x: from.x, y: (from.y + to.y) / 2), control2: CGPoint(x: to.x, y: (from.y + to.y) / 2))
                                    context.stroke(path, with: .color(laneColor(lanes[c.branch] ?? 0).opacity(0.7)), lineWidth: 2)
                                }
                            }
                            for (row, c) in commits.enumerated() {
                                let center = CGPoint(x: CGFloat(lanes[c.branch] ?? 0) * laneWidth + 14, y: CGFloat(row) * rowHeight + rowHeight / 2)
                                let rect = CGRect(x: center.x - 5, y: center.y - 5, width: 10, height: 10)
                                context.fill(Path(ellipseIn: rect), with: .color(laneColor(lanes[c.branch] ?? 0)))
                                if c.parents.count > 1 { context.stroke(Path(ellipseIn: rect.insetBy(dx: -2, dy: -2)), with: .color(.primary), lineWidth: 1) }
                            }
                        }
                        .frame(width: CGFloat(max(1, lanes.count)) * laneWidth + 20, height: CGFloat(commits.count) * rowHeight)
                        VStack(alignment: .leading, spacing: 0) {
                            ForEach(commits) { c in
                                HStack(spacing: 6) {
                                    Text(c.id.prefix(7)).font(.system(size: 11, design: .monospaced)).foregroundStyle(.secondary)
                                    ForEach(sim.branches.filter { $0.value == c.id }.keys.sorted(), id: \.self) { b in
                                        Text(sim.currentBranch == b ? "HEAD → \(b)" : b)
                                            .font(.caption2.weight(.semibold))
                                            .padding(.horizontal, 5).padding(.vertical, 1)
                                            .background(laneColor(lanes[b] ?? 0).opacity(0.18), in: Capsule())
                                    }
                                    if case .detached(let d) = sim.head, d == c.id { Text("HEAD").font(.caption2.weight(.bold)) }
                                    Text(c.message).font(.callout).lineLimit(1)
                                }
                                .frame(height: rowHeight)
                            }
                        }
                        .padding(.leading, CGFloat(max(1, lanes.count)) * laneWidth + 20)
                    }
                    .padding(.horizontal, Spacing.s)
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func laneMap(_ commits: [GitSimulator.Commit]) -> [String: Int] {
        var lanes: [String: Int] = ["main": 0]
        for c in commits.reversed() where lanes[c.branch] == nil { lanes[c.branch] = lanes.count }
        for b in store.simulator.branches.keys where lanes[b] == nil { lanes[b] = lanes.count }
        return lanes
    }

    private func laneColor(_ lane: Int) -> Color {
        [Color.accentColor, Color(nsColor: .systemPurple), Color(nsColor: .systemOrange), Color(nsColor: .systemBlue), Color(nsColor: .systemPink)][lane % 5]
    }

    private var missions: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Spacing.m) {
                Text("Missions").font(.headline)
                ForEach(GitMission.all) { mission in
                    let done = mission.isComplete(store.simulator)
                    DisclosureGroup {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(mission.goal).font(.callout)
                            ForEach(mission.steps, id: \.self) { step in
                                Button { store.command = step } label: {
                                    Text(step).font(.system(size: 11, design: .monospaced)).frame(maxWidth: .infinity, alignment: .leading)
                                }
                                .buttonStyle(.plain)
                                .help("Click to copy into the command line")
                            }
                        }
                        .padding(.top, 4)
                    } label: {
                        Label(mission.title, systemImage: done ? "checkmark.circle.fill" : "circle")
                            .foregroundStyle(done ? Palette.success : .primary)
                    }
                }
            }
            .padding(Spacing.m)
        }
    }
}
