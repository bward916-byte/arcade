import SwiftUI
import MapKit
import CoreLocation
import MessageUI
import UniformTypeIdentifiers

// A spot marked along a track: a gate, a camp, a turn worth remembering.
struct TrackMark: Codable, Identifiable, Equatable {
    var id = UUID()
    var lat: Double
    var lon: Double
    var name: String
    var t: Double
    var photo: String? = nil     // file name of its picture, kept on this phone
}

// One recorded route, kept as a small file on this phone.
struct SavedRoute: Codable, Identifiable, Equatable {
    var id = UUID()
    var date: Date
    var meters: Double
    var seconds: Double
    var pts: [[Double]]          // latitude, longitude, elevation in metres, seconds since 1970
    var marks: [TrackMark]? = nil   // spots the driver marked along the way
    var maxMph: Double? = nil
    var climb: Double? = nil        // metres climbed
    var title: String? = nil        // the name the driver gave it
    var edited: Double? = nil       // when it was last changed, so the newer copy wins between phone and website
    var breaks: [Int]? = nil        // where the line stops and starts again after a pause: the index of the first point of each later stretch

    // A renamed or edited track is a different value, so every place that shows it redraws.
    static func == (a: SavedRoute, b: SavedRoute) -> Bool { a.id == b.id && a.title == b.title && a.edited == b.edited }

    var miles: Double { meters / 1609.344 }
    var coords: [CLLocationCoordinate2D] {
        pts.compactMap { $0.count > 1 ? CLLocationCoordinate2D(latitude: $0[0], longitude: $0[1]) : nil }
    }
    // A speed band, 0 to 3, for each point: the speed over the stretch that ends there, evened out over a few points
    // so one jumpy reading does not speckle the line. Empty when the track has no times to work from.
    var speedBands: [Int] {
        let p = pts.filter { $0.count > 1 }
        guard p.count > 1, p.allSatisfy({ $0.count > 3 }), (p.last?[3] ?? 0) > (p.first?[3] ?? 0) else { return [] }
        var mph = [Double](repeating: 0, count: p.count)
        for i in 1..<p.count {
            let seconds = p[i][3] - p[i - 1][3]
            let meters = CLLocation(latitude: p[i][0], longitude: p[i][1]).distance(from: CLLocation(latitude: p[i - 1][0], longitude: p[i - 1][1]))
            mph[i] = seconds > 0 ? min(120, meters / seconds * 2.23694) : 0
        }
        return mph.indices.map { i in
            let near = mph[max(1, i - 2)...min(mph.count - 1, max(1, i + 2))]
            let speed = near.reduce(0, +) / Double(near.count)
            return speed < 10 ? 0 : speed < 20 ? 1 : speed < 35 ? 2 : 3
        }
    }
    var name: String {
        if let title, !title.isEmpty { return title }
        let f = DateFormatter()
        f.dateFormat = "MMM d, h:mm a"
        return f.string(from: date)
    }
    var clock: String { trackClock(Int(seconds)) }
}

func trackClock(_ total: Int) -> String {
    total >= 3600 ? String(format: "%d:%02d:%02d", total / 3600, (total % 3600) / 60, total % 60) : String(format: "%d:%02d", total / 60, total % 60)
}

// The routes saved on this phone. Nothing here is sent anywhere.
final class RouteShelf: ObservableObject {
    @Published var routes: [SavedRoute] = []
    private var loaded = false

    static let folder: URL = {
        let url = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0].appendingPathComponent("routes")
        try? FileManager.default.createDirectory(at: url, withIntermediateDirectories: true)
        return url
    }()
    static let draft = folder.appendingPathComponent("draft.json")
    static let photos: URL = {
        let url = folder.appendingPathComponent("photos")
        try? FileManager.default.createDirectory(at: url, withIntermediateDirectories: true)
        return url
    }()

    private static func file(_ route: SavedRoute) -> URL { folder.appendingPathComponent(route.id.uuidString + ".json") }

    static func write(_ route: SavedRoute) {
        if let data = try? JSONEncoder().encode(route) { try? data.write(to: file(route)) }
    }

    func load() {
        if loaded { return }
        loaded = true
        // A recording that was cut short (the app was closed before Stop) is kept as a route.
        if let data = try? Data(contentsOf: RouteShelf.draft), let route = try? JSONDecoder().decode(SavedRoute.self, from: data) {
            if route.pts.count > 1 { RouteShelf.write(route) }
            try? FileManager.default.removeItem(at: RouteShelf.draft)
        }
        let files = (try? FileManager.default.contentsOfDirectory(at: RouteShelf.folder, includingPropertiesForKeys: nil)) ?? []
        var found: [SavedRoute] = []
        for url in files where url.pathExtension == "json" {
            if let data = try? Data(contentsOf: url), let route = try? JSONDecoder().decode(SavedRoute.self, from: data) { found.append(route) }
        }
        routes = found.sorted { $0.date > $1.date }
    }

    func save(_ route: SavedRoute) {
        RouteShelf.write(route)
        routes.removeAll { $0.id == route.id }      // a continued route replaces its earlier self
        routes.insert(route, at: 0)
        routes.sort { $0.date > $1.date }
    }

    func delete(_ route: SavedRoute) {
        try? FileManager.default.removeItem(at: RouteShelf.file(route))
        routes.removeAll { $0.id == route.id }
    }

    // GPX is the common format for tracks: onX, Gaia GPS, Google Earth and most GPS units open it.
    static func gpx(_ route: SavedRoute) -> URL? {
        let day = DateFormatter()
        day.dateFormat = "yyyy-MM-dd HHmmss"
        // A track with a name of its own gives the file that name, without the characters a file name cannot hold.
        let given = (route.title ?? "").components(separatedBy: CharacterSet(charactersIn: "/\\:*?\"<>|\n")).joined(separator: " ").trimmingCharacters(in: .whitespaces)
        return export([route], named: given.isEmpty ? "Campfire track " + day.string(from: route.date) : String(given.prefix(60)))
    }

    // Every track in one file: the backup.
    static func backup(_ routes: [SavedRoute]) -> URL? {
        let day = DateFormatter()
        day.dateFormat = "yyyy-MM-dd"
        return export(routes, named: "Campfire tracks backup " + day.string(from: Date()))
    }

    private static func export(_ routes: [SavedRoute], named name: String) -> URL? {
        let stamp = ISO8601DateFormatter()
        var text = "<?xml version=\"1.0\" encoding=\"UTF-8\"?>\n<gpx version=\"1.1\" creator=\"Campfire\" xmlns=\"http://www.topografix.com/GPX/1/1\">\n"
        for route in routes {
            for m in route.marks ?? [] {
                let safe = m.name.replacingOccurrences(of: "&", with: "&amp;").replacingOccurrences(of: "<", with: "&lt;").replacingOccurrences(of: ">", with: "&gt;")
                text += String(format: "<wpt lat=\"%.6f\" lon=\"%.6f\"><name>", m.lat, m.lon) + safe + "</name><time>" + stamp.string(from: Date(timeIntervalSince1970: m.t)) + "</time></wpt>\n"
            }
        }
        for route in routes {
            text += "<trk><name>" + route.name.replacingOccurrences(of: "&", with: "&amp;").replacingOccurrences(of: "<", with: "&lt;") + "</name><trkseg>\n"
            let breaks = Set(route.breaks ?? [])
            for (index, p) in route.pts.enumerated() where p.count > 3 {
                // A pause ends one stretch and starts the next, so no other app draws a straight line across it.
                if index > 0 && breaks.contains(index) { text += "</trkseg><trkseg>\n" }
                text += String(format: "<trkpt lat=\"%.6f\" lon=\"%.6f\"><ele>%.1f</ele><time>", p[0], p[1], p[2]) + stamp.string(from: Date(timeIntervalSince1970: p[3])) + "</time></trkpt>\n"
            }
            text += "</trkseg></trk>\n"
        }
        text += "</gpx>\n"
        let url = FileManager.default.temporaryDirectory.appendingPathComponent(name + ".gpx")
        do { try text.write(to: url, atomically: true, encoding: .utf8); return url } catch { return nil }
    }
}

