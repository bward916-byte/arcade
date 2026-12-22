import SwiftUI
import PhotosUI
import UIKit

// Private messages, set out like a chat app: one chat per person, however many listings or posts it is about.
// The words people write are always shown as they were written (Text(verbatim:)), never passed through the Spanish list.

extension Look {
    static let chat = Color(red: 0.03, green: 0.40, blue: 1.0)         // your own messages
    static let chatGrey = Color(red: 0.91, green: 0.90, blue: 0.88)    // theirs
    static let chatSoft = Color(red: 0.87, green: 0.92, blue: 1.0)     // quick replies
    static let chatInk = Color(red: 0.04, green: 0.31, blue: 0.77)
}

// Everything between the signed-in person and one other person.
struct ChatPerson: Identifiable, Hashable {
    let id: String
    let threads: [Conversation]     // oldest first

    var name: String { threads.last(where: { !$0.with.isEmpty })?.with ?? "" }
    var known: Bool { threads.last(where: { !$0.with.isEmpty })?.known ?? false }
    var title: String {
        if !name.isEmpty { return name }
        if let last = threads.last, last.started, !last.topic.isEmpty { return last.topic }
        return Spanish.say("A neighbor")
    }
    var messages: [Message] { threads.flatMap { $0.messages }.sorted { $0.ts < $1.ts } }
    var unread: Int { threads.reduce(0) { $0 + $1.unread } }
    var ts: Double { threads.last?.ts ?? 0 }
    var closed: Bool { threads.allSatisfy { $0.closed } }
    var typing: Bool { threads.contains { $0.typing } }
    var more: Bool { threads.contains { $0.more > 0 } }
    // The conversation a new message goes to: the latest one that is still open.
    var target: Conversation? { threads.last(where: { !$0.closed }) ?? threads.last }
    var muted: Bool { let open = threads.filter { !$0.closed }; return !open.isEmpty && open.allSatisfy { $0.muted } }

    static func group(_ all: [Conversation]) -> [ChatPerson] {
        var order: [String] = [], by: [String: [Conversation]] = [:]
        for c in all {
            let k = c.person.isEmpty ? c.id : c.person
            if by[k] == nil { order.append(k) }
            by[k, default: []].append(c)
        }
        return order.map { ChatPerson(id: $0, threads: (by[$0] ?? []).sorted { $0.ts < $1.ts }) }.sorted { $0.ts > $1.ts }
    }
}

// Which chat to open: one that exists, or a new one with a neighbor by name.
struct ChatTarget: Identifiable, Hashable {
    var person = ""
    var name = ""
    var id: String { person.isEmpty ? "new:" + name : person }
}

enum ChatTime {
    private static func make(_ template: String) -> DateFormatter {
        let f = DateFormatter()
        f.locale = Locale(identifier: Spanish.on ? "es_MX" : "en_US")
        f.setLocalizedDateFormatFromTemplate(template)
        return f
    }
    // For the list: "3:12 PM" today, "Tue" this week, "Dec 4" before that.
    static func short(_ ts: Double) -> String {
        let d = Date(timeIntervalSince1970: ts / 1000), past = Date().timeIntervalSince(d)
        if past < 60 { return Spanish.say("now") }
        if Calendar.current.isDateInToday(d) { return make("jmm").string(from: d) }
        return make(past < 6 * 86400 ? "EEE" : "MMMd").string(from: d)
    }
    // Between messages: "Today, 3:12 PM".
    static func long(_ ts: Double) -> String {
        let d = Date(timeIntervalSince1970: ts / 1000), time = make("jmm").string(from: d)
        if Calendar.current.isDateInToday(d) { return Spanish.say("Today") + ", " + time }
        if Calendar.current.isDateInYesterday(d) { return Spanish.say("Yesterday") + ", " + time }
        return make(Date().timeIntervalSince(d) < 6 * 86400 ? "EEEE" : "MMMd").string(from: d) + ", " + time
    }
}

// A person's picture, or a plain figure for someone who has not given a name.
struct ChatFace: View {
    let name: String
    var size: CGFloat = 40
    var body: some View {
        if name.isEmpty {
            Image(systemName: "person.fill").font(.system(size: size * 0.45)).foregroundColor(.white)
                .frame(width: size, height: size).background(Look.soft.opacity(0.75)).clipShape(Circle()).accessibilityHidden(true)
        } else {
            Face(name: name, size: size)
        }
    }
}

// The list of chats, newest first.
struct MessagesView: View {
    @EnvironmentObject var account: Account
    @State private var showSignIn = false
    @State private var loaded = false
    @State private var open: ChatTarget?
    @State private var find = ""

