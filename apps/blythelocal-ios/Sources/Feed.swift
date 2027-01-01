import SwiftUI
import UIKit

// The town feed on Home: a short summary of the day, then news, neighbors' posts, listings and Weather Service heads-ups.

// The National Weather Service wind forecast for Blythe, grouped into night, morning, afternoon and evening.
struct WindNow {
    struct Part { let day: String; let part: String; var wind: Double; var gust: Double }
    let parts: [Part]
    let next: Part?
    let today: String

    static func strong(_ p: Part) -> Bool { p.gust >= 30 || p.wind >= 20 }
    static func breezy(_ p: Part) -> Bool { p.gust >= 20 || p.wind >= 13 }
    func name(_ p: Part) -> String { p.day == today ? (p.part == "night" ? "tonight" : "this " + p.part) : p.day + " " + p.part }
    var headline: String {
        guard let n = next else { return "No strong wind in the next five days" }
        return (Self.strong(n) ? "Windy " : "Breezy ") + name(n)
    }
    var gustText: String {
        guard let n = next else { return "" }
        return "gusts to \(Int(max(n.gust, n.wind).rounded())) mph"
    }
    var lines: [String] {
        var out = [next == nil ? "No strong wind in the forecast for the next five days." : headline + ", with " + gustText + "."]
        var days: [String] = []
        for p in parts where !days.contains(p.day) { days.append(p.day) }
        for d in days {
            let row = ["night", "morning", "afternoon", "evening"].compactMap { part -> String? in
                guard let p = parts.first(where: { $0.day == d && $0.part == part }) else { return nil }
                return part + " \(Int(max(p.gust, p.wind).rounded()))"
            }
            out.append((d == today ? "Today" : d) + ": " + row.joined(separator: ", ") + " mph")
        }
        out.append("Each number is the strongest gust expected in that part of the day.")
        return out
    }

    @MainActor private static var task: Task<WindNow?, Never>?
    @MainActor static func load() async -> WindNow? {
        if let t = task { return await t.value }
        let t = Task { await fetch() }
        task = t
        let value = await t.value
        if value == nil { task = nil }
        return value
    }

    nonisolated static func hoursIn(_ d: String) -> Int {
        var total = 0, num = "", inTime = false
        for ch in d {
            if ch.isNumber { num.append(ch); continue }
            if ch == "T" { inTime = true }
            if ch == "D", let n = Int(num) { total += 24 * n }
            if ch == "H", inTime, let n = Int(num) { total += n }
            num = ""
        }
        return total
    }

    nonisolated static func fetch() async -> WindNow? {
        guard let pt = await Dash.json("https://api.weather.gov/points/33.6103,-114.5964") as? [String: Any],
              let grid = (pt["properties"] as? [String: Any])?["forecastGridData"] as? String,
              let g = await Dash.json(grid) as? [String: Any], let props = g["properties"] as? [String: Any] else { return nil }
        var speed: [Double: Double] = [:], gusts: [Double: Double] = [:]
        let iso = ISO8601DateFormatter()
        let now = Date().timeIntervalSince1970
        for (key, isGust) in [("windSpeed", false), ("windGust", true)] {
            let values = ((props[key] as? [String: Any])?["values"] as? [[String: Any]]) ?? []
            for v in values {
                guard let vt = v["validTime"] as? String else { continue }
                let bits = vt.split(separator: "/")
                guard bits.count == 2, let start = iso.date(from: String(bits[0])) else { continue }
                let n = max(1, hoursIn(String(bits[1])))
                let mph = (Dash.num(v["value"]) ?? 0) * 0.621371
                for i in 0..<n {
                    let t = start.timeIntervalSince1970 + Double(i) * 3600
                    if t < now - 3600 || t > now + 5 * 86400 { continue }
                    if isGust { gusts[t] = mph } else { speed[t] = mph }
                }
            }
        }
        let tz = TimeZone(identifier: "America/Los_Angeles") ?? .current
        let dayF = DateFormatter()
        dayF.locale = Locale(identifier: "en_US_POSIX"); dayF.timeZone = tz; dayF.dateFormat = "EEE"
        var cal = Calendar(identifier: .gregorian)
        cal.timeZone = tz
        var parts: [Part] = []
        for t in Set(speed.keys).union(gusts.keys).sorted() {
            let d = Date(timeIntervalSince1970: t), hr = cal.component(.hour, from: d), day = dayF.string(from: d)
            let part = hr < 6 ? "night" : hr < 12 ? "morning" : hr < 18 ? "afternoon" : "evening"
            let w = speed[t] ?? 0, gu = gusts[t] ?? 0
            if let i = parts.firstIndex(where: { $0.day == day && $0.part == part }) {
                parts[i].wind = max(parts[i].wind, w); parts[i].gust = max(parts[i].gust, gu)
            } else {
                parts.append(Part(day: day, part: part, wind: w, gust: gu))
            }
        }
        if parts.isEmpty { return nil }
        let next = parts.first(where: { strong($0) }) ?? parts.first(where: { breezy($0) })
        return WindNow(parts: parts, next: next, today: dayF.string(from: Date()))
    }
}

// Active Weather Service alerts for Blythe.
struct NwsAlert: Identifiable {
    let id: String
    let event: String
    let sent: Double
    var ends: Double = 0
    var starts: Double = 0       // when it begins, 0 when the alert does not say
    var rows: [AlertPart] = []   // what the Weather Service says is coming, sorted into rows
    var todo: [String] = []      // what it says to do about it
    var look = AlertLook.of("")
    var big = ""                 // the coldest or hottest number, when the alert gives one
    var bigWords = ""
    var arizona = false          // some times are still Arizona time

    static func load() async -> [NwsAlert] {
        guard let j = await Dash.json("https://api.weather.gov/alerts/active?point=33.61,-114.6") as? [String: Any],
              let features = j["features"] as? [[String: Any]] else { return [] }
        let iso = ISO8601DateFormatter()
        // The Weather Service often sends the same alert more than once (one for each zone, or an update). One card for each kind, the one that runs longest.
        var best: [String: (NwsAlert, Date)] = [:]
        var order: [String] = []
        for f in features {
            guard let p = f["properties"] as? [String: Any] else { continue }
            let sent = (p["sent"] as? String).flatMap { iso.date(from: $0) } ?? Date()
            let ends = ((p["ends"] as? String) ?? (p["expires"] as? String)).flatMap { iso.date(from: $0) } ?? Date.distantPast
            let starts = (p["onset"] as? String).flatMap { iso.date(from: $0) }
            let a = NwsAlert(id: p["id"] as? String ?? UUID().uuidString, event: p["event"] as? String ?? "Weather alert",
                             sent: sent.timeIntervalSince1970 * 1000, ends: ends == Date.distantPast ? 0 : ends.timeIntervalSince1970 * 1000, starts: (starts?.timeIntervalSince1970 ?? 0) * 1000)
                .filled(p["description"] as? String ?? "", p["instruction"] as? String ?? "")
            if let had = best[a.event] { if ends > had.1 { best[a.event] = (a, ends) } } else { best[a.event] = (a, ends); order.append(a.event) }
        }
        let list = order.compactMap { best[$0]?.0 }
        // Everything it says, in the site's stored Spanish when the app is in Spanish.
        guard Spanish.on, !list.isEmpty else { return list }
        let words = Array(Set(list.flatMap { a in [a.event] + a.rows.flatMap { $0.lines } + a.todo }))
        let got = await Spanish.stored(words)
        var es: [String: String] = [:]
        for (n, w) in words.enumerated() where n < got.count { es[w] = got[n] }
        return list.map { a in
            var out = NwsAlert(id: a.id, event: es[a.event] ?? a.event, sent: a.sent, ends: a.ends, starts: a.starts)
            out.rows = a.rows.map { r in AlertPart(label: r.label, symbol: r.symbol, lines: r.lines.map { es[$0] ?? $0 }) }
            out.todo = a.todo.map { es[$0] ?? $0 }
            out.look = a.look; out.big = a.big; out.bigWords = a.bigWords; out.arizona = a.arizona
            return out
        }
    }

