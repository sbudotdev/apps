import Testing
@testable import SbuBinder

struct LorcanaLineTests {
    @Test(arguments: [
        ("1/204 • EN • 1", "1/204|1", "en"),
        ("127/204 • IT • 5", "127/204|5", "it"),
        ("205/204 · DE · 5", "205/204|5", "de"),
        ("4a/204 • FR • 3", "4A/204|3", "fr"),
        ("24A/P2 • EN • 7", "24A/P2|7", "en"),
        ("21/P1 • EN • 1", "21/P1|1", "en"),
        ("01/D23 · EN · 1", "01/D23|1", "en"),
        ("1/DIS • EN • 4", "1/DIS|4", "en"),
        ("3/CC1 • EN • 6", "3/CC1|6", "en"),
        ("1 TFC • EN • 4/P1", "1TFC|4/P1", "en"),
        ("12/31 • IT • Q1", "12/31|Q1", "it"),
        ("8/RPH • EN • 14", "8/RPH|14", "en"),
    ])
    func readsEveryPrintedForm(text: String, key: String, language: String) {
        #expect(LorcanaLine.read(text) == LineReading(key: key, language: language))
    }

    @Test(arguments: [
        ("1/204 . EN . 1", "1/204|1"),
        ("1/204 EN 1", "1/204|1"),
        ("l/2O4 - IT - 3", "1/204|3"),
        ("12/204 • |T • 1", "12/204|1"),
        ("Matthew Robert Davies 32/204 • EN • 3", "32/204|3"),
        ("32 / 204 • EN • 3 Disney Lorcana ©Disney", "32/204|3"),
    ])
    func toleratesWhatOCRDoesToSmallPrint(text: String, key: String) {
        #expect(LorcanaLine.read(text)?.key == key)
    }

    @Test func readsAMisreadItalianAsItalian() {
        #expect(LorcanaLine.read("12/204 • |T • 1")?.language == "it")
        #expect(LorcanaLine.read("12/204 • lT • 1")?.language == "it")
    }

    @Test(arguments: ["EN • Q3", "Matthew Robert Davies", "Storyborn • Hero • Princess", ""])
    func ignoresTextThatIsNotALine(text: String) {
        #expect(LorcanaLine.read(text) == nil)
    }

    @Test func alternativesSwapOnlyWhatKeysCanContain() {
        let alternatives = LorcanaLine.alternatives(of: "1/DIS|4")
        #expect(alternatives.contains("1/D1S|4"))
        #expect(alternatives.contains("I/DIS|4"))
        #expect(!alternatives.contains("1/DIS|4"))
    }
}
