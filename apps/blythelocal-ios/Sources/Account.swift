import SwiftUI
import Security

// Who is signed in. The key from the website is kept in the phone's keychain, so one sign-in lasts.
@MainActor
final class Account: ObservableObject {
    @Published var key: String = Demo.on ? "demo" : Keychain.read("memberKey")
    @Published var email: String = UserDefaults.standard.string(forKey: "email") ?? ""
    @Published var inbox: [Conversation] = []
    @Published var mine: [OwnListing] = []      // the listings this person posted, so the app can offer to edit them
    var signedIn: Bool { !key.isEmpty }
    var unread: Int { inbox.reduce(0) { $0 + $1.unread } }

    // One chat per person, newest first.
    var chats: [ChatPerson] { ChatPerson.group(inbox) }

    // Only the messages, for keeping the list up to date while it is showing.
    func refreshChats() async {
        if !key.isEmpty, let rows = try? await Site.inbox(key) { inbox = rows }
    }

    // Newer copies of some conversations, from the chat that is open. They have just been read.
    func take(_ fresh: [Conversation]) {
        for var c in fresh {
            c.unread = 0
            if let k = inbox.firstIndex(where: { $0.id == c.id }) { if inbox[k] != c { inbox[k] = c } } else { inbox.append(c) }
        }
    }

    // Shows a reaction right away, before the site has it.
    func react(_ m: Message, _ e: String) {
        guard let k = inbox.firstIndex(where: { $0.id == m.thread }), let n = inbox[k].messages.firstIndex(where: { $0.id == m.id }) else { return }
        inbox[k].messages[n].myReact = e
    }

    // Reads the inbox. A sign-in the site no longer knows is cleared.
    func loadInbox() async {
        if key.isEmpty { inbox = []; mine = []; return }
        do { inbox = try await Site.inbox(key) }
        catch { if error.localizedDescription.contains("Sign in") { signOut() } }
        if !key.isEmpty, let rows = try? await Site.myListings(key) { mine = rows }
        // The display name comes along with the sign-in, so forms can say "Posting as" in place of asking.
        if !key.isEmpty, let name = try? await Site.alias(key), !name.isEmpty { UserDefaults.standard.set(name, forKey: "firstName"); UserDefaults.standard.set(true, forKey: "hasAlias") }
    }

    // A signed-in person with no display name yet is asked once: what they type in a form is kept as their name.
    static func keepName(_ name: String) {
        let k = Keychain.read("memberKey")
        if k.isEmpty || UserDefaults.standard.bool(forKey: "hasAlias") || name.count < 2 || name.count > 24 { return }
        Task { if let kept = try? await Site.alias(k, set: name), !kept.isEmpty { UserDefaults.standard.set(true, forKey: "hasAlias") } }
    }

    func signIn(key: String, email: String) {
        self.key = key
        self.email = email
        Keychain.save("memberKey", key)
        UserDefaults.standard.set(email, forKey: "email")
    }

    func signOut() {
        Notify.shared.forget()
        key = ""
        inbox = []
        mine = []
        Keychain.save("memberKey", "")
        UserDefaults.standard.set(false, forKey: "hasAlias")
        Faces.shared.setMine("", photo: nil)
    }
}

enum Keychain {
    private static func query(_ name: String) -> [String: Any] {
        [kSecClass as String: kSecClassGenericPassword, kSecAttrService as String: "com.brianward.blythelocal", kSecAttrAccount as String: name]
    }
    static func save(_ name: String, _ value: String) {
        SecItemDelete(query(name) as CFDictionary)
        if value.isEmpty { return }
        var item = query(name)
        item[kSecValueData as String] = Data(value.utf8)
        item[kSecAttrAccessible as String] = kSecAttrAccessibleAfterFirstUnlock
        SecItemAdd(item as CFDictionary, nil)
    }
    static func read(_ name: String) -> String {
        var item = query(name)
        item[kSecReturnData as String] = true
        item[kSecMatchLimit as String] = kSecMatchLimitOne
        var out: AnyObject?
        guard SecItemCopyMatching(item as CFDictionary, &out) == errSecSuccess, let data = out as? Data else { return "" }
        return String(data: data, encoding: .utf8) ?? ""
    }
}

