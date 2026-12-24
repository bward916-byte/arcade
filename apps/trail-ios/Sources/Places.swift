import SwiftUI
import UIKit
import MapKit
import CoreLocation

// The names and positions of everything in the point layers, plus hiking trails, in one file on the phone
// (places.bin, made by probe/build_places.py). It answers "what is nearest" and "where is the one called…"
// for the whole country with no signal. Format "PL1": the layer names and counts, then twelve bytes a place
// (latitude and longitude in hundred-thousandths of a degree, and where its name starts), then the names.
enum Places {
    static let fileName = "places.bin"
    static let moreName = "places_more.bin"      // sites left out of App Store copies

    private struct Book {
        let data: Data
        let layers: [(name: String, first: Int, count: Int)]
        let records: Int       // where the first place starts
        let names: Int         // where the names start
        let total: Int
    }
    private static var books: [Book] = []
    private static var loaded = false

    static func reload() {
        loaded = true
        var found: [Book] = []
        let docs = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        for file in [fileName, moreName] {
            guard let d = try? Data(contentsOf: docs.appendingPathComponent(file), options: .mappedIfSafe), d.count > 8, d.prefix(3) == Data("PL1".utf8) else { continue }
            let n = Int(d.withUnsafeBytes { $0.loadUnaligned(fromByteOffset: 4, as: UInt32.self) })
            guard n > 0, n < 200, d.count >= 8 + n * 28 else { continue }
            var layers: [(name: String, first: Int, count: Int)] = []
            var first = 0
            d.withUnsafeBytes { raw in
                for i in 0..<n {
                    let at = 8 + i * 28
                    var letters: [UInt8] = []
                    for j in 0..<24 where raw[at + j] != 0 { letters.append(raw[at + j]) }
                    let count = Int(raw.loadUnaligned(fromByteOffset: at + 24, as: UInt32.self))
                    layers.append((String(decoding: letters, as: UTF8.self), first, count))
                    first += count
                }
            }
            let records = 8 + n * 28
            guard d.count > records + first * 12 else { continue }
            found.append(Book(data: d, layers: layers, records: records, names: records + first * 12, total: first))
        }
        books = found
    }

    static var ready: Bool {
        if !loaded { reload() }
        return !books.isEmpty
    }

    struct Found: Identifiable {
        let id = UUID()
        let name: String
        let layer: String
        let spot: CLLocationCoordinate2D
        var miles = 0.0
        var bearing = 0.0

        var compass: String { ["N", "NE", "E", "SE", "S", "SW", "W", "NW"][Int((bearing + 22.5) / 45) % 8] }
        var distance: String { String(format: miles < 10 ? "%.1f mi %@" : "%.0f mi %@", miles, compass) }
    }

    // What a layer is called on a card, and how it is drawn.
    static func title(_ layer: String) -> String {
        switch layer {
        case "hike": return "Hiking trail"
        case "fires": return "Wildfire"
        case "gauges": return "Stream gauge"
        default: return Offline.look(layer)?.title ?? layer
        }
    }
    static func look(_ layer: String) -> OfflineLook? {
        switch layer {
        case "hike": return Offline.look("hike_southwest")
        case "fires": return Offline.fire
        case "gauges": return OfflineLook(title: "Stream gauge", shape: "point", color: UIColor(red: 0.05, green: 0.45, blue: 0.85, alpha: 1))
        default: return Offline.look(layer)
        }
    }

    static func measured(_ name: String, _ layer: String, _ spot: CLLocationCoordinate2D, from here: CLLocationCoordinate2D?) -> Found {
        var f = Found(name: name.isEmpty ? title(layer) : name, layer: layer, spot: spot)
        if let here {
            f.miles = CLLocation(latitude: spot.latitude, longitude: spot.longitude).distance(from: CLLocation(latitude: here.latitude, longitude: here.longitude)) / 1609.344
            f.bearing = GoLine.bearing(from: here, to: spot)
        }
        return f
    }

