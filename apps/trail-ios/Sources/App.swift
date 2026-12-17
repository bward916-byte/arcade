import SwiftUI
import MessageUI
import CoreLocation

@main
struct TrailApp: App {
    var body: some Scene {
        WindowGroup { MainView() }
    }
}

struct MainView: View {
    @StateObject private var map = MapModel()
    @StateObject private var tracker = Tracker()
    @StateObject private var store = Store()
    @StateObject private var downloads = ParcelDownloads()
    @State private var showLayers = false
    @State private var layersTall = false     // only for the build's own photo of the Layers sheet
    @State private var tab = 0
    @State private var tripPath: [UUID] = []
    @State private var fullScreen = false
    @State private var terrain: TerrainPlace?
    @State private var finding = false
    @State private var tools = false
    @State private var checkingIn = false
    @ObservedObject private var follower = Follower.shared
    @ObservedObject private var planner = Planner.shared
    @State private var locked = false
    @State private var replaySample: Track?
    @State private var pinName = ""
    @State private var marking = false
    @State private var shownMarks: [Waypoint] = []     // the marks of the saved track drawn on the map
    @State private var mail: MailJob?
    @State private var gpxNote = ""
    @AppStorage("welcomed") private var welcomed = false
    @AppStorage("backupEmail") private var savedEmail = ""
    @AppStorage("backupAtStop") private var backupAtStop = false
    @Environment(\.scenePhase) private var phase

