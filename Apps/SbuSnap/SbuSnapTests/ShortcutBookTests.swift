import Foundation
import Testing
@testable import SbuSnap

struct ShortcutBookTests {
    @Test func `every command has a default and no two defaults are the same keys`() {
        let book = ShortcutBook()
        for command in SnapCommand.allCases {
            let shortcut = book[command]
            #expect(shortcut != nil, "\(command)")
            #expect(shortcut?.isOn == true)
            #expect(shortcut?.modifiers.canBeGlobal == true)
            if let shortcut {
                #expect(book.clash(of: shortcut, for: command) == nil, "\(command)")
            }
        }
    }

    @Test(arguments: [
        (SnapCommand.leftHalf, "⌃⌥←"), (.topLeft, "⌃⌥U"), (.centerThird, "⌃⌥F"), (.rightTwoThirds, "⌃⌥T"),
        (.bottomRightSixth, "⌃⌥6"), (.maximize, "⌃⌥↩"), (.center, "⌃⌥C"), (.restore, "⌃⌥⌫"),
        (.nextDisplay, "⌃⌥⌘→"), (.previousDisplay, "⌃⌥⌘←"),
    ])
    func `defaults are on the layout people know`(command: SnapCommand, symbols: String) {
        #expect(ShortcutBook()[command]?.symbols == symbols)
    }

    @Test func `a shortcut another command has is refused and nothing changes`() {
        var book = ShortcutBook()
        let before = book
        let taken = Shortcut(keyCode: 124, modifiers: [.control, .option], key: "→")
        #expect(book.set(taken, for: .leftHalf) == .rightHalf)
        #expect(book == before)
    }

    @Test func `a clash counts even when the other shortcut is switched off`() {
        var book = ShortcutBook()
        book.setOn(false, for: .rightHalf)
        #expect(book.set(Shortcut(keyCode: 124, modifiers: [.control, .option], key: "→"), for: .leftHalf) == .rightHalf)
    }

    @Test func `the same keys with other modifiers are free`() {
        var book = ShortcutBook()
        let free = Shortcut(keyCode: 124, modifiers: [.control, .option, .shift], key: "→")
        #expect(book.set(free, for: .leftHalf) == nil)
        #expect(book[.leftHalf] == free)
    }

    @Test func `a command can take its own shortcut again`() {
        var book = ShortcutBook()
        #expect(book.set(Shortcut(keyCode: 123, modifiers: [.control, .option], key: "←"), for: .leftHalf) == nil)
    }

    @Test func `a cleared shortcut frees its keys`() {
        var book = ShortcutBook()
        book.clear(.rightHalf)
        #expect(book[.rightHalf] == nil)
        #expect(book.set(Shortcut(keyCode: 124, modifiers: [.control, .option], key: "→"), for: .leftHalf) == nil)
    }

    @Test func `a shortcut switched off keeps its keys and does not answer`() {
        var book = ShortcutBook()
        book.setOn(false, for: .maximize)
        #expect(book[.maximize]?.symbols == "⌃⌥↩")
        #expect(book.active[.maximize] == nil)
        #expect(book.active.count == SnapCommand.allCases.count - 1)
    }

    @Test func `the book survives encoding`() throws {
        var book = ShortcutBook()
        book.clear(.center)
        book.setOn(false, for: .restore)
        let data = try JSONEncoder().encode(book)
        #expect(try JSONDecoder().decode(ShortcutBook.self, from: data) == book)
    }

    @Test(arguments: [
        (ShortcutModifiers.shift, false), ([], false), (.control, true), ([.shift, .command], true), (.option, true),
    ] as [(ShortcutModifiers, Bool)])
    func `a global shortcut needs Control, Option or Command`(modifiers: ShortcutModifiers, expected: Bool) {
        #expect(modifiers.canBeGlobal == expected)
    }

    @Test func `modifiers are written in the system's order`() {
        #expect(ShortcutModifiers([.command, .shift, .option, .control]).symbols == "⌃⌥⇧⌘")
    }
}
