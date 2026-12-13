import SwiftUI

// The next 30 days, a day at a time.
struct EventsView: View {
    @EnvironmentObject var store: Store

    var body: some View {
        let items = store.calendar
        let days = Array(Set(items.map { $0.day })).sorted()
        Page {
            Banner(title: "Events", line: "The next 30 days, garage sales included", symbol: "calendar", color: Color(red: 0.75, green: 0.09, blue: 0.36))
            if items.isEmpty {
                if store.loading { ProgressView().frame(maxWidth: .infinity).padding(30) }
                else { ListNote(symbol: "calendar", words: "Nothing on the calendar yet. Add an event on blythelocal.com.") }
            }
            ForEach(days, id: \.self) { day in
                Text((day == Site.today() ? "Today · " : "") + Site.niceDay(day)).font(.subheadline.weight(.bold)).foregroundColor(Look.green).padding(.top, 6)
                ForEach(items.filter { $0.day == day }) { item in EventCard(item: item) }
            }
        }
        .navigationTitle("")
        .navigationBarTitleDisplayMode(.inline)
        .task { await store.load() }
        .refreshable { await store.load(force: true) }
    }
}

struct EventCard: View {
    let item: EventItem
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
                }
            }
        }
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
