import SwiftUI

// The Map tab's layer screen: a full page, one row per layer, with a line on what each one shows and where it comes from.
struct LayersScreen: View {
    @Binding var landOn: Set<String>
    @Binding var placesOn: Set<String>
    @Binding var routesOn: Set<String>
    @Binding var minesOn: Bool
    @Binding var districtsOn: Bool
    let landHave: Set<String>                 // land layers this town has shapes for
    let routeNote: (RouteLayer) -> String     // the name, with its count once loaded
    let toggleRoute: (String) -> Void
    let mineCount: Int
    @Binding var nationalOn: Bool
    @Binding var wildOn: Bool
    @Binding var fireOn: Bool
    @ObservedObject var live: LiveStore
    @Binding var parcelsOn: Bool
    @Environment(\.dismiss) private var dismiss

    private func row<Swatch: View>(_ name: String, _ about: String, isOn: Binding<Bool>, @ViewBuilder swatch: () -> Swatch) -> some View {
        Toggle(isOn: isOn) {
            HStack(alignment: .top, spacing: 12) {
                swatch().frame(width: 28, height: 28)
                VStack(alignment: .leading, spacing: 2) {
                    Text(name).font(.body.weight(.semibold))
                    Text(about).font(.footnote).foregroundColor(.secondary).fixedSize(horizontal: false, vertical: true)
                }
            }
            .padding(.vertical, 3)
        }
    }

    private func preset(_ title: String, _ symbol: String, _ about: String, _ apply: @escaping () -> Void) -> some View {
        Button(action: apply) {
            VStack(spacing: 3) {
                Image(systemName: symbol).font(.title3)
                Text(title).font(.caption.weight(.bold))
                Text(about).font(.caption2).foregroundColor(.secondary).multilineTextAlignment(.center).lineLimit(2)
            }
            .frame(maxWidth: .infinity, minHeight: 78).padding(.horizontal, 4)
            .background(Theme.soft).clipShape(RoundedRectangle(cornerRadius: 12))
        }
        .buttonStyle(.plain)
    }

    private func setRoutes(_ want: Set<String>) {
        for layer in routeLayers where routesOn.contains(layer.id) != want.contains(layer.id) { toggleRoute(layer.id) }
    }

