import SwiftUI
import MessageUI
import MapKit
import PhotosUI
import CoreLocation

// Gatherings: bonfires, potlucks and meetups campers post for each other.
// One question decides the kind. Open to everyone shows where it is, like a notice. Ask first hides the spot until
// the host says yes. Invite only hides it from everyone but the people the host sends a link to.
// Campers post without an account: an emailed link confirms each gathering before anyone else can see it.

// The gathering was removed, or never existed.
struct GatherGone: LocalizedError {
    var errorDescription: String? { "This gathering is no longer here." }
}

// What the app asks the website for. The owner's sign-in is a cookie the phone keeps.
enum GatherAPI {
    static func call(_ path: String, _ body: [String: Any] = [:], method: String = "POST") async throws -> Any {
        var url = Site.base.appendingPathComponent("api")
        for part in path.split(separator: "/") { url = url.appendingPathComponent(String(part)) }
        var req = URLRequest(url: url)
        req.httpMethod = method
        if method == "POST" {
            req.setValue("application/json", forHTTPHeaderField: "Content-Type")
            req.httpBody = try JSONSerialization.data(withJSONObject: body)
            if let key = UserDefaults.standard.string(forKey: "trackAcctKey"), !key.isEmpty { req.setValue(key, forHTTPHeaderField: "X-Track-Key") }   // signed in: the site knows the email is yours
        }
        let (data, response) = try await URLSession.shared.data(for: req)
        let json = try? JSONSerialization.jsonObject(with: data)
        if let http = response as? HTTPURLResponse, http.statusCode == 404, path.hasPrefix("gather/") { throw GatherGone() }
        if let http = response as? HTTPURLResponse, http.statusCode >= 400 {
            let said = (json as? [String: Any])?["error"] as? String
            let plain = http.statusCode == 403 ? "That is not open to you. A gathering by invitation needs the host's invite link."
                : http.statusCode == 404 ? "This gathering is no longer here."
                : "That did not go through. Check your signal and try again."
            throw SiteError(message: said ?? plain)
        }
        return json ?? [String: Any]()
    }

    static func view(_ id: String) async throws -> [String: Any] {
        try await call("gather/\(id)/view", GatherKeys.all(id)) as? [String: Any] ?? [:]
    }

    static func host(_ id: String, _ action: String, _ more: [String: Any] = [:]) async throws -> [String: Any] {
        var body = more
        body["key"] = GatherKeys.get("h", id)
        body["action"] = action
        return try await call("gather/\(id)/host", body) as? [String: Any] ?? [:]
    }
}

// A gathering link: qcampfire.com/g/<id>?i=<invite code>, or the kind the site emails, qcampfire.com/?g=<id>&h=<host key>.
// Any keys in the link are kept on this phone, so an invited guest is let in and a host manages their gathering here.
struct LinkedGather: Identifiable {
    let id: String
    let confirm: Bool          // the host opened the emailed link, which is what puts the gathering up

    init?(_ url: URL) {
        let items = URLComponents(url: url, resolvingAgainstBaseURL: false)?.queryItems ?? []
        func value(_ name: String, _ pattern: String) -> String {
            let found = items.first { $0.name == name }?.value ?? ""
            return found.range(of: pattern, options: .regularExpression) != nil ? found : ""
        }
        let parts = url.pathComponents
        var found = ""
        if parts.count == 3, parts[1] == "g" { found = parts[2] }
        else if parts.count <= 1 { found = value("g", "^[A-Za-z0-9_-]{4,60}$") }
        guard found.range(of: "^[A-Za-z0-9_-]{4,60}$", options: .regularExpression) != nil else { return nil }
        id = found
        let invite = value("i", "^[a-z0-9]{8,24}$"), host = value("h", "^[A-Za-z0-9_-]{12,60}$"), asked = value("r", "^[a-z0-9]{12,40}$")
        if !invite.isEmpty { GatherKeys.set("i", id, invite) }
        if !host.isEmpty { GatherKeys.set("h", id, host) }
        if !asked.isEmpty { GatherKeys.set("r", id, asked) }
        confirm = !host.isEmpty
    }
}

// The keys this phone holds: h for a gathering it posted, r for a request it made, i for an invite it opened.
enum GatherKeys {
    private static func name(_ kind: String) -> String { "gather." + kind }

    static func get(_ kind: String, _ id: String) -> String {
        (UserDefaults.standard.dictionary(forKey: name(kind)) as? [String: String])?[id] ?? ""
    }

    static func set(_ kind: String, _ id: String, _ value: String) {
        var held = UserDefaults.standard.dictionary(forKey: name(kind)) as? [String: String] ?? [:]
        if value.isEmpty { held.removeValue(forKey: id) } else { held[id] = value }
        UserDefaults.standard.set(held, forKey: name(kind))
    }

    static func ids(_ kind: String) -> [String] {
        Array((UserDefaults.standard.dictionary(forKey: name(kind)) as? [String: String] ?? [:]).keys)
    }

    static func all(_ id: String) -> [String: Any] {
        ["k": get("h", id), "r": get("r", id), "i": get("i", id)]
    }
}

// Where the phone is, asked for once. Nothing is kept.
final class WhereAmI: NSObject, CLLocationManagerDelegate {
    private let manager = CLLocationManager()
    private var done: ((CLLocationCoordinate2D?) -> Void)?

    override init() {
        super.init()
        manager.delegate = self
        manager.desiredAccuracy = kCLLocationAccuracyHundredMeters
    }

    @MainActor func get() async -> CLLocationCoordinate2D? {
        await withCheckedContinuation { (waiting: CheckedContinuation<CLLocationCoordinate2D?, Never>) in
            done = { waiting.resume(returning: $0) }
            let status = manager.authorizationStatus
            if status == .denied || status == .restricted { finish(nil) }
            else if status == .notDetermined { manager.requestWhenInUseAuthorization() }
            else { manager.requestLocation() }
        }
    }

    private func finish(_ at: CLLocationCoordinate2D?) {
        let tell = done
        done = nil
        tell?(at)
    }

    func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        guard done != nil else { return }
        let status = manager.authorizationStatus
        if status == .authorizedWhenInUse || status == .authorizedAlways { manager.requestLocation() }
        else if status == .denied || status == .restricted { finish(nil) }
    }

    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        finish(locations.last?.coordinate)
    }

    func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
        finish(nil)
    }
}

// A pin for the exact spot, or a dashed circle with the spot somewhere inside it.
struct GatherMap: UIViewRepresentable {
    let center: CLLocationCoordinate2D
    let radius: Double      // metres; 0 means the exact spot

    func makeUIView(context: Context) -> MKMapView {
        let map = MKMapView()
        map.delegate = context.coordinator
        map.isRotateEnabled = false
        map.isPitchEnabled = false
        return map
    }

    func updateUIView(_ map: MKMapView, context: Context) {
        map.removeOverlays(map.overlays)
        map.removeAnnotations(map.annotations)
        let span = max(radius * 3.2, 2500)
        map.setRegion(MKCoordinateRegion(center: center, latitudinalMeters: span, longitudinalMeters: span), animated: false)
        if radius > 0 {
            map.addOverlay(MKCircle(center: center, radius: radius))
        } else {
            let pin = MKPointAnnotation()
            pin.coordinate = center
            map.addAnnotation(pin)
        }
    }

    func makeCoordinator() -> Lines { Lines() }

    final class Lines: NSObject, MKMapViewDelegate {
        func mapView(_ mapView: MKMapView, rendererFor overlay: MKOverlay) -> MKOverlayRenderer {
            guard let circle = overlay as? MKCircle else { return MKOverlayRenderer(overlay: overlay) }
            let drawn = MKCircleRenderer(circle: circle)
            drawn.fillColor = UIColor.systemTeal.withAlphaComponent(0.2)
            drawn.strokeColor = UIColor.systemTeal
            drawn.lineWidth = 2
            drawn.lineDashPattern = [6, 4]
            return drawn
        }
    }
}

struct GatherRow: Identifiable {
    let id: String
    let title: String
    let when: String
    let area: String
    let open: Bool
    let miles: Double?
    let going: Int
    let day: String
    let invite: Bool
    var mine = ""          // "You are hosting", "You asked to come" and so on, for the phone's own gatherings

    init?(_ raw: Any, id known: String? = nil) {
        guard let o = raw as? [String: Any], let id = known ?? (o["id"] as? String) else { return nil }
        self.id = id
        day = o["day"] as? String ?? ""
        invite = (o["mode"] as? String ?? "") == "invite"
        title = o["title"] as? String ?? ""
        when = o["when"] as? String ?? ""
        area = o["area"] as? String ?? ""
        open = (o["mode"] as? String ?? "") == "open"
        miles = o["mi"] as? Double
        going = o["going"] as? Int ?? 0
    }
}