// A GPX file handed to the app from Mail or Files waits here until the tracker picks it up.
final class TrackInbox: ObservableObject {
    static let shared = TrackInbox()
    @Published var url: URL?
}

// Reads a GPX file (a backup from this app, or a track from onX, Gaia GPS and the like) back into a track.
final class GPXReader: NSObject, XMLParserDelegate {
    private var pts: [[Double]] = []
    private var cuts: [Int] = []                 // where each later stretch of the track being read begins
    private var allCuts: [[Int]] = []
    private var tracks: [[[Double]]] = []
    private var names: [String] = []
    private var trackName = ""
    private var inTrack = false
    private var cur: [Double]?
    private var text = ""
    private var marks: [TrackMark] = []
    private var mark: TrackMark?
    private static let stamp = ISO8601DateFormatter()
    private static let fraction: ISO8601DateFormatter = {
        let f = ISO8601DateFormatter()
        f.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        return f
    }()

    // A file can hold one track or a whole backup of them.
    static func readAll(_ url: URL) -> [SavedRoute] {
        let scoped = url.startAccessingSecurityScopedResource()
        defer { if scoped { url.stopAccessingSecurityScopedResource() } }
        guard let data = try? Data(contentsOf: url) else { return [] }
        let reader = GPXReader()
        let parser = XMLParser(data: data)
        parser.delegate = reader
        parser.parse()
        if reader.pts.count > 1 { reader.tracks.append(reader.pts); reader.names.append(""); reader.allCuts.append(reader.cuts) }
        let dated = DateFormatter()
        dated.dateFormat = "MMM d, h:mm a"
        var routes: [SavedRoute] = []
        for (n, pts) in reader.tracks.enumerated() {
            var meters = 0.0
            let cuts = Set(n < reader.allCuts.count ? reader.allCuts[n] : [])
            for i in 1..<pts.count where !cuts.contains(i) {     // the jump across a pause is not driven distance
                meters += CLLocation(latitude: pts[i - 1][0], longitude: pts[i - 1][1]).distance(from: CLLocation(latitude: pts[i][0], longitude: pts[i][1]))
            }
            let first = pts[0][3], last = pts[pts.count - 1][3]
            let given = n < reader.names.count ? reader.names[n] : ""
            let title = given.isEmpty || given.hasPrefix("Track ") || dated.date(from: given) != nil ? nil : given
            routes.append(SavedRoute(date: first > 0 ? Date(timeIntervalSince1970: first) : Date(), meters: meters, seconds: max(0, last - first), pts: pts, title: title,
                                     breaks: cuts.isEmpty ? nil : cuts.sorted()))
        }
        // Each mark goes back to the track that was being recorded at its time; otherwise to the first.
        for mark in reader.marks where !routes.isEmpty {
            let home = routes.firstIndex { ($0.pts.first?[3] ?? 0) <= mark.t && mark.t <= ($0.pts.last?[3] ?? 0) } ?? 0
            routes[home].marks = (routes[home].marks ?? []) + [mark]
        }
        return routes
    }

    func parser(_ parser: XMLParser, didStartElement elementName: String, namespaceURI: String?, qualifiedName qName: String?, attributes attributeDict: [String: String] = [:]) {
        text = ""
        if elementName == "trk" || elementName == "rte" { inTrack = true; trackName = "" }
        if elementName == "trkseg", !pts.isEmpty { cuts.append(pts.count) }
        if elementName == "trkpt" || elementName == "rtept", let lat = Double(attributeDict["lat"] ?? ""), let lon = Double(attributeDict["lon"] ?? "") {
            cur = [lat, lon, 0, 0]
        }
        if elementName == "wpt", let lat = Double(attributeDict["lat"] ?? ""), let lon = Double(attributeDict["lon"] ?? "") {
            mark = TrackMark(lat: lat, lon: lon, name: "Mark", t: 0)
        }
    }

    func parser(_ parser: XMLParser, foundCharacters string: String) { text += string }

    func parser(_ parser: XMLParser, didEndElement elementName: String, namespaceURI: String?, qualifiedName qName: String?) {
        let value = text.trimmingCharacters(in: .whitespacesAndNewlines)
        if elementName == "trk" || elementName == "rte" { parserDidEndTrack(); return }
        if mark != nil {
            if elementName == "name", !value.isEmpty { mark?.name = value }
            if elementName == "time" { mark?.t = (GPXReader.stamp.date(from: value) ?? GPXReader.fraction.date(from: value))?.timeIntervalSince1970 ?? 0 }
            if elementName == "wpt" { if let done = mark { marks.append(done) }; mark = nil }
            return
        }
        if cur == nil, inTrack, elementName == "name" { trackName = value }
        guard cur != nil else { return }
        if elementName == "ele" {
            cur?[2] = Double(value) ?? 0
        } else if elementName == "time" {
            cur?[3] = (GPXReader.stamp.date(from: value) ?? GPXReader.fraction.date(from: value))?.timeIntervalSince1970 ?? 0
        } else if elementName == "trkpt" || elementName == "rtept" {
            if let done = cur { pts.append(done) }
            cur = nil
        }
    }

    func parserDidEndTrack() {
        if pts.count > 1 { tracks.append(pts); names.append(trackName); allCuts.append(cuts) }
        pts = []
        cuts = []
        inTrack = false
    }
}

// Records where the phone goes while the app is open, for the Off-Road Tracker tab. The points stay on this phone.
final class TrackRecorder: NSObject, ObservableObject, CLLocationManagerDelegate {
    static let shared = TrackRecorder()      // one recorder for the whole app, so switching towns never drops a track
    @Published var points: [CLLocation] = []
    @Published var recording = false
    @Published var denied = false
    @Published var meters: Double = 0
    @Published var mph: Double = 0
    @Published var started: Date?
    @Published var paused = false
    @Published var pausedAt: Date?
    @Published var marks: [TrackMark] = []
    @Published var maxMph: Double = 0
    @Published var climb: Double = 0             // metres
    @Published var rescued: SavedRoute?          // a track ended by iOS (location turned off), kept instead of lost
    private var lastHigh: Double?
    private let manager = CLLocationManager()
    private var unsaved = 0
    private var routeID = UUID()
    private var title: String?
    private var firstDate: Date?         // when a continued route was first begun
    private var joining = false          // the next point joins an earlier route, so the gap is not counted as distance
    private var breaks: [Int] = []       // where the line starts again after a pause or a Continue

    override init() {
        super.init()
        manager.delegate = self
        manager.desiredAccuracy = kCLLocationAccuracyBest
        manager.distanceFilter = 8
        manager.activityType = .otherNavigation
        NotificationCenter.default.addObserver(forName: UIApplication.didEnterBackgroundNotification, object: nil, queue: .main) { [weak self] _ in
            self?.writeDraft()
        }
    }

    // Starts a new route, or carries on a saved one when it is passed in.
    func start(from route: SavedRoute? = nil) {
        points = (route?.pts ?? []).filter { $0.count > 3 }.map {
            CLLocation(coordinate: CLLocationCoordinate2D(latitude: $0[0], longitude: $0[1]), altitude: $0[2],
                       horizontalAccuracy: 10, verticalAccuracy: 10, timestamp: Date(timeIntervalSince1970: $0[3]))
        }
        meters = route?.meters ?? 0
        marks = route?.marks ?? []
        breaks = route?.breaks ?? []
        maxMph = route?.maxMph ?? 0
        climb = route?.climb ?? 0
        lastHigh = nil
        paused = false
        pausedAt = nil
        routeID = route?.id ?? UUID()
        title = route?.title
        firstDate = route?.date
        joining = route != nil
        mph = 0
        unsaved = 0
        denied = false
        started = Date().addingTimeInterval(-(route?.seconds ?? 0))     // the clock carries on from where it stopped
        recording = true
        manager.requestWhenInUseAuthorization()
        manager.startUpdatingLocation()
        if Site.fullTracking {
            // Recording carries on with the phone locked or another app in front; iOS shows its blue location marker.
            manager.allowsBackgroundLocationUpdates = true
            manager.pausesLocationUpdatesAutomatically = false
            manager.showsBackgroundLocationIndicator = true
        } else {
            UIApplication.shared.isIdleTimerDisabled = true     // keep the screen on: recording pauses when the app is not showing
        }
    }

