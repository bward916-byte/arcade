import SwiftUI

// Help for someone pulling in after dark. The words come from the site with the guide; the sky is worked out on the phone,
// so the whole page works with no signal.
struct GuideLate: Codable {
    struct Place: Codable, Hashable {
        let tag: String
        let kind: String          // info, ok or empty: the colour of the tag
        let name: String
        let text: String
        var map: String?          // where Directions goes
        var tel: String?
        var find: [String]?       // guide lists to open instead, such as "RV parks"
    }
    struct Step: Codable, Hashable {
        let head: String
        let text: String
    }
    let title: String
    let lead: String
    let spots: [Place]
    let open: [Place]
    let tonight: [Step]
    let morning: [Step]
}

// Sunset, the end of twilight and the moon, from the usual almanac formulas: good to a minute or two.
enum DesertSky {
    static let zone = TimeZone(identifier: "America/Phoenix")!

    static func dusk(_ now: Date) -> (set: Date, dark: Date) {
        let rad = Double.pi / 180, here = Region.current.centre
        var cal = Calendar(identifier: .gregorian)
        cal.timeZone = zone
        let d = cal.dateComponents([.year, .month, .day], from: now)
        var utc = Calendar(identifier: .gregorian)
        utc.timeZone = TimeZone(identifier: "UTC")!
        let day = utc.date(from: DateComponents(year: d.year, month: d.month, day: d.day)) ?? now
        let epoch = utc.date(from: DateComponents(year: 2000, month: 1, day: 1)) ?? now
        let n = (day.timeIntervalSince(epoch) / 86400).rounded()
        let j = n - here.longitude / 360 + 0.0009
        let m = (357.5291 + 0.98560028 * j).truncatingRemainder(dividingBy: 360)
        let c = 1.9148 * sin(m * rad) + 0.02 * sin(2 * m * rad)
        let l = (m + c + 282.9372).truncatingRemainder(dividingBy: 360)
        let noon = j + 0.0053 * sin(m * rad) - 0.0069 * sin(2 * l * rad)
        let dec = asin(sin(l * rad) * sin(23.44 * rad))
        func sinks(to altitude: Double) -> Date {
            let h = acos((sin(altitude * rad) - sin(here.latitude * rad) * sin(dec)) / (cos(here.latitude * rad) * cos(dec))) / rad
            return epoch.addingTimeInterval(43200 + (noon + h / 360) * 86400)
        }
        return (sinks(to: -0.833), sinks(to: -6))
    }

    // How much of the moon is lit, 0 to 100, and whether it is growing.
    static func moon(_ now: Date) -> (lit: Int, growing: Bool) {
        let newMoon = 947_182_440.0        // January 6, 2000, 18:14 UTC
        let age = ((now.timeIntervalSince1970 - newMoon) / 86400).truncatingRemainder(dividingBy: 29.530589)
        return (Int(((1 - cos(age / 29.530589 * 2 * Double.pi)) * 50).rounded()), age < 14.765)
    }

    static func clock(_ date: Date) -> String {
        let f = DateFormatter()
        f.timeZone = zone
        f.locale = Locale(identifier: "en_US")
        f.dateFormat = "h:mm a"
        return f.string(from: date)
    }

    static func month(_ date: Date) -> String {
        let f = DateFormatter()
        f.timeZone = zone
        f.locale = Locale(identifier: "en_US")
        f.dateFormat = "MMM"
        return f.string(from: date)
    }
}

// A rig rolling in at night, its headlights on the road, with a neighbour's campfire and tonight's real moon.
struct LateArt: View {
    @Environment(\.accessibilityReduceMotion) private var still
    @State private var began = Date()

    var body: some View {
        TimelineView(.animation(minimumInterval: 1 / 30, paused: still)) { time in
            Canvas { ctx, size in
                LateArt.paint(ctx, size, still ? 60 : time.date.timeIntervalSince(began), DesertSky.moon(Date()))
            }
        }
        .frame(height: 150)
        .accessibilityHidden(true)
    }

