import SpriteKit

// Going through the things in the house. Each has one place to stand, its own name for what is being done, its own way
// of being opened, and its own pose: a fridge door swung wide, a trunk lid lifted, a cushion pulled up.
struct OpenAct { let doing: String; let verb: String; let hours: Double }
let OPEN_ACT: [String: OpenAct] = [
  "fridge": OpenAct(doing: "Opening the fridge", verb: "open it", hours: 0.5),
  "cupboard": OpenAct(doing: "Going through the cupboard", verb: "open it", hours: 0.8),
  "wardrobe": OpenAct(doing: "Going through the wardrobe", verb: "open it", hours: 1),
  "shelves": OpenAct(doing: "Looking along the shelves", verb: "look along them", hours: 1),
  "boxes": OpenAct(doing: "Opening the boxes", verb: "open them", hours: 1),
  "attic": OpenAct(doing: "Opening the trunk", verb: "open it", hours: 0.8),
  "sofa": OpenAct(doing: "Under the cushions", verb: "look under the cushions", hours: 0.6)]
let HOUSE_PIC: [String: String] = ["shelves": "prop_garshelf", "boxes": "prop_crates", "bench": "prop_bench", "sofa": "prop_sofa", "cupboard": "prop_cabinet", "fridge": "prop_fridge", "wardrobe": "hide_closet", "attic": "hide_crate", "bed": "prop_bedframe", "radio": "st_radio"]
let ZOOM_MIN: CGFloat = 1.2   // the house as it first opens: a little closer than the whole of it, so the rooms are larger; the camera follows whoever is chosen
var OPEN_NODES: [String: SKNode] = [:]   // what is standing open now, by the thing's id

extension GameScene {
  // How wide the thing is drawn, in points
  func drawnW(_ sp: Spot) -> CGFloat { if let nm = HOUSE_PIC[sp.id], let p = PROPS[nm], propTex(nm) != nil { return p.w * fitK(nm, storey: fh, want: HOME_K) }; return sp.w }
  // The one place to stand to go through it: just off its side nearer the middle of the room
  func standX(_ sp: Spot) -> Double { let side: CGFloat = sp.x < 0.5 ? 1 : -1, gap: CGFloat = ["boxes": -4, "attic": -3, "sofa": -2, "cupboard": 2, "wardrobe": 2, "shelves": 2][sp.id] ?? 6   // over the edge of a low thing, close up to a tall one
    return Double(min(0.96, max(0.04, sp.x + side * (drawnW(sp) / 2 + gap) / max(1, hw)))) }
  // How far through it they are, 0 to 1
  func workDone(_ i: Int) -> Double { guard let g = game else { return 0 }; let v = g.s.survivors[i]; return 1 - v.busy / max(0.001, workTotal[i] ?? v.busy) }
  // The pose for going through it, by the thing and how far through they are
  func openPose(_ id: String, _ done: Double, live: Bool) -> String {
    switch id {
    case "fridge": return live ? "opendoor" : "search"
    case "cupboard": return done < 0.35 ? "search" : (live ? "openlow" : "searchlow")   // the open shelf up top first, then the doors below
    case "wardrobe": return done < 0.6 ? (live ? "rail" : "search") : (live ? "openlow" : "searchlow")   // along the hangers, then the floor of it
    case "shelves": return done < 0.34 ? (live ? "searchhigh" : "search") : (done < 0.67 ? "search" : (live ? "shelflow" : "searchlow"))   // top shelf down to the bottom one
    case "boxes", "attic": return live ? "lid" : "searchlow"
    case "sofa": return live ? "cushion" : "searchlow"
    default: return "search" } }

  // Each frame: open what someone is going through, close what nobody is
  func openTick() { guard let g = game, mode == .home || mode == .pause else { return }
    var using: [String: Double] = [:]
    for i in g.alive { let v = g.s.survivors[i]; if v.busy > 0 && v.doing == "Searching" && v.spot.hasPrefix("!") && abs(v.x - v.tx) < 0.004 && v.floor == v.tfloor && v.st == nil { using[String(v.spot.dropFirst())] = workDone(i) } }
    for (id, n) in OPEN_NODES where using[id] == nil { OPEN_NODES[id] = nil
      let c = n.parent == nil ? openNode(id, g, open: true) : n; guard let cn = c else { continue }; closeNode(cn, id) }
    for (id, p) in using {
      if let n = OPEN_NODES[id], n.parent != nil { openStep(n, id, p) }
      else { let was = OPEN_NODES[id] != nil; if let n = openNode(id, g, open: was) { OPEN_NODES[id] = n; if !was { openAnim(n, id) } } } } }

