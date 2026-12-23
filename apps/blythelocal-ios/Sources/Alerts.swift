import SwiftUI

// Which alerts have been seen and read. "Seen" clears the number on the bell when the list opens; "read" clears the blue dot
// on one alert when it is tapped. A signed-in person's marks are kept with the account, so the app and the website agree.
@MainActor
final class BellMarks: ObservableObject {
    static let shared = BellMarks()
    @Published private(set) var read: [String]
    @Published private(set) var seen: [String]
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

    func isRead(_ i: FeedItem) -> Bool { read.contains(i.bellId) || (!i.isHeadsUp && i.ts <= from) }
    func isNew(_ i: FeedItem) -> Bool { !seen.contains(i.bellId) && !isRead(i) }

    func keep(read r: [String] = [], seen s: [String] = []) {
        let a = Self.join(read, r), b = Self.join(seen, s + r)
        if a != read { read = a }
        if b != seen { seen = b }
        save()
    }

    // Sends this phone's marks to the account and takes back what was read elsewhere.
    func sync() async {
        let key = Keychain.read("memberKey")
        if key.isEmpty || Demo.on { return }
        guard let got = try? await Site.post("/api/me/bell", ["key": key, "read": read, "seen": seen]) else { return }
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

    // Weather, roads and safety from the last week, with what is active now on top.
    static func bell(_ items: [FeedItem], mine: Set<String>) -> [FeedItem] {
        let since = Date().timeIntervalSince1970 * 1000 - 7 * 86400000
        let list = items.filter { $0.topic == "roads" && ($0.isHeadsUp || $0.ts > since) && !mine.contains($0.bellId)
            && $0.bellId.range(of: "^wx[0-9a-f]{30}$", options: .regularExpression) == nil }   // the Weather Service card already says it
        return Array((list.filter { $0.isHeadsUp } + list.filter { !$0.isHeadsUp }).prefix(40))
    }
}

// The list that drops down from the bell.
struct AlertsPanel: View {
    let items: [FeedItem]
    let open: (FeedItem) -> Void
    let seeAll: () -> Void
    let close: () -> Void
    @ObservedObject private var marks = BellMarks.shared
    @State private var onlyUnread = false
    // The ones that were new when the list opened stay under New until it closes.
    @State private var fresh: Set<String> = []
    private static let blue = Color(red: 0.09, green: 0.47, blue: 0.95)

    var body: some View {
        let shown = items.filter { !onlyUnread || !marks.isRead($0) }
        let new = shown.filter { fresh.contains($0.bellId) }, earlier = shown.filter { !fresh.contains($0.bellId) }
        VStack(alignment: .leading, spacing: 0) {
            HStack(spacing: 10) {
                Text("Alerts").font(.title2.weight(.heavy)).foregroundColor(Look.ink).accessibilityAddTraits(.isHeader)
                Spacer(minLength: 0)
                if items.contains(where: { !marks.isRead($0) }) {
                    Button { Haptic.tap(); marks.keep(read: items.map { $0.bellId }); send() } label: { pill("Mark all as read", on: false) }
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
        .onChange(of: items.map { $0.bellId }) { _ in look() }
        .task { await marks.sync() }
    }

    // Opening the list clears the number on the bell; each alert keeps its blue dot until it is tapped.
    private func look() {
        let came = items.filter { marks.isNew($0) }.map { $0.bellId }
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

    private func row(_ item: FeedItem) -> some View {
        let unread = !marks.isRead(item), it = Self.parts(item)
        return Button { Haptic.tap(); marks.keep(read: [item.bellId]); send(); open(item) } label: {
            HStack(alignment: .top, spacing: 11) {
                Image(systemName: it.symbol).font(.system(size: 17, weight: .bold)).foregroundColor(.white)
                    .frame(width: 42, height: 42).background(it.color).clipShape(Circle())
                VStack(alignment: .leading, spacing: 2) {
                    Text(verbatim: it.title).font(.subheadline.weight(unread ? .bold : .medium)).foregroundColor(Look.ink).lineLimit(3)
                    if !it.line.isEmpty { Text(verbatim: it.line).font(.footnote).foregroundColor(Look.soft).lineLimit(2) }
                    (item.isHeadsUp ? Text("Active now") : Text(verbatim: Site.ago(item.ts)))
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

    private static func parts(_ item: FeedItem) -> (symbol: String, color: Color, title: String, line: String) {
        switch item {
        case .heads(_, let title, let words, _):
            return ("exclamationmark.triangle.fill", Color(red: 0.86, green: 0.15, blue: 0.15), title, words)
        case .story(let s):
            let body = s.body.replacingOccurrences(of: "\n", with: " ")
            if !s.neighbor.isEmpty { return ("shield.fill", Color(red: 0.73, green: 0.11, blue: 0.11), s.neighbor, s.title.isEmpty ? body : s.title) }
            let t = Topic.of(s)
            return (t.symbol, t.color, s.title.replacingOccurrences(of: #"^CHP report\s*[·:-]?\s*"#, with: "", options: [.regularExpression, .caseInsensitive]), body)
        default:
            return ("bell.fill", Look.clay, "", "")
        }
    }
}
