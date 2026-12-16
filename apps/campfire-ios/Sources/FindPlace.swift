import SwiftUI
import CoreLocation

// One thing the map can go to: a street address in La Paz County or a place from the guide.
struct FoundPlace: Identifiable {
    let id: String
    let title: String
    let detail: String
    let spot: CLLocationCoordinate2D
    var pin: Pin?
}

// The county's street addresses, from the US DOT National Address Database. Fetched from the site the first time someone
// searches and kept on the phone, so it works later with no signal. The matching is the same as the website's.
@MainActor
final class AddressBook: ObservableObject {
    struct Street: Sendable {
        let name: String, city: String
        let words: [String]
        let houses: [(number: String, lat: Double, lon: Double)]
    }
    @Published private(set) var ready = false
    @Published private(set) var failed = false
    private var streets: [Street] = []

    private nonisolated static let long = ["n": "north", "s": "south", "e": "east", "w": "west", "st": "street", "ave": "avenue", "av": "avenue", "rd": "road", "dr": "drive", "ln": "lane",
                                           "blvd": "boulevard", "pl": "place", "cir": "circle", "ct": "court", "hwy": "highway", "trl": "trail", "lp": "loop", "wy": "way"]
    nonisolated static func words(_ text: String) -> [String] {
        text.lowercased().map { $0.isLetter || $0.isNumber || $0 == "/" ? $0 : " " }.split(separator: " ").map { long[String($0)] ?? String($0) }
    }

    func load() async {
        guard !ready else { return }
        failed = false
        let made = await Task.detached(priority: .userInitiated) { () -> [Street]? in
            guard let data = await ParcelStore.file("addresses"), let rows = (try? JSONSerialization.jsonObject(with: data)) as? [[Any]] else { return nil }
            return rows.compactMap { row in
                guard row.count == 3, let name = row[0] as? String, let city = row[1] as? String, let flat = row[2] as? [Any] else { return nil }
                var houses: [(number: String, lat: Double, lon: Double)] = []
                for i in stride(from: 0, to: flat.count - 2, by: 3) {
                    guard let la = flat[i + 1] as? Double, let lo = flat[i + 2] as? Double else { continue }
                    houses.append(((flat[i] as? String) ?? "\(flat[i] as? Int ?? 0)", 33 + la / 1e5, -115 + lo / 1e5))
                }
                return Street(name: name, city: city, words: AddressBook.words(name + " " + city), houses: houses)
            }
        }.value
        if let made, !made.isEmpty { streets = made; ready = true } else { failed = true }
    }

    func find(_ text: String) -> [FoundPlace] {
        var want = AddressBook.words(text)
        var number = ""
        if let first = want.first, first.first?.isNumber == true { number = first; want.removeFirst() }
        if number.isEmpty && want.isEmpty { return [] }
        var hits: [(rank: Int, place: FoundPlace)] = []
        for street in streets where want.allSatisfy({ w in street.words.contains { $0.hasPrefix(w) } }) {
            for house in street.houses where number.isEmpty || house.number.hasPrefix(number) {
                let rank = (house.number == number ? 0 : number.isEmpty ? 3 : 2) + (street.city == "Quartzsite" ? 0 : 1)
                let title = house.number + " " + street.name
                hits.append((rank, FoundPlace(id: title + street.city, title: title, detail: street.city, spot: CLLocationCoordinate2D(latitude: house.lat, longitude: house.lon))))
                if number.isEmpty { break }
            }
            if hits.count > 4000 { break }
        }
        return hits.sorted { $0.rank == $1.rank ? $0.place.title.count < $1.place.title.count : $0.rank < $1.rank }.prefix(8).map { $0.place }
    }
}

struct FindSheet: View {
    @ObservedObject var book: AddressBook
    let pins: [Pin]
    let go: (FoundPlace) -> Void
    @State var text = ""
    @Environment(\.dismiss) private var dismiss
    @FocusState private var typing: Bool

    private var found: [FoundPlace] {
        let t = text.trimmingCharacters(in: .whitespaces)
        guard t.count > 1 else { return [] }
        let places = pins.filter { $0.name.localizedCaseInsensitiveContains(t) }.prefix(5).map {
            FoundPlace(id: "pin" + $0.name, title: $0.name, detail: $0.list ?? pinGroup($0).name, spot: CLLocationCoordinate2D(latitude: $0.lat, longitude: $0.lon), pin: $0)
        }
        return places + book.find(t)
    }

    var body: some View {
        NavigationStack {
            let hits = found
            List {
                Section {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Address or place").font(.subheadline.weight(.semibold))
                        TextField("", text: $text).textFieldStyle(.roundedBorder).autocorrectionDisabled().submitLabel(.go).focused($typing)
                            .accessibilityLabel("Address or place")
                            .onSubmit { if let first = hits.first { choose(first) } }
                        Text("Like 575 W Main, or the name of an RV park. Addresses cover La Paz County.").font(.caption).foregroundColor(.secondary)
                    }
                }
                Section {
                    ForEach(hits) { hit in
                        Button { choose(hit) } label: {
                            HStack(spacing: 10) {
                                Image(systemName: hit.pin.map { pinSymbol($0) } ?? "house.fill").foregroundColor(.white).font(.caption)
                                    .frame(width: 28, height: 28).background(hit.pin.map { Color(pinGroup($0).color) } ?? Theme.primary).clipShape(Circle())
                                VStack(alignment: .leading, spacing: 1) {
                                    Text(hit.title).foregroundColor(.primary)
                                    Text(hit.detail).font(.caption).foregroundColor(.secondary)
                                }
                            }
                        }
                    }
                    if hits.isEmpty && text.count > 1 {
                        Text(book.failed ? "The address list did not load. Check your signal." : book.ready ? "Nothing by that name." : "Getting the address list…").foregroundColor(.secondary)
                    }
                }
            }
            .navigationTitle("Find")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .navigationBarTrailing) { Button { dismiss() } label: { Image(systemName: "xmark.circle.fill").font(.title2).foregroundStyle(.secondary) }.accessibilityLabel("Close") } }
            .task { typing = true; await book.load() }
        }
    }

    private func choose(_ hit: FoundPlace) { dismiss(); go(hit) }
}
