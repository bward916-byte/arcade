import SpriteKit
import UIKit

// What came down when the house was hit: piles of brick, plaster and timber across the floor. Nothing is under them; they are in the
// way, and whatever lies past one cannot be reached until it is dug out. By hand it is slow, with a shovel quick. The pile goes down
// as it is worked, a third at a time, and says how far along it is.
let RUBBLE_STAGES = 12

extension Game {
  func rubbleLeft(_ id: String) -> Int { return max(0, RUBBLE_STAGES - (s.flags["rub_" + id] ?? 0)) }
  func digHours() -> Double { return (has("shovel") ? 1.35 : 3.6) / Double(RUBBLE_STAGES) }
  // The pile, if any, lying between a place and whoever is going to it: from where they stand if they are on that floor, from the foot
  // of the ladder or the head of the stairs if they are not.
  func rubbleBefore(_ sp: Spot, from v: Survivor) -> Spot? { let way: Double = v.floor == sp.floor ? v.x : (sp.floor == 0 ? LINKS[0].bot : (sp.floor == 2 ? LINKS[1].top : (v.floor == 0 ? LINKS[0].top : LINKS[1].bot))), x = Double(sp.x)
    return SPOTS.first(where: { $0.kind == "dig" && $0.floor == sp.floor && $0.id != sp.id && rubbleLeft($0.id) > 0 && Double($0.x) > min(way, x) + 0.01 && Double($0.x) < max(way, x) - 0.01 }) }
}

