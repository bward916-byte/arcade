import SwiftUI
import MapKit

// Find a town, address, trailhead or business with Apple's search, nearest the map first. Needs a signal.
struct FindPlaceSheet: View {
    let near: CLLocationCoordinate2D?
    let pick: (CLLocationCoordinate2D, String) -> Void
    @Environment(\.dismiss) private var dismiss
    @State private var words = ""
    @State private var found: [MKMapItem] = []
    @State private var note = ""
    @State private var busy = false
    @FocusState private var typing: Bool

    var body: some View {
        NavigationStack {
            List {
                Section {
                    VStack(alignment: .leading, spacing: 6) {
                        Text("Place, address or business").font(.footnote.weight(.semibold)).foregroundStyle(.secondary)
                        TextField("", text: $words)
                            .textFieldStyle(.roundedBorder)
                            .focused($typing)
                            .submitLabel(.search)
                            .onSubmit { Task { await search() } }
                    }
                    Button { Task { await search() } } label: {
                        Label(busy ? "Searching…" : "Search", systemImage: "magnifyingglass")
                    }
                    .buttonStyle(Filled(color: Theme.sage, wide: true))
                    .disabled(busy || words.trimmingCharacters(in: .whitespaces).isEmpty)
                } footer: {
                    Text(note.isEmpty ? "Places nearest the map come first. Searching needs a signal." : note)
                }
                if !found.isEmpty {
                    Section("Results") {
                        ForEach(found, id: \.self) { item in
                            Button {
                                pick(item.placemark.coordinate, item.name ?? words)
                                dismiss()
                            } label: {
                                HStack(spacing: 12) {
                                    Image(systemName: "mappin.circle.fill").font(.title2).foregroundStyle(Theme.rust)
                                    VStack(alignment: .leading, spacing: 2) {
                                        Text(item.name ?? "Place").foregroundStyle(.primary)
                                        Text(detail(item)).font(.footnote).foregroundStyle(.secondary).lineLimit(2)
                                    }
                                }
                            }
                        }
                    }
                }
            }
            .navigationTitle("Find a place")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .cancellationAction) { Button { dismiss() } label: { Image(systemName: "xmark") }.accessibilityLabel("Close") } }
            .onAppear { typing = true }
        }
    }

    private func detail(_ item: MKMapItem) -> String {
        let p = item.placemark
        var parts = [p.thoroughfare.map { [p.subThoroughfare, $0].compactMap { $0 }.joined(separator: " ") }, p.locality, p.administrativeArea].compactMap { $0 }
        if let near, let spot = item.placemark.location {
            let miles = spot.distance(from: CLLocation(latitude: near.latitude, longitude: near.longitude)) / 1609.344
            parts.append(String(format: miles < 10 ? "%.1f mi away" : "%.0f mi away", miles))
        }
        return parts.joined(separator: ", ")
    }

    private func search() async {
        let text = words.trimmingCharacters(in: .whitespaces)
        guard !text.isEmpty else { return }
        busy = true
        note = ""
        let ask = MKLocalSearch.Request()
        ask.naturalLanguageQuery = text
        if let near { ask.region = MKCoordinateRegion(center: near, latitudinalMeters: 150_000, longitudinalMeters: 150_000) }
        do {
            let answer = try await MKLocalSearch(request: ask).start()
            found = answer.mapItems
            if found.isEmpty { note = "Nothing found. Try other words." }
        } catch {
            found = []
            note = "The search did not answer. Check your signal and try again."
        }
        busy = false
        typing = false
    }
}

// Covers the map while recording so a pocket or a bump cannot press anything. Hold the bar for two seconds to unlock.
struct LockCover: View {
    let unlock: () -> Void
    @State private var holding = false

    var body: some View {
        ZStack(alignment: .bottom) {
            Color.black.opacity(0.001).ignoresSafeArea()       // swallows every tap and drag
            VStack(spacing: 4) {
                Label(holding ? "Keep holding…" : "Screen locked", systemImage: holding ? "lock.open.fill" : "lock.fill").font(.headline)
                Text("Press and hold here for two seconds to unlock. Recording carries on.").font(.footnote).multilineTextAlignment(.center)
            }
            .foregroundStyle(.white)
            .frame(maxWidth: .infinity).padding(.vertical, 14).padding(.horizontal, 16)
            .background(Color.black.opacity(holding ? 0.85 : 0.7), in: RoundedRectangle(cornerRadius: 16))
            .padding(.horizontal, 16).padding(.bottom, 24)
            .onLongPressGesture(minimumDuration: 2, pressing: { holding = $0 }) {
                UINotificationFeedbackGenerator().notificationOccurred(.success)
                unlock()
            }
        }
    }
}
