import AppKit
import SwiftUI

/// The menu bar: everything the map does with the pointer, from the keyboard too.
struct DiskCommands: Commands {
    let model: DiskModel

    var body: some Commands {
        CommandGroup(replacing: .newItem) {
            Button("Analizza una cartella…", action: model.analyzeFolder)
                .keyboardShortcut("o")
        }
        CommandMenu("Mappa") {
            Button("Cartella superiore") { model.map?.goUp() }
                .keyboardShortcut(.upArrow, modifiers: .command)
                .disabled((model.map?.chain.count ?? 0) < 2)
            Button("Apri", action: enterSelection)
                .keyboardShortcut(.downArrow, modifiers: .command)
                .disabled(model.map?.selection == nil)
            Divider()
            Button("Anteprima") { model.map?.previewSelection() }
                .keyboardShortcut("y")
                .disabled(model.map?.selection == nil)
            Button("Mostra nel Finder", action: revealSelection)
                .keyboardShortcut("r", modifiers: [.command, .shift])
                .disabled(model.map?.selection == nil)
            Divider()
            Button("Metti da parte") { model.map?.collectSelection() }
                .keyboardShortcut(.delete, modifiers: .command)
                .disabled(model.map?.canCollectSelection != true)
            Divider()
            Button("Analizza di nuovo", action: model.analyzeAgain)
                .keyboardShortcut("r")
                .disabled(model.map == nil)
        }
    }

    private func enterSelection() {
        guard let map = model.map, let selection = map.selection else { return }
        map.enter([selection])
    }

    private func revealSelection() {
        guard let map = model.map, let url = map.selection.flatMap({ map.url(of: [$0]) }) else { return }
        NSWorkspace.shared.activateFileViewerSelecting([url])
    }
}