    var body: some View {
        let all = account.chats
        Page {
            Text("Messages").font(.largeTitle.weight(.heavy)).foregroundColor(Look.ink)
            if !account.signedIn {
                ListNote(symbol: "person.crop.circle", words: "Sign in to read and send messages. They stay on Blythe Local; your email is never shown.")
                Button { showSignIn = true } label: { HStack { Image(systemName: "person.crop.circle"); Text("Sign in") }.frame(maxWidth: .infinity) }.buttonStyle(MainButton())
            } else if all.isEmpty {
                if loaded { ListNote(symbol: "envelope.open", words: "No messages yet. Tap a neighbor’s name on a post, or write to someone about a listing.") }
                else { LoadingCards(count: 3) }
            } else {
                if all.count > 4 { finder }
                VStack(spacing: 0) {
                    ForEach(all.filter(matches)) { chat in
                        Button { Haptic.tap(); open = ChatTarget(person: chat.id) } label: { ChatRow(chat: chat) }.buttonStyle(PressStyle())
                    }
                }
            }
        }
        .navigationTitle("")
        .navigationBarTitleDisplayMode(.inline)
        .sheet(isPresented: $showSignIn) { AccountView() }
        .fullScreenCover(item: $open, onDismiss: { Task { await account.refreshChats() } }) { ChatView(start: $0) }
        .task(id: account.key) {
            await account.loadInbox()
            loaded = true
            // New messages turn up on their own while the list is showing.
            while !Task.isCancelled {
                try? await Task.sleep(nanoseconds: 15_000_000_000)
                if UIApplication.shared.applicationState == .active && open == nil { await account.refreshChats() }
            }
        }
        .refreshable { await account.refreshChats() }
    }

    private var finder: some View {
        HStack(spacing: 8) {
            Image(systemName: "magnifyingglass").foregroundColor(Look.soft)
            TextField("", text: $find).textFieldStyle(.plain).foregroundColor(Look.ink).autocorrectionDisabled().accessibilityLabel("Search your chats")
        }
        .padding(.horizontal, 14).frame(height: 42).background(Look.grey).clipShape(Capsule())
    }

    private func matches(_ chat: ChatPerson) -> Bool {
        let q = find.trimmingCharacters(in: .whitespaces)
        if q.isEmpty { return true }
        return ([chat.title] + chat.threads.map { $0.topic } + chat.messages.map { $0.text }).contains { $0.localizedCaseInsensitiveContains(q) }
    }
}

struct ChatRow: View {
    let chat: ChatPerson

    var body: some View {
        HStack(spacing: 12) {
            ChatFace(name: chat.name, size: 56)
            VStack(alignment: .leading, spacing: 2) {
                Text(verbatim: chat.title).font(.headline.weight(chat.unread > 0 ? .heavy : .semibold)).foregroundColor(Look.ink).lineLimit(1)
                HStack(spacing: 5) {
                    Text(verbatim: line).font(.subheadline.weight(chat.unread > 0 ? .bold : .regular)).foregroundColor(chat.unread > 0 ? Look.ink : Look.soft).lineLimit(1)
                    Text(verbatim: "· " + ChatTime.short(chat.ts)).font(.subheadline).foregroundColor(Look.soft).fixedSize()
                }
            }
            Spacer(minLength: 0)
            if chat.unread > 0 { Circle().fill(Look.chat).frame(width: 13, height: 13) }
        }
        .padding(.vertical, 9)
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
        .accessibilityValue(Text(verbatim: chat.unread > 0 ? "\(chat.unread) " + Spanish.say("not read") : ""))
    }

    private var line: String {
        if chat.typing { return Spanish.say("typing…") }
        if chat.closed { return Spanish.say("This conversation is closed.") }
        guard let m = chat.messages.last else { return "" }
        let words = m.text.isEmpty ? Spanish.say("Photo") : m.text.replacingOccurrences(of: "\n", with: " ")
        return m.mine ? Spanish.say("You") + ": " + words : words
    }
}

// Something on its way out: shown right away, then swapped for the real message once the site has it.
struct Outgoing: Identifiable {
    let id = UUID()
    let text: String
    var image: UIImage?
    var photo = ""
    let thread: String
    let at = Date().timeIntervalSince1970 * 1000
    var sentAt: Double = 0
    var problem = ""
}

// One line of the chat, whether it has arrived or is still going out.
struct ChatLine: Identifiable {
    let id: String
    let mine: Bool
    let text: String
    let ts: Double
    let thread: String
    let topic: String
    var message: Message?
    var out: Outgoing?
}

// A chat with one person. It fills the screen, with the box to write in at the bottom.
struct ChatView: View {
    let start: ChatTarget
    @EnvironmentObject var account: Account
    @Environment(\.dismiss) private var dismiss
    @State private var person: String
    @State private var words = ""
    @State private var out: [Outgoing] = []
    @State private var own: [String: UIImage] = [:]     // photos sent from this phone, shown before they have been checked
    @State private var pumping = false
    @State private var all = false
    @State private var tray = ""
    @State private var atEnd = true
    @State private var typedAt = Date.distantPast
    @State private var saidTyping = Date.distantPast
    @State private var picked: PhotosPickerItem?
    @State private var about = false
    @State private var asking: String?     // delete, report or block, waiting for a second yes
    @State private var zoom: ZoomPhoto?
    @FocusState private var writing: Bool

    static let reactions = ["👍", "❤️", "😂", "😮", "😢", "🙏"]

    init(start: ChatTarget) {
        self.start = start
        _person = State(initialValue: start.person)
    }

    private var chat: ChatPerson? { account.chats.first { $0.id == person } }
    private var name: String { chat?.name ?? start.name }
    private var plain: String { words.trimmingCharacters(in: .whitespacesAndNewlines) }

