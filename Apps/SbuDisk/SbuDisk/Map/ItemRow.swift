import SbuKit
import SwiftUI

/// One row of the list: what it is, its name, its share of the folder, its size.
struct ItemRow: View {
    let node: DiskNode
    let size: String
    let share: Double

    var body: some View {
        HStack(spacing: SbuTheme.space2) {
            Image(systemName: Self.symbol(for: node.kind))
                .fontWeight(.medium)
                .foregroundStyle(SbuTheme.inkMuted)
                .frame(width: SbuTheme.space5)
                .accessibilityHidden(true)
            Text(verbatim: node.name)
                .lineLimit(1)
                .truncationMode(.middle)
            Spacer(minLength: SbuTheme.space2)
            if node.kind == .unreadable {
                Text("Non leggibile")
                    .foregroundStyle(SbuTheme.inkMuted)
            } else {
                Text(verbatim: ByteUnits.percent(share))
                    .foregroundStyle(SbuTheme.inkMuted)
                Text(verbatim: size)
                    .frame(minWidth: 72, alignment: .trailing)
            }
        }
        .font(SbuTheme.body)
        .monospacedDigit()
        .accessibilityElement(children: .combine)
    }

    static func symbol(for kind: DiskNode.Kind) -> String {
        switch kind {
        case .file: "doc"
        case .folder: "folder"
        case .package: "shippingbox"
        case .unreadable: "lock"
        case .symbolicLink: "arrow.up.right.square"
        case .hiddenSpace: "questionmark.square.dashed"
        }
    }
}

#Preview("Light") {
    ItemRow(node: FakeTree.home().children[0], size: "72,9 GB", share: 0.43)
        .padding()
}

#Preview("Dark") {
    ItemRow(node: FakeTree.home().children[0], size: "72,9 GB", share: 0.43)
        .padding()
        .preferredColorScheme(.dark)
}
