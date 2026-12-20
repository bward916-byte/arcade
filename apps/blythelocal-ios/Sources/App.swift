import SwiftUI
import UIKit

@main
struct BlytheLocalApp: App {
    @StateObject private var store = Store()
    @StateObject private var account = Account()
    @StateObject private var nav = Nav()
    @Environment(\.scenePhase) private var phase
    @AppStorage("appLang") private var appLang = ""   // "", "en" or "es": the language chosen in the app

    init() { Look.dressSwitches() }

    var body: some Scene {
        WindowGroup {
            RootView()
                .onAppear { nav.openDemoScreen() }
                .onChange(of: phase) { now in
                    if now == .active { Task { await account.loadInbox(); await store.load() } }
                }
                .tint(Look.green)
                .environmentObject(store)
                .environmentObject(account)
                .environmentObject(nav)
                .preferredColorScheme(.light)
                // A language chosen in the app wins over the phone's. Every screen is drawn again when it changes.
                .environment(\.locale, appLang.isEmpty ? Locale.current : Locale(identifier: appLang == "es" ? "es" : "en"))
                .id(appLang)
                .onChange(of: appLang) { _ in Task { await store.load() } }
        }
    }
}

// What can be posted from the plus button.
enum Posting: String, Identifiable {
    case menu, listing, news, event, petLost, petFound, job, help
    var id: String { rawValue }
}

// Which tab is showing, what is pushed on the Home tab, and whether the post sheet is up.
@MainActor
final class Nav: ObservableObject {
    @Published var tab = 0            // 0 Feed, 3 Market, 5 Directory, 6 Explore, 7 History (1 News, 2 Events and 4 Services are still reachable from links)
    @Published var more = false       // the More sheet: live tiles and every other section
    @Published var homePath = NavigationPath()
    @Published var posting: Posting?
    @Published var resets: [Int: Int] = [:]
    @Published var explorePage = "explore"   // which page the Explore tab opens on
    @Published var historyPage = "history"   // which page the History tab opens on
    @Published var feedTop = 0        // goes up each time Feed is tapped while it is showing, so the feed scrolls to its top

    // Tapping the tab you are on takes it back to its first screen.
    func go(_ to: Int) {
        Haptic.tap()
        if tab == to {
            if to == 0 { homePath = NavigationPath(); feedTop += 1 } else { if to == 6 { explorePage = "explore" }; if to == 7 { historyPage = "history" }; resets[to, default: 0] += 1 }
        }
        withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) { tab = to }
    }

    // A link to History from anywhere opens its own tab at the first screen, so the bar lights History.
    func showHistory(_ page: String = "history") {
        historyPage = page
        if tab != 7 { resets[7, default: 0] += 1 }
        go(7)
    }

    // The same for a page that belongs to Explore, such as New in Town.
    func showExplore(_ page: String) {
        Haptic.tap()
        explorePage = page
        resets[6, default: 0] += 1
        withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) { tab = 6 }
    }

    // The build machine starts the app on a given screen to take its picture, like: -demo news
    func openDemoScreen() {
        let args = ProcessInfo.processInfo.arguments
        guard let at = args.firstIndex(of: "-demo"), at + 1 < args.count, homePath.isEmpty else { return }
        switch args[at + 1] {
        case "news": tab = 1
        case "market": tab = 3
        case "services": tab = 4
        case "events": homePath.append(Route.events)
        case "messages": homePath.append(Route.messages)
        case "map": homePath.append(Route.map)
        case "search": homePath.append(Route.search)
        case "post": posting = .menu
        default: break
        }
    }
}

// The tabs, kept alive side by side so each remembers where you were, with the bar along the bottom.
struct RootView: View {
    @EnvironmentObject var nav: Nav

