import SwiftUI
import CoreLocation
import MessageUI

// Leads you along a line: back along the track you drove, or along a route you planned. It shows which way the line
// goes next and how far is left along it, and buzzes once when you wander more than 150 metres off it.
final class Follower: ObservableObject {
    static let shared = Follower()
    @Published private(set) var name = ""
    @Published private(set) var line: [CLLocationCoordinate2D] = []
    @Published private(set) var milesLeft = 0.0
    @Published private(set) var offBy = 0.0          // metres from the line
    @Published private(set) var bearing = 0.0        // which way to head, degrees from north
    @Published private(set) var arrived = false
    private var along: [Double] = []
    private var lastIndex = 0
    private var warned = false
    static let offLimit = 150.0

    var active: Bool { line.count > 1 }
    var offRoute: Bool { offBy > Self.offLimit }

    func start(_ coords: [CLLocationCoordinate2D], name: String) {
        // Points closer than 5 m add nothing and slow the search.
        var kept: [CLLocationCoordinate2D] = []
        for c in coords {
            if let last = kept.last, CLLocation(latitude: last.latitude, longitude: last.longitude).distance(from: CLLocation(latitude: c.latitude, longitude: c.longitude)) < 5 { continue }
            kept.append(c)
        }
        guard kept.count > 1 else { return }
        line = kept
        self.name = name
        along = [0]
        for i in 1..<kept.count { along.append(along[i - 1] + Self.metres(kept[i - 1], kept[i])) }
        milesLeft = (along.last ?? 0) / 1609.344
        lastIndex = 0
        warned = false
        arrived = false
        offBy = 0
    }

    func stop() { line = []; along = []; name = "" }

    static func metres(_ a: CLLocationCoordinate2D, _ b: CLLocationCoordinate2D) -> Double {
        CLLocation(latitude: a.latitude, longitude: a.longitude).distance(from: CLLocation(latitude: b.latitude, longitude: b.longitude))
    }

    // The nearest place on the line, looking mostly ahead of where you were last, so a line that doubles back on itself
    // does not jump you to the wrong leg.
    func update(_ here: CLLocationCoordinate2D) {
        guard line.count > 1 else { return }
        let k = cos(here.latitude * .pi / 180), mPerDeg = 111_320.0
        func project(_ i: Int) -> (dist: Double, t: Double) {
            let a = line[i], b = line[i + 1]
            let ax = (a.longitude - here.longitude) * k * mPerDeg, ay = (a.latitude - here.latitude) * mPerDeg
            let bx = (b.longitude - here.longitude) * k * mPerDeg, by = (b.latitude - here.latitude) * mPerDeg
            let dx = bx - ax, dy = by - ay, len2 = dx * dx + dy * dy
            let t = len2 > 0 ? max(0, min(1, -(ax * dx + ay * dy) / len2)) : 0
            let px = ax + t * dx, py = ay + t * dy
            return (sqrt(px * px + py * py), t)
        }
        var best = (i: lastIndex, dist: Double.greatestFiniteMagnitude, t: 0.0)
        let from = max(0, lastIndex - 20), to = min(line.count - 2, lastIndex + 400)
        for i in from...to { let p = project(i); if p.dist < best.dist { best = (i, p.dist, p.t) } }
        // Far from the expected stretch: look along the whole line.
        if best.dist > 300 { for i in 0..<(line.count - 1) { let p = project(i); if p.dist < best.dist { best = (i, p.dist, p.t) } } }
        lastIndex = best.i
        offBy = best.dist
        let done = along[best.i] + (along[best.i + 1] - along[best.i]) * best.t
        let total = along.last ?? 0
        milesLeft = max(0, total - done) / 1609.344
        // Head for a point about 80 m further along the line; when off the line, head back to the nearest point on it.
        var aim = best.i + 1
        while aim < line.count - 1, along[aim] - done < 80 { aim += 1 }
        bearing = GoLine.bearing(from: here, to: line[aim])
        arrived = total - done < 40
        if offRoute, !warned {
            warned = true
            UINotificationFeedbackGenerator().notificationOccurred(.warning)
        } else if !offRoute, offBy < Self.offLimit * 0.6 {
            warned = false
        }
    }
}

// The bar at the bottom of the map while following a line.
struct FollowLine: View {
    @ObservedObject var follower: Follower
    @ObservedObject var map: MapModel
    let heading: Double?