    // Ends the recording and hands back the route, or nil when it never moved.
    func stop() -> SavedRoute? {
        manager.stopUpdatingLocation()
        UIApplication.shared.isIdleTimerDisabled = false
        if Site.fullTracking { manager.allowsBackgroundLocationUpdates = false }
        if paused, let since = pausedAt, let begin = started { started = begin.addingTimeInterval(Date().timeIntervalSince(since)) }
        recording = false
        paused = false
        pausedAt = nil
        mph = 0
        let route = points.count > 1 ? snapshot() : nil
        try? FileManager.default.removeItem(at: RouteShelf.draft)
        points = []
        meters = 0
        marks = []
        started = nil
        return route
    }

    // Lunch stop: the clock and the miles wait until Resume.
    func pause() {
        guard recording, !paused else { return }
        manager.stopUpdatingLocation()
        paused = true
        pausedAt = Date()
        mph = 0
        writeDraft()
    }

    func resume() {
        guard recording, paused else { return }
        if let since = pausedAt, let begin = started { started = begin.addingTimeInterval(Date().timeIntervalSince(since)) }
        paused = false
        pausedAt = nil
        joining = true
        manager.startUpdatingLocation()
    }

    // Marks where you are now: a gate, a camp, a turn worth remembering.
    func mark(_ name: String, photo: UIImage? = nil) {
        guard let here = points.last ?? manager.location else { return }
        let label = name.trimmingCharacters(in: .whitespaces)
        var file: String?
        if let photo {
            // Shrunk to 1600 points on the long side: sharp enough to look at, small enough to keep hundreds.
            let scale = min(1, 1600 / max(photo.size.width, photo.size.height))
            let size = CGSize(width: photo.size.width * scale, height: photo.size.height * scale)
            let format = UIGraphicsImageRendererFormat()
            format.scale = 1
            let small = UIGraphicsImageRenderer(size: size, format: format).image { _ in photo.draw(in: CGRect(origin: .zero, size: size)) }
            let name = UUID().uuidString + ".jpg"
            if let data = small.jpegData(compressionQuality: 0.75), (try? data.write(to: RouteShelf.photos.appendingPathComponent(name))) != nil { file = name }
        }
        marks.append(TrackMark(lat: here.coordinate.latitude, lon: here.coordinate.longitude, name: label.isEmpty ? (file == nil ? "Mark \(marks.count + 1)" : "Photo \(marks.count + 1)") : label, t: Date().timeIntervalSince1970, photo: file))
        writeDraft()
    }

    private func snapshot() -> SavedRoute {
        let begin = started ?? Date()
        return SavedRoute(id: routeID, date: firstDate ?? begin, meters: meters, seconds: Date().timeIntervalSince(begin),
                          pts: points.map { [$0.coordinate.latitude, $0.coordinate.longitude, $0.altitude, $0.timestamp.timeIntervalSince1970] },
                          marks: marks.isEmpty ? nil : marks, maxMph: maxMph, climb: climb, title: title, edited: Date().timeIntervalSinceReferenceDate,
                          breaks: breaks.isEmpty ? nil : breaks)
    }

    // Kept up to date while recording, so a route is not lost if the app is closed before Stop.
    private func writeDraft() {
        guard recording, points.count > 1 else { return }
        unsaved = 0
        if let data = try? JSONEncoder().encode(snapshot()) { try? data.write(to: RouteShelf.draft) }
    }

    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        guard recording, !paused else { return }
        for spot in locations where spot.horizontalAccuracy >= 0 && spot.horizontalAccuracy <= 50 {
            if spot.speed >= 0 { mph = spot.speed * 2.23694; maxMph = max(maxMph, mph) }
            if spot.verticalAccuracy > 0 {
                // Count a climb only once it passes 3 metres, so GPS jitter on flat ground adds nothing.
                if let high = lastHigh {
                    if spot.altitude - high > 3 { climb += spot.altitude - high; lastHigh = spot.altitude }
                    else if high - spot.altitude > 3 { lastHigh = spot.altitude }
                } else { lastHigh = spot.altitude }
            }
            if let last = points.last {
                let step = spot.distance(from: last)
                if step < 5 && !joining { continue }
                if !joining { meters += step } else { breaks.append(points.count) }
                joining = false
            }
            points.append(spot)
            unsaved += 1
        }
        if unsaved >= 25 { writeDraft() }
    }

    func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        let status = manager.authorizationStatus
        if status == .denied || status == .restricted {
            denied = true
            // Location was switched off mid-track: keep what was recorded so far.
            if recording, let route = stop() { RouteShelf.write(route); rescued = route }
        }
    }

    func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {}

    var miles: Double { meters / 1609.344 }
}

// The Off-Road Tracker tab: the map with BLM land and the known routes, your own line drawn as you go, and your saved routes.
struct TrackerView: View {
    @ObservedObject private var recorder = TrackRecorder.shared
    @StateObject private var shelf = RouteShelf()
    @ObservedObject private var account = TrackAccount.shared
    @StateObject private var offline = OfflineMap()
    @AppStorage("trackTopo") private var topo = false
    @StateObject private var trails = TrailStore()
    @StateObject private var landStore = LandStore()
    @State private var satellite = false
    @State private var locateCount = 0
    @State private var shown: SavedRoute?        // a saved route drawn on the map
    @State private var shareFile: URL?
    @State private var listing = false
    @State private var addressing = false
    @State private var mailing = false
    @State private var typed = ""
    @AppStorage("trackEmail") private var savedEmail = ""
    @AppStorage("trackRemember") private var remember = true
    @AppStorage("trackBackupAtStop") private var autoBackup = false   // open a backup email each time a track is stopped
    @State private var sharing = false
    @State private var purpose = AddressPurpose.send
    @State private var mailFiles: [URL] = []
    @State private var mailSubject = ""
    @State private var importing = false
    @State private var marking = false
    @State private var markName = ""
    @State private var markWithCamera = false
    @State private var viewing: TrackMark?
    @State private var renaming = false
    @State private var removingOffline = false
    @State private var shareLink: URL?           // the web link for the track on show, once asked for
    @State private var shareNote = ""
    @State private var linking = false
    @State private var deleting = false
    @State private var detailing = false
    @State private var replaying: SavedRoute?
    @State private var showAll = false
    @State private var signingIn = false
    @AppStorage("trackSignInAsked") private var askedSignIn = false
    @State private var newName = ""
    @State private var unreadable = false
    @State private var bannerGone = TrackerView.bannerDone
    @State private var wide = false          // full screen while recording: the map takes the page
    @State private var locked = false        // touches are ignored until a long press, for a pocket or a bumpy mount
    @State private var unlocking = false
    @AppStorage("layMines") private var minesOn = false
    @AppStorage("layDistricts") private var districtsOn = false
    @StateObject private var mineStore = MineStore()
    @State private var mine: Mine?

    private enum AddressPurpose { case send, setup }

