import SwiftUI

// What someone is out there to do. Picking one shows the layers that help with it and switches the main ones on.
enum Outing: String, CaseIterable, Identifiable {
    case offroad, camping, rocks, hiking, history, owners
    var id: String { rawValue }
    var title: String {
        switch self {
        case .offroad: return "Off-road"
        case .camping: return "Camping & RV"
        case .rocks: return "Rocks & prospecting"
        case .hiking: return "Hiking"
        case .history: return "History"
        case .owners: return "Land & owners"
        }
    }
    var symbol: String {
        switch self {
        case .offroad: return "car.fill"
        case .camping: return "tent.fill"
        case .rocks: return "hammer.fill"
        case .hiking: return "figure.walk"
        case .history: return "building.columns.fill"
        case .owners: return "square.grid.2x2.fill"
        }
    }
}

// One layer as people see it: a single switch, whether it is drawn from a file on the phone or over the internet.
struct LayerItem: Identifiable {
    let id: String
    let title: String
    let why: String             // what it is good for, or what to watch out for
    let family: String
    let uses: [Outing]        // who it helps; every activity for the stay-out layers
    var files: [String] = []    // downloaded files that draw it
    var live: [String] = []     // internet layers used until a file is on the phone
    var extra = false           // listed for its activities, but not switched on by picking one
    var personal = false        // left out of copies from the App Store
}

// Hiking trails come in one file per part of the country, so a phone only holds the parts it has been to.
enum HikeRegions {
    // File, the name shown for it, and the box it covers: west, south, east, north.
    static let all: [(file: String, title: String, box: [Double])] = [
        ("hike_southwest", "Southwest", [-126, 24, -102, 37]),
        ("hike_mountain", "Rocky Mountains", [-114, 37, -102, 50]),
        ("hike_northwest", "Northwest", [-126, 37, -114, 50]),
        ("hike_central", "Central states", [-102, 24, -83, 50]),
        ("hike_east", "East", [-83, 24, -66, 50]),
        ("hike_alaska", "Alaska", [-180, 50, -126, 72]),
        ("hike_hawaii", "Hawaii", [-161, 18, -154, 23]),
    ]
    static let files = all.map { $0.file }

    // The files for what is on screen. Zoomed far out, only the one under the middle of the map.
    static func near(_ view: [Double]?) -> Set<String> {
        guard var v = view, v.count == 4 else { return [] }
        if v[2] - v[0] > 4 {
            let x = (v[0] + v[2]) / 2, y = (v[1] + v[3]) / 2
            v = [x, y, x, y]
        }
        return Set(all.filter { $0.box[0] <= v[2] && $0.box[2] >= v[0] && $0.box[1] <= v[3] && $0.box[3] >= v[1] }.map { $0.file })
    }
}

enum LayerList {
    static let families = ["Roads and trails", "Camps and supplies", "Rocks and mines", "History", "Nature and terrain", "Stay out or special rules"]

    static let all: [LayerItem] = everything.filter { !$0.personal || !Release.isStore }

