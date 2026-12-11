import Foundation

/// Da dove arriva un controllo della temperatura.
enum CheckSource: String, CaseIterable, Codable, Sendable {
    case app, shortcuts, background
}

/// Ultimo controllo: stato, ora e fonte.
struct LastCheck: Equatable, Sendable {
    let date: Date
    let level: ThermalLevel
    let source: CheckSource
}

/// Unico punto di salvataggio dei dati condivisi (soglie, ultimo stato, ultimo controllo, monitoraggio).
/// Oggi usa UserDefaults.standard; con AppConfig.appGroupEnabled usa l'App Group, leggibile anche dal widget.
struct SharedStore {
    let defaults: UserDefaults

    init(defaults: UserDefaults) { self.defaults = defaults }

    static var shared: SharedStore {
        if AppConfig.appGroupEnabled, let group = UserDefaults(suiteName: AppConfig.appGroupID) {
            return SharedStore(defaults: group)
        }
        return SharedStore(defaults: .standard)
    }

    var thresholds: Thresholds { Thresholds.load(from: defaults) }

    func setThresholds(warning: WarningSetting, alarm: AlarmSetting) {
        defaults.set(warning.rawValue, forKey: SettingsKey.warning)
        defaults.set(alarm.rawValue, forKey: SettingsKey.alarm)
    }

    var lastCheckedLevel: ThermalLevel? {
        (defaults.object(forKey: SettingsKey.lastCheckedLevel) as? Int).flatMap(ThermalLevel.init(rawValue:))
    }

    var lastCheckAlerted: Bool {
        get { defaults.bool(forKey: SettingsKey.lastCheckAlerted) }
        nonmutating set { defaults.set(newValue, forKey: SettingsKey.lastCheckAlerted) }
    }

    var lastCheck: LastCheck? {
        guard let level = lastCheckedLevel,
              let time = defaults.object(forKey: SettingsKey.lastCheckDate) as? Double,
              let source = defaults.string(forKey: SettingsKey.lastCheckSource).flatMap(CheckSource.init(rawValue:))
        else { return nil }
        return LastCheck(date: Date(timeIntervalSince1970: time), level: level, source: source)
    }

    func record(_ check: LastCheck) {
        defaults.set(check.level.rawValue, forKey: SettingsKey.lastCheckedLevel)
        defaults.set(check.date.timeIntervalSince1970, forKey: SettingsKey.lastCheckDate)
        defaults.set(check.source.rawValue, forKey: SettingsKey.lastCheckSource)
    }

    /// Interruttore "Monitoraggio sulla schermata di blocco" (attivo di default).
    var liveActivityEnabled: Bool {
        get { defaults.object(forKey: SettingsKey.liveActivityEnabled) as? Bool ?? true }
        nonmutating set { defaults.set(newValue, forKey: SettingsKey.liveActivityEnabled) }
    }
}
