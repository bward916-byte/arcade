import SwiftUI

// For sale and wanted, services offered and services wanted.
struct MarketView: View {
    var root = false
    @EnvironmentObject var store: Store
    @State private var tab = "sale"
    @State private var find = ""
    @State private var showPost = false
    @State private var showLocal = false

    private let tabs = [["sale", "For sale"], ["services", "Services"], ["needed", "Service wanted"]]
    private let tabPhoto = ["sale": "nav/nav-sale", "services": "nav/dir-trades", "needed": "nav/wanted"]
    private let empty = ["sale": "Nothing for sale or wanted right now.", "services": "No services listed yet.", "needed": "Nobody is asking for a service right now.", "rent": "Nothing listed here yet.", "hand": "Nobody has asked for a hand or offered one yet."]
    private let postWords = ["sale": "Sell something or ask for it", "services": "List your service", "needed": "Ask for a service", "rent": "List a home, equipment or commercial property", "hand": "Ask for a hand or offer one"]

    var body: some View {
        let words = find.lowercased().split(separator: " ").map(String.init)
        let all = store.listings(of: tab)
        let rows = all.filter { item in
            let hay = (item.title + " " + item.text + " " + item.area).lowercased()
            return words.allSatisfy { hay.contains($0) }
        }
        Page {
            Banner(title: "Market", line: "For sale, wanted and local services", symbol: "tag.fill", color: Color(red: 0.76, green: 0.25, blue: 0.05), photo: "market")
            HStack(spacing: 8) {
                ForEach(tabs, id: \.self) { pair in
                    Button { Haptic.tap(); tab = pair[0] } label: { PicTile(words: pair[1], photo: tabPhoto[pair[0]] ?? "nav/nav-sale", chosen: tab == pair[0]) }
                        .buttonStyle(PressStyle())
                }
            }
            // Lost pets and Jobs live here now, under the three market tabs.
            HStack(spacing: 8) {
                NavigationLink(value: Route.pets) { PicTile(words: "Lost pets", photo: "nav/dir-pets") }
                NavigationLink(value: Route.jobs) { PicTile(words: "Jobs", photo: "nav/jobs") }
            }
            .buttonStyle(PressStyle())
            // Places for rent by their owners, and neighbors asking for a hand or offering one.
            HStack(spacing: 8) {
                Button { Haptic.tap(); tab = "rent" } label: { PicTile(words: "Rent and lease", photo: "nav/dir-home", chosen: tab == "rent") }
                Button { Haptic.tap(); tab = "hand" } label: { PicTile(words: "Lend a hand", photo: "nav/nav-services", chosen: tab == "hand") }
            }
            .buttonStyle(PressStyle())
            Button { showPost = true } label: {
                HStack { Image(systemName: "plus.circle.fill"); Text(postWords[tab] ?? "Post a listing") }.frame(maxWidth: .infinity)
            }
            .buttonStyle(MainButton())
            if tab != "sale" {
                Text(tab == "rent" ? "Homes and equipment for rent, and commercial property for lease or sale. Free to list. Posted by owners and neighbors; Blythe Local has not checked them. See a place in person before you pay a deposit." : tab == "hand" ? "Neighbors helping neighbors: a ride, diapers until payday, yard work, a teen looking for odd jobs." : "Free to list. Listings are not checked for licenses or insurance.").font(.footnote).foregroundColor(Look.soft)
            }
            if tab == "sale" {
                let grown = all.filter { $0.local && !$0.sold }
                Card {
                    Text("Grown and made in the valley").font(.headline).foregroundColor(Look.ink)
                    Text(grown.isEmpty ? "Eggs, citrus, dates, honey, plants and things made here. Nothing listed yet." : "Eggs, citrus, dates, honey, plants and things made here.").font(.subheadline).foregroundColor(Look.soft)
                    ForEach(grown.prefix(6)) { item in
                        NavigationLink(value: Route.listing(item)) {
                            HStack(spacing: 8) {
                                Image(systemName: "leaf.fill").foregroundColor(Color(red: 0.18, green: 0.42, blue: 0.23))
                                Text(item.title).font(.subheadline.weight(.semibold)).foregroundColor(Look.ink).lineLimit(1)
                                Spacer(minLength: 6)
                                if !item.price.isEmpty { Text(item.price).font(.subheadline.weight(.bold)).foregroundColor(Look.ink) }
                            }
                            .padding(.vertical, 8).padding(.horizontal, 10)
                            .background(Look.grey)
                            .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                        }
                        .buttonStyle(PressStyle())
                    }
                    Button { showLocal = true } label: { HStack { Image(systemName: "plus.circle.fill"); Text("List yours") }.frame(maxWidth: .infinity) }.buttonStyle(SoftButton())
                }
            }
            if all.count > 3 {
                Text("Search these listings").font(.subheadline.weight(.semibold)).foregroundColor(Look.ink)
                TextField("", text: $find).warmField().autocorrectionDisabled().submitLabel(.search).accessibilityLabel("Search these listings")
            }
            if rows.isEmpty {
                if store.loading { LoadingCards() }
                else if !all.isEmpty { ListNote(symbol: "magnifyingglass", words: "Nothing matches that.") }
                else { ListNote(symbol: "tag", words: (empty[tab] ?? "") + " Posting is free and takes a minute.") }
            }
            ForEach(rows) { item in
                NavigationLink(value: Route.listing(item)) { ListingCard(item: item) }.buttonStyle(PressStyle())
            }
        }
        .navigationTitle("")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar(root ? .hidden : .visible, for: .navigationBar)
        .sheet(isPresented: $showPost) { PostListingView(kind: tab == "hand" ? "handneed" : tab) }
        .sheet(isPresented: $showLocal) { PostListingView(kind: "sale", local: true) }
        .task { await store.load() }
        .refreshable { await store.load(force: true) }
    }
}

