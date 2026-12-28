import SwiftUI
import CoreLocation

// Sunrise and sunset worked out on the phone from the date and place, so it needs no signal.
// The usual sunrise equation; good to a minute or two, which is plenty for knowing when to turn back.
enum Sun {
    static func times(on day: Date, at place: CLLocationCoordinate2D) -> (rise: Date, set: Date)? {
        let rad = Double.pi / 180
        // Local noon of the day asked about, as a Julian day.
        var noonParts = Calendar.current.dateComponents([.year, .month, .day], from: day)
        noonParts.hour = 12
        guard let noon = Calendar.current.date(from: noonParts) else { return nil }
        let jd = noon.timeIntervalSince1970 / 86400 + 2440587.5
        let n = (jd - 2451545.0 + 0.0008).rounded()
        let jStar = n - place.longitude / 360
        let m = (357.5291 + 0.98560028 * jStar).truncatingRemainder(dividingBy: 360)
        let c = 1.9148 * sin(m * rad) + 0.02 * sin(2 * m * rad) + 0.0003 * sin(3 * m * rad)
        let lambda = (m + c + 180 + 102.9372).truncatingRemainder(dividingBy: 360)
        let transit = 2451545.0 + jStar + 0.0053 * sin(m * rad) - 0.0069 * sin(2 * lambda * rad)
        let dec = asin(sin(lambda * rad) * sin(23.4397 * rad))
        let lat = place.latitude * rad
        let cosW = (sin(-0.833 * rad) - sin(lat) * sin(dec)) / (cos(lat) * cos(dec))
        guard cosW > -1, cosW < 1 else { return nil }      // no sunset or no sunrise that day (far north)
        let w = acos(cosW) / rad
        func date(_ j: Double) -> Date { Date(timeIntervalSince1970: (j - 2440587.5) * 86400) }
        return (date(transit - w / 360), date(transit + w / 360))
    }

    // "Sunset 5:32 PM · 1 h 40 m of light", or after dark the next sunrise.
    static func line(at place: CLLocationCoordinate2D, now: Date = Date()) -> String? {
        guard let today = times(on: now, at: place) else { return nil }
        let clock = DateFormatter()
        clock.timeStyle = .short
        if now < today.rise { return "Dark  ·  sunrise " + clock.string(from: today.rise) }
        if now < today.set {
            let left = Int(today.set.timeIntervalSince(now) / 60)
            let amount = left >= 60 ? "\(left / 60) h \(left % 60) m" : "\(left) m"
            return "Sunset " + clock.string(from: today.set) + "  ·  " + amount + " of light"
        }
        guard let tomorrow = Calendar.current.date(byAdding: .day, value: 1, to: now), let next = times(on: tomorrow, at: place) else { return nil }
        return "Dark  ·  sunrise " + clock.string(from: next.rise)
    }
}

// Fuel stations and drinkable water from OpenStreetMap, packed into one file the phone searches with no signal.
// Layout: "FW1", a zero byte, a count, then for each point its latitude and longitude times 100,000, a kind
// (0 fuel, 1 water) and where its name starts in the block of names that follows.
enum Supplies {
    static let fileName = "fuelwater.bin"
    private static var data: Data?
    private static var count = 0
    private static var namesStart = 0

