import Foundation
import Testing
@testable import SbuRewind

struct AppTests {
    @Test func bundleIdentifierFollowsTheSbuScheme() {
        #expect(Bundle.main.bundleIdentifier == "dev.sbu.rewind")
    }
}
