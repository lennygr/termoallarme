import Foundation

/// Scelta per la soglia di avviso nelle Impostazioni.
enum WarningSetting: String, CaseIterable, Identifiable {
    case off, warm, hot
    var id: String { rawValue }
    var level: ThermalLevel? {
        switch self {
        case .off: return nil
        case .warm: return .warm
        case .hot: return .hot
        }
    }
}

/// Scelta per la soglia di allarme nelle Impostazioni.
enum AlarmSetting: String, CaseIterable, Identifiable {
    case warm, hot, critical
    var id: String { rawValue }
    var level: ThermalLevel {
        switch self {
        case .warm: return .warm
        case .hot: return .hot
        case .critical: return .critical
        }
    }
}

/// Chiavi di UserDefaults usate da app e App Intent.
enum SettingsKey {
    static let warning = "warningThreshold"
    static let alarm = "alarmThreshold"
    static let keepScreenOn = "keepScreenOn"
    static let lastCheckedLevel = "lastCheckedLevel"
    static let lastCheckAlerted = "lastCheckAlerted"
    static let lastCheckDate = "lastCheckDate"
    static let lastCheckSource = "lastCheckSource"
    static let liveActivityEnabled = "liveActivityEnabled"
    static let automationChecklist = "automationChecklist"
    static let askedNotifications = "askedNotifications"
    static let sharedShortcutDismissed = "sharedShortcutDismissed"
    static let sharedShortcutAdded = "sharedShortcutAdded"
}

/// Soglie attive: quando avvisare e quando suonare l'allarme.
struct Thresholds: Equatable {
    var warning: ThermalLevel?
    var alarm: ThermalLevel

    static let defaultWarning = WarningSetting.warm
    static let defaultAlarm = AlarmSetting.hot
    static let `default` = Thresholds(warning: defaultWarning.level, alarm: defaultAlarm.level)

    /// Legge le soglie salvate dalle Impostazioni (valori predefiniti se mancano).
    static func load(from defaults: UserDefaults) -> Thresholds {
        let w = defaults.string(forKey: SettingsKey.warning).flatMap(WarningSetting.init(rawValue:)) ?? defaultWarning
        let a = defaults.string(forKey: SettingsKey.alarm).flatMap(AlarmSetting.init(rawValue:)) ?? defaultAlarm
        return Thresholds(warning: w.level, alarm: a.level)
    }

    func isAlarm(_ level: ThermalLevel) -> Bool { level >= alarm }

    func isWarning(_ level: ThermalLevel) -> Bool {
        guard let warning, !isAlarm(level) else { return false }
        return level >= warning
    }

    /// Vero se lo stato fa scattare avviso o allarme.
    func isHot(_ level: ThermalLevel) -> Bool { isAlarm(level) || isWarning(level) }
}
