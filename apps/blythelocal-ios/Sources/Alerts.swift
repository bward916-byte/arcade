import SwiftUI

// Which alerts have been seen and read. "Seen" clears the number on the bell when the list opens; "read" clears the blue dot
// on one alert when it is tapped. A signed-in person's marks are kept with the account, so the app and the website agree.
@MainActor
final class BellMarks: ObservableObject {
    static let shared = BellMarks()
    @Published private(set) var read: [String]
    @Published private(set) var seen: [String]
    // Comments and likes on this person's own posts, newest first.
    @Published private(set) var mine: [BellRow] = []
    // Alerts older than this count as read, so a first look doesn't open on a pile of old reports.
    let from: Double

    private init() {
        let d = UserDefaults.standard, now = Date().timeIntervalSince1970 * 1000
        // Marks kept by an earlier version of the app had a letter in front of each id.
        let old = (d.string(forKey: "bl_bellids") ?? "").split(separator: "\n").map { String($0.dropFirst()) }
        read = d.stringArray(forKey: "bl_bellread") ?? old
        seen = d.stringArray(forKey: "bl_bellseenids") ?? old
        var start = d.double(forKey: "bl_bellfrom")
        if start == 0 { start = d.double(forKey: "bl_bellseen") }
        if start == 0 { start = now - 86400000 }
        from = start
        d.set(start, forKey: "bl_bellfrom")
        save()
    }

    private func save() {
        UserDefaults.standard.set(read, forKey: "bl_bellread")
        UserDefaults.standard.set(seen, forKey: "bl_bellseenids")
    }

    private static func join(_ a: [String], _ b: [String]) -> [String] {
        var have = Set(a), out = a
        for x in b where have.insert(x).inserted { out.append(x) }
        return Array(out.suffix(400))
    }

    func isRead(_ i: BellRow) -> Bool { read.contains(i.id) || (!i.now && i.ts <= from) }
    func isNew(_ i: BellRow) -> Bool { !seen.contains(i.id) && !isRead(i) }

    func keep(read r: [String] = [], seen s: [String] = []) {
        let a = Self.join(read, r), b = Self.join(seen, s + r)
        if a != read { read = a }
        if b != seen { seen = b }
        save()
    }

    // Sends this phone's marks to the account and takes back what was read elsewhere.
    func sync() async {
        let key = Keychain.read("memberKey")
        if Demo.screen == "alerts" {
            let now = Date().timeIntervalSince1970 * 1000
            mine = [BellRow(note: ["id": "re-demo", "kind": "reply", "name": "Marco", "text": "I can take two dozen Saturday morning.", "ts": now - 600_000]),
                    BellRow(note: ["id": "li-demo-3", "kind": "like", "count": 3, "on": "Duck eggs this week, five dollars a dozen", "ts": now - 1_500_000])]
            return
        }
        if key.isEmpty { mine = [] }
        if key.isEmpty || Demo.on { return }
        guard let got = try? await Site.post("/api/me/bell", ["key": key, "read": read, "seen": seen, "held": true]) else { return }
        mine = (got["mine"] as? [[String: Any]] ?? []).map { BellRow(note: $0) }
        keep(read: got["read"] as? [String] ?? [], seen: got["seen"] as? [String] ?? [])
    }
}

extension FeedItem {
    // The same id the website uses for this alert.
    var bellId: String {
        // A neighbor's post carries one more letter in front of its id here.
        if case .story(let s) = self, !s.neighbor.isEmpty { return String(s.id.dropFirst()) }
        return String(id.dropFirst())
    }

}

// Only news that someone may need to act on rings the bell: crashes, closures, fires, evacuations, outages and warnings.
// The daily forecast, records, meetings and court stories stay in the feed. The website has the same list, by the name RING.
enum Rings {
    private static let sure = #"\b(crash(es)?|collision|rollover|wreck|evacuat\w+|evacuaci\w+|choque|accidente|wildfire|(brush|grass) fire|incendio|shelter in place|boil[- ]water|amber alert|power outage|apag[oó]n|shooting|tiroteo|hazmat|road ?work|lane closures?|cierres?|(flood|freeze|wind|heat|storm|tornado|fire weather|red flag|dust) (watch|warning|advisory))\b"#
    private static let shut = #"\b(roads?|lanes?|ramps?|bridge|highway|freeway|hwy|i-?10|us[- ]?95|exit|street|avenue|schools?)\b.*\b(clos(ed|es|ing|ures?)|shut|blocked|detour)\b|\b(clos(ed|es|ing|ures?)|shut|blocked|detour)\b.*\b(roads?|lanes?|ramps?|bridge|highway|freeway|hwy|i-?10|us[- ]?95|exit|street|avenue|schools?)\b"#
    private static let maybe = #"\b(fires?|emergency|missing|scams?|estafa|warning|advertencia)\b"#
    private static let routine = #"\b(department|departamento|chief|station|budget|presupuesto|awards?|audit|study|training|meeting|reuni[oó]n|committee|hiring|plans?)\b"#
    private static let never = #"\b(sentenced|convicted|trial|pleads?|statistics|anniversary|records?|registros|forecast|pron[oó]stico|lawsuit|grants?)\b"#

