import AppIntents
import SwiftUI

/// Impostazioni: un solo foglio, pannelli di vetro sopra lo stesso sfondo della schermata principale.
struct SettingsView: View {
    @Environment(ThermalMonitor.self) private var monitor
    @Environment(\.dismiss) private var dismiss
    @Environment(\.openURL) private var openURL
    @AppStorage(SettingsKey.warning, store: SharedStore.shared.defaults) private var warning = Thresholds.defaultWarning
    @AppStorage(SettingsKey.alarm, store: SharedStore.shared.defaults) private var alarm = Thresholds.defaultAlarm
    @AppStorage(SettingsKey.liveActivityEnabled, store: SharedStore.shared.defaults) private var liveActivityEnabled = true
    @AppStorage(SettingsKey.automationChecklist) private var checklist = ""
    @State private var liveActivityRunning = false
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

                        panel(title: "Lock Screen monitoring",
                              footer: "Live Activity on the Lock Screen and in the Dynamic Island. iOS ends it after 8 hours: 30 minutes before, a notification reminds you to reopen the app.") {
                            Toggle("Lock Screen monitoring", isOn: $liveActivityEnabled)
                            if liveActivityEnabled {
                                if liveActivityRunning {
                                    Button("Stop", role: .destructive) {
                                        Task { await LiveActivityController.stop(); refreshLiveActivityState() }
                                    }
                                    .glassButton()
                                } else {
                                    Button("Start") {
                                        Task { await monitor.startLiveActivityIfEnabled(); refreshLiveActivityState() }
                                    }
                                    .glassButton(prominent: true)
                                }
                                if !LiveActivityController.isAllowed {
                                    Text("Live Activities are turned off for TermoAllarme in the iOS Settings app.")
                                        .font(.footnote)
                                        .foregroundStyle(.secondary)
                                }
                            }
                        }
                        .onChange(of: liveActivityEnabled) { _, on in
                            Task {
                                if on { await monitor.startLiveActivityIfEnabled() } else { await LiveActivityController.stop() }
                                refreshLiveActivityState()
                            }
                        }

                        panel(title: "Background update") {
                            Text("The app also asks iOS to check in the background about every 15 minutes. iOS decides if and when to run it: it is not guaranteed, so the Shortcuts automations remain the reliable check.")
                                .font(.subheadline)
                                .fixedSize(horizontal: false, vertical: true)
                        }

                        panel(title: "Recommended automations", footer: "Tick the ones you have created in the Shortcuts app.") {
                            ForEach(AutomationItem.all) { item in
                                Button { toggle(item) } label: {
                                    HStack(alignment: .top, spacing: 12) {
                                        Image(systemName: isChecked(item) ? "checkmark.circle.fill" : "circle")
                                            .font(.title3)
                                        VStack(alignment: .leading, spacing: 2) {
                                            Text(verbatim: item.title)
                                            Text(verbatim: AutomationItem.actionLine)
                                                .font(.caption)
                                                .foregroundStyle(.secondary)
                                        }
                                        Spacer(minLength: 0)
                                    }
                                    .contentShape(Rectangle())
                                }
                                .buttonStyle(.plain)
                            }
                            Button {
                                if let url = URL(string: "shortcuts://") { openURL(url) }
                            } label: {
                                Label("Open Shortcuts", systemImage: "arrow.up.forward.app")
                            }
                            .glassButton()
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
            .onAppear { refreshLiveActivityState() }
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

    private func refreshLiveActivityState() {
        liveActivityRunning = LiveActivityController.isRunning
    }

    private func isChecked(_ item: AutomationItem) -> Bool {
        checklist.split(separator: ",").contains(Substring(item.id))
    }

    private func toggle(_ item: AutomationItem) {
        var ids = Set(checklist.split(separator: ",").map(String.init))
        if ids.contains(item.id) { ids.remove(item.id) } else { ids.insert(item.id) }
        checklist = ids.sorted().joined(separator: ",")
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

/// Automazioni personali consigliate (spuntate a mano dall'utente).
struct AutomationItem: Identifiable {
    let id: String
    let title: String

    static var all: [AutomationItem] {
        [AutomationItem(id: "charger", title: String(localized: "Charger is connected"))]
            + stride(from: 30, through: 90, by: 10).map {
                AutomationItem(id: "battery\($0)", title: String(localized: "Battery rises above") + " \($0)%")
            }
            + (12...17).map {
                AutomationItem(id: "sun\($0)", title: String(localized: "Time of day (sun)") + " \($0):00")
            }
    }

    /// "Azione: Esegui comando rapido › [comando condiviso]" oppure "TermoAllarme › Controlla temperatura iPhone".
    static var actionLine: String {
        let action = String(localized: "Action:")
        if AppConfig.sharedShortcutURL != nil {
            return "\(action) \(String(localized: "Run Shortcut")) › \(AppConfig.sharedShortcutName)"
        }
        return "\(action) TermoAllarme › \(String(localized: "Check iPhone temperature"))"
    }
}
