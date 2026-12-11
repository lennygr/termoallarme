import ActivityKit
import UIKit

/// Gestisce la Live Activity "Monitoraggio calore" e il promemoria prima della chiusura dopo 8 ore.
@MainActor
enum LiveActivityController {
    private static var current: Activity<HeatActivityAttributes>? {
        Activity<HeatActivityAttributes>.activities.first { $0.activityState == .active || $0.activityState == .stale }
    }

    static var isRunning: Bool { current != nil }
    static var isAllowed: Bool { ActivityAuthorizationInfo().areActivitiesEnabled }

    /// All'apertura dell'app: riusa quella esistente se è recente, altrimenti ne avvia una nuova (8 ore da capo).
    static func startOrReuse(level: ThermalLevel, check: LastCheck?) async {
        let state = makeState(level: level, check: check)
        if let activity = current {
            if LiveActivityPolicy.shouldReuse(startedAt: activity.attributes.startedAt) {
                await activity.update(ActivityContent(state: state, staleDate: nil))
                await Notifier.scheduleLiveActivityReminder(at: LiveActivityPolicy.reminderDate(startedAt: activity.attributes.startedAt))
                return
            }
            await activity.end(nil, dismissalPolicy: .immediate)
        }
        await endOthers()
        guard isAllowed else { return }
        let attributes = HeatActivityAttributes(startedAt: .now)
        do {
            _ = try Activity.request(attributes: attributes,
                                     content: ActivityContent(state: state, staleDate: nil),
                                     pushType: nil)
            await Notifier.scheduleLiveActivityReminder(at: LiveActivityPolicy.reminderDate(startedAt: attributes.startedAt))
        } catch {
            // Live Activity non consentita o limite di iOS: l'app continua a funzionare senza.
        }
    }

    /// Aggiorna la Live Activity se esiste (app aperta, Comandi Rapidi, background).
    static func update(level: ThermalLevel, check: LastCheck?) async {
        guard let activity = current else { return }
        await activity.update(ActivityContent(state: makeState(level: level, check: check), staleDate: nil))
    }

    static func stop() async {
        for activity in Activity<HeatActivityAttributes>.activities {
            await activity.end(nil, dismissalPolicy: .immediate)
        }
        Notifier.cancelLiveActivityReminder()
    }

    private static func endOthers() async {
        for activity in Activity<HeatActivityAttributes>.activities {
            await activity.end(nil, dismissalPolicy: .immediate)
        }
    }

    private static func makeState(level: ThermalLevel, check: LastCheck?) -> HeatActivityAttributes.ContentState {
        UIDevice.current.isBatteryMonitoringEnabled = true
        let battery = UIDevice.current.batteryState
        return .init(level: level,
                     charging: battery == .charging || battery == .full,
                     checkedAt: check?.date ?? .now,
                     source: check?.source ?? .app)
    }
}
