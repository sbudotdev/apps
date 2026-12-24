# Sbu Disk (Mac)

Mostra cosa occupa il disco su una mappa a raggiera e fa liberare spazio partendo dalle cose più grandi, sempre passando dal Cestino. Spec: `specs/disk/spec.json`. ADR-0022 e ADR-0024 per le app Mac.

```sh
xcodegen generate
xcodebuild test -project SbuDisk.xcodeproj -scheme SbuDisk -destination platform=macOS
```

## Sandbox: accesa

La domanda del primo giorno: una build nella sandbox legge un intero volume scelto nel pannello di apertura? **Sì** (provato il 24/12/2026 su macOS 27.2 con la build Debug firmata ad hoc).

- Senza permesso la sandbox lascia leggere solo `/Applications`, `/Library`, `/System`, `/bin`, `/sbin`; `/usr`, `/private`, `/opt`, `/Users` sono negati.
- Scelto `/` nel pannello di apertura, la stessa build legge `/opt` (226.602 elementi), `/usr`, `/private/var/db`, `/Users/Shared`, le cartelle dell'utente e `/Library/Preferences`. Restano fuori solo le cartelle che Unix nega a chiunque non sia root, come per un'app fuori dalla sandbox.
- `FileManager.trashItem` funziona dentro una cartella scelta.
- **Non provato**: le cartelle che macOS protegge con una richiesta (Scrivania, Documenti, Download, dati di altre app). La richiesta blocca la lettura finché qualcuno non risponde, e a rispondere dev'essere Matteo. È il punto 1 del testbook.

La prova si ripete con `SandboxProbe` (solo Debug): `open -a SbuDisk.app --args -SbuDiskProbePanel / -SbuDiskProbeOnly opt,usr` apre il pannello su `/`, legge le cartelle indicate e scrive `probe.txt` nella cartella temporanea del container.

Quindi: sandbox accesa, e l'app può andare sia in `.dmg` sia sul Mac App Store (ADR-0024).

## Permessi

- **Nessun permesso al primo avvio.** L'elenco dei volumi con capienza e spazio libero non ne chiede.
- **Pannello di apertura** alla prima analisi di un volume o di una cartella: è così che la sandbox dà l'accesso. La scelta resta in un segnalibro (security-scoped bookmark) in UserDefaults, quindi la volta dopo «Analizza» parte subito. Una cartella trascinata sulla finestra o sull'icona nel Dock vale come scelta.
- **Richieste di macOS** per le cartelle protette, una per una, quando l'analisi ci arriva. Chi dice no vede la cartella come «Non leggibile».
- **Accesso completo al disco** (Impostazioni di Sistema → Privacy e sicurezza) è facoltativo: toglie le richieste e fa leggere Mail, Messaggi, Safari e i dati delle altre app. La mappa lo spiega quando serve e apre quel pannello.

Il permesso si dà al singolo binario: Debug e Release sono due voci diverse.

## Cosa non fa

Non cancella mai: sposta nel Cestino, e solo dopo la conferma con il totale. Non raccoglie le cartelle di sistema (`/System`, `/Library`, `/usr`, `/bin`, `/sbin`, `/private`), le cartelle fisse (`/Applications`, `/Users`, la home e le sue cartelle standard), sé stessa e le cartelle che la contengono (`CollectPolicy`). Non fa l'analisi da amministratore, non legge servizi cloud, non usa la rete.

Lo spazio non torna libero finché il Cestino non viene svuotato: dopo lo spostamento la cifra resta com'è e la frase sotto dice quanto c'è nel Cestino.

## Dove sta cosa

- `Core`: logica pura con test. `DiskNode` (l'albero: le dimensioni sommano verso l'alto, figli ordinati per dimensione), `SunburstLayout` e `SunburstGeometry` (angoli e raggi della mappa, raggruppamento degli elementi piccoli), `Collector` (cosa è da parte e quanto pesa, senza toccare l'albero), `CollectPolicy`, `ByteUnits`, `VolumeInfo`, e i protocolli `FileScanning`, `FileTrashing`, `VolumeListing`, `FolderAccess`.
- `System`: le versioni vere. `FTSScanner` (una passata `fts` con `lstat`: dimensioni allocate, hard link contati una volta, link simbolici non seguiti, altri volumi non attraversati, cartelle solo su iCloud non scaricate), `SystemTrasher`, `SystemVolumes`, `SandboxFolderAccess` (pannello e segnalibri).
- `Fakes`: le versioni finte per test, anteprime e screenshot, e `FakeTree` (anche l'albero da un milione di elementi).
- `App`: `DiskModel` (volumi, analisi in corso, mappa aperta, Cestino), `DiskSettings`, i comandi del menu, `DebugSnapshots` e `SandboxProbe` (solo Debug).
- `Disks`: la schermata strumento, con la cifra dei GB liberi.
- `Map`: `DiskMap` (dove sei nell'albero, selezione, raccolta), la raggiera in `Canvas`, l'elenco, il percorso, la striscia e il foglio della raccolta.
- `Settings`: la finestra Impostazioni.

Lo scanner usa `fts` e non l'enumeratore di `FileManager` indicato nella spec: `lstat` dà già inode e numero di link, che servono per contare una volta gli hard link, ed è più veloce (circa 110.000 elementi al secondo su questo Mac).

Sul disco di avvio lo scanner salta `/System/Volumes/Data` (gli stessi file di `/Users`, `/Applications`…), `/.nofollow`, `/.resolve` e `/.vol`, che ripetono tutto il disco.

## Screenshot

`SbuDisk -SbuDiskSnapshots YES -SbuDiskSnapshotSuffix it-light -SbuDiskSnapshotDark NO -AppleLanguages "(it)"` (solo Debug) disegna ogni schermata su dati finti in `tmp/snapshots` del container ed esce. Non serve il permesso di registrare lo schermo e non tocca nessun disco vero.

## Icona

`python3 Tools/make_icons.py disk --generate --mac-appiconset Apps/SbuDisk/SbuDisk/Assets.xcassets/AppIcon.appiconset`. L'incisione è un disco rigido a piatti visto dall'alto. L'accento è `accent-docs` finché non esiste `accent-disk` (spec, `decisions_needed`).

## Distribuzione

Sta nella sandbox, quindi va sia sul Mac App Store sia in `.dmg` (ADR-0024); per la spec esce prima il `.dmg`. `./make-dmg.sh 1.0` crea `build/dist/SbuDisk-1.0.dmg` firmato Developer ID e notarizzato. Il record su App Store Connect, fastlane, la release su GitHub e la pagina sul sito non ci sono.
