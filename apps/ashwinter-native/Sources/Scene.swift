import SpriteKit
import UIKit

func hex(_ h: String, _ a: CGFloat = 1) -> UIColor { var v: UInt64 = 0; Scanner(string: h).scanHexInt64(&v); return UIColor(red: CGFloat((v >> 16) & 255) / 255, green: CGFloat((v >> 8) & 255) / 255, blue: CGFloat(v & 255) / 255, alpha: a) }
let INK = hex("efe8dc"), DIM = hex("9a958a"), GOLD = hex("e0b860"), RED = hex("e0705a"), GREEN = hex("9ccc8c"), PANEL = hex("17191c"), LINE = hex("5a5d62")
let FONT = "AvenirNextCondensed-DemiBold", FONTB = "AvenirNextCondensed-Bold", FONTR = "AvenirNextCondensed-Regular"
let CAMP_SKY: [String: (String, String)] = ["storm": ("070b1c", "1c3a4a"), "heat": ("f0b060", "b8502c"), "outbreak": ("16201a", "24332a"), "impact": ("1a1420", "6a2c20"), "ash": ("2a1c1c", "6a3a26")]

enum Mode { case title, areas, pick, intro, home, craft, plan, map, dawn, end, scav, raid, event, walk, wardrobe, pause, help, journal, person, supplies }
struct Spot { let id: String; let floor: Int; let x: CGFloat; let name: String; let kind: String; let w: CGFloat; let h: CGFloat; let col: String }
let WOOD_IN: [String: Int] = ["shelves": 3, "boxes": 2, "cupboard": 3, "attic": 2, "fridge": 0]   // what an emptied piece of furniture gives when it is broken up for the stove
let SPOT_HOME: [Spot] = [
  Spot(id: "shelves", floor: 0, x: 0.14, name: "Shelves", kind: "search", w: 46, h: 50, col: "5a4a38"),
  Spot(id: "boxes", floor: 0, x: 0.32, name: "Boxes", kind: "search", w: 40, h: 28, col: "6a5a40"),
  Spot(id: "rubble1", floor: 0, x: 0.61, name: "Rubble", kind: "dig", w: 60, h: 26, col: "5c564c"),
  Spot(id: "rubble3", floor: 0, x: 0.88, name: "Rubble", kind: "dig", w: 60, h: 26, col: "5c564c"),
  Spot(id: "hatch", floor: 0, x: 0.98, name: "Coal hatch", kind: "board4", w: 12, h: 40, col: "3a2c22"),
  Spot(id: "bench", floor: 0, x: 0.72, name: "Workbench", kind: "bench", w: 70, h: 30, col: "4a4640"),
  Spot(id: "door", floor: 1, x: 0.02, name: "Door", kind: "board0", w: 30, h: 62, col: "3a2c22"),
  Spot(id: "sofa", floor: 1, x: 0.2, name: "Sofa", kind: "search", w: 60, h: 24, col: "5c4a52"),
  Spot(id: "cupboard", floor: 1, x: 0.38, name: "Cupboard", kind: "search", w: 40, h: 54, col: "5a4e3c"),
  Spot(id: "stairs", floor: 1, x: 0.47, name: "Stairs", kind: "stairfix", w: 30, h: 26, col: "3a2c20"),
  Spot(id: "stove", floor: 1, x: 0.66, name: "Stove", kind: "stove", w: 34, h: 40, col: "2c2c30"),
  Spot(id: "fridge", floor: 1, x: 0.82, name: "Fridge", kind: "search", w: 28, h: 56, col: "8a8e90"),
  Spot(id: "win1", floor: 1, x: 0.98, name: "Window", kind: "board1", w: 12, h: 40, col: "3a4a5a"),
  Spot(id: "win2", floor: 2, x: 0.02, name: "Window", kind: "board2", w: 12, h: 40, col: "3a4a5a"),
  Spot(id: "rubble2", floor: 2, x: 0.5, name: "Rubble", kind: "dig", w: 60, h: 26, col: "5c564c"),
  Spot(id: "win3", floor: 2, x: 0.98, name: "Window", kind: "board3", w: 12, h: 40, col: "3a4a5a"),
  Spot(id: "wardrobe", floor: 2, x: 0.2, name: "Wardrobe", kind: "search", w: 40, h: 58, col: "4e3e30"),
  Spot(id: "attic", floor: 2, x: 0.36, name: "Trunk", kind: "search", w: 40, h: 24, col: "5a4630"),
  Spot(id: "bed", floor: 2, x: 0.68, name: "Bed", kind: "bed", w: 70, h: 22, col: "6a6258"),
  Spot(id: "radio", floor: 2, x: 0.88, name: "Radio", kind: "radio", w: 30, h: 26, col: "3c3a34")
]
var SPOTS: [Spot] = SPOT_HOME   // where things stand now: the stove, the bed, the radio can be moved (see Placing.swift)

final class GameScene: SKScene {
  var mode: Mode = .title
  var game: Game?
  var taps: [(CGRect, () -> Void)] = []
  let world = SKNode(), figs = SKNode(), light = SKNode(), ui = SKNode()
  let cardLayer = SKNode(); var cardQ: [(String, String, UIColor)] = []; var cardBusy = false
  // The camera: at home it sits close on whoever is selected and follows them; a pinch or the zoom button changes how close. A drag looks around.
  var zoomHome: CGFloat = 1.5, zoomScav: CGFloat = 1, camZ: CGFloat = 1, camF = CGPoint.zero, camOff = CGPoint.zero, camSel = -1, pinch0: CGFloat = 1
  var touchStart: CGPoint? = nil, touchMoved = false
  var padDir = 0, padKnob: CGFloat = 0, padShown = false, padMode = Mode.title, padTouch: UITouch? = nil
  var dustT = 0.0   // when the next puff of dust comes off a heap being dug
  var wanderT = 9.0   // when someone idle next shifts where they stand
  var lightHalf = -1   // the half hour the house's light was last drawn for
  var nightFalling = false, lastTap = CGPoint.zero, armedAt = CGPoint.zero, armedT = 0.0   // armedAt: where on the screen the first tap on a thing landed
  var armed: [Int: String] = [:], workTotal: [Int: Double] = [:]   // armed: the thing each person was sent to stand at (a second tap on it uses it); workTotal: how long the job they are on takes in all
  var fpsOn = false, fpsN = 0, fpsT = 0.0; let fpsLabel = SKLabelNode(fontNamed: "Menlo")   // a frame counter for testing: tap the build number on the title to show it
  var pen = SKNode()
  var portraitTex: [String: SKTexture] = [:]
  var safeL: CGFloat = 0, safeR: CGFloat = 0, safeB: CGFloat = 0
  var W: CGFloat { return size.width }
  var H: CGFloat { return size.height }
  var sel = 0, fast = false, planFor = 0
  var introT = 0.0, introCamp = "ash", last: TimeInterval = 0, hudT = 0.0, clock = 0.0
  var msg = "", msgT = 0.0, note = ""
  var shotMode = false; var demoI = -1; var demoT = 0.0; var reviewTab = 0
  var confirmNew = false   // NEW GAME tapped once over a saved game
  var placing = ""   // the id of the thing being moved, while waiting for a tap on the floor
  var supplyPick = ""; var stealthKit = 0; var liveFace: LiveFace?; var personSays = ""; var personSaysT = 0.0; var personFly: (String, CGPoint)?
  var stealthLast = "military"; var stealthResult = ""; var stealthGot: [String] = []   // the last stealth run: where, and how it went
  var preview = ""   // "areas": walking a place unhurt and untimed; "stealth": the military post on its own. Nothing is kept.
  var scav: Scav?
  var raidS: Raid?
  var event: GEvent?
  var helpBack: Mode = .title
  lazy var glowTex: SKTexture = { let sz = CGSize(width: 128, height: 128); let img = UIGraphicsImageRenderer(size: sz).image { c in
      let cols = [UIColor(red: 1, green: 0.7, blue: 0.38, alpha: 0.30).cgColor, UIColor(red: 1, green: 0.66, blue: 0.34, alpha: 0.10).cgColor, UIColor(red: 1, green: 0.62, blue: 0.3, alpha: 0).cgColor] as CFArray
      if let gr = CGGradient(colorsSpace: CGColorSpaceCreateDeviceRGB(), colors: cols, locations: [0, 0.4, 1]) { c.cgContext.drawRadialGradient(gr, startCenter: CGPoint(x: 64, y: 64), startRadius: 0, endCenter: CGPoint(x: 64, y: 64), endRadius: 64, options: []) } }
    return SKTexture(image: img) }()
  lazy var softTex: SKTexture = { let sz = CGSize(width: 128, height: 128); let img = UIGraphicsImageRenderer(size: sz).image { c in
      let cols = [UIColor(red: 1, green: 1, blue: 1, alpha: 0.5).cgColor, UIColor(red: 1, green: 1, blue: 1, alpha: 0.18).cgColor, UIColor(red: 1, green: 1, blue: 1, alpha: 0).cgColor] as CFArray
      if let gr = CGGradient(colorsSpace: CGColorSpaceCreateDeviceRGB(), colors: cols, locations: [0, 0.45, 1]) { c.cgContext.drawRadialGradient(gr, startCenter: CGPoint(x: 64, y: 64), startRadius: 0, endCenter: CGPoint(x: 64, y: 64), endRadius: 64, options: []) } }
    return SKTexture(image: img) }()
  let wxNode = SKNode()
  var wxKey = ""
  var shotOpenAll = false   // test pictures only: leave everything that was opened standing open
  var arriving = false, arriveHold: Double = -9   // the walk home is ending at the door; then how long the house is still held seen whole before the view settles on the person
  var walkX: CGFloat = 60, walkTX: CGFloat = 60, walkCap = 0, stepT = 0.0
  var fx = FXState()
  var walkOut = -1, walkLen: CGFloat = WALK_LEN, walkFoe: CGFloat = -1, walkFoeDone = false   // a night out starts with the walk there; walkOut is who is going

  // ----- layout of the house on the screen
  var hx: CGFloat { return max(safeL, 16) + W * 0.03 }
  var hw: CGFloat { return W - hx - max(safeR, 16) - W * 0.03 }
  var fh: CGFloat { return (H - 50 - 64) / 3 }
  func fy(_ f: Int) -> CGFloat { return 64 + CGFloat(f) * fh }

