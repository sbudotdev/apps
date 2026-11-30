# Sbu Preventivi (nome provvisorio): ricerca su Super Preventivi

Ticket SBU-509, 29/11/2026. Spec: `specs/preventivi/spec.json`. Solo dati pubblici dello Store (ADR-0003): iTunes Lookup e Search, scheda web `apps.apple.com/it`, feed RSS delle recensioni, screenshot della scheda.

- **Originale (ADR-0004):** Super Preventivi App, id 1608148531, Estimate Maker s.r.o. Versione 26.11.10 del 23/11/2026, iOS 17+, Finanza. 4,82 di media su **1.368 valutazioni** in Italia. Fonte: `research/1608148531/` (`meta.json`, `reviews.json`; gli screenshot sono fuori da git).
- **Concorrenti da studiare, non da rifare:** Bookipi «Fatture, preventivi e bollette» (1419627421, 206 valutazioni) e «Preventivi facili» (1613196709, 168 valutazioni). Dati in `research/1419627421/` e `research/1613196709/`.
- **Si riusa** `research/apps/invoice.md` di Sbu Invoice, archiviata (stessa nicchia: Invoice Simple e Invoice Fly, 27 + 3 recensioni da 1-3 stelle). Di quella ricerca restano valide la matrice delle funzioni senza server, i campi italiani chiesti dagli utenti e la scelta di usare gli strumenti di iOS per l'invio. Il resto riguarda la fattura, che qui è fuori ambito.

## Prezzi dell'originale (scheda IT, 29/11)

Basic 6,99 €/mese o 59,99 €/anno · Standard 14,99 €/mese o 99,99 €/anno · Premium 29,99 €/mese o 229,99 €/anno. L'app si scarica gratis, ma il piano gratuito ha un limite di documenti. Privacy: **«Dati utilizzati per monitorarti»** (identificativi), poi «Dati collegati a te» (utilizzo, analisi, ID utente, anche per il marketing dello sviluppatore) e «Dati non collegati a te» (nome, email, indirizzo fisico, per il marketing).

## Cosa fa l'originale (scheda e 7 screenshot)

1. **Elenco preventivi**: ricerca, filtro per stato e per periodo, righe con cliente, numero, data, importo e stato (Valido fino a…, Accettato, Fatturato, Scaduto).
2. **Nuovo preventivo**: numero e date (emissione, validità), cliente, voci, imposta (una aliquota sul totale), totale, note, foto allegate, poi «Crea».
3. **Dettaglio**: anteprima del PDF, totale, stato, «Invia», «Modifica», «Altro», un banner «Completa i dati della tua attività».
4. **Invio**: foglio di condivisione con il PDF, poi Anteprima, stampa e File.
5. **Personalizzazione**: logo, firma, modello e colore del documento (dalla 26.11 anche per singolo documento).
6. **Altro, a pagamento**: catalogo di prodotti e servizi, sconto sulla riga o sul totale, sincronizzazione e backup, statistiche su pagamenti e debiti. Oltre ai preventivi fa **fatture, documenti di trasporto, solleciti e ricevute**.

I concorrenti confermano lo stesso nucleo. Preventivi facili mostra in IT IVA per riga (22, 10, 4, 0, Altra), sconto per riga, P.IVA del cliente, stati In attesa, Accettato e Archiviato, magazzino o listino, stampa ed export Excel. Bookipi aggiunge preventivo → fattura, pagamenti online, notifiche di lettura, promemoria e cloud.

## Il confine fiscale

**Il preventivo non è un documento fiscale.** È un'offerta: dice al cliente cosa costerà un lavoro. Non entra nel registro IVA e non va allo SDI. Sbu Preventivi resta tutta da questa parte del confine:

- **niente fattura**, né fattura proforma travestita, né ricevuta, nota di credito o DDT;
- **niente numerazione fiscale**: il numero del preventivo (`2026-014`) serve a ritrovarlo ed è modificabile; l'app non garantisce né controlla una sequenza;
- **niente fattura elettronica**: nessun XML FatturaPA, nessun invio allo SDI, nessun intermediario;
- **niente calcoli che servono solo in fattura**: ritenuta d'acconto, rivalsa INPS, cassa previdenziale, Enasarco e marca da bollo restano fuori dalla v1. L'IVA per riga c'è, perché il cliente vuole sapere quanto paga;
- sul PDF, in fondo, una riga fissa: «Questo preventivo non è una fattura.»

**Rischio, non funzione: «trasformalo in fattura».** L'originale (fatture, DDT, stato «Fatturato»), Bookipi («trasformali in fatture con un solo tocco») e tutte e due le app di Sbu Invoice hanno il passaggio dal preventivo alla fattura. In Italia, dal 2024, la fattura tra soggetti IVA è elettronica per quasi tutti, forfettari compresi: un PDF fatto sul telefono non basta più come fattura. Il passaggio quindi non si può fare bene senza server e intermediario. Le conseguenze:

