import SwiftUI
import Security

// Keeps the access key in the phone's keychain rather than in plain settings.
enum KeyStore {
    private static let base: [String: Any] = [kSecClass as String: kSecClassGenericPassword, kSecAttrAccount as String: "parcelKey"]
    static func read() -> String {
        var query = base
        query[kSecReturnData as String] = true
        var out: AnyObject?
        guard SecItemCopyMatching(query as CFDictionary, &out) == errSecSuccess, let data = out as? Data else { return "" }
        return String(data: data, encoding: .utf8) ?? ""
    }
    static func save(_ key: String) {
        SecItemDelete(base as CFDictionary)
        guard !key.isEmpty else { return }
        var item = base
        item[kSecValueData as String] = Data(key.utf8)
        SecItemAdd(item as CFDictionary, nil)
    }
}

// One parcel file offered by the server.
struct OfferedFile: Codable, Identifiable {
    let file: String
    let bytes: Int
    // West, south, east, north edges of what the file covers, when the server lists them.
    var bounds: [Double]?
    var id: String { file }
    var area: String { file.replacingOccurrences(of: ".pmtiles", with: "") }
}

// Fetches parcel files from an address the user types in and keeps them in the app's Documents folder.
// The address is whatever serves the tiles folder: the PC on home Wi-Fi today, a web host later.
@MainActor
final class ParcelDownloads: ObservableObject {
    @Published var address: String = UserDefaults.standard.string(forKey: "parcelServer") ?? ParcelDownloads.home {
        didSet { UserDefaults.standard.set(address, forKey: "parcelServer") }
    }
    // Where the parcel files are kept unless another address is typed in.
    static let home = "https://api.github.com/repos/bward916-byte/trail-data/contents"
    // The access key for a private store. Empty for a public address.
    @Published var key: String = KeyStore.read() {
        didSet { KeyStore.save(key.trimmingCharacters(in: .whitespacesAndNewlines)) }
    }
    static let builtInKey: String = {
        guard let file = Bundle.main.url(forResource: "parcelkey", withExtension: "txt"), let text = try? String(contentsOf: file, encoding: .utf8) else { return "" }
        return text.trimmingCharacters(in: .whitespacesAndNewlines)
    }()
    @Published var offered: [OfferedFile] = []
    @Published var grid: OfferedFile?       // the "who manages the land" look-up file, when the store has one
    @Published var supplies: OfferedFile?   // nearest fuel and water, searched on the phone
    @Published var places: OfferedFile?     // names and positions for Near me and finding by name
    private var placesMore: OfferedFile?
    @Published var lastView: [Double]?      // west, south, east, north of the map when it last stopped moving
    @Published var busy: String?            // the file being downloaded
    @Published var progress = 0.0           // how much of it has arrived, 0 to 1
    @Published var queue = ""               // "2 of 5" when several are going one after another
    private var watcher: NSKeyValueObservation?
    @Published var note = ""

    private var base: URL? {
        var text = address.trimmingCharacters(in: .whitespaces)
        if text.isEmpty { return nil }
        if !text.contains("://") { text = "http://" + text }
        if !text.hasSuffix("/") { text += "/" }
        return URL(string: text)
    }

    // A request for one file. With a key it asks GitHub for the file itself rather than a description of it.
    private func request(_ name: String) -> URLRequest? {
        guard let base else { return nil }
        var r = URLRequest(url: base.appendingPathComponent(name))
        // A key typed into the screen wins; otherwise the one the app was built with is used.
        var secret = key.trimmingCharacters(in: .whitespacesAndNewlines)
        if secret.isEmpty { secret = ParcelDownloads.builtInKey }
        if !secret.isEmpty {
            r.setValue("Bearer " + secret, forHTTPHeaderField: "Authorization")
            r.setValue("application/vnd.github.raw+json", forHTTPHeaderField: "Accept")
        }
        return r
    }

