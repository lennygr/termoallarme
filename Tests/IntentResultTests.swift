import AppIntents
import XCTest

/// Valore restituito dall'azione "Controlla temperatura iPhone".
final class IntentResultTests: XCTestCase {
    private var defaults: UserDefaults!
    private let suite = "TermoAllarmeIntentTests"

    override func setUp() {
        defaults = UserDefaults(suiteName: suite)
        defaults.removePersistentDomain(forName: suite)
    }

    override func tearDown() { defaults.removePersistentDomain(forName: suite) }

    func testReadingLevelAndNumber() {
        let expected: [(ThermalLevel, HeatLevelAppEnum, Int)] = [
            (.normal, .normal, 0), (.warm, .warm, 1), (.hot, .hot, 2), (.critical, .critical, 3),
        ]
        for (level, appEnum, number) in expected {
            let reading = HeatReading(level: level)
            XCTAssertEqual(reading.level, appEnum)
            XCTAssertEqual(reading.number, number)
        }
    }

    func testAppEnumHasNameForEveryLevel() {
        XCTAssertEqual(HeatLevelAppEnum.allCases.count, 4)
        for value in HeatLevelAppEnum.allCases {
            XCTAssertNotNil(HeatLevelAppEnum.caseDisplayRepresentations[value])
        }
    }

    func testRunReturnsLevelAndNotification() {
        let store = SharedStore(defaults: defaults)
        let hot = TemperatureCheck.run(current: .hot, notify: true, source: .shortcuts, store: store)
        XCTAssertEqual(HeatReading(level: hot.level).number, 2)
        XCTAssertEqual(hot.notification, .alarm)
        let normal = TemperatureCheck.run(current: .normal, notify: true, source: .shortcuts, store: store)
        XCTAssertEqual(HeatReading(level: normal.level).level, .normal)
        XCTAssertEqual(normal.notification, .backToNormal)
        XCTAssertEqual(store.lastCheck?.source, .shortcuts)
    }

    func testNotifyOffSendsNothingButStillSavesState() {
        let store = SharedStore(defaults: defaults)
        let hot = TemperatureCheck.run(current: .hot, notify: false, source: .shortcuts, store: store)
        XCTAssertNil(hot.notification)
        XCTAssertEqual(store.lastCheckedLevel, .hot)
        // Il controllo successivo con notifica attiva sa che era caldo.
        XCTAssertEqual(TemperatureCheck.run(current: .normal, notify: true, source: .shortcuts, store: store).notification, .backToNormal)
    }
}
