import SbuKit
import SwiftUI

/// "da 2 h 14 min": how long the Shield has been locked, counted by the minute.
struct KeyLockedSince: View {
    let since: Date

    var body: some View {
        TimelineView(.periodic(from: since, by: 60)) { context in
            let minutes = Int(context.date.timeIntervalSince(since)) / 60
            Group {
                if minutes < 1 {
                    Text("da meno di un minuto")
                } else {
                    Text("da \(Duration.seconds(minutes * 60), format: .units(allowed: [.days, .hours, .minutes], width: .abbreviated))")
                }
            }
            .font(SbuTheme.footnote)
            .foregroundStyle(SbuTheme.inkMuted)
        }
    }
}

#Preview("Light") {
    KeyLockedSince(since: .now.addingTimeInterval(-8040))
        .padding()
}

#Preview("Dark") {
    KeyLockedSince(since: .now)
        .padding()
        .preferredColorScheme(.dark)
}