enum ListingLook {
    static func name(_ kind: String) -> String {
        ["sale": "For sale", "wanted": "Wanted", "yardsale": "Garage sale", "homes": "Home by owner", "services": "Service", "needed": "Service wanted", "oddjob": "Odd job", "rent": "Home for rent", "rentgear": "Equipment for rent", "space": "Commercial property", "handneed": "Need a hand", "handoffer": "Can lend a hand"][kind] ?? "For sale"
    }
    static func symbol(_ kind: String) -> String {
        ["sale": "tag.fill", "wanted": "magnifyingglass", "yardsale": "signpost.right.fill", "homes": "house.fill", "rent": "house.fill", "rentgear": "wrench.and.screwdriver.fill", "space": "building.2.fill", "handneed": "hand.raised.fill", "handoffer": "hands.sparkles.fill", "services": "wrench.and.screwdriver.fill", "needed": "hand.raised.fill", "oddjob": "hammer.fill"][kind] ?? "tag.fill"
    }
    static func color(_ kind: String) -> Color {
        switch kind {
        case "wanted": return Color(red: 0.49, green: 0.23, blue: 0.93)
        case "yardsale": return Color(red: 0.71, green: 0.33, blue: 0.04)
        case "homes", "rent": return Color(red: 0.01, green: 0.41, blue: 0.63)
        case "space": return Color(red: 0.71, green: 0.33, blue: 0.04)
        case "handneed": return Color(red: 0.75, green: 0.07, blue: 0.24)
        case "handoffer", "rentgear": return Color(red: 0.30, green: 0.49, blue: 0.06)
        case "services": return Color(red: 0.06, green: 0.46, blue: 0.43)
        case "needed": return Color(red: 0.01, green: 0.41, blue: 0.63)
        case "oddjob": return Color(red: 0.30, green: 0.49, blue: 0.06)
        default: return Color(red: 0.76, green: 0.25, blue: 0.05)
        }
    }
    static func days(_ item: Listing) -> String {
        let first = item.saleFrom.isEmpty ? item.to : item.saleFrom
        if first.isEmpty { return "" }
        return first == item.to ? Site.niceDay(item.to) : Site.niceDay(first) + " to " + Site.niceDay(item.to)
    }
}

