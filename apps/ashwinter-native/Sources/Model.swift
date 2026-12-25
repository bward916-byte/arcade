import Foundation
import CoreGraphics

struct Place { let id: String; let name: String; let x: Double; let y: Double; let danger: Int; let floors: Int; let loot: [String] }
struct Road { let a: String; let b: String; let why: String; let need: String; let odd: Bool; let flag: String }
struct Campaign { let id: String; let name: String; let sub: String; let l1: String; let l2: String; let shots: [String]; let brief: String; let epi: [String] }

let CAMPAIGNS: [Campaign] = [
  Campaign(id: "storm", name: "SOLAR STORM", sub: "The night every wire on Earth burned out", l1: "No power. No phones. No pumps.", l2: "You start alone.",
    shots: ["The Sun let go of something the size of a continent.", "It crossed to us in fifteen hours.", "Then every wire on Earth became a fuse.", "You were a long way from home when the lights went."],
    brief: "No power, no water in the taps, and it will not come back. Search the house. Board the door. Then see what the town still has.",
    epi: ["Six weeks later the first substation came back.", "One street of lamps. People stood under them and said nothing."]),
  Campaign(id: "heat", name: "RUNAWAY HEAT", sub: "The summer that did not end", l1: "Live by night. Hide from the sun.", l2: "Water is everything.",
    shots: ["The summer did not end. Then the next one came early.", "The reservoirs went first. After that, the grid.", "By day the streets belong to the sun.", "Whoever is left comes out after dark, looking for water."],
    brief: "The heat does not break at night any more. Keep the boards up for shade. Everyone drinks every night: find water before anything else.",
    epi: ["The rain came in the ninth week, at night, without thunder.", "People stood out in it with every pan and bucket they owned."]),
  Campaign(id: "outbreak", name: "OUTBREAK", sub: "It was in the house before anyone knew", l1: "The sickness is among your own.", l2: "The army has sealed the roads.",
    shots: ["It was a cough on a train. Then a ward. Then a city.", "They closed the roads on the ninth day.", "By then it was already in the house.", "Nobody is coming in. Nobody is let out."],
    brief: "Eli has the fever. It passes between people under one roof. Medicine breaks it; rest, a mask and sitting apart on watch all help. The army shuts some roads every other day.",
    epi: ["The cordon came down in the spring. No one gave the order.", "There was a list at the relay. They read every name on it aloud."]),
  Campaign(id: "impact", name: "ASTEROID IMPACT", sub: "Fire, then the shaking, then the dark", l1: "The rules change as the sky does.", l2: "Use the warm days.",
    shots: ["They saw it nine days out. There was nothing to send.", "It came down past the horizon, a little after noon.", "First the light. Then the wind, with the fire in it.", "The ground has not started yet. It will."],
    brief: "The strike was over the horizon. First the fires. Then the ground will move, and after that the dust will close the sky. Use these warm days.",
    epi: ["The sky stayed the colour of slate for two years.", "The first green thing came up through the ash by the harbour wall."]),
  Campaign(id: "ash", name: "ASHWINTER", sub: "After the bomb", l1: "Cold, raiders, and hot ash.", l2: "The hardest winter there is.",
    shots: ["Dusk over the city. Then a second sun, low in the east.", "The cloud stood up for an hour.", "What came down afterwards was grey, and warm to the touch.", "It has not stopped falling."],
    brief: "Three of you and a house. It gets colder every day. Search the house, board the door, and keep the stove fed.",
    epi: ["The snow stayed grey until spring, and spring came late.", "By then there were forty at the relay, and a list of names on the wall."])
]
func campaign(_ id: String) -> Campaign { return CAMPAIGNS.first { $0.id == id } ?? CAMPAIGNS[4] }

let ITEM_NAMES: [String: String] = ["ragmask": "Cloth mask", "patched": "Patched jacket", "wool": "Wool overcoat", "padded": "Padded vest", "stab": "Stab vest", "plate": "Plate carrier", "work": "Work boots", "winter": "Winter boots", "combat": "Combat boots", "hardhat": "Hard hat", "ushanka": "Fur hat", "scope": "Rifle scope", "silencer": "Suppressor", "rucksack": "Framed rucksack", "medbag": "Medic's bag", "wood": "Wood", "scrap": "Scrap", "parts": "Parts", "cloth": "Cloth", "water": "Water", "canned": "Canned food", "raw": "Raw food", "meal": "Meal", "bandage": "Bandage", "meds": "Medicine", "fuel": "Fuel", "books": "Books", "lockpick": "Lockpick", "shovel": "Shovel", "crowbar": "Crowbar", "cutters": "Bolt cutters", "knife": "Knife", "bat": "Bat", "pistol": "Pistol", "rifle": "Rifle", "ammo": "Ammo", "backpack": "Backpack", "parka": "Parka", "fancycoat": "Good wool coat", "woolhat": "Wool hat", "helmet": "Helmet", "vest": "Bulletproof vest", "boots": "Soft boots", "gasmask": "Gas mask"]
let EAT: [String: Double] = ["meal": 70, "canned": 45, "raw": 18]
let WEAPON: [String: Double] = ["knife": 2, "bat": 3, "pistol": 6, "rifle": 8]
// Guns take ammunition. A gun with none left is only swung, about as good as a bat. Range is in the night-out building's points.
let GUNS: [String: (range: CGFloat, dmg: Int)] = ["pistol": (170, 3), "rifle": (430, 6)]
struct Gear { let id: String; let name: String; let slot: String; let warm: Double; let armor: Double; let quiet: Bool; let mask: Bool; let note: String; var speed: Double = 0; var tier: Int = 1; var col: String = "" }
// The clothing of the web game, by slot and tier: each found only in certain places, the further and the worse the place, the better the piece
let GEAR: [Gear] = [
  Gear(id: "patched", name: "Patched jacket", slot: "coat", warm: 0.15, armor: 0, quiet: false, mask: false, note: "turns the wind", tier: 1, col: "6a5a44"),
  Gear(id: "wool", name: "Wool overcoat", slot: "coat", warm: 0.3, armor: 0, quiet: false, mask: false, note: "properly warm", tier: 2, col: "3a3f4a"),
  Gear(id: "parka", name: "Fur-lined parka", slot: "coat", warm: 0.5, armor: 0, quiet: false, mask: false, note: "nothing gets through it", tier: 3, col: "55683f"),
  Gear(id: "fancycoat", name: "Shearling leather jacket", slot: "coat", warm: 0.4, armor: 0.1, quiet: false, mask: false, note: "warm, tough · lifts the wearer every morning", tier: 4, col: "4a2c1c"),
  Gear(id: "padded", name: "Padded vest", slot: "vest", warm: 0.1, armor: 0.15, quiet: false, mask: false, note: "takes the edge off a blow", tier: 1, col: "8a5a2a"),
  Gear(id: "stab", name: "Stab vest", slot: "vest", warm: 0, armor: 0.3, quiet: false, mask: false, note: "a knife skids off it", tier: 2, col: "2a2d33"),
  Gear(id: "vest", name: "Bulletproof vest", slot: "vest", warm: 0, armor: 0.42, quiet: false, mask: false, note: "stops a bullet, a few times", tier: 3, col: "343a42"),
  Gear(id: "plate", name: "Plate carrier", slot: "vest", warm: 0, armor: 0.55, quiet: false, mask: false, note: "very little gets through · a little slower", speed: -0.06, tier: 4, col: "4c5340"),
  Gear(id: "work", name: "Work boots", slot: "boots", warm: 0.05, armor: 0, quiet: false, mask: false, note: "sure-footed · a little faster", speed: 0.05, tier: 1, col: "8a6230"),
  Gear(id: "boots", name: "Soft-soled boots", slot: "boots", warm: 0.05, armor: 0, quiet: true, mask: false, note: "your step carries a good deal less", tier: 2, col: "5a5a52"),
  Gear(id: "winter", name: "Lined winter boots", slot: "boots", warm: 0.15, armor: 0, quiet: false, mask: false, note: "warm feet change the whole day", tier: 2, col: "6e6a60"),
  Gear(id: "combat", name: "Combat boots", slot: "boots", warm: 0.05, armor: 0, quiet: true, mask: false, note: "fast and fairly quiet", speed: 0.1, tier: 3, col: "1e1f22"),
  Gear(id: "woolhat", name: "Wool hat", slot: "head", warm: 0.12, armor: 0, quiet: false, mask: false, note: "most heat leaves by the head", tier: 1, col: "7a3a2e"),
  Gear(id: "hardhat", name: "Hard hat", slot: "head", warm: 0, armor: 0.12, quiet: false, mask: false, note: "takes a little off every blow", tier: 2, col: "d8b23a"),
  Gear(id: "ushanka", name: "Fur hat", slot: "head", warm: 0.25, armor: 0, quiet: false, mask: false, note: "ear flaps down, the storm is someone else's", tier: 3, col: "5a4030"),
  Gear(id: "helmet", name: "Riot helmet", slot: "head", warm: 0, armor: 0.25, quiet: false, mask: false, note: "takes a quarter off every blow", tier: 3, col: "22262c"),
  Gear(id: "gasmask", name: "Gas mask", slot: "face", warm: 0, armor: 0, quiet: false, mask: true, note: "stops most of the ash, and most of the ways a fever is caught", tier: 2, col: "2a2c2a"),
  Gear(id: "ragmask", name: "Cloth mask", slot: "face", warm: 0, armor: 0, quiet: false, mask: true, note: "a wet cloth: keeps out some of the ash", tier: 1, col: "c8c0b0")
]
let KIT_AT: [String: [String]] = ["scope": ["gunshop", "military"], "silencer": ["gunshop", "bunker"], "rucksack": ["depot", "boathouse", "gym", "station"], "medbag": ["hospital", "firehouse", "vet"]]   // the four kits: a scope, a suppressor, a framed rucksack, a medic's bag
let GEAR_AT: [String: [String]] = ["patched": ["flats", "laundry", "motel"], "wool": ["church", "bank", "tower"], "parka": ["firehouse", "depot", "lighthouse"], "fancycoat": ["pawn", "cinema", "tavern"],
  "padded": ["garage", "construction", "scrapyard"], "stab": ["police", "jail"], "vest": ["jail", "bunker", "gunshop", "military"], "plate": ["bunker", "powerplant"],
  "work": ["hardware", "construction"], "boots": ["gym", "library"], "winter": ["farm", "boathouse"], "combat": ["gunshop", "bunker", "military"],
  "woolhat": ["market", "flats", "laundry"], "hardhat": ["construction", "depot", "substation"], "ushanka": ["museum", "observatory"], "helmet": ["police", "jail", "firehouse"], "gasmask": ["hospital", "pharmacy", "military"]]
