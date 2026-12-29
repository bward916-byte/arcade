import SwiftUI
import UIKit

// The valley today, as a grid of small tiles: each shows its main number and opens the full story when tapped.
// Every number comes straight from the agency that measures it, or from the website's own server.

struct DashDetail: Identifiable {
    let id = UUID()
    let title: String
    let symbol: String
    let colors: [Color]
    var lines: [String]
    var source: String
    var link: URL?
}

@MainActor
final class Dash: ObservableObject {
    struct Tile: Identifiable {
        let id: String
        let title: String
        let symbol: String
        let colors: [Color]
        var big = "…"
        var small = ""
        var alert = false
        var detail: DashDetail?
    }
    @Published var tiles: [String: Tile] = [:]
    private var loadedAt = Date.distantPast
    nonisolated static let order = ["wx", "wind", "gas", "river", "air", "sky", "border", "bird", "fire", "quake", "drive"]

    init() {
        let base: [(String, String, String, [Color])] = [
            ("wx", "Weather", "sun.max.fill", [Color(red: 1.0, green: 0.86, blue: 0.45), Color(red: 0.98, green: 0.65, blue: 0.20)]),
            ("wind", "Wind", "wind", [Color(red: 0.80, green: 0.90, blue: 0.95), Color(red: 0.18, green: 0.44, blue: 0.54)]),
            ("gas", "Gas", "fuelpump.fill", [Color(red: 0.55, green: 0.85, blue: 0.62), Color(red: 0.13, green: 0.55, blue: 0.30)]),
            ("river", "River", "water.waves", [Color(red: 0.55, green: 0.80, blue: 0.95), Color(red: 0.12, green: 0.43, blue: 0.70)]),
            ("air", "Air", "wind", [Color(red: 0.78, green: 0.86, blue: 0.92), Color(red: 0.33, green: 0.47, blue: 0.58)]),
            ("sky", "Tonight", "moon.stars.fill", [Color(red: 0.25, green: 0.20, blue: 0.50), Color(red: 0.08, green: 0.10, blue: 0.25)]),
            ("border", "Los Algodones", "flag.fill", [Color(red: 0.92, green: 0.80, blue: 0.62), Color(red: 0.60, green: 0.38, blue: 0.18)]),
            ("bird", "Wildlife", "bird.fill", [Color(red: 0.70, green: 0.86, blue: 0.58), Color(red: 0.25, green: 0.48, blue: 0.20)]),
            ("fire", "Fires", "flame.fill", [Color(red: 1.0, green: 0.72, blue: 0.50), Color(red: 0.80, green: 0.26, blue: 0.10)]),
            ("quake", "Quakes", "waveform.path.ecg", [Color(red: 0.80, green: 0.74, blue: 0.92), Color(red: 0.40, green: 0.28, blue: 0.62)]),
            ("drive", "Drive times", "car.fill", [Color(red: 0.55, green: 0.75, blue: 1.0), Color(red: 0.15, green: 0.39, blue: 0.92)])
        ]
        for (id, title, symbol, colors) in base { tiles[id] = Tile(id: id, title: title, symbol: symbol, colors: colors) }
        tiles["drive"]?.big = "Check"
        tiles["drive"]?.small = "Phoenix, LA, Yuma and more, with traffic"
    }

    private func set(_ id: String, _ big: String, _ small: String, alert: Bool = false, _ detail: DashDetail?) {
        guard var t = tiles[id] else { return }
        t.big = big; t.small = small; t.alert = alert; t.detail = detail
        tiles[id] = t
    }
    private func gone(_ id: String) { set(id, "—", "Not available right now", nil) }
    private func detail(_ id: String, _ lines: [String], _ source: String, _ link: String) -> DashDetail? {
        guard let t = tiles[id] else { return nil }
        return DashDetail(title: t.title, symbol: t.symbol, colors: t.colors, lines: lines, source: source, link: URL(string: link))
    }

    func load(weather: ValleyNow, force: Bool = false) async {
        if !force && Date().timeIntervalSince(loadedAt) < 300 { applyWeather(weather); return }
        loadedAt = Date()
        applyWeather(weather)
        sky()
        async let a: Void = gas()
        async let b: Void = river()
        async let c: Void = air()
        async let d: Void = border()
        async let e: Void = wildlife()
        async let f: Void = fires()
        async let g: Void = quakes()
        async let h: Void = wind()
        _ = await (a, b, c, d, e, f, g, h)
    }

    // Plain JSON from any address. Nil when it cannot be reached.
    nonisolated static func json(_ address: String, headers: [String: String] = [:]) async -> Any? {
        guard let url = URL(string: address) else { return nil }
        var req = URLRequest(url: url)
        req.timeoutInterval = 20
        req.setValue("BlytheLocal (info@blythelocal.com)", forHTTPHeaderField: "User-Agent")
        for (k, v) in headers { req.setValue(v, forHTTPHeaderField: k) }
        guard let (data, response) = try? await URLSession.shared.data(for: req), ((response as? HTTPURLResponse)?.statusCode ?? 0) < 300 else { return nil }
        return try? JSONSerialization.jsonObject(with: data)
    }
    nonisolated static func num(_ v: Any?) -> Double? {
        if let n = v as? NSNumber { return n.doubleValue }
        if let s = v as? String { return Double(s) }
        return nil
    }
    nonisolated static func comma(_ v: Double) -> String {
        let f = NumberFormatter(); f.numberStyle = .decimal; f.maximumFractionDigits = 0
        return f.string(from: NSNumber(value: v.rounded())) ?? String(Int(v))
    }
    // Miles and the compass direction from Blythe.
    nonisolated static func away(_ lat: Double, _ lon: Double) -> (Int, String) {
        let r = { (x: Double) in x * .pi / 180 }
        let la1 = r(33.61), lo1 = r(-114.6), la2 = r(lat), lo2 = r(lon)
        let a = pow(sin((la2 - la1) / 2), 2) + cos(la1) * cos(la2) * pow(sin((lo2 - lo1) / 2), 2)
        let miles = Int((3959 * 2 * asin(sqrt(a))).rounded())
        let deg = (atan2(sin(lo2 - lo1) * cos(la2), cos(la1) * sin(la2) - sin(la1) * cos(la2) * cos(lo2 - lo1)) * 180 / .pi + 360).truncatingRemainder(dividingBy: 360)
        let names = ["north", "northeast", "east", "southeast", "south", "southwest", "west", "northwest"]
        return (miles, names[Int((deg / 45).rounded()) % 8])
    }

    private func applyWeather(_ w: ValleyNow) {
        if let t = w.temp {
            var lines = ["\(t)°F at the Blythe airport" + (w.sky.isEmpty ? "." : ", " + w.sky.lowercased() + ".")]
            if let hi = w.high, let lo = w.low { lines.append("Last 24 hours: high \(hi)°, low \(lo)°.") }
            if let g = w.gust, g > 0 { lines.append("Strongest wind: \(g) mph.") }
            set("wx", "\(t)°", w.sky.isEmpty ? "Blythe airport" : w.sky, detail("wx", lines, "National Weather Service", "https://forecast.weather.gov/MapClick.php?lat=33.61&lon=-114.6"))
        }
    }

    // When it gets windy over the next five days, from the Weather Service forecast.
    private func wind() async {
        guard let w = await WindNow.load() else { gone("wind"); return }
        guard let n = w.next else {
            set("wind", "Calm", "No strong wind for 5 days", detail("wind", w.lines, "National Weather Service forecast", "https://forecast.weather.gov/MapClick.php?lat=33.61&lon=-114.6"))
            return
        }
        let strong = WindNow.strong(n)
        set("wind", strong ? "Windy" : "Breezy", w.name(n) + ", " + w.gustText, alert: strong, detail("wind", w.lines, "National Weather Service forecast", "https://forecast.weather.gov/MapClick.php?lat=33.61&lon=-114.6"))
    }

    private func gas() async {
        guard let j = await Self.json(Site.base.absoluteString + "/api/gas") as? [String: Any], let stations = j["stations"] as? [[String: Any]] else { gone("gas"); return }
        func price(_ s: [String: Any]) -> Double? { Self.num(((s["prices"] as? [String: Any])?["regular"] as? [String: Any])?["price"]) }
        func low(_ town: String) -> Double? { stations.filter { ($0["town"] as? String) == town }.compactMap(price).min() }
        guard let b = low("Blythe"), let e = low("Ehrenberg") else { set("gas", "Prices", "Blythe and Ehrenberg", nil); return }
        let diff = abs(b - e), cents = Int((diff * 100).rounded())
        let lines = stations.sorted { (price($0) ?? 99) < (price($1) ?? 99) }.compactMap { s -> String? in
            guard let p = price(s) else { return nil }
            return String(format: "$%.2f  ", p) + (s["name"] as? String ?? "") + ", " + (s["town"] as? String ?? "")
        }
        set("gas", cents >= 100 ? String(format: "$%.2f", diff) : "\(cents)¢", cents == 0 ? "same on both sides" : "less a gallon in " + (e < b ? "Ehrenberg" : "Blythe"),
            detail("gas", ["Cheapest regular: Blythe " + String(format: "$%.2f", b) + ", Ehrenberg " + String(format: "$%.2f", e) + "."] + lines, "Prices from Google Maps", "https://blythelocal.com/#gas"))
    }