    private let landOn = ["blm", "free", "ltva", "trust"]
    private var land: [MKOverlay] { landLayers.filter { landOn.contains($0.id) }.flatMap { landStore.overlays[$0.id] ?? [] } }
    private var landKey: String { landLayers.filter { landOn.contains($0.id) && landStore.overlays[$0.id] != nil }.map { "\($0.id)\(landStore.overlays[$0.id]?.count ?? 0)" }.joined(separator: ",") }
    private var lines: [MKMultiPolyline] { routeLayers.flatMap { trails.overlays[$0.id] ?? [] } }
    private var track: [CLLocationCoordinate2D] {
        recorder.recording ? recorder.points.map { $0.coordinate } : (shown?.coords ?? [])
    }

    var body: some View {
        NavigationStack {
            ZStack(alignment: .bottom) {
                CampMap(pins: [], overlays: lines, land: land, landKey: landKey, satellite: satellite, focus: nil, focusCount: 0, locateCount: locateCount,
                        onPick: { _ in }, onLocate: { _, _ in }, track: track, trackBands: recorder.recording ? [] : (shown?.speedBands ?? []), fitTrack: !recorder.recording, gauge: true,
                        marks: recorder.recording ? recorder.marks : (shown?.marks ?? []),
                        topo: topo, follow: recorder.recording && !recorder.paused,
                        others: showAll ? shelf.routes.map { $0.coords } : [],
                        onMark: { id in viewing = (recorder.recording ? recorder.marks : (shown?.marks ?? [])).first { $0.id == id } },
                        mines: minesOn ? mineStore.mines : [], onMine: { mine = $0 },
                        districts: districtsOn ? mineStore.districts : [], districtLabels: districtsOn ? mineStore.labels : [])
                    .ignoresSafeArea(edges: .bottom)
                if !recorder.recording && !shelf.routes.isEmpty { strip }
            }
            .onChange(of: recorder.recording) { on in
                if on { showAll = false } else { wide = false; setLock(false) }
            }
                .safeAreaInset(edge: .top, spacing: 0) { if recorder.recording && wide { widePanel } else { panel } }
                .toolbar(recorder.recording && (wide || locked) ? .hidden : .visible, for: .navigationBar)
                .toolbar(recorder.recording && (wide || locked) ? .hidden : .visible, for: .tabBar)
                .overlay { if locked { lockOverlay } }
                .task(id: minesOn || districtsOn) { if minesOn || districtsOn { await mineStore.load() } }
                .sheet(item: $mine) { MineSheet(mine: $0) }
                .navigationTitle("")
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .navigationBarLeading) {
                        Button { listing = true } label: { Label(shelf.routes.isEmpty ? "My tracks" : "My tracks (\(shelf.routes.count))", systemImage: "list.bullet").labelStyle(.titleAndIcon).font(.subheadline.weight(.semibold)) }
                    }
                    ToolbarItemGroup(placement: .navigationBarTrailing) {
                        if Site.fullTracking {
                            Button { signingIn = true } label: { Image(systemName: account.signedIn ? "person.crop.circle.badge.checkmark" : "person.crop.circle.badge.plus") }
                                .accessibilityLabel(account.signedIn ? "Your account" : "Sign in to save your tracks")
                        }
                        Button { locateCount += 1 } label: { Image(systemName: "location.fill") }
                            .accessibilityLabel("Centre the map on me")
                        Menu {
                            // The map in use carries a tick.
                            Button { topo = false; satellite = false } label: { Label("Street map", systemImage: !topo && !satellite ? "checkmark" : "map") }
                            Button { topo = false; satellite = true } label: { Label("Satellite", systemImage: !topo && satellite ? "checkmark" : "globe.americas") }
                            Button { topo = true; satellite = false } label: { Label("Topo map (works offline once saved)", systemImage: topo ? "checkmark" : "mountain.2") }
                            Divider()
                            Toggle(isOn: $minesOn) { Label("Old mines and prospects", systemImage: "hammer") }
                            Toggle(isOn: $districtsOn) { Label("Mining districts (approximate)", systemImage: "square.dashed") }
                            Divider()
                            if offline.running {
                                Button { offline.cancel() } label: { Label("Stop saving the offline map", systemImage: "xmark.circle") }
                            } else if offline.saved {
                                Button(role: .destructive) { removingOffline = true } label: { Label("Remove the offline map from this phone", systemImage: "trash") }
                            } else {
                                Button { topo = true; satellite = false; Task { await offline.download() } } label: { Label("Save the offline map (about 60 MB)", systemImage: "arrow.down.circle") }
                            }
                        } label: { Image(systemName: "square.3.layers.3d") }
                        .accessibilityLabel("Map type and offline map")
                    }
                }
                .sheet(isPresented: $listing) { routeList }
                .sheet(isPresented: $signingIn, onDismiss: { account.dropped = false }) {
                    NavigationStack {
                        Form { TrackAccountSection(account: account, shelf: shelf) }
                            .navigationTitle(account.signedIn ? "Your account" : "Save your tracks")
                            .navigationBarTitleDisplayMode(.inline)
                            .toolbar { ToolbarItem(placement: .navigationBarTrailing) { Button { signingIn = false } label: { Image(systemName: "xmark.circle.fill").font(.title2).foregroundStyle(.secondary) }.accessibilityLabel("Close") } }
                    }
                    .presentationDetents([.medium, .large])
                }
                .sheet(isPresented: $sharing) { ActivitySheet(items: mailFiles) }
                // Tapping the Tracker tab centres the map on where you are, unless a saved track is on show.
                .onReceive(CurrentTab.shared.$tab) { tab in
                    if tab == "track", !recorder.recording, shown == nil, !ProcessInfo.processInfo.arguments.contains(where: { $0.hasPrefix("-demo-") }) { locateCount += 1 }
                }
                .onReceive(recorder.$rescued) { route in
                    if let route { recorder.rescued = nil; shelf.save(route); open(route); push() }
                }
                .onReceive(TrackInbox.shared.$url) { url in
                    if let url { TrackInbox.shared.url = nil; take(url) }
                }
                .alert("That file could not be read as a GPX track.", isPresented: $unreadable) { Button("OK", role: .cancel) {} }
                .sheet(isPresented: $marking) {
                    MarkSheet(startWithCamera: markWithCamera) { name, photo in recorder.mark(name, photo: photo) }
                }
                .sheet(item: $viewing) { mark in MarkView(mark: mark) }
                .fullScreenCover(item: $replaying) { ReplayView(route: $0) }
                .confirmationDialog(Site.fullTracking && account.signedIn ? "Delete this track from this phone and from your account? This cannot be undone." : "Delete this track from this phone? This cannot be undone.",
                                    isPresented: $deleting, titleVisibility: .visible) {
                    Button("Delete this track", role: .destructive) {
                        if let route = shown {
                            open(nil)
                            shelf.delete(route)
                            account.removed(route.id)
                            push()
                        }
                    }
                    Button("Cancel", role: .cancel) {}
                }
                .sheet(isPresented: $detailing) {
                    NavigationStack {
                        List {
                            if let route = shown {
                                Section("This track") {
                                    LabeledContent("Started", value: route.date.formatted(date: .abbreviated, time: .shortened))
                                    LabeledContent("Distance", value: String(format: "%.2f miles", route.miles))
                                    LabeledContent("Time", value: route.clock)
                                    LabeledContent("Marked spots", value: "\(route.marks?.count ?? 0)")
                                }
                            }
                            if !keptNote.isEmpty { Section("Where it is kept") { Text(keptNote) } }
                            Section("Lines on the map") {
                                ForEach(routeLayers, id: \.id) { layer in key(Color(layer.color), layer.name) }
                                key(.black, "Your track while recording (dots)")
                            }
                            Section("A saved track is coloured by speed") {
                                ForEach(0..<speedNames.count, id: \.self) { i in key(Color(speedColors[i]), speedNames[i]) }
                            }
                            if Site.fullTracking && account.signedIn, let route = shown {
                                Section {
                                    if let link = shareLink {
                                        ShareLink(item: link) { Label("Send the link", systemImage: "square.and.arrow.up") }.buttonStyle(WideButton())
                                        Button("Stop sharing", role: .destructive) {
                                            Task { _ = await account.share(route.id, on: false); shareLink = nil }
                                        }.buttonStyle(WideButton(strong: false, danger: true))
                                    } else {
                                        Button {
                                            Task {
                                                linking = true
                                                await account.sync(shelf)                 // the website can only show a track it holds
                                                shareLink = await account.share(route.id, on: true)
                                                linking = false
                                                if shareLink == nil { shareNote = "The link could not be made. Check your signal and try again." }
                                            }
                                        } label: { Label(linking ? "Making the link…" : "Share a link to this track", systemImage: "link") }
                                            .buttonStyle(WideButton()).disabled(linking)
                                    }
                                } header: {
                                    Text("Share on the web")
                                } footer: {
                                    Text(shareLink != nil ? "Anyone with the link sees this track, its marked spots and photos on a map. Stop sharing turns the link off."
                                         : shareNote.isEmpty ? "Makes a private link that shows this track on a map. Only people you send it to can open it." : shareNote)
                                }
                            }
                        }
                        .navigationTitle("Track info")
                        .navigationBarTitleDisplayMode(.inline)
                        .toolbar { ToolbarItem(placement: .navigationBarTrailing) { Button("Done") { detailing = false } } }
                    }
                    .presentationDetents([.medium, .large])
                }
                .confirmationDialog("Remove the offline map? It takes a while and a good signal to save again.", isPresented: $removingOffline, titleVisibility: .visible) {
                    Button("Remove it", role: .destructive) { offline.delete() }
                }
                .alert("Name this track", isPresented: $renaming) {   // the box starts empty; the title says what it is for
                    TextField("", text: $newName)
                    Button("Save") {
                        if var route = shown {
                            let name = newName.trimmingCharacters(in: .whitespaces)
                            route.title = name.isEmpty ? nil : name
                            route.edited = Date().timeIntervalSinceReferenceDate
                            shelf.save(route)
                            open(route)
                            push()
                        }
                    }
                    Button("Cancel", role: .cancel) {}
                }
                .task {
                    shelf.load()
                    if Site.fullTracking { Task { await account.sync(shelf) } }
                    await landStore.load()
                    await trails.load()
                    demoRoute()
                }
        }
    }

    // What the map is still fetching, shown in the panel. You can tap Start without waiting for it.
    private var loadingNote: String {
        if offline.running { return "Saving the offline map: \(offline.done) of \(offline.total) pieces. Stay on Wi-Fi and keep the app open." }
        if landStore.overlays.isEmpty { return "Loading BLM land…" }
        if trails.failed { return "" }
        return trails.status
    }

    // For the App Store pictures only: shows the longest known off-road track as if it had just been recorded.
    private func demoRoute() {
        guard ProcessInfo.processInfo.arguments.contains("-demo-tracker") || ProcessInfo.processInfo.arguments.contains("-demo-replay"),
              let line = (trails.overlays["off"] ?? []).flatMap({ $0.polylines }).max(by: { $0.pointCount < $1.pointCount }),
              line.pointCount > 1 else { return }
        var coords = [CLLocationCoordinate2D](repeating: kCLLocationCoordinate2DInvalid, count: line.pointCount)
        line.getCoordinates(&coords, range: NSRange(location: 0, length: line.pointCount))
        var meters = 0.0
        for i in 1..<coords.count {
            meters += CLLocation(latitude: coords[i - 1].latitude, longitude: coords[i - 1].longitude)
                .distance(from: CLLocation(latitude: coords[i].latitude, longitude: coords[i].longitude))
        }
        let now = Date().timeIntervalSince1970
        if ProcessInfo.processInfo.arguments.contains("-demo-replay") {
            // Made-up times and heights, so the picture of the replay has something to show.
            var t = now, pts: [[Double]] = []
            for (i, c) in coords.enumerated() {
                if i > 0 {
                    let d = CLLocation(latitude: coords[i - 1].latitude, longitude: coords[i - 1].longitude).distance(from: CLLocation(latitude: c.latitude, longitude: c.longitude))
                    t += max(0.5, d / (7 + 4 * sin(Double(i) / 9)))
                }
                pts.append([c.latitude, c.longitude, 320 + 60 * sin(Double(i) / 25) + Double(i) * 0.2, t])
            }
            let route = SavedRoute(date: Date(), meters: meters, seconds: t - now, pts: pts, marks: [TrackMark(lat: coords[coords.count / 3].latitude, lon: coords[coords.count / 3].longitude, name: "Good lunch spot", t: now)])
            open(route)
            replaying = route
            return
        }
        open(SavedRoute(date: Date(), meters: meters, seconds: meters / 6, pts: coords.map { [$0.latitude, $0.longitude, 0, now] }))
    }

    private func open(_ route: SavedRoute?) {
        if route != nil { showAll = false }
        shareLink = nil
        shareNote = ""
        shown = route
        shareFile = route.flatMap { RouteShelf.gpx($0) }
    }

    private func stat(_ value: String, _ label: String) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(value).font(.title2.weight(.bold)).monospacedDigit().lineLimit(1).minimumScaleFactor(0.6)
            Text(label).font(.caption).foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    // Brings a GPX file in as a saved track: a backup coming home, or a track from another app.
    private func take(_ url: URL) {
        shelf.load()
        listing = false
        let found = recorder.recording ? [] : GPXReader.readAll(url)
        guard !found.isEmpty else {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.6) { unreadable = true }
            return
        }
        var last: SavedRoute?
        for route in found {
            if let same = shelf.routes.first(where: { abs($0.date.timeIntervalSince(route.date)) < 1 && $0.pts.count == route.pts.count }) {
                last = same          // already here
            } else {
                shelf.save(route)
                last = route
            }
        }
        if found.count == 1 {
            open(last)
        } else {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.6) { listing = true }     // a whole backup: show the list
        }
    }

    // One button: every track goes into one file, and Mail opens with it attached. Without Apple Mail, the share sheet opens instead.
    private func backUp() {
        guard let file = RouteShelf.backup(shelf.routes) else { return }
        listing = false
        mailFiles = [file]
        mailSubject = "Campfire tracks backup (" + (shelf.routes.count == 1 ? "1 track" : "\(shelf.routes.count) tracks") + ")"
        typed = savedEmail
        purpose = .send
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.6) {
            if !MFMailComposeViewController.canSendMail() { sharing = true }
            else if savedEmail.isEmpty { addressing = true }
            else { mailing = true }
        }
    }

    // Sends changes to the account, where there is one.
    private func push() {
        if Site.fullTracking && account.signedIn { Task { await account.sync(shelf) } }
    }

    private func toggleRecording(fresh: Bool = false) {
        if recorder.recording {
            guard let route = recorder.stop() else { return }
            shelf.save(route)
            open(route)
            push()
            // The first time a track is saved without an account, offer one: this is the moment it matters.
            if Site.fullTracking && !account.signedIn && !askedSignIn {
                askedSignIn = true
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.7) { signingIn = true }
            }
            // The backup: Mail opens already addressed with the track attached, so it is one tap to send.
            if !Site.fullTracking, autoBackup, !savedEmail.isEmpty, shareFile != nil, MFMailComposeViewController.canSendMail() {
                typed = savedEmail
                mailFiles = shareFile.map { [$0] } ?? []
                mailSubject = "Track backup, " + route.name
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) { mailing = true }
            }
        } else {
            let earlier = fresh ? nil : shown
            open(nil)
            recorder.start(from: earlier)
            locateCount += 1
        }
    }

    private var panel: some View {
        VStack(alignment: .leading, spacing: 10) {
            if recorder.recording { recordingPanel }
            else if showAll { allPanel }
            else if let route = shown { trackPanel(route) }
            else { idlePanel }
            if !loadingNote.isEmpty {
                HStack(spacing: 8) {
                    ProgressView()
                    Text(loadingNote).font(.footnote).foregroundColor(.secondary)
                }
            }
            HStack(spacing: 10) {
                ForEach(routeLayers, id: \.id) { layer in key(Color(layer.color), layer.name) }
                key(.black, "Your track (dots)")
            }
            .lineLimit(1)
            .minimumScaleFactor(0.7)
        }
        .padding(.horizontal).padding(.top, 10).padding(.bottom, 8)
        .background(.regularMaterial)
    }

    // The numbers, each in its own rounded tile.
    private func tiles(_ items: [(String, String)]) -> some View {
        HStack(spacing: 8) {
            ForEach(Array(items.enumerated()), id: \.offset) { _, item in
                VStack(spacing: 1) {
                    Text(item.0).font(.title3.weight(.bold)).monospacedDigit().lineLimit(1).minimumScaleFactor(0.6)
                    Text(item.1).font(.caption2).foregroundColor(.secondary).lineLimit(1)
                }
                .frame(maxWidth: .infinity).padding(.vertical, 8)
                .background(Theme.card)
                .clipShape(RoundedRectangle(cornerRadius: 12))
            }
        }
    }

    private func big(_ title: String, _ symbol: String, _ color: Color, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Label(title, systemImage: symbol).labelStyle(CenteredLabel()).font(.headline).lineLimit(1).minimumScaleFactor(0.8)
                .frame(maxWidth: .infinity).padding(.vertical, 12)
                .background(color).foregroundColor(.white)
                .clipShape(RoundedRectangle(cornerRadius: 12))
        }
        .buttonStyle(.plain)
    }

    private func chip(_ title: String, _ symbol: String, tint: Color = Theme.primary, action: @escaping () -> Void) -> some View {
        Button(action: action) { chipLabel(title, symbol, tint) }.buttonStyle(.plain)
    }

    private func chipLabel(_ title: String, _ symbol: String, _ tint: Color) -> some View {
        VStack(spacing: 3) {
            Image(systemName: symbol).font(.body.weight(.semibold))
            Text(title).font(.caption2.weight(.semibold)).lineLimit(1).minimumScaleFactor(0.7)
        }
        .foregroundColor(tint)
        .frame(maxWidth: .infinity).padding(.vertical, 7)
        .background(Theme.card)
        .clipShape(RoundedRectangle(cornerRadius: 10))
    }

    // Shown for 10 seconds, then it tucks itself into the account button at the top right.
    private static var bannerDone = false
    @ViewBuilder private var signInBanner: some View {
        if Site.fullTracking && !account.signedIn && (!bannerGone || account.dropped) {
            Button { signingIn = true } label: {
                HStack(spacing: 10) {
                    Image(systemName: "person.crop.circle.badge.plus").font(.title2)
                    VStack(alignment: .leading, spacing: 1) {
                        Text(account.dropped ? "You were signed out" : "Sign in to save your tracks").font(.subheadline.weight(.bold))
                        Text(account.dropped ? "Sign in again to keep saving your tracks." : shelf.routes.isEmpty ? "Free. Keeps them safe and shows them on the website." : "Right now they are on this phone only. Free, takes a minute.")
                            .font(.caption).lineLimit(2)
                    }
                    Spacer(minLength: 0)
                    Image(systemName: "chevron.right").font(.footnote.weight(.semibold))
                }
                .foregroundColor(.white)
                .padding(.horizontal, 12).padding(.vertical, 9)
                .background(Color.orange)
                .clipShape(RoundedRectangle(cornerRadius: 12))
            }
            .buttonStyle(.plain)
            .transition(.scale(scale: 0.05, anchor: .topTrailing).combined(with: .opacity))
            .task {
                try? await Task.sleep(nanoseconds: 10_000_000_000)
                if Task.isCancelled { return }
                TrackerView.bannerDone = true
                withAnimation(.easeInOut(duration: 0.6)) { bannerGone = true }
            }
        }
    }

    // Where the tracks are kept, in one line.
    private var keptNote: String {
        if !Site.fullTracking { return "Tracks are kept on this phone. Back them up by email from My tracks." }
        if account.signedIn { return "Signed in as " + account.email + ". " + (account.note.isEmpty ? "Tracks save to your account." : account.note) }
        return ""
    }

    private var recordingPanel: some View {
        VStack(alignment: .leading, spacing: 10) {
            TimelineView(.periodic(from: .now, by: 1)) { moment in
                tiles([(String(format: "%.2f", recorder.miles), "miles"),
                       (trackClock(Int((recorder.pausedAt ?? moment.date).timeIntervalSince(recorder.started ?? moment.date))), "time"),
                       (String(format: "%.0f", recorder.mph), "mph"),
                       (String(format: "%.0f", (recorder.points.last?.altitude ?? 0) * 3.28084), "feet up")])
            }
            Text(extras).font(.footnote.weight(.medium)).foregroundColor(.secondary).lineLimit(1).minimumScaleFactor(0.8)
            HStack(spacing: 8) {
                chip(recorder.paused ? "Resume" : "Pause", recorder.paused ? "play.fill" : "pause.fill") {
                    if recorder.paused { recorder.resume() } else { recorder.pause() }
                }
                chip("Mark spot", "mappin.and.ellipse") { markWithCamera = false; marking = true }
                chip("Photo", "camera.fill") { markWithCamera = true; marking = true }
            }
            HStack(spacing: 8) {
                chip("Full screen", "arrow.up.left.and.arrow.down.right") { withAnimation { wide = true } }
                chip("Lock screen", "lock.fill") { setLock(true) }
            }
            big("Stop and save", "stop.fill", .red) { toggleRecording() }
            if recorder.denied {
                Text("Your phone is not sharing its location. Allow location for Campfire in Settings, then tap Start.").font(.footnote).foregroundColor(.red)
            } else {
                if recorder.paused {
                    Text("Paused. The clock and the miles wait until you tap Resume.").font(.footnote).foregroundColor(.secondary)
                }
            }
        }
    }

    // Full screen while recording: one slim line of numbers over the map, and the way back.
    private var widePanel: some View {
        TimelineView(.periodic(from: .now, by: 1)) { moment in
            HStack(spacing: 10) {
                Circle().fill(recorder.paused ? Color.orange : Color.red).frame(width: 10, height: 10)
                Text(String(format: "%.2f mi", recorder.miles)).monospacedDigit()
                Text(trackClock(Int((recorder.pausedAt ?? moment.date).timeIntervalSince(recorder.started ?? moment.date)))).monospacedDigit()
                Text(String(format: "%.0f mph", recorder.mph)).monospacedDigit()
                Spacer(minLength: 0)
                Button { setLock(true) } label: { Image(systemName: "lock.fill").frame(width: 40, height: 36) }
                    .accessibilityLabel("Lock the screen")
                Button { withAnimation { wide = false } } label: { Image(systemName: "arrow.down.right.and.arrow.up.left").frame(width: 40, height: 36) }
                    .accessibilityLabel("Leave full screen")
            }
            .font(.subheadline.weight(.bold))
            .padding(.horizontal, 14).padding(.vertical, 6)
            .background(.regularMaterial)
        }
    }

    // Locked: nothing on the screen answers a touch except a long press on the bar at the bottom.
    private var lockOverlay: some View {
        ZStack(alignment: .bottom) {
            Color.black.opacity(0.001).ignoresSafeArea()      // swallows every tap and drag
            VStack(spacing: 4) {
                Label(unlocking ? "Keep holding…" : "Screen locked", systemImage: unlocking ? "lock.open.fill" : "lock.fill").font(.headline)
                Text("Press and hold here for two seconds to unlock. Recording carries on.").font(.footnote).multilineTextAlignment(.center)
            }
            .foregroundColor(.white)
            .frame(maxWidth: .infinity).padding(.vertical, 14).padding(.horizontal, 16)
            .background(Color.black.opacity(unlocking ? 0.85 : 0.7), in: RoundedRectangle(cornerRadius: 16))
            .padding(.horizontal, 16).padding(.bottom, 24)
            .onLongPressGesture(minimumDuration: 2, perform: { setLock(false) }, onPressingChanged: { unlocking = $0 })
        }
    }

    // While locked the screen stays on, so a mounted phone keeps showing the map.
    private func setLock(_ on: Bool) {
        locked = on
        unlocking = false
        UIApplication.shared.isIdleTimerDisabled = on
    }

    private var idlePanel: some View {
        VStack(alignment: .leading, spacing: 10) {
            signInBanner
            Text("Ready to track").font(.title3.weight(.bold))
            Text("Your track is plotted over BLM land and the known routes as you go.").font(.footnote).foregroundColor(.secondary)
            big("Start tracking", "record.circle", Theme.primary) { toggleRecording() }
            if recorder.denied {
                Text("Your phone is not sharing its location. Allow location for Campfire in Settings, then tap Start.").font(.footnote).foregroundColor(.red)
            }
            if !keptNote.isEmpty { Text(keptNote).font(.footnote).foregroundColor(.secondary) }
        }
    }

    private func trackPanel(_ route: SavedRoute) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            signInBanner
            Button { newName = route.title ?? ""; renaming = true } label: {
                HStack(spacing: 6) {
                    Text(route.name).font(.title3.weight(.bold)).foregroundColor(.primary).lineLimit(1)
                    Image(systemName: "pencil").font(.footnote.weight(.semibold))
                    Spacer(minLength: 0)
                }
            }
            .buttonStyle(.plain)
            tiles([(String(format: "%.2f", route.miles), "miles"), (route.clock, "time"),
                   (route.seconds > 0 ? String(format: "%.1f", route.miles / (route.seconds / 3600)) : "0", "avg mph")])
            if route.pts.count > 1 { big("Replay track", "play.fill", Theme.accent) { replaying = route } }
            HStack(spacing: 8) {
                big("New track", "record.circle", Theme.primary) { toggleRecording(fresh: true) }
                Button { toggleRecording() } label: {
                    Label("Continue", systemImage: "arrow.forward.circle").labelStyle(CenteredLabel()).font(.headline).lineLimit(1)
                        .frame(maxWidth: .infinity).padding(.vertical, 12)
                        .background(Theme.card).foregroundColor(Theme.primary)
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                }
                .buttonStyle(.plain)
            }
            HStack(spacing: 8) {
                if !Site.fullTracking, shareFile != nil, MFMailComposeViewController.canSendMail() {
                    chip("Email", "envelope") {
                        typed = savedEmail
                        purpose = .send
                        mailFiles = shareFile.map { [$0] } ?? []
                        mailSubject = "My track, " + route.name + String(format: " (%.1f miles)", route.miles)
                        addressing = true
                    }
                }
                if let file = shareFile { ShareLink(item: file) { chipLabel("Share", "square.and.arrow.up", Theme.primary) }.buttonStyle(.plain) }
                chip("Info", "info.circle") { detailing = true }
                chip("Delete", "trash", tint: .red) { deleting = true }
            }
        }
    }

    // Every saved track on the map at once.
    private var allPanel: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("All your tracks").font(.title3.weight(.bold))
            tiles([("\(shelf.routes.count)", "tracks"),
                   (String(format: "%.1f", shelf.routes.reduce(0) { $0 + $1.miles }), "miles in all"),
                   (trackClock(Int(shelf.routes.reduce(0) { $0 + $1.seconds })), "time in all")])
            HStack(spacing: 8) {
                big("New track", "record.circle", Theme.primary) { showAll = false; toggleRecording(fresh: true) }
                chip("Done", "xmark") { showAll = false }.frame(width: 64)
            }
        }
    }

    // The second line: marked spots. Top speed and climb are shown on the website.
    private var extras: String {
        let n = recorder.recording ? recorder.marks.count : (shown?.marks?.count ?? 0)
        return n == 1 ? "1 mark" : "\(n) marks"
    }

    private func side(_ title: String, _ symbol: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Label(title, systemImage: symbol).labelStyle(CenteredLabel()).font(.subheadline.weight(.semibold)).lineLimit(1).minimumScaleFactor(0.8)
                .frame(maxWidth: .infinity).padding(.vertical, 12)
                .background(Theme.card).foregroundColor(.primary)
                .clipShape(RoundedRectangle(cornerRadius: 12))
                .overlay(RoundedRectangle(cornerRadius: 12).stroke(Color.black.opacity(0.15)))
        }
        .buttonStyle(.plain)
    }

    // Swipe through your saved tracks along the bottom of the map; each one plots as it comes up.
    private var strip: some View {
        TabView(selection: Binding<UUID?>(get: { shown?.id }, set: { id in open(shelf.routes.first { $0.id == id }) })) {
            // Tapping the first card plots every saved track at once; it used to be a button of its own above the map.
            card("Your tracks", shelf.routes.count == 1 ? "1 saved. Swipe to see it on the map." : "\(shelf.routes.count) saved. Tap for all on the map, or swipe.")
                .contentShape(Rectangle())
                .onTapGesture { if shelf.routes.count > 1 { open(nil); showAll = true } }
                .accessibilityAddTraits(.isButton)
                .tag(UUID?.none)
            ForEach(shelf.routes) { route in
                card(route.name, String(format: "%.2f miles", route.miles) + " · " + route.clock + ((route.marks?.isEmpty ?? true) ? "" : " · \(route.marks?.count ?? 0) marked"))
                    .tag(Optional(route.id))
            }
        }
        .tabViewStyle(.page(indexDisplayMode: .never))
        .frame(height: 70)
        .padding(.bottom, 8)
    }

    private func card(_ title: String, _ line: String) -> some View {
        HStack(spacing: 10) {
            Image(systemName: "chevron.left").foregroundColor(.secondary)
            VStack(alignment: .leading, spacing: 2) {
                Text(title).font(.subheadline.weight(.bold)).lineLimit(1)
                Text(line).font(.footnote).foregroundColor(.secondary).lineLimit(1).minimumScaleFactor(0.8)
            }
            Spacer(minLength: 4)
            Image(systemName: "chevron.right").foregroundColor(.secondary)
        }
        .padding(.horizontal, 14).padding(.vertical, 10)
        .background(.regularMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 14))
        .padding(.horizontal, 14)
    }

    private func key(_ color: Color, _ name: String) -> some View {
        HStack(spacing: 4) {
            Circle().fill(color).frame(width: 8, height: 8)
            Text(name).font(.caption2).foregroundColor(.secondary)
        }
    }

    // Asks where tracks should be mailed. The address is kept on this phone when Remember is on, so it is typed once.
    private var addressSheet: some View {
        NavigationStack {
            Form {
                Section {
                    TextField("", text: $typed).labeled("Your email")
                        .keyboardType(.emailAddress).textInputAutocapitalization(.never).autocorrectionDisabled()
                    if purpose == .send { Toggle("Remember this address", isOn: $remember) }
                } header: {
                    if purpose == .setup { Text("Where should your track backups go?") }
                } footer: {
                    Text(purpose == .setup
                         ? "Each time you stop a track, Mail opens with it attached and this address filled in, so a backup is one tap. The address stays on this phone, and tracks are sent from your own Mail app, not through Campfire."
                         : "The address stays on this phone. The track is sent from your own Mail app, not through Campfire.")
                }
                Section {
                    Button(purpose == .setup ? "Save and start tracking" : "Send") {
                        typed = typed.trimmingCharacters(in: .whitespaces)
                        addressing = false
                        if purpose == .setup {
                            savedEmail = typed
                            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) { toggleRecording() }
                        } else {
                            savedEmail = remember ? typed : ""
                            DispatchQueue.main.asyncAfter(deadline: .now() + 0.6) { mailing = true }
                        }
                    }.buttonStyle(WideButton())
                    .disabled(!typed.contains("@"))
                    if purpose == .setup {
                        Button("Not now") {
                            addressing = false
                            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) { toggleRecording() }
                        }.buttonStyle(WideButton(strong: false))
                    }
                }
            }
            .navigationTitle(purpose == .setup ? "Back up your tracks" : "Where to send it")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) { Button("Cancel") { addressing = false } }
            }
        }
        .presentationDetents([.medium])
    }

    private var routeList: some View {
        NavigationStack {
            List {
                if Site.fullTracking { TrackAccountSection(account: account, shelf: shelf) }
                if shelf.routes.isEmpty {
                    Text("No tracks yet. Tap Start on the tracker, drive or walk, then tap Stop. Each track is saved here.").foregroundColor(.secondary)
                }
                ForEach(shelf.routes) { route in
                    Button {
                        open(route)
                        listing = false
                    } label: {
                        VStack(alignment: .leading, spacing: 2) {
                            Text(route.name).font(.headline).foregroundColor(.primary)
                            Text(String(format: "%.2f miles", route.miles) + " · " + route.clock).font(.subheadline).foregroundColor(.secondary)
                        }
                    }
                }
                .onDelete { rows in
                    for route in rows.map({ shelf.routes[$0] }) {
                        if shown?.id == route.id { open(nil) }
                        shelf.delete(route)
                        account.removed(route.id)
                    }
                    push()
                }
                Section {
                    if !Site.fullTracking, !shelf.routes.isEmpty {
                        Button { backUp() } label: { Label("Back up my tracks by email", systemImage: "envelope.badge").font(.headline) }
                    }
                    if !Site.fullTracking, MFMailComposeViewController.canSendMail() {
                        TextField("", text: $savedEmail).labeled("Backup email")
                            .keyboardType(.emailAddress).textInputAutocapitalization(.never).autocorrectionDisabled()
                        Toggle("Also offer a backup each time I stop a track", isOn: $autoBackup)
                    }
                    Button(Site.fullTracking ? "Load a track from a GPX file" : "Load tracks from a backup file") { importing = true }.buttonStyle(WideButton(strong: false))
                } header: {
                    Text(Site.fullTracking ? "Bring in a track" : "Backup")
                } footer: {
                    Text(Site.fullTracking ? "Tracks from onX, Gaia GPS and other apps load here, and then save to your account like your own." : "Tracks live on this phone only. Back up puts all of them in one file and emails it from your own mail, not through Campfire. To bring them back, open that file from the email and choose this app, or load it here. Tracks from onX, Gaia GPS and other apps load the same way.")
                }
            }
            .fileImporter(isPresented: $importing, allowedContentTypes: [UTType(filenameExtension: "gpx") ?? .xml, .xml]) { result in
                if case .success(let url) = result { take(url) }
            }
            .navigationTitle("My tracks")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) { Button("Done") { listing = false } }
            }
        }
    }
}