    static func on(_ item: FeedItem) -> Bool {
        guard case .story(let s) = item, s.neighbor.isEmpty else { return item.topic == "roads" }
        func has(_ rx: String) -> Bool { s.title.range(of: rx, options: [.regularExpression, .caseInsensitive]) != nil }
        if has("^CHP report\\b") { return true }
        return !has(never) && (has(sure) || has(shut) || (has(maybe) && !has(routine)))
    }
}

// One line in the bell's list: a weather, road or safety alert, or a comment or likes on one of this person's own posts.
struct BellRow: Identifiable {
    let id: String
    let ts: Double
    var now = false            // a Weather Service heads-up that is in effect
    var symbol = "bell.fill"
    var color = Look.clay
    var title = ""
    var line = ""
    var item: FeedItem? = nil  // the alert it opens
    var page = ""              // or the post it opens, as the website names it

    init(item i: FeedItem) {
        id = i.bellId; ts = i.ts; now = i.isHeadsUp; item = i
        switch i {
        case .heads(_, let t, let words, _):
            symbol = "exclamationmark.triangle.fill"; color = Color(red: 0.86, green: 0.15, blue: 0.15); title = t; line = words
        case .story(let s):
            let body = s.body.replacingOccurrences(of: "\n", with: " ")
            if !s.neighbor.isEmpty {
                symbol = "shield.fill"; color = Color(red: 0.73, green: 0.11, blue: 0.11); title = s.neighbor; line = s.title.isEmpty ? body : s.title
            } else {
                let t = Topic.of(s)
                symbol = t.symbol; color = t.color; line = body
                title = s.title.replacingOccurrences(of: #"^CHP report\s*[·:-]?\s*"#, with: "", options: [.regularExpression, .caseInsensitive])
            }
        default: break
        }
    }

    init(note d: [String: Any]) {
        func text(_ k: String) -> String { d[k] as? String ?? "" }
        id = text("id"); ts = (d["ts"] as? NSNumber)?.doubleValue ?? 0; page = text("page")
        if text("kind") == "held" {
            // One of your own listings or posts was held by the check. It is not in the feed, so the line itself says which one and why.
            let listing = text("what") == "listing"
            page = ""
            symbol = "shield.fill"; color = Color(red: 0.73, green: 0.11, blue: 0.11)
            title = Spanish.on ? (listing ? "Tu anuncio no se muestra a los demás" : "Tu publicación no se muestra a los demás") : (listing ? "Your listing is not shown to others" : "Your post is not shown to others")
            line = [text("on"), text("why")].filter { !$0.isEmpty }.joined(separator: " · ")
        } else if text("kind") == "like" {
            let n = (d["count"] as? NSNumber)?.intValue ?? 1
            symbol = "hand.thumbsup.fill"; color = Color(red: 0.09, green: 0.39, blue: 0.77); line = text("on")
            title = Spanish.on ? (n == 1 ? "A alguien le gustó tu publicación" : "A \(n) personas les gustó tu publicación") : (n == 1 ? "Someone liked your post" : "\(n) people liked your post")
        } else {
            let who = text("name").isEmpty ? (Spanish.on ? "Un vecino" : "A neighbor") : text("name")
            symbol = "bubble.left.fill"; color = Color(red: 0.06, green: 0.46, blue: 0.43)
            title = who + (Spanish.on ? " comentó en tu publicación" : " commented on your post")
            line = text("text").isEmpty ? (Spanish.on ? "Envió una foto" : "Sent a photo") : text("text")
        }
    }

    // What is active now on top, then everything else from newest to oldest. Alerts go back a week.
    static func all(_ items: [FeedItem], mine: Set<String>, own: [BellRow]) -> [BellRow] {
        let since = Date().timeIntervalSince1970 * 1000 - 7 * 86400000
        let list = items.filter { Rings.on($0) && ($0.isHeadsUp || $0.ts > since) && !mine.contains($0.bellId)
            && $0.bellId.range(of: "^wx[0-9a-f]{30}$", options: .regularExpression) == nil }   // the Weather Service card already says it
            .map { BellRow(item: $0) }
        let rest = (list.filter { !$0.now } + own).sorted { $0.ts > $1.ts }
        return Array((list.filter { $0.now } + rest).prefix(40))
    }
}

// The list that drops down from the bell.
struct AlertsPanel: View {
    let items: [BellRow]
    let open: (BellRow) -> Void
    let seeAll: () -> Void
    let close: () -> Void
    @ObservedObject private var marks = BellMarks.shared
    @State private var onlyUnread = false
    // The ones that were new when the list opened stay under New until it closes.
    @State private var fresh: Set<String> = []
    private static let blue = Color(red: 0.09, green: 0.47, blue: 0.95)

