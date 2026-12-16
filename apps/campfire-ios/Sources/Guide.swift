import SwiftUI

// The guide as the site sends it: lists of cards, the camping areas, show dates and map pins.
struct GuideData: Codable {
    var lists: [GuideList]
    var areas: [GuideArea]
    var shows: [Show]
    var calendar: [Show]?     // small dated happenings for the Calendar only: club meetings, classes, bingo
    var pins: [Pin]
    var syn: [[String]]?      // words that mean the same, for the search
    var stop: [String]?       // small words the search skips
    var weather: GuideWeather?
    var late: GuideLate?      // help for arriving after dark
}

struct GuideList: Codable, Identifiable {
    let id: String
    let section: String
    let label: String
    var group: String?        // services only: Emergencies and health, RV needs, Supplies or Eat and meet
    var cards: [GuideCard]
}

struct GuidePhoto: Codable, Hashable {
    let url: String
    let page: String
    let credit: String
}

struct GuideCard: Codable, Hashable {
    let title: String
    let text: String
    var map: String?
    var photo: GuidePhoto?
    var menu: PlaceMenu?      // what a place to eat serves
}

// The photo (with its credit) and the Google Maps link under a guide card, when the site sends them.
struct CardExtras: View {
    let map: String?
    let photo: GuidePhoto?
    var body: some View {
        if let photo, let url = URL(string: photo.url) {
            VStack(alignment: .leading, spacing: 4) {
                AsyncImage(url: url) { image in
                    image.resizable().scaledToFill()
                } placeholder: {
                    Color.gray.opacity(0.15)
                }
                .frame(maxWidth: .infinity).frame(height: 180).clipped().cornerRadius(10)
                if let page = URL(string: photo.page) {
                    Link(photo.credit, destination: page).font(.caption2).foregroundColor(.secondary)
                }
            }
        }
        if let map, let url = URL(string: map) {
            Link(destination: url) { Label("Open in Google Maps", systemImage: "mappin.and.ellipse") }.buttonStyle(WideButton(strong: false))
                .font(.subheadline.weight(.semibold))
        }
    }
}

struct GuideArea: Codable, Identifiable {
    let id: String
    let name: String
    let kind: String
    let text: String
    var photo: GuidePhoto?
}

struct Show: Codable, Hashable {
    var b: [String]? // the badge: month, then days
    let n: String   // name
    let w: String   // when
    let p: String   // place
    let s: String   // "ok" when the dates are confirmed
    let d: String   // details
    var st: String? // first day, YYYY-MM-DD, when the dates are known
    var en: String? // last day
}

struct Pin: Codable, Identifiable {
    var id: String { name }
    let name: String
    let lat: Double
    let lon: Double
    let kind: String   // ltva, free, see, svc, food or med
    let area: String
    var text: String?  // what the guide says about the place
    var list: String?  // which guide list it is in
    var map: String?   // Google Maps link
    var icon: String?  // the website's icon name for this kind of place: tire, pump, mail and so on
}

// Loads the guide once for all tabs. The last copy is kept on the phone, and a copy ships inside the app, so it opens with no signal.
@MainActor
final class GuideStore: ObservableObject {
    @Published var data: GuideData?
    @Published var failed = false

    private var cacheFile: URL {
        FileManager.default.urls(for: .cachesDirectory, in: .userDomainMask)[0].appendingPathComponent(Region.current.file("guide") + ".json")
    }

    func load() async {
        if data == nil, let saved = try? Data(contentsOf: cacheFile), let old = try? JSONDecoder().decode(GuideData.self, from: saved) {
            data = old
        }
        // First launch with no signal: use the copy of the guide that ships inside the app.
        if data == nil, let url = Bundle.main.url(forResource: Region.current.file("guide"), withExtension: "json"),
           let packed = try? Data(contentsOf: url), let old = try? JSONDecoder().decode(GuideData.self, from: packed) {
            data = old
        }
        do {
            let fresh = try await Site.guide()
            data = try JSONDecoder().decode(GuideData.self, from: fresh)
            try? fresh.write(to: cacheFile)
            failed = false
        } catch {
            failed = data == nil
        }
    }
}