    private static let everything: [LayerItem] = [
        LayerItem(id: "roads_open", title: "BLM roads, open", why: "Open to motor vehicles.", family: families[0],
                  uses: [.offroad, .camping, .rocks], files: ["blm_roads_public"], live: ["blm_routes"]),
        LayerItem(id: "roads_limited", title: "BLM roads, limited", why: "Limits apply, such as season or vehicle type. Read the signs.", family: families[0],
                  uses: [.offroad, .camping, .rocks], files: ["blm_roads_limited"], live: ["blm_routes"]),
        LayerItem(id: "trails_motor", title: "BLM motor trails, open", why: "Trails open to off-road vehicles. Hikers share them.", family: families[0],
                  uses: [.offroad, .hiking], files: ["blm_trails_motor"], live: ["blm_routes"]),
        LayerItem(id: "trails_limited", title: "BLM motor trails, limited", why: "Only some vehicles or seasons. Read the signs.", family: families[0],
                  uses: [.offroad], files: ["blm_trails_limited"], live: ["blm_routes"]),
        LayerItem(id: "forest_routes", title: "National forest roads and trails", why: "Where motor vehicles are allowed. A few forests are missing from the data.", family: families[0],
                  uses: [.offroad, .camping], files: ["fs_roads", "fs_trails"], live: ["fs_routes"]),
        LayerItem(id: "hike_trails", title: "Hiking trails", why: "From federal and state agencies. City and county park trails are often missing. Check signs before you go.", family: families[0],
                  uses: [.hiking], files: HikeRegions.files),
        LayerItem(id: "ohv", title: "OHV areas", why: "Places set aside for off-road riding.", family: families[0],
                  uses: [.offroad], files: ["blm_ohv_areas"], live: ["blm_rec"]),
        LayerItem(id: "access", title: "Public access across private land", why: "Legal ways through private land to public land.", family: families[0],
                  uses: [.offroad, .owners], files: ["blm_access"]),
        LayerItem(id: "imagery", title: "Tracks seen from the air", why: "Found by computer in aerial photos. Not designated routes, and may be closed.", family: families[0],
                  uses: [.offroad], files: ["imagery_tracks"], extra: true),

        LayerItem(id: "camping", title: "BLM campgrounds", why: "Developed places to camp.", family: families[1],
                  uses: [.camping], files: ["blm_camping"], live: ["blm_rec"]),
        LayerItem(id: "rec_sites", title: "BLM recreation sites", why: "Day-use areas, picnic spots and visitor sites.", family: families[1],
                  uses: [.camping, .hiking], files: ["blm_rec_sites"], live: ["blm_rec"]),
        LayerItem(id: "forest_rec", title: "National forest recreation sites", why: "Forest campgrounds, trailheads and picnic areas.", family: families[1],
                  uses: [.camping, .hiking], files: ["fs_rec_sites"], live: ["fs_rec"]),
        LayerItem(id: "places", title: "Toilets, water, overlooks, boat ramps", why: "Handy stops on BLM land.", family: families[1],
                  uses: [.camping, .hiking], files: ["blm_places"]),
        LayerItem(id: "fuel", title: "Fuel stations", why: "Plan your range. Check hours before you count on one.", family: families[1],
                  uses: [.offroad, .camping], files: ["osm_fuel"]),
        LayerItem(id: "water", title: "Drinking water and RV dumps", why: "Fill up and empty tanks.", family: families[1],
                  uses: [.camping], files: ["osm_water"]),
        LayerItem(id: "propane", title: "Propane", why: "Refills and bottle exchanges. Call ahead, hours vary.", family: families[1],
                  uses: [.camping], files: ["osm_propane"]),
        LayerItem(id: "ltva", title: "Long-term visitor areas", why: "Camp for months with a BLM permit. Most other BLM land has a 14-day limit.", family: families[1],
                  uses: [.camping], files: ["blm_ltva"]),
        LayerItem(id: "fires", title: "Wildfires", why: "Current fires in red, contained ones in grey. New fires can take hours to appear, and closures are not shown.", family: families[1],
                  uses: [.camping, .hiking, .offroad]),

        LayerItem(id: "rockhound", title: "BLM rockhounding sites", why: "Places BLM lists for collecting rocks.", family: families[2],
                  uses: [.rocks], files: ["blm_rockhound"]),
        LayerItem(id: "mines", title: "Mines and prospects", why: "Shows what was dug where. Stay out of old shafts and tunnels.", family: families[2],
                  uses: [.rocks, .history], files: ["mines"]),
        LayerItem(id: "claims", title: "Mining claims", why: "Someone may hold the mineral rights here. Check before you dig.", family: families[2],
                  uses: [.rocks], files: ["claims"]),
        LayerItem(id: "fossils", title: "Rock likely to hold fossils", why: "Bones and teeth on federal land need a permit. Ask before collecting.", family: families[2],
                  uses: [.rocks], files: ["blm_fossils"], extra: true),
        LayerItem(id: "geology", title: "Geology", why: "Rock type and age. Tap the map to read what is under a spot.", family: families[2],
                  uses: [.rocks], live: ["geology"], extra: true),
        LayerItem(id: "grid", title: "Township and section grid", why: "Matches the legal descriptions on claims and deeds.", family: families[2],
                  uses: [.rocks, .owners], live: ["plss"], extra: true),

        LayerItem(id: "historic", title: "Ghost towns and old sites", why: "Look, take photos, leave everything where it is.", family: families[3],
                  uses: [.history], files: ["historic"]),
        LayerItem(id: "nrhp", title: "Historic places", why: "On the National Register. Many are private buildings, so look from the road.", family: families[3],
                  uses: [.history], files: ["nrhp"]),
        LayerItem(id: "rock_art", title: "Rock art sites", why: "Petroglyphs and pictographs that agencies list for visitors. Never touch, chalk or trace them.", family: families[3],
                  uses: [.history], files: ["rock_art"]),
        LayerItem(id: "rock_art_more", title: "More rock art sites", why: "From OpenStreetMap and old place names. Not checked, and only in your own test copies.", family: families[3],
                  uses: [.history], files: ["rock_art_more"], personal: true),
        LayerItem(id: "oldtopo", title: "Historical topo maps", why: "Old roads, camps and mines that newer maps leave out.", family: families[3],
                  uses: [.history, .rocks], live: ["oldtopo"], extra: true),
        LayerItem(id: "names", title: "Place names", why: "Names of washes, peaks and valleys.", family: families[3],
                  uses: [.history, .hiking], live: ["names"], extra: true),

        LayerItem(id: "trailheads", title: "BLM trailheads", why: "Where to park and start.", family: families[4],
                  uses: [.hiking, .offroad], files: ["blm_trailheads"], live: ["blm_rec"]),
        LayerItem(id: "springs", title: "Springs", why: "May be dry. Treat the water before drinking.", family: families[4],
                  uses: [.hiking, .camping], files: ["springs"]),
        LayerItem(id: "hot_springs", title: "Hot springs", why: "From a 1980 federal list. Many are on private land, and some are hot enough to scald.", family: families[4],
                  uses: [.hiking, .camping], files: ["hot_springs"], extra: true),
        LayerItem(id: "gauges", title: "Stream gauges", why: "Live river and wash flow. Look before a water crossing.", family: families[4],
                  uses: [.offroad, .hiking], extra: true),
        LayerItem(id: "washes", title: "Washes and streams", why: "Shows where water runs in a storm.", family: families[4],
                  uses: [.hiking, .offroad], live: ["water"], extra: true),
        LayerItem(id: "contours", title: "Contour lines", why: "Closer lines mean steeper ground.", family: families[4],
                  uses: [.hiking], live: ["contours"], extra: true),
        LayerItem(id: "steep", title: "Steep ground", why: "Yellow is over 15°, orange over 25°, red over 35°.", family: families[4],
                  uses: [.offroad, .hiking], live: ["steep"], extra: true),
        LayerItem(id: "rivers", title: "Wild and scenic rivers", why: "Protected rivers worth a visit.", family: families[4],
                  uses: [.hiking], files: ["blm_wild_rivers"]),
        LayerItem(id: "burns", title: "Past fires", why: "Burned since 2000. Expect dead trees, washouts and closed roads.", family: families[4],
                  uses: [.offroad, .hiking, .camping], files: ["burn_scars"], extra: true),
        LayerItem(id: "horses", title: "Wild horse and burro areas", why: "Watch from a distance and do not feed them.", family: families[4],
                  uses: [.hiking, .camping], files: ["blm_horse_areas"], extra: true),

        LayerItem(id: "wilderness", title: "Wilderness", why: "No motor vehicles or bikes.", family: families[5],
                  uses: Outing.allCases, files: ["wilderness"], live: ["fs_wild", "blm_wild"]),
        LayerItem(id: "study", title: "Wilderness study areas", why: "Motor travel is limited.", family: families[5],
                  uses: Outing.allCases, files: ["blm_wilderness_study"], live: ["blm_wild"]),
        LayerItem(id: "military", title: "Military land", why: "Usually closed, and may hold unexploded shells.", family: families[5],
                  uses: Outing.allCases, files: ["military"]),
        LayerItem(id: "tribal", title: "Tribal lands", why: "You may need the tribe's permission or a permit.", family: families[5],
                  uses: Outing.allCases, files: ["tribal_lands"], live: ["tribal"]),
        LayerItem(id: "monuments", title: "Monuments and conservation areas", why: "Extra rules on driving, camping and collecting.", family: families[5],
                  uses: Outing.allCases, files: ["blm_monuments"], live: ["monuments"]),
        LayerItem(id: "special", title: "BLM special areas", why: "Extra rules protect plants, wildlife or old sites.", family: families[5],
                  uses: Outing.allCases, files: ["blm_acec"]),
    ]