1. chi cerca «preventivi e fatture» scaricherà l'app e la troverà incompleta: possibili recensioni da una stella;
2. il passo successivo resta in un altro programma, che spesso è un servizio a pagamento.

Contromisure: scriverlo nella prima frase della scheda, nella pagina vuota e sul PDF; offrire «Duplica» ed «Esporta CSV delle voci», così le righe si incollano nel programma di fatturazione. Nelle 9 recensioni da 1-3 stelle lette per questo ticket nessuno chiede la fattura. Tra quelle di Sbu Invoice 13 su 30 chiedono campi fiscali italiani, ma parlano di fatture, non di preventivi.

## Recensioni da 1-3 stelle: cosa chiedono e cosa l'originale non fa

Il feed pubblico IT, letto fino a 10 pagine, ha restituito **7 recensioni da 1-3 stelle** per l'originale, 1 per Bookipi e 1 per Preventivi facili. Sono poche, quindi le aggiungo alle 30 di Sbu Invoice (`research/694831622/`, `research/1606911248/`) per i temi comuni.

| # | Problema | Prova | Cosa fa Sbu |
|---|---|---|---|
| 1 | **Diventata a pagamento di colpo**: «da gratuita a 230 € annui», «a pagamento dopo 3 soli preventivi», «abbonamento da 230 €/anno», «da 0 subito 100 euro», «non funziona più nulla» | 5 recensioni su 7, tutte sulle versioni 26.8.10-11 (agosto 2026) | Tutto gratis, senza limite di documenti |
| 2 | **La modifica non arriva nel PDF**: dopo aver modificato un preventivo salvato, l'anteprima e l'email mostrano ancora quello vecchio | 2 su 7 (v2.0.1-2.0.2) | Il PDF si rigenera sempre dai dati attuali, un test lo verifica |
| 3 | **Manca lo sconto percentuale sulla riga** | Bookipi, 1 | Sconto per riga, in % o in €, e sconto sul totale |
| 4 | **Si blocca con la schermata grigia quando aggiungi le voci** | Preventivi facili, 1 (app Flutter) | SwiftUI nativa; il test UI aggiunge 30 voci |
| 5 | Mancano campi italiani: P.IVA e codice fiscale del cliente, più aliquote | Sbu Invoice, 13 (sulle fatture) | P.IVA e CF del cliente, IVA per riga; ritenuta e bollo no (confine fiscale) |
| 6 | Dati persi con la sincronizzazione o dopo un aggiornamento | Sbu Invoice, 2 | Dati sul telefono, backup in un file, iCloud facoltativo |
| 7 | Manca «Duplica», manca la ricerca rapida dei clienti, servono prezzi con 3 decimali | Sbu Invoice, 1 ciascuno | Duplica, ricerca, prezzo unitario fino a 4 decimali |

## Punto 4: esiste un'app gratis pulita in Italia? **Confermato: no.**

Ho usato la ricerca dello Store IT (`preventivi`, `preventivo`, `preventivi artigiani`, `preventivi pdf`, 50 risultati ciascuna) e poi la scheda web di ogni app pertinente, per vedere gli acquisti in-app e l'etichetta privacy. Ecco le app con almeno 50 valutazioni e quelle senza acquisti in-app:

| App (id) | Valutazioni IT | Modello | Privacy |
|---|---|---|---|
| Fatture in Cloud (1442088141) | 13.807 | servizio cloud con accesso, niente IAP nell'app | dati collegati a te |
| Billdu (527885754) | 1.533 | IAP 7,99-27,99 €/mese, 119,99 €/anno | **ti monitora** (contatti), collegati a te |
| **Super Preventivi (1608148531)** | **1.368** | IAP 6,99-29,99 €/mese, 59,99-229,99 €/anno | **ti monitora** (identificativi), collegati a te, marketing |
| Invoice Simple (694831622) | 882 | IAP 11,99-19,99 €/mese | **ti monitora** (identificativi), collegati a te |
| Invoice2go (540236748) | 462 | IAP | collegati a te |
| Bookipi (1419627421) | 206 | IAP 14,99 €/mese, 149,99 €/anno; 3 documenti gratis | **ti monitora** (contatti, identificativi), collegati a te |
| Invoice Fly (1606911248) | 196 | IAP 8,99 €/settimana | **ti monitora** (identificativi) |
| Fattura e preventivo, SpeedSolutions (875169014) | 191 | IAP 5,99-16,90 €/mese | dati non raccolti |
| Preventivi facili (1613196709) | 168 | IAP 5,99 €/settimana, 9,99 €/mese, 69,99 €/anno | collegati a te |
| Zoho Invoice (413017364) | 72 | IAP, account Zoho | collegati a te |
| Stym (6749853242) | 61 | IAP 9,99 €/mese, 69,99 €/anno | dati non raccolti |
| Ernesto (1130447324) | 75 | niente IAP, ma è un marketplace di professionisti, non uno strumento | collegati a te, posizione |
| BillWiz (1571296372) | 12 | **a pagamento, 3,99 €**, sincronizzazione | collegati a te |
| Edy, Preventivi Edili (6817002912) | **7** | niente IAP | non collegati a te |
| Quotly (6756433966) | 4 | niente IAP | collegati a te, analisi |

