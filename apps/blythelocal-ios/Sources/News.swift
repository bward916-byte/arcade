import SwiftUI

struct NewsView: View {
    @EnvironmentObject var store: Store
    var body: some View {
        Page {
            if store.news.isEmpty {
                if store.loading { ProgressView().frame(maxWidth: .infinity).padding(30) }
                else if store.failed { ListNote(symbol: "wifi.slash", words: "The news could not be loaded. Check your signal.") { Task { await store.load(force: true) } } }
                else { ListNote(symbol: "newspaper", words: "No news stories yet.") }
            }
            ForEach(store.news) { story in
                NavigationLink(value: Route.story(story)) { StoryCard(story: story) }.buttonStyle(.plain)
            }
        }
        .navigationTitle("News")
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
            Text(story.title).font(.headline).foregroundColor(Look.ink).multilineTextAlignment(.leading)
            if !story.body.isEmpty {
                Text(story.body.replacingOccurrences(of: "\n", with: " ")).font(.subheadline).foregroundColor(Look.soft).lineLimit(2).multilineTextAlignment(.leading)
            }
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
