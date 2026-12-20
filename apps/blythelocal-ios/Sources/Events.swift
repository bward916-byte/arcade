import SwiftUI

// The next 30 days, a day at a time.
struct EventsView: View {
    @EnvironmentObject var store: Store
    @State private var showAdd = false

    var body: some View {
        let items = store.calendar
        let days = Array(Set(items.map { $0.day })).sorted()
        Page {
            Banner(title: "Events", line: "The next 30 days, garage sales included", symbol: "calendar", color: Color(red: 0.75, green: 0.09, blue: 0.36), photo: "events")
            Button { showAdd = true } label: {
                HStack { Image(systemName: "plus.circle.fill"); Text("Add a game, fundraiser, meeting or class") }.frame(maxWidth: .infinity)
            }
            .buttonStyle(MainButton())
            if items.isEmpty {
                if store.loading { LoadingCards() }
                else { ListNote(symbol: "calendar", words: "Nothing on the calendar yet. Add the first event.") }
            }
            ForEach(days, id: \.self) { day in
                Text((day == Site.today() ? "Today · " : "") + Site.niceDay(day)).font(.subheadline.weight(.bold)).foregroundColor(Look.green).padding(.top, 6)
                ForEach(items.filter { $0.day == day }) { item in EventCard(item: item).riseIn() }
            }
        }
        .navigationTitle("")
        .navigationBarTitleDisplayMode(.inline)
        .sheet(isPresented: $showAdd) { AddEventView() }
        .task { await store.load() }
        .refreshable { await store.load(force: true) }
    }
}

struct EventCard: View {
    let item: EventItem
    var canReport = true
    @State private var showFlyer = false
    var body: some View {
        Card {
            HStack(alignment: .top, spacing: 12) {
                DateLeaf(day: item.day)
                VStack(alignment: .leading, spacing: 5) {
                    Tag(words: item.tag, color: item.tag == "Garage sale" ? Color(red: 0.71, green: 0.33, blue: 0.04) : Look.green)
                    Text(item.title).font(.headline).foregroundColor(Look.ink).fixedSize(horizontal: false, vertical: true)
                    let line = [item.when, item.place].filter { !$0.isEmpty }.joined(separator: " · ")
                    if !line.isEmpty { Text(line).font(.subheadline).foregroundColor(Look.ink) }
                    if !item.text.isEmpty { Text(item.text).font(.subheadline).foregroundColor(Look.soft) }
                    if item.canMessage { SendMessageButton(title: item.title, event: item.id) }
                    if item.posted && canReport { ReportButton { try await Site.report(kind: "meetups", id: item.id) } }
                }
            }
            if !item.flyer.isEmpty || item.link.hasPrefix("https://") {
                HStack(spacing: 8) {
                    if !item.flyer.isEmpty {
                        Button { Haptic.tap(); showFlyer = true } label: { HStack { Image(systemName: "doc.richtext.fill"); Text("See the flyer") }.frame(maxWidth: .infinity) }.buttonStyle(MainButton())
                    }
                    if let u = URL(string: item.link), item.link.hasPrefix("https://") {
                        Link(destination: u) { Text("City page").frame(maxWidth: .infinity) }.buttonStyle(SoftButton())
                    }
                }
            }
        }
        .sheet(isPresented: $showFlyer) { FlyerSheet(title: item.title, number: item.flyer) }
    }
}

// The city's flyer for an event, shown in the app.
struct FlyerSheet: View {
    let title: String
    let number: String
    @Environment(\.dismiss) private var dismiss
    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Text(title).font(.headline).foregroundColor(Look.ink).lineLimit(2)
                Spacer()
                Button { dismiss() } label: {
                    Image(systemName: "xmark").font(.subheadline.weight(.bold)).foregroundColor(Look.ink).frame(width: 34, height: 34).background(Look.line).clipShape(Circle())
                }
                .accessibilityLabel("Close")
            }
            .padding(14)
            WebPage(address: Site.base.absoluteString + "/api/flyer/" + number)
        }
        .background(Look.page.ignoresSafeArea())
        .presentationDetents([.large])
    }
}

// A little calendar page with the month and the day.
struct DateLeaf: View {
    let day: String
    var body: some View {
        let date = Site.date(day) ?? Date()
        VStack(spacing: 0) {
            Text(part(date, "MMM").uppercased()).font(.system(size: 11, weight: .bold)).foregroundColor(.white)
                .frame(maxWidth: .infinity).padding(.vertical, 2).background(Color(red: 0.73, green: 0.11, blue: 0.11))
            Text(part(date, "d")).font(.system(size: 22, weight: .bold)).foregroundColor(Look.ink).padding(.vertical, 4)
        }
        .frame(width: 50)
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 9, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 9, style: .continuous).stroke(Look.line, lineWidth: 1))
    }
    private func part(_ date: Date, _ format: String) -> String {
        let f = DateFormatter()
        f.locale = Locale(identifier: "en_US")
        f.timeZone = TimeZone(identifier: "America/Los_Angeles")
        f.dateFormat = format
        return f.string(from: date)
    }
}