    var body: some View {
        // Two screens: the map, and Trips for looking back at saved tracks.
        TabView(selection: $tab) {
            mapScreen
                .toolbar(fullScreen ? .hidden : .visible, for: .tabBar)
                .toolbarBackground(.visible, for: .tabBar)
                .tabItem { Label("Map", systemImage: "map.fill") }
                .tag(0)
            TripsScreen(store: store, path: $tripPath, carryOn: { track in
                tab = 0
                shownMarks = []
                map.showSaved([])
                tracker.start(from: track)
            }) { track in
                tab = 0
                shownMarks = track.marks ?? []
                map.showSaved(track.points.map { $0.coordinate }, bands: track.speedBands)
            } goTo: { pin in
                tab = 0
                map.go(to: pin.coordinate)
            } follow: { track, back in
                tab = 0
                shownMarks = track.marks ?? []
                map.showSaved(track.points.map { $0.coordinate }, bands: track.speedBands)
                let line = track.points.map { $0.coordinate }
                follower.start(back ? line.reversed() : line, name: back ? "the way back" : track.name)
            }
            .tabItem { Label("Trips", systemImage: "point.topleft.down.curvedto.point.bottomright.up") }
            .tag(1)
        }
        .statusBarHidden(fullScreen)
        // The screen stays awake while a track records, and the map follows the phone from the start.
        .onChange(of: tracker.recording) { on in
            UIApplication.shared.isIdleTimerDisabled = on
            if !on { locked = false }
            if on { map.followMe() } else { map.clearLand() }
        }
        .onChange(of: tracker.points.count) { _ in
            map.drawLive(tracker.points.map { $0.coordinate })
            // (The build machine's photo of the recording panel keeps its sample warning.)
            if let here = tracker.points.last?.coordinate, UserDefaults.standard.string(forKey: "overlays") != "recording" { map.checkLand(at: here) }
        }
        // A parcel file opened from Mail or Files ("Open in Trail") is copied into the app and shown.
        .onOpenURL { url in
            // A GPX file (a backup, or a track from another app) comes in as saved tracks.
            if url.pathExtension.lowercased() == "gpx" {
                let (t, w) = store.importGPX(url)
                gpxNote = t + w == 0 ? "Nothing new in that file: no tracks, or they are already here." : "Loaded \(t) track\(t == 1 ? "" : "s") and \(w) waypoint\(w == 1 ? "" : "s"). They are under Trips."
                return
            }
            guard url.pathExtension.lowercased() == "pmtiles" else { return }
            let scoped = url.startAccessingSecurityScopedResource()
            defer { if scoped { url.stopAccessingSecurityScopedResource() } }
            let docs = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
            let target = docs.appendingPathComponent(url.lastPathComponent)
            if url.standardizedFileURL != target.standardizedFileURL {
                try? FileManager.default.removeItem(at: target)
                try? FileManager.default.copyItem(at: url, to: target)
            }
            map.showParcels = true
            map.loadParcels()
        }
        // The Files app only lists an app's folder once it holds a file, so one is always there.
        .onAppear {
            let note = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0].appendingPathComponent("Put parcel files here.txt")
            if !FileManager.default.fileExists(atPath: note.path) {
                try? "Copy .pmtiles parcel files into this folder, then open Field Guide > Layers.\n".write(to: note, atomically: true, encoding: .utf8)
            }
        }
        .onChange(of: store.waypoints) { _ in showPins() }
        .onChange(of: tracker.marks) { _ in showPins() }
        .onChange(of: shownMarks) { _ in showPins() }
        .sheet(isPresented: $marking) {
            MarkSheet { name, photo in
                if tracker.mark(name, photo: photo) == nil { tracker.note = "No GPS fix yet, so the spot was not marked." }
            }
        }
        .sheet(item: $mail) { MailSheet(job: $0).ignoresSafeArea() }
        .fullScreenCover(isPresented: Binding(get: { terrain != nil }, set: { if !$0 { terrain = nil } })) {
            if let terrain { Terrain3DScreen(place: terrain) { self.terrain = nil } }
        }
        .fullScreenCover(isPresented: Binding(get: { !welcomed }, set: { _ in })) {
            Welcome { offline in
                welcomed = true
                map.followMe()
                if offline { DispatchQueue.main.asyncAfter(deadline: .now() + 0.6) { showLayers = true } }
            }
        }
        .alert("Tracks loaded", isPresented: Binding(get: { !gpxNote.isEmpty }, set: { if !$0 { gpxNote = "" } })) {
            Button("OK") { gpxNote = "" }
        } message: { Text(gpxNote) }
        .task {
            // The build machine starts the app with "-overlays mytrack" to photograph how a track looks; nobody else sets this.
            // Two more build-machine photos: the recording panel, and the card shown after tapping a parcel.
            if UserDefaults.standard.string(forKey: "overlays") == "recording" {
                try? await Task.sleep(nanoseconds: 4_000_000_000)
                tracker.start()
                // Two made-up points so the panel shows the way back to the start.
                tracker.points = [TrackPoint(lat: 33.690, lon: -114.262, ele: 270, t: Date().addingTimeInterval(-1800)), TrackPoint(lat: 33.664, lon: -114.230, ele: 290, t: Date())]
                map.alerts = [WeatherAlert(id: "sample", event: "Flash Flood Warning", severity: "Severe", headline: "Flash Flood Warning until 6:15 PM MST",
                                           detail: "Sample text.", advice: "Move to higher ground.", ends: Date().addingTimeInterval(7200))]
                withAnimation { map.under = ParcelInfo(id: "303-26-012A", owner: "SAMPLE OWNER NAME") }
            }
            // And the Trips screen with made-up tracks: the list, or one trip opened.
            if let shot = UserDefaults.standard.string(forKey: "overlays"), shot == "trips" || shot == "tripdetail" {
                let made = Store.samples()
                store.tracks = made
                tab = 1
                if shot == "tripdetail" { tripPath = [made[0].id] }
            }
            if UserDefaults.standard.string(forKey: "overlays") == "layers" {
                DispatchQueue.main.asyncAfter(deadline: .now() + 6) { layersTall = true; showLayers = true }
            }
            if UserDefaults.standard.string(forKey: "overlays") == "card" {
                try? await Task.sleep(nanoseconds: 6_000_000_000)
                withAnimation { map.picked = ParcelInfo(id: "303-26-012A", owner: "SAMPLE OWNER NAME", elevation: "876 ft") }
            }
            // The new tools, photographed by the build machine.
            if let shot = UserDefaults.standard.string(forKey: "overlays"), ["plan", "camps", "follow", "checkin", "coords"].contains(shot) {
                try? await Task.sleep(nanoseconds: 9_000_000_000)
                let c = CLLocationCoordinate2D(latitude: 33.664, longitude: -114.230)
                switch shot {
                case "plan":
                    planner.begin()
                    for (dy, dx) in [(0.0, 0.0), (0.006, 0.004), (0.010, 0.012), (0.016, 0.014), (0.022, 0.024)] {
                        planner.add(CLLocationCoordinate2D(latitude: c.latitude - 0.01 + dy, longitude: c.longitude - 0.012 + dx))
                    }
                case "camps":
                    await map.findCamps()
                case "follow":
                    let line = (0..<50).map { i -> CLLocationCoordinate2D in
                        let f = Double(i) / 49
                        return CLLocationCoordinate2D(latitude: c.latitude + 0.0005 + f * 0.02, longitude: c.longitude + 0.0004 + f * 0.025)
                    }
                    map.showSaved(line)
                    follower.start(line, name: "Dome Rock loop")
                case "checkin":
                    checkingIn = true
                default:
                    UserDefaults.standard.set("mgrs", forKey: "coordFormat")
                    var info = ParcelInfo(id: "", owner: "", layer: "This spot")
                    info.spot = c
                    map.picked = info
                }
            }
            // The trip replay, photographed by the build machine on a made-up drive with a climb and two marked spots.
            if let shot = UserDefaults.standard.string(forKey: "overlays"), shot.hasPrefix("replay") {
                try? await Task.sleep(nanoseconds: 5_000_000_000)
                let start = Date().addingTimeInterval(-3600)
                let pts = (0..<240).map { i -> TrackPoint in
                    let f = Double(i) / 239
                    return TrackPoint(lat: 33.652 + f * 0.05 + sin(f * 9) * 0.004, lon: -114.245 + f * 0.07 + cos(f * 7) * 0.004,
                                      ele: 260 + sin(f * 3.1) * 140, t: start.addingTimeInterval(f * 3000 + sin(f * 13) * 120))
                }
                var sample = Track(name: "Dome Rock loop", started: start, miles: 6.8, points: pts)
                sample.marks = [Waypoint(name: "Gate", lat: pts[60].lat, lon: pts[60].lon), Waypoint(name: "Lunch spot", lat: pts[170].lat, lon: pts[170].lon)]
                if shot == "replay3d" { UserDefaults.standard.set(true, forKey: "replayChase") }
                replaySample = sample
            }
            // The 3D view, photographed by the build machine: over a made-up track, and over mountains.
            if UserDefaults.standard.string(forKey: "overlays") == "mountains3d" {
                try? await Task.sleep(nanoseconds: 6_000_000_000)
                terrain = map.terrainPlace(track: [])
            }
            if let shot = UserDefaults.standard.string(forKey: "overlays"), shot == "mytrack" || shot == "track3d" {
                try? await Task.sleep(nanoseconds: 8_000_000_000)
                let pts = (0..<60).map { i -> CLLocationCoordinate2D in
                    let f = Double(i) / 59
                    return CLLocationCoordinate2D(latitude: 33.652 + f * 0.022 + sin(f * 9) * 0.002, longitude: -114.245 + f * 0.03 + cos(f * 7) * 0.002)
                }
                shownMarks = [Waypoint(name: "Gate", lat: pts[20].latitude, lon: pts[20].longitude), Waypoint(name: "Camp", lat: pts[45].latitude, lon: pts[45].longitude)]
                map.showSaved(pts)
                if shot == "track3d" {
                    map.showWaypoints(shownMarks)
                    try? await Task.sleep(nanoseconds: 3_000_000_000)
                    terrain = map.terrainPlace(track: [])
                }
            }
        }
        .task {
            map.onMove = { w, s, e, n, z in
                Task { await downloads.follow(west: w, south: s, east: e, north: n, zoom: z) { map.loadParcels() } }
            }
        }
        // Coming back to the app picks up parcel files that were copied in while it was in the background.
        .onChange(of: phase) { now in if now == .active { map.loadParcels() } }
        .sheet(isPresented: $map.showAlerts) { AlertSheet(map: map).presentationDetents([.medium, .large]) }
        .fullScreenCover(item: $replaySample) { ReplayView(track: $0) }
        .sheet(isPresented: $tools) {
            ToolsSheet(find: { finding = true }, plan: {
                planner.begin()
            }, camps: {
                Task { await map.findCamps() }
            }, checkIn: { checkingIn = true })
            .presentationDetents([.medium])
        }
        .sheet(isPresented: $checkingIn) { CheckInSheet(here: map.here?.coordinate) }
        .onChange(of: planner.on) { on in map.planTap = on ? { planner.add($0) } : nil; if !on { map.drawPlan([]) } }
        .onReceive(planner.$points) { map.drawPlan($0) }
        .sheet(isPresented: $finding) {
            FindPlaceSheet(near: map.terrainPlace(track: [])?.center) { spot, _ in
                map.go(to: spot)
                map.target = spot
            }
        }
        .sheet(isPresented: $showLayers) { LayersSheet(map: map, downloads: downloads).presentationDetents(layersTall ? [.large] : [.medium, .large]) }
        .alert("New waypoint", isPresented: Binding(get: { map.pendingPin != nil }, set: { if !$0 { map.pendingPin = nil } })) {
            TextField("", text: $pinName)
            Button("Save") {
                if let c = map.pendingPin {
                    store.add(waypoint: Waypoint(name: pinName.isEmpty ? "Waypoint" : pinName, lat: c.latitude, lon: c.longitude))
                }
                pinName = ""
                map.pendingPin = nil
            }
            Button("Cancel", role: .cancel) { pinName = ""; map.pendingPin = nil }
        } message: {
            Text("Type a name for this spot.")
        }
    }

    private var mapScreen: some View {
        mapLayers
            .overlay { if locked && tracker.recording { LockCover { locked = false } } }
    }

    private var mapLayers: some View {
        ZStack {
            MapBox(model: map, store: store).ignoresSafeArea()
            // A soft fade under the clock and battery so they stay readable over any map.
            VStack {
                LinearGradient(colors: [Color.black.opacity(fullScreen ? 0 : 0.28), .clear], startPoint: .top, endPoint: .bottom)
                    .frame(height: 110)
                Spacer()
            }
            .ignoresSafeArea()
            .allowsHitTesting(false)

            if fullScreen {
                // Nothing but the map: one button to come back, and the distance if a track is recording.
                VStack {
                    HStack(alignment: .top) {
                        if tracker.recording {
                            Label(String(format: "%.2f mi  ·  %@", tracker.miles, tracker.clock), systemImage: "record.circle")
                                .font(.footnote.weight(.semibold)).monospacedDigit()
                                .foregroundStyle(.red)
                                .padding(.horizontal, 12).padding(.vertical, 8)
                                .background(.ultraThinMaterial, in: Capsule())
                        }
                        Spacer()
                        if tracker.recording {
                            RoundButton(symbol: "lock.fill") { locked = true }.opacity(0.85)
                        }
                        RoundButton(symbol: "arrow.down.right.and.arrow.up.left") { withAnimation(.spring(response: 0.35)) { fullScreen = false } }
                            .opacity(0.85)
                    }
                    .padding(.horizontal, 12)
                    StatusBanner(downloads: downloads, map: map).padding(.horizontal, 12)
                    Spacer()
                    AlertLine(map: map).padding(.horizontal, 12)
                    StandingLine(map: map).padding(.horizontal, 12)
                    GoLine(map: map, heading: tracker.heading).padding(.horizontal, 12)
                    SupplyLine(map: map).padding(.horizontal, 12)
                    FollowLine(follower: follower, map: map, heading: tracker.heading).padding(.horizontal, 12)
                    CampLine(map: map).padding(.horizontal, 12)
                    if tracker.recording, let land = map.under { LandBanner(info: land).padding(.horizontal, 12) }
                    if let parcel = map.picked {
                        ParcelCard(info: parcel, go: { map.target = $0; map.picked = nil }) { map.picked = nil }.padding(.horizontal, 12)
                    }
                    Color.clear.frame(height: 8)
                }
                .padding(.top, 8)
                .transition(.opacity)
            } else {
                VStack(spacing: 10) {
                    QuickBar(map: map) { showLayers = true }
                        // The status line floats below the switches without pushing the buttons down, so nothing jumps when it comes and goes.
                        .overlay(alignment: .bottom) {
                            StatusBanner(downloads: downloads, map: map)
                                .padding(.leading, 12).padding(.trailing, 72)
                                .alignmentGuide(.bottom) { d in d[.top] - 6 }
                        }
                        .zIndex(1)
                    HStack {
                        Spacer()
                        ControlStack(items: [
                            ("square.3.layers.3d", { showLayers = true }),
                            ("wrench.and.screwdriver.fill", { tools = true }),
                            ("location.fill", { map.followMe() }),
                            ("plus", { map.zoom(by: 1) }),
                            ("minus", { map.zoom(by: -1) }),
                            ("view.3d", { terrain = map.terrainPlace(track: tracker.points.map { $0.coordinate }) }),
                            ("arrow.up.left.and.arrow.down.right", { withAnimation(.spring(response: 0.35)) { fullScreen = true } })
                        ])
                        .padding(.trailing, 12)
                    }
                    Spacer()
                    AlertLine(map: map).padding(.horizontal, 12)
                    StandingLine(map: map).padding(.horizontal, 12)
                    GoLine(map: map, heading: tracker.heading).padding(.horizontal, 12)
                    SupplyLine(map: map).padding(.horizontal, 12)
                    FollowLine(follower: follower, map: map, heading: tracker.heading).padding(.horizontal, 12)
                    CampLine(map: map).padding(.horizontal, 12)
                    if tracker.recording, let land = map.under { LandBanner(info: land).padding(.horizontal, 12) }
                    if let parcel = map.picked {
                        ParcelCard(info: parcel, go: { map.target = $0; map.picked = nil }) { map.picked = nil }.padding(.horizontal, 12)
                    }
                    if planner.on {
                        PlanBar(planner: planner) { route, follow in
                            store.add(track: route)
                            if follow {
                                map.showSaved(route.points.map { $0.coordinate })
                                follower.start(route.points.map { $0.coordinate }, name: route.name)
                            }
                        }
                        .padding(.horizontal, 12).padding(.bottom, 8)
                    } else {
                    RecordBar(tracker: tracker, mark: { marking = true }, lock: { locked = true }, followBack: {
                        follower.start(tracker.points.map { $0.coordinate }.reversed(), name: "the way back")
                    }) { finished in
                        guard let finished else { return }
                        store.add(track: finished)
                        shownMarks = finished.marks ?? []
                        map.showSaved(finished.points.map { $0.coordinate }, bands: finished.speedBands)
                        // The backup: Mail opens already addressed with the track attached, so it is one tap to send.
                        if backupAtStop, !savedEmail.isEmpty, MFMailComposeViewController.canSendMail(), let file = store.gpxFile(for: finished) {
                            mail = MailJob(to: savedEmail, subject: "Track backup, " + finished.name, file: file)
                        }
                    }
                    .padding(.horizontal, 12)
                    .padding(.bottom, 8)
                    }
                }
                .padding(.top, 8)
                .transition(.opacity)
            }
        }
    }

    // Your waypoints, plus the spots marked on the track being recorded or shown.
    private func showPins() { map.showWaypoints(store.waypoints + tracker.marks + shownMarks) }
}

