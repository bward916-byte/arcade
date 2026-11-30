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
    func downloadAll(then done: () -> Void) async {
        for item in offered where !have(item) {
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
struct DownloadSection: View {
    @ObservedObject var downloads: ParcelDownloads
    let loaded: () -> Void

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
            if downloads.offered.contains(where: { !downloads.have($0) }) {
                Button("Download all") { Task { await downloads.downloadAll(then: loaded) } }.disabled(downloads.busy != nil)
            }
            ForEach(downloads.offered) { item in
                HStack {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(Offline.look(item.area)?.title ?? item.area)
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
        } header: {
            Text("Download parcels and layers")
        } footer: {
            Text(downloads.note.isEmpty ? "Files are kept on this phone and work with no signal." : downloads.note)
        }
    }
}
