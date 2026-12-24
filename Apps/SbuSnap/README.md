# Sbu Snap (Mac)

Una finestra a metà, a un terzo o a un quarto dello schermo con un tasto, o trascinandola al bordo, dalla barra dei menu. Spec: `specs/snap/spec.json`. ADR-0022 e ADR-0024 per le app Mac, ADR-0025 per la clean room.

```sh
xcodegen generate
xcodebuild test -project SbuSnap.xcodeproj -scheme SbuSnap -destination platform=macOS
```

## Sandbox: spenta

Risposta dello spike del primo giorno (`Spike/FINDINGS.md`, 24/12/2026): **una build nella sandbox non sposta la finestra di un'altra app**. Lo stesso binario, con lo stesso permesso Accessibilità e la stessa finestra di prova: nella sandbox la prima lettura fallisce con `kAXErrorCannotComplete`, fuori la finestra si sposta e cambia misura. Quindi `ENABLE_APP_SANDBOX: NO`, hardened runtime acceso, sola distribuzione Developer ID (ADR-0022). Niente Mac App Store.

Due limiti della misura, scritti nello spike: è stata fatta su macOS 27.2.1 (nessun Mac con macOS 15 a disposizione) e con il permesso ereditato dal terminale, non dato al bundle nella sandbox. I tre passi per chiuderla a mano sono in `Spike/FINDINGS.md`; se dicono il contrario basta riaccendere la sandbox in `project.yml`.

## Permesso

Serve **Accessibilità** (Impostazioni di Sistema → Privacy e sicurezza). L'app legge posizione e misura della finestra davanti e le cambia; non legge il contenuto delle finestre né i tasti. Senza il permesso le scorciatoie restano registrate ma non fanno nulla, e pannello e finestra di benvenuto mostrano «Consenti». L'app guarda ogni secondo se il permesso è arrivato o è stato tolto.

Nessun altro permesso: le scorciatoie globali passano da `RegisterEventHotKey` e il trascinamento da un monitor globale degli eventi del mouse, che non ne chiedono.

Il permesso si dà al singolo binario: la build Debug e quella Release sono due voci diverse nella lista.

macOS 15 ha un suo affiancamento ai bordi (Impostazioni di Sistema → Scrivania e Dock → «Trascina le finestre sui bordi dello schermo per affiancarle»). Se è acceso, sui bordi sinistro, destro e in alto agiscono tutti e due: va provato sul Mac (testbook, prova 6).

## Dove sta cosa

- `Core`: logica pura con test. `SnapCommand` (le 25 posizioni e il loro riquadro sull'area visibile, in punti interi), `SnapGeometry` (schermo della finestra, centra, schermo successivo), `SnapEngine` (esegue un comando e ricorda il riquadro da ripristinare), `Shortcut` e `ShortcutBook` (predefiniti, conflitti), `EdgeZone` e `DragTracker` (cosa propone il puntatore, pausa sui bordi in comune), `DragCoordinator` (dal mouse alla proposta), `PlacedTally` (finestre sistemate oggi). Qui stanno anche i protocolli delle parti di sistema: `WindowMoving`, `HotKeyRegistering`, `LoginItemControlling`, `PreviewShowing`.
- `System`: le versioni vere. `AXWindowMover` (Accessibility), `HotKeyCenter` (Carbon), `DragMonitor` (monitor globale di `NSEvent`), `LoginItem` (`SMAppService`), `ScreenDisplays` (`NSScreen` nelle coordinate di Accessibility).
- `Fakes`: le versioni finte, solo in Debug: le usano i test, le anteprime e gli screenshot.
- `Panel`: il pannello della barra dei menu, con la cifra e i comandi.
- `Welcome`: la finestra del primo avvio.
- `Settings`: Scorciatoie, Bordi, Generale.
- `Preview`: il rettangolo che mostra dove andrà la finestra.
- `Debug`: strumenti solo in Debug. `SbuSnap --debug-snapshots <cartella>` scrive un PNG di ogni schermata, in chiaro e scuro; `SbuSnap --debug-selftest <pid>` esegue ogni comando sulla prima finestra di quel processo con l'`AXWindowMover` vero.
- `Spike`: lo spike sulla sandbox, fuori dal target.

Le coordinate sono ovunque quelle di Accessibility: origine in alto a sinistra dello schermo principale. Solo `ScreenDisplays` e `PreviewPanel` convertono da e verso AppKit.

Solo API documentate. Il tutto schermo si riconosce da `NSApplication.currentSystemPresentationOptions` e dal riquadro uguale a quello dello schermo, non dall'attributo `AXFullScreen`, che non è negli header.

## Icona

`python3 Tools/make_icons.py snap --mac-appiconset Apps/SbuSnap/SbuSnap/Assets.xcassets/AppIcon.appiconset` (serve Pillow). Soggetto in `Design/icons/engravings.json`: una finestra di legno a quattro riquadri. L'accento è `accent-authenticator` finché non esiste `accent-snap`.

## Distribuzione

Solo `.dmg` firmato Developer ID e notarizzato, scaricato da sbu.dev (ADR-0022): `./make-dmg.sh 1.0` crea `build/dist/SbuSnap-1.0.dmg`. Nessun aggiornamento automatico: le versioni nuove si scaricano a mano. La pagina sul sito non c'è ancora.
