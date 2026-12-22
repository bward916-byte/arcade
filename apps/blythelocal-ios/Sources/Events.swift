import SwiftUI

// One calendar for everything with a date: the city calendars, events found in public documents, what neighbors add
// and dated events gathered from organizers. A month grid on top marks the days with something on; the list under it shows that month.
struct EventsView: View {
    @EnvironmentObject var store: Store
    @State private var showAdd = false
    @State private var month = ""

    var body: some View {
        let items = store.calendar
        let months = Self.months()
        let shown = month.isEmpty ? months[0] : month
        let inMonth = items.filter { $0.day.hasPrefix(shown) }
        let days = Array(Set(inMonth.map { $0.day })).sorted()
        ScrollViewReader { proxy in
            Page {
                Banner(title: "Calendar", line: "Everything with a date, in one place", symbol: "calendar", color: Color(red: 0.75, green: 0.09, blue: 0.36), photo: "events")
                Button { showAdd = true } label: {
                    HStack { Image(systemName: "plus.circle.fill"); Text("Add a game, fundraiser, meeting or class") }.frame(maxWidth: .infinity)
                }
                .buttonStyle(MainButton())
                MonthGrid(month: shown, months: months, counts: Dictionary(grouping: items, by: { $0.day }).mapValues { $0.count },
                          pick: { m in withAnimation(.easeOut(duration: 0.2)) { month = m } },
                          jump: { day in withAnimation(.easeOut(duration: 0.3)) { proxy.scrollTo("day-" + day, anchor: .top) } })
                if inMonth.isEmpty {
                    if store.loading && items.isEmpty { LoadingCards() }
                    else {
                        ListNote(symbol: "calendar", words: Self.monthName(shown) == "" ? "Nothing listed yet." : "Nothing listed for " + Self.monthName(shown) + " yet.")
                        if let later = months.drop(while: { $0 <= shown }).first(where: { m in items.contains { $0.day.hasPrefix(m) } }) {
                            Button { withAnimation(.easeOut(duration: 0.2)) { month = later } } label: {
                                Text("Go to " + Self.monthName(later) + " (\(items.filter { $0.day.hasPrefix(later) }.count))").frame(maxWidth: .infinity)
                            }
                            .buttonStyle(MainButton())
                        }
                    }
                }
                ForEach(days, id: \.self) { day in
                    Text((day == Site.today() ? "Today · " : "") + Site.niceDay(day)).font(.subheadline.weight(.bold)).foregroundColor(Look.green).padding(.top, 6).id("day-" + day)
                    ForEach(inMonth.filter { $0.day == day }) { item in EventCard(item: item).riseIn() }
                }
            }
        }
        .navigationTitle("")
        .navigationBarTitleDisplayMode(.inline)
        .sheet(isPresented: $showAdd) { AddEventView() }
        .task { await store.load() }
        .refreshable { await store.load(force: true) }
    }

    // This month and the eleven after it, as yyyy-MM. Counted from today's date in Blythe, so a phone on Arizona time does not open on last month.
    static func months() -> [String] {
        let parts = Site.today().split(separator: "-").compactMap { Int($0) }
        guard parts.count == 3 else { return [String(Site.today().prefix(7))] }
        return (0..<12).map { n in let m = parts[1] - 1 + n; return String(format: "%04d-%02d", parts[0] + m / 12, m % 12 + 1) }
    }
    static func monthName(_ ym: String, year: Bool = false) -> String {
        guard let d = Site.date(ym + "-15") else { return "" }
        let f = DateFormatter(); f.locale = Locale.current; f.setLocalizedDateFormatFromTemplate(year ? "MMMMyyyy" : "MMMM")
        return f.string(from: d)
    }
}

// The month on a grid: round arrow buttons either side of its name, the days under the weekday letters,
// and a dot on each day that has something on. Tapping such a day scrolls to it in the list.
struct MonthGrid: View {
    let month: String
    let months: [String]
    let counts: [String: Int]
    let pick: (String) -> Void
    let jump: (String) -> Void
    private let cols = Array(repeating: GridItem(.flexible(), spacing: 4), count: 7)