    // The same alert with its typed blocks sorted into rows.
    func filled(_ description: String, _ instruction: String) -> NwsAlert {
        var a = self
        a.look = AlertLook.of(event)
        a.rows = AlertPart.sort(description, event: event)
        a.todo = AlertPart.sort("* TO DO..." + instruction.replacingOccurrences(of: "\n\n", with: "\n- "), event: event).flatMap { $0.lines }
        let all = a.rows.flatMap { $0.lines }.joined(separator: " ")
        a.arizona = all.contains(" MST")
        if event.range(of: "freez|frost|cold|heat", options: [.regularExpression, .caseInsensitive]) != nil,
           let r = all.range(of: "\\bas (low|high) as \\d{2,3}°", options: .regularExpression) {
            let found = String(all[r])
            a.big = found.components(separatedBy: " ").last ?? ""
            a.bigWords = found.contains("low") ? "As low as" : "As high as"
        }
        return a
    }

    // One line for the feed and the bell: when it ends and what is coming.
    var line: String {
        let first = rows.first(where: { $0.label == "What to expect" })?.lines.first ?? ""
        let when: String = until.isEmpty ? "" : until.prefix(1).uppercased() + String(until.dropFirst()) + "."
        return [when, first].filter { !$0.isEmpty }.joined(separator: " ")
    }

    // When it ends, like "until Tue 9 AM", or "Thu 11 PM to Fri 8 AM" when it has not started yet.
    var until: String {
        guard ends > 0 else { return "" }
        let f = DateFormatter()
        f.locale = Locale(identifier: Spanish.on ? "es_MX" : "en_US_POSIX")
        f.timeZone = TimeZone(identifier: "America/Los_Angeles")
        f.amSymbol = "AM"; f.pmSymbol = "PM"
        func say(_ ms: Double) -> String {
            f.dateFormat = Int(ms / 60000) % 60 == 0 ? "EEE h a" : "EEE h:mm a"
            return f.string(from: Date(timeIntervalSince1970: ms / 1000))
        }
        if starts > Date().timeIntervalSince1970 * 1000 { return say(starts) + (Spanish.on ? " a " : " to ") + say(ends) }
        return (Spanish.on ? "hasta " : "until ") + say(ends)
    }
}

// The color and picture that go with a kind of alert.
struct AlertLook {
    let color: Color
    let symbol: String

    static func of(_ event: String) -> AlertLook {
        func has(_ words: String) -> Bool { event.range(of: words, options: [.regularExpression, .caseInsensitive]) != nil }
        if has("freez|frost|cold|chill|winter|snow|ice") { return AlertLook(color: Color(red: 0.114, green: 0.373, blue: 0.62), symbol: "snowflake") }
        if has("heat|hot") { return AlertLook(color: Color(red: 0.72, green: 0.263, blue: 0.04), symbol: "sun.max.fill") }
        if has("red flag|fire") { return AlertLook(color: Color(red: 0.725, green: 0.11, blue: 0.11), symbol: "flame.fill") }
        if has("wind|dust|sand") { return AlertLook(color: Color(red: 0.502, green: 0.345, blue: 0.102), symbol: "wind") }
        if has("flood|storm|thunder|tornado|rain") { return AlertLook(color: Color(red: 0.173, green: 0.31, blue: 0.486), symbol: "cloud.bolt.rain.fill") }
        return AlertLook(color: Color(red: 0.725, green: 0.11, blue: 0.11), symbol: "exclamationmark.triangle.fill")
    }
}

// One row of an alert. The Weather Service sends plain typed blocks like "* WHAT...". This sorts them and leaves every word of the message in.
struct AlertPart: Identifiable {
    let id = UUID()
    let label: String
    let symbol: String
    var lines: [String] = []

    private static func swap(_ text: String, _ pattern: String, _ with: String, _ options: String.CompareOptions = []) -> String {
        text.replacingOccurrences(of: pattern, with: with, options: options.union(.regularExpression))
    }

    static func plain(_ raw: String) -> String {
        var t = swap(raw, "\\b\\d{1,2}(?::\\d\\d)? ?[AP]M MST /(\\d{1,2}(?::\\d\\d)? ?[AP]M) P[SD]T/", "$1")
        t = swap(t, "\\bfor\\.\\.\\.\\s*", "for: ")
        t = swap(t, "\\s*\\.\\.\\.\\s*", ", ")
        t = swap(t, " P[SD]T\\b", "")
        // In summer Arizona and Blythe have the same time.
        if TimeZone(identifier: "America/Los_Angeles")?.isDaylightSavingTime(for: Date()) == true { t = swap(t, " MST\\b", "") }
        return swap(t, "\\b(as low as|as high as|down to|lows? (?:near|around|of)|highs? (?:near|around|of|up to)) (\\d{2,3})\\b(?!\\.\\d| ?(?:°|degrees|mph|percent|%|to |feet|miles|inches|AM|PM))", "$1 $2°", .caseInsensitive)
    }

    static func sentences(_ text: String) -> [String] {
        swap(text, "(?<=[a-z0-9%)°]{2}[.!?])\\s+(?=[A-Z])", "\n").components(separatedBy: "\n").map { $0.trimmingCharacters(in: .whitespaces) }.filter { !$0.isEmpty }
    }

    static func sort(_ raw: String, event: String) -> [AlertPart] {
        var out: [AlertPart] = []
        for para in raw.replacingOccurrences(of: "\r", with: "").components(separatedBy: "\n\n") {
            var flat = swap(para, "\n\\s*- ", "\u{2022}").components(separatedBy: "\u{2022}")
                .map { swap($0, "\\s*\n\\s*", " ").trimmingCharacters(in: .whitespacesAndNewlines) }.filter { !$0.isEmpty }
            if flat.isEmpty { continue }
            var labeled = false
            if let r = flat[0].range(of: "^(\\* )?[A-Z][A-Z /&]{2,40}(\\.\\.\\.|: )", options: .regularExpression) {
                labeled = true
                let name = swap(String(flat[0][r]), "^\\* |\\.\\.\\.$|: $", "")
                flat[0] = String(flat[0][r.upperBound...]).trimmingCharacters(in: .whitespaces)
                out.append(row(name))
            } else if out.isEmpty {
                out.append(AlertPart(label: "Details", symbol: "text.alignleft"))
            }
            let at = out.count - 1
            // A sentence the Weather Service broke across two blocks is put back together.
            if !labeled, let last = out[at].lines.last, last.range(of: "[.!?]$", options: .regularExpression) == nil {
                out[at].lines.removeLast()
                flat[0] = last + " " + swap(flat[0], "^\\* ", "")
            }
            for bit in flat {
                for var line in sentences(plain(swap(bit, "^[*-] ", ""))) {
                    // "For the first Freeze Warning, from 11 PM" reads "From 11 PM".
                    for n in ["first", "second", "third", "fourth"] {
                        let start = "For the \(n) \(event), "
                        if line.lowercased().hasPrefix(start.lowercased()) {
                            line = String(line.dropFirst(start.count))
                            line = line.prefix(1).uppercased() + String(line.dropFirst())
                        }
                    }
                    out[at].lines.append(line)
                }
            }
        }
        return out.filter { !$0.lines.isEmpty }
    }

    private static func row(_ name: String) -> AlertPart {
        switch name {
        case "WHAT", "HAZARD": return AlertPart(label: "What to expect", symbol: "cloud.fill")
        case "WHERE": return AlertPart(label: "Where", symbol: "mappin.and.ellipse")
        case "WHEN": return AlertPart(label: "When", symbol: "clock.fill")
        case "IMPACT", "IMPACTS": return AlertPart(label: "Why it matters", symbol: "hand.raised.fill")
        case "ADDITIONAL DETAILS": return AlertPart(label: "More details", symbol: "text.alignleft")
        default: return AlertPart(label: String(name.prefix(1)) + String(name.dropFirst()).lowercased(), symbol: "text.alignleft")
        }
    }
}

// One alert: a colored top with the name and end time, a row for each thing the Weather Service says, then what to do.
struct AlertCard: View {
    let alert: NwsAlert