struct ListingCard: View {
    let item: Listing
    @EnvironmentObject var store: Store
    var body: some View {
        Card {
            HStack(alignment: .top, spacing: 12) {
                if let first = item.photos.first {
                    AsyncImage(url: Site.photo(first)) { image in image.resizable().scaledToFill() } placeholder: { Look.line.opacity(0.5) }
                        .frame(width: 76, height: 76).clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                } else {
                    Chip(symbol: ListingLook.symbol(item.kind), color: ListingLook.color(item.kind), size: 54)
                }
                VStack(alignment: .leading, spacing: 5) {
                    HStack(alignment: .firstTextBaseline) {
                        Text(item.title).font(.headline).foregroundColor(Look.ink).multilineTextAlignment(.leading)
                        Spacer(minLength: 6)
                        if !item.price.isEmpty { Text(item.price).font(.headline).foregroundColor(Look.ink) }
                    }
                    if item.kind == "yardsale", !ListingLook.days(item).isEmpty {
                        Text(ListingLook.days(item) + (item.hours.isEmpty ? "" : " · " + item.hours)).font(.subheadline.weight(.semibold)).foregroundColor(Look.ink)
                    }
                    if !item.homeLine.isEmpty { Text(item.homeLine).font(.subheadline.weight(.semibold)).foregroundColor(Look.ink) }
                    if item.kind == "services" { let mine = store.reviews(of: item.id); if !mine.isEmpty { Stars(reviews: mine) } }
                    if !item.text.isEmpty { Text(item.text).font(.subheadline).foregroundColor(Look.soft).lineLimit(2).multilineTextAlignment(.leading) }
                    HStack(spacing: 8) {
                        Tag(words: item.sold ? "Sold" : ListingLook.name(item.kind), color: item.sold ? Look.soft : ListingLook.color(item.kind))
                        if item.local && !item.sold { Tag(words: "Grown or made here", symbol: "leaf.fill", color: Color(red: 0.18, green: 0.42, blue: 0.23)) }
                        if !item.area.isEmpty { Text(item.area).font(.footnote).foregroundColor(Look.soft) }
                        Text(Site.ago(item.ts)).font(.footnote).foregroundColor(Look.soft)
                    }
                }
            }
        }
    }
}

struct ListingView: View {
    let original: Listing
    @State private var showWrite = false
    @State private var showReview = false
    @State private var showEdit = false
    @State private var showSignIn = false
    @State private var sureRemove = false
    @State private var ownerNote = ""
    @EnvironmentObject var store: Store
    @EnvironmentObject var account: Account
    @Environment(\.dismiss) private var dismiss
    @State private var report = ""
    @State private var owner = false
    init(listing: Listing) { original = listing }

    // The newest copy of the listing, so an edit shows as soon as it is saved.
    private var item: Listing { store.listings.first { $0.id == original.id } ?? original }

