import SwiftUI

// People offering work, people asking for it, and the checked directory of local businesses and offices.
struct ServicesView: View {
    var root = false
    @EnvironmentObject var store: Store
    @State private var find = ""
    @State private var opened: Set<String> = []
    @State private var showPost = false

    private static let groupPhoto: [String: String] = ["Government and paperwork": "dir-gov", "Health": "dir-health", "Getting around": "dir-around", "Food and groceries": "dir-food",
        "Places to eat": "dir-eat", "Places to stay": "era-freeway", "Banks, mail and shipping": "dir-mail", "Auto and tires": "dir-auto", "Home and hardware": "dir-home", "Licensed trades": "dir-trades", "Farm and feed": "bn-crops",
        "Kids and school": "dir-kids", "Pets and vets": "dir-pets", "Churches": "dir-church", "Dump and recycling": "dir-dump", "Utilities": "dir-util"]
    private static let groupLook: [String: (String, Color)] = [
        "Government and paperwork": ("building.columns.fill", Color(red: 0.28, green: 0.33, blue: 0.41)),
        "Health": ("cross.fill", Color(red: 0.75, green: 0.07, blue: 0.24)),
        "Getting around": ("car.fill", Color(red: 0.01, green: 0.41, blue: 0.63)),
        "Food and groceries": ("cart.fill", Color(red: 0.08, green: 0.50, blue: 0.24)),
        "Places to eat": ("fork.knife", Color(red: 0.76, green: 0.25, blue: 0.05)),
        "Places to stay": ("bed.double.fill", Color(red: 0.01, green: 0.41, blue: 0.63)),
        "Auto and tires": ("steeringwheel", Color(red: 0.20, green: 0.25, blue: 0.33)),
        "Home and hardware": ("house.fill", Color(red: 0.71, green: 0.33, blue: 0.04)),
        "Licensed trades": ("wrench.and.screwdriver.fill", Color(red: 0.06, green: 0.46, blue: 0.43)),
        "Farm and feed": ("leaf.fill", Color(red: 0.30, green: 0.49, blue: 0.06)),
        "Kids and school": ("graduationcap.fill", Color(red: 0.49, green: 0.23, blue: 0.93)),
        "Pets and vets": ("pawprint.fill", Color(red: 0.63, green: 0.38, blue: 0.03)),
        "Dump and recycling": ("trash.fill", Color(red: 0.34, green: 0.33, blue: 0.31)),
        "Utilities": ("bolt.fill", Color(red: 0.79, green: 0.54, blue: 0.02))
    ]

    var body: some View {
        let words = find.lowercased().split(separator: " ").map(String.init)
        let posted = (store.listings(of: "services") + store.listings(of: "needed")).filter { !$0.sold }
        let shown = store.places.filter { place in
            let hay = (place.name + " " + place.group + " " + place.note + " " + place.addr).lowercased()
            return words.allSatisfy { hay.contains($0) }
        }
        Page {
            Banner(title: "Businesses", line: "Neighbors for hire, and checked local businesses", symbol: "wrench.and.screwdriver.fill", color: Color(red: 0.01, green: 0.41, blue: 0.63), photo: "businesses")
            if words.isEmpty {
                Button { showPost = true } label: {
                    HStack { Image(systemName: "plus.circle.fill"); Text("List your service, or ask for one") }.frame(maxWidth: .infinity)
                }
                .buttonStyle(MainButton())
            }
            if !posted.isEmpty && words.isEmpty {
                SectionTitle(words: "Listed by neighbors")
                ForEach(posted) { item in
                    NavigationLink(value: Route.listing(item)) { ListingCard(item: item) }.buttonStyle(PressStyle())
                }
            }
            SectionTitle(words: "Local businesses and offices")
            Text("Checked against their own website or office page. Hours change, so call before a long drive.").font(.footnote).foregroundColor(Look.soft)
            Text("Find a business or office").font(.subheadline.weight(.semibold)).foregroundColor(Look.ink).padding(.top, 2)
            TextField("", text: $find)
                .warmField()
                .autocorrectionDisabled()
                .submitLabel(.search)
                .accessibilityLabel("Find a business or office")
            if store.places.isEmpty {
                if store.loading { LoadingCards() }
                else { ListNote(symbol: "wifi.slash", words: "The directory could not be loaded. Check your signal.") { Task { await store.load(force: true) } } }
            } else if shown.isEmpty {
                ListNote(symbol: "magnifyingglass", words: "Nothing matches that.")
            }
            ForEach(store.groups, id: \.self) { group in
                let rows = shown.filter { $0.group == group }
                if !rows.isEmpty {
                    let look = Self.groupLook[group] ?? ("building.2.fill", Look.green)
                    let isOpen = !words.isEmpty || opened.contains(group)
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
                            Text(group).font(.headline).foregroundColor(Look.ink)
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
                    .accessibilityLabel("\(group), \(rows.count) places")
                    if isOpen {
                        ForEach(rows) { place in PlaceCard(place: place).transition(.opacity.combined(with: .move(edge: .top))) }
                    }
                }
            }
        }
        .navigationTitle("")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar(root ? .hidden : .visible, for: .navigationBar)
        .sheet(isPresented: $showPost) { PostListingView(kind: "services") }
        .task { await store.load() }
        .refreshable { await store.load(force: true) }
    }
}

struct PlaceCard: View {
    let place: Place
    var body: some View {
        Card {
            HStack(alignment: .center, spacing: 10) {
                if let url = URL(string: place.logo), !place.logo.isEmpty {
                    AsyncImage(url: url) { shown in
                        if let image = shown.image { image.resizable().scaledToFit() } else { Color.clear }
                    }
                    .frame(width: 36, height: 36).padding(4).background(Color.white)
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                    .overlay(RoundedRectangle(cornerRadius: 12).stroke(Look.ink.opacity(0.12)))
                    .accessibilityHidden(true)
                }
                Text(place.name).font(.headline).foregroundColor(Look.ink)
                Spacer(minLength: 6)
                if !place.town.isEmpty { Tag(words: place.town, color: Look.clay) }
            }
            if !place.hours.isEmpty { Text(place.hours).font(.subheadline.weight(.semibold)).foregroundColor(Look.ink) }
            if !place.addr.isEmpty { Text(place.addr).font(.subheadline).foregroundColor(Look.ink) }
            if !place.note.isEmpty { Text(place.note).font(.footnote).foregroundColor(Look.soft) }
            HStack(spacing: 10) {
                if let url = phoneLink {
                    Link(destination: url) { HStack { Image(systemName: "phone.fill"); Text(place.phone) } }.buttonStyle(SoftButton())
                }
                if let url = mapLink {
                    Link(destination: url) { HStack { Image(systemName: "map.fill"); Text("Maps") } }.buttonStyle(SoftButton())
                }
            }
        }
    }

    private var phoneLink: URL? {
        let digits = place.phone.filter { $0.isNumber }
        return digits.count >= 10 ? URL(string: "tel:" + digits) : nil
    }
    private var mapLink: URL? {
        if place.addr.isEmpty { return nil }
        var parts = URLComponents(string: "https://maps.apple.com/")
        parts?.queryItems = [URLQueryItem(name: "q", value: place.addr + ", " + (place.town.isEmpty ? "Blythe" : place.town) + ", CA")]
        return parts?.url
    }
}