    var body: some View {
        if follower.active {
            HStack(spacing: 10) {
                    if map.here == nil {
                        Text("Waiting for GPS").font(.subheadline.weight(.semibold))
                    } else if follower.arrived {
                        Label("You're at the end of " + follower.name, systemImage: "flag.checkered").font(.subheadline.weight(.semibold))
                    } else {
                        BackToStart(miles: follower.milesLeft, bearing: follower.bearing, heading: heading,
                                    title: follower.offRoute ? String(format: "Off the line by %.0f ft. Head this way", follower.offBy * 3.28084) : "Along " + follower.name)
                    }
                    Spacer(minLength: 0)
                    Button { follower.stop() } label: { Label("Stop", systemImage: "xmark") }.buttonStyle(Filled(color: Theme.night))
            }
            .padding(.horizontal, 12).padding(.vertical, 9)
            .background(follower.offRoute ? Theme.record.opacity(0.25) : Color.clear, in: RoundedRectangle(cornerRadius: Theme.corner))
            .glass()
            .onAppear { if let h = map.here { follower.update(h.coordinate) } }
            .onReceive(Timer.publish(every: 2, on: .main, in: .common).autoconnect()) { _ in
                if let h = map.here { follower.update(h.coordinate) }
            }
        }
    }
}

// Draws a route by tapping the map. Shows its length and, with a signal, the climb along it.
final class Planner: ObservableObject {
    static let shared = Planner()
    @Published var on = false
    @Published private(set) var points: [CLLocationCoordinate2D] = []
    @Published private(set) var feet: [Double] = []      // ground height along the route, evenly spaced
    @Published private(set) var loadingHeights = false
    @Published private(set) var measuring = false       // the same tapping, used as a ruler: no heights, nothing saved
    private var heightJob: Task<Void, Never>?

    var miles: Double {
        guard points.count > 1 else { return 0 }
        return (1..<points.count).reduce(0) { $0 + Follower.metres(points[$1 - 1], points[$1]) } / 1609.344
    }
    var climb: Double { zip(feet, feet.dropFirst()).reduce(0) { $0 + max(0, $1.1 - $1.0) } }

    func begin(measuring: Bool = false) { points = []; feet = []; self.measuring = measuring; on = true }
    // The ground inside the line when its ends are joined, in acres.
    var acres: Double {
        guard points.count > 2 else { return 0 }
        let o = points[0], kx = cos(o.latitude * .pi / 180) * 111_320.0, ky = 110_574.0
        var sum = 0.0
        for i in points.indices {
            let a = points[i], b = points[(i + 1) % points.count]
            sum += (a.longitude - o.longitude) * kx * (b.latitude - o.latitude) * ky - (b.longitude - o.longitude) * kx * (a.latitude - o.latitude) * ky
        }
        return abs(sum) / 2 / 4046.8564
    }
    func add(_ c: CLLocationCoordinate2D) { points.append(c); heights() }
    func undo() { if !points.isEmpty { points.removeLast(); heights() } }
    func clear() { points = []; feet = [] }
    func end() { on = false; points = []; feet = []; heightJob?.cancel() }

    // Up to 40 evenly spaced heights, fetched a moment after the last tap.
    private func heights() {
        heightJob?.cancel()
        guard points.count > 1, !measuring else { feet = []; return }
        let pts = points
        heightJob = Task { @MainActor in
            try? await Task.sleep(nanoseconds: 700_000_000)
            if Task.isCancelled { return }
            loadingHeights = true
            let spots = Self.evenly(pts, count: 40)
            var got: [Double] = []
            for s in spots {
                if Task.isCancelled { return }
                if let f = await Elevation.feet(at: s) { got.append(f) }
            }
            if !Task.isCancelled { feet = got.count == spots.count ? got : [] }
            loadingHeights = false
        }
    }

    static func evenly(_ pts: [CLLocationCoordinate2D], count: Int) -> [CLLocationCoordinate2D] {
        var along = [0.0]
        for i in 1..<pts.count { along.append(along[i - 1] + Follower.metres(pts[i - 1], pts[i])) }
        let total = along.last ?? 0
        guard total > 0 else { return [pts[0]] }
        return (0..<count).map { k in
            let d = total * Double(k) / Double(count - 1)
            var i = 0
            while i < pts.count - 2, along[i + 1] < d { i += 1 }
            let gap = along[i + 1] - along[i], f = gap > 0 ? (d - along[i]) / gap : 0
            return CLLocationCoordinate2D(latitude: pts[i].latitude + (pts[i + 1].latitude - pts[i].latitude) * f,
                                          longitude: pts[i].longitude + (pts[i + 1].longitude - pts[i].longitude) * f)
        }
    }

