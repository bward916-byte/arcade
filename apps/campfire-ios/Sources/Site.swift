import Foundation

// One ad, as the site sends it.
struct Listing: Identifiable, Hashable {
    let id: String
    var title: String
    var price: String
    var cat: String
    var area: String
    var text: String
    var photos: [String]
    var sold: Bool
    var ts: Double
    var amount: Double?
}

struct AlertPost: Identifiable {
    let id: String
    let text: String
    let photo: String
    let link: String
    let ts: Double
}

struct Category: Identifiable {
    let id: String
    let name: String
}

struct SiteError: LocalizedError {
    let message: String
    var errorDescription: String? { message }
}

// Everything the app asks the website for.
enum Site {
    static var base: URL { Region.current.base }
    static let accountBase = URL(string: "https://qcampfire.com")!     // track accounts live in one place for every town
    static let fullTracking = true      // true where the tracker keeps recording with the phone locked

    static let cats: [Category] = [
        Category(id: "rv", name: "RV parts and solar"), Category(id: "camp", name: "Camping gear"),
        Category(id: "rocks", name: "Rocks and gems"), Category(id: "wheels", name: "Vehicles and off-road"),
        Category(id: "tools", name: "Tools"), Category(id: "home", name: "Household"),
        Category(id: "free", name: "Free"), Category(id: "wanted", name: "Wanted"), Category(id: "services", name: "Services")
    ]
    static var areas: [String: String] { Region.current.areas }

    static func catName(_ id: String) -> String {
        cats.first(where: { $0.id == id })?.name ?? "Other"
    }

    static func photo(_ id: String) -> URL {
        base.appendingPathComponent("_blob").appendingPathComponent(id)
    }

    // The link people share. It shows the price, title and photo when pasted into Facebook or a text.
    static func link(_ id: String) -> URL {
        base.appendingPathComponent("l").appendingPathComponent(id)
    }

    static func ago(_ ts: Double) -> String {
        let f = RelativeDateTimeFormatter()
        f.unitsStyle = .full
        return f.localizedString(for: Date(timeIntervalSince1970: ts / 1000), relativeTo: Date())
    }

    static func listings() async throws -> [Listing] {
        let url = base.appendingPathComponent("api").appendingPathComponent("docs").appendingPathComponent("listings")
        let (data, _) = try await URLSession.shared.data(from: url)
        guard let rows = try JSONSerialization.jsonObject(with: data) as? [[String: Any]] else { return [] }
        var out: [Listing] = []
        for row in rows {
            guard let id = row["id"] as? String, let d = row["data"] as? [String: Any], let title = d["title"] as? String else { continue }
            out.append(Listing(
                id: id,
                title: title,
                price: d["price"] as? String ?? "",
                cat: d["cat"] as? String ?? "",
                area: d["area"] as? String ?? "",
                text: d["text"] as? String ?? "",
                photos: d["photos"] as? [String] ?? [],
                sold: d["sold"] as? Bool ?? false,
                ts: (d["ts"] as? NSNumber)?.doubleValue ?? 0,
                amount: (d["amount"] as? NSNumber)?.doubleValue
            ))
        }
        return out
    }

    // The guide, show dates and map pins. The site lays the owner's edits over it before sending.
    static func guide() async throws -> Data {
        let url = base.appendingPathComponent("api").appendingPathComponent("guide")
        let (data, response) = try await URLSession.shared.data(from: url)
        if let http = response as? HTTPURLResponse, http.statusCode >= 400 { throw SiteError(message: "The guide did not load.") }
        return data
    }

    // Weather alerts and local news.
    static func alerts() async throws -> [AlertPost] {
        let url = base.appendingPathComponent("api").appendingPathComponent("docs").appendingPathComponent("posts")
        let (data, _) = try await URLSession.shared.data(from: url)
        guard let rows = try JSONSerialization.jsonObject(with: data) as? [[String: Any]] else { return [] }
        var out: [AlertPost] = []
        for row in rows {
            guard let id = row["id"] as? String, let d = row["data"] as? [String: Any] else { continue }
            if (d["board"] as? String) != "alerts" || (d["parent"] as? String ?? "") != "" { continue }
            let text = d["text"] as? String ?? ""
            let photo = d["photo"] as? String ?? ""
            if text.isEmpty && photo.isEmpty { continue }
            out.append(AlertPost(id: id, text: text, photo: photo, link: d["url"] as? String ?? "", ts: (d["ts"] as? NSNumber)?.doubleValue ?? 0))
        }
        return out.sorted { $0.ts > $1.ts }
    }