    static func item(_ id: String) -> LayerItem? { all.first { $0.id == id } }
    // What picking these activities switches on.
    static func main(_ activities: Set<Outing>) -> Set<String> {
        Set(all.filter { !$0.extra && !activities.isDisjoint(with: $0.uses) }.map { $0.id })
    }
}

extension MapModel {
    func onPhone(_ item: LayerItem) -> Bool { item.files.contains { offlineLayers.contains($0) } }

    // Turns the switches into what the map draws: the file when it is on the phone, otherwise the internet layer.
    func resolveLayers() {
        var hidden = offlineHidden, live = pinnedOverlays
        for item in LayerList.all {
            let on = layersOn.contains(item.id)
            if on { hidden.subtract(item.files) } else { hidden.formUnion(item.files) }
            if on, !onPhone(item) { live.formUnion(item.live) }
        }
        if hidden != offlineHidden { offlineHidden = hidden }
        if live != overlaysOn { overlaysOn = live }
    }

    // The first time this version runs, whatever was showing before stays on.
    func adoptOldSwitches() {
        guard UserDefaults.standard.object(forKey: "layersOn") == nil else { return }
        layersOn = Set(LayerList.all.filter { item in item.files.contains { offlineLayers.contains($0) && !offlineHidden.contains($0) } }.map { $0.id })
        let old = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0].appendingPathComponent("wildfires.pmtiles")
        if FileManager.default.fileExists(atPath: old.path), !offlineHidden.contains("wildfires") { layersOn.insert("fires") }
    }

    func pick(_ activity: Outing) {
        var now = activities
        if now.contains(activity) {
            now.remove(activity)
            // Only switches off what nothing else that is picked still needs.
            layersOn.subtract(LayerList.all.filter { $0.uses.contains(activity) && now.isDisjoint(with: $0.uses) && !myLayers.contains($0.id) }.map { $0.id })
            if activity == .owners { showParcels = false }
        } else {
            now.insert(activity)
            layersOn.formUnion(LayerList.main([activity]).union(myLayers))
            showLand = true
            if activity == .owners { showParcels = true }
        }
        activities = now
    }

    func plainMap() {
        activities = []
        layersOn = []
        showLand = false
        showParcels = false
    }
}

