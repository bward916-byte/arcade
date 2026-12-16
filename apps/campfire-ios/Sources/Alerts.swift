import SwiftUI

// One ADOT traffic camera, as the site's feed lists it.
struct TrafficCam: Identifiable, Hashable {
    let url: URL
    let label: String
    var id: URL { url }
}

// Every camera near town at full width. The pictures refresh every two minutes.
struct CamsView: View {
    let cams: [TrafficCam]
    @State private var tick = Date()
    @Environment(\.dismiss) private var dismiss
    var body: some View {
        NavigationStack {
            ScrollView {
                LazyVStack(alignment: .leading, spacing: 18) {
                    ForEach(cams) { cam in
                        VStack(alignment: .leading, spacing: 6) {
                            AsyncImage(url: Site.fresh(cam.url, tick)) { phase in
                                if let image = phase.image { image.resizable().scaledToFit().cornerRadius(10) }
                                else if phase.error != nil {
                                    Label("No picture right now", systemImage: "video.slash").foregroundColor(.secondary)
                                        .frame(maxWidth: .infinity, minHeight: 120).background(Theme.soft).cornerRadius(10)
                                } else { ProgressView().frame(maxWidth: .infinity, minHeight: 200) }
                            }
                            Text(cam.label).font(.headline)
                        }
                    }
                    Text("Live pictures from ADOT AZ511.").font(.footnote).foregroundColor(.secondary)
                }
                .padding()
            }
            .background(Theme.page)
            .navigationTitle("Traffic cameras")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .navigationBarTrailing) { Button { dismiss() } label: { Image(systemName: "xmark.circle.fill").font(.title2) }.accessibilityLabel("Close") } }
            .task { while !Task.isCancelled { try? await Task.sleep(nanoseconds: 120_000_000_000); tick = Date() } }
        }
    }
}

// Weather alerts and local news, newest first.
struct AlertsView: View {
    @State private var posts: [AlertPost] = []
    @State private var loaded = false
    @State private var failed = false
    @State private var cams: [TrafficCam] = []
    @State private var camTick = Date()
    @State private var showCams = false

    var body: some View {
        NavigationStack {
            List {
                Section {
                    DesertBanner(title: "Alerts", subtitle: "Weather warnings and local news", scene: "storm")
                }
                .listRowInsets(EdgeInsets())
                .listRowBackground(Color.clear)
                // Small cameras on the right of one slim row. A tap opens them full size, so the alerts stay at the top.
                if !cams.isEmpty {
                    Button { showCams = true } label: {
                        HStack(spacing: 6) {
                            Label("Traffic cameras", systemImage: "video.fill").font(.subheadline.weight(.semibold)).foregroundColor(Theme.accent)
                                .lineLimit(1).minimumScaleFactor(0.8)
                            Spacer(minLength: 4)
                            ForEach(cams.prefix(3)) { cam in
                                Theme.soft.frame(width: 52, height: 38)
                                    .overlay {
                                        AsyncImage(url: Site.fresh(cam.url, camTick)) { phase in
                                            if let image = phase.image { image.resizable().scaledToFill() }
                                        }
                                    }
                                    .clipped().cornerRadius(7)
                            }
                            Image(systemName: "chevron.right").font(.footnote.weight(.semibold)).foregroundColor(.secondary)
                        }
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("Traffic cameras, see them full size")
                }
                if failed {
                    Text("The alerts did not load. Check your signal and pull down to try again.").foregroundColor(.secondary)
                } else if !loaded {
                    ProgressView().frame(maxWidth: .infinity)
                } else if posts.isEmpty {
                    Text("No alerts right now.").foregroundColor(.secondary)
                }
                ForEach(posts) { post in
                    VStack(alignment: .leading, spacing: 8) {
                        HStack(spacing: 10) {
                            let kind = AlertKind.of(post)
                            Image(systemName: kind.icon)
                                .font(.system(size: 15, weight: .semibold)).foregroundColor(.white)
                                .frame(width: 32, height: 32).background(Circle().fill(kind.tint))
                            VStack(alignment: .leading, spacing: 1) {
                                Text(kind.name).font(.subheadline.weight(.semibold))
                                Text(Site.ago(post.ts)).font(.caption).foregroundColor(.secondary)
                            }
                        }
                        if !post.text.isEmpty {
                            Text(post.text).font(.subheadline)
                        }
                        if !post.photo.isEmpty {
                            AsyncImage(url: Site.photo(post.photo)) { phase in
                                if let image = phase.image {
                                    image.resizable().scaledToFit().cornerRadius(10)
                                }
                            }
                        }
                        if let url = firstLink(in: post) {
                            Link(destination: url) {
                                Label("Open the source", systemImage: "arrow.up.right.square").font(.subheadline.weight(.semibold))
                            }.buttonStyle(WideButton(strong: false))
                        }
                    }
                    .padding(.vertical, 4)
                }
            }
            .scrollContentBackground(.hidden)
            .background(Theme.page)
            .navigationTitle("Alerts")
            .toolbar(.hidden, for: .navigationBar)
            .refreshable { await load() }
            .task { await load() }
            .sheet(isPresented: $showCams) { CamsView(cams: cams) }
        }
    }

    private func load() async {
        do {
            posts = try await Site.alerts()
            failed = false
        } catch {
            failed = posts.isEmpty
        }
        loaded = true
        cams = await Site.cams()
        camTick = Date()
    }

    // The post's own link, or the first web address in its text.
    private func firstLink(in post: AlertPost) -> URL? {
        if post.link.hasPrefix("http"), let u = URL(string: post.link) { return u }
        guard let detector = try? NSDataDetector(types: NSTextCheckingResult.CheckingType.link.rawValue) else { return nil }
        let range = NSRange(post.text.startIndex..., in: post.text)
        return detector.firstMatch(in: post.text, options: [], range: range)?.url
    }
}

// What an alert is about, for its icon. The automated posts say so in their id; anything else is read from its words.
struct AlertKind {
    let name: String, icon: String, tint: Color

