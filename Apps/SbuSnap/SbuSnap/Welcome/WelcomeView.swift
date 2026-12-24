import SbuKit
import SwiftUI

/// The first launch: what the app does and the one permission it needs.
struct WelcomeView: View {
    static let windowID = "welcome"

    @Environment(SnapModel.self) private var model
    @Environment(\.dismissWindow) private var dismissWindow

    var body: some View {
        @Bindable var model = model
        VStack(alignment: .leading, spacing: SbuTheme.space5) {
            SbuScreenTitle(verbatim: "Sbu Snap", cartiglio: String(localized: "Sbu · Snap · Benvenuto"))
            Text("Metti una finestra a metà, a un terzo o a un quarto dello schermo con un tasto, o trascinandola al bordo.")
                .font(SbuTheme.body)
                .foregroundStyle(SbuTheme.inkMuted)
                .fixedSize(horizontal: false, vertical: true)

            SbuEmpty(sentence: "Per spostare le finestre delle altre app serve Accessibilità.") {
                HStack {
                    Button("Consenti", action: model.requestAccess)
                        .keyboardShortcut(.defaultAction)
                    Button("Più tardi", action: close)
                        .keyboardShortcut(.cancelAction)
                        .buttonStyle(.bordered)
                }
                .buttonStyle(.borderedProminent)
                .tint(SbuTheme.ink)
            }

            Text("Sbu Snap legge solo la posizione e la misura della finestra davanti. Nessun altro permesso.")
                .font(SbuTheme.footnote)
                .foregroundStyle(SbuTheme.inkMuted)
                .fixedSize(horizontal: false, vertical: true)
            Toggle("Apri al login", isOn: $model.opensAtLogin)
                .toggleStyle(SbuToggleStyle())
        }
        .padding(SbuTheme.space6)
        .frame(width: 480)
        .sbuPaper(grid: true)
        .tint(SbuTheme.ink)
        .onAppear {
            // A menu bar app is never active at launch: without this the window opens behind the others.
            NSApp.activate()
        }
        .onChange(of: model.isTrusted) {
            if model.isTrusted { close() }
        }
    }

    private func close() {
        dismissWindow(id: Self.windowID)
    }
}

// The previews stand on the fakes, which a release build does not carry.
#if DEBUG
#Preview("Light") {
    WelcomeView()
        .environment(SnapModel.preview)
}

#Preview("Dark") {
    WelcomeView()
        .environment(SnapModel.preview)
        .preferredColorScheme(.dark)
}
#endif
