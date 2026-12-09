import Foundation

// Guide search that knows the words campers use for the same thing: "sewer", "black tank" and "honey wagon" all find the dump stations.
// The word lists come from the site with the guide, so the app and the website search the same way.
struct GuideSearch {
    // One list for each word of the search: the word itself and every word that means the same.
    private let lists: [[String]]

    init(_ raw: String, syn rawSyn: [[String]], stop: [String]) {
        let q = GuideSearch.plain(raw)
        let syn = rawSyn.map { $0.map(GuideSearch.plain) }
        if q.isEmpty { lists = []; return }
        let whole = syn.filter { $0.contains(q) }
        if !whole.isEmpty { lists = [Array(Set([q] + whole.flatMap { $0 }))]; return }
        var out: [[String]] = []
        var rest = " " + q + " "
        // Phrases first, such as "side by side" or "black tank".
        for group in syn {
            for term in group where term.contains(" ") && rest.contains(" " + term + " ") {
                out.append(group)
                rest = rest.replacingOccurrences(of: " " + term + " ", with: " ")
            }
        }
        let stops = Set(stop)
        for word in rest.split(separator: " ").map(String.init) where word.count >= 2 && !stops.contains(word) {
            var one = word
            if one.hasSuffix("es") { one = String(one.dropLast(2)) } else if one.hasSuffix("s") { one = String(one.dropLast()) }
            let groups = syn.filter { $0.contains(word) || $0.contains(one) }
            out.append(Array(Set([word, one] + groups.flatMap { $0 })))
        }
        lists = out
    }

    var isEmpty: Bool { lists.isEmpty }

    // Lower case, letters and digits only, one space between words. Apostrophes go, so "Pattie's" is found by "pattie".
    static func plain(_ text: String) -> String {
        var out = ""
        for ch in text.lowercased() {
            if ch == "'" || ch == "\u{2019}" { continue }
            out.append(ch.isLetter || ch.isNumber || ch == "&" ? ch : " ")
        }
        return out.split(separator: " ").joined(separator: " ")
    }

    // True when the text has, for every word searched, that word or one that means the same.
    func matches(_ text: String) -> Bool {
        if lists.isEmpty { return false }
        let hay = " " + GuideSearch.plain(text) + " "
        return lists.allSatisfy { terms in
            // A price in dollars answers a how-much question.
            if terms.contains("cost") && text.contains("$") { return true }
            return terms.contains { term in
                hay.contains(" " + term + " ") || hay.contains(" " + term + "s ") || hay.contains(" " + term + "es ")
            }
        }
    }
}
