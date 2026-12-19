import AppKit
import SwiftUI
import UniformTypeIdentifiers
import UserNotifications

struct SettingsView: View {
    /// Remembers the last tab (also settable at launch: `-settings.tab runtimes`).
    @AppStorage("settings.tab") private var tab = "general"

    var body: some View {
        TabView(selection: $tab) {
            GeneralSettings().tabItem { Label("General", systemImage: "gearshape") }.tag("general")
            EditorSettings().tabItem { Label("Editor", systemImage: "chevron.left.forwardslash.chevron.right") }.tag("editor")
            LearningSettings().tabItem { Label("Learning", systemImage: "graduationcap") }.tag("learning")
            RuntimeSettings().tabItem { Label("Runtimes", systemImage: "terminal") }.tag("runtimes")
            SecuritySettings().tabItem { Label("Security", systemImage: "lock.shield") }.tag("security")
            DataSettings().tabItem { Label("Data", systemImage: "externaldrive") }.tag("data")
            AboutSettings().tabItem { Label("About", systemImage: "info.circle") }.tag("about")
        }
        .scenePadding()
        .navigationTitle("Settings")
    }
}

private struct GeneralSettings: View {
    @Environment(AppModel.self) private var model
    @State private var notificationStatus = ""

    var body: some View {
        @Bindable var model = model
        Form {
            Section("Appearance") {
                Picker("Appearance", selection: $model.settings.appearance) {
                    ForEach(AppearanceMode.allCases) { Text($0.title).tag($0) }
                }
                .pickerStyle(.segmented)
            }
            Section("Accessibility") {
                Toggle("Reduce motion", isOn: $model.settings.reduceMotion)
                Text("Animations are also disabled when “Reduce motion” is on in System Settings › Accessibility › Display.")
                    .font(.caption).foregroundStyle(.secondary)
            }
            Section("Home dashboard") {
                ForEach(DashboardSection.allCases) { section in
                    Toggle(section.title, isOn: Binding(
                        get: { model.settings.dashboardSections.contains(section) },
                        set: { on in
                            model.settings.dashboardSections = on
                                ? DashboardSection.allCases.filter { $0 == section || model.settings.dashboardSections.contains($0) }
                                : model.settings.dashboardSections.filter { $0 != section }
                        }
                    ))
                }
            }
            Section("Notifications") {
                Toggle("Daily study reminder", isOn: Binding(
                    get: { model.settings.dailyReminderEnabled },
                    set: { model.settings.dailyReminderEnabled = $0; Task { await scheduleReminder() } }
                ))
                if model.settings.dailyReminderEnabled {
                    DatePicker("Time", selection: Binding(
                        get: { Calendar.current.date(from: DateComponents(hour: model.settings.dailyReminderHour, minute: model.settings.dailyReminderMinute)) ?? Date() },
                        set: {
                            let c = Calendar.current.dateComponents([.hour, .minute], from: $0)
                            model.settings.dailyReminderHour = c.hour ?? 18
                            model.settings.dailyReminderMinute = c.minute ?? 0
                            Task { await scheduleReminder() }
                        }
                    ), displayedComponents: .hourAndMinute)
                }
                if !notificationStatus.isEmpty { Text(notificationStatus).font(.caption).foregroundStyle(.secondary) }
            }
        }
        .formStyle(.grouped)
    }

    private func scheduleReminder() async {
        let center = UNUserNotificationCenter.current()
        center.removePendingNotificationRequests(withIdentifiers: ["daily-reminder"])
        guard model.settings.dailyReminderEnabled else { notificationStatus = String(localized: "Reminder off."); return }
        let granted = (try? await center.requestAuthorization(options: [.alert, .sound])) ?? false
        guard granted else {
            notificationStatus = String(localized: "Notifications are not allowed for \(Brand.name). Enable them in System Settings › Notifications.")
            return
        }
        let content = UNMutableNotificationContent()
        content.title = String(localized: "Time to practise")
        content.body = String(localized: "Your daily goal is \(model.profile.dailyMinutes) minutes.")
        let trigger = UNCalendarNotificationTrigger(dateMatching: DateComponents(hour: model.settings.dailyReminderHour, minute: model.settings.dailyReminderMinute), repeats: true)
        do {
            try await center.add(UNNotificationRequest(identifier: "daily-reminder", content: content, trigger: trigger))
            notificationStatus = String(localized: "Scheduled every day at \(String(format: "%02d:%02d", model.settings.dailyReminderHour, model.settings.dailyReminderMinute)).")
        } catch { notificationStatus = error.localizedDescription }
    }
}