    var body: some View {
        let color = alert.look.color
        VStack(alignment: .leading, spacing: 0) {
            HStack(spacing: 12) {
                Image(systemName: alert.look.symbol).font(.system(size: 22, weight: .semibold)).foregroundColor(.white)
                    .frame(width: 46, height: 46).background(Color.white.opacity(0.2)).clipShape(Circle()).accessibilityHidden(true)
                VStack(alignment: .leading, spacing: 2) {
                    Text(alert.event).font(.title3.weight(.heavy)).fixedSize(horizontal: false, vertical: true)
                    if !alert.until.isEmpty { Text(alert.until.prefix(1).uppercased() + alert.until.dropFirst()).font(.subheadline.weight(.semibold)) }
                }
                Spacer(minLength: 0)
                if !alert.big.isEmpty {
                    VStack(alignment: .trailing, spacing: 0) {
                        Text(LocalizedStringKey(alert.bigWords)).font(.caption.weight(.semibold))
                        Text(alert.big).font(.system(size: 38, weight: .heavy, design: .rounded))
                    }
                    .fixedSize()
                }
            }
            .foregroundColor(.white)
            .padding(16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(color)

            VStack(alignment: .leading, spacing: 0) {
                ForEach(Array(alert.rows.enumerated()), id: \.element.id) { n, r in
                    if n > 0 { Rectangle().fill(Look.line.opacity(0.6)).frame(height: 1) }
                    HStack(alignment: .top, spacing: 12) {
                        Image(systemName: r.symbol).font(.system(size: 15, weight: .semibold)).foregroundColor(color)
                            .frame(width: 34, height: 34).background(color.opacity(0.13)).clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous)).accessibilityHidden(true)
                        VStack(alignment: .leading, spacing: 5) {
                            Text(LocalizedStringKey(r.label)).font(.subheadline.weight(.bold)).foregroundColor(color)
                            ForEach(Array(r.lines.enumerated()), id: \.offset) { _, l in
                                Text(l).font(.body).foregroundColor(Look.ink).fixedSize(horizontal: false, vertical: true)
                            }
                        }
                        Spacer(minLength: 0)
                    }
                    .padding(.vertical, 13)
                }
            }
            .padding(.horizontal, 16)

            if !alert.todo.isEmpty {
                VStack(alignment: .leading, spacing: 9) {
                    Text("What to do").font(.subheadline.weight(.bold)).foregroundColor(color)
                    ForEach(Array(alert.todo.enumerated()), id: \.offset) { _, l in
                        HStack(alignment: .firstTextBaseline, spacing: 9) {
                            Image(systemName: "checkmark.circle.fill").foregroundColor(color).accessibilityHidden(true)
                            Text(l).font(.body).foregroundColor(Look.ink).fixedSize(horizontal: false, vertical: true)
                        }
                    }
                }
                .padding(14)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(color.opacity(0.09))
                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                .padding(12)
            }
        }
        .background(Look.card)
        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous).stroke(Look.line, lineWidth: 1))
    }
}

// Everything the Weather Service says about its alerts for Blythe, opened from Today in Blythe.
struct AlertSheet: View {
    let alerts: [NwsAlert]
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    ForEach(alerts) { AlertCard(alert: $0) }
                    Text("From the National Weather Service.").font(.footnote).foregroundColor(Look.soft)
                    if alerts.contains(where: { $0.arizona }) { Text("Times marked MST are Arizona time, one hour ahead of Blythe.").font(.footnote).foregroundColor(Look.soft) }
                }
                .padding(16)
            }
            .background(Look.page.ignoresSafeArea())
            .navigationTitle("Weather alert")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(Look.page, for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
            .toolbar { ToolbarItem(placement: .navigationBarTrailing) { Button("Done") { dismiss() }.buttonStyle(SoftButton()) } }
        }
    }
}

enum FeedItem: Identifiable {
    case story(Story)
    case listing(Listing)
    case heads(String, String, String, Double)   // id, title, words, when
    case dog(ShelterDog)
    case fedJob(FedJob)

    var id: String {
        switch self {
        case .story(let s): return "s" + s.id
        case .listing(let l): return "l" + l.id
        case .heads(let id, _, _, _): return "h" + id
        case .dog(let d): return "d" + d.id
        case .fedJob(let j): return "j" + j.id
        }
    }
    var ts: Double {
        switch self {
        case .story(let s): return s.ts
        case .listing(let l): return l.ts
        case .heads(_, _, _, let t): return t
        case .dog(let d): return d.ts
        case .fedJob(let j): return j.ts
        }
    }
    var isHeadsUp: Bool { if case .heads = self { return true } else { return false } }
    var topic: String {
        switch self {
        case .story(let s):
            if s.neighbor.isEmpty { return ["Traffic", "Safety", "Weather"].contains(Topic.of(s).name) ? "roads" : "news" }
            if ["roads", "safety"].contains(s.kind) { return "roads" }
            return ["pets", "jobs"].contains(s.kind) ? s.kind : "neighbors"
        case .listing: return "sale"
        case .heads: return "roads"
        case .dog: return "pets"
        case .fedJob: return "jobs"
        }
    }
}

// The summary at the top of Home.
struct TodayCard: View {
    @EnvironmentObject var store: Store
    @EnvironmentObject var nav: Nav
    let alerts: [NwsAlert]
    let wind: WindNow?
    let newCount: Int?
    let firstLook: Bool
    @State private var showNow = false
    @State private var showAlert = false
    private static let red = Color(red: 0.73, green: 0.11, blue: 0.11)

    var body: some View {
        Card {
            HStack(alignment: .firstTextBaseline) {
                Text("Today in Blythe").font(.title3.weight(.heavy)).foregroundColor(Look.ink)
                Spacer()
                Text(Self.date).font(.footnote).foregroundColor(Look.soft)
            }
            if let a = alerts.first {
                Button { Haptic.tap(); showAlert = true } label: {
                    HStack(spacing: 6) {
                        line("exclamationmark.triangle.fill", Color(red: 0.86, green: 0.15, blue: 0.15), Text(a.event).bold() + Text(a.until.isEmpty ? "" : " " + a.until) + Text(alerts.count > 1 ? " and \(alerts.count - 1) more" : ""), alert: true)
                        Image(systemName: "chevron.right").font(.footnote.weight(.bold)).foregroundColor(Self.red)
                    }
                }
                .buttonStyle(PressStyle())
                .accessibilityHint("Shows what the Weather Service says")
            }
            if let t = store.valley.temp {
                line("sun.max.fill", Color(red: 0.96, green: 0.62, blue: 0.04), Text("\(t)°").bold() + Text((store.valley.sky.isEmpty ? "" : " and " + store.valley.sky.lowercased()) + " right now"))
            }
            if let w = wind {
                if w.next != nil { line("wind", Color(red: 0.18, green: 0.44, blue: 0.54), Text(w.headline).bold() + Text(", " + w.gustText)) }
                else { line("wind", Color(red: 0.18, green: 0.44, blue: 0.54), Text("No strong wind in the next five days")) }
            }
            if let n = newCount {
                line("newspaper.fill", Look.green, (n > 0 ? Text("\(n) new post" + (n == 1 ? "" : "s")).bold() : Text("Nothing new")) + Text(firstLook ? " today" : " since you last looked"))
            }
            // There is no Events screen: an event shows here on its own day.
            ForEach(store.calendar.filter { $0.day == Site.today() && $0.tag != "Garage sale" }.prefix(2)) { e in
                line("calendar", Color(red: 0.75, green: 0.09, blue: 0.36),
                     Text("Today: ") + Text(e.title).bold() + Text([e.when, e.place].filter { !$0.isEmpty }.map { ", " + $0 }.joined()))
            }
            HStack(spacing: 8) {
                Button { Haptic.tap(); nav.posting = .menu } label: {
                    HStack(spacing: 5) { Image(systemName: "plus"); Text("Post").lineLimit(1).minimumScaleFactor(0.75) }.frame(maxWidth: .infinity)
                }
                .buttonStyle(MainButton())
                Button { Haptic.tap(); showNow = true } label: {
                    HStack(spacing: 5) { Image(systemName: "dot.radiowaves.left.and.right"); Text("Right now").lineLimit(1).minimumScaleFactor(0.75) }.frame(maxWidth: .infinity)
                }
                .buttonStyle(MainButton(color: Look.grey, words: Look.ink))
            }
            .padding(.top, 4)
        }
        .sheet(isPresented: $showNow) { NowSheet() }
        .sheet(isPresented: $showAlert) { AlertSheet(alerts: alerts) }
    }

