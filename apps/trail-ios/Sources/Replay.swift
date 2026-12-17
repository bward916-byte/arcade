import SwiftUI
import MapKit
import Combine

// Speed colours for a saved track, slowest first.
let speedColors: [UIColor] = [UIColor(red: 0.17, green: 0.42, blue: 0.69, alpha: 1), UIColor(red: 0.18, green: 0.62, blue: 0.31, alpha: 1),
                              UIColor(red: 0.88, green: 0.63, blue: 0, alpha: 1), UIColor(red: 0.78, green: 0.16, blue: 0.16, alpha: 1)]
let speedNames = ["Under 10 mph", "10 to 20 mph", "20 to 35 mph", "Over 35 mph"]

extension Track {
    // A speed band, 0 to 3, for each point: the speed over the stretch that ends there, evened out over a few points
    // so one jumpy reading does not speckle the line. Empty when the track has no usable times (some imported files).
    var speedBands: [Int] {
        let p = points
        guard p.count > 1, let a = p.first?.t, let b = p.last?.t, b > a else { return [] }
        var mph = [Double](repeating: 0, count: p.count)
        for i in 1..<p.count {
            let seconds = p[i].t.timeIntervalSince(p[i - 1].t)
            let meters = CLLocation(latitude: p[i].lat, longitude: p[i].lon).distance(from: CLLocation(latitude: p[i - 1].lat, longitude: p[i - 1].lon))
            mph[i] = seconds > 0 && seconds < 180 ? min(120, meters / seconds * 2.23694) : 0
        }
        return mph.indices.map { i in
            let near = mph[max(1, i - 2)...min(mph.count - 1, max(1, i + 2))]
            let speed = near.reduce(0, +) / Double(near.count)
            return speed < 10 ? 0 : speed < 20 ? 1 : speed < 35 ? 2 : 3
        }
    }
}

// A saved track measured once for the replay: how far along each point is, and the speed, height and heading there.
struct ReplayTrack {
    let points: [CLLocationCoordinate2D]
    let along: [Double]            // metres from the start
    let mph: [Double]?             // nil when the track has no times
    let feet: [Double]?            // nil when the track is flat or has no heights
    let low: Double, high: Double
    let bands: [Int]
    let stops: [(at: Double, mark: Waypoint)]       // marked spots, by how far along they are, 0 to 1

    var length: Double { along.last ?? 0 }
    var miles: Double { length / 1609.344 }
    // Short tracks get 15 seconds, long ones up to 50, at normal speed.
    var runTime: Double { max(15, min(50, 10 + miles * 0.8)) }

    init(_ track: Track) {
        let p = track.points, n = p.count
        var along = [Double](repeating: 0, count: n), raw = [Double?](repeating: nil, count: n), timed = 0
        for i in stride(from: 1, to: n, by: 1) {
            let d = CLLocation(latitude: p[i].lat, longitude: p[i].lon).distance(from: CLLocation(latitude: p[i - 1].lat, longitude: p[i - 1].lon))
            along[i] = along[i - 1] + d
            let s = p[i].t.timeIntervalSince(p[i - 1].t)
            if s > 0, s < 180 { raw[i] = min(120, d / s * 2.23694); timed += 1 }
        }
        func even(_ i: Int, _ reach: Int, _ from: Int, _ value: (Int) -> Double?) -> Double {
            let first = max(from, i - reach), last = max(first, min(n - 1, i + reach))
            let near: [Double] = (first...last).compactMap(value)
            return near.isEmpty ? 0 : near.reduce(0, +) / Double(near.count)
        }
        let up: [Double] = p.indices.map { i in even(i, 2, 0, { k in p[k].ele }) * 3.28084 }
        low = up.min() ?? 0
        high = up.max() ?? 0
        points = p.map { $0.coordinate }
        self.along = along
        mph = n > 1 && timed * 2 >= n - 1 ? p.indices.map { i in even(i, 3, 1, { k in raw[k] }) } : nil
        feet = high - low > 3 ? up : nil
        bands = track.speedBands
        let total = along.last ?? 0
        stops = (track.marks ?? []).compactMap { mark in
            let k = cos(mark.lat * .pi / 180)
            let nearest = p.indices.min { a, b in
                pow(p[a].lat - mark.lat, 2) + pow((p[a].lon - mark.lon) * k, 2) < pow(p[b].lat - mark.lat, 2) + pow((p[b].lon - mark.lon) * k, 2)
            }
            guard let i = nearest, total > 0 else { return nil }
            return (at: along[i] / total, mark: mark)
        }.sorted { $0.at < $1.at }
    }

