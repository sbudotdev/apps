#if DEBUG
import Foundation

extension SnapModel {
    /// A model on fakes and its own empty defaults, for previews and screenshots.
    /// - Parameter placed: Windows already placed today.
    static func fake(isTrusted: Bool = true, placed: Int = 0) -> SnapModel {
        let suite = "dev.sbu.snap.preview"
        UserDefaults.standard.removePersistentDomain(forName: suite)
        let mover = FakeWindowMover()
        mover.isTrusted = isTrusted
        let model = SnapModel(
            defaults: UserDefaults(suiteName: suite) ?? .standard, mover: mover, hotKeys: FakeHotKeys(),
            loginItem: FakeLoginItem(), preview: FakePreview(),
            displays: {
                [Display(frame: CGRect(x: 0, y: 0, width: 1920, height: 1080), visibleFrame: CGRect(x: 0, y: 25, width: 1920, height: 975))]
            })
        for index in 0..<placed {
            model.perform(index.isMultiple(of: 2) ? .leftHalf : .rightHalf)
        }
        model.refresh()
        return model
    }

    static var preview: SnapModel { fake(placed: 12) }
}
#endif
