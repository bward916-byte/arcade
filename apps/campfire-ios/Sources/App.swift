import SwiftUI

// Campfire for iPhone, for Quartzsite, Yuma and Lake Havasu: ads, guide, shows, alerts and map, all read from the live site.
@main
struct CampfireApp: App {
    var body: some Scene {
        WindowGroup {
            Rooted()
        }
    }
}

// Every screen is rebuilt when the town changes, so each one loads that town's guide, map and colours.
struct Rooted: View {
    @AppStorage("region") private var region = "quartzsite"
    @ObservedObject private var current = CurrentTab.shared
    @ObservedObject private var inbox = LinkInbox.shared
    var body: some View {
        VStack(spacing: 0) {
            // No town switcher on the Tracker screen or on the Events tab (gatherings, shows and calendar).
            if Region.oneTown && current.tab != "track" && current.tab != "shows" && current.tab != "map" {
                // No town switcher any more, so this strip paints the space behind the clock: lists scroll under it, not through it.
                Color.clear.frame(height: 0).frame(maxWidth: .infinity).background(Theme.page.ignoresSafeArea(edges: .top))
            }
            if !Region.oneTown && current.tab != "track" && current.tab != "shows" {
                RegionPicker().padding(.horizontal, 16).padding(.top, 2).padding(.bottom, 6)
                    .background(Theme.page.ignoresSafeArea(edges: .top))
            }
            RootView().id(region)
                .onAppear { if Region.oneTown && region != "quartzsite" { region = "quartzsite" } }
        }
        .tint(Theme.primary)
        // A gathering link tapped in Messages, Mail or Safari lands here, above every tab, and opens that gathering.
        // The phone hands a link over in one of two ways, so both are listened for.
        .onContinueUserActivity(NSUserActivityTypeBrowsingWeb) { activity in
            if let url = activity.webpageURL, let link = LinkedGather(url) { inbox.link = link }
        }
        .onOpenURL { url in
            if url.scheme == "https", let link = LinkedGather(url) { inbox.link = link }
        }
        .sheet(item: $inbox.link) { link in
            NavigationStack {
                GatheringDetail(id: link.id, confirm: link.confirm)
                    .toolbar { ToolbarItem(placement: .cancellationAction) { Button("Close") { inbox.link = nil } } }
            }
            .tint(Theme.primary)
        }
    }
}

// The gathering link the app was opened with, if any.
final class LinkInbox: ObservableObject {
    static let shared = LinkInbox()
    @Published var link: LinkedGather?
}

// Which tab is showing, so the town switcher can stay off the Tracker screen.
final class CurrentTab: ObservableObject {
    static let shared = CurrentTab()
    @Published var tab = ""
}

// Quartzsite, Yuma or Lake Havasu: sits at the very top of every tab but Tracker.
// While a track is recording the town is locked, so the map and tracker stay put until Stop.
struct RegionPicker: View {
    @AppStorage("region") private var region = "quartzsite"
    @ObservedObject private var recorder = TrackRecorder.shared
    var body: some View {
        if recorder.recording {
            Label("Tracking in \(Region.current.name). Stop the track to switch towns.", systemImage: "lock.fill")
                .font(.footnote.weight(.semibold))
                .foregroundColor(.secondary)
                .frame(maxWidth: .infinity, minHeight: 32)
                .background(Color.black.opacity(0.06), in: RoundedRectangle(cornerRadius: 9))
        } else {
            Picker("Town", selection: $region) {
                ForEach(Region.all) { Text($0.name).tag($0.id) }
            }
            .pickerStyle(.segmented)
        }
    }
}

// The current town's colors.
enum Theme {
    static var primary: Color { Region.current.primary }
    static var accent: Color { Region.current.accent }
    static var soft: Color { Region.current.soft }
    static var page: Color { Region.current.page }
    static let card = Color(red: 254 / 255, green: 252 / 255, blue: 247 / 255)
}

// The five tabs. The build's own screenshots pick a tab with a launch argument such as -demo-guide.
struct RootView: View {
    @StateObject private var guide = GuideStore()
    static var lastTab: String?      // so changing town keeps you on the tab you were on
    @State private var tab: String = {
        if let last = RootView.lastTab { return last }
        let args = ProcessInfo.processInfo.arguments
        if args.contains("-demo-areamap") || args.contains("-demo-photos") || args.contains("-demo-camping") || args.contains("-demo-menu") || args.contains("-demo-late") { return "guide" }
        if args.contains("-demo-calendar") { return "shows" }
        if args.contains("-demo-mapparcels") || args.contains("-demo-mapfar") || args.contains("-demo-mapfind") { return "map" }
        for t in ["guide", "shows", "alerts", "map"] where args.contains("-demo-" + t) { return t }
        if args.contains("-demo-tracker") || args.contains("-demo-replay") { return "track" }
        return "guide"
    }()

