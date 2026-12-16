import SwiftUI

// The optional account for the Off-Road Tracker: sign in with an emailed code, and tracks and their photos are also kept
// on the site, private to you, so they show on your other devices and on the website. Used only where Site.fullTracking is on.
@MainActor
final class TrackAccount: ObservableObject {
    static let shared = TrackAccount()      // one account for the whole app
    @Published var email = UserDefaults.standard.string(forKey: "trackAcctEmail") ?? ""
    @Published var key = UserDefaults.standard.string(forKey: "trackAcctKey") ?? ""
    @Published var busy = false
    @Published var note = ""
    // The site no longer knows this phone's sign-in, so the person is told, instead of being quietly signed out.
    @Published var dropped = UserDefaults.standard.bool(forKey: "trackAcctDropped") {
        didSet { UserDefaults.standard.set(dropped, forKey: "trackAcctDropped") }
    }

    var signedIn: Bool { !key.isEmpty }
    private var gone: [String] {
        get { UserDefaults.standard.stringArray(forKey: "trackAcctGone") ?? [] }
        set { UserDefaults.standard.set(newValue, forKey: "trackAcctGone") }
    }
    private var photosUp: Set<String> {
        get { Set(UserDefaults.standard.stringArray(forKey: "trackAcctPhotos") ?? []) }
        set { UserDefaults.standard.set(Array(newValue), forKey: "trackAcctPhotos") }
    }

    private struct Listed: Decodable {
        var id: String
        var points: Int
        var title: String?
        var marks: [TrackMark]?
        var edited: Double?
    }

    private func call(_ method: String, _ path: String, body: Data? = nil, type: String = "application/json") async -> (Data, Int)? {
        var request = URLRequest(url: Site.accountBase.appendingPathComponent(path))
        request.httpMethod = method
        request.timeoutInterval = 60
        let sent = key
        if !sent.isEmpty { request.setValue(sent, forHTTPHeaderField: "X-Track-Key") }
        if let body { request.httpBody = body; request.setValue(type, forHTTPHeaderField: "Content-Type") }
        guard let (data, response) = try? await URLSession.shared.data(for: request), let http = response as? HTTPURLResponse else { return nil }
        // The key was removed: sign in again. A late answer about an older key must not undo a newer sign-in.
        if http.statusCode == 401, !sent.isEmpty, sent == key { store(email: email, key: ""); dropped = true }
        return (data, http.statusCode)
    }

    private func problem(_ result: (Data, Int)?) -> String? {
        guard let result else { return "No connection. Try again when you have signal." }
        if result.1 == 200 { return nil }
        let said = (try? JSONSerialization.jsonObject(with: result.0)) as? [String: Any]
        return (said?["error"] as? String) ?? "That did not work. Please try again."
    }

    private func store(email: String, key: String) {
        self.email = email
        self.key = key
        UserDefaults.standard.set(email, forKey: "trackAcctEmail")
        UserDefaults.standard.set(key, forKey: "trackAcctKey")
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
        store(email: address.lowercased(), key: key)
        dropped = false
        return nil
    }

    // Turns the web link for one saved track on or off. On gives the link; off, or any failure, gives nothing.
    func share(_ id: UUID, on: Bool) async -> URL? {
        let body = try? JSONSerialization.data(withJSONObject: ["action": on ? "on" : "off"])
        guard let result = await call("POST", "api/tracks/" + id.uuidString.lowercased() + "/share", body: body), result.1 == 200,
              let said = (try? JSONSerialization.jsonObject(with: result.0)) as? [String: Any], let token = said["token"] as? String, !token.isEmpty else { return nil }
        return URL(string: Site.accountBase.absoluteString + "/tracks.html?s=" + token)
    }

    func signOut() async {
        _ = await call("POST", "api/tracks/signout")
        store(email: email, key: "")
        dropped = false
        note = ""
    }

    // Removes the account and everything in it from the site. Tracks already on this phone stay on this phone.
    func deleteAccount() async -> String? {
        busy = true
        defer { busy = false }
        if let wrong = problem(await call("DELETE", "api/tracks/account")) { return wrong }
        store(email: "", key: "")
        gone = []
        photosUp = []
        note = ""
        return nil
    }

    // Called when a track is deleted on this phone, so it is deleted from the account too.
    func removed(_ id: UUID) {
        guard signedIn else { return }
        gone = gone + [id.uuidString.lowercased()]
    }