    var body: some View {
        ZStack {
            NavigationStack(path: $nav.homePath) { HomeView().routes() }
                .shown(nav.tab == 0)
            NavigationStack { NewsView(root: true).routes() }
                .id(nav.resets[1, default: 0]).shown(nav.tab == 1)
            NavigationStack { EventsView().routes() }
                .id(nav.resets[2, default: 0]).shown(nav.tab == 2)
            NavigationStack { MarketView(root: true).routes() }
                .id(nav.resets[3, default: 0]).shown(nav.tab == 3)
            NavigationStack { ServicesView(root: true).routes() }
                .id(nav.resets[4, default: 0]).shown(nav.tab == 4)
            // Directory, Explore and History are the website's own pages, so they always match it.
            NavigationStack { WebTab(page: "services").routes() }
                .id(nav.resets[5, default: 0]).shown(nav.tab == 5)
            NavigationStack { WebTab(page: nav.explorePage).routes() }
                .id(nav.resets[6, default: 0]).shown(nav.tab == 6)
            NavigationStack { WebTab(page: nav.historyPage).routes() }
                .id(nav.resets[7, default: 0]).shown(nav.tab == 7)
        }
        .safeAreaInset(edge: .bottom, spacing: 0) { TabBar() }
        .ignoresSafeArea(.keyboard, edges: .bottom)
        .modifier(DemoScreens())
        .sheet(isPresented: $nav.more) { MoreSheet() }
        .sheet(item: $nav.posting) { what in
            switch what {
            case .menu: PostMenu()
            case .listing: PostListingView()
            case .news: PostNewsView()
            case .event: AddEventView()
            case .petLost: PostNewsView(kind: "pets", pet: "lost")
            case .petFound: PostNewsView(kind: "pets", pet: "found")
            case .job: PostNewsView(kind: "jobs")
            case .help: PostNewsView(kind: "help")
            }
        }
    }
}

extension View {
    // Shows one tab and keeps the others out of reach.
    func shown(_ on: Bool) -> some View {
        opacity(on ? 1 : 0).allowsHitTesting(on).accessibilityHidden(!on)
    }

    // Where each kind of link leads, the same in every tab.
    func routes() -> some View {
        navigationDestination(for: Route.self) { route in
            switch route {
            case .news: NewsView()
            case .market: MarketView()
            case .services: ServicesView()
            case .events: EventsView()
            case .messages: MessagesView()
            case .map: PlacesMapView()
            case .search: SearchView()
            case .roads: RoadsView()
            case .pets: PetsView()
            case .jobs: JobsView()
            case .safety: SafetyView()
            case .story(let story): StoryView(story: story)
            case .listing(let listing): ListingView(listing: listing)
            case .web(let title, let page):
                WebPage(page: page).ignoresSafeArea(edges: .bottom).background(Look.page.ignoresSafeArea())
                    .navigationTitle(title).navigationBarTitleDisplayMode(.inline)
            }
        }
    }
}

// The bar along the bottom: the five sections, with the plus button beside them.
struct TabBar: View {
    @EnvironmentObject var nav: Nav
    @Namespace private var glow

    var body: some View {
        // A dock that floats above the page, with the plus button beside it.
        HStack(spacing: 10) {
            HStack(spacing: 0) {
                item(0, "Feed", "house.fill")
                item(3, "Market", "tag.fill")
                item(5, "Directory", "building.2.fill")
                item(6, "Explore", "safari.fill")
                item(7, "History", "clock.fill")
            }
            .padding(.horizontal, 4).padding(.vertical, 6)
            .background(Capsule().fill(.ultraThinMaterial).overlay(Capsule().fill(Look.card.opacity(0.75))).overlay(Capsule().stroke(Look.line, lineWidth: 1)))
            .shadow(color: Color(red: 0.17, green: 0.14, blue: 0.11).opacity(0.22), radius: 14, y: 8)
            Button { Haptic.tap(); nav.posting = .menu } label: {
                Image(systemName: "plus").font(.system(size: 26, weight: .heavy)).foregroundColor(.white)
                    .frame(width: 62, height: 62)
                    .background(Look.green)
                    .clipShape(Circle())
                    .shadow(color: Look.green.opacity(0.45), radius: 10, y: 6)
            }
            .buttonStyle(PlusStyle())
            .accessibilityLabel("Post something")
        }
        .padding(.horizontal, 12)
        .padding(.bottom, Self.bottomInset > 0 ? 2 : 12)
    }

    // Phones with a home button report no space under the bar; phones without one already leave some.
    private static var bottomInset: CGFloat {
        let scene = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }.first
        return scene?.windows.first?.safeAreaInsets.bottom ?? 0
    }

    private func item(_ tab: Int, _ title: String, _ symbol: String) -> some View {
        let on = nav.tab == tab
        return Button { nav.go(tab) } label: {
            VStack(spacing: 3) {
                Image(systemName: symbol).font(.system(size: 18, weight: .bold))
                    .foregroundColor(on ? Look.green : Look.soft)
                    .scaleEffect(on ? 1.08 : 1)
                Text(title).font(.system(size: 10, weight: on ? .bold : .semibold)).foregroundColor(on ? Look.green : Look.soft).lineLimit(1).minimumScaleFactor(0.8)
            }
            .frame(maxWidth: .infinity, minHeight: 48)
            .background {
                if on { Capsule().fill(Look.green.opacity(0.12)).matchedGeometryEffect(id: "tab", in: glow) }
            }
        }
        .buttonStyle(PressStyle())
        .accessibilityAddTraits(on ? .isSelected : [])
    }
}

