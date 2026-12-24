import SwiftUI
import MapLibre
import CoreLocation

// Current wildfires, from the National Interagency Fire Center's public services: where each fire is, and its outline
// where one has been mapped. The whole country is fetched at once and kept on the phone with the time it was checked,
// so with no signal the last copy still shows, and says how old it is.
enum FireFeed {
    private static let base = "https://services3.arcgis.com/T4QMspbfLg3qTGWY/arcgis/rest/services/"

    // Fires as the map draws them, plus the time they were fetched.
    struct Copy {
        var asOf: Date
        var areas: [[String: Any]]      // GeoJSON features, each with "name", "info" and "out"
        var points: [[String: Any]]
    }

    private static var file: URL {
        let folder = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
        try? FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        return folder.appendingPathComponent("fires.json")
    }

    static func saved() -> Copy? { (try? Data(contentsOf: file)).flatMap(read) }

    static func read(_ data: Data) -> Copy? {
        guard let all = try? JSONSerialization.jsonObject(with: data) as? [String: Any], let when = all["asOf"] as? Double,
              let areas = all["areas"] as? [[String: Any]], let points = all["points"] as? [[String: Any]] else { return nil }
        return Copy(asOf: Date(timeIntervalSince1970: when), areas: areas, points: points)
    }

    // Asks for both lists. Nothing is replaced unless both arrive whole, so a dropped signal never hides a fire.
    static func fetch() async -> Data? {
        async let askedShapes = list("WFIGS_Interagency_Perimeters_Current",
                                fields: "attr_IncidentName,poly_IncidentName,attr_IncidentTypeCategory,attr_IncidentSize,poly_GISAcres,attr_PercentContained,attr_FireDiscoveryDateTime,attr_FireOutDateTime,poly_DateCurrent",
                                extra: ["maxAllowableOffset": "0.0004"])
        async let askedSpots = list("WFIGS_Incident_Locations_Current",
                               fields: "IncidentName,IncidentTypeCategory,IncidentSize,PercentContained,FireDiscoveryDateTime,FireOutDateTime,ModifiedOnDateTime_dt", extra: [:])
        let gotShapes = await askedShapes, gotSpots = await askedSpots
        guard let shapes = gotShapes, let spots = gotSpots else { return nil }
        let areas = shapes.compactMap { describe($0, "attr_", outlined: "poly_DateCurrent") }
        let points = spots.compactMap { describe($0, "", outlined: nil) }
        let all: [String: Any] = ["asOf": Date().timeIntervalSince1970, "areas": areas, "points": points]
        guard let data = try? JSONSerialization.data(withJSONObject: all) else { return nil }
        try? data.write(to: file, options: .atomic)
        return data
    }

    // Every record of one service. It hands them out in pages when a busy season has more than one page's worth.
    private static func list(_ service: String, fields: String, extra: [String: String]) async -> [[String: Any]]? {
        var all: [[String: Any]] = []
        for _ in 0..<12 {
            var parts = URLComponents(string: base + service + "/FeatureServer/0/query")!
            var q = ["where": "1=1", "outFields": fields, "outSR": "4326", "geometryPrecision": "4", "orderByFields": "OBJECTID",
                     "resultOffset": "\(all.count)", "resultRecordCount": "1000", "f": "geojson"]
            q.merge(extra) { $1 }
            parts.queryItems = q.map { URLQueryItem(name: $0.key, value: $0.value) }
            var request = URLRequest(url: parts.url!)
            request.timeoutInterval = 40
            request.cachePolicy = .reloadIgnoringLocalCacheData
            guard let (data, response) = try? await URLSession.shared.data(for: request), (response as? HTTPURLResponse)?.statusCode == 200,
                  let answer = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
                  let page = answer["features"] as? [[String: Any]] else { return nil }
            all += page
            let more = (answer["exceededTransferLimit"] as? Bool) ?? ((answer["properties"] as? [String: Any])?["exceededTransferLimit"] as? Bool) ?? false
            if !more || page.isEmpty { return all }
        }
        return nil
    }