    private static func place(_ book: Book, _ raw: UnsafeRawBufferPointer, _ i: Int, _ layer: String, from here: CLLocationCoordinate2D?) -> Found {
        let at = book.records + i * 12
        let spot = CLLocationCoordinate2D(latitude: Double(raw.loadUnaligned(fromByteOffset: at, as: Int32.self)) / 1e5,
                                          longitude: Double(raw.loadUnaligned(fromByteOffset: at + 4, as: Int32.self)) / 1e5)
        var p = book.names + Int(raw.loadUnaligned(fromByteOffset: at + 8, as: UInt32.self))
        var letters: [UInt8] = []
        while p < raw.count, raw[p] != 0 { letters.append(raw[p]); p += 1 }
        return measured(String(decoding: letters, as: UTF8.self), layer, spot, from: here)
    }

    // The closest place in each of these layers, nearest first.
    static func nearest(in layers: Set<String>, to here: CLLocationCoordinate2D) -> [Found] {
        guard ready else { return [] }
        let k = cos(here.latitude * .pi / 180), hy = here.latitude * 1e5, hx = here.longitude * 1e5
        var out: [Found] = []
        for book in books {
            book.data.withUnsafeBytes { raw in
                for layer in book.layers where layer.count > 0 && layers.contains(layer.name) {
                    var best = Double.greatestFiniteMagnitude, bestAt = -1
                    for i in layer.first..<(layer.first + layer.count) {
                        let at = book.records + i * 12
                        let dy = Double(raw.loadUnaligned(fromByteOffset: at, as: Int32.self)) - hy
                        let dx = (Double(raw.loadUnaligned(fromByteOffset: at + 4, as: Int32.self)) - hx) * k
                        let d = dx * dx + dy * dy
                        if d < best { best = d; bestAt = i }
                    }
                    if bestAt >= 0 { out.append(place(book, raw, bestAt, layer.name, from: here)) }
                }
            }
        }
        return out.sorted { $0.miles < $1.miles }
    }

    // Places whose name holds every word typed, nearest first. Capital letters do not matter.
    static func search(_ words: String, near: CLLocationCoordinate2D?, limit: Int = 40) -> [Found] {
        let parts = words.lowercased().split(separator: " ").map { Array($0.utf8) }
        guard ready, let longest = parts.max(by: { $0.count < $1.count }), longest.count >= 2 else { return [] }
        let others = parts.map { String(decoding: $0, as: UTF8.self) }
        var hits: [Found] = []
        for book in books {
            book.data.withUnsafeBytes { raw in
                var layer = 0
                var start = book.names, record = 0, p = book.names
                let end = raw.count
                while p < end, record < book.total, hits.count < 4000 {
                    if raw[p] == 0 {
                        if holds(raw, start, p, longest) {
                            let name = String(decoding: UnsafeRawBufferPointer(rebasing: raw[start..<p]), as: UTF8.self)
                            let lower = name.lowercased()
                            if others.allSatisfy({ lower.contains($0) }) {
                                while layer < book.layers.count - 1, record >= book.layers[layer].first + book.layers[layer].count { layer += 1 }
                                hits.append(place(book, raw, record, book.layers[layer].name, from: near))
                            }
                        }
                        record += 1
                        start = p + 1
                    }
                    p += 1
                }
            }
        }
        // Names that start with what was typed come first, then by distance.
        let lead = words.lowercased().trimmingCharacters(in: .whitespaces)
        func rank(_ f: Found) -> Int { f.name.lowercased().hasPrefix(lead) ? 0 : 1 }
        hits.sort { rank($0) != rank($1) ? rank($0) < rank($1) : (near == nil ? $0.name < $1.name : $0.miles < $1.miles) }
        return Array(hits.prefix(limit))
    }

    private static func holds(_ raw: UnsafeRawBufferPointer, _ from: Int, _ to: Int, _ word: [UInt8]) -> Bool {
        let n = word.count
        if to - from < n { return false }
        var i = from
        let last = to - n
        while i <= last {
            var j = 0
            while j < n {
                var b = raw[i + j]
                if b >= 65, b <= 90 { b += 32 }
                if b != word[j] { break }
                j += 1
            }
            if j == n { return true }
            i += 1
        }
        return false
    }

