import Foundation

struct CountdownEvent: Codable, Identifiable, Equatable {
    let id: UUID
    var title: String
    var date: Date

    init(id: UUID = UUID(), title: String, date: Date) {
        self.id = id
        self.title = title
        self.date = date
    }

    func countdownText(from now: Date = .now, calendar: Calendar = .current) -> String {
        guard date > now else { return "Событие наступило" }
        let parts = calendar.dateComponents([.day, .hour, .minute], from: now, to: date)
        if let days = parts.day, days > 0 {
            return "\(days) дн. \(parts.hour ?? 0) ч."
        }
        return "\(parts.hour ?? 0) ч. \(parts.minute ?? 0) мин."
    }
}

final class EventStore {
    private(set) var events: [CountdownEvent] = []
    private let defaults: UserDefaults
    private let key = "countdownEvents"

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        if let data = defaults.data(forKey: key),
           let saved = try? JSONDecoder().decode([CountdownEvent].self, from: data) {
            events = saved.sorted { $0.date < $1.date }
        }
    }

    func add(title: String, date: Date) {
        events.append(CountdownEvent(title: title, date: date))
        events.sort { $0.date < $1.date }
        save()
    }

    func delete(at index: Int) {
        events.remove(at: index)
        save()
    }

    private func save() {
        defaults.set(try? JSONEncoder().encode(events), forKey: key)
    }
}
