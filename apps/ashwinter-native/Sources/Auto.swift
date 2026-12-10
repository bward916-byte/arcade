import SpriteKit
import UIKit

// The build machine plays the parts a screenshot cannot show: a whole night out, a raid, the walk, every visitor, the wardrobe.
extension GameScene {
  func autoReport() -> String { var out = ""; let was = shotMode; shotMode = true; let snd = Sound.shared.on; Sound.shared.on = false
    for c in CAMPAIGNS { for run in 0..<2 { out += autoScav(c.id, run) } }
    for c in CAMPAIGNS { out += autoRaid(c.id) }
    out += autoHeld()
    out += autoWalk(); out += autoEvents(); out += autoWardrobe()
    Sound.shared.on = snd; shotMode = was; scav = nil; raidS = nil; Game.clear(); return out }
  func autoScav(_ camp: String, _ run: Int) -> String { let g = Game.fresh(camp); game = g; g.s.day = 6 + run * 6
    let open = g.places.filter { g.reachable($0.id) && $0.id != "relay" }
    guard let p = (run == 0 ? open.max(by: { $0.floors < $1.floors }) : open.max(by: { $0.danger < $1.danger })), let i = g.alive.first else { return "scav \(camp): no place to go\n" }
    g.s.survivors[i].job = "scav"; g.s.survivors[i].dest = p.id; if run == 1 { g.add("bat") }; startScav(i)
    guard let sc = scav else { return "scav \(camp): did not start\n" }
    let targets = sc.spots.indices.filter { !sc.spots[$0].hide }; let total = targets.count, hostile = sc.npcs.filter { $0.hostile }.count, folk = sc.npcs.count - hostile
    var ti = 0, t = 0.0, stuck = 0.0, lastX = sc.px, lastF = sc.pfloor, top = 0, back = false, how = "ran out of time in the test"
    while t < 220 {
      if !back { if ti >= targets.count || sc.pack.count >= sc.cap || sc.time < 50 { back = true; sc.goal = -1; sc.searching = 0; sc.tx = 30; sc.tfloor = 0 }
        else if sc.goal != targets[ti] && sc.searching <= 0 { let sp = sc.spots[targets[ti]]; if sp.items.isEmpty { ti += 1; continue }; sc.hidden = false; sc.goal = targets[ti]; sc.tx = sp.x; sc.tfloor = sp.floor } }
      else if sc.pfloor == 0 && sc.px < 60 && sc.climb <= 0 { how = "walked out the door"; finishScav(false); break }
      if sc.npcs.contains(where: { $0.alive && $0.hostile && $0.floor == sc.pfloor && abs($0.x - sc.px) < 50 }) { scavHit() }
      updateScav(0.05); t += 0.05
      if scav == nil { how = sc.health <= 8 ? "beaten down" : "dawn came"; break }
      top = max(top, sc.pfloor)
      if abs(sc.px - lastX) < 0.3 && sc.pfloor == lastF && sc.searching <= 0 && sc.climb <= 0 { stuck += 0.05 } else { stuck = 0 }; lastX = sc.px; lastF = sc.pfloor
      if stuck > 10 { how = "STUCK at x \(Int(sc.px)) floor \(sc.pfloor) going to x \(Int(sc.tx)) floor \(sc.tfloor)"; scav = nil; break } }
    let emptied = targets.filter { sc.spots[$0].items.isEmpty }.count
    return "scav \(camp) \(run): \(p.name) floors \(sc.floors) width \(Int(sc.width)) · \(folk) peaceful \(hostile) hostile · spots emptied \(emptied)/\(total) · pack \(sc.pack.count)/\(sc.cap) · top floor reached \(top) · health \(Int(sc.health)) · kills \(sc.kills) · \(Int(t))s · \(how) · then \(mode)\n" }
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
    for e in EVENTS { for yes in [true, false] where yes || e.no != "" { let g = Game.fresh("ash"); g.add("scrap", 5); g.add("wood", 6); g.add("meds", 1); g.s.built.append("radio"); let n0 = g.s.survivors.count, f0 = g.food
        let m = g.applyEvent(e, yes); out += "event \(e.id) \(yes ? "yes" : "no"): \(m) · people \(n0)>\(g.s.survivors.count) food \(f0)>\(g.food) signal \(g.s.signal)\n" } }
    return out }
  func autoWardrobe() -> String { let g = Game.fresh("ash"); game = g; var out = "wardrobe:"
    for gd in GEAR { g.add(gd.id); g.wear(0, gd.id) }
    let v = g.s.survivors[0]; out += " wearing \((v.gear ?? []).joined(separator: ",")) · warmth \(g.warmth(v)) armor \(g.armor(v)) quiet \(g.quiet(v)) mask \(g.masked(v)) · back in the cupboard: \(GEAR.filter { g.has($0.id) }.map { $0.id }.joined(separator: ","))"
    for id in v.gear ?? [] { g.takeOff(0, id) }; out += " · after taking off: worn \((g.s.survivors[0].gear ?? []).count) held \(GEAR.filter { g.has($0.id) }.count)\n"
    for id in ["parka", "helmet", "vest", "boots"] { g.wear(0, id) }; g.s.house["wardrobe"] = nil; g.s.hour = 12; note = ""; sel = 0; go(.wardrobe); return out }
}
