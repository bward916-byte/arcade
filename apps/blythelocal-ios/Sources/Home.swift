import SwiftUI

// The first tab: the sunset, shortcuts, the top story, the valley right now, and what is coming up.
struct HomeView: View {
    @EnvironmentObject var store: Store
    @EnvironmentObject var account: Account
    @EnvironmentObject var nav: Nav
    @State private var showAccount = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                GeometryReader { geo in
                    let pull = max(0, geo.frame(in: .global).minY)
                    SunsetHeader(height: 250 + pull).offset(y: -pull)
                }
                .frame(height: 250)
                .overlay(alignment: .topTrailing) {
                  HStack(spacing: 10) {
                    NavigationLink(value: Route.messages) {
                        HStack(spacing: 5) {
                            Image(systemName: "envelope.fill")
                            if account.unread > 0 { Text("\(account.unread)").font(.subheadline.weight(.bold)) }
                        }
                        .foregroundColor(account.unread > 0 ? .white : Look.ink)
                        .padding(.vertical, 9).padding(.horizontal, 12)
                        .background(account.unread > 0 ? Color.red : Color.white)
                        .clipShape(Capsule())
                        .shadow(color: .black.opacity(0.25), radius: 4, y: 2)
                    }
                    .accessibilityLabel(account.unread > 0 ? "Messages, \(account.unread) new" : "Messages")
                    Button { showAccount = true } label: {
                        HStack(spacing: 6) {
                            Image(systemName: account.signedIn ? "person.crop.circle.fill.badge.checkmark" : "person.crop.circle")
                            Text(account.signedIn ? "Account" : "Sign in").font(.subheadline.weight(.semibold))
                        }
                        .foregroundColor(Look.ink)
                        .padding(.vertical, 9).padding(.horizontal, 12)
                        .background(Color.white)
                        .clipShape(Capsule())
                        .shadow(color: .black.opacity(0.25), radius: 4, y: 2)
                    }
                  }
                    .buttonStyle(PressStyle())
                    .padding(.top, 58).padding(.trailing, 14)
                }
                VStack(alignment: .leading, spacing: 16) {
                    // Shortcuts to the parts that are not on the bar at the bottom.
                    LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 0), count: 4), spacing: 14) {
                        NavigationLink(value: Route.events) { Shortcut(title: "Events", symbol: "calendar", colors: [Color(red: 0.75, green: 0.09, blue: 0.36)]) }
                        NavigationLink(value: Route.map) { Shortcut(title: "Map", symbol: "map.fill", colors: [Color(red: 0.18, green: 0.42, blue: 0.23)]) }
                        NavigationLink(value: Route.roads) { Shortcut(title: "Roads", symbol: "car.fill", colors: [Color(red: 0.15, green: 0.39, blue: 0.92)]) }
                        NavigationLink(value: Route.search) { Shortcut(title: "Search", symbol: "magnifyingglass", colors: [Color(red: 0.36, green: 0.31, blue: 0.80)]) }
                        NavigationLink(value: Route.pets) { Shortcut(title: "Lost pets", symbol: "pawprint.fill", colors: [Color(red: 0.63, green: 0.38, blue: 0.03)]) }
                        NavigationLink(value: Route.jobs) { Shortcut(title: "Jobs", symbol: "briefcase.fill", colors: [Color(red: 0.01, green: 0.41, blue: 0.63)]) }
                        NavigationLink(value: Route.safety) { Shortcut(title: "Safety", symbol: "shield.fill", colors: [Color(red: 0.73, green: 0.11, blue: 0.11)]) }
                        Link(destination: URL(string: Site.base.absoluteString + "/#history") ?? Site.base) { Shortcut(title: "History", symbol: "clock.fill", colors: [Color(red: 0.43, green: 0.16, blue: 0.85)]) }
                    }
                    .buttonStyle(PressStyle())
                    if store.savedCopy {
                        HStack(spacing: 8) {
                            Image(systemName: "wifi.slash")
                            Text("No signal. Showing what was saved last time.").font(.footnote.weight(.semibold))
                        }
                        .foregroundColor(.white).padding(.vertical, 8).padding(.horizontal, 12)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(Look.clay).clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                    }
                    if let lead = store.news.first {
                        NavigationLink(value: Route.story(lead)) { HeroStory(story: lead) }.buttonStyle(PressStyle())
                    } else if store.failed {
                        ListNote(symbol: "wifi.slash", words: "Blythe Local could not be reached. Check your signal.") { Task { await store.load(force: true) } }
                    } else if store.loading {
                        LoadingCards(count: 2)
                    }
                    let more = Array(store.news.dropFirst().prefix(6))
                    if !more.isEmpty {
                        RowTitle(words: "More news", action: "See all") { nav.go(1) }
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 12) {
                                ForEach(more) { story in
                                    NavigationLink(value: Route.story(story)) { SmallStory(story: story) }.buttonStyle(PressStyle())
                                }
                            }
                            .padding(.horizontal, 14)
                        }
                        .padding(.horizontal, -14)
                    }
                    DashGrid()
                    let soon = Array(store.calendar.prefix(2))
                    if !soon.isEmpty {
                        RowTitle(words: "Coming up", action: "Calendar") { nav.homePath.append(Route.events) }
                        ForEach(soon) { item in
                            NavigationLink(value: Route.events) { EventCard(item: item, canReport: false) }.buttonStyle(PressStyle())
                        }
                    }
                    let fresh = Array(store.listings.filter { !$0.sold && ["sale", "wanted", "yardsale"].contains($0.kind) }.prefix(3))
                    if !fresh.isEmpty {
                        RowTitle(words: "Just listed", action: "See all") { nav.go(3) }
                        ForEach(fresh) { item in
                            NavigationLink(value: Route.listing(item)) { ListingCard(item: item) }.buttonStyle(PressStyle())
                        }
                    }
                    Link(destination: Site.base) {
                        HStack {
                            Image(systemName: "clock.arrow.circlepath")
                            Text("History and more on blythelocal.com")
                            Spacer()
                            Image(systemName: "arrow.up.right")
                        }
                        .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(MainButton(color: Look.green, words: .white))
                }
                .padding(.horizontal, 14)
                .padding(.bottom, Look.barRoom)
            }
        }
        .background(Look.page.ignoresSafeArea())
        .ignoresSafeArea(edges: .top)
        .toolbar(.hidden, for: .navigationBar)
        .sheet(isPresented: $showAccount) { AccountView() }
        .task { await store.load() }
        .task(id: account.key) { await account.loadInbox() }
        .refreshable { await store.load(force: true); await account.loadInbox() }
    }
}

