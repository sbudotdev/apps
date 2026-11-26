# Sbu Binder: catalogo delle carte nel bundle, riconoscimento sul dispositivo

**Stato: Proposto** da Claude il 26/11/2026, da accettare da Matteo.

Sbu Binder cataloga carte collezionabili fisiche, a partire da Disney Lorcana. Funziona senza rete: il catalogo è dentro l'app e la fotocamera riconosce le carte sul telefono. Altri giochi arriveranno come altri pack, ma non adesso.

## Decisione

- **Fonte: LorcanaJSON** (lorcanajson.org). È l'unica con l'italiano: dal set 3, perché i set 1 e 2 non sono mai stati stampati in italiano. Pubblica un file unico per lingua (EN, FR, DE, IT) con MD5. Lorcast ha solo l'inglese e nessun download unico. Il codice di LorcanaJSON è MIT. Per dati e immagini non c'è una licenza, solo la dicitura "used under Ravensburger's Community Code Policy", con il divieto di far pagare. Le immagini vengono dal sito ufficiale delle carte di Ravensburger (`api.lorcana.ravensburger.com`), indicato da LorcanaJSON. Matteo ha deciso di includerle, il 26/11, a condizione di mostrare una dicitura "app non ufficiale".
- **Catalogo: un file SQLite in sola lettura nel bundle**, costruito da `Tools/cards/build_lorcana.py` e rieseguibile a ogni set nuovo. Il file contiene:
  - una riga per carta, con il codice univoco di LorcanaJSON (lo stesso in ogni lingua), la miniatura HEIC larga 300 px a qualità 0,35 e il feature print;
  - una riga per carta e lingua, con il record completo della fonte compresso in DEFLATE: tutti i campi in tutte le lingue, anche quelli che l'app oggi non mostra;
  - FTS5 sui nomi, in tutte le lingue.

  Peso misurato: 76,8 MB, di cui 47,1 di miniature. Il file è in `.gitignore`, perché il repo è pubblico e contiene immagini protette.
- **Identificazione dalla riga stampata in basso** (`127/204 • IT • 5`), non dal nome. Il pack legge la riga e ne ricava una chiave senza la lingua (`127/204|5`). La chiave appartiene alla stampa, non alla carta: alcune promo hanno un numero di set diverso per ogni lingua (`11/P3 • EN • 9` contro `11/P3 • FR • 1`). Due carte condividono la stessa riga (Moana e Vaiana, `26/P2 • 7`): in quel caso l'app chiede quale delle due è.
- **Feature print: Vision revisione 2, calcolati al build su un Mac.** Al primo avvio l'app ne ricalcola alcuni sul telefono e controlla che ogni miniatura ritrovi sé stessa. Se il controllo fallisce, li ricalcola tutti sul telefono una volta sola, in background, e li tiene in Application Support. Sul simulatore Vision non produce feature print reali, quindi il confronto tra Mac e telefono si può verificare solo su un dispositivo.
- **Un pack per gioco** (`GamePack`): catalogo, regioni della riga, regione dell'illustrazione, lettura della riga, lingue, finiture. Collezioni e pipeline di scansione non conoscono il gioco: una voce salva `game`, `cardID`, `language`, `finish` e la quantità. Niente download né gestione dei pack.
- **Dicitura non ufficiale** in un solo testo: un avviso al primo avvio, nelle Impostazioni, in ogni scheda carta e nella descrizione dell'App Store. Niente loghi Disney o Lorcana nell'icona (un raccoglitore inciso) né nel nome.
- La preview della fotocamera è contenuto dell'utente, non una superficie scura del design: lo scanner tiene i suoi pannelli su `paper`. Al posto della cifra grande c'è un contatore compatto, che altrimenti coprirebbe la carta inquadrata.

## Conseguenze

- Prima del primo build bisogna lanciare `python3 Tools/cards/build_lorcana.py`. Senza il catalogo l'app si apre, ma non trova carte.
- Ravensburger e Disney possono chiedere di togliere le immagini a loro discrezione. Le immagini nel bundle si tolgono solo con un aggiornamento dell'app: in quel caso il fallback è un catalogo solo testo, con lo stesso script senza miniature e senza riconoscimento dall'illustrazione.
- Ogni set nuovo richiede di rieseguire lo script e pubblicare una nuova versione.