func gearDef(_ id: String) -> Gear? { return GEAR.first { $0.id == id } }
struct Need { let id: String; let name: String; let at: [String]; let gives: String }
let NEEDS: [Need] = [
  Need(id: "filter", name: "Water filter", at: ["waterworks", "hardware", "pharmacy", "general", "hospital", "boathouse", "station"], gives: "one water every morning"),
  Need(id: "seeds", name: "Seed packets", at: ["greenhouse", "market", "dairy", "farm", "cannery", "school"], gives: "something to pick every third day"),
  Need(id: "flue", name: "Stove pipe", at: ["hardware", "garage", "scrapyard", "depot", "construction", "firehouse"], gives: "the fire lasts longer on the same wood"),
  Need(id: "batteries", name: "Batteries", at: ["toyshop", "arcade", "exchange", "substation", "postoffice", "museum", "pawn"], gives: "the radio pulls in twice as much"),
  Need(id: "valve", name: "Radio valve", at: ["exchange", "radiostation", "pawn"], gives: "voices come out of the static: the signal is two nearer"),
  Need(id: "letter", name: "A letter", at: ["postoffice"], gives: "news from someone who got out, read aloud twice over"),
  Need(id: "atlas", name: "District atlas", at: ["library", "museum", "observatory"], gives: "every street and building on paper: the whole district is on the map"),
  Need(id: "manual", name: "A first-aid manual", at: ["library", "school", "hospital", "pharmacy", "vet", "dentist", "firehouse"], gives: "a bandage does as much as a medic's would"),
  Need(id: "insul", name: "Rolls of insulation", at: ["hardware", "construction", "depot", "garage", "coldstore"], gives: "stuffed in the walls and the loft: the house holds two degrees more against the weather"),
  Need(id: "net", name: "A fishing net", at: ["boathouse", "freighter", "cannery", "lighthouse"], gives: "set in the flooded street: something raw every other morning"),
  Need(id: "bleach", name: "Bleach", at: ["pharmacy", "hospital", "general", "laundry", "dentist", "vet"], gives: "everything wiped down: a fever spreads half as often"),
  Need(id: "sheeting", name: "Plastic sheeting", at: ["hardware", "construction", "greenhouse", "depot"], gives: "taped over every gap: half as much of the falling ash gets into the house"),
  Need(id: "candles", name: "A box of candles", at: ["church", "market", "general", "museum", "diner"], gives: "a light in every room: spirits hold up better through the dark"),
  Need(id: "salt", name: "Salt tablets", at: ["pharmacy", "gym", "market", "general", "military"], gives: "one with every bottle: the heat takes less out of everyone"),
  Need(id: "saw", name: "A hand saw", at: ["hardware", "garage", "construction", "scrapyard", "depot", "firehouse"], gives: "boards go up faster, and broken-up furniture gives more wood")
]
struct GEvent { let id: String; let text: String; let yes: String; let no: String }
let EVENTS: [GEvent] = [
  GEvent(id: "stranger", text: "Someone is at the door at first light, hands where you can see them. They ask to come in.", yes: "Let them in", no: "Turn them away"),
  GEvent(id: "trader", text: "A trader with a handcart: two tins of food for three of your scrap.", yes: "Trade", no: "No"),
  GEvent(id: "neighbor", text: "A neighbour from down the row. They have not eaten in two days and they say so plainly.", yes: "Give food", no: "Close the door"),
  GEvent(id: "kids", text: "Two children at the door. Their mother is hurt. They ask for anything for the wound.", yes: "Give it", no: "Send them off"),
  GEvent(id: "woodtrade", text: "A man stripping a car across the street offers two parts for four of your wood.", yes: "Trade", no: "No"),
  GEvent(id: "rain", text: "It rained hard before dawn and the gutter is still running.", yes: "Fill what you can", no: ""),
  GEvent(id: "broadcast", text: "The radio wakes on its own. For a minute the voice is clear.", yes: "Listen", no: "")
]
struct Recipe { let id: String; let name: String; let cost: [String: Int]; let build: Bool; let hours: Double }
let RECIPES: [Recipe] = [
  Recipe(id: "stove", name: "Stove", cost: ["scrap": 3, "parts": 1], build: true, hours: 2),
  Recipe(id: "collector", name: "Rain collector", cost: ["scrap": 3], build: true, hours: 2),
  Recipe(id: "bed", name: "Bed", cost: ["wood": 4], build: true, hours: 2),
  Recipe(id: "radio", name: "Radio", cost: ["parts": 2], build: true, hours: 2),
  Recipe(id: "snare", name: "Rat snares", cost: ["scrap": 1, "wood": 1], build: true, hours: 1),
  Recipe(id: "shovel", name: "Shovel", cost: ["wood": 1, "scrap": 1], build: false, hours: 1),
  Recipe(id: "crowbar", name: "Crowbar", cost: ["scrap": 2], build: false, hours: 1),
  Recipe(id: "lockpick", name: "Lockpick", cost: ["parts": 1], build: false, hours: 1),
  Recipe(id: "cutters", name: "Bolt cutters", cost: ["scrap": 2, "parts": 2], build: false, hours: 1.5),
  Recipe(id: "knife", name: "Knife", cost: ["scrap": 1], build: false, hours: 1),
  Recipe(id: "bat", name: "Bat", cost: ["wood": 2], build: false, hours: 1),
  Recipe(id: "backpack", name: "Backpack", cost: ["scrap": 2], build: false, hours: 1),
  Recipe(id: "ragmask", name: "Cloth mask", cost: ["scrap": 1], build: false, hours: 0.5),
  Recipe(id: "aerial", name: "Roof aerial", cost: ["scrap": 4, "parts": 2], build: true, hours: 2)
]
var SIGNAL_CAMP = "storm"   // the campaign being played, set when a game starts or loads
// How clear the relay's bearing has to be before it is on the map: the later campaigns take longer to find it
var SIGNAL_MAX: Int { return ["storm": 7, "heat": 11, "outbreak": 10, "impact": 12, "ash": 7][SIGNAL_CAMP] ?? 7 }
let DAY_LINES: [String: [String]] = [
  "ash": ["The ash lies a finger deep on the sill. Someone has written a name in it.", "The sun comes up the colour of a bruise.", "Snow, then ash on the snow, then snow again. The street looks like a page.", "A dog barked all night somewhere north. This morning it has stopped.", "There is no colour left in anything outside. Even the red door across the road is grey.", "The chimney across the row is smoking. Someone else made it through the night.", "The crows have gone quiet. Nobody knows where they went.", "A man walked past pulling a sledge with a door on it. On the door, under a blanket, something the size of a child.", "Somebody has chalked a list of names on the wall of the bakery. It is longer every morning.", "The ash on the windowsill has a crust on it now, like bread.", "No smoke from the chimneys on the far side of the river today. Not one.", "The sky cleared for an hour at noon. Everybody in the street stood and looked up at it.", "A crow walked across the snow and left grey prints.", "The children down the row built a snowman. Nobody told them not to."],
  "storm": ["The aurora is still there in daylight if you know where to look.", "A car alarm went off at dawn. It must have had a battery nobody knew about.", "Every clock in the house says a different time. None of them move.", "The frost has grown ferns on the inside of the glass.", "Someone has painted HOW LONG on the wall opposite. Nobody has answered.", "A plane went over, very high. The first in weeks. Nobody waved.", "Someone across the road is trying to start a car with a crank handle. It has been going on for an hour.", "The water tower is still half full. People are queuing at the bottom with buckets.", "A letter came. Not by post: someone walked it round, house to house, asking if anyone knew the name.", "Somebody has been at the substation in the night. The fence is cut and the cables gone.", "The fridge in the kitchen smells now. Nobody wants to be the one to open it.", "Children are playing in the street again, in the dead cars. It is the first laughing in days.", "Somebody has strung tin cans along their fence. They rattle all night.", "The old woman across the road winds her watch every morning. She says it keeps her honest."],
  "heat": ["The tar in the road is soft by seven.", "The pigeons have stopped moving in the heat of the day. So has everything.", "Dust devils walk down the street and fall apart at the corner.", "The river is a smell now, not a sound.", "Last night was the first time it dropped below thirty. Everyone slept.", "Cracks in the pavement wide enough to lose a hand in.", "The thermometer on the wall stopped at the top of its glass and stayed there.", "Somebody has rigged a sheet over the street between two lamp posts. Six people are sitting in its shade.", "The candles have gone soft in the drawer and bent over.", "A cat came to the back door and drank the water left out for it, all of it, and lay down in the bowl.", "There was a breath of wind at four in the morning. Everybody woke for it.", "The paint on the front door has blistered and come away in strips.", "The shadows are the only places anybody stands.", "A dog lay all day in the drain under the road. Smart dog."],
  "outbreak": ["A loudspeaker van went down the main road reading the curfew. Nobody went out to listen.", "Three houses on the row have a red cross painted on the door now.", "The church bell rang at six. Then not again.", "Someone hung washing out across the street. Bright colours. A kind of message.", "The army line moved back a street in the night. You can see the wire from the window.", "Birdsong. A lot of it. Fewer people, more birds.", "A van with a red cross on the side went slowly down the row and did not stop.", "Someone coughs in the house next door all night. In the morning it is quiet over there.", "The posters say to boil the water. There is nothing to boil it on.", "A helicopter went over low with a voice reading names. None of yours.", "Gloves on the pavement, dozens of them, blue, like a flock of something come down.", "The church has put a table out on the steps with bread on it, and a sign: TAKE ONE. LEAVE IF YOU CAN.", "The bin men have not come for three weeks. Nobody expects them now.", "Somebody chalked a list of names on the wall by the shop. It gets longer."],
  "impact": ["The sky to the east is still orange where it hit.", "Another tremor at dawn. A crack has opened across the kitchen ceiling.", "Ash and then rain, and the rain comes down grey.", "The day is dimmer than yesterday. Everyone says so and nobody says why.", "A tide of paper blew down the street in the night: someone's whole office.", "The noon sun is a white coin you can look straight at.", "The rain comes down with grit in it and leaves a line round every bucket.", "A crack runs right across the road outside now, wide enough to put a hand in.", "The birds came back for a day and then left again all at once, the way they came.", "The ground hummed for a minute at dawn, like a lorry going by that never came.", "Somebody has painted on the wall at the end of the row: WE ARE STILL HERE.", "The tide came in further than it ever has. It left a bicycle on the steps.", "Every window on the hill is cracked the same way, like they were drawn by one hand."]
]
let PEOPLE: [(String, String, String, String)] = [("Hank", "handy", "lightsleeper", "5b6a52"), ("Willow", "runner", "bigeater", "6a4b5c"), ("Eli", "medic", "frail", "4d5d78"), ("Nora", "quiet", "cook", "7a5a3a"), ("Bruno", "strong", "loud", "5a5448"), ("Tess", "quiet", "lightsleeper", "476a66")]

