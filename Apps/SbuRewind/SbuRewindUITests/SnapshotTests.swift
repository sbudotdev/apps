import XCTest

/// Drives the App Store screenshots for `fastlane snapshot`: the game, not the recorder (spec §8, 4.2).
/// A turn of the solo game, the reveal, then the privacy promise in settings.
final class SnapshotTests: XCTestCase {
    @MainActor
    func testScreenshots() {
        let app = XCUIApplication()
        setupSnapshot(app)
        app.launchArguments += ["-resetForUITests", "-fakeMicrophone"]
        app.launch()

        app.buttons["Partita"].tap()
        app.buttons["Inizia"].tap()
        XCTAssertTrue(app.buttons["listen"].waitForExistence(timeout: 10))
        snapshot("01-turn")

        app.buttons["record"].tap()
        XCTAssertTrue(app.buttons["confirm"].wait(for: \.isEnabled, toEqual: true, timeout: 10))
        app.buttons["confirm"].tap()
        XCTAssertTrue(app.buttons["next"].waitForExistence(timeout: 10))
        snapshot("02-reveal")

        app.buttons["Impostazioni"].tap()
        snapshot("03-privacy")
    }
}
