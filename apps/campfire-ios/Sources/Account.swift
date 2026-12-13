import SwiftUI

// One sign-in for the whole app. It is the same account the Off-Road Tracker uses: an email address and a 6-digit code,
// no password. Wherever a form needs an email, this box takes its place, so signing in once covers everything.
struct AccountBox: View {
    var why = ""                     // what the email is used for on this form, in a few words
    var bad = false                  // the form was sent without signing in: outline the box
    @ObservedObject private var account = TrackAccount.shared
    @State private var address = ""
    @State private var code = ""
    @State private var waiting = false
    @State private var wrong = ""

    private func useCode() {
        let typed = code.trimmingCharacters(in: .whitespaces)
        Task {
            wrong = await account.confirm(address, code: typed) ?? ""
            if account.signedIn { waiting = false; code = "" }
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            if account.signedIn {
                HStack(spacing: 8) {
                    Image(systemName: "person.crop.circle.badge.checkmark").foregroundColor(Theme.primary)
                    VStack(alignment: .leading, spacing: 1) {
                        Text("Signed in").font(.caption).foregroundColor(.secondary)
                        Text(account.email).font(.subheadline.weight(.semibold)).lineLimit(1).minimumScaleFactor(0.7)
                    }
                    Spacer()
                    Button("Sign out") { Task { await account.signOut() } }.font(.caption).buttonStyle(.borderless)
                }
            } else if waiting {
                Text("6-digit code from the email").font(.subheadline.weight(.semibold))
                TextField("", text: $code).keyboardType(.numberPad).textContentType(.oneTimeCode).textFieldStyle(.roundedBorder)
                    .accessibilityLabel("6-digit code from the email")
                    .onChange(of: code) { typed in
                        if typed.trimmingCharacters(in: .whitespaces).count == 6 && !account.busy { useCode() }
                    }
                Text("We sent it to \(address). Check spam if it is not there in a minute.").font(.caption).foregroundColor(.secondary)
                Button(account.busy ? "Signing in…" : "Sign in") { useCode() }.buttonStyle(WideButton()).disabled(code.count < 6 || account.busy)
                Button("Use a different email") { waiting = false; wrong = "" }.buttonStyle(WideButton(strong: false))
            } else {
                Text("Your email").font(.subheadline.weight(.semibold)).foregroundColor(bad ? .red : .primary)
                TextField("", text: $address).keyboardType(.emailAddress).textInputAutocapitalization(.never).autocorrectionDisabled()
                    .textFieldStyle(.roundedBorder).accessibilityLabel("Your email")
                    .overlay(RoundedRectangle(cornerRadius: 6).stroke(bad ? Color.red : Color.clear, lineWidth: 1.5))
                Text("Never shown. " + why + (why.isEmpty ? "" : " ") + "We email a 6-digit code to sign you in, once, for the whole app. No password.")
                    .font(.caption).foregroundColor(.secondary)
                Button(account.busy ? "Sending…" : "Email me a sign-in code") {
                    Task {
                        address = address.trimmingCharacters(in: .whitespaces)
                        wrong = await account.sendCode(to: address) ?? ""
                        if wrong.isEmpty { waiting = true }
                    }
                }.buttonStyle(WideButton()).disabled(!address.contains("@") || account.busy)
            }
            if !wrong.isEmpty { Text(wrong).font(.footnote).foregroundColor(.red) }
        }
        .onAppear {
            if address.isEmpty {
                let d = UserDefaults.standard
                address = [account.email, d.string(forKey: "gather.email") ?? "", d.string(forKey: "email") ?? "", d.string(forKey: "askEmail") ?? ""].first { !$0.isEmpty } ?? ""
            }
        }
    }
}