    var body: some View {
        let chat = self.chat
        VStack(spacing: 0) {
            header(chat)
            Rectangle().fill(Look.line).frame(height: 1)
            log(chat)
            Rectangle().fill(Look.line).frame(height: 1)
            if let chat, chat.closed {
                Text("This conversation is closed.").font(.footnote).foregroundColor(Look.soft).frame(maxWidth: .infinity).padding(16)
            } else {
                if plain.isEmpty { quick(chat) }
                bar
            }
        }
        .background(Look.card.ignoresSafeArea())
        .task { await watch() }
        .onChange(of: words) { _ in
            if plain.isEmpty { return }
            typedAt = Date()
            if Date().timeIntervalSince(saidTyping) > 3 { saidTyping = Date(); Task { await sync() } }
        }
        .onChange(of: picked) { item in
            guard let item else { return }
            picked = nil
            Task {
                guard let data = try? await item.loadTransferable(type: Data.self), let image = UIImage(data: data) else { return }
                add("", image: Self.shrink(image))
            }
        }
        .sheet(isPresented: $about) { PersonView(name: name, title: chat?.title ?? start.name, known: chat?.known ?? true, chat: chat) { dismiss() } }
        .sheet(item: $zoom) { ZoomView(photo: $0) }
    }

    // ---------- the bar on top ----------

    // One step from the three dots, for every conversation with this person. Delete, report and block leave the chat.
    private func act(_ chat: ChatPerson, _ what: String) {
        Haptic.tap()
        Task {
            for t in chat.threads where !t.closed || what == "delete" {
                try? await Site.mark(account.key, thread: t.id, action: what == "report" ? (t.id == chat.target?.id ? "report" : "block") : what)
            }
            await account.refreshChats()
            if what == "delete" || what == "report" || what == "block" { dismiss() }
        }
    }

