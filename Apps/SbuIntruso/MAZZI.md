# Mazzi di Sbu Intruso: guida per chi scrive

Le parole sono il cuore del gioco e la cosa che le altre app fanno pagare. Le scriviamo noi, da zero, senza aprire liste di altre app o siti. Fonte: `research/niches/impostore.md` §8.

## File

- Una categoria per lingua: `SbuIntruso/Decks/<id>.<it|en>.json`

  ```json
  { "id": "food", "title": "Cibo", "symbol": "fork.knife",
    "words": [ { "word": "pane", "hint": "forno" } ] }
  ```

- Le domande: `SbuIntruso/Decks/questions.<it|en>.json`, 100 per lingua, id `q001`…`q100`

  ```json
  [ { "id": "q001", "crew": "Quante ore dormi di notte?", "impostor": "Quante ore passi al telefono in un giorno?" } ]
  ```

- JSON con `ensure_ascii` spento (lettere accentate vere), indentazione di 2 spazi.

## Regole per le parole

1. **50 parole per categoria**, comuni: un ragazzo di 10 anni le conosce. Contenuti 4+: niente alcol, armi, sesso, politica, religione, morte, droghe. Le feste del calendario (Natale, Pasqua, Halloween, Thanksgiving) restano: si giocano come ricorrenze, non come religione.
2. Niente marchi, persone vere, titoli di film, libri, canzoni o giochi, personaggi protetti (niente Pinocchio di Disney, Pokémon, Lego, Barbie).
3. Parole in minuscolo, anche i nomi delle feste («natale», «christmas»; in inglese resta maiuscolo solo il pronome «I», come in «I spy»), al singolare quando si può, senza articolo. Al massimo 24 caratteri. Le parole di più termini vanno bene («ferro da stiro», «ice cream»).
4. **Una parola non si ripete nella stessa lingua**, nemmeno in categorie diverse: controlla gli altri file prima di usarla.
5. **L'inglese non è una traduzione**, né nelle parole né negli indizi. Stessi id di categoria, ma parole e associazioni del posto, americane o inglesi: «s'more» sì, «arancino» no; «popcorn» → «movies», non «cinema» tradotto da «cinema».
6. Nello stesso mazzo niente quasi sinonimi che al tavolo non si distinguono («bambola» e «bambolotto», «burattino» e «marionetta»): tienine una.

## Regole per l'indizio

L'indizio lo vede solo l'intruso, se il gruppo lo tiene acceso. Serve a bluffare: deve far capire il campo, non la parola.

- Una parola sola (al massimo due), vicina alla parola segreta: un luogo, un uso, una cosa che le sta accanto («miele» → «ape», «aglio» → «vampiro»).
- **Non** un sinonimo, **non** il nome della categoria, **non** una parte della parola né una parola che la contiene («olio» → «oliva» no: stessa radice).
- Non troppo preciso: con l'indizio un intruso sveglio deve poter dire qualcosa di credibile, non indovinare la parola al primo colpo. «gelato» → «cono» è al limite; «gelato» → «estate» è meglio.
- Il test controlla le regole meccaniche (contiene, è contenuta, è il titolo); le altre le controlla chi rivede.

## Regole per le domande

- Tutti rispondono a `crew`, l'intruso a `impostor`. **Le risposte devono essere dello stesso tipo** (un numero, un luogo, un nome, un colore, un'età, un animale), così la risposta dell'intruso si confonde.
- Le risposte devono restare plausibili per l'altra domanda: «Quante ore dormi?» / «Quante ore passi al telefono?» funziona perché 7 va bene per entrambe.
- Domande personali leggere, adatte a un gruppo misto e a ragazzi: niente soldi, peso, amore, salute, politica, religione.
- Seconda persona singolare, finiscono con «?». In inglese scritte da zero, non tradotte.

## Le 24 categorie

Gli id sono uguali nelle due lingue. Il confine tra categorie vicine evita le parole doppie.

| id | IT | EN | simbolo | cosa ci va |
|---|---|---|---|---|
| food | Cibo | Food | fork.knife | cibi e ingredienti singoli: frutta, verdura, pane, formaggio (non piatti) |
| home-cooking | Cucina di casa | Home cooking | frying.pan | piatti pronti: IT piatti italiani di casa, EN piatti americani e inglesi |
| animals | Animali | Animals | pawprint | animali di terra e d'aria (quelli di mare vanno in Mare) |
| home | Casa | Home | house | stanze, mobili, parti della casa |
| city | Città | City | building.2 | luoghi e cose della città: negozi, strade, edifici |
| travel | Viaggi | Travel | suitcase | partire, alloggiare, visitare (non i mezzi: Trasporti) |
| nature | Natura | Nature | leaf | piante, fiori, tempo atmosferico, paesaggi di campagna |
| sea | Mare | Sea | water.waves | spiaggia, animali e cose di mare |
| mountains | Montagna | Mountains | mountain.2 | montagna d'estate e d'inverno, neve, rifugi |
| sports | Sport | Sports | sportscourt | sport, attrezzi e ruoli |
| school | Scuola | School | graduationcap | aula, materie, cose nello zaino |
| jobs | Lavori | Jobs | briefcase | mestieri e professioni |
| transport | Trasporti | Transport | bus | mezzi e cose della strada per muoversi |
| clothes | Vestiti | Clothes | tshirt | vestiti, scarpe, accessori |
| body | Corpo | Body | figure.stand | parti del corpo |
| music | Musica | Music | music.note | strumenti e cose della musica (niente canzoni o artisti) |
| parties | Feste | Parties | party.popper | feste e ricorrenze, compleanni, cose da festa |
| toys | Giochi e giocattoli | Games and toys | teddybear | giocattoli e giochi da cortile o da tavolo generici (niente marchi) |
| everyday-things | Oggetti di tutti i giorni | Everyday things | scissors | oggetti che si usano ogni giorno, fuori dalla cucina |
| technology | Tecnologia | Technology | desktopcomputer | apparecchi e cose digitali, senza marchi |
| supermarket | Supermercato | Supermarket | cart | il supermercato come luogo: reparti, carrello, cassa, prodotti per la casa (non cibi singoli) |
| fairy-tales | Fiabe | Fairy tales | wand.and.stars | draghi, streghe, castelli, oggetti magici (niente personaggi protetti) |
| emotions | Emozioni | Emotions | face.smiling | emozioni e stati d'animo |
| actions | Azioni | Actions | figure.run | verbi all'infinito che si possono mimare o raccontare |

## Come si controlla

```sh
cd Apps/SbuIntruso && xcodegen generate
xcodebuild test -scheme SbuIntruso -destination 'platform=iOS Simulator,name=iPhone 17' -only-testing:SbuIntrusoTests/DeckContentTests
```

Il test controlla: 24 categorie con gli stessi id nelle due lingue, 50 parole ciascuna, simbolo SF esistente, parola e indizio non vuoti e lunghi al massimo 24 caratteri, indizio che non contiene la parola e non è contenuto in essa, indizio diverso dal titolo, nessuna parola ripetuta nella stessa lingua, 100 domande per lingua con due domande diverse che finiscono con «?». Il tono e la qualità degli indizi li rivede una persona.
