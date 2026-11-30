import SwiftUI
import MapKit

// A base map kept on the phone for when there is no signal: USGS topographic tiles (public domain) for the area around town.
@MainActor
final class OfflineMap: ObservableObject {
    static var centre: (lat: Double, lon: Double) { (Region.current.centre.latitude, Region.current.centre.longitude) }
    static let reach = 0.45              // degrees each way: about a 60-mile square
    static let zooms = 8...14            // out to trail level

    @Published var done = 0
    @Published var total = 0
    @Published var running = false
    @Published var saved = UserDefaults.standard.bool(forKey: "offlineMapSaved-" + Region.current.id)
    private var stop = false

    nonisolated static let folder: URL = {
        let url = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0].appendingPathComponent("tiles")
        try? FileManager.default.createDirectory(at: url, withIntermediateDirectories: true)
        return url
    }()

    nonisolated static func file(_ z: Int, _ x: Int, _ y: Int) -> URL { folder.appendingPathComponent("\(z)-\(x)-\(y).png") }

    nonisolated static func remote(_ z: Int, _ x: Int, _ y: Int) -> URL {
        URL(string: "https://basemap.nationalmap.gov/arcgis/rest/services/USGSTopo/MapServer/tile/\(z)/\(y)/\(x)")!
    }

    private static func column(_ lon: Double, _ z: Int) -> Int { Int(floor((lon + 180) / 360 * pow(2, Double(z)))) }
    private static func row(_ lat: Double, _ z: Int) -> Int {
        let r = lat * .pi / 180
        return Int(floor((1 - log(tan(r) + 1 / cos(r)) / .pi) / 2 * pow(2, Double(z))))
    }

    // Every tile that covers the area, from far out to trail level.
    static func wanted() -> [(Int, Int, Int)] {
        var list: [(Int, Int, Int)] = []
        for z in zooms {
            let x0 = column(centre.lon - reach, z), x1 = column(centre.lon + reach, z)
            let y0 = row(centre.lat + reach, z), y1 = row(centre.lat - reach, z)
            for x in x0...x1 { for y in y0...y1 { list.append((z, x, y)) } }
        }
        return list
    }

    nonisolated private static func fetch(_ t: (Int, Int, Int)) async {
        guard let (data, response) = try? await URLSession.shared.data(from: remote(t.0, t.1, t.2)),
              (response as? HTTPURLResponse)?.statusCode == 200, data.count > 100 else { return }
        try? data.write(to: file(t.0, t.1, t.2))
    }

    // Fetches what is missing, eight tiles at a time. Safe to stop and start again: it carries on where it left off.
    func download() async {
        if running { return }
        running = true
        stop = false
        let all = OfflineMap.wanted()
        let missing = all.filter { !FileManager.default.fileExists(atPath: OfflineMap.file($0.0, $0.1, $0.2).path) }
        total = all.count
        done = all.count - missing.count
        var at = 0
        while at < missing.count && !stop {
            let batch = Array(missing[at..<min(at + 8, missing.count)])
            await withTaskGroup(of: Void.self) { group in
                for tile in batch { group.addTask { await OfflineMap.fetch(tile) } }
            }
            at += batch.count
            done += batch.count
        }
        let left = all.filter { !FileManager.default.fileExists(atPath: OfflineMap.file($0.0, $0.1, $0.2).path) }.count
        saved = left * 50 < all.count          // a few tiles can fail on a weak connection; 98 percent counts as saved
        UserDefaults.standard.set(saved, forKey: "offlineMapSaved-" + Region.current.id)
        running = false
    }

    func cancel() { stop = true }

    func delete() {
        stop = true
        try? FileManager.default.removeItem(at: OfflineMap.folder)
        try? FileManager.default.createDirectory(at: OfflineMap.folder, withIntermediateDirectories: true)
        saved = false
        done = 0
        for region in Region.all { UserDefaults.standard.set(false, forKey: "offlineMapSaved-" + region.id) }
    }
}

// Draws the topo map: from the phone when the tile is saved, from the web otherwise.
final class OfflineTiles: MKTileOverlay {
    override func loadTile(at path: MKTileOverlayPath, result: @escaping (Data?, Error?) -> Void) {
        if let data = try? Data(contentsOf: OfflineMap.file(path.z, path.x, path.y)) { result(data, nil); return }
        URLSession.shared.dataTask(with: OfflineMap.remote(path.z, path.x, path.y)) { data, response, error in
            if let data, (response as? HTTPURLResponse)?.statusCode == 200 { result(data, nil) } else { result(nil, error ?? URLError(.badServerResponse)) }
        }.resume()
    }
}