// The list: open gatherings for all, and the ask-first ones near the phone once it shares where it is.
// The Events tab: gatherings campers post, the season's shows and the calendar, one switch apart.
// How many gathering pages are open on top of the list. While any is, the bar above the list stays out of the way.
final class EventsDepth: ObservableObject {
    static let shared = EventsDepth()
    @Published var open = 0
    func enter() { open += 1 }
    // A page going away is counted a moment later, so moving from one gathering page to the next never flips the bar
    // while the move is still happening.
    func leave() { DispatchQueue.main.asyncAfter(deadline: .now() + 0.6) { self.open = max(0, self.open - 1) } }
}

struct EventsView: View {
    @AppStorage("eventsPart") private var part = "gather"

    // The Gatherings | Shows | Calendar switch. On Gatherings it is part of the list's own first screen, so a gathering's
    // page or the host form simply covers it. Nothing is shown or hidden while a page is moving.
    private var bar: some View {
        Picker("Show", selection: $part) {
            Text("Gatherings").tag("gather")
            Text("Shows").tag("shows")
            Text("Calendar").tag("calendar")
        }
        .pickerStyle(.segmented)
        .padding(.horizontal, 16).padding(.vertical, 8)
        .background(Theme.page)
    }

    var body: some View {
        if part == "gather" {
            GatheringsView(embedded: true, top: AnyView(bar))
        } else {
            VStack(spacing: 0) {
                bar
                ShowsView(fixed: part).id(part)      // each choice starts at its own top, not where the last list was scrolled to
            }
        }
    }
}

struct GatheringsView: View {
    var embedded = false          // inside the Events tab there is nothing to close
    var top: AnyView? = nil       // the Events tab's switch, shown above this list only
    @State private var opened: String?            // a gathering just posted, opened once the form has closed
    @State private var showOpened = false
    @Environment(\.dismiss) private var dismiss
    @State private var rows: [GatherRow] = []
    @State private var mine: [GatherRow] = []
    @State private var note = ""
    @State private var texting = false
    @State private var placed = false
    @State private var busy = false
    @State private var locator = WhereAmI()
    @State private var ownerIn = false
    @State private var handle = ""
    @State private var password = ""
    @State private var ownerNote = ""
    @AppStorage(OwnerMode.key) private var ownerMode = false
    @State private var posting = false
    @State private var postKind = "ask"
    @State private var lastAt: CLLocationCoordinate2D?     // the last place the phone shared, so a refresh keeps the nearby ones
    @State private var yours: [GatherRow] = []              // gatherings this phone hosts or has asked to join

    var body: some View {
        NavigationStack {
            List {
                Section {
                    DesertBanner(title: "Gatherings", subtitle: "Bonfires, potlucks and meetups by campers", scene: "campfire")
                }
                .listRowInsets(EdgeInsets())
                .listRowBackground(Color.clear)

                // One button finds what is near. Open gatherings show without it.
                Section {
                    Button {
                        Task { await near() }
                    } label: {
                        Label(busy ? "Finding where you are…" : "Find gatherings near me", systemImage: "location.fill")
                            .labelStyle(CenteredLabel()).font(.headline).frame(maxWidth: .infinity).padding(.vertical, 6)
                    }
                    .buttonStyle(.borderedProminent).tint(Theme.primary).disabled(busy)
                    .listRowInsets(EdgeInsets()).listRowBackground(Color.clear)
                } footer: {
                    if !note.isEmpty { Text(note) }      // only an answer to the button: nothing near, or no location
                }

                if !yours.isEmpty {
                    Section("Yours") { ForEach(yours) { row in line(row) } }
                }

                if busy {
                    Section {
                        HStack(spacing: 10) { ProgressView(); Text("Looking near you…").foregroundColor(.secondary) }
                    } header: {
                        Text("Coming up")
                    }
                } else if !shown.isEmpty {
                    Section {
                        ForEach(shown) { row in line(row) }
                    } header: {
                        Text(placed ? "Coming up near you" : "Coming up")
                    }
                }

                // Posting: the three kinds as pictures, each opening the form already set to that kind.
                Section {
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Host a gathering").font(.title3.weight(.bold))
                        Text("Pick who can come. You can change it on the next screen.").font(.footnote).foregroundColor(.secondary)
                        HStack(spacing: 8) {
                            kindTile("megaphone.fill", "Open", "Everyone welcome", "open")
                            kindTile("hand.raised.fill", "Ask first", "You approve", "ask")
                            kindTile("envelope.fill", "Invite", "Your link only", "invite")
                        }
                    }
                    .padding(.vertical, 6)
                } footer: {
                    Text("Campers arrange these themselves. Campfire does not run or check them. Always tell someone where you are going and when to expect you back.")
                }

                if !mine.isEmpty {
                    Section("Everything posted (owner only)") { ForEach(mine) { row in line(row) } }
                }

                if ownerMode {
                Section {
                    if ownerIn {
                        Label("Signed in as the owner", systemImage: "checkmark.seal")
                    } else {
                        TextField("", text: $handle).labeled("Owner name").textInputAutocapitalization(.never).autocorrectionDisabled()
                        SecureField("", text: $password).labeled("Password")
                        Button("Sign in as the owner") { Task { await signIn() } }.buttonStyle(WideButton())
                            .disabled(handle.isEmpty || password.isEmpty)
                    }
                    if !ownerNote.isEmpty { Text(ownerNote).font(.footnote).foregroundColor(.secondary) }
                } header: {
                    Text("Owner")
                } footer: {
                    Text("Signed in, you see every gathering posted and can remove any of them.")
                }
                }
            }
            .navigationTitle("Gatherings")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar(embedded ? .hidden : .visible, for: .navigationBar)
            .safeAreaInset(edge: .top, spacing: 0) { if let top { top } }
            // Posting closes the form first; only then does the new gathering open, from this list. The form never
            // opens another page on top of itself.
            .navigationDestination(isPresented: $posting) {
                GatherPostForm(owner: ownerIn, start: postKind) { id in
                    Task {
                        await loadYours()
                        try? await Task.sleep(nanoseconds: 800_000_000)
                        opened = id
                        showOpened = true
                    }
                }
            }
            .navigationDestination(isPresented: $showOpened) { GatheringDetail(id: opened ?? "") }
            .toolbar { ToolbarItem(placement: .cancellationAction) { if !embedded { Button("Close") { dismiss() } } } }
            .task { await load(nil) }
            .refreshable { await load(nil) }
        }
    }

    private var shown: [GatherRow] {
        let own = Set(yours.map { $0.id })
        return rows.filter { !own.contains($0.id) }.sorted { $0.day < $1.day }
    }

    private func kindTile(_ icon: String, _ title: String, _ words: String, _ kind: String) -> some View {
        Button {
            postKind = kind
            posting = true
        } label: {
            VStack(spacing: 6) {
                Image(systemName: icon).font(.system(size: 22, weight: .semibold)).foregroundColor(.white)
                    .frame(width: 50, height: 50).background(Theme.primary).clipShape(Circle())
                Text(title).font(.subheadline.weight(.bold)).foregroundColor(.primary)
                Text(words).font(.caption2).foregroundColor(.secondary).multilineTextAlignment(.center).lineLimit(2)
            }
            .frame(maxWidth: .infinity).padding(.vertical, 10)
            .background(Theme.soft).clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
        }
        .buttonStyle(.borderless)
        .accessibilityLabel("Host a gathering: " + title + ", " + words)
    }

    private func line(_ row: GatherRow) -> some View {
        NavigationLink {
            GatheringDetail(id: row.id)
        } label: {
            HStack(spacing: 12) {
                Image(systemName: row.open ? "megaphone.fill" : row.invite ? "envelope.fill" : "hand.raised.fill").font(.system(size: 16, weight: .semibold)).foregroundColor(.white)
                    .frame(width: 38, height: 38).background(row.open ? Theme.primary : Theme.accent).clipShape(Circle())
                VStack(alignment: .leading, spacing: 3) {
                    Text(row.title).font(.subheadline.weight(.semibold))
                    Text(detail(row)).font(.footnote).foregroundColor(.secondary)
                    Text(row.mine.isEmpty ? (row.open ? "Open to everyone" : "Ask first") : row.mine).font(.caption.weight(.bold)).foregroundColor(row.open ? Theme.primary : Theme.accent)
                }
            }
        }
    }

    private func detail(_ row: GatherRow) -> String {
        var parts = [row.when, row.area]
        if let miles = row.miles { parts.append(miles < 1 ? "about a mile away" : "about \(Int(miles.rounded())) miles away") }
        if row.going > 0 { parts.append("\(row.going) coming") }
        return parts.filter { !$0.isEmpty }.joined(separator: " · ")
    }

    private func near() async {
        busy = true
        note = ""
        let at = await locator.get()
        guard let at = at else {
            busy = false
            note = "Your phone did not share its location. Allow location for Campfire in Settings, then tap again."
            return
        }
        await load(at, asked: true)
        busy = false
        UINotificationFeedbackGenerator().notificationOccurred(.success)
    }

    // The phone's own gatherings, read with the keys it holds, so a host or guest can always get back to them.
    private func loadYours() async {
        var found: [GatherRow] = []
        if !(UserDefaults.standard.string(forKey: "trackAcctKey") ?? "").isEmpty, let all = await Site.mine() {
            for g in all.gather where GatherKeys.get("h", g.id).isEmpty { GatherKeys.set("h", g.id, g.key) }
        }
        for (kind, label) in [("h", "You are hosting"), ("r", "")] {
            for id in GatherKeys.ids(kind) where !found.contains(where: { $0.id == id }) {
                guard let view = try? await GatherAPI.view(id), !(view["past"] as? Bool ?? false), var row = GatherRow(view, id: id) else { continue }
                let state = view["state"] as? String ?? ""
                let waiting = view["waiting"] as? Int ?? 0
                row.mine = !label.isEmpty ? ((view["pending"] as? Bool ?? false) ? "Yours: check your email to put it up" : waiting > 0 ? label + " · \(waiting) waiting for your answer" : label)
                    : state == "yes" ? "You are going" : state == "wait" ? "You asked: waiting for the host" : state == "no" ? "The host said no this time" : ""
                if !row.mine.isEmpty { found.append(row) }
            }
        }
        yours = found.sorted { $0.day < $1.day }
    }

    private func load(_ at: CLLocationCoordinate2D?, asked: Bool = false) async {
        // A refresh with no new place reuses the last one. Without it the list would fall back to open gatherings only.
        let at = at ?? lastAt
        if at != nil { lastAt = at }
        await loadYours()
        do {
            let body: [String: Any] = at == nil ? [:] : ["lat": String(at!.latitude), "lon": String(at!.longitude)]
            let raw = try await GatherAPI.call("gather/near", body) as? [Any] ?? []
            rows = raw.compactMap { GatherRow($0) }
            placed = at != nil
            if asked {
                note = shown.isEmpty ? "No gatherings near you right now. Be the first: host one below."
                    : shown.count == 1 ? "Found 1 gathering near you." : "Found \(shown.count) gatherings near you."
            } else if !placed { note = "" }
            else if note.hasPrefix("Found") || note.hasPrefix("No gatherings") {
                // a quiet refresh keeps the count under the button honest
                note = shown.isEmpty ? "No gatherings near you right now. Be the first: host one below."
                    : shown.count == 1 ? "Found 1 gathering near you." : "Found \(shown.count) gatherings near you."
            }
        } catch {
            note = error.localizedDescription
        }
        if let all = try? await GatherAPI.call("gather", method: "GET") as? [Any] {
            ownerIn = true
            mine = all.compactMap { GatherRow($0) }
        } else {
            ownerIn = false
            mine = []
        }
    }

    private func signIn() async {
        ownerNote = ""
        do {
            _ = try await GatherAPI.call("login", ["handle": handle, "password": password])
            password = ""
            await load(nil)
            if !ownerIn { ownerNote = "That account is not the owner's." }
        } catch {
            ownerNote = error.localizedDescription
        }
    }
}

