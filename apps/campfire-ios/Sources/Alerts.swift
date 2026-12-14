import SwiftUI

// One ADOT traffic camera, as the site's feed lists it.
struct TrafficCam: Identifiable, Hashable {
    let url: URL
    let label: String
    var id: URL { url }
}

// The live picture, bigger. It refreshes itself every two minutes.
struct CamView: View {
    let cam: TrafficCam
    @State private var tick = Date()
    @Environment(\.dismiss) private var dismiss
    var body: some View {
        NavigationStack {
            ScrollView {
                AsyncImage(url: Site.fresh(cam.url, tick)) { phase in
                    if let image = phase.image { image.resizable().scaledToFit() } else { ProgressView().frame(maxWidth: .infinity, minHeight: 220) }
                }
                Text("Live picture from ADOT AZ511.").font(.footnote).foregroundColor(.secondary).padding(.top, 6)
            }
            .navigationTitle(cam.label)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .navigationBarTrailing) { Button("Done") { dismiss() } } }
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
    @State private var viewing: TrafficCam?

    var body: some View {
        NavigationStack {
            List {
                Section {
                    DesertBanner(title: "Alerts", subtitle: "Weather warnings and local news", scene: "storm")
                }
                .listRowInsets(EdgeInsets())
                .listRowBackground(Color.clear)
                if !cams.isEmpty {
                    Section("Traffic cameras") {
                        LazyVGrid(columns: [GridItem(.flexible(), spacing: 10, alignment: .top), GridItem(.flexible(), alignment: .top)], spacing: 12) {
                            ForEach(cams) { cam in
                                Button { viewing = cam } label: {
                                    VStack(alignment: .leading, spacing: 4) {
                                        // The box sets the size and the picture fills it, so every camera is the same shape and stays in its column.
                                        Theme.soft.aspectRatio(16 / 10, contentMode: .fit)
                                            .overlay {
                                                AsyncImage(url: Site.fresh(cam.url, camTick)) { phase in
                                                    if let image = phase.image { image.resizable().scaledToFill() }
                                                    else if phase.error != nil {
                                                        // the camera did not send a picture: say so, where an empty box said nothing
                                                        VStack(spacing: 4) { Image(systemName: "video.slash"); Text("No picture right now").font(.caption2) }.foregroundColor(.secondary)
                                                    }
                                                }
                                            }
                                            .clipped().cornerRadius(8)
                                        Text(cam.label).font(.caption).foregroundColor(.primary).lineLimit(2).multilineTextAlignment(.leading).frame(maxWidth: .infinity, alignment: .leading)
                                    }
                                }
                                .buttonStyle(.plain)
                            }
                        }
                        .padding(.vertical, 4)
                    }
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
            .sheet(item: $viewing) { CamView(cam: $0) }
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
