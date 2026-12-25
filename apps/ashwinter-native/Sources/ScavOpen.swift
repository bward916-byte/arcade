import SpriteKit
import UIKit

// Out in the town, what is searched opens the way that thing opens: a cupboard's doors swing, a drawer is pulled out, a crate's lid is
// lifted. Each is a piece of the thing's own picture, by where it is in it (x from the left, y from the top, 0 to 1). Open shelves and
// benches have nothing to open and are simply gone through.
let SCAV_OPEN: [String: (kind: String, parts: [(CGFloat, CGFloat, CGFloat, CGFloat)])] = [
  "prop_counter": ("doors", [(0.05, 0.57, 0.36, 0.93), (0.36, 0.57, 0.66, 0.93)]),
  "prop_cabinet": ("doors", [(0.08, 0.63, 0.5, 0.95), (0.5, 0.63, 0.93, 0.95)]),
  "prop_fridge": ("door", [(0.06, 0.31, 0.94, 0.935)]),
  "dress_lockers": ("door", [(0.34, 0.05, 0.66, 0.95)]),
  "dress_cooler": ("door", [(0.15, 0.72, 0.85, 0.97)]),
  "prop_desk": ("drawer", [(0.06, 0.45, 0.29, 0.62)]),
  "prop_dresser": ("drawer", [(0.1, 0.69, 0.9, 0.84)]),
  "dress_filing": ("drawer", [(0.08, 0.32, 0.62, 0.5)]),
  "prop_crates": ("lid", [(0.27, 0.1, 0.73, 0.2)])]

extension GameScene {
  // Each frame out there: open what is being gone through, shut what is not
  func scavOpenTick(_ sc: Scav) { if shotOpenAll { return }
    let at = sc.searching > 0 && sc.goal >= 0 && sc.spots.indices.contains(sc.goal) ? sc.goal : -1
    for (i, sp) in sc.spots.enumerated() { guard let n = sp.node, !sp.body, !sp.hide else { continue }
      let o = n.childNode(withName: "opn")
      if i == at || sc.loot == i { if o == nil { scavOpenMake(n, sp.items)   // it stays open while what was in it is being chosen from
          if sc.loot == i { n.run(.sequence([.wait(forDuration: 0.6), .run { [weak self] in LOOT_PIC = (-9, nil); self?.lootRedraw() }])) } } }   // opened while its picture was already up: take the picture again, open
      else if let o = o, o.userData?["shut"] == nil { o.userData = ["shut": true]; scavOpenShut(o) } } }

  func scavOpenMake(_ n: SKNode, _ items: [String]) {
    if let nm0 = n.userData?["pic"] as? String, stateOpenMake(n, nm0, items) { return }   // the ones with a picture of themselves open
    guard let nm = n.userData?["pic"] as? String, let d = SCAV_OPEN[nm], let info = PROPS[nm] ?? LIBPROPS[nm], let tex = propTex(nm) else { return }
    let ks = roomK(nm), L = -info.ax * ks, T = info.ay * ks, W = info.w * ks, H = info.h * ks
    let o = SKNode(); o.name = "opn"; o.zPosition = 0.6; n.addChild(o)
    for (j, r) in d.parts.enumerated() {
      let hole = openHole(L, T, W, H, r.0, r.1, r.2, r.3, "14100c", to: o); hole.alpha = 0; hole.run(.fadeIn(withDuration: 0.2))
      let hingeRight = d.kind == "doors" && j == 1
      let p = openPart(tex, L, T, W, H, r.0, r.1, r.2, r.3, anchor: d.kind == "lid" ? CGPoint(x: 0, y: 0) : CGPoint(x: hingeRight ? 1 : 0, y: 0.5), to: o); p.name = "part\(j)"; let home = p.position
      switch d.kind {
      case "drawer": p.userData = ["x": home.x, "y": home.y]; p.run(.group([.moveBy(x: 0, y: -(r.3 - r.1) * H * 0.45, duration: 0.35), .scale(to: 1.07, duration: 0.35)]))   // pulled out toward us: a little lower and larger, the dark of the carcase behind it
      case "lid": p.run(.rotate(toAngle: 0.85, duration: 0.4, shortestUnitArc: true))
      default: p.run(.group([.scaleX(to: -0.3, duration: 0.45), .colorize(with: .black, colorBlendFactor: 0.35, duration: 0.45)])) } }
    if d.kind != "lid", let r = d.parts.first { let x1 = d.parts.last?.2 ?? r.2
      openItems(items, L + (r.0 + x1) / 2 * W, T - r.3 * H + (d.kind == "drawer" ? (r.3 - r.1) * H * 0.3 : 1), (x1 - r.0) * W * 0.8, to: o)
      if let it = o.childNode(withName: "items") { it.alpha = 0; it.run(.sequence([.wait(forDuration: 0.25), .fadeIn(withDuration: 0.3)])) } }
 }

  func scavOpenShut(_ o: SKNode) {
    o.childNode(withName: "items")?.run(.fadeOut(withDuration: 0.15)); o.childNode(withName: "state")?.run(.fadeOut(withDuration: 0.25))
    for c in o.children { guard let s = c as? SKSpriteNode, let nmn = s.name, nmn.hasPrefix("part") else { continue }; s.removeAllActions()
      if let hx = s.userData?["x"] as? CGFloat, let hy = s.userData?["y"] as? CGFloat { s.run(.move(to: CGPoint(x: hx, y: hy), duration: 0.3)) }
      s.run(.group([.scaleX(to: 1, duration: 0.3), .scaleY(to: 1, duration: 0.3), .rotate(toAngle: 0, duration: 0.3, shortestUnitArc: true), .colorize(withColorBlendFactor: 0, duration: 0.3)])) }
    o.run(.sequence([.wait(forDuration: 0.34), .removeFromParent()])) }
}

extension GameScene {
  // The two gauges at the top of a place: a rounded trough, the fill with a light along its top, a dark lip under it
  func scavBar(_ x: CGFloat, _ y: CGFloat, _ w: CGFloat, _ f: CGFloat, _ col: UIColor, warn: Bool = false) {
    box(x - 1, y - 1, w + 2, 11, fill: hex("06070a"), stroke: hex("ffffff", 0.14), r: 5.5)
    let fw = max(0, min(1, f)) * w; if fw > 5 { let fill = box(x, y, fw, 9, fill: col, r: 4.5); q(x + 3, y + 5.6, fw - 6, 1.6, "ffffff", 0.3); q(x + 3, y + 1, fw - 6, 1.6, "000000", 0.22)
      if warn && !shotMode { fill.run(.repeatForever(.sequence([.fadeAlpha(to: 0.45, duration: 0.4), .fadeAlpha(to: 1, duration: 0.4)]))) } }   // running out: it beats
    if warn && !shotMode { let gl = SKSpriteNode(texture: glowTex); gl.size = CGSize(width: w + 40, height: 34); gl.color = col; gl.colorBlendFactor = 1; gl.blendMode = .add; gl.alpha = 0; gl.position = CGPoint(x: x + w / 2, y: y + 4.5); ui.addChild(gl)
      gl.run(.repeatForever(.sequence([.fadeAlpha(to: 0.35, duration: 0.4), .fadeAlpha(to: 0, duration: 0.4)]))) } }
}
