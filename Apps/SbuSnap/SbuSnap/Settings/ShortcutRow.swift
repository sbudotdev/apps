import SbuKit
import SwiftUI

/// One command in Settings: record its shortcut, clear it, or switch it off.
struct ShortcutRow: View {
    let command: SnapCommand

    @Environment(SnapModel.self) private var model
    @Environment(ShortcutRecorder.self) private var recorder

    private var shortcut: Shortcut? { model.shortcuts[command] }
    private var isRecording: Bool { recorder.command == command }

    /// What is wrong with this row's shortcut, in a sentence.
    private var issue: String? {
        switch recorder.issues[command] {
        case .needsModifier: String(localized: "Aggiungi Control, Opzione o Comando.")
        case let .clash(other): String(localized: "Questi tasti sono già di «\(other.fullTitle)».")
        case nil: model.refusedShortcuts.contains(command) ? String(localized: "Un'altra app usa già questi tasti.") : nil
        }
    }

    var body: some View {
        LabeledContent {
            HStack(spacing: SbuTheme.space2) {
                Button {
                    isRecording ? recorder.stop() : recorder.start(command, model: model)
                } label: {
                    recorderLabel
                        .frame(minWidth: SbuTheme.space12 + SbuTheme.space8)
                }
                .accessibilityLabel(Text("Scorciatoia di \(command.fullTitle)"))
                .accessibilityValue(isRecording ? Text("Premi i tasti") : Text(verbatim: shortcut?.symbols ?? String(localized: "Nessuna")))

                Button("Cancella la scorciatoia di \(command.fullTitle)", systemImage: "xmark.circle") {
                    recorder.clearIssue(of: command)
                    model.clearShortcut(of: command)
                }
                .labelStyle(.iconOnly)
                .buttonStyle(.borderless)
                .fontWeight(.medium)
                .disabled(shortcut == nil)

                Toggle("Attiva la scorciatoia di \(command.fullTitle)", isOn: isOn)
                    .labelsHidden()
                    .toggleStyle(.switch)
                    .controlSize(.small)
                    .disabled(shortcut == nil)
            }
        } label: {
            Text(command.title)
            if let issue {
                Label(issue, systemImage: "exclamationmark.triangle")
                    .font(SbuTheme.footnote)
                    .foregroundStyle(SbuTheme.danger)
            }
        }
    }

    @ViewBuilder private var recorderLabel: some View {
        if isRecording {
            Text("Premi i tasti")
        } else if let shortcut {
            Text(verbatim: shortcut.symbols)
                .font(.sbuCartiglio)
                .foregroundStyle(shortcut.isOn ? SbuTheme.ink : SbuTheme.inkMuted)
        } else {
            Text("Registra")
        }
    }

    /// The switch reads and writes one entry of the book, which has no property of its own to bind to.
    private var isOn: Binding<Bool> {
        Binding {
            shortcut?.isOn ?? false
        } set: {
            model.setShortcutOn($0, for: command)
        }
    }
}

// The previews stand on the fakes, which a release build does not carry.
#if DEBUG
#Preview("Light") {
    Form { ShortcutRow(command: .leftHalf) }
        .formStyle(.grouped)
        .environment(SnapModel.preview)
        .environment(ShortcutRecorder())
}

#Preview("Dark") {
    Form { ShortcutRow(command: .leftHalf) }
        .formStyle(.grouped)
        .environment(SnapModel.preview)
        .environment(ShortcutRecorder())
        .preferredColorScheme(.dark)
}
#endif