    private func header(_ chat: ChatPerson?) -> some View {
        HStack(spacing: 4) {
            Button { Haptic.tap(); dismiss() } label: {
                Image(systemName: "chevron.left").font(.system(size: 21, weight: .semibold)).foregroundColor(Look.chat).frame(width: 44, height: 44).contentShape(Rectangle())
            }
            .accessibilityLabel("All messages")
            Button { Haptic.tap(); writing = false; about = true } label: {
                HStack(spacing: 10) {
                    ChatFace(name: name, size: 40)
                    VStack(alignment: .leading, spacing: 0) {
                        Text(verbatim: chat?.title ?? start.name).font(.headline).foregroundColor(Look.ink).lineLimit(1)
                        if let under = under(chat) { Text(verbatim: under).font(.caption).foregroundColor(Look.soft).lineLimit(1) }
                    }
                    Spacer(minLength: 0)
                }
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityHint("About this person")
            // The three dots: see the person, mute emails, delete the chat for you, report or block. The last three ask first.
            Menu {
                Button { writing = false; about = true } label: { Label("View profile", systemImage: "person.crop.circle") }
                if let chat, !chat.closed {
                    Button { act(chat, chat.muted ? "unmute" : "mute") } label: { Label(chat.muted ? "Turn emails back on" : "Mute emails about this chat", systemImage: chat.muted ? "bell" : "bell.slash") }
                }
                if chat != nil { Button(role: .destructive) { asking = "delete" } label: { Label("Delete this chat", systemImage: "trash") } }
                if let chat, !chat.closed {
                    Button(role: .destructive) { asking = "report" } label: { Label("Report", systemImage: "flag") }
                    Button(role: .destructive) { asking = "block" } label: { Label("Block", systemImage: "hand.raised") }
                }
            } label: {
                Image(systemName: "ellipsis").font(.system(size: 18, weight: .bold)).foregroundColor(Look.chat).frame(width: 44, height: 44).contentShape(Rectangle())
            }
            .accessibilityLabel("More")
            .confirmationDialog(asking == "delete" ? "Delete this chat for you? The other person keeps their copy." : asking == "report" ? "Block and report this person? Every chat with them closes." : "Block this person? Every chat with them closes and they cannot write to you.",
                                isPresented: Binding(get: { asking != nil }, set: { if !$0 { asking = nil } }), titleVisibility: .visible) {
                Button(asking == "delete" ? "Delete this chat" : asking == "report" ? "Block and report" : "Block", role: .destructive) { if let chat, let what = asking { act(chat, what) }; asking = nil }
                Button("Cancel", role: .cancel) { asking = nil }
            }
        }
        .padding(.horizontal, 6).padding(.vertical, 5)
    }

    private func under(_ chat: ChatPerson?) -> String? {
        guard let chat else { return nil }
        if chat.typing { return Spanish.say("typing…") }
        if !chat.name.isEmpty, let topic = chat.target?.topic, !topic.isEmpty { return Spanish.say("About") + ": " + topic }
        return nil
    }

    // ---------- the messages ----------

    private func lines(_ chat: ChatPerson?) -> [ChatLine] {
        let here = chat?.messages ?? []
        var topics: [String: String] = [:]
        for t in chat?.threads ?? [] { topics[t.id] = t.topic }
        var rows = here.map { ChatLine(id: $0.id, mine: $0.mine, text: $0.text, ts: $0.ts, thread: $0.thread, topic: topics[$0.thread] ?? "", message: $0) }
        for o in out where o.sentAt == 0 || !here.contains(where: { $0.mine && $0.ts == o.sentAt }) {
            let thread = o.thread.isEmpty ? (rows.last?.thread ?? "") : o.thread
            rows.append(ChatLine(id: o.id.uuidString, mine: true, text: o.text, ts: max(o.at, rows.last?.ts ?? 0), thread: thread, topic: topics[thread] ?? "", out: o))
        }
        return rows
    }

    // A new group starts when the other person writes, after ten minutes, or when the subject changes.
    private func breaks(_ a: ChatLine?, _ b: ChatLine?) -> Bool {
        guard let a, let b else { return true }
        return a.mine != b.mine || b.ts - a.ts > 600_000 || a.thread != b.thread
    }

    private func log(_ chat: ChatPerson?) -> some View {
        let rows = lines(chat)
        let stamp = (rows.last?.id ?? "") + (chat?.typing == true ? "t" : "")
        return GeometryReader { geo in
            ScrollViewReader { reader in
                ScrollView {
                    LazyVStack(spacing: 2) {
                        if chat?.more == true && !all {
                            Button { all = true; Task { await sync() } } label: { Text("Show older messages") }.buttonStyle(SoftButton()).padding(.bottom, 8)
                        }
                        if rows.isEmpty { hello }
                        ForEach(Array(rows.enumerated()), id: \.element.id) { n, line in
                            let before = n > 0 ? rows[n - 1] : nil, after = n + 1 < rows.count ? rows[n + 1] : nil
                            VStack(spacing: 2) {
                                if before == nil || line.ts - (before?.ts ?? 0) > 3_600_000 {
                                    Text(verbatim: ChatTime.long(line.ts)).font(.caption.weight(.semibold)).foregroundColor(Look.soft).padding(.top, 14).padding(.bottom, 6)
                                }
                                if !line.topic.isEmpty && before?.thread != line.thread {
                                    Text(verbatim: Spanish.say("About") + ": " + line.topic).font(.caption).foregroundColor(Look.ink).multilineTextAlignment(.center)
                                        .padding(.vertical, 5).padding(.horizontal, 12).background(Look.grey).clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous)).padding(.bottom, 6)
                                }
                                ChatBubble(line: line, name: name, first: breaks(before, line), last: breaks(line, after), open: tray == line.id, own: own,
                                           tap: { Haptic.tap(); withAnimation(.easeOut(duration: 0.15)) { tray = tray == line.id ? "" : line.id } },
                                           react: { react(line, $0) }, show: { zoom = $0 })
                                if let o = line.out, !o.problem.isEmpty { failed(o) }
                            }
                            .id(line.id)
                        }
                        footer(chat, rows.last)
                        Color.clear.frame(height: 1).id("end").onAppear { atEnd = true }.onDisappear { atEnd = false }
                    }
                    .padding(.horizontal, 10).padding(.vertical, 8)
                    .frame(minHeight: geo.size.height, alignment: .bottom)
                }
                .scrollDismissesKeyboard(.interactively)
                .onAppear { reader.scrollTo("end", anchor: .bottom) }
                .task { try? await Task.sleep(nanoseconds: 120_000_000); reader.scrollTo("end", anchor: .bottom) }
                .onChange(of: stamp) { _ in
                    // New words slide into view, unless the person has scrolled up to read something older.
                    if atEnd || rows.last?.out != nil { DispatchQueue.main.async { withAnimation(.easeOut(duration: 0.2)) { reader.scrollTo("end", anchor: .bottom) } } }
                }
                .onChange(of: writing) { on in
                    if on { DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) { withAnimation(.easeOut(duration: 0.2)) { reader.scrollTo("end", anchor: .bottom) } } }
                }
            }
        }
    }

    private var hello: some View {
        VStack(spacing: 8) {
            ChatFace(name: name, size: 88)
            Text(verbatim: start.name).font(.title2.weight(.bold)).foregroundColor(Look.ink)
            Text("Say hello. Only the two of you can read this.").font(.subheadline).foregroundColor(Look.soft).multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity).padding(.vertical, 60)
    }

    @ViewBuilder private func footer(_ chat: ChatPerson?, _ end: ChatLine?) -> some View {
        if let end, end.mine, end.out?.problem.isEmpty ?? true {
            let seen = chat?.threads.first { $0.id == end.thread }?.theySaw ?? 0
            Text(end.out != nil ? "Sending…" : seen >= end.ts ? "Seen" : "Sent").font(.caption2).foregroundColor(Look.soft)
                .frame(maxWidth: .infinity, alignment: .trailing).padding(.trailing, 4).padding(.top, 2)
        }
        if chat?.typing == true {
            HStack(alignment: .bottom, spacing: 8) { ChatFace(name: name, size: 28); TypingDots(); Spacer() }.padding(.top, 6)
        }
    }

    private func failed(_ o: Outgoing) -> some View {
        VStack(alignment: .trailing, spacing: 6) {
            Text(verbatim: Spanish.say("Not sent.") + " " + Spanish.say(o.problem)).font(.footnote).foregroundColor(.red).multilineTextAlignment(.trailing)
            HStack(spacing: 8) {
                Button { if let k = out.firstIndex(where: { $0.id == o.id }) { out[k].problem = "" }; Task { await pump() } } label: { Text("Try again") }.buttonStyle(SoftButton())
                Button { out.removeAll { $0.id == o.id } } label: { Text("Remove") }.buttonStyle(SoftButton())
            }
        }
        .frame(maxWidth: .infinity, alignment: .trailing).padding(.vertical, 4)
    }

    // ---------- writing ----------

    private var bar: some View {
        HStack(alignment: .bottom, spacing: 4) {
            PhotosPicker(selection: $picked, matching: .images) {
                Image(systemName: "photo.fill").font(.system(size: 22)).foregroundColor(Look.chat).frame(width: 44, height: 44)
            }
            .accessibilityLabel("Send a photo")
            TextField("", text: $words, axis: .vertical)
                .textFieldStyle(.plain).font(.body).foregroundColor(Look.ink)
                .lineLimit(1...5)
                .focused($writing)
                .padding(.vertical, 10).padding(.horizontal, 15)
                .background(Look.grey).clipShape(RoundedRectangle(cornerRadius: 21, style: .continuous))
                .accessibilityLabel("Write a message")
            Button { add(plain); words = "" } label: {
                Image(systemName: "paperplane.fill").font(.system(size: 18, weight: .semibold)).foregroundColor(plain.isEmpty ? Look.soft : .white)
                    .frame(width: 42, height: 42).background(plain.isEmpty ? Color.clear : Look.chat).clipShape(Circle())
            }
            .disabled(plain.isEmpty)
            .accessibilityLabel("Send")
        }
        .padding(.horizontal, 8).padding(.vertical, 7)
    }

    // One tap sends one of these. The words fit the chat: someone asking about your listing, you asking about theirs, or just a neighbor.
    private func quickWords(_ chat: ChatPerson?) -> (faces: [String], words: [String]) {
        guard let chat, let last = chat.messages.last, let t = chat.target else { return (["👋"], ["Hello!"]) }
        let faces = Array(Self.reactions.prefix(3))
        if t.about == "listing" && !t.started && !last.mine { return (faces, ["Yes, it is", "Sorry, it is gone", "Come on by", "Thank you"]) }
        if t.about == "listing" && t.started { return (faces, ["Thank you", "Sounds good", "On my way", "When can I come by?"]) }
        return (faces, ["Thank you", "Sounds good", "Yes", "No, thanks", "On my way"])
    }

    private func quick(_ chat: ChatPerson?) -> some View {
        let q = quickWords(chat)
        // As many as fit on one line; the rest are left off rather than scrolling sideways.
        return ViewThatFits(in: .horizontal) {
            quickRow(q.faces, Array(q.words.prefix(4)))
            quickRow(q.faces, Array(q.words.prefix(3)))
            quickRow(q.faces, Array(q.words.prefix(2)))
            quickRow(q.faces, Array(q.words.prefix(1)))
            quickRow(q.faces, [])
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 10).padding(.top, 8)
    }

    private func quickRow(_ faces: [String], _ lines: [String]) -> some View {
        HStack(spacing: 6) {
            ForEach(faces, id: \.self) { f in
                Button { add(f) } label: { Text(verbatim: f).font(.title3).frame(width: 44, height: 40).background(Look.chatSoft).clipShape(Capsule()) }
                    .buttonStyle(PressStyle()).accessibilityLabel(Text(verbatim: Spanish.say("Send") + " " + f))
            }
            ForEach(lines, id: \.self) { l in Button { add(Spanish.say(l)) } label: { Text(l) }.buttonStyle(QuickStyle()) }
        }
        .fixedSize()
    }

    private func add(_ text: String, image: UIImage? = nil) {
        if text.isEmpty && image == nil { return }
        Haptic.tap()
        out.append(Outgoing(text: String(text.prefix(1000)), image: image, thread: chat?.target?.id ?? ""))
        Task { await pump() }
    }

    // Sends what is waiting, one at a time and in order.
    private func pump() async {
        if pumping { return }
        pumping = true
        defer { pumping = false }
        while let item = out.first(where: { $0.problem.isEmpty && $0.sentAt == 0 }) {
            do {
                var photo = item.photo
                if photo.isEmpty, let image = item.image {
                    guard let jpeg = image.jpegData(compressionQuality: 0.82) else { throw SiteError(message: "That photo could not be opened.") }
                    photo = try await Site.uploadPhoto(jpeg)
                    own[photo] = image
                    if let k = out.firstIndex(where: { $0.id == item.id }) { out[k].photo = photo }
                }
                let thread = item.thread.isEmpty ? (chat?.target?.id ?? "") : item.thread
                let sent = try await Site.send(account.key, thread: thread, to: thread.isEmpty ? start.name : "", text: item.text, name: UserDefaults.standard.string(forKey: "firstName") ?? "", photo: photo)
                if let k = out.firstIndex(where: { $0.id == item.id }) { out[k].sentAt = max(sent.ts, 1) }
                if person.isEmpty {
                    // The first message made the chat: move over to the real one.
                    await account.refreshChats()
                    if let made = account.inbox.first(where: { $0.id == sent.thread }) { person = made.person.isEmpty ? made.id : made.person }
                } else { await sync() }
                out.removeAll { $0.id == item.id }
            } catch {
                let why = error.localizedDescription
                if let k = out.firstIndex(where: { $0.id == item.id }) { out[k].problem = why.isEmpty ? "That did not work. Please try again." : why }
            }
        }
    }

    // ---------- keeping up ----------

    private func watch() async {
        while !Task.isCancelled {
            if UIApplication.shared.applicationState == .active { await sync() }
            try? await Task.sleep(nanoseconds: 3_000_000_000)
        }
    }

    private func sync() async {
        guard let chat else { return }
        let typing = !plain.isEmpty && Date().timeIntervalSince(typedAt) < 4
        do { account.take(try await Site.openChat(account.key, threads: chat.threads.suffix(20).map { $0.id }, typing: typing, all: all)) }
        catch { if error.localizedDescription.hasPrefix("Sign in") { account.signOut(); dismiss() } }
    }

    private func react(_ line: ChatLine, _ e: String) {
        guard let m = line.message else { return }
        let next = m.myReact == e ? "" : e
        withAnimation(.easeOut(duration: 0.15)) { tray = "" }
        account.react(m, next)
        Task { try? await Site.react(account.key, thread: m.thread, ts: m.ts, mine: m.mine, with: next); await sync() }
    }

    static func shrink(_ image: UIImage) -> UIImage {
        let long = max(image.size.width, image.size.height), k = min(1, 1280 / max(long, 1))
        let size = CGSize(width: max(1, image.size.width * k), height: max(1, image.size.height * k))
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        return UIGraphicsImageRenderer(size: size, format: format).image { _ in image.draw(in: CGRect(origin: .zero, size: size)) }
    }
}

