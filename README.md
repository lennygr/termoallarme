# TermoAllarme

App per iPhone che avvisa quando il telefono si scalda (in ricarica o al sole), così lo stacchi dal caricatore o lo metti all'ombra.

- Legge solo lo stato termico di iOS (`ProcessInfo.thermalState`): **Normale, Caldo, Molto caldo, Critico**. iOS non fornisce i gradi.
- Con l'app aperta: avviso (banner + suono breve) e allarme (suono tipo sveglia in loop, anche in modalità silenziosa) con pulsante STOP.
- Con l'app chiusa: azione di Comandi Rapidi **"Controlla temperatura iPhone"**, da avviare con automazioni personali.
- Widget per schermata di blocco e Home, Live Activity "Monitoraggio calore" (schermata di blocco e Dynamic Island).
- Aggiornamento in background (solo "Background fetch"): iOS decide quando eseguirlo, non è garantito.
- Italiano e inglese, secondo la lingua del telefono. Nessuna connessione di rete, nessun dato raccolto.

## Screenshot

Generati automaticamente dal workflow sul simulatore iPhone 17 Pro.

<img src="docs/screenshots/icona.png" width="96" alt="Icona">

### Italiano

| Normale | Caldo | Molto caldo | Critico | Allarme con STOP | Impostazioni |
|---|---|---|---|---|---|
| <img src="docs/screenshots/it/1-normale.png" width="160"> | <img src="docs/screenshots/it/2-caldo.png" width="160"> | <img src="docs/screenshots/it/3-molto-caldo.png" width="160"> | <img src="docs/screenshots/it/4-critico.png" width="160"> | <img src="docs/screenshots/it/5-allarme.png" width="160"> | <img src="docs/screenshots/it/6-impostazioni.png" width="160"> |

### English

| Normale | Caldo | Molto caldo | Critico | Allarme con STOP | Impostazioni |
|---|---|---|---|---|---|
| <img src="docs/screenshots/en/1-normale.png" width="160"> | <img src="docs/screenshots/en/2-caldo.png" width="160"> | <img src="docs/screenshots/en/3-molto-caldo.png" width="160"> | <img src="docs/screenshots/en/4-critico.png" width="160"> | <img src="docs/screenshots/en/5-allarme.png" width="160"> | <img src="docs/screenshots/en/6-impostazioni.png" width="160"> |

### Widget

Anteprime generate dalle viste SwiftUI dei widget (test `WidgetPreviewTests`, in carica). Il tondo è mostrato in tinta unica, come sulla schermata di blocco.

#### Italiano

| Stato | Tondo (blocco) | Piccolo (Home) | Medio (Home) |
|---|---|---|---|
| Normale | <img src="docs/screenshots/widget/it/tondo-1-normale.png" width="80"> | <img src="docs/screenshots/widget/it/piccolo-1-normale.png" width="130"> | <img src="docs/screenshots/widget/it/medio-1-normale.png" width="270"> |
| Caldo | <img src="docs/screenshots/widget/it/tondo-2-caldo.png" width="80"> | <img src="docs/screenshots/widget/it/piccolo-2-caldo.png" width="130"> | <img src="docs/screenshots/widget/it/medio-2-caldo.png" width="270"> |
| Molto caldo | <img src="docs/screenshots/widget/it/tondo-3-molto-caldo.png" width="80"> | <img src="docs/screenshots/widget/it/piccolo-3-molto-caldo.png" width="130"> | <img src="docs/screenshots/widget/it/medio-3-molto-caldo.png" width="270"> |
| Critico | <img src="docs/screenshots/widget/it/tondo-4-critico.png" width="80"> | <img src="docs/screenshots/widget/it/piccolo-4-critico.png" width="130"> | <img src="docs/screenshots/widget/it/medio-4-critico.png" width="270"> |

#### English

