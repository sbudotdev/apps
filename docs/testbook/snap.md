# Sbu Snap 1.0: libro dei test sul Mac

Branch `app/snap-1.0`. Build: `Apps/SbuSnap/build/dist/SbuSnap-1.0.dmg` (trascina l'app in Applicazioni e aprila da lì). Le prove 1–19 si possono fare **solo con una persona davanti al Mac**: il permesso lo dà una persona, e scorciatoie, trascinamento e schermi veri non si provano da un terminale. Le prove 20–24 le ho già controllate con i test e con gli screenshot; servono per conferma. Una prova è superata solo se succede tutto quello che c'è scritto.

Cosa ho già misurato io su questo Mac (macOS 27.2.1, due schermi 1920×1080): i 21 comandi con un riquadro, più centra, schermo successivo, precedente e ripristina, eseguiti dall'`AXWindowMover` vero su una finestra di prova, tutti al punto esatto; le 25 scorciatoie predefinite accettate dal sistema. Non ho mai premuto una scorciatoia né trascinato una finestra a mano.

Prima di iniziare: chiudi altri gestori di finestre se ne hai. Tieni aperte una finestra del Finder e una di TextEdit. Nelle prove «la finestra» è quella di TextEdit, davanti alle altre. Le misure si leggono in Impostazioni di Sistema → Schermi, oppure a occhio: metà vuol dire che due finestre affiancate si toccano senza sovrapporsi e senza lasciare una riga.

## Solo sul Mac, con una persona

1. **Primo avvio e permesso**
   - Apri Sbu Snap da Applicazioni per la prima volta.
   - Atteso: si apre una finestra con il titolo «Sbu Snap», lo «0» con il punto grigio, la frase «Per spostare le finestre delle altre app serve Accessibilità.», i tasti «Consenti» e «Più tardi», l'interruttore «Apri al login» spento. Nella barra dei menu c'è l'icona con quattro riquadri.
   - Premi «Consenti». Atteso: si aprono Impostazioni di Sistema su Privacy e sicurezza → Accessibilità, e Sbu Snap è nell'elenco, spento. Può comparire anche l'avviso di sistema che chiede lo stesso permesso: è normale la prima volta.
   - Accendi Sbu Snap nell'elenco. Atteso: entro 2 secondi la finestra di benvenuto si chiude da sola. Non viene chiesto nessun altro permesso, né ora né dopo.
   - [ ]

2. **Scorciatoia, due volte, ripristina**
   - Con la finestra di TextEdit davanti premi ⌃⌥←. Atteso: prende la metà sinistra dello schermo, senza coprire il Dock né la barra dei menu.
   - Premi di nuovo ⌃⌥←. Atteso: non cambia nulla.
   - Premi ⌃⌥⌫. Atteso: torna dove era e grande come era prima del primo comando.
   - Apri il pannello dall'icona. Atteso: la cifra è «1», il punto è colorato (blu grigio), sotto c'è «finestra sistemata oggi».
   - [ ]

3. **Tutte le scorciatoie predefinite**
   - Premi una alla volta: ⌃⌥→ ↑ ↓ (metà destra, sopra, sotto); ⌃⌥U I J K (quarti: alto sinistra, alto destra, basso sinistra, basso destra); ⌃⌥D F G (terzi: sinistra, centro, destra); ⌃⌥E R T (due terzi: sinistra, centro, destra); ⌃⌥1…6 (sesti: riga in alto da sinistra, poi riga in basso); ⌃⌥↩ (tutto lo schermo senza Dock e barra dei menu); ⌃⌥C (centra, stessa misura).
   - Atteso: ogni volta la finestra va nella posizione detta. Con ⌃⌥D e poi ⌃⌥G su due finestre diverse, più ⌃⌥F su una terza, le tre finestre si toccano senza sovrapporsi.
   - Segna qui le scorciatoie che non rispondono (un'altra app può averle già): in Impostazioni → Scorciatoie devono avere la riga rossa «Un'altra app usa già questi tasti.»
   - [ ]

4. **Comando dal pannello sulla finestra davanti**
   - Con TextEdit davanti apri il pannello e fai clic su «Destra» sotto «Metà».
   - Atteso: si sposta la finestra di TextEdit (non succede nulla al pannello) e la cifra sale di uno.
   - Chiudi tutte le finestre di TextEdit (TextEdit resta l'app davanti), apri il pannello e fai clic su un comando. Atteso: sotto la cifra compare «Nessuna finestra davanti» per circa 3 secondi, poi torna «finestre sistemate oggi». Il pannello non cambia altezza.
   - [ ]

5. **Trascina ai bordi, uno schermo**
   - Trascina la finestra dalla barra del titolo fino a toccare con il puntatore il bordo destro. Atteso: dopo un attimo compare un rettangolo scuro semitrasparente sulla metà destra. Rilascia: la finestra prende la metà destra.
   - Trascina verso il bordo sinistro, aspetta il rettangolo, poi allontanati di qualche centimetro senza rilasciare. Atteso: il rettangolo sparisce. Rilascia: la finestra resta dove l'hai lasciata.
   - Angolo in alto a sinistra: rettangolo sul quarto in alto a sinistra. Bordo in alto, al centro: rettangolo su tutto lo schermo.
   - Bordo in basso, verso sinistra: terzo sinistro. Senza rilasciare scorri lungo il bordo fino al centro: il rettangolo diventa due terzi a sinistra. Rilascia: due terzi.
   - Dopo un trascinamento riuscito premi ⌃⌥⌫. Atteso: la finestra torna dove era prima di iniziare a trascinarla (può differire di pochi punti).
   - Seleziona del testo in TextEdit trascinando fino al bordo dello schermo, e ridimensiona una finestra dal suo bordo fino al bordo dello schermo. Atteso: nessun rettangolo, nessuno spostamento.
   - [ ]

6. **Insieme all'affiancamento di macOS**
   - Impostazioni di Sistema → Scrivania e Dock → «Trascina le finestre sui bordi dello schermo per affiancarle»: accesa. Ripeti il primo passo della prova 5 sul bordo destro.
   - Atteso da verificare, non lo so: scrivi cosa vedi (un rettangolo o due, e dove finisce la finestra). Poi spegni quell'opzione e ripeti: ora deve valere la prova 5. Se con l'opzione accesa il risultato è confuso, la frase nel benvenuto o nel README deve dire di spegnerla: è una decisione per te.
   - [ ]

7. **Dock a sinistra**
   - Sposta il Dock a sinistra (Scrivania e Dock → Posizione sullo schermo). Premi ⌃⌥← e poi ⌃⌥↩.
   - Atteso: la metà sinistra parte dal bordo destro del Dock, non lo copre; tutto lo schermo non copre il Dock. Con il Dock a scomparsa la finestra arriva fino al bordo.
   - Trascina la finestra al bordo sinistro passando sopra il Dock. Atteso: il rettangolo compare quando il puntatore tocca il bordo dello schermo.
   - [ ]

8. **Due schermi**
   - Con un secondo schermo a destra del principale: finestra sulla metà sinistra dello schermo 1 (⌃⌥←), poi ⌃⌥⌘→.
   - Atteso: la finestra è sulla metà sinistra dello schermo 2, alta quanto la sua area visibile. ⌃⌥⌘← la riporta sulla metà sinistra dello schermo 1.
   - Con uno schermo solo ⌃⌥⌘→ non fa nulla e la cifra non sale.
   - [ ]

9. **Bordo in comune tra due schermi**
   - Trascina la finestra dallo schermo 1 allo schermo 2 attraversando il bordo in comune senza fermarti. Atteso: nessun rettangolo, la finestra passa.
   - Trascinala di nuovo e fermati con il puntatore sul bordo in comune. Atteso: dopo circa mezzo secondo compare il rettangolo sulla metà destra dello schermo 1.
   - Impostazioni → Bordi → «Pausa tra due schermi» a 1,5 secondi e ripeti: il rettangolo arriva dopo circa un secondo e mezzo.
   - [ ]

10. **Schermo verticale**
    - Con uno schermo ruotato di 90°: ⌃⌥D, F, G.
    - Atteso: i terzi sono tre righe (in alto, al centro, in basso), larghe tutto lo schermo. ⌃⌥← e ⌃⌥→ restano metà sinistra e destra. ⌃⌥1…6: due colonne per tre righe.
    - Dimmi se i terzi a righe sullo schermo verticale sono quello che vuoi: è una mia scelta.
    - [ ]

11. **Finestra a tutto schermo**
    - Metti Safari a tutto schermo (tasto verde) e premi ⌃⌥←. Atteso: non succede nulla, niente scatti né uscita dal tutto schermo. La cifra non sale.
    - [ ]

12. **Stage Manager**
    - Accendi Stage Manager. Premi ⌃⌥← e ⌃⌥↩ sulla finestra al centro.
    - Atteso: la finestra prende la posizione chiesta dentro l'area che Stage Manager lascia libera, oppure copre la striscia a sinistra: scrivi quale delle due. Trascinare al bordo sinistro passa sopra la striscia: scrivi se il rettangolo compare.
    - [ ]

13. **Finestre che non obbediscono**
    - Impostazioni di Sistema davanti (ha una misura minima): ⌃⌥U. Atteso: la finestra va con l'angolo in alto a sinistra nel quarto, e resta della sua misura.
    - Con un foglio aperto (per esempio «Salva» in TextEdit) premi ⌃⌥→. Atteso: si sposta la finestra con il suo foglio, oppure nulla; non deve mai spostarsi il foglio da solo.
    - [ ]

14. **Permesso tolto mentre l'app gira**
    - Con Sbu Snap aperto, in Impostazioni di Sistema → Accessibilità spegni Sbu Snap.
    - Atteso: mouse e tastiera continuano a funzionare. Premi ⌃⌥←: non succede nulla. Apri il pannello entro 2 secondi: al posto della cifra c'è «0» con la frase del permesso e «Consenti»; i comandi sono sbiaditi. L'app non si chiude.
    - Riaccendi il permesso. Atteso: entro 2 secondi il pannello torna alla cifra e ⌃⌥← funziona, senza riaprire l'app.
    - [ ]

15. **Apri al login**
    - Impostazioni → Generale → «Apri al login» acceso. Atteso: in Impostazioni di Sistema → Generali → Elementi login c'è Sbu Snap.
    - Riavvia il Mac. Atteso: dopo il login l'icona è nella barra dei menu senza aprire nulla, e ⌃⌥← funziona. Nessuna finestra di benvenuto.
    - Spegni l'interruttore: Sbu Snap sparisce dagli Elementi login.
    - [ ]

16. **Icona nascosta**
    - Impostazioni → Generale → «Mostra l'icona nella barra dei menu» spento. Atteso: l'icona sparisce, ⌃⌥← funziona ancora.
    - Apri di nuovo Sbu Snap da Applicazioni. Atteso: l'icona torna. (La spec chiedeva di riaprire il pannello: non c'è un modo documentato, quindi torna l'icona.)
    - [ ]

17. **Registrare una scorciatoia**
    - Impostazioni → Scorciatoie → fai clic sulla scorciatoia di «Centra», premi ⌃⌥M. Atteso: la riga mostra ⌃⌥M, e ⌃⌥M centra la finestra; ⌃⌥C non fa più nulla.
    - Fai clic sulla stessa e premi ⌃⌥→. Atteso: resta ⌃⌥M e sotto compare in rosso «Questi tasti sono già di «Metà, Destra».»
    - Fai clic e premi solo M. Atteso: «Aggiungi Control, Opzione o Comando.»
    - Fai clic e premi Esc. Atteso: resta ⌃⌥M.
    - Mentre una riga dice «Premi i tasti», ⌃⌥← non sposta nessuna finestra.
    - La ✕ toglie la scorciatoia (la riga dice «Registra»); l'interruttore la spegne senza cancellarla. «Ripristina i predefiniti» chiede conferma e rimette ⌃⌥C.
    - [ ]

18. **App ignorate e spazio**
    - Con TextEdit davanti apri il pannello: c'è «Ignora TextEdit». Fai clic. Atteso: ⌃⌥← in TextEdit non fa nulla, nel Finder sì; trascinare TextEdit al bordo non mostra il rettangolo. In Impostazioni → Generale TextEdit è tra le app ignorate; «Togli» la toglie.
    - «Spazio tra le finestre» a 8 pt, poi ⌃⌥← su una finestra e ⌃⌥→ su un'altra. Atteso: 8 punti tra le due e 8 punti da ogni bordo dello schermo.
    - [ ]

19. **Esci**
    - Con tre finestre sistemate, pannello → «Esci». Atteso: ogni finestra resta dove è. L'icona sparisce.
    - [ ]

## Lo spike sulla sandbox, da chiudere a mano (5 minuti)

Ho misurato che una build nella sandbox non sposta le finestre delle altre app, ma con il permesso ereditato dal terminale. Per esserne certi serve dare il permesso al bundle nella sandbox: i tre passi sono in `Apps/SbuSnap/Spike/FINDINGS.md`, «Limit of the measurement». Se il risultato è «moved and resized», dimmelo: si riaccende la sandbox e si riapre il Mac App Store.

- [ ]

## Già controllate, per conferma

20. **Chiaro e scuro**: cambia l'aspetto del Mac con il pannello, il benvenuto e le Impostazioni aperti. Atteso: carta chiara o nera calda, testo sempre leggibile, l'unico colore è il punto dopo la cifra. Gli interruttori accesi sono neri (bianchi in scuro), non blu: negli screenshot fuori schermo sono grigi, dal vivo non l'ho potuto vedere.
    - [ ]

21. **Inglese**: Impostazioni di Sistema → Generali → Lingua e Zona → Applicazioni → Sbu Snap → English. Atteso: tutto in inglese, nessuna frase italiana rimasta, nessun testo tagliato. «0.5 seconds» con il punto.
    - [ ]

22. **Mezzanotte**: sistema una finestra, poi apri il pannello dopo mezzanotte. Atteso: «0» con il punto grigio, prima ancora di sistemarne un'altra.
    - [ ]

23. **VoiceOver** (⌘F5): nel pannello la cifra si legge come un solo elemento («12 finestre sistemate oggi»); ogni comando si legge con il gruppo («Metà, Sinistra») e la scorciatoia; nelle Impostazioni la ✕ dice «Cancella la scorciatoia di Metà, Sinistra» e l'interruttore «Attiva la scorciatoia di…».
    - [ ]

24. **Riduci movimento** (Accessibilità → Schermo): il rettangolo del trascinamento compare e sparisce di colpo, senza dissolvenza.
    - [ ]