struct Survivor: Codable {
  var name: String; var trait: String; var quirk: String; var coat: String
  var health = 100.0; var hunger = 70.0; var fatigue = 85.0; var morale = 70.0
  var alive = true; var sick = false; var rad = 0.0
  var job = "sleep"; var dest = ""; var gear: [String]? = nil; var gone: Bool? = nil   // gone: walked out, not dead
  var x = 0.5; var floor = 1; var tx = 0.5; var tfloor = 1; var busy = 0.0; var doing = ""; var spot = ""
  var arm: String? = nil   // the weapon they were told to carry; nil: whatever is best and free, "none": nothing
  var st: Double? = nil; var sdir: Int? = nil   // part way up or down the stairs or the ladder: 0 where they got on, 1 where they get off
}
struct ReportLine: Codable { var text: String; var tone: Int }   // 0 plain, 1 good, 2 bad, 3 gold
struct GameState: Codable {
  var camp: String; var day = 1; var hour = 6.0
  var inv: [String: Int] = [:]; var survivors: [Survivor] = []; var built: [String] = []
  var boards: [Int] = [0, 0, 0]; var fire = 0; var weather = "clear"
  var flags: [String: Int] = [:]; var visited: [String] = []; var left: [String: [String]] = [:]; var house: [String: [String]] = [:]
  var signal = 0; var lastRaid = 0; var report: [ReportLine] = []; var ended = ""; var kills = 0; var lost = 0
  var log: [String]? = nil   // a line or two for every night, kept for the journal
}

// Nobody comes for the house: what is built and boarded is for warmth and for getting by. The raid rules are kept, switched off.
let NO_RAIDS = true
func clamp(_ v: Double, _ a: Double, _ b: Double) -> Double { return min(b, max(a, v)) }
func rnd() -> Double { return Double.random(in: 0..<1) }
func seeded(_ n: Int) -> Double { var t = UInt32(truncatingIfNeeded: n &* 2654435761 &+ 97); t ^= t >> 15; t = t &* 2246822519; t ^= t >> 13; t = t &* 3266489917; t ^= t >> 16; return Double(t % 100000) / 100000.0 }

final class Game {
  var s: GameState
  var deaths: [String] = []   // how each one who died was doing at the end, for the bot's report
  var noSave = false   // a preview game: never written over the real one
  init(_ st: GameState) { s = st; SIGNAL_CAMP = st.camp }
  static let key = "ashwinter_native_save"

  static func fresh(_ camp: String) -> Game {
    var st = GameState(camp: camp)
    let n = ["storm": 1, "heat": 2, "impact": 2][camp] ?? 3
    for i in 0..<n { let p = PEOPLE[i]; var v = Survivor(name: p.0, trait: p.1, quirk: p.2, coat: p.3); v.x = 0.3 + 0.18 * Double(i); v.tx = v.x; st.survivors.append(v) }
    st.inv = ["storm": ["wood": 1], "heat": ["water": 4, "canned": 2], "outbreak": ["wood": 2, "water": 2, "canned": 2, "bandage": 1], "impact": ["wood": 1, "water": 2, "canned": 2]][camp] ?? ["wood": 8, "water": 2, "canned": 5]
    if camp == "outbreak" { st.survivors[2].sick = true }
    st.flags["stairsOut"] = 1   // the top flight is down at the start: the bed and the radio are up there
    st.house = ["sofa": ["scrap", "books"], "cupboard": ["canned", "canned", "water"], "fridge": ["canned", "raw", "water"], "wardrobe": ["cloth", "bandage"], "shelves": ["scrap", "parts", "wood"], "boxes": ["wood", "wood", "scrap"], "attic": ["parts", "wood"]]
    return Game(st)
  }
  func save() { if noSave { return }; if let d = try? JSONEncoder().encode(s) { UserDefaults.standard.set(d, forKey: Game.key) } }
  static func load() -> Game? { guard let d = UserDefaults.standard.data(forKey: key), let st = try? JSONDecoder().decode(GameState.self, from: d), st.ended == "" else { return nil }; return Game(st) }
  static func clear() { UserDefaults.standard.removeObject(forKey: key) }

  // ----- the town
  var townName: String { return TOWNS[s.camp]?.name ?? "The District" }
  var places: [Place] { let all = PLACES.map { $0.id == "relay" ? (place("relay") ?? $0) : $0 }; if let t = TOWNS[s.camp] { return all.filter { t.pos[$0.id] != nil } }; return all }   // the relay as it is played, so the map and the walk agree
  var roads: [Road] { return TOWNS[s.camp]?.roads ?? ROADS_ASH }
  func pos(_ id: String) -> CGPoint { if id == "home" { return CGPoint(x: 0.06, y: 0.5) }; if let t = TOWNS[s.camp], let p = t.pos[id] { return p }; if let p = PLACES.first(where: { $0.id == id }) { return CGPoint(x: p.x, y: min(1.0, p.y)) }; return .zero }
  func place(_ id: String) -> Place? { guard let p = PLACES.first(where: { $0.id == id }) else { return nil }
    if id == "relay" { return Place(id: p.id, name: p.name, x: p.x, y: p.y, danger: 3, floors: 2, loot: ["canned", "water", "bandage", "scrap"]) }   // the way in is watched: the last night is played like any other
    if s.flags["raiders_" + id] != nil { return Place(id: p.id, name: p.name, x: p.x, y: p.y, danger: min(5, p.danger + 2), floors: p.floors, loot: p.loot) }   // raiders moved in: two steps more dangerous while they stay
    return p }
  func has(_ k: String) -> Bool { return (s.inv[k] ?? 0) > 0 }
  // The best gun the house has, if there is ammunition for it.
  func gun() -> String? { if !has("ammo") { return nil }; return has("rifle") ? "rifle" : (has("pistol") ? "pistol" : nil) }
  // How good the house's best weapon is; an empty gun counts as a club.
  func bestWeapon() -> Double { return WEAPON.filter { has($0.key) }.map { GUNS[$0.key] != nil && !has("ammo") ? 3 : $0.value }.max() ?? 0 }
  // One weapon, one pair of hands. Each person carries what they were given; anyone not told takes the best thing nobody else has, whoever goes out choosing first, then the guards.
  func armRank(_ w: String) -> Double { return GUNS[w] != nil && !has("ammo") ? 3 : (WEAPON[w] ?? 0) }
  func arms() -> [Int: String] {
    var free: [String: Int] = [:]; for w in WEAPON.keys { free[w] = s.inv[w] ?? 0 }
    var out: [Int: String] = [:]
    for i in alive { if let a = s.survivors[i].arm, (free[a] ?? 0) > 0 { out[i] = a; free[a] = (free[a] ?? 0) - 1 } }
    func turn(_ i: Int) -> Int { let j = s.survivors[i].job; return (j == "scav" ? 0 : (j == "guard" ? 100 : 200)) + i }
    for i in alive.filter({ out[$0] == nil && s.survivors[$0].arm != "none" }).sorted(by: { turn($0) < turn($1) }) {
      if let w = WEAPON.keys.sorted().filter({ (free[$0] ?? 0) > 0 }).max(by: { armRank($0) < armRank($1) }) { out[i] = w; free[w] = (free[w] ?? 0) - 1 } }
    return out }
  func armOf(_ i: Int) -> String { return arms()[i] ?? "" }
  func armPower(_ i: Int) -> Double { let w = armOf(i); return w == "" ? 0 : armRank(w) }
  func armGun(_ i: Int) -> String? { let w = armOf(i); return GUNS[w] != nil && has("ammo") ? w : nil }
  // The next thing this person could carry instead: each free weapon in turn, then nothing.
  func armNext(_ i: Int) { let now = armOf(i), all = ["knife", "bat", "pistol", "rifle"], others = alive.filter { $0 != i }.compactMap { s.survivors[$0].arm }   // what the others were told to carry is spoken for
    let can = all.filter { w in (s.inv[w] ?? 0) > others.filter { $0 == w }.count }
    if let k = can.firstIndex(of: now) { s.survivors[i].arm = k + 1 < can.count ? can[k + 1] : "none" } else { s.survivors[i].arm = can.first ?? "none" } }
  func blocked(_ r: Road) -> String { if r.need != "" && !has(r.need) && !s.built.contains(r.need) { return r.why + " · needs " + (ITEM_NAMES[r.need] ?? r.need).lowercased() }; if r.odd && s.day % 2 == 1 { return r.why + " · try tomorrow" }; if r.flag == "relay" && s.signal < SIGNAL_MAX { return r.why }; return "" }
  func known(_ id: String) -> Bool { if id == "home" || s.visited.contains(id) { return true }; if id == "relay" { return s.signal >= SIGNAL_MAX }; if s.flags["need_atlas"] == 2 { return true }; return roads.contains { ($0.a == id && ($0.b == "home" || s.visited.contains($0.b))) || ($0.b == id && ($0.a == "home" || s.visited.contains($0.a))) } }
  func reachable(_ id: String) -> Bool {
    if !known(id) || s.flags["burnt_" + id] != nil { return false }   // burned down: nothing to go to
    var seen: Set<String> = ["home"]; var q = ["home"]
    while !q.isEmpty { let a = q.removeFirst(); for r in roads where blocked(r) == "" { let b = r.a == a ? r.b : (r.b == a ? r.a : ""); if b != "" && !seen.contains(b) && (b == id || s.visited.contains(b)) { seen.insert(b); q.append(b) } } }
    return seen.contains(id)
  }