    // Hands the spot to Apple Maps for directions by road. If Maps is not on the phone, the web page for it opens instead.
    static func drive(to spot: CLLocationCoordinate2D, name: String) {
        let ask = String(format: "?daddr=%.6f,%.6f&dirflg=d", spot.latitude, spot.longitude)
        guard let app = URL(string: "maps://" + ask), let web = URL(string: "https://maps.apple.com/" + ask) else { return }
        UIApplication.shared.open(app, options: [:]) { ok in
            if !ok { UIApplication.shared.open(web) }
        }
    }
}

extension MapModel {
    // The place-list layers behind the switches that are on.
    var placeLayers: Set<String> {
        var keys = Set(LayerList.all.filter { layersOn.contains($0.id) }.flatMap { $0.files })
        if layersOn.contains("hike_trails") { keys.insert("hike") }
        return keys
    }
}

// The nearest thing from each layer that is switched on, with a way to be led there.
struct NearMeSheet: View {
    @ObservedObject var map: MapModel
    @ObservedObject var downloads: ParcelDownloads
    @Environment(\.dismiss) private var dismiss
    @State private var rows: [Places.Found] = []
    @State private var mine = true          // measured from the phone; otherwise from the middle of the map
    @State private var looked = false

    // Three of these share a row, so each is written out with its picture and word side by side and takes an equal share.
    private func act(_ title: String, _ icon: String, _ color: Color, _ run: @escaping () -> Void) -> some View {
        Button(action: run) {
            HStack(spacing: 4) {
                Image(systemName: icon)
                Text(title).lineLimit(1).minimumScaleFactor(0.75)
            }
            .font(.footnote.weight(.semibold)).foregroundStyle(.white)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 9).padding(.horizontal, 4)
            .background(color, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
        }
        .buttonStyle(.plain)
    }

