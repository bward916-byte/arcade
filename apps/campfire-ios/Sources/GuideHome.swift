import SwiftUI
import CoreLocation

// The guide's front page, sent by the site with the guide: groups of tiles, each one a page. A page added on the
// website shows up here too, with no new version of the app.
struct GuideGroup: Codable, Hashable {
    let name: String
    let color: String           // "#c2431a"
    let items: [GuidePage]
    var tint: Color { GuideLook.hex(color) }
}

struct GuidePage: Codable, Hashable, Identifiable {
    struct Filter: Codable, Hashable {
        let name: String
        let match: String       // a pattern tested against the place's name, text and menu
        var any: Bool?          // true when capitals do not matter
    }
    let id: String
    let title: String
    let icon: String            // the website's icon name; the app ships the same drawings as ic-<name>
    var sub: String?            // the small line on the tile
    var noun: String?           // or a count of the places, with this word
    let lists: [String]         // the guide lists it shows
    var extra: [String]?        // lists that belong to the page but not to its count
    var web: String?            // a page that opens from the website
    var note: String?
    var art: Bool?              // it has a moving scene in page-art
    var filters: [Filter]?
}

enum GuideLook {
    static let night = hex("#2c2350"), gold = hex("#ffb35c"), ink = hex("#1b1a22"), late = hex("#2f3566")
    static func hex(_ raw: String) -> Color {
        let v = Int(raw.dropFirst(), radix: 16) ?? 0x0a6f69
        return Color(red: Double(v >> 16 & 255) / 255, green: Double(v >> 8 & 255) / 255, blue: Double(v & 255) / 255)
    }
}

// The website's own icon, or a plain building when this version of the app does not have it yet.
struct GuideIcon: View {
    let name: String
    var body: some View {
        Image(UIImage(named: "ic-" + name) == nil ? "ic-town" : "ic-" + name).resizable().scaledToFit().accessibilityHidden(true)
    }
}

extension GuideData {
    // "18 places", or the page's own small line.
    func line(_ page: GuidePage) -> String {
        if let sub = page.sub { return sub }
        let counted = lists.filter { page.lists.contains($0.id) && !(page.extra ?? []).contains($0.id) }
        return page.count(counted.reduce(0) { $0 + $1.cards.count })
    }
    func spot(_ title: String) -> CLLocationCoordinate2D? {
        guard let s = spots?[title], s.count == 2 else { return nil }
        return CLLocationCoordinate2D(latitude: s[0], longitude: s[1])
    }
}

extension GuidePage {
    func count(_ n: Int) -> String {
        guard let noun else { return n == 1 ? "1 listing" : "\(n) listings" }
        return n == 1 && noun.hasSuffix("s") ? "1 " + noun.dropLast() : "\(n) " + noun
    }
}

// One tile: a coloured icon, the name and a small line.
struct GuideTile: View {
    let page: GuidePage
    let tint: Color
    let line: String
    let open: (GuidePage) -> Void

    var body: some View {
        Button { open(page) } label: {
            VStack(spacing: 5) {
                GuideIcon(name: page.icon).frame(width: 23, height: 23).foregroundColor(.white)
                    .frame(width: 40, height: 40).background(tint).clipShape(RoundedRectangle(cornerRadius: 11, style: .continuous))
                Text(page.title).font(.footnote.weight(.bold)).foregroundColor(.primary)
                    .multilineTextAlignment(.center).lineLimit(3).minimumScaleFactor(0.85).fixedSize(horizontal: false, vertical: true)
                Text(line).font(.caption).foregroundColor(.secondary).multilineTextAlignment(.center).lineLimit(2).minimumScaleFactor(0.85)
            }
            .padding(.horizontal, 5).padding(.vertical, 10)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
            .background(Theme.card)
            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous).stroke(Color.black.opacity(0.13)))
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isButton)
    }
}

// Tiles three across, or two when the phone's text is set very large.
struct GuideTiles: View {
    let pages: [GuidePage]
    let tint: (GuidePage) -> Color
    let line: (GuidePage) -> String
    let open: (GuidePage) -> Void
    @Environment(\.dynamicTypeSize) private var size

    var body: some View {
        let column = GridItem(.flexible(), spacing: 9, alignment: .top)
        LazyVGrid(columns: Array(repeating: column, count: size.isAccessibilitySize ? 2 : 3), spacing: 9) {
            ForEach(pages) { GuideTile(page: $0, tint: tint($0), line: line($0), open: open) }
        }
    }
}

// Where the guide can go from its front page.
enum GuideStop: Hashable { case page(String), helpers, questions }

struct WebStop: Identifiable {
    let url: URL
    var id: String { url.absoluteString }
}

struct GuideView: View {
    @EnvironmentObject private var guide: GuideStore
    @ObservedObject private var account = TrackAccount.shared
    @State private var path: [GuideStop] = GuideView.demo
    @State private var search = ProcessInfo.processInfo.arguments.contains("-demo-menu") ? "calamari" : ""
    @State private var accounting = false
    @State private var about = false
    @State private var suggesting = false
    @State private var arriving = false
    @State private var web: WebStop?
    @FocusState private var typing: Bool

