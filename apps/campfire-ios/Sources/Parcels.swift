import SwiftUI
import MapKit

// Property lines in La Paz County: each parcel's outline, its number and its street address. No owner names.
// They come from the site in small squares, fetched only when the map is zoomed in close, and are kept on the phone for a month.
struct Parcel: Equatable {
    let id: String
    let addresses: [String]
    let shapes: [[[CLLocationCoordinate2D]]]      // each shape: the outer edge, then any holes
    static func == (a: Parcel, b: Parcel) -> Bool { a.id == b.id }

    // The county's own map viewer, opened on this parcel.
    var countyMap: URL {
        let home = "https://experience.arcgis.com/experience/581c93d5bfba4514a3449a79d63b1ad7/"
        let number = id.filter { $0.isLetter || $0.isNumber }
        return URL(string: home + "#data_s=where:d76d6862528741c6ad7d63cd4bc56807-19e47a37516-layer-208-19e46f4df39-layer-3:ParcelNumber%3D%27" + number + "%27&zoom_to_selection=true") ?? URL(string: home)!
    }
    var title: String { addresses.first ?? "No street address on record" }
    var more: String? {
        guard addresses.count > 1 else { return nil }
        return addresses.count > 6 ? "\(addresses.count) addresses on this parcel, including " + addresses[1..<5].joined(separator: "; ") + "."
            : "Also: " + addresses.dropFirst().joined(separator: "; ")
    }
    func has(_ p: CLLocationCoordinate2D) -> Bool {
        shapes.contains { rings in
            guard let outer = rings.first, LandStore.inside(p.latitude, p.longitude, outer) else { return false }
            return !rings.dropFirst().contains { LandStore.inside(p.latitude, p.longitude, $0) }
        }
    }
    func overlay(_ title: String) -> MKMultiPolygon { Parcel.overlay(shapes, title) }
    static func overlay(_ shapes: [[[CLLocationCoordinate2D]]], _ title: String) -> MKMultiPolygon {
        let made = MKMultiPolygon(shapes.compactMap { rings -> MKPolygon? in
            guard let outer = rings.first else { return nil }
            let holes = rings.dropFirst().map { MKPolygon(coordinates: $0, count: $0.count) }
            return MKPolygon(coordinates: outer, count: outer.count, interiorPolygons: holes.isEmpty ? nil : Array(holes))
        })
        made.title = title
        return made
    }
}

@MainActor
final class ParcelStore: ObservableObject {
    static var covered: Bool { Region.current.id == "quartzsite" }      // the only county that has said yes
    static let closeEnough = 0.025                                      // degrees across the map

    @Published private(set) var shown: [MKMultiPolygon] = []
    @Published private(set) var key = ""
    @Published private(set) var tooFar = false
    @Published private(set) var failed = false
    private var step = 0.05
    private var have: Set<String> = []
    private var cells: [String: (parcels: [Parcel], overlay: MKMultiPolygon)] = [:]
    private var loading: Set<String> = []
    private var on = false
    private var region: MKCoordinateRegion?

    func turn(_ on: Bool) { self.on = on; refresh() }
    func moved(_ region: MKCoordinateRegion) { self.region = region; if on { refresh() } }

    private func show(_ want: [String]) {
        let ready = want.filter { cells[$0] != nil }
        let now = ready.joined(separator: ",")
        if now != key { shown = ready.compactMap { cells[$0]?.overlay }; key = now }
    }