    // A saved route keeps the evenly spaced points with their heights, so its trip page shows the profile too.
    func track(named name: String) -> Track {
        let now = Date()
        let spots = feet.isEmpty ? points : Self.evenly(points, count: feet.count)
        let pts = spots.enumerated().map { i, c in TrackPoint(lat: c.latitude, lon: c.longitude, ele: feet.isEmpty ? 0 : feet[i] / 3.28084, t: now) }
        var t = Track(name: name, started: now, miles: miles, points: pts)
        t.climb = climb / 3.28084
        return t
    }
}

// The panel shown instead of the record bar while planning.
struct PlanBar: View {
    @ObservedObject var planner: Planner
    let save: (Track, Bool) -> Void          // the route, and whether to start following it
    @State private var naming = false
    @State private var follow = false
    @State private var name = ""

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Label("Plan a route", systemImage: "scribble.variable").font(.headline)
                Spacer()
                Button { planner.end() } label: { Label("Cancel", systemImage: "xmark") }.buttonStyle(Filled(color: Theme.night))
            }
            if planner.points.count < 2 {
                Text(planner.points.isEmpty ? "Tap the map where the route starts, then tap each turn along the way." : "Now tap the next point along the way.")
                    .font(.footnote).foregroundStyle(.secondary)
            } else {
                HStack(spacing: 6) {
                    Tile(value: String(format: "%.1f", planner.miles), label: "miles")
                    Tile(value: planner.feet.isEmpty ? (planner.loadingHeights ? "…" : "–") : String(format: "%.0f", planner.climb), label: "climb ft")
                    Tile(value: "\(planner.points.count)", label: "points")
                }
                if planner.feet.count > 2 {
                    ProfileShape(values: planner.feet).fill(Theme.sage.opacity(0.25))
                        .overlay(ProfileShape(values: planner.feet, open: true).stroke(Theme.sage, lineWidth: 2))
                        .frame(height: 44)
                }
            }
            HStack(spacing: 8) {
                Button { planner.undo() } label: { Label("Undo", systemImage: "arrow.uturn.backward") }.buttonStyle(Filled(color: Theme.sage)).disabled(planner.points.isEmpty)
                Button { planner.clear() } label: { Label("Clear", systemImage: "trash") }.buttonStyle(Filled(color: Theme.sage)).disabled(planner.points.isEmpty)
                Spacer(minLength: 0)
                Button { follow = true; naming = true } label: { Label("Save & follow", systemImage: "location.north.line.fill") }
                    .buttonStyle(Filled(color: Theme.rust)).disabled(planner.points.count < 2)
            }
            Button { follow = false; naming = true } label: { Label("Save to Trips", systemImage: "square.and.arrow.down") }
                .buttonStyle(Filled(color: Theme.rust, wide: true)).disabled(planner.points.count < 2)
        }
        .padding(14)
        .glass(corner: 24)
        .alert("Name this route", isPresented: $naming) {
            TextField("", text: $name)
            Button("Save") {
                save(planner.track(named: name.trimmingCharacters(in: .whitespaces).isEmpty ? "Planned route" : name), follow)
                name = ""
                planner.end()
            }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("It is saved in Trips, where you can follow it later.")
        }
    }
}

// A height profile as a filled hill.
struct ProfileShape: Shape {
    let values: [Double]
    var open = false
    func path(in r: CGRect) -> Path {
        guard values.count > 1, let lo = values.min(), let hi = values.max() else { return Path() }
        let span = max(60, hi - lo)
        var p = Path()
        for (i, v) in values.enumerated() {
            let q = CGPoint(x: r.minX + r.width * CGFloat(i) / CGFloat(values.count - 1), y: r.maxY - r.height * CGFloat((v - lo) / span) * 0.9)
            if i == 0 { p.move(to: q) } else { p.addLine(to: q) }
        }
        if !open { p.addLine(to: CGPoint(x: r.maxX, y: r.maxY)); p.addLine(to: CGPoint(x: r.minX, y: r.maxY)); p.closeSubpath() }
        return p
    }
}

// A text to someone at home: where you are, and when you expect to be back. It goes from Messages, so it can be sent
// on one bar, and nothing passes through this app's servers.
struct CheckInSheet: View {
    let here: CLLocationCoordinate2D?
    @Environment(\.dismiss) private var dismiss
    @State private var back = Calendar.current.date(byAdding: .hour, value: 4, to: Date()) ?? Date()
    @State private var note = ""
    @State private var composing = false