    var body: some View {
        NavigationStack {
            List {
                Section {
                    HStack(spacing: 8) {
                        preset("Camping", "tent.fill", "Where you can stay") {
                            landOn = ["blm", "free", "ltva", "trust", "crit"]; placesOn = ["camp", "water"]; setRoutes([]); minesOn = false
                        }
                        preset("Off-road", "car.side.fill", "Land and routes") {
                            landOn = ["blm", "trust", "mil", "refuge", "crit"]; placesOn = ["see"]; setRoutes(["blm", "off"]); minesOn = false
                        }
                        preset("Exploring", "binoculars.fill", "Sights, trails, mines") {
                            landOn = ["blm", "trust"]; placesOn = ["see"]; setRoutes(["hike", "off"]); minesOn = true
                        }
                    }
                    .listRowInsets(EdgeInsets(top: 8, leading: 12, bottom: 8, trailing: 12))
                    .listRowBackground(Color.clear)
                } header: {
                    Text("Quick picks")
                } footer: {
                    Text("A quick pick sets the switches below. Change any of them afterwards.")
                }
                Section {
                    ForEach(landLayers.filter { landHave.contains($0.id) }) { layer in
                        row(layer.name, layer.about, isOn: Binding(get: { landOn.contains(layer.id) }, set: { if $0 { landOn.insert(layer.id) } else { landOn.remove(layer.id) } })) {
                            RoundedRectangle(cornerRadius: 5).fill(Color(layer.color).opacity(0.45))
                                .overlay(RoundedRectangle(cornerRadius: 5).stroke(Color(layer.color), style: StrokeStyle(lineWidth: 2, dash: layer.dashed ? [4, 3] : [])))
                        }
                    }
                } header: {
                    Text("Who manages the land")
                } footer: {
                    Text("Shaded areas. Press and hold any spot on the map to ask whose land it is.")
                }
                if ParcelStore.covered {
                    Section {
                        row("Property lines and addresses",
                            "Parcel outlines in La Paz County. They appear by themselves when you zoom in close; tap inside one for its street address, parcel number and the county's own map.",
                            isOn: $parcelsOn) {
                            RoundedRectangle(cornerRadius: 3).stroke(Color.primary, lineWidth: 2)
                                .overlay(Rectangle().fill(Color.primary).frame(width: 2)).padding(2)
                        }
                    } header: {
                        Text("Property")
                    } footer: {
                        Text("From the county assessor. Not a survey or a legal boundary.")
                    }
                }
                Section {
                    row("Public land everywhere",
                        "BLM's national map of who manages the land. Yellow is BLM, as it is here. It carries the colors on past this area when you zoom out.",
                        isOn: $nationalOn) {
                        RoundedRectangle(cornerRadius: 5).fill(Color(red: 0.95, green: 0.86, blue: 0.6))
                            .overlay(RoundedRectangle(cornerRadius: 5).stroke(Color(red: 0.71, green: 0.54, blue: 0), lineWidth: 2))
                    }
                    row(wildOn && !live.wild.isEmpty ? "Wilderness areas \(live.wild.count)" : "Wilderness areas",
                        "BLM wilderness areas within about 400 miles, outlined in green. No vehicles or bikes inside." + (wildOn && !live.wildNote.isEmpty ? " " + live.wildNote : ""),
                        isOn: $wildOn) {
                        RoundedRectangle(cornerRadius: 5).fill(Color(wildColor).opacity(0.3))
                            .overlay(RoundedRectangle(cornerRadius: 5).stroke(Color(wildColor), style: StrokeStyle(lineWidth: 2, dash: [4, 3])))
                    }
                } header: {
                    Text("Across the whole country")
                } footer: {
                    Text("These come live from BLM, so they need a signal.")
                }
                Section {
                    row(fireOn && !live.fires.isEmpty ? "Wildfires \(live.fires.count)" : "Wildfires",
                        "Outlines of fires burning now within about 400 miles, from the National Interagency Fire Center." + (fireOn && !live.fireNote.isEmpty ? " " + live.fireNote : ""),
                        isOn: $fireOn) {
                        Image(systemName: "flame.fill").font(.system(size: 12, weight: .bold)).foregroundColor(.white)
                            .frame(width: 28, height: 28).background(Color(fireColor)).clipShape(Circle())
                    }
                } header: {
                    Text("Happening now")
                } footer: {
                    Text("An outline can lag the fire. Follow evacuation orders and road closures, not this map. Needs a signal.")
                }
                Section {
                    ForEach(routeLayers) { layer in
                        row(routeNote(layer), layer.about, isOn: Binding(get: { routesOn.contains(layer.id) }, set: { _ in toggleRoute(layer.id) })) {
                            Capsule().fill(Color(layer.color)).frame(width: 28, height: 6).frame(maxHeight: .infinity)
                        }
                    }
                } header: {
                    Text("Trails and routes")
                } footer: {
                    Text("A line on the map does not mean a route is open, legal for your vehicle or passable.")
                }
                Section("Places from the guide") {
                    ForEach(pinGroups) { g in
                        row(g.name, g.about, isOn: Binding(get: { placesOn.contains(g.id) }, set: { if $0 { placesOn.insert(g.id) } else { placesOn.remove(g.id) } })) {
                            Image(systemName: g.symbol).font(.system(size: 12, weight: .bold)).foregroundColor(.white)
                                .frame(width: 28, height: 28).background(Color(g.color)).clipShape(Circle())
                        }
                    }
                }
                Section {
                    row(mineCount > 0 && minesOn ? "Old mines and prospects \(mineCount)" : "Old mines and prospects",
                        "Every mine, prospect and mineral find in the US Geological Survey's public records near \(Region.current.name): its name, what was dug and whether it ever produced.",
                        isOn: $minesOn) {
                        Image(systemName: "hammer.fill").font(.system(size: 12, weight: .bold)).foregroundColor(.white)
                            .frame(width: 28, height: 28).background(Color(mineColor)).clipShape(Circle())
                    }
                    row("Mining districts",
                        "The historic districts the USGS records name, such as Plomosa or Castle Dome. There are no official outlines, so each dashed line is only drawn around the mines recorded in that district. Tap a mine to see which part of its district it is in.",
                        isOn: $districtsOn) {
                        RoundedRectangle(cornerRadius: 5).fill(Color(mineColor).opacity(0.12))
                            .overlay(RoundedRectangle(cornerRadius: 5).stroke(Color(mineColor), style: StrokeStyle(lineWidth: 2, dash: [3, 4])))
                    }
                } header: {
                    Text("Mining history")
                } footer: {
                    Text("Positions are approximate and many sites are on private land or active claims. Stay out of shafts and tunnels.")
                }
            }
            .tint(Theme.primary)
            .navigationTitle("Map layers")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .confirmationAction) { Button("Done") { dismiss() }.fontWeight(.bold) } }
        }
    }
}

let mineColor = UIColor(red: 120 / 255, green: 82 / 255, blue: 45 / 255, alpha: 1)

// The layer choices are kept between visits.
enum LayerMemory {
    static func load(_ key: String, _ fallback: Set<String>) -> Set<String> {
        // Version 2.6 added layers after some people had saved theirs: switch the new ones on once, then leave it to them.
        let updated = key + "Updated26"
        guard let saved = UserDefaults.standard.stringArray(forKey: key) else {
            UserDefaults.standard.set(true, forKey: updated)   // a new install starts with the current set, so there is nothing to bring up to date
            return fallback
        }
        if key == "layLand" || key == "layPlaces", !UserDefaults.standard.bool(forKey: updated) {
            UserDefaults.standard.set(true, forKey: updated)
            let more: Set<String> = key == "layLand" ? ["trust", "crit"] : saved.contains("svc") ? ["water"] : []
            let all = Set(saved).union(more)
            save(key, all)
            return all
        }
        return Set(saved)
    }
    static func save(_ key: String, _ value: Set<String>) { UserDefaults.standard.set(Array(value), forKey: key) }
}
