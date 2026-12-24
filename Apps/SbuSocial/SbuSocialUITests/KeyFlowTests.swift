import XCTest

/// The Chiave from the first pairing to the last emergency unlock, with the fake reader in place of
/// the NFC sheet. `TEST_RUNNER_SBU_LANG=en` runs it in English; `TEST_RUNNER_SBU_SHOTS_DIR` saves a
/// screenshot of every state there.
final class KeyFlowTests: XCTestCase {
    private static let exclusions: XCUIAccessibilityAuditType = [.contrast]
    private static let english = [
        "Blocco": "Block", "Abbina una chiave": "Pair a key", "Cambia chiave": "Change key",
        "Chiudi a chiave": "Lock with key", "Chiuso a chiave": "Locked with key", "Apri con la chiave": "Open with key",
        "Chiudi senza chiave": "Lock without key", "Usa uno sblocco di emergenza": "Use an emergency unlock",
        "Sblocca": "Unlock", "Sblocchi di emergenza": "Emergency unlocks", "Schermo attivo": "Shield on", "Cambia le app": "Change apps", "Inizia un focus": "Start a focus",
        "Modalità post": "Post mode", "Togli la chiave": "Remove key", "Non è la tua chiave.": "This is not your key.",
        "Questo tag cambia a ogni lettura: usane un altro.": "This tag changes at every reading: use another one.",
        "Senza chiave e senza sblocchi, elimina Sbu Social: lo Schermo si toglie.": "With no key and no unlocks left, delete Sbu Social: the Shield comes off.",
    ]

    private let environment = ProcessInfo.processInfo.environment
    private var isEnglish: Bool { environment["SBU_LANG"] == "en" }

    private func word(_ italian: String) -> String {
        isEnglish ? Self.english[italian] ?? italian : italian
    }

    @MainActor
    func testTheKeyLocksAndOnlyTheKeyOrAnEmergencyUnlockOpens() throws {
        let app = XCUIApplication()
        app.launchArguments += ["-AppleLanguages", isEnglish ? "(en)" : "(it)", "-AppleLocale", isEnglish ? "en_US" : "it_IT",
                                "-SBU_DEMO", "YES", "-SBU_FAKE_KEY", "01,02,01,01,01,02,01"]
        app.launch()
        app.tabBars.buttons[word("Blocco")].tap()
        let keyRow = app.buttons["key-row"]
        XCTAssertTrue(keyRow.waitForExistence(timeout: 5), "With apps chosen, Blocco offers the Chiave")
        XCTAssertFalse(app.buttons[word("Chiudi a chiave")].exists, "Nothing to lock with before pairing")
        try check(app, "01-blocco-nessuna-chiave")

        // Pair: a tag that answers differently is refused, the same tag twice becomes the key.
        keyRow.tap()
        let pair = app.buttons[word("Abbina una chiave")]
        XCTAssertTrue(pair.waitForExistence(timeout: 5))
        XCTAssertFalse(app.buttons[word("Chiudi senza chiave")].exists)
        try check(app, "02-chiave-nessuna")
        pair.tap()
        XCTAssertTrue(app.staticTexts[word("Questo tag cambia a ogni lettura: usane un altro.")].waitForExistence(timeout: 5))
        try check(app, "03-chiave-tag-instabile")
        pair.tap()
        XCTAssertTrue(app.buttons[word("Cambia chiave")].waitForExistence(timeout: 5))
        XCTAssertTrue(emergencyLeft(app, is: 5), "A new key has five emergency unlocks")
        XCTAssertFalse(app.buttons[word("Usa uno sblocco di emergenza")].exists, "Nothing to open while unlocked")
        try check(app, "04-chiave-abbinata")

        // Lock with the tag: the Closure once, then only the way to open.
        back(app)
        let lock = app.buttons[word("Chiudi a chiave")]
        XCTAssertTrue(lock.waitForExistence(timeout: 5))
        try check(app, "05-blocco-chiave-abbinata")
        lock.tap()
        shoot("06-chiusura")
        let open = app.buttons[word("Apri con la chiave")]
        XCTAssertTrue(open.waitForExistence(timeout: 5))
        XCTAssertTrue(app.staticTexts.matching(NSPredicate(format: "label BEGINSWITH %@", word("Chiuso a chiave"))).firstMatch.waitForExistence(timeout: 5))
        for hidden in ["Schermo attivo", "Cambia le app", "Modalità post", "Inizia un focus", "Chiudi a chiave"] {
            XCTAssertFalse(app.switches[word(hidden)].exists || app.buttons[word(hidden)].exists, "\(hidden) is not shown while locked")
        }
        sleep(3) // the Closure leaves
        try check(app, "07-blocco-chiuso")

        // A wrong tag says so and changes nothing; the key opens.
        open.tap()
        XCTAssertTrue(app.staticTexts[word("Non è la tua chiave.")].waitForExistence(timeout: 5))
        XCTAssertTrue(open.exists)
        try check(app, "08-blocco-non-e-la-chiave")
        open.tap()
        XCTAssertTrue(app.switches[word("Schermo attivo")].waitForExistence(timeout: 5), "The usual card is back")

        // Lock without the tag, after the confirmation; then the emergency unlocks, down to none.
        for left in stride(from: 4, through: 0, by: -1) {
            keyRow.tap()
            app.buttons[word("Chiudi senza chiave")].tap()
            XCTAssertTrue(app.buttons[word("Chiudi a chiave")].waitForExistence(timeout: 5))
            if left == 4 { shoot("09-conferma-chiudi-senza-chiave") }
            app.buttons[word("Chiudi a chiave")].tap()
            XCTAssertTrue(open.waitForExistence(timeout: 5), "Back in Blocco, locked")

            keyRow.tap()
            let emergency = app.buttons[word("Usa uno sblocco di emergenza")]
            XCTAssertTrue(emergency.waitForExistence(timeout: 5))
            XCTAssertFalse(app.buttons[word("Togli la chiave")].exists || app.buttons[word("Cambia chiave")].exists, "The key cannot change while locked")
            if left == 4 { try check(app, "10-chiave-chiuso") }
            emergency.tap()
            XCTAssertTrue(app.buttons[word("Sblocca")].waitForExistence(timeout: 5))
            if left == 4 { shoot("11-conferma-sblocco-di-emergenza") }
            app.buttons[word("Sblocca")].tap()
            XCTAssertTrue(app.buttons[word("Cambia chiave")].waitForExistence(timeout: 5))
            XCTAssertTrue(emergencyLeft(app, is: left), "\(left) emergency unlocks left")
            if left == 4 { try check(app, "12-chiave-dopo-uno-sblocco") }
            back(app)
        }

        // None left: locked, the screen says plainly that deleting the app lifts the Shield.
        keyRow.tap()
        app.buttons[word("Chiudi senza chiave")].tap()
        app.buttons[word("Chiudi a chiave")].tap()
        XCTAssertTrue(open.waitForExistence(timeout: 5))
        keyRow.tap()
        XCTAssertTrue(app.staticTexts[word("Senza chiave e senza sblocchi, elimina Sbu Social: lo Schermo si toglie.")].waitForExistence(timeout: 5))
        XCTAssertFalse(app.buttons[word("Usa uno sblocco di emergenza")].exists, "No dead button with none left")
        try check(app, "13-chiave-senza-sblocchi")
    }

