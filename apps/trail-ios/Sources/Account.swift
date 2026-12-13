import SwiftUI
import CoreLocation

// The optional account: sign in with an emailed code and tracks, their marked spots and photos are also kept on the
// site, private to you, so they come back on a new phone. The account lives on the Campfire site and is the same one
// the Campfire Southwest app uses. Without an account nothing leaves the phone.
@MainActor
final class Account: ObservableObject {
    static let shared = Account()
    static let base = URL(string: "https://qcampfire.com")!
    @Published var email = UserDefaults.standard.string(forKey: "acctEmail") ?? ""
    @Published var key = UserDefaults.standard.string(forKey: "acctKey") ?? ""
    @Published var busy = false
    @Published var note = ""

    var signedIn: Bool { !key.isEmpty }
    private var gone: [String] {
        get { UserDefaults.standard.stringArray(forKey: "acctGone") ?? [] }
        set { UserDefaults.standard.set(newValue, forKey: "acctGone") }
    }
    private var photosUp: Set<String> {
        get { Set(UserDefaults.standard.stringArray(forKey: "acctPhotos") ?? []) }
        set { UserDefaults.standard.set(Array(newValue), forKey: "acctPhotos") }
    }

    // A track the way the site keeps it.
    private struct WireMark: Codable, Equatable {
        var id: UUID
        var lat: Double
        var lon: Double
        var name: String
        var t: Double
        var photo: String?
    }
    private struct WireRoute: Codable {
        var id: UUID
        var date: Date
        var meters: Double
        var seconds: Double
        var pts: [[Double]]
        var marks: [WireMark]?
        var maxMph: Double?
        var climb: Double?
        var title: String?
        var edited: Double?
    }
    private struct Listed: Decodable {
        var id: String
        var points: Int
        var title: String?
        var marks: [WireMark]?
        var edited: Double?
    }

    private static func marks(_ track: Track) -> [WireMark] {
        (track.marks ?? []).map { WireMark(id: $0.id, lat: $0.lat, lon: $0.lon, name: $0.name, t: ($0.t ?? track.started).timeIntervalSince1970, photo: $0.photo) }
    }
    private static func wire(_ track: Track) -> WireRoute {
        let found = marks(track)
        return WireRoute(id: track.id, date: track.started, meters: track.miles * 1609.344, seconds: track.seconds ?? 0,
                         pts: track.points.map { [$0.lat, $0.lon, $0.ele, $0.t.timeIntervalSince1970] },
                         marks: found.isEmpty ? nil : found, maxMph: track.maxMph, climb: track.climb, title: track.name, edited: track.edited)
    }
    private static func track(_ route: WireRoute) -> Track {
        let when = DateFormatter()
        when.dateStyle = .medium
        when.timeStyle = .short
        let points = route.pts.compactMap { p in
            p.count > 1 ? TrackPoint(lat: p[0], lon: p[1], ele: p.count > 2 ? p[2] : 0, t: p.count > 3 ? Date(timeIntervalSince1970: p[3]) : route.date) : nil
        }
        let found = (route.marks ?? []).map { Waypoint(id: $0.id, name: $0.name, lat: $0.lat, lon: $0.lon, t: Date(timeIntervalSince1970: $0.t), photo: $0.photo) }
        var made = Track(id: route.id, name: route.title ?? when.string(from: route.date), started: route.date, miles: route.meters / 1609.344, points: points)
        made.marks = found.isEmpty ? nil : found
        made.maxMph = route.maxMph
        made.climb = route.climb
        made.seconds = route.seconds
        made.edited = route.edited
        return made
    }

    private func call(_ method: String, _ path: String, body: Data? = nil, type: String = "application/json") async -> (Data, Int)? {
        var request = URLRequest(url: Self.base.appendingPathComponent(path))
        request.httpMethod = method
        request.timeoutInterval = 60
        if !key.isEmpty { request.setValue(key, forHTTPHeaderField: "X-Track-Key") }
        if let body { request.httpBody = body; request.setValue(type, forHTTPHeaderField: "Content-Type") }
        guard let (data, response) = try? await URLSession.shared.data(for: request), let http = response as? HTTPURLResponse else { return nil }
        if http.statusCode == 401, !key.isEmpty { keep(email: email, key: "") }      // the key was removed: sign in again
        return (data, http.statusCode)
    }

    private func problem(_ result: (Data, Int)?) -> String? {
        guard let result else { return "No connection. Try again when you have signal." }
        if result.1 == 200 { return nil }
        let said = (try? JSONSerialization.jsonObject(with: result.0)) as? [String: Any]
        return (said?["error"] as? String) ?? "That did not work. Please try again."
    }

    private func keep(email: String, key: String) {
        self.email = email
        self.key = key
        UserDefaults.standard.set(email, forKey: "acctEmail")
        UserDefaults.standard.set(key, forKey: "acctKey")
    }