struct LayersSheet: View {
    @ObservedObject var map: MapModel
    @ObservedObject var downloads: ParcelDownloads
    @State private var everything = false
    @State private var files = false

    private var listed: [LayerItem] {
        everything || map.activities.isEmpty ? LayerList.all : LayerList.all.filter { !map.activities.isDisjoint(with: $0.uses) || map.myLayers.contains($0.id) }
    }
    // Files behind the listed layers that are not on the phone yet.
    private var missing: [OfferedFile] {
        let names = Set(listed.flatMap { $0.files })
        let near = HikeRegions.near(downloads.lastView)
        return downloads.offered.filter { f in
            names.contains(f.area) && !downloads.have(f) && (!HikeRegions.files.contains(f.area) || near.contains(f.area))
        }
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    Wrap(spacing: 8) {
                        ForEach(Outing.allCases) { a in
                            Chip(title: a.title, symbol: a.symbol, color: Theme.rust, on: map.activities.contains(a)) { map.pick(a) }
                        }
                        Chip(title: "Plain map", symbol: "map", color: .gray, on: false) { map.plainMap() }
                    }
                    .padding(.vertical, 4)
                    .listRowInsets(EdgeInsets(top: 6, leading: 12, bottom: 6, trailing: 12))
                    .listRowBackground(Color.clear)
                } header: {
                    Text("What are you doing?")
                } footer: {
                    Text("Pick one or more. The layers that help are switched on, and land to stay out of is always marked.")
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
                if !map.activities.isEmpty {
                    Picker("Layers to list", selection: $everything) {
                        Text("For this trip").tag(false)
                        Text("All layers").tag(true)
                    }
                    .pickerStyle(.segmented)
                    .listRowInsets(EdgeInsets())
                    .listRowBackground(Color.clear)
                }
                Section {
                    Toggle(isOn: $map.showLand) { LayerText(title: "Public land colors", why: "Which agency manages the land. Edges are approximate.") }
                    if map.showLand {
                        HStack {
                            Image(systemName: "circle.lefthalf.filled").foregroundStyle(.secondary)
                            Slider(value: $map.landOpacity, in: 0.15...0.9).accessibilityLabel("How strong the land colors are")
                        }
                    }
                    Toggle(isOn: $map.showParcels) { LayerText(title: "Parcel lines", why: "Zoom in to see them, then tap one for its number and owner. Approximate, not legal boundaries.") }
                    if map.showParcels {
                        Toggle(isOn: $map.showOwners) { LayerText(title: "Owner names on the map", why: "From county assessor records, where the county allows it.") }
                        Toggle(isOn: $map.landAlerts) { LayerText(title: "Warn me on private parcels", why: "While you are recording a track.") }
                    }
                } header: {
                    Text("Whose land it is")
                }
                ForEach(LayerList.families, id: \.self) { family in
                    let rows = listed.filter { $0.family == family }
                    if !rows.isEmpty {
                        Section {
                            ForEach(rows) { item in
                                LayerRow(map: map, downloads: downloads, item: item, tags: everything || map.activities.isEmpty)
                                if item.id == "fires" { FireAlertRow(map: map) }
                            }
                        } header: {
                            Text("\(family)  ·  \(rows.filter { map.layersOn.contains($0.id) }.count) of \(rows.count) on")
                        }
                    }
                }
                Section {
                    if !missing.isEmpty {
                        let mb = Double(missing.reduce(0) { $0 + $1.bytes }) / 1_048_576
                        Button { Task { await downloads.downloadAll(missing) { map.loadParcels() } } } label: {
                            Label(String(format: "Save these layers for offline (%.0f MB)", max(1, mb)), systemImage: "arrow.down.circle.fill")
                        }
                        .buttonStyle(Filled(wide: true)).disabled(downloads.busy != nil)
                    }
                    Button { files = true } label: { Label("Downloads and parcel files", systemImage: "folder.fill") }
                        .buttonStyle(Filled(color: Theme.sage, wide: true))
                } footer: {
                    Text((downloads.note.isEmpty ? "" : downloads.note + "\n\n")
                         + "Star a layer to keep it on whatever you pick above. A green check means the layer is on this phone and works offline. The wave symbol means it needs a signal. Most layers show once you zoom in to about a county.\n\nWildfires are from the National Interagency Fire Center. Hiking trails and stream gauges are from the U.S. Geological Survey. Geology is from Macrostrat (CC-BY 4.0). Historic places are from the National Park Service, past fires from the National Interagency Fire Center, and hot springs from a NOAA list. Fuel, water, propane and some rock art sites are from OpenStreetMap contributors. Tracks seen from the air are from Microsoft Road Detections. Both are under the Open Database License.")
                }
            }
            .navigationTitle("Layers")
            .navigationBarTitleDisplayMode(.inline)
            .navigationDestination(isPresented: $files) {
                Form { DownloadSection(downloads: downloads) { map.loadParcels() } }
                    .navigationTitle("Downloads")
                    .navigationBarTitleDisplayMode(.inline)
            }
            .task { if downloads.offered.isEmpty { await downloads.check() } }
        }
    }
}

