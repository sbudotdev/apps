import DeviceActivity
import Foundation
import ManagedSettings

/// Runs when a Screen Time schedule starts or ends, and brings the Shield to what the settings say:
/// Modalità post's return, the end of a focus session or of the limit's day.
final class MonitorExtension: DeviceActivityMonitor {
    private let defaults = UserDefaults(suiteName: "group.dev.sbu.social") ?? .standard
    private let store = ManagedSettingsStore(named: ShieldSettings.storeName)

    override func intervalDidStart(for activity: DeviceActivityName) {
        super.intervalDidStart(for: activity)
        var settings = ShieldSettings.load(from: defaults)
        switch activity {
        case PostMode.activity:
            settings.postModeEnd = nil
            DeviceActivityCenter().stopMonitoring([activity])
        default:
            break
        }
        commit(settings)
    }

    override func intervalDidEnd(for activity: DeviceActivityName) {
        super.intervalDidEnd(for: activity)
        var settings = ShieldSettings.load(from: defaults)
        switch activity {
        case ShieldSettings.focusActivity:
            settings.focusEnd = nil
        case ShieldSettings.limitActivity:
            settings.limitDay = nil
        default:
            break
        }
        commit(settings)
    }

    private func commit(_ settings: ShieldSettings) {
        settings.save(to: defaults)
        settings.apply(to: store)
    }
}
