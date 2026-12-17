import SwiftUI
import MapKit
import WebKit

// One card on a guide page, with its spot and its number on the page's map.
struct PlaceItem: Identifiable {
    let list: GuideList
    let index: Int
    let card: GuideCard
    let at: CLLocationCoordinate2D?
    let number: Int?
    var id: String { list.id + "|" + String(index) }
    var words: String {
        let menu = card.menu.map { " menu: " + $0.words } ?? ""
        return card.title + " " + card.text + menu
    }
}

// The address, phone numbers and websites inside a place's text, so they can be buttons. The same rules as the website.
struct PlaceParts {
    var phones: [String] = []
    var sites: [String] = []
    var address = ""
    var rest = ""

    private static let phone = try! NSRegularExpression(pattern: "\\(\\d{3}\\) \\d{3}-\\d{4}")
    private static let site = try! NSRegularExpression(pattern: "\\b(?:[a-z0-9-]+\\.)+(?:com|org|net|us|gov)(?:/[A-Za-z0-9/._-]*[A-Za-z0-9/])?")
    private static let street = try! NSRegularExpression(pattern: "^(\\d{2,5}[A-Z]? (?:[NSEW] )?[A-Z0-9][^.]{2,90}?)\\.(?: |$)")
    private static let inStreet = try! NSRegularExpression(pattern: ",? ?\\(\\d{3}\\) \\d{3}-\\d{4}(?: ext\\. ?\\d+)?")

    private static func all(_ re: NSRegularExpression, _ text: String) -> [String] {
        var out: [String] = []
        for m in re.matches(in: text, range: NSRange(text.startIndex..., in: text)) {
            if let r = Range(m.range, in: text), !out.contains(String(text[r])) { out.append(String(text[r])) }
        }
        return out
    }

    init(_ text: String) {
        phones = PlaceParts.all(PlaceParts.phone, text)
        sites = PlaceParts.all(PlaceParts.site, text)
        rest = text
        let whole = NSRange(text.startIndex..., in: text)
        if let m = PlaceParts.street.firstMatch(in: text, range: whole), let inner = Range(m.range(at: 1), in: text), let outer = Range(m.range, in: text) {
            let line = String(text[inner])
            let bare = PlaceParts.inStreet.stringByReplacingMatches(in: line, range: NSRange(line.startIndex..., in: line), withTemplate: "")
            address = bare.trimmingCharacters(in: CharacterSet(charactersIn: ", /"))
            rest = text[outer.upperBound...].trimmingCharacters(in: .whitespaces)
        }
        // A single phone number is on the Call button, so it does not need to be read out again.
        if phones.count == 1 {
            for lead in [". Call ", ". ", ", "] {
                rest = rest.replacingOccurrences(of: lead + phones[0] + ".", with: ".")
            }
            for lead in ["Call " + phones[0] + ".", phones[0] + "."] where rest.hasPrefix(lead) {
                rest = String(rest.dropFirst(lead.count)).trimmingCharacters(in: .whitespaces)
            }
        }
    }
}

// A place, rule or sight as a card: what it is, where it is, its menu, and buttons to call it or drive there.
struct PlaceCard: View {
    let item: PlaceItem
    let tint: Color
    var lit = false
    @EnvironmentObject private var guide: GuideStore
    @State private var menuOpen = false

    private struct Action: Identifiable {
        let title: String
        let symbol: String
        let url: URL
        let strong: Bool
        var id: String { title + url.absoluteString }
    }

    private func actions(_ parts: PlaceParts) -> [Action] {
        var out: [Action] = []
        func add(_ title: String, _ symbol: String, _ link: String, _ strong: Bool) {
            if let url = URL(string: link) { out.append(Action(title: title, symbol: symbol, url: url, strong: strong)) }
        }
        let name = item.card.title
        if name == "In an emergency" || name == "Emergencies" { add("Call 911", "phone.fill", "tel:911", true); return out }
        for phone in parts.phones.prefix(3) { add(parts.phones.count > 1 ? phone : "Call", "phone.fill", "tel:" + phone.filter { $0.isNumber }, true) }
        if let at = item.at {
            add("Directions", "arrow.triangle.turn.up.right.diamond", "https://www.google.com/maps/dir/?api=1&destination=\(at.latitude),\(at.longitude)", false)
        } else if let map = item.card.map {
            add("Directions", "arrow.triangle.turn.up.right.diamond", map.replacingOccurrences(of: "/search/?api=1&query=", with: "/dir/?api=1&destination="), false)
        }
        for site in parts.sites.prefix(3) {
            let short = String(site.split(separator: "/").first ?? "")
            add(parts.sites.count > 1 ? short : "Website", "safari", "https://" + site, false)
        }
        if out.isEmpty, (guide.data?.lookup ?? []).contains(name),
           let q = (name + " Quartzsite AZ").addingPercentEncoding(withAllowedCharacters: .alphanumerics) {
            add("Find in Maps", "mappin.and.ellipse", "https://www.google.com/maps/search/?api=1&query=" + q, false)
        }
        return out
    }