    // The build's own screenshots open a page straight away.
    private static var demo: [GuideStop] {
        let args = ProcessInfo.processInfo.arguments
        for (arg, page) in [("camping", "camping"), ("areamap", "camping"), ("photos", "photos"), ("eat", "eat"), ("eatmap", "eat"), ("emergency", "emergency")] where args.contains("-demo-" + arg) { return [.page(page)] }
        return []
    }

    private var groups: [GuideGroup] { guide.data?.pages ?? [] }
    private var asked: String { search.trimmingCharacters(in: .whitespaces) }

    private func open(_ page: GuidePage) {
        typing = false
        if page.id == "events" {
            NotificationCenter.default.post(name: GatherAsk.note, object: nil)
        } else if let link = page.web, let url = URL(string: Region.current.base.absoluteString + link) {
            web = WebStop(url: url)
        } else {
            path = [.page(page.id)]
        }
    }
    private func calendar() {
        UserDefaults.standard.set("calendar", forKey: "eventsPart")
        NotificationCenter.default.post(name: GatherAsk.note, object: nil)
    }

    var body: some View {
        NavigationStack(path: $path) {
            ScrollViewReader { proxy in
                ScrollView {
                    VStack(alignment: .leading, spacing: 16) {
                        searchRow
                        if guide.data == nil { waiting } else if asked.isEmpty { front } else { GuideResults(asked: asked, open: open) }
                        Button { suggesting = true } label: { Label("Suggest a fix or a missing place", systemImage: "square.and.pencil") }
                            .buttonStyle(WideButton(strong: false)).padding(.top, 6)
                        Text("No account needed. Each suggestion is checked before the guide changes.").font(.footnote).foregroundColor(.secondary).id("end")
                    }
                    .padding(.horizontal, 16).padding(.top, 6).padding(.bottom, 24)
                }
                .task(id: guide.data?.pages?.count) {
                    if guide.data != nil, ProcessInfo.processInfo.arguments.contains("-demo-guidelow") {
                        try? await Task.sleep(nanoseconds: 2_000_000_000)
                        proxy.scrollTo("end", anchor: .bottom)
                    }
                }
            }
            .scrollDismissesKeyboard(.interactively)
            .background(Theme.page)
            .overlay(alignment: .top) {
                // The tiles scroll under this strip, not behind the clock.
                Color.clear.frame(height: 0).frame(maxWidth: .infinity).background(Theme.page.ignoresSafeArea(edges: .top))
            }
            .navigationTitle("Guide")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar(.hidden, for: .navigationBar)
            .refreshable { await guide.load() }
            .navigationDestination(for: GuideStop.self) { stop in
                switch stop {
                case .page(let id): GuidePageView(id: id, path: $path, open: open, calendar: calendar, arriving: $arriving)
                case .helpers: HelpersPage()
                case .questions: QuestionsView()
                }
            }
        }
        .sheet(isPresented: $about) { AboutView() }
        .sheet(isPresented: $accounting) { AccountSheet() }
        .sheet(isPresented: $suggesting) { SuggestSheet() }
        .sheet(item: $web) { SafariView(url: $0.url).ignoresSafeArea() }
        .sheet(isPresented: $arriving) {
            if let late = guide.data?.late { LateView(late: late, weather: guide.data?.weather) { find($0) } }
        }
        .task(id: guide.data?.late != nil) {
            if guide.data?.late != nil, ProcessInfo.processInfo.arguments.contains("-demo-late") { arriving = true }
        }
    }

    // The late-arrivals page asks for "RV parks" or "Motels"; nothing to find means the emergency page, where the GPS card is.
    private func find(_ name: String) {
        if name.isEmpty { path = [.page("emergency")]; return }
        let all = groups.flatMap { $0.items }
        if let page = all.first(where: { $0.title.lowercased().hasPrefix(name.lowercased()) }) { open(page) } else { path = []; search = name }
    }

