import Foundation
import SwiftUI

struct SiteError: LocalizedError {
    let message: String
    var errorDescription: String? { message }
}

// A news story, as the site sends it.
struct Story: Identifiable, Hashable {
    let id: String
    let title: String
    let body: String
    let image: String
    let link: String
    let ts: Double
}

// A for-sale, wanted, garage sale or service listing.
struct Listing: Identifiable, Hashable {
    let id: String
    let title: String
    let price: String
    let cat: String
    let area: String
    let text: String
    let addr: String
    let hours: String
    let saleFrom: String
    let to: String
    let photos: [String]
    let sold: Bool
    let ts: Double
    var beds = ""
    var baths = ""
    var size = ""
    var link = ""

    // A home's facts on one line, like: 3 bed · 2 bath · 1,400 sq ft.
    var homeLine: String { [beds.isEmpty ? "" : beds + " bed", baths.isEmpty ? "" : baths + " bath", size].filter { !$0.isEmpty }.joined(separator: " · ") }

    // Which page of the app it belongs on.
    var kind: String { ["wanted", "yardsale", "services", "needed", "oddjob", "homes"].contains(cat) ? cat : "sale" }
}

// Something on the calendar.
struct EventItem: Identifiable, Hashable {
    let id: String
    let day: String
    let title: String
    let when: String
    let place: String
    let text: String
    let tag: String
}

// A business or office in the directory.
struct Place: Identifiable, Hashable {
    let id: String
    let group: String
    let name: String
    let town: String
    let addr: String
    let hours: String
    let phone: String
    let note: String
}

struct Message: Identifiable, Hashable {
    let id: Int
    let mine: Bool
    let text: String
    let ts: Double
}

// One private conversation about a listing, post or event.
struct Conversation: Identifiable, Hashable {
    let id: String
    let topic: String
    let with: String
    let started: Bool
    let unread: Int
    let closed: Bool
    let ts: Double
    let messages: [Message]

    var who: String { with.isEmpty ? (started ? "the person who posted this" : "a neighbor who wrote to you") : with }
}

// A listing the signed-in person posted, with the token that lets them change it.
struct OwnListing: Identifiable, Hashable {
    let id: String
    let title: String
    var sold: Bool
    let token: String
}

// A place on the map: a park, a hike, a river spot and the like.
struct Spot: Identifiable, Hashable {
    let id: String
    let name: String
    let lat: Double
    let lon: Double
    let kind: String
    let text: String
}

// A school team's page of scores and schedules.
struct SportLink: Identifiable, Hashable {
    var id: String { name }
    let name: String
    let url: URL
}

struct AlertChoices {
    var roads = false
    var sales = false
    var replies = false
}

// Everything the app asks the website for.
enum Site {
    static let base = URL(string: "https://blythelocal.com")!

    static func photo(_ id: String) -> URL { base.appendingPathComponent("_blob").appendingPathComponent(id) }
    static func link(_ id: String) -> URL { base.appendingPathComponent("l").appendingPathComponent(id) }

    static func ago(_ ts: Double) -> String {
        let f = RelativeDateTimeFormatter()
        f.unitsStyle = .short
        return f.localizedString(for: Date(timeIntervalSince1970: ts / 1000), relativeTo: Date())
    }

    static func today() -> String { dayString(Date()) }
    static func dayString(_ date: Date) -> String {
        let f = DateFormatter()
        f.calendar = Calendar(identifier: .gregorian)
        f.locale = Locale(identifier: "en_US_POSIX")
        f.timeZone = TimeZone(identifier: "America/Los_Angeles")
        f.dateFormat = "yyyy-MM-dd"
        return f.string(from: date)
    }
    static func date(_ day: String) -> Date? {
        let f = DateFormatter()
        f.calendar = Calendar(identifier: .gregorian)
        f.locale = Locale(identifier: "en_US_POSIX")
        f.timeZone = TimeZone(identifier: "America/Los_Angeles")
        f.dateFormat = "yyyy-MM-dd HH:mm"
        return f.date(from: day + " 12:00")
    }
    static func niceDay(_ day: String) -> String {
        guard let d = date(day) else { return day }
        let f = DateFormatter()
        f.locale = Locale(identifier: "en_US")
        f.timeZone = TimeZone(identifier: "America/Los_Angeles")
        f.dateFormat = "EEEE, MMMM d"
        return f.string(from: d)
    }

    private static func text(_ d: [String: Any], _ key: String) -> String { d[key] as? String ?? "" }
    private static func number(_ d: [String: Any], _ key: String) -> Double { (d[key] as? NSNumber)?.doubleValue ?? 0 }

