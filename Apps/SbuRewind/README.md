# Sbu Rewind

Gioco da salotto: qualcuno registra una frase, gli altri la sentono al contrario e la imitano; il telefono rigira l'imitazione e dà un punteggio da 0 a 100. Ramo Giochi (ADR-0015). Spec: `specs/canta-al-contrario/spec.md`. Accento `accent-rewind`, bruno «nastro magnetico» (SBU-521).

```sh
xcodegen generate
xcodebuild test -project SbuRewind.xcodeproj -scheme SbuRewind -destination "platform=iOS Simulator,name=<iPhone>"
# flussi e audit di accessibilità, con il microfono finto
xcodebuild test -project SbuRewind.xcodeproj -scheme SbuRewindSnapshots -only-testing:SbuRewindUITests/RewindFlowTests -destination "platform=iOS Simulator,name=<iPhone>"
```

## Come si gioca

- **Partita**, da 2 a 6 giocatori: ognuno fa da Voce una volta (registra una frase sua o legge «Frase a caso»), gli altri ascoltano al contrario (loop, Lento a 0,75x), registrano l'imitazione, la confermano e vedono lo svelamento. La Voce non prende punti nel suo round. Classifica per somma.
- **Da soli** (un nome): il telefono legge cinque frasi con la voce di sistema (`AVSpeechSynthesizer.write`), niente rete.
- **Partita del giorno**: la frase viene dall'elenco con la data come seme, uguale per tutti nella stessa lingua; un tentativo al giorno, risultato da condividere come testo.
- **Record**: il miglior tentativo singolo su questo iPhone. Il punto fermo diventa `.set` quando lo batti; la Chiusura «Battuto» solo se c'era già un record, una volta a partita.

La partita si salva dopo ogni passo (`UserDefaults`) e riparte da lì. Le clip stanno in `Caches/Match` e si cancellano alla fine della partita; se il sistema le cancella prima, la Voce registra di nuovo e i punti restano.

## Il punteggio

`Scoring/`, tutto con Accelerate, sul telefono:

1. taglio del silenzio (finestre di 10 ms sotto un decimo della più forte); meno di 0,5 s di voce non conta;
2. 16 kHz, finestre di 25 ms con passo di 10 ms, 26 bande mel in log, ogni banda normalizzata su media e varianza della clip (`LogMel`);
3. DTW con banda del 20% (`DTW`);
4. il punteggio viene dal **rapporto** tra la distanza dell'imitazione rigirata e quella dell'imitazione così com'è: una voce diversa alza tutte e due e il rapporto misura la frase. Rapporto ≤ 0,35 dà 100, ≥ 0,95 dà 0 (`Scorer`).

Differenze dalla spec, decise in SBU-522: log-mel invece di MFCC e rapporto invece di distanza assoluta. Con le MFCC e la distanza assoluta, sulle voci di prova, una voce diversa sulla stessa frase prendeva lo stesso punteggio di una frase diversa. I campioni in `SbuRewindTests/Fixtures` sono voci sintetiche di macOS (`say`, Alice, Eddy, Flo, 16 kHz); le soglie vanno riprovate con voci vere sul telefono prima del lancio.

## Dove sta cosa

- `Scoring`: `AudioClip` (campioni, inversione, taglio, ricampionamento, lettura e scrittura), `LogMel`, `DTW`, `Scorer`.
- `Game`: `Match` (turni, round, totali, classifica), `GameStore` (salvataggio, record, partita del giorno), `DailyPhrase`, `Phrases` (40 frasi IT e 40 EN, nostre), `PhraseLanguage`, `DailyShare`.
- `Audio`: `AudioDeck` (sessione `.playAndRecord` con `.defaultToSpeaker`, registrazione fino a 8 s, ascolto con `AVAudioUnitTimePitch`, interruzioni e cuffie staccate), `PhoneVoice` (voce di sistema in memoria).
- `Views`: Gioca, Giocatori, Voce, Turno, Svelamento, Classifica, impostazioni (record, lingua delle frasi).

In DEBUG l'argomento `-fakeMicrophone` sostituisce il microfono: la Voce diventa il telefono che legge una frase, l'imitazione è l'originale rigirato (punteggio 100). Lo usano i test UI e gli screenshot.

## Permessi e privacy

Solo il microfono, chiesto al primo tocco su Registra. L'audio non lascia il telefono; si condivide solo la clip che scegli, con il foglio di sistema. Privacy manifest: `UserDefaults` (CA92.1), nessun dato raccolto.

## Manca prima dell'invio

Prova sul telefono con voci vere (taratura delle soglie, anche contro la voce del telefono), record su App Store Connect (`fastlane create_app`), pagina sul sito (`../site/src/content/apps/rewind.md`). L'invio lo approva Matteo.
