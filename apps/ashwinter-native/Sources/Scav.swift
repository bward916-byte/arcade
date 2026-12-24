import SpriteKit
import UIKit

// A night out, played: one building in cross-section, searched by hand.
struct Played { var got: [String]; var health: Double; var kills: Int; var lines: [ReportLine]; var infected = false; var reached = false }   // reached: knocked at the relay's door
var NOTE_WAIT: (String, String)? = nil   // a note found while searching, waiting until the backpack is shut
final class ScavSpot { var door = false; var owned = false; var ownedStart = 0; var theirs: [String] = []   // owned: what the people living here keep; taking it weighs on everyone at home, a swap is fair
  var x: CGFloat = 0; var floor = 0; var items: [String] = []; var hide = false; var body = false; var opened = false; var locked = false; var node: SKNode? }
final class ScavNPC { var gave = false; var x: CGFloat = 0; var floor = 0; var hostile = false; var hp = 2; var alive = true; var dir: CGFloat = 1; var chase = false; var alert: CGFloat = 0; var cool: CGFloat = 0; var lost: CGFloat = 0; var stun: CGFloat = 0; var x0: CGFloat = 0; var x1: CGFloat = 0; var met = false; var mind = 1; var act = 0; var tail = false; var node: SKNode?
  var look = false; var lookX: CGFloat = 0; var lookF = 0; var lookT: CGFloat = 0; var climb: CGFloat = 0; var taken: CGFloat = -1; var kb: CGFloat = 0; var wpn = ""; var flee = false; var gone = false; var frz: CGFloat = 0; var scare = false; var glassT: CGFloat = 0; var scene = false; var dog = false; var armed = false; var aimT: CGFloat = 0; var climbUp = true }   // mind: 0 calm, 1 stunned, 2 come apart
final class Scav {
  let place: Place; let who: Int
  var floors = 1; var width: CGFloat = 1000; var ladders: [CGFloat] = []; var climbDur: CGFloat = 0.5; var climbFrom: CGFloat = 0; var spots: [ScavSpot] = []; var npcs: [ScavNPC] = []
  var armedSpot = -1; var armedAt = CGPoint.zero; var searchTot: CGFloat = 1   // armedSpot: the thing you were sent to stand at (a second tap on it uses it); searchTot: how long this search takes in all
  var px: CGFloat = 50; var pfloor = 0; var tx: CGFloat = 50; var tfloor = 0; var goal = -1; var searching: CGFloat = 0; var climb: CGFloat = 0
  var hidden = false; var sneak = false; var facing: CGFloat = 1; var hitCool: CGFloat = 0
  var pack: [String] = []; var cap = 7; var health = 100.0; var health0 = 100.0; var kills = 0; var time: CGFloat = 150; var rest: [String] = []
  var lines: [ReportLine] = []; var seen = false; var quiet = false; var armor = 0.0
  var noiseT: CGFloat = 0; var throwCd: CGFloat = 0; var projT: CGFloat = -1; var projX1: CGFloat = 0; var projF = 0; var glass: [(CGFloat, Int)] = []; var glassCd: CGFloat = 0; var rubX: CGFloat = -1; var rubF = 0; var rubLeft: CGFloat = 0; var digT: CGFloat = 0
  var speed: CGFloat = 0; var run = false; var pickT: CGFloat = 0; var rats: [Rat] = []; var creakT: CGFloat = 2
  var wired = -1; var alarmDone = false; var alarmT: CGFloat = 0
  var arrivals = 1; var arriveT: CGFloat = 999; var infected = false; var downs = 0; var thrown = 0; var heard = 0
  var reached = false; var soft = false; var sit: Sit?; var peek = false; var card: [String] = []; var toDoor = false
  var loot = -1   // the backpack open: a spot's index while choosing what to take from it, -2 for the pack on its own
  init(place: Place, who: Int) { self.place = place; self.who = who }
}
let FOLK_LINES = ["\"Take what you need. Leave the rest.\"", "\"I'm only here for my sister's things.\"", "\"Don't go upstairs. Please.\"", "\"Is it like this everywhere?\"", "\"I haven't slept since it happened.\"", "\"There's nothing left in the back. I looked.\"", "\"There was a family here. They left the dinner on the table.\"", "\"You smell that? Something burning, two streets over.\"", "\"I knew the man who lived here. He kept bees.\"", "\"If you see a girl with a red coat, tell her her dad is at the church.\"", "\"I'm not stopping. I'm just passing through.\"", "\"Quiet. Something upstairs.\""]
let FH: CGFloat = 104   // the height of one storey of a place

