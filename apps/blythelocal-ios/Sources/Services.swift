import SwiftUI

// People offering work, people asking for it, and the checked directory of local businesses and offices.
struct ServicesView: View {
    var root = false
    @EnvironmentObject var store: Store
    @EnvironmentObject var account: Account
    @State private var owner = false
    @State private var opened: Set<String> = []
    @State private var showPost = false

    private static let groupPhoto: [String: String] = ["Government and paperwork": "dir-gov", "Health": "dir-health", "Getting around": "dir-around", "Food and groceries": "dir-food",
        "Places to eat": "dir-eat", "Places to stay": "era-freeway", "Banks, mail and shipping": "dir-mail", "Auto and tires": "dir-auto", "Shops": "bn-stores", "Haircuts and gyms": "ad-services", "Laundry and storage": "nav-services", "Insurance, real estate and legal": "bn-town", "Home and hardware": "dir-home", "Licensed trades": "dir-trades", "Farm and feed": "bn-crops",
        "Kids and school": "dir-schools", "Pets and vets": "dir-pets", "Churches": "dir-church", "Dump and recycling": "dir-dump", "Utilities": "dir-util"]
    // The schools, the college, the library and the recreation center share one card, under the same name as on the website.
    private static func title(_ group: String) -> String { group == "Kids and school" ? "Schools and kids" : group }
    static let groupLook: [String: (String, Color)] = [
        "Government and paperwork": ("building.columns.fill", Color(red: 0.28, green: 0.33, blue: 0.41)),
        "Health": ("cross.fill", Color(red: 0.75, green: 0.07, blue: 0.24)),
        "Getting around": ("car.fill", Color(red: 0.01, green: 0.41, blue: 0.63)),
        "Food and groceries": ("cart.fill", Color(red: 0.08, green: 0.50, blue: 0.24)),
        "Places to eat": ("fork.knife", Color(red: 0.76, green: 0.25, blue: 0.05)),
        "Places to stay": ("bed.double.fill", Color(red: 0.01, green: 0.41, blue: 0.63)),
        "Auto and tires": ("steeringwheel", Color(red: 0.20, green: 0.25, blue: 0.33)),
        "Banks, mail and shipping": ("envelope.fill", Color(red: 0.28, green: 0.33, blue: 0.41)),
        "Shops": ("tag.fill", Color(red: 0.76, green: 0.25, blue: 0.05)),
        "Haircuts and gyms": ("person.fill", Color(red: 0.49, green: 0.23, blue: 0.93)),
        "Laundry and storage": ("drop.fill", Color(red: 0.01, green: 0.41, blue: 0.63)),
        "Insurance, real estate and legal": ("shield.fill", Color(red: 0.06, green: 0.46, blue: 0.43)),
        "Churches": ("building.columns.fill", Color(red: 0.49, green: 0.23, blue: 0.93)),
        "Home and hardware": ("house.fill", Color(red: 0.71, green: 0.33, blue: 0.04)),
        "Licensed trades": ("wrench.and.screwdriver.fill", Color(red: 0.06, green: 0.46, blue: 0.43)),
        "Farm and feed": ("leaf.fill", Color(red: 0.30, green: 0.49, blue: 0.06)),
        "Kids and school": ("graduationcap.fill", Color(red: 0.06, green: 0.46, blue: 0.43)),
        "Pets and vets": ("pawprint.fill", Color(red: 0.63, green: 0.38, blue: 0.03)),
        "Dump and recycling": ("trash.fill", Color(red: 0.34, green: 0.33, blue: 0.31)),
        "Utilities": ("bolt.fill", Color(red: 0.79, green: 0.54, blue: 0.02))
    ]