    var body: some View {
        let parts = PlaceParts(item.card.text), buttons = actions(parts)
        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .top, spacing: 10) {
                if let n = item.number {
                    Text(String(n)).font(.footnote.weight(.bold)).monospacedDigit().foregroundColor(.white)
                        .frame(width: 28, height: 28).background(tint).clipShape(Circle()).accessibilityHidden(true)
                }
                VStack(alignment: .leading, spacing: 4) {
                    Text(item.card.title).font(.headline).fixedSize(horizontal: false, vertical: true).accessibilityAddTraits(.isHeader)
                    if let tag = guide.data?.tags?[item.card.title] {
                        Text(tag).font(.caption.weight(.bold)).foregroundColor(GuideLook.hex("#7a3d00"))
                            .padding(.horizontal, 8).padding(.vertical, 3).background(GuideLook.gold.opacity(0.35)).clipShape(Capsule())
                    }
                    if let when = guide.data?.confirmed?[item.card.title] {
                        Label("Confirmed by the owner, " + Date(timeIntervalSince1970: when / 1000).formatted(.dateTime.month(.wide).year()), systemImage: "checkmark.seal.fill")
                            .font(.caption.weight(.bold)).foregroundColor(Theme.primary)
                    }
                    if !parts.rest.isEmpty {
                        Text(CampWords.linked(parts.rest)).font(.subheadline).fixedSize(horizontal: false, vertical: true).textSelection(.enabled)
                    }
                    if !parts.address.isEmpty { Text(parts.address).font(.subheadline).foregroundColor(.secondary) }
                }
                Spacer(minLength: 0)
            }
            CardExtras(map: nil, photo: item.card.photo)
            if let menu = item.card.menu { menuBar(menu) }
            if !buttons.isEmpty {
                let column = GridItem(.flexible(), spacing: 8)
                LazyVGrid(columns: Array(repeating: column, count: min(2, buttons.count)), spacing: 8) {
                    ForEach(buttons) { b in
                        Link(destination: b.url) { Label(b.title, systemImage: b.symbol) }
                            .buttonStyle(WideButton(strong: b.strong, tight: true))
                            .accessibilityLabel(b.title + ", " + item.card.title)
                    }
                }
            }
        }
        .padding(13).frame(maxWidth: .infinity, alignment: .leading)
        .background(Theme.card).clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous).stroke(lit ? tint : Color.black.opacity(0.13), lineWidth: lit ? 3 : 1))
        .onAppear { if item.card.menu != nil, ProcessInfo.processInfo.arguments.contains("-demo-menu") { menuOpen = true } }
    }

    @ViewBuilder private func menuBar(_ menu: PlaceMenu) -> some View {
        Button { withAnimation(.easeInOut(duration: 0.2)) { menuOpen.toggle() } } label: {
            HStack(spacing: 8) {
                Image(systemName: "fork.knife")
                Text(menu.priced ? "Menu, " + menu.range : "What they serve")
                Spacer(minLength: 0)
                Image(systemName: menuOpen ? "chevron.up" : "chevron.down")
            }
            .font(.subheadline.weight(.bold)).foregroundColor(Theme.accent)
            .padding(.horizontal, 13).frame(maxWidth: .infinity, minHeight: 44)
            .background(Theme.accent.opacity(0.14)).clipShape(RoundedRectangle(cornerRadius: 11, style: .continuous))
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityHint(menuOpen ? "Hides the menu" : "Shows the menu")
        if menuOpen { MenuBox(menu: menu, titled: false) }
    }
}

// The moving drawing at the top of a page: the website's own, packed in the app, so it plays with no signal.
struct GuideScene: UIViewRepresentable {
    let id: String
    static let height: CGFloat = 112
    private static let art: String = {
        guard let url = Bundle.main.url(forResource: "page-art", withExtension: "txt") else { return "" }
        return (try? String(contentsOf: url, encoding: .utf8)) ?? ""
    }()

