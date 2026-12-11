import SpriteKit
import UIKit

// What a night out is made of besides walking and searching: noise and who hears it, the thing thrown down the corridor,
// the quiet way from behind, what the dead have on them, glass underfoot, and whoever else comes in from the street.
extension GameScene {
  // ----- who can be taken from behind: unaware, close, and you at their back (or so close and so calm it makes no difference)
  func scavCanTake(_ sc: Scav) -> ScavNPC? { if sc.climb > 0 { return nil }
    for q in sc.npcs where q.alive && !q.gone && !q.scene && q.hostile && !q.chase && q.taken < 0 && q.floor == sc.pfloor { let dd = abs(q.x - sc.px)
      if dd > (sc.hidden ? 80 : 64) { continue }
      if (sc.px - q.x) * q.dir < 0 || (q.alert < 0.2 && dd < 34) { return q } }
    return nil }
  // ----- someone walking to a place in the building, ladders and all. True when they are there
  func scavWalk(_ sc: Scav, _ q: ScavNPC, _ toX: CGFloat, _ toF: Int, _ speed: CGFloat, _ d: CGFloat) -> Bool {
    var gx = toX; let up = toF > q.floor
    if q.floor != toF { let li = up ? q.floor : q.floor - 1; if li < 0 || li >= sc.ladders.count { return true }; gx = sc.ladders[li] + (scavIsStair(li) && q.climb <= 0 ? (up ? -SSPAN : SSPAN) : 0) }
    if q.climb <= 0 && abs(q.x - gx) > 3 { q.dir = gx > q.x ? 1 : -1; q.x += q.dir * min(speed * d, abs(gx - q.x)); return false }
    if q.floor != toF { let li = up ? q.floor : q.floor - 1, stair = scavIsStair(li), dur: CGFloat = stair ? 1.3 : 0.7; q.climb += d; q.climbUp = up   // the same flight, or the same ladder, the player uses
      if stair { let u = min(1, q.climb / dur), lx = sc.ladders[li]; q.x = up ? lx - SSPAN + 2 * SSPAN * u : lx + SSPAN - 2 * SSPAN * u; q.dir = up ? 1 : -1 }
      if q.climb > dur { q.climb = 0; q.floor += up ? 1 : -1 }; return false }
    return true }
  // ----- a sound, and everyone it reaches. Rain covers a third of it
  func scavNoise(_ sc: Scav, _ x: CGFloat, _ f: Int, _ radius: CGFloat, _ kind: String) { guard let g = game else { return }
    var rad = radius; if g.s.weather == "rain" || g.s.weather == "storm" { rad *= 0.65 }; if g.s.survivors.indices.contains(sc.who) && g.s.survivors[sc.who].quirk == "loud" && kind != "rat" { rad *= 1.25 }   // some people cannot do anything quietly
    if kind != "step" || rad > 200 { scavRing(x, f, rad, kind == "glass" || kind == "scream" ? "ff9678" : "d8d2c4") } else { scavRing(x, f, rad, "8a8478") }
    for q in sc.npcs where q.alive && !q.gone && !q.scene && q.taken < 0 { let dd = abs(q.x - x) + CGFloat(abs(q.floor - f)) * 220; if dd >= rad { continue }
      if q.hostile { if !q.chase { if !q.look { sc.heard += 1 }; q.look = true; q.lookX = x; q.lookF = f; q.lookT = 0; q.alert = max(q.alert, 0.35) } }
      else if rad > 300 { q.scare = true } } }
  func scavRing(_ x: CGFloat, _ f: Int, _ radius: CGFloat, _ c: String) { guard let b = world.childNode(withName: "bld") else { return }
    let r = SKShapeNode(circleOfRadius: min(radius, 300)); r.fillColor = .clear; r.strokeColor = hex(c, 0.55); r.lineWidth = 1.6; r.position = CGPoint(x: x, y: scavY(f) + 36); r.setScale(0.08); r.yScale = 0.03; b.addChild(r)
    r.run(.sequence([.group([.scaleX(to: 1, duration: 0.55), .scaleY(to: 0.42, duration: 0.55), .fadeOut(withDuration: 0.55)]), .removeFromParent()])) }
  // ----- throw something: it clatters down the corridor and whatever hears it goes to look
  func scavThrow() { guard let sc = scav, sc.throwCd <= 0, sc.climb <= 0 else { return }
    if sc.hidden { say("Not from in here"); return }
    var tx = min(sc.width - 30, max(30, sc.px + sc.facing * 320))
    if abs(tx - sc.px) < 140 { sc.facing = -sc.facing; tx = min(sc.width - 30, max(30, sc.px + sc.facing * 320)) }   // a wall in front: the other way
    sc.projX1 = tx; sc.projF = sc.pfloor; sc.projT = 0; sc.throwCd = 6; sc.thrown += 1; Sound.shared.tap(); hudT = 1
    guard let b = world.childNode(withName: "bld") else { return }
    let s = SKSpriteNode(color: hex("b8b2a4"), size: CGSize(width: 4.5, height: 4.5)); s.position = CGPoint(x: sc.px + sc.facing * 10, y: scavY(sc.pfloor) + 52); b.addChild(s)
    let up = SKAction.moveBy(x: 0, y: 34, duration: 0.26), down = SKAction.moveBy(x: 0, y: -80, duration: 0.34); up.timingMode = .easeOut; down.timingMode = .easeIn
    s.run(.sequence([.group([.moveTo(x: tx, duration: 0.6), .sequence([up, down]), .rotate(byAngle: 9, duration: 0.6)]), .wait(forDuration: 1.2), .removeFromParent()])) }
  func scavThrown(_ sc: Scav, _ d: CGFloat) { if sc.projT < 0 { return }; sc.projT += d
    if sc.projT >= 0.6 { sc.projT = -1; scavNoise(sc, sc.projX1, sc.projF, 360, "throw"); Sound.shared.knock() } }
  // ----- somebody else has come for the same shelves: the street door goes, and now there is one more between you and the way out
  func scavArrivals(_ sc: Scav, _ d: CGFloat) { if sc.arrivals <= 0 { return }; sc.arriveT -= d; if sc.arriveT > 0 { return }
    if sc.pfloor == 0 && sc.px < 300 { sc.arriveT = 4; return }
    sc.arrivals -= 1; sc.arriveT = 55 + CGFloat(rnd()) * 30
    let q = ScavNPC(); q.hostile = true; q.hp = sc.place.danger >= 4 ? 3 : 2; q.floor = 0; q.x = 46; q.x0 = 40; q.x1 = min(sc.width - 40, 380); q.dir = 1; q.wpn = rnd() < 0.5 ? "bat" : "knife"; sc.npcs.append(q)
    if let b = world.childNode(withName: "bld") { let n = person("3a2420", SKINS[sc.npcs.count % 6], "", sc.npcs.count + 3); q.node = n
      if let dk = b.childNode(withName: "dark"), let ix = b.children.firstIndex(of: dk) { b.insertChild(n, at: ix) } else { b.addChild(n) } }
    scavRing(12, 0, 300, "ff9678"); Sound.shared.knock(); say("The street door. Someone else has come in"); hudT = 1 }
  // ----- down. What they fought with is still on them, and whatever was in their pockets
  func scavDown(_ sc: Scav, _ q: ScavNPC, _ quiet: Bool) { guard let g = game else { return }
    q.alive = false; q.chase = false; q.look = false; q.taken = -1; sc.kills += 1; if quiet { sc.downs += 1 }; scavBlood(sc, q.x, q.floor, true)
    let nm = g.s.survivors[sc.who].name
    sc.lines.append(ReportLine(text: q.dog ? "A dog went for " + nm + " at the " + sc.place.name + " and did not get up" : (quiet ? nm + " came up behind someone at the " + sc.place.name + " and left them there" : "Someone came at " + nm + " and did not get up"), tone: 2))
    let sp = ScavSpot(); sp.body = true; sp.floor = q.floor; sp.x = q.x; if q.wpn != "" && !g.has(q.wpn) && !sc.pack.contains(q.wpn) { sp.items.append(q.wpn) }
    let pockets = q.armed ? ["ammo", "ammo", "bandage", "canned", "meds"] : ["canned", "water", "bandage", "scrap", "parts", "canned", "water", "meds", "wood"], roll = rnd(), n = q.dog ? 0 : (roll < 0.25 ? 0 : (roll < 0.6 ? 1 : 2))
    for _ in 0..<n { sp.items.append(pockets.randomElement() ?? "scrap") }
    sc.spots.append(sp)
    if let b = world.childNode(withName: "bld") { let node = SKNode(); node.position = CGPoint(x: sp.x, y: scavY(sp.floor) + 5); b.addChild(node); sp.node = node
      let dt = SKShapeNode(circleOfRadius: 4); dt.name = "dot"; dt.fillColor = GOLD; dt.strokeColor = .clear; dt.position = CGPoint(x: 0, y: 26); dt.isHidden = sp.items.isEmpty; node.addChild(dt) }
    hudT = 1 }
  // ----- a blow lands: a few drops, and a stain that stays for the rest of the visit
  func scavBlood(_ sc: Scav, _ x: CGFloat, _ f: Int, _ big: Bool) { guard let b = world.childNode(withName: "bld") else { return }
    let who: SKNode? = (f == sc.pfloor && abs(x - sc.px) < 0.5) ? b.childNode(withName: "me") : sc.npcs.first(where: { $0.floor == f && abs($0.x - x) < 0.5 && !$0.dog })?.node
    if let n = who { figOf(n)?.struck(big) }   // whoever was hit shows it
    let gy = scavY(f) + 5
    let st = SKSpriteNode(color: hex("4a100c"), size: CGSize(width: big ? 30 : 11, height: 2.6)); st.alpha = 0.85; st.position = CGPoint(x: x + CGFloat(rnd() - 0.5) * 20, y: gy + 0.5)
    if let dk = b.childNode(withName: "dark"), let ix = b.children.firstIndex(of: dk) { b.insertChild(st, at: ix) } else { b.addChild(st) }
    for _ in 0..<(big ? 9 : 5) { let dr = SKSpriteNode(color: hex("a81c14"), size: CGSize(width: 2.2, height: 2.2)); dr.position = CGPoint(x: x, y: gy + 44); b.addChild(dr)
      let mx = CGFloat(rnd() - 0.5) * 70, my = CGFloat(rnd()) * 26
      dr.run(.sequence([.group([.moveBy(x: mx, y: my, duration: 0.16), .fadeAlpha(to: 0.8, duration: 0.16)]), .group([.moveBy(x: mx * 0.4, y: -44 - my, duration: 0.3), .fadeOut(withDuration: 0.3)]), .removeFromParent()])) }
    let fl = SKShapeNode(circleOfRadius: 7); fl.fillColor = hex("fff6dc", 0.8); fl.strokeColor = .clear; fl.position = CGPoint(x: x, y: gy + 46); b.addChild(fl)
    fl.run(.sequence([.group([.scale(to: 1.9, duration: 0.12), .fadeOut(withDuration: 0.12)]), .removeFromParent()])) }
  // ----- the people sheltering in a ruin. Most are not dangerous: a few keep their heads and help, most are frozen, a few have come apart.
  // When a fight starts near them, most freeze for a moment and then everyone who can runs for the street.
  func scavFolk(_ sc: Scav, _ q: ScavNPC, _ same: Bool, _ dist: CGFloat, _ d: CGFloat) { guard let g = game else { return }
    if q.flee { if scavWalk(sc, q, 8, 0, 120, d) { q.gone = true; hudT = 1 }; return }
    if q.tail { let gx = sc.px - sc.facing * 34; if q.floor != sc.pfloor && sc.climb <= 0 { q.floor = sc.pfloor; q.x = gx } else if abs(q.x - gx) > 6 { q.x += (gx > q.x ? 1 : -1) * min(125 * d, abs(gx - q.x)) }; return }
    let fight = sc.npcs.contains { $0.alive && $0.hostile && $0.chase && abs($0.x - q.x) < 420 && abs($0.floor - q.floor) <= 1 }
    if fight || q.scare { if q.mind == 1 && q.frz < 2.4 { q.frz += d; return }
      q.flee = true; q.met = true; if q.floor == sc.pfloor && dist < 500 { say("Someone bolts for the street") }; return }
    if q.mind == 2 { q.x += q.dir * 30 * d; if q.x < q.x0 { q.dir = 1 }; if q.x > q.x1 { q.dir = -1 } }
    if !(same && dist < 46 && !q.met) { return }
    q.met = true; hudT = 1
    if q.mind == 0 { let hn = sc.npcs.filter { $0.alive && $0.hostile }.count
      say(hn > 0 ? "\"Take this. There are \(hn) in here you do not want to meet.\"" : "\"Take this. It is quiet in here. For now.\"")
      let food = (g.s.inv["canned"] ?? 0) + (g.s.inv["meal"] ?? 0) + (g.s.inv["raw"] ?? 0)   // they can see when you are starving: then it is food
      if sc.pack.count < sc.cap { sc.pack.append(food <= 2 ? "canned" : ["canned", "water", "bandage"][Int(q.x1) % 3]); Sound.shared.found(); sc.lines.append(ReportLine(text: "Someone sheltering at the " + sc.place.name + " shared what they had", tone: 1)) } }
    else if q.mind == 1 { say(FOLK_LINES[Int(q.x0) % FOLK_LINES.count]) }
    else if q.act == 0 { q.hostile = true; q.chase = true; q.cool = 0.4; q.wpn = ""; say("They come apart and go for you"); Sound.shared.seen() }
    else if q.act == 1 { say("They start screaming. Everyone in the building heard that"); Sound.shared.bad(); scavNoise(sc, q.x, q.floor, 900, "scream"); q.flee = true }
    else { q.tail = true; say("They follow you without a word") } }
}