  // ----- weather and temperature
  var impPhase: Int { return s.camp != "impact" ? 0 : (s.day < 5 ? 1 : (s.day < 10 ? 2 : 3)) }
  func rollWeather(_ day: Int) -> String {
    let r = seeded(day * 97 + 13); if day < 2 { return "clear" }
    switch s.camp {
    case "heat": return r < 0.12 ? "haze" : "clear"
    case "impact": let p = day < 5 ? 1 : (day < 10 ? 2 : 3); if p == 1 { return r < 0.5 ? "smoke" : "clear" }; if p == 2 { return r < 0.4 ? "rain" : (r < 0.6 ? "fog" : "clear") }; return r < 0.45 ? "snow" : (r < 0.75 ? "storm" : "clear")
    case "storm", "outbreak": return r < 0.2 ? "rain" : (r < 0.32 ? "fog" : "clear")
    default: if r < 0.14 { return "clear" }; if r < 0.26 { return "rain" }; if r < 0.4 { return "fog" }; if r < 0.55 { return "clear" }; return r < 0.85 ? "snow" : "storm"
    }
  }
  func outdoorTemp(_ hour: Double) -> Double {
    let h = hour < 5 ? hour + 24 : hour, dc = 5 * cos((h - 15) / 24 * 2 * Double.pi), d = Double(s.day), wx = s.weather
    switch s.camp {
    case "heat": return 36 + min(8, d * 0.35) + 1.4 * dc
    case "outbreak": let w2: Double = wx == "rain" ? 2 : 0; return 9 - d * 0.2 - w2 + dc
    case "impact":
      let p = impPhase; if p == 1 { return 27 + dc }; if p == 2 { return 15 - (d - 5) * 1.4 + dc }
      let w3: Double = wx == "storm" ? 6 : (wx == "snow" ? 2 : 0); return max(-15, 4 - (d - 10) * 1.1) - w3 + dc   // the winter after the strike deepens for a fortnight, then holds
    case "storm": let w2: Double = wx == "rain" ? 2 : 0; return 13 - d * 0.3 - w2 + dc
    default: let w3: Double = wx == "storm" ? 6 : (wx == "snow" ? 2 : 0); return max(-14, 2 - d * 0.6) - w3 + dc   // the bomb's winter deepens for four weeks, then holds
    }
  }
  var insulation: Double { return Double(s.boards.reduce(0, +)) / 9.0 }
  func indoorTemp(_ hour: Double, noFire: Bool = false) -> Double { let ins = SHELTERS[min(SHELTERS.count - 1, homeTier)].ins   // a better shelter holds the heat (or keeps it out)
    if s.camp == "heat" { return outdoorTemp(hour) - 3 - 4 * insulation - ins - (s.flags["shade"] == 1 && hour > 8 && hour < 19 ? 2.5 : 0) - (s.flags["need_insul"] == 2 ? 2 : 0) }; return outdoorTemp(hour) + 5 + 4 * insulation + ins + (s.flags["need_insul"] == 2 ? 2 : 0) + (!noFire && s.fire > 0 ? 16 : 0) }
  func worn(_ v: Survivor) -> [Gear] { return (v.gear ?? []).compactMap { gearDef($0) } }
  func warmth(_ v: Survivor) -> Double { return min(0.7, worn(v).reduce(0) { $0 + $1.warm }) }
  func armor(_ v: Survivor) -> Double { return min(0.6, worn(v).reduce(0) { $0 + $1.armor }) }
  func seasoned(_ i: Int) -> Bool { return (s.flags["outs_\(i)"] ?? 0) >= 6 }   // six nights out and someone knows how to pack
  func masked(_ v: Survivor) -> Bool { return worn(v).contains { $0.mask } }
  func maskCut(_ v: Survivor) -> Double { let w = worn(v); return w.contains { $0.mask && $0.tier >= 2 } ? 0.4 : (w.contains { $0.mask } ? 0.7 : 1) }   // how much of the ash dose gets through: a gas mask stops most, a wet cloth some
  func quiet(_ v: Survivor) -> Bool { return worn(v).contains { $0.quiet } }
  func wear(_ i: Int, _ id: String) { guard let gd = gearDef(id), has(id) else { return }; var gr = s.survivors[i].gear ?? []; for old in gr where gearDef(old)?.slot == gd.slot { add(old) }; gr.removeAll { gearDef($0)?.slot == gd.slot }; gr.append(id); add(id, -1); s.survivors[i].gear = gr }
  func takeOff(_ i: Int, _ id: String) { var gr = s.survivors[i].gear ?? []; if gr.contains(id) { gr.removeAll { $0 == id }; add(id); s.survivors[i].gear = gr } }
  func gearFind(_ p: Place) -> String? {   // the first time a place is searched, a piece of clothing that is only to be had there
    if s.flags["gt_" + p.id] != nil { return nil }
    let owned = Set(s.inv.keys).union(s.survivors.flatMap { $0.gear ?? [] })
    let pool = GEAR.filter { (GEAR_AT[$0.id] ?? []).contains(p.id) && !owned.contains($0.id) }.map { $0.id } + KIT_AT.keys.sorted().filter { (KIT_AT[$0] ?? []).contains(p.id) && !owned.contains($0) }
    guard !pool.isEmpty else { return nil }; s.flags["gt_" + p.id] = 1
    var k = s.day; for u in p.id.unicodeScalars { k = (k * 31 + Int(u.value)) % 9973 }
    return pool[Int(seeded(k + 7) * Double(pool.count)) % pool.count]
  }

  func coldOf(_ v: Survivor, _ t: Double) -> Double { return clamp((6 - t) / 10, 0, 1.4) * (v.quirk == "frail" ? 1.6 : 1) * (1 - warmth(v)) }
  func heatOf(_ v: Survivor, _ t: Double) -> Double { return clamp((t - 31) / 9, 0, 1.4) * (v.quirk == "frail" ? 1.5 : 1) * (s.flags["need_salt"] == 2 ? 0.7 : 1) }

  // ----- the day: needs drift while the clock runs (dh = game hours)
  func tick(_ dh: Double) {
    let k = dh / 14.0, tin = indoorTemp(s.hour)
    for i in s.survivors.indices where s.survivors[i].alive {
      var v = s.survivors[i]
      v.hunger = clamp(v.hunger - k * (v.quirk == "bigeater" ? 39 : 30), 0, 100)
      let c = coldOf(v, tin); if c > 0 { v.morale = clamp(v.morale - k * 12 * c, 0, 100); v.fatigue = clamp(v.fatigue - k * 8 * c, 0, 100); if tin < 0 { v.health = clamp(v.health - k * 5 * c, 0, 100) } }
      if s.camp == "heat" { let h = heatOf(v, tin); if h > 0 { v.fatigue = clamp(v.fatigue - k * 14 * h, 0, 100); v.morale = clamp(v.morale - k * 8 * h, 0, 100); if tin > 44 { v.health = clamp(v.health - k * 5 * h, 0, 100) } } }
      if v.hunger <= 0 { v.health = clamp(v.health - k * 8, 0, 100) }
      if v.hunger < 30 || v.health < 40 { v.morale = clamp(v.morale - k * 10, 0, 100) }
      v.fatigue = clamp(v.fatigue - k * 18, 0, 100)
      if v.health < 1 { v.health = 1 }   // the day wears someone down to nothing; whether they last is settled in the night
      s.survivors[i] = v
    }
    s.hour += dh
  }
  func add(_ k: String, _ n: Int = 1) { s.inv[k] = (s.inv[k] ?? 0) + n; if (s.inv[k] ?? 0) <= 0 { s.inv[k] = nil } }
  func can(_ cost: [String: Int]) -> Bool { for (k, n) in cost where (s.inv[k] ?? 0) < n { return false }; return true }
  func pay(_ cost: [String: Int]) { for (k, n) in cost { add(k, -n) } }
  var food: Int { return (s.inv["canned"] ?? 0) + (s.inv["raw"] ?? 0) + (s.inv["meal"] ?? 0) }
  var alive: [Int] { return s.survivors.indices.filter { s.survivors[$0].alive } }
  func eat(_ i: Int, _ kinds: [String] = ["meal", "canned", "raw"]) -> String { for k in kinds where has(k) { add(k, -1); s.survivors[i].hunger = min(100, s.survivors[i].hunger + (EAT[k] ?? 20)); if k == "meal" { s.survivors[i].morale = min(100, s.survivors[i].morale + 8) }; if k == "raw" && rnd() < 0.25 { s.survivors[i].health = clamp(s.survivors[i].health - 5, 0, 100); s.survivors[i].fatigue = clamp(s.survivors[i].fatigue - 12, 0, 100); return s.survivors[i].name + " ate it raw and was sick after" }; return "Ate: " + (ITEM_NAMES[k] ?? k).lowercased() }; return "Nothing to eat" }
  func status(_ v: Survivor) -> String { if !v.alive { return v.gone == true ? "gone" : "dead" }; if v.sick { return "fever" }; if v.rad >= 40 { return "radiation" }; if v.health < 40 { return "badly hurt" }; if v.hunger < 25 { return "starving" }; if v.fatigue < 20 { return "exhausted" }; let cd = s.camp == "heat" ? 0 : coldOf(v, indoorTemp(s.hour)); if cd > 0.7 { return "freezing" }; if v.hunger < 45 { return "hungry" }; if v.health < 70 { return "hurt" }; if v.fatigue < 40 { return "tired" }; if cd > 0.3 { return "cold" }; if v.morale < 30 { return "low" }; return "fine" }

