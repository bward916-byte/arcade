import Foundation
import CoreLocation

// The street address (and, where the county offers them, acres, zoning and a link to its own record) for a tapped
// parcel, asked of the same public map service the parcel lines came from. Needs a signal; owners are never asked for.
struct ParcelDetails: Equatable {
    var addresses: [String] = []
    var facts: [Fact] = []
    var link: URL?               // the county's own page for this parcel, when there is one
    struct Fact: Equatable, Identifiable { let id: String; let value: String }
}

enum ParcelLookup {
    private struct Source { let url: String; let street: [String]; let city: [String] }

    // Where each state's (or Arizona county's) parcels came from, and which fields hold the street address.
    private static let states: [String: Source] = [
        "nc": Source(url: "https://services.nconemap.gov/secure/rest/services/NC1Map_Parcels/FeatureServer/1", street: ["siteadd"], city: ["scity"]),
        "wi": Source(url: "https://services3.arcgis.com/n6uYoouQZW75n5WI/arcgis/rest/services/Wisconsin_Statewide_Parcels_DB/FeatureServer/0", street: ["SITEADRESS"], city: ["PLACENAME"]),
        "in": Source(url: "https://gisdata.in.gov/server/rest/services/Hosted/Parcel_Boundaries_of_Indiana_Current/FeatureServer/0", street: ["prop_add", "dlgf_prop_address"], city: ["prop_city", "dlgf_prop_address_city"]),
        "wv": Source(url: "https://services.wvgis.wvu.edu/arcgis/rest/services/Planning_Cadastre/WV_Parcels/MapServer/0", street: ["FullPhysicalAddress"], city: []),
        "ar": Source(url: "https://gis.arkansas.gov/arcgis/rest/services/FEATURESERVICES/Planning_Cadastre/MapServer/6", street: ["adrnum", "predir", "pstrnam", "pstrtype", "sufdir"], city: ["adrcity"]),
        "co": Source(url: "https://gis.colorado.gov/Public/rest/services/Address_and_Parcel/Colorado_Public_Parcels/MapServer/0", street: ["situsAdd"], city: ["situsCity"]),
        "wa": Source(url: "https://services.arcgis.com/jsIt88o09Q0r1j8h/ArcGIS/rest/services/Current_Parcels/FeatureServer/0", street: ["SITUS_ADDRESS"], city: ["SITUS_CITY_NM"]),
        "nj": Source(url: "https://services2.arcgis.com/XVOqAjTOJ5P6ngMu/ArcGIS/rest/services/Parcels_Composite_NJ_WM/FeatureServer/0", street: ["ST_ADDRESS", "PROP_LOC"], city: ["CITY_STATE"]),
        "ny": Source(url: "https://nysgeohub.ny.gov/arcgis/rest/services/Parcels/NYS_Tax_Parcels_Public/FeatureServer/1", street: ["PARCEL_ADDR"], city: ["CITYTOWN_NAME"]),
        "ct": Source(url: "https://services3.arcgis.com/3FL1kr7L4LvwA2Kb/ArcGIS/rest/services/Connecticut_CAMA_and_Parcel_Layer/FeatureServer/0", street: ["Location_1", "Location"], city: ["Property_City"]),
        "ut": Source(url: "https://services1.arcgis.com/99lidPhWCzftIe9K/ArcGIS/rest/services/Parcels_Utah/FeatureServer/0", street: ["PARCEL_ADD"], city: ["PARCEL_CITY"]),
        "mt": Source(url: "https://gis.dnrc.mt.gov/arcgis/rest/services/DNRALL/Cadastral/FeatureServer/0", street: ["AddressLine1"], city: ["CityStateZip"]),
        "oh": Source(url: "https://gis.ohiodnr.gov/arcgis/rest/services/OIT_Services/odnr_landbase_v2/MapServer/4", street: [], city: []),
        "md": Source(url: "https://mdgeodata.md.gov/imap/rest/services/PlanningCadastre/MD_ParcelBoundaries/MapServer/0", street: ["ADDRESS"], city: ["CITY"]),
        "mn": Source(url: "https://enterprise.gisdata.mn.gov/aghost/rest/services/us_mn_state_mngeo/plan_parcels_open/FeatureServer/0", street: ["anumber", "st_pre_dir", "st_name", "st_pos_typ", "st_pos_dir"], city: ["ctu_name"]),
        "wy": Source(url: "https://gis2.statelands.wyo.gov/arcgis/rest/services/oslisde/Parcels2025/MapServer/0", street: ["locationad"], city: []),
    ]
    private static let arizona = ["apache", "cochise", "coconino", "gila", "graham", "greenlee", "la_paz", "maricopa", "mohave", "navajo", "pima", "pinal", "santa_cruz", "yavapai", "yuma"]

