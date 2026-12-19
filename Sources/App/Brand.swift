import SwiftUI

/// Single place for the product name and identity, so branding can change without touching features.
enum Brand {
    static let name = "Dev Playground"
    static var tagline: String { String(localized: "Your personal programming academy.") }
    static let supportFolderName = "Dev Playground"
    static let accent = Color.accentColor
    static let symbol = "chevron.left.forwardslash.chevron.right"

    static var version: String {
        let info = Bundle.main.infoDictionary
        return "\(info?["CFBundleShortVersionString"] as? String ?? "0") (\(info?["CFBundleVersion"] as? String ?? "0"))"
    }
}

/// On-disk locations. Everything lives under Application Support; nothing is synced to a cloud.
struct AppPaths: Sendable {
    let root: URL

    static var standard: AppPaths {
        let base = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first!
        return AppPaths(root: base.appendingPathComponent(Brand.supportFolderName, isDirectory: true))
    }

    var database: URL { root.appendingPathComponent("DevPlayground.sqlite") }
    var workspaces: URL { root.appendingPathComponent("Workspaces", isDirectory: true) }
    var contentPacks: URL { root.appendingPathComponent("ContentPacks", isDirectory: true) }
    var sqlDatabases: URL { root.appendingPathComponent("SQL Databases", isDirectory: true) }
    var webProjects: URL { root.appendingPathComponent("Web Projects", isDirectory: true) }

    func createDirectories() {
        for dir in [root, workspaces, contentPacks, sqlDatabases, webProjects] {
            try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        }
    }

    static var bundledContent: URL { Bundle.main.resourceURL!.appendingPathComponent("Content", isDirectory: true) }
    static var bundledWebLibraries: URL { Bundle.main.resourceURL!.appendingPathComponent("WebLibs", isDirectory: true) }
    static var bundledDatasets: URL { Bundle.main.resourceURL!.appendingPathComponent("Datasets", isDirectory: true) }
}
