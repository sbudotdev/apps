# Gioco «canta al contrario»: spec (SBU-507)

Stato: **proposta, da approvare da Matteo**. Nessun codice dell'app prima dell'ok.
Ramo: Giochi (ADR-0015). Nome provvisorio: «canta al contrario». Nome proposto: **Sbu Rewind** (sezione 7).

Fonti, solo dati pubblici dello Store (ADR-0003):
- `research/6754755473/meta.json`: listing e iTunes Lookup (Store IT, versione 5.6 del 13/11/2026, 787 valutazioni IT, media 4,22). Gli screenshot sono in `research/6754755473/screenshots/`, che è ignorata da git: si rigenerano con `python3 Tools/discover.py --ids 6754755473`.
- `research/6754755473/reviews.json`: 32 recensioni IT da 1 a 3 stelle. Ho letto anche le 150 recensioni USA più recenti del feed pubblico, 107 delle quali da 1 a 3 stelle.
- `research/6754755473/spec.json` (copia in `specs/canta-al-contrario/spec.json`): funzioni, schermate, flussi, dati e problemi degli utenti, nello schema di `Tools/spec.py`. Lo script non è partito perché qui mancano `ANTHROPIC_API_KEY` e il pacchetto `anthropic`. Ho scaricato le recensioni con la sua funzione `low_star_reviews` e ho scritto la spec in sessione, guardando gli screenshot, con lo stesso schema.
- I numeri USA (34.818 valutazioni in 13 mesi; classifica Musica IT 22 e USA 36; da 9,99 a 14,99 $ a settimana) vengono dal documento ricerca di SBU-500 del 29/11, non li ho ricontrollati.

## 1. L'originale

Un registratore con il tasto «al contrario». Il listing lo vende come «Sing Challenge»: registri un pezzo cantato, lo senti al contrario, impari a imitarlo, rigiri l'imitazione e senti quanto somiglia all'originale. Nell'app però la sfida non c'è: niente punteggio, niente turni, il confronto lo fai a orecchio. Una recensione USA lo dice così: «the sing challenge isn't even a thing, it's implied».

Schermate (screenshot 1-7):
1. **Home**: il titolo e l'ingranaggio; un pulsante grande rosso per registrare, Play in blu, Reverse in verde; una riga «Playback Controls»; un riquadro di consigli; una barra a cinque schede (Home, Trending, Voice Cover, AI Note, History).
2. **Playback Controls**, un foglio dal basso: loop, velocità, tono, Annulla e Salva.
3. **History**: una scheda per clip con nome automatico (data e ora), durata, peso in kB, Play, Reverse e un menu.
4. **Trending**: un feed di video con autore, cuori e hashtag.
5. **Voice Cover** e **AI Note**: schede con funzioni di intelligenza artificiale su server.
6. **Condivisione** della clip.
7. **Paywall e pubblicità**: non compaiono negli screenshot, ma le recensioni li raccontano. Pubblicità prima che la home si carichi e dopo ogni tocco, 1-3 inversioni gratis, poi abbonamento o pubblicità a premio.

Problemi nelle recensioni da 1 a 3 stelle (139 tra IT e USA, contate con parole chiave):

| Problema | Recensioni |
|---|---|
| Pubblicità a ogni tocco, già all'apertura | 96 |
| Per usarla bisogna pagare: premium o abbonamento settimanale | 54 |
| Solo da 1 a 3 inversioni gratis | 23 |
| La pubblicità a premio non si carica e l'app resta bloccata | 6 |
| «Non è un gioco»: niente punteggio, niente sfida | 3 |
| Volume troppo basso, nessuna spiegazione, prova gratuita addebitata dopo la disdetta | 1 ciascuno |

Il remake toglie il motore dei soldi e aggiunge la parte che manca, cioè il gioco.

## 2. Cosa entra e cosa si salta

