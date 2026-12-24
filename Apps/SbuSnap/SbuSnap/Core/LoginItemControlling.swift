/// Opening the app at login. The system keeps the setting, so it survives a relaunch by itself.
protocol LoginItemControlling: AnyObject {
    var isEnabled: Bool { get }
    func setEnabled(_ isEnabled: Bool) throws
}
