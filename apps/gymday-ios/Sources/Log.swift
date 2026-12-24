import Foundation

// Something earned along the way.
struct Badge: Identifiable {
    let id: String
    let title: String
    let detail: String
    let symbol: String
    let earned: Bool
}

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
        load()
        NotificationCenter.default.addObserver(forName: Backup.restored, object: nil, queue: .main) { [weak self] _ in self?.load() }
    }

    private func load() {
        if let data = UserDefaults.standard.data(forKey: key),
           let saved = try? JSONDecoder().decode([Entry].self, from: data) {
            entries = saved
        }
    }

    func add(_ workout: Workout, minutes: Int) {
        entries.insert(Entry(date: Date(), kind: workout.kind, minutes: minutes, name: workout.isCustom ? workout.title : nil), at: 0)
        save()
        WidgetFeed.write(streak: streak, lastDone: Date())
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

    // The longest run of days in a row, ever.
    var bestStreak: Int {
        let cal = Calendar.current
        let days = Set(entries.map { cal.startOfDay(for: $0.date) }).sorted()
        var best = 0, run = 0
        var last: Date?
        for day in days {
            if let l = last, let next = cal.date(byAdding: .day, value: 1, to: l), cal.isDate(next, inSameDayAs: day) { run += 1 } else { run = 1 }
            best = max(best, run)
            last = day
        }
        return best
    }

    // Minutes for each of the last weeks, oldest first, ending with this week.
    func weekly(_ count: Int) -> [Int] {
        let cal = Calendar.current
        guard let this = cal.dateInterval(of: .weekOfYear, for: Date()) else { return [] }
        return (0..<count).reversed().map { back in
            guard let start = cal.date(byAdding: .weekOfYear, value: -back, to: this.start),
                  let end = cal.date(byAdding: .weekOfYear, value: 1, to: start) else { return 0 }
            return entries.filter { $0.date >= start && $0.date < end }.reduce(0) { $0 + $1.minutes }
        }
    }

    func badges(designs: Int) -> [Badge] {
        let kinds = Set(entries.filter { $0.name == nil }.map { $0.kind }).count
        let silly = UserDefaults.standard.integer(forKey: "sillyDone")
        let best = bestStreak
        return [
            Badge(id: "first", title: "First Sweat", detail: "Finish a workout", symbol: "figure.walk", earned: entries.count >= 1),
            Badge(id: "streak3", title: "On a Roll", detail: "3 days in a row", symbol: "flame.fill", earned: best >= 3),
            Badge(id: "streak7", title: "Week Warrior", detail: "7 days in a row", symbol: "calendar", earned: best >= 7),
            Badge(id: "ten", title: "Ten Down", detail: "Finish 10 workouts", symbol: "10.circle.fill", earned: entries.count >= 10),
            Badge(id: "twentyfive", title: "Regular", detail: "Finish 25 workouts", symbol: "star.fill", earned: entries.count >= 25),
            Badge(id: "hour", title: "Hour of Power", detail: "60 minutes in all", symbol: "clock.fill", earned: totalMinutes >= 60),
            Badge(id: "fivehundred", title: "500 Club", detail: "500 minutes in all", symbol: "bolt.fill", earned: totalMinutes >= 500),
            Badge(id: "allround", title: "All-Rounder", detail: "Try 8 kinds of day", symbol: "circle.grid.3x3.fill", earned: kinds >= 8),
            Badge(id: "silly", title: "Lawn Care", detail: "Do 5 surprise moves", symbol: "party.popper.fill", earned: silly >= 5),
            Badge(id: "design", title: "Designer", detail: "Save your own workout", symbol: "pencil.and.ruler.fill", earned: designs >= 1),
            Badge(id: "phase1", title: "Phase One", detail: "Reach day 26 of 80", symbol: "flag.fill", earned: Challenge.done >= 26),
            Badge(id: "finisher", title: "80-Day Finisher", detail: "Finish the challenge", symbol: "trophy.fill", earned: Challenge.done >= 80),
        ]
    }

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
        load()
        NotificationCenter.default.addObserver(forName: Backup.restored, object: nil, queue: .main) { [weak self] _ in self?.load() }
    }

    private func load() {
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