**Entra**
- Registrare una frase dal microfono, fino a 8 secondi.
- Ascoltarla normale e al contrario, con il loop e un tasto «Lento» a 0,75x (`AVAudioUnitTimePitch`) per impararla.
- Registrare l'imitazione: il gioco la rigira, la confronta con l'originale e dà un **punteggio da 0 a 100**.
- Partita a turni tra 1 e 6 giocatori sullo stesso telefono.
- **Partita del giorno**: una frase uguale per tutti, scelta con la data come seme da un elenco scritto da noi.
- **Record** sul dispositivo; Chiusura «Battuto.».
- Condividere la clip più divertente (l'imitazione rigirata) come m4a, con il foglio di condivisione di sistema (`ShareLink`).

**Si salta** (motivo nel `spec.json`)
- Pubblicità, abbonamento e limiti alle inversioni: è il motore dei soldi (ADR-0015).
- Trending, Voice Cover, AI Note: richiedono server, rete o account.
- Il cambio di tono e gli effetti: sono da laboratorio sonoro e non servono al gioco.
- La cronologia delle registrazioni con rinomina: farebbe dell'app un registratore, che è il 4.2. Le clip vivono dentro la partita e restano solo quelle che condividi.
- I testi di canzoni: diritti d'autore. Le frasi incluse sono nostre: scioglilingua, proverbi, frasi buffe, in IT e EN.
- Game Center, notifiche, streak.

## 3. Come diventa un gioco (rischio 4.2)

Una schermata con «registra / inverti» è un'utilità minima. Il gioco ha regole, turni, un punteggio e una fine.

**Partita a turni** (1-6 giocatori, passandosi il telefono)
1. **Giocatori**: scrivi i nomi, oppure li lasci come «Giocatore 1», «Giocatore 2». Restano per la prossima partita.
2. **Round**: un giocatore alla volta fa da **Voce**. Registra una frase sua, oppure tocca «Frase a caso» e legge una frase dell'elenco. Ci sono tanti round quanti giocatori, così ognuno fa da Voce una volta. Con un solo giocatore non c'è una Voce: la partita dura 5 frasi a caso e l'originale lo legge il telefono (vedi sotto, «Voce del telefono»).
3. **Turno**: ogni altro giocatore prende il telefono, ascolta la frase al contrario quante volte vuole (loop, Lento) e registra l'imitazione. Può rifarla prima di confermare; conta l'ultima confermata.
4. **Svelamento**: il gioco suona l'imitazione rigirata, poi l'originale, e mostra il punteggio. Questo è il momento da ridere, e la clip si può condividere.
5. **Fine**: classifica per somma dei punti. La Voce non prende punti nel suo round: conosce la frase al dritto.

La partita si salva dopo ogni turno e riparte dal turno in corso (ADR-0015, «si chiude quando vuoi tu»).

**Voce del telefono** (partita da soli e Partita del giorno): l'originale non lo registra il giocatore, lo genera il telefono con `AVSpeechSynthesizer.write` dal testo della frase, con la voce di sistema predefinita della lingua (compatta, già sul dispositivo: niente rete, niente permessi in più). Così non sei Voce e imitatore insieme, e il riferimento è lo stesso audio per tutti quelli che hanno la stessa voce di sistema. Se quella voce manca si usa la prima voce installata della lingua, e il punteggio del giorno smette di essere confrontabile: lo dice una riga sotto il risultato. Rischio da tarare: una voce sintetica somiglia meno a una voce umana, quindi le soglie del punteggio (§5) si tarano anche su questo caso.

**Partita del giorno**: la frase viene dall'elenco con la data come seme, ed è la stessa per tutti nella stessa lingua; l'originale è la Voce del telefono. Si gioca da soli, un tentativo che conta al giorno, nessuna penalità se salti un giorno. Il risultato si condivide come testo, per esempio «Sbu Rewind · 29 nov · 82».

**Il Quaderno nel gioco (ADR-0015)**
- **Cifra**: il punteggio, in `ink`, Bricolage tabulare, wdth 87, tra 72 e 144 pt, una per schermata. Durante il turno è il punteggio dell'ultimo tentativo («0» con il punto in attesa prima di giocare); in classifica è il totale di chi vince.
- **Record**: il miglior punteggio di un singolo tentativo su questo dispositivo, qualunque giocatore. Un numero solo, facile da battere e da raccontare. Scelta: ADR-0015 lega il Record alla partita, ma qui il totale di una partita dipende da quanti giocano, quindi il Record va sul singolo tentativo, che è confrontabile sempre.
- **Punto fermo**: `waiting` durante la partita; diventa `set` solo quando un tentativo batte il Record.
- **Chiusura** «Battuto.»: solo quando batti un Record che esisteva già, mai alla prima partita e al massimo una volta per partita.
- **Aptica**: `tick` all'inizio e alla fine della registrazione, `dot` quando compare il punteggio, `closure` sul Record.
- **Colore**: nessuna eccezione. Il gioco non ha pezzi, quindi resta in inchiostro con il solo punto fermo colorato.
- **Shell**: `SbuAppShell`; nelle impostazioni il Record (con il tasto per azzerarlo, che chiede conferma), la lingua delle frasi e gli altri giochi di sbu.dev.

## 4. Schermate della versione Sbu

1. **Gioca**, su carta con la griglia: `SbuScreenTitle` con il cartiglio `SBU · REWIND · SAB 29 NOV`, la Cifra del Record, due pulsanti nativi («Partita», «Partita del giorno»). Alla prima apertura c'è `SbuEmpty` con «0», il punto in attesa e una frase, per esempio «Registra una frase, imitala al contrario e scopri quanto ti avvicini.».
2. **Giocatori**: lista nativa dei nomi, con aggiungi e togli (da 1 a 6).
3. **Voce**: un pulsante grande per registrare (`radiusCard` 6, `ink`), «Frase a caso», l'onda della clip in `inkMuted` e «Avanti».
4. **Turno**: «Passa il telefono a Giulia», poi Ascolta al contrario, Loop, Lento, Registra, Rifai, Conferma.
5. **Svelamento**: la Cifra, «Senti la tua» e «Senti l'originale», Condividi, «Prossimo».
6. **Classifica**: la Cifra del vincitore e una `SbuListCard` con nomi e totali; «Nuova partita».

Testi in italiano e inglese in `Localizable.xcstrings`, seconda persona, verbi all'infinito per le azioni.

## 5. Il punteggio

Va calcolato sul dispositivo, senza rete e senza riconoscimento vocale (`SFSpeechRecognizer` chiederebbe un altro permesso e può usare la rete). Tutto con Accelerate:

1. Rigiro l'imitazione e taglio il silenzio all'inizio e alla fine di entrambe le clip (soglia di energia).
2. Porto le clip a 16 kHz mono, finestre di 25 ms con passo di 10 ms, spettro con `vDSP` FFT, 26 bande mel in log, 13 coefficienti MFCC con la media sottratta (così il timbro conta meno di come pronunci).
3. Allineo le due sequenze con DTW, con una banda del 20% che lascia imitare più lenti o più veloci. Con 8 s al massimo sono 800×800 celle, pochi millisecondi.
4. Il punteggio è `100 × clamp((dPeggio − d) / (dPeggio − dMeglio))`: la distanza media sul percorso, con le due soglie tarate sui campioni di test.

Test (Swift Testing, su tipi puri):
- la stessa clip dà 100;
- il silenzio dà 0 e l'errore «vuota»;
- un'imitazione sbagliata (la clip originale non rigirata, cioè chi ripete la frase al dritto) dà un punteggio basso;
- la stessa frase rallentata del 20% dà un punteggio alto;
- una frase diversa dà un punteggio basso.

Non preveniamo chi fa risentire al microfono l'audio già rigirato da un altro telefono: il gioco lo rigira ancora, ritrova l'originale e dà un punteggio alto. Per un gioco da salotto è accettabile: in una partita a turni lo vedono tutti.

I campioni di test si generano una volta con `AVSpeechSynthesizer.write` sul Mac e si salvano come wav nel bundle dei test. Prima del lancio la taratura va provata con voci vere, anche contro la Voce del telefono, sul telefono, nella prova insieme a Matteo.

## 6. Casi limite

| Caso | Comportamento |
|---|---|
| Permesso microfono non ancora chiesto | Si chiede al primo tocco su Registra, mai all'apertura. `NSMicrophoneUsageDescription` in IT e EN. |
| Permesso negato | Al posto del pulsante, `SbuEmpty` con «Per giocare serve il microfono.» e il pulsante nativo «Apri Impostazioni». La Partita del giorno resta visibile, ma non si gioca. |
| Registrazione vuota o sotto 0,5 s di voce | Il tentativo non conta: «Non ho sentito niente. Riprova.» |
| Registrazione oltre 8 s | Si ferma da sola a 8 s, con `tick`. |
| Chiamata, Siri, sveglia (interruzione della sessione audio) | Stop, il tentativo in corso si scarta, «Registrazione interrotta. Rifalla.». La partita resta al turno. |
| App in background durante la registrazione | Come l'interruzione. |
| Cuffie staccate durante l'ascolto | Pausa (cambio di percorso audio). |
| Cuffie Bluetooth | Funzionano. L'avviso sul ritardo non serve: il punteggio non dipende dal tempo assoluto. |
| Volume basso (problema dell'originale) | Sessione `.playAndRecord` con `.defaultToSpeaker`: si sente dall'altoparlante, non dalla capsula. |
| Clip della partita cancellate dal sistema (Caches) | Al ritorno, chi fa da Voce registra di nuovo la frase; i punti già fatti restano. |
| Modalità silenziosa | L'audio suona lo stesso: la sessione è di registrazione e ascolto, come in ogni gioco audio. |
| Riduci movimento, VoiceOver, Dynamic Type | Solo opacità; il punteggio si legge come un elemento solo, per esempio «82 punti»; testo fino ad AX5. |

## 7. Nome e accento

| Nome | Pro | Contro |
|---|---|---|
| **Sbu Rewind** (raccomandato) | Una parola, si capisce in IT e in EN, dice il gesto (riavvolgere il nastro) senza la parola dell'originale. Il cartiglio `SBU · REWIND` funziona. | Parola comune: è distintiva solo insieme a «Sbu». |
| Sbu Rovescio | Italiano come Libretto, suona da gioco («al rovescio»). | Negli USA, il mercato più grande dell'originale, non si capisce. |
| Sbu Backwards | Descrittivo e chiaro in inglese. | Lungo, e in italiano non dice niente. |

Scarto i nomi con «Reverse», «Sing» o «Challenge»: sono le parole dell'originale e un rischio 4.3. Nei metadati non nomino app terze.

**Accento proposto**: magenta, OKLCH H 326, C 0,15, sulla stessa scala di luminosità delle altre app. `accent-rewind` light `#934496`, dark `#dc93dd`; `accent-on-ink-rewind` circa `#cb7ecd` (da ricavare con `sync_tokens.py`). È il buco più largo rimasto nella ruota: 16° tra Chats (318) e Clean (334). La ruota però è piena e ogni tinta nuova cade a 8-10° da un'altra app. L'alternativa è un arancio, H 68: a L 0,52 la croma massima in sRGB è 0,114, quindi `#935a00` / `#ef9d32`, a 6° da Level (74,5, C 0,108). Si confonde con Level, per cui la raccomandazione resta il magenta. Il token si aggiunge solo dopo l'ok, in un ticket a parte, perché tocca tutte le app e il sito.

**Icona**: un registratore a bobine inciso in `ink` su carta, con le bobine che girano all'indietro e il punto fermo nell'accento in basso a destra. Più Inversa, come per ogni app.

## 8. Rischi di review

- **4.2, funzionalità minima**: lo coprono i turni, il punteggio, la classifica, la Partita del giorno e il Record. Negli screenshot si mostra la partita, non il registratore.
- **4.3, spam e cloni**: le app che invertono l'audio sono tante. La differenza dichiarata è il gioco vero (il punteggio che l'originale non ha) senza pubblicità, più il nome e il disegno diversi. Le note per la review spiegano come si gioca in 30 secondi.
- **5.1.1, microfono**: permesso chiesto solo al primo tocco su Registra, con una motivazione chiara; l'audio non lascia il telefono. App Privacy: «Dati non raccolti». Privacy manifest con il motivo di `UserDefaults` (CA92.1).
- **1.2, contenuti degli utenti**: non si applica. Non c'è niente di pubblico dentro l'app, si condivide solo con il foglio di sistema.
- **Diritti d'autore**: niente testi di canzoni inclusi e niente canzoni negli screenshot.
- **Età**: 4+, nessun contenuto da segnalare.
- **2.3, metadati**: descrizione nell'ordine della regola di `CLAUDE.md`, promesse in fondo, mai in apertura.

## 9. Stima

**4 giorni** di lavoro, non 2-3. Il punteggio è il pezzo nuovo per sbu.dev: DSP, taratura e test valgono da soli un giorno e mezzo.

| Pezzo | Giorni |
|---|---|
| Scaffold (`new_app.sh`), sessione audio, registra, ascolta normale e al contrario, Lento, interruzioni | 0,5 |
| Punteggio: MFCC e DTW con Accelerate, campioni di test, taratura | 1,5 |
| Partita a turni, salvataggio, classifica, Partita del giorno, Record e Chiusura | 1 |
| Frasi IT/EN, accessibilità, test UI con audit, icona, screenshot, metadati | 1 |

Fuori dalla stima: la prova insieme sul telefono di Matteo e il caricamento su App Store Connect, che seguono il calendario di una review a settimana.

## 10. Da decidere (Matteo, tramite il Galoppino)

1. Il nome: Sbu Rewind, Sbu Rovescio o Sbu Backwards.
2. L'accento: magenta H 326 oppure arancio H 68.
3. L'ok alla spec. Dopo l'ok parto dallo scaffold, in un ticket nuovo.