// A round shortcut with its name under it.
struct Shortcut: View {
    let title: String
    let symbol: String
    let colors: [Color]
    var badge = 0
    var body: some View {
        VStack(spacing: 6) {
            Image(systemName: symbol).font(.system(size: 22, weight: .bold)).foregroundColor(.white)
                .frame(width: 58, height: 58)
                .background(LinearGradient(colors: [(colors.first ?? Look.green).opacity(0.85), colors.first ?? Look.green], startPoint: .topLeading, endPoint: .bottomTrailing))
                .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                .overlay(alignment: .topTrailing) {
                    if badge > 0 {
                        Text("\(badge)").font(.caption.weight(.bold)).foregroundColor(.white)
                            .padding(.horizontal, 6).frame(minWidth: 22, minHeight: 22).background(Color.red).clipShape(Capsule())
                            .overlay(Capsule().stroke(Color.white, lineWidth: 2)).offset(x: 4, y: -4)
                    }
                }
                .shadow(color: .black.opacity(0.06), radius: 5, y: 3)
            Text(title).font(.footnote.weight(.semibold)).foregroundColor(Look.ink)
        }
        .frame(maxWidth: .infinity)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(badge > 0 ? "\(title), \(badge) new" : title)
    }
}

// A heading with a filled button on the right that leads to the whole list.
struct RowTitle: View {
    let words: String
    let action: String
    let go: () -> Void
    var body: some View {
        HStack {
            Text(words).font(.title3.weight(.bold)).foregroundColor(Look.ink)
            Spacer()
            Button(action: go) {
                HStack(spacing: 4) { Text(action); Image(systemName: "chevron.right").font(.caption.weight(.bold)) }
            }
            .buttonStyle(SoftButton())
        }
    }
}

