# Havasu Campfire: what differs from the Quartzsite app. File -> list of (old, new) or (old, new, how many times).
PALM = '''    static func saguaro(_ ctx: GraphicsContext, _ base: CGPoint, _ tall: Double, _ color: Color) {
        // Havasu has palms along the channel, not saguaros.
        let top = CGPoint(x: base.x + tall * 0.06, y: base.y - tall)
        var trunk = Path()
        trunk.move(to: base); trunk.addQuadCurve(to: top, control: CGPoint(x: base.x - tall * 0.05, y: base.y - tall * 0.5))
        ctx.stroke(trunk, with: .color(color), style: StrokeStyle(lineWidth: max(3, tall * 0.09), lineCap: .round))
        var fronds = Path()
        for j in 0..<7 {
            let an = Double.pi * (1.05 + Double(j) * 0.15), l = tall * 0.42
            fronds.move(to: top)
            fronds.addQuadCurve(to: CGPoint(x: top.x + cos(an) * l, y: top.y + sin(an) * l * 0.25 + l * 0.3), control: CGPoint(x: top.x + cos(an) * l * 0.6, y: top.y + sin(an) * l * 0.9))
        }
        ctx.stroke(fronds, with: .color(color), style: StrokeStyle(lineWidth: max(2, tall * 0.06), lineCap: .round))
    }
}
'''
SAGUARO = '''    static func saguaro(_ ctx: GraphicsContext, _ base: CGPoint, _ tall: Double, _ color: Color) {
        var p = Path()
        p.move(to: base); p.addLine(to: CGPoint(x: base.x, y: base.y - tall))
        p.move(to: CGPoint(x: base.x, y: base.y - tall * 0.45)); p.addLine(to: CGPoint(x: base.x - tall * 0.22, y: base.y - tall * 0.45))
        p.addLine(to: CGPoint(x: base.x - tall * 0.22, y: base.y - tall * 0.72))
        p.move(to: CGPoint(x: base.x, y: base.y - tall * 0.60)); p.addLine(to: CGPoint(x: base.x + tall * 0.22, y: base.y - tall * 0.60))
        p.addLine(to: CGPoint(x: base.x + tall * 0.22, y: base.y - tall * 0.85))
        ctx.stroke(p, with: .color(color), style: StrokeStyle(lineWidth: max(4, tall * 0.16), lineCap: .round, lineJoin: .round))
    }
}
'''
RV = '''        // The RV.
        let rv = CGRect(x: w * 0.52, y: h * 0.66, width: 62, height: 24)
        ctx.fill(Path(roundedRect: rv, cornerRadius: 5), with: .color(dark))
        ctx.fill(Path(roundedRect: CGRect(x: rv.minX + 8, y: rv.minY + 5, width: 14, height: 8), cornerRadius: 2), with: .color(Color(red: 1, green: 0.85, blue: 0.5)))
        ctx.fill(Path(roundedRect: CGRect(x: rv.minX + 28, y: rv.minY + 5, width: 14, height: 8), cornerRadius: 2), with: .color(Color(red: 1, green: 0.85, blue: 0.5).opacity(0.7)))
        for dx in [14.0, 48.0] {
            ctx.fill(Path(ellipseIn: CGRect(x: rv.minX + dx - 5, y: rv.maxY - 4, width: 10, height: 10)), with: .color(dark))
        }
'''
BOAT = '''        // The lake, with a sailboat on it.
        ctx.fill(Path(CGRect(x: 0, y: h * 0.72, width: w, height: h * 0.09)), with: .color(Color(red: 0.23, green: 0.45, blue: 0.66)))
        let boat = CGPoint(x: w * 0.62, y: h * 0.755)
        var hull = Path()
        hull.move(to: CGPoint(x: boat.x - 16, y: boat.y)); hull.addLine(to: CGPoint(x: boat.x + 16, y: boat.y))
        hull.addLine(to: CGPoint(x: boat.x + 11, y: boat.y + 6)); hull.addLine(to: CGPoint(x: boat.x - 11, y: boat.y + 6)); hull.closeSubpath()
        ctx.fill(hull, with: .color(Color(red: 0.96, green: 0.95, blue: 0.92)))
        ctx.fill(triangle(CGPoint(x: boat.x + 1, y: boat.y - 26), CGPoint(x: boat.x + 14, y: boat.y - 2), CGPoint(x: boat.x + 1, y: boat.y - 2)), with: .color(.white))
        ctx.fill(triangle(CGPoint(x: boat.x - 1, y: boat.y - 20), CGPoint(x: boat.x - 11, y: boat.y - 2), CGPoint(x: boat.x - 1, y: boat.y - 2)), with: .color(Color(red: 0.95, green: 0.79, blue: 0.30)))
'''
ROWS_OLD = '''        ("Cost", "Free", "$40 for 14 days, or $180 for the season"),
        ("How long", "14 days in any 28", "All season, Sept 15 to April 15"),
        ("Dump station", "No", "Yes, at La Posa South"),
        ("Water fill", "No", "Yes"),
        ("Trash", "No, carry it out", "Yes, dumpsters"),
        ("Restrooms", "No", "Yes"),
        ("Checking in", "A free date card from the camp host", "Buy the permit at the entrance. After hours, find a spot and register in the morning"),
        ("Where", "Plomosa Road, Hi Jolly, Dome Rock, Scaddan Wash, Road Runner", "La Posa North, South, West and Tyson Wash")]'''
