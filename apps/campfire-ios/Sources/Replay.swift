import SwiftUI
import MapKit
import Combine

// A saved track measured once for the replay: how far along each point is, and the speed and elevation there, evened out
// over a few points the same way the website does it.
struct ReplayTrack {
    let points: [CLLocationCoordinate2D]
    let along: [Double]            // metres from the start
    let mph: [Double]?             // nil when the track has no times, such as one drawn in another app
    let feet: [Double]?            // nil when the track has no elevation
    let low: Double, high: Double
    let bands: [Int]
    let stops: [(at: Double, mark: TrackMark)]      // marked spots, by how far along they are, 0 to 1

    var length: Double { along.last ?? 0 }
    var miles: Double { length / 1609.344 }
    // Short tracks get 12 seconds, long ones up to 45.
    var runTime: Double { max(12, min(45, 9 + miles * 0.8)) }

    init(_ route: SavedRoute) {
        let p = route.pts.filter { $0.count > 1 }, n = p.count
        var along = [Double](repeating: 0, count: n), raw = [Double?](repeating: nil, count: n), timed = 0
        for i in stride(from: 1, to: n, by: 1) {
            let d = CLLocation(latitude: p[i][0], longitude: p[i][1]).distance(from: CLLocation(latitude: p[i - 1][0], longitude: p[i - 1][1]))
            along[i] = along[i - 1] + d
            if p[i].count > 3, p[i - 1].count > 3 {
                let s = p[i][3] - p[i - 1][3]
                if s > 0, s < 180 { raw[i] = min(120, d / s * 2.23694); timed += 1 }
            }
        }
        func even(_ i: Int, _ reach: Int, _ from: Int, _ value: (Int) -> Double?) -> Double {
            let first = max(from, i - reach), last = max(first, min(n - 1, i + reach))
            let near: [Double] = (first...last).compactMap(value)
            return near.isEmpty ? 0 : near.reduce(0, +) / Double(near.count)
        }
        let up: [Double] = p.indices.map { i in even(i, 2, 0, { k in p[k].count > 2 ? p[k][2] : 0 }) * 3.28084 }
        let low = up.min() ?? 0, high = up.max() ?? 0
        self.low = low
        self.high = high
        self.points = p.map { CLLocationCoordinate2D(latitude: $0[0], longitude: $0[1]) }
        self.along = along
        self.mph = n > 1 && timed * 2 >= n - 1 ? p.indices.map { i in even(i, 3, 1, { k in raw[k] }) } : nil
        self.feet = high - low > 3 ? up : nil
        self.bands = route.speedBands
        let total = along.last ?? 0
        self.stops = (route.marks ?? []).compactMap { mark in
            let nearest = p.indices.min { a, b in
                let da = pow(p[a][0] - mark.lat, 2) + pow(p[a][1] - mark.lon, 2) * 0.69
                let db = pow(p[b][0] - mark.lat, 2) + pow(p[b][1] - mark.lon, 2) * 0.69
                return da < db
            }
            guard let i = nearest, total > 0 else { return nil }
            return (at: along[i] / total, mark: mark)
        }.sorted { $0.at < $1.at }
    }

    struct Spot { let place: CLLocationCoordinate2D; let miles: Double; let mph: Double; let feet: Double }

    // Where the rider is at a fraction of the way along.
    func spot(_ f: Double) -> Spot {
        let d = length * min(1, max(0, f))
        var a = 0, b = points.count - 1
        while b - a > 1 { let m = (a + b) / 2; if along[m] <= d { a = m } else { b = m } }
        let gap = along[b] - along[a], k = gap > 0 ? min(1, (d - along[a]) / gap) : 0
        func mix(_ x: Double, _ y: Double) -> Double { x + (y - x) * k }
        return Spot(place: CLLocationCoordinate2D(latitude: mix(points[a].latitude, points[b].latitude), longitude: mix(points[a].longitude, points[b].longitude)),
                    miles: d / 1609.344, mph: mph.map { mix($0[a], $0[b]) } ?? 0, feet: feet.map { mix($0[a], $0[b]) } ?? 0)
    }
}

