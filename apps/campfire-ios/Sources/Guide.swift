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
    var pages: [GuideGroup]?  // the front page: groups of tiles
    var spots: [String: [Double]]?   // where a listed place is
    var tags: [String: String]?      // a warning on a place, such as "Call first"
    var confirmed: [String: Double]? // places whose owner has checked the listing, and when (milliseconds)
    var lookup: [String]?     // real places with no address or phone, found by a map search
}

struct GuideList: Codable, Identifiable {
    let id: String
    let section: String
    let label: String
    var group: String?        // services only: Emergencies and health, RV needs, Supplies or Eat and meet
    var note: String?         // a line under the list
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
        // A copy saved by an older version of the app has no front page in it, so the packed one is used instead.
        if data == nil, let saved = try? Data(contentsOf: cacheFile), let old = try? JSONDecoder().decode(GuideData.self, from: saved), old.pages != nil {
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
