import SwiftUI
import CoreLocation

// One app, three desert towns. Everything that differs between them lives here; the screens read Region.current.
struct Region: Identifiable {
    let id: String
    let name: String             // on the switcher
    let around: String           // "taken around ..."
    let city: String             // "near ..."
    let base: URL                // that town's own website and database
    let primary: Color, accent: Color, soft: Color, page: Color
    let centre: CLLocationCoordinate2D
    let span: Double
    let box: (south: Double, north: Double, west: Double, east: Double)    // outside this, "Am I on BLM land?" says it has no map
    let sections: [Category]
    let areas: [String: String]
    let photosName: String
    let captionHint: String
    let guideTitle: String, guideSubtitle: String, showsSubtitle: String
    let ltvaLayer: String, townLayer: String, refugeLayer: String
    let ltvaAnswer: String, townAnswer: String
    let compareRows: [(String, String, String)]
    let compareIntro: String, compareSide: String, compareNote: String, compareTitle: String
    let about: String
    let palms: Bool              // palms in the pictures, not saguaros
    let lake: Bool               // a lake and a sailboat, not an RV

    // The app is Quartzsite Campfire: one town. The other towns stay on their own websites (linked from About),
    // and their settings stay here so they can be switched back on.
    static let oneTown = true
    static var current: Region {
        if oneTown { return all[0] }
        let id = UserDefaults.standard.string(forKey: "region") ?? "quartzsite"
        return all.first { $0.id == id } ?? all[0]
    }

    // The copy of a file kept for this town, on the phone or packed in the app.
    func file(_ name: String) -> String { id == "quartzsite" ? name : name + "-" + id }

