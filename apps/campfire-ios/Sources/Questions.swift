import SwiftUI
import UIKit

// One answer to a camper's question. An answer marked guide was matched from the guide by the AI check.
struct QAnswer: Identifiable {
    let id: String
    var text: String
    let name: String
    let ts: Double
    let guide: Bool
    let title: String
    var up: Int
    let said: Int
    let waiting: Bool   // not passed by the check yet, so only its poster sees it
}

struct Question: Identifiable {
    let id: String
    var text: String
    let name: String
    let ts: Double
    let edited: Bool
    let waiting: Bool
    var answers: [QAnswer]
}

// The private keys this phone was given for its own questions and answers, so their owner can edit or delete them with no account.
enum MyPosts {
    private static let keysName = "askKeys", thanksName = "askThanks"
    static func key(_ id: String) -> String? { (UserDefaults.standard.dictionary(forKey: keysName) as? [String: String])?[id] }
    static func allKeys() -> [String] { Array((UserDefaults.standard.dictionary(forKey: keysName) as? [String: String] ?? [:]).values) }
    static func keep(_ id: String, _ key: String) {
        var all = UserDefaults.standard.dictionary(forKey: keysName) as? [String: String] ?? [:]
        all[id] = key
        UserDefaults.standard.set(all, forKey: keysName)
    }
    static func thanked(_ id: String) -> Bool { (UserDefaults.standard.stringArray(forKey: thanksName) ?? []).contains(id) }
    static func keepThanks(_ id: String) {
        var all = UserDefaults.standard.stringArray(forKey: thanksName) ?? []
        all.append(id)
        UserDefaults.standard.set(Array(all.suffix(500)), forKey: thanksName)
    }
}

// Ask a question, see what the guide already says, and answer other campers. No account needed.
struct QuestionsView: View {
    @EnvironmentObject private var guide: GuideStore
    @State private var rows: [Question] = []
    @State private var loaded = false
    @State private var failed = false
    @State private var show: String
    // The "A camper is asking" strip opens this with only the questions that still need an answer.
    init(startOpen: Bool = false) { _show = State(initialValue: startOpen ? "open" : "all") }
    @State private var asking = ""
    @AppStorage("askName") private var name = ""
    @AppStorage("askEmail") private var email = ""
    @ObservedObject private var account = TrackAccount.shared
    @State private var deleting: [String] = []     // question, answer and key of the post about to be deleted
    @State private var sending = false
    @State private var askTerms = false
    @State private var reported = false
    @State private var afterTerms: (() -> Void)?
    @State private var note = ""
    @State private var drafts: [String: String] = [:]   // an answer being typed, by question
    @State private var editing = ""                      // id of the question or answer being edited
    @State private var editText = ""
    @AppStorage(Hidden.name) private var hiddenRaw = ""
    @State private var backEmail = ""                    // getting back into posts made on another device
    @State private var backCode = ""
    @State private var backNote = ""
    @State private var backSent = false

    // Everything except what this phone's owner reported.
    private var visible: [Question] {
        rows.filter { !Hidden.has(hiddenRaw, $0.id) }.map { q in
            var copy = q
            copy.answers = q.answers.filter { !Hidden.has(hiddenRaw, $0.id) }
            return copy
        }
    }
    private var waiting: [Question] { visible.filter { $0.answers.isEmpty } }
    private var done: [Question] { visible.filter { !$0.answers.isEmpty } }
    private var shown: [Question] { show == "open" ? waiting : show == "done" ? done : waiting + done }

    // Guide entries that share words with what is being typed.
    private var matches: [GuideCard] {
        let skip: Set<String> = ["where", "what", "when", "does", "anyone", "know", "there", "have", "with", "that", "this", "from", "about", "quartzsite", "havasu", "yuma", "good", "best", "need", "find", "near", "area", "town", "place", "can", "the", "and", "for", "are", "any", "you", "get", "buy", "how", "who"]
        let words = asking.lowercased().split(whereSeparator: { !$0.isLetter && !$0.isNumber }).map(String.init).filter { $0.count >= 3 && !skip.contains($0) }
        guard !words.isEmpty, let data = guide.data else { return [] }
        var scored: [(Int, GuideCard)] = []
        for list in data.lists {
            for card in list.cards {
                let title = card.title.lowercased(), text = card.text.lowercased()
                var score = 0
                for w in words { score += (title.contains(w) ? 3 : 0) + (text.contains(w) ? 1 : 0) }
                if score >= 3 { scored.append((score, card)) }
            }
        }
        return scored.sorted { $0.0 > $1.0 }.prefix(3).map { $0.1 }
    }

