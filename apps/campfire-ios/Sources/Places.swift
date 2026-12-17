import SwiftUI
import MapKit
import CoreLocation

// The Map tab, matching the website's map: every listed place as a pin with its own icon, on/off buttons for each kind,
// route layers (BLM routes, off-road tracks, hiking trails), a satellite view, a list of places and "Where am I".

struct PinGroup: Identifiable {
    let id: String
    let name: String
    let kinds: [String]
    let symbol: String
    let color: UIColor
    var about = ""
}

let pinGroups: [PinGroup] = [
    PinGroup(id: "camp", name: "Camping", kinds: ["ltva", "free"], symbol: "tent.fill", color: UIColor(red: 15 / 255, green: 118 / 255, blue: 110 / 255, alpha: 1), about: "Long-term areas, free 14-day areas and campgrounds."),
    PinGroup(id: "water", name: "Dump and water", kinds: ["water"], symbol: "drop.fill", color: UIColor(red: 14 / 255, green: 116 / 255, blue: 144 / 255, alpha: 1), about: "Dump stations, water fills and trash."),
    PinGroup(id: "svc", name: "Services", kinds: ["svc"], symbol: "wrench.fill", color: UIColor(red: 37 / 255, green: 99 / 255, blue: 168 / 255, alpha: 1), about: "RV parks, motels, propane, fuel, repairs, laundry and more."),
    PinGroup(id: "food", name: "Food", kinds: ["food"], symbol: "fork.knife", color: UIColor(red: 194 / 255, green: 87 / 255, blue: 26 / 255, alpha: 1), about: "Places to eat."),
    PinGroup(id: "med", name: "Medical", kinds: ["med"], symbol: "cross.fill", color: UIColor(red: 179 / 255, green: 38 / 255, blue: 30 / 255, alpha: 1), about: "Clinics, hospitals, urgent care, pharmacies."),
    PinGroup(id: "see", name: "Sights and trips", kinds: ["see"], symbol: "binoculars.fill", color: UIColor(red: 109 / 255, green: 74 / 255, blue: 168 / 255, alpha: 1), about: "Sights, ghost towns, rockhounding spots and day trips.")]

// The picture on a pin. The site names an icon for each kind of place; this is the matching Apple symbol.
func pinSymbol(_ pin: Pin) -> String {
    let names: [String: String] = ["tent": "tent.fill", "gem": "diamond.fill", "tire": "circle.circle.fill", "drop": "drop.fill", "pump": "fuelpump.fill",
        "mail": "envelope.fill", "cart": "cart.fill", "fork": "fork.knife", "wrench": "wrench.fill", "cross": "cross.fill", "bus": "bus.fill",
        "heart": "heart.fill", "flame": "flame.fill", "spot": "binoculars.fill"]
    if let icon = pin.icon, let symbol = names[icon] { return symbol }
    return pin.kind == "see" ? "diamond.fill" : pinGroup(pin).symbol
}

func pinGroup(_ kind: String) -> PinGroup {
    pinGroups.first { $0.kinds.contains(kind) } ?? pinGroups[pinGroups.count - 1]
}

// The site files dump stations under services; on the map they have a switch of their own.
func pinGroup(_ pin: Pin) -> PinGroup { pinGroup(pin.list == "Dump and water" ? "water" : pin.kind) }

// One route layer: its button name, its colour, and the lines once they have loaded.
struct RouteLayer: Identifiable {
    let id: String
    let name: String
    let color: UIColor
    var about = ""
}

let routeLayers: [RouteLayer] = [
    RouteLayer(id: "blm", name: "BLM routes", color: UIColor(red: 232 / 255, green: 89 / 255, blue: 12 / 255, alpha: 1), about: "Roads and trails in BLM's own inventory: orange open to vehicles, pink vehicle trails, purple limited use."),
    RouteLayer(id: "off", name: "Off-road tracks", color: UIColor(red: 30 / 255, green: 64 / 255, blue: 175 / 255, alpha: 1), about: "Dirt two-tracks mapped by volunteers on OpenStreetMap. More of them than BLM lists, but nobody has checked they are legal."),
    RouteLayer(id: "hike", name: "Hiking trails", color: UIColor(red: 21 / 255, green: 128 / 255, blue: 61 / 255, alpha: 1), about: "Footpaths from OpenStreetMap.")]

// Line colours by overlay title. BLM routes are split three ways, the same as on the website.
let routeColors: [String: UIColor] = [
    "blm-road": UIColor(red: 232 / 255, green: 89 / 255, blue: 12 / 255, alpha: 1),
    "blm-trail": UIColor(red: 194 / 255, green: 24 / 255, blue: 91 / 255, alpha: 1),
    "blm-limited": UIColor(red: 112 / 255, green: 72 / 255, blue: 232 / 255, alpha: 1),
    "off": UIColor(red: 30 / 255, green: 64 / 255, blue: 175 / 255, alpha: 1),
    "hike": UIColor(red: 21 / 255, green: 128 / 255, blue: 61 / 255, alpha: 1)]

// Loads the route lines from the site the first time a route button is turned on, and keeps a copy on the phone.
@MainActor
final class TrailStore: ObservableObject {
    @Published var overlays: [String: [MKMultiPolyline]] = [:]   // by layer id
    @Published var counts: [String: Int] = [:]
    @Published var loading = false
    @Published var failed = false
    @Published var status = ""          // what is happening now, for the panel on the tracker

    private var cacheFile: URL {
        FileManager.default.urls(for: .cachesDirectory, in: .userDomainMask)[0].appendingPathComponent(Region.current.file("trails") + ".json")
    }

    // The copy saved on the phone is used for a week before a fresh one is fetched. Reading and unpacking happen off the main thread, so the screen never freezes.
    func load() async {
        if !overlays.isEmpty || loading { return }
        loading = true
        failed = false
        let file = cacheFile
        var data: Data?
        let attrs = try? FileManager.default.attributesOfItem(atPath: file.path)
        if let saved = attrs?[.modificationDate] as? Date, Date().timeIntervalSince(saved) < 7 * 86400 {
            status = "Opening saved routes…"
            data = await Task.detached { try? Data(contentsOf: file) }.value
        }
        if data == nil {
            status = "Downloading routes…"
            if let (fresh, response) = try? await URLSession.shared.data(from: Site.base.appendingPathComponent("trails.json")),
               (response as? HTTPURLResponse)?.statusCode == 200 {
                data = fresh
                try? fresh.write(to: file)
            } else {
                data = await Task.detached { try? Data(contentsOf: file) }.value
            }
        }
        if let data {
            status = "Drawing routes…"
            let built = await Task.detached(priority: .userInitiated) { TrailStore.build(data) }.value
            if let built {
                overlays = built.0
                counts = built.1
            } else {
                failed = true
            }
        } else {
            failed = true
        }
        status = ""
        loading = false
    }

    nonisolated static func build(_ data: Data) -> ([String: [MKMultiPolyline]], [String: Int])? {
        guard let json = (try? JSONSerialization.jsonObject(with: data)) as? [String: Any] else { return nil }
        var made: [String: [MKMultiPolyline]] = [:]
        var n: [String: Int] = [:]
        for key in ["off", "hike"] {
            var lines: [MKPolyline] = []
            for row in json[key] as? [[Any]] ?? [] where row.count > 1 {
                lines.append(TrailStore.line(row[1] as? String ?? ""))
            }
            let multi = MKMultiPolyline(lines)
            multi.title = key
            made[key] = [multi]
            n[key] = lines.count
        }
        // BLM: roads open to vehicles, vehicle trails, and limited use, each its own colour.
        let layerNames = json["blmLayers"] as? [String] ?? []
        var road: [MKPolyline] = [], trail: [MKPolyline] = [], limited: [MKPolyline] = []
        var seen = Set<String>()
        for row in json["blm"] as? [[Any]] ?? [] {
            guard row.count > 1, let enc = row[1] as? String, !seen.contains(enc) else { continue }
            seen.insert(enc)
            let line = TrailStore.line(enc)
            let layer = (row.count > 2 ? (row[2] as? NSNumber)?.intValue : nil).flatMap { $0 < layerNames.count ? layerNames[$0] : nil } ?? ""
            let use = row.count > 3 ? (row[3] as? String ?? "") : ""
            if use == "Limited" { limited.append(line) } else if layer.contains("Trails") { trail.append(line) } else { road.append(line) }
        }
        var blm: [MKMultiPolyline] = []
        for (title, lines) in [("blm-road", road), ("blm-trail", trail), ("blm-limited", limited)] where !lines.isEmpty {
            let multi = MKMultiPolyline(lines)
            multi.title = title
            blm.append(multi)
        }
        made["blm"] = blm
        n["blm"] = road.count + trail.count + limited.count
        return (made, n)
    }

