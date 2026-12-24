import SbuKit
import SwiftUI

/// The menu bar panel: the windows placed today, every command with its shortcut, dragging on or off.
struct SnapPanel: View {
    @Environment(SnapModel.self) private var model
    @Environment(\.openSettings) private var openSettings

    var body: some View {
        @Bindable var model = model
        VStack(alignment: .leading, spacing: 0) {
            figureZone
                .padding(SbuTheme.space5)
                .frame(maxWidth: .infinity, alignment: .leading)
                .sbuPaper(grid: true)

            ScrollView {
                VStack(alignment: .leading, spacing: SbuTheme.space3) {
                    ForEach(CommandGroup.allCases) { group in
                        VStack(alignment: .leading, spacing: SbuTheme.space1) {
                            Text(group.title)
                                .font(SbuTheme.caption)
                                .foregroundStyle(SbuTheme.inkMuted)
                                .padding(.horizontal, SbuTheme.space2)
                                .accessibilityAddTraits(.isHeader)
                            ForEach(group.commands) { CommandRow(command: $0) }
                        }
                    }
                }
                .padding(.horizontal, SbuTheme.space3)
                .padding(.vertical, SbuTheme.space3)
            }
            .frame(height: 300)
            .disabled(!model.isTrusted)

            Divider()
            VStack(alignment: .leading, spacing: SbuTheme.space3) {
                Toggle("Trascina ai bordi", isOn: $model.edges.isOn)
                    .toggleStyle(SbuToggleStyle())
                if let app = model.frontApp {
                    Button(model.isFrontAppIgnored ? "Non ignorare più \(app.name)" : "Ignora \(app.name)",
                           action: model.toggleIgnoreFrontApp)
                }
                HStack {
                    Button("Impostazioni…") {
                        // A menu bar app is not active: without this Settings opens behind the other windows.
                        NSApp.activate()
                        openSettings()
                    }
                    .keyboardShortcut(",")
                    Spacer()
                    Button("Esci") { NSApp.terminate(nil) }
                        .keyboardShortcut("q")
                }
            }
            .buttonStyle(.borderless)
            .padding(SbuTheme.space5)
        }
        .frame(width: 340)
        .background(SbuTheme.paper)
        .tint(SbuTheme.ink)
        .onAppear(perform: model.refresh)
    }

    @ViewBuilder private var figureZone: some View {
        if model.isTrusted {
            let count = model.countToday()
            // The notice takes the place of the line under the figure, so the panel never changes height.
            SbuFigure(
                value: count.formatted(),
                fullStop: count > 0 ? .set : .waiting,
                context: model.foundNoWindow
                    ? Text("Nessuna finestra davanti").foregroundStyle(SbuTheme.ink)
                    : Text(count == 1 ? "finestra sistemata oggi" : "finestre sistemate oggi"))
        } else {
            SbuEmpty(sentence: "Per spostare le finestre delle altre app serve Accessibilità.") {
                Button("Consenti", action: model.requestAccess)
                    .buttonStyle(.borderedProminent)
                    .tint(SbuTheme.ink)
            }
        }
    }
}

// The previews stand on the fakes, which a release build does not carry.
#if DEBUG
#Preview("Light") {
    SnapPanel()
        .environment(SnapModel.preview)
        .environment(\.sbuAccent, .authenticator)
}

#Preview("Dark") {
    SnapPanel()
        .environment(SnapModel.preview)
        .environment(\.sbuAccent, .authenticator)
        .preferredColorScheme(.dark)
}
#endif
