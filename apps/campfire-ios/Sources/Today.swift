import SwiftUI

// One line of the "On today" card. minutes is the time of day; nil means no time is listed, -1 means it runs for days and is on now.
struct TodayItem: Identifiable {
    let id: Int
    let name: String
    let place: String
    let minutes: Int?

    var time: String {
        guard let m = minutes else { return "Any time" }
        if m < 0 { return "On now" }
        let hour = m / 60, rest = m % 60
        let clock = String(hour % 12 == 0 ? 12 : hour % 12) + (rest > 0 ? String(format: ":%02d", rest) : "")
        return clock + (hour < 12 ? " am" : " pm")
    }
}

// Works out what is on for a day, the same way the website's front page does. Days are Quartzsite days, wherever the phone is.
enum DayBook {
    private static let zone = TimeZone(secondsFromGMT: -7 * 3600)!
    private static func re(_ pattern: String, any: Bool = false) -> NSRegularExpression {
        try! NSRegularExpression(pattern: pattern, options: any ? .caseInsensitive : [])
    }
    private static let start = re("^(\\d{1,2})(?::(\\d\\d))? ?([ap])m (.+)$")
    private static let clock = re("\\b(\\d{1,2})(?::(\\d\\d))? ?([ap])m\\b", any: true)
    private static let noon = re("\\bnoon\\b", any: true)
    private static let split = re(", (?=\\d{1,2}(?::\\d\\d)? ?[ap]m )")
    private static let street = re(",? ?\\d{2,5}[A-Z]? [NSEW]?\\.? ?[A-Z].*$")
    private static let days: DateFormatter = {
        let f = DateFormatter()
        f.calendar = Calendar(identifier: .gregorian)
        f.locale = Locale(identifier: "en_US_POSIX")
        f.timeZone = TimeZone(secondsFromGMT: 0)
        f.dateFormat = "yyyy-MM-dd"
        return f
    }()

    // The parts a pattern picks out of the text, or nil when it is not there.
    private static func parts(_ pattern: NSRegularExpression, _ text: String) -> [String]? {
        guard let m = pattern.firstMatch(in: text, range: NSRange(text.startIndex..., in: text)) else { return nil }
        return (0..<m.numberOfRanges).map { i in Range(m.range(at: i), in: text).map { String(text[$0]) } ?? "" }
    }
    private static func minutes(_ p: [String]) -> Int {
        let hour = (Int(p[1]) ?? 0) % 12 + (p[3].lowercased() == "p" ? 12 : 0)
        return hour * 60 + (Int(p[2]) ?? 0)
    }
    private static func number(_ key: String) -> Int { Int((days.date(from: key)?.timeIntervalSince1970 ?? 0) / 86400) }

    static func key(_ offset: Int) -> String {
        days.string(from: Date().addingTimeInterval(Double(offset) * 86400 - 7 * 3600))
    }
    static func nowMinutes() -> Int {
        var cal = Calendar(identifier: .gregorian)
        cal.timeZone = zone
        let c = cal.dateComponents([.hour, .minute], from: Date())
        return (c.hour ?? 0) * 60 + (c.minute ?? 0)
    }
    static func heading(_ offset: Int) -> String {
        if offset == 0 { return "On today" }
        let f = DateFormatter()
        f.timeZone = TimeZone(secondsFromGMT: 0)
        f.dateFormat = "EEEE, MMM d"
        let day = days.date(from: key(offset)).map { f.string(from: $0) } ?? ""
        return (offset == 1 ? "Tomorrow, " : "Coming up, ") + day
    }

    static func list(_ k: String, shows: [Show], news: [CalendarItem]) -> [TodayItem] {
        var rows: [(name: String, place: String, at: Int?)] = []
        var seen = Set<String>()
        func add(_ name: String, _ place: String, _ at: Int?) {
            if seen.insert(name.lowercased()).inserted { rows.append((name, place, at)) }
        }
        for show in shows {
            guard show.s == "ok", let st = show.st, st.count == 10 else { continue }
            let en = show.en ?? st
            if k < st || k > en { continue }
            let length = number(en) - number(st) + 1
            if length > 4 && k != st && k != en { continue }
            let place = short(show.p)
            for piece in pieces(show.n) {
                if let p = parts(start, piece) { add(p[4], place, minutes(p)); continue }
                var at: Int?
                if length <= 4 {
                    if let w = parts(clock, show.w) { at = minutes(w) } else if parts(noon, show.w) != nil { at = 720 }
                }
                add(piece, place, at)
            }
        }
        for item in news where k >= item.start && k <= item.end {
            if number(item.end) - number(item.start) < 4 || k == item.start { add(item.title, item.place, nil) }
        }
        rows.sort { ($0.at ?? 9999) < ($1.at ?? 9999) }
        if k == key(0) {
            for show in shows where show.s == "ok" {
                guard let st = show.st, let en = show.en, st.count == 10 else { continue }
                if k > st && k < en && number(en) - number(st) >= 4 { add(show.n, short(show.p), -1) }
            }
        }
        return rows.enumerated().map { TodayItem(id: $0.offset, name: $0.element.name, place: $0.element.place, minutes: $0.element.at) }
    }

