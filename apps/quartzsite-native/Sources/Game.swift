import Foundation

// The rules: who you are, what you drive and ride, the calendar of winter events, the places, and the hold-to-pay ring.

enum Phase { case title, pick, play }
enum Life: Int { case nomad = 0, rver = 1 }
enum RigKind: Int { case tent = 0, minivan, van, skoolie, classB, classC, classA }
enum Area: Int { case ltva = 0, main, tyson, dome, skoolie, trail, scaddan, roadrunner, hijolly, plomosa, crystal, palms, desertbar, intaglios, tysonwash, dripping, castledome, hauser, midland, bouse, swansea, cibola, salome, poston, mulemtn, havasu, yuma, parkerdam, algodones, blythe, imperial, glamis, ironwood }

struct RigDef {
    let name: String
    let price: Int
    let len: Double
    let high: Double
    let speed: Double
    let perMile: Double
}
/// Indexed by RigKind.rawValue. Sizes are game pixels at about 3.5 to the foot. perMile is gas money.
let RIGS: [RigDef] = [
    RigDef(name: "Tent", price: 0, len: 26, high: 14, speed: 0, perMile: 0),
    RigDef(name: "Minivan", price: 400, len: 59, high: 20, speed: 150, perMile: 0.18),
    RigDef(name: "Full-size van", price: 900, len: 63, high: 24, speed: 140, perMile: 0.27),
    RigDef(name: "Used skoolie", price: 1800, len: 96, high: 41, speed: 115, perMile: 0.5),
    RigDef(name: "Class B", price: 2400, len: 70, high: 35, speed: 140, perMile: 0.24),
    RigDef(name: "Class C", price: 3600, len: 87, high: 41, speed: 125, perMile: 0.4),
    RigDef(name: "Class A", price: 6500, len: 118, high: 47, speed: 115, perMile: 0.57)
]
/// What each kind of camper can trade up to, in order.
let LADDER: [[RigKind]] = [
    [.tent, .minivan, .van, .skoolie],
    [.tent, .minivan, .van, .classB, .classC, .classA]
]
let START_RIGS: [RigKind] = [.tent, .minivan, .van]
let START_CASH: [Double] = [300, 150, 40]

/// Things to get around on. range is how far it will take you in miles (0 means anywhere).
struct ToyDef {
    let name: String
    let price: Int
    let speed: Double
    let len: Double
    let perMile: Double
    let range: Double
}
let TOYS: [ToyDef] = [
    ToyDef(name: "Bicycle", price: 60, speed: 115, len: 20, perMile: 0, range: 6),
    ToyDef(name: "E-bike", price: 350, speed: 140, len: 21, perMile: 0, range: 15),
    ToyDef(name: "Dirt bike", price: 800, speed: 150, len: 25, perMile: 0.07, range: 0),
    ToyDef(name: "Quad", price: 1200, speed: 135, len: 27, perMile: 0.15, range: 0),
    ToyDef(name: "Used car", price: 1800, speed: 160, len: 46, perMile: 0.15, range: 0),
    ToyDef(name: "Side-by-side", price: 2400, speed: 150, len: 38, perMile: 0.2, range: 0),
    ToyDef(name: "Supercharged side-by-side", price: 5500, speed: 215, len: 48, perMile: 0.3, range: 0)
]

/// Businesses you can license at Town Hall, each needing more money up front. They pay every morning.
struct BizDef {
    let name: String
    let cost: Int
    let pay: Int
}
let BIZ: [BizDef] = [
    BizDef(name: "Firewood delivery", cost: 250, pay: 14),
    BizDef(name: "Jewelry booth", cost: 600, pay: 30),
    BizDef(name: "Solar installs", cost: 1500, pay: 70),
    BizDef(name: "Mobile RV repair", cost: 3500, pay: 150)
]

/// Rig gear any camper can add. It moves over to your next rig when you trade up.
let UPGRADES: [(String, Int)] = [("Lithium battery bank", 300), ("Awning", 180), ("Roof rack", 220), ("Starlink dish", 500), ("Composting toilet", 900), ("Catalytic heater", 260), ("Bigger fresh water tank", 650)]
let UP_LITHIUM = 0, UP_AWNING = 1, UP_RACK = 2, UP_STARLINK = 3, UP_COMPOST = 4, UP_CATALYTIC = 5, UP_BIGTANK = 6
let TOOL_UPS = [UP_LITHIUM, UP_AWNING, UP_RACK, UP_CATALYTIC, UP_BIGTANK, UP_COMPOST]

/// The 2027 winter season, from the Quartzsite Campfire guide. Day 1 is Monday, December 28, 2026.
struct EventDef {
    let name: String
    let when: String
    let start: Int
    let end: Int
    let area: Area
}
let EVENTS: [EventDef] = [
    EventDef(name: "Tyson Wells Rock & Gem Show", when: "Jan 1–10", start: 5, end: 14, area: .tyson),
    EventDef(name: "Rubber Tramp Rendezvous", when: "Jan 9–14", start: 13, end: 18, area: .main),
    EventDef(name: "Sports, Vacation & RV Show", when: "Jan 15–23", start: 19, end: 27, area: .tyson),
    EventDef(name: "Tyson Wells Sell-A-Rama", when: "Jan 15–24", start: 19, end: 28, area: .tyson),
    EventDef(name: "Skooliepalooza", when: "Jan 16–26", start: 20, end: 30, area: .skoolie),
    EventDef(name: "Tyson Wells Arts & Craft Fair", when: "Jan 29 – Feb 7", start: 33, end: 42, area: .tyson),
    EventDef(name: "Prospectors Panorama", when: "Jan 1 – Feb 28", start: 5, end: 63, area: .tyson),
    EventDef(name: "Hi Jolly Parade", when: "Sat Jan 9", start: 13, end: 13, area: .main),
    EventDef(name: "Quartzfest", when: "Jan 17–23", start: 21, end: 27, area: .roadrunner),
    EventDef(name: "Buck Connors Western Days", when: "Mar 19–20", start: 82, end: 83, area: .main),
    EventDef(name: "Camelpalooza", when: "Jan 9–14", start: 13, end: 18, area: .main),
    EventDef(name: "Lake Havasu Winterfest", when: "Feb 6–7", start: 41, end: 42, area: .havasu),
    EventDef(name: "Truck Camper Rally", when: "Feb 10–14 (projected)", start: 45, end: 49, area: .roadrunner),
    EventDef(name: "Quartzsite Off-Road Rendezvous", when: "Feb 13–14 (projected)", start: 48, end: 49, area: .main),
    EventDef(name: "Midnight at the Oasis", when: "Mar 5–7", start: 68, end: 70, area: .yuma)
]
let EV_GEM = 0, EV_RTR = 1, EV_RV = 2, EV_SELL = 3, EV_SKOOL = 4, EV_CRAFT = 5, EV_PAN = 6, EV_PARADE = 7, EV_QFEST = 8, EV_WESTERN = 9, EV_CAMEL = 10, EV_WINTER = 11, EV_TCR = 12, EV_ORR = 13, EV_OASIS = 14
/// April 15: the end of the LTVA season. Snowbirds head north the next morning.
let SEASON_END = 109
let START_WEEKDAY = 1   // Monday

enum SpotKind { case camelkiss, pool, solar, beerbelly, carls, terribles, camp, bench, fire, wash, host, station, outhouse, board, grocery, gemworld, landmark, park, hall, yacht, lot, rides, tools, panorama, vendors, office, booth, bigtent, mine, detect, rockhound, river, skoolie, circle, cabin, parade, rvpark, house, computer, radio, cleanup, camel, dogpark, stray, pizza, post, laundry, shop, tour, hike, bar, watch, village, labyrinth, magic }
struct Spot {
    let kind: SpotKind
    let x: Double
    let name: String
    var arg = 0
}
struct AreaDef {
    let name: String
    let sub: String
    let w: Double
    let arrive: Double
    let lat: Double
    let lon: Double
    let spots: [Spot]
}

/// Seven places around Quartzsite. You get between them from the map: drive, ride, or take the Camel Express.
let AREAS: [AreaDef] = [
    AreaDef(name: "La Posa South", sub: "LTVA 2.5 miles south of town · water and the dump station", w: 3040, arrive: 1130, lat: 33.6255, lon: -114.216, spots: [
        Spot(kind: .labyrinth, x: 2640, name: "ROCK LABYRINTH"),
        Spot(kind: .magic, x: 2900, name: "MAGIC CIRCLE"),
        Spot(kind: .host, x: 112, name: "LTVA CONTACT STATION", arg: 1),
        Spot(kind: .host, x: 190, name: "SEASON PERMIT", arg: 2),
        Spot(kind: .board, x: 260, name: "BULLETIN BOARD"),
        Spot(kind: .host, x: 500, name: "CAMP HOST"),
        Spot(kind: .station, x: 760, name: "DUMP & WATER"),
        Spot(kind: .outhouse, x: 980, name: "OUTHOUSE"),
        Spot(kind: .camp, x: 1260, name: "YOUR CAMP"),
        Spot(kind: .bench, x: 1400, name: "JEWELRY BENCH"),
        Spot(kind: .fire, x: 1710, name: "NEIGHBORS' FIRE"),
        Spot(kind: .wash, x: 2150, name: "DRY WASH")
    ]),
    AreaDef(name: "Main Street", sub: "Quartzsite, in season · west to east along Main", w: 7680, arrive: 180, lat: 33.667, lon: -114.214, spots: [
        Spot(kind: .gemworld, x: 960, name: "GEM WORLD"),
        Spot(kind: .shop, x: 1135, name: "DESERT GARDENS", arg: 14),
        Spot(kind: .shop, x: 585, name: "QUARTZSITE OUTPOST", arg: 6),
        Spot(kind: .shop, x: 715, name: "DANIEL'S JERKY", arg: 8),
        Spot(kind: .shop, x: 1290, name: "McSNOWBIRD'S", arg: 10),
        Spot(kind: .shop, x: 2030, name: "DOLLAR CORPORAL", arg: 11),
        Spot(kind: .landmark, x: 3300, name: "QUARTZSITE MUSEUM", arg: 15),
        Spot(kind: .shop, x: 3440, name: "CAMEL CAMP COFFEEHOUSE", arg: 9),
        Spot(kind: .shop, x: 1528, name: "CO-PILOT TRAVEL CENTER", arg: 7),
        Spot(kind: .landmark, x: 1790, name: "HI JOLLY MONUMENT", arg: 0),
        Spot(kind: .lot, x: 1910, name: "USED RIGS"),
        Spot(kind: .shop, x: 2200, name: "BIG MARKET", arg: 0),
        Spot(kind: .rides, x: 2500, name: "RIDES FOR SALE"),
        Spot(kind: .shop, x: 2620, name: "Q VIEW RV PARK", arg: 1),
        Spot(kind: .camel, x: 2740, name: "CAMEL SCULPTURE", arg: 1),
        Spot(kind: .rvpark, x: 2910, name: "HOLIDAY PALMS RV PARK"),
        Spot(kind: .yacht, x: 1670, name: "QUARTZSITE YACHT CLUB"),
        Spot(kind: .pizza, x: 3150, name: "SILLY AL'S PIZZA"),
        Spot(kind: .post, x: 3570, name: "POST OFFICE"),
        Spot(kind: .shop, x: 3710, name: "HAPPY VALLEY PHARMACY", arg: 2),
        Spot(kind: .camel, x: 3850, name: "THE RED GHOST", arg: 0),
        Spot(kind: .parade, x: 4010, name: "PARADE ROUTE"),
        Spot(kind: .shop, x: 4160, name: "AUTO PARTS", arg: 3),
        Spot(kind: .grocery, x: 4300, name: "ROADRUNNER MARKET"),
        Spot(kind: .laundry, x: 4470, name: "MAIN STREET LAUNDROMAT"),
        Spot(kind: .computer, x: 4620, name: "THE COMPUTER CORNER"),
        Spot(kind: .board, x: 4760, name: "COMMUNITY BOARD"),
        Spot(kind: .shop, x: 5530, name: "ECHATE", arg: 12),
        Spot(kind: .shop, x: 5820, name: "FAMILY DOLLAR-ISH", arg: 13),
        Spot(kind: .hall, x: 4900, name: "TOWN HALL"),
        Spot(kind: .landmark, x: 5050, name: "CELIA'S RAINBOW GARDENS", arg: 4),
        Spot(kind: .park, x: 5210, name: "TOWN PARK"),
        Spot(kind: .dogpark, x: 5380, name: "QUARTZSITE DOG PARK"),
        Spot(kind: .shop, x: 5680, name: "COYOTE FRESH FOODS", arg: 4),
        Spot(kind: .shop, x: 5960, name: "PATTIE'S RV PARK & PROPANE", arg: 5),
        Spot(kind: .landmark, x: 6110, name: "READER'S OASIS", arg: 1),
        Spot(kind: .house, x: 6300, name: "HOUSE FOR SALE"),
        Spot(kind: .camel, x: 6470, name: "CAMEL SCULPTURE", arg: 2),
        Spot(kind: .camel, x: 6600, name: "CAMEL SCULPTURE", arg: 3),
        Spot(kind: .terribles, x: 360, name: "HORRIBLE'S"),
        Spot(kind: .carls, x: 120, name: "CARL'S SR."),
        Spot(kind: .solar, x: 2370, name: "SOLAR BILL"),
        Spot(kind: .camelkiss, x: 7040, name: "CAMELPALOOZA")
    ]),
    AreaDef(name: "Tyson Wells", sub: "The show grounds on Kuehn Street", w: 3600, arrive: 160, lat: 33.6625, lon: -114.2215, spots: [
        Spot(kind: .tools, x: 380, name: "K&B TOOLS"),
        Spot(kind: .panorama, x: 700, name: "PROSPECTORS PANORAMA"),
        Spot(kind: .vendors, x: 1060, name: "SHOW VENDORS"),
        Spot(kind: .office, x: 1370, name: "SHOW OFFICE"),
        Spot(kind: .booth, x: 1580, name: "YOUR BOOTH", arg: 0),
        Spot(kind: .landmark, x: 1880, name: "TYSON'S WELL", arg: 2),
        Spot(kind: .camel, x: 2100, name: "CAMEL SCULPTURE", arg: 4),
        Spot(kind: .bigtent, x: 2400, name: "THE BIG TENT"),
        Spot(kind: .camel, x: 2760, name: "CAMEL SCULPTURE", arg: 5),
        Spot(kind: .pool, x: 3090, name: "RICE RANCH RV PARK"),
        Spot(kind: .beerbelly, x: 545, name: "BEER BELLY'S ADULT DAY CARE")
    ]),
    AreaDef(name: "Dome Rock", sub: "Free BLM camping west of town · 14-day limit", w: 4520, arrive: 2350, lat: 33.648, lon: -114.33, spots: [
        Spot(kind: .hike, x: 430, name: "DOME ROCK TRAIL", arg: 10),
        Spot(kind: .mine, x: 820, name: "GOLD EYE MINE"),
        Spot(kind: .landmark, x: 1040, name: "POTTY GARDEN", arg: 5),
        Spot(kind: .detect, x: 1220, name: "OLD PLACER DIGGINGS"),
        Spot(kind: .camp, x: 1620, name: "YOUR CAMP"),
        Spot(kind: .bench, x: 1760, name: "JEWELRY BENCH"),
        Spot(kind: .wash, x: 2080, name: "DRY WASH"),
        Spot(kind: .cleanup, x: 2380, name: "DESERT CLEANUP"),
        Spot(kind: .hike, x: 2670, name: "RIDGELINE JEEP TRAIL", arg: 11),
        Spot(kind: .mine, x: 2960, name: "NUGGET MINE", arg: 1),
        Spot(kind: .cabin, x: 3300, name: "STONE CABIN"),
        Spot(kind: .detect, x: 3600, name: "NUGGET WASH"),
        Spot(kind: .rockhound, x: 3900, name: "OLD TAILINGS"),
        Spot(kind: .cabin, x: 4230, name: "JOSEPH CONE'S CABINS", arg: 1)
    ]),
    AreaDef(name: "Ehrenberg", sub: "Public land 10 miles west, toward the river", w: 2200, arrive: 1960, lat: 33.625, lon: -114.39, spots: [
        Spot(kind: .river, x: 260, name: "THE RIVER"),
        Spot(kind: .skoolie, x: 660, name: "SKOOLIEPALOOZA"),
        Spot(kind: .booth, x: 960, name: "YOUR SPOT", arg: 1),
        Spot(kind: .circle, x: 1260, name: "THE CIRCLE"),
        Spot(kind: .tour, x: 1480, name: "OPEN HOUSE"),
        Spot(kind: .landmark, x: 1700, name: "PIONEER CEMETERY", arg: 3)
    ]),
    AreaDef(name: "Pipeline Trail", sub: "Rough desert two-track east of La Posa", w: 2800, arrive: 160, lat: 33.636, lon: -114.183, spots: [
        Spot(kind: .cabin, x: 1050, name: "MINER'S CABIN"),
        Spot(kind: .rockhound, x: 1920, name: "GRAVEL WASH")
    ]),
    AreaDef(name: "Scaddan Wash", sub: "Free 14-day BLM camping east of town", w: 2200, arrive: 300, lat: 33.6493, lon: -114.1512, spots: [
        Spot(kind: .camp, x: 640, name: "DISPERSED CAMP"),
        Spot(kind: .stray, x: 1300, name: "BY THE WASH"),
        Spot(kind: .fire, x: 1080, name: "NOMAD FIRE"),
        Spot(kind: .rockhound, x: 1520, name: "WASH AGATES"),
        Spot(kind: .wash, x: 1900, name: "MESQUITE WASH"),
        Spot(kind: .cleanup, x: 300, name: "DESERT CLEANUP")
    ]),
    AreaDef(name: "Road Runner", sub: "Free BLM camping 5 miles south · 14-day limit", w: 2300, arrive: 2050, lat: 33.5807, lon: -114.2181, spots: [
        Spot(kind: .wash, x: 400, name: "DRY WASH"),
        Spot(kind: .cleanup, x: 160, name: "DESERT CLEANUP"),
        Spot(kind: .radio, x: 900, name: "QUARTZFEST"),
        Spot(kind: .camp, x: 1450, name: "YOUR CAMP"),
        Spot(kind: .bench, x: 1590, name: "JEWELRY BENCH")
    ]),
    AreaDef(name: "Hi Jolly", sub: "Free BLM camping 3 miles north · 14-day limit", w: 2200, arrive: 160, lat: 33.7097, lon: -114.2168, spots: [
        Spot(kind: .wash, x: 520, name: "DRY WASH"),
        Spot(kind: .fire, x: 880, name: "NEIGHBORS' FIRE"),
        Spot(kind: .camp, x: 1280, name: "YOUR CAMP"),
        Spot(kind: .cleanup, x: 1760, name: "DESERT CLEANUP")
    ]),
    AreaDef(name: "Plomosa Road", sub: "BLM camping 6 miles north under the Plomosa Mountains · 14-day limit", w: 3400, arrive: 160, lat: 33.749, lon: -114.216, spots: [
        Spot(kind: .wash, x: 460, name: "DRY WASH"),
        Spot(kind: .fire, x: 900, name: "NOMAD FIRE"),
        Spot(kind: .camp, x: 1380, name: "YOUR CAMP"),
        Spot(kind: .detect, x: 1900, name: "OLD PLACER GROUND"),
        Spot(kind: .landmark, x: 2420, name: "AIRMAIL ARROW", arg: 16),
        Spot(kind: .landmark, x: 2980, name: "BOUSE FISHERMAN", arg: 17)
    ]),
    AreaDef(name: "Crystal Hill", sub: "Kofa refuge, 12 miles southeast · quartz crystals in the hillside", w: 2000, arrive: 160, lat: 33.526, lon: -114.118, spots: [
        Spot(kind: .rockhound, x: 860, name: "CRYSTAL HILL"),
        Spot(kind: .camp, x: 1480, name: "KOFA CAMP")
    ]),
    AreaDef(name: "Palm Canyon", sub: "Kofa refuge, 25 miles south · native palms up a side canyon", w: 1700, arrive: 160, lat: 33.36, lon: -114.106, spots: [
        Spot(kind: .hike, x: 980, name: "PALM CANYON TRAIL")
    ]),
    AreaDef(name: "The Desert Bar", sub: "Near Parker, 40 miles north · open winter weekends, noon to sunset", w: 1800, arrive: 160, lat: 34.202, lon: -114.149, spots: [
        Spot(kind: .bar, x: 980, name: "THE DESERT BAR")
    ]),
    AreaDef(name: "Blythe Intaglios", sub: "Across the river, north of Blythe, California · giant figures in the desert floor", w: 1800, arrive: 160, lat: 33.8, lon: -114.532, spots: [
        Spot(kind: .hike, x: 960, name: "THE INTAGLIOS", arg: 1),
        Spot(kind: .hike, x: 1160, name: "LOOSE CABLE", arg: 2)
    ]),
    AreaDef(name: "Tyson Wash", sub: "La Posa's southwest side · the LTVA contact station, petroglyphs and grinding holes", w: 2300, arrive: 220, lat: 33.6157, lon: -114.2377, spots: [
        Spot(kind: .host, x: 330, name: "TYSON WASH CONTACT STATION", arg: 1),
        Spot(kind: .host, x: 410, name: "SEASON PERMIT", arg: 2),
        Spot(kind: .outhouse, x: 640, name: "VAULT TOILET"),
        Spot(kind: .wash, x: 1080, name: "TYSON WASH"),
        Spot(kind: .landmark, x: 1560, name: "PETROGLYPHS", arg: 6),
        Spot(kind: .landmark, x: 1820, name: "GRINDING HOLES", arg: 9),
        Spot(kind: .rockhound, x: 2080, name: "GRAVEL BAR")
    ]),
    AreaDef(name: "Dripping Springs", sub: "Near Brenda, east of town · four-wheel drive only · petroglyphs and a spring in a cave", w: 2100, arrive: 180, lat: 33.6106, lon: -114.0784, spots: [
        Spot(kind: .cabin, x: 560, name: "STONE CABIN RUIN", arg: 2),
        Spot(kind: .landmark, x: 1020, name: "ARRASTRE", arg: 8),
        Spot(kind: .landmark, x: 1420, name: "PETROGLYPHS", arg: 7),
        Spot(kind: .landmark, x: 1800, name: "THE DRIPPING SPRING", arg: 10)
    ]),
    AreaDef(name: "Castle Dome", sub: "Ghost town museum below the Castle Dome Mountains, 70 miles south · open 10 to 5", w: 2300, arrive: 200, lat: 33.0459, lon: -114.178, spots: [
        Spot(kind: .landmark, x: 640, name: "CASTLE DOME CITY", arg: 11),
        Spot(kind: .landmark, x: 1180, name: "THE BARBERSHOP", arg: 12),
        Spot(kind: .landmark, x: 1760, name: "HULL MINE", arg: 13)
    ]),
    AreaDef(name: "Hauser Geode Beds", sub: "Black Hills, south of Blythe off Wiley Well Road · BLM, geode collecting allowed", w: 2200, arrive: 200, lat: 33.3761, lon: -114.9897, spots: [
        Spot(kind: .camp, x: 520, name: "PRIMITIVE CAMP"),
        Spot(kind: .rockhound, x: 1040, name: "THE GEODE BEDS"),
        Spot(kind: .rockhound, x: 1500, name: "POTATO PATCH"),
        Spot(kind: .landmark, x: 1880, name: "THE CFMS SIGN", arg: 14)
    ]),
    AreaDef(name: "Midland LTVA", sub: "Eight miles north of Blythe, California · open desert, no toilets, self-contained only", w: 2600, arrive: 200, lat: 33.7296, lon: -114.661, spots: [
        Spot(kind: .host, x: 300, name: "HOST TRAILER", arg: 3),
        Spot(kind: .host, x: 380, name: "SEASON PERMIT", arg: 2),
        Spot(kind: .camp, x: 980, name: "YOUR CAMP"),
        Spot(kind: .fire, x: 1500, name: "NEIGHBOR'S FIRE"),
        Spot(kind: .landmark, x: 2200, name: "OLD MIDLAND TOWNSITE", arg: 18)
    ]),
    AreaDef(name: "Bouse", sub: "Small town on Highway 72, 27 miles northeast · Monument Row and the old assay office", w: 2200, arrive: 200, lat: 33.9317, lon: -114.0036, spots: [
        Spot(kind: .landmark, x: 620, name: "MONUMENT ROW", arg: 19),
        Spot(kind: .landmark, x: 1240, name: "ASSAY OFFICE", arg: 20),
        Spot(kind: .detect, x: 1800, name: "OLD DIGGINGS")
    ]),
    AreaDef(name: "Swansea", sub: "Copper ghost town in the Buckskin Mountains, past Bouse on rough gravel · BLM camping in town", w: 2400, arrive: 200, lat: 34.1688, lon: -113.8505, spots: [
        Spot(kind: .camp, x: 420, name: "RAMADA CAMPSITE"),
        Spot(kind: .landmark, x: 1000, name: "SMELTER RUINS", arg: 21),
        Spot(kind: .fire, x: 1500, name: "CAMPERS' FIRE"),
        Spot(kind: .landmark, x: 1980, name: "SWANSEA CEMETERY", arg: 22)
    ]),
    AreaDef(name: "Cibola Refuge", sub: "Wildlife refuge on the Colorado River south of Blythe · sandhill cranes in winter", w: 2300, arrive: 200, lat: 33.305, lon: -114.675, spots: [
        Spot(kind: .landmark, x: 700, name: "FARM FIELDS", arg: 23),
        Spot(kind: .landmark, x: 1550, name: "NATURE TRAIL DECK", arg: 24)
    ]),
    AreaDef(name: "Salome and Hope", sub: "US 60 in McMullen Valley, 40 miles east · Dick Wick Hall country, and the sign past Hope", w: 2600, arrive: 200, lat: 33.752, lon: -113.66, spots: [
        Spot(kind: .landmark, x: 620, name: "BEYOND HOPE SIGN", arg: 25),
        Spot(kind: .landmark, x: 1600, name: "DICK WICK HALL", arg: 26),
        Spot(kind: .camp, x: 2200, name: "PULLOUT CAMP")
    ]),
    AreaDef(name: "Poston", sub: "Mohave Road on the Colorado River Indian Reservation, south of Parker · the Poston memorial", w: 1900, arrive: 200, lat: 33.987, lon: -114.401, spots: [
        Spot(kind: .landmark, x: 820, name: "POSTON MEMORIAL", arg: 27)
    ]),
    AreaDef(name: "Mule Mountain LTVA", sub: "Wiley's Well Road west of Blythe · Wiley's Well and Coon Hollow campgrounds, rockhound country", w: 2500, arrive: 200, lat: 33.4934, lon: -114.8891, spots: [
        Spot(kind: .host, x: 300, name: "HOST SITE", arg: 3),
        Spot(kind: .camp, x: 820, name: "WILEY'S WELL SITE"),
        Spot(kind: .outhouse, x: 1100, name: "VAULT TOILET"),
        Spot(kind: .wash, x: 1500, name: "SMOKE TREE WASH"),
        Spot(kind: .rockhound, x: 2050, name: "TOWARD THE GEODE BEDS")
    ]),
    AreaDef(name: "Lake Havasu City", sub: "Up AZ 95 past Parker, 80 miles north · the London Bridge and the lake", w: 2600, arrive: 200, lat: 34.4717, lon: -114.3473, spots: [
        Spot(kind: .landmark, x: 900, name: "LONDON BRIDGE", arg: 28),
        Spot(kind: .landmark, x: 1800, name: "THE CHANNEL WALK", arg: 29)
    ]),
    AreaDef(name: "Yuma", sub: "Down US 95 past the Kofa, 85 miles south · the old territorial prison on the river", w: 2400, arrive: 200, lat: 32.7275, lon: -114.6156, spots: [
        Spot(kind: .landmark, x: 800, name: "TERRITORIAL PRISON", arg: 30),
        Spot(kind: .landmark, x: 1700, name: "THE GUARD TOWER", arg: 31)
    ]),
    AreaDef(name: "Parker Dam", sub: "On the Colorado above Parker, 50 miles north · the deepest dam in the world", w: 2200, arrive: 200, lat: 34.296, lon: -114.1397, spots: [
        Spot(kind: .landmark, x: 900, name: "PARKER DAM", arg: 32),
        Spot(kind: .wash, x: 1700, name: "RIVER BANK")
    ]),
    AreaDef(name: "Los Algodones", sub: "Across the border at Andrade, west of Yuma · Molar City: dentists, pharmacies and a cash parking lot", w: 2300, arrive: 200, lat: 32.717, lon: -114.728, spots: [
        Spot(kind: .landmark, x: 420, name: "ANDRADE CROSSING", arg: 33),
        Spot(kind: .shop, x: 1200, name: "DENTIST ROW", arg: 15)
    ]),
    AreaDef(name: "Blythe", sub: "Across the river in California, 20 miles west · the Palo Verde Valley farm town", w: 2400, arrive: 200, lat: 33.6103, lon: -114.5964, spots: [
        Spot(kind: .shop, x: 800, name: "BLYTHE CACTUS FARM", arg: 16),
        Spot(kind: .wash, x: 1700, name: "COLORADO RIVER BANK")
    ]),
    AreaDef(name: "Imperial Dam LTVA", sub: "Off Senator Wash Road north of Yuma, on the California side · same LTVA permit as La Posa", w: 2600, arrive: 200, lat: 32.9013, lon: -114.4954, spots: [
        Spot(kind: .host, x: 300, name: "HOST SITE", arg: 3),
        Spot(kind: .camp, x: 900, name: "YOUR CAMP"),
        Spot(kind: .fire, x: 1400, name: "NEIGHBOR'S FIRE"),
        Spot(kind: .landmark, x: 2100, name: "SENATOR WASH RESERVOIR", arg: 34)
    ]),
    AreaDef(name: "Glamis Dunes", sub: "Highway 78 west of Palo Verde · the Imperial Sand Dunes, the biggest sandbox in California", w: 2600, arrive: 200, lat: 32.996, lon: -115.07, spots: [
        Spot(kind: .shop, x: 400, name: "GLAMIS BEACH STORE", arg: 17),
        Spot(kind: .camp, x: 1000, name: "DUNE CAMP"),
        Spot(kind: .landmark, x: 1800, name: "OLDSMOBILE HILL", arg: 35)
    ]),
    AreaDef(name: "Ironwood Street", sub: "A block north of Main · the QIA community center and the Roadrunners gem club", w: 2000, arrive: 200, lat: 33.668, lon: -114.212, spots: [
        Spot(kind: .shop, x: 600, name: "QIA COMMUNITY CENTER", arg: 18),
        Spot(kind: .shop, x: 1350, name: "ROADRUNNERS GEM CLUB", arg: 19)
    ])
]
/// The same desert, a thousand years ago: what's there to see in each place, area by area.
let PAST_SPOTS: [[Spot]] = [
    [Spot(kind: .watch, x: 900, name: "PRONGHORN", arg: 0), Spot(kind: .watch, x: 1700, name: "SAGUARO FOREST", arg: 8)],
    [Spot(kind: .watch, x: 1200, name: "OLD FOOT TRAIL", arg: 11), Spot(kind: .watch, x: 2600, name: "QUAIL", arg: 7)],
    [Spot(kind: .watch, x: 1400, name: "MULE DEER", arg: 5)],
    [Spot(kind: .watch, x: 900, name: "BIGHORN", arg: 1)],
    [Spot(kind: .watch, x: 260, name: "BEAVER POND", arg: 4), Spot(kind: .village, x: 900, name: "RIVER VILLAGE"), Spot(kind: .watch, x: 1500, name: "TRACKS IN THE MUD", arg: 16)],
    [Spot(kind: .watch, x: 1200, name: "COYOTES", arg: 6)],
    [Spot(kind: .watch, x: 1000, name: "DESERT TORTOISE", arg: 3)],
    [Spot(kind: .watch, x: 900, name: "ROADRUNNER", arg: 12)],
    [Spot(kind: .watch, x: 1000, name: "CHUCKWALLA", arg: 13)],
    [Spot(kind: .watch, x: 1100, name: "GOLDEN EAGLE", arg: 14)],
    [Spot(kind: .watch, x: 900, name: "KIT FOX", arg: 15)],
    [Spot(kind: .watch, x: 400, name: "CONDOR", arg: 2), Spot(kind: .watch, x: 980, name: "FAN PALMS", arg: 10)],
    [Spot(kind: .watch, x: 900, name: "BIGHORN", arg: 1)],
    [Spot(kind: .watch, x: 960, name: "THE GREAT FIGURES", arg: 9)]
]
/// What you note down watching each thing, back in 1026.
let WILD: [(String, String)] = [
    ("pronghorn", "Pronghorn: the fastest runners in North America, racing across the flats"),
    ("bighorn", "Desert bighorn, picking their way along the ledges"),
    ("condor", "A California condor, wings nine feet across, riding the thermals"),
    ("desert tortoise", "A desert tortoise out on a warm winter afternoon"),
    ("beavers", "Beavers working the willows along the river"),
    ("mule deer", "Mule deer browsing at the edge of the mesquite"),
    ("coyotes", "A coyote family trotting down the wash"),
    ("quail", "A covey of Gambel's quail, topknots bobbing"),
    ("saguaro forest", "A forest of saguaros, some already a century and a half old"),
    ("the great figures", "The great figures, freshly scraped into the dark desert pavement"),
    ("fan palms", "Fan palms in the canyon, with a spring at their feet"),
    ("old foot trail", "A foot trail toward the river, broken buff pottery along its edge"),
    ("roadrunner", "A roadrunner sprinting after a lizard"),
    ("chuckwalla", "A chuckwalla sunning on a black rock, puffing up at you"),
    ("golden eagle", "A golden eagle on a snag, watching the whole valley"),
    ("kit fox", "A kit fox, all ears, at the mouth of its den"),
    ("the jaguar", "A jaguar, come down to the river at dusk to drink. It looks at you for a long moment, then goes on drinking")
]
/// The same places near the end of the last ice age, about 13,000 years ago: cooler and wetter, Joshua trees and creosote on the
/// valley floor, juniper and pinyon woodland on the hills, and no saguaros, ironwood or ocotillo yet.
let ICE_SPOTS: [[Spot]] = [
    [Spot(kind: .watch, x: 1300, name: "MAMMOTHS", arg: 100)],
    [Spot(kind: .watch, x: 1400, name: "JOSHUA TREES", arg: 101)],
    [Spot(kind: .watch, x: 1200, name: "WESTERN CAMELS", arg: 102)],
    [Spot(kind: .watch, x: 900, name: "GROUND SLOTH", arg: 103)],
    [Spot(kind: .watch, x: 1700, name: "THE BIG RIVER", arg: 104)],
    [Spot(kind: .watch, x: 1100, name: "DIRE WOLVES", arg: 105)],
    [Spot(kind: .watch, x: 1000, name: "WILD HORSES", arg: 106)],
    [Spot(kind: .watch, x: 900, name: "PACKRAT NEST", arg: 107)],
    [Spot(kind: .watch, x: 1000, name: "TERATORN", arg: 108)],
    [Spot(kind: .watch, x: 1100, name: "HUNTERS' CAMP", arg: 109)],
    [Spot(kind: .watch, x: 900, name: "JUNIPER WOODLAND", arg: 110)],
    [Spot(kind: .watch, x: 400, name: "PINYON CANYON", arg: 111)],
    [Spot(kind: .watch, x: 900, name: "SABERTOOTH", arg: 112)],
    [Spot(kind: .watch, x: 960, name: "BARE PAVEMENT", arg: 113)]
]
let DEEP_SPOTS: [[Spot]] = [
    [Spot(kind: .watch, x: 1300, name: "THE SHORE", arg: 200)],
    [Spot(kind: .watch, x: 1400, name: "GOMPHOTHERES", arg: 201)],
    [Spot(kind: .watch, x: 1300, name: "THREE-TOED HORSES", arg: 202)],
    [Spot(kind: .watch, x: 1300, name: "BONE-CRUSHING DOGS", arg: 203)],
    [Spot(kind: .watch, x: 1400, name: "THE TIDE FLATS", arg: 204)],
    [Spot(kind: .watch, x: 1100, name: "GIANT TORTOISE", arg: 205)],
    [Spot(kind: .watch, x: 1200, name: "GIANT CAMELS", arg: 206)],
    [Spot(kind: .watch, x: 1200, name: "SHOREBIRDS", arg: 207)],
    [Spot(kind: .watch, x: 1200, name: "SABERTOOTH", arg: 208)],
    [Spot(kind: .watch, x: 1200, name: "PALM GROVE", arg: 209)],
    [Spot(kind: .watch, x: 1200, name: "PRONGHORN", arg: 210)],
    [Spot(kind: .watch, x: 1100, name: "THE LAST RHINOS", arg: 211)],
    [Spot(kind: .watch, x: 1100, name: "GROUND SLOTH", arg: 212)],
    [Spot(kind: .watch, x: 1100, name: "FISH IN THE SHALLOWS", arg: 213)]
]
let WILD_DEEP: [(String, String)] = [
    ("the shore", "Water where the desert will be. A long arm of the Gulf, or a great lake, reaches up this valley, and the Colorado River has not cut its way down to it yet"),
    ("the gomphotheres", "Gomphotheres: four-tusked cousins of the elephant, browsing the trees"),
    ("three-toed horses", "Small three-toed horses, a whole herd, grazing where the grass is green"),
    ("bone-crushing dogs", "Heavy-jawed dogs built to crack bone, working over a carcass"),
    ("the tide flats", "Mud flats that flood and drain. Barnacles on the rocks, this far from any sea you know"),
    ("a giant tortoise", "A tortoise the size of a boulder, in no hurry at all"),
    ("giant camels", "Camels taller than any you will see at Hi Jolly's tomb. They started out here, in North America"),
    ("the shorebirds", "Wading birds by the hundred, working the shallows"),
    ("a sabertooth", "A big sabertooth cat on a rock above the water, watching the horses"),
    ("the palm grove", "Fan palms in a thick grove. It is warmer and much wetter than the desert you left"),
    ("the pronghorn", "Pronghorn, with horns in shapes that will not last: forked, spiralled, four at a time"),
    ("the last rhinos", "Short-legged, barrel-bodied rhinos wallowing at the water's edge, near the end of their time on this continent"),
    ("a ground sloth", "A small ground sloth, new to this continent, pulling down branches"),
    ("fish in the shallows", "Schools of fish flashing in clear warm water over a sand bottom")
]
let WILD_ICE: [(String, String)] = [
    ("the mammoths", "Columbian mammoths, a family of them, pulling up grass along the wash"),
    ("the Joshua trees", "Joshua trees and creosote where saguaros will stand one day. The saguaros have not arrived yet"),
    ("the camels", "Western camels. Camels began in North America; these are the last of them"),
    ("the ground sloth", "A Shasta ground sloth, big as a bear, stripping a Joshua tree"),
    ("the river", "The Colorado running high and cold with meltwater from the Rockies"),
    ("the dire wolves", "Dire wolves, heavier than any wolf alive now, watching you from the rise"),
    ("the horses", "Wild horses. They will die out here, and come back with the Spanish twelve thousand years on"),
    ("the packrat nest", "A packrat's nest of twigs and juniper berries. In 13,000 years, nests like this are how scientists will know what grew here"),
    ("the teratorn", "A teratorn, twelve feet from wingtip to wingtip, circling"),
    ("the hunters' camp", "A small band camped by the wash: a fire, stone points being worked, children. Among the first people in this country"),
    ("the woodland", "Juniper and pinyon pine across hills that will be bare rock in your time"),
    ("the canyon", "Pinyon pines and oaks in the canyon, in the cool and the shade"),
    ("the sabertooth", "A sabertooth cat on a ledge, in no hurry at all"),
    ("the pavement", "Bare desert pavement. The giant figures are twelve thousand years in the future")
]
func wildOf(_ arg: Int) -> (String, String) { return arg >= 200 ? WILD_DEEP[arg - 200] : (arg >= 100 ? WILD_ICE[arg - 100] : WILD[arg]) }
/// Places and moments you can look around from the title screen.
let PREVIEWS: [(String, String)] = [
    ("La Posa South camp", "ltva"), ("Camp at night", "night"), ("Camp party", "party"),
    ("Main Street", "main"), ("Main Street west", "mainwest"), ("Main Street east", "maineast"),
    ("Main Street at night", "mainnight"), ("Gem World", "gemfront"), ("Tyson Wells gem show", "gem"),
    ("RV show", "rvshow"), ("Dome Rock", "dome"), ("Inside the mine", "minein"),
    ("Ehrenberg: Skooliepalooza", "skoolie"), ("Pipeline Trail", "trail"), ("Scaddan Wash", "scaddan"),
    ("Road Runner: Quartzfest", "qfest"), ("Hi Jolly", "hijolly"), ("Plomosa Road", "plomosa"),
    ("Crystal Hill", "crystal"), ("Palm Canyon", "palms"), ("The Desert Bar", "desertbar"),
    ("Blythe Intaglios", "intaglios"), ("1026: the desert", "past"), ("1026: river village", "pastriver"),
    ("Ice age: mammoths", "ice"), ("Ice age: hunters' camp", "icecamp"), ("Rock labyrinth", "labyrinth")
]
/// A good word for the independent places in town, said once the first time you walk up.
/// Title-cases a spot name for labels, keeping acronyms and Mc names right.
func niceName(_ s: String) -> String {
    var t = s.capitalized
    for (a, b) in [("Ltva", "LTVA"), ("Rv ", "RV "), ("Mcsnowbird", "McSnowbird"), ("Blm", "BLM"), ("Cfms", "CFMS")] { t = t.replacingOccurrences(of: a, with: b) }
    return t
}

