import SwiftUI

// What a neighbor chose to say about themselves.
struct Person {
    let name: String
    let town: String
    let since: String
    let work: String
    let likes: String
    let bio: String
    let canMessage: Bool
    var points = 0
    var top = false
    var counts = ""

    var empty: Bool { bio.isEmpty && work.isEmpty && likes.isEmpty }
}

// What the signed-in person wrote about themselves, and whether it has been checked yet.
struct MyProfile {
    var bio = ""
    var work = ""
    var likes = ""
    var town = ""
    var since = ""
    var open = true        // neighbors can write to them from their profile
    var waiting = false
    var flag = ""
}

// A name or picture that opens the person's profile, when they were signed in. Anyone can type a name, so others stay plain.
struct PersonLink<Content: View>: View {
    let name: String
    let on: Bool
    let content: Content
    @State private var show = false

    init(name: String, on: Bool, @ViewBuilder content: () -> Content) {
        self.name = name
        self.on = on
        self.content = content()
    }

    var body: some View {
        if on {
            Button { Haptic.tap(); show = true } label: { content.contentShape(Rectangle()) }
                .buttonStyle(PressStyle())
                .accessibilityHint("Opens their profile")
                .sheet(isPresented: $show) { PersonView(name: name, title: name) }
        } else { content }
    }
}

// A neighbor's public profile. Opened from a chat, it also has the ways to stop hearing from someone.
struct PersonView: View {
    let name: String
    let title: String
    var known = true
    var chat: ChatPerson?
    var left: (() -> Void)?       // called after blocking, so the chat closes
    @EnvironmentObject var account: Account
    @Environment(\.dismiss) private var dismiss
    @State private var person: Person?
    @State private var loaded = false
    @State private var sure = ""
    @State private var writeTo: ChatTarget?
    @State private var showAccount = false

    private var me: Bool { account.signedIn && name.lowercased() == (UserDefaults.standard.string(forKey: "firstName") ?? "").lowercased() }

    init(name: String, title: String, known: Bool = true, chat: ChatPerson? = nil, left: (() -> Void)? = nil) {
        self.name = name
        self.title = title
        self.known = known
        self.chat = chat
        self.left = left
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 12) {
                    ChatFace(name: name, size: 104)
                    Text(verbatim: person?.name ?? title).font(.title.weight(.bold)).foregroundColor(Look.ink).multilineTextAlignment(.center)
                    if let p = person { details(p) }
                    else if known && !loaded { ProgressView().tint(Look.green).padding() }
                    if let chat, !chat.closed { blocking(chat) }
                }
                .frame(maxWidth: .infinity)
                .padding(18)
            }
            .background(Look.page.ignoresSafeArea())
            .navigationTitle("")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .navigationBarTrailing) { Button("Close") { dismiss() }.buttonStyle(SoftButton()) } }
        }
        .task { if known && !name.isEmpty { person = await Site.person(name) }; loaded = true }
        .fullScreenCover(item: $writeTo) { ChatView(start: $0) }
        .sheet(isPresented: $showAccount) { AccountView() }
    }

    @ViewBuilder private func details(_ p: Person) -> some View {
        let line = [p.town, p.since.isEmpty ? "" : Spanish.say("Here since") + " " + p.since].filter { !$0.isEmpty }.joined(separator: " · ")
        if !line.isEmpty { Text(verbatim: line).font(.subheadline).foregroundColor(Look.soft) }
        if p.top { HStack(spacing: 5) { Image(systemName: "star.fill"); Text("Top contributor") }.font(.footnote.weight(.bold)).foregroundColor(Look.ink).padding(.vertical, 5).padding(.horizontal, 12).background(Look.yellow.opacity(0.45)).clipShape(Capsule()) }
        if !p.bio.isEmpty { Text(verbatim: p.bio).font(.body).foregroundColor(Look.ink).multilineTextAlignment(.center).fixedSize(horizontal: false, vertical: true) }
        if !p.work.isEmpty || !p.likes.isEmpty {
            Card {
                if !p.work.isEmpty { fact("briefcase.fill", "Work", p.work) }
                if !p.likes.isEmpty { fact("heart.fill", "Likes", p.likes) }
            }
        }
        if p.empty { Text(me ? "You have not written anything about yourself yet." : "Nothing written here yet.").font(.subheadline).foregroundColor(Look.soft) }
        if p.points > 0 {
            VStack(spacing: 2) {
                Text(verbatim: "\(p.points) " + Spanish.say("contribution points")).font(.subheadline.weight(.bold)).foregroundColor(Look.ink)
                if !p.counts.isEmpty { Text(verbatim: p.counts).font(.footnote).foregroundColor(Look.soft) }
            }
            .frame(maxWidth: .infinity).padding(10).background(Look.grey).clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
        }
        if !me && chat == nil && p.canMessage {
            Button { write(p) } label: { HStack { Image(systemName: "message.fill"); Text("Message") }.frame(maxWidth: .infinity) }.buttonStyle(MainButton())
        }
        if !me && !p.empty { ReportButton { try await Site.report(person: p.name) } }
    }

    private func fact(_ symbol: String, _ label: String, _ words: String) -> some View {
        HStack(alignment: .top, spacing: 10) {
            Chip(symbol: symbol, color: Look.green, size: 32)
            VStack(alignment: .leading, spacing: 1) {
                Text(label).font(.caption).foregroundColor(Look.soft)
                Text(verbatim: words).font(.body).foregroundColor(Look.ink).fixedSize(horizontal: false, vertical: true)
            }
        }
    }

    // A chat the two already have opens again.
    private func write(_ p: Person) {
        Haptic.tap()
        if !account.signedIn || (UserDefaults.standard.string(forKey: "firstName") ?? "").isEmpty { showAccount = true; return }
        let had = account.chats.first { $0.known && $0.name.lowercased() == p.name.lowercased() }
        writeTo = had.map { ChatTarget(person: $0.id) } ?? ChatTarget(name: p.name)
    }

    private func blocking(_ chat: ChatPerson) -> some View {
        VStack(spacing: 10) {
            Text("Meet in person, in daylight. Never send money, gift cards or codes.").font(.footnote).foregroundColor(Look.soft).multilineTextAlignment(.center)
            Button { close(chat, "block") } label: { Text(sure == "block" ? "Tap again to block" : "Block this person").frame(maxWidth: .infinity) }.buttonStyle(SoftButton())
            Button { close(chat, "report") } label: { Text(sure == "report" ? "Tap again to report" : "Block and report").frame(maxWidth: .infinity) }.buttonStyle(SoftButton())
        }
        .padding(.top, 10)
    }

    // Asks twice. Every open conversation with this person closes.
    private func close(_ chat: ChatPerson, _ action: String) {
        Haptic.tap()
        if sure != action { sure = action; return }
        Task {
            for t in chat.threads where !t.closed { try? await Site.mark(account.key, thread: t.id, action: t.id == chat.target?.id ? action : "block") }
            await account.refreshChats()
            dismiss()
            left?()
        }
    }
}