// Moves the replay along, frame by frame, and waits a moment at every photo and marked spot.
final class ReplayEngine: NSObject, ObservableObject {
    let track: ReplayTrack
    @Published private(set) var at = 0.0            // 0 to 1
    @Published private(set) var playing = false
    @Published private(set) var showing: TrackMark?
    private var link: CADisplayLink?
    private var last = 0.0, wait = 0.0
    private var ahead: [(at: Double, mark: TrackMark)] = []

    init(_ route: SavedRoute) { track = ReplayTrack(route) }

    func play() {
        guard !playing, track.points.count > 1 else { return }
        if at >= 1 { at = 0 }
        ahead = track.stops.filter { at == 0 ? true : $0.at > at + 0.002 }
        wait = 0
        last = 0
        showing = nil
        playing = true
        let link = CADisplayLink(target: self, selector: #selector(step(_:)))
        link.preferredFrameRateRange = CAFrameRateRange(minimum: 20, maximum: 60, preferred: 30)
        link.add(to: .main, forMode: .common)
        self.link = link
    }

    func pause() {
        link?.invalidate()        // the link holds on to this object until it is stopped
        link = nil
        playing = false
    }

    func seek(_ f: Double) {
        pause()
        showing = nil
        at = min(1, max(0, f))
    }

    @objc private func step(_ link: CADisplayLink) {
        let passed = last == 0 ? 0 : min(0.1, link.timestamp - last)
        last = link.timestamp
        if wait > 0 {
            wait -= passed
            if wait <= 0 { showing = nil }
            return
        }
        at = min(1, at + passed / track.runTime)
        if let next = ahead.first, at >= next.at {
            ahead.removeFirst()
            showing = next.mark
            wait = next.mark.photo == nil ? 1.8 : 2.6
            return
        }
        if at >= 1 { pause() }
    }
}

// The rig that drives the line. Changing its coordinate moves it on the map by itself.
final class ReplayRider: NSObject, MKAnnotation {
    @objc dynamic var coordinate: CLLocationCoordinate2D
    init(_ place: CLLocationCoordinate2D) { coordinate = place }
}

struct ReplayMap: UIViewRepresentable {
    let engine: ReplayEngine
    let marks: [TrackMark]
    let satellite: Bool
    let onMark: (UUID) -> Void

    func makeCoordinator() -> Coordinator { Coordinator(self) }

    func makeUIView(context: Context) -> MKMapView {
        let map = MKMapView()
        let track = engine.track, c = context.coordinator
        map.delegate = c
        map.showsScale = true
        map.mapType = satellite ? .hybrid : .standard
        guard let first = track.points.first, let last = track.points.last, track.points.count > 1 else { return map }
        let halo = MKPolyline(coordinates: track.points, count: track.points.count)
        halo.title = "speedhalo"
        map.addOverlay(halo, level: .aboveLabels)
        if track.bands.count == track.points.count {
            var from = 0, now = track.bands[1]
            for i in 1..<track.points.count {
                let next = i < track.points.count - 1 ? track.bands[i + 1] : -1
                if next != now {
                    let piece = Array(track.points[from...i]), part = MKPolyline(coordinates: piece, count: piece.count)
                    part.title = "speed\(now)"
                    map.addOverlay(part, level: .aboveLabels)
                    from = i
                    now = next
                }
            }
        } else {
            let line = MKPolyline(coordinates: track.points, count: track.points.count)
            line.title = "plain"
            map.addOverlay(line, level: .aboveLabels)
        }
        map.addAnnotation(TrackEnd(first, start: true))
        map.addAnnotation(TrackEnd(last, start: false))
        map.addAnnotations(marks.map { TrackSpot($0) })
        map.addAnnotation(c.rider)
        map.setVisibleMapRect(halo.boundingMapRect, edgePadding: UIEdgeInsets(top: 60, left: 40, bottom: 40, right: 40), animated: false)
        c.box = halo.boundingMapRect
        c.watch(map)
        return map
    }