    private var docs: URL { FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0] }

    // When on, parcel files for the part of the map on screen download by themselves.
    @Published var automatic: Bool = UserDefaults.standard.object(forKey: "autoParcels") as? Bool ?? true {
        didSet { UserDefaults.standard.set(automatic, forKey: "autoParcels") }
    }
    private var checkedOnce = false
    private var refused: Set<String> = []

    // Called each time the map stops moving. Only when zoomed in to about a county, so a glance at the whole
    // state does not start a dozen downloads; at most two files per stop.
    func follow(west: Double, south: Double, east: Double, north: Double, zoom: Double, then done: @escaping () -> Void) async {
        lastView = [west, south, east, north]
        guard automatic, busy == nil else { return }
        if !checkedOnce {
            checkedOnce = true
            await check()
            // Fetched once, wherever the map is: they let "You are on" and nearest fuel and water work offline.
            if let grid, !have(grid) { await download(grid, then: {}) }
            if let supplies, !have(supplies) { await download(supplies, then: {}) }
            if let places, !have(places) { await download(places, then: {}) }
            if let placesMore, !have(placesMore) { await download(placesMore, then: {}) }
        }
        guard zoom >= 9 else { return }
        let wanted = offered.filter { item in
            guard Areas.state(item.area) != nil, let b = item.bounds, b.count == 4, !refused.contains(item.file), !have(item) else { return false }
            return b[0] <= east && b[2] >= west && b[1] <= north && b[3] >= south
        }
        let picked = Array(wanted.prefix(2))
        defer { queue = "" }
        for (n, item) in picked.enumerated() {
            queue = picked.count > 1 ? "\(n + 1) of \(picked.count)" : ""
            await download(item, then: done)
            if !note.isEmpty { refused.insert(item.file); return }
        }
    }

    // Everything that helps offline where the map is now: every map layer (they cover the whole country), the parcel
    // files for the counties on screen, and the two look-up files.
    var areaPack: [OfferedFile] {
        let near = HikeRegions.near(lastView)
        var pack = offered.filter { Areas.state($0.area) == nil && (!HikeRegions.files.contains($0.area) || near.contains($0.area)) }
        if let v = lastView {
            pack += offered.filter { item in
                guard Areas.state(item.area) != nil, let b = item.bounds, b.count == 4 else { return false }
                return b[0] <= v[2] && b[2] >= v[0] && b[1] <= v[3] && b[3] >= v[1]
            }
        }
        if let grid { pack.append(grid) }
        if let supplies { pack.append(supplies) }
        if let places { pack.append(places) }
        return pack.filter { !have($0) }
    }

    func have(_ item: OfferedFile) -> Bool {
        let size = (try? docs.appendingPathComponent(item.file).resourceValues(forKeys: [.fileSizeKey]).fileSize) ?? -1
        return size == item.bytes
    }

    func check() async {
        guard let ask = request("index.json") else { note = "Type the address first."; return }
        note = "Checking..."
        do {
            let (data, response) = try await URLSession.shared.data(for: ask)
            let code = (response as? HTTPURLResponse)?.statusCode ?? 0
            if code == 401 || code == 403 || code == 404 {
                offered = []
                note = key.isEmpty && ParcelDownloads.builtInKey.isEmpty ? "This store is private. Paste the access key above." : "The key was not accepted (answer \(code))."
                return
            }
            var listed = try JSONDecoder().decode([OfferedFile].self, from: data)
            // The hiking trail files are in a list of their own, which versions before 1.1 do not read.
            if let more = request("hike.json"), let (extra, answer) = try? await URLSession.shared.data(for: more), (answer as? HTTPURLResponse)?.statusCode == 200,
               let found = try? JSONDecoder().decode([OfferedFile].self, from: extra) { listed += found }
            grid = listed.first { $0.file == LandGrid.fileName }
            supplies = listed.first { $0.file == Supplies.fileName }
            places = listed.first { $0.file == Places.fileName }
            placesMore = Release.isStore ? nil : listed.first { $0.file == Places.moreName }
            offered = listed.filter { $0.file.hasSuffix(".pmtiles") && !$0.file.contains("/") && !Offline.retired.contains($0.area) && Release.allows($0.area) && !(Release.isStore && Release.personal.contains($0.area)) }
            note = offered.isEmpty ? "The server has no files." : ""
        } catch {
            offered = []
            note = "Could not reach that address: " + error.localizedDescription
        }
    }

    // Fetches every file not already on the phone, one after another.
    func downloadAll(_ list: [OfferedFile], then done: () -> Void) async {
        let todo = list.filter { !have($0) }
        defer { queue = "" }
        for (n, item) in todo.enumerated() {
            queue = todo.count > 1 ? "\(n + 1) of \(todo.count)" : ""
            await download(item, then: done)
            if !note.isEmpty { return }
        }
    }

    // A download that reports how many bytes have arrived, so the bar can move.
    private func fetch(_ ask: URLRequest, size: Int) async throws -> (URL, URLResponse) {
        try await withCheckedThrowingContinuation { (done: CheckedContinuation<(URL, URLResponse), Error>) in
            let task = URLSession.shared.downloadTask(with: ask) { temp, response, error in
                if let error { done.resume(throwing: error); return }
                guard let temp, let response else { done.resume(throwing: URLError(.badServerResponse)); return }
                // The system deletes its copy when this returns, so it is moved first.
                let kept = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
                do { try FileManager.default.moveItem(at: temp, to: kept); done.resume(returning: (kept, response)) }
                catch { done.resume(throwing: error) }
            }
            watcher = task.observe(\.countOfBytesReceived) { [weak self] t, _ in
                let part = size > 0 ? min(1, Double(t.countOfBytesReceived) / Double(size)) : 0
                Task { @MainActor in self?.progress = part }
            }
            task.resume()
        }
    }

    func download(_ item: OfferedFile, then done: () -> Void) async {
        guard let ask = request(item.file), busy == nil else { return }
        busy = item.file
        progress = 0
        note = ""
        defer { watcher = nil }
        do {
            let (temp, response) = try await fetch(ask, size: item.bytes)
            guard (response as? HTTPURLResponse)?.statusCode == 200 else { throw URLError(.badServerResponse) }
            let target = docs.appendingPathComponent(item.file)
            try? FileManager.default.removeItem(at: target)
            try FileManager.default.moveItem(at: temp, to: target)
            if item.file == LandGrid.fileName { LandGrid.reload() }
            if item.file == Supplies.fileName { Supplies.reload() }
            if item.file == Places.fileName || item.file == Places.moreName { Places.reload() }
            done()
        } catch {
            note = "Download failed: " + error.localizedDescription
        }
        busy = nil
    }
}

