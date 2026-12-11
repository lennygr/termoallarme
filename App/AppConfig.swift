import Foundation

/// Configurazione dell'app in un unico posto.
enum AppConfig {
    /// Link iCloud del comando rapido condiviso (es. https://www.icloud.com/shortcuts/...).
    /// Vuoto: il pulsante "Aggiungi comando rapido" non compare.
    static let sharedShortcutLink = ""

    static var sharedShortcutURL: URL? {
        sharedShortcutLink.isEmpty ? nil : URL(string: sharedShortcutLink)
    }
}
