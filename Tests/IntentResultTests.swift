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

    func testRunReturnsReadingAndNotification() {
        let hot = TemperatureCheck.run(current: .hot, notify: true, defaults: defaults)
        XCTAssertEqual(hot.reading.number, 2)
        XCTAssertEqual(hot.notification, .alarm)
        let normal = TemperatureCheck.run(current: .normal, notify: true, defaults: defaults)
        XCTAssertEqual(normal.reading.level, .normal)
        XCTAssertEqual(normal.notification, .backToNormal)
    }

    func testNotifyOffSendsNothingButStillSavesState() {
        let hot = TemperatureCheck.run(current: .hot, notify: false, defaults: defaults)
        XCTAssertNil(hot.notification)
        XCTAssertEqual(hot.reading.level, .hot)
        XCTAssertEqual(defaults.integer(forKey: SettingsKey.lastCheckedLevel), 2)
        // Il controllo successivo con notifica attiva sa che era caldo.
        XCTAssertEqual(TemperatureCheck.run(current: .normal, notify: true, defaults: defaults).notification, .backToNormal)
    }
}