    private static func source(for area: String) -> Source? {
        if area.hasPrefix("az_"), let i = arizona.firstIndex(of: String(area.dropFirst(3))) {
            return Source(url: "https://azwatermaps.azwater.gov/arcgis/rest/services/General/Parcels/MapServer/\(i)", street: ["SITE_ADDRESS"], city: ["SITE_CITY"])
        }
        return states[String(area.prefix(2))]
    }

    private static func get(_ url: URL?) async -> Any? {
        guard let url else { return nil }
        var request = URLRequest(url: url)
        request.timeoutInterval = 12
        guard let (data, response) = try? await URLSession.shared.data(for: request), (response as? HTTPURLResponse)?.statusCode == 200 else { return nil }
        return try? JSONSerialization.jsonObject(with: data)
    }

    // "123  MAIN ST" from the record's own fields, cleaned up. Blank and placeholder values are skipped.
    private static func text(_ a: [String: Any], _ keys: [String]) -> String {
        let parts = keys.compactMap { k -> String? in
            guard let v = a[k] else { return nil }
            let s = (v as? String) ?? ((v as? NSNumber).map { $0.stringValue } ?? "")
            let t = s.trimmingCharacters(in: .whitespaces)
            return t.isEmpty || t == "0" || t.uppercased() == "NULL" ? nil : t
        }
        return parts.joined(separator: " ").split(separator: " ").joined(separator: " ")
    }

    private static func nice(_ s: String) -> String {
        s.capitalized.replacingOccurrences(of: "Po Box", with: "PO Box")
    }

    static func details(area: String, id: String, at spot: CLLocationCoordinate2D) async -> ParcelDetails? {
        // Riverside County, California: lines and parcel numbers only, with the county's own property page one tap away.
        // The same link Blythe Local uses; ownership is the county's to give, under its rules.
        if area == "ca_riverside" {
            let number = id.filter { $0.isNumber }
            guard number.count == 9 else { return nil }
            var made = ParcelDetails()
            made.link = URL(string: "https://rivcoview.rivcoacr.org/#/Property-Search/" + number)
            return made
        }
        guard let src = source(for: area) else { return nil }
        var parts = URLComponents(string: src.url + "/query")
        parts?.queryItems = [URLQueryItem(name: "f", value: "json"), URLQueryItem(name: "geometry", value: "\(spot.longitude),\(spot.latitude)"),
                             URLQueryItem(name: "geometryType", value: "esriGeometryPoint"), URLQueryItem(name: "inSR", value: "4326"),
                             URLQueryItem(name: "spatialRel", value: "esriSpatialRelIntersects"), URLQueryItem(name: "outFields", value: "*"),
                             URLQueryItem(name: "returnGeometry", value: "false")]
        guard let json = await get(parts?.url) as? [String: Any], let found = json["features"] as? [[String: Any]],
              let a = found.first?["attributes"] as? [String: Any] else { return nil }
        var made = ParcelDetails()
        let street = text(a, src.street), city = text(a, src.city)
        if !street.isEmpty, street.rangeOfCharacter(from: .letters) != nil {
            made.addresses = [nice(street) + (city.isEmpty || city.uppercased().contains("COUNTY") ? "" : ", " + nice(city))]
        }
        // Size from the county's own record, when it has one; the total first, never a crop or use breakdown.
        let sizeKeys = ["TotalAcres", "ACRES_US", "ACRES", "Acres", "acres", "GISAcres", "GIS_ACRES", "ASSR_ACRES", "CALC_ACRES", "DEEDACRES", "CALCACREAGE"]
        for k in sizeKeys {
            if let n = (a[k] as? NSNumber)?.doubleValue, n > 0 {
                made.facts.append(.init(id: "Acres", value: String(format: n < 10 ? "%.2f" : "%.1f", n)))
                break
            }
        }
        if area == "az_la_paz" {
            let extra = await laPaz(id: id, at: spot)
            if !extra.addresses.isEmpty { made.addresses = extra.addresses }
            if !extra.facts.isEmpty { made.facts = extra.facts }
            made.link = extra.link
            return made
        }
        // A link to the county's own record, which some states carry on every parcel (Montana, Ohio).
        for k in ["PropertyCardLink", "AUD_LINK", "URL", "LINK", "WEBLINK"] {
            if let s = a[k] as? String, s.lowercased().hasPrefix("http"), let url = URL(string: s.trimmingCharacters(in: .whitespaces)) { made.link = url; break }
        }
        return made
    }

