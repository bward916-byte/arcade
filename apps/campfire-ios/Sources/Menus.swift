import SwiftUI

// What a place to eat serves, sent by the site with the guide, so a menu can change without a new version of the app.
struct PlaceMenu: Codable, Hashable {
    struct Item: Codable, Hashable {
        let name: String
        var price: Double?        // only when the restaurant's own page shows one
    }
    struct Group: Codable, Hashable {
        let name: String
        let items: [Item]
    }
    let from: String              // whose list it is
    let day: String               // when it was read
    var url: String?
    var button: String?
    let groups: [Group]

    private var prices: [Double] { groups.flatMap { $0.items }.compactMap { $0.price } }
    var priced: Bool { !prices.isEmpty }
    // "$9 to $21", for the line under the name.
    var range: String {
        guard let low = prices.min(), let high = prices.max() else { return "" }
        return PlaceMenu.money(low) + " to " + PlaceMenu.money(high)
    }
    // Every dish, so a search for "calamari" finds the place.
    var words: String {
        var all: [String] = ["menu"]
        for group in groups {
            all.append(group.name)
            all += group.items.map { $0.name }
        }
        return all.joined(separator: " ")
    }

    static func money(_ v: Double) -> String { v == v.rounded() ? String(format: "$%.0f", v) : String(format: "$%.2f", v) }
}

// The menu inside an opened place: dishes by kind, prices lined up on the right.
struct MenuBox: View {
    let menu: PlaceMenu
    var titled = true
    private var source: String {
        let advice = menu.priced ? "Prices change, so check before you order." : "Dishes change, so ask when you get there."
        return "From \(menu.from), read \(menu.day). \(advice)"
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            if titled { Label(menu.priced ? "Menu and prices" : "What they serve", systemImage: "fork.knife").labelStyle(CenteredLabel()).font(.subheadline.weight(.bold)).foregroundColor(Theme.primary) }
            ForEach(menu.groups, id: \.self) { group in
                VStack(alignment: .leading, spacing: 5) {
                    Text(group.name).font(.subheadline.weight(.semibold)).foregroundColor(Theme.accent)
                    if group.items.contains(where: { $0.price != nil }) {
                        ForEach(group.items, id: \.self) { item in
                            HStack(alignment: .firstTextBaseline, spacing: 12) {
                                Text(item.name).font(.subheadline).fixedSize(horizontal: false, vertical: true)
                                Spacer(minLength: 0)
                                if let price = item.price { Text(PlaceMenu.money(price)).font(.subheadline.weight(.semibold)).monospacedDigit() }
                            }
                            .accessibilityElement(children: .combine)
                        }
                    } else {
                        Text(group.items.map { $0.name }.joined(separator: "  \u{00B7}  ")).font(.subheadline).fixedSize(horizontal: false, vertical: true)
                    }
                }
            }
            Text(source)
                .font(.caption).foregroundColor(.secondary).fixedSize(horizontal: false, vertical: true)
        }
        .padding(12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Theme.soft.opacity(0.6))
        .clipShape(RoundedRectangle(cornerRadius: 12))
        if let link = menu.url, let url = URL(string: link) {
            Link(destination: url) { Label(menu.button ?? "Full menu", systemImage: "safari") }.buttonStyle(WideButton())
        }
    }
}

// One entry of a guide list: the name, and the rest when it is opened. Places with a menu say so beside the name.
struct GuideRow: View {
    let card: GuideCard
    @State private var open = false

    var body: some View {
        DisclosureGroup(isExpanded: $open) {
            Text(CampWords.linked(card.text)).font(.subheadline).textSelection(.enabled)
            if let menu = card.menu { MenuBox(menu: menu) }
            CardExtras(map: card.map, photo: card.photo)
        } label: {
            VStack(alignment: .leading, spacing: 3) {
                Text(card.title).font(.subheadline.weight(.semibold))
                if let menu = card.menu {
                    Label(menu.priced ? "Menu, " + menu.range : "What they serve", systemImage: "fork.knife")
                        .labelStyle(CenteredLabel()).font(.caption.weight(.semibold)).foregroundColor(Theme.accent)
                }
            }
        }
        .onAppear { if card.menu?.priced == true, ProcessInfo.processInfo.arguments.contains("-demo-menu") { open = true } }
    }
}
