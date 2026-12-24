import SbuKit
import SwiftUI

@main
struct SbuCleanApp: App {
    @State private var model = CleanModel()
    @State private var thumbnails = ThumbnailStore()

    var body: some Scene {
        Window("Sbu Clean", id: "main") {
            RootView()
                .environment(model)
                .environment(thumbnails)
                .environment(\.sbuAccent, .clean)
        }
        .defaultSize(width: 1040, height: 720)
        .commands {
            CommandGroup(replacing: .newItem) {
                Button("Aggiungi cartella…") { model.isChoosingFolder = true }
                    .keyboardShortcut("o")
                    .disabled(model.isScanning)
                Button("Aggiungi la libreria Foto") {
                    Task { await model.addLibrary() }
                }
                .disabled(model.isScanning || model.hasLibrarySource || model.libraryAccess == .denied)
                Divider()
                Button("Cerca i doppioni", action: model.startScan)
                    .keyboardShortcut("r")
                    .disabled(!model.canScan)
            }
        }

        Settings {
            SettingsView()
                .environment(model)
                .environment(\.sbuAccent, .clean)
        }
    }
}