private struct EditorSettings: View {
    @Environment(AppModel.self) private var model

    var body: some View {
        @Bindable var model = model
        Form {
            Section("Editor") {
                Picker("Theme", selection: $model.settings.editorTheme) {
                    Text("Automatic (follows appearance)").tag("auto")
                    Text("Light").tag("light")
                    Text("Graphite (dark)").tag("graphite")
                    Text("One Dark").tag("onedark")
                    Text("Classic").tag("classic")
                }
                Stepper("Font size: \(Int(model.settings.editorFontSize)) pt", value: $model.settings.editorFontSize, in: 10...24)
                Picker("Indentation", selection: $model.settings.tabSize) {
                    Text("2 spaces").tag(2)
                    Text("4 spaces").tag(4)
                }
                Toggle("Wrap long lines", isOn: $model.settings.lineWrapping)
                Toggle("Autosave playground files", isOn: $model.settings.autosave)
            }
            Section("Preview") {
                CodeEditor(documentID: "settings-preview", language: "python",
                           text: "def greet(name: str) -> str:\n    # f-strings insert values into text\n    return f\"Hello, {name}!\"\n\nprint(greet(\"Ada\"))\n",
                           readOnly: true, onChange: { _, _ in })
                    .frame(height: 130)
            }
            Section("Keyboard shortcuts") {
                ForEach(Self.shortcuts, id: \.0) { action, keys in
                    HStack { Text(L(action)); Spacer(); Text(L(keys)).foregroundStyle(.secondary).font(.system(.body, design: .monospaced)) }
                }
            }
        }
        .formStyle(.grouped)
    }

    static let shortcuts: [(String, String)] = [
        (String(localized: "Search everything"), "⌘K"), (String(localized: "Go to section 1–9"), "⌘1 … ⌘9"), ("Continue learning", "⇧⌘L"), ("Back", "⌘["),
        ("Run", "⌘R  or  ⌘↩ in the editor"), ("Stop", "⌘."), (String(localized: "Check exercise"), "⇧⌘↩"), (String(localized: "Clear output"), "⌥⌘K"),
        (String(localized: "New file / Save / Open folder"), "⌘N / ⌘S / ⌘O"), (String(localized: "Find / Replace in editor"), "⌘F"), (String(localized: "Re-indent file"), "⇧⌥F"),
        (String(localized: "Toggle sidebar"), "⌃⌘S"), (String(localized: "Previous / next lesson"), "⌥⌘← / ⌥⌘→"), (String(localized: "Lesson info panel"), "⌥⌘I"), (String(localized: "Review grades"), "1 – 4"),
    ]
}

private struct LearningSettings: View {
    @Environment(AppModel.self) private var model

    var body: some View {
        @Bindable var model = model
        Form {
            Section("Profile") {
                Picker("Experience", selection: $model.profile.experience) { ForEach(LearnerProfile.Experience.allCases) { Text($0.title).tag($0) } }
                Picker("Current level", selection: $model.profile.level) { ForEach(Difficulty.allCases) { Text($0.title).tag($0) } }
                Picker("Learning style", selection: $model.profile.style) { ForEach(LearnerProfile.LearningStyle.allCases) { Text($0.title).tag($0) } }
                Picker("Daily goal", selection: $model.profile.dailyMinutes) { ForEach([10, 15, 20, 30, 45, 60, 90], id: \.self) { Text("\($0) minutes").tag($0) } }
                TextField("Goals", text: $model.profile.goals, axis: .vertical).lineLimit(2...4)
                ForEach(LearnerProfile.Reason.allCases) { reason in
                    Toggle(reason.title, isOn: Binding(
                        get: { model.profile.reasons.contains(reason) },
                        set: { if $0 { model.profile.reasons.insert(reason) } else { model.profile.reasons.remove(reason) } }
                    ))
                }
            }
            Section("My technologies") {
                TechnologyPicker(selection: $model.profile.technologies)
            }
            Section("Technologies I already know") {
                TechnologyPicker(selection: $model.profile.knownTechnologies)
            }
            Section {
                Button("Run onboarding again") { model.profile.onboardedAt = nil }
            }
        }
        .formStyle(.grouped)
    }
}