  override func didMove(to view: SKView) {
    backgroundColor = hex("0b0c0f"); addChild(world); addChild(figs); addChild(light); addChild(ui); ui.zPosition = 48   // buttons above the near posts and flakes that slide past the lens
    let zs = UserDefaults.standard.double(forKey: "ashwinter_zoom"); if zs >= 1 { zoomHome = CGFloat(min(2.4, max(Double(ZOOM_MIN), zs))) }
    if (view.gestureRecognizers ?? []).isEmpty { view.addGestureRecognizer(UIPinchGestureRecognizer(target: self, action: #selector(onPinch(_:)))) }; Sound.shared.on = !UserDefaults.standard.bool(forKey: "ashwinter_sound_off")
    let a = ProcessInfo.processInfo.arguments
    if a.contains("-bot-report") { let t = Game.botReport(a.contains("-bot-many") ? 12 : 6); if let d = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first { try? t.write(to: d.appendingPathComponent("bot.txt"), atomically: true, encoding: .utf8) } }
    if a.contains("-auto-roam") { let t = autoRoam(); if let d = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first { try? t.write(to: d.appendingPathComponent("roam.txt"), atomically: true, encoding: .utf8) }; shotMode = true; return }
    if a.contains("-auto-report") { let t = autoReport(); if let d = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first { try? t.write(to: d.appendingPathComponent("auto.txt"), atomically: true, encoding: .utf8) }; shotMode = true; return }
    if let i = a.firstIndex(of: "-shot"), i + 2 < a.count { shotMode = true; shot(a[i + 1], a[i + 2]); return }
    go(.title)
  }
  func shot(_ what: String, _ camp: String) {
    zoomHome = what == "home_zoom" ? 1.6 : (what == "home" ? ZOOM_MIN : 1)   // test shots show the whole house unless they ask for the close view, or the house as it first opens
    if what == "help" { helpBack = .title; go(.help); return }
    if what == "pick" { go(.pick); return }
    if what == "walk" || what == "fire" { let at: CGFloat = what == "fire" ? 1480 : 900; game = Game.fresh("storm"); walkX = at; walkTX = at; walkCap = 2; msg = WALK_CAPS[what == "fire" ? 2 : 1].1; msgT = 9; go(.walk); walkX = at; walkTX = at; layoutWalk(0); return }
    if what.hasPrefix("intro") { introCamp = camp; let k = Int(what.dropFirst(5)) ?? 1; introT = Double(k) * 4.2 + 2.0; go(.intro); return }
    let g = Game.fresh(camp); game = g
    if what == "figs" || what == "figs_big" { figShot(what == "figs_big"); return }
    if what == "figs_mh" { figShotMH(); return }
    if ["rain", "snow", "storm", "fog"].contains(what) { g.s.weather = what; g.s.hour = 13; go(.home); return }
    if what == "built" { for b in ["aerial", "collector", "snare"] where !g.s.built.contains(b) { g.s.built.append(b) }; for n in ["batteries", "valve", "letter", "atlas", "manual", "saw", "filter", "flue", "candles", "insul", "net"] { g.s.flags["need_" + n] = 2 } }   // the built-up house shows the roof aerial and the rest, and everything found for it
    if what == "night" || what == "built" { for b in ["stove", "bed", "radio"] where !g.s.built.contains(b) { g.s.built.append(b) }
      g.s.fire = 8; g.s.boards = [2, 1, 1]; g.add("wood", 6); g.add("water", 3); g.s.house["cupboard"] = []; g.s.house["fridge"] = []; g.s.house["attic"] = []; g.s.hour = what == "night" ? 22 : 13; go(.home); return }
    if what == "sofa", let sp = SPOTS.first(where: { $0.id == "sofa" }), let i = g.alive.first { g.s.hour = 13; g.s.house["sofa"] = []; let x = standX(sp)   // someone resting on the sofa
      g.s.survivors[i].floor = sp.floor; g.s.survivors[i].tfloor = sp.floor; g.s.survivors[i].x = x; g.s.survivors[i].tx = x; g.s.survivors[i].spot = "!sofa"; g.s.survivors[i].doing = "Resting"; g.s.survivors[i].busy = 1; workTotal[i] = 1.5
      sel = i; go(.home); for _ in 0..<8 { placeFigures(0) }; return }
    if what == "searching" { g.s.hour = 13; g.s.flags["stairsOut"] = nil   // people at work through the house, each at its own thing; the last one low and sat on the cellar floor
      while g.s.survivors.count < min(6, PEOPLE.count) { let p = PEOPLE[g.s.survivors.count]; g.s.survivors.append(Survivor(name: p.0, trait: p.1, quirk: p.2, coat: p.3)) }
      for (k, id) in ["fridge", "boxes", "attic", "cupboard", "wardrobe"].enumerated() where k < g.s.survivors.count - 1 { guard let sp = SPOTS.first(where: { $0.id == id }) else { continue }
        if (g.s.house[id] ?? []).isEmpty { g.s.house[id] = ["canned", "water"] }; let x = standX(sp); g.s.survivors[k].floor = sp.floor; g.s.survivors[k].tfloor = sp.floor; g.s.survivors[k].x = x; g.s.survivors[k].tx = x
        g.s.survivors[k].spot = "!" + id; g.s.survivors[k].doing = "Searching"; g.s.survivors[k].busy = 3; workTotal[k] = 4 }
      let l = g.s.survivors.count - 1; g.s.survivors[l].floor = 0; g.s.survivors[l].tfloor = 0; g.s.survivors[l].x = 0.5; g.s.survivors[l].tx = 0.5; g.s.survivors[l].morale = 10; g.s.survivors[l].health = 45; if g.s.survivors.count > 2 { g.s.survivors[0].health = 25 }   // bandages to see
      sel = l; armed[l] = "shelves"; go(.home); for _ in 0..<8 { placeFigures(0) }; openTick(); armTick(); return }   // test shots do not run the day: turn them to their things and open them here
    if what != "home" { for _ in 0..<4 { g.botDay() } }
    g.s.hour = 13; if g.s.ended != "" { go(.end); return }
    if what == "scav" { if let p = g.places.first(where: { g.reachable($0.id) && $0.id != "relay" && $0.floors > 1 }) ?? g.places.first(where: { g.reachable($0.id) }), let i = g.alive.first { g.s.survivors[i].job = "scav"; g.s.survivors[i].dest = p.id; g.s.day = 9; startScav(i); if let sc = scav { sc.px = 420; sc.tx = 420; layoutScav(0) } }; return }
    if what == "scav_kennel" || what == "scav_military" { let id = what == "scav_kennel" ? "kennel" : "military"   // the dogs, and the guards with rifles
      if let p = g.places.first(where: { $0.id == id }), let i = g.alive.first { g.s.survivors[i].job = "scav"; g.s.survivors[i].dest = p.id; g.s.day = 9; startScav(i)
        if let sc = scav { let th = sc.npcs.filter { $0.floor == 0 && ($0.dog || $0.armed) }.min(by: { $0.x < $1.x }); let x = max(160, (th?.x ?? 520) - 150); sc.px = x; sc.tx = x
          if let q = th, q.armed { q.chase = true; q.aimT = 0.5; q.dir = -1 }; layoutScav(0) } }; return }
    if what == "areas" { game = nil; go(.areas); return }
    if what == "scav_hospital" { if let p = PLACES.first(where: { $0.id == "hospital" }), let i = g.alive.first { g.s.survivors[i].job = "scav"; g.s.survivors[i].dest = p.id; g.s.day = 9; startScav(i); if let sc = scav { sc.px = 330; sc.tx = 330; layoutScav(0) } }; return }   // the strip lights where the power is on
    if what.hasPrefix("place_") { if let p = PLACES.first(where: { $0.id == String(what.dropFirst(6)) }), let i = g.alive.first { g.s.survivors[i].job = "scav"; g.s.survivors[i].dest = p.id; g.s.day = 9; startScav(i); if let sc = scav { sc.px = 330; sc.tx = 330; layoutScav(0) } }; return }   // any place by its id, for a look inside
    if what.hasPrefix("states_") { let all = STATE_OPEN.keys.sorted(), n = Int(what.dropFirst(7)) ?? 0; SHOT_PICS = Array(all[min(all.count, n * 3)..<min(all.count, n * 3 + 3)])   // the things with an open picture, three at a time, all standing open
      if let p = PLACES.first(where: { $0.id == "police" }), let i = g.alive.first { g.s.survivors[i].job = "scav"; g.s.survivors[i].dest = p.id; g.s.day = 9; startScav(i); if let sc = scav { sc.px = 330; sc.tx = 330; layoutScav(0); shotOpenAll = true
        for sp in sc.spots { if let n = sp.node, !sp.body, !sp.hide, n.childNode(withName: "opn") == nil { scavOpenMake(n, sp.items) } } } }; return }
    if what.hasPrefix("opened_") { if let p = PLACES.first(where: { $0.id == String(what.dropFirst(7)) }), let i = g.alive.first { g.s.survivors[i].job = "scav"; g.s.survivors[i].dest = p.id; g.s.day = 9; startScav(i); if let sc = scav { sc.px = 330; sc.tx = 330; layoutScav(0); shotOpenAll = true
        for sp in sc.spots { if let n = sp.node, !sp.body, !sp.hide, n.childNode(withName: "opn") == nil { scavOpenMake(n, sp.items) } } } }; return }   // the same place with everything that opens standing open, to check the open pictures
    if what.hasPrefix("yard_") { if let p = PLACES.first(where: { $0.id == String(what.dropFirst(5)) }), let i = g.alive.first { g.s.survivors[i].dest = p.id; g.s.day = 9; startWalkOut(i); walkX = walkLen - 470; walkTX = walkX; layoutWalk(0) }; return }   // the street outside a place, stood where its yard is
    if what == "walkout_rain" { g.s.weather = "rain" }
    if what == "walkout" || what == "walkout_rain" { if let p = g.places.filter({ g.reachable($0.id) && $0.id != "relay" }).max(by: { $0.danger < $1.danger }), let i = g.alive.first { g.s.survivors[i].dest = p.id; g.s.day = 9; startWalkOut(i); walkX = walkLen * 0.45; walkTX = walkX; layoutWalk(0) }; return }
    if what == "stairs" { let g2 = Game.fresh(camp); game = g2; g2.s.flags["stairsOut"] = nil; g2.s.hour = 13   // one halfway up the flight, one halfway up the cellar ladder
      if g2.s.survivors.count > 0 { g2.s.survivors[0].floor = 1; g2.s.survivors[0].tfloor = 2; g2.s.survivors[0].st = 0.5; g2.s.survivors[0].sdir = 1; g2.s.survivors[0].tx = 0.7 }
      if g2.s.survivors.count > 1 { g2.s.survivors[1].floor = 0; g2.s.survivors[1].tfloor = 1; g2.s.survivors[1].st = 0.45; g2.s.survivors[1].sdir = 1; g2.s.survivors[1].tx = 0.3 }
      go(.home); placeFigures(0.3); return }
    if what == "home_zoom" { game = Game.fresh(camp); go(.home); camStep(1); return }
    if what == "people" { go(.title); world.removeAllChildren(); ui.removeAllChildren(); light.removeAllChildren(); taps.removeAll(); box(0, 0, W, H, fill: hex("2b2622"), to: world)
      let coats = ["4a5a48", "6a4b5c", "3f5273", "5a5448", "476a66", "6a2a34", "3a2420", "4d5d78"]
      for k in 0..<8 { let n = person(coats[k], SKINS[k % 6], "", k, pack: k == 0); n.setScale(2.5); n.position = CGPoint(x: W * (0.1 + 0.115 * CGFloat(k)), y: H * 0.53); world.addChild(n)
        if k == 5 { stride(n, 0.5) }; if k == 6 { stride(n, -0.4, -1) }; if k == 7 { stride(n, 0.25) } }
      for k in 0..<8 { let n = SKNode(); n.setScale(2.5); n.position = CGPoint(x: W * (0.1 + 0.115 * CGFloat(k)), y: H * 0.09); world.addChild(n)
        if k == 0 { buildBody(n, hex("5a6a4a"), hex(SKINS[0]), hex(HAIRS[0]), 0, gear: ["vest", "helmet", "boots"]) }
        else if k == 1 { buildBody(n, hex(coats[2]), hex(SKINS[2]), hex(HAIRS[2]), 2, gear: ["gasmask", "woolhat"]) }
        else if k == 2 { n.addChild(shadowPerson(3)) }
        else if k == 3 { buildBody(n, hex(coats[3]), hex(SKINS[3]), hex(HAIRS[3]), 3); sitPose(n); n.position = CGPoint(x: n.position.x, y: H * 0.09 - 23 * 2.5) }
        else { buildBody(n, hex(coats[(k + 3) % 8]), hex(SKINS[(k + 2) % 6]), hex(HAIRS[(k + 4) % 7]), k + 5); stride(n, CGFloat(k - 5) * 0.22, k % 2 == 0 ? 1 : -1) } }
      return }
    if what.hasPrefix("peek_") || what == "room" { if let p = g.places.first(where: { g.reachable($0.id) && $0.id != "relay" && $0.floors > 1 }) ?? g.places.first(where: { g.reachable($0.id) }), let i = g.alive.first { g.s.survivors[i].job = "scav"; g.s.survivors[i].dest = p.id; g.s.day = 9; startScav(i)
        if let sc = scav { if let old = sc.sit { sc.width = old.door; sc.npcs.removeAll(where: { $0.scene }) }; sc.sit = nil; makeSit(sc, p, g, force: what == "room" ? "hostage" : String(what.dropFirst(5)))
          if let st = sc.sit { sc.pfloor = st.floor; sc.tfloor = st.floor; sc.px = st.door - 120; sc.tx = sc.px; if what == "room" { st.open = true; sc.glass.append((st.door - 220, st.floor)) } else { sc.peek = true; st.peekT = 6 } }
          go(.scav) } }; return }
    if what == "person" || what == "supplies" { for (k, n) in ["meal": 2, "canned": 3, "raw": 1, "water": 4, "bandage": 2, "meds": 1, "books": 1, "wood": 6, "scrap": 3, "parts": 2, "cloth": 1, "fuel": 1, "knife": 1, "pistol": 1, "ammo": 5, "lockpick": 1, "crowbar": 1, "wool": 1, "ushanka": 1] { g.s.inv[k] = n }
      g.s.survivors[0].gear = ["patched", "work"]; g.s.survivors[0].hunger = 42; g.s.survivors[0].morale = 22; g.s.flags["outs_0"] = 3; g.s.flags["need_candles"] = 2; if g.s.survivors.count > 2 { g.addBond(0, 1, 4); g.addBond(0, 2, -4) }; g.s.built = ["stove", "bench"]; sel = 0; supplyPick = what == "supplies" ? "canned" : ""; go(what == "person" ? .person : .supplies); return }
    if what == "loot" { if let p = g.places.first(where: { g.reachable($0.id) && $0.id != "relay" }), let i = g.alive.first { g.s.survivors[i].job = "scav"; g.s.survivors[i].dest = p.id; startScav(i)
        if let sc = scav, let k = sc.spots.indices.first(where: { !sc.spots[$0].hide && !sc.spots[$0].body }) { sc.spots[k].items = ["canned", "water", "bandage", "scrap", "pistol", "wool"]; sc.spots[k].opened = true; sc.pack = ["wood", "canned", "parts"]; sc.loot = k; go(.scav); scavOpenTick(sc) } }; return }
    if what == "stealthpick" { UserDefaults.standard.set(["military": [6, 1, 2], "pharmacy": [4, 0, 1], "kennel": [2, 1, 1]], forKey: "ashwinter_stealth"); stealthKit = 1; stealthGot = ["pistol", "ammo", "meds", "canned"]; stealthResult = "Out of the Military Post with 4 things · 1 down · 1 taken down quietly"; stealthLast = "military"; reviewTab = 3; go(.areas); return }
    if what == "raid" { g.s.day = 8; g.s.boards = [2, 1, 0]; let gs = Array(g.alive.prefix(2)); g.pendingRaid = (3, gs); shotMode = false; startRaid(); shotMode = true; if let r = raidS { r.raiders[0].delay = 0; r.raiders[0].x = -0.02; r.raiders[0].state = 1; r.raiders[1].delay = 0; r.raiders[1].x = 1.08; layoutRaid(0) }; return }
    switch what { case "plan": g.s.flags["lj_0"] = 2; go(.plan); case "map": let kp = g.places.filter { g.known($0.id) }; if kp.count > 2 { g.s.flags["burnt_" + kp[1].id] = 1; g.s.flags["raiders_" + kp[2].id] = 1 }; go(.map); case "dawn": if g.s.report.count < 3 { g.s.report = [ReportLine(text: "A note at the Country House: \"Shift report. Generator 2 down. Generator 3 down. Everyone gone home. I am going home too. Lights out at 0400.\"", tone: 0), ReportLine(text: "Willow brought back rifle, 2 water, canned food", tone: 1), ReportLine(text: "Willow was starving and ate", tone: 3), ReportLine(text: "No fire · 1° indoors", tone: 2), ReportLine(text: "They came for the house in the night and were driven off", tone: 1)] }; go(.dawn); case "craft": go(.craft); case "end": g.s.ended = "win"; go(.end); case "event": event = EVENTS[0]; go(.event); case "help": helpBack = .home; go(.help); case "journal": g.s.log = ["Night 1 · The stove burned all night", "Night 2 · Willow brought back 3 canned food, 2 water · Someone tried the doors", "Night 3 · Eli has caught the fever · No fire · 1° indoors", "Night 4 · Eli slept it off · the fever broke on its own", "Night 5 · They came for the house in the night and were driven off"]; go(.journal); default: go(.home) }
  }
  func relayout() { if mode != .title || !shotMode { go(mode) } }

  // ----- drawing helpers
  @discardableResult func text(_ s: String, _ x: CGFloat, _ y: CGFloat, _ sz: CGFloat, _ col: UIColor = INK, align: SKLabelHorizontalAlignmentMode = .center, font: String = FONT, width: CGFloat = 0, to parent: SKNode? = nil) -> SKLabelNode {
    let l = SKLabelNode(fontNamed: font); l.text = s; l.fontSize = sz; l.fontColor = col; l.horizontalAlignmentMode = align; l.verticalAlignmentMode = .center; l.position = CGPoint(x: x, y: y)
    if width > 0 { l.numberOfLines = 0; l.preferredMaxLayoutWidth = width; l.lineBreakMode = .byWordWrapping }
    (parent ?? ui).addChild(l); return l
  }
  @discardableResult func box(_ x: CGFloat, _ y: CGFloat, _ w: CGFloat, _ h: CGFloat, fill: UIColor, stroke: UIColor? = nil, r: CGFloat = 0, to parent: SKNode? = nil) -> SKShapeNode {
    let n = SKShapeNode(rect: CGRect(x: x, y: y, width: w, height: h), cornerRadius: r); n.fillColor = fill; n.strokeColor = stroke ?? .clear; n.lineWidth = stroke == nil ? 0 : 1.5; (parent ?? ui).addChild(n); return n
  }
  func button(_ x: CGFloat, _ y: CGFloat, _ w: CGFloat, _ h: CGFloat, _ title: String, primary: Bool = false, on: Bool = false, icon: String? = nil, size sz: CGFloat = 15, _ act: @escaping () -> Void) {
    if primary && !shotMode && title != "" { let gl = SKSpriteNode(texture: softTex); gl.size = CGSize(width: w + 34, height: h + 30); gl.color = hex("6ac880"); gl.colorBlendFactor = 1; gl.blendMode = .add; gl.alpha = 0.05; gl.position = CGPoint(x: x + w / 2, y: y + h / 2); ui.addChild(gl)   // the one thing to press next breathes, slowly
      gl.run(.repeatForever(.sequence([.fadeAlpha(to: 0.34, duration: 1.1), .fadeAlpha(to: 0.05, duration: 1.3)]))) }
    box(x, y, w, h, fill: on ? hex("3a5a40") : (primary ? hex("2f4a34") : hex("24272b")), stroke: on ? GREEN : LINE, r: 7)
    let col = primary || on ? hex("dff0d8") : INK
    if let ic = icon ?? btnIconFor(title) { let ic2 = primary || on ? "dff0d8" : "c8c0aa"   // a picture beside the words: above them on a narrow button, to their left on a wide one
      if w < 80 { btnIcon(ic, x + w / 2, y + h * 0.64, ic2); text(title, x + w / 2, y + h * 0.24, min(sz, 10), col) }
      else { btnIcon(ic, x + 17, y + h / 2, ic2); text(title, x + w / 2 + 9, y + h / 2, sz, col) } }
    else { text(title, x + w / 2, y + h / 2, sz, col) }
    taps.append((CGRect(x: x - 4, y: y - 4, width: w + 8, height: h + 8), act))
  }
  // A sky from one colour to another, painted once as a smooth picture (no bands), with a little grain so it never steps
  func gradient(_ top: String, _ bottom: String, to parent: SKNode) { let key = "grad|" + top + "|" + bottom
    let t: SKTexture
    if let c = TEXCACHE[key] { t = c } else {
      let fmt = UIGraphicsImageRendererFormat(); fmt.scale = 1; fmt.opaque = true
      let img = UIGraphicsImageRenderer(size: CGSize(width: 64, height: 256), format: fmt).image { ctx in let c = ctx.cgContext
        let cols = [hex(top).cgColor, hex(bottom).cgColor] as CFArray
        if let g = CGGradient(colorsSpace: CGColorSpaceCreateDeviceRGB(), colors: cols, locations: [0, 1]) { c.drawLinearGradient(g, start: CGPoint(x: 0, y: 0), end: CGPoint(x: 0, y: 256), options: []) }
        var d = Dice(top.hashValue & 0xffff); for _ in 0..<900 { c.setFillColor(UIColor(white: d.f() < 0.5 ? 0 : 1, alpha: 0.025).cgColor); c.fill(CGRect(x: d.r(0, 64), y: d.r(0, 256), width: 1, height: 1)) } }
      t = SKTexture(image: img); TEXCACHE[key] = t }
    let n = SKSpriteNode(texture: t); n.anchorPoint = .zero; n.size = CGSize(width: W, height: H); n.position = .zero; parent.addChild(n) }
  // The city behind: a far rank of towers gone pale in the haze, the near roofs black with tanks and aerials on them, a few windows where someone still burns a candle.
  func skyline(_ base: CGFloat, seed: Int, to parent: SKNode) {
    func rect(_ x: CGFloat, _ y: CGFloat, _ w: CGFloat, _ h: CGFloat, _ c: String, _ a: CGFloat) { let n = SKSpriteNode(color: hex(c), size: CGSize(width: w, height: h)); n.anchorPoint = .zero; n.position = CGPoint(x: x, y: y); n.alpha = a; parent.addChild(n) }
    var x: CGFloat = -10; var k = seed + 900
    while x < W + 10 { let bw = 24 + CGFloat(seeded(k)) * 44, bh = H * (0.14 + CGFloat(seeded(k + 300)) * 0.3); rect(x, base, bw, bh, "1c1e26", 0.6); if seeded(k + 40) < 0.3 { rect(x + bw * 0.45, base + bh, 1.5, 16, "1c1e26", 0.6) }; x += bw + 3 + CGFloat(seeded(k + 70)) * 10; k += 1 }
    let hz = SKSpriteNode(texture: softTex); hz.size = CGSize(width: W * 1.8, height: H * 0.34); hz.color = hex("7a7470"); hz.colorBlendFactor = 1; hz.alpha = 0.22; hz.position = CGPoint(x: W / 2, y: base + H * 0.06); parent.addChild(hz)
    x = -6; k = seed
    while x < W { let bw = 14 + CGFloat(seeded(k)) * 30, bh = H * (0.08 + CGFloat(seeded(k + 500)) * 0.26); rect(x, base, bw, bh, "08080a", 1)
      let r = seeded(k + 7); if r < 0.22 { rect(x + bw * 0.3, base + bh + 3, 7, 7, "08080a", 1); rect(x + bw * 0.3 + 1, base + bh, 1, 3, "08080a", 1); rect(x + bw * 0.3 + 5, base + bh, 1, 3, "08080a", 1) } else if r < 0.42 { rect(x + bw * 0.7, base + bh, 1, 12, "08080a", 1); rect(x + bw * 0.7 - 3, base + bh + 8, 7, 1, "08080a", 1) } else if r < 0.55 { rect(x + 2, base + bh, bw - 4, 2, "08080a", 1) }
      var wy = base + 6; var j = 0; while wy < base + bh - 6 { var wx = x + 3; while wx < x + bw - 4 { if seeded(k * 131 + j) < 0.035 { rect(wx, wy, 2.4, 3.2, "e8a850", 0.75) }; wx += 6; j += 1 }; wy += 8 }
      x += bw + 2; k += 1 } }
  func panel(_ title: String, _ sub: String = "") -> CGRect {
    box(0, 0, W, H, fill: UIColor(white: 0, alpha: 0.62)); let x = max(safeL, 14) + 6, w = W - x - max(safeR, 14) - 6, y: CGFloat = max(safeB, 8) + 4, h = H - y - 8
    let psh = SKSpriteNode(texture: softTex); psh.size = CGSize(width: w + 40, height: h + 30); psh.color = .black; psh.colorBlendFactor = 1; psh.alpha = 0.7; psh.position = CGPoint(x: x + w / 2 + 4, y: y + h / 2 - 6); ui.addChild(psh)   // the panel stands off what is behind it
    let pb = box(x, y, w, h, fill: PANEL, stroke: LINE, r: 10); pb.fillTexture = surfaceTex("concrete", "1a1c20", ceil(w), ceil(h), 90, edges: 3, ao: 0.35); pb.fillColor = .white   // a worn surface, darker at its edges
    box(x + 10, y + h - 44, w - 20, 1, fill: hex("c8b898", 0.18)); text(title, x + w / 2, y + h - 22, 20, INK, font: FONTB); if sub != "" { text(sub, x + 16, y + h - 22, 12, DIM, align: .left, font: FONTR) }
    return CGRect(x: x, y: y, width: w, height: h - 42)
  }
  func say(_ t: String, _ secs: Double = 3.2) { msg = t; msgT = secs; hudT = 1 }
  func time12(_ h: Double) -> String { let hh = Int(h) % 24, m = Int((h - floor(h)) * 60) / 10 * 10; let h12 = hh % 12 == 0 ? 12 : hh % 12; return "\(h12):" + (m < 10 ? "0\(m)" : "\(m)") + (hh < 12 ? " AM" : " PM") }

  func go(_ m: Mode) {
    FIG_SHADE = m == .scav ? 0.8 : 1   // how much light reaches the people; the house sets its own by the hour
    if m != .title { confirmNew = false }; if m == .pick || m == .areas { msg = ""; msgT = 0 }
    let from = mode; SCREEN_FRESH = from != m && !shotMode
    mode = m; liveFace = nil; ui.removeAllChildren(); light.removeAllChildren(); taps.removeAll(); childNode(withName: "pulse")?.isHidden = true; childNode(withName: "fg")?.removeFromParent(); childNode(withName: "bokeh")?.removeFromParent()
    if [Mode.title, .areas, .pick, .intro, .end, .scav, .walk, .raid].contains(m) { camZ = 1; for n in [world, figs, light] { n.setScale(1); n.position = .zero } }
    switch m {
    case .title: world.removeAllChildren(); figs.removeAllChildren(); drawTitle()
    case .pick: world.removeAllChildren(); figs.removeAllChildren(); drawPick()
    case .areas: world.removeAllChildren(); figs.removeAllChildren(); drawAreas()
    case .intro: world.removeAllChildren(); figs.removeAllChildren(); drawIntro()
    case .home: drawWorld(); drawHud()
    case .craft: drawWorld(); drawHud(); drawCraft()
    case .plan: drawWorld(); drawPlan()
    case .map: drawWorld(); drawMap()
    case .dawn: drawWorld(); drawDawn()
    case .end: world.removeAllChildren(); figs.removeAllChildren(); drawEnd()
    case .scav: drawScav()
    case .raid: drawRaid()
    case .event: drawWorld(); drawEvent()
    case .walk: drawWalk()
    case .wardrobe: drawWorld(); drawHud(); drawWardrobe()
    case .pause: drawWorld(); drawPause()
    case .help: if game != nil { drawWorld() }; drawHelp()
    case .journal: drawWorld(); drawJournal()
    case .person: drawWorld(); drawPerson()
    case .supplies: drawWorld(); drawSupplies()
    }
    ui.removeAction(forKey: "in"); ui.removeAction(forKey: "rise"); ui.alpha = 1; ui.position = .zero   // the night's plan and the morning's report come in, they do not snap on
    if !shotMode && from != m && [Mode.map, .event, .pause, .help, .journal, .person, .supplies].contains(m) { ui.alpha = 0; ui.position = CGPoint(x: 0, y: -10)   // every other panel rises into place, quickly
      ui.run(.fadeIn(withDuration: 0.16), withKey: "in"); let up = SKAction.moveTo(y: 0, duration: 0.2); up.timingMode = .easeOut; ui.run(up, withKey: "rise") }
    if !shotMode && (m == .plan || m == .dawn) && from != m && !(m == .plan && from == .map) { ui.alpha = 0; ui.run(.fadeIn(withDuration: m == .dawn ? 0.8 : 0.55), withKey: "in") }
  }

  // ----- title and the five campaigns
  func drawTitle() {
    gradient("0b0e16", "3a2a26", to: world); moonAt(W * 0.86, H * 0.82, 16, to: world, dim: 0.7, part: true); titleFires(); skyline(H * 0.14, seed: 3, to: world); pen = world; titleHouse(); box(0, 0, W, H * 0.14, fill: hex("060607"), to: world)
    for i in 0..<40 { let d = SKShapeNode(circleOfRadius: 1.2); d.fillColor = hex("c8c2b8", 0.7); d.strokeColor = .clear; let x = CGFloat(seeded(i * 7)) * W; d.position = CGPoint(x: x, y: H + 10); world.addChild(d)
      let dur = 7 + seeded(i) * 8; d.run(.sequence([.wait(forDuration: seeded(i + 90) * dur), .repeatForever(.sequence([.move(to: CGPoint(x: x - 30, y: -10), duration: dur), .move(to: CGPoint(x: x, y: H + 10), duration: 0)]))])) }
    let halo = SKSpriteNode(texture: softTex); halo.size = CGSize(width: W * 0.8, height: H * 0.42); halo.color = .black; halo.colorBlendFactor = 1; halo.alpha = 0.55; halo.position = CGPoint(x: W / 2, y: H * 0.64); world.addChild(halo)   // the dark the title sits in
    let tsh = text("ASHWINTER".map { String($0) }.joined(separator: "\u{2009}"), W / 2 + 2, H * 0.68 - 3, min(64, W / 10), hex("000000", 0.7), font: FONTB, to: world); _ = tsh   // the letters stand off the dark, the fires warm along their bottoms
    let warm = SKSpriteNode(texture: softTex); warm.size = CGSize(width: min(64, W / 10) * 7, height: min(64, W / 10) * 0.7); warm.color = hex("ff8a40"); warm.colorBlendFactor = 1; warm.blendMode = .add; warm.alpha = 0.18; warm.position = CGPoint(x: W / 2, y: H * 0.68 - min(64, W / 10) * 0.3); world.addChild(warm); warm.run(.repeatForever(.sequence([.fadeAlpha(to: 0.1, duration: 1.4), .fadeAlpha(to: 0.2, duration: 1.7)])))
    text("ASHWINTER".map { String($0) }.joined(separator: "\u{2009}"), W / 2, H * 0.68, min(64, W / 10), INK, font: FONTB)
    q(W / 2 - 60, H * 0.68 - min(40, W / 17), 120, 1, "c8b898", 0.55); text("five ways the world ends", W / 2, H * 0.68 - min(58, W / 12.5), 15, DIM, font: FONTR)
    let wonN = CAMPAIGNS.filter { UserDefaults.standard.bool(forKey: "ashwinter_won_" + $0.id) }.count; if wonN > 0 { for (k, c) in CAMPAIGNS.enumerated() { let w0 = UserDefaults.standard.bool(forKey: "ashwinter_won_" + c.id), d = SKShapeNode(circleOfRadius: 3.2); d.fillColor = w0 ? GOLD : hex("33353a"); d.strokeColor = .clear; d.position = CGPoint(x: W / 2 - 28 + CGFloat(k) * 14, y: H * 0.68 - min(78, W / 9.5)); ui.addChild(d) } }   // a gold dot for each ending survived
    let bw: CGFloat = 190, by = H * 0.24
    if let g = Game.load() { button(W / 2 - bw - 8, by, bw, 46, campaign(g.s.camp).name.uppercased() + " · DAY \(g.s.day)", primary: true, size: 13) { self.confirmNew = false; self.game = g; self.sel = g.alive.first ?? 0; self.go(.home) }
      button(W / 2 + 8, by, bw, 46, confirmNew ? "END IT · START OVER" : "NEW GAME", on: confirmNew, size: confirmNew ? 12 : 15) { if self.confirmNew { self.confirmNew = false; self.go(.pick) } else { self.confirmNew = true; self.go(.title) } }   // a new game ends the saved one, so it asks first
      if confirmNew { text("the saved game will be lost · tap again to start over", W / 2 + 8 + bw / 2, by - 12, 10, RED, font: FONTR) }
      text("continue", W / 2 - 8 - bw / 2, by + 56, 10, DIM, font: FONTR) }
    else { button(W / 2 - bw / 2, by, bw, 46, "NEW GAME", primary: true) { self.go(.pick) } }
    for (i, gx) in [W / 2 - bw - 8, W / 2 + 8, W / 2 - bw / 2].enumerated() where (Game.load() != nil) == (i < 2) { let e = box(gx - 1, by - 1, bw + 2, 48, fill: .clear, stroke: hex("c8a860", 0.55), r: 8); e.lineWidth = 1 }   // a thin gold edge on the way in
    if msgT > 0 && msg != "" { let l = text(msg, W / 2, H * 0.44, 15, INK); let bw2 = l.frame.width + 30; let b = box(W / 2 - bw2 / 2, H * 0.44 - 16, bw2, 32, fill: UIColor(white: 0, alpha: 0.8), stroke: hex("c8a860", 0.6), r: 8); b.zPosition = 1; l.zPosition = 2   // how the last run from the title ended
      for n in [b as SKNode, l] { n.run(.sequence([.wait(forDuration: 4.5), .fadeOut(withDuration: 0.6), .removeFromParent()])) }; msg = ""; msgT = 0 }
    button(max(safeL, 12) + 4, 10, 110, 30, Sound.shared.on ? "SOUND ON" : "SOUND OFF", on: Sound.shared.on, size: 12) { Sound.shared.on.toggle(); UserDefaults.standard.set(!Sound.shared.on, forKey: "ashwinter_sound_off"); self.go(.title) }
    button(max(safeL, 12) + 122, 10, 120, 30, "HOW TO PLAY", size: 12) { self.helpBack = .title; self.go(.help) }
    button(W - max(safeR, 12) - 4 - 230, 30, 110, 30, "AREAS", size: 12) { self.reviewTab = 0; self.go(.areas) }
    button(W - max(safeR, 12) - 4 - 350, 30, 110, 30, "DEMO", size: 12) { self.demoStart() }
    button(W - max(safeR, 12) - 4 - 470, 30, 110, 30, "REVIEW", size: 12) { self.reviewTab = 1; self.go(.areas) }

    button(W - max(safeR, 12) - 4 - 110, 30, 110, 30, "STEALTH", size: 12) { self.stealthResult = ""; self.reviewTab = 3; self.go(.areas) }
    text("build " + (Bundle.main.infoDictionary?["CFBundleVersion"] as? String ?? "?"), W - max(safeR, 12) - 6, 14, 10, DIM, align: .right, font: FONTR)
    taps.append((CGRect(x: W - max(safeR, 12) - 90, y: 0, width: 110, height: 34), { self.fpsOn.toggle(); self.fpsLabel.isHidden = !self.fpsOn
      if self.fpsLabel.parent == nil { self.fpsLabel.fontSize = 10; self.fpsLabel.fontColor = hex("b8b2a4"); self.fpsLabel.zPosition = 60; self.fpsLabel.position = CGPoint(x: self.W / 2, y: self.H - 56); self.addChild(self.fpsLabel) } }))
  }
  func drawPick() {
    box(0, 0, W, H, fill: hex("07080b"), to: world)
    let x0 = max(safeL, 12) + 4, tw = W - x0 - max(safeR, 12) - 4, gap: CGFloat = 8, n = CGFloat(CAMPAIGNS.count), cw = (tw - gap * (n - 1)) / n, ch = H - 70, y0: CGFloat = max(safeB, 10) + 4
    text("CHOOSE HOW IT ENDS", W / 2, H - 24, 20, INK, font: FONTB)
    button(x0, H - 40, 70, 30, "Back", size: 13) { self.go(.title) }
    for (i, c) in CAMPAIGNS.enumerated() { let x = x0 + CGFloat(i) * (cw + gap), ah = ch * 0.31, sky = CAMP_SKY[c.id] ?? ("202020", "404040")
      let csh = SKSpriteNode(texture: softTex); csh.size = CGSize(width: cw + 24, height: ch + 20); csh.color = .black; csh.colorBlendFactor = 1; csh.alpha = 0.8; csh.position = CGPoint(x: x + cw / 2 + 3, y: y0 + ch / 2 - 5); world.addChild(csh)   // each card lifts off the dark
      box(x, y0, cw, ch, fill: hex("1b1d21"), stroke: LINE, r: 9); box(x + 8, y0 + ch - 1.5, cw - 16, 1, fill: hex("ffffff", 0.12))
      let art = SKCropNode(); let mask = SKSpriteNode(color: .white, size: CGSize(width: cw - 6, height: ah)); mask.anchorPoint = CGPoint(x: 0, y: 0); art.maskNode = mask; art.position = CGPoint(x: x + 3, y: y0 + ch - ah - 3); ui.addChild(art); pen = art; cardArt(c.id, cw - 6, ah); pen = world
      box(x + 3, y0 + ch - ah - 3, cw - 6, 8, fill: hex("0b0b0e"))
      text("\(i + 1)", x + 14, y0 + ch - 16, 14, .white, font: FONTB)
      var ty = y0 + ch - ah - 22; text(c.name, x + cw / 2, ty, min(17, cw / 8.2), INK, font: FONTB); ty -= 26
      let l = text(c.sub + "\n\n" + c.l1 + "\n" + c.l2, x + cw / 2, ty, 11.5, hex("b9b4a8"), font: FONTR, width: cw - 14); l.verticalAlignmentMode = .top
      for k in 0..<5 { let d = SKShapeNode(circleOfRadius: 3.5); d.fillColor = k <= i ? RED : hex("33353a"); d.strokeColor = .clear; d.position = CGPoint(x: x + cw / 2 - 28 + CGFloat(k) * 14, y: y0 + 48); ui.addChild(d) }
      box(x + 10, y0 + 10, cw - 20, 26, fill: hex("2f4a34"), r: 6); text("PLAY", x + cw / 2 + 8, y0 + 23, 13, hex("cfe8c8"), font: FONTB); btnIcon("play", x + cw / 2 - 18, y0 + 23, "cfe8c8")
      let best = UserDefaults.standard.integer(forKey: "ashwinter_best_" + c.id), won = UserDefaults.standard.bool(forKey: "ashwinter_won_" + c.id)   // how far you have got in this one before
      if won { pen = ui; var pts: [(CGFloat, CGFloat)] = []; for k2 in 0..<10 { let a = CGFloat(k2) * .pi / 5 + .pi / 2, rr0: CGFloat = k2 % 2 == 0 ? 9 : 4; pts.append((x + cw - 18 + cos(a) * rr0, y0 + ch - 18 + sin(a) * rr0)) }; poly(pts, "e0b860"); pen = world }   // a gold star on an ending survived
      if best > 0 { text(won ? "reached the relay · best day \(best)" : "longest: day \(best)", x + cw / 2, y0 + 64, 10, won ? GOLD : DIM, font: FONTR) }
      taps.append((CGRect(x: x, y: y0, width: cw, height: ch), { self.introCamp = c.id; self.introT = 0; self.go(.intro) })) }
  }
  var capLabel: SKLabelNode?, nameLabel: SKLabelNode?, subLabel: SKLabelNode?, introDim: SKShapeNode?
  var introShown = -1
  func drawIntro() {
    introShown = -1; box(0, 0, W, H, fill: .black, to: world); let c = campaign(introCamp)
    box(0, H * 0.07, W, H * 0.15, fill: UIColor(white: 0, alpha: 0.45))
    introDim = box(0, 0, W, H, fill: UIColor(white: 0, alpha: 0.55)); introDim?.alpha = 0
    capLabel = text("", W / 2, H * 0.145, min(19, W / 40), INK, width: W * 0.86)
    nameLabel = text(c.name, W / 2, H * 0.58, min(56, W / 11), INK, font: FONTB); subLabel = text(c.sub.lowercased(), W / 2, H * 0.58 - 44, 15, DIM, font: FONTR); nameLabel?.alpha = 0; subLabel?.alpha = 0
    box(0, H - H * 0.07, W, H * 0.07, fill: .black); box(0, 0, W, H * 0.07, fill: .black); text("tap to skip", W - max(safeR, 12) - 8, 14, 11, UIColor(white: 1, alpha: 0.4), align: .right, font: FONTR)
    taps.append((CGRect(x: 0, y: 0, width: W, height: H), { self.begin(self.introCamp) }))
  }
  func begin(_ camp: String) { Game.clear(); let g = Game.fresh(camp); game = g; sel = 0; fast = false; note = campaign(camp).brief; if camp == "storm" && !shotMode { startWalk() } else { go(.home) } }

  // ----- the house
  func skyColors() -> (String, String) { guard let g = game else { return ("101418", "202830") }; let h = g.s.hour, day = h > 7 && h < 18
    switch g.s.camp { case "heat": return day ? ("f0c070", "d07a3c") : ("5a3020", "8a4428"); case "impact": return g.impPhase == 1 ? ("3a1410", "a8401c") : (g.impPhase == 2 ? ("3a3028", "6a5440") : ("0a0a0e", "1a1a20")); case "outbreak": return day ? ("5a6a5c", "8a9684") : ("121a16", "22302a"); case "storm": return day ? ("5a7a9a", "9ab0c0") : ("070b1c", "14263a"); default: return day ? ("4a4844", "7a726a") : ("14100f", "2a1e1a") } }
  func drawWorld() {
    world.removeAllChildren(); figs.removeAllChildren(); light.removeAllChildren(); guard let g = game else { return }
    applyPlacements(g)
    let sky = skyColors(); gradient(sky.0, sky.1, to: world); homeSky(g); skyline(fy(1), seed: 21, to: world)
    box(0, 0, W, fy(1), fill: hex("15120f"), to: world)
    if g.s.camp == "ash" || g.impPhase == 3 { box(0, fy(1) - 3, W, 5, fill: hex("c8ccd2", 0.7), to: world) }
    weather(to: world)
    pen = world; houseShell(g); for f in 0..<3 { room(f, g) }
    for sp in SPOTS { let x = hx + hw * sp.x, y = fy(sp.floor) + 5
      let built = !["stove", "bed", "radio"].contains(sp.kind) || g.s.built.contains(sp.kind)
      if built && !["door", "win1", "win2", "win3", "hatch", "stairs"].contains(sp.id) && sp.kind != "dig" { soft(x, y + 1, sp.w * 1.35, 9, .black, 0.6) }   // where it stands on the floor, a shadow
      furnish(sp, x, y, built, g)
      if sp.kind.hasPrefix("board") { let b = Int(String(sp.kind.last!)) ?? 0, lv = g.board(b); let lift: CGFloat = sp.id == "door" ? 0 : 14; for k in 0..<lv { plank(x + (sp.id == "door" ? 8 : 0), y + 15 + CGFloat(k) * 17 + lift, sp.w + 16, k) } }
      if sp.kind == "search" && !(g.s.house[sp.id] ?? []).isEmpty { let d = SKNode(); d.position = CGPoint(x: x, y: y + sp.h + 22); world.addChild(d); let hl = SKSpriteNode(texture: glowTex); hl.size = CGSize(width: 26, height: 26); hl.color = GOLD; hl.colorBlendFactor = 0.8; hl.blendMode = .add; hl.alpha = 0.45; d.addChild(hl); let pp = SKSpriteNode(texture: pipTex()); pp.size = CGSize(width: 10, height: 10); d.addChild(pp); d.run(.repeatForever(.sequence([.fadeAlpha(to: 0.35, duration: 0.8), .fadeAlpha(to: 1, duration: 0.8)]))) }
      let up: CGFloat = sp.kind.hasPrefix("board") && sp.id != "door" ? 30 : 8
      let lb = text(sp.name, x, y + sp.h + up, 9, hex("c4beb0", built ? 0.5 : 0.32), font: FONTR, to: world); lb.name = "lbl_" + sp.id; lb.isHidden = built   // quiet labels: the room reads as a room
      let tw = sp.kind == "search" ? max(44, drawnW(sp) + 12) : max(52, sp.w + 16)   // a thing in the house answers to a tap on its own picture
      taps.append((CGRect(x: x - tw / 2, y: fy(sp.floor), width: tw, height: fh - 6), { self.useSpot(sp) })) }
    houseFront(g)
    if g.s.built.contains("collector") { box(hx + hw + 8, fy(1), 16, 22, fill: hex("4a5a66"), stroke: hex("1a1a1a"), to: world) }
    pen = light; lighting(g); pen = world
    if g.s.flags["dog"] == 1, let st = SPOTS.first(where: { $0.id == "stove" }) {   // the dog, lying by the stove, its tail going now and then; on its feet and facing the door in a raid
      let dn = dogNode(5); dn.name = "dog"; dn.setScale(0.9); dn.position = CGPoint(x: hx + hw * (mode == .raid ? 0.12 : st.x - 0.06), y: fy(1) + 5); if mode != .raid { dn.yScale = 0.62 } else { dn.xScale = -0.9 }; figs.addChild(dn)
      if mode != .raid { let bowl = SKShapeNode(ellipseOf: CGSize(width: 12, height: 4)); bowl.fillColor = hex("6a3a2a"); bowl.strokeColor = hex("2a1a12"); bowl.lineWidth = 0.6; bowl.position = CGPoint(x: hx + hw * (st.x - 0.12), y: fy(1) + 7); figs.addChild(bowl); let rim = SKShapeNode(ellipseOf: CGSize(width: 9, height: 1.6)); rim.fillColor = hex("1a1410"); rim.strokeColor = .clear; rim.position = CGPoint(x: 0, y: 1.2); bowl.addChild(rim) }   // its bowl, a little way off
      if let tail = dn.childNode(withName: "//tail") { tail.run(.repeatForever(.sequence([.wait(forDuration: 3, withRange: 4), .rotate(byAngle: 0.5, duration: 0.15), .rotate(byAngle: -0.5, duration: 0.15), .rotate(byAngle: 0.5, duration: 0.15), .rotate(byAngle: -0.5, duration: 0.15)]))) } }
    for i in g.s.survivors.indices where g.s.survivors[i].alive && !(mode == .raid && g.s.survivors[i].job == "scav" && g.s.survivors[i].dest != "") { figs.addChild(figure(i)) }   // whoever is out now is not in the house when the raid comes
    placeFigures(0)
  }
  func countNodes(_ n: SKNode) -> Int { var c = 1; for k in n.children { c += countNodes(k) }; return c }
  // What the body drawing knows how to show: every vest as a vest, a hard hat or riot helmet as a helmet, a fur hat as a hat, any good boots as boots
  func gearLook(_ gr: [String]) -> [String] { var out: [String] = []
    for id in gr { switch id { case "padded", "stab", "vest", "plate": out.append("vest"); case "hardhat", "helmet": out.append("helmet"); case "ushanka", "woolhat": out.append("woolhat"); case "work", "boots", "winter", "combat": out.append("boots"); default: out.append(id) } }
    return out }
  func figure(_ i: Int) -> SKNode { guard let g = game else { return SKNode() }; let v = g.s.survivors[i], n = SKNode(); n.name = "f\(i)"
    let ring = SKShapeNode(ellipseOf: CGSize(width: 30, height: 9)); ring.name = "ring"; ring.strokeColor = GOLD; ring.fillColor = .clear; ring.lineWidth = 1.5; ring.position = CGPoint(x: 0, y: 1); n.addChild(ring); let rgl = SKSpriteNode(texture: softTex); rgl.size = CGSize(width: 44, height: 12); rgl.color = GOLD; rgl.colorBlendFactor = 1; rgl.blendMode = .add; rgl.alpha = 0.3; ring.addChild(rgl)   // a soft glow of light on the floor inside the ring
    let gr = v.gear ?? []; var coat = hex(v.coat); if let c = gr.compactMap({ gearDef($0) }).first(where: { $0.slot == "coat" }) { coat = hex(c.col) }   // the coat they wear is the coat you see
    buildBody(n, coat, hex(SKINS[i % 6]), hex(HAIRS[i % 6]), i, gear: gearLook(gr), hero: heroLookFor(v.name, gr), heroGear: gr)
    let nm = SKLabelNode(fontNamed: FONT); nm.name = "name"; nm.fontSize = 10; nm.fontColor = INK; nm.position = CGPoint(x: 0, y: 66); nm.text = ""; n.addChild(nm)
    let bar = SKShapeNode(rect: CGRect(x: -14, y: 78, width: 28, height: 3)); bar.name = "bar"; bar.fillColor = GOLD; bar.strokeColor = .clear; bar.isHidden = true; n.addChild(bar)
    return n }
  func placeFigures(_ t: Double) { guard let g = game else { return }
    rubbleTick(g)
    for sp in SPOTS where sp.kind != "dig" && !(!["stove", "bed", "radio"].contains(sp.kind) || g.s.built.contains(sp.kind)) { world.childNode(withName: "lbl_" + sp.id)?.isHidden = g.alive.contains { g.s.survivors[$0].floor == sp.floor && abs(CGFloat(g.s.survivors[$0].x) - sp.x) < 0.08 } }   // someone standing at a thing hides its label; their own name says what they are doing
    for i in g.s.survivors.indices where g.s.survivors[i].alive { guard let n = figs.childNode(withName: "f\(i)") else { continue }; let v = g.s.survivors[i]
      n.position = CGPoint(x: hx + hw * CGFloat(v.x), y: fy(v.floor) + 5); let moving = abs(v.x - v.tx) > 0.004 || v.floor != v.tfloor, ease = CGFloat(fx.ease[i] ?? 1), sw = moving ? CGFloat(sin(fx.phase[i] ?? t * 11)) * (0.25 + 0.25 * ease) * (v.health < 35 ? 0.7 : 1) * (fx.run[i] == true ? 1.3 : 1) : 0
      if v.st == nil && !moving { var k = 0; for j in g.s.survivors.indices where j < i && g.s.survivors[j].alive && g.s.survivors[j].floor == v.floor && g.s.survivors[j].st == nil && abs(g.s.survivors[j].x - v.x) < 0.03 { k += 1 }
        if k > 0 { let off = CGFloat((k + 1) / 2) * 24 * (k % 2 == 1 ? 1 : -1); let cur = fx.nudge[i] ?? 0; fx.nudge[i] = cur + (off - cur) * 0.15; n.position.x += fx.nudge[i] ?? 0 } else { fx.nudge[i] = 0 } } else { fx.nudge[i] = 0 }   // two in one place stand side by side, not inside each other
      let kind = SPOTS.first(where: { $0.id == v.spot })?.kind ?? "", carry = moving ? (kind == "stove" ? "wood" : (kind.hasPrefix("board") ? "plank" : "")) : ""   // on the way to feed the stove or board a window, it shows in their arms
      if let fg = figOf(n) { fg.carry = carry }   // the live figure carries it in its own arms
      else if (n.childNode(withName: "carry")?.userData?["k"] as? String ?? "") != carry { n.childNode(withName: "carry")?.removeFromParent()
        if carry != "" { let c = SKNode(); c.name = "carry"; c.userData = ["k": carry]; c.zPosition = 35; c.position = CGPoint(x: 6, y: 34); (n.childNode(withName: "rig") ?? n).addChild(c)
          if carry == "wood" { for k in 0..<3 { let lg = SKShapeNode(rectOf: CGSize(width: 14, height: 4), cornerRadius: 2); lg.fillColor = hex(["6a4a2e", "7a5838", "5e4228"][k]); lg.strokeColor = hex("2a1c10"); lg.lineWidth = 0.6; lg.position = CGPoint(x: 0, y: CGFloat(k) * 3.6); c.addChild(lg) } }
          else { let pl = SKSpriteNode(color: hex("8a6a44"), size: CGSize(width: 30, height: 4)); pl.zRotation = 0.5; c.addChild(pl); let pl2 = SKSpriteNode(color: hex("7a5a38"), size: CGSize(width: 28, height: 4)); pl2.zRotation = 0.45; pl2.position = CGPoint(x: 1, y: 4); c.addChild(pl2) } } }
      if let sp = stairPos(v) { n.position = sp.0; stairPose(n, sp.1, sp.2, (v.sdir ?? 1) > 0, run: hw * CGFloat(sp.1.top - sp.1.bot), rise: fh) }
      else { let rg = n.childNode(withName: "rig") ?? n; rg.zRotation = moving ? -(fx.run[i] == true ? 0.12 : 0.045) * ease * (rg.xScale < 0 ? -1 : 1) : 0; let upw = v.tfloor > v.floor, lk = g.link(v.floor, up: upw), goingTo = v.floor != v.tfloor ? (upw ? lk.bot : lk.top) : v.tx
        stride(n, sw, 0); turn(n, goingTo > v.x + 0.004 ? 1 : (goingTo < v.x - 0.004 ? -1 : 0))
        if !moving && v.busy > 0, let ws = SPOTS.first(where: { "!" + $0.id == v.spot }), abs(Double(ws.x) - v.x) > 0.004 { turn(n, Double(ws.x) > v.x ? 1 : -1) } }   // at work: turned to the thing, whichever way they came
      if carry != "" && v.st == nil { limb(n, "armR")?.zRotation = 0.9; limb(n, "foreR")?.zRotation = 1.2; limb(n, "armL")?.zRotation = 0.8; limb(n, "foreL")?.zRotation = 1.3 }   // arms full
      if moving && v.st == nil && v.health < 50 { let ph = fx.phase[i] ?? 0, rg = n.childNode(withName: "rig") ?? n   // a limp: the bad leg swings short, the body drops onto the good one
        limb(n, "legL")?.zRotation = (limb(n, "legL")?.zRotation ?? 0) * 0.45; limb(n, "shinL")?.zRotation = -0.1
        rg.position.y -= CGFloat(max(0, sin(ph))) * 2.2; rg.zRotation += CGFloat(max(0, sin(ph))) * 0.05 * (rg.xScale < 0 ? -1 : 1)
        if v.health < 30 && sin(ph * 0.21 + Double(i)) > 0.985 { rg.zRotation -= 0.22 * (rg.xScale < 0 ? -1 : 1); rg.position.y -= 3 } }   // and now and then a stumble
      if v.busy > 0 && v.doing == "Resting" && v.spot == "bed" && !moving && v.st == nil, let bsp = SPOTS.first(where: { $0.id == "bed" }) {   // resting: lying on the bed under the quilt, head on the pillow
        n.position = CGPoint(x: hx + hw * bsp.x + 22, y: fy(bsp.floor) + 5 + 15); let rg = n.childNode(withName: "rig") ?? n; rg.zRotation = .pi / 2; rg.position.y = 0; stride(n, 0, 0); if heroOf(n) != nil { rg.zRotation = 0; rg.xScale = -1; heroSet(n, "sleep"); n.position.y -= 4 } }
      n.childNode(withName: "ring")?.isHidden = i != sel || mode != .home
      n.childNode(withName: "bar")?.isHidden = true
      if v.busy > 0 { if workTotal[i] == nil || (workTotal[i] ?? 0) < v.busy { workTotal[i] = v.busy }; var p = 1 - v.busy / max(0.001, workTotal[i] ?? v.busy)   // the ring over their head fills as the job gets done
        if v.doing == "Digging" { let left = Double(g.rubbleLeft(String(v.spot.dropFirst()))); p = 1 - (left - p) / Double(RUBBLE_STAGES) }                          // for a heap: how much of the whole heap is gone
        progRing(n, CGPoint(x: 0, y: 88), CGFloat(p)) } else { progRing(n, .zero, nil); workTotal[i] = nil }
      figOf(n)?.limp = v.health < 50 ? Float((50 - v.health) / 40) : 0; figOf(n)?.bandage = v.health < 30 ? 2 : (v.health < 55 ? 1 : 0)   // hurt: a limp and bandages
      figOf(n)?.droop = Float(max(0, (45 - v.fatigue) / 45) * 0.7 + (v.morale < 30 ? 0.35 : 0) + (v.health < 35 ? 0.25 : 0))   // worn out, low or hurt, and it shows in how they stand
      figOf(n)?.seat = 0
      if v.busy > 0 && v.doing == "Resting" && v.spot == "!sofa" && !moving && v.st == nil, let ssp = SPOTS.first(where: { $0.id == "sofa" }) {   // resting on the sofa: sat on its cushion, not stood beside it
        let side: CGFloat = n.position.x >= hx + hw * ssp.x ? 1 : -1; n.position.x = hx + hw * ssp.x + side * 6; turn(n, side) }
      if v.busy > 0 && !moving && v.st == nil && !(v.doing == "Resting" && v.spot != "!sofa") { workPose(n, v.doing, t, i) } else if limb(n, "foreR")?.childNode(withName: "tool") != nil { workTool(n, "") }
      if v.busy <= 0 && !moving && v.st == nil && heroOf(n) != nil && v.spot == "" {   // standing about: hands out to a lit stove if near it; arms wrapped round in a cold house; otherwise just stood
        let stv = SPOTS.first(where: { $0.id == "stove" }), lit = g.s.built.contains("stove") && g.s.fire > 0, nearStove = stv.map { lit && g.indoorTemp(g.s.hour) < 16 && $0.floor == v.floor && abs(Double($0.x) - v.x) < 0.09 } ?? false
        let beat = clock + Double(i) * 5.3, bout = { (len: Double, every: Double) -> Bool in beat.truncatingRemainder(dividingBy: every) < len }   // hands come up now and then for a few seconds, each person on their own beat; arms hang the rest of the time
        if v.sick && !nearStove { heroSet(n, bout(5, 11) ? "cold" : "idle") } else if nearStove { let w = bout(6, 13); heroSet(n, w ? "warm" : "idle"); if w, let sx = stv?.x { turn(n, Double(sx) > v.x ? 1 : -1) } } else if g.s.camp != "heat" && g.indoorTemp(g.s.hour) < 4 { heroSet(n, bout(4, 15) ? "cold" : "idle") } else if g.indoorTemp(g.s.hour) > 33 || v.morale < 15 { heroSet(n, "idle"); (n.childNode(withName: "rig") ?? n).position.y = 0 } }   // too hot, or low: they stand, worn down (the droop shows it), and do not drop to the floor
      if let l = n.childNode(withName: "name") as? SKLabelNode { l.text = v.busy > 0 ? (v.doing == "Searching" ? (OPEN_ACT[String(v.spot.dropFirst())]?.doing ?? v.doing) : (["Breaking": "Breaking it up", "Listening": "At the radio"][v.doing] ?? v.doing)) : ""; l.alpha = i == sel || v.busy > 0 ? 1 : 0.5; l.position.y = 66 + ((fx.nudge[i] ?? 0) > 1 ? 11 : 0) } } }   // no names over heads: only what someone is doing
  func useSpot(_ sp: Spot) { guard mode == .home, let g = game, g.s.survivors.indices.contains(sel), g.s.survivors[sel].alive else { return }
    if g.s.survivors[sel].busy > 0 { if g.s.survivors[sel].spot != "!" + sp.id { stopWork(sel) }; return }   // busy: a tap anywhere else only stops them; it does not send them to whatever was under the finger
    if sp.floor == 2 && g.s.flags["stairsOut"] == 1 && g.s.survivors[sel].floor < 2 { say("The stairs are out · mend them first (3 wood, 1 scrap)"); return }
    if sp.kind == "stove" && !g.s.built.contains("stove") { say("No stove yet · build one at the workbench"); return }
    if g.rubbleBefore(sp, from: g.s.survivors[sel]) != nil { say("Rubble in the way · dig it out first" + (g.has("shovel") ? "" : " (a shovel makes it quick)")); return }
    let v = g.s.survivors[sel], tx = sp.kind == "search" ? standX(sp) : Double(min(0.96, max(0.04, sp.x + (sp.x < 0.5 ? 0.035 : -0.035)))), there = v.floor == sp.floor && abs(v.x - tx) < 0.006 && v.st == nil
    g.s.survivors[sel].tx = tx; g.s.survivors[sel].tfloor = sp.floor
    if armed[sel] == sp.id || there { armed[sel] = nil; g.s.survivors[sel].spot = sp.id }   // the second tap, or already standing at it: use it
    else { armed[sel] = sp.id; armedAt = lastTap; armedT = clock; g.s.survivors[sel].spot = ""   // the first tap only walks them over
      }   // the first tap only walks them over; the thing itself lights up with a mark over it (armTick) until a second tap uses it
  }
  // Leaving a job part done. What it had taken is given back; a thing being made at the bench is not left half made.
  @discardableResult func stopWork(_ i: Int) -> Bool { guard let g = game, g.s.survivors.indices.contains(i) else { return false }; let v = g.s.survivors[i]; if v.busy <= 0 { return true }
    if v.spot.hasPrefix("!make:") || v.doing == "Building" { say(v.name + " is in the middle of making something"); return false }
    if v.doing == "Boarding" { g.add("wood", 2) } else if v.doing == "Mending" { g.add("wood", 3); g.add("scrap", 1) }
    g.s.survivors[i].busy = 0; g.s.survivors[i].doing = ""; g.s.survivors[i].spot = ""; workTotal[i] = nil; say(v.name + " stops"); hudT = 1; return true }
  func arrive(_ i: Int) { guard let g = game else { return }; let id = g.s.survivors[i].spot; g.s.survivors[i].spot = ""; guard let sp = SPOTS.first(where: { $0.id == id }) else { return }; let nm = g.s.survivors[i].name
    func work(_ h: Double, _ d: String) { let v0 = g.s.survivors[i]; g.s.survivors[i].busy = h * (v0.trait == "handy" ? 0.8 : 1) * (v0.fatigue < 25 ? 1.3 : 1) * (v0.hunger < 20 ? 1.2 : 1); g.s.survivors[i].doing = d; g.s.survivors[i].spot = "!" + id; workTotal[i] = g.s.survivors[i].busy }
    switch sp.kind {
    case "search": if (g.s.house[id] ?? []).isEmpty { if id == "wardrobe" { sel = i; go(.wardrobe) } else if id == "sofa" { work(1.5, "Resting") } else if g.s.flags["broken_" + id] == 1 || (WOOD_IN[id] ?? 2) == 0 { say("Nothing left there") } else { work(1.5, "Breaking"); say(nm + " starts breaking it up for firewood") } } else { work(OPEN_ACT[id]?.hours ?? 1, "Searching") }   // empty, it is still wood
    case "dig": if g.rubbleLeft(id) == 0 { say("Cleared") } else { work(g.digHours(), "Digging"); say(g.has("shovel") ? nm + " sets to it with the shovel" : nm + " starts on it by hand · slow going without a shovel") }
    case "bench": sel = i; go(.craft)
    case "stove": if !g.s.built.contains("stove") { say("No stove yet · build one at the workbench") } else if g.has("canned") && g.has("water") || g.has("raw") && (g.s.fire > 0 || (g.s.inv["wood"] ?? 0) >= 1) { work(1, "Cooking") } else if (g.s.inv["wood"] ?? 0) >= 2 { g.add("wood", -2); g.s.fire = min(18, g.s.fire + 6 + (g.s.flags["need_flue"] == 2 ? 2 : 0)); say("Fire fed · 2 wood"); drawWorldKeepTaps() } else if g.has("fuel") { g.add("fuel", -1); g.s.fire = min(18, g.s.fire + 6); say("Fire fed · 1 fuel"); drawWorldKeepTaps() } else { say("Nothing to cook, nothing to burn") }
    case "stairfix": if g.s.flags["stairsOut"] != 1 { say("The stairs hold now") } else if (g.s.inv["wood"] ?? 0) >= 3 && g.has("scrap") { g.add("wood", -3); g.add("scrap", -1); work(1.5, "Mending") } else { say("Mending the stairs takes 3 wood and 1 scrap") }
    case "bed": work(2, "Resting")
    case "radio": if !g.s.built.contains("radio") { say("No radio yet · build one at the workbench") } else if g.s.flags["radio\(g.s.day)"] != nil { say("Only static now · try tomorrow") } else if g.s.signal >= SIGNAL_MAX { say("The relay station is on the map") } else { work(1, "Listening") }
    default: let b = Int(String(sp.kind.last!)) ?? 0; if g.board(b) >= 3 { say("Boarded as far as it will go") } else if (g.s.inv["wood"] ?? 0) < 2 { say("Boards need 2 wood") } else { g.add("wood", -2); work(g.s.flags["need_saw"] == 2 ? 1.0 : 1.5, "Boarding") }
    }
    _ = nm }
  func finish(_ i: Int) { guard let g = game else { return }; let id = String(g.s.survivors[i].spot.dropFirst()); g.s.survivors[i].spot = ""; g.s.survivors[i].doing = ""; let nm = g.s.survivors[i].name
    if id.hasPrefix("make:") { let rid = String(id.dropFirst(5)); if let r = RECIPES.first(where: { $0.id == rid }) { if r.build { g.s.built.append(r.id); if ["stove", "radio", "bed"].contains(r.id) { titleCard(["stove": "THE STOVE IS IN", "radio": "THE RADIO WORKS", "bed": "A REAL BED"][r.id] ?? "", ["stove": "a fire you can keep, if you keep it fed", "radio": "listen once a day, for whoever is out there", "bed": "everyone sleeps better for it, and a fever passes sooner"][r.id] ?? "", hex("e0c890")) } } else { g.add(r.id) }; say(nm + " made: " + r.name.lowercased()); if r.build { BUILT_FX = r.id } }; drawWorldKeepTaps(); builtFx(); return }
    guard let sp = SPOTS.first(where: { $0.id == id }) else { return }
    switch sp.kind {
    case "stairfix": g.s.flags["stairsOut"] = nil; Sound.shared.found(); say("Stairs mended · the top floor is open"); titleCard("THE STAIRS HOLD", "the top floor is yours again", hex("e0c890")); for k in g.alive { g.s.survivors[k].morale = clamp(g.s.survivors[k].morale + 5, 0, 100) }
    case "search" where id == "sofa" && (g.s.house[id] ?? []).isEmpty: g.s.survivors[i].fatigue = clamp(g.s.survivors[i].fatigue + 22, 0, 100); say(nm + " rested on the sofa")
    case "search" where g.s.flags["broken_" + id] != 1 && (g.s.house[id] ?? []).isEmpty:
      let wd = (WOOD_IN[id] ?? 2) + (g.s.flags["need_saw"] == 2 ? 1 : 0); g.s.flags["broken_" + id] = 1; g.s.flags["noisy"] = g.s.day; g.add("wood", wd); Sound.shared.found(); say(nm + " broke up the " + sp.name.lowercased() + " · \(wd) wood")
    case "search": let got = g.s.house[id] ?? []; g.s.house[id] = nil; for k in got { g.add(k) }; Sound.shared.found(); say("Found: " + got.map { (ITEM_NAMES[$0] ?? $0).lowercased() }.joined(separator: ", "))
    case "stove": if g.has("canned") && g.has("water") { g.add("canned", -1); g.add("water", -1); g.add("meal", g.s.survivors[i].quirk == "cook" ? 3 : 2); say(nm + " cooked a meal") } else if g.has("raw") { g.add("raw", -1); if g.s.fire <= 0 { g.add("wood", -1) }; g.add("meal", g.s.survivors[i].quirk == "cook" ? 2 : 1); say(nm + " cooked what there was · it is hot, at least") } else { say("Nothing left to cook") }
    case "bed": g.s.survivors[i].fatigue = clamp(g.s.survivors[i].fatigue + (g.s.built.contains("bed") ? 34 : 18), 0, 100); say(nm + " rested" + (g.s.built.contains("bed") ? "" : " on the floor"))
    case "radio": g.s.flags["radio\(g.s.day)"] = 1; if rnd() > 0.6 && g.s.flags["need_batteries"] != 2 { say(nm + " listened a long while · only static tonight"); break }; g.s.signal = min(SIGNAL_MAX, g.s.signal + (g.s.flags["need_batteries"] == 2 ? 2 : 1)); for k in g.alive { g.s.survivors[k].morale = clamp(g.s.survivors[k].morale + 4, 0, 100) }; radioCard(g); if g.s.signal >= SIGNAL_MAX && g.s.flags["bearing"] == nil { g.s.flags["bearing"] = 1; titleCard("A BEARING", "The Relay Station is on the map  ·  go at night", GOLD) }
    case "dig": let done = min(RUBBLE_STAGES, (g.s.flags["rub_" + id] ?? 0) + 1); g.s.flags["rub_" + id] = done; g.s.survivors[i].fatigue = clamp(g.s.survivors[i].fatigue - 15.0 / Double(RUBBLE_STAGES), 0, 100)
      if done < RUBBLE_STAGES { if done * 3 % RUBBLE_STAGES == 0 { say(nm + ": rubble " + (done * 3 / RUBBLE_STAGES == 1 ? "a third" : "two thirds") + " cleared · still digging") }; workTotal[i] = g.digHours() * (g.s.survivors[i].trait == "handy" ? 0.8 : 1); g.s.survivors[i].busy = g.digHours() * (g.s.survivors[i].trait == "handy" ? 0.8 : 1); g.s.survivors[i].doing = "Digging"; g.s.survivors[i].spot = "!" + id }   // they keep at it until it is gone
      else { Sound.shared.found(); say(nm + " cleared the rubble · the way is open"); drawWorldKeepTaps() }
    default: let b = Int(String(sp.kind.last!)) ?? 0; while g.s.boards.count <= b { g.s.boards.append(0) }; g.s.boards[b] = min(3, g.s.boards[b] + 1); say(sp.name + " boarded")
    }
    drawWorldKeepTaps() }
  // ----- the weather, outside the house. It is kept between redraws so the rain does not start again every time the house is drawn
  func weather(to parent: SKNode) { guard extraOn("weather") else { wxNode.removeFromParent(); return }; guard let g = game else { return }
    let wx = g.s.weather, key = g.s.camp + wx + "\(Int(W))"
    wxNode.removeFromParent(); wxNode.zPosition = 0; parent.addChild(wxNode); if key == wxKey { return }   // behind the house and every panel; only the walk out lifts it
    wxKey = key; wxNode.removeAllChildren(); wxNode.removeAction(forKey: "gust"); wxNode.speed = 1; wxNode.position = .zero
    if wx == "rain" { streaks(46, 0.85)
      for k in 0..<14 { let sx = (k % 2 == 0 ? hx - 20 - CGFloat(seeded(k * 7)) * 200 : hx + hw + 20 + CGFloat(seeded(k * 7)) * 200), sp = SKShapeNode(ellipseOf: CGSize(width: 6, height: 1.6)); sp.strokeColor = hex("c8d8e8", 0.7); sp.lineWidth = 0.6; sp.fillColor = .clear; sp.position = CGPoint(x: sx, y: fy(1) + 2 + CGFloat(seeded(k + 3)) * 5); sp.alpha = 0; wxNode.addChild(sp)   // rain splashing on the pavement either side of the house
        sp.run(.sequence([.wait(forDuration: seeded(k) * 0.8), .repeatForever(.sequence([.group([.fadeAlpha(to: 0.8, duration: 0.05), .scale(to: 0.4, duration: 0)]), .group([.scale(to: 1.6, duration: 0.35), .fadeOut(withDuration: 0.35)]), .wait(forDuration: 0.2 + seeded(k + 9) * 0.5)]))])) } }
    else if wx == "snow" { flakes(54, 8, 24); snowGusts() }
    else if wx == "storm" { flakes(110, 3.2, 150) }
    else if wx == "fog" { for i in 0..<4 { let f = SKSpriteNode(texture: softTex); f.size = CGSize(width: W * 0.9, height: H * 0.36); f.alpha = 0.3
        let fx = W * (0.2 + 0.25 * CGFloat(i)), lift = H * 0.08 * CGFloat(i % 2); f.position = CGPoint(x: fx, y: fy(1) + H * 0.06 + lift); wxNode.addChild(f)
        let dx = W * 0.16, d = 9 + Double(i) * 2; f.run(.repeatForever(.sequence([.moveBy(x: dx, y: 0, duration: d), .moveBy(x: -dx, y: 0, duration: d)]))) } }
    else if wx == "smoke" { box(0, 0, W, H, fill: hex("40302a", 0.28), to: wxNode) }
    else if wx == "haze" { box(0, 0, W, H, fill: hex("f0c070", 0.14), to: wxNode) }
  }
  func streaks(_ n: Int, _ dur: Double) { let ground = fy(1) - 4
    for i in 0..<n { let near = CGFloat(seeded(i + 900)), s = SKShapeNode(rect: CGRect(x: 0, y: 0, width: 0.8 + near * 0.9, height: 10 + near * 12)); s.fillColor = hex("a8c0d8", 0.25 + near * 0.3); s.strokeColor = .clear; s.zRotation = -0.18   // near drops longer, brighter and quicker than far ones
      let x = CGFloat(seeded(i * 11 + 5)) * (W + 60); let d = dur * Double(1.15 - near * 0.45) * (0.85 + seeded(i + 200) * 0.3); s.position = CGPoint(x: x, y: H + 20); wxNode.addChild(s)
      let fall = SKAction.sequence([.move(to: CGPoint(x: x - 60, y: ground), duration: d), .move(to: CGPoint(x: x, y: H + 20), duration: 0)])
      s.run(.sequence([.wait(forDuration: seeded(i + 300) * d), .repeatForever(fall)])) } }
  func flakes(_ n: Int, _ dur: Double, _ drift: CGFloat) { let ground = fy(1) - 2
    for i in 0..<n { let near = seeded(i + 40), s = SKShapeNode(circleOfRadius: 1.1 + CGFloat(near) * 1.1); s.fillColor = hex("dcdad4", 0.45 + CGFloat(near) * 0.4); s.strokeColor = .clear   // the nearer ones bigger, brighter and quicker
      s.run(.repeatForever(.sequence([.moveBy(x: 4, y: 0, duration: 0.9 + seeded(i) * 0.6), .moveBy(x: -4, y: 0, duration: 0.9 + seeded(i) * 0.6)])))   // each one flutters as it comes down
      let x = CGFloat(seeded(i * 13 + 7)) * (W + drift); let d = dur * (1.1 - near * 0.4) * (0.8 + seeded(i + 500) * 0.4); s.position = CGPoint(x: x, y: H + 10); wxNode.addChild(s)
      let fall = SKAction.sequence([.move(to: CGPoint(x: x - drift, y: ground), duration: d), .move(to: CGPoint(x: x, y: H + 10), duration: 0)])
      s.run(.sequence([.wait(forDuration: seeded(i + 600) * d), .repeatForever(fall)])) } }
  func drawWorldKeepTaps() { if mode == .home { go(.home) } }

  func drawCraft() { guard let g = game else { return }; let r = panel("WORKBENCH", g.s.survivors[sel].name), cols = 3, cw = (r.width - 32) / CGFloat(cols), rh: CGFloat = min(46, (r.height - 50) / CGFloat((RECIPES.count + 2) / 3) - 5)
    for (k, rc) in RECIPES.enumerated() { let cx = r.minX + 12 + CGFloat(k % cols) * (cw + 4), cy = r.maxY - 8 - CGFloat(k / cols + 1) * (rh + 5), have = rc.build ? g.s.built.contains(rc.id) : g.has(rc.id), ok = g.can(rc.cost) && !have
      box(cx, cy, cw, rh, fill: hex(ok ? "26302a" : "1e2023"), stroke: ok ? GREEN : LINE, r: 6); pen = ui; itemPic(rc.id, cx + 20, cy + rh / 2); text(rc.name, cx + 40, cy + rh / 2 + 8, 14, have ? DIM : INK, align: .left)
      var cs: [String] = []; for ck in rc.cost.keys.sorted() { cs.append("\(rc.cost[ck] ?? 0) " + ck) }; text(have ? "have it" : cs.joined(separator: " · "), cx + 40, cy + rh / 2 - 9, 11, ok ? GREEN : DIM, align: .left, font: FONTR)
      if !ok { let what = ["stove": "warmth and cooking", "collector": "water from the rain", "bed": "proper sleep", "radio": "the bearing, a night at a time", "trap": "hurts whoever forces the door", "snare": "a rat for the pot now and then", "shovel": "clears a collapsed road", "crowbar": "opens barricades and shutters", "lockpick": "opens locked cupboards", "cutters": "cuts wire and chains", "knife": "a quiet blade", "bat": "something to swing", "backpack": "three more things carried", "ragmask": "keeps out some of the ash", "aerial": "the radio listens on its own some nights"][rc.id] ?? ""
        let short = rc.cost.keys.sorted().filter { (g.s.inv[$0] ?? 0) < (rc.cost[$0] ?? 0) }.map { "\((rc.cost[$0] ?? 0) - (g.s.inv[$0] ?? 0)) more " + $0 }
        taps.append((CGRect(x: cx, y: cy, width: cw, height: rh), { self.say(rc.name + ": " + what + (have ? " · already made" : (short.isEmpty ? "" : " · needs " + short.joined(separator: ", ")))); self.go(.craft) })) }   // a greyed one, tapped, says what it is for and what is missing
      if ok { taps.append((CGRect(x: cx, y: cy, width: cw, height: rh), { g.pay(rc.cost); g.s.survivors[self.sel].busy = rc.hours; g.s.survivors[self.sel].doing = "Building"; g.s.survivors[self.sel].spot = "!make:" + rc.id; self.go(.home) })) } }
    text("to hand: scrap \(g.s.inv["scrap"] ?? 0) · parts \(g.s.inv["parts"] ?? 0) · wood \(g.s.inv["wood"] ?? 0) · water \(g.s.inv["water"] ?? 0)", r.maxX - 16, r.minY + 25, 11, DIM, align: .right, font: FONTR)   // what there is to make things from
    if msgT > 0 && msg != "" { let l = text(msg, r.midX, r.minY + 56, 13, INK, font: FONTR); l.zPosition = 2; let bb = box(r.midX - l.frame.width / 2 - 12, r.minY + 44, l.frame.width + 24, 24, fill: UIColor(white: 0, alpha: 0.85), stroke: hex("c8a860", 0.5), r: 8); bb.zPosition = 1 }
    button(r.midX - 60, r.minY + 8, 120, 34, "Close") { self.go(.home) }
  }
  func drawWardrobe() { guard let g = game else { return }; let v = g.s.survivors[sel], r = panel("WARDROBE", v.name); var y = r.maxY - 14; var any = false; pen = ui
    let pv = figure(sel); pv.childNode(withName: "ring")?.isHidden = true; pv.childNode(withName: "name")?.isHidden = true; pv.childNode(withName: "bar")?.isHidden = true; pv.setScale(2.5); pv.position = CGPoint(x: r.minX + 66, y: r.minY + 62); q(r.minX + 22, r.minY + 56, 88, 6, "000000", 0.35); ui.addChild(pv)
    let list = GEAR.filter { (v.gear ?? []).contains($0.id) || g.has($0.id) }; any = !list.isEmpty; let two = list.count > 7, cw = two ? (r.width - 138) / 2 - 4 : r.width - 138, rh: CGFloat = two ? 32 : 35   // two columns once there is a lot to choose from
    for (n, gd) in list.enumerated() { let on = (v.gear ?? []).contains(gd.id), col = two ? n % 2 : 0, row = two ? n / 2 : n, bx = r.minX + 122 + CGFloat(col) * (cw + 8), by = r.maxY - 14 - CGFloat(row + 1) * rh; y = by
      box(bx, by, cw, rh - 5, fill: hex(on ? "26302a" : "1e2023"), stroke: on ? GREEN : LINE, r: 6); itemPic(gd.id, bx + 18, by + (rh - 5) / 2); text(gd.name, bx + 36, by + (rh - 5) / 2 + (two ? 5 : 0), two ? 12 : 15, INK, align: .left)
      text(gd.slot + " · " + gd.note, two ? bx + 36 : bx + 174, by + (rh - 5) / 2 - (two ? 7 : 0), two ? 9 : 12, DIM, align: .left, font: FONTR)
      button(bx + cw - (two ? 74 : 104), by + 2, two ? 70 : 100, rh - 9, on ? "Take off" : "Wear", primary: !on, size: two ? 11 : 13) { if on { g.takeOff(self.sel, gd.id) } else { g.wear(self.sel, gd.id) }; self.go(.wardrobe) } }
    let wv = g.s.survivors[sel]; text("warmth \(Int(g.warmth(wv) * 100))%  ·  armour \(Int(g.armor(wv) * 100))%" + (g.masked(wv) ? "  ·  masked" : "") + "  ·  out now \(Int(g.outdoorTemp(23).rounded()))°", r.minX + 88, r.minY + 40, 10.5, DIM, font: FONTR)   // what it all adds up to, under the figure
    if any { button(r.maxX - 166, r.minY + 8, 150, 34, "Warmest on", icon: "coat", size: 13) {   // one tap: for every slot, the warmest thing to hand
        var bySlot: [String: Gear] = [:]; for gd in GEAR where (g.s.survivors[self.sel].gear ?? []).contains(gd.id) || g.has(gd.id) { if let cur = bySlot[gd.slot] { if gd.warm > cur.warm || (gd.warm == cur.warm && gd.armor > cur.armor) { bySlot[gd.slot] = gd } } else { bySlot[gd.slot] = gd } }
        let put = bySlot.values.filter { !(g.s.survivors[self.sel].gear ?? []).contains($0.id) }; for gd in put { g.wear(self.sel, gd.id) }; self.say(put.isEmpty ? "Already in the warmest there is" : "Put on: " + put.map { $0.name.lowercased() }.joined(separator: ", ")); self.go(.wardrobe) } }
    if msgT > 0 && msg != "" { let l = text(msg, r.midX, r.minY + 56, 13, INK, font: FONTR); l.zPosition = 2; let bb = box(r.midX - l.frame.width / 2 - 12, r.minY + 44, l.frame.width + 24, 24, fill: UIColor(white: 0, alpha: 0.85), stroke: hex("c8a860", 0.5), r: 8); bb.zPosition = 1 }   // its own message line, over the panel
    if !any { text("Nothing to wear yet. Good clothes turn up in the places you search: warm coats in ordinary places, a vest or a helmet where it is dangerous.", r.midX + 50, r.midY, 14, DIM, font: FONTR, width: r.width - 240) }
    button(r.midX - 60, r.minY + 8, 120, 34, "Close") { self.go(.home) }
  }
  func drawPause() { guard let g = game else { return }; let r = panel("PAUSED", "day \(g.s.day) · " + campaign(g.s.camp).name.capitalized), bw: CGFloat = 220, x = r.minX + 30; var y = r.maxY - 60
    // the journal: every note found so far, where it was found
    var found: [(String, String)] = []; for p in PLACES where g.s.flags["note_" + p.id] != nil { var k = 0; for u in p.id.unicodeScalars { k = (k * 31 + Int(u.value)) % 9973 }; if k % 5 < 3 { found.append((p.name, NOTES[k % NOTES.count])) } }
    let jx = x + bw + 30, jw = r.maxX - jx - 20; text(found.count > 6 ? "FOUND · the last 6 of \(found.count)" : "FOUND", jx, r.maxY - 30, 12, GOLD, align: .left, font: FONTB)
    if found.isEmpty { text("Nothing yet. People leave notes behind in the places you search.", jx, r.maxY - 56, 12, DIM, align: .left, font: FONTR, width: jw).verticalAlignmentMode = .top }
    var jy = r.maxY - 48; for (pn, t) in found.suffix(6).reversed() { let l = text(t, jx, jy, 11, INK, align: .left, font: FONTR, width: jw); l.verticalAlignmentMode = .top; let h = l.frame.height; text("· the " + pn.lowercased(), jx, jy - h - 2, 9.5, DIM, align: .left, font: FONTR).verticalAlignmentMode = .top; jy -= h + 20; if jy < r.minY + 20 { break } }
    button(x, y, bw, 40, "Resume", primary: true) { self.go(.home) }; y -= 48
    button(x, y, bw, 40, Sound.shared.on ? "Sound: on" : "Sound: off", on: Sound.shared.on) { Sound.shared.on.toggle(); UserDefaults.standard.set(!Sound.shared.on, forKey: "ashwinter_sound_off"); self.go(.pause) }; y -= 48
    button(x, y, bw, 40, "How to play") { self.helpBack = .pause; self.go(.help) }; y -= 48
    button(x, y, bw, 40, "The days so far", icon: "read") { JOURNAL_BACK = .pause; self.go(.journal) }; y -= 48
    button(x, y, bw, 40, "Save and go to the title") { g.save(); self.game = nil; self.go(.title) }
    text("\(g.s.visited.count) places searched  ·  signal \(min(g.s.signal, SIGNAL_MAX)) of \(SIGNAL_MAX)  ·  \(g.s.kills) raiders down" + (g.s.flags["feared"] == 1 ? " (the gangs fear this house)" : "") + "  ·  \(g.s.lost) lost", r.midX, r.minY + 14, 10.5, DIM, font: FONTR)   // the game so far, in one line
    let got = NEEDS.filter { g.s.flags["need_" + $0.id] == 2 }.map { $0.name.lowercased() } + (g.s.flags["dog"] == 1 ? ["a dog"] : []); if !got.isEmpty { text("Found for the house: " + got.joined(separator: " · "), x + bw / 2, r.minY + 26, 10, GOLD, font: FONTR, width: bw + 40).verticalAlignmentMode = .bottom }   // the needs already met, so the house's gains are in one place
  }
  // The night as it will be, seen from the street: the house dark but for the rooms where someone keeps watch (a figure at the glass),
  // smoke from the chimney if the stove is lit, whoever is going out walking off with a pack, snow on the ground when it is cold.
  func planPicture(_ g: Game, _ fr: CGRect) { let cr = SKCropNode(), m = SKSpriteNode(color: .white, size: fr.size); m.anchorPoint = .zero; cr.maskNode = m; cr.position = fr.origin; ui.addChild(cr); let keep = pen; pen = cr
    let w = fr.width, h = fr.height, gy: CGFloat = 26
    skyFill(w, h, ["18223a", "0e1420", "080c14", "05070c"])
    for i in 0..<24 { q(CGFloat(seeded(i * 7 + g.s.day)) * w, h * (0.45 + 0.55 * CGFloat(seeded(i * 3))), 1, 1, "e8eef8", 0.6) }
    moonAt(w * 0.82, h * 0.84, 7, to: cr, dim: g.s.camp == "ash" ? 0.4 : 1, part: true)
    let rf = SKNode(); rf.position = CGPoint(x: 0, y: gy); rf.setScale(1.5); cr.addChild(rf); pen = rf; bandRoofs(w / 1.5, 11, "07080b", lit: true, far: "0d1220"); pen = cr
    q(0, 0, w, gy, "0c0c0e"); let cold = g.s.camp != "heat" && (g.outdoorTemp(23) < 0 || g.s.weather == "snow"); if cold { q(0, gy - 3, w, 4, "c8d0d8", 0.6) }
    if !shotMode && (g.s.weather == "snow" || g.s.weather == "rain" || (g.s.weather == "storm" && g.s.camp == "ash")) { let rain = g.s.weather == "rain"; for k in 0..<(rain ? 26 : 18) { let f = SKSpriteNode(color: hex(rain ? "a8c0d8" : (g.s.camp == "ash" ? "8a847e" : "eef2f6")), size: CGSize(width: rain ? 0.8 : 1.6, height: rain ? 6 : 1.6)); f.alpha = rain ? 0.5 : 0.85; let x0 = CGFloat(seeded(k * 7 + 3)) * w; f.position = CGPoint(x: x0, y: h + 4); cr.addChild(f)   // what is falling tonight, over the street
      let d = rain ? 0.7 + seeded(k) * 0.4 : 3 + seeded(k) * 2; f.run(.sequence([.wait(forDuration: seeded(k + 9) * d), .repeatForever(.sequence([.move(to: CGPoint(x: x0 - (rain ? 8 : 14), y: gy - 2), duration: d), .move(to: CGPoint(x: x0, y: h + 4), duration: 0)]))])) } }
    let hx0 = w * 0.3, hw0: CGFloat = 78, hh: CGFloat = 86; wall(hx0, gy, hw0, hh, "brick", "2a201a", 7); poly([(hx0 - 8, gy + hh), (hx0 + hw0 / 2, gy + hh + 26), (hx0 + hw0 + 8, gy + hh)], "100e0c"); box3(hx0 + hw0 * 0.68, gy + hh + 6, 10, 24, 4, "1a1614"); box3(hx0 + hw0 * 0.68 - 1.5, gy + hh + 29, 13, 3, 4, "1a1614")
    if g.s.fire > 0 || (g.s.built.contains("stove") && (g.s.inv["wood"] ?? 0) >= 2) { puffs(hx0 + hw0 * 0.68 + 5, gy + hh + 30, 3, 40, to: cr) }
    if cold { tilt(hx0 - 8 + 23.5, gy + hh + 14, 54, 2.6, "c8d0d8", 0.505, 0.75); tilt(hx0 + hw0 + 8 - 23.5, gy + hh + 14, 54, 2.6, "c8d0d8", -0.505, 0.75) }   // snow lying on the roof
    let guards = g.alive.filter { g.s.survivors[$0].job == "guard" }, wins: [(CGFloat, CGFloat)] = [(hx0 + 12, gy + 50), (hx0 + 48, gy + 50), (hx0 + 12, gy + 16), (hx0 + 48, gy + 16)]
    for (j, wn) in wins.enumerated() { let lit = j < guards.count; q(wn.0, wn.1, 18, 22, lit ? "c89048" : (g.s.flags["need_candles"] == 2 ? "3a2814" : "06070a")); q(wn.0 + 8.5, wn.1, 1, 22, "141210"); q(wn.0, wn.1 + 10.5, 18, 1, "141210")
      if lit { dot(wn.0 + 9, wn.1 + 13, 3, "1a1410"); q(wn.0 + 4, wn.1, 10, 9, "1a1410"); let gl = SKSpriteNode(texture: glowTex); gl.size = CGSize(width: 60, height: 60); gl.blendMode = .add; gl.alpha = 0.6; gl.position = CGPoint(x: wn.0 + 9, y: wn.1 + 11); cr.addChild(gl); if wn.1 < gy + 30 { let sp = SKSpriteNode(texture: softTex); sp.size = CGSize(width: 40, height: 8); sp.color = hex("e0a050"); sp.colorBlendFactor = 1; sp.blendMode = .add; sp.alpha = 0.35; sp.position = CGPoint(x: wn.0 + 9, y: gy + 1); cr.addChild(sp) } }   // a lit ground-floor window lays its light on the ground
      else if g.alive.contains(where: { g.s.survivors[$0].job == "sleep" }) && j == 3 { text("z", wn.0 + 22, wn.1 + 24, 9, hex("8a8478"), font: FONTR, to: cr) } }
    for wn in wins { box3(wn.0 - 2, wn.1 - 2.5, 22, 2.5, 3, "3a2e26"); q(wn.0, wn.1 + 19, 18, 3, "000000", 0.4) }   // sills standing out, the head of each window in shade
    if g.raidChance() > 0.36 { let n = g.raidChance() > 0.55 ? 2 : 1; for k in 0..<n { let tx = w * (0.86 + 0.06 * CGFloat(k)), ty = gy + 22; q(tx, gy, 1.6, 22, "3a2a1a"); flame(tx + 0.8, ty, 4, 7, "ff9a30", k, to: cr); let tg = SKSpriteNode(texture: glowTex); tg.size = CGSize(width: 50, height: 50); tg.blendMode = .add; tg.alpha = 0.6; tg.position = CGPoint(x: tx, y: ty + 4); cr.addChild(tg) } }   // torches at the end of the street when gangs are about
    if g.s.flags["dog"] == 1 { let dn = dogNode(3); dn.setScale(0.5); dn.position = CGPoint(x: hx0 + hw0 / 2 + 14, y: gy); cr.addChild(dn) }   // the dog on the step, keeping its own watch
    q(hx0 + hw0 / 2 - 6, gy, 12, 22, "06070a"); box3(hx0 + hw0 / 2 - 9, gy - 2, 18, 2.5, 4, "2a2420")
    if let i = g.alive.first(where: { g.s.survivors[$0].job == "scav" && g.s.survivors[$0].dest != "" }) { let v = g.s.survivors[i], n = person(v.coat, SKINS[i % 6], "", i, pack: true, hero: heroLookFor(v.name, v.gear ?? []), gear: v.gear ?? []); n.setScale(0.55); n.position = CGPoint(x: w * 0.78, y: gy - 6); cr.addChild(n); stride(n, 0.3)
      for f in 0..<5 { q(hx0 + hw0 / 2 + 10 + CGFloat(f) * 12, gy - 3 - CGFloat(f % 2) * 2, 3, 1.4, cold ? "8a96a8" : "2a2a2e", 0.7) } }
    if g.s.weather == "fog" || g.s.weather == "smoke" { for k in 0..<3 { let fg = SKSpriteNode(texture: softTex); fg.size = CGSize(width: w * 0.9, height: 34); fg.color = hex(g.s.weather == "smoke" ? "5a5048" : "9aa4b4"); fg.colorBlendFactor = 1; fg.alpha = 0.26; fg.position = CGPoint(x: w * (0.2 + 0.3 * CGFloat(k)), y: gy + 6 + CGFloat(k % 2) * 16); cr.addChild(fg); if !shotMode { fg.run(.repeatForever(.sequence([.moveBy(x: 18, y: 0, duration: 8 + Double(k) * 2), .moveBy(x: -18, y: 0, duration: 8 + Double(k) * 2)]))) } } }   // fog in the street tonight, round the house's feet
    if g.s.weather == "storm" && g.s.camp != "heat" && !shotMode { let fl = SKSpriteNode(color: hex("c8d8ff"), size: fr.size); fl.anchorPoint = .zero; fl.alpha = 0; fl.blendMode = .add; cr.addChild(fl); fl.run(.repeatForever(.sequence([.wait(forDuration: 7, withRange: 8), .fadeAlpha(to: 0.22, duration: 0.04), .fadeAlpha(to: 0.04, duration: 0.08), .fadeAlpha(to: 0.16, duration: 0.04), .fadeOut(withDuration: 0.4)]))) }   // and the street flashes white with it
    pen = keep }
  func drawEnd() { guard let g = game else { go(.title); return }; let won = g.s.ended == "win", c = campaign(g.s.camp)
    if !g.noSave { let key = "ashwinter_best_" + g.s.camp; if g.s.day > UserDefaults.standard.integer(forKey: key) { UserDefaults.standard.set(g.s.day, forKey: key) }; if won { UserDefaults.standard.set(true, forKey: "ashwinter_won_" + g.s.camp) } }
    gradient(won ? "060912" : "0a0808", won ? "172334" : "241412", to: world); skyline(H * 0.14, seed: 5, to: world); box(0, 0, W, H * 0.14, fill: hex("050506"), to: world)
    if won { pen = world; cityLights(H * 0.14, 5, true) }
    if won { for i in 0..<8 { let n = shadowPerson(i); n.position = CGPoint(x: W * (0.18 + 0.085 * CGFloat(i)), y: H * 0.14); n.setScale(0.8 + CGFloat(seeded(i + 5)) * 0.25); world.addChild(n) }
      if g.s.flags["dog"] == 1 { let dn = dogNode(2); dn.setScale(0.55); dn.position = CGPoint(x: W * 0.215, y: H * 0.14); dn.enumerateChildNodes(withName: ".//*") { node, _ in if let s = node as? SKShapeNode { if s.fillColor != UIColor.clear { s.fillColor = hex("14161a") }; s.strokeColor = .clear } else if let s = node as? SKSpriteNode { s.color = hex("14161a"); s.colorBlendFactor = 1 } }; world.addChild(dn) }   // the dog came too, a shadow among theirs
      // the relay mast on the hill with its red light beating, searchlights sweeping slowly over the people coming in, and the ones still arriving walking up from the left
      let mx = W * 0.9; for k in 0..<6 { let wdt = 3.0 - CGFloat(k) * 0.4; let seg = SKSpriteNode(color: hex("0a0c10"), size: CGSize(width: wdt, height: H * 0.08)); seg.anchorPoint = CGPoint(x: 0.5, y: 0); seg.position = CGPoint(x: mx, y: H * 0.14 + CGFloat(k) * H * 0.08); world.addChild(seg) }
      let red = SKShapeNode(circleOfRadius: 3); red.fillColor = hex("ff3a2a"); red.strokeColor = .clear; red.glowWidth = 4; red.position = CGPoint(x: mx, y: H * 0.62); world.addChild(red); red.run(.repeatForever(.sequence([.fadeAlpha(to: 0.1, duration: 0.6), .fadeAlpha(to: 1, duration: 0.15), .wait(forDuration: 0.6)])))
      for b in 0..<2 { let beam = SKSpriteNode(texture: softTex); beam.size = CGSize(width: 60, height: H * 0.9); beam.color = hex("e8f0ff"); beam.colorBlendFactor = 1; beam.blendMode = .add; beam.alpha = 0.18; beam.anchorPoint = CGPoint(x: 0.5, y: 0); beam.position = CGPoint(x: mx - 20 + CGFloat(b) * 40, y: H * 0.14); beam.zRotation = 0.5 - CGFloat(b); world.addChild(beam)
        beam.run(.repeatForever(.sequence([.rotate(toAngle: 0.9 - CGFloat(b) * 0.3, duration: 7 + Double(b) * 2), .rotate(toAngle: -0.2 - CGFloat(b) * 0.4, duration: 7 + Double(b) * 2)]))) }
      for i in 0..<3 { let n = shadowPerson(i + 9); n.setScale(0.85); n.position = CGPoint(x: -30 - CGFloat(i) * 46, y: H * 0.14); world.addChild(n); stride(n, 0.3); n.run(.sequence([.wait(forDuration: Double(i) * 1.5), .moveTo(x: W * 0.12 - CGFloat(i) * 30, duration: 14)])) } }
    else {   // the house on the row, its door open and knocking in the wind, snow coming in at it, the last candle in the window going out
      pen = world; let hx0 = W * 0.12, gy = H * 0.14; q(hx0, gy, 120, H * 0.3, "0e0c0b"); poly([(hx0 - 10, gy + H * 0.3), (hx0 + 60, gy + H * 0.3 + 34), (hx0 + 130, gy + H * 0.3)], "0e0c0b")
      q(hx0 + 48, gy, 24, 46, "1a1c22"); let door = SKSpriteNode(color: hex("2a2018"), size: CGSize(width: 24, height: 46)); door.anchorPoint = CGPoint(x: 0, y: 0); door.position = CGPoint(x: hx0 + 48, y: gy); world.addChild(door); door.run(.repeatForever(.sequence([.scaleX(to: 0.25, duration: 1.4), .scaleX(to: 0.55, duration: 0.5), .run { Sound.shared.knock() }, .scaleX(to: 0.3, duration: 1.8)])))
      let win = SKSpriteNode(color: hex("e0a050"), size: CGSize(width: 16, height: 18)); win.position = CGPoint(x: hx0 + 24, y: gy + H * 0.2); world.addChild(win); win.run(.sequence([.wait(forDuration: 3), .fadeAlpha(to: 0.6, duration: 0.2), .fadeAlpha(to: 0.9, duration: 0.2), .fadeAlpha(to: 0.3, duration: 0.3), .fadeAlpha(to: 0.7, duration: 0.2), .fadeAlpha(to: 0.05, duration: 0.8)]))
      for (k, _) in g.s.survivors.filter({ $0.gone != true }).prefix(6).enumerated() { let cx = hx0 - 16 - CGFloat(k) * 18; q(cx - 1, gy, 2.4, 18, "14110f"); q(cx - 5.5, gy + 11, 11, 2.4, "14110f"); let m = SKShapeNode(ellipseOf: CGSize(width: 16, height: 5)); m.fillColor = hex("14110f"); m.strokeColor = .clear; m.position = CGPoint(x: cx, y: gy); world.addChild(m) }   // a board cross by the wall for each of them
      for i in 0..<10 { let f = SKSpriteNode(color: hex(g.s.camp == "ash" ? "8a8480" : "e8eef4"), size: CGSize(width: 1.8, height: 1.8)); let y0 = gy + 10 + CGFloat(seeded(i)) * 36; f.position = CGPoint(x: hx0 + 200, y: y0); world.addChild(f)
        f.run(.sequence([.wait(forDuration: seeded(i + 3) * 3), .repeatForever(.sequence([.move(to: CGPoint(x: hx0 + 60, y: gy + 4), duration: 2 + seeded(i) * 1.5), .move(to: CGPoint(x: hx0 + 200, y: y0), duration: 0)]))])) } }
    let veilE = SKSpriteNode(texture: softTex); veilE.color = .black; veilE.colorBlendFactor = 1; veilE.alpha = 0.6; veilE.size = CGSize(width: W * 0.95, height: H * 0.75); veilE.position = CGPoint(x: W / 2, y: H * 0.54); ui.addChild(veilE)   // a soft dark behind the words, so the lit windows do not run through them
    text(won ? "THE LIGHTS STAY ON" : "NO ONE IS LEFT", W / 2, H * 0.74, min(44, W / 14), won ? GOLD : RED, font: FONTB)
    text(won ? c.epi[0] + "\n" + c.epi[1] : (LOST[g.s.camp] ?? "The house on the row stands open."), W / 2, H * 0.56, 15, INK, font: FONTR, width: W * 0.7)
    let best = UserDefaults.standard.integer(forKey: "ashwinter_best_" + g.s.camp)
    text("\(c.name.capitalized) · day \(g.s.day) · \(g.s.visited.count) places · \(g.alive.count) alive · \(g.s.lost) lost" + (!won && best > g.s.day ? " · your longest here: day \(best)" : (!won && best == g.s.day && best > 1 ? " · your longest yet" : "")), W / 2, H * 0.42, 13, DIM, font: FONTR)
    if won { let names = g.alive.map { g.s.survivors[$0].name }, list = names.count <= 1 ? (names.first ?? "") : names.dropLast().joined(separator: ", ") + " and " + (names.last ?? "")   // who made it, by name
      text(list + (names.count == 1 ? " made it." : " made it, together."), W / 2, H * 0.355, 13, GOLD, font: FONTR)
      let after = ["Hank": "Hank had the relay's second generator running inside a week.", "Willow": "Willow carried the post between the camps that spring, on foot.", "Eli": "Eli kept a ward of eleven beds and lost only one.", "Nora": "Nora cooked for forty, from almost nothing, every night.", "Bruno": "Bruno built the bridge back over the river, mostly by hand.", "Tess": "Tess started a school in the relay's canteen. Nine children."]
      for (k, nm) in names.prefix(2).enumerated() { if let a = after[nm] { text(a, W / 2, H * (0.318 - 0.034 * CGFloat(k)), 11, hex("c8c2b4"), font: FONTR) } } }   // what became of them, a line each
    else { let names = g.s.survivors.filter { $0.gone != true }.map { $0.name }, list = names.count <= 1 ? (names.first ?? "") : names.dropLast().joined(separator: ", ") + " and " + (names.last ?? "")   // who is under the boards by the wall
      if !names.isEmpty { text(list + (names.count == 1 ? " is" : " are") + " remembered.", W / 2, H * 0.355, 13, DIM, font: FONTR) } }
    if !(g.s.log ?? []).isEmpty { button(W / 2 + 92, H * 0.1, 150, 40, "The days", icon: "read", size: 13) { JOURNAL_BACK = .end; self.go(.journal) } }   // the whole story, read back
    button(W / 2 - 80, H * 0.1, 160, 40, "TITLE", primary: true) { Game.clear(); self.game = nil; self.go(.title) }
  }

  // ----- touch and time
  // A tap counts when the finger lifts without having moved, so that a pinch or a drag is never also a tap.
  override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) { guard let t = touches.first else { return }; if padIn(t.location(in: self)) { padTouch = t; touchStart = nil; padPress(t.location(in: self)); return }; touchStart = t.location(in: self); touchMoved = false }
  override func touchesMoved(_ touches: Set<UITouch>, with event: UIEvent?) { if let pt = padTouch, touches.contains(pt) { padMove(pt.location(in: self)); return }; guard let t = touches.first, let s = touchStart else { return }; let p = t.location(in: self), p0 = t.previousLocation(in: self)
    if !touchMoved && hypot(p.x - s.x, p.y - s.y) > 14 { touchMoved = true }
    if touchMoved && mode == .home && camZ > 1.02 { camOff.x = min(W, max(-W, camOff.x - (p.x - p0.x) / camZ)); camOff.y = min(H, max(-H, camOff.y - (p.y - p0.y) / camZ)) } }
  override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) { if let pt = padTouch, touches.contains(pt) { padTouch = nil; padLift(); return }; guard let s = touchStart else { return }; touchStart = nil; if !touchMoved { tapAt(s) } }
  override func touchesCancelled(_ touches: Set<UITouch>, with event: UIEvent?) { touchStart = nil; padTouch = nil; padLift() }
  // Two taps close together in time and place: hurry.
  func isDoubleTap(_ p: CGPoint) -> Bool { let d = clock - fx.tapT < 0.4 && hypot(p.x - fx.tapP.x, p.y - fx.tapP.y) < 60; fx.tapT = clock; fx.tapP = p; return d }
  func tapAt(_ p: CGPoint) {
    if nightFalling { return }
    lastTap = p
    if demoI >= 0 { Sound.shared.tap(); demoNext(); return }
    if let rc = childNode(withName: "radiocard") { rc.removeAllActions(); rc.run(.sequence([.fadeOut(withDuration: 0.2), .removeFromParent()])); rc.name = nil; return }   // the radio is put down with a tap
    if mode == .home && p.y > 62 && p.y < H - 46, let g = game {   // a person standing in front of a thing is what gets tapped, not the thing; while moving furniture, the floor
      let w = CGPoint(x: (p.x - world.position.x) / camZ, y: (p.y - world.position.y) / camZ)
      for i in g.alive where i != sel { if let n = figs.childNode(withName: "f\(i)"), abs(n.position.x - w.x) < 14, w.y > n.position.y + 6, w.y < n.position.y + 70 { sel = i; Sound.shared.tap(); hudT = 1; go(.home); return } }
      if placing != "" { homeTapWalk(p); return } }
    for k in taps.indices.reversed() { var at = p
      if mode == .home && k < SPOTS.count { if p.y < 62 || p.y > H - 46 { continue }; at = CGPoint(x: (p.x - world.position.x) / camZ, y: (p.y - world.position.y) / camZ) }   // the things in the house sit under the camera
      if taps[k].0.contains(at) { if mode == .home && k < SPOTS.count { camOff = .zero } else { tapFlash(taps[k].0) }; Sound.shared.tap(); taps[k].1(); return } }
    if mode == .scav { scavTap(p) }; if mode == .home { homeTapWalk(p) } }   // on the street the pad does the walking
  @objc func onPinch(_ g: UIPinchGestureRecognizer) { if g.state == .began { pinch0 = mode == .scav ? zoomScav : zoomHome; touchStart = nil }
    if mode == .home { zoomHome = min(2.4, max(ZOOM_MIN, pinch0 * g.scale)); if g.state == .ended { UserDefaults.standard.set(Double(zoomHome), forKey: "ashwinter_zoom"); go(.home) } }
    else if mode == .scav { zoomScav = min(1.8, max(0.7, pinch0 * g.scale)) } }
  // Moves the house under the camera. Only the day at home is seen close; panels over the house leave it where it was.
  func camStep(_ dt: Double) { if mode != .home { return }
    if sel != camSel { camSel = sel; camOff = .zero }
    var f = CGPoint(x: W / 2, y: H / 2); if let n = figs.childNode(withName: "f\(sel)") { f = CGPoint(x: n.position.x + camOff.x, y: n.position.y + 30 + camOff.y) }
    let k = shotMode || camF == .zero ? 1 : CGFloat(min(1, dt * 6)); if arriveHold > -2.5 && !shotMode { arriveHold -= dt; camZ += ((arriveHold > 0 ? 1 : zoomHome) - camZ) * CGFloat(min(1, dt * 1.8)) } else { camZ += (zoomHome - camZ) * k }; camF.x += (f.x - camF.x) * k; camF.y += (f.y - camF.y) * k
    let z = camZ, L0 = hx - 28, R0 = hx + hw + 28, px = (R0 - L0) * z <= W ? W / 2 - (L0 + R0) / 2 * z : min(-L0 * z, max(W - R0 * z, W / 2 - camF.x * z)), py = min(62 * (1 - z), max((H - 46) * (1 - z), H * 0.5 + 8 - camF.y * z))   // kept on the house across, not the street either side
    for n in [world, figs, light] { n.setScale(z); n.position = CGPoint(x: px, y: py) } }
  override func update(_ now: TimeInterval) { let dt = last == 0 ? 0 : min(0.1, now - last); last = now; clock += dt; lookOverlay(dt); ambientTick(dt); figTick(dt); if mode == .person { liveFace?.step(dt) }; if mode == .home { workDust(dt); coachTick(); idleWander(dt) }
    padStep(); camStep(dt)
    if demoI >= 0 { demoT -= dt; if demoT <= 0 { demoNext(); return } }
    if fpsOn { fpsN += 1; fpsT += dt; if fpsT >= 0.5 { fpsLabel.text = "\(Int((Double(fpsN) / fpsT).rounded())) fps · \(countNodes(self)) nodes"; fpsN = 0; fpsT = 0 } }
    if mode == .intro { if !shotMode { introT += dt }; let c = campaign(introCamp), per = 4.2, n = c.shots.count, i = min(n - 1, Int(introT / per)), u = introT - Double(i) * per
      if i != introShown { introShown = i; introShot(introCamp, i) }
      if introT < Double(n) * per { capLabel?.text = c.shots[i]; capLabel?.alpha = CGFloat(clamp(min(u / 0.7, (per - u) / 0.7), 0, 1)) } else { capLabel?.alpha = 0; let b = CGFloat(clamp((introT - Double(n) * per) / 0.9, 0, 1)); nameLabel?.alpha = b; subLabel?.alpha = b; introDim?.alpha = b; if introT > Double(n) * per + 3.4 { begin(introCamp) } }
      return }
    if !shotMode { Sound.shared.music(dt, mode == .raid ? 3 : (mode == .scav ? 2 : 1)) }
    if mode == .walk && !shotMode { updateWalk(dt); return }
    if mode == .scav && !shotMode { updateScav(dt); return }
    if mode == .raid && !shotMode { updateRaid(dt); return }
    guard mode == .home, let g = game, !shotMode else { return }
    if msgT > 0 { msgT -= dt; if msgT <= 0 { hudT = 1 } }
    if note != "" { return }
    if nightFalling { placeFigures(clock); return }   // the day has stopped; the dark is coming down
    let dh = dt * 14 / 220 * (fast ? 6 : 1); g.tick(dh)   // a day in the house takes about four minutes; the fast-forward button still runs it six times as quick
    let half = Int(g.s.hour * 2); if half != lightHalf { let first = lightHalf < 0; lightHalf = half; let hh = g.s.hour; if !first && ((hh > 16 && hh < 20) || (hh > 5 && hh < 8.5)) { drawWorldKeepTaps(); return } }   // at dusk and dawn the house is redrawn each half hour so its light follows the sky
    for i in g.s.survivors.indices where g.s.survivors[i].alive { var v = g.s.survivors[i]
      if v.busy > 0 { v.busy -= dh; g.s.survivors[i] = v; if v.busy <= 0 { finish(i); if mode != .home { return } }; continue }
      let goal = v.floor != v.tfloor ? (v.tfloor > v.floor ? g.link(v.floor, up: true).bot : g.link(v.floor, up: false).top) : v.tx, left = abs(goal - v.x)
      let want = (v.floor != v.tfloor || left > 0.004) && v.st == nil ? min(1, 0.35 + left / 0.035) : 0   // ease in from standing, ease off into the last steps
      let e0 = fx.ease[i] ?? 0, e = e0 + (want - e0) * min(1, dt * 6); fx.ease[i] = e
      let hv = Double((figs.childNode(withName: "f\(i)").flatMap { figOf($0) }?.body.rig.heavy) ?? 0)   // a heavy body gets there slower
      let sp = 0.16 * dt * (fast ? 4 : 1) * (1 - hv * 0.22) * (v.health < 50 ? 0.75 : 1) * (v.trait == "runner" ? 1.25 : 1) * (v.health < 35 ? 0.75 : 1) * (v.fatigue < 25 ? 0.8 : 1) * (v.hunger < 20 ? 0.85 : 1) * max(0.25, e) * (fx.run[i] == true ? 1.9 : 1); var arrived = false; if left < 0.004 && v.floor == v.tfloor { fx.run[i] = false }
      let ph0 = fx.phase[i] ?? 0; fx.phase[i] = ph0 + dt * 11 * (fast ? 2 : 1) * max(0.4, e) * (fx.run[i] == true ? 1.45 : 1)
      if i == sel && e > 0.2 && Int(ph0 / Double.pi) != Int((fx.phase[i] ?? 0) / Double.pi) { Sound.shared.step() }   // footfalls on the boards, for the one you are following
      if let t = v.st, i == sel, !(g.link(v.floor, up: (v.sdir ?? 1) > 0).ladder), Int(t * Double(TREADS)) != Int(min(1, t + dt * 0.7) * Double(TREADS)), rnd() < 0.3 { Sound.shared.creak() }   // and a tread that gives
      if v.floor != v.tfloor || v.st != nil { stairStep(&v, dt, sp, g) }
      else if abs(v.x - v.tx) > 0.004 { v.x += (v.tx > v.x ? 1 : -1) * min(sp, abs(v.tx - v.x)); if abs(v.x - v.tx) <= 0.004 { arrived = true } }
      else if v.spot != "" && !v.spot.hasPrefix("!") { arrived = true }   // already standing at it: tapping it again still uses it
      g.s.survivors[i] = v; if arrived && v.spot != "" && !v.spot.hasPrefix("!") { arrive(i); if mode != .home { return } } }
    placeFigures(clock); openTick(); armTick(); homeExtras(dt)
    hudT += dt; if hudT > 0.5 { hudT = 0; ui.removeAllChildren(); let keep = taps; taps.removeAll(); taps = Array(keep.prefix(SPOTS.count)); drawHud() }
    let working = g.alive.contains { g.s.survivors[$0].busy > 0 || (g.s.survivors[$0].spot != "" && !g.s.survivors[$0].spot.hasPrefix("!") && (abs(g.s.survivors[$0].x - g.s.survivors[$0].tx) > 0.004 || g.s.survivors[$0].floor != g.s.survivors[$0].tfloor)) }
    if g.s.flags["wpnHint"] == nil && g.s.hour >= 8.5 && g.s.hour < 19 && msgT <= 0 && !["rifle", "pistol", "bat", "knife"].contains(where: { g.has($0) }) { g.s.flags["wpnHint"] = 1; say("No weapon in the house yet · the cellar workbench can make a bat or a knife for whoever goes out now", 7) }
    if g.s.flags["raidHint"] == nil && g.s.day == (g.s.camp == "storm" ? 5 : 2) && g.s.hour >= 7 && g.s.hour < 12 && g.s.lastRaid == 0 && msgT <= 0 { g.s.flags["raidHint"] = 1; titleCard("SOMEONE TRIED THE DOORS", "all along the row, in the night · they will be back · board up and post a guard", hex("e07a5a")) }
    if g.s.hour >= 17.5 && g.s.hour < 19 && msgT <= 0 && g.s.flags["dusk\(g.s.day)"] == nil && g.indoorTemp(2, noFire: true) < 6 { g.s.flags["dusk\(g.s.day)"] = 1   // before dark, a word if the night will be cold and there is not enough to burn
      if !g.s.built.contains("stove") { say("Dark soon, and no stove · tonight will hurt", 4.5) } else if (g.s.inv["wood"] ?? 0) < 4 && !g.has("fuel") { say("Not enough wood for the night · break up something emptied", 4.5) } }
    dayTurn()   // the day changes at six in the morning without stopping anything (FreeRoam.swift)
    if g.alive.isEmpty { g.s.ended = "lose"; go(.end) }
  }
}
