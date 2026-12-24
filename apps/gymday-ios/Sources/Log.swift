import Foundation

// One finished workout.
struct Entry: Codable, Identifiable {
    var id = UUID()
    let date: Date
    let kind: Kind
    let minutes: Int
}

// The list of finished workouts, kept on the phone.
final class Log: ObservableObject {
    @Published private(set) var entries: [Entry] = []
    private let key = "log.entries"

    init() {
        if let data = UserDefaults.standard.data(forKey: key),
           let saved = try? JSONDecoder().decode([Entry].self, from: data) {
            entries = saved
        }
    }

    func add(_ kind: Kind, minutes: Int) {
        entries.insert(Entry(date: Date(), kind: kind, minutes: minutes), at: 0)
        save()
    }

    func remove(_ entry: Entry) {
        entries.removeAll { $0.id == entry.id }
        save()
    }

    // Sample entries for the store-style screenshots. Never saved.
    func fillForDemo() {
        let kinds: [Kind] = [.legs, .cardio, .arms, .yoga, .total, .core]
        entries = kinds.enumerated().map { i, kind in
            Entry(date: Date().addingTimeInterval(Double(-i) * 86400), kind: kind, minutes: 22 + i * 3)
        }
    }

    private func save() {
        if let data = try? JSONEncoder().encode(entries) {
            UserDefaults.standard.set(data, forKey: key)
        }
    }

    // Days in a row with a workout, counting back from today or yesterday.
    var streak: Int {
        let cal = Calendar.current
        let days = Set(entries.map { cal.startOfDay(for: $0.date) })
        var day = cal.startOfDay(for: Date())
        if !days.contains(day) {
            guard let before = cal.date(byAdding: .day, value: -1, to: day) else { return 0 }
            day = before
        }
        var count = 0
        while days.contains(day) {
            count += 1
            guard let before = cal.date(byAdding: .day, value: -1, to: day) else { break }
            day = before
        }
        return count
    }

    var thisWeek: Int {
        let cal = Calendar.current
        guard let week = cal.dateInterval(of: .weekOfYear, for: Date()) else { return 0 }
        return entries.filter { week.contains($0.date) }.count
    }

    var totalMinutes: Int { entries.reduce(0) { $0 + $1.minutes } }
}