// The row of quick switches across the top of the map. It scrolls sideways; "More" opens the full list.
struct QuickBar: View {
    @ObservedObject var map: MapModel
    let more: () -> Void

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                Chip(title: "Parcels", symbol: "square.grid.2x2.fill", color: Theme.parcel, on: map.showParcels) { map.showParcels.toggle() }
                Chip(title: "Satellite", symbol: "globe.americas.fill", color: Color(red: 0.15, green: 0.35, blue: 0.75), on: map.basemap == "imagery") {
                    map.basemap = map.basemap == "imagery" ? "topo" : "imagery"
                }
                Chip(title: "Terrain", symbol: "mountain.2.fill", color: Color(red: 0.35, green: 0.30, blue: 0.25), on: map.showTerrain) { map.showTerrain.toggle() }
                Chip(title: "Public land", symbol: "square.stack.3d.up.fill", color: Color(red: 0.75, green: 0.55, blue: 0.10), on: map.showLand) { map.showLand.toggle() }
                ForEach(Quick.groups.filter { map.canUse($0) }) { group in
                    Chip(title: group.title, symbol: group.symbol, color: Color(group.color), on: map.isOn(group)) { map.flip(group) }
                }
                Chip(title: "More", symbol: "slider.horizontal.3", color: .gray, on: false, action: more)
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 6)
        }
        // Chips slide under a soft edge instead of being cut off.
        .mask(LinearGradient(stops: [.init(color: .clear, location: 0), .init(color: .black, location: 0.03),
                                     .init(color: .black, location: 0.9), .init(color: .clear, location: 1)],
                             startPoint: .leading, endPoint: .trailing))
    }
}

