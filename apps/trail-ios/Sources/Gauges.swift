import SwiftUI
import MapLibre
import CoreLocation

// Live flow at U.S. Geological Survey stream gauges, for the part of the map on screen. Readings are a few minutes to an
// hour old and provisional. Nothing is kept on the phone: with no signal the layer simply has nothing to show.
enum GaugeFeed {
    private static let base = "https://api.waterdata.usgs.gov/ogcapi/v0/collections/"

    struct Reading {
        let name: String
        let at: CLLocationCoordinate2D
        let flow: Double        // cubic feet per second
        let time: Date
    }

    static func fetch(west: Double, south: Double, east: Double, north: Double) async -> [Reading]? {
        let box = String(format: "%.3f,%.3f,%.3f,%.3f", west, south, east, north)
        async let askedFlows = list("latest-continuous", ["bbox": box, "parameter_code": "00060", "limit": "5000", "properties": "monitoring_location_id,value,time"])
        async let askedNames = list("monitoring-locations", ["bbox": box, "site_type_code": "ST", "limit": "5000", "properties": "monitoring_location_name"])
        let gotFlows = await askedFlows, gotNames = await askedNames
        guard let flows = gotFlows else { return nil }
        var names: [String: String] = [:]
        for f in gotNames ?? [] {
            guard let p = f["properties"] as? [String: Any], let name = p["monitoring_location_name"] as? String else { continue }
            if let id = (f["id"] as? String) ?? (p["id"] as? String) { names[id] = tidy(name) }
        }
        let stamp = ISO8601DateFormatter()
        var out: [Reading] = []
        for f in flows {
            guard let p = f["properties"] as? [String: Any], let id = p["monitoring_location_id"] as? String,
                  let at = (f["geometry"] as? [String: Any])?["coordinates"] as? [Double], at.count > 1,
                  let flow = (p["value"] as? String).flatMap(Double.init) ?? (p["value"] as? NSNumber)?.doubleValue,
                  let time = (p["time"] as? String).flatMap({ stamp.date(from: $0) }) else { continue }
            // The list also carries gauges that stopped reporting years ago.
            if Date().timeIntervalSince(time) > 2 * 86400 || flow < 0 { continue }
            out.append(Reading(name: names[id] ?? "Stream gauge " + id.replacingOccurrences(of: "USGS-", with: ""),
                               at: CLLocationCoordinate2D(latitude: at[1], longitude: at[0]), flow: flow, time: time))
        }
        return out
    }

    private static func list(_ collection: String, _ query: [String: String]) async -> [[String: Any]]? {
        var parts = URLComponents(string: base + collection + "/items")!
        parts.queryItems = (query.merging(["f": "json"]) { $1 }).map { URLQueryItem(name: $0.key, value: $0.value) }
        var request = URLRequest(url: parts.url!)
        request.timeoutInterval = 30
        guard let (data, response) = try? await URLSession.shared.data(for: request), (response as? HTTPURLResponse)?.statusCode == 200,
              let answer = try? JSONSerialization.jsonObject(with: data) as? [String: Any] else { return nil }
        return answer["features"] as? [[String: Any]]
    }

    // "BILL WILLIAMS RIVER NEAR PARKER, AZ" reads better as "Bill Williams River near Parker, AZ".
    private static func tidy(_ name: String) -> String {
        var words = name.capitalized.components(separatedBy: " ")
        let small = ["Near": "near", "At": "at", "Above": "above", "Below": "below", "Nr": "near", "Bl": "below", "Ab": "above", "Of": "of", "And": "and"]
        for i in words.indices.dropFirst() { if let s = small[words[i]] { words[i] = s } }
        if let last = words.last, last.count == 2, words.count > 1, words[words.count - 2].hasSuffix(",") { words[words.count - 1] = last.uppercased() }
        return words.joined(separator: " ")
    }

    static func words(_ r: Reading) -> String {
        let amount = r.flow == 0 ? "No flow" : r.flow < 10 ? String(format: "%.1f cubic feet per second", r.flow)
            : NumberFormatter.localizedString(from: NSNumber(value: Int(r.flow.rounded())), number: .decimal) + " cubic feet per second"
        let when = Calendar.current.isDateInToday(r.time) ? r.time.formatted(date: .omitted, time: .shortened) : r.time.formatted(date: .abbreviated, time: .shortened)
        return "\(amount). Read \(when). Provisional, and it does not say how deep a crossing is."
    }
}

