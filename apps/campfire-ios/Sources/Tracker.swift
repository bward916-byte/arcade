import SwiftUI
import MapKit
import CoreLocation

// Records where the phone goes while the app is open, for the Off-Road Tracker tab. The points stay on this phone.
final class TrackRecorder: NSObject, ObservableObject, CLLocationManagerDelegate {
    @Published var points: [CLLocation] = []
    @Published var recording = false
    @Published var denied = false
    @Published var meters: Double = 0
    @Published var started: Date?
    @Published var ended: Date?
    @Published var file: URL?            // the finished route as a GPX file, ready to share
    private let manager = CLLocationManager()

    override init() {
        super.init()
        manager.delegate = self
        manager.desiredAccuracy = kCLLocationAccuracyBest
        manager.distanceFilter = 8
        manager.activityType = .otherNavigation
    }

    func start() {
        points = []
        meters = 0
        file = nil
        ended = nil
        denied = false
        started = Date()
        recording = true
        manager.requestWhenInUseAuthorization()
        manager.startUpdatingLocation()
        UIApplication.shared.isIdleTimerDisabled = true     // keep the screen on: recording stops when the app is not showing
    }

    func stop() {
        manager.stopUpdatingLocation()
        UIApplication.shared.isIdleTimerDisabled = false
        recording = false
        ended = Date()
        file = points.count > 1 ? writeGPX() : nil
    }

    func clear() {
        points = []
        meters = 0
        file = nil
        started = nil
        ended = nil
    }

    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        guard recording else { return }
        for spot in locations where spot.horizontalAccuracy >= 0 && spot.horizontalAccuracy <= 50 {
            if let last = points.last {
                let step = spot.distance(from: last)
                if step < 5 { continue }
                meters += step
            }
            points.append(spot)
        }
    }

    func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        let status = manager.authorizationStatus
        if status == .denied || status == .restricted {
            denied = true
            if recording { stop() }
        }
    }

    func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {}

    var miles: Double { meters / 1609.344 }

    // GPX is the common format for tracks: onX, Gaia GPS, Google Earth and most GPS units open it.
    private func writeGPX() -> URL? {
        let stamp = ISO8601DateFormatter()
        let day = DateFormatter()
        day.dateFormat = "yyyy-MM-dd HHmm"
        let name = "Campfire route " + day.string(from: started ?? Date())
        var text = "<?xml version=\"1.0\" encoding=\"UTF-8\"?>\n<gpx version=\"1.1\" creator=\"Campfire\" xmlns=\"http://www.topografix.com/GPX/1/1\">\n<trk><name>" + name + "</name><trkseg>\n"
        for p in points {
            text += String(format: "<trkpt lat=\"%.6f\" lon=\"%.6f\"><ele>%.1f</ele><time>", p.coordinate.latitude, p.coordinate.longitude, p.altitude) + stamp.string(from: p.timestamp) + "</time></trkpt>\n"
        }
        text += "</trkseg></trk>\n</gpx>\n"
        let url = FileManager.default.temporaryDirectory.appendingPathComponent(name + ".gpx")
        do { try text.write(to: url, atomically: true, encoding: .utf8); return url } catch { return nil }
    }
}

// The Off-Road Tracker tab: the map with BLM land and the known routes, your own line drawn as you go, and a file to keep.
struct TrackerView: View {
    @StateObject private var recorder = TrackRecorder()
    @StateObject private var trails = TrailStore()
    @StateObject private var landStore = LandStore()
    @State private var satellite = false
    @State private var locateCount = 0

    private let landOn = ["blm", "free", "ltva"]
    private var land: [MKOverlay] { landLayers.filter { landOn.contains($0.id) }.flatMap { landStore.overlays[$0.id] ?? [] } }
    private var landKey: String { landLayers.filter { landOn.contains($0.id) && landStore.overlays[$0.id] != nil }.map { $0.id }.joined(separator: ",") }
    private var lines: [MKMultiPolyline] { routeLayers.flatMap { trails.overlays[$0.id] ?? [] } }

    var body: some View {
        NavigationStack {
            CampMap(pins: [], overlays: lines, land: land, landKey: landKey, satellite: satellite, focus: nil, focusCount: 0, locateCount: locateCount,
                    onPick: { _ in }, onLocate: { _, _ in }, track: recorder.points.map { $0.coordinate })
                .ignoresSafeArea(edges: .bottom)
                .safeAreaInset(edge: .top, spacing: 0) { panel }
                .navigationTitle("Off-Road Tracker")
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .navigationBarTrailing) {
                        Button { satellite.toggle() } label: { Image(systemName: satellite ? "map" : "globe.americas") }
                            .accessibilityLabel(satellite ? "Show the street map" : "Show satellite pictures")
                    }
                }
                .task {
                    await landStore.load()
                    await trails.load()
                }
                .onAppear { if ProcessInfo.processInfo.arguments.contains("-demo-tracker") { locateCount += 1 } }
        }
    }

    private var panel: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .firstTextBaseline, spacing: 18) {
                VStack(alignment: .leading, spacing: 0) {
                    Text(String(format: "%.2f", recorder.miles)).font(.title2.weight(.bold)).monospacedDigit()
                    Text("miles").font(.caption).foregroundColor(.secondary)
                }
                VStack(alignment: .leading, spacing: 0) {
                    TimelineView(.periodic(from: .now, by: 1)) { moment in
                        Text(clock(at: moment.date)).font(.title2.weight(.bold)).monospacedDigit()
                    }
                    Text("time").font(.caption).foregroundColor(.secondary)
                }
                Spacer()
                Button {
                    if recorder.recording { recorder.stop() } else { recorder.start(); locateCount += 1 }
                } label: {
                    Label(recorder.recording ? "Stop" : "Start", systemImage: recorder.recording ? "stop.fill" : "record.circle")
                        .font(.headline)
                        .padding(.horizontal, 18).padding(.vertical, 10)
                        .background(recorder.recording ? Color.red : Theme.primary)
                        .foregroundColor(.white)
                        .clipShape(Capsule())
                }
                .buttonStyle(.plain)
            }
            if recorder.denied {
                Text("Your phone is not sharing its location. Allow location for Campfire in Settings, then tap Start.").font(.footnote).foregroundColor(.red)
            } else if recorder.recording {
                Text("Recording. Keep this app open: the screen stays on, and recording pauses if you leave the app.").font(.footnote).foregroundColor(.secondary)
            } else if let file = recorder.file {
                HStack(spacing: 12) {
                    ShareLink(item: file) { Label("Email or save this route", systemImage: "square.and.arrow.up").font(.subheadline.weight(.semibold)) }
                    Spacer()
                    Button("Clear", role: .destructive) { recorder.clear() }.font(.subheadline)
                }
                Text("The route is a GPX file. Mail it to yourself, save it to Files, or open it in onX, Gaia GPS or Google Earth.").font(.footnote).foregroundColor(.secondary)
            } else {
                Text("Tap Start before you head out. Your line is drawn over BLM land and the known routes, and stays on this phone until you send it.").font(.footnote).foregroundColor(.secondary)
            }
        }
        .padding(.horizontal).padding(.vertical, 10)
        .background(.regularMaterial)
    }

    private func clock(at now: Date) -> String {
        guard let start = recorder.started else { return "0:00" }
        let total = Int((recorder.ended ?? now).timeIntervalSince(start))
        return total >= 3600 ? String(format: "%d:%02d:%02d", total / 3600, (total % 3600) / 60, total % 60) : String(format: "%d:%02d", total / 60, total % 60)
    }
}
