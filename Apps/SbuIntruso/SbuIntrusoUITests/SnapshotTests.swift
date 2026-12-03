import XCTest

/// Drives the App Store screenshots for `fastlane snapshot`: the table, the hand-off, the reveal,
/// then the privacy promise in settings.
final class SnapshotTests: XCTestCase {
    @MainActor
    func testScreenshots() {
        let app = XCUIApplication()
        setupSnapshot(app)
        app.launchArguments += ["-resetForUITests"]
        app.launch()

        let field = app.textFields["newPlayer"]
        XCTAssertTrue(field.waitForExistence(timeout: 5))
        field.tap()
        for name in ["Anna", "Ben", "Carla", "Dario", "Elsa"] { field.typeText(name + "\n") }
        app.swipeDown()
        snapshot("01-table")

        let deal = app.buttons["deal"]
        for _ in 0..<8 where !(deal.exists && deal.isHittable) { app.swipeUp() }
        deal.tap()
        XCTAssertTrue(app.buttons["hold"].waitForExistence(timeout: 5))
        snapshot("02-hand-off")

        for _ in 0..<5 {
            app.buttons["hold"].press(forDuration: 0.3)
            app.buttons["pass"].tap()
        }
        app.buttons["vote"].tap()
        app.buttons["Anna"].tap()
        app.buttons["reveal"].tap()
        if app.buttons["guessWrong"].waitForExistence(timeout: 2) { app.buttons["guessWrong"].tap() }
        XCTAssertTrue(app.buttons["newRound"].waitForExistence(timeout: 5))
        sleep(3) // the Closure, when the group wins
        snapshot("03-reveal")

        // fastlane runs the test in each App Store language.
        app.buttons.matching(NSPredicate(format: "label IN {'Impostazioni', 'Settings'}")).firstMatch.tap()
        snapshot("04-privacy")
    }
}
