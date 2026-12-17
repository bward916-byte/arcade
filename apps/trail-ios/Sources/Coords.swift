import Foundation
import CoreLocation

// A spot written the way the reader wants it: decimal degrees, degrees-minutes-seconds, UTM, or MGRS.
// UTM and MGRS are what hunters, search-and-rescue and the military read over the radio.
enum Coords {
    static let formats = ["latlon", "dms", "utm", "mgrs"]
    static let names = ["latlon": "Lat/Long", "dms": "Deg Min Sec", "utm": "UTM", "mgrs": "MGRS"]

    static var format: String { UserDefaults.standard.string(forKey: "coordFormat") ?? "latlon" }
    static func next() {
        let i = formats.firstIndex(of: format) ?? 0
        UserDefaults.standard.set(formats[(i + 1) % formats.count], forKey: "coordFormat")
    }

    static func text(_ c: CLLocationCoordinate2D, as kind: String = format) -> String {
        switch kind {
        case "dms": return dms(c)
        case "utm": return utm(c).map { "\($0.zone)\($0.band) \(Int($0.east.rounded()))E \(Int($0.north.rounded()))N" } ?? latlon(c)
        case "mgrs": return mgrs(c) ?? latlon(c)
        default: return latlon(c)
        }
    }

    static func latlon(_ c: CLLocationCoordinate2D) -> String { String(format: "%.5f, %.5f", c.latitude, c.longitude) }

    static func dms(_ c: CLLocationCoordinate2D) -> String {
        func part(_ v: Double, _ pos: String, _ neg: String) -> String {
            let a = abs(v), d = Int(a), mf = (a - Double(d)) * 60, m = Int(mf), s = (mf - Double(m)) * 60
            return String(format: "%d°%02d'%04.1f\"%@", d, m, s, v >= 0 ? pos : neg)
        }
        return part(c.latitude, "N", "S") + " " + part(c.longitude, "E", "W")
    }

    // WGS84 transverse Mercator. UTM covers 80°S to 84°N; outside that nil is returned.
    static func utm(_ c: CLLocationCoordinate2D) -> (zone: Int, band: Character, east: Double, north: Double)? {
        let lat = c.latitude, lon = c.longitude
        guard lat >= -80, lat <= 84 else { return nil }
        var zone = Int((lon + 180) / 6) + 1
        if zone > 60 { zone = 60 }
        // Norway and Svalbard have their own zone widths.
        if lat >= 56, lat < 64, lon >= 3, lon < 12 { zone = 32 }
        if lat >= 72 {
            if lon >= 0, lon < 9 { zone = 31 } else if lon >= 9, lon < 21 { zone = 33 } else if lon >= 21, lon < 33 { zone = 35 } else if lon >= 33, lon < 42 { zone = 37 }
        }
        let a = 6378137.0, f = 1 / 298.257223563, k0 = 0.9996
        let e2 = f * (2 - f), ep2 = e2 / (1 - e2)
        let phi = lat * .pi / 180, lam = lon * .pi / 180
        let lam0 = Double((zone - 1) * 6 - 180 + 3) * .pi / 180
        let n = a / sqrt(1 - e2 * sin(phi) * sin(phi))
        let t = tan(phi) * tan(phi), cc = ep2 * cos(phi) * cos(phi), aa = cos(phi) * (lam - lam0)
        let e4 = e2 * e2, e6 = e4 * e2
        let m = a * ((1 - e2 / 4 - 3 * e4 / 64 - 5 * e6 / 256) * phi - (3 * e2 / 8 + 3 * e4 / 32 + 45 * e6 / 1024) * sin(2 * phi)
                     + (15 * e4 / 256 + 45 * e6 / 1024) * sin(4 * phi) - (35 * e6 / 3072) * sin(6 * phi))
        let east = k0 * n * (aa + (1 - t + cc) * pow(aa, 3) / 6 + (5 - 18 * t + t * t + 72 * cc - 58 * ep2) * pow(aa, 5) / 120) + 500000
        var north = k0 * (m + n * tan(phi) * (aa * aa / 2 + (5 - t + 9 * cc + 4 * cc * cc) * pow(aa, 4) / 24
                                              + (61 - 58 * t + t * t + 600 * cc - 330 * ep2) * pow(aa, 6) / 720))
        if lat < 0 { north += 10_000_000 }
        let bands = Array("CDEFGHJKLMNPQRSTUVWXX")
        let band = bands[min(bands.count - 1, max(0, Int((lat + 80) / 8)))]
        return (zone, band, east, north)
    }

    // The Military Grid Reference System: UTM zone and band, a 100 km square, then metres to 1 m.
    static func mgrs(_ c: CLLocationCoordinate2D) -> String? {
        guard let u = utm(c) else { return nil }
        let setNumber = (u.zone - 1) % 6 + 1
        let columns = ["ABCDEFGH", "JKLMNPQR", "STUVWXYZ"][(setNumber - 1) % 3].map { $0 }
        let rows = Array("ABCDEFGHJKLMNPQRSTUV")
        let col = columns[(Int(u.east / 100000) - 1 + 8) % 8]
        let rowOffset = setNumber % 2 == 0 ? 5 : 0
        let row = rows[(Int(u.north / 100000) + rowOffset) % 20]
        let e = Int(u.east.rounded(.down)) % 100000, n = Int(u.north.rounded(.down)) % 100000
        return String(format: "%d%@ %@%@ %05d %05d", u.zone, String(u.band), String(col), String(row), e, n)
    }
}