    func updateUIView(_ map: MKMapView, context: Context) {
        context.coordinator.parent = self
        let kind: MKMapType = satellite ? .hybrid : .standard
        if map.mapType != kind { map.mapType = kind }
        // The first size the map is given is the real one: show the whole track in it.
        if !context.coordinator.fitted, map.bounds.width > 0, !context.coordinator.box.isNull {
            context.coordinator.fitted = true
            map.setVisibleMapRect(context.coordinator.box, edgePadding: UIEdgeInsets(top: 60, left: 40, bottom: 40, right: 40), animated: false)
        }
    }

    final class Coordinator: NSObject, MKMapViewDelegate {
        var parent: ReplayMap
        let rider: ReplayRider
        var box = MKMapRect.null
        var fitted = false
        private var bag: AnyCancellable?

        init(_ parent: ReplayMap) {
            self.parent = parent
            rider = ReplayRider(parent.engine.track.points.first ?? Region.current.centre)
        }

        // Follows the replay straight from the engine, so the map is not rebuilt for every frame.
        func watch(_ map: MKMapView) {
            let engine = parent.engine
            bag = engine.$at.sink { [weak self, weak map, weak engine] f in
                guard let self, let map, let engine else { return }
                let place = engine.track.spot(f).place
                self.rider.coordinate = place
                let p = map.convert(place, toPointTo: map)
                if map.bounds.width > 0, !map.bounds.insetBy(dx: map.bounds.width * 0.08, dy: map.bounds.height * 0.1).contains(p) {
                    map.setCenter(place, animated: !UIAccessibility.isReduceMotionEnabled && engine.playing)
                }
            }
        }

        func mapView(_ mapView: MKMapView, rendererFor overlay: MKOverlay) -> MKOverlayRenderer {
            guard let line = overlay as? MKPolyline else { return MKOverlayRenderer(overlay: overlay) }
            let r = MKPolylineRenderer(polyline: line), title = line.title ?? ""
            let band = title.hasPrefix("speed") ? Int(title.dropFirst(5)) : nil
            let shade: UIColor = band.map { speedColors[min(max(0, $0), speedColors.count - 1)] } ?? UIColor.black
            r.strokeColor = title == "speedhalo" ? UIColor.white : shade
            r.lineWidth = title == "speedhalo" ? 8 : 5
            r.lineCap = .round
            r.lineJoin = .round
            return r
        }

        func mapView(_ mapView: MKMapView, viewFor annotation: MKAnnotation) -> MKAnnotationView? {
            if annotation is ReplayRider {
                let view = MKAnnotationView(annotation: annotation, reuseIdentifier: "rider")
                view.image = UIGraphicsImageRenderer(size: CGSize(width: 40, height: 40)).image { ctx in
                    UIColor.white.setFill()
                    ctx.cgContext.fillEllipse(in: CGRect(x: 0, y: 0, width: 40, height: 40))
                    UIColor(red: 1, green: 0.70, blue: 0.36, alpha: 1).setFill()
                    ctx.cgContext.fillEllipse(in: CGRect(x: 3, y: 3, width: 34, height: 34))
                    let look = UIImage.SymbolConfiguration(pointSize: 17, weight: .bold)
                    if let car = UIImage(systemName: "car.fill", withConfiguration: look)?.withTintColor(UIColor(red: 0.11, green: 0.10, blue: 0.13, alpha: 1), renderingMode: .alwaysOriginal) {
                        car.draw(at: CGPoint(x: 20 - car.size.width / 2, y: 20 - car.size.height / 2))
                    }
                }
                view.displayPriority = .required
                view.zPriority = .max
                view.isEnabled = false
                return view
            }
            let view = mapView.dequeueReusableAnnotationView(withIdentifier: "spot") as? MKMarkerAnnotationView ?? MKMarkerAnnotationView(annotation: annotation, reuseIdentifier: "spot")
            view.annotation = annotation
            view.displayPriority = .required
            if let end = annotation as? TrackEnd {
                view.markerTintColor = end.start ? .systemGreen : UIColor(red: 0.86, green: 0.15, blue: 0.15, alpha: 1)
                view.glyphImage = UIImage(systemName: end.start ? "flag.fill" : "flag.checkered")
            } else if let spot = annotation as? TrackSpot {
                view.markerTintColor = .systemPurple
                view.glyphImage = UIImage(systemName: spot.hasPhoto ? "camera.fill" : "mappin")
            }
            return view
        }