// The part of the Layers screen that downloads parcel files.
// Parcel files are named by state and county ("nc_wake"); everything else is a map layer.
// What a public App Store copy may show. Test copies (TestFlight, Xcode, the simulator) still show everything,
// so data waiting on permission can be tried out without being published.
enum Release {
    // States whose parcel data has written permission.
    // Maryland and Virginia allow boundaries only; their files were checked and carry no owner names.
    // New Jersey (Office of GIS, Dec 16 2026): free to use and redistribute with credit; its files carry no owner names.
    static let cleared: Set<String> = ["ny", "mt", "mn", "wi", "md", "va", "nj"]
    // Single counties whose own office has given permission, where the rest of the state has not.
    // Pinal (County GIS, Dec 16 2026): only its open data download is authorized; the file is built from that, lines and numbers only.
    // Riverside (Assessor, Dec 24 2026): boundaries and parcel numbers are open data; its file carries no owner names.
    static let clearedCounties: Set<String> = ["az_cochise", "az_navajo", "az_pinal", "ca_riverside"]
    // Cleared for boundaries and parcel numbers only: owner names stay hidden.
    static let noNames: Set<String> = ["md", "va"]
    // Layer files that stay out of copies from the App Store.
    static let personal: Set<String> = ["rock_art_more"]

    static let isStore: Bool = {
        #if DEBUG || targetEnvironment(simulator)
        return false
        #else
        return Bundle.main.appStoreReceiptURL?.lastPathComponent != "sandboxReceipt"
        #endif
    }()

    static func allows(_ area: String) -> Bool {
        guard isStore, Areas.state(area) != nil else { return true }
        return cleared.contains(String(area.prefix(2))) || clearedCounties.contains(area)
    }

    static func owner(_ name: String, in area: String) -> String {
        isStore && noNames.contains(String(area.prefix(2))) ? "" : name
    }
}