    // La Paz County: street addresses from the county's address points, matched to parcels (the same files the
    // Campfire map uses), acres and zoning from the county's own services, and its map viewer opened on the lot.
    private static var laPazStep: Double?
    private static func laPaz(id: String, at spot: CLLocationCoordinate2D) async -> ParcelDetails {
        var made = ParcelDetails()
        // The state's copy prefixes the county's parcel number with "LPZ"; the county's own records do not.
        var number = id.filter { $0.isLetter || $0.isNumber }
        if number.uppercased().hasPrefix("LPZ") { number = String(number.dropFirst(3)) }
        let home = "https://experience.arcgis.com/experience/581c93d5bfba4514a3449a79d63b1ad7/"
        made.link = URL(string: home + "#data_s=where:d76d6862528741c6ad7d63cd4bc56807-19e47a37516-layer-208-19e46f4df39-layer-3:ParcelNumber%3D%27" + number + "%27&zoom_to_selection=true")
        if laPazStep == nil, let index = await get(URL(string: "https://qcampfire.com/parcels/index.json")) as? [String: Any] {
            laPazStep = index["step"] as? Double ?? 0.05
        }
        if let step = laPazStep {
            let cell = "\(Int((spot.latitude / step).rounded(.down)))_\(Int((spot.longitude / step).rounded(.down)))"
            if let rows = await get(URL(string: "https://qcampfire.com/parcels/" + cell + ".json")) as? [[Any]] {
                for row in rows where row.count > 2 {
                    if let pid = row[0] as? String, pid.filter({ $0.isLetter || $0.isNumber }) == number, let list = row[2] as? [String] {
                        made.addresses = list.map(nice)
                        break
                    }
                }
            }
        }
        made.facts = await laPazFacts(number)
        return made
    }

    private static func ask(_ layer: String, _ field: String, _ id: String, _ want: String) async -> [[String: Any]]? {
        var parts = URLComponents(string: "https://services6.arcgis.com/gIny5CoMAYD3k5X9/arcgis/rest/services/" + layer + "/query")
        parts?.queryItems = [URLQueryItem(name: "f", value: "json"), URLQueryItem(name: "where", value: field + "='" + id + "'"),
                             URLQueryItem(name: "outFields", value: want), URLQueryItem(name: "returnGeometry", value: "false")]
        guard let json = await get(parts?.url) as? [String: Any], let found = json["features"] as? [[String: Any]] else { return nil }
        return found.compactMap { $0["attributes"] as? [String: Any] }
    }

    private static func laPazFacts(_ id: String) async -> [ParcelDetails.Fact] {
        async let details = ask("Parcels_Joined_AssessorDetails/FeatureServer/0", "ParcelNumber", id, "acres,Legal_Class_Description")
        async let town = ask("LaPazData_gdb/FeatureServer/5", "name", id, "zoningcode,zonedefinations")
        async let county = ask("ParcelJoinZoning/FeatureServer/4", "ParcelNumber", id, "ZONE")
        let d = await details, t = await town, c = await county
        func clean(_ value: Any?) -> String { (value as? String ?? "").trimmingCharacters(in: .whitespaces) }
        var made: [ParcelDetails.Fact] = []
        if let acres = d?.first?["acres"] as? Double, acres > 0 { made.append(.init(id: "Acres", value: String(format: acres < 10 ? "%.2f" : "%.1f", acres))) }
        let code = clean(t?.first?["zoningcode"]), name = clean(t?.first?["zonedefinations"]), far = clean(c?.first?["ZONE"])
        if !code.isEmpty {
            made.append(.init(id: "Zoning", value: name.isEmpty || name == code ? code : name + " (" + code + ")"))
        } else if far.range(of: "^[A-Za-z0-9][A-Za-z0-9 /&|-]*$", options: .regularExpression) != nil {
            made.append(.init(id: "Zoning", value: far))
        }
        var types: [String] = []
        for row in d ?? [] {
            let text = clean(row["Legal_Class_Description"])
            var kind: String?
            if text.contains("RESIDEN") { kind = "Residential" }
            else if text.contains("VACANT") { kind = "Vacant, farm or nonprofit" }
            else if text.contains("COMMERCIAL") || text.contains("MANUFACT") { kind = "Commercial or industrial" }
            else if text.contains("RAILROAD") { kind = "Railroad" }
            else if ["GAS", "WATER", "PIPE", "TELECOM"].contains(where: { text.contains($0) }) { kind = "Utility" }
            if let kind, !types.contains(kind) { types.append(kind) }
        }
        if !types.isEmpty { made.append(.init(id: "Land type", value: types.joined(separator: "; "))) }
        return made
    }
}