    private func river() async {
        let j = await Self.json(Site.base.absoluteString + "/api/river") as? [String: Any]
        let parker = j?["parker"] as? [String: Any]
        let sites = j?["sites"] as? [[String: Any]] ?? []
        guard let now = Self.num(parker?["now"]) else { gone("river"); return }
        var lines = ["Parker Dam is releasing \(Self.comma(now)) cubic feet a second."]
        if let ago = Self.num(parker?["dayAgo"]) {
            let d = now - ago
            lines.append(abs(d) < 50 ? "About the same as a day ago." : (d > 0 ? "Up " : "Down ") + Self.comma(abs(d)) + " from a day ago.")
        }
        for s in sites {
            guard let flow = Self.num(s["flow"]) else { continue }
            var line = (s["name"] as? String ?? "") + ": " + Self.comma(flow) + " cfs"
            if let st = Self.num(s["stage"]) { line += String(format: ", level %.1f ft", st) }
            lines.append(line)
        }
        lines.append("From a boat, an Arizona or California fishing license works on the whole river, with the other state's Colorado River special use stamp. From shore, you need the license of the state you are standing in.")
        let bridge = sites.first { ($0["name"] as? String ?? "").contains("I-10") }
        let flow = Self.num(bridge?["flow"]) ?? now
        set("river", Self.comma(flow), bridge != nil ? "cu ft a second at the I-10 bridge" : "cu ft a second from Parker Dam", detail("river", lines, "Bureau of Reclamation", "https://www.usbr.gov/lc/region/g4000/riverops/FridayReport.html"))
    }

    private func air() async {
        async let q = Self.json("https://air-quality-api.open-meteo.com/v1/air-quality?latitude=33.61&longitude=-114.6&current=us_aqi,dust&timezone=America%2FLos_Angeles")
        async let al = Self.json("https://api.weather.gov/alerts/active?point=33.61,-114.6")
        let (qj, aj) = await (q, al)
        let cur = (qj as? [String: Any])?["current"] as? [String: Any]
        let alerts = ((aj as? [String: Any])?["features"] as? [[String: Any]])?.compactMap { $0["properties"] as? [String: Any] } ?? []
        var lines: [String] = []
        var big = "—", word = ""
        if let v = Self.num(cur?["us_aqi"]) {
            let n = Int(v.rounded())
            word = n <= 50 ? "Good" : n <= 100 ? "Moderate" : n <= 150 ? "Unhealthy for some" : n <= 200 ? "Unhealthy" : "Very unhealthy"
            big = "\(n) " + (word.split(separator: " ").first.map(String.init) ?? "")
            lines.append("Air quality about \(n), \(word.lowercased()). An estimate from a forecast model, not a monitor in town.")
        }
        for a in alerts { lines.append((a["event"] as? String ?? "") + ": " + (a["headline"] as? String ?? "")) }
        if alerts.isEmpty { lines.append("No weather alerts for Blythe right now: no dust, wind or heat warnings.") }
        if lines.isEmpty { gone("air"); return }
        set("air", big, alerts.first?["event"] as? String ?? "No weather alerts", alert: !alerts.isEmpty, detail("air", lines, "Open-Meteo (CAMS) and the National Weather Service", "https://forecast.weather.gov/MapClick.php?lat=33.61&lon=-114.6"))
    }

    // Sunset, sunrise and the moon, worked out on the phone for Blythe.
    private func sky() {
        let (rise, setAt) = Self.sun(Date())
        let (tomorrowRise, _) = Self.sun(Date().addingTimeInterval(86400))
        let clock = DateFormatter(); clock.timeZone = TimeZone(identifier: "America/Los_Angeles"); clock.dateFormat = "h:mm a"
        let lit = { (t: Date) -> Int in Int(((1 - cos(2 * .pi * Self.moon(t))) / 2 * 100).rounded()) }
        let names = ["New moon", "Waxing crescent", "First quarter", "Waxing gibbous", "Full moon", "Waning gibbous", "Last quarter", "Waning crescent"]
        let face = Int((Self.moon(setAt) * 8).rounded()) % 8
        var newAt = Date(), low = 2.0
        for h in stride(from: 0.0, to: 31 * 24, by: 3) {
            let t = Date().addingTimeInterval(h * 3600), f = (1 - cos(2 * .pi * Self.moon(t))) / 2
            if f < low { low = f; newAt = t }
        }
        let md = DateFormatter(); md.dateFormat = "MMM d"
        let dark = abs(newAt.timeIntervalSinceNow) < 3.5 * 86400
        let darkLine = dark ? "Tonight is one of the dark-sky nights around the new moon. Good for the Milky Way." :
            "Best nights for stars: " + md.string(from: newAt.addingTimeInterval(-3 * 86400)) + " to " + md.string(from: newAt.addingTimeInterval(3 * 86400)) + ", around the new moon on " + md.string(from: newAt) + "."
        _ = rise
        set("sky", clock.string(from: setAt).lowercased(), "sunset · moon \(lit(setAt))% lit" + (dark ? " · dark sky" : ""),
            detail("sky", [darkLine, names[face] + ", \(lit(setAt))% lit.", "Sunset " + clock.string(from: setAt).lowercased() + ", sunrise " + clock.string(from: tomorrowRise).lowercased() + "."], "Worked out on this phone for Blythe", "https://blythelocal.com/"))
    }
    nonisolated static func moon(_ t: Date) -> Double {
        let cycle = 29.530588853, start = Date(timeIntervalSince1970: 947182440) // Jan 6 2000 18:14 UTC, a new moon
        let days = t.timeIntervalSince(start) / 86400
        return (days.truncatingRemainder(dividingBy: cycle) + cycle).truncatingRemainder(dividingBy: cycle) / cycle
    }
    nonisolated static func sun(_ day: Date) -> (Date, Date) {
        var cal = Calendar(identifier: .gregorian); cal.timeZone = TimeZone(identifier: "America/Los_Angeles")!
        let n = Double(cal.ordinality(of: .day, in: .year, for: day) ?? 1)
        let lat = 33.61, lon = -114.6, lngHour = lon / 15, rad = Double.pi / 180
        func ut(_ rising: Bool) -> Double {
            let t = n + ((rising ? 6 : 18) - lngHour) / 24
            let m = 0.9856 * t - 3.289
            var l = m + 1.916 * sin(m * rad) + 0.020 * sin(2 * m * rad) + 282.634
            l = (l.truncatingRemainder(dividingBy: 360) + 360).truncatingRemainder(dividingBy: 360)
            var ra = atan(0.91764 * tan(l * rad)) / rad
            ra = (ra.truncatingRemainder(dividingBy: 360) + 360).truncatingRemainder(dividingBy: 360)
            ra += (floor(l / 90) * 90 - floor(ra / 90) * 90)
            ra /= 15
            let sinDec = 0.39782 * sin(l * rad), cosDec = cos(asin(sinDec))
            let cosH = (cos(90.833 * rad) - sinDec * sin(lat * rad)) / (cosDec * cos(lat * rad))
            var hh = acos(max(-1, min(1, cosH))) / rad
            if rising { hh = 360 - hh }
            hh /= 15
            let tt = hh + ra - 0.06571 * t - 6.622
            return ((tt - lngHour).truncatingRemainder(dividingBy: 24) + 24).truncatingRemainder(dividingBy: 24)
        }
        var utc = Calendar(identifier: .gregorian); utc.timeZone = TimeZone(identifier: "UTC")!
        let local = cal.dateComponents([.year, .month, .day], from: day)
        let midnight = utc.date(from: DateComponents(year: local.year, month: local.month, day: local.day)) ?? day
        var rise = midnight.addingTimeInterval(ut(true) * 3600), setAt = midnight.addingTimeInterval(ut(false) * 3600)
        if setAt < rise { setAt = setAt.addingTimeInterval(86400) }
        if rise.timeIntervalSince(midnight) > 86400 { rise = rise.addingTimeInterval(-86400) }
        return (rise, setAt)
    }

    private func border() async {
        guard let all = await Self.json("https://bwt.cbp.gov/api/bwtnew") as? [[String: Any]], let p = all.first(where: { ($0["port_number"] as? String) == "250201" }) else { gone("border"); return }
        func lane(_ group: String) -> String {
            let l = (p[group] as? [String: Any])?["standard_lanes"] as? [String: Any]
            let st = (l?["operational_status"] as? String ?? "").lowercased(), mins = l?["delay_minutes"] as? String ?? ""
            if st.contains("closed") { return "closed" }
            if st.contains("no delay") { return "no wait" }
            return mins.isEmpty ? "not reported" : mins + " min"
        }
        let car = lane("passenger_vehicle_lanes"), walk = lane("pedestrian_lanes")
        let when = ((p["pedestrian_lanes"] as? [String: Any])?["standard_lanes"] as? [String: Any])?["update_time"] as? String ?? ""
        set("border", car == "no wait" ? "No wait" : car, "driving · walking " + walk,
            detail("border", ["Back into the US at Andrade (Los Algodones): walking " + walk + ", driving " + car + ".", when.replacingOccurrences(of: "At ", with: "Updated "), "Open " + (p["hours"] as? String ?? "6 am to 10 pm") + ". Bring a passport or passport card."], "US Customs and Border Protection", "https://bwt.cbp.gov/details/250201/POV"))
    }