    // "Rice Ranch RV Park, 400 N Moon Mountain Ave" becomes "Rice Ranch RV Park".
    private static func short(_ place: String) -> String {
        let out = street.stringByReplacingMatches(in: place, range: NSRange(place.startIndex..., in: place), withTemplate: "")
        return out.isEmpty ? place : out
    }
    // "2pm Back Again, 6pm Band-Aid the Band" is two things.
    private static func pieces(_ name: String) -> [String] {
        let marked = split.stringByReplacingMatches(in: name, range: NSRange(name.startIndex..., in: name), withTemplate: "\n")
        return marked.components(separatedBy: "\n")
    }

    // The first day, from today on, that still has something on.
    static func next(shows: [Show], news: [CalendarItem]) -> (offset: Int, items: [TodayItem])? {
        let now = nowMinutes()
        for offset in 0..<21 {
            var items = list(key(offset), shows: shows, news: news)
            if offset == 0 { items = items.filter { item in item.minutes.map { $0 < 0 || $0 > now - 120 } ?? true } }
            if !items.isEmpty { return (offset, items) }
        }
        return nil
    }
}

// What is on today, on the guide's front page. When nothing is left today it shows the next day that has something.
struct TodayCard: View {
    let shows: [Show]
    let open: () -> Void
    @State private var offset = 0
    @State private var items: [TodayItem] = []

    private func draw(_ feed: ShowFeed, _ news: [CalendarItem]) {
        let fresh = shows.map { show -> Show in
            guard let d = feed.dates[show.n] else { return show }
            return Show(b: show.b, n: show.n, w: d.w.isEmpty ? show.w : d.w, p: show.p, s: d.ok ? "ok" : show.s, d: show.d, st: d.st, en: d.en)
        }
        let extra = feed.extra.map { Show(b: nil, n: $0.title, w: $0.when, p: $0.place, s: "ok", d: "", st: $0.start, en: $0.end) }
        let found = DayBook.next(shows: fresh + extra, news: news)
        offset = found?.offset ?? 0
        items = found?.items ?? []
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            if !items.isEmpty {
                VStack(alignment: .leading, spacing: 10) {
                    Text(DayBook.heading(offset)).font(.title3.weight(.bold)).accessibilityAddTraits(.isHeader)
                    ForEach(items.prefix(4)) { item in
                        HStack(alignment: .firstTextBaseline, spacing: 10) {
                            Text(item.time).font(.subheadline.weight(.bold)).foregroundColor(GuideLook.gold).frame(width: 72, alignment: .leading)
                            VStack(alignment: .leading, spacing: 1) {
                                Text(item.name).font(.subheadline.weight(.semibold)).fixedSize(horizontal: false, vertical: true)
                                if !item.place.isEmpty { Text(item.place).font(.footnote).opacity(0.85).lineLimit(1) }
                            }
                            Spacer(minLength: 0)
                        }
                        .accessibilityElement(children: .combine)
                    }
                    Button(action: open) {
                        Text(items.count > 4 ? "See all \(items.count) and the calendar" : "See the whole calendar")
                            .font(.subheadline.weight(.bold)).foregroundColor(GuideLook.ink)
                            .frame(maxWidth: .infinity, minHeight: 44)
                            .background(GuideLook.gold).clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                    }
                    .buttonStyle(.plain)
                }
                .foregroundColor(.white)
                .padding(14).frame(maxWidth: .infinity, alignment: .leading)
                .background(GuideLook.night).clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
            }
        }
        .task(id: shows.count) {
            draw(ShowFeed(), [])
            async let feed = Site.showFeed()
            async let news = Site.datedAlerts()
            let found = await feed, dated = await news
            if !Task.isCancelled { draw(found, dated) }
        }
    }
}