    private func refresh() {
        guard on, let r = region else { show([]); if tooFar { tooFar = false }; return }
        let far = r.span.longitudeDelta > ParcelStore.closeEnough
        if tooFar != far { tooFar = far }
        if far { show([]); return }
        if have.isEmpty { loadIndex(); return }
        let s = r.center.latitude - r.span.latitudeDelta / 2, n = r.center.latitude + r.span.latitudeDelta / 2
        let w = r.center.longitude - r.span.longitudeDelta / 2, e = r.center.longitude + r.span.longitudeDelta / 2
        var want: [String] = []
        for i in Int((s / step).rounded(.down))...Int((n / step).rounded(.down)) {
            for j in Int((w / step).rounded(.down))...Int((e / step).rounded(.down)) where have.contains("\(i)_\(j)") { want.append("\(i)_\(j)") }
        }
        show(want)
        for name in want where cells[name] == nil && !loading.contains(name) {
            loading.insert(name)
            Task {
                let parcels = await Task.detached(priority: .userInitiated) { await ParcelStore.file(name).flatMap { ParcelStore.parse($0) } }.value
                loading.remove(name)
                if let parcels {
                    cells[name] = (parcels, Parcel.overlay(parcels.flatMap { $0.shapes }, "parcel"))
                    if failed { failed = false }
                    refresh()
                } else { failed = true }
            }
        }
    }

    private func loadIndex() {
        guard !loading.contains("index") else { return }
        loading.insert("index")
        Task {
            let data = await ParcelStore.file("index")
            loading.remove("index")
            guard let data, let json = (try? JSONSerialization.jsonObject(with: data)) as? [String: Any], let list = json["cells"] as? [String], !list.isEmpty else { failed = true; return }
            step = json["step"] as? Double ?? step
            have = Set(list)
            failed = false
            refresh()
        }
    }

    func at(_ p: CLLocationCoordinate2D) -> Parcel? {
        guard on, !tooFar else { return nil }
        return cells["\(Int((p.latitude / step).rounded(.down)))_\(Int((p.longitude / step).rounded(.down)))"]?.parcels.first { $0.has(p) }
    }

    // The phone's own copy while it is under a month old, then the site, then an older copy if there is no signal.
    nonisolated static func file(_ name: String) async -> Data? {
        let folder = FileManager.default.urls(for: .cachesDirectory, in: .userDomainMask)[0].appendingPathComponent("parcels")
        let copy = folder.appendingPathComponent(name + ".json")
        let saved = try? Data(contentsOf: copy)
        if let saved, let made = (try? FileManager.default.attributesOfItem(atPath: copy.path))?[.modificationDate] as? Date, Date().timeIntervalSince(made) < 30 * 86400 { return saved }
        guard let site = URL(string: "https://qcampfire.com/parcels/" + name + ".json"),
              let (data, response) = try? await URLSession.shared.data(from: site), (response as? HTTPURLResponse)?.statusCode == 200 else { return saved }
        try? FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        try? data.write(to: copy)
        return data
    }

    nonisolated static func parse(_ data: Data) -> [Parcel]? {
        guard let list = (try? JSONSerialization.jsonObject(with: data)) as? [[Any]] else { return nil }
        return list.compactMap { row in
            guard row.count > 1, let id = row[0] as? String, let shapes = row[1] as? [[String]] else { return nil }
            return Parcel(id: id, addresses: row.count > 2 ? (row[2] as? [String] ?? []) : [], shapes: shapes.map { $0.map { LandStore.decode($0) } })
        }
    }
}

// Acres, zoning and land type for one parcel, asked of the county's own public map service when the parcel is tapped.
// Owners are never asked for. The wording matches the website.
enum ParcelFacts {
    struct Row: Identifiable, Equatable { let id: String; let value: String }

    private static func ask(_ layer: String, _ field: String, _ id: String, _ want: String) async -> [[String: Any]]? {
        var parts = URLComponents(string: "https://services6.arcgis.com/gIny5CoMAYD3k5X9/arcgis/rest/services/" + layer + "/query")
        parts?.queryItems = [URLQueryItem(name: "f", value: "json"), URLQueryItem(name: "where", value: field + "='" + id.filter { $0.isLetter || $0.isNumber } + "'"),
                             URLQueryItem(name: "outFields", value: want), URLQueryItem(name: "returnGeometry", value: "false")]
        guard let url = parts?.url else { return nil }
        var request = URLRequest(url: url)
        request.timeoutInterval = 12
        guard let (data, _) = try? await URLSession.shared.data(for: request),
              let json = (try? JSONSerialization.jsonObject(with: data)) as? [String: Any],
              let found = json["features"] as? [[String: Any]] else { return nil }
        return found.compactMap { $0["attributes"] as? [String: Any] }
    }

