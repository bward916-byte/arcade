import Foundation

// A downloaded grid of who manages the land across the lower 48, about 110 metres to a cell, so "You are on"
// works with no signal. Layout: 4-byte header length, a JSON header, a table of row starts (4 bytes each,
// rows + 1), then each row as runs of (2-byte length, 1-byte code).
enum LandGrid {
    static let fileName = "landgrid.bin"

    private struct Head: Decodable {
        let lon0: Double, lat0: Double, dx: Double, dy: Double
        let cols: Int, rows: Int
        let codes: [String]
    }
    private struct Open { let head: Head; let data: Data; let table: Int }
    private static var open: Open?
    private static var tried = false

    // Called after the file is downloaded, so the next look-up opens the new one.
    static func reload() { open = nil; tried = false }

    private static func number(_ d: Data, _ at: Int) -> Int {
        Int(d[at]) | Int(d[at + 1]) << 8 | Int(d[at + 2]) << 16 | Int(d[at + 3]) << 24
    }

    private static func load() -> Open? {
        if let open { return open }
        if tried { return nil }
        tried = true
        let file = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0].appendingPathComponent(fileName)
        guard let data = try? Data(contentsOf: file, options: .mappedIfSafe), data.count > 8 else { return nil }
        let length = number(data, 0)
        guard length > 0, data.count > 4 + length,
              let head = try? JSONDecoder().decode(Head.self, from: data.subdata(in: 4..<(4 + length))) else { return nil }
        open = Open(head: head, data: data, table: 4 + length)
        return open
    }

    // The agency code for a spot: "BLM", "USFS", "ST" and so on; "" where no agency is listed (private land, mostly).
    // Nil when the file is not on the phone or the spot is outside it.
    static func code(lat: Double, lon: Double) -> String? {
        guard let g = load() else { return nil }
        let h = g.head, d = g.data
        let row = Int(((h.lat0 - lat) / h.dy).rounded(.down)), col = Int(((lon - h.lon0) / h.dx).rounded(.down))
        guard row >= 0, row < h.rows, col >= 0, col < h.cols else { return nil }
        let body = g.table + (h.rows + 1) * 4
        guard body <= d.count else { return nil }
        var at = body + number(d, g.table + row * 4)
        let end = body + number(d, g.table + (row + 1) * 4)
        guard end <= d.count else { return nil }
        var seen = 0
        while at + 3 <= end {
            seen += Int(d[at]) | Int(d[at + 1]) << 8
            if col < seen {
                let code = Int(d[at + 2])
                return code < h.codes.count ? h.codes[code] : "OTHER"
            }
            at += 3
        }
        return nil
    }
}
