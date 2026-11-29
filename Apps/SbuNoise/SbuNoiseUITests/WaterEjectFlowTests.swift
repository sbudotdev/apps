import XCTest

/// Opens Espelli l'acqua from the player's bar, starts and stops the tone, and audits each state.
final class WaterEjectFlowTests: XCTestCase {
    @MainActor
    func testStartAndStopTheTone() throws {
        let app = XCUIApplication()
        app.launchArguments = ["-AppleLanguages", "(it)", "-AppleLocale", "it_IT", "-lastCategory", "sounds"]
        app.launchEnvironment["SBU_NOISE_FILE"] = "ui-\(UUID().uuidString).json"
        app.launch()

        app.buttons["Espelli l'acqua"].tap()
        let start = app.buttons["Avvia"]
        XCTAssertTrue(start.waitForExistence(timeout: 10))
        XCTAssertTrue(app.descendants(matching: .any).matching(NSPredicate(format: "label CONTAINS '165 Hz'")).firstMatch.exists)
        try app.auditAccessibility()

        start.tap()
        let stop = app.buttons["Ferma"]
        XCTAssertTrue(stop.waitForExistence(timeout: 10))
        try app.auditAccessibility()

        stop.tap()
        XCTAssertTrue(app.buttons["Avvia"].waitForExistence(timeout: 10))
        app.buttons["Fine"].tap()
        XCTAssertTrue(app.buttons["Espelli l'acqua"].waitForExistence(timeout: 10))
    }
}