    private func line(_ symbol: String, _ color: Color, _ words: Text, alert: Bool = false) -> some View {
        HStack(spacing: 9) {
            Image(systemName: symbol).font(.system(size: 13, weight: .bold)).foregroundColor(.white)
                .frame(width: 26, height: 26).background(color).clipShape(RoundedRectangle(cornerRadius: 7, style: .continuous))
            words.font(.subheadline).foregroundColor(alert ? Self.red : Look.ink).multilineTextAlignment(.leading)
            Spacer(minLength: 0)
        }
    }

    static var date: String {
        let f = DateFormatter()
        f.locale = Locale(identifier: "en_US_POSIX")
        f.timeZone = TimeZone(identifier: "America/Los_Angeles")
        f.dateFormat = "EEE, MMM d"
        return f.string(from: Date())
    }
}

// A neighbor's post, the way people see posts from friends: who, where and when, the post, replies, and Helpful, Reply and Share.
struct NeighborCard: View {
    let story: Story

    var body: some View {
        let topic = Topic.of(story)
        let special = ["pets", "jobs"].contains(story.kind)
        Card {
            HStack(spacing: 10) {
                if special {
                    Image(systemName: topic.symbol)
                        .font(.system(size: 18, weight: .bold)).foregroundColor(.white)
                        .frame(width: 40, height: 40)
                        .background(topic.color)
                        .clipShape(Circle())
                } else {
                    // A neighbor's post shows their profile picture, as on the website.
                    PersonLink(name: story.neighbor, on: story.who) { Face(name: story.neighbor, size: 40) }
                }
                VStack(alignment: .leading, spacing: 1) {
                    PersonLink(name: story.neighbor, on: story.who) { Text(story.neighbor).font(.subheadline.weight(.heavy)).foregroundColor(Look.ink) }
                    Text([story.town, Site.ago(story.ts)].filter { !$0.isEmpty }.joined(separator: " · ")).font(.caption).foregroundColor(Look.soft)
                }
                Spacer(minLength: 0)
                if special { Tag(words: topic.name) }
                PostMenu(story: story)
            }
            Paragraphs(words: story.body.isEmpty ? story.title : story.body)
            if story.translated { Text("Translated automatically").font(.caption).foregroundColor(Look.soft) }
            if story.image.isEmpty { LinkCard(words: story.body.isEmpty ? story.title : story.body) }
            if let url = URL(string: story.image), !story.image.isEmpty { WebPhoto(url: url, height: 200) }
            Rectangle().fill(Look.line).frame(height: 1)
            TalkBar(story: story)
        }
    }
}

// A news article in the feed: tap it to read, and Helpful, Comment and Share under it.
struct ArticleCard: View {
    let story: Story

