import SpriteKit
import UIKit

// A raid, played: they come at the door and the window; whoever is on guard has to be in the right place.
final class Raider { var x = 0.0; var side = -1.0; var hp = 3; var state = 0; var cool = 0.0; var steal = 0.0; var delay = 0.0; var knock = 0.0; var node: SKNode? }   // state: 0 coming, 1 at the boards, 2 inside, 3 leaving, 4 down
final class Raid { var raiders: [Raider] = []; var guards: [Int] = []; var hold: [Double] = [0, 0]; var broke = [false, false]; var t = 0.0; var took = 0; var sel = 0; var gcool: [Int: Double] = [:]; var downed = 0; var over = false; var hold0: [Double] = [0, 0]; var sprung = false; var h0: [Int: Double] = [:] }

extension GameScene {
  func afterNight() { guard let g = game else { return }
    if g.pendingRaid != nil && !shotMode { startRaid(); return }
    sel = g.alive.first ?? 0; Sound.shared.dawn(); let over = g.s.ended != "" && g.s.report.count < 2; if !over { dawnCards() }; go(over ? .end : .dawn) }
  func startRaid() { guard let g = game, let pr = g.pendingRaid else { return }
    let r = Raid(); r.guards = pr.1; r.sel = pr.1.first ?? 0; r.hold = [3 + Double(g.s.boards[0]) * 3.5, 3 + Double(g.s.boards[1]) * 3.5]; r.hold0 = r.hold   // even an unboarded door and window take a few seconds to force: time to send someone to them
    for k in 0..<pr.0 { let q = Raider(); q.side = (k + g.s.day) % 2 == 0 ? -1 : 1; q.x = q.side < 0 ? -0.16 : 1.16; q.delay = Double(k) * 1.7 + 3.4 + (g.s.flags["dog"] == 1 ? 3 : 0); r.raiders.append(q) }   // the dog hears them first: three more seconds to get to the boards   // the first seconds are only sounds
    for (k, gi) in r.guards.enumerated() { r.h0[gi] = g.s.survivors[gi].health; g.s.survivors[gi].floor = 1; g.s.survivors[gi].tfloor = 1; g.s.survivors[gi].x = 0.4 + 0.12 * Double(k); g.s.survivors[gi].tx = g.s.survivors[gi].x; g.s.survivors[gi].busy = 0; g.s.survivors[gi].doing = "" }
    g.s.hour = 2; raidS = r; msg = ""; go(.raid); if g.s.flags["dog"] == 1 { say("The dog heard them first"); Sound.shared.bark() } else { say("Someone is outside") }; Sound.shared.seen()
    raidDread()
    if !shotMode && g.s.flags["raidCoach"] == nil { g.s.flags["raidCoach"] = 1; run(.sequence([.wait(forDuration: 2.2), .run { [weak self] in if self?.mode == .raid { self?.say("Pick a guard below, then send them to the DOOR or the WINDOW", 5) } }])) }   // the first raid, a word on what to do
    if g.s.flags["raidCard"] == nil { g.s.flags["raidCard"] = 1; titleCard("THEY HAVE FOUND THE HOUSE", "Night \(g.s.day)  ·  \(pr.0)" + (pr.0 == 1 ? " man" : " men") + " outside", hex("e07a5a")) }
  }
  func drawRaid() { drawWorld(); guard let r = raidS, let g = game else { return }
    box(0, 0, W, H, fill: hex("04060c", 0.16), to: world)
    if g.s.camp != "heat" && (g.outdoorTemp(2) < 0 || g.s.weather == "snow") { for side in [-1.0, 1.0] as [CGFloat] { let x0 = side < 0 ? hx - 8 : hx + hw + 8; var k = 0; var fx0: CGFloat = 0; while fx0 < 200 { let fp = SKShapeNode(ellipseOf: CGSize(width: 6, height: 2)); fp.fillColor = hex("5a6070", 0.5); fp.strokeColor = .clear; fp.position = CGPoint(x: x0 + side * fx0, y: fy(1) + 3 + CGFloat(k % 2) * 2.5); world.addChild(fp); fx0 += 11; k += 1 } } }   // their tracks in the snow, coming up to the house from both ends of the street
    for (qi, q) in r.raiders.enumerated() { let n = person(["2a1c1a", "1e2228", "2a2620"][qi % 3], SKINS[(qi * 5 + 1) % 6], "", qi + 5); n.isHidden = true; figs.addChild(n); q.node = n
      let rig = n.childNode(withName: "rig") ?? n, w = SKNode(); w.position = CGPoint(x: 7, y: 30); w.zRotation = -0.9; w.zPosition = 30; rig.addChild(w)   // what each one carries: a pipe, a bat, a machete
      switch qi % 3 { case 0: let p = SKSpriteNode(color: hex("5a5e64"), size: CGSize(width: 2.6, height: 24)); p.anchorPoint = CGPoint(x: 0.5, y: 0); w.addChild(p)
      case 1: let b = SKSpriteNode(color: hex("8a6a44"), size: CGSize(width: 3.4, height: 22)); b.anchorPoint = CGPoint(x: 0.5, y: 0); w.addChild(b)
      default: let h = SKSpriteNode(color: hex("2a2018"), size: CGSize(width: 3, height: 7)); h.anchorPoint = CGPoint(x: 0.5, y: 0); w.addChild(h); let bl = SKSpriteNode(color: hex("a8acb0"), size: CGSize(width: 4, height: 18)); bl.anchorPoint = CGPoint(x: 0.5, y: 0); bl.position = CGPoint(x: 0, y: 7); w.addChild(bl) } }
    for (qi, q) in r.raiders.enumerated() where qi % 2 == 0 { guard let n = q.node else { continue }; let rig = n.childNode(withName: "rig") ?? n   // every other one carries a burning torch: it lights the snow, the wall and the face behind it
      let t = SKNode(); t.position = CGPoint(x: -8, y: 30); t.zRotation = 0.35; t.zPosition = 29; rig.addChild(t)
      let stick = SKSpriteNode(color: hex("4a3020"), size: CGSize(width: 2.4, height: 20)); stick.anchorPoint = CGPoint(x: 0.5, y: 0); t.addChild(stick); let rag = SKSpriteNode(color: hex("3a2a20"), size: CGSize(width: 4, height: 4)); rag.position = CGPoint(x: 0, y: 20); t.addChild(rag)
      flame(-1.5, 21, 5, 11, "ff9a30", qi, to: t); flame(1.5, 21, 4, 9, "ffd060", qi + 1, to: t)
      let gl = SKSpriteNode(texture: glowTex); gl.size = CGSize(width: 150, height: 150); gl.blendMode = .add; gl.position = CGPoint(x: 0, y: 26); t.addChild(gl); gl.run(.repeatForever(.sequence([.fadeAlpha(to: 0.65, duration: 0.18), .fadeAlpha(to: 1, duration: 0.27)]))) }
    drawRaidHud(); layoutRaid(0); _ = g }
  func drawRaidHud() { guard let r = raidS, let g = game else { return }; let L = max(safeL, 12) + 4, R = W - max(safeR, 12) - 4
    box(0, H - 40, W, 40, fill: UIColor(white: 0, alpha: 0.6)); let left = r.raiders.filter { $0.state < 3 }.count
    text("RAID", L, H - 20, 18, RED, align: .left, font: FONTB); text("\(left) at the house", L + 70, H - 20, 13, INK, align: .left, font: FONTR)
    box(0, 0, W, 58, fill: UIColor(white: 0, alpha: 0.62)); var x = L
    let lit = hex("dff0d8")
    for gi in r.guards { let v = g.s.survivors[gi]; button(x, 8, 96, 42, "", on: gi == r.sel) { r.sel = gi; self.hudT = 1 }
      let pf = portrait(gi, 34); pf.position = CGPoint(x: x + 20, y: 29); ui.addChild(pf)
      text(v.name, x + 64, 35, 12, gi == r.sel ? lit : INK); box(x + 41, 17, 46, 5, fill: hex("101113")); box(x + 41, 17, 46 * CGFloat(v.health / 100), 5, fill: hex("d8644e")); box(x + 41, 20.5, 46 * CGFloat(v.health / 100), 1, fill: hex("ffffff", 0.3)); x += 104 }
    // where to stand: the door or the window, each with the boards still on it
    pen = ui; let dx = R - 250, wx = R - 122
    button(dx, 8, 120, 42, "", primary: true) { g.s.survivors[r.sel].tx = 0.06; Sound.shared.tap() }; actIcon("door", dx + 20, 29, ""); text("DOOR", dx + 57, 29, 13, lit)
    for b in 0..<min(3, g.s.boards[0]) { self.box3(dx + 86 + CGFloat(b) * 8, 22, 5, 14, 3, "a8845a") }
    button(wx, 8, 122, 42, "", primary: true) { g.s.survivors[r.sel].tx = 0.94; Sound.shared.tap() }; actIcon("window", wx + 20, 29, ""); text("WINDOW", wx + 63, 29, 12, lit)
    for b in 0..<min(3, g.s.boards[1]) { self.box3(wx + 96 + CGFloat(b) * 8, 22, 5, 14, 3, "a8845a") }
    if msgT > 0 && msg != "" { let l = text(msg, W / 2, H - 62, 14, INK); let bw = l.frame.width + 26; let b = box(W / 2 - bw / 2, H - 76, bw, 28, fill: UIColor(white: 0, alpha: 0.78), r: 8); b.zPosition = 1; l.zPosition = 2 }
  }
  // A blow: the arm goes back and comes down.
  func swing(_ n: SKNode?) { guard let n = n, let a = limb(n, "armR") else { return }; a.removeAction(forKey: "swing")
    a.run(.sequence([.rotate(toAngle: 2.6, duration: 0.09), .rotate(toAngle: -0.5, duration: 0.11), .rotate(toAngle: 0.05, duration: 0.2)]), withKey: "swing")
    limb(n, "foreR")?.run(.sequence([.rotate(toAngle: 0.2, duration: 0.09), .rotate(toAngle: 0.9, duration: 0.11), .rotate(toAngle: 0.16, duration: 0.2)])) }
  // The boards on the door and the window split as they are hit, and hang open once they are through.
  func raidBoards(_ r: Raid) { for o in 0..<2 { let name = "cracks\(o)"; var c = figs.childNode(withName: name)
      if c == nil { let n = SKNode(); n.name = name; n.zPosition = 20; n.position = CGPoint(x: hx + hw * (o == 0 ? 0.035 : 0.965), y: fy(1) + 5); figs.addChild(n); c = n
        for k in 0..<7 { let p = CGMutablePath(); let x0 = CGFloat(k % 3 - 1) * 7, y0 = CGFloat(14 + k * 9); p.move(to: CGPoint(x: x0, y: y0)); p.addLine(to: CGPoint(x: x0 + 5, y: y0 + 4)); p.addLine(to: CGPoint(x: x0 + 2, y: y0 + 9)); p.addLine(to: CGPoint(x: x0 + 8, y: y0 + 13))
          let l = SKShapeNode(path: p); l.name = "c\(k)"; l.strokeColor = hex("0a0806"); l.lineWidth = 1.3; l.isHidden = true; n.addChild(l) }
        let hole = SKSpriteNode(color: hex("05060a"), size: CGSize(width: 18, height: 50)); hole.name = "hole"; hole.anchorPoint = CGPoint(x: 0.5, y: 0); hole.position = CGPoint(x: 0, y: 4); hole.isHidden = true; n.addChild(hole) }
      guard let n = c else { continue }; let dmg = r.hold0[o] > 0 ? 1 - r.hold[o] / r.hold0[o] : (r.broke[o] ? 1 : 0)
      for k in 0..<7 { guard let cn = n.childNode(withName: "c\(k)") else { continue }; let hide = Double(k) >= dmg * 7.5
        if cn.isHidden && !hide { for s in 0..<4 { let sp = SKSpriteNode(color: hex(["a8845a", "8a6a44", "c8a878"][s % 3]), size: CGSize(width: 3.5, height: 1.2)); sp.position = CGPoint(x: 0, y: CGFloat(14 + k * 9)); sp.zRotation = CGFloat(s); n.addChild(sp); let dx = (o == 0 ? 1 : -1) * CGFloat(10 + s * 7)
          sp.run(.sequence([.group([.moveBy(x: dx, y: CGFloat(6 - s * 4), duration: 0.25), .rotate(byAngle: 6, duration: 0.5)]), .moveTo(y: -4, duration: 0.3), .wait(forDuration: 1.5), .fadeOut(withDuration: 0.5), .removeFromParent()])) } }   // splinters thrown off each time a board gives
        cn.isHidden = hide }; n.childNode(withName: "hole")?.isHidden = !r.broke[o] } }
  // The night a raid comes does not start with a fight; it starts with a sound.
  func raidDread() { let d = SKNode(); d.name = "dread"; d.zPosition = 880; addChild(d)
    let bg = SKSpriteNode(color: .black, size: CGSize(width: W, height: H)); bg.position = CGPoint(x: W / 2, y: H / 2); bg.alpha = 0; d.addChild(bg)
    let l = SKLabelNode(fontNamed: FONTB); l.fontSize = 19; l.fontColor = hex("e8e0d0"); l.position = CGPoint(x: W / 2, y: H * 0.3); l.alpha = 0; d.addChild(l)   // below the title card the first raid brings, never across it
    bg.run(.sequence([.fadeAlpha(to: 0.5, duration: 0.5), .wait(forDuration: 2.5), .fadeOut(withDuration: 0.6)]))
    l.run(.sequence([.run { l.text = "Boots on the gravel outside." }, .fadeIn(withDuration: 0.4), .wait(forDuration: 1.1), .fadeOut(withDuration: 0.3), .run { l.text = "Something tries the boards." }, .fadeIn(withDuration: 0.3), .wait(forDuration: 1.1), .fadeOut(withDuration: 0.5)]))
    d.run(.sequence([.wait(forDuration: 0.3), .run { Sound.shared.step() }, .wait(forDuration: 0.35), .run { Sound.shared.step() }, .wait(forDuration: 0.35), .run { Sound.shared.step() }, .wait(forDuration: 0.9), .run { Sound.shared.knock() }, .wait(forDuration: 0.5), .run { Sound.shared.knock(); self.plasterDust(1, 4) }, .wait(forDuration: 1.4), .removeFromParent()])) }
  // A shot inside the house: the flash at the muzzle and a line to where it went.
  func raidShot(_ from: Double, _ to: Double) { let y = fy(1) + 44, x0 = hx + hw * CGFloat(from), x1 = hx + hw * CGFloat(to); gunFlash(world, CGPoint(x: x0 + (x1 > x0 ? 12 : -12), y: y), CGPoint(x: x1, y: y - 4)) }
  func gunFlash(_ parent: SKNode, _ a: CGPoint, _ b: CGPoint) {
    let p = CGMutablePath(); p.move(to: a); p.addLine(to: b); let tr = SKShapeNode(path: p); tr.strokeColor = hex("ffebb4", 0.85); tr.lineWidth = 1.4; tr.zPosition = 40; parent.addChild(tr)
    tr.run(.sequence([.fadeOut(withDuration: 0.14), .removeFromParent()]))
    let m = SKShapeNode(circleOfRadius: 7); m.fillColor = hex("fff2c8"); m.strokeColor = .clear; m.position = a; m.zPosition = 41; m.glowWidth = 6; parent.addChild(m)
    m.run(.sequence([.group([.scale(to: 0.2, duration: 0.09), .fadeOut(withDuration: 0.09)]), .removeFromParent()]))
    let f = SKSpriteNode(color: hex("fff4d8"), size: CGSize(width: W * 2, height: H * 2)); f.position = CGPoint(x: W / 2, y: H / 2); f.alpha = 0.22; f.zPosition = 900; addChild(f)
    f.run(.sequence([.fadeOut(withDuration: 0.12), .removeFromParent()])) }
  func layoutRaid(_ t: Double) { guard let r = raidS else { return }; placeFigures(t); raidBoards(r)
    for (qi, q) in r.raiders.enumerated() where q.state == 4 && figs.childNode(withName: "pool\(qi)") == nil { guard let n = q.node else { continue }   // where one fell, it spreads
      let p = SKShapeNode(ellipseOf: CGSize(width: 20, height: 4)); p.name = "pool\(qi)"; p.fillColor = hex("4a0c08", 0.85); p.strokeColor = .clear; p.position = CGPoint(x: n.position.x + 14, y: fy(1) + 6); p.zPosition = -0.5; p.setScale(0.3); figs.addChild(p); p.run(.scaleX(to: 2.2, duration: 3)) }
    for q in r.raiders { guard let n = q.node else { continue }; n.isHidden = q.delay > 0 || (q.state == 3 && abs(q.x - 0.5) > 0.72)
      n.position = CGPoint(x: hx + hw * CGFloat(q.x), y: fy(1) + 5); n.zRotation = q.state == 4 && heroOf(n) == nil ? CGFloat.pi / 2 : 0
      let sw = q.state == 4 ? 0 : CGFloat(sin(t * (q.state == 1 ? 14 : 9) + q.side)) * 0.45; stride(n, sw, (q.x < 0.5) == (q.state != 3) ? 1 : -1); if q.state == 4 { heroSet(n, "dead") } } }
  func updateRaid(_ dt: Double) { guard let r = raidS, let g = game else { return }
    if msgT > 0 { msgT -= dt; if msgT <= 0 { hudT = 1 } }
    r.t += dt
    for gi in r.guards where g.s.survivors[gi].alive { var v = g.s.survivors[gi]; if abs(v.x - v.tx) > 0.004 { v.x += (v.tx > v.x ? 1 : -1) * min(0.2 * dt, abs(v.tx - v.x)) }; g.s.survivors[gi] = v
      if v.health <= 10 { continue }
      var target: Raider? = nil; let reach = g.armGun(gi) != nil ? 0.3 : 0.08   // with a gun and rounds left, a guard fires across the room
      // with a gun, a guard standing at the door or the window fires through the boards at whoever is forcing them
      for q in r.raiders where q.delay <= 0 && ((q.state == 2 && abs(q.x - v.x) < reach) || (q.state == 1 && reach > 0.2 && abs(q.x - v.x) < 0.14)) { if target == nil || abs(q.x - v.x) < abs(target!.x - v.x) { target = q } }
      guard let q = target else { continue }
      let c = (r.gcool[gi] ?? 0) - dt; r.gcool[gi] = c; if c > 0 { continue }
      if let gn = g.armGun(gi) { r.gcool[gi] = 1.5; g.add("ammo", -1); Sound.shared.shot(); raidShot(v.x, q.x)
        if rnd() < (q.state == 1 ? 0.6 : 0.8) { q.hp -= GUNS[gn]?.dmg ?? 3 } else { say("Missed · \(g.s.inv["ammo"] ?? 0) rounds left") }
        if g.s.inv["ammo"] == nil { say("Out of ammunition") } }
      else { r.gcool[gi] = 0.95; q.hp -= g.armPower(gi) >= 3 ? 2 : 1; Sound.shared.thud(); swing(figs.childNode(withName: "f\(gi)")); if let qn = q.node { qn.run(.sequence([.moveBy(x: (q.x > v.x ? 1 : -1) * 8, y: 0, duration: 0.08), .moveBy(x: (q.x > v.x ? -1 : 1) * 8, y: 0, duration: 0.2)])) } }
      if q.hp <= 0 { q.state = 4; r.downed += 1; say(v.name + " put one down") } else if q.hp == 1 && rnd() < 0.25 { q.state = 3; say("One of them runs") } ; hudT = 1 }
    for q in r.raiders { if q.delay > 0 { q.delay -= dt; continue }; let o = q.side < 0 ? 0 : 1, door = q.side < 0 ? 0.0 : 1.0
      switch q.state {
      case 0: q.x += (door > q.x ? 1 : -1) * 0.13 * dt; if abs(q.x - door) < 0.01 { q.state = 1; Sound.shared.knock() }
      case 1: q.steal += dt; if q.steal > 9 && r.hold[o] > 0 { q.steal = 0; q.state = 3; say("The boards held. One gives up"); hudT = 1 } else if r.hold[o] > 0 { r.hold[o] -= dt; q.knock -= dt; if q.knock <= 0 { q.knock = 0.9; Sound.shared.knock(); raidSplinters(o); if rnd() < 0.3 { plasterDust(1, 3) } } } else { if !r.broke[o] { r.broke[o] = true; say(o == 0 ? "They are through the door" : "They are through the window"); Sound.shared.bad(); hudT = 1; if o == 0 && g.s.built.contains("trap") && !r.sprung { r.sprung = true; q.hp -= 2; Sound.shared.thud(); say("They are through the door · the trap caught the first of them") } }; q.steal = 0; q.state = 2 }   // the door trap: once a raid, it hurts whoever forces the door
      case 2:
        var near = -1; var nd = 9.0; for gi in r.guards where g.s.survivors[gi].alive && g.s.survivors[gi].health > 10 { let d = abs(g.s.survivors[gi].x - q.x); if d < nd { nd = d; near = gi } }
        if near >= 0 && nd < 0.3 { let gx = g.s.survivors[near].x; if nd > 0.045 { q.x += (gx > q.x ? 1 : -1) * 0.11 * dt } else { q.cool -= dt; if q.cool <= 0 { q.cool = 1.0; g.s.survivors[near].health = clamp(g.s.survivors[near].health - 10 * (1 - g.armor(g.s.survivors[near])), 0, 100); Sound.shared.thud(); swing(q.node); hudT = 1 } } }
        else { q.x += (0.5 > q.x ? 1 : -1) * 0.07 * dt; q.steal += dt; if q.steal >= 2 { r.took += 2; q.state = 3; say("They are taking things"); hudT = 1 } }
      case 3: q.x += q.side * 0.2 * dt
      default: break } }
    if r.t > 45 { for q in r.raiders where q.state < 3 { q.state = 3 } }
    layoutRaid(clock); hudT += dt; if hudT > 0.4 { hudT = 0; ui.removeAllChildren(); taps.removeAll(); drawRaidHud() }
    let active = r.raiders.contains { $0.state < 3 || ($0.state == 3 && abs($0.x - 0.5) < 0.7) }
    if !active && !r.over { r.over = true; finishRaid() }
  }
  func finishRaid() { guard let r = raidS, let g = game else { return }
    let took = g.raidLoss(r.took); g.s.kills += r.downed; g.s.flags["raidDay"] = g.s.day + 1; g.s.flags["raidHeld"] = took > 0 ? 0 : 1
    if took > 0 { g.line("Raiders got into the house · \(took) things taken", 2); for i in g.alive { g.s.survivors[i].morale = clamp(g.s.survivors[i].morale - 8, 0, 100) } } else { g.line("They came for the house in the night and were driven off", 1) }
    if r.downed > 0 { g.line("\(r.downed) of them did not leave", 0)   // and what they carried is yours now
      var spoil: [String] = []; for k in 0..<r.downed { let it = ["knife", "canned", "scrap", "ammo", "bandage", "wood"][(g.s.day + k * 3) % 6]; if it == "knife" && g.has("knife") { spoil.append("scrap"); g.add("scrap") } else { spoil.append(it); g.add(it) } }
      g.line("In their pockets: " + spoil.map { (ITEM_NAMES[$0] ?? $0).lowercased() }.joined(separator: ", "), 1) }
    for o in 0..<2 where g.s.boards[o] > 0 && (r.broke[o] || r.hold[o] < 3 + Double(g.s.boards[o]) * 3.5 - 2) { g.s.boards[o] -= 1 }
    for gi in r.guards where g.s.survivors[gi].health <= 10 { let fatal = (r.h0[gi] ?? 100) < 35; if fatal { g.s.survivors[gi].health = 0; g.s.flags["killed_\(gi)"] = 1 }   // already badly hurt when they came: this beating is the last
      g.line(g.s.survivors[gi].name + (fatal ? " stood guard badly hurt and was beaten down at the door" : " was beaten badly at the door"), 2) }
    raidS = nil; g.pendingRaid = nil; msgT = 0; g.finishNight(); sel = g.alive.first ?? 0; Sound.shared.dawn(); let over = g.s.ended != "" && g.s.report.count < 2
    if !over { titleCard(took > 0 ? "THEY GOT IN" : "THE HOUSE HELD", took > 0 ? "\(took) things gone · the boards to mend" : (r.downed > 0 ? "\(r.downed) of them still lying in the street" : "they ran when the door did not give"), took > 0 ? hex("e07a5a") : hex("9ccc8c")); dawnCards() }; go(over ? .end : .dawn)
  }

