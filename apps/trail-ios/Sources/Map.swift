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
}

enum Overlays {
    private static let blm = "https://gis.blm.gov/arcgis/rest/services/"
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
        Overlay(id: "plss", title: "Township and section grid", group: "Reference", tiles: draw(blm + "Cadastral/BLM_Natl_PLSS_CadNSDI", "1,2")),
        Overlay(id: "contours", title: "Contour lines", group: "Terrain", tiles: draw(usgs + "contours")),
        Overlay(id: "hillshade", title: "Hillshade", group: "Terrain", tiles: base + "USGSShadedReliefOnly/MapServer/tile/{z}/{y}/{x}", opacity: 0.5),
        Overlay(id: "water", title: "Washes, streams and springs", group: "Terrain", tiles: base + "USGSHydroCached/MapServer/tile/{z}/{y}/{x}"),
        Overlay(id: "oldtopo", title: "Historical topo maps", group: "Terrain", tiles: "https://utility.arcgis.com/usrsvcs/servers/88d12190e2494ce89374311800af4c4a/rest/services/USGS_Historical_Topographic_Maps/ImageServer/exportImage?bbox={bbox-epsg-3857}&bboxSR=3857&imageSR=3857&size=512,512&format=jpgpng&f=image"),
    ]

    static var groups: [String] {
        var seen: [String] = []
        for o in all where !seen.contains(o.group) { seen.append(o.group) }
        return seen
    }
}

// What a tap on a parcel shows.
struct ParcelInfo: Equatable {
    let id: String
    let owner: String
}

// What the buttons and sheets ask of the map. The map view itself is made in MapBox below.
@MainActor
final class MapModel: ObservableObject {
    weak var view: MLNMapView?
    @Published var basemap = "topo" { didSet { apply() } }
    @Published var showLand = true { didSet { apply() } }
    @Published var landOpacity = 0.45 { didSet { apply() } }
    @Published var showParcels = true { didSet { apply() } }
    @Published var parcelAreas: [String] = []
    @Published var picked: ParcelInfo?
    @Published var overlaysOn: Set<String> = [] { didSet { applyOverlays() } }
    @Published var pendingPin: CLLocationCoordinate2D?
    private var pins: [MLNPointAnnotation] = []

    func apply() {
        guard let style = view?.style else { return }
        style.layer(withIdentifier: "topo")?.isVisible = basemap == "topo"
        style.layer(withIdentifier: "imagery")?.isVisible = basemap == "imagery"
        if let land = style.layer(withIdentifier: "land") as? MLNRasterStyleLayer {
            land.isVisible = showLand
            land.rasterOpacity = NSExpression(forConstantValue: landOpacity)
        }
        for area in parcelAreas {
            style.layer(withIdentifier: "parcels-\(area)-fill")?.isVisible = showParcels
            style.layer(withIdentifier: "parcels-\(area)-line")?.isVisible = showParcels
        }
        if !showParcels { picked = nil }
    }

    // Adds a layer the first time it is switched on; after that it is only shown or hidden.
    func applyOverlays() {
        guard let style = view?.style else { return }
        for o in Overlays.all {
            let id = "ov-" + o.id
            if overlaysOn.contains(o.id), style.layer(withIdentifier: id) == nil {
                let source = MLNRasterTileSource(identifier: id, tileURLTemplates: [o.tiles], options: [.tileSize: 256])
                style.addSource(source)
                let layer = MLNRasterStyleLayer(identifier: id, source: source)
                layer.rasterOpacity = NSExpression(forConstantValue: o.opacity)
                if let land = style.layer(withIdentifier: "land") { style.insertLayer(layer, above: land) } else { style.addLayer(layer) }
            }
            style.layer(withIdentifier: id)?.isVisible = overlaysOn.contains(o.id)
        }
    }

    // Parcel files (.pmtiles, made by build.js) that were copied into this app's folder in the Files app.
    // Each one becomes an outline layer that appears once the map is zoomed in.
    func loadParcels() {
        guard let style = view?.style else { return }
        let docs = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        let files = ((try? FileManager.default.contentsOfDirectory(at: docs, includingPropertiesForKeys: nil)) ?? [])
            .filter { $0.pathExtension.lowercased() == "pmtiles" }
            .sorted { $0.lastPathComponent < $1.lastPathComponent }
        var areas: [String] = []
        for file in files {
            let area = file.deletingPathExtension().lastPathComponent
            let id = "parcels-" + area
            areas.append(area)
            if style.source(withIdentifier: id) != nil { continue }
            guard let url = URL(string: "pmtiles://" + file.absoluteString) else { continue }
            let source = MLNVectorTileSource(identifier: id, configurationURL: url)
            style.addSource(source)
            // A faint fill so a tap anywhere inside a parcel finds it.
            let fill = MLNFillStyleLayer(identifier: id + "-fill", source: source)
            fill.sourceLayerIdentifier = "parcels"
            fill.fillColor = NSExpression(forConstantValue: UIColor.orange)
            fill.fillOpacity = NSExpression(forConstantValue: 0.04)
            let line = MLNLineStyleLayer(identifier: id + "-line", source: source)
            line.sourceLayerIdentifier = "parcels"
            line.lineColor = NSExpression(forConstantValue: UIColor(red: 0.93, green: 0.42, blue: 0.0, alpha: 1))
            line.lineWidth = NSExpression(forConstantValue: 1.2)
            if let tracks = style.layer(withIdentifier: "saved-line") {
                style.insertLayer(fill, below: tracks)
                style.insertLayer(line, below: tracks)
            } else {
                style.addLayer(fill)
                style.addLayer(line)
            }
        }
        parcelAreas = areas
        apply()
    }

