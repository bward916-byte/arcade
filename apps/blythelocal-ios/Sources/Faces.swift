import SwiftUI
import PhotosUI

// Profile pictures, the same ones the website shows.
// A ready-made picture is "e:name"; a photo is "p:photoId" and shows to others once it has been checked.
@MainActor
final class Faces: ObservableObject {
    static let shared = Faces()
    @Published var byName: [String: String] = [:]
    @Published var mine = UserDefaults.standard.string(forKey: "myPic") ?? ""
    @Published var myPhoto: UIImage? = (UserDefaults.standard.data(forKey: "myPicData")).flatMap { UIImage(data: $0) }
    private var loadedAt = Date.distantPast

    static let presets: [(id: String, emoji: String, color: Color)] = [
        ("cactus", "🌵", Color(red: 0.18, green: 0.49, blue: 0.29)), ("sun", "☀️", Color(red: 0.96, green: 0.62, blue: 0.04)),
        ("lizard", "🦎", Color(red: 0.40, green: 0.64, blue: 0.05)), ("bird", "🐦", Color(red: 0.05, green: 0.65, blue: 0.91)),
        ("horse", "🐴", Color(red: 0.57, green: 0.25, blue: 0.05)), ("palm", "🌴", Color(red: 0.06, green: 0.46, blue: 0.43)),
        ("fish", "🐟", Color(red: 0.15, green: 0.39, blue: 0.92)), ("dog", "🐕", Color(red: 0.63, green: 0.38, blue: 0.03)),
        ("cat", "🐈", Color(red: 0.49, green: 0.23, blue: 0.93)), ("flower", "🌻", Color(red: 0.79, green: 0.54, blue: 0.02)),
        ("tractor", "🚜", Color(red: 0.08, green: 0.50, blue: 0.24)), ("truck", "🛻", Color(red: 0.73, green: 0.11, blue: 0.11)),
        ("mountain", "🏜️", Color(red: 0.76, green: 0.25, blue: 0.05)), ("boat", "🚤", Color(red: 0.01, green: 0.41, blue: 0.63)),
        ("star", "⭐", Color(red: 0.26, green: 0.22, blue: 0.79)), ("moon", "🌙", Color(red: 0.12, green: 0.16, blue: 0.23))
    ]

    // Everyone's picture by name. Asked for again after two minutes, like the website.
    func load() async {
        if Date().timeIntervalSince(loadedAt) < 120 { return }
        loadedAt = Date()
        if let map = try? await Site.avatars() { byName = map }
    }

    func pic(for name: String) -> String {
        let n = name.trimmingCharacters(in: .whitespaces).lowercased()
        if n.isEmpty { return "" }
        if !mine.isEmpty, n == (UserDefaults.standard.string(forKey: "firstName") ?? "").lowercased() { return mine }
        return byName[n] ?? ""
    }

    // The signed-in person's own picture. A photo they just chose is kept on the phone, so they see it before it has been checked.
    func setMine(_ pic: String, photo: Data?) {
        mine = pic
        UserDefaults.standard.set(pic, forKey: "myPic")
        if let photo { UserDefaults.standard.set(photo, forKey: "myPicData"); myPhoto = UIImage(data: photo) }
        else if !pic.hasPrefix("p:") { UserDefaults.standard.removeObject(forKey: "myPicData"); myPhoto = nil }
    }

    // The middle square of a photo, 400 points across.
    static func square(_ image: UIImage) -> Data? {
        let side: CGFloat = 400, short = min(image.size.width, image.size.height)
        if short <= 0 { return nil }
        let scale = side / short
        let size = CGSize(width: image.size.width * scale, height: image.size.height * scale)
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        let out = UIGraphicsImageRenderer(size: CGSize(width: side, height: side), format: format).image { _ in
            image.draw(in: CGRect(x: (side - size.width) / 2, y: (side - size.height) / 2, width: size.width, height: size.height))
        }
        return out.jpegData(compressionQuality: 0.8)
    }
}

// A person's round picture: their photo or ready-made picture, or the first letter of their name.
struct Face: View {
    let name: String
    var size: CGFloat = 30
    @ObservedObject private var faces = Faces.shared
    private static let tones: [Color] = [Color(red: 0.71, green: 0.33, blue: 0.16), Color(red: 0.04, green: 0.35, blue: 0.54), Color(red: 0.18, green: 0.42, blue: 0.23),
                                         Color(red: 0.49, green: 0.23, blue: 0.93), Color(red: 0.75, green: 0.09, blue: 0.36), Color(red: 0.63, green: 0.38, blue: 0.03)]

    var body: some View {
        picture
            .frame(width: size, height: size)
            .clipShape(Circle())
            .task { await faces.load() }
            .accessibilityHidden(true)
    }

    @ViewBuilder private var picture: some View {
        let pic = faces.pic(for: name)
        if pic.hasPrefix("e:"), let preset = Faces.presets.first(where: { "e:" + $0.id == pic }) {
            Image("av-" + preset.id).resizable().scaledToFill().frame(width: size, height: size).background(preset.color)
        } else if pic.hasPrefix("p:"), pic == faces.mine, let own = faces.myPhoto {
            Image(uiImage: own).resizable().scaledToFill()
        } else if pic.hasPrefix("p:") {
            AsyncImage(url: Site.photo(String(pic.dropFirst(2)))) { image in image.resizable().scaledToFill() } placeholder: { letter }
        } else {
            letter
        }
    }

