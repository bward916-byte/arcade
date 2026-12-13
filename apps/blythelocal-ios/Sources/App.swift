import SwiftUI

@main
struct BlytheLocalApp: App {
    @StateObject private var store = Store()
    @StateObject private var account = Account()
    @State private var path = NavigationPath()
    @Environment(\.scenePhase) private var phase

    // The build machine starts the app on a given screen to take its picture: -demo news, market, services or events.
    private func openDemoScreen() {
        let args = ProcessInfo.processInfo.arguments
        guard let at = args.firstIndex(of: "-demo"), at + 1 < args.count, path.isEmpty else { return }
        switch args[at + 1] {
        case "news": path.append(Route.news)
        case "market": path.append(Route.market)
        case "services": path.append(Route.services)
        case "events": path.append(Route.events)
        case "messages": path.append(Route.messages)
        case "map": path.append(Route.map)
        case "search": path.append(Route.search)
        default: break
        }
    }

    var body: some Scene {
        WindowGroup {
            NavigationStack(path: $path) {
                HomeView()
            }
            .onAppear(perform: openDemoScreen)
            .onChange(of: phase) { now in
                if now == .active { Task { await account.loadInbox(); await store.load() } }
            }
            .tint(Look.green)
            .environmentObject(store)
            .environmentObject(account)
            .preferredColorScheme(.light)
        }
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

    func listings(of kind: String) -> [Listing] { listings.filter { $0.kind == kind } }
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
