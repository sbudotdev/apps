import Foundation
import Observation

/// The few settings, kept in UserDefaults.
@Observable
final class DiskSettings {
    private let defaults: UserDefaults

    /// Dot files and items the Finder hides, in the list. On by default: caches live there.
    var showsHidden: Bool {
        didSet { defaults.set(showsHidden, forKey: "showsHidden") }
    }

    var units: ByteUnits {
        didSet { defaults.set(units.rawValue, forKey: "units") }
    }

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        showsHidden = defaults.object(forKey: "showsHidden") as? Bool ?? true
        units = defaults.string(forKey: "units").flatMap(ByteUnits.init) ?? .decimal
    }
}