    var body: some View {
        NavigationStack {
            List {
                if !Places.ready {
                    Section { fetchPart } footer: { Text("Near me reads a list of places kept on the phone, so it works with no signal. It is fetched once.") }
                } else if rows.isEmpty {
                    Section {
                        Text(!looked ? "Looking…" : map.layersOn.isEmpty ? "Switch on some layers first. Near me lists the closest thing from each one." : "Nothing in the layers that are on has a place to list.")
                            .foregroundStyle(.secondary)
                    }
                } else {
                    Section {
                        ForEach(rows) { row in
                            VStack(alignment: .leading, spacing: 8) {
                                HStack(spacing: 12) {
                                    if let look = Places.look(row.layer) { Swatch(look: look) }
                                    VStack(alignment: .leading, spacing: 2) {
                                        Text(row.name).font(.headline).lineLimit(2)
                                        Text(Places.title(row.layer) + "  ·  " + row.distance).font(.footnote).foregroundStyle(.secondary).monospacedDigit()
                                    }
                                }
                                HStack(spacing: 6) {
                                    act("Go here", "location.north.fill", Theme.sage) { map.target = row.spot; dismiss() }
                                    act("Drive", "car.fill", Theme.rust) { Places.drive(to: row.spot, name: row.name) }
                                    act("Show", "scope", Theme.night) { map.go(to: row.spot); dismiss() }
                                }
                            }
                            .padding(.vertical, 4)
                        }
                    } header: {
                        Text(mine ? "Nearest to you" : "Nearest to the middle of the map")
                    } footer: {
                        Text("One from each layer that is switched on, by straight-line distance. \"Go here\" points the way on the map and works with no signal. \"Drive\" opens Apple Maps for directions by road, which needs a signal.")
                    }
                }
            }
            .navigationTitle("Near me")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .cancellationAction) { Button { dismiss() } label: { Image(systemName: "xmark") }.accessibilityLabel("Close") } }
            .task { await look() }
            .onChange(of: downloads.busy) { busy in if busy == nil { Task { await look() } } }
        }
    }

    @ViewBuilder private var fetchPart: some View {
        if let file = downloads.places {
            if downloads.busy == file.file {
                ProgressView(value: downloads.progress) { Text("Fetching the list of places…").font(.footnote) }
            } else {
                Button { Task { await downloads.download(file) {} } } label: {
                    Label(String(format: "Fetch the list of places (%.0f MB)", Double(file.bytes) / 1_048_576), systemImage: "arrow.down.circle.fill")
                }
                .buttonStyle(Filled(wide: true)).disabled(downloads.busy != nil)
            }
        } else {
            Button { Task { await downloads.check() } } label: { Label("Look for the list of places", systemImage: "arrow.clockwise") }
                .buttonStyle(Filled(color: Theme.sage, wide: true))
        }
    }

    private func look() async {
        if downloads.places == nil, !Places.ready { await downloads.check() }
        guard Places.ready else { return }
        let here = map.here?.coordinate
        guard let origin = here ?? map.view?.centerCoordinate else { looked = true; return }
        mine = here != nil
        let layers = map.placeLayers
        var found = await Task.detached { Places.nearest(in: layers, to: origin) }.value
        // The two live layers are not in the list on the phone.
        if map.layersOn.contains("fires"), let fires = map.fires {
            let burning = fires.points.compactMap { f -> Places.Found? in
                guard let p = f["properties"] as? [String: Any], p["quiet"] as? Int == 0,
                      let at = (f["geometry"] as? [String: Any])?["coordinates"] as? [Double], at.count > 1 else { return nil }
                return Places.measured(p["name"] as? String ?? "", "fires", CLLocationCoordinate2D(latitude: at[1], longitude: at[0]), from: origin)
            }
            if let nearest = burning.min(by: { $0.miles < $1.miles }) { found.append(nearest) }
        }
        if map.layersOn.contains("gauges"), let nearest = map.gauges.map({ Places.measured($0.name, "gauges", $0.at, from: origin) }).min(by: { $0.miles < $1.miles }) {
            found.append(nearest)
        }
        rows = found.sorted { $0.miles < $1.miles }
        looked = true
    }
}

// What the colors and marks on the map mean, for whatever is switched on now.
struct LegendSheet: View {
    @ObservedObject var map: MapModel
    @Environment(\.dismiss) private var dismiss

    private static func rgb(_ r: CGFloat, _ g: CGFloat, _ b: CGFloat) -> UIColor { UIColor(red: r, green: g, blue: b, alpha: 1) }
    // The land status map's own colors, close enough to match by eye.
    private static let land: [(String, UIColor)] = [
        ("BLM land", rgb(1.00, 0.90, 0.48)), ("National forest", rgb(0.80, 0.92, 0.77)), ("National Park Service", rgb(0.79, 0.74, 0.86)),
        ("Wildlife refuge", rgb(0.50, 0.80, 0.65)), ("Tribal land", rgb(0.99, 0.71, 0.42)), ("Military land", rgb(0.98, 0.71, 0.81)),
        ("State land", rgb(0.70, 0.89, 0.93)), ("No color: private or unlisted", rgb(1, 1, 1))]