  // ----- the night, resolved: who went out, the cold, what this ending asks, who came to the door
  func line(_ t: String, _ tone: Int = 0) { s.report.append(ReportLine(text: t, tone: tone)) }
  var preStores = (0, 0, 0)   // food, water and wood as the night began, for the morning's tally
  var pendingRaid: (Int, [Int])? = nil   // a raid waiting to be played: how many, and who is on guard
  // trip: someone has come back from a place; only what they did there is settled, and the day carries on.
  func endDay(_ played: Played? = nil, live: Bool = false, trip: Bool = false) {
    s.report = []; let day = s.day; preStores = (food, s.inv["water"] ?? 0, s.inv["wood"] ?? 0)
    var scav: Int? = nil; var guards: [Int] = []
    for i in alive { let j = s.survivors[i].job; if j == "scav" && scav == nil && s.survivors[i].dest != "" { scav = i } else if j == "guard" { guards.append(i) } }
    // out in the town
    if let i = scav, let p = place(s.survivors[i].dest) {
      let v = s.survivors[i]
      if p.id == "relay" && (played == nil || played?.reached == true) { s.ended = "win"; line(v.name + " reached the Relay Station", 3); s.log = (s.log ?? []) + ["Night \(s.day) · " + v.name + " reached the Relay Station"]; return }
      if (s.survivors[i].gear ?? []).contains("ragmask") { let mu = (s.flags["mask_\(i)"] ?? 0) + 1; s.flags["mask_\(i)"] = mu; if mu >= 5 { s.flags["mask_\(i)"] = 0; s.survivors[i].gear?.removeAll { $0 == "ragmask" }; line(v.name + "'s cloth mask is worn through · the bench can make another", 0) } }   // a wet cloth lasts five nights out
      let outs = (s.flags["outs_\(i)"] ?? 0) + 1; s.flags["outs_\(i)"] = outs; if outs == 6 { line(v.name + " has been out six nights now · packs tighter, carries one more", 1) }
      if !s.visited.contains(p.id) && p.id != "relay" { s.visited.append(p.id); if s.signal >= SIGNAL_MAX && roads.contains(where: { $0.flag == "relay" && ($0.a == p.id || $0.b == p.id) }) { line(v.name + " saw the relay mast from the " + p.name + " · the way there is open now", 3) } }
      if played == nil || (played?.health ?? 0) > 8 { needFound(p.id, v.name); shelterFound(p.id, v.name) }
      if let pl = played {
        s.survivors[i].health = pl.health; s.kills += pl.kills; for l in pl.lines { s.report.append(l) }
        if pl.infected && !s.survivors[i].sick && pl.health > 8 { s.survivors[i].sick = true; line(v.name + " came back cut, and the cut has turned · medicine", 2) }
        if pl.got.isEmpty { if pl.health > 8 { line(v.name + " came back from the " + p.name + " with nothing", 0) } } else { var c: [String: Int] = [:]; for g in pl.got { c[g, default: 0] += 1; add(g) }; var parts: [String] = []; for k in c.keys.sorted() { let nm = (ITEM_NAMES[k] ?? k).lowercased(), q = c[k] ?? 1; parts.append(q > 1 ? "\(q) " + nm : nm) }; line(v.name + " brought back " + parts.joined(separator: ", "), 1) }
        s.survivors[i].fatigue = clamp(s.survivors[i].fatigue - 30, 0, 100)
      } else {
      let piece = gearFind(p)
      if s.left[p.id] == nil { s.left[p.id] = placeStock(p).shuffled() }
      if let pc = piece { add(pc); line(v.name + " found: " + (gearDef(pc)?.name ?? ITEM_NAMES[pc] ?? pc).lowercased(), 3) }
      let cap = 7 + (has("backpack") ? 3 : 0) + (has("rucksack") ? 3 : 0) + (v.trait == "runner" ? 1 : 0) + (v.trait == "strong" ? 2 : 0) + (seasoned(i) ? 1 : 0)
      var got: [String] = []; var pool = s.left[p.id] ?? []
      while got.count < cap && !pool.isEmpty { got.append(pool.removeFirst()) }
      let best = bestWeapon()
      let base: [Double] = [0.0, 0.07, 0.16, 0.28, 0.4, 0.52]; var risk: Double = base[min(5, p.danger)]; risk += min(0.12, Double(day) / 150); risk -= best * 0.02; if v.trait == "quiet" { risk -= 0.08 }
      if rnd() < risk {
        let dmg = (12 + rnd() * 26 - best * 1.5) * (1 - armor(v)); s.survivors[i].health = clamp(v.health - max(6, dmg), 0, 100)
        if best >= 3 && rnd() < 0.5 { s.kills += 1; let shot = gun() != nil; if shot { add("ammo", -1) }; line(v.name + " was set on at the " + p.name + (shot ? " and shot their way clear" : " and fought clear"), 2) }
        else { let keep = got.count / 2; pool = Array(got.suffix(got.count - keep)) + pool; got = Array(got.prefix(keep)); line(v.name + " was set on at the " + p.name + " and dropped half the pack running", 2) }
      } else if p.danger <= 3 && rnd() < 0.22 { let gift = ["canned", "water", "bandage"].randomElement() ?? "canned"; got.append(gift); line("Someone sheltering at the " + p.name + " shared what they had", 1) }
      s.left[p.id] = pool
      s.flags["refill_" + p.id] = nil
      if got.isEmpty { line(p.name + ": picked clean", 0) } else { var c: [String: Int] = [:]; for g in got { c[g, default: 0] += 1; add(g) }; var parts: [String] = []; for k in c.keys.sorted() { let nm = (ITEM_NAMES[k] ?? k).lowercased(), q = c[k] ?? 1; parts.append(q > 1 ? "\(q) " + nm : nm) }; line(v.name + " brought back " + parts.joined(separator: ", "), 1) }
      s.survivors[i].fatigue = clamp(s.survivors[i].fatigue - 30, 0, 100)
      }
    }
    if trip { if let i = scav { s.survivors[i].job = "sleep"; s.survivors[i].dest = ""; s.survivors[i].floor = 1; s.survivors[i].tfloor = 1; s.survivors[i].x = 0.025; s.survivors[i].tx = 0.24; s.survivors[i].busy = 0; s.survivors[i].doing = ""; s.survivors[i].st = nil }; save(); return }   // back in at the front door
    for i in alive {
      let j = s.survivors[i].job
      if j == "guard" { s.survivors[i].fatigue = clamp(s.survivors[i].fatigue - 12, 0, 100) }
      else if j != "scav" || scav != i { s.survivors[i].fatigue = clamp(s.survivors[i].fatigue + (s.built.contains("bed") ? 75 : 55), 0, 100); if s.survivors[i].hunger > 30 { s.survivors[i].health = clamp(s.survivors[i].health + 5, 0, 100) } }
      s.survivors[i].hunger = clamp(s.survivors[i].hunger - 12, 0, 100)
      if s.survivors[i].hunger < 22 && food > 0 { _ = eat(i); line(s.survivors[i].name + " was starving and ate", 3) }
      if s.survivors[i].hunger <= 0 { s.survivors[i].health = clamp(s.survivors[i].health - 15, 0, 100); line(s.survivors[i].name + " is starving", 2) }
      if s.survivors[i].fatigue <= 5 { s.survivors[i].health = clamp(s.survivors[i].health - 6, 0, 100); s.survivors[i].morale = clamp(s.survivors[i].morale - 5, 0, 100); line(s.survivors[i].name + " is dead on their feet · they need a night's sleep", 2) }   // no rest at all wears the body down too
      if s.survivors[i].sick && j == "sleep" && s.survivors[i].hunger > 40 && indoorTemp(2) > 4 && rnd() < (s.camp == "outbreak" ? 0.07 : 0.14) * (alive.contains(where: { s.survivors[$0].trait == "medic" && $0 != i }) ? 2 : 1) * (s.built.contains("bed") ? 1.5 : 1) { s.survivors[i].sick = false; line(s.survivors[i].name + " slept it off · the fever broke on its own", 1) }   // fed, warm and resting, a fever can pass
      if s.survivors[i].sick { s.survivors[i].health = clamp(s.survivors[i].health - 9, 0, 100); s.survivors[i].fatigue = clamp(s.survivors[i].fatigue - 10, 0, 100); line(s.survivors[i].name + " is worse: the fever", 2) }
    }
    // the cold
    let tn = indoorTemp(2, noFire: true)
    if s.built.contains("stove") && !guards.isEmpty && tn < 6 { var fed = false; while s.fire < 10 && ((s.inv["wood"] ?? 0) >= 2 || has("fuel")) { if (s.inv["wood"] ?? 0) >= 2 { add("wood", -2); s.fire = min(18, s.fire + 6 + (s.flags["need_flue"] == 2 ? 2 : 0)) } else { add("fuel", -1); s.fire = min(18, s.fire + 6) }; fed = true }; if fed { line(s.survivors[guards[0]].name + (s.fire >= 10 ? " kept the stove fed through the night" : " fed the stove until the wood ran out"), s.fire >= 10 ? 1 : 0) } }
    if s.built.contains("stove") && guards.isEmpty && tn < 6 && s.fire < 6 && (s.inv["wood"] ?? 0) >= 2 { add("wood", -2); s.fire += 6; line("The stove was banked up at bedtime · nobody up to feed it later", 0) } else if s.built.contains("stove") && guards.isEmpty && tn < 6 && s.fire < 6 && has("fuel") { add("fuel", -1); s.fire += 6; line("The stove was filled with fuel at bedtime · nobody up to feed it later", 0) }   // with nobody on watch, one load before bed and that is all
    let lit = min(10, s.fire), unlit = Double(10 - lit); s.fire = max(0, s.fire - 10); if lit > 0 { s.flags["lit"] = s.day }
    if unlit > 0 && tn < 6 { let huddle = alive.filter { s.survivors[$0].job == "sleep" }.count >= 2 ? 0.75 : 1.0; for i in alive where scav != i { let c = coldOf(s.survivors[i], tn) * (s.survivors[i].job == "sleep" ? huddle : 1); s.survivors[i].health = clamp(s.survivors[i].health - min(14, 9 * c) * unlit / 10, 0, 100); s.survivors[i].morale = clamp(s.survivors[i].morale - 6 * c * unlit / 10, 0, 100) }; line((lit > 0 ? "The fire died in the night · " : "No fire · ") + "\(Int(tn.rounded()))° indoors", 2) }
    else if lit >= 10 && tn < 6 { line("The stove burned all night", 1) }
    if lit >= 10 && alive.count > 1 { for i in alive where scav != i { s.survivors[i].morale = clamp(s.survivors[i].morale + 3, 0, 100) }; if s.day % 4 == 0 { line("They sat up round the stove and talked about before", 1) } }   // a warm night together lifts them
    if s.flags["dog"] == 1 { for i in alive { s.survivors[i].morale = clamp(s.survivors[i].morale + 2, 0, 100) }; if s.day % 3 == 0 && has("raw") { add("raw", -1); line("The dog had a share of the scraps · nobody begrudged it", 0) }; if s.day % 4 == 2 { add("raw", 1); line("The dog came in from the yard with a rat in its jaws · something raw for the pot", 1) } }   // a dog by the stove lifts everyone a little, and eats a little
    campNight(scav)
    // someone who has given up: three nights at the bottom and, if there is anyone left to leave, they go
    for i in alive where alive.count > 1 { let k = "low_\(i)"
      if s.survivors[i].morale <= 3 { s.flags[k] = (s.flags[k] ?? 0) + 1 } else { s.flags[k] = nil }
      if (s.flags[k] ?? 0) >= 3 { s.survivors[i].alive = false; s.survivors[i].gone = true; s.flags[k] = nil; if rnd() < 0.4 { s.flags["back_\(i)"] = s.day + 3 + Int(rnd() * 4) }; s.flags["lost_\(i)"] = s.day + 1; line(s.survivors[i].name + " was gone in the morning. They took nothing. Nobody had seen it coming, and everybody had", 2); break }
      else if s.survivors[i].morale < 15 && s.day % 2 == 0 { line(s.survivors[i].name + " has stopped talking · a fire, a book, a good night would help", 2) } }
    let st = raidStrength()
    if st > 0 && guards.isEmpty, let ls = alive.first(where: { s.survivors[$0].quirk == "lightsleeper" && $0 != scav && s.survivors[$0].health >= 35 }) { guards.append(ls); line(s.survivors[ls].name + " sleeps light and woke at the first sound outside", 1) }   // a light sleeper is up before the boards are tried
    if st > 0 && live && !guards.isEmpty { pendingRaid = (st, guards); return }
    if st > 0 { raid(st, guards) }
    finishNight()
  }
  func finishNight() {
    if s.built.contains("collector") && (s.weather == "rain" || s.weather == "snow" || s.weather == "storm") { add("water", 2); line("The collector filled: 2 water", 1) }
    else if s.built.contains("collector") && s.camp == "heat" && s.day % 2 == 0 { add("water", 1); line("A cupful of dew in the collector by morning: 1 water", 1) }   // no rain in the heat, but the night still leaves something on the sheet
    if (s.weather == "snow" || (s.weather == "storm" && s.camp != "ash")) && s.flags["lit"] == s.day && s.camp != "heat" { add("water", 1); line("A pot of snow melted on the stove: 1 water", 1) }   // the hot ash in Ashwinter's storms is not fit to drink
    if s.flags["hintBreak"] == nil && (s.inv["wood"] ?? 0) < 2 && indoorTemp(2, noFire: true) < 6, WOOD_IN.keys.contains(where: { (WOOD_IN[$0] ?? 0) > 0 && (s.house[$0] ?? []).isEmpty && s.flags["broken_" + $0] == nil }) { s.flags["hintBreak"] = 1; line("Out of wood · the emptied furniture will burn: send someone to break it up", 3) }   // said once, when it matters
    if s.built.contains("snare") && s.day % 2 == 1 && rnd() < 0.6 { add("raw", 1); line("A rat in the snare in the cellar. It is food", 1) }   // there are always rats
    // the town is not still: people move through, die, leave things behind. Every few days a place that was picked clean has something in it again
    if s.day % (s.camp == "storm" || s.camp == "ash" ? 2 : 3) == 0, let p = places.filter({ s.visited.contains($0.id) && $0.id != "relay" && (s.left[$0.id] ?? []).count < 3 }).randomElement() {
      let cold = s.camp == "ash" || s.camp == "impact" || s.camp == "storm"
      var more = Array(p.loot.shuffled().prefix(2)); more.append(cold ? "wood" : (s.camp == "heat" ? (s.day % 2 == 0 ? "water" : "scrap") : "canned")); if s.camp == "ash" { more.append("wood"); more.append("wood") }; if s.camp == "storm" || s.camp == "ash" { more.append("canned") }; if s.camp == "ash" { more.append("raw") }   // the dead leave tins behind them too
      s.left[p.id] = (s.left[p.id] ?? []) + more
      s.flags["refill_" + p.id] = s.day
      line(["Smoke from the " + p.name + " last night. Someone has been through there and left things", "Word is somebody holed up at the " + p.name + " and did not come out. Their things are still there", "Lights moving at the " + p.name + " last night, then gone. It may be worth another look"][s.day % 3], 1) }
    townChanges()
    if s.built.contains("radio") && s.built.contains("aerial") && s.signal < SIGNAL_MAX && rnd() < 0.3 { s.signal += 1; line("The aerial pulled something in on its own in the night · signal \(s.signal) of \(SIGNAL_MAX)", 1) }   // a wire on the roof listens while you sleep
    if s.built.contains("radio") && s.signal < SIGNAL_MAX && s.flags["radio\(s.day)"] == nil && s.day > 2 && s.day % 2 == 0 { line("Nobody sat at the radio yesterday · the bearing only comes a little at a time", 0) }   // a nudge, every other morning
    for i in s.survivors.indices where s.survivors[i].gone == true { if let due = s.flags["back_\(i)"], due <= s.day { s.flags["back_\(i)"] = nil; s.survivors[i].alive = true; s.survivors[i].gone = nil; s.survivors[i].morale = 40; s.flags["came_\(i)"] = s.day; s.survivors[i].health = min(s.survivors[i].health, 60); s.survivors[i].hunger = 30; line(s.survivors[i].name + " came back in the night, thin and quiet. They do not say where they were. Nobody asks.", 1) } }   // some who walk out find there is nowhere else
    if s.kills >= 5 && s.flags["feared"] == nil { s.flags["feared"] = 1; line("Word has got round the streets: this house fights back. The gangs will think twice.", 1) }
    // who is left
    for i in s.survivors.indices where s.survivors[i].alive && s.survivors[i].health <= 0 && !(s.survivors[i].gear ?? []).isEmpty { for gd in s.survivors[i].gear ?? [] { add(gd) }; s.survivors[i].gear = []; line("What " + s.survivors[i].name + " wore went back in the cupboard · nobody wanted to be the one to do it", 0) }   // the clothes of the dead are kept for the living
    for i in s.survivors.indices where s.survivors[i].alive && s.survivors[i].health <= 0 { s.survivors[i].alive = false; s.lost += 1; s.flags["lost_\(i)"] = s.day + 1; deaths.append("day \(s.day) \(s.survivors[i].name): food \(Int(s.survivors[i].hunger)) rest \(Int(s.survivors[i].fatigue)) mood \(Int(s.survivors[i].morale)) rad \(Int(s.survivors[i].rad)) sick \(s.survivors[i].sick) indoors \(Int(indoorTemp(2))) stove \(s.built.contains("stove")) wood \(s.inv["wood"] ?? 0) stores \(food) water \(s.inv["water"] ?? 0) job \(s.survivors[i].job)"); let vd = s.survivors[i], why = s.flags["killed_\(i)"] == 1 ? ", of their wounds" : vd.hunger <= 0 ? ", starved" : (vd.rad >= 60 ? ", sick from the ash" : (vd.sick ? ", the fever" : (indoorTemp(2) < 0 ? ", of the cold" : ", of their wounds"))); line(vd.name + " died in the night" + why, 2); s.flags["lastDeath"] = s.day + 1; let rem = ["handy": "fixed the front door latch the first night with a coat hanger", "runner": "could get to the corner and back before you finished a sentence", "medic": "never once complained about the blood", "quiet": "hummed while working, so quietly you only noticed when it stopped", "strong": "carried the water up the stairs two cans at a time"][s.survivors[i].trait] ?? "kept everyone going"; line("They will remember that " + s.survivors[i].name + " " + rem + ".", 0); for k in alive { s.survivors[k].morale = clamp(s.survivors[k].morale - 15, 0, 100) } }
    if alive.isEmpty { s.ended = "lose"; s.log = (s.log ?? []) + ["Night \(s.day) · nobody was left by morning"]; return }
    bondsNight(nil)
    let ideas = RECIPES.filter { s.flags["idea_" + $0.id] == nil && !s.built.contains($0.id) && can($0.cost) }; for r in ideas { s.flags["idea_" + r.id] = 1 }
    if !ideas.isEmpty && s.day > 1 { line("New ideas for the workbench: " + ideas.prefix(3).map { $0.name.lowercased() }.joined(separator: ", "), 1) }
    for i in alive where s.survivors[i].health < 30 { line(s.survivors[i].name + " is badly hurt and will not last · TREAT with a bandage, then rest", 2) }
    needsDawn()
    let rep = s.report.filter { !$0.text.hasPrefix("Stores now") && $0.tone != 0 }, worst = rep.filter { $0.text.contains("died in the night") || $0.text.contains("was gone in the morning") }   // the losses first
    let news = (worst + rep.filter { l in !worst.contains(where: { $0.text == l.text }) }).prefix(2).map { $0.text }; var lg = s.log ?? []; lg.append("Night \(s.day) · " + (news.isEmpty ? "a quiet night" : news.joined(separator: " · "))); s.log = Array(lg.suffix(60))
    func delta(_ n: Int, _ was: Int) -> String { let d = n - was; return d == 0 ? "\(n)" : "\(n) (" + (d > 0 ? "+\(d)" : "\u{2212}\(-d)") + ")" }
    line("Stores now: food " + delta(food, preStores.0) + " · water " + delta(s.inv["water"] ?? 0, preStores.1) + " · wood " + delta(s.inv["wood"] ?? 0, preStores.2) + (alive.contains(where: { s.survivors[$0].sick || s.survivors[$0].health < 50 }) ? " · medicine \(s.inv["meds"] ?? 0) · bandages \(s.inv["bandage"] ?? 0)" : ""), 0)   // what the night cost, and what it brought
    s.day += 1; s.hour = 6; s.weather = rollWeather(s.day)
    if let m = [10: "Ten days. Somebody has been scratching a mark on the doorframe for each one.", 20: "Twenty marks on the doorframe now. Nobody talks about the number.", 30: "Thirty days. Someone cut the marks into groups of five so they are easier to count.", 40: "Forty marks. The doorframe is running out of room."][s.day] { line(m, 0); for i in alive { s.survivors[i].morale = clamp(s.survivors[i].morale + 4, 0, 100) } }   // still here
    let dl = DAY_LINES[s.camp] ?? DAY_LINES["ash"] ?? []; if !dl.isEmpty && s.day % 2 == 0 { line(dl[(s.day / 2) % dl.count], 0) }   // how the world looks this morning, every other day
    if let beat = STORY[s.camp]?[s.day] { line(beat, 3) }   // the wider story, a line on its day
    for i in s.survivors.indices where s.survivors[i].alive && s.survivors[i].job == "scav" && s.survivors[i].dest != "" { s.survivors[i].floor = 1; s.survivors[i].tfloor = 1; s.survivors[i].x = 0.025; s.survivors[i].tx = 0.24 }   // whoever was out comes in at the front door in the morning
    for i in s.survivors.indices { s.flags["lj_\(i)"] = ["sleep": 1, "guard": 2, "scav": 3][s.survivors[i].job] ?? 1; s.flags["ld_\(i)"] = (places.firstIndex(where: { $0.id == s.survivors[i].dest }) ?? -1) + 1 }   // last night's plan, kept so it can be had again
    for i in s.survivors.indices { s.survivors[i].job = "sleep"; s.survivors[i].dest = ""; s.survivors[i].busy = 0; s.survivors[i].doing = ""; s.survivors[i].st = nil; s.survivors[i].sdir = nil; s.survivors[i].tfloor = s.survivors[i].floor }
    save()
  }
  // ----- things the house comes to need: each is found in certain places and changes a rule for good
  func needPlaces(_ n: Need) -> [Place] { return places.filter { n.at.contains($0.id) } }
  var activeNeed: Need? { return NEEDS.first { s.flags["need_" + $0.id] == 1 } }
  func needsDawn() {
    if s.flags["need_filter"] == 2 { add("water", 1) }
    for i in alive where (s.survivors[i].gear ?? []).contains("fancycoat") { s.survivors[i].morale = clamp(s.survivors[i].morale + 3, 0, 100) }
    if s.flags["need_candles"] == 2 { for i in alive { s.survivors[i].morale = clamp(s.survivors[i].morale + 2, 0, 100) } }
    if s.flags["need_net"] == 2 && s.day % 2 == 0 { add("raw", 1); line("Something silver in the net this morning", 1) }
    if s.flags["need_seeds"] == 2 && s.day % 3 == 0 { add("raw", 1); line("Something to pick from the crates upstairs", 1) }
    if s.day < 3 || activeNeed != nil || rnd() > 0.4 { return }
    let pool = NEEDS.filter { s.flags["need_" + $0.id] == nil && !needPlaces($0).isEmpty && ($0.id != "bleach" || s.camp == "outbreak") && ($0.id != "sheeting" || s.camp == "ash") && ($0.id != "candles" || s.camp == "storm" || s.camp == "impact" || s.camp == "ash") && ($0.id != "salt" || s.camp == "heat") && ($0.id != "valve" || s.built.contains("radio")) && ($0.id != "atlas" || s.day >= 5) && ($0.id != "letter" || s.day >= 4) }
    guard let n = pool.randomElement() else { return }
    s.flags["need_" + n.id] = 1; let wh = needPlaces(n).filter { known($0.id) }.prefix(2).map { $0.name }; line("Needed: " + n.name.lowercased() + (wh.isEmpty ? " · somewhere past the map's edge" : " · try the " + wh.joined(separator: " or the ")), 3)
  }
  func needFound(_ placeId: String, _ who: String) { guard let n = activeNeed, n.at.contains(placeId) else { return }; s.flags["need_" + n.id] = 2; s.flags["needDay"] = s.day + 1; line(who + " found it: " + n.name.lowercased() + " · " + n.gives, 3)
    if n.id == "valve" { s.signal = min(SIGNAL_MAX, s.signal + 2) }
    if n.id == "letter" { for k in alive { s.survivors[k].morale = clamp(s.survivors[k].morale + 15, 0, 100) } } }
  // ----- mornings when someone or something turns up
  func rollEvent() -> GEvent? {
    let d = s.day; if s.ended != "" { return nil }
    if s.flags["follower"] == 1 { s.flags["follower"] = nil; if s.survivors.count < 4 && s.survivors.count < PEOPLE.count { return EVENTS[0] } }
    if s.camp == "storm" && [3, 6, 9].contains(d) && s.survivors.count < 4 { return EVENTS[0] }
    if let mv = moveEvent() { return mv }
    if let me = memoEvent() { return me }
    if d < 3 || rnd() > 0.45 { return nil }
    var pool: [GEvent] = []
    if s.survivors.count < 4 && s.survivors.count < PEOPLE.count && s.camp != "storm" { pool.append(EVENTS[0]) }
    if (s.inv["scrap"] ?? 0) >= 3 { pool.append(EVENTS[1]) }
    if food >= 2 { pool.append(EVENTS[2]) }
    if has("meds") || has("bandage") { pool.append(EVENTS[3]) }
    if (s.inv["wood"] ?? 0) >= 4 { pool.append(EVENTS[4]) }
    if s.camp != "heat" && (s.weather == "rain" || (s.weather == "storm" && s.camp != "ash")) { pool.append(EVENTS[5]) }   // only on a morning it has rained
    if s.built.contains("radio") && s.signal < SIGNAL_MAX { pool.append(EVENTS[6]) }
    if d > 2, let b = barterEvent() { pool.append(b) }
    pool += moreEvents()
    return pool.randomElement()
  }
  func applyEvent(_ e: GEvent, _ yes: Bool) -> String {
    func mood(_ m: Double) { for i in alive { s.survivors[i].morale = clamp(s.survivors[i].morale + m, 0, 100) } }
    memoFor(e.id, yes); if let r = applyMore(e, yes) { return r }
    if e.id.hasPrefix("barter:") { return applyBarter(e.id, yes) }
    if e.id.hasPrefix("move:") { return applyMove(e.id, yes) }
    switch e.id {
    case "stranger": if !yes { mood(-4); return "They went back down the road" }; let p = PEOPLE[min(PEOPLE.count - 1, s.survivors.count)]; var v = Survivor(name: p.0, trait: p.1, quirk: p.2, coat: p.3); v.hunger = 45; v.floor = 1; v.tfloor = 1; v.x = 0.025; v.tx = 0.3; s.survivors.append(v); s.log = (s.log ?? []) + ["Day \(s.day) · " + p.0 + " joined the house"]; return p.0 + " joined the house"
    case "trader": if !yes { return "The trader moved on" }; add("scrap", -3); add("canned", 2); return "Traded: 3 scrap for 2 canned food"
    case "neighbor": if !yes { mood(-5); return "Nobody slept easy after that" }; for k in ["canned", "raw", "meal"] where has(k) { add(k, -1); break }; mood(8); return "They will not forget it"
    case "kids": if !yes { mood(-6); return "The children went away" }; if has("bandage") { add("bandage", -1) } else { add("meds", -1) }; mood(10); return "It was the right thing"
    case "woodtrade": if !yes { return "They carried their parts away" }; add("wood", -4); add("parts", 2); return "Traded: 4 wood for 2 parts"
    case "rain": add("water", 2); return "Two bottles filled from the gutter"
    default: s.signal = min(SIGNAL_MAX, s.signal + 1); mood(4); return "A clear voice on the radio for a minute: signal \(s.signal) of \(SIGNAL_MAX)"
    }
  }
  func campNight(_ scav: Int?) {
    let al = alive
    if s.camp == "heat" && has("raw") && rnd() < 0.5 { add("raw", -1); line("Something raw went off in the heat · cook it the day it comes in", 2) }   // nothing keeps in the heat
    if s.camp == "heat" { let need = Int((Double(al.count) * 0.5 + (s.day > 8 ? 0.5 : 0)).rounded(.up)), have = min(need, s.inv["water"] ?? 0); add("water", -have)
      if have < need { for i in al { s.survivors[i].health = clamp(s.survivors[i].health - 10 * Double(need - have) / Double(need), 0, 100); s.survivors[i].morale = clamp(s.survivors[i].morale - 8, 0, 100) }; line(have > 0 ? "Not enough water to go round" : "No water · everyone is drying out", 2)
        if s.flags["waterTip"] == nil { s.flags["waterTip"] = 1; line("Water turns up in shops, cafés, hospitals and flats; a rain collector catches the odd storm", 0) } } else { line("Water drunk: \(need)", 0) } }
    if s.camp != "heat" { let need = (al.count + 1) / 2, have = min(need, s.inv["water"] ?? 0); add("water", -have)   // everyone drinks, here too, if less than in the heat
      if have < need { for i in al { s.survivors[i].fatigue = clamp(s.survivors[i].fatigue - 8, 0, 100); s.survivors[i].morale = clamp(s.survivors[i].morale - 4, 0, 100) }; line(have > 0 ? "Not quite enough water to go round" : "Nothing to drink · everyone is thirsty and slow", 2)
        if s.flags["waterTip"] == nil && !s.built.contains("collector") { s.flags["waterTip"] = 1; line("A rain collector on the roof would catch what falls; snow can be melted on a lit stove", 0) } } }   // once, where to look for it
    if s.camp == "outbreak" {
      for i in al where s.survivors[i].sick && has("meds") { add("meds", -1); s.survivors[i].sick = false; s.survivors[i].health = clamp(s.survivors[i].health + 15, 0, 100); line(s.survivors[i].name + " took the medicine · the fever broke", 1) }
      let ill = al.filter { s.survivors[$0].sick && s.survivors[$0].job == "sleep" }, well = al.filter { !s.survivors[$0].sick }   // the sick who sat up by the door all night were kept apart
      if !ill.isEmpty && !well.isEmpty, let i = well.randomElement(), rnd() < 0.28 * (masked(s.survivors[i]) ? 0.5 : 1) * (s.flags["need_bleach"] == 2 ? 0.5 : 1) { s.survivors[i].sick = true; line(s.survivors[i].name + " has caught the fever", 2) }
      else if let i = scav, s.survivors[i].alive, !s.survivors[i].sick, !masked(s.survivors[i]), s.day > 2, rnd() < 0.1 { s.survivors[i].sick = true; line(s.survivors[i].name + " came back with the fever", 2) }
    } else { for i in al where s.survivors[i].sick && has("meds") { add("meds", -1); s.survivors[i].sick = false; line(s.survivors[i].name + " took the medicine · the fever broke", 1) } }
    if s.camp == "impact" { let p = impPhase, d = s.day + 1
      if d == 5 { line("The fires are burning out. Now the ground has started to move.", 3) }
      if d == 10 { line("The dust has closed over the sky. It gets colder every day from here.", 3) }
      if p == 1 && rnd() < 0.5 { for i in al { s.survivors[i].fatigue = clamp(s.survivors[i].fatigue - 6, 0, 100) }; line("Smoke in the house all night · nobody slept well", 2) }
      if p == 2 && rnd() < 0.5 { if let b = s.boards.indices.filter({ s.boards[$0] > 0 }).randomElement() { s.boards[b] -= 1; line("An aftershock · boards shaken loose", 2) } else { line("An aftershock in the night", 2) }; for i in al { s.survivors[i].morale = clamp(s.survivors[i].morale - 3, 0, 100) } } }
    if s.camp == "ash" { let hot = s.weather == "storm" ? 2.0 : (s.weather == "snow" ? 1.0 : 0.0)
      if hot > 0 && s.flags["radNote"] == nil { s.flags["radNote"] = 1; line("The ash that falls with the snow is hot. A night out in it is a dose.", 3) }
      for i in al { let out = scav == i; var addR: Double = 0; if hot > 0 { addR = out ? (10 + hot * 7) * maskCut(s.survivors[i]) : (hot * 3 * (1 - insulation) * (s.flags["need_sheeting"] == 2 ? 0.5 : 1)).rounded() }; s.survivors[i].rad = clamp(s.survivors[i].rad + addR - 2, 0, 100); if s.survivors[i].rad >= 25 && (s.inv["water"] ?? 0) > al.count { add("water", -1); s.survivors[i].rad = clamp(s.survivors[i].rad - 5, 0, 100); if s.flags["wash\(s.day)"] == nil { s.flags["wash\(s.day)"] = 1; line(s.survivors[i].name + " washed the ash out of hair and clothes with a spare bottle · the dose eased a little", 0) } }   // a spare bottle to wash the ash out of hair and clothes takes some of the dose off
        if out && addR > 0 { line(s.survivors[i].name + " was out in the falling ash · dose \(Int(s.survivors[i].rad))", 2) }
        if s.survivors[i].rad >= 40 { s.survivors[i].health = clamp(s.survivors[i].health - (s.survivors[i].rad >= 70 ? 12 : 6), 0, 100); line(s.survivors[i].name + ": radiation sickness", 2) } } }
  }
  func raidChance() -> Double { if s.camp == "storm" && s.day < 5 { return 0 }; if s.day <= 1 { return 0 }   // the first night is left alone: nobody knows the house is lived in yet
    return min(0.8, 0.18 + Double(s.day) * 0.035 + (s.flags["horde"] == 1 ? 0.3 : 0) + (s.flags["noisy"] == s.day ? 0.1 : 0)) * (s.lastRaid == s.day - 1 ? 0.4 : 1) * (s.weather == "storm" ? 0.6 : (s.weather == "snow" || s.weather == "rain" ? 0.85 : 1)) * (1 - min(0.3, Double(s.kills) * 0.03)) }   // word gets round about a house that fights back   // bad weather keeps the gangs in too
  func raidStrength() -> Int {
    if NO_RAIDS { s.flags["warned"] = nil; s.flags["horde"] = nil; return 0 }
    let day = Double(s.day); if s.camp == "storm" && s.day < 5 { s.flags["warned"] = nil; s.flags["horde"] = nil; return 0 }; if s.day <= 1 { s.flags["warned"] = nil; return 0 }
    if s.flags["noRaid"] == s.day { s.flags["warned"] = nil; return 0 }   // the ones who meant to come are dead in a locked room
    let warned = s.flags["warned"] == 1; s.flags["warned"] = nil
    let chance = warned ? 1 : raidChance(); s.flags["horde"] = nil   // a gang on the street lasts the one night
    if rnd() > chance { return 0 }
    s.lastRaid = s.day; let n = alive.count
    return min(1 + Int(rnd() * 3), min(2 + s.day / 5, n + (n > 1 ? 2 : 1)))
  }
  func raidLoss(_ take: Int) -> Int { var took = 0; for _ in 0..<take { let ks = ["canned", "meal", "water", "wood", "meds", "bandage", "parts", "scrap", "fuel", "raw"].filter { has($0) }; if let k = ks.randomElement() { add(k, -1); took += 1 } }; return took }
  func raid(_ st: Int, _ guards: [Int]) {
    let strength = Double(st)
    var def = Double(s.boards.reduce(0, +)) * 0.45 + (s.built.contains("trap") ? 1 : 0) + (s.flags["dog"] == 1 ? 0.6 : 0)   // a dog hears them first
    for gi in guards { def += 1.3 + armPower(gi) * 0.2 }
    if guards.contains(where: { armGun($0) != nil }) { let n = min(s.inv["ammo"] ?? 0, 1 + Int(strength) / 3); add("ammo", -n); line("Shots in the night · \(n) round" + (n == 1 ? "" : "s") + " spent", 1) }
    if def >= strength { line("They tried the house in the night and were driven off", 1); if let g = guards.randomElement(), rnd() < 0.3 { s.survivors[g].health = clamp(s.survivors[g].health - 10, 0, 100); line(s.survivors[g].name + " was hurt holding the door", 2) }; if let b = s.boards.indices.filter({ s.boards[$0] > 0 }).randomElement(), rnd() < 0.5 { s.boards[b] -= 1 } }
    else { let took = raidLoss(Int(((strength - def) * 3).rounded(.up)))
      line("Raiders got into the house" + (took > 0 ? " · \(took) things taken" : " and found nothing"), 2)
      if let v = alive.randomElement() { s.survivors[v].health = clamp(s.survivors[v].health - (12 + rnd() * 18), 0, 100); line(s.survivors[v].name + " was hurt", 2) }
      for i in alive { s.survivors[i].morale = clamp(s.survivors[i].morale - 8, 0, 100) }
      for b in s.boards.indices where s.boards[b] > 0 { s.boards[b] -= 1 } }
  }

