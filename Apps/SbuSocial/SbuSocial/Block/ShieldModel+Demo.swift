import FamilyControls
import Foundation

extension ShieldModel {
    /// Screenshots and UI tests: three made-up apps to shield and a fake reader, in a store of
    /// their own that starts empty at every launch.
    static func demo() -> ShieldModel {
        let suite = "dev.sbu.social.demo.shield"
        let defaults = UserDefaults(suiteName: suite) ?? .standard
        defaults.removePersistentDomain(forName: suite)
        // Screen Time gives no tokens in the simulator: three made-up ones stand for three apps.
        let apps = #"{"applicationTokens":[{"data":"AAAA"},{"data":"AAAB"},{"data":"AAAC"}],"categoryTokens":[],"untokenizedApplicationIdentifiers":[],"untokenizedCategoryIdentifiers":[],"untokenizedWebDomainIdentifiers":[],"webDomainTokens":[],"includeEntireCategory":false}"#
        var settings = ShieldSettings()
        settings.selection = (try? JSONDecoder().decode(FamilyActivitySelection.self, from: Data(apps.utf8))) ?? settings.selection
        settings.save(to: defaults)
        var reader = FakeKeyReader(tags: [Data([1])])
        #if DEBUG
        reader = FakeKeyReader.launched ?? reader
        #endif
        return ShieldModel(defaults: defaults, reader: reader, isDemo: true)
    }

    /// For previews: a key paired and the Shield locked two hours ago.
    static var previewLocked: ShieldModel {
        let defaults = UserDefaults(suiteName: "preview-locked")!
        var settings = ShieldSettings()
        let salt = KeyLock.makeSalt()
        _ = KeyLock.setKey(hash: Data(), salt: salt, in: &settings)
        _ = KeyLock.lock(&settings, now: .now.addingTimeInterval(-8040))
        settings.save(to: defaults)
        return ShieldModel(defaults: defaults, reader: FakeKeyReader(tags: []))
    }
}
