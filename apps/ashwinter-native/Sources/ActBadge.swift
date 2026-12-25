import SpriteKit

// The mark that stands over a thing after the first tap: what the second tap will do to it.
// It is worked out from the same rules that carry the action out (arrive in the house, the goal step in searched rooms).
var ARM_BADGE: SKNode? = nil
func actBadge(_ what: String) -> SKNode {
  let n = SKNode(); n.name = "armglow"; n.zPosition = 60
  let d = SKShapeNode(circleOfRadius: 13); d.fillColor = hex("14171a", 0.94); d.strokeColor = hex("e0b860"); d.lineWidth = 1.8; n.addChild(d)
  let tip = SKShapeNode(path: { let p = CGMutablePath(); p.move(to: CGPoint(x: -4, y: -12.5)); p.addLine(to: CGPoint(x: 0, y: -18)); p.addLine(to: CGPoint(x: 4, y: -12.5)); p.closeSubpath(); return p }()); tip.fillColor = hex("e0b860"); tip.strokeColor = .clear; n.addChild(tip)
  let ink = hex("f0e6c8")
  func line(_ pts: [(CGFloat, CGFloat)], _ w: CGFloat = 2, close: Bool = false, fill: Bool = false) { let p = CGMutablePath(); p.move(to: CGPoint(x: pts[0].0, y: pts[0].1)); for q in pts.dropFirst() { p.addLine(to: CGPoint(x: q.0, y: q.1)) }; if close { p.closeSubpath() }
    let s = SKShapeNode(path: p); s.strokeColor = ink; s.lineWidth = w; s.lineCap = .round; s.lineJoin = .round; s.fillColor = fill ? ink : .clear; n.addChild(s) }
  func ring(_ x: CGFloat, _ y: CGFloat, _ r: CGFloat, fill: Bool = false) { let s = SKShapeNode(circleOfRadius: r); s.position = CGPoint(x: x, y: y); s.strokeColor = ink; s.lineWidth = 1.8; s.fillColor = fill ? ink : .clear; n.addChild(s) }
  switch what {
  case "search": ring(-1.5, 1.5, 4.6); line([(2, -2), (6.5, -6.5)], 2.6)   // a magnifying glass
  case "break": line([(-5.5, -6.5), (3, 4)], 2.2); line([(0.5, 7), (6.5, 3.5), (4, 0), (0, 3)], 1, close: true, fill: true)   // an axe
  case "dig": line([(5.5, 7), (-1, -1)], 2.2); line([(-1, 1.5), (1.5, -1), (-4, -7), (-7, -4)], 1, close: true, fill: true)   // a shovel
  case "make": line([(-5, -7), (2, 2)], 2.4); line([(-2.5, 3.5), (3.5, 8), (7, 4.5), (1, 0)], 1, close: true, fill: true)   // a hammer
  case "board": line([(-7, 3.5), (7, 3.5)], 3.6); line([(-7, -3.5), (7, -3.5)], 3.6)   // two boards
  case "cook": line([(-6, 1), (-5, -6), (5, -6), (6, 1)], 2, close: true, fill: true); line([(-8, 2.5), (8, 2.5)], 2); line([(-2, 5), (-2, 7.5)], 1.6); line([(2.5, 5), (2.5, 7.5)], 1.6)   // a pot
  case "fire": line([(0, 8), (5, 0), (4, -5), (0, -7.5), (-4, -5), (-5, 0), (-2, 2.5)], 1, close: true, fill: true)   // a flame
  case "rest": let l = SKLabelNode(fontNamed: FONTB); l.text = "Zz"; l.fontSize = 13; l.fontColor = ink; l.verticalAlignmentMode = .center; l.horizontalAlignmentMode = .center; n.addChild(l)
  case "listen": ring(-4, -3, 2, fill: true); for r in [5.5, 9.5] as [CGFloat] { let p = CGMutablePath(); p.addArc(center: CGPoint(x: -4, y: -3), radius: r, startAngle: 0.12, endAngle: 1.45, clockwise: false); let s = SKShapeNode(path: p); s.strokeColor = ink; s.lineWidth = 2; s.lineCap = .round; n.addChild(s) }
  case "wear": line([(-3, 7), (-8, 3), (-6, 0), (-4, 1.5), (-4, -7), (4, -7), (4, 1.5), (6, 0), (8, 3), (3, 7), (0, 5)], 1, close: true, fill: true)   // a coat
  case "hide": let p = CGMutablePath(); p.move(to: CGPoint(x: -8, y: 0)); p.addQuadCurve(to: CGPoint(x: 8, y: 0), control: CGPoint(x: 0, y: 9)); p.addQuadCurve(to: CGPoint(x: -8, y: 0), control: CGPoint(x: 0, y: -9)); let s = SKShapeNode(path: p); s.strokeColor = ink; s.lineWidth = 1.6; n.addChild(s); ring(0, 0, 2.2, fill: true); line([(-7, -7), (7, 7)], 2)   // an eye, struck through
  case "lock": line([(-5.5, 1), (5.5, 1), (5.5, -7), (-5.5, -7)], 1, close: true, fill: true); let p = CGMutablePath(); p.addArc(center: CGPoint(x: 0, y: 1.5), radius: 3.6, startAngle: 0, endAngle: .pi, clockwise: false); let s = SKShapeNode(path: p); s.strokeColor = ink; s.lineWidth = 2; n.addChild(s)
  default: line([(-5, -8), (-5, 8), (4, 8), (4, -8)], 1.8, close: true); ring(1.5, 0, 0.9, fill: true)   // a door
  }
  n.run(.repeatForever(.sequence([.moveBy(x: 0, y: 3, duration: 0.5), .moveBy(x: 0, y: -3, duration: 0.5)])))
  return n }

extension GameScene {
  // What the second tap on a thing in the house does, by the rules in arrive(). Empty when it would do nothing.
  func spotAction(_ sp: Spot) -> String { guard let g = game else { return "" }; let id = sp.id
    switch sp.kind {
    case "search": if !(g.s.house[id] ?? []).isEmpty { return "search" }; if id == "wardrobe" { return "wear" }; if id == "sofa" { return "rest" }
      return g.s.flags["broken_" + id] == 1 || (WOOD_IN[id] ?? 2) == 0 ? "" : "break"
    case "dig": return g.rubbleLeft(id) == 0 ? "" : "dig"
    case "bench": return "make"
    case "stove": if !g.s.built.contains("stove") { return "" }
      if g.has("canned") && g.has("water") || g.has("raw") && (g.s.fire > 0 || (g.s.inv["wood"] ?? 0) >= 1) { return "cook" }
      return (g.s.inv["wood"] ?? 0) >= 2 || g.has("fuel") ? "fire" : ""
    case "stairfix": return g.s.flags["stairsOut"] == 1 && (g.s.inv["wood"] ?? 0) >= 3 && g.has("scrap") ? "make" : ""
    case "bed": return "rest"
    case "radio": return g.s.built.contains("radio") && g.s.flags["radio\(g.s.day)"] == nil && g.s.signal < SIGNAL_MAX ? "listen" : ""
    default: let b = Int(String(sp.kind.last!)) ?? 0; return g.board(b) < 3 && (g.s.inv["wood"] ?? 0) >= 2 ? "board" : ""
    } }
  func scavSpotAction(_ sp: ScavSpot) -> String { if sp.door { return "door" }; if sp.hide { return "hide" }; if sp.items.isEmpty { return "" }; return sp.locked ? "lock" : "search" }
}
