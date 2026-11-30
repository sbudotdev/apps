# Nicchia: Impostore

> **Aggiornata il 29/11/2026** (SBU-508): numeri dello Store rifatti con `Tools/discover.py --ids 6744290388 6745120053`, recensioni 1-3★ nuove in `research/<id>/reviews.json`, scansione di 114 app della nicchia in `research/niches/impostore-store-2026-11-29.json`. Cosa è cambiato da ottobre: sezione 0. Nuove le sezioni 7-10 (app gratis pulite, piano delle parole, differenze per la review, nome e accento). La spec è in `specs/impostore/spec.json`.

Ricerca del 15/10/2026, solo dati pubblici: lookup API e pagine App Store IT/US, RSS recensioni IT/US (le più recenti, 3 pagine per paese), descrizioni e note di versione. I siti degli sviluppatori (cranberry.app, imposter-app.com) non mostrano contenuto senza JavaScript: niente da ricavare. Nessuna app scaricata.

Avvertenza: le schermate interne non sono visibili dai dati pubblici. Il flusso nella sezione 3 è ricostruito da descrizioni, note di versione e recensioni, non osservato.

## 0. Cosa è cambiato al 29/11

- **Imposter Game - Party Edition 5.0.0 (25/11) gioca online.** Lobby con codice a 6 cifre, ognuno dal suo telefono, voto dal telefono e punti tra le manche, «ultima possibilità» per l'impostore scoperto. Grafica rifatta (scuro, viola, figura incappucciata). Il pass-and-play offline resta. Ora è 12+ (era 4+); una recensione 1★ lamenta proprio il salto di età. iOS minimo 15.0, 35 lingue. Prezzi IT dell'«Accesso Premium»: 2,99 / 3,99 / 8,99 / 12,99 €.
- **Splash 3.0.3 (23/11)** aggiunge un gioco a settimana («$20 Draft»): è sempre più un contenitore di giochi da festa (anche Obbligo o verità nelle schermate) e sempre meno l'Impostore. Splash Plus in Italia da 2,99 a 29,99 €.
- **La nicchia è cresciuta ancora:** 114 app trovate con le ricerche «impostore» (IT) e «imposter/impostor game» (US), contro le 8 contate a ottobre. 93 hanno acquisti in-app, 50 dichiarano dati usati per tracciarti. Le 12 con almeno 1.000 valutazioni hanno **tutte** acquisti in-app.
- Restano veri il flusso (sezione 3), la fattibilità (4) e i rischi (5). Il rischio 4.3 è ancora più alto: 114 app invece di 8.

## 1. Leader IT e USA

| | Splash (leader IT) | Imposter Game - Party Edition (leader US della nicchia) |
|---|---|---|
| id | **6744290388** (stesso id IT e US) | **6745120053** (IT: "Trova l'Impostore - Party") |
| Sviluppatore | Cranberry Apps GmbH, Berlino | Sven Vucak (Vucak IT Solutions) |
| Nome IT / US | Splash: Gioco Impostore / Splash - Impostor Game | Trova l'Impostore - Party / Imposter Game - Party Edition |
| Prezzo | Gratis | Gratis |
| Modello | abbonamento **Splash Plus** (settimanale citato in descrizione, anche annuale secondo le recensioni) + pubblicità | **Premium Access**: $2.99 e $9.99 (le recensioni parlano di "$10 lifetime pass"), nessuna pubblicità |
| IAP IT (29/11) | 2,99 (x2) / 4,99 / 6,99 (x4) / 19,99 / 29,99 (x2) € | 2,99 / 3,99 / 8,99 / 12,99 € |
| IAP US (29/11) | $3.99 / $5.99 (x2) / $17.99 / $24.99 (x2) e altri | $2.99 / $3.99 / $9.99 / $12.99 |
| Valutazioni IT (29/11) | 4,45 su **30.926** (15/10: 30.207) | 4,72 su 750 (15/10: 732) |
| Valutazioni US (29/11) | 4,69 su 22.576 (15/10: 21.818) | 4,83 su **100.922** (15/10: 93.203) |
| Età | 12+ | **12+** (15/10: 4+) |
| iOS minimo | 16.6 | 15.0 (15/10: 12.0) |
| Versione | **3.0.3** (23/11) | **5.0.0** (25/11, online) |
| Lingue | 10 (IT inclusa) | 35 (IT inclusa) |