| Stato | Tondo (blocco) | Piccolo (Home) | Medio (Home) |
|---|---|---|---|
| Normale | <img src="docs/screenshots/widget/en/tondo-1-normale.png" width="80"> | <img src="docs/screenshots/widget/en/piccolo-1-normale.png" width="130"> | <img src="docs/screenshots/widget/en/medio-1-normale.png" width="270"> |
| Caldo | <img src="docs/screenshots/widget/en/tondo-2-caldo.png" width="80"> | <img src="docs/screenshots/widget/en/piccolo-2-caldo.png" width="130"> | <img src="docs/screenshots/widget/en/medio-2-caldo.png" width="270"> |
| Molto caldo | <img src="docs/screenshots/widget/en/tondo-3-molto-caldo.png" width="80"> | <img src="docs/screenshots/widget/en/piccolo-3-molto-caldo.png" width="130"> | <img src="docs/screenshots/widget/en/medio-3-molto-caldo.png" width="270"> |
| Critico | <img src="docs/screenshots/widget/en/tondo-4-critico.png" width="80"> | <img src="docs/screenshots/widget/en/piccolo-4-critico.png" width="130"> | <img src="docs/screenshots/widget/en/medio-4-critico.png" width="270"> |

### Live Activity

Anteprime generate dalle viste SwiftUI della Live Activity (test `WidgetPreviewTests`). La Dynamic Island è simulata (capsula nera) con le stesse viste usate nelle regioni reali.

#### Italiano

| Stato | Schermata di blocco | Dynamic Island compatta | Dynamic Island estesa |
|---|---|---|---|
| Normale | <img src="docs/screenshots/live/it/blocco-1-normale.png" width="260"> | <img src="docs/screenshots/live/it/isola-compatta-1-normale.png" width="180"> | <img src="docs/screenshots/live/it/isola-estesa-1-normale.png" width="260"> |
| Caldo | <img src="docs/screenshots/live/it/blocco-2-caldo.png" width="260"> | <img src="docs/screenshots/live/it/isola-compatta-2-caldo.png" width="180"> | <img src="docs/screenshots/live/it/isola-estesa-2-caldo.png" width="260"> |
| Molto caldo | <img src="docs/screenshots/live/it/blocco-3-molto-caldo.png" width="260"> | <img src="docs/screenshots/live/it/isola-compatta-3-molto-caldo.png" width="180"> | <img src="docs/screenshots/live/it/isola-estesa-3-molto-caldo.png" width="260"> |
| Critico | <img src="docs/screenshots/live/it/blocco-4-critico.png" width="260"> | <img src="docs/screenshots/live/it/isola-compatta-4-critico.png" width="180"> | <img src="docs/screenshots/live/it/isola-estesa-4-critico.png" width="260"> |

#### English

| Stato | Schermata di blocco | Dynamic Island compatta | Dynamic Island estesa |
|---|---|---|---|
| Normale | <img src="docs/screenshots/live/en/blocco-1-normale.png" width="260"> | <img src="docs/screenshots/live/en/isola-compatta-1-normale.png" width="180"> | <img src="docs/screenshots/live/en/isola-estesa-1-normale.png" width="260"> |
| Caldo | <img src="docs/screenshots/live/en/blocco-2-caldo.png" width="260"> | <img src="docs/screenshots/live/en/isola-compatta-2-caldo.png" width="180"> | <img src="docs/screenshots/live/en/isola-estesa-2-caldo.png" width="260"> |
| Molto caldo | <img src="docs/screenshots/live/en/blocco-3-molto-caldo.png" width="260"> | <img src="docs/screenshots/live/en/isola-compatta-3-molto-caldo.png" width="180"> | <img src="docs/screenshots/live/en/isola-estesa-3-molto-caldo.png" width="260"> |
| Critico | <img src="docs/screenshots/live/en/blocco-4-critico.png" width="260"> | <img src="docs/screenshots/live/en/isola-compatta-4-critico.png" width="180"> | <img src="docs/screenshots/live/en/isola-estesa-4-critico.png" width="260"> |

## Installazione (PC Windows, Apple ID gratuito)

