import SwiftUI
import MapKit

// The places worth knowing around the valley, on a map you can filter by kind.
struct PlacesMapView: View {
    @EnvironmentObject var store: Store
    @State private var region = MKCoordinateRegion(center: CLLocationCoordinate2D(latitude: 33.61, longitude: -114.60), span: MKCoordinateSpan(latitudeDelta: 0.75, longitudeDelta: 0.75))
    @State private var kind = ""
    @State private var picked: Spot?

    static func look(_ kind: String) -> (String, Color) {
        switch kind {
        case "see": return ("binoculars.fill", Color(red: 0.71, green: 0.33, blue: 0.04))
        case "trip": return ("car.fill", Color(red: 0.06, green: 0.42, blue: 0.42))
        case "hike": return ("figure.hiking", Color(red: 0.18, green: 0.42, blue: 0.23))
        case "river": return ("water.waves", Color(red: 0.01, green: 0.41, blue: 0.63))
        case "rock": return ("mountain.2.fill", Color(red: 0.49, green: 0.23, blue: 0.93))
        case "camp": return ("tent.fill", Color(red: 0.76, green: 0.25, blue: 0.05))
        case "park": return ("tree.fill", Color(red: 0.08, green: 0.50, blue: 0.24))
        case "food": return ("fork.knife", Color(red: 0.75, green: 0.09, blue: 0.36))
        case "dump": return ("trash.fill", Color(red: 0.34, green: 0.33, blue: 0.31))
        default: return ("mappin", Look.teal)
        }
    }

    var body: some View {
        let shown = kind.isEmpty ? store.spots : store.spots.filter { $0.kind == kind }
        let kinds = Array(Set(store.spots.map { $0.kind })).sorted { (store.spotKinds[$0] ?? $0) < (store.spotKinds[$1] ?? $1) }
        VStack(spacing: 0) {
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ChoiceChip(words: "All \(store.spots.count)", chosen: kind.isEmpty) { kind = ""; picked = nil }
                    ForEach(kinds, id: \.self) { k in
                        let look = Self.look(k)
                        ChoiceChip(words: store.spotKinds[k] ?? k, symbol: look.0, color: look.1, chosen: kind == k) { kind = k; picked = nil }
                    }
                }
                .padding(.horizontal, 14).padding(.vertical, 10)
            }
            .background(Look.page)
            ZStack(alignment: .bottom) {
                Map(coordinateRegion: $region, annotationItems: shown) { spot in
                    MapAnnotation(coordinate: CLLocationCoordinate2D(latitude: spot.lat, longitude: spot.lon)) {
                        Button {
                            Haptic.tap()
                            withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) { picked = spot }
                        } label: {
                            let look = Self.look(spot.kind)
                            Image(systemName: look.0)
                                .font(.system(size: picked == spot ? 17 : 13, weight: .bold))
                                .foregroundColor(.white)
                                .frame(width: picked == spot ? 40 : 30, height: picked == spot ? 40 : 30)
                                .background(look.1)
                                .clipShape(Circle())
                                .overlay(Circle().stroke(Color.white, lineWidth: 2))
                                .shadow(color: .black.opacity(0.3), radius: 3, y: 2)
                        }
                        .accessibilityLabel(spot.name)
                    }
                }
                .ignoresSafeArea(edges: .bottom)
                if let spot = picked {
                    SpotCard(spot: spot, kindName: store.spotKinds[spot.kind] ?? "") { withAnimation { picked = nil } }
                        .padding(12).padding(.bottom, 84)
                        .transition(.move(edge: .bottom).combined(with: .opacity))
                } else if store.spots.isEmpty {
                    ListNote(symbol: "wifi.slash", words: "The places could not be loaded. Check your signal.") { Task { await store.load(force: true) } }
                        .background(Color.white).clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous)).padding(12)
                }
            }
        }
        .background(Look.page.ignoresSafeArea())
        .navigationTitle("Map")
        .navigationBarTitleDisplayMode(.inline)
        .task { await store.load() }
    }
}

// The card that slides up when a pin is tapped.
struct SpotCard: View {
    let spot: Spot
    let kindName: String
    let close: () -> Void

    var body: some View {
        let look = PlacesMapView.look(spot.kind)
        VStack(alignment: .leading, spacing: 8) {
            HStack(alignment: .top, spacing: 10) {
                Chip(symbol: look.0, color: look.1, size: 38)
                VStack(alignment: .leading, spacing: 2) {
                    Text(spot.name).font(.headline).foregroundColor(Look.ink)
                    if !kindName.isEmpty { Text(kindName).font(.footnote).foregroundColor(Look.soft) }
                }
                Spacer(minLength: 6)
                Button(action: close) {
                    Image(systemName: "xmark").font(.subheadline.weight(.bold)).foregroundColor(Look.ink)
                        .frame(width: 34, height: 34).background(Look.line).clipShape(Circle())
                }
                .accessibilityLabel("Close")
            }
            ScrollView { Text(spot.text).font(.subheadline).foregroundColor(Look.ink).frame(maxWidth: .infinity, alignment: .leading) }
                .frame(maxHeight: 120)
            if let url = directions {
                Link(destination: url) { HStack { Image(systemName: "arrow.triangle.turn.up.right.diamond.fill"); Text("Directions") }.frame(maxWidth: .infinity) }
                    .buttonStyle(MainButton())
            }
        }
        .padding(14)
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
        .shadow(color: .black.opacity(0.2), radius: 10, y: 4)
    }

    private var directions: URL? {
        var parts = URLComponents(string: "https://maps.apple.com/")
        parts?.queryItems = [URLQueryItem(name: "daddr", value: "\(spot.lat),\(spot.lon)"), URLQueryItem(name: "q", value: spot.name)]
        return parts?.url
    }
}
