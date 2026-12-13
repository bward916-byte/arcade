import SwiftUI
import PhotosUI
import AVKit
import UniformTypeIdentifiers

// One picture in the campers' album.
struct AlbumPic: Identifiable {
    let id: String
    let photo: String
    let caption: String
    let name: String
    let waiting: String   // "" once everyone can see it
    let mine: Bool
    var video = false     // a short video instead of a photo
    var ts: Double = 0    // when it was posted, in milliseconds

    // Today, Yesterday, or the date.
    var day: String {
        if ts <= 0 { return "" }
        let date = Date(timeIntervalSince1970: ts / 1000), cal = Calendar.current
        if cal.isDateInToday(date) { return "Today" }
        if cal.isDateInYesterday(date) { return "Yesterday" }
        let f = DateFormatter()
        f.dateFormat = cal.component(.year, from: date) == cal.component(.year, from: Date()) ? "EEE, MMM d" : "MMM d, yyyy"
        return f.string(from: date)
    }
}

// A video the camper picked from their library, copied where the app can read it.
struct PickedMovie: Transferable {
    let url: URL
    static var transferRepresentation: some TransferRepresentation {
        FileRepresentation(contentType: .movie) { movie in
            SentTransferredFile(movie.url)
        } importing: { received in
            let ext = received.file.pathExtension.isEmpty ? "mov" : received.file.pathExtension
            let copy = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString + "." + ext)
            try FileManager.default.copyItem(at: received.file, to: copy)
            return PickedMovie(url: copy)
        }
    }
}

// A short video from the site, with the usual play controls.
struct ClipView: View {
    let url: URL
    @State private var player: AVPlayer?
    var body: some View {
        VideoPlayer(player: player)
            .onAppear { if player == nil { player = AVPlayer(url: url) } }
            .onDisappear { player?.pause() }
    }
}

// The private keys this phone was given for the pictures it added, so it can take them down later.
enum AlbumKeys {
    private static let name = "albumKeys", hiddenName = "albumHidden"
    static func all() -> [String: String] { UserDefaults.standard.dictionary(forKey: name) as? [String: String] ?? [:] }
    static func keep(_ id: String, _ key: String) {
        var m = all()
        m[id] = key
        UserDefaults.standard.set(m, forKey: name)
    }
    static func hidden() -> [String] { UserDefaults.standard.stringArray(forKey: hiddenName) ?? [] }
    static func hide(_ id: String) { UserDefaults.standard.set(Array((hidden() + [id]).suffix(200)), forKey: hiddenName) }
}

extension Site {
    private static func albumCall(_ parts: [String], _ body: [String: Any], _ fallback: String) async throws -> Data {
        var url = base.appendingPathComponent("api").appendingPathComponent("album")
        for p in parts { url = url.appendingPathComponent(p) }
        var req = URLRequest(url: url)
        req.httpMethod = "POST"
        req.setValue("application/json", forHTTPHeaderField: "Content-Type")
        req.httpBody = try JSONSerialization.data(withJSONObject: body)
        let (data, response) = try await URLSession.shared.data(for: req)
        if let http = response as? HTTPURLResponse, http.statusCode >= 400 {
            let json = (try? JSONSerialization.jsonObject(with: data)) as? [String: Any]
            throw SiteError(message: json?["error"] as? String ?? fallback)
        }
        return data
    }

    // Everyone's checked pictures, plus this phone's own that are still being checked.
    static func album() async throws -> [AlbumPic] {
        let data = try await albumCall(["list"], ["keys": Array(AlbumKeys.all().values), "videos": true], "Photos did not load.")
        guard let rows = try JSONSerialization.jsonObject(with: data) as? [[String: Any]] else { return [] }
        return rows.compactMap { row in
            guard let id = row["id"] as? String, let d = row["data"] as? [String: Any], let photo = d["photo"] as? String else { return nil }
            return AlbumPic(id: id, photo: photo, caption: d["caption"] as? String ?? "", name: d["name"] as? String ?? "",
                            waiting: d["waiting"] as? String ?? "", mine: row["mine"] as? Bool ?? false,
                            video: d["video"] as? Bool ?? false, ts: (d["ts"] as? NSNumber)?.doubleValue ?? 0)
        }
    }