    // The lines arrive packed in Google's encoded-polyline form; this unpacks one.
    nonisolated static func line(_ text: String) -> MKPolyline {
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
        return MKPolyline(coordinates: points, count: points.count)
    }
}

final class PlaceMark: NSObject, MKAnnotation {
    let pin: Pin
    let coordinate: CLLocationCoordinate2D
    var title: String? { pin.name }
    init(_ pin: Pin) {
        self.pin = pin
        self.coordinate = CLLocationCoordinate2D(latitude: pin.lat, longitude: pin.lon)
    }
}

// Remembers when a finger last moved the map.
final class TouchWatcher: NSObject, UIGestureRecognizerDelegate {
    var last = Date.distantPast
    @objc func moved() { last = Date() }
    func gestureRecognizer(_ gestureRecognizer: UIGestureRecognizer, shouldRecognizeSimultaneouslyWith other: UIGestureRecognizer) -> Bool { true }
}

// A spot the driver marked along a track.
final class TrackSpot: NSObject, MKAnnotation {
    let coordinate: CLLocationCoordinate2D
    let name: String
    let id: UUID
    let hasPhoto: Bool
    var title: String? { name }
    init(_ mark: TrackMark) {
        self.id = mark.id
        self.hasPhoto = mark.photo != nil
        self.coordinate = CLLocationCoordinate2D(latitude: mark.lat, longitude: mark.lon)
        self.name = mark.name
    }
}

// Where a recorded track starts and ends.
final class TrackEnd: NSObject, MKAnnotation {
    let coordinate: CLLocationCoordinate2D
    let start: Bool
    var title: String? { start ? "Start" : "End" }
    init(_ spot: CLLocationCoordinate2D, start: Bool) {
        self.coordinate = spot
        self.start = start
    }
}

// Apple's map, wrapped so it can draw thousands of route lines and icon pins.
struct CampMap: UIViewRepresentable {
    let pins: [Pin]
    let overlays: [MKMultiPolyline]
    let land: [MKOverlay]
    let landKey: String
    let satellite: Bool
    let focus: Pin?
    let focusCount: Int
    let locateCount: Int
    let onPick: (Pin) -> Void
    let onLocate: (CLLocationCoordinate2D?, Double) -> Void   // nil when the phone will not share its location
    var onHold: (CLLocationCoordinate2D) -> Void = { _ in }  // a long press on the map: whose land is this spot?
    var track: [CLLocationCoordinate2D] = []                 // the line being recorded or shown on the Off-Road Tracker tab
    var trackBands: [Int] = []                               // a speed band for each point of a saved track; empty draws the plain dotted line
    var fitTrack = false                                     // zoom the map to show the whole line
    var gauge = false                                        // keep the distance scale on the map all the time
    var marks: [TrackMark] = []                              // spots marked along the track
    var topo = false                                         // draw the USGS topo map (saved on the phone) instead of Apple's
    var follow = false                                       // keep the map centred on you (while recording)
    var others: [[CLLocationCoordinate2D]] = []              // every saved track, for the all-tracks view
    var onMark: (UUID) -> Void = { _ in }                    // a marked spot was tapped
    var mines: [Mine] = []                                   // old mines and prospects, when that layer is on
    var onMine: (Mine) -> Void = { _ in }
    var districts: [MKPolygon] = []                          // approximate mining district outlines
    var districtLabels: [DistrictLabel] = []
    var live: [MKOverlay] = []                               // public land everywhere, wilderness areas and wildfires, when switched on
    var liveKey = ""
    var onGround: (CLLocationCoordinate2D) -> Void = { _ in } // bare ground was tapped: say what that land is
    var onArea: (String, String) -> Void = { _, _ in }       // a wilderness area or wildfire was tapped: its kind and name
    var parcels: [MKMultiPolygon] = []                       // property lines near the middle of the map, when zoomed in
    var parcelKey = ""
    var onMove: (MKCoordinateRegion) -> Void = { _ in }      // the map came to rest somewhere new
    var focusSpan = 0.02                                     // how close to come in when the map is sent to a place
    var start: MKCoordinateRegion?                           // open here instead of the town (the build's own screenshots)

    func makeCoordinator() -> Coordinator { Coordinator(self) }

