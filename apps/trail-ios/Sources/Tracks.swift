import Foundation
import CoreLocation
import UIKit

struct TrackPoint: Codable {
    let lat: Double
    let lon: Double
    let ele: Double
    let t: Date
    var coordinate: CLLocationCoordinate2D { CLLocationCoordinate2D(latitude: lat, longitude: lon) }
}

struct Track: Codable, Identifiable {
    var id = UUID()
    var name: String
    var started: Date
    var miles: Double
    var points: [TrackPoint]
    var marks: [Waypoint]? = nil      // spots marked while recording
    var maxMph: Double? = nil
    var climb: Double? = nil          // metres climbed
    var seconds: Double? = nil        // time recording, not counting pauses
    var edited: Double? = nil         // when it was last changed, so the newer copy wins between phones

    var time: String {
        var s = seconds ?? 0
        if seconds == nil, let a = points.first?.t, let b = points.last?.t { s = b.timeIntervalSince(a) }
        return clockText(Int(s))
    }
}

func clockText(_ s: Int) -> String {
    s >= 3600 ? String(format: "%d:%02d:%02d", s / 3600, (s % 3600) / 60, s % 60) : String(format: "%d:%02d", s / 60, s % 60)
}

struct Waypoint: Codable, Identifiable, Equatable {
    var id = UUID()
    var name: String
    var lat: Double
    var lon: Double
    var t: Date? = nil
    var photo: String? = nil          // file name of its picture in the photos folder
    var coordinate: CLLocationCoordinate2D { CLLocationCoordinate2D(latitude: lat, longitude: lon) }
}

// Pictures taken with a mark, shrunk and kept in Documents/photos.
enum Photos {
    static let folder: URL = {
        let url = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0].appendingPathComponent("photos")
        try? FileManager.default.createDirectory(at: url, withIntermediateDirectories: true)
        return url
    }()
    // Shrunk to 1600 points on the long side: sharp enough to look at, small enough to keep hundreds.
    static func save(_ photo: UIImage) -> String? {
        let scale = min(1, 1600 / max(photo.size.width, photo.size.height))
        let size = CGSize(width: photo.size.width * scale, height: photo.size.height * scale)
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        let small = UIGraphicsImageRenderer(size: size, format: format).image { _ in photo.draw(in: CGRect(origin: .zero, size: size)) }
        let name = UUID().uuidString + ".jpg"
        guard let data = small.jpegData(compressionQuality: 0.75), (try? data.write(to: folder.appendingPathComponent(name))) != nil else { return nil }
        return name
    }
    static func image(_ name: String?) -> UIImage? { name.flatMap { UIImage(contentsOfFile: folder.appendingPathComponent($0).path) } }
}