    private var page: String {
        let key = id.filter { $0.isLetter }
        let css = "html,body{margin:0;background:transparent;overflow:hidden}.pgart{border:0!important;border-radius:0!important}.pgart svg{height:\(Int(GuideScene.height))px!important}"
        let show = "var b=document.getElementById('s'),s=document.createElement('style');s.textContent=pageArt.css+\"\(css)\";document.head.appendChild(s);var f=pageArt.art['\(key)'];if(f)b.innerHTML=f();"
        let head = "<!doctype html><html><head><meta name=viewport content='width=device-width,initial-scale=1'></head><body><div id=s class='pgart on'></div>"
        return head + "<script>window.PAGE_ART_TOWN='\(Region.current.id)';</script><script>" + GuideScene.art + "</script><script>" + show + "</script></body></html>"
    }

    func makeUIView(context: Context) -> WKWebView {
        let view = WKWebView(frame: .zero)
        view.isUserInteractionEnabled = false
        view.isOpaque = false
        view.backgroundColor = .clear
        view.scrollView.backgroundColor = .clear
        view.scrollView.isScrollEnabled = false
        view.scrollView.contentInsetAdjustmentBehavior = .never
        view.isAccessibilityElement = false
        view.accessibilityElementsHidden = true
        view.loadHTMLString(page, baseURL: nil)
        return view
    }
    func updateUIView(_ view: WKWebView, context: Context) {}
}

// Things side by side that move to the next line when the row is full.
struct FlowRow: Layout {
    var gap: CGFloat = 8
    private func place(_ width: CGFloat, _ subviews: Subviews) -> (spots: [CGPoint], size: CGSize) {
        var spots: [CGPoint] = [], x: CGFloat = 0, y: CGFloat = 0, row: CGFloat = 0, widest: CGFloat = 0
        for view in subviews {
            let s = view.sizeThatFits(.unspecified)
            if x > 0 && x + s.width > width { x = 0; y += row + gap; row = 0 }
            spots.append(CGPoint(x: x, y: y))
            x += s.width + gap
            row = max(row, s.height)
            widest = max(widest, x - gap)
        }
        return (spots, CGSize(width: min(width, widest), height: y + row))
    }
    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        place(proposal.width ?? 340, subviews).size
    }
    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let spots = place(bounds.width, subviews).spots
        for (i, view) in subviews.enumerated() {
            view.place(at: CGPoint(x: bounds.minX + spots[i].x, y: bounds.minY + spots[i].y), proposal: .unspecified)
        }
    }
}

// The numbered places of a page on a map. It opens on the ones in and near town.
struct GuidePageMap: View {
    let items: [PlaceItem]
    let tint: Color
    let pick: (PlaceItem) -> Void
    @State private var region: MKCoordinateRegion

    init(items: [PlaceItem], tint: Color, pick: @escaping (PlaceItem) -> Void) {
        self.items = items
        self.tint = tint
        self.pick = pick
        _region = State(initialValue: GuidePageMap.fit(items))
    }

    private static func fit(_ items: [PlaceItem]) -> MKCoordinateRegion {
        let town = CLLocation(latitude: 33.6655, longitude: -114.22)
        let spots = items.compactMap { $0.at }
        let near = spots.filter { town.distance(from: CLLocation(latitude: $0.latitude, longitude: $0.longitude)) < 9_700 }
        let use = near.isEmpty ? spots : near
        let lats = use.map { $0.latitude }, lons = use.map { $0.longitude }
        let wide = MKCoordinateSpan(latitudeDelta: 0.06, longitudeDelta: 0.06)
        guard let south = lats.min(), let north = lats.max(), let west = lons.min(), let east = lons.max() else {
            return MKCoordinateRegion(center: Region.current.centre, span: wide)
        }
        let centre = CLLocationCoordinate2D(latitude: (south + north) / 2, longitude: (west + east) / 2)
        let span = MKCoordinateSpan(latitudeDelta: max(0.012, (north - south) * 1.35), longitudeDelta: max(0.012, (east - west) * 1.25))
        return MKCoordinateRegion(center: centre, span: span)
    }

    // Numbers that would sit on top of each other are nudged apart, a little less at every step closer in.
    private func nudges(_ size: CGSize) -> [String: CGSize] {
        let across = Double(size.width) / max(region.span.longitudeDelta, 0.0001)
        let down = Double(size.height) / max(region.span.latitudeDelta, 0.0001)
        let home = items.map { item -> CGPoint in
            let at = item.at ?? Region.current.centre
            return CGPoint(x: at.longitude * across, y: -at.latitude * down)
        }
        var spots = home
        for _ in 0..<40 {
            var moved = false
            for i in spots.indices {
                for j in 0..<i {
                    var dx = spots[i].x - spots[j].x, dy = spots[i].y - spots[j].y
                    if dx == 0 && dy == 0 { dx = 0.1; dy = 0.1 }
                    let apart = (dx * dx + dy * dy).squareRoot()
                    if apart >= 30 { continue }
                    moved = true
                    let push = (30 - apart) / 2 / apart
                    spots[i].x += dx * push
                    spots[i].y += dy * push
                    spots[j].x -= dx * push
                    spots[j].y -= dy * push
                }
            }
            if !moved { break }
        }
        var out: [String: CGSize] = [:]
        for (i, item) in items.enumerated() { out[item.id] = CGSize(width: spots[i].x - home[i].x, height: spots[i].y - home[i].y) }
        return out
    }

