import SwiftUI
import MapLibre
import CoreLocation

// Extra map layers drawn straight from public government map servers.
// Each one is a picture layer: the server draws it for the part of the map on screen.
struct Overlay: Identifiable {
    let id: String
    let title: String
    let group: String
    let tiles: String
    var opacity = 1.0
    var maxZoom: Double? = nil      // the deepest zoom the server has tiles for; past it, those are stretched
}

enum Overlays {
    // BLM moved its national services to these addresses; the old /arcgis/ ones stop on Feb 1, 2027.
    private static let blm = "https://gis.blm.gov/natl/rest/services/"
    private static let blmGrid = "https://gis.blm.gov/natlplss/rest/services/"
    private static let fs = "https://apps.fs.usda.gov/arcx/rest/services/EDW/"
    private static let usgs = "https://carto.nationalmap.gov/arcgis/rest/services/"
    private static let base = "https://basemap.nationalmap.gov/arcgis/rest/services/"

    private static func draw(_ service: String, _ layers: String? = nil) -> String {
        var url = service + "/MapServer/export?bbox={bbox-epsg-3857}&bboxSR=3857&imageSR=3857&size=512,512&dpi=192&format=png32&transparent=true&f=image"
        if let layers { url += "&layers=show:" + layers }
        return url
    }

    static let all: [Overlay] = [
        Overlay(id: "blm_routes", title: "BLM motorized roads and trails", group: "Where you can drive", tiles: draw(blm + "transportation/BLM_Natl_GTLF_Public_Display", "0,1,2,3")),
        Overlay(id: "fs_routes", title: "Forest Service motor vehicle routes", group: "Where you can drive", tiles: draw(fs + "EDW_MVUM_01", "1,2")),
        Overlay(id: "blm_wild", title: "BLM wilderness and study areas", group: "Closed or special land", tiles: draw(blm + "lands/BLM_Natl_NLCS_WLD_WSA", "0,1"), opacity: 0.6),
        Overlay(id: "fs_wild", title: "Wilderness areas", group: "Closed or special land", tiles: draw(fs + "EDW_Wilderness_01", "0"), opacity: 0.6),
        Overlay(id: "monuments", title: "National monuments and conservation areas", group: "Closed or special land", tiles: draw(blm + "lands/BLM_Natl_NLCS_NM_NCA_poly", "0"), opacity: 0.6),
        Overlay(id: "tribal", title: "Tribal lands", group: "Closed or special land", tiles: draw("https://biamaps.geoplatform.gov/server/rest/services/DivLTR/BIA_AIAN_National_LAR", "0"), opacity: 0.6),
        Overlay(id: "blm_rec", title: "BLM camping, OHV areas and trailheads", group: "Places", tiles: draw(blm + "recreation/BLM_Natl_Recreation_Sites_Facilities", "1,2,6,7")),
        Overlay(id: "fs_rec", title: "Forest Service recreation sites", group: "Places", tiles: draw(fs + "EDW_RecreationOpportunities_01", "0")),
        Overlay(id: "names", title: "Place names", group: "Places", tiles: draw(usgs + "geonames")),
        Overlay(id: "plss", title: "Township and section grid", group: "Reference", tiles: draw(blmGrid + "Cadastral/BLM_Natl_PLSS_CadNSDI", "1,2")),
        Overlay(id: "geology", title: "Geology", group: "Terrain", tiles: "https://tiles.macrostrat.org/carto/{z}/{x}/{y}.png", opacity: 0.55, maxZoom: 12),
        Overlay(id: "contours", title: "Contour lines", group: "Terrain", tiles: draw(usgs + "contours")),
        steep,
        Overlay(id: "hillshade", title: "Hillshade", group: "Terrain", tiles: base + "USGSShadedReliefOnly/MapServer/tile/{z}/{y}/{x}", opacity: 0.5),
        Overlay(id: "water", title: "Washes, streams and springs", group: "Terrain", tiles: base + "USGSHydroCached/MapServer/tile/{z}/{y}/{x}"),
        Overlay(id: "oldtopo", title: "Historical topo maps", group: "Terrain", tiles: "https://utility.arcgis.com/usrsvcs/servers/88d12190e2494ce89374311800af4c4a/rest/services/USGS_Historical_Topographic_Maps/ImageServer/exportImage?bbox={bbox-epsg-3857}&bboxSR=3857&imageSR=3857&size=512,512&format=jpgpng&f=image"),
    ]

    // Ground steeper than 15 degrees, coloured yellow, orange (25) and red (35 and up); flatter ground stays clear.
    // USGS 3D Elevation Program works the slope out on its server from its elevation data.
    private static let steepRule: String = {
        let rule = #"{"rasterFunction":"Colormap","rasterFunctionArguments":{"Colormap":[[1,255,214,0],[2,255,120,0],[3,220,20,30]],"Raster":{"rasterFunction":"Remap","rasterFunctionArguments":{"InputRanges":[0,15,15,25,25,35,35,90],"OutputValues":[0,1,2,3],"NoDataRanges":[0,15],"Raster":{"rasterFunction":"Slope","rasterFunctionArguments":{"ZFactor":1,"SlopeType":1}}}}}}"#
        return rule.addingPercentEncoding(withAllowedCharacters: .alphanumerics) ?? ""
    }()
    static let steep = Overlay(id: "steep", title: "Steep ground (yellow 15°, orange 25°, red 35°+)", group: "Terrain",
        tiles: "https://elevation.nationalmap.gov/arcgis/rest/services/3DEPElevation/ImageServer/exportImage?bbox={bbox-epsg-3857}&bboxSR=3857&imageSR=3857&size=512,512&format=png32&renderingRule=" + steepRule + "&f=image",
        opacity: 0.6)

    static var groups: [String] {
        var seen: [String] = []
        for o in all where !seen.contains(o.group) { seen.append(o.group) }
        return seen
    }
}

// What a tap on the map shows. For a parcel: its number and owner. For a downloaded layer: the name, a detail line and the layer's title.
// An owner name drawn inside a parcel.
final class OwnerLabel: MLNPointAnnotation {
    var text = ""
    var size: CGFloat = 11
    var angle: CGFloat = 0     // turned to run along the parcel's long side
    var light = false          // white lettering, for the satellite picture
    // Assessor records often add "ET AL", "TRUSTEE" and the like; those are left off the map.
    static func tidy(_ owner: String) -> String {
        var words = owner.uppercased().split(whereSeparator: { $0 == " " || $0 == "," }).map(String.init)
        while let last = words.last, ["ET", "AL", "ETAL", "ET AL", "TR", "TRS", "TRUSTEE", "TRUSTEES", "JT", "JTWROS"].contains(last), words.count > 1 { words.removeLast() }
        return words.prefix(4).joined(separator: " ")
    }
    static func initials(_ owner: String) -> String {
        let skip: Set<String> = ["&", "AND", "THE", "OF", "ET", "AL", "LLC", "INC", "TR", "TRUST", "TRUSTEE"]
        let letters = tidy(owner).split(separator: " ").filter { !skip.contains(String($0)) }.compactMap { $0.first(where: \.isLetter) }
        return String(letters.prefix(3))
    }
}

struct ParcelInfo: Equatable {
    let id: String
    let owner: String
    var layer = ""
    var elevation = ""
    var rock = ""          // what the geologic map shows here, filled in while the Geology layer is on
    var spot: CLLocationCoordinate2D? = nil
    var area = ""          // which county file the parcel came from, e.g. az_la_paz
    var acres = ""         // rough size worked out from the drawn outline
    // The same find, whatever has been filled in on the card since.
    func sameThing(_ o: ParcelInfo) -> Bool { id == o.id && layer == o.layer && owner == o.owner && area == o.area && spot?.latitude == o.spot?.latitude }
    static func == (a: ParcelInfo, b: ParcelInfo) -> Bool {
        a.rock == b.rock && a.area == b.area && a.acres == b.acres && a.id == b.id && a.owner == b.owner && a.layer == b.layer && a.elevation == b.elevation && a.spot?.latitude == b.spot?.latitude && a.spot?.longitude == b.spot?.longitude
    }
}

extension MapBox.Coordinator {
    // The size of the lit outline in acres. The outline comes from the map tiles, which simplify shapes and cut
    // lots at tile edges, so this is a rough figure and is worded as one.
    static func acresText(_ shapes: [MLNShape]) -> String {
        func ring(_ points: [CLLocationCoordinate2D]) -> Double {
            guard points.count > 2 else { return 0 }
            let k = 111_320.0, lat0 = points[0].latitude * .pi / 180
            var sum = 0.0
            for i in 0..<points.count {
                let a = points[i], b = points[(i + 1) % points.count]
                sum += (a.longitude * k * cos(lat0)) * (b.latitude * k) - (b.longitude * k * cos(lat0)) * (a.latitude * k)
            }
            return abs(sum) / 2
        }
        func coords(_ p: MLNPolygon) -> [CLLocationCoordinate2D] {
            var out = [CLLocationCoordinate2D](repeating: kCLLocationCoordinate2DInvalid, count: Int(p.pointCount))
            p.getCoordinates(&out, range: NSRange(location: 0, length: Int(p.pointCount)))
            return out
        }
        func area(_ p: MLNPolygon) -> Double {
            ring(coords(p)) - (p.interiorPolygons ?? []).reduce(0) { $0 + ring(coords($1)) }
        }
        var metres = 0.0
        for shape in shapes {
            if let p = shape as? MLNPolygon { metres += area(p) }
            if let m = shape as? MLNMultiPolygon { metres += m.polygons.reduce(0) { $0 + area($1) } }
        }
        let acres = metres / 4046.86
        guard acres > 0.01 else { return "" }
        if acres < 10 { return String(format: "About %.1f acres", acres) }
        return "About " + NumberFormatter.localizedString(from: NSNumber(value: Int(acres.rounded())), number: .decimal) + " acres"
    }
}