private struct RuntimeSettings: View {
    @Environment(AppModel.self) private var model
    @State private var testResults: [String: ExecutionResult] = [:]
    @State private var testing: Set<String> = []
    @State private var pullRequest: ContainerSpec?
    @State private var pulling: [String: String] = [:]
    @State private var pullFailures: Set<String> = []
    @State private var serverRunning: [String: Bool] = [:]
    @State private var resetRequest: SQLServer?
    @State private var packRequest: PythonPack?
    @State private var packLog: [PythonPack: String] = [:]
    @State private var packFailures: Set<PythonPack> = []
    @State private var confirmRemoveEnvironment = false
    @State private var confirmKotlin = false
    @State private var kotlinLog: String?

    var body: some View {
        Form {
            Section {
                HStack {
                    Text("Dev Playground uses the toolchains installed on this Mac. It never installs system software for you. When Docker is running, missing languages and the PostgreSQL/MySQL servers can use container images, downloaded only when you ask.")
                        .font(.callout).foregroundStyle(.secondary)
                    Spacer()
                    Button(model.isDetectingRuntimes ? "Detecting…" : "Detect again") { Task { await model.detectRuntimes(force: true); await refreshServers() } }
                        .disabled(model.isDetectingRuntimes)
                }
            }
            ForEach(model.registry.runtimes, id: \.id) { runtime in
                Section {
                    row(runtime)
                }
            }
            Section("Database servers (Docker)") {
                ForEach(SQLServer.all) { server in
                    HStack {
                        VStack(alignment: .leading, spacing: 2) {
                            Text(server.displayName).font(.headline)
                            Text("Container \(server.containerName) · data in the Docker volume \(server.volumeName) · no network access")
                                .font(.caption).foregroundStyle(.secondary)
                        }
                        Spacer()
                        Text(serverRunning[server.id] == true ? "Running" : "Stopped").font(.caption.weight(.semibold))
                            .foregroundStyle(serverRunning[server.id] == true ? Palette.success : .secondary)
                        Button("Stop") { Task { await SQLServerManager.shared.stop(server); await refreshServers() } }
                            .disabled(serverRunning[server.id] != true)
                        Button("Delete Data…", role: .destructive) { resetRequest = server }
                    }
                }
                Text("Servers start automatically the first time you run PostgreSQL or MySQL code and keep running until you stop them or quit Docker.")
                    .font(.caption).foregroundStyle(.secondary)
            }
            Section("Built-in") {
                LabeledContent("Web preview", value: String(localized: "WebKit — HTML, CSS, JavaScript; offline React, React Native for Web, Tailwind and GraphQL libraries"))
                LabeledContent("Practice server", value: PracticeServer.shared.baseURL.map { "\($0) (REST, GraphQL) · \(PracticeServer.shared.webSocketURL ?? "")" } ?? String(localized: "Not running"))
                if PythonPack.allCases.contains(where: PythonEnvironment.isInstalled) {
                    HStack {
                        Text("Python package environment: \(PythonEnvironment.directory.path)").font(.caption).foregroundStyle(.secondary).textSelection(.enabled)
                        Spacer()
                        Button("Remove…", role: .destructive) { confirmRemoveEnvironment = true }
                    }
                }
            }
        }
        .formStyle(.grouped)
        .task { await refreshServers() }
        .confirmationDialog("Download \(pullRequest?.image ?? "")?", isPresented: Binding(get: { pullRequest != nil }, set: { if !$0 { pullRequest = nil } }),
                            presenting: pullRequest) { spec in
            Button("Download (\(spec.approximateSize))") { pull(spec) }
            Button("Cancel", role: .cancel) {}
        } message: { spec in
            Text("Docker will download \(spec.image) (\(spec.approximateSize)) from Docker Hub into Docker's own storage. Nothing is installed on macOS itself, and you can remove it later with “docker image rm \(spec.image)”.")
        }
        .confirmationDialog("Install \(packRequest?.packages.joined(separator: ", ") ?? "")?", isPresented: Binding(get: { packRequest != nil }, set: { if !$0 { packRequest = nil } }),
                            presenting: packRequest) { pack in
            Button("Download and Install (\(pack.approximateSize))") { installPack(pack) }
            Button("Cancel", role: .cancel) {}
        } message: { pack in
            Text("Dev Playground will download \(pack.packages.joined(separator: ", ")) from the Python Package Index (PyPI) into its own environment at \(PythonEnvironment.directory.path). Nothing is installed system-wide, and you can remove it here at any time.")
        }
        .confirmationDialog("Download the Kotlin compiler?", isPresented: $confirmKotlin) {
            Button("Download (\(KotlinCompilerPack.approximateSize))") { installKotlin() }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("Downloads kotlin-compiler-\(KotlinCompilerPack.version).zip from JetBrains' GitHub releases, checks its SHA-256 and unpacks it into \(KotlinCompilerPack.directory.path). It needs the JDK that is already installed. Nothing is installed system-wide.")
        }
        .confirmationDialog("Remove the Python package environment?", isPresented: $confirmRemoveEnvironment) {
            Button("Remove", role: .destructive) { PythonEnvironment.remove(); Task { await model.detectRuntimes(force: true) } }
        } message: { Text("Deletes \(PythonEnvironment.directory.path). Lessons that use NumPy, pandas or PyTorch will ask you to install the packages again.") }
        .confirmationDialog("Delete all \(resetRequest?.displayName ?? "") data?", isPresented: Binding(get: { resetRequest != nil }, set: { if !$0 { resetRequest = nil } }),
                            presenting: resetRequest) { server in
            Button("Delete Container and Data", role: .destructive) { Task { await SQLServerManager.shared.reset(server); await refreshServers() } }
        } message: { server in
            Text("Removes the \(server.containerName) container and the \(server.volumeName) volume, including every database you created in the SQL playground. This cannot be undone.")
        }
    }