// One of the signed-in person's own ads or services, with the private token that lets it be changed.
struct MyAd: Identifiable {
    let id: String
    let token: String
    var data: [String: Any]
    var title: String { data["title"] as? String ?? "" }
    var isService: Bool { (data["cat"] as? String) == "services" }
    var state: String {
        if data["pending"] as? Bool == true { return "Not up yet" }
        if data["sold"] as? Bool == true { return isService ? "Paused" : "Marked sold" }
        if !((data["flag"] as? String) ?? "").isEmpty { return "Hidden while it is checked" }
        // days are counted in Arizona time, as the site counts them
        let f = DateFormatter(); f.calendar = Calendar(identifier: .gregorian); f.locale = Locale(identifier: "en_US_POSIX"); f.dateFormat = "yyyy-MM-dd"; f.timeZone = TimeZone(identifier: "America/Phoenix")
        let today = f.string(from: Date())
        if (data["run"] as? String) == "dates" {
            if let from = data["from"] as? String, from > today { return "Starts " + from }
            if let to = data["to"] as? String, to < today { return "Ended " + to }
        }
        return "Showing"
    }
}

extension Site {
    private static func signed(_ url: URL, _ method: String = "GET") -> URLRequest {
        var req = URLRequest(url: url)
        req.httpMethod = method
        let key = UserDefaults.standard.string(forKey: "trackAcctKey") ?? ""
        if !key.isEmpty { req.setValue(key, forHTTPHeaderField: "X-Track-Key") }
        return req
    }

    // Everything posted in this town with the signed-in email: ads and services, gatherings hosted, and the keys to questions.
    static func mine() async -> (ads: [MyAd], gather: [(id: String, key: String)], questions: [String: String])? {
        let url = base.appendingPathComponent("api").appendingPathComponent("account").appendingPathComponent("mine")
        guard let (data, response) = try? await URLSession.shared.data(for: signed(url)), (response as? HTTPURLResponse)?.statusCode == 200,
              let said = (try? JSONSerialization.jsonObject(with: data)) as? [String: Any] else { return nil }
        let ads = ((said["ads"] as? [[String: Any]]) ?? []).compactMap { row -> MyAd? in
            guard let id = row["id"] as? String, let token = row["token"] as? String, let d = row["data"] as? [String: Any] else { return nil }
            return MyAd(id: id, token: token, data: d)
        }
        let gather = ((said["gather"] as? [[String: Any]]) ?? []).compactMap { row -> (id: String, key: String)? in
            guard let id = row["id"] as? String, let key = row["key"] as? String, !key.isEmpty else { return nil }
            return (id, key)
        }
        return (ads, gather, (said["questions"] as? [String: String]) ?? [:])
    }

    // Change one of your own ads: "sold", "unsold", "delete", "confirm", or "update" with the new fields.
    static func manage(_ ad: MyAd, _ action: String, fields: [String: Any] = [:]) async throws {
        var body = fields
        body["token"] = ad.token
        body["action"] = action
        _ = try await send(["ads", ad.id, "manage"], body, "That did not save. Check your signal and try again.")
    }
}

// My ads and services: change, pause or delete what you posted, from any phone you are signed in on.
struct MyListingsView: View {
    @ObservedObject private var account = TrackAccount.shared
    @State private var ads: [MyAd] = []
    @State private var loaded = false
    @State private var note = ""
    @State private var editing: MyAd?
    @State private var deleting: MyAd?
    @State private var postingService = false

    private func load() async {
        guard account.signedIn else { ads = []; loaded = true; return }
        if let all = await Site.mine() { ads = all.ads; note = "" } else { note = "Your list did not load. Check your signal and pull down to try again." }
        loaded = true
    }

    private func act(_ ad: MyAd, _ action: String) {
        Task {
            do { try await Site.manage(ad, action); await load() }
            catch { note = error.localizedDescription }
        }
    }

