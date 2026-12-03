import SbuKit
import SwiftUI

/// Preparazione: players, mode, categories, impostors, hint and timer. The figure is the number of players.
struct PreparationView: View {
    @Bindable var store: GameStore
    @State private var newName = ""
    @State private var problem: LocalizedStringKey?
    @State private var isNamingGroup = false
    @State private var groupName = ""
    @FocusState private var isAddingPlayer: Bool

    private var settings: RoundSettings { store.state.settings }
    private var playerCount: Int { store.state.players.count }

    private var cartiglio: String {
        ["Sbu", "Intruso", Date.now.formatted(.dateTime.weekday(.abbreviated).day().month(.abbreviated))].joined(separator: " · ")
    }

    var body: some View {
        List {
            Section {
                VStack(alignment: .leading, spacing: SbuTheme.space5) {
                    SbuScreenTitle(verbatim: "Intruso", cartiglio: cartiglio)
                    if playerCount == 0 {
                        SbuEmpty(sentence: "Aggiungi i giocatori per iniziare.") {
                            Button("Aggiungi") { isAddingPlayer = true }
                                .buttonStyle(.bordered)
                        }
                    } else {
                        SbuFigure(
                            value: playerCount.formatted(),
                            fullStop: playerCount >= GameStore.minPlayers ? .set : .waiting,
                            context: Text(playerCount == 1 ? "giocatore" : "giocatori")
                        )
                    }
                }
                .listRowBackground(Color.clear)
                .listRowInsets(EdgeInsets())
            }
            players
            game
            groups
            Section {
                Button("Distribuisci", action: store.deal)
                    .buttonStyle(.borderedProminent)
                    .controlSize(.large)
                    .frame(maxWidth: .infinity)
                    .disabled(store.dealProblem != nil)
                    .listRowBackground(Color.clear)
                    .listRowInsets(EdgeInsets())
                    .accessibilityIdentifier("deal")
            } footer: {
                switch store.dealProblem {
                case .fewPlayers: Text("Servono almeno 3 giocatori: uno fa l'intruso, gli altri devono poterlo scoprire.")
                case .noCategory: Text("Scegli almeno una categoria.")
                case nil: EmptyView()
                }
            }
        }
        .scrollContentBackground(.hidden)
        .background(SbuTheme.paper)
        .alert("Salva gruppo", isPresented: $isNamingGroup) {
            TextField("Nome del gruppo", text: $groupName)
            Button("Annulla", role: .cancel) {}
            Button("Salva") { store.saveGroup(name: groupName) }
        } message: {
            Text("Salva i giocatori e le impostazioni per la prossima volta.")
        }
    }

    private var players: some View {
        Section {
            ForEach(store.state.players, id: \.self) { name in
                Text(name)
            }
            .onDelete(perform: store.removePlayers)
            .onMove(perform: store.movePlayers)
            if playerCount < GameStore.maxPlayers {
                TextField("Nome", text: $newName)
                    .textContentType(.givenName)
                    .submitLabel(.next)
                    .focused($isAddingPlayer)
                    .onSubmit(addPlayer)
                    .accessibilityIdentifier("newPlayer")
            }
        } header: {
            Text("Giocatori")
        } footer: {
            if let problem {
                Text(problem)
            } else {
                Text("Da 3 a 20. Scorri per togliere un nome, tieni premuto e trascina per cambiare l'ordine.")
            }
        }
    }

    private var game: some View {
        Section {
            Picker("Modalità", selection: $store.state.settings.mode) {
                Text("Parola").tag(RoundSettings.Mode.word)
                Text("Domanda").tag(RoundSettings.Mode.question)
            }
            .pickerStyle(.segmented)
            if settings.mode == .word {
                NavigationLink(value: CategoriesView.Route()) {
                    LabeledContent("Categorie", value: selectedCategories.formatted())
                }
                .accessibilityIdentifier("categories")
            }
            Stepper(value: $store.state.settings.impostors, in: 1...Draw.maxImpostors(players: max(playerCount, GameStore.minPlayers))) {
                LabeledContent("Intrusi", value: settings.impostors.formatted())
            }
            if settings.mode == .word {
                Toggle("Indizio per l'intruso", isOn: $store.state.settings.showsHint)
            }
            Picker("Timer", selection: $store.state.settings.timerMinutes) {
                Text("Spento").tag(0)
                ForEach(1...10, id: \.self) { minutes in
                    Text(Duration.seconds(minutes * 60).formatted(.units(allowed: [.minutes], width: .abbreviated))).tag(minutes)
                }
            }
        } header: {
            Text("Partita")
        } footer: {
            // Each bundled word has one hint, so several impostors share it (spec: the setting says so).
            if settings.mode == .word && settings.showsHint && settings.impostors > 1 {
                Text("Con più intrusi, l'indizio è lo stesso per tutti.")
            }
        }
    }

    @ViewBuilder private var groups: some View {
        Section {
            ForEach(store.state.groups) { group in
                Button {
                    store.load(group)
                } label: {
                    LabeledContent(group.name, value: group.players.count.formatted())
                }
                .tint(SbuTheme.ink)
            }
            .onDelete(perform: store.deleteGroups)
            Button("Salva gruppo") {
                groupName = ""
                isNamingGroup = true
            }
            .disabled(playerCount == 0)
        } header: {
            Text("Gruppi")
        } footer: {
            if !store.state.groups.isEmpty {
                Text("Tocca un gruppo per riprendere i suoi giocatori e le sue impostazioni.")
            }
        }
    }

    /// Selected bundled and custom categories that still exist.
    private var selectedCategories: Int {
        let ids = settings.categoryIDs
        return Category.bundledIDs.filter(ids.contains).count + store.state.customCategories.filter { ids.contains($0.id.uuidString) }.count
    }

    private func addPlayer() {
        switch store.addPlayer(newName) {
        case .added:
            newName = ""
            problem = nil
            isAddingPlayer = true
        case .empty: problem = nil
        case .duplicate: problem = "C'è già un giocatore con questo nome."
        case .full: problem = "Al massimo 20 giocatori."
        }
    }
}

#Preview("Light") {
    NavigationStack { PreparationView(store: GameStore(file: .temporaryDirectory.appending(path: "preview.json"))) }
}

#Preview("Dark") {
    NavigationStack { PreparationView(store: GameStore(file: .temporaryDirectory.appending(path: "preview.json"))) }
        .preferredColorScheme(.dark)
}