// On the account screen: the way to your own profile.
struct AboutMeCard: View {
    @AppStorage("firstName") private var name = ""
    @State private var show = false

    var body: some View {
        Card {
            HStack(spacing: 10) {
                Chip(symbol: "person.text.rectangle.fill", color: Look.green)
                Text("About me").font(.headline).foregroundColor(Look.ink)
            }
            Text("What neighbors see when they tap your name. Say as much or as little as you like.").font(.footnote).foregroundColor(Look.soft)
            NavigationLink { ProfileForm() } label: { HStack { Image(systemName: "pencil"); Text("Edit my profile") }.frame(maxWidth: .infinity) }.buttonStyle(MainButton())
            if !name.isEmpty {
                Button { show = true } label: { Text("See what neighbors see").frame(maxWidth: .infinity) }.buttonStyle(SoftButton())
            }
        }
        .sheet(isPresented: $show) { PersonView(name: name, title: name) }
    }
}

// Writing your own profile.
struct ProfileForm: View {
    @EnvironmentObject var account: Account
    @AppStorage("firstName") private var name = ""
    @State private var mine = MyProfile()
    @State private var loaded = false
    @State private var busy = false
    @State private var problem = ""
    @State private var note = ""
    private let towns = ["", "Blythe", "Ehrenberg", "Ripley", "Palo Verde", "Mesa Verde", "Cibola"]

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 12) {
                Text("Anyone can read this when they tap your name. Fill in as much or as little as you like. Leave out your address, phone number and email.").font(.subheadline).foregroundColor(Look.soft)
                if name.isEmpty { Text("Save a name on the account screen first, so neighbors know who you are.").font(.subheadline.weight(.semibold)).foregroundColor(.red) }
                if !mine.flag.isEmpty { Text("Your last change was not shown. It did not pass the check.").font(.footnote).foregroundColor(.red) }
                else if mine.waiting { Text("Your new words are being checked. Neighbors see them once they pass.").font(.footnote).foregroundColor(Look.clay) }
                Card {
                    label("A few words about me")
                    TextEditor(text: $mine.bio).frame(minHeight: 120).padding(6).scrollContentBackground(.hidden).background(Color.white)
                        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous)).overlay(RoundedRectangle(cornerRadius: 10, style: .continuous).stroke(Look.line, lineWidth: 1))
                        .foregroundColor(Look.ink).accessibilityLabel("A few words about me")
                        .onChange(of: mine.bio) { if $0.count > 400 { mine.bio = String($0.prefix(400)) } }
                    FixWriting(words: $mine.bio)
                }
                Card {
                    label("Work or business")
                    TextField("", text: $mine.work).warmField().accessibilityLabel("Work or business")
                    label("Things I like")
                    TextField("", text: $mine.likes).warmField().accessibilityLabel("Things I like")
                    label("Town")
                    Picker("Town", selection: $mine.town) { ForEach(towns, id: \.self) { Text($0.isEmpty ? "Not shown" : $0).tag($0) } }.tint(Look.ink).warmRow()
                    label("Here since (year)")
                    TextField("", text: $mine.since).warmField().keyboardType(.numberPad).accessibilityLabel("Here since (year)")
                }
                Card {
                    Toggle(isOn: $mine.open) {
                        VStack(alignment: .leading, spacing: 2) {
                            Text("Neighbors can message me from my profile").font(.subheadline.weight(.semibold)).foregroundColor(Look.ink)
                            Text("Off, they can still write to you about your posts and listings.").font(.footnote).foregroundColor(Look.soft)
                        }
                    }
                    .tint(Look.green)
                }
                if !problem.isEmpty { Text(problem).font(.footnote).foregroundColor(.red) }
                if !note.isEmpty { Text(note).font(.subheadline.weight(.semibold)).foregroundColor(Look.green) }
                Button { save() } label: { Text(busy ? "Saving…" : "Save").frame(maxWidth: .infinity) }.buttonStyle(MainButton()).disabled(busy || !loaded || name.isEmpty)
            }
            .padding(16)
            .padding(.bottom, Look.barRoom)   // Save must clear the bar along the bottom
        }
        .scrollDismissesKeyboard(.interactively)
        .keyboardDone()
        .background(Look.page.ignoresSafeArea())
        .navigationTitle("About me")
        .navigationBarTitleDisplayMode(.inline)
        .task {
            if loaded { return }
            do { mine = try await Site.profile(account.key); loaded = true } catch { problem = error.localizedDescription }
        }
    }

    private func label(_ words: String) -> some View { Text(words).font(.subheadline.weight(.semibold)).foregroundColor(Look.ink) }

    private func save() {
        busy = true; problem = ""; note = ""
        Task {
            do {
                mine = try await Site.profile(account.key, save: mine)
                note = mine.waiting ? "Saved. Neighbors see your new words once they have been checked." : "Saved."
                Haptic.done()
            } catch { problem = error.localizedDescription }
            busy = false
        }
    }
}