/// River bottoms and open valleys, where the near ridge stays low.
let FLAT_AREAS: Set<Area> = [.glamis, .blythe, .algodones, .yuma, .havasu, .poston, .cibola, .salome]

/// West of the Colorado River: no saguaros grow there.
let CALIFORNIA_AREAS: Set<Area> = [.glamis, .imperial, .blythe, .algodones, .midland, .mulemtn, .hauser, .intaglios]

let PRAISE: [String: String] = [
    "ROADRUNNERS GEM CLUB": "The Quartzsite Roadrunners Gem and Mineral Club: teaching rockhounds to cut and polish since 1968. Friendly folks, and they share their saws.",
    "QIA COMMUNITY CENTER": "The QIA: volunteers who have been putting on the Pow Wow rock show since 1967, and bingo, dances and shows all season. The heart of the town.",
    "GLAMIS BEACH STORE": "Glamis Beach Store: the dune crowd's corner store for ice, fuel and permits. Out here, they're the only beach for miles.",
    "BLYTHE CACTUS FARM": "Blythe Cactus Farm: cacti and succulents grown right here in the Sonoran Desert, by people who know every plant by name.",
    "DESERT GARDENS": "Desert Gardens: one of the big Main Street rock shows. Dealers from all over, and you can talk rocks all day.",
    "ECHATE": "Echate: authentic Mexican antojitos, made fresh right here on Main. Go hungry.",
    "GEM WORLD": "Gem World: aisles of rough, slabs and beads, wholesale and retail. A rockhound could lose a whole day in here.",
    "QUARTZSITE OUTPOST": "Quartzsite Outpost: surplus gear, RV odds and ends, and army trucks out front. Worth the browse.",
    "QUARTZSITE YACHT CLUB": "The Quartzsite Yacht Club: no water for a hundred miles, and the best sense of humor on Main.",
    "BIG MARKET": "Big Market: food, liquor and a real hardware aisle in one stop. Small store, big help.",
    "SOLAR BILL": "Solar Bill: the folks who've put panels on half the rigs at La Posa. They know their stuff.",
    "Q VIEW RV PARK": "Q View RV Park & Propane: friendly hosts, a propane fill, and walking distance to everything on Main.",
    "HOLIDAY PALMS RV PARK": "Holiday Palms: palms, a pool and shuffleboard. A snowbird classic.",
    "SILLY AL'S PIZZA": "Silly Al's: big pizzas, bigger wings and a full bar. A Quartzsite institution.",
    "HAPPY VALLEY PHARMACY": "Happy Valley Pharmacy: the hometown pharmacy that knows the snowbirds by name.",
    "ROADRUNNER MARKET": "Roadrunner Market: the desert sunsets painted in the arches are worth the stop by themselves.",
    "MAIN STREET LAUNDROMAT": "Main Street Laundromat & Showers: a hot shower and clean clothes. Bliss after a week of boondocking.",
    "COYOTE FRESH FOODS": "Coyote Fresh Foods: fresh meat and a good deli, out here in the middle of the desert.",
    "PATTIE'S RV PARK & PROPANE": "Pattie's: propane for RVs and cars, and some of the friendliest people in town.",
    "READER'S OASIS": "Reader's Oasis: an eclectic secondhand bookstore, stacked to the rafters. Treasure.",
    "RICE RANCH RV PARK": "Rice Ranch RV Park: a long-time favorite with a brand-new pool.",
    "DANIEL'S JERKY": "Daniel's Really Good Fresh Jerky: more than 25 kinds of jerky, over 100 hot sauces, and the Jerky Mine out front for your picture.",
    "QUARTZSITE MUSEUM": "The Quartzsite Museum in the old Tyson's Well stage station: the Historical Society keeps the town's story here. Go in.",
    "CAMEL CAMP COFFEEHOUSE": "Camel Camp Coffeehouse: a good cup and a friendly porch on Main."
]
let LANDMARKS = ["Pay respects at Hi Jolly's tomb", "Browse the books", "Read the stage-stop plaque", "Walk the old cemetery", "Walk Celia's Rainbow Gardens", "Stroll the Potty Garden", "Look at the petroglyphs (no touching)", "Look at the petroglyphs (no touching)", "Look at the old arrastre", "See the grinding holes", "Sit by the spring in the cave", "Walk the ghost town (self-guided)", "Look in the old barbershop", "Hull Mine tour: underground, fluorescent minerals", "Read the rockhounds' sign", "Tour the old stage station", "Walk around the airmail arrow", "See the Bouse Fisherman from the fence", "Walk the old Midland townsite", "Read the markers on Monument Row", "Look at the 1902 assay office", "Walk the smelter ruins (take nothing)", "Visit the old cemetery", "Watch the sandhill cranes in the fields", "Walk the nature trail to the deck", "Read the sign leaving Hope", "Read the marker and visit the grave", "Stand at the memorial a while", "Walk across the London Bridge", "Stroll the channel walk", "Tour the old cell block", "Climb the guard tower", "Look over the deepest dam in the world", "Park in the big lot and walk across", "Watch the birds on the reservoir", "Watch the side-by-sides climb the hill"]
let CAMELS = 6
/// What the neighbors ask for, one a day: what you do, coins it costs, coins it pays, cred, how it went.
let REQUESTS: [(String, Int, Int, Int, String)] = [
    ("Jump-start a neighbor's truck", 0, 0, 2, "It turned over on the second try. They owe you one"),
    ("Help a newcomer level their trailer", 0, 0, 2, "Blocks under the low side. Their fridge thanks you"),
    ("Lend your ladder for a roof check", 0, 0, 1, "A cracked roof seam, found before the rain"),
    ("Catch a neighbor's loose dog", 0, 0, 2, "Cornered him by the creosote with a hot dog"),
    ("Swap paperbacks with the camp next door", 0, 0, 1, "Traded two mysteries for a western"),
    ("Help push a van out of soft sand", 0, 0, 3, "Floor mats under the tires did it"),
    ("Show a first-timer where the dump station is", 0, 0, 2, "And the water fill. They had no idea"),
    ("Watch a neighbor's camp while they're in town", 0, 15, 1, "Quiet afternoon. They brought back tamales"),
    ("Help string lights for the evening", 0, 0, 2, "Their camp glows now"),
    ("Hold the other end of a solar panel", 0, 0, 2, "Mounted and wired. They're off the generator"),
    ("Drive a neighbor to the clinic in town", 3, 0, 4, "Just a checkup. They're fine, and grateful"),
    ("Help a neighbor change a flat on their trailer", 0, 20, 2, "Bottle jack, lug wrench, half an hour"),
    ("Share a cup of propane-heated coffee", 0, 0, 1, "Talked about the weather in Montana"),
    ("Help pick up trash that blew through camp", 0, 0, 2, "A full bag. The wind does this"),
    ("Teach a newcomer to read the BLM map", 0, 0, 2, "Now they know where the LTVA line runs"),
    ("Help unload a neighbor's rock haul", 0, 10, 1, "Heavy buckets. They gave you a slab"),
    ("Look at a neighbor's battery wiring", 0, 15, 2, "A loose ground lug. Fixed in five minutes"),
    ("Help tie down an awning before the wind", 0, 0, 2, "Just in time. The gusts came an hour later"),
    ("Water a neighbor's dog while they're away", 0, 5, 1, "Good dog. Very good dog"),
    ("Bring a bowl of chili to the widower next door", 4, 0, 3, "He told stories about the old days in town"),
    ("Help a neighbor back their fifth wheel in", 0, 0, 2, "Left, more left, stop. Perfect"),
    ("Pitch in for a neighbor's water run", 5, 0, 2, "Six jugs, filled in town"),
    ("Help a neighbor find their lost cat", 0, 0, 3, "Under the rig, of course. Behind the spare tire"),
    ("Hold the ladder while a neighbor swaps a roof fan", 0, 0, 2, "New fan, new caulk, no leaks"),
    ("Give a newcomer a lift to the post office", 2, 0, 2, "General Delivery. Their first mail in weeks"),
    ("Help a neighbor sort a bucket of rocks", 0, 0, 1, "Keepers, maybes and driveway gravel"),
    ("Lend your tire gauge and compressor", 0, 0, 1, "Their tires were down to 40. Not anymore"),
    ("Help a neighbor rescue their solar panel from a gust", 0, 0, 3, "Caught it before it cartwheeled into the wash"),
    ("Taste-test a neighbor's prickly pear jelly", 0, 0, 1, "Sweet, a little tart, very pink"),
    ("Help set up a neighbor's satellite dish", 0, 10, 2, "Pointed south. Football is back on"),
    ("Help a neighbor read their propane gauge", 0, 0, 1, "Half full. They'd been worried for nothing"),
    ("Hold a flashlight while a neighbor fixes their water pump", 0, 5, 2, "A cracked fitting. Fixed by dark"),
    ("Show a newcomer how to find quartz in the washes", 0, 0, 2, "They found a chunk with a crystal on their first try"),
    ("Help a neighbor carry a new mattress into their van", 0, 0, 1, "Through the side door, folded in half, sworn at twice"),
    ("Keep an eye on a neighbor's kids for an hour", 0, 10, 2, "Built a rock fort. Nobody got hurt"),
    ("Help clear a rattlesnake out of a neighbor's woodpile", 0, 0, 3, "Long stick, slow moves. It went its way, gladly"),
]
/// The people camped around you. Short name, who they are.
let NEIGHBORS: [(String, String)] = [
    ("Marge & Hal", "snowbirds from Minnesota, 22nd winter"),
    ("Dusty", "full-timer in a '78 Airstream"),
    ("Tess", "travels with three rescue dogs"),
    ("Ray", "retired lineman, fixes anything solar"),
    ("The Okafors", "first winter in their skoolie"),
    ("Bev", "paints rocks and leaves them on trails"),
    ("Juan", "sells tamales from his van on weekends"),
    ("Gloria", "has been coming since 1979")
]
/// Odd jobs pinned to the bulletin board: one a day, a new one each morning.
let JOBS: [(String, Int)] = [("Wash a Class A", 40), ("Help set up a vendor tent", 30), ("Haul water for a neighbor", 20), ("Fix a flat on a fifth wheel", 35), ("Dog-sit for the day", 25), ("Install a neighbor's solar panel", 50), ("Unload a rock dealer's trailer", 45), ("Watch a vendor's booth over lunch", 20), ("Wash solar panels down a whole row", 30), ("Sort tumbled stones for a dealer", 25), ("Wave cars into a show parking lot", 35), ("Scrub a roof and reseal the seams", 60), ("Deliver firewood around the LTVA", 30), ("Swap a water pump on a travel trailer", 45), ("Haul a neighbor's trash to the transfer station", 20), ("Tape up shelving in a vendor's booth", 25), ("Polish slabs at a dealer's saw", 40), ("Help tear down tents after the show", 40), ("Wash the windows on a bus conversion", 25), ("Paint a sign for a swap meet seller", 30), ("Clean out a rental storage unit", 35), ("Run a dealer's card reader for the morning", 30), ("Load a pallet of slabs onto a truck", 45), ("Rake gravel at an RV park", 25)]
/// Traffic on the highway: a car, then rigs. Lengths match the drawings.
let CAR_LEN: [Double] = [46, 59, 63, 87, 118, 96]

/// Straight-line miles between two places.
func milesBetween(_ a: Area, _ b: Area) -> Double {
    let p = AREAS[a.rawValue], q = AREAS[b.rawValue]
    let la = (p.lat + q.lat) / 2 * PI / 180
    let dx = (p.lon - q.lon) * 69.17 * cos(la), dy = (p.lat - q.lat) * 69.17
    return (sqrt(dx * dx + dy * dy) * 2).rounded() / 2
}

/// Every other RV park in town, by name, lined up along the east end of the two streets in town.
let PARK_ROW_MAIN = ["88 SHADES RV RESORT", "KOFA MOUNTAIN RV PARK", "LA MIRAGE RV PARK", "B-10 CAMPGROUND"]
let PARK_ROW_TYSON = ["TYSON WELLS RV PARK", "DESERT GARDENS RV PARK"]
func coinsText(_ n: Int) -> String { return n == 1 ? "1 coin" : "\(n) coins" }
func dateText(_ d: Int) -> String {
    let wk = ["Sun", "Mon", "Tue", "Wed", "Thu", "Fri", "Sat"][(START_WEEKDAY + d - 1) % 7]
    let months: [(String, Int)] = [("Dec", 31), ("Jan", 31), ("Feb", 28), ("Mar", 31), ("Apr", 30), ("May", 31), ("Jun", 30), ("Jul", 31), ("Aug", 31), ("Sep", 30), ("Oct", 31), ("Nov", 30)]
    var n = d + 27
    var m = 0
    while n > months[m % 12].1 { n -= months[m % 12].1; m += 1 }
    return "\(wk) \(months[m % 12].0) \(n)"
}

/// What holding the ring at a spot does: `cost` is paid as the ring fills, `earn` is paid out when it closes.
struct Offer {
    let label: String
    let cost: Int
    let earn: Int
    let dur: Double
}
/// Something on a vendor's table at the gem show. Worth is what it should fetch from a booth.
struct Ware {
    let name: String
    let who: String
    var price: Int
    let lo: Int
    let hi: Int
    var sold: Bool
    var haggled = false
}
let WARE_NAMES = ["Amethyst", "Fire agate", "Quartz crystal", "Geode", "Petrified wood", "Chrysocolla", "Turquoise", "Desert rose", "Jasper", "Opal"]
let WARE_WORTH = [60, 90, 24, 40, 55, 45, 70, 20, 30, 80]
/// Who sells it, and how their prices run against what things are worth (percent).
let SELLERS: [(String, Int, Int)] = [("Retired rockhound from Oregon", 65, 80), ("Nomad couple selling off a van", 40, 110), ("Skoolie kids with a tumbler", 45, 70), ("Snowbird lapidary club", 85, 100)]

/// One line on the travel map: can you go there from here, how, and for how much.
struct Trip {
    let ok: Bool
    let cost: Int
    let how: String
}

struct TextItem {
    var s: String
    var x: Double
    var y: Double
    var size: Double
    var col: Col
    var align: Int      // 0 centre, 1 left, 2 right
    var bold: Bool
    var wrap: Double    // 0 for a single line
    var plate: Bool
}
struct Floater {
    var s: String
    var x: Double
    var y: Double
    var t: Double
    var col: Col
}
struct Hit {
    let id: Int
    let x: Double
    let y: Double
    let w: Double
    let h: Double
}
struct SaveData: Codable {
    var life: Int
    var rig: Int
    var look: Int
    var money: Double
    var health: Double
    var cred: Int
    var day: Int
    var dayT: Double
    var wood: Int
    var rockVals: [Int]
    var odd: Int
    var panels: Int
    var px: Double
    var rigX: Double
    var area: Int
    var rigArea: Int
    var toy: Int
    var toyArea: Int
    var toyX: Double
    var permitDays: Int
    var business: Int
    var adDays: Int
    var page: Bool
    var jewelVals: [Int]
    var detector: Bool
    var campDays: Int
    var age: Int
    var year: Int
    var resident: Bool
    var house: Bool
    var upgrades: [Int]
    var followers: Int
    var camels: [Int]
    var hasDog: Bool
    var dogCholla: Bool
    var weather: Int
    var afterRain: Int
    var tanks: Double?
    var propane: Double?
    var stats: [Int]?
    var notes: [Int]?
    var era: Int?
    var sStart: Int?
    var best: Int?
    var began: Double?
    var seen: [Int]?
    var dug: [String: Int]?
    var boothDay: Int?
    var mailDay: Int?
    var magic: Bool?
    var stripe: Int?
    var flag: Int?
    var ext: [String: Int]?
}

final class Input {
    var stick = 0.0
    var hold = false
    var gas = false
}

final class Game {
    var W = 400.0
    var H = 185.0
    var GY = 150.0
    var safeL = 0.0
    var safeR = 0.0
    let DAYLEN = 240.0

    var phase = Phase.title
    var time = 0.0
    let input = Input()
    var texts: [TextItem] = []
    var hits: [Hit] = []
    var floaters: [Floater] = []
    /// 1 a ring closed, 2 money came back, 3 a light tap. The app turns these into haptics.
    var events: [Int] = []
    var hasSave = false
    var showRigs = false

    // the camper
    var life = Life.nomad
    var rig = RigKind.minivan
    var look = 0
    var pickRig = 1

    // where everything is
    var area = Area.ltva
    var rigArea = Area.ltva
    var spots: [Spot] { let pa = area == .tysonwash ? 0 : (area == .dripping ? Area.crystal.rawValue : (area == .castledome ? Area.palms.rawValue : (area == .hauser ? Area.intaglios.rawValue : (area == .midland ? 0 : (area == .bouse ? Area.plomosa.rawValue : (area == .swansea ? Area.plomosa.rawValue : (area == .cibola ? Area.intaglios.rawValue : (area == .salome ? Area.plomosa.rawValue : (area == .poston ? Area.intaglios.rawValue : (area == .mulemtn ? 0 : (area == .havasu ? Area.intaglios.rawValue : (area == .yuma ? Area.palms.rawValue : (area == .parkerdam ? Area.desertbar.rawValue : (area == .algodones ? Area.palms.rawValue : (area == .blythe ? Area.intaglios.rawValue : (area == .imperial ? 0 : (area == .glamis ? Area.intaglios.rawValue : (area == .ironwood ? 1 : area.rawValue)))))))))))))))))); return deep ? DEEP_SPOTS[pa] : iceAge ? ICE_SPOTS[pa] : (inPast ? PAST_SPOTS[pa] : AREAS[area.rawValue].spots) }
    var iceAge: Bool { return era == 2 }
    var deep: Bool { return era == 3 }
    var notesHere: Int { return fieldNotes.filter { deep ? $0 >= 200 : (iceAge ? ($0 >= 100 && $0 < 200) : $0 < 100) }.count }
    var notesTotal: Int { return (iceAge || deep) ? 14 : 18 }
    var foundMagic = false
    var stripe = 0, flag = 0, customOpen = false
    var mapQuad = -1
    var moneySeen = -1.0, coinPopT = 0.0, coinPopN = 0
    var alsOpen = false
    // the pool table at Silly Al's: sink the six, then the eight, in twelve shots
    struct Ball { var x: Double; var y: Double; var vx = 0.0; var vy = 0.0; var k: Int; var inn = false }
    var poolOpen = false, balls: [Ball] = [], poolShots = 12, poolMoving = false, poolDone = 0
    var poolAim: (Double, Double)? = nil, poolMsg = "", poolMsgT = 0.0, poolSunk: [Int] = []
    let BALL_R = 4.2
    var poolRect: (x: Double, y: Double, w: Double, h: Double) { let w = min(W - safeL - safeR - 40, 300.0); return (W / 2 - w / 2, 40, w, min(H - 64, w * 0.5)) }
    var pockets: [(Double, Double)] {
        let t = poolRect
        return [(t.x, t.y), (t.x + t.w / 2, t.y - 1.5), (t.x + t.w, t.y), (t.x, t.y + t.h), (t.x + t.w / 2, t.y + t.h + 1.5), (t.x + t.w, t.y + t.h)]
    }
    // a thousand years back: same land, no roads, no rigs
    var era = 0
    var inPast: Bool { return era >= 1 }
    var fieldNotes: Set<Int> = []
    var flashT = 0.0
    var credSeen = -1, credPopT = 0.0, credPopN = 0
    // the contest score: cred earned in one season, so a late start or a long life is no advantage
    var seasonStartCred = 0
    var bestSeason = 0
    var seasonBegan = 0.0
    var rulesOpen = false
    var mapBig = false
    // looking around: any place, any event, without touching the saved game or the contest score
    var previewing = false
    var previewOpen = false
    private var previewStash: SaveData?
    var seasonCred: Int { return max(0, cred - seasonStartCred) }
    var plantShow = false   // demo only: a lineup of the desert plants
    var rigHere: Bool { return !inPast && rigArea == area }
    var toyHere: Bool { return !inPast && toyArea == area }

    /// Step through: your rig and rides stay in 2026; you go on foot.
    func timeTravel(_ target: Int) {
        refund()
        era = target
        inRig = false; onToy = false; vx = 0
        mapOpen = false
        flashT = 1.2
        arriveT = 4.5
        events.append(7)
        hintT = 0
        if era == 1 { hint("past", "Winter, 1026. No roads, no rigs, saguaros everywhere. Watch the animals for your field notes (each new one is +1 cred), and visit the river village at Ehrenberg: there is something to do there every day.") }
        if era == 2 { hint("ice", "About 13,000 years ago, at the end of the last ice age. Cooler and wetter: Joshua trees on the flats, juniper on the hills, no saguaros yet. Mammoths, camels, horses and ground sloths live here. Each new sighting is +1 cred.") }
        if era == 3 { hint("deep", "About five million years ago. Water fills the valley toward Blythe, the Colorado River is only just arriving, and the country is warm, green and wet. No people anywhere. Each new sighting is +1 cred.") }
    }
    var WORLD: Double { return AREAS[area.rawValue].w }

    // the day
    var px = 1260.0
    var vx = 0.0
    var face = 1.0
    var walk = 0.0
    var cam = 0.0
    /// Where you last pointed: you walk, ride or drive there on your own.
    var moveTarget: Double? = nil
    var wantRide = false
    func pointTo(_ gx: Double) { moveTarget = clampD(cam + gx / ZOOM, 30, WORLD - 30) }
    /// The gamepad in the bottom-left corner: -1, 0 or 1 across and up/down. Outside only left and right do anything;
    /// in the mine up and down climb ladders and ropes.
    var padX = 0, padY = 0
    var padC: (x: Double, y: Double) { return (safeL + 36, mineOpen ? H - 31 : H - 24) }
    /// Which way a finger on the pad points, or nil when it's not on the pad. `full` adds up and down.
    func padDir(_ gx: Double, _ gy: Double, full: Bool, moving: Bool = false) -> (Int, Int)? {
        let dx = gx - padC.x, dy = gy - padC.y
        if !moving && dx * dx + dy * dy > 34 * 34 { return nil }
        if dx * dx + dy * dy < 4 * 4 { return (0, 0) }
        if full && abs(dy) > abs(dx) { return (0, dy < 0 ? -1 : 1) }
        return (dx < 0 ? -1 : 1, 0)
    }
    var rigX = 1150.0
    var rigFace = 1.0
    var inRig = false
    var toy = -1
    var toyArea = Area.main
    var toyX = 0.0
    var onToy = false
    var money = 150.0
    var health = 100.0
    var cred = 0
    var day = 1
    var dayT = 0.12
    var wood = 0
    /// What each stone or pendant in your pack should fetch from a booth.
    var rockVals: [Int] = []
    var jewelVals: [Int] = []
    var rocks: Int { return rockVals.count }
    var jewelry: Int { return jewelVals.count }
    var odd = 0
    var panels = 0
    var detector = false
    var permitDays = 14
    var campDays = 0
    var business = 0
    var adDays = 0
    var page = false
    var boothDay = 0
    /// Things done once a day: landmarks 0–3, then 10 yacht club, 11 dump station, 12 free pile, 13 the circle, 14 park rest.
    var seen: Set<Int> = []
    var rockBuy = 24
    var rockSell = 42
    var oddBuy = 30
    var oddSell = 55
    var jewelSell = 56

    // the ring
    var active = -1
    var ringSpot = -1
    var ringProg = 0.0
    var ringPaid = 0.0
    var holdLock = false
    var nearRig = false
    var nearToy = false

    // a life: one winter season a year until the end
    var age = 61
    var year = 1
    var resident = false
    var house = false
    var upgrades: Set<Int> = []
    var packCap: Int { return upgrades.contains(UP_RACK) ? 8 : 5 }
    var muted = false
    /// People following your Facebook page. It starts paying at 1,000.
    var followers = 0
    /// Camel sculptures you've photographed on the self-guided tour.
    var camels: Set<Int> = []
    var hasDog = false
    var dogCholla = false
    /// 0 clear, 1 windy with dust, 2 cloudy, 3 rain. Washes run on rain days; rockhounding is best the two days after.
    var weather = 0
    var afterRain = 0
    var seasonCard = false
    /// This season so far: starting coins, followers and cred, then miles, sales, finds, events and parties.
    var stats = [150, 0, 0, 0, 0, 0, 0, 0]
    var ended = false
    var endTitle = ""
    var endText = ""

    // the gem show up close
    var browseOpen = false
    var wares: [Ware] = []
    var shop = 0                          // 0 the show tables at Tyson Wells, 1 Gem World
    var stock: [Int: (Int, [Ware])] = [:] // each shop's stock for the day
    var dug: [String: Int] = [:]          // finds taken today, by place
    var mailDay = -6                      // the last General Delivery pickup
    // camp manners: dust from riding fast, a generator running into quiet hours
    var dustAmt = 0.0, speedT = 0.0, dustCool = 0.0
    var madT = 0.0, madX = 0.0, madText = ""
    var genOn = false, genMadDay = -1
    // living in a rig: the tanks fill up and the propane runs down
    var tanks = 100.0, propane = 100.0
    /// small counters and flags kept by the newer parts of the game, saved with everything else
    var ext: [String: Int] = [:]
    func xv(_ k: String) -> Int { return ext[k] ?? 0 }
    // MARK: choice cards: a decision with real buttons
    struct Choice { var kind: String; var title: String; var body: String; var options: [String]; var x: Double; var data: Int }
    var choice: Choice? = nil
    func ask(_ kind: String, _ title: String, _ body: String, _ options: [String], x: Double, data: Int = 0) {
        choice = Choice(kind: kind, title: title, body: body, options: options, x: x, data: data)
        events.append(3)
    }
    func choose(_ k: Int) {
        guard let ch = choice, k >= 0 && k < ch.options.count else { return }
        choice = nil
        events.append(3)
        resolveChoice(ch, k)
    }
    /// Off your table: a pendant first, then an oddity, then a specimen.
    private func sellOne() {
        if !jewelVals.isEmpty { jewelVals.removeFirst(); cred += 2 } else if odd > 0 { odd -= 1; cred += 3 } else if !rockVals.isEmpty { rockVals.removeFirst(); cred += 2 }
    }
    /// Tap an animal to take its picture: once a day each, and the page loves them.
    func snapWild(_ k: Int) {
        let names = ["a roadrunner mid-stride", "a jackrabbit, all ears", "a red-tailed hawk circling", "wild burros grazing", "a family of javelina", "a covey of Gambel's quail", "a coyote in the dark, eyes shining"]
        if seen.contains(110 + k) { float("Already got that shot today", px, CREAM); return }
        seen.insert(110 + k)
        ext["wildpics", default: 0] += 1
        cred += 1
        events.append(1)
        float("Got it! " + names[k].prefix(1).uppercased() + names[k].dropFirst(), px, GOLD)
        hint("snap", "Tap wildlife to take its picture. Each one is good for a photo a day, and the page loves them.")
        if page { post(names[k], 30) }
    }
    private func resolveChoice(_ ch: Choice, _ k: Int) {
        let x = ch.x
        switch ch.kind {
        case "hound":
            // each spot has its own odds; after a rain the gravel bars are best
            let r = Double.random(in: 0..<1)
            let odds = [afterRain > 0 ? 0.6 : 0.3, 0.35, 0.22][k]
            if r < odds {
                let v = [Int(rnd(14, 34)), Int(rnd(16, 40)), Int(rnd(30, 70))][k]
                rockVals.append(v)
                float([["A jasper pebble, polished by the water", "+1 banded agate nodule"], ["A chalcedony rose in the bank", "+1 bit of petrified wood"], ["Followed the float to a quartz seam: a real specimen", "Up the slope, a chunk of fire agate"]][k][day % 2], x, k == 2 ? GOLD : CREAM)
            } else {
                health = max(0, health - (k == 2 ? 4 : 0))
                float(["Pretty gravel, nothing to keep", "Just mud and roots", "A long climb for nothing but the view"][k], x, CREAM)
            }
        case "price":
            ext["priceMode"] = k + 1
            float(["Low tags. Things will fly", "Fair tags. Steady sales", "High tags. Expect haggling"][k], x, CREAM)
        case "job":
            if k == 0 { money += 10; health = max(0, health - 10); float("Done in half the time. +10 for speed, and you'll feel it tomorrow", x, CREAM) }
            else if Double.random(in: 0..<1) < 0.45 { money += 15; cred += 1; float("Done right. They tipped 15 and want you back", x, GOLD) }
            else { cred += 1; float(["Good work, good company", "Paid in cash and a cold soda"][day % 2], x, CREAM) }
        case "rough":
            if k < 2 { rockVals.append(rockSell + Int(rnd(-6, 8))); float(k == 0 ? "+1 slab of banded agate" : "+1 chunk of red jasper", x, CREAM) }
            else {
                // a grab bag is a gamble: usually tumbled scraps, now and then a real piece
                let v = Double.random(in: 0..<1) < 0.2 ? Int(rnd(60, 110)) : Int(rnd(6, 30))
                rockVals.append(v)
                float(v >= 60 ? "Grab bag: a gem-quality chunk hiding in the gravel!" : "Grab bag: mostly scraps, one decent piece", x, v >= 60 ? GOLD : CREAM)
            }
        case "fire":
            if k == 0 {
                let good = Double.random(in: 0..<1) < 0.7
                cred += good ? 2 : 0
                float(good ? ["Your flat-tire-in-Baja story kills", "They laugh at the part about the javelina"][day % 2] : "The story went long. Somebody yawned", x, good ? GOLD : CREAM)
            } else if k == 1 {
                health = min(100, health + 6)
                float(["Three chords and the whole circle sings", "Somebody harmonizes. It's almost good"][day % 2], x, GOLD)
            } else {
                discover("Somebody at the fire", 0.8)
            }
        case "haggle":
            let v = ch.data
            if k == 0 { money += Double(v * 3 / 4); sellOne(); float("Sold for \(v * 3 / 4). Fair enough", x, GREEN); events.append(5) }
            else if k == 1 {
                if Double.random(in: 0..<1) < 0.55 { money += Double(v); sellOne(); float("They grumbled, then paid \(v)", x, GOLD); events.append(5) }
                else { float("They shrugged and walked on", x, CREAM) }
            } else {
                if Double.random(in: 0..<1) < 0.85 { money += Double(v); sellOne(); cred += 1; float("Where it came from, who dug it. Sold at \(v)", x, GOLD); events.append(5) }
                else { float("Lovely story. They still said no", x, CREAM) }
            }
        case "coffee":
            let n = neighbor(0)
            if k == 0 {
                discover(n.0, 0.85)
                if xv("kinit") == 1 && knownCount >= AREAS.count { float(n.0 + ": \"You've been everywhere I have\"", x, CREAM) }
            } else if k == 1 {
                if rocks < packCap && Double.random(in: 0..<1) < 0.5 { rockVals.append(Int(rnd(18, 40))); float(n.0 + " gave you a geode they cracked", x, GOLD) }
                else { float(n.0 + ": \"" + ["Agate washes out after a rain.", "Look for white quartz seams up the Dome Rock trails.", "Hauser's the place for geodes.", "Chalcedony roses turn up all over the washes."][day % 4] + "\"", x, CREAM) }
            } else {
                cred += 2
                float(n.0 + " talked an hour about " + ["their late husband's gold mine", "the winters of 1980", "a fish that got away in Montana", "their grandkids"][day % 4], x, CREAM)
                if xv("sight15") > 0 && xv("photoQ\(year)") == 0 && Double.random(in: 0..<1) < 0.3 {
                    ext["photoQ\(year)"] = 1
                    hintT = 0
                    hint("photoq\(year)", n.0 + " dug out an old photo: the stage station in 1912, wagons out front. \"The museum ought to have this.\" Take it to the Quartzsite Museum.")
                }
            }
        default: break
        }
    }

    // MARK: hands-on moments: a timing needle you stop in the green
    struct Skill { var kind: String; var title: String; var tip: String; var zone: Double; var width: Double; var speed: Double; var tries: Int; var got: [Int]; var x: Double; var label: String }
    var skill: Skill? = nil
    var skillT = 0.0, skillShow = 0.0, skillMsg = ""
    /// 0 to 1 and back, eased at the ends like a swinging needle
    var needle: Double { guard let s = skill else { return 0 }; return 0.5 - 0.5 * cos(skillT * s.speed) }
    func startSkill(_ kind: String, _ title: String, _ tip: String, tries: Int, width: Double, speed: Double, x: Double, label: String) {
        skill = Skill(kind: kind, title: title, tip: tip, zone: rnd(0.22, 0.78), width: width, speed: speed, tries: tries, got: [], x: x, label: label)
        skillT = Double.random(in: 0..<2); skillShow = 0; skillMsg = ""
        events.append(3)
    }
    func skillTap() {
        guard var s = skill, skillShow <= 0 else { return }
        let dd = abs(needle - s.zone)
        let q = dd < s.width * 0.3 ? 2 : (dd < s.width ? 1 : 0)
        s.got.append(q)
        skillMsg = [["Missed", "Too early", "Too late"][dd > 0 && needle < s.zone ? 1 : 2], "Good", "Perfect!"][q]
        if q == 0 { skillMsg = needle < s.zone ? "Too early" : "Too late" }
        events.append(q == 2 ? 5 : (q == 1 ? 1 : 6))
        if s.got.count < s.tries { s.zone = rnd(0.22, 0.78); s.speed *= 1.1 }
        skillShow = s.got.count >= s.tries ? 1.0 : 0.55
        skill = s
    }
    private func skillStep(_ dt: Double) {
        guard let s = skill else { return }
        if skillShow > 0 {
            skillShow -= dt
            if skillShow <= 0 && s.got.count >= s.tries { skill = nil; finishSkill(s) }
            return
        }
        skillT += dt
    }
    /// What a round of the needle earned you: the best and the total of the taps.
    private func finishSkill(_ s: Skill) {
        let best = s.got.max() ?? 0
        switch s.kind {
        case "fish": fishCatch(best, s.x, s.label.hasPrefix("Night"))
        case "dance":
            let steps = s.got.filter { $0 > 0 }.count
            cred += steps >= 3 ? 2 : 0
            float(steps == 4 ? "Every step on the beat. The caller pointed you out" : (steps >= 3 ? "Boot-scootin'. Mostly on the beat" : "Turned left when everyone turned right"), s.x, steps >= 3 ? GOLD : CREAM)
        case "karaoke":
            let total = s.got.reduce(0, +)
            cred += total >= 5 ? 3 : (total >= 3 ? 1 : 0)
            float(total >= 5 ? "Standing ovation. Somebody bought you a beer" : (total >= 3 ? "You sang. People clapped" : "You sang. The bartender winced"), s.x, total >= 5 ? GOLD : CREAM)
        case "bingo":
            let dabbed = s.got.filter { $0 > 0 }.count
            if dabbed == 4 && Double.random(in: 0..<1) < 0.6 { let w = Int(rnd(20, 60)); money += Double(w); float("BINGO! The pot: +\(w)", s.x, GOLD); events.append(5) }
            else { float(dabbed < 4 ? "Missed a number. The lady next to you won" : ["One number away. Twice", "B-12, and the whole room groans"][day % 2], s.x, CREAM) }
        case "cornhole":
            let pts = s.got.reduce(0) { $0 + ($1 == 2 ? 3 : $1) }
            if pts >= 7 { cred += 2; float("\(pts) points. You and your partner take the board", s.x, GOLD) }
            else { float("\(pts) points. Beaten by a couple who play every night", s.x, CREAM) }
        case "detect": detectDig(best, s.x)
        case "pickle":
            let returned = s.got.filter { $0 > 0 }.count
            let won = returned >= 4
            if won { cred += 1 }
            float(won ? ["Won a game of doubles", "Took a set off the regulars", "A dink shot nobody saw coming"][day % 3] : ["Lost to two retirees from Minnesota", "Kitchen-line fault. Again", "A long rally, then into the net"][day % 3], s.x, won ? GOLD : CREAM)
        case "wrap":
            let total = s.got.reduce(0, +)
            jewelVals.append(max(5, xv("wrapV") + (total - 3) * 5))
            float(total >= 6 ? "+1 pendant. Flawless wraps, a showpiece" : (total >= 3 ? "+1 pendant" : "+1 pendant, a little lumpy"), s.x, total >= 6 ? GOLD : CREAM)
        case "geode":
            let inside = ["sparkling white calcite", "a lining of blue-gray chalcedony", "little amethyst points", "black calcite crystals"][Int.random(in: 0..<4)]
            let v = xv("geodeV")
            if best == 2 { rockVals.append(v * 3 / 2); float("Two perfect halves, a matched pair: " + inside, s.x, GOLD); cred += 1 }
            else if best == 1 { rockVals.append(v); float("Cracked open: " + inside, s.x, GOLD) }
            else { rockVals.append(v / 2); float("Shattered. A few good pieces of " + inside, s.x, CREAM) }
        default: break
        }
    }
    /// Places start dark on the map until somebody tells you about them. The town and the camps nearby are known from the start.
    func known(_ a: Int) -> Bool {
        return xv("kinit") == 0 || a < 9 || xv("k\(a)") == 1 || a == area.rawValue || a == rigArea.rawValue || inPast
    }
    var knownCount: Int { return AREAS.indices.filter { known($0) }.count }
    /// Word of mouth: a neighbor, the board, a fire, a job. Nearer places come up first.
    func discover(_ who: String, _ chance: Double) {
        if Double.random(in: 0..<1) > chance { return }
        let hidden = AREAS.indices.filter { !known($0) }.sorted { milesBetween(.ltva, Area(rawValue: $0) ?? .ltva) < milesBetween(.ltva, Area(rawValue: $1) ?? .ltva) }
        if hidden.isEmpty { return }
        let a = hidden[Int.random(in: 0..<min(3, hidden.count))]
        ext["k\(a)"] = 1
        hintT = 0
        hint("disc\(a)", who + " told you about " + AREAS[a].name + ": " + AREAS[a].sub + ". It's on your map now.")
        float("New place on your map", px, GOLD)
        events.append(5)
    }
    /// hours since the season began, for things that come back after a few hours
    var hourStamp: Int { return day * 24 + Int(hour()) }
    var kissT = 0.0
    var popFreeze = false
    var zooShow = false
    var clockFreeze = false               // screenshots only

