import SbuKit
import SwiftUI

/// The strip at the bottom: what was put aside, how much it is, and the way to the Trash.
/// Items dropped here are collected.
struct CollectorStrip: View {
    @Environment(DiskModel.self) private var model
    let map: DiskMap
    @Binding var showsCollector: Bool
    @State private var isConfirming = false
    @State private var isTargeted = false

    private var count: Int { map.collector.items.count }

    var body: some View {
        HStack(spacing: SbuTheme.space3) {
            Image(systemName: "tray.and.arrow.down")
                .fontWeight(.medium)
                .foregroundStyle(SbuTheme.inkMuted)
                .accessibilityHidden(true)
            if count == 0 {
                Text("Trascina qui quello che vuoi togliere, o premi ⌘⌫. Niente si tocca finché non lo sposti nel Cestino.")
                    .foregroundStyle(SbuTheme.inkMuted)
                    .lineLimit(2)
            } else {
                Text("\(count) elementi da parte · \(map.settings.units.string(map.collector.totalSize))")
                    .monospacedDigit()
                    .foregroundStyle(SbuTheme.ink)
            }
            Spacer(minLength: SbuTheme.space2)
            if count > 0 {
                Button("Apri") { showsCollector = true }
                Button("Sposta nel Cestino", role: .destructive) { isConfirming = true }
                    .foregroundStyle(SbuTheme.danger)
                    .disabled(map.isTrashing)
            }
        }
        .font(SbuTheme.body)
        .padding(.horizontal, SbuTheme.space4)
        .frame(minHeight: SbuTheme.controlRoundSm)
        .background(isTargeted ? SbuTheme.surfaceSunken : SbuTheme.surfaceRaised)
        .dropDestination(for: String.self) { payloads, _ in
            let paths = payloads.compactMap(Self.path)
            paths.forEach(map.collect)
            return !paths.isEmpty
        } isTargeted: { isTargeted = $0 }
        .confirmationDialog(Self.question(for: map), isPresented: $isConfirming, titleVisibility: .visible) {
            Button("Sposta nel Cestino", role: .destructive, action: moveToTrash)
        } message: {
            Text("Li ritrovi nel Cestino finché non lo svuoti.")
        }
    }

    private func moveToTrash() {
        Task {
            await model.moveToTrash()
            // Something stayed behind: the sheet says what and why.
            if !map.collector.items.isEmpty { showsCollector = true }
        }
    }

    static func question(for map: DiskMap) -> LocalizedStringKey {
        "Spostare nel Cestino \(map.collector.items.count) elementi, \(map.settings.units.string(map.collector.totalSize))?"
    }

    /// What a dragged item carries: the ids from a child of the current folder down.
    static func payload(for path: [UInt32]) -> String {
        prefix + path.map(String.init).joined(separator: "/")
    }

    static func path(from payload: String) -> [UInt32]? {
        guard payload.hasPrefix(prefix) else { return nil }
        let ids = payload.dropFirst(prefix.count).split(separator: "/").compactMap { UInt32($0) }
        return ids.isEmpty ? nil : ids
    }

    private static let prefix = "sbudisk:"
}

#Preview("Light") {
    CollectorStrip(map: .preview(collected: true), showsCollector: .constant(false))
        .environment(DiskModel.preview())
        .environment(DiskSettings())
}

#Preview("Dark") {
    CollectorStrip(map: .preview(collected: true), showsCollector: .constant(false))
        .environment(DiskModel.preview())
        .environment(DiskSettings())
        .preferredColorScheme(.dark)
}