// The newest story, big: its picture when it has one, the sky colours when it does not.
struct HeroStory: View {
    let story: Story
    var body: some View {
        let topic = Topic.of(story)
        ZStack(alignment: .bottomLeading) {
            LinearGradient(colors: [topic.color, topic.color.opacity(0.65), Look.teal], startPoint: .topLeading, endPoint: .bottomTrailing)
            Image(systemName: topic.symbol).font(.system(size: 150, weight: .bold)).foregroundColor(.white.opacity(0.12))
                .rotationEffect(.degrees(-12)).frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topTrailing).offset(x: 24, y: -10)
            if let url = URL(string: story.image), !story.image.isEmpty {
                AsyncImage(url: url) { phase in
                    if case .success(let image) = phase { image.resizable().scaledToFill() }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity).clipped()
            }
            LinearGradient(colors: [.clear, .black.opacity(0.75)], startPoint: .center, endPoint: .bottom)
            VStack(alignment: .leading, spacing: 8) {
                HStack(spacing: 6) {
                    PulseDot()
                    Text("TOP STORY · " + Site.ago(story.ts).uppercased()).font(.caption.weight(.bold)).foregroundColor(.white)
                }
                .padding(.vertical, 4).padding(.horizontal, 8).background(Color.black.opacity(0.35)).clipShape(Capsule())
                Text(story.title).font(.title2.weight(.heavy)).foregroundColor(.white).lineLimit(3).multilineTextAlignment(.leading)
                    .shadow(color: .black.opacity(0.5), radius: 3, y: 1)
                Pill(words: "Read the story", symbol: "chevron.right", color: Look.yellow, ink: Look.ink)
            }
            .padding(16)
        }
        .frame(height: 230)
        .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
        .shadow(color: .black.opacity(0.18), radius: 10, y: 5)
    }
}

// A story as a small card in a row you swipe sideways.
struct SmallStory: View {
    let story: Story
    var body: some View {
        let topic = Topic.of(story)
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 6) {
                Chip(symbol: topic.symbol, color: topic.color, size: 26)
                Text(topic.name.uppercased()).font(.caption2.weight(.bold)).foregroundColor(topic.color)
            }
            Text(story.title).font(.subheadline.weight(.bold)).foregroundColor(Look.ink).lineLimit(3).multilineTextAlignment(.leading)
            Spacer(minLength: 0)
            Text(Site.ago(story.ts)).font(.caption).foregroundColor(Look.soft)
        }
        .padding(12)
        .frame(width: 190, height: 132, alignment: .topLeading)
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous).stroke(topic.color.opacity(0.35), lineWidth: 1.5))
        .shadow(color: .black.opacity(0.07), radius: 5, y: 3)
    }
}

enum Route: Hashable {
    case news, market, services, events, messages, map, search, roads, pets, jobs, safety
    case story(Story)
    case listing(Listing)
}

// A drawn sunset over the valley with the name on it: stars, a glowing sun, the mountains, tall eucalyptus, the river and egrets crossing.
struct SunsetHeader: View {
    var height: CGFloat = 250