    var body: some View {
        let at = months.firstIndex(of: month) ?? 0
        let today = Site.today()
        VStack(spacing: 8) {
            HStack {
                arrow("chevron.left", enabled: at > 0) { pick(months[at - 1]) }.accessibilityLabel("Earlier month")
                Text(EventsView.monthName(month, year: true)).font(.headline).foregroundColor(Look.ink).frame(maxWidth: .infinity)
                arrow("chevron.right", enabled: at < months.count - 1) { pick(months[at + 1]) }.accessibilityLabel("Later month")
            }
            LazyVGrid(columns: cols, spacing: 4) {
                ForEach(Array(["S", "M", "T", "W", "T", "F", "S"].enumerated()), id: \.offset) { _, w in
                    Text(verbatim: w).font(.caption2.weight(.bold)).foregroundColor(Look.soft)
                }
                ForEach(cells(), id: \.self) { day in
                    if day.hasPrefix("blank") { Color.clear.frame(height: 40) }
                    else { dayCell(day, today: today) }
                }
            }
        }
        .padding(12)
        .background(Look.card)
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous).stroke(Look.line, lineWidth: 1))
    }

    private func arrow(_ symbol: String, enabled: Bool, _ go: @escaping () -> Void) -> some View {
        Button { Haptic.tap(); go() } label: {
            Image(systemName: symbol).font(.headline.weight(.bold)).foregroundColor(.white)
                .frame(width: 42, height: 42).background(Circle().fill(Look.green))
        }
        .buttonStyle(.plain).disabled(!enabled).opacity(enabled ? 1 : 0.28)
    }

    private func dayCell(_ day: String, today: String) -> some View {
        let has = counts[day] ?? 0
        let past = day < today
        return Button { Haptic.tap(); jump(day) } label: {
            VStack(spacing: 3) {
                Text(verbatim: String(Int(day.suffix(2)) ?? 0)).font(.subheadline.weight(.semibold)).foregroundColor(Look.ink)
                Circle().fill(has > 0 ? Color(red: 0.75, green: 0.09, blue: 0.36) : .clear).frame(width: 6, height: 6)
            }
            .frame(maxWidth: .infinity, minHeight: 40)
            .background(RoundedRectangle(cornerRadius: 10, style: .continuous).fill(has > 0 ? Look.grey : .clear))
            .overlay(RoundedRectangle(cornerRadius: 10, style: .continuous).stroke(Look.green, lineWidth: day == today ? 2 : 0))
            .opacity(past ? 0.35 : 1)
        }
        .buttonStyle(.plain)
        .disabled(has == 0)
        .accessibilityLabel(Site.niceDay(day) + (has > 0 ? ", \(has) " + (has == 1 ? "event" : "events") : ""))
    }

    // Leading blanks for the weekday the month starts on, then each day as yyyy-MM-dd.
    private func cells() -> [String] {
        let cal = Calendar(identifier: .gregorian)
        guard let first = Site.date(month + "-01"), let range = cal.range(of: .day, in: .month, for: first) else { return [] }
        let lead = cal.component(.weekday, from: first) - 1
        return (0..<lead).map { "blank\($0)" } + range.map { month + "-" + String(format: "%02d", $0) }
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
                    if item.canMessage { MessageButton(title: item.title, event: item.id) }
                    if item.posted && canReport { ReportButton { try await Site.report(kind: "meetups", id: item.id) } }
                }
            }
            if !item.flyer.isEmpty || item.link.hasPrefix("https://") {
                HStack(spacing: 8) {
                    if !item.flyer.isEmpty {
                        Button { Haptic.tap(); showFlyer = true } label: { HStack { Image(systemName: "doc.richtext.fill"); Text("See the flyer") }.frame(maxWidth: .infinity) }.buttonStyle(MainButton())
                    }
                    if let u = URL(string: item.link), item.link.hasPrefix("https://") {
                        Link(destination: u) { Text("More details").frame(maxWidth: .infinity) }.buttonStyle(SoftButton())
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
    init() {
        // Words brought over from the post box. Events do not carry photos.
        if !Nav.carryText.isEmpty { _details = State(initialValue: String(Nav.carryText.prefix(400))) }
        Nav.carryText = ""; Nav.carryPhotos = []
    }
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
