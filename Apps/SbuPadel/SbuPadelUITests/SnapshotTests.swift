import XCTest

/// Drives the App Store screenshots for `fastlane snapshot`: a match in play after a tie-break,
/// the rules before the first point, the match just won, then the privacy promise in settings.
final class SnapshotTests: XCTestCase {
    @MainActor
    func testScreenshots() {
        let app = XCUIApplication()
        setupSnapshot(app)
        let language = app.launchArguments

        launch(app, language + ["-demoMatch"])
        snapshot("01-match")

        launch(app, language + ["-resetMatch"])
        snapshot("02-rules")

        launch(app, language + ["-demoFinished"])
        // The Closure lasts two seconds, then the result stays.
        sleep(3)
        snapshot("03-result")

        app.buttons.matching(NSPredicate(format: "label IN %@", ["Impostazioni", "Settings"])).firstMatch.tap()
        sleep(1)
        snapshot("04-privacy")
    }

    @MainActor
    private func launch(_ app: XCUIApplication, _ arguments: [String]) {
        app.terminate()
        app.launchArguments = arguments
        app.launch()
        XCTAssertTrue(app.staticTexts["Padel"].waitForExistence(timeout: 20))
        sleep(1)
    }
}