    var body: some View {
        ZStack(alignment: .bottomLeading) {
            TimelineView(.animation(minimumInterval: 1.0 / 20.0)) { clock in
                Canvas { ctx, size in
                    Self.draw(&ctx, size, clock.date.timeIntervalSinceReferenceDate)
                }
            }
            // The name sits straight on the picture, with a shadow so it reads over the sky and the trees.
            VStack(alignment: .leading, spacing: 0) {
                Text("Blythe Local").font(.system(size: 38, weight: .heavy, design: .rounded)).foregroundColor(.white)
                Text("News, for sale, services and what is around").font(.subheadline.weight(.semibold)).foregroundColor(.white.opacity(0.95))
            }
            .shadow(color: .black.opacity(0.55), radius: 5, y: 2)
            .padding(.horizontal, 16).padding(.bottom, 22)
        }
        .frame(height: height)
        .clipped()
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Blythe Local. News, for sale, services and what is around.")
    }

    // Everything is placed by fractions of the header, so it looks the same on every phone.
    static func draw(_ ctx: inout GraphicsContext, _ size: CGSize, _ t: Double) {
        let w = Double(size.width), h = Double(size.height)
        let sky = Gradient(colors: [Color(red: 0.13, green: 0.09, blue: 0.30), Color(red: 0.45, green: 0.17, blue: 0.42), Color(red: 0.93, green: 0.45, blue: 0.27), Color(red: 1.0, green: 0.80, blue: 0.42)])
        ctx.fill(Path(CGRect(origin: .zero, size: size)), with: .linearGradient(sky, startPoint: CGPoint(x: 0, y: 0), endPoint: CGPoint(x: 0, y: h * 0.82)))

        // Stars near the top, each twinkling at its own pace.
        for i in 0..<26 {
            let fx = Double((i * 73 + 11) % 100) / 100, fy = Double((i * 37 + 5) % 100) / 100
            let glow = 0.35 + 0.65 * abs(sin(t * (0.5 + Double(i % 5) * 0.17) + Double(i)))
            let r = 0.8 + Double(i % 3) * 0.5
            ctx.fill(Path(ellipseIn: CGRect(x: fx * w, y: fy * h * 0.36, width: r * 2, height: r * 2)), with: .color(.white.opacity(glow * (1 - fy * 0.6))))
        }

        // The sun, with a soft halo that slowly breathes.
        let sun = CGPoint(x: w * 0.72, y: h * 0.60)
        let pulse = 1 + 0.06 * sin(t * 0.8)
        for (radius, alpha) in [(64.0, 0.10), (48.0, 0.16), (36.0, 0.26)] {
            let r = radius * pulse
            ctx.fill(Path(ellipseIn: CGRect(x: sun.x - r, y: sun.y - r, width: r * 2, height: r * 2)), with: .color(Color(red: 1, green: 0.86, blue: 0.5).opacity(alpha)))
        }
        ctx.fill(Path(ellipseIn: CGRect(x: sun.x - 26, y: sun.y - 26, width: 52, height: 52)), with: .color(Color(red: 1, green: 0.93, blue: 0.66)))

        // Two thin clouds drifting.
        for i in 0..<2 {
            let speed = 5.0 + Double(i) * 3
            let x = (t * speed + Double(i) * w * 0.6).truncatingRemainder(dividingBy: w + 160) - 120
            let y = h * (0.30 + Double(i) * 0.12)
            ctx.fill(Path(roundedRect: CGRect(x: x, y: y, width: 120 - Double(i) * 30, height: 7), cornerRadius: 4), with: .color(Color(red: 1, green: 0.75, blue: 0.62).opacity(0.45)))
            ctx.fill(Path(roundedRect: CGRect(x: x + 24, y: y - 6, width: 60 - Double(i) * 14, height: 7), cornerRadius: 4), with: .color(Color(red: 1, green: 0.75, blue: 0.62).opacity(0.35)))
        }

        // Far mountains, then the nearer ridge.
        var far = Path()
        far.move(to: CGPoint(x: 0, y: h * 0.70))
        let peaks: [(Double, Double)] = [(0.10, 0.60), (0.20, 0.66), (0.32, 0.55), (0.45, 0.65), (0.58, 0.58), (0.70, 0.67), (0.84, 0.57), (1.0, 0.66)]
        for (x, y) in peaks { far.addLine(to: CGPoint(x: w * x, y: h * y)) }
        far.addLine(to: CGPoint(x: w, y: h)); far.addLine(to: CGPoint(x: 0, y: h)); far.closeSubpath()
        ctx.fill(far, with: .color(Color(red: 0.47, green: 0.22, blue: 0.36)))
        var near = Path()
        near.move(to: CGPoint(x: 0, y: h * 0.78))
        near.addCurve(to: CGPoint(x: w, y: h * 0.74), control1: CGPoint(x: w * 0.3, y: h * 0.66), control2: CGPoint(x: w * 0.7, y: h * 0.84))
        near.addLine(to: CGPoint(x: w, y: h)); near.addLine(to: CGPoint(x: 0, y: h)); near.closeSubpath()
        ctx.fill(near, with: .color(Color(red: 0.30, green: 0.14, blue: 0.27)))

        // The river: a band of light with ripples sliding along it.
        let riverTop = h * 0.84
        ctx.fill(Path(CGRect(x: 0, y: riverTop, width: w, height: h * 0.09)), with: .linearGradient(Gradient(colors: [Color(red: 0.98, green: 0.62, blue: 0.36), Color(red: 0.55, green: 0.26, blue: 0.40)]), startPoint: CGPoint(x: 0, y: riverTop), endPoint: CGPoint(x: 0, y: riverTop + h * 0.09)))
        for i in 0..<9 {
            let x = (Double(i) * w / 8 + t * 9).truncatingRemainder(dividingBy: w + 40) - 20
            let y = riverTop + 4 + Double(i % 3) * 6
            ctx.fill(Path(roundedRect: CGRect(x: x, y: y, width: 26, height: 1.6), cornerRadius: 1), with: .color(.white.opacity(0.5)))
        }

        // The near bank and the trees: tall eucalyptus that sway a little, and round palo verde.
        let dark = Color(red: 0.13, green: 0.07, blue: 0.14)
        ctx.fill(Path(CGRect(x: 0, y: h * 0.93, width: w, height: h * 0.07)), with: .color(dark))
        let trees: [(Double, Double, Bool)] = [(0.06, 0.34, true), (0.13, 0.26, true), (0.22, 0.14, false), (0.86, 0.30, true), (0.93, 0.38, true), (0.79, 0.13, false)]
        for (n, tree) in trees.enumerated() {
            let base = CGPoint(x: w * tree.0, y: h * 0.94)
            let tall = h * tree.1
            let lean = sin(t * 0.7 + Double(n)) * (tree.2 ? 3.0 : 1.2)
            var trunk = Path()
            trunk.move(to: base)
            trunk.addQuadCurve(to: CGPoint(x: base.x + lean, y: base.y - tall), control: CGPoint(x: base.x, y: base.y - tall * 0.5))
            ctx.stroke(trunk, with: .color(dark), lineWidth: tree.2 ? 3 : 2.5)
            if tree.2 {
                for k in 0..<4 {
                    let cy = base.y - tall * (0.55 + Double(k) * 0.15)
                    let cw = 30.0 - Double(k) * 4
                    ctx.fill(Path(ellipseIn: CGRect(x: base.x + lean * (0.5 + Double(k) * 0.17) - cw / 2, y: cy - 13, width: cw, height: 26)), with: .color(dark))
                }
            } else {
                ctx.fill(Path(ellipseIn: CGRect(x: base.x + lean - 24, y: base.y - tall - 14, width: 48, height: 30)), with: .color(dark))
            }
        }

        // Three egrets crossing in a loose line, wings beating.
        for i in 0..<3 {
            let x = (t * 16 + Double(i) * 26).truncatingRemainder(dividingBy: w + 120) - 60
            let y = h * 0.34 + Double(i) * 9 + sin(t * 1.3 + Double(i)) * 3
            let flap = sin(t * 5 + Double(i) * 1.4) * 5
            var bird = Path()
            bird.move(to: CGPoint(x: x - 8, y: y - flap))
            bird.addQuadCurve(to: CGPoint(x: x, y: y), control: CGPoint(x: x - 4, y: y - 3 - flap * 0.4))
            bird.addQuadCurve(to: CGPoint(x: x + 8, y: y - flap), control: CGPoint(x: x + 4, y: y - 3 - flap * 0.4))
            ctx.stroke(bird, with: .color(.white.opacity(0.9)), style: StrokeStyle(lineWidth: 1.8, lineCap: .round))
        }
    }
}