    private static func rows(_ path: String) async throws -> [[String: Any]] {
        var req = URLRequest(url: URL(string: path, relativeTo: base)!)
        req.timeoutInterval = 20
        let (data, _) = try await URLSession.shared.data(for: req)
        return (try JSONSerialization.jsonObject(with: data) as? [[String: Any]]) ?? []
    }

    // Sends JSON and reads the answer. The site's own words are used when it says no.
    static func post(_ path: String, _ body: [String: Any]) async throws -> [String: Any] {
        var req = URLRequest(url: URL(string: path, relativeTo: base)!)
        req.httpMethod = "POST"
        req.timeoutInterval = 20
        req.setValue("application/json", forHTTPHeaderField: "Content-Type")
        req.httpBody = try JSONSerialization.data(withJSONObject: body)
        let (data, response) = try await URLSession.shared.data(for: req)
        let answer = (try? JSONSerialization.jsonObject(with: data) as? [String: Any]) ?? [:]
        let status = (response as? HTTPURLResponse)?.statusCode ?? 0
        if status < 200 || status >= 300 {
            throw SiteError(message: answer["error"] as? String ?? answer["message"] as? String ?? "That did not work. Please try again.")
        }
        return answer
    }

    // The same, for answers that are a list.
    static func postRows(_ path: String, _ body: [String: Any]) async throws -> [[String: Any]] {
        var req = URLRequest(url: URL(string: path, relativeTo: base)!)
        req.httpMethod = "POST"
        req.timeoutInterval = 20
        req.setValue("application/json", forHTTPHeaderField: "Content-Type")
        req.httpBody = try JSONSerialization.data(withJSONObject: body)
        let (data, response) = try await URLSession.shared.data(for: req)
        let status = (response as? HTTPURLResponse)?.statusCode ?? 0
        if status < 200 || status >= 300 {
            let answer = (try? JSONSerialization.jsonObject(with: data) as? [String: Any]) ?? [:]
            throw SiteError(message: answer["error"] as? String ?? "That did not work. Please try again.")
        }
        return (try JSONSerialization.jsonObject(with: data) as? [[String: Any]]) ?? []
    }

    // Private messages. They live on the site; the app only reads and sends them.
    static func inbox(_ key: String) async throws -> [Conversation] {
        var out: [Conversation] = []
        for t in try await postRows("/api/pm/list", ["key": key]) {
            guard let id = t["id"] as? String else { continue }
            var lines: [Message] = []
            for (n, m) in ((t["msgs"] as? [[String: Any]]) ?? []).enumerated() {
                lines.append(Message(id: n, mine: (m["mine"] as? Bool) ?? false, text: text(m, "text"), ts: number(m, "ts")))
            }
            out.append(Conversation(id: id, topic: text(t, "topic"), with: text(t, "with"), started: (t["started"] as? Bool) ?? false,
                                    unread: (t["unread"] as? NSNumber)?.intValue ?? 0, closed: (t["closed"] as? Bool) ?? false, ts: number(t, "ts"), messages: lines))
        }
        return out
    }

    static func send(_ key: String, listing: String = "", thread: String = "", text: String, name: String) async throws {
        var body: [String: Any] = ["key": key, "text": text, "name": name]
        if !listing.isEmpty { body["listing"] = listing }
        if !thread.isEmpty { body["thread"] = thread }
        _ = try await post("/api/pm/send", body)
    }

    // action is read, block or report.
    static func mark(_ key: String, thread: String, action: String) async throws {
        _ = try await post("/api/pm/mark", ["key": key, "thread": thread, "action": action])
    }

    // Adds an event to the calendar. It shows to everyone once it has been checked.
    static func addEvent(_ fields: [String: Any]) async throws {
        _ = try await post("/api/meetups", fields)
    }

    // Tells the owner a listing looks wrong.
    static func report(listing id: String) async throws {
        _ = try await post("/api/ads/" + id + "/report", [:])
    }

    // Sends one photo and gets back the id the listing keeps.
    static func uploadPhoto(_ jpeg: Data) async throws -> String {
        var req = URLRequest(url: URL(string: "/api/photos", relativeTo: base)!)
        req.httpMethod = "POST"
        req.timeoutInterval = 60
        req.setValue("image/jpeg", forHTTPHeaderField: "Content-Type")
        let (data, response) = try await URLSession.shared.upload(for: req, from: jpeg)
        let answer = (try? JSONSerialization.jsonObject(with: data) as? [String: Any]) ?? [:]
        let status = (response as? HTTPURLResponse)?.statusCode ?? 0
        guard status >= 200, status < 300, let id = answer["id"] as? String else {
            throw SiteError(message: answer["error"] as? String ?? "A photo could not be sent. Try again, or post without it.")
        }
        return id
    }

