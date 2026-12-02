import SwiftUI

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
    @State private var showSaved = false
    @State private var fullScreen = false
    @State private var pinName = ""
    @Environment(\.scenePhase) private var phase

    var body: some View {
        ZStack {
            MapBox(model: map, store: store).ignoresSafeArea()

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
                        RoundButton(symbol: "arrow.down.right.and.arrow.up.left") { withAnimation(.spring(response: 0.35)) { fullScreen = false } }
                            .opacity(0.85)
                    }
                    .padding(.horizontal, 12)
                    Spacer()
                    if let parcel = map.picked {
                        ParcelCard(info: parcel) { map.picked = nil }.padding(.horizontal, 12).padding(.bottom, 8)
                    }
                }
                .padding(.top, 8)
                .transition(.opacity)
            } else {
                VStack(spacing: 10) {
                    QuickBar(map: map) { showLayers = true }
                    HStack {
                        Spacer()
                        VStack(spacing: 10) {
                            RoundButton(symbol: "arrow.up.left.and.arrow.down.right") { withAnimation(.spring(response: 0.35)) { fullScreen = true } }
                            RoundButton(symbol: "location.fill") { map.followMe() }
                            RoundButton(symbol: "list.bullet") { showSaved = true }
                        }
                        .padding(.trailing, 12)
                    }
                    Spacer()
                    if let parcel = map.picked {
                        ParcelCard(info: parcel) { map.picked = nil }.padding(.horizontal, 12)
                    }
                    RecordBar(tracker: tracker) { finished in
                        if let finished { store.add(track: finished) }
                    }
                    .padding(.horizontal, 12)
                    .padding(.bottom, 8)
                }
                .padding(.top, 8)
                .transition(.opacity)
            }
        }
        .statusBarHidden(fullScreen)
        .onChange(of: tracker.points.count) { _ in map.drawLive(tracker.points.map { $0.coordinate }) }
        // A parcel file opened from Mail or Files ("Open in Trail") is copied into the app and shown.
        .onOpenURL { url in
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
                try? "Copy .pmtiles parcel files into this folder, then open Trail > Layers.\n".write(to: note, atomically: true, encoding: .utf8)
            }
        }
        .onChange(of: store.waypoints) { _ in map.showWaypoints(store.waypoints) }
        .task {
            map.onMove = { w, s, e, n, z in
                Task { await downloads.follow(west: w, south: s, east: e, north: n, zoom: z) { map.loadParcels() } }
            }
        }
        // Coming back to the app picks up parcel files that were copied in while it was in the background.
        .onChange(of: phase) { now in if now == .active { map.loadParcels() } }
        .sheet(isPresented: $showLayers) { LayersSheet(map: map, downloads: downloads).presentationDetents([.medium, .large]) }
        .sheet(isPresented: $showSaved) {
            SavedSheet(store: store, carryOn: { track in
                showSaved = false
                tracker.start(from: track)
            }) { track in
                showSaved = false
                map.showSaved(track.points.map { $0.coordinate })
            } goTo: { pin in
                showSaved = false
                map.go(to: pin.coordinate)
            }
        }
        .alert("New waypoint", isPresented: Binding(get: { map.pendingPin != nil }, set: { if !$0 { map.pendingPin = nil } })) {
            TextField("Name", text: $pinName)
            Button("Save") {
                if let c = map.pendingPin {
                    store.add(waypoint: Waypoint(name: pinName.isEmpty ? "Waypoint" : pinName, lat: c.latitude, lon: c.longitude))
                }
                pinName = ""
                map.pendingPin = nil
            }
            Button("Cancel", role: .cancel) { pinName = ""; map.pendingPin = nil }
        } message: {
            Text("Press and hold anywhere on the map to drop one.")
        }
    }
}