    // Live traffic cameras near the current town, from the site's ADOT feed. Empty when there are none.
    static func cams() async -> [TrafficCam] {
        let url = base.appendingPathComponent("api").appendingPathComponent("feed").appendingPathComponent("cams")
        guard let (data, _) = try? await URLSession.shared.data(from: url),
              let body = (try? JSONSerialization.jsonObject(with: data)) as? [String: Any], let rows = body["cams"] as? [[String: Any]] else { return [] }
        return rows.compactMap { row in
            guard let link = row["url"] as? String, let u = URL(string: link) else { return nil }
            let road = row["road"] as? String ?? "", loc = row["loc"] as? String ?? ""
            let label = (!road.isEmpty && !loc.hasPrefix(road) ? road + " · " : "") + loc
            return TrafficCam(url: u, label: label.isEmpty ? "Traffic camera" : label)
        }
    }

    // The same picture address with a time on the end, so a refresh fetches a new picture.
    static func fresh(_ url: URL, _ at: Date) -> URL {
        URL(string: url.absoluteString + (url.absoluteString.contains("?") ? "&" : "?") + "t=\(Int(at.timeIntervalSince1970 / 120))") ?? url
    }

    // One photo for a new ad. The site checks it before it shows.
    static func upload(photo: Data) async throws -> String {
        var req = URLRequest(url: base.appendingPathComponent("api").appendingPathComponent("photos"))
        req.httpMethod = "POST"
        req.setValue("image/jpeg", forHTTPHeaderField: "Content-Type")
        let (data, response) = try await URLSession.shared.upload(for: req, from: photo)
        let body = try? JSONSerialization.jsonObject(with: data) as? [String: Any]
        if let http = response as? HTTPURLResponse, http.statusCode >= 400 {
            throw SiteError(message: body?["error"] as? String ?? "A photo did not upload. Try again.")
        }
        guard let id = body?["id"] as? String else { throw SiteError(message: "A photo did not upload. Try again.") }
        return id
    }

    // A new ad. The site emails a link that publishes it. In test mode it hands the link straight back.
    static func post(ad: [String: Any]) async throws -> (testLink: String?, id: String?, live: Bool) {
        var req = URLRequest(url: base.appendingPathComponent("api").appendingPathComponent("ads"))
        req.httpMethod = "POST"
        req.setValue("application/json", forHTTPHeaderField: "Content-Type")
        req.httpBody = try JSONSerialization.data(withJSONObject: ad)
        if let key = UserDefaults.standard.string(forKey: "trackAcctKey"), !key.isEmpty { req.setValue(key, forHTTPHeaderField: "X-Track-Key") }   // signed in: the site knows the email is yours
        let (data, response) = try await URLSession.shared.data(for: req)
        let body = try? JSONSerialization.jsonObject(with: data) as? [String: Any]
        if let http = response as? HTTPURLResponse, http.statusCode >= 400 {
            throw SiteError(message: body?["error"] as? String ?? "That did not go through. Check your signal and try again.")
        }
        return (body?["testLink"] as? String, body?["id"] as? String, body?["live"] as? Bool ?? false)
    }

    // A buyer's message. The site emails it to the seller; the seller's address is never shown.
    // Sends a correction or a missing listing to the owner. No account needed.
    static func suggest(kind: String, listing: String, details: String) async throws {
        let url = base.appendingPathComponent("api").appendingPathComponent("suggest")
        var req = URLRequest(url: url)
        req.httpMethod = "POST"
        req.setValue("application/json", forHTTPHeaderField: "Content-Type")
        req.httpBody = try JSONSerialization.data(withJSONObject: ["kind": kind, "listing": listing, "details": details])
        let (data, response) = try await URLSession.shared.data(for: req)
        if let http = response as? HTTPURLResponse, http.statusCode >= 400 {
            let body = try? JSONSerialization.jsonObject(with: data) as? [String: Any]
            throw SiteError(message: body?["error"] as? String ?? "That did not send. Try again in a moment.")
        }
    }

    // ---- Questions campers ask each other ----

    static func send(_ parts: [String], _ body: [String: Any], _ fallback: String) async throws -> [String: Any] {
        var url = base.appendingPathComponent("api")
        for p in parts { url = url.appendingPathComponent(p) }
        var req = URLRequest(url: url)
        req.httpMethod = "POST"
        req.setValue("application/json", forHTTPHeaderField: "Content-Type")
        req.httpBody = try JSONSerialization.data(withJSONObject: body)
        if let key = UserDefaults.standard.string(forKey: "trackAcctKey"), !key.isEmpty { req.setValue(key, forHTTPHeaderField: "X-Track-Key") }   // signed in: the site knows the email is yours
        let (data, response) = try await URLSession.shared.data(for: req)
        let json = (try? JSONSerialization.jsonObject(with: data)) as? [String: Any] ?? [:]
        if let http = response as? HTTPURLResponse, http.statusCode >= 400 {
            throw SiteError(message: json["error"] as? String ?? fallback)
        }
        return json
    }