    struct Spot { let place: CLLocationCoordinate2D; let miles: Double; let mph: Double; let feet: Double; let heading: Double }

    // Where the rig is at a fraction of the way along, and which way it faces.
    func spot(_ f: Double) -> Spot {
        let d = length * min(1, max(0, f))
        var a = 0, b = points.count - 1
        while b - a > 1 { let m = (a + b) / 2; if along[m] <= d { a = m } else { b = m } }
        let gap = along[b] - along[a], k = gap > 0 ? min(1, (d - along[a]) / gap) : 0
        func mix(_ x: Double, _ y: Double) -> Double { x + (y - x) * k }
        // Heading taken over about 60 metres ahead, so the rig does not twitch at every GPS wobble.
        var c = b
        while c < points.count - 1, along[c] - d < 60 { c += 1 }
        let here = CLLocationCoordinate2D(latitude: mix(points[a].latitude, points[b].latitude), longitude: mix(points[a].longitude, points[b].longitude))
        let ahead = points[c]
        let heading = ahead.latitude == here.latitude && ahead.longitude == here.longitude ? 0 : GoLine.bearing(from: here, to: ahead)
        return Spot(place: here, miles: d / 1609.344, mph: mph.map { mix($0[a], $0[b]) } ?? 0, feet: feet.map { mix($0[a], $0[b]) } ?? 0, heading: heading)
    }
}

// Moves the replay along, frame by frame, and waits a moment at every photo and marked spot.
final class ReplayEngine: NSObject, ObservableObject {
    let track: ReplayTrack
    @Published private(set) var at = 0.0            // 0 to 1
    @Published private(set) var playing = false
    @Published private(set) var showing: Waypoint?
    @Published var pace = 1.0                       // 1×, 2× or 4×
    private var link: CADisplayLink?
    private var last = 0.0, wait = 0.0
    private var ahead: [(at: Double, mark: Waypoint)] = []