// One message: a blue bubble for yours, a grey one for theirs, with a photo and reactions when there are any.
struct ChatBubble: View {
    let line: ChatLine
    let name: String
    let first: Bool
    let last: Bool
    let open: Bool
    let own: [String: UIImage]
    let tap: () -> Void
    let react: (String) -> Void
    let show: (ZoomPhoto) -> Void

    private var marks: [String] { [line.message?.myReact ?? "", line.message?.theirReact ?? ""].filter { !$0.isEmpty } }

    var body: some View {
        HStack(alignment: .bottom, spacing: 8) {
            if line.mine { Spacer(minLength: 56) }
            else if last { ChatFace(name: name, size: 28) }
            else { Color.clear.frame(width: 28, height: 1) }
            VStack(alignment: line.mine ? .trailing : .leading, spacing: 3) {
                if open, line.message != nil { tray }
                content
                    .opacity(line.out != nil && line.out?.problem.isEmpty == true ? 0.6 : 1)
                    .overlay(alignment: line.mine ? .bottomLeading : .bottomTrailing) { badge }
            }
            if !line.mine { Spacer(minLength: 40) }
        }
        .padding(.top, first ? 6 : 0)
        .padding(.bottom, marks.isEmpty ? 0 : 13)
    }

    @ViewBuilder private var content: some View {
        VStack(alignment: line.mine ? .trailing : .leading, spacing: 3) {
            if line.message?.photo.isEmpty == false || line.out?.image != nil { picture }
            if !line.text.isEmpty { words }
        }
    }