// One gathering, as a guest or as its host.
struct GatheringDetail: View {
    let id: String
    var confirm = false        // opened from the emailed link: an unconfirmed gathering goes up
    @Environment(\.dismiss) private var dismiss
    @State private var g: [String: Any] = [:]
    @State private var leavingAsk = false
    @State private var note = ""
    @State private var texting = false
    @State private var loaded = false
    @State private var gone = false
    @State private var name = UserDefaults.standard.string(forKey: "gather.name") ?? ""
    @State private var ask = ""
    @State private var mail = ""
    @State private var busy = false
    @State private var locator = WhereAmI()
    @State private var replies: [String: String] = [:]
    @State private var spot = ""
    @State private var directions = ""
    @State private var removing = false
    @State private var reported = false
    @State private var reporting = false

    private var publicLink: String { Site.base.absoluteString + "/g/" + id }
    private var inviteLink: String { publicLink + "?i=" + s("invite") }
    private var inviteMax: Int { max(3, n("inviteMax")) }
    private var inviteWords: String { "You are invited: " + s("title") + ", " + s("when") + ". Tap to say you are coming and see the spot: " + inviteLink }
    private var readyPost: String {
        s("title") + "\n" + s("when") + " · " + s("area") + "\n"
            + (s("mode") == "open" ? "Everyone is welcome. Details here:" : "Ask to come here, and I will send you the exact spot:") + "\n" + publicLink
    }

    private func report() async {
        _ = try? await GatherAPI.call("gather/\(id)/report")
        reported = true
    }

    private func s(_ key: String) -> String { g[key] as? String ?? "" }
    private func b(_ key: String) -> Bool { g[key] as? Bool ?? false }
    private func n(_ key: String) -> Int { g[key] as? Int ?? 0 }

    private var exact: CLLocationCoordinate2D? {
        guard let lat = Double(s("lat")), let lon = Double(s("lon")) else { return nil }
        return CLLocationCoordinate2D(latitude: lat, longitude: lon)
    }

    private var circle: CLLocationCoordinate2D? {
        guard let lat = Double(s("clat")), let lon = Double(s("clon")) else { return nil }
        return CLLocationCoordinate2D(latitude: lat, longitude: lon)
    }

    var body: some View {
        List {
            if gone {
                Text("This gathering is no longer here. The host may have removed it.")
            } else if !loaded {
                Text("Loading…").foregroundColor(.secondary)
            } else {
                if b("host") && b("pending") {
                    Section {
                        Label("Not up yet", systemImage: "envelope.badge").font(.headline)
                        Text("We emailed you a link. Open it to put your gathering up. Until then only you can see it. Pull down here afterwards.")
                            .font(.footnote).foregroundColor(.secondary)
                    }
                }
                top
                place
                if !s("text").isEmpty { Section("Details") { Text(s("text")) } }
                if b("host") { hostTools } else if !b("past") { guest }
                if !b("host") {
                    Section {
                        Button(role: .destructive) { reporting = true } label: { wide(reported ? "Reported. Thank you." : "Report this gathering", "flag.fill") }
                            .buttonStyle(.bordered).disabled(reported)
                            .confirmationDialog("Report this gathering as unsafe, abusive or not real?", isPresented: $reporting, titleVisibility: .visible) {
                                Button("Report it", role: .destructive) { Task { await report() } }
                            }
                    } footer: {
                        Text("Report anything unsafe, abusive or not a real gathering. Reported gatherings are reviewed and removed within 24 hours.")
                    }
                }
                if !note.isEmpty { Section { Text(note).font(.footnote).foregroundColor(.secondary) } }
            }
        }
        .navigationTitle("Gathering")
        .navigationBarTitleDisplayMode(.inline)
        .task {
            await reload()
            // A host waiting on requests, or a guest waiting on an answer, sees changes without pulling down.
            while !Task.isCancelled {
                try? await Task.sleep(nanoseconds: 20_000_000_000)
                if Task.isCancelled { break }
                if gone { break }
                do { let fresh = try await GatherAPI.view(id); if b("host") || s("state") == "wait" || fresh["state"] as? String != s("state") { g = fresh } }
                catch { if error is GatherGone { fail(error) } }
            }
        }
        .refreshable { await reload() }
        // The answer to a host's button ("Directions saved.") shows at the bottom of the screen, wherever the page is scrolled.
        .safeAreaInset(edge: .bottom) {
            if !note.isEmpty && b("host") {
                Text(note).font(.subheadline.weight(.semibold)).frame(maxWidth: .infinity).padding(.vertical, 10).padding(.horizontal, 16)
                    .background(.thinMaterial)
            }
        }
        .scrollDismissesKeyboard(.interactively)
        .toolbar { ToolbarItemGroup(placement: .keyboard) { Spacer(); Button("Done") { hideKeyboard() } } }
        .confirmationDialog("Remove this gathering? Guests lose the page and the spot.", isPresented: $removing, titleVisibility: .visible) {
            Button("Remove it", role: .destructive) { Task { await remove() } }
        }
    }

    // A full-width button with a picture, used for every action on this page.
    private func wide(_ words: String, _ icon: String) -> some View {
        Label(words, systemImage: icon).labelStyle(CenteredLabel()).font(.subheadline.weight(.semibold)).frame(maxWidth: .infinity).padding(.vertical, 5)
    }

