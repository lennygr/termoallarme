import Foundation

/// Configurazione dell'app in un unico posto.
enum AppConfig {
    /// Link iCloud del comando rapido condiviso (es. https://www.icloud.com/shortcuts/...).
    /// Vuoto: il pulsante "Aggiungi comando rapido" non compare.
    static let sharedShortcutLink = ""

    /// Nome del comando rapido condiviso, mostrato nella guida alle automazioni.
    static let sharedShortcutName = "TermoAllarme – Controllo"

    static var sharedShortcutURL: URL? {
        sharedShortcutLink.isEmpty ? nil : URL(string: sharedShortcutLink)
    }

    /// App Group per condividere i dati con il widget. Richiede l'account sviluppatore a pagamento:
    /// per attivarlo vedi CLAUDE.md (entitlement in App/ e Widget/, da collegare in project.yml).
    static let appGroupID = "group.com.lennygr.termoallarme"
    static let appGroupEnabled = false
}