    private func wildlife() async {
        guard let j = await Self.json("https://api.inaturalist.org/v1/observations?lat=33.61&lng=-114.6&radius=30&order_by=observed_on&quality_grade=research&per_page=6&iconic_taxa=Aves,Mammalia,Reptilia,Amphibia") as? [String: Any],
              let rows = j["results"] as? [[String: Any]] else { gone("bird"); return }
        let seen: [(String, String, String)] = rows.compactMap { o in
            guard let t = o["taxon"] as? [String: Any] else { return nil }
            let name = t["preferred_common_name"] as? String ?? t["name"] as? String ?? ""
            var place = o["place_guess"] as? String ?? "nearby"
            for end in [", US", ", USA", ", United States"] where place.hasSuffix(end) { place = String(place.dropLast(end.count)) }
            return (name, place, o["observed_on"] as? String ?? "")
        }
        guard let first = seen.first else { gone("bird"); return }
        set("bird", first.0, (first.1.split(separator: ",").first.map(String.init) ?? "") + (seen.count > 1 ? " · \(seen.count - 1) more" : ""),
            detail("bird", seen.prefix(5).map { $0.0 + ", " + $0.1 + ", " + Site.niceDay($0.2) } + ["Sightings confirmed by other naturalists. The people who posted them are not shown."], "iNaturalist", "https://www.inaturalist.org/observations?lat=33.61&lng=-114.6&radius=30&quality_grade=research"))
    }

    private func fires() async {
        guard let j = await Self.json("https://services3.arcgis.com/T4QMspbfLg3qTGWY/arcgis/rest/services/WFIGS_Incident_Locations_Current/FeatureServer/0/query?where=IncidentTypeCategory%3D%27WF%27&geometry=-116.8%2C31.9%2C-112.4%2C35.3&geometryType=esriGeometryEnvelope&inSR=4326&spatialRel=esriSpatialRelIntersects&outFields=IncidentName,IncidentSize,PercentContained,POOState&returnGeometry=true&outSR=4326&f=json") as? [String: Any],
              let feats = j["features"] as? [[String: Any]] else { gone("fire"); return }
        let list: [(String, Int, String, String)] = feats.compactMap { f in
            guard let a = f["attributes"] as? [String: Any], let g = f["geometry"] as? [String: Any], let x = Self.num(g["x"]), let y = Self.num(g["y"]) else { return nil }
            let (mi, dir) = Self.away(y, x)
            if mi > 120 { return nil }
            var more = ""
            if let acres = Self.num(a["IncidentSize"]) { more += ", " + Self.comma(acres) + " acres" }
            if let pc = Self.num(a["PercentContained"]) { more += ", \(Int(pc))% contained" }
            return (a["IncidentName"] as? String ?? "Fire", mi, dir, more)
        }.sorted { $0.1 < $1.1 }
        if let near = list.first {
            set("fire", "\(list.count) active", near.0 + ", \(near.1) mi " + near.2, alert: true, detail("fire", list.map { $0.0 + " Fire, \($0.1) miles " + $0.2 + $0.3 }, "National Interagency Fire Center", "https://www.fire.ca.gov/incidents"))
        } else {
            set("fire", "None", "within 120 miles", detail("fire", ["No active wildfires reported within about 120 miles."], "National Interagency Fire Center", "https://www.nifc.gov/fire-information"))
        }
    }

    private func quakes() async {
        let start = Site.dayString(Date().addingTimeInterval(-30 * 86400))
        guard let j = await Self.json("https://earthquake.usgs.gov/fdsnws/event/1/query?format=geojson&latitude=33.61&longitude=-114.6&maxradiuskm=150&minmagnitude=2&orderby=time&starttime=" + start) as? [String: Any],
              let feats = j["features"] as? [[String: Any]] else { gone("quake"); return }
        let qs: [(Double, String, Double, Int, String)] = feats.compactMap { f in
            guard let p = f["properties"] as? [String: Any], let m = Self.num(p["mag"]), let c = (f["geometry"] as? [String: Any])?["coordinates"] as? [Any], c.count > 1,
                  let lon = Self.num(c[0]), let lat = Self.num(c[1]) else { return nil }
            let (mi, dir) = Self.away(lat, lon)
            return (m, p["place"] as? String ?? "", Self.num(p["time"]) ?? 0, mi, dir)
        }
        guard let big = qs.max(by: { $0.0 < $1.0 }) else {
            set("quake", "None", "magnitude 2+ in 30 days", detail("quake", ["No quakes of magnitude 2 or more within about 95 miles in the last 30 days."], "U.S. Geological Survey", "https://earthquake.usgs.gov/earthquakes/map/")); return
        }
        let md = DateFormatter(); md.dateFormat = "MMM d"
        set("quake", "\(qs.count)", String(format: "in 30 days · largest M%.1f", big.0),
            detail("quake", ["\(qs.count) quakes of magnitude 2 or more within about 95 miles in the last 30 days. Most are too small to feel."] + qs.prefix(8).map { String(format: "M%.1f ", $0.0) + $0.1 + ", " + md.string(from: Date(timeIntervalSince1970: $0.2 / 1000)) }, "U.S. Geological Survey", "https://earthquake.usgs.gov/earthquakes/map/"))
    }
}

// The grid of tiles on Home.
struct DashGrid: View {
    @EnvironmentObject var store: Store
    @EnvironmentObject var nav: Nav
    @StateObject private var dash = Dash()
    @State private var open: DashDetail?
    var title = "The valley today"
    var onRoute: ((Route) -> Void)? = nil

    init(title: String = "The valley today", onRoute: ((Route) -> Void)? = nil) {
        self.title = title
        self.onRoute = onRoute
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            if !title.isEmpty { Text(title).font(.title3.weight(.bold)).foregroundColor(Look.ink) }
            LazyVGrid(columns: [GridItem(.flexible(), spacing: 10), GridItem(.flexible(), spacing: 10)], spacing: 10) {
                ForEach(Array(Dash.order.enumerated()), id: \.element) { n, id in
                    if let t = dash.tiles[id] {
                        Button {
                            Haptic.tap()
                            if id == "drive" { if let go = onRoute { go(.roads) } else { nav.homePath.append(Route.roads) } } else if let d = t.detail { open = d }
                        } label: { DashTile(tile: t) }
                        .buttonStyle(PressStyle())
                        .riseIn(n)
                    }
                }
            }
            Text("Tap a tile for details and sources.").font(.caption).foregroundColor(Look.soft)
        }
        .task(id: store.valley.temp) { await dash.load(weather: store.valley) }
        .sheet(item: $open) { d in DashSheet(detail: d) }
    }
}

struct DashTile: View {
    let tile: Dash.Tile
    var body: some View {
        let dark = tile.id == "sky"
        VStack(alignment: .leading, spacing: 3) {
            HStack(spacing: 5) {
                Image(systemName: tile.symbol).font(.caption.weight(.bold))
                Text(tile.title.uppercased()).font(.caption2.weight(.heavy))
            }
            .foregroundColor(dark ? .white : tile.colors[1])
            Text(tile.big).font(.system(size: tile.id == "bird" ? 17 : 24, weight: .heavy)).foregroundColor(dark ? .white : (tile.alert && (tile.id == "fire" || tile.id == "wind") ? Color(red: 0.76, green: 0.25, blue: 0.05) : Look.ink))
                .lineLimit(tile.id == "bird" ? 2 : 1).minimumScaleFactor(0.6)
            Text(tile.small).font(.caption).foregroundColor(dark ? .white.opacity(0.85) : (tile.alert && tile.id == "air" ? .red : Look.soft)).lineLimit(2)
        }
        .padding(12)
        .frame(maxWidth: .infinity, minHeight: 104, alignment: .topLeading)
        .background(
            ZStack(alignment: .bottomTrailing) {
                LinearGradient(colors: dark ? tile.colors : [tile.colors[0].opacity(0.35), tile.colors[0].opacity(0.6)], startPoint: .topLeading, endPoint: .bottomTrailing)
                Image(systemName: tile.symbol).font(.system(size: 54, weight: .bold)).foregroundColor((dark ? Color.white : tile.colors[1]).opacity(0.10)).offset(x: 10, y: 10)
            }
        )
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        .accessibilityElement(children: .combine)
    }
}

struct DashSheet: View {
    let detail: DashDetail
    @Environment(\.dismiss) private var dismiss
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 12) {
                    HStack(spacing: 12) {
                        Image(systemName: detail.symbol).font(.system(size: 24, weight: .bold)).foregroundColor(.white)
                            .frame(width: 50, height: 50).background(LinearGradient(colors: [detail.colors[0], detail.colors[1]], startPoint: .topLeading, endPoint: .bottomTrailing))
                            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                        Text(detail.title).font(.title2.weight(.heavy)).foregroundColor(Look.ink)
                    }
                    ForEach(Array(detail.lines.enumerated()), id: \.offset) { _, line in
                        Text(line).font(.body).foregroundColor(Look.ink).fixedSize(horizontal: false, vertical: true)
                    }
                    if let link = detail.link {
                        Link(destination: link) { HStack { Text("From " + detail.source); Image(systemName: "arrow.up.right") }.frame(maxWidth: .infinity) }.buttonStyle(MainButton())
                    } else {
                        Text("From " + detail.source).font(.footnote).foregroundColor(Look.soft)
                    }
                }
                .padding(16)
            }
            .background(Look.page.ignoresSafeArea())
            .toolbar { ToolbarItem(placement: .navigationBarTrailing) { Button("Done") { dismiss() }.buttonStyle(SoftButton()) } }
        }
        .presentationDetents([.medium, .large])
    }
}

// ---------- Roads ----------