        func mapView(_ mapView: MKMapView, didSelect view: MKAnnotationView) {
            if let spot = view.annotation as? TrackSpot {
                mapView.deselectAnnotation(spot, animated: false)
                parent.onMark(spot.id)
            }
        }
    }
}

// Elevation as a filled hill, speed as a dashed line, and a pin where the replay is. Slide a finger along it to look around.
struct ReplayChart: View {
    let track: ReplayTrack
    let at: Double
    let seek: (Double) -> Void

    var body: some View {
        GeometryReader { box in
            Canvas { ctx, size in
                let w = Double(size.width), base = Double(size.height) - 4, top = 14.0, n = max(40, Int(w / 3))
                let spots = (0...n).map { track.spot(Double($0) / Double(n)) }
                func line(_ value: (ReplayTrack.Spot) -> Double, _ low: Double, _ span: Double) -> Path {
                    var p = Path()
                    for (i, s) in spots.enumerated() {
                        let q = CGPoint(x: Double(i) / Double(n) * w, y: base - (value(s) - low) / span * (base - top))
                        if i == 0 { p.move(to: q) } else { p.addLine(to: q) }
                    }
                    return p
                }
                if track.feet != nil {
                    let hill = line({ $0.feet }, track.low, max(120, track.high - track.low))
                    var fill = hill
                    fill.addLine(to: CGPoint(x: w, y: base + 4)); fill.addLine(to: CGPoint(x: 0, y: base + 4)); fill.closeSubpath()
                    ctx.fill(fill, with: .color(Theme.primary.opacity(0.18)))
                    ctx.stroke(hill, with: .color(Theme.primary), style: StrokeStyle(lineWidth: 2.5, lineJoin: .round))
                }
                if track.mph != nil {
                    let fastest = max(20, spots.map { $0.mph }.max() ?? 20)
                    ctx.stroke(line({ $0.mph }, 0, fastest), with: .color(Theme.accent), style: StrokeStyle(lineWidth: 2, lineJoin: .round, dash: track.feet == nil ? [] : [6, 4]))
                }
                let x = at * w
                ctx.fill(Path(CGRect(x: x - 1, y: 4, width: 2, height: base)), with: .color(.primary))
                ctx.fill(Path(ellipseIn: CGRect(x: x - 6, y: 0, width: 12, height: 12)), with: .color(.primary))
                ctx.fill(Path(ellipseIn: CGRect(x: x - 4, y: 2, width: 8, height: 8)), with: .color(Color(red: 1, green: 0.70, blue: 0.36)))
            }
            .contentShape(Rectangle())
            .gesture(DragGesture(minimumDistance: 0).onChanged { seek(Double($0.location.x / max(1, box.size.width))) })
        }
        .accessibilityElement()
        .accessibilityLabel("Place along the track")
        .accessibilityValue(String(format: "%.1f of %.1f miles", at * track.miles, track.miles))
        .accessibilityAdjustableAction { seek(at + ($0 == .increment ? 0.05 : -0.05)) }
    }
}

struct ReplayView: View {
    let route: SavedRoute
    @StateObject private var engine: ReplayEngine
    @State private var satellite = false
    @State private var viewing: TrackMark?
    @Environment(\.dismiss) private var dismiss

    init(route: SavedRoute) {
        self.route = route
        _engine = StateObject(wrappedValue: ReplayEngine(route))
    }

    var body: some View {
        VStack(spacing: 0) {
            ReplayMap(engine: engine, marks: route.marks ?? [], satellite: satellite) { id in
                engine.pause()
                viewing = route.marks?.first { $0.id == id }
            }
            .ignoresSafeArea(edges: .top)
            .overlay(alignment: .topTrailing) {
                VStack(spacing: 10) {
                    round("xmark", "Close the replay") { dismiss() }
                    round(satellite ? "map.fill" : "globe.americas.fill", satellite ? "Street map" : "Satellite") { satellite.toggle() }
                }
                .padding(12)
            }
            .overlay(alignment: .bottom) { if let mark = engine.showing { spotCard(mark).padding(12).transition(.opacity) } }
            .animation(.easeInOut(duration: 0.2), value: engine.showing)
            panel
        }
        .background(Theme.page.ignoresSafeArea())
        .sheet(item: $viewing) { MarkView(mark: $0) }
        .onAppear { DispatchQueue.main.asyncAfter(deadline: .now() + 0.9) { engine.play() } }
        .onDisappear { engine.pause() }
    }