// One quick switch: filled with its layer's color when on, frosted glass when off.
struct Chip: View {
    let title: String
    let symbol: String
    let color: Color
    let on: Bool
    let action: () -> Void

    var body: some View {
        Button {
            UIImpactFeedbackGenerator(style: .light).impactOccurred()
            withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) { action() }
        } label: {
            HStack(spacing: 6) {
                Image(systemName: symbol).font(.system(size: 13, weight: .semibold))
                Text(title).font(.system(size: 14, weight: .semibold))
            }
            .padding(.horizontal, 13)
            .padding(.vertical, 9)
            .foregroundStyle(on ? Color.white : Color.primary)
            .background {
                if on {
                    Capsule().fill(LinearGradient(colors: [color.opacity(0.92), color], startPoint: .top, endPoint: .bottom))
                } else {
                    Capsule().fill(.regularMaterial)
                }
            }
            .overlay(Capsule().strokeBorder(on ? Color.white.opacity(0.35) : Color.primary.opacity(0.08), lineWidth: 1))
            .shadow(color: .black.opacity(on ? 0.25 : 0.12), radius: on ? 5 : 2, y: on ? 2 : 1)
            .scaleEffect(on ? 1.0 : 0.97)
        }
        .buttonStyle(.plain)
    }
}

// Shown above the record bar after a tap on a parcel or a map feature.
struct ParcelCard: View {
    let info: ParcelInfo
    let go: (CLLocationCoordinate2D) -> Void
    let close: () -> Void
    // Arizona State Trust land is not open public land: a permit is needed. The assessor lists it under the state's
    // name, but so are highway strips and other state lots, so the federal land map must also call the spot state land.
    private var stateTrust: Bool {
        guard info.area.hasPrefix("az_"), let spot = info.spot else { return false }
        let words = info.owner.uppercased().split(whereSeparator: { !$0.isLetter }).map(String.init)
        guard words == ["ARIZONA", "STATE", "OF"] || words == ["STATE", "OF", "ARIZONA"] else { return false }
        return LandGrid.code(lat: spot.latitude, lon: spot.longitude) == "ST"
    }
    @State private var address = ""     // the nearest street address to the tapped spot, from Apple; needs a signal
    @AppStorage("coordFormat") private var coordFormat = "latlon"

    private func findAddress() async {
        address = ""
        guard let spot = info.spot else { return }
        let place = try? await CLGeocoder().reverseGeocodeLocation(CLLocation(latitude: spot.latitude, longitude: spot.longitude)).first
        guard let place else { return }
        let street = [place.subThoroughfare, place.thoroughfare].compactMap { $0 }.joined(separator: " ")
        address = [street, place.locality ?? ""].filter { !$0.isEmpty }.joined(separator: ", ")
    }

