import XCTest

extension XCUIApplication {
    enum Store {
        /// Nothing saved.
        case empty
        /// The sample collection, and the demo camera.
        case sample
    }

    /// Launches in Italian on an in-memory store of its own.
    @MainActor
    static func binder(_ store: Store) -> XCUIApplication {
        let app = XCUIApplication()
        app.launchArguments += ["-AppleLanguages", "(it)", "-AppleLocale", "it_IT"]
        app.launchArguments += ["-UIPreferredContentSizeCategoryName", "UICTContentSizeCategoryL"]
        app.launchArguments += ["-hasSeenUnofficialNotice", "YES"]
        app.launchArguments += [store == .empty ? "-SBU_EMPTY_STORE" : "-FASTLANE_SNAPSHOT", "YES"]
        // So the prices of one test never reach the next.
        app.launchArguments += ["-rarityPrices", "{}", "-copiesToKeep", "1"]
        app.launch()
        return app
    }

    /// Contrast comes from the design tokens (checked by `Tools/sync_tokens.py`), Dynamic Type is checked
    /// by hand at AX5, as in the other apps; every other issue fails the test.
    @MainActor
    func audit(file: StaticString = #filePath, line: UInt = #line) throws {
        try performAccessibilityAudit(for: XCUIAccessibilityAuditType.all.subtracting([.contrast, .dynamicType])) { issue in
            // SbuKit's tracked uppercase cartiglio reads as clipped by a fraction of a point (as in Sbu Inventory).
            if issue.auditType == .textClipped, let label = issue.element?.label, label == label.uppercased() {
                return true
            }
            // Scrolled content half under a bar, reported without an element (as in Sbu Inventory).
            if issue.auditType == .textClipped, issue.element == nil {
                return true
            }
            XCTFail("\(issue.compactDescription): \(issue.element?.debugDescription ?? issue.detailedDescription)", file: file, line: line)
            return true
        }
    }

    func element(_ identifier: String) -> XCUIElement {
        descendants(matching: .any).matching(identifier: identifier).firstMatch
    }
}

extension XCUIElement {
    /// Taps once the element is on screen and can take the tap (as in Sbu Inventory).
    @MainActor
    func tapWhenReady(timeout: TimeInterval = 5, file: StaticString = #filePath, line: UInt = #line) {
        let ready = XCTNSPredicateExpectation(predicate: NSPredicate(format: "exists == true AND hittable == true"), object: self)
        XCTAssertEqual(XCTWaiter.wait(for: [ready], timeout: timeout), .completed, "\(self) never became tappable", file: file, line: line)
        tap()
    }
}