    private static func paint(_ ctx: GraphicsContext, _ size: CGSize, _ t: Double, _ moon: (lit: Int, growing: Bool)) {
        let w = Double(size.width), h = Double(size.height)
        let sky = Gradient(colors: [Color(red: 0.06, green: 0.10, blue: 0.23), Color(red: 0.20, green: 0.22, blue: 0.42), Color(red: 0.42, green: 0.29, blue: 0.45)])
        ctx.fill(Path(CGRect(origin: .zero, size: size)), with: .linearGradient(sky, startPoint: .zero, endPoint: CGPoint(x: 0, y: h)))
        for i in 0..<34 {
            var star = ctx
            star.opacity = 0.35 + 0.6 * (0.5 + 0.5 * sin(t * 1.2 + Double(i) * 1.9))
            let r: Double = i % 5 == 0 ? 1.5 : 0.9
            let sx = Double(i * 173 % 900) / 900 * w, sy = 6 + Double(i * 61 % 92) / 190 * h
            star.fill(Path(ellipseIn: CGRect(x: sx, y: sy, width: r * 2, height: r * 2)), with: .color(.white))
        }

        // The moon: a dark disc, then the lit part, right side first while it grows.
        let cx = w * 0.72, cy = h * 0.23, r = 14.0
        ctx.fill(Path(ellipseIn: CGRect(x: cx - r, y: cy - r, width: r * 2, height: r * 2)), with: .color(Color(red: 0.23, green: 0.26, blue: 0.44)))
        let side = moon.growing ? 1.0 : -1.0, bulge = Double(moon.lit) / 50 - 1
        var lit = Path()
        for i in 0...24 {
            let a = Double(i) / 24 * Double.pi
            let p = CGPoint(x: cx + side * r * sin(a), y: cy - r * cos(a))
            if i == 0 { lit.move(to: p) } else { lit.addLine(to: p) }
        }
        for i in stride(from: 24, through: 0, by: -1) {
            let a = Double(i) / 24 * Double.pi
            lit.addLine(to: CGPoint(x: cx - side * r * bulge * sin(a), y: cy - r * cos(a)))
        }
        lit.closeSubpath()
        ctx.fill(lit, with: .color(Color(red: 0.97, green: 0.94, blue: 0.81)))

        func ground(_ points: [(Double, Double)], _ color: Color) {
            var p = Path()
            p.move(to: CGPoint(x: 0, y: h))
            for q in points { p.addLine(to: CGPoint(x: w * q.0, y: h * q.1)) }
            p.addLine(to: CGPoint(x: w, y: h))
            p.closeSubpath()
            ctx.fill(p, with: .color(color))
        }
        ground([(0, 0.67), (0.10, 0.49), (0.18, 0.59), (0.30, 0.36), (0.42, 0.60), (0.55, 0.46), (0.68, 0.64), (0.80, 0.43), (0.92, 0.61), (1, 0.49)], Color(red: 0.14, green: 0.16, blue: 0.30))
        ground([(0, 0.78), (0.25, 0.73), (0.5, 0.75), (0.75, 0.73), (1, 0.70)], Color(red: 0.29, green: 0.23, blue: 0.27))
        let road = h * 0.93
        ctx.fill(Path(CGRect(x: 0, y: road - 3, width: w, height: 9)), with: .color(Color(red: 0.17, green: 0.15, blue: 0.20)))

        func saguaro(_ x: Double, _ foot: Double, _ k: Double) {
            var p = Path()
            p.move(to: CGPoint(x: x, y: foot)); p.addLine(to: CGPoint(x: x, y: foot - 50 * k))
            p.move(to: CGPoint(x: x, y: foot - 18 * k)); p.addLine(to: CGPoint(x: x - 13 * k, y: foot - 18 * k)); p.addLine(to: CGPoint(x: x - 13 * k, y: foot - 34 * k))
            p.move(to: CGPoint(x: x, y: foot - 26 * k)); p.addLine(to: CGPoint(x: x + 13 * k, y: foot - 26 * k)); p.addLine(to: CGPoint(x: x + 13 * k, y: foot - 42 * k))
            ctx.stroke(p, with: .color(Color(red: 0.05, green: 0.08, blue: 0.15)), style: StrokeStyle(lineWidth: 7 * k, lineCap: .round, lineJoin: .round))
        }
        saguaro(w * 0.09, h * 0.80, 0.9)
        saguaro(w * 0.95, h * 0.78, 0.8)

        // The neighbour, already settled, and the fire.
        let nx = w * 0.74, ny = h * 0.79
        ctx.fill(Path(roundedRect: CGRect(x: nx, y: ny - 22, width: 40, height: 18), cornerRadius: 4), with: .color(Color(red: 0.85, green: 0.83, blue: 0.77)))
        for x in [6.0, 21.0] { ctx.fill(Path(CGRect(x: nx + x, y: ny - 18, width: 10, height: 7)), with: .color(Color(red: 1, green: 0.84, blue: 0.48))) }
        for x in [9.0, 31.0] { ctx.fill(Path(ellipseIn: CGRect(x: nx + x - 4, y: ny - 8, width: 8, height: 8)), with: .color(.black.opacity(0.85))) }
        let fx = nx + 56, fy = ny - 2, flick: Double = 1 + 0.14 * sin(t * 11) + 0.06 * sin(t * 23)
        ctx.fill(Path(ellipseIn: CGRect(x: fx - 24, y: fy - 28, width: 48, height: 40)),
                 with: .radialGradient(Gradient(colors: [Color.orange.opacity(0.55), .clear]), center: CGPoint(x: fx, y: fy - 8), startRadius: 1, endRadius: 24))
        var flame = Path()
        flame.move(to: CGPoint(x: fx - 6, y: fy))
        flame.addQuadCurve(to: CGPoint(x: fx, y: fy - 18 * flick), control: CGPoint(x: fx - 8, y: fy - 9))
        flame.addQuadCurve(to: CGPoint(x: fx + 6, y: fy), control: CGPoint(x: fx + 8, y: fy - 9))
        ctx.fill(flame, with: .color(Color(red: 1, green: 0.62, blue: 0.24)))

        // The rig: it rolls in over six seconds, slowing as it arrives.
        let go: Double = min(1, max(0, t / 6)), eased: Double = 1 - pow(1 - go, 3)
        let x: Double = -130 + (w * 0.22 + 130) * eased, y: Double = road
        var beam = Path()
        beam.move(to: CGPoint(x: x + 84, y: y - 11)); beam.addLine(to: CGPoint(x: x + 200, y: y - 24)); beam.addLine(to: CGPoint(x: x + 200, y: y + 2)); beam.closeSubpath()
        ctx.fill(beam, with: .linearGradient(Gradient(colors: [Color(red: 1, green: 0.91, blue: 0.66).opacity(0.7), .clear]), startPoint: CGPoint(x: x + 84, y: y), endPoint: CGPoint(x: x + 200, y: y)))
        var rig = Path()
        rig.move(to: CGPoint(x: x, y: y - 4)); rig.addLine(to: CGPoint(x: x, y: y - 36)); rig.addLine(to: CGPoint(x: x + 62, y: y - 36)); rig.addLine(to: CGPoint(x: x + 84, y: y - 16)); rig.addLine(to: CGPoint(x: x + 86, y: y - 4)); rig.closeSubpath()
        ctx.fill(rig, with: .color(Color(red: 0.96, green: 0.93, blue: 0.87)))
        ctx.fill(Path(CGRect(x: x, y: y - 14, width: 84, height: 5)), with: .color(Color(red: 0.76, green: 0.26, blue: 0.10)))
        for wx in [8.0, 30.0] { ctx.fill(Path(CGRect(x: x + wx, y: y - 30, width: 15, height: 10)), with: .color(Color(red: 1, green: 0.84, blue: 0.48))) }
        var glass = Path()
        glass.move(to: CGPoint(x: x + 57, y: y - 31)); glass.addLine(to: CGPoint(x: x + 63, y: y - 31)); glass.addLine(to: CGPoint(x: x + 75, y: y - 19)); glass.addLine(to: CGPoint(x: x + 57, y: y - 19)); glass.closeSubpath()
        ctx.fill(glass, with: .color(Color(red: 0.62, green: 0.78, blue: 0.85)))
        for wx in [18.0, 66.0] {
            ctx.fill(Path(ellipseIn: CGRect(x: x + wx - 7, y: y - 10, width: 14, height: 14)), with: .color(Color(red: 0.09, green: 0.07, blue: 0.11)))
            ctx.fill(Path(ellipseIn: CGRect(x: x + wx - 2.5, y: y - 5.5, width: 5, height: 5)), with: .color(.gray))
        }
    }
}

