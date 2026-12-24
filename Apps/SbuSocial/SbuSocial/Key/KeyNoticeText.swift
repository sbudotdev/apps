import SbuKit
import SwiftUI

/// The sentence of a scan that did not work, under the button that started it.
struct KeyNoticeText: View {
    let notice: KeyNotice?

    var body: some View {
        if let notice {
            Text(notice.sentence)
                .font(SbuTheme.footnote)
                .foregroundStyle(SbuTheme.inkMuted)
        }
    }
}

#Preview("Light") {
    KeyNoticeText(notice: .notYourKey)
        .padding()
}

#Preview("Dark") {
    KeyNoticeText(notice: .unstableTag)
        .padding()
        .preferredColorScheme(.dark)
}