    // Posts a listing for someone who is signed in. It shows on the site right away.
    static func postListing(_ key: String, _ fields: [String: Any]) async throws {
        var body = fields
        body["key"] = key
        let answer = try await post("/api/ads", body)
        if (answer["published"] as? Bool) != true { throw SiteError(message: "Your sign-in ran out. Sign in again and post once more.") }
    }

    static func myListings(_ key: String) async throws -> [OwnListing] {
        var out: [OwnListing] = []
        for d in try await postRows("/api/ads/mine", ["key": key]) {
            guard let id = d["id"] as? String else { continue }
            out.append(OwnListing(id: id, title: text(d, "title"), sold: (d["sold"] as? Bool) ?? false, token: text(d, "token")))
        }
        return out
    }

    // action is sold, unsold or delete.
    static func manage(_ item: OwnListing, action: String) async throws {
        _ = try await post("/api/ads/" + item.id + "/manage", ["token": item.token, "action": action])
    }

    static func news() async throws -> [Story] {
        var out: [Story] = []
        for row in try await rows("/api/docs/posts") {
            guard let id = row["id"] as? String, let d = row["data"] as? [String: Any], text(d, "board") == "alerts", text(d, "parent").isEmpty else { continue }
            let whole = text(d, "text").replacingOccurrences(of: "(Automated update.)", with: "").trimmingCharacters(in: .whitespacesAndNewlines)
            if whole.isEmpty { continue }
            var title = whole
            var body = ""
            if let cut = whole.firstIndex(of: "\n"), whole.distance(from: whole.startIndex, to: cut) <= 140 {
                title = String(whole[..<cut])
                body = String(whole[whole.index(after: cut)...]).trimmingCharacters(in: .whitespacesAndNewlines)
            } else if whole.count > 90 {
                title = String(whole.prefix(90)) + "…"
                body = whole
            }
            let image = text(d, "img")
            out.append(Story(id: id, title: title, body: body, image: image.hasPrefix("https://") ? image : "", link: text(d, "url"), ts: number(d, "ts")))
        }
        return out.sorted { $0.ts > $1.ts }
    }

    static func listings() async throws -> [Listing] {
        var out: [Listing] = []
        for row in try await rows("/api/docs/listings") {
            guard let id = row["id"] as? String, let d = row["data"] as? [String: Any] else { continue }
            let title = text(d, "title")
            if title.isEmpty { continue }
            out.append(Listing(id: id, title: title, price: text(d, "price"), cat: text(d, "cat"), area: text(d, "area"), text: text(d, "text"),
                               addr: text(d, "addr"), hours: text(d, "hours"), saleFrom: text(d, "saleFrom"), to: text(d, "to"),
                               photos: (d["photos"] as? [String]) ?? [], sold: (d["sold"] as? Bool) ?? false, ts: number(d, "ts"),
                               beds: text(d, "beds"), baths: text(d, "baths"), size: text(d, "size"), link: text(d, "link")))
        }
        return out.sorted { $0.ts > $1.ts }
    }

    // The lists kept with the website: events we found ourselves and the business directory.
    static func appData() async throws -> (events: [EventItem], groups: [String], places: [Place], sports: [SportLink], spots: [Spot], spotKinds: [String: String]) {
        var req = URLRequest(url: URL(string: "/app-data.json", relativeTo: base)!)
        req.timeoutInterval = 20
        let (data, _) = try await URLSession.shared.data(for: req)
        guard let top = try JSONSerialization.jsonObject(with: data) as? [String: Any] else { return ([], [], [], [], [], [:]) }
        var events: [EventItem] = []
        for (n, e) in ((top["events"] as? [[String: Any]]) ?? []).enumerated() {
            events.append(EventItem(id: "ours\(n)", day: text(e, "day"), title: text(e, "title"), when: text(e, "when"), place: text(e, "where"), text: text(e, "text"), tag: "Event"))
        }
        var places: [Place] = []
        for (n, f) in ((top["find"] as? [[String: Any]]) ?? []).enumerated() {
            places.append(Place(id: "p\(n)", group: text(f, "group"), name: text(f, "name"), town: text(f, "where"), addr: text(f, "addr"),
                                hours: text(f, "hours"), phone: text(f, "phone"), note: text(f, "note")))
        }
        var sports: [SportLink] = []
        for s in (top["sports"] as? [[String: Any]]) ?? [] {
            if let url = URL(string: text(s, "url")), !text(s, "name").isEmpty { sports.append(SportLink(name: text(s, "name"), url: url)) }
        }
        var spots: [Spot] = []
        for (n, p) in ((top["spots"] as? [[String: Any]]) ?? []).enumerated() {
            let lat = number(p, "lat"), lon = number(p, "lon")
            if lat == 0 || lon == 0 || text(p, "name").isEmpty { continue }
            spots.append(Spot(id: "s\(n)", name: text(p, "name"), lat: lat, lon: lon, kind: text(p, "cat"), text: text(p, "text")))
        }
        return (events, (top["groups"] as? [String]) ?? [], places, sports, spots, (top["spotCats"] as? [String: String]) ?? [:])
    }