    var body: some View {
        List {
            if !account.signedIn {
                Section { AccountBox(why: "Sign in to see and change what you posted.") }
            } else {
                Section { AccountBox() }
                if !note.isEmpty { Section { Text(note).foregroundColor(.red) } }
                if loaded && ads.isEmpty {
                    Section { Text("Nothing posted in \(Region.current.name) with this email yet.").foregroundColor(.secondary) }
                } else if !loaded {
                    Section { ProgressView().frame(maxWidth: .infinity) }
                }
                ForEach(ads) { ad in
                    Section {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(ad.title).font(.headline)
                            Text([ad.isService ? "Service" : Site.catName(ad.data["cat"] as? String ?? ""), ad.data["price"] as? String ?? "", ad.state].filter { !$0.isEmpty }.joined(separator: " · "))
                                .font(.caption).foregroundColor(.secondary)
                        }
                        Button { editing = ad } label: { Label("Change it", systemImage: "pencil") }.buttonStyle(WideButton())
                        if ad.data["pending"] as? Bool == true {
                            Button { act(ad, "confirm") } label: { Label("Put it up now", systemImage: "checkmark.circle") }.buttonStyle(WideButton(strong: false))
                        } else if ad.data["sold"] as? Bool == true {
                            Button { act(ad, "unsold") } label: { Label(ad.isService ? "Show it again" : "Not sold: show it again", systemImage: "arrow.uturn.left") }.buttonStyle(WideButton(strong: false))
                        } else {
                            Button { act(ad, "sold") } label: { Label(ad.isService ? "Pause it" : "Mark it sold", systemImage: ad.isService ? "pause.circle" : "tag") }.buttonStyle(WideButton(strong: false))
                        }
                        Button { deleting = ad } label: { Label("Delete it", systemImage: "trash") }.buttonStyle(WideButton(strong: false, danger: true))
                    }
                }
                Section {
                    Button { postingService = true } label: { Label("Post a service", systemImage: "plus.circle.fill") }.buttonStyle(WideButton(strong: false))
                }
            }
        }
        .navigationTitle("My ads and services")
        .navigationBarTitleDisplayMode(.inline)
        .refreshable { await load() }
        .task(id: account.key) { await load() }
        .sheet(item: $editing, onDismiss: { Task { await load() } }) { EditMyAd(ad: $0) }
        .sheet(isPresented: $postingService, onDismiss: { Task { await load() } }) { PostAdView(service: true) }
        .confirmationDialog("Delete \"\(deleting?.title ?? "")\" and its photos? This cannot be undone.", isPresented: Binding(get: { deleting != nil }, set: { if !$0 { deleting = nil } }), titleVisibility: .visible) {
            Button("Delete it", role: .destructive) { if let ad = deleting { act(ad, "delete") }; deleting = nil }
            Button("Keep it", role: .cancel) { deleting = nil }
        }
    }
}

// Change the words on one of your own ads or services.
struct EditMyAd: View {
    let ad: MyAd
    @Environment(\.dismiss) private var dismiss
    @State private var title = ""
    @State private var price = ""
    @State private var details = ""
    @State private var phone = ""
    @State private var kind = ""
    @State private var saving = false
    @State private var problem = ""
    @State private var deleting = false
    @State private var paused = false