extension GameScene {
  // The heap at one spot: bricks, broken plaster, a joist end and a twist of bar, held in a node so it can sink as it is cleared.
  func drawRubble(_ sp: Spot, _ x: CGFloat, _ y: CGFloat, _ g: Game) {
    let left = g.rubbleLeft(sp.id), host: SKNode = pen
    for k in 0..<7 { let px = x - 34 + CGFloat(seeded(k * 5 + sp.floor)) * 68; q(px, y - 1, 3 + CGFloat(k % 3), 1.6, ["6a5a4c", "8a8478", "5a4034"][k % 3], 0.8) }   // grit trodden round it, there whether the pile is or not
    if left == 0 { for k in 0..<4 { tilt(x - 20 + CGFloat(k) * 12, y, 7, 2.6, ["7a4636", "8a8478", "6a3e30", "9a9488"][k], CGFloat(k) * 0.5, 0.9) }; return }   // cleared: a few bricks kicked to the wall
    let pile = rubblePile(x, y); pile.name = "rub_" + sp.id; pen = host; setRubble(pile, CGFloat(left) / CGFloat(RUBBLE_STAGES)) }
  // The heap itself: a mound of dust and broken plaster with brick, lumps of concrete and slabs of plaster through it, a couple of
  // floor timbers lying half buried and a twist of bar. Every piece knows how high up the heap it sits, so the heap can come down from the top.
  func rubblePile(_ x: CGFloat, _ y: CGFloat) -> SKNode { let host: SKNode = pen
    let pile = SKNode(); pile.position = CGPoint(x: x, y: y); host.addChild(pile); pen = pile
    soft(0, 1, 98, 11, .black, 0.55)
    func top(_ bx: CGFloat) -> CGFloat { let u = (bx + 3) / 41; return max(0, 31 * (1 - u * u)) }   // how high the heap stands at each place across it
    let mass = SKNode(); mass.name = "mass"; pile.addChild(mass); pen = mass
    func mound(_ k: CGFloat, _ lift: CGFloat, _ col: String, _ jag: Int) { var pts: [(CGFloat, CGFloat)] = [(-44 * k, 0)]
      for j in 0...18 { let bx = (-41 + CGFloat(j) * 4.2) * k; pts.append((bx, max(0, top(bx / k) * k + lift + (CGFloat(seeded(j * 3 + jag)) - 0.5) * 3.4))) }; pts.append((44 * k, 0)); poly(pts, col) }
    mound(1, 0, "38342e", 1); mound(0.93, -1.5, "4c463e", 7); mound(0.8, -3, "5a544a", 13)   // dark at the back, lighter where the light falls on the near face
    pen = pile
    var bits: [(CGFloat, CGFloat, Int)] = []
    for k in 0..<34 { let bx = -37 + CGFloat(seeded(k * 7 + 3)) * 72, h = top(bx); if h < 4 { continue }; bits.append((bx, CGFloat(seeded(k * 11 + 5)) * (h - 3.5), k)) }
    bits.sort { $0.1 < $1.1 }
    for (bx, by, k) in bits { let n0 = pile.children.count, ang = (CGFloat(seeded(k + 40)) - 0.5) * 1.9, rel = by / max(1, top(bx))
      switch k % 6 {
      case 0, 1, 2: let c = ["7a4636", "8a5040", "6a3e30"][k % 3]; tilt(bx, by, 9.5, 4.4, c, ang); tilt(bx - sin(ang) * 1.7, by + cos(ang) * 1.7, 9.5, 1, "c09080", ang, 0.4); tilt(bx + sin(ang) * 1.8, by - cos(ang) * 1.8, 9.5, 0.9, "000000", ang, 0.3)   // a brick: lit along its top edge, dark underneath
      case 3, 4: let r0 = 3.6 + CGFloat(seeded(k + 70)) * 3.4, c = ["6a6660", "7c766c", "58544e", "8a8478"][k % 4]; var pts: [(CGFloat, CGFloat)] = [], hi: [(CGFloat, CGFloat)] = []   // a lump of concrete, no two the same
        for j in 0..<6 { let a = CGFloat(j) / 6 * 2 * .pi + ang, rad = r0 * (0.72 + CGFloat(seeded(k * 5 + j)) * 0.5); pts.append((bx + cos(a) * rad, by + sin(a) * rad * 0.74)) }
        poly(pts, c); for p in pts where p.1 > by { hi.append(p) }; if hi.count >= 2 { hi.sort { $0.0 < $1.0 }; hi.append((hi[hi.count - 1].0 - 0.6, hi[hi.count - 1].1 - 1.3)); hi.append((hi[0].0 + 0.6, hi[0].1 - 1.3)); poly(hi, "b8b2a6", 0.5) }
      default: tilt(bx, by, 11, 2.2, "c8c2b4", ang * 0.5, 0.92); tilt(bx, by - 0.9, 11, 0.7, "8a8478", ang * 0.5, 0.7) }   // a slab of plaster
      for c in pile.children[n0...] { c.userData = ["r": Double(rel)] } }
    func timber(_ cx: CGFloat, _ cy: CGFloat, _ w: CGFloat, _ ang: CGFloat, _ col: String, _ rel: Double) { let n0 = pile.children.count
      tilt(cx, cy, w, 4.6, col, ang); tilt(cx - sin(ang) * 1.5, cy + cos(ang) * 1.5, w, 1.1, "9a7a50", ang, 0.5); tilt(cx + sin(ang) * 1.6, cy - cos(ang) * 1.6, w, 1, "000000", ang, 0.28)
      let ex = cx + cos(ang) * w / 2, ey = cy + sin(ang) * w / 2; for j in 0..<3 { tilt(ex + cos(ang) * 1.5, ey + sin(ang) * 1.5 + CGFloat(j - 1) * 1.5, 4, 1, col, ang + CGFloat(j - 1) * 0.35) }   // snapped, not sawn
      for c in pile.children[n0...] { c.userData = ["r": rel] } }
    timber(-13, 8, 46, 0.13, "5a4028", 0.34); timber(15, 15, 30, -0.24, "4e3622", 0.6)   // floor timbers, lying in it
    let n1 = pile.children.count; tilt(24, 9, 15, 1.1, "2a2c30", 0.55); tilt(29.5, 13.5, 6, 1.1, "2a2c30", -0.3); for c in pile.children[n1...] { c.userData = ["r": 0.4] }   // a twist of bar
    for k in 0..<12 { q(-46 + CGFloat(seeded(k * 13 + 2)) * 90, -0.5, 2 + CGFloat(k % 3), 1.5, ["6a5a4c", "8a8478", "7a4636"][k % 3], 0.9) }   // what has rolled off round its foot
    pen = host; return pile }
  // How much of it stands. The mound sinks, the pieces that were above what is left are gone, and it draws in a little at the sides.
  func setRubble(_ pile: SKNode, _ frac: CGFloat) { let f = max(0.04, min(1, frac)); pile.childNode(withName: "mass")?.yScale = 0.14 + 0.86 * f; pile.xScale = 0.74 + 0.26 * f
    for c in pile.children { if let r = (c.userData?["r"] as? NSNumber)?.doubleValue { c.isHidden = r > Double(f) * 0.96 } } }