Valutazioni US di Party Edition: la lookup di `Tools/discover.py`, fatta per prima il 29/11, dava 100.375; la scansione della nicchia, fatta dopo con la Search API, 100.922. Non sono due fonti in disaccordo: Apple aggiorna `userRatingCount` durante il giorno, e la sera del 29/11 lookup e Search API danno tutte e due 100.922, il numero usato qui.

Altri nella nicchia (ricerca "impostore" IT / "imposter game" US, numeri del 29/11): Imposter Who? (Sokak, 33.094 US / 1.174 IT), Fakeit (smak apps, 28.647 US / 567 IT), Spia: Gioco dell'Impostore (Kavtorov, 10.149 US / 1.071 IT), Impostore - Gioco della Spia (Cosmicode, 7.436 US / 2.467 IT), Undercover® (Nahnu FZC, 3.270 US / 2.317 IT), Imposter AI - Timer Party Game, Imposter & Party Games - BAM!. Nicchia nata nel 2025 da un trend TikTok e già **satura di cloni** (almeno 8 app con quasi lo stesso nome).

Distinzione importante: Splash è un **contenitore di giochi da festa** (Impostore, Lupus in tabula/Werewolf, Mafia, mimo "Guess the word" a inclinazione, Song Flip, Guess the star, e da 3.0 "Sketch It" e "Meme Master" online con Splash Party). L'Impostore è il gioco che lo ha fatto scaricare. Il riferimento giusto per una Sbu "una cosa sola" è **Imposter Game - Party Edition**, che fa solo l'Impostore.

## 2. Cosa sta dietro il paywall

**Splash** (da descrizione e recensioni):

| Gratis | Splash Plus |
|---|---|
| Un numero limitato di partite ("free plays used up", recensione US 5★) | Partite illimitate |
| Alcuni giochi, l'Impostore base | Tutti i giochi ("per giocare a tutto ciò che vuoi bisogna pagare") |
| Lupus in tabula con pochi personaggi | Tutti i personaggi del Lupus |
| Pubblicità a fine partita | Senza pubblicità |
| | Prova gratuita con rinnovo automatico, proposta all'apertura (diverse recensioni 1★: "mi obbliga a fare la prova gratuita") |
| Splash Party online (server) | contenuti online extra |

**Imposter Game - Party Edition** (da descrizione, note di versione, recensioni):

