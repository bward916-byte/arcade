import SwiftUI
import MapKit

// Who manages the ground: BLM land, the camping areas, the reservation, town limits, refuges and the state line.
// The shapes come from the site's bounds.json; a copy ships inside the app so they work with no signal.

struct LandLayer: Identifiable {
    let id: String
    let name: String
    let color: UIColor
    let fill: CGFloat
    let dashed: Bool
    var about = ""       // one line for the layer screen
}

var landLayers: [LandLayer] { [
    LandLayer(id: "blm", name: "BLM land", color: UIColor(red: 181 / 255, green: 137 / 255, blue: 0, alpha: 1), fill: 0.26, dashed: false, about: "Public land run by the Bureau of Land Management. Camping is generally allowed for up to 14 days unless posted closed."),
    LandLayer(id: "free", name: "Free 14-day camping areas", color: UIColor(red: 194 / 255, green: 87 / 255, blue: 26 / 255, alpha: 1), fill: 0.18, dashed: false, about: "BLM's named free camping areas. Stay up to 14 days in any 28, then move on."),
    LandLayer(id: "ltva", name: Region.current.ltvaLayer, color: UIColor(red: 15 / 255, green: 118 / 255, blue: 110 / 255, alpha: 1), fill: 0.2, dashed: false, about: "Long Term Visitor Areas. A paid permit lets you stay the season and covers water, dump and trash where offered."),
    LandLayer(id: "crit", name: "CRIT reservation", color: UIColor(red: 156 / 255, green: 54 / 255, blue: 181 / 255, alpha: 1), fill: 0.14, dashed: true, about: "Colorado River Indian Tribes land. Tribal rules and permits apply; it is not BLM land."),
    LandLayer(id: "trust", name: "State trust land (permit)", color: UIColor(red: 224 / 255, green: 49 / 255, blue: 49 / 255, alpha: 1), fill: 0.22, dashed: false, about: "Arizona State Trust land, not BLM. You need a recreation permit from the State Land Department to camp or ride here: $15 a year for one person, $20 for a family. Camping is limited to 14 days a year."),
    LandLayer(id: "town", name: Region.current.townLayer, color: UIColor(red: 55 / 255, green: 65 / 255, blue: 81 / 255, alpha: 1), fill: 0.05, dashed: true, about: "The town boundary. Inside it, town rules on camping and parking apply."),
    LandLayer(id: "refuge", name: Region.current.refugeLayer, color: UIColor(red: 47 / 255, green: 158 / 255, blue: 68 / 255, alpha: 1), fill: 0.16, dashed: false, about: "National wildlife refuge, with its own rules on camping, vehicles and collecting."),
    LandLayer(id: "mil", name: "Military land, no entry", color: UIColor(red: 185 / 255, green: 28 / 255, blue: 28 / 255, alpha: 1), fill: 0.14, dashed: true, about: "Military ranges. Closed to the public; do not cross the boundary."),
    LandLayer(id: "state", name: "Arizona / California line", color: UIColor(red: 17 / 255, green: 24 / 255, blue: 39 / 255, alpha: 1), fill: 0, dashed: true, about: "Where Arizona ends. Land rules and this map's coverage change across the river.")].filter { $0.id != "mil" || Region.current.id != "havasu" } }

// The answer to "Am I on BLM land?"
struct LandAnswer: Equatable {
    let onBLM: Bool?      // nil when the map cannot say
    let words: String
}

// One of our own land shapes, with the box it fits in. Where its layer is on, BLM's national picture is rubbed out under
// it, so no ground is colored twice.
struct LandCut {
    let id: String
    let rings: [[CLLocationCoordinate2D]]
    let south: Double, north: Double, west: Double, east: Double
    init(_ id: String, _ rings: [[CLLocationCoordinate2D]]) {
        self.id = id
        self.rings = rings
        let lats = (rings.first ?? []).map { $0.latitude }, lons = (rings.first ?? []).map { $0.longitude }
        south = lats.min() ?? 90; north = lats.max() ?? -90; west = lons.min() ?? 180; east = lons.max() ?? -180
    }
    static let kinds: Set<String> = ["blm", "crit", "trust", "refuge", "mil"]
}

@MainActor
final class LandStore: ObservableObject {
    @Published var overlays: [String: [MKOverlay]] = [:]   // by layer id, each overlay titled with that id
    private var shapes: [(id: String, name: String, rings: [[CLLocationCoordinate2D]])] = []

    private var cacheFile: URL {
        FileManager.default.urls(for: .cachesDirectory, in: .userDomainMask)[0].appendingPathComponent(Region.current.file("bounds") + ".json")
    }

    typealias Shape = (id: String, name: String, rings: [[CLLocationCoordinate2D]])
    private(set) var cuts: [LandCut] = []
    private var current: Data?

