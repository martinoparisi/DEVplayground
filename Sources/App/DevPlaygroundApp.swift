import AppKit
import SwiftUI

@main
struct DevPlaygroundApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) private var delegate
    @State private var model = AppModel()

    var body: some Scene {
        Window(Brand.name, id: "main") {
            RootView()
                .environment(model)
                .frame(minWidth: 1000, minHeight: 640)
        }
        .defaultSize(width: 1340, height: 860)
        .commands { AppCommands(model: model) }

        Settings {
            SettingsView()
                .environment(model)
                .frame(width: 760, height: 580)
        }
    }
}

final class AppDelegate: NSObject, NSApplicationDelegate {
    func applicationDidFinishLaunching(_ notification: Notification) {
        // A learner program closing its stdin early must never terminate the app.
        signal(SIGPIPE, SIG_IGN)
    }

    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool { true }
}

struct RunCommands {
    var run: () -> Void
    var stop: () -> Void
    var clear: () -> Void
    var isRunning: Bool
}

struct FileCommands {
    var newFile: () -> Void
    var save: () -> Void
    var openFolder: () -> Void
}

extension FocusedValues {
    @Entry var runCommands: RunCommands?
    @Entry var fileCommands: FileCommands?
}

struct AppCommands: Commands {
    let model: AppModel
    @FocusedValue(\.runCommands) private var run
    @FocusedValue(\.fileCommands) private var files

    var body: some Commands {
        SidebarCommands()
        InspectorCommands()

        CommandGroup(replacing: .newItem) {
            Button("New File") { files?.newFile() }
                .keyboardShortcut("n")
                .disabled(files == nil)
            Button("Open Folder…") { files?.openFolder() }
                .keyboardShortcut("o")
                .disabled(files == nil)
        }
        CommandGroup(replacing: .saveItem) {
            Button("Save") { files?.save() }
                .keyboardShortcut("s")
                .disabled(files == nil)
        }

        CommandMenu("Go (menu)") {
            ForEach(Array(SidebarItem.primary.prefix(9).enumerated()), id: \.offset) { index, item in
                Button(L(item.title)) { model.selection = item }
                    .keyboardShortcut(KeyEquivalent(Character("\(index + 1)")), modifiers: .command)
            }
            Divider()
            Button("Search…") { model.showSearch = true }
                .keyboardShortcut("k")
            Button("Continue Learning") {
                if let lesson = model.recommendedLesson { model.selection = .home; model.open(.lesson(lesson.id)) }
            }
            .keyboardShortcut("l", modifiers: [.command, .shift])
            Button("Back") { if !model.path.isEmpty { model.path.removeLast() } }
                .keyboardShortcut("[")
                .disabled(model.path.isEmpty)
        }

        CommandMenu("Run") {
            Button("Run") { run?.run() }
                .keyboardShortcut("r")
                .disabled(run == nil || run?.isRunning == true)
            Button("Stop") { run?.stop() }
                .keyboardShortcut(".")
                .disabled(run?.isRunning != true)
            Divider()
            Button("Clear Output") { run?.clear() }
                .keyboardShortcut("k", modifiers: [.command, .option])
                .disabled(run == nil)
        }
    }
}
