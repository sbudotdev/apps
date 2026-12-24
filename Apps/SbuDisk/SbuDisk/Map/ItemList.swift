import AppKit
import SbuKit
import SwiftUI

/// The contents of the current folder, largest first. Everything the map does is here too, from the
/// keyboard: Return or a double click opens, Space previews, Command-Delete puts aside.
struct ItemList: View {
    @Bindable var map: DiskMap

    var body: some View {
        List(map.items, selection: $map.selection) { node in
            ItemRow(
                node: node,
                size: map.settings.units.string(map.size(of: node)),
                share: map.share(of: node)
            )
            .listRowBackground(map.hoveredChild == node.id ? SbuTheme.surfaceSunken : nil)
            .draggable(CollectorStrip.payload(for: [node.id]))
        }
        .contextMenu(forSelectionType: UInt32.self) { ids in
            if let id = ids.first {
                if map.current.children.first(where: { $0.id == id })?.canBeEntered == true {
                    Button("Apri") { map.enter([id]) }
                }
                Button("Anteprima") {
                    map.selection = id
                    map.previewSelection()
                }
                Button("Mostra nel Finder") { reveal(id) }
                if map.canCollect([id]) {
                    Divider()
                    Button("Metti da parte") { map.collect([id]) }
                }
            }
        } primaryAction: { ids in
            if let id = ids.first { map.enter([id]) }
        }
        .onKeyPress(.space) {
            map.previewSelection()
            return .handled
        }
        .scrollContentBackground(.hidden)
        .background(SbuTheme.paper)
        .accessibilityLabel("Contenuto di \(map.current.name)")
    }

    private func reveal(_ id: UInt32) {
        guard let url = map.url(of: [id]) else { return }
        NSWorkspace.shared.activateFileViewerSelecting([url])
    }
}

#Preview("Light") {
    ItemList(map: .preview())
        .environment(DiskModel.preview())
        .environment(DiskSettings())
}

#Preview("Dark") {
    ItemList(map: .preview())
        .environment(DiskModel.preview())
        .environment(DiskSettings())
        .preferredColorScheme(.dark)
}
