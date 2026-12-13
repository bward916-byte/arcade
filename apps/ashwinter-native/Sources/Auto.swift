import SpriteKit
import UIKit

// The build machine plays the parts a screenshot cannot show: a whole night out, a raid, the walk, every visitor, the wardrobe.
extension GameScene {
  func autoReport() -> String { var out = ""; let was = shotMode; shotMode = true; let snd = Sound.shared.on; Sound.shared.on = false
    for c in CAMPAIGNS { for run in 0..<2 { out += autoScav(c.id, run) } }; out += autoScav("ash", 2)   // run 2 carries a pistol and six rounds
    for c in CAMPAIGNS { out += autoRaid(c.id) }
    out += autoHeld(); out += autoStealth(); out += autoSit()
    out += autoWalk(); out += autoEvents(); out += autoWardrobe(); out += autoJournal()
    Sound.shared.on = snd; shotMode = was; scav = nil; raidS = nil; Game.clear(); return out }
  // The quiet tools, one at a time: from behind, the thing thrown, a walk that is heard and a creep that is not, glass, the street door.
  func autoStealth() -> String { let g = Game.fresh("ash"); game = g; g.s.day = 9
    guard let p = g.places.first(where: { g.reachable($0.id) && $0.id != "relay" }), let i = g.alive.first else { return "stealth: no place\n" }
    g.s.survivors[i].job = "scav"; g.s.survivors[i].dest = p.id; startScav(i); guard let sc = scav else { return "stealth: did not start\n" }
    sc.npcs.removeAll(); sc.glass.removeAll(); sc.arrivals = 0; sc.width = max(sc.width, 1300)
    func run(_ secs: Double) { var t = 0.0; while t < secs && scav != nil { updateScav(0.05); t += 0.05 } }
    let a = ScavNPC(); a.hostile = true; a.x = 400; a.x0 = 395; a.x1 = 900; a.dir = 1; a.wpn = "bat"; sc.npcs.append(a)
    let b = ScavNPC(); b.hostile = true; b.x = 900; b.x0 = 890; b.x1 = 1000; b.dir = 1; sc.npcs.append(b)
    sc.px = 372; sc.tx = 372; sc.sneak = true; let offered = scavCanTake(sc) != nil; scavHit(); run(0.8)
    let body = sc.spots.first(where: { $0.body })
    var out = "stealth take-down: offered \(offered) · down \(!a.alive) · quiet kills \(sc.downs) · body holds [\(body?.items.joined(separator: ",") ?? "no body")]\n"
    sc.facing = 1; scavThrow(); run(0.8)
    out += "stealth throw: landed x \(Int(sc.projX1)) · the other one went to look \(b.look) toward x \(Int(b.lookX)) · seen \(b.chase)\n"
    b.look = false; b.alert = 0; b.chase = false; b.x = 700; b.x0 = 690; b.x1 = 900; b.dir = 1; sc.heard = 0; sc.px = 500; sc.tx = 590; sc.sneak = true; run(1.6)
    let creep = sc.heard; b.look = false; b.alert = 0; b.x = 700; b.x0 = 695; b.dir = 1; sc.px = 540; sc.tx = 660; sc.sneak = false; run(1.0)
    out += "stealth noise: creeping past, heard \(creep) · walking past, heard \(sc.heard) and they turned \(b.look || b.chase)\n"
    b.look = false; b.alert = 0; b.chase = false; b.x = 900; b.x0 = 890; b.x1 = 1000; b.dir = 1; sc.heard = 0; sc.glass = [(600, 0)]; sc.px = 560; sc.tx = 640; sc.sneak = false; sc.health = 100; run(0.9)
    out += "stealth glass: walked over it, heard \(sc.heard) from \(Int(b.x - sc.px)) away\n"
    let before = sc.npcs.count; sc.px = 700; sc.tx = 700; sc.arrivals = 1; sc.arriveT = 0.2; run(0.5)
    out += "stealth street door: \(sc.npcs.count - before) more came in · \(scav == nil ? "night ended early" : "night goes on")\n"
    scav = nil; msgT = 0; return out }
  // The locked room, each of the three ways it can be: walk to the door, look, hear them out, then act.
  func autoSit() -> String { var out = ""
    for kind in ["hostage", "plotters", "wounded"] { let g = Game.fresh("ash"); game = g; g.s.day = 9; g.add("bat")
      guard let p = g.places.first(where: { g.reachable($0.id) && $0.id != "relay" }), let i = g.alive.first else { return "room: no place\n" }
      g.s.survivors[i].job = "scav"; g.s.survivors[i].dest = p.id; startScav(i); guard let sc = scav else { return "room: did not start\n" }
      sc.npcs.removeAll(); sc.glass.removeAll(); sc.arrivals = 0; if let old = sc.sit { sc.width = old.door }; sc.sit = nil; makeSit(sc, p, g, force: kind)
      guard let st = sc.sit else { out += "room \(kind): not made\n"; continue }
      func run(_ secs: Double) { var t = 0.0; while t < secs && scav != nil { updateScav(0.05); t += 0.05 } }
      sc.pfloor = st.floor; sc.tfloor = st.floor; sc.px = st.door - 200; sc.tx = st.door - 26; sc.toDoor = true; sc.sneak = true; run(4.5)
      let peeked = sc.peek; run(10); let heard = st.heardAll; var res = ""
      if kind == "wounded" { sc.pack.append("bandage"); sitGive(false); res = "gave a bandage · pack now [\(sc.pack.joined(separator: ","))]" }
      else { sitKick(); var t = 0.0
        while t < 30 && scav != nil && !st.done { if sc.npcs.contains(where: { $0.alive && $0.hostile && $0.floor == sc.pfloor && abs($0.x - sc.px) < 50 }) { scavHit() }; updateScav(0.05); t += 0.05 }
        let both = st.captors.allSatisfy({ !$0.alive }), tail = kind == "plotters" ? "no raid tonight \(g.s.flags["noRaid"] == g.s.day)" : "pack now [\(sc.pack.joined(separator: ","))]"
        res = "door kicked · both down \(both) in \(Int(t))s · health \(Int(sc.health)) · " + tail }
      out += "room \(kind): walked to the door and looked \(peeked) · heard them out \(heard) · \(res) · done \(st.done) · card \(sc.card.first ?? "none")\n"
      scav = nil; msgT = 0 }
    return out }
  func autoScav(_ camp: String, _ run: Int) -> String { let g = Game.fresh(camp); game = g; g.s.day = 6 + run * 6
    let open = g.places.filter { g.reachable($0.id) && $0.id != "relay" }
    guard let p = (run == 0 ? open.max(by: { $0.floors < $1.floors }) : open.max(by: { $0.danger < $1.danger })), let i = g.alive.first else { return "scav \(camp): no place to go\n" }
    g.s.survivors[i].job = "scav"; g.s.survivors[i].dest = p.id; if run == 1 { g.add("bat") }; if run == 2 { g.add("pistol"); g.add("ammo", 6) }; startScav(i)
    guard let sc = scav else { return "scav \(camp): did not start\n" }
    if run == 2 { for q in sc.npcs where q.hostile { q.chase = true; q.floor = 0; q.x = min(sc.width - 60, 520) } }   // the pistol test: they are already coming, so it has to shoot
    let targets = sc.spots.indices.filter { !sc.spots[$0].hide }; let total = targets.count, hostile = sc.npcs.filter { $0.hostile }.count, folk = sc.npcs.count - hostile
    var ti = 0, t = 0.0, stuck = 0.0, lastX = sc.px, lastF = sc.pfloor, top = 0, back = false, how = "ran out of time in the test"
    while t < 220 {
      if !back { if ti >= targets.count || sc.pack.count >= sc.cap || sc.time < 50 { back = true; sc.goal = -1; sc.searching = 0; sc.tx = 30; sc.tfloor = 0 }
        else if sc.goal != targets[ti] && sc.searching <= 0 { let sp = sc.spots[targets[ti]]; if sp.items.isEmpty { ti += 1; continue }; sc.hidden = false; sc.goal = targets[ti]; sc.tx = sp.x; sc.tfloor = sp.floor } }
      else if sc.pfloor == 0 && sc.px < 60 && sc.climb <= 0 { how = "walked out the door"; finishScav(false); break }
      if sc.npcs.contains(where: { $0.alive && $0.hostile && $0.floor == sc.pfloor && abs($0.x - sc.px) < (run == 2 ? 160 : 50) }) { scavHit() }
      updateScav(0.05); t += 0.05
      if scav == nil { how = sc.health <= 8 ? "beaten down" : "dawn came"; break }
      top = max(top, sc.pfloor)
      if abs(sc.px - lastX) < 0.3 && sc.pfloor == lastF && sc.searching <= 0 && sc.climb <= 0 { stuck += 0.05 } else { stuck = 0 }; lastX = sc.px; lastF = sc.pfloor
      if stuck > 10 { how = "STUCK at x \(Int(sc.px)) floor \(sc.pfloor) going to x \(Int(sc.tx)) floor \(sc.tfloor)"; scav = nil; break } }
    let emptied = targets.filter { sc.spots[$0].items.isEmpty }.count
    let ammoNote = run == 2 ? " · rounds left \((g.s.inv["ammo"] ?? 0) + sc.pack.filter { $0 == "ammo" }.count)/6" : ""
    return "scav \(camp) \(run)\(ammoNote): \(p.name) floors \(sc.floors) width \(Int(sc.width)) · \(folk) peaceful \(hostile) hostile · spots emptied \(emptied)/\(total) · pack \(sc.pack.count)/\(sc.cap) · top floor reached \(top) · health \(Int(sc.health)) · kills \(sc.kills) (quiet \(sc.downs)) · heard \(sc.heard) times · \(sc.infected ? "cut turned · " : "")\(Int(t))s · \(how) · then \(mode)\n" }
  func autoRaid(_ camp: String) -> String { let g = Game.fresh(camp); game = g; g.s.day = 9; g.s.boards = [2, 1, 0]; g.add("canned", 6); g.add("wood", 4)
    let gs = Array(g.alive.prefix(2)); g.pendingRaid = (3, gs); startRaid(); guard let r = raidS else { return "raid \(camp): did not start\n" }
    var t = 0.0
    while raidS != nil && t < 90 { for (k, gi) in r.guards.enumerated() { let mine = r.raiders.first { $0.state < 3 && $0.delay <= 0 && (r.guards.count == 1 || (k == 0) == ($0.side < 0)) } ?? r.raiders.first { $0.state < 3 && $0.delay <= 0 }
        if let q = mine { g.s.survivors[gi].tx = q.state == 2 ? q.x : (q.side < 0 ? 0.06 : 0.94) } }
      updateRaid(0.05); t += 0.05 }
    let hp = gs.map { "\(Int(g.s.survivors[$0].health))" }.joined(separator: "/")
    return "raid \(camp): \(gs.count) on guard · \(Int(t))s · " + (raidS == nil ? "ended" : "NEVER ENDED") + " · took \(r.took) · downed \(r.downed) · through door \(r.broke[0]) window \(r.broke[1]) · guards' health \(hp) · boards now \(g.s.boards) · then \(mode) day \(g.s.day)\n" }
  func autoHeld() -> String { let g = Game.fresh("ash"); game = g; g.s.day = 9; g.s.boards = [3, 3, 0]; let gs = Array(g.alive.prefix(1)); g.pendingRaid = (1, gs); startRaid(); guard let r = raidS else { return "raid held: did not start\n" }
    var t = 0.0; while raidS != nil && t < 90 { updateRaid(0.05); t += 0.05 }
    let how = raidS == nil ? "ended" : "NEVER ENDED"
    return "raid held: 1 raider on 3 boards · \(Int(t))s · " + how + " · took \(r.took) · through door \(r.broke[0]) window \(r.broke[1]) · boards now \(g.s.boards)\n" }
  func autoWalk() -> String { game = Game.fresh("storm"); note = ""; startWalk(); var t = 0.0; walkTX = WALK_LEN - 30
    while mode == .walk && t < 60 { updateWalk(0.05); t += 0.05 }
    return "walk: \(Int(t))s · captions shown \(walkCap)/\(WALK_CAPS.count) · ended in \(mode)\n" }
  func autoEvents() -> String { var out = ""
    for e in EVENTS + MORE_EVENTS { for yes in [true, false] where yes || e.no != "" { let g = Game.fresh("ash"); g.add("parts", 3); g.add("canned", 3); g.add("water", 3); g.s.survivors[0].health = 40; g.s.survivors[1].sick = true; g.add("scrap", 5); g.add("wood", 6); g.add("meds", 1); g.s.built.append("radio"); let n0 = g.s.survivors.count, f0 = g.food
        let m = g.applyEvent(e, yes); out += "event \(e.id) \(yes ? "yes" : "no"): \(m) · people \(n0)>\(g.s.survivors.count) food \(f0)>\(g.food) signal \(g.s.signal)\n" } }
    return out }
  // A few days played by the bot: the journal gets a line a night, and last night's plan is kept for the next.
  func autoJournal() -> String { let g = Game.fresh("ash"); for _ in 0..<5 { g.botDay() }
    let lj = g.alive.map { "\(g.s.survivors[$0].name):\(g.s.flags["lj_\($0)"] ?? 0)/\(g.s.flags["ld_\($0)"] ?? 0)" }.joined(separator: ",")
    return "journal: \((g.s.log ?? []).count) lines after day \(g.s.day) · last: \((g.s.log ?? []).last ?? "none") · last night's plan kept \(lj)\n" }
  func autoWardrobe() -> String { let g = Game.fresh("ash"); game = g; var out = "wardrobe:"
    for gd in GEAR { g.add(gd.id); g.wear(0, gd.id) }
    let v = g.s.survivors[0]; out += " wearing \((v.gear ?? []).joined(separator: ",")) · warmth \(g.warmth(v)) armor \(g.armor(v)) quiet \(g.quiet(v)) mask \(g.masked(v)) · back in the cupboard: \(GEAR.filter { g.has($0.id) }.map { $0.id }.joined(separator: ","))"
    for id in v.gear ?? [] { g.takeOff(0, id) }; out += " · after taking off: worn \((g.s.survivors[0].gear ?? []).count) held \(GEAR.filter { g.has($0.id) }.count)\n"
    for id in ["parka", "helmet", "vest", "boots"] { g.wear(0, id) }; g.s.house["wardrobe"] = nil; g.s.hour = 12; note = ""; sel = 0; go(.wardrobe); return out }
}