    var body: some View {
        List {
            Section {
                TextField("", text: $asking, axis: .vertical).labeled("Your question", hint: "Like: Where can I fill propane on a Sunday?").lineLimit(2...4)
                ForEach(matches, id: \.self) { card in
                    DisclosureGroup {
                        Text(CampWords.linked(card.text)).font(.subheadline)
                    } label: {
                        Label(card.title, systemImage: "book").font(.subheadline.weight(.semibold))
                    }
                }
                TextField("", text: $name).labeled("Your first name or camp (optional)")
                AccountBox(why: "Optional here: sign in to change your posts from another phone.")
                TermsLine(verb: "asking or answering")
                Button(sending ? "Posting…" : "Ask campers") {
                    UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
                    Terms.check(&afterTerms, &askTerms) { ask() }
                }.buttonStyle(WideButton()).disabled(sending)
                if !note.isEmpty { Text(note).font(.footnote).foregroundColor(.secondary) }
            } header: {
                Text("Ask a question")
            } footer: {
                Text("You can edit or delete your posts from this phone. Signing in is optional, and lets you do that from another phone too.")
            }

            if !account.signedIn { Section {
                DisclosureGroup("Posted from another device?") {
                    Text("If you gave an email when you posted, enter it here. We send a code that lets this phone edit and delete those posts.").font(.footnote).foregroundColor(.secondary)
                    TextField("", text: $backEmail).labeled("Your email").keyboardType(.emailAddress).textInputAutocapitalization(.never).autocorrectionDisabled()
                    Button("Email me a code") { sendCode() }.buttonStyle(WideButton())
                    if backSent {
                        TextField("", text: $backCode).labeled("6-digit code from the email").keyboardType(.numberPad).textContentType(.oneTimeCode)
                            .onChange(of: backCode) { typed in if typed.trimmingCharacters(in: .whitespaces).count == 6 { useCode() } }
                        Button("Unlock my posts") { useCode() }.buttonStyle(WideButton())
                    }
                    if !backNote.isEmpty { Text(backNote).font(.footnote).foregroundColor(.secondary) }
                }
                .font(.subheadline)
            }
            }

            Section {
                Picker("Show", selection: $show) {
                    Text("All \(visible.count)").tag("all")
                    Text("Needs an answer \(waiting.count)").tag("open")
                    Text("Answered \(done.count)").tag("done")
                }
                .pickerStyle(.segmented)
                if !waiting.isEmpty && show != "done" {
                    Text(waiting.count == 1 ? "1 question needs an answer. Can you help?" : "\(waiting.count) questions need an answer. Can you help?")
                        .font(.subheadline.weight(.semibold)).foregroundColor(Theme.accent)
                }
                if !loaded {
                    if failed { Text("Questions need a signal to load. Pull down to try again.").foregroundColor(.secondary) }
                    else { ProgressView().frame(maxWidth: .infinity) }
                } else if visible.isEmpty {
                    Text("No questions yet. Be the first.").foregroundColor(.secondary)
                }
            }
            .listRowBackground(Color.clear)

            ForEach(shown) { q in
                Section {
                    DisclosureGroup {
                        Text(byline(q)).font(.footnote).foregroundColor(.secondary)
                        if q.waiting { Text("Only you can see this until a quick check passes it.").font(.footnote).italic().foregroundColor(.secondary) }
                        mine(question: q.id, answer: "", text: q.text, joined: false)
                        reportButton(question: q.id, answer: "")
                        ForEach(ordered(q.answers)) { a in
                            VStack(alignment: .leading, spacing: 6) {
                                if a.guide { Text("From the guide: " + a.title).font(.subheadline.weight(.semibold)).foregroundColor(Theme.primary) }
                                Text(CampWords.linked(a.text)).font(.subheadline).textSelection(.enabled)
                                Text(byline(a)).font(.footnote).foregroundColor(.secondary)
                                if a.waiting { Text("Only you can see this until a quick check passes it.").font(.footnote).italic().foregroundColor(.secondary) }
                                Button {
                                    thank(q.id, a.id)
                                } label: {
                                    Label(thanksLabel(a), systemImage: MyPosts.thanked(a.id) ? "hand.thumbsup.fill" : "hand.thumbsup")
                                }
                                .buttonStyle(.borderless).font(.footnote)
                                .disabled(MyPosts.thanked(a.id))
                                if !a.guide { mine(question: q.id, answer: a.id, text: a.text, joined: a.said > 1) }
                                if !a.guide { reportButton(question: q.id, answer: a.id) }
                            }
                            .padding(.vertical, 2)
                        }
                        TextField("", text: Binding(get: { drafts[q.id] ?? "" }, set: { drafts[q.id] = $0 }), axis: .vertical).labeled("Know the answer? Share it.").lineLimit(1...4)
                        Button("Answer") { Terms.check(&afterTerms, &askTerms) { answer(q.id) } }.buttonStyle(WideButton())
                    } label: {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(q.text).font(.subheadline.weight(.semibold))
                            if q.answers.isEmpty {
                                Text("Needs an answer").font(.caption.weight(.bold)).padding(.horizontal, 8).padding(.vertical, 3)
                                    .background(Theme.accent).foregroundColor(.white).clipShape(Capsule())
                            } else {
                                Text(countLabel(q)).font(.caption).foregroundColor(.secondary)
                            }
                        }
                    }
                }
            }
        }
        .listStyle(.insetGrouped)
        .scrollContentBackground(.hidden)
        .background(Theme.page)
        .navigationTitle("Questions")
        .alert("Reported", isPresented: $reported) {
            Button("OK", role: .cancel) { }
        } message: {
            Text("Thank you. The owner has been told and will look at it within 24 hours. It is hidden on this phone now.")
        }
            .termsGate($askTerms, $afterTerms)
            .confirmationDialog("Delete this post? This cannot be undone.", isPresented: Binding(get: { deleting.count == 3 }, set: { if !$0 { deleting = [] } }), titleVisibility: .visible) {
                Button("Delete it", role: .destructive) { if deleting.count == 3 { change(deleting[0], deleting[1], deleting[2], "delete", "") }; deleting = [] }
                Button("Keep it", role: .cancel) { deleting = [] }
            }
            .toolbar { ToolbarItemGroup(placement: .keyboard) { Spacer(); Button("Done") { UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil) } } }
        .navigationBarTitleDisplayMode(.inline)
        .task(id: account.key) {
            // signed in: posts made with this email on another phone can be changed here too
            if account.signedIn, let all = await Site.mine() { for (id, key) in all.questions { MyPosts.keep(id, key) } }
            await load()
        }
        .refreshable { await load() }
    }

    // Small pieces of text, worked out here so the screen layout above stays simple.
    private func byline(_ q: Question) -> String {
        let who = q.name.isEmpty ? "A camper" : q.name
        return who + " · " + Site.ago(q.ts) + (q.edited ? " · edited" : "")
    }
    private func byline(_ a: QAnswer) -> String {
        var who = a.name.isEmpty ? "A camper" : a.name
        if a.guide { who = "Matched by the AI check" } else if a.said > 1 { who = String(a.said) + " campers said this" }
        return who + " · " + Site.ago(a.ts)
    }
    private func thanksLabel(_ a: QAnswer) -> String { a.up > 0 ? "Thanks · " + String(a.up) : "Thanks" }
    private func countLabel(_ q: Question) -> String { q.answers.count == 1 ? "1 answer" : String(q.answers.count) + " answers" }
    // Most-thanked answers first, then oldest first.
    private func ordered(_ answers: [QAnswer]) -> [QAnswer] {
        answers.sorted { x, y in x.up != y.up ? x.up > y.up : x.ts < y.ts }
    }

    // Edit and Delete, shown only on this phone's own posts.
    @ViewBuilder
    private func mine(question: String, answer: String, text: String, joined: Bool) -> some View {
        let id = answer.isEmpty ? question : answer
        if let key = MyPosts.key(id), !joined {
            if editing == id {
                TextField("", text: $editText, axis: .vertical).labeled("Your words").lineLimit(1...5)
                HStack {
                    Button("Save") { change(question, answer, key, "edit", editText) }.buttonStyle(WideButton(strong: false, compact: true))
                    Spacer()
                    Button("Cancel") { editing = "" }.buttonStyle(WideButton(strong: false, compact: true))
                }
            } else {
                HStack {
                    Text("Yours").font(.footnote).foregroundColor(.secondary)
                    Spacer()
                    Button("Edit") { editText = text; editing = id }.buttonStyle(WideButton(strong: false, compact: true))
                    Button("Delete", role: .destructive) { deleting = [question, answer, key] }.buttonStyle(WideButton(strong: false, danger: true, compact: true))
                }
                .font(.footnote)
            }
        }
    }

    // Report, shown on other people's posts. It tells the owner and hides the post on this phone.
    @ViewBuilder
    private func reportButton(question: String, answer: String) -> some View {
        let id = answer.isEmpty ? question : answer
        if MyPosts.key(id) == nil {
            Button(role: .destructive) {
                Hidden.add(id)
                note = "Reported, and hidden on this phone. Thank you."
                reported = true
                Task { await Site.report(question: question, answer: answer) }
            } label: {
                Label("Report", systemImage: "flag")
            }
            .buttonStyle(.borderless).font(.footnote)
        }
    }

    private func sendCode() {
        let e = backEmail.trimmingCharacters(in: .whitespaces)
        if e.isEmpty { return }
        backSent = true
        backNote = "If posts were made with that address, a code is on its way. Check your inbox, spam and Promotions."
        Task { await Site.recoverCode(email: e) }
    }

    private func useCode() {
        let e = backEmail.trimmingCharacters(in: .whitespaces), c = backCode.trimmingCharacters(in: .whitespaces)
        if c.isEmpty { return }
        Task {
            do {
                let keys = try await Site.recoverKeys(email: e, code: c)
                for (id, key) in keys { MyPosts.keep(id, key) }
                email = e
                backCode = ""
                backSent = false
                backNote = String(keys.count) + " of your posts can now be edited here."
                await load()
            } catch let error as SiteError { backNote = error.message }
            catch { backNote = "That code did not work. Check it, or ask for a new one." }
        }
    }

    private func load() async {
        do { rows = try await Site.questions(); failed = false; loaded = true }
        catch { failed = true }
    }

    private func ask() {
        let text = asking.trimmingCharacters(in: .whitespacesAndNewlines)
        if text.count < 8 { note = "Write a few more words so campers know what you need."; return }
        sending = true
        note = ""
        Task {
            do {
                let made = try await Site.ask(text: text, name: name, email: account.signedIn ? account.email : email)
                MyPosts.keep(made.id, made.key)
                asking = ""
                note = "Posted. You can see it now; other campers will see it after a quick check."
                await load()
            } catch let error as SiteError { note = error.message }
            catch { note = "That did not post. Check your signal and try again." }
            sending = false
        }
    }

    private func answer(_ qid: String) {
        let text = (drafts[qid] ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
        if text.count < 2 { return }
        Task {
            do {
                let made = try await Site.answer(question: qid, text: text, name: name, email: account.signedIn ? account.email : email)
                MyPosts.keep(made.id, made.key)
                drafts[qid] = ""
                await load()
            } catch let error as SiteError { note = error.message }
            catch { note = "That did not post. Check your signal and try again." }
        }
    }

    private func thank(_ qid: String, _ aid: String) {
        Task {
            if (try? await Site.thanks(question: qid, answer: aid)) != nil {
                MyPosts.keepThanks(aid)
                await load()
            }
        }
    }

    private func change(_ qid: String, _ aid: String, _ key: String, _ action: String, _ text: String) {
        Task {
            do {
                try await Site.mine(question: qid, answer: aid, key: key, action: action, text: text.trimmingCharacters(in: .whitespacesAndNewlines))
                editing = ""
                await load()
            } catch let error as SiteError { note = error.message }
            catch { note = "That did not save. Try again." }
        }
    }
}
