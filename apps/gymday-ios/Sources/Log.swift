import Foundation

// One finished workout.
struct Entry: Codable, Identifiable {
    var id = UUID()
    let date: Date
    let kind: Kind
    let minutes: Int
    var name: String?

    var title: String { name ?? kind.title }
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

    func add(_ workout: Workout, minutes: Int) {
        entries.insert(Entry(date: Date(), kind: workout.kind, minutes: minutes, name: workout.isCustom ? workout.title : nil), at: 0)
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

    // Whether a workout was finished on that day.
    func did(on day: Date) -> Bool {
        let cal = Calendar.current
        return entries.contains { cal.isDate($0.date, inSameDayAs: day) }
    }
}

// Workouts the owner designed, kept on the phone.
final class Shelf: ObservableObject {
    @Published private(set) var list: [CustomWorkout] = []
    private let key = "custom.workouts"

    init() {
        if let data = UserDefaults.standard.data(forKey: key),
           let saved = try? JSONDecoder().decode([CustomWorkout].self, from: data) {
            list = saved
        }
    }

    func find(_ id: UUID?) -> CustomWorkout? {
        guard let id else { return nil }
        return list.first { $0.id == id }
    }

    func put(_ workout: CustomWorkout) {
        if let i = list.firstIndex(where: { $0.id == workout.id }) { list[i] = workout } else { list.append(workout) }
        save()
    }

    func remove(_ id: UUID) {
        list.removeAll { $0.id == id }
        save()
    }

    static let sample = CustomWorkout(name: "Saturday Mix", moves: ["Goblet Squat", "Biceps Curl", "Glute Bridge", "The Sprinkler", "Plank"], rounds: 3)

    // A sample for the screenshots. Never saved.
    func fillForDemo() {
        list = [Shelf.sample]
    }

    private func save() {
        if let data = try? JSONEncoder().encode(list) {
            UserDefaults.standard.set(data, forKey: key)
        }
    }
}