// The row of quick switches across the top of the map. It scrolls sideways; "More" opens the full list.
struct QuickBar: View {
    @ObservedObject var map: MapModel
    let more: () -> Void

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                Chip(title: "Satellite", symbol: "globe.americas.fill", color: Color(red: 0.15, green: 0.35, blue: 0.75), on: map.basemap == "imagery") {
                    map.basemap = map.basemap == "imagery" ? "topo" : "imagery"
                }
                Chip(title: "Terrain", symbol: "mountain.2.fill", color: Color(red: 0.35, green: 0.30, blue: 0.25), on: map.showTerrain) { map.showTerrain.toggle() }
                Chip(title: "Public land", symbol: "square.stack.3d.up.fill", color: Color(red: 0.75, green: 0.55, blue: 0.10), on: map.showLand) { map.showLand.toggle() }
                if !map.parcelAreas.isEmpty {
                    Chip(title: "Parcels", symbol: "square.grid.2x2.fill", color: Color(red: 0.93, green: 0.42, blue: 0.0), on: map.showParcels) { map.showParcels.toggle() }
                }
                ForEach(Quick.groups.filter { map.canUse($0) }) { group in
                    Chip(title: group.title, symbol: group.symbol, color: Color(group.color), on: map.isOn(group)) { map.flip(group) }
                }
                Chip(title: "More", symbol: "slider.horizontal.3", color: .gray, on: false, action: more)
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 2)
        }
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

// Shown above the record bar after a tap on a parcel.
struct ParcelCard: View {
    let info: ParcelInfo
    let close: () -> Void
    var body: some View {
        HStack(alignment: .top, spacing: 10) {
            VStack(alignment: .leading, spacing: 3) {
                if info.layer.isEmpty {
                    Text(info.owner.isEmpty ? "Owner not listed" : info.owner).font(.headline)
                    Text(info.id.isEmpty ? "No parcel number" : "Parcel " + info.id).font(.footnote).foregroundStyle(.secondary).textSelection(.enabled)
                } else {
                    Text(info.id.isEmpty ? info.layer : info.id).font(.headline)
                    if !info.id.isEmpty { Text(info.layer).font(.footnote).foregroundStyle(.secondary) }
                    if !info.owner.isEmpty { Text(info.owner.capitalized).font(.footnote).foregroundStyle(.secondary) }
                }
                if !info.elevation.isEmpty { Label(info.elevation, systemImage: "mountain.2").font(.footnote.weight(.semibold)).foregroundStyle(.secondary) }
            }
            Spacer()
            Button(action: close) { Image(systemName: "xmark.circle.fill").font(.title3).foregroundStyle(.secondary) }
        }
        .padding(12)
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 16))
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
                .background(.regularMaterial, in: Circle())
        }
        .foregroundStyle(.primary)
        .shadow(radius: 2)
    }
}

// The strip along the bottom: start or stop recording, with distance and time while it runs.
struct RecordBar: View {
    @ObservedObject var tracker: Tracker
    let finished: (Track?) -> Void

    var body: some View {
        HStack(spacing: 14) {
            if tracker.recording {
                VStack(alignment: .leading, spacing: 2) {
                    Text(String(format: "%.2f mi", tracker.miles)).font(.title3.weight(.semibold)).monospacedDigit()
                    Text(tracker.clock + "  ·  " + tracker.elevationText).font(.footnote).foregroundStyle(.secondary).monospacedDigit()
                }
                Spacer()
                Button {
                    finished(tracker.stop())
                } label: {
                    Label("Stop", systemImage: "stop.fill").font(.headline).padding(.horizontal, 18).padding(.vertical, 10)
                }
                .buttonStyle(.borderedProminent).tint(.red)
            } else {
                Text(tracker.note.isEmpty ? "Ready to record a track" : tracker.note).font(.footnote).foregroundStyle(.secondary)
                Spacer()
                Button {
                    tracker.start()
                } label: {
                    Label("Record", systemImage: "record.circle").font(.headline).padding(.horizontal, 18).padding(.vertical, 10)
                }
                .buttonStyle(.borderedProminent).tint(.green)
            }
        }
        .padding(12)
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 16))
    }
}