    var message: String {
        var s = "Check-in from Off-Road Field Guide. "
        if let here {
            s += "I'm at \(Coords.latlon(here))"
            if Coords.format != "latlon" { s += " (\(Coords.names[Coords.format] ?? "") \(Coords.text(here)))" }
            s += ". Map: https://maps.apple.com/?ll=\(String(format: "%.5f,%.5f", here.latitude, here.longitude))&q=Me. "
        } else {
            s += "My phone has no GPS fix right now. "
        }
        s += "Back by " + back.formatted(date: Calendar.current.isDateInToday(back) ? .omitted : .abbreviated, time: .shortened) + "."
        if !note.trimmingCharacters(in: .whitespaces).isEmpty { s += " " + note }
        return s
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    DatePicker("Back by", selection: $back, in: Date()..., displayedComponents: [.date, .hourAndMinute])
                    VStack(alignment: .leading, spacing: 6) {
                        Text("Note (optional)").font(.footnote.weight(.semibold)).foregroundStyle(.secondary)
                        TextField("", text: $note, axis: .vertical).textFieldStyle(.roundedBorder)
                    }
                } footer: {
                    Text("Messages opens with this text ready; you pick who gets it. If they don't hear from you by then, they know where to start looking.")
                }
                Section("The text") { Text(message).font(.footnote) }
                Section {
                    Button { composing = true } label: { Label("Write the text", systemImage: "message.fill") }
                        .buttonStyle(Filled(color: Theme.rust, wide: true))
                        .disabled(!MFMessageComposeViewController.canSendText())
                    if !MFMessageComposeViewController.canSendText() {
                        Text("This phone can't send texts.").font(.footnote).foregroundStyle(.secondary)
                    }
                }
            }
            .navigationTitle("Safety check-in")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .cancellationAction) { Button { dismiss() } label: { Image(systemName: "xmark") }.accessibilityLabel("Close") } }
            .sheet(isPresented: $composing) { TextComposer(body: message) { dismiss() }.ignoresSafeArea() }
        }
    }
}

struct TextComposer: UIViewControllerRepresentable {
    let body: String
    let done: () -> Void
    func makeCoordinator() -> Coordinator { Coordinator(done: done) }
    func makeUIViewController(context: Context) -> MFMessageComposeViewController {
        let c = MFMessageComposeViewController()
        c.body = body
        c.messageComposeDelegate = context.coordinator
        return c
    }
    func updateUIViewController(_ controller: MFMessageComposeViewController, context: Context) {}
    final class Coordinator: NSObject, MFMessageComposeViewControllerDelegate {
        let done: () -> Void
        init(done: @escaping () -> Void) { self.done = done }
        func messageComposeViewController(_ controller: MFMessageComposeViewController, didFinishWith result: MessageComposeResult) {
            controller.dismiss(animated: true)
            if result == .sent { done() }
        }
    }
}

// The map's extra tools in one place.
struct ToolsSheet: View {
    let find: () -> Void
    let plan: () -> Void
    let measure: () -> Void
    let camps: () -> Void
    let checkIn: () -> Void
    let full: () -> Void
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack(spacing: 12) {
            Text("Tools").font(.headline).padding(.top, 18)
            tool("Find a place", "magnifyingglass", "Trails, springs and old sites by name with no signal. Towns and addresses need one.", find)
            tool("Plan a route", "scribble.variable", "Tap the map to draw it, then follow it.", plan)
            tool("Measure", "ruler.fill", "Tap points for distance, and the acres inside.", measure)
            tool("Find campsites here", "tent.fill", "BLM and forest land near a road, on gentle ground.", camps)
            tool("Safety check-in", "message.fill", "Text someone where you are and when you'll be back.", checkIn)
            tool("Full-screen map", "arrow.up.left.and.arrow.down.right", "Hide the buttons and bars. One button brings them back.", full)
            Spacer(minLength: 0)
        }
        .padding(.horizontal, 16)
    }

    private func tool(_ title: String, _ symbol: String, _ detail: String, _ action: @escaping () -> Void) -> some View {
        Button { dismiss(); DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) { action() } } label: {
            HStack(spacing: 12) {
                Image(systemName: symbol).font(.title3).frame(width: 30)
                VStack(alignment: .leading, spacing: 2) {
                    Text(title).font(.headline)
                    Text(detail).font(.caption).opacity(0.85).multilineTextAlignment(.leading)
                }
                Spacer(minLength: 0)
            }
        }
        .buttonStyle(Filled(color: Theme.sage, wide: true))
    }
}
