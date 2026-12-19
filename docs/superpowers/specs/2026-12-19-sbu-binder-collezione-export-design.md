# Sbu Binder: una collezione, export per vendere — design

**Stato: approvato il 19/12/2026.** Schermate approvate da Matteo lo stesso giorno: [Sbu Binder, schermate](https://claude.ai/artifact/JEhGfcpvX4Afwsuxj9fbiJ) (link privato). Le differenze rispetto alle schermate sono elencate in fondo.

## Cosa cambia

Sbu Binder diventa lo specchio esatto delle carte Lorcana che possiedi, pronto da esportare per venderle. Tre azioni: guardare, aggiungere, esportare. Parte dall'app che c'è già (scanner, ricerca, catalogo nel bundle, pagina del set) e resta su iPhone.

Regole che non cambiano: gratuita, senza account, senza chiamate di rete dell'app, senza dipendenze esterne, con la dicitura di app non ufficiale (ADR-0026).

## Dati

Schema V2. `CardCollection` sparisce: la collezione è l'insieme di tutte le Voci.

`CollectionEntry`:

| Campo | Note |
|---|---|
| `game`, `cardID`, `language`, `finish` | come oggi |
| `condition` | `MT`, `NM`, `EX`, `GD`, `LP`, `PL`, `PO`; predefinita `NM` |
| `quantity`, `updatedAt` | come oggi |
| `price` | `Decimal?`, euro per copia; vuoto = vale il prezzo della rarità |

Una Voce è unica per gioco, carta, lingua, finitura e condizione. CloudKit non ammette attributi unici, quindi l'unicità la garantisce `CollectionStore`.

**Migrazione V1 → V2.** Tutte le collezioni confluiscono in una. Le Voci uguali si uniscono sommando le quantità; tutte diventano Near Mint. Nessuna copia va persa: il totale prima e dopo la migrazione deve coincidere, e un test lo verifica.

**Unione dei duplicati.** Con iCloud, due dispositivi possono creare la stessa Voce. All'avvio e a ogni modifica in arrivo, le Voci uguali si uniscono sommando le quantità. Il prezzo che resta è quello della Voce modificata per ultima.

## Catalogo

`Tools/cards/build_lorcana.py` aggiunge:

- per carta: ID Cardmarket, URL, espansione Cardmarket e numero di versione (`V1`, `V2`…) presi da `externalLinks`; finiture esistenti, prese da `foilTypes`. 570 carte esistono solo foil e 122 solo normali: l'app propone soltanto le finiture che esistono;
- i mazzi iniziali, dai file `decks/allDecks.zip` di LorcanaJSON: gruppo, nome per lingua, colori, carte con quantità e foil. Tutte le carte dei mazzi sono già nel catalogo.

L'elenco mostra i mazzi da gioco, non i pacchetti premio né il mazzo scenario di Ursula. In italiano sono 24; per i set 11 e 13 la fonte non ne ha. Dove manca il nome italiano, il mazzo prende quello dei suoi colori: "Ambra e Smeraldo".

## Guardare

- **Tutte**: cifra = copie totali, sotto il numero di carte diverse, poi i set con almeno una carta.
- **Mancanti**: cifra = carte che mancano nei set iniziati, promo escluse. Toccando un set si apre la sua pagina, con la cifra di quel set.
- **Doppioni**: cifra = copie oltre quelle da tenere. "Copie da tenere" va da 1 a 4 e vale per carta, contando insieme lingue, finiture e condizioni. Si tengono per prime le foil, poi le copie in condizione migliore, poi quelle nella lingua dell'app.
- **Foil**: cifra = copie foil. Stessa griglia.
- **Cerca**: filtra la collezione per nome, in tutte le lingue del catalogo.
- **Carta**: una riga per Voce con quantità, condizione e prezzo. "Aggiungi un'altra versione" chiede lingua, finitura e condizione. Il link apre la pagina Cardmarket della carta in Safari.

## Aggiungere

- **Scansiona**: lo scanner di oggi, con "Salva da sola" acceso di default. Ogni carta entra come Near Mint. "Annulla" toglie l'ultima, "È foil" la corregge.
- **Cerca per nome**: la ricerca di oggi, più la condizione.
- **Mazzo iniziale**: scegli la lingua e il mazzo; tutte le carte entrano insieme, foil comprese. Dopo l'aggiunta un avviso offre "Annulla", che toglie l'intero mazzo.
- **Importa un file**: legge il Foglio completo esportato da Sbu Binder. Se la collezione non è vuota chiede se aggiungere le copie o sostituire la collezione. La sostituzione chiede conferma e dice quante copie cancella. Le righe non valide si elencano prima di importare.

## Esportare

Tre passi: che cosa e per dove, prezzi, file.

**Prezzi.** Un prezzo per rarità, ricordato per la volta dopo, per Comune, Non comune, Rara, Super rara e Leggendaria. Enchanted, Epica, Iconica e Speciale valgono troppo diverso tra loro: il prezzo si dà carta per carta. "Rivedi carta per carta" elenca le copie in uscita e permette di cambiarne quantità e prezzo o di escluderle. Le carte senza prezzo restano fuori dai file per la vendita e la schermata dice quante sono. Il Foglio completo non richiede prezzi: salta quel passo.

**Condizione.** Ogni copia esce con la sua. Il passo Prezzi permette di cambiare in blocco quelle rimaste Near Mint, solo per i file.

Esportare non toglie niente dalla collezione.

### Un esportatore per sito

Ogni formato sta in un suo tipo, dietro lo stesso protocollo: riceve le righe da vendere e restituisce i file. Il modello non conosce i siti.

| Destinazione | File | Colonne |
|---|---|---|
| Cardmarket | uno per espansione Cardmarket, con normali e foil separate | `name, quantity, price, language, condition, comment` |
| CardNexus | uno solo | ID Cardmarket, quantità, espansione, finitura, condizione, lingua, prezzo |
| Foglio completo | uno solo | tutti i campi della Voce, più nome, set, numero e rarità |

I file sono CSV in UTF-8 con la virgola come separatore e il punto nei decimali: l'estensione legge `0,10` come zero. Si condividono tutti insieme con il foglio di condivisione di iOS.

### Cardmarket: il rischio dei nomi uguali

Cardmarket non offre un caricamento CSV. Si usa l'estensione per browser [cardmarket-bulk-import](https://github.com/PedroPerpetua/cardmarket-bulk-import), che compila la pagina di vendita in blocco, 100 carte alla volta. Dal suo codice:

- abbina le carte **solo per nome**, in modo approssimato;
- per Lorcana **non imposta la foil**: per questo le foil hanno un file a parte, e la casella si spunta a mano.

Nel catalogo 382 nomi compaiono più volte nella stessa espansione, per 770 carte: quasi sempre la versione normale e la Enchanted. Uno scambio metterebbe in vendita una Enchanted al prezzo di una carta normale.

**Prova prima di scrivere codice.** Matteo carica un CSV di prova sul suo account Cardmarket, controlla la pagina compilata e non pubblica nulla. Il file contiene una comune, una carta con la sua Enchanted e una foil. I nomi ripetuti portano la versione, per esempio `Hades - King of Olympus (V.1)`.

- Se ogni riga finisce sulla carta giusta, i file usano quel formato.
- Altrimenti le carte con nome ripetuto restano fuori dai file e compaiono in "Da inserire a mano", con il link alla loro pagina Cardmarket.

Una coppia, "What Else Can I Do?" di Wilds Unknown, non ha una versione nel link di Cardmarket: va sempre a mano.

Vanno sempre a mano anche le carte con un nome simile a quello di un'altra della stessa espansione, come "Lantern" e "Rose Lantern", e tre carte V.2 che l'estensione scambia per la loro V.1: 19 in tutto (ADR-0027).

In entrambi i casi la schermata finale ricorda di controllare la pagina prima di pubblicare.

### CardNexus

L'import accetta gli ID Cardmarket e le colonne si associano a mano. La loro guida non dice se accetta l'italiano per Lorcana, né quali finiture: va provato con un file di tre carte. Per mettere in vendita serve un profilo venditore verificato. Importare due volte lo stesso file raddoppia le quantità, e l'app lo dice. 6 carte non hanno un ID Cardmarket: restano fuori e vengono elencate.

## iCloud

Interruttore "Backup su iCloud" nella prima schermata vuota e nelle Impostazioni, spento di default (ADR-0008). Stesso meccanismo di Sbu Subscriptions: database privato CloudKit `iCloud.dev.sbu.binder`, attivo alla riapertura dell'app, avviso se l'iPhone non ha un account iCloud. Spegnerlo lascia i dati sul telefono.

Prima dell'uscita servono il contenitore iCloud sull'account sviluppatore e lo schema CloudKit in produzione.

## Errori

- Catalogo assente: la collezione resta leggibile e l'export verso i siti è disattivato.
- Carta non più nel catalogo: resta nella collezione e nel Foglio completo, mostrata con il suo codice.
- Scrittura di un file fallita: l'app lo dice e non condivide file parziali.
- Migrazione fallita: il database originale non viene toccato e l'app mostra l'errore invece di aprirsi vuota.

## Test

- Swift Testing: migrazione (totale invariato), unione dei duplicati, doppioni con copie da tenere, prezzi (Voce, poi rarità, poi esclusa), ogni esportatore confrontato con un file atteso, andata e ritorno del Foglio completo, mazzo aggiunto e annullato, compatibilità del modello con CloudKit.
- Script del catalogo: ogni carta dei mazzi esiste; nessuna carta resta senza finiture.
- XCUITest con controllo di accessibilità: primo avvio, scansione, mazzo, doppioni fino ai file.
- A mano, sull'iPhone di Matteo: scanner e iCloud.

## Ordine di lavoro

1. Prova Cardmarket e CardNexus con file scritti a mano. Il risultato fissa il formato dei nomi.
2. Catalogo: ID, versioni, finiture, mazzi.
3. Schema V2, migrazione, una collezione sola.
4. Export completo per Cardmarket, dai doppioni al file condiviso.
5. Prezzi, CardNexus, Foglio completo e import.
6. Filtri, scheda carta, mazzi iniziali.
7. iCloud.

Con il codice si aggiornano anche `CONTEXT.md` ("Collezione" diventa una sola, "Voce" comprende la condizione, entrano "Condizione" e "Doppione") e un nuovo ADR sulla collezione unica e sugli esportatori.

## Fuori da questa versione

- CardTrader: il formato non è verificato. Si aggiunge come altro esportatore.
- Vinted: il caricamento automatico è riservato ad aziende autorizzate.
- Prezzi di mercato automatici: richiedono la rete.
- Mac, iPad, altri giochi, import da altre app, mazzi da gioco, storico delle vendite.

## Differenze rispetto alle schermate

- Scheda carta: il prezzo è per versione, non uno per carta, perché normale e foil valgono diverso.
- Importa un file: solo il Foglio completo di Sbu Binder, non un CSV qualsiasi.
- Prezzi: compaiono il numero di carte senza prezzo e le rarità da prezzare a mano.
- File pronti: può comparire l'elenco "Da inserire a mano".
- Mazzi iniziali: si sceglie anche la lingua.
