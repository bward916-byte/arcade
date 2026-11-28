import SwiftUI

// One thing on the calendar.
struct CalendarItem: Identifiable, Hashable {
    let id: String
    let title: String
    let when: String
    let place: String
    let start: String   // YYYY-MM-DD
    let end: String
    let fromAlerts: Bool
}

extension Site {
    // Dates the service found: fresh dates for the shows in the guide, and other dated events it turned up.
    static func showFeed() async -> (dates: [String: (st: String, en: String, w: String)], extra: [CalendarItem]) {
        let url = base.appendingPathComponent("api").appendingPathComponent("feed").appendingPathComponent("shows")
        guard let (data, _) = try? await URLSession.shared.data(from: url),
              let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any] else { return ([:], []) }
        var dates: [String: (st: String, en: String, w: String)] = [:]
        for row in json["items"] as? [[String: Any]] ?? [] {
            guard let n = row["n"] as? String, let st = row["st"] as? String, st.count == 10 else { continue }
            dates[n] = (st, (row["en"] as? String).flatMap { $0.count == 10 && $0 >= st ? $0 : nil } ?? st, row["w"] as? String ?? "")
        }
        var extra: [CalendarItem] = []
        for row in json["extra"] as? [[String: Any]] ?? [] {
            guard let n = row["n"] as? String, let st = row["st"] as? String, st.count == 10 else { continue }
            let en = (row["en"] as? String).flatMap { $0.count == 10 && $0 >= st ? $0 : nil } ?? st
            extra.append(CalendarItem(id: "x:" + n, title: n, when: row["w"] as? String ?? "", place: row["p"] as? String ?? "", start: st, end: en, fromAlerts: false))
        }
        return (dates, extra)
    }

    // Alerts that name a day. For Sale ads never come through here.
    static func datedAlerts() async -> [CalendarItem] {
        let url = base.appendingPathComponent("api").appendingPathComponent("docs").appendingPathComponent("posts")
        guard let (data, _) = try? await URLSession.shared.data(from: url),
              let rows = try? JSONSerialization.jsonObject(with: data) as? [[String: Any]] else { return [] }
        var out: [CalendarItem] = []
        for row in rows {
            guard let id = row["id"] as? String, let d = row["data"] as? [String: Any], (d["board"] as? String) == "alerts",
                  let day = d["day"] as? String, day.count == 10 else { continue }
            let end = (d["dayEnd"] as? String).flatMap { $0.count == 10 && $0 >= day ? $0 : nil } ?? day
            let text = d["text"] as? String ?? ""
            let title = (d["dayTitle"] as? String).flatMap { $0.isEmpty ? nil : $0 } ?? String(text.split(separator: "\n").first ?? "")
            if title.isEmpty { continue }
            out.append(CalendarItem(id: "a:" + id, title: title, when: "", place: "", start: day, end: end, fromAlerts: true))
        }
        return out
    }
}

// The Calendar page of the Shows tab: the next 30 days, one heading per day that has something on.
struct CalendarSection: View {
    let shows: [Show]
    @State private var feed: (dates: [String: (st: String, en: String, w: String)], extra: [CalendarItem]) = ([:], [])
    @State private var alerts: [CalendarItem] = []
    @State private var loaded = false

    private static let key: DateFormatter = {
        let f = DateFormatter()
        f.calendar = Calendar(identifier: .gregorian)
        f.locale = Locale(identifier: "en_US_POSIX")
        f.dateFormat = "yyyy-MM-dd"
        return f
    }()
    private static let heading: DateFormatter = {
        let f = DateFormatter()
        f.dateFormat = "EEEE, MMMM d"
        return f
    }()

    private var items: [CalendarItem] {
        var all: [CalendarItem] = []
        for show in shows {
            let fresh = feed.dates[show.n]
            guard let st = fresh?.st ?? show.st, st.count == 10 else { continue }
            let en = fresh?.en ?? show.en ?? st
            all.append(CalendarItem(id: "s:" + show.n, title: show.n, when: (fresh?.w).flatMap { $0.isEmpty ? nil : $0 } ?? show.w, place: show.p, start: st, end: en >= st ? en : st, fromAlerts: false))
        }
        let known = Set(all.map { $0.title.lowercased() })
        all += feed.extra.filter { !known.contains($0.title.lowercased()) }
        all += alerts
        return all
    }

    private var days: [(day: Date, key: String, items: [CalendarItem])] {
        let cal = Calendar.current, today = cal.startOfDay(for: Date()), all = items
        var out: [(day: Date, key: String, items: [CalendarItem])] = []
        for offset in 0..<30 {
            guard let day = cal.date(byAdding: .day, value: offset, to: today) else { continue }
            let k = Self.key.string(from: day)
            // Something that runs for weeks shows on its first day and on today, not on every day in between.
            let on = all.filter { $0.start <= k && k <= $0.end && ($0.start == k || offset == 0 || $0.end == $0.start) }
            if !on.isEmpty { out.append((day, k, on.sorted { $0.title < $1.title })) }
        }
        return out
    }

    var body: some View {
        let list = days
        Group {
            if list.isEmpty {
                Section { Text(loaded ? "Nothing with a date in the next 30 days yet." : "Loading the calendar…").foregroundColor(.secondary) }
            }
            ForEach(list, id: \.key) { entry in
                Section {
                    ForEach(entry.items) { item in
                        VStack(alignment: .leading, spacing: 3) {
                            Text(item.title).font(.subheadline.weight(.semibold))
                            if !item.when.isEmpty { Text(item.when).font(.footnote).foregroundColor(Theme.primary) }
                            if !item.place.isEmpty { Text(item.place).font(.footnote).foregroundColor(.secondary) }
                            if item.fromAlerts { Text("From Alerts").font(.caption.weight(.semibold)).foregroundColor(Theme.accent) }
                            else if item.start != item.end && item.start != entry.key { Text("On now").font(.caption.weight(.semibold)).foregroundColor(Theme.primary) }
                        }
                        .padding(.vertical, 2)
                    }
                } header: {
                    Text(Calendar.current.isDateInToday(entry.day) ? "Today" : Self.heading.string(from: entry.day))
                }
            }
        }
        .task {
            async let f = Site.showFeed()
            async let a = Site.datedAlerts()
            feed = await f
            alerts = await a
            loaded = true
        }
    }
}