struct RoadsView: View {
    struct Drive: Identifiable { let id: String; let secs: Double; let usual: Double; let miles: Double }
    @State private var drives: [Drive] = []
    @State private var driveNote = ""
    @State private var checking = false
    @State private var grow = false
    @State private var closures: [[String: Any]] = []
    @State private var azEvents: [[String: Any]] = []
    @State private var azSigns: [[String: Any]] = []
    @State private var azCams: [[String: Any]] = []
    @State private var loaded = false

    private func mins(_ s: Double) -> String { let m = Int((s / 60).rounded()); return (m >= 60 ? "\(m / 60) hr " : "") + "\(m % 60) min" }
    private let icon: [String: String] = ["Phoenix": "🌵", "Palm Springs": "🌴", "Los Angeles": "🌆", "Yuma": "🌅", "Lake Havasu City": "🚤"]

    var body: some View {
        Page {
            Banner(title: "Roads", line: "Drive times, closures, signs and cameras", symbol: "car.fill", color: Color(red: 0.15, green: 0.39, blue: 0.92), photo: "roads")
            Card {
                HStack(spacing: 10) {
                    Image(systemName: "car.fill").font(.system(size: 20, weight: .bold)).foregroundColor(.white).frame(width: 42, height: 42)
                        .background(LinearGradient(colors: [Color(red: 0.15, green: 0.39, blue: 0.92), Color(red: 0.05, green: 0.65, blue: 0.91)], startPoint: .topLeading, endPoint: .bottomTrailing))
                        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                    VStack(alignment: .leading, spacing: 1) {
                        Text("Drive times from Blythe").font(.headline).foregroundColor(Look.ink)
                        Text(drives.isEmpty ? "With traffic right now" : "With traffic right now, from Google Maps").font(.caption).foregroundColor(Look.soft)
                    }
                }
                if drives.isEmpty {
                    Button { Task { await checkDrive() } } label: { HStack { Image(systemName: "speedometer"); Text(checking ? "Checking…" : "Check drive times") }.frame(maxWidth: .infinity) }
                        .buttonStyle(MainButton()).disabled(checking)
                    if !driveNote.isEmpty { Text(driveNote).font(.footnote).foregroundColor(.red) }
                } else {
                    let longest = drives.map(\.secs).max() ?? 1
                    ForEach(Array(drives.enumerated()), id: \.element.id) { n, d in
                        let late = d.secs - d.usual
                        let color: Color = late > 900 ? .red : late > 300 ? .orange : Color(red: 0.09, green: 0.64, blue: 0.29)
                        VStack(alignment: .leading, spacing: 6) {
                            HStack(spacing: 10) {
                                Text(icon[d.id] ?? "📍").font(.title3).frame(width: 36, height: 36).background(Look.grey).clipShape(Circle())
                                VStack(alignment: .leading, spacing: 1) {
                                    Text(d.id).font(.headline).foregroundColor(Look.ink)
                                    Text("\(Int(d.miles)) miles · " + (late > 300 ? "+" + mins(late) + " for traffic" : "traffic is normal")).font(.caption).foregroundColor(color)
                                }
                                Spacer()
                                Text(mins(d.secs)).font(.headline.weight(.heavy)).foregroundColor(Look.ink)
                            }
                            GeometryReader { geo in
                                ZStack(alignment: .leading) {
                                    Capsule().fill(Color(red: 0.23, green: 0.21, blue: 0.19))
                                    Capsule().fill(color.opacity(0.85)).frame(width: grow ? max(40, geo.size.width * d.secs / longest) : 0)
                                    Image(systemName: "car.side.fill").font(.system(size: 15)).foregroundColor(color)
                                        .offset(x: grow ? max(26, geo.size.width * d.secs / longest) - 14 : -4, y: -10)
                                }
                            }
                            .frame(height: 10).padding(.leading, 46).padding(.top, 8)
                            .animation(.spring(response: 1.1, dampingFraction: 0.85).delay(Double(n) * 0.08), value: grow)
                        }
                        .padding(.vertical, 4)
                    }
                }
            }
            SectionTitle(words: "California closures")
            if !loaded { LoadingCards(count: 2) }
            else if closures.isEmpty { Text("No Caltrans lane closures planned on I-10 near Blythe this week.").foregroundColor(Look.soft) }
            ForEach(Array(closures.prefix(20).enumerated()), id: \.offset) { _, c in
                let active = c["active"] as? Bool ?? false
                let dir = c["dir"] as? String ?? ""
                Card {
                    HStack(spacing: 10) {
                        RouteShield(route: c["route"] as? String ?? "")
                        VStack(alignment: .leading, spacing: 1) {
                            Text((c["route"] as? String ?? "") + (["North", "South", "East", "West"].contains(dir) ? " " + dir.lowercased() + "bound" : "")).font(.headline).foregroundColor(Look.ink)
                            HStack(spacing: 5) { if active { PulseDot() }; Text(active ? "Happening now" : "Coming up").font(.caption.weight(.bold)).foregroundColor(active ? .red : Look.soft) }
                        }
                        Spacer()
                        Image(systemName: "cone.fill").font(.title2).foregroundColor(.orange)
                    }
                    Text((c["from"] as? String ?? "") + ((c["to"] as? String ?? "").isEmpty || c["to"] as? String == c["from"] as? String ? "" : " to " + (c["to"] as? String ?? ""))).foregroundColor(Look.ink)
                    Text(((c["kind"] as? String) == "Full" ? "Full closure" : (c["lanes"] as? String ?? "") + " lanes closed") + ((c["work"] as? String).map { " · " + $0 } ?? "")).font(.footnote).foregroundColor(Look.soft)
                    ForEach((c["days"] as? [String] ?? []).prefix(5), id: \.self) { d in Text("• " + d).font(.footnote).foregroundColor(Look.ink) }
                }
            }
            SectionTitle(words: "Arizona side")
            if loaded && azEvents.isEmpty && azSigns.isEmpty { Text("No Arizona closures or crashes near Ehrenberg, Quartzsite or Parker right now.").foregroundColor(Look.soft) }
            ForEach(Array(azEvents.prefix(15).enumerated()), id: \.offset) { _, e in
                let crash = (e["type"] as? String ?? "").lowercased().contains("accident") || (e["type"] as? String ?? "").lowercased().contains("incident")
                let full = e["full"] as? Bool ?? false
                Card {
                    HStack(spacing: 10) {
                        RouteShield(route: e["road"] as? String ?? "")
                        VStack(alignment: .leading, spacing: 1) {
                            Text((e["road"] as? String ?? "") + " " + ((e["dir"] as? String ?? "") == "None" ? "" : (e["dir"] as? String ?? "").lowercased())).font(.headline).foregroundColor(Look.ink)
                            Text(full ? "Road closed" : crash ? "Crash or incident" : "Road work").font(.caption.weight(.bold)).foregroundColor(full || crash ? .red : Look.soft)
                        }
                        Spacer()
                        Image(systemName: crash ? "exclamationmark.triangle.fill" : "cone.fill").font(.title2).foregroundColor(crash ? .red : .orange)
                    }
                    Text(e["text"] as? String ?? "").font(.subheadline).foregroundColor(Look.ink)
                }
            }
            if !azSigns.isEmpty {
                Text("Arizona highway signs right now").font(.headline).foregroundColor(Look.ink)
                ForEach(Array(azSigns.enumerated()), id: \.offset) { _, g in
                    VStack(alignment: .leading, spacing: 4) {
                        Text((g["road"] as? String ?? "") + " · " + (g["name"] as? String ?? "")).font(.caption).foregroundColor(.gray)
                        ForEach(((g["msgs"] as? [String]) ?? []).flatMap { $0.components(separatedBy: .newlines) }.map { $0.trimmingCharacters(in: .whitespaces) }.filter { !$0.isEmpty }, id: \.self) { line in
                            Text(line.uppercased()).font(.system(.body, design: .monospaced).weight(.bold)).foregroundColor(Color(red: 1.0, green: 0.71, blue: 0.15))
                        }
                    }
                    .padding(14).frame(maxWidth: .infinity, alignment: .leading)
                    .background(Color(red: 0.08, green: 0.08, blue: 0.08)).clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                }
            }
            if !azCams.isEmpty {
                SectionTitle(words: "Arizona cameras")
                ForEach(Array(azCams.prefix(10).enumerated()), id: \.offset) { _, c in
                    if let u = URL(string: c["img"] as? String ?? "") {
                        Card { Text(c["name"] as? String ?? "").font(.headline).foregroundColor(Look.ink); WebPhoto(url: u, height: 200) }
                    }
                }
            }
            SectionTitle(words: "California cameras")
            RoadCameras()
            Text("California closures from Caltrans. Arizona from AZ511, the Arizona Department of Transportation. Drive times from Google Maps.").font(.caption).foregroundColor(Look.soft)
        }
        .navigationTitle("Roads")
        .navigationBarTitleDisplayMode(.inline)
        .task { await loadRoads() }
        .refreshable { await loadRoads() }
    }