    // A question nobody has answered yet, shown above every tab. A new one is picked each time the tab changes.
    @State private var asking: String?
    @State private var waitingCount = 0
    @State private var answering = false
    @State private var comparing = false     // the free-versus-permit comparison, opened from any mention of BLM or LTVA
    @State private var stripOff = false      // closed with the X: it stays away until the app is opened again
    @State private var stripShown = false    // it tucks itself away 7.5 seconds after each tab change

    private func pickQuestion() async {
        guard let all = try? await Site.questions() else { return }
        let open = all.filter { $0.answers.isEmpty && !$0.waiting }
        waitingCount = open.count
        asking = open.randomElement()?.text
    }

    var body: some View {
        VStack(spacing: 0) {
            if let q = asking, stripShown, !stripOff {
                HStack(spacing: 0) {
                Button {
                    answering = true
                } label: {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("A camper is asking: \u{201C}\(q)\u{201D}")
                            .font(.footnote.weight(.semibold)).lineLimit(2).multilineTextAlignment(.leading)
                        Text(waitingCount > 1 ? "Can you answer? \(waitingCount - 1) more waiting" : "Can you answer?")
                            .font(.caption)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, 14).padding(.vertical, 8)
                    .foregroundColor(Theme.primary)
                }
                .buttonStyle(.plain)
                Button { stripOff = true } label: { Image(systemName: "xmark.circle.fill").font(.title3).foregroundColor(Theme.primary.opacity(0.7)).padding(.trailing, 12) }
                    .accessibilityLabel("Close")
                }
                .background(Theme.soft.ignoresSafeArea(edges: .top))
                .transition(.opacity)
            }
        TabView(selection: $tab) {
            GuideView().tabItem { Label("Guide", systemImage: "book") }.tag("guide")
            // Quartzsite has gatherings, so its tab holds both: shows and gatherings, with a switch at the top.
            if Region.current.id == "quartzsite" {
                EventsView().tabItem { Label("Events", systemImage: "flame") }.tag("shows")
            } else {
                ShowsView().tabItem { Label("Shows", systemImage: "calendar") }.tag("shows")
            }
            AlertsView().tabItem { Label("Alerts", systemImage: "bell") }.tag("alerts")
            PlacesView().tabItem { Label("Map", systemImage: "map") }.tag("map")
            TrackerView().tabItem { Label("Tracker", systemImage: "point.topleft.down.curvedto.point.bottomright.up") }.tag("track")
        }
        }
        .environmentObject(guide)
        .onChange(of: tab) { RootView.lastTab = $0; CurrentTab.shared.tab = $0 }
        .onAppear { CurrentTab.shared.tab = tab }
        .task { await guide.load() }
        .onReceive(NotificationCenter.default.publisher(for: LandAsk.note)) { _ in tab = "map" }
        .onReceive(NotificationCenter.default.publisher(for: GatherAsk.note)) { _ in tab = "shows" }
        .onOpenURL { url in
            // A GPX file opened from Mail or Files goes to the tracker.
            if url.pathExtension.lowercased() == "gpx" { TrackInbox.shared.url = url; tab = "track" }
        }
        .onReceive(NotificationCenter.default.publisher(for: CampWords.note)) { _ in comparing = true }
        .environment(\.openURL, OpenURLAction { url in
            if url.scheme == "campfire" { comparing = true; return .handled }
            return .systemAction
        })
        .sheet(isPresented: $comparing) { CompareView() }
        .task(id: tab) {
            if stripOff { return }
            await pickQuestion()
            withAnimation { stripShown = true }
            try? await Task.sleep(nanoseconds: 7_500_000_000)
            withAnimation { stripShown = false }
            stripOff = true      // shown once each time the app is opened, not on every tab
        }
        .sheet(isPresented: $answering, onDismiss: { Task { await pickQuestion() } }) {
            NavigationStack {
                QuestionsView(startOpen: true)
                    .toolbar { ToolbarItem(placement: .topBarTrailing) { Button("Close") { answering = false } } }
            }
            .environmentObject(guide)
        }
    }
}