struct LayersSheet: View {
    @ObservedObject var map: MapModel
    @ObservedObject var downloads: ParcelDownloads
    var body: some View {
        NavigationStack {
            Form {
                Section("Base map") {
                    Picker("Base map", selection: $map.basemap) {
                        Text("Topo").tag("topo")
                        Text("Satellite").tag("imagery")
                    }
                    .pickerStyle(.segmented)
                }
                Section {
                    Toggle("Public land", isOn: $map.showLand)
                    if map.showLand {
                        HStack {
                            Text("Strength")
                            Slider(value: $map.landOpacity, in: 0.15...0.9)
                        }
                    }
                } header: {
                    Text("Land layers")
                } footer: {
                    Text("Colors show which agency manages the land (BLM, Forest Service, Park Service, state and others). Boundaries are approximate and are not a legal boundary.")
                }
                ForEach(Overlays.groups, id: \.self) { group in
                    Section(group) {
                        ForEach(Overlays.all.filter { $0.group == group }) { layer in
                            Toggle(layer.title, isOn: Binding(
                                get: { map.overlaysOn.contains(layer.id) },
                                set: { on in if on { map.overlaysOn.insert(layer.id) } else { map.overlaysOn.remove(layer.id) } }))
                        }
                    }
                }
                DownloadSection(downloads: downloads) { map.loadParcels() }
                if !map.offlineLayers.isEmpty {
                    Section {
                        ForEach(Offline.looks.filter { map.offlineLayers.contains($0.0) }, id: \.0) { name, look in
                            Toggle(isOn: Binding(
                                get: { !map.offlineHidden.contains(name) },
                                set: { on in if on { map.offlineHidden.remove(name) } else { map.offlineHidden.insert(name) } })) {
                                HStack(spacing: 8) {
                                    Circle().fill(Color(look.color)).frame(width: 12, height: 12)
                                    Text(look.title)
                                }
                            }
                        }
                    } header: {
                        Text("Downloaded layers (work with no signal)")
                    } footer: {
                        Text("These show once you zoom in to about a county. Tap a road, a dot or an area for its name. Dashed lines have limits on use.")
                    }
                }
                Section {
                    Toggle("Parcel boundaries", isOn: $map.showParcels)
                } header: {
                    Text("Parcels")
                } footer: {
                    if map.parcelAreas.isEmpty {
                        Text("No parcel files yet. In the Files app, copy .pmtiles files into On My iPhone > Trail, then come back here.")
                    } else {
                        Text("Loaded: " + map.parcelAreas.joined(separator: ", ") + ". Zoom in until the outlines appear, then tap one for its parcel number and owner. From county assessor records; not a legal boundary.")
                    }
                }
            }
            .navigationTitle("Layers")
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}

struct SavedSheet: View {
    @ObservedObject var store: Store
    let carryOn: (Track) -> Void
    let show: (Track) -> Void
    let goTo: (Waypoint) -> Void

    var body: some View {
        NavigationStack {
            List {
                Section("Tracks") {
                    if store.tracks.isEmpty { Text("No tracks yet. Tap Record on the map.").foregroundStyle(.secondary) }
                    ForEach(store.tracks) { track in
                        HStack {
                            Button { show(track) } label: {
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(track.name).foregroundStyle(.primary)
                                    Text(String(format: "%.2f mi  ·  %@", track.miles, track.started.formatted(date: .abbreviated, time: .shortened)))
                                        .font(.footnote).foregroundStyle(.secondary)
                                }
                            }
                            Spacer()
                            Button { carryOn(track) } label: { Image(systemName: "record.circle") }
                                .buttonStyle(.borderless)
                                .accessibilityLabel("Continue this track")
                            if let file = store.gpxFile(for: track) {
                                ShareLink(item: file) { Image(systemName: "square.and.arrow.up") }
                                    .buttonStyle(.borderless)
                            }
                        }
                    }
                    .onDelete { store.removeTracks(at: $0) }
                }
                Section("Waypoints") {
                    if store.waypoints.isEmpty { Text("Press and hold on the map to drop a waypoint.").foregroundStyle(.secondary) }
                    ForEach(store.waypoints) { pin in
                        Button { goTo(pin) } label: {
                            VStack(alignment: .leading, spacing: 2) {
                                Text(pin.name).foregroundStyle(.primary)
                                Text(String(format: "%.5f, %.5f", pin.lat, pin.lon)).font(.footnote).foregroundStyle(.secondary)
                            }
                        }
                    }
                    .onDelete { store.removeWaypoints(at: $0) }
                }
            }
            .navigationTitle("Saved")
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}