1. Scarica l'ultimo `TermoAllarme.ipa` (non serve essere collegati a GitHub):
   https://github.com/lennygr/termoallarme/releases/latest/download/TermoAllarme.ipa
   Le build precedenti sono nella pagina **Releases** (tag `build-<numero>`).
2. Collega l'iPhone al PC e installa l'.ipa con **Sideloadly** (come per le altre app), usando il tuo Apple ID gratuito.
3. Sull'iPhone: Impostazioni › Generali › VPN e gestione dispositivi › fidati del tuo Apple ID.
4. Se richiesto, attiva la **Modalità sviluppatore** (Impostazioni › Privacy e sicurezza).
5. Apri l'app e consenti le notifiche (servono per il controllo con l'app chiusa).

Limiti dell'account gratuito:
- l'app scade dopo **7 giorni**: va reinstallata (vedi sotto);
- massimo **3 app** installate con l'Apple ID gratuito;
- l'app usa due App ID separati: `com.leonardo.termoallarme` (app) e `com.leonardo.termoallarme.widget` (widget). Sideloadly li crea da solo.

## Reinstallazione ogni 7 giorni

Ripeti il punto 2 con lo stesso .ipa (o uno più recente), senza cancellare l'app: impostazioni, widget e automazioni restano.
Se l'app è già scaduta, si apre e si chiude subito: reinstallala e torna a funzionare.

## Widget

Due widget, entrambi chiamati **TermoAllarme - Stato del calore**:
- **Schermata di blocco** (tondo): anello a livelli (Normale 1/4 … Critico pieno), termometro al centro, nome corto dello stato in basso.
- **Home** (piccolo e medio, si cambia dal menu del widget): sfondo colorato per stato, termometro che si riempie, nome dello stato e un consiglio ("Tutto ok" se Normale).

Per aggiungerli: tieni premuto sulla schermata di blocco (o sulla Home) › Personalizza › Aggiungi widget › TermoAllarme.
Leggono lo stato direttamente; si aggiornano quando gira "Controlla temperatura iPhone", quando cambia lo stato con l'app aperta e circa ogni 15 minuti (decide iOS). Toccandoli si apre l'app.

## Live Activity "Monitoraggio calore"