struct LayerText: View {
    let title: String
    let why: String
    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(title)
            Text(why).font(.footnote).foregroundStyle(.secondary).fixedSize(horizontal: false, vertical: true)
        }
    }
}

// One layer: how it looks on the map, what it is for, whether it works offline, and its switch.
struct LayerRow: View {
    @ObservedObject var map: MapModel
    @ObservedObject var downloads: ParcelDownloads
    let item: LayerItem
    let tags: Bool

    // The file behind this layer; for hiking trails, the one for the part of the country on screen.
    private var file: OfferedFile? {
        let near = HikeRegions.near(downloads.lastView)
        return downloads.offered.first { item.files.contains($0.area) && (item.id != "hike_trails" || near.contains($0.area)) }
    }
    private var here: Bool { item.id == "hike_trails" ? file.map { downloads.have($0) } ?? map.onPhone(item) : map.onPhone(item) }

    var body: some View {
        let starred = map.myLayers.contains(item.id)
        HStack(alignment: .top, spacing: 10) {
        // A starred layer stays on whatever activity is picked.
        Button {
            if starred { map.myLayers.remove(item.id) } else { map.myLayers.insert(item.id); map.layersOn.insert(item.id) }
        } label: {
            Image(systemName: starred ? "star.fill" : "star").font(.system(size: 13, weight: .bold)).foregroundStyle(.white)
                .frame(width: 28, height: 28)
                .background(starred ? Theme.rust : Color.gray.opacity(0.45), in: RoundedRectangle(cornerRadius: 8, style: .continuous))
        }
        .buttonStyle(.plain)
        .accessibilityLabel(starred ? "Starred: stays on. Tap to unstar \(item.title)" : "Star \(item.title) to keep it on")
        Toggle(isOn: Binding(
            get: { map.layersOn.contains(item.id) },
            set: { on in if on { map.layersOn.insert(item.id) } else { map.layersOn.remove(item.id); map.myLayers.remove(item.id) } })) {
            HStack(alignment: .top, spacing: 12) {
                if let look = item.id == "fires" ? Offline.fire : item.files.compactMap({ Offline.look($0) }).first {
                    Swatch(look: look)
                } else {
                    Image(systemName: "square.3.layers.3d").foregroundStyle(.secondary).frame(width: 28, height: 28)
                }
                VStack(alignment: .leading, spacing: 3) {
                    LayerText(title: item.title, why: item.why)
                    if tags {
                        Text(item.uses.count == Outing.allCases.count ? "For everyone" : "For " + item.uses.map { $0.title }.joined(separator: ", "))
                            .font(.caption.weight(.semibold)).foregroundStyle(Theme.rust)
                    }
                    state
                }
            }
        }
        }
    }

