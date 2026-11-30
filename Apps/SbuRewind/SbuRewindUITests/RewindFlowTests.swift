import XCTest

/// Plays the solo game, a party of two and the daily game with a fake microphone that imitates perfectly,
/// running the accessibility audit on each screen. Runs in Italian, from an empty install.
final class RewindFlowTests: XCTestCase {
    override func setUp() {
        continueAfterFailure = false
    }

    /// Contrast is left out as in the other apps: colors come from tokens with checked ratios.
    private static let exclusions: XCUIAccessibilityAuditType = [.contrast]
    private static let toolbarButtons: Set<String> = ["Esci", "Fine", "Inizia", "Impostazioni", "Indietro", "Back"]

    @MainActor
    private func launch() -> XCUIApplication {
        let app = XCUIApplication()
        app.launchArguments += ["-AppleLanguages", "(it)", "-AppleLocale", "it_IT", "-resetForUITests", "-fakeMicrophone"]
        app.launch()
        return app
    }

    @MainActor
    private func audit(_ app: XCUIApplication) throws {
        try app.performAccessibilityAudit(for: XCUIAccessibilityAuditType.all.subtracting(Self.exclusions)) { issue in
            let label = issue.element?.label ?? ""
            // The cartiglio (Plex Mono, capped by the system) and the score, sized on the grid (ADR-0015).
            if [.dynamicType, .textClipped].contains(issue.auditType), label.hasPrefix("SBU · ") || label.hasSuffix("punti") || (!label.isEmpty && label.allSatisfy(\.isNumber)) {
                return true
            }
            // System toolbar buttons: their text size is the bar's, as in the other apps.
            if issue.auditType == .dynamicType, Self.toolbarButtons.contains(label) {
                return true
            }
            XCTFail("\(issue.compactDescription): \(issue.element?.debugDescription ?? "no element")")
            return true
        }
    }

    @MainActor
    private func recordAndConfirm(_ app: XCUIApplication) {
        let confirm = app.buttons["confirm"]
        XCTAssertTrue(app.buttons["record"].waitForExistence(timeout: 10))
        app.buttons["record"].tap()
        XCTAssertTrue(confirm.wait(for: \.isEnabled, toEqual: true, timeout: 10))
        confirm.tap()
    }

    @MainActor
    func testSoloGame() throws {
        let app = launch()
        XCTAssertTrue(app.staticTexts["Registra una frase, imitala al contrario e scopri quanto ti avvicini."].waitForExistence(timeout: 5))
        try audit(app)

        app.buttons["Partita"].tap()
        XCTAssertTrue(app.navigationBars["Giocatori"].waitForExistence(timeout: 2))
        try audit(app)
        app.buttons["Inizia"].tap()

        XCTAssertTrue(app.buttons["listen"].waitForExistence(timeout: 10))
        try audit(app)
        recordAndConfirm(app)

        // The fake microphone says the phrase backwards perfectly.
        XCTAssertTrue(app.otherElements["100 punti"].waitForExistence(timeout: 10))
        try audit(app)

        app.buttons["Esci"].tap()
        app.alerts["Uscire dalla partita?"].buttons["Esci"].tap()
        XCTAssertTrue(app.otherElements["100 punti"].waitForExistence(timeout: 5), "the Record on Gioca")
    }

    @MainActor
    func testPartyOfTwo() throws {
        let app = launch()
        app.buttons["Partita"].tap()
        let first = app.textFields["Giocatore 1"]
        XCTAssertTrue(first.waitForExistence(timeout: 2))
        first.tap()
        first.typeText("Anna")
        app.buttons["Aggiungi giocatore"].tap()
        app.textFields["Giocatore 2"].tap()
        app.textFields["Giocatore 2"].typeText("Bruno")
        app.buttons["Inizia"].tap()

        for (voice, imitator) in [("Anna", "Bruno"), ("Bruno", "Anna")] {
            XCTAssertTrue(app.staticTexts["\(voice), fai da Voce"].waitForExistence(timeout: 5))
            app.buttons["Frase a caso"].tap()
            XCTAssertTrue(app.staticTexts["phrase"].exists)
            try audit(app)
            app.buttons["record"].tap()
            XCTAssertTrue(app.buttons["next"].wait(for: \.isEnabled, toEqual: true, timeout: 10))
            app.buttons["next"].tap()

            XCTAssertTrue(app.otherElements.matching(NSPredicate(format: "value == %@", "Passa il telefono a \(imitator)")).firstMatch.waitForExistence(timeout: 10))
            try audit(app)
            recordAndConfirm(app)
            XCTAssertTrue(app.otherElements["100 punti"].waitForExistence(timeout: 10))
            app.buttons["next"].tap()
        }

        XCTAssertTrue(app.buttons["newMatch"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.otherElements["100 punti"].exists)
        try audit(app)
        app.buttons["newMatch"].tap()
        XCTAssertTrue(app.buttons["Partita del giorno"].waitForExistence(timeout: 5))
    }

    @MainActor
    func testDailyGameCountsOnce() throws {
        let app = launch()
        app.buttons["Partita del giorno"].tap()
        recordAndConfirm(app)
        XCTAssertTrue(app.buttons["Condividi il risultato"].waitForExistence(timeout: 10))
        app.buttons["next"].tap()
        app.buttons["newMatch"].tap()

        XCTAssertTrue(app.staticTexts["Partita del giorno: 100"].waitForExistence(timeout: 5))
        XCTAssertFalse(app.buttons["Partita del giorno"].exists)
    }

    @MainActor
    func testSettingsShowTheRecordAndTheLanguage() throws {
        let app = launch()
        app.buttons["Impostazioni"].tap()
        XCTAssertTrue(app.buttons["Lingua delle frasi"].waitForExistence(timeout: 5) || app.staticTexts["Lingua delle frasi"].exists)
        XCTAssertTrue(app.buttons["Azzera il record"].exists)
    }
}
