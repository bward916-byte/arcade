import SwiftUI

// Spanish. When the phone (or the app's own language setting) is Spanish, every piece of text the app shows is looked up
// in the Spanish list that ships with the app. Text with no entry stays as it is.
enum Spanish {
    static let on = Bundle.main.preferredLocalizations.first == "es"
    private static var known: [String: String] = [:]
    private static let numbers = try? NSRegularExpression(pattern: "\\d+(?:[.,:]\\d+)*")
    // Entries with a name or other words in the middle, written with %@ where they go.
    private static let shapes: [(NSRegularExpression, String)] = {
        guard on, let list = Bundle.main.localizedString(forKey: "__shapes", value: "", table: nil).data(using: .utf8),
              let keys = try? JSONSerialization.jsonObject(with: list) as? [String] else { return [] }
        return keys.compactMap { key in
            let parts = key.components(separatedBy: "%@").map { NSRegularExpression.escapedPattern(for: $0) }
            guard let rx = try? NSRegularExpression(pattern: "^" + parts.joined(separator: "(.+?)") + "$", options: [.dotMatchesLineSeparators]) else { return nil }
            return (rx, key)
        }
    }()

    private static func entry(_ key: String) -> String? {
        let hit = Bundle.main.localizedString(forKey: key, value: "\u{1}", table: nil)
        return hit == "\u{1}" ? nil : hit
    }

    static func say(_ words: String) -> String {
        guard on, words.count > 1, words.count < 600 else { return words }
        if let done = known[words] { return done }
        let out = find(words) ?? words
        if known.count > 3000 { known.removeAll() }
        known[words] = out
        return out
    }

    private static func find(_ words: String) -> String? {
        if let hit = entry(words) { return hit }
        // Numbers are taken out, so "3 new" and "4 new" share one entry written as "{0} new".
        var nums: [String] = []
        var plain = words
        if let rx = numbers {
            let ns = words as NSString
            let found = rx.matches(in: words, range: NSRange(location: 0, length: ns.length))
            if !found.isEmpty {
                var built = "", at = 0
                for (n, m) in found.enumerated() {
                    built += ns.substring(with: NSRange(location: at, length: m.range.location - at)) + "{\(n)}"
                    nums.append(ns.substring(with: m.range))
                    at = m.range.location + m.range.length
                }
                plain = built + ns.substring(from: at)
            }
        }
        func refill(_ s: String) -> String {
            var out = s
            for (n, v) in nums.enumerated() { out = out.replacingOccurrences(of: "{\(n)}", with: v) }
            return out
        }
        if !nums.isEmpty, let hit = entry(plain) { return refill(hit) }
        let ns = plain as NSString
        for (rx, key) in shapes {
            guard let m = rx.firstMatch(in: plain, range: NSRange(location: 0, length: ns.length)), var hit = entry(key) else { continue }
            for g in 1..<m.numberOfRanges {
                guard let r = hit.range(of: "%@") else { break }
                hit.replaceSubrange(r, with: ns.substring(with: m.range(at: g)))
            }
            return refill(hit)
        }
        return nil
    }
}

// Every Text made from a string goes through the Spanish list first.
extension Text {
    init(_ words: String) { self.init(verbatim: Spanish.say(words)) }
}