    // A box to type in, with its picture on the left and its name above it. The box itself starts empty.
    private func named<Box: View>(_ label: String, _ icon: String, @ViewBuilder box: () -> Box) -> some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: icon).foregroundColor(Theme.primary).frame(width: 26).padding(.top, 2)
            VStack(alignment: .leading, spacing: 2) {
                Text(label).font(.caption).foregroundColor(.secondary)
                box().accessibilityLabel(label)
            }
        }
    }

    // One fact: a picture, what it is, and its value.
    private func fact(_ icon: String, _ label: String, _ value: String) -> some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: icon).font(.system(size: 17, weight: .semibold)).foregroundColor(Theme.primary).frame(width: 26)
            VStack(alignment: .leading, spacing: 1) {
                Text(label).font(.caption).foregroundColor(.secondary)
                Text(value).font(.subheadline.weight(.semibold))
            }
        }
        .accessibilityElement(children: .combine)
    }

    private var coming: String {
        var line = "\(n("going"))"
        if !s("max").isEmpty { line += " of " + s("max") }
        return line
    }

    private var top: some View {
        Section {
            VStack(alignment: .leading, spacing: 8) {
                Image(systemName: s("mode") == "open" ? "megaphone.fill" : s("mode") == "invite" ? "envelope.fill" : "hand.raised.fill")
                    .font(.system(size: 20, weight: .semibold)).foregroundColor(.white)
                    .frame(width: 46, height: 46).background(Color.white.opacity(0.22)).clipShape(Circle())
                Text(s("title")).font(.title2.weight(.heavy)).foregroundColor(.white)
                Text(kind).font(.footnote).foregroundColor(.white.opacity(0.92))
            }
            .frame(maxWidth: .infinity, alignment: .leading).padding(16)
            .background(Theme.primary)
            .listRowInsets(EdgeInsets())
            fact("clock.fill", "When", s("when"))
            fact("person.fill", "Host", s("name"))
            if n("going") > 0 || !s("max").isEmpty { fact("person.3.fill", "Coming", coming) }
            if b("full") && !b("host") && s("state") != "yes" {
                Label("This gathering is full", systemImage: "xmark.circle.fill").font(.subheadline.weight(.bold)).foregroundColor(.red)
            }
            // The host's photo, once it has passed the photo check. Until then nothing shows.
            if !s("photo").isEmpty, let picture = URL(string: Site.base.absoluteString + "/_blob/" + s("photo")) {
                AsyncImage(url: picture) { phase in
                    if let image = phase.image {
                        image.resizable().scaledToFill().frame(maxWidth: .infinity).frame(height: 200).clipped()
                            .clipShape(RoundedRectangle(cornerRadius: 12)).accessibilityLabel("Photo from the host")
                    } else if b("host"), phase.error != nil {
                        Text("Your photo shows here after a quick check.").font(.footnote).foregroundColor(.secondary)
                    }
                }
            }
        }
    }

    private var kind: String {
        switch s("mode") {
        case "open": return "Open to everyone. No need to ask."
        case "invite": return "By invitation. The host's link shows the exact spot."
        default: return "Ask first. The host approves who gets the exact spot."
        }
    }

    @ViewBuilder private var place: some View {
        if let at = exact {
            Section("Exact spot") {
                fact("mappin.circle.fill", "Coordinates", s("lat") + ", " + s("lon")).textSelection(.enabled)
                if !s("spot").isEmpty { fact("eye.fill", "How to spot the camp", s("spot")) }
                if !s("dir").isEmpty { fact("signpost.right.fill", "Directions from the host", s("dir")) }
                GatherMap(center: at, radius: 0).frame(height: 220).listRowInsets(EdgeInsets())
                if let maps = URL(string: "https://maps.apple.com/?daddr=" + s("lat") + "," + s("lon")) {
                    Link(destination: maps) { wide("Open in Maps", "arrow.triangle.turn.up.right.diamond.fill") }
                        .buttonStyle(.borderedProminent).tint(Theme.primary)
                }
                if !b("host") && !b("open") { Text("Please keep the spot to yourself.").font(.footnote).foregroundColor(.secondary) }
            }
        } else if let middle = circle, !b("past") {
            Section(s("area")) {
                GatherMap(center: middle, radius: Double(s("cr")) ?? 1200).frame(height: 220).listRowInsets(EdgeInsets())
                Text("The camp is at a random place inside this circle, never at its middle.").font(.footnote).foregroundColor(.secondary)
            }
        } else {
            Section("Where") {
                Text(s("area"))
                if b("past") { Text("This gathering has ended.").font(.footnote).foregroundColor(.secondary) }
                // A hidden gathering with no spot on the map: the host's words, for people who were let in.
                if !s("spot").isEmpty { Text(s("spot")) }
                if !s("dir").isEmpty {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Directions from the host").font(.caption).foregroundColor(.secondary)
                        Text(s("dir"))
                    }
                } else if !b("past") && !b("open") && s("spot").isEmpty && !b("host") {
                    Text(s("mode") == "invite" ? "By invitation: the host's invite link shows how to get there." : "The host shares directions with people they approve.")
                        .font(.footnote).foregroundColor(.secondary)
                }
            }
        }
    }

    // What a guest sees: the form to ask, or where their request stands.
    @ViewBuilder private var guest: some View {
        let state = s("state"), reply = s("reply")
        if state == "yes" {
            Section("You are in") {
                if !reply.isEmpty { Text(s("name") + " says: " + reply) }
                Text("The host knows you are coming.").font(.footnote).foregroundColor(.secondary)
                Text("Going to a camp you do not know? Always tell someone where you are going and when to expect you back, and leave if it does not feel right. Campfire does not check hosts or guests.")
                    .font(.footnote).foregroundColor(.secondary)
                Button(role: .destructive) { leavingAsk = true } label: { wide("I can no longer come", "xmark.circle") }.buttonStyle(.bordered)
                    .confirmationDialog("Give up your place at this gathering?", isPresented: $leavingAsk, titleVisibility: .visible) {
                        Button("I can no longer come", role: .destructive) { Task { await leave() } }
                        Button("Keep my place", role: .cancel) {}
                    }
            }
        } else if state == "wait" {
            Section("Asked. Waiting for the host") {
                Text("Pull down to check again. The spot shows here once the host says yes.").font(.footnote).foregroundColor(.secondary)
                Button(role: .destructive) { Task { await leave() } } label: { wide("Take my request back", "arrow.uturn.backward") }.buttonStyle(.bordered)
            }
        } else if state == "no" {
            Section("The host could not fit you in this time") {
                if !reply.isEmpty { Text(s("name") + " says: " + reply) }
            }
        } else if s("mode") == "invite" && !b("invited") {
            Section { Text("This gathering is by invitation. Ask the host for their invite link.") }
        } else if b("full") {
            // Full: nothing to ask for. The line at the top of the page says so.
            EmptyView()
        } else {
            Section {
                HStack(spacing: 14) {
                    Image(systemName: sure ? "flame.fill" : "hand.wave.fill").font(.system(size: 26, weight: .semibold)).foregroundColor(.white)
                        .frame(width: 56, height: 56).background(Theme.primary).clipShape(Circle())
                    VStack(alignment: .leading, spacing: 3) {
                        Text(sure ? "Want to come?" : "Ask to come").font(.title3.weight(.heavy))
                        Text(sure ? "Tell \(s("name")) you are coming." : "\(s("name")) answers, then you see the exact spot.")
                            .font(.subheadline).foregroundColor(.secondary)
                    }
                }
                .padding(.vertical, 4)
                named("Your first name", "person.fill") { TextField("", text: $name) }
                named("A note for the host (optional)", "text.bubble.fill") { TextField("", text: $ask) }
                if !sure {
                    named(SignedIn.email.isEmpty ? "Email me the answer (optional)" : "Email for the answer (leave empty to use " + SignedIn.email + ")", "envelope.fill") {
                        TextField("", text: $mail).keyboardType(.emailAddress).textInputAutocapitalization(.never).autocorrectionDisabled()
                    }
                }
            }
            Section {
                Button { Task { await send() } } label: {
                    Label(busy ? "Sending…" : (sure ? "I am coming" : "Ask to come"), systemImage: sure ? "checkmark.circle.fill" : "paperplane.fill")
                        .font(.headline).frame(maxWidth: .infinity).padding(.vertical, 8)
                }
                .buttonStyle(.borderedProminent).tint(Theme.primary)
                .disabled(busy || name.trimmingCharacters(in: .whitespaces).isEmpty)
                .listRowInsets(EdgeInsets()).listRowBackground(Color.clear)
            } footer: {
                // Any problem shows here, right under the button.
                if !note.isEmpty { Text(note).foregroundColor(.red) }
                else if !sure { Text("Asking shares where you are right now with the host, and only the host, so they can see who is asking.") }
            }
        }
    }

    // Open gatherings and unused invite links let a guest straight in.
    private var sure: Bool { b("open") || (b("invited") && n("inviteLeft") > 0) }

    // What the host sees: invites, directions, and the people asking.
    @ViewBuilder private var hostTools: some View {
        if s("mode") != "invite" && !b("pending") {
            Section {
                if let facebook = URL(string: "https://www.facebook.com/sharer/sharer.php?u=" + (publicLink.addingPercentEncoding(withAllowedCharacters: .alphanumerics) ?? "")) {
                    Link(destination: facebook) { wide("Share on Facebook", "person.2.fill") }.buttonStyle(.borderedProminent).tint(Theme.primary).listRowSeparator(.hidden)
                }
                Button { UIPasteboard.general.string = readyPost; note = "Post copied. Paste it into a Facebook group, Nextdoor or a text." } label: { wide("Copy a ready-made post", "doc.on.doc") }
                    .buttonStyle(.bordered).tint(Theme.primary).listRowSeparator(.hidden)
                if let link = URL(string: publicLink) {
                    ShareLink(item: link, message: Text(s("title") + ", " + s("when"))) { wide("Share another way", "square.and.arrow.up") }
                        .buttonStyle(.bordered).tint(Theme.primary)
                }
            } header: {
                Text("Tell people about it")
            } footer: {
                Text(s("mode") == "open" ? "This link shows the place and time, the same as this page does."
                     : "This link shows only the general area. People ask you first, and you choose who gets the exact spot.")
            }
        }
        if s("mode") != "open" {
            Section {
                // The invite, by text, on Facebook, or any other way the phone can share.
                // The message sheet opens over the app, so Cancel comes straight back here.
                if MFMessageComposeViewController.canSendText() {
                    Button { texting = true } label: { wide("Text an invite", "message.fill") }
                        .buttonStyle(.borderedProminent).tint(Theme.primary).listRowSeparator(.hidden)
                        .sheet(isPresented: $texting) { TextSheet(words: inviteWords).ignoresSafeArea() }
                }
                if let facebook = URL(string: "https://www.facebook.com/sharer/sharer.php?u=" + (inviteLink.addingPercentEncoding(withAllowedCharacters: .alphanumerics) ?? "")) {
                    Link(destination: facebook) { wide("Invite on Facebook", "person.2.fill") }.buttonStyle(.bordered).tint(Theme.primary).listRowSeparator(.hidden)
                }
                if let link = URL(string: inviteLink) {
                    ShareLink(item: link, message: Text(s("title") + ", " + s("when"))) { wide("Send it another way", "square.and.arrow.up") }
                        .buttonStyle(.bordered).tint(Theme.primary).listRowSeparator(.hidden)
                }
                Button { Task { await act("newinvite") } } label: { wide("Make a new invite link", "arrow.triangle.2.circlepath") }.buttonStyle(.bordered).tint(.secondary)
            } header: {
                Text("Invite people")
            } footer: {
                Text("Your invite link lets \(inviteMax) people in without asking. It has \(n("inviteLeft")) of \(inviteMax) places left. Anyone who gets the link can take a place and see where you camp, so on Facebook send it in a message or to a group you trust."
                     + (b("pending") ? " It starts working once you open the link we emailed you." : ""))
            }

            Section {
                VStack(alignment: .leading, spacing: 2) {
                    Text("How to spot the camp").font(.caption).foregroundColor(.secondary)
                    TextField("", text: $spot).accessibilityLabel("How to spot the camp")
                }
                VStack(alignment: .leading, spacing: 2) {
                    Text("Directions").font(.caption).foregroundColor(.secondary)
                    TextField("", text: $directions, axis: .vertical).lineLimit(2...5).accessibilityLabel("Directions")
                }
                Button { hideKeyboard(); Task { await act("edit", ["spot": spot, "dir": directions], done: "Directions saved.") } } label: { wide("Save directions", "checkmark.circle.fill") }
                    .buttonStyle(.borderedProminent).tint(Theme.primary)
            } header: {
                Text("Directions for people you let in")
            } footer: {
                Text("Only approved and invited guests see these, with the exact spot.")
            }
        }

        // With no spot on the map a gathering is never in the nearby list, so there is nothing to choose.
        if s("mode") == "ask" && !s("lat").isEmpty {
            Section {
                Picker("Who can find it", selection: Binding(get: { b("pub") ? (["1", "5", "10", "25"].contains(s("seen")) ? s("seen") : "3") : "" },
                                                             set: { pick in Task { await act("public", ["pub": !pick.isEmpty, "seen": pick.isEmpty ? "3" : pick], done: "Saved.") } })) {
                    ForEach(["25", "10", "5", "3", "1"], id: \.self) { Text("Campers within \($0) \($0 == "1" ? "mile" : "miles")").tag($0) }
                    Text("Only people with my link").tag("")
                }
            } header: {
                Text("Private or public")
            } footer: {
                Text("Either way, guests see only a circle until you approve them.")
            }
        }

        Section("\(n("waiting")) waiting · \(n("going")) coming") {
            let asks = g["asks"] as? [[String: Any]] ?? []
            if asks.isEmpty { Text("Nobody has asked yet.").foregroundColor(.secondary) }
            ForEach(Array(asks.enumerated()), id: \.offset) { _, one in request(one) }
        }

        Section {
            Button(role: .destructive) { removing = true } label: { wide("Remove this gathering", "trash.fill") }.buttonStyle(.bordered)
        }
    }

    @ViewBuilder private func request(_ one: [String: Any]) -> some View {
        let rid = one["rid"] as? String ?? "", state = one["state"] as? String ?? ""
        let who = one["name"] as? String ?? "", said = one["note"] as? String ?? ""
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text(who).font(.subheadline.weight(.semibold))
                Spacer()
                Text(state == "yes" ? "Coming" : state == "no" ? "Declined" : "Waiting").font(.caption).foregroundColor(.secondary)
            }
            if !said.isEmpty { Text(said).font(.subheadline) }
            if let away = miles(one) { Text(away).font(.footnote).foregroundColor(.secondary) }
            if (one["via"] as? String ?? "") == "invite" { Text("Came by your invite link.").font(.footnote).foregroundColor(.secondary) }
            // The buttons sit above the message box, so the keyboard never covers them.
            HStack {
                if state != "yes" {
                    Button("Approve") { hideKeyboard(); Task { await answer(rid, "approve", one) } }.buttonStyle(.borderedProminent)
                }
                if state != "no" {
                    Button(state == "yes" ? "Remove" : "Decline") { hideKeyboard(); Task { await answer(rid, "decline", one) } }.buttonStyle(.bordered)
                }
            }
            TextField("", text: Binding(get: { replies[rid] ?? (one["reply"] as? String ?? "") }, set: { replies[rid] = $0 })).labeled("Message to send with your answer (optional)")
                .textFieldStyle(.roundedBorder)
        }
        .padding(.vertical, 2)
    }

    // How far the person asking was from the camp, for the host only.
    private func miles(_ one: [String: Any]) -> String? {
        guard let lat = Double(one["lat"] as? String ?? ""), let lon = Double(one["lon"] as? String ?? ""), let camp = exact else { return nil }
        let far = CLLocation(latitude: lat, longitude: lon).distance(from: CLLocation(latitude: camp.latitude, longitude: camp.longitude)) / 1609.34
        return String(format: "Was about %.1f miles from your camp when asking.", far)
    }

    private func take(_ fresh: [String: Any]) {
        g = fresh
        loaded = true
        if b("host") {
            let key = s("key")
            if !key.isEmpty { GatherKeys.set("h", id, key) }
            spot = s("spot")
            directions = s("dir")
        }
    }

    private func reload() async {
        do { take(try await GatherAPI.view(id)) } catch {
            if !loaded { gone = true } else { fail(error) }
        }
        // The host opened the link from their email: the gathering goes up.
        if confirm, b("host"), b("pending") { await act("confirm", done: "Email confirmed. Your gathering is up.") }
    }

    // A gathering that has been removed replaces the whole page with that news, wherever the reader was on it.
    private func fail(_ error: Error) {
        if error is GatherGone {
            gone = true
            GatherKeys.set("h", id, "")
            GatherKeys.set("r", id, "")
        } else {
            note = error.localizedDescription
        }
    }

    private func send() async {
        let who = name.trimmingCharacters(in: .whitespaces)
        busy = true
        note = ""
        var body: [String: Any] = ["name": who, "note": ask.trimmingCharacters(in: .whitespaces), "i": GatherKeys.get("i", id)]
        if !sure {
            guard let at = await locator.get() else {
                note = "The host asks to see where you are before sharing the spot. Allow location for Campfire in Settings, then try again."
                busy = false
                return
            }
            body["glat"] = String(at.latitude)
            body["glon"] = String(at.longitude)
            body["email"] = mail.trimmingCharacters(in: .whitespaces).isEmpty ? SignedIn.email : mail.trimmingCharacters(in: .whitespaces)
        }
        do {
            let back = try await GatherAPI.call("gather/\(id)/ask", body) as? [String: Any] ?? [:]
            UserDefaults.standard.set(who, forKey: "gather.name")
            GatherKeys.set("r", id, back["r"] as? String ?? "")
            await reload()
        } catch {
            fail(error)
        }
        busy = false
    }

    private func leave() async {
        do {
            _ = try await GatherAPI.call("gather/\(id)/leave", ["r": GatherKeys.get("r", id)])
            GatherKeys.set("r", id, "")
            await reload()
        } catch {
            fail(error)
        }
    }

    private func act(_ action: String, _ more: [String: Any] = [:], done: String = "") async {
        do {
            take(try await GatherAPI.host(id, action, more))
            note = done
        } catch {
            fail(error)
        }
    }

    private func answer(_ rid: String, _ action: String, _ one: [String: Any]) async {
        let words = (replies[rid] ?? (one["reply"] as? String ?? "")).trimmingCharacters(in: .whitespaces)
        await act(action, ["rid": rid, "reply": words])
    }

    private func remove() async {
        do {
            _ = try await GatherAPI.host(id, "delete")
            GatherKeys.set("h", id, "")
            dismiss()
        } catch {
            fail(error)
        }
    }
}