Tutte le app generaliste con un pubblico vero (da 61 a 13.807 valutazioni) vendono un abbonamento o chiedono un account cloud. La più vicina a «pulita» è Edy: niente acquisti in-app, dati non collegati all'utente, ma ha **7 valutazioni** ed è solo per l'edilizia (prezzari regionali). Non esiste un'app di preventivi gratis, senza account e senza abbonamento, con più di 7 valutazioni in Italia. Sullo Store IT la voce del tracciamento si chiama «Dati utilizzati per monitorarti». Ce l'hanno 6 delle 21 schede lette: l'originale, Invoice Simple, Invoice Fly, Bookipi, Billdu e Fattura Elettronica Preventivi (6462679827). Le app più scaricate della nicchia, oltre all'abbonamento, ti tracciano. (Corretto dopo il QA in SBU-512: la prima versione cercava l'etichetta sbagliata.)

## Nome e accento

| Proposta | Pro | Contro |
|---|---|---|
| **Sbu Preventivi** | La parola che cercano in Italia; nome provvisorio già usato nei ticket | In inglese non si capisce; è lungo per l'icona («Sbu Preventivi» è troncato sotto l'icona) |
| **Sbu Quote** (raccomandata) | Corto come Fuel, Find, Habits; si legge in tutte e due le lingue dello Store; sotto l'icona ci sta | «Quote» in italiano non dice niente: la parola «Preventivi» va nel sottotitolo IT |
| **Sbu Stima** | Italiano, corto | Ambiguo (stima immobiliare, stima dei danni); le parole chiave non sono quelle che cercano |

**Raccomandazione: Sbu Quote.** Nome sull'App Store IT «Sbu Quote: preventivi in PDF», sottotitolo «Clienti, voci, IVA, firma». In EN «Sbu Quote: estimates in PDF». La parola cercata in Italia sta nel nome della scheda e tiene il peso ASO, mentre il nome dell'app resta corto come le altre Sbu. Da verificare su App Store Connect al momento di creare l'app: il nome deve essere libero.

**Accento:** gli accenti sono una famiglia OKLCH (L 0,52 light e 0,76 dark, C ≤ 0,15), quindi lo spazio libero si cerca in OKLCH, non in HSL. Ho cercato il punto, su L 0,52, più lontano da tutti i 40 accenti di `tokens.json` (distanza nel piano a/b di OKLab), tra quelli che restano nel gamut sRGB sia light sia dark. Il risultato è **tinta 326°, C 0,11**:
- `accent-quote` **#89518b** (light), malva «timbro a inchiostro»: contrasto 5,36:1 su `paper` (#f6f6f2);
- `dark` **#d698d7** (L 0,76).

I vicini più prossimi sono Clean, Moon e Chats, a 0,044. Nella palette di oggi la distanza mediana dal vicino più prossimo è 0,027: questo accento è più staccato della media. Anche il buco di tinta più largo, 15,8° tra Chats (318°) e Clean (334°), porta a 326°. Il buco Tags-Authenticator non c'è, perché Subscriptions sta a 250°. `accent-on-ink` e il controllo WCAG li fa `sync_tokens.py`. È una modifica ai token: va in un ticket a parte e Matteo lo deve sapere. (Corretto dopo il QA in SBU-512: la prima proposta, #2d7d12, era calcolata in HSL e in OKLCH cadeva su Habits.)

## Stima: **6-8 giorni** (confermo la tua forbice, ma parto da 6, non da 5)

Già pronto nel repo: PDF con `UIGraphicsPDFRenderer` (Sbu Meds, `Report/ReportPDF.swift`), campi con importi e `Decimal` (Sbu Fuel, `Units/Money.swift`, `FuelUps/NumberField.swift`), elenco con `PhotosPicker` (Grid), shell, Impostazioni, icona, slide.

| Lavoro | Giorni |
|---|---|
| Modello SwiftData (Attività, Cliente, Voce di catalogo, Preventivo, Riga) e calcolo dei totali con test (IVA per aliquota, sconti, arrotondamenti) | 1,5 |
| Elenco, editor del preventivo, cliente e catalogo | 1,5 |
| PDF A4 su più pagine, logo, firma PencilKit, anteprima, condivisione e stampa | 1,5 |
| Backup in file, dati di esempio, stato derivato (Scaduto), Duplica | 0,5 |
| Test UI, audit di accessibilità, IT/EN, anteprime light e dark | 1 |
| Icona, slide, metadati, privacy | 1-2 |

Il rischio di sforare sta nel PDF su più pagine con descrizioni lunghe e nella resa con Dynamic Type grande nell'editor.