// Records a track from the phone's GPS. It keeps going with the screen off because the app declares the location
// background mode; iOS shows its blue location indicator while that is happening.
final class Tracker: NSObject, ObservableObject, CLLocationManagerDelegate {
    @Published var recording = false
    @Published var paused = false
    @Published var points: [TrackPoint] = []
    @Published var miles = 0.0
    @Published var clock = "0:00"
    @Published var elevationText = ""
    @Published var mph = 0.0
    @Published var maxMph = 0.0
    @Published var climb = 0.0               // metres
    @Published var marks: [Waypoint] = []
    @Published var note = ""
    @Published var heading: Double?          // which way the top of the phone points, degrees from north
    private let manager = CLLocationManager()
    private var started = Date()
    private var pausedAt: Date?
    private var lastHigh: Double?
    private var joining = false              // the next point joins after a pause or a continued track, so the gap is not distance
    private var last: CLLocation?
    private var timer: Timer?
    private var trackID = UUID()
    private var keptName: String?        // the name of a saved track being continued
    private var unsaved = 0
    // A copy of the recording in progress. If the app is closed before Stop, the next launch saves it as a track.
    static let draftFile = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0].appendingPathComponent("draft.json")

    override init() {
        super.init()
        manager.delegate = self
        manager.desiredAccuracy = kCLLocationAccuracyBest
        manager.distanceFilter = 5
        manager.activityType = .otherNavigation
        manager.pausesLocationUpdatesAutomatically = false
        NotificationCenter.default.addObserver(forName: UIApplication.didEnterBackgroundNotification, object: nil, queue: .main) { [weak self] _ in
            self?.writeDraft()
        }
    }

    // Starts a new track, or carries on a saved one when it is passed in.
    func start(from track: Track? = nil) {
        let status = manager.authorizationStatus
        if status == .denied || status == .restricted {
            note = "Location is off for this app. Turn it on in Settings to record."
            return
        }
        if status == .notDetermined { manager.requestWhenInUseAuthorization() }
        points = track?.points ?? []
        miles = track?.miles ?? 0
        marks = track?.marks ?? []
        maxMph = track?.maxMph ?? 0
        climb = track?.climb ?? 0
        mph = 0
        lastHigh = nil
        paused = false
        pausedAt = nil
        joining = track != nil
        last = nil
        trackID = track?.id ?? UUID()
        keptName = track?.name
        unsaved = 0
        // The clock carries on from the time already recorded.
        var earlier = track?.seconds ?? 0
        if track?.seconds == nil, let a = track?.points.first?.t, let b = track?.points.last?.t { earlier = b.timeIntervalSince(a) }
        started = Date().addingTimeInterval(-earlier)
        clock = "0:00"
        elevationText = ""
        note = ""
        recording = true
        manager.allowsBackgroundLocationUpdates = true
        manager.showsBackgroundLocationIndicator = true
        manager.startUpdatingLocation()
        manager.headingFilter = 5
        manager.startUpdatingHeading()
        LiveStatus.begin(started: started, miles: miles)
        timer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { [weak self] _ in self?.tick() }
    }

    // Ends the recording. Returns nil when it is too short to be worth keeping.
    func stop() -> Track? {
        if paused, let since = pausedAt { started = started.addingTimeInterval(Date().timeIntervalSince(since)) }
        let seconds = Date().timeIntervalSince(started)
        paused = false
        pausedAt = nil
        mph = 0
        manager.stopUpdatingLocation()
        manager.stopUpdatingHeading()
        heading = nil
        LiveStatus.clear()
        manager.allowsBackgroundLocationUpdates = false
        timer?.invalidate()
        timer = nil
        recording = false
        let kept = points
        points = []
        try? FileManager.default.removeItem(at: Tracker.draftFile)
        guard kept.count > 1 else {
            note = "Nothing recorded: the phone had no GPS fix yet."
            return nil
        }
        note = String(format: "Saved %.2f mi", miles)
        let done = snapshot(kept, seconds: seconds)
        marks = []
        return done
    }

    func locationManager(_ manager: CLLocationManager, didUpdateHeading new: CLHeading) {
        heading = new.trueHeading >= 0 ? new.trueHeading : new.magneticHeading
    }

    // Straight-line distance and compass direction from where you are back to where this track began.
    var backToStart: (miles: Double, bearing: Double)? {
        guard points.count > 1, let a = points.first, let b = points.last else { return nil }
        let here = CLLocation(latitude: b.lat, longitude: b.lon), start = CLLocation(latitude: a.lat, longitude: a.lon)
        let lat1 = b.lat * .pi / 180, lat2 = a.lat * .pi / 180, dLon = (a.lon - b.lon) * .pi / 180
        let y = sin(dLon) * cos(lat2), x = cos(lat1) * sin(lat2) - sin(lat1) * cos(lat2) * cos(dLon)
        let bearing = (atan2(y, x) * 180 / .pi + 360).truncatingRemainder(dividingBy: 360)
        return (start.distance(from: here) / 1609.344, bearing)
    }

    // Lunch stop: the clock and the miles wait until Resume.
    func pause() {
        guard recording, !paused else { return }
        manager.stopUpdatingLocation()
        paused = true
        pausedAt = Date()
        mph = 0
        LiveStatus.update(started: started, miles: miles, paused: true, clock: clock, now: true)
        writeDraft()
    }

    func resume() {
        guard recording, paused else { return }
        if let since = pausedAt { started = started.addingTimeInterval(Date().timeIntervalSince(since)) }
        paused = false
        pausedAt = nil
        joining = true
        manager.startUpdatingLocation()
        LiveStatus.update(started: started, miles: miles, paused: false, clock: clock, now: true)
    }

    // Marks where you are now: a gate, a camp, a turn worth remembering. Kept with the track and as a waypoint.
    func mark(_ name: String, photo: UIImage?) -> Waypoint? {
        guard let here = manager.location?.coordinate ?? points.last?.coordinate else { return nil }
        let file = photo.flatMap { Photos.save($0) }
        let label = name.trimmingCharacters(in: .whitespaces)
        let made = Waypoint(name: label.isEmpty ? (file == nil ? "Mark \(marks.count + 1)" : "Photo \(marks.count + 1)") : label,
                            lat: here.latitude, lon: here.longitude, t: Date(), photo: file)
        marks.append(made)
        writeDraft()
        return made
    }

    private func snapshot(_ kept: [TrackPoint], seconds: Double? = nil) -> Track {
        let begun = kept.first?.t ?? started
        return Track(id: trackID, name: keptName ?? "Track " + begun.formatted(date: .abbreviated, time: .shortened), started: begun, miles: miles, points: kept,
                     marks: marks.isEmpty ? nil : marks, maxMph: maxMph, climb: climb, seconds: seconds ?? Date().timeIntervalSince(started))
    }

    private func writeDraft() {
        guard recording, points.count > 1 else { return }
        unsaved = 0
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        if let data = try? encoder.encode(snapshot(points)) { try? data.write(to: Tracker.draftFile, options: .atomic) }
    }

    private func tick() {
        guard !paused else { return }
        clock = clockText(Int(Date().timeIntervalSince(started)))
    }

    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        guard recording, !paused else { return }
        for place in locations where place.horizontalAccuracy >= 0 && place.horizontalAccuracy <= 50 {
            if place.speed >= 0 { mph = place.speed * 2.23694; maxMph = max(maxMph, mph) }
            if place.verticalAccuracy > 0 {
                // A climb counts only once it passes 3 metres, so GPS jitter on flat ground adds nothing.
                if let high = lastHigh {
                    if place.altitude - high > 3 { climb += place.altitude - high; lastHigh = place.altitude }
                    else if high - place.altitude > 3 { lastHigh = place.altitude }
                } else { lastHigh = place.altitude }
            }
            // A fix that would need more than 200 mph to reach is a GPS glitch: the track picks up from it, but the gap adds no miles.
            if let last, place.distance(from: last) > 90 * max(place.timestamp.timeIntervalSince(last.timestamp), 1) { joining = true }
            if let last, !joining { miles += place.distance(from: last) / 1609.344 }
            joining = false
            last = place
            unsaved += 1
            points.append(TrackPoint(lat: place.coordinate.latitude, lon: place.coordinate.longitude, ele: place.altitude, t: place.timestamp))
            elevationText = String(format: "%.0f ft", place.altitude * 3.28084)
        }
        LiveStatus.update(started: started, miles: miles, paused: false, clock: clock)
        if unsaved >= 25 { writeDraft() }
    }

    func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {}

    func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        let status = manager.authorizationStatus
        if recording && (status == .denied || status == .restricted) {
            _ = stop()
            note = "Location is off for this app. Turn it on in Settings to record."
        }
    }
}