    // A web search for this parcel number with the county's assessor, which finds the county's own record page.
    private var lookup: URL? {
        guard !info.id.isEmpty else { return nil }
        var place = ""
        if let state = Areas.state(info.area) { place = Areas.county(info.area) + " County " + state + " " }
        var parts = URLComponents(string: "https://www.google.com/search")
        parts?.queryItems = [URLQueryItem(name: "q", value: place + "assessor parcel " + info.id)]
        return parts?.url
    }
    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: info.layer.isEmpty ? "house.and.flag.fill" : "mappin.and.ellipse")
                .font(.system(size: 18, weight: .semibold))
                .foregroundStyle(.white)
                .frame(width: 40, height: 40)
                .background(info.layer.isEmpty ? Theme.parcel : Theme.sage, in: RoundedRectangle(cornerRadius: 11, style: .continuous))
            VStack(alignment: .leading, spacing: 4) {
                if info.layer.isEmpty {
                    Text(info.owner.isEmpty ? "Private parcel" : info.owner.capitalized).font(.headline).lineLimit(2)
                    if !info.id.isEmpty {
                        Text("Parcel " + info.id + (info.acres.isEmpty ? "" : "  ·  " + info.acres)).font(.caption.monospaced()).foregroundStyle(.secondary).textSelection(.enabled)
                        HStack(spacing: 8) {
                            if let url = lookup {
                                Link(destination: url) {
                                    Label("Look up", systemImage: "magnifyingglass").font(.caption.weight(.semibold))
                                        .foregroundStyle(.white)
                                        .padding(.horizontal, 10).padding(.vertical, 6)
                                        .background(Theme.parcel, in: Capsule())
                                }
                            }
                            Button {
                                UIPasteboard.general.string = info.id
                                UINotificationFeedbackGenerator().notificationOccurred(.success)
                            } label: {
                                Label("Copy number", systemImage: "doc.on.doc").font(.caption.weight(.semibold))
                                    .padding(.horizontal, 10).padding(.vertical, 6)
                                    .background(Theme.night, in: Capsule())
                            }
                            .foregroundStyle(.white)
                        }
                        .padding(.top, 2)
                    }
                } else {
                    Text(info.id.isEmpty ? info.layer : info.id).font(.headline).lineLimit(2)
                    if !info.id.isEmpty { Text(info.layer).font(.footnote).foregroundStyle(.secondary) }
                    if !info.owner.isEmpty { Text(info.owner.capitalized).font(.footnote).foregroundStyle(.secondary) }
                }
                if info.layer.isEmpty, stateTrust {
                    Label("State Trust land: Arizona requires a recreation permit", systemImage: "ticket.fill")
                        .font(.caption.weight(.semibold)).foregroundStyle(Theme.rust).lineLimit(2)
                }
                if !address.isEmpty, info.layer.isEmpty || info.layer == "This spot" {
                    Label("Near " + address, systemImage: "signpost.right.fill").font(.caption.weight(.semibold)).foregroundStyle(.secondary).lineLimit(2)
                }
                if !info.elevation.isEmpty {
                    Label(info.elevation + " elevation", systemImage: "mountain.2.fill").font(.caption.weight(.semibold)).foregroundStyle(.secondary)
                }
                if let spot = info.spot {
                    // The spot's coordinates, to read out over a radio or paste into a message.
                    let place = Coords.text(spot, as: coordFormat)
                    // The spot's position in one chip: tap it to switch between Lat/Long, Deg Min Sec, UTM and MGRS; hold it to copy.
                    Button { Coords.next(); coordFormat = Coords.format } label: {
                        HStack(spacing: 6) {
                            Text(Coords.names[coordFormat] ?? "Lat/Long").font(.caption2.weight(.heavy)).opacity(0.75)
                            Text(place).font(.caption.monospaced().weight(.semibold))
                        }
                        .padding(.horizontal, 9).padding(.vertical, 4)
                        .background(Theme.night, in: Capsule())
                    }
                    .foregroundStyle(.white)
                    .contextMenu { Button { UIPasteboard.general.string = place } label: { Label("Copy", systemImage: "doc.on.doc") } }
                    .accessibilityLabel("Position " + place + ". Tap to change the format.")
                    HStack(spacing: 8) {
                        Button { go(spot) } label: {
                            Label("Go here", systemImage: "location.north.fill").font(.caption.weight(.semibold))
                                .padding(.horizontal, 10).padding(.vertical, 6)
                                .background(Theme.sage, in: Capsule())
                        }
                        // Sends the spot as text with a map link that opens on any phone.
                        ShareLink(item: "Meet me here: " + place + "\nhttps://maps.apple.com/?ll=" + String(format: "%.5f,%.5f", spot.latitude, spot.longitude) + "&q=Shared%20spot") {
                            Label("Share spot", systemImage: "square.and.arrow.up").font(.caption.weight(.semibold))
                                .padding(.horizontal, 10).padding(.vertical, 6)
                                .background(Theme.rust, in: Capsule())
                        }
                    }
                    .foregroundStyle(.white)
                    .padding(.top, 2)
                }
                if info.layer.isEmpty {
                    Text("Lines are approximate, not legal boundaries").font(.caption2).foregroundStyle(.tertiary)
                }
            }
            Spacer(minLength: 0)
            Button(action: close) {
                Image(systemName: "xmark").font(.system(size: 12, weight: .bold)).foregroundStyle(.secondary)
                    .frame(width: 28, height: 28).background(Color.primary.opacity(0.08), in: Circle())
            }
        }
        .padding(14)
        .glass()
        .transition(.move(edge: .bottom).combined(with: .opacity))
        .task(id: "\(info.spot?.latitude ?? 0),\(info.spot?.longitude ?? 0)") { await findAddress() }
    }
}

// A National Weather Service warning for where the phone is. Tap it to read the whole thing.
struct AlertLine: View {
    @ObservedObject var map: MapModel