// Sign in with an emailed code, then choose alerts, sign out or delete the account.
struct AccountView: View {
    @EnvironmentObject var account: Account
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    if account.signedIn { SignedInView() } else { SignInView() }
                    Card {
                        HStack(spacing: 10) {
                            Chip(symbol: "globe", color: Look.green)
                            Text(verbatim: "Language · Idioma").font(.headline).foregroundColor(Look.ink)
                        }
                        LanguageButtons()
                    }
                }
                .padding(16)
            }
            .background(Look.page.ignoresSafeArea())
            .navigationTitle(account.signedIn ? "Your account" : "Sign in")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Close") { dismiss() }.buttonStyle(SoftButton())
                }
            }
        }
    }
}

struct SignInSheet: View {
    @EnvironmentObject var account: Account
    @Environment(\.dismiss) private var dismiss
    var body: some View {
        NavigationStack {
            ScrollView { SignInView().padding(16) }
                .background(Look.page.ignoresSafeArea())
                .navigationTitle("Sign in")
                .navigationBarTitleDisplayMode(.inline)
                .toolbar { ToolbarItem(placement: .navigationBarTrailing) { Button("Cancel") { dismiss() }.buttonStyle(SoftButton()) } }
        }
        .onChange(of: account.key) { key in if !key.isEmpty { dismiss() } }
    }
}

// What an outside AI company is sent. Shown before anyone can post, with a button that says I agree.
struct AICheckWords: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("AI checks what you post").font(.subheadline.weight(.semibold)).foregroundColor(Look.ink)
            Text("Posts, comments, listings, reviews, events, suggestions, profile words and photos are sent to Anthropic, an outside AI company, to be checked, tidied up or translated. That includes photos in private messages, but not the words.").font(.footnote).foregroundColor(Look.soft)
        }
        .fixedSize(horizontal: false, vertical: true)
        .padding(.vertical, 4)
    }
}

// Asked once of someone who signed in before the app asked this.
struct AIAgreeView: View {
    @EnvironmentObject var account: Account
    @AppStorage("aiAgreed") private var agreed = false
    var body: some View {
        ScrollView {
            Card {
                AICheckWords()
                Button { Haptic.tap(); agreed = true } label: { Text("I agree").frame(maxWidth: .infinity) }.buttonStyle(MainButton())
                Text("You can read everything without an account.").font(.footnote).foregroundColor(Look.soft)
                HStack(spacing: 10) {
                    Button("Sign out") { account.signOut() }.buttonStyle(SoftButton())
                    Link(destination: Site.base.appendingPathComponent("privacy")) { Text("Privacy") }.buttonStyle(SoftButton())
                }
            }
            .padding(16)
        }
        .background(Look.page.ignoresSafeArea())
        .interactiveDismissDisabled()
    }
}

struct SignInView: View {
    @EnvironmentObject var account: Account
    @State private var email = UserDefaults.standard.string(forKey: "email") ?? ""
    @State private var code = ""
    @State private var sentTo = ""
    @State private var busy = false
    @State private var problem = ""
    @FocusState private var codeFocus: Bool

    var body: some View {
        Card {
            if sentTo.isEmpty {
                Text("No password. We email you a six-digit code. Your email is never shown to anyone.").font(.subheadline).foregroundColor(Look.soft)
                Text("Your email").font(.subheadline.weight(.semibold)).foregroundColor(Look.ink)
                TextField("", text: $email)
                    .warmField()
                    .keyboardType(.emailAddress)
                    .textContentType(.emailAddress)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
                    .accessibilityLabel("Your email")
                    .overlay(RoundedRectangle(cornerRadius: 10, style: .continuous).stroke(problem.isEmpty ? Color.clear : Color.red, lineWidth: 2))
                if !problem.isEmpty { Text(problem).font(.footnote).foregroundColor(.red) }
                AICheckWords()
                Button(busy ? "Sending…" : "I agree, email me a code") { send() }
                    .buttonStyle(MainButton())
                    .disabled(busy)
                Text("By signing in you agree to the terms of use. Abusive posts and messages are removed, and the people who send them are blocked.").font(.footnote).foregroundColor(Look.soft).padding(.top, 4)
                HStack(spacing: 10) {
                    Link(destination: Site.base.appendingPathComponent("terms")) { Text("Terms of use") }.buttonStyle(SoftButton())
                    Link(destination: Site.base.appendingPathComponent("privacy")) { Text("Privacy") }.buttonStyle(SoftButton())
                }
            } else {
                Text("We sent a code to \(sentTo). It works for 15 minutes.").font(.subheadline).foregroundColor(Look.soft)
                Text("Six-digit code").font(.subheadline.weight(.semibold)).foregroundColor(Look.ink)
                TextField("", text: $code)
                    .font(.system(size: 30, weight: .bold, design: .monospaced))
                    .multilineTextAlignment(.center)
                    .keyboardType(.numberPad)
                    .textContentType(.oneTimeCode)
                    .focused($codeFocus)
                    .padding(10)
                    .background(Color.white)
                    .overlay(RoundedRectangle(cornerRadius: 10).stroke(problem.isEmpty ? Look.line : Color.red, lineWidth: 2))
                    .accessibilityLabel("Six-digit code")
                    .onChange(of: code) { value in
                        let digits = String(value.filter { $0.isNumber }.prefix(6))
                        if digits != value { code = digits }
                        if digits.count == 6 && !busy { check(digits) }
                    }
                if busy { ProgressView().tint(Look.green) }
                if !problem.isEmpty { Text(problem).font(.footnote).foregroundColor(.red) }
                HStack(spacing: 10) {
                    Button("Send a new code") { send() }.buttonStyle(SoftButton()).disabled(busy)
                    Button("Use another email") { sentTo = ""; code = ""; problem = "" }.buttonStyle(SoftButton())
                }
            }
        }
    }