// Apple's own Mail composer, already addressed and with the route attached.
struct MailSheet: UIViewControllerRepresentable {
    let to: String
    let subject: String
    let files: [URL]
    @Environment(\.dismiss) private var dismiss

    func makeCoordinator() -> Coordinator { Coordinator(self) }

    func makeUIViewController(context: Context) -> MFMailComposeViewController {
        let mail = MFMailComposeViewController()
        mail.mailComposeDelegate = context.coordinator
        mail.setToRecipients([to])
        mail.setSubject(subject)
        mail.setMessageBody("Recorded with the Off-Road Tracker. To put these tracks back on a phone, open the attached file there and choose the Campfire app. The file also opens in onX, Gaia GPS and Google Earth.", isHTML: false)
        for file in files {
            if let data = try? Data(contentsOf: file) {
                mail.addAttachmentData(data, mimeType: "application/gpx+xml", fileName: file.lastPathComponent)
            }
        }
        return mail
    }

    func updateUIViewController(_ controller: MFMailComposeViewController, context: Context) {}

    final class Coordinator: NSObject, MFMailComposeViewControllerDelegate {
        let parent: MailSheet
        init(_ parent: MailSheet) { self.parent = parent }
        func mailComposeController(_ controller: MFMailComposeViewController, didFinishWith result: MFMailComposeResult, error: Error?) {
            parent.dismiss()
        }
    }
}