    var body: some View {
        let topic = Topic.of(story)
        Card {
            NavigationLink(value: Route.story(story)) {
                VStack(alignment: .leading, spacing: 8) {
                    HStack(spacing: 8) {
                        Tag(words: topic.name, symbol: topic.symbol, color: topic.color)
                        Text(Site.stamp(story.ts)).font(.footnote).foregroundColor(Look.soft)
                    }
                    HStack(alignment: .top, spacing: 10) {
                        VStack(alignment: .leading, spacing: 6) {
                            Text(story.title).font(.headline).foregroundColor(Look.ink).multilineTextAlignment(.leading)
                            if !story.body.isEmpty {
                                Text(story.body.replacingOccurrences(of: "\n", with: " ")).font(.subheadline).foregroundColor(Look.soft).lineLimit(2).multilineTextAlignment(.leading)
                            }
                        }
                        Spacer(minLength: 0)
                        if let url = URL(string: story.image), !story.image.isEmpty {
                            AsyncImage(url: url) { phase in
                                if case .success(let image) = phase {
                                    image.resizable().scaledToFill().frame(width: 72, height: 72).clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                                }
                            }
                        }
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            Rectangle().fill(Look.line).frame(height: 1)
            TalkBar(story: story, readMore: true)
        }
    }
}

// Under a post that has a web address in it: that page's site, title and picture, as a card that opens it.
struct LinkCard: View {
    let words: String
    @State private var found: [String: Any]?

    private var address: String {
        guard let r = words.range(of: "https://[^\\s<>\"]+", options: .regularExpression) else { return "" }
        return String(words[r]).trimmingCharacters(in: CharacterSet(charactersIn: ".,;:!?)"))
    }

    var body: some View {
        Group {
            if let j = found, let url = URL(string: address) {
                Link(destination: url) {
                    HStack(alignment: .top, spacing: 10) {
                        if let pic = URL(string: j["image"] as? String ?? ""), (j["image"] as? String ?? "").hasPrefix("https://") {
                            AsyncImage(url: pic) { phase in
                                if case .success(let image) = phase {
                                    image.resizable().scaledToFill().frame(width: 72, height: 72).clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                                }
                            }
                        }
                        VStack(alignment: .leading, spacing: 3) {
                            Text((j["site"] as? String ?? "").isEmpty ? (url.host ?? "") : (j["site"] as? String ?? "")).font(.caption).foregroundColor(Look.soft).lineLimit(1)
                            Text(j["title"] as? String ?? "").font(.subheadline.weight(.bold)).foregroundColor(Look.ink).lineLimit(2).multilineTextAlignment(.leading)
                            if !(j["text"] as? String ?? "").isEmpty {
                                Text(j["text"] as? String ?? "").font(.footnote).foregroundColor(Look.soft).lineLimit(2).multilineTextAlignment(.leading)
                            }
                        }
                        Spacer(minLength: 0)
                    }
                    .padding(10)
                    .background(Look.grey)
                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                }
                .buttonStyle(PressStyle())
            } else { Color.clear.frame(height: 0) }   // an empty view would never load the preview
        }
        .task(id: address) {
            let a = address
            if a.isEmpty { found = nil; return }
            let j = await Site.linkPreview(a)
            found = (j?["title"] as? String ?? "").isEmpty ? nil : j
        }
    }
}

// What is on the calendar in the next seven days, the same card the website shows on its Feed.
struct WeekCard: View {
    @EnvironmentObject var store: Store
    @EnvironmentObject var nav: Nav

    private var rows: (week: Bool, show: [EventItem], more: Int) {
        let t = Site.today()
        let end = Site.dayString(Date().addingTimeInterval(6 * 86_400))
        var seen = Set<String>()
        var next: [EventItem] = []
        for e in store.events.sorted(by: { $0.day < $1.day }) where e.day >= t && !e.title.isEmpty {
            if seen.insert(e.day + e.title.lowercased()).inserted { next.append(e) }
        }
        let week = next.filter { $0.day <= end }
        if week.isEmpty { return (false, Array(next.prefix(3)), 0) }
        return (true, Array(week.prefix(5)), max(0, week.count - 5))
    }

    var body: some View {
        let r = rows
        let today = Site.today()
        Group {
            if r.show.isEmpty {
                CardWait()
            } else {
                Card {
                    Text(verbatim: Spanish.say(r.week ? "This week in Blythe" : "Coming up in Blythe")).font(.title3.weight(.heavy)).foregroundColor(Look.ink)
                    ForEach(Array(r.show.enumerated()), id: \.offset) { _, e in
                        VStack(alignment: .leading, spacing: 2) {
                            Text(verbatim: e.title).font(.subheadline.weight(.bold)).foregroundColor(Look.ink).fixedSize(horizontal: false, vertical: true)
                            Text(verbatim: (e.day == today ? Spanish.say("Today") : Site.niceDay(e.day)) + (e.when.isEmpty ? "" : " \u{00B7} " + e.when)).font(.footnote).foregroundColor(Look.soft)
                        }
                    }
                    if r.more > 0 {
                        Text(verbatim: Spanish.say("And \(r.more) more this week.")).font(.footnote).foregroundColor(Look.soft)
                    }
                    Button { Haptic.tap(); nav.go(2) } label: { Text("See the calendar").frame(maxWidth: .infinity) }.buttonStyle(MainButton())
                }
            }
        }
    }
}

// What is new on Blythe Local: one card at a time, for things worth a look such as a new History page.
// Each person sees a card for three days from the first time it shows, or until they open or close it, and then never again.
// The next one waits until two days after the last one first showed, as on the website.
struct NewOnSiteCard: View {
    @EnvironmentObject var nav: Nav
    @State private var thing: NewThing?
    private static let day = 86_400_000.0

    var body: some View {
        Group {
            if let t = thing {
                Card {
                    Tag(words: "New on Blythe Local", symbol: "sparkles", color: Look.green)
                    Text(verbatim: t.title).font(.headline).foregroundColor(Look.ink).fixedSize(horizontal: false, vertical: true)
                    Text(verbatim: t.words).font(.subheadline).foregroundColor(Look.ink).fixedSize(horizontal: false, vertical: true)
                    HStack(spacing: 10) {
                        Button { Haptic.tap(); done(t); if ["rent", "hand"].contains(t.page) { nav.go(3) } else { nav.showHistory(t.page) } } label: { Text(verbatim: t.button).frame(maxWidth: .infinity) }.buttonStyle(MainButton())
                        Button { Haptic.tap(); done(t) } label: { Text("Not now").frame(maxWidth: .infinity) }.buttonStyle(SoftButton())
                    }
                }
            } else { CardWait() }
        }
        .task {
            let list = await Site.whatsNew()
            var seen = (UserDefaults.standard.dictionary(forKey: "newSeen") as? [String: Double]) ?? [:]
            let now = Date().timeIntervalSince1970 * 1000
            if let showing = list.first(where: { (seen[$0.id] ?? 0) > 0 && now - (seen[$0.id] ?? 0) < 3 * Self.day }) { await show(showing); return }
            let last = seen.values.map { abs($0) }.max() ?? 0
            guard now - last > 2 * Self.day, let next = list.filter({ seen[$0.id] == nil }).sorted(by: { $0.day > $1.day }).first else { return }
            seen[next.id] = now
            UserDefaults.standard.set(seen, forKey: "newSeen")
            await show(next)
        }
    }

    // In Spanish the card's words come from the site's stored translations, like the news.
    private func show(_ t: NewThing) async {
        guard Spanish.on else { thing = t; return }
        let es = await Spanish.stored([t.title, t.words, t.button])
        thing = es.count == 3 ? NewThing(id: t.id, day: t.day, title: es[0], words: es[1], button: es[2], page: t.page) : t
    }

    // A closed or opened card is kept as a negative time: done with, but still counted for the two-day wait.
    private func done(_ t: NewThing) {
        var seen = (UserDefaults.standard.dictionary(forKey: "newSeen") as? [String: Double]) ?? [:]
        seen[t.id] = -abs(seen[t.id] ?? Date().timeIntervalSince1970 * 1000)
        UserDefaults.standard.set(seen, forKey: "newSeen")
        thing = nil
    }
}

// On this day in the valley's history, shown on Home on the days that have one.
struct OnThisDayCard: View {
    @EnvironmentObject var nav: Nav
    @State private var hit: (year: Int, words: String)?

    var body: some View {
        Group {
            if let h = hit {
                Card {
                    Tag(words: "On this day in \(String(h.year))", symbol: "clock.fill", color: Color(red: 0.43, green: 0.16, blue: 0.85))
                    Text(h.words).font(.body).foregroundColor(Look.ink).fixedSize(horizontal: false, vertical: true)
                    Button { nav.showHistory() } label: { Text("Read more").frame(maxWidth: .infinity) }
                        .buttonStyle(SoftButton())
                }
            } else { CardWait() }
        }
        .task {
            var cal = Calendar(identifier: .gregorian)
            cal.timeZone = TimeZone(identifier: "America/Los_Angeles") ?? .current
            let now = cal.dateComponents([.month, .day], from: Date())
            if let d = await Site.historyDays().first(where: { $0.month == now.month && $0.day == now.day }) { hit = (d.year, d.words) }
        }
    }
}

// The year page for 50 years back, the same card the website's Feed shows. It moves on by itself each January.
struct FiftyYearsCard: View {
    @EnvironmentObject var nav: Nav

    var body: some View {
        var cal = Calendar(identifier: .gregorian)
        cal.timeZone = TimeZone(identifier: "America/Los_Angeles") ?? .current
        let back = cal.component(.year, from: Date()) - 50
        return Group {
            if back >= 1951 {
                Card {
                    Tag(words: "Blythe 50 years ago", symbol: "calendar", color: Color(red: 0.36, green: 0.27, blue: 0.16))
                    Text("What things cost, what was playing and what the town was talking about in \(String(back)).")
                        .font(.subheadline).foregroundColor(Look.ink).fixedSize(horizontal: false, vertical: true)
                    Button { Haptic.tap(); nav.showHistory("h-y\(String(back))") } label: { Text("Open \(String(back))").frame(maxWidth: .infinity) }
                        .buttonStyle(SoftButton())
                }
            }
        }
    }
}

// The newspaper story from 100 years ago this week, from the same list the website's History page uses.
struct HundredYearsCard: View {
    @EnvironmentObject var nav: Nav
    @State private var story: (day: String, paper: String, head: String, paras: [String])?
    @State private var open = false   // Read more opens the whole story right here, as the website's box does

    var body: some View {
        Group {
            if let s = story {
                Card {
                    Tag(words: "100 years ago this week", symbol: "newspaper.fill", color: Color(red: 0.36, green: 0.27, blue: 0.16))
                    Text(Site.niceDay(s.day)).font(.footnote).foregroundColor(Look.soft)
                    Text(s.head).font(.headline).foregroundColor(Look.ink).fixedSize(horizontal: false, vertical: true)
                    if open {
                        ForEach(Array(s.paras.enumerated()), id: \.offset) { _, words in
                            Text(verbatim: words).font(.subheadline).foregroundColor(Look.ink).fixedSize(horizontal: false, vertical: true)
                        }
                    } else {
                        Text(verbatim: s.paras.first ?? "").font(.subheadline).foregroundColor(Look.ink).lineLimit(6)
                    }
                    Text("Reprinted word for word from the " + s.paper + ".").font(.caption).foregroundColor(Look.soft)
                    if !open && (s.paras.count > 1 || (s.paras.first ?? "").count > 240) {
                        Button { Haptic.tap(); open = true } label: { Text("Read more").frame(maxWidth: .infinity) }
                            .buttonStyle(SoftButton())
                    }
                }
            } else { CardWait() }
        }
        .task { story = await Site.hundredYearsAgo() }
    }
}

// The comments this phone liked, so Like stays on and a second tap takes it back.
enum Liked {
    static func has(_ id: String) -> Bool { (UserDefaults.standard.stringArray(forKey: "likedComments") ?? []).contains(id) }
    static func set(_ id: String, _ on: Bool) {
        var all = (UserDefaults.standard.stringArray(forKey: "likedComments") ?? []).filter { $0 != id }
        if on { all.append(id) }
        UserDefaults.standard.set(Array(all.suffix(1000)), forKey: "likedComments")
    }
}

// One comment in a thread, laid out like Facebook: the picture, the name and words in a soft bubble with the number of likes on its corner,
// then the time, Like and Reply in plain words. Delete or Report is behind the three dots.
struct ReplyBubble: View {
    let reply: Reply
    let story: Story
    var to = ""
    var onReply: (() -> Void)? = nil
    @State private var liked: Bool
    @State private var liking = false
    @State private var reported = false
    @State private var up: Int
    @State private var askDelete = false
    @State private var editing = false
    @State private var draft = ""
    @State private var saving = false
    @State private var changed: String? = nil     // the new words, shown while they are being checked
    @FocusState private var typing: Bool
    @State private var problem = ""
    @ObservedObject private var own = Mine.shared

    init(reply: Reply, story: Story, to: String = "", onReply: (() -> Void)? = nil) {
        self.reply = reply
        self.story = story
        self.to = to
        self.onReply = onReply
        _up = State(initialValue: reply.up)
        _liked = State(initialValue: Liked.has(reply.id))
    }

    static func indent(_ depth: Int) -> CGFloat { depth <= 0 ? 0 : 40 }

    var body: some View {
        HStack(alignment: .top, spacing: 8) {
            PersonLink(name: reply.name, on: reply.who) { Face(name: reply.name, size: reply.depth == 0 ? 34 : 26) }
            VStack(alignment: .leading, spacing: 4) {
                if editing {
                    editBox
                } else {
                    HStack(alignment: .center, spacing: 2) {
                        bubble
                        dots
                    }
                }
                CommentPhotos(reply: reply)
                if !editing { actions }
                if !problem.isEmpty { Text(problem).font(.caption.weight(.semibold)).foregroundColor(.red) }
            }
            Spacer(minLength: 0)
        }
        .padding(.leading, Self.indent(reply.depth))
        .opacity(checking ? 0.75 : 1)
        .task { await own.load() }
        .confirmationDialog("Delete this comment and the replies under it?", isPresented: $askDelete, titleVisibility: .visible) {
            Button("Delete", role: .destructive) { remove() }
            Button("Cancel", role: .cancel) { }
        }
    }

    private var bubble: some View {
        VStack(alignment: .leading, spacing: 2) {
            HStack(spacing: 5) {
                PersonLink(name: reply.name, on: reply.who) { Text(reply.name).font(.footnote.weight(.bold)).foregroundColor(Look.ink) }
                if !to.isEmpty { Text(verbatim: (Spanish.on ? "a " : "to ") + to).font(.caption).foregroundColor(Look.soft).lineLimit(1) }
            }
            if !words.isEmpty { Text(words).font(.subheadline).foregroundColor(Look.ink).fixedSize(horizontal: false, vertical: true) }
        }
        .padding(.horizontal, 12).padding(.vertical, 8)
        .background(Look.line.opacity(0.5))
        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
        .overlay(alignment: .bottomTrailing) {
            if up > 0 {
                HStack(spacing: 3) {
                    Image(systemName: "hand.thumbsup.fill").font(.system(size: 9, weight: .bold)).foregroundColor(Look.green)
                    Text(verbatim: "\(up)").font(.caption2.weight(.bold)).foregroundColor(Look.soft)
                }
                .padding(.horizontal, 6).padding(.vertical, 3)
                .background(Color.white)
                .clipShape(Capsule())
                .shadow(color: .black.opacity(0.2), radius: 2, y: 1)
                .offset(x: 4, y: 9)
                .accessibilityLabel("Likes: \(up)")
            }
        }
        .padding(.bottom, up > 0 ? 6 : 0)
    }

    private var dots: some View {
        Menu {
            if reply.waiting || own.ids.contains(reply.id) {
                // A translated comment shows the site's words, not yours, so it is edited in the language it was written in.
                if !reply.translated { Button { draft = words; problem = ""; editing = true; DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) { typing = true } } label: { Label("Edit", systemImage: "pencil") } }
                Button(role: .destructive) { askDelete = true } label: { Label("Delete", systemImage: "trash") }
            } else {
                Button { report() } label: { Label(reported ? "Reported" : "Report", systemImage: "flag") }.disabled(reported)
            }
        } label: {
            Image(systemName: "ellipsis").font(.footnote.weight(.bold)).foregroundColor(Look.soft).frame(width: 34, height: 34).contentShape(Rectangle())
        }
        .accessibilityLabel("More")
    }

    // When it was written, then Like and Reply.
    private var actions: some View {
        HStack(spacing: 14) {
            Text(reply.ts > 0 ? Site.ago(reply.ts) : "Just now").font(.caption).foregroundColor(Look.soft)
            Button { like() } label: { word("Like", liked ? Look.green : Look.soft) }.buttonStyle(PressStyle())
            if let onReply = onReply {
                Button { Haptic.tap(); onReply() } label: { word("Reply", Look.soft) }.buttonStyle(PressStyle())
            }
            if reply.edited || changed != nil { Text("Edited").font(.caption).foregroundColor(Look.soft) }
            if checking { Text("Being checked").font(.caption.italic()).foregroundColor(Look.soft) }
            if reply.translated { Text("Translated").font(.caption).foregroundColor(Look.soft) }
        }
        .lineLimit(1)
        .padding(.leading, 12)
    }

    private var words: String { changed ?? reply.text }
    private var checking: Bool { reply.waiting || changed != nil }

    // Your own words in a box, with Save and Cancel.
    private var editBox: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("Edit your comment").font(.caption.weight(.bold)).foregroundColor(Look.ink)
            TextField("", text: $draft, axis: .vertical)
                .lineLimit(1...8)
                .focused($typing)
                .padding(10)
                .background(Color.white)
                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous).stroke(Look.line, lineWidth: 1))
                .accessibilityLabel("Edit your comment")
            HStack(spacing: 8) {
                Button { save() } label: { Text("Save").font(.footnote.weight(.bold)).foregroundColor(.white).padding(.horizontal, 16).padding(.vertical, 8).background(Look.green).clipShape(Capsule()) }
                    .buttonStyle(PressStyle()).disabled(saving)
                Button { editing = false; problem = "" } label: { Text("Cancel").font(.footnote.weight(.bold)).foregroundColor(Look.ink).padding(.horizontal, 16).padding(.vertical, 8).background(Look.grey).clipShape(Capsule()) }
                    .buttonStyle(PressStyle())
                if saving { ProgressView() }
            }
        }
    }

    private func save() {
        let new = draft.trimmingCharacters(in: .whitespacesAndNewlines), item = story, aid = reply.id
        if new == words { editing = false; return }
        Haptic.tap()
        saving = true
        problem = ""
        Task {
            do {
                try await Site.editMine(thread: try await item.thread(), comment: aid, text: new, key: Keychain.read("memberKey"))
                changed = new
                editing = false
            } catch { problem = error.localizedDescription }
            saving = false
        }
    }

    private func word(_ words: LocalizedStringKey, _ color: Color) -> some View {
        Text(words).font(.caption.weight(.bold)).foregroundColor(color).padding(.vertical, 5).contentShape(Rectangle())
    }

    static func chip(_ symbol: String, _ words: String) -> some View {
        HStack(spacing: 4) {
            Image(systemName: symbol).font(.caption2.weight(.bold))
            Text(words).font(.caption.weight(.bold)).lineLimit(1)
        }
        .fixedSize()
        .foregroundColor(Look.ink)
        .padding(.horizontal, 10).padding(.vertical, 5)
        .background(Look.grey)
        .clipShape(Capsule())
    }

    private func report() {
        Haptic.tap()
        reported = true
        let item = story, aid = reply.id
        Task { if let id = try? await item.thread() { try? await Site.report(thread: id, reply: aid) } }
    }

    // Your own comment. The replies under it go too: they are the rows right after it that sit further in.
    private func remove() {
        let item = story, aid = reply.id, depth = reply.depth
        var under: [String] = []
        if let at = item.replies.firstIndex(where: { $0.id == aid }) {
            for r in item.replies[(at + 1)...] { if r.depth > depth { under.append(r.id) } else { break } }
        }
        let gone = under
        Task {
            do { try await Mine.shared.delete(thread: try await item.thread(), comment: aid, under: gone) }
            catch { problem = error.localizedDescription }
        }
    }

    private func like() {
        if liking { return }
        Haptic.tap()
        liking = true
        let on = !liked, was = up, item = story, aid = reply.id
        liked = on
        up = max(0, up + (on ? 1 : -1))
        Liked.set(aid, on)
        Task {
            if let id = try? await item.thread(), let n = try? await Site.thanks(id, aid: aid, off: !on) { up = n } else { liked = !on; up = was; Liked.set(aid, !on) }
            liking = false
        }
    }
}

