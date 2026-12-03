# Stato di sbu.dev — 28 novembre 2026

Fotografia del 23/11 alle 23:00. Gli stati App Store Connect sono letti dall'API (chiave `ASC_*`, sola lettura) il 23/11 alle 22:50; il resto viene da GitHub e dai ticket indicati riga per riga. Sostituisce la versione del 22/11. Aggiornata il 28/11 per l'uscita di Sbu Squares: stati letti dall'API ASC e dal lookup pubblico (`itunes.apple.com/lookup?id=6838484975&country=it`) il 28/11 ([SBU-490](/SBU/issues/SBU-490)).

## In una frase

Sullo Store ci sono 10 app, tutte alla versione nuova (Sbu Squares 1.0, il primo gioco, uscita il 28/11; Sbu Habits 1.1 e Sbu Chats 1.0 uscite il 24/11; Level 1.2 approvata il 23/11). In revisione: Sbu Prompter 1.0, Mac e iPhone (build 7, inviata il 27/11). Resta fuori solo Speed. La CI di questo repo è spenta dal 23/11 sera, su richiesta di Matteo.

## 1. Sullo Store oggi

| App | Versione in vendita (build) | Fonte |
|---|---|---|
| Sbu Subscriptions | **2.1.0** (7) | API ASC 23/11 |
| Sbu Scanner | **2.0.1** (4) | API ASC 23/11 |
| Sbu Find | **1.0** (3) | API ASC 23/11 |
| Sbu Clean | **1.1** (7) | API ASC 23/11 |
| Sbu Moon | **1.1** (4), uscita il 22/11 | API ASC 23/11, [SBU-324](/SBU/issues/SBU-324) |
| Sbu Noise | **1.1** (5), uscita il 22/11 | API ASC 23/11, [SBU-324](/SBU/issues/SBU-324) |
| Sbu Level | **1.2** (7), approvata il 23/11 | API ASC 23/11 |
| Sbu Chats | **1.0** (5), uscita il 24/11 (Apple ID 6823369633) | API ASC 24/11 |
| Sbu Habits | **1.1** (7), uscita il 24/11 dopo i rifiuti del 14/10 e del 23/11 (Apple ID 6821963612) | API ASC 25/11 |
| Sbu Squares (primo gioco) | **1.0** (2), inviata il 26/11, uscita il 28/11, gratis (Apple ID 6838484975) | API ASC e lookup pubblico 28/11, [SBU-490](/SBU/issues/SBU-490) |