    /// The clock: 7 AM at first light (0), 6 PM at dusk (0.66), and 7 AM again at 1.
    func hour() -> Double {
        return dayT < 0.66 ? 7 + dayT / 0.66 * 11 : (18 + (dayT - 0.66) / 0.34 * 13).truncatingRemainder(dividingBy: 24)
    }
    func clockText() -> String {
        let h = hour(), hh = Int(h), mm = Int((h - Double(hh)) * 60) / 10 * 10
        return "\(hh % 12 == 0 ? 12 : hh % 12):" + String(format: "%02d", mm) + (hh < 12 ? " AM" : " PM")
    }
    /// Quiet hours: 10 PM to 6 AM.
    var quietHours: Bool { let h = hour(); return h >= 22 || h < 6 }
    var waresDay = -1

    // cinematics: a list of shots, four seconds each, with a caption for each
    var cineShots: [Int] = []
    var cineCaps: [String] = []
    var cineT = 0.0
    var inCine: Bool { return !cineShots.isEmpty }
    var cineFreeze = false
    // the drive between places: a side-on run down the highway (or the trail)
    struct Car { var x: Double; var lane: Int; var kind: Int; var v: Double }
    var driving = false
    // the off-road run: a side-by-side on the dirt, hold for gas, let go to brake
    var offroad = false
    var offX = 0.0, offLen = 2400.0, offV = 60.0, offY = 0.0, offVY = 0.0, offVG = 0.0, offRot = 0.0, offSeed = 0.0
    var offOnX = 900.0, offOnBrand = 0
    // mountain trails at Dome Rock: 1 the Dome Rock Trail (on foot), 2 the Ridgeline Jeep Trail (on foot or riding)
    var trailMode = 0, trailHike = false, trailQuartz: [Double] = [], trailGot: Set<Int> = [], trailWalkPh = 0.0
    var canRideTrail: Bool { return toy == 2 || toy == 3 || toy >= 5 ? (onToy || (toyHere && !inRig)) : false }
    // on the trail: a stretch of deep sand in a wash, and a desert tortoise out on the road once a run
    var offSandX = 0.0, offTortX = 0.0, offTortState = 0, offTortWait = 0.0, offTortGone = 0.0
    var offAir = false, offAirT = 0.0, offHits = 0, offJumps = 0, offMsg = "", offMsgT = 0.0, offRockN = -1
    var driveTo: Area = .ltva
    var driveMiles = 0.0, driveLeft = 0.0, driveSecs = 10.0
    var driveLane = 1, driveLaneY = 1.0, driveSpeed = 0.0, driveScroll = 0.0
    var driveCars: [Car] = []
    var driveNext = 2.0, driveBump = 0.0, driveLen = 60.0
    var driveVeh = 0, driveDirt = false, driveFreeze = false, driveTow = false
    // a party at your camp: the neighbors stay till late
    var partyDay = -1, partyArea: Area = .ltva, partyX = 0.0, partyT = 0.0
    // something on the shoulder worth pulling over for: 0 a broken-down van, 1 a free pile
    var stopX = -999.0, stopKind = 0, stopDone = false, stopMsg = "", stopMsgT = 0.0
    let SHOT = 4.2

    // the map
    var mapOpen = false
    // fast cutscenes: two and a half seconds of letterbox, the camera sweeping along the place, a caption
    var quickT = -1.0, quickCap = "", quickSub = "", quickFrom = 0.0, quickTo = 0.0
    let QUICK = 2.6
    var quickCam: Double { let u = clampD(quickT / QUICK, 0, 1); let e = u * u * (3 - 2 * u); return clampD(quickFrom + (quickTo - quickFrom) * e, 0, max(0, WORLD - W / ZOOM)) }
    func quickCut(_ key: String, _ cap: String, _ sub: String) {
        if shown.contains("qc" + key) || previewing { return }
        shown.insert("qc" + key)
        quickCap = cap; quickSub = sub
        let mid = clampD(px - W / ZOOM / 2, 0, max(0, WORLD - W / ZOOM))
        quickFrom = mid - 220; quickTo = mid
        quickT = 0
    }
    // the town from above: Main Street, the freeway and Tyson Wells, to tap and travel around town
    var townOpen = false, townCenter = 0.0, townAnim = -1.0, townFrom = 0.0, townTo = 0.0, townToArea: Area = .main
    var inTown: Bool { return (area == .main || area == .tyson) && !inPast }
    /// Where each Main Street place sits: north (1) or south (-1) of the road, from the real addresses.
    func townSide(_ name: String) -> Double {
        let south = ["CARL'S SR.", "CO-PILOT TRAVEL CENTER", "BIG MARKET", "Q VIEW RV PARK", "HOLIDAY PALMS RV PARK", "SILLY AL'S PIZZA", "PATTIE'S RV PARK & PROPANE", "HAPPY VALLEY PHARMACY", "CAMEL SCULPTURE", "USED RIGS", "RIDES FOR SALE"]
        return south.contains(name) ? -1 : 1
    }
    func openTown() {
        townOpen = true
        townAnim = -1
        townCenter = area == .main ? px : 2400
        events.append(3)
        hint("town", "Quartzsite from above. Tap a place to head there; the arrows slide the map along Main Street.")
    }
    func townGo(_ toX: Double, _ toArea: Area) {
        townFrom = area == .main ? px : 2400
        townTo = toArea == .main ? toX : 2470
        townToArea = toArea
        townAnim = 0
        events.append(3)
    }
    private func townStep(_ dt: Double) {
        if townAnim < 0 { return }
        let dist = abs(townTo - townFrom)
        townAnim += dt / max(0.5, min(1.8, dist / 1400))
        if townAnim < 1 { return }
        townAnim = -1
        townOpen = false
        if townToArea != area { go(townToArea); return }
        // a short hop along Main: you, and whatever you're driving or riding, end up there
        dayT = min(0.98, dayT + min(0.02, dist / max(1, WORLD) * 0.03))
        px = clampD(townTo, 30, WORLD - 30)
        vx = 0; moveTarget = nil
        if inRig { rigX = px } else if onToy { toyX = px }
        cam = clampD(px - W / ZOOM / 2, 0, max(0, WORLD - W / ZOOM))
        arriveT = 2
    }
    var mapMsg = ""
    var mapMsgT = 0.0

    var hintText = ""
    var hintT = 0.0
    var arriveT = 0.0
    var shown: Set<String> = []

    // MARK: text, hints, calendar

    func text(_ s: String, _ x: Double, _ y: Double, _ size: Double, _ col: Col, align: Int = 0, bold: Bool = false, wrap: Double = 0, plate: Bool = false) {
        texts.append(TextItem(s: s, x: x, y: y, size: size, col: col, align: align, bold: bold, wrap: wrap, plate: plate))
    }
    func float(_ s: String, _ x: Double, _ col: Col) {
        floaters.append(Floater(s: s, x: x, y: GY - 34, t: 0, col: col))
    }
    func hint(_ key: String, _ s: String) {
        if shown.contains(key) { return }
        shown.insert(key)
        hintText = s
        hintT = 8
    }
    func areaName(_ a: Area) -> String { return AREAS[a.rawValue].name }
    /// A full-screen card is up and the day stands still.
    var overlay: Bool { return quickT >= 0 || townOpen || mapOpen || browseOpen || seasonCard || ended || inCine || driving || phoneOpen || tourOpen || mineOpen || boardOpen || alsOpen || customOpen || poolOpen || skill != nil || choice != nil }
    var tourOpen = false, tourBus = 0
    var boardOpen = false
    var petT = -99.0                      // when you last petted the dog
    var petDay = -1

    /// 0 Sunday ... 6 Saturday.
    var weekday: Int { return (START_WEEKDAY + day - 1) % 7 }
    /// The Desert Bar keeps winter weekend hours, noon to sunset.
    var barOpen: Bool { return (weekday == 0 || weekday == 6) && hour() >= 12 && hour() < 18 }

    /// The next event on the calendar, for the board.
    func nextEvent() -> EventDef? {
        return EVENTS.enumerated().filter { $0.offset != EV_PAN && $0.element.start > day }.min(by: { $0.element.start < $1.element.start })?.element
    }
    // inside the Gold Eye: you walk the drift with a lantern, and what's in there is found by walking up to it
    var mineX = 6.0, mineY = 0.0, mineVX = 0.0, mineVY = 0.0, mineGround = true, mineClimb = false, mineFallFrom = 0.0
    var mineGot: Set<Int> = [], mineMax = 0.0, mineFace = 1.0, mineWalkPh = 0.0, mineHurtT = 0.0
    var mineHeld: Set<Int> = [], mineJumpQ = false, mineGoal: (Double, Double)? = nil, mineBroke = false, mineCrumbleT = 0.0, mineShake = 0.0
    let MINE_S = 1.6
    // The Gold Eye, cut away side on, y down from the portal floor. Four levels, each a little more broken than the last.
    /// Rooms hacked out of the rock: x0, y0, x1, y1.
    let MINE_ROOMS: [[Double]] = [[-30, -46, 420, 0], [300, -4, 330, 60], [350, -4, 372, 60], [200, 14, 480, 60], [470, 40, 720, 95],
                                  [600, 92, 640, 150], [690, 92, 712, 150], [420, 104, 720, 150], [470, 146, 495, 230], [430, 146, 452, 230],
                                  [300, 184, 560, 230], [300, 158, 390, 190]]
    /// What you can stand on, as line segments x0, y0, x1, y1. One-way: you can jump up through them from below.
    let MINE_FLOORS: [[Double]] = [[-90, 0, 150, 0], [150, 0, 170, -7], [170, -7, 190, 0], [190, 0, 300, 0], [330, 0, 420, 0],
                                   [200, 60, 470, 60], [470, 60, 540, 95], [540, 95, 600, 95], [600, 95, 640, 95], [640, 95, 712, 95], [648, 70, 692, 70],
                                   [420, 150, 470, 150], [495, 150, 720, 150], [300, 200, 340, 230], [340, 230, 560, 230]]
    /// The rotten planks over the winze: they hold you for a moment, then they don't.
    let MINE_CRUMBLE = 8
    /// Rock walls you can't walk through: x, top, bottom.
    let MINE_WALLS: [[Double]] = [[420, -46, 0], [200, 14, 60], [720, 40, 150], [420, 104, 150], [300, 158, 230], [560, 184, 230]]
    /// Ladders and a rope: x, top, bottom, 0 ladder / 1 rope.
    let MINE_LADDERS: [[Double]] = [[361, 0, 60, 0], [701, 95, 150, 0], [441, 150, 230, 1]]
    /// 0 the quartz vein, 1 the lantern on its ledge, 2 the ore cart, 3 the bottom of the stope.
    let MINE_FINDS: [[Double]] = [[112, 0], [670, 70], [560, 150], [352, 230]]
    var mineCamX: Double { return max(-90, mineX - W * 0.42 / MINE_S) }
    var mineCamY: Double { return mineY - H * 0.66 / MINE_S }
    var mineOpen = false, mineFind = 0, mineText = ""   // inside the Gold Eye: 0 specimen, 1 lantern, 2 gold, 3 bats
    // your page, on your phone
    struct PagePost { var text: String; var day: Int; var likes: Int; var comments: Int }
    var phoneOpen = false
    var tomorrow = 0                      // the forecast for tomorrow

    /// New Year's Eve: fireworks over town from 11:30 to 12:30.
    var fireworks: Bool { return phase == .play && day == 4 && dayT > 0.8 && dayT < 0.835 }
    /// Holiday lights stay up through Three Kings Day, January 6.
    var holidays: Bool { return day <= 10 }

    /// Who's around today: the same faces, rotating through the week.
    func neighbor(_ salt: Int) -> (String, String) {
        return NEIGHBORS[(day + salt * 3 + area.rawValue * 5) % NEIGHBORS.count]
    }
    var phoneTab = 0                      // 0 your page, 1 goals

    /// Things worth doing in a Quartzsite life, checked off as you go.
    /// The winter so far, for the log on your phone.
    func winterLog() -> [(String, String)] {
        let fishBest = xv("bigfish") > 0 ? String(format: "%.1f lb", Double(xv("bigfish")) / 10) : "none yet"
        return [
            ("Places you know", "\(knownCount) of \(AREAS.count)"),
            ("Places you've been", "\(AREAS.indices.filter { xv("v\($0)") == 1 }.count) of \(AREAS.count)"),
            ("Sights seen this winter", "\(xv("sights\(year)"))"),
            ("Favors for neighbors", "\(xv("helped"))"),
            ("Fish caught", "\(xv("fishcaught"))  ·  best \(fishBest)"),
            ("Kinds of fish", "\((0..<8).filter { xv("fk\($0)") == 1 }.count) of 8"),
            ("Pendants wrapped", "\(xv("wraps"))"),
            ("Cabochons polished", "\(xv("cabs"))"),
            ("Show sales", "\(xv("sold"))"),
            ("Wildlife photos", "\(xv("wildpics"))"),
            ("Painted rocks left at Celia's", "\(xv("rocksLeft"))"),
            ("Given to the food bank", "\(xv("given"))"),
            ("Lost dog", xv("dogQ\(year)") == 3 ? "Biscuit's home" : (xv("dogQ\(year)") > 0 ? "still looking" : "-")),
            ("The old map", xv("mapQ\(year)") == 2 ? "found the stash" : (xv("mapQ\(year)") == 1 ? "X marks the spot" : "-")),
            ("Trash packed out", "\(xv("junk"))"),
            ("Meals packed", "\(xv("pantry"))"),
            ("Season", "\(year)  ·  " + dateText(day))
        ]
    }
    func goals() -> [(String, Bool)] {
        return [
            ("Start your page at the Computer Corner", page),
            ("Reach 1,000 followers and get paid", followers >= 1000),
            ("Sell at a show booth", stats[4] > 0),
            ("Throw a party for the neighbors", stats[7] > 0 || partyDay >= 0),
            ("Visit all \(CAMELS) camel sculptures", camels.count >= CAMELS),
            ("Put solar on your rig", panels > 0),
            ("Trade up to a bigger rig", rig.rawValue > START_RIGS[min(pickRig, START_RIGS.count - 1)].rawValue),
            ("Start a business at Town Hall", business > 0),
            ("Adopt a dog from the dog park", hasDog),
            ("Go back in time and fill 10 field notes", fieldNotes.count >= 10),
            ("Save 5,000 coins", money >= 5000),
            ("Get a year-round RV site or a house", resident || house)
        ]
    }

    /// Highs and lows for the day: mild winter days, cold nights, warming into March.
    func temps(_ w: Int, _ d: Int) -> (Int, Int) {
        let base = d < 35 ? (66, 40) : (d < 63 ? (70, 43) : (77, 50))
        let adj = w == 3 ? -7 : (w == 2 ? -3 : (w == 1 ? -1 : 0))
        return (base.0 + adj, base.1 + (w >= 2 ? 4 : 0))
    }
    func weatherName(_ w: Int) -> String { return ["Sunny", "Windy", "Cloudy", "Rain"][max(0, min(3, w))] }
    var openURL: String? = nil            // the app opens this (feedback email)

    /// A morning visit: most days a neighbor wanders over with coffee.
    var neighborVisit: Bool {
        return phase == .play && rigHere && dayT > 0.02 && dayT < 0.25 && !seen.contains(27) && hashN(Double(day) * 3.7 + 0.2) < 0.6
    }

    /// An email to the developer, with the build and where you are filled in.
    func feedback() {
        let build = Bundle.main.infoDictionary?["CFBundleVersion"] as? String ?? "?"
        let body = "Build \(build) · \(dateText(day)) · \(areaName(area))\n\nWhat happened, or what's not right about Quartzsite:\n\n"
        let enc = body.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? ""
        openURL = "mailto:bward916@gmail.com?subject=Quartzsite%20Winter%20beta%20feedback&body=" + enc
        events.append(3)
    }
    var posts: [PagePost] = []
    var pagePay = 0                       // what the page paid this morning

    /// What's going on right where you stand, for a photo.
    func photoSubject() -> (String, Int) {
        let ev: Int? = area == .tyson ? tysonShow() : (area == .skoolie && on(EV_SKOOL) ? EV_SKOOL : (area == .roadrunner && on(EV_QFEST) ? EV_QFEST : (area == .main ? [EV_PARADE, EV_RTR, EV_WESTERN].first(where: { on($0) }) : nil)))
        if let e = ev { return ("at the " + EVENTS[e].name, 40) }
        if let sp = spots.first(where: { ($0.kind == .landmark || $0.kind == .camel || $0.kind == .panorama) && abs($0.x - px) < 120 }) { return ("at " + niceName(sp.name), 25) }
        if partyDay == day && partyArea == area && dayT > 0.5 { return ("from our party at camp", 30) }
        if dayT > 0.73 && dayT < 0.95 { return ("of the stars over " + areaName(area), 18) }
        if dayT > 0.6 && dayT <= 0.73 { return ("of the sunset at " + areaName(area), 22) }
        return ("from " + areaName(area), 8)
    }
    func postPhoto() {
        if inPast { float("No signal for another thousand years", px, CREAM); return }
        if seen.contains(26) { return }
        seen.insert(26)
        let s = photoSubject()
        post("a photo " + s.0, s.1)
        events.append(1)
    }
    func on(_ e: Int) -> Bool { return day >= EVENTS[e].start && day <= EVENTS[e].end }
    /// Which Tyson Wells show is running today, if any.
    func tysonShow() -> Int? {
        for e in [EV_GEM, EV_SELL, EV_CRAFT] where on(e) { return e }
        return nil
    }
    /// The next of these events still to come, as "Name, when".
    func nextOf(_ ids: [Int]) -> String {
        var best = -1
        for e in ids where EVENTS[e].start > day && (best < 0 || EVENTS[e].start < EVENTS[best].start) { best = e }
        return best < 0 ? "Done for this season" : EVENTS[best].name + ", " + EVENTS[best].when
    }

    // MARK: starting

    func tap(_ x: Double, _ y: Double) {
        var id = -1
        for h in hits where x >= h.x && x <= h.x + h.w && y >= h.y && y <= h.y + h.h { id = h.id }
        if quickT >= 0 && phase == .play { quickT = -1; return }
        switch phase {
        case .title:
            if rulesOpen {
                if id == 84 { events.append(10) } else { rulesOpen = false }
                events.append(3)
                return
            }
            if previewOpen {
                if id >= 200 && id < 200 + PREVIEWS.count { startPreview(id - 200) } else { previewOpen = false }
                events.append(3)
                return
            }
            if id == 83 { rulesOpen = true; events.append(3); return }
            if id == 88 { previewOpen = true; events.append(3); return }
            if id == 69 { feedback(); return }
            if id == 2 || !hasSave { phase = .pick } else if id == 1 { phase = .play; arriveT = 4.5 } else { return }
            events.append(3)
        case .pick:
            if id == 0 { life = .nomad }
            if id == 1 { life = .rver }
            if id >= 10 && id <= 12 { pickRig = id - 10 }
            if id >= 20 && id <= 23 { look = id - 20 }
            if id == 99 { begin() }
            if id >= 0 { events.append(3) }
        case .play:
            if skill != nil { skillTap(); return }
            if choice != nil { if id >= 910 && id < 914 { choose(id - 910) }; return }
            if id >= 920 && id <= 926 && !overlay && !inRig { snapWild(id - 920); return }
            if previewing && id == 86 { endPreview(); events.append(3); return }
            if inCine {
                // a tap skips ahead to the last shot, a second tap ends it
                if cineT < Double(cineShots.count - 1) * SHOT { cineT = Double(cineShots.count - 1) * SHOT } else { cineShots = [] }
                return
            }
            if driving {
                if id == 65 { driveLeft = 0; driving = false; offroad = false; trailMode = 0; trailHike = false; if inRig && rig != .tent { toggleRig() }; shown.insert("drive"); events.append(3); return }
                if id == 66 && !stopDone { pullOver(); return }
                if driveDirt || offroad { return }
                let lane = y < GY ? 0 : 1
                if lane != driveLane { driveLane = lane; events.append(3) }
                return
            }
            if ended {
                if id == 82 { hasSave = false; ended = false; phase = .pick }
                return
            }
            if seasonCard {
                if id == 80 { newSeason(stay: false) }
                if id == 81 && (resident || house) { newSeason(stay: true) }
                events.append(3)
                return
            }
            if customOpen {
                if id >= 310 && id < 318 { stripe = id - 310 } else if id >= 320 && id < 327 { flag = id - 320 } else if id != 62 { customOpen = false }
                events.append(3)
                return
            }
            if poolOpen { return }
            if alsOpen {
                if id == 58 { playPool() } else if id >= 340 && id < 343 { orderAl(id - 340) } else if id != 62 { alsOpen = false }
                events.append(3)
                return
            }
            if tourOpen { tourOpen = false; events.append(3); return }
            if mineOpen {
                if id == 360 { mineOpen = false; mineHeld = [] }
                events.append(3); return
            }
            if boardOpen { boardOpen = false; events.append(3); return }
            if phoneOpen {
                if id == 68 { postPhoto() }
                else if id == 72 { phoneTab = 0; events.append(3) }
                else if id == 73 { phoneTab = 1; events.append(3) }
                else if id == 74 { phoneTab = 2; events.append(3) }
                else { phoneOpen = false; events.append(3) }
                return
            }
            if browseOpen {
                if id >= 100 && id < 100 + wares.count { haggle(id - 100) }
                else if id >= 90 && id < 90 + wares.count { buyWare(id - 90) } else if id == 89 || id < 0 { browseOpen = false }
                events.append(3)
                return
            }
            if townOpen {
                if townAnim >= 0 { return }
                let mainSpots = AREAS[Area.main.rawValue].spots
                if id == 382 { townOpen = false }
                else if id == 380 { townCenter = max(1100, townCenter - 1500) }
                else if id == 381 { townCenter = min(AREAS[Area.main.rawValue].w - 1100, townCenter + 1500) }
                else if id == 399 { townGo(0, .tyson) }
                else if id >= 400 && id < 400 + mainSpots.count { townGo(mainSpots[id - 400].x, .main) }
                events.append(3)
                return
            }
            if mapOpen {
                #if DEBUG
                if id == 64 { testWeek(); return }
                #endif
                if id == 85 { timeTravel(era == 1 ? 0 : 1); return }
                if id == 57 { timeTravel(era == 2 ? 0 : 2); return }
                if id == 305 { timeTravel(era == 3 ? 0 : 3); return }
                if id >= 300 && id < 304 { mapQuad = id - 300; events.append(3); return }
                if id == 304 && !inPast {
                    mapQuad = -1
                    if area != .dome { go(.dome) }
                    if area == .dome && !inRig {
                        mapOpen = false
                        px = 2720
                        if onToy { toyX = px }
                    }
                    hint("nugget", "Gold Nugget Road runs east from Dome Rock, past the cleanup: mines, a stone cabin, a wash to detect")
                    events.append(3)
                    return
                }
                if id == 55 { mapQuad = -1; events.append(3); return }
                if id == 54 { backToCamp(); events.append(3); return }
                if id >= 70 && id < 70 + AREAS.count { mapQuad = -1; go(Area(rawValue: id - 70) ?? area) } else if id == 61 || id < 0 { mapOpen = false }
                events.append(3)
                return
            }
            if id == 56 && !inPast { refund(); alsOpen = true; events.append(3); return }
            if id == 59 && rigHere && !inRig { refund(); customOpen = true; events.append(3); return }
            if id == 50 { shown.insert("rigUsed"); toggleRig() }
            if id == 51 {
                // tapped from a way off: walk over and climb on when you get there
                if !onToy && !inRig && toy >= 0 && toyHere && abs(px - toyX) >= TOYS[toy].len / 2 + 18 { moveTarget = toyX; wantRide = true; return }
                shown.insert("toyUsed"); toggleToy()
            }
            if id == 53, let b = spots.firstIndex(where: { $0.kind == .board && abs($0.x - px) < 60 }) {
                _ = b
                refund(); shown.insert("boardUsed"); boardOpen = true; events.append(3)
                return
            }
            if id == 60 { openMap() }
            if id == 383 && inTown { openTown(); return }
            if id == 52 { openBrowse() }
            if id == 63 { muted = !muted }
            if id == 69 { refund(); feedback(); return }
            if id == 76 && hasDog {
                petT = time
                events.append(5)
                if petDay != day {
                    petDay = day
                    health = min(100, health + 4)
                    float(dogCholla ? "Careful. Comb that cholla out at camp" : ["Good dog.", "Best dog in Quartzsite.", "Who's a good dog?"][day % 3], px, CREAM)
                }
                return
            }
            if id == 67 { refund(); phoneOpen = true; events.append(3); hint("phone", "Your page. Post one photo a day from wherever you are: events, landmarks, sunsets and starry nights reach the most people.") }
        }
    }

    func begin() {
        rig = START_RIGS[pickRig]
        money = START_CASH[pickRig] + (life == .rver ? 100 : 0)
        cred = life == .nomad ? 5 : 0
        seasonStartCred = cred; seasonBegan = Date().timeIntervalSince1970
        stats = [Int(money), 0, cred, 0, 0, 0, 0, 0]
        health = 100; day = 1; dayT = 0.12
        wood = 0; rockVals = []; odd = 0; jewelVals = []; panels = 0
        area = .ltva; rigArea = .ltva
        px = 1260; rigX = 1150; rigFace = 1; inRig = false; vx = 0
        // your first ride: nomads pedal, snowbirds bring the side-by-side
        toy = life == .nomad ? 0 : 5; toyArea = .ltva; toyX = 1215; onToy = false
        detector = false; permitDays = 14; campDays = 0; business = 0; adDays = 0; page = false; seen = []; boothDay = 0
        active = -1; ringSpot = -1; ringProg = 0; ringPaid = 0
        mapOpen = false
        browseOpen = false; seasonCard = false; ended = false
        age = life == .nomad ? 31 : 61
        year = 1; resident = false; house = false; upgrades = []; followers = 0; camels = []; hasDog = false; dogCholla = false; weather = 0; afterRain = 0
        shown = []
        ext = ["kinit": 1]
        floaters = []
        phase = .play
        arriveT = 4.5
        cineShots = [0, 1, 2, 3]
        cineCaps = ["I-10, Arizona. Exit 17.", "Every winter, the desert fills up.", "Snowbirds, nomads, skoolies and rockhounds.", "Your first winter · " + dateText(1)]
        cineT = 0
        hint("start", "Walk with the pad in the bottom-left corner. Stand by a glowing spot and hold the HOLD button to fill its ring. Let go early and your money comes back. Tap your " + (life == .nomad ? "bike" : "side-by-side") + " to ride; it's much faster than walking. Tap MAP to go somewhere else.")
    }

    func toggleRig() {
        if inRig {
            inRig = false
            px = rigX + rigFace * (RIGS[rig.rawValue].len / 2 + 8)
            face = rigFace
            vx = 0
        } else if rigArea != area {
            return
        } else if rig == .tent {
            hint("tent", "A tent stays put. Trade up at Used Rigs on Main Street and you can drive.")
        } else if abs(px - rigX) < RIGS[rig.rawValue].len / 2 + 22 {
            refund()
            if onToy { onToy = false; toyX = px }
            inRig = true
            vx = 0
            hint("drive", "You're behind the wheel. Open the map to drive somewhere, or pull up to the dump station. Tap the rig to get out.")
        }
        events.append(3)
    }

    func toggleToy() {
        if inRig || toy < 0 || toyArea != area { return }
        if onToy {
            onToy = false
            toyX = px
        } else if abs(px - toyX) < TOYS[toy].len / 2 + 18 {
            onToy = true
            px = toyX
            vx = 0
            hint("ride", "You can still stop at places while you ride. Open the map to ride to another place.")
        }
        events.append(3)
    }

    /// Something worth sharing. With a page, it brings followers (twice as many with Starlink).
    func post(_ what: String, _ reach: Int) {
        if !page { return }
        let n = reach * (upgrades.contains(UP_STARLINK) ? 2 : 1) + cred / 4
        let before = followers
        followers += n
        posts.insert(PagePost(text: what, day: day, likes: n * 3 + Int.random(in: 0...12) + followers / 80, comments: n / 3 + Int.random(in: 0...4)), at: 0)
        if posts.count > 12 { posts.removeLast() }
        float("Posted: " + what + "  +\(n) followers", px, Col(0x8ab4f8))
        if before < 1000 && followers >= 1000 {
            hintT = 0
            hint("monetize", "1,000 followers. Your page is monetized now and pays every morning.")
        }
    }
    func followersText() -> String {
        return followers >= 1000 ? String(format: "%.1fk", Double(followers) / 1000) : "\(followers)"
    }

    /// How far the ground rises above the road line at x (negative is up). Only Pipeline Trail is rough,
    /// and it flattens out around the places you stop.
    func ground(_ x: Double) -> Double {
        if area != .trail { return 0 }
        var flat = 1.0
        for sp in spots { flat = min(flat, clampD((abs(x - sp.x) - 40) / 60, 0, 1)) }
        if x < 260 { flat = min(flat, clampD((x - 160) / 100, 0, 1)) }
        let h = 5 + 4 * sin(x * 0.021) + 2.5 * sin(x * 0.057 + 1.3)
        return -max(0, h) * flat
    }
    func slope(_ x: Double) -> Double { return atan((ground(x + 4) - ground(x - 4)) / 8) }

    /// Where the burro herd is grazing right now, in world pixels (the drawing uses the same).
    func herdX() -> Double { return (time * 4 + 340).truncatingRemainder(dividingBy: WORLD + 400) - 200 + 39 }

    // MARK: getting around

    func openMap() {
        refund()
        mapOpen = true
        if knownCount < AREAS.count && !inPast { hint("mapdark", "Gray smudges on the map are places you haven't heard of yet. Coffee with neighbors, nights at their fires, favors, odd jobs and the board: word gets around.") }
        mapMsg = ""
        hint("map", "Pick a place. You go in whatever you're in: your rig, your ride, or on foot by the Camel Express dial-a-ride.")
    }

    /// How you would get from here to there right now.
    func trip(_ to: Area) -> Trip {
        if to == area { return Trip(ok: false, cost: 0, how: "You're here") }
        if inPast { return Trip(ok: true, cost: 0, how: "Walk the old trails") }
        let mi = milesBetween(area, to)
        if to == .trail || area == .trail {
            if inRig || (onToy && toy == 4) { return Trip(ok: false, cost: 0, how: "Too rough. Take a side-by-side or bike") }
            if onToy { return Trip(ok: true, cost: 0, how: "Ride the trail") }
            let next = to == .trail ? area : to
            if next == .ltva || next == .scaddan { return Trip(ok: true, cost: 0, how: "Hike the trail") }
            return Trip(ok: false, cost: 0, how: "Hike in from La Posa or Scaddan Wash")
        }
        if to == .dripping && !(onToy && (toy == 2 || toy == 3 || toy >= 5)) && !(toyHere && !onToy && !inRig && (toy == 2 || toy == 3 || toy >= 5)) {
            return Trip(ok: false, cost: 0, how: "4WD only: take a quad or side-by-side")
        }
        if inRig { return Trip(ok: true, cost: max(1, Int((mi * RIGS[rig.rawValue].perMile).rounded(.up))), how: "Drive the " + RIGS[rig.rawValue].name.lowercased()) }
        if onToy {
            let t = TOYS[toy]
            if !(t.range > 0 && mi > t.range) { return Trip(ok: true, cost: Int((mi * t.perMile).rounded(.up)), how: "Ride the " + t.name.lowercased()) }
            // too far for this ride: leave it here and go the way you would on foot
        }
        if toyFor(to) { let t = TOYS[toy]; return Trip(ok: true, cost: Int((mi * t.perMile).rounded(.up)), how: "Ride the " + t.name.lowercased()) }
        if rigFor(to) { return Trip(ok: true, cost: max(1, Int((mi * RIGS[rig.rawValue].perMile).rounded(.up))), how: "Drive the " + RIGS[rig.rawValue].name.lowercased()) }
        if to == .skoolie { return Trip(ok: true, cost: 3, how: "Ride out with a nomad convoy") }
        if [.crystal, .palms, .desertbar, .intaglios, .dripping, .castledome, .hauser, .midland, .bouse, .swansea, .cibola, .salome, .poston, .mulemtn, .havasu, .yuma, .parkerdam, .algodones, .blythe, .imperial, .glamis].contains(to) { return Trip(ok: false, cost: 0, how: "\(Int(mi)) miles out. You need wheels") }
        if area == .skoolie { return Trip(ok: true, cost: 0, how: "Ride back with a nomad family") }
        // broke is no reason to be stuck: everything in town is a walk away
        if money < 10 { return Trip(ok: true, cost: 0, how: "Walk it and save your coins") }
        return Trip(ok: true, cost: 2, how: "Camel Express dial-a-ride")
    }

    /// For testing: jump a week ahead to reach the January events quickly. Remove before release.
    private func testWeek() {
        for _ in 0..<7 where !seasonCard { dawn() }
        mapMsg = "Test: skipped to " + dateText(day)
        mapMsgT = 2.5
        if seasonCard { mapOpen = false }
    }