extension MapModel {
    // Asks again when the map moves outside what was last fetched, or after a quarter of an hour.
    func checkGauges() async {
        guard layersOn.contains("gauges"), !gaugesBusy, let view, view.zoomLevel >= 6.5 else { return }
        let b = view.visibleCoordinateBounds
        if let had = gaugesBox, had[0] <= b.sw.longitude, had[1] <= b.sw.latitude, had[2] >= b.ne.longitude, had[3] >= b.ne.latitude,
           Date().timeIntervalSince(gaugesAt) < 900 { return }
        if Date().timeIntervalSince(gaugesTried) < 20 { return }
        gaugesTried = Date()
        // A margin around the screen, so small moves do not ask again.
        let dx = (b.ne.longitude - b.sw.longitude) / 2, dy = (b.ne.latitude - b.sw.latitude) / 2
        let box = [b.sw.longitude - dx, b.sw.latitude - dy, b.ne.longitude + dx, b.ne.latitude + dy]
        gaugesBusy = true
        let got = await GaugeFeed.fetch(west: box[0], south: box[1], east: box[2], north: box[3])
        gaugesBusy = false
        guard let got else { return }
        gauges = got
        gaugesBox = box
        gaugesAt = Date()
        drawGauges()
    }

    // Blue where water is moving, sand-coloured where the gauge reads no flow.
    func drawGauges() {
        guard let style = view?.style else { return }
        let on = layersOn.contains("gauges")
        if on, style.source(withIdentifier: "gauges") == nil {
            let source = MLNShapeSource(identifier: "gauges", shape: nil, options: nil)
            style.addSource(source)
            for (dry, color) in [(1, UIColor(red: 0.72, green: 0.60, blue: 0.40, alpha: 1)), (0, UIColor(red: 0.05, green: 0.45, blue: 0.85, alpha: 1))] {
                let dot = MLNCircleStyleLayer(identifier: "gauges-dot\(dry)", source: source)
                dot.predicate = NSPredicate(format: "dry == %d", dry)
                dot.circleColor = NSExpression(forConstantValue: color)
                dot.circleRadius = NSExpression(forConstantValue: 7)
                dot.circleStrokeColor = NSExpression(forConstantValue: UIColor.white)
                dot.circleStrokeWidth = NSExpression(forConstantValue: 2.5)
                if let tracks = style.layer(withIdentifier: "saved-halo") { style.insertLayer(dot, below: tracks) } else { style.addLayer(dot) }
            }
        }
        for id in ["gauges-dot0", "gauges-dot1"] { style.layer(withIdentifier: id)?.isVisible = on }
        guard on, let source = style.source(withIdentifier: "gauges") as? MLNShapeSource else { return }
        source.shape = MLNShapeCollectionFeature(shapes: gauges.map { r in
            let point = MLNPointFeature()
            point.coordinate = r.at
            point.attributes = ["name": r.name, "info": GaugeFeed.words(r), "dry": r.flow == 0 ? 1 : 0]
            return point
        })
    }

    func gauge(in box: CGRect) -> ParcelInfo? {
        guard let view, layersOn.contains("gauges"),
              let hit = view.visibleFeatures(in: box, styleLayerIdentifiers: ["gauges-dot0", "gauges-dot1"]).first else { return nil }
        return ParcelInfo(id: hit.attribute(forKey: "name") as? String ?? "Stream gauge", owner: hit.attribute(forKey: "info") as? String ?? "", layer: "Stream gauge")
    }
}

// What rock is under a spot, from Macrostrat's compilation of published geologic maps (CC-BY 4.0). In the United States
// the middle scale is the U.S. Geological Survey's State Geologic Map Compilation.
enum Geology {
    static func unit(at c: CLLocationCoordinate2D) async -> String? {
        guard let url = URL(string: String(format: "https://macrostrat.org/api/v2/geologic_units/map?lat=%.5f&lng=%.5f", c.latitude, c.longitude)) else { return nil }
        var request = URLRequest(url: url)
        request.timeoutInterval = 15
        guard let (data, _) = try? await URLSession.shared.data(for: request),
              let all = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
              let units = (all["success"] as? [String: Any])?["data"] as? [[String: Any]], !units.isEmpty else { return nil }
        // The most detailed map that covers the spot.
        let order = ["large": 0, "medium": 1, "small": 2, "tiny": 3]
        guard let best = units.min(by: { (order[$0["scale"] as? String ?? ""] ?? 9) < (order[$1["scale"] as? String ?? ""] ?? 9) }) else { return nil }
        var parts: [String] = []
        if let name = (best["name"] as? String)?.trimmingCharacters(in: .whitespaces), !name.isEmpty { parts.append(name) }
        if let age = best["best_int_name"] as? String, !age.isEmpty, !(parts.first ?? "").localizedCaseInsensitiveContains(age) { parts.append(age) }
        var rock = (best["lith"] as? String ?? "").replacingOccurrences(of: "Major:", with: "").replacingOccurrences(of: "Minor:", with: "")
        rock = rock.replacingOccurrences(of: "{", with: "").replacingOccurrences(of: "}", with: "").replacingOccurrences(of: ",", with: ", ").replacingOccurrences(of: "  ", with: " ")
        if !rock.isEmpty, rock.count < 80 { parts.append(rock.prefix(1).uppercased() + rock.dropFirst()) }
        return parts.isEmpty ? nil : parts.joined(separator: ". ")
    }
}