func hideKeyboard() {
    UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
}

// A map that slides under a pin fixed at its middle. Wherever the map stops, that is the spot.
struct PinMap: UIViewRepresentable {
    @Binding var center: CLLocationCoordinate2D
    let jump: Int                      // changes when the map should move to `center` (typed numbers, or "where I am")
    let circle: Bool                   // draws the size of the circle strangers will see

    func makeUIView(context: Context) -> MKMapView {
        let map = MKMapView()
        map.delegate = context.coordinator
        map.mapType = .hybrid
        map.isRotateEnabled = false
        map.isPitchEnabled = false
        map.showsUserLocation = true
        map.setRegion(MKCoordinateRegion(center: center, latitudinalMeters: 4500, longitudinalMeters: 4500), animated: false)
        context.coordinator.jump = jump
        return map
    }

    func updateUIView(_ map: MKMapView, context: Context) {
        context.coordinator.parent = self
        if context.coordinator.jump != jump {
            context.coordinator.jump = jump
            map.setRegion(MKCoordinateRegion(center: center, latitudinalMeters: 1500, longitudinalMeters: 1500), animated: true)
        }
        context.coordinator.ring(map)
    }

    func makeCoordinator() -> Mover { Mover(self) }

    final class Mover: NSObject, MKMapViewDelegate {
        var parent: PinMap
        var jump = 0
        init(_ parent: PinMap) { self.parent = parent }