Fuori dallo Store: **Sbu Seasons** (Mac) **2.3.0** (13), .dmg notarizzato, release `v2.3.0` in [sbudotdev/seasons](https://github.com/sbudotdev/seasons); **Sbu Prompter** (Mac) **1.0.1**, release `prompter-1.0.1` di questo repo.

## 2. In revisione

| App | Versione (build) | Inviata | Nota |
|---|---|---|---|
| Sbu Prompter (Mac + iPhone) | 1.0 (7) | 27/11 | `WAITING_FOR_REVIEW` (API ASC 28/11), [SBU-424](/SBU/issues/SBU-424) |

## 3. Tutte le altre app, una riga ciascuna

Ogni app è su `main`, tranne ZTL. "Prossimo passo" è l'unica cosa che sblocca l'app.

### Ancora respinta

| App | ASC (API 23/11) | Prossimo passo | Fonte |
|---|---|---|---|
| Speed | 1.1 (2) agganciata, build 6 caricata; rifiuto 4.3 del 14/10 non risolto | telefonata con Apple (Matteo), poi piano B: build nuova con la nota "could a human look at this app?" | [SBU-263](/SBU/issues/SBU-263) |

### Su TestFlight o pronte su ASC, non inviate

| App | ASC (API 23/11) | Manca | Fonte |
|---|---|---|---|
| Prompter (Mac + iPhone) | 1.0 macOS e iOS WAITING_FOR_REVIEW dal 27/11, build **1.0 (7)** dal branch `paperclip/SBU-424` (correzioni del telecomando: stato subito dopo i comandi, riconnessione alla riapertura delle app, tempo che segue il testo). Il primo invio del 26/11 è stato annullato | esito di App Review; unire [apps#102](https://github.com/sbudotdev/apps/pull/102) | [SBU-424](/SBU/issues/SBU-424) |
| Fuel | 1.0 (5) PREPARE_FOR_SUBMISSION, moduli e App Privacy fatti | invio nello slot | [SBU-282](/SBU/issues/SBU-282) |
| Inventory | 1.0 (4) PREPARE_FOR_SUBMISSION | invio nello slot | [SBU-305](/SBU/issues/SBU-305) |
| ZTL | 1.0 PREPARE_FOR_SUBMISSION, nessuna build agganciata (build 2 del 01/11) | vive sul branch `app/ztl`, fuori calendario | API ASC 23/11 |

### Scritte, mai su ASC

| App | Manca |
|---|---|
| Shrink, Grid, Tidy, Libretto | test sul device, record ASC, TestFlight |
| Meds | test del task in background sul device, record ASC, TestFlight |
| Intruso (gioco) | icona definitiva con Gemini (credito finito), campione di due categorie per lingua approvato da Matteo, record ASC, pagina sul sito; codice in [SBU-523](/SBU/issues/SBU-523) |
| Remote | prova su una TV vera, richiesta entitlement multicast (Matteo, `docs/remote-multicast-entitlement.md`), record ASC |

### Pianificate, non iniziate

Cycle, Knit, Cast, Image, Gif, Tags, Chores, Reader.

**Preventivi**: spec approvata, codice quando la coda si accorcia ([SBU-500](/SBU/issues/SBU-500), approvato in [SBU-504](/SBU/issues/SBU-504)).

## 4. Calendario degli invii

Un'app nuova a settimana ([SBU-275](/SBU/issues/SBU-275)). **Ogni invio va approvato a parte.** Aggiornato il 28/11 dal Lead ([SBU-490](/SBU/issues/SBU-490)): Squares è uscita prima e Prompter è già in revisione, quindi il 7/12 va a Sbu Fuel e Sbu Inventory sale al 14/12. Dopo Inventory l'ordine viene dalla ricerca del 29/11 ([SBU-500](/SBU/issues/SBU-500)), approvato da Matteo in [SBU-504](/SBU/issues/SBU-504). Remote resta fuori calendario finché non c'è il permesso multicast.

| Settimana | App |
|---|---|
| 23/11 | Sbu Chats e Sbu Habits (uscite il 24/11); Sbu Squares (inviata il 26/11, uscita il 28/11) |
| 30/11 | Sbu Prompter (inviata in anticipo il 27/11, in revisione) |
| 7/12 | Sbu Fuel |
| 14/12 | Sbu Inventory |
| 21/12 | Sbu Grid |
| 28/12 | Sbu Libretto |
| 4/1 | Sbu Meds |
| 11/1 | Sbu Tidy |
| 18/1 | Sbu Shrink |
| quando arriva il permesso multicast | Sbu Remote |

## 5. Repo, CI e strumenti

- **CI spenta**: il workflow `CI` è disattivato dal 23/11 sera (`gh workflow disable CI`), su richiesta di Matteo. Per riaccenderlo: `gh workflow enable CI -R sbudotdev/apps`. Finché è spenta, prima di ogni merge si lanciano i test in locale.
- **Ultimo stato della CI su `main`**: rossa su SbuHabits per i timeout dell'audit di accessibilità («Audit failed to complete in time»). [apps#96](https://github.com/sbudotdev/apps/pull/96) aggiunge il riprova per Habits, Moon e Speed (come #92 per Noise), unita ma mai girata su `main`. Restano due test di Moon che non sono timeout: `testToolScreenShowsTheFigureAndPassesTheAccessibilityAudit` e `testPhaseAlertsInSettings` ([SBU-279](/SBU/issues/SBU-279)).
- **Simulatori di questo Mac**: reinstallati da zero il 23/11 (iOS 27.0, iOS 27.1, watchOS 27.0). iOS 27.1 supporta solo «iPhone Duo»: «Incompatible device» su iPhone 17 con 27.1 è normale. I test (`run_tests(devices: ["iPhone 17"])`) girano su iOS 27.0.
- **Numeri di build**: `CURRENT_PROJECT_VERSION` in `project.yml` è l'ultima build caricata per Chats, Fuel, Habits, Inventory, Level, Moon, Noise, Speed, Squares. Prompter (`fastlane upload`, [apps#88](https://github.com/sbudotdev/apps/pull/88)) e le app su `fastlane beta` (Clean, Find, Scanner, Subscriptions) prendono il numero dall'ultima build su App Store Connect e il valore locale non conta: per Prompter la prossima build è la 8.
- **PR aperte**: [apps#102](https://github.com/sbudotdev/apps/pull/102) (telecomando di Prompter, bozza, [SBU-424](/SBU/issues/SBU-424)), da cui viene la build 7 in revisione. Il 23/11 sera sono state unite [apps#88](https://github.com/sbudotdev/apps/pull/88) (Prompter verso l'App Store: `fastlane upload`, screenshot, note per la review; 88 test Mac e 26 iOS verdi in locale) e [apps#93](https://github.com/sbudotdev/apps/pull/93) (piano di crescita Instagram, QA in [SBU-406](/SBU/issues/SBU-406); il reel di Seasons che contiene è annullato).

## 6. Gli altri due rami

- **Giochi**: ADR-0015. Squares 1.0 (build 2) in vendita dal 28/11, gratis: [App Store](https://apps.apple.com/it/app/sbu-squares/id6838484975). Uno al mese dopo Squares: Tiles, Sudoku, «canta al contrario», Impostore, Arrows, Sort, Solitaire, Words (nomi dei due nuovi provvisori, [SBU-500](/SBU/issues/SBU-500)). Prima «canta al contrario», perché è una moda e può passare.
- **Software**: ADR-0016. **Sbu Commerce v0.1.0** pubblicata il 23/11 in [sbudotdev/commerce](https://github.com/sbudotdev/commerce) (MIT, CI verde): catalogo, ricerca, carrello anonimo e storefront di riferimento con `docker compose`. Il lavoro continua nella privata `commerce-dev` ([SBU-358](/SBU/issues/SBU-358)). Sul sito `/software/commerce` dice ancora «In costruzione»: la correzione è [site#16](https://github.com/sbudotdev/site/pull/16).

## 7. Marketing

- **Instagram @sbu_dev**: foto profilo, copertine, 3 post di apertura e bio in inglese ([SBU-386](/SBU/issues/SBU-386)). Le 5 Storie in evidenza le pubblica Matteo (istruzioni in SBU-386). Piano di crescita in `marketing/`.
- **Lancio di Sbu Commerce**: post per LinkedIn, Bluesky e X approvati da Matteo, escono **mercoledì 25/11 alle 9:00** e li pubblica lui ([SBU-363](/SBU/issues/SBU-363)). Dopo l'uscita vanno registrati in `marketing/log.md`.
- **Reel di Sbu Seasons**: annullato il 23/11, manca la registrazione di Matteo ([SBU-404](/SBU/issues/SBU-404)).
- Piano 12 mesi in `marketing/plan.md`. Deciso e chiuso: niente newsletter (solo RSS), niente GitHub Sponsors, un Show HN per app. Metà dicembre: lancio della collezione (Show HN + Product Hunt).

## 8. Cosa serve da te (Matteo)

1. Il 25/11 alle 9:00: i post di lancio di Sbu Commerce.
2. Squares è in vendita dal 28/11: post di lancio approvato il 29/11, lo pubblichi tu (testo in `marketing/squares/lancio.md`). Prompter si prova dall'invito arrivato sulla tua email.
3. La telefonata con App Review per Speed ([SBU-263](/SBU/issues/SBU-263)).
4. L'ok a ogni invio del calendario, uno alla volta.
5. Il token nuovo `ntfy_token` nei Secrets di Paperclip: finché manca, gli agenti non mandano notifiche (401).
6. Le 5 Storie in evidenza su Instagram.
7. Richiesta entitlement multicast per Remote, quando vuoi riprenderla.

## 9. Cosa NON fare adesso

- Nessuna app nuova (Cycle e le pianificate restano ferme) finché la coda "pronte su ASC" non si svuota. Eccezione approvata il 29/11 ([SBU-504](/SBU/issues/SBU-504)): le tre spec (Preventivi, «canta al contrario», Impostore) e la funzione «espelli l'acqua» in Sbu Noise, che come aggiornamento non occupa lo slot.
- Un invio a settimana: la regola tiene lontano il 4.3.
- Niente merge senza test locali verdi finché la CI è spenta.

## 10. Pulizia in sospeso

- ~30 branch `worktree-agent-*` locali e i branch `app/*` già fusi: si possono cancellare.
- `Apps/SbuDuo` è un residuo non tracciato (Duo vive sul branch `duo`).
- La tabella stati e il calendario di `docs/factory.md` vanno allineati a questo file o tolti.