// Corrects the spelling and grammar of what is in a box and shows the result beside a choice. Nothing changes until the person picks.
struct FixWriting: View {
    @Binding var words: String
    @EnvironmentObject var account: Account
    @State private var fixed = ""
    @State private var note = ""
    @State private var bad = false
    @State private var busy = false

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Button { fix() } label: { HStack { if busy { ProgressView().tint(.white) } else { Image(systemName: "sparkles") }; Text(busy ? "Fixing…" : "Fix my writing") } }
                .buttonStyle(MainButton()).disabled(busy)
            if !note.isEmpty { Text(note).font(.footnote).foregroundColor(bad ? .red : Look.soft) }
            if !fixed.isEmpty {
                Text("Corrected").font(.caption.weight(.bold)).foregroundColor(Look.soft)
                Text(verbatim: fixed).font(.body).foregroundColor(Look.ink).fixedSize(horizontal: false, vertical: true)
                    .padding(12).frame(maxWidth: .infinity, alignment: .leading).background(Look.grey).clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                HStack(spacing: 10) {
                    Button { Haptic.tap(); words = fixed; fixed = "" } label: { Text("Use this") }.buttonStyle(MainButton())
                    Button { Haptic.tap(); fixed = "" } label: { Text("Keep mine") }.buttonStyle(SoftButton())
                }
            }
        }
    }

    private func fix() {
        let had = words.trimmingCharacters(in: .whitespacesAndNewlines)
        fixed = ""; note = ""; bad = false
        if had.count < 3 { note = "Write a few words first."; bad = true; return }
        busy = true
        Task {
            do {
                let got = try await Site.polish(account.key, had)
                if got == had { note = "Nothing to fix. It reads well." } else { fixed = got }
            } catch { note = error.localizedDescription; bad = true }
            busy = false
        }
    }
}