  // The parts of its picture, by where they are in it: x from the left, y from the top, each from 0 to 1
  func openPart(_ tex: SKTexture, _ L: CGFloat, _ T: CGFloat, _ W: CGFloat, _ H: CGFloat, _ x0: CGFloat, _ y0: CGFloat, _ x1: CGFloat, _ y1: CGFloat, anchor: CGPoint, to p: SKNode) -> SKSpriteNode {
    let t = SKTexture(rect: CGRect(x: x0, y: 1 - y1, width: x1 - x0, height: y1 - y0), in: tex), s = SKSpriteNode(texture: t)
    s.size = CGSize(width: (x1 - x0) * W, height: (y1 - y0) * H); s.anchorPoint = anchor
    s.position = CGPoint(x: L + (x0 + (x1 - x0) * anchor.x) * W, y: T - (y1 - (y1 - y0) * anchor.y) * H); p.addChild(s); return s }
  func openHole(_ L: CGFloat, _ T: CGFloat, _ W: CGFloat, _ H: CGFloat, _ x0: CGFloat, _ y0: CGFloat, _ x1: CGFloat, _ y1: CGFloat, _ c: String, to p: SKNode) -> SKSpriteNode {
    let s = SKSpriteNode(color: hex(c), size: CGSize(width: (x1 - x0) * W, height: (y1 - y0) * H)); s.anchorPoint = .zero; s.position = CGPoint(x: L + x0 * W, y: T - y1 * H); p.addChild(s)
    let w = s.size.width, h = s.size.height; if w > 12 && h > 9 {   // an opening has depth: dark under its top edge and down its sides, a little light reaching the bottom
      for (fy0, fh0, a) in [(CGFloat(0.8), CGFloat(0.2), CGFloat(0.5)), (0.62, 0.18, 0.26), (0.48, 0.14, 0.1)] { let d = SKSpriteNode(color: .black, size: CGSize(width: w, height: h * fh0)); d.anchorPoint = .zero; d.position = CGPoint(x: 0, y: h * fy0); d.alpha = a; s.addChild(d) }
      for fx0 in [CGFloat(0), 0.93] { let d = SKSpriteNode(color: .black, size: CGSize(width: w * 0.07, height: h)); d.anchorPoint = .zero; d.position = CGPoint(x: w * fx0, y: 0); d.alpha = 0.32; s.addChild(d) }
      let fl = SKSpriteNode(color: .white, size: CGSize(width: w * 0.86, height: max(1, h * 0.05))); fl.anchorPoint = .zero; fl.position = CGPoint(x: w * 0.07, y: 0); fl.alpha = 0.07; s.addChild(fl) }
    return s }
  // What is in it, small, on its shelf
  func openItems(_ items: [String], _ cx: CGFloat, _ y: CGFloat, _ span: CGFloat, to p: SKNode) { if items.isEmpty { return }
    let box = SKNode(); box.name = "items"; p.addChild(box); let old = pen; pen = box; let n = min(4, items.count)
    for (k, it) in items.prefix(4).enumerated() { let c = SKNode(); c.setScale(0.42); c.position = CGPoint(x: cx + (CGFloat(k) - CGFloat(n - 1) / 2) * min(11, span / CGFloat(max(1, n))), y: y + 5); box.addChild(c); pen = c; itemPic(it, 0, 0); pen = box }
    pen = old }

