import SwiftUI
import MapKit

// Layers drawn from the agencies' own live maps, so they carry on past this town. Each needs a signal.

// BLM's national map of who manages the land, as see-through tiles over the map.
final class NationalLand: MKTileOverlay {
    init() {
        super.init(urlTemplate: "https://gis.blm.gov/arcgis/rest/services/lands/BLM_Natl_SMA_Cached_without_PriUnk/MapServer/tile/{z}/{y}/{x}")
        canReplaceMapContent = false
        maximumZ = 18
    }
}

let wildColor = UIColor(red: 47 / 255, green: 107 / 255, blue: 58 / 255, alpha: 1)
let fireColor = UIColor(red: 198 / 255, green: 40 / 255, blue: 40 / 255, alpha: 1)

// Wilderness areas and wildfires near this town, fetched the first time their switch goes on.
@MainActor
final class LiveStore: ObservableObject {
    @Published var wild: [MKPolygon] = []      // each titled "wild"
    @Published var fires: [MKPolygon] = []     // each titled "fire"
    @Published var wildNote = ""
    @Published var fireNote = ""
    let land = NationalLand()
    private var wildLoaded = false, fireLoaded = false

    // About 400 miles around the town.
    private var box: String {
        let c = Region.current.centre
        return String(format: "%.2f,%.2f,%.2f,%.2f", c.longitude - 7, c.latitude - 6, c.longitude + 7, c.latitude + 6)
    }

    private func shapes(_ address: String, title: String, name: String) async -> [MKPolygon]? {
        guard let url = URL(string: address),
              let (data, response) = try? await URLSession.shared.data(from: url),
              (response as? HTTPURLResponse)?.statusCode == 200,
              let top = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
              let features = top["features"] as? [[String: Any]] else { return nil }
        var out: [MKPolygon] = []
        for feature in features {
            guard let geometry = feature["geometry"] as? [String: Any], let kind = geometry["type"] as? String else { continue }
            let label = (feature["properties"] as? [String: Any])?[name] as? String ?? ""
            var polygons: [[[[Double]]]] = []
            if kind == "Polygon", let one = geometry["coordinates"] as? [[[Double]]] { polygons = [one] }
            if kind == "MultiPolygon", let many = geometry["coordinates"] as? [[[[Double]]]] { polygons = many }
            for rings in polygons {
                let made = rings.map { ring -> MKPolygon in
                    let points = ring.filter { $0.count >= 2 }.map { CLLocationCoordinate2D(latitude: $0[1], longitude: $0[0]) }
                    return MKPolygon(coordinates: points, count: points.count)
                }
                guard let outer = made.first, outer.pointCount > 2 else { continue }
                let shape = MKPolygon(points: outer.points(), count: outer.pointCount, interiorPolygons: Array(made.dropFirst()))
                shape.title = title
                shape.subtitle = label
                out.append(shape)
            }
        }
        return out
    }

    func loadWild() async {
        if wildLoaded { return }
        wildNote = "Loading…"
        let found = await shapes("https://gis.blm.gov/arcgis/rest/services/lands/BLM_Natl_NLCS_WLD_WSA/MapServer/0/query?where=1%3D1&geometry=\(box)&geometryType=esriGeometryEnvelope&inSR=4326&spatialRel=esriSpatialRelIntersects&outFields=NLCS_NAME&outSR=4326&maxAllowableOffset=0.003&f=geojson",
                                 title: "wild", name: "NLCS_NAME")
        if let found { wild = found; wildLoaded = true; wildNote = "" } else { wildNote = "Did not load. Check your signal, then switch it off and on." }
    }

    func loadFires() async {
        if fireLoaded { return }
        fireNote = "Loading…"
        let found = await shapes("https://services3.arcgis.com/T4QMspbfLg3qTGWY/arcgis/rest/services/WFIGS_Interagency_Perimeters_Current/FeatureServer/0/query?where=1%3D1&geometry=\(box)&geometryType=esriGeometryEnvelope&inSR=4326&spatialRel=esriSpatialRelIntersects&outFields=poly_IncidentName&outSR=4326&maxAllowableOffset=0.002&f=geojson",
                                 title: "fire", name: "poly_IncidentName")
        if let found { fires = found; fireLoaded = true; fireNote = found.isEmpty ? "None burning near here right now." : "" } else { fireNote = "Did not load. Check your signal, then switch it off and on." }
    }
}