enum Areas {
    static let states: [String: String] = [
        "al": "Alabama", "ak": "Alaska", "az": "Arizona", "ar": "Arkansas", "ca": "California", "co": "Colorado", "ct": "Connecticut",
        "de": "Delaware", "dc": "District of Columbia", "fl": "Florida", "ga": "Georgia", "hi": "Hawaii", "id": "Idaho", "il": "Illinois",
        "in": "Indiana", "ia": "Iowa", "ks": "Kansas", "ky": "Kentucky", "la": "Louisiana", "me": "Maine", "md": "Maryland",
        "ma": "Massachusetts", "mi": "Michigan", "mn": "Minnesota", "ms": "Mississippi", "mo": "Missouri", "mt": "Montana",
        "ne": "Nebraska", "nv": "Nevada", "nh": "New Hampshire", "nj": "New Jersey", "nm": "New Mexico", "ny": "New York",
        "nc": "North Carolina", "nd": "North Dakota", "oh": "Ohio", "ok": "Oklahoma", "or": "Oregon", "pa": "Pennsylvania",
        "ri": "Rhode Island", "sc": "South Carolina", "sd": "South Dakota", "tn": "Tennessee", "tx": "Texas", "ut": "Utah",
        "vt": "Vermont", "va": "Virginia", "wa": "Washington", "wv": "West Virginia", "wi": "Wisconsin", "wy": "Wyoming",
    ]
    static func state(_ area: String) -> String? {
        guard Offline.look(area) == nil, area.count > 3, area.dropFirst(2).first == "_" else { return nil }
        return states[String(area.prefix(2))]
    }
    static func county(_ area: String) -> String {
        String(area.dropFirst(3)).split(separator: "_").map { $0.prefix(1).uppercased() + $0.dropFirst() }.joined(separator: " ")
    }
}

// One file in the list: its name, size and a button.
struct FileRow: View {
    @ObservedObject var downloads: ParcelDownloads
    let item: OfferedFile
    let title: String
    let loaded: () -> Void

    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                Text(String(format: "%.1f MB", Double(item.bytes) / 1_048_576)).font(.footnote).foregroundStyle(.secondary)
            }
            Spacer()
            if downloads.busy == item.file {
                ProgressView(value: downloads.progress).frame(width: 70)
            } else if downloads.have(item) {
                Image(systemName: "checkmark.circle.fill").foregroundStyle(.green)
            } else {
                Button("Download") { Task { await downloads.download(item, then: loaded) } }
                    .buttonStyle(Filled())
                    .disabled(downloads.busy != nil)
            }
        }
    }
}

struct DownloadSection: View {
    @ObservedObject var downloads: ParcelDownloads
    let loaded: () -> Void

    private var layers: [OfferedFile] { downloads.offered.filter { Areas.state($0.area) == nil } }
    private var byState: [(String, [OfferedFile])] {
        let groups = Dictionary(grouping: downloads.offered.compactMap { f in Areas.state(f.area).map { ($0, f) } }, by: { $0.0 })
        return groups.map { ($0.key, $0.value.map { $0.1 }.sorted { $0.area < $1.area }) }.sorted { $0.0 < $1.0 }
    }