    /// The row reads as one element, "Sblocchi di emergenza, 5", or as two texts, depending on the system.
    @MainActor
    private func emergencyLeft(_ app: XCUIApplication, is count: Int) -> Bool {
        let row = NSPredicate(format: "label CONTAINS %@ AND (label CONTAINS %@ OR value CONTAINS %@)", word("Sblocchi di emergenza"), "\(count)", "\(count)")
        return app.staticTexts["\(count)"].exists || app.descendants(matching: .any).matching(row).firstMatch.exists
    }

    @MainActor
    private func back(_ app: XCUIApplication) {
        app.navigationBars.buttons.firstMatch.tap()
    }

    @MainActor
    private func check(_ app: XCUIApplication, _ name: String) throws {
        shoot(name)
        let tabBarTop = app.tabBars.firstMatch.frame.minY
        try app.performAccessibilityAudit(for: XCUIAccessibilityAuditType.all.subtracting(Self.exclusions)) { issue in
            let label = issue.element?.label ?? ""
            // As in FlowTests: rows that grow under the floating tab bar, the cartiglio and the figure.
            if [.dynamicType, .textClipped].contains(issue.auditType), let frame = issue.element?.frame, frame.maxY > tabBarTop - 120 {
                return true
            }
            if [.dynamicType, .textClipped].contains(issue.auditType), label.hasPrefix("SBU · ") { return true }
            if issue.auditType == .dynamicType, !label.isEmpty, label.allSatisfy(\.isNumber) { return true }
            XCTFail("\(name): \(issue.compactDescription): \(issue.element?.debugDescription ?? "no element")")
            return true
        }
    }

    @MainActor
    private func shoot(_ name: String) {
        guard let folder = environment["SBU_SHOTS_DIR"] else { return }
        try? XCUIScreen.main.screenshot().pngRepresentation.write(to: URL(filePath: folder).appending(path: "\(name).png"))
    }
}
