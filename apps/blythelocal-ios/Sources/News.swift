import SwiftUI
import UIKit

struct NewsView: View {
    var root = false
    @EnvironmentObject var store: Store
    @State private var topic = ""
    @State private var showPost = false
    @State private var cams = false

    var body: some View {
        // Only topics that have a story today are offered, most stories first.
        let names = store.news.map { Topic.of($0).name }
        let counts = Dictionary(names.map { ($0, 1) }, uniquingKeysWith: +)
        let offered = counts.keys.sorted { (counts[$0] ?? 0, $1) > (counts[$1] ?? 0, $0) }
        let shown = topic.isEmpty ? store.news : store.news.filter { Topic.of($0).name == topic }
        Page {
            Banner(title: "News", line: "Local stories, each with its source", symbol: "newspaper.fill", color: Look.green)
            if store.news.isEmpty {
                if store.loading { LoadingCards() }
                else if store.failed { ListNote(symbol: "wifi.slash", words: "The news could not be loaded. Check your signal.") { Task { await store.load(force: true) } } }
                else { ListNote(symbol: "newspaper", words: "No news stories yet.") }
            }
            Button { showPost = true } label: {
                HStack { Image(systemName: "square.and.pencil"); Text("Post news, a question or a request for help") }.frame(maxWidth: .infinity)
            }
            .buttonStyle(MainButton())
            if offered.count > 1 {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ChoiceChip(words: "All \(store.news.count)", chosen: topic.isEmpty && !cams) { topic = ""; cams = false }
                        ChoiceChip(words: "Road cameras", symbol: "video.fill", color: Look.teal, chosen: cams) { cams = true; topic = "" }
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
        .sheet(isPresented: $showPost) { PostNewsView() }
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
    var body: some View {
        let topic = Topic.of(story)
        Page {
            HStack(spacing: 8) {
                Tag(words: topic.name, symbol: topic.symbol, color: topic.color)
                Text(Site.ago(story.ts)).font(.footnote).foregroundColor(Look.soft)
            }
            Text(story.title).font(.title2.weight(.bold)).foregroundColor(Look.ink)
            if let url = URL(string: story.image), !story.image.isEmpty { WebPhoto(url: url, height: 210) }
            if !story.neighbor.isEmpty {
                Text("Posted by " + story.neighbor + (story.town.isEmpty ? "" : " in " + story.town)).font(.subheadline.weight(.semibold)).foregroundColor(Look.clay)
            }
            if !story.body.isEmpty { Text(story.body).font(.body).foregroundColor(Look.ink).textSelection(.enabled) }
            if !story.replies.isEmpty {
                SectionTitle(words: "Replies")
                ForEach(story.replies, id: \.self) { line in
                    Card { Text(line).font(.subheadline).foregroundColor(Look.ink) }
                }
            }
            if !story.neighbor.isEmpty {
                ReportButton { try await Site.report(kind: "questions", id: String(story.id.dropFirst())) }
            }
            if let url = URL(string: story.link), story.link.hasPrefix("http") {
                Link(destination: url) {
                    HStack { Image(systemName: "link"); Text("Open the source") }
                }
                .buttonStyle(MainButton())
            }
        }
        .navigationTitle("Story")
        .navigationBarTitleDisplayMode(.inline)
    }
}

// Still pictures from the Caltrans cameras on Interstate 10. A camera that is down is left out.
struct RoadCameras: View {
    private let cameras: [[String]] = [
        ["I-10 in Blythe, by the message sign", "i10378nexttocmsinblythe"],
        ["I-10 east of Highway 78", "i10559eastofsr78"],
        ["I-10 at Esso Ditch, west of Blythe", "i10550essoditch"],
        ["I-10 east of Corn Springs Road", "i10547eastofcornspringsroad"],
        ["I-10 east of Route 177, Desert Center", "i10544eastofroute177"],
        ["I-10 west of Eagle Mountain Road", "i10541westofeaglemountainrd"]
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
    @EnvironmentObject var account: Account
    @Environment(\.dismiss) private var dismiss
    @State private var words = ""
    @State private var town = "Blythe"
    @State private var name = UserDefaults.standard.string(forKey: "firstName") ?? ""
    @State private var problem = ""
    @State private var busy = false
    @State private var done = false
    private let towns = ["Blythe", "Ehrenberg", "Ripley", "Palo Verde", "Mesa Verde", "Cibola"]

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 12) {
                    if done {
                        ListNote(symbol: "checkmark.circle.fill", words: "Posted. It shows to others once it has been checked.")
                        Button { dismiss() } label: { Text("Done").frame(maxWidth: .infinity) }.buttonStyle(MainButton())
                    } else {
                        Card {
                            Text("No account needed. Each post is checked and then shows to everyone. Do not name or accuse anyone.").font(.footnote).foregroundColor(Look.soft)
                            Text("Your post").font(.subheadline.weight(.semibold)).foregroundColor(Look.ink)
                            TextEditor(text: $words)
                                .frame(minHeight: 120).padding(6)
                                .overlay(RoundedRectangle(cornerRadius: 10, style: .continuous).stroke(problem.isEmpty ? Look.line : Color.red, lineWidth: problem.isEmpty ? 1 : 2))
                                .accessibilityLabel("Your post")
                            Text("What happened, where and when? Or what do you need or want to know? \(words.count) of 600 letters.").font(.footnote).foregroundColor(words.count > 600 ? .red : Look.soft)
                            if !problem.isEmpty { Text(problem).font(.footnote).foregroundColor(.red) }
                            HStack(spacing: 12) {
                                VStack(alignment: .leading, spacing: 4) {
                                    Text("Town").font(.subheadline.weight(.semibold)).foregroundColor(Look.ink)
                                    Picker("Town", selection: $town) { ForEach(towns, id: \.self) { Text($0).tag($0) } }
                                        .pickerStyle(.menu).padding(.horizontal, 6).background(Color(red: 0.86, green: 0.92, blue: 0.89)).clipShape(Capsule())
                                }
                                VStack(alignment: .leading, spacing: 4) {
                                    Text("First name (optional)").font(.subheadline.weight(.semibold)).foregroundColor(Look.ink)
                                    TextField("", text: $name).textFieldStyle(.roundedBorder).textContentType(.givenName).accessibilityLabel("First name, optional")
                                }
                            }
                            Button { send() } label: { HStack { Image(systemName: "paperplane.fill"); Text(busy ? "Posting…" : "Post") }.frame(maxWidth: .infinity) }
                                .buttonStyle(MainButton()).disabled(busy)
                        }
                    }
                }
                .padding(16)
            }
            .background(Look.page.ignoresSafeArea())
            .navigationTitle("Post something")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) { Button("Cancel") { dismiss() }.buttonStyle(SoftButton()) }
            }
        }
    }

    private func send() {
        let text = words.trimmingCharacters(in: .whitespacesAndNewlines)
        if text.count < 8 || text.count > 600 { problem = "Write your post in 8 to 600 letters."; return }
        busy = true; problem = ""
        let first = name.trimmingCharacters(in: .whitespacesAndNewlines)
        UserDefaults.standard.set(first, forKey: "firstName")
        Task {
            do { try await Site.postNews(text: text, town: town, name: first, key: account.key); Haptic.done(); done = true }
            catch { problem = error.localizedDescription }
            busy = false
        }
    }
}