// Ground height from the free elevation tiles on AWS (Terrain Tiles, open data). Each pixel of a tile holds the
// height in its colour: metres = red * 256 + green + blue / 256 - 32768. The phone keeps tiles it has fetched.
enum Elevation {
    static let tiles = "https://s3.amazonaws.com/elevation-tiles-prod/terrarium/{z}/{x}/{y}.png"

    static func feet(at c: CLLocationCoordinate2D) async -> Double? {
        let z = 13, n = Double(1 << z)
        let fx = (c.longitude + 180) / 360 * n
        let lat = c.latitude * .pi / 180
        let fy = (1 - log(tan(lat) + 1 / cos(lat)) / .pi) / 2 * n
        let x = Int(fx), y = Int(fy)
        let url = URL(string: tiles.replacingOccurrences(of: "{z}", with: "\(z)").replacingOccurrences(of: "{x}", with: "\(x)").replacingOccurrences(of: "{y}", with: "\(y)"))!
        var request = URLRequest(url: url)
        request.cachePolicy = .returnCacheDataElseLoad
        guard let (data, _) = try? await URLSession.shared.data(for: request), let image = UIImage(data: data)?.cgImage else { return nil }
        let w = image.width, h = image.height
        var pixels = [UInt8](repeating: 0, count: w * h * 4)
        guard let ctx = CGContext(data: &pixels, width: w, height: h, bitsPerComponent: 8, bytesPerRow: w * 4, space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue) else { return nil }
        ctx.draw(image, in: CGRect(x: 0, y: 0, width: w, height: h))
        let px = min(w - 1, Int((fx - Double(x)) * Double(w))), py = min(h - 1, Int((fy - Double(y)) * Double(h)))
        let i = (py * w + px) * 4
        let metres = Double(pixels[i]) * 256 + Double(pixels[i + 1]) + Double(pixels[i + 2]) / 256 - 32768
        return metres * 3.28084
    }
}

// How each downloaded layer file is drawn. A downloaded file not listed here is treated as parcels.
// One National Weather Service warning.
struct WeatherAlert: Identifiable, Equatable {
    let id: String
    let event: String
    let severity: String
    let headline: String
    let detail: String
    let advice: String
    let ends: Date?
    var serious: Bool { severity == "Extreme" || severity == "Severe" }
}

struct OfflineLook {
    let title: String
    let shape: String       // "area", "line" or "point"
    let color: UIColor
    var dashed = false
    var fill = 0.2          // how strong an area's tint is
}

enum Offline {
    private static func rgb(_ r: CGFloat, _ g: CGFloat, _ b: CGFloat) -> UIColor { UIColor(red: r, green: g, blue: b, alpha: 1) }
    private static let hike = rgb(0.86, 0.13, 0.42)
    // Listed in drawing order: areas at the bottom, then routes, then places on top.
    static let looks: [(String, OfflineLook)] = [
        ("burn_scars", OfflineLook(title: "Past fires", shape: "area", color: rgb(0.35, 0.22, 0.15), fill: 0.16)),
        // Claims overlap each other a great deal, so their tint is faint.
        ("claims", OfflineLook(title: "Mining claims (active)", shape: "area", color: rgb(0.78, 0.58, 0.05), fill: 0.07)),
        ("blm_fossils", OfflineLook(title: "Rock likely to hold fossils (check collecting rules)", shape: "area", color: rgb(0.75, 0.50, 0.10), fill: 0.14)),
        ("blm_horse_areas", OfflineLook(title: "Wild horse and burro herd areas", shape: "area", color: rgb(0.55, 0.35, 0.15), fill: 0.10)),
        ("blm_acec", OfflineLook(title: "BLM special areas (extra rules)", shape: "area", color: rgb(0.80, 0.30, 0.45), fill: 0.12)),
        ("tribal_lands", OfflineLook(title: "Tribal lands", shape: "area", color: rgb(0.10, 0.50, 0.55))),
        ("military", OfflineLook(title: "Military land", shape: "area", color: rgb(0.30, 0.30, 0.33))),
        ("blm_monuments", OfflineLook(title: "Monuments and conservation areas", shape: "area", color: rgb(0.45, 0.30, 0.70))),
        ("blm_wilderness_study", OfflineLook(title: "Wilderness study areas", shape: "area", color: rgb(0.85, 0.45, 0.10))),
        ("wilderness", OfflineLook(title: "Wilderness (no vehicles)", shape: "area", color: rgb(0.75, 0.20, 0.20))),
        ("blm_roads_public", OfflineLook(title: "BLM roads, open", shape: "line", color: rgb(0.62, 0.30, 0.05))),
        ("blm_roads_limited", OfflineLook(title: "BLM roads, limited", shape: "line", color: rgb(0.62, 0.30, 0.05), dashed: true)),
        ("blm_trails_motor", OfflineLook(title: "BLM motor trails, open", shape: "line", color: rgb(0.05, 0.50, 0.20))),
        ("blm_trails_limited", OfflineLook(title: "BLM motor trails, limited", shape: "line", color: rgb(0.05, 0.50, 0.20), dashed: true)),
        ("blm_wild_rivers", OfflineLook(title: "Wild and scenic rivers", shape: "line", color: rgb(0.10, 0.45, 0.85))),
        ("blm_access", OfflineLook(title: "Public access easements across private land", shape: "line", color: rgb(0.60, 0.10, 0.70))),
        ("fs_roads", OfflineLook(title: "Forest Service roads open to vehicles", shape: "line", color: rgb(0.45, 0.38, 0.05))),
        ("fs_trails", OfflineLook(title: "Forest Service motor trails", shape: "line", color: rgb(0.10, 0.42, 0.45))),
        ("imagery_tracks", OfflineLook(title: "Tracks seen in aerial imagery (not designated routes)", shape: "line", color: rgb(0.55, 0.20, 0.60), dashed: true)),
        ("hike_southwest", OfflineLook(title: "Hiking trails, Southwest", shape: "line", color: hike, dashed: true)),
        ("hike_mountain", OfflineLook(title: "Hiking trails, Rocky Mountains", shape: "line", color: hike, dashed: true)),
        ("hike_northwest", OfflineLook(title: "Hiking trails, Northwest", shape: "line", color: hike, dashed: true)),
        ("hike_central", OfflineLook(title: "Hiking trails, Central states", shape: "line", color: hike, dashed: true)),
        ("hike_east", OfflineLook(title: "Hiking trails, East", shape: "line", color: hike, dashed: true)),
        ("hike_alaska", OfflineLook(title: "Hiking trails, Alaska", shape: "line", color: hike, dashed: true)),
        ("hike_hawaii", OfflineLook(title: "Hiking trails, Hawaii", shape: "line", color: hike, dashed: true)),
        ("mines", OfflineLook(title: "Mines and prospects", shape: "point", color: rgb(0.35, 0.33, 0.30))),
        ("springs", OfflineLook(title: "Springs", shape: "point", color: rgb(0.10, 0.55, 0.80))),
        ("historic", OfflineLook(title: "Ghost towns and old sites", shape: "point", color: rgb(0.50, 0.25, 0.55))),
        ("nrhp", OfflineLook(title: "Historic places", shape: "point", color: rgb(0.62, 0.32, 0.12))),
        ("rock_art_more", OfflineLook(title: "Rock art site, not checked", shape: "point", color: rgb(0.85, 0.45, 0.35))),
        ("rock_art", OfflineLook(title: "Rock art site", shape: "point", color: rgb(0.72, 0.16, 0.10))),
        ("hot_springs", OfflineLook(title: "Hot springs", shape: "point", color: rgb(0.95, 0.40, 0.10))),
        ("fs_rec_sites", OfflineLook(title: "Forest Service recreation sites", shape: "point", color: rgb(0.15, 0.50, 0.30))),
        ("blm_rockhound", OfflineLook(title: "BLM rockhounding sites", shape: "point", color: rgb(0.60, 0.25, 0.65))),
        ("osm_fuel", OfflineLook(title: "Fuel stations", shape: "point", color: rgb(0.85, 0.15, 0.15))),
        ("osm_water", OfflineLook(title: "Drinking water and RV dump stations", shape: "point", color: rgb(0.10, 0.50, 0.90))),
        ("osm_propane", OfflineLook(title: "Propane", shape: "point", color: rgb(0.15, 0.35, 0.75))),
        ("blm_ltva", OfflineLook(title: "Long-term visitor area", shape: "point", color: rgb(0.45, 0.20, 0.65))),
        ("blm_places", OfflineLook(title: "BLM places: water, toilets, overlooks, boat ramps", shape: "point", color: rgb(0.15, 0.45, 0.60))),
        ("blm_rec_sites", OfflineLook(title: "BLM recreation sites", shape: "point", color: rgb(0.20, 0.40, 0.85))),
        ("blm_trailheads", OfflineLook(title: "BLM trailheads", shape: "point", color: rgb(0.50, 0.30, 0.10))),
        ("blm_ohv_areas", OfflineLook(title: "BLM OHV areas", shape: "point", color: rgb(0.90, 0.45, 0.00))),
        ("blm_camping", OfflineLook(title: "BLM camping", shape: "point", color: rgb(0.10, 0.55, 0.25))),
    ]
    static func look(_ name: String) -> OfflineLook? { looks.first { $0.0 == name }?.1 }
    // Files older versions used. They are not offered any more, and a copy on the phone is removed.
    static let retired: Set<String> = ["wildfires"]
    // Files that draw from further out than the rest, which wait for about a county's width.
    static let early: Set<String> = Set(HikeRegions.files + ["burn_scars", "hot_springs", "rock_art", "rock_art_more", "blm_ltva", "nrhp", "osm_propane"])
    static let fire = OfflineLook(title: "Wildfires", shape: "area", color: rgb(0.90, 0.12, 0.08))
}