    private func checkDrive() async {
        checking = true; driveNote = ""
        defer { checking = false }
        guard let j = await Dash.json(Site.base.absoluteString + "/api/drive") as? [String: Any], let rows = j["rows"] as? [[String: Any]] else {
            driveNote = "Drive times could not be checked. Try again in a few minutes."; return
        }
        drives = rows.compactMap { r in
            guard let to = r["to"] as? String, let s = Dash.num(r["secs"]) else { return nil }
            return Drive(id: to, secs: s, usual: Dash.num(r["usual"]) ?? s, miles: Dash.num(r["miles"]) ?? 0)
        }.sorted { $0.secs < $1.secs }
        Haptic.done()
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) { grow = true }
    }

    private func loadRoads() async {
        async let l = Dash.json(Site.base.absoluteString + "/api/lanes")
        async let a = Dash.json(Site.base.absoluteString + "/api/az511")
        let (lj, aj) = await (l, a)
        closures = ((lj as? [String: Any])?["closures"] as? [[String: Any]]) ?? []
        let az = aj as? [String: Any]
        azEvents = (az?["events"] as? [[String: Any]]) ?? []
        azSigns = (az?["signs"] as? [[String: Any]]) ?? []
        azCams = (az?["cams"] as? [[String: Any]]) ?? []
        loaded = true
    }
}

// A highway shield: red and blue for interstates, green for California routes, white for Arizona and US routes.
struct RouteShield: View {
    let route: String
    var body: some View {
        let num = route.components(separatedBy: CharacterSet.decimalDigits.inverted).joined()
        let inter = route.hasPrefix("I-")
        let ca = route.hasPrefix("SR-") && !route.contains("AZ")
        ZStack {
            if inter {
                RoundedRectangle(cornerRadius: 8, style: .continuous).fill(Color(red: 0.11, green: 0.31, blue: 0.85))
                VStack(spacing: 0) { Rectangle().fill(Color(red: 0.78, green: 0.06, blue: 0.18)).frame(height: 10); Spacer() }
                    .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
            } else if ca {
                RoundedRectangle(cornerRadius: 10, style: .continuous).fill(Color(red: 0.10, green: 0.50, blue: 0.24))
            } else {
                RoundedRectangle(cornerRadius: 6, style: .continuous).fill(Color.white)
                RoundedRectangle(cornerRadius: 6, style: .continuous).stroke(Look.ink, lineWidth: 2)
            }
            Text(num.isEmpty ? "?" : num).font(.system(size: num.count > 2 ? 11 : 14, weight: .heavy)).foregroundColor(inter || ca ? .white : Look.ink).offset(y: inter ? 4 : 0)
        }
        .frame(width: 38, height: 38)
        .accessibilityLabel(route)
    }
}

// ---------- Lost and found pets, jobs, and safety and schools ----------

struct PostsOfKind: View {
    @ObservedObject private var own = Mine.shared
    let kind: String
    let days: Double
    @State private var rows: [[String: Any]] = []
    @State private var loaded = false
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            if !loaded { LoadingCards(count: 2) }
            else if rows.isEmpty { Text(kind == "pets" ? "No lost or found pets posted in the last 30 days." : "No openings posted yet. Hiring? It is free to post.").foregroundColor(Look.soft) }
            ForEach(Array(rows.enumerated()), id: \.offset) { n, d in
                Card {
                    HStack(spacing: 8) {
                        Tag(words: kind == "pets" ? ((d["pet"] as? String) == "found" ? "Found pet" : "Lost pet") : "Job opening", symbol: kind == "pets" ? "pawprint.fill" : "briefcase.fill")
                        Text((d["town"] as? String ?? "") + " · " + Site.ago(Dash.num(d["ts"]) ?? 0)).font(.footnote).foregroundColor(Look.soft)
                    }
                    if let photo = (d["photos"] as? [String])?.first { WebPhoto(url: Site.photo(photo), height: 200) }
                    Text(d["text"] as? String ?? "").foregroundColor(Look.ink).fixedSize(horizontal: false, vertical: true)
                    if let w = d["where"] as? String, !w.isEmpty { Text("Where: " + w).font(.footnote).foregroundColor(Look.soft) }
                    if let lat = Dash.num(d["lat"]), let lon = Dash.num(d["lon"]), let u = URL(string: "https://maps.apple.com/?ll=\(lat),\(lon)&q=Last%20seen") {
                        Link(destination: u) { HStack { Image(systemName: "map.fill"); Text("Open in Maps") } }.buttonStyle(SoftButton())
                    }
                    let who = (d["who"] as? Bool) ?? false, name = d["name"] as? String ?? ""
                    PersonLink(name: name, on: who) { Text(name.isEmpty ? "A neighbor" : name).font(.footnote.weight(who ? .bold : .regular)).foregroundColor(who ? Look.ink : Look.soft) }
                    let id = d["id"] as? String ?? ""
                    if (d["msg"] as? Bool) ?? false, !id.isEmpty, !own.ids.contains(id) { MessageButton(title: String((d["text"] as? String ?? "").prefix(60)), name: name, who: who, post: id, strong: true) }
                }
                .riseIn(n)
            }
        }
        .task {
            await own.load()
            let since = Date().timeIntervalSince1970 * 1000 - days * 86400000
            if let all = await Dash.json(Site.base.absoluteString + "/api/questions") as? [[String: Any]] {
                rows = all.compactMap { row in (row["data"] as? [String: Any]).map { $0.merging(["id": row["id"] ?? ""]) { _, new in new } } }.filter { ($0["kind"] as? String) == kind && (Dash.num($0["ts"]) ?? 0) > since }
            }
            loaded = true
        }
    }
}

// Where an opening came from, as the site marks it (src): the section heading, the tag, its symbol and the button words. Unmarked ones are from USAJOBS.
struct JobSource {
    let title: String, tag: String, symbol: String, button: String
    static let order = ["city", "edjoin", "pvc", "riverside", "calcareers", "dol", "lapaz", "parker", "quartzsite", "parkerchamber", "usajobs"]
    static let all: [String: JobSource] = [
        "city": JobSource(title: "City of Blythe", tag: "City", symbol: "building.2.fill", button: "See it on the city site"),
        "edjoin": JobSource(title: "Palo Verde Unified School District", tag: "School district", symbol: "graduationcap.fill", button: "See it on EdJoin"),
        "pvc": JobSource(title: "Palo Verde College", tag: "College", symbol: "books.vertical.fill", button: "See it on the college job site"),
        "riverside": JobSource(title: "Riverside County jobs in Blythe", tag: "County", symbol: "building.columns.fill", button: "See it on the county job site"),
        "calcareers": JobSource(title: "State jobs near Blythe", tag: "State", symbol: "building.columns.fill", button: "See it on CalCareers"),
        "dol": JobSource(title: "Farm jobs within about 50 miles", tag: "Farm", symbol: "leaf.fill", button: "See it on SeasonalJobs"),
        "lapaz": JobSource(title: "La Paz County, Arizona", tag: "La Paz County", symbol: "building.columns.fill", button: "See it on the county site"),
        "parker": JobSource(title: "Town of Parker, Arizona", tag: "Parker", symbol: "building.2.fill", button: "Open the job posting"),
        "quartzsite": JobSource(title: "Town of Quartzsite, Arizona", tag: "Quartzsite", symbol: "building.2.fill", button: "Open the job posting"),
        "parkerchamber": JobSource(title: "Parker businesses", tag: "Parker business", symbol: "storefront.fill", button: "See it on the chamber site"),
        "usajobs": JobSource(title: "Federal jobs near Blythe", tag: "Federal", symbol: "building.columns.fill", button: "See it on USAJOBS")
    ]
    // About how long the drive is from Blythe by road, for openings in other towns, as on the website.
    static let drives: [(String, Int, Int)] = [("Ripley", 10, 8), ("Ehrenberg", 10, 6), ("Palo Verde", 25, 20), ("Quartzsite", 25, 21), ("Cibola", 40, 30), ("Desert Center", 45, 48),
        ("Poston", 50, 45), ("Bouse", 55, 50), ("Parker", 60, 55), ("Salome", 60, 60), ("Wenden", 70, 70), ("Lake Havasu", 90, 90), ("Indio", 90, 95), ("Coachella", 85, 90),
        ("Yuma", 105, 100), ("El Centro", 110, 110), ("Brawley", 100, 100)]
    static func drive(_ place: String) -> String {
        let w = place.lowercased()
        if w.contains("blythe") { return "" }
        guard let d = drives.first(where: { w.contains($0.0.lowercased()) }) else { return "" }
        let t = d.1 >= 60 ? (d.1 % 60 == 0 ? "\(d.1 / 60) hr" : "\(d.1 / 60) hr \(d.1 % 60) min") : "\(d.1) min"
        return Spanish.say("about") + " " + t + " " + Spanish.say("drive") + " (\(d.2) mi)"
    }
    static func key(_ src: String) -> String { all[src] != nil ? src : "usajobs" }
    // The town an opening is in, read from its place line or from the board it came from, as on the website.
    static let towns: [(String, [String])] = [("Yuma Proving Ground", ["proving ground", "ypg"]), ("Blythe", ["blythe"]), ("Lake Havasu City", ["havasu"]), ("Winterhaven", ["winterhaven"]),
        ("Quartzsite", ["quartzsite"]), ("Ehrenberg", ["ehrenberg"]), ("Parker", ["parker"]), ("Poston", ["poston"]), ("Bouse", ["bouse"]), ("Salome", ["salome"]), ("Wenden", ["wenden"]),
        ("Ripley", ["ripley"]), ("Cibola", ["cibola"]), ("Desert Center", ["desert center"]), ("Needles", ["needles"]), ("Indio", ["indio"]), ("Coachella", ["coachella"]),
        ("El Centro", ["el centro"]), ("Brawley", ["brawley"]), ("Yuma", ["yuma"])]
    static let homeTown: [String: String] = ["city": "Blythe", "edjoin": "Blythe", "pvc": "Blythe", "riverside": "Blythe", "calcareers": "Blythe", "parker": "Parker", "parkerchamber": "Parker", "quartzsite": "Quartzsite", "lapaz": "La Paz County"]
    static func town(_ x: [String: Any]) -> String {
        let place = x["where"] as? String ?? ""
        let w = place.lowercased()
        if let hit = towns.first(where: { t in t.1.contains(where: { w.contains($0) }) }) { return hit.0 }
        if let home = homeTown[key(x["src"] as? String ?? "")] { return home }
        let first = (place.components(separatedBy: ",").first ?? "").trimmingCharacters(in: .whitespaces)
        if !first.isEmpty && first.count <= 28 && first.rangeOfCharacter(from: .decimalDigits) == nil { return first }
        return "Other places"
    }
    // The employer's website, for its logo: by board, or for state and federal jobs by agency, as on the website.
    static let hosts: [String: String] = ["city": "cityofblythe.ca.gov", "edjoin": "pvusd.us", "pvc": "paloverde.edu", "riverside": "rivco.org", "dol": "dol.gov",
        "lapaz": "lapaz.gov", "parker": "townofparkeraz.com", "quartzsite": "ci.quartzsite.az.us", "parkerchamber": "parkeraz.org"]
    static let agencies: [(String, String)] = [("correctional health", "cchcs.ca.gov"), ("cdcr", "cdcr.ca.gov"), ("corrections and rehab", "cdcr.ca.gov"), ("highway patrol", "chp.ca.gov"),
        ("caltrans", "dot.ca.gov"), ("customs and border", "cbp.gov"), ("indian health", "ihs.gov"), ("western area power", "wapa.gov"), ("bureau of indian affairs", "bia.gov"),
        ("commissary", "commissaries.com"), ("army", "army.mil"), ("animal and plant", "aphis.usda.gov"), ("land management", "blm.gov"), ("reclamation", "usbr.gov"),
        ("fish and wildlife service", "fws.gov"), ("park service", "nps.gov"), ("veterans", "va.gov"), ("postal", "usps.com"), ("forest service", "fs.usda.gov")]
    static let colors: [String: Color] = ["city": Color(red: 0.71, green: 0.33, blue: 0.04), "edjoin": Color(red: 0.11, green: 0.31, blue: 0.85), "pvc": Color(red: 0.06, green: 0.46, blue: 0.43),
        "dol": Color(red: 0.08, green: 0.50, blue: 0.24), "lapaz": Color(red: 0.49, green: 0.18, blue: 0.07), "parker": Color(red: 0.05, green: 0.45, blue: 0.56), "quartzsite": Color(red: 0.63, green: 0.38, blue: 0.03)]
    static func logo(_ key: String, org: String, dept: String = "") -> URL? {
        let text = (org + " " + dept).lowercased()
        let host = (key == "calcareers" || key == "usajobs") ? (agencies.first { text.contains($0.0) }?.1 ?? (key == "calcareers" ? "ca.gov" : "usajobs.gov")) : (hosts[key] ?? "")
        return host.isEmpty ? nil : URL(string: "https://www.google.com/s2/favicons?domain=" + host + "&sz=128")
    }
}

