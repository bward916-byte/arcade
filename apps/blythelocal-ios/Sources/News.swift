import SwiftUI

struct NewsView: View {
    @EnvironmentObject var store: Store
    @State private var topic = ""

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
            if offered.count > 1 {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ChoiceChip(words: "All \(store.news.count)", chosen: topic.isEmpty) { topic = "" }
                        ForEach(offered, id: \.self) { name in
                            let look = Topic.named(name)
                            ChoiceChip(words: "\(name) \(counts[name] ?? 0)", symbol: look.symbol, color: look.color, chosen: topic == name) { topic = name }
                        }
                    }
                    .padding(.horizontal, 14)
                }
                .padding(.horizontal, -14)
            }
            if !store.sports.isEmpty && (topic.isEmpty || topic == "Sports") {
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
            ForEach(Array(shown.enumerated()), id: \.element.id) { n, story in
                NavigationLink(value: Route.story(story)) { StoryCard(story: story) }.buttonStyle(PressStyle()).riseIn(n)
            }
        }
        .navigationTitle("")
        .navigationBarTitleDisplayMode(.inline)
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
                Tag(words: topic.name, symbol: topic.symbol, color: topic.color)
                Text(Site.ago(story.ts)).font(.footnote).foregroundColor(Look.soft)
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
            if !story.body.isEmpty { Text(story.body).font(.body).foregroundColor(Look.ink).textSelection(.enabled) }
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