    @ViewBuilder private var words: some View {
        if Self.onlyEmoji(line.text) {
            Text(verbatim: line.text).font(.system(size: 42)).onTapGesture { if line.message != nil { tap() } }
        } else {
            Text(Self.linked(line.text)).font(.body).foregroundColor(line.mine ? .white : Look.ink).tint(line.mine ? .white : Look.chat)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.vertical, 8).padding(.horizontal, 13)
                .background(line.mine ? Look.chat : Look.chatGrey)
                .clipShape(shape)
                .onTapGesture { if line.message != nil { tap() } }
        }
    }

    private var shape: UnevenRoundedRectangle {
        let big: CGFloat = 19, small: CGFloat = 5
        return line.mine
            ? UnevenRoundedRectangle(topLeadingRadius: big, bottomLeadingRadius: big, bottomTrailingRadius: last ? big : small, topTrailingRadius: first ? big : small, style: .continuous)
            : UnevenRoundedRectangle(topLeadingRadius: first ? big : small, bottomLeadingRadius: last ? big : small, bottomTrailingRadius: big, topTrailingRadius: big, style: .continuous)
    }

    @ViewBuilder private var picture: some View {
        let id = line.message?.photo ?? "", state = line.message?.photoState ?? ""
        if let image = line.out?.image ?? own[id], state != "rejected" {
            Image(uiImage: image).resizable().scaledToFill().frame(width: 220, height: 220).clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                .contentShape(Rectangle()).onTapGesture { show(ZoomPhoto(id: id, image: image)) }.accessibilityLabel("Photo")
        } else if state == "ok" {
            AsyncImage(url: Site.photo(id)) { phase in
                if let image = phase.image { image.resizable().scaledToFill() } else { Look.grey }
            }
            .frame(width: 220, height: 220).clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
            .contentShape(Rectangle()).onTapGesture { show(ZoomPhoto(id: id)) }.accessibilityLabel("Photo")
        } else {
            HStack(spacing: 10) {
                Image(systemName: "photo").foregroundColor(Look.soft)
                Text(state == "rejected" ? "This photo did not pass the check." : state == "gone" ? "This photo is no longer here." : "This photo is being checked. It shows here once it passes.")
                    .font(.footnote).foregroundColor(Look.soft)
            }
            .padding(12)
            .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous).stroke(Look.line, style: StrokeStyle(lineWidth: 1, dash: [5, 4])))
        }
    }

    private var tray: some View {
        HStack(spacing: 2) {
            ForEach(ChatView.reactions, id: \.self) { e in
                Button { Haptic.tap(); react(e) } label: {
                    Text(verbatim: e).font(.title2).frame(width: 40, height: 40).background(line.message?.myReact == e ? Look.grey : Color.clear).clipShape(Circle())
                }
                .buttonStyle(PressStyle()).accessibilityLabel(Text(verbatim: Spanish.say("React") + " " + e))
            }
            if !line.text.isEmpty {
                Button { UIPasteboard.general.string = line.text; Haptic.done(); tap() } label: { Image(systemName: "doc.on.doc").foregroundColor(Look.ink).frame(width: 36, height: 40) }
                    .buttonStyle(PressStyle()).accessibilityLabel("Copy")
            }
        }
        .padding(.horizontal, 6).padding(.vertical, 2)
        .background(Color.white).clipShape(Capsule())
        .overlay(Capsule().stroke(Look.line, lineWidth: 1))
        .shadow(color: .black.opacity(0.15), radius: 8, y: 3)
        .fixedSize()
    }

    @ViewBuilder private var badge: some View {
        if !marks.isEmpty {
            Text(verbatim: marks.count == 2 && marks[0] == marks[1] ? marks[0] + " 2" : marks.joined()).font(.footnote).foregroundColor(Look.ink)
                .padding(.horizontal, 6).padding(.vertical, 2).background(Color.white).clipShape(Capsule())
                .overlay(Capsule().stroke(Look.line, lineWidth: 1)).fixedSize().offset(x: line.mine ? 8 : -8, y: 13)
        }
    }

    // True for a message that is nothing but a few emoji, which shows large.
    static func onlyEmoji(_ s: String) -> Bool {
        let t = s.filter { !$0.isWhitespace }
        if t.isEmpty || t.count > 4 { return false }
        return t.allSatisfy { c in
            guard let u = c.unicodeScalars.first, u.properties.isEmoji else { return false }
            return u.properties.isEmojiPresentation || c.unicodeScalars.contains { $0.value == 0xFE0F }
        }
    }

    // The words with any web address in them made into a link.
    static func linked(_ s: String) -> AttributedString {
        var out = AttributedString(s)
        guard let find = try? NSDataDetector(types: NSTextCheckingResult.CheckingType.link.rawValue) else { return out }
        for m in find.matches(in: s, range: NSRange(s.startIndex..., in: s)) {
            guard let url = m.url, let r = Range(m.range, in: s), let lo = AttributedString.Index(r.lowerBound, within: out), let hi = AttributedString.Index(r.upperBound, within: out) else { continue }
            out[lo..<hi].link = url
            out[lo..<hi].underlineStyle = .single
        }
        return out
    }
}

