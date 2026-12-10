import AppIntents
import WidgetKit

/// Azione di Comandi Rapidi: gira senza aprire l'app.
struct CheckTemperatureIntent: AppIntent {
    static let title: LocalizedStringResource = "Check iPhone temperature"
    static let description = IntentDescription("Reads the iPhone thermal state and notifies you if it is too hot.")
    static let openAppWhenRun = false

    func perform() async throws -> some IntentResult & ReturnsValue<String> {
        let defaults = UserDefaults.standard
        let current = ThermalLevel.current
        let previous = defaults.object(forKey: SettingsKey.lastCheckedLevel) as? Int
        let thresholds = Thresholds.load(from: defaults)

        if let kind = BackgroundCheck.evaluate(current: current,
                                               previous: previous.flatMap(ThermalLevel.init(rawValue:)),
                                               thresholds: thresholds) {
            await Notifier.send(kind, level: current)
        }
        defaults.set(current.rawValue, forKey: SettingsKey.lastCheckedLevel)
        WidgetCenter.shared.reloadAllTimelines()
        return .result(value: String(localized: current.title))
    }
}

struct TermoShortcuts: AppShortcutsProvider {
    static var appShortcuts: [AppShortcut] {
        AppShortcut(
            intent: CheckTemperatureIntent(),
            phrases: [
                "Check temperature with \(.applicationName)",
                "\(.applicationName) check temperature",
            ],
            shortTitle: "Check temperature",
            systemImageName: "thermometer.medium"
        )
    }
}