    var body: some View {
        GeometryReader { box in
            let nudge = nudges(box.size)
            Map(coordinateRegion: $region, annotationItems: items) { item in
                MapAnnotation(coordinate: item.at ?? Region.current.centre) {
                    Button { pick(item) } label: {
                        Text(String(item.number ?? 0)).font(.footnote.weight(.bold)).monospacedDigit().foregroundColor(.white)
                            .frame(width: 28, height: 28).background(tint).clipShape(Circle())
                            .overlay(Circle().stroke(Color.white, lineWidth: 2))
                    }
                    .buttonStyle(.plain).accessibilityLabel(item.card.title)
                    .offset(nudge[item.id] ?? .zero)
                }
            }
        }
        .frame(height: 280)
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        .onChange(of: items.map { $0.id }) { _ in region = GuidePageMap.fit(items) }
    }
}

// Less empty space between the parts of a page, where the phone's iOS can do it.
struct CloserSections: ViewModifier {
    func body(content: Content) -> some View {
        if #available(iOS 17.0, *) {
            content.listSectionSpacing(14).contentMargins(.top, 6, for: .scrollContent)
        } else {
            content
        }
    }
}

// A page of the guide: its scene, filters, map and cards, and the rest of its group at the bottom.
struct GuidePageView: View {
    let id: String
    @Binding var path: [GuideStop]
    let open: (GuidePage) -> Void
    let calendar: () -> Void
    @Binding var arriving: Bool
    @EnvironmentObject private var guide: GuideStore
    @State private var picked: GuidePage.Filter?
    @State private var mapOpen = ProcessInfo.processInfo.arguments.contains("-demo-eatmap")
    @State private var lit = ""
    @State private var suggesting = false

    private var group: GuideGroup? { guide.data?.pages?.first { g in g.items.contains { $0.id == id } } }
    private var page: GuidePage? { group?.items.first { $0.id == id } }
    private var tint: Color { group?.tint ?? Theme.primary }

    // Every card of the page, numbered where there is a spot for it.
    private func items(_ page: GuidePage) -> [PlaceItem] {
        guard let data = guide.data else { return [] }
        var out: [PlaceItem] = [], n = 0
        for list in data.lists where page.lists.contains(list.id) {
            for (i, card) in list.cards.enumerated() {
                let at = data.spot(card.title)
                if at != nil { n += 1 }
                out.append(PlaceItem(list: list, index: i, card: card, at: at, number: at == nil ? nil : n))
            }
        }
        return out
    }
    private func test(_ f: GuidePage.Filter, _ item: PlaceItem) -> Bool {
        var how: String.CompareOptions = .regularExpression
        if f.any == true { how.insert(.caseInsensitive) }
        return item.words.range(of: f.match, options: how) != nil
    }

    var body: some View {
        ScrollViewReader { proxy in
            List {
                if let page { content(page, proxy) }
            }
            .listStyle(.insetGrouped)
            .modifier(CloserSections())
            .scrollContentBackground(.hidden)
            .background(Theme.page)
        }
        .navigationTitle(page?.title ?? "Guide")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar(.visible, for: .navigationBar)
        .sheet(isPresented: $suggesting) { SuggestSheet() }
        .refreshable { await guide.load() }
    }

    private func clear<V: View>(_ view: V) -> some View {
        view.listRowInsets(EdgeInsets(top: 5, leading: 0, bottom: 5, trailing: 0)).listRowBackground(Color.clear).listRowSeparator(.hidden)
    }

