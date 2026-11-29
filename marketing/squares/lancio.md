# Lancio di Sbu Squares: bozza

Stato il 28/11/2026: **1.0 (2) in vendita**, gratis (`READY_FOR_SALE`, API ASC e lookup pubblico `itunes.apple.com/lookup?id=6838484975&country=it` del 28/11). Apple ID 6838484975, `apps.apple.com/app/id6838484975`. La pagina del gioco è `sbu.dev/apps/squares`, online dal 28/11. Testo approvato da Matteo il 29/11 ([SBU-498](/SBU/issues/SBU-498)): lo pubblica lui su Instagram @sbu_dev e Bluesky.

**Bozza, non pubblicata.** La pubblica Matteo dopo il suo ok ([SBU-492](/SBU/issues/SBU-492), poi SBU-307). Mosse del piano: G1 (la promessa "senza pubblicità") e G3 (video di gameplay), `marketing/plan.md` § Giochi.

**Il nome di un altro gioco non si scrive mai** (vincolo 6 del piano), nemmeno negli hashtag, nel testo sull'immagine o nei sottotitoli del video. Mai "copia" o "clone" (vincolo 2): si dice "rifatto".

Fatti (descrizione dello Store, `Apps/SbuSquares/fastlane/metadata/`): griglia 8 per 8, trascini i pezzi, righe e colonne complete si cancellano; Partita del giorno con gli stessi pezzi per tutti e un tentativo al giorno; partite libere senza vite né energia; il pezzo sta sopra il dito e mostra dove cade e quali righe completa; due righe in una mossa valgono quattro volte i punti; il record resta sull'iPhone; la partita si salva a ogni mossa; pezzi da un generatore con seme; si gioca anche toccando, funziona con VoiceOver; tema chiaro e scuro, testo dinamico, offline. Niente abbonamento, acquisti, account, pubblicità, tracking.

## Immagini e video

- Screenshot: i 2 dello Store (lookup, campo `screenshotUrls`), oppure `fastlane screenshots` in `Apps/SbuSquares`.
- Video G3: la demo da simulatore del 18/11 (`~/Desktop/sbu-video/SbuSquares.mp4`, 17 s) è precedente alla build 2: va ricontrollata sull'interfaccia di oggi o rigirata. Formato 9:16, si capisce anche senza audio.

## Post di lancio (Instagram @sbu_dev, Bluesky)

IT:
> Il block puzzle senza pubblicità, anche in aereo.
>
> Sbu Squares è il primo gioco di sbu.dev. Una griglia 8 per 8: trascini i pezzi, completi righe e colonne, e le righe si cancellano.
>
> Nessuna pubblicità. Mai. Niente vite, niente monete, niente attese.
>
> Ogni giorno c'è la Partita del giorno: gli stessi pezzi per tutti, un tentativo. Poi giochi quanto vuoi. I pezzi arrivano da un generatore con seme: nessuno li sceglie per farti perdere o farti tornare.
>
> Chiudi quando vuoi, la partita è salvata.
>
> Gratis. Niente abbonamento, niente account, niente tracking.
>
> apps.apple.com/app/id6838484975

EN:
> The block puzzle with no ads, even on a plane.
>
> Sbu Squares is the first game from sbu.dev. An 8 by 8 grid: drag the pieces, complete rows and columns, and full lines clear.
>
> No ads. Ever. No lives, no coins, no waiting.
>
> Every day there's the daily game: the same pieces for everyone, one try. Then play as much as you like. Pieces come from a seeded generator: nobody picks them to make you lose or come back.
>
> Close it whenever you want, your game is saved.
>
> Free. No subscription, no account, no tracking.
>
> apps.apple.com/app/id6838484975

Bluesky (≤300), IT:
> Sbu Squares è sull'App Store: il primo gioco di sbu.dev. Un block puzzle senza pubblicità, senza vite, senza monete. Funziona anche offline. Gratis.
> apps.apple.com/app/id6838484975

Bluesky (≤300), EN:
> Sbu Squares is on the App Store: the first game from sbu.dev. A block puzzle with no ads, no lives, no coins. Works offline. Free.
> apps.apple.com/app/id6838484975

## Video di gameplay (G3), Reel e Shorts

Testo a schermo, una riga per scena. Niente nomi di altri giochi, niente loghi o schermate di altri giochi.

IT:
1. (0–3 s, Matteo o testo su `paper`) "I block puzzle più giocati hanno milioni di recensioni e una pubblicità dopo l'altra. L'ho rifatto senza."
2. (3–20 s) Una partita a matita: due righe che si cancellano insieme, con il loro suono. Testo: "Nessuna pubblicità. Mai."
3. (20–25 s) "Niente vite, niente monete, niente attese."
4. (25–30 s) "Sbu Squares. Gratis sull'App Store."

EN:
1. "The most played block puzzles have millions of reviews and one ad after another. I made one without."
2. "No ads. Ever."
3. "No lives, no coins, no waiting."
4. "Sbu Squares. Free on the App Store."

Didascalia: il post di lancio qui sopra. Nel piano la frase d'apertura ha numeri precisi ("2,7 milioni di recensioni, una pubblicità ogni due partite"): li usa solo se Matteo li riverifica il giorno stesso. Senza verifica resta la versione senza numeri.

Dopo l'uscita, un video a settimana per 4 settimane (Partite del giorno difficili, record), come da G3.

## Prima di pubblicare

- Il link dello Store risponde 200.
- La demo video corrisponde alla build in vendita.
- Riga in `marketing/log.md` con data, canale e link del post.
