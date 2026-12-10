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
        let thresholds = Thresholds.load(from: defaults)
        let result = BackgroundCheck.evaluate(current: current,
                                              previouslyAlerted: defaults.bool(forKey: SettingsKey.lastCheckAlerted),
                                              thresholds: thresholds)
        if let kind = result.notification {
            await Notifier.send(kind, level: current)
        }
        defaults.set(current.rawValue, forKey: SettingsKey.lastCheckedLevel)
        defaults.set(result.alerted, forKey: SettingsKey.lastCheckAlerted)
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
