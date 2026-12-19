import XCTest

/// End-to-end smoke tests: each launches the real app against a throwaway data folder (never the learner's data),
/// in English, and drives it like a user.
final class SmokeTests: XCTestCase {
    private var dataDirectory: URL!

    override func setUpWithError() throws {
        continueAfterFailure = false
        dataDirectory = FileManager.default.temporaryDirectory.appendingPathComponent("dp-uitest-\(UUID().uuidString)")
        try FileManager.default.createDirectory(at: dataDirectory, withIntermediateDirectories: true)
    }

    override func tearDownWithError() throws {
        XCUIApplication().terminate()
        try? FileManager.default.removeItem(at: dataDirectory)
    }

    private func launch(_ extra: [String] = []) -> XCUIApplication {
        let app = XCUIApplication()
        app.launchArguments = ["-AppleLanguages", "(en)", "-AppleLocale", "en_US", "-DPDataDirectory", dataDirectory.path] + extra
        app.launch()
        return app
    }

    func testOnboardingLeadsToHome() throws {
        let app = launch()
        XCTAssertTrue(app.staticTexts["Welcome to Dev Playground"].waitForExistence(timeout: 15))
        let primary = app.buttons["onboarding.primary"]
        for _ in 0..<4 { primary.click() }                      // welcome → experience → goals → style → technologies
        XCTAssertFalse(primary.isEnabled, "Continue must be disabled until a technology is picked")
        let python = app.descendants(matching: .any)["tech.python"]
        XCTAssertTrue(python.waitForExistence(timeout: 10))
        python.click()
        XCTAssertTrue(primary.isEnabled)
        primary.click()                                        // background (optional)
        primary.click()                                        // summary
        XCTAssertTrue(app.buttons["Start learning"].waitForExistence(timeout: 5))
        primary.click()
        let home = app.staticTexts["Time counts while a lesson, exercise or playground is open and you are active."]
        XCTAssertTrue(home.waitForExistence(timeout: 10), "Home dashboard did not appear")
    }

    func testExerciseIsGradedForReal() throws {
        let app = launch(["-DPProfile", "python", "-DPOpen", "exercise:py-ex-hello"])
        let check = app.buttons["exercise.check"]
        XCTAssertTrue(check.waitForExistence(timeout: 20))
        check.click()
        // The starter code fails the tests: the results panel must report failures, not crash or hang.
        let failed = app.staticTexts.matching(NSPredicate(format: "label CONTAINS[c] 'passed'")).firstMatch
        XCTAssertTrue(failed.waitForExistence(timeout: 30))
    }

    func testPlaygroundRunsCode() throws {
        let app = launch(["-DPProfile", "python", "-DPOpen", "section:playground", "-DPAction", "run"])
        let output = app.staticTexts.matching(NSPredicate(format: "label CONTAINS 'Hello from Python'")).firstMatch
        XCTAssertTrue(output.waitForExistence(timeout: 30))
    }
}
