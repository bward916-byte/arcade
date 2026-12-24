import SwiftUI

// Blythe wants to know: one question only a local can answer, in the feed every few days. It stays for that day, and the next time it is a different one.
// The same questions and the same timing as the website.
struct AskCard: View {
    @EnvironmentObject var store: Store
    @EnvironmentObject var account: Account
    @State private var ask: AskLocal?
    @State private var writing = false

    var body: some View {
        Group {
            if let a = ask {
                Card {
                    Tag(words: "Blythe wants to know", symbol: "questionmark.bubble.fill", color: Look.clay)
                    Text(verbatim: Spanish.on && !a.spanish.isEmpty ? a.spanish : a.question).font(.headline).foregroundColor(Look.ink).fixedSize(horizontal: false, vertical: true)
                    Button { Haptic.tap(); writing = true } label: {
                        HStack { Image(systemName: "hand.raised.fill"); Text("I know") }.frame(maxWidth: .infinity)
                    }
                    .buttonStyle(MainButton())
                }
                .sheet(isPresented: $writing) { AskForm(ask: a) { ask = nil } }
            } else { CardWait() }
        }
        .task(id: store.asks.count) { await pick() }
    }

    private func pick() async {
        if store.asks.isEmpty { return }
#if DEBUG
        if ["ask", "askform"].contains(Demo.screen) { ask = store.asks.first; return }
#endif
        // Nothing shows until it is known what has been answered.
        guard let done = try? await Site.answered(account.key) else { return }
        let left = store.asks.filter { !done.contains($0.item) }
        let kept = UserDefaults.standard
        let today = Int((Date().timeIntervalSince1970 + Double(TimeZone.current.secondsFromGMT())) / 86400), last = kept.integer(forKey: "askDay")
        if last == today { ask = left.first { $0.item == kept.string(forKey: "askItem") }; return }
        if today - last < 3 { ask = nil; return }
        var seen = kept.stringArray(forKey: "askSeen") ?? []
        var fresh = left.filter { !seen.contains($0.item) }
        if fresh.isEmpty { fresh = left; seen = [] }
        guard let next = fresh.randomElement() else { return }
        kept.set(today, forKey: "askDay"); kept.set(next.item, forKey: "askItem"); kept.set(seen + [next.item], forKey: "askSeen")
        ask = next
    }
}

// The answer form. It asks for a sign-in and a name first when there is none.
struct AskForm: View {
    let ask: AskLocal
    let sent: () -> Void
    @EnvironmentObject var account: Account
    @Environment(\.dismiss) private var dismiss
    @State private var words = ""
    @State private var name = ""
    @State private var needsName = false
    @State private var fix = true
    @State private var busy = false
    @State private var done = false
    @State private var problem = ""

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 12) {
                    Text(verbatim: Spanish.on && !ask.spanish.isEmpty ? ask.spanish : ask.question).font(.title3.weight(.bold)).foregroundColor(Look.ink).fixedSize(horizontal: false, vertical: true)
                    if done {
                        Card {
                            Label("Thank you. It shows on the New to Blythe page once it has been checked.", systemImage: "checkmark.circle.fill").font(.headline).foregroundColor(Look.green)
                            Button { dismiss(); sent() } label: { Text("Close").frame(maxWidth: .infinity) }.buttonStyle(MainButton())
                        }
                    } else if !signedIn {
                        Text("Sign in first, so neighbors know who is answering. Your email is never shown.").font(.subheadline).foregroundColor(Look.soft)
                        SignInView()
                    } else {
                        Card {
                            if needsName {
                                Text("The name neighbors see").font(.subheadline.weight(.semibold)).foregroundColor(Look.ink)
                                TextField("", text: $name).warmField().autocorrectionDisabled().accessibilityLabel("The name neighbors see")
                            }
                            Text("Your answer").font(.subheadline.weight(.semibold)).foregroundColor(Look.ink)
                            TextEditor(text: $words)
                                .frame(minHeight: 130).padding(6)
                                .scrollContentBackground(.hidden).background(Color.white).clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                                .overlay(RoundedRectangle(cornerRadius: 10, style: .continuous).stroke(Look.line, lineWidth: 1))
                                .accessibilityLabel("Your answer")
                            Toggle(isOn: $fix) { Text("Fix my spelling, capital letters and punctuation").font(.subheadline).foregroundColor(Look.ink) }.tint(Look.green)
                            Text("Business names and places help most. Every answer is checked before it shows. Please leave out home addresses, private phone numbers and full names.").font(.footnote).foregroundColor(Look.soft)
                            if !problem.isEmpty { Text(verbatim: problem).font(.footnote).foregroundColor(.red) }
                            Button { send() } label: { Text(busy ? "Sending…" : "Send my answer").frame(maxWidth: .infinity) }.buttonStyle(MainButton()).disabled(busy)
                        }
                    }
                }
                .padding(16)
            }
            .background(Look.page.ignoresSafeArea())
            .navigationTitle("Blythe wants to know")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .navigationBarTrailing) { Button("Cancel") { dismiss() }.buttonStyle(SoftButton()) } }
        }
        .task(id: account.key) {
            if account.key.isEmpty { return }
            if let known = try? await Site.alias(account.key) { needsName = known.isEmpty }
        }
    }

    private var signedIn: Bool {
#if DEBUG
        if Demo.screen == "askform" { return true }
#endif
        return account.signedIn
    }

    private func send() {
        let text = words.trimmingCharacters(in: .whitespacesAndNewlines), pick = name.trimmingCharacters(in: .whitespacesAndNewlines)
        if needsName && (pick.count < 2 || pick.count > 24) { problem = Spanish.say("Pick a name 2 to 24 letters long."); return }
        if text.count < 3 { problem = Spanish.say("Write your answer first."); return }
        if text.count > 800 { problem = Spanish.say("Please keep it under 800 letters."); return }
        busy = true; problem = ""
        Task {
            do {
                if needsName { _ = try await Site.alias(account.key, set: pick); needsName = false }
                try await Site.answer(account.key, ask, text: text, asTyped: !fix)
                Haptic.done(); done = true
            } catch { problem = error.localizedDescription }
            busy = false
        }
    }
}
