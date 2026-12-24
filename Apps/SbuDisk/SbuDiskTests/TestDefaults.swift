import Foundation

/// A UserDefaults domain of one test, removed when the test ends.
nonisolated final class TestDefaults: Sendable {
    private let name = "SbuDiskTests-\(UUID().uuidString)"

    // ponytail: a fresh suite name is always valid.
    var store: UserDefaults { UserDefaults(suiteName: name)! }

    deinit {
        store.removePersistentDomain(forName: name)
    }
}