// The employer's logo on an opening, on a white tile; until it loads, or if there is none, a colored tile with a picture for the board.
struct JobLogo: View {
    let key: String, org: String
    var dept = ""
    var body: some View {
        let source = JobSource.all[key] ?? JobSource.all["usajobs"]!
        ZStack {
            RoundedRectangle(cornerRadius: 12, style: .continuous).fill(JobSource.colors[key] ?? Color(red: 0.12, green: 0.23, blue: 0.54))
            Image(systemName: source.symbol).font(.system(size: 20, weight: .semibold)).foregroundColor(.white)
            if let u = JobSource.logo(key, org: org, dept: dept) {
                AsyncImage(url: u) { phase in
                    if case .success(let img) = phase {
                        ZStack { RoundedRectangle(cornerRadius: 12, style: .continuous).fill(Color.white); img.resizable().scaledToFit().padding(6) }
                    }
                }
            }
        }
        .frame(width: 46, height: 46)
        .shadow(color: .black.opacity(0.12), radius: 3, y: 1)
        .accessibilityHidden(true)
    }
}


// An opening near Blythe posted in the last week, as the site lists it. It sits in the feed on the day it was posted.
struct FedJob: Identifiable, Hashable {
    let id: String
    let title: String
    let org: String
    let place: String
    let url: String
    let ts: Double
    var src = "usajobs"

    static func loadNew() async -> [FedJob] {
        guard let j = await Dash.json(Site.base.absoluteString + "/api/fedjobs") as? [String: Any], let rows = j["jobs"] as? [[String: Any]] else { return [] }
        let f = DateFormatter()
        f.locale = Locale(identifier: "en_US_POSIX")
        f.timeZone = TimeZone(identifier: "America/Los_Angeles")
        f.dateFormat = "yyyy-MM-dd HH:mm"
        let week = (Date().timeIntervalSince1970 - 7 * 86400) * 1000
        return rows.compactMap { x in
            let s: (String) -> String = { x[$0] as? String ?? "" }
            let at = (f.date(from: String(s("posted").prefix(10)) + " 09:00")?.timeIntervalSince1970 ?? 0) * 1000
            if s("title").isEmpty || at < week { return nil }
            return FedJob(id: s("url").isEmpty ? s("title") + s("where") : s("url"), title: s("title"), org: s("org"), place: s("where"), url: s("url"), ts: at, src: JobSource.key(s("src")))
        }
    }
}

struct FedJobCard: View {
    let job: FedJob
    var body: some View {
        let source = JobSource.all[job.src] ?? JobSource.all["usajobs"]!
        Card {
            HStack(alignment: .top, spacing: 12) {
                JobLogo(key: job.src, org: job.org)
                VStack(alignment: .leading, spacing: 4) {
                    Tag(words: "New job: " + Spanish.say(source.tag), symbol: source.symbol)
                    Text(job.title).font(.headline).foregroundColor(Look.ink)
                    if !job.org.isEmpty { Text(job.org).foregroundColor(Look.ink) }
                    Text(job.place).font(.footnote).foregroundColor(Look.soft)
                }
            }
            if let u = URL(string: job.url), !job.url.isEmpty { Link(destination: u) { Text(LocalizedStringKey(source.button)) }.buttonStyle(SoftButton()) }
        }
    }
}

// A dog brought to the Blythe shelter in the last two weeks, as the site lists it.
struct ShelterDog: Identifiable, Hashable {
    let id: String
    let name: String
    let breed: String
    let sex: String
    let age: String
    let found: String
    let day: String
    let image: String
    let url: String

    // Nine in the morning, Blythe time, on the day it came in: where it sits in the feed.
    var ts: Double {
        let f = DateFormatter()
        f.locale = Locale(identifier: "en_US_POSIX")
        f.timeZone = TimeZone(identifier: "America/Los_Angeles")
        f.dateFormat = "yyyy-MM-dd HH:mm"
        return (f.date(from: day + " 09:00")?.timeIntervalSince1970 ?? 0) * 1000
    }

    static func load() async -> [ShelterDog] {
        guard let rows = await Dash.json(Site.base.absoluteString + "/api/shelter") as? [[String: Any]] else { return [] }
        return rows.compactMap { d in
            let s: (String) -> String = { d[$0] as? String ?? "" }
            if s("id").isEmpty { return nil }
            return ShelterDog(id: s("id"), name: s("name"), breed: s("breed"), sex: s("sex"), age: s("age"), found: s("found"), day: s("day"), image: s("image"), url: s("url"))
        }
    }
}

struct ShelterDogCard: View {
    let dog: ShelterDog
    var body: some View {
        Card {
            Tag(words: "Found dog at the Blythe shelter", symbol: "pawprint.fill")
            if let u = URL(string: dog.image), !dog.image.isEmpty { WebPhoto(url: u, height: 220) }
            Text([dog.name, dog.breed].filter { !$0.isEmpty }.joined(separator: ", ")).font(.headline).foregroundColor(Look.ink)
            Text([dog.sex, dog.age].filter { !$0.isEmpty }.joined(separator: " · ")).foregroundColor(Look.ink)
            if !dog.found.isEmpty { Text("Found near " + dog.found).font(.footnote).foregroundColor(Look.soft) }
            Text("Came in " + Site.niceDay(dog.day) + " · Shelter number " + dog.id).font(.footnote).foregroundColor(Look.soft)
            if let u = URL(string: dog.url), !dog.url.isEmpty { Link(destination: u) { Text("See the shelter listing") }.buttonStyle(SoftButton()) }
        }
    }
}

