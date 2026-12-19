# Sbu Binder: una collezione sola, file CSV per vendere i doppioni

**Stato: Proposto** da Claude il 19/12/2026, da accettare da Matteo.

Sbu Binder diventa lo specchio delle carte Lorcana che possiedi, pronto da esportare per venderne i doppioni. Resta gratuita, senza account e senza chiamate di rete dell'app.

## Decisione

- **Una collezione sola.** Lo scopo è avere l'elenco esatto di ciò che si possiede, e due raccoglitori non si esportano insieme: i doppioni si contano su tutte le copie di una carta. La collezione è l'insieme di tutte le **Voci**. `CardCollection` sparisce.
- **Una Voce ha anche una condizione e un prezzo.** La condizione segue la scala di Cardmarket (`MT`, `NM`, `EX`, `GD`, `LP`, `PL`, `PO`) e vale `NM` se non la scegli. Il prezzo è facoltativo, in euro per copia: se manca vale quello della rarità. Una Voce è unica per gioco, carta, lingua, finitura e condizione.
- **Doppioni.** Sono le copie oltre quelle da tenere, da 1 a 4 per carta, contando insieme lingue, finiture e condizioni. Si tengono per prime le copie non normali (foil), poi quelle nella condizione migliore, poi quelle nella lingua dell'app.
- **Un file per espansione, un prezzo per rarità.** Cardmarket non ha un caricamento CSV: si usa l'estensione per browser cardmarket-bulk-import, che abbina le carte per nome, dentro una sola espansione, e non spunta la casella foil. Per questo le foil hanno un file a parte (`cardmarket-<espansione>-foil.csv`) e la casella si spunta a mano. Le colonne sono `name, quantity, price, language, condition, comment`, con la virgola come separatore e il punto nei decimali, perché l'estensione legge `0,10` come zero. Il prezzo di rarità c'è solo per Comune, Non comune, Rara, Super rara e Leggendaria. Enchanted, Epica, Iconica e Speciale valgono troppo diverso tra loro: avrebbero bisogno del prezzo della Voce, che per ora l'app non permette di scrivere, quindi restano fuori dai file e l'app le elenca. Anche le altre copie senza prezzo restano fuori, e l'app dice quante sono.
- **Un tipo per sito.** Il formato di ogni sito sta nel suo tipo (oggi solo `CardmarketExport`), che riceve le righe da vendere e restituisce i file. Il modello non conosce i siti, e un formato nuovo non lo tocca.
- **Nomi ripetuti.** In una stessa espansione più carte possono avere lo stesso nome, di solito la normale e la Enchanted. Siccome l'estensione abbina solo per nome, uno scambio metterebbe in vendita una carta al prezzo di un'altra. Una carta con nome ripetuto esce in un file solo con la sua versione nel nome (`Nome (V.1)`), e solo se la prova su Cardmarket ha mostrato che l'estensione la abbina bene. Le carte senza espansione o senza versione non entrano mai in un file.
- **La prova su Cardmarket non è stata fatta.** Finché non riesce, le carte con nome ripetuto non entrano in nessun file: l'app le elenca "da inserire a mano". È il valore `CardmarketExport.repeatedNames = .byHand`. L'esito della prova lo porta a `.withVersion`; se la prova fallisce, resta `.byHand`.

## Conseguenze

- **La migrazione non torna indietro.** Le collezioni della versione 1.0 confluiscono in una: le Voci con la stessa carta, lingua e finitura si sommano e diventano Near Mint. Nessuna copia va persa, e un test lo verifica sul totale.
- **Una copia del database resta sul telefono**, in `Application Support/Prima della 2.0`, fatta una sola volta prima della prima apertura con la nuova versione. Se la migrazione fallisce l'app mostra l'errore invece di aprirsi vuota. La copia non si cancella da sola.
- **Il catalogo va ricostruito** con `Tools/cards/build_lorcana.py`: la nuova tabella `card_sale` ha espansione Cardmarket, versione, finiture e se il nome si ripete. Senza, l'export non trova le carte.
- Prima di fidarsi dei file per le carte con nome ripetuto serve la prova a mano sul conto Cardmarket di Matteo, senza pubblicare.
- CardNexus, il Foglio completo, l'import e iCloud non fanno parte di questa decisione: si decidono quando arrivano.