    static func addToAlbum(photo: String, caption: String, name: String) async throws {
        let data = try await albumCall([], ["photo": photo, "caption": caption, "name": name], "That did not go through. Try again.")
        let json = (try? JSONSerialization.jsonObject(with: data)) as? [String: Any]
        if let id = json?["id"] as? String, let key = json?["key"] as? String { AlbumKeys.keep(id, key) }
    }

    // A short video, already made small. The owner looks at each one before it shows.
    static func upload(video: Data) async throws -> String {
        var req = URLRequest(url: base.appendingPathComponent("api").appendingPathComponent("videos"))
        req.httpMethod = "POST"
        req.setValue("video/mp4", forHTTPHeaderField: "Content-Type")
        let (data, response) = try await URLSession.shared.upload(for: req, from: video)
        let body = try? JSONSerialization.jsonObject(with: data) as? [String: Any]
        if let http = response as? HTTPURLResponse, http.statusCode >= 400 {
            throw SiteError(message: body?["error"] as? String ?? "The video did not upload. Try again.")
        }
        guard let id = body?["id"] as? String else { throw SiteError(message: "The video did not upload. Try again.") }
        return id
    }

    static func removeFromAlbum(_ id: String) async {
        guard let key = AlbumKeys.all()[id] else { return }
        _ = try? await albumCall([id, "mine"], ["key": key], "")
    }

    static func reportAlbum(_ id: String) async {
        _ = try? await albumCall([id, "report"], [:], "")
    }
}

// The Photos page of the Guide: pictures campers took around Quartzsite.
struct AlbumSection: View {
    @State private var pics: [AlbumPic] = []
    @State private var loaded = false
    @State private var failed = false
    @State private var adding = false
    @State private var note = ""
    @State private var open: AlbumPic?
    @State private var reported = false

    var body: some View {
        Section {
            Button {
                adding = true
            } label: {
                Label("Add a photo or video", systemImage: "plus.circle.fill").font(.headline)
            }
            if !note.isEmpty { Text(note).font(.footnote).foregroundColor(.secondary) }
        } header: {
            Text(Region.current.photosName)
        } footer: {
            Text("What it looks like out here right now: the crowds, the lines, the weather, the sunsets. Every picture shows the day it was posted. No account needed.")
        }
        .sheet(isPresented: $adding) {
            AddPhotoView { note = "Thank you. It shows to everyone once it has been checked."; Task { await load() } }
        }
        .sheet(item: $open) { pic in AlbumPicView(pic: pic) }
        .alert("Reported", isPresented: $reported) {
            Button("OK", role: .cancel) { }
        } message: {
            Text("Thank you. The owner has been told and will look at it within 24 hours. It is hidden on this phone now.")
        }
        .task { await load() }

        let shown = pics.filter { !AlbumKeys.hidden().contains($0.id) }
        if !loaded {
            Section { if failed { Text("Photos need a signal to load.").foregroundColor(.secondary) } else { ProgressView().frame(maxWidth: .infinity) } }
        } else if shown.isEmpty {
            Section { Text("No photos yet. Be the first to add one.").foregroundColor(.secondary) }
        } else {
            ForEach(shown) { pic in
                Section {
                    Group {
                        if pic.waiting.isEmpty && pic.video {
                            ClipView(url: Site.photo(pic.photo)).frame(height: 260)
                        } else if pic.waiting.isEmpty {
                            RemotePhoto(url: Site.photo(pic.photo), fill: true)
                        } else {
                            Label(pic.video ? "Your video is in. It shows here once the owner has looked at it." : "Your photo is in. It shows here once it has been checked.", systemImage: "hourglass")
                                .font(.footnote).foregroundColor(.secondary).padding().frame(maxWidth: .infinity, minHeight: 120)
                        }
                    }
                    .frame(maxWidth: .infinity, maxHeight: 280)
                    .clipped()
                    .listRowInsets(EdgeInsets())
                    .contentShape(Rectangle())
                    .onTapGesture { if !pic.video { open = pic } }
                    VStack(alignment: .leading, spacing: 4) {
                        if !pic.day.isEmpty { Text(pic.day).font(.caption.weight(.bold)).foregroundColor(Theme.primary) }
                        Text(pic.caption).font(.subheadline.weight(.semibold))
                        Text(pic.name.isEmpty ? "From a camper" : "From \(pic.name)").font(.footnote).foregroundColor(.secondary)
                        if !pic.waiting.isEmpty {
                            Text(pic.waiting == "held" ? "Held back, not shown to others" : "Being checked, not shown to others yet")
                                .font(.footnote.weight(.semibold)).foregroundColor(.orange)
                        }
                    }
                    if pic.mine {
                        Button(pic.video ? "Remove my video" : "Remove my photo", role: .destructive) {
                            Task { await Site.removeFromAlbum(pic.id); await load() }
                        }.buttonStyle(WideButton(strong: false, danger: true, compact: true))
                        .font(.footnote)
                    } else {
                        Button("Report") {
                            AlbumKeys.hide(pic.id)
                            note = "Reported, and hidden on this phone. Thank you."
                            reported = true
                            pics.removeAll { $0.id == pic.id }
                            Task { await Site.reportAlbum(pic.id) }
                        }.buttonStyle(WideButton(strong: false, compact: true))
                        .font(.footnote)
                    }
                }
            }
        }
    }