    @ViewBuilder private func content(_ page: GuidePage, _ proxy: ScrollViewProxy) -> some View {
        let all = items(page)
        Section {
            if page.art == true {
                clear(GuideScene(id: page.id).frame(height: GuideScene.height).clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous)))
            }
            if page.id == "arrive", guide.data?.late != nil { clear(LateButton { arriving = true }) }
            if page.id == "camping" { clear(LandAskButton()) }
            if page.id == "music" {
                clear(Button(action: calendar) { Label("Dates and bands on the calendar", systemImage: "calendar") }.buttonStyle(WideButton()))
            }
            if page.id == "faq" {
                clear(Button { path.append(.questions) } label: { Label("Ask a question or help answer one", systemImage: "questionmark.bubble") }.buttonStyle(WideButton()))
            }
        }
        if page.id == "emergency" { Section { GPSCard(pins: guide.data?.pins ?? []) } header: { Text("Tell them where you are") } }
        if page.id == "weather", let weather = guide.data?.weather { WeatherSection(weather: weather) }
        if page.id == "photos" { AlbumSection() }
        if page.id == "camping", let data = guide.data { camping(data) }
        if page.id == "faq" || page.id == "canada" { folded(all) } else if !all.isEmpty { cards(page, all, proxy) }
        Section {
            ForEach(notes(page), id: \.self) { note in
                clear(Text(note).font(.footnote).foregroundColor(.secondary).fixedSize(horizontal: false, vertical: true))
            }
            clear(Button { suggesting = true } label: { Label("Suggest a fix or a missing place", systemImage: "square.and.pencil") }.buttonStyle(WideButton(strong: false)))
            if let group {
                clear(VStack(alignment: .leading, spacing: 8) {
                    Text("More in " + group.name.lowercased()).font(.title3.weight(.bold)).accessibilityAddTraits(.isHeader)
                    GuideTiles(pages: group.items.filter { $0.id != page.id }, tint: { _ in group.tint }, line: { guide.data?.line($0) ?? "" }, open: open)
                }.padding(.top, 10))
            }
        }
    }

    private func notes(_ page: GuidePage) -> [String] {
        let own = page.note.map { [$0] } ?? []
        return own + (guide.data?.lists ?? []).filter { page.lists.contains($0.id) }.compactMap { $0.note }
    }

    // Filters, the count, the map and the cards.
    @ViewBuilder private func cards(_ page: GuidePage, _ all: [PlaceItem], _ proxy: ScrollViewProxy) -> some View {
        let filters = (page.filters ?? []).filter { f in all.contains { test(f, $0) } }
        let shown = picked.map { f in all.filter { test(f, $0) } } ?? all
        let mapped = shown.filter { $0.at != nil }
        Section {
            if !filters.isEmpty {
                clear(FlowRow {
                    chip("All \(all.count)", picked == nil) { picked = nil }
                    ForEach(filters, id: \.self) { f in chip(f.name, picked == f) { picked = f } }
                })
            }
            if page.noun != nil || all.contains(where: { $0.at != nil }) {
                clear(HStack {
                    Text(page.count(shown.count)).font(.headline)
                    Spacer()
                    if !mapped.isEmpty {
                        Button { withAnimation { mapOpen.toggle() } } label: { Label(mapOpen ? "Hide map" : "Show on map", systemImage: "map") }
                            .buttonStyle(WideButton(strong: false, tight: true)).frame(width: 170)
                    }
                })
            }
            if mapOpen && !mapped.isEmpty {
                clear(GuidePageMap(items: mapped, tint: tint) { item in
                    lit = item.id
                    withAnimation { proxy.scrollTo(item.id, anchor: .center) }
                })
            }
            ForEach(shown) { item in
                clear(VStack(alignment: .leading, spacing: 8) {
                    if page.lists.count > 1, shown.first(where: { $0.list.id == item.list.id })?.id == item.id {
                        Text(item.list.label).font(.title3.weight(.bold)).padding(.top, 8).accessibilityAddTraits(.isHeader)
                    }
                    PlaceCard(item: item, tint: tint, lit: lit == item.id)
                })
                .id(item.id)
            }
        }
    }

    private func chip(_ name: String, _ on: Bool, _ action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(name).font(.subheadline.weight(.semibold)).lineLimit(1)
                .padding(.horizontal, 14).frame(minHeight: 40)
                .foregroundColor(on ? .white : .primary)
                .background(on ? Theme.primary : Theme.card).clipShape(Capsule())
                .overlay(Capsule().stroke(Color.black.opacity(on ? 0 : 0.4)))
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(on ? .isSelected : [])
    }

    // Questions and answers: the question, and the answer when it is opened.
    private func folded(_ all: [PlaceItem]) -> some View {
        Section { ForEach(all) { GuideRow(card: $0.card) } }
    }

    @ViewBuilder private func camping(_ data: GuideData) -> some View {
        AreaMapSection(data: data)
        Section("Camping areas") {
            ForEach(data.areas) { a in
                DisclosureGroup {
                    Text(CampWords.linked(a.text)).font(.subheadline)
                    CardExtras(map: nil, photo: a.photo)
                } label: {
                    Text(a.name).font(.subheadline.weight(.semibold))
                }
            }
        }
    }
}