    var body: some View {
        Section {
            let pack = downloads.areaPack
            if !pack.isEmpty {
                let mb = Double(pack.reduce(0) { $0 + $1.bytes }) / 1_048_576
                Button { Task { await downloads.downloadAll(pack, then: loaded) } } label: {
                    Label(String(format: "Download everything for this area (%.0f MB)", mb), systemImage: "square.and.arrow.down.on.square.fill")
                }
                .buttonStyle(Filled(wide: true)).disabled(downloads.busy != nil)
            } else if downloads.lastView != nil && !downloads.offered.isEmpty {
                Label("Everything for this area is on the phone", systemImage: "checkmark.circle.fill").foregroundStyle(Theme.sage)
            }
            Toggle(isOn: $downloads.automatic) { IconLabel(title: "Download parcels where I look", symbol: "location.viewfinder", color: .blue) }
            Button { Task { await downloads.check() } } label: { IconLabel(title: "Check for new files", symbol: "arrow.clockwise", color: .teal) }
                .foregroundStyle(.primary)
            // Only needed for files on a home computer; the built-in store needs nothing typed.
            DisclosureGroup("Advanced") {
                Text("Address, e.g. 192.168.1.20:8080").font(.caption).foregroundStyle(.secondary)
                TextField("", text: $downloads.address)
                    .keyboardType(.URL)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
                Text("Access key (only if asked for)").font(.caption).foregroundStyle(.secondary)
                SecureField("", text: $downloads.key)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
            }
        } header: {
            Text("Download parcels and layers")
        } footer: {
            Text(downloads.note.isEmpty ? "Files are kept on this phone and work offline. \"Everything for this area\" gets every map layer, the hiking trails for this part of the country, and the parcels for the counties on screen. With the switch on, zooming in to a county fetches its parcels." : downloads.note)
        }
        if !layers.isEmpty {
            Section("Map layers") {
                if layers.contains(where: { !downloads.have($0) }) {
                    Button { Task { await downloads.downloadAll(layers, then: loaded) } } label: { Label("Download all layers", systemImage: "arrow.down.circle.fill") }
                        .buttonStyle(Filled(wide: true)).disabled(downloads.busy != nil)
                }
                ForEach(layers) { item in FileRow(downloads: downloads, item: item, title: Offline.look(item.area)?.title ?? item.area, loaded: loaded) }
                if let grid = downloads.grid { FileRow(downloads: downloads, item: grid, title: "Whose land you are on, offline", loaded: loaded) }
            }
        }
        if !byState.isEmpty {
            Section("Parcels by county") {
                ForEach(byState, id: \.0) { state, files in
                    DisclosureGroup {
                        if files.contains(where: { !downloads.have($0) }) {
                            let mb = Double(files.filter { !downloads.have($0) }.reduce(0) { $0 + $1.bytes }) / 1_048_576
                            Button { Task { await downloads.downloadAll(files, then: loaded) } } label: {
                                Label(String(format: "Download all of %@ (%.0f MB)", state, mb), systemImage: "arrow.down.circle.fill")
                            }
                            .buttonStyle(Filled(color: Theme.sage, wide: true)).disabled(downloads.busy != nil)
                        }
                        ForEach(files) { item in FileRow(downloads: downloads, item: item, title: Areas.county(item.area), loaded: loaded) }
                    } label: {
                        HStack {
                            Text(state)
                            Spacer()
                            Text("\(files.filter { downloads.have($0) }.count) of \(files.count)").font(.footnote).foregroundStyle(.secondary)
                        }
                    }
                }
            }
        }
    }
}

// One line under the switches: what is downloading and how far along, the map still loading tiles,
// or a reminder to zoom in when parcels or downloaded layers are on but too far out to draw.
struct StatusBanner: View {
    @ObservedObject var downloads: ParcelDownloads
    @ObservedObject var map: MapModel

    private func title(_ file: String) -> String {
        if file == LandGrid.fileName { return "public land look-up" }
        let area = file.replacingOccurrences(of: ".pmtiles", with: "")
        if let state = Areas.state(area) { return Areas.county(area) + ", " + state }
        return Offline.look(area)?.title ?? area
    }

    var body: some View {
        Group {
            if let file = downloads.busy {
                VStack(alignment: .leading, spacing: 5) {
                    HStack {
                        Image(systemName: "arrow.down.circle.fill").foregroundStyle(.blue)
                        Text("Downloading " + title(file)).lineLimit(1)
                        Spacer()
                        Text((downloads.queue.isEmpty ? "" : downloads.queue + "  ·  ") + String(format: "%.0f%%", downloads.progress * 100))
                            .monospacedDigit().foregroundStyle(.secondary)
                    }
                    ProgressView(value: downloads.progress)
                }
                .padding(10)
                .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 12))
            } else if downloads.note == "Checking..." {
                pill(Text("Checking for parcel files…"), spinning: true)
            } else if !downloads.note.isEmpty {
                Button { downloads.note = "" } label: {
                    pill(Text(downloads.note + "  (tap to hide)").foregroundColor(.orange), spinning: false)
                }
                .buttonStyle(.plain)
            } else if map.showParcels, !map.parcelAreas.isEmpty, map.zoom >= 9, map.zoom < 13 {
                pill(Text("Zoom in closer to see parcel lines"), spinning: false)
            } else if map.loading {
                pill(Text("Loading map…"), spinning: true)
            } else if map.offlineLayers.contains(where: { !map.offlineHidden.contains($0) && !Offline.early.contains($0) }), map.zoom >= 6, map.zoom < 10 {
                pill(Text("Zoom in to see downloaded layers"), spinning: false)
            }
        }
        .font(.footnote.weight(.semibold))
        .animation(.easeInOut(duration: 0.2), value: downloads.busy)
    }

    private func pill(_ text: Text, spinning: Bool) -> some View {
        HStack(spacing: 8) {
            if spinning { ProgressView().controlSize(.small) }
            text.lineLimit(2)
        }
        .padding(.horizontal, 12).padding(.vertical, 7)
        .background(.regularMaterial, in: Capsule())
    }
}