    // Step one: the site emails a six-digit code. Returns what went wrong, or nil.
    func sendCode(to address: String) async -> String? {
        busy = true
        defer { busy = false }
        let body = try? JSONSerialization.data(withJSONObject: ["email": address])
        return problem(await call("POST", "api/tracks/signin", body: body))
    }

    // Step two: the code turns into a key kept on this phone, so there is no signing in again.
    func confirm(_ address: String, code: String) async -> String? {
        busy = true
        defer { busy = false }
        let body = try? JSONSerialization.data(withJSONObject: ["email": address, "code": code])
        let result = await call("POST", "api/tracks/signin/confirm", body: body)
        if let wrong = problem(result) { return wrong }
        guard let data = result?.0, let said = (try? JSONSerialization.jsonObject(with: data)) as? [String: Any], let key = said["key"] as? String else { return "That did not work. Please try again." }
        keep(email: address.lowercased(), key: key)
        return nil
    }

    func signOut() async {
        _ = await call("POST", "api/tracks/signout")
        keep(email: email, key: "")
        note = ""
    }

    // Removes the account and everything in it from the site. Tracks already on this phone stay on this phone.
    func deleteAccount() async -> String? {
        busy = true
        defer { busy = false }
        if let wrong = problem(await call("DELETE", "api/tracks/account")) { return wrong }
        keep(email: "", key: "")
        gone = []
        photosUp = []
        note = ""
        return nil
    }

    // Called when a track is deleted on this phone, so the next sync deletes it from the account too.
    nonisolated static func removed(_ id: UUID) {
        guard !(UserDefaults.standard.string(forKey: "acctKey") ?? "").isEmpty else { return }
        UserDefaults.standard.set((UserDefaults.standard.stringArray(forKey: "acctGone") ?? []) + [id.uuidString.lowercased()], forKey: "acctGone")
    }

    // Makes the phone and the account match: deletions first, then tracks the phone has that the account lacks or has
    // an older copy of, then tracks the account has that the phone lacks. Photos travel with their tracks.
    func sync(_ store: Store) async {
        guard signedIn, !busy else { return }
        busy = true
        defer { busy = false }
        note = "Syncing…"
        for id in gone {
            if await call("DELETE", "api/tracks/" + id)?.1 == 200 { gone = gone.filter { $0 != id } }
        }
        guard let listing = await call("GET", "api/tracks"), listing.1 == 200, let listed = try? JSONDecoder().decode([Listed].self, from: listing.0) else {
            note = signedIn ? "Could not reach the site. Your tracks are safe on this phone." : "Please sign in again."
            return
        }
        let there = Dictionary(listed.map { ($0.id.lowercased(), $0) }, uniquingKeysWith: { a, _ in a })
        var sent = 0, fetched = 0
        // Tracks deleted on the website or another phone are removed here too.
        if let got = await call("GET", "api/tracks/gone"), got.1 == 200, let ids = try? JSONDecoder().decode([String].self, from: got.0) {
            let dead = Set(ids.map { $0.lowercased() })
            for track in store.tracks where dead.contains(track.id.uuidString.lowercased()) { store.forget(track) }
        }
        for track in store.tracks {
            let id = track.id.uuidString.lowercased()
            for mark in track.marks ?? [] { await sendPhoto(mark.photo) }
            if let copy = there[id] {
                // Changed somewhere else since this phone last changed it: take that copy.
                if (copy.edited ?? 0) > (track.edited ?? 0) + 1,
                   let got = await call("GET", "api/tracks/" + id), got.1 == 200, let newer = try? JSONDecoder().decode(WireRoute.self, from: got.0) {
                    store.add(track: Self.track(newer), stamp: false)
                    fetched += 1
                    continue
                }
                if copy.points == track.points.count, copy.title == track.name, (copy.marks ?? []) == Self.marks(track) { continue }
            }
            if let body = try? JSONEncoder().encode(Self.wire(track)), await call("PUT", "api/tracks/" + id, body: body)?.1 == 200 { sent += 1 }
        }
        let here = Set(store.tracks.map { $0.id.uuidString.lowercased() })
        for item in listed where !here.contains(item.id.lowercased()) && !gone.contains(item.id.lowercased()) {
            guard let got = await call("GET", "api/tracks/" + item.id), got.1 == 200, let route = try? JSONDecoder().decode(WireRoute.self, from: got.0) else { continue }
            for mark in route.marks ?? [] { await fetchPhoto(mark.photo) }
            store.add(track: Self.track(route), stamp: false)
            fetched += 1
        }
        let when = DateFormatter()
        when.timeStyle = .short
        note = "Synced at " + when.string(from: Date()) + (sent + fetched > 0 ? " (\(sent) sent, \(fetched) received)" : "")
    }