  // The thing drawn open (or about to open) over its own picture
  func openNode(_ id: String, _ g: Game, open: Bool) -> SKNode? {
    guard let sp = SPOTS.first(where: { $0.id == id }), let nm = HOUSE_PIC[id], let info = PROPS[nm], let tex = propTex(nm) else { return nil }
    let k = fitK(nm, storey: fh, want: HOME_K), x = hx + hw * sp.x, y = fy(sp.floor) + 5, L = x - info.ax * k, T = y + info.ay * k, W = info.w * k, H = info.h * k, items = g.s.house[id] ?? []
    let n = SKNode(); n.name = "open_" + id; world.addChild(n); let away: CGFloat = sp.x < 0.5 ? -1 : 1   // doors and lids swing away from where they stand
    switch id {
    case "fridge":   // the big door below the freezer, hinged on the far side; no power, so dark inside, and warm
      _ = openHole(L, T, W, H, 0.07, 0.32, 0.93, 0.93, "1c1e20", to: n); _ = openHole(L, T, W, H, 0.09, 0.34, 0.91, 0.36, "3a3e40", to: n)
      for sy: CGFloat in [0.52, 0.72] { _ = openHole(L, T, W, H, 0.1, sy, 0.9, sy + 0.012, "6a6e70", to: n) }
      openItems(items, L + W * 0.5, T - H * 0.72, W * 0.7, to: n)
      let d = openPart(tex, L, T, W, H, 0.06, 0.31, 0.94, 0.935, anchor: CGPoint(x: away > 0 ? 1 : 0, y: 0.5), to: n); d.name = "door"; if open { d.xScale = -0.3 }
    case "cupboard":   // the two doors below the worktop
      _ = openHole(L, T, W, H, 0.08, 0.58, 0.95, 0.93, "15110d", to: n); _ = openHole(L, T, W, H, 0.09, 0.755, 0.94, 0.765, "3a2e22", to: n)
      openItems(items, L + W * 0.5, T - H * 0.93, W * 0.7, to: n)
      let a = openPart(tex, L, T, W, H, 0.07, 0.575, 0.52, 0.935, anchor: CGPoint(x: 0, y: 0.5), to: n), b = openPart(tex, L, T, W, H, 0.52, 0.575, 0.96, 0.935, anchor: CGPoint(x: 1, y: 0.5), to: n)
      a.name = "door"; b.name = "door2"; if open { a.xScale = -0.3; b.xScale = -0.3 }
    case "wardrobe":   // both doors, a rail inside with a few hangers on it
      _ = openHole(L, T, W, H, 0.1, 0.06, 0.9, 0.92, "120e0b", to: n); _ = openHole(L, T, W, H, 0.12, 0.15, 0.88, 0.165, "8a8478", to: n)
      for (j, c) in ["4a5a48", "5c4a52", "6a5a40"].enumerated() { let hx0 = 0.25 + CGFloat(j) * 0.2; _ = openHole(L, T, W, H, hx0 - 0.005, 0.15, hx0 + 0.005, 0.2, "8a8e94", to: n); _ = openHole(L, T, W, H, hx0 - 0.08, 0.2, hx0 + 0.08, 0.5 + CGFloat(j % 2) * 0.08, c, to: n) }
      openItems(items, L + W * 0.5, T - H * 0.92, W * 0.7, to: n)
      let a = openPart(tex, L, T, W, H, 0.08, 0.05, 0.5, 0.93, anchor: CGPoint(x: 0, y: 0.5), to: n), b = openPart(tex, L, T, W, H, 0.5, 0.05, 0.92, 0.93, anchor: CGPoint(x: 1, y: 0.5), to: n)
      a.name = "door"; b.name = "door2"; if open { a.xScale = -0.3; b.xScale = -0.3 }
    case "attic":   // the trunk drawn again in two pieces, so the lid can come up off it
      world.childNode(withName: "pp_attic")?.isHidden = true
      _ = openPart(tex, L, T, W, H, 0, 0.17, 1, 1, anchor: .zero, to: n); _ = openHole(L, T, W, H, 0.09, 0.17, 0.91, 0.215, "100c08", to: n)
      let lid = openPart(tex, L, T, W, H, 0, 0, 1, 0.17, anchor: CGPoint(x: away > 0 ? 0.97 : 0.03, y: 0.2), to: n); lid.name = "lid"; if open { lid.zRotation = 0.75 * -away }
      let it = SKNode(); it.name = "bob"; it.position = CGPoint(x: L + W * 0.5, y: T - H * 0.2); n.addChild(it); openItems(Array(items.prefix(2)), 0, -8, W * 0.4, to: it)
    case "boxes":   // the lid of the top crate comes up
      _ = openHole(L, T, W, H, 0.29, 0.105, 0.66, 0.17, "1a140e", to: n)
      let lid = openPart(tex, L, T, W, H, 0.27, 0.095, 0.68, 0.175, anchor: CGPoint(x: away > 0 ? 1 : 0, y: 0.5), to: n); lid.name = "lid"; if open { lid.zRotation = 1.1 * -away }
      let it = SKNode(); it.name = "bob"; it.position = CGPoint(x: L + W * 0.47, y: T - H * 0.12); n.addChild(it); openItems(Array(items.prefix(2)), 0, -8, W * 0.3, to: it)
    case "sofa":   // the seat cushion nearer them lifted at its end
      let cx0: CGFloat = away < 0 ? 0.5 : 0.12, cx1: CGFloat = away < 0 ? 0.82 : 0.48
      _ = openHole(L, T, W, H, cx0 + 0.01, 0.44, cx1 - 0.01, 0.62, "241a16", to: n)
      openItems(Array(items.prefix(2)), L + W * (cx0 + cx1) / 2, T - H * 0.66, W * 0.25, to: n)
      let c = openPart(tex, L, T, W, H, cx0, 0.42, cx1, 0.63, anchor: CGPoint(x: away < 0 ? 0 : 1, y: 0.3), to: n); c.name = "lid"; if open { c.zRotation = 0.35 * -away }
    case "shelves":   // the shelf they are at: what is on it pulled forward and turned over
      for (j, r) in [(0.02, 0.17), (0.27, 0.41), (0.76, 0.89)].enumerated() { let s = openPart(tex, L, T, W, H, 0.2, CGFloat(r.0), 0.8, CGFloat(r.1), anchor: CGPoint(x: 0.5, y: 0), to: n); s.name = "shelf\(j)" }
    default: n.removeFromParent(); return nil }
    if open { for d in ["door", "door2"] { if let s = n.childNode(withName: d) as? SKSpriteNode { s.color = .black; s.colorBlendFactor = 0.35 } } }
    return n }

