import SpriteKit
import UIKit

// A raid, played: they come at the door and the window; whoever is on guard has to be in the right place.
final class Raider { var x = 0.0; var side = -1.0; var hp = 3; var state = 0; var cool = 0.0; var steal = 0.0; var delay = 0.0; var knock = 0.0; var node: SKNode? }   // state: 0 coming, 1 at the boards, 2 inside, 3 leaving, 4 down
final class Raid { var raiders: [Raider] = []; var guards: [Int] = []; var hold: [Double] = [0, 0]; var broke = [false, false]; var t = 0.0; var took = 0; var sel = 0; var gcool: [Int: Double] = [:]; var downed = 0; var over = false }

extension GameScene {
  func afterNight() { guard let g = game else { return }
    if g.pendingRaid != nil && !shotMode { startRaid(); return }
    sel = g.alive.first ?? 0; Sound.shared.dawn(); let over = g.s.ended != "" && g.s.report.count < 2; if !over { dawnCards() }; go(over ? .end : .dawn) }
  func startRaid() { guard let g = game, let pr = g.pendingRaid else { return }
    let r = Raid(); r.guards = pr.1; r.sel = pr.1.first ?? 0; r.hold = [Double(g.s.boards[0]) * 3.5, Double(g.s.boards[1]) * 3.5]
    for k in 0..<pr.0 { let q = Raider(); q.side = (k + g.s.day) % 2 == 0 ? -1 : 1; q.x = q.side < 0 ? -0.16 : 1.16; q.delay = Double(k) * 1.7 + 1; r.raiders.append(q) }
    for (k, gi) in r.guards.enumerated() { g.s.survivors[gi].floor = 1; g.s.survivors[gi].tfloor = 1; g.s.survivors[gi].x = 0.4 + 0.12 * Double(k); g.s.survivors[gi].tx = g.s.survivors[gi].x; g.s.survivors[gi].busy = 0; g.s.survivors[gi].doing = "" }
    g.s.hour = 2; raidS = r; msg = ""; go(.raid); say("Someone is outside"); Sound.shared.seen()
    if g.s.flags["raidCard"] == nil { g.s.flags["raidCard"] = 1; titleCard("THEY HAVE FOUND THE HOUSE", "Night \(g.s.day)  ·  \(pr.0)" + (pr.0 == 1 ? " man" : " men") + " outside", hex("e07a5a")) }
  }
  func drawRaid() { drawWorld(); guard let r = raidS, let g = game else { return }
    box(0, 0, W, H, fill: hex("04060c", 0.16), to: world)
    for (qi, q) in r.raiders.enumerated() { let n = person("2a1c1a", SKINS[(qi * 5 + 1) % 6], "", qi + 5); n.isHidden = true; figs.addChild(n); q.node = n }
    drawRaidHud(); layoutRaid(0); _ = g }
  func drawRaidHud() { guard let r = raidS, let g = game else { return }; let L = max(safeL, 12) + 4, R = W - max(safeR, 12) - 4
    box(0, H - 40, W, 40, fill: UIColor(white: 0, alpha: 0.6)); let left = r.raiders.filter { $0.state < 3 }.count
    text("RAID", L, H - 20, 18, RED, align: .left, font: FONTB); text("\(left) at the house", L + 70, H - 20, 13, INK, align: .left, font: FONTR)
    box(0, 0, W, 58, fill: UIColor(white: 0, alpha: 0.62)); var x = L
    let lit = hex("dff0d8")
    for gi in r.guards { let v = g.s.survivors[gi]; button(x, 8, 96, 42, "", on: gi == r.sel) { r.sel = gi; self.hudT = 1 }
      let pf = portrait(gi, 34); pf.position = CGPoint(x: x + 20, y: 29); ui.addChild(pf)
      text(v.name, x + 64, 35, 12, gi == r.sel ? lit : INK); box(x + 41, 17, 46, 5, fill: hex("101113")); box(x + 41, 17, 46 * CGFloat(v.health / 100), 5, fill: hex("d8644e")); x += 104 }
    // where to stand: the door or the window, each with the boards still on it
    pen = ui; let dx = R - 250, wx = R - 122
    button(dx, 8, 120, 42, "", primary: true) { g.s.survivors[r.sel].tx = 0.06; Sound.shared.tap() }; actIcon("door", dx + 20, 29, ""); text("DOOR", dx + 57, 29, 13, lit)
    for b in 0..<min(3, g.s.boards[0]) { self.q(dx + 86 + CGFloat(b) * 8, 22, 5, 14, "a8845a") }
    button(wx, 8, 122, 42, "", primary: true) { g.s.survivors[r.sel].tx = 0.94; Sound.shared.tap() }; actIcon("window", wx + 20, 29, ""); text("WINDOW", wx + 63, 29, 12, lit)
    for b in 0..<min(3, g.s.boards[1]) { self.q(wx + 96 + CGFloat(b) * 8, 22, 5, 14, "a8845a") }
    if msgT > 0 && msg != "" { let l = text(msg, W / 2, H - 62, 14, INK); let bw = l.frame.width + 26; let b = box(W / 2 - bw / 2, H - 76, bw, 28, fill: UIColor(white: 0, alpha: 0.78), r: 8); b.zPosition = 1; l.zPosition = 2 }
  }
  func layoutRaid(_ t: Double) { guard let r = raidS else { return }; placeFigures(t)
    for q in r.raiders { guard let n = q.node else { continue }; n.isHidden = q.delay > 0 || (q.state == 3 && abs(q.x - 0.5) > 0.72)
      n.position = CGPoint(x: hx + hw * CGFloat(q.x), y: fy(1) + 5); n.zRotation = q.state == 4 ? CGFloat.pi / 2 : 0
      let sw = q.state == 4 ? 0 : CGFloat(sin(t * (q.state == 1 ? 14 : 9) + q.side)) * 0.45; n.childNode(withName: "legL")?.zRotation = sw; n.childNode(withName: "legR")?.zRotation = -sw } }
  func updateRaid(_ dt: Double) { guard let r = raidS, let g = game else { return }
    if msgT > 0 { msgT -= dt; if msgT <= 0 { hudT = 1 } }
    r.t += dt; let best = WEAPON.filter { g.has($0.key) }.map { $0.value }.max() ?? 0
    for gi in r.guards where g.s.survivors[gi].alive { var v = g.s.survivors[gi]; if abs(v.x - v.tx) > 0.004 { v.x += (v.tx > v.x ? 1 : -1) * min(0.2 * dt, abs(v.tx - v.x)) }; g.s.survivors[gi] = v
      if v.health <= 10 { continue }
      var target: Raider? = nil; for q in r.raiders where q.state == 2 && q.delay <= 0 && abs(q.x - v.x) < 0.08 { target = q; break }
      guard let q = target else { continue }
      let c = (r.gcool[gi] ?? 0) - dt; r.gcool[gi] = c; if c > 0 { continue }
      r.gcool[gi] = 0.95; q.hp -= best >= 3 ? 2 : 1; Sound.shared.thud()
      if q.hp <= 0 { q.state = 4; r.downed += 1; say(v.name + " put one down") } else if q.hp == 1 && rnd() < 0.25 { q.state = 3; say("One of them runs") } ; hudT = 1 }
    for q in r.raiders { if q.delay > 0 { q.delay -= dt; continue }; let o = q.side < 0 ? 0 : 1, door = q.side < 0 ? 0.0 : 1.0
      switch q.state {
      case 0: q.x += (door > q.x ? 1 : -1) * 0.13 * dt; if abs(q.x - door) < 0.01 { q.state = 1; Sound.shared.knock() }
      case 1: q.steal += dt; if q.steal > 9 && r.hold[o] > 0 { q.steal = 0; q.state = 3; say("The boards held. One gives up"); hudT = 1 } else if r.hold[o] > 0 { r.hold[o] -= dt; q.knock -= dt; if q.knock <= 0 { q.knock = 0.9; Sound.shared.knock() } } else { if !r.broke[o] { r.broke[o] = true; say(o == 0 ? "They are through the door" : "They are through the window"); Sound.shared.bad(); hudT = 1 }; q.steal = 0; q.state = 2 }
      case 2:
        var near = -1; var nd = 9.0; for gi in r.guards where g.s.survivors[gi].alive && g.s.survivors[gi].health > 10 { let d = abs(g.s.survivors[gi].x - q.x); if d < nd { nd = d; near = gi } }
        if near >= 0 && nd < 0.3 { let gx = g.s.survivors[near].x; if nd > 0.045 { q.x += (gx > q.x ? 1 : -1) * 0.11 * dt } else { q.cool -= dt; if q.cool <= 0 { q.cool = 1.0; g.s.survivors[near].health = clamp(g.s.survivors[near].health - 10 * (1 - g.armor(g.s.survivors[near])), 0, 100); Sound.shared.thud(); hudT = 1 } } }
        else { q.x += (0.5 > q.x ? 1 : -1) * 0.07 * dt; q.steal += dt; if q.steal >= 2 { r.took += 2; q.state = 3; say("They are taking things"); hudT = 1 } }
      case 3: q.x += q.side * 0.2 * dt
      default: break } }
    if r.t > 45 { for q in r.raiders where q.state < 3 { q.state = 3 } }
    layoutRaid(clock); hudT += dt; if hudT > 0.4 { hudT = 0; ui.removeAllChildren(); taps.removeAll(); drawRaidHud() }
    let active = r.raiders.contains { $0.state < 3 || ($0.state == 3 && abs($0.x - 0.5) < 0.7) }
    if !active && !r.over { r.over = true; finishRaid() }
  }
  func finishRaid() { guard let r = raidS, let g = game else { return }
    let took = g.raidLoss(r.took); g.s.kills += r.downed
    if took > 0 { g.line("Raiders got into the house · \(took) things taken", 2); for i in g.alive { g.s.survivors[i].morale = clamp(g.s.survivors[i].morale - 8, 0, 100) } } else { g.line("They came for the house in the night and were driven off", 1) }
    if r.downed > 0 { g.line("\(r.downed) of them did not leave", 0) }
    for o in 0..<2 where g.s.boards[o] > 0 && (r.broke[o] || r.hold[o] < Double(g.s.boards[o]) * 3.5 - 2) { g.s.boards[o] -= 1 }
    for gi in r.guards where g.s.survivors[gi].health <= 10 { g.line(g.s.survivors[gi].name + " was beaten badly at the door", 2) }
    raidS = nil; g.pendingRaid = nil; msgT = 0; g.finishNight(); sel = g.alive.first ?? 0; Sound.shared.dawn(); let over = g.s.ended != "" && g.s.report.count < 2; if !over { dawnCards() }; go(over ? .end : .dawn)
  }
}