    private func installKotlin() {
        kotlinLog = "Starting…"
        Task {
            _ = await KotlinCompilerPack.install { text in
                let line = text.trimmingCharacters(in: .whitespacesAndNewlines)
                Task { @MainActor in if kotlinLog != nil, !line.isEmpty { kotlinLog = line } }
            }
            kotlinLog = nil
            await model.detectRuntimes(force: true)
        }
    }

    private func installPack(_ pack: PythonPack) {
        packLog[pack] = "Preparing…"
        packFailures.remove(pack)
        Task {
            let ok = await PythonEnvironment.install(pack) { text in
                let line = text.split(whereSeparator: \.isNewline).last.map(String.init) ?? ""
                Task { @MainActor in if packLog[pack] != nil, !line.isEmpty { packLog[pack] = line } }
            }
            packLog[pack] = nil
            if !ok { packFailures.insert(pack) }
            await model.detectRuntimes(force: true)
        }
    }

    private func refreshServers() async {
        for server in SQLServer.all { serverRunning[server.id] = await SQLServerManager.shared.isRunning(server) }
    }

    private func pull(_ spec: ContainerSpec) {
        pulling[spec.image] = String(localized: "Starting download…")
        pullFailures.remove(spec.image)
        Task {
            let ok = await Docker.pull(spec.image) { text in
                let line = text.split(whereSeparator: \.isNewline).last.map(String.init) ?? ""
                Task { @MainActor in if pulling[spec.image] != nil, !line.isEmpty { pulling[spec.image] = line } }
            }
            pulling[spec.image] = nil
            if !ok { pullFailures.insert(spec.image) }
            await model.detectRuntimes(force: true)
        }
    }

