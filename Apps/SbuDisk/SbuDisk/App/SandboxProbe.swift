#if DEBUG
import AppKit

/// `open -a SbuDisk.app <folder> --args -SbuDiskProbe YES` scans the folder the system handed to the
/// sandbox and writes what it could read to `probe.txt` in the app's temporary folder, then quits.
/// `-SbuDiskProbeTrash <name>` also moves that child of the folder to the Trash. It answers the
/// README's question: can a sandboxed build read a whole volume the user picked?
enum SandboxProbe {
    @discardableResult
    static func runIfRequested(on url: URL) -> Bool {
        guard UserDefaults.standard.bool(forKey: "SbuDiskProbe") || pickedInPanel else { return false }
        Task {
            var lines: [String] = ["url \(url.path(percentEncoded: false))", "sandbox \(ProcessInfo.processInfo.environment["APP_SANDBOX_CONTAINER_ID"] ?? "off")"]
            // Child by child, so the file says where a system prompt stopped the walk.
            let skip = Set((UserDefaults.standard.string(forKey: "SbuDiskProbeSkip") ?? "").split(separator: ",").map(String.init))
            let file = URL(filePath: NSTemporaryDirectory()).appending(path: "probe.txt")
            var children = (try? FileManager.default.contentsOfDirectory(at: url, includingPropertiesForKeys: nil)) ?? []
            if let only = UserDefaults.standard.string(forKey: "SbuDiskProbeOnly") {
                children = only.split(separator: ",").map { url.appending(path: String($0)) }
            }
            lines.append("children \(children.count)")
            for child in children where !skip.contains(child.lastPathComponent) {
                try? (lines + ["reading \(child.lastPathComponent)"]).joined(separator: "\n").write(to: file, atomically: true, encoding: .utf8)
                let started = ContinuousClock.now
                do {
                    let result = try await FTSScanner().scan(child) { _ in }
                    lines.append("  \(child.lastPathComponent): items \(result.itemCount) bytes \(result.root.size) unreadable \(result.unreadableCount) in \(ContinuousClock.now - started)")
                    lines += unreadable(in: result.root, path: "").prefix(12).map { "    unreadable \($0)" }
                } catch {
                    lines.append("  \(child.lastPathComponent): error \(error)")
                }
            }
            if let name = UserDefaults.standard.string(forKey: "SbuDiskProbeTrash") {
                do {
                    try SystemTrasher().trash(url.appending(path: name))
                    lines.append("trashed \(name)")
                } catch {
                    lines.append("trash failed \(error.localizedDescription)")
                }
            }
            try? lines.joined(separator: "\n").write(to: file, atomically: true, encoding: .utf8)
            NSApp.terminate(nil)
        }
        return true
    }

    private static var pickedInPanel = false

    /// `-SbuDiskProbePanel <folder>` asks for the folder in the open panel instead: the real way in.
    static func runPanelIfRequested() {
        guard let path = UserDefaults.standard.string(forKey: "SbuDiskProbePanel") else { return }
        let panel = NSOpenPanel()
        panel.canChooseDirectories = true
        panel.canChooseFiles = false
        panel.directoryURL = URL(filePath: path, directoryHint: .isDirectory)
        panel.begin { response in
            guard response == .OK, let url = panel.url else { return NSApp.terminate(nil) }
            pickedInPanel = true
            runIfRequested(on: url)
        }
    }

    private static func unreadable(in node: DiskNode, path: String) -> [String] {
        let here = path + "/" + node.name
        return (node.kind == .unreadable ? [here] : []) + node.children.flatMap { unreadable(in: $0, path: here) }
    }
}
#endif
