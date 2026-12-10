import SpriteKit
import UIKit

// A night out, played: one building in cross-section, searched by hand.
struct Played { var got: [String]; var health: Double; var kills: Int; var lines: [ReportLine] }
final class ScavSpot { var x: CGFloat = 0; var floor = 0; var items: [String] = []; var hide = false; var node: SKNode? }
final class ScavNPC { var x: CGFloat = 0; var floor = 0; var hostile = false; var hp = 2; var alive = true; var dir: CGFloat = 1; var chase = false; var alert: CGFloat = 0; var cool: CGFloat = 0; var lost: CGFloat = 0; var stun: CGFloat = 0; var x0: CGFloat = 0; var x1: CGFloat = 0; var met = false; var mind = 1; var act = 0; var tail = false; var node: SKNode? }   // mind: 0 calm, 1 stunned, 2 come apart
final class Scav {
  let place: Place; let who: Int
  var floors = 1; var width: CGFloat = 1000; var ladders: [CGFloat] = []; var spots: [ScavSpot] = []; var npcs: [ScavNPC] = []
  var px: CGFloat = 50; var pfloor = 0; var tx: CGFloat = 50; var tfloor = 0; var goal = -1; var searching: CGFloat = 0; var climb: CGFloat = 0
  var hidden = false; var sneak = false; var facing: CGFloat = 1; var hitCool: CGFloat = 0
  var pack: [String] = []; var cap = 7; var health = 100.0; var kills = 0; var time: CGFloat = 150; var rest: [String] = []
  var lines: [ReportLine] = []; var seen = false; var quiet = false; var armor = 0.0
  init(place: Place, who: Int) { self.place = place; self.who = who }
}
let FOLK_LINES = ["\"Take what you need. Leave the rest.\"", "\"I'm only here for my sister's things.\"", "\"Don't go upstairs. Please.\"", "\"Is it like this everywhere?\"", "\"I haven't slept since it happened.\"", "\"There's nothing left in the back. I looked.\""]
let FH: CGFloat = 104

