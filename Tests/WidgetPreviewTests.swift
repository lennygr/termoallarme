import SwiftUI
import WidgetKit
import XCTest

/// Genera le anteprime dei widget (README) dalle viste SwiftUI reali.
/// Cartella di uscita: variabile d'ambiente WIDGET_PREVIEW_DIR (dal workflow, via TEST_RUNNER_WIDGET_PREVIEW_DIR).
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
            let folder = URL(fileURLWithPath: dir).appendingPathComponent(lang)
            try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
            for level in ThermalLevel.allCases {
                let entry = ThermalEntry(date: .now, level: level, charging: true)
                let name = names[level]!
                try save(lockPreview(entry, lang), to: folder.appendingPathComponent("tondo-\(name).png"))
                try save(homePreview(entry, .systemSmall, lang, width: 170), to: folder.appendingPathComponent("piccolo-\(name).png"))
                try save(homePreview(entry, .systemMedium, lang, width: 364), to: folder.appendingPathComponent("medio-\(name).png"))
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

    private func save(_ view: some View, to url: URL) throws {
        let renderer = ImageRenderer(content: view)
        renderer.scale = 3
        let data = try XCTUnwrap(renderer.uiImage?.pngData(), "rendering fallito: \(url.lastPathComponent)")
        try data.write(to: url)
    }
}
