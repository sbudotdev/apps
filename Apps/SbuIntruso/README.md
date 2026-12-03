# Sbu Intruso

Il gioco dell'impostore su un solo iPhone: tutti ricevono la stessa parola segreta tranne l'intruso, che vede solo di esserlo (più un indizio, se acceso) e deve bluffare. Ramo Giochi (ADR-0015). Spec: `specs/impostore/spec.json`, ricerca `research/niches/impostore.md`. Accento `accent-intruso`, prugna (SBU-521).

```sh
xcodegen generate
xcodebuild test -project SbuIntruso.xcodeproj -scheme SbuIntruso -destination "platform=iOS Simulator,name=<iPhone>"
# flussi, audit di accessibilità e screenshot
xcodebuild test -project SbuIntruso.xcodeproj -scheme SbuIntrusoSnapshots -destination "platform=iOS Simulator,name=<iPhone>"
```

## Come si gioca

- **Preparazione**: da 3 a 20 giocatori (aggiungi, togli con uno scorrimento, riordina trascinando), modalità Parola o Domanda, categorie, intrusi da 1 a un terzo dei giocatori, indizio sì/no, timer da 1 a 10 minuti. La cifra è il numero dei giocatori; sotto i 3 il punto fermo resta in attesa e la nota spiega perché.
- **Passa il telefono**: per ogni giocatore, in ordine, il nome grande; tieni premuta la carta per vedere la parola (o «Sei l'intruso» con l'indizio), lascia per nasconderla. Si passa al prossimo solo dopo aver visto il ruolo. VoiceOver legge il ruolo solo durante la pressione.
- **Discussione**: chi inizia è estratto a caso fra tutti e l'app lo dice; con il timer la cifra è il tempo che resta e alla fine c'è la vibrazione `dot`.
- **Voto**: il gruppo vota a voce e tocca l'accusato. Se è un intruso, in modalità Parola ha un tentativo per dire la parola e rubare il round. Se il gruppo vince, la Chiusura «Scoperto».
- **Nuovo round** in un tocco: stessi giocatori e impostazioni, parola e sorteggio nuovi.
- **Gruppi** salvati (giocatori e impostazioni) e **categorie personalizzate** (nome e almeno 10 parole, indizio facoltativo).
- Impostazioni: la lingua delle parole e delle domande (italiano o inglese, di default quella del telefono).

## Il sorteggio

`Game/Draw.swift`. Ogni giocatore pesa (round da quando ha fatto l'intruso) + 1: chi l'ha appena fatto pesa 1 e può ricapitare, ma più di rado; un nome nuovo conta come «tanto tempo fa». Il primo a parlare è uniforme fra tutti. `DrawTests` controlla su 10.000 round che ognuno faccia l'intruso circa 1 volta su 5 (±2%) e che la stessa persona due volte di fila capiti meno di 1 volta su 10.

## Mazzi

24 categorie da 50 parole e 100 coppie di domande per lingua, in `SbuIntruso/Decks/<id>.<it|en>.json` e `questions.<it|en>.json`. Le regole di scrittura sono in [MAZZI.md](MAZZI.md); `DeckContentTests` controlla quelle meccaniche (conteggi, doppioni nella stessa lingua, indizio che non contiene la parola, lunghezze, simboli SF esistenti). Ogni mazzo ha un ordine mescolato salvato (`Decks`): una parola torna solo quando la categoria è finita.

## Dove sta cosa

- `Game`: `Draw`, `Decks`, `Round` (passi del round e ruoli), `GameStore` (stato, salvataggio, distribuzione), `Library` (mazzi inclusi), `RoundSettings`, `PlayerGroup`, `CustomCategory`, `SavedState`.
- `Views`: Preparazione, Categorie, editor della categoria, Passa il telefono, Discussione, Voto, Indovina, Rivelazione, impostazioni.

Tutto lo stato (giocatori, impostazioni, storico del sorteggio, gruppi, categorie personalizzate, mazzi, lingua) sta in un file JSON in Application Support, scritto dopo ogni modifica. Il round in corso non si salva.

## Decisioni rispetto alla spec

- **Un file JSON invece di SwiftData**: sono pochi dati, sempre letti tutti insieme; un file `Codable` è più semplice da testare e non ha migrazioni.
- **Storico del sorteggio per nome, non per gruppo**: vale anche fra gruppi diversi e senza gruppo salvato.
- **Niente tentativo dell'intruso in modalità Domanda**: non c'è una parola da indovinare; se il gruppo lo scopre, vince il gruppo.
- **Con più intrusi si accusa una persona sola**, come dice la spec («tap the accused»): se è un intruso vince il gruppo (salvo il suo tentativo), e la rivelazione mostra comunque tutti gli intrusi. I mazzi hanno un indizio per parola, quindi più intrusi vedono lo stesso indizio, e la preparazione lo dice.
- **Il timer usa una data di fine assoluta**, fissata quando si apre la discussione: se l'app va in background il conto alla rovescia resta giusto.

In DEBUG gli argomenti `-resetForUITests` (installazione vuota) e `-firstPlayerIsImpostor` (round noto) li usano i test UI.

## Da fare prima dell'invio

- Icona: quella nel repo è un'incisione provvisoria disegnata a mano (`Design/icons/source/sbu-intruso.png`), perché Gemini ha risposto 402. Rigenerarla con `python3 Tools/make_icons.py intruso --generate --appiconset … --artwork … --inverse …` quando il credito torna.
- Matteo approva un campione di due categorie per lingua (regola «le idee passano da Matteo», `research/niches/impostore.md` §8).
- Record su App Store Connect (`fastlane create_app`, login di Matteo), pagina sul sito, invio ad Apple con la sua approvazione; nota per la review in `research/niches/impostore.md` §9.