        func ring(_ map: MKMapView) {
            map.removeOverlays(map.overlays)
            if parent.circle { map.addOverlay(MKCircle(center: map.centerCoordinate, radius: 1200)) }
        }

        func mapView(_ mapView: MKMapView, regionDidChangeAnimated animated: Bool) {
            let at = mapView.centerCoordinate
            ring(mapView)
            DispatchQueue.main.async { self.parent.center = at }
        }

        func mapView(_ mapView: MKMapView, rendererFor overlay: MKOverlay) -> MKOverlayRenderer {
            guard let circle = overlay as? MKCircle else { return MKOverlayRenderer(overlay: overlay) }
            let drawn = MKCircleRenderer(circle: circle)
            drawn.fillColor = UIColor.systemTeal.withAlphaComponent(0.15)
            drawn.strokeColor = UIColor.white
            drawn.lineWidth = 2
            drawn.lineDashPattern = [6, 4]
            return drawn
        }
    }
}

// Hosting a gathering, in three short steps: what and when, where, and about you.
struct GatherPostForm: View {
    let owner: Bool
    var start = "ask"          // the kind picked on the tile that opened the form
    @Environment(\.dismiss) private var dismiss
    @State private var step = 0
    @State private var bad = ""              // the box that needs fixing
    @State private var leaving = false
    @State private var started = false
    @State private var done = false          // posted: coming back from the new gathering closes the form, so it cannot be posted twice
    // step 1
    @State private var title = ""
    @State private var when = ""
    @State private var day = Date().addingTimeInterval(86400)
    @State private var mode = "ask"
    @State private var seen = "25"
    @State private var room = ""             // the most guests; empty means no limit
    @State private var places = "3"          // how many people the invite link lets in
    // step 2
    @State private var area = ""
    @State private var onMap = true
    @State private var pin = Region.current.centre
    @State private var jump = 0
    @State private var lat = ""
    @State private var lon = ""
    @State private var spot = ""
    @State private var directions = ""
    // step 3
    @State private var name = UserDefaults.standard.string(forKey: "gather.name") ?? ""
    @State private var email = ""
    @State private var text = ""
    @State private var pick: PhotosPickerItem?
    @State private var typing = false
    @State private var photo: Data?
    @State private var note = ""
    @State private var texting = false
    @State private var busy = false
    @State private var posted: String?
    @ObservedObject private var account = TrackAccount.shared
    var onPosted: (String) -> Void = { _ in }      // called once the gathering is up and this form has closed
    @State private var locator = WhereAmI()

    private let kinds = [("open", "megaphone.fill", "Open", "Everyone welcome"),
                         ("ask", "hand.raised.fill", "Ask first", "You approve"),
                         ("invite", "envelope.fill", "Invite", "Your link only")]

    // One short page per question, so nothing needs scrolling. The map page and the directions page come and go
    // with the choices made before them.
    private var pages: [String] {
        ["what", "who", "where"] + (onMap ? ["map"] : []) + (mode != "open" ? ["find"] : []) + ["you", "extras", "post"]
    }
    private var page: String { pages[min(step, pages.count - 1)] }
    private var heading: String {
        switch page {
        case "what": return "What and when"
        case "who": return "Who can come"
        case "where": return "Where"
        case "map": return "Mark the spot"
        case "find": return "Finding your camp"
        case "you": return "About you"
        case "extras": return "Details and photo"
        default: return "Ready to post"
        }
    }

    var body: some View {
        VStack(spacing: 0) {
            VStack(alignment: .leading, spacing: 8) {
                HStack(spacing: 4) {
                    ForEach(0..<pages.count, id: \.self) { index in
                        Capsule().fill(index <= step ? Theme.primary : Color(.systemGray4)).frame(height: 6)
                    }
                }
                HStack {
                    Text(heading).font(.title2.weight(.heavy))
                    Spacer()
                    Text("\(step + 1) of \(pages.count)").font(.subheadline).foregroundColor(.secondary)
                }
            }
            .padding(.horizontal, 16).padding(.top, 10).padding(.bottom, 8)

            if page == "map" {
                mapPage.padding(.horizontal, 16)
            } else {
                // A new page always opens at its top.
                ScrollView {
                    VStack(alignment: .leading, spacing: 14) { content }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.horizontal, 16).padding(.top, 4).padding(.bottom, 8)
                }
                .id(page)
                .scrollDismissesKeyboard(.interactively)
            }
            Spacer(minLength: 0)

            // A problem with one box shows in red under that box. Anything else is said here, above the button.
            if !note.isEmpty && bad.isEmpty {
                Label(note, systemImage: "exclamationmark.circle.fill").font(.subheadline).foregroundColor(.red)
                    .frame(maxWidth: .infinity, alignment: .leading).padding(.horizontal, 16).padding(.top, 8)
            }

            // While the keyboard is up the button steps aside, so it never sits on top of the box being typed in.
            // Done on the keyboard brings it back.
            if !typing {
                Button {
                    Task { await forward() }
                } label: {
                    Text(busy ? "Posting…" : page == "post" ? "Post the gathering" : "Next")
                        .font(.headline).frame(maxWidth: .infinity).padding(.vertical, 8)
                }
                .buttonStyle(.borderedProminent).tint(Theme.primary).disabled(busy || done)
                .padding(.horizontal, 16).padding(.vertical, 10)
            }
        }
        .onReceive(NotificationCenter.default.publisher(for: UIResponder.keyboardWillShowNotification)) { _ in typing = true }
        .onReceive(NotificationCenter.default.publisher(for: UIResponder.keyboardWillHideNotification)) { _ in typing = false }
        .background(Color(.systemGroupedBackground))
        .navigationTitle("Host a gathering")
        .navigationBarTitleDisplayMode(.inline)
        .navigationBarBackButtonHidden(step > 0)
        .toolbar {
            ToolbarItem(placement: .navigationBarLeading) {
                if step > 0 { Button { note = ""; bad = ""; step -= 1 } label: { Label("Back", systemImage: "chevron.left").labelStyle(.titleAndIcon) } }
            }
            // Cancel is on every page. Once something is typed it asks first, so a slip does not lose the work.
            ToolbarItem(placement: .navigationBarTrailing) {
                Button("Cancel") { if title.isEmpty && when.isEmpty && area.isEmpty { dismiss() } else { leaving = true } }
            }
            ToolbarItemGroup(placement: .keyboard) { Spacer(); Button("Done") { if page == "map" { typed(quiet: true) }; hideKeyboard() } }
        }
        .confirmationDialog("Stop and throw away this gathering?", isPresented: $leaving, titleVisibility: .visible) {
            Button("Throw it away", role: .destructive) { dismiss() }
            Button("Keep going", role: .cancel) {}
        }
        // Someone signed in for their tracks has their email filled in already.
        .onAppear { if email.isEmpty { email = UserDefaults.standard.string(forKey: "gather.email") ?? UserDefaults.standard.string(forKey: "trackAcctEmail") ?? "" } }

