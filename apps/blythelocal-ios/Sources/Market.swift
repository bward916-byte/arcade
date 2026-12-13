import SwiftUI

// For sale, wanted and garage sales.
struct MarketView: View {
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
    }

    private var mapLink: URL? {
        var parts = URLComponents(string: "https://maps.apple.com/")
        parts?.queryItems = [URLQueryItem(name: "q", value: item.addr + ", " + (item.area.isEmpty ? "Blythe" : item.area) + ", CA")]
        return parts?.url
    }
}