    private func load() async {
        do {
            pics = try await Site.album()
            failed = false
        } catch {
            failed = true
        }
        loaded = !failed || !pics.isEmpty
    }
}

// One picture, full screen.
struct AlbumPicView: View {
    let pic: AlbumPic
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ScrollView {
                RemotePhoto(url: Site.photo(pic.photo), fill: false)
                Text(pic.caption).font(.headline).padding(.horizontal)
                Text(pic.name.isEmpty ? "From a camper" : "From \(pic.name)").font(.subheadline).foregroundColor(.secondary)
            }
            .toolbar { ToolbarItem(placement: .confirmationAction) { Button("Done") { dismiss() } } }
        }
    }
}

// Choose a picture, add a caption and, if you like, your name.
struct AddPhotoView: View {
    var done: () -> Void
    @Environment(\.dismiss) private var dismiss
    @AppStorage("askName") private var name = ""
    @State private var pick: PhotosPickerItem?
    @State private var small: Data?
    @State private var clip: Data?           // a video, already made small
    @State private var working = false       // a video is being made small
    @State private var caption = ""
    @State private var sending = false
    @State private var askTerms = false
    @State private var afterTerms: (() -> Void)?
    @State private var problem = ""

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    PhotosPicker(selection: $pick, matching: .any(of: [.images, .videos])) {
                        Label(small == nil && clip == nil ? "Choose a photo or video" : "Choose a different one", systemImage: "photo.on.rectangle")
                    }
                    if working { HStack { ProgressView(); Text("Getting the video ready…").font(.footnote).foregroundColor(.secondary) } }
                    if clip != nil { Label("Video ready to add", systemImage: "video.fill").font(.footnote).foregroundColor(Theme.primary) }
                    if let small, let image = UIImage(data: small) {
                        Image(uiImage: image).resizable().scaledToFit().frame(maxHeight: 220).frame(maxWidth: .infinity)
                    }
                }
                Section {
                    TextField(Region.current.captionHint, text: $caption)
                    TextField("", text: $name).labeled("Your name (optional)")
                } footer: {
                    Text("Photos and videos taken around \(Region.current.around), please. Videos can be up to 30 seconds. Each one is checked before others see it.")
                }
                if !problem.isEmpty { Section { Text(problem).foregroundColor(.red) } }
                Section {
                    TermsLine(verb: "adding a photo")
                    Button(sending ? "Adding…" : clip != nil ? "Add my video" : "Add my photo") { Terms.check(&afterTerms, &askTerms) { send() } }.buttonStyle(WideButton())
                        .disabled(sending || working)
                }
            }
            .navigationTitle("Add a photo or video")
            .termsGate($askTerms, $afterTerms)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } } }
            .onChange(of: pick) { item in
                Task {
                    guard let item else { return }
                    if item.supportedContentTypes.contains(where: { $0.conforms(to: .movie) }) {
                        small = nil; clip = nil; problem = ""; working = true
                        if let movie = try? await item.loadTransferable(type: PickedMovie.self) {
                            let made = await Self.smallMovie(movie.url)
                            clip = made.data
                            problem = made.problem
                            try? FileManager.default.removeItem(at: movie.url)
                        } else {
                            problem = "That video could not be read. Try another."
                        }
                        working = false
                        return
                    }
                    guard let raw = try? await item.loadTransferable(type: Data.self) else { return }
                    clip = nil
                    small = Self.shrink(raw)
                    if small == nil { problem = "That photo could not be read. Try another." } else { problem = "" }
                }
            }
        }
    }

    private func send() {
        let words = String(caption.trimmingCharacters(in: .whitespacesAndNewlines).prefix(140))
        if small == nil && clip == nil { problem = "Choose a photo or video first."; return }
        if words.count < 3 { problem = "Add a few words about the picture."; return }
        sending = true
        problem = ""
        Task {
            do {
                let id: String
                if let clip { id = try await Site.upload(video: clip) } else { id = try await Site.upload(photo: small ?? Data()) }
                try await Site.addToAlbum(photo: id, caption: words, name: String(name.trimmingCharacters(in: .whitespaces).prefix(40)))
                done()
                dismiss()
            } catch {
                problem = error.localizedDescription
            }
            sending = false
        }
    }

    // Makes a video small enough to send: 30 seconds at most, saved again at 720p.
    private static func smallMovie(_ url: URL) async -> (data: Data?, problem: String) {
        let asset = AVURLAsset(url: url)
        guard let length = try? await asset.load(.duration) else { return (nil, "That video could not be read. Try another.") }
        let seconds = CMTimeGetSeconds(length)
        if seconds > 31 { return (nil, "That video is \(Int(seconds.rounded())) seconds long. Keep it to 30 seconds or less.") }
        guard let export = AVAssetExportSession(asset: asset, presetName: AVAssetExportPreset1280x720) else { return (nil, "That video could not be read. Try another.") }
        let out = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString + ".mp4")
        export.outputURL = out
        export.outputFileType = .mp4
        export.shouldOptimizeForNetworkUse = true
        await export.export()
        defer { try? FileManager.default.removeItem(at: out) }
        guard export.status == .completed, let data = try? Data(contentsOf: out) else { return (nil, "That video could not be made ready. Try another.") }
        if data.count > 25 * 1024 * 1024 { return (nil, "That video is too large to send. Try a shorter one.") }
        return (data, "")
    }

    private static func shrink(_ data: Data) -> Data? {
        guard let image = UIImage(data: data) else { return nil }
        let longSide = max(image.size.width, image.size.height)
        let scale = min(1, 1600 / max(longSide, 1))
        let size = CGSize(width: image.size.width * scale, height: image.size.height * scale)
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        let made = UIGraphicsImageRenderer(size: size, format: format).image { _ in image.draw(in: CGRect(origin: .zero, size: size)) }
        return made.jpegData(compressionQuality: 0.8)
    }
}