    // Events people posted on the site.
    static func postedEvents() async throws -> [EventItem] {
        var out: [EventItem] = []
        for row in try await rows("/api/meetups") {
            guard let id = row["id"] as? String, let d = row["data"] as? [String: Any] else { continue }
            let day = text(d, "day"), title = text(d, "title")
            if day.isEmpty || title.isEmpty { continue }
            out.append(EventItem(id: id, day: day, title: title, when: text(d, "when"), place: text(d, "where"), text: text(d, "text"), tag: "Event"))
        }
        return out
    }

    static func sendCode(_ email: String) async throws {
        _ = try await post("/api/reviews/signin", ["email": email])
    }

    static func useCode(_ email: String, _ code: String) async throws -> String {
        let answer = try await post("/api/reviews/code", ["email": email, "code": code])
        guard let key = answer["key"] as? String, !key.isEmpty else { throw SiteError(message: "That code did not work. Ask for a new one.") }
        return key
    }

    static func alerts(_ key: String, set: [String: Bool]? = nil) async throws -> AlertChoices {
        var body: [String: Any] = ["key": key]
        if let set = set { body["set"] = set }
        let a = try await post("/api/me/alerts", body)
        return AlertChoices(roads: (a["roads"] as? Bool) ?? false, sales: (a["sales"] as? Bool) ?? false, replies: (a["replies"] as? Bool) ?? false)
    }

    static func deleteAccount(_ key: String) async throws {
        _ = try await post("/api/me/delete", ["key": key, "confirm": "delete"])
    }
}

// The topic shown on a news story, picked from its words the same way the website does.
struct Topic {
    let name: String
    let symbol: String
    let color: Color

    private static let all: [(String, String, Color, String)] = [
        ("Traffic", "cone.fill", Color(red: 0.76, green: 0.25, blue: 0.05), #"\b(chp|traffic|crash|collision|i-10|interstate|highway|freeway|road ?work|lane closure|caltrans|detour)\b"#),
        ("Sports", "sportscourt.fill", Color(red: 0.11, green: 0.31, blue: 0.85), #"\b(yellow jackets|football|basketball|baseball|softball|soccer|volleyball|wrestling|maxpreps|varsity|playoffs?)\b"#),
        ("Water", "drop.fill", Color(red: 0.01, green: 0.41, blue: 0.63), #"\b(colorado river|reservoirs?|lake mead|lake powell|irrigation|lower basin|drought|acre-feet|canals?|water (district|supply|cuts?|conservation))\b"#),
        ("Weather", "cloud.sun.fill", Color(red: 0.49, green: 0.23, blue: 0.93), #"\b(weather|forecast|storms?|heat advisory|wind advisory|flood(ing)?|rainfall|national weather service)\b"#),
        ("Outdoors", "tree.fill", Color(red: 0.18, green: 0.42, blue: 0.23), #"\b(blm|camping|campgrounds?|trails?|hunting|fishing|wildlife|refuge|hik(e|ing)|off-road|ohv|rockhound(ing)?)\b"#),
        ("Schools", "graduationcap.fill", Color(red: 0.06, green: 0.46, blue: 0.43), #"\b(schools?|students?|college|school board|graduat\w+)\b"#),
        ("Safety", "shield.fill", Color(red: 0.73, green: 0.11, blue: 0.11), #"\b(police|sheriff|firefighters?|cal fire|arrest(ed)?|emergency|evacuat\w+|scam)\b"#),
        ("Government", "building.columns.fill", Color(red: 0.28, green: 0.33, blue: 0.41), #"\b(city council|county|supervisors|ordinance|city of blythe|election|budget|grant)\b"#),
        ("Business", "briefcase.fill", Color(red: 0.71, green: 0.33, blue: 0.04), #"\b(business(es)?|store|restaurant|hiring|jobs?|solar|grand opening)\b"#)
    ]

    static func named(_ name: String) -> Topic {
        if let t = all.first(where: { $0.0 == name }) { return Topic(name: t.0, symbol: t.1, color: t.2) }
        return Topic(name: "Local news", symbol: "newspaper.fill", color: Look.green)
    }

    static func of(_ story: Story) -> Topic {
        for words in [story.title, story.body] {
            for t in all where words.range(of: t.3, options: [.regularExpression, .caseInsensitive]) != nil {
                return Topic(name: t.0, symbol: t.1, color: t.2)
            }
        }
        return Topic(name: "Local news", symbol: "newspaper.fill", color: Look.green)
    }
}