// The plus button turns a little and sinks when pressed.
struct PlusStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .rotationEffect(.degrees(configuration.isPressed ? 45 : 0))
            .scaleEffect(configuration.isPressed ? 0.9 : 1)
            .animation(.spring(response: 0.25, dampingFraction: 0.6), value: configuration.isPressed)
    }
}

// What the plus button offers.
struct PostMenu: View {
    @EnvironmentObject var nav: Nav
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("What would you like to post?").font(.title3.weight(.heavy)).foregroundColor(Look.ink)
                Spacer()
                Button { dismiss() } label: {
                    Image(systemName: "xmark").font(.subheadline.weight(.bold)).foregroundColor(Look.ink).frame(width: 34, height: 34).background(Look.line).clipShape(Circle())
                }
                .accessibilityLabel("Close")
            }
            choice(.listing, "A listing", "Something for sale or wanted, or a service", "tag.fill", [Color(red: 0.93, green: 0.42, blue: 0.16), Color(red: 0.70, green: 0.20, blue: 0.04)])
            choice(.news, "News or a question", "What happened, a garage sale, a request for help, or a question", "newspaper.fill", [Color(red: 0.10, green: 0.56, blue: 0.33), Look.green])
            choice(.event, "An event", "A game, fundraiser, meeting or class", "calendar", [Color(red: 0.93, green: 0.28, blue: 0.53), Color(red: 0.66, green: 0.07, blue: 0.33)])
            choice(.petLost, "Lost or found pet", "With a photo and where it was seen", "pawprint.fill", [])
            choice(.job, "A job opening", "Free for anyone hiring in the valley", "briefcase.fill", [])
            Text("Posting is free.").font(.footnote).foregroundColor(Look.soft)
        }
        .padding(18)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .background(Look.page.ignoresSafeArea())
        .presentationDetents([.large])
    }

    private func choice(_ what: Posting, _ title: String, _ line: String, _ symbol: String, _ colors: [Color]) -> some View {
        Button { Haptic.tap(); nav.posting = what } label: {
            HStack(spacing: 14) {
                Image(systemName: symbol).font(.system(size: 22, weight: .bold)).foregroundColor(Look.ink)
                    .frame(width: 50, height: 50).background(Look.grey).clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                VStack(alignment: .leading, spacing: 2) {
                    Text(title).font(.headline).foregroundColor(Look.ink)
                    Text(line).font(.footnote).foregroundColor(Look.soft).multilineTextAlignment(.leading)
                }
                Spacer(minLength: 0)
                Image(systemName: "chevron.right").font(.headline).foregroundColor(Look.soft)
            }
            .padding(12)
            .background(Look.card)
            .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous).stroke(Look.line, lineWidth: 1))
        }
        .buttonStyle(PressStyle())
    }
}

// What the app has loaded from the website, shared by every screen.
@MainActor
final class Store: ObservableObject {
    @Published var news: [Story] = []
    // Comment threads by what they are about: a news article, or a Weather Service heads-up.
    @Published var talk: [String: Talk] = [:]
    @Published var listings: [Listing] = []
    @Published var events: [EventItem] = []
    @Published var groups: [String] = []
    @Published var places: [Place] = []
    @Published var sports: [SportLink] = []
    @Published var spots: [Spot] = []
    @Published var spotKinds: [String: String] = [:]
    @Published var valley = ValleyNow()
    @Published var reviews: [Review] = []
    @Published var savedCopy = false
    @Published var loading = false
    @Published var failed = false
    private var loadedAt = Date.distantPast

    private var running: Task<Void, Never>?

    // Loads everything. Screens call this when they appear; it does nothing if the last load was under a minute ago.
    // The work runs on its own, so leaving a screen part-way through does not cancel it.
    func load(force: Bool = false) async {
        if let running = running { await running.value; return }
        if !force && Date().timeIntervalSince(loadedAt) < 60 { return }
        let work = Task { await self.fetchAll() }
        running = work
        await work.value
        running = nil
    }