// The whole conversation under a post or a story, with the box to add to it. What you send shows right away, marked as being checked.
struct ThreadBox: View {
    let story: Story
    @EnvironmentObject var account: Account
    @State private var askSignIn = false
    @State private var mine: [(parent: String, reply: Reply)] = []
    @State private var target: Reply?
    @State private var opened: Set<String> = []   // comments whose replies are unfolded
    @State private var showAll = false
    @State private var posted = false             // the box hides once a comment is sent
    @ObservedObject private var own = Mine.shared
    @State private var text = ""
    @State private var images: [UIImage] = []
    @AppStorage("firstName") private var saved = ""   // the display name, shared with the other forms and the account
    @State private var typed = ""
    @State private var sending = false
    @State private var problem = ""
    @FocusState private var typing: Bool

    // What the list shows, top to bottom: a comment, a "View 3 replies" button, or the box to write in.
    private enum Line: Identifiable {
        case comment(Reply, String)
        case earlier(Int)
        case more(String, Int)
        case write(Int)
        case again
        var id: String {
            switch self {
            case .comment(let r, _): return r.id
            case .earlier: return "earlier"
            case .more(let id, _): return "more-" + id
            case .write: return "write"
            case .again: return "again"
            }
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            ForEach(lines()) { line in
                switch line {
                case .comment(let r, let to):
                    ReplyBubble(reply: r, story: story, to: to, onReply: { answer(r) })
                case .earlier(let n):
                    fold(n == 1 ? "View 1 earlier comment" : "View \(n) earlier comments", n == 1 ? "Ver 1 comentario anterior" : "Ver \(n) comentarios anteriores") { showAll = true }
                case .more(let id, let n):
                    fold(n == 1 ? "View 1 reply" : "View \(n) replies", n == 1 ? "Ver 1 respuesta" : "Ver \(n) respuestas") { opened.insert(id) }
                        .padding(.leading, ReplyBubble.indent(1))
                case .write(let depth):
                    writer.padding(.leading, ReplyBubble.indent(depth))
                case .again:
                    Button { Haptic.tap(); posted = false; DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) { typing = true } } label: { ReplyBubble.chip("bubble.left", Spanish.on ? "Comentar" : "Comment") }
                        .buttonStyle(PressStyle())
                }
            }
        }
        .sheet(isPresented: $askSignIn) { SignInSheet() }
        .onChange(of: account.key) { key in if !key.isEmpty { problem = "" } }
    }

    private func fold(_ words: String, _ spanish: String, _ tap: @escaping () -> Void) -> some View {
        Button { Haptic.tap(); withAnimation(.easeOut(duration: 0.2)) { tap() } } label: {
            Text(verbatim: Spanish.on ? spanish : words).font(.footnote.weight(.bold)).foregroundColor(Look.soft).padding(.vertical, 5).contentShape(Rectangle())
        }
        .buttonStyle(PressStyle())
    }

    private func answer(_ r: Reply) {
        target = r
        // The box moves under that comment, so it takes the keyboard once it is there.
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) { typing = true }
    }

    // Replies stay folded under their comment until asked for, and a long conversation opens on its newest five comments.
    private func lines() -> [Line] {
        let all = rows().filter { !own.gone.contains($0.id) }
        var groups: [(top: Reply, kids: [Reply])] = []
        for r in all {
            if r.depth == 0 || groups.isEmpty { groups.append((top: r, kids: [])) } else { groups[groups.count - 1].kids.append(r) }
        }
        var out: [Line] = []
        let skip = showAll ? 0 : max(0, groups.count - 5)
        if skip > 0 { out.append(.earlier(skip)) }
        var placed = false
        for g in groups.dropFirst(skip) {
            out.append(.comment(g.top, ""))
            let here = target.map { t in t.id == g.top.id || g.kids.contains { $0.id == t.id } } ?? false
            if !g.kids.isEmpty {
                if here || opened.contains(g.top.id) || g.kids.contains(where: { $0.waiting }) { out += g.kids.map { Line.comment($0, answers($0, in: g.kids)) } } else { out.append(.more(g.top.id, g.kids.count)) }
            }
            if here { out.append(.write(1)); placed = true }
        }
        // After posting, the box goes away and a Comment button brings it back.
        if !placed { out.append(posted && text.isEmpty && images.isEmpty ? .again : .write(0)) }
        return out
    }

    // The name a reply answers, when that is another reply and not the comment on top: the nearest row above it that sits one step out.
    private func answers(_ r: Reply, in kids: [Reply]) -> String {
        guard r.depth > 1, let at = kids.firstIndex(where: { $0.id == r.id }) else { return "" }
        return kids[..<at].last(where: { $0.depth < r.depth })?.name ?? ""
    }

    // Comments need an account: signed out, a button takes the box's place.
    @ViewBuilder private var writer: some View {
        if account.signedIn {
            writeBox
        } else {
            VStack(alignment: .leading, spacing: 6) {
                if !problem.isEmpty { Text(problem).font(.footnote.weight(.semibold)).foregroundColor(.red) }
                Button { Haptic.tap(); askSignIn = true } label: { Text("Sign in to comment").frame(maxWidth: .infinity) }.buttonStyle(MainButton())
            }
        }
    }

    // One line to write in: your picture, a box that grows as you type, a photo button and a send button.
    private var writeBox: some View {
        HStack(alignment: .bottom, spacing: 8) {
            Face(name: saved.isEmpty ? typed : saved, size: target == nil ? 34 : 26).padding(.bottom, target == nil ? 3 : 7)
            VStack(alignment: .leading, spacing: 5) {
                if let t = target {
                    HStack(spacing: 6) {
                        (Text("Replying to ") + Text(verbatim: t.name).bold()).font(.caption).foregroundColor(Look.soft)
                        Button { target = nil } label: {
                            Image(systemName: "xmark").font(.caption2.weight(.bold)).foregroundColor(Look.ink).frame(width: 24, height: 24).background(Look.line).clipShape(Circle())
                        }
                        .accessibilityLabel("Stop replying to " + t.name)
                    }
                    .padding(.leading, 12)
                } else {
                    Text(saved.isEmpty ? "Your comment" : "Posting as " + saved).font(.caption).foregroundColor(Look.soft).padding(.leading, 12)
                }
                if !images.isEmpty { PhotoAdder(images: $images, limit: images.count) }
                HStack(alignment: .bottom, spacing: 0) {
                    TextField("", text: $text, axis: .vertical)
                        .lineLimit(1...6)
                        .font(.body)
                        .focused($typing)
                        .padding(.vertical, 9)
                        .accessibilityLabel(target == nil ? "Your comment" : "Your reply")
                    PhotoIcon(images: $images, limit: 2)
                    Button { send() } label: {
                        Group {
                            if sending { ProgressView() } else { Image(systemName: "paperplane.fill").font(.system(size: 17, weight: .bold)).foregroundColor(ready ? .white : Look.soft.opacity(0.6)) }
                        }
                        .frame(width: 34, height: 34)
                        .background(ready && !sending ? Look.green : Color.clear)
                        .clipShape(Circle())
                    }
                    .buttonStyle(PressStyle())
                    .disabled(sending || !ready)
                    .padding(3)
                    .accessibilityLabel("Send")
                }
                .padding(.leading, 13)
                .background(Look.line.opacity(0.5))
                .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
                if saved.isEmpty {
                    Text("Display name (optional)").font(.caption.weight(.bold)).foregroundColor(Look.ink)
                    TextField("", text: $typed)
                        .padding(9)
                        .background(Color.white)
                        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                        .overlay(RoundedRectangle(cornerRadius: 12, style: .continuous).stroke(Look.line, lineWidth: 1))
                }
                if !problem.isEmpty { Text(problem).font(.footnote.weight(.semibold)).foregroundColor(.red) }
            }
        }
        .padding(.top, 2)
    }

    private var ready: Bool { text.trimmingCharacters(in: .whitespacesAndNewlines).count >= 2 || !images.isEmpty }

    // The checked comments, with what was just sent from this phone placed under the comment it answers.
    private func rows() -> [Reply] {
        var out = story.replies
        for m in mine {
            var r = m.reply
            if let at = out.firstIndex(where: { $0.id == m.parent }) {
                var end = at + 1
                while end < out.count && out[end].depth > out[at].depth { end += 1 }
                r.depth = out[at].depth + 1
                out.insert(r, at: end)
            } else {
                out.append(r)
            }
        }
        return out
    }

    private func send() {
        sending = true
        problem = ""
        let words = text.trimmingCharacters(in: .whitespacesAndNewlines), who = (saved.isEmpty ? typed : saved).trimmingCharacters(in: .whitespaces), item = story, parent = target?.id ?? "", shots = images
        Task {
            do {
                let id = try await item.thread()
                let pics = try await Pics.upload(shots)
                let aid = try await Site.reply(id, text: words, name: who, parent: parent, photos: pics)
                Account.keepName(who)
                Haptic.tap()
                mine.append((parent: parent, reply: Reply(id: aid, name: who.isEmpty ? "A neighbor" : who, text: words, waiting: true, local: shots)))
                text = ""
                images = []
                target = nil
                typing = false
                posted = true
                if saved.isEmpty && !who.isEmpty { saved = who }
            } catch {
                // The site no longer knows this sign-in: show the sign-in button. The words stay in the box.
                if error.localizedDescription.hasPrefix("Sign in") { account.signOut() }
                problem = error.localizedDescription
            }
            sending = false
        }
    }
}