struct GuideView: View {
    @State private var storying = false
    @State private var accounting = false
    @ObservedObject private var account = TrackAccount.shared
    @EnvironmentObject private var guide: GuideStore
    @State private var suggesting = false
    @State private var about = false
    @State private var section = ProcessInfo.processInfo.arguments.contains("-demo-areamap") ? "areamap" : ProcessInfo.processInfo.arguments.contains("-demo-photos") ? "photos" : ProcessInfo.processInfo.arguments.contains("-demo-camping") ? "camping" : "start"
    private let icons = ["start": "flag", "areamap": "map", "camping": "tent", "wash": "water.waves", "services": "wrench.and.screwdriver", "rocks": "diamond", "mines": "hammer", "photos": "photo.on.rectangle", "trips": "car", "nature": "leaf", "nomad": "bus", "town": "building.2", "canada": "globe.americas"]
    @State private var search = ProcessInfo.processInfo.arguments.contains("-demo-menu") ? "calamari" : ""
    @State private var arriving = false
    @State private var jump = 0          // counts up to bring the chosen section into view

    private var sections: [Category] { Region.current.sections }

    // The lists to show: one section, or every card that matches the search.
    private var lists: [GuideList] {
        guard let data = guide.data else { return [] }
        let q = search.trimmingCharacters(in: .whitespaces).lowercased()
        if q.isEmpty { return data.lists.filter { $0.section == section } }
        let finder = GuideSearch(q, syn: data.syn ?? [], stop: data.stop ?? [])
        return data.lists.compactMap { list in
            let hits = list.cards.filter { card in
                let words = card.title + " " + card.text + " " + list.label + " " + (card.menu?.words ?? "")
                return finder.isEmpty ? words.lowercased().contains(q) : finder.matches(words)
            }
            if hits.isEmpty { return nil }
            var copy = list
            copy.cards = hits
            return copy
        }
    }

    // The weather card answers searches such as "cold" or "wind".
    private var weatherHit: Bool {
        guard let data = guide.data, let weather = data.weather else { return false }
        return GuideSearch(search, syn: data.syn ?? [], stop: data.stop ?? []).matches(weather.searchText)
    }