struct PetsView: View {
    @EnvironmentObject var nav: Nav
    @State private var dogs: [ShelterDog] = []
    var body: some View {
        Page {
            Banner(title: "Lost and found pets", line: "Post a photo and where the pet was seen", symbol: "pawprint.fill", color: Color(red: 0.63, green: 0.38, blue: 0.03), photo: "pets")
            HStack(spacing: 10) {
                Button { nav.posting = .petLost } label: { Text("I lost a pet").frame(maxWidth: .infinity) }.buttonStyle(MainButton())
                Button { nav.posting = .petFound } label: { Text("I found a pet").frame(maxWidth: .infinity) }.buttonStyle(MainButton())
            }
            PostsOfKind(kind: "pets", days: 30)
            if !dogs.isEmpty {
                SectionTitle(words: "Dogs brought to the shelter in the last two weeks")
                ForEach(dogs) { d in ShelterDogCard(dog: d) }
            }
            Card {
                Text("Also check the county animal shelter").font(.headline).foregroundColor(Look.ink)
                Text("245 S. Carlton, Blythe. Monday to Friday, 10 am to 4 pm, closed noon to 1 pm.").foregroundColor(Look.ink)
                Link(destination: URL(string: "tel:7609217857")!) { HStack { Image(systemName: "phone.fill"); Text("Call (760) 921-7857") } }.buttonStyle(SoftButton())
                Text("Inside Blythe city limits, animal control goes through the police non-emergency line, (760) 922-6111.").font(.footnote).foregroundColor(Look.soft)
            }
        }
        .navigationTitle("Lost pets").navigationBarTitleDisplayMode(.inline)
        .task {
            dogs = await ShelterDog.load()
        }
    }
}

struct JobsView: View {
    var jump: String? = nil            // a board to open at, from a Hiring now button
    @EnvironmentObject var nav: Nav
    @State private var fed: [[String: Any]] = []
    @State private var opened: Set<String> = []
    @State private var fairs: [[String: Any]] = []
    @State private var showAlerts = false
    @State private var town = ""       // the town picked in the Where menu; empty shows every town
    // Openings in the picked town.
    private var shown: [[String: Any]] { town.isEmpty ? fed : fed.filter { JobSource.town($0) == town } }
    // Towns with openings: Blythe first, then the busiest.
    private var townCounts: [String: Int] { Dictionary(fed.map { (JobSource.town($0), 1) }, uniquingKeysWith: +) }
    private var townNames: [String] {
        let c = townCounts
        return c.keys.sorted { a, b in
            if (a == "Blythe") != (b == "Blythe") { return a == "Blythe" }
            if (a == "Other places") != (b == "Other places") { return b == "Other places" }
            return (c[a] ?? 0) != (c[b] ?? 0) ? (c[a] ?? 0) > (c[b] ?? 0) : a < b
        }
    }
    var body: some View {
        ScrollViewReader { proxy in
        Page {
            Banner(title: "Jobs in the valley", line: "Openings posted here, and the official job boards", symbol: "briefcase.fill", color: Color(red: 0.01, green: 0.41, blue: 0.63), photo: "jobs")
            // Jump buttons: Closing soon first, then one for each board with openings.
            let soon = closingSoon
            if townNames.count > 1 {
                HStack(spacing: 8) {
                    Text("Where").font(.headline).foregroundColor(Look.ink)
                    Picker("Where", selection: $town) {
                        Text(verbatim: Spanish.say("All towns") + " (\(fed.count))").tag("")
                        ForEach(townNames, id: \.self) { name in Text(verbatim: name + " (\(townCounts[name] ?? 0))").tag(name) }
                    }
                    .pickerStyle(.menu)
                    Spacer()
                }
            }
            if !fed.isEmpty {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        if !soon.isEmpty {
                            Button { withAnimation { proxy.scrollTo("jobs-soon", anchor: .top) } } label: { Text(Spanish.say("Closing soon") + " (\(soon.count))") }.buttonStyle(MainButton())
                        }
                        ForEach(JobSource.order, id: \.self) { key in
                            let n = shown.filter { JobSource.key($0["src"] as? String ?? "") == key }.count
                            if n > 0, let source = JobSource.all[key] {
                                Button { withAnimation { proxy.scrollTo("jobs-" + key, anchor: .top) } } label: { Text(Spanish.say(source.tag) + " (\(n))") }.buttonStyle(SoftButton())
                            }
                        }
                    }
                }
            }
            HStack(spacing: 8) {
                Button { nav.posting = .job } label: { HStack { Image(systemName: "plus"); Text("Post a job opening") }.frame(maxWidth: .infinity) }.buttonStyle(MainButton())
                Button { showAlerts = true } label: { HStack { Image(systemName: "envelope.fill"); Text("Email me new jobs") }.frame(maxWidth: .infinity) }.buttonStyle(MainButton(color: Look.clay))
            }
            PostsOfKind(kind: "jobs", days: 45)
            // Openings whose apply-by day is within the next week, soonest first.
            if !soon.isEmpty {
                SectionTitle(words: Spanish.say("Closing soon") + " (\(soon.count))").id("jobs-soon")
                ForEach(Array(soon.enumerated()), id: \.offset) { _, x in jobCard(x, key: JobSource.key(x["src"] as? String ?? "")) }
            }
            // Openings from every job board the site reads, a section for each. Long sections show six until opened.
            ForEach(JobSource.order, id: \.self) { key in
                let mine = shown.filter { JobSource.key($0["src"] as? String ?? "") == key }
                if !mine.isEmpty, let source = JobSource.all[key] {
                    SectionTitle(words: source.title + " (\(mine.count))").id("jobs-" + key)
                    ForEach(Array(mine.prefix(opened.contains(key) ? 200 : 6).enumerated()), id: \.offset) { _, x in jobCard(x, key: key) }
                    if mine.count > 6 && !opened.contains(key) {
                        Button { opened.insert(key) } label: { Text("Show all \(mine.count)") }.buttonStyle(SoftButton())
                    }
                }
            }
            // Job fairs and hiring events coming up, from the city calendars and events the site found.
            SectionTitle(words: "Job fairs and hiring events")
            if fairs.isEmpty {
                Text("None on the calendar right now.").foregroundColor(Look.soft)
            } else {
                ForEach(Array(fairs.enumerated()), id: \.offset) { _, e in
                    Card {
                        Tag(words: Spanish.say("Job fair"), symbol: "person.3.fill")
                        Text(e["title"] as? String ?? "").font(.headline).foregroundColor(Look.ink)
                        Text([e["day"] as? String ?? "", e["when"] as? String ?? "", e["where"] as? String ?? ""].filter { !$0.isEmpty }.joined(separator: " \u{00B7} ")).font(.footnote).foregroundColor(Look.soft)
                        if let u = URL(string: e["url"] as? String ?? ""), !(e["url"] as? String ?? "").isEmpty { Link(destination: u) { Text("More about it") }.buttonStyle(SoftButton()) }
                    }
                }
            }
            SectionTitle(words: "Official job boards")
            board("City of Blythe", "City jobs are posted only when a position is open. Police officer applications are taken all year.", "City job postings", "https://cityofblythe.ca.gov/Jobs.aspx")
            board("Palo Verde Unified School District", "Teaching and school jobs in Blythe are posted on EdJoin.", "School district jobs", "https://www.edjoin.org/paloverdeusd")
            board("Palo Verde Hospital", "Nursing, clinic and hospital jobs. Its job site does not allow other sites to read it, so open it to see the openings.", "Hospital jobs", "https://www.paycomonline.net/v4/ats/web.php/jobs?clientkey=6FC9C01C65D06229F59C2EB52E3AFEB5")
            board("Walmart in Blythe and Parker", "Store jobs at the Blythe Supercenter and the Parker Supercenter (100 W Riverside Dr). Walmart does not let other sites read its job search, so open it and search for Blythe or Parker.", "Walmart jobs", "https://careers.walmart.com/us/en/home")
            board("Parker businesses", "Openings at member businesses of the Parker Area Chamber of Commerce. Its job board does not let other sites read it, so open it to see the openings.", "Parker Chamber jobs", "https://business.parkeraz.org/jobs")
            board("Colorado River Indian Tribes", "Tribal jobs in Parker and Poston are posted on Indeed. CRIT members get preference.", "CRIT Human Resources", "https://www.crit-nsn.gov/crithumanresources/")
            board("State of California", "Ironwood State Prison, at 19005 Wiley's Well Road, hires through CalCareers.", "CalCareers", "https://calcareers.ca.gov/")
            board("County of Riverside", "County jobs, including the sheriff and social services, some based in Blythe.", "County careers", "https://rc-hr.com/node/2371")
        }
        .onChange(of: fed.count) { _ in
            guard let key = jump, !fed.isEmpty else { return }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) { withAnimation { proxy.scrollTo("jobs-" + key, anchor: .top) } }
        }
        }
        .navigationTitle("Jobs").navigationBarTitleDisplayMode(.inline)
        .sheet(isPresented: $showAlerts) { AccountView() }
        .task {
            if let j = await Dash.json(Site.base.absoluteString + "/api/fedjobs") as? [String: Any], let rows = j["jobs"] as? [[String: Any]] { fed = rows }
            if let ev = await Dash.json(Site.base.absoluteString + "/api/city-events") as? [[String: Any]] {
                let today = String(ISO8601DateFormatter().string(from: Date()).prefix(10))
                let re = try? NSRegularExpression(pattern: "job fair|career fair|hiring event|hiring fair|job expo|career expo|recruit(ing|ment) event|jobs fair|feria de empleo", options: .caseInsensitive)
                fairs = ev.filter { e in
                    let text = (e["title"] as? String ?? "") + " " + (e["text"] as? String ?? "")
                    return (e["day"] as? String ?? "") >= today && re?.firstMatch(in: text, range: NSRange(text.startIndex..., in: text)) != nil
                }.sorted { ($0["day"] as? String ?? "") < ($1["day"] as? String ?? "") }
            }
        }
    }
    private var closingSoon: [[String: Any]] {
        let now = Date().timeIntervalSince1970
        let f = ISO8601DateFormatter()
        return shown.compactMap { x -> ([String: Any], Double)? in
            let c = x["closes"] as? String ?? ""
            guard c.count >= 10 else { return nil }
            let at = (c.count == 10 ? f.date(from: c + "T23:59:00-08:00") : f.date(from: String(c.prefix(19)) + "Z"))?.timeIntervalSince1970 ?? 0
            return at >= now && at - now <= 7 * 86400 ? (x, at) : nil
        }.sorted { $0.1 < $1.1 }.map { $0.0 }
    }
    private func jobCard(_ x: [String: Any], key: String) -> some View {
        let source = JobSource.all[key] ?? JobSource.all["usajobs"]!
        let s: (String) -> String = { x[$0] as? String ?? "" }
        let pay = key == "usajobs" ? "" : [s("pay"), s("per")].filter { !$0.isEmpty }.joined(separator: ", ")
        return Card {
            HStack(alignment: .top, spacing: 12) {
                JobLogo(key: key, org: s("org"), dept: s("dept"))
                VStack(alignment: .leading, spacing: 4) {
                    HStack(alignment: .top, spacing: 6) {
                        Tag(words: Spanish.say(source.tag), symbol: source.symbol)
                        Spacer(minLength: 4)
                        Tag(words: JobSource.town(x), symbol: "mappin")
                    }
                    Text(s("title")).font(.headline).foregroundColor(Look.ink)
                    if ["calcareers", "dol", "usajobs"].contains(key), !s("org").isEmpty { Text(s("org")).foregroundColor(Look.ink) }
                    Text([s("where"), JobSource.drive(s("where")), pay].filter { !$0.isEmpty }.joined(separator: " \u{00B7} ")).font(.footnote).foregroundColor(Look.soft)
                }
            }
            if let u = URL(string: s("url")), !s("url").isEmpty { Link(destination: u) { Text(LocalizedStringKey(source.button)) }.buttonStyle(SoftButton()) }
        }
    }
    private func board(_ title: String, _ words: String, _ button: String, _ link: String) -> some View {
        Card {
            Text(title).font(.headline).foregroundColor(Look.ink)
            Text(words).foregroundColor(Look.ink)
            if let u = URL(string: link) { Link(destination: u) { HStack { Text(button); Image(systemName: "arrow.up.right") } }.buttonStyle(SoftButton()) }
        }
    }
}