  // ----- a bot for the build machine: plays days with no one watching and reports
  func botDay() {
    let al = alive
    for (k, id) in s.house.keys.sorted().enumerated() where k < 3 { for g in s.house[id] ?? [] { add(g) }; s.house[id] = nil }
    for r in RECIPES where r.build && !s.built.contains(r.id) && can(r.cost) { pay(r.cost); s.built.append(r.id) }
    for t in ["crowbar", "cutters", "shovel"] { if !has(t) && roads.contains(where: { $0.need == t }), let r = RECIPES.first(where: { $0.id == t }), can(r.cost) { pay(r.cost); add(t) } }   // the tools that open the roads, made as soon as they can be
    if s.camp == "ash" || s.camp == "outbreak", let i = al.first(where: { !masked(s.survivors[$0]) }), can(["scrap": 1]) { pay(["scrap": 1]); add("ragmask"); wear(i, "ragmask") }   // a cloth mask each for those without one
    let spare = s.camp == "heat" || s.camp == "outbreak" ? 4 : 10   // in the cold, wood goes on the fire before it goes on the windows
    for b in s.boards.indices where s.boards[b] < 3 && (s.inv["wood"] ?? 0) >= spare { add("wood", -2); s.boards[b] += 1 }
    if (s.inv["wood"] ?? 0) < 2 && indoorTemp(2, noFire: true) < 6, let id = WOOD_IN.keys.sorted().first(where: { (WOOD_IN[$0] ?? 0) > 0 && (s.house[$0] ?? []).isEmpty && s.flags["broken_" + $0] != 1 }) { s.flags["broken_" + id] = 1; add("wood", WOOD_IN[id] ?? 2) }   // the bot breaks up furniture when there is nothing else to burn
    if s.built.contains("stove") && (s.inv["wood"] ?? 0) >= 2 && indoorTemp(2, noFire: true) < 6 && s.fire < 10 { add("wood", -2); s.fire += 6 }
    while s.built.contains("stove") && has("canned") && has("water") && (s.camp != "heat" || (s.inv["water"] ?? 0) > al.count) { add("canned", -1); add("water", -1); add("meal", 2) }
    while s.built.contains("stove") && has("raw") && s.fire > 0 { add("raw", -1); add("meal", 1) }
    for i in al { if s.survivors[i].hunger < 55 { _ = eat(i) }; if s.survivors[i].health < 60 && has("bandage") { add("bandage", -1); s.survivors[i].health = clamp(s.survivors[i].health + 25, 0, 100) }; if s.survivors[i].rad >= 40 && !s.survivors[i].sick && has("meds") { add("meds", -1); s.survivors[i].rad = clamp(s.survivors[i].rad - 25, 0, 100) } }
    if s.built.contains("radio") && s.signal < SIGNAL_MAX && rnd() < 0.6 { s.signal += 1; for i in al { s.survivors[i].morale = clamp(s.survivors[i].morale + 4, 0, 100) } }   // most nights the radio gives a little more, and a voice lifts everyone as it does for a player; some nights only static
    tick(14)
    if s.fire > 0 && al.count >= 2 { for i in al { s.survivors[i].morale = clamp(s.survivors[i].morale + 6, 0, 100) } }   // the evening by the stove a player gets, given to the bot too
    if s.signal >= SIGNAL_MAX && s.flags["botBearing"] == nil { s.flags["botBearing"] = s.day }
    let fit = al.sorted { s.survivors[$0].health + s.survivors[$0].fatigue > s.survivors[$1].health + s.survivors[$1].fatigue }
    for i in al { s.survivors[i].job = "sleep" }
    let ashFalling = s.camp == "ash" && (s.weather == "snow" || s.weather == "storm") && !masked(s.survivors[fit.first ?? 0]) && food >= 2 * al.count   // nobody sensible goes out in the hot ash without a mask, unless the food is running out
    let gate0 = s.signal >= SIGNAL_MAX ? roads.filter({ $0.flag == "relay" }).map({ $0.a == "relay" ? $0.b : $0.a }).first(where: { !s.visited.contains($0) && reachable($0) }) : nil
    if let g = fit.first, reachable("relay") { s.survivors[g].job = "scav"; s.survivors[g].dest = "relay" }   // once the relay can be reached, whoever is fittest goes, hurt or not: a person would
    else if let g = fit.first, let gt = gate0, s.survivors[g].health > 15 { s.survivors[g].job = "scav"; s.survivors[g].dest = gt }   // and with the bearing, the place the relay road starts from is worth the risk
    else if let g = fit.first, s.survivors[g].health > 35, !ashFalling { let opts = places.filter { reachable($0.id) && (s.left[$0.id] == nil || !(s.left[$0.id] ?? []).isEmpty || $0.id == "relay") }
      // the relay if it can be reached; then whatever is needed; then somewhere new, the safest first; then wherever has most left
      let needAt = activeNeed.map { needPlaces($0).map { $0.id } } ?? []
      let cold = s.camp != "heat" && s.camp != "outbreak", woodLow = cold && (s.inv["wood"] ?? 0) < 6
      let woody = woodLow && food >= 2 * al.count ? opts.filter({ p in !s.visited.contains(p.id) && p.loot.contains("wood") && p.danger <= 3 }).sorted(by: { $0.danger < $1.danger }).first : nil   // short of wood in the cold, and fed: somewhere new that should have wood
      let gate = s.signal >= SIGNAL_MAX ? roads.filter({ $0.flag == "relay" }).map({ $0.a == "relay" ? $0.b : $0.a }).first(where: { !s.visited.contains($0) }) : nil   // with the bearing, the place the relay road starts from comes first
      var toward: Place? = nil   // the gate not yet in reach: somewhere new on the way to it, by the open roads
      if let gt = gate { var dist: [String: Int] = [gt: 0]; var q = [gt]; while !q.isEmpty { let a = q.removeFirst(); for r in roads where blocked(r) == "" && r.flag != "relay" { let b = r.a == a ? r.b : (r.b == a ? r.a : ""); if b != "" && dist[b] == nil { dist[b] = (dist[a] ?? 0) + 1; q.append(b) } } }
        toward = opts.filter({ !s.visited.contains($0.id) && dist[$0.id] != nil }).min(by: { (dist[$0.id] ?? 99) < (dist[$1.id] ?? 99) }) }
      let pick = opts.first(where: { $0.id == "relay" }) ?? opts.first(where: { $0.id == gate }) ?? toward ?? woody ?? opts.first(where: { needAt.contains($0.id) }) ?? opts.filter({ !s.visited.contains($0.id) }).sorted(by: { $0.danger < $1.danger }).first ?? opts.max(by: { (s.left[$0.id] ?? []).count < (s.left[$1.id] ?? []).count })
      if let p = pick { s.survivors[g].job = "scav"; s.survivors[g].dest = p.id } }
    if fit.count > 1 { s.survivors[fit[1]].job = "guard" }
    endDay()
    if let e = rollEvent() { _ = applyEvent(e, true) }
  }
  static func botReport(_ games: Int = 6) -> String {
    var out = ""
    for c in CAMPAIGNS { var wins = 0, days = 0, kept = 0, left = 0; for run in 0..<games { let g = Game.fresh(c.id); var n = 0; while g.s.ended == "" && n < 60 { g.botDay(); n += 1 }; if g.s.ended == "win" { wins += 1; kept += g.alive.count }; days += g.s.day; left += g.s.survivors.filter { $0.gone == true }.count
      out += "\(c.id) run \(run): \(g.s.ended == "" ? "alive" : g.s.ended) day \(g.s.day) people \(g.alive.count)/\(g.s.survivors.count) places \(g.s.visited.count) signal \(g.s.signal) food \(g.food) bearing day \(g.s.flags["botBearing"] ?? 0) gate \(g.roads.filter { $0.flag == "relay" }.map { ($0.a == "relay" ? $0.b : $0.a) + (g.s.visited.contains($0.a == "relay" ? $0.b : $0.a) ? " seen" : " not seen") }.joined()) relay \(g.known("relay") ? "known" : "unknown") \(g.reachable("relay") ? "reachable" : "cut off")\n"; for d in g.deaths { out += "    " + d + "\n" } }; out = "\(c.id): \(wins) of \(games) won, \(days / games) days on average, \(kept) people brought through to the relay, \(left) walked out\n" + out }
    UserDefaults.standard.removeObject(forKey: key)
    return out
  }
}