    var body: some View {
        let live = map.alerts.filter { ($0.ends ?? .distantFuture) > Date() }
        if let first = live.first {
            HStack {
                Button { map.showAlerts = true } label: {
                    HStack(spacing: 6) {
                        Image(systemName: "exclamationmark.triangle.fill")
                        Text(first.event + (live.count > 1 ? "  +\(live.count - 1) more" : "")).fontWeight(.bold).lineLimit(1)
                        Image(systemName: "chevron.right").font(.caption2.weight(.bold)).opacity(0.8)
                    }
                    .font(.footnote)
                    .foregroundStyle(.white)
                    .padding(.horizontal, 12).padding(.vertical, 7)
                    .background(first.serious ? Theme.record : Color.orange, in: Capsule())
                    .shadow(color: .black.opacity(0.2), radius: 4, y: 1)
                }
                .buttonStyle(.plain)
                Spacer(minLength: 0)
            }
        }
    }
}

struct AlertSheet: View {
    @ObservedObject var map: MapModel

    var body: some View {
        NavigationStack {
            List {
                ForEach(map.alerts.filter { ($0.ends ?? .distantFuture) > Date() }) { alert in
                    Section {
                        if !alert.headline.isEmpty { Text(alert.headline).font(.subheadline.weight(.semibold)) }
                        if !alert.advice.isEmpty { Text(alert.advice).font(.subheadline) }
                        if !alert.detail.isEmpty { Text(alert.detail).font(.footnote).foregroundStyle(.secondary) }
                    } header: {
                        Label(alert.event, systemImage: "exclamationmark.triangle.fill").foregroundStyle(alert.serious ? Theme.record : Color.orange)
                    }
                }
                Section { EmptyView() } footer: { Text("From the National Weather Service, for where you are now. Checked every ten minutes when there is a signal.") }
            }
            .navigationTitle("Weather alerts")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .confirmationAction) { Button("Done") { map.showAlerts = false }.buttonStyle(Filled()) } }
        }
    }
}

// "You are on BLM land": who manages the ground under the phone, in a small line above the record bar.
struct StandingLine: View {
    @ObservedObject var map: MapModel

    private var color: Color {
        switch map.standingKind {
        case "BLM": return Color(red: 0.80, green: 0.60, blue: 0.10)
        case "USFS": return Color(red: 0.15, green: 0.55, blue: 0.25)
        case "ST": return Color(red: 0.20, green: 0.45, blue: 0.85)
        case "PVT", "UND": return Theme.record
        case "DOD": return Color(red: 0.84, green: 0.20, blue: 0.42)
        default: return Color(red: 0.45, green: 0.35, blue: 0.60)
        }
    }

    var body: some View {
        if !map.standing.isEmpty {
            HStack {
                HStack(spacing: 6) {
                    Circle().fill(color).frame(width: 9, height: 9)
                    Text("You are on ").foregroundColor(.secondary) + Text(map.standing).fontWeight(.bold)
                }
                .font(.footnote)
                .padding(.horizontal, 12).padding(.vertical, 7)
                .background(.regularMaterial, in: Capsule())
                .shadow(color: .black.opacity(0.15), radius: 4, y: 1)
                Spacer(minLength: 0)
            }
            .allowsHitTesting(false)
        }
    }
}

// Shown while recording when the phone is on a parcel with a private owner's name.
struct LandBanner: View {
    let info: ParcelInfo
    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: "exclamationmark.triangle.fill").font(.system(size: 16, weight: .bold))
            VStack(alignment: .leading, spacing: 1) {
                Text("You are on a private parcel").font(.subheadline.weight(.bold))
                Text(info.owner.capitalized + "  ·  lines are approximate").font(.caption).lineLimit(1).opacity(0.9)
            }
            Spacer(minLength: 0)
        }
        .foregroundStyle(.white)
        .padding(.horizontal, 14).padding(.vertical, 10)
        .background(Theme.record.gradient, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
        .shadow(color: .black.opacity(0.25), radius: 8, y: 3)
        .transition(.move(edge: .bottom).combined(with: .opacity))
    }
}

struct RoundButton: View {
    let symbol: String
    let action: () -> Void
    var body: some View {
        Button(action: action) {
            Image(systemName: symbol)
                .font(.system(size: 18, weight: .semibold))
                .frame(width: 46, height: 46)
                .background(.ultraThinMaterial, in: Circle())
                .overlay(Circle().strokeBorder(Color.white.opacity(0.35), lineWidth: 0.8))
        }
        .buttonStyle(PressStyle())
        .foregroundStyle(.primary)
        .shadow(color: .black.opacity(0.18), radius: 8, y: 3)
    }
}

struct LayersSheet: View {
    @ObservedObject var map: MapModel
    @ObservedObject var downloads: ParcelDownloads