    func makeUIView(context: Context) -> MKMapView {
        let map = MKMapView()
        map.delegate = context.coordinator
        map.region = MKCoordinateRegion(center: Region.current.centre,
                                        span: MKCoordinateSpan(latitudeDelta: Region.current.span, longitudeDelta: Region.current.span))
        if let start { map.region = start }
        map.showsScale = !gauge
        map.showsCompass = true
        if gauge {
            let scale = MKScaleView(mapView: map)
            scale.scaleVisibility = .visible
            scale.legendAlignment = .leading
            scale.translatesAutoresizingMaskIntoConstraints = false
            map.addSubview(scale)
            NSLayoutConstraint.activate([
                scale.leadingAnchor.constraint(equalTo: map.safeAreaLayoutGuide.leadingAnchor, constant: 14),
                scale.topAnchor.constraint(equalTo: map.safeAreaLayoutGuide.topAnchor, constant: 10)])
        }
        map.addGestureRecognizer(UILongPressGestureRecognizer(target: context.coordinator, action: #selector(Coordinator.held(_:))))
        // A tap on a wilderness area or a wildfire names it. The tap still reaches pins and the map as usual.
        let tap = UITapGestureRecognizer(target: context.coordinator, action: #selector(Coordinator.tapped(_:)))
        tap.delegate = context.coordinator.touch
        tap.cancelsTouchesInView = false
        map.addGestureRecognizer(tap)
        // Notices a finger moving the map, so following you can wait a moment and then pick up again.
        for watcher in [UIPanGestureRecognizer(target: context.coordinator.touch, action: #selector(TouchWatcher.moved)),
                        UIPinchGestureRecognizer(target: context.coordinator.touch, action: #selector(TouchWatcher.moved))] as [UIGestureRecognizer] {
            watcher.delegate = context.coordinator.touch
            watcher.cancelsTouchesInView = false
            map.addGestureRecognizer(watcher)
        }
        return map
    }

    func updateUIView(_ map: MKMapView, context: Context) {
        let c = context.coordinator
        c.parent = self
        map.mapType = satellite ? .hybrid : .standard
        let pinKey = pins.map { $0.name }.joined(separator: "|")
        if pinKey != c.pinKey {
            c.pinKey = pinKey
            map.removeAnnotations(map.annotations.filter { $0 is PlaceMark })
            map.addAnnotations(pins.map { PlaceMark($0) })
        }
        if mines.count != c.mineCount || mines.first?.id != c.mineFirst {
            c.mineCount = mines.count
            c.mineFirst = mines.first?.id
            map.removeAnnotations(map.annotations.filter { $0 is MineSpot })
            map.addAnnotations(mines.map { MineSpot($0) })
        }
        let lineKey = landKey + "/" + overlays.map { $0.title ?? "" }.joined(separator: "|") + "/d\(districts.count)/" + liveKey
        if lineKey != c.lineKey {
            c.lineKey = lineKey
            map.removeOverlays(map.overlays)
            map.addOverlays(live, level: .aboveRoads)      // the live layers at the very bottom
            map.addOverlays(land, level: .aboveRoads)      // land underneath, route lines on top
            map.addOverlays(districts, level: .aboveRoads)
            map.removeAnnotations(map.annotations.filter { $0 is DistrictLabel })
            map.addAnnotations(districtLabels)
            map.addOverlays(overlays, level: .aboveRoads)
            c.trackLine = nil
            c.trackHalo = nil
            c.trackKey = ""
            c.tiles = nil
            c.otherLines = []
            c.othersKey = ""
            c.parcelShapes = []
            c.parcelKey = "-"
        }
        let parcelLook = parcelKey + (satellite ? "/s" : "/m")      // white lines on satellite, dark on the road map
        if parcelLook != c.parcelKey {
            // Only what changed is taken off or drawn: the tapped lot comes last, on top, and the lines already there stay put.
            // Switching to or from satellite changes their color, so then they are all drawn again.
            let recolor = parcelLook.suffix(2) != c.parcelKey.suffix(2)
            let before = recolor ? [] : c.parcelShapes
            c.parcelKey = parcelLook
            map.removeOverlays(c.parcelShapes.filter { old in recolor || !parcels.contains { $0 === old } })
            c.parcelShapes = parcels
            map.addOverlays(parcels.filter { new in !before.contains { $0 === new } }, level: .aboveRoads)
        }
        if topo, c.tiles == nil {
            let tiles = OfflineTiles(urlTemplate: nil)
            tiles.canReplaceMapContent = true
            tiles.maximumZ = 16
            c.tiles = tiles
            map.insertOverlay(tiles, at: 0, level: .aboveRoads)      // underneath the land and the route lines
        } else if !topo, let tiles = c.tiles {
            map.removeOverlay(tiles)
            c.tiles = nil
        }
        let markKey = marks.map { $0.id.uuidString }.joined()
        if markKey != c.markKey {
            c.markKey = markKey
            map.removeAnnotations(map.annotations.filter { $0 is TrackSpot })
            map.addAnnotations(marks.map { TrackSpot($0) })
        }
        let trackKey = "\(track.count)/\(track.first?.latitude ?? 0)/\(track.last?.longitude ?? 0)/\(trackBands.count)"
        if trackKey != c.trackKey {
            c.trackKey = trackKey
            map.removeOverlays(c.speedLines)
            c.speedLines = []
            if let old = c.trackLine { map.removeOverlay(old) }
            if let old = c.trackHalo { map.removeOverlay(old) }
            c.trackLine = nil
            c.trackHalo = nil
            map.removeAnnotations(map.annotations.filter { $0 is TrackEnd })
            if let first = track.first { map.addAnnotation(TrackEnd(first, start: true)) }
            if fitTrack, track.count > 1, let last = track.last { map.addAnnotation(TrackEnd(last, start: false)) }
            if track.count > 1 {
                let line = MKPolyline(coordinates: track, count: track.count)
                line.title = "mytrack"
                c.trackLine = line
                // White dots underneath, a little bigger, so the black dots show on dark satellite ground too.
                let halo = MKPolyline(coordinates: track, count: track.count)
                halo.title = "mytrackhalo"
                c.trackHalo = halo
                if trackBands.count == track.count {
                    // A saved track is drawn solid and coloured by speed, the same four bands as the website.
                    halo.title = "speedhalo"
                    map.addOverlay(halo, level: .aboveLabels)
                    c.trackLine = nil
                    var from = 0, now = trackBands[1]
                    for i in 1..<track.count {
                        let next = i < track.count - 1 ? trackBands[i + 1] : -1
                        if next != now {
                            let piece = Array(track[from...i])
                            let part = MKPolyline(coordinates: piece, count: piece.count)
                            part.title = "speed\(now)"
                            c.speedLines.append(part)
                            from = i
                            now = next
                        }
                    }
                    map.addOverlays(c.speedLines, level: .aboveLabels)
                } else {
                    map.addOverlay(halo, level: .aboveLabels)
                    map.addOverlay(line, level: .aboveLabels)
                }
                if fitTrack {
                    map.setVisibleMapRect(line.boundingMapRect, edgePadding: UIEdgeInsets(top: 60, left: 40, bottom: 120, right: 40), animated: true)
                }
            }
        }
        let othersKey = "\(others.count)/\(others.reduce(0) { $0 + $1.count })"
        if othersKey != c.othersKey {
            c.othersKey = othersKey
            map.removeOverlays(c.otherLines)
            c.otherLines = []
            var box = MKMapRect.null
            for coords in others where coords.count > 1 {
                let halo = MKPolyline(coordinates: coords, count: coords.count)
                halo.title = "mytrackhalo"
                let line = MKPolyline(coordinates: coords, count: coords.count)
                line.title = "mytrack"
                c.otherLines += [halo, line]
                box = box.union(line.boundingMapRect)
            }
            map.addOverlays(c.otherLines, level: .aboveLabels)
            if !box.isNull { map.setVisibleMapRect(box, edgePadding: UIEdgeInsets(top: 60, left: 40, bottom: 120, right: 40), animated: true) }
        }
        // While recording, the map keeps you in the middle. Moving it by hand is respected for 12 seconds, then it follows again.
        if follow, map.userTrackingMode == .none, Date().timeIntervalSince(c.touch.last) > 12 {
            map.setUserTrackingMode(.follow, animated: true)
        }
        if focusCount != c.focusCount, let pin = focus {
            c.focusCount = focusCount
            map.setRegion(MKCoordinateRegion(center: CLLocationCoordinate2D(latitude: pin.lat, longitude: pin.lon),
                                             span: MKCoordinateSpan(latitudeDelta: focusSpan, longitudeDelta: focusSpan)), animated: true)
        }
        if locateCount != c.locateCount {
            c.locateCount = locateCount
            c.locator.requestWhenInUseAuthorization()
            map.showsUserLocation = true
            map.setUserTrackingMode(.follow, animated: true)
            let status = c.locator.authorizationStatus
            let report = onLocate
            if status == .denied || status == .restricted {
                DispatchQueue.main.async { report(nil, 0) }
            } else if let here = map.userLocation.location {
                DispatchQueue.main.async { report(here.coordinate, here.horizontalAccuracy) }
            } else {
                c.waiting = true
            }
        }
    }

    final class Coordinator: NSObject, MKMapViewDelegate {
        var parent: CampMap
        var pinKey = "", lineKey = ""
        var focusCount = 0, locateCount = 0
        var mineCount = 0
        var mineFirst: String?
        var waiting = false          // asked "where am I" and no position has come back yet
        var trackLine: MKPolyline?
        var trackHalo: MKPolyline?
        var markKey = ""
        var tiles: MKTileOverlay?
        var otherLines: [MKPolyline] = []
        var speedLines: [MKPolyline] = []
        var parcelShapes: [MKMultiPolygon] = []
        var parcelKey = "-"
        var othersKey = "0/0"
        let touch = TouchWatcher()
        var trackKey = "-"
        let locator = CLLocationManager()

        init(_ parent: CampMap) { self.parent = parent }

        @objc func tapped(_ tap: UITapGestureRecognizer) {
            guard tap.state == .ended, let map = tap.view as? MKMapView else { return }
            let at = tap.location(in: map)
            var under: UIView? = map.hitTest(at, with: nil)
            while let view = under { if view is MKAnnotationView { return }; under = view.superview }     // a pin was tapped, not the ground
            let point = MKMapPoint(map.convert(at, toCoordinateFrom: map))
            // Fires first: one burning inside a wilderness area is the more urgent name.
            for kind in ["fire", "wild"] {
                for case let shape as MKPolygon in map.overlays where shape.title == kind && shape.boundingMapRect.contains(point) {
                    let outline = MKPolygonRenderer(polygon: shape)
                    if outline.path?.contains(outline.point(for: point)) == true { parent.onArea(kind, shape.subtitle ?? ""); return }
                }
            }
            parent.onGround(point.coordinate)
        }

        func mapView(_ mapView: MKMapView, regionDidChangeAnimated animated: Bool) {
            let region = mapView.region, report = parent.onMove
            DispatchQueue.main.async { report(region) }
        }

        @objc func held(_ press: UILongPressGestureRecognizer) {
            guard press.state == .began, let map = press.view as? MKMapView else { return }
            parent.onHold(map.convert(press.location(in: map), toCoordinateFrom: map))
        }

        func mapView(_ mapView: MKMapView, didUpdate userLocation: MKUserLocation) {
            guard waiting, let here = userLocation.location else { return }
            waiting = false
            parent.onLocate(here.coordinate, here.horizontalAccuracy)
        }

        func mapView(_ mapView: MKMapView, didFailToLocateUserWithError error: Error) {
            guard waiting else { return }
            waiting = false
            parent.onLocate(nil, 0)
        }

        func mapView(_ mapView: MKMapView, viewFor annotation: MKAnnotation) -> MKAnnotationView? {
            if let spot = annotation as? TrackSpot {
                let view = mapView.dequeueReusableAnnotationView(withIdentifier: "trackspot") as? MKMarkerAnnotationView
                    ?? MKMarkerAnnotationView(annotation: spot, reuseIdentifier: "trackspot")
                view.annotation = spot
                view.markerTintColor = .systemPurple
                view.glyphImage = UIImage(systemName: spot.hasPhoto ? "camera.fill" : "mappin")
                view.displayPriority = .required
                view.titleVisibility = .visible
                return view
            }
            if let end = annotation as? TrackEnd {
                let view = mapView.dequeueReusableAnnotationView(withIdentifier: "trackend") as? MKMarkerAnnotationView
                    ?? MKMarkerAnnotationView(annotation: end, reuseIdentifier: "trackend")
                view.annotation = end
                view.markerTintColor = end.start ? UIColor.systemGreen : UIColor(red: 0.86, green: 0.15, blue: 0.15, alpha: 1)
                view.glyphImage = UIImage(systemName: end.start ? "flag.fill" : "flag.checkered")
                view.displayPriority = .required
                return view
            }
            if let label = annotation as? DistrictLabel {
                let view = mapView.dequeueReusableAnnotationView(withIdentifier: "district") as? MKMarkerAnnotationView
                    ?? MKMarkerAnnotationView(annotation: label, reuseIdentifier: "district")
                view.annotation = label
                view.markerTintColor = mineColor.withAlphaComponent(0.85)
                view.glyphImage = UIImage(systemName: "square.dashed")
                view.titleVisibility = .visible
                view.subtitleVisibility = .hidden
                view.displayPriority = .defaultHigh
                view.canShowCallout = true
                return view
            }
            if let spot = annotation as? MineSpot {
                let view = mapView.dequeueReusableAnnotationView(withIdentifier: "mine") as? MKMarkerAnnotationView
                    ?? MKMarkerAnnotationView(annotation: spot, reuseIdentifier: "mine")
                view.annotation = spot
                view.markerTintColor = mineColor
                view.glyphImage = UIImage(systemName: "hammer.fill")
                view.clusteringIdentifier = "mines"       // hundreds of them: they gather into counts until you zoom in
                view.displayPriority = .defaultLow
                view.titleVisibility = .adaptive
                return view
            }
            if let cluster = annotation as? MKClusterAnnotation {
                let view = mapView.dequeueReusableAnnotationView(withIdentifier: "minecluster") as? MKMarkerAnnotationView
                    ?? MKMarkerAnnotationView(annotation: cluster, reuseIdentifier: "minecluster")
                view.annotation = cluster
                view.markerTintColor = mineColor
                view.glyphText = "\(cluster.memberAnnotations.count)"
                view.displayPriority = .defaultLow
                return view
            }
            guard let mark = annotation as? PlaceMark else { return nil }
            let view = mapView.dequeueReusableAnnotationView(withIdentifier: "place") as? MKMarkerAnnotationView
                ?? MKMarkerAnnotationView(annotation: mark, reuseIdentifier: "place")
            view.annotation = mark
            let group = pinGroup(mark.pin)
            view.markerTintColor = group.color
            view.glyphImage = UIImage(systemName: pinSymbol(mark.pin))
            view.displayPriority = mark.pin.area.isEmpty ? .defaultHigh : .required
            view.titleVisibility = .adaptive
            return view
        }

        func mapView(_ mapView: MKMapView, didSelect view: MKAnnotationView) {
            if let mark = view.annotation as? PlaceMark { parent.onPick(mark.pin) }
            if let spot = view.annotation as? MineSpot { parent.onMine(spot.mine); mapView.deselectAnnotation(spot, animated: false) }
            if let cluster = view.annotation as? MKClusterAnnotation {
                mapView.deselectAnnotation(cluster, animated: false)
                mapView.showAnnotations(cluster.memberAnnotations, animated: true)
            }
            if let spot = view.annotation as? TrackSpot { parent.onMark(spot.id); mapView.deselectAnnotation(spot, animated: false) }
        }

        func mapView(_ mapView: MKMapView, rendererFor overlay: MKOverlay) -> MKOverlayRenderer {
            if let tiles = overlay as? MKTileOverlay {
                let r = MKTileOverlayRenderer(tileOverlay: tiles)
                if tiles is NationalLand { r.alpha = 0.45 }
                return r
            }
            if let shape = overlay as? MKPolygon, shape.title == "wild" || shape.title == "fire" {
                let color = shape.title == "fire" ? fireColor : wildColor
                let r = MKPolygonRenderer(polygon: shape)
                r.fillColor = color.withAlphaComponent(0.24)
                r.strokeColor = color
                r.lineWidth = 2
                if shape.title == "wild" { r.lineDashPattern = [6, 4] }
                return r
            }
            if let many = overlay as? MKMultiPolygon {
                let r = MKMultiPolygonRenderer(multiPolygon: many)
                if many.title == "parcel" {
                    let dark = parent.satellite || mapView.traitCollection.userInterfaceStyle == .dark
                    r.strokeColor = dark ? .white : UIColor(white: 0.1, alpha: 1)
                    r.lineWidth = 1.2
                } else if many.title == "parcelpick" {
                    r.strokeColor = UIColor(red: 25 / 255, green: 113 / 255, blue: 194 / 255, alpha: 1)
                    r.fillColor = r.strokeColor?.withAlphaComponent(0.2)
                    r.lineWidth = 3.5
                } else if let layer = landLayers.first(where: { $0.id == many.title }) {
                    r.fillColor = layer.color.withAlphaComponent(layer.fill)
                    r.strokeColor = layer.color
                    r.lineWidth = 1.5
                }
                return r
            }
            if let shape = overlay as? MKPolygon, shape.title == "district" {
                let r = MKPolygonRenderer(polygon: shape)
                r.fillColor = mineColor.withAlphaComponent(0.08)
                r.strokeColor = mineColor
                r.lineWidth = 2
                r.lineDashPattern = [3, 5]
                return r
            }
            if let shape = overlay as? MKPolygon, let layer = landLayers.first(where: { $0.id == shape.title }) {
                let r = MKPolygonRenderer(polygon: shape)
                r.fillColor = layer.color.withAlphaComponent(layer.fill)
                r.strokeColor = layer.color
                r.lineWidth = layer.id == "blm" ? 1 : 2
                if layer.dashed { r.lineDashPattern = [6, 5] }
                if shape.subtitle == "edge" { r.fillColor = nil }        // a boundary line; its color is a shape of its own
                if shape.subtitle == "fill" { r.strokeColor = nil; r.lineWidth = 0 }
                return r
            }
            if let line = overlay as? MKPolyline, let title = line.title, title.hasPrefix("speed") {
                let r = MKPolylineRenderer(polyline: line)
                let band = Int(title.dropFirst(5)) ?? -1
                r.strokeColor = band < 0 ? .white : speedColors[min(band, speedColors.count - 1)]
                r.lineWidth = band < 0 ? 8 : 5
                r.lineCap = .round
                r.lineJoin = .round
                return r
            }
            if let line = overlay as? MKPolyline, line.title == "mytrack" || line.title == "mytrackhalo" {
                // Black dots ringed in white: no route layer uses black, so your track cannot be mistaken for one.
                let halo = line.title == "mytrackhalo"
                let r = MKPolylineRenderer(polyline: line)
                r.strokeColor = halo ? .white : .black
                r.lineWidth = halo ? 7 : 4
                r.lineDashPattern = [0, 9]      // round dots, so your track never looks like a road
                r.lineCap = .round
                r.lineJoin = .round
                return r
            }
            if let line = overlay as? MKPolyline, let layer = landLayers.first(where: { $0.id == line.title }) {
                let r = MKPolylineRenderer(polyline: line)
                r.strokeColor = layer.color
                r.lineWidth = 2.5
                r.lineDashPattern = [8, 6]
                return r
            }
            guard let multi = overlay as? MKMultiPolyline else { return MKOverlayRenderer(overlay: overlay) }
            let r = MKMultiPolylineRenderer(multiPolyline: multi)
            r.strokeColor = routeColors[multi.title ?? ""] ?? .brown
            // Hiking trails are short, so they are drawn thick. Off-road tracks are dotted, as on the website.
            r.lineWidth = multi.title == "hike" ? 4 : 1.6
            if multi.title == "off" { r.lineDashPattern = [2, 5]; r.lineCap = .round; r.lineWidth = 2 }
            return r
        }
    }
}

struct PlacesView: View {
    @EnvironmentObject private var guide: GuideStore
    @StateObject private var trails = TrailStore()
    @State private var picked: Pin?
    @State private var on: Set<String> = LayerMemory.load("layPlaces", ["camp", "water"])   // place kinds showing
    @State private var routes: Set<String> = LayerMemory.load("layRoutes", [])     // route layers showing
    @AppStorage("layMines") private var minesOn = false
    @AppStorage("layDistricts") private var districtsOn = false
    @StateObject private var mineStore = MineStore()
    @State private var mine: Mine?
    @State private var satellite = false
    @State private var listing = false
    @State private var focus: Pin?
    @State private var focusCount = 0
    @State private var locateCount = 0
    @StateObject private var landStore = LandStore()
    @State private var landOn: Set<String> = LayerMemory.load("layLand", ["blm", "free", "ltva", "trust", "crit"])   // land layers showing; BLM land from the start
    @State private var layering = false
    @State private var landAnswer: LandAnswer?
    @State private var finding = false
    @State private var heldSpot = false      // the answer showing is for a spot the camper pressed, not for where they are
    @AppStorage("layHint") private var hintSeen = false
    @AppStorage("layNational") private var nationalOn = true
    @AppStorage("layWild") private var wildOn = false
    @AppStorage("layFire") private var fireOn = false
    @StateObject private var liveStore = LiveStore()
    @AppStorage("layParcels") private var parcelsOn = true      // they draw only when zoomed in close
    @StateObject private var parcelStore = ParcelStore()
    @State private var parcel: Parcel?
    @StateObject private var book = AddressBook()
    @State private var searching = false
    @State private var focusSpan = 0.02
    // The build's own screenshots: property lines in town, and a close look at land far from it.
    private static let demo = ["-demo-mapparcels", "-demo-mapfar", "-demo-mapfind"].first { ProcessInfo.processInfo.arguments.contains($0) }
    private static let demoSpot: CLLocationCoordinate2D? = demo.map { $0 == "-demo-mapfar" ? CLLocationCoordinate2D(latitude: 35.25, longitude: -114.25) : CLLocationCoordinate2D(latitude: 33.66799, longitude: -114.21582) }

    private var parcelsShown: [MKMultiPolygon] { parcelStore.shown + (parcel.map { [$0.overlay("parcelpick")] } ?? []) }

    private var liveShown: [MKOverlay] {
        (nationalOn ? [liveStore.national(landKey, landStore.cuts.filter { landOn.contains($0.id) })] : []) + (wildOn ? liveStore.wild : []) + (fireOn ? liveStore.fires : [])
    }
    private var liveKey: String { "\(nationalOn)/\(wildOn ? liveStore.wild.count : -1)/\(fireOn ? liveStore.fires.count : -1)" }

    private var landShown: [MKOverlay] {
        landLayers.filter { landOn.contains($0.id) }.flatMap { landStore.overlays[$0.id] ?? [] }
    }
    private var landKey: String {
        landLayers.filter { landOn.contains($0.id) && landStore.overlays[$0.id] != nil }.map { "\($0.id)\(landStore.overlays[$0.id]?.count ?? 0)" }.joined(separator: ",")
    }
    private var layerCount: Int { landOn.count + on.count + routes.count + (minesOn ? 1 : 0) + (districtsOn ? 1 : 0) + (nationalOn ? 1 : 0) + (wildOn ? 1 : 0) + (fireOn ? 1 : 0) + (parcelsOn && ParcelStore.covered ? 1 : 0) }

    private var pins: [Pin] {
        (guide.data?.pins ?? []).filter { on.contains(pinGroup($0).id) }
    }

    private var lines: [MKMultiPolyline] {
        routeLayers.filter { routes.contains($0.id) }.flatMap { trails.overlays[$0.id] ?? [] }
    }

    var body: some View {
        NavigationStack {
            CampMap(pins: pins, overlays: lines, land: landShown, landKey: landKey, satellite: satellite, focus: focus, focusCount: focusCount, locateCount: locateCount,
                    onPick: { pin in parcel = nil; picked = pin },
                    onLocate: { here, accuracy in
                        finding = false
                        if let here, landStore.beyond(here) {
                            // Far from town: ask the national record whose land it is.
                            landAnswer = LandAnswer(onBLM: nil, words: "Checking whose land this is…")
                            Task {
                                guard let found = await LandOwner.at(here) else {
                                    landAnswer = LandAnswer(onBLM: nil, words: "You are outside the area saved in this app, and the owner lookup did not answer. Check your signal.")
                                    return
                                }
                                landAnswer = LandAnswer(onBLM: found.onBLM, words: (found.onBLM == true ? "Yes. " : "No. You are not on BLM land. ") + found.words)
                            }
                        } else if let here { landAnswer = landStore.answer(here, accuracy: accuracy) }
                        else { landAnswer = LandAnswer(onBLM: nil, words: "Your phone did not share its location. Allow location for Campfire in Settings, then tap again.") }
                    },
                    onHold: { spot in
                        finding = false
                        heldSpot = true
                        landAnswer = LandAnswer(onBLM: nil, words: "Checking whose land this is…")
                        Task {
                            let found = await LandOwner.at(spot)
                            landAnswer = found ?? landStore.answer(spot, accuracy: 0)
                        }
                    },
                    mines: minesOn ? mineStore.mines : [], onMine: { mine = $0 },
                    districts: districtsOn ? mineStore.districts : [], districtLabels: districtsOn ? mineStore.labels : [],
                    live: liveShown, liveKey: liveKey,
                    onGround: { spot in
                        // A tap on the land says what it is: the named area from the app's own boundaries, or else the
                        // owner from the national land map.
                        finding = false
                        heldSpot = true
                        parcel = parcelStore.at(spot)
                        if parcel != nil { picked = nil }
                        if let known = landStore.describe(spot) { landAnswer = LandAnswer(onBLM: nil, words: known); return }
                        landAnswer = LandAnswer(onBLM: nil, words: "Checking whose land this is…")
                        Task {
                            let found = await LandOwner.at(spot)
                            landAnswer = LandAnswer(onBLM: nil, words: found?.words ?? "Not public land as far as this map knows. It is likely private or state land.")
                        }
                    },
                    onArea: { kind, name in
                        finding = false
                        heldSpot = true
                        landAnswer = LandAnswer(onBLM: nil, words: kind == "fire"
                            ? (name.isEmpty ? "A wildfire" : name + " fire") + ", burning now. The outline can lag the fire. Follow evacuation orders and road closures, not this map."
                            : (name.isEmpty ? "A BLM wilderness area" : name) + ". BLM wilderness: no vehicles, bikes or drones inside. Walking in and backpack camping are allowed.")
                    },
                    parcels: parcelsShown, parcelKey: parcelStore.key + "/" + (parcel?.id ?? ""),
                    onMove: { parcelStore.moved($0) },
                    focusSpan: focusSpan,
                    start: PlacesView.demoSpot.map { MKCoordinateRegion(center: $0, span: MKCoordinateSpan(latitudeDelta: 0.008, longitudeDelta: 0.008)) })
            .task {
                if PlacesView.demo == "-demo-mapparcels" { parcelsOn = true }
                if PlacesView.demo == "-demo-mapfind" { searching = true }
                parcelStore.turn(parcelsOn && ParcelStore.covered)
                await landStore.load()
                if PlacesView.demo == "-demo-mapparcels", let spot = PlacesView.demoSpot {
                    try? await Task.sleep(nanoseconds: 5_000_000_000)
                    parcel = parcelStore.at(spot)
                }
                if !routes.isEmpty { await trails.load() }      // layers left on last time
                if minesOn || districtsOn { await mineStore.load() }
                if wildOn { await liveStore.loadWild() }
                if fireOn { await liveStore.loadFires() }
            }
            .onChange(of: parcelsOn) { on in parcelStore.turn(on && ParcelStore.covered); if !on { parcel = nil } }
            .onChange(of: wildOn) { on in if on { Task { await liveStore.loadWild() } } }
            .onChange(of: fireOn) { on in if on { Task { await liveStore.loadFires() } } }
            .onChange(of: minesOn) { on in if on { Task { await mineStore.load() } } }
            .onChange(of: districtsOn) { on in if on { Task { await mineStore.load() } } }
            .onChange(of: landOn) { LayerMemory.save("layLand", $0) }
            .onChange(of: on) { LayerMemory.save("layPlaces", $0) }
            .onChange(of: routes) { LayerMemory.save("layRoutes", $0) }
            .sheet(item: $mine) { MineSheet(mine: $0) }
            .onAppear { askIfSent() }
            .onReceive(NotificationCenter.default.publisher(for: LandAsk.note)) { _ in askIfSent() }
            .ignoresSafeArea(edges: .bottom)
            .overlay(alignment: .top) {
                VStack(spacing: 0) {
                    VStack(spacing: 8) {
                        Button {
                            finding = true
                            heldSpot = false
                            landAnswer = nil
                            locateCount += 1
                        } label: {
                            HStack(spacing: 14) {
                                LandArt()
                                VStack(alignment: .leading, spacing: 2) {
                                    Text("Am I on BLM land?").font(.title3.weight(.bold))
                                    Text("Tap to see whose land you are standing on").font(.caption.weight(.semibold)).opacity(0.9)
                                }
                            }
                            .frame(maxWidth: .infinity).padding(.vertical, 12)
                        }
                        .background(Theme.primary).foregroundColor(.white).cornerRadius(16)
                        .shadow(color: Theme.primary.opacity(0.35), radius: 6, y: 3)
                    }
                    .padding(.horizontal, 12)
                    .padding(.vertical, 8)
                    .frame(maxWidth: .infinity)
                    .background(Theme.page)
                    if finding {
                        Text("Finding where you are…").font(.footnote).padding(.horizontal, 12).padding(.bottom, 8)
                            .frame(maxWidth: .infinity, alignment: .leading).background(Theme.page)
                    } else if let a = landAnswer {
                        HStack(alignment: .top, spacing: 8) {
                            VStack(alignment: .leading, spacing: 3) {
                                Text(a.words).font(.subheadline.weight(.semibold))
                                Text(heldSpot ? "The spot you tapped. Edges are approximate; signs and fences on the ground decide." : "You are the blue dot. Edges are approximate; signs and fences on the ground decide. Press and hold anywhere on the map to check another spot.").font(.caption).foregroundColor(.secondary)
                            }
                            Spacer(minLength: 0)
                            Button { landAnswer = nil } label: { Image(systemName: "xmark.circle.fill").foregroundColor(.secondary) }
                                .accessibilityLabel("Close")
                        }
                        .padding(10)
                        .background(a.onBLM == true ? Theme.soft : Color(.systemBackground))
                        .overlay(Rectangle().fill(a.onBLM == false ? Theme.accent : Theme.primary).frame(width: 5), alignment: .leading)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    } else if !hintSeen {
                        Text("Yellow is BLM land. Tap the layers button on the right for trails, town limits, the reservation and more.")
                            .font(.caption).foregroundColor(.secondary).padding(.horizontal, 12).padding(.bottom, 6)
                            .frame(maxWidth: .infinity, alignment: .leading).background(Theme.page)
                    }
                    if parcelsOn && ParcelStore.covered && parcelStore.failed && !parcelStore.tooFar {
                        Text("The property lines did not load. Check your signal.")
                            .font(.caption.weight(.semibold)).padding(6).frame(maxWidth: .infinity).background(Theme.page)
                    }
                    if trails.failed {
                        Text("The routes did not load. Check your signal.").font(.caption).padding(6).frame(maxWidth: .infinity).background(Theme.page)
                    } else if !routes.isEmpty {
                        Text("A line on the map does not mean a route is open, legal for your vehicle or passable.")
                            .font(.caption2).foregroundColor(.secondary).padding(.horizontal, 12).padding(.bottom, 6)
                            .frame(maxWidth: .infinity, alignment: .leading).background(Theme.page)
                    }
                }
            }
            .overlay(alignment: .bottomTrailing) {
                if picked == nil && parcel == nil {
                    VStack(spacing: 10) {
                        roundButton("magnifyingglass", "Find an address or place") { searching = true }
                        // Layers: a round button like the two under it, with the number of layers showing as a badge.
                        roundButton("square.3.layers.3d", "Map layers, \(layerCount) on") { hintSeen = true; layering = true }
                            .overlay(alignment: .topTrailing) {
                                Text("\(layerCount)").font(.caption2.weight(.bold)).foregroundColor(.white)
                                    .padding(.horizontal, 5).frame(minWidth: 20, minHeight: 20)
                                    .background(Theme.accent).clipShape(Capsule()).offset(x: 4, y: -4)
                                    .accessibilityHidden(true)
                            }
                        roundButton(satellite ? "map" : "globe.americas.fill", satellite ? "Show the road map" : "Show satellite") { satellite.toggle() }
                        roundButton("list.bullet", "List of places") { listing = true }
                    }
                    .padding(.trailing, 14)
                    .padding(.bottom, 24)
                }
            }
            .safeAreaInset(edge: .bottom) {
                if let lot = parcel {
                    ParcelCard(parcel: lot) { parcel = nil }
                } else if let pin = picked {
                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            VStack(alignment: .leading, spacing: 2) {
                                Text(pin.name).font(.headline)
                                Text(pin.list ?? pinGroup(pin).name).font(.subheadline).foregroundColor(.secondary)
                            }
                            Spacer()
                            Button {
                                picked = nil
                            } label: {
                                Image(systemName: "xmark.circle.fill").font(.title2).foregroundColor(.secondary)
                            }
                            .accessibilityLabel("Close")
                        }
                        if let t = pin.text, !t.isEmpty {
                            Text(CampWords.linked(t)).font(.subheadline).lineLimit(4)
                        }
                        Button {
                            let item = MKMapItem(placemark: MKPlacemark(coordinate: CLLocationCoordinate2D(latitude: pin.lat, longitude: pin.lon)))
                            item.name = pin.name
                            item.openInMaps(launchOptions: [MKLaunchOptionsDirectionsModeKey: MKLaunchOptionsDirectionsModeDriving])
                        } label: {
                            Label("Directions", systemImage: "arrow.triangle.turn.up.right.diamond.fill").labelStyle(CenteredLabel()).frame(maxWidth: .infinity)
                        }
                        .buttonStyle(.borderedProminent)
                    }
                    .padding()
                    .background(.regularMaterial)
                    .cornerRadius(16)
                    .padding()
                }
            }
            .sheet(isPresented: $listing) { placeList }
            .sheet(isPresented: $searching) { FindSheet(book: book, pins: guide.data?.pins ?? [], go: { travel($0) }, text: PlacesView.demo == "-demo-mapfind" ? "575 w main" : "") }
            .fullScreenCover(isPresented: $layering) {
                LayersScreen(landOn: $landOn, placesOn: $on, routesOn: $routes, minesOn: $minesOn, districtsOn: $districtsOn,
                             landHave: Set(landStore.overlays.keys), routeNote: { routeName($0) }, toggleRoute: { toggleRoute($0) },
                             mineCount: mineStore.mines.count,
                             nationalOn: $nationalOn, wildOn: $wildOn, fireOn: $fireOn, live: liveStore, parcelsOn: $parcelsOn)
            }
            .navigationTitle("Places")
            .toolbar(.hidden, for: .navigationBar)
        }
    }

    // Every place now showing, by name. Tapping one moves the map there and opens it.
    private var placeList: some View {
        NavigationStack {
            List(pins.sorted { $0.name < $1.name }, id: \.name) { pin in
                Button {
                    listing = false
                    focusSpan = 0.02
                    focus = pin
                    focusCount += 1
                    picked = pin
                } label: {
                    HStack(spacing: 10) {
                        Image(systemName: pinSymbol(pin)).foregroundColor(.white).font(.caption)
                            .frame(width: 26, height: 26).background(Color(pinGroup(pin).color)).clipShape(Circle())
                        Text(pin.name).foregroundColor(.primary)
                    }
                }
            }
            .navigationTitle("\(pins.count) places shown")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .confirmationAction) { Button("Done") { listing = false } } }
        }
    }

    // Goes to a found address or place. An address opens its parcel once the property lines there have arrived.
    private func travel(_ hit: FoundPlace) {
        landAnswer = nil
        parcel = nil
        picked = hit.pin
        focusSpan = hit.pin == nil ? 0.006 : 0.02
        focus = hit.pin ?? Pin(name: hit.title, lat: hit.spot.latitude, lon: hit.spot.longitude, kind: "svc", area: "")
        focusCount += 1
        guard hit.pin == nil else { return }
        Task {
            for _ in 0..<15 {
                try? await Task.sleep(nanoseconds: 400_000_000)
                if focus?.name != hit.title || picked != nil { return }      // they have moved on
                if let lot = parcelStore.at(hit.spot) { parcel = lot; return }
            }
            heldSpot = true
            landAnswer = LandAnswer(onBLM: nil, words: hit.title + ", " + hit.detail + ".")
        }
    }

    // Another tab's "Am I on BLM land?" button sends people here; this asks straight away.
    private func askIfSent() {
        guard LandAsk.pending else { return }
        LandAsk.pending = false
        finding = true
        landAnswer = nil
        locateCount += 1
    }

    private func routeName(_ layer: RouteLayer) -> String {
        if routes.contains(layer.id), trails.loading { return layer.name + " …" }
        if routes.contains(layer.id), let n = trails.counts[layer.id] { return layer.name + " " + String(n) }
        return layer.name
    }

    private func toggleRoute(_ id: String) {
        if routes.contains(id) { routes.remove(id) } else {
            routes.insert(id)
            Task { await trails.load() }
        }
    }

    private func chipShape<V: View>(_ selected: Bool, _ action: @escaping () -> Void, @ViewBuilder _ label: () -> V) -> some View {
        Button(action: action) {
            HStack(spacing: 6) { label() }
                .font(.caption.weight(.semibold))
                .padding(.horizontal, 11)
                .padding(.vertical, 6)
                .background(selected ? Theme.primary : Color(.systemBackground))
                .foregroundColor(selected ? .white : .primary)
                .clipShape(Capsule())
        }
        .accessibilityAddTraits(selected ? .isSelected : [])
    }

    private func textChip(_ name: String, _ selected: Bool, _ action: @escaping () -> Void) -> some View {
        chipShape(selected, action) { Text(name) }
    }

    // A place button: its icon on a coloured disc, then the name.
    private func iconChip(_ name: String, _ symbol: String, _ color: Color, _ selected: Bool, _ action: @escaping () -> Void) -> some View {
        chipShape(selected, action) {
            Image(systemName: symbol).font(.system(size: 10, weight: .bold)).foregroundColor(.white)
                .frame(width: 20, height: 20).background(color).clipShape(Circle()).overlay(Circle().stroke(Color.white, lineWidth: 1.5))
            Text(name)
        }
    }

    // A route button: a short line in the route's colour, then the name.
    private func lineChip(_ name: String, _ color: Color, _ selected: Bool, _ action: @escaping () -> Void) -> some View {
        chipShape(selected, action) {
            Capsule().fill(color).frame(width: 20, height: 5).overlay(Capsule().stroke(Color.white, lineWidth: 1.5))
            Text(name)
        }
    }

    private func roundButton(_ symbol: String, _ label: String, _ action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: symbol).font(.system(size: 18, weight: .semibold)).foregroundColor(Theme.primary)
                .frame(width: 46, height: 46).background(.regularMaterial).clipShape(Circle()).shadow(radius: 2)
        }
        .accessibilityLabel(label)
    }
}

