import SwiftUI
import WidgetKit

// What today is for. The week runs the same way it does in the app, Sunday first.
struct Glance: TimelineEntry {
    let date: Date
    var title = "Jami's Gym"
    var symbol = "figure.strengthtraining.traditional"

    private static let week: [(String, String)] = [
        ("Yoga", "figure.yoga"), ("Total Body", "figure.cross.training"), ("Booty", "figure.step.training"),
        ("Cardio Core", "figure.highintensity.intervaltraining"), ("Arms, Abs & Booty", "figure.mixed.cardio"),
        ("Leg Day", "figure.strengthtraining.functional"), ("Cardio Flow", "figure.dance"),
    ]

    static func read(at date: Date) -> Glance {
        let day = week[(Calendar.current.component(.weekday, from: date) - 1) % week.count]
        return Glance(date: date, title: day.0, symbol: day.1)
    }
}

struct GlanceSource: TimelineProvider {
    func placeholder(in context: Context) -> Glance { Glance.read(at: Date()) }

    func getSnapshot(in context: Context, completion: @escaping (Glance) -> Void) {
        completion(context.isPreview ? Glance.read(at: Date()) : Glance.read(at: Date()))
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
                    Image(systemName: entry.symbol)
                        .font(.system(size: 30, weight: .bold))
                        .foregroundColor(accent)
                    Spacer()
                }
                Spacer(minLength: 0)
                Text("TODAY")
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
                Image(systemName: entry.symbol).font(.system(size: 22, weight: .bold))
                VStack(alignment: .leading, spacing: 0) {
                    Text(entry.title).font(.system(size: 16, weight: .heavy, design: .rounded)).lineLimit(1)
                    Text("Today's workout")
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
        .description("What today is for.")
        .supportedFamilies([.systemSmall, .accessoryRectangular])
    }
}
