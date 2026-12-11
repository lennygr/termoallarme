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
        let store = SharedStore.shared
        let check = TemperatureCheck.run(current: current, notify: notify, source: .shortcuts, store: store)
        if let kind = check.notification {
            await Notifier.send(kind, level: current)
        }
        WidgetCenter.shared.reloadAllTimelines()
        if store.liveActivityEnabled {
            await LiveActivityController.update(level: current, check: store.lastCheck)
        }
        return .result(value: HeatReading(level: current))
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