    /// A game of eight-ball in the back room at Silly Al's. Once a day; half the time you win the table.
    private func orderAl(_ k: Int) {
        let cost = [10, 8, 5][k]
        if seen.contains(47 + k) { mapMsg = ["One pie is plenty for today", "You've had your greens", "One beer. You're driving"][k]; mapMsgT = 2.5; return }
        if money < Double(cost) { mapMsg = "That's " + coinsText(cost); mapMsgT = 2.5; return }
        seen.insert(47 + k)
        money -= Double(cost)
        events.append(6)
        if k == 0 {
            health = min(100, health + 26)
            if !seen.contains(24) { seen.insert(24); cred += 1; post("pizza at Silly Al's", 15) }
            mapMsg = "Best pizza in town, hot out of the oven"
        } else if k == 1 {
            health = min(100, health + 20)
            mapMsg = "A big salad. You feel virtuous"
        } else {
            health = min(100, health + 6)
            mapMsg = "A cold one at the bar. The regulars nod"
        }
        mapMsgT = 3
    }
    private func playPool() {
        if seen.contains(42) { mapMsg = "One game a day. The table's taken"; mapMsgT = 2.5; return }
        if money < 5 { mapMsg = "A game is 5 coins"; mapMsgT = 2.5; return }
        seen.insert(42)
        money -= 5
        rackPool()
        poolOpen = true
    }
    /// Inside the mine you move with the same pad as outside, plus up and down on ladders and ropes, and JUMP.
    func mineIsJump(_ x: Double, _ y: Double) -> Bool {
        return (x - (W - safeR - 34)) * (x - (W - safeR - 34)) + (y - (H - 26)) * (y - (H - 26)) < 22 * 22
    }
    func minePoint(_ gx: Double, _ gy: Double) { mineGoal = (mineCamX + gx / MINE_S, mineCamY + gy / MINE_S) }
    private func mineFloorY(_ k: Int, _ x: Double) -> Double? {
        if k == MINE_CRUMBLE && mineBroke { return nil }
        let f = MINE_FLOORS[k]
        if x < f[0] || x > f[2] { return nil }
        return f[1] + (f[3] - f[1]) * (x - f[0]) / max(0.001, f[2] - f[0])
    }
    /// A ladder or rope you are close enough to grab.
    var mineLadder: Int? {
        return MINE_LADDERS.firstIndex { abs($0[0] - mineX) < 8 && mineY >= $0[1] - 1 && mineY <= $0[2] + 1 }
    }
    private func mineStep(_ dt0: Double) {
        let dt = min(dt0, 1.0 / 30)
        var left = false, right = false, up = false, down = false
        if let goal = mineGoal {
            let (tx, ty) = goal
            let lad = mineLadder.map { MINE_LADDERS[$0] }
            if mineClimb, let L = lad {
                // on a ladder: climb toward the touch, and step off at the end if it's off to one side
                if ty < mineY - 3 && mineY > L[1] { up = true } else if ty > mineY + 3 && mineY < L[2] { down = true }
                else if abs(tx - mineX) > 10 { mineGoal = (tx, mineY) } else { mineGoal = nil }
            } else if let L = lad, abs(tx - L[0]) < 30, abs(ty - mineY) > 16, (ty < mineY && mineY > L[1] + 0.5) || (ty > mineY && mineY < L[2] - 0.5) {
                if abs(L[0] - mineX) > 2 { if L[0] < mineX { left = true } else { right = true } }
                if ty < mineY { up = true } else { down = true }
            } else if abs(tx - mineX) > 2.5 {
                if tx < mineX { left = true } else { right = true }
            } else if mineGround { mineGoal = nil }
        }
        // the pad wins over any old touch goal
        if padX != 0 || padY != 0 {
            mineGoal = nil
            left = padX < 0; right = padX > 0; up = padY < 0; down = padY > 0
        }
        let jump = mineJumpQ
        mineJumpQ = false
        mineHurtT = max(0, mineHurtT - dt)
        mineShake = max(0, mineShake - dt * 3)
        var ax = 0.0
        if left { ax -= 1 }
        if right { ax += 1 }
        if ax != 0 { mineFace = ax }
        let speed = mineHurtT > 0 ? 34.0 : 58.0
        if mineClimb {
            // on a ladder or rope: up and down only, jump to let go
            guard let li = mineLadder else { mineClimb = false; mineGround = false; mineFallFrom = mineY; return }
            let L = MINE_LADDERS[li]
            mineX += (L[0] - mineX) * min(1, dt * 12)
            var vy = 0.0
            if up { vy -= L[3] == 1 ? 30 : 40 }
            if down { vy += 44 }
            mineY += vy * dt
            if vy != 0 { mineWalkPh += dt * 6 }
            if mineY <= L[1] { mineY = L[1]; mineClimb = false; mineGround = true; mineVY = 0 }
            else if mineY >= L[2] { mineY = L[2]; mineClimb = false; mineGround = true; mineVY = 0 }
            else if jump { mineClimb = false; mineGround = false; mineVY = -60; mineVX = ax * speed; mineFallFrom = mineY; events.append(15) }
            mineFinds()
            return
        }
        if let li = mineLadder, (up && mineY > MINE_LADDERS[li][1] + 0.5) || (down && mineY < MINE_LADDERS[li][2] - 0.5), mineGround || mineVY > -40 {
            mineClimb = true; mineVX = 0; mineVY = 0; mineGround = false
            return
        }
        mineVX += (ax * speed - mineVX) * min(1, dt * (mineGround ? 14 : 5))
        if jump && mineGround {
            mineVY = mineHurtT > 0 ? -150 : -190; mineGround = false; mineFallFrom = mineY; events.append(15)
        }
        // across, stopped by rock
        let oldX = mineX
        var nx = mineX + mineVX * dt
        for w in MINE_WALLS where mineY > w[1] + 1 && mineY - 20 < w[2] {
            if oldX <= w[0] - 4 && nx > w[0] - 4 { nx = w[0] - 4; mineVX = 0 }
            if oldX >= w[0] + 4 && nx < w[0] + 4 { nx = w[0] + 4; mineVX = 0 }
        }
        mineX = nx
        if mineGround {
            if abs(mineX - oldX) > 0.01 { mineWalkPh += dt * 7 }
            // follow the floor over bumps and down slopes; walk off an edge and you fall
            var best: Double? = nil
            for k in MINE_FLOORS.indices { if let fy = mineFloorY(k, mineX), abs(fy - mineY) < 6, best == nil || abs(fy - mineY) < abs(best! - mineY) { best = fy } }
            if let b = best { mineY = b } else { mineGround = false; mineFallFrom = mineY; mineVY = 0 }
            if !mineBroke, let fy = mineFloorY(MINE_CRUMBLE, mineX), abs(fy - mineY) < 0.5, mineGround {
                mineCrumbleT += dt
                if mineCrumbleT > 0.4 {
                    mineBroke = true; mineGround = false; mineFallFrom = mineY; mineShake = 1; events.append(14)
                    mineText = "The rotten planks give way under you!"
                }
            } else { mineCrumbleT = 0 }
        } else {
            mineVY = min(mineVY + 520 * dt, 360)
            let oy = mineY, ny = mineY + mineVY * dt
            var land: Double? = nil
            if mineVY > 0 {
                for k in MINE_FLOORS.indices { if let fy = mineFloorY(k, mineX), oy <= fy + 1, ny >= fy, land == nil || fy < land! { land = fy } }
            }
            if let l = land {
                mineY = l; mineGround = true; mineVY = 0
                let drop = l - mineFallFrom
                if drop > 64 {
                    let hurt = (drop - 56) * 0.3
                    health = max(1, health - hurt); mineHurtT = 1.8; mineShake = 0.8; events.append(13)
                    mineText = drop > 100 ? "A long fall onto broken rock. That hurt.  -\(Int(hurt)) health" : "Hard landing on the rubble. Easy does it.  -\(Int(hurt)) health"
                }
            } else {
                mineY = ny
                mineFallFrom = min(mineFallFrom, mineY)
            }
            if mineY > 400 { mineX = 6; mineY = 0; mineVY = 0; mineGround = true }
        }
        mineMax = max(mineMax, mineY)
        mineFinds()
        // walk back out through the portal
        if mineX < -40 && mineY < 1 { mineOpen = false; mineHeld = []; float("Back out in the sun", px, CREAM) }
    }
    private func mineFinds() {
        for (k, f) in MINE_FINDS.enumerated() where !mineGot.contains(k) && abs(mineX - f[0]) < 14 && abs(mineY - f[1]) < 14 {
            mineGot.insert(k)
            switch k {
            case 0:
                if rocks < packCap { let v = Int(rnd(25, 60)); rockVals.append(v); mineText = "A quartz vein in the wall. You chip out a specimen worth about \(v)."; events.append(5) }
                else { mineText = "A quartz vein in the wall, but your pack is full." }
            case 1:
                if odd < 3 { odd += 1; mineText = "An old carbide lantern on a timber ledge. Someone will want that.  +1 oddity"; events.append(5) }
                else { mineText = "An old carbide lantern on a timber ledge. You've got all the oddities you can carry." }
            case 2:
                if detector { let gd = Int(rnd(20, 60)); money += Double(gd); mineText = "Your detector sounds off in the old ore cart: a small nugget, \(gd) coins."; events.append(12) }
                else { mineText = "An ore cart, rusted to the rails. A metal detector might find something in it." }
            default:
                cred += 1; mineText = "The bottom of the stope: a cave-in, bats overhead, cold air from somewhere. Time to climb out.  +1 cred"; events.append(11)
            }
        }
    }
    func rackPool() {
        let t = poolRect, cy = t.y + t.h / 2, d = BALL_R * 2 + 0.3
        balls = [Ball(x: t.x + t.w * 0.25, y: cy, k: 0)]
        // a little triangle: one, two, then four with the eight in it
        let order = [1, 2, 3, 4, 7, 5, 6]
        var i = 0
        for (row, n) in [1, 2, 4].enumerated() {
            for j in 0..<n {
                let bx = t.x + t.w * 0.7 + Double(row) * d * 0.87
                let by = cy + (Double(j) - Double(n - 1) / 2) * d
                balls.append(Ball(x: bx, y: by, k: order[i])); i += 1
            }
        }
        poolShots = 12; poolMoving = false; poolDone = 0; poolAim = nil; poolSunk = []
        poolMsg = "Pull back from the white ball and let go. Sink the six, then the eight."; poolMsgT = 5
    }
    /// A finger on the table: press, drag back to aim and set power, lift to shoot.
    func poolTouch(_ x: Double, _ y: Double, _ ph: Int) {
        if ph == 0 {
            for h in hits where h.id == 350 && x >= h.x && x <= h.x + h.w && y >= h.y && y <= h.y + h.h {
                poolOpen = false; events.append(3); return
            }
            if poolDone != 0 { poolOpen = false; events.append(3); return }
        }
        if poolMoving || poolDone != 0 { poolAim = nil; return }
        if ph < 2 { poolAim = (x, y); return }
        guard let a = poolAim, !balls.isEmpty else { return }
        poolAim = nil
        let dx = balls[0].x - a.0, dy = balls[0].y - a.1, d = (dx * dx + dy * dy).squareRoot()
        if d < 8 { return }
        let p = min(d, 70) / 70 * 520
        balls[0].vx = dx / d * p; balls[0].vy = dy / d * p
        poolShots -= 1; poolMoving = true; poolSunk = []
        events.append(3)
    }
    private func poolStep(_ dt: Double) {
        if poolMsgT > 0 { poolMsgT -= dt }
        if !poolMoving { return }
        let t = poolRect, R = BALL_R
        let sub = 6, h = min(dt, 0.05) / Double(sub)
        for _ in 0..<sub {
            for i in balls.indices where !balls[i].inn {
                balls[i].x += balls[i].vx * h; balls[i].y += balls[i].vy * h
                let sp = (balls[i].vx * balls[i].vx + balls[i].vy * balls[i].vy).squareRoot()
                if sp > 0 { let ns = max(0, sp - 70 * h) * (1 - 0.5 * h); balls[i].vx *= ns / sp; balls[i].vy *= ns / sp }
                if pockets.contains(where: { ($0.0 - balls[i].x) * ($0.0 - balls[i].x) + ($0.1 - balls[i].y) * ($0.1 - balls[i].y) < 7.6 * 7.6 }) {
                    balls[i].inn = true; balls[i].vx = 0; balls[i].vy = 0; poolSunk.append(balls[i].k); events.append(5); continue
                }
                if balls[i].x < t.x + R { balls[i].x = t.x + R; balls[i].vx = abs(balls[i].vx) * 0.8 }
                if balls[i].x > t.x + t.w - R { balls[i].x = t.x + t.w - R; balls[i].vx = -abs(balls[i].vx) * 0.8 }
                if balls[i].y < t.y + R { balls[i].y = t.y + R; balls[i].vy = abs(balls[i].vy) * 0.8 }
                if balls[i].y > t.y + t.h - R { balls[i].y = t.y + t.h - R; balls[i].vy = -abs(balls[i].vy) * 0.8 }
            }
            for i in balls.indices where !balls[i].inn {
                for j in (i + 1)..<balls.count where !balls[j].inn {
                    let dx = balls[j].x - balls[i].x, dy = balls[j].y - balls[i].y
                    let d2 = dx * dx + dy * dy
                    if d2 >= 4 * R * R || d2 < 0.0001 { continue }
                    let d = d2.squareRoot(), nx = dx / d, ny = dy / d
                    let rel = (balls[i].vx - balls[j].vx) * nx + (balls[i].vy - balls[j].vy) * ny
                    if rel > 0 {
                        let im = rel * 0.96
                        balls[i].vx -= im * nx; balls[i].vy -= im * ny
                        balls[j].vx += im * nx; balls[j].vy += im * ny
                        if rel > 60 { events.append(3) }
                    }
                    let push = (2 * R - d) / 2
                    balls[i].x -= nx * push; balls[i].y -= ny * push; balls[j].x += nx * push; balls[j].y += ny * push
                }
            }
        }
        let still = balls.allSatisfy { $0.inn || ($0.vx * $0.vx + $0.vy * $0.vy) < 9 }
        if !still { return }
        for i in balls.indices { balls[i].vx = 0; balls[i].vy = 0 }
        poolMoving = false
        let colours = balls.filter { $0.k >= 1 && $0.k <= 6 && !$0.inn }.count
        let scratch = poolSunk.contains(0)
        if poolSunk.contains(7) {
            if colours == 0 && !scratch {
                poolDone = 1; money += 17; cred += 1; events.append(11)
                poolMsg = "You ran the table! 12 coins up, and the regulars noticed.  +1 cred"
            } else {
                poolDone = 2; poolMsg = colours > 0 ? "The eight went down early. Good game anyway." : "Scratched on the eight. Good game anyway."
            }
            poolMsgT = 99; return
        }
        if scratch {
            balls[0].inn = false
            let t2 = poolRect
            balls[0].x = t2.x + t2.w * 0.25; balls[0].y = t2.y + t2.h / 2
            while balls.dropFirst().contains(where: { !$0.inn && abs($0.x - balls[0].x) < 2 * R && abs($0.y - balls[0].y) < 2 * R }) { balls[0].y -= 2 * R }
            poolMsg = "Scratch. White ball back behind the line."; poolMsgT = 2
        } else if !poolSunk.isEmpty {
            poolMsg = colours == 0 ? "All six down. Now the eight." : "Nice. \(colours) to go."; poolMsgT = 2
        }
        if poolShots <= 0 { poolDone = 2; poolMsg = "Out of shots. The regulars buy you a root beer anyway."; poolMsgT = 99 }
    }

    /// Straight home: to the place your rig is parked, and to its door.
    private func backToCamp() {
        if inPast || inRig { return }
        if rigArea != area {
            go(rigArea)
            if area != rigArea { return }
        } else {
            mapOpen = false
        }
        if !onToy { px = clampD(rigX - 40, 30, WORLD - 30) } else { px = clampD(rigX - 70, 30, WORLD - 30); toyX = px }
        cam = clampD(px - W / ZOOM / 2, 0, max(0, WORLD - W / ZOOM))
    }

    /// On foot, but your rig is parked right here and the place is too far to walk: you take the rig.
    private func rigFor(_ to: Area) -> Bool {
        return !inRig && !onToy && !inPast && rigHere && rig != .tent && to != .trail && area != .trail && [Area.skoolie, .crystal, .palms, .desertbar, .intaglios].contains(to)
    }
    /// On foot with your ride parked right here: you take it, if it can make the trip.
    private func toyFor(_ to: Area) -> Bool {
        if inRig || onToy || inPast || !toyHere || toy < 0 || toy >= TOYS.count || rigFor(to) { return false }
        if (to == .trail || area == .trail) && toy == 4 { return false }
        let t = TOYS[toy]
        return !(t.range > 0 && milesBetween(area, to) > t.range)
    }
    private func go(_ to: Area) {
        if !known(to.rawValue) { mapMsg = "You haven't heard of this place yet. Ask around"; mapMsgT = 2.5; return }
        // broke and far out in the desert: somebody heading into town always has room
        if !inPast && money < 10 && (to == .main || to == .ltva) && milesBetween(area, to) > 6 {
            inRig = false; onToy = false; vx = 0
            mapOpen = false
            travel(to)
            hintT = 0
            hint("hitch\(day)", "Out of money and out in the desert: a rockhound heading into town gave you a ride. Your rig stays where you left it.")
            return
        }
        if rigFor(to) { inRig = true; px = rigX; vx = 0 }
        else if toyFor(to) { onToy = true; px = toyX; vx = 0 }
        else if onToy, to != .trail, area != .trail, TOYS[toy].range > 0, milesBetween(area, to) > TOYS[toy].range { onToy = false; toyX = px }
        let t = trip(to)
        if !t.ok { mapMsg = t.how; mapMsgT = 2.5; return }
        if Double(t.cost) > money { mapMsg = "Not enough coins for that"; mapMsgT = 2.5; return }
        money -= Double(t.cost)
        mapOpen = false
        let mi = milesBetween(area, to)
        stats[3] += Int(mi.rounded())
        let hiking = inPast || (!inRig && !onToy && (to == .trail || area == .trail))
        let veh = inRig ? 0 : (onToy ? 1 : (area == .skoolie ? 3 : 2))
        // a long haul from the trail reaches the pavement and is highway the rest of the way
        let dirt = (to == .trail || area == .trail) && mi <= 4
        // a side-by-side takes the dirt roads wherever there are any: everywhere but the freeway run to Ehrenberg
        let off = onToy && !inRig && (toy == 2 || toy == 3 || toy >= 5) && to != .skoolie && area != .skoolie && !inPast
        travel(to)
        // washboard and sharp rock: dirt roads eat tires
        let rough: [Area] = [.dome, .scaddan, .crystal, .palms, .desertbar, .castledome, .hauser, .midland, .swansea, .bouse, .roadrunner, .plomosa]
        if (inRig || onToy) && mi >= 2 && rough.contains(to) && !inPast && Double.random(in: 0..<1) < 0.06 {
            money -= 25
            dayT = min(0.95, dayT + 0.03)
            hintT = 0
            hint("flat\(day)", "A flat on the washboard road. Out with the jack and the spare: an hour and 25 coins for the patch in town.")
        }
        if mi >= 1 && !hiking { startDrive(to, mi, veh, dirt); if off { startOff(mi) } }
    }

    /// The trip itself: you are already there as far as the save knows; this is the ride.
    func startDrive(_ to: Area, _ mi: Double, _ veh: Int, _ dirt: Bool) {
        driving = true; driveTo = to; driveMiles = mi; driveLeft = mi
        driveVeh = veh; driveDirt = dirt
        var spd = 150.0
        if veh == 0 { spd = RIGS[rig.rawValue].speed; driveLen = RIGS[rig.rawValue].len }
        else if veh == 1 { spd = TOYS[max(0, toy)].speed; driveLen = TOYS[max(0, toy)].len }
        else { driveLen = veh == 3 ? RIGS[RigKind.skoolie.rawValue].len : RIGS[RigKind.minivan.rawValue].len }
        driveSecs = clampD(mi * 2.2 * 150 / max(60, spd), 6, 24)
        driveTow = veh == 0 && toy >= 0 && toyArea == to
        if driveTow && toy >= 3 { driveLen += 44 }
        driveLane = 1; driveLaneY = 1; driveSpeed = 0.25; driveScroll = 0
        driveCars = []; driveNext = 1.2; driveBump = 0
        stopX = -999; stopDone = false; stopMsgT = 0
        stopKind = Double.random(in: 0..<1) < 0.5 ? 0 : 1
        if dirt || seen.contains(33) || Double.random(in: 0..<1) > 0.6 { stopDone = true }
    }

    /// Up into the Dome Rock Mountains on a trail: rocky, steep, and the only place around here quartz turns up,
    /// in white seams in the rock. Hiking is slow and hard on you; a ride is faster but you have to stop to look.
    func startTrail(_ arg: Int, _ ride: Bool) {
        if ride && !onToy { onToy = true; px = toyX; vx = 0 }
        let mi = arg == 10 ? 1.4 : 3.0
        driving = true; driveTo = area; driveMiles = mi; driveLeft = mi; driveVeh = 1; driveDirt = true
        driveFreeze = false; driveBump = 0; driveScroll = 0
        startOff(mi)
        trailMode = arg == 10 ? 1 : 2; trailHike = !ride
        offLen = arg == 10 ? 2300 : 3600
        offSandX = -99999; offTortX = -99999; offTortState = 9
        offOnX = ride ? 1200 : -99999
        offV = trailHike ? 14 : 50
        trailGot = []; trailWalkPh = 0
        // four or five outcrops along the way; only some of them carry a quartz seam
        trailQuartz = []
        for q in 0..<5 {
            let qx = offLen * (0.16 + Double(q) * 0.17) + Double.random(in: -60..<60)
            if Double.random(in: 0..<1) < 0.4 { trailQuartz.append(qx) }
        }
        health = max(0, health - (trailHike ? 8 : 3))
        offMsg = trailHike ? "Hold anywhere to walk, let go to rest. Look for white quartz in the rock." : "Rocky going. Stop by the outcrops to look for white quartz."
        offMsgT = 4
    }
    /// Rock outcrops along a trail, quartz or not: every 17 percent of the way, the same places the seams can be.
    func trailOutcrops() -> [Double] { return (0..<5).map { offLen * (0.16 + Double($0) * 0.17) } }
    func startOff(_ mi: Double) {
        offroad = true; stopDone = true; driveCars = []
        offLen = clampD(mi * 480, 2000, 5600)
        offX = 0; offV = 60; offY = 0; offVY = 0; offVG = 0; offRot = 0
        offAir = false; offAirT = 0; offHits = 0; offJumps = 0; offMsg = ""; offMsgT = 0; offRockN = -1
        offSeed = Double(day) * 1.7 + mi * 3.1 + Double(area.rawValue)
        offOnX = 900; offOnBrand = Int.random(in: 0..<7)
        offSandX = offLen * 0.3; offTortX = offLen * 0.62; offTortState = 0; offTortWait = 0; offTortGone = 0
    }
    /// How high the trail sits at a point along the run: rolling hills, a stretch of whoops, a wash to drop through.
    func offTerr(_ x: Double) -> Double {
        let e = clampD(x / 160, 0, 1) * clampD((offLen - x) / 160, 0, 1)
        if trailMode > 0 {
            var h = 22 * sin(x / 150 + offSeed) + 11 * sin(x / 53 + offSeed * 2) + 4 * sin(x / 17 + offSeed)
            // rock steps: short sharp ledges every so often
            let st = sin(x / 240 + offSeed * 1.3)
            if st > 0.7 { h += floor((st - 0.7) * 20) * 3 }
            return h * e
        }
        var h = 13 * sin(x / 170 + offSeed) + 7 * sin(x / 71 + offSeed * 2.3)
        let w = sin(x / 520 + offSeed * 0.7)
        if w > 0.55 { h += (w - 0.55) * 13 * sin(x / 11) }
        let d = sin(x / 900 + 1 + offSeed)
        if d > 0.9 { h -= (d - 0.9) * 150 }
        return h * e
    }
    private func trailQuartzCheck() {
        for (k, qx) in trailQuartz.enumerated() where !trailGot.contains(k) && abs(offX - qx) < 16 {
            if !trailHike && offV > 34 { if offMsgT <= 0 { offMsg = "White in that outcrop. Slow down to look."; offMsgT = 1.4 }; continue }
            trailGot.insert(k)
            if rocks < packCap { let v = Int(rnd(35, 90)); rockVals.append(v); offMsg = "A seam of white quartz in the rock. You chip out a piece worth about \(v)."; events.append(5) }
            else { offMsg = "A quartz seam, but your pack is full." }
            offMsgT = 2.6
        }
    }
    private func trailDone() {
        driveLeft = 0; driving = false; offroad = false
        let found = trailGot.count
        cred += 1; events.append(11)
        float(found > 0 ? "Back down with \(found) quartz. +1 cred" : "Great views, no quartz this time. +1 cred", px, GOLD)
        if trailMode == 1 { post("the Dome Rock Trail", 18) } else { post("the Ridgeline Jeep Trail", 18) }
        trailMode = 0; trailHike = false
    }
    /// The name on the sign where the dirt starts: the real roads out of town where there is one.
    var offRoadName: String {
        if trailMode == 1 { return "Dome Rock Trail" }
        if trailMode == 2 { return "Ridgeline Jeep Trail" }
        switch driveTo {
        case .dome: return "Dome Rock Road"
        case .crystal: return "Crystal Hill Road"
        case .dripping: return "the Dos Picachos road"
        case .palms: return "Palm Canyon Road"
        case .trail: return "Pipeline Trail"
        case .desertbar: return "Cienega Springs Road"
        case .plomosa: return "Plomosa Road"
        case .roadrunner, .scaddan: return "a BLM wash road"
        default: return "a BLM dirt road"
        }
    }
    /// The boulder in stretch `n` of the trail, if there is one.
    func offRock(_ n: Int) -> (x: Double, h: Double)? {
        let d = Double(n)
        if n < 1 || hashN(d * 3.3 + offSeed) > (trailMode > 0 ? 0.85 : 0.62) { return nil }
        let x = d * 400 + hashN(d * 5.1 + offSeed) * 220
        if x > offLen - 300 { return nil }
        return (x, 5 + hashN(d * 7.7 + offSeed) * 4)
    }
    private func offBump(_ msg: String) {
        offV *= 0.4; offHits += 1; health = max(0, health - 2)
        offMsg = msg; offMsgT = 1.3; driveBump = 1.0; events.append(6)
    }
    private func offStep(_ dt: Double) {
        if driveBump > 0 { driveBump -= dt }
        if offMsgT > 0 { offMsgT -= dt }
        if trailMode > 0 { trailQuartzCheck() }
        if trailMode > 0 && trailHike {
            let sl = (offTerr(offX + 2) - offTerr(offX - 2)) / 4
            let target = input.gas ? max(7, 26 - 34 * sl) : 0
            offV += (target - offV) * min(1, dt * 4)
            offX += offV * dt / (1 + sl * sl).squareRoot()
            offY = offTerr(offX); offAir = false
            offRot += (atan(sl) * 0.3 - offRot) * min(1, dt * 6)
            if offV > 1 { trailWalkPh += dt * (4 + offV * 0.25); health = max(0, health - dt * (0.05 + max(0, sl) * 0.2)) }
            driveScroll = offX
            driveLeft = driveMiles * clampD(1 - offX / offLen, 0, 1)
            if offX >= offLen - 40 { trailDone() }
            return
        }
        let G = 380.0
        let vmax = TOYS[max(0, min(toy, TOYS.count - 1))].speed * 1.5
        let sl = (offTerr(offX + 2) - offTerr(offX - 2)) / 4
        if offAir {
            offAirT += dt
            offVY -= G * dt
            offY += offVY * dt
            offX += offV * dt
            let gy = offTerr(offX)
            if offY <= gy {
                let hit = sl * offV - offVY
                offY = gy; offAir = false; offVG = sl * offV
                if hit > 175 { offBump("Hard landing!") }
                else if offAirT > 0.45 { offJumps += 1; offMsg = "Big air!"; offMsgT = 1.1; events.append(3) }
            }
        } else {
            let sand = offX > offSandX && offX < offSandX + 260
            if input.gas { offV += ((sand ? 70 : 170) - 260 * sl) * dt } else { offV -= (190 + 260 * sl) * dt }
            if sand { offV -= max(0, offV - 70) * 0.9 * dt }
            offV = clampD(offV, offTortState == 1 && offTortX - offX < 70 && !input.gas ? 0 : 28, vmax)
            let nx = offX + offV * dt / (1 + sl * sl).squareRoot()
            let vg = (offTerr(nx) - offTerr(offX)) / max(0.001, dt)
            if offV > 95 && (offVG - vg) / max(0.001, dt) > G {
                offAir = true; offAirT = 0; offVY = offVG; offY = offTerr(offX); offX = nx
            } else {
                offX = nx; offY = offTerr(nx); offVG = vg
            }
        }
        // boulders: crawl over them or fly over them, but don't hit one at speed
        let rn = Int(offX / 400)
        for n in [rn - 1, rn] where n != offRockN {
            if let r = offRock(n), offX >= r.x - 6, offX <= r.x + 10 {
                offRockN = n
                if offY - offTerr(offX) > r.h * 0.6 { offMsg = "Cleared it!"; offMsgT = 1.1 }
                else if offV > 125 { offBump("Rock!") }
            }
        }
        // the tortoise: stop short of it and wait, and it ambles off the road
        if offTortState == 0 && offTortX - offX < 260 { offTortState = 1; offMsg = "Desert tortoise on the road. Stop and let it cross."; offMsgT = 2.4; events.append(3) }
        if offTortState == 1 {
            let gap = offTortX - offX
            if gap < 70 && gap > 10 && offV < 34 && !input.gas {
                offTortWait += dt
                if offTortWait > 1.4 { offTortState = 2; cred += 2; offMsg = "It took its time. You waited.  +2 cred"; offMsgT = 2; events.append(11) }
            } else { offTortWait = 0 }
            if gap <= 10 { offTortState = 3; health = max(0, health - 2); offV *= 0.5; offMsg = "You swerved around it. Slow down out here."; offMsgT = 2; driveBump = 1; events.append(6) }
        }
        if offTortState >= 2 { offTortGone = min(1, offTortGone + dt * 0.5) }
        // someone coming the other way now and then, kicking up their own dust
        offOnX -= 75 * dt
        if offOnX < offX - 320 { offOnX = offX + 650 + Double.random(in: 0..<700); offOnBrand = Int.random(in: 0..<7) }
        let target = offAir ? atan2(offVY, max(40, offV)) * 0.6 : atan(sl)
        offRot += (target - offRot) * min(1, dt * 9)
        driveScroll = offX
        driveLeft = driveMiles * clampD(1 - offX / offLen, 0, 1)
        if offX >= offLen - 40 && trailMode > 0 { trailDone(); return }
        if offX >= offLen - 40 {
            driveLeft = 0; driving = false; offroad = false
            shown.insert("drive"); shown.insert("offroad")
            if offHits == 0 { cred += 1; float("Clean run.  +1 cred", px, GOLD); events.append(11) }
        }
    }

    /// Pull over for whatever is on the shoulder.
    private func pullOver() {
        stopDone = true
        seen.insert(33)
        driveSpeed = 0.08
        if stopKind == 1 && odd >= 3 { stopKind = 0 }
        if stopKind == 0 {
            cred += 2
            stopMsg = "You helped a stranded van get going.  +2 cred"
            post("helping a stranded van on the highway", 6)
        } else {
            odd += 1
            stopMsg = "A FREE sign and a box of oddities.  +1 oddity"
        }
        stopMsgT = 2.6
        events.append(1)
    }

    /// Where a lane's wheels sit on the screen.
    func laneBase(_ l: Double) -> Double { return GY - 9 + l * 18 }

    private func driveStep(_ dt: Double) {
        if driveFreeze { return }
        if offroad { offStep(dt); return }
        if driveBump > 0 { driveBump -= dt }
        driveSpeed += ((driveBump > 0 ? 0.3 : 1) - driveSpeed) * min(1, dt * 1.1)
        driveLaneY += (Double(driveLane) - driveLaneY) * min(1, dt * 7)
        let v = 240 * driveSpeed
        driveScroll += v * dt
        driveLeft -= dt * driveMiles / driveSecs * driveSpeed
        if !driveDirt {
            driveNext -= dt
            if driveNext <= 0 && driveLeft > driveMiles * 0.12 {
                driveNext = rnd(1.3, 3)
                driveCars.append(Car(x: W + 100, lane: Int.random(in: 0...1), kind: Int.random(in: 0..<6), v: rnd(0.3, 0.6) * 240))
            }
        }
        if stopMsgT > 0 { stopMsgT -= dt }
        if !stopDone {
            if stopX < -900 && driveLeft < driveMiles * 0.6 { stopX = W + 70 }
            if stopX > -900 { stopX -= v * dt; if stopX < -80 { stopDone = true } }
        }
        let me = W * 0.3
        var i = 0
        while i < driveCars.count {
            driveCars[i].x -= (v - driveCars[i].v) * dt
            let car = driveCars[i]
            if car.x < -160 || car.x > W + 400 { driveCars.remove(at: i); continue }
            let reach = (driveLen + CAR_LEN[car.kind]) / 2 + 1
            if driveBump <= 0 && car.lane == driveLane && abs(driveLaneY - Double(driveLane)) < 0.4 && car.x > me && car.x - me < reach {
                driveBump = 1.3
                driveSpeed = 0.15
                health = max(0, health - 3)
                events.append(6)
            }
            i += 1
        }
        if driveLeft <= 0 {
            driveLeft = 0
            driving = false
            if inRig && rig != .tent { toggleRig() }   // parked: you step out, ready to walk
            shown.insert("drive")
        }
    }

    private func travel(_ to: Area) {
        let from = area
        area = to
        px = AREAS[to.rawValue].arrive
        vx = 0
        if inRig { rigArea = to; rigX = px; rigFace = px < WORLD / 2 ? 1 : -1 }
        if onToy { toyArea = to; toyX = px }
        // your ride comes along with the rig: bikes on the rack, the rest on a trailer
        if inRig && toy >= 0 && toyArea == from {
            toyArea = to
            toyX = clampD(px - rigFace * (RIGS[rig.rawValue].len / 2 + 34), 40, WORLD - 40)
        }
        face = px < WORLD / 2 ? 1 : -1
        cam = clampD(px - W / ZOOM / 2, 0, max(0, WORLD - W / ZOOM))
        active = -1
        ringSpot = -1
        floaters = []
        arriveT = 4.5
        events.append(4)
        if !inPast { quickCut("arr\(to.rawValue)y\(year)", AREAS[to.rawValue].name, AREAS[to.rawValue].sub) }
        // the first time you set foot somewhere new
        if !inPast && xv("v\(to.rawValue)") == 0 {
            ext["v\(to.rawValue)"] = 1
            if day > 1 { cred += 1; float("First time out here", px, GOLD) }
        }
        if to == .main { hint("gwtap", "Gem World is the big tan warehouse up the street. Tap its storefront to browse the flats and specimens.") }
        if to == .skoolie && !on(EV_SKOOL) { hint("skoolnot", "Quiet out here. Skooliepalooza gathers on " + EVENTS[EV_SKOOL].when + ".") }
        if to == .tyson && tysonShow() == nil { hint("tysonnot", "The show grounds are empty today. Next: " + nextOf([EV_GEM, EV_SELL, EV_CRAFT]) + ".") }
    }

    // MARK: saving

    func snapshot() -> SaveData? {
        if phase != .play || ended || previewing { return nil }
        return rawSnapshot()
    }
    private func rawSnapshot() -> SaveData {
        return SaveData(life: life.rawValue, rig: rig.rawValue, look: look, money: money + ringPaid, health: health, cred: cred, day: day,
                        dayT: dayT, wood: wood, rockVals: rockVals, odd: odd, panels: panels, px: inRig ? rigX : px, rigX: rigX,
                        area: area.rawValue, rigArea: rigArea.rawValue, toy: toy, toyArea: toyArea.rawValue, toyX: onToy ? px : toyX,
                        permitDays: permitDays, business: business, adDays: adDays, page: page, jewelVals: jewelVals, detector: detector, campDays: campDays,
                        age: age, year: year, resident: resident, house: house, upgrades: Array(upgrades), followers: followers,
                        camels: Array(camels), hasDog: hasDog, dogCholla: dogCholla,
                        weather: weather, afterRain: afterRain, tanks: tanks, propane: propane, stats: stats, notes: Array(fieldNotes), era: era, sStart: seasonStartCred, best: bestSeason, began: seasonBegan,
                        seen: Array(seen), dug: dug, boothDay: boothDay, mailDay: mailDay, magic: foundMagic, stripe: stripe, flag: flag, ext: ext)
    }
    func restore(_ s: SaveData) {
        life = Life(rawValue: s.life) ?? .nomad
        rig = RigKind(rawValue: s.rig) ?? .minivan
        look = s.look; money = s.money; health = s.health; cred = s.cred; day = s.day; dayT = s.dayT
        wood = s.wood; rockVals = s.rockVals; odd = s.odd; panels = s.panels; px = s.px; rigX = s.rigX
        area = Area(rawValue: s.area) ?? .ltva
        rigArea = Area(rawValue: s.rigArea) ?? .ltva
        toy = s.toy; toyArea = Area(rawValue: s.toyArea) ?? .main; toyX = s.toyX
        permitDays = s.permitDays; business = s.business; adDays = s.adDays; page = s.page; jewelVals = s.jewelVals; detector = s.detector
        campDays = s.campDays
        age = s.age; year = s.year; resident = s.resident; house = s.house; upgrades = Set(s.upgrades); followers = s.followers; camels = Set(s.camels); hasDog = s.hasDog; dogCholla = s.dogCholla; weather = s.weather; afterRain = s.afterRain
        tanks = s.tanks ?? 100; propane = s.propane ?? 100
        if let st = s.stats, st.count == 8 { stats = st }
        fieldNotes = Set(s.notes ?? []); era = s.era ?? 0
        seasonStartCred = s.sStart ?? s.cred; bestSeason = s.best ?? 0
        seasonBegan = s.began ?? Date().timeIntervalSince1970
        // today's limits come back with the save, so quitting and reopening can't reset them
        seen = Set(s.seen ?? []); dug = s.dug ?? [:]
        boothDay = s.boothDay ?? 0; mailDay = s.mailDay ?? mailDay
        foundMagic = s.magic ?? false
        stripe = s.stripe ?? 0
        flag = s.flag ?? 0
        ext = s.ext ?? [:]
        inRig = false; onToy = false
        shown = ["start"]
        hasSave = true
    }

    /// Crossing the fence at the intaglios: the site steward comes out, and word gets around.
    private func trespass(_ words: String, _ cost: Int) {
        cred = max(0, cred - cost)
        madT = 5; madX = px + 46; madText = words
        float("-\(cost) cred", px, REDC)
        events.append(2)
    }

    func startPreview(_ k: Int) {
        previewStash = hasSave ? rawSnapshot() : nil
        previewOpen = false
        previewing = true
        demo(PREVIEWS[k].1)
        hintT = 0
    }
    func endPreview() {
        refund()
        previewing = false
        clockFreeze = false; driveFreeze = false; cineFreeze = false
        driving = false; townOpen = false; mapOpen = false; browseOpen = false; phoneOpen = false; tourOpen = false; mineOpen = false; boardOpen = false
        alsOpen = false; seasonCard = false; ended = false; cineShots = []; genOn = false; madT = 0; dustAmt = 0; plantShow = false; showRigs = false
        floaters = []; hintT = 0
        life = .nomad; pickRig = 1
        begin()
        cineShots = []
        era = 0; fieldNotes = []; bestSeason = 0; dug = [:]; seen = []
        if let s = previewStash { restore(s) } else { hasSave = false }
        previewStash = nil
        phase = .title
        previewOpen = true
    }

