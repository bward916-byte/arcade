import SwiftUI

// Spanish. When the person chose Spanish in the app (or, with no choice made, the phone is in Spanish), every piece of text
// the app shows is looked up in the Spanish list that ships with the app. Text with no entry stays as it is. Nothing is sent anywhere.
enum Spanish {
    static var on: Bool = {
        let choice = UserDefaults.standard.string(forKey: "appLang") ?? ""
        return choice.isEmpty ? Bundle.main.preferredLocalizations.first == "es" : choice == "es"
    }()
    // The Spanish list itself, read directly so the choice made in the app wins over the phone's language.
    private static let list: Bundle = Bundle.main.path(forResource: "es", ofType: "lproj").flatMap { Bundle(path: $0) } ?? Bundle.main
    private static var known: [String: String] = [:]

    // The language buttons in the app. The choice is kept, and the screens are drawn again in that language.
    static func choose(spanish: Bool) {
        on = spanish
        known.removeAll()
        UserDefaults.standard.set(spanish ? "es" : "en", forKey: "appLang")
    }
    // Text with a number or a name in it: the pattern it fits, and the Spanish with {0}, {1}... where those pieces go.
    private static let shapes: [(NSRegularExpression, String)] = {
        guard let url = Bundle.main.url(forResource: "SpanishShapes", withExtension: "json"), let data = try? Data(contentsOf: url),
              let rows = try? JSONSerialization.jsonObject(with: data) as? [[String]] else { return [] }
        return rows.compactMap { row in
            guard row.count == 2, let rx = try? NSRegularExpression(pattern: row[0], options: [.dotMatchesLineSeparators]) else { return nil }
            return (rx, row[1])
        }
    }()

    static func say(_ words: String) -> String {
        guard on, words.count > 1, words.count < 700 else { return words }
        if let done = known[words] { return done }
        let out = find(words) ?? words
        if known.count > 3000 { known.removeAll() }
        known[words] = out
        return out
    }

    private static func find(_ words: String) -> String? {
        let hit = list.localizedString(forKey: words, value: "\u{1}", table: nil)
        if hit != "\u{1}" { return hit }
        let ns = words as NSString
        for (rx, spanish) in shapes {
            guard let m = rx.firstMatch(in: words, range: NSRange(location: 0, length: ns.length)) else { continue }
            var out = spanish
            for g in 1..<m.numberOfRanges where m.range(at: g).location != NSNotFound {
                out = out.replacingOccurrences(of: "{\(g - 1)}", with: say(ns.substring(with: m.range(at: g))))
            }
            return out
        }
        return nil
    }
}

extension Spanish {
    // A post or comment as the site sends it. When it was written in the other language, the site's translation is shown.
    static func ours(_ d: [String: Any]) -> (words: String, translated: Bool) {
        let words = d["text"] as? String ?? "", lang = d["lang"] as? String ?? "", other = d["tr"] as? String ?? ""
        if (lang == "en" || lang == "es"), lang != (on ? "es" : "en"), !other.isEmpty { return (other, true) }
        return (words, false)
    }

    // The site's stored Spanish for public text: news, events and the like. Each piece is translated once by the site's
    // service and kept; a piece it does not have yet comes back in English and is in Spanish the next time.
    // Never used for private messages or for what a neighbor typed.
    static func stored(_ texts: [String]) async -> [String] {
        guard on else { return texts }
        let rx = try? NSRegularExpression(pattern: "\\d+(?:[.,:]\\d+)*")
        var keys: [String] = [], nums: [[String]] = []
        for t in texts {
            let ns = t as NSString
            var key = "", at = 0, found: [String] = []
            for (n, m) in (rx?.matches(in: t, range: NSRange(location: 0, length: ns.length)) ?? []).enumerated() {
                key += ns.substring(with: NSRange(location: at, length: m.range.location - at)) + "{\(n)}"
                found.append(ns.substring(with: m.range))
                at = m.range.location + m.range.length
            }
            keys.append(key + ns.substring(from: at))
            nums.append(found)
        }
        var got: [String: String] = [:]
        let ask = Array(Set(keys.filter { $0.count > 1 && $0.count <= 2000 }))
        var i = 0
        while i < ask.count {
            var part: [String] = [], size = 0
            while i < ask.count, part.count < 40, part.isEmpty || size + ask[i].count <= 9000 { size += ask[i].count; part.append(ask[i]); i += 1 }
            if let j = try? await Site.post("/api/es", ["t": part]), let es = j["es"] as? [String: String] { got.merge(es) { a, _ in a } }
        }
        return texts.enumerated().map { n, t in
            guard var es = got[keys[n]], !es.isEmpty else { return t }
            for (k, v) in nums[n].enumerated() { es = es.replacingOccurrences(of: "{\(k)}", with: v) }
            return es
        }
    }
}

// Every Text made from a string goes through the Spanish list first.
extension Text {
    init(_ words: String) { self.init(verbatim: Spanish.say(words)) }
}

// Two buttons, English and Español. The one in use is filled.
struct LanguageButtons: View {
    @AppStorage("appLang") private var appLang = ""

    var body: some View {
        HStack(spacing: 10) {
            Button { Haptic.tap(); Spanish.choose(spanish: false) } label: { Text(verbatim: "English").frame(maxWidth: .infinity) }
                .buttonStyle(MainButton(color: Spanish.on ? Look.grey : Look.green, words: Spanish.on ? Look.ink : .white))
            Button { Haptic.tap(); Spanish.choose(spanish: true) } label: { Text(verbatim: "Español").frame(maxWidth: .infinity) }
                .buttonStyle(MainButton(color: Spanish.on ? Look.green : Look.grey, words: Spanish.on ? .white : Look.ink))
        }
        .id(appLang)
    }
}