    // Makes the phone and the account match: deletions first, then tracks the phone has that the account lacks or has
    // an older copy of, then tracks the account has that the phone lacks. Photos travel with their tracks.
    func sync(_ shelf: RouteShelf) async {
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
            for route in shelf.routes where dead.contains(route.id.uuidString.lowercased()) { shelf.delete(route) }
        }
        for route in shelf.routes {
            let id = route.id.uuidString.lowercased()
            for mark in route.marks ?? [] { await sendPhoto(mark) }
            if let copy = there[id] {
                // Changed on the website since this phone last changed it: take that copy.
                if (copy.edited ?? 0) > (route.edited ?? 0) + 1,
                   let got = await call("GET", "api/tracks/" + id), got.1 == 200, let newer = try? JSONDecoder().decode(SavedRoute.self, from: got.0) {
                    shelf.save(newer)
                    fetched += 1
                    continue
                }
                if copy.points == route.pts.count, copy.title == route.title, (copy.marks ?? []) == (route.marks ?? []) { continue }
            }
            if let body = try? JSONEncoder().encode(route), await call("PUT", "api/tracks/" + id, body: body)?.1 == 200 { sent += 1 }
        }
        let here = Set(shelf.routes.map { $0.id.uuidString.lowercased() })
        for item in listed where !here.contains(item.id.lowercased()) && !gone.contains(item.id.lowercased()) {
            guard let got = await call("GET", "api/tracks/" + item.id), got.1 == 200, let route = try? JSONDecoder().decode(SavedRoute.self, from: got.0) else { continue }
            for mark in route.marks ?? [] { await fetchPhoto(mark) }
            shelf.save(route)
            fetched += 1
        }
        let when = DateFormatter()
        when.timeStyle = .short
        note = "Synced at " + when.string(from: Date()) + (sent + fetched > 0 ? " (\(sent) sent, \(fetched) received)" : "")
    }

    private func sendPhoto(_ mark: TrackMark) async {
        guard let file = mark.photo, !photosUp.contains(file) else { return }
        let id = file.replacingOccurrences(of: ".jpg", with: "").lowercased()
        guard let data = try? Data(contentsOf: RouteShelf.photos.appendingPathComponent(file)) else { return }
        if await call("PUT", "api/tracks/photo/" + id, body: data, type: "image/jpeg")?.1 == 200 { photosUp = photosUp.union([file]) }
    }

    private func fetchPhoto(_ mark: TrackMark) async {
        guard let file = mark.photo else { return }
        let local = RouteShelf.photos.appendingPathComponent(file)
        if FileManager.default.fileExists(atPath: local.path) { return }
        let id = file.replacingOccurrences(of: ".jpg", with: "").lowercased()
        if let got = await call("GET", "api/tracks/photo/" + id), got.1 == 200 {
            try? got.0.write(to: local)
            photosUp = photosUp.union([file])
        }
    }
}

// The account rows at the top of My tracks.
struct TrackAccountSection: View {
    @ObservedObject var account: TrackAccount
    let shelf: RouteShelf
    @State private var address = ""
    @State private var code = ""
    @State private var waiting = false       // a code has been emailed
    @State private var wrong = ""
    @State private var confirming = false

    private func useCode() {
        let typed = code.trimmingCharacters(in: .whitespaces)
        Task {
            wrong = await account.confirm(address, code: typed) ?? ""
            if account.signedIn { waiting = false; code = ""; await account.sync(shelf) }
        }
    }

    var body: some View {
        Section {
            if account.signedIn {
                // Who is signed in, with a small way out beside it.
                HStack {
                    Label(account.email, systemImage: "person.crop.circle.badge.checkmark").lineLimit(1).minimumScaleFactor(0.7)
                    Spacer()
                    Button("Sign out") { Task { await account.signOut() } }.font(.footnote).buttonStyle(.borderless)
                }
                Button { Task { await account.sync(shelf) } } label: {
                    HStack { Text("Sync now"); Spacer(); if account.busy { ProgressView() } else { Text(account.note).font(.footnote).foregroundColor(.secondary) } }
                }.buttonStyle(WideButton(strong: false))
                Link("See your tracks on the website", destination: Site.accountBase.appendingPathComponent("tracks")).buttonStyle(WideButton(strong: false))
                Button("Delete my account", role: .destructive) { confirming = true }.buttonStyle(WideButton(strong: false, danger: true))
            } else if waiting {
                // The sixth digit signs in, so nobody has to find the button.
                VStack(alignment: .leading, spacing: 2) {
                    Text("6-digit code from the email").font(.caption).foregroundColor(.secondary)
                    TextField("", text: $code).keyboardType(.numberPad).textContentType(.oneTimeCode).accessibilityLabel("6-digit code from the email")
                }
                    .onChange(of: code) { typed in
                        if typed.trimmingCharacters(in: .whitespaces).count == 6 && !account.busy { useCode() }
                    }
                Button("Sign in") { useCode() }.buttonStyle(WideButton())
                .disabled(code.count < 6 || account.busy)
                Button("Use a different email") { waiting = false; wrong = "" }.buttonStyle(WideButton(strong: false))
            } else {
                if account.dropped { Text("This phone was signed out of the site. Sign in again to keep saving your tracks. Nothing on this phone was lost.").font(.subheadline.weight(.semibold)) }
                VStack(alignment: .leading, spacing: 2) {
                    Text("Your email").font(.caption).foregroundColor(.secondary)
                    TextField("", text: $address)
                        .keyboardType(.emailAddress).textInputAutocapitalization(.never).autocorrectionDisabled().accessibilityLabel("Your email")
                        .onAppear { if address.isEmpty { address = account.email } }
                }
                Button("Email me a sign-in code") {
                    Task {
                        address = address.trimmingCharacters(in: .whitespaces)
                        wrong = await account.sendCode(to: address) ?? ""
                        if wrong.isEmpty { waiting = true }
                    }
                }.buttonStyle(WideButton())
                .disabled(!address.contains("@") || account.busy)
            }
            if !wrong.isEmpty { Text(wrong).font(.footnote).foregroundColor(.red) }
        } header: {
            Text("Account")
        } footer: {
            Text(account.signedIn
                 ? "Your tracks, marked spots and photos are saved to your account and are private to you."
                 : "No password. Enter your email and we send a 6-digit code. New here? That creates your account. Every track already on this phone is then saved to it, with its marked spots and photos, and shows on your other devices and on the website. Without an account, tracks stay on this phone only.")
        }
        .confirmationDialog("Delete your account and every track and photo saved in it? Tracks on this phone stay on this phone.", isPresented: $confirming, titleVisibility: .visible) {
            Button("Delete my account", role: .destructive) { Task { wrong = await account.deleteAccount() ?? "" } }
            Button("Cancel", role: .cancel) {}
        }
    }
}