    func followMe() {
        view?.showsUserLocation = true
        view?.setUserTrackingMode(.follow, animated: true, completionHandler: nil)
    }

    func go(to place: CLLocationCoordinate2D) {
        view?.setCenter(place, zoomLevel: 14, animated: true)
    }

    private func line(_ coords: [CLLocationCoordinate2D], into id: String) {
        guard let source = view?.style?.source(withIdentifier: id) as? MLNShapeSource else { return }
        source.shape = coords.count > 1 ? MLNPolylineFeature(coordinates: coords, count: UInt(coords.count)) : nil
    }

    func drawLive(_ coords: [CLLocationCoordinate2D]) { line(coords, into: "live") }

    func showSaved(_ coords: [CLLocationCoordinate2D]) {
        line(coords, into: "saved")
        guard coords.count > 1 else { return }
        view?.setVisibleCoordinates(coords, count: UInt(coords.count), edgePadding: UIEdgeInsets(top: 90, left: 50, bottom: 150, right: 70), animated: true)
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
        // Opens on the lower Colorado River desert until the phone reports where it is.
        view.setCenter(CLLocationCoordinate2D(latitude: 33.66, longitude: -114.23), zoomLevel: 9, animated: false)
        view.showsUserLocation = true
        view.compassViewPosition = .topLeft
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
        private var centered = false

        init(model: MapModel, store: Store) {
            self.model = model
            self.store = store
        }

        func mapView(_ mapView: MLNMapView, didFinishLoading style: MLNStyle) {
            model.loadParcels()
            addLine(to: style, id: "saved", color: UIColor(red: 0.16, green: 0.36, blue: 0.85, alpha: 1), width: 4)
            addLine(to: style, id: "live", color: UIColor(red: 0.85, green: 0.16, blue: 0.12, alpha: 1), width: 5)
            model.apply()
            // The build machine starts the app with "-overlays a,b" to photograph layers; nobody else sets this.
            if let list = UserDefaults.standard.string(forKey: "overlays"), !list.isEmpty {
                model.overlaysOn = Set(list.split(separator: ",").map(String.init))
            }
            model.applyOverlays()
            model.showWaypoints(store.waypoints)
        }

        private func addLine(to style: MLNStyle, id: String, color: UIColor, width: Double) {
            let source = MLNShapeSource(identifier: id, shape: nil, options: nil)
            style.addSource(source)
            let layer = MLNLineStyleLayer(identifier: id + "-line", source: source)
            layer.lineColor = NSExpression(forConstantValue: color)
            layer.lineWidth = NSExpression(forConstantValue: width)
            layer.lineCap = NSExpression(forConstantValue: "round")
            layer.lineJoin = NSExpression(forConstantValue: "round")
            style.addLayer(layer)
        }

        // The first fix moves the map to the phone; after that the map stays where the person leaves it.
        func mapView(_ mapView: MLNMapView, didUpdate userLocation: MLNUserLocation?) {
            guard !centered, let place = userLocation?.location else { return }
            centered = true
            let asked = UserDefaults.standard.double(forKey: "startzoom")
            mapView.setCenter(place.coordinate, zoomLevel: asked > 0 ? asked : 13, animated: true)
        }

        func mapView(_ mapView: MLNMapView, annotationCanShowCallout annotation: MLNAnnotation) -> Bool { true }

        func gestureRecognizer(_ gestureRecognizer: UIGestureRecognizer, shouldRecognizeSimultaneouslyWith other: UIGestureRecognizer) -> Bool { true }

        @objc func tapped(_ tap: UITapGestureRecognizer) {
            guard tap.state == .ended, let view = tap.view as? MLNMapView, model.showParcels else { return }
            let layers = Set(model.parcelAreas.map { "parcels-\($0)-fill" })
            guard !layers.isEmpty else { return }
            if let hit = view.visibleFeatures(at: tap.location(in: view), styleLayerIdentifiers: layers).first {
                model.picked = ParcelInfo(id: hit.attribute(forKey: "id") as? String ?? "", owner: hit.attribute(forKey: "owner") as? String ?? "")
            } else {
                model.picked = nil
            }
        }

        @objc func pressed(_ press: UILongPressGestureRecognizer) {
            guard press.state == .began, let view = press.view as? MLNMapView else { return }
            model.pendingPin = view.convert(press.location(in: view), toCoordinateFrom: view)
        }
    }
}