    // The copy inside the app first, so the map has BLM land at once; then a fresher one from the site if there is signal.
    // Unpacking happens off the main thread, so the screen never freezes.
    func load() async {
        if overlays.isEmpty {
            let file = cacheFile
            let packed = Bundle.main.url(forResource: Region.current.file("bounds"), withExtension: "json")
            let saved = await Task.detached { (try? Data(contentsOf: file)) ?? packed.flatMap { try? Data(contentsOf: $0) } }.value
            if let saved, let built = await Task.detached(priority: .userInitiated, operation: { LandStore.parse(saved) }).value {
                put(built)
                current = saved
            }
        }
        if statewide == nil, overlays["trust"] != nil, let file = Bundle.main.url(forResource: "trust-az", withExtension: "json") {
            statewide = await Task.detached(priority: .userInitiated) { (try? Data(contentsOf: file)).flatMap { LandStore.parseTrust($0) } }.value
            put((overlays, shapes, cuts))
        }
        if let (fresh, response) = try? await URLSession.shared.data(from: Site.base.appendingPathComponent("bounds.json")),
           (response as? HTTPURLResponse)?.statusCode == 200, fresh != current,
           let built = await Task.detached(priority: .utility, operation: { LandStore.parse(fresh) }).value {
            put(built)
            current = fresh
            try? fresh.write(to: cacheFile)
        }
    }

    // State Trust land for all of Arizona ships inside the app and takes the place of the few squares around the town.
    private var statewide: ([MKOverlay], [Shape])?
    private func put(_ built: ([String: [MKOverlay]], [Shape], [LandCut])) {
        guard let all = statewide else { shapes = built.1; cuts = built.2; overlays = built.0; return }
        var next = built.0
        next["trust"] = all.0
        shapes = built.1.filter { $0.id != "trust" } + all.1
        cuts = built.2.filter { $0.id != "trust" } + all.1.map { LandCut("trust", $0.rings) }
        overlays = next
    }

    nonisolated static func parseTrust(_ data: Data) -> ([MKOverlay], [Shape])? {
        guard let json = (try? JSONSerialization.jsonObject(with: data)) as? [String: Any], let list = json["p"] as? [[String]], !list.isEmpty else { return nil }
        let all = list.map { $0.map { LandStore.decode($0) }.filter { $0.count > 2 } }.filter { !$0.isEmpty }
        // 150 squares to a shape: thousands of separate shapes would slow the map down.
        let drawn = stride(from: 0, to: all.count, by: 150).map { Parcel.overlay(Array(all[$0..<min($0 + 150, all.count)]), "trust") as MKOverlay }
        return (drawn, all.map { ("trust", "", $0) })
    }

    nonisolated static func parse(_ data: Data) -> ([String: [MKOverlay]], [Shape], [LandCut])? {
        guard let json = (try? JSONSerialization.jsonObject(with: data)) as? [String: Any], let layers = json["layers"] as? [[String: Any]] else { return nil }
        var made: [String: [MKOverlay]] = [:]
        var found: [(id: String, name: String, rings: [[CLLocationCoordinate2D]])] = []
        var cut: [LandCut] = []
        for layer in layers {
            guard let id = layer["id"] as? String else { continue }
            var list: [MKOverlay] = []
            for area in layer["areas"] as? [[String: Any]] ?? [] {
                let name = area["n"] as? String ?? ""
                for text in area["l"] as? [String] ?? [] {
                    let pts = LandStore.decode(text)
                    let line = MKPolyline(coordinates: pts, count: pts.count)
                    line.title = id
                    list.append(line)
                }
                // Inside a reservation boundary some squares are state, BLM or refuge land. "f" is the boundary without them:
                // it carries the color, and the boundary itself is only a line.
                let inner = area["f"] as? [[String]] ?? []
                for (part, polys) in [("edge", area["p"] as? [[String]] ?? []), ("fill", inner)] {
                    for poly in polys {
                        let rings = poly.map { LandStore.decode($0) }.filter { $0.count > 2 }
                        guard let outer = rings.first else { continue }
                        let holes = rings.dropFirst().map { MKPolygon(coordinates: $0, count: $0.count) }
                        let shape = MKPolygon(coordinates: outer, count: outer.count, interiorPolygons: holes.isEmpty ? nil : Array(holes))
                        shape.title = id
                        shape.subtitle = inner.isEmpty ? nil : part
                        list.append(shape)
                        if part == "edge" { found.append((id, name, rings)) }
                        if LandCut.kinds.contains(id), inner.isEmpty || part == "fill" { cut.append(LandCut(id, rings)) }
                    }
                }
            }
            made[id] = list
        }
        guard made["blm"]?.isEmpty == false else { return nil }
        return (made, found, cut)
    }

    nonisolated static func decode(_ text: String) -> [CLLocationCoordinate2D] {
        var points: [CLLocationCoordinate2D] = []
        let bytes = Array(text.utf8)
        var i = 0, lat = 0, lon = 0
        func next() -> Int {
            var result = 0, shift = 0
            while i < bytes.count {
                let b = Int(bytes[i]) - 63
                i += 1
                result |= (b & 31) << shift
                shift += 5
                if b < 32 { break }
            }
            return (result & 1) != 0 ? ~(result >> 1) : (result >> 1)
        }
        while i < bytes.count {
            lat += next()
            lon += next()
            points.append(CLLocationCoordinate2D(latitude: Double(lat) / 1e5, longitude: Double(lon) / 1e5))
        }
        return points
    }