// The moving picture on the "Am I on BLM land?" button: rings spreading out from a dot, like a locator. Still when the phone asks for less motion.
struct LocatorPing: View {
    @Environment(\.accessibilityReduceMotion) private var still
    @State private var out = false

    var body: some View {
        ZStack {
            ForEach(0..<3, id: \.self) { n in
                Circle().stroke(Color.white, lineWidth: 3)
                    .scaleEffect(still ? 0.8 : (out ? 1.1 : 0.25))
                    .opacity(still ? (n == 0 ? 0.7 : 0) : (out ? 0 : 0.95))
                    .animation(still ? nil : .easeOut(duration: 2.4).repeatForever(autoreverses: false).delay(Double(n) * 0.8), value: out)
            }
            Circle().fill(Color(red: 26 / 255, green: 115 / 255, blue: 232 / 255)).frame(width: 9, height: 9).overlay(Circle().stroke(Color.white, lineWidth: 2.5))
        }
        .frame(width: 42, height: 42)
        .onAppear { out = true }
        .accessibilityHidden(true)
    }
}

// The question asked from another tab: it opens the Map tab, and the map asks as soon as it shows.
enum LandAsk {
    static let note = Notification.Name("askLand")
    static var pending = false
    static func go() {
        pending = true
        NotificationCenter.default.post(name: note, object: nil)
    }
}