    static let all: [Region] = [
        Region(id: "quartzsite", name: "Quartzsite", around: "Quartzsite", city: "Quartzsite, Arizona", base: URL(string: "https://qcampfire.com")!,
               primary: Color(red: 10 / 255, green: 111 / 255, blue: 105 / 255), accent: Color(red: 194 / 255, green: 67 / 255, blue: 26 / 255),
               soft: Color(red: 222 / 255, green: 238 / 255, blue: 234 / 255), page: Color(red: 236 / 255, green: 232 / 255, blue: 225 / 255),
               centre: CLLocationCoordinate2D(latitude: 33.655, longitude: -114.215), span: 0.28, box: (33.2, 34.25, -114.75, -113.85),
               sections: [
                Category(id: "start", name: "Start here"), Category(id: "services", name: "Services"), Category(id: "areamap", name: "Map"), Category(id: "camping", name: "Camping"), Category(id: "wash", name: "Washes"),
                Category(id: "rocks", name: "Rockhounding"),
                Category(id: "mines", name: "Mines and ghost towns"), Category(id: "photos", name: "Quartzsite Now"), Category(id: "nature", name: "Plants and animals"), Category(id: "nomad", name: "Nomads and skoolies"), Category(id: "town", name: "Around town"), Category(id: "canada", name: "Canadian visitors")],
               areas: ["plomosa": "Plomosa Road", "hijolly": "Hi Jolly", "domerock": "Dome Rock", "scaddan": "Scaddan Wash",
                       "lpnorth": "La Posa North", "lpwest": "La Posa West", "lptyson": "La Posa Tyson Wash", "lpsouth": "La Posa South",
                       "roadrunner": "Road Runner", "town": "In town", "other": "Somewhere else"],
               photosName: "Quartzsite Now", captionHint: "Caption: Sunset from Dome Rock",
               guideTitle: "Quartzsite Guide", guideSubtitle: "Camping, services, rocks and more", showsSubtitle: "Gem, rock and RV shows all winter",
               ltvaLayer: "La Posa long-term area (permit)", townLayer: "Quartzsite town limits", refugeLayer: "Wildlife refuges (Kofa)",
               ltvaAnswer: "long-term area, on BLM land. A permit is needed to camp here.", townAnswer: "You are inside Quartzsite town limits.",
               compareRows: [
        ("Cost", "Free", "$40 for 14 days, or $180 for the season"),
        ("How long", "14 days in any 28", "All season, Sept 15 to April 15"),
        ("Dump station", "No", "Yes, at La Posa South"),
        ("Water fill", "No", "Yes"),
        ("Trash", "No, carry it out", "Yes, dumpsters"),
        ("Restrooms", "No", "Yes"),
        ("Checking in", "A free date card from the camp host", "Buy the permit at the entrance. After hours, find a spot and register in the morning"),
        ("Where", "Plomosa Road, Hi Jolly, Dome Rock, Scaddan Wash, Road Runner", "La Posa North, South, West and Tyson Wash")],
               compareIntro: "Both are on BLM land, the public land run by the Bureau of Land Management. The difference is what you get.", compareSide: "La Posa permit area", compareNote: "Prices and rules are the BLM's and can change. Away from these areas, most BLM land also allows free camping for 14 days unless it is posted closed.", compareTitle: "Free camping or the permit area?",
               about: "Quartzsite Campfire is a free guide, map, off-road tracker and question board for campers around Quartzsite, Arizona. It is run by one person.", palms: false, lake: false),
        Region(id: "yuma", name: "Yuma", around: "Yuma", city: "Yuma, Arizona", base: URL(string: "https://foothillscampfire.com")!,
               primary: Color(red: 20 / 255, green: 108 / 255, blue: 78 / 255), accent: Color(red: 200 / 255, green: 88 / 255, blue: 30 / 255),
               soft: Color(red: 224 / 255, green: 238 / 255, blue: 226 / 255), page: Color(red: 236 / 255, green: 233 / 255, blue: 224 / 255),
               centre: CLLocationCoordinate2D(latitude: 32.72, longitude: -114.55), span: 0.6, box: (32.3, 33.5, -115.3, -113.8),
               sections: [
                Category(id: "start", name: "Start here"), Category(id: "services", name: "Services"), Category(id: "camping", name: "Camping"),
                Category(id: "town", name: "Around town"), Category(id: "canada", name: "Canadian visitors"), Category(id: "trips", name: "Day trips"), Category(id: "casinos", name: "Casinos"),
                Category(id: "rocks", name: "Rockhounding"), Category(id: "mines", name: "Mines and ghost towns"), Category(id: "wash", name: "Washes"),
                Category(id: "photos", name: "Yuma Now")],
               areas: ["imperial": "Imperial Dam LTVA", "pilot": "Pilot Knob LTVA", "mittry": "Mittry Lake", "vfw": "VFW lot, Hwy 95",
                       "ogilby": "Ogilby Road", "kofa": "Kofa and Palm Canyon", "town": "In town", "other": "Somewhere else"],
               photosName: "Yuma Now", captionHint: "Caption: Sunset at Mittry Lake",
               guideTitle: "Yuma Guide", guideSubtitle: "Camping, services, the Foothills and day trips", showsSubtitle: "Markets, festivals and fairs all winter",
               ltvaLayer: "Long-term areas (permit)", townLayer: "Yuma city limits", refugeLayer: "Wildlife refuges",
               ltvaAnswer: "long-term area, on BLM land. A permit is needed to camp here.", townAnswer: "You are inside Yuma city limits.",
               compareRows: [
                ("Cost", "Free", "$40 for 14 days, or $180 for the season"),
                ("How long", "14 days in any 28 at most areas", "All season, Sept 15 to April 15"),
                ("Dump station", "No", "Yes, at Imperial Dam"),
                ("Water fill", "No", "Yes, at Imperial Dam"),
                ("Trash", "No, carry it out", "Yes"),
                ("Restrooms", "No, at most areas", "Yes"),
                ("Where", "Mittry Lake, the VFW lot, Ogilby Road, Kofa", "Imperial Dam and Pilot Knob")],
               compareIntro: "Both are on BLM land, the public land run by the Bureau of Land Management. The difference is what you get: the long-term areas charge for a permit and have services, the free areas have none.",
               compareSide: "Imperial Dam permit area", compareNote: "Prices and rules are the BLM's and can change. Confirm them with the BLM Yuma Field Office before you set up.", compareTitle: "Free camping or the permit area?",
               about: "Campfire is a free guide, map, off-road tracker and question board for winter visitors around Yuma, Arizona.", palms: true, lake: false),
        Region(id: "havasu", name: "Lake Havasu", around: "Lake Havasu", city: "Lake Havasu City, Arizona", base: URL(string: "https://havasucampfire.com")!,
               primary: Color(red: 11 / 255, green: 106 / 255, blue: 134 / 255), accent: Color(red: 200 / 255, green: 72 / 255, blue: 28 / 255),
               soft: Color(red: 220 / 255, green: 236 / 255, blue: 241 / 255), page: Color(red: 233 / 255, green: 236 / 255, blue: 236 / 255),
               centre: CLLocationCoordinate2D(latitude: 34.48, longitude: -114.30), span: 0.45, box: (34.0, 34.95, -114.75, -113.9),
               sections: [
                Category(id: "start", name: "Start here"), Category(id: "services", name: "Services"), Category(id: "camping", name: "Camping"), Category(id: "trips", name: "Day trips"),
                Category(id: "town", name: "Around town"), Category(id: "canada", name: "Canadian visitors"), Category(id: "rocks", name: "Rockhounding"),
                Category(id: "mines", name: "Mines and ghost towns"), Category(id: "wash", name: "Washes"), Category(id: "photos", name: "Havasu Now")],
               areas: ["heights": "Havasu Heights", "lonetree": "Lone Tree", "craggy": "Craggy Wash", "hroad": "Havasu Road",
                       "standard": "Standard Wash", "scenic": "Scenic View", "steps": "The Steps", "statepark": "Lake Havasu State Park",
                       "cattail": "Cattail Cove State Park", "town": "In town", "other": "Somewhere else"],
               photosName: "Havasu Now", captionHint: "Caption: Sunset over the bridge",
               guideTitle: "Havasu Guide", guideSubtitle: "Camping, parks, services and day trips", showsSubtitle: "Balloons, boats and fireworks all winter",
               ltvaLayer: "Permit and paid areas", townLayer: "Lake Havasu City limits", refugeLayer: "Wildlife refuges",
               ltvaAnswer: "area. A permit or fee is needed to camp here.", townAnswer: "You are inside Lake Havasu City limits.",
               compareRows: [
        ("Cost", "Free", "A nightly fee. Dump only: $15"),
        ("How long", "14 days, then move on", "14 days at a stretch"),
        ("Dump station", "No", "Yes. No tote tanks"),
        ("Water fill", "No", "Yes"),
        ("Trash", "No, carry it out", "Yes"),
        ("Restrooms", "No", "Yes, with showers"),
        ("Where", "Craggy Wash, Lone Tree, Havasu Heights, Havasu Road, Standard Wash, Scenic View", "699 London Bridge Rd, on the lake")],
               compareIntro: "Free camping here is on BLM land, the public land run by the Bureau of Land Management. There is no long-term permit area with water and a dump station, so the state park is the place with services. The Steps is Arizona State Trust Land, where you need a state recreational permit.", compareSide: "Lake Havasu State Park", compareNote: "Prices and rules belong to the BLM and Arizona State Parks and can change. BLM Lake Havasu Field Office: (928) 505-1200.", compareTitle: "Free camping or the state park?",
               about: "Havasu Campfire is a free guide, map, off-road tracker and question board for winter visitors around Lake Havasu City, Arizona.", palms: true, lake: true)
    ]
}