// The button on the guide's first page and in Camping.
struct LateButton: View {
    let tap: () -> Void
    var body: some View {
        Button(action: tap) {
            HStack(spacing: 14) {
                Image(systemName: "moon.stars.fill").font(.title2).foregroundColor(Color(red: 1, green: 0.84, blue: 0.48)).frame(width: 46, height: 46)
                    .background(Color(red: 0.06, green: 0.10, blue: 0.23)).clipShape(RoundedRectangle(cornerRadius: 12))
                VStack(alignment: .leading, spacing: 2) {
                    Text("Arriving late?").font(.headline)
                    Text("Where to go tonight, and what is open all night").font(.footnote).foregroundColor(.white.opacity(0.9)).multilineTextAlignment(.leading)
                }
                Spacer(minLength: 0)
                Image(systemName: "chevron.right").font(.footnote.weight(.semibold))
            }
            .padding(10).frame(maxWidth: .infinity)
            .background(Color(red: 0.20, green: 0.22, blue: 0.42)).foregroundColor(.white)
            .clipShape(RoundedRectangle(cornerRadius: 16))
        }
        .buttonStyle(.plain)
    }
}

struct LateView: View {
    let late: GuideLate
    var weather: GuideWeather?
    let find: (String) -> Void          // opens a guide list, such as "RV parks"
    @Environment(\.dismiss) private var dismiss