// A picture from the site. Loads again each time it comes on screen, and a failed try does not stick:
// the second try skips anything the phone saved earlier.
struct RemotePhoto: View {
    let url: URL
    let fill: Bool
    @State private var image: UIImage?
    @State private var failed = false
    @State private var tries = 0

    var body: some View {
        Group {
            if let image {
                if fill { Image(uiImage: image).resizable().scaledToFill() } else { Image(uiImage: image).resizable().scaledToFit() }
            } else if failed {
                Button("Photo did not load. Tap to try again.") { failed = false; tries += 1 }
                    .font(.footnote).frame(maxWidth: .infinity, minHeight: 120)
            } else {
                ProgressView().frame(maxWidth: .infinity, minHeight: 120)
            }
        }
        .task(id: tries) { await load() }
    }

    private func load() async {
        if image != nil { return }
        for fresh in [false, true] {
            var req = URLRequest(url: url)
            if fresh { req.cachePolicy = .reloadIgnoringLocalCacheData }
            if let (data, response) = try? await URLSession.shared.data(for: req),
               (response as? HTTPURLResponse)?.statusCode == 200, let made = UIImage(data: data) {
                image = made
                failed = false
                return
            }
            if Task.isCancelled { return }   // scrolled away: try again when it comes back
        }
        failed = true
    }
}