extension GameScene {
  func startScav(_ i: Int) { guard let g = game, let p = g.place(g.s.survivors[i].dest) else { return }
    let sc = Scav(place: p, who: i), v = g.s.survivors[i]; var k = g.s.day * 31; for u in p.id.unicodeScalars { k = (k * 33 + Int(u.value)) % 99991 }
    func r() -> CGFloat { k += 1; return CGFloat(seeded(k)) }
    sc.floors = max(1, min(6, p.floors)); sc.width = min(1900, 760 + CGFloat(p.loot.count) * 70); sc.health = v.health
    sc.quiet = g.quiet(v); sc.armor = g.armor(v)
    sc.cap = 7 + (g.has("backpack") ? 3 : 0) + (v.trait == "runner" ? 1 : 0)
    for f in 0..<(sc.floors - 1) { sc.ladders.append(sc.width * (f % 2 == 0 ? 0.62 + 0.2 * r() : 0.2 + 0.2 * r())) }
    if g.s.left[p.id] == nil { g.s.left[p.id] = (p.loot + p.loot + p.loot).shuffled() }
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
    scav = sc; note = ""; go(.scav); say(p.name + " · search it and get back to the door")
  }
  func person(_ coat: String, _ skin: String, _ label: String) -> SKNode { let n = SKNode()
    for s in [-1, 1] { let leg = SKShapeNode(rect: CGRect(x: -2.5, y: -20, width: 5, height: 20), cornerRadius: 2); leg.fillColor = hex("2e2e36"); leg.strokeColor = .clear; leg.position = CGPoint(x: CGFloat(s) * 3.5, y: 21); leg.name = s < 0 ? "legL" : "legR"; n.addChild(leg) }
    let body = SKShapeNode(rect: CGRect(x: -8, y: 19, width: 16, height: 24), cornerRadius: 5); body.fillColor = hex(coat); body.strokeColor = hex("0c0b0a"); body.lineWidth = 1; n.addChild(body)
    let head = SKShapeNode(circleOfRadius: 7); head.fillColor = hex(skin); head.strokeColor = hex("0c0b0a"); head.lineWidth = 1; head.position = CGPoint(x: 0, y: 50); n.addChild(head)
    var hk = 0; for u in coat.unicodeScalars { hk += Int(u.value) }; dress(n, hex(coat), hex(["3a2a1e", "1a1410", "6b4a2a", "2a2a2a"][hk % 4]), hk)
    let l = SKLabelNode(fontNamed: FONTR); l.name = "tag"; l.fontSize = 10; l.fontColor = INK; l.position = CGPoint(x: 0, y: 62); l.text = label; n.addChild(l); return n }
  func scavY(_ f: Int) -> CGFloat { return 70 + CGFloat(f) * FH }
  func drawScav() { world.removeAllChildren(); figs.removeAllChildren(); guard let sc = scav, let g = game else { return }
    box(0, 0, W, H, fill: hex("07080b"), to: world)
    let b = SKNode(); b.name = "bld"; world.addChild(b)
    box(-400, scavY(0) - 300, sc.width + 800, 300, fill: hex("0d0c0b"), to: b)
    for f in 0..<sc.floors { box(0, scavY(f), sc.width, FH, fill: hex(f % 2 == 0 ? "25262a" : "2a2826"), stroke: hex("050505"), to: b); box(0, scavY(f), sc.width, 5, fill: hex("121110"), to: b)
      var x: CGFloat = 260; var kk = f * 7; while x < sc.width - 80 { box(x, scavY(f) + 5, 3, FH - 5, fill: hex("17171a"), to: b); let ww = 40 + CGFloat(seeded(kk + 40)) * 30; box(x + 60, scavY(f) + 44, ww, 30, fill: hex("11161c"), stroke: hex("0a0a0a"), to: b); kk += 1; x += 250 + CGFloat(seeded(kk)) * 120 } }
    var dk = 0; for u in sc.place.id.unicodeScalars { dk = (dk * 31 + Int(u.value)) % 9973 }
    let wall = [("2c2a30", "26282c"), ("2e2a24", "292622"), ("24292c", "202528"), ("2c2622", "26221e")][dk % 4]
    for f in 0..<sc.floors { box(0, scavY(f) + 5, sc.width, FH * 0.34, fill: hex(f % 2 == 0 ? wall.0 : wall.1, 0.55), to: b); box(0, scavY(f) + 5 + FH * 0.34, sc.width, 2, fill: UIColor(white: 0, alpha: 0.3), to: b)
      var x: CGFloat = 110 + CGFloat(seeded(dk + f)) * 60; var k = dk + f * 13
      while x < sc.width - 70 { if sc.spots.contains(where: { $0.floor == f && abs($0.x - (x + 30)) < 64 }) || sc.ladders.enumerated().contains(where: { ($0.offset == f || $0.offset == f - 1) && abs($0.element - (x + 30)) < 50 }) { k += 1; x += 60; continue }
        let kind = Int(seeded(k) * 7); let y0 = scavY(f) + 5
        switch kind {
        case 0: box(x, y0, 50, 64, fill: hex("3a3026"), stroke: hex("120f0c"), to: b); for s in 1...3 { box(x + 2, y0 + CGFloat(s) * 16, 46, 2, fill: hex("120f0c"), to: b); for c in 0..<4 { if seeded(k + s * 5 + c) > 0.45 { box(x + 5 + CGFloat(c) * 11, y0 + CGFloat(s) * 16 - 11, 7, 10, fill: hex(["6a4a3a", "4a5a4a", "5a5a6a"][(k + c) % 3]), to: b) } } }   // shelving, half emptied
        case 1: box(x, y0 + 22, 62, 4, fill: hex("4a3c2c"), to: b); box(x + 4, y0, 4, 22, fill: hex("3a2e22"), to: b); box(x + 54, y0, 4, 22, fill: hex("3a2e22"), to: b)   // a table
        case 2: box(x, y0, 68, 12, fill: hex("3c3a40"), stroke: hex("121214"), r: 2, to: b); box(x, y0 + 12, 68, 8, fill: hex("5a5650"), r: 3, to: b); box(x, y0 + 12, 16, 12, fill: hex("8a8478"), r: 3, to: b)   // a bed
        case 3: for c in 0..<3 { box(x + CGFloat(c % 2) * 24, y0 + CGFloat(c / 2) * 22, 22, 22, fill: hex("4c3e2a"), stroke: hex("161208"), to: b) }   // crates
        case 4: let br = SKShapeNode(ellipseOf: CGSize(width: 24, height: 34)); br.fillColor = hex("3a3e44"); br.strokeColor = hex("101214"); br.position = CGPoint(x: x + 12, y: y0 + 17); b.addChild(br)   // a drum
        case 5: box(x, y0 + 50, 30, 38, fill: hex(["5a3a34", "3a4a5a", "56563a"][k % 3], 0.7), stroke: hex("0c0c0c"), to: b)   // a poster
        default: for c in 0..<5 { let rb = SKShapeNode(circleOfRadius: 3 + CGFloat(seeded(k + c)) * 5); rb.fillColor = hex("38342e"); rb.strokeColor = .clear; rb.position = CGPoint(x: x + CGFloat(c) * 9, y: y0 + 3); b.addChild(rb) } }   // rubble
        k += 1; x += 130 + CGFloat(seeded(k + 50)) * 150 } }
    text(sc.place.name.uppercased(), 120, scavY(0) + FH - 14, 11, hex("8a8478", 0.7), align: .left, to: b)
    box(-6, scavY(0), 8, 64, fill: hex("5a4630"), to: b); text("door", 4, scavY(0) + 76, 10, GOLD, font: FONTR, to: b)
    for (f, lx) in sc.ladders.enumerated() { box(lx - 9, scavY(f) + 5, 2, FH, fill: hex("7a6a50"), to: b); box(lx + 7, scavY(f) + 5, 2, FH, fill: hex("7a6a50"), to: b); var y = scavY(f) + 14; while y < scavY(f + 1) { box(lx - 9, y, 18, 2, fill: hex("7a6a50"), to: b); y += 13 } }
    for sp in sc.spots { let n = SKNode(); n.position = CGPoint(x: sp.x, y: scavY(sp.floor) + 5); b.addChild(n); sp.node = n
      if sp.hide { box(-17, 0, 34, 66, fill: hex("1a1512"), stroke: hex("3a3028"), r: 2, to: n); text("hide", 0, 76, 9.5, hex("8a8478"), font: FONTR, to: n) }
      else { box(-22, 0, 44, 36, fill: hex("4a3e30"), stroke: hex("14110e"), r: 3, to: n); box(-22, 16, 44, 2, fill: hex("14110e"), to: n); let d = SKShapeNode(circleOfRadius: 4); d.name = "dot"; d.fillColor = GOLD; d.strokeColor = .clear; d.position = CGPoint(x: 0, y: 48); d.isHidden = sp.items.isEmpty; n.addChild(d) } }
    for q in sc.npcs { let n = person(q.hostile ? "3a2420" : "4a4a44", "b89878", ""); b.addChild(n); q.node = n }
    let v = g.s.survivors[sc.who], me = person(v.coat, "c9a07a", v.name); me.name = "me"; b.addChild(me)
    layoutScav(0); drawScavHud()
  }
  func drawScavHud() { guard let sc = scav else { return }; let L = max(safeL, 12) + 4, R = W - max(safeR, 12) - 4
    box(0, H - 40, W, 40, fill: UIColor(white: 0, alpha: 0.6)); text(sc.place.name.uppercased(), L, H - 20, 16, INK, align: .left, font: FONTB)
    text("dawn", L + 190, H - 20, 11, DIM, align: .left, font: FONTR); box(L + 222, H - 24, 110, 7, fill: hex("101113")); box(L + 222, H - 24, 110 * max(0, sc.time / 150), 7, fill: sc.time < 30 ? RED : hex("6a9ad0"))
    text("health", L + 350, H - 20, 11, DIM, align: .left, font: FONTR); box(L + 390, H - 24, 90, 7, fill: hex("101113")); box(L + 390, H - 24, 90 * CGFloat(sc.health / 100), 7, fill: hex("d8644e"))
    text("pack \(sc.pack.count)/\(sc.cap)", R, H - 20, 14, sc.pack.count >= sc.cap ? GOLD : INK, align: .right)
    box(0, 0, W, 56, fill: UIColor(white: 0, alpha: 0.6))
    button(L, 8, 84, 40, sc.sneak ? "SNEAKING" : "SNEAK", on: sc.sneak, size: 13) { sc.sneak.toggle(); self.hudT = 1 }
    let near = sc.npcs.contains { $0.alive && $0.hostile && $0.floor == sc.pfloor && abs($0.x - sc.px) < 50 }
    button(L + 92, 8, 70, 40, "HIT", primary: near, size: 14) { self.scavHit() }
    if sc.pfloor == 0 && sc.px < 90 { button(R - 120, 8, 120, 40, "LEAVE", primary: true, size: 14) { self.finishScav(false) } } else { text("the door is at the far left, ground floor", R, 28, 11, DIM, align: .right, font: FONTR) }
    var names: [String] = []; for k in sc.pack { names.append((ITEM_NAMES[k] ?? k).lowercased()) }; text(names.joined(separator: " · "), L + 176, 28, 11, hex("c8c2b6"), align: .left, font: FONTR, width: 0)
    if sc.hidden { text("HIDDEN", W / 2, H - 58, 13, GREEN) } else if sc.npcs.contains(where: { $0.alive && $0.chase }) { text("SEEN", W / 2, H - 58, 15, RED, font: FONTB) }
    if msgT > 0 && msg != "" { let l = text(msg, W / 2, H - 82, 13, INK, font: FONTR); let bw = l.frame.width + 24; let bb = box(W / 2 - bw / 2, H - 95, bw, 26, fill: UIColor(white: 0, alpha: 0.78), r: 8); bb.zPosition = 1; l.zPosition = 2 }
  }
  func layoutScav(_ t: Double) { guard let sc = scav, let b = world.childNode(withName: "bld") else { return }
    let cx = min(max(sc.px - W / 2, -60), max(-60, sc.width - W + 60)), cy = max(0, scavY(sc.pfloor) - H * 0.34)
    b.position = CGPoint(x: -cx, y: -cy)
    if let me = b.childNode(withName: "me") { var my = scavY(sc.pfloor) + 5; if sc.climb > 0 { let up: CGFloat = sc.tfloor > sc.pfloor ? 1 : -1; my += (1 - sc.climb / 0.5) * FH * up }; me.position = CGPoint(x: sc.px, y: my); me.alpha = sc.hidden ? 0.35 : 1
      let moving = abs(sc.px - sc.tx) > 2 && sc.searching <= 0, sw = moving ? CGFloat(sin(t * (sc.sneak ? 6 : 11))) * 0.5 : 0; me.childNode(withName: "legL")?.zRotation = sw; me.childNode(withName: "legR")?.zRotation = -sw; me.yScale = sc.sneak ? 0.86 : 1
      if let l = me.childNode(withName: "tag") as? SKLabelNode { l.text = sc.searching > 0 ? "searching" : "" } }
    for q in sc.npcs { guard let n = q.node else { continue }; n.isHidden = !q.alive; let jit: CGFloat = (!q.hostile && q.mind == 1 && !q.tail) ? CGFloat(sin(t * 38 + Double(q.x0))) * 1.1 : 0; n.position = CGPoint(x: q.x + jit, y: scavY(q.floor) + 5); n.alpha = q.floor == sc.pfloor ? 1 : 0.3
      let sw = q.stun > 0 ? 0 : CGFloat(sin(t * (q.chase ? 12 : 5) + Double(q.x0))) * (q.hostile ? 0.45 : 0.08); n.childNode(withName: "legL")?.zRotation = sw; n.childNode(withName: "legR")?.zRotation = -sw
      if let l = n.childNode(withName: "tag") as? SKLabelNode { l.text = q.chase ? "!" : (q.alert > 0.3 ? "?" : ""); l.fontColor = q.chase ? RED : GOLD; l.fontSize = 16 } }
    for sp in sc.spots where !sp.hide { sp.node?.childNode(withName: "dot")?.isHidden = sp.items.isEmpty }
  }
  func scavTap(_ p: CGPoint) { guard let sc = scav, let b = world.childNode(withName: "bld"), p.y > 60, p.y < H - 44 else { return }
    let wx = p.x - b.position.x, wy = p.y - b.position.y; let f = min(sc.floors - 1, max(0, Int((wy - 70) / FH)))
    sc.hidden = false; sc.goal = -1; sc.searching = 0; sc.tfloor = f; sc.tx = min(sc.width - 20, max(20, wx))
    for (k, sp) in sc.spots.enumerated() where sp.floor == f && abs(sp.x - wx) < 36 { sc.goal = k; sc.tx = sp.x }
    if f > sc.pfloor { say("To the ladder first, then up") } else if f < sc.pfloor { say("To the ladder first, then down") }
  }
  func scavHit() { guard let sc = scav, let g = game, sc.hitCool <= 0 else { return }; sc.hitCool = 0.8; sc.hidden = false
    var best: ScavNPC? = nil; for q in sc.npcs where q.alive && q.hostile && q.floor == sc.pfloor && abs(q.x - sc.px) < 52 { if best == nil || abs(q.x - sc.px) < abs(best!.x - sc.px) { best = q } }
    guard let q = best else { say("Nobody in reach"); return }
    let w = WEAPON.filter { g.has($0.key) }.map { $0.value }.max() ?? 0; var dmg = 1; if w >= 3 { dmg = 2 } else if w >= 2 && !q.chase { dmg = 2 }
    q.hp -= dmg; q.stun = 0.3; Sound.shared.thud(); q.chase = true
    if q.hp <= 0 { q.alive = false; sc.kills += 1; say(w >= 3 ? "One blow. They are down" : "They are down"); sc.lines.append(ReportLine(text: "Someone came at " + g.s.survivors[sc.who].name + " and did not get up", tone: 2)) } else { say("Hit") }
    hudT = 1 }
  func updateScav(_ dt: Double) { guard let sc = scav, let g = game else { return }; let d = CGFloat(dt)
    if msgT > 0 { msgT -= dt; if msgT <= 0 { hudT = 1 } }
    sc.time -= d; sc.hitCool -= d
    if sc.climb > 0 { sc.climb -= d; if sc.climb <= 0 { sc.pfloor += sc.tfloor > sc.pfloor ? 1 : -1 } }
    else if sc.searching > 0 { sc.searching -= d; if sc.searching <= 0, sc.goal >= 0 { let sp = sc.spots[sc.goal]; var got: [String] = []; while !sp.items.isEmpty && sc.pack.count < sc.cap { let it = sp.items.removeFirst(); sc.pack.append(it); got.append((ITEM_NAMES[it] ?? it).lowercased()) }
        if !got.isEmpty { Sound.shared.found() }; say(got.isEmpty ? "The pack is full" : "Found: " + got.joined(separator: ", ") + (sp.items.isEmpty ? "" : " · pack full")); sc.goal = -1 } }
    else { let sp: CGFloat = (sc.sneak ? 62 : 150) * d
      var gx = sc.tx; if sc.pfloor != sc.tfloor { gx = sc.ladders[sc.tfloor > sc.pfloor ? sc.pfloor : sc.pfloor - 1] }
      if abs(sc.px - gx) > 2 { sc.facing = gx > sc.px ? 1 : -1; sc.px += sc.facing * min(sp, abs(gx - sc.px)) }
      else if sc.pfloor != sc.tfloor { sc.climb = 0.5 }
      else if sc.goal >= 0 { let s2 = sc.spots[sc.goal]; if s2.hide { sc.hidden = true; sc.goal = -1; hudT = 1 } else if s2.items.isEmpty { say("Empty"); sc.goal = -1 } else { sc.searching = sc.sneak ? 2.8 : 2.2 } } }
    let moving = abs(sc.px - sc.tx) > 2 || sc.pfloor != sc.tfloor
    for q in sc.npcs where q.alive { if q.stun > 0 { q.stun -= d; continue }
      let same = q.floor == sc.pfloor && sc.climb <= 0, dx = sc.px - q.x, dist = abs(dx)
      if !q.hostile {   // most people in a ruin are not dangerous: a few keep their heads and help, most are frozen, a few have come apart
        if q.tail { let gx = sc.px - sc.facing * 34; if q.floor != sc.pfloor && sc.climb <= 0 { q.floor = sc.pfloor; q.x = gx } else if abs(q.x - gx) > 6 { q.x += (gx > q.x ? 1 : -1) * min(125 * d, abs(gx - q.x)) }; continue }
        if q.mind == 2 { q.x += q.dir * 30 * d; if q.x < q.x0 { q.dir = 1 }; if q.x > q.x1 { q.dir = -1 } }
        if same && dist < 46 && !q.met { q.met = true; hudT = 1
          if q.mind == 0 { let hn = sc.npcs.filter { $0.alive && $0.hostile }.count; say(hn > 0 ? "\"Take this. There are \(hn) in here you do not want to meet.\"" : "\"Take this. It is quiet in here. For now.\""); if sc.pack.count < sc.cap { sc.pack.append(["canned", "water", "bandage"][Int(q.x1) % 3]); Sound.shared.found(); sc.lines.append(ReportLine(text: "Someone sheltering at the " + sc.place.name + " shared what they had", tone: 1)) } }
          else if q.mind == 1 { say(FOLK_LINES[Int(q.x0) % FOLK_LINES.count]) }
          else if q.act == 0 { q.hostile = true; q.chase = true; q.cool = 0.4; say("They come apart and go for you"); Sound.shared.seen() }
          else if q.act == 1 { say("They start screaming. Everyone in the building heard that"); Sound.shared.bad(); for z in sc.npcs where z.alive && z.hostile && abs(z.floor - q.floor) <= 1 { z.alert = 1; if z.floor == sc.pfloor { z.chase = true; z.cool = 0.3 } else { z.floor = q.floor; z.chase = true; z.cool = 0.6 } } }
          else { q.tail = true; say("They follow you without a word") } }
        continue }
      let facingMe = (dx > 0) == (q.dir > 0), range: CGFloat = (sc.sneak ? 105 : 200) * (sc.quiet ? 0.78 : 1)
      if q.chase { if same && !sc.hidden { q.lost = 0; q.dir = dx > 0 ? 1 : -1; if dist > 24 { q.x += q.dir * 132 * d } else { q.cool -= d; if q.cool <= 0 { q.cool = 1.2; sc.health = clamp(sc.health - Double(5 + sc.place.danger * 2) * (1 - sc.armor), 0, 100); Sound.shared.thud(); say("Hit · get clear or hit back"); hudT = 1 } } }
        else { q.lost += d; if q.lost > (sc.hidden && dist < 50 && same ? 0.4 : 3.2) { if sc.hidden && dist < 50 && same { sc.hidden = false; say("Found") } else { q.chase = false; q.alert = 0; hudT = 1 } } } }
      else { q.x += q.dir * 38 * d; if q.x < q.x0 { q.dir = 1 }; if q.x > q.x1 { q.dir = -1 }
        if same && !sc.hidden && dist < range && (facingMe || dist < 46) { q.alert += d * (sc.sneak ? 1.1 : 3.2) } else if same && !sc.hidden && moving && !sc.sneak && dist < 250 { q.alert += d * 0.5 } else { q.alert = max(0, q.alert - d * 0.4) }
        if q.alert >= 1 { q.chase = true; q.cool = 0.7; say("Someone has seen you · hit back, hide, or run for the door"); Sound.shared.seen(); if !sc.seen { sc.seen = true }; hudT = 1 } } }
    layoutScav(clock)
    hudT += dt; if hudT > 0.4 { hudT = 0; ui.removeAllChildren(); taps.removeAll(); drawScavHud() }
    if sc.health <= 8 { finishScav(true) } else if sc.time <= 0 { say("First light"); finishScav(false) }
    _ = g }
  func finishScav(_ collapsed: Bool) { guard let sc = scav, let g = game else { return }; let nm = g.s.survivors[sc.who].name
    var back: [String] = sc.rest; for sp in sc.spots { back += sp.items }
    var got = sc.pack; if collapsed { back += got; got = []; sc.health = 8; sc.lines.append(ReportLine(text: nm + " was beaten down at the " + sc.place.name + " and crawled home with nothing", tone: 2)) }
    g.s.left[sc.place.id] = back
    if !collapsed && sc.npcs.contains(where: { $0.tail && $0.alive && !$0.hostile }) { sc.lines.append(ReportLine(text: "Someone followed " + nm + " home and is waiting outside", tone: 3)); g.s.flags["follower"] = 1 }
    let played = Played(got: got, health: sc.health, kills: sc.kills, lines: sc.lines)
    scav = nil; msgT = 0; g.endDay(played, live: true); afterNight() }
}