    @ViewBuilder
    private func installHelp(_ runtime: any LanguageRuntime) -> some View {
        Text(runtime.install.summary).font(.callout).foregroundStyle(.secondary)
        ForEach(runtime.install.commands, id: \.self) { cmd in
            HStack {
                Text(cmd).font(.system(.caption, design: .monospaced)).textSelection(.enabled)
                Button { NSPasteboard.general.clearContents(); NSPasteboard.general.setString(cmd, forType: .string) } label: { Label("Copy", systemImage: "doc.on.doc").labelStyle(.iconOnly) }
                    .buttonStyle(.borderless).help("Copy command — run it yourself in Terminal")
            }
        }
        if !runtime.install.dependencies.isEmpty {
            Text(String(localized: "Requires: ") + runtime.install.dependencies.joined(separator: ", ")).font(.caption).foregroundStyle(.secondary)
        }
        if let url = runtime.install.url { Link("Installation guide", destination: url).font(.caption) }
    }

    @ViewBuilder
    private func row(_ runtime: any LanguageRuntime) -> some View {
        let status = model.runtimeStatuses[runtime.id]
        HStack(alignment: .top) {
            VStack(alignment: .leading, spacing: 4) {
                Text(runtime.displayName).font(.headline)
                switch status {
                case .available(let version, let path)?:
                    Text(version).font(.callout)
                    Text(path).font(.caption).foregroundStyle(.secondary).textSelection(.enabled)
                case .notInstalled? where runtime is PythonPackRuntime:
                    let pack = (runtime as! PythonPackRuntime).pack
                    Text(runtime.install.summary).font(.callout).foregroundStyle(.secondary)
                    if let line = packLog[pack] {
                        HStack { ProgressView().controlSize(.small); Text(line).font(.caption.monospaced()).lineLimit(1) }
                    } else {
                        Button("Install \(pack.packages.joined(separator: ", ")) (\(pack.approximateSize))…") { packRequest = pack }
                        if packFailures.contains(pack) {
                            Text("Installation failed. Check your internet connection; installing uv (brew install uv) makes it more reliable.")
                                .font(.caption).foregroundStyle(Palette.failure)
                        }
                    }
                case .notInstalled? where runtime.id == "kotlin":
                    installHelp(runtime)
                    if let kotlinLog {
                        HStack { ProgressView().controlSize(.small); Text(kotlinLog).font(.caption.monospaced()).lineLimit(1) }
                    } else {
                        Button("Download Kotlin \(KotlinCompilerPack.version) into Dev Playground (\(KotlinCompilerPack.approximateSize))…") { confirmKotlin = true }
                    }
                case .notInstalled?:
                    installHelp(runtime)
                case .dockerNotRunning?:
                    installHelp(runtime)
                    Label("Docker is installed but not running. Start Docker Desktop or OrbStack, or run “colima start”, then press Detect again to use the \(runtime.container?.image ?? "") image instead.",
                          systemImage: "shippingbox").font(.caption).foregroundStyle(.secondary)
                case .imageMissing(let spec)?:
                    installHelp(runtime)
                    if let line = pulling[spec.image] {
                        HStack { ProgressView().controlSize(.small); Text(line).font(.caption.monospaced()).lineLimit(1) }
                    } else {
                        Button("Download \(spec.image) (\(spec.approximateSize))…") { pullRequest = spec }
                            .help("Uses Docker; you will be asked to confirm")
                        if pullFailures.contains(spec.image) {
                            Text("The download failed. Check your internet connection and that Docker is running.").font(.caption).foregroundStyle(Palette.failure)
                        }
                    }
                case .unsupported(let reason)?, .misconfigured(let reason)?:
                    Text(reason).font(.callout).foregroundStyle(Palette.failure)
                case nil:
                    ProgressView().controlSize(.small)
                }
                if let result = testResults[runtime.id] {
                    Label(result.succeeded ? "Test passed: \(result.stdout.trimmingCharacters(in: .whitespacesAndNewlines).prefix(300))" : "Test failed: \(result.outcome.title) \(result.stderr.prefix(200))\(result.compileOutput.prefix(200))",
                          systemImage: result.succeeded ? "checkmark.circle" : "xmark.octagon")
                        .font(.caption)
                        .foregroundStyle(result.succeeded ? Palette.success : Palette.failure)
                }
            }
            Spacer()
            VStack(alignment: .trailing, spacing: Spacing.s) {
                Text(status?.title ?? "Checking…")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(status?.isAvailable == true ? Palette.success : Palette.warning)
                Button(testing.contains(runtime.id) ? "Testing…" : "Test") { test(runtime) }
                    .disabled(status?.isAvailable != true || testing.contains(runtime.id))
                    .help("Runs a hello-world program with the current execution mode")
            }
        }
    }