  func openAnim(_ n: SKNode, _ id: String) {
    let away: CGFloat = (SPOTS.first(where: { $0.id == id })?.x ?? 0) < 0.5 ? -1 : 1
    for d in ["door", "door2"] { if let s = n.childNode(withName: d) as? SKSpriteNode { s.run(.group([.scaleX(to: -0.3, duration: 0.45), .colorize(with: .black, colorBlendFactor: 0.35, duration: 0.45)])) } }
    if let s = n.childNode(withName: "lid") { let a: CGFloat = id == "boxes" ? 1.1 : (id == "attic" ? 0.75 : 0.35); s.run(.rotate(toAngle: a * -away, duration: 0.4, shortestUnitArc: true)) }
    if id == "fridge" || id == "boxes" || id == "attic" { Sound.shared.knock() }
    if let it = n.childNode(withName: "items") { it.alpha = 0; it.run(.fadeIn(withDuration: 0.5)) } }

  // While they are at it: what is in a trunk or a box comes up into the light and goes back; the shelf they are at shifts about
  func openStep(_ n: SKNode, _ id: String, _ done: Double) { let t = clock
    if let b = n.childNode(withName: "bob") { b.position.y += (CGFloat(max(0, sin(t * 2.2))) * 10 - (b.userData?["dy"] as? CGFloat ?? 0)); b.userData = ["dy": CGFloat(max(0, sin(t * 2.2))) * 10] }
    if id == "shelves" { let at = done < 0.34 ? 0 : (done < 0.67 ? 1 : 2)
      for j in 0..<3 { guard let s = n.childNode(withName: "shelf\(j)") else { continue }; s.isHidden = j != at; s.zRotation = j == at ? CGFloat(sin(t * 5)) * 0.03 : 0 } } }

  func closeNode(_ n: SKNode, _ id: String) { n.removeAllActions(); for c in n.children { c.removeAllActions() }
    for d in ["door", "door2"] { if let s = n.childNode(withName: d) as? SKSpriteNode { s.run(.group([.scaleX(to: 1, duration: 0.35), .colorize(withColorBlendFactor: 0, duration: 0.35)])) } }
    n.childNode(withName: "lid")?.run(.rotate(toAngle: 0, duration: 0.3, shortestUnitArc: true))
    n.childNode(withName: "items")?.run(.fadeOut(withDuration: 0.25)); n.childNode(withName: "bob")?.run(.fadeOut(withDuration: 0.25))
    n.run(.sequence([.wait(forDuration: 0.4), .run { [weak self] in n.removeFromParent(); if id == "attic" { self?.world.childNode(withName: "pp_attic")?.isHidden = false } }])) }
}