ROWS_NEW = '''        ("Cost", "Free", "A nightly fee. Dump only: $15"),
        ("How long", "14 days, then move on", "14 days at a stretch"),
        ("Dump station", "No", "Yes. No tote tanks"),
        ("Water fill", "No", "Yes"),
        ("Trash", "No, carry it out", "Yes"),
        ("Restrooms", "No", "Yes, with showers"),
        ("Where", "Craggy Wash, Lone Tree, Havasu Heights, Havasu Road, Standard Wash, Scenic View", "699 London Bridge Rd, on the lake")]'''

SWAPS = {
    "project.yml": [
        ("CFBundleDisplayName: Campfire", "CFBundleDisplayName: Havasu"),
        ("PRODUCT_BUNDLE_IDENTIFIER: com.brianward.quartzsitecampfire", "PRODUCT_BUNDLE_IDENTIFIER: com.brianward.havasucampfire"),
        ('MARKETING_VERSION: "1.1"', 'MARKETING_VERSION: "1.0"'),
        ("        ITSAppUsesNonExemptEncryption: false\n", "        ITSAppUsesNonExemptEncryption: false\n        UIBackgroundModes:\n          - location\n"),
        ("when you tap Start in the Off-Road Tracker.", "when you tap Start in the Off-Road Tracker, including while the phone is locked."),
    ],
    "Sources/About.swift": [
        ("Quartzsite Campfire is a free guide, map, off-road tracker and question board for campers around Quartzsite, Arizona.",
         "Havasu Campfire is a free guide, map, off-road tracker and question board for winter visitors around Lake Havasu City, Arizona."),
    ],
    "Sources/Album.swift": [
        ('Text("Quartzsite Now")', 'Text("Havasu Now")'),
        ('"Caption: Sunset from Dome Rock"', '"Caption: Sunset over the bridge"'),
        ("taken around Quartzsite, please", "taken around Lake Havasu, please"),
    ],
    "Sources/App.swift": [
        ("static let primary = Color(red: 10 / 255, green: 111 / 255, blue: 105 / 255)", "static let primary = Color(red: 11 / 255, green: 106 / 255, blue: 134 / 255)"),
        ("static let accent = Color(red: 194 / 255, green: 67 / 255, blue: 26 / 255)", "static let accent = Color(red: 200 / 255, green: 72 / 255, blue: 28 / 255)"),
        ("static let soft = Color(red: 222 / 255, green: 238 / 255, blue: 234 / 255)", "static let soft = Color(red: 220 / 255, green: 236 / 255, blue: 241 / 255)"),
        ("static let page = Color(red: 236 / 255, green: 232 / 255, blue: 225 / 255)", "static let page = Color(red: 233 / 255, green: 236 / 255, blue: 236 / 255)"),
    ],
    "Sources/Compare.swift": [
        (ROWS_OLD, ROWS_NEW),
        ('Text("Both are on BLM land, the public land run by the Bureau of Land Management. The difference is what you get.")',
         'Text("Free camping here is on BLM land, the public land run by the Bureau of Land Management. There is no long-term permit area with water and a dump station, so the state park is the place with services. The Steps is Arizona State Trust Land, where you need a state recreational permit.")'),
        ('side("La Posa permit area", row.2, Theme.primary)', 'side("Lake Havasu State Park", row.2, Theme.primary)'),
        ("Text(\"Prices and rules are the BLM's and can change. Away from these areas, most BLM land also allows free camping for 14 days unless it is posted closed.\")",
         'Text("Prices and rules belong to the BLM and Arizona State Parks and can change. BLM Lake Havasu Field Office: (928) 505-1200.")'),
        ('.navigationTitle("Free camping or the permit area?")', '.navigationTitle("Free camping or the state park?")'),
        ("https://qcampfire.com/terms", "https://havasucampfire.com/terms"),
    ],
    "Sources/ForSale.swift": [
        ('DesertBanner(title: "Quartzsite Campfire", subtitle: "Buy, sell and trade around Quartzsite", scene: "market")',
         'DesertBanner(title: "Havasu Campfire", subtitle: "Buy, sell and trade around Havasu", scene: "market")'),
    ],
    "Sources/GPS.swift": [(", near Quartzsite, Arizona.", ", near Lake Havasu City, Arizona.")],
    "Sources/Guide.swift": [
        ('''        Category(id: "start", name: "Start here"), Category(id: "areamap", name: "Map"), Category(id: "camping", name: "Camping"), Category(id: "wash", name: "Washes"),
        Category(id: "services", name: "Services"), Category(id: "rocks", name: "Rockhounding"),
        Category(id: "mines", name: "Gold and ghost camps"), Category(id: "trips", name: "Trips and trails"), Category(id: "photos", name: "Quartzsite Now"), Category(id: "nature", name: "Plants and animals"), Category(id: "nomad", name: "Nomads and skoolies"), Category(id: "town", name: "Town")''',
         '''        Category(id: "start", name: "Start here"), Category(id: "camping", name: "Parks and camping"), Category(id: "trips", name: "Day trips"),
        Category(id: "services", name: "Services"), Category(id: "town", name: "Things to do in town"), Category(id: "rocks", name: "Rockhounding"),
        Category(id: "mines", name: "Mines and ghost towns"), Category(id: "wash", name: "Washes"), Category(id: "photos", name: "Havasu Now")'''),
        ('DesertBanner(title: "Quartzsite Guide", subtitle: "Camping, services, rocks and day trips")', 'DesertBanner(title: "Havasu Guide", subtitle: "Camping, parks, services and day trips")'),
        ('DesertBanner(title: "Show season", subtitle: "Gem, rock and RV shows all winter", scene: "bigtop")', 'DesertBanner(title: "Show season", subtitle: "Balloons, boats and fireworks all winter", scene: "bigtop")'),
    ],
    "Sources/Land.swift": [
        ('name: "La Posa long-term area (permit)"', 'name: "Permit and paid areas"'),
        ('name: "Quartzsite town limits"', 'name: "Lake Havasu City limits"'),
        ('name: "Wildlife refuges (Kofa)"', 'name: "Wildlife refuges"'),
        ('"Yes. You are in the \\(named("ltva", "La Posa")) long-term area, on BLM land. A permit is needed to camp here."', '"Yes. You are in the \\(named("ltva", "permit")) area. A permit or fee is needed to camp here."'),
        ("You are inside Quartzsite town limits.", "You are inside Lake Havasu City limits."),
        ("if y < 33.2 || y > 34.25 || x < -114.75 || x > -113.85 {", "if y < 34.0 || y > 34.95 || x < -114.75 || x > -113.9 {"),
    ],
    "Sources/Places.swift": [
        ("center: CLLocationCoordinate2D(latitude: 33.655, longitude: -114.215),", "center: CLLocationCoordinate2D(latitude: 34.48, longitude: -114.30),"),
        ("span: MKCoordinateSpan(latitudeDelta: 0.28, longitudeDelta: 0.28))", "span: MKCoordinateSpan(latitudeDelta: 0.45, longitudeDelta: 0.45))"),
    ],
    "Sources/PostAd.swift": [("https://qcampfire.com/terms", "https://havasucampfire.com/terms")],
    "Sources/Questions.swift": [('"about", "quartzsite", "good"', '"about", "quartzsite", "havasu", "good"')],
    "Sources/Scenery.swift": [(SAGUARO, PALM), (RV, BOAT)],
    "Sources/OfflineMap.swift": [
        ("static let centre = (lat: 33.66, lon: -114.23)", "static let centre = (lat: 34.48, lon: -114.32)"),
    ],
    "Sources/Site.swift": [
        ("static let fullTracking = false", "static let fullTracking = true"),
        ('static let base = URL(string: "https://qcampfire.com")!', 'static let base = URL(string: "https://havasucampfire.com")!'),
        ('Category(id: "rocks", name: "Rocks and gems")', 'Category(id: "boat", name: "Boats and water toys")'),
        ('''        "plomosa": "Plomosa Road", "hijolly": "Hi Jolly", "domerock": "Dome Rock", "scaddan": "Scaddan Wash",
        "lpnorth": "La Posa North", "lpwest": "La Posa West", "lptyson": "La Posa Tyson Wash", "lpsouth": "La Posa South",
        "roadrunner": "Road Runner", "town": "In town", "other": "Somewhere else"''',
         '''        "heights": "Havasu Heights", "lonetree": "Lone Tree", "craggy": "Craggy Wash", "hroad": "Havasu Road",
        "standard": "Standard Wash", "scenic": "Scenic View", "steps": "The Steps", "statepark": "Lake Havasu State Park",
        "cattail": "Cattail Cove State Park", "town": "In town", "other": "Somewhere else"'''),
    ],
}
