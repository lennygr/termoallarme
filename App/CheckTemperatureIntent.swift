import AppIntents
import WidgetKit

/// Azione di Comandi Rapidi: gira senza aprire l'app e restituisce il livello di calore.
struct CheckTemperatureIntent: AppIntent {
    static let title: LocalizedStringResource = "Check iPhone temperature"
    static let description = IntentDescription("Reads the iPhone thermal state and notifies you if it is too hot.")
    static let openAppWhenRun = false

    @Parameter(title: "Send notification", default: true)
    var notify: Bool

    func perform() async throws -> some IntentResult & ReturnsValue<HeatReading> {
        let current = ThermalLevel.current
        let check = TemperatureCheck.run(current: current, notify: notify, defaults: .standard)
        if let kind = check.notification {
            await Notifier.send(kind, level: current)
        }
        WidgetCenter.shared.reloadAllTimelines()
        return .result(value: check.reading)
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
