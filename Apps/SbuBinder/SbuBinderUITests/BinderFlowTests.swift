import XCTest

/// Drives the app like a person: the binder at first launch, a card read by the (demo) camera, its page, search.
final class BinderFlowTests: XCTestCase {
    static let shots = ProcessInfo.processInfo.environment["SBU_SHOTS_DIR"]

    override func setUp() {
        continueAfterFailure = false
    }

    @MainActor
    func testFirstLaunchOpensAnEmptyBinderReadyToScan() throws {
        let app = XCUIApplication.binder(.empty)
        XCTAssertTrue(app.element("scan").waitForExistence(timeout: 5))
        XCTAssertTrue(app.element("collectionMenu").label.contains("La mia collezione"), app.element("collectionMenu").label)
        try app.audit()
        shot(app, "1-first-launch")

        app.element("collectionMenu").tapWhenReady()
        app.buttons["Nuova collezione"].tapWhenReady()
        let name = app.alerts.textFields.firstMatch
        XCTAssertTrue(name.waitForExistence(timeout: 5))
        name.typeText("Doppioni")
        app.alerts.buttons["Crea"].tap()
        let menu = app.element("collectionMenu")
        XCTAssertTrue(menu.waitForExistence(timeout: 5))
        XCTAssertTrue(menu.label.contains("Doppioni"), menu.label)
        try app.audit()
    }

    @MainActor
    func testScanSavesACard() throws {
        let app = XCUIApplication.binder(.sample)
        XCTAssertTrue(app.element("card-1").waitForExistence(timeout: 5))
        try app.audit()
        shot(app, "2-binder")

        app.element("scan").tapWhenReady()
        XCTAssertTrue(app.element("demoRead").waitForExistence(timeout: 5))
        try app.audit()
        shot(app, "3-scanner")
        app.element("demoRead").tap()
        XCTAssertTrue(app.staticTexts["È questa?"].waitForExistence(timeout: 5))
        try app.audit()
        shot(app, "4-proposal")
        // The language read can be corrected before saving.
        app.element("proposalLanguage").tap()
        app.buttons["Inglese"].tapWhenReady()
        XCTAssertEqual(app.element("proposalLanguage").value as? String, "Inglese")
        app.element("save").tap()
        let count = app.element("sessionCount")
        XCTAssertTrue(count.waitForExistence(timeout: 5))
        XCTAssertTrue(count.label.contains("1"), count.label)
        XCTAssertTrue(app.element("undo").exists)
        XCTAssertTrue(app.descendants(matching: .any).matching(NSPredicate(format: "label CONTAINS 'Inglese'")).firstMatch.exists)
        try app.audit()
        shot(app, "5-saved")

        // Foil after the fact, then the session's list with the copy in it.
        let foil = app.element("lastFoil")
        XCTAssertEqual(foil.value as? String, "0")
        foil.tap()
        XCTAssertEqual(app.element("lastFoil").value as? String, "1")
        count.tap()
        let removeOne = app.buttons["Togli una copia di Ariel"]
        XCTAssertTrue(removeOne.waitForExistence(timeout: 5))
        try app.audit()
        shot(app, "5b-session")

        app.buttons["Chiudi"].tap()
        let card = app.element("card-1")
        XCTAssertTrue(card.waitForExistence(timeout: 5))
        card.tapWhenReady()
        XCTAssertTrue(app.element("inCollection").waitForExistence(timeout: 5))
        XCTAssertTrue(app.staticTexts["Ariel"].exists)
        XCTAssertTrue(app.element("languages").exists)
        // English opens, the language held most: the sample's foil copy plus the one just saved.
        XCTAssertEqual(app.element("stepper-foil").value as? String, "2")
        try app.audit()
        shot(app, "6-card")
    }

    @MainActor
    func testManualSearchAddsACard() throws {
        let app = XCUIApplication.binder(.sample)
        app.element("search").tapWhenReady()
        let field = app.searchFields.firstMatch
        XCTAssertTrue(field.waitForExistence(timeout: 5))
        field.tap()
        field.typeText("uncino\n")
        let add = app.buttons.matching(NSPredicate(format: "label BEGINSWITH 'Aggiungi una copia di Capitan Uncino'")).firstMatch
        XCTAssertTrue(add.waitForExistence(timeout: 5))
        add.tap()
        add.tap()
        XCTAssertEqual(add.value as? String, "2 copie")
        let remove = app.buttons.matching(NSPredicate(format: "label BEGINSWITH 'Togli una copia di Capitan Uncino'")).firstMatch
        XCTAssertTrue(remove.waitForExistence(timeout: 5))
        XCTAssertTrue(app.descendants(matching: .any).matching(NSPredicate(format: "label CONTAINS 'Nella collezione'")).firstMatch.exists)
        remove.tap()
        XCTAssertEqual(add.value as? String, "1 copia")
        shot(app, "7-search")
        try app.audit()
    }

    @MainActor
    func testASetShowsTheCardsMissing() throws {
        let app = XCUIApplication.binder(.sample)
        app.element("set-1").tapWhenReady()
        let filter = app.element("setFilter")
        XCTAssertTrue(filter.waitForExistence(timeout: 5))
        XCTAssertTrue(app.element("set-card-1").exists)
        try app.audit()
        shot(app, "8-set")

        app.buttons["Mancanti"].tap()
        XCTAssertFalse(app.element("set-card-1").exists, "Ariel is held: not missing")
        XCTAssertTrue(app.descendants(matching: .any).matching(NSPredicate(format: "label ENDSWITH ', manca'")).firstMatch.waitForExistence(timeout: 5))
        try app.audit()

        app.buttons["Possedute"].tap()
        app.element("set-card-1").tapWhenReady()
        XCTAssertTrue(app.element("inCollection").waitForExistence(timeout: 5))
    }

    @MainActor
    private func shot(_ app: XCUIApplication, _ name: String) {
        guard let dir = Self.shots else { return }
        try? app.screenshot().pngRepresentation.write(to: URL(fileURLWithPath: dir).appendingPathComponent("\(name).png"))
    }
}
