import SwiftUI
import WidgetKit
import XCTest

/// Genera le anteprime dei widget (README) dalle viste SwiftUI reali.
/// Cartella di uscita: variabile d'ambiente WIDGET_PREVIEW_DIR (docs/screenshots dal workflow, via TEST_RUNNER_WIDGET_PREVIEW_DIR):
/// widget in widget/<lingua>, Live Activity in live/<lingua>.
@MainActor
final class WidgetPreviewTests: XCTestCase {
    func testTextsAreLocalized() {
        XCTAssertEqual(WidgetText.title(.hot, lang: "it"), "Molto caldo")
        XCTAssertEqual(WidgetText.shortTitle(.hot, lang: "it"), "M. caldo")
        XCTAssertEqual(WidgetText.shortTitle(.normal, lang: "en"), "OK")
        XCTAssertEqual(WidgetText.tip(.normal, charging: true, lang: "it"), "Tutto ok")
        XCTAssertEqual(WidgetText.tip(.warm, charging: true, lang: "it"), "Stacca il caricatore")
        XCTAssertEqual(WidgetText.tip(.hot, charging: false, lang: "en"), "Move it to the shade")
    }

    func testRenderPreviews() throws {
        guard let dir = ProcessInfo.processInfo.environment["WIDGET_PREVIEW_DIR"] else {
            throw XCTSkip("WIDGET_PREVIEW_DIR non impostata")
        }
        let names: [ThermalLevel: String] = [.normal: "1-normale", .warm: "2-caldo", .hot: "3-molto-caldo", .critical: "4-critico"]
        for lang in ["it", "en"] {
            let folder = URL(fileURLWithPath: dir).appendingPathComponent("widget").appendingPathComponent(lang)
            let liveFolder = URL(fileURLWithPath: dir).appendingPathComponent("live").appendingPathComponent(lang)
            try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
            try FileManager.default.createDirectory(at: liveFolder, withIntermediateDirectories: true)
            for level in ThermalLevel.allCases {
                let entry = ThermalEntry(date: .now, level: level, charging: true)
                let name = names[level]!
                try save(lockPreview(entry, lang), to: folder.appendingPathComponent("tondo-\(name).png"))
                try save(homePreview(entry, .systemSmall, lang, width: 170), to: folder.appendingPathComponent("piccolo-\(name).png"))
                try save(homePreview(entry, .systemMedium, lang, width: 364), to: folder.appendingPathComponent("medio-\(name).png"))
                let state = HeatActivityAttributes.ContentState(level: level, charging: true,
                                                                checkedAt: Self.sampleTime, source: .background)
                try save(liveLockPreview(state, lang), to: liveFolder.appendingPathComponent("blocco-\(name).png"))
                try save(islandCompactPreview(state, lang), to: liveFolder.appendingPathComponent("isola-compatta-\(name).png"))
                try save(islandExpandedPreview(state, lang), to: liveFolder.appendingPathComponent("isola-estesa-\(name).png"))
            }
        }
    }

    /// Tondo in tinta unica bianca su sfondo scuro, come sulla schermata di blocco.
    private func lockPreview(_ entry: ThermalEntry, _ lang: String) -> some View {
        ZStack {
            Color(white: 0.12)
            ZStack {
                Circle().fill(.white.opacity(0.18))
                LockCircleView(entry: entry, lang: lang)
            }
            .frame(width: 76, height: 76)
            .foregroundStyle(.white)
            .tint(.white)
        }
        .frame(width: 110, height: 110)
        .environment(\.colorScheme, .dark)
    }

    private func homePreview(_ entry: ThermalEntry, _ family: WidgetFamily, _ lang: String, width: CGFloat) -> some View {
        ZStack {
            HeatBackground(level: entry.level)
            HomeWidgetView(entry: entry, family: family, lang: lang).padding(16)
        }
        .frame(width: width, height: 170)
        .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
        .padding(6)
    }

    /// Ora fissa (9:41) per anteprime ripetibili.
    static let sampleTime: Date = Calendar.current.date(bySettingHour: 9, minute: 41, second: 0, of: .now) ?? .now

    private func locale(_ lang: String) -> Locale { Locale(identifier: lang == "it" ? "it_IT" : "en_US") }

    /// Live Activity sulla schermata di blocco.
    private func liveLockPreview(_ state: HeatActivityAttributes.ContentState, _ lang: String) -> some View {
        LiveLockView(state: state, lang: lang)
            .frame(width: 370)
            .background(state.level.activityTint, in: RoundedRectangle(cornerRadius: 24, style: .continuous))
            .padding(8)
            .background(Color(white: 0.15))
            .environment(\.locale, locale(lang))
    }

    /// Dynamic Island compatta (simulata: capsula nera attorno alla fotocamera).
    private func islandCompactPreview(_ state: HeatActivityAttributes.ContentState, _ lang: String) -> some View {
        HStack {
            IslandCompactLeading(state: state)
            Spacer()
            IslandCompactTrailing(state: state, lang: lang)
        }
        .padding(.horizontal, 14)
        .frame(width: 250, height: 37)
        .background(.black, in: Capsule())
        .padding(8)
        .background(Color(white: 0.85))
        .environment(\.colorScheme, .dark)
        .environment(\.locale, locale(lang))
    }

    /// Dynamic Island estesa (simulata, stessa disposizione delle regioni).
    private func islandExpandedPreview(_ state: HeatActivityAttributes.ContentState, _ lang: String) -> some View {
        VStack(spacing: 8) {
            HStack(alignment: .center) {
                IslandExpandedLeading(state: state)
                IslandExpandedCenter(state: state, lang: lang)
                    .frame(maxWidth: .infinity)
                IslandExpandedTrailing(state: state)
            }
            IslandExpandedBottom(state: state, lang: lang)
        }
        .padding(18)
        .frame(width: 370)
        .background(.black, in: RoundedRectangle(cornerRadius: 44, style: .continuous))
        .padding(8)
        .background(Color(white: 0.85))
        .environment(\.colorScheme, .dark)
        .environment(\.locale, locale(lang))
    }

    private func save(_ view: some View, to url: URL) throws {
        let renderer = ImageRenderer(content: view)
        renderer.scale = 3
        let data = try XCTUnwrap(renderer.uiImage?.pngData(), "rendering fallito: \(url.lastPathComponent)")
        try data.write(to: url)
    }
}