// The quick switches along the top of the map. Each one turns a family of layers on or off together:
// the downloaded copies when they are on the phone, otherwise the live versions that need a signal.
struct QuickGroup: Identifiable {
    let id: String
    let title: String
    let symbol: String
    let color: UIColor
    let offline: [String]
    let live: [String]
}

enum Quick {
    private static func rgb(_ r: CGFloat, _ g: CGFloat, _ b: CGFloat) -> UIColor { UIColor(red: r, green: g, blue: b, alpha: 1) }
    static let groups: [QuickGroup] = [
        QuickGroup(id: "roads", title: "Roads", symbol: "car.fill", color: rgb(0.62, 0.30, 0.05), offline: ["blm_roads_public", "blm_roads_limited", "fs_roads", "blm_access", "imagery_tracks"], live: ["blm_routes"]),
        QuickGroup(id: "trails", title: "Trails", symbol: "point.topleft.down.curvedto.point.bottomright.up", color: rgb(0.05, 0.50, 0.20), offline: ["blm_trails_motor", "blm_trails_limited", "fs_trails"] + HikeRegions.files, live: ["fs_routes"]),
        QuickGroup(id: "camps", title: "Camping", symbol: "tent.fill", color: rgb(0.10, 0.55, 0.25), offline: ["blm_camping", "blm_ohv_areas", "blm_trailheads", "blm_rec_sites", "fs_rec_sites", "blm_places", "blm_ltva"], live: ["blm_rec"]),
        QuickGroup(id: "closed", title: "No-go", symbol: "nosign", color: rgb(0.75, 0.20, 0.20), offline: ["wilderness", "blm_wilderness_study", "military", "tribal_lands", "blm_monuments", "blm_acec"], live: ["blm_wild", "fs_wild", "tribal"]),
        QuickGroup(id: "mines", title: "Mines", symbol: "hammer.fill", color: rgb(0.35, 0.33, 0.30), offline: ["mines", "claims", "blm_fossils", "blm_rockhound"], live: []),
        QuickGroup(id: "history", title: "History", symbol: "building.columns.fill", color: rgb(0.50, 0.25, 0.55), offline: ["historic", "nrhp", "rock_art", "rock_art_more"], live: []),
        QuickGroup(id: "springs", title: "Springs", symbol: "drop.fill", color: rgb(0.10, 0.55, 0.80), offline: ["springs", "hot_springs"], live: []),
        QuickGroup(id: "fuel", title: "Fuel & water", symbol: "fuelpump.fill", color: rgb(0.85, 0.15, 0.15), offline: ["osm_fuel", "osm_water", "osm_propane"], live: []),
        QuickGroup(id: "nature", title: "Wild", symbol: "leaf.fill", color: rgb(0.55, 0.35, 0.15), offline: ["blm_horse_areas", "blm_wild_rivers"], live: []),
        QuickGroup(id: "fires", title: "Fires", symbol: "flame.fill", color: rgb(0.95, 0.30, 0.05), offline: [], live: []),
    ]
}

// What the buttons and sheets ask of the map. The map view itself is made in MapBox below.
@MainActor
final class MapModel: ObservableObject {
    weak var view: MLNMapView?
    // Told where the map is each time it stops moving: west, south, east, north, zoom.
    var onMove: ((Double, Double, Double, Double, Double) -> Void)? { didSet { reportPlace() } }
    // How far in the map is, and whether tiles are still coming in, for the status line.
    @Published var zoom = 0.0
    @Published var loading = false     // shown only once tiles have been coming for a while, so quick redraws don't blink
    private var rawLoading = false
    var isRawLoading: Bool { rawLoading }
    private var loadingCheck: Task<Void, Never>?

    func setLoading(_ now: Bool) {
        guard now != rawLoading else { return }
        rawLoading = now
        loadingCheck?.cancel()
        if now {
            loadingCheck = Task { @MainActor [weak self] in
                try? await Task.sleep(nanoseconds: 1_500_000_000)
                guard let self, !Task.isCancelled, self.rawLoading else { return }
                self.loading = true
                // A tile that never arrives (no signal, a server that is down) keeps the map "loading" for good.
                // The note gives up after a while instead of sitting on screen and hiding the other hints.
                try? await Task.sleep(nanoseconds: 20_000_000_000)
                guard !Task.isCancelled else { return }
                self.loading = false
            }
        } else if loading {
            loading = false
        }
    }
    // The switches are remembered, so the map opens the way it was left.
    @Published var basemap = UserDefaults.standard.string(forKey: "basemap") ?? "topo" {
        didSet { UserDefaults.standard.set(basemap, forKey: "basemap"); apply(); labelOwners() }
    }
    @Published var showLand = UserDefaults.standard.object(forKey: "showLand") as? Bool ?? true {
        didSet { UserDefaults.standard.set(showLand, forKey: "showLand"); apply() }
    }
    @Published var landOpacity = UserDefaults.standard.object(forKey: "landOpacity") as? Double ?? 0.45 {
        didSet { UserDefaults.standard.set(landOpacity, forKey: "landOpacity"); apply() }
    }
    @Published var showParcels = UserDefaults.standard.object(forKey: "showParcels") as? Bool ?? true {
        didSet { UserDefaults.standard.set(showParcels, forKey: "showParcels"); apply(); labelOwners() }
    }
    @Published var parcelAreas: [String] = []          // every county file on the phone
    private(set) var shownAreas: [String] = []          // the ones on the map now: those near the view
    private var parcelFiles: [String: (url: URL, box: [Double]?)] = [:]
    // Owner names written inside the parcels on screen: whole when they fit, initials when not.
    @Published var showOwners = UserDefaults.standard.object(forKey: "showOwners") as? Bool ?? true {
        didSet { UserDefaults.standard.set(showOwners, forKey: "showOwners"); labelOwners() }
    }
    private var ownerLabels: [OwnerLabel] = []
    // While recording: the privately owned parcel the phone is on, and whether to warn about it.
    @Published var under: ParcelInfo?
    @Published var landAlerts = UserDefaults.standard.object(forKey: "landAlerts") as? Bool ?? true {
        didSet { UserDefaults.standard.set(landAlerts, forKey: "landAlerts"); if !landAlerts { under = nil } }
    }
    private var warnedParcel = ""

    // "You are on": who manages the land under the phone, asked of the BLM's land status map. It needs a signal.
    @Published var standing = ""
    @Published var standingKind = ""
    private var standingAt: CLLocation?
    private var standingAsked = Date.distantPast

    static let landNames: [String: String] = [
        "BLM": "BLM land", "USFS": "National forest", "NPS": "National Park Service land", "FWS": "Wildlife refuge", "BIA": "Tribal land",
        "NTVALL": "Alaska Native land", "NTVPIC": "Alaska Native land", "USBR": "Bureau of Reclamation land", "ST": "State land",
        "LG": "Local government land", "PVT": "Private or unlisted land", "UND": "Private or unlisted land",
        "ARMY": "Military land", "NAVY": "Military land", "USAF": "Military land", "USMC": "Military land", "DOD": "Military land",
        "USACE": "Army Corps of Engineers land"]
    static let military: Set<String> = ["DOD", "ARMY", "USAF", "NAVY", "USMC"]

    // The BLM record gives each military branch its own code and no unit name, so the two big ranges in western
    // Arizona are named from where they are. Arizona's state land is trust land, which needs a state permit.
    static func landName(_ code: String, state: String?, at c: CLLocationCoordinate2D) -> String {
        let y = c.latitude, x = c.longitude
        if code == "ARMY", y > 32.7, y < 33.6, x > -114.7, x < -113.6 { return "Yuma Proving Ground (military, keep out)" }
        if code == "USAF", y < 32.95, x > -114.6, x < -112.3 { return "Barry M. Goldwater Range (military, keep out)" }
        if military.contains(code) { return "Military land (keep out unless posted open)" }
        if code == "ST", state == "AZ" { return "Arizona State Trust land (permit needed)" }
        return landNames[code] ?? "Other government land"
    }

    func whereAmI(_ place: CLLocation) {
        // Asked again only after moving a little, or after a few minutes.
        if let last = standingAt, place.distance(from: last) < 120, Date().timeIntervalSince(standingAsked) < 300 { return }
        if Date().timeIntervalSince(standingAsked) < 8 { return }
        standingAt = place
        standingAsked = Date()
        let c = place.coordinate
        // The downloaded grid answers at once and with no signal; the BLM's own answer, when it arrives, is more exact.
        let offline = LandGrid.code(lat: c.latitude, lon: c.longitude)
        if let offline {
            let code = offline.isEmpty ? "UND" : offline
            standing = MapModel.landName(code, state: nil, at: c)
            standingKind = MapModel.military.contains(code) ? "DOD" : code
        }
        let url = URL(string: "https://gis.blm.gov/natl/rest/services/lands/BLM_Natl_SMA_Cached_without_PriUnk/MapServer/1/query?geometry=\(c.longitude),\(c.latitude)&geometryType=esriGeometryPoint&inSR=4326&spatialRel=esriSpatialRelIntersects&outFields=ADMIN_AGENCY_CODE,ADMIN_DEPT_CODE,ADMIN_ST&returnGeometry=false&f=json")!
        Task { @MainActor [weak self] in
            var request = URLRequest(url: url)
            request.timeoutInterval = 20
            guard let (data, _) = try? await URLSession.shared.data(for: request),
                  let answer = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
                  let found = answer["features"] as? [[String: Any]] else {
                // No signal. Without the grid an old answer from somewhere else would be wrong, so the line goes away.
                if offline == nil {
                    self?.standing = ""
                    self?.standingAsked = .distantPast
                }
                return
            }
            let attrs = found.first?["attributes"] as? [String: Any] ?? [:]
            var code = attrs["ADMIN_AGENCY_CODE"] as? String ?? "UND"
            // A Defense Department record under a branch code this list does not know is still military land.
            if attrs["ADMIN_DEPT_CODE"] as? String == "DOD", MapModel.landNames[code] == nil { code = "DOD" }
            self?.standing = MapModel.landName(code, state: attrs["ADMIN_ST"] as? String, at: c)
            self?.standingKind = MapModel.military.contains(code) ? "DOD" : code
        }
    }