    var body: some View {
        let own = account.mine.first { $0.id == original.id }
        Page {
            if let own = own {
                VStack(alignment: .leading, spacing: 10) {
                    HStack(spacing: 8) {
                        Image(systemName: "person.crop.circle.fill.badge.checkmark").font(.headline)
                        Text("This is your listing").font(.headline)
                    }
                    .foregroundColor(.white)
                    Button { showEdit = true } label: { HStack { Image(systemName: "pencil"); Text("Edit it") }.frame(maxWidth: .infinity) }
                        .buttonStyle(MainButton())
                    HStack(spacing: 10) {
                        Button(item.sold ? "Mark as not sold" : (["services", "needed", "wanted", "oddjob", "rent", "rentgear", "space", "handneed", "handoffer"].contains(item.kind) ? "Close it" : "Mark as sold")) { change(own, item.sold ? "unsold" : "sold") }
                            .buttonStyle(MainButton(color: .white, words: Look.ink))
                        Button(sureRemove ? "Tap again to remove" : "Remove") { if sureRemove { change(own, "delete") } else { sureRemove = true } }
                            .buttonStyle(MainButton(color: Color(red: 0.73, green: 0.11, blue: 0.11), words: .white))
                    }
                    if !ownerNote.isEmpty { Text(ownerNote).font(.footnote).foregroundColor(.white) }
                }
                .padding(14)
                .background(LinearGradient(colors: [Look.teal, Look.green], startPoint: .topLeading, endPoint: .bottomTrailing))
                .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
            }
            HStack(spacing: 8) {
                Tag(words: item.sold ? "Sold" : ListingLook.name(item.kind), color: item.sold ? Look.soft : ListingLook.color(item.kind))
                if !item.area.isEmpty { Text(item.area).font(.footnote).foregroundColor(Look.soft) }
                Text(Site.ago(item.ts)).font(.footnote).foregroundColor(Look.soft)
            }
            HStack(alignment: .firstTextBaseline) {
                Text(item.title).font(.title2.weight(.bold)).foregroundColor(Look.ink)
                Spacer(minLength: 8)
                if !item.price.isEmpty { Text(item.price).font(.title3.weight(.bold)).foregroundColor(Look.ink) }
            }
            ForEach(item.photos, id: \.self) { id in WebPhoto(url: Site.photo(id), height: 240) }
            if item.kind == "yardsale", !ListingLook.days(item).isEmpty {
                Text(ListingLook.days(item) + (item.hours.isEmpty ? "" : " · " + item.hours)).font(.headline).foregroundColor(Look.ink)
            }
            if !item.homeLine.isEmpty { Text(item.homeLine).font(.headline).foregroundColor(Look.ink) }
            if !item.text.isEmpty { Text(item.text).font(.body).foregroundColor(Look.ink).textSelection(.enabled) }
            if let url = URL(string: item.link), item.link.hasPrefix("https://") {
                Link(destination: url) { HStack { Image(systemName: "link"); Text("See the owner's full listing") } }.buttonStyle(SoftButton())
            }
            if item.kind == "homes" {
                Text("Listed by the owner. Blythe Local is not a broker and has not checked this home.").font(.footnote).foregroundColor(Look.soft)
            }
            if item.kind != "yardsale", !item.hours.isEmpty { Text("Hours: " + item.hours).font(.subheadline).foregroundColor(Look.soft) }
            if !item.addr.isEmpty {
                Text(item.addr).font(.body).foregroundColor(Look.ink)
                if let url = mapLink {
                    Link(destination: url) { HStack { Image(systemName: "map.fill"); Text("Open in Maps") } }.buttonStyle(SoftButton())
                }
            }
            if !item.sold && own == nil {
                Button { showWrite = true } label: {
                    HStack { Image(systemName: "message.fill"); Text(item.kind == "needed" ? "Offer to help" : item.kind == "oddjob" ? "Ask about this job" : "Message") }.frame(maxWidth: .infinity)
                }
                .buttonStyle(MainButton())
            }
            if item.kind == "services" {
                let mine = store.reviews(of: item.id)
                SectionTitle(words: "Reviews from neighbors")
                if mine.isEmpty { Text("No reviews yet. If you have hired them, say how it went.").font(.subheadline).foregroundColor(Look.soft) }
                else { Stars(reviews: mine) }
                ForEach(mine) { review in
                    Card {
                        HStack(spacing: 2) {
                            ForEach(1...5, id: \.self) { n in Image(systemName: n <= review.stars ? "star.fill" : "star").font(.footnote).foregroundColor(Look.yellow) }
                            Text((review.name.isEmpty ? "A neighbor" : review.name) + " · " + Site.ago(review.first > 0 ? review.first : review.ts)).font(.footnote).foregroundColor(Look.soft).padding(.leading, 6)
                        }
                        if !review.text.isEmpty { Text(review.text).font(.subheadline).foregroundColor(Look.ink) }
                        if review.first > 0 {
                            HStack(spacing: 8) {
                                Tag(words: "Updated", symbol: "pencil")
                                Text(Site.ago(review.ts)).font(.footnote).foregroundColor(Look.soft)
                                if review.was > 0 && review.was != review.stars { Text("Was \(review.was) of 5 stars").font(.footnote).foregroundColor(Look.soft) }
                            }
                        }
                        if owner && !review.mine {
                            OwnerRemove(words: "Remove review") { try await Site.remove("/api/reviews/" + review.id); store.reviews.removeAll { $0.id == review.id } }
                        }
                    }
                }
                if own == nil { Button { showReview = true } label: { HStack { Image(systemName: "star.fill"); Text(mine.contains { $0.mine } ? "Update my review" : "Write a review") } }.buttonStyle(SoftButton()) }
            }
            HStack(spacing: 10) {
                ShareLink(item: Site.link(item.id)) {
                    HStack { Image(systemName: "square.and.arrow.up"); Text("Share") }
                }
                .buttonStyle(SoftButton())
                Button {
                    if report == "" { report = "sure"; return }
                    if report != "sure" { return }
                    report = "sending"
                    Task {
                        do { try await Site.report(listing: item.id); report = "done"; Haptic.done() } catch { report = "" }
                    }
                } label: {
                    HStack { Image(systemName: "flag.fill"); Text(report == "sure" ? "Tap again to report" : report == "done" ? "Reported. Thank you." : "Report") }
                }
                .buttonStyle(SoftButton())
                .disabled(report == "done" || report == "sending")
                .opacity(own == nil ? 1 : 0)
            }
            if !account.signedIn {
                Button { showSignIn = true } label: { HStack { Image(systemName: "pencil"); Text("Yours? Sign in to edit it") } }.buttonStyle(SoftButton())
            }
            if owner && own == nil {
                OwnerRemove(words: "Remove listing") { try await Site.remove("/api/docs/listings/" + item.id); store.listings.removeAll { $0.id == original.id }; dismiss() }
            }
        }
        .navigationTitle(ListingLook.name(item.kind))
        .navigationBarTitleDisplayMode(.inline)
        .fullScreenCover(isPresented: $showWrite) { MessageCover(title: item.title, listing: item.id) }
        .sheet(isPresented: $showReview) { WriteReviewView(listing: item) }
        .sheet(isPresented: $showSignIn) { AccountView() }
        .sheet(isPresented: $showEdit) { if let own = own { EditListingView(item: item, own: own) } }
        .task(id: account.key) { if account.signedIn && account.mine.isEmpty { await account.loadInbox() } }
        .task(id: account.key) { owner = (try? await Site.owner(account.key)) ?? false }
    }

