import SwiftUI
import UIKit

struct NewsView: View {
    var root = false
    @EnvironmentObject var store: Store
    @EnvironmentObject var nav: Nav
    @State private var topic = ""
    @State private var cams = false

    var body: some View {
        // Only topics that have a story today are offered, most stories first.
        let names = store.news.map { Topic.of($0).name }
        let counts = Dictionary(names.map { ($0, 1) }, uniquingKeysWith: +)
        let offered = counts.keys.sorted { (counts[$0] ?? 0, $1) > (counts[$1] ?? 0, $0) }
        let shown = topic.isEmpty ? store.news : store.news.filter { Topic.of($0).name == topic }
        Page {
            Banner(title: "News", line: "Local stories, each with its source", symbol: "newspaper.fill", color: Color(red: 0.04, green: 0.42, blue: 0.23), photo: "news")
            if store.news.isEmpty {
                if store.loading { LoadingCards() }
                else if store.failed { ListNote(symbol: "wifi.slash", words: "The news could not be loaded. Check your signal.") { Task { await store.load(force: true) } } }
                else { ListNote(symbol: "newspaper", words: "No news stories yet.") }
            }
            Button { nav.posting = .menu } label: {
                HStack { Image(systemName: "square.and.pencil"); Text("Post news, a lost pet, a job, or ask for help") }.frame(maxWidth: .infinity)
            }
            .buttonStyle(MainButton())
            if offered.count > 1 {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ChoiceChip(words: "All \(store.news.count)", chosen: topic.isEmpty && !cams) { topic = ""; cams = false }
                        ForEach(offered, id: \.self) { name in
                            let look = Topic.named(name)
                            ChoiceChip(words: "\(name) \(counts[name] ?? 0)", symbol: look.symbol, color: look.color, chosen: topic == name && !cams) { topic = name; cams = false }
                        }
                    }
                    .padding(.horizontal, 14)
                }
                .padding(.horizontal, -14)
            }
            if cams { RoadCameras() }
            if !cams && !store.sports.isEmpty && (topic.isEmpty || topic == "Sports") {
                Card {
                    HStack(spacing: 10) {
                        Chip(symbol: "sportscourt.fill", color: Color(red: 0.11, green: 0.31, blue: 0.85))
                        Text("Yellow Jackets scores").font(.headline).foregroundColor(Look.ink)
                    }
                    Text("Coaches enter scores on MaxPreps. Pick a team to open its scores and schedule there.").font(.footnote).foregroundColor(Look.soft)
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            ForEach(store.sports) { team in
                                Link(destination: team.url) { Text(team.name) }.buttonStyle(SoftButton())
                            }
                        }
                    }
                }
            }
            ForEach(Array((cams ? [] : shown).enumerated()), id: \.element.id) { n, story in
                NavigationLink(value: Route.story(story)) { StoryCard(story: story) }.buttonStyle(PressStyle()).riseIn(n)
            }
        }
        .navigationTitle("")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar(root ? .hidden : .visible, for: .navigationBar)
        .task { await store.load() }
        .refreshable { await store.load(force: true) }
    }
}

struct StoryCard: View {
    let story: Story
    var body: some View {
        let topic = Topic.of(story)
        Card {
            HStack(spacing: 8) {
                if story.neighbor.isEmpty { Tag(words: topic.name, symbol: topic.symbol, color: topic.color) }
                else { Tag(words: "From " + story.neighbor, symbol: "person.fill", color: Look.clay) }
                Text(Site.ago(story.ts)).font(.footnote).foregroundColor(Look.soft)
                if !story.replies.isEmpty { Text(story.replies.count == 1 ? "1 reply" : "\(story.replies.count) replies").font(.footnote.weight(.semibold)).foregroundColor(Look.green) }
            }
            HStack(alignment: .top, spacing: 10) {
                VStack(alignment: .leading, spacing: 6) {
                    Text(story.title).font(.headline).foregroundColor(Look.ink).multilineTextAlignment(.leading)
                    if !story.body.isEmpty {
                        Text(story.body.replacingOccurrences(of: "\n", with: " ")).font(.subheadline).foregroundColor(Look.soft).lineLimit(2).multilineTextAlignment(.leading)
                    }
                }
                Spacer(minLength: 0)
                if let url = URL(string: story.image), !story.image.isEmpty {
                    AsyncImage(url: url) { phase in
                        if case .success(let image) = phase {
                            image.resizable().scaledToFill().frame(width: 72, height: 72).clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                        }
                    }
                }
            }
            Pill(words: "Read more", symbol: "chevron.right")
        }
    }
}

