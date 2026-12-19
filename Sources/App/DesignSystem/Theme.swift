import AppKit
import SwiftUI

enum Spacing {
    static let xxs: CGFloat = 2
    static let xs: CGFloat = 4
    static let s: CGFloat = 8
    static let m: CGFloat = 12
    static let l: CGFloat = 16
    static let xl: CGFloat = 24
    static let xxl: CGFloat = 32
}

enum Radius {
    static let s: CGFloat = 6
    static let m: CGFloat = 10
    static let l: CGFloat = 14
}

enum Palette {
    static let surface = Color(nsColor: .controlBackgroundColor)
    static let canvas = Color(nsColor: .windowBackgroundColor)
    static let textBackground = Color(nsColor: .textBackgroundColor)
    static let border = Color(nsColor: .separatorColor)
    static let secondaryText = Color.secondary
    static let success = Color(nsColor: .systemGreen)
    static let failure = Color(nsColor: .systemRed)
    static let warning = Color(nsColor: .systemOrange)
    static let info = Color(nsColor: .systemBlue)

    /// Subtle fill used behind code and inline panels.
    static let codeBackground = Color(nsColor: NSColor(name: nil) { appearance in
        appearance.bestMatch(from: [.darkAqua, .aqua]) == .darkAqua
            ? NSColor(srgbRed: 0.12, green: 0.125, blue: 0.14, alpha: 1)
            : NSColor(srgbRed: 0.972, green: 0.976, blue: 0.98, alpha: 1)
    })

    static let inlineCode = Color(nsColor: NSColor(name: nil) { appearance in
        appearance.bestMatch(from: [.darkAqua, .aqua]) == .darkAqua
            ? NSColor(srgbRed: 1, green: 0.55, blue: 0.62, alpha: 1)
            : NSColor(srgbRed: 0.72, green: 0.12, blue: 0.33, alpha: 1)
    })

    static func tint(for category: TechnologyCategory) -> Color {
        switch category {
        case .language: Color(nsColor: .systemIndigo)
        case .web: Color(nsColor: .systemBlue)
        case .backend: Color(nsColor: .systemBrown)
        case .appDevelopment: Color(nsColor: .systemPurple)
        case .database: Color(nsColor: .systemOrange)
        case .dataAI: Color(nsColor: .systemPink)
        case .tooling: Color(nsColor: .systemTeal)
        }
    }

    static func tint(for level: MasteryLevel) -> Color {
        switch level {
        case .notStarted: Color.secondary
        case .introduced: Color(nsColor: .systemBlue)
        case .practicing: Color(nsColor: .systemOrange)
        case .proficient: Color(nsColor: .systemTeal)
        case .mastered: Color(nsColor: .systemGreen)
        }
    }

    static func tint(for difficulty: Difficulty) -> Color {
        switch difficulty {
        case .beginner: Color(nsColor: .systemGreen)
        case .intermediate: Color(nsColor: .systemBlue)
        case .advanced: Color(nsColor: .systemOrange)
        case .expert: Color(nsColor: .systemRed)
        }
    }
}

extension View {
    /// The standard bordered surface. Used sparingly: lists and plain sections are preferred.
    func surface(padding: CGFloat = Spacing.l, radius: CGFloat = Radius.m) -> some View {
        self.padding(padding)
            .background(Palette.surface, in: RoundedRectangle(cornerRadius: radius, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: radius, style: .continuous).strokeBorder(Palette.border.opacity(0.7), lineWidth: 0.5))
    }

    /// Centers readable content with a comfortable line length.
    func readableWidth(_ width: CGFloat = 760) -> some View {
        frame(maxWidth: width, alignment: .leading).frame(maxWidth: .infinity)
    }
}