// The picture on every "Am I on BLM land?" button: sun, yellow BLM hills, a saguaro and a camper, with locator rings on the camper.
struct LandArt: View {
    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 10).fill(Color(red: 11 / 255, green: 79 / 255, blue: 75 / 255))
            Circle().fill(Color(red: 1, green: 209 / 255, blue: 102 / 255)).frame(width: 16, height: 16).offset(x: 28, y: -14)
            Hills(lift: 0).fill(Color(red: 233 / 255, green: 196 / 255, blue: 106 / 255))
            Hills(lift: 8).fill(Color(red: 212 / 255, green: 165 / 255, blue: 60 / 255))
            // saguaro
            Group {
                RoundedRectangle(cornerRadius: 2.5).frame(width: 5, height: 24).offset(x: -28, y: 6)
                RoundedRectangle(cornerRadius: 2).frame(width: 4, height: 9).offset(x: -35, y: 4)
                RoundedRectangle(cornerRadius: 2).frame(width: 9, height: 4).offset(x: -32, y: 9)
                RoundedRectangle(cornerRadius: 2).frame(width: 4, height: 8).offset(x: -21, y: 1)
                RoundedRectangle(cornerRadius: 2).frame(width: 9, height: 4).offset(x: -24, y: 5)
            }
            .foregroundColor(Color(red: 31 / 255, green: 122 / 255, blue: 77 / 255))
            // camper
            RoundedRectangle(cornerRadius: 3).fill(Color.white).frame(width: 24, height: 12).offset(x: 10, y: 12)
            RoundedRectangle(cornerRadius: 1).fill(Color(red: 125 / 255, green: 211 / 255, blue: 252 / 255)).frame(width: 7, height: 5).offset(x: 5, y: 11)
            RoundedRectangle(cornerRadius: 1).fill(Color(red: 125 / 255, green: 211 / 255, blue: 252 / 255)).frame(width: 6, height: 5).offset(x: 15, y: 11)
            Circle().fill(Color.black).frame(width: 6, height: 6).offset(x: 4, y: 19)
            Circle().fill(Color.black).frame(width: 6, height: 6).offset(x: 17, y: 19)
            LocatorPing().offset(x: 10, y: 8)
        }
        .frame(width: 96, height: 60)
        .clipShape(RoundedRectangle(cornerRadius: 10))
        .overlay(RoundedRectangle(cornerRadius: 10).stroke(Color.white.opacity(0.55), lineWidth: 2))
        .accessibilityHidden(true)
    }

    private struct Hills: Shape {
        let lift: CGFloat
        func path(in r: CGRect) -> Path {
            var p = Path()
            let top = r.height * 0.62 + lift
            p.move(to: CGPoint(x: 0, y: top + 6))
            p.addQuadCurve(to: CGPoint(x: r.width * 0.45, y: top + 4), control: CGPoint(x: r.width * 0.22, y: top - 16 + lift))
            p.addQuadCurve(to: CGPoint(x: r.width, y: top), control: CGPoint(x: r.width * 0.72, y: top + 14 - lift))
            p.addLine(to: CGPoint(x: r.width, y: r.height))
            p.addLine(to: CGPoint(x: 0, y: r.height))
            p.closeSubpath()
            return p
        }
    }
}

