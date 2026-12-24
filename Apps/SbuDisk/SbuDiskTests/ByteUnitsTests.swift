import Foundation
import Testing
@testable import SbuDisk

struct ByteUnitsTests {
    @Test(arguments: [
        (ByteUnits.decimal, Int64(1_500_000_000), "it_IT", "1,5 GB"), (.decimal, 1_500_000_000, "en_US", "1.5 GB"),
        (.binary, 1_610_612_736, "it_IT", "1,5 GB"), (.decimal, 0, "it_IT", "0 byte"), (.decimal, 12_400_000, "en_US", "12.4 MB"),
    ])
    func sizesFollowTheUnitsAndTheLanguage(units: ByteUnits, bytes: Int64, locale: String, expected: String) {
        #expect(units.string(bytes, locale: Locale(identifier: locale)).replacing("\u{a0}", with: " ") == expected)
    }

    @Test(arguments: [(ByteUnits.decimal, Int64(182_900_000_000), 182), (.binary, 182_900_000_000, 170), (.decimal, 999_999_999, 0), (.decimal, -5, 0)])
    func theFigureRoundsDown(units: ByteUnits, bytes: Int64, expected: Int) {
        #expect(units.gigabytes(bytes) == expected)
    }

    @Test(arguments: [(0.43, "43%"), (0.077, "7,7%"), (0.0004, "0%"), (0.0, "0%"), (0.0996, "10%"), (1.0, "100%"), (0.002, "0,2%")])
    func sharesKeepOneDecimalOnlyWhenSmall(share: Double, expected: String) {
        #expect(ByteUnits.percent(share, locale: Locale(identifier: "it_IT")).replacing("\u{a0}", with: "") == expected)
    }
}
