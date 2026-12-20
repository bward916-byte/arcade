import SwiftUI

// The inbox: every private conversation, newest first.
struct MessagesView: View {
    @EnvironmentObject var account: Account
    @State private var showSignIn = false
    @State private var loaded = false

    var body: some View {
        Page {
            Banner(title: "Messages", line: "Private, between you and a neighbor", symbol: "envelope.fill", color: Color(red: 0.12, green: 0.30, blue: 0.29))
            if !account.signedIn {
                ListNote(symbol: "person.crop.circle", words: "Sign in to read and send messages. They stay on Blythe Local; your email is never shown.")
                Button { showSignIn = true } label: { HStack { Image(systemName: "person.crop.circle"); Text("Sign in") }.frame(maxWidth: .infinity) }.buttonStyle(MainButton())
            } else if account.inbox.isEmpty {
                if loaded { ListNote(symbol: "envelope.open", words: "No messages yet. Tap Send a message on a listing, a post or an event to start one.") }
                else { LoadingCards(count: 3) }
            }
            ForEach(Array(account.inbox.enumerated()), id: \.element.id) { n, talk in
                NavigationLink { ThreadView(threadId: talk.id) } label: { ConversationCard(talk: talk) }.buttonStyle(PressStyle()).riseIn(n)
            }
        }
        .navigationTitle("")
        .navigationBarTitleDisplayMode(.inline)
        .sheet(isPresented: $showSignIn) { AccountView() }
        .task(id: account.key) { await account.loadInbox(); loaded = true }
        .refreshable { await account.loadInbox() }
    }
}

struct ConversationCard: View {
    let talk: Conversation
    var body: some View {
        Card {
            HStack(alignment: .firstTextBaseline, spacing: 8) {
                Text(talk.topic.isEmpty ? "Conversation" : talk.topic).font(.headline).foregroundColor(Look.ink).multilineTextAlignment(.leading)
                Spacer(minLength: 6)
                if talk.unread > 0 {
                    Text("\(talk.unread) new").font(.caption.weight(.bold)).foregroundColor(.white)
                        .padding(.vertical, 3).padding(.horizontal, 8).background(Color.red).clipShape(Capsule())
                }
                if talk.closed { Tag(words: "Closed", color: Look.soft) }
            }
            Text("With " + talk.who + " · " + Site.ago(talk.ts)).font(.footnote).foregroundColor(Look.soft)
            if let last = talk.messages.last {
                Text((last.mine ? "You: " : "") + last.text).font(.subheadline).foregroundColor(Look.ink).lineLimit(2).multilineTextAlignment(.leading)
            }
            Pill(words: "Open", symbol: "chevron.right")
        }
    }
}

// One conversation, with a box to reply and the ways to stop hearing from someone.
struct ThreadView: View {
    let threadId: String
    @EnvironmentObject var account: Account
    @Environment(\.dismiss) private var dismiss
    @State private var reply = ""
    @State private var busy = false
    @State private var problem = ""
    @State private var sure = ""

    var body: some View {
        let talk = account.inbox.first { $0.id == threadId }
        ScrollViewReader { reader in
            Page {
                if let talk = talk {
                    Text(talk.topic.isEmpty ? "Conversation" : talk.topic).font(.title3.weight(.bold)).foregroundColor(Look.ink)
                    Text("With " + talk.who).font(.footnote).foregroundColor(Look.soft)
                    ForEach(talk.messages) { line in
                        Bubble(line: line).id(line.id)
                    }
                    if talk.closed {
                        ListNote(symbol: "lock.fill", words: "This conversation is closed.")
                    } else {
                        Text("Your reply").font(.subheadline.weight(.semibold)).foregroundColor(Look.ink).padding(.top, 6)
                        TextEditor(text: $reply)
                            .frame(minHeight: 84)
                            .padding(6)
                            .background(Color.white)
                            .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                            .overlay(RoundedRectangle(cornerRadius: 10, style: .continuous).stroke(problem.isEmpty ? Look.line : Color.red, lineWidth: problem.isEmpty ? 1 : 2))
                            .accessibilityLabel("Your reply")
                        if !problem.isEmpty { Text(problem).font(.footnote).foregroundColor(.red) }
                        Button { send(talk) } label: { HStack { Image(systemName: "paperplane.fill"); Text(busy ? "Sending…" : "Send") }.frame(maxWidth: .infinity) }
                            .buttonStyle(MainButton())
                            .disabled(busy)
                        Text("Meet in person, in daylight. Never send money, gift cards or codes.").font(.footnote).foregroundColor(Look.soft)
                        HStack(spacing: 10) {
                            Button(sure == "block" ? "Tap again to block" : "Block this person") { close(talk, "block") }.buttonStyle(SoftButton())
                            Button(sure == "report" ? "Tap again to report" : "Block and report") { close(talk, "report") }.buttonStyle(SoftButton())
                        }
                        .padding(.top, 8)
                    }
                } else {
                    ListNote(symbol: "envelope.open", words: "This conversation is no longer here.")
                }
            }
            .onAppear { if let last = talk?.messages.last { reader.scrollTo(last.id, anchor: .bottom) } }
        }
        .navigationTitle("")
        .navigationBarTitleDisplayMode(.inline)
        .task {
            if let talk = talk, talk.unread > 0 {
                try? await Site.mark(account.key, thread: talk.id, action: "read")
                await account.loadInbox()
            }
        }
    }

    private func send(_ talk: Conversation) {
        let words = reply.trimmingCharacters(in: .whitespacesAndNewlines)
        if words.isEmpty { problem = "Write a message first."; return }
        busy = true; problem = ""
        Task {
            do {
                try await Site.send(account.key, thread: talk.id, text: words, name: UserDefaults.standard.string(forKey: "firstName") ?? "")
                reply = ""
                Haptic.done()
                await account.loadInbox()
            } catch { problem = error.localizedDescription }
            busy = false
        }
    }

    // Blocking asks twice, because it cannot be undone from this screen.
    private func close(_ talk: Conversation, _ action: String) {
        if sure != action { sure = action; return }
        Task {
            try? await Site.mark(account.key, thread: talk.id, action: action)
            await account.loadInbox()
            dismiss()
        }
    }
}

struct Bubble: View {
    let line: Message
    var body: some View {
        HStack {
            if line.mine { Spacer(minLength: 40) }
            VStack(alignment: .leading, spacing: 3) {
                Text(line.text).font(.body).foregroundColor(line.mine ? .white : Look.ink).textSelection(.enabled)
                Text(Site.ago(line.ts)).font(.caption2).foregroundColor(line.mine ? .white.opacity(0.8) : Look.soft)
            }
            .padding(.vertical, 8).padding(.horizontal, 12)
            .background(line.mine ? Look.green : Color.white)
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous).stroke(line.mine ? Color.clear : Look.line, lineWidth: 1))
            if !line.mine { Spacer(minLength: 40) }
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
