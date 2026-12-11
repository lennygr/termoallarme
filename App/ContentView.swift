import SwiftUI
import UserNotifications

struct ContentView: View {
    @Environment(ThermalMonitor.self) private var monitor
    @Environment(\.scenePhase) private var scenePhase
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.openURL) private var openURL
    @AppStorage(SettingsKey.keepScreenOn) private var keepScreenOn = false
    @AppStorage(SettingsKey.askedNotifications) private var askedNotifications = false
    @AppStorage(SettingsKey.sharedShortcutDismissed) private var sharedShortcutDismissed = false
    @AppStorage(SettingsKey.sharedShortcutAdded) private var sharedShortcutAdded = false
    @State private var showSettings = false

    var body: some View {
        ZStack {
            AnimatedHeatBackground(level: monitor.level)

            GlassEffectContainer(spacing: 20) {
                VStack(spacing: 16) {
                    HStack {
                        Spacer()
                        Button { showSettings = true } label: {
                            Image(systemName: "gearshape.fill")
                                .font(.title2)
                                .padding(6)
                        }
                        .glassButton()
                        .buttonBorderShape(.circle)
                        .accessibilityLabel(Text("Settings"))
                    }

                    if monitor.showWarningBanner {
                        Label("iPhone is warming up", systemImage: "exclamationmark.triangle.fill")
                            .font(.headline)
                            .padding()
                            .frame(maxWidth: .infinity)
                            .glassPanel(cornerRadius: 20, tint: .yellow)
                    }
                    if monitor.volumeIsZero {
                        Label("Media volume is zero: the alarm will not be heard.", systemImage: "speaker.slash.fill")
                            .font(.subheadline)
                            .padding()
                            .frame(maxWidth: .infinity)
                            .glassPanel(cornerRadius: 20, tint: .red)
                    }
                    if let url = AppConfig.sharedShortcutURL, !sharedShortcutDismissed {
                        sharedShortcutCard(url)
                    }

                    Spacer(minLength: 0)

                    AnimatedThermometer(level: monitor.level,
                                        animate: scenePhase == .active && !reduceMotion)

                    Spacer(minLength: 0)

                    VStack(spacing: 12) {
                        Text(monitor.level.title)
                            .font(.system(size: 40, weight: .bold, design: .rounded))
                        let tips = Advice.tips(for: monitor.level, charging: monitor.isCharging)
                        if !tips.isEmpty {
                            VStack(alignment: .leading, spacing: 8) {
                                ForEach(tips, id: \.self) { tip in
                                    Label(tip.text, systemImage: tip.symbol)
                                        .font(.title3)
                                }
                            }
                        }
                    }
                    .padding(.vertical, 20)
                    .padding(.horizontal, 16)
                    .frame(maxWidth: .infinity)
                    .glassPanel()

                    if monitor.isRinging {
                        Button { monitor.stop() } label: {
                            Text("STOP")
                                .font(.system(size: 44, weight: .heavy))
                                .frame(maxWidth: .infinity, minHeight: 90)
                        }
                        .glassButton(prominent: true)
                        .tint(.red)
                    }
                }
                .padding()
            }
        }
        .sheet(isPresented: $showSettings) { SettingsView() }
        .onAppear { UIApplication.shared.isIdleTimerDisabled = keepScreenOn }
        .onChange(of: keepScreenOn) { _, on in UIApplication.shared.isIdleTimerDisabled = on }
        .task {
            #if DEBUG
            if ScreenshotMode.isActive {
                showSettings = ScreenshotMode.showSettings
                return
            }
            #endif
            if !askedNotifications {
                askedNotifications = true
                await Notifier.requestPermission()
            }
        }
    }

    /// Invito ad aggiungere il comando rapido condiviso: resta finché l'utente non tocca Fatto o lo chiude.
    private func sharedShortcutCard(_ url: URL) -> some View {
        HStack(spacing: 10) {
            Button { openURL(url) } label: {
                Label("Add shortcut", systemImage: "square.and.arrow.down")
                    .font(.headline)
            }
            .glassButton(prominent: true)
            Spacer(minLength: 0)
            Button(String(localized: "shortcut.done", defaultValue: "Done")) {
                sharedShortcutAdded = true
                sharedShortcutDismissed = true
            }
            .glassButton()
            Button { sharedShortcutDismissed = true } label: {
                Image(systemName: "xmark")
            }
            .glassButton()
            .buttonBorderShape(.circle)
            .accessibilityLabel(Text("Close"))
        }
        .padding(10)
        .glassPanel(cornerRadius: 26)
    }
}

extension Advice {
    var text: LocalizedStringKey {
        switch self {
        case .unplug: return "Unplug the charger"
        case .removeCase: return "Remove the case"
        case .shade: return "Move it to the shade"
        case .closeApps: return "Close heavy apps and lower the brightness"
        case .noFridge: return "Don't put it in the fridge or freezer"
        }
    }

    var symbol: String {
        switch self {
        case .unplug: return "powerplug"
        case .removeCase: return "iphone"
        case .shade: return "sun.max"
        case .closeApps: return "sun.min"
        case .noFridge: return "snowflake"
        }
    }
}
