import SwiftUI
import UIKit

@main
struct BlytheLocalApp: App {
    @StateObject private var store = Store()
    @StateObject private var account = Account()
    @StateObject private var nav = Nav()
    @Environment(\.scenePhase) private var phase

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
        }
    }
}

// What can be posted from the plus button.
enum Posting: String, Identifiable {
    case menu, listing, news, event
    var id: String { rawValue }
}

// Which tab is showing, what is pushed on the Home tab, and whether the post sheet is up.
@MainActor
final class Nav: ObservableObject {
    @Published var tab = 0            // 0 Home, 1 News, 3 For Sale, 4 Services
    @Published var homePath = NavigationPath()
    @Published var posting: Posting?
    @Published var resets: [Int: Int] = [:]

    // Tapping the tab you are on takes it back to its first screen.
    func go(_ to: Int) {
        Haptic.tap()
        if tab == to {
            if to == 0 { homePath = NavigationPath() } else { resets[to, default: 0] += 1 }
        }
        withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) { tab = to }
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

// The four tabs, kept alive side by side so each remembers where you were, with the bar along the bottom.
struct RootView: View {
    @EnvironmentObject var nav: Nav

    var body: some View {
        ZStack {
            NavigationStack(path: $nav.homePath) { HomeView().routes() }
                .shown(nav.tab == 0)
            NavigationStack { NewsView(root: true).routes() }
                .id(nav.resets[1, default: 0]).shown(nav.tab == 1)
            NavigationStack { MarketView(root: true).routes() }
                .id(nav.resets[3, default: 0]).shown(nav.tab == 3)
            NavigationStack { ServicesView(root: true).routes() }
                .id(nav.resets[4, default: 0]).shown(nav.tab == 4)
        }
        .safeAreaInset(edge: .bottom, spacing: 0) { TabBar() }
        .ignoresSafeArea(.keyboard, edges: .bottom)
        .sheet(item: $nav.posting) { what in
            switch what {
            case .menu: PostMenu()
            case .listing: PostListingView()
            case .news: PostNewsView()
            case .event: AddEventView()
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
            case .story(let story): StoryView(story: story)
            case .listing(let listing): ListingView(listing: listing)
            }
        }
    }
}

// The bar along the bottom: four tabs and a raised plus button in the middle.
struct TabBar: View {
    @EnvironmentObject var nav: Nav
    @Namespace private var glow

    var body: some View {
        HStack(alignment: .bottom, spacing: 0) {
            item(0, "Home", "house.fill")
            item(1, "News", "newspaper.fill")
            Button { Haptic.tap(); nav.posting = .menu } label: {
                Image(systemName: "plus").font(.system(size: 26, weight: .heavy)).foregroundColor(Look.ink)
                    .frame(width: 60, height: 60)
                    .background(LinearGradient(colors: [Color(red: 1.0, green: 0.88, blue: 0.30), Color(red: 1.0, green: 0.66, blue: 0.05)], startPoint: .top, endPoint: .bottom))
                    .clipShape(Circle())
                    .overlay(Circle().stroke(Color.white, lineWidth: 3))
                    .shadow(color: Color(red: 0.9, green: 0.5, blue: 0).opacity(0.5), radius: 8, y: 4)
            }
            .buttonStyle(PlusStyle())
            .offset(y: -14)
            .frame(maxWidth: .infinity)
            .accessibilityLabel("Post something")
            item(3, "For Sale", "tag.fill")
            item(4, "Services", "wrench.and.screwdriver.fill")
        }
        .padding(.horizontal, 8)
        .padding(.top, 8)
        .padding(.bottom, Self.bottomInset > 0 ? 0 : 12)
        .background(
            Rectangle().fill(.ultraThinMaterial)
                .overlay(Color.white.opacity(0.55))
                .overlay(alignment: .top) { Rectangle().fill(Look.line).frame(height: 1) }
                .ignoresSafeArea(edges: .bottom)
                .shadow(color: .black.opacity(0.08), radius: 8, y: -3)
        )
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
                Image(systemName: symbol).font(.system(size: 19, weight: .bold))
                    .foregroundColor(on ? .white : Look.soft)
                    .frame(width: 52, height: 32)
                    .background {
                        if on {
                            Capsule().fill(LinearGradient(colors: [Color(red: 0.10, green: 0.56, blue: 0.33), Look.green], startPoint: .top, endPoint: .bottom))
                                .matchedGeometryEffect(id: "tab", in: glow)
                                .shadow(color: Look.green.opacity(0.4), radius: 5, y: 3)
                        }
                    }
                    .scaleEffect(on ? 1.06 : 1)
                Text(title).font(.system(size: 11, weight: on ? .bold : .semibold)).foregroundColor(on ? Look.green : Look.soft)
            }
            .frame(maxWidth: .infinity)
            .padding(.bottom, 2)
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
            choice(.listing, "A listing", "Something for sale, a garage sale, a home, a service or a job", "tag.fill", [Color(red: 0.93, green: 0.42, blue: 0.16), Color(red: 0.70, green: 0.20, blue: 0.04)])
            choice(.news, "News or a question", "What happened, or what you need to know", "newspaper.fill", [Color(red: 0.10, green: 0.56, blue: 0.33), Look.green])
            choice(.event, "An event", "A game, fundraiser, meeting or class", "calendar", [Color(red: 0.93, green: 0.28, blue: 0.53), Color(red: 0.66, green: 0.07, blue: 0.33)])
            Text("Posting is free.").font(.footnote).foregroundColor(Look.soft)
        }
        .padding(18)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .background(Look.page.ignoresSafeArea())
        .presentationDetents([.height(440)])
    }

    private func choice(_ what: Posting, _ title: String, _ line: String, _ symbol: String, _ colors: [Color]) -> some View {
        Button { Haptic.tap(); nav.posting = what } label: {
            HStack(spacing: 14) {
                Image(systemName: symbol).font(.system(size: 22, weight: .bold)).foregroundColor(.white)
                    .frame(width: 50, height: 50).background(Color.white.opacity(0.22)).clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                VStack(alignment: .leading, spacing: 2) {
                    Text(title).font(.headline).foregroundColor(.white)
                    Text(line).font(.footnote).foregroundColor(.white.opacity(0.9)).multilineTextAlignment(.leading)
                }
                Spacer(minLength: 0)
                Image(systemName: "chevron.right").font(.headline).foregroundColor(.white.opacity(0.9))
            }
            .padding(14)
            .background(LinearGradient(colors: colors, startPoint: .topLeading, endPoint: .bottomTrailing))
            .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
            .shadow(color: (colors.last ?? .black).opacity(0.35), radius: 6, y: 4)
        }
        .buttonStyle(PressStyle())
    }
}

// What the app has loaded from the website, shared by every screen.
@MainActor
final class Store: ObservableObject {
    @Published var news: [Story] = []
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

    private func fetchAll() async {
        loading = true
        Site.usedSavedCopy = false
        var anyWorked = false
        if var rows = try? await Site.news() {
            if let posts = try? await Site.neighborPosts() { rows += posts; rows.sort { $0.ts > $1.ts } }
            news = rows; anyWorked = true
        }
        if let rows = try? await Site.listings() { listings = rows; anyWorked = true }
        if let rows = try? await Site.reviews() { reviews = rows }
        var found: [EventItem] = []
        if let data = try? await Site.appData() {
            found = data.events; groups = data.groups; places = data.places; sports = data.sports; spots = data.spots; spotKinds = data.spotKinds; anyWorked = true
        }
        if let rows = try? await Site.postedEvents() { found += rows }
        events = found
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
