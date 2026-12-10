import SwiftUI

struct SettingsView: View {
    @Environment(ThermalMonitor.self) private var monitor
    @Environment(\.dismiss) private var dismiss
    @AppStorage(SettingsKey.warning) private var warning = Thresholds.defaultWarning
    @AppStorage(SettingsKey.alarm) private var alarm = Thresholds.defaultAlarm
    @AppStorage(SettingsKey.keepScreenOn) private var keepScreenOn = false

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    Picker("Warning threshold", selection: $warning) {
                        Text("Off").tag(WarningSetting.off)
                        Text(ThermalLevel.warm.title).tag(WarningSetting.warm)
                        Text(ThermalLevel.hot.title).tag(WarningSetting.hot)
                    }
                    Picker("Alarm threshold", selection: $alarm) {
                        ForEach(AlarmSetting.allCases) { Text($0.level.title).tag($0) }
                    }
                }

                Section {
                    Toggle("Keep screen on", isOn: $keepScreenOn)
                } footer: {
                    Text("When the screen is locked the app does not check the temperature.")
                }

                Section {
                    if monitor.isRinging {
                        Button("Stop alarm", role: .destructive) { monitor.stop() }
                    } else {
                        Button("Test alarm") { monitor.testAlarm() }
                    }
                    Button("Test notification") { monitor.testNotification() }
                } footer: {
                    Text("The test notification arrives after 5 seconds: you can lock the phone in the meantime. Notifications respect silent mode.")
                }

                Section("Automatic check") {
                    Text("With the app closed, the check is done by the Shortcuts app. Create these personal automations:")
                    Text("1. Open Shortcuts › Automation › + (New Automation).")
                    Text("2. Choose Battery Level › Rises Above 30%. Repeat for 40, 50, 60, 70, 80 and 90%: checks while charging.")
                    Text("3. Choose Charger › Is Connected.")
                    Text("4. Choose Time of Day for the hours when the phone is in the sun (e.g. every hour from 12 to 17, one automation per time).")
                    Text("5. For each one: select Run Immediately and turn off Notify When Run.")
                    Text("6. As the action, choose TermoAllarme › Check iPhone temperature.")
                    Text("Notifications respect silent mode: with the ring/silent switch on silent you will only see the banner.")
                        .foregroundStyle(.secondary)
                }
                .font(.subheadline)

                Section {
                } footer: {
                    Text("Version \(Self.appVersion) (build \(Self.buildNumber))")
                        .frame(maxWidth: .infinity)
                }
            }
            .navigationTitle("Settings")
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }

    static let appVersion = Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "?"
    static let buildNumber = Bundle.main.object(forInfoDictionaryKey: "CFBundleVersion") as? String ?? "?"
}