// Adding an event in two short steps. No sign-in needed; it shows to everyone once it has been checked.
struct AddEventView: View {
    @EnvironmentObject var account: Account
    @Environment(\.dismiss) private var dismiss
    @State private var step = 0
    @State private var title = ""
    @State private var day = Date()
    @State private var time = ""
    @State private var place = ""
    @State private var details = ""
    @AppStorage("firstName") private var name = ""
    // Whether a name was already known when the form opened. Typing one must not swap the box away mid-word.
    @State private var hadName = !(UserDefaults.standard.string(forKey: "firstName") ?? "").isEmpty
    @State private var problem = ""
    @State private var wrong = ""
    @State private var busy = false
    @State private var done = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 12) {
                    if !account.signedIn {
                        Text("Sign in first, so neighbors can message you here. Your email is never shown.").font(.subheadline).foregroundColor(Look.soft)
                        SignInView()
                    } else if done {
                        ListNote(symbol: "checkmark.circle.fill", words: "Added. It shows to others once it has been checked.")
                        Button { dismiss() } label: { Text("Done").frame(maxWidth: .infinity) }.buttonStyle(MainButton())
                    } else {
                        StepDots(step: step, of: 2)
                        Card {
                            if step == 0 {
                                box("What it is", "title", $title)
                                Text("Like: Yellow Jackets home game, or Library story time").font(.footnote).foregroundColor(Look.soft)
                                DatePicker("Day", selection: $day, in: Date()..., displayedComponents: .date).font(.subheadline.weight(.semibold)).warmRow()
                                box("Time", "time", $time)
                                Text("Like: 6 pm").font(.footnote).foregroundColor(Look.soft)
                            } else {
                                box("Where", "place", $place)
                                Text("Details: cost, what to bring (optional)").font(.subheadline.weight(.semibold)).foregroundColor(Look.ink)
                                TextEditor(text: $details)
                                    .frame(minHeight: 80).padding(6)
                                    .scrollContentBackground(.hidden).background(Color.white).clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                                    .overlay(RoundedRectangle(cornerRadius: 10, style: .continuous).stroke(wrong == "details" ? Color.red : Look.line, lineWidth: wrong == "details" ? 2 : 1))
                                    .accessibilityLabel("Details, optional")
                                if account.signedIn && hadName {
                                    Text("Posting as \(name)").font(.footnote).foregroundColor(Look.soft)
                                } else {
                                    box("Posted by (optional)", "name", $name)
                                }
                            }
                            if !problem.isEmpty { Text(problem).font(.footnote).foregroundColor(.red) }
                        }
                        HStack(spacing: 10) {
                            if step == 1 {
                                Button { problem = ""; wrong = ""; withAnimation { step = 0 } } label: { HStack { Image(systemName: "chevron.left"); Text("Back") } }.buttonStyle(SoftButton())
                            }
                            Spacer()
                            if step == 0 {
                                Button { next() } label: { HStack { Text("Next"); Image(systemName: "chevron.right") } }.buttonStyle(MainButton())
                            } else {
                                Button { add() } label: { HStack { Image(systemName: "checkmark"); Text(busy ? "Adding…" : "Add it") } }.buttonStyle(MainButton()).disabled(busy)
                            }
                        }
                    }
                }
                .padding(16)
            }
            .background(Look.page.ignoresSafeArea())
            .navigationTitle("Add an event")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) { Button("Cancel") { dismiss() }.buttonStyle(SoftButton()) }
            }
        }
    }

    // A labelled box; it turns red when it is the one that needs fixing.
    private func box(_ label: String, _ key: String, _ value: Binding<String>) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(label).font(.subheadline.weight(.semibold)).foregroundColor(Look.ink)
            TextField("", text: value).warmField().accessibilityLabel(label)
                .overlay(RoundedRectangle(cornerRadius: 10, style: .continuous).stroke(wrong == key ? Color.red : Color.clear, lineWidth: 2))
        }
    }

    private func next() {
        problem = ""; wrong = ""
        let t = title.trimmingCharacters(in: .whitespacesAndNewlines)
        if t.count < 3 || t.count > 80 { wrong = "title"; problem = "Say what it is in 3 to 80 letters."; return }
        if time.trimmingCharacters(in: .whitespacesAndNewlines).count < 2 { wrong = "time"; problem = "Say what time it starts."; return }
        Haptic.tap()
        withAnimation { step = 1 }
    }

    private func add() {
        problem = ""; wrong = ""
        let spot = place.trimmingCharacters(in: .whitespacesAndNewlines)
        if spot.count < 2 { wrong = "place"; problem = "Say where it is."; return }
        if details.count > 400 { wrong = "details"; problem = "Keep the details under 400 letters."; return }
        busy = true
        let first = name.trimmingCharacters(in: .whitespacesAndNewlines)
        Account.keepName(first)
        UserDefaults.standard.set(first, forKey: "firstName")
        let fields: [String: Any] = ["title": title.trimmingCharacters(in: .whitespacesAndNewlines), "day": Site.dayString(day), "when": time.trimmingCharacters(in: .whitespacesAndNewlines),
                                     "where": spot, "text": details.trimmingCharacters(in: .whitespacesAndNewlines), "name": first, "mkey": account.key]
        Task {
            do { try await Site.addEvent(fields); Haptic.done(); done = true }
            catch { problem = error.localizedDescription }
            busy = false
        }
    }
}