// The thing a first tap picked out, lit up softly until it is used (in place of words asking for a second tap)
var ARM_KEY = "", ARM_NODE: SKNode? = nil
func glowOver(_ s: SKSpriteNode) -> SKSpriteNode {
  let g = SKSpriteNode(texture: s.texture, size: s.size); g.anchorPoint = s.anchorPoint; g.position = s.position; g.xScale = s.xScale; g.yScale = s.yScale; g.zRotation = s.zRotation
  g.color = hex("fff2c8"); g.colorBlendFactor = 1; g.blendMode = .add; g.alpha = 0; g.name = "armglow"
  g.run(.repeatForever(.sequence([.fadeAlpha(to: 0.6, duration: 0.55), .fadeAlpha(to: 0.3, duration: 0.55)]))); return g }
extension GameScene {
  func armTick() { guard mode == .home || mode == .pause, let g = game, g.s.survivors.indices.contains(sel) else { ARM_NODE?.removeFromParent(); ARM_NODE = nil; ARM_BADGE?.removeFromParent(); ARM_BADGE = nil; ARM_KEY = ""; return }
    let id = armed[sel] ?? ""
    if id == ARM_KEY, let n = ARM_NODE, n.parent != nil { return }
    ARM_NODE?.removeFromParent(); ARM_NODE = nil; ARM_BADGE?.removeFromParent(); ARM_BADGE = nil; ARM_KEY = id; if id.isEmpty { return }
    if let sp0 = SPOTS.first(where: { $0.id == id }) { let act = spotAction(sp0), pic = world.childNode(withName: "pp_" + id) as? SKSpriteNode   // the mark over it: what the second tap does
      if !act.isEmpty { let b = actBadge(act); b.position = CGPoint(x: pic?.frame.midX ?? (hx + hw * sp0.x), y: min(fy(sp0.floor) + fh - 16, (pic?.frame.maxY ?? (fy(sp0.floor) + max(30, sp0.h + 10))) + 22)); world.addChild(b); ARM_BADGE = b } }
    if let s = world.childNode(withName: "pp_" + id) as? SKSpriteNode { let gl = glowOver(s); world.addChild(gl); ARM_NODE = gl; return }
    guard let sp = SPOTS.first(where: { $0.id == id }) else { return }   // nothing drawn as one picture: a soft light over where it stands
    let x = hx + hw * sp.x, w = sp.kind == "search" ? max(30, drawnW(sp)) : max(36, sp.w + 6), h = max(30, min(fh - 12, sp.h + 10))
    let r = SKShapeNode(rect: CGRect(x: x - w / 2, y: fy(sp.floor) + 4, width: w, height: h), cornerRadius: 8); r.fillColor = hex("fff2c8"); r.strokeColor = .clear; r.blendMode = .add; r.alpha = 0; r.name = "armglow"
    r.run(.repeatForever(.sequence([.fadeAlpha(to: 0.18, duration: 0.55), .fadeAlpha(to: 0.07, duration: 0.55)]))); world.addChild(r); ARM_NODE = r }
}
var SCAV_ARM = -1
extension GameScene {
  // At night: the thing a first tap picked out lights up softly, every picture it is drawn with, until it is used or another is picked
  func scavArmGlow(_ sc: Scav) { let want = sc.armedSpot >= 0 && sc.armedSpot < sc.spots.count && sc.goal != sc.armedSpot ? sc.armedSpot : -1
    if want == SCAV_ARM { return }
    if SCAV_ARM >= 0 && SCAV_ARM < sc.spots.count { sc.spots[SCAV_ARM].node?.children.filter { $0.name == "armglow" }.forEach { $0.removeFromParent() } }
    SCAV_ARM = want; guard want >= 0, let n = sc.spots[want].node else { return }
    var top: CGFloat = 40, mid: CGFloat = 0
    for c in n.children { if let s = c as? SKSpriteNode, let t = s.texture, t !== softTex, t !== glowTex, s.name != "armglow" { top = max(top, s.frame.maxY); mid = s.frame.midX; n.addChild(glowOver(s)) } }
    let act = scavSpotAction(sc.spots[want]); if !act.isEmpty { let b = actBadge(act); b.position = CGPoint(x: mid, y: min(FH - 18, top + 22)); n.addChild(b) } }
}
