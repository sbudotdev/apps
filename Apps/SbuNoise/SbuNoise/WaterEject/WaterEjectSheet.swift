import AVFAudio
import SbuKit
import SwiftUI

/// Espelli l'acqua: a low tone for half a minute through the speaker, counted down by the figure,
/// with Avvia and Ferma. Opened from the drop in the player's bar; closing it stops the tone.
struct WaterEjectSheet: View {
    @State private var eject: WaterEjectModel
    @State private var isClosing = false
    @State private var isInHeadphones = Self.headphonesConnected
    @Environment(\.dismiss) private var dismiss

    init(player: PlayerModel) {
        _eject = State(initialValue: .live(player: player))
    }

    init(eject: WaterEjectModel) {
        _eject = State(initialValue: eject)
    }

    var body: some View {
        NavigationStack {
            // Scrolls only when it does not fit, as at the accessibility sizes.
            ViewThatFits(in: .vertical) {
                content
                ScrollView { content }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
            .sbuPaper(grid: true)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Fine") { dismiss() }
                }
            }
        }
        .onChange(of: eject.state) { _, state in
            if state == .finished { isClosing = true }
        }
        .onReceive(NotificationCenter.default.publisher(for: AVAudioSession.routeChangeNotification).receive(on: RunLoop.main)) { _ in
            isInHeadphones = Self.headphonesConnected
        }
        .onDisappear(perform: eject.stop)
    }

    private var content: some View {
        VStack(alignment: .leading, spacing: SbuTheme.space4) {
            SbuScreenTitle("Espelli l'acqua", cartiglio: String(localized: "Sbu · Rumore · Acqua"))
                .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 0)
            TimelineView(.periodic(from: .now, by: 0.25)) { context in
                figure(at: context.date)
            }
            .sbuClosure($isClosing, word: "Finito")
            Spacer(minLength: 0)
            Text("Metti l'iPhone con l'altoparlante verso il basso e alza il volume. Il tono aiuta a spingere fuori l'acqua dalla griglia dell'altoparlante; non asciuga il telefono.")
                .font(SbuTheme.body)
                .foregroundStyle(SbuTheme.inkMuted)
                .fixedSize(horizontal: false, vertical: true)
            if isInHeadphones {
                Label("Scollega le cuffie: il tono deve uscire dall'altoparlante.", systemImage: "headphones")
                    .font(SbuTheme.body)
                    .foregroundStyle(SbuTheme.ink)
                    .fixedSize(horizontal: false, vertical: true)
            }
            SystemVolumeSlider()
                .frame(height: 44)
                .accessibilityLabel("Volume")
            if eject.isPlaying {
                SbuButton("Ferma", kind: .secondary, action: eject.stop)
            } else {
                SbuButton("Avvia", action: eject.start)
            }
        }
        .padding(.horizontal, SbuTheme.space4)
        .padding(.bottom, SbuTheme.space6)
    }

    private func figure(at date: Date) -> some View {
        let seconds: Int
        let context: Text
        if case .playing(let until) = eject.state {
            seconds = WaterEject.secondsLeft(until: until, at: date)
            context = Text("secondi alla fine del tono")
        } else {
            seconds = Int(WaterEject.duration / .seconds(1))
            context = Text("secondi di tono a 165 Hz")
        }
        return SbuFigure(value: seconds.formatted(), fullStop: .waiting, context: context)
            .frame(maxWidth: .infinity, alignment: .leading)
    }

    /// The tone is for the speaker: in headphones it does nothing for the water.
    private static var headphonesConnected: Bool {
        MixSpace.hearsFrontAndBack(on: AVAudioSession.sharedInstance().currentRoute.outputs.map(\.portType))
    }
}

#Preview("Light") {
    Color.clear.sheet(isPresented: .constant(true)) {
        WaterEjectSheet(eject: WaterEjectModel(play: {}, silence: {}))
    }
    .environment(\.sbuAccent, .noise)
}

#Preview("Dark") {
    Color.clear.sheet(isPresented: .constant(true)) {
        WaterEjectSheet(eject: WaterEjectModel(play: {}, silence: {}))
    }
    .environment(\.sbuAccent, .noise)
    .preferredColorScheme(.dark)
}
