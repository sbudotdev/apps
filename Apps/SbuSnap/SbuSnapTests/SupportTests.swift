import CoreGraphics
import Foundation
import Testing
@testable import SbuSnap

struct SupportTests {
    @Test(arguments: [
        (UInt16(123), nil as String?, "←" as String?), (36, "\r", "↩"), (51, "\u{7F}", "⌫"), (49, " ", "␣"),
        (0, "a", "A"), (18, "1", "1"), (41, "ò", "Ò"), (122, "\u{F704}", "F1"),
        (200, nil, nil), (200, "\u{F7FF}", nil), (200, "", nil),
    ])
    func `a key shows its symbol or its letter`(keyCode: UInt16, characters: String?, expected: String?) {
        #expect(ShortcutKey.label(keyCode: keyCode, characters: characters) == expected)
    }

    @Test func `flipping turns AppKit's coordinates into Accessibility's and back`() {
        // A display above the main one (1080 high): AppKit has it at y 1080, Accessibility at y -1440.
        let appKit = CGRect(x: 0, y: 1080, width: 2560, height: 1440)
        let accessibility = appKit.flipped(mainDisplayHeight: 1080)
        #expect(accessibility == CGRect(x: 0, y: -1440, width: 2560, height: 1440))
        #expect(accessibility.flipped(mainDisplayHeight: 1080) == appKit)
        #expect(CGRect(x: 0, y: 0, width: 1920, height: 1080).flipped(mainDisplayHeight: 1080).origin == .zero)
    }

    @Test func `every command is in one group, once`() {
        let listed = CommandGroup.allCases.flatMap(\.commands)
        #expect(listed.count == SnapCommand.allCases.count)
        #expect(Set(listed) == Set(SnapCommand.allCases))
    }

    @Test func `no two commands have the same full name`() {
        #expect(Set(SnapCommand.allCases.map(\.fullTitle)).count == SnapCommand.allCases.count)
    }

    @Test(arguments: FontLicense.allCases)
    func `the whole licence of each typeface is in the app`(license: FontLicense) {
        #expect(license.text.contains("SIL OPEN FONT LICENSE"))
        #expect(license.text.contains("Copyright"))
    }

    @Test(arguments: [
        (1920.0, 1080.0, false), (2560, 1440, false), (2560, 1080, true), (3440, 1440, true), (5120, 1440, true), (1080, 1920, false),
    ])
    func `ultra-wide starts at 21 to 9`(width: Double, height: Double, expected: Bool) {
        let frame = CGRect(x: 0, y: 0, width: width, height: height)
        #expect(Display(frame: frame, visibleFrame: frame).isUltraWide == expected)
    }
}