    private func send() {
        let address = email.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        if !address.contains("@") || !address.contains(".") { problem = "That does not look like an email address."; return }
        busy = true; problem = ""
        Task {
            do {
                try await Site.sendCode(address)
                sentTo = address; code = ""; codeFocus = true
            } catch { problem = error.localizedDescription }
            busy = false
        }
    }

    private func check(_ digits: String) {
        busy = true; problem = ""
        Task {
            do {
                let key = try await Site.useCode(sentTo, digits)
                UserDefaults.standard.set(true, forKey: "aiAgreed")   // the button that sent the code says I agree
                account.signIn(key: key, email: sentTo)
                Haptic.done()
            } catch { problem = error.localizedDescription; code = "" }
            busy = false
        }
    }
}

struct SignedInView: View {
    @EnvironmentObject var account: Account
    @State private var choices = AlertChoices()
    @State private var loaded = false
    @State private var note = ""
    @State private var sureDelete = false
    @State private var busy = false
    @State private var alias = ""
    @State private var aliasNote = ""
    @State private var owner = false
    @State private var showProfile = false
    @State private var profileName = ""

    var body: some View {
        Card {
            HStack(spacing: 10) {
                Chip(symbol: "person.fill", color: Look.green)
                VStack(alignment: .leading) {
                    Text("Signed in").font(.headline).foregroundColor(Look.ink)
                    if !account.email.isEmpty { Text(account.email).font(.footnote).foregroundColor(Look.soft) }
                }
            }
            Text("You stay signed in on this phone until you sign out.").font(.footnote).foregroundColor(Look.soft)
            HStack(spacing: 10) {
                // Your posts live on your profile, the way they do on Facebook; editing them is one more tap from there.
                Button { profileName = UserDefaults.standard.string(forKey: "firstName") ?? ""; showProfile = true } label: { HStack { Image(systemName: "person.crop.circle"); Text("My profile") } }.buttonStyle(MainButton())
                Button("Sign out") { account.signOut() }.buttonStyle(SoftButton())
            }
            if owner {
                NavigationLink { AdminPage() } label: { HStack { Image(systemName: "wrench.and.screwdriver.fill"); Text("Admin area") }.frame(maxWidth: .infinity) }.buttonStyle(SoftButton())
            }
        }
        .task { owner = (try? await Site.owner(account.key)) ?? false }
        .sheet(isPresented: $showProfile) {
            if profileName.isEmpty { NavigationStack { MyListingsView() } } else { PersonView(name: profileName, title: profileName) }
        }
        PhoneCard(owner: owner)
        Card {
            Text("The name neighbors see").font(.subheadline.weight(.semibold)).foregroundColor(Look.ink)
            TextField("", text: $alias).warmField().autocorrectionDisabled().accessibilityLabel("The name neighbors see")
            Text("2 to 24 letters. Not your email or phone number.").font(.footnote).foregroundColor(Look.soft)
            if !aliasNote.isEmpty { Text(aliasNote).font(.footnote).foregroundColor(aliasNote == "Saved." ? Look.green : .red) }
            Button("Save my name") { saveAlias() }.buttonStyle(SoftButton())
        }
        .task { if let name = try? await Site.alias(account.key) { alias = name; if !name.isEmpty { UserDefaults.standard.set(name, forKey: "firstName") } } }
        PictureCard()
        AboutMeCard()
        Card {
            HStack(spacing: 10) {
                Chip(symbol: "envelope.fill", color: Look.green)
                Text("Email me about").font(.headline).foregroundColor(Look.ink)
            }
            AlertSwitch(title: "Road closures and safety alerts", words: "Crashes, closures, weather warnings. Four emails a day at most.", on: $choices.roads) { save("roads", $0) }
            AlertSwitch(title: "Messages and replies to my posts", words: "A short note by email. The message or reply itself stays on the site.", on: $choices.replies) { save("replies", $0) }
            AlertSwitch(title: "Daily news digest", words: "One email each morning with the new local stories.", on: $choices.news) { save("news", $0) }
            AlertSwitch(title: "New job openings", words: "One email in the morning with the openings that came in. Leave the words empty for every one.", on: $choices.jobs) { save("jobs", $0) }
            Text("Only jobs with these words (separate with commas)").font(.subheadline.weight(.semibold)).foregroundColor(Look.ink)
            HStack(spacing: 8) {
                TextField("", text: $choices.jobWords).warmField().autocorrectionDisabled().accessibilityLabel("Only jobs with these words")
                Button("Save") { saveWords() }.buttonStyle(SoftButton())
            }
            if !note.isEmpty { Text(note).font(.footnote).foregroundColor(Look.soft) }
        }
        .disabled(!loaded)
        .opacity(loaded ? 1 : 0.6)
        .task { await load() }
        Card {
            Text("Delete my account").font(.headline).foregroundColor(Look.ink)
            Text("This hides your listings, photos, reviews, posts, events, messages, profile and name right away, and erases them for good after 14 days. Change your mind? Sign in again within 14 days and everything comes back.").font(.footnote).foregroundColor(Look.soft)
            Button(busy ? "Deleting…" : sureDelete ? "Tap again to delete everything" : "Delete my account") { remove() }
                .buttonStyle(MainButton(color: Color(red: 0.73, green: 0.11, blue: 0.11), words: .white))
                .disabled(busy)
        }
    }

