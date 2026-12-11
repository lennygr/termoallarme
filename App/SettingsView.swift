import AppIntents
import SwiftUI

/// Impostazioni: un solo foglio, pannelli di vetro sopra lo stesso sfondo della schermata principale.
struct SettingsView: View {
    @Environment(ThermalMonitor.self) private var monitor
    @Environment(\.dismiss) private var dismiss
    @Environment(\.openURL) private var openURL
    @AppStorage(SettingsKey.warning) private var warning = Thresholds.defaultWarning
    @AppStorage(SettingsKey.alarm) private var alarm = Thresholds.defaultAlarm
    @AppStorage(SettingsKey.keepScreenOn) private var keepScreenOn = false
    @AppStorage(SettingsKey.sharedShortcutAdded) private var sharedShortcutAdded = false

    var body: some View {
        NavigationStack {
            ScrollView {
                GlassEffectContainer(spacing: 16) {
                    VStack(alignment: .leading, spacing: 16) {
                        panel {
                            row("Warning threshold") {
                                Picker("Warning threshold", selection: $warning) {
                                    Text("Off").tag(WarningSetting.off)
                                    Text(ThermalLevel.warm.title).tag(WarningSetting.warm)
                                    Text(ThermalLevel.hot.title).tag(WarningSetting.hot)
                                }
                            }
                            Divider()
                            row("Alarm threshold") {
                                Picker("Alarm threshold", selection: $alarm) {
                                    ForEach(AlarmSetting.allCases) { Text($0.level.title).tag($0) }
                                }
                            }
                        }

                        panel(footer: "When the screen is locked the app does not check the temperature.") {
                            Toggle("Keep screen on", isOn: $keepScreenOn)
                        }

                        panel(footer: "The test notification arrives after 5 seconds: you can lock the phone in the meantime. Notifications respect silent mode.") {
                            HStack(spacing: 12) {
                                if monitor.isRinging {
                                    Button("Stop alarm", role: .destructive) { monitor.stop() }
                                        .glassButton(prominent: true)
                                        .tint(.red)
                                } else {
                                    Button("Test alarm") { monitor.testAlarm() }
                                        .glassButton()
                                }
                                Button("Test notification") { monitor.testNotification() }
                                    .glassButton()
                            }
                        }

                        panel(title: "Shortcuts") {
                            if let url = AppConfig.sharedShortcutURL {
                                Button { openURL(url) } label: {
                                    Label("Add shortcut", systemImage: "square.and.arrow.down")
                                }
                                .glassButton(prominent: true)
                                Text("Add the shared shortcut: it checks the temperature and is ready for automations.")
                                    .font(.footnote)
                                    .foregroundStyle(.secondary)
                            }
                            ShortcutsLink()
                                .shortcutsLinkStyle(.automaticOutline)
                        }

                        panel(title: "Automatic check") {
                            Group {
                                Text("With the app closed, the check is done by the Shortcuts app. Create these personal automations:")
                                Text("1. Open Shortcuts › Automation › + (New Automation).")
                                Text("2. Choose Battery Level › Rises Above 30%. Repeat for 40, 50, 60, 70, 80 and 90%: checks while charging.")
                                Text("3. Choose Charger › Is Connected.")
                                Text("4. Choose Time of Day for the hours when the phone is in the sun (e.g. every hour from 12 to 17, one automation per time).")
                                Text("5. For each one: select Run Immediately and turn off Notify When Run.")
                                guideActionStep
                                Text("Notifications respect silent mode: with the ring/silent switch on silent you will only see the banner.")
                                    .foregroundStyle(.secondary)
                            }
                            .font(.subheadline)
                            .fixedSize(horizontal: false, vertical: true)
                        }

                        Text("Version \(Self.appVersion) (build \(Self.buildNumber))")
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                            .frame(maxWidth: .infinity)
                            .padding(.bottom, 8)
                    }
                    .padding()
                }
            }
            .background(AnimatedHeatBackground(level: monitor.level))
            .navigationTitle("Settings")
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }

    /// Passo 6 della guida: con il comando rapido condiviso l'automazione avvia quello.
    @ViewBuilder private var guideActionStep: some View {
        if AppConfig.sharedShortcutURL == nil {
            Text("6. As the action, choose TermoAllarme › Check iPhone temperature.")
        } else if sharedShortcutAdded {
            Text("6. As the action, choose Run Shortcut and select the shared TermoAllarme shortcut you added.")
        } else {
            Text("6. As the action, choose Run Shortcut and select the shared TermoAllarme shortcut (add it with the button above). If you haven't added it, choose TermoAllarme › Check iPhone temperature.")
        }
    }

    private func panel(title: LocalizedStringKey? = nil, footer: LocalizedStringKey? = nil,
                       @ViewBuilder content: () -> some View) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            if let title {
                Text(title).font(.headline)
            }
            VStack(alignment: .leading, spacing: 12) { content() }
                .padding(16)
                .frame(maxWidth: .infinity, alignment: .leading)
                .glassPanel(cornerRadius: 24)
            if let footer {
                Text(footer)
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                    .padding(.horizontal, 8)
            }
        }
    }

    private func row(_ label: LocalizedStringKey, @ViewBuilder picker: () -> some View) -> some View {
        HStack {
            Text(label)
            Spacer()
            picker()
                .pickerStyle(.menu)
                .labelsHidden()
        }
    }

    static let appVersion = Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "?"
    static let buildNumber = Bundle.main.object(forInfoDictionaryKey: "CFBundleVersion") as? String ?? "?"
}