    var body: some View {
        NavigationStack {
            ScrollViewReader { proxy in
            List {
                Section {
                    HStack(spacing: 10) {
                        HStack(spacing: 6) {
                            Image(systemName: "magnifyingglass").foregroundColor(.secondary)
                            TextField("Search the guide", text: $search).autocorrectionDisabled().submitLabel(.search)
                            if !search.isEmpty {
                                Button { search = "" } label: { Image(systemName: "xmark.circle.fill").foregroundColor(.secondary) }
                                    .buttonStyle(.plain).accessibilityLabel("Clear the search")
                            }
                        }
                        .padding(.horizontal, 10).padding(.vertical, 8)
                        .background(Color.black.opacity(0.07), in: RoundedRectangle(cornerRadius: 10))
                        Button { accounting = true } label: { Image(systemName: account.signedIn ? "person.crop.circle.badge.checkmark" : "person.crop.circle").font(.title2) }
                            .buttonStyle(.plain).foregroundColor(Theme.primary).accessibilityLabel(account.signedIn ? "Your account, signed in" : "Your account, sign in")
                        Button { about = true } label: { Image(systemName: "info.circle").font(.title3) }
                            .buttonStyle(.plain).foregroundColor(Theme.primary).accessibilityLabel("About this app")
                    }
                }
                .listRowInsets(EdgeInsets())
                .listRowBackground(Color.clear)
                if search.isEmpty {
                    Section {
                        DesertBanner(title: Region.current.guideTitle, subtitle: Region.current.guideSubtitle)
                    }
                    .listRowInsets(EdgeInsets())
                    .listRowBackground(Color.clear)
                    Section {
                        // Every section shows at once as a tile; a row that scrolled sideways hid most of them.
                        // Three across: a picture in a round badge with the name under it, centred.
                        LazyVGrid(columns: [GridItem(.flexible(), spacing: 8), GridItem(.flexible(), spacing: 8), GridItem(.flexible(), spacing: 8)], spacing: 8) {
                            ForEach(sections) { s in
                                Button {
                                    section = s.id
                                    // Bring the chosen section's content up, so the tap visibly does something.
                                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) {
                                        withAnimation { proxy.scrollTo("content", anchor: .top) }
                                    }
                                } label: {
                                    VStack(spacing: 6) {
                                        Image(systemName: icons[s.id] ?? "circle").font(.system(size: 17, weight: .semibold))
                                            .foregroundColor(section == s.id ? Theme.primary : .white)
                                            .frame(width: 40, height: 40)
                                            .background(section == s.id ? Color.white : Theme.primary).clipShape(Circle())
                                        Text(s.name).font(.footnote.weight(.semibold)).lineLimit(2).multilineTextAlignment(.center)
                                            .minimumScaleFactor(0.75).allowsTightening(true)
                                            .frame(maxWidth: .infinity, minHeight: 32, alignment: .top)
                                    }
                                    .padding(.horizontal, 4).padding(.top, 10).padding(.bottom, 6)
                                    .frame(maxWidth: .infinity)
                                    .background(section == s.id ? Theme.primary : Theme.card)
                                    .foregroundColor(section == s.id ? .white : .primary)
                                    .clipShape(RoundedRectangle(cornerRadius: 12))
                                    .overlay(RoundedRectangle(cornerRadius: 12).stroke(Color.black.opacity(section == s.id ? 0 : 0.12)))
                                }
                                .buttonStyle(.plain)
                                .accessibilityAddTraits(section == s.id ? .isSelected : [])
                            }
                        }
                        .padding(.horizontal)
                        Color.clear.frame(height: 1).listRowSeparator(.hidden).id("content")
                    }
                    .listRowInsets(EdgeInsets())
                    .listRowBackground(Color.clear)
                }
                if search.isEmpty && section == "services" {
                    Section { GPSCard(pins: guide.data?.pins ?? []) } header: { Text("In an emergency") }
                }
                if search.isEmpty && (section == "start" || section == "camping") {
                    Section {
                        LandAskButton()
                        if guide.data?.late != nil { LateButton { arriving = true }.padding(.top, 10) }
                    }
                    .listRowInsets(EdgeInsets())
                    .listRowBackground(Color.clear)
                    .listRowSeparator(.hidden)
                }
                if search.isEmpty && section == "start" {
                    Section {
                        NavigationLink {
                            QuestionsView()
                        } label: {
                            Label("Ask a question or help answer one", systemImage: "questionmark.bubble")
                                .font(.subheadline.weight(.semibold))
                        }
                    } footer: {
                        Text("Campers ask and answer each other here. No account needed.")
                    }
                }
                if search.isEmpty && section == "start" {
                    GatheringsRow()
                }

                if search.isEmpty && section == "start" && Region.current.id == "quartzsite" {
                    Section {
                        Button { storying = true } label: {
                            Label("The Quartzsite story", systemImage: "book.closed.fill")
                        }
                        .buttonStyle(WideButton(strong: false))
                        .listRowInsets(EdgeInsets()).listRowBackground(Color.clear)
                        .sheet(isPresented: $storying) { SafariView(url: URL(string: Region.current.base.absoluteString + "/story.html")!).ignoresSafeArea() }
                    } footer: {
                        Text("How a desert well became the winter home of about 2 million visitors, in moving pictures.")
                    }
                }
                if let weather = guide.data?.weather, (search.isEmpty ? section == "start" : weatherHit) {
                    WeatherSection(weather: weather)
                }
                if guide.data == nil {
                    Section {
                        if guide.failed {
                            Text("The guide did not load. Check your signal and pull down to try again.").foregroundColor(.secondary)
                        } else {
                            ProgressView().frame(maxWidth: .infinity)
                        }
                    }
                }
                if search.isEmpty && section == "photos" {
                    AlbumSection()
                }
                if search.isEmpty && (section == "services" || section == "start") {
                    HelpersSection(short: section == "start")
                }
                if search.isEmpty && section == "canada" {
                    Section {
                        ForEach(Canada.here, id: \.q) { item in
                            DisclosureGroup {
                                Text(CampWords.linked(item.a)).font(.subheadline)
                            } label: {
                                Text(item.q).font(.subheadline.weight(.semibold))
                            }
                        }
                    } header: {
                        Text("For Canadian visitors")
                    } footer: {
                        Text("Border, tax and health rules change. Confirm anything important with the official source.")
                    }
                }
                if search.isEmpty && section == "areamap", let data = guide.data {
                    AreaMapSection(data: data)
                }
                if search.isEmpty && section == "camping", let areas = guide.data?.areas {
                    Section("Camping areas") {
                        ForEach(areas) { a in
                            DisclosureGroup {
                                Text(CampWords.linked(a.text)).font(.subheadline)
                                CardExtras(map: nil, photo: a.photo)
                            } label: {
                                Text(a.name).font(.subheadline.weight(.semibold))
                            }
                        }
                    }
                }
                ForEach(Array(lists.enumerated()), id: \.element.id) { i, list in
                    Section {
                        ForEach(list.cards, id: \.self) { card in
                            GuideRow(card: card)
                        }
                    } header: {
                        VStack(alignment: .leading, spacing: 4) {
                            // A group name over the first list of each services group.
                            if let g = list.group, i == 0 || lists[i - 1].group != g {
                                Text(g).font(.headline).foregroundColor(Theme.primary).textCase(nil).padding(.top, 8)
                            }
                            Text(list.label)
                        }
                    }
                }
                if !search.isEmpty && lists.isEmpty && !weatherHit && guide.data != nil {
                    Text("Nothing in the guide matches.").foregroundColor(.secondary)
                }
                Section {
                    Button {
                        suggesting = true
                    } label: {
                        Label("Suggest a fix or a missing place", systemImage: "square.and.pencil")
                    }
                } footer: {
                    Text("No account needed. Each suggestion is checked before the guide changes.")
                }
            }
            .onChange(of: jump) { _ in withAnimation { proxy.scrollTo("content", anchor: .top) } }
            }
            .listStyle(.insetGrouped)
            .scrollContentBackground(.hidden)
            .background(Theme.page)
            .navigationTitle("Guide")
            .toolbar(.hidden, for: .navigationBar)
            .sheet(isPresented: $about) { AboutView() }
            .sheet(isPresented: $accounting) { AccountSheet() }
            .sheet(isPresented: $suggesting) { SuggestSheet() }
            .sheet(isPresented: $arriving) {
                if let late = guide.data?.late {
                    // "RV parks" and "Motels" open as a search; nothing to find means the Services page, where the GPS card is.
                    LateView(late: late, weather: guide.data?.weather) { name in
                        search = name
                        if name.isEmpty {
                            section = "services"
                            DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) { jump += 1 }
                        }
                    }
                }
            }
            .task(id: guide.data?.late != nil) { if guide.data?.late != nil, ProcessInfo.processInfo.arguments.contains("-demo-late") { arriving = true } }
            .refreshable { await guide.load() }
        }
    }
}