        .onAppear { if !started { mode = start; onMap = start != "open"; started = true } }
        .onChange(of: pick) { item in
            Task { @MainActor in
                guard let item else { return }
                var raw: Data?
                do { raw = try await item.loadTransferable(type: Data.self) } catch { note = "That photo could not be read: " + error.localizedDescription }
                guard let raw, let image = UIImage(data: raw) else {
                    if note.isEmpty { note = "That photo could not be read. Try another one." }
                    return
                }
                note = ""
                // Shrunk to a size that uploads quickly on a weak signal.
                let scale = min(1, 1600 / max(image.size.width, image.size.height))
                let size = CGSize(width: image.size.width * scale, height: image.size.height * scale)
                let small = UIGraphicsImageRenderer(size: size).image { _ in image.draw(in: CGRect(origin: .zero, size: size)) }
                photo = small.jpegData(compressionQuality: 0.8)
            }
        }
    }

    // A box to type in: its name above it, an example under it, and a red outline with the reason when it needs fixing.
    private func entry(_ label: String, _ key: String, _ value: Binding<String>, hint: String, lines: Bool = false) -> some View {
        VStack(alignment: .leading, spacing: 5) {
            Text(label).font(.subheadline.weight(.semibold)).foregroundColor(bad == key ? .red : .primary)
            Group {
                if lines { TextField("", text: value, axis: .vertical).lineLimit(2...4) } else { TextField("", text: value) }
            }
            .padding(.horizontal, 12).padding(.vertical, 11)
            .background(Color(.secondarySystemGroupedBackground))
            .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 10, style: .continuous).stroke(bad == key ? Color.red : Color(.systemGray4), lineWidth: bad == key ? 2 : 1))
            .accessibilityLabel(label)
            if bad == key {
                Label(note, systemImage: "exclamationmark.circle.fill").font(.footnote).foregroundColor(.red)
            } else if !hint.isEmpty {
                Text(hint).font(.footnote).foregroundColor(.secondary)
            }
        }
    }

    // A choice from a short list: its name on the left, the pick on the right.
    private func choice<Options: View>(_ label: String, _ selection: Binding<String>, @ViewBuilder options: () -> Options) -> some View {
        VStack(alignment: .leading, spacing: 5) {
            Text(label).font(.subheadline.weight(.semibold))
            Picker(label, selection: selection, content: options).pickerStyle(.menu).tint(Theme.primary)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.vertical, 3)
                .background(Color(.secondarySystemGroupedBackground))
                .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                .overlay(RoundedRectangle(cornerRadius: 10, style: .continuous).stroke(Color(.systemGray4), lineWidth: 1))
        }
    }

    private func small(_ words: String) -> some View { Text(words).font(.footnote).foregroundColor(.secondary) }

    @ViewBuilder private var content: some View {
        switch page {
        case "what":
            entry("What is it", "title", $title, hint: "Like: Saturday bonfire and potluck")
            entry("When", "when", $when, hint: "In your own words, like: Sat 5 PM till late")
            HStack {
                DatePicker("Day it happens", selection: $day, in: Date()..., displayedComponents: .date).font(.subheadline.weight(.semibold))
            }
            .padding(.horizontal, 12).padding(.vertical, 6)
            .background(Color(.secondarySystemGroupedBackground)).clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
        case "who":
        HStack(spacing: 8) {
            ForEach(0..<kinds.count, id: \.self) { index in
                let kind = kinds[index]
                Button {
                    mode = kind.0
                    onMap = kind.0 != "open"
                } label: {
                    VStack(spacing: 6) {
                        Image(systemName: kind.1).font(.system(size: 20, weight: .semibold)).foregroundColor(.white)
                            .frame(width: 46, height: 46).background(Theme.primary).clipShape(Circle())
                        Text(kind.2).font(.subheadline.weight(.bold)).foregroundColor(.primary)
                        Text(kind.3).font(.caption2).foregroundColor(.secondary)
                    }
                    .frame(maxWidth: .infinity).padding(.vertical, 10)
                    .background(mode == kind.0 ? Theme.soft : Color(.systemBackground))
                    .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous).stroke(mode == kind.0 ? Theme.primary : Color(.systemGray4), lineWidth: mode == kind.0 ? 2 : 1))
                    .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                }
                .buttonStyle(.borderless)
                .accessibilityLabel(kind.2 + ", " + kind.3)
                .accessibilityAddTraits(mode == kind.0 ? .isSelected : [])
            }
        }
            small(mode == "open" ? "Open: the place shows to everyone, like a notice. Best at a public landmark, not your own camp."
                  : mode == "ask" ? "Ask first: the camp spot stays hidden. People ask, and you choose who gets it."
                  : "Invite: it is on no list. Only the people you send your link to can come.")
            if mode == "ask" {
                choice("Room for", $room) {
                    Text("No limit").tag("")
                    ForEach(["5", "10", "20", "50"], id: \.self) { Text("\($0) guests").tag($0) }
                }
                choice("Who can find it", $seen) {
                    ForEach(["25", "10", "5", "3", "1"], id: \.self) { Text("Campers within \($0) \($0 == "1" ? "mile" : "miles")").tag($0) }
                    Text("Only people with my link").tag("")
                }
            }
            if mode == "invite" {
                choice("Your link lets in", $places) {
                    ForEach(["3", "5", "10", "20"], id: \.self) { Text("\($0) people").tag($0) }
                }
                small("After posting you can text the link or share it on Facebook.")
            }
        case "where":
            entry(mode == "open" ? "Where is it" : "General area", "area", $area,
                  hint: mode == "open" ? "Like: La Posa South, by the entrance kiosk. Everyone can see this."
                                       : "Like: Dome Rock area, north side. Everyone sees this, and nothing more exact.")
            Toggle("Mark the spot on a map", isOn: $onMap).font(.subheadline.weight(.semibold)).tint(Theme.primary)
                .padding(.horizontal, 12).padding(.vertical, 8)
                .background(Color(.secondarySystemGroupedBackground)).clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
            small(onMap ? (mode == "open" ? "Next you place a pin that everyone sees." : "Next you place a pin. Only people you let in see it.")
                  : (mode == "open" ? "No pin: people go by the words above." : "No pin: next you add directions. Campers nearby will not find it in the list; only your link works."))
        case "find":
            entry("How to spot the camp", "spot", $spot, hint: "Like: white van, orange flag")
            entry("Directions to the camp", "directions", $directions, hint: "Only people you approve or invite see these.", lines: true)
        case "you":
            entry("Host name", "name", $name, hint: "Shown on the gathering. A first name is enough.")
            AccountBox(why: "You get a note each time someone asks to come.", bad: bad == "email" && !account.signedIn)
            if bad == "email" && !account.signedIn { Label(note, systemImage: "exclamationmark.circle.fill").font(.footnote).foregroundColor(.red) }
        case "extras":
            entry("Details (optional)", "text", $text, hint: "Like: bring a chair and a dish to share", lines: true)
            Text("Photo (optional)").font(.subheadline.weight(.semibold))
            PhotosPicker(selection: $pick, matching: .images) {
                HStack(spacing: 12) {
                    if let photo, let shown = UIImage(data: photo) {
                        Image(uiImage: shown).resizable().scaledToFill().frame(width: 56, height: 56).clipShape(RoundedRectangle(cornerRadius: 10))
                    } else {
                        Image(systemName: "photo.badge.plus").font(.title2).frame(width: 56, height: 56).background(Theme.soft).clipShape(RoundedRectangle(cornerRadius: 10))
                    }
                    Text(photo == nil ? "Add a photo" : "Photo added. Tap to change.")
                    Spacer()
                }
                .padding(10).background(Color(.secondarySystemGroupedBackground)).clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
            }
            if photo != nil { Button("Remove the photo", role: .destructive) { pick = nil; photo = nil }.font(.footnote) }
            small("A photo of the spot or a past gathering helps people say yes. It shows after a quick check.")
        default:
            VStack(alignment: .leading, spacing: 4) {
                Text(title.isEmpty ? "Your gathering" : title).font(.headline)
                Text([when, area].filter { !$0.isEmpty }.joined(separator: " · ")).font(.subheadline)
                Text(summary).font(.footnote.weight(.semibold)).foregroundColor(Theme.primary)
            }
            .frame(maxWidth: .infinity, alignment: .leading).padding(12)
            .background(Color(.secondarySystemGroupedBackground)).clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
            Text("Staying safe: you are inviting people you may not know. Approve only people you are comfortable with, have a friend there, and decline anyone you are unsure about. On BLM land, large organized group events need a permit and campfire rules change with conditions. Check posted signs or call the BLM Yuma Field Office, 928-317-3200.")
                .font(.footnote).foregroundColor(.secondary)
            if let terms = URL(string: Site.base.absoluteString + "/terms") {
                Link("By posting you agree to the terms of use", destination: terms).font(.footnote)
            }
        }
    }

    // The map fills its page. Slide it under the pin, or type the two numbers.
    private var mapPage: some View {
        VStack(alignment: .leading, spacing: 8) {
            small(mode == "open" ? "Slide the map until the pin sits on the place. Everyone sees this pin."
                  : "Slide the map until the pin sits on your camp. Others see only a circle this size, never the pin.")
            ZStack {
                PinMap(center: $pin, jump: jump, circle: mode != "open")
                Image(systemName: "mappin").font(.system(size: 38, weight: .bold)).foregroundColor(.red)
                    .shadow(color: .white, radius: 2).offset(y: -18).allowsHitTesting(false).accessibilityHidden(true)
                VStack {
                    Spacer()
                    HStack {
                        Spacer()
                        Button { Task { await here() } } label: {
                            Image(systemName: "location.fill").font(.system(size: 18, weight: .semibold)).foregroundColor(Theme.primary)
                                .frame(width: 46, height: 46).background(Color(.systemBackground)).clipShape(Circle()).shadow(radius: 3)
                        }
                        .accessibilityLabel("Center on where I am now").padding(10)
                    }
                }
            }
            .frame(minHeight: 160, maxHeight: .infinity)
            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
            HStack(spacing: 10) {
                number("Latitude", $lat)
                number("Longitude", $lon)
            }
        }
        .onChange(of: pin.latitude) { _ in fromMap() }
        .onChange(of: pin.longitude) { _ in fromMap() }
        .onAppear { if lat.isEmpty && lon.isEmpty { fromMap(); Task { if let at = await locator.get() { pin = at; jump += 1 } } } }   // starts where you are, when the phone will say
    }

    private func number(_ label: String, _ value: Binding<String>) -> some View {
        VStack(alignment: .leading, spacing: 3) {
            Text(label).font(.caption.weight(.semibold)).foregroundColor(.secondary)
            TextField("", text: value).keyboardType(.numbersAndPunctuation).onSubmit { typed() }
                .padding(.horizontal, 10).padding(.vertical, 8)
                .background(Color(.secondarySystemGroupedBackground)).clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                .overlay(RoundedRectangle(cornerRadius: 10, style: .continuous).stroke(Color(.systemGray4), lineWidth: 1))
                .accessibilityLabel(label)
        }
    }

    private var summary: String {
        switch mode {
        case "open": return "Open to everyone" + (onMap ? " · pin shown to all" : "")
        case "invite": return "Invite only · your link lets in \(places) people"
        default:
            var line = "Ask first"
            if !room.isEmpty { line += " · room for \(room)" }
            line += seen.isEmpty || !onMap ? " · found by your link only" : " · campers within \(seen) \(seen == "1" ? "mile" : "miles") can find it"
            return line
        }
    }

    // The map moved: the two numbers follow it.
    private func fromMap() {
        lat = String(format: "%.5f", pin.latitude)
        lon = String(format: "%.5f", pin.longitude)
    }

    // Numbers typed by hand: the map goes there.
    // Also run when the keyboard is put away and before moving on, so typed numbers count without pressing Return.
    @discardableResult private func typed(quiet: Bool = false) -> Bool {
        guard let a = Double(lat.trimmingCharacters(in: .whitespaces)), let b = Double(lon.trimmingCharacters(in: .whitespaces)), abs(a) <= 90, abs(b) <= 180 else {
            if !quiet { note = "Those two numbers do not look like a place. Try 33.6645 and -114.2300." }
            return false
        }
        note = ""
        // Numbers that already match the pin came from the map: nothing to move.
        if abs(a - pin.latitude) < 0.000006 && abs(b - pin.longitude) < 0.000006 { return true }
        pin = CLLocationCoordinate2D(latitude: a, longitude: b)
        jump += 1
        return true
    }

    private func here() async {
        note = ""
        guard let at = await locator.get() else {
            note = "Your phone did not share its location. Slide the map to the spot, or allow location for Campfire in Settings."
            return
        }
        pin = at
        jump += 1
    }

    // Next, or Post on the last page. Each page checks its own boxes, and the box that needs fixing turns red.
    private func forward() async {
        hideKeyboard()
        note = ""
        bad = ""
        let trimmed: (String) -> String = { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
        func stop(_ key: String, _ words: String) { bad = key; note = words }
        switch page {
        case "what":
            if trimmed(title).count < 3 { stop("title", "Say what it is, in a few words."); return }
            if trimmed(when).count < 2 { stop("when", "Say when: a day and a time."); return }
        case "where":
            if trimmed(area).count < 2 { stop("area", mode == "open" ? "Say where it is, the way you would on a notice board." : "Name the general area, like Dome Rock, north side."); return }
        case "map":
            if lat.isEmpty && lon.isEmpty { fromMap() } else if !typed() { return }
        case "find":
            if !onMap && trimmed(directions).count < 5 && trimmed(spot).count < 5 { stop("directions", "With no pin on the map, add directions so the people you let in can find you."); return }
        case "you":
            if trimmed(name).isEmpty { stop("name", "Add the host name. It is shown on the gathering."); return }
            email = account.signedIn ? account.email : ""
            if !owner && !account.signedIn { stop("email", "Sign in with your email first: enter it, then the code we send. ") ; return }
        case "post":
            await post()
            return
        default: break
        }
        step += 1
    }

    private func post() async {
        busy = true
        let stamp = DateFormatter()
        stamp.calendar = Calendar(identifier: .gregorian)
        stamp.locale = Locale(identifier: "en_US_POSIX")
        stamp.dateFormat = "yyyy-MM-dd"
        let open = mode == "open"
        var body: [String: Any] = [
            "mode": mode, "title": title, "when": when, "day": stamp.string(from: day), "area": area,
            "lat": onMap ? String(format: "%.5f", pin.latitude) : "", "lon": onMap ? String(format: "%.5f", pin.longitude) : "",
            "spot": open ? "" : spot, "dir": open ? "" : directions,
            "text": text, "name": name, "email": email, "open": open, "cr": "1200",
            "pub": open || (mode == "ask" && !seen.isEmpty && onMap), "seen": seen.isEmpty ? "25" : seen,
            "max": mode == "ask" ? room : "", "invMax": mode == "invite" ? places : "3"
        ]
        do {
            if let photo { body["photo"] = try await Site.upload(photo: photo) }
            let back = try await GatherAPI.call("gather", body) as? [String: Any] ?? [:]
            UserDefaults.standard.set(name.trimmingCharacters(in: .whitespaces), forKey: "gather.name")
            if let id = back["id"] as? String {
                // The key makes this phone the host. A camper's gathering still waits for the emailed link to be opened.
                GatherKeys.set("h", id, back["key"] as? String ?? "")
                UserDefaults.standard.set(email.trimmingCharacters(in: .whitespaces), forKey: "gather.email")
                done = true
                posted = id
                busy = false
                // Close the form; the list behind it then opens the new gathering.
                dismiss()
                onPosted(id)
                return
            }
        } catch {
            note = error.localizedDescription
        }
        busy = false
    }
}


// The phone's own message sheet, shown over the app with the words filled in.
struct TextSheet: UIViewControllerRepresentable {
    let words: String
    @Environment(\.dismiss) private var dismiss

    func makeCoordinator() -> Coordinator { Coordinator(self) }
    func makeUIViewController(context: Context) -> MFMessageComposeViewController {
        let sheet = MFMessageComposeViewController()
        sheet.body = words
        sheet.messageComposeDelegate = context.coordinator
        return sheet
    }
    func updateUIViewController(_ sheet: MFMessageComposeViewController, context: Context) {}

    final class Coordinator: NSObject, MFMessageComposeViewControllerDelegate {
        let parent: TextSheet
        init(_ parent: TextSheet) { self.parent = parent }
        func messageComposeViewController(_ controller: MFMessageComposeViewController, didFinishWith result: MessageComposeResult) { parent.dismiss() }
    }
}
