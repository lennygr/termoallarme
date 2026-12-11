import Foundation

/// Logica comune a Comandi Rapidi e aggiornamento in background (senza effetti di sistema, testabile):
/// legge le soglie, decide la notifica, salva l'ultimo controllo con ora e fonte.
enum TemperatureCheck {
    struct Outcome: Equatable {
        let level: ThermalLevel
        let notification: CheckNotification?
    }

    static func run(current: ThermalLevel, notify: Bool, source: CheckSource,
                    store: SharedStore, now: Date = .now) -> Outcome {
        let result = BackgroundCheck.evaluate(current: current,
                                              previouslyAlerted: store.lastCheckAlerted,
                                              thresholds: store.thresholds)
        store.record(LastCheck(date: now, level: current, source: source))
        store.lastCheckAlerted = result.alerted
        return Outcome(level: current, notification: notify ? result.notification : nil)
    }
}

/// Cosa fare quando gira l'aggiornamento in background (BGAppRefreshTask).
enum BackgroundRefresh {
    static let identifier = "com.leonardo.termoallarme.refresh"
    /// Intervallo richiesto a iOS; il momento reale lo decide iOS e non è garantito.
    static let interval: TimeInterval = 15 * 60

    struct Plan: Equatable {
        let outcome: TemperatureCheck.Outcome
        let updateLiveActivity: Bool
        let reloadWidgets: Bool
        let nextEarliestBegin: Date
    }

    static func run(current: ThermalLevel, store: SharedStore, now: Date = .now) -> Plan {
        let outcome = TemperatureCheck.run(current: current, notify: true, source: .background, store: store, now: now)
        return Plan(outcome: outcome,
                    updateLiveActivity: store.liveActivityEnabled,
                    reloadWidgets: true,
                    nextEarliestBegin: now.addingTimeInterval(interval))
    }
}

/// Regole della Live Activity: iOS la chiude dopo 8 ore.
enum LiveActivityPolicy {
    static let maxDuration: TimeInterval = 8 * 3600
    static let reminderBefore: TimeInterval = 30 * 60
    /// Oltre questa età, riaprendo l'app la Live Activity viene sostituita da una nuova (8 ore da capo).
    static let reuseLimit: TimeInterval = 7 * 3600
    static let reminderID = "liveActivityExpiry"

    static func reminderDate(startedAt: Date) -> Date {
        startedAt.addingTimeInterval(maxDuration - reminderBefore)
    }

    static func shouldReuse(startedAt: Date, now: Date = .now) -> Bool {
        now.timeIntervalSince(startedAt) < reuseLimit
    }
}