    private func look(_ group: String) -> (String, Color) {
        switch group {
        case "Where you can drive": return ("car.fill", Color(red: 0.62, green: 0.30, blue: 0.05))
        case "Closed or special land": return ("nosign", Color(red: 0.78, green: 0.20, blue: 0.20))
        case "Places": return ("tent.fill", Theme.sage)
        case "Terrain": return ("mountain.2.fill", Color(red: 0.35, green: 0.45, blue: 0.60))
        default: return ("square.grid.3x3", .gray)
        }
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    Wrap(spacing: 8) {
                        ForEach(Preset.all) { preset in
                            Chip(title: preset.title, symbol: preset.symbol, color: Theme.rust, on: map.matches(preset)) { map.use(preset) }
                        }
                    }
                    .padding(.vertical, 4)
                    .listRowInsets(EdgeInsets(top: 6, leading: 12, bottom: 6, trailing: 12))
                    .listRowBackground(Color.clear)
                } header: {
                    Text("Quick sets")
                } footer: {
                    Text("One tap switches on the layers for that kind of trip and the rest off.")
                }
                Section {
                    HStack(spacing: 12) {
                        BaseCard(title: "Topo", symbol: "map.fill", colors: [Theme.sand, Color(red: 0.86, green: 0.78, blue: 0.62)], on: map.basemap == "topo") { map.basemap = "topo" }
                        BaseCard(title: "Satellite", symbol: "globe.americas.fill", colors: [Color(red: 0.20, green: 0.32, blue: 0.22), Color(red: 0.42, green: 0.36, blue: 0.24)], on: map.basemap == "imagery") { map.basemap = "imagery" }
                        BaseCard(title: "Shade", symbol: "mountain.2.fill", colors: [Color(red: 0.80, green: 0.80, blue: 0.82), Color(red: 0.55, green: 0.56, blue: 0.60)], on: map.showTerrain) { map.showTerrain.toggle() }
                    }
                    .listRowInsets(EdgeInsets(top: 12, leading: 12, bottom: 12, trailing: 12))
                    .listRowBackground(Color.clear)
                } header: {
                    Text("Map style")
                }
                Section {
                    Toggle(isOn: $map.showLand) { IconLabel(title: "Public land", symbol: "square.stack.3d.up.fill", color: Color(red: 0.75, green: 0.55, blue: 0.10)) }
                    if map.showLand {
                        HStack {
                            Image(systemName: "circle.lefthalf.filled").foregroundStyle(.secondary)
                            Slider(value: $map.landOpacity, in: 0.15...0.9)
                        }
                    }
                } header: {
                    Text("Land layers")
                } footer: {
                    Text("Colors show which agency manages the land (BLM, Forest Service, Park Service, state and others). Boundaries are approximate and are not a legal boundary.")
                }
                // Downloaded layers, one section per family. The first row switches the whole family.
                ForEach(Quick.groups.filter { g in g.offline.contains { map.offlineLayers.contains($0) } }) { group in
                    let have = Offline.looks.filter { group.offline.contains($0.0) && map.offlineLayers.contains($0.0) }
                    let shown = have.filter { !map.offlineHidden.contains($0.0) }.count
                    Section {
                        if have.count > 1 {
                            Toggle(isOn: Binding(get: { map.isOn(group) }, set: { map.set(group, on: $0) })) {
                                IconLabel(title: "All " + group.title.lowercased(), symbol: group.symbol, color: Color(group.color))
                            }
                        }
                        ForEach(have, id: \.0) { name, look in
                            Toggle(isOn: Binding(
                                get: { !map.offlineHidden.contains(name) },
                                set: { on in if on { map.offlineHidden.remove(name) } else { map.offlineHidden.insert(name) } })) {
                                HStack(spacing: 12) { Swatch(look: look); Text(look.title) }
                            }
                        }
                    } header: {
                        Text("\(group.title)  ·  \(shown) of \(have.count) on")
                    }
                }
                if !map.offlineLayers.isEmpty {
                    Section { EmptyView() } footer: {
                        Text("The marks beside each layer are how it looks on the map. These layers work offline and show once you zoom in to about a county. Dashed lines have limits on use. Fuel and water points are from OpenStreetMap contributors. Tracks seen in aerial imagery are Microsoft road detections (ODbL), shown only on public land where no mapped road runs; they are not designated routes, so check the land manager's travel rules before driving one. Montana parcels are from the Montana State Library. A mine, mineral or fossil record shows what was found there, not that collecting is allowed.")
                    }
                }
                ForEach(Overlays.groups, id: \.self) { group in
                    Section(group + " (needs a signal)") {
                        ForEach(Overlays.all.filter { $0.group == group }) { layer in
                            Toggle(isOn: Binding(
                                get: { map.overlaysOn.contains(layer.id) },
                                set: { on in if on { map.overlaysOn.insert(layer.id) } else { map.overlaysOn.remove(layer.id) } })) {
                                IconLabel(title: layer.title, symbol: look(group).0, color: look(group).1)
                            }
                        }
                    }
                }
                DownloadSection(downloads: downloads) { map.loadParcels() }
                Section {
                    Toggle(isOn: $map.showParcels) { IconLabel(title: "Parcel boundaries", symbol: "square.grid.2x2.fill", color: Theme.parcel) }
                    Toggle(isOn: $map.showOwners) { IconLabel(title: "Owner names on the map", symbol: "person.text.rectangle.fill", color: Theme.rust) }
                        .disabled(!map.showParcels)
                    Toggle(isOn: $map.landAlerts) { IconLabel(title: "Warn me on private parcels", symbol: "exclamationmark.triangle.fill", color: Theme.record) }
                        .disabled(!map.showParcels)
                } header: {
                    Text("Parcels")
                } footer: {
                    if map.parcelAreas.isEmpty {
                        Text("No counties on this phone yet. Zoom the map in on an area and its parcels download by themselves.")
                    } else {
                        Text("\(map.parcelAreas.count) count\(map.parcelAreas.count == 1 ? "y" : "ies") on this phone. Zoom in until the outlines appear, then tap one for its parcel number and owner. From county assessor records; not a legal boundary. The warning works while you record with the map zoomed in on where you are.")
                    }
                }
            }
            .navigationTitle("Layers")
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}


// Lays its views out left to right and starts a new row when the next one will not fit.
struct Wrap: Layout {
    var spacing: CGFloat = 8

    private func rows(_ subviews: Subviews, width: CGFloat) -> (places: [CGPoint], size: CGSize) {
        var places: [CGPoint] = [], x: CGFloat = 0, y: CGFloat = 0, rowHeight: CGFloat = 0, widest: CGFloat = 0
        for view in subviews {
            let size = view.sizeThatFits(.unspecified)
            if x > 0, x + size.width > width { x = 0; y += rowHeight + spacing; rowHeight = 0 }
            places.append(CGPoint(x: x, y: y))
            x += size.width + spacing
            rowHeight = max(rowHeight, size.height)
            widest = max(widest, x - spacing)
        }
        return (places, CGSize(width: widest, height: y + rowHeight))
    }

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        rows(subviews, width: proposal.width ?? .infinity).size
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let places = rows(subviews, width: bounds.width).places
        for (view, place) in zip(subviews, places) {
            view.place(at: CGPoint(x: bounds.minX + place.x, y: bounds.minY + place.y), proposal: .unspecified)
        }
    }
}