    @ViewBuilder private var state: some View {
        if item.id == "fires" {
            // Fires are asked for again as long as the layer is on, so the row says how old they are.
            if map.firesBusy {
                note("Checking for fires…", "arrow.triangle.2.circlepath", .secondary)
            } else if map.fires == nil {
                note("Needs a signal the first time", "antenna.radiowaves.left.and.right", .secondary)
            } else if map.firesFresh {
                note("Checked \(map.firesChecked)", "checkmark.circle.fill", Theme.sage)
            } else {
                note("Out of date. Last checked \(map.firesChecked)", "exclamationmark.triangle.fill", Theme.rust)
            }
        } else if item.id == "gauges" {
            if map.gaugesBusy { note("Reading the gauges…", "arrow.triangle.2.circlepath", .secondary) } else { note("Needs a signal", "antenna.radiowaves.left.and.right", .secondary) }
        } else if here {
            note("Works offline", "checkmark.circle.fill", Theme.sage)
        } else if let file, downloads.busy == file.file {
            ProgressView(value: downloads.progress).frame(maxWidth: 120)
        } else if !item.live.isEmpty {
            note("Needs a signal", "antenna.radiowaves.left.and.right", .secondary)
        } else if let file {
            note(String(format: "Downloads when switched on (%.1f MB)", max(0.1, Double(file.bytes) / 1_048_576)), "arrow.down.circle", .secondary)
        } else {
            note("Not on this phone yet", "arrow.down.circle", .secondary)
        }
    }

    // Icon and words on one line. (Inside a switch's label the system would stack them.)
    private func note(_ text: String, _ symbol: String, _ color: Color) -> some View {
        HStack(spacing: 5) { Image(systemName: symbol); Text(text) }
            .font(.caption).foregroundStyle(color).padding(.top, 1)
    }
}

// Under the Wildfires row: a notice when a new fire starts nearby.
struct FireAlertRow: View {
    @ObservedObject var map: MapModel
    @State private var on = FireWatch.on
    @State private var refused = false

    var body: some View {
        Toggle(isOn: Binding(get: { on }, set: { want in
            if want {
                Task {
                    let ok = await FireWatch.enable()
                    on = ok
                    refused = !ok
                    if ok { await map.announceFires() }
                }
            } else {
                FireWatch.on = false
                on = false
            }
        })) {
            HStack(alignment: .top, spacing: 12) {
                Image(systemName: "bell.badge.fill").font(.system(size: 13, weight: .bold)).foregroundStyle(.white)
                    .frame(width: 28, height: 28).background(Theme.rust, in: RoundedRectangle(cornerRadius: 8, style: .continuous))
                LayerText(title: "Alert me to fires nearby",
                          why: refused ? "Notifications are switched off for Field Guide. Turn them on in the Settings app, then switch this on again."
                                       : "A notification when a fire that is not contained is within 25 miles of you or one of your waypoints. The phone decides how often to check, so it can run an hour or more behind.")
            }
        }
    }
}
