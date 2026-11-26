import XCTest

/// Drives the app like a person: first collection, a card read by the (demo) camera, its page.
final class BinderFlowTests: XCTestCase {
    static let shots = ProcessInfo.processInfo.environment["SBU_SHOTS_DIR"]

    override func setUp() {
        continueAfterFailure = false
    }

    @MainActor
    func testFirstCollection() throws {
        let app = XCUIApplication.binder(.empty)
        XCTAssertTrue(app.element("createFirst").waitForExistence(timeout: 5))
        try app.audit()
        shot(app, "1-empty")
        app.element("createFirst").tapWhenReady()
        let name = app.alerts.textFields.firstMatch
        XCTAssertTrue(name.waitForExistence(timeout: 5))
        name.typeText("Doppioni")
        app.alerts.buttons["Crea"].tap()
        XCTAssertTrue(app.element("scan").waitForExistence(timeout: 5))
        try app.audit()
        shot(app, "2-new-collection")
    }

    @MainActor
    func testScanSavesACard() throws {
        let app = XCUIApplication.binder(.sample)
        let collection = app.element("collection-Raccoglitore blu")
        XCTAssertTrue(collection.waitForExistence(timeout: 5))
        collection.tapWhenReady()
        XCTAssertTrue(app.element("scan").waitForExistence(timeout: 5))
        shot(app, "3-collection")
        try app.audit()

        app.element("scan").tapWhenReady()
        XCTAssertTrue(app.element("demoRead").waitForExistence(timeout: 5))
        try app.audit()
        app.element("demoRead").tap()
        XCTAssertTrue(app.staticTexts["È questa?"].waitForExistence(timeout: 5))
        try app.audit()
        shot(app, "4-proposal")
        app.element("save").tap()
        let count = app.element("sessionCount")
        XCTAssertTrue(count.waitForExistence(timeout: 5))
        XCTAssertTrue(count.label.contains("1"), count.label)
        XCTAssertTrue(app.buttons["Annulla"].exists)
        try app.audit()
        shot(app, "5-saved")

        app.buttons["Chiudi"].tap()
        let entry = app.element("entry-1-normal-it")
        XCTAssertTrue(entry.waitForExistence(timeout: 5))
        for _ in 0..<4 where !entry.isHittable { app.swipeUp() }
        entry.tapWhenReady()
        _ = app.element("inCollection").waitForExistence(timeout: 5)
        shot(app, "6-card")
        XCTAssertTrue(app.element("inCollection").exists)
        XCTAssertTrue(app.staticTexts["Ariel"].exists)
        try app.audit()
        shot(app, "6-card")
    }

    @MainActor
    func testManualSearchAddsACard() throws {
        let app = XCUIApplication.binder(.sample)
        app.element("collection-Raccoglitore blu").tapWhenReady()
        XCTAssertTrue(app.element("search").waitForExistence(timeout: 5))
        app.element("search").tapWhenReady()
        let field = app.searchFields.firstMatch
        XCTAssertTrue(field.waitForExistence(timeout: 5))
        field.tap()
        field.typeText("uncino\n")
        let result = app.buttons.containing(NSPredicate(format: "label CONTAINS 'Capitan Uncino'")).firstMatch
        XCTAssertTrue(result.waitForExistence(timeout: 5))
        shot(app, "7-search")
        try app.audit()
    }

    @MainActor
    private func shot(_ app: XCUIApplication, _ name: String) {
        guard let dir = Self.shots else { return }
        try? app.screenshot().pngRepresentation.write(to: URL(fileURLWithPath: dir).appendingPathComponent("\(name).png"))
    }
}
