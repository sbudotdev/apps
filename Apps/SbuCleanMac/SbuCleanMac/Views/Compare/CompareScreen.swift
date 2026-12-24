import QuickLook
import SbuKit
import SwiftUI

/// Two photos of one group face to face, with the same zoom and position.
///
/// The left one stays, the right one walks the rest of the group with the arrows. M marks the
/// selected photo, L locks it, the space bar opens Quick Look.
struct CompareScreen: View {
    let groupID: String

    @Environment(CleanModel.self) private var model
    @Environment(\.dismiss) private var dismiss
    @State private var leftID: String?
    @State private var rightIndex = 0
    @State private var side = CompareSide.right
    @State private var zoom = ZoomState()
    @State private var previewURL: URL?

    /// The group as it is now: it can shrink while the screen is open.
    private var members: [PhotoItem] {
        (model.group(containing: groupID)?.members ?? []).compactMap { model.items[$0] }
    }

    var body: some View {
        let members = members
        let left = members.first { $0.id == leftID } ?? members.first
        let others = members.filter { $0.id != left?.id }
        let right = others.isEmpty ? nil : others[min(rightIndex, others.count - 1)]
        let selected = side == .left ? left : right

        VStack(spacing: SbuTheme.space3) {
            if let left, let right {
                HStack(alignment: .top, spacing: SbuTheme.space4) {
                    ComparePane(item: left, isSelected: side == .left, zoom: $zoom) { side = .left }
                    ComparePane(item: right, isSelected: side == .right, zoom: $zoom) { side = .right }
                }
                controls(position: min(rightIndex, others.count - 1), count: others.count, right: right)
                if let refusal = model.refusal {
                    Label(refusal == .locked ? "Questa foto è bloccata: sbloccala per segnarla." : "Una foto del gruppo resta sempre: togli prima il segno a un'altra.", systemImage: "info.circle")
                        .font(SbuTheme.footnote)
                        .foregroundStyle(SbuTheme.ink)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
            } else {
                Text("Questo gruppo non c'è più.")
                    .font(SbuTheme.body)
                    .foregroundStyle(SbuTheme.inkMuted)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
        }
        .padding(SbuTheme.space4)
        .background(SbuTheme.paper)
        .navigationTitle("Confronto")
        .quickLookPreview($previewURL)
        .toolbar {
            ToolbarItemGroup {
                Button("Segna o togli il segno", systemImage: "checkmark.square") {
                    if let selected {
                        model.toggleMark(selected.id)
                    }
                }
                .keyboardShortcut("m", modifiers: [])
                Button("Blocca o sblocca", systemImage: "lock") {
                    if let selected {
                        model.setLocked(!model.isLocked(selected.id), selected.id)
                    }
                }
                .keyboardShortcut("l", modifiers: [])
                Button("Anteprima", systemImage: "eye") {
                    previewURL = selected?.fileURL
                }
                .keyboardShortcut(.space, modifiers: [])
                .disabled(selected?.fileURL == nil)
            }
        }
        .labelStyle(.titleAndIcon)
        .onChange(of: members.count) {
            model.refusal = nil
        }
    }

    private func controls(position: Int, count: Int, right: PhotoItem) -> some View {
        HStack(spacing: SbuTheme.space3) {
            Button("Precedente", systemImage: "chevron.left") { rightIndex = max(position - 1, 0) }
                .keyboardShortcut(.leftArrow, modifiers: [])
                .disabled(position == 0)
            Text("\(position + 1) di \(count)")
                .font(SbuTheme.body)
                .foregroundStyle(SbuTheme.inkMuted)
                .monospacedDigit()
            Button("Successiva", systemImage: "chevron.right") { rightIndex = min(position + 1, count - 1) }
                .keyboardShortcut(.rightArrow, modifiers: [])
                .disabled(position >= count - 1)
            Button("Metti a sinistra") {
                leftID = right.id
                rightIndex = 0
            }
            .help("Tieni questa foto a sinistra e confronta le altre con lei")
            Spacer(minLength: SbuTheme.space4)
            Slider(value: Binding { zoom.scale } set: { zoom.setScale($0) }, in: ZoomState.range) {
                Text("Zoom")
            } minimumValueLabel: {
                Image(systemName: "minus.magnifyingglass").accessibilityHidden(true)
            } maximumValueLabel: {
                Image(systemName: "plus.magnifyingglass").accessibilityHidden(true)
            }
            .labelsHidden()
            .frame(width: SbuTheme.gridCell * 9)
            .accessibilityValue(Text(Double(zoom.scale), format: .percent.precision(.fractionLength(0))))
            Button("Adatta") { zoom = ZoomState() }
                .disabled(zoom == ZoomState())
        }
    }
}

#Preview("Light") {
    NavigationStack {
        CompareScreen(groupID: "")
    }
    .environment(CleanModel.preview)
    .environment(ThumbnailStore(library: PreviewLibrary()))
    .frame(width: 980, height: 640)
}

#Preview("Dark") {
    NavigationStack {
        CompareScreen(groupID: "")
    }
    .environment(CleanModel.preview)
    .environment(ThumbnailStore(library: PreviewLibrary()))
    .frame(width: 980, height: 640)
    .preferredColorScheme(.dark)
}