    private var letter: some View {
        let sum = name.unicodeScalars.reduce(0) { $0 + Int($1.value) }
        return Text(String(name.prefix(1)).uppercased())
            .font(.system(size: size * 0.45, weight: .bold)).foregroundColor(.white)
            .frame(width: size, height: size)
            .background(name.isEmpty ? Look.soft : Face.tones[sum % Face.tones.count])
    }
}

// On the account screen: choose a photo, pick a ready-made picture, or take the picture away.
struct PictureCard: View {
    @EnvironmentObject var account: Account
    @ObservedObject private var faces = Faces.shared
    @AppStorage("firstName") private var name = ""
    @State private var picked: PhotosPickerItem?
    @State private var note = ""
    @State private var busy = false
    private let columns = Array(repeating: GridItem(.flexible(), spacing: 8), count: 6)

    var body: some View {
        Card {
            HStack(spacing: 12) {
                Face(name: name, size: 64)
                VStack(alignment: .leading, spacing: 2) {
                    Text("Profile picture").font(.headline).foregroundColor(Look.ink)
                    Text("Shown beside your name on comments.").font(.footnote).foregroundColor(Look.soft)
                }
            }
            PhotosPicker(selection: $picked, matching: .images) {
                HStack { Image(systemName: "camera.fill"); Text("Choose a photo") }.frame(maxWidth: .infinity)
            }
            .buttonStyle(MainButton())
            Text("Or pick a picture").font(.subheadline.weight(.semibold)).foregroundColor(Look.ink)
            LazyVGrid(columns: columns, spacing: 8) {
                ForEach(Faces.presets, id: \.id) { preset in
                    Button { Task { await save(preset: preset.id, photo: nil) } } label: {
                        Image("av-" + preset.id).resizable().scaledToFit()
                            .frame(maxWidth: .infinity).aspectRatio(1, contentMode: .fit)
                            .background(preset.color).clipShape(Circle())
                            .overlay(Circle().stroke(Look.ink, lineWidth: faces.mine == "e:" + preset.id ? 3 : 0))
                    }
                    .buttonStyle(PressStyle())
                    .accessibilityLabel(Text(preset.id))
                }
            }
            if !faces.mine.isEmpty { Button("Remove my picture") { Task { await save(preset: "", photo: nil) } }.buttonStyle(SoftButton()) }
            if !note.isEmpty { Text(note).font(.footnote).foregroundColor(Look.soft) }
        }
        .disabled(busy)
        .onChange(of: picked) { item in
            guard let item else { return }
            Task {
                guard let data = try? await item.loadTransferable(type: Data.self), let image = UIImage(data: data), let jpeg = Faces.square(image) else { note = "That photo could not be opened."; return }
                await save(preset: "", photo: jpeg)
            }
        }
        .task { if let own = try? await Site.myPicture(account.key) { faces.setMine(own, photo: nil) } }
    }

    private func save(preset: String, photo: Data?) async {
        busy = true
        defer { busy = false }
        do {
            let pic = try await Site.setPicture(account.key, preset: preset, jpeg: photo)
            faces.setMine(pic, photo: photo)
            note = photo != nil ? "Saved. Neighbors see your photo once it has been checked." : pic.isEmpty ? "Your picture was removed." : "Saved."
        } catch { note = error.localizedDescription }
    }
}

// Which posts and comments the signed-in person wrote, so each can show a Delete button.
@MainActor
final class Mine: ObservableObject {
    static let shared = Mine()
    @Published var ids: Set<String> = []
    @Published var gone: Set<String> = []
    private var loadedAt = Date.distantPast
    private var loadedFor = ""

    func load() async {
        let key = Keychain.read("memberKey")
        if key.isEmpty { ids = []; loadedFor = ""; return }
        if key == loadedFor && Date().timeIntervalSince(loadedAt) < 60 { return }
        loadedFor = key
        loadedAt = Date()
        if let found = try? await Site.mineIds(key) { ids = found }
    }

    func delete(thread: String, comment: String, under: [String] = []) async throws {
        try await Site.deleteMine(thread: thread, comment: comment, key: Keychain.read("memberKey"))
        gone.insert(comment.isEmpty ? thread : comment)
        gone.formUnion(under)
    }
}

// A Delete button that asks twice: the first tap changes its words, the second deletes.
struct DeleteMineButton: View {
    let words: String
    var small = false
    let action: () async throws -> Void
    @State private var sure = false
    @State private var busy = false
    @State private var note = ""

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            if small {
                Button { tap() } label: { ReplyBubble.chip(sure ? "exclamationmark.triangle.fill" : "trash.fill", sure ? "Tap again to delete" : words) }
                    .buttonStyle(PressStyle()).disabled(busy)
            } else {
                Button { tap() } label: { HStack { Image(systemName: "trash.fill"); Text(LocalizedStringKey(sure ? "Tap again to delete" : words)) }.frame(maxWidth: .infinity) }
                    .buttonStyle(SoftButton()).disabled(busy)
            }
            if !note.isEmpty { Text(note).font(.caption).foregroundColor(.red) }
        }
    }

    private func tap() {
        Haptic.tap()
        if !sure {
            sure = true
            Task { try? await Task.sleep(nanoseconds: 4_000_000_000); if !busy { sure = false } }
            return
        }
        busy = true
        Task {
            do { try await action() } catch { note = error.localizedDescription; busy = false; sure = false }
        }
    }
}