// The iPhone share sheet, for phones where Apple Mail is not set up (Gmail and the like appear in it).
struct ActivitySheet: UIViewControllerRepresentable {
    let items: [URL]
    func makeUIViewController(context: Context) -> UIActivityViewController { UIActivityViewController(activityItems: items, applicationActivities: nil) }
    func updateUIViewController(_ controller: UIActivityViewController, context: Context) {}
}

// Names a spot on the track, with a photo if you want one.
struct MarkSheet: View {
    var startWithCamera: Bool
    var onSave: (String, UIImage?) -> Void
    @Environment(\.dismiss) private var dismiss
    @State private var name = ""
    @State private var image: UIImage?
    @State private var shooting = false

    var body: some View {
        NavigationStack {
            Form {
                Section { TextField("", text: $name).labeled("Name of this spot", hint: "Like: Gate, or Camp") }
                Section {
                    if let image { Image(uiImage: image).resizable().scaledToFit().frame(maxHeight: 220) }
                    Button(image == nil ? "Take a photo" : "Take it again") { shooting = true }.buttonStyle(WideButton())
                } footer: {
                    Text("Saved with your track at the place you are standing now.")
                }
            }
            .navigationTitle("Mark this spot")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) { Button("Cancel") { dismiss() } }
                ToolbarItem(placement: .navigationBarTrailing) { Button("Save") { onSave(name, image); dismiss() }.bold() }
            }
        }
        .fullScreenCover(isPresented: $shooting) { CameraPicker(image: $image).ignoresSafeArea() }
        .onAppear { if startWithCamera { shooting = true } }
    }
}

