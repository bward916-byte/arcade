import SwiftUI
import MapKit

// One old mine or prospect, from the public USGS mineral records the site keeps for each town.
struct Mine: Identifiable, Hashable {
    let id: String          // USGS record number
    let name: String
    let lat: Double
    let lon: Double
    let minerals: String
    let status: String      // Past Producer, Prospect, Occurrence, Producer
    let workings: String    // Surface, Underground
    var district = ""       // "Plomosa district, eastern part", where the records name one
    var summary: String {
        [minerals, status.lowercased(), workings.lowercased()].filter { !$0.isEmpty }.joined(separator: " · ")
    }
    var record: URL? { URL(string: "https://mrdata.usgs.gov/mrds/show-mrds.php?dep_id=" + id) }
}

// The name of a mining district, set in the middle of its outline.
final class DistrictLabel: NSObject, MKAnnotation {
    let coordinate: CLLocationCoordinate2D
    let name: String
    let count: Int
    var title: String? { name + " district" }
    var subtitle: String? { "Approximate: drawn around the \(count) mines recorded in it" }
    init(_ name: String, _ count: Int, _ at: CLLocationCoordinate2D) { self.name = name; self.count = count; self.coordinate = at }
}

final class MineSpot: NSObject, MKAnnotation {
    let mine: Mine
    let coordinate: CLLocationCoordinate2D
    var title: String? { mine.name }
    var subtitle: String? { mine.summary }
    init(_ mine: Mine) {
        self.mine = mine
        self.coordinate = CLLocationCoordinate2D(latitude: mine.lat, longitude: mine.lon)
    }
}

// Loads the town's mines the first time the layer is switched on, and keeps a copy on the phone for places with no signal.
@MainActor
final class MineStore: ObservableObject {
    @Published var mines: [Mine] = []
    @Published var loading = false
    @Published var districts: [MKPolygon] = []          // approximate outlines, each titled "district"
    @Published var labels: [DistrictLabel] = []
    private var loaded = false

    private var cacheFile: URL {
        FileManager.default.urls(for: .cachesDirectory, in: .userDomainMask)[0].appendingPathComponent(Region.current.file("mines") + ".json")
    }

    func load() async {
        if loaded || loading { return }
        loading = true
        defer { loading = false }
        var data = try? Data(contentsOf: cacheFile)
        if let (fresh, response) = try? await URLSession.shared.data(from: Site.base.appendingPathComponent("mines.json")),
           (response as? HTTPURLResponse)?.statusCode == 200, fresh.count > 2 {
            try? fresh.write(to: cacheFile)
            data = fresh
        }
        guard let data, let rows = (try? JSONSerialization.jsonObject(with: data)) as? [[Any]] else { return }
        mines = rows.compactMap { r in
            guard r.count >= 7, let name = r[0] as? String, let lat = (r[1] as? NSNumber)?.doubleValue, let lon = (r[2] as? NSNumber)?.doubleValue else { return nil }
            return Mine(id: r[6] as? String ?? "\(lat),\(lon)", name: name, lat: lat, lon: lon,
                        minerals: r[3] as? String ?? "", status: r[4] as? String ?? "", workings: r[5] as? String ?? "",
                        district: r.count > 7 ? (r[7] as? String ?? "") : "")
        }
        loaded = !mines.isEmpty
        await loadDistricts()
    }

    private func loadDistricts() async {
        let file = FileManager.default.urls(for: .cachesDirectory, in: .userDomainMask)[0].appendingPathComponent(Region.current.file("districts") + ".json")
        var data = try? Data(contentsOf: file)
        if let (fresh, response) = try? await URLSession.shared.data(from: Site.base.appendingPathComponent("districts.json")),
           (response as? HTTPURLResponse)?.statusCode == 200, fresh.count > 2 {
            try? fresh.write(to: file)
            data = fresh
        }
        guard let data, let rows = (try? JSONSerialization.jsonObject(with: data)) as? [[Any]] else { return }
        var shapes: [MKPolygon] = [], names: [DistrictLabel] = []
        for r in rows {
            guard r.count >= 5, let name = r[0] as? String, let n = (r[1] as? NSNumber)?.intValue,
                  let lat = (r[2] as? NSNumber)?.doubleValue, let lon = (r[3] as? NSNumber)?.doubleValue, let ring = r[4] as? [[NSNumber]] else { continue }
            let pts = ring.filter { $0.count > 1 }.map { CLLocationCoordinate2D(latitude: $0[0].doubleValue, longitude: $0[1].doubleValue) }
            guard pts.count >= 3 else { continue }
            let shape = MKPolygon(coordinates: pts, count: pts.count)
            shape.title = "district"
            shapes.append(shape)
            names.append(DistrictLabel(name, n, CLLocationCoordinate2D(latitude: lat, longitude: lon)))
        }
        districts = shapes
        labels = names
    }
}

// What a tapped mine shows: the record's few facts, a safety note, and the way to the full USGS record.
struct MineSheet: View {
    let mine: Mine
    @Environment(\.dismiss) private var dismiss
    var body: some View {
        NavigationStack {
            List {
                Section {
                    if !mine.district.isEmpty { LabeledContent("Mining district", value: mine.district) }
                    if !mine.minerals.isEmpty { LabeledContent("Minerals", value: mine.minerals) }
                    if !mine.status.isEmpty { LabeledContent("Record says", value: mine.status) }
                    if !mine.workings.isEmpty { LabeledContent("Workings", value: mine.workings) }
                    LabeledContent("Position", value: String(format: "%.4f, %.4f", mine.lat, mine.lon))
                } footer: {
                    Text("From the US Geological Survey's public mineral records. Positions can be off by a quarter mile or more, and a record does not mean the ground is open to the public: many old mines are on private land or active claims.")
                }
                Section {
                    Label("Stay out of old mine shafts and tunnels. They collapse, hold bad air and hide drops.", systemImage: "exclamationmark.triangle.fill")
                        .foregroundColor(.red).font(.subheadline)
                }
                Section {
                    if let url = mine.record { Link(destination: url) { Label("Open the USGS record", systemImage: "arrow.up.right.square") } }
                    if let url = URL(string: "https://maps.apple.com/?daddr=\(mine.lat),\(mine.lon)") { Link(destination: url) { Label("Directions", systemImage: "arrow.triangle.turn.up.right.diamond") } }
                }
            }
            .navigationTitle(mine.name)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .confirmationAction) { Button("Done") { dismiss() } } }
        }
        .presentationDetents([.medium, .large])
    }
}