    var body: some View {
        let posted = (store.listings(of: "services") + store.listings(of: "needed")).filter { !$0.sold }
        Page {
            Banner(title: "Businesses", line: "Neighbors for hire, and checked local businesses", symbol: "wrench.and.screwdriver.fill", color: Color(red: 0.01, green: 0.41, blue: 0.63), photo: "businesses")
            Button { showPost = true } label: {
                HStack { Image(systemName: "plus.circle.fill"); Text("List your service, or ask for one") }.frame(maxWidth: .infinity)
            }
            .buttonStyle(MainButton())
            if !posted.isEmpty {
                SectionTitle(words: "Listed by neighbors")
                ForEach(posted) { item in
                    NavigationLink(value: Route.listing(item)) { ListingCard(item: item) }.buttonStyle(PressStyle())
                }
            }
            SectionTitle(words: "Local businesses and offices")
            Text("Checked against their own website or Google. Hours change, so call before a long drive.").font(.footnote).foregroundColor(Look.soft)
            if store.places.isEmpty {
                if store.loading { LoadingCards() }
                else { ListNote(symbol: "wifi.slash", words: "The directory could not be loaded. Check your signal.") { Task { await store.load(force: true) } } }
            }
            ForEach(store.groups, id: \.self) { group in
                let rows = store.places.filter { $0.group == group }
                if !rows.isEmpty {
                    let look = Self.groupLook[group] ?? ("building.2.fill", Look.green)
                    let isOpen = opened.contains(group)
                    Button {
                        Haptic.tap()
                        withAnimation(.easeInOut(duration: 0.2)) {
                            if opened.contains(group) { opened.remove(group) } else { opened.insert(group) }
                        }
                    } label: {
                        HStack(spacing: 10) {
                            AsyncImage(url: URL(string: Site.base.absoluteString + "/img/nav/" + (Self.groupPhoto[group] ?? "nav-services") + ".webp")) { phase in
                                if let image = phase.image { image.resizable().scaledToFill() } else { look.1.opacity(0.35) }
                            }
                            .frame(width: 58, height: 44)
                            .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                            .accessibilityHidden(true)
                            Text(Self.title(group)).font(.headline).foregroundColor(Look.ink)
                            Spacer(minLength: 6)
                            Text("\(rows.count)").font(.subheadline.weight(.bold)).foregroundColor(.white)
                                .padding(.vertical, 3).padding(.horizontal, 9).background(look.1).clipShape(Capsule())
                            Image(systemName: "chevron.right").font(.subheadline.weight(.bold)).foregroundColor(look.1)
                                .rotationEffect(.degrees(isOpen ? 90 : 0))
                        }
                        .padding(12)
                        .background(look.1.opacity(0.12))
                        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                    }
                    .buttonStyle(PressStyle())
                    .accessibilityLabel("\(Self.title(group)), \(rows.count) places")
                    if isOpen {
                        ForEach(rows) { place in PlaceCard(place: place, owner: owner).transition(.opacity.combined(with: .move(edge: .top))) }
                    }
                }
            }
        }
        .navigationTitle("")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar(root ? .hidden : .visible, for: .navigationBar)
        .sheet(isPresented: $showPost) { PostListingView(kind: "services") }
        .task { await store.load() }
        .task(id: account.key) { owner = (try? await Site.owner(account.key)) ?? false }
        .refreshable { await store.load(force: true) }
    }
}

// A place in the Directory, in the same look as the website's cards: logo and name, hours, one Call button for each number, then directions and the website.
struct PlaceCard: View {
    let place: Place
    var owner = false
    @EnvironmentObject var store: Store
    var body: some View {
        let look = ServicesView.groupLook[place.group] ?? ("building.2.fill", Look.green)
        VStack(alignment: .leading, spacing: 9) {
            HStack(alignment: .top, spacing: 12) {
                ZStack {
                    if let url = URL(string: place.logo), !place.logo.isEmpty {
                        Color.white
                        AsyncImage(url: url) { shown in
                            if let image = shown.image { image.resizable().scaledToFit() } else { Color.clear }
                        }
                        .padding(8)
                    } else {
                        look.1
                        Image(systemName: look.0).font(.title3.weight(.bold)).foregroundColor(.white)
                    }
                }
                .frame(width: 54, height: 54)
                .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                .shadow(color: .black.opacity(0.16), radius: 4, y: 3)
                .accessibilityHidden(true)
                VStack(alignment: .leading, spacing: 4) {
                    Text(verbatim: place.name).font(.headline).foregroundColor(Look.ink).fixedSize(horizontal: false, vertical: true)
                    if !place.addr.isEmpty { line("mappin.and.ellipse", place.addr, look.1) }
                    HStack(spacing: 6) {
                        if let open = OpenHours.now(place.hours) {
                            Text(open ? "Open now" : "Closed now").font(.caption.weight(.bold)).foregroundColor(open ? .white : Look.ink)
                                .padding(.vertical, 3).padding(.horizontal, 8).background(open ? Look.green : Look.grey).clipShape(Capsule())
                        }
                        if !place.town.isEmpty && place.town != "Blythe" { Tag(words: place.town, color: Look.clay) }
                        HiringBadge(name: place.name)
                    }
                }
                Spacer(minLength: 0)
            }
            if !place.hours.isEmpty { line("clock.fill", place.hours, look.1) }
            if !place.note.isEmpty { Text(place.note).font(.subheadline).foregroundColor(Look.soft).fixedSize(horizontal: false, vertical: true) }
            ForEach(phones, id: \.0) { number, url in
                Link(destination: url) {
                    HStack { Image(systemName: "phone.fill"); Text("Call \(number)") }.frame(maxWidth: .infinity)
                }
                .buttonStyle(MainButton(color: look.1))
            }
            if mapLink != nil || siteLink != nil {
                HStack(spacing: 8) {
                    if let url = mapLink {
                        Link(destination: url) { HStack { Image(systemName: "arrow.triangle.turn.up.right.diamond.fill"); Text("Directions") }.frame(maxWidth: .infinity) }.buttonStyle(SoftButton())
                    }
                    if let url = siteLink {
                        Link(destination: url) { HStack { Image(systemName: "globe"); Text("Website") }.frame(maxWidth: .infinity) }.buttonStyle(SoftButton())
                    }
                }
            }
            if owner {
                OwnerRemove(words: "Remove") { _ = try await Site.post("/api/admin/biz", ["group": place.group, "name": place.name, "hide": true]); store.places.removeAll { $0.id == place.id } }
            }
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(LinearGradient(colors: [look.1.opacity(0.12), .clear], startPoint: .top, endPoint: .center))
        .background(Look.card)
        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous).stroke(Look.line.opacity(0.9), lineWidth: 1))
        .shadow(color: .black.opacity(0.07), radius: 6, y: 3)
    }

    private func line(_ symbol: String, _ words: String, _ color: Color) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 6) {
            Image(systemName: symbol).font(.footnote).foregroundColor(color)
            Text(verbatim: words).font(.subheadline).foregroundColor(Look.ink).fixedSize(horizontal: false, vertical: true)
        }
    }

    // Some places list two numbers with a dot between them. Each gets its own button.
    private var phones: [(String, URL)] {
        place.phone.components(separatedBy: " \u{00B7} ").compactMap { number in
            let digits = number.filter { $0.isNumber }
            guard digits.count >= 10, let url = URL(string: "tel:" + digits) else { return nil }
            return (number, url)
        }
    }
    private var siteLink: URL? {
        guard let url = URL(string: place.site), url.scheme == "https" || url.scheme == "http" else { return nil }
        return url
    }
    private var mapLink: URL? {
        if place.addr.isEmpty { return nil }
        var parts = URLComponents(string: "https://maps.apple.com/")
        parts?.queryItems = [URLQueryItem(name: "q", value: place.name + ", " + place.addr + ", " + (place.town.isEmpty ? "Blythe" : place.town) + ", CA")]
        return parts?.url
    }
}