    func clearLand() { under = nil; warnedParcel = "" }

    // National Weather Service warnings for where the phone is: flash floods, wind, heat and the like.
    @Published var alerts: [WeatherAlert] = []
    @Published var showAlerts = false
    private var weatherAt: CLLocation?
    private var weatherAsked = Date.distantPast

    func checkWeather(_ place: CLLocation) {
        // Not during the build machine's photos, which show a sample.
        if UserDefaults.standard.string(forKey: "overlays") != nil { return }
        // Asked again after ten minutes, or sooner after moving a few miles.
        let age = Date().timeIntervalSince(weatherAsked)
        if age < 60 { return }
        if let last = weatherAt, place.distance(from: last) < 5000, age < 600 { return }
        weatherAt = place
        weatherAsked = Date()
        let c = place.coordinate
        guard let url = URL(string: String(format: "https://api.weather.gov/alerts/active?point=%.4f,%.4f", c.latitude, c.longitude)) else { return }
        Task { @MainActor [weak self] in
            var request = URLRequest(url: url)
            request.timeoutInterval = 20
            request.setValue("application/geo+json", forHTTPHeaderField: "Accept")
            request.setValue("BriansTrailLog/0.1 (iOS app)", forHTTPHeaderField: "User-Agent")
            // No signal, or outside the United States: what was last heard stays until it expires.
            guard let (data, _) = try? await URLSession.shared.data(for: request),
                  let answer = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
                  let found = answer["features"] as? [[String: Any]] else { return }
            let dates = ISO8601DateFormatter()
            let rank = ["Extreme": 0, "Severe": 1, "Moderate": 2, "Minor": 3]
            self?.alerts = found.compactMap { item -> WeatherAlert? in
                guard let p = item["properties"] as? [String: Any], let event = p["event"] as? String else { return nil }
                let ends = ((p["ends"] as? String) ?? (p["expires"] as? String)).flatMap { dates.date(from: $0) }
                return WeatherAlert(id: (p["id"] as? String) ?? event, event: event, severity: (p["severity"] as? String) ?? "",
                                    headline: (p["headline"] as? String) ?? "", detail: (p["description"] as? String) ?? "",
                                    advice: (p["instruction"] as? String) ?? "", ends: ends)
            }
            .sorted { (rank[$0.severity] ?? 4) < (rank[$1.severity] ?? 4) }
        }
    }

    // Looks at the parcels drawn under the phone's position. It can only see what the map is showing, so it works
    // while the map is zoomed in on where you are. Parcels owned by a government are not warned about.
    func checkLand(at place: CLLocationCoordinate2D) {
        guard landAlerts, showParcels, let view, view.zoomLevel >= 13 else { under = nil; return }
        let point = view.convert(place, toPointTo: view)
        guard view.bounds.contains(point) else { under = nil; return }
        var found: ParcelInfo?
        for area in shownAreas {
            for hit in view.visibleFeatures(at: point, styleLayerIdentifiers: ["parcels-\(area)-fill"]) {
                guard let owner = hit.attribute(forKey: "owner") as? String, !owner.isEmpty, !MapModel.looksPublic(owner) else { continue }
                found = ParcelInfo(id: hit.attribute(forKey: "id") as? String ?? "", owner: Release.owner(owner, in: area), area: area)
                break
            }
            if found != nil { break }
        }
        if let found, found.area + found.id + found.owner != warnedParcel {
            warnedParcel = found.area + found.id + found.owner
            UINotificationFeedbackGenerator().notificationOccurred(.warning)
        }
        if found != under { withAnimation(.spring(response: 0.3)) { under = found } }
    }

    // Owner names that mean public land: the United States, a state, a county, a city and the like.
    static func looksPublic(_ owner: String) -> Bool {
        let plain = String(owner.uppercased().map { $0.isLetter || $0.isNumber ? $0 : " " })
        let text = " " + plain.split(separator: " ").joined(separator: " ") + " "
        let signs = [" UNITED STATES ", " USA ", " U S A ", " U S ", " BLM ", " BUREAU OF ", " STATE OF ", " COUNTY OF ", " CITY OF ", " TOWN OF ",
                     " FOREST SERVICE ", " NATIONAL FOREST ", " DEPT OF ", " DEPARTMENT OF ", " SCHOOL DISTRICT ", " STATE LAND "]
        return signs.contains { text.contains($0) } || text.hasSuffix(" COUNTY ")
    }
    @Published var picked: ParcelInfo? { didSet { if picked == nil { highlight([]) } } }
    @Published var showTerrain = UserDefaults.standard.bool(forKey: "showTerrain") {
        didSet { UserDefaults.standard.set(showTerrain, forKey: "showTerrain"); apply() }
    }
    // Downloaded layers found on the phone, and the ones switched off.
    @Published var offlineLayers: [String] = []
    @Published var offlineHidden: Set<String> = Set(UserDefaults.standard.stringArray(forKey: "offlineHidden") ?? []) {
        didSet { UserDefaults.standard.set(Array(offlineHidden), forKey: "offlineHidden"); apply() }
    }

    // Outlines the tapped parcel or area in bright blue so it is clear which one the card is about.
    // Shows what a tap found. Every card also gets the ground height there, and the rock while Geology is on,
    // each filled in when it arrives.
    func present(_ found: [ParcelInfo], shapes: [[MLNShape]], at spot: CLLocationCoordinate2D) {
        pickedAll = found.map { var info = $0; info.spot = spot; return info }
        pickedShapes = shapes
        choose(0)
    }

