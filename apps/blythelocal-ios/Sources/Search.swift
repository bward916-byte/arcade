import SwiftUI

// One box that looks through the news, the listings, the directory and the map places.
struct SearchView: View {
    @EnvironmentObject var store: Store
    @State private var find = ""
    @FocusState private var typing: Bool

    var body: some View {
        let words = find.lowercased().split(separator: " ").map(String.init)
        let match: (String) -> Bool = { hay in let low = hay.lowercased(); return words.allSatisfy { low.contains($0) } }
        let stories = words.isEmpty ? [] : Array(store.news.filter { match($0.title + " " + $0.body) }.prefix(8))
        let listings = words.isEmpty ? [] : Array(store.listings.filter { !$0.sold && match($0.title + " " + $0.text + " " + $0.area) }.prefix(8))
        let places = words.isEmpty ? [] : Array(store.places.filter { match($0.name + " " + $0.group + " " + $0.note + " " + $0.addr) }.prefix(8))
        let spots = words.isEmpty ? [] : Array(store.spots.filter { match($0.name + " " + $0.text) }.prefix(6))
        Page {
            Banner(title: "Search", line: "News, listings, businesses and places", symbol: "magnifyingglass", color: Color(red: 0.04, green: 0.42, blue: 0.23))
            Text("What are you looking for?").font(.subheadline.weight(.semibold)).foregroundColor(Look.ink)
            TextField("", text: $find)
                .textFieldStyle(.roundedBorder)
                .autocorrectionDisabled()
                .submitLabel(.search)
                .focused($typing)
                .accessibilityLabel("What are you looking for?")
            Text("Like: dentist, DMV, truck, river, landfill").font(.footnote).foregroundColor(Look.soft)
            if !words.isEmpty && stories.isEmpty && listings.isEmpty && places.isEmpty && spots.isEmpty {
                ListNote(symbol: "magnifyingglass", words: "Nothing matches that. Try one shorter word.")
            }
            if !places.isEmpty {
                SectionTitle(words: "Businesses and offices")
                ForEach(places) { place in PlaceCard(place: place) }
            }
            if !listings.isEmpty {
                SectionTitle(words: "Listings")
                ForEach(listings) { item in
                    NavigationLink(value: Route.listing(item)) { ListingCard(item: item) }.buttonStyle(PressStyle())
                }
            }
            if !spots.isEmpty {
                SectionTitle(words: "Places to go")
                ForEach(spots) { spot in
                    Card {
                        let look = PlacesMapView.look(spot.kind)
                        HStack(spacing: 10) {
                            Chip(symbol: look.0, color: look.1)
                            Text(spot.name).font(.headline).foregroundColor(Look.ink)
                        }
                        Text(spot.text).font(.subheadline).foregroundColor(Look.soft).lineLimit(4)
                    }
                }
            }
            if !stories.isEmpty {
                SectionTitle(words: "News")
                ForEach(stories) { story in
                    NavigationLink(value: Route.story(story)) { StoryCard(story: story) }.buttonStyle(PressStyle())
                }
            }
        }
        .navigationTitle("")
        .navigationBarTitleDisplayMode(.inline)
        .task { await store.load(); typing = true }
    }
}
