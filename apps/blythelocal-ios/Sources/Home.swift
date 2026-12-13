import SwiftUI

// The first screen: a sunset header, the newest story, and a tile for each part of the app.
struct HomeView: View {
    @EnvironmentObject var store: Store
    @EnvironmentObject var account: Account
    @State private var showAccount = false

    private let columns = [GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12)]

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                SunsetHeader()
                VStack(alignment: .leading, spacing: 14) {
                    if let lead = store.news.first {
                        NavigationLink(value: Route.story(lead)) { LeadCard(story: lead, count: store.news.count) }
                            .buttonStyle(.plain)
                    } else if store.failed {
                        ListNote(symbol: "wifi.slash", words: "Blythe Local could not be reached. Check your signal.") { Task { await store.load(force: true) } }
                    }
                    LazyVGrid(columns: columns, spacing: 12) {
                        NavigationLink(value: Route.news) { Tile(title: "News", line: store.news.isEmpty ? "Local stories" : "\(store.news.count) stories", symbol: "newspaper.fill", color: Look.green) }
                        NavigationLink(value: Route.market) { Tile(title: "For Sale", line: count(store.listings(of: "sale").count + store.listings(of: "wanted").count + store.listings(of: "yardsale").count, "listing"), symbol: "tag.fill", color: Color(red: 0.76, green: 0.25, blue: 0.05)) }
                        NavigationLink(value: Route.services) { Tile(title: "Services", line: store.places.isEmpty ? "Local businesses" : "\(store.places.count) local businesses and offices", symbol: "wrench.and.screwdriver.fill", color: Color(red: 0.01, green: 0.41, blue: 0.63)) }
                        NavigationLink(value: Route.events) { Tile(title: "Events", line: store.calendar.first.map { "Next: " + $0.title } ?? "Next 30 days", symbol: "calendar", color: Color(red: 0.75, green: 0.09, blue: 0.36)) }
                    }
                    .buttonStyle(.plain)
                    Link(destination: Site.base) {
                        HStack {
                            Image(systemName: "map.fill")
                            Text("Map, history and more on blythelocal.com")
                            Spacer()
                            Image(systemName: "arrow.up.right")
                        }
                        .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(MainButton(color: Look.teal, words: .white))
                }
                .padding(.horizontal, 14)
                .padding(.bottom, 20)
            }
        }
        .background(Look.page.ignoresSafeArea())
        .ignoresSafeArea(edges: .top)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button { showAccount = true } label: {
                    HStack(spacing: 6) {
                        Image(systemName: account.signedIn ? "person.crop.circle.fill.badge.checkmark" : "person.crop.circle")
                        Text(account.signedIn ? "Account" : "Sign in").font(.subheadline.weight(.semibold))
                    }
                    .foregroundColor(Look.ink)
                    .padding(.vertical, 6).padding(.horizontal, 10)
                    .background(Look.yellow)
                    .clipShape(Capsule())
                }
            }
        }
        .toolbarBackground(.hidden, for: .navigationBar)
        .sheet(isPresented: $showAccount) { AccountView() }
        .navigationDestination(for: Route.self) { route in
            switch route {
            case .news: NewsView()
            case .market: MarketView()
            case .services: ServicesView()
            case .events: EventsView()
            case .story(let story): StoryView(story: story)
            case .listing(let listing): ListingView(listing: listing)
            }
        }
        .task { await store.load() }
        .refreshable { await store.load(force: true) }
    }

    private func count(_ n: Int, _ word: String) -> String { n == 0 ? "Nothing listed yet" : n == 1 ? "1 \(word)" : "\(n) \(word)s" }
}

enum Route: Hashable {
    case news, market, services, events
    case story(Story)
    case listing(Listing)
}

// A drawn sunset over the valley with the name on it.
struct SunsetHeader: View {
    var body: some View {
        ZStack(alignment: .bottomLeading) {
            LinearGradient(colors: [Color(red: 0.16, green: 0.10, blue: 0.33), Color(red: 0.62, green: 0.22, blue: 0.40), Color(red: 0.98, green: 0.60, blue: 0.25), Color(red: 1.0, green: 0.82, blue: 0.42)],
                           startPoint: .top, endPoint: .bottom)
            GeometryReader { geo in
                let w = geo.size.width, h = geo.size.height
                Circle().fill(Color(red: 1.0, green: 0.90, blue: 0.55)).frame(width: 70, height: 70).position(x: w * 0.80, y: h * 0.50)
                Path { p in
                    p.move(to: CGPoint(x: 0, y: h * 0.78))
                    p.addCurve(to: CGPoint(x: w, y: h * 0.70), control1: CGPoint(x: w * 0.3, y: h * 0.58), control2: CGPoint(x: w * 0.7, y: h * 0.86))
                    p.addLine(to: CGPoint(x: w, y: h)); p.addLine(to: CGPoint(x: 0, y: h)); p.closeSubpath()
                }.fill(Color(red: 0.42, green: 0.20, blue: 0.30))
                Path { p in
                    p.move(to: CGPoint(x: 0, y: h * 0.90))
                    p.addCurve(to: CGPoint(x: w, y: h * 0.86), control1: CGPoint(x: w * 0.35, y: h * 0.80), control2: CGPoint(x: w * 0.65, y: h * 0.98))
                    p.addLine(to: CGPoint(x: w, y: h)); p.addLine(to: CGPoint(x: 0, y: h)); p.closeSubpath()
                }.fill(Color(red: 0.20, green: 0.11, blue: 0.20))
            }
            VStack(alignment: .leading, spacing: 2) {
                Text("BLYTHE LOCAL").font(.system(size: 26, weight: .heavy)).foregroundColor(.white)
                Text("News, for sale, services and what is around").font(.subheadline).foregroundColor(.white.opacity(0.92))
            }
            .padding(.vertical, 8).padding(.horizontal, 12)
            .background(Look.green.opacity(0.92))
            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
            .padding(14)
        }
        .frame(height: 230)
    }
}

struct LeadCard: View {
    let story: Story
    let count: Int
    var body: some View {
        Card {
            HStack(spacing: 6) {
                Circle().fill(Color.red).frame(width: 8, height: 8)
                Text("LATEST NEWS · " + Site.ago(story.ts).uppercased()).font(.caption.weight(.bold)).foregroundColor(Color(red: 0.73, green: 0.11, blue: 0.11))
            }
            Text(story.title).font(.title3.weight(.bold)).foregroundColor(Look.ink).lineLimit(3).multilineTextAlignment(.leading)
            HStack(spacing: 4) {
                Text("Read it").font(.subheadline.weight(.semibold))
                Image(systemName: "chevron.right").font(.caption.weight(.bold))
            }
            .foregroundColor(Look.green)
        }
    }
}

struct Tile: View {
    let title: String
    let line: String
    let symbol: String
    let color: Color
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Chip(symbol: symbol, color: color, size: 44)
            Text(title).font(.title3.weight(.bold)).foregroundColor(Look.ink)
            Text(line).font(.subheadline).foregroundColor(Look.soft).lineLimit(2).multilineTextAlignment(.leading)
            Spacer(minLength: 0)
        }
        .padding(14)
        .frame(maxWidth: .infinity, minHeight: 150, alignment: .topLeading)
        .background(LinearGradient(colors: [Color.white, color.opacity(0.10)], startPoint: .topLeading, endPoint: .bottomTrailing))
        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous).stroke(color.opacity(0.45), lineWidth: 2))
    }
}