    // Everyone's checked questions, plus this phone's own posts that are still waiting for the check (found by their keys).
    static func questions() async throws -> [Question] {
        var req = URLRequest(url: base.appendingPathComponent("api").appendingPathComponent("questions").appendingPathComponent("list"))
        req.httpMethod = "POST"
        req.setValue("application/json", forHTTPHeaderField: "Content-Type")
        req.httpBody = try JSONSerialization.data(withJSONObject: ["keys": MyPosts.allKeys()])
        let (data, response) = try await URLSession.shared.data(for: req)
        if let http = response as? HTTPURLResponse, http.statusCode >= 400 { throw SiteError(message: "Questions did not load.") }
        guard let rows = try JSONSerialization.jsonObject(with: data) as? [[String: Any]] else { return [] }
        var out: [Question] = []
        for row in rows {
            guard let id = row["id"] as? String, let d = row["data"] as? [String: Any], let text = d["text"] as? String else { continue }
            var answers: [QAnswer] = []
            for a in d["answers"] as? [[String: Any]] ?? [] {
                guard let aid = a["id"] as? String, let atext = a["text"] as? String else { continue }
                answers.append(QAnswer(id: aid, text: atext, name: a["name"] as? String ?? "", ts: (a["ts"] as? NSNumber)?.doubleValue ?? 0,
                                       guide: a["guide"] as? Bool ?? false, title: a["title"] as? String ?? "",
                                       up: (a["up"] as? NSNumber)?.intValue ?? 0, said: (a["said"] as? NSNumber)?.intValue ?? 1,
                                       waiting: a["waiting"] as? Bool ?? false))
            }
            out.append(Question(id: id, text: text, name: d["name"] as? String ?? "", ts: (d["ts"] as? NSNumber)?.doubleValue ?? 0,
                                edited: d["edited"] != nil, waiting: d["waiting"] as? Bool ?? false, answers: answers))
        }
        return out
    }

    // A new question. The site hands back a private key so this phone can edit or delete it later.
    static func ask(text: String, name: String, email: String) async throws -> (id: String, key: String) {
        let r = try await send(["questions"], ["text": text, "name": name, "email": email], "That did not post. Check your signal and try again.")
        return (r["id"] as? String ?? "", r["key"] as? String ?? "")
    }

    static func answer(question: String, text: String, name: String, email: String) async throws -> (id: String, key: String) {
        let r = try await send(["questions", question, "answer"], ["text": text, "name": name, "email": email], "That did not post. Check your signal and try again.")
        return (r["aid"] as? String ?? "", r["key"] as? String ?? "")
    }

    // One thanks per visitor; the site keeps the real count.
    static func thanks(question: String, answer: String) async throws -> Int {
        let r = try await send(["questions", question, "thanks"], ["aid": answer], "That did not go through.")
        return (r["up"] as? NSNumber)?.intValue ?? 0
    }

    // Report a question or an answer to the owner.
    static func report(question: String, answer: String) async {
        _ = try? await send(["questions", question, "report"], ["aid": answer], "")
    }

    // Report an ad to the owner.
    static func reportAd(_ id: String) async {
        _ = try? await send(["ads", id, "report"], [:], "")
    }

    // Posted from another device: the site emails a code, and the code brings back the keys for posts made with that email.
    static func recoverCode(email: String) async {
        _ = try? await send(["questions", "recover"], ["email": email], "")
    }

    static func recoverKeys(email: String, code: String) async throws -> [String: String] {
        let r = try await send(["questions", "recover", "confirm"], ["email": email, "code": code], "That code did not work. Check it, or ask for a new one.")
        return r["keys"] as? [String: String] ?? [:]
    }

    static let privacyPage = base.appendingPathComponent("privacy")
    static let termsPage = base.appendingPathComponent("terms")
    static let supportPage = base.appendingPathComponent("support")

    // Edit or delete this phone's own question or answer.
    static func mine(question: String, answer: String, key: String, action: String, text: String) async throws {
        _ = try await send(["questions", question, "mine"], ["key": key, "aid": answer, "action": action, "text": text], "That did not save. Try again.")
    }

    static func contact(id: String, message: String, from: String) async throws {
        let url = base.appendingPathComponent("api").appendingPathComponent("ads").appendingPathComponent(id).appendingPathComponent("contact")
        var req = URLRequest(url: url)
        req.httpMethod = "POST"
        req.setValue("application/json", forHTTPHeaderField: "Content-Type")
        req.httpBody = try JSONSerialization.data(withJSONObject: ["message": message, "from": from])
        let (data, response) = try await URLSession.shared.data(for: req)
        if let http = response as? HTTPURLResponse, http.statusCode >= 400 {
            let body = try? JSONSerialization.jsonObject(with: data) as? [String: Any]
            throw SiteError(message: body?["error"] as? String ?? "That did not send. Try again in a moment.")
        }
    }
}