// Saved tracks and waypoints, kept as two JSON files in the app's Documents folder on the phone.
final class Store: ObservableObject {
    @Published var tracks: [Track] = []
    @Published var waypoints: [Waypoint] = []
    private let folder = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
    private var tracksFile: URL { folder.appendingPathComponent("tracks.json") }
    private var waypointsFile: URL { folder.appendingPathComponent("waypoints.json") }

    init() {
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        if let data = try? Data(contentsOf: tracksFile), let saved = try? decoder.decode([Track].self, from: data) { tracks = saved }
        if let data = try? Data(contentsOf: waypointsFile), let saved = try? decoder.decode([Waypoint].self, from: data) { waypoints = saved }
        // A recording that was cut short (the app was closed before Stop) is kept as a track.
        if let data = try? Data(contentsOf: Tracker.draftFile), let cut = try? decoder.decode(Track.self, from: data) {
            try? FileManager.default.removeItem(at: Tracker.draftFile)
            if cut.points.count > 1 { add(track: cut) }
        }
    }

    private func save() {
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        if let data = try? encoder.encode(tracks) { try? data.write(to: tracksFile, options: .atomic) }
        if let data = try? encoder.encode(waypoints) { try? data.write(to: waypointsFile, options: .atomic) }
    }

    func rename(_ track: Track, to name: String) {
        guard let i = tracks.firstIndex(where: { $0.id == track.id }), !name.trimmingCharacters(in: .whitespaces).isEmpty else { return }
        tracks[i].name = name.trimmingCharacters(in: .whitespaces)
        tracks[i].edited = Date().timeIntervalSince1970
        save()
    }