// A small sample of how a downloaded layer is drawn: a tinted box for an area, a stroke for a route, a dot for a place.
struct Swatch: View {
    let look: OfflineLook
    var body: some View {
        let color = Color(look.color)
        ZStack {
            switch look.shape {
            case "area":
                RoundedRectangle(cornerRadius: 5, style: .continuous).fill(color.opacity(max(look.fill, 0.18)))
                RoundedRectangle(cornerRadius: 5, style: .continuous).strokeBorder(color, lineWidth: 1.5)
            case "line":
                Path { p in p.move(to: CGPoint(x: 2, y: 20)); p.addCurve(to: CGPoint(x: 26, y: 8), control1: CGPoint(x: 10, y: 4), control2: CGPoint(x: 18, y: 24)) }
                    .stroke(color, style: StrokeStyle(lineWidth: 3, lineCap: .round, dash: look.dashed ? [5, 4] : []))
            default:
                Circle().fill(color).frame(width: 13, height: 13)
                Circle().strokeBorder(.white, lineWidth: 2).frame(width: 13, height: 13)
            }
        }
        .frame(width: 28, height: 28)
    }
}

// A settings-style row label: a white symbol on a small colored square, then the title.
struct IconLabel: View {
    let title: String
    let symbol: String
    let color: Color
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: symbol)
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(.white)
                .frame(width: 28, height: 28)
                .background(color.gradient, in: RoundedRectangle(cornerRadius: 7, style: .continuous))
            Text(title)
        }
    }
}

// One choice of map style, drawn as a little tile of that map's colors.
struct BaseCard: View {
    let title: String
    let symbol: String
    let colors: [Color]
    let on: Bool
    let action: () -> Void
    var body: some View {
        Button {
            UIImpactFeedbackGenerator(style: .light).impactOccurred()
            withAnimation(.spring(response: 0.3)) { action() }
        } label: {
            VStack(spacing: 6) {
                ZStack {
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .fill(LinearGradient(colors: colors, startPoint: .topLeading, endPoint: .bottomTrailing))
                    Image(systemName: symbol).font(.system(size: 22, weight: .semibold)).foregroundStyle(.white.opacity(0.9))
                        .shadow(radius: 2)
                }
                .frame(height: 64)
                .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous).strokeBorder(on ? Color.accentColor : Color.primary.opacity(0.1), lineWidth: on ? 3 : 1))
                Text(title).font(.caption.weight(on ? .bold : .medium)).foregroundStyle(on ? Color.primary : Color.secondary)
            }
        }
        .buttonStyle(PressStyle())
    }
}

// How far and which way to the spot picked with "Go here". Straight line, not a route.
struct GoLine: View {
    @ObservedObject var map: MapModel
    let heading: Double?

    var body: some View {
        if let target = map.target {
            TimelineView(.periodic(from: .now, by: 2)) { _ in
                HStack(spacing: 10) {
                    if let here = map.here {
                        let there = CLLocation(latitude: target.latitude, longitude: target.longitude)
                        BackToStart(miles: there.distance(from: here) / 1609.344, bearing: Self.bearing(from: here.coordinate, to: target), heading: heading, title: "To your spot, straight line")
                    } else {
                        Text("Waiting for GPS").font(.subheadline.weight(.semibold))
                    }
                    Spacer(minLength: 0)
                    Button { map.go(to: target) } label: { Label("Show", systemImage: "scope") }.buttonStyle(Filled(color: Theme.sage))
                    Button { map.target = nil } label: { Label("Stop", systemImage: "xmark") }.buttonStyle(Filled(color: Theme.night))
                }
                .padding(.horizontal, 12).padding(.vertical, 9)
                .glass()
            }
        }
    }

    static func bearing(from a: CLLocationCoordinate2D, to b: CLLocationCoordinate2D) -> Double {
        let lat1 = a.latitude * .pi / 180, lat2 = b.latitude * .pi / 180, dLon = (b.longitude - a.longitude) * .pi / 180
        let y = sin(dLon) * cos(lat2), x = cos(lat1) * sin(lat2) - sin(lat1) * cos(lat2) * cos(dLon)
        return (atan2(y, x) * 180 / .pi + 360).truncatingRemainder(dividingBy: 360)
    }
}

// Shown once, the first time the app opens.
struct Welcome: View {
    let done: (_ offline: Bool) -> Void

    private func row(_ symbol: String, _ title: String, _ text: String) -> some View {
        HStack(alignment: .top, spacing: 14) {
            Image(systemName: symbol).font(.system(size: 20, weight: .semibold)).foregroundStyle(.white)
                .frame(width: 44, height: 44).background(Theme.sage, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
            VStack(alignment: .leading, spacing: 2) {
                Text(title).font(.headline)
                Text(text).font(.subheadline).foregroundStyle(.secondary)
            }
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 22) {
            Spacer()
            Text("Off-Road Field Guide").font(.largeTitle.weight(.bold))
            row("map.fill", "Whose land is it", "Public land, parcel lines, roads, trails, camps and mines on one map.")
            row("record.circle", "Record your drive", "Miles, time, marked spots, and the way back to where you started.")
            row("antenna.radiowaves.left.and.right.slash", "Works offline", "Download maps before you leave and they stay on the phone.")
            Text("Next, the phone asks to use your location. It is used to show where you are and to record tracks. Tracks stay on this phone unless you sign in to save them to an account.")
                .font(.footnote).foregroundStyle(.secondary)
            Spacer()
            Button { done(false) } label: { Label("Show me the map", systemImage: "location.fill") }.buttonStyle(Filled(wide: true))
            Button { done(true) } label: { Label("Download offline maps", systemImage: "arrow.down.circle.fill") }.buttonStyle(Filled(color: Theme.sage, wide: true))
        }
        .padding(24)
        .background(Theme.sand.ignoresSafeArea())
        .foregroundStyle(Theme.night)
        .interactiveDismissDisabled()
    }
}