| Gratis | Premium Access ($2.99 / $9.99) |
|---|---|
| Modalità Parola (tutti hanno la parola, l'impostore no) | |
| Modalità "Find the Liar" (tutti la stessa domanda, l'impostore una diversa) | |
| ~6 categorie ("you get only like 6 categories") | Tutte le categorie (decine, a livelli di difficoltà) |
| Indizio per l'impostore | |
| Più impostori, Team mode (gli impostori si vedono tra loro) | |
| Gruppi di giocatori salvati, ognuno con le sue impostazioni | |
| | **Categorie personalizzate** ("I'd love if the custom categories were free") |
| | "Chaos mode" (citata come sparita dopo un aggiornamento) |
| Offline, senza pubblicità | |

In sostanza si paga **una lista di parole**. Nessuna funzione a pagamento richiede un server, tranne Splash Party.

## 3. UX

### Flusso principale (Impostore, pass-and-play su un solo telefono)

1. **Primo avvio.** Splash: domande su età e gruppo ("amici", "famiglia"; una recensione non riesce a correggere l'età), poi paywall con prova gratuita. Imposter Party Edition: si entra subito, regole brevi (alcune recensioni: "le istruzioni potevano essere più chiare").
2. **Giocatori.** Lista di nomi da aggiungere e togliere (recensioni confuse: "How do I put the names on the boxes?", "How do you delete the players name?", "vorrei trascinare i nomi per riordinarli"). Minimo 3 giocatori. Gruppi salvati.
3. **Impostazioni partita.** Modalità (Parola / Domanda), categorie (con lucchetti), numero di impostori, indizio per l'impostore sì/no, team mode, difficoltà, timer.
4. **Distribuzione dei ruoli.** Il telefono passa di mano: ogni giocatore vede il suo nome, tocca o tiene premuto per scoprire la parola (o "IMPOSTORE" + indizio), poi la nasconde e passa.
5. **Discussione.** Chi inizia è scelto a caso (recensione IT 3★: "fa iniziare l'impostore il 90% delle volte"), a turno ognuno dice un indizio di una parola o frase. Timer facoltativo.
6. **Voto e rivelazione.** Il gruppo vota, l'app rivela impostore e parola; l'impostore può indovinare la parola per vincere. Nuovo round con un tocco.
7. **Impostazioni app.** Lingua delle parole, acquisti, ripristino.

### Cosa amano gli utenti (4-5★)

- Si gioca **ovunque e offline**: in macchina, in fila, al ristorante, in aereo ("works without WiFi").
- Regole semplici, round brevi, per tutte le età, da 3 a 20 persone.
- Due modalità diverse (Parola e Domanda) "sono due giochi diversi".
- Personalizzazione: più impostori, indizi, gruppi salvati.
- Nessuna pubblicità (Party Edition).

### Cosa odiano (1-3★, 300+ recensioni lette di Splash, ~150 di Party Edition)

- **Paywall aggressivo**: "La scarichi gratis ma poi devi per forza fare l'abbonamento" (Splash IT 1★); "lo apro e mi obbliga a fare la prova gratuita con pagamento automatico, non posso usufruire gratis di NESSUN gioco" (Splash IT 1★); "Why the hell do you need to pay 100$ a month" (Splash US 1★).
- **Abbonamento che non si annulla** dall'app: "non mi ha dato la possibilità di annullare l'abbonamento e ho dovuto pagare" (Splash IT 1★); "If you take the free trial. You will be stuck" (Splash US 1★).
- **Pubblicità**: "good but many ads" (Splash US 3★); "le pubblicità ad ogni fine gioco" (Splash IT 4★).
- **Poche categorie gratis / parole ripetute**: "you get only like 6 categories" (Party Edition US 3★); "there could be more variation in words cause we kept getting..." (5★); "molti giochi sono troppo uguali tra loro" (Splash IT 3★).
- **Indizi senza senso**: "The hints suck" (3★); "the word was giraffe and the hint word was browsing" (5★).
- **Parole strane o sbagliate**: "Put such weird words... it doesn't make sense" (3★).
- **Acquisto a vita perso**: "I bought the $10 lifetime pass... and one day..." (2★, "got scammed").
- **Gestione nomi confusa**: aggiungere, cancellare, riordinare i giocatori.
- **Sorteggio sospetto** di chi inizia; minimo di 3 giocatori non spiegato ("won't let me only do 2 players").

Opportunità Sbu: tutte le categorie e le categorie personalizzate gratis, indizi curati a mano (parola vicina, non casuale), parole non ripetute finché il mazzo non è finito, sorteggio equo e dichiarato, nomi riordinabili.

## 4. Fattibilità iOS senza server

Tutto il gioco è locale: un telefono passato di mano. Nessun permesso, nessun entitlement, nessuna estensione.

| Funzione | Framework Apple |
|---|---|
| Giocatori, gruppi salvati, riordino | SwiftUI `List` + `onMove`, SwiftData (o JSON in Application Support) |
| Categorie e parole IT/EN | JSON nel bundle, `Locale` per la lingua del mazzo |
| Categorie personalizzate | SwiftData |
| Distribuzione ruoli con "tieni premuto per vedere" | SwiftUI gesture, `sensoryFeedback` |
| Sorteggio equo (impostori, chi inizia; mai l'impostore più spesso) | `SystemRandomNumberGenerator`, logica pura testata |
| Parole senza ripetizioni | mazzo mescolato persistito per categoria |
| Timer di discussione | `TimelineView` / `Date`, `Duration.formatted` |
| Voto e rivelazione | SwiftUI |
| Modalità Domanda (coppie di domande) | JSON nel bundle |
| Ognuno dal proprio telefono (1.1, facoltativo) | MultipeerConnectivity, rete locale ai dispositivi dei presenti (ADR-0007, chiave `NSLocalNetworkUsageDescription` + Bonjour) |

**Non copiabile:**

- **Le liste di parole e domande** dei concorrenti: sono contenuto loro. Vanno scritte da zero, IT e EN, con un indizio curato per parola. È il grosso del lavoro (stima 30-40 categorie, ~1.500 parole per lingua, ~300 coppie di domande).
- **Indizi generati da AI** (alcune app li fanno in cloud, "Imposter AI"): niente cloud. Alternativa on-device: indizio scritto a mano nel JSON. Foundation Models è iOS 26 e il target è iOS 17, quindi al massimo un extra condizionale, non nella 1.0.
- **Splash Party online e partite con sconosciuti**: server, saltato. Alternativa: MultipeerConnectivity tra telefoni nella stessa stanza.
- **Gli altri giochi di Splash** (Lupus, mimo, Song Flip, Guess the star con volti di celebrità): fuori dalla Cosa sola; Guess the star e Song Flip usano anche contenuti con diritti.

## 5. Rischi App Review

- **4.3 (spam), rischio alto, è il rischio principale.** Non per somiglianza con altre Sbu (nessuna è un gioco: Clean, Scanner, Habits, Level, Moon, Noise, Speed, Subscriptions, Chats, Duo sono strumenti), ma per **categoria satura**: Apple usa il 4.3 anche contro app che "duplicano" un genere già pieno di app quasi identiche, e qui ce ne sono almeno 8 con lo stesso nome e lo stesso gioco nati nel 2025. Ci arriva con l'account già segnato da sei rifiuti 4.3 del 14/10. Mitigazione: differenze visibili e dichiarate nelle note di revisione (tutto gratis, mazzi curati con indizi, sorteggio equo, categorie personalizzate, modalità Domanda), nome non "Imposter Game".
- **4.2 (funzionalità minima)**: basso se ci sono le due modalità, categorie, gruppi e personalizzate. Un'app con solo una lista di parole e un pulsante rischierebbe.
- **5.2.5 / marchi**: non usare "Among Us", "Splash", "Undercover" (marchio registrato ® nel nome di Yanstar), né la parola "Impostor" come nome principale dell'app. "Impostore" nel sottotitolo o nelle parole chiave è un termine generico. Niente personaggi o grafica alla Among Us.
- **5.1.x privacy**: nessun dato raccolto, solo nomi dei giocatori in locale. Nutrition label "nessun dato". Nessun tema salute. Se arriva MultipeerConnectivity, spiegare il permesso rete locale. Non metterla nella categoria Bambini (eviterebbe 1.3 e i vincoli kids); età 4+ o 9+ in base ai contenuti delle parole.
- **2.5.x**: nessuna API privata o download di codice; nulla di rilevante.
- **2.3.7 / metadati**: niente nomi di app concorrenti nelle parole chiave.
- **Regola Sbu "una cosa sola"**: la cosa sola è **"Trovare l'impostore"**: distribuire una parola segreta a tutti tranne uno, su un telefono passato di mano, e chiudere il round con la rivelazione. Niente altri giochi da festa (Lupus, mimo, obbligo o verità): se servono, sono un'altra Sbu e un'altra nicchia ("Festa" nel report top-grossing, da tenere separata). Stona un po' con il tono "strumento" di Sbu e con la regola "una cifra per schermata": la cifra può essere il numero di giocatori nella preparazione e il timer nella discussione; la parola rivelata è il momento chiuso dal punto fermo.

## 6. Stima (aggiornata al 29/11)

- **Giorni-agente per la 1.0: 5** (ottobre: 4-5). 2,5 per l'app: giocatori e gruppi, impostazioni, distribuzione dei ruoli, timer, voto e rivelazione, due modalità, categorie personalizzate, sorteggio e mazzo senza ripetizioni con i test, audit di accessibilità, snapshot. 2 per scrivere e rivedere i mazzi IT/EN (sezione 8). 0,5 per icona, schermate, metadati e note per la review. Il mezzo giorno in più rispetto a ottobre sono le note per la review e le schermate che devono mostrare le differenze (sezione 9).
- **In calendario: 3-4 giorni**, perché i mazzi si scrivono in parallelo al codice (sezione 8).
- **Fuori stima:** il ticket a parte per l'accento nei token (mezza giornata, tocca tutte le app e il sito); il gioco tra più telefoni nella stessa stanza (MultipeerConnectivity, 1-2 giorni, non prima della 1.1).
- **Complessità**: **S** per il codice, M se si conta il contenuto.
- **Abbonamento stupido da pagare: 5/5.** Si paga un abbonamento settimanale (fino a 29,99 €) o un pass per sbloccare una lista di parole di un gioco che si fa con carta e penna.
- **Fattibilità: 5/5.** Tutto locale, solo SwiftUI e SwiftData, nessun permesso; l'unico lavoro serio è scrivere buone parole e buoni indizi.
- **Riserva**: la fattibilità tecnica è massima, ma il rischio 4.3 da categoria satura è il più alto della coda; va inviata solo quando l'account ha di nuovo invii 4.3 puliti.

## 7. Esiste un'app gratis pulita? (29/11)

**Sì, ma nessuna conta.** Ho guardato le 114 app della scansione (`research/niches/impostore-store-2026-11-29.json`): per ognuna la pagina pubblica dello Store (acquisti in-app, etichette privacy) e la descrizione. «Pulita» vuol dire senza acquisti in-app, con «Dati non raccolti» e senza pubblicità o account nella descrizione.

| App | id | Valutazioni IT / US | Uscita, ultimo aggiornamento | Lingue | Note |
|---|---|---|---|---|---|
| SHAM - Imposter Word Game | 6756511163 | – / 8 | 18/12/2025, 27/12/2025 | 1 | «tons of categories», nessun numero |
| Impostor - Offline Party Game | 6757161327 | 7 / – | 8/2/2026, 5/4/2026 | 1 | |
| Spia Party: Gioco di Società | 6748438845 | 2 / – | 22/7/2025, mai aggiornata | 7 | |
| Imposter: Trendy Party Game | 6756240916 | – / 1 | 9/12/2025, mai aggiornata | 1 | |
| Imposter (in spagnolo, Store IT) | 6759705753 | 0 / – | 27/2/2026, 4/3/2026 | 1 | |
| Imposter Word Party | 6756503398 | – / 0 | 17/12/2025, 11/1/2026 | 1 | |
| Impostor: gioco di gruppo | 6816237874 | 0 / – | 7/10/2026, 8/10/2026 | 1 | «senza pubblicità e senza account» |
| Imposter Game: Spy & Liar | 6791765694 | – / 0 | 29/7/2026, 24/9/2026 | 1 | 300 parole in 10 categorie, offline, senza account né pubblicità |

- La più valutata ha **8 valutazioni**. Splash ne ha 30.926 in Italia, Party Edition 100.922 negli USA.
- Tutte hanno **una lingua sola** tranne una, quasi tutte sono ferme da mesi, la più ricca dichiara 300 parole.
- Le 12 app con almeno 1.000 valutazioni hanno **tutte** acquisti in-app; 9 di queste dichiarano anche dati usati per tracciarti.

Esito: il posto di «gioco dell'impostore gratis, pulito, curato, in italiano e inglese» è vuoto nei fatti. Le app pulite che esistono non hanno pubblico e confermano la saturazione (4.3), non la riducono. Limite: le etichette privacy e le descrizioni sono dichiarazioni degli sviluppatori; non ho installato nessuna app per verificarle.

## 8. Piano dei contenuti

Le parole sono la parte che si paga nelle altre app ed è il nostro lavoro più grosso. Le scriviamo noi, da zero, senza aprire liste di altre app o siti (non le abbiamo mai viste: non sono nei dati pubblici dello Store).

**Quanto serve per la 1.0**

| Contenuto | IT | EN | Confronto |
|---|---|---|---|
| Categorie (modalità Parola) | 24 | 24, stessi id | Party Edition gratis ~6 categorie; la «pulita» più ricca 10 |
| Parole per categoria | 50 | 50 | |
| Parole totali | **1.200** | **1.200** | la «pulita» più ricca: 300 |
| Indizio per l'impostore | 1 per parola, scritto a mano | idem | la lamentela più frequente di Party Edition («the hints suck») |
| Coppie di domande (modalità Domanda) | **100** | **100** | |
| Categorie personalizzate | dell'utente, gratis | | a pagamento in Party Edition |

Ottobre stimava 30-40 categorie e 1.500 parole: per la 1.0 scendo a 24 x 50, per avere tempo di rivedere ogni indizio. Le altre categorie arrivano con gli aggiornamenti, che non occupano lo slot dei giochi.

**Le 24 categorie proposte:** Cibo, Cucina di casa (IT: piatti italiani; EN: piatti americani e inglesi), Animali, Casa, Città, Viaggi, Natura, Mare, Montagna, Sport, Scuola, Lavori, Trasporti, Vestiti, Corpo, Musica, Feste, Giochi e giocattoli, Oggetti di tutti i giorni, Tecnologia, Supermercato, Fiabe (draghi, streghe, castelli: niente personaggi protetti), Emozioni, Azioni (verbi, la più difficile).

**Regole per chi scrive**
- Parole comuni che un ragazzo di 10 anni conosce, adatte a 4+: niente alcol, armi, sesso, politica, religione.
- Niente marchi, persone vere, titoli di film, libri, canzoni o giochi, personaggi protetti.
- L'inglese non è una traduzione: stessi id di categoria, parole del posto («s'more» sì, «arancino» no).
- L'indizio è una parola vicina che lascia bluffare l'impostore: né sinonimo né nome della categoria, né parte della parola.
- La coppia di domande ha risposte dello stesso tipo (un numero, un luogo, un nome), così la risposta dell'impostore può confondersi.
- Una parola non si ripete nella stessa lingua, nemmeno in categorie diverse.

**Chi le scrive e come si controllano**

1. **iOS Engineer (io):** la guida di stile, la categoria Cibo in IT e EN come esempio, e il test che controlla i file (Swift Testing nell'app: 50 parole per categoria, nessun doppione, indizio diverso dalla parola e che non la contiene, lunghezza massima, stessi id IT/EN).
2. **Mac Engineer A:** le 23 categorie IT restanti e le 100 coppie IT, in tre lotti.
3. **Mac Engineer B:** le stesse in inglese, scritte da zero, in parallelo.
4. **Io** rivedo ogni lotto prima di passarlo; il **QA/Reviewer** legge tutto con il test verde.
5. **Matteo** approva un campione di due categorie per lingua prima del merge, perché sono testi (regola «le idee passano da Matteo»).

Formato: un JSON per categoria e lingua nel bundle (`id`, titolo, simbolo SF, `words: [{word, hint}]`); le coppie in un JSON per lingua. Le personalizzate in SwiftData.

**Campione (scritto da me, per giudicare il tono degli indizi)**

| Cibo (IT) | indizio | Food (EN) | hint |
|---|---|---|---|
| lasagna | strati | pancake | syrup |
| risotto | mestolo | burrito | wrap |
| gelato | cono | popcorn | cinema |
| tiramisù | caffè | bagel | hole |
| polenta | paiolo | s'more | campfire |
| arancino | Sicilia | pretzel | knot |
| minestrone | verdure | omelette | pan |
| focaccia | Genova | taco | shell |
| cannolo | ricotta | cheesecake | crust |
| frittata | padella | meatloaf | oven |

## 9. Differenze visibili, per le note della review

Il rischio è la 4.3 per categoria satura (114 app, sezione 0). Le differenze devono vedersi nelle prime due schermate e nelle schermate dello Store, non solo nel testo. In ordine di forza:

1. **Tutto gratis, niente da sbloccare.** Nessun acquisto in-app, nessun abbonamento, nessuna pubblicità, nessun account. Delle 12 app della nicchia con almeno 1.000 valutazioni, nessuna è così.
2. **Mazzi scritti a mano in italiano e in inglese, con un indizio per ogni parola.** 1.200 parole per lingua, non tradotte, e categorie personalizzate gratis.
3. **Le parole non tornano** finché il mazzo della categoria non è finito (mazzo mescolato e salvato). Lo chiede una recensione di Party Edition: «the same words just keep popping up» (3 menzioni in `pains` della spec).
4. **Sorteggio equo e dichiarato.** Chi ha appena fatto l'impostore ha meno probabilità di rifarlo subito, senza mai diventare prevedibile; chi parla per primo è estratto a caso e l'app lo dice. Risponde a «picks the same person too many times», «player 3 was always imposter», «fa iniziare l'impostore il 90% delle volte».
5. **Giocatori facili da gestire:** aggiungi, togli con uno scorrimento, riordina trascinando, gruppi salvati; il minimo di 3 è spiegato sullo schermo. Risponde a «how do you delete the players name?».
6. **Una cosa sola, offline.** Solo l'Impostore (parola o domanda), niente altri giochi da festa, niente lobby online: funziona in aereo e non chiede la rete.
7. **Il design di sbu.dev:** carta a quadretti, inchiostro, una sola parola grande per schermata e il punto fermo. Niente figure incappucciate, neon o personaggi alla Among Us, che sono il look di quasi tutta la nicchia.
8. **Accessibilità:** la parola segreta si legge con VoiceOver solo tenendo premuto; Dynamic Type fino a AX5.

**Bozza delle note per la review (inglese, da rifinire all'invio):**

> Sbu Intruso is a pass-and-play party word game for 3–20 people on one iPhone. It is part of sbu.dev, a set of free apps with no in-app purchases, no ads, no accounts and no data collection. Unlike other games in this genre, nothing is locked: all 24 categories (1,200 hand-written words in Italian and 1,200 in English, each with its own hint), the Question mode and custom categories are free. Words do not repeat until a category runs out, the impostor draw is weighted so the same player is rarely picked twice in a row, and the game works fully offline. The interface follows the sbu.dev design system shared by our other apps (squared paper, ink, one full stop).

## 10. Nome e accento

Regole: «Sbu …», mai «Impostor» come nome principale, niente marchi altrui («Among Us», «Splash», «Undercover®», «Spyfall», «Clue»). «Impostore» va nel sottotitolo e nelle parole chiave, dove è un termine generico. Controllo sullo Store del 29/11 (ricerca IT e US).

| Nome | Perché | Contro | Sullo Store |
|---|---|---|---|
| **Sbu Intruso** (raccomandato) | parola italiana di tutti i giorni («trova l'intruso»), dice il gioco senza dire «impostore»; l'Italia è il mercato dove la nicchia è più forte (Splash 30.926 IT contro 22.576 US); precedente: Sbu Libretto | negli USA non dice niente da solo: lo spiega il sottotitolo («Impostor word party game») | solo «Sei l'Intruso» (0 valutazioni) e «Impostore ~ Trova l'intruso!» (1) |
| **Sbu Mole** | inglese, corto; «la talpa» è l'infiltrato anche in italiano | «The Mole» è anche un programma TV: rischio di marchio basso ma non nullo | «The Mole: Undercover Spy Game» (0) |
| **Sbu Decoy** | inglese, corto; richiama l'indizio che fa da esca | in italiano non si capisce; è più astratto | «Decoy: Find the Faker» e «Decoy: The Social Game» (0 entrambe) |

**Raccomandazione: Sbu Intruso.** Sottotitolo IT «Il gioco dell'impostore, gratis»; EN «Impostor word party game». Nessuna delle 114 app della nicchia si chiama così, e non somiglia a «Imposter Game», che è il nome di decine di cloni.

**Accento proposto:** `accent-intruso`, light `#714073`, dark `#bf88c0`: un prugna scuro, OKLCH L 0.45 / 0.70, C 0.10, tinta 326. Esce di proposito dalla famiglia L 0.52 / 0.76: dentro la famiglia nessun colore arriva a ΔE 5 da tutti i 40 accenti (il massimo è 4,3, contro Clean), quindi l'Intruso si distingue anche per luminosità (più scuro) e croma (meno saturo di Chats e Clean, che sono a C 0.15). Distanza ΔE OKLab (×100), light / dark: Cycle 8,0 / 7,2 (la più vicina), Moon 8,3 / 7,5, Knit 8,7 / 7,7, Chats 8,8 / 7,9, Clean 8,8 / 8,0, Fuel 9,4 / 8,8; tutti gli altri accenti sono più lontani. Contrasto: 7,22:1 su `paper` light, 6,99:1 su `paper` dark (serve 4,5); `on-accent` 7,83:1 in light e 7,10:1 in dark. Va in un ticket a parte, perché i token toccano tutte le app e il sito: lì `Tools/sync_tokens.py` ricontrolla il WCAG e si sceglie l'`accent-on-ink`. Alternativa: verde petrolio `#026359` / `#61afa2` (L 0.45 / 0.70, C 0.08, tinta 182), più vicino Find a 8,4 / 7,3, contrasto 6,61:1 e 7,61:1.

**Icona:** lo strumento vero è il **foglietto piegato** del gioco su carta: tre foglietti incisi in inchiostro, uno girato, e il punto fermo quadrato nell'accento in basso a destra. Variante Inversa come sempre.
