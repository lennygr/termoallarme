import AppIntents
import Foundation

/// Valore restituito a Comandi Rapidi: "Livello calore".
enum HeatLevelAppEnum: String, AppEnum {
    case normal, warm, hot, critical

    static let typeDisplayRepresentation: TypeDisplayRepresentation = "Heat level"
    static let caseDisplayRepresentations: [HeatLevelAppEnum: DisplayRepresentation] = [
        .normal: "Normal",
        .warm: "Warm",
        .hot: "Hot",
        .critical: "Critical",
    ]

    init(_ level: ThermalLevel) {
        switch level {
        case .normal: self = .normal
        case .warm: self = .warm
        case .hot: self = .hot
        case .critical: self = .critical
        }
    }
}

/// Risultato dell'azione: livello (AppEnum) e numero da 0 a 3, usabili in Comandi Rapidi.
struct HeatReading: TransientAppEntity {
    static let typeDisplayRepresentation: TypeDisplayRepresentation = "Heat check"

    @Property(title: "Level")
    var level: HeatLevelAppEnum

    @Property(title: "Number (0-3)")
    var number: Int

    init() {}

    init(level: ThermalLevel) {
        self.init()
        self.level = HeatLevelAppEnum(level)
        self.number = level.rawValue
    }

    var displayRepresentation: DisplayRepresentation {
        HeatLevelAppEnum.caseDisplayRepresentations[level] ?? DisplayRepresentation(title: "\(number)")
    }
}

/// Logica dell'azione senza effetti di sistema (testabile): legge le soglie, decide la notifica, salva lo stato.
enum TemperatureCheck {
    static func run(current: ThermalLevel, notify: Bool, defaults: UserDefaults) -> (reading: HeatReading, notification: CheckNotification?) {
        let result = BackgroundCheck.evaluate(current: current,
                                              previouslyAlerted: defaults.bool(forKey: SettingsKey.lastCheckAlerted),
                                              thresholds: Thresholds.load(from: defaults))
        defaults.set(current.rawValue, forKey: SettingsKey.lastCheckedLevel)
        defaults.set(result.alerted, forKey: SettingsKey.lastCheckAlerted)
        return (HeatReading(level: current), notify ? result.notification : nil)
    }
}