    init(_ track: Track) { self.track = ReplayTrack(track) }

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
        at = min(1, at + passed * pace / track.runTime)
        if let next = ahead.first, at >= next.at {
            ahead.removeFirst()
            showing = next.mark
            wait = next.mark.photo == nil ? 1.8 : 2.8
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

final class ReplayEnd: NSObject, MKAnnotation {
    let coordinate: CLLocationCoordinate2D
    let start: Bool
    init(_ place: CLLocationCoordinate2D, start: Bool) { coordinate = place; self.start = start }
}

final class ReplaySpot: NSObject, MKAnnotation {
    let coordinate: CLLocationCoordinate2D
    let id: UUID
    let hasPhoto: Bool
    let title: String?
    init(_ mark: Waypoint) { coordinate = mark.coordinate; id = mark.id; hasPhoto = mark.photo != nil; title = mark.name }
}

struct ReplayMap: UIViewRepresentable {
    let engine: ReplayEngine
    let marks: [Waypoint]
    let satellite: Bool
    let chase: Bool             // a tilted camera that rides behind the rig, over 3D ground
    let onMark: (UUID) -> Void

    func makeCoordinator() -> Coordinator { Coordinator(self) }

    func makeUIView(context: Context) -> MKMapView {
        let map = MKMapView()
        let track = engine.track, c = context.coordinator
        map.delegate = c
        map.showsScale = true
        map.showsCompass = false
        c.setLook(map, satellite: satellite)
        guard let first = track.points.first, let last = track.points.last, track.points.count > 1 else { return map }
        let halo = MKPolyline(coordinates: track.points, count: track.points.count)
        halo.title = "halo"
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
        // The part already driven, drawn over the colours in white so the line fills in behind the rig.
        map.addOverlay(c.driven, level: .aboveLabels)
        map.addAnnotation(ReplayEnd(first, start: true))
        map.addAnnotation(ReplayEnd(last, start: false))
        map.addAnnotations(marks.map { ReplaySpot($0) })
        map.addAnnotation(c.rider)
        c.box = halo.boundingMapRect
        c.watch(map)
        return map
    }

    func updateUIView(_ map: MKMapView, context: Context) {
        let c = context.coordinator
        c.parent = self
        c.setLook(map, satellite: satellite)
        if !c.fitted, map.bounds.width > 0, !c.box.isNull {
            c.fitted = true
            map.setVisibleMapRect(c.box, edgePadding: UIEdgeInsets(top: 70, left: 40, bottom: 40, right: 40), animated: false)
        }
        if c.chasing != chase {
            c.chasing = chase
            if chase { c.follow(map, animated: true) }
            else { map.setCamera(MKMapCamera(lookingAtCenter: map.centerCoordinate, fromDistance: map.camera.centerCoordinateDistance, pitch: 0, heading: 0), animated: true) }
        }
    }

    final class Coordinator: NSObject, MKMapViewDelegate {
        var parent: ReplayMap
        let rider: ReplayRider
        var box = MKMapRect.null
        var fitted = false
        var chasing = false
        var driven = MKPolyline()
        private var drivenRenderer: MKPolylineRenderer?
        private var riderView: MKAnnotationView?
        private var look: Bool?
        private var bag: AnyCancellable?
        private var drawnTo = 0

        init(_ parent: ReplayMap) {
            self.parent = parent
            rider = ReplayRider(parent.engine.track.points.first ?? CLLocationCoordinate2D())
            driven.title = "driven"
        }

        // Satellite or plain map, both over real 3D ground so the chase camera shows the hills.
        func setLook(_ map: MKMapView, satellite: Bool) {
            guard look != satellite else { return }
            look = satellite
            map.preferredConfiguration = satellite ? MKHybridMapConfiguration(elevationStyle: .realistic)
                                                   : MKStandardMapConfiguration(elevationStyle: .realistic, emphasisStyle: .muted)
        }

        // Follows the replay straight from the engine, so the map is not rebuilt for every frame.
        func watch(_ map: MKMapView) {
            let engine = parent.engine
            bag = engine.$at.sink { [weak self, weak map, weak engine] f in
                guard let self, let map, let engine else { return }
                let spot = engine.track.spot(f)
                self.rider.coordinate = spot.place
                self.riderView?.transform = CGAffineTransform(rotationAngle: CGFloat((spot.heading - (self.chasing ? map.camera.heading : 0)) * .pi / 180))
                self.fill(map, upTo: f)
                if self.chasing {
                    self.follow(map, animated: false)
                } else {
                    let p = map.convert(spot.place, toPointTo: map)
                    if map.bounds.width > 0, !map.bounds.insetBy(dx: map.bounds.width * 0.08, dy: map.bounds.height * 0.1).contains(p) {
                        map.setCenter(spot.place, animated: !UIAccessibility.isReduceMotionEnabled && engine.playing)
                    }
                }
            }
        }

        // The camera sits behind and above the rig, turned the way it is heading, and swings round gently on turns.
        func follow(_ map: MKMapView, animated: Bool) {
            let spot = parent.engine.track.spot(parent.engine.at)
            var turn = spot.heading - map.camera.heading
            while turn > 180 { turn -= 360 }
            while turn < -180 { turn += 360 }
            let heading = animated ? spot.heading : map.camera.heading + turn * 0.08
            let camera = MKMapCamera(lookingAtCenter: spot.place, fromDistance: 1400, pitch: 62, heading: heading)
            map.setCamera(camera, animated: animated)
        }

        // Redraws the driven part only when it has grown by a few points, which keeps the replay smooth.
        private func fill(_ map: MKMapView, upTo f: Double) {
            let track = parent.engine.track
            let d = track.length * f
            var end = 0
            while end < track.points.count - 1, track.along[end + 1] <= d { end += 1 }
            guard abs(end - drawnTo) >= 3 || f >= 1 || f == 0 else { return }
            drawnTo = end
            map.removeOverlay(driven)
            let piece = Array(track.points[0...end]) + [track.spot(f).place]
            driven = MKPolyline(coordinates: piece, count: piece.count)
            driven.title = "driven"
            map.addOverlay(driven, level: .aboveLabels)
        }

        func mapView(_ mapView: MKMapView, rendererFor overlay: MKOverlay) -> MKOverlayRenderer {
            guard let line = overlay as? MKPolyline else { return MKOverlayRenderer(overlay: overlay) }
            let r = MKPolylineRenderer(polyline: line), title = line.title ?? ""
            let band = title.hasPrefix("speed") ? Int(title.dropFirst(5)) : nil
            let shade: UIColor = band.map { speedColors[min(max(0, $0), speedColors.count - 1)] } ?? UIColor.black
            switch title {
            case "halo": r.strokeColor = .white; r.lineWidth = 9
            case "driven": r.strokeColor = UIColor.white.withAlphaComponent(0.55); r.lineWidth = 3
            default: r.strokeColor = shade; r.lineWidth = 5
            }
            r.lineCap = .round
            r.lineJoin = .round
            return r
        }

        func mapView(_ mapView: MKMapView, viewFor annotation: MKAnnotation) -> MKAnnotationView? {
            if annotation is ReplayRider {
                let view = MKAnnotationView(annotation: annotation, reuseIdentifier: "rider")
                view.image = UIGraphicsImageRenderer(size: CGSize(width: 44, height: 44)).image { ctx in
                    let g = ctx.cgContext
                    g.setShadow(offset: CGSize(width: 0, height: 2), blur: 4, color: UIColor.black.withAlphaComponent(0.4).cgColor)
                    UIColor.white.setFill()
                    g.fillEllipse(in: CGRect(x: 4, y: 4, width: 36, height: 36))
                    g.setShadow(offset: .zero, blur: 0)
                    UIColor(red: 0.80, green: 0.36, blue: 0.13, alpha: 1).setFill()
                    g.fillEllipse(in: CGRect(x: 7, y: 7, width: 30, height: 30))
                    // An arrow pointing up: the view is turned to the heading.
                    let arrow = UIBezierPath()
                    arrow.move(to: CGPoint(x: 22, y: 11)); arrow.addLine(to: CGPoint(x: 30, y: 31))
                    arrow.addLine(to: CGPoint(x: 22, y: 26)); arrow.addLine(to: CGPoint(x: 14, y: 31)); arrow.close()
                    UIColor.white.setFill()
                    arrow.fill()
                }
                view.displayPriority = .required
                view.zPriority = .max
                view.isEnabled = false
                riderView = view
                return view
            }
            let view = mapView.dequeueReusableAnnotationView(withIdentifier: "spot") as? MKMarkerAnnotationView ?? MKMarkerAnnotationView(annotation: annotation, reuseIdentifier: "spot")
            view.annotation = annotation
            view.displayPriority = .required
            if let end = annotation as? ReplayEnd {
                view.markerTintColor = end.start ? .systemGreen : UIColor(red: 0.86, green: 0.15, blue: 0.15, alpha: 1)
                view.glyphImage = UIImage(systemName: end.start ? "flag.fill" : "flag.checkered")
            } else if let spot = annotation as? ReplaySpot {
                view.markerTintColor = .systemOrange
                view.glyphImage = UIImage(systemName: spot.hasPhoto ? "camera.fill" : "mappin")
            }
            return view
        }

        func mapView(_ mapView: MKMapView, didSelect view: MKAnnotationView) {
            if let spot = view.annotation as? ReplaySpot {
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
                    ctx.fill(fill, with: .color(Theme.sage.opacity(0.22)))
                    ctx.stroke(hill, with: .color(Theme.sage), style: StrokeStyle(lineWidth: 2.5, lineJoin: .round))
                }
                if track.mph != nil {
                    let fastest = max(20, spots.map { $0.mph }.max() ?? 20)
                    ctx.stroke(line({ $0.mph }, 0, fastest), with: .color(Theme.rust), style: StrokeStyle(lineWidth: 2, lineJoin: .round, dash: track.feet == nil ? [] : [6, 4]))
                }
                for stop in track.stops {
                    ctx.fill(Path(ellipseIn: CGRect(x: stop.at * w - 3, y: base - 3, width: 6, height: 6)), with: .color(.orange))
                }
                let x = at * w
                ctx.fill(Path(CGRect(x: x - 1, y: 4, width: 2, height: base)), with: .color(.primary))
                ctx.fill(Path(ellipseIn: CGRect(x: x - 6, y: 0, width: 12, height: 12)), with: .color(.primary))
                ctx.fill(Path(ellipseIn: CGRect(x: x - 4, y: 2, width: 8, height: 8)), with: .color(Theme.rust))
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
    let track: Track
    @StateObject private var engine: ReplayEngine
    @State private var satellite = true
    @State private var chase = UserDefaults.standard.bool(forKey: "replayChase")
    @State private var viewing: Waypoint?
    @Environment(\.dismiss) private var dismiss

    init(track: Track) {
        self.track = track
        _engine = StateObject(wrappedValue: ReplayEngine(track))
    }

    var body: some View {
        VStack(spacing: 0) {
            ReplayMap(engine: engine, marks: track.marks ?? [], satellite: satellite, chase: chase) { id in
                engine.pause()
                viewing = track.marks?.first { $0.id == id }
            }
            .ignoresSafeArea(edges: .top)
            .overlay(alignment: .topTrailing) {
                VStack(spacing: 10) {
                    RoundButton(symbol: "xmark") { dismiss() }
                    RoundButton(symbol: satellite ? "map.fill" : "globe.americas.fill") { satellite.toggle() }
                    RoundButton(symbol: chase ? "view.2d" : "view.3d") { chase.toggle() }
                }
                .padding(12)
            }
            .overlay(alignment: .bottom) { if let mark = engine.showing { spotCard(mark).padding(12).transition(.opacity) } }
            .animation(.easeInOut(duration: 0.2), value: engine.showing)
            panel
        }
        .background(Theme.sand.ignoresSafeArea())
        .sheet(item: $viewing) { m in
            NavigationStack {
                VStack(spacing: 12) {
                    if let image = Photos.image(m.photo) { Image(uiImage: image).resizable().scaledToFit() }
                    Text(String(format: "%.5f, %.5f", m.lat, m.lon)).font(.footnote).foregroundStyle(.secondary)
                    Spacer()
                }
                .padding()
                .navigationTitle(m.name)
                .navigationBarTitleDisplayMode(.inline)
                .toolbar { ToolbarItem(placement: .confirmationAction) { Button("Done") { viewing = nil }.buttonStyle(Filled()) } }
            }
        }
        .onAppear { DispatchQueue.main.asyncAfter(deadline: .now() + 0.9) { engine.play() } }
        .onDisappear { engine.pause() }
    }

    private var panel: some View {
        let now = engine.track.spot(engine.at)
        return VStack(alignment: .leading, spacing: 12) {
            Text(track.name).font(.title3.weight(.bold)).lineLimit(1)
            HStack(spacing: 6) {
                Tile(value: String(format: "%.1f", now.miles), label: String(format: "of %.1f mi", engine.track.miles))
                if engine.track.mph != nil { Tile(value: String(format: "%.0f", now.mph), label: "mph") }
                if engine.track.feet != nil { Tile(value: Int(now.feet.rounded()).formatted(), label: "feet up") }
            }
            if engine.track.feet != nil || engine.track.mph != nil {
                VStack(alignment: .leading, spacing: 4) {
                    HStack(spacing: 14) {
                        if engine.track.feet != nil { key(Theme.sage, "Elevation") }
                        if engine.track.mph != nil { key(Theme.rust, "Speed") }
                        Spacer(minLength: 0)
                        Text("Slide to look around").font(.caption).foregroundStyle(.secondary)
                    }
                    ReplayChart(track: engine.track, at: engine.at) { engine.seek($0) }.frame(height: 78)
                }
                .padding(10).background(Color.white.opacity(0.7)).clipShape(RoundedRectangle(cornerRadius: 12))
            } else {
                Slider(value: Binding(get: { engine.at }, set: { engine.seek($0) })).tint(Theme.rust).accessibilityLabel("Place along the track")
            }
            if engine.track.bands.count == engine.track.points.count {
                HStack(spacing: 10) {
                    ForEach(0..<speedNames.count, id: \.self) { i in key(Color(speedColors[i]), speedNames[i].replacingOccurrences(of: " mph", with: "")) }
                }
                .font(.caption2)
            }
            HStack(spacing: 10) {
                Button { if engine.playing { engine.pause() } else { engine.play() } } label: {
                    Label(engine.playing ? "Pause" : engine.at >= 1 ? "Replay again" : engine.at > 0 ? "Keep going" : "Replay track",
                          systemImage: engine.playing ? "pause.fill" : engine.at >= 1 ? "arrow.counterclockwise" : "play.fill")
                }
                .buttonStyle(Filled(color: Theme.rust, wide: true))
                Button { engine.pace = engine.pace >= 4 ? 1 : engine.pace * 2 } label: {
                    Text(String(format: "%.0f×", engine.pace)).font(.headline).monospacedDigit().frame(width: 44)
                }
                .buttonStyle(Filled(color: Theme.sage))
                .accessibilityLabel("Replay speed")
            }
        }
        .padding(16)
    }

    private func key(_ color: Color, _ name: String) -> some View {
        HStack(spacing: 5) {
            Circle().fill(color).frame(width: 9, height: 9)
            Text(name).font(.caption.weight(.semibold))
        }
    }

    private func spotCard(_ mark: Waypoint) -> some View {
        HStack(spacing: 12) {
            if let image = Photos.image(mark.photo) {
                Image(uiImage: image).resizable().scaledToFill().frame(width: 84, height: 84).clipShape(RoundedRectangle(cornerRadius: 10))
            } else {
                Image(systemName: "mappin.circle.fill").font(.largeTitle).foregroundStyle(.orange)
            }
            VStack(alignment: .leading, spacing: 3) {
                Text(mark.name).font(.headline)
                if let t = mark.t { Text(t.formatted(date: .omitted, time: .shortened)).font(.footnote).foregroundStyle(.secondary) }
            }
            Spacer(minLength: 0)
        }
        .padding(12)
        .glass(corner: 16)
    }
}
