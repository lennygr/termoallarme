# Regole per Claude

Ogni volta che si crea un .ipa definitivo da provare (compilazione riuscita su main e tutti i test superati):
- pubblicalo come file di una GitHub Release e dammi il link diretto;
- se la sessione gira sul mio PC Windows, scaricalo anche in %USERPROFILE%\Downloads, senza sovrascrivere né cancellare file già presenti: se esiste già un file con lo stesso nome, aggiungi il numero di build;
- se non hai accesso al mio PC, dimmelo e dammi solo il link.

Il numero di build (CFBundleVersion, uguale per app e widget) deve crescere a ogni .ipa:
il workflow lo imposta a `github.run_number`, lo stesso numero del tag della Release `build-<numero>`. Non fissarlo nel codice.

La grafica dell'app usa le API pubbliche di iOS per il Liquid Glass: `glassEffect`, `GlassEffectContainer`,
stili di pulsante `.glass` / `.glassProminent` (vedi `App/GlassStyle.swift`). Con "Riduci trasparenza" pannelli pieni,
con "Riduci movimento" niente pulsazione né onde; le animazioni si fermano con l'app in background.

Modalità in background: consentita SOLO "Background fetch" (`UIBackgroundModes = [fetch]`, BGAppRefreshTask
`com.leonardo.termoallarme.refresh`). Niente audio, posizione o altre modalità. La Live Activity usa solo
aggiornamenti locali (nessun push: account gratuito).

App Groups (oggi DISATTIVATI, servono l'account sviluppatore a pagamento). Per attivarli:
1. su developer.apple.com crea l'App Group `group.com.lennygr.termoallarme` e assegnalo agli App ID dell'app e del widget;
2. in `project.yml` aggiungi `CODE_SIGN_ENTITLEMENTS: App/TermoAllarme.entitlements` (app) e
   `CODE_SIGN_ENTITLEMENTS: Widget/TermoAllarmeWidget.entitlements` (widget) nei rispettivi `settings.base`;
3. in `Shared/AppConfig.swift` metti `appGroupEnabled = true`: `SharedStore` userà `UserDefaults(suiteName:)`
   e il widget leggerà da lì l'ultimo controllo;
4. tutto il salvataggio condiviso deve passare da `SharedStore` (mai `UserDefaults.standard` diretto per quei dati).
Finché `appGroupEnabled` è false gli entitlement NON vanno collegati: con l'Apple ID gratuito la firma fallirebbe.

Nota tecnica: il workflow `.github/workflows/build.yml` pubblica già da solo l'.ipa nella Release `build-<numero>`
(link diretto: `https://github.com/lennygr/termoallarme/releases/download/build-<numero>/TermoAllarme.ipa`).
