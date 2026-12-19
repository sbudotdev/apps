# Sbu Binder

Scanner offline di carte collezionabili, per ora Disney Lorcana. Decisioni in `docs/adr/0026-sbu-binder-catalogo-carte-nel-bundle.md`.

## Prima del primo build

Il catalogo non è nel repo: contiene le immagini delle carte. Costruiscilo, e rifallo a ogni set nuovo:

```sh
python3 Tools/cards/build_lorcana.py --test-images 60
```

Lo script scarica i file di LorcanaJSON in ogni lingua e le miniature, tenendo una cache in `Tools/cards/.cache`. Poi calcola i feature print con `swift` e scrive `SbuBinder/Packs/Lorcana/lorcana.sqlite`, stampandone il peso. `--test-images` salva anche alcune immagini ufficiali per i test di riconoscimento.

Dopo l'aggiornamento dello script il catalogo va ricostruito, altrimenti l'export non trova le carte: i dati di vendita (espansione Cardmarket, versione, finiture, nomi ripetuti o simili) stanno nella tabella `card_sale`.

## Foto di test

`SbuBinderTests/Photos/` è ignorata da git. Mettici le tue foto con il nome `<id carta>-<lingua>[-altro].jpg`, per esempio `1-it-foil.jpg`. L'id è quello del catalogo: lo trovi nella colonna `id` di `card`, o nel nome dei file in `Photos/official/`. `PhotoRecognitionTests` stampa il tasso di riconoscimento con il solo OCR e con il fallback sull'illustrazione. Il fallback dà numeri veri solo su un dispositivo o su un Mac: sul simulatore Vision non produce feature print reali.