    private static func landType(_ text: String) -> String? {
        if text.contains("RESIDEN") { return "Residential" }
        if text.contains("VACANT") { return "Vacant, farm or nonprofit" }
        if text.contains("COMMERCIAL") || text.contains("MANUFACT") { return "Commercial or industrial" }
        if text.contains("RAILROAD") { return "Railroad" }
        if ["GAS", "WATER", "PIPE", "TELECOM"].contains(where: { text.contains($0) }) { return "Utility" }
        return nil
    }

    // Nil when the county did not answer.
    static func rows(_ id: String) async -> [Row]? {
        async let details = ask("Parcels_Joined_AssessorDetails/FeatureServer/0", "ParcelNumber", id, "acres,Legal_Class_Description")
        async let town = ask("LaPazData_gdb/FeatureServer/5", "name", id, "zoningcode,zonedefinations")
        async let county = ask("ParcelJoinZoning/FeatureServer/4", "ParcelNumber", id, "ZONE")
        let d = await details, t = await town, c = await county
        if d == nil && t == nil && c == nil { return nil }
        func clean(_ value: Any?) -> String { (value as? String ?? "").trimmingCharacters(in: .whitespaces) }
        var made: [Row] = []
        if let acres = d?.first?["acres"] as? Double, acres > 0 { made.append(Row(id: "Acres", value: String(format: acres < 10 ? "%.2f" : "%.1f", acres))) }
        let code = clean(t?.first?["zoningcode"]), name = clean(t?.first?["zonedefinations"]), far = clean(c?.first?["ZONE"])
        if !code.isEmpty {
            made.append(Row(id: "Zoning", value: name.isEmpty || name == code ? code : name + " (" + code + ")"))
        } else if far.range(of: "^[A-Za-z0-9][A-Za-z0-9 /&|-]*$", options: .regularExpression) != nil {
            made.append(Row(id: "Zoning", value: far))
        }
        var types: [String] = []
        for row in d ?? [] { if let kind = landType(clean(row["Legal_Class_Description"])), !types.contains(kind) { types.append(kind) } }
        if !types.isEmpty { made.append(Row(id: "Land type", value: types.joined(separator: "; "))) }
        return made
    }
}

// What a tapped parcel shows at the bottom of the map.
struct ParcelCard: View {
    let parcel: Parcel
    let close: () -> Void
    @Environment(\.openURL) private var openURL
    @State private var facts: [ParcelFacts.Row] = []
    @State private var factsNote = "Getting acres and zoning…"

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(parcel.title).font(.headline)
                    Text("La Paz County parcel " + parcel.id).font(.subheadline).foregroundColor(.secondary).textSelection(.enabled)
                }
                Spacer()
                Button(action: close) { Image(systemName: "xmark.circle.fill").font(.title2).foregroundColor(.secondary) }
                    .accessibilityLabel("Close")
            }
            if let more = parcel.more { Text(more).font(.subheadline) }
            if !factsNote.isEmpty { Text(factsNote).font(.subheadline).foregroundColor(.secondary) }
            ForEach(facts) { row in
                HStack(alignment: .top, spacing: 10) {
                    Text(row.id).font(.subheadline.weight(.semibold)).frame(width: 84, alignment: .leading)
                    Text(row.value).font(.subheadline)
                }
            }
            Button {
                openURL(parcel.countyMap)
            } label: {
                Label("County details", systemImage: "building.columns.fill").labelStyle(CenteredLabel()).frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)
            Text("Opens the county's map on this lot, after you agree to its notice. Not a survey or a legal boundary.")
                .font(.caption).foregroundColor(.secondary)
        }
        .padding()
        .background(.regularMaterial)
        .cornerRadius(16)
        .padding()
        .task(id: parcel.id) {
            facts = []
            factsNote = "Getting acres and zoning…"
            let found = await ParcelFacts.rows(parcel.id)
            if Task.isCancelled { return }
            facts = found ?? []
            factsNote = found == nil ? "The county did not answer. Check your signal." : ""
        }
    }
}