// The camera (or the photo library where there is no camera).
struct CameraPicker: UIViewControllerRepresentable {
    @Binding var image: UIImage?
    @Environment(\.dismiss) private var dismiss

    func makeCoordinator() -> Coordinator { Coordinator(self) }

    func makeUIViewController(context: Context) -> UIImagePickerController {
        let picker = UIImagePickerController()
        picker.sourceType = UIImagePickerController.isSourceTypeAvailable(.camera) ? .camera : .photoLibrary
        picker.delegate = context.coordinator
        return picker
    }

    func updateUIViewController(_ controller: UIImagePickerController, context: Context) {}

    final class Coordinator: NSObject, UIImagePickerControllerDelegate, UINavigationControllerDelegate {
        let parent: CameraPicker
        init(_ parent: CameraPicker) { self.parent = parent }
        func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey: Any]) {
            parent.image = info[.originalImage] as? UIImage
            parent.dismiss()
        }
        func imagePickerControllerDidCancel(_ picker: UIImagePickerController) { parent.dismiss() }
    }
}

// A marked spot opened from the map: its name, its photo and where it is.
struct MarkView: View {
    let mark: TrackMark
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 12) {
                    if let file = mark.photo, let image = UIImage(contentsOfFile: RouteShelf.photos.appendingPathComponent(file).path) {
                        Image(uiImage: image).resizable().scaledToFit().clipShape(RoundedRectangle(cornerRadius: 12))
                    }
                    Text(String(format: "%.5f, %.5f", mark.lat, mark.lon)).font(.footnote.monospacedDigit()).foregroundColor(.secondary).textSelection(.enabled)
                }
                .padding()
            }
            .navigationTitle(mark.name)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .navigationBarTrailing) { Button("Done") { dismiss() } } }
        }
        .presentationDetents([.medium, .large])
    }
}