    private func sendPhoto(_ file: String?) async {
        guard let file, !photosUp.contains(file) else { return }
        let id = file.replacingOccurrences(of: ".jpg", with: "").lowercased()
        guard let data = try? Data(contentsOf: Photos.folder.appendingPathComponent(file)) else { return }
        if await call("PUT", "api/tracks/photo/" + id, body: data, type: "image/jpeg")?.1 == 200 { photosUp = photosUp.union([file]) }
    }

    private func fetchPhoto(_ file: String?) async {
        guard let file else { return }
        let local = Photos.folder.appendingPathComponent(file)
        if FileManager.default.fileExists(atPath: local.path) { return }
        let id = file.replacingOccurrences(of: ".jpg", with: "").lowercased()
        if let got = await call("GET", "api/tracks/photo/" + id), got.1 == 200 {
            try? got.0.write(to: local)
            photosUp = photosUp.union([file])
        }
    }
}

// The account rows on the Trips screen.
struct AccountSection: View {
    @ObservedObject var account: Account
    let store: Store
    @State private var address = ""
    @State private var code = ""
    @State private var waiting = false       // a code has been emailed
    @State private var wrong = ""
    @State private var confirming = false

    private func useCode() {
        let typed = code.trimmingCharacters(in: .whitespaces)
        Task {
            wrong = await account.confirm(address, code: typed) ?? ""
            if account.signedIn { waiting = false; code = ""; await account.sync(store) }
        }
    }

    var body: some View {
        Section {
            if account.signedIn {
                Label(account.email, systemImage: "person.crop.circle.badge.checkmark").lineLimit(1).minimumScaleFactor(0.7)
                Button { Task { await account.sync(store) } } label: {
                    HStack { Label("Sync now", systemImage: "arrow.triangle.2.circlepath"); if account.busy { ProgressView().tint(.white) } }
                }
                if !account.note.isEmpty { Text(account.note).font(.footnote).foregroundStyle(.secondary) }
                Button { Task { await account.signOut() } } label: { Label("Sign out", systemImage: "rectangle.portrait.and.arrow.right") }
                    .buttonStyle(Filled(color: Theme.night, wide: true))
                Button { confirming = true } label: { Label("Delete my account", systemImage: "trash") }
                    .buttonStyle(Filled(color: Theme.record, wide: true))
            } else if waiting {
                VStack(alignment: .leading, spacing: 2) {
                    Text("6-digit code from the email").font(.caption).foregroundStyle(.secondary)
                    TextField("", text: $code).keyboardType(.numberPad).textContentType(.oneTimeCode).accessibilityLabel("6-digit code from the email")
                }
                // The sixth digit signs in, so nobody has to find the button.
                .onChange(of: code) { typed in
                    if typed.trimmingCharacters(in: .whitespaces).count == 6 && !account.busy { useCode() }
                }
                Button { useCode() } label: { Label("Sign in", systemImage: "checkmark") }
                    .buttonStyle(Filled(wide: true)).disabled(code.count < 6 || account.busy)
                Button { waiting = false; wrong = "" } label: { Label("Use a different email", systemImage: "at") }
            } else {
                VStack(alignment: .leading, spacing: 2) {
                    Text("Your email").font(.caption).foregroundStyle(.secondary)
                    TextField("", text: $address)
                        .keyboardType(.emailAddress).textInputAutocapitalization(.never).autocorrectionDisabled().accessibilityLabel("Your email")
                }
                Button {
                    Task {
                        address = address.trimmingCharacters(in: .whitespaces)
                        wrong = await account.sendCode(to: address) ?? ""
                        if wrong.isEmpty { waiting = true }
                    }
                } label: { Label("Email me a sign-in code", systemImage: "envelope") }
                    .buttonStyle(Filled(wide: true)).disabled(!address.contains("@") || account.busy)
            }
            if !wrong.isEmpty { Text(wrong).font(.footnote).foregroundStyle(.red) }
        } header: {
            Text("Account (optional)")
        } footer: {
            Text(account.signedIn
                 ? "Your tracks, marked spots and photos are saved to your account and are private to you. Deleting the account removes them from the site; tracks on this phone stay on this phone."
                 : "No password. Enter your email and a 6-digit code is sent to it; that also creates your account. Your tracks, marked spots and photos are then saved to it and come back on a new phone. The email comes from Campfire, whose site keeps the account, and the same account works in the Campfire Southwest app. Without an account, everything stays on this phone.")
        }
        .buttonStyle(Filled(color: Theme.sage, wide: true))
        .confirmationDialog("Delete your account and every track and photo saved in it? Tracks on this phone stay on this phone.", isPresented: $confirming, titleVisibility: .visible) {
            Button("Delete my account", role: .destructive) { Task { wrong = await account.deleteAccount() ?? "" } }
            Button("Cancel", role: .cancel) {}
        }
    }
}