    var body: some View {
        let shown = items.filter { !onlyUnread || !marks.isRead($0) }
        let new = shown.filter { fresh.contains($0.id) }, earlier = shown.filter { !fresh.contains($0.id) }
        VStack(alignment: .leading, spacing: 0) {
            HStack(spacing: 10) {
                Text("Alerts").font(.title2.weight(.heavy)).foregroundColor(Look.ink).accessibilityAddTraits(.isHeader)
                Spacer(minLength: 0)
                if items.contains(where: { !marks.isRead($0) }) {
                    Button { Haptic.tap(); marks.keep(read: items.map { $0.id }); send(); close() } label: { pill("Mark all as read", on: false) }
                }
                Button { close() } label: {
                    Image(systemName: "xmark").font(.subheadline.weight(.bold)).foregroundColor(Look.ink)
                        .frame(width: 34, height: 34).background(Look.grey).clipShape(Circle())
                }
                .accessibilityLabel("Close")
            }
            .padding(.horizontal, 14).padding(.top, 12)
            HStack(spacing: 8) {
                Button { Haptic.tap(); onlyUnread = false } label: { pill("All alerts", on: !onlyUnread) }
                    .accessibilityAddTraits(onlyUnread ? [] : .isSelected)
                Button { Haptic.tap(); onlyUnread = true } label: { pill("Unread", on: onlyUnread) }
                    .accessibilityAddTraits(onlyUnread ? .isSelected : [])
            }
            .padding(.horizontal, 14).padding(.vertical, 10)
            ScrollView {
                LazyVStack(alignment: .leading, spacing: 2) {
                    if shown.isEmpty {
                        (onlyUnread ? Text("You have read them all.") : Text("Nothing right now. The bell lights up when something comes in."))
                            .font(.subheadline).foregroundColor(Look.soft).padding(10)
                    }
                    if !new.isEmpty { heading("New") }
                    ForEach(new) { row($0) }
                    if !new.isEmpty && !earlier.isEmpty { heading("Earlier") }
                    ForEach(earlier) { row($0) }
                }
                .padding(.horizontal, 6).padding(.bottom, 6)
            }
            Rectangle().fill(Look.line).frame(height: 1)
            Button { seeAll() } label: {
                Text("See all in the feed").font(.subheadline.weight(.semibold)).foregroundColor(.white)
                    .frame(maxWidth: .infinity).padding(.vertical, 11).background(Look.green).clipShape(Capsule())
            }
            .padding(.horizontal, 14).padding(.vertical, 10)
        }
        .buttonStyle(PressStyle())
        .background(Look.card)
        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous).stroke(Look.line, lineWidth: 1))
        .shadow(color: .black.opacity(0.28), radius: 18, y: 8)
        .accessibilityAction(.escape) { close() }
        .onAppear { look() }
        .onChange(of: items.map { $0.id }) { _ in look() }
        .task { await marks.sync() }
    }

    // Opening the list clears the number on the bell; each alert keeps its blue dot until it is tapped.
    private func look() {
        let came = items.filter { marks.isNew($0) }.map { $0.id }
        if came.isEmpty { return }
        fresh.formUnion(came)
        marks.keep(seen: came)
        send()
    }
    private func send() { Task { await marks.sync() } }

    private func heading(_ words: LocalizedStringKey) -> some View {
        Text(words).font(.subheadline.weight(.bold)).foregroundColor(Look.ink).padding(.horizontal, 8).padding(.top, 8).padding(.bottom, 2)
    }

    private func pill(_ words: LocalizedStringKey, on: Bool) -> some View {
        Text(words).font(.footnote.weight(.semibold)).foregroundColor(on ? .white : Look.ink)
            .padding(.vertical, 8).padding(.horizontal, 13).background(on ? Look.green : Look.grey).clipShape(Capsule())
    }

    private func row(_ item: BellRow) -> some View {
        let unread = !marks.isRead(item)
        return Button { Haptic.tap(); marks.keep(read: [item.id]); send(); open(item) } label: {
            HStack(alignment: .top, spacing: 11) {
                Image(systemName: item.symbol).font(.system(size: 17, weight: .bold)).foregroundColor(.white)
                    .frame(width: 42, height: 42).background(item.color).clipShape(Circle())
                VStack(alignment: .leading, spacing: 2) {
                    Text(verbatim: item.title).font(.subheadline.weight(unread ? .bold : .medium)).foregroundColor(Look.ink).lineLimit(3)
                    if !item.line.isEmpty { Text(verbatim: item.line).font(.footnote).foregroundColor(Look.soft).lineLimit(2) }
                    (item.now ? Text("Active now") : Text(verbatim: Site.ago(item.ts)))
                        .font(.caption.weight(unread ? .bold : .regular)).foregroundColor(unread ? Self.blue : Look.soft)
                }
                .multilineTextAlignment(.leading)
                Spacer(minLength: 0)
                if unread { Circle().fill(Self.blue).frame(width: 12, height: 12).frame(maxHeight: .infinity).accessibilityLabel("Unread") }
            }
            .padding(9)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(unread ? Color(red: 0.91, green: 0.945, blue: 0.985) : Color.clear)
            .clipShape(RoundedRectangle(cornerRadius: 11, style: .continuous))
            .contentShape(Rectangle())
        }
    }
}