    private var searchRow: some View {
        HStack(alignment: .bottom, spacing: 10) {
            HStack(spacing: 6) {
                TextField("", text: $search).autocorrectionDisabled().submitLabel(.search).focused($typing)
                if !search.isEmpty {
                    Button { search = "" } label: { Image(systemName: "xmark.circle.fill").font(.title3).foregroundColor(.secondary) }
                        .buttonStyle(.plain).accessibilityLabel("Clear the search")
                }
            }
            .padding(.horizontal, 12).frame(height: 44)
            .background(Theme.card, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 12, style: .continuous).stroke(Color.black.opacity(0.45)))
            .labeled("Search the guide")
            round(account.signedIn ? "person.crop.circle.badge.checkmark" : "person", account.signedIn ? "Your account, signed in" : "Your account, sign in") { accounting = true }
            round("info.circle", "About this app") { about = true }
        }
    }

    private func round(_ symbol: String, _ label: String, _ action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: symbol).font(.title3.weight(.semibold)).foregroundColor(Theme.primary)
                .frame(width: 44, height: 44).background(Theme.soft).clipShape(Circle())
        }
        .buttonStyle(.plain).accessibilityLabel(label)
    }

    @ViewBuilder private var waiting: some View {
        if guide.failed {
            Text("The guide did not load. Check your signal and pull down to try again.").foregroundColor(.secondary)
        } else {
            ProgressView().frame(maxWidth: .infinity).padding(.vertical, 40)
        }
    }

    @ViewBuilder private var front: some View {
        DesertBanner(title: Region.current.guideTitle, subtitle: "", height: 116)
        HStack(spacing: 10) {
            quick("Am I on BLM land?", "scope", Theme.primary) { LandAsk.go() }
            if guide.data?.late != nil { quick("Arriving late?", "moon.stars.fill", GuideLook.late) { arriving = true } }
        }
        .fixedSize(horizontal: false, vertical: true)
        TodayCard(shows: (guide.data?.shows ?? []) + (guide.data?.calendar ?? []), open: calendar)
        helpers
        ForEach(groups, id: \.name) { group in
            VStack(alignment: .leading, spacing: 8) {
                Text(group.name).font(.title3.weight(.bold)).accessibilityAddTraits(.isHeader)
                GuideTiles(pages: group.items, tint: { _ in group.tint }, line: { guide.data?.line($0) ?? "" }, open: open)
            }
        }
    }

    private func quick(_ title: String, _ symbol: String, _ tint: Color, _ action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 9) {
                Image(systemName: symbol).font(.title3.weight(.semibold))
                Text(title).font(.subheadline.weight(.bold)).multilineTextAlignment(.leading).fixedSize(horizontal: false, vertical: true)
            }
            .foregroundColor(.white)
            .padding(.horizontal, 10).padding(.vertical, 8)
            .frame(maxWidth: .infinity, minHeight: 58, maxHeight: .infinity)
            .background(tint).clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
        }
        .buttonStyle(.plain)
    }

    private var helpers: some View {
        Button { path = [.helpers] } label: {
            HStack(spacing: 12) {
                GuideIcon(name: "heart").frame(width: 25, height: 25).foregroundColor(.white)
                    .frame(width: 44, height: 44).background(Theme.accent).clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                VStack(alignment: .leading, spacing: 2) {
                    Text("Camp Helpers").font(.headline).foregroundColor(.primary)
                    Text("Campers and locals who can help").font(.footnote).foregroundColor(.secondary)
                }
                Spacer(minLength: 0)
                Image(systemName: "chevron.right").font(.footnote.weight(.bold)).foregroundColor(.secondary)
            }
            .padding(11).background(Theme.card).clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous).stroke(Color.black.opacity(0.13)))
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}

// What the search finds: the pages whose name fits, then every place or card that mentions it.
struct GuideResults: View {
    let asked: String
    let open: (GuidePage) -> Void
    @EnvironmentObject private var guide: GuideStore

    private struct Found: Identifiable {
        let id: String
        let label: String
        let items: [PlaceItem]
    }
    private struct Hits {
        var pages: [GuidePage] = []
        var lists: [Found] = []
    }

    private var hits: Hits {
        guard let data = guide.data else { return Hits() }
        let finder = GuideSearch(asked, syn: data.syn ?? [], stop: data.stop ?? [])
        let plain = asked.lowercased()
        func fits(_ words: String) -> Bool { finder.isEmpty ? words.lowercased().contains(plain) : finder.matches(words) }
        var out = Hits()
        for page in (data.pages ?? []).flatMap({ $0.items }) {
            let weather = page.id == "weather" ? (data.weather?.searchText ?? "") : ""
            if fits(page.title + " " + weather) { out.pages.append(page) }
        }
        for list in data.lists {
            var items: [PlaceItem] = []
            for (i, card) in list.cards.enumerated() {
                let words = card.title + " " + card.text + " " + list.label + " " + (card.menu?.words ?? "")
                if fits(words) { items.append(PlaceItem(list: list, index: i, card: card, at: data.spot(card.title), number: nil)) }
            }
            if !items.isEmpty { out.lists.append(Found(id: list.id, label: list.label, items: items)) }
        }
        return out
    }

    private func tint(_ page: GuidePage) -> Color {
        guide.data?.pages?.first { $0.items.contains(page) }?.tint ?? Theme.primary
    }

    var body: some View {
        let found = hits
        LazyVStack(alignment: .leading, spacing: 10) {
            if found.pages.isEmpty && found.lists.isEmpty {
                Text("Nothing in the guide matches.").foregroundColor(.secondary)
            }
            if !found.pages.isEmpty {
                GuideTiles(pages: found.pages, tint: tint, line: { guide.data?.line($0) ?? "" }, open: open)
            }
            ForEach(found.lists) { list in
                Text(list.label).font(.headline).padding(.top, 6).accessibilityAddTraits(.isHeader)
                ForEach(list.items) { PlaceCard(item: $0, tint: Theme.accent) }
            }
        }
    }
}

// Every Camp Helpers listing.
struct HelpersPage: View {
    var body: some View {
        List { HelpersSection() }
            .scrollContentBackground(.hidden).background(Theme.page)
            .navigationTitle("Camp Helpers").navigationBarTitleDisplayMode(.inline)
            .toolbar(.visible, for: .navigationBar)
    }
}