  // Each frame: under whoever is digging the heap sinks, the label counts it off, and bits fly from the shovel.
  func rubbleTick(_ g: Game) {
    for sp in SPOTS where sp.kind == "dig" { guard let pile = world.childNode(withName: "rub_" + sp.id) else { continue }
      let left = CGFloat(g.rubbleLeft(sp.id)); var frac = left / CGFloat(RUBBLE_STAGES); var working = false
      for i in g.alive where g.s.survivors[i].spot == "!" + sp.id && g.s.survivors[i].busy > 0 { let v = g.s.survivors[i], total = g.digHours() * (v.trait == "handy" ? 0.8 : 1)
        frac = (left - CGFloat(1 - min(1, v.busy / total))) / CGFloat(RUBBLE_STAGES); working = true
        if rnd() < 0.12 { let c = SKSpriteNode(color: hex(["7a4636", "8a8478", "5c564c"][Int(rnd() * 3) % 3]), size: CGSize(width: 3.5, height: 2.5)); c.position = CGPoint(x: pile.position.x + CGFloat(rnd() - 0.5) * 20, y: pile.position.y + 8 + 20 * frac); c.zPosition = 6; world.addChild(c)   // a brick or a clod thrown clear
          let dx = CGFloat(rnd() < 0.5 ? -1 : 1) * (22 + CGFloat(rnd()) * 26); c.run(.sequence([.group([.moveBy(x: dx, y: -8 - 20 * frac, duration: 0.45), .rotate(byAngle: 5, duration: 0.45), .sequence([.moveBy(x: 0, y: 16, duration: 0.18), .moveBy(x: 0, y: -16, duration: 0.27)])]), .fadeOut(withDuration: 0.5), .removeFromParent()]))
          if rnd() < 0.4 { let d = SKSpriteNode(texture: softTex); d.size = CGSize(width: 26, height: 18); d.color = hex("b8b0a0"); d.colorBlendFactor = 1; d.alpha = 0.35; d.position = CGPoint(x: pile.position.x, y: pile.position.y + 10 + 18 * frac); d.zPosition = 6; world.addChild(d); d.run(.sequence([.group([.moveBy(x: 0, y: 22, duration: 1.1), .scale(to: 2, duration: 1.1), .fadeOut(withDuration: 1.1)]), .removeFromParent()])) } } }
      setRubble(pile, frac)
      if let l = world.childNode(withName: "lbl_" + sp.id) as? SKLabelNode { l.isHidden = working || left >= CGFloat(RUBBLE_STAGES); l.text = "\(Int(((1 - frac) * 100).rounded()))% cleared"; l.fontColor = hex("c4beb0", 0.5); l.position.y = pile.position.y + 14 + 26 * max(0.1, frac) } } }
}

extension Game { func board(_ b: Int) -> Int { return s.boards.indices.contains(b) ? s.boards[b] : 0 } }

// A fall across the floor of a place: nothing gets past until it is dug through. Tap beyond it and whoever is out digs, by hand or with
// the shovel; it sinks as they work and the count over it climbs. Once through, it stays cleared.
extension GameScene {
  func scavDig(_ sc: Scav, _ d: CGFloat) { guard let g = game else { return }
    sc.digT = 0.15; sc.rubLeft -= (g.has("shovel") ? 0.42 : 0.14) * d; sc.facing = sc.rubX > sc.px ? 1 : -1
    sc.noiseT += d; if sc.noiseT > 0.9 { sc.noiseT = 0; scavNoise(sc, sc.rubX, sc.rubF, 240, "step"); Sound.shared.thud() }
    guard let pile = world.childNode(withName: "//srub") else { return }
    if sc.rubLeft <= 0 { sc.rubLeft = 0; g.s.flags["rubS_" + sc.place.id] = 1; pile.name = nil; pile.run(.sequence([.fadeOut(withDuration: 0.4), .removeFromParent()])); say("Through the rubble · the way is open"); Sound.shared.found(); return }
    setRubble(pile, sc.rubLeft)
    if let l = pile.childNode(withName: "pct") as? SKLabelNode { l.text = ""; l.yScale = 1 / max(0.12, pile.yScale); l.xScale = 1 / max(0.3, pile.xScale) }
    if rnd() < 0.1, let par = pile.parent { let c = SKSpriteNode(color: hex(["7a4636", "8a8478", "5c564c"][Int(rnd() * 3) % 3]), size: CGSize(width: 3.5, height: 2.5)); c.position = CGPoint(x: pile.position.x, y: pile.position.y + 8 + 20 * sc.rubLeft); c.zPosition = 6; par.addChild(c)
      c.run(.sequence([.group([.moveBy(x: -sc.facing * (24 + CGFloat(rnd()) * 24), y: -8 - 20 * sc.rubLeft, duration: 0.45), .rotate(byAngle: 5, duration: 0.45)]), .fadeOut(withDuration: 0.5), .removeFromParent()])) } }
}

let RARE_FINDS: Set<String> = ["rifle", "pistol", "meds", "fuel", "lockpick", "cutters", "valve", "atlas", "letter", "books"]