    nonisolated static func inside(_ y: Double, _ x: Double, _ ring: [CLLocationCoordinate2D]) -> Bool {
        var hit = false
        var j = ring.count - 1
        for i in 0..<ring.count {
            let yi = ring[i].latitude, xi = ring[i].longitude, yj = ring[j].latitude, xj = ring[j].longitude
            if (yi > y) != (yj > y), x < (xj - xi) * (y - yi) / (yj - yi) + xi { hit.toggle() }
            j = i
        }
        return hit
    }

    // Which mapped areas the point is inside, by layer id, with the area's name where it has one.
    private func areas(_ y: Double, _ x: Double) -> [String: String] {
        var hit: [String: String] = [:]
        for s in shapes where hit[s.id] == nil {
            if LandStore.inside(y, x, s.rings[0]) && !s.rings.dropFirst().contains(where: { LandStore.inside(y, x, $0) }) { hit[s.id] = s.name }
        }
        return hit
    }

    // What a tapped place is, from the app's own boundaries: the area's name and one line about it. Nil when the place
    // is in none of them.
    func describe(_ at: CLLocationCoordinate2D) -> String? {
        let a = areas(at.latitude, at.longitude)
        for id in ["ltva", "free", "trust", "crit", "refuge", "mil", "town", "blm"] {
            guard let name = a[id], let layer = landLayers.first(where: { $0.id == id }) else { continue }
            let title = name.isEmpty || id == "blm" ? layer.name : name
            let inside = id != "crit" && a["crit"] != nil ? " " + LandStore.tribal : ""
            return title + ". " + layer.about + inside
        }
        return nil
    }

    private static let tribal = "It is also inside a reservation boundary, so ask the tribe before you camp or ride here."

    // Outside the boundaries saved in the app: the national land record has to be asked instead.
    func beyond(_ at: CLLocationCoordinate2D) -> Bool {
        let y = at.latitude, x = at.longitude, box = Region.current.box
        return !shapes.isEmpty && (y < box.south || y > box.north || x < box.west || x > box.east) && areas(y, x).isEmpty
    }

    // The same wording as the website.
    func answer(_ at: CLLocationCoordinate2D, accuracy: Double) -> LandAnswer {
        if shapes.isEmpty { return LandAnswer(onBLM: nil, words: "You are at the blue dot. The land boundaries have not loaded, so the map cannot say whose land it is.") }
        let y = at.latitude, x = at.longitude, a = areas(y, x)
        let near = accuracy > 60 ? " Your phone is only sure of your position to about \(Int((accuracy * 3.28 / 10).rounded()) * 10) feet." : ""
        func named(_ key: String, _ fallback: String) -> String { let n = a[key] ?? ""; return n.isEmpty ? fallback : n }
        if a["ltva"] != nil { return LandAnswer(onBLM: true, words: "Yes. You are in the \(named("ltva", "permit")) " + Region.current.ltvaAnswer + near) }
        if a["free"] != nil { return LandAnswer(onBLM: true, words: "Yes. You are on BLM land, in the \(named("free", "free")) 14-day camping area. Camping is free for up to 14 days in any 28." + near) }
        if a["blm"] != nil { return LandAnswer(onBLM: true, words: "Yes. You are on BLM land. Camping is generally allowed for up to 14 days unless the area is posted closed." + near) }
        if a["trust"] != nil { return LandAnswer(onBLM: false, words: "No. You are not on BLM land. This is Arizona State Trust land. Camping or riding here needs a state recreation permit: $15 a year for one person, $20 for a family, up to 14 days of camping a year." + (a["crit"] == nil ? "" : " " + LandStore.tribal) + near) }
        if a["crit"] != nil { return LandAnswer(onBLM: false, words: "No. You are not on BLM land. This is the Colorado River Indian Tribes reservation; tribal rules and permits apply." + near) }
        if a["mil"] != nil { return LandAnswer(onBLM: false, words: "No. You are not on BLM land. This is \(named("mil", "a military range")). Do not camp here." + near) }
        if a["refuge"] != nil { return LandAnswer(onBLM: false, words: "No. You are not on BLM land. This is a national wildlife refuge, with its own rules." + near) }
        if a["town"] != nil { return LandAnswer(onBLM: false, words: "No. You are not on BLM land. \(Region.current.townAnswer)" + near) }
        if y < Region.current.box.south || y > Region.current.box.north || x < Region.current.box.west || x > Region.current.box.east { return LandAnswer(onBLM: nil, words: "You are outside the area this map covers, so it cannot say whose land you are on.") }
        return LandAnswer(onBLM: false, words: "No. You are not on BLM land, as far as this map knows. It is likely private land. The map covers the Arizona side only." + near)
    }
}
