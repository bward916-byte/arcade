import SwiftUI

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
    static let home = "https://raw.githubusercontent.com/bward916-byte/arcade/trail-data"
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

    private var docs: URL { FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0] }

    func have(_ item: OfferedFile) -> Bool {
        let size = (try? docs.appendingPathComponent(item.file).resourceValues(forKeys: [.fileSizeKey]).fileSize) ?? -1
        return size == item.bytes
    }

    func check() async {
        guard let base else { note = "Type the address first."; return }
        note = "Checking..."
        do {
            let (data, _) = try await URLSession.shared.data(from: base.appendingPathComponent("index.json"))
            offered = try JSONDecoder().decode([OfferedFile].self, from: data).filter { $0.file.hasSuffix(".pmtiles") && !$0.file.contains("/") }
            note = offered.isEmpty ? "The server has no parcel files." : ""
        } catch {
            offered = []
            note = "Could not reach that address: " + error.localizedDescription
        }
    }

    func download(_ item: OfferedFile, then done: () -> Void) async {
        guard let base, busy == nil else { return }
        busy = item.file
        note = ""
        do {
            let (temp, response) = try await URLSession.shared.download(from: base.appendingPathComponent(item.file))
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
            Button("Check for parcel files") { Task { await downloads.check() } }
            ForEach(downloads.offered) { item in
                HStack {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(item.area)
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
            Text("Download parcels")
        } footer: {
            Text(downloads.note.isEmpty ? "Files are kept on this phone and work with no signal." : downloads.note)
        }
    }
}