    private var low: Double? {
        guard let weather, let i = weather.months.firstIndex(of: DesertSky.month(Date())), i < weather.lo.count else { return nil }
        return weather.lo[i]
    }

    private func maps(_ place: String) -> URL? {
        let words = place.addingPercentEncoding(withAllowedCharacters: .alphanumerics) ?? place
        return URL(string: "https://maps.apple.com/?daddr=" + words)
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    LateArt()
                    VStack(alignment: .leading, spacing: 18) {
                        VStack(alignment: .leading, spacing: 6) {
                            Text(late.title).font(.system(size: 26, weight: .heavy, design: .rounded))
                            Text(late.lead).font(.subheadline.weight(.semibold))
                        }
                        facts
                        head("Where to go tonight")
                        ForEach(late.spots, id: \.self) { card($0) }
                        head("Open all night")
                        ForEach(late.open, id: \.self) { card($0) }
                        steps("Tonight", "moon.stars.fill", late.tonight)
                        steps("In the morning", "sun.max.fill", late.morning)
                        Button { dismiss(); DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) { LandAsk.go() } } label: { Label("Am I on BLM land?", systemImage: "location.fill") }
                            .buttonStyle(WideButton())
                        Button { dismiss(); DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) { find("") } } label: { Label("My GPS spot and emergency numbers", systemImage: "cross.case.fill") }
                            .buttonStyle(WideButton(tint: Theme.accent))
                    }
                    .padding(.horizontal, 16).padding(.bottom, 24)
                }
            }
            .background(Theme.page)
            .navigationTitle("Arriving late")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button { dismiss() } label: { Image(systemName: "xmark.circle.fill").font(.title2).foregroundStyle(.secondary) }.accessibilityLabel("Close")
                }
            }
        }
    }

    private func head(_ words: String) -> some View { Text(words).font(.title3.weight(.bold)) }

    private var facts: some View {
        let now = Date(), dusk = DesertSky.dusk(now), moon = DesertSky.moon(now)
        return LazyVGrid(columns: [GridItem(.flexible(), spacing: 10), GridItem(.flexible(), spacing: 10)], spacing: 10) {
            fact("sunset.fill", "Sunset today", DesertSky.clock(dusk.set))
            fact("moon.zzz.fill", "Dark by", DesertSky.clock(dusk.dark))
            fact("moon.fill", "Moon tonight", moon.lit < 8 ? "Almost none" : moon.lit > 92 ? "Full" : "\(moon.lit)% lit")
            if let low { fact("thermometer.low", "Usual low in " + DesertSky.month(now), String(format: "%.0f°F", low)) }
        }
    }

    private func fact(_ symbol: String, _ name: String, _ value: String) -> some View {
        HStack(spacing: 10) {
            Image(systemName: symbol).font(.title3).foregroundColor(Theme.primary).frame(width: 26)
            VStack(alignment: .leading, spacing: 1) {
                Text(name).font(.caption).foregroundColor(.secondary).lineLimit(1).minimumScaleFactor(0.8)
                Text(value).font(.subheadline.weight(.bold)).lineLimit(1).minimumScaleFactor(0.8)
            }
            Spacer(minLength: 0)
        }
        .padding(10)
        .background(Theme.card).clipShape(RoundedRectangle(cornerRadius: 12))
        .accessibilityElement(children: .combine)
    }

    private func card(_ place: GuideLate.Place) -> some View {
        let tint = place.kind == "ok" ? Color(red: 0.12, green: 0.48, blue: 0.22) : place.kind == "info" ? Theme.primary : Color.secondary
        return VStack(alignment: .leading, spacing: 8) {
            Text(place.tag).font(.caption.weight(.bold)).foregroundColor(tint).padding(.horizontal, 8).padding(.vertical, 4)
                .background(tint.opacity(0.12)).clipShape(RoundedRectangle(cornerRadius: 7))
            Text(place.name).font(.headline)
            Text(place.text).font(.subheadline).fixedSize(horizontal: false, vertical: true)
            HStack(spacing: 10) {
                if let map = place.map, let url = maps(map) {
                    Link(destination: url) { Label("Directions", systemImage: "arrow.triangle.turn.up.right.diamond.fill") }.buttonStyle(WideButton(tight: true))
                        .accessibilityLabel("Directions to " + place.name)
                }
                if let tel = place.tel, let url = URL(string: "tel:" + tel.filter { $0.isNumber }) {
                    Link(destination: url) { Label("Call", systemImage: "phone.fill") }.buttonStyle(WideButton(strong: false, tight: true))
                        .accessibilityLabel("Call " + place.name)
                }
                ForEach(place.find ?? [], id: \.self) { name in
                    Button { dismiss(); DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) { find(name) } } label: { Text(name) }
                        .buttonStyle(WideButton(strong: name == place.find?.first, tight: true))
                }
            }
        }
        .padding(14).frame(maxWidth: .infinity, alignment: .leading)
        .background(Theme.card).clipShape(RoundedRectangle(cornerRadius: 14))
    }

    private func steps(_ title: String, _ symbol: String, _ list: [GuideLate.Step]) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Label(title, systemImage: symbol).labelStyle(CenteredLabel()).font(.title3.weight(.bold))
            ForEach(Array(list.enumerated()), id: \.offset) { i, step in
                HStack(alignment: .top, spacing: 10) {
                    Text("\(i + 1)").font(.subheadline.weight(.bold)).foregroundColor(.white).frame(width: 26, height: 26).background(Theme.primary).clipShape(Circle())
                    (Text(step.head).fontWeight(.bold) + Text(" " + step.text)).font(.subheadline).fixedSize(horizontal: false, vertical: true)
                }
            }
        }
        .padding(14).frame(maxWidth: .infinity, alignment: .leading)
        .background(Theme.soft).clipShape(RoundedRectangle(cornerRadius: 14))
    }
}