// Helpful, Comment (Reply on a neighbor's post) and Share. Comments stay closed, with their number on the button, until it is tapped.
struct TalkBar: View {
    let story: Story
    @ObservedObject private var own = Mine.shared
    @State private var up: Int
    @State private var thanked = false
    @State private var writing = false
    @State private var open: Bool

    var readMore = false   // a news article in a list also gets a Read more button here

    init(story: Story, startOpen: Bool = false, readMore: Bool = false) {
        self.story = story
        self.readMore = readMore
        _up = State(initialValue: story.up)
        _open = State(initialValue: startOpen)
    }

    var body: some View {
        let word = "Comment"
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 6) {
                Button { thank() } label: { Self.pill(thanked ? "hand.thumbsup.fill" : "hand.thumbsup", up > 0 ? "\(up)" : "").frame(width: readMore ? 54 : 72) }
                    .buttonStyle(PressStyle()).disabled(thanked)
                    .accessibilityLabel(up > 0 ? "Helpful, \(up)" : "Helpful")
                Button { Haptic.tap(); withAnimation(.easeOut(duration: 0.2)) { open.toggle() } } label: { Self.pill(readMore ? "" : open ? "bubble.left.fill" : "bubble.left", story.replies.isEmpty ? word : word + " · \(story.replies.count)") }
                    .buttonStyle(PressStyle())
                ShareLink(item: story.shareURL) { Self.pill(readMore ? "" : "square.and.arrow.up", "Share") }
                    .buttonStyle(PressStyle())
                // A lost pet, a job or a request for help is there to be answered, so Message sits beside Comment. Other posts have it in their menu.
                if story.canMessage && ["pets", "jobs", "help"].contains(story.kind) && !own.ids.contains(String(story.id.dropFirst())) {
                    Button { Haptic.tap(); writing = true } label: { Self.pill("envelope", "Message") }
                        .buttonStyle(PressStyle())
                        .fullScreenCover(isPresented: $writing) { MessageCover(title: story.title, name: story.neighbor, who: story.who, post: String(story.id.dropFirst())) }
                }
                if readMore {
                    NavigationLink(value: Route.story(story)) { Self.pill("", "Read more", strong: true) }
                        .buttonStyle(PressStyle())
                }
            }
            if open { ThreadBox(story: story) }
        }
        .task { if story.canMessage { await own.load() } }
    }

    static func pill(_ symbol: String, _ words: String, strong: Bool = false) -> some View {
        HStack(spacing: 5) {
            if !symbol.isEmpty { Image(systemName: symbol).font(.caption.weight(.bold)) }
            if !words.isEmpty { Text(words).font(.footnote.weight(.bold)).lineLimit(1).minimumScaleFactor(0.8) }
        }
        .foregroundColor(strong ? .white : Look.ink)
        .frame(maxWidth: .infinity, minHeight: 38)
        .background(strong ? Look.green : Look.grey)
        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
    }

    private func thank() {
        Haptic.tap()
        thanked = true
        let item = self.story
        Task {
            if let id = try? await item.thread(), let n = try? await Site.thanks(id) { up = n } else { up += 1 }
        }
    }
}