// The big gem, rock and RV shows.
struct ShowsView: View {
    @EnvironmentObject private var guide: GuideStore
    @State private var own = ProcessInfo.processInfo.arguments.contains("-demo-calendar") ? "calendar" : "shows"
    var fixed: String? = nil      // set by the Events tab, which has the switch itself
    private var page: String { fixed ?? own }

    var body: some View {
        NavigationStack {
            List {
                if fixed == nil {
                    Picker("View", selection: $own) {
                        Text("Shows").tag("shows")
                        Text("Calendar").tag("calendar")
                    }
                    .pickerStyle(.segmented)
                    .listRowBackground(Color.clear)
                }
                if page == "calendar" {
                    CalendarSection(shows: (guide.data?.shows ?? []) + (guide.data?.calendar ?? []))
                } else if let shows = guide.data?.shows {
                    Section {
                        DesertBanner(title: "Show season", subtitle: Region.current.showsSubtitle, scene: "bigtop")
                    }
                    .listRowInsets(EdgeInsets())
                    .listRowBackground(Color.clear)
                    ForEach(shows, id: \.self) { show in
                        HStack(alignment: .top, spacing: 12) {
                        VStack(spacing: 0) {
                            Text(show.b?.first ?? "").font(.system(size: 10, weight: .heavy)).foregroundColor(.white)
                                .frame(maxWidth: .infinity).padding(.vertical, 3).background(show.s == "ok" ? Theme.primary : Theme.accent)
                            Text((show.b?.count ?? 0) > 1 ? show.b![1] : "").font(.system(size: 13, weight: .heavy, design: .rounded))
                                .minimumScaleFactor(0.6).lineLimit(1).padding(.vertical, 6).padding(.horizontal, 2)
                        }
                        .frame(width: 58)
                        .background(Theme.card)
                        .clipShape(RoundedRectangle(cornerRadius: 9, style: .continuous))
                        .overlay(RoundedRectangle(cornerRadius: 9, style: .continuous).stroke(Color.black.opacity(0.15)))
                        VStack(alignment: .leading, spacing: 4) {
                            Text(show.n).font(.headline)
                            Text(show.w).font(.subheadline.weight(.semibold)).foregroundColor(Theme.primary)
                            Text(show.p).font(.subheadline).foregroundColor(.secondary)
                            Text(show.d).font(.subheadline)
                            Text(show.s == "ok" ? "Dates confirmed" : "Check the dates before you go")
                                .font(.caption.weight(.semibold))
                                .foregroundColor(show.s == "ok" ? Theme.primary : Theme.accent)
                        }
                        }
                        .padding(.vertical, 4)
                    }
                } else if guide.failed {
                    Text("The show dates did not load. Check your signal and pull down to try again.").foregroundColor(.secondary)
                } else {
                    ProgressView().frame(maxWidth: .infinity)
                }
            }
            .scrollContentBackground(.hidden)
            .background(Theme.page)
            .navigationTitle("Shows")
            .toolbar(.hidden, for: .navigationBar)
            .refreshable { await guide.load() }
        }
    }
}
