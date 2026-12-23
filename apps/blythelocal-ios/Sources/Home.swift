import SwiftUI

// The first tab: the sunset, a short summary of the day, then the town feed.
struct HomeView: View {
    @EnvironmentObject var store: Store
    @EnvironmentObject var account: Account
    @EnvironmentObject var nav: Nav
    @State private var showAccount = false
    // The topics picked for the feed, joined by commas. Empty means everything.
    @AppStorage("bl_feed_topics") private var picked = ""
    @State private var choosing = false
    @State private var alerts: [NwsAlert] = []
    @State private var wind: WindNow?
    @State private var dogs: [ShelterDog] = []
    @State private var fedJobs: [FedJob] = []
    @State private var newCount: Int?
    @State private var lastLook = UserDefaults.standard.double(forKey: "bl_lastlook")
    // The bell: a list of weather, roads and safety alerts that drops down, with what has been read.
    @ObservedObject private var marks = BellMarks.shared
    @ObservedObject private var own = Mine.shared
    @State private var bellOpen = false
    @State private var bellAlerts: [NwsAlert] = []
    @State private var showBellAlert = false
    @State private var bellHeads: FeedItem?
    @State private var bellMode = false

    var body: some View {
        let items = feed()
        let chosen = Set(picked.split(separator: ",").map(String.init)).intersection(FeedItem.topics.map { $0.0 })
        let shown = bellMode ? items.filter { $0.topic == "roads" } : chosen.isEmpty ? items : items.filter { FeedItem.always.contains($0.topic) || chosen.contains($0.topic) }
        let bell = BellRow.all(items, mine: own.ids, own: marks.mine)
        let ringing = bell.filter { marks.isNew($0) }.count
        ScrollView {
            ScrollViewReader { proxy in
            VStack(alignment: .leading, spacing: 12) {
                // A plain top like the website: the logo on the left; messages, language and the account on the right.
                // One row, so the logo gets narrower on a small phone and the buttons never sit on top of it.
                HStack(alignment: .center, spacing: 10) {
                    AsyncImage(url: URL(string: Site.base.absoluteString + "/img/logo.webp")) { phase in
                        if let image = phase.image {
                            image.resizable().scaledToFit()
                        } else {
                            Text(verbatim: "Blythe Local").font(.title3.weight(.heavy)).foregroundColor(Look.ink)
                        }
                    }
                    .frame(height: 28)
                    .layoutPriority(1)
                    .accessibilityLabel(Text(verbatim: "Blythe Local"))
                    Spacer(minLength: 0)
                  HStack(spacing: 8) {
                    // Important news for the valley, apart from messages.
                    Button { Haptic.tap(); showBell(!bellOpen) } label: {
                        HStack(spacing: 4) {
                            Image(systemName: "bell.fill")
                            if ringing > 0 { Text(verbatim: ringing > 9 ? "9+" : "\(ringing)").font(.subheadline.weight(.bold)) }
                        }
                        .foregroundColor(ringing > 0 ? .white : Look.ink)
                        .padding(.vertical, 9).padding(.horizontal, 11)
                        .background(ringing > 0 ? Color.red : Color.white)
                        .clipShape(Capsule())
                        .shadow(color: .black.opacity(0.25), radius: 4, y: 2)
                    }
                    .accessibilityLabel(ringing > 0 ? Text("Alerts") + Text(verbatim: ", \(ringing) ") + Text("new") : Text("Alerts"))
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
                    // One tap to the other language. It names the language it switches to.
                    Button { Haptic.tap(); Spanish.choose(spanish: !Spanish.on) } label: {
                        // Two letters only, like the website, so the bell fits beside the envelope.
                        Text(verbatim: Spanish.on ? "EN" : "ES").font(.subheadline.weight(.bold))
                        .foregroundColor(Look.ink)
                        .padding(.vertical, 9).padding(.horizontal, 11)
                        .background(Color.white)
                        .clipShape(Capsule())
                        .shadow(color: .black.opacity(0.25), radius: 4, y: 2)
                    }
                    .accessibilityLabel(Text(verbatim: Spanish.on ? "Switch to English" : "Cambiar a español"))
                    Button { showAccount = true } label: {
                        HStack(spacing: 6) {
                            Image(systemName: account.signedIn ? "person.crop.circle.fill.badge.checkmark" : "person.crop.circle")
                            if !account.signedIn { Text("Sign in").font(.subheadline.weight(.semibold)) }
                        }
                        .foregroundColor(Look.ink)
                        .padding(.vertical, 9).padding(.horizontal, 12)
                        .background(Color.white)
                        .clipShape(Capsule())
                        .shadow(color: .black.opacity(0.25), radius: 4, y: 2)
                    }
                    .accessibilityLabel(account.signedIn ? "Account" : "Sign in")
                  }
                    .buttonStyle(PressStyle())
                    .fixedSize()
                }
                .padding(.horizontal, 14).padding(.bottom, 12)
                .frame(height: 104, alignment: .bottom)
                .background(Look.page)
                .id("top")
                VStack(alignment: .leading, spacing: 12) {
                    if store.savedCopy {
                        HStack(spacing: 8) {
                            Image(systemName: "wifi.slash")
                            Text("No signal. Showing what was saved last time.").font(.footnote.weight(.semibold))
                        }
                        .foregroundColor(.white).padding(.vertical, 8).padding(.horizontal, 12)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(Look.clay).clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                    }
                    // What the feed shows, at the top left like the website.
                    if !bellMode {
                        Button { Haptic.tap(); choosing = true } label: {
                            HStack(spacing: 6) {
                                Text("Showing:").foregroundColor(Look.soft)
                                Text(chosen.isEmpty ? "Everything" : "\(chosen.count) of \(FeedItem.topics.count) topics").fontWeight(.semibold).foregroundColor(Look.ink)
                                Image(systemName: "chevron.down").font(.caption.weight(.bold)).foregroundColor(Look.ink)
                            }
                            .font(.subheadline)
                            .padding(.vertical, 10).padding(.horizontal, 16)
                            .background(Look.grey)
                            .clipShape(Capsule())
                        }
                        .buttonStyle(PressStyle())
                    }
                    TodayCard(alerts: alerts, wind: wind, newCount: newCount, firstLook: lastLook == 0)
                    NewOnSiteCard()
                    OnThisDayCard()
                    HundredYearsCard()
                    if bellMode {
                        VStack(alignment: .leading, spacing: 8) {
                            Label("Alerts: weather, roads and safety", systemImage: "bolt.fill").font(.headline).foregroundColor(Look.ink)
                            (shown.isEmpty ? Text("Nothing right now. The bell lights up when something comes in.") : Text("Newest first.")).font(.subheadline).foregroundColor(Look.soft)
                            Button { Haptic.tap(); bellMode = false } label: {
                                Text("Back to my feed").font(.subheadline.weight(.semibold)).foregroundColor(.white)
                                    .padding(.vertical, 9).padding(.horizontal, 16).background(Look.clay).clipShape(Capsule())
                            }
                            .buttonStyle(PressStyle())
                        }
                        .padding(14).frame(maxWidth: .infinity, alignment: .leading)
                        .background(Color.white).clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                        .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous).stroke(Color.red.opacity(0.35), lineWidth: 1.5))
                        .id("feedhead")
                    }
                    if shown.isEmpty && !bellMode {
                        if store.loading { FeedLoader() }
                        else if store.failed { ListNote(symbol: "wifi.slash", words: "Blythe Local could not be reached. Check your signal.") { Task { await store.load(force: true) } } }
                        else { ListNote(symbol: "newspaper", words: "Nothing here yet.") }
                    }
                    ForEach(Array(shown.prefix(60).enumerated()), id: \.element.id) { n, item in
                        row(item).riseIn(min(n, 6))
                    }
                }
                .padding(.horizontal, 14)
                .padding(.bottom, Look.barRoom)
            }
            .onChange(of: bellMode) { on in
                if on { DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) { withAnimation(.easeOut(duration: 0.3)) { proxy.scrollTo("feedhead", anchor: .top) } } }
            }
            .onChange(of: nav.feedTop) { _ in withAnimation(.easeOut(duration: 0.3)) { proxy.scrollTo("top", anchor: .top) } }
            }
        }
        .background(Look.page.ignoresSafeArea())
        .ignoresSafeArea(edges: .top)
        .overlay(alignment: .top) { Color.clear.frame(maxWidth: .infinity).frame(height: 1).background(.ultraThinMaterial, ignoresSafeAreaEdges: .top) }
        // The alerts drop down over the feed, under the top row. A tap anywhere else puts them away.
        .overlay(alignment: .top) {
            if bellOpen {
                GeometryReader { room in
                    ZStack(alignment: .top) {
                        Color.black.opacity(0.18).ignoresSafeArea().contentShape(Rectangle()).onTapGesture { showBell(false) }.accessibilityHidden(true)
                        AlertsPanel(items: bell, open: { item in showBell(false); openAlert(item) }, seeAll: { Haptic.tap(); showBell(false); bellMode = true }, close: { Haptic.tap(); showBell(false) })
                            .frame(maxWidth: 520)
                            .frame(maxHeight: max(280, room.size.height - 112 - 96), alignment: .top)
                            .padding(.horizontal, 8).padding(.top, 108)
                    }
                }
                .ignoresSafeArea(edges: .top)
                .transition(.move(edge: .top).combined(with: .opacity))
                .zIndex(5)
            }
        }
        .toolbar(.hidden, for: .navigationBar)
        .sheet(isPresented: $showAccount) { AccountView() }
        .sheet(isPresented: $showBellAlert) { AlertSheet(alerts: bellAlerts) }
        .sheet(item: $bellHeads) { item in
            NavigationStack { ScrollView { row(item).padding(14) }.background(Look.page.ignoresSafeArea()) }.presentationDetents([.medium, .large])
        }
        .onChange(of: nav.tab) { _ in bellOpen = false }
        .sheet(isPresented: $choosing) { FeedTopicsSheet(picked: $picked) }
        .task { await store.load(); countNew() }
        .task { if Demo.screen == "alerts" { try? await Task.sleep(nanoseconds: 5_000_000_000); showBell(true) } }
        .task {
            async let a = NwsAlert.load()
            async let w = WindNow.load()
            alerts = await a
            wind = await w
            dogs = await ShelterDog.load()
            fedJobs = await FedJob.loadNew()
        }
        .task(id: account.key) { await marks.sync(); await own.load(); await account.loadInbox() }
        .refreshable {
            await store.load(force: true)
            alerts = await NwsAlert.load()
            dogs = await ShelterDog.load()
            fedJobs = await FedJob.loadNew()
            await marks.sync()
            await account.loadInbox()
            if !account.key.isEmpty, let name = try? await Site.alias(account.key), !name.isEmpty { UserDefaults.standard.set(name, forKey: "firstName") }
        }
    }

    // News, neighbors' posts and listings, newest first, with any Weather Service heads-up on top.
    private func feed() -> [FeedItem] {
        var out: [FeedItem] = store.news.map { FeedItem.story($0) }
        out += store.listings.filter { !$0.sold && ["sale", "wanted", "yardsale"].contains($0.kind) }.map { FeedItem.listing($0) }
        out += dogs.map { FeedItem.dog($0) }
        out += fedJobs.map { FeedItem.fedJob($0) }
        out += alerts.map { FeedItem.heads(HeadsKey.nws($0.id), $0.event, $0.headline, $0.sent) }
        let windAlert = alerts.contains { $0.event.range(of: "wind|dust", options: [.regularExpression, .caseInsensitive]) != nil }
        if let w = wind, let n = w.next, WindNow.strong(n), !windAlert {
            let words = String(w.gustText.prefix(1)).uppercased() + String(w.gustText.dropFirst()) + ", from the Weather Service forecast for Blythe."
            out.append(FeedItem.heads(HeadsKey.wind(day: n.day, part: n.part), w.headline, words, Date().timeIntervalSince1970 * 1000 - 60000))
        }
        return out.sorted { $0.ts > $1.ts }
    }

    private func showBell(_ on: Bool) { withAnimation(.spring(response: 0.32, dampingFraction: 0.86)) { bellOpen = on } }
    // Opens what an alert is about: the Weather Service's own words, the wind card, or the story.
    private func openAlert(_ line: BellRow) {
        guard let item = line.item else {
            // A comment or likes on your own post: the post, with its comments.
            if let s = store.news.first(where: { !$0.neighbor.isEmpty && $0.id.dropFirst() == line.page.dropFirst(2) }) { nav.homePath.append(Route.story(s)) }
            else if !line.page.isEmpty { nav.homePath.append(Route.web(Spanish.say("Your post"), line.page)) }
            return
        }
        switch item {
        case .heads(let key, _, _, _):
            let found = alerts.filter { HeadsKey.nws($0.id) == key }
            if found.isEmpty { bellHeads = item } else { bellAlerts = found; showBellAlert = true }
        case .story(let s): nav.homePath.append(Route.story(s))
        default: break
        }
    }

    // How many posts are new since Home was last opened on this phone.
    private func countNew() {
        guard newCount == nil, !store.news.isEmpty else { return }
        let now = Date().timeIntervalSince1970 * 1000
        let since = lastLook > 0 ? lastLook : now - 86400000
        newCount = feed().filter { !$0.isHeadsUp && $0.ts > since && $0.ts <= now + 60000 }.count
        UserDefaults.standard.set(now, forKey: "bl_lastlook")
    }

    // A heads-up as something people can mark helpful and comment on, with what has been said so far.
    private func headsStory(_ key: String, _ title: String, _ words: String, _ when: Double) -> Story {
        var s = Story(id: key, title: title, body: words, image: "", link: "", ts: when)
        if let t = store.talk[key] { s.talk = t.qid; s.up = t.up; s.replies = t.replies }
        return s
    }

    @ViewBuilder private func row(_ item: FeedItem) -> some View {
        switch item {
        case .story(let s):
            if s.neighbor.isEmpty {
                ArticleCard(story: s)
            } else {
                NeighborCard(story: s)
            }
        case .listing(let l):
            NavigationLink(value: Route.listing(l)) { ListingCard(item: l) }.buttonStyle(PressStyle())
        case .heads(let key, let title, let words, let when):
            HeadsUpCard(title: title, words: words, story: headsStory(key, title, words, when))
        case .dog(let d):
            ShelterDogCard(dog: d)
        case .fedJob(let j):
            FedJobCard(job: j)
        }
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
                    Text(verbatim: Spanish.say("TOP STORY") + " · " + Site.ago(story.ts).uppercased()).font(.caption.weight(.bold)).foregroundColor(.white)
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
                Text(verbatim: Spanish.say(topic.name).uppercased()).font(.caption2.weight(.bold)).foregroundColor(topic.color)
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

// A wide pill button with a picture and a word or two.
struct QuickPill: View {
    let symbol: String
    let words: String

    var body: some View {
        HStack(spacing: 6) {
            Image(systemName: symbol)
            Text(words).lineLimit(1).minimumScaleFactor(0.8)
        }
        .font(.subheadline.weight(.semibold))
        .foregroundColor(Look.ink)
        .frame(maxWidth: .infinity, minHeight: 44)
        .background(Look.card)
        .clipShape(Capsule())
        .overlay(Capsule().stroke(Look.line, lineWidth: 1))
    }
}

enum Route: Hashable {
    case news, market, services, events, messages, map, search, roads, pets, jobs, safety
    case story(Story)
    case listing(Listing)
    case web(String, String)   // a part of the website shown inside the app: its title and its page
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
                Text(verbatim: Spanish.say("LATEST NEWS") + " · " + Site.ago(story.ts).uppercased()).font(.caption.weight(.bold)).foregroundColor(Color(red: 0.73, green: 0.11, blue: 0.11))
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
