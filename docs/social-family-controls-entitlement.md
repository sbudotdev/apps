# Sbu Social: richiesta dell'entitlement Family Controls (Distribution)

Testo pronto per il modulo Apple "Family Controls & Personal Device Usage Entitlement Request" (https://developer.apple.com/contact/request/family-controls-distribution). **Inviata il 3/12/2026, Request ID 4JQ9G88FPQ** (SBU-538): Apple risponde per email. Il modulo oggi è una sola richiesta per tutto il team (U38D796ZBJ), con l'accettazione dei termini e senza campi per i singoli bundle id. Il testo qui sotto serve se Apple chiede i dettagli dell'uso per ogni bundle id.

L'entitlement in sviluppo c'è già: la build Debug si firma e si installa sull'iPhone di Matteo. Per TestFlight e App Store serve quello di distribuzione, chiesto **una volta per ogni bundle id** che lo usa. Sono quattro:

| Target | Bundle ID |
|---|---|
| App | `dev.sbu.social` |
| Shield Configuration | `dev.sbu.social.shieldconfiguration` |
| Shield Action | `dev.sbu.social.shieldaction` |
| Device Activity Monitor | `dev.sbu.social.deviceactivitymonitor` |

Il widget (`dev.sbu.social.widget`) non usa Family Controls e non va nel modulo.

Quando Apple lo concede:

1. Su developer.apple.com, negli App ID dei quattro bundle id, la capability "Family Controls (Distribution)" risulta attiva.
2. Rigenerare i profili (firma automatica) e fare una build Release: `fastlane beta` in `Apps/SbuSocial`, con l'ok di Matteo.
3. Provare da TestFlight il Blocco, il focus e il Limite di tempo su un iPhone vero.

## Campi del modulo

- **App name**: Sbu Social
- **Bundle ID**: uno dei quattro sopra (un modulo per ciascuno, stesso testo)
- **Platform**: iOS
- **Authorization type**: individual (`AuthorizationCenter.requestAuthorization(for: .individual)`), la persona limita il proprio telefono, non quello di un figlio
- **Is the app available on the App Store?** Non ancora: prima versione in preparazione.

## Motivazione (English, for the form)

Sbu Social is a free app that lets people use Instagram, TikTok and YouTube without the parts built to keep them scrolling. It opens the three sites in a filtered browser that hides short videos, suggested posts and ads, and adds a daily time limit. It has no account, no subscription, no ads and no tracking.

The filtered browser only helps if the person does not simply open the native apps instead. We use the Screen Time API, with individual authorization, so the user can shield the apps they choose on their own iPhone:

1. **Blocco (ManagedSettings + FamilyActivityPicker).** The user picks the apps to shield with the system picker; the app never sees which apps they are, only opaque tokens. A switch turns the shield on and off.
2. **Focus (DeviceActivity).** The chosen apps stay shielded for 25, 50 or 90 minutes; a one-off DeviceActivity schedule lifts the shield when the time is up, even if the app is closed.
3. **Daily limit (DeviceActivity).** When the user reaches the minutes they set for the day, the chosen apps stay shielded until midnight.
4. **Shield Configuration and Shield Action extensions.** The shield explains why the app is closed and has two buttons: one closes the app, the other opens Sbu Social instead (directly on iOS 26.5 and later, through a local notification before).

The user starts everything and can turn it off at any time from the app. Screen Time data never leaves the device: the selection and the settings are stored only in the app group on the iPhone, and the app has no server. The only network traffic is the browser loading instagram.com, tiktok.com and youtube.com when the user opens them.

## Motivazione (italiano, per riferimento)

Sbu Social è un'app gratuita per usare Instagram, TikTok e YouTube senza le parti fatte per far scorrere all'infinito. Apre i tre siti in un browser filtrato, che nasconde video brevi, post suggeriti e pubblicità, e aggiunge un limite di tempo giornaliero. Non ha account, abbonamento, pubblicità né tracciamento.

Il browser filtrato serve solo se la persona non apre le app vere al suo posto. Per questo usiamo l'API di Tempo di utilizzo, con autorizzazione individuale: la persona sceglie quali app schermare sul proprio iPhone.

1. **Blocco:** le app si scelgono con il selettore di sistema. L'app riceve solo token opachi e non sa quali app siano. Un interruttore accende e spegne lo schermo.
2. **Focus:** le app scelte restano schermate per 25, 50 o 90 minuti. Allo scadere un programma DeviceActivity toglie lo schermo, anche ad app chiusa.
3. **Limite giornaliero:** raggiunti i minuti decisi per la giornata, le app scelte restano schermate fino a mezzanotte.
4. **Estensioni dello schermo:** lo schermo spiega perché l'app è chiusa e ha due bottoni: uno chiude l'app, l'altro apre Sbu Social al suo posto (direttamente da iOS 26.5, con una notifica locale prima).

Tutto lo avvia la persona, e lo può spegnere dall'app in qualsiasi momento. I dati di Tempo di utilizzo restano sul telefono: la selezione e le impostazioni stanno solo nell'app group dell'iPhone, e l'app non ha un server. L'unico traffico di rete è quello del browser, che carica instagram.com, tiktok.com e youtube.com quando la persona li apre.
