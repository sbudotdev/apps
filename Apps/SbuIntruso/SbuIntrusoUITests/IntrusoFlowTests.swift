import XCTest

/// Plays a word round and a question round, writes a custom category and changes the deck language,
/// running the accessibility audit on each screen. Runs in Italian, from an empty install.
final class IntrusoFlowTests: XCTestCase {
    override func setUp() {
        continueAfterFailure = false
    }

    /// Contrast is left out as in the other apps: colors come from tokens with checked ratios.
    /// Dynamic Type too, as in Sbu Meds and Sbu Fuel: system section headers and footers are capped
    /// below the largest sizes, as in Settings.
    private static let exclusions: XCUIAccessibilityAuditType = [.contrast, .dynamicType]

    @MainActor
    private func launch() -> XCUIApplication {
        let app = XCUIApplication()
        app.launchArguments += ["-AppleLanguages", "(it)", "-AppleLocale", "it_IT", "-resetForUITests", "-firstPlayerIsImpostor"]
        app.launch()
        return app
    }

    @MainActor
    private func audit(_ app: XCUIApplication) throws {
        try app.performAccessibilityAudit(for: XCUIAccessibilityAuditType.all.subtracting(Self.exclusions)) { issue in
            let label = issue.element?.label ?? ""
            // SbuKit's uppercase cartiglio is tracked, and the audit reads the last letter's tracking as clipped.
            if issue.auditType == .textClipped, label.hasPrefix("SBU · ") {
                return true
            }
            // An issue the audit cannot point to is the system's own (keyboard, glass toolbar), as in Sbu Meds.
            if issue.element == nil {
                return true
            }
            XCTFail("\(issue.compactDescription): \(issue.element?.debugDescription ?? "no element")")
            return true
        }
    }

    @MainActor
    private func addPlayers(_ names: [String], to app: XCUIApplication) {
        let field = app.textFields["newPlayer"]
        XCTAssertTrue(field.waitForExistence(timeout: 5))
        field.tap()
        for name in names { field.typeText(name + "\n") }
    }

    /// Scrolls the preparation list until the element is on screen: rows below the fold are not loaded.
    @MainActor
    private func reveal(_ element: XCUIElement, in app: XCUIApplication) -> XCUIElement {
        for _ in 0..<8 where !(element.exists && element.isHittable) { app.swipeUp() }
        return element
    }

    /// Each player holds the card to see their role, then passes the phone.
    @MainActor
    private func passThePhone(players: Int, in app: XCUIApplication) throws {
        for index in 0..<players {
            let hold = app.buttons["hold"]
            XCTAssertTrue(hold.waitForExistence(timeout: 5))
            XCTAssertFalse(app.buttons["pass"].isEnabled, "the phone passes only after the role was seen")
            hold.press(forDuration: 0.5)
            XCTAssertTrue(app.buttons["pass"].wait(for: \.isEnabled, toEqual: true, timeout: 2))
            if index == 0 { try audit(app) }
            app.buttons["pass"].tap()
        }
    }

