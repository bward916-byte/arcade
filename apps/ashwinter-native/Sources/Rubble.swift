import SpriteKit
import UIKit

// What came down when the house was hit: piles of brick, plaster and timber across the floor. Nothing is under them; they are in the
// way, and whatever lies past one cannot be reached until it is dug out. By hand it is slow, with a shovel quick. The pile goes down
// as it is worked, a third at a time, and says how far along it is.
let RUBBLE_STAGES = 3

extension Game {
  func rubbleLeft(_ id: String) -> Int { return max(0, RUBBLE_STAGES - (s.flags["rub_" + id] ?? 0)) }
  func digHours() -> Double { return has("shovel") ? 0.45 : 1.2 }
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
  func rubblePile(_ x: CGFloat, _ y: CGFloat) -> SKNode { let host: SKNode = pen
    let pile = SKNode(); pile.position = CGPoint(x: x, y: y); host.addChild(pile); pen = pile
    soft(0, 1, 84, 10, .black, 0.6)
    poly([(-36, 0), (-26, 14), (-12, 24), (2, 31), (14, 26), (26, 13), (36, 0)], "4a443c")   // the mass of it: dust and broken plaster
    poly([(-30, 0), (-20, 11), (-8, 19), (4, 24), (14, 19), (24, 9), (30, 0)], "5c564c")
    for k in 0..<16 { let u = CGFloat(seeded(k * 7 + 3)), v = CGFloat(seeded(k * 11 + 5)), bx = -30 + u * 58, top = 28 * (1 - abs(bx) / 36), by = v * max(2, top - 3)   // bricks through it, every way up
      tilt(bx, by, 9, 4, ["7a4636", "8a5040", "6a3e30", "94584a", "8a8478"][k % 5], CGFloat(seeded(k + 40) - 0.5) * 1.6); tilt(bx, by + 3.2, 9, 0.8, "c8a090", CGFloat(seeded(k + 40) - 0.5) * 1.6, 0.25) }
    tilt(-14, 20, 44, 4.5, "5a4028", -0.42); tilt(-14, 22, 44, 1, "8a6a44", -0.42, 0.5)   // a joist end sticking out
    tilt(12, 22, 26, 3.5, "4e3622", 0.7); tilt(20, 12, 20, 1, "2a2c30", 1.1); tilt(24, 20, 9, 1, "2a2c30", 0.2)   // a lath, a twist of bar
    for k in 0..<5 { poly([(-24 + CGFloat(k) * 11, 4 + CGFloat(k % 2) * 6), (-19 + CGFloat(k) * 11, 9 + CGFloat(k % 2) * 6), (-14 + CGFloat(k) * 11, 3 + CGFloat(k % 2) * 6)], "b8b2a4", 0.8) }   // plaster in slabs
    pen = host; return pile }
  // how much of it stands: it loses height faster than width, the way a heap does
  func setRubble(_ pile: SKNode, _ frac: CGFloat) { let f = max(0.04, min(1, frac)); pile.yScale = 0.12 + 0.88 * f; pile.xScale = 0.55 + 0.45 * f }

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
      if let l = world.childNode(withName: "lbl_" + sp.id) as? SKLabelNode { l.isHidden = false; l.text = working ? "Clearing · \(Int(((1 - frac) * 100).rounded()))%" : (left < CGFloat(RUBBLE_STAGES) ? "Rubble · \(Int(((1 - frac) * 100).rounded()))% cleared" : "Rubble"); l.fontColor = working ? GOLD : hex("c4beb0", 0.5); l.position.y = pile.position.y + 14 + 26 * max(0.1, frac) } } }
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
    if let l = pile.childNode(withName: "pct") as? SKLabelNode { l.text = "Clearing · \(Int(((1 - sc.rubLeft) * 100).rounded()))%"; l.yScale = 1 / max(0.12, pile.yScale); l.xScale = 1 / max(0.3, pile.xScale) }
    if rnd() < 0.1, let par = pile.parent { let c = SKSpriteNode(color: hex(["7a4636", "8a8478", "5c564c"][Int(rnd() * 3) % 3]), size: CGSize(width: 3.5, height: 2.5)); c.position = CGPoint(x: pile.position.x, y: pile.position.y + 8 + 20 * sc.rubLeft); c.zPosition = 6; par.addChild(c)
      c.run(.sequence([.group([.moveBy(x: -sc.facing * (24 + CGFloat(rnd()) * 24), y: -8 - 20 * sc.rubLeft, duration: 0.45), .rotate(byAngle: 5, duration: 0.45)]), .fadeOut(withDuration: 0.5), .removeFromParent()])) } }
}

let RARE_FINDS: Set<String> = ["rifle", "pistol", "meds", "fuel", "lockpick", "cutters", "valve", "atlas", "letter", "books"]
