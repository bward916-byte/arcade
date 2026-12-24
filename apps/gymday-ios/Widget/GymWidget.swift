import SwiftUI
import WidgetKit

// What the app last wrote for the widget: the week's workouts, her streak, and the day she last finished one.
struct Glance: TimelineEntry {
    let date: Date
    var title = "Gym Day"
    var symbol = "figure.strengthtraining.traditional"
    var streak = 0
    var doneToday = false

    static func read(at date: Date) -> Glance {
        var out = Glance(date: date)
        guard let shared = UserDefaults(suiteName: "group.com.brianward.gymday") else { return out }
        let cal = Calendar.current
        let weekday = cal.component(.weekday, from: date) - 1
        if let titles = shared.stringArray(forKey: "widget.titles"), weekday < titles.count { out.title = titles[weekday] }
        if let symbols = shared.stringArray(forKey: "widget.symbols"), weekday < symbols.count { out.symbol = symbols[weekday] }
        let last = Date(timeIntervalSince1970: shared.double(forKey: "widget.lastDone"))
        out.doneToday = cal.isDate(last, inSameDayAs: date)
        // A streak only stands if she worked out today or yesterday.
        let gap = cal.dateComponents([.day], from: cal.startOfDay(for: last), to: cal.startOfDay(for: date)).day ?? 99
        out.streak = gap <= 1 ? shared.integer(forKey: "widget.streak") : 0
        return out
    }
}

struct GlanceSource: TimelineProvider {
    func placeholder(in context: Context) -> Glance { Glance(date: Date(), title: "Legs", streak: 3) }

    func getSnapshot(in context: Context, completion: @escaping (Glance) -> Void) {
        completion(context.isPreview ? Glance(date: Date(), title: "Legs", streak: 3) : Glance.read(at: Date()))
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<Glance>) -> Void) {
        // Now, and again at midnight when the day's workout changes.
        let now = Date()
        let cal = Calendar.current
        let midnight = cal.date(byAdding: .day, value: 1, to: cal.startOfDay(for: now)) ?? now.addingTimeInterval(86400)
        completion(Timeline(entries: [Glance.read(at: now), Glance.read(at: midnight)], policy: .after(midnight.addingTimeInterval(60))))
    }
}

struct GlanceView: View {
    @Environment(\.widgetFamily) private var family
    let entry: Glance
    private let accent = Color(red: 1.0, green: 0.42, blue: 0.21)
    private let page = Color(red: 0.06, green: 0.06, blue: 0.08)

    var body: some View {
        if #available(iOS 17.0, *) {
            content.containerBackground(for: .widget) { family == .systemSmall ? page : Color.clear }
        } else {
            content.padding(family == .systemSmall ? 14 : 0).background(family == .systemSmall ? page : Color.clear)
        }
    }

    @ViewBuilder
    private var content: some View {
        if family == .systemSmall {
            VStack(alignment: .leading, spacing: 4) {
                HStack {
                    Image(systemName: entry.doneToday ? "checkmark.circle.fill" : entry.symbol)
                        .font(.system(size: 26, weight: .bold))
                        .foregroundColor(accent)
                    Spacer()
                    if entry.streak > 0 {
                        Label("\(entry.streak)", systemImage: "flame.fill")
                            .font(.system(size: 15, weight: .heavy, design: .rounded))
                            .foregroundColor(.white)
                    }
                }
                Spacer(minLength: 0)
                Text(entry.doneToday ? "DONE TODAY" : "TODAY")
                    .font(.system(size: 11, weight: .heavy, design: .rounded))
                    .foregroundColor(accent)
                Text(entry.title)
                    .font(.system(size: 22, weight: .heavy, design: .rounded))
                    .foregroundColor(.white)
                    .lineLimit(2)
                    .minimumScaleFactor(0.7)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
        } else {
            // The Lock Screen strip.
            HStack(spacing: 8) {
                Image(systemName: entry.doneToday ? "checkmark.circle.fill" : entry.symbol).font(.system(size: 22, weight: .bold))
                VStack(alignment: .leading, spacing: 0) {
                    Text(entry.title).font(.system(size: 16, weight: .heavy, design: .rounded)).lineLimit(1)
                    Text(entry.doneToday ? "Done today" : (entry.streak > 0 ? "\(entry.streak) day streak" : "Today's workout"))
                        .font(.system(size: 12, weight: .semibold))
                }
                Spacer(minLength: 0)
            }
        }
    }
}

@main
struct GymWidget: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: "today", provider: GlanceSource()) { entry in
            GlanceView(entry: entry)
        }
        .configurationDisplayName("Today's workout")
        .description("What today is for, and your streak.")
        .supportedFamilies([.systemSmall, .accessoryRectangular])
    }
}