// The same button for other tabs.
struct LandAskButton: View {
    var body: some View {
        Button {
            LandAsk.go()
        } label: {
            HStack(spacing: 14) {
                LandArt()
                VStack(alignment: .leading, spacing: 2) {
                    Text("Am I on BLM land?").font(.title3.weight(.bold))
                    Text("Opens the map and shows whose land you are on").font(.caption.weight(.semibold)).opacity(0.9)
                }
                Spacer(minLength: 0)
            }
            .padding(10)
            .frame(maxWidth: .infinity)
            .background(LinearGradient(colors: [Theme.primary, Color(red: 11 / 255, green: 79 / 255, blue: 75 / 255)], startPoint: .topLeading, endPoint: .bottomTrailing))
            .foregroundColor(.white)
            .cornerRadius(16)
        }
        .buttonStyle(.plain)
    }
}

// The four speed bands a saved track is coloured by, slowest first: under 10 mph, 10 to 20, 20 to 35, over 35.
let speedColors: [UIColor] = [UIColor(red: 0.17, green: 0.42, blue: 0.69, alpha: 1), UIColor(red: 0.18, green: 0.62, blue: 0.31, alpha: 1),
                              UIColor(red: 0.88, green: 0.63, blue: 0, alpha: 1), UIColor(red: 0.78, green: 0.16, blue: 0.16, alpha: 1)]