    // News stories and events, put into the site's stored Spanish once they have loaded. Neighbors' posts keep their own translation.
    private func newsInSpanish() async {
        let stories = news.filter { $0.neighbor.isEmpty }
        var pieces: [String] = []
        for s in stories { pieces.append(s.title); pieces += s.body.components(separatedBy: "\n").filter { !$0.trimmingCharacters(in: .whitespaces).isEmpty } }
        let es = await Spanish.stored(pieces)
        var table: [String: String] = [:]
        for (n, p) in pieces.enumerated() { table[p] = es[n] }
        news = news.map { s in
            guard s.neighbor.isEmpty else { return s }
            let body = s.body.components(separatedBy: "\n").map { table[$0] ?? $0 }.joined(separator: "\n")
            return Story(id: s.id, title: table[s.title] ?? s.title, body: body, image: s.image, link: s.link, ts: s.ts, neighbor: s.neighbor, town: s.town, replies: s.replies, kind: s.kind, pet: s.pet, up: s.up, talk: s.talk)
        }
    }

    private func eventsInSpanish() async {
        let pieces = events.flatMap { [$0.title, $0.when, $0.place, $0.text] }.filter { !$0.isEmpty }
        let es = await Spanish.stored(pieces)
        var table: [String: String] = [:]
        for (n, p) in pieces.enumerated() { table[p] = es[n] }
        events = events.map { e in
            EventItem(id: e.id, day: e.day, title: table[e.title] ?? e.title, when: table[e.when] ?? e.when, place: table[e.place] ?? e.place, text: table[e.text] ?? e.text, tag: e.tag, posted: e.posted, link: e.link, flyer: e.flyer, canMessage: e.canMessage)
        }
    }

    private func fetchAll() async {
        loading = true
        Site.usedSavedCopy = false
        var anyWorked = false
        if var rows = try? await Site.news() {
            if let got = try? await Site.neighborPosts() {
                // Each news article carries what people said about it.
                rows = rows.map { story in
                    guard let t = got.talk[story.id] else { return story }
                    var s = story
                    s.talk = t.qid; s.up = t.up; s.replies = t.replies
                    return s
                }
                rows += got.posts
                talk = got.talk
                rows.sort { $0.ts > $1.ts }
            }
            news = rows; anyWorked = true
            if Spanish.on { Task { await self.newsInSpanish() } }
        }
        if let rows = try? await Site.listings() { listings = rows; anyWorked = true }
        if let rows = try? await Site.reviews() { reviews = rows }
        var found: [EventItem] = []
        if let data = try? await Site.appData() {
            found = data.events; groups = data.groups; places = data.places; sports = data.sports; spots = data.spots; spotKinds = data.spotKinds; anyWorked = true
        }
        if let rows = try? await Site.postedEvents() { found += rows }
        for e in await Site.cityEvents() {
            if let at = found.firstIndex(where: { $0.day == e.day && $0.title.lowercased() == e.title.lowercased() }) {
                if found[at].flyer.isEmpty { found[at].flyer = e.flyer }
                if found[at].link.isEmpty { found[at].link = e.link }
            } else {
                found.append(e)
            }
        }
        events = found
        if Spanish.on { Task { await self.eventsInSpanish() } }
        failed = !anyWorked
        savedCopy = Site.usedSavedCopy
        Task { let fresh = await ValleyNow.load(); if fresh.temp != nil || fresh.river != nil { valley = fresh } }
        if anyWorked { loadedAt = Date() }
        loading = false
    }

    // For sale and wanted are shown together.
    func listings(of kind: String) -> [Listing] { listings.filter { kind == "sale" ? ["sale", "wanted"].contains($0.kind) : $0.kind == kind } }
    func reviews(of listing: String) -> [Review] { reviews.filter { $0.listing == listing }.sorted { $0.ts > $1.ts } }

    // The next 30 days: events plus each day of each garage sale.
    var calendar: [EventItem] {
        let today = Site.today()
        let end = Site.dayString(Date().addingTimeInterval(30 * 86400))
        var out = events.filter { $0.day >= today && $0.day <= end }
        for sale in listings(of: "yardsale") where !sale.sold && !sale.to.isEmpty {
            var day = sale.saleFrom > today ? sale.saleFrom : today
            var guardCount = 0
            while day <= sale.to && day <= end && guardCount < 31 {
                let place = [sale.addr, sale.area].filter { !$0.isEmpty }.joined(separator: ", ")
                out.append(EventItem(id: sale.id + day, day: day, title: sale.title, when: sale.hours, place: place, text: sale.text, tag: "Garage sale"))
                guard let d = Site.date(day) else { break }
                day = Site.dayString(d.addingTimeInterval(86400))
                guardCount += 1
            }
        }
        return out.sorted { $0.day == $1.day ? $0.title < $1.title : $0.day < $1.day }
    }
}