    private func load() async {
        do { choices = try await Site.alerts(account.key); loaded = true; note = "" }
        catch {
            if error.localizedDescription.contains("Sign in") { account.signOut() } else { note = error.localizedDescription }
        }
    }

    private func save(_ kind: String, _ value: Bool) {
        Task {
            do { choices = try await Site.alerts(account.key, set: [kind: value]); note = "" }
            catch { note = error.localizedDescription; await load() }
        }
    }

    private func saveWords() {
        Task {
            do { choices = try await Site.alerts(account.key, set: ["jobWords": choices.jobWords]); note = "Saved."; Haptic.done() }
            catch { note = error.localizedDescription }
        }
    }

    private func saveAlias() {
        let name = alias.trimmingCharacters(in: .whitespacesAndNewlines)
        if name.count < 2 || name.count > 24 { aliasNote = "Pick a name 2 to 24 letters long."; return }
        Task {
            do { alias = try await Site.alias(account.key, set: name); UserDefaults.standard.set(alias, forKey: "firstName"); aliasNote = "Saved."; Haptic.done() }
            catch { aliasNote = error.localizedDescription }
        }
    }

    private func remove() {
        if !sureDelete { sureDelete = true; return }
        busy = true
        Task {
            do { try await Site.deleteAccount(account.key); UserDefaults.standard.removeObject(forKey: "email"); account.email = ""; account.signOut() }
            catch { note = error.localizedDescription }
            busy = false
        }
    }
}

// One alert with its on/off switch. The change is sent as soon as the switch moves.
struct AlertSwitch: View {
    let title: String
    let words: String
    @Binding var on: Bool
    let changed: (Bool) -> Void

    var body: some View {
        Toggle(isOn: Binding(get: { on }, set: { on = $0; Haptic.tap(); changed($0) })) {
            VStack(alignment: .leading, spacing: 2) {
                Text(title).font(.subheadline.weight(.semibold)).foregroundColor(Look.ink)
                Text(words).font(.footnote).foregroundColor(Look.soft)
            }
        }
        .tint(Look.green)
    }
}

// The owner's pages on the website, opened already signed in.
struct AdminPage: View {
    var body: some View {
        WebPage(address: Site.base.absoluteString + "/admin")
            .ignoresSafeArea(edges: .bottom)
            .background(Look.page.ignoresSafeArea())
            .navigationTitle("Admin area")
            .navigationBarTitleDisplayMode(.inline)
    }
}
