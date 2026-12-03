import Foundation
import Testing
@testable import SbuIntruso

struct AppTests {
    @Test func bundleIdentifierFollowsTheSbuScheme() {
        #expect(Bundle.main.bundleIdentifier == "dev.sbu.intruso")
    }
}