// A Weather Service heads-up: only shown when there is an alert for Blythe or strong wind coming.
struct HeadsUpCard: View {
    let title: String
    let words: String
    var story: Story? = nil
    private static let red = Color(red: 0.86, green: 0.15, blue: 0.15)

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
        HStack(alignment: .top, spacing: 10) {
            Image(systemName: "exclamationmark.triangle.fill").font(.system(size: 17, weight: .bold)).foregroundColor(.white)
                .frame(width: 40, height: 40).background(Self.red).clipShape(Circle())
            VStack(alignment: .leading, spacing: 3) {
                Text("Weather Service · heads up for Blythe").font(.caption.weight(.bold)).foregroundColor(Color(red: 0.73, green: 0.11, blue: 0.11))
                Text(title).font(.headline).foregroundColor(Look.ink)
                if !words.isEmpty { Text(words).font(.subheadline).foregroundColor(Look.soft).fixedSize(horizontal: false, vertical: true) }
            }
            Spacer(minLength: 0)
        }
        if let s = story {
            TalkBar(story: s)
        }
        }
        .padding(14)
        .padding(.leading, 4)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(red: 1.0, green: 0.957, blue: 0.925))
        .overlay(alignment: .leading) { Rectangle().fill(Self.red).frame(width: 5) }
        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
    }
}

// The name a heads-up's comment thread goes by. It is worked out the same way as on the website, so both show the same comments.
enum HeadsKey {
    static func nws(_ id: String) -> String {
        var s = id
        if let r = s.range(of: "urn:oid:", options: .backwards) { s = String(s[r.upperBound...]) }
        s = s.replacingOccurrences(of: "[^A-Za-z0-9-]+", with: "-", options: .regularExpression)
        return "nws-" + String(s.suffix(70))
    }
    // Keyed to the calendar day and part of day the wind is forecast for.
    static func wind(day: String, part: String) -> String {
        let names = ["Sun", "Mon", "Tue", "Wed", "Thu", "Fri", "Sat"]
        var cal = Calendar(identifier: .gregorian)
        cal.timeZone = TimeZone(identifier: "UTC") ?? .current
        let now = Date().addingTimeInterval(-8 * 3600)
        let weekday = cal.component(.weekday, from: now) - 1
        var off = 0
        while off < 7 && names[(weekday + off) % 7] != day { off += 1 }
        if off == 7 { off = 0 }
        let f = DateFormatter()
        f.calendar = cal; f.timeZone = cal.timeZone; f.locale = Locale(identifier: "en_US_POSIX"); f.dateFormat = "yyyy-MM-dd"
        return "wind-" + f.string(from: now.addingTimeInterval(Double(off) * 86400)) + "-" + part
    }
}

// Right now in the valley: the live tiles, opened from the Today card.
struct NowSheet: View {
    @EnvironmentObject var nav: Nav
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                HStack {
                    Text("Right now in the valley").font(.title3.weight(.heavy)).foregroundColor(Look.ink)
                    Spacer()
                    Button { dismiss() } label: {
                        Image(systemName: "xmark").font(.subheadline.weight(.bold)).foregroundColor(Look.ink).frame(width: 34, height: 34).background(Look.line).clipShape(Circle())
                    }
                    .accessibilityLabel("Close")
                }
                DashGrid(title: "", onRoute: { r in
                    dismiss()
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) {
                        nav.tab = 0
                        nav.homePath.append(r)
                    }
                })
            }
            .padding(16)
            .padding(.bottom, 24)
        }
        .background(Look.page.ignoresSafeArea())
        .presentationDetents([.large])
    }
}

// More: every other part of the app.
struct MoreSheet: View {
    @EnvironmentObject var nav: Nav
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                HStack {
                    Text("Menu").font(.title3.weight(.heavy)).foregroundColor(Look.ink)
                    Spacer()
                    Button { dismiss() } label: {
                        Image(systemName: "xmark").font(.subheadline.weight(.bold)).foregroundColor(Look.ink).frame(width: 34, height: 34).background(Look.line).clipShape(Circle())
                    }
                    .accessibilityLabel("Close")
                }
                LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 8), count: 3), spacing: 8) {
                    place("News", "nav/nav-home") { dismiss(); nav.go(1) }
                    place("Calendar", "nav/bn-fun") { dismiss(); nav.go(2) }
                    place("Businesses", "nav/nav-services") { dismiss(); nav.go(4) }
                    place("Map", "hist/at-map") { open(.map) }
                    place("Roads", "nav/era-freeway") { open(.roads) }
                    place("Lost pets", "nav/dir-pets") { open(.pets) }
                    place("Jobs", "nav/jobs") { open(.jobs) }
                    place("Safety", "nav/dir-emerg") { open(.safety) }
                    place("Search", "nav/papers") { open(.search) }
                    place("History", "hist/p-car") { dismiss(); nav.showHistory() }
                    place("New in Town", "nav/nav-explore") { dismiss(); nav.showExplore("new") }
                    place("About Blythe", "nav/bn-people") { dismiss(); nav.showExplore("learn") }
                }
            }
            .padding(16)
            .padding(.bottom, 24)
        }
        .background(Look.page.ignoresSafeArea())
        .presentationDetents([.large])
    }

    private func open(_ r: Route) {
        dismiss()
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) {
            nav.tab = 0
            nav.homePath.append(r)
        }
    }

    private func place(_ title: String, _ photo: String, _ action: @escaping () -> Void) -> some View {
        Button { Haptic.tap(); action() } label: { PicTile(words: title, photo: photo, height: 82) }.buttonStyle(PressStyle())
    }
}
