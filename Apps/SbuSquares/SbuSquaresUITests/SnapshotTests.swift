import XCTest

/// Drives the App Store screenshots for `fastlane snapshot`.
/// First a game under way, then the privacy promise in settings.
final class SnapshotTests: XCTestCase {
    @MainActor
    func testScreenshots() {
        let app = XCUIApplication()
        setupSnapshot(app)
        app.launchArguments += ["-resetForUITests"]
        app.launch()

        let board = app.otherElements.matching(NSPredicate(format: "label IN {'Griglia', 'Grid'}")).firstMatch
        XCTAssertTrue(board.waitForExistence(timeout: 10))
        // Finger targets on the board, as fractions of its side; the piece floats above the finger.
        let targets: [CGVector] = [
            CGVector(dx: 0.2, dy: 0.8), CGVector(dx: 0.55, dy: 0.8), CGVector(dx: 0.85, dy: 0.8),
            CGVector(dx: 0.2, dy: 1.05), CGVector(dx: 0.55, dy: 1.05),
        ]
        for (index, target) in targets.enumerated() {
            let pieces = app.buttons.matching(NSPredicate(format: "label BEGINSWITH 'Pezzo da' OR label BEGINSWITH 'Piece of'"))
            guard pieces.count > 0 else { break }
            pieces.element(boundBy: index % pieces.count).coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.5))
                .press(forDuration: 0.1, thenDragTo: board.coordinate(withNormalizedOffset: target), withVelocity: .slow, thenHoldForDuration: 0.2)
        }
        sleep(1)
        snapshot("01-main")

        app.buttons.matching(NSPredicate(format: "label IN {'Impostazioni', 'Settings'}")).firstMatch.tap()
        snapshot("02-privacy")
    }
}
