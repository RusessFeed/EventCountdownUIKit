import XCTest
@testable import EventCountdownUIKit

final class EventStoreTests: XCTestCase {
    func testEventsAreSortedByDate() {
        let suite = "EventStoreTests-\(UUID())"
        let defaults = UserDefaults(suiteName: suite)!
        let store = EventStore(defaults: defaults)
        store.add(title: "Позже", date: Date(timeIntervalSinceNow: 3_600))
        store.add(title: "Раньше", date: Date(timeIntervalSinceNow: 600))

        XCTAssertEqual(store.events.map(\.title), ["Раньше", "Позже"])
        defaults.removePersistentDomain(forName: suite)
    }

    func testPastEventText() {
        let event = CountdownEvent(title: "Вчера", date: Date(timeIntervalSinceNow: -60))
        XCTAssertEqual(event.countdownText(), "Событие наступило")
    }
}