    /// Screens for the build machine's screenshots.
    func demo(_ key: String) {
        if key == "pick" { phase = .pick; return }
        if key == "rigs" { showRigs = true; return }
        life = .nomad; pickRig = 1; look = 1
        begin()
        if !key.hasPrefix("cine") { cineShots = [] } else { cineFreeze = true }
        hintT = 0
        if key == "night" { px = 1690; dayT = 0.8; wood = 3 }
        if key == "drive" || key == "drivenight" {
            rig = .classC; inRig = true; dayT = key == "drive" ? 0.3 : 0.78
            travel(.skoolie); startDrive(.skoolie, 10, 0, false)
            driveLeft = 6.5; driveSpeed = 1; driveScroll = 900; driveLane = 1; driveLaneY = 1
            driveCars = [Car(x: W * 0.7, lane: 0, kind: 3, v: 120), Car(x: W * 0.93, lane: 1, kind: 0, v: 130)]
            driveFreeze = true
            if key == "drivenight" { stopDone = false; stopKind = 1; stopX = W * 0.62 }
        }
        if key == "drivestop" {
            rig = .classB; inRig = true; dayT = 0.25
            travel(.roadrunner); startDrive(.roadrunner, 5, 0, false)
            driveLeft = 2.5; driveSpeed = 1; driveScroll = 400; driveCars = []
            stopDone = false; stopKind = 0; stopX = W * 0.66; driveFreeze = true
        }
        if key == "party" {
            dayT = 0.7; clockFreeze = true
            let x = spots.first(where: { $0.kind == .camp })?.x ?? 1260
            px = x + 40
            partyDay = day; partyArea = area; partyX = x; partyT = -40; seen.insert(18)
        }
        if key == "yacht" { place(.main, 1710); dayT = 0.35; clockFreeze = true }
        if key == "bigmkt" { place(.main, 2230); dayT = 0.4; clockFreeze = true }
        if key == "ltvagate" { place(.ltva, 150); dayT = 0.3; clockFreeze = true; permitDays = 2 }
        if key == "westend" { place(.main, 90); dayT = 0.2; clockFreeze = true }
        if key == "eveltva" { place(.ltva, 1500); dayT = 0.66; clockFreeze = true }
        if key == "jerky" { place(.main, 715); dayT = 0.35; clockFreeze = true }
        if key == "museum" { place(.main, 3350); dayT = 0.4; clockFreeze = true }
        if key == "midland" { place(.midland, 340); dayT = 0.35; clockFreeze = true }
        if key == "fisherman" { place(.plomosa, 2960); dayT = 0.3; clockFreeze = true }
        if key == "mcsnow" { place(.main, 1290); dayT = 0.3; clockFreeze = true }
        if key == "corporal" { place(.main, 2030); dayT = 0.4; clockFreeze = true }
        if key == "bouse" { place(.bouse, 640); dayT = 0.35; clockFreeze = true }
        if key == "swansea" { place(.swansea, 1000); dayT = 0.4; clockFreeze = true }
        if key == "cranes" { place(.cibola, 700); dayT = 0.3; clockFreeze = true }
        if key == "echate" { place(.main, 5530); dayT = 0.4; clockFreeze = true }
        if key == "hope" { place(.salome, 620); dayT = 0.4; clockFreeze = true }
        if key == "salome" { place(.salome, 1600); dayT = 0.35; clockFreeze = true }
        if key == "poston" { place(.poston, 820); dayT = 0.35; clockFreeze = true }
        if key == "mulemtn" { place(.mulemtn, 820); dayT = 0.4; clockFreeze = true }
        if key == "gardens" { place(.main, 1135); dayT = 0.4; clockFreeze = true }
        if key == "carts" { place(.main, 2400); dayT = 0.4; clockFreeze = true; day = 20 }
        if key == "bridge" { place(.havasu, 900); dayT = 0.4; clockFreeze = true }
        if key == "prison" { place(.yuma, 800); dayT = 0.4; clockFreeze = true }
        if key == "bighorn" { place(.palms, 400); dayT = 0.35; clockFreeze = true }
        if key == "dam" { place(.parkerdam, 900); dayT = 0.4; clockFreeze = true }
        if key == "molar" { place(.algodones, 1200); dayT = 0.4; clockFreeze = true }
        if key == "blythe" { place(.blythe, 800); dayT = 0.4; clockFreeze = true }
        if key == "tvnight" { place(.ltva, 1900); dayT = 0.86; clockFreeze = true }
        if key == "frost" { place(.ltva, 1500); dayT = 0.04; clockFreeze = true }
        if key == "neon" { place(.main, 5400); dayT = 0.7; clockFreeze = true }
        if key == "imperial" { place(.imperial, 900); dayT = 0.4; clockFreeze = true }
        if key == "glamis" { place(.glamis, 1800); dayT = 0.4; clockFreeze = true }
        if key == "jets" { place(.ltva, 1300); dayT = 0.45; clockFreeze = true }
        if key == "bloom" { place(.scaddan, 900); day = 66; dayT = 0.35; clockFreeze = true }
        if key == "alpenglow" { place(.dome, 1400); dayT = 0.63; clockFreeze = true }
        if key == "hawk" { place(.scaddan, 1500); dayT = 0.3; clockFreeze = true }
        if key == "qia" { place(.ironwood, 600); dayT = 0.4; clockFreeze = true }
        if key == "pilot" { place(.main, 1550); dayT = 0.35; clockFreeze = true }
        if key == "ghost" { place(.castledome, 700); dayT = 0.3; clockFreeze = true }
        if key == "geodes" { place(.hauser, 1100); dayT = 0.35; clockFreeze = true }
        if key == "glyphs" { place(.tysonwash, 1600); dayT = 0.3; clockFreeze = true }
        if key == "drip" { place(.dripping, 1500); dayT = 0.3; clockFreeze = true }
        if key == "quick" { place(.dome, 1600); dayT = 0.3; clockFreeze = true; quickCut("shot", "Dome Rock", AREAS[Area.dome.rawValue].sub); quickT = 1.3 }
        if key == "xmascamp" { place(.ltva, 1500); day = 3; dayT = 0.74; clockFreeze = true }
        if key == "xmasmain" { place(.main, 3180); day = 3; dayT = 0.76; clockFreeze = true }
        if key == "town" { place(.main, 2280); dayT = 0.35; clockFreeze = true; openTown() }
        if key == "potty" { place(.dome, 1000); dayT = 0.35; clockFreeze = true }
        if key == "cone" { place(.dome, 4180); dayT = 0.35; clockFreeze = true }
        if key == "outpost" { place(.main, 620); dayT = 0.35; clockFreeze = true }
        if key == "gemfront" { place(.main, 960); dayT = 0.3; clockFreeze = true }
        if key == "gemworld" {
            let x = spots.first(where: { $0.kind == .gemworld })?.x ?? 0
            area = .main; px = x - 20; money = 600; dayT = 0.3; shown.insert("gwtap"); openBrowse()
        }
        if key == "dust" {
            place(.ltva, 1500); toy = 5; toyArea = .ltva; toyX = 1500; onToy = true; vx = 140; dayT = 0.3
            clockFreeze = true; dustAmt = 1; madT = 99; madX = 1640; madText = "Slow down! You're dusting our camp!"
        }
        if key == "gen" {
            dayT = 0.8; clockFreeze = true; genOn = true; madT = 99; madX = rigX + 70; madText = "It's after ten! Shut that generator off!"
            px = rigX + 30
        }
        if key == "drivetow" {
            life = .rver; toy = 5; toyArea = .ltva; rig = .classA; inRig = true; dayT = 0.2
            travel(.dome); startDrive(.dome, 4, 0, false)
            driveLeft = 2; driveSpeed = 1; driveScroll = 300; driveCars = [Car(x: W * 0.8, lane: 0, kind: 1, v: 120)]
            stopDone = true; driveFreeze = true
        }
        if key == "billiards" {
            place(.main, 2700); dayT = 0.5; clockFreeze = true; alsOpen = true; rackPool(); poolOpen = true
            poolAim = (balls[0].x - 50, balls[0].y + 8); poolMsgT = 0
        }
        if key == "billiards2" {
            place(.main, 2700); dayT = 0.5; clockFreeze = true; alsOpen = true; rackPool(); poolOpen = true
            let t = poolRect
            for i in 1..<balls.count { balls[i].x = t.x + 20 + hashN(Double(i) * 3.1) * (t.w - 40); balls[i].y = t.y + 12 + hashN(Double(i) * 5.7) * (t.h - 24) }
            balls[2].inn = true; balls[5].inn = true; poolShots = 7; poolMsg = "Nice. 4 to go."; poolMsgT = 9
        }
        if key == "shuttle" {
            dayT = 0.3; travel(.tyson); startDrive(.tyson, 3, 2, false)
            driveLeft = 2; driveSpeed = 1; driveScroll = 300; stopDone = true; driveFreeze = true
        }
        if key == "postoff" { place(.main, 3570); dayT = 0.35; clockFreeze = true }
        if key == "offroad" {
            toy = 5; onToy = true; dayT = 0.35; toyArea = area
            travel(.dome); startDrive(.dome, 4, 1, false); startOff(4)
            offX = 700; offV = 200; offY = offTerr(700); driveFreeze = true
        }
        if key == "offstart" {
            toy = 5; onToy = true; dayT = 0.3; toyArea = area
            travel(.crystal); startDrive(.crystal, 6, 1, false); startOff(6)
            offX = 120; offV = 120; offY = offTerr(120); offOnX = 480; driveFreeze = true
        }
        if key == "hpalms" { place(.main, 2850); dayT = 0.4; clockFreeze = true }
        if key == "stars" { place(.ltva, 1950); dayT = 0.86; weather = 0; clockFreeze = true }
        if key == "trailhike" {
            place(.dome, 430); dayT = 0.35; clockFreeze = true; startTrail(10, false)
            trailQuartz = [offLen * 0.33]; offX = offLen * 0.33 - 130; offY = offTerr(offX); offV = 18; offMsgT = 0; driveFreeze = true
        }
        if key == "trailride" {
            place(.dome, 2670); dayT = 0.55; clockFreeze = true; toy = 5; toyArea = .dome; toyX = 2670; onToy = true; startTrail(11, true)
            trailQuartz = [offLen * 0.5]; trailGot = [0]; offX = offLen * 0.5 + 60; offY = offTerr(offX); offV = 60; offMsg = "A seam of white quartz in the rock. You chip out a piece worth about 52."; offMsgT = 9; driveFreeze = true
        }
        if key == "offtort" {
            toy = 5; onToy = true; dayT = 0.4; toyArea = area
            travel(.dome); startDrive(.dome, 4, 1, false); startOff(4)
            offX = offTortX - 90; offV = 30; offY = offTerr(offX); offTortState = 1; offMsg = "Desert tortoise on the road. Stop and let it cross."; offMsgT = 9; offOnX = -900; driveFreeze = true
        }
        if key == "offsand" {
            toy = 2; onToy = true; dayT = 0.7; toyArea = area
            travel(.crystal); startDrive(.crystal, 6, 1, false); startOff(6)
            offX = offSandX + 90; offV = 80; offY = offTerr(offX); offOnX = -900; driveFreeze = true
        }
        if key == "offair" {
            toy = 6; onToy = true; dayT = 0.6; toyArea = area
            travel(.crystal); startDrive(.crystal, 8, 1, false); startOff(8)
            offX = 1500; offV = 300; offAir = true; offY = offTerr(1500) + 22; offRot = 0.2; offMsg = "Big air!"; offMsgT = 9; driveFreeze = true
        }
        if key == "drivetrail" {
            toy = 5; onToy = true; dayT = 0.35
            travel(.trail); startDrive(.trail, 3, 1, true)
            driveLeft = 1.5; driveSpeed = 1; driveScroll = 700; driveFreeze = true
        }
        if key == "ltva" { px = 760; dayT = 0.3; rig = .classB; inRig = true; rigX = 760 }
        if key == "main" { place(.main, 5190); money = 400; day = 14 }
        if key == "mainwest" { place(.main, 3160); money = 400; day = 9; dayT = 0.35 }
        if key == "dbar" { place(.desertbar, 900); dayT = 0.4; clockFreeze = true }
        if key == "busy2" { place(.ltva, 2500); dayT = 0.4; clockFreeze = true }
        if key == "parks" { place(.main, 7460); money = 400; day = 9; dayT = 0.4 }
        if key == "parks2" { place(.tyson, 3460); money = 400; day = 9; dayT = 0.4 }
        if key == "maineast" { place(.main, 4330); money = 400; day = 9; dayT = 0.4 }
        if key == "mainnight" { place(.main, 4290); money = 400; day = 9; dayT = 0.78; clockFreeze = true }
        if key == "propane" { place(.main, 5960); money = 400; propane = 20; tanks = 30; dayT = 0.4; clockFreeze = true }
        if key == "readers" { place(.main, 6000); money = 400; day = 9; dayT = 0.3 }
        if key == "gem" { place(.tyson, 1050); money = 300; day = 7; rockVals = [40] }
        if key == "rain" { place(.dome, 2060); rig = .classB; rigArea = .dome; rigX = 1500; weather = 3; dayT = 0.3 }
        if key == "windy" { px = 1500; weather = 1; dayT = 0.25 }
        if key == "critters" { place(.dome, 260); dayT = 0.42 }
        if key == "trailride" { place(.trail, 640); toy = 6; toyArea = .trail; toyX = 640; onToy = true; vx = 150; dayT = 0.3 }
        if key == "cine0" { cineT = 1.5 }
        if key == "cine1" { cineT = 5.8 }
        if key == "cine2" { cineT = 10.2 }
        if key == "cine3" { cineT = 15 }
        if key == "cine4" { cineShots = [4]; cineCaps = ["April. The snowbirds head north."]; cineT = 2 }
        if key == "happy" { px = 1260; dayT = 0.6; rig = .classC; life = .rver }
        if key == "cleanup" { place(.dome, 2380); dayT = 0.3 }
        if key == "dog" { place(.main, 5380); hasDog = true; dayT = 0.3 }
        if key == "camels" { place(.tyson, 2760); camels = [0, 1, 2, 3, 4] }
        if key == "page" { place(.dome, 120); page = true; cred = 60; followers = 940; upgrades = [3]; dayT = 0.3 }
        if key == "river" { place(.skoolie, 220); dayT = 0.25; clockFreeze = true }
        if key == "food" { day = 8; place(.tyson, 860); dayT = 0.3; clockFreeze = true }
        if key == "blm" { place(.roadrunner, 120); dayT = 0.3; clockFreeze = true }
        if key == "booth" {
            day = 8; area = .tyson; let x = spots.first(where: { $0.kind == .booth })?.x ?? 0
            place(.tyson, x - 20); boothDay = day; rockVals = [40, 55, 70]; odd = 2; dayT = 0.3; clockFreeze = true
        }
        if key == "haggle" {
            day = 8; place(.tyson, 900); money = 500; dayT = 0.3; clockFreeze = true; openBrowse()
            wares[0].haggled = true; wares[0].price = Int(Double(wares[0].price) * 0.8); mapMsg = wares[0].who + ": \"Alright, \(wares[0].price) and it's yours.\""; mapMsgT = 99
        }
        if key == "rvshow" { day = 22; place(.tyson, 2560); dayT = 0.3; clockFreeze = true }
        if key == "hijolly" { place(.hijolly, 900); dayT = 0.6; clockFreeze = true }
        if key == "plomosa" { place(.plomosa, 1200); dayT = 0.3; clockFreeze = true }
        if key == "crystal" { place(.crystal, 840); dayT = 0.35; clockFreeze = true }
        if key == "palms" { place(.palms, 960); dayT = 0.3; clockFreeze = true }
        if key == "plants" { place(.plomosa, 300); dayT = 0.3; clockFreeze = true; plantShow = true }
        if key == "ice" { place(.ltva, 1300); era = 2; dayT = 0.3; clockFreeze = true }
        if key == "zoo" { place(.hijolly, 400); era = 2; dayT = 0.4; clockFreeze = true; zooShow = true }
        if key == "icecat" { place(.desertbar, 900); era = 2; dayT = 0.4; clockFreeze = true }
        if key == "icecamel" { place(.tyson, 1200); era = 2; dayT = 0.4; clockFreeze = true }
        if key == "icesloth" { place(.dome, 900); era = 2; dayT = 0.4; clockFreeze = true }
        if key == "icewolf" { place(.trail, 1100); era = 2; dayT = 0.4; clockFreeze = true }
        if key == "icehorse" { place(.scaddan, 1000); era = 2; dayT = 0.4; clockFreeze = true }
        if key == "icecamp" { place(.plomosa, 1100); era = 2; dayT = 0.6; clockFreeze = true }
        if key == "labyrinth" { place(.ltva, 2640); dayT = 0.3; clockFreeze = true }
        if key == "magic" { place(.ltva, 2890); dayT = 0.4; clockFreeze = true }
        if key == "west" { place(.main, 250); dayT = 0.4; clockFreeze = true }
        if key == "nugget" { place(.dome, 3120); dayT = 0.4; clockFreeze = true }
        if key == "beerbelly" { place(.tyson, 470); dayT = 0.5; clockFreeze = true }
        if key == "solar" { place(.main, 2370); dayT = 0.4; clockFreeze = true }
        if key == "pool" { place(.tyson, 3090); dayT = 0.5; clockFreeze = true }
        if key == "custom" { place(.ltva, 1180); dayT = 0.5; clockFreeze = true; stripe = 3; flag = 2; customOpen = true }
        if key == "mapq" { place(.ltva, 1180); mapOpen = true; mapQuad = 1 }
        if key == "potluck" { place(.ltva, 1700); day = 6; dayT = 0.6; clockFreeze = true }
        if key == "pancakes" { place(.main, 5150); day = 7; dayT = 0.15; clockFreeze = true }
        if key == "needle" { place(.skoolie, 300); dayT = 0.4; clockFreeze = true; startSkill("wrap", "Wrap the stone", "Three bends: tap in the green for each tight, even loop", tries: 3, width: 0.15, speed: 0.0001, x: 300, label: ""); skill?.zone = 0.55; skill?.got = [2, 1]; skillT = 2.2 }
        if key == "choice" { place(.ltva, 1700); dayT = 0.3; clockFreeze = true; ask("coffee", "Coffee with Gloria", "A retired trucker from Ohio. What do you get talking about?", ["Places worth seeing", "Rockhounding", "Just listen"], x: 1700) }
        if key == "mapdark" { place(.ltva, 1180); ext = ["kinit": 1, "k9": 1, "k20": 1, "k12": 1]; mapOpen = true }
        if key == "busy" { place(.ltva, 1900); dayT = 0.4; clockFreeze = true; stripe = 5; flag = 1 }
        if key == "pops" { place(.dome, 600); dayT = 0.4; clockFreeze = true; popFreeze = true }
        if key == "deep" { place(.ltva, 1250); era = 3; dayT = 0.4; clockFreeze = true }
        if key == "deeprhino" { place(.palms, 1100); era = 3; dayT = 0.5; clockFreeze = true }
        if key == "deep2" { place(.main, 2590); era = 3; dayT = 0.5; clockFreeze = true }
        if key == "camelkiss" { day = 14; place(.main, 7030); dayT = 0.4; clockFreeze = true; kissT = 99 }
        if key == "kb" { place(.tyson, 400); dayT = 0.4; clockFreeze = true }
        if key == "als" { place(.main, 2700); dayT = 0.5; clockFreeze = true; alsOpen = true }
        if key == "past" { place(.ltva, 1500); era = 1; dayT = 0.3; clockFreeze = true }
        if key == "pastriver" { place(.skoolie, 800); era = 1; dayT = 0.35; clockFreeze = true }
        if key == "pastmain" { place(.main, 2700); era = 1; dayT = 0.6; clockFreeze = true }
        if key == "desertbar" { day = 6; place(.desertbar, 960); dayT = 0.45; clockFreeze = true }
        if key == "intagyell" { place(.intaglios, 1160); dayT = 0.4; clockFreeze = true; madT = 99; madX = 1206; madText = "Hey! Off the figures! Those have been here a thousand years!" }
        if key == "intaglios" { place(.intaglios, 940); dayT = 0.25; clockFreeze = true }
        if key == "board" { place(.main, 4760); day = 9; dayT = 0.3; clockFreeze = true; business = 1; adDays = 2; boardOpen = true }
        if key == "minein" { place(.dome, 820); dayT = 0.3; clockFreeze = true; detector = true; mineOpen = true; mineX = 250; mineY = 0; mineGot = [0]; mineMax = 0; mineText = "A quartz vein in the wall. You chip out a specimen worth about 44." }
        if key == "minemid" { place(.dome, 820); dayT = 0.3; clockFreeze = true; detector = true; mineOpen = true; mineX = 600; mineY = 95; mineGot = [0]; mineMax = 95; mineText = "" }
        if key == "minedeep" { place(.dome, 820); dayT = 0.3; clockFreeze = true; detector = true; mineOpen = true; mineX = 441; mineY = 196; mineClimb = true; mineGround = false; mineGot = [0, 1, 2]; mineMax = 196; mineBroke = true; mineText = "Your detector sounds off in the old ore cart: a small nugget, 42 coins." }
        if key == "tour" { day = 24; place(.skoolie, 1480); dayT = 0.3; clockFreeze = true; tourBus = 0; tourOpen = true }
        if key == "newyear" { place(.ltva, 1400); day = 4; dayT = 0.81; clockFreeze = true }
        if key == "xmas" { place(.main, 3890); day = 2; dayT = 0.76; clockFreeze = true }
        if key == "flood" { place(.roadrunner, 400); weather = 3; dayT = 0.3; clockFreeze = true }
        if key == "coffee" { dayT = 0.12; clockFreeze = true; px = rigX + 120; day = 2 }
        if key == "wildnight" { place(.ltva, 600); dayT = 0.82; clockFreeze = true }
        if key == "rainbow" { place(.dome, 600); dayT = 0.15; afterRain = 2; weather = 0; clockFreeze = true }
        if key == "windy" { place(.scaddan, 900); dayT = 0.3; weather = 1; clockFreeze = true }
        if key == "phone" {
            place(.main, 1770); page = true; cred = 40; followers = 1460; pagePay = 36; dayT = 0.35; clockFreeze = true
            posts = [PagePost(text: "pizza at Silly Al's", day: 3, likes: 88, comments: 9), PagePost(text: "a photo of the sunset at La Posa South", day: 2, likes: 141, comments: 17), PagePost(text: "a party at camp", day: 1, likes: 203, comments: 31), PagePost(text: "helping a stranded van on the highway", day: 1, likes: 64, comments: 5)]
            shown.insert("phone"); phoneOpen = true
        }
        if key == "goals" {
            place(.main, 1770); page = true; followers = 320; hasDog = true; camels = [0, 1, 2]; panels = 1; dayT = 0.35; clockFreeze = true
            shown.insert("phone"); phoneOpen = true; phoneTab = 1
        }
        if key == "qfest" { place(.roadrunner, 900); day = 22; dayT = 0.4 }
        if key == "western" { place(.main, 5190); day = 82; dayT = 0.45 }
        if key == "gear" { life = .rver; rig = .classC; panels = 2; upgrades = [0, 1, 2, 3]; rigX = 1150; px = 1240; dayT = 0.35 }
        if key == "computer" { place(.main, 4620); rig = .van }
        if key == "browse" { place(.tyson, 1050); money = 300; day = 7; openBrowse() }
        if key == "parade" { place(.main, 4010); day = 13; dayT = 0.3 }
        if key == "home" { place(.main, 6220); money = 25000; day = 60; life = .rver; resident = true; dayT = 0.6 }
        if key == "season" { day = SEASON_END + 1; resident = true; business = 2; cred = 40; money = 2840; followers = 1320; page = true; stats = [150, 0, 5, 214, 18, 31, 9, 3]; seasonCard = true }
        if key == "end" { age = 84; year = 24; cred = 210; money = 18000; house = true; finish() }
        if key == "rules" { phase = .title; rulesOpen = true }
        if key == "previews" { phase = .title; previewOpen = true }
        if key == "tyson" { life = .rver; place(.tyson, 2390); money = 3000; day = 21; rig = .classB }
        if key == "dome" { place(.dome, 800); rig = .classB; rigArea = .dome; rigX = 1520; dayT = 0.56 }
        if key == "toys" { place(.main, 2500); money = 3000; toy = 3; toyArea = .main; toyX = 2430 }
        if key == "ride" { place(.dome, 1260); toy = 6; toyArea = .dome; toyX = 1260; onToy = true; detector = true }
        if key == "skoolie" { place(.skoolie, 650); money = 240; day = 22; rig = .skoolie; rigArea = .skoolie; rigX = 880; panels = 2; dayT = 0.58 }
        if key == "trail" { place(.trail, 1080); toy = 3; toyArea = .trail; toyX = 1080; onToy = true; dayT = 0.42 }
        if key == "scaddan" { place(.scaddan, 660); toy = 3; toyArea = .scaddan; toyX = 660; onToy = true; dayT = 0.57 }
        if key == "map" { toy = 1; toyArea = .ltva; toyX = 1300; onToy = true; px = 1300; day = 18; mapOpen = true }
        arriveT = key == "main" ? 2.5 : 0
        hintT = 0
    }
    private func place(_ a: Area, _ x: Double) {
        area = a
        px = x
        cam = clampD(px - W / ZOOM / 2, 0, max(0, WORLD - W / ZOOM))
    }

    // MARK: offers

    func nextRig() -> RigKind? {
        let lad = LADDER[life.rawValue]
        guard let i = lad.firstIndex(of: rig), i + 1 < lad.count else { return nil }
        return lad[i + 1]
    }
    func lotPrice(_ k: RigKind) -> Int {
        return max(50, RIGS[k.rawValue].price - RIGS[rig.rawValue].price / 2)
    }
    func toyPrice(_ n: Int) -> Int {
        return max(20, TOYS[n].price - (toy >= 0 ? TOYS[toy].price / 2 : 0))
    }
    /// What you'd sell first from your booth.
    /// Finds are limited: each spot gives up only so much in a day.
    func left(_ i: Int) -> Int {
        let cap: Int
        switch spots[i].kind {
        case .rockhound: cap = 3
        case .detect: cap = 4
        case .mine: cap = 2
        case .gemworld: cap = 3
        case .vendors: cap = 4
        case .skoolie: cap = 2
        case .fire: cap = 2         // a neighbor only burns so much wood in a night
        case .cabin: cap = 1
        case .booth: cap = 8
        default: return 99
        }
        return cap - (dug["\(area.rawValue)-\(i)"] ?? 0)
    }

    private func sellOffer() -> Offer? {
        // now and then a collector at the table pays well over the going price
        let mix: Int = day * 13 + rocks * 3 + odd * 7 + jewelry * 11
        let collector: Bool = hashN(Double(mix) + 0.5) > 0.72
        // a table with regulars sells for a little more
        let m = (collector ? 1.35 : 1.0) * (1 + Double(min(25, xv("sold"))) * 0.008) * [1.0, 0.85, 1.0, 1.25][min(3, xv("priceMode"))]
        // some buyers want to haggle
        let haggler: Bool = !collector && hashN(Double(mix) + 7.3) > [0.6, 0.85, 0.6, 0.35][min(3, xv("priceMode"))]
        let who = collector ? "A collector wants " : (haggler ? "A buyer wants to haggle over " : "Sell ")
        if let v = jewelVals.first { return Offer(label: who + (collector ? "your pendant" : "a pendant"), cost: 0, earn: Int(Double(v) * m), dur: 1.1) }
        if odd > 0 { return Offer(label: who + (collector ? "your oddity" : "an oddity"), cost: 0, earn: Int(Double(oddSell) * m), dur: 1.1) }
        if let v = rockVals.first { return Offer(label: who + (collector ? "your specimen" : "a specimen"), cost: 0, earn: Int(Double(v) * m), dur: 1.1) }
        return nil
    }
    func boothOpen(_ i: Int) -> Bool {
        let sp = spots[i]
        if sp.arg == 1 { return on(EV_SKOOL) }
        return tysonShow() != nil && boothDay == day
    }