    // Keeps wildfires only (the lists also carry planned burns) and puts what is known about each into words.
    private static func describe(_ feature: [String: Any], _ prefix: String, outlined: String?) -> [String: Any]? {
        guard let p = feature["properties"] as? [String: Any], let shape = feature["geometry"] as? [String: Any] else { return nil }
        if p[prefix + "IncidentTypeCategory"] as? String == "RX" { return nil }
        func number(_ key: String) -> Double? { (p[key] as? NSNumber)?.doubleValue }
        func day(_ key: String) -> String? {
            number(key).map { Date(timeIntervalSince1970: $0 / 1000).formatted(.dateTime.month(.abbreviated).day().year()) }
        }
        var name = ((p[prefix + "IncidentName"] as? String) ?? (p["poly_IncidentName"] as? String) ?? "").trimmingCharacters(in: .whitespaces)
        if name == name.uppercased() { name = name.capitalized }
        if !name.lowercased().hasSuffix("fire") && !name.lowercased().hasSuffix("complex") { name += name.isEmpty ? "Wildfire" : " Fire" }
        let out = number(prefix + "FireOutDateTime") != nil
        let held = number(prefix + "PercentContained")
        var bits: [String] = []
        if let acres = number(prefix + "IncidentSize") ?? number("poly_GISAcres"), acres > 0 {
            bits.append(acres < 1 ? "Under 1 acre" : acres < 2 ? "About 1 acre" : NumberFormatter.localizedString(from: NSNumber(value: Int(acres.rounded())), number: .decimal) + " acres")
        }
        bits.append(out ? "reported out" : held.map { "\(Int($0))% contained" } ?? "containment not reported")
        var text = bits.joined(separator: ", ") + "."
        if let found = day(prefix + "FireDiscoveryDateTime") { text += " Started \(found)." }
        if let outlined, let drawn = day(outlined) { text += " Outline from \(drawn)." }
        if outlined == nil, let told = day("ModifiedOnDateTime_dt") { text += " Last report \(told)." }
        // Quiet: out or fully contained. Still marked, in grey, because the ground can stay closed long after.
        return ["type": "Feature", "geometry": shape, "properties": ["name": name, "info": text, "quiet": out || (held ?? 0) >= 100 ? 1 : 0]]
    }

    // The fires that matter for a part of the map: mapped outlines that reach into it, and uncontained fires within two miles of it.
    struct Zones {
        var rings: [[CLLocationCoordinate2D]] = []
        var spots: [CLLocation] = []

        init(_ copy: Copy, south: Double, west: Double, north: Double, east: Double) {
            for f in copy.areas {
                guard let g = f["geometry"] as? [String: Any] else { continue }
                let shapes = (g["coordinates"] as? [[[[Double]]]]) ?? (g["coordinates"] as? [[[Double]]]).map { [$0] } ?? []
                for edge in shapes.compactMap({ $0.first }) {
                    let ring = edge.filter { $0.count > 1 }.map { CLLocationCoordinate2D(latitude: $0[1], longitude: $0[0]) }
                    let lats = ring.map(\.latitude), lons = ring.map(\.longitude)
                    guard let a = lats.min(), let b = lats.max(), let c = lons.min(), let d = lons.max() else { continue }
                    if a <= north && b >= south && c <= east && d >= west { rings.append(ring) }
                }
            }
            for f in copy.points where (f["properties"] as? [String: Any])?["quiet"] as? Int == 0 {
                guard let at = (f["geometry"] as? [String: Any])?["coordinates"] as? [Double], at.count > 1 else { continue }
                if at[1] > south - 0.05 && at[1] < north + 0.05 && at[0] > west - 0.05 && at[0] < east + 0.05 { spots.append(CLLocation(latitude: at[1], longitude: at[0])) }
            }
        }

        func touch(_ c: CLLocationCoordinate2D) -> Bool {
            for ring in rings {
                var inside = false, j = ring.count - 1
                for i in ring.indices {
                    let a = ring[i], b = ring[j]
                    if (a.latitude > c.latitude) != (b.latitude > c.latitude),
                       c.longitude < (b.longitude - a.longitude) * (c.latitude - a.latitude) / (b.latitude - a.latitude) + a.longitude { inside.toggle() }
                    j = i
                }
                if inside { return true }
            }
            let here = CLLocation(latitude: c.latitude, longitude: c.longitude)
            return spots.contains { $0.distance(from: here) < 3219 }
        }
    }
}

extension MapModel {
    // Fetches the fires when the layer is on and the copy on the phone is more than a quarter hour old.
    func checkFires(force: Bool = false) async {
        guard force || FireWatch.on || layersOn.contains("fires"), !firesBusy else { return }
        if fires == nil { fires = FireFeed.saved(); drawFires() }
        if let fires, Date().timeIntervalSince(fires.asOf) < 900 { return }
        if Date().timeIntervalSince(firesTried) < 60 { return }     // no signal: not asked again on every move of the map
        firesTried = Date()
        firesBusy = true
        let data = await FireFeed.fetch()
        firesBusy = false
        if let data, let fresh = FireFeed.read(data) {
            fires = fresh
            drawFires()
            FireWatch.check(fresh, here: here?.coordinate, all: false)
        }
    }

    // Right after alerts are switched on: every fire in range now is told about once.
    func announceFires() async {
        await checkFires(force: true)
        if let fires { FireWatch.check(fires, here: here?.coordinate, all: true) }
    }