    func delete(_ track: Track) { Account.removed(track.id); forget(track) }
    // Dropped from this phone only: the account already knows it is gone.
    func forget(_ track: Track) { tracks.removeAll { $0.id == track.id }; save() }

    // Brings a GPX file in: a backup coming home, or a track from onX, Gaia GPS and the like. Tracks already here are skipped.
    func importGPX(_ url: URL) -> (tracks: Int, waypoints: Int) {
        let (found, pins) = GPXReader.read(url)
        var newTracks = 0, newPins = 0
        for t in found where !tracks.contains(where: { abs($0.started.timeIntervalSince(t.started)) < 1 && $0.points.count == t.points.count }) {
            tracks.append(t); newTracks += 1
        }
        // A backup lists the spots marked on a track as waypoints too; those already sit under their track, so they are not added twice.
        let marked = tracks.flatMap { $0.marks ?? [] }
        for p in pins where !(waypoints + marked).contains(where: { abs($0.lat - p.lat) < 0.000001 && abs($0.lon - p.lon) < 0.000001 && $0.name == p.name }) {
            waypoints.append(p); newPins += 1
        }
        tracks.sort { $0.started > $1.started }
        save()
        return (newTracks, newPins)
    }

    // Made-up tracks for the build machine's photos of the Trips screen. Never saved.
    static func samples() -> [Track] {
        let day = 86_400.0
        return [(0.0, 9.4, "Plomosa Road loop"), (6, 14.2, "Dripping Springs"), (19, 6.1, "Tyson Wash"), (40, 22.8, "Dome Rock ridge")].map { (item: (Double, Double, String)) -> Track in
            let (ago, miles, name) = item
            let begun = Date().addingTimeInterval(-ago * day - 7200)
            let pts = (0..<240).map { i -> TrackPoint in
                let f = Double(i) / 239
                return TrackPoint(lat: 33.652 + f * 0.05 + sin(f * 9 + ago) * 0.006, lon: -114.245 + f * 0.06 + cos(f * 7 + ago) * 0.006,
                                  ele: 270 + sin(f * 6 + ago) * 60 + f * 140 + sin(f * 40) * 6, t: begun.addingTimeInterval(f * miles * 300))
            }
            return Track(name: name, started: begun, miles: miles, points: pts,
                         marks: [Waypoint(name: "Gate", lat: pts[80].lat, lon: pts[80].lon, t: pts[80].t), Waypoint(name: "Camp", lat: pts[180].lat, lon: pts[180].lon, t: pts[180].t)],
                         maxMph: 24, climb: 310, seconds: miles * 300)
        }
    }