struct LeadCard: View {
    let story: Story
    let count: Int
    var body: some View {
        Card {
            HStack(spacing: 6) {
                PulseDot()
                Text("LATEST NEWS · " + Site.ago(story.ts).uppercased()).font(.caption.weight(.bold)).foregroundColor(Color(red: 0.73, green: 0.11, blue: 0.11))
            }
            Text(story.title).font(.title3.weight(.bold)).foregroundColor(Look.ink).lineLimit(3).multilineTextAlignment(.leading)
            Pill(words: "Read the story", symbol: "chevron.right")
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
        .background(alignment: .bottomTrailing) {
            Image(systemName: symbol).font(.system(size: 84, weight: .bold)).foregroundColor(color.opacity(0.10)).rotationEffect(.degrees(-12)).offset(x: 14, y: 16)
        }
        .background(LinearGradient(colors: [Color.white, color.opacity(0.12)], startPoint: .topLeading, endPoint: .bottomTrailing))
        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous).stroke(color.opacity(0.45), lineWidth: 2))
    }
}

// The red dot beside the latest story, with a ring that spreads out and fades.
struct PulseDot: View {
    @State private var out = false
    var body: some View {
        Circle().fill(Color.red).frame(width: 8, height: 8)
            .background(Circle().stroke(Color.red.opacity(out ? 0 : 0.7), lineWidth: 2).scaleEffect(out ? 2.6 : 1))
            .onAppear { withAnimation(.easeOut(duration: 1.4).repeatForever(autoreverses: false)) { out = true } }
    }
}