    private func row(_ look: OfflineLook?, _ title: String, _ why: String = "") -> some View {
        HStack(alignment: .top, spacing: 12) {
            if let look { Swatch(look: look) } else { Image(systemName: "square.3.layers.3d").foregroundStyle(.secondary).frame(width: 28, height: 28) }
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                if !why.isEmpty { Text(why).font(.caption).foregroundStyle(.secondary) }
            }
        }
    }
    private func area(_ color: UIColor, fill: Double = 0.6) -> OfflineLook { OfflineLook(title: "", shape: "area", color: color, fill: fill) }
    private func dot(_ color: UIColor) -> OfflineLook { OfflineLook(title: "", shape: "point", color: color) }

    var body: some View {
        let on = LayerList.all.filter { map.layersOn.contains($0.id) }
        NavigationStack {
            List {
                if map.showLand {
                    Section("Whose land it is") {
                        ForEach(Self.land.indices, id: \.self) { i in row(area(Self.land[i].1, fill: 0.9), Self.land[i].0) }
                    }
                }
                if map.showParcels {
                    Section("Parcels") {
                        row(OfflineLook(title: "", shape: "area", color: UIColor(Theme.parcel), fill: 0.05), "Parcel lines", "Approximate, not legal boundaries. Zoom in to see them.")
                    }
                }
                Section {
                    if on.isEmpty { Text("No layers are switched on. Tap Layers to pick some.").foregroundStyle(.secondary) }
                    ForEach(on) { item in
                        switch item.id {
                        case "fires":
                            row(area(Self.rgb(0.90, 0.12, 0.08), fill: 0.3), "Wildfire, still burning", "A flame marks each fire; the outline shows where one has been mapped.")
                            row(area(Self.rgb(0.38, 0.36, 0.35), fill: 0.3), "Wildfire, contained or out")
                        case "gauges":
                            row(dot(Self.rgb(0.05, 0.45, 0.85)), "Stream gauge, water flowing")
                            row(dot(Self.rgb(0.72, 0.60, 0.40)), "Stream gauge, no flow")
                        case "steep":
                            row(area(Self.rgb(1.00, 0.84, 0.00)), "Steep ground, over 15°")
                            row(area(Self.rgb(1.00, 0.47, 0.00)), "Steep ground, over 25°")
                            row(area(Self.rgb(0.86, 0.08, 0.12)), "Steep ground, over 35°")
                        case "geology":
                            row(nil, item.title, "Each color is a rock unit from the geologic map. Tap the map to read which.")
                        default:
                            row(item.files.compactMap { Offline.look($0) }.first, item.title, item.why)
                        }
                    }
                } header: {
                    Text("Layers that are on")
                } footer: {
                    Text("Layers drawn over the internet use their agency's own colors, which can differ from the ones here until the layer is saved on the phone.")
                }
            }
            .navigationTitle("Legend")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .cancellationAction) { Button { dismiss() } label: { Image(systemName: "xmark") }.accessibilityLabel("Close") } }
        }
    }
}

// The panel shown instead of the record bar while measuring: the length of the line tapped out, and the area inside it.
struct MeasureBar: View {
    @ObservedObject var planner: Planner

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Label("Measure", systemImage: "ruler.fill").font(.headline)
                Spacer()
                Button { planner.end() } label: { Label("Done", systemImage: "checkmark") }.buttonStyle(Filled(color: Theme.night))
            }
            if planner.points.count < 2 {
                Text(planner.points.isEmpty ? "Tap the map at one end, then tap each point along the way." : "Now tap the next point.")
                    .font(.footnote).foregroundStyle(.secondary)
            } else {
                HStack(spacing: 6) {
                    Tile(value: String(format: planner.miles < 10 ? "%.2f" : "%.1f", planner.miles), label: "miles")
                    Tile(value: NumberFormatter.localizedString(from: NSNumber(value: Int((planner.miles * 5280).rounded())), number: .decimal), label: "feet")
                    if planner.points.count > 2 {
                        Tile(value: String(format: planner.acres < 10 ? "%.2f" : "%.0f", planner.acres), label: "acres inside")
                    }
                }
                if planner.points.count > 2 {
                    Text("The area is what the line holds when its two ends are joined.").font(.caption).foregroundStyle(.secondary)
                }
            }
            HStack(spacing: 8) {
                Button { planner.undo() } label: { Label("Undo", systemImage: "arrow.uturn.backward") }.buttonStyle(Filled(color: Theme.sage)).disabled(planner.points.isEmpty)
                Button { planner.clear() } label: { Label("Clear", systemImage: "trash") }.buttonStyle(Filled(color: Theme.sage)).disabled(planner.points.isEmpty)
            }
        }
        .padding(14)
        .glass(corner: 24)
    }
}
