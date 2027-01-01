import Foundation
import SwiftUI
import UIKit

struct SiteError: LocalizedError {
    let message: String
    var errorDescription: String? { message }
}

// A news story, as the site sends it.
// Something new on the site, shown once as a card in the feed.
struct NewThing: Identifiable, Hashable {
    let id: String
    let day: String
    let title: String
    let words: String
    let button: String
    let page: String       // the History page its button opens
}

// One thing a signed-in person posted, for the My posts list.
struct PostedItem: Identifiable, Hashable {
    let id: String
    let type: String       // post, event, review or note
    let kind: String
    let title: String
    let ts: Double
    let replies: Int
    let waiting: Bool
}

struct Story: Identifiable, Hashable {
    let id: String
    let title: String
    let body: String
    let image: String
    let link: String
    let ts: Double
    var neighbor = ""          // who posted it, when a neighbor did
    var town = ""
    var replies: [Reply] = []
    var kind = ""              // a neighbor's post: news, pets, jobs or help
    var pet = ""
    var up = 0             // how many people found it helpful
    var talk = ""          // a news article's comment thread on the question board, once it has one
    var translated = false // the words shown are the site's translation of what the neighbor wrote
    var canMessage = false // posted by someone signed in, so a private message can reach them
    var who = false        // signed in under the name shown, so it opens their profile

    // The address that opens this on the website.
    var shareURL: URL { URL(string: Site.base.absoluteString + "/p/" + (neighbor.isEmpty ? id : String(id.dropFirst()))) ?? Site.base }
    // The question-board thread that Helpful and replies go to. A news article gets one the first time someone uses it.
    func thread() async throws -> String {
        if id.hasPrefix("nws-") || id.hasPrefix("wind-") {
            if !talk.isEmpty { return talk }
            return try await Site.headsThread(id, title: title)
        }
        if !neighbor.isEmpty { return String(id.dropFirst()) }
        if !talk.isEmpty { return talk }
        return try await Site.articleThread(id)
    }
}

// One comment or reply in a thread. A reply to a comment sits one step under it, as on the website.
struct Reply: Identifiable, Hashable {
    let id: String
    let name: String
    let text: String
    var depth = 0
    var ts: Double = 0
    var up = 0
    var waiting = false    // sent from this phone and still being checked
    var translated = false // the words shown are the site's translation
    var edited = false
    var who = false        // signed in under the name shown, so it opens their profile
    var photos: [String] = []   // photos added to the comment, shown once checked
    var local: [UIImage] = []   // photos just sent from this phone
}

// What people said about a news article.
struct Talk {
    let qid: String
    let up: Int
    let replies: [Reply]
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
    var run = ""
    var from = ""
    var lic = ""
    var phone = ""
    var lat: Double? = nil
    var lon: Double? = nil

    // A home's facts on one line, like: 3 bed · 2 bath · 1,400 sq ft.
    var homeLine: String { [beds.isEmpty ? "" : beds + " bed", baths.isEmpty ? "" : baths + " bath", size].filter { !$0.isEmpty }.joined(separator: " · ") }

    // Which page of the app it belongs on.
    // Odd jobs were folded into Service wanted, so older ones show there.
    var kind: String { cat == "oddjob" ? "needed" : ["wanted", "yardsale", "services", "needed", "rent", "rentgear", "space", "handneed", "handoffer"].contains(cat) ? cat : "sale" }
    // Produce, eggs, plants and home-made goods: the "Grown and made in the valley" shelf.
    var local: Bool { ["produce", "eggs", "plants"].contains(cat) }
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
    var posted = false     // true when a neighbor added it, so it can be reported
    var link = ""          // the event's own page, when it came from a city calendar
    var flyer = ""         // the number of the city's flyer for it, when there is one
    var canMessage = false // posted by someone signed in, so a private message can reach them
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
    let logo: String
    var site = ""         // its own website
}

struct Message: Identifiable, Hashable {
    let id: String
    let thread: String
    let mine: Bool
    let text: String
    let ts: Double
    var photo = ""
    var photoState = ""      // ok, waiting, rejected or gone
    var myReact = ""
    var theirReact = ""
}

// One private conversation about a listing, post or event.
struct Conversation: Identifiable, Hashable {
    let id: String
    let topic: String
    let with: String
    let started: Bool
    var unread: Int
    let closed: Bool
    let ts: Double
    var messages: [Message]
    var person = ""          // the same for every conversation with one person
    var known = false        // the name is theirs, so it opens their profile
    var more = 0             // older messages not sent along
    var theySaw: Double = 0
    var typing = false
    var about = ""           // listing, post, event or person
    var muted = false        // no emails about this conversation
}

// A listing the signed-in person posted, with the token that lets them change it.
struct OwnListing: Identifiable, Hashable {
    let id: String
    let title: String
    var sold: Bool
    let token: String
    var held = false      // the check did not pass it, so others do not see it
    var waiting = false   // the check has not run yet
}

// A neighbor's review of a service listed on Blythe Local.
struct Review: Identifiable, Hashable {
    let id: String
    let listing: String
    let stars: Int
    let text: String
    let name: String
    let ts: Double
    var first: Double = 0    // when it was first posted, for a review that was updated later
    var was = 0              // how many stars it had before the update
    var mine = false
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
    var jobs = false
    var news = false
    var jobWords = ""   // only openings with these words, such as "teacher, CDL"; empty means every one
}

