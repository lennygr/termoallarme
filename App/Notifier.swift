import UserNotifications

/// Notifiche locali (nessuna notifica push).
enum Notifier {
    static let alarmSound = UNNotificationSound(named: UNNotificationSoundName("alarm.wav"))
    static let warningSound = UNNotificationSound(named: UNNotificationSoundName("warning.wav"))

    static func requestPermission() async {
        _ = try? await UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge])
    }

    static func send(_ kind: CheckNotification, level: ThermalLevel, delay: TimeInterval? = nil) async {
        let content = UNMutableNotificationContent()
        let state = String(localized: level.title)
        switch kind {
        case .alarm:
            content.title = String(localized: "Temperature alarm")
            content.body = String(localized: "iPhone state: \(state). Unplug the charger and move it to the shade.")
            content.sound = alarmSound
        case .warning:
            content.title = String(localized: "iPhone is warming up")
            content.body = String(localized: "iPhone state: \(state). Unplug the charger and move it to the shade.")
            content.sound = warningSound
        case .backToNormal:
            content.title = String(localized: "Temperature back to normal")
            content.body = String(localized: "You can use and charge your iPhone again.")
            content.sound = .default
        }
        let trigger = delay.map { UNTimeIntervalNotificationTrigger(timeInterval: max(1, $0), repeats: false) }
        let request = UNNotificationRequest(identifier: UUID().uuidString, content: content, trigger: trigger)
        try? await UNUserNotificationCenter.current().add(request)
    }

    /// Promemoria prima che iOS chiuda la Live Activity (8 ore): notifica normale, suono predefinito,
    /// una sola in sospeso alla volta.
    static func scheduleLiveActivityReminder(at date: Date) async {
        let center = UNUserNotificationCenter.current()
        center.removePendingNotificationRequests(withIdentifiers: [LiveActivityPolicy.reminderID])
        let delay = date.timeIntervalSinceNow
        guard delay > 1 else { return }
        let content = UNMutableNotificationContent()
        content.title = "TermoAllarme"
        content.body = String(localized: "Open TermoAllarme again to keep monitoring.")
        content.sound = .default
        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: delay, repeats: false)
        try? await center.add(UNNotificationRequest(identifier: LiveActivityPolicy.reminderID, content: content, trigger: trigger))
    }

    static func cancelLiveActivityReminder() {
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: [LiveActivityPolicy.reminderID])
    }
}
