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
    @Published var busy: String?            // the file being downloaded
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
        guard automatic, zoom >= 9, busy == nil else { return }
        if !checkedOnce { checkedOnce = true; await check() }
        let wanted = offered.filter { item in
            guard Areas.state(item.area) != nil, let b = item.bounds, b.count == 4, !refused.contains(item.file), !have(item) else { return false }
            return b[0] <= east && b[2] >= west && b[1] <= north && b[3] >= south
        }
        for item in wanted.prefix(2) {
            await download(item, then: done)
            if !note.isEmpty { refused.insert(item.file); return }
        }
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
            offered = try JSONDecoder().decode([OfferedFile].self, from: data).filter { $0.file.hasSuffix(".pmtiles") && !$0.file.contains("/") }
            note = offered.isEmpty ? "The server has no files." : ""
        } catch {
            offered = []
            note = "Could not reach that address: " + error.localizedDescription
        }
    }

    // Fetches every file not already on the phone, one after another.
    func downloadAll(_ list: [OfferedFile], then done: () -> Void) async {
        for item in list where !have(item) {
            await download(item, then: done)
            if !note.isEmpty { return }
        }
    }

    func download(_ item: OfferedFile, then done: () -> Void) async {
        guard let ask = request(item.file), busy == nil else { return }
        busy = item.file
        note = ""
        do {
            let (temp, response) = try await URLSession.shared.download(for: ask)
            guard (response as? HTTPURLResponse)?.statusCode == 200 else { throw URLError(.badServerResponse) }
            let target = docs.appendingPathComponent(item.file)
            try? FileManager.default.removeItem(at: target)
            try FileManager.default.moveItem(at: temp, to: target)
            done()
        } catch {
            note = "Download failed: " + error.localizedDescription
        }
        busy = nil
    }
}

// The part of the Layers screen that downloads parcel files.
// Parcel files are named by state and county ("nc_wake"); everything else is a map layer.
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
                ProgressView()
            } else if downloads.have(item) {
                Image(systemName: "checkmark.circle.fill").foregroundStyle(.green)
            } else {
                Button("Download") { Task { await downloads.download(item, then: loaded) } }
                    .buttonStyle(.borderless)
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
            TextField("Address, e.g. 192.168.1.20:8080", text: $downloads.address)
                .keyboardType(.URL)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
            SecureField("Access key (only if asked for)", text: $downloads.key)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
            Button("Check for files") { Task { await downloads.check() } }
            Toggle("Download parcels where I look", isOn: $downloads.automatic)
        } header: {
            Text("Download parcels and layers")
        } footer: {
            Text(downloads.note.isEmpty ? "Files are kept on this phone and work with no signal. With the switch on, zooming in to a county fetches its parcels." : downloads.note)
        }
        if !layers.isEmpty {
            Section("Map layers") {
                if layers.contains(where: { !downloads.have($0) }) {
                    Button("Download all layers") { Task { await downloads.downloadAll(layers, then: loaded) } }.disabled(downloads.busy != nil)
                }
                ForEach(layers) { item in FileRow(downloads: downloads, item: item, title: Offline.look(item.area)?.title ?? item.area, loaded: loaded) }
            }
        }
        if !byState.isEmpty {
            Section("Parcels by county") {
                ForEach(byState, id: \.0) { state, files in
                    DisclosureGroup {
                        if files.contains(where: { !downloads.have($0) }) {
                            let mb = Double(files.filter { !downloads.have($0) }.reduce(0) { $0 + $1.bytes }) / 1_048_576
                            Button(String(format: "Download all of %@ (%.0f MB)", state, mb)) { Task { await downloads.downloadAll(files, then: loaded) } }
                                .disabled(downloads.busy != nil)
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