    static func reload() {
        let file = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0].appendingPathComponent(fileName)
        guard let d = try? Data(contentsOf: file, options: .mappedIfSafe), d.count > 8, d.prefix(3) == Data("FW1".utf8) else { data = nil; return }
        data = d
        count = Int(d.withUnsafeBytes { $0.loadUnaligned(fromByteOffset: 4, as: UInt32.self) })
        namesStart = 8 + count * 13
    }

    static var ready: Bool {
        if data == nil { reload() }
        return data != nil
    }

    struct Found {
        let name: String
        let spot: CLLocationCoordinate2D
        let miles: Double
        let bearing: Double
    }

    // The closest point of one kind, by straight-line distance.
    static func nearest(_ kind: UInt8, to here: CLLocationCoordinate2D) -> Found? {
        guard ready, let d = data else { return nil }
        let k = cos(here.latitude * .pi / 180)
        var best = Double.greatestFiniteMagnitude, bestAt = -1
        d.withUnsafeBytes { raw in
            for i in 0..<count {
                let at = 8 + i * 13
                guard raw[at + 8] == kind else { continue }
                let lat = Double(raw.loadUnaligned(fromByteOffset: at, as: Int32.self)) / 1e5
                let lon = Double(raw.loadUnaligned(fromByteOffset: at + 4, as: Int32.self)) / 1e5
                let dy = lat - here.latitude, dx = (lon - here.longitude) * k
                let near = dx * dx + dy * dy
                if near < best { best = near; bestAt = i }
            }
        }
        guard bestAt >= 0 else { return nil }
        return d.withUnsafeBytes { raw -> Found in
            let at = 8 + bestAt * 13
            let spot = CLLocationCoordinate2D(latitude: Double(raw.loadUnaligned(fromByteOffset: at, as: Int32.self)) / 1e5,
                                              longitude: Double(raw.loadUnaligned(fromByteOffset: at + 4, as: Int32.self)) / 1e5)
            var p = namesStart + Int(raw.loadUnaligned(fromByteOffset: at + 9, as: UInt32.self))
            var bytes: [UInt8] = []
            while p < raw.count, raw[p] != 0 { bytes.append(raw[p]); p += 1 }
            let there = CLLocation(latitude: spot.latitude, longitude: spot.longitude)
            let miles = there.distance(from: CLLocation(latitude: here.latitude, longitude: here.longitude)) / 1609.344
            return Found(name: String(decoding: bytes, as: UTF8.self), spot: spot, miles: miles, bearing: GoLine.bearing(from: here, to: spot))
        }
    }
}

// Nearest fuel and water, straight-line, shown while the Fuel & water layers are on. A tap on either heads there.
struct SupplyLine: View {
    @ObservedObject var map: MapModel

    private func chip(_ found: Supplies.Found, symbol: String, color: Color) -> some View {
        let compass = ["N", "NE", "E", "SE", "S", "SW", "W", "NW"][Int((found.bearing + 22.5) / 45) % 8]
        return Button { map.target = found.spot } label: {
            HStack(spacing: 5) {
                Image(systemName: symbol).font(.caption.weight(.bold)).foregroundStyle(color)
                Text(String(format: "%.1f mi %@", found.miles, compass)).font(.footnote.weight(.bold)).monospacedDigit().lineLimit(1).fixedSize()
                Text(found.name).font(.caption).foregroundStyle(.secondary).lineLimit(1)
            }
            .padding(.horizontal, 11).padding(.vertical, 7)
            .background(.regularMaterial, in: Capsule())
            .shadow(color: .black.opacity(0.15), radius: 4, y: 1)
        }
        .foregroundStyle(.primary)
    }

    var body: some View {
        if let fuel = Quick.groups.first(where: { $0.id == "fuel" }), map.isOn(fuel), Supplies.ready {
            TimelineView(.periodic(from: .now, by: 20)) { _ in
                if let here = map.here?.coordinate {
                    HStack(spacing: 8) {
                        if let fuel = Supplies.nearest(0, to: here) { chip(fuel, symbol: "fuelpump.fill", color: .red) }
                        if let water = Supplies.nearest(1, to: here) { chip(water, symbol: "drop.fill", color: .blue) }
                        Spacer(minLength: 0)
                    }
                    // Room at the right for the map's own logo and credits button, which sit on this line.
                    .padding(.trailing, 70)
                }
            }
        }
    }
}

// Sunset and the light left, on the recording bar.
struct DaylightLine: View {
    let place: CLLocationCoordinate2D?

    var body: some View {
        if let place {
            TimelineView(.periodic(from: .now, by: 60)) { context in
                if let text = Sun.line(at: place, now: context.date) {
                    Label(text, systemImage: "sun.horizon.fill").font(.caption).foregroundStyle(.secondary).monospacedDigit()
                }
            }
        }
    }
}