let speedNames = ["Under 10 mph", "10 to 20 mph", "20 to 35 mph", "Over 35 mph"]

// Who owns a spot on the map, from the BLM's national land-status map. Needs a signal; with none, the app falls back on its own boundaries.
enum LandOwner {
    private static let names = ["BLM": "BLM land (Bureau of Land Management).", "PVT": "Private land.", "ST": "State trust land.", "BIA": "Tribal land (Bureau of Indian Affairs).",
                                "FWS": "National wildlife refuge (US Fish and Wildlife Service).", "DOD": "Military land (Department of Defense).", "USFS": "National forest (US Forest Service).",
                                "NPS": "National Park Service land.", "BOR": "Bureau of Reclamation land.", "LG": "Local government land.", "DOE": "Department of Energy land.",
                                "OTHFE": "Other federal land.", "UND": "Owner not recorded.",
                                "ARMY": "Military land (US Army).", "USAF": "Military land (US Air Force).", "NAVY": "Military land (US Navy and Marine Corps).", "USMC": "Military land (US Marine Corps).",
                                "USACE": "Army Corps of Engineers land.", "USCG": "Coast Guard land.", "FAA": "Federal Aviation Administration land.", "BOP": "Federal prison land.", "USDA": "Department of Agriculture land.", "USBR": "Bureau of Reclamation land."]
    private static let military: Set<String> = ["DOD", "ARMY", "USAF", "NAVY", "USMC"]
    // The record gives each branch its own code and no name, so the two big ranges here are named from where they are.
    private static func range(_ code: String, _ at: CLLocationCoordinate2D) -> String? {
        let y = at.latitude, x = at.longitude
        if code == "ARMY", y > 32.7, y < 33.6, x > -114.7, x < -113.6 { return "Yuma Proving Ground (US Army)." }
        if code == "USAF", y < 32.95, x > -114.6, x < -112.3 { return "Barry M. Goldwater Range (military)." }
        return nil
    }
    private static let notes = ["BLM": "Camping is generally allowed for up to 14 days unless the area is posted closed.", "PVT": "No camping without the owner's permission.",
                                "ST": "Not BLM land. In Arizona you need a State Land Department recreation permit to camp or ride here: $15 a year for one person, $20 for a family. Up to 14 days of camping a year.", "BIA": "Tribal rules and permits apply.", "FWS": "The refuge has its own camping rules.",
                                "DOD": "Stay out unless you have a permit from the range or it is posted open. No camping."]

