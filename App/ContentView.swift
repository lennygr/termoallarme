import SwiftUI
import UserNotifications

struct ContentView: View {
    @Environment(ThermalMonitor.self) private var monitor
    @AppStorage(SettingsKey.keepScreenOn) private var keepScreenOn = false
    @AppStorage(SettingsKey.askedNotifications) private var askedNotifications = false
    @State private var showSettings = false

    var body: some View {
        VStack(spacing: 24) {
            HStack {
                Spacer()
                Button { showSettings = true } label: {
                    Image(systemName: "gearshape.fill").font(.title2)
                }
                .accessibilityLabel(Text("Settings"))
            }

            if monitor.showWarningBanner {
                Label("iPhone is warming up", systemImage: "exclamationmark.triangle.fill")
                    .font(.headline)
                    .padding()
                    .frame(maxWidth: .infinity)
                    .background(.yellow.opacity(0.3), in: .rect(cornerRadius: 14))
            }
            if monitor.volumeIsZero {
                Label("Media volume is zero: the alarm will not be heard.", systemImage: "speaker.slash.fill")
                    .font(.subheadline)
                    .padding()
                    .frame(maxWidth: .infinity)
                    .background(.red.opacity(0.2), in: .rect(cornerRadius: 14))
            }

            Spacer()

            Image(systemName: monitor.level.symbol)
                .font(.system(size: 160))
                .foregroundStyle(monitor.level.color)
            Text(monitor.level.title)
                .font(.largeTitle.bold())

            VStack(alignment: .leading, spacing: 10) {
                ForEach(Advice.tips(for: monitor.level, charging: monitor.isCharging), id: \.self) { tip in
                    Label(tip.text, systemImage: tip.symbol)
                        .font(.title3)
                }
            }

            Spacer()

            if monitor.isRinging {
                Button { monitor.stop() } label: {
                    Text("STOP")
                        .font(.system(size: 44, weight: .heavy))
                        .frame(maxWidth: .infinity, minHeight: 110)
                }
                .buttonStyle(.borderedProminent)
                .tint(.red)
            }
        }
        .padding()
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