extension GameScene {
  func startScav(_ i: Int) { guard let g = game, let p = g.place(g.s.survivors[i].dest) else { return }; SCAV_ARM = -1; STEP_LAST = [:]
    let sc = Scav(place: p, who: i), v = g.s.survivors[i]; var k = g.s.day * 31; for u in p.id.unicodeScalars { k = (k * 33 + Int(u.value)) % 99991 }
    func r() -> CGFloat { k += 1; return CGFloat(seeded(k)) }
    sc.floors = max(1, min(6, p.floors)); sc.width = min(1900, 760 + CGFloat(p.loot.count) * 70); sc.health = v.health; sc.health0 = v.health
    sc.quiet = g.quiet(v); sc.armor = g.armor(v); sc.speed = CGFloat(g.worn(v).reduce(0) { $0 + $1.speed }) - (v.fatigue < 20 ? 0.15 : 0)   // good boots are quicker; a plate carrier slows you
    sc.cap = 7 + (g.has("backpack") ? 3 : 0) + (g.has("rucksack") ? 3 : 0) + (v.trait == "runner" ? 1 : 0) + (v.trait == "strong" ? 2 : 0) + (g.seasoned(i) ? 1 : 0); sc.soft = v.trait == "quiet"
    for f in 0..<(sc.floors - 1) { sc.ladders.append(sc.width * (f % 2 == 0 ? 0.62 + 0.2 * r() : 0.2 + 0.2 * r())) }
    let been = g.s.left[p.id] != nil, full = max(1, placeStock(p).count), doneBy = 1 - CGFloat((g.s.left[p.id] ?? []).count) / CGFloat(full)
    if g.s.left[p.id] == nil { g.s.left[p.id] = placeStock(p).shuffled() }
    let piece = g.gearFind(p)
    var pool = g.s.left[p.id] ?? []; let nSpots = min(3 * sc.floors + 3, max(1, (pool.count + 1) / 2))
    for n in 0..<nSpots { let sp = ScavSpot(); sp.floor = n % sc.floors; sp.x = 150 + (sc.width - 230) * ((CGFloat(n / sc.floors) + 0.25 + 0.5 * r()) / CGFloat((nSpots - 1) / sc.floors + 1))
      for _ in 0..<2 where !pool.isEmpty { sp.items.append(pool.removeFirst()) }; sc.spots.append(sp) }
    sc.rest = pool
    if let pc = piece, let far = sc.spots.max(by: { $0.x + CGFloat($0.floor) * 400 < $1.x + CGFloat($1.floor) * 400 }) { far.items.insert(pc, at: 0) }
    for f in 0..<sc.floors { let h = ScavSpot(); h.hide = true; h.floor = f; h.x = sc.width * (0.35 + 0.4 * r()); sc.spots.append(h) }
    let dg = p.danger; var peace: CGFloat = dg <= 2 ? 0.88 : (dg == 3 ? 0.75 : (dg == 4 ? 0.5 : 0.2)); peace = max(0, peace - min(0.25, CGFloat(g.s.day - 1) / 80))
    var n = dg + (sc.width > 1500 ? 1 : 0); if g.s.camp == "storm" { n = Int((CGFloat(n) * CGFloat(clamp(Double(g.s.day - 2) / 7, 0, 1))).rounded()) }
    for _ in 0..<n { let q = ScavNPC(); q.floor = Int(r() * CGFloat(sc.floors)) % sc.floors; q.x = 320 + (sc.width - 400) * r(); q.hostile = r() > peace; q.hp = dg >= 4 ? 3 : 2; let mh = Int(r() * 100); q.mind = mh < 12 ? 0 : (mh < 88 ? 1 : 2); q.act = Int(r() * 3) % 3; q.x0 = max(120, q.x - 160); q.x1 = min(sc.width - 40, q.x + 160); q.dir = r() < 0.5 ? -1 : 1; sc.npcs.append(q) }
    if p.id == "relay" { for q in sc.npcs { q.hostile = true } }   // the men who watch the way in to the relay: nobody here is sheltering
    for q in sc.npcs where q.hostile { let w = r(); q.wpn = w < 0.35 ? "bat" : (w < 0.6 ? "knife" : "") }
    for q in sc.npcs where !q.hostile && !q.dog { if let sp = sc.spots.filter({ !$0.hide && !$0.body && !$0.owned && $0.floor == q.floor && abs($0.x - q.x) < 300 }).min(by: { abs($0.x - q.x) < abs($1.x - q.x) }) { sp.owned = true; if sp.items.isEmpty { sp.items = ["canned", "water"]; sp.theirs = sp.items }; sp.ownedStart = sp.items.count } }   // people living here, and what is theirs
    if p.id != "relay" { makeSit(sc, p, g) }
    setupThreats(sc, r)
    if p.id == "relay" { let d = ScavSpot(); d.door = true; d.floor = sc.floors - 1; d.x = sc.width - 46; d.items = ["relay"]; d.theirs = d.items; sc.spots.append(d) }   // the relay's own door, at the far end upstairs: knock, and the game is won
    if preview == "stealth" { sc.sneak = true; for q in sc.npcs where q.floor == 0 && q.x < 700 { q.x = min(sc.width - 80, q.x + 460); q.x0 = max(560, q.x - 120); q.x1 = min(sc.width - 40, q.x + 160); q.dir = 1 } }
    if dg >= 2 { for f in 0..<sc.floors where r() < 0.6 { sc.glass.append((180 + (sc.width - 260) * r(), f)) } }
    let rcode = p.id.unicodeScalars.reduce(0) { $0 + Int($1.value) }, rf = sc.floors - 1, rx = sc.width * 0.74   // in half the riskier places part of a ceiling is down across the top floor
    if dg >= 2 && preview == "" && p.id != "relay" && rcode % 2 == 1 && g.s.flags["rubS_" + p.id] == nil && !sc.ladders.contains(where: { $0 > rx - SSPAN - 90 }) && !(sc.sit.map { $0.floor == rf } ?? false) { sc.rubX = rx; sc.rubF = rf; sc.rubLeft = 1
      for q in sc.npcs where q.floor == rf && !q.scene { if q.x < rx { q.x = min(q.x, rx - 70); q.x1 = min(q.x1, rx - 50); q.x0 = min(q.x0, q.x1 - 40) } else { q.x = max(q.x, rx + 70); q.x0 = max(q.x0, rx + 50); q.x1 = max(q.x1, q.x0 + 40) } } }
    sc.arrivals = dg >= 4 ? 2 : 1; sc.arriveT = max(45, 150 - CGFloat(dg) * 20) + 40 * r(); if g.s.camp == "storm" && g.s.day < 3 { sc.arrivals = 0 }
    let state = !been ? "first time inside" : (doneBy > 0.8 ? "picked clean, nearly" : (doneBy > 0.4 ? "half of it searched" : "barely touched"))
    zoomScav = min(sc.floors == 1 ? 1.8 : 1.45, max(0.7, (H - 100) / (CGFloat(min(3, sc.floors)) * FH + 14))); fx.scam = CGPoint(x: CGFloat.nan, y: 0); fx.powerOff = 0; fx.powerNext = 40 + rnd() * 60; scav = sc; note = ""; go(.scav); doorIn(); say(p.name + " · " + state + " · " + ["safe", "quiet", "some risk", "risky", "dangerous", "deadly"][min(5, dg)], 4.5)
    if !shotMode && !UserDefaults.standard.bool(forKey: "ashwinter_scavCoach") { UserDefaults.standard.set(true, forKey: "ashwinter_scavCoach"); run(.sequence([.wait(forDuration: 5), .run { [weak self] in if self?.mode == .scav { self?.say("Tap a gold light to search it · LEAVE takes you back to the door before dawn", 6) } }])) }   // the very first night out, a word on how it works
    let smell = ["flats": "It still smells of smoke in here", "laundry": "Soap, and something gone sour", "bank": "Somebody got to the vault first", "bakery": "No bread smell. Just cold flour", "diner": "Grease, gone hard on everything", "kennel": "The smell of the pens hits you at the door", "hospital": "Disinfectant, and under it, worse", "church": "Candle wax and damp stone", "cannery": "Brine and rust", "gym": "Old sweat and rubber mats", "market": "Rot from the fridges, long past", "library": "Damp paper and dust", "garage": "Oil and cold metal", "pharmacy": "Something chemical, and sweet", "farm": "Wet straw, and nothing living"][p.id]
    if let sm = smell, !shotMode { run(.sequence([.wait(forDuration: 6), .run { [weak self] in if self?.mode == .scav && (self?.msgT ?? 1) <= 0 { self?.say(sm) } }])) }   // what the place smells of, a moment after the door
    if p.id == "relay" { titleCard("THE RELAY STATION", "men watch the way in  ·  get to the far door upstairs and knock", GOLD) }
    else if g.s.signal >= SIGNAL_MAX && g.roads.contains(where: { $0.flag == "relay" && ($0.a == p.id || $0.b == p.id) }) { titleCard("THE ROAD TO THE RELAY", "it starts here  ·  after tonight the way is open", GOLD) }   // the last place before the way out
    else if let nd = g.activeNeed, nd.at.contains(p.id) { titleCard(nd.name.uppercased(), "it is here somewhere  ·  get home in one piece and it comes too", GOLD) }   // what the house is waiting for: found by getting home from here not badly hurt
    titleCard(p.name.uppercased(), state.prefix(1).uppercased() + String(state.dropFirst()) + "  ·  " + ["safe", "quiet", "some risk", "risky", "dangerous", "deadly"][min(5, dg)], [hex("a8c8a0"), hex("a8c8a0"), hex("c9c27a"), GOLD, hex("d97a4a"), RED][min(5, dg)])
    // One place in three (of the riskier ones) is bolted from inside the first time. A crowbar takes the door off, and everyone in there
    // hears it. Without one it is in off the skip through a window on the floor above, quietly; the bolt is drawn on the way out.
    let code = p.id.unicodeScalars.reduce(0) { $0 + Int($1.value) }
    if preview == "" && !shotMode && dg >= 2 && p.id != "freighter" && code % 3 == 0 && g.s.flags["unbolt_" + p.id] == nil { g.s.flags["unbolt_" + p.id] = 1
      if g.has("crowbar") { say("Bolted from inside · the crowbar takes the door off, and it is not quiet", 5); Sound.shared.thud(); scavNoise(sc, 60, 0, 900, "glass") }
      else if sc.floors > 1 { sc.pfloor = 1; sc.tfloor = 1; sc.px = 90; sc.tx = 90; say("Bolted from inside · up the skip and in through a window on the floor above", 5) }
      else { say("Bolted from inside · round the back, a window forced with bare hands", 5); sc.health = max(min(sc.health, 20), sc.health - 6) } }
  }
  func person(_ coat: String, _ skin: String, _ label: String, _ seed: Int = -1, pack: Bool = false, hero: String = "", gear: [String] = []) -> SKNode { let n = SKNode()
    var hk = 0; for u in coat.unicodeScalars { hk += Int(u.value) }; let k = seed >= 0 ? seed : hk
    let look = !hero.isEmpty ? hero : (["3a2420", "2a1c1a", "1e2228", "2a2620"].contains(coat) ? "r\(k % 6)" : "s\(k % 10)")   // the ones who mean harm have their own faces
    buildBody(n, hex(coat), hex(skin), hex(HAIRS[k % 7]), k, pack: pack, hero: look, heroGear: gear, heroSeed: hero.isEmpty ? (scav?.place.id ?? "home") + "\(k)" : "", heroCoat: look.hasPrefix("r") ? coat : "")   // live, every stranger is their own person: dealt a look from where they are and which of them they are
    let l = SKLabelNode(fontNamed: FONTR); l.name = "tag"; l.fontSize = 10; l.fontColor = INK; l.position = CGPoint(x: 0, y: 66); l.text = label; n.addChild(l); return n }
  func scavY(_ f: Int) -> CGFloat { return 70 + CGFloat(f) * FH }
  func drawScav() { world.removeAllChildren(); figs.removeAllChildren(); guard let sc = scav, let g = game else { return }
    box(0, 0, W, H, fill: hex("07080b"), to: world)
    let b = SKNode(); b.name = "bld"; world.addChild(b); pen = b
    var dk = 0; for u in sc.place.id.unicodeScalars { dk = (dk * 31 + Int(u.value)) % 9973 }
    fx.wins = []; scavShell(sc); for f in 0..<sc.floors { scavFloor(f, sc, dk) }
    let dy = scavY(0) + 5; q(-9, dy, 9, 67, "1c1512"); woodPanel(-7, dy, 7, 63, "5a3f2a", 21); q(-6, dy + 34, 5, 23, "4a3322", 0.6); q(-6, dy + 6, 5, 23, "4a3322", 0.6)
    box3(-12, dy, 3, 70, 4, "3a2c20"); box3(-12, dy + 68, 16, 3, 5, "3a2c20"); q(-9, dy, 3, 66, "000000", 0.35); q(-7, dy, 7, 5, "7a7e84"); q(-7, dy + 30, 7, 2.4, "8a8e94")   // the frame, a kick plate, a push bar
    let under = SKSpriteNode(texture: softTex); under.size = CGSize(width: 40, height: 6); under.color = hex("8aa8d8"); under.colorBlendFactor = 1; under.blendMode = .add; under.alpha = 0.5; under.position = CGPoint(x: 8, y: dy + 1); b.addChild(under)   // the street's cold light under it
    for (f, lx) in sc.ladders.enumerated() { if scavIsStair(f) { scavFlight(lx, f); continue }; q(lx - 6, scavY(f) + 2, 3, FH, "000000", 0.28); q(lx + 10, scavY(f) + 2, 3, FH, "000000", 0.28); var y = scavY(f) + 14; while y < scavY(f + 1) { q(lx - 6, y - 3, 18, 2, "000000", 0.25); cyl(lx - 8, y - 0.5, 17, 2.6, "7a6a50", vertical: false); y += 13 }; cyl(lx - 10, scavY(f) + 5, 3.4, FH, "7a6a50"); cyl(lx + 6.6, scavY(f) + 5, 3.4, FH, "6e5e46") }   // round rails and rungs, and their shadow on the wall
    for (si, sp) in sc.spots.enumerated() { let n = SKNode(); n.position = CGPoint(x: sp.x, y: scavY(sp.floor) + 5); b.addChild(n); sp.node = n
      if sp.owned { ownedMarks(n, si) }
      if sp.locked { let lk = SKNode(); lk.name = "lock"; lk.position = CGPoint(x: 0, y: 46); n.addChild(lk); let sh = SKShapeNode(rectOf: CGSize(width: 9, height: 7), cornerRadius: 1.5); sh.fillColor = hex("b89a58"); sh.strokeColor = hex("4a3a1a"); lk.addChild(sh)
        let arc = SKShapeNode(path: { let p = CGMutablePath(); p.addArc(center: CGPoint(x: 0, y: 3.5), radius: 3, startAngle: 0, endAngle: .pi, clockwise: false); return p }()); arc.strokeColor = hex("b89a58"); arc.lineWidth = 1.6; lk.addChild(arc) }
      if sp.body { let d = bead(); d.position = CGPoint(x: 0, y: 26); d.isHidden = sp.items.isEmpty; n.addChild(d) }
      else if sp.door { let keep = pen; pen = n   // a steel door in its frame: a wired window with someone's light behind it, light under the foot, rivets, hinges, a lever
        q(-17, 0, 34, 74, "17181b"); q(-17, 72, 34, 2, "3a3c40"); q(-14, 0, 28, 71, "3b464d"); q(-14, 69.5, 28, 1.5, "7a8890", 0.5); q(-14, 0, 1.6, 71, "66747c", 0.5); q(12.4, 0, 1.6, 71, "000000", 0.4)
        q(-14, 0, 28, 9, "2a3036"); q(-14, 9, 28, 0.8, "000000", 0.4); q(-11, 37.5, 22, 0.8, "000000", 0.35); q(-11, 36.7, 22, 0.8, "8a98a0", 0.25)
        for ry in [4, 14, 26, 44, 56, 67] { dot(-11.6, CGFloat(ry), 0.7, "8a9298"); dot(11.2, CGFloat(ry), 0.7, "5a6268") }
        q(-17.5, 13, 3.4, 6, "55595e"); q(-17.5, 53, 3.4, 6, "55595e"); q(-17.5, 13, 1, 6, "9aa0a6", 0.6); q(-17.5, 53, 1, 6, "9aa0a6", 0.6)
        q(-7, 45, 14, 18, "0b0c0e"); q(-6, 46, 12, 16, "e8b060", 0.9); for wx in 0..<4 { q(-6 + CGFloat(wx) * 3.6, 46, 0.5, 16, "000000", 0.4) }; for wy in 0..<4 { q(-6, 46.5 + CGFloat(wy) * 4.6, 12, 0.5, "000000", 0.4) }
        q(-6, 46, 12, 3, "000000", 0.3); q(6.6, 29, 3, 9, "9aa0a6"); q(6.6, 29, 1, 9, "d8dce0", 0.7); q(4, 36, 5.6, 2, "b0b6bc"); q(-10, 18, 14, 7, "c8a030", 0.85); q(-9, 20, 9, 0.8, "1a1a1a", 0.8); q(-9, 22, 6, 0.8, "1a1a1a", 0.8)
        let wl = SKSpriteNode(texture: glowTex); wl.size = CGSize(width: 64, height: 64); wl.blendMode = .add; wl.alpha = 0.45; wl.position = CGPoint(x: 0, y: 54); n.addChild(wl)
        wl.run(.repeatForever(.sequence([.fadeAlpha(to: 0.36, duration: 0.9), .fadeAlpha(to: 0.48, duration: 1.3)])))
        let ul = SKSpriteNode(texture: softTex); ul.size = CGSize(width: 52, height: 7); ul.color = hex("ffb860"); ul.colorBlendFactor = 1; ul.blendMode = .add; ul.alpha = 0.5; ul.position = CGPoint(x: 0, y: 1); n.addChild(ul)
        pen = keep; let d = bead(); d.position = CGPoint(x: 0, y: 78); n.addChild(d) }
      else if sp.hide { hideSpot(si + dk, in: n, place: sc.place.id) }
      else { let top = container((si + dk) % 4, in: n, place: sc.place.id); if !sp.items.isEmpty { glint(n, top) }; let d = bead(); d.position = CGPoint(x: 0, y: top); d.isHidden = sp.items.isEmpty; n.addChild(d) } }
    pen = b
    if sc.rubLeft > 0 { let pl = rubblePile(sc.rubX, scavY(sc.rubF) + 5); pl.name = "srub"; pl.zPosition = 5; setRubble(pl, sc.rubLeft); let l = SKLabelNode(fontNamed: FONTR); l.name = "pct"; l.text = "Rubble · tap past it to dig"; l.fontSize = 9; l.fontColor = GOLD; l.position = CGPoint(x: 0, y: 40); pl.addChild(l) }
    for (gi, gl) in sc.glass.enumerated() { let gy = scavY(gl.1) + 5; for k in 0..<7 { tilt(gl.0 - 22 + CGFloat(k) * 7 + CGFloat(seeded(gi * 9 + k)) * 4, gy + 1.5, 5, 1.4, k % 2 == 0 ? "c8d8dc" : "8aa0a8", CGFloat(seeded(gi * 5 + k)) * 3, 0.85) }
      for k in 0..<2 { let gs = SKSpriteNode(texture: glowTex); gs.size = CGSize(width: 9, height: 9); gs.blendMode = .add; gs.alpha = 0; gs.position = CGPoint(x: gl.0 - 14 + CGFloat(k) * 22, y: gy + 2.5); b.addChild(gs); gs.run(.repeatForever(.sequence([.wait(forDuration: 2 + seeded(gi + k * 3) * 3), .fadeAlpha(to: 0.8, duration: 0.15), .fadeOut(withDuration: 0.4)]))) } }   // now and then a shard catches the light
    for (qi, q) in sc.npcs.enumerated() { let n = q.dog ? dogNode(qi) : (q.armed ? guardNode(qi) : person(q.hostile ? "3a2420" : ["4a4a44", "4a5248", "54483e", "3e4650"][qi % 4], SKINS[(qi * 5 + 2) % 6], "", qi + 3)); b.addChild(n); q.node = n }
    for q in sc.npcs where !q.dog && !q.armed && q.wpn != "" { guard let n = q.node else { continue }; if heroOf(n) != nil { figOf(n)?.armed = q.wpn; continue }; let rig = n.childNode(withName: "rig") ?? n   // what they carry, in the hand
      let w = SKNode(); w.name = "held"; w.position = CGPoint(x: 7, y: 30); w.zRotation = -0.9; w.zPosition = 30; rig.addChild(w)
      if q.wpn == "bat" { let bt = SKSpriteNode(color: hex("8a6a44"), size: CGSize(width: 3.4, height: 22)); bt.anchorPoint = CGPoint(x: 0.5, y: 0); w.addChild(bt); let gp = SKSpriteNode(color: hex("2a2018"), size: CGSize(width: 3.6, height: 5)); gp.anchorPoint = CGPoint(x: 0.5, y: 0); w.addChild(gp) }
      else { let hd = SKSpriteNode(color: hex("2a2018"), size: CGSize(width: 2.6, height: 5)); hd.anchorPoint = CGPoint(x: 0.5, y: 0); w.addChild(hd); let bl = SKSpriteNode(color: hex("c8ccd0"), size: CGSize(width: 2.2, height: 9)); bl.anchorPoint = CGPoint(x: 0.5, y: 0); bl.position = CGPoint(x: 0, y: 5); w.addChild(bl) } }
    pen = b; drawSitRoom(sc)
    // the dark, the candles of people sheltering here, and the light you carry
    let dark = SKSpriteNode(color: hex("03040a"), size: CGSize(width: sc.width + 800, height: CGFloat(sc.floors) * FH + 320)); dark.anchorPoint = CGPoint(x: 0, y: 0); dark.position = CGPoint(x: -400, y: scavY(0) - 300); dark.alpha = 0.38; dark.name = "dark"; b.addChild(dark)
    for npc in sc.npcs where !npc.hostile && !npc.dog { let cx = npc.x0 + 14, cy = scavY(npc.floor) + 5; pen = b   // where they sleep: a bedroll, a pot on a can stove, a bag
      cloth(rr(cx - 46, cy, 30, 5, "4a5a4a", 2), "fabric", "4a5a4a", npc.floor); rr(cx - 50, cy + 2, 7, 5, "8a8478", 2); cyl(cx + 8, cy, 7, 5, "5a5e64"); cyl(cx + 7, cy + 5, 9, 4, "3a3c40"); cyl(cx + 6, cy + 8.6, 11, 1.4, "5a5c60", vertical: false); rr(cx + 22, cy, 11, 9, "5a4a32", 3, "2a2016"); q(cx + 24, cy + 6, 7, 1, "8a7a5a", 0.6); standShadow(cx + 27, cy, 11, 9) }
    for npc in sc.npcs where !npc.hostile { let cx = npc.x0 + 14, cy = scavY(npc.floor) + 5; pen = b; self.q(cx - 1.5, cy, 3, 6, "e8e0c8"); flame(cx, cy + 6, 4.5, 8, "ffc860", Int(npc.x0), to: b)
      let gl = SKSpriteNode(texture: glowTex); gl.size = CGSize(width: 190, height: 190); gl.blendMode = .add; gl.position = CGPoint(x: cx, y: cy + 10); b.addChild(gl); gl.run(.repeatForever(.sequence([.fadeAlpha(to: 0.7, duration: 0.31), .fadeAlpha(to: 1, duration: 0.42)]))) }
    if g.s.weather != "storm" && g.s.weather != "fog" { for (wi, wn) in fx.wins.enumerated() {   // moonlight, cold, slanting in at each window and lying on the floor, with dust in it
        let cy = scavY(wn.1) + FH * 0.48 + 10, ang: CGFloat = wi % 2 == 0 ? 0.5 : -0.5, m = SKSpriteNode(texture: softTex); m.size = CGSize(width: 36, height: FH * 1.15); m.color = hex("8aa8d8"); m.colorBlendFactor = 1; m.blendMode = .add; m.alpha = 0.2
        m.anchorPoint = CGPoint(x: 0.5, y: 1); m.position = CGPoint(x: wn.0, y: cy); m.zRotation = ang; b.addChild(m)
        let pool = SKSpriteNode(texture: softTex); pool.size = CGSize(width: 70, height: 10); pool.color = hex("9ab8e8"); pool.colorBlendFactor = 1; pool.blendMode = .add; pool.alpha = 0.3; pool.position = CGPoint(x: wn.0 + (ang > 0 ? 28 : -28), y: scavY(wn.1) + 6); b.addChild(pool)
        for d in 0..<3 { let mo = SKShapeNode(circleOfRadius: 0.7); mo.fillColor = hex("dce8ff", 0.7); mo.strokeColor = .clear; mo.blendMode = .add; mo.position = CGPoint(x: wn.0 + (ang > 0 ? 1 : -1) * CGFloat(6 + d * 10), y: cy - CGFloat(12 + d * 14)); b.addChild(mo)
          mo.run(.repeatForever(.sequence([.moveBy(x: 3, y: 4, duration: 2.6 + Double(d) * 0.5), .moveBy(x: -3, y: -4, duration: 2.6 + Double(d) * 0.5)]))) } } }
    _ = torchBeam(b); setupRats(sc, b); scavDecor(sc, b); setupPower(sc, b)
    let torch = SKSpriteNode(texture: glowTex); torch.name = "torch"; torch.size = CGSize(width: 400, height: 400); torch.blendMode = .add; b.addChild(torch)
    let v = g.s.survivors[sc.who], me = person(v.coat, SKINS[sc.who % 6], v.name, sc.who, pack: true, hero: heroLookFor(v.name, v.gear ?? []), gear: v.gear ?? []); me.name = "me"; b.addChild(me)   // drawn over the dark and the glow: lit by the light in their own hand
    layoutScav(0); drawScavHud()
  }
  func drawScavHud() { guard let sc = scav, let g = game else { return }; let L = max(safeL, 12) + 4, R = W - max(safeR, 12) - 4
    box(0, H - 40, W, 40, fill: UIColor(white: 0, alpha: 0.6)); text(sc.place.name.uppercased(), L, H - 20, 16, INK, align: .left, font: FONTB)
    text("dawn", L + 190, H - 20, 11, DIM, align: .left, font: FONTR); scavBar(L + 222, H - 25, 110, max(0, sc.time / 150), sc.time < 30 ? RED : hex("6a9ad0"), warn: sc.time < 30)
    text("health", L + 350, H - 20, 11, DIM, align: .left, font: FONTR); scavBar(L + 390, H - 25, 90, CGFloat(sc.health / 100), hex("d8644e"), warn: sc.health < 30)
    text("pack \(sc.pack.count)/\(sc.cap)", R, H - 20, 14, sc.pack.count >= sc.cap ? GOLD : INK, align: .right)
    box(0, 0, W, 56, fill: UIColor(white: 0, alpha: 0.6))
    pen = ui; let lit = hex("dff0d8")
    button(L, 8, 84, 40, "", on: sc.sneak) { sc.sneak.toggle(); self.hudT = 1 }; actIcon("sneak", L + 19, 28, sc.sneak ? "dff0d8" : "c8c2b6"); text(sc.sneak ? "QUIET" : "SNEAK", L + 56, 28, 12, sc.sneak ? lit : INK)
    let take = scavCanTake(sc) != nil, rounds = sc.pack.filter { $0 == "ammo" }.count + (g.s.inv["ammo"] ?? 0)
    let mine = g.armOf(sc.who), gunNow = rounds > 0 && GUNS[mine] != nil ? mine : ""
    let aim = gunNow != "" && !take && sc.npcs.contains(where: { $0.alive && $0.hostile && !$0.gone && $0.taken < 0 && $0.floor == sc.pfloor && abs($0.x - sc.px) < (GUNS[gunNow]?.range ?? 0) })
    let near = aim || sc.npcs.contains(where: { $0.alive && $0.hostile && $0.floor == sc.pfloor && abs($0.x - sc.px) < 50 })
    button(L + 92, 8, 90, 40, "", primary: near || take) { self.scavHit() }; let held = aim ? gunNow : mine
    if held != "" { itemPic(held, L + 110, 28) } else { actIcon("fist", L + 110, 28, "c8a888") }; text(take ? "TAKE DOWN" : (aim ? "SHOOT" : "HIT"), L + 149, 28, take ? 10.5 : 13, near || take ? lit : INK)
    if gunNow != "" { text("\(rounds)", L + 122, 14, 10, rounds <= 2 ? RED : DIM) }   // rounds left, under the gun
    let ready = sc.throwCd <= 0 && !sc.hidden
    button(L + 190, 8, 82, 40, "") { self.scavThrow() }; actIcon("throw", L + 208, 28, ready ? "c8c2b6" : "5a564e"); text("THROW", L + 244, 28, 12, ready ? INK : DIM)
    if sc.throwCd > 0 { box(L + 196, 11, 70 * min(1, sc.throwCd / 6), 2.5, fill: hex("8a8478")) }
    if sc.pfloor == 0 && sc.px < 90 { button(R - 120, 8, 120, 40, "", primary: true) { self.finishScav(false) }; actIcon("out", R - 92, 28, "dff0d8"); text("LEAVE", R - 46, 28, 13, lit) }
    else { button(R - 150, 8, 150, 40, "") { sc.tfloor = 0; sc.tx = 40; sc.goal = -1; sc.searching = 0; self.say("Making for the door") }; actIcon("out", R - 128, 28, "8a8478"); text("to the door", R - 60, 28, 12, DIM, font: FONTR) }   // the way out, a tap away
    let pics = ["canned": "food", "raw": "food", "meal": "food", "water": "water", "wood": "wood", "scrap": "scrap", "parts": "parts", "meds": "meds", "bandage": "meds"]
    do { let px0 = L + 280, pw = min(R - 160 - px0 - 6, 70 + CGFloat(min(sc.pack.count, 8)) * 15); button(px0, 8, pw, 40, "") { sc.loot = -2; LOOT_SEL = -1; LOOT_INFO = ""; self.hudT = 1; Sound.shared.tap() }   // the backpack: what is in it, at a glance, and a tap opens it
      btnIcon("pack", px0 + 16, 28, sc.pack.count >= sc.cap ? "e0b860" : "efe8dc"); text("\(sc.pack.count)/\(sc.cap)", px0 + 30, 28, 11, sc.pack.count >= sc.cap ? GOLD : INK, align: .left, font: FONTB)
      for (pi, k) in sc.pack.prefix(8).enumerated() { let old = pen; let hold = SKNode(); hold.setScale(0.6); hold.position = CGPoint(x: px0 + 70 + CGFloat(pi) * 15, y: 28); ui.addChild(hold); pen = hold; itemPic(k, 0, 0); pen = old } }
    if sc.hidden { text("HIDDEN", W / 2, H - 58, 13, GREEN) } else if sc.npcs.contains(where: { $0.alive && $0.chase }) { text("SEEN", W / 2, H - 58, 15, RED, font: FONTB) }
    if sc.loot != -1 { drawLoot(sc); return }; if sc.peek { drawPeek(sc); return }; if sc.card.count >= 2 { drawSitCard(sc); return }
    if msgT > 0 && msg != "" { let l = text(msg, W / 2, H - 82, 13, INK, font: FONTR); let bw = l.frame.width + 24; let bb = box(W / 2 - bw / 2, H - 95, bw, 26, fill: UIColor(white: 0, alpha: 0.78), r: 8); bb.zPosition = 1; l.zPosition = 2 }
  }
  func layoutScav(_ t: Double) { guard let sc = scav, let b = world.childNode(withName: "bld") else { return }
    let zs = zoomScav, vw = W / zs, lead = sc.facing * vw * 0.08, cx0 = min(max(sc.px + lead - vw / 2, -60), max(-60, sc.width - vw + 60))
    var my0 = scavY(sc.pfloor); if sc.climb > 0 { my0 += (1 - sc.climb / sc.climbDur) * FH * (sc.tfloor > sc.pfloor ? 1 : -1) }   // follow the climb, not the floor numbers
    let cy0 = max(0, my0 - H * 0.34 / zs)
    if fx.scam.x.isNaN || t == 0 { fx.scam = CGPoint(x: cx0, y: cy0) } else { fx.scam.x += (cx0 - fx.scam.x) * 0.09; fx.scam.y += (cy0 - fx.scam.y) * 0.12 }   // the camera trails a little, and looks ahead
    let cx = fx.scam.x, cy = fx.scam.y
    b.setScale(zs); b.position = CGPoint(x: -cx * zs, y: -cy * zs)   // a pinch brings the building closer or shows more of it
    if let me = b.childNode(withName: "me") { me.zPosition = 6.8; var my = scavY(sc.pfloor) + 5; var onStair = false; if sc.climb > 0 { let up: CGFloat = sc.tfloor > sc.pfloor ? 1 : -1, li = up > 0 ? sc.pfloor : sc.pfloor - 1, u = 1 - sc.climb / sc.climbDur; onStair = scavIsStair(li); let n = CGFloat(TREADS), s = u * n, k = s.rounded(.down); my += (onStair ? (k + min(1, (s - k) * 1.6)) / n : u) * FH * up }; me.position = CGPoint(x: sc.px, y: my); me.alpha = sc.hidden ? 0.35 : 1; if let tc = b.childNode(withName: "torch") { tc.position = CGPoint(x: min(sc.width - 6, max(6, sc.px + sc.facing * 40)), y: my + 34); tc.isHidden = sc.hidden; if let bm = b.childNode(withName: "beam") { bm.position = CGPoint(x: sc.px + sc.facing * 9, y: my + 42); let room = sc.facing > 0 ? sc.width - sc.px - 9 : sc.px - 9; bm.xScale = sc.facing * max(0.05, min(1, room / 230)); bm.isHidden = sc.hidden || sc.climb > 0 }; tc.setScale(sc.sneak ? 0.72 : 1) }
      let moving = abs(sc.px - sc.tx) > 2 && sc.searching <= 0, sw = moving ? CGFloat(sin(t * (sc.sneak ? 6 : (sc.run ? 16 : 11)))) * (sc.sneak ? 0.34 : (sc.run ? 0.66 : 0.5)) : 0; stride(me, sw, 0); turn(me, sc.facing); me.yScale = sc.sneak ? 0.88 : 1
      if moving && sc.climb <= 0 && !sc.sneak && Double.random(in: 0...1) < (sc.run ? 0.09 : 0.03) { let p = SKSpriteNode(texture: softTex); p.size = CGSize(width: 8, height: 5); p.color = hex("8a8278"); p.colorBlendFactor = 1; p.alpha = 0.4; p.zPosition = 6.7; p.position = CGPoint(x: sc.px - sc.facing * 6, y: my + 1); b.addChild(p); p.run(.sequence([.group([.moveBy(x: -sc.facing * 6, y: 4, duration: 0.7), .scale(to: 2, duration: 0.7), .fadeOut(withDuration: 0.7)]), .removeFromParent()])) }   // dust kicked up behind their heels
      let rigM = me.childNode(withName: "rig") ?? me; rigM.zRotation = 0
      if sc.sneak && sc.searching <= 0 && sc.climb <= 0 { me.yScale = 0.86; rigM.zRotation = -0.16 * (rigM.xScale < 0 ? -1 : 1)   // low, weight forward, hands out
        limb(me, "shinR")?.zRotation = (limb(me, "shinR")?.zRotation ?? 0) - 0.45; limb(me, "shinL")?.zRotation = (limb(me, "shinL")?.zRotation ?? 0) - 0.45
        limb(me, "legR")?.zRotation = (limb(me, "legR")?.zRotation ?? 0) + 0.25; limb(me, "legL")?.zRotation = (limb(me, "legL")?.zRotation ?? 0) + 0.25
        limb(me, "armR")?.zRotation = 0.7 - sw * 0.3; limb(me, "armL")?.zRotation = 0.5 + sw * 0.3; limb(me, "foreR")?.zRotation = 0.5; limb(me, "foreL")?.zRotation = 0.6 }
      else if sc.run && moving { rigM.zRotation = -0.14 * (rigM.xScale < 0 ? -1 : 1) }
      if sc.digT > 0 { workPose(me, "Digging", clock, 0) } else if sc.digT > -0.3 { workTool(me, "") }
      if sc.searching > 0 { me.yScale = 0.8; let k = CGFloat(sin(clock * 7)); limb(me, "armR")?.zRotation = -1.15 + k * 0.35; limb(me, "foreR")?.zRotation = 0.6 - k * 0.3; limb(me, "armL")?.zRotation = -0.9 - k * 0.25; limb(me, "foreL")?.zRotation = 0.5; limb(me, "legR")?.zRotation = -0.5; limb(me, "shinR")?.zRotation = -0.9 }   // down on one knee, hands in it
      if sc.climb > 0 { let up = sc.tfloor > sc.pfloor; stairPose(me, HLink(a: 0, bot: 0, top: 1, ladder: !onStair), Double(1 - sc.climb / sc.climbDur), up, run: 2 * SSPAN, rise: FH, timed: true); if onStair { me.yScale = sc.sneak ? 0.9 : 1 } }   // tread by tread, or hand over hand
      if heroOf(me) != nil { me.yScale = 1; if sc.climb <= 0 { rigM.zRotation = 0   // a captured person shows what they are doing with a pose of their own
          if sc.digT > 0 { heroSet(me, figOf(me) != nil && game?.has("shovel") != true ? "dighand" : "dig") }
          else if sc.searching > 0 { let sp = sc.goal >= 0 ? sc.spots[sc.goal] : nil, lv = sp == nil || sp!.body ? 0 : (sc.goal * 7 + Int(sp!.x / 10)) % 3   // what is searched sits on the floor, at the waist or overhead, and is gone through that way
            heroSet(me, lv == 0 ? "searchlow" : (lv == 1 || figOf(me) == nil ? "search" : "searchhigh")) }
          else if sc.hitCool > 0.42 && sc.hitCool <= 0.8 { let wm = game?.armOf(sc.who) ?? "", w = wm == "knife" ? "stab" : (wm == "" ? "punch" : "swing"); heroSet(me, w, Double((0.8 - sc.hitCool) / 0.38)) }
          else if sc.hidden { heroSet(me, "sneakidle") } else if sc.sneak { heroSet(me, moving ? "sneak" : "sneakidle") } } }
      if let l = me.childNode(withName: "tag") as? SKLabelNode { l.text = "" }
      let prog: CGFloat? = sc.searching > 0 ? 1 - sc.searching / max(0.01, sc.searchTot) : (sc.digT > 0 ? 1 - sc.rubLeft : nil); progRing(me, CGPoint(x: 0, y: 88), prog) }   // the ring over your head: how far through the search, or the heap
    for q in sc.npcs { guard let n = q.node else { continue }; n.isHidden = q.gone; n.zPosition = q.alive ? 6.4 : 6.2   // whoever is out passes in front of people, never through them
      if q.alive && !q.hostile && !q.dog && !q.scene && !q.gave && !q.flee && q.floor == sc.pfloor && abs(q.x - sc.px) < 34 && !sc.seen && sc.kills == 0, let g = game { q.gave = true   // most people, most of the time, help: one in three who are sheltering here gives you something of theirs
        if Int(q.x0) % 3 == 0 && sc.pack.count < sc.cap { let hungry = g.food <= 1, gift = hungry ? "canned" : ["water", "canned", "bandage"][Int(q.x0) % 9 / 3]; sc.pack.append(gift); Sound.shared.found(); g.s.flags["helpedBy"] = (g.s.flags["helpedBy"] ?? 0) + 1
          say(hungry ? "\"You look worse off than me.\" · they press a tin on you" : "\"Take it. Go on.\" · " + (ITEM_NAMES[gift] ?? gift).lowercased() + ", pressed into your hand", 4.5); hudT = 1 } }
      if !q.alive, let ds = n.childNode(withName: ".//dogspr") { ds.isPaused = true; n.childNode(withName: "shadow")?.isHidden = true; n.zRotation = 0; n.yScale = -1; n.position = CGPoint(x: q.x, y: scavY(q.floor) + 30); n.alpha = q.floor == sc.pfloor ? 0.85 : 0.3; (n.childNode(withName: "tag") as? SKLabelNode)?.text = ""; continue }   // on its back, legs up
      if !q.alive, heroOf(n) != nil { n.childNode(withName: "shadow")?.isHidden = true; n.childNode(withName: ".//gun")?.isHidden = true; n.zRotation = 0; heroSet(n, "dead"); n.position = CGPoint(x: q.x, y: scavY(q.floor) + 5); n.alpha = q.floor == sc.pfloor ? 0.9 : 0.3; (n.childNode(withName: "tag") as? SKLabelNode)?.text = ""; continue }   // down where they fell
      if !q.alive { if let hw = n.childNode(withName: ".//held"), hw.zRotation != 1.5 { hw.zRotation = 1.5; hw.position = CGPoint(x: 2, y: 40) }; n.childNode(withName: ".//gun")?.isHidden = true; n.childNode(withName: "shadow")?.isHidden = true; n.zRotation = .pi / 2; n.position = CGPoint(x: q.x + 30, y: scavY(q.floor) + 13); n.alpha = q.floor == sc.pfloor ? 0.8 : 0.3; (n.childNode(withName: "tag") as? SKLabelNode)?.text = ""; continue }
      n.position = CGPoint(x: q.x, y: scavY(q.floor) + 5 + scavNpcRise(sc, q)); n.alpha = q.floor == sc.pfloor ? 1 : 0.3
      let sw = q.stun > 0 ? 0 : CGFloat(sin(t * (q.chase ? 12 : 5) + Double(q.x0))) * (q.hostile ? 0.45 : (q.mind == 2 || q.flee || q.tail ? 0.4 : 0)); stride(n, sw, q.chase ? (sc.px > q.x ? 1 : -1) : q.dir)
      if q.armed { n.childNode(withName: ".//gun")?.zRotation = q.aimT > 0 ? 0 : 0.35; if q.aimT > 0 { heroSet(n, "rifle") } }
      if q.hostile && !q.dog && !q.armed && q.chase && q.floor == sc.pfloor && abs(q.x - sc.px) < 30 && q.stun <= 0 { heroSet(n, q.wpn == "knife" ? "stab" : (q.wpn == "bat" ? "swing" : "punch"), Double(1 - max(0, min(1.2, q.cool)) / 1.2)) }   // the blow coming
      if false {}; if q.dog { n.childNode(withName: ".//dogspr")?.speed = q.stun > 0 ? 0 : (q.chase ? 2 : 0.8); n.childNode(withName: ".//tail")?.zRotation = q.chase ? 1.5 : 1.1 + CGFloat(sin(t * 3 + Double(q.x0))) * 0.15 }
      if !q.hostile && !q.scene && !q.flee && !q.tail && !q.scare && !q.dog && sw == 0 {   // people sheltering here, each in their own way
        if heroOf(n) != nil && q.mind == 1 { n.zRotation = 0; n.yScale = 1; scaredPose(n, Int(abs(q.x0))) }   // the frightened: crouched and crying, sat round their knees, or stood holding themselves
        else if heroOf(n) != nil { n.zRotation = q.act == 1 ? CGFloat(sin(clock * 1.6 + Double(q.x0))) * 0.03 : 0; n.yScale = 1; heroSet(n, q.act == 0 ? "warm" : (q.act == 1 ? "cold" : (figOf(n) != nil ? "kneel" : "sit"))) } else {
        switch q.act { case 0: limb(n, "armR")?.zRotation = 1.25; limb(n, "foreR")?.zRotation = 0.5; limb(n, "armL")?.zRotation = 1.1; limb(n, "foreL")?.zRotation = 0.6   // hands out to the candle
        case 1: n.zRotation = CGFloat(sin(clock * 1.6 + Double(q.x0))) * 0.06; limb(n, "armR")?.zRotation = 0.5; limb(n, "armL")?.zRotation = 0.5; limb(n, "foreR")?.zRotation = 1.9; limb(n, "foreL")?.zRotation = 1.9   // arms wrapped round, rocking
        default: n.yScale = 0.82; limb(n, "legR")?.zRotation = -1.3; limb(n, "shinR")?.zRotation = -1.5; limb(n, "legL")?.zRotation = -1.3; limb(n, "shinL")?.zRotation = -1.5; limb(n, "armR")?.zRotation = 0.9; limb(n, "foreR")?.zRotation = 1.6; limb(n, "armL")?.zRotation = 0.9; limb(n, "foreL")?.zRotation = 1.6 } } }   // on their knees, hands together
      else { n.zRotation = 0; n.yScale = 1 }
      if q.scene && !q.hostile { sitPose(n); n.position = CGPoint(x: q.x, y: scavY(q.floor) + 5 - 23) }   // on the floor, legs out in front
      if let l = n.childNode(withName: "tag") as? SKLabelNode { l.text = q.chase ? "!" : (q.alert > 0.3 || q.look ? "?" : ""); l.fontColor = q.chase ? RED : GOLD; l.fontSize = 16 } }
    for sp in sc.spots where !sp.hide { sp.node?.childNode(withName: "glint")?.isHidden = sp.items.isEmpty || sp.body; sp.node?.childNode(withName: "dot")?.isHidden = sp.items.isEmpty; sp.node?.childNode(withName: "open")?.isHidden = !sp.items.isEmpty }
    if let st = sc.sit { b.childNode(withName: "sitcover")?.isHidden = st.open; b.childNode(withName: "sitdoor")?.isHidden = st.open }
  }
  func scavTap(_ p: CGPoint) { guard let sc = scav, let b = world.childNode(withName: "bld"), p.y > 60, p.y < H - 44, !sc.peek, sc.card.isEmpty else { return }
    let wx = (p.x - b.position.x) / zoomScav, wy = (p.y - b.position.y) / zoomScav; let f = min(sc.floors - 1, max(0, Int((wy - 70) / FH)))
    sc.hidden = false; sc.goal = -1; sc.searching = 0; sc.tfloor = f; sc.tx = min(sc.width - 20, max(20, wx))
    var hit = -1; for (k, sp) in sc.spots.enumerated() where sp.floor == f && abs(sp.x - wx) < 40 { hit = k; sc.tx = sp.x }
    if hit != sc.armedSpot, sc.armedSpot >= 0, sc.armedSpot < sc.spots.count, hypot(p.x - sc.armedAt.x, p.y - sc.armedAt.y) < 46 { hit = sc.armedSpot; sc.tx = sc.spots[hit].x; sc.tfloor = sc.spots[hit].floor }   // the camera moved the thing from under the finger: the same place on the glass still means it
    if hit >= 0 { let sp = sc.spots[hit], there = sc.pfloor == f && abs(sc.px - sp.x) <= 3   // the first tap walks you to it; the second, or a tap on what you already stand at, uses it
      if sc.armedSpot == hit || there { sc.goal = hit; sc.armedSpot = -1 } else { sc.armedSpot = hit; sc.armedAt = p } }
    else { sc.armedSpot = -1 }
    sc.toDoor = false; if let st = sc.sit, !st.open, f == st.floor, wx > st.door - 40 { sc.goal = -1; sc.tx = st.door - 26; sc.toDoor = true }   // a locked door: go and put an eye to it
    sc.run = isDoubleTap(p) && !sc.sneak; if sc.run { say("Running · everyone will hear", 1.6) }
    let way = scavIsStair(f > sc.pfloor ? sc.pfloor : sc.pfloor - 1) ? "stairs" : "ladder"
    if f > sc.pfloor { say("To the " + way + " first, then up") } else if f < sc.pfloor { say("To the " + way + " first, then down") }
    let m = SKShapeNode(ellipseOf: CGSize(width: 22, height: 6)); m.strokeColor = hex("e0b860", 0.9); m.lineWidth = 1.5; m.position = CGPoint(x: sc.tx, y: scavY(f) + 6); m.zPosition = 3; b.addChild(m)   // where you are going
    m.run(.sequence([.group([.scale(to: 1.6, duration: 0.7), .fadeOut(withDuration: 0.7)]), .removeFromParent()]))
  }
  func scavHit() { guard let sc = scav, let g = game, sc.hitCool <= 0 else { return }; sc.hitCool = 0.8
    if let t = scavCanTake(sc) { sc.hidden = false; sc.px = min(sc.width - 20, max(20, t.x - t.dir * 24)); sc.tx = sc.px; sc.tfloor = sc.pfloor; sc.goal = -1; sc.searching = 0; sc.facing = t.dir; t.taken = 0.5; t.look = false; t.alert = 0; Sound.shared.tap(); say("From behind, without a sound"); hudT = 1; return }
    sc.hidden = false
    if scavShoot(sc, g) { return }
    var best: ScavNPC? = nil; for q in sc.npcs where q.alive && q.hostile && q.floor == sc.pfloor && abs(q.x - sc.px) < 52 { if best == nil || abs(q.x - sc.px) < abs(best!.x - sc.px) { best = q } }
    guard let q = best else { say("Nobody in reach"); return }
    let w = g.armPower(sc.who); var dmg = 1; if w >= 3 { dmg = 2 } else if w >= 2 && !q.chase { dmg = 2 }; if g.s.survivors[sc.who].trait == "strong" { dmg *= 2 }
    q.hp -= dmg; q.stun = 0.3; Sound.shared.thud(); q.chase = true; q.look = false; q.kb = (q.x >= sc.px ? 1 : -1) * (w >= 3 ? 42 : 28); scavBlood(sc, q.x, q.floor, false); if w >= 3 { scavNoise(sc, q.x, q.floor, 240, "step") }   // a bat, or a gun swung as a club, is heard nearby; fists and a knife are not
    if q.hp <= 0 { scavDown(sc, q, false); say(w >= 3 ? "One blow. They are down" : "They are down") } else { say("Hit") }
    hudT = 1 }
  // A shot: aimed at the nearest one in range on this floor. Standing still it nearly always hits; on the move it is a gamble.
  // Rounds found tonight go first, then the ones brought from home. The whole building hears it.
  func scavShoot(_ sc: Scav, _ g: Game) -> Bool {
    let rounds = sc.pack.filter { $0 == "ammo" }.count + (g.s.inv["ammo"] ?? 0); guard rounds > 0 else { return false }
    let gn = g.armOf(sc.who); guard let gd = GUNS[gn] else { return false }
    var t: ScavNPC? = nil; for q in sc.npcs where q.alive && q.hostile && !q.gone && q.taken < 0 && q.floor == sc.pfloor && abs(q.x - sc.px) < gd.range { if t == nil || abs(q.x - sc.px) < abs(t!.x - sc.px) { t = q } }
    if t == nil, sc.npcs.contains(where: { $0.alive && $0.hostile && !$0.gone && $0.floor == sc.pfloor && abs($0.x - sc.px) >= gd.range && abs($0.x - sc.px) < gd.range * 1.8 && abs($0.x - sc.px) > 60 }) { say("Too far for the " + gn + " · get closer"); return true }
    guard let q = t else { return false }
    if let k = sc.pack.firstIndex(of: "ammo") { sc.pack.remove(at: k) } else { g.add("ammo", -1) }
    let dist = abs(q.x - sc.px), moving = abs(sc.tx - sc.px) > 2, still = !moving && !q.chase
    sc.facing = q.x >= sc.px ? 1 : -1; sc.tx = sc.px; sc.goal = -1; sc.searching = 0; sc.hitCool = gn == "rifle" ? 1.3 : 0.7
    var hit: Double = still ? 0.95 : 0.7; if dist > gd.range * 0.6 { hit -= 0.2 }; if gn == "rifle" { hit += 0.05 }; if gn == "rifle" && g.has("scope") { hit += moving ? 0.15 : 0.03 }   // a scope steadies the aim
    Sound.shared.shot(); scavNoise(sc, sc.px, sc.pfloor, g.has("silencer") ? 320 : 900, "shot")   // suppressed: heard in the next room, not the whole building
    if let b = world.childNode(withName: "bld") { let y = scavY(sc.pfloor) + 44; gunFlash(b, CGPoint(x: sc.px + sc.facing * 14, y: y), CGPoint(x: q.x, y: y - 6)) }
    let left = rounds - 1
    if rnd() < hit { q.hp -= gd.dmg; q.stun = 0.4; q.kb = sc.facing * 30; scavBlood(sc, q.x, q.floor, false)
      if q.hp <= 0 { scavDown(sc, q, false); say(left == 0 ? "Down · that was the last round" : "Down · \(left) left") } else { q.chase = true; q.look = false; say("Hit · \(left) left") } }
    else { q.chase = true; q.look = false; say(left == 0 ? "Missed · out of rounds" : "Missed · \(left) left") }
    hudT = 1; return true }
  // Tap a thing in the pack to leave it. Standing at something searched but not emptied, the next thing in it goes into the pack in its place.
  func scavDrop(_ i: Int) { guard let sc = scav, i < sc.pack.count, sc.searching <= 0 else { return }; let it = sc.pack.remove(at: i), nm = (ITEM_NAMES[it] ?? it).lowercased()
    if let sp = sc.spots.first(where: { !$0.body && !$0.hide && $0.opened && $0.floor == sc.pfloor && abs($0.x - sc.px) < 40 && $0.items.contains(where: { $0 != it }) }), let j = sp.items.firstIndex(where: { $0 != it }) {
      let got = sp.items.remove(at: j); sp.items.append(it); sc.pack.append(got); Sound.shared.found(); say("Left the " + nm + ", took " + (ITEM_NAMES[got] ?? got).lowercased()) }
    else { sc.rest.append(it); Sound.shared.tap(); say("Left the " + nm + " here") }
    hudT = 1 }
  func updateScav(_ dt: Double) { guard let sc = scav, let g = game else { return }; let d = CGFloat(dt)
    scavArmGlow(sc); footstepsTick(sc); scavOpenTick(sc)
    if let nw = NOTE_WAIT, sc.loot == -1, !sc.peek, sc.card.count < 2 { NOTE_WAIT = nil; showNote(nw.0, nw.1) }
    if msgT > 0 { msgT -= dt; if msgT <= 0 { hudT = 1 } }
    powerTick(dt, sc); if preview == "areas" { sc.health = 100; sc.time = max(sc.time, 120) }
    if sc.peek || sc.card.count >= 2 || sc.loot != -1 {   // looking through a door, or reading what came of it: the night waits
      if sc.peek, let st = sc.sit { st.peekT += dt; if st.peekT > 9.8 { st.heardAll = true } }
      hudT += dt; if hudT > 0.4 { hudT = 0; ui.removeAllChildren(); taps.removeAll(); drawScavHud() }; return }
    sitTick(sc, d); alarmTick(sc, d); ratsTick(sc, d)
    sc.time -= d; sc.hitCool -= d; sc.glassCd -= d; sc.digT -= d; if sc.throwCd > 0 { sc.throwCd -= d; if sc.throwCd <= 0 { hudT = 1 } }
    scavThrown(sc, d); scavArrivals(sc, d)
    let chased = sc.npcs.contains(where: { $0.alive && $0.chase })
    if sc.climb > 0 { sc.climb -= d; let up = sc.tfloor > sc.pfloor, li = up ? sc.pfloor : sc.pfloor - 1
      if scavIsStair(li) { let u = 1 - max(0, sc.climb) / sc.climbDur, lx = sc.ladders[li]; sc.px = up ? lx - SSPAN + 2 * SSPAN * u : lx + SSPAN - 2 * SSPAN * u; sc.facing = up ? 1 : -1 }
      if sc.climb <= 0 { sc.pfloor += up ? 1 : -1; if scavIsStair(li) { sc.px = up ? sc.ladders[li] + SSPAN : sc.ladders[li] - SSPAN } } }
    else if sc.searching > 0 { sc.searching -= d; if sc.searching <= 0, sc.goal >= 0 { let sp = sc.spots[sc.goal]; sp.opened = true; checkAlarm(sc, sc.goal); scavNote(sc); var got: [String] = []; if !shotMode && !sp.items.isEmpty { sc.loot = sc.goal; LOOT_PIC = (-9, nil); LOOT_SEL = -1; LOOT_INFO = ""; let nd = lootNeeded(); sp.items.sort { nd.contains($0) && !nd.contains($1) }; Sound.shared.buzz(false) }   // what the house is short of shows first   // a player chooses what goes in the pack
        while sc.loot < 0 && !sp.items.isEmpty && sc.pack.count < sc.cap { let it = sp.items.removeFirst(); sc.pack.append(it); got.append((ITEM_NAMES[it] ?? it).lowercased() + (RARE_FINDS.contains(it) || gearDef(it) != nil ? " (rare)" : "")) }
        if let n = sp.node, let par = n.parent { let keep = pen; for (k, it) in sc.pack.suffix(got.count).enumerated() { let ic = SKNode(); ic.position = CGPoint(x: n.position.x - CGFloat(got.count - 1) * 9 + CGFloat(k) * 18, y: n.position.y + 40); ic.zPosition = 9; ic.alpha = 0; par.addChild(ic); pen = ic   // what was found rises out of it, one picture each
            icon(["canned": "food", "raw": "food", "meal": "food", "water": "water", "wood": "wood", "scrap": "scrap", "parts": "parts", "meds": "meds", "bandage": "meds"][it] ?? "parts", 0, 0)
            ic.run(.sequence([.wait(forDuration: Double(k) * 0.12), .group([.fadeIn(withDuration: 0.15), .moveBy(x: 0, y: 26, duration: 1.1)]), .fadeOut(withDuration: 0.4), .removeFromParent()])) }; pen = keep }
        if !got.isEmpty || sc.loot >= 0 { Sound.shared.found() }; if sc.loot < 0 { say(got.isEmpty ? "The pack is full" : "Found: " + got.joined(separator: ", ") + (sp.items.isEmpty ? "" : " · pack full")) }; sc.goal = -1 } }
    else { if abs(sc.px - sc.tx) <= 2 && sc.pfloor == sc.tfloor { sc.run = false }; let load = CGFloat(sc.pack.count) / CGFloat(max(1, sc.cap)), sp: CGFloat = (sc.sneak ? 62 : (sc.run ? 250 : 150)) * d * (1 + sc.speed) * (1 - 0.18 * load)   // a full pack slows you
      var gx = sc.tx; if sc.pfloor != sc.tfloor { let up = sc.tfloor > sc.pfloor, li = up ? sc.pfloor : sc.pfloor - 1; gx = sc.ladders[li] + (scavIsStair(li) ? (up ? -SSPAN : SSPAN) : 0) }
      if abs(sc.px - gx) > 2 { sc.facing = gx > sc.px ? 1 : -1; sc.px += sc.facing * min(sp, abs(gx - sc.px))
        if let st = sc.sit, !st.open, sc.pfloor == st.floor, sc.px > st.door - 24 { sc.px = st.door - 24; sc.tx = sc.px }
        if sc.rubLeft > 0, sc.pfloor == sc.rubF, abs(sc.px - sc.rubX) < 36 { let side: CGFloat = sc.px < sc.rubX ? -1 : 1; sc.px = sc.rubX + side * 36; scavDig(sc, d) }   // stopped at the fall, and digging
        if !sc.sneak {   // a walk is heard; a creep is not. Glass is heard through the whole floor
          sc.noiseT += d; if sc.noiseT > 0.6 { sc.noiseT = 0; scavNoise(sc, sc.px, sc.pfloor, (chased || sc.run ? 260 : 130) * (sc.quiet ? 0.78 : 1), "step"); if sc.run, let bl = world.childNode(withName: "bld") { kickDust(bl, CGPoint(x: sc.px, y: scavY(sc.pfloor) + 5), sc.facing) } }
          sc.creakT -= d; if sc.creakT <= 0 { sc.creakT = 2 + CGFloat(rnd()) * 3   // the boards upstairs give under weight; creeping, much less often
            if sc.pfloor > 0 && rnd() < (sc.sneak ? 0.12 : 0.45) { Sound.shared.creak(); scavNoise(sc, sc.px, sc.pfloor, 170, "step"); scavRing(sc.px, sc.pfloor, 90, "c8b898") } }
          if sc.glassCd <= 0 && sc.glass.contains(where: { $0.1 == sc.pfloor && abs($0.0 - sc.px) < 26 }) { sc.glassCd = 0.55; scavNoise(sc, sc.px, sc.pfloor, 380, "glass"); Sound.shared.glass(); say("Glass underfoot · creep across it") } } }
      else if sc.pfloor != sc.tfloor { let li = sc.tfloor > sc.pfloor ? sc.pfloor : sc.pfloor - 1; sc.climbDur = scavIsStair(li) ? (sc.sneak ? 1.8 : 1.15) : 0.5; sc.climb = sc.climbDur }
      else if sc.toDoor { sc.toDoor = false; if let st = sc.sit, !st.open { sc.peek = true; st.peekT = 0; st.peeked = true; Sound.shared.tap(); hudT = 1 } }
      else if sc.goal >= 0 { let s2 = sc.spots[sc.goal]; if s2.door { sc.goal = -1; sc.reached = true; Sound.shared.knock(); finishScav(false); return } else if s2.hide { sc.hidden = true; sc.goal = -1; hudT = 1 } else if s2.items.isEmpty { say("Empty"); sc.goal = -1 } else if s2.locked && !scavUnlock(sc, s2) { sc.goal = -1 } else { sc.searching = (sc.sneak ? 2.8 : 2.2) + sc.pickT; sc.searchTot = sc.searching; sc.pickT = 0 } } }
    let moving = abs(sc.px - sc.tx) > 2 || sc.pfloor != sc.tfloor
    for q in sc.npcs where q.alive && !q.gone && !q.scene {
      if q.taken >= 0 { q.taken -= d; if q.taken < 0 { scavDown(sc, q, true) }; continue }
      if q.stun > 0 { q.stun -= d; continue }
      if q.kb != 0 { let m = q.kb * min(1, d * 12); q.x = min(sc.width - 20, max(20, q.x + m)); q.kb = abs(q.kb - m) < 0.5 ? 0 : q.kb - m }
      let same = q.floor == sc.pfloor && sc.climb <= 0, dx = sc.px - q.x, dist = abs(dx)
      if !q.hostile { scavFolk(sc, q, same, dist, d); continue }
      var range: CGFloat = (sc.sneak ? 105 : 200) * (sc.quiet ? 0.78 : 1) * (sc.soft ? 0.7 : 1); if sc.sneak && !moving && sc.searching <= 0 { range *= 0.55 }   // keeping low and still: half seen
      if q.dog { range *= 1.3 }
      if q.chase && threatChase(sc, q, same, dx, dist, moving, d) { continue }
      if q.chase { if same && !sc.hidden { q.lost = 0; q.dir = dx > 0 ? 1 : -1; if dist > 24 { q.x += q.dir * 132 * d } else { q.cool -= d; if q.cool <= 0 { q.cool = 1.2; sc.health = clamp(sc.health - Double(5 + sc.place.danger * 2) * (1 - sc.armor), 0, 100); Sound.shared.thud(); scavBlood(sc, sc.px, sc.pfloor, false)
              if !sc.infected && rnd() < 0.15 { sc.infected = true; say("Hit · that one went deep") } else { say("Hit · get clear or hit back") }; hudT = 1
              if sc.armor > 0, rnd() < 0.09, let g = game, g.s.survivors.indices.contains(sc.who), let k = (g.s.survivors[sc.who].gear ?? []).firstIndex(where: { (gearDef($0)?.armor ?? 0) > 0 }) {   // a vest stops so many, and then it is rags
                let lost = g.s.survivors[sc.who].gear?.remove(at: k) ?? "", nm = (gearDef(lost)?.name ?? "vest").lowercased(); sc.armor = g.armor(g.s.survivors[sc.who]); say("The " + nm + " is finished · it took that one and no more", 4); sc.lines.append(ReportLine(text: g.s.survivors[sc.who].name + "'s " + nm + " is finished", tone: 2)) } } } }
        else { q.lost += d; if q.lost > (sc.hidden && dist < 50 && same ? 0.4 : 3.2) { if sc.hidden && dist < 50 && same { sc.hidden = false; say("Found") } else { q.chase = false; q.alert = 0; hudT = 1 } } } }
      else {
        if q.look { q.lookT += d; if scavWalk(sc, q, q.lookX, q.lookF, 66, d) || q.lookT > 9 { q.look = false; q.x0 = max(40, q.x - 160); q.x1 = min(sc.width - 40, q.x + 160) } }   // gone to see what that was; then it keeps watch from there
        else { q.x += q.dir * 38 * d; if q.x < q.x0 { q.dir = 1 }; if q.x > q.x1 { q.dir = -1 } }
        if q.glassT > 0 { q.glassT -= d } else if sc.glass.contains(where: { $0.1 == q.floor && abs($0.0 - q.x) < 20 }) { q.glassT = 0.7; scavRing(q.x, q.floor, 200, "ff9678"); if q.floor == sc.pfloor { Sound.shared.glass() } }   // and it gives them away just the same
        let facingMe = (dx > 0) == (q.dir > 0)
        if same && !sc.hidden && dist < range && (facingMe || dist < 46 || q.dog) { q.alert += d * (sc.sneak ? 1.1 : 3.2) * (q.dog ? 1.8 : 1) } else if !q.look { q.alert = max(0, q.alert - d * 0.4) }
        if q.alert >= 1 { q.chase = true; q.look = false; q.cool = 0.7; q.aimT = 0; say(q.dog ? "A dog has your scent · it is coming" : (q.armed ? "A guard has seen you · get out of his line" : "Someone has seen you · hit back, hide, or run for the door")); Sound.shared.seen(); if !sc.seen { sc.seen = true }; hudT = 1 } } }
    layoutScav(clock); scavPulse(sc, dt); if let b = world.childNode(withName: "bld"), sc.climb <= 0, !sc.hidden { outBreath(dt, b, CGPoint(x: sc.px, y: scavY(sc.pfloor) + 5 - (sc.searching > 0 ? 12 : 0)), sc.facing, sc.npcs.contains(where: { $0.chase && $0.alive })) }
    hudT += dt; if hudT > 0.4 { hudT = 0; ui.removeAllChildren(); taps.removeAll(); drawScavHud() }
    if sc.time < 30 { if sc.time + d >= 30 { say("The sky is going grey · first light soon") }; if let dk = world.childNode(withName: "bld")?.childNode(withName: "dark") { dk.alpha = 0.38 * (1 - 0.45 * (30 - max(0, sc.time)) / 30) } }   // dawn coming: a warning, and the dark thinning
    if sc.health <= 8 { finishScav(true) } else if sc.time <= 0 { say("First light"); finishScav(false) }
    _ = g }
  func finishScav(_ collapsed: Bool) { guard let sc = scav, let g = game else { return }; let nm = g.s.survivors[sc.who].name
    if preview != "" { endPreview(sc, collapsed); return }
    var back: [String] = sc.rest; for sp in sc.spots where !sp.body { var its = sp.items; for t in sp.theirs { if let k = its.firstIndex(of: t) { its.remove(at: k) } }; back += its }   // what the people living here brought with them is not the place's stock
    var got = sc.pack; if collapsed { back += got; got = []; let fatal = sc.health0 < 35; sc.health = fatal ? 0 : 8; if fatal { g.s.flags["killed_\(sc.who)"] = 1 }   // beaten down a second time, already badly hurt: they do not live through the night
      sc.lines.append(ReportLine(text: nm + (fatal ? " went out badly hurt, was beaten down at the " + sc.place.name + " and only just reached the door" : " was beaten down at the " + sc.place.name + " and crawled home with nothing"), tone: 2)) }
    g.s.left[sc.place.id] = back; g.s.flags["refill_" + sc.place.id] = nil; sitLeave(sc, g)
    if !collapsed && sc.npcs.contains(where: { $0.tail && $0.alive && !$0.hostile }) { sc.lines.append(ReportLine(text: "Someone followed " + nm + " home and is waiting outside", tone: 3)); g.s.flags["follower"] = 1 }
    let stolen = sc.spots.filter { $0.owned }.reduce(0) { $0 + max(0, $1.ownedStart - $1.items.count) }   // a swap leaves the count as it was: only taking counts
    if stolen > 0 && !collapsed { for i in g.alive { g.s.survivors[i].morale = clamp(g.s.survivors[i].morale - (i == sc.who ? 14 : 8), 0, 100) }; sc.lines.append(ReportLine(text: nm + " took " + (stolen == 1 ? "something" : "\(stolen) things") + " from the people living at the " + sc.place.name + " · nobody at home says much about it", tone: 2)) }
    let played = Played(got: got, health: sc.health, kills: sc.kills, lines: sc.lines, infected: sc.infected, reached: sc.reached)
    if sc.reached { titleCard("THREE KNOCKS", "a bolt is drawn on the other side of the door", GOLD) } else { titleCard(collapsed ? "CARRIED HOME" : "HOME", nm + (collapsed ? " crawled back from the " + sc.place.name + " with nothing" : " is back from the " + sc.place.name + "  ·  " + (got.isEmpty ? "empty-handed" : (got.count == 1 ? "one thing in the pack" : "\(got.count) things in the pack"))), collapsed ? hex("c9685c") : hex("e0c890")) }
    scav = nil; NOTE_WAIT = nil; SCAV_ARM = -1; msgT = 0; g.endDay(played, live: true); afterNight() }
  // How far up (or down) the flight or the ladder someone is, part way between floors.
  func scavNpcRise(_ sc: Scav, _ q: ScavNPC) -> CGFloat { guard q.climb > 0, !q.dog else { return 0 }
    let up = q.climbUp, li = up ? q.floor : q.floor - 1; guard li >= 0, li < sc.ladders.count else { return 0 }
    let dur: CGFloat = scavIsStair(li) ? 1.3 : 0.7, u = min(1, q.climb / dur); return (up ? 1 : -1) * u * FH }
  // The ground floor's way up is a flight of stairs; higher up it is ladders, as in the web game.
  func scavIsStair(_ li: Int) -> Bool { return li == 0 }
  func scavFlight(_ lx: CGFloat, _ f: Int) { let x0 = lx - SSPAN, x1 = lx + SSPAN, y0 = scavY(f) + 5, y1 = scavY(f + 1) + 5
    q(x1 - 6, y1 - 6, 2 * SSPAN * 0.25, 6, "0c0a09")   // the well in the floor above
    for i in 0..<TREADS { let u0 = CGFloat(i) / CGFloat(TREADS), u1 = CGFloat(i + 1) / CGFloat(TREADS), tx = x0 + (x1 - x0) * u0, tw = (x1 - x0) / CGFloat(TREADS), ty = y0 + (y1 - y0 - 4) * u1
      q(tx - 2, y0 + (y1 - y0 - 4) * u0, 3, ty - (y0 + (y1 - y0 - 4) * u0), "241a12"); q(tx - 3, ty - 3, tw + 6, 3.5, i % 2 == 0 ? "5a4430" : "54402c"); q(tx - 3, ty - 4, tw + 6, 1, "000000", 0.4) }
    poly([(x0 - 6, y0), (x1 - 6, y1 - 2), (x1 + 6, y1 - 2), (x0 + 6, y0)], "32261c")
    let rail = SKShapeNode(path: { let p = CGMutablePath(); p.move(to: CGPoint(x: x0 - 4, y: y0 + 34)); p.addLine(to: CGPoint(x: x1 + 4, y: y1 + 30)); return p }()); rail.strokeColor = hex("4a3828"); rail.lineWidth = 2.6; pen.addChild(rail)
    for i in Swift.stride(from: 0, through: TREADS, by: 4) { let u = CGFloat(i) / CGFloat(TREADS); q(x0 + (x1 - x0) * u - 1, y0 + (y1 - y0 - 4) * u, 2.2, 32, "3a2c20") } }
}
let SSPAN: CGFloat = 72   // half the run of a flight of stairs in a ruin
extension GameScene {
  // Going in: black, then the door opening on the dark inside, a slit of grey that widens, a creak
  func doorIn() { guard !shotMode else { return }; let n = SKNode(); n.zPosition = 900; addChild(n)
    let bk = SKSpriteNode(color: .black, size: CGSize(width: W, height: H)); bk.position = CGPoint(x: W / 2, y: H / 2); n.addChild(bk)
    let slit = SKSpriteNode(color: hex("3a4048"), size: CGSize(width: 2, height: H)); slit.position = CGPoint(x: W * 0.5, y: H / 2); slit.alpha = 0; n.addChild(slit)
    slit.run(.sequence([.wait(forDuration: 0.25), .fadeIn(withDuration: 0.1), .resize(toWidth: W * 1.1, duration: 0.7)]))
    Sound.shared.creak(); n.run(.sequence([.wait(forDuration: 0.75), .fadeOut(withDuration: 0.5), .removeFromParent()])) }
}