// Right now in the valley: the weather at the airport and the river at the gauge.
struct ValleyCard: View {
    let now: ValleyNow
    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("THE VALLEY RIGHT NOW").font(.caption.weight(.bold)).foregroundColor(Look.soft)
            HStack(alignment: .center, spacing: 14) {
                if let temp = now.temp {
                    HStack(alignment: .top, spacing: 2) {
                        Text("\(temp)").font(.system(size: 46, weight: .heavy)).foregroundColor(Look.ink)
                        Text("°F").font(.headline).foregroundColor(Look.soft).padding(.top, 8)
                    }
                }
                VStack(alignment: .leading, spacing: 3) {
                    if !now.sky.isEmpty { Text(now.sky).font(.headline).foregroundColor(Look.ink) }
                    if let high = now.high, let low = now.low { Text("Last 24 hours: high \(high)°, low \(low)°").font(.subheadline).foregroundColor(Look.soft) }
                    if let gust = now.gust, gust > 0 { Text("Strongest wind: \(gust) mph").font(.subheadline).foregroundColor(Look.soft) }
                    if let rain = now.rain, rain >= 0.01 { Text(String(format: "Rain: %.2f in", rain)).font(.subheadline).foregroundColor(Look.soft) }
                }
                Spacer(minLength: 0)
            }
            if let river = now.river {
                HStack(spacing: 8) {
                    Image(systemName: "water.waves").font(.subheadline.weight(.bold))
                    Text("Colorado River: \(river.formatted()) cubic feet a second").font(.subheadline.weight(.semibold))
                }
                .foregroundColor(Look.ink)
                .padding(.vertical, 6).padding(.horizontal, 10)
                .background(Look.grey).clipShape(Capsule())
            }
            Text("Weather: National Weather Service, Blythe airport. River: USGS gauge below Palo Verde Dam.").font(.caption2).foregroundColor(Look.soft)
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous).stroke(Look.line, lineWidth: 1))
        .accessibilityElement(children: .combine)
    }
}