// Everything the app asks the website for.
enum Site {
    static let base = URL(string: "https://blythelocal.com")!

    static func photo(_ id: String) -> URL { base.appendingPathComponent("_blob").appendingPathComponent(id) }
    static func link(_ id: String) -> URL { base.appendingPathComponent("l").appendingPathComponent(id) }

    static func ago(_ ts: Double) -> String {
        let f = RelativeDateTimeFormatter()
        f.unitsStyle = .short
        if Spanish.on { f.locale = Locale(identifier: "es_MX") }
        return f.localizedString(for: Date(timeIntervalSince1970: ts / 1000), relativeTo: Date())
    }

    // The date a story was posted, then how long ago: "Dec 19 · 2 hr. ago". The year shows when it is not this year.
    static func stamp(_ ts: Double) -> String {
        let when = Date(timeIntervalSince1970: ts / 1000), zone = TimeZone(identifier: "America/Los_Angeles") ?? .current
        var cal = Calendar(identifier: .gregorian)
        cal.timeZone = zone
        let f = DateFormatter()
        f.locale = Locale(identifier: Spanish.on ? "es_MX" : "en_US")
        f.timeZone = zone
        f.setLocalizedDateFormatFromTemplate(cal.component(.year, from: when) == cal.component(.year, from: Date()) ? "MMMd" : "yMMMd")
        return f.string(from: when) + " · " + ago(ts)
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

    // True when the last load had to fall back on the copy saved on the phone.
    static var usedSavedCopy = false

    private static func savedFile(_ path: String) -> URL {
        let name = path.replacingOccurrences(of: "/", with: "_")
        return FileManager.default.urls(for: .cachesDirectory, in: .userDomainMask)[0].appendingPathComponent("site" + name)
    }

    // Reads from the website and keeps a copy. With no signal, the last copy is used, so the app still opens with something to read.
    private static func fetch(_ path: String) async throws -> Data {
        var req = URLRequest(url: URL(string: path, relativeTo: base)!)
        req.timeoutInterval = 20
        do {
            let (data, response) = try await URLSession.shared.data(for: req)
            let status = (response as? HTTPURLResponse)?.statusCode ?? 0
            if status < 200 || status >= 300 { throw SiteError(message: "The site did not answer.") }
            try? data.write(to: savedFile(path), options: .atomic)
            return data
        } catch {
            if let saved = try? Data(contentsOf: savedFile(path)) { usedSavedCopy = true; return saved }
            throw error
        }
    }

    private static func rows(_ path: String) async throws -> [[String: Any]] {
        let data = try await fetch(path)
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
#if DEBUG
        if Demo.on { return Demo.inbox() }
#endif
        return conversations(try await postRows("/api/pm/list", ["key": key, "v2": true]))
    }

    private static func conversations(_ rows: [[String: Any]]) -> [Conversation] {
        var out: [Conversation] = []
        for t in rows {
            guard let id = t["id"] as? String else { continue }
            var lines: [Message] = []
            for m in (t["msgs"] as? [[String: Any]]) ?? [] {
                let mine = (m["mine"] as? Bool) ?? false, ts = number(m, "ts")
                lines.append(Message(id: "\(id)\(mine ? "m" : "t")\(Int64(ts))", thread: id, mine: mine, text: text(m, "text"), ts: ts,
                                     photo: text(m, "photo"), photoState: text(m, "photoState"), myReact: text(m, "myR"), theirReact: text(m, "theirR")))
            }
            out.append(Conversation(id: id, topic: text(t, "topic"), with: text(t, "with"), started: (t["started"] as? Bool) ?? false,
                                    unread: (t["unread"] as? NSNumber)?.intValue ?? 0, closed: (t["closed"] as? Bool) ?? false, ts: number(t, "ts"), messages: lines,
                                    person: text(t, "person"), known: (t["known"] as? Bool) ?? false, more: Int(number(t, "more")), theySaw: number(t, "theySaw"),
                                    typing: (t["typing"] as? Bool) ?? false, about: text(t, "about"), muted: (t["muted"] as? Bool) ?? false))
        }
        return out
    }

    // The chat on screen, asked for every few seconds. It marks what is there as read and says whether the other person is typing.
    static func openChat(_ key: String, threads: [String], typing: Bool, all: Bool) async throws -> [Conversation] {
#if DEBUG
        if Demo.on { return Demo.inbox().filter { threads.contains($0.id) } }
#endif
        return conversations(try await postRows("/api/pm/open", ["key": key, "threads": threads, "typing": typing, "all": all]))
    }

    // A reaction on one message. An empty one takes it off.
    static func react(_ key: String, thread: String, ts: Double, mine: Bool, with e: String) async throws {
        _ = try await post("/api/pm/react", ["key": key, "thread": thread, "ts": Int64(ts), "mine": mine, "e": e])
    }

    // A neighbor's public profile, with their contribution points when they have any.
    static func person(_ name: String) async -> Person? {
#if DEBUG
        if Demo.on { return Demo.person }
#endif
        var at = URLComponents(string: base.absoluteString + "/api/person")
        at?.queryItems = [URLQueryItem(name: "name", value: name)]
        guard let url = at?.url, let (data, response) = try? await URLSession.shared.data(from: url), (response as? HTTPURLResponse)?.statusCode == 200,
              let p = (try? JSONSerialization.jsonObject(with: data)) as? [String: Any] else { return nil }
        var out = Person(name: text(p, "name"), town: text(p, "town"), since: text(p, "since"), work: text(p, "work"), likes: text(p, "likes"), bio: text(p, "bio"), canMessage: (p["msg"] as? Bool) ?? false)
        out.posts = ((p["posts"] as? [[String: Any]]) ?? []).map { PersonPost(id: text($0, "id"), text: text($0, "text"), ts: number($0, "ts"), photo: text($0, "photo"), comments: Int(number($0, "comments"))) }
        if let all = (try? JSONSerialization.jsonObject(with: await fetch("/api/people"))) as? [String: [String: Any]], let c = all[out.name.lowercased()] {
            out.points = Int(number(c, "score"))
            out.top = (c["top"] as? Bool) ?? false
            out.counts = [("post", "posts", "posts"), ("event", "events", "events"), ("review", "reviews", "reviews"), ("note added to an answer", "notes added to answers", "notes")].compactMap { one, many, key in
                let n = Int(number(c, key))
                return n == 0 ? nil : "\(n) " + Spanish.say(n == 1 ? one : many)
            }.joined(separator: " · ")
        }
        return out
    }

    static func report(person name: String) async throws {
        _ = try await post("/api/person/report", ["name": name])
    }

    // Hides that person's posts and comments for this account and stops their messages. Undone from the account screen.
    static func block(person name: String, key: String) async throws {
        _ = try await post("/api/person/block", ["name": name, "key": key])
    }

    // Your own profile. With "save", what you wrote is kept; new words show to neighbors once they have been checked.
    static func profile(_ key: String, save: MyProfile? = nil) async throws -> MyProfile {
#if DEBUG
        if Demo.on { return Demo.mine }
#endif
        var body: [String: Any] = ["key": key]
        if let p = save { body["set"] = ["bio": p.bio, "work": p.work, "likes": p.likes, "town": p.town, "since": p.since, "nomsg": !p.open] as [String: Any] }
        let j = try await post("/api/me/profile", body), me = (j["me"] as? [String: Any]) ?? [:]
        return MyProfile(bio: text(me, "bio"), work: text(me, "work"), likes: text(me, "likes"), town: text(me, "town"), since: text(me, "since"),
                         open: !((j["nomsg"] as? Bool) ?? false), waiting: (j["waiting"] as? Bool) ?? false, flag: text(j, "flag"))
    }

    // A title and details written from a few rough words, the same helper the website's ad form uses.
    static func adHelp(_ words: String) async throws -> (title: String, text: String) {
        let started = try await post("/api/adhelp", ["words": words])
        guard let id = started["id"] as? String, let url = URL(string: base.absoluteString + "/api/adhelp/" + id) else { throw SiteError(message: "That did not work. Please try again.") }
        for _ in 0..<20 {
            try await Task.sleep(nanoseconds: 2_000_000_000)
            guard let (data, _) = try? await URLSession.shared.data(from: url), let j = (try? JSONSerialization.jsonObject(with: data)) as? [String: Any] else { continue }
            if (j["ready"] as? Bool) == true { return (text(j, "title"), text(j, "text")) }
        }
        throw SiteError(message: "The writing helper is busy. Please write this one yourself.")
    }

    // One count of which app screen was opened, kept with the website's own page counts. Nothing about the person is sent.
    static func hit(_ page: String) {
        #if !DEBUG
        if page.isEmpty { return }
        Task { _ = try? await post("/api/hit", ["page": "app-" + page, "from": "app"]) }
        #endif
    }

    // The words with their spelling and grammar corrected. The service that does it answers within a few seconds when it is running.
    static func polish(_ key: String, _ words: String) async throws -> String {
        let started = try await post("/api/polish", ["key": key, "text": words])
        guard let id = started["id"] as? String, let url = URL(string: base.absoluteString + "/api/polish/" + id) else { throw SiteError(message: "That did not work. Please try again.") }
        for _ in 0..<30 {
            try await Task.sleep(nanoseconds: 1_500_000_000)
            guard let (data, _) = try? await URLSession.shared.data(from: url), let j = (try? JSONSerialization.jsonObject(with: data)) as? [String: Any] else { continue }
            if (j["ready"] as? Bool) == true {
                let fixed = text(j, "text").trimmingCharacters(in: .whitespacesAndNewlines)
                if !fixed.isEmpty { return fixed }
                break
            }
        }
        throw SiteError(message: "The writing helper is not answering right now. You can save your words as they are and fix them later.")
    }

    @discardableResult
    static func send(_ key: String, listing: String = "", post about: String = "", event: String = "", thread: String = "", to: String = "", text: String, name: String, photo: String = "") async throws -> (thread: String, ts: Double) {
        var body: [String: Any] = ["key": key, "text": text, "name": name]
        if !photo.isEmpty { body["photo"] = photo }
        if !to.isEmpty { body["to"] = to }
        if !listing.isEmpty { body["listing"] = listing }
        if !about.isEmpty { body["post"] = about }
        if !event.isEmpty { body["event"] = event }
        if !thread.isEmpty { body["thread"] = thread }
        let j = try await post("/api/pm/send", body)
        return (j["thread"] as? String ?? "", (j["ts"] as? NSNumber)?.doubleValue ?? 0)
    }

    // action is read, block or report.
    static func mark(_ key: String, thread: String, action: String) async throws {
        _ = try await post("/api/pm/mark", ["key": key, "thread": thread, "action": action])
    }

    static func reviews() async throws -> [Review] {
        var out: [Review] = []
        for row in try await postRows("/api/reviews/list", ["key": Keychain.read("memberKey")]) {
            guard let id = row["id"] as? String, let d = row["data"] as? [String: Any] else { continue }
            let stars = (d["stars"] as? NSNumber)?.intValue ?? 0
            if stars < 1 || text(d, "listing").isEmpty { continue }
            out.append(Review(id: id, listing: text(d, "listing"), stars: min(stars, 5), text: text(d, "text"), name: text(d, "name"), ts: number(d, "ts"),
                              first: number(d, "first"), was: Int(number(d, "was")), mine: (row["mine"] as? Bool) ?? false))
        }
        return out
    }

    // The owner takes something down: a review, a listing. The server checks who is asking.
    static func remove(_ path: String) async throws {
        var req = URLRequest(url: URL(string: path, relativeTo: base)!)
        req.httpMethod = "DELETE"
        req.timeoutInterval = 20
        let (_, response) = try await URLSession.shared.data(for: req)
        let status = (response as? HTTPURLResponse)?.statusCode ?? 0
        if status < 200 || status >= 300 { throw SiteError(message: "That did not work. Please try again.") }
    }

    // One review per person per service; sending again updates it, and it then says so.
    static func postReview(_ key: String, listing: String, stars: Int, text: String, name: String) async throws {
        _ = try await post("/api/reviews", ["key": key, "listing": listing, "stars": stars, "text": text, "name": name])
    }

    // Adds an event to the calendar. It shows to everyone once it has been checked.
    static func addEvent(_ fields: [String: Any]) async throws {
        _ = try await post("/api/meetups", fields)
    }

    // Tells the owner a neighbor's post or event looks wrong. kind is questions or meetups.
    static func report(kind: String, id: String) async throws {
        _ = try await post("/api/" + kind + "/" + id + "/report", [:])
    }

    // Tells the owner one comment under a post looks wrong.
    static func report(thread id: String, reply aid: String) async throws {
        _ = try await post("/api/questions/" + id + "/report", ["aid": aid])
    }

    // What the city's calendars list, each with its page and its flyer when the city posted one.
    static func cityEvents() async -> [EventItem] {
        guard let rows = await Dash.json(base.absoluteString + "/api/city-events") as? [[String: Any]] else { return [] }
        var out: [EventItem] = []
        for (n, e) in rows.enumerated() {
            let title = text(e, "title"), day = text(e, "day")
            if title.isEmpty || day.isEmpty { continue }
            var flyer = ""
            if let r = text(e, "flyer").range(of: "/DocumentCenter/View/[0-9]+", options: .regularExpression) {
                flyer = String(text(e, "flyer")[r]).components(separatedBy: "/").last ?? ""
            }
            let words = [text(e, "text"), text(e, "by").isEmpty ? "" : "From the " + text(e, "by") + " calendar."].filter { !$0.isEmpty }.joined(separator: " ")
            out.append(EventItem(id: "city\(n)" + day, day: day, title: title, when: text(e, "when"), place: text(e, "where"), text: words, tag: "Event", link: text(e, "url"), flyer: flyer))
        }
        return out
    }

    // On this day in valley history: month, day, year, what happened. Read from the same list the website's timeline uses.
    static func historyDays() async -> [(month: Int, day: Int, year: Int, words: String)] {
        guard let url = URL(string: base.absoluteString + "/timeline.js"), let (data, _) = try? await URLSession.shared.data(from: url),
              let js = String(data: data, encoding: .utf8), let at = js.range(of: "window.blytheDays"),
              let open = js.range(of: "[", range: at.upperBound..<js.endIndex), let close = js.range(of: "];", range: open.lowerBound..<js.endIndex),
              let rows = try? JSONSerialization.jsonObject(with: Data(js[open.lowerBound...close.lowerBound].utf8)) as? [[Any]] else { return [] }
        return rows.compactMap { r in
            guard r.count >= 4, let m = r[0] as? Int, let d = r[1] as? Int, let y = r[2] as? Int, let w = r[3] as? String else { return nil }
            return (m, d, y, w)
        }
    }

    // The newest 1926-27 newspaper story printed on or before today's date 100 years ago.
    static func hundredYearsAgo() async -> (day: String, paper: String, head: String, first: String)? {
        guard let url = URL(string: base.absoluteString + "/papers1927.js"), let (data, _) = try? await URLSession.shared.data(from: url),
              let js = String(data: data, encoding: .utf8), let at = js.range(of: "window.blythe100"),
              let open = js.range(of: "[", range: at.upperBound..<js.endIndex), let close = js.range(of: "];", options: .backwards),
              let rows = try? JSONSerialization.jsonObject(with: Data(js[open.lowerBound...close.lowerBound].utf8)) as? [[String: Any]] else { return nil }
        var cal = Calendar(identifier: .gregorian)
        cal.timeZone = TimeZone(identifier: "America/Los_Angeles") ?? .current
        guard let then = cal.date(byAdding: .year, value: -100, to: Date()) else { return nil }
        let back = dayString(then)
        guard let hit = rows.filter({ text($0, "day") <= back }).max(by: { text($0, "day") < text($1, "day") }) else { return nil }
        // The first story of that issue, as on the website.
        let first = rows.first { text($0, "day") == text(hit, "day") } ?? hit
        return (text(first, "day"), text(first, "paper"), text(first, "head"), ((first["paras"] as? [String]) ?? []).first ?? "")
    }

    // The title, site and picture of a web address, for the card under a post that has a link in it.
    static func linkPreview(_ address: String) async -> [String: Any]? {
        guard let u = address.addingPercentEncoding(withAllowedCharacters: .alphanumerics),
              let j = await Dash.json(base.absoluteString + "/api/link?u=" + u) as? [String: Any], (j["ok"] as? Bool) == true else { return nil }
        return j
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
            out.append(OwnListing(id: id, title: text(d, "title"), sold: (d["sold"] as? Bool) ?? false, token: text(d, "token"), held: (d["flag"] as? Bool) ?? false, waiting: (d["waiting"] as? Bool) ?? false))
        }
        return out
    }