    // Marks it sold, opens it again, or takes it down.
    private func change(_ own: OwnListing, _ action: String) {
        ownerNote = ""
        Task {
            do {
                try await Site.manage(own, action: action)
                Haptic.done()
                await store.load(force: true)
                await account.loadInbox()
                if action == "delete" { dismiss() }
            } catch { ownerNote = error.localizedDescription }
        }
    }

    private var mapLink: URL? {
        var parts = URLComponents(string: "https://maps.apple.com/")
        parts?.queryItems = [URLQueryItem(name: "q", value: item.addr + ", " + (item.area.isEmpty ? "Blythe" : item.area) + ", CA")]
        return parts?.url
    }
}

// The average of a service's reviews, as stars and a count.
struct Stars: View {
    let reviews: [Review]
    var body: some View {
        let average = Double(reviews.reduce(0) { $0 + $1.stars }) / Double(max(reviews.count, 1))
        HStack(spacing: 3) {
            ForEach(1...5, id: \.self) { n in
                Image(systemName: average >= Double(n) - 0.25 ? "star.fill" : average >= Double(n) - 0.75 ? "star.leadinghalf.filled" : "star").font(.footnote).foregroundColor(Look.yellow)
            }
            Text(String(format: "%.1f", average) + (reviews.count == 1 ? " · 1 review" : " · \(reviews.count) reviews")).font(.footnote.weight(.semibold)).foregroundColor(Look.ink)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(String(format: "%.1f stars from %d reviews", average, reviews.count))
    }
}

// A button only the owner sees, right on what it acts on. The first tap asks, the second does it.
struct OwnerRemove: View {
    let words: String
    let act: () async throws -> Void
    @State private var sure = false
    @State private var busy = false
    @State private var problem = ""

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Button {
                if !sure { Haptic.tap(); sure = true; return }
                busy = true; problem = ""
                Task {
                    do { try await act(); Haptic.done() } catch { problem = error.localizedDescription }
                    busy = false; sure = false
                }
            } label: {
                HStack(spacing: 6) { Image(systemName: "trash.fill"); Text(busy ? "Removing…" : sure ? "Tap again to remove" : LocalizedStringKey(words)) }
                    .font(.subheadline.weight(.semibold)).foregroundColor(.white)
                    .padding(.vertical, 9).padding(.horizontal, 14)
                    .background(Color(red: 0.73, green: 0.11, blue: 0.11)).clipShape(Capsule())
            }
            .buttonStyle(PressStyle())
            .disabled(busy)
            if !problem.isEmpty { Text(problem).font(.footnote).foregroundColor(.red) }
        }
    }
}

