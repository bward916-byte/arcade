import SwiftUI

// Camp Helpers: services that campers and locals post on the town's website (deliveries, repairs, rides, pet care).
struct Helper: Identifiable, Hashable {
    let id: String
    let title: String
    let price: String
    let text: String
    let kind: String
    let phone: String
    let ts: Double
    var kindName: String {
        ["delivery": "Delivery", "repairs": "Repairs", "rides": "Rides", "pets": "Pet care", "cleaning": "Cleaning", "other": "Other"][kind] ?? "Service"
    }
    var dial: String { phone.filter { $0.isNumber || $0 == "+" } }
}

extension Site {
    // The services showing on the town's site right now, newest first. Empty when there are none or no signal.
    static func helpers() async -> [Helper] {
        let url = base.appendingPathComponent("api").appendingPathComponent("docs").appendingPathComponent("listings")
        guard let (data, _) = try? await URLSession.shared.data(from: url),
              let rows = (try? JSONSerialization.jsonObject(with: data)) as? [[String: Any]] else { return [] }
        return rows.compactMap { row -> Helper? in
            let d = (row["data"] as? [String: Any]) ?? row
            guard let id = row["id"] as? String, (d["cat"] as? String) == "services", let title = d["title"] as? String, !title.isEmpty,
                  (d["sold"] as? Bool) != true, (d["pending"] as? Bool) != true, ((d["flag"] as? String) ?? "").isEmpty else { return nil }
            return Helper(id: id, title: title, price: d["price"] as? String ?? "", text: d["text"] as? String ?? "",
                          kind: d["kind"] as? String ?? "", phone: d["phone"] as? String ?? "", ts: (d["ts"] as? NSNumber)?.doubleValue ?? 0)
        }
        .sorted { $0.ts > $1.ts }
    }
}

enum HelperSheet: String, Identifiable { case post, manage; var id: String { rawValue } }

// The box at the top of Services (and a short one on Start here).
struct HelpersSection: View {
    var short = false
    @State private var helpers: [Helper] = []
    @State private var loaded = false
    @Environment(\.openURL) private var openURL
    @ObservedObject private var account = TrackAccount.shared
    @State private var sheet: HelperSheet?      // one sheet, so the two buttons can never open each other's screen
    @State private var mine: [String: MyAd] = [:]      // the signed-in person's own listings, which get an Edit button
    @State private var editing: MyAd?

    private func load() async {
        helpers = await Site.helpers()
        loaded = true
        if account.signedIn, let all = await Site.mine() { mine = Dictionary(all.ads.map { ($0.id, $0) }, uniquingKeysWith: { a, _ in a }) } else { mine = [:] }
    }

    private var postLink: URL { URL(string: Site.base.absoluteString + "/?post=service") ?? Site.base }

    var body: some View {
        Section {
            if helpers.isEmpty {
                Text(loaded ? "Nobody listed yet. Deliver water, fix rigs, give rides or walk dogs? Post it free."
                            : "Campers and locals who come to your site.")
                    .font(.subheadline).foregroundColor(.secondary)
            }
            ForEach(helpers.prefix(short ? 2 : 12)) { helper in
                VStack(alignment: .leading, spacing: 6) {
                    Text(helper.title).font(.subheadline.weight(.semibold))
                    Text([helper.kindName, helper.price].filter { !$0.isEmpty && $0.lowercased() != "ask" }.joined(separator: " · ")).font(.caption).foregroundColor(.secondary)
                    if !short && !helper.text.isEmpty { Text(helper.text).font(.subheadline) }
                    HStack(spacing: 10) {
                        if !helper.dial.isEmpty {
                            if let call = URL(string: "tel:" + helper.dial) { Button { openURL(call) } label: { Label("Call", systemImage: "phone.fill") }.buttonStyle(WideButton(tight: true)) }
                            if let text = URL(string: "sms:" + helper.dial) { Button { openURL(text) } label: { Label("Text", systemImage: "message.fill") }.buttonStyle(WideButton(strong: false, tight: true)) }
                        }
                        if let page = URL(string: Site.base.absoluteString + "/?l=" + helper.id) {
                            Button { openURL(page) } label: { Label(helper.dial.isEmpty ? "Message" : "More", systemImage: "arrow.up.right.square") }.buttonStyle(WideButton(strong: false, tight: true))
                        }
                    }
                    if let own = mine[helper.id] {
                        Button { editing = own } label: { Label("Edit my listing", systemImage: "pencil") }.buttonStyle(WideButton(strong: false))
                    }
                }
                .padding(.vertical, 4)
                .alignmentGuide(.listRowSeparatorLeading) { _ in 0 }      // the line between listings runs the full width
            }
            Button { sheet = .post } label: { Label("Post your service", systemImage: "plus.circle.fill") }.buttonStyle(WideButton())
                .alignmentGuide(.listRowSeparatorLeading) { _ in 0 }
            if account.signedIn {
                Button { sheet = .manage } label: { Label("Change or delete my services", systemImage: "pencil") }.buttonStyle(WideButton(strong: false))
            }
        } header: {
            Text("Camp Helpers")
        } footer: {
            Text(short ? "More under Services." : "These are campers and locals, not businesses this guide has checked. Agree on the price before the work starts.")
        }
        .task(id: account.key) { await load() }
        .sheet(item: $editing, onDismiss: { Task { await load() } }) { EditMyAd(ad: $0) }
        .sheet(item: $sheet, onDismiss: { Task { await load() } }) { which in
            if which == .post { PostAdView(service: true) }
            else { NavigationStack { MyListingsView().toolbar { ToolbarItem(placement: .topBarTrailing) { Button("Done") { sheet = nil } } } } }
        }
    }
}
