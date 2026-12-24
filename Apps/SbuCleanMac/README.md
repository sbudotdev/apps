# Sbu Clean (Mac)

Trova le foto doppie e simili nelle cartelle e nella libreria Foto, e ti fa tenere la migliore. È la versione Mac di Sbu Clean: stesso nome e stesso bundle id `dev.sbu.clean`, per l'acquisto universale (ADR-0024). Specifica: `specs/clean-mac/spec.json`. Libro dei test: `docs/testbook/clean-mac.md`.

```sh
xcodegen generate
xcodebuild test -project SbuCleanMac.xcodeproj -scheme SbuCleanMac -destination platform=macOS -derivedDataPath build/dd
```

Gli screenshot di ogni schermata, in chiaro e in scuro, nella lingua del test:

```sh
TEST_RUNNER_SBU_SHOTS=1 xcodebuild test -project SbuCleanMac.xcodeproj -scheme SbuCleanMac -destination platform=macOS \
  -derivedDataPath build/dd -testLanguage it -testRegion IT -only-testing:SbuCleanMacTests/ScreenshotTests
```

Finiscono in `~/Library/Containers/dev.sbu.clean/Data/tmp/shots-it` (`shots-en` con `-testLanguage en`): il test gira nella sandbox dell'app e non può scrivere altrove. Le schermate sono disegnate fuori schermo, senza permesso di registrazione.

## Permessi

L'app sta nella sandbox e non usa la rete.

- **Cartelle**: legge solo quelle che scegli con «Aggiungi cartella» o che trascini sulla finestra (`files.user-selected.read-write`). In scrittura serve solo a spostare i file nel Cestino. L'accesso resta dopo il riavvio con un segnalibro di sicurezza (`files.bookmarks.app-scope`).
- **Libreria Foto**: il permesso è chiesto solo quando aggiungi la libreria (`personal-information.photos-library`), mai all'avvio. Negato: una frase e «Apri Impostazioni». Le foto che stanno solo in iCloud non vengono scaricate: sono confrontate dalla miniatura che il Mac ha già.

Non cancella mai in modo definitivo. I file vanno nel Cestino (`FileManager.trashItem`); su un volume senza Cestino l'app lo dice e lascia il file dov'è. Le foto della libreria passano da PhotoKit, con la finestra di conferma di Foto, e restano 30 giorni in Eliminati di recente.

## Dove sta cosa

- `Core`: logica pura con test. `MatchPair` è una coppia trovata dalla ricerca, con la distanza. `Regrouper` fa i gruppi dalle coppie, dal livello del cursore e da `TimeGap`, senza confrontare di nuovo. `MarkRule`, `AutoMark` e `RulePreset` sono le regole e il loro ordine; `MarkState` tiene i segni, quelli messi a mano e le foto bloccate, e non segna mai un gruppo intero. `CopyName` riconosce «(1)» e «copia». `Sidecars` trova i `.xmp` che restano accanto a un RAW tolto.
- `Scan`: `FolderReader` elenca i file, `ContentHash` fa lo SHA-256 dei file di pari dimensione, `ImageFile` legge dimensioni, EXIF e i pixel, `VisionDescriber` calcola la descrizione di Vision dietro `ImageDescribing`. `ScanEngine` legge in parallelo sui core ad alte prestazioni e manda gli eventi; `ScanControl` è pausa e annulla.
- `Sources`: le sorgenti e i segnalibri di sicurezza (`BookmarkKeeping`).
- `Library`: la libreria Foto dietro `PhotoLibraryReading`.
- `Removal`: `Remover` controlla che la foto da tenere ci sia ancora e che il file non sia cambiato dalla ricerca, poi sposta nel Cestino (`FileTrashing`) o chiede a PhotoKit.
- `Model`: `CleanModel` (`@Observable`) e lo stato salvato (`StateStore`: sorgenti, regole, livello, foto bloccate).
- `Views`: `Sources` (la schermata con la cifra), `Results` (gruppi e regole accanto), `Compare` (due foto con zoom e scorrimento uniti), `Review` (l'elenco prima del Cestino), `Settings`.

Il motore di confronto (`FeatureDistance`, `ImageAnalyzer`, `Sharpness`, `BestShot`, `AnalysisStore` e gli altri in `project.yml`) è compilato dai sorgenti di `Apps/SbuClean`, che da qui non si toccano.

Lo stato sta in `~/Library/Containers/dev.sbu.clean/Data/Library/Application Support/SbuClean/`. La cache tiene le descrizioni delle foto, non le foto, e si svuota da Impostazioni.

## Quanto simili

La distanza tra due descrizioni di Vision va da 0 a circa 1,4. Misurata sul Mac con le 56 foto di prova, lette a 448 pixel come fa la ricerca: la stessa foto salvata di nuovo in JPEG resta entro 0,14, ritagliata del 5% entro 0,32, a metà dimensione entro 0,47; due foto diverse non scendono sotto 0,64. Il cursore va da 0 (solo identiche) a 0,5; parte da 0,3. `ThresholdTests` rimisura queste distanze a ogni giro di test.

## Icona

`python3 Tools/make_icons.py clean --mac-appiconset Apps/SbuCleanMac/SbuCleanMac/Assets.xcassets/AppIcon.appiconset`: la stessa incisione di Sbu Clean per iPhone, nella forma del Mac.

## Distribuzione

Sta nella sandbox, quindi va sia in `.dmg` sia sul Mac App Store (ADR-0024). `./make-dmg.sh 1.0` crea `build/dist/SbuClean-1.0.dmg`, universale, firmato Developer ID e notarizzato; servono `SBU_TEAM_ID`, `ASC_KEY_PATH`, `ASC_KEY_ID` e `ASC_ISSUER_ID`. La release su GitHub, la pagina sul sito, la versione Mac nel record di App Store Connect e fastlane non ci sono ancora.
