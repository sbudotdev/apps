import SbuKit
import SwiftUI

/// One command in the panel: its name, its shortcut, and a click that runs it on the window in front.
struct CommandRow: View {
    let command: SnapCommand

    @Environment(SnapModel.self) private var model
    @State private var isHovered = false

    private var shortcut: String? {
        model.shortcuts.active[command]?.symbols
    }

    var body: some View {
        Button {
            model.perform(command)
        } label: {
            HStack(spacing: SbuTheme.space3) {
                Text(command.title)
                    .font(SbuTheme.body)
                    .foregroundStyle(SbuTheme.ink)
                Spacer(minLength: SbuTheme.space2)
                if let shortcut {
                    Text(verbatim: shortcut)
                        .font(.sbuCartiglio)
                        .foregroundStyle(SbuTheme.inkMuted)
                }
            }
            .padding(.horizontal, SbuTheme.space2)
            .frame(maxWidth: .infinity, minHeight: SbuTheme.controlRoundXs, alignment: .leading)
            .contentShape(.rect)
        }
        .buttonStyle(CommandRowStyle(isHovered: isHovered))
        .onHover { isHovered = $0 }
        .accessibilityLabel(Text(verbatim: command.fullTitle))
        .accessibilityValue(Text(verbatim: shortcut ?? ""))
    }
}

// The previews stand on the fakes, which a release build does not carry.
#if DEBUG
#Preview("Light") {
    CommandRow(command: .leftHalf)
        .environment(SnapModel.preview)
        .padding()
}

#Preview("Dark") {
    CommandRow(command: .leftHalf)
        .environment(SnapModel.preview)
        .padding()
        .preferredColorScheme(.dark)
}
#endif