    private func test(_ runtime: any LanguageRuntime) {
        testing.insert(runtime.id)
        let entry = runtime.defaultEntry
        let request = ExecutionRequest(files: [SourceFile(name: entry, language: runtime.editorLanguage, contents: runtime.helloWorld)],
                                       entry: entry, limits: model.settings.limits, mode: model.executionMode)
        Task {
            let result = await runtime.execute(request) { _ in }
            testResults[runtime.id] = result
            testing.remove(runtime.id)
        }
    }
}

private struct SecuritySettings: View {
    @Environment(AppModel.self) private var model
    @State private var confirmHost = false

    var body: some View {
        @Bindable var model = model
        Form {
            Section("Execution mode") {
                Picker("Run code", selection: Binding(
                    get: { model.settings.effectiveExecutionMode },
                    set: { mode in
                        if mode == .host && model.settings.hostExecutionConsentAt == nil { confirmHost = true } else { model.settings.executionMode = mode }
                    }
                )) {
                    ForEach(ExecutionMode.allCases) { Text($0.title).tag($0) }
                }
                .pickerStyle(.radioGroup)
                VStack(alignment: .leading, spacing: Spacing.s) {
                    Label("Sandboxed (default): programs run under a macOS Seatbelt profile. They cannot use the network, cannot read your home folder (except toolchain folders), and can only write inside a temporary directory that is deleted after the run.", systemImage: "lock.shield")
                    Label("Host: programs run with your user permissions — they can read and modify your files and use the network. Use it only for code you trust, e.g. scripts that must read a file on your Mac.", systemImage: "exclamationmark.shield")
                    Label("Educational simulations (Git Lab) and SQL (SQLite in-process, ATTACH disabled) never touch the host.", systemImage: "graduationcap")
                    Text("Limits: the sandbox is defence-in-depth for learning code, not a guarantee against deliberately malicious software. `sandbox-exec` is deprecated by Apple but still functional; see docs/SECURITY.md.")
                        .foregroundStyle(.secondary)
                }
                .font(.callout)
                if model.settings.hostExecutionConsentAt != nil {
                    Button("Revoke host-execution consent") {
                        model.settings.hostExecutionConsentAt = nil
                        model.settings.executionMode = .sandboxed
                    }
                }
            }
            Section("Limits for every run") {
                Stepper("Time limit: \(Int(model.settings.limits.wallSeconds)) s", value: $model.settings.limits.wallSeconds, in: 2...120, step: 1)
                Stepper("CPU time: \(model.settings.limits.cpuSeconds) s", value: $model.settings.limits.cpuSeconds, in: 1...120)
                Stepper("Memory: \(model.settings.limits.memoryMB) MB", value: $model.settings.limits.memoryMB, in: 64...4096, step: 64)
                Stepper("Output: \(model.settings.limits.outputKB) KB", value: $model.settings.limits.outputKB, in: 16...8192, step: 16)
                Stepper("Compile time: \(Int(model.settings.limits.compileSeconds)) s", value: $model.settings.limits.compileSeconds, in: 10...300, step: 10)
                Button("Restore defaults") { model.settings.limits = .default }
            }
        }
        .formStyle(.grouped)
        .confirmationDialog("Allow unsandboxed execution?", isPresented: $confirmHost) {
            Button("Allow host execution", role: .destructive) {
                model.settings.hostExecutionConsentAt = Date()
                model.settings.executionMode = .host
            }
        } message: {
            Text("Code you run will have the same access as you: your files, your network and your other apps. Timeouts and memory limits still apply. You can switch back at any time.")
        }
    }
}

