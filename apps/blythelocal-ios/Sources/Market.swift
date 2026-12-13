import SwiftUI

// For sale, wanted and garage sales.
struct MarketView: View {
    var root = false
    @EnvironmentObject var store: Store
    @State private var tab = "sale"
    @State private var find = ""
    @State private var showPost = false

    private let tabs = [["sale", "For sale"], ["wanted", "Wanted"], ["yardsale", "Garage sales"], ["homes", "Homes"]]
    private let empty = ["sale": "Nothing for sale right now.", "wanted": "Nobody is looking for anything right now.", "yardsale": "No garage sales coming up.", "homes": "No homes listed by their owners right now."]

    var body: some View {
        let words = find.lowercased().split(separator: " ").map(String.init)
        let all = store.listings(of: tab)
        let rows = all.filter { item in
            let hay = (item.title + " " + item.text + " " + item.area).lowercased()
            return words.allSatisfy { hay.contains($0) }
        }
        Page {
            Banner(title: "For Sale", line: "For sale, wanted, garage sales and homes by owner", symbol: "tag.fill", color: Color(red: 0.76, green: 0.25, blue: 0.05))
            Picker("Kind of listing", selection: $tab) {
                ForEach(tabs, id: \.self) { pair in Text(pair[1]).tag(pair[0]) }
            }
            .pickerStyle(.segmented)
            Button { showPost = true } label: {
                HStack { Image(systemName: "plus.circle.fill"); Text(tab == "wanted" ? "Post what you are looking for" : tab == "yardsale" ? "Post a garage sale" : tab == "homes" ? "List your home for sale" : "Post something for sale") }.frame(maxWidth: .infinity)
            }
            .buttonStyle(MainButton())
            if tab == "homes" {
                Text("Listed by the owners themselves. Blythe Local is not a broker and has not checked these homes. Visit in person and use a title or escrow company before any money changes hands.").font(.footnote).foregroundColor(Look.soft)
            }
            if all.count > 3 {
                Text("Search these listings").font(.subheadline.weight(.semibold)).foregroundColor(Look.ink)
                TextField("", text: $find).textFieldStyle(.roundedBorder).autocorrectionDisabled().submitLabel(.search).accessibilityLabel("Search these listings")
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
        .sheet(isPresented: $showPost) { PostListingView(kind: tab) }
        .task { await store.load() }
        .refreshable { await store.load(force: true) }
    }
}

enum ListingLook {
    static func name(_ kind: String) -> String {
        ["sale": "For sale", "wanted": "Wanted", "yardsale": "Garage sale", "homes": "Home by owner", "services": "Service", "needed": "Service wanted", "oddjob": "Odd job"][kind] ?? "For sale"
    }
    static func symbol(_ kind: String) -> String {
        ["sale": "tag.fill", "wanted": "magnifyingglass", "yardsale": "signpost.right.fill", "homes": "house.fill", "services": "wrench.and.screwdriver.fill", "needed": "hand.raised.fill", "oddjob": "hammer.fill"][kind] ?? "tag.fill"
    }
    static func color(_ kind: String) -> Color {
        switch kind {
        case "wanted": return Color(red: 0.49, green: 0.23, blue: 0.93)
        case "yardsale": return Color(red: 0.71, green: 0.33, blue: 0.04)
        case "homes": return Color(red: 0.01, green: 0.41, blue: 0.63)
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
                        if !item.price.isEmpty { Text(item.price).font(.headline).foregroundColor(Color(red: 0.76, green: 0.25, blue: 0.05)) }
                    }
                    if item.kind == "yardsale", !ListingLook.days(item).isEmpty {
                        Text(ListingLook.days(item) + (item.hours.isEmpty ? "" : " · " + item.hours)).font(.subheadline.weight(.semibold)).foregroundColor(Look.ink)
                    }
                    if !item.homeLine.isEmpty { Text(item.homeLine).font(.subheadline.weight(.semibold)).foregroundColor(Look.ink) }
                    if item.kind == "services" { let mine = store.reviews(of: item.id); if !mine.isEmpty { Stars(reviews: mine) } }
                    if !item.text.isEmpty { Text(item.text).font(.subheadline).foregroundColor(Look.soft).lineLimit(2).multilineTextAlignment(.leading) }
                    HStack(spacing: 8) {
                        Tag(words: item.sold ? "Sold" : ListingLook.name(item.kind), color: item.sold ? Look.soft : ListingLook.color(item.kind))
                        if !item.area.isEmpty { Text(item.area).font(.footnote).foregroundColor(Look.soft) }
                        Text(Site.ago(item.ts)).font(.footnote).foregroundColor(Look.soft)
                    }
                }
            }
        }
    }
}

struct ListingView: View {
    let item: Listing
    @State private var showWrite = false
    @State private var showReview = false
    @EnvironmentObject var store: Store
    @State private var report = ""
    init(listing: Listing) { item = listing }