    // Pausing and showing again keep this screen open, so one can undo the other; deleting closes it.
    private func act(_ action: String) {
        Task {
            do {
                try await Site.manage(ad, action)
                if action == "sold" { paused = true } else if action == "unsold" { paused = false } else { dismiss() }
            }
            catch { problem = error.localizedDescription }
        }
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField("", text: $title).textFieldStyle(.roundedBorder).labeled(ad.isService ? "What you offer" : "Title")
                    TextField("", text: $price).textFieldStyle(.roundedBorder).labeled("Price", hint: ad.isService ? "Like: $20 a fill, or ask" : "Like: $80, free, or trade")
                    if ad.isService {
                        Picker("Kind of service", selection: $kind) {
                            ForEach(ServiceKinds.all, id: \.0) { Text($0.1).tag($0.0) }
                        }
                        TextField("", text: $phone).textFieldStyle(.roundedBorder).labeled("Phone to show (optional)").keyboardType(.phonePad)
                    }
                }
                Section("Details") { TextEditor(text: $details).frame(minHeight: 110).overlay(RoundedRectangle(cornerRadius: 8).stroke(Color(.systemGray4))) }
                if !problem.isEmpty { Section { Text(problem).foregroundColor(.red) } }
                Section {
                    Button(saving ? "Saving…" : "Save changes") { save() }.buttonStyle(WideButton()).disabled(saving)
                    Button("Cancel") { dismiss() }.buttonStyle(WideButton(strong: false))
                }
                Section {
                    if paused {
                        Text(ad.isService ? "Paused: campers cannot see it." : "Marked sold.").font(.footnote).foregroundColor(.secondary)
                        Button { act("unsold") } label: { Label(ad.isService ? "Show it again" : "Not sold: show it again", systemImage: "arrow.uturn.left") }.buttonStyle(WideButton(strong: false))
                    } else {
                        Button { act("sold") } label: { Label(ad.isService ? "Pause it" : "Mark it sold", systemImage: ad.isService ? "pause.circle" : "tag") }.buttonStyle(WideButton(strong: false))
                    }
                    Button { deleting = true } label: { Label("Delete it", systemImage: "trash") }.buttonStyle(WideButton(strong: false, danger: true))
                }
            }
            .confirmationDialog("Delete \"\(ad.title)\" and its photos? This cannot be undone.", isPresented: $deleting, titleVisibility: .visible) {
                Button("Delete it", role: .destructive) { act("delete") }
                Button("Keep it", role: .cancel) {}
            }
            .navigationTitle("Change it")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItemGroup(placement: .keyboard) { Spacer(); Button("Done") { UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil) } } }
        }
        .onAppear {
            title = ad.title
            paused = ad.data["sold"] as? Bool == true
            price = ad.data["price"] as? String ?? ""
            details = ad.data["text"] as? String ?? ""
            phone = ad.data["phone"] as? String ?? ""
            kind = (ad.data["kind"] as? String).flatMap { $0.isEmpty ? nil : $0 } ?? "other"
        }
    }

    private func save() {
        saving = true
        problem = ""
        var fields: [String: Any] = [
            "title": title.trimmingCharacters(in: .whitespaces), "price": price.trimmingCharacters(in: .whitespaces),
            "text": details.trimmingCharacters(in: .whitespacesAndNewlines), "phone": phone, "kind": kind
        ]
        // everything else goes back as it was
        for name in ["area", "cat", "run", "from", "to", "amount"] { if let was = ad.data[name], !(was is NSNull) { fields[name] = was } }
        Task {
            do { try await Site.manage(ad, "update", fields: fields); dismiss() }
            catch { problem = error.localizedDescription }
            saving = false
        }
    }
}

enum ServiceKinds {
    static let all: [(String, String)] = [("delivery", "Delivery"), ("repairs", "Repairs"), ("rides", "Rides"), ("pets", "Pet care"), ("other", "Other")]
}

// The signed-in email, for code that is not on the screen. Empty when signed out.
enum SignedIn {
    static var email: String {
        let d = UserDefaults.standard
        return (d.string(forKey: "trackAcctKey") ?? "").isEmpty ? "" : (d.string(forKey: "trackAcctEmail") ?? "")
    }
}

// Your account, one tap from the top of the Guide: sign in or out, your services, and deleting the account.
struct AccountSheet: View {
    @Environment(\.dismiss) private var dismiss
    @ObservedObject private var account = TrackAccount.shared
    @State private var asking = false
    @State private var wrong = ""

    var body: some View {
        NavigationStack {
            List {
                Section {
                    AccountBox(why: "One sign-in covers your tracks, services, gatherings and questions.")
                } footer: {
                    if !account.signedIn { Text("Everything can be read with no account. Sign in to post a gathering or a service, and to keep your tracks safe.") }
                }
                if account.signedIn {
                    Section {
                        NavigationLink { MyListingsView() } label: { Label("My ads and services", systemImage: "tag") }
                    }
                    Section {
                        Button { asking = true } label: { Label("Delete my account", systemImage: "trash") }.buttonStyle(WideButton(strong: false, danger: true))
                        if !wrong.isEmpty { Text(wrong).font(.footnote).foregroundColor(.red) }
                    } footer: {
                        Text("Removes the account and its saved tracks and photos from our server. Tracks on this phone stay.")
                    }
                }
            }
            .navigationTitle("Your account")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .navigationBarTrailing) { Button { dismiss() } label: { Image(systemName: "xmark.circle.fill").font(.title2).foregroundStyle(.secondary) }.accessibilityLabel("Close") } }
            .confirmationDialog("Delete your account and everything saved in it? This cannot be undone.", isPresented: $asking, titleVisibility: .visible) {
                Button("Delete my account", role: .destructive) { Task { wrong = await account.deleteAccount() ?? "" } }
                Button("Keep it", role: .cancel) {}
            }
        }
    }
}
