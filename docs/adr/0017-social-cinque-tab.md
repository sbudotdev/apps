# Sbu Social: cinque tab come SocialLite

> **Superato in parte il 3/12/2026:** la 1.0 ridotta ha quattro tab, senza Sonno, e tre Piattaforme. Vedi l'aggiornamento in fondo.

Sostituisce ADR-0001 solo per Sbu Social. L'app è una `TabView` nativa dentro `SbuTabShell` con cinque tab nell'ordine di SocialLite, il suo **Originale**: **Sonno** (`moon.zzz`), **Statistiche** (`chart.bar`), **Home** (`house`), **Blocco** (`shield`) e **Impostazioni** (`gearshape`), l'ultima, aggiunta dalla shell come in ADR-0012. L'app si apre su Home, la tab centrale, che è la **Schermata strumento**.

Ogni tab ha al massimo una **Cifra**: Home i minuti di oggi in Sbu Social, Statistiche la media al giorno degli ultimi 7 giorni, Sonno le ore della fascia di sonno, Blocco quante app sono schermate; Impostazioni nessuna. Il **Punto fermo** è pieno solo dove qualcosa è compiuto (Home sotto il **Limite di tempo**, Sonno attivo, **Schermo** attivo), altrimenti è in attesa. Aprire una **Piattaforma** da Home la porta a schermo intero senza tab bar, con in alto la striscia del cronometro e dei contatori, il ritorno e il menu della piattaforma, messo dove non copre i controlli del sito.

Motivo: Sbu Social è la stessa app di SocialLite, gratis (decisione del 21/10, parità con l'originale). Sonno, Statistiche e Blocco sono aree allo stesso livello della Home e chi arriva da SocialLite le trova dove le aspetta. Alternativa scartata: una sola `NavigationStack` con Sonno, Statistiche e Blocco dietro righe della Home, che rompe la parità; e i nomi del primo piano (Oggi, Social, Routine), che la rompevano anch'essi. Il rischio di copia (linea guida 4.1) resta coperto da grafica, icona, nome e screenshot Quaderno, non dalla struttura. Nessun'altra app può usare questa eccezione senza un nuovo ADR.

**Aggiornamento 3/12/2026 (1.0 ridotta, scelta di Matteo).** La 1.0 esce con tre Piattaforme (Instagram, TikTok, YouTube) e quattro tab: Statistiche, Home, Blocco, Impostazioni. Il Sonno esce dalla 1.0; il focus passa in Blocco. Le Regole delle altre Piattaforme e il Sonno restano nella storia di git per una versione successiva.