    static func at(_ spot: CLLocationCoordinate2D) async -> LandAnswer? {
        var parts = URLComponents(string: "https://gis.blm.gov/arcgis/rest/services/lands/BLM_Natl_SMA_Cached_without_PriUnk/MapServer/1/query")
        parts?.queryItems = [URLQueryItem(name: "f", value: "json"), URLQueryItem(name: "geometry", value: "\(spot.longitude),\(spot.latitude)"),
                             URLQueryItem(name: "geometryType", value: "esriGeometryPoint"), URLQueryItem(name: "inSR", value: "4326"),
                             URLQueryItem(name: "spatialRel", value: "esriSpatialRelIntersects"), URLQueryItem(name: "outFields", value: "ADMIN_AGENCY_CODE,ADMIN_UNIT_NAME"),
                             URLQueryItem(name: "returnGeometry", value: "false")]
        guard let url = parts?.url else { return nil }
        var req = URLRequest(url: url)
        req.timeoutInterval = 12
        guard let (data, _) = try? await URLSession.shared.data(for: req),
              let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
              let first = (json["features"] as? [[String: Any]])?.first,
              let attrs = first["attributes"] as? [String: Any] else { return nil }
        let code = attrs["ADMIN_AGENCY_CODE"] as? String ?? "UND"
        let name = range(code, spot) ?? names[code] ?? ((attrs["ADMIN_UNIT_NAME"] as? String).map { $0 + "." } ?? "Other government land.")
        return LandAnswer(onBLM: code == "BLM", words: [name, notes[military.contains(code) ? "DOD" : code] ?? ""].filter { !$0.isEmpty }.joined(separator: " "))
    }
}