    // Every track and waypoint in one file: the backup.
    func backupFile() -> URL? {
        let day = DateFormatter()
        day.dateFormat = "yyyy-MM-dd"
        return Store.writeGPX(tracks: tracks, waypoints: waypoints, named: "Field Guide backup " + day.string(from: Date()))
    }

    // A continued track replaces its earlier self.
    func add(track: Track, stamp: Bool = true) {
        var kept = track
        if stamp { kept.edited = Date().timeIntervalSince1970 }
        tracks.removeAll { $0.id == kept.id }
        tracks.insert(kept, at: 0)
        save()
    }
    func add(waypoint: Waypoint) { waypoints.append(waypoint); save() }
    // Extra marked spots on a saved track, in time order.
    func add(marks: [Waypoint], to track: Track) {
        guard let i = tracks.firstIndex(where: { $0.id == track.id }), !marks.isEmpty else { return }
        tracks[i].marks = ((tracks[i].marks ?? []) + marks).sorted { ($0.t ?? .distantPast) < ($1.t ?? .distantPast) }
        tracks[i].edited = Date().timeIntervalSince1970
        save()
    }
    func removeTracks(at offsets: IndexSet) { for i in offsets.sorted(by: >) { Account.removed(tracks[i].id); tracks.remove(at: i) }; save() }
    func removeWaypoints(at offsets: IndexSet) { for i in offsets.sorted(by: >) { waypoints.remove(at: i) }; save() }

    // A GPX copy of a track for sharing, written to the temporary folder. Its marks go in as waypoints.
    // GPX is the common format for tracks: onX, Gaia GPS, Google Earth and most GPS units open it.
    func gpxFile(for track: Track) -> URL? {
        Store.writeGPX(tracks: [track], waypoints: track.marks ?? [], named: track.name)
    }

    static func writeGPX(tracks: [Track], waypoints: [Waypoint], named name: String) -> URL? {
        let stamp = ISO8601DateFormatter()
        let safeText = { (t: String) in t.replacingOccurrences(of: "&", with: "&amp;").replacingOccurrences(of: "<", with: "&lt;").replacingOccurrences(of: ">", with: "&gt;") }
        var text = "<?xml version=\"1.0\" encoding=\"UTF-8\"?>\n<gpx version=\"1.1\" creator=\"TrailApp\" xmlns=\"http://www.topografix.com/GPX/1/1\">\n"
        var seen = Set<UUID>()
        for w in waypoints + tracks.flatMap({ $0.marks ?? [] }) where !seen.contains(w.id) {
            seen.insert(w.id)
            text += String(format: "<wpt lat=\"%.6f\" lon=\"%.6f\"><name>", w.lat, w.lon) + safeText(w.name) + "</name>"
            if let t = w.t { text += "<time>" + stamp.string(from: t) + "</time>" }
            text += "</wpt>\n"
        }
        for track in tracks {
            text += "<trk><name>" + safeText(track.name) + "</name><trkseg>\n"
            for p in track.points {
                text += String(format: "<trkpt lat=\"%.6f\" lon=\"%.6f\"><ele>%.1f</ele><time>", p.lat, p.lon, p.ele) + stamp.string(from: p.t) + "</time></trkpt>\n"
            }
            text += "</trkseg></trk>\n"
        }
        text += "</gpx>\n"
        let safe = name.replacingOccurrences(of: "/", with: "-").replacingOccurrences(of: ":", with: ".")
        let file = FileManager.default.temporaryDirectory.appendingPathComponent(safe + ".gpx")
        do { try text.write(to: file, atomically: true, encoding: .utf8); return file } catch { return nil }
    }
}

// Reads a GPX file (a backup from this app, or a track from onX, Gaia GPS and the like) into tracks and waypoints.
final class GPXReader: NSObject, XMLParserDelegate {
    private var pts: [TrackPoint] = []
    private var tracks: [(String, [TrackPoint])] = []
    private var trackName = ""
    private var inTrack = false
    private var cur: (lat: Double, lon: Double, ele: Double, t: Date?)?
    private var pin: Waypoint?
    private var pins: [Waypoint] = []
    private var text = ""
    private static let stamp = ISO8601DateFormatter()
    private static let fraction: ISO8601DateFormatter = {
        let f = ISO8601DateFormatter()
        f.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        return f
    }()
    private static func date(_ s: String) -> Date? { stamp.date(from: s) ?? fraction.date(from: s) }