struct SafetyView: View {
    @State private var alerts: [NwsAlert] = []
    @State private var loaded = false
    private let cool: [[String]] = [
        ["Colorado River Senior Center", "1 Hidden Valley Road, Blythe", "Monday to Friday, 9 am to 1 pm", "7609226133", "(760) 922-6133"],
        ["Palo Verde Valley Transit Agency", "415 N. Main Street, Blythe", "Monday to Friday, 7 am to 4 pm", "7609221140", "(760) 922-1140"]
    ]
    var body: some View {
        Page {
            Banner(title: "Safety and schools", line: "Heat, emergencies, burning and schools", symbol: "shield.fill", color: Color(red: 0.73, green: 0.11, blue: 0.11))
            Card {
                Text("Weather alerts right now").font(.headline).foregroundColor(Look.ink)
                if !loaded { ProgressView().tint(Look.green) }
                else if alerts.isEmpty { Text("No heat, wind, dust or flood alerts for Blythe right now.").foregroundColor(Look.ink) }
                ForEach(alerts) { AlertCard(alert: $0) }
                Text("From the National Weather Service.").font(.caption).foregroundColor(Look.soft)
            }
            SectionTitle(words: "Heat: cool centers")
            Text("Air-conditioned places run with Community Action Partnership of Riverside County, from its 2026 list. Hours can change and some take pets, so call first.").font(.subheadline).foregroundColor(Look.ink)
            ForEach(cool, id: \.self) { c in
                Card {
                    Text(c[0]).font(.headline).foregroundColor(Look.ink)
                    Text(c[1]).foregroundColor(Look.ink)
                    Text(c[2]).font(.footnote).foregroundColor(Look.soft)
                    HStack(spacing: 8) {
                        if let t = URL(string: "tel:" + c[3]) { Link(destination: t) { HStack { Image(systemName: "phone.fill"); Text(c[4]) } }.buttonStyle(SoftButton()) }
                        if let m = URL(string: "https://maps.apple.com/?q=" + (c[1].addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? "")) { Link(destination: m) { HStack { Image(systemName: "map.fill"); Text("Directions") } }.buttonStyle(SoftButton()) }
                    }
                }
            }
            SectionTitle(words: "Emergencies")
            Card {
                Text("Call 911 for any emergency. Blythe police non-emergency: (760) 922-6111.").foregroundColor(Look.ink)
                Text("Alert RivCo is Riverside County's free emergency alert system for fires, floods and evacuations. Sign up online or call (951) 358-7100.").foregroundColor(Look.ink)
                Text("Genasys Protect shows which evacuation zone you are in.").foregroundColor(Look.ink)
                HStack(spacing: 8) {
                    Link(destination: URL(string: "https://rivcoready.org/alert-rivco/")!) { Text("Sign up for Alert RivCo") }.buttonStyle(SoftButton())
                    Link(destination: URL(string: "https://protect.genasys.com/")!) { Text("Find my zone") }.buttonStyle(SoftButton())
                }
            }
            SectionTitle(words: "Burning yard waste")
            Card {
                Text("Blythe and the Palo Verde Valley are in the Mojave Desert Air Quality Management District, which does not issue burn permits. The state posts a daily burn forecast for the Mojave Desert, and you still need final permission from your local fire agency before you burn.").foregroundColor(Look.ink)
                Link(destination: URL(string: "https://ssl.arb.ca.gov/pfirs/cb3/cb3.php?id=12")!) { Text("Today's burn forecast") }.buttonStyle(SoftButton())
            }
            SectionTitle(words: "Schools")
            Card {
                Text("Palo Verde Unified School District").font(.headline).foregroundColor(Look.ink)
                Text("825 N. Lovekin Blvd., Blythe. Closures and announcements are posted on the district's website.").foregroundColor(Look.ink)
                HStack(spacing: 8) {
                    Link(destination: URL(string: "tel:7609224164")!) { HStack { Image(systemName: "phone.fill"); Text("(760) 922-4164") } }.buttonStyle(SoftButton())
                    Link(destination: URL(string: "https://www.pvusd.us/")!) { Text("District website") }.buttonStyle(SoftButton())
                }
            }
            Text("Sources: National Weather Service; Community Action Partnership of Riverside County 2026 Cool Center Directory; Riverside County Emergency Management; California Air Resources Board; Mojave Desert AQMD; California Department of Education.").font(.caption).foregroundColor(Look.soft)
        }
        .navigationTitle("Safety and schools").navigationBarTitleDisplayMode(.inline)
        .task {
            alerts = await NwsAlert.load()
            loaded = true
        }
    }
}

// "Hiring now": a business with openings on a job board the site reads, or named in a neighbor's job post from the last 45 days, as on the website.
@MainActor
final class Hiring: ObservableObject {
    static let shared = Hiring()
    @Published var jobs: [[String: Any]] = []
    @Published var posts: [String] = []
    private var asked = false
    func load() async {
        if asked { return }
        asked = true
        if let j = await Dash.json(Site.base.absoluteString + "/api/fedjobs") as? [String: Any], let rows = j["jobs"] as? [[String: Any]] { jobs = rows }
        let since = Date().timeIntervalSince1970 * 1000 - 45 * 86400000
        if let all = await Dash.json(Site.base.absoluteString + "/api/questions") as? [[String: Any]] {
            posts = all.compactMap { $0["data"] as? [String: Any] }.filter { ($0["kind"] as? String) == "jobs" && (Dash.num($0["ts"]) ?? 0) > since }.map { ($0["text"] as? String ?? "").lowercased() }
        }
    }
    // The openings for a name, and the board the first one is on.
    func count(_ name: String) -> (Int, String?) {
        let n = name.lowercased()
        let board = jobs.filter { x in
            (x["org"] as? String ?? "").lowercased() == n || (n == "ironwood state prison" && ((x["title"] as? String ?? "") + " " + (x["dept"] as? String ?? "")).lowercased().contains("ironwood"))
        }
        let mine = name.count >= 5 ? posts.filter { $0.contains(n) }.count : 0
        return (board.count + mine, board.first.map { JobSource.key($0["src"] as? String ?? "") })
    }
}

// The green Hiring now button on a business; it opens Jobs at that board.
struct HiringBadge: View {
    let name: String
    @ObservedObject private var hiring = Hiring.shared
    @EnvironmentObject var nav: Nav
    @State private var open = false
    var body: some View {
        let found = hiring.count(name)
        let n = found.0, key = found.1
        Group {
            if n > 0 {
                Button { open = true } label: {
                    HStack(spacing: 4) { Image(systemName: "briefcase.fill").font(.system(size: 10, weight: .bold)); Text(Spanish.say("Hiring now") + " (\(n))") }
                        .font(.caption.weight(.bold)).foregroundColor(.white)
                        .padding(.vertical, 4).padding(.horizontal, 9).background(Look.green).clipShape(Capsule())
                }
                .buttonStyle(.plain)
                .sheet(isPresented: $open) { NavigationStack { JobsView(jump: key) }.environmentObject(nav) }
            }
        }
        .task { await hiring.load() }
    }
}