    // Saves the owner's changes. Everything the listing already had is sent back with them, so nothing is lost.
    static func update(_ own: OwnListing, from item: Listing, title: String, price: String, text: String, area: String, addr: String, hours: String) async throws {
        var body: [String: Any] = ["token": own.token, "action": "update", "title": title, "price": price, "text": text, "area": area, "addr": addr, "hours": hours,
                                   "cat": item.cat, "run": item.run, "from": item.from, "to": item.to, "saleFrom": item.saleFrom, "lic": item.lic, "phone": item.phone,
                                   "beds": item.beds, "baths": item.baths, "size": item.size, "link": item.link]
        if let lat = item.lat, let lon = item.lon { body["lat"] = lat; body["lon"] = lon }
        _ = try await post("/api/ads/" + own.id + "/manage", body)
    }

    // action is sold, unsold or delete.
    static func manage(_ item: OwnListing, action: String) async throws {
        _ = try await post("/api/ads/" + item.id + "/manage", ["token": item.token, "action": action])
    }

    static func news() async throws -> [Story] {
        var out: [Story] = []
        for row in try await rows("/api/docs/posts") {
            guard let id = row["id"] as? String, let d = row["data"] as? [String: Any], text(d, "board") == "alerts", text(d, "parent").isEmpty else { continue }
            // Weather alerts are left out here: the Weather Service heads-up card already shows each one while it is active.
            if id.hasPrefix("wx") && id.count == 32 { continue }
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

    // What neighbors posted under News, once it has been checked, and the comment threads on news articles.
    static func neighborPosts(key: String = "") async throws -> (posts: [Story], talk: [String: Talk]) {
        var out: [Story] = []
        var talk: [String: Talk] = [:]
        // Signed in, the list leaves out people this account blocked.
        let list: [[String: Any]]
        if key.isEmpty { list = try await rows("/api/questions") } else { do { list = try await postRows("/api/questions/list", ["keys": [String](), "mkey": key]) } catch { list = try await rows("/api/questions") } }
        for row in list {
            guard let id = row["id"] as? String, let d = row["data"] as? [String: Any], text(d, "kind") != "history" else { continue }
            // Replies in reading order: each comment is followed by the replies written under it, each one step further in.
            let answers = (d["answers"] as? [[String: Any]]) ?? []
            let known = Set(answers.map { text($0, "id") })
            var replies: [Reply] = []
            var seen = Set<String>()
            func add(_ a: [String: Any], _ depth: Int) {
                let aid = text(a, "id")
                if aid.isEmpty || seen.contains(aid) { return }
                seen.insert(aid)
                let pics = ((a["photos"] as? [String]) ?? []).filter { !$0.isEmpty }
                if !text(a, "text").isEmpty || !pics.isEmpty {
                    let said = Spanish.ours(a)
                    replies.append(Reply(id: aid, name: text(a, "name").isEmpty ? "A neighbor" : text(a, "name"), text: said.words, depth: depth, ts: number(a, "ts"), up: Int(number(a, "up")), translated: said.translated, edited: a["edited"] != nil, who: (a["who"] as? Bool) ?? false, photos: pics))
                }
                for c in answers where text(c, "parent") == aid { add(c, depth + 1) }
            }
            for a in answers where text(a, "parent").isEmpty || !known.contains(text(a, "parent")) { add(a, 0) }
            if text(d, "kind") == "article" {
                if !text(d, "post").isEmpty { talk[text(d, "post")] = Talk(qid: id, up: Int(number(d, "up")), replies: replies) }
                continue
            }
            let said = Spanish.ours(d)
            let whole = said.words.trimmingCharacters(in: .whitespacesAndNewlines)
            if whole.isEmpty { continue }
            let firstLine = whole.split(separator: "\n").first.map(String.init) ?? whole
            let title = firstLine.count > 90 ? String(firstLine.prefix(90)) + "…" : firstLine
            let photo = ((d["photos"] as? [String]) ?? []).first.map { Site.photo($0).absoluteString } ?? ""
            out.append(Story(id: "q" + id, title: title, body: whole == title ? "" : whole, image: photo, link: "", ts: number(d, "ts"),
                             neighbor: text(d, "name").isEmpty ? "A neighbor" : text(d, "name"), town: text(d, "town"), replies: replies, kind: text(d, "kind"), pet: text(d, "pet"), up: Int(number(d, "up")), translated: said.translated, canMessage: (d["msg"] as? Bool) ?? false, who: (d["who"] as? Bool) ?? false))
        }
        return (out, talk)
    }

    // The comment thread under a Weather Service heads-up, shared with the website and made the first time someone uses it.
    static func headsThread(_ key: String, title: String) async throws -> String {
        let j = try await post("/api/talk/\(key)", ["title": "Weather Service heads up: " + title])
        guard let qid = j["qid"] as? String else { throw SiteError(message: "That did not work. Please try again.") }
        return qid
    }

    // The comment thread for a news article, made the first time someone uses it.
    static func articleThread(_ articleId: String) async throws -> String {
        let j = try await post("/api/articles/\(articleId)/talk", [:])
        guard let qid = j["qid"] as? String else { throw SiteError(message: "That did not work. Please try again.") }
        return qid
    }

    // A neighbor's own news, question or request for help. It shows to everyone once it has been checked.
    static func postNews(text: String, town: String, name: String, key: String, kind: String = "news", pet: String = "", where place: String = "", photos: [String] = []) async throws {
        var body: [String: Any] = ["text": text, "town": town, "name": name, "kind": kind, "photos": photos, "mkey": key]
        if kind == "pets" {
            body["pet"] = pet; body["where"] = place
            // The website looks the place up so the pet gets a pin on the lost pets map. The post still goes out when the lookup finds nothing.
            let spot = place.trimmingCharacters(in: .whitespacesAndNewlines)
            if spot.count >= 6 {
                let state = ["Ehrenberg", "Cibola", "Quartzsite"].contains(town) ? ", AZ" : ", CA"
                if let g = try? await post("/api/geocode", ["q": spot + ", " + (town.isEmpty ? "Blythe" : town) + state]),
                   let lat = (g["lat"] as? NSNumber)?.doubleValue, let lon = (g["lon"] as? NSNumber)?.doubleValue {
                    body["lat"] = lat; body["lon"] = lon
                }
            }
        }
        _ = try await post("/api/questions", body)
    }

    // Mark a neighbor's post helpful. Returns how many have.
    static func thanks(_ id: String, aid: String = "", off: Bool = false) async throws -> Int {
        let j = try await post("/api/questions/\(id)/thanks", ["aid": aid, "off": off, "mkey": Keychain.read("memberKey")])
        return (j["up"] as? NSNumber)?.intValue ?? 0
    }

    // Comment on a post, or reply to one comment under it. It shows to others once it has been checked. Returns the new comment's id.
    static func reply(_ id: String, text: String, name: String, parent: String = "", photos: [String] = []) async throws -> String {
        var body: [String: Any] = ["text": text, "name": name]
        if !photos.isEmpty { body["photos"] = photos }
        if !parent.isEmpty { body["parent"] = parent }
        // A signed-in person's comment is tied to their account, so they can delete it later from any device.
        let member = Keychain.read("memberKey")
        if !member.isEmpty { body["mkey"] = member }
        return (try await post("/api/questions/\(id)/answer", body))["aid"] as? String ?? UUID().uuidString
    }

    // The ids of the posts and comments this signed-in person wrote.
    static func mineIds(_ key: String) async throws -> Set<String> {
        let answer = try await post("/api/questions/mine-ids", ["mkey": key])
        return Set(((answer["posts"] as? [String]) ?? []) + ((answer["comments"] as? [String]) ?? []))
    }

    // Deletes your own post, or one of your own comments in a thread.
    static func deleteMine(thread: String, comment: String, key: String) async throws {
        _ = try await post("/api/questions/\(thread)/mine", ["action": "delete", "aid": comment, "mkey": key])
    }

    // New words for one of your own comments. They are checked again before others see them.
    static func editMine(thread: String, comment: String, text: String, key: String) async throws {
        _ = try await post("/api/questions/\(thread)/mine", ["action": "edit", "aid": comment, "text": text, "mkey": key])
    }

    // The name other people see on what you send.
    static func alias(_ key: String, set name: String = "") async throws -> String {
        var body: [String: Any] = ["key": key]
        if !name.isEmpty { body["alias"] = name }
        return (try await post("/api/me/alias", body))["alias"] as? String ?? ""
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
                               beds: text(d, "beds"), baths: text(d, "baths"), size: text(d, "size"), link: text(d, "link"),
                               run: text(d, "run"), from: text(d, "from"), lic: text(d, "lic"), phone: text(d, "phone"),
                               lat: (d["lat"] as? NSNumber)?.doubleValue, lon: (d["lon"] as? NSNumber)?.doubleValue))
        }
        return out.sorted { $0.ts > $1.ts }
    }

    // The lists kept with the website: events we found ourselves and the business directory.
    static func appData() async throws -> (events: [EventItem], groups: [String], places: [Place], sports: [SportLink], spots: [Spot], spotKinds: [String: String]) {
        let data = try await fetch("/app-data.json")
        guard let top = try JSONSerialization.jsonObject(with: data) as? [String: Any] else { return ([], [], [], [], [], [:]) }
        var events: [EventItem] = []
        for (n, e) in ((top["events"] as? [[String: Any]]) ?? []).enumerated() {
            events.append(EventItem(id: "ours\(n)", day: text(e, "day"), title: text(e, "title"), when: text(e, "when"), place: text(e, "where"), text: text(e, "text"), tag: "Event", link: text(e, "url")))
        }
        var places: [Place] = []
        for (n, f) in ((top["find"] as? [[String: Any]]) ?? []).enumerated() {
            places.append(Place(id: "p\(n)", group: text(f, "group"), name: text(f, "name"), town: text(f, "where"), addr: text(f, "addr"),
                                hours: text(f, "hours"), phone: text(f, "phone"), note: text(f, "note"), logo: text(f, "logo"), site: text(f, "site")))
        }
        // What changed since: entries neighbors corrected or added, and ones the owner took off.
        for f in (try? await rows("/api/biz")) ?? [] {
            let name = text(f, "name"), at = places.firstIndex { $0.name.lowercased() == name.lowercased() }
            if (f["hidden"] as? Bool) == true { if let at { places.remove(at: at) }; continue }
            let old = at.map { places[$0] }
            func now(_ key: String, _ before: String?) -> String { let v = text(f, key); return v.isEmpty ? (before ?? "") : v }
            let place = Place(id: old?.id ?? "b" + name, group: now("group", old?.group), name: name, town: now("where", old?.town), addr: now("addr", old?.addr),
                              hours: now("hours", old?.hours), phone: now("phone", old?.phone), note: now("note", old?.note), logo: old?.logo ?? "", site: now("site", old?.site))
            if let at { places[at] = place } else if !name.isEmpty { places.append(place) }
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
            out.append(EventItem(id: id, day: day, title: title, when: text(d, "when"), place: text(d, "where"), text: text(d, "text"), tag: "Event", posted: true, canMessage: (d["msg"] as? Bool) ?? false))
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

    static func alerts(_ key: String, set: [String: Any]? = nil) async throws -> AlertChoices {
        var body: [String: Any] = ["key": key]
        if let set = set { body["set"] = set }
        let a = try await post("/api/me/alerts", body)
        return AlertChoices(roads: (a["roads"] as? Bool) ?? false, sales: (a["sales"] as? Bool) ?? false, replies: (a["replies"] as? Bool) ?? false,
                            jobs: (a["jobs"] as? Bool) ?? false, news: (a["news"] as? Bool) ?? false, jobWords: a["jobWords"] as? String ?? "")
    }

    // What is new on the site and worth a look, such as a new History page. The website keeps the list.
    static func whatsNew() async -> [NewThing] {
        guard let data = try? await fetch("/new.json"), let rows = try? JSONSerialization.jsonObject(with: data) as? [[String: Any]] else { return [] }
        return rows.compactMap { r in
            let id = text(r, "id"), page = text(r, "page")
            if id.isEmpty || page.isEmpty || text(r, "title").isEmpty { return nil }
            return NewThing(id: id, day: text(r, "day"), title: text(r, "title"), words: text(r, "text"), button: text(r, "button").isEmpty ? "Take a look" : text(r, "button"), page: page)
        }
    }

    // Everyone's profile picture, by lower-case name.
    static func avatars() async throws -> [String: String] {
        let data = try await fetch("/api/avatars")
        return (try JSONSerialization.jsonObject(with: data) as? [String: String]) ?? [:]
    }

    // The signed-in person's own picture, even while a photo is still being checked.
    static func myPicture(_ key: String) async throws -> String {
        (try await post("/api/me/alias", ["key": key]))["pic"] as? String ?? ""
    }

    // Sets a ready-made picture or a photo. With neither, the picture is taken away.
    static func setPicture(_ key: String, preset: String, jpeg: Data?) async throws -> String {
        var body: [String: Any] = ["key": key]
        if let jpeg { body["img"] = jpeg.base64EncodedString() } else if !preset.isEmpty { body["preset"] = preset } else { body["remove"] = true }
        return (try await post("/api/me/avatar", body))["pic"] as? String ?? ""
    }

    // True when this sign-in belongs to the site's owner.
    static func owner(_ key: String) async throws -> Bool {
        if key.isEmpty { return false }
        return (try await post("/api/me/owner", ["key": key])["admin"] as? Bool) ?? false
    }

    // Everything this person has posted besides listings: posts, events, reviews and notes.
    static func history(_ key: String) async throws -> [PostedItem] {
        var out: [PostedItem] = []
        for d in try await postRows("/api/me/history", ["key": key]) {
            guard let id = d["id"] as? String else { continue }
            out.append(PostedItem(id: id, type: text(d, "type"), kind: text(d, "kind"), title: text(d, "title"), ts: number(d, "ts"),
                                  replies: Int(number(d, "replies")), waiting: (d["waiting"] as? Bool) ?? false))
        }
        return out
    }

    // The comments this person left, newest first. Only they can ask for these.
    static func comments(_ key: String) async throws -> [OwnComment] {
        try await postRows("/api/me/comments", ["key": key]).map {
            OwnComment(id: text($0, "id"), text: text($0, "text"), on: text($0, "on"), page: text($0, "page"), ts: number($0, "ts"),
                       reply: ($0["reply"] as? Bool) ?? false, waiting: ($0["waiting"] as? Bool) ?? false, held: ($0["held"] as? Bool) ?? false)
        }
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
        switch name {
        case "Lost pets", "Found pets": return Topic(name: name, symbol: "pawprint.fill", color: Color(red: 0.63, green: 0.38, blue: 0.03))
        case "Jobs": return Topic(name: name, symbol: "briefcase.fill", color: Color(red: 0.01, green: 0.41, blue: 0.63))
        case "Help a neighbor": return Topic(name: name, symbol: "hand.raised.fill", color: Color(red: 0.06, green: 0.46, blue: 0.43))
        default: break
        }
        if let t = all.first(where: { $0.0 == name }) { return Topic(name: t.0, symbol: t.1, color: t.2) }
        return Topic(name: "Local news", symbol: "newspaper.fill", color: Look.green)
    }

    static func of(_ story: Story) -> Topic {
        switch story.kind {
        case "pets": return Topic(name: story.pet == "found" ? "Found pets" : "Lost pets", symbol: "pawprint.fill", color: Color(red: 0.63, green: 0.38, blue: 0.03))
        case "jobs": return Topic(name: "Jobs", symbol: "briefcase.fill", color: Color(red: 0.01, green: 0.41, blue: 0.63))
        default: break
        }
        for words in [story.title, story.body] {
            for t in all where words.range(of: t.3, options: [.regularExpression, .caseInsensitive]) != nil {
                return Topic(name: t.0, symbol: t.1, color: t.2)
            }
        }
        return Topic(name: "Local news", symbol: "newspaper.fill", color: Look.green)
    }
}

// The weather at the Blythe airport and the river at the gauge below Palo Verde Dam, straight from the agencies that measure them.
struct ValleyNow {
    var temp: Int?
    var high: Int?
    var low: Int?
    var gust: Int?
    var rain: Double?
    var sky = ""
    var river: Int?

    static func load() async -> ValleyNow {
        var now = ValleyNow()
        func fahrenheit(_ c: Double) -> Int { Int((c * 9 / 5 + 32).rounded()) }
        func value(_ o: [String: Any], _ key: String) -> Double? { ((o[key] as? [String: Any])?["value"] as? NSNumber)?.doubleValue }
        if let url = URL(string: "https://api.weather.gov/stations/KBLH/observations?limit=60") {
            var req = URLRequest(url: url)
            req.timeoutInterval = 20
            req.setValue("BlytheLocal (info@blythelocal.com)", forHTTPHeaderField: "User-Agent")
            if let (data, _) = try? await URLSession.shared.data(for: req),
               let top = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
               let features = top["features"] as? [[String: Any]] {
                let iso = ISO8601DateFormatter()
                var temps: [Double] = [], gusts: [Double] = [], rainByHour: [String: Double] = [:]
                for f in features {
                    guard let o = f["properties"] as? [String: Any], let stamp = o["timestamp"] as? String, let when = iso.date(from: stamp) else { continue }
                    if now.temp == nil, let t = value(o, "temperature") { now.temp = fahrenheit(t); now.sky = o["textDescription"] as? String ?? "" }
                    if Date().timeIntervalSince(when) > 24 * 3600 { continue }
                    if let t = value(o, "temperature") { temps.append(t) }
                    if let g = value(o, "windGust") ?? value(o, "windSpeed") { gusts.append(g) }
                    if let r = value(o, "precipitationLastHour") { let hour = String(stamp.prefix(13)); rainByHour[hour] = max(rainByHour[hour] ?? 0, r) }
                }
                if let hi = temps.max(), let lo = temps.min() { now.high = fahrenheit(hi); now.low = fahrenheit(lo) }
                if let g = gusts.max() { now.gust = Int((g * 0.621371).rounded()) }
                if !rainByHour.isEmpty { now.rain = rainByHour.values.reduce(0, +) / 25.4 }
            }
        }
        if let url = URL(string: "https://waterservices.usgs.gov/nwis/iv/?format=json&sites=09429100&parameterCd=00060") {
            var req = URLRequest(url: url)
            req.timeoutInterval = 20
            if let (data, _) = try? await URLSession.shared.data(for: req),
               let top = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
               let series = (top["value"] as? [String: Any])?["timeSeries"] as? [[String: Any]],
               let values = (series.first?["values"] as? [[String: Any]])?.first?["value"] as? [[String: Any]],
               let last = values.last?["value"] as? String, let flow = Double(last), flow >= 0 {
                now.river = Int(flow.rounded())
            }
        }
        return now
    }
}
