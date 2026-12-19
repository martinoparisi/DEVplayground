import AppKit
import SwiftUI

/// Measures real study time: counts only while a learning screen is visible, the app is active,
/// and the learner interacted in the last five minutes. Flushed to the database every minute.
@MainActor
@Observable
final class StudyTimer {
    private let database: AppDatabase
    private(set) var unsavedSeconds: Double = 0
    private var context: String?
    private var token: UUID?
    private var technologyID: String?
    private var segmentStart = Date()
    @ObservationIgnored private var lastInteraction = Date()
    @ObservationIgnored private var lastTick = Date()
    @ObservationIgnored private var timer: Timer?
    @ObservationIgnored private var monitor: Any?
    private static let idleLimit: TimeInterval = 300

    init(database: AppDatabase) {
        self.database = database
        monitor = NSEvent.addLocalMonitorForEvents(matching: [.keyDown, .leftMouseDown, .scrollWheel]) { [weak self] event in
            self?.lastInteraction = Date()
            return event
        }
        NotificationCenter.default.addObserver(forName: NSApplication.willTerminateNotification, object: nil, queue: .main) { [weak self] _ in
            MainActor.assumeIsolated { self?.flush() }
        }
    }

    /// Starts a session and returns its token; only that token can end it (views may appear before the
    /// previous one disappears during navigation).
    @discardableResult
    func begin(_ context: String, technologyID: String?) -> UUID {
        if self.context != nil { tick(); flush() }
        let token = UUID()
        self.token = token
        self.context = context
        self.technologyID = technologyID
        segmentStart = Date()
        lastTick = Date()
        lastInteraction = Date()
        timer?.invalidate()
        timer = Timer.scheduledTimer(withTimeInterval: 15, repeats: true) { [weak self] _ in
            MainActor.assumeIsolated { self?.tick() }
        }
        return token
    }

    func end(_ token: UUID) {
        guard self.token == token else { return }
        tick()
        flush()
        timer?.invalidate()
        timer = nil
        self.context = nil
        self.token = nil
    }

    private func tick() {
        let now = Date()
        let elapsed = now.timeIntervalSince(lastTick)
        lastTick = now
        guard context != nil, NSApp.isActive, now.timeIntervalSince(lastInteraction) < Self.idleLimit else { return }
        unsavedSeconds += min(elapsed, 30)
        if unsavedSeconds >= 60 { flush() }
    }

    func flush() {
        guard let context, unsavedSeconds >= 1 else { return }
        try? database.addStudyTime(seconds: unsavedSeconds, context: context, technologyID: technologyID, startedAt: segmentStart)
        unsavedSeconds = 0
        segmentStart = Date()
    }
}

extension View {
    /// Counts time spent on this screen as study time.
    func studySession(_ context: String, technologyID: String?) -> some View {
        modifier(StudySessionModifier(context: context, technologyID: technologyID))
    }
}

private struct StudySessionModifier: ViewModifier {
    @Environment(AppModel.self) private var model
    let context: String
    let technologyID: String?
    @State private var token: UUID?

    func body(content: Content) -> some View {
        content
            .onAppear { token = model.studyTimer.begin(context, technologyID: technologyID) }
            .onDisappear { if let token { model.studyTimer.end(token) } }
    }
}