// A review of a service: stars, a few words, and a first name.
struct WriteReviewView: View {
    let listing: Listing
    @EnvironmentObject var account: Account
    @EnvironmentObject var store: Store
    @Environment(\.dismiss) private var dismiss
    @State private var stars = 0
    @State private var words = ""
    @AppStorage("firstName") private var name = ""
    // Whether a name was already known when the form opened. Typing one must not swap the box away mid-word.
    @State private var hadName = !(UserDefaults.standard.string(forKey: "firstName") ?? "").isEmpty
    @State private var problem = ""
    @State private var busy = false
    // Their own earlier review, when this is an update.
    private var earlier: Review? { store.reviews(of: listing.id).first { $0.mine } }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 12) {
                    if !account.signedIn {
                        Text("Sign in first, so each person reviews a service once. Your email is never shown.").font(.subheadline).foregroundColor(Look.soft)
                        SignInView()
                    } else {
                        Card {
                            Text(listing.title).font(.headline).foregroundColor(Look.ink)
                            if earlier != nil { Text("Your review will be marked as updated.").font(.footnote).foregroundColor(Look.soft) }
                            Text("How many stars?").font(.subheadline.weight(.semibold)).foregroundColor(Look.ink)
                            HStack(spacing: 8) {
                                ForEach(1...5, id: \.self) { n in
                                    Button { Haptic.tap(); stars = n } label: {
                                        Image(systemName: n <= stars ? "star.fill" : "star").font(.title2).foregroundColor(n <= stars ? Look.ink : Look.soft)
                                            .frame(width: 48, height: 48).background(n <= stars ? Look.yellow : Look.line).clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                                    }
                                    .buttonStyle(PressStyle())
                                    .accessibilityLabel("\(n) star" + (n == 1 ? "" : "s"))
                                }
                            }
                            Text("A few words (optional)").font(.subheadline.weight(.semibold)).foregroundColor(Look.ink)
                            TextEditor(text: $words)
                                .frame(minHeight: 100).padding(6)
                                .scrollContentBackground(.hidden).background(Color.white).clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                                .overlay(RoundedRectangle(cornerRadius: 10, style: .continuous).stroke(problem.isEmpty ? Look.line : Color.red, lineWidth: problem.isEmpty ? 1 : 2))
                                .accessibilityLabel("A few words, optional")
                            if account.signedIn && hadName {
                                Text("Posting as \(name)").font(.footnote).foregroundColor(Look.soft)
                            } else {
                                Text("Display name (optional)").font(.subheadline.weight(.semibold)).foregroundColor(Look.ink)
                                TextField("", text: $name).warmField().textContentType(.givenName).accessibilityLabel("First name, optional")
                            }
                            if !problem.isEmpty { Text(problem).font(.footnote).foregroundColor(.red) }
                            Button { send() } label: { HStack { Image(systemName: "star.fill"); Text(busy ? "Posting…" : earlier == nil ? "Post my review" : "Update my review") }.frame(maxWidth: .infinity) }
                                .buttonStyle(MainButton()).disabled(busy)
                        }
                    }
                }
                .padding(16)
            }
            .background(Look.page.ignoresSafeArea())
            .navigationTitle("Write a review")
            .navigationBarTitleDisplayMode(.inline)
            .onAppear { if stars == 0, let r = earlier { stars = r.stars; words = r.text } }
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) { Button("Cancel") { dismiss() }.buttonStyle(SoftButton()) }
            }
        }
    }

    private func send() {
        let text = words.trimmingCharacters(in: .whitespacesAndNewlines)
        if stars < 1 { problem = "Pick 1 to 5 stars."; return }
        busy = true; problem = ""
        let first = name.trimmingCharacters(in: .whitespacesAndNewlines)
        Account.keepName(first)
        UserDefaults.standard.set(first, forKey: "firstName")
        Task {
            do {
                try await Site.postReview(account.key, listing: listing.id, stars: stars, text: text, name: first)
                Haptic.done()
                if let rows = try? await Site.reviews() { store.reviews = rows }
                dismiss()
            } catch { problem = error.localizedDescription }
            busy = false
        }
    }
}

// Changing your own listing, in two short steps.
struct EditListingView: View {
    let item: Listing
    let own: OwnListing
    @EnvironmentObject var store: Store
    @Environment(\.dismiss) private var dismiss
    @State private var step = 0
    @State private var title: String
    @State private var price: String
    @State private var details: String
    @State private var area: String
    @State private var addr: String
    @State private var hours: String
    @State private var problem = ""
    @State private var wrong = ""
    @State private var busy = false
    private let towns = ["Blythe", "Ehrenberg", "Ripley", "Palo Verde", "Mesa Verde", "Cibola"]