    @MainActor
    func testWordRound() throws {
        let app = launch()
        XCTAssertTrue(app.staticTexts["Aggiungi i giocatori per iniziare."].waitForExistence(timeout: 5))
        try audit(app)

        addPlayers(["Anna", "Bea"], to: app)
        XCTAssertFalse(reveal(app.buttons["deal"], in: app).isEnabled, "three players at least")
        addPlayers(["Carlo"], to: app)
        XCTAssertTrue(reveal(app.buttons["deal"], in: app).isEnabled)
        reveal(app.buttons["deal"], in: app).tap()

        try passThePhone(players: 3, in: app)

        XCTAssertTrue(app.staticTexts.containing(NSPredicate(format: "label CONTAINS 'estratto a caso'")).firstMatch.waitForExistence(timeout: 5)
            || app.otherElements.containing(NSPredicate(format: "label CONTAINS 'estratto a caso'")).firstMatch.exists)
        try audit(app)
        app.buttons["vote"].tap()

        XCTAssertFalse(app.buttons["reveal"].isEnabled)
        try audit(app)
        app.buttons["Anna"].tap()
        app.buttons["reveal"].tap()

        // Anna is the impostor (-firstPlayerIsImpostor): caught, she gets one guess.
        XCTAssertTrue(app.buttons["guessWrong"].waitForExistence(timeout: 2))
        try audit(app)
        app.buttons["guessWrong"].tap()
        // The group won: the Closure, then the reveal.
        XCTAssertTrue(app.staticTexts["L'intruso è stato scoperto: vince il gruppo."].waitForExistence(timeout: 5))
        XCTAssertTrue(app.buttons["newRound"].waitForExistence(timeout: 5))
        try audit(app)

        app.buttons["newRound"].tap()
        XCTAssertTrue(app.buttons["hold"].waitForExistence(timeout: 5), "same players, new round")
        app.buttons["exit"].tap()
        app.alerts["Uscire dal round?"].buttons["Esci"].tap()
        XCTAssertTrue(app.textFields["newPlayer"].waitForExistence(timeout: 5))
        XCTAssertTrue(reveal(app.buttons["deal"], in: app).exists, "back to the preparation")
    }

    @MainActor
    func testQuestionRound() throws {
        let app = launch()
        addPlayers(["Anna", "Bea", "Carlo"], to: app)
        reveal(app.buttons["Domanda"], in: app).tap()
        XCTAssertFalse(app.buttons["categories"].exists, "no categories in question mode")
        reveal(app.buttons["deal"], in: app).tap()
        try passThePhone(players: 3, in: app)
        app.buttons["vote"].tap()
        app.buttons["Bea"].tap()
        app.buttons["reveal"].tap()
        XCTAssertFalse(app.buttons["guessWrong"].waitForExistence(timeout: 1), "no guess in question mode")
        XCTAssertTrue(app.staticTexts["Il gruppo ha accusato Bea: vince l'intruso."].waitForExistence(timeout: 5), "Anna is the impostor")
        // The Closure covers the screen for two seconds when the group wins.
        XCTAssertTrue(app.staticTexts.matching(NSPredicate(format: "label BEGINSWITH 'Tutti: '")).firstMatch.waitForExistence(timeout: 5))
        try audit(app)
        app.buttons["end"].tap()
        XCTAssertTrue(app.textFields["newPlayer"].waitForExistence(timeout: 5))
        XCTAssertTrue(reveal(app.buttons["deal"], in: app).exists, "back to the preparation")
    }

    @MainActor
    func testCustomCategory() throws {
        let app = launch()
        reveal(app.buttons["categories"], in: app).tap()
        XCTAssertTrue(app.navigationBars["Categorie"].waitForExistence(timeout: 5))
        try audit(app)
        let newCategory = app.buttons["newCategory"]
        for _ in 0..<10 where !newCategory.isHittable { app.swipeUp() }
        newCategory.tap()

        let save = app.buttons["saveCategory"]
        XCTAssertTrue(save.waitForExistence(timeout: 5))
        XCTAssertFalse(save.isEnabled)
        app.textFields["categoryName"].tap()
        app.textFields["categoryName"].typeText("Ufficio")
        for index in 0..<10 {
            let field = app.textFields["word\(index)"]
            if !field.isHittable { app.swipeUp() }
            field.tap()
            field.typeText("parola \(index)")
        }
        try audit(app)
        XCTAssertTrue(save.isEnabled)
        save.tap()

        XCTAssertTrue(app.switches["Ufficio"].waitForExistence(timeout: 5) || app.staticTexts["Ufficio"].waitForExistence(timeout: 1))
    }

    @MainActor
    func testDeckLanguage() throws {
        let app = launch()
        app.buttons["Impostazioni"].tap()
        let picker = app.buttons["deckLanguage"]
        XCTAssertTrue(picker.waitForExistence(timeout: 5))
        try audit(app)
        picker.tap()
        app.buttons["Inglese"].tap()
        XCTAssertTrue(app.buttons.matching(NSPredicate(format: "identifier == 'deckLanguage' AND label CONTAINS 'Inglese'")).firstMatch.waitForExistence(timeout: 2))
    }
}
