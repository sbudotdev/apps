import SbuKit
import SwiftUI

/// One collected item: name, the folder it is in, size, and 'Rimetti'.
struct CollectedRow: View {
    let item: Collector.Item
    let size: String
    let putBack: () -> Void

    var body: some View {
        HStack(spacing: SbuTheme.space3) {
            VStack(alignment: .leading, spacing: SbuTheme.space1) {
                Text(verbatim: item.name)
                    .lineLimit(1)
                    .truncationMode(.middle)
                Text(verbatim: item.folder)
                    .font(SbuTheme.footnote)
                    .foregroundStyle(SbuTheme.inkMuted)
                    .lineLimit(1)
                    .truncationMode(.head)
                if let failure = item.failure {
                    Label { Text(verbatim: failure) } icon: { Image(systemName: "exclamationmark.triangle") }
                        .font(SbuTheme.footnote)
                        .foregroundStyle(SbuTheme.warning)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            Spacer(minLength: SbuTheme.space2)
            Text(verbatim: size)
                .monospacedDigit()
            Button("Rimetti", action: putBack)
        }
        .font(SbuTheme.body)
        .padding(.vertical, SbuTheme.space1)
    }
}

#Preview("Light") {
    CollectedRow(item: DiskMap.preview(collected: true).collector.items[0], size: "21 GB") {}
        .padding()
}

#Preview("Dark") {
    CollectedRow(item: DiskMap.preview(collected: true).collector.items[0], size: "21 GB") {}
        .padding()
        .preferredColorScheme(.dark)
}