struct StoryView: View {
    let story: Story
    @ObservedObject private var own = Mine.shared
    @EnvironmentObject var store: Store
    @Environment(\.dismiss) private var dismiss
    var body: some View {
        let topic = Topic.of(story)
        Page {
            HStack(spacing: 8) {
                Tag(words: topic.name, symbol: topic.symbol, color: topic.color)
                Text(Site.stamp(story.ts)).font(.footnote).foregroundColor(Look.soft)
            }
            Text(story.title).font(.title2.weight(.bold)).foregroundColor(Look.ink)
            if let url = URL(string: story.image), !story.image.isEmpty { WebPhoto(url: url, height: 210) }
            if !story.neighbor.isEmpty {
                Text("Posted by " + story.neighbor + (story.town.isEmpty ? "" : " in " + story.town)).font(.subheadline.weight(.semibold)).foregroundColor(Look.clay)
            }
            if !story.body.isEmpty { Paragraphs(words: story.body) }
            if let url = URL(string: story.link), story.link.hasPrefix("http") {
                // Every story names and links where it came from, as a quiet line under the words.
                Link(destination: url) {
                    Text("Source: \((url.host ?? "").replacingOccurrences(of: "www.", with: ""))").underline()
                        .font(.footnote).foregroundColor(Look.soft).lineLimit(1)
                        .frame(minHeight: 36, alignment: .leading).contentShape(Rectangle())
                }
            }
            TalkBar(story: story, startOpen: true)
            if !story.neighbor.isEmpty && own.ids.contains(String(story.id.dropFirst())) {
                // Your own post: you can take it down, with every comment under it.
                DeleteMineButton(words: "Delete my post") {
                    let id = String(story.id.dropFirst())
                    try await Mine.shared.delete(thread: id, comment: "")
                    store.news.removeAll { $0.id == story.id }
                    dismiss()
                }
            } else if !story.neighbor.isEmpty {
                ReportButton { try await Site.report(kind: "questions", id: String(story.id.dropFirst())) }
            }
        }
        .task { await own.load() }
        .navigationTitle("Story")
        .navigationBarTitleDisplayMode(.inline)
    }
}

// Still pictures from the Caltrans cameras on Interstate 10. A camera that is down is left out.
struct RoadCameras: View {
    private let cameras: [[String]] = [
        ["I-10 east of Highway 95, Blythe", "i10561eastofsr95"],
        ["I-10 in Blythe, by the message sign", "i10378nexttocmsinblythe"],
        ["I-10 east of Highway 78", "i10559eastofsr78"],
        ["I-10 a mile west of Highway 78", "3901mileworte78"],
        ["I-10 east of Wiley's Well Road", "i10556eastofwileyswellroad"],
        ["I-10 west of Wiley's Well Road", "i10553westofwileywell"],
        ["I-10 at Esso Ditch, west of Blythe", "i10550essoditch"],
        ["I-10 east of Corn Springs Road", "i10547eastofcornspringsroad"],
        ["I-10 east of Route 177, Desert Center", "i10544eastofroute177"],
        ["I-10 west of Eagle Mountain Road", "i10541westofeaglemountainrd"],
        ["I-10 east of Hayfield Road", "i10538eastofhayfieldroad"],
        ["I-10 at Chiriaco Summit", "i10535chiriacosumit"],
        ["I-10 west of Cottonwood Springs Road", "i10533westofcottonwoodspringsroad"]
    ]
    @State private var pictures: [String: UIImage] = [:]
    @State private var loaded = false

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Still pictures from Caltrans, a few minutes old.").font(.footnote).foregroundColor(Look.soft)
            if !loaded { LoadingCards(count: 2) }
            else if pictures.isEmpty { ListNote(symbol: "video.slash.fill", words: "No camera is sending a picture right now.") }
            ForEach(cameras, id: \.self) { cam in
                if let picture = pictures[cam[1]] {
                    Card {
                        Text(cam[0]).font(.headline).foregroundColor(Look.ink)
                        Image(uiImage: picture).resizable().scaledToFit().clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                    }
                }
            }
        }
        .task {
            for cam in cameras {
                guard let url = URL(string: "https://cwwp2.dot.ca.gov/data/d8/cctv/image/\(cam[1])/\(cam[1]).jpg?t=\(Int(Date().timeIntervalSince1970 / 120))") else { continue }
                var req = URLRequest(url: url)
                req.timeoutInterval = 20
                if let (data, _) = try? await URLSession.shared.data(for: req), let image = UIImage(data: data), !Self.mostlyWhite(image) { pictures[cam[1]] = image }
            }
            loaded = true
        }
    }

    // A camera that is down sends a white sign that says so. Those are mostly white pixels.
    static func mostlyWhite(_ image: UIImage) -> Bool {
        let side = 24
        var pixels = [UInt8](repeating: 0, count: side * side * 4)
        guard let cg = image.cgImage,
              let ctx = CGContext(data: &pixels, width: side, height: side, bitsPerComponent: 8, bytesPerRow: side * 4, space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue) else { return false }
        ctx.draw(cg, in: CGRect(x: 0, y: 0, width: side, height: side))
        var white = 0
        for i in stride(from: 0, to: pixels.count, by: 4) where pixels[i] > 235 && pixels[i + 1] > 235 && pixels[i + 2] > 235 { white += 1 }
        return white * 10 > side * side * 6
    }
}