    func offer(_ i: Int) -> Offer? {
        let sp = spots[i]
        if inRig && sp.kind != .station { return nil }
        if left(i) <= 0 { return nil }
        // the lost heeler from the board flyer, hiding in the brush where it was last seen
        let questy: [SpotKind] = [.wash, .cleanup, .rockhound, .detect, .hike, .mine, .cabin]
        if xv("dogQ\(year)") == 1 && area.rawValue == xv("dogArea") && questy.contains(sp.kind) { return Offer(label: "Coax the lost heeler out of the brush", cost: 0, earn: 0, dur: 2.4) }
        // the old map from the yard sale: an X near the workings
        if xv("mapQ\(year)") == 1 && area.rawValue == xv("mapArea") && questy.contains(sp.kind) { return Offer(label: "Follow the old map to the X", cost: 0, earn: 0, dur: 3) }
        switch sp.kind {
        case .wash:
            // no wood gathering on BLM land: the dead wood is shelter for the desert
            return nil
        case .camp:
            if rigArea != area {
                return rig == .tent ? Offer(label: "Pitch your tent here", cost: 0, earn: 0, dur: 2) : nil
            }
            if (area == .ltva || area == .midland || area == .mulemtn || area == .imperial) && permitDays <= 0 { return nil }
            if dogCholla { return Offer(label: "Comb the cholla off your dog", cost: 0, earn: 0, dur: 2.4) }
            if genOn { return Offer(label: "Shut off the generator", cost: 0, earn: 0, dur: 0.8) }
            if neighborVisit { return Offer(label: "Coffee with the neighbor", cost: 0, earn: 0, dur: 1.6) }
            // wind coming: an awning left out is an awning lost
            if weather == 1 && upgrades.contains(UP_AWNING) && rig != .tent && !seen.contains(82) && xv("awnD") != day { return Offer(label: "Roll up your awning before the gusts", cost: 0, earn: 0, dur: 1.4) }
            // the sun drops behind the Dome Rocks: worth stopping for, and worth a picture
            if dayT > 0.6 && dayT < 0.68 && !seen.contains(86) && weather < 3 { return Offer(label: "Watch the sunset with your camera", cost: 0, earn: 0, dur: 1.6) }
            // a rainy day keeps everyone in: cards around somebody's dinette
            if weather == 3 && dayT > 0.1 && dayT < 0.6 && !seen.contains(93) { return Offer(label: "Rainy day: cribbage in the neighbor's rig", cost: 0, earn: 0, dur: 2.4) }
            if day >= SEASON_END - 6 && dayT > 0.3 && dayT < 0.7 && xv("bye\(year)") < 3 && !seen.contains(94) && !resident && !house { return Offer(label: "Say goodbye to neighbors pulling out", cost: 0, earn: 0, dur: 1.8) }
            if hasDog && !dogCholla && dayT < 0.2 && !seen.contains(96) { return Offer(label: "Walk the dog around the loop", cost: 0, earn: 0, dur: 1.8) }
            // mid-March an old friend from back home drives down for a few days
            if day >= 72 && day <= 75 && dayT > 0.1 && dayT < 0.55 && !seen.contains(102) && !inPast { return Offer(label: "Show your visiting friend around", cost: 10, earn: 0, dur: 2.4) }
            if day == 49 && dayT > 0.3 && dayT < 0.62 && !seen.contains(104) { return Offer(label: "Watch the big game on a neighbor's satellite TV", cost: 5, earn: 0, dur: 2.6) }
            if xv("reqDone") == 0 && dayT > 0.05 && dayT < 0.6 { let q = REQUESTS[xv("req") % REQUESTS.count]; return Offer(label: q.0, cost: q.1, earn: q.2, dur: 2.0) }
            if cred >= 25 && !page { return Offer(label: "Start a Facebook page", cost: 0, earn: 0, dur: 2) }
            if dayT > 0.5 && dayT < 0.82 && !seen.contains(18) { return Offer(label: "Throw a party for the neighbors", cost: 20, earn: 0, dur: 2.2) }
            // New Year's Eve: no fireworks on BLM land, so it's pots and pans at midnight
            if day == 4 && dayT > 0.78 && !seen.contains(97) { return Offer(label: "Ring in the New Year with the whole loop", cost: 0, earn: 0, dur: 2.4) }
            if dayT > 0.6 && dayT < 0.72 && xv("painted") == 0 && !seen.contains(98) && day > 5 { return Offer(label: "Paint a rock for Celia's Rainbow Gardens", cost: 2, earn: 0, dur: 2.2) }
            if (dayT > 0.72 || dayT < 0.02) && !seen.contains(75) { return Offer(label: "Stargaze from your camp chair", cost: 0, earn: 0, dur: 2.4) }
            // tanks nearly full and no wish to break camp: the mobile pump-out truck makes the rounds
            if rig != .tent && tanks < 35 && dayT > 0.05 && dayT < 0.6 && !resident && !house { return Offer(label: "Call the pump-out truck for your tanks", cost: 45, earn: 0, dur: 2) }
            if dayT > 0.72 && !genOn { return Offer(label: "Turn in for the night", cost: 0, earn: 0, dur: 1.2) }
            return health < 96 ? Offer(label: "Rest by your fire", cost: 0, earn: 0, dur: 2.2) : nil
        case .bench:
            if rigArea != area { return nil }
            // a rock tumbler grinds away for a week: load it with rough, come back to polished stones
            if xv("tumbler") == 1 && xv("tumbleDay") == 0 && rocks >= 2 { return Offer(label: "Load the rock tumbler with two rough stones", cost: 0, earn: 0, dur: 1.6) }
            // once you're good, folks ask you to teach them
            if xv("wraps") >= 15 && weekday == 2 && !seen.contains(95) && rocks > 0 { return Offer(label: "Teach a neighbor to wire-wrap", cost: 0, earn: 0, dur: 2.4) }
            return rocks > 0 && jewelry < 4 ? Offer(label: "Wire-wrap a pendant", cost: 0, earn: 0, dur: 2.6) : nil
        case .fire:
            if (dayT > 0.7 || dayT < 0.02) && !seen.contains(76) { return Offer(label: "Pull up a chair at " + neighbor(sp.x > 1400 ? 2 : 4).0 + "'s fire", cost: 0, earn: 0, dur: 2.2) }
            return wood > 0 ? Offer(label: "Sell " + neighbor(sp.x > 1400 ? 2 : 4).0 + " a bundle of firewood", cost: 0, earn: 10, dur: 0.9) : nil
        case .host:
            // permits come from the contact station by the entrance, open 9 to 4 every day
            let isOpenNow = hour() >= 9 && hour() < 16
            if sp.arg == 3 { return permitDays < 4 ? Offer(label: "Pay the host: 14-day permit, cash or check", cost: 40, earn: 0, dur: 1.2) : nil }
            if sp.arg == 1 { return isOpenNow && permitDays < 4 ? Offer(label: "Check in: 14-day permit and decal", cost: 40, earn: 0, dur: 1.2) : nil }
            if sp.arg == 2 { return isOpenNow && permitDays < 300 ? Offer(label: "Season permit and decal, good to April 15", cost: 180, earn: 0, dur: 1.2) : nil }
            // Monday, Wednesday and Friday a walking group heads out from the host's site at sunset
            if [1, 3, 5].contains(weekday) && dayT > 0.56 && dayT < 0.66 && !seen.contains(100) { return Offer(label: "Join the sunset walking group", cost: 0, earn: 0, dur: 2) }
            // Saturday evening the hosts put on a potluck: bring a dish, meet the whole loop
            if weekday == 6 && dayT > 0.55 && dayT < 0.78 && !seen.contains(84) { return Offer(label: "Saturday potluck at the host's: bring a dish", cost: 4, earn: 0, dur: 2.2) }
            return wood < 10 ? Offer(label: "Buy a firewood bundle from the host", cost: 7, earn: 0, dur: 0.8) : nil
        case .station:
            return inRig && rig != .tent && !seen.contains(11) ? Offer(label: "Dump tanks and fill water", cost: 0, earn: 0, dur: 2) : nil
        case .outhouse:
            // a vault toilet is a stop, not a place to spend the day
            return health < 96 && hourStamp - xv("outT") >= 3 ? Offer(label: "Use the outhouse", cost: 0, earn: 0, dur: 1.0) : nil
        case .board:
            if business > 0 && adDays == 0 { return Offer(label: "Post an ad: " + BIZ[business - 1].name, cost: 10, earn: 0, dur: 1.2) }
            if xv("dogQ\(year)") == 2 { return Offer(label: "Call the number on the flyer: Biscuit's going home", cost: 0, earn: 0, dur: 1.4) }
            if xv("dogQ\(year)") == 0 && day > 10 && day % 9 == 0 && !seen.contains(99) { return Offer(label: "Take a LOST DOG flyer off the board", cost: 0, earn: 0, dur: 0.8) }
            if weekday == 6 && odd < 3 && !seen.contains(83) { return Offer(label: "Saturday yard sales: dig through a neighbor's boxes", cost: 6, earn: 0, dur: 2.2) }
            if !seen.contains(23) && health > 15 { let j = JOBS[day % JOBS.count]; return Offer(label: "Odd job: " + j.0, cost: 0, earn: j.1, dur: 2.6) }
            return Offer(label: "Read the board", cost: 0, earn: 0, dur: 0.4)
        case .grocery:
            // short on money: the church hall serves a free community lunch, and nobody asks questions
            // doing well: the food bank in town always needs it
            if money > 2500 && day - xv("gaveDay") >= 7 && health >= 96 { return Offer(label: "Donate to the town food bank", cost: 100, earn: 0, dur: 1.2) }
            if money < 15 && health < 80 && !seen.contains(79) { return Offer(label: "Free community lunch at the church hall", cost: 0, earn: 0, dur: 1.6) }
            return health < 96 ? Offer(label: "Groceries, and meals to pack", cost: 15, earn: 0, dur: 1.0) : nil
        case .gemworld:
            if xv("tumbler") == 0 && rig != .tent && day % 3 == 0 && day > 4 { return Offer(label: "A used rock tumbler, half price", cost: 45, earn: 0, dur: 1.2) }
            return rocks < packCap ? Offer(label: "Rough rock to work (\(left(i)) left today)", cost: rockBuy + 14, earn: 0, dur: 1.0) : nil
        case .park:
            if on(EV_ORR) && !seen.contains(88) { return Offer(label: "Off-Road Rendezvous: side-by-sides, rides and vendors", cost: 0, earn: 0, dur: 2) }
            if on(EV_WESTERN) { return seen.contains(16) ? nil : Offer(label: "Cowboy poetry and live country music", cost: 0, earn: 0, dur: 2) }
            if on(EV_RTR) { return seen.contains(12) ? nil : Offer(label: "Rubber Tramp Rendezvous: free workshops on solar, builds and boondocking", cost: 0, earn: 0, dur: 2) }
            if weekday == 0 && dayT < 0.3 && !seen.contains(81) { return Offer(label: "Sunday pancake breakfast, by donation", cost: 5, earn: 0, dur: 1.6) }
            if dayT < 0.4 && !seen.contains(19) { return Offer(label: "Play pickleball", cost: 0, earn: 0, dur: 2.2) }
            return health < 96 && !seen.contains(14) ? Offer(label: "Rest in the shade", cost: 0, earn: 0, dur: 1.6) : nil
        case .hall:
            return business < BIZ.count ? Offer(label: "License: " + BIZ[business].name, cost: BIZ[business].cost, earn: 0, dur: 2.2) : nil
        case .yacht:
            return seen.contains(10) ? nil : Offer(label: "Burger and karaoke", cost: 12, earn: 0, dur: 1.6)
        case .lot:
            guard let n = nextRig() else { return nil }
            return Offer(label: "Trade up: " + RIGS[n.rawValue].name, cost: lotPrice(n), earn: 0, dur: 2.2)
        case .rides:
            let n = toy + 1
            return n < TOYS.count ? Offer(label: (toy >= 0 ? "Trade up: " : "") + TOYS[n].name, cost: toyPrice(n), earn: 0, dur: 2) : nil
        case .solar:
            if rig == .tent { return nil }
            return panels < 2 ? Offer(label: panels == 0 ? "Solar panel, installed" : "Second solar panel", cost: panels == 0 ? 120 : 200, earn: 0, dur: 1.6) : nil
        case .beerbelly:
            if seen.contains(44) { return nil }
            if money > 1500 && day - xv("roundDay") >= 7 { return Offer(label: "Buy a round for the whole bar", cost: 45, earn: 0, dur: 1.6) }
            return Offer(label: day == 80 ? "St. Patrick's Day: a green beer at Beer Belly's" : "A cold one at Beer Belly's", cost: 6, earn: 0, dur: 1.6)
        case .carls:
            return seen.contains(45) || hour() < 6 || hour() >= 23 ? nil : Offer(label: inRig ? "Drive-thru burger" : "Burger and fries", cost: 9, earn: 0, dur: 1.4)
        case .terribles:
            return seen.contains(46) ? nil : Offer(label: "Coffee to go from the counter", cost: 6, earn: 0, dur: 1.2)
        case .tools:
            if rig == .tent { return nil }
            for u in TOOL_UPS where !upgrades.contains(u) { return Offer(label: UPGRADES[u].0, cost: UPGRADES[u].1, earn: 0, dur: 1.8) }
            return nil
        case .camel:
            return camels.contains(sp.arg) ? nil : Offer(label: "Photograph the camel sculpture", cost: 0, earn: 0, dur: 1.2)
        case .dogpark:
            return hasDog && !seen.contains(22) ? Offer(label: "Let your dog run", cost: 0, earn: 0, dur: 2) : nil
        case .stray:
            return hasDog ? nil : Offer(label: "Share your sandwich with the stray", cost: 5, earn: 0, dur: 2.4)
        case .pizza:
            if seen.contains(24) { return nil }
            // Friday nights there's a band on the patio
            if day == 49 && dayT > 0.6 && hour() < 22 { return Offer(label: "Valentine's supper: a heart-shaped pizza", cost: 22, earn: 0, dur: 2) }
            if weekday == 5 && dayT > 0.66 && hour() < 22 { return Offer(label: "Friday night: pizza and a band on the patio", cost: 18, earn: 0, dur: 2.2) }
            return Offer(label: "Pizza and a cold one", cost: 15, earn: 0, dur: 1.6)
        case .post:
            if day - mailDay >= 7 { return Offer(label: "Pick up your General Delivery mail", cost: 0, earn: 0, dur: 1.2) }
            // a pendant for somebody back home, once a week
            if !jewelVals.isEmpty && day - xv("sentDay") >= 7 { return Offer(label: "Mail a pendant to family back home", cost: 4, earn: 0, dur: 1.4) }
            return nil
        case .pool:
            return seen.contains(43) ? nil : Offer(label: "Day pass: swim in the new pool", cost: 8, earn: 0, dur: 2.4)
        case .laundry:
            return seen.contains(25) ? nil : Offer(label: "Shower and laundry", cost: 11, earn: 0, dur: 2)
        case .tour:
            return on(EV_SKOOL) && !seen.contains(28) ? Offer(label: "Tour a converted bus", cost: 0, earn: 0, dur: 1.4) : nil
        case .shop:
            if sp.arg == 0 && wood <= 5 { return Offer(label: "Buy 5 firewood bundles", cost: 25, earn: 0, dur: 1.2) }
            // stock the pantry for trips out of town: cans, tortillas, peanut butter
            if sp.arg == 0 && xv("pantry") < 3 { return Offer(label: "Stock the pantry for trips out", cost: 18, earn: 0, dur: 1.2) }
            if (sp.arg == 1 || sp.arg == 5) && rig != .tent && propane < 90 { return Offer(label: "Fill propane", cost: Int((100 - propane) * 0.3) + 4, earn: 0, dur: 1.4) }
            if sp.arg == 8 && !seen.contains(62) { return Offer(label: "A bag of fresh jerky for the road", cost: 9, earn: 0, dur: 1.2) }
            if sp.arg == 10 && !seen.contains(64) { return Offer(label: "Senior coffee and a booth by the window", cost: 2, earn: 0, dur: 1.6) }
            if sp.arg == 11 && !seen.contains(65) { return Offer(label: "Stock up: snacks, batteries, a tarp", cost: 8, earn: 0, dur: 1.2) }
            if sp.arg == 12 && !seen.contains(66) { return Offer(label: "Antojitos at Echate", cost: 7, earn: 0, dur: 1.6) }
            if sp.arg == 13 && !seen.contains(67) { return Offer(label: "Grab a few things", cost: 6, earn: 0, dur: 1.2) }
            if sp.arg == 14 && !seen.contains(68) { return Offer(label: "Walk the dealer rows", cost: 0, earn: 0, dur: 2.2) }
            if sp.arg == 15 && !seen.contains(69) { return Offer(label: "Cleaning and a checkup", cost: 45, earn: 0, dur: 2.4) }
            if sp.arg == 16 && !seen.contains(70) { return Offer(label: "Pick out a cactus for camp", cost: 12, earn: 0, dur: 1.6) }
            // Presidents' Day weekend is the busiest of the year at Glamis
            if sp.arg == 17 && day >= 48 && day <= 50 && !seen.contains(103) { return Offer(label: "Presidents' Day weekend on the dunes: watch the hill climbs", cost: 0, earn: 0, dur: 2.2) }
            if sp.arg == 17 && !seen.contains(71) { return Offer(label: "Ice, water and a weekly dune permit", cost: 25, earn: 0, dur: 1.4) }
            if sp.arg == 18 && (weekday == 2 || weekday == 4) && dayT > 0.66 && hour() < 21 && !seen.contains(85) { return Offer(label: "Bingo night at the community center", cost: 5, earn: 0, dur: 2.6) }
            if sp.arg == 18 && !seen.contains(72) && dayT < 0.66 { return Offer(label: "Line dancing at the QIA", cost: 2, earn: 0, dur: 2.4) }
            // Tuesday evenings the gem club meets: show-and-tell, a talk, and tips on where the agate is
            if sp.arg == 19 && weekday == 2 && dayT > 0.6 && dayT < 0.75 && !seen.contains(105) { return Offer(label: "Tuesday gem club meeting: show-and-tell", cost: 0, earn: 0, dur: 2.2) }
            if sp.arg == 19 && !seen.contains(73) {
                // one class a winter teaches you the saw and the wheels; after that, club members grind their own
                if xv("cabClass") != year { return Offer(label: "Take a cabbing class", cost: 15, earn: 0, dur: 2.8) }
                if rocks > 0 { return Offer(label: "Grind and polish a cab from your rough", cost: 4, earn: 0, dur: 2.6) }
            }
            if sp.arg == 9 && !seen.contains(63) { return Offer(label: "Coffee at Camel Camp", cost: 4, earn: 0, dur: 1.6) }
            return nil
        case .cleanup:
            return seen.contains(21) || health < 15 ? nil : Offer(label: "Pick up trash with the cleanup crew", cost: 0, earn: 0, dur: 2.4)
        case .radio:
            if on(EV_TCR) && !seen.contains(89) { return Offer(label: "Truck Camper Rally: tour the rigs and swap tips", cost: 0, earn: 0, dur: 2.2) }
            return on(EV_QFEST) && !seen.contains(17) ? Offer(label: "Get on the air with the hams", cost: 0, earn: 0, dur: 2.2) : nil
        case .computer:
            if rig == .tent || upgrades.contains(UP_STARLINK) { return nil }
            return Offer(label: UPGRADES[UP_STARLINK].0, cost: UPGRADES[UP_STARLINK].1, earn: 0, dur: 2)
        case .panorama:
            return on(EV_PAN) && !detector ? Offer(label: "Metal detector", cost: 150, earn: 0, dur: 1.4) : nil
        case .vendors:
            guard let e = tysonShow() else { return nil }
            if e == EV_GEM { return rocks < packCap ? Offer(label: "Mineral specimen", cost: rockBuy, earn: 0, dur: 1.0) : nil }
            if e == EV_SELL { return odd < 3 ? Offer(label: "Swap-meet oddity", cost: oddBuy, earn: 0, dur: 1.0) : nil }
            return nil
        case .office:
            return tysonShow() != nil && boothDay != day ? Offer(label: "Vendor space for today", cost: 20, earn: 0, dur: 1.4) : nil
        case .booth:
            return boothOpen(i) ? sellOffer() : nil
        case .bigtent:
            guard on(EV_RV), let n = nextRig() else { return nil }
            return Offer(label: "Show deal: " + RIGS[n.rawValue].name, cost: lotPrice(n) * 85 / 100, earn: 0, dur: 2.2)
        case .mine:
            return health > 20 ? Offer(label: "Explore the old mine (\(left(i)) left today)", cost: 0, earn: 0, dur: 3) : nil
        case .detect:
            return detector ? Offer(label: "Swing the detector (\(left(i)) left today)", cost: 0, earn: 0, dur: 2.6) : nil
        case .rockhound:
            return rocks < packCap && health > 10 ? Offer(label: "Look for quartz (\(left(i)) left today)", cost: 0, earn: 0, dur: 2.2) : nil
        case .landmark:
            if sp.arg >= 11 && sp.arg <= 13 && !(hour() >= 10 && hour() < 17) { return nil }
            if sp.arg == 29 && on(EV_WINTER) && !seen.contains(90) { return Offer(label: "Winterfest on McCulloch Boulevard: 200 vendors", cost: 0, earn: 0, dur: 2.2) }
            if sp.arg == 30 && on(EV_OASIS) && !seen.contains(91) { return Offer(label: "Midnight at the Oasis: a thousand classic cars", cost: 10, earn: 0, dur: 2.4) }
            if sp.arg == 15 && xv("photoQ\(year)") == 1 { return Offer(label: "Give the museum the old stage-station photo", cost: 0, earn: 0, dur: 1.4) }
            if sp.arg == 4 && xv("painted") == 1 { return Offer(label: "Leave your painted rock along the garden path", cost: 0, earn: 0, dur: 1.2) }
            // the museum takes volunteers on Wednesdays once you know the place
            if sp.arg == 15 && xv("sight15") == year && weekday == 3 && dayT < 0.55 && !seen.contains(87) { return Offer(label: "Volunteer as a museum docent for the afternoon", cost: 0, earn: 0, dur: 2.6) }
            // a sight counts once a winter; after that it's somewhere you've been
            return seen.contains(sp.arg) || xv("sight\(sp.arg)") == year ? nil : Offer(label: LANDMARKS[sp.arg], cost: sp.arg == 11 ? 20 : (sp.arg == 13 ? 75 : 0), earn: 0, dur: sp.arg == 13 ? 3 : 1.5)
        case .river:
            if health < 60 && !seen.contains(74) { return Offer(label: "Sit by the river", cost: 0, earn: 0, dur: 2.2) }
            // fishing: an Arizona license is bought online, good for a year
            if xv("fishlic") != year { return Offer(label: "Buy a fishing license on your phone", cost: 55, earn: 0, dur: 1.2) }
            if hour() >= 6 && hour() < 22 && (xv("fishd") != day || xv("fishn") < 3) { return Offer(label: hour() >= 19 ? "Night fishing for catfish by lantern" : "Cast a line", cost: 0, earn: 0, dur: 3) }
            return health < 96 && !seen.contains(74) ? Offer(label: "Sit by the river", cost: 0, earn: 0, dur: 2.2) : nil
        case .watch:
            if sp.arg == 16 && dayT < 0.5 { return nil }
            return !fieldNotes.contains(sp.arg) ? Offer(label: "Watch quietly: " + wildOf(sp.arg).0, cost: 0, earn: 0, dur: 2.2) : nil
        case .village:
            if !fieldNotes.contains(20) { return Offer(label: "Visit the river village", cost: 0, earn: 0, dur: 2.4) }
            if seen.contains(39) { return nil }
            if day % 3 == 0 { return Offer(label: "Play hoop and pole with the village kids", cost: 0, earn: 0, dur: 2.4) }
            if day % 3 == 1 { return Offer(label: "Help grind mesquite pods", cost: 0, earn: 0, dur: 2.6) }
            return rocks > 0 ? Offer(label: "Trade a stone for a painted pot", cost: 0, earn: 0, dur: 1.8) : nil
        case .labyrinth:
            return seen.contains(40) ? nil : Offer(label: "Walk the labyrinth to the middle", cost: 0, earn: 0, dur: 6)
        case .magic:
            return seen.contains(41) ? nil : Offer(label: "Say hello at the Magic Circle", cost: 0, earn: 0, dur: 1.6)
        case .hike where sp.arg >= 10:
            if seen.contains(sp.arg == 10 ? 51 : 52) || health < 20 { return nil }
            if sp.arg == 11 && canRideTrail { return Offer(label: "Ride the Ridgeline Jeep Trail", cost: 0, earn: 0, dur: 1.2) }
            return Offer(label: sp.arg == 10 ? "Hike the Dome Rock Trail" : "Hike the Ridgeline Jeep Trail", cost: 0, earn: 0, dur: 1.2)
        case .hike:
            if sp.arg == 2 { return !seen.contains(36) ? Offer(label: "Duck under the cable for a closer look", cost: 0, earn: 0, dur: 1.4) : nil }
            if sp.arg == 1 { return !seen.contains(30) ? Offer(label: "Walk the fence line to the figures", cost: 0, earn: 0, dur: 1.8) : nil }
            return !seen.contains(29) && health > 15 ? Offer(label: "Hike up to the palms", cost: 0, earn: 0, dur: 2.6) : nil
        case .bar:
            return barOpen && !seen.contains(31) ? Offer(label: "A cold drink and live music", cost: 12, earn: 0, dur: 1.8) : nil
        case .skoolie:
            return on(EV_SKOOL) && odd < 3 ? Offer(label: "Cow skull or other oddity", cost: oddBuy, earn: 0, dur: 1.0) : nil
        case .circle:
            return on(EV_SKOOL) && !seen.contains(13) ? Offer(label: "Potluck at the circle", cost: 0, earn: 0, dur: 2) : nil
        case .cabin:
            if sp.arg == 1 { return seen.contains(60) ? nil : Offer(label: "Look around Joseph Cone's cabins", cost: 0, earn: 0, dur: 2) }
            if sp.arg == 2 { return seen.contains(61) ? nil : Offer(label: "Look around the stone cabin ruin", cost: 0, earn: 0, dur: 1.6) }
            return health > 15 ? Offer(label: "Search the old cabin", cost: 0, earn: 0, dur: 2.2) : nil
        case .camelkiss:
            return on(EV_CAMEL) && !seen.contains(50) ? Offer(label: "Kiss the camel for a photo", cost: 3, earn: 0, dur: 2.2) : nil
        case .parade:
            return on(EV_PARADE) && !seen.contains(15) ? Offer(label: "Watch the Hi Jolly Parade", cost: 0, earn: 0, dur: 2) : nil
        case .rvpark:
            if !resident { return Offer(label: "Year-round site", cost: 600, earn: 0, dur: 2.4) }
            if weekday == 4 && dayT > 0.64 && dayT < 0.76 && !seen.contains(101) { return Offer(label: "Thursday poker in the park clubhouse", cost: 10, earn: 0, dur: 2.4) }
            if dayT > 0.72 { return Offer(label: "Turn in at your site", cost: 0, earn: 0, dur: 1.2) }
            return health < 96 ? Offer(label: "Rest at your site", cost: 0, earn: 0, dur: 2) : nil
        case .house:
            if !house { return Offer(label: "Buy the house", cost: 20000, earn: 0, dur: 3) }
            if dayT > 0.72 { return Offer(label: "Turn in at home", cost: 0, earn: 0, dur: 1.2) }
            return health < 96 ? Offer(label: "Rest at home", cost: 0, earn: 0, dur: 2) : nil
        }
    }

    /// Why a spot has nothing to offer right now.
    func note(_ i: Int) -> String {
        let sp = spots[i]
        if inRig { return sp.kind == .station ? "Done for today" : "Tap your rig to get out" }
        if left(i) <= 0 {
            switch sp.kind {
            case .gemworld, .vendors, .skoolie: return "Sold out of that today. More tomorrow"
            case .mine: return "Explored enough for one day"
            case .fire: return "They have plenty of wood for tonight"
            case .cabin: return sp.arg >= 1 ? "Look, take pictures, and leave everything where it is" : "You've been through the cabin today"
            case .booth: return "A good day at the booth. Pack up till tomorrow"
            default: return "Picked over for today. Come back tomorrow"
            }
        }
        switch sp.kind {
        case .wash: return weather == 3 ? "The wash is running. Stay out of it" : "No wood gathering on BLM land. Buy bundles in town"
        case .camp:
            if rigArea != area { return "Your rig is parked at " + areaName(rigArea) }
            if (area == .midland || area == .mulemtn || area == .imperial) && permitDays <= 0 { return "Pay at the host site by the entrance first" }
            if area == .ltva && permitDays <= 0 { return "Your permit ran out. Check in at the contact station by the entrance" }
            return "Home. You feel fine"
        case .bench:
            if rigArea != area { return "Your tools are with your rig" }
            return jewelry >= 4 ? "Plenty made. Sell them from a booth at a show" : "Bring rough rock to work. Gem World on Main Street sells it, or dig your own at a wash"
        case .fire: return neighbor(sp.x > 1400 ? 2 : 4).0 + " needs firewood. Big Market on Main Street sells it" + (area == .ltva ? ", and so does the camp host by the entrance" : "")
        case .host:
            if sp.arg == 0 { return "Camp host Gloria: permits are at the contact station by the entrance" }
            if sp.arg == 3 { return permitDays > 300 ? "Your season decal is on the windshield" : "Your permit is good for \(permitDays) more days" }
            if !(hour() >= 9 && hour() < 16) { return "Closed. Open 9 to 4 daily. Camp tonight and check in in the morning" }
            return permitDays > 300 ? "Your season decal is on the windshield" : "Your permit is good for \(permitDays) more days"
        case .station: return rig == .tent ? "Tents don't need it" : (seen.contains(11) ? "Done for today" : "Drive your rig over to dump and fill")
        case .outhouse: return hourStamp - xv("outT") < 3 ? "You went not long ago" : "You're good for now"
        case .pizza: return "Back tomorrow for another slice"
        case .post: return "Next mail in \(7 - (day - mailDay)) days"
        case .pool: return "One swim a day. The water was perfect"
        case .laundry: return seen.contains(25) ? "Clean as a whistle" : "You're clean enough"
        case .tour: return on(EV_SKOOL) ? "One open house a day. Back tomorrow" : "Bus open houses during Skooliepalooza"
        case .shop: return ["Hardware, groceries and RV basics", "RV spaces and propane", "Prescriptions. Call ahead in summer", "Parts for the rig", "Fresh meat, deli and quick groceries", "RV spaces and propane fills", "Military surplus and RV supplies. Look around all you like", "Diesel, showers, and Taco Belly inside for a hot meal", "More than 25 kinds of jerky and a wall of hot sauce", "Coffee, a chair in the shade and good conversation", "Half the snowbirds in town are in here drinking senior coffee", "Snacks, batteries and a tarp. The general salutes you", "Antojitos, made fresh", "Paper towels, snacks and a phone charger. Close enough", "Rock, gem and mineral show: row after row of dealers", "Cleanings, crowns and implants, about half what they cost at home", "Cacti and succulents grown right here in the desert", "Ice, water, gas, and your dune permit", "Bingo, line dancing, concerts, and the Pow Wow rock show every January", "Lapidary classes and club meetings, all season"][max(0, min(19, sp.arg))]
        case .board:
            if seen.contains(23) { return business > 0 ? "Your ad is up \(adDays) more days. New jobs tomorrow" : "New odd jobs go up every morning" }
            if business == 0 { return "Too worn out for work. Rest first" }
            return "Your ad is up \(adDays) more days"
        case .grocery: return "You're not hungry"
        case .gemworld: return "Pack is full"
        case .park:
            if on(EV_WESTERN) { return "See you tomorrow at Western Days" }
            if on(EV_RTR) { return "See you tomorrow at the Rendezvous" }
            return "Rubber Tramp Rendezvous: " + EVENTS[EV_RTR].when
        case .hall: return "You run every business in town"
        case .yacht: return "Back tomorrow night"
        case .lot: return "Top of the line. Nothing bigger here"
        case .rides: return "Nothing faster for sale"
        case .solar: return rig == .tent ? "Solar needs a roof. Trade up first" : "Two panels up. You're set for sun"
        case .beerbelly: return "See you tomorrow at day care"
        case .carls: return hour() < 6 || hour() >= 23 ? "Closed. Opens at 6 AM" : "Come back tomorrow"
        case .terribles: return "Rows of pumps, EV chargers out back"
        case .tools: return rig == .tent ? "Gear needs a rig. Trade up first" : "Your rig is fully kitted out"
        case .camel: return "On the tour: \(camels.count) of \(CAMELS) camels"
        case .dogpark: return hasDog ? "Tired dog, happy dog" : "Off-leash, away from cholla and coyotes"
        case .stray: return "Your dog came from here"
        case .cleanup: return seen.contains(21) ? "The desert looks better. Back tomorrow" : "Too worn out. Rest first"
        case .radio: return on(EV_QFEST) || on(EV_TCR) ? "See you tomorrow" : "Quartzfest: " + EVENTS[EV_QFEST].when + ". Truck Camper Rally: " + EVENTS[EV_TCR].when
        case .computer: return rig == .tent ? "A dish needs a roof. Trade up first" : "Your dish is up. Your page reaches twice as far"
        case .panorama: return on(EV_PAN) ? "Try the old placer diggings at Dome Rock" : "Open " + EVENTS[EV_PAN].when
        case .vendors:
            guard let e = tysonShow() else { return "Next show: " + nextOf([EV_GEM, EV_SELL, EV_CRAFT]) }
            if e == EV_CRAFT { return "Crafts and art. Sell your pendants from a booth" }
            if e == EV_GEM { return "Pack is full. Tap the tables to look closer" }
            return "Pack is full. Sell from a booth"
        case .office: return tysonShow() == nil ? "Closed between shows" : "Your space is paid for today"
        case .booth:
            if sp.arg == 1 { return on(EV_SKOOL) ? "Nothing to sell" : "Skooliepalooza: " + EVENTS[EV_SKOOL].when }
            if tysonShow() == nil { return "Booths only during shows" }
            return boothDay == day ? "Nothing to sell" : "Rent vendor space at the show office"
        case .bigtent: return on(EV_RV) ? "Top of the line already" : "Sports, Vacation & RV Show: " + EVENTS[EV_RV].when
        case .mine: return "Too worn out. Rest first"
        case .detect: return "You need a metal detector from Prospectors Panorama"
        case .rockhound: return rocks >= packCap ? "Pack is full" : "Too worn out. Rest first"
        case .landmark: return sp.arg >= 11 && sp.arg <= 13 && !(hour() >= 10 && hour() < 17) ? "Open 10 to 5, every day through the winter" : (xv("sight\(sp.arg)") == year ? "Seen it this winter. \(xv("sights\(year)")) sights so far" : "You've been here today")
        case .river: return xv("fishd") == day && xv("fishn") >= 3 ? "Fished out for today. Best so far: \(Double(xv("bigfish")) / 10) lb" : (hour() >= 22 || hour() < 6 ? "Too late to fish. Back at first light" : "The river's nice today")
        case .watch: return sp.arg == 16 && !fieldNotes.contains(16) ? "Big cat tracks in the mud. Come back toward dusk" : "In your field notes. Sit and watch as long as you like"
        case .village: return seen.contains(39) ? "They wave as you pass. Come back tomorrow" : "Bring a stone to trade for a pot"
        case .labyrinth: return "You've walked it today. Getting to the middle is the point"
        case .magic: return "Good people. No photos here"
        case .hike where sp.arg >= 10:
            return health < 20 ? "Too worn out for the mountain. Rest first" : "One climb a day on each trail is plenty"
        case .hike:
            if sp.arg == 2 { return "Stay outside the fence. One footprint lasts for centuries here" }
            if sp.arg == 1 { return "You've seen them today. Stay outside the fences" }
            return seen.contains(29) ? "One climb a day is plenty" : "Too worn out. Rest first"
        case .bar: return barOpen ? "Back next weekend" : "Open Saturdays and Sundays, noon to sunset"
        case .skoolie: return on(EV_SKOOL) ? "Pack is full" : "Skooliepalooza: " + EVENTS[EV_SKOOL].when + " (projected)"
        case .circle: return on(EV_SKOOL) ? "See you tomorrow" : "Skooliepalooza: " + EVENTS[EV_SKOOL].when + " (projected)"
        case .cabin: return "Too worn out. Rest first"
        case .camelkiss: return on(EV_CAMEL) ? "One kiss a day. She has standards" : "Camelpalooza: " + EVENTS[EV_CAMEL].when
        case .parade: return on(EV_PARADE) ? "What a parade" : "Hi Jolly Parade: " + EVENTS[EV_PARADE].when
        case .rvpark: return "Your site. You feel fine"
        case .house: return "Home. You feel fine"
        }
    }

    /// What's under the coil, once you've pinpointed it.
    private func detectDig(_ q: Int, _ x: Double) {
        // most beeps out here are trash; the old placer ground is where the gold turns up
        // a sloppy pinpoint digs the junk; a good one finds the real target
        let r = q == 0 ? Double.random(in: 0..<0.5) : (q == 2 ? 0.48 + Double.random(in: 0..<0.52) : Double.random(in: 0..<1))
        let goldy = area == .dome || area == .roadrunner || area == .plomosa
        let junk = ["A pull tab", "A rusted can lid", "A bent nail", "A shotgun shell base", "Foil from somebody's lunch", "A square nail, a hundred years old", "A bottle cap", "Hot rock: just iron in the stone", "A bit of baling wire", "A spent brass casing"]
        if r < 0.48 { float(junk[Int.random(in: 0..<junk.count)], x, CREAM); ext["junk", default: 0] += 1; if xv("junk") == 25 { hint("junk", "Twenty-five pieces of trash dug and packed out. Detectorists say the desert's cleaner for every one.") } }
        else if r < 0.7 { let g = Int(rnd(1, 6)); money += Double(g); float("Old coins +\(g)", x, GOLD) }
        else if r < 0.84 && odd < 3 { odd += 1; float(["A rusty spur", "An old tobacco tin", "A brass harness buckle", "A mule shoe", "A 1940s Army button", "A Camp Bouse tank-track pin", "A square-nail hinge off a mine door", "A brass cartridge from the 1890s", "A miner's pick head"][Int.random(in: 0..<9)], x, CREAM) }
        else if r < (goldy ? 0.93 : 0.87) { let g = Int(rnd(40, 120)); money += Double(g); float("Gold nugget! +\(g)", x, GOLD); cred += 2; post("a gold nugget", 80) }
        else { float("A deep signal. Just a big iron bolt", x, CREAM) }
    }

    /// The fish on the end of the line, once the hook is set.
    private func fishCatch(_ q: Int, _ x: Double, _ night: Bool) {
                // winter water is cold and the bite is slow; dusk helps
                if q == 0 { float(["It spat the hook", "Set it too soft. Gone", "A big swirl, then nothing"][Int.random(in: 0..<3)], x, CREAM); return }
                // a clean hook-set lands the better fish
                let r = max(Double.random(in: 0..<1) - (dayT > 0.55 ? 0.12 : 0), q == 2 ? 0.62 : 0.3)
                let fish: [(String, Double, Double, Bool)] = [("channel catfish", 1.5, 6, true), ("bluegill", 0.3, 0.8, true), ("redear sunfish", 0.4, 1.2, true), ("largemouth bass", 1, 5, false), ("smallmouth bass", 0.8, 3, false), ("striped bass", 2, 9, true), ("common carp", 3, 12, false), ("flathead catfish", 5, 30, true)]
                if r < 0.45 {
                    float(["Nothing. A nibble, maybe", "Snagged on a tamarisk root", "Lost your bait to something", "A pelican watched you catch nothing"][Int.random(in: 0..<4)], x, CREAM)
                } else if r > 0.985 {
                    // the razorback sucker is endangered: back it goes, gently
                    cred += 3
                    float("A razorback sucker! Endangered. Released", x, GOLD)
                    hintT = 0
                    hint("razorback", "Razorback suckers once filled the Colorado. They're endangered now, raised in hatcheries and put back. Always release one.")
                    post("a razorback sucker, released", 60)
                } else {
                    // after dark it's catfish or nothing
                let k = night ? (Double.random(in: 0..<1) < 0.7 ? 0 : 7) : min(fish.count - 1, Int(pow(Double.random(in: 0..<1), q == 2 ? 1.1 : 1.8) * Double(fish.count)))
                    let f = fish[k]
                    let lb = ((f.1 + pow(Double.random(in: 0..<1), 2.2) * (f.2 - f.1)) * 10).rounded() / 10
                    ext["fishcaught", default: 0] += 1
                    if xv("fk\(k)") == 0 { ext["fk\(k)"] = 1; if k >= 5 { hintT = 0; hint("fk\(k)", "First " + f.0 + " of your life. Into the log it goes.") } }
                    let tenths = Int(lb * 10)
                    if tenths > xv("bigfish") {
                        if xv("bigfish") > 0 { cred += 1; post("a new personal best: a \(lb) lb " + f.0, 40) }
                        ext["bigfish"] = tenths; ext["bigkind"] = k
                    }
                    // a good day on the river means a fish fry back at camp
                    if xv("fishn") == 3 && f.3 && !seen.contains(80) { seen.insert(80); cred += 2; hintT = 0; hint("fishfry\(day)", "Three casts, a full stringer. Fish fry at camp tonight, and the neighbors bring the sides.") }
                    if xv("fishcaught") == 10 { hintT = 0; hint("fish10", "Ten fish out of the Colorado. Your best so far: \(Double(xv("bigfish")) / 10) lb.") }
                    if f.3 { health = min(100, health + 12); float("A \(lb) lb " + f.0 + ". Supper", x, GOLD) }
                    else { float("A \(lb) lb " + f.0 + ". Photo, then back it goes", x, GOLD) }
                }
    }

