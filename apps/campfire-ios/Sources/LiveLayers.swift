import SwiftUI
import MapKit

// Layers drawn from the agencies' own live maps, so they carry on past this town. Each needs a signal.

// BLM's national map of who manages the land, as see-through tiles over the map. Ground our own layers already color is
// left out of it. BLM's pictures stop at zoom 14: closer in, the right corner of the zoom-14 picture is enlarged, so the
// colors stay on all the way down to a campsite.
final class NationalLand: MKTileOverlay {
    private let cuts: [LandCut]
    init(cuts: [LandCut] = []) {
        self.cuts = cuts
        super.init(urlTemplate: "https://gis.blm.gov/arcgis/rest/services/lands/BLM_Natl_SMA_Cached_without_PriUnk/MapServer/tile/{z}/{y}/{x}")
        canReplaceMapContent = false
        maximumZ = 21
    }

    private static func across(_ lon: Double, _ n: Double) -> Double { (lon + 180) / 360 * n }
    private static func down(_ lat: Double, _ n: Double) -> Double {
        let s = sin(lat * .pi / 180)
        return (0.5 - log((1 + s) / (1 - s)) / (4 * .pi)) * n
    }
    private static func latitude(_ y: Double, _ n: Double) -> Double { atan(sinh(.pi * (1 - 2 * y / n))) * 180 / .pi }

    // The shapes that touch this square, as paths in its own points.
    private func paths(_ path: MKTileOverlayPath, _ side: Double) -> [CGPath] {
        let n = Double(1 << path.z), x = Double(path.x), y = Double(path.y)
        let west = x / n * 360 - 180, east = (x + 1) / n * 360 - 180
        let north = NationalLand.latitude(y, n), south = NationalLand.latitude(y + 1, n)
        return cuts.filter { $0.east >= west && $0.west <= east && $0.north >= south && $0.south <= north }.map { cut in
            let out = CGMutablePath()
            for ring in cut.rings {
                let points = ring.map { p -> CGPoint in
                    let px = (NationalLand.across(p.longitude, n) - x) * side
                    let py = (NationalLand.down(p.latitude, n) - y) * side
                    return CGPoint(x: px, y: py)
                }
                out.addLines(between: points)
                out.closeSubpath()
            }
            return out
        }
    }

    override func loadTile(at path: MKTileOverlayPath, result: @escaping (Data?, Error?) -> Void) {
        let up = max(0, path.z - 14), parts = 1 << up, side: CGFloat = 256
        let holes = paths(path, Double(side))
        if up == 0 && holes.isEmpty { super.loadTile(at: path, result: result); return }
        let parent = MKTileOverlayPath(x: path.x >> up, y: path.y >> up, z: path.z - up, contentScaleFactor: path.contentScaleFactor)
        super.loadTile(at: parent) { data, error in
            guard let data, let whole = UIImage(data: data) else { result(nil, error ?? URLError(.cannotDecodeContentData)); return }
            let format = UIGraphicsImageRendererFormat()
            format.scale = 2
            format.opaque = false
            let piece = UIGraphicsImageRenderer(size: CGSize(width: side, height: side), format: format).pngData { drawing in
                let corner = CGPoint(x: -CGFloat(path.x % parts) * side, y: -CGFloat(path.y % parts) * side)
                whole.draw(in: CGRect(origin: corner, size: CGSize(width: side * CGFloat(parts), height: side * CGFloat(parts))))
                let pen = drawing.cgContext
                pen.setBlendMode(.clear)
                pen.setLineWidth(3)
                pen.setLineJoin(.round)
                for hole in holes {
                    pen.addPath(hole)
                    pen.fillPath(using: .evenOdd)
                    pen.addPath(hole)
                    pen.strokePath()
                }
            }
            result(piece, nil)
        }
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
    private var land = NationalLand()
    private var landKey = ""

    // The national map with the ground of the switched-on layers left out. A new one is made when those change.
    func national(_ key: String, _ cuts: @autoclosure () -> [LandCut]) -> NationalLand {
        if key != landKey {
            landKey = key
            land = NationalLand(cuts: cuts())
        }
        return land
    }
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