- Parte da sola aprendo l'app (se **Monitoraggio sulla schermata di blocco** è attivo nelle Impostazioni, attivo di default); se ce n'è già una la riusa.
- Schermata di blocco: termometro, stato, consiglio, ora dell'ultimo controllo e fonte (App, Comandi Rapidi, In background).
- Dynamic Island: compatta (icona + stato corto) ed estesa (stato, consiglio, ora dell'ultimo controllo).
- Si aggiorna con l'app aperta, con l'azione "Controlla temperatura iPhone" e con l'aggiornamento in background.
- iOS la chiude dopo **8 ore**: 30 minuti prima arriva una notifica normale "Riapri TermoAllarme per continuare il monitoraggio". Riaprendo l'app riparte per altre 8 ore. Se riapri l'app prima di 7 ore viene riusata quella in corso.
- In Impostazioni c'è anche il pulsante **Avvia/Ferma**.

## Aggiornamento in background

L'app usa solo la modalità **Background fetch**: chiede a iOS di controllare circa ogni 15 minuti (stessa logica dell'azione di Comandi Rapidi: notifiche, ritorno a Normale, widget e Live Activity). **È iOS a decidere se e quando eseguirlo: non è garantito** (dipende da uso dell'app, batteria, Risparmio energetico, Aggiorna app in background attivo). Le automazioni di Comandi Rapidi restano il controllo affidabile.

## Controllo automatico con Comandi Rapidi

Con l'app chiusa iOS non permette controlli continui: il controllo lo fa l'azione **TermoAllarme › Controlla temperatura iPhone**, avviata da automazioni personali.

In Impostazioni › **Automazioni consigliate** c'è l'elenco da spuntare man mano che le crei (Caricatore collegato; Batteria sale sopra 30…90%; orari al sole 12:00…17:00), con l'azione da usare per ognuna, e il pulsante **Apri Comandi Rapidi**.

Per ogni automazione:
1. Apri **Comandi Rapidi** › **Automazione** › **+** (Nuova automazione).
2. Scegli l'evento:
   - **Livello batteria** › **Sale sopra** 30%. Ripeti creando un'automazione per 40, 50, 60, 70, 80 e 90% (controlli durante la ricarica).
   - **Caricatore** › **È collegato**.
   - **Ora del giorno**, una per ogni orario in cui il telefono sta al sole (es. 12:00, 13:00 … 17:00).
3. Seleziona **Esegui immediatamente** e disattiva **Notifica quando eseguito**.
4. Avanti › **Nuova automazione vuota** › Aggiungi azione:
   - se hai aggiunto il **comando rapido condiviso** (pulsante "Aggiungi comando rapido" nell'app): **Esegui comando rapido** › **TermoAllarme – Controllo**;
   - altrimenti: cerca **TermoAllarme** › **Controlla temperatura iPhone**.

   Fine.

L'azione legge lo stato e:
- alla soglia di allarme o oltre: notifica con suono di allarme;
- alla soglia di avviso: notifica con suono breve;
- se il controllo precedente era caldo e ora è Normale: notifica "Temperatura tornata normale".

L'azione restituisce a Comandi Rapidi il **Livello calore** (Normale, Caldo, Molto caldo, Critico) e il **Numero (0-3)**, utilizzabili nei passaggi successivi. Il parametro **Avvisa con notifica** (attivo di default) permette di disattivare le notifiche dell'azione.

In Impostazioni › Comandi Rapidi c'è il pulsante per aprire Comandi Rapidi sulle azioni di TermoAllarme e, quando sarà disponibile, quello per aggiungere il comando rapido condiviso.

Le notifiche **rispettano la modalità silenziosa**: con il telefono in silenzioso vedi solo il banner. Il suono dell'allarme con l'app aperta, invece, si sente anche in silenzioso (se il volume multimediale non è a zero).

Si può anche dire a Siri: "Controlla temperatura con TermoAllarme".

## Impostazioni

- **Soglia avviso**: Disattivato / Caldo / Molto caldo (predefinito Caldo).
- **Soglia allarme**: Caldo / Molto caldo / Critico (predefinito Molto caldo).
- **Tieni lo schermo acceso**: a schermo bloccato l'app non controlla la temperatura.
- **Prova allarme** e **Prova notifica** (la notifica arriva dopo 5 secondi).
- **Monitoraggio sulla schermata di blocco** (Live Activity) con pulsante Avvia/Ferma.
- **Aggiornamento in background**: spiegazione dei limiti (deciso da iOS, non garantito).
- **Automazioni consigliate** con caselle da spuntare e pulsante Apri Comandi Rapidi.

## Sviluppo

- Swift/SwiftUI, iOS 26+, solo iPhone verticale, nessuna libreria esterna.
- `project.yml` (XcodeGen) genera il progetto; il workflow `.github/workflows/build.yml` gira su un Mac di GitHub: test unitari sul simulatore, compilazione e `.ipa` non firmato come artifact.
- Logica separata dall'interfaccia in `Shared/Logic` (soglie, allarme, controllo da Comandi Rapidi e in background, regole della Live Activity), testata in `Tests/`.
- Modalità in background: solo `fetch`. Tutti i dati condivisi passano da `SharedStore`; App Groups pronti ma disattivati (`AppConfig.appGroupEnabled = false`, entitlement non collegati: vedi CLAUDE.md).
- Screenshot: `tools/screenshots.sh`, con argomenti di avvio (`-ScreenshotLevel` ecc.) compilati solo in Debug: non esistono nell'.ipa (il workflow lo verifica).
- Suoni e icona sono generati da `tools/make_sounds.py` e `tools/make_icon.py` (nessun diritto d'autore).