    static func read(_ url: URL) -> ([Track], [Waypoint]) {
        let scoped = url.startAccessingSecurityScopedResource()
        defer { if scoped { url.stopAccessingSecurityScopedResource() } }
        guard let data = try? Data(contentsOf: url) else { return ([], []) }
        let reader = GPXReader()
        let parser = XMLParser(data: data)
        parser.delegate = reader
        parser.parse()
        if reader.pts.count > 1 { reader.tracks.append(("", reader.pts)) }
        var out: [Track] = []
        var used = Set<UUID>()
        for (name, pts) in reader.tracks {
            var meters = 0.0
            for i in 1..<pts.count {
                meters += CLLocation(latitude: pts[i - 1].lat, longitude: pts[i - 1].lon).distance(from: CLLocation(latitude: pts[i].lat, longitude: pts[i].lon))
            }
            let begun = pts.first?.t ?? Date()
            // Marks recorded during this track's time go back with it.
            let mine = reader.pins.filter { p in p.t.map { $0 >= begun && $0 <= (pts.last?.t ?? begun) } ?? false }
            used.formUnion(mine.map { $0.id })
            out.append(Track(name: name.isEmpty ? "Track " + begun.formatted(date: .abbreviated, time: .shortened) : name,
                             started: begun, miles: meters / 1609.344, points: pts, marks: mine.isEmpty ? nil : mine,
                             seconds: (pts.last?.t ?? begun).timeIntervalSince(begun)))
        }
        // Marks that went back to a track are not listed again as loose waypoints.
        return (out, reader.pins.filter { !used.contains($0.id) })
    }

    func parser(_ parser: XMLParser, didStartElement elementName: String, namespaceURI: String?, qualifiedName qName: String?, attributes attributeDict: [String: String] = [:]) {
        text = ""
        if elementName == "trk" || elementName == "rte" { inTrack = true; trackName = "" }
        if elementName == "trkpt" || elementName == "rtept", let lat = Double(attributeDict["lat"] ?? ""), let lon = Double(attributeDict["lon"] ?? "") {
            cur = (lat, lon, 0, nil)
        }
        if elementName == "wpt", let lat = Double(attributeDict["lat"] ?? ""), let lon = Double(attributeDict["lon"] ?? "") {
            pin = Waypoint(name: "Waypoint", lat: lat, lon: lon)
        }
    }

    func parser(_ parser: XMLParser, foundCharacters string: String) { text += string }

    func parser(_ parser: XMLParser, didEndElement elementName: String, namespaceURI: String?, qualifiedName qName: String?) {
        let value = text.trimmingCharacters(in: .whitespacesAndNewlines)
        if elementName == "trk" || elementName == "rte" {
            if pts.count > 1 { tracks.append((trackName, pts)) }
            pts = []
            inTrack = false
            return
        }
        if pin != nil {
            if elementName == "name", !value.isEmpty { pin?.name = value }
            if elementName == "time" { pin?.t = GPXReader.date(value) }
            if elementName == "wpt" { if let done = pin { pins.append(done) }; pin = nil }
            return
        }
        if cur == nil, inTrack, elementName == "name" { trackName = value }
        guard cur != nil else { return }
        if elementName == "ele" { cur?.ele = Double(value) ?? 0 }
        else if elementName == "time" { cur?.t = GPXReader.date(value) }
        else if elementName == "trkpt" || elementName == "rtept" {
            if let c = cur { pts.append(TrackPoint(lat: c.lat, lon: c.lon, ele: c.ele, t: c.t ?? Date(timeIntervalSince1970: 0))) }
            cur = nil
        }
    }
}