// Three dots that rise and fall while the other person is typing.
struct TypingDots: View {
    @State private var up = false
    var body: some View {
        HStack(spacing: 4) {
            ForEach(0..<3, id: \.self) { n in
                Circle().fill(Look.soft.opacity(0.7)).frame(width: 8, height: 8).offset(y: up ? -3 : 2)
                    .animation(.easeInOut(duration: 0.45).repeatForever(autoreverses: true).delay(Double(n) * 0.15), value: up)
            }
        }
        .padding(.vertical, 13).padding(.horizontal, 14).background(Look.chatGrey).clipShape(Capsule())
        .onAppear { up = true }
        .accessibilityLabel("typing…")
    }
}

// A quick reply: light blue, so it reads as something to tap and not as a message.
struct QuickStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.subheadline.weight(.semibold)).foregroundColor(Look.chatInk).lineLimit(1)
            .padding(.horizontal, 14).frame(height: 40)
            .background(Look.chatSoft).clipShape(Capsule())
            .scaleEffect(configuration.isPressed ? 0.95 : 1)
    }
}

// A photo from a chat, as large as the screen allows.
struct ZoomPhoto: Identifiable {
    let id: String
    var image: UIImage?
}

struct ZoomView: View {
    let photo: ZoomPhoto
    @Environment(\.dismiss) private var dismiss
    var body: some View {
        ZStack(alignment: .topTrailing) {
            Color.black.ignoresSafeArea()
            Group {
                if let image = photo.image { Image(uiImage: image).resizable().scaledToFit() }
                else { AsyncImage(url: Site.photo(photo.id)) { $0.resizable().scaledToFit() } placeholder: { ProgressView().tint(.white) } }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            Button { dismiss() } label: { Image(systemName: "xmark").font(.headline).foregroundColor(.black).frame(width: 44, height: 44).background(Color.white).clipShape(Circle()) }
                .padding(14).accessibilityLabel("Close")
        }
    }
}

// The first message to whoever posted a listing.
// What a message is about: a listing, a neighbor's post or an event. One of the three has an id.
struct WriteMessageView: View {
    let title: String
    var listing = ""
    var post = ""
    var event = ""
    @EnvironmentObject var account: Account
    @Environment(\.dismiss) private var dismiss
    @State private var words = ""
    @AppStorage("firstName") private var name = ""
    // Whether a name was already known when the form opened. Typing one must not swap the box away mid-word.
    @State private var hadName = !(UserDefaults.standard.string(forKey: "firstName") ?? "").isEmpty
    @State private var busy = false
    @State private var problem = ""
    @State private var sent = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 12) {
                    if !account.signedIn {
                        Text("Sign in first, then write your message. Your email is never shown.").font(.subheadline).foregroundColor(Look.soft)
                        SignInView()
                    } else if sent {
                        ListNote(symbol: "checkmark.circle.fill", words: "Sent. The reply will show under Messages on the home screen.")
                        Button { dismiss() } label: { Text("Done").frame(maxWidth: .infinity) }.buttonStyle(MainButton())
                    } else {
                        Card {
                            Text(title).font(.headline).foregroundColor(Look.ink)
                            Text("Your message goes to the person who posted this. Meet in person, in daylight. Never send money, gift cards or codes.").font(.footnote).foregroundColor(Look.soft)
                            Text("Message").font(.subheadline.weight(.semibold)).foregroundColor(Look.ink)
                            TextEditor(text: $words)
                                .frame(minHeight: 110)
                                .padding(6)
                                .scrollContentBackground(.hidden).background(Color.white).clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                                .overlay(RoundedRectangle(cornerRadius: 10, style: .continuous).stroke(problem.isEmpty ? Look.line : Color.red, lineWidth: problem.isEmpty ? 1 : 2))
                                .accessibilityLabel("Message")
                            if !listing.isEmpty {
                                VStack(alignment: .leading, spacing: 8) {
                                    ForEach(["Is this still available?", "When can I come by?"], id: \.self) { line in
                                        Button { Haptic.tap(); words = words.isEmpty ? Spanish.say(line) : words + " " + Spanish.say(line) } label: { Text(line) }.buttonStyle(QuickStyle())
                                    }
                                }
                            }
                            if !problem.isEmpty { Text(problem).font(.footnote).foregroundColor(.red) }
                            if account.signedIn && hadName {
                                Text("Posting as \(name)").font(.footnote).foregroundColor(Look.soft)
                            } else {
                                Text("Display name (optional)").font(.subheadline.weight(.semibold)).foregroundColor(Look.ink)
                                TextField("", text: $name).warmField().textContentType(.givenName).accessibilityLabel("First name, optional")
                            }
                            Button { send() } label: { HStack { Image(systemName: "paperplane.fill"); Text(busy ? "Sending…" : "Send") }.frame(maxWidth: .infinity) }
                                .buttonStyle(MainButton())
                                .disabled(busy)
                        }
                    }
                }
                .padding(16)
            }
            .background(Look.page.ignoresSafeArea())
            .navigationTitle("Send a message")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) { Button("Cancel") { dismiss() }.buttonStyle(SoftButton()) }
            }
        }
    }

    private func send() {
        let text = words.trimmingCharacters(in: .whitespacesAndNewlines)
        if text.isEmpty { problem = "Write a message first."; return }
        busy = true; problem = ""
        let first = name.trimmingCharacters(in: .whitespacesAndNewlines)
        Account.keepName(first)
        UserDefaults.standard.set(first, forKey: "firstName")
        Task {
            do {
                try await Site.send(account.key, listing: listing, post: post, event: event, text: text, name: first)
                Haptic.done()
                sent = true
                await account.loadInbox()
            } catch { problem = error.localizedDescription }
            busy = false
        }
    }
}