    func choose(_ index: Int) {
        guard pickedAll.indices.contains(index), let spot = pickedAll[index].spot else { return }
        UISelectionFeedbackGenerator().selectionChanged()
        withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) { picked = pickedAll[index] }
        highlight(pickedShapes.indices.contains(index) ? pickedShapes[index] : [])
        Task { @MainActor in
            guard let feet = await Elevation.feet(at: spot), self.picked?.spot?.latitude == spot.latitude else { return }
            self.picked?.elevation = String(format: "%@ ft", NumberFormatter.localizedString(from: NSNumber(value: Int(feet.rounded())), number: .decimal))
        }
        if layersOn.contains("geology") {
            Task { @MainActor in
                guard let rock = await Geology.unit(at: spot), self.picked?.spot?.latitude == spot.latitude else { return }
                self.picked?.rock = rock
            }
        }
    }

    // The other things found by the tap that put up the card now showing.
    var alsoHere: [ParcelInfo] {
        guard let now = picked, pickedAll.count > 1, pickedAll.contains(where: { now.sameThing($0) }) else { return [] }
        return pickedAll.filter { !now.sameThing($0) }
    }
    func choose(_ info: ParcelInfo) {
        if let i = pickedAll.firstIndex(where: { info.sameThing($0) }) { choose(i) }
    }

    func highlight(_ shapes: [MLNShape]) {
        guard let source = view?.style?.source(withIdentifier: "picked") as? MLNShapeSource else { return }
        source.shape = shapes.isEmpty ? nil : MLNShapeCollection(shapes: shapes)
    }
    @Published var overlaysOn: Set<String> = [] { didSet { applyOverlays() } }
    var pinnedOverlays: Set<String> = []        // set only by the build machine, for photos
    // The switches on the Layers screen, by layer id, and what the person said they are doing.
    @Published var layersOn: Set<String> = Set(UserDefaults.standard.stringArray(forKey: "layersOn") ?? []) {
        didSet { UserDefaults.standard.set(Array(layersOn), forKey: "layersOn"); resolveLayers(); drawFires(); drawGauges(); Task { await checkFires(); await checkGauges() } }
    }
    @Published var activities: Set<Outing> = Set((UserDefaults.standard.stringArray(forKey: "activities") ?? []).compactMap { Outing(rawValue: $0) }) {
        didSet { UserDefaults.standard.set(activities.map { $0.rawValue }, forKey: "activities") }
    }
    // Current wildfires: the copy on the phone, when it was last asked for, and whether it is being asked for now.
    @Published var fires: FireFeed.Copy?
    @Published var firesBusy = false
    var firesTried = Date.distantPast
    // Stream gauges for the part of the map last asked about.
    var gauges: [GaugeFeed.Reading] = []
    var gaugesBox: [Double]?
    var gaugesAt = Date.distantPast
    var gaugesTried = Date.distantPast
    @Published var gaugesBusy = false
    // Everything the last tap found, and the outline to light for each.
    @Published var pickedAll: [ParcelInfo] = []
    var pickedShapes: [[MLNShape]] = []
    // Layers starred to stay on whatever activity is picked.
    @Published var myLayers: Set<String> = Set(UserDefaults.standard.stringArray(forKey: "myLayers") ?? []) {
        didSet { UserDefaults.standard.set(Array(myLayers), forKey: "myLayers") }
    }
    @Published var pendingPin: CLLocationCoordinate2D?
    @Published var campNote = ""
    private var campPins: [CampPin] = []
    var planTap: ((CLLocationCoordinate2D) -> Void)?       // set while a route is being planned
    private var pins: [MLNPointAnnotation] = []
    var pinSpots: [CLLocationCoordinate2D] { pins.map { $0.coordinate } }
    var savedLine: [CLLocationCoordinate2D] = []

    func apply() {
        guard let style = view?.style else { return }
        style.layer(withIdentifier: "topo")?.isVisible = basemap == "topo"
        style.layer(withIdentifier: "imagery")?.isVisible = basemap == "imagery"
        // Shading drawn on the phone from the elevation tiles, so slopes and washes stand out.
        if showTerrain, style.layer(withIdentifier: "terrain") == nil {
            let dem = MLNRasterDEMSource(identifier: "terrain", tileURLTemplates: [Elevation.tiles], options: [.tileSize: 256, .maximumZoomLevel: 14, .demEncoding: MLNDEMEncoding.terrarium.rawValue])
            style.addSource(dem)
            let shade = MLNHillshadeStyleLayer(identifier: "terrain", source: dem)
            shade.hillshadeExaggeration = NSExpression(forConstantValue: 0.55)
            if let land = style.layer(withIdentifier: "land") { style.insertLayer(shade, below: land) } else { style.addLayer(shade) }
        }
        style.layer(withIdentifier: "terrain")?.isVisible = showTerrain
        if let land = style.layer(withIdentifier: "land") as? MLNRasterStyleLayer {
            land.isVisible = showLand
            land.rasterOpacity = NSExpression(forConstantValue: landOpacity)
        }
        showNearbyParcels()
        for area in shownAreas {
            style.layer(withIdentifier: "parcels-\(area)-fill")?.isVisible = showParcels
            style.layer(withIdentifier: "parcels-\(area)-line")?.isVisible = showParcels
        }
        for name in offlineLayers {
            for part in ["fill", "line", "dot"] {
                style.layer(withIdentifier: "off-\(name)-\(part)")?.isVisible = !offlineHidden.contains(name)
            }
        }
        if !showParcels { picked = nil }
    }

    // Adds a layer the first time it is switched on; after that it is only shown or hidden.
    func applyOverlays() {
        guard let style = view?.style else { return }
        for o in Overlays.all {
            let id = "ov-" + o.id
            if overlaysOn.contains(o.id), style.layer(withIdentifier: id) == nil {
                var options: [MLNTileSourceOption: Any] = [.tileSize: 256]
                if let deepest = o.maxZoom { options[.maximumZoomLevel] = deepest }
                let source = MLNRasterTileSource(identifier: id, tileURLTemplates: [o.tiles], options: options)
                style.addSource(source)
                let layer = MLNRasterStyleLayer(identifier: id, source: source)
                layer.rasterOpacity = NSExpression(forConstantValue: o.opacity)
                // From far out the servers draw every road and campground on top of each other, which hides the map.
                // Roads and trails wait until about a county fills the screen; drawn from farther out they run together into a black mass.
                if ["blm_routes", "fs_routes"].contains(o.id) { layer.minimumZoomLevel = 10 }
                if ["blm_rec", "fs_rec", "names"].contains(o.id) { layer.minimumZoomLevel = 8 }
                if let land = style.layer(withIdentifier: "land") { style.insertLayer(layer, above: land) } else { style.addLayer(layer) }
            }
            style.layer(withIdentifier: id)?.isVisible = overlaysOn.contains(o.id)
        }
    }

    // Whether a quick switch is on, and flipping it. Each one stands for a few layers of the Layers screen.
    private func items(_ group: QuickGroup) -> [LayerItem] { LayerList.all.filter { $0.id == group.id || !Set($0.files).isDisjoint(with: group.offline) } }
    func isOn(_ group: QuickGroup) -> Bool { items(group).contains { layersOn.contains($0.id) } }
    // With activities picked, the row on the map keeps to the switches those activities use.
    func suits(_ group: QuickGroup) -> Bool {
        activities.isEmpty || isOn(group) || items(group).contains { !activities.isDisjoint(with: $0.uses) }
    }
    func flip(_ group: QuickGroup) {
        let all = items(group)
        if isOn(group) { layersOn.subtract(all.map { $0.id }); return }
        let main = all.filter { !$0.extra }
        layersOn.formUnion((main.isEmpty ? all : main).map { $0.id })
    }

    // Parcel files (.pmtiles, made by build.js) that were copied into this app's folder in the Files app.
    // Each one becomes an outline layer that appears once the map is zoomed in.
    func loadParcels() {
        guard let style = view?.style else { return }
        let docs = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        let files = ((try? FileManager.default.contentsOfDirectory(at: docs, includingPropertiesForKeys: nil)) ?? [])
            .filter { $0.pathExtension.lowercased() == "pmtiles" && !Offline.retired.contains($0.deletingPathExtension().lastPathComponent) }
            .sorted { $0.lastPathComponent < $1.lastPathComponent }
        var areas: [String] = []
        var layers: [String] = []
        let named = Dictionary(uniqueKeysWithValues: files.map { ($0.deletingPathExtension().lastPathComponent, $0) })
        // Downloaded layers, in drawing order.
        for (name, look) in Offline.looks {
            guard let file = named[name] else { continue }
            layers.append(name)
            let id = "off-" + name
            if style.source(withIdentifier: id) != nil { continue }
            guard let url = URL(string: "pmtiles://" + file.absoluteString) else { continue }
            let source = MLNVectorTileSource(identifier: id, configurationURL: url)
            style.addSource(source)
            var made: [MLNStyleLayer] = []
            if look.shape == "area" {
                let fill = MLNFillStyleLayer(identifier: id + "-fill", source: source)
                fill.sourceLayerIdentifier = "data"
                fill.fillColor = NSExpression(forConstantValue: look.color)
                fill.fillOpacity = NSExpression(forConstantValue: look.fill)
                made.append(fill)
            }
            if look.shape == "area" || look.shape == "line" {
                let line = MLNLineStyleLayer(identifier: id + "-line", source: source)
                line.sourceLayerIdentifier = "data"
                line.lineColor = NSExpression(forConstantValue: look.color)
                line.lineWidth = NSExpression(forConstantValue: look.shape == "line" ? 2.4 : name == "claims" ? 0.8 : 1.5)
                if look.dashed { line.lineDashPattern = NSExpression(forConstantValue: [2, 1.5]) }
                made.append(line)
            }
            if look.shape == "point" {
                let dot = MLNCircleStyleLayer(identifier: id + "-dot", source: source)
                dot.sourceLayerIdentifier = "data"
                dot.circleColor = NSExpression(forConstantValue: look.color)
                dot.circleRadius = NSExpression(forConstantValue: 6.5)
                dot.circleStrokeColor = NSExpression(forConstantValue: UIColor.white)
                dot.circleStrokeWidth = NSExpression(forConstantValue: 1.8)
                made.append(dot)
            }
            for layer in made {
                if let above = style.layer(withIdentifier: "fires-fill1") ?? style.layer(withIdentifier: "saved-halo") { style.insertLayer(layer, below: above) } else { style.addLayer(layer) }
            }
        }
        offlineLayers = layers
        adoptOldSwitches()
        for name in Offline.retired { try? FileManager.default.removeItem(at: docs.appendingPathComponent(name + ".pmtiles")) }
        resolveLayers()
        drawFires()
        drawGauges()
        Task { await checkFires() }
        // County parcel files are only noted here. They are put on the map when the view comes near them (showNearbyParcels),
        // so a phone holding hundreds of counties is not drawing from all of them at once.
        for file in files {
            let area = file.deletingPathExtension().lastPathComponent
            if Offline.look(area) != nil { continue }
            areas.append(area)
            if parcelFiles[area] == nil { parcelFiles[area] = (file, MapModel.box(of: file)) }
        }
        for gone in Array(parcelFiles.keys) where !areas.contains(gone) { parcelFiles[gone] = nil }
        parcelAreas = areas
        showNearbyParcels()
        apply()
    }

    // West, south, east, north edges of a parcel file, read from the start of the file.
    private static func box(of file: URL) -> [Double]? {
        guard let handle = try? FileHandle(forReadingFrom: file) else { return nil }
        defer { try? handle.close() }
        guard let head = try? handle.read(upToCount: 127), head.count == 127 else { return nil }
        let d = [UInt8](head)
        func degrees(_ at: Int) -> Double {
            Double(Int32(bitPattern: UInt32(d[at]) | UInt32(d[at + 1]) << 8 | UInt32(d[at + 2]) << 16 | UInt32(d[at + 3]) << 24)) / 1e7
        }
        let box = [degrees(102), degrees(106), degrees(110), degrees(114)]
        return box[0] < box[2] && box[1] < box[3] ? box : nil
    }

    // Puts on the map the county files the view is in or close to, and takes off the ones it has left.
    func showNearbyParcels() {
        guard let view, let style = view.style else { return }
        var want: Set<String> = []
        // Parcel lines draw from zoom 13; files are made ready a little before that.
        if showParcels, view.zoomLevel >= 12 {
            let seen = view.visibleCoordinateBounds
            let padLon = (seen.ne.longitude - seen.sw.longitude) / 2, padLat = (seen.ne.latitude - seen.sw.latitude) / 2
            let west = seen.sw.longitude - padLon, east = seen.ne.longitude + padLon
            let south = seen.sw.latitude - padLat, north = seen.ne.latitude + padLat
            for (area, file) in parcelFiles {
                // A file whose edges could not be read is always shown.
                guard let b = file.box else { want.insert(area); continue }
                if b[0] <= east && b[2] >= west && b[1] <= north && b[3] >= south { want.insert(area) }
            }
        }
        if want == Set(shownAreas) { return }
        for area in shownAreas where !want.contains(area) {
            let id = "parcels-" + area
            for layer in [id + "-fill", id + "-line"] { if let old = style.layer(withIdentifier: layer) { style.removeLayer(old) } }
            if let old = style.source(withIdentifier: id) { style.removeSource(old) }
        }
        for area in want.sorted() {
            let id = "parcels-" + area
            guard style.source(withIdentifier: id) == nil, let file = parcelFiles[area]?.url,
                  let url = URL(string: "pmtiles://" + file.absoluteString) else { continue }
            let source = MLNVectorTileSource(identifier: id, configurationURL: url)
            style.addSource(source)
            // A faint fill so a tap anywhere inside a parcel finds it.
            let fill = MLNFillStyleLayer(identifier: id + "-fill", source: source)
            fill.sourceLayerIdentifier = "parcels"
            fill.fillColor = NSExpression(forConstantValue: UIColor.orange)
            // Nearly clear: some lots come as many stacked records (one per owner), and a stronger fill piles up to solid orange.
            fill.fillOpacity = NSExpression(forConstantValue: 0.003)
            let line = MLNLineStyleLayer(identifier: id + "-line", source: source)
            line.sourceLayerIdentifier = "parcels"
            line.lineColor = NSExpression(forConstantValue: UIColor(red: 0.93, green: 0.42, blue: 0.0, alpha: 0.85))
            // Hairlines when zoomed out so a town of lots doesn't turn solid orange; bolder up close.
            line.lineWidth = NSExpression(format: "mgl_interpolate:withCurveType:parameters:stops:($zoomLevel, 'linear', nil, %@)",
                                          [13: 0.5, 15: 1.0, 18: 2.2])
            if let tracks = style.layer(withIdentifier: "saved-halo") {
                style.insertLayer(fill, below: tracks)
                style.insertLayer(line, below: tracks)
            } else {
                style.addLayer(fill)
                style.addLayer(line)
            }
        }
        shownAreas = want.sorted()
    }

    // The spot being headed for, set from a card's "Go here".
    @Published var target: CLLocationCoordinate2D?
    var here: CLLocation? { view?.userLocation?.location }

    // Where the map is looking, with what is drawn on it, for the 3D view.
    func terrainPlace(track live: [CLLocationCoordinate2D]) -> TerrainPlace? {
        guard let view else { return nil }
        return TerrainPlace(center: view.centerCoordinate, zoom: view.zoomLevel, track: live.count > 1 ? live : savedLine, pins: pinSpots, here: here?.coordinate, pinNames: pins.map { $0.title ?? "" })
    }

    func zoom(by step: Double) {
        guard let view else { return }
        view.setZoomLevel(view.zoomLevel + step, animated: true)
    }

    func followMe() {
        view?.showsUserLocation = true
        view?.setUserTrackingMode(.follow, animated: true, completionHandler: nil)
    }

    // Writes owner names inside the parcels on screen, once the map stops moving. A name that fits its parcel
    // is written whole; otherwise its initials, then smaller initials; a parcel too small for those gets none.
    func labelOwners() {
        guard let view else { return }
        let fresh = ownerLabelsNow(in: view)
        // Swapping labels makes the map redraw; when nothing changed, leave them, or the redraw would ask for labels again forever.
        let key = { (l: OwnerLabel) in "\(l.text)|\(Int(l.coordinate.latitude * 20000))|\(Int(l.coordinate.longitude * 20000))|\(l.size)|\(Int(l.angle * 20))|\(l.light)" }
        if Set(fresh.map(key)) == Set(ownerLabels.map(key)) { return }
        // Every name on the map is taken off, not only the ones remembered here, and its lettering with it,
        // so a name from an earlier view can never be left lying under the new ones.
        let old = (view.annotations ?? []).compactMap { $0 as? OwnerLabel }
        let lettering = old.compactMap { view.view(for: $0) }
        view.removeAnnotations(old)
        for piece in lettering { piece.removeFromSuperview() }
        ownerLabels = fresh
        view.addAnnotations(ownerLabels)
    }

    private func ownerLabelsNow(in view: MLNMapView) -> [OwnerLabel] {
        var made: [OwnerLabel] = []
        guard showOwners, showParcels, view.zoomLevel >= 15 else { return made }
        let layers = Set(shownAreas.filter { !Release.owner("x", in: $0).isEmpty }.map { "parcels-\($0)-fill" })
        guard !layers.isEmpty else { return made }
        // A parcel cut by a tile edge comes back in pieces; the pieces are joined by parcel number.
        var shapes: [String: ([CGPoint], String)] = [:]
        for feature in view.visibleFeatures(in: view.bounds, styleLayerIdentifiers: layers) {
            guard let owner = feature.attribute(forKey: "owner") as? String, !owner.isEmpty else { continue }
            let id = feature.attribute(forKey: "id") as? String ?? owner
            var points: [CLLocationCoordinate2D] = []
            if let shape = feature as? MLNPolygonFeature {
                points = Array(UnsafeBufferPointer(start: shape.coordinates, count: Int(shape.pointCount)))
            } else if let many = feature as? MLNMultiPolygonFeature {
                for shape in many.polygons { points += Array(UnsafeBufferPointer(start: shape.coordinates, count: Int(shape.pointCount))) }
            }
            guard !points.isEmpty else { continue }
            let xs = points.map { view.convert($0, toPointTo: view) }
            shapes[id] = ((shapes[id]?.0 ?? []) + xs, owner)
            if shapes.count > 400 { break }
        }
        // Each parcel's long side and its length and width on screen, so a name can run along a slanted lot.
        struct Room { let center: CGPoint; let length: CGFloat; let width: CGFloat; let angle: CGFloat; let owner: String
                      let flatCenter: CGPoint; let flatLength: CGFloat; let flatWidth: CGFloat }
        var rooms: [Room] = []
        for (_, (pts, owner)) in shapes {
            let n = CGFloat(pts.count)
            let mx = pts.reduce(0) { $0 + $1.x } / n, my = pts.reduce(0) { $0 + $1.y } / n
            var sxx: CGFloat = 0, syy: CGFloat = 0, sxy: CGFloat = 0
            for p in pts { let dx = p.x - mx, dy = p.y - my; sxx += dx * dx; syy += dy * dy; sxy += dx * dy }
            var angle = 0.5 * atan2(2 * sxy, sxx - syy)
            // Keep writing upright: never more than a quarter turn either way, and level when nearly level.
            if angle > .pi / 2 { angle -= .pi } else if angle < -.pi / 2 { angle += .pi }
            if abs(angle) < 0.12 { angle = 0 }
            let ux = cos(angle), uy = sin(angle)
            var lo: CGFloat = .infinity, hi: CGFloat = -.infinity, vlo: CGFloat = .infinity, vhi: CGFloat = -.infinity
            for p in pts {
                let u = (p.x - mx) * ux + (p.y - my) * uy, v = -(p.x - mx) * uy + (p.y - my) * ux
                lo = min(lo, u); hi = max(hi, u); vlo = min(vlo, v); vhi = max(vhi, v)
            }
            let cu = (lo + hi) / 2, cv = (vlo + vhi) / 2
            let center = CGPoint(x: mx + cu * ux - cv * uy, y: my + cu * uy + cv * ux)
            guard view.bounds.insetBy(dx: -20, dy: -20).contains(center) else { continue }
            // The same lot measured level, for a name written straight across.
            let xs = pts.map(\.x), ys = pts.map(\.y)
            let flat = CGRect(x: xs.min()!, y: ys.min()!, width: xs.max()! - xs.min()!, height: ys.max()! - ys.min()!)
            rooms.append(Room(center: center, length: hi - lo, width: vhi - vlo, angle: angle, owner: owner,
                              flatCenter: CGPoint(x: flat.midX, y: flat.midY), flatLength: flat.width, flatWidth: flat.height))
        }
        // Big lots get their names first; a name that would cover one already placed is shortened or left off.
        rooms.sort { $0.length * $0.width > $1.length * $1.width }
        var taken: [CGRect] = []
        var named: [(CGPoint, String)] = []
        for room in rooms {
            guard room.length > 14, room.width > 9 else { continue }
            // Some lots come as several records, one on top of another: a lot whose middle is already named, or whose
            // owner is already named right beside it, is not named again.
            if named.contains(where: { hypot($0.0.x - room.center.x, $0.0.y - room.center.y) < 16 }) { continue }
            if named.contains(where: { $0.1 == room.owner && hypot($0.0.x - room.center.x, $0.0.y - room.center.y) < 60 }) { continue }
            let words = OwnerLabel.tidy(room.owner).split(separator: " ")
            let short = words.prefix(2).joined(separator: " ")
            let full = words.joined(separator: " "), letters = OwnerLabel.initials(room.owner)
            // Level writing is tried first. A name is only turned along the lot when the lot is clearly long and narrow
            // and the name will not fit level; initials are never turned.
            let slim = room.length > room.width * 1.6 && room.angle != 0
            var tries: [(String, CGFloat, Bool)] = [(full, 11, false), (full, 9, false)]
            if slim { tries += [(full, 11, true), (full, 9, true)] }
            tries.append((short, 9, false))
            if slim { tries.append((short, 9, true)) }
            tries += [(letters, 10, false), (letters, 8, false)]
            for (text, size, turned) in tries where !text.isEmpty {
                let measured = (text as NSString).size(withAttributes: [.font: UIFont.systemFont(ofSize: size, weight: .semibold)])
                let angle = turned ? room.angle : 0
                let center = turned ? room.center : room.flatCenter
                guard measured.width <= (turned ? room.length : room.flatLength) * 0.85,
                      measured.height <= (turned ? room.width : room.flatWidth) * 0.8 else { continue }
                // The space the text covers on screen, with a little air around it.
                let c = abs(cos(angle)), sn = abs(sin(angle))
                let w = measured.width * c + measured.height * sn, h = measured.width * sn + measured.height * c
                let spot = CGRect(x: center.x - w / 2 - 3, y: center.y - h / 2 - 2, width: w + 6, height: h + 4)
                if taken.contains(where: { $0.intersects(spot) }) { continue }
                taken.append(spot)
                named.append((room.center, room.owner))
                let mark = OwnerLabel()
                mark.coordinate = view.convert(center, toCoordinateFrom: view)
                mark.text = text
                mark.size = size
                mark.angle = angle
                mark.light = basemap == "imagery"
                made.append(mark)
                break
            }
        }
        return made
    }

    // Tells onMove where the map is now, so downloads start without waiting for the first pan.
    func reportPlace() {
        guard let view else { return }
        let b = view.visibleCoordinateBounds
        zoom = view.zoomLevel
        if let here { FireWatch.remember(here.coordinate) }
        // Remembered so the map opens where it was left.
        UserDefaults.standard.set([view.centerCoordinate.latitude, view.centerCoordinate.longitude, view.zoomLevel], forKey: "lastView")
        onMove?(b.sw.longitude, b.sw.latitude, b.ne.longitude, b.ne.latitude, view.zoomLevel)
    }

    func go(to place: CLLocationCoordinate2D) {
        view?.setCenter(place, zoomLevel: 14, animated: true)
    }

    private func line(_ coords: [CLLocationCoordinate2D], into id: String, bands: [Int] = []) {
        guard let style = view?.style, let source = style.source(withIdentifier: id) as? MLNShapeSource else { return }
        if id == "saved", coords.count > 1 {
            // A saved track is drawn in pieces, one per stretch of the same speed band; with no times it is one plain piece.
            var pieces: [MLNPolylineFeature] = []
            if bands.count == coords.count {
                var from = 0, now = bands[1]
                for i in 1..<coords.count {
                    let next = i < coords.count - 1 ? bands[i + 1] : -2
                    if next != now {
                        let piece = Array(coords[from...i])
                        let f = MLNPolylineFeature(coordinates: piece, count: UInt(piece.count))
                        f.attributes = ["band": now]
                        pieces.append(f)
                        from = i
                        now = next
                    }
                }
            } else {
                let f = MLNPolylineFeature(coordinates: coords, count: UInt(coords.count))
                f.attributes = ["band": -1]
                pieces = [f]
            }
            source.shape = MLNShapeCollectionFeature(shapes: pieces)
        } else {
            source.shape = coords.count > 1 ? MLNPolylineFeature(coordinates: coords, count: UInt(coords.count)) : nil
        }
        // A green dot where the track starts; a saved track also gets a red one where it ends.
        let point = { (c: CLLocationCoordinate2D?) -> MLNPointFeature? in
            guard let c, coords.count > 1 else { return nil }
            let f = MLNPointFeature()
            f.coordinate = c
            return f
        }
        (style.source(withIdentifier: id + "-start") as? MLNShapeSource)?.shape = point(coords.first)
        (style.source(withIdentifier: id + "-end") as? MLNShapeSource)?.shape = id == "saved" ? point(coords.last) : nil
    }

    func drawLive(_ coords: [CLLocationCoordinate2D]) { line(coords, into: "live") }
    func drawPlan(_ coords: [CLLocationCoordinate2D]) { line(coords, into: "plan") }

    @MainActor
    func findCamps() async {
        campNote = "Looking for campsites…"
        let result = await CampFinder.find(on: self)
        if let view { view.removeAnnotations(campPins) }
        campPins = result.pins
        view?.addAnnotations(campPins)
        campNote = result.note
    }

    func clearCamps() {
        view?.removeAnnotations(campPins)
        campPins = []
        campNote = ""
    }

    func showSaved(_ coords: [CLLocationCoordinate2D], bands: [Int] = []) {
        savedLine = coords
        line(coords, into: "saved", bands: bands)
        guard coords.count > 1 else { return }
        view?.setVisibleCoordinates(coords, count: UInt(coords.count), edgePadding: UIEdgeInsets(top: 90, left: 50, bottom: 210, right: 70), animated: true)
    }

    func showWaypoints(_ list: [Waypoint]) {
        guard let view else { return }
        view.removeAnnotations(pins)
        pins = list.map { pin in
            let mark = MLNPointAnnotation()
            mark.coordinate = pin.coordinate
            mark.title = pin.name
            mark.subtitle = String(format: "%.5f, %.5f", pin.lat, pin.lon)
            return mark
        }
        view.addAnnotations(pins)
    }
}

