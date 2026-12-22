import SwiftUI
import CoreLocation
import MapLibre

// A spot the campsite finder suggests.
final class CampPin: MLNPointAnnotation {}

// Looks over what is on screen for likely free dispersed campsites: BLM or national forest land, close to a road you
// can drive, on gentle ground, and outside wilderness, military land, tribal land and wildfires. It is a starting point;
// signs, closures and fire orders on the ground still decide.
enum CampFinder {
    static let roadLayers = ["blm_roads_public", "blm_roads_limited", "fs_roads", "blm_trails_motor"]
    static let keepOut = ["wilderness", "military", "tribal_lands"]

    @MainActor
    static func find(on model: MapModel) async -> (pins: [CampPin], note: String) {
        guard let view = model.view else { return ([], "") }
        guard view.zoomLevel >= 10.5 else { return ([], "Zoom in to about 15 miles across, then try again.") }
        await model.checkFires(force: true)      // whether or not the layer is showing
        let b = view.visibleCoordinateBounds
        let fires = model.fires.map { FireFeed.Zones($0, south: b.sw.latitude, west: b.sw.longitude, north: b.ne.latitude, east: b.ne.longitude) }
        let shown = Set(model.offlineLayers).subtracting(model.offlineHidden)

        // Roads on screen, from the road layers that are on.
        var segments: [(CLLocationCoordinate2D, CLLocationCoordinate2D)] = []
        let roadIDs = Set(roadLayers.filter { shown.contains($0) }.map { "off-\($0)-line" })
        if !roadIDs.isEmpty {
            for f in view.visibleFeatures(in: view.bounds, styleLayerIdentifiers: roadIDs) {
                var lines: [MLNPolyline] = []
                if let one = f as? MLNPolylineFeature { lines = [one] }
                if let many = f as? MLNMultiPolylineFeature { lines = many.polylines }
                for line in lines where line.pointCount > 1 {
                    var pts = [CLLocationCoordinate2D](repeating: CLLocationCoordinate2D(), count: Int(line.pointCount))
                    line.getCoordinates(&pts, range: NSRange(location: 0, length: pts.count))
                    for i in 1..<pts.count { segments.append((pts[i - 1], pts[i])) }
                }
            }
        }

        // Ground heights for the slope check; needs a signal (or tiles seen before).
        let w0 = TerrainBuilder.world(CLLocationCoordinate2D(latitude: b.ne.latitude, longitude: b.sw.longitude))
        let w1 = TerrainBuilder.world(CLLocationCoordinate2D(latitude: b.sw.latitude, longitude: b.ne.longitude))
        let ground = await TerrainBuilder.heights(z: 13, x0: w0.x, y0: w0.y, x1: w1.x, y1: w1.y)
        let haveGround = !ground.tiles.isEmpty

        let cols = 22, rows = 34
        let k = cos((b.sw.latitude + b.ne.latitude) / 2 * .pi / 180), mPerDeg = 111_320.0
        var found: [(c: CLLocationCoordinate2D, road: Double, slope: Double, land: String)] = []
        for r in 0..<rows {
            for col in 0..<cols {
                let lat = b.sw.latitude + (b.ne.latitude - b.sw.latitude) * (Double(r) + 0.5) / Double(rows)
                let lon = b.sw.longitude + (b.ne.longitude - b.sw.longitude) * (Double(col) + 0.5) / Double(cols)
                let c = CLLocationCoordinate2D(latitude: lat, longitude: lon)
                guard let code = LandGrid.code(lat: lat, lon: lon), code == "BLM" || code == "USFS" else { continue }
                // Inside an area to stay out of?
                let p = view.convert(c, toPointTo: view)
                let blocked = keepOut.filter { shown.contains($0) }.map { "off-\($0)-fill" }
                if !blocked.isEmpty, !view.visibleFeatures(at: p, styleLayerIdentifiers: Set(blocked)).isEmpty { continue }
                if let fires, fires.touch(c) { continue }
                // Distance to the nearest road, in metres.
                var road = Double.greatestFiniteMagnitude
                if !segments.isEmpty {
                    for (a, z) in segments {
                        let ax = (a.longitude - lon) * k * mPerDeg, ay = (a.latitude - lat) * mPerDeg
                        let zx = (z.longitude - lon) * k * mPerDeg, zy = (z.latitude - lat) * mPerDeg
                        if min(abs(ax), abs(zx)) > 400 && ax * zx > 0 { continue }
                        if min(abs(ay), abs(zy)) > 400 && ay * zy > 0 { continue }
                        let dx = zx - ax, dy = zy - ay, len2 = dx * dx + dy * dy
                        let t = len2 > 0 ? max(0, min(1, -(ax * dx + ay * dy) / len2)) : 0
                        road = min(road, hypot(ax + t * dx, ay + t * dy))
                    }
                    guard road <= 250 else { continue }
                }
                // Slope over about 30 metres each way.
                var slope = 0.0
                if haveGround {
                    let step = 30.0 / mPerDeg
                    func h(_ dLat: Double, _ dLon: Double) -> Double {
                        let w = TerrainBuilder.world(CLLocationCoordinate2D(latitude: lat + dLat, longitude: lon + dLon))
                        return Double(ground.metres(w.x, w.y))
                    }
                    let gx = (h(0, step / k) - h(0, -step / k)) / 60, gy = (h(step, 0) - h(-step, 0)) / 60
                    slope = atan(hypot(gx, gy)) * 180 / .pi
                    guard slope <= 6 else { continue }
                }
                found.append((c, road, slope, code == "BLM" ? "BLM land" : "National forest"))
            }
        }
        // Flattest and closest to a road first, then kept at least 600 m apart, at most 20.
        found.sort { ($0.slope + min($0.road, 250) / 60) < ($1.slope + min($1.road, 250) / 60) }
        var kept: [CampPin] = []
        var spots: [CLLocationCoordinate2D] = []
        for f in found {
            if spots.contains(where: { Follower.metres($0, f.c) < 600 }) { continue }
            let pin = CampPin()
            pin.coordinate = f.c
            pin.title = "Possible campsite"
            var bits = [f.land]
            if f.road < 1_000_000 { bits.append(String(format: "%.0f ft from a road", f.road * 3.28084)) }
            if haveGround { bits.append(String(format: "%.0f° slope", f.slope)) }
            pin.subtitle = bits.joined(separator: " · ")
            kept.append(pin)
            spots.append(f.c)
            if kept.count >= 20 { break }
        }
        var notes: [String] = []
        notes.append(kept.isEmpty ? "No likely campsites here." : "\(kept.count) possible campsite\(kept.count == 1 ? "" : "s").")
        if roadIDs.isEmpty { notes.append("Turn on Roads to check distance to a road.") }
        if model.fires == nil { notes.append("Wildfires could not be checked.") } else if !model.firesFresh { notes.append("Wildfires last checked \(model.firesChecked).") }
        if !haveGround { notes.append("No signal for the slope check.") }
        if !kept.isEmpty { notes.append("Check signs, closures and fire rules on the ground.") }
        return (kept, notes.joined(separator: " "))
    }
}

// The line at the bottom of the map while campsite suggestions are showing.
struct CampLine: View {
    @ObservedObject var map: MapModel
    var body: some View {
        if !map.campNote.isEmpty {
            HStack(spacing: 10) {
                Image(systemName: "tent.fill").foregroundStyle(Theme.sage)
                Text(map.campNote).font(.footnote.weight(.semibold)).lineLimit(3)
                Spacer(minLength: 0)
                Button { map.clearCamps() } label: { Label("Clear", systemImage: "xmark") }.buttonStyle(Filled(color: Theme.night))
            }
            .padding(.horizontal, 12).padding(.vertical, 9)
            .glass()
        }
    }
}
