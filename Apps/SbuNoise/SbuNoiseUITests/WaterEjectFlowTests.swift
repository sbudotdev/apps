import XCTest

/// Opens Espelli l'acqua from the player's bar, starts and stops the tone, and audits each state,
/// at the default text size and at AX5. Each state is attached as a screenshot.
final class WaterEjectFlowTests: XCTestCase {
    @MainActor
    func testStartAndStopTheTone() throws {
        try run(contentSize: nil)
    }

    @MainActor
    func testStartAndStopTheToneAtAX5() throws {
        try run(contentSize: "UICTContentSizeCategoryAccessibilityXXXL")
    }

    @MainActor
    private func run(contentSize: String?) throws {
        let app = XCUIApplication()
        app.launchArguments = ["-AppleLanguages", "(it)", "-AppleLocale", "it_IT", "-lastCategory", "sounds"]
        if let contentSize { app.launchArguments += ["-UIPreferredContentSizeCategoryName", contentSize] }
        app.launchEnvironment["SBU_NOISE_FILE"] = "ui-\(UUID().uuidString).json"
        app.launch()
        let size = contentSize == nil ? "default" : "AX5"

        let open = app.buttons["Espelli l'acqua"]
        XCTAssertTrue(open.waitForExistence(timeout: 10))
        attach(app, "player-\(size)")
        open.tap()
        let start = app.buttons["Avvia"]
        XCTAssertTrue(start.waitForExistence(timeout: 10))
        XCTAssertTrue(app.descendants(matching: .any).matching(NSPredicate(format: "label CONTAINS '165 Hz'")).firstMatch.exists)
        attach(app, "eject-idle-\(size)")
        try app.auditAccessibility()

        if !start.isHittable { app.swipeUp() }
        start.tap()
        let stop = app.buttons["Ferma"]
        XCTAssertTrue(stop.waitForExistence(timeout: 10))
        XCTAssertTrue(app.descendants(matching: .any).matching(NSPredicate(format: "label CONTAINS 'alla fine del tono'")).firstMatch.exists)
        attach(app, "eject-playing-\(size)")
        try app.auditAccessibility()

        if !stop.isHittable { app.swipeUp() }
        stop.tap()
        XCTAssertTrue(app.buttons["Avvia"].waitForExistence(timeout: 10))
        app.buttons["Fine"].tap()
        XCTAssertTrue(open.waitForExistence(timeout: 10))
    }

    @MainActor
    private func attach(_ app: XCUIApplication, _ name: String) {
        let attachment = XCTAttachment(screenshot: app.screenshot())
        attachment.name = name
        attachment.lifetime = .keepAlways
        add(attachment)
    }
}