struct MapBox: UIViewRepresentable {
    @ObservedObject var model: MapModel
    @ObservedObject var store: Store

    func makeCoordinator() -> Coordinator { Coordinator(model: model, store: store) }

    func makeUIView(context: Context) -> MLNMapView {
        let style = Bundle.main.url(forResource: "style", withExtension: "json")
        let view = MLNMapView(frame: .zero, styleURL: style)
        view.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        view.delegate = context.coordinator
        view.maximumZoomLevel = 18
        // Opens where it was left; the first time, on the lower Colorado River desert until the phone reports where it is.
        if let last = UserDefaults.standard.array(forKey: "lastView") as? [Double], last.count == 3, UserDefaults.standard.string(forKey: "overlays") == nil {
            view.setCenter(CLLocationCoordinate2D(latitude: last[0], longitude: last[1]), zoomLevel: last[2], animated: false)
            context.coordinator.centered = true
        } else {
            view.setCenter(CLLocationCoordinate2D(latitude: 33.66, longitude: -114.23), zoomLevel: 9, animated: false)
        }
        // The first time, the welcome screen asks before the phone's location question comes up.
        view.showsUserLocation = UserDefaults.standard.bool(forKey: "welcomed")
        // The dot for where you are stays the familiar blue.
        view.tintColor = .systemBlue
        // A distance scale and the compass sit under the switches, clear of them.
        view.showsScale = true
        view.scaleBarPosition = .topLeft
        view.scaleBarMargins = CGPoint(x: 14, y: 62)
        view.compassViewPosition = .topLeft
        view.compassViewMargins = CGPoint(x: 12, y: 128)
        // The map's logo and credits button sit at the right, level with the "You are on" line just above the record bar.
        view.logoViewPosition = .bottomRight
        view.attributionButtonPosition = .bottomRight
        view.logoViewMargins = CGPoint(x: 46, y: 86)
        view.attributionButtonMargins = CGPoint(x: 14, y: 86)
        let press = UILongPressGestureRecognizer(target: context.coordinator, action: #selector(Coordinator.pressed(_:)))
        view.addGestureRecognizer(press)
        // A single tap picks a parcel. It waits for the map's own double-tap zoom to give up first.
        let tap = UITapGestureRecognizer(target: context.coordinator, action: #selector(Coordinator.tapped(_:)))
        for other in view.gestureRecognizers ?? [] {
            if let double = other as? UITapGestureRecognizer, double.numberOfTapsRequired == 2 { tap.require(toFail: double) }
        }
        tap.delegate = context.coordinator
        view.addGestureRecognizer(tap)
        model.view = view
        return view
    }

    func updateUIView(_ view: MLNMapView, context: Context) {}

    @MainActor
    final class Coordinator: NSObject, MLNMapViewDelegate, UIGestureRecognizerDelegate {
        let model: MapModel
        let store: Store
        var centered = false

        init(model: MapModel, store: Store) {
            self.model = model
            self.store = store
        }

        func mapView(_ mapView: MLNMapView, regionDidChangeAnimated animated: Bool) {
            model.reportPlace()
            Task { await model.checkFires(); await model.checkGauges() }
            model.showNearbyParcels()
            model.labelOwners()
        }

        // Owner names are plain text on the map, not pins: they cannot be tapped and have no bubble.
        func mapView(_ mapView: MLNMapView, viewFor annotation: MLNAnnotation) -> MLNAnnotationView? {
            if annotation is CampPin {
                let view = mapView.dequeueReusableAnnotationView(withIdentifier: "camp") ?? MLNAnnotationView(reuseIdentifier: "camp")
                view.frame = CGRect(x: 0, y: 0, width: 32, height: 32)
                view.subviews.forEach { $0.removeFromSuperview() }
                let dot = UIImageView(image: UIImage(systemName: "tent.circle.fill")?.withTintColor(UIColor(red: 0.18, green: 0.55, blue: 0.30, alpha: 1), renderingMode: .alwaysOriginal))
                dot.frame = view.bounds
                dot.backgroundColor = .white
                dot.layer.cornerRadius = 16
                dot.clipsToBounds = true
                view.addSubview(dot)
                return view
            }
            guard let mark = annotation as? OwnerLabel else { return nil }
            let view = MLNAnnotationView(reuseIdentifier: nil)
            let label = UILabel()
            label.text = mark.text
            label.font = .systemFont(ofSize: mark.size, weight: .semibold)
            label.textColor = mark.light ? .white : UIColor(red: 0.55, green: 0.22, blue: 0.0, alpha: 1)
            label.shadowColor = mark.light ? UIColor.black.withAlphaComponent(0.85) : UIColor.white.withAlphaComponent(0.9)
            label.shadowOffset = CGSize(width: 0, height: 1)
            label.sizeToFit()
            view.frame = label.bounds
            view.addSubview(label)
            view.transform = CGAffineTransform(rotationAngle: mark.angle)
            view.isEnabled = false
            view.isUserInteractionEnabled = false
            return view
        }

        // Each drawn frame says whether every tile on screen has arrived.
        func mapViewDidFinishRenderingFrame(_ mapView: MLNMapView, fullyRendered: Bool) {
            let wasLoading = model.isRawLoading
            model.setLoading(!fullyRendered)
            // Tiles that just arrived may hold parcels that were not on screen to name before.
            if wasLoading && fullyRendered { model.labelOwners() }
        }

        func mapView(_ mapView: MLNMapView, didFinishLoading style: MLNStyle) {
            model.loadParcels()
            addTrack(to: style, id: "saved", width: 4)
            addTrack(to: style, id: "live", width: 5)
            addTrack(to: style, id: "plan", width: 4)
            if let plan = style.layer(withIdentifier: "plan-line") as? MLNLineStyleLayer {
                plan.lineColor = NSExpression(forConstantValue: UIColor(red: 0.80, green: 0.36, blue: 0.13, alpha: 1))
                plan.lineDashPattern = NSExpression(forConstantValue: [2, 1])
            }
            // The tapped parcel's highlight, drawn over everything but the labels.
            let picked = MLNShapeSource(identifier: "picked", shape: nil, options: nil)
            style.addSource(picked)
            let glow = MLNFillStyleLayer(identifier: "picked-fill", source: picked)
            glow.fillColor = NSExpression(forConstantValue: UIColor.systemBlue)
            glow.fillOpacity = NSExpression(forConstantValue: 0.18)
            style.addLayer(glow)
            let edge = MLNLineStyleLayer(identifier: "picked-line", source: picked)
            edge.lineColor = NSExpression(forConstantValue: UIColor.systemBlue)
            edge.lineWidth = NSExpression(forConstantValue: 3)
            edge.lineJoin = NSExpression(forConstantValue: "round")
            style.addLayer(edge)
            model.apply()
            // The build machine starts the app with "-overlays a,b" to photograph layers; nobody else sets this.
            if let list = UserDefaults.standard.string(forKey: "overlays"), !list.isEmpty {
                model.pinnedOverlays = Set(list.split(separator: ",").map(String.init))
                model.resolveLayers()
                model.showTerrain = list.contains("dem")
            }
            model.applyOverlays()
            model.showWaypoints(store.waypoints)
        }

        // Your tracks are black dots on a white band, so they never look like a BLM road or trail.
        private func addTrack(to style: MLNStyle, id: String, width: Double) {
            let source = MLNShapeSource(identifier: id, shape: nil, options: nil)
            style.addSource(source)
            let halo = MLNLineStyleLayer(identifier: id + "-halo", source: source)
            halo.lineColor = NSExpression(forConstantValue: UIColor.white.withAlphaComponent(0.8))
            halo.lineWidth = NSExpression(forConstantValue: width + 4)
            halo.lineCap = NSExpression(forConstantValue: "round")
            halo.lineJoin = NSExpression(forConstantValue: "round")
            style.addLayer(halo)
            let dots = MLNLineStyleLayer(identifier: id + "-line", source: source)
            dots.lineColor = NSExpression(forConstantValue: UIColor.black)
            dots.lineWidth = NSExpression(forConstantValue: width)
            dots.lineCap = NSExpression(forConstantValue: "round")
            dots.lineJoin = NSExpression(forConstantValue: "round")
            dots.lineDashPattern = NSExpression(forConstantValue: [0.2, 1.8])
            if id == "saved" { dots.predicate = NSPredicate(format: "band == -1") }
            style.addLayer(dots)
            // A saved track with times is coloured by speed, one layer per band.
            if id == "saved" {
                for (band, color) in speedColors.enumerated() {
                    let piece = MLNLineStyleLayer(identifier: id + "-speed\(band)", source: source)
                    piece.predicate = NSPredicate(format: "band == %d", band)
                    piece.lineColor = NSExpression(forConstantValue: color)
                    piece.lineWidth = NSExpression(forConstantValue: width + 1)
                    piece.lineCap = NSExpression(forConstantValue: "round")
                    piece.lineJoin = NSExpression(forConstantValue: "round")
                    style.addLayer(piece)
                }
            }
            for (end, color) in [("start", UIColor(red: 0.13, green: 0.65, blue: 0.25, alpha: 1)), ("end", UIColor(red: 0.85, green: 0.15, blue: 0.12, alpha: 1))] {
                let spot = MLNShapeSource(identifier: id + "-" + end, shape: nil, options: nil)
                style.addSource(spot)
                let flag = MLNCircleStyleLayer(identifier: id + "-" + end + "-dot", source: spot)
                flag.circleColor = NSExpression(forConstantValue: color)
                flag.circleRadius = NSExpression(forConstantValue: 8)
                flag.circleStrokeColor = NSExpression(forConstantValue: UIColor.white)
                flag.circleStrokeWidth = NSExpression(forConstantValue: 3)
                style.addLayer(flag)
            }
        }

        // The first fix moves the map to the phone; after that the map stays where the person leaves it.
        func mapView(_ mapView: MLNMapView, didUpdate userLocation: MLNUserLocation?) {
            if let place = userLocation?.location, place.horizontalAccuracy >= 0 { model.whereAmI(place); model.checkWeather(place) }
            guard !centered, let place = userLocation?.location else { return }
            centered = true
            let asked = UserDefaults.standard.double(forKey: "startzoom")
            mapView.setCenter(place.coordinate, zoomLevel: asked > 0 ? asked : 13, animated: true)
        }

        func mapView(_ mapView: MLNMapView, annotationCanShowCallout annotation: MLNAnnotation) -> Bool { !(annotation is OwnerLabel) }

        func gestureRecognizer(_ gestureRecognizer: UIGestureRecognizer, shouldRecognizeSimultaneouslyWith other: UIGestureRecognizer) -> Bool { true }

        @objc func tapped(_ tap: UITapGestureRecognizer) {
            guard tap.state == .ended, let view = tap.view as? MLNMapView else { return }
            let point = tap.location(in: view)
            if let plan = model.planTap {
                UISelectionFeedbackGenerator().selectionChanged()
                plan(view.convert(point, toCoordinateFrom: view))
                return
            }
            // A finger is wider than a line or a dot, so those are looked for in a small box around the tap.
            let box = CGRect(x: point.x - 14, y: point.y - 14, width: 28, height: 28)
            let shown = Offline.looks.filter { model.offlineLayers.contains($0.0) && !model.offlineHidden.contains($0.0) }
            // Everything under the finger: the first is shown, and the card offers the rest.
            var hits: [ParcelInfo] = []
            var shapes: [[MLNShape]] = []
            if let fire = model.fire(at: point, box: box) { hits.append(fire); shapes.append([]) }
            if let gauge = model.gauge(in: box) { hits.append(gauge); shapes.append([]) }
            func layerHits(_ shape: String) {
                for (name, look) in shown.reversed() where look.shape == shape {
                    let ids: Set<String> = ["off-\(name)-" + (shape == "point" ? "dot" : shape == "line" ? "line" : "fill")]
                    let found = shape == "area" ? view.visibleFeatures(at: point, styleLayerIdentifiers: ids) : view.visibleFeatures(in: box, styleLayerIdentifiers: ids)
                    var seen = Set<String>()
                    for hit in found {
                        let id = hit.attribute(forKey: "name") as? String ?? ""
                        // One trail or area comes as many pieces; each name is listed once, and at most three from a layer.
                        guard seen.count < 3, seen.insert(id).inserted else { continue }
                        hits.append(ParcelInfo(id: id, owner: hit.attribute(forKey: "info") as? String ?? "", layer: name.hasPrefix("hike_") ? "Hiking trail" : look.title))
                        shapes.append(shape == "area" ? [hit as? MLNShape].compactMap { $0 } : [])
                    }
                }
            }
            // Places come before routes, routes before parcels, parcels before the big areas underneath.
            layerHits("point")
            layerHits("line")
            if model.showParcels {
                // Each county file is asked in turn, so the card knows which county the parcel is in.
                for area in model.shownAreas {
                    if let hit = view.visibleFeatures(at: point, styleLayerIdentifiers: ["parcels-\(area)-fill"]).first {
                        // A lot cut by a tile edge comes in pieces, so every piece on screen with this number is lit.
                        let id = hit.attribute(forKey: "id") as? String
                        let pieces = view.visibleFeatures(in: view.bounds, styleLayerIdentifiers: ["parcels-\(area)-fill"])
                            .filter { id != nil && !(id!.isEmpty) && $0.attribute(forKey: "id") as? String == id }
                        var seen = Set<String>()
                        let lit = (pieces.isEmpty ? [hit] : pieces).compactMap { piece -> MLNShape? in
                            // Stacked copies of one lot would pile the tint up, so each outline is kept once.
                            let key = "\(piece.coordinate.latitude),\(piece.coordinate.longitude)"
                            return seen.insert(key).inserted ? piece as? MLNShape : nil
                        }
                        var info = ParcelInfo(id: hit.attribute(forKey: "id") as? String ?? "", owner: Release.owner(hit.attribute(forKey: "owner") as? String ?? "", in: area), area: area)
                        info.acres = Self.acresText(lit)
                        hits.append(info)
                        shapes.append(lit)
                        break
                    }
                }
            }
            layerHits("area")
            let spot = view.convert(point, toCoordinateFrom: view)
            if !hits.isEmpty { model.present(Array(hits.prefix(9)), shapes: Array(shapes.prefix(9)), at: spot); return }
            // A tap on open ground closes a card that is showing; with none showing, it gives the spot's position and height.
            if model.picked != nil { withAnimation(.spring(response: 0.3)) { model.picked = nil }; model.highlight([]); return }
            model.present([ParcelInfo(id: "", owner: String(format: "%.5f, %.5f", spot.latitude, spot.longitude), layer: "This spot")], shapes: [[]], at: spot)
        }

        @objc func pressed(_ press: UILongPressGestureRecognizer) {
            guard press.state == .began, let view = press.view as? MLNMapView else { return }
            model.pendingPin = view.convert(press.location(in: view), toCoordinateFrom: view)
        }
    }
}