  // Each blow on the boards: the boards jump, splinters fly in off them and fall, a puff of dust
  func raidSplinters(_ o: Int) { let x = hx + hw * (o == 0 ? 0.03 : 0.97), y = fy(1) + 5 + (o == 0 ? 34 : 40), dir: CGFloat = o == 0 ? 1 : -1
    for i in 0..<5 { let sp = SKSpriteNode(color: hex(["8a6a44", "a8865c", "6a5038"][i % 3]), size: CGSize(width: 3.5, height: 1.2)); sp.position = CGPoint(x: x, y: y + CGFloat(rnd() - 0.5) * 20); sp.zRotation = CGFloat(rnd()) * 3; sp.zPosition = 20; figs.addChild(sp)
      let mx = dir * CGFloat(10 + rnd() * 30), my = CGFloat(rnd()) * 14
      sp.run(.sequence([.group([.moveBy(x: mx, y: my, duration: 0.18), .rotate(byAngle: 4, duration: 0.18)]), .group([.moveBy(x: mx * 0.3, y: -(y - fy(1) - 5) - my, duration: 0.4), .rotate(byAngle: 3, duration: 0.4)]), .wait(forDuration: 1.5), .fadeOut(withDuration: 0.6), .removeFromParent()])) }
    let pf = SKSpriteNode(texture: softTex); pf.size = CGSize(width: 30, height: 30); pf.color = hex("b8ac98"); pf.colorBlendFactor = 1; pf.alpha = 0.5; pf.position = CGPoint(x: x + dir * 8, y: y); pf.zPosition = 20; figs.addChild(pf)
    pf.run(.sequence([.group([.scale(to: 2, duration: 0.6), .fadeOut(withDuration: 0.6), .moveBy(x: dir * 10, y: 6, duration: 0.6)]), .removeFromParent()])) }
}