    private func complete(_ i: Int, _ o: Offer) {
        let sp = spots[i]
        let x = sp.x
        dug["\(area.rawValue)-\(i)", default: 0] += 1
        if o.label.hasPrefix("Coax the lost") {
            ext["dogQ\(year)"] = 2
            health = max(0, health - 4)
            float("A tan heeler, thirsty and scared. He licks your hand", x, GOLD)
            hintT = 0
            hint("dogfound\(year)", "That's Biscuit, from the flyer. Take him to the community board on Main Street and call the number.")
            events.append(1)
            return
        }
        if o.label.hasPrefix("Follow the old map") {
            ext["mapQ\(year)"] = 2
            health = max(0, health - 10)
            let g = Int(rnd(120, 260))
            money += Double(g)
            if odd < 3 { odd += 1 }
            cred += 3
            float("Under a flat rock by the old cabin: a coffee can of nuggets. +\(g)", x, GOLD)
            hintT = 0
            hint("mapdone\(year)", "Whoever drew that map never came back for their stash. Some old-timer's luck, finally spent.")
            post("treasure from an old map", 90)
            events.append(5); events.append(1)
            return
        }
        switch sp.kind {
        case .park, .radio, .circle, .parade, .bigtent, .vendors: stats[6] += 1
        case .booth:
            stats[4] += 1
            ext["sold", default: 0] += 1
            if xv("sold") == 12 { hintT = 0; hint("regulars", "People stop at your table on purpose now. Regulars pay a little more, and they tell their friends.") }
        case .mine, .detect, .rockhound: stats[5] += 1
        default: break
        }
        switch sp.kind {
        case .wash:
            break
        case .camp:
            if xv("reqDone") == 0 && o.label == REQUESTS[xv("req") % REQUESTS.count].0 {
                let q = REQUESTS[xv("req") % REQUESTS.count]
                ext["reqDone"] = 1
                ext["helped", default: 0] += 1
                cred += q.3
                health = max(0, health - 4)
                float(q.4, x, GOLD)
                discover("Your neighbor", 0.35)
                if xv("helped") == 10 { hintT = 0; hint("helped10", "Ten favors for the neighbors. Out here, that's how a camp becomes a community.") }
            } else if o.label.hasPrefix("Say goodbye") {
                seen.insert(94)
                ext["bye\(year)", default: 0] += 1
                cred += 2
                float(["Hugs, a phone number, and \"same spot next year?\"", "They left you their extra firewood and a jar of salsa", "A honk and a wave as the rig pulls onto the pavement"][xv("bye\(year)") % 3], x, GOLD)
            } else if o.label.hasPrefix("Walk the dog") {
                seen.insert(96)
                cred += 1
                health = min(100, health + 6)
                float(["Every camp has a dog that wants to say hi", "Stopped to chat at four camps. Took an hour", "Your dog found a jackrabbit. The jackrabbit won", "Biscuits from the lady in the Airstream, for both of you"][day % 4], x, CREAM)
                discover("A dog walker on the loop", 0.25)
            } else if o.label.hasPrefix("Ring in") {
                seen.insert(97)
                cred += 3
                health = min(100, health + 8)
                float("Countdown at the fire, then pots, pans and air horns. Happy New Year", x, GOLD)
                post("New Year's Eve at camp", 50)
            } else if o.label.hasPrefix("Paint a rock") {
                seen.insert(98)
                ext["painted"] = 1
                float(["A roadrunner on a smooth river rock", "A sunset in five colors and a heart", "\"Be kind\" in your best letters"][xv("rocksLeft") % 3], x, CREAM)
                hint("painted", "Take it to Celia's Rainbow Gardens on Main Street. Folks leave painted rocks along the paths.")
            } else if o.label.hasPrefix("Show your visiting") {
                seen.insert(102)
                cred += 2
                health = min(100, health + 10)
                float(["Took them to Hi Jolly's tomb and the gem warehouse", "They bought a geode the size of a melon", "Sat up late talking about the old days", "They're already asking about renting a rig next year"][day - 72], x, GOLD)
                post("a friend visiting from back home", 45)
            } else if o.label.hasPrefix("Watch the big game") {
                seen.insert(104)
                cred += 2
                float("Twenty folding chairs around one TV and a pot of chili", x, GOLD)
            } else if o.label.hasPrefix("Rainy day") {
                seen.insert(93)
                cred += 2
                health = min(100, health + 10)
                let won = Double.random(in: 0..<1) < 0.45
                float(won ? "Skunked them. Twice" : "Lost by a peg. Rematch tomorrow", x, won ? GOLD : CREAM)
            } else if o.label.hasPrefix("Call the pump-out") {
                tanks = 100
                float("Pumped out and topped off with water. No packing up", x, GREEN)
                hint("pumpout", "Mobile pump-out trucks work the long-term areas all winter: pricier than the free dump station, but camp stays put.")
            } else if o.label.hasPrefix("Watch the sunset") {
                seen.insert(86)
                health = min(100, health + 5)
                let sky = weather == 2 ? ["Clouds lit up orange, then pink, then purple", "The best sunsets come with a few clouds. Tonight proved it"] : ["The mountains go flat black against an orange sky", "A green flash? Maybe. You'll say yes", "Pink on the east hills while the west burns gold", "The camp goes quiet while everybody watches"]
                float(sky[(day + Int(x)) % sky.count], x, GOLD)
                if page { post("a desert sunset", weather == 2 ? 40 : 25) }
            } else if o.label.hasPrefix("Turn in") {
                // sleep through to first light
                health = min(100, health + (upgrades.contains(UP_CATALYTIC) || house || resident ? 30 : 22))
                dayT = 0.995
                float("Sleep. The coyotes sing you off", x, CREAM)
                hint("sleep", "Turning in at your camp skips the night. You wake rested at first light.")
            } else if o.label.hasPrefix("Roll up") {
                seen.insert(82)
                float("Rolled up and strapped. Let it blow", x, CREAM)
            } else if o.label.hasPrefix("Stargaze") {
                seen.insert(75)
                health = min(100, health + 8)
                let sky = ["The Milky Way, edge to edge. No city glow out here", "A satellite train crawls across the stars", "Orion over the Dome Rock Mountains", "Three shooting stars in an hour", "Coyotes start up, far off, then stop", "Jupiter so bright it throws a shadow, almost", "The space station slides over, steady and bright", "Cold air, warm blanket, a billion stars", "The Andromeda galaxy, a faint smudge, if you look away from it", "A great horned owl calls from the saguaro next door", "The Pleiades, sharp as salt", "A plane blinking high over the Kofas, headed for Phoenix"]
                // the Quadrantid meteor shower peaks the first week of January
                if day >= 6 && day <= 8 {
                    cred += 1
                    float("Quadrantid meteors! Dozens an hour, streaking out of the north", x, GOLD)
                    post("the Quadrantid meteor shower", 60)
                } else if (day + 9) % 29 == 0 {
                    float("A full moon so bright the saguaros throw shadows", x, CREAM)
                } else {
                    float(sky[(day + year) % sky.count], x, CREAM)
                    if day % 4 == 0 { post("the night sky over camp", 30) }
                }
            } else if o.label.hasPrefix("Coffee") {
                seen.insert(27)
                health = min(100, health + 5)
                cred += 1
                let n = neighbor(0)
                hint("met" + n.0, "You met " + n.0 + ", " + n.1 + ".")
                ask("coffee", "Coffee with " + n.0, n.1.prefix(1).uppercased() + n.1.dropFirst() + ". What do you get talking about?", ["Places worth seeing", "Rockhounding", "Just listen"], x: x)
            } else if rigArea != area {
                rigArea = area
                rigX = x - 60
                campDays = 0
                float("Tent pitched", x, CREAM)
            } else if genOn {
                genOn = false
                float(quietHours ? "Quiet at last" : "Generator off. Nice and quiet", x, CREAM)
            } else if dogCholla {
                dogCholla = false
                float("Flicked it off with the comb, pulled the spines", x, GREEN)
            } else if cred >= 25 && !page {
                page = true
                float("Your page is live", x, GOLD)
                hintT = 0
                followers = cred * 3
                hint("page", "Your Facebook page is up. Landmarks, events, finds and the wildlife all make posts that bring followers. At 1,000 followers it starts paying.")
            } else if dayT > 0.5 && dayT < 0.82 && !seen.contains(18) {
                seen.insert(18)
                cred += 4
                partyDay = day; partyArea = area; partyX = x; partyT = time
                stats[7] += 1
                float("Here they come, chairs and coolers", x, GOLD)
                post("a party at camp", 40)
            } else {
                health = min(100, health + (upgrades.contains(UP_AWNING) ? 32 : 20))
                float(upgrades.contains(UP_AWNING) ? "Rested in the shade" : "Rested", x, GREEN)
            }
        case .bench:
            if o.label.hasPrefix("Teach") {
                seen.insert(95)
                cred += 3
                float(["Her first wrap is crooked. Her second is lovely", "He bought his own pliers on the spot", "Now there are two benches going at this camp"][day % 3], x, GOLD)
                break
            }
            if o.label.hasPrefix("Load") {
                ext["tumbleA"] = rockVals.removeFirst(); ext["tumbleB"] = rockVals.removeFirst()
                ext["tumbleDay"] = day + 7
                float("Grit, water, and a week of grinding", x, CREAM)
                hint("tumble", "Tumbling takes a week of coarse, medium and fine grit, then polish. Come back in seven days.")
                break
            }
            let v = rockVals.removeFirst()
            // practice shows: tighter loops, cleaner bails, better prices
            let wrapSkill = min(10, xv("wraps") / 3)
            ext["wraps", default: 0] += 1
            ext["wrapV"] = v + Int(rnd(14, 28)) + wrapSkill * 3
            startSkill("wrap", "Wrap the stone", "Three bends: tap in the green for each tight, even loop", tries: 3, width: 0.15 + Double(wrapSkill) * 0.006, speed: 2.6, x: x, label: "")
            if xv("wraps") == 6 { hintT = 0; hint("wrap6", "Your wire wraps are getting neater. Pendants are starting to fetch more.") }
            if xv("wraps") == 30 { hintT = 0; hint("wrap30", "Thirty pendants in. Your wraps are as clean as the dealers' now, and they price like it.") }
            hint("jewel", "Pendants sell for a bit more than raw stone from a booth at a show. Small money, but it adds up.")
        case .fire:
            if o.label.hasPrefix("Pull up") {
                seen.insert(76)
                cred += 2
                health = min(100, health + 6)
                let talk = ["A guitar comes out. Somebody knows every Willie song", "Stories about the year the wash flooded the whole camp", "Marshmallows, and an argument about the best way to toast them", "A retired trucker's tales from the old Route 66", "Someone's harmonica, someone's dog howling along", "Talk turns to where everyone's headed in April", "An old rockhound passes around a slab of turquoise", "Quiet. Just the fire popping and the stars", "A ghost story about the Red Ghost camel", "Somebody's sourdough, baked in a Dutch oven", "A retired teacher reads cowboy poetry", "Arguing about the best road into Yuma", "Two old-timers remember when the shows were all tents", "Somebody plays the spoons. Badly. Everyone cheers"]
                float(talk[(day * 3 + Int(sp.x)) % talk.count], x, CREAM)
                ask("fire", "At the fire", "The fire's popping and the chairs are full. What do you do?", ["Tell a story", "Pass the guitar", "Ask about places"], x: x)
            } else {
                wood -= 1
                cred += 1
                float(["They'll be warm till midnight now", "Mesquite, the good stuff", "Traded a story for a beer on top of the coins"][(day + xv("sold")) % 3], x, CREAM)
            }
        case .host:
            if o.label.hasPrefix("Join the sunset") {
                seen.insert(100)
                cred += 1
                health = min(100, health + 10)
                float(["Two miles of wash and gossip", "Somebody spotted a bighorn on the ridge", "The pace is set by an 84-year-old. It's brisk"][day % 3], x, CREAM)
                discover("Someone in the walking group", 0.3)
            } else if o.label.hasPrefix("Saturday") {
                seen.insert(84)
                cred += 3
                health = min(100, health + 25)
                float(["Six casseroles, four kinds of chili, one brave pie", "Green chile stew and a Minnesota hotdish, side by side", "Somebody brought fry bread. Gone in minutes"][day % 3], x, GOLD)
                startSkill("cornhole", "Cornhole after supper", "Four bags: tap in the gold to sink one in the hole, the green to land on the board", tries: 4, width: 0.15, speed: 2.8, x: x, label: "")
                discover("A couple at the potluck", 0.5)
            } else if o.label.hasPrefix("Buy a firewood") {
                wood += 1
                float("+1 firewood bundle", x, CREAM)
                hint("woodbuy", "Firewood comes from town: Big Market sells 5 bundles cheaper than the host. Neighbors at their fires pay 10 a bundle.")
            } else if sp.arg == 2 {
                permitDays = 999
                float("Season permit. Decal on the windshield", x, CREAM)
                hint("decal", "Your season decal is good at every BLM long-term visitor area until April 15.")
            } else {
                permitDays += 14
                float("14-day permit. Decal on the windshield", x, CREAM)
            }
        case .station:
            seen.insert(11)
            tanks = 100
            health = min(100, health + 10)
            float("Tanks dumped, water full", x, GREEN)
        case .pizza:
            seen.insert(24)
            health = min(100, health + 30)
            cred += 1
            if o.label.hasPrefix("Valentine") { cred += 2; float("Heart-shaped, slightly lopsided, perfect", x, GOLD); post("Valentine's at Silly Al's", 35) }
            else if o.label.hasPrefix("Friday") { cred += 2; float(["A classic rock cover band, and the whole patio singing along", "Two-stepping between the tables", "The drummer is somebody's grandpa. He's great"][day % 3], x, GOLD) }
            else { float("Best slice in town", x, GREEN) }
            post("pizza at Silly Al's", 15)
        case .post:
            if o.label.hasPrefix("Mail a pendant") {
                jewelVals.removeFirst()
                ext["sentDay"] = day
                cred += 2
                float("Bubble mailer, a note, and off it goes", x, GOLD)
                hint("sent", "A week later a photo comes back: the pendant on your granddaughter, grinning.")
                break
            }
            mailDay = day
            let amt = life == .rver ? 120 : 30
            money += Double(amt)
            float(life == .rver ? "Your check came  +\(amt)" : "A card from home with \(amt) inside", x, GOLD)
            events.append(5)
            // and whatever else came General Delivery this week
            let extra = ["A drawing from your granddaughter: you, a cactus, and a camel", "A seed catalog you never ordered", "A postcard from last winter's neighbors, now in Oregon", "A package of tumbling grit you forgot you ordered", "A letter from your sister about the snow back home", "Your renewed registration, finally", "A newsletter from the rock club back home", "A birthday card, two weeks early"]
            hintT = 0
            hint("mail\(day)", "Also in the box: " + extra[(day / 7 + year) % extra.count].lowercased() + ".")
        case .pool:
            seen.insert(43)
            health = min(100, health + 25)
            if !shown.contains("pool") { shown.insert("pool"); cred += 1; post("the new pool at Rice Ranch", 10) }
            float("A long swim in the new pool", x, GREEN)
        case .laundry:
            seen.insert(25)
            health = min(100, health + 30)
            float("Hot shower, clean clothes", x, GREEN)
        case .tour:
            seen.insert(28)
            cred += 1
            health = min(100, health + 5)
            tourBus = day % 3
            tourOpen = true
            post("touring a skoolie at Skooliepalooza", 12)
        case .shop where sp.arg == 8:
            seen.insert(62); health = min(100, health + 8); float("Really good. Really fresh", x, CREAM)
        case .shop where sp.arg == 10:
            seen.insert(64); health = min(100, health + 4); float("Coffee refills and RV talk", x, CREAM)
            hint("mcsnow", "In January the booths at McSnowbird's fill by six in the morning. Nobody is in a hurry.")
        case .shop where sp.arg == 11:
            seen.insert(65); health = min(100, health + 3); float("Supplies. Dismissed!", x, CREAM)
        case .shop where sp.arg == 12:
            seen.insert(66); health = min(100, health + 9); float("Fresh and so good", x, CREAM)
        case .shop where sp.arg == 13:
            seen.insert(67); health = min(100, health + 2); float("Got most of what you needed", x, CREAM)
        case .shop where sp.arg == 14:
            seen.insert(68); cred += 1; float("Rocks from everywhere. +1 cred", x, GOLD)
        case .shop where sp.arg == 15:
            seen.insert(69); health = min(100, health + 15); float("Teeth like new. Smile!", x, CREAM)
            hint("molar", "Los Algodones has hundreds of dentists, mostly serving Americans and Canadians. Ask friends at camp who they trust before you book.")
        case .shop where sp.arg == 16:
            seen.insert(70); cred += 1; float("A new cactus for camp. +1 cred", x, GOLD)
        case .shop where sp.arg == 17 && o.label.hasPrefix("Presidents"):
            seen.insert(103); cred += 3; health = min(100, health + 6)
            float(["Sand rails up Competition Hill, a city of rigs on the flats", "Glow-whips on every dune buggy after dark", "Tens of thousands of people and not a tree in sight"][day - 48], x, GOLD)
            post("Presidents' Day weekend at Glamis", 60)
        case .shop where sp.arg == 17:
            seen.insert(71); float("Permit on the windshield. Go play", x, CREAM)
        case .shop where sp.arg == 18:
            if o.label.hasPrefix("Bingo") {
                seen.insert(85)
                cred += 1
                startSkill("bingo", "Bingo night", "Numbers are called fast: tap in the green to dab each one on your card", tries: 4, width: 0.14, speed: 3.6, x: x, label: "")
            } else {
                seen.insert(72); health = min(100, health + 6)
                startSkill("dance", "Line dancing", "Step on the beat: tap in the green for each step of the grapevine", tries: 4, width: 0.16, speed: 2.4, x: x, label: "")
            }
        case .shop where sp.arg == 19 && o.label.hasPrefix("Tuesday gem club"):
            seen.insert(105); cred += 2
            float(["A talk on fluorescent minerals, with a UV lamp", "Somebody brought a thunder egg the size of a cantaloupe", "The club president shows slides of the old Quartzsite shows"][day % 3], x, GOLD)
            discover("A gem club member", 0.4)
        case .shop where sp.arg == 19:
            seen.insert(73)
            if o.label.hasPrefix("Take") {
                ext["cabClass"] = year
                cred += 2
                float("You polished your first cabochon. +2 cred", x, GOLD)
                hint("cabclass", "Now you can use the club's saws and wheels: bring your rough and grind it into cabochons. Polished stones sell for more.")
            } else if !rockVals.isEmpty {
                rockVals[0] += Int(rnd(18, 34))
                ext["cabs", default: 0] += 1
                float(["A polished cab. Worth more at the table", "Domed and shined. The pattern pops now", "Your best cab yet: no undercutting"][min(2, xv("cabs") / 8)], x, GOLD)
            }
        case .shop where sp.arg == 9:
            seen.insert(63); health = min(100, health + 5); cred += 1; float("Coffee and a chat. +1 cred", x, GOLD)
        case .shop:
            if o.label.hasPrefix("Stock the pantry") {
                ext["pantry"] = min(6, xv("pantry") + 4)
                float("Cans, tortillas and peanut butter: \(xv("pantry")) meals packed", x, CREAM)
            } else if o.label.hasPrefix("Buy 5 firewood") {
                wood += 5
                float("+5 firewood bundles", x, CREAM)
                hint("woodbuy", "Sell bundles to neighbors at their campfires for 10 apiece. No gathering wood on BLM land.")
            } else {
                propane = 100
                float("Propane full", x, CREAM)
            }
        case .outhouse:
            health = min(100, health + 6)
            ext["outT"] = hourStamp
            // once in a long while somebody has left something behind
            if Double.random(in: 0..<1) < 0.04 && !seen.contains(38) {
                seen.insert(38)
                let finds: [(String, Double, Int)] = [("A gold ring on the shelf! Worth 120 coins", 120, 3), ("A silver belt buckle somebody forgot. 60 coins", 60, 2), ("A wallet with 40 coins. You keep the cash and hand the cards to the host", 40, 4), ("A pocket knife with a turquoise handle. 45 coins", 45, 2)]
                let f = finds[Int.random(in: 0..<finds.count)]
                money += f.1; cred += f.2
                hintT = 0
                hint("privy\(day)", f.0 + ".")
                float("A rare find!", x, GOLD)
                events.append(5)
            }
            float("Relief", x, GREEN)
        case .board:
            if o.label.hasPrefix("Take a LOST DOG") {
                seen.insert(99)
                let dogSpots: [Area] = [.scaddan, .dome, .roadrunner, .tysonwash, .hijolly, .plomosa]
                let a = dogSpots[Int.random(in: 0..<dogSpots.count)]
                ext["dogArea"] = a.rawValue; ext["dogQ\(year)"] = 1; ext["k\(a.rawValue)"] = 1
                hintT = 0
                hint("dogflyer\(year)", "LOST: tan heeler, answers to Biscuit. Last seen near " + areaName(a) + ". Scared, won't come to strangers. Reward.")
                break
            }
            if o.label.hasPrefix("Call the number") {
                ext["dogQ\(year)"] = 3
                money += 50; cred += 5
                float("A couple from Ohio, crying and laughing. Reward: 50", x, GOLD)
                post("Biscuit going home", 120)
                break
            }
            if o.label.hasPrefix("Saturday") {
                seen.insert(83)
                odd += 1
                // now and then a box holds more than junk
                if xv("mapQ\(year)") == 0 && Double.random(in: 0..<1) < 0.35 {
                    let mapSpots: [Area] = [.dome, .trail, .plomosa, .bouse, .crystal]
                    let a = mapSpots[Int.random(in: 0..<mapSpots.count)]
                    ext["mapQ\(year)"] = 1; ext["mapArea"] = a.rawValue; ext["k\(a.rawValue)"] = 1
                    hintT = 0
                    hint("mapfound\(year)", "Folded in the bottom of the box: a hand-drawn map in pencil. An X near the old workings at " + areaName(a) + ", and the words DON'T TELL ED.")
                }
                float(["A box of old Arizona Highways and a brass compass", "A cast-iron trivet shaped like a cactus", "Somebody's rock tumbler, barely used", "A 1970s Quartzsite show program", "A kerosene lantern with the globe intact", "A bolo tie with a petrified-wood slide", "A coffee can of old marbles", "A brass miner's candlestick", "A hand-drawn map of old mine roads", "A set of Depression glass dishes in green", "A rock hammer with a hickory handle"][Int.random(in: 0..<11)], x, CREAM)
                break
            }
            if o.label.hasPrefix("Read") {
                boardOpen = true
                if !seen.contains(78) { seen.insert(78); discover("A flyer on the board", 0.25) }
            } else if o.label.hasPrefix("Odd job") {
                seen.insert(23)
                discover("The fellow you worked for", 0.3)
                health = max(0, health - 8)
                cred += 1
                ask("job", "How do you work it?", "The job's laid out in front of you. Rush it and get paid a bonus for speed, or take your time and do it right.", ["Fast", "Careful"], x: x)
            } else {
                adDays = 3
                cred += 1
                float("Ad posted for 3 days", x, CREAM)
            }
        case .grocery:
            if o.label.hasPrefix("Donate") {
                ext["gaveDay"] = day
                ext["given", default: 0] += 100
                cred += 6
                float("Groceries for six families this week", x, GOLD)
                if xv("given") >= 1000 { hint("given1000", "A thousand coins to the food bank this winter. They put your name on the thank-you board.") }
                break
            }
            if o.label.hasPrefix("Free") {
                seen.insert(79)
                health = min(100, health + 40)
                float("Beans, cornbread and a kind word", x, GREEN)
                hint("community", "Quartzsite takes care of its own. When money runs short, the board on Main Street has odd jobs.")
                break
            }
            health = min(100, health + 45)
            ext["pantry"] = min(6, xv("pantry") + 2)
            float("Fed, and \(xv("pantry")) meals packed", x, GREEN)
        case .gemworld:
            if o.label.hasPrefix("A used rock tumbler") {
                ext["tumbler"] = 1
                float("A used tumbler. Set it up at your bench", x, CREAM)
                break
            }
            ask("rough", "Gem World: which rough?", "Bins of rough down the aisle. Pick one to take home and work.", ["Agate", "Red jasper", "Grab bag"], x: x)
        case .park:
            if o.label.hasPrefix("Off-Road") {
                seen.insert(88)
                cred += 2
                health = min(100, health + 6)
                float(["Lift kits, light bars and a ride-along up the wash", "A guided trail run out to the old mines", "Somebody's side-by-side with a full kitchen in the bed"][day % 3], x, GOLD)
                post("the Off-Road Rendezvous", 45)
            } else if on(EV_WESTERN) {
                seen.insert(16)
                cred += 2
                health = min(100, health + 10)
                float("Yeehaw", x, GOLD)
                post("Buck Connors Western Days", 50)
            } else if on(EV_RTR) {
                seen.insert(12)
                cred += 2
                if odd < 3 { odd += 1; float("Swapped gear with another nomad: an old lantern", x, CREAM) } else { float("+2 cred", x, GOLD) }
                post("the Rubber Tramp Rendezvous", 50)
            } else if o.label.hasPrefix("Sunday") {
                seen.insert(81)
                cred += 2
                health = min(100, health + 30)
                float(["Short stack, sausage, and the whole town's news", "Pancakes with a church choir warming up next door", "Seconds, because the Lions Club volunteers insisted"][day % 3], x, GOLD)
            } else if dayT < 0.4 && !seen.contains(19) {
                seen.insert(19)
                cred += 2
                health = min(100, health + 8)
                startSkill("pickle", "Pickleball rally", "Tap in the green to get each shot back over the net", tries: 5, width: 0.16, speed: 3.0, x: x, label: "")
            } else {
                seen.insert(14)
                health = min(100, health + 10)
                float("Cooled off", x, GREEN)
            }
        case .hall:
            business += 1
            cred += 3
            float(BIZ[business - 1].name + " is open", x, GOLD)
            hint("biz", "It pays every morning. Post an ad on a bulletin board and it pays half again for three days.")
        case .yacht:
            seen.insert(10)
            health = min(100, health + 20)
            startSkill("karaoke", "Karaoke night", "Hit the notes: tap in the green on each line of the chorus", tries: 3, width: 0.15, speed: 2.6, x: x, label: "")
        case .lot, .bigtent:
            if let n = nextRig() {
                rig = n
                rigArea = area
                rigX = x - 110
                rigFace = 1
                campDays = 0
                float(RIGS[n.rawValue].name + " is yours", x, GOLD)
                hint("newrig", "New wheels. Walk up to your rig and tap it to climb in.")
            }
        case .rides:
            toy += 1
            toyArea = area
            toyX = onToy ? px : x - 50
            float(TOYS[toy].name + " is yours", x, GOLD)
            hint("toy", "Tap it to hop on. Tap again to hop off.")
        case .solar:
            panels += 1
            float("Solar on the roof", x, CREAM)
        case .camelkiss:
            seen.insert(50)
            cred += 1
            kissT = 3
            if !shown.contains("camelkiss") { shown.insert("camelkiss"); cred += 2; post("kissing a camel at Camelpalooza", 40) }
            float("Smooch! That photo is going on the fridge", x, GOLD)
        case .beerbelly:
            if o.label.hasPrefix("Buy a round") { seen.insert(44); ext["roundDay"] = day; cred += 4; float("The whole place cheers. Somebody starts a song", x, GOLD); break }
            seen.insert(44)
            health = min(100, health + 8)
            if !shown.contains("beerbelly") { shown.insert("beerbelly"); cred += 1; post("Beer Belly's Adult Day Care", 10) }
            float("Cold beer, live music, good company", x, GREEN)
        case .carls:
            seen.insert(45)
            health = min(100, health + 22)
            float("No ranch. Again", x, CREAM)
        case .terribles:
            seen.insert(46)
            health = min(100, health + 10)
            float("Coffee for the road", x, GREEN)
        case .tools:
            if let u = TOOL_UPS.first(where: { !upgrades.contains($0) }) {
                upgrades.insert(u)
                float(UPGRADES[u].0 + " installed", x, CREAM)
                let why = [UP_LITHIUM: "Your solar now banks twice the power, so it pays twice as much each morning.",
                           UP_AWNING: "Shade at camp. Resting at your camp does more for you now.",
                           UP_RACK: "Room for eight stones in your pack instead of five."]
                hintT = 0
                hint("up\(u)", why[u] ?? "")
            }
        case .camel:
            camels.insert(sp.arg)
            cred += 1
            float("Camel \(camels.count) of \(CAMELS)", x, GOLD)
            post("a camel sculpture", 15)
            if camels.count == CAMELS {
                cred += 10
                post("the whole camel sculpture tour", 150)
                hintT = 0
                hint("camels", "You found every camel on the tour. Hi Jolly would be proud.")
            }
        case .dogpark:
            seen.insert(22)
            cred += 1
            health = min(100, health + 6)
            float(["Zoomies", "Made friends with a three-legged heeler", "Played keep-away with a basset hound and lost", "Ran the fence line with a husky who hates the heat"][day % 4], x, GOLD)
            post("the dog at the dog park", 40)
        case .stray:
            hasDog = true
            cred += 2
            float("You have a dog now", x, GOLD)
            hintT = 0
            hint("dog", "The dog follows you everywhere. Watch for cholla: if it gets stuck in the fur, comb it out at your camp.")
        case .cleanup:
            seen.insert(21)
            cred += 2
            health = max(0, health - 4)
            float("Two bags of trash out of the wash", x, GOLD)
            post("a desert cleanup", 20)
        case .radio:
            if o.label.hasPrefix("Truck Camper") {
                seen.insert(89)
                cred += 2
                float(["A camper with a slide-out on a one-ton. Clever", "Somebody built a bathroom into a six-foot box", "Tie-down tips from a fellow who's crossed Alaska twice"][day % 3], x, GOLD)
                post("the Truck Camper Rally", 35)
                discover("A truck camper couple", 0.4)
                break
            }
            seen.insert(17)
            cred += 2
            float("You talked to a ham in New Zealand", x, GOLD)
            post("Quartzfest", 40)
        case .computer:
            upgrades.insert(UP_STARLINK)
            cred += 1
            float("Starlink is up", x, GOLD)
            hintT = 0
            hint("starlink", "Internet anywhere. Your posts reach twice as many people.")
        case .panorama:
            detector = true
            float("Metal detector", x, CREAM)
            hint("detect", "Take it to the old placer diggings at Dome Rock.")
        case .vendors:
            if tysonShow() == EV_GEM { rockVals.append(rockBuy + Int(rnd(6, 24))); float("+1 specimen", x, CREAM); hint("browse", "Tap the vendor tables to look closer at what each one is selling.") } else { odd += 1; float("+1 oddity", x, CREAM) }
        case .office:
            boothDay = day
            float("Your booth is set up", x, CREAM)
            ask("price", "Price your table", "How do you mark your things today?", ["Priced to move", "Fair price", "Collector prices"], x: x)
        case .booth:
            // who bought it
            let buyers = ["A couple from Wisconsin, for their grandkid", "A dealer from Tucson, haggling hard", "A first-timer who'd never seen one", "A lady who collects them, she says, by the hundred", "A trucker on his day off", "A young nomad who paid in quarters"]
            if o.label.hasPrefix("A collector") { float("Sold to a collector!", x, GOLD) } else if !o.label.hasPrefix("A buyer wants") { float("Sold! " + buyers[(day * 7 + xv("sold")) % buyers.count], x, GREEN) }
            if o.label.hasPrefix("A buyer wants to haggle") {
                ask("haggle", "A buyer wants to haggle", "\"Would you take \(o.earn * 3 / 4) for it?\" Your price is \(o.earn).", ["Take \(o.earn * 3 / 4)", "Hold at \(o.earn)", "Tell its story"], x: x, data: o.earn)
                return
            }
            sellOne()
            if sp.arg == 1 { cred += 1 }
        case .mine:
            health = max(0, health - 12)
            mineX = 6; mineY = 0; mineVX = 0; mineVY = 0; mineGround = true; mineClimb = false; mineGot = []; mineMax = 0; mineFace = 1
            mineBroke = false; mineCrumbleT = 0; mineHeld = []; mineHurtT = 0; mineGoal = nil
            mineText = "Walk with the pad, same as outside. JUMP over rubble and gaps. Up and down on the pad climb ladders and ropes. EXIT or the portal gets you out."
            let r = 1.0
            if r < 0.4 && rocks < packCap { let v = Int(rnd(25, 60)); rockVals.append(v); mineFind = 0; mineText = "A quartz vein in the wall. You chip out a specimen worth about \(v)." }
            else if r < 0.6 && odd < 3 { odd += 1; mineFind = 1; mineText = "An old carbide lantern on a timber ledge. Someone will want that." }
            else if r < 0.8 && detector { let g = Int(rnd(20, 60)); money += Double(g); mineFind = 2; mineText = "Your detector sounds off over the old ore dump at the portal: a small nugget, \(g) coins." }
            else { mineFind = 3 }
            cred += 1
            mineOpen = true
            hint("minesafe", "Real abandoned mines are deadly: bad air, rotten timbers and open shafts. Stay out and stay alive. This one's only a game.")
        case .detect:
            startSkill("detect", "Pinpoint the signal", "Sweep the coil: tap when the needle peaks in the green", tries: 1, width: 0.12, speed: 3.6, x: x, label: "")
        case .rockhound:
            health = max(0, health - 4)
            if area == .crystal {
                if Double.random(in: 0..<1) < 0.3 { rockVals.append(Int(rnd(30, 80))); float("+1 quartz crystal, after a lot of digging", x, GOLD) } else { float("Hours of digging. Just broken shards", x, CREAM) }
                hint("kofa", "Crystal Hill is in the Kofa refuge: hand collecting only, and only a small amount each year. Leave the hill for the next person.")
            }
            else if area == .hauser {
                // geodes weathering out of the old ash beds: dig, then crack them open
                if Double.random(in: 0..<1) < 0.45 {
                    ext["geodeV"] = Int(rnd(25, 90))
                    startSkill("geode", "Crack the geode", "Tap in the green for a clean split right down the middle", tries: 1, width: 0.11, speed: 3.0, x: x, label: "")
                } else { float("Dug a good hole. Just ash and rock", x, CREAM) }
            }
            else if area == .dome {
                // mine tailings: broken vein rock dumped out of the workings
                if Double.random(in: 0..<1) < 0.35 { rockVals.append(Int(rnd(16, 40))); float("A chunk of vein quartz from the old dump", x, CREAM) } else { float("Just country rock", x, CREAM) }
            }
            else { ask("hound", "Where do you look?", afterRain > 0 ? "The wash ran two days ago. Fresh gravel everywhere." : "A dry wash, gravel bars and a cut bank.", ["Gravel bar", "Under the cut bank", "Follow the float uphill"], x: x) }
        case .landmark:
            if o.label.hasPrefix("Give the museum") {
                ext["photoQ\(year)"] = 2
                cred += 5
                float("They hang it by the door with your name on the card", x, GOLD)
                post("an old photo, now in the museum", 70)
                break
            }
            if o.label.hasPrefix("Leave your painted") {
                ext["painted"] = 0
                ext["rocksLeft", default: 0] += 1
                cred += 3
                float("Set it among the others: hundreds of rocks, each one for somebody", x, GOLD)
                if xv("rocksLeft") == 1 { post("a painted rock at Celia\'s Rainbow Gardens", 50) }
                break
            }
            if o.label.hasPrefix("Winterfest") {
                seen.insert(90); cred += 2; health = min(100, health + 6)
                float(["Kettle corn, a carved-wood sign, and a street band", "Two hundred booths and the London Bridge at the end"][day % 2], x, GOLD)
                post("Winterfest in Lake Havasu City", 45)
                break
            }
            if o.label.hasPrefix("Midnight") {
                seen.insert(91); cred += 2; health = min(100, health + 6)
                float(["A '57 Bel Air in turquoise, and a band playing Muldaur", "Row after row of chrome on the grass at the stadium"][day % 2], x, GOLD)
                post("Midnight at the Oasis in Yuma", 55)
                break
            }
            if o.label.hasPrefix("Volunteer") {
                seen.insert(87)
                cred += 3
                float(["You told the Hi Jolly story four times. Got better each time", "A family from Ohio asked about the saguaro-rib ceiling", "Dusted the old freight wagon and sold two postcards"][day % 3], x, GOLD)
                discover("A visitor at the museum", 0.3)
                break
            }
            seen.insert(sp.arg)
            ext["sight\(sp.arg)"] = year
            ext["sights\(year)", default: 0] += 1
            if [10, 20, 30].contains(xv("sights\(year)")) { hintT = 0; hint("sights\(xv("sights\(year)"))y\(year)", "\(xv("sights\(year)")) sights this winter. Most folks never get past the gem shows.") ; cred += 3 }
            cred += 1
            float("+1 cred", x, GOLD)
            post(["Hi Jolly's tomb", "Reader's Oasis", "Tyson's Well", "the pioneer cemetery", "Celia's Rainbow Gardens", "the Potty Garden at the Gold Eye", "the Tyson Wash petroglyphs", "the Dripping Springs petroglyphs", "the arrastre at Dripping Springs", "the grinding holes at Tyson Wash", "the spring in the cave at Dripping Springs", "Castle Dome City", "the Castle Dome barbershop", "the Hull Mine tour", "the Hauser Geode Beds", "the Quartzsite Museum", "the airmail arrow on Plomosa Road", "the Bouse Fisherman", "the old Midland townsite", "Monument Row in Bouse", "the old Bouse assay office", "the Swansea smelter ruins", "the Swansea cemetery", "the cranes at Cibola", "the Cibola nature trail", "the Beyond Hope sign", "Dick Wick Hall in Salome", "the Poston Memorial Monument", "the London Bridge", "the Havasu channel walk", "the Yuma Territorial Prison", "the prison guard tower", "Parker Dam", "the Andrade crossing", "Senator Wash Reservoir", "Oldsmobile Hill at Glamis"][sp.arg], 20)
            if sp.arg == 35 { hint("glamis", "The Imperial Sand Dunes run more than 40 miles and about 5 miles wide, the biggest dunes in California. A permit is required from October 1 to April 15. Thousands camp along Highway 78 and Gecko Road on holiday weekends.") }
            if sp.arg == 34 { hint("senator", "Imperial Dam LTVA came about in 1983, part of the same permit system as La Posa. The long-term camps sit back from the water; the shoreline is short-stay only. Waterfowl and shorebirds work the reservoir all winter.") }
            if sp.arg == 33 { hint("andrade", "Snowbirds park in the big cash lot on the U.S. side and walk across into Los Algodones. Bring a passport or passport card to get back in.") }
            if sp.arg == 32 { hint("parkerdam", "Parker Dam is called the deepest dam in the world: crews dug 235 feet into the riverbed to reach bedrock, so 73 percent of its 320 feet is below the old river bottom. It was finished in 1938, and Lake Havasu sits behind it.") }
            if sp.arg == 30 { hint("prison", "The Yuma Territorial Prison took its first prisoners in 1876 and closed in 1909. Inmates built much of it themselves out of local stone and adobe. The strap-iron cell doors are still there.") }
            if sp.arg == 31 { hint("tower", "From the guard tower you can see the Colorado River crossing that Yuma grew up around.") }
            if sp.arg == 28 { hint("bridge", "Robert McCulloch bought the 1831 London Bridge when London replaced it, shipped it over stone by numbered stone, and rebuilt it here. It opened in 1971 over a channel dug to make Pittsburg Point an island.") }
            if sp.arg == 29 { hint("channel", "The walk along the Bridgewater Channel runs right under the bridge: shops, boats idling through, and snowbirds on every bench.") }
            if sp.arg == 27 { hint("poston", "From 1942 to 1945, 17,867 people of Japanese ancestry, most of them U.S. citizens, were held at the Poston camps here, on tribal land, over the objections of the Colorado River Indian Tribes. The memorial was built in 1992 on an acre the Tribal Council granted for it.") }
            if sp.arg == 25 { hint("hope", "Hope started in 1909 as Johannesberg, a stop on the railroad, and merchants renamed it in the 1920s. The sign on the way out of town has been making drivers laugh ever since.") }
            if sp.arg == 26 { hint("salome", "Dick Wick Hall founded Salome in 1904 and ran the Laughing Gas Station. His paper, the Salome Sun, was full of tall tales, like his seven-year-old frog that never learned to swim. His grave is a stone obelisk between two saguaros.") }
            if sp.arg == 23 { hint("cranes", "Farmers grow crops here in summer and leave grain in the fields for the birds through the winter. Sandhill cranes, geese and ducks crowd in, and mule deer and wild burros wander through. Drive the auto tour route and stay in the car.") }
            if sp.arg == 24 { hint("cibolatrail", "The nature trail is a one-mile loop through cottonwood, willow and mesquite that ends at a wildlife viewing deck. About 240 kinds of birds turn up on the refuge.") }
            if sp.arg == 21 { hint("swansea", "Swansea boomed after the railroad came: a smelter went up in 1909, and the town took the name of Swansea in Wales, where its ore had been shipped. The post office closed in 1924 and the mines in 1937. Cans, bricks and boards all tell the story, so leave them where they lie.") }
            if sp.arg == 22 { hint("swanseagrave", "Swansea has two cemeteries. Most of the markers are simple: piled rocks and weathered wood crosses.") }
            if sp.arg == 19 { hint("bousemon", "Camp Bouse was set up in Butler Valley in September 1943, one of twelve desert camps that hardened troops for World War II. Its tank units trained in secret, mostly at night. Each battalion has a marker here.") }
            if sp.arg == 20 { hint("bouseassay", "Bouse grew up around mining in the late 1890s. The little assay building dates from 1902: ore samples came here to find out what they were worth.") }
            if sp.arg == 16 { hint("arrow", "Rocks laid out on the desert spell QUARTZSITE with an arrow toward town, and a big N points north. Early airmail pilots flew low from sign to sign.") }
            if sp.arg == 17 { hint("fisherman", "The Bouse Fisherman: a figure with a spear, scraped into the desert floor long ago, with fish nearby. Tribes along the river hold these figures sacred. Stay outside the fence.") }
            if sp.arg == 18 { hint("midland", "Midland was a company town for the gypsum mines in the Little Maria Mountains. When the mine closed in the 1960s the town was hauled away. Slabs and steps are what's left.") }
            if sp.arg == 15 { hint("museum", "Tyson's Well Stage Station, now the Quartzsite Museum, run by the Historical Society. Restored and opened in 1980; the ceiling of the main room is laid with saguaro ribs.") }
            if sp.arg == 11 { hint("castledome", "Castle Dome City: more than 50 restored and rebuilt buildings, seven of them original to the old mining town. Castle Dome was Arizona's longest-running mining district.") }
            if sp.arg == 12 { hint("barber", "Military folks and veterans have signed every surface in the old barbershop.") }
            if sp.arg == 13 { hint("hull", "Down in the Hull Mine the walls light up under ultraviolet: fluorescent minerals in green, red and orange.") }
            if sp.arg == 14 { hint("hauser", "The sign went up in 2000, put there by the California Federation of Mineralogical Societies. The geodes weather out of old volcanic ash: dig, then crack them open at camp.") }
            if sp.arg == 6 || sp.arg == 7 { hint("glyphs", "Petroglyphs are pecked into the dark desert varnish on the rock. Look and take pictures, but never touch or chalk them: the oils in your skin wear them away.") }
            if sp.arg == 9 { hint("grind", "Grinding holes: round hollows worn into the bedrock by people grinding seeds and mesquite beans, one stone on another, for generations.") }
            if sp.arg == 8 { hint("arrastre", "An arrastre: a circle of flat stones where a mule dragged a heavy stone round and round to crush gold ore.") }
            if sp.arg == 10 { health = min(100, health + 8); hint("spring", "Water drips from the roof of the cave into a pool that holds water all year: rare in this desert, so let the wildlife have it.") }
            if sp.arg == 5 { hint("potty", "The Potty Garden: a long row of old toilets planted with silk flowers, out by the Gold Eye. Somebody has a sense of humor.") }
        case .river:
            if o.label.hasPrefix("Buy a fishing") {
                ext["fishlic"] = year
                float("Licensed for the year", x, CREAM)
                hint("fishlic", "Lower Colorado catfish, bass and sunfish. Winter fishing is slow: be patient, and dusk is best.")
                break
            }
            if o.label.hasPrefix("Cast") || o.label.hasPrefix("Night fishing") {
                if xv("fishd") != day { ext["fishd"] = day; ext["fishn"] = 0 }
                ext["fishn"] = xv("fishn") + 1
                startSkill("fish", "Fish on!", "Tap when the needle swings into the green to set the hook", tries: 1, width: 0.13, speed: 3.4, x: x, label: o.label)
                break
            }
            seen.insert(74)
            health = min(100, health + 14)
            float("Calm", x, GREEN)
        case .watch:
            fieldNotes.insert(sp.arg)
            health = min(100, health + 4)
            hintT = 0
            hint("wild\(sp.arg)", wildOf(sp.arg).1 + ".")
            cred += sp.arg == 16 ? 4 : 1
            float("Field notes \(notesHere)/\(notesTotal)", x, GOLD)
        case .labyrinth:
            seen.insert(40)
            cred += 3
            health = min(100, health + 6)
            float("The middle. You stand there a while", x, GOLD)
            post("the rock labyrinth at La Posa", 12)
        case .magic:
            seen.insert(41)
            cred += 1
            if !foundMagic {
                foundMagic = true
                hintT = 0
                hint("magic", "The Magic Circle: a clothing-optional corner of La Posa South that the regulars keep quiet about. It's on your map now. Be respectful, and no photos.")
            }
            float("They wave you over for coffee", x, GREEN)
        case .village where fieldNotes.contains(20):
            seen.insert(39)
            if o.label.hasPrefix("Play") { cred += 2; health = min(100, health + 4); float("You lose, badly. The kids are delighted", x, GOLD) }
            else if o.label.hasPrefix("Help") { cred += 1; health = min(100, health + 12); float("Sweet mesquite flour, and a place by the fire", x, GREEN) }
            else { if !rockVals.isEmpty { rockVals.removeFirst() }; if odd < 3 { odd += 1 }; cred += 2; float("A red-on-buff pot, wrapped in bark for the walk home", x, GOLD) }
        case .village:
            fieldNotes.insert(20)
            health = min(100, health + 10)
            cred += 3
            float("They share tepary beans and river fish, served in buff pottery", x, GOLD)
            hintT = 0
            hint("village", "The river people farm the floodplain after the summer floods and trade along desert trails as far as the coast. Their descendants, River Yuman peoples like the Mojave and Quechan, still live along the Colorado today.")
        case .hike where sp.arg >= 10:
            seen.insert(sp.arg == 10 ? 51 : 52)
            startTrail(sp.arg, sp.arg == 11 && canRideTrail)
        case .hike:
            if sp.arg == 2 {
                seen.insert(36)
                trespass("Hey! Off the figures! Those have been here a thousand years!", 3)
            } else if sp.arg == 1 {
                seen.insert(30)
                cred += 2
                float("Figures scraped into the desert floor long, long ago", x, GOLD)
                post("the Blythe Intaglios", 28)
                hint("intaglios", "The intaglios are sacred to the tribes of the river. Look from outside the fences and leave the desert pavement untouched.")
            } else {
                seen.insert(29)
                health = max(0, health - 6)
                cred += 2
                float("California fan palms: some of the only native palms in Arizona", x, GREEN)
                post("hiking to the hidden palms in Kofa", 30)
            }
        case .bar:
            seen.insert(31)
            health = min(100, health + 10)
            cred += 2
            float("Solar-powered and off the grid. Great band today", x, GOLD)
            post("an afternoon at the Desert Bar", 26)
        case .skoolie:
            odd += 1
            cred += 1
            float("+1 oddity", x, CREAM)
        case .circle:
            seen.insert(13)
            health = min(100, health + 15)
            cred += 2
            float("Fed and welcomed", x, GOLD)
            post("Skooliepalooza", 70)
        case .cabin where sp.arg == 2:
            seen.insert(61)
            cred += 1
            float("+1 cred", x, GOLD)
            post("the stone cabin at Dripping Springs", 15)
        case .cabin where sp.arg == 1:
            seen.insert(60)
            cred += 2
            float("+2 cred", x, GOLD)
            hint("cone", "Joseph Cone (say Co-nay) lived in the small cabin, with white quartz around the doors and windows, and worked in the bigger one. He turned ironwood bowls and lamp stands on a lathe, and lived here until he died in the 1960s at 75.")
            post("Joseph Cone's cabins", 20)
        case .cabin:
            health = max(0, health - 6)
            let r = Double.random(in: 0..<1)
            if r < 0.45 && odd < 3 { odd += 1; float("Found an old canteen", x, CREAM) }
            else if r < 0.75 { let g = Int(rnd(8, 28)); money += Double(g); float("Stashed silver +\(g)", x, GOLD) }
            else { float("Just packrat nests", x, CREAM) }
            cred += 1
        case .parade:
            seen.insert(15)
            cred += 2
            health = min(100, health + 6)
            float("Camels, floats and side-by-sides", x, GOLD)
            post("the Hi Jolly Parade", 60)
        case .rvpark:
            if o.label.hasPrefix("Thursday poker") { seen.insert(101); cred += 1; let r = Double.random(in: 0..<1); if r < 0.35 { let w = Int(rnd(15, 45)); money += Double(w); float("Full house! +\(w)", x, GOLD) } else { float(["Folded early, ate all the pretzels", "Bluffed a retired judge. He knew", "Lost to the same lady as last week"][day % 3], x, CREAM) }; break }
            if o.label.hasPrefix("Turn in") { health = min(100, health + 30); dayT = 0.995; float("A real bed. Out like a light", x, CREAM); break }
            if !resident {
                resident = true
                float("A site of your own", x, GOLD)
                hintT = 0
                hint("resident", "You live at Holiday Palms now: 8 coins a day, rest any time, and you can stay the summer when the snowbirds leave.")
            } else {
                health = min(100, health + 30)
                float("Rested", x, GREEN)
            }
        case .house:
            if o.label.hasPrefix("Turn in") { health = min(100, health + 30); dayT = 0.995; float("A real bed. Out like a light", x, CREAM); break }
            if !house {
                house = true
                cred += 10
                float("Sticks and bricks in Quartzsite", x, GOLD)
                hintT = 0
                hint("house", "A house in town. Rest here any time, and when April comes you can stay through the summer with the AC on.")
            } else {
                health = min(100, health + 40)
                float("Home", x, GREEN)
            }
        }
        if o.earn > 0 {
            money += Double(o.earn)
            float("+\(o.earn)", x, GREEN)
            events.append(5)
        }
        if o.cost > 0 { events.append(6) }
        if cred >= 12 { hint("cred12", "Folks wave when you walk by now.") }
        if cred >= 25 && !page { hint("cred25", "People know your name. Start a Facebook page at your camp.") }
        if cred >= 100 { hint("cred100", "Folks know your rig by sight now. They wave you over for coffee.") }
        if cred >= 250 { hint("cred250", "You're one of the regulars. Newcomers get sent to you with their questions.") }
        if cred >= 500 { hint("cred500", "Half the LTVA knows your name. The other half has heard about you.") }
        events.append(1)
    }

