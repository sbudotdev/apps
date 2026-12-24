import SwiftUI

@main
struct SbuDiskApp: App {
    var body: some Scene {
        Window("Sbu Disk", id: "main") {
            Text(verbatim: "Sbu Disk")
                .frame(width: 400, height: 300)
                #if DEBUG
                .onOpenURL { SandboxProbe.runIfRequested(on: $0) }
                .task { SandboxProbe.runPanelIfRequested() }
                #endif
        }
    }
}