    private var panel: some View {
        let now = engine.track.spot(engine.at)
        return VStack(alignment: .leading, spacing: 12) {
            Text(route.name).font(.title3.weight(.bold)).lineLimit(1)
            HStack(spacing: 8) {
                tile(String(format: "%.1f", now.miles), String(format: "of %.1f miles", engine.track.miles))
                if engine.track.mph != nil { tile(String(format: "%.0f", now.mph), "mph") }
                if engine.track.feet != nil { tile(Int(now.feet.rounded()).formatted(), "feet up") }
            }
            if engine.track.feet != nil || engine.track.mph != nil {
                VStack(alignment: .leading, spacing: 4) {
                    HStack(spacing: 14) {
                        if engine.track.feet != nil { key(Theme.primary, "Elevation") }
                        if engine.track.mph != nil { key(Theme.accent, "Speed") }
                        Spacer(minLength: 0)
                        Text("Slide to look around").font(.caption).foregroundColor(.secondary)
                    }
                    ReplayChart(track: engine.track, at: engine.at) { engine.seek($0) }.frame(height: 78)
                }
                .padding(10).background(Theme.card).clipShape(RoundedRectangle(cornerRadius: 12))
            } else {
                Slider(value: Binding(get: { engine.at }, set: { engine.seek($0) })).tint(Theme.primary).accessibilityLabel("Place along the track")
            }
            Button { if engine.playing { engine.pause() } else { engine.play() } } label: {
                Label(engine.playing ? "Pause" : engine.at >= 1 ? "Replay again" : engine.at > 0 ? "Keep going" : "Replay track",
                      systemImage: engine.playing ? "pause.fill" : engine.at >= 1 ? "arrow.counterclockwise" : "play.fill")
            }
            .buttonStyle(WideButton())
        }
        .padding(16)
    }

    private func tile(_ value: String, _ name: String) -> some View {
        VStack(spacing: 1) {
            Text(value).font(.title3.weight(.bold)).monospacedDigit().lineLimit(1).minimumScaleFactor(0.6)
            Text(name).font(.caption2).foregroundColor(.secondary).lineLimit(1)
        }
        .frame(maxWidth: .infinity).padding(.vertical, 8)
        .background(Theme.card).clipShape(RoundedRectangle(cornerRadius: 12))
    }

    private func key(_ color: Color, _ name: String) -> some View {
        HStack(spacing: 5) {
            Circle().fill(color).frame(width: 9, height: 9)
            Text(name).font(.caption.weight(.semibold))
        }
    }

    private func round(_ symbol: String, _ name: String, _ tap: @escaping () -> Void) -> some View {
        Button(action: tap) {
            Image(systemName: symbol).font(.body.weight(.bold)).foregroundColor(.white).frame(width: 44, height: 44)
                .background(Theme.primary).clipShape(Circle()).shadow(color: .black.opacity(0.25), radius: 3, y: 1)
        }
        .buttonStyle(.plain).accessibilityLabel(name)
    }

    // A photo or a marked spot comes up as the replay reaches it.
    private func spotCard(_ mark: TrackMark) -> some View {
        HStack(spacing: 12) {
            if let file = mark.photo, let image = UIImage(contentsOfFile: RouteShelf.photos.appendingPathComponent(file).path) {
                Image(uiImage: image).resizable().scaledToFill().frame(width: 120, height: 90).clipShape(RoundedRectangle(cornerRadius: 10))
            } else {
                Image(systemName: "mappin.circle.fill").font(.title).foregroundColor(.purple)
            }
            Text(mark.name).font(.headline).lineLimit(3)
            Spacer(minLength: 0)
        }
        .padding(12).background(.regularMaterial).clipShape(RoundedRectangle(cornerRadius: 14))
    }
}