    private func refund() {
        if ringPaid > 0.5 {
            money += ringPaid
            moneySeen = money
            float("Let go early: your \(Int(ringPaid.rounded())) coins came back", px, GOLD)
            hintT = 0
            hint("holdfull", "Keep holding HOLD until the ring closes all the way. Letting go early gives your coins back.")
            events.append(2)
        }
        ringPaid = 0
        ringProg = 0
    }

    // MARK: the frame

    func update(_ dt: Double) {
        time += dt
        var i = 0
        while i < floaters.count {
            floaters[i].t += dt
            floaters[i].y -= dt * 9
            if floaters[i].t > 1.8 { floaters.remove(at: i) } else { i += 1 }
        }
        if mapMsgT > 0 { mapMsgT -= dt }
        if inCine && !cineFreeze {
            cineT += dt
            if cineT >= Double(cineShots.count) * SHOT { cineShots = [] }
        }
        if hintT > 0 && !overlay { hintT -= dt }
        if arriveT > 0 && !overlay { arriveT -= dt }
        if flashT > 0 { flashT -= dt }
        if credPopT > 0 { credPopT -= dt }
        if kissT > 0 { kissT -= dt }
        if popFreeze { credPopT = 0.9; credPopN = 3; coinPopT = 0.8; coinPopN = 60 }
        if coinPopT > 0 { coinPopT -= dt }
        if phase == .play {
            if moneySeen < 0 || previewing { moneySeen = money }
            let gain = money - moneySeen
            if gain >= 1 {
                coinPopN = (coinPopT > 0 ? coinPopN : 0) + Int(gain)
                coinPopT = 1.5
                if gain >= 25 { events.append(12) }
                moneySeen = money
            } else if gain < 0 { moneySeen = money }
        }
        if phase == .play {
            if credSeen < 0 || previewing { credSeen = cred }
            if cred > credSeen { credPopN = credPopT > 0 ? credPopN + cred - credSeen : cred - credSeen; credPopT = 1.6; events.append(11) }
            credSeen = cred
        }
        if phase == .play && driving { driveStep(dt) }
        if poolOpen { poolStep(dt) }
        if mineOpen { mineStep(dt) }
        if skill != nil { skillStep(dt) }
        if townOpen { townStep(dt) }
        if quickT >= 0 { quickT += dt; if quickT > QUICK { quickT = -1 } }
        // a fast cutscene the first evening the town is lit up for the holidays
        if area == .main && holidays && dayT > 0.66 && !inPast && !overlay && phase == .play { quickCut("xmas\(year)", "Christmas on Main Street", "Lights on the rooflines, palms wrapped up, the whole town glowing") }
        if phase == .play && !overlay { play(dt) }
    }

    private func dawn() {
        day += 1
        events.append(7)
        rockBuy = Int(rnd(18, 32))
        rockSell = rockBuy + Int(rnd(10, 30))
        oddBuy = Int(rnd(24, 40))
        oddSell = oddBuy + Int(rnd(14, 40))
        jewelSell = rockSell + Int(rnd(8, 20))
        seen = []
        dug = [:]
        ext["req"] = Int.random(in: 0..<REQUESTS.count); ext["reqDone"] = 0
        if xv("tumbleDay") > 0 && day >= xv("tumbleDay") {
            // out of the barrel: two polished stones, worth a good deal more than the rough went in
            rockVals.append(xv("tumbleA") + Int(rnd(14, 26))); rockVals.append(xv("tumbleB") + Int(rnd(14, 26)))
            ext["tumbleDay"] = 0
            hintT = 0
            hint("tumbled\(day)", "The tumbler's done: two polished stones, glossy as glass. They're in your pack.")
        }
        if afterRain > 0 { afterRain -= 1 }
        if rig != .tent && !resident && !house && !inPast {
            // a composting toilet leaves only gray water; a bigger tank lasts longer between dumps
            tanks = max(0, tanks - 22 * (upgrades.contains(UP_COMPOST) ? 0.55 : 1) * (upgrades.contains(UP_BIGTANK) ? 0.65 : 1))
            // a catalytic heater warms without a blower and burns far less propane than the furnace
            propane = max(0, propane - (weather >= 2 ? 12 : 8) * (upgrades.contains(UP_CATALYTIC) ? 0.6 : 1))
            if tanks <= 0 {
                health = max(0, health - 12)
                hintT = 0
                hint("tanks\(day)", "Fresh water's gone and the gray tank is full. Drive the rig to a dump station to dump and fill.")
            } else if tanks < 30 {
                hint("tankslow", "Your tanks are getting full. Drive the rig to the dump and water station at La Posa South.")
            }
            if propane <= 0 {
                health = max(0, health - 10)
                hintT = 0
                hint("propane\(day)", "Out of propane: no heater and a cold night. Fill up at Pattie's or Q View on Main Street.")
            } else if propane < 25 {
                hint("propanelow", "Propane's running low. Pattie's and Q View on Main Street fill tanks.")
            }
        }
        if hasDog && !dogCholla && area != .main && area != .tyson && Double.random(in: 0..<1) < 0.15 {
            dogCholla = true
            hintT = 0
            hint("cholla\(day)", "Your dog got into a cholla. Comb it out at your camp. Never grab it with bare fingers.")
        }
        // today's weather is what yesterday's forecast said; roll the next one
        weather = tomorrow
        let roll = Double.random(in: 0..<1)
        tomorrow = roll < 0.72 ? 0 : (roll < 0.86 ? 1 : (roll < 0.95 ? 2 : 3))
        if weather == 3 {
            afterRain = 3
            hintT = 0
            hint("rain\(day)", "Rain in the desert. The washes are running, so stay out of them. The washes are the best rockhounding for a couple of days after.")
            if rig != .tent {
                for sp in AREAS[rigArea.rawValue].spots where sp.kind == .wash && abs(sp.x - rigX) < 160 {
                    money -= 150
                    health = max(0, health - 15)
                    hintT = 0
                    hint("stuck\(day)", "Your rig was parked by a wash when it ran. The tow out cost 150 coins. Never camp in a wash.")
                    break
                }
            }
        } else if weather == 1 {
            hintT = 0
            hint("wind\(day)", "A windy day. Dust everywhere. Tie down your awning.")
        }
        // panels make less under cloud, and nothing in a rainstorm
        var total = panels * [6, 6, 3, 1][max(0, min(3, weather))] * (upgrades.contains(UP_LITHIUM) ? 2 : 1)
        if business > 0 {
            var b = 0
            for k in 0..<business { b += BIZ[k].pay }
            if adDays > 0 { b = b * 3 / 2; adDays -= 1 }
            total += b
        }
        if page {
            followers += cred / 5
            pagePay = followers >= 1000 ? followers / 40 : 0
            total += pagePay
        }
        if resident { total -= 8 }
        if permitDays > 0 && (rigArea == .ltva || rigArea == .tysonwash || rigArea == .midland || rigArea == .mulemtn || rigArea == .imperial) {
            permitDays -= 1
            if permitDays == 0 { hintT = 0; hint("permit\(day)", "Your LTVA permit ran out. The contact station by the entrance sells another 14 days, 9 to 4 daily.") }
        }
        // camping in a long-term visitor area with no permit: the rangers do patrol
        let ltvaCamp = rigArea == .ltva || rigArea == .tysonwash || rigArea == .midland || rigArea == .mulemtn || rigArea == .imperial
        if ltvaCamp && permitDays <= 0 && !inPast && !resident && !house {
            ext["noPermit", default: 0] += 1
            if xv("noPermit") == 1 {
                hintT = 0
                hint("ranger\(day)", "A BLM ranger left a notice on your door: no permit decal. Buy one at the contact station today.")
            } else if Double.random(in: 0..<1) < 0.5 {
                money -= 100
                cred = max(0, cred - 2)
                hintT = 0
                hint("citation\(day)", "The ranger came back. A citation for camping without a permit: 100 coins. The decal is cheaper.")
            }
        } else {
            ext["noPermit"] = 0
        }
        if rigArea == .dome || rigArea == .scaddan || rigArea == .roadrunner {
            campDays += 1
            if campDays == 12 { hintT = 0; hint("limit\(day)", "Two days left on your 14 at " + areaName(rigArea) + ". BLM wants you to move on after that.") }
        } else {
            campDays = 0
        }
        for e in EVENTS.indices where EVENTS[e].start == day && e != EV_PAN {
            hintT = 0
            hint("ev\(e)", EVENTS[e].name + " opens today at " + areaName(EVENTS[e].area) + ".")
        }
        if total != 0 {
            money += Double(total)
            float((total > 0 ? "+\(total)" : "-\(-total)") + " overnight", px, total > 0 ? GREEN : REDC)
        }
        // Mondays the loop shuffles: somebody pulls out, somebody new pulls in, and they always know a place
        if weekday == 1 && day > 3 && day < SEASON_END - 10 && !inPast {
            let from = ["Alberta", "Minnesota", "Oregon", "Michigan", "Saskatchewan", "Idaho", "Wisconsin", "Montana", "Washington", "Iowa", "British Columbia", "the Dakotas"]
            let rigs = ["a fifth wheel", "a converted school bus", "a little teardrop", "a Class A the size of a house", "a van with a pop top", "a truck camper", "an Airstream"]
            hintT = 0
            hint("newbies\(day)", "New neighbors pulled in over the weekend: a couple from " + from[(day / 7 + year) % from.count] + " in " + rigs[(day / 7 * 3) % rigs.count] + ". Stop by for coffee.")
            discover("The new neighbors", 0.3)
        }
        if day == 72 && !inPast { hintT = 0; hint("friend\(year)", "An old friend from back home drove down for a few days. They\'re staying in a motel in town. Show them around from your camp.") }
        if day == SEASON_END - 6 { hintT = 0; hint("seasonsoon\(year)", "The season ends April 15. Snowbirds head north; if you have a year-round RV site or a house, you can stay the summer.") }
        events.append(9)
        if day > SEASON_END {
            refund()
            bestSeason = max(bestSeason, seasonCred)
            seasonCard = true
            events.append(8)
        }
    }

    /// The end of a winter: head north for the summer, or stay if you have a place to live.
    private func newSeason(stay: Bool) {
        seasonCard = false
        bestSeason = max(bestSeason, seasonCred)
        seasonStartCred = cred; seasonBegan = Date().timeIntervalSince1970
        defer { stats = [Int(money), followers, cred, 0, 0, 0, 0, 0] }
        if stay {
            var b = 0
            for k in 0..<business { b += BIZ[k].pay }
            money += Double(b * 40)
            if resident && !house { money -= 600 }
            health = house ? 100 : 75
        } else {
            health = 100
            if rig != .tent || rigArea != .ltva { rigArea = .ltva; rigX = AREAS[0].arrive - 100 }
            area = .ltva
            px = AREAS[0].arrive
            if toy >= 0 { toyArea = .ltva; toyX = px + 60 }
            inRig = false; onToy = false
        }
        year += 1
        age += 1
        day = 1; dayT = 0.12
        permitDays = 14; campDays = 0; boothDay = 0; seen = []; adDays = 0
        cam = clampD(px - W / ZOOM / 2, 0, max(0, WORLD - W / ZOOM))
        floaters = []
        // the desert keeps everyone eventually
        if age >= 95 || (age >= 72 && Double.random(in: 0..<1) < Double(age - 70) * 0.05) {
            finish()
            return
        }
        if stay {
            cineShots = [5, 3]
            cineCaps = ["Summer. 110 in the shade, and you stayed.", "Winter \(year) · age \(age)"]
        } else {
            cineShots = [4, 0, 3]
            cineCaps = ["April. The snowbirds head north.", "October. Back down I-10.", "Winter \(year) · age \(age)"]
        }
        cineT = 0
        arriveT = 4.5
        hintT = 0
        hint("season\(year)", "Season \(year). You're \(age) now. " + (stay ? "You rode out the summer in Quartzsite." : "Back from up north, and the desert is filling up again."))
    }

    /// The last card: how the life in the desert went.
    func finish() {
        ended = true
        seasonCard = false
        mapOpen = false
        browseOpen = false
        var b = 0
        for k in 0..<business { b += BIZ[k].cost }
        let worth = Int(money) + (house ? 20000 : 0) + RIGS[rig.rawValue].price + b
        endTitle = worth > 30000 || cred > 150 ? "You prospered" : (worth > 5000 || cred > 50 ? "You lived OK" : "You scraped by")
        let home = house ? "in your house in town" : (resident ? "at your site at Holiday Palms" : (rig == .tent ? "in a tent at " + areaName(rigArea) : "in your " + RIGS[rig.rawValue].name.lowercased() + " at " + areaName(rigArea)))
        endText = "\(year) winters in the desert. You passed at \(age), " + home + ", with \(cred) people who'd call you a friend" + (page ? " and a Facebook page that remembered you" : "") + "."
    }

    // MARK: the gem show up close

    func openBrowse() {
        let s: Int
        if area == .main { s = 1 } else if area == .tyson && tysonShow() == EV_GEM { s = 0 } else { return }
        if hour() >= 19 || hour() < 8 { float("Gem World is closed. Open 8 AM to 7 PM.", px, CREAM); return }
        refund()
        if waresDay == day { stock[shop] = (day, wares) }
        shop = s
        if let st = stock[s], st.0 == day {
            wares = st.1
        } else if s == 1 {
            wares = gemWorldStock()
        } else {
            wares = []
            for k in 0..<6 {
                let n = Int(hashN(Double(day * 13 + k)) * 10) % 10
                let seller = SELLERS[(k / 2 + day) % SELLERS.count]
                let pct = Double(seller.1) + hashN(Double(day * 7 + k) + 0.5) * Double(seller.2 - seller.1)
                let w = WARE_WORTH[n]
                wares.append(Ware(name: WARE_NAMES[n], who: seller.0, price: max(5, Int(Double(w) * pct / 100)), lo: Int(Double(w) * 0.8), hi: Int(Double(w) * 1.15), sold: false))
            }
        }
        waresDay = day
        browseOpen = true
        mapMsg = ""
        if s == 1 { hint("gemworld", "Gem World is wholesale. A flat is a whole tray of small stones bought cheap to resell at a booth. Single specimens are in the cases. Stock changes every day.") }
    }

    /// Gem World's floor today: two wholesale flats and four specimens, below show prices.
    private func gemWorldStock() -> [Ware] {
        var out: [Ware] = []
        let flats = [("Flat of tumbled stones", 110), ("Flat of geode halves", 150), ("Flat of quartz points", 95), ("Flat of polished jasper", 120), ("Flat of desert roses", 85)]
        for k in 0..<2 {
            let f = flats[(day * 3 + k * 2) % flats.count]
            let pct = 0.6 + hashN(Double(day * 11 + k)) * 0.12
            out.append(Ware(name: f.0, who: "Wholesale · 24 pieces", price: Int(Double(f.1) * pct), lo: Int(Double(f.1) * 0.85), hi: Int(Double(f.1) * 1.15), sold: false))
        }
        let where_ = ["Specimen room", "Back warehouse", "Glass case", "Bins by the register"]
        for k in 0..<4 {
            let n = Int(hashN(Double(day * 17 + k + 40)) * 10) % 10
            let w = WARE_WORTH[n]
            let pct = 0.7 + hashN(Double(day * 5 + k) + 0.3) * 0.12
            out.append(Ware(name: WARE_NAMES[n], who: where_[k], price: max(5, Int(Double(w) * pct)), lo: Int(Double(w) * 0.8), hi: Int(Double(w) * 1.15), sold: false))
        }
        return out
    }

    /// Ask for a better price: about half the time they come down a fifth. Once per piece.
    private func haggle(_ k: Int) {
        if wares[k].sold || wares[k].haggled { return }
        wares[k].haggled = true
        let who = shop == 1 ? "The clerk" : wares[k].who.components(separatedBy: " ·").first ?? "The seller"
        let odds = 0.45 + min(0.25, Double(cred) / 200)
        if Double.random(in: 0..<1) < odds {
            wares[k].price = max(3, Int((Double(wares[k].price) * 0.8).rounded()))
            mapMsg = who + ": \"Alright, \(wares[k].price) and it's yours.\""
            events.append(1)
        } else {
            mapMsg = who + ": \"Sorry, that's firm.\""
            events.append(3)
        }
        mapMsgT = 3
    }

    private func buyWare(_ k: Int) {
        if wares[k].sold { return }
        if rocks >= packCap { mapMsg = "Your pack is full"; mapMsgT = 2; return }
        if Double(wares[k].price) > money { mapMsg = "Not enough coins"; mapMsgT = 2; return }
        money -= Double(wares[k].price)
        events.append(6)
        rockVals.append(Int(rnd(Double(wares[k].lo), Double(wares[k].hi))))
        wares[k].sold = true
        if !seen.contains(34 + shop) { seen.insert(34 + shop); cred += 1 }
        events.append(1)
    }

    private func play(_ dt: Double) {
        let before = dayT
        if !clockFreeze { dayT += dt / DAYLEN }
        if dayT >= 1 { dayT -= 1; dawn() }
        // no solar yet: the generator comes on at dusk to keep the lights on
        if !inPast && before < 0.64 && dayT >= 0.64 && rigArea != .main && rigArea != .tyson && rig != .tent && panels == 0 && !resident && !house {
            genOn = true
            hint("gen", "No solar yet, so your generator runs in the evening. Shut it off at your camp before 10 PM. Quiet hours run until 6 AM. Solar panels at K&B Tools mean no generator at all.")
        }
        if genOn && dayT < 0.3 { genOn = false }
        // an afternoon gust takes any awning still out
        if weather == 1 && upgrades.contains(UP_AWNING) && rig != .tent && !seen.contains(82) && dayT > 0.45 && xv("awnD") != day && !inPast && !resident && !house {
            ext["awnD"] = day
            money -= 60
            hintT = 0
            hint("awning\(day)", "A gust flipped your awning over the roof and bent an arm. 60 coins to fix. On windy days, roll it up first thing.")
            float("-60 awning repair", px, REDC)
        }
        if previewing { genMadDay = day }
        if genOn && quietHours && genMadDay != day && !shown.contains("genwarn") {
            // the first time is a warning, not a fine
            shown.insert("genwarn")
            genMadDay = day
            hintT = 0
            hint("genwarn", "Quiet hours are 10 PM to 6 AM, and your generator is still running. Tonight it's a warning. After this it costs 2 cred. Shut it off at your rig, or add solar.")
        } else if genOn && quietHours && genMadDay != day && rigHere {
            genMadDay = day
            cred = max(0, cred - 2)
            madT = 4; madX = rigX + 70; madText = "It's after ten! Shut that generator off!"
            float("-2 cred", rigX, REDC)
        } else if genOn && quietHours && genMadDay != day {
            genMadDay = day
            cred = max(0, cred - 2)
            hintT = 0
            hint("genaway\(day)", "Your generator ran past 10 PM while you were away. The neighbors are not happy.  -2 cred")
        }
        // by late March the afternoons run hot, and a day out takes more out of you
        health = max(0, health - dt * 100 / (DAYLEN * 4.5) * (weather == 1 ? 1.3 : 1) * (day > 92 && dayT > 0.25 && dayT < 0.6 ? 1.25 : 1))
        if day > 92 && !inPast { hint("heat", "The heat's coming back. Afternoons are pushing 90, and the snowbirds are starting to hitch up and head north.") }
        // out in the desert, a packed meal keeps you going
        if health < 30 && xv("pantry") > 0 && !inPast && !input.hold {
            ext["pantry"] = xv("pantry") - 1
            health = min(100, health + 28)
            float("Ate a packed meal. \(xv("pantry")) left", px, GREEN)
            hint("pantry", "You keep a few meals packed from the grocery. When you run low out in the desert, you eat one. Restock in town.")
        }
        if health < 35 && inPast { hint("hungrypast", "You're run down, and there's no grocery for a thousand years. Open the map and return to 2026.") }
        else if health < 62 && !inPast { hint("wearing", "A day outdoors wears you down, cold wind faster. Eat, rest at camp or sit in the shade to bring the heart bar back up.") }
        if health < 35 && !inPast { hint("hungry", "You're run down. Groceries on Main Street, the outhouse and your own camp all help.") }

        // moving: on foot, on a ride, or behind the wheel
        var s = abs(input.stick) < 0.15 ? 0 : input.stick
        if overlay || input.hold || arriveT > 0 || s != 0 { moveTarget = nil }
        if let t = moveTarget {
            let d = t - px
            let wheels = inRig || onToy
            if abs(d) < (wheels ? 6 : 2.5) { moveTarget = nil }
            else if wheels { s = clampD(d / 46, -1, 1); if abs(s) < 0.3 { s = d > 0 ? 0.3 : -0.3 } }
            else { s = d > 0 ? 1 : -1 }
        }
        if inRig {
            let top = RIGS[rig.rawValue].speed
            vx += (s * top - vx) * min(1, dt * 2.2)
            rigX = clampD(rigX + vx * dt, 60, WORLD - 60)
            if abs(vx) > 6 { rigFace = vx > 0 ? 1 : -1 }
            px = rigX
        } else if onToy && toy >= 0 && toy < TOYS.count {
            let top = TOYS[toy].speed
            vx += (s * top - vx) * min(1, dt * 3.5)
            px = clampD(px + vx * dt, 30, WORLD - 30)
            if abs(vx) > 5 { face = vx > 0 ? 1 : -1 }
            toyX = px
            walk += abs(vx) * dt * 0.4
        } else {
            let top = health <= 0 ? 36.0 : 64.0
            vx += (s * top - vx) * min(1, dt * 9)
            px = clampD(px + vx * dt, 30, WORLD - 30)
            if abs(vx) > 4 { face = vx > 0 ? 1 : -1; walk += dt * 11 }
        }
        cam += (clampD(px - W / ZOOM / 2, 0, max(0, WORLD - W / ZOOM)) - cam) * min(1, dt * 6)

        // dust: a motor ride going fast on the dirt throws a cloud over everyone's camp
        let motor = onToy && toy >= 2 && toy < TOYS.count
        let dirtRoad = area != .main && area != .tyson
        dustAmt += ((motor && dirtRoad ? min(1, abs(vx) / TOYS[max(0, toy)].speed) : 0) - dustAmt) * min(1, dt * 3)
        if dustCool > 0 { dustCool -= dt }
        if madT > 0 { madT -= dt }
        if motor && dirtRoad && area != .trail && abs(vx) > TOYS[toy].speed * 0.65 {
            speedT += dt
            var near: Double? = nil
            for sp in spots where [SpotKind.fire, .circle, .host, .booth, .skoolie, .radio, .cleanup].contains(sp.kind) && abs(sp.x - px) < 110 { near = sp.x }
            if partyDay == day && partyArea == area && dayT > 0.5 && hour() < 22 && abs(partyX - px) < 170 { near = partyX }
            if dustCool <= 0 && (near != nil || speedT > 3.5) {
                dustCool = 9; speedT = 0
                cred = max(0, cred - 1)
                madT = 3.5
                madX = near ?? (px - face * 70)
                madText = ["Slow down! You're dusting our camp!", "Hey! Our dinner's full of dust now!", "Slow it down, buddy! People live here!", "Thanks a lot. Now I have to wipe the solar panels."][Int.random(in: 0..<4)]
                float("-1 cred", px, REDC)
                events.append(6)
                hint("dust", "Riding fast past camps throws dust over everyone. Ease off around camps and people stay friendly.")
            }
        } else {
            speedT = max(0, speedT - dt)
        }
        nearRig = rigHere && (inRig || abs(px - rigX) < RIGS[rig.rawValue].len / 2 + 22)
        nearToy = toy >= 0 && toyHere && !inRig && (onToy || abs(px - toyX) < TOYS[toy].len / 2 + 18)
        if wantRide {
            if onToy || inRig || toy < 0 || !toyHere { wantRide = false }
            else if abs(px - toyX) < TOYS[toy].len / 2 + 14 { wantRide = false; moveTarget = nil; shown.insert("toyUsed"); toggleToy() }
            else if let t = moveTarget, abs(t - toyX) < 40 { moveTarget = toyX } else { wantRide = false }
        }

        // wild burros nearby make a good post, once a day
        if page && !seen.contains(20) && (area == .dome || area == .trail || area == .scaddan) && (dayT < 0.6 || dayT > 0.95) && abs(px - herdX()) < 50 {
            seen.insert(20)
            post("wild burros", 45)
        }

        // no wheels past the fence at the intaglios: tire tracks are what the fences are for
        if area == .intaglios && !inPast && (onToy || inRig) && px > 560 {
            px = 556; vx = 0
            if !seen.contains(37) { seen.insert(37); trespass("No vehicles past the fence! Park here and walk!", 2) }
        }
        // walking the loop, the neighbors call out as you pass
        if !inPast && !inRig && abs(vx) > 20 && cred >= 15 && (area == .ltva || area == .tysonwash || area == .midland || area == .roadrunner || area == .mulemtn || area == .scaddan) && hourStamp - xv("greetT") >= 2 && Double.random(in: 0..<1) < dt * 0.06 {
            ext["greetT"] = hourStamp
            let h = hour()
            let hi = h < 11 ? ["Morning!", "Coffee's on!", "Cold one last night, huh?"] : (h < 17 ? ["Afternoon, neighbor", "Find anything good?", "Nice day for it"] : ["Evening!", "Come by the fire later", "Pretty sunset tonight"])
            float(hi[Int.random(in: 0..<hi.count)], px + face * 40, CREAM)
        }
        // which spot is in reach
        var best = -1
        var bd = 30.0
        for (i, sp) in spots.enumerated() {
            // Gem World is a long building: anywhere along its front counts
            let d = sp.kind == .gemworld ? max(0, abs(px - sp.x) - 110) : abs(px - sp.x)
            if d < bd { bd = d; best = i }
        }
        active = best
        if best >= 0 && phase == .play && !inPast, let p = PRAISE[spots[best].name] { hint("praise" + spots[best].name, p) }
        if active != ringSpot {
            refund()
            ringSpot = active
        }
        if !input.hold {
            if ringProg > 0 { refund() }
            holdLock = false
            return
        }
        if holdLock || active < 0 { return }
        guard let o = offer(active) else { return }
        ringProg += dt / o.dur
        let want = Double(o.cost) * min(1, ringProg)
        let step = want - ringPaid
        // free things stay free even when you're in the red
        if step > 0.001 && step > money + 0.001 {
            refund()
            holdLock = true
            float("Not enough coins", px, REDC)
            return
        }
        money -= step
        ringPaid = want
        if ringProg >= 1 {
            ringPaid = 0
            ringProg = 0
            holdLock = true
            complete(active, o)
        }
    }
}

// MARK: automated playtest (debug builds only, launched with -playtest)

#if DEBUG
extension Game {
    /// Two full seasons played by a bot through the same loop a player uses, written up as plain text.
    static func playtestReport() -> String {
        var out: [String] = ["QUARTZSITE WINTER PLAYTEST", ""]
        for (n, setup) in [(Life.nomad, 1), (Life.rver, 2), (Life.nomad, 0)].enumerated() {
            let g = Game()
            g.life = setup.0; g.pickRig = setup.1
            out += g.botSeason(["Nomad in a minivan", "Snowbird in a van", "Nomad in a tent"][n], seed: UInt64(17 + n * 31))
            out.append("")
        }
        return out.joined(separator: "\n")
    }

    private func botKey(_ sp: Spot, _ label: String) -> String {
        var l = label
        if let p = l.range(of: " (") { l = String(l[..<p.lowerBound]) }
        let vary: [SpotKind] = [.fire, .booth, .gemworld, .mine, .detect, .rockhound, .vendors, .lot, .rides, .bigtent, .hall, .tools]
        if vary.contains(sp.kind) { return "\(sp.kind): " + (l.split(separator: " ").first.map(String.init) ?? l) }
        return l
    }

    func botSeason(_ tag: String, seed: UInt64) -> [String] {
        var rng = seed
        func r() -> Double { rng = rng &* 6364136223846793005 &+ 1442695040888963407; return Double(rng >> 11) / 9007199254740992.0 }
        begin()
        cineShots = []
        let dt = 0.1
        var done: [String: Int] = [:], net: [String: Int] = [:], firstDay: [String: Int] = [:]
        var visits: [Int: Int] = [area.rawValue: 1]
        var rows: [String] = []
        var acts = 0, fresh = 0, lastDay = day, travels = 0, travelCool = 0.0
        var walkFails = 0, holdFails = 0, broke = 0, zeroHealth = 0.0, idle = 0.0, idleDay = 0.0
        var mini: [String: Int] = [:]
        var goalDay: [String: Int] = [:]
        var target = -1, targetKey = "", tT = 0.0, holding = false, peak = 0.0, moneyAt = 0.0, tLimit = 0.0
        var todayKeys: [String: Int] = [:]
        var skip: Set<String> = []
        var newPerDay: [Int] = []
        let maxTicks = Int(Double(SEASON_END + 2) * DAYLEN / dt)
        var ticks = 0
        while ticks < maxTicks && !seasonCard && !ended {
            ticks += 1
            if quickT >= 0 { quickT = -1 }
            if inCine { cineShots = [] }
            if mineOpen { mini["the old mine", default: 0] += 1; mineOpen = false; mineHeld = [] }
            if poolOpen { mini["pool table", default: 0] += 1; poolOpen = false }
            if browseOpen { mini["gem show browsing", default: 0] += 1; browseOpen = false }
            if townOpen { townOpen = false }
            tourOpen = false; boardOpen = false; alsOpen = false; customOpen = false; phoneOpen = false; mapOpen = false
            if driving {
                if trailMode != 0 { mini["trail ride / hike", default: 0] += 1; trailDone() } else { driveLeft = 0; driving = false; offroad = false }
            }
            if let ch = choice { choose(Int.random(in: 0..<ch.options.count)); mini["choice: " + ch.kind, default: 0] += 1 }
            if var s = skill { while s.got.count < s.tries { s.got.append(Int.random(in: 0...2)) }; skill = nil; finishSkill(s); mini["timing: " + s.kind, default: 0] += 1 }
            if inRig { toggleRig() }
            if onToy && !driving { toggleToy() }
            update(dt)
            events.removeAll()
            if health <= 0.5 { zeroHealth += dt }
            if money < 5 { broke += 1 }
            travelCool -= dt
            if day != lastDay {
                let top = todayKeys.max { $0.value < $1.value }
                rows.append(String(format: "d%-3d money %6d  health %3d  cred %3d  known %2d  acts %2d  new %2d  idle %3d%%  %@  top: %@", lastDay, Int(money), Int(health), cred, knownCount, todayKeys.values.reduce(0, +), fresh, Int(idleDay / DAYLEN * 100), areaName(area), top.map { "\($0.key) x\($0.value)" } ?? "-"))
                newPerDay.append(fresh)
                for (gname, ok) in goals() where ok && goalDay[gname] == nil { goalDay[gname] = lastDay }
                fresh = 0; todayKeys = [:]; idleDay = 0; lastDay = day; skip = []
            }
            if arriveT > 0 { continue }
            if target >= 0 {
                tT += dt
                if target >= spots.count { target = -1; input.hold = false; continue }
                let sp = spots[target]
                if !holding {
                    moveTarget = sp.x
                    if active == target && abs(px - sp.x) < 8 { moveTarget = nil; input.hold = true; holding = true; peak = 0; moneyAt = money; tT = 0 }
                    else if tT > tLimit { walkFails += 1; skip.insert(targetKey); target = -1; moveTarget = nil }
                } else {
                    peak = max(peak, ringProg)
                    if holdLock || tT > tLimit {
                        input.hold = false; holding = false
                        if holdLock && peak > 0.5 {
                            acts += 1
                            if (done[targetKey] ?? 0) == 0 { fresh += 1; firstDay[targetKey] = day }
                            done[targetKey, default: 0] += 1
                            todayKeys[targetKey, default: 0] += 1
                            net[targetKey, default: 0] += Int((money - moneyAt).rounded())
                        } else { holdFails += 1 }
                        target = -1
                    }
                }
                continue
            }
            // pick the next thing to do here
            var best = -1, bestS = -1e9, bestKey = "", bestDur = 1.0
            for (i, sp) in spots.enumerated() {
                guard let o = offer(i), o.cost == 0 || Double(o.cost) <= money else { continue }
                let key = botKey(sp, o.label)
                if skip.contains(key) { continue }
                let n = done[key] ?? 0
                var s = n == 0 ? 6.0 : 2.4 / Double(1 + n)
                if o.earn > 0 { s += 2.5 + Double(o.earn) / 40 }
                let heals = ["Rest", "Groceries", "Sit by", "outhouse", "shade", "burger", "Burger", "Pizza"].contains { key.contains($0) }
                if heals && health < 55 { s += 9 }
                if heals && health > 90 { s -= 2 }
                // a player turns in at night rather than standing around in the dark
                if key.hasPrefix("Turn in") { s += 6 }
                if o.cost > 0 && money - Double(o.cost) < 40 { s -= 3 }
                if o.cost > 0 && money - Double(o.cost) < 15 && !heals { continue }
                s -= abs(sp.x - px) / 1400
                s += r() * 1.5
                if s > bestS { bestS = s; best = i; bestKey = key; bestDur = o.dur }
            }
            if best >= 0 && (bestS > 1.3 || travelCool > 0) && !(health < 25 && bestS < 9 && travelCool <= 0) {
                target = best; targetKey = bestKey; tT = 0; holding = false
                tLimit = abs(spots[best].x - px) / 30 + bestDur * 3 + 25
                continue
            }
            if travelCool <= 0 {
                var pick: Area? = nil, pw = -1.0
                for k in 0..<40 {
                    guard let a = Area(rawValue: k), a != area, known(k) else { continue }
                    let t = trip(a)
                    if (!t.ok || Double(t.cost) > max(2, money * 0.25)) && !(money < 10 && (a == .main || a == .ltva)) { continue }
                    var w = (1 + r()) / Double(1 + (visits[k] ?? 0))
                    // hungry with nothing here: head for town and groceries
                    if health < 35 && (a == .main || a == .ltva) { w += 5 }
                    if w > pw { pw = w; pick = a }
                }
                if let a = pick {
                    let was = area
                    go(a)
                    if area != was { travels += 1; visits[area.rawValue, default: 0] += 1 }
                }
                travelCool = 45
                continue
            }
            idle += dt; idleDay += dt
        }
        // the write-up
        var o: [String] = ["==== " + tag + " ===="]
        let total = done.values.reduce(0, +)
        let sorted = done.sorted { $0.value > $1.value }
        let top5 = sorted.prefix(5).reduce(0) { $0 + $1.value }
        let realHours = Double(day) * DAYLEN / 3600
        o.append("Days played: \(day)   real play time at normal speed: " + String(format: "%.1f", realHours) + " hours")
        o.append("Actions done: \(total)   different actions: \(done.count)   share from the top 5: \(total > 0 ? top5 * 100 / total : 0)%")
        o.append("Places visited: \(visits.count) of 33   trips: \(travels)")
        o.append("Ended with money \(Int(money)), cred \(cred), health \(Int(health)), rig " + RIGS[rig.rawValue].name)
        o.append(String(format: "Idle time (nothing worth doing here, waiting): %.0f%% of the season", idle / (Double(day) * DAYLEN) * 100))
        o.append("Hours at zero health: " + String(format: "%.1f", zeroHealth / DAYLEN * 24) + " game hours   broke ticks: \(broke)")
        o.append("Walk timeouts: \(walkFails)   holds that failed: \(holdFails)")
        var dry = 0
        for (k, v) in newPerDay.enumerated() where k >= 2 { if v == 0 { dry += 1 } }
        var lastNew = 0
        for (k, v) in newPerDay.enumerated() where v > 0 { lastNew = k + 1 }
        o.append("Days with nothing new: \(dry) of \(newPerDay.count)   last day something new happened: \(lastNew)")
        let firstWeek = firstDay.values.filter { $0 <= 7 }.count
        o.append("New things found in week 1: \(firstWeek)   after week 1: \(firstDay.count - firstWeek)")
        o.append("Minigames opened: " + (mini.isEmpty ? "none" : mini.map { "\($0.key) \($0.value)" }.sorted().joined(separator: ", ")))
        o.append("")
        o.append("-- goals reached (day)")
        for (gname, _) in goals() { o.append("  " + (goalDay[gname].map { String(format: "d%-3d ", $0) } ?? "---  ") + gname) }
        o.append("")
        o.append("-- most repeated actions (times, net coins)")
        for (k, v) in sorted.prefix(25) { o.append(String(format: "  %4d  %6d  ", v, net[k] ?? 0) + k) }
        o.append("")
        o.append("-- best earners (net coins)")
        for (k, v) in net.sorted(by: { $0.value > $1.value }).prefix(10) where v > 0 { o.append(String(format: "  %6d  ", v) + k) }
        o.append("")
        o.append("-- everything done at least once (times)")
        let all = done.sorted { $0.key < $1.key }.map { "\($0.key) \($0.value)" }
        for k in stride(from: 0, to: all.count, by: 3) { o.append("  " + all[k..<min(all.count, k + 3)].joined(separator: "  |  ")) }
        o.append("")
        o.append("-- every day")
        o += rows
        return o
    }
}
#endif