private struct DataSettings: View {
    @Environment(AppModel.self) private var model
    @State private var message: String?
    @State private var confirmRestore: URL?
    @State private var confirmImport: URL?
    @State private var confirmReset = false

    var body: some View {
        Form {
            Section("Backup") {
                Text("Everything is stored locally in \(model.paths.root.path).").font(.callout).foregroundStyle(.secondary).textSelection(.enabled)
                HStack {
                    Button("Back Up…") { backup() }
                    Button("Restore…") { pick([.data, UTType(filenameExtension: "sqlite") ?? .data]) { confirmRestore = $0 } }
                    Spacer()
                    Button("Show in Finder") { NSWorkspace.shared.activateFileViewerSelecting([model.paths.database]) }
                }
                Text("A backup is a complete copy of your progress, settings, notes and snippets. Playground folders live next to it.")
                    .font(.caption).foregroundStyle(.secondary)
            }
            Section("Portable export") {
                HStack {
                    Button("Export JSON…") { exportJSON() }
                    Button("Import JSON…") { pick([.json]) { confirmImport = $0 } }
                }
                Text("JSON contains every table in a documented, human-readable format.").font(.caption).foregroundStyle(.secondary)
            }
            Section("Content packs") {
                ForEach(model.library.sources, id: \.url) { source in
                    LabeledContent(source.name, value: source.isBuiltIn ? String(localized: "Built-in") : source.url.path)
                }
                HStack {
                    Button("Open Content Packs Folder") { NSWorkspace.shared.open(model.paths.contentPacks) }
                    Button("Reload Content") { Task { await model.loadContent() } }
                }
                let errors = model.library.issues.filter { $0.severity == .error }
                let warnings = model.library.issues.filter { $0.severity == .warning }
                Label("\(model.library.courses.count) courses, \(model.library.lessons.count) lessons, \(model.library.exerciseList.count) exercises — \(errors.count) errors, \(warnings.count) warnings",
                      systemImage: errors.isEmpty ? "checkmark.circle" : "exclamationmark.triangle")
                    .foregroundStyle(errors.isEmpty ? Palette.success : Palette.failure)
                if !model.library.issues.isEmpty {
                    DisclosureGroup("Validation report") {
                        ForEach(model.library.issues) { issue in
                            VStack(alignment: .leading, spacing: 2) {
                                Text(issue.location).font(.caption.weight(.semibold))
                                Text(issue.message).font(.caption).foregroundStyle(issue.severity == .error ? Palette.failure : .secondary)
                            }
                        }
                    }
                }
            }
            Section("Reset") {
                Button("Reset learning progress…", role: .destructive) { confirmReset = true }
                Text("Clears lesson progress, answers, attempts, reviews, study time and project progress. Settings, profile and Code Library stay. Back up first if unsure.")
                    .font(.caption).foregroundStyle(.secondary)
            }
            if let message { Section { Text(message).font(.callout) } }
        }
        .formStyle(.grouped)
        .confirmationDialog("Replace all current data with this backup?", isPresented: Binding(get: { confirmRestore != nil }, set: { if !$0 { confirmRestore = nil } })) {
            Button("Restore", role: .destructive) { if let url = confirmRestore { restore(url) } }
        } message: { Text("Your current progress will be overwritten by the backup.") }
        .confirmationDialog("Replace all current data with this export?", isPresented: Binding(get: { confirmImport != nil }, set: { if !$0 { confirmImport = nil } })) {
            Button("Import", role: .destructive) { if let url = confirmImport { importJSON(url) } }
        }
        .confirmationDialog("Reset all learning progress?", isPresented: $confirmReset) {
            Button("Reset progress", role: .destructive) { resetProgress() }
        } message: { Text("This cannot be undone without a backup.") }
    }

    private func pick(_ types: [UTType], then: @escaping (URL) -> Void) {
        let panel = NSOpenPanel()
        panel.allowedContentTypes = types
        panel.allowsMultipleSelection = false
        if panel.runModal() == .OK, let url = panel.url { then(url) }
    }