// Opens the message form for whoever posted something. Used on posts, pets, jobs and events.
struct SendMessageButton: View {
    let title: String
    var post = ""
    var event = ""
    var strong = false
    @State private var writing = false

    var body: some View {
        let words = HStack { Image(systemName: "envelope.fill"); Text("Send a message") }.frame(maxWidth: .infinity)
        Group {
            if strong { Button { Haptic.tap(); writing = true } label: { words }.buttonStyle(MainButton()) }
            else { Button { Haptic.tap(); writing = true } label: { words }.buttonStyle(SoftButton()) }
        }
        .sheet(isPresented: $writing) { WriteMessageView(title: title, post: post, event: event) }
    }
}

// The three dots on a neighbor's post, as on Facebook: message the person, see their profile, or report the post. Your own post has none here.
struct PostMenu: View {
    let story: Story
    @EnvironmentObject var account: Account
    @ObservedObject private var own = Mine.shared
    @State private var chat: ChatTarget?
    @State private var profile = false
    @State private var form = false
    @State private var showAccount = false
    @State private var reported = false

    private var id: String { String(story.id.dropFirst()) }

    var body: some View {
        if !own.ids.contains(id) {
            Menu {
                if story.canMessage {
                    Button { message() } label: { Label { Text(verbatim: Spanish.on ? "Mensaje a " + story.neighbor : "Message " + story.neighbor) } icon: { Image(systemName: "message") } }
                }
                if story.who { Button { profile = true } label: { Label("View profile", systemImage: "person.crop.circle") } }
                Button { report() } label: { Label(reported ? "Reported" : "Report this post", systemImage: "flag") }.disabled(reported)
            } label: {
                Image(systemName: "ellipsis").font(.footnote.weight(.bold)).foregroundColor(Look.soft).frame(width: 36, height: 36).contentShape(Rectangle())
            }
            .accessibilityLabel("More")
            .fullScreenCover(item: $chat) { ChatView(start: $0) }
            .sheet(isPresented: $profile) { PersonView(name: story.neighbor, title: story.neighbor) }
            .sheet(isPresented: $form) { WriteMessageView(title: story.title, post: id, event: "") }
            .sheet(isPresented: $showAccount) { AccountView() }
        }
    }

    // Someone with a name opens the chat with them; a chat the two already have opens again. A post with no name on it opens the short form.
    private func message() {
        Haptic.tap()
        if !story.who { form = true; return }
        if !account.signedIn || (UserDefaults.standard.string(forKey: "firstName") ?? "").isEmpty { showAccount = true; return }
        let had = account.chats.first { $0.known && $0.name.lowercased() == story.neighbor.lowercased() }
        chat = had.map { ChatTarget(person: $0.id) } ?? ChatTarget(name: story.neighbor)
    }

    private func report() {
        Haptic.tap()
        reported = true
        let post = id
        Task { try? await Site.report(kind: "questions", id: post) }
    }
}
