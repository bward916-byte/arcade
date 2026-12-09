import SwiftUI
import Charts

// What the weather is like, month by month. The numbers and the words come from the site with the guide.
struct GuideWeather: Codable {
    let months: [String]
    let hi: [Double]
    let lo: [Double]
    let lines: [[String]]
    let note: String

    // Everything a search for "cold" or "wind" should find this card by.
    var searchText: String {
        "weather temperature cold hot heat wind rain frost climate month winter summer " + lines.map { $0.joined(separator: " ") }.joined(separator: " ")
    }
}

struct WeatherSection: View {
    let weather: GuideWeather

    private struct MonthPoint: Identifiable {
        let id: Int
        let month: String
        let hi: Double
        let lo: Double
    }

    private var points: [MonthPoint] {
        let n = min(weather.months.count, min(weather.hi.count, weather.lo.count))
        return (0..<n).map { MonthPoint(id: $0, month: weather.months[$0], hi: weather.hi[$0], lo: weather.lo[$0]) }
    }

    private let warm = Color(red: 0.76, green: 0.34, blue: 0.10)
    private let cool = Color(red: 0.18, green: 0.44, blue: 0.62)

    var body: some View {
        Section {
            Chart(points) { p in
                AreaMark(x: .value("Month", p.month), yStart: .value("Low", p.lo), yEnd: .value("High", p.hi))
                    .foregroundStyle(warm.opacity(0.12))
                LineMark(x: .value("Month", p.month), y: .value("High", p.hi), series: .value("Kind", "High"))
                    .foregroundStyle(warm)
                PointMark(x: .value("Month", p.month), y: .value("High", p.hi))
                    .foregroundStyle(warm)
                    .annotation(position: .top, spacing: 2) { Text(String(Int(p.hi))).font(.caption2.weight(.bold)) }
                LineMark(x: .value("Month", p.month), y: .value("Low", p.lo), series: .value("Kind", "Low"))
                    .foregroundStyle(cool)
                PointMark(x: .value("Month", p.month), y: .value("Low", p.lo))
                    .foregroundStyle(cool)
                    .annotation(position: .bottom, spacing: 2) { Text(String(Int(p.lo))).font(.caption2.weight(.bold)) }
            }
            .chartYScale(domain: 30...125)
            .frame(height: 220)
            .accessibilityLabel("Average high and low temperature for each month")
            Text("Orange is the average afternoon high and blue the average overnight low, in °F. The camping season is November to March.")
                .font(.footnote)
            ForEach(weather.lines, id: \.self) { line in
                if line.count >= 2 {
                    (Text(line[0] + ": ").bold() + Text(line[1])).font(.subheadline)
                }
            }
        } header: {
            Text("What the weather is like")
        } footer: {
            Text(weather.note)
        }
    }
}