    private func backup() {
        let panel = NSSavePanel()
        panel.nameFieldStringValue = "Dev Playground Backup \(DayKey.string(Date())).sqlite"
        guard panel.runModal() == .OK, let url = panel.url else { return }
        let db = model.database
        Task.detached {
            do { try BackupService.backup(db, to: url); await MainActor.run { message = String(localized: "Backup saved to \(url.path).") } }
            catch { await MainActor.run { message = String(localized: "Backup failed: \(error.localizedDescription)") } }
        }
    }

    /// Copy of the current data taken before anything replaces it; the 10 most recent are kept.
    private func safetyBackup(_ reason: String) throws {
        let dir = model.paths.root.appendingPathComponent("Backups", isDirectory: true)
        let fm = FileManager.default
        try fm.createDirectory(at: dir, withIntermediateDirectories: true)
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.dateFormat = "yyyy-MM-dd HH.mm.ss"
        try BackupService.backup(model.database, to: dir.appendingPathComponent("\(formatter.string(from: Date())) \(reason).sqlite"))
        let existing = (try? fm.contentsOfDirectory(at: dir, includingPropertiesForKeys: nil)) ?? []
        for old in existing.filter({ $0.pathExtension == "sqlite" }).sorted(by: { $0.lastPathComponent > $1.lastPathComponent }).dropFirst(10) {
            try? fm.removeItem(at: old)
        }
    }

    private func restore(_ url: URL) {
        do {
            try safetyBackup("before restore")
            try BackupService.restore(model.database, from: url)
            model.reloadFromDatabase()
            message = String(localized: "Restored from \(url.lastPathComponent). Your previous data was saved in the Backups folder.")
        } catch { message = String(localized: "Restore failed: \(error.localizedDescription)") }
    }

    private func exportJSON() {
        let panel = NSSavePanel()
        panel.allowedContentTypes = [.json]
        panel.nameFieldStringValue = "Dev Playground Export \(DayKey.string(Date())).json"
        guard panel.runModal() == .OK, let url = panel.url else { return }
        do {
            try BackupService.exportJSON(model.database).write(to: url, options: .atomic)
            message = String(localized: "Exported to \(url.path).")
        } catch { message = String(localized: "Export failed: \(error.localizedDescription)") }
    }

    private func importJSON(_ url: URL) {
        do {
            try safetyBackup("before import")
            try BackupService.importJSON(model.database, data: Data(contentsOf: url))
            model.reloadFromDatabase()
            message = String(localized: "Imported \(url.lastPathComponent). Your previous data was saved in the Backups folder.")
        } catch { message = String(localized: "Import failed: \(error.localizedDescription)") }
    }

    private func resetProgress() {
        do {
            try safetyBackup("before reset")
            try model.database.db.transaction {
                for table in ["lesson_progress", "question_attempts", "exercise_attempts", "exercise_state", "activity", "study_sessions", "review_items", "review_log", "project_progress"] {
                    try model.database.db.run("DELETE FROM \(table)")
                }
            }
            model.refreshProgress()
            message = String(localized: "Learning progress reset. A copy of the previous data was saved in the Backups folder.")
        } catch { message = String(localized: "Reset failed: \(error.localizedDescription)") }
    }
}

private struct AboutSettings: View {
    @Environment(AppModel.self) private var model

    var body: some View {
        VStack(spacing: Spacing.l) {
            AppMark(size: 72)
            Text(Brand.name).font(.title.weight(.semibold))
            Text(Brand.tagline).foregroundStyle(.secondary)
            Text("Version \(Brand.version) · database schema v\(AppDatabase.schemaVersion)").font(.callout).foregroundStyle(.secondary)
            Text("A personal, local-first learning environment. No accounts, no cloud, no telemetry.\nEditor: CodeMirror 6 (MIT). Storage: SQLite.")
                .multilineTextAlignment(.center).font(.callout).foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

extension AppModel {
    /// Re-reads everything after a restore or import replaced the database content.
    func reloadFromDatabase() {
        settings = database.settings
        profile = database.profile ?? LearnerProfile()
        refreshProgress()
        reloadSnippets()
    }
}