    static func of(_ post: AlertPost) -> AlertKind {
        let id = post.id, t = post.text.lowercased()
        func has(_ words: String...) -> Bool { words.contains { t.contains($0) } }
        if id.hasPrefix("cityalert") { return AlertKind(name: "City alert", icon: "megaphone.fill", tint: .red) }
        if id.hasPrefix("cf") || has("wildfire", "brush fire", "fire restriction", "evacuat") { return AlertKind(name: "Fire", icon: "flame.fill", tint: .orange) }
        if id.hasPrefix("rd") || has("road closed", "road closure", "lanes closed", "lane closure", "crash", "detour", "i-10", "us-95", "highway ") { return AlertKind(name: "Roads", icon: "car.fill", tint: Color(red: 0.35, green: 0.4, blue: 0.5)) }
        if id.hasPrefix("bw") || has("border wait", "port of entry") { return AlertKind(name: "Border wait", icon: "clock.fill", tint: .indigo) }
        if id.hasPrefix("fc") || has("forecast") { return AlertKind(name: "Forecast", icon: "cloud.sun.fill", tint: .blue) }
        if id.hasPrefix("wx") {
            if has("wind", "dust") { return AlertKind(name: "Wind and dust", icon: "wind", tint: .teal) }
            if has("flood", "rain", "thunderstorm") { return AlertKind(name: "Rain and flooding", icon: "cloud.heavyrain.fill", tint: .blue) }
            if has("heat") { return AlertKind(name: "Heat", icon: "thermometer.sun.fill", tint: .red) }
            if has("freeze", "frost", "cold") { return AlertKind(name: "Cold", icon: "snowflake", tint: .cyan) }
            return AlertKind(name: "Weather alert", icon: "exclamationmark.triangle.fill", tint: .orange)
        }
        if has("power outage", "outage", "water main", "boil water") { return AlertKind(name: "Utilities", icon: "bolt.fill", tint: .yellow) }
        if has("wind advisory", "dust storm", "flash flood", "weather") { return AlertKind(name: "Weather", icon: "cloud.fill", tint: .blue) }
        return AlertKind(name: "News", icon: "newspaper.fill", tint: Theme.accent)
    }
}