// Works out from the written hours whether a place is open at this moment in Blythe. Nil when the wording can't be read for sure. The same rules as the website's openNow.
enum OpenHours {
    private static let days = ["sunday", "monday", "tuesday", "wednesday", "thursday", "friday", "saturday"]

    static func now(_ hours: String, at date: Date = Date()) -> Bool? {
        if hours.isEmpty { return nil }
        var t = hours.lowercased()
        if t.hasPrefix("every day,") { t = "sunday to saturday," + t.dropFirst(10) }
        if t.range(of: "first|second|third|last|every other|appointment|season|summer|winter|holiday", options: .regularExpression) != nil { return nil }
        if t == "open 24 hours" { return true }
        let D = "(?:sun|mon|tues|wednes|thurs|fri|satur)day", T = #"(?:\d{1,2}(?::\d\d)?\s*[ap]m|noon)"#
        let spans = groups(t, "(" + D + #"(?:(?:\s*,\s*|\s+and\s+|\s+to\s+)"# + D + #")*)(?:\s+only)?[,\s]+("# + T + #")\s+to\s+("# + T + ")")
        var open: [Int: [(Int, Int)]] = [:]
        for m in spans {
            let list = m[1].replacingOccurrences(of: #"\s*,\s*|\s+and\s+"#, with: "|", options: .regularExpression)
            guard let a = minutes(m[2]), let b = minutes(m[3]), b > a else { return nil }
            for part in list.components(separatedBy: "|") {
                let ends = part.components(separatedBy: " to ").compactMap { days.firstIndex(of: $0.trimmingCharacters(in: .whitespaces)) }
                guard let first = ends.first, let last = ends.last else { return nil }
                var d = first
                while true { open[d, default: []].append((a, b)); if d == last { break }; d = (d + 1) % 7 }
            }
        }
        if open.isEmpty { return nil }
        var cal = Calendar(identifier: .gregorian)
        cal.timeZone = TimeZone(identifier: "America/Los_Angeles") ?? .current
        let c = cal.dateComponents([.weekday, .hour, .minute], from: date)
        let day = (c.weekday ?? 1) - 1, at = (c.hour ?? 0) * 60 + (c.minute ?? 0)
        if let shut = groups(t, #"closed\s+("# + T + #")\s+to\s+("# + T + ")").first, let a = minutes(shut[1]), let b = minutes(shut[2]), at >= a, at < b { return false }
        return (open[day] ?? []).contains { at >= $0.0 && at < $0.1 }
    }

    private static func minutes(_ x: String) -> Int? {
        if x == "noon" { return 720 }
        guard let m = groups(x, #"(\d{1,2})(?::(\d\d))?\s*([ap])m"#).first, let h = Int(m[1]) else { return nil }
        return (h % 12 + (m[3] == "p" ? 12 : 0)) * 60 + (Int(m[2]) ?? 0)
    }

    // Every match, with each part in brackets. A part that isn't there is empty.
    private static func groups(_ text: String, _ pattern: String) -> [[String]] {
        guard let rx = try? NSRegularExpression(pattern: pattern) else { return [] }
        let ns = text as NSString
        return rx.matches(in: text, range: NSRange(location: 0, length: ns.length)).map { m in
            (0..<m.numberOfRanges).map { m.range(at: $0).location == NSNotFound ? "" : ns.substring(with: m.range(at: $0)) }
        }
    }
}