    init(item: Listing, own: OwnListing) {
        self.item = item
        self.own = own
        _title = State(initialValue: item.title)
        _price = State(initialValue: item.price)
        _details = State(initialValue: item.text)
        _area = State(initialValue: item.area)
        _addr = State(initialValue: item.addr)
        _hours = State(initialValue: item.hours)
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 12) {
                    StepDots(step: step, of: 2)
                    Card {
                        if step == 0 {
                            label("Title")
                            TextField("", text: $title).warmField().accessibilityLabel("Title")
                                .overlay(RoundedRectangle(cornerRadius: 10, style: .continuous).stroke(wrong == "title" ? Color.red : Color.clear, lineWidth: 2))
                            if item.kind != "yardsale" {
                                label("Price")
                                TextField("", text: $price).warmField().accessibilityLabel("Price")
                                    .overlay(RoundedRectangle(cornerRadius: 10, style: .continuous).stroke(wrong == "price" ? Color.red : Color.clear, lineWidth: 2))
                            }
                            label("Details")
                            TextEditor(text: $details)
                                .frame(minHeight: 110).padding(6)
                                .scrollContentBackground(.hidden).background(Color.white).clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                                .overlay(RoundedRectangle(cornerRadius: 10, style: .continuous).stroke(wrong == "details" ? Color.red : Look.line, lineWidth: wrong == "details" ? 2 : 1))
                                .accessibilityLabel("Details")
                            Text("\(details.count) of 600 letters").font(.footnote).foregroundColor(details.count > 600 ? .red : Look.soft)
                        } else {
                            label(item.kind == "yardsale" || item.kind == "homes" ? "Address" : "Address or cross streets (optional)")
                            TextField("", text: $addr).warmField().accessibilityLabel("Address")
                                .overlay(RoundedRectangle(cornerRadius: 10, style: .continuous).stroke(wrong == "addr" ? Color.red : Color.clear, lineWidth: 2))
                            if item.kind != "homes" {
                                label(item.kind == "yardsale" ? "Hours" : "Hours (optional)")
                                TextField("", text: $hours).warmField().accessibilityLabel("Hours")
                            }
                        }
                        if !problem.isEmpty { Text(problem).font(.footnote).foregroundColor(.red) }
                    }
                    HStack(spacing: 10) {
                        if step == 1 {
                            Button { problem = ""; wrong = ""; withAnimation { step = 0 } } label: { HStack { Image(systemName: "chevron.left"); Text("Back") } }.buttonStyle(SoftButton())
                        }
                        Spacer()
                        if step == 0 {
                            Button { next() } label: { HStack { Text("Next"); Image(systemName: "chevron.right") } }.buttonStyle(MainButton())
                        } else {
                            Button { save() } label: { HStack { Image(systemName: "checkmark"); Text(busy ? "Saving…" : "Save changes") } }.buttonStyle(MainButton()).disabled(busy)
                        }
                    }
                }
                .padding(16)
            }
            .background(Look.page.ignoresSafeArea())
            .navigationTitle("Edit your listing")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) { Button("Cancel") { dismiss() }.buttonStyle(SoftButton()) }
            }
        }
    }

    private func label(_ words: String) -> some View {
        Text(words).font(.subheadline.weight(.semibold)).foregroundColor(Look.ink)
    }

    private func next() {
        problem = ""; wrong = ""
        let t = title.trimmingCharacters(in: .whitespacesAndNewlines)
        if t.count < 2 || t.count > 80 { wrong = "title"; problem = "Give it a short title, 2 to 80 letters."; return }
        if price.count > 30 { wrong = "price"; problem = "Keep the price short."; return }
        if details.count > 600 { wrong = "details"; problem = "Keep the details under 600 letters."; return }
        withAnimation { step = 1 }
    }

    private func save() {
        problem = ""; wrong = ""
        let place = addr.trimmingCharacters(in: .whitespacesAndNewlines)
        if (item.kind == "yardsale" || item.kind == "homes") && place.count < 4 { wrong = "addr"; problem = "Add the address."; return }
        busy = true
        Task {
            do {
                try await Site.update(own, from: item, title: title.trimmingCharacters(in: .whitespacesAndNewlines), price: item.kind == "yardsale" ? "" : price.trimmingCharacters(in: .whitespacesAndNewlines),
                                      text: details.trimmingCharacters(in: .whitespacesAndNewlines), area: area, addr: place, hours: hours.trimmingCharacters(in: .whitespacesAndNewlines))
                Haptic.done()
                await store.load(force: true)
                dismiss()
            } catch { problem = error.localizedDescription }
            busy = false
        }
    }
}
