# TermoAllarme

App per iPhone che avvisa quando il telefono si scalda (in ricarica o al sole), così lo stacchi dal caricatore o lo metti all'ombra.

- Legge solo lo stato termico di iOS (`ProcessInfo.thermalState`): **Normale, Caldo, Molto caldo, Critico**. iOS non fornisce i gradi.
- Con l'app aperta: avviso (banner + suono breve) e allarme (suono tipo sveglia in loop, anche in modalità silenziosa) con pulsante STOP.
- Con l'app chiusa: azione di Comandi Rapidi **"Controlla temperatura iPhone"**, da avviare con automazioni personali.
- Widget per schermata di blocco e Home.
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

## Installazione (PC Windows, Apple ID gratuito)

1. Scarica l'ultimo `TermoAllarme.ipa`:
   - da GitHub: scheda **Actions** › ultima esecuzione riuscita di "Build IPA" › artifact **TermoAllarme-ipa** (è uno zip che contiene l'.ipa);
   - oppure da terminale, nella cartella del progetto:
     ```bash
     gh run download --repo lennygr/termoallarme --name TermoAllarme-ipa --dir build
     ```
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

Tieni premuto sulla schermata di blocco (o sulla Home) › Personalizza › Aggiungi widget › TermoAllarme.
Il widget mostra icona, colore, stato e ora dell'ultimo aggiornamento. iOS lo aggiorna circa ogni 15 minuti (decide iOS); ogni controllo da Comandi Rapidi lo aggiorna subito. Toccandolo si apre l'app.

## Controllo automatico con Comandi Rapidi

Con l'app chiusa iOS non permette controlli continui: il controllo lo fa l'azione **TermoAllarme › Controlla temperatura iPhone**, avviata da automazioni personali.

Per ogni automazione:
1. Apri **Comandi Rapidi** › **Automazione** › **+** (Nuova automazione).
2. Scegli l'evento:
   - **Livello batteria** › **Sale sopra** 30%. Ripeti creando un'automazione per 40, 50, 60, 70, 80 e 90% (controlli durante la ricarica).
   - **Caricatore** › **È collegato**.
   - **Ora del giorno**, una per ogni orario in cui il telefono sta al sole (es. 12:00, 13:00 … 17:00).
3. Seleziona **Esegui immediatamente** e disattiva **Notifica quando eseguito**.
4. Avanti › **Nuova automazione vuota** › Aggiungi azione › cerca **TermoAllarme** › **Controlla temperatura iPhone**. Fine.

L'azione legge lo stato e:
- alla soglia di allarme o oltre: notifica con suono di allarme;
- alla soglia di avviso: notifica con suono breve;
- se il controllo precedente era caldo e ora è Normale: notifica "Temperatura tornata normale".

Le notifiche **rispettano la modalità silenziosa**: con il telefono in silenzioso vedi solo il banner. Il suono dell'allarme con l'app aperta, invece, si sente anche in silenzioso (se il volume multimediale non è a zero).

Si può anche dire a Siri: "Controlla temperatura con TermoAllarme".

## Impostazioni

- **Soglia avviso**: Disattivato / Caldo / Molto caldo (predefinito Caldo).
- **Soglia allarme**: Caldo / Molto caldo / Critico (predefinito Molto caldo).
- **Tieni lo schermo acceso**: a schermo bloccato l'app non controlla la temperatura.
- **Prova allarme** e **Prova notifica** (la notifica arriva dopo 5 secondi).

## Sviluppo

- Swift/SwiftUI, iOS 26+, solo iPhone verticale, nessuna libreria esterna.
- `project.yml` (XcodeGen) genera il progetto; il workflow `.github/workflows/build.yml` gira su un Mac di GitHub: test unitari sul simulatore, compilazione e `.ipa` non firmato come artifact.
- Logica separata dall'interfaccia in `Shared/Logic` (soglie, allarme, controllo da Comandi Rapidi), testata in `Tests/`.
- Screenshot: `tools/screenshots.sh`, con argomenti di avvio (`-ScreenshotLevel` ecc.) compilati solo in Debug: non esistono nell'.ipa (il workflow lo verifica).
- Suoni e icona sono generati da `tools/make_sounds.py` e `tools/make_icon.py` (nessun diritto d'autore).
