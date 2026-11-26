import Foundation
import Testing
@testable import SbuBinder

struct AppTests {
    @Test func bundleIdentifierFollowsTheSbuScheme() {
        #expect(Bundle.main.bundleIdentifier == "dev.sbu.binder")
    }
}