    // "Checked 12:14 PM", with the day when it was not today.
    var firesChecked: String {
        guard let when = fires?.asOf else { return "" }
        return Calendar.current.isDateInToday(when) ? when.formatted(date: .omitted, time: .shortened) : when.formatted(date: .abbreviated, time: .shortened)
    }
    var firesFresh: Bool { fires.map { Date().timeIntervalSince($0.asOf) < 3600 } ?? false }

    // Red while a fire is not fully contained, grey once it is. A flame marks each one, so small fires show from far out.
    func drawFires() {
        guard let style = view?.style else { return }
        let on = layersOn.contains("fires")
        if on, style.source(withIdentifier: "fires-areas") == nil {
            let red = UIColor(red: 0.90, green: 0.12, blue: 0.08, alpha: 1), grey = UIColor(red: 0.38, green: 0.36, blue: 0.35, alpha: 1)
            let areas = MLNShapeSource(identifier: "fires-areas", shape: nil, options: nil)
            let points = MLNShapeSource(identifier: "fires-points", shape: nil, options: nil)
            style.addSource(areas)
            style.addSource(points)
            var made: [MLNStyleLayer] = []
            for (quiet, color) in [(1, grey), (0, red)] {
                let fill = MLNFillStyleLayer(identifier: "fires-fill\(quiet)", source: areas)
                fill.predicate = NSPredicate(format: "quiet == %d", quiet)
                fill.fillColor = NSExpression(forConstantValue: color)
                fill.fillOpacity = NSExpression(forConstantValue: 0.22)
                let edge = MLNLineStyleLayer(identifier: "fires-line\(quiet)", source: areas)
                edge.predicate = NSPredicate(format: "quiet == %d", quiet)
                edge.lineColor = NSExpression(forConstantValue: color)
                edge.lineWidth = NSExpression(forConstantValue: 2)
                made += [fill, edge]
            }
            for (quiet, color) in [(1, grey), (0, red)] {
                style.setImage(MapModel.flame(color), forName: "flame\(quiet)")
                let mark = MLNSymbolStyleLayer(identifier: "fires-dot\(quiet)", source: points)
                mark.predicate = NSPredicate(format: "quiet == %d", quiet)
                mark.iconImageName = NSExpression(forConstantValue: "flame\(quiet)")
                mark.iconAllowsOverlap = NSExpression(forConstantValue: true)
                mark.iconIgnoresPlacement = NSExpression(forConstantValue: true)
                made.append(mark)
            }
            for layer in made {
                if let tracks = style.layer(withIdentifier: "saved-halo") { style.insertLayer(layer, below: tracks) } else { style.addLayer(layer) }
            }
        }
        for id in MapModel.fireLayers { style.layer(withIdentifier: id)?.isVisible = on }
        guard on, let fires else { return }
        for (id, list) in [("fires-areas", fires.areas), ("fires-points", fires.points)] {
            guard let source = style.source(withIdentifier: id) as? MLNShapeSource,
                  let data = try? JSONSerialization.data(withJSONObject: ["type": "FeatureCollection", "features": list]) else { continue }
            source.shape = try? MLNShape(data: data, encoding: String.Encoding.utf8.rawValue)
        }
    }

    static let fireLayers = ["fires-fill1", "fires-line1", "fires-fill0", "fires-line0", "fires-dot1", "fires-dot0"]

    // The fire under a tap: its flame first, then its outline.
    func fire(at point: CGPoint, box: CGRect) -> ParcelInfo? {
        guard let view, layersOn.contains("fires") else { return nil }
        let hit = view.visibleFeatures(in: box, styleLayerIdentifiers: ["fires-dot0", "fires-dot1"]).first
            ?? view.visibleFeatures(at: point, styleLayerIdentifiers: ["fires-fill0", "fires-fill1"]).first
        guard let hit else { return nil }
        return ParcelInfo(id: hit.attribute(forKey: "name") as? String ?? "Wildfire",
                          owner: (hit.attribute(forKey: "info") as? String ?? "") + " Checked \(firesChecked).", layer: "Wildfire")
    }

    private static func flame(_ color: UIColor) -> UIImage {
        let size = CGSize(width: 26, height: 26)
        return UIGraphicsImageRenderer(size: size).image { _ in
            UIColor.white.setFill()
            UIBezierPath(ovalIn: CGRect(origin: .zero, size: size)).fill()
            color.setFill()
            UIBezierPath(ovalIn: CGRect(x: 2, y: 2, width: 22, height: 22)).fill()
            let symbol = UIImage(systemName: "flame.fill", withConfiguration: UIImage.SymbolConfiguration(pointSize: 12, weight: .bold))?.withTintColor(.white, renderingMode: .alwaysOriginal)
            if let symbol { symbol.draw(at: CGPoint(x: (size.width - symbol.size.width) / 2, y: (size.height - symbol.size.height) / 2)) }
        }
    }
}