    var body: some View {
        Page {
            HStack(spacing: 8) {
                Tag(words: item.sold ? "Sold" : ListingLook.name(item.kind), color: item.sold ? Look.soft : ListingLook.color(item.kind))
                if !item.area.isEmpty { Text(item.area).font(.footnote).foregroundColor(Look.soft) }
                Text(Site.ago(item.ts)).font(.footnote).foregroundColor(Look.soft)
            }
            HStack(alignment: .firstTextBaseline) {
                Text(item.title).font(.title2.weight(.bold)).foregroundColor(Look.ink)
                Spacer(minLength: 8)
                if !item.price.isEmpty { Text(item.price).font(.title3.weight(.bold)).foregroundColor(Color(red: 0.76, green: 0.25, blue: 0.05)) }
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
            if !item.sold {
                Button { showWrite = true } label: {
                    HStack { Image(systemName: "envelope.fill"); Text(item.kind == "needed" ? "Offer to help" : item.kind == "oddjob" ? "Ask about this job" : "Send a message") }.frame(maxWidth: .infinity)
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
                            Text((review.name.isEmpty ? "A neighbor" : review.name) + " · " + Site.ago(review.ts)).font(.footnote).foregroundColor(Look.soft).padding(.leading, 6)
                        }
                        Text(review.text).font(.subheadline).foregroundColor(Look.ink)
                    }
                }
                Button { showReview = true } label: { HStack { Image(systemName: "star.fill"); Text("Write a review") } }.buttonStyle(SoftButton())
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
            }
        }
        .navigationTitle(ListingLook.name(item.kind))
        .navigationBarTitleDisplayMode(.inline)
        .sheet(isPresented: $showWrite) { WriteMessageView(listing: item) }
        .sheet(isPresented: $showReview) { WriteReviewView(listing: item) }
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

// A review of a service: stars, a few words, and a first name.
struct WriteReviewView: View {
    let listing: Listing
    @EnvironmentObject var account: Account
    @EnvironmentObject var store: Store
    @Environment(\.dismiss) private var dismiss
    @State private var stars = 0
    @State private var words = ""
    @State private var name = UserDefaults.standard.string(forKey: "firstName") ?? ""
    @State private var problem = ""
    @State private var busy = false
    @State private var done = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 12) {
                    if !account.signedIn {
                        Text("Sign in first, so each person reviews a service once. Your email is never shown.").font(.subheadline).foregroundColor(Look.soft)
                        SignInView()
                    } else if done {
                        ListNote(symbol: "checkmark.circle.fill", words: "Thank you. Your review is posted.")
                        Button { dismiss() } label: { Text("Done").frame(maxWidth: .infinity) }.buttonStyle(MainButton())
                    } else {
                        Card {
                            Text(listing.title).font(.headline).foregroundColor(Look.ink)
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
                            Text("Your own experience").font(.subheadline.weight(.semibold)).foregroundColor(Look.ink)
                            TextEditor(text: $words)
                                .frame(minHeight: 100).padding(6)
                                .overlay(RoundedRectangle(cornerRadius: 10, style: .continuous).stroke(problem.isEmpty ? Look.line : Color.red, lineWidth: problem.isEmpty ? 1 : 2))
                                .accessibilityLabel("Your own experience")
                            Text("A sentence or two about work they did for you.").font(.footnote).foregroundColor(Look.soft)
                            Text("First name (optional)").font(.subheadline.weight(.semibold)).foregroundColor(Look.ink)
                            TextField("", text: $name).textFieldStyle(.roundedBorder).textContentType(.givenName).accessibilityLabel("First name, optional")
                            if !problem.isEmpty { Text(problem).font(.footnote).foregroundColor(.red) }
                            Button { send() } label: { HStack { Image(systemName: "star.fill"); Text(busy ? "Posting…" : "Post my review") }.frame(maxWidth: .infinity) }
                                .buttonStyle(MainButton()).disabled(busy)
                        }
                    }
                }
                .padding(16)
            }
            .background(Look.page.ignoresSafeArea())
            .navigationTitle("Write a review")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) { Button("Cancel") { dismiss() }.buttonStyle(SoftButton()) }
            }
        }
    }

    private func send() {
        let text = words.trimmingCharacters(in: .whitespacesAndNewlines)
        if stars < 1 { problem = "Pick 1 to 5 stars."; return }
        if text.count < 10 { problem = "Write a sentence or two about your own experience."; return }
        busy = true; problem = ""
        let first = name.trimmingCharacters(in: .whitespacesAndNewlines)
        UserDefaults.standard.set(first, forKey: "firstName")
        Task {
            do {
                try await Site.postReview(account.key, listing: listing.id, stars: stars, text: text, name: first)
                Haptic.done(); done = true
                await store.load(force: true)
            } catch { problem = error.localizedDescription }
            busy = false
        }
    }
}