// A neighbor's own post: news, a question or a request for help.
struct PostNewsView: View {
    var kind = "news"
    var pet = "lost"
    @EnvironmentObject var account: Account
    @EnvironmentObject var nav: Nav
    @Environment(\.dismiss) private var dismiss
    @State private var chosen: String?      // a tag picked in the post box: pets or jobs
    @State private var images: [UIImage] = []
    private var now: String { chosen ?? kind }
    @State private var words = ""
    @State private var lostOrFound = ""
    @State private var place = ""
    @State private var town = "Blythe"
    @AppStorage("firstName") private var name = ""
    // Whether a name was already known when the form opened. Typing one must not swap the box away mid-word.
    @State private var hadName = !(UserDefaults.standard.string(forKey: "firstName") ?? "").isEmpty
    @State private var problem = ""
    @State private var notify = true
    @State private var busy = false
    @State private var done = false
    private let towns = ["Blythe", "Ehrenberg", "Ripley", "Palo Verde", "Mesa Verde", "Cibola"]

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 12) {
                    if !account.signedIn {
                        Text("Sign in first, so neighbors can message you here. Your email is never shown.").font(.subheadline).foregroundColor(Look.soft)
                        SignInView()
                    } else if done {
                        ListNote(symbol: "checkmark.circle.fill", words: "Posted. It shows to others once it has been checked.")
                        Button { dismiss() } label: { Text("Done").frame(maxWidth: .infinity) }.buttonStyle(MainButton())
                    } else {
                        Card {
                            Text(now == "pets" ? "About the pet" : now == "jobs" ? "About the job" : now == "help" ? "What you need or can offer" : "Your post").font(.subheadline.weight(.semibold)).foregroundColor(Look.ink)
                            Text(now == "pets" ? "Kind of animal, color, size, name, collar or tag, and when it was last seen." : now == "jobs" ? "What the job is, hours, pay if you want to say, and how to apply." : now == "help" ? "A ride to an appointment, a hand with yard work, checking on someone, or time you can give." : "What happened, where and when? Or what do you need or want to know?").font(.footnote).foregroundColor(Look.soft)
                            TextEditor(text: $words)
                                .frame(minHeight: 120).padding(6)
                                .scrollContentBackground(.hidden).background(Color.white).clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                                .overlay(RoundedRectangle(cornerRadius: 10, style: .continuous).stroke(problem.isEmpty ? Look.line : Color.red, lineWidth: problem.isEmpty ? 1 : 2))
                                .accessibilityLabel("Your post")
                            Text("\(words.count) of 600 letters.").font(.footnote).foregroundColor(words.count > 600 ? .red : Look.soft)
                            PhotoAdder(images: $images, limit: 3)
                            addBar
                            if now == "pets" {
                                HStack(spacing: 8) {
                                    ChoiceChip(words: "I lost a pet", symbol: "pawprint.fill", chosen: (lostOrFound.isEmpty ? pet : lostOrFound) == "lost") { lostOrFound = "lost" }
                                    ChoiceChip(words: "I found a pet", symbol: "pawprint", chosen: (lostOrFound.isEmpty ? pet : lostOrFound) == "found") { lostOrFound = "found" }
                                }
                                Text("Where it was last seen").font(.subheadline.weight(.semibold)).foregroundColor(Look.ink)
                                Text("A street address or cross streets.").font(.footnote).foregroundColor(Look.soft)
                                TextField("", text: $place).warmField().accessibilityLabel("Where it was last seen")
                            }
                            if !problem.isEmpty { Text(problem).font(.footnote).foregroundColor(.red) }
                            HStack(spacing: 12) {
                                VStack(alignment: .leading, spacing: 4) {
                                    Text("Town").font(.subheadline.weight(.semibold)).foregroundColor(Look.ink)
                                    Picker("Town", selection: $town) { ForEach(towns, id: \.self) { Text($0).tag($0) } }
                                        .pickerStyle(.menu).padding(.horizontal, 6).background(Look.grey).clipShape(Capsule())
                                }
                                VStack(alignment: .leading, spacing: 4) {
                                    if account.signedIn && hadName {
                                        Text("Posting as \(name)").font(.footnote).foregroundColor(Look.soft)
                                    } else {
                                        Text("Display name (optional)").font(.subheadline.weight(.semibold)).foregroundColor(Look.ink)
                                        TextField("", text: $name).warmField().textContentType(.givenName).accessibilityLabel("First name, optional")
                                    }
                                }
                            }
                            if account.signedIn {
                                Toggle(isOn: $notify) {
                                    VStack(alignment: .leading, spacing: 2) {
                                        Text("Email me when someone replies").font(.subheadline.weight(.semibold)).foregroundColor(Look.ink)
                                        Text(notify ? "On" : "Off").font(.caption.weight(.bold)).foregroundColor(notify ? Look.green : Look.soft)
                                    }
                                }
                                .tint(Look.green)
                            }
                            Button { send() } label: { HStack { Image(systemName: "paperplane.fill"); Text(busy ? "Posting…" : "Post") }.frame(maxWidth: .infinity) }
                                .buttonStyle(MainButton()).disabled(busy)
                        }
                    }
                }
                .padding(16)
            }
            .background(Look.page.ignoresSafeArea())
            .navigationTitle("Create post")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) { Button("Cancel") { dismiss() }.buttonStyle(SoftButton()) }
            }
        }
    }

    // One box for every kind of post. A tag adds what that kind needs; selling, a service or an event moves the words and photos to their own form.
    private var addBar: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Add to your post").font(.subheadline.weight(.semibold)).foregroundColor(Look.ink)
            LazyVGrid(columns: [GridItem(.flexible(), spacing: 8), GridItem(.flexible(), spacing: 8)], spacing: 8) {
                tag("Lost or found pet", "pawprint.fill", Color(red: 0.63, green: 0.38, blue: 0.03), now == "pets") { chosen = now == "pets" ? "news" : "pets" }
                tag("Job opening", "briefcase.fill", Color(red: 0.01, green: 0.41, blue: 0.63), now == "jobs") { chosen = now == "jobs" ? "news" : "jobs" }
                tag("For sale or wanted", "tag.fill", Color(red: 0.76, green: 0.25, blue: 0.05), false) { move(.listing) }
                tag("Service", "wrench.and.screwdriver.fill", Color(red: 0.06, green: 0.46, blue: 0.43), false) { move(.service) }
                tag("Event", "calendar", Color(red: 0.75, green: 0.09, blue: 0.36), false) { move(.event) }
            }
        }
        .padding(10)
        .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous).stroke(Look.line, lineWidth: 1))
    }

    private func tag(_ title: String, _ symbol: String, _ color: Color, _ on: Bool, _ act: @escaping () -> Void) -> some View {
        Button { Haptic.tap(); act() } label: {
            HStack(spacing: 8) {
                Image(systemName: symbol).font(.system(size: 13, weight: .bold)).foregroundColor(.white).frame(width: 28, height: 28).background(color).clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                Text(title).font(.footnote.weight(.semibold)).foregroundColor(Look.ink).multilineTextAlignment(.leading).lineLimit(2)
                Spacer(minLength: 0)
            }
            .padding(6)
            .background(on ? Look.green.opacity(0.14) : Look.card)
            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 12, style: .continuous).stroke(on ? Look.green : Look.line, lineWidth: on ? 2 : 1))
        }
        .buttonStyle(PressStyle())
        .accessibilityAddTraits(on ? .isSelected : [])
    }

    private func move(_ to: Posting) {
        Nav.carryText = words
        Nav.carryPhotos = images
        nav.posting = to
    }

    private func send() {
        let text = words.trimmingCharacters(in: .whitespacesAndNewlines)
        if text.count < 8 || text.count > 600 { problem = "Write your post in 8 to 600 letters."; return }
        busy = true; problem = ""
        let first = name.trimmingCharacters(in: .whitespacesAndNewlines)
        Account.keepName(first)
        UserDefaults.standard.set(first, forKey: "firstName")
        let shots = images
        Task {
            do { let pics = try await Pics.upload(shots); try await Site.postNews(text: text, town: town, name: first, key: account.key, kind: now, pet: lostOrFound.isEmpty ? pet : lostOrFound, where: place.trimmingCharacters(in: .whitespacesAndNewlines), notify: notify, photos: pics); Haptic.done(); done = true }
            catch { problem = error.localizedDescription }
            busy = false
        }
    }
}
