import SpriteKit
import UIKit

// People, seen from the side: a head with a brow, a nose and a jaw of its own, limbs that bend at the knee and the elbow,
// clothes worn and torn on one side and not the other, and no two built alike.
// The body below is generated from one description (the same one the preview pictures are drawn from), so the numbers are not meant to be edited by hand.
let SKINS = ["c9a07a", "a3744f", "e0b89a", "f0cdb0", "b98a66", "8a5e44"]
let HAIRS = ["3a2a1e", "1a1410", "6b4a2a", "c9a060", "2a2a2a", "4a3424", "8a8a86"]

// The same colour with less light on it.
func dim(_ c: UIColor, _ f: CGFloat) -> UIColor { var r: CGFloat = 0, g: CGFloat = 0, b: CGFloat = 0, a: CGFloat = 0; c.getRed(&r, green: &g, blue: &b, alpha: &a); return UIColor(red: r * (1 - f), green: g * (1 - f), blue: b * (1 - f), alpha: a) }
// A shape from a flat list: 0 x y moves, 1 x y draws a line, 2 cx cy x y a curve, 3 ax ay bx by x y a fuller curve, 4 closes.
@discardableResult func blob(_ parent: SKNode, _ d: [CGFloat], _ fill: UIColor, _ stroke: UIColor = .clear, _ lw: CGFloat = 0, _ a: CGFloat = 1) -> SKShapeNode {
  let p = CGMutablePath(); var i = 0
  while i < d.count { let op = Int(d[i])
    if op == 0 { p.move(to: CGPoint(x: d[i + 1], y: d[i + 2])); i += 3 }
    else if op == 1 { p.addLine(to: CGPoint(x: d[i + 1], y: d[i + 2])); i += 3 }
    else if op == 2 { p.addQuadCurve(to: CGPoint(x: d[i + 3], y: d[i + 4]), control: CGPoint(x: d[i + 1], y: d[i + 2])); i += 5 }
    else if op == 3 { p.addCurve(to: CGPoint(x: d[i + 5], y: d[i + 6]), control1: CGPoint(x: d[i + 1], y: d[i + 2]), control2: CGPoint(x: d[i + 3], y: d[i + 4])); i += 7 }
    else { p.closeSubpath(); i += 1 } }
  let s = SKShapeNode(path: p); s.fillColor = fill; s.strokeColor = stroke; s.lineWidth = lw; s.lineJoin = .round; s.lineCap = .round; s.alpha = a; parent.addChild(s); return s }
@discardableResult func oval(_ parent: SKNode, _ cx: CGFloat, _ cy: CGFloat, _ w: CGFloat, _ h: CGFloat, _ fill: UIColor, _ stroke: UIColor = .clear, _ lw: CGFloat = 0, _ a: CGFloat = 1) -> SKShapeNode {
  let s = SKShapeNode(ellipseOf: CGSize(width: w, height: h)); s.position = CGPoint(x: cx, y: cy); s.fillColor = fill; s.strokeColor = stroke; s.lineWidth = lw; s.alpha = a; parent.addChild(s); return s }

extension GameScene {
  // Any part of a person by name: legL legR shinL shinR armL armR foreL foreR head.
  func limb(_ n: SKNode, _ name: String) -> SKNode? { return n.childNode(withName: ".//" + name) }
  // One moment of a walk. sw swings between about -0.5 and 0.5; the knee of the leg behind folds, and the elbows with it. face: 1 looks right, -1 left, 0 leaves it.
  // Turning round takes a few frames: the figure narrows through side-on and opens the other way.
  func turn(_ n: SKNode, _ face: CGFloat) { guard face != 0 else { return }; let rig = n.childNode(withName: "rig") ?? n, want: CGFloat = face < 0 ? -1 : 1
    if abs(rig.xScale - want) < 0.01 { rig.xScale = want; return }; let nx = rig.xScale + (want > rig.xScale ? 0.34 : -0.34)
    rig.xScale = abs(nx) < 0.2 ? (want > 0 ? 0.2 : -0.2) : (want > 0 ? min(want, nx) : max(want, nx)) }
  func stride(_ n: SKNode, _ sw: CGFloat, _ face: CGFloat = 0) { let rig = n.childNode(withName: "rig") ?? n
    if face != 0 { rig.xScale = face < 0 ? -1 : 1 }
    if let h = heroOf(n) { let amp = max(Double(abs(sw)), ((h.userData?["amp"] as? Double) ?? 0) * 0.96); h.userData?["amp"] = amp; rig.position.y = 0   // a captured person: standing, walking, or running when the swing is wide
      heroSet(n, sw == 0 ? "idle" : (amp > 0.6 ? "run" : "walk")); return }
    let a = abs(sw)
    limb(rig, "legR")?.zRotation = sw; limb(rig, "legL")?.zRotation = -sw
    limb(rig, "shinR")?.zRotation = -(max(0, -sw) * 0.9 + a * 0.25); limb(rig, "shinL")?.zRotation = -(max(0, sw) * 0.9 + a * 0.25)
    limb(rig, "armR")?.zRotation = -sw * 0.8 + 0.05; limb(rig, "armL")?.zRotation = sw * 0.8 - 0.05
    limb(rig, "foreR")?.zRotation = 0.16 + a * 0.5; limb(rig, "foreL")?.zRotation = 0.12 + a * 0.5
    // the body rides up over the planted leg and drops as the stride opens; the head steadies against it
    rig.position.y = sw == 0 ? 0 : (0.55 - min(0.55, a)) * 3.2
    limb(rig, "head")?.zRotation = sw == 0 ? 0 : -a * 0.08 + 0.02 }
  // Sat on the floor, legs out in front. The caller lowers the person by 23.
  func sitPose(_ n: SKNode) { if heroOf(n) != nil { heroSet(n, "sit"); return }; limb(n, "legL")?.zRotation = 1.45; limb(n, "legR")?.zRotation = 1.3; limb(n, "shinL")?.zRotation = -0.1; limb(n, "shinR")?.zRotation = -0.25
    limb(n, "armL")?.zRotation = 0.3; limb(n, "armR")?.zRotation = 0.5; limb(n, "foreL")?.zRotation = 0.5; limb(n, "foreR")?.zRotation = 0.7 }

  // Builds a standing person into n, facing right, feet at the origin. k picks everything that varies. gear adds what is worn over it; pack is the bag for a night out.
  func buildBody(_ n: SKNode, _ coat: UIColor, _ skin: UIColor, _ hair: UIColor, _ k: Int, gear: [String] = [], pack: Bool = false, hero: String = "", heroGear: [String] = [], heroSeed: String = "", heroCoat: String = "") {
    if !hero.isEmpty && heroBuild(n, hero, gear: heroGear + (pack ? ["pack"] : []), seed: heroSeed, coat: heroCoat) { return }
    footShadow(n); let rig = SKNode(); rig.name = "rig"; n.addChild(rig)
    let trousers = hex(["2e2e36", "3a342c", "2a3038", "3c3a34"][k % 4])
    let shoe = hex(["1c1a18", "3a2a1c", "22262a"][k % 3])
    let shirt = hex(["8a8474", "5a6a7a", "7a5a4a", "6a7a5a", "a89a80"][k % 5])
    let coatD = dim(coat, 0.32)
    let coatE = dim(coat, 0.42)
    let trD = dim(trousers, 0.32)
    let trE = dim(trousers, 0.42)
    let skinD = dim(skin, 0.26)
    let skinE = dim(skin, 0.38)
    let bulk: CGFloat = [0, 0.5, -0.4, 0.8, 0.2, -0.2][k % 6]
    let belly: CGFloat = [0, 0.5, 0, 1.2, 0.3, 0.1, 0.7][k % 7]
    let nose: CGFloat = [0.2, 0.7, -0.2, 0.9, 0.4, 0, 0.6][k % 7]
    let nosy: CGFloat = [0, -0.35, 0.25, -0.15, 0.1][k % 5]
    let chin: CGFloat = [0.1, 0.5, -0.3, 0.3, 0.7, -0.1][k % 6]
    let jaw: CGFloat = [0.2, 0.6, -0.2, 0.4][k % 4]
    let brow: CGFloat = [0.1, 0.4, 0, 0.3, 0.2][k % 5]
    let v7: CGFloat = -5.2 - bulk
    let v8: CGFloat = -5 - bulk
    let v9: CGFloat = -5.5 - bulk
    let v10: CGFloat = 4.1 + (belly * 0.5)
    let v11: CGFloat = 4.7 + belly
    let v12: CGFloat = 4.4 + (belly * 0.6)
    let v13: CGFloat = 5.3 + (bulk * 0.5)
    let v14: CGFloat = (-5 - bulk) + 2.2
    let v15: CGFloat = (4.4 + (belly * 0.6)) - 0.9
    let v16: CGFloat = 3.6 + (belly * 0.5)
    let v17: CGFloat = (4.4 + (belly * 0.6)) - 0.2
    let v18: CGFloat = 4.6 + (bulk * 0.5)
    let v19: CGFloat = -4.6 - bulk
    let v20: CGFloat = 5 + (bulk * 0.5)
    let v21: CGFloat = (4.4 + (belly * 0.6)) + 0.3
    let v22: CGFloat = -5.6 - bulk
    let coatC = dim(coat, 0.16)
    let scarfc = hex(["6a3a34", "3a4a3a", "5a5a6a"][k % 3])
    let v24: CGFloat = 4.5 + (brow * 0.5)
    let v25: CGFloat = 4.45 + brow
    let v26: CGFloat = 4.55 + (nose * 0.4)
    let v27: CGFloat = 5.45 + (nose * 0.75)
    let v28: CGFloat = (-0.75 + nosy) + 0.25
    let v29: CGFloat = (5.45 + (nose * 0.75)) + 0.3
    let v30: CGFloat = (-0.75 + nosy) - 0.35
    let v31: CGFloat = (5.45 + (nose * 0.75)) - 0.45
    let v32: CGFloat = (-0.75 + nosy) - 0.62
    let v33: CGFloat = 4.9 + chin
    let v34: CGFloat = 3.8 + chin
    let v35: CGFloat = -5.9 - (jaw * 0.3)
    let v36: CGFloat = -4.6 - jaw
    let v37: CGFloat = -3.6 - (jaw * 0.5)
    let v38: CGFloat = 4.3 + (brow * 0.7)
    let v39: CGFloat = (5.45 + (nose * 0.75)) - 0.9
    let v40: CGFloat = (-0.75 + nosy) - 0.45
    let v41: CGFloat = ((5.45 + (nose * 0.75)) - 0.75) + 0.21
    let v42: CGFloat = (-0.75 + nosy) - 0.5
    let v43: CGFloat = ((-0.75 + nosy) - 0.5) + 0.09
    let v44: CGFloat = ((5.45 + (nose * 0.75)) - 0.75) + 0.12
    let v45: CGFloat = ((-0.75 + nosy) - 0.5) + 0.16
    let v46: CGFloat = (5.45 + (nose * 0.75)) - 0.75
    let v47: CGFloat = ((5.45 + (nose * 0.75)) - 0.75) - 0.12
    let v48: CGFloat = ((5.45 + (nose * 0.75)) - 0.75) - 0.21
    let v49: CGFloat = ((-0.75 + nosy) - 0.5) - 0.09
    let v50: CGFloat = ((-0.75 + nosy) - 0.5) - 0.16
    let v51: CGFloat = (4.9 + chin) + 0.2
    let v52: CGFloat = 3.9 + chin
    let v53: CGFloat = -6.4 - (jaw * 0.3)
    let v54: CGFloat = (-4.6 - jaw) - 0.4
    let v55: CGFloat = -3.8 - (jaw * 0.5)
    let v56: CGFloat = -3.7 - (jaw * 0.5)
    let capc = hex(["7a3a2a", "3a4a5a", "4a5240", "5a4a3a"][k % 4])
    let v57: CGFloat = -5.2 - (jaw * 0.3)
    let v58: CGFloat = (5.45 + (nose * 0.75)) + 0.6
    let v59: CGFloat = (-0.75 + nosy) - 0.6
    let g1 = SKNode(); g1.position = CGPoint(x: -0.9, y: 45.6); g1.name = "armL"; rig.addChild(g1)
    blob(g1, [0, -2.4, 1, 2, -3, -5, -2, -10.6, 1, 1.7, -10.8, 2, 2.7, -5, 2.4, 1, 2, 0, 2.9, -2.4, 1, 4], coatD, coatE, 0.3)
    blob(g1, [0, -2.4, 1, 2, -3, -5, -2, -10.6, 1, -0.8, -10.7, 2, -1.7, -5, -1.2, 1.6, 4], hex("000000"), .clear, 0, 0.16)
    let g2 = SKNode(); g2.position = CGPoint(x: -0.1, y: -10.5); g2.name = "foreL"; g1.addChild(g2)
    if (k % 2 == 0) == true {
    blob(g2, [0, -1.8, 0.4, 2, -2, -4.5, -1.4, -9.2, 1, 1.2, -9.2, 2, 1.8, -4, 1.8, 0.4, 4], skinD, skinE, 0.26)
    blob(g2, [0, -2, 0.7, 2, -2.2, -1.6, -2, -3.6, 1, -1.2, -2.7, 1, -0.5, -4.4, 1, 0.4, -3, 1, 1.1, -4.1, 1, 1.9, -2.8, 2, 2.1, -1, 2, 0.7, 2, 0, 2, -2, 0.7, 4], coatD, coatE, 0.3)
    } else {
    blob(g2, [0, -2, 0.7, 2, -2.3, -4.5, -1.5, -9.2, 1, 1.3, -9.2, 2, 2.1, -4, 2, 0.7, 2, 0, 2, -2, 0.7, 4], coatD, coatE, 0.3)
    blob(g2, [0, -1.6, -8.2, 1, 1.4, -8.2, 1, 1.3, -9.3, 1, -1.5, -9.3, 4], hex("000000"), .clear, 0, 0.3)
    }
    blob(g2, [0, -1.25, -9, 2, -1.7, -10.6, -1.3, -11.8, 2, -0.9, -12.9, 0.2, -12.8, 2, 1.3, -12.7, 1.5, -11.6, 2, 1.5, -11, 1.1, -10.7, 2, 1.9, -10.2, 1.7, -9.5, 2, 1.5, -9, 1.1, -9, 4], skinD, skinE, 0.26)
    blob(g2, [0, 1.1, -10.7, 2, 0.5, -10.5, 0.2, -9.9], .clear, skinE, 0.24, 0.8)
    blob(g2, [0, -0.6, -12.6, 1, -0.5, -11.7], .clear, skinE, 0.22, 0.6)
    blob(g2, [0, 0.3, -12.7, 1, 0.3, -11.8], .clear, skinE, 0.22, 0.6)
    blob(g2, [0, -1.2, -1, 2, 0.2, -0.3, 1.4, -1.2], .clear, hex("000000"), 0.3, 0.22)
    blob(g2, [0, -1, -2.3, 2, 0.3, -1.7, 1.2, -2.4], .clear, hex("000000"), 0.28, 0.14)
    let g3 = SKNode(); g3.position = CGPoint(x: -0.5, y: 29.1); g3.name = "legL"; rig.addChild(g3)
    blob(g3, [0, -3.2, 1.6, 2, -4, -6, -2.7, -14.2, 1, 2.4, -14.6, 2, 3.7, -6, 3.3, 1.6, 4], trD, trE, 0.3)
    blob(g3, [0, -3.2, 1.6, 2, -4, -6, -2.7, -14.2, 1, -1.2, -14.3, 2, -2.3, -6, -1.5, 1.6, 4], hex("000000"), .clear, 0, 0.17)
    let g4 = SKNode(); g4.position = CGPoint(x: -0.15, y: -14.4); g4.name = "shinL"; g3.addChild(g4)
    if k % 5 == 1 {
    blob(g4, [0, -2.2, 0.4, 2, -2.7, -5, -1.6, -11.4, 1, 1.3, -11.4, 2, 2, -4.5, 2.2, 0.4, 4], skinD, skinE, 0.26)
    blob(g4, [0, -2.6, 0.9, 2, -3, -2.2, -2.7, -5, 1, -1.7, -4, 1, -0.9, -6.1, 1, 0.2, -4.4, 1, 1.2, -5.7, 1, 2.5, -4.2, 2, 2.6, -2, 2.6, 0.9, 2, 0, 2.3, -2.6, 0.9, 4], trD, trE, 0.3)
    } else {
    blob(g4, [0, -2.6, 0.9, 2, -3.2, -5, -1.9, -11.4, 1, 1.6, -11.4, 2, 2.5, -4.5, 2.6, 0.9, 2, 0, 2.3, -2.6, 0.9, 4], trD, trE, 0.3)
    blob(g4, [0, -2.6, 0.9, 2, -3.2, -5, -1.9, -11.4, 1, -0.7, -11.4, 2, -1.8, -5, -1.2, 1.4, 4], hex("000000"), .clear, 0, 0.17)
    }
    if (k + 0) % 3 == 0 {
    oval(g4, 0.7, 0.3, 3, 2.6, hex("000000"), .clear, 0, 0.3)
    }
    blob(g4, [0, -1.6, -0.6, 2, -0.2, 0.2, 1.2, -0.8], .clear, hex("000000"), 0.3, 0.2)
    blob(g4, [0, -1.2, -9.6, 2, 0.2, -10.2, 1.3, -9.7], .clear, hex("000000"), 0.3, 0.2)
    blob(g3, [0, 2.6, -1, 2, 3, -6, 2, -13.4], .clear, hex("ffffff"), 0.5, 0.06)
    blob(g4, [0, -2, -10.3, 1, -2.5, -14, 2, -2.5, -14.7, -1.8, -14.7, 1, 5.2, -14.7, 2, 6.2, -14.6, 5.9, -13.4, 2, 5.3, -12.2, 3.2, -11.6, 1, 2, -10.2, 4], dim(shoe, 0.25), hex("0c0b0a"), 0.4)
    blob(g4, [0, -2.5, -14, 1, 5.9, -14, 1, 5.7, -14.7, 1, -1.9, -14.7, 4], hex("000000"), .clear, 0, 0.5)
    blob(g4, [0, 0.3, -11.2, 1, 2.3, -11.9], .clear, hex("8a8274"), 0.3, 0.6)
    blob(g4, [0, 1, -11.9, 1, 3, -12.4], .clear, hex("8a8274"), 0.3, 0.6)
    if pack {
    blob(rig, [0, -4.6, 45, 2, -9.6, 44.6, -9.9, 39, 1, -9.7, 31.6, 2, -9.5, 29.6, -7.4, 29.6, 1, -4.2, 29.8, 4], hex("4a5a44"), hex("1c241c"), 0.45)
    blob(rig, [0, -9.5, 36.2, 1, -5, 36, 1, -5, 31.2, 1, -9.3, 31.4, 4], hex("3a4a38"), hex("1c241c"), 0.35)
    blob(rig, [0, -9.9, 39, 1, -9.7, 31.6, 2, -9.5, 29.6, -7.4, 29.6, 1, -7.2, 30.6, 2, -8.6, 31, -8.7, 39, 4], hex("000000"), .clear, 0, 0.2)
    blob(rig, [0, -8.8, 42.6, 1, -5, 42.2], .clear, hex("2a3428"), 0.5)
    }
    let g5 = SKNode(); g5.position = CGPoint(x: 0.5, y: 29.1); g5.name = "legR"; rig.addChild(g5)
    blob(g5, [0, -3.2, 1.6, 2, -4, -6, -2.7, -14.2, 1, 2.4, -14.6, 2, 3.7, -6, 3.3, 1.6, 4], trousers, trE, 0.3)
    blob(g5, [0, -3.2, 1.6, 2, -4, -6, -2.7, -14.2, 1, -1.2, -14.3, 2, -2.3, -6, -1.5, 1.6, 4], hex("000000"), .clear, 0, 0.17)
    let g6 = SKNode(); g6.position = CGPoint(x: -0.15, y: -14.4); g6.name = "shinR"; g5.addChild(g6)
    if k % 5 == 3 {
    blob(g6, [0, -2.2, 0.4, 2, -2.7, -5, -1.6, -11.4, 1, 1.3, -11.4, 2, 2, -4.5, 2.2, 0.4, 4], skin, skinE, 0.26)
    blob(g6, [0, -2.6, 0.9, 2, -3, -2.2, -2.7, -5, 1, -1.7, -4, 1, -0.9, -6.1, 1, 0.2, -4.4, 1, 1.2, -5.7, 1, 2.5, -4.2, 2, 2.6, -2, 2.6, 0.9, 2, 0, 2.3, -2.6, 0.9, 4], trousers, trE, 0.3)
    } else {
    blob(g6, [0, -2.6, 0.9, 2, -3.2, -5, -1.9, -11.4, 1, 1.6, -11.4, 2, 2.5, -4.5, 2.6, 0.9, 2, 0, 2.3, -2.6, 0.9, 4], trousers, trE, 0.3)
    blob(g6, [0, -2.6, 0.9, 2, -3.2, -5, -1.9, -11.4, 1, -0.7, -11.4, 2, -1.8, -5, -1.2, 1.4, 4], hex("000000"), .clear, 0, 0.17)
    }
    if (k + 1) % 3 == 0 {
    oval(g6, 0.7, 0.3, 3, 2.6, hex("000000"), .clear, 0, 0.3)
    }
    blob(g6, [0, -1.6, -0.6, 2, -0.2, 0.2, 1.2, -0.8], .clear, hex("000000"), 0.3, 0.2)
    blob(g6, [0, -1.2, -9.6, 2, 0.2, -10.2, 1.3, -9.7], .clear, hex("000000"), 0.3, 0.2)
    blob(g5, [0, 2.6, -1, 2, 3, -6, 2, -13.4], .clear, hex("ffffff"), 0.5, 0.06)
    blob(g6, [0, -2, -10.3, 1, -2.5, -14, 2, -2.5, -14.7, -1.8, -14.7, 1, 5.2, -14.7, 2, 6.2, -14.6, 5.9, -13.4, 2, 5.3, -12.2, 3.2, -11.6, 1, 2, -10.2, 4], shoe, hex("0c0b0a"), 0.4)
    blob(g6, [0, -2.5, -14, 1, 5.9, -14, 1, 5.7, -14.7, 1, -1.9, -14.7, 4], hex("000000"), .clear, 0, 0.5)
    blob(g6, [0, 0.3, -11.2, 1, 2.3, -11.9], .clear, hex("8a8274"), 0.3, 0.6)
    blob(g6, [0, 1, -11.9, 1, 3, -12.4], .clear, hex("8a8274"), 0.3, 0.6)
    if k % 2 == 0 {
    blob(rig, [0, -2.4, 48, 2, v7, 46.8, v8, 41, 2, v9, 35, -4.3, 30, 1, -4.7, 25.3, 1, -2.9, 25, 1, -2.1, 23.2, 1, -0.9, 24.9, 1, v10, 25.5, 2, v11, 31, v12, 36, 2, v13, 41.5, 3.6, 46.2, 1, 1.6, 48.2, 4], coat, coatE, 0.3)
    } else {
    blob(rig, [0, -2.4, 48, 2, v7, 46.8, v8, 41, 2, v9, 35, -4.3, 30, 1, -4.7, 25.3, 1, 1.6, 24.7, 1, 2.3, 26.4, 1, 3, 24.6, 1, v10, 25.5, 2, v11, 31, v12, 36, 2, v13, 41.5, 3.6, 46.2, 1, 1.6, 48.2, 4], coat, coatE, 0.3)
    }
    blob(rig, [0, -2.4, 48, 2, v7, 46.8, v8, 41, 2, v9, 35, -4.3, 30, 1, -4.7, 25.3, 1, -2.9, 25.2, 2, -3.3, 35, v14, 41, 2, -2.8, 46, -1.2, 48.1, 4], hex("000000"), .clear, 0, 0.2)
    blob(rig, [0, 3.3, 45.4, 1, v15, 36, 1, v16, 25.8], .clear, hex("000000"), 0.4, 0.4)
    blob(rig, [0, v17, 36, 2, v18, 41.5, 3.5, 45.6], .clear, hex("ffffff"), 0.5, 0.07)
    blob(rig, [0, -0.4, 32.6, 1, 3.2, 32.4, 1, 3.3, 31.2, 1, -0.3, 31.3, 4], hex("000000"), .clear, 0, 0.26)
    blob(rig, [0, -0.3, 31.3, 1, -0.1, 28, 1, 3.3, 27.9, 1, 3.3, 31.2], .clear, hex("000000"), 0.3, 0.3)
    oval(rig, -1.6, 38.6, 3.4, 4.6, hex("000000"), .clear, 0, 0.16)
    oval(rig, 1.9, 29.6, 2.6, 2, hex("000000"), .clear, 0, 0.2)
    blob(rig, [0, -3.9, 31.6, 2, -1.6, 30.6, 0.4, 31.5], .clear, hex("000000"), 0.3, 0.2)
    blob(rig, [0, -4, 29.6, 2, -2.2, 28.8, -0.6, 29.6], .clear, hex("000000"), 0.3, 0.16)
    blob(rig, [0, v19, 44.2, 2, -2.2, 45.6, 0.2, 44.9], .clear, hex("000000"), 0.3, 0.2)
    if k % 3 == 1 {
    blob(rig, [0, -2.6, 36.6, 1, 0.4, 36.9, 1, 0.2, 33.6, 1, -2.8, 33.4, 4], shirt, coatE, 0.35)
    blob(rig, [0, -2.3, 36.1, 1, 0, 36.3], .clear, hex("000000"), 0.25, 0.5)
    blob(rig, [0, -2.4, 34, 1, -0.1, 34.2], .clear, hex("000000"), 0.25, 0.5)
    }
    if gear.contains("vest") {
    blob(rig, [0, v19, 45.2, 1, 3.4, 45.4, 2, v20, 41, v21, 36, 1, v21, 30.6, 1, -4.6, 30.4, 2, v22, 38, v19, 45.2, 4], hex("2a3030"), hex("0c0e0e"), 0.5)
    blob(rig, [0, -0.6, 40.6, 1, 3.6, 40.4, 1, 3.7, 36.6, 1, -0.5, 36.8, 4], hex("3a4242"), hex("0c0e0e"), 0.35)
    blob(rig, [0, -0.6, 35.4, 1, 3.6, 35.2, 1, 3.7, 31.8, 1, -0.5, 32, 4], hex("3a4242"), hex("0c0e0e"), 0.35)
    blob(rig, [0, -4.4, 42.6, 1, 3.9, 42.8], .clear, hex("0c0e0e"), 0.6, 0.7)
    }
    blob(rig, [0, -2.3, 46.4, 1, -2.7, 50.6, 1, 1.7, 49.8, 1, 2, 46.4, 4], skin, skinE, 0.24)
    blob(rig, [0, -2.6, 50, 1, 1.7, 49.4, 1, 1.8, 48, 1, -2.5, 48.4, 4], hex("000000"), .clear, 0, 0.24)
    blob(rig, [0, 1.3, 48.4, 1, 3.6, 46.2, 1, 2.3, 44, 1, 0.8, 46.2, 4], shirt, coatE, 0.3)
    blob(rig, [0, -2.7, 48.3, 1, 1.5, 48.7, 1, 3.4, 46.5, 1, 1.2, 45.5, 1, -2.4, 46.5, 4], coatC, coatE, 0.3)
    if k % 4 == 1 {
    blob(rig, [0, -3.5, 50.3, 1, 2.7, 49.7, 1, 3.5, 46.4, 1, -3.7, 46, 4], scarfc, hex("14120f"), 0.4)
    blob(rig, [0, 1.1, 46.8, 1, 3.5, 46.5, 1, 4.1, 38.4, 1, 3.3, 39.2, 1, 2.7, 38, 1, 1.9, 38.8, 4], scarfc, hex("14120f"), 0.4)
    blob(rig, [0, -3.4, 48.6, 1, 2.9, 48], .clear, hex("000000"), 0.3, 0.35)
    }
    let g23 = SKNode(); g23.position = CGPoint(x: 0.45, y: 53.75); g23.name = "head"; g23.setScale(0.88); rig.addChild(g23)
    blob(g23, [0, -4.8, 0.4, 3, -5, 4, -1.8, 6, 0.6, 5.8, 3, 2.6, 5.7, 4, 4.6, 4.2, 2.9, 2, v24, 2.4, v25, 1.9, 2, 4.2, 1.6, 4.2, 1.2, 2, v26, 0.3, v27, v28, 2, v29, v30, v31, v32, 1, 4.6, -1.35, 2, 4.75, -1.7, 4.9, -2, 2, 4.85, -2.3, 4.4, -2.5, 2, 4.85, -2.7, 4.75, -3.05, 2, 4.3, -3.3, 4.3, -3.7, 2, v33, -4.6, v34, -5.4, 2, 2.6, v35, 0.4, v36, 1, -1.4, v37, 1, -3.6, -3.9, 2, -4.7, -2, -4.8, 0.4, 4], skin, skinE, 0.28)
    blob(g23, [0, -4.8, 0.4, 3, -5, 4, -1.8, 6, 0.6, 5.8, 2, -2.6, 4.6, -2.6, 0.6, 1, -1.4, v37, 1, -3.6, -3.9, 2, -4.7, -2, -4.8, 0.4, 4], hex("000000"), .clear, 0, 0.13)
    blob(g23, [0, 0.4, v36, 2, 2.6, v35, v34, -5.4, 1, 3.4, -4.4, 2, 2, -4.4, 0.2, -3.4, 4], hex("000000"), .clear, 0, 0.14)
    oval(g23, 1.9, -1.9, 2.6, 2.4, hex("000000"), .clear, 0, 0.06)
    oval(g23, 3.2, 1, 2.1, 1.4, hex("000000"), .clear, 0, 0.2)
    oval(g23, 3.3, 0.95, 1.1, 0.66, hex("ddd6c8"))
    oval(g23, 3.58, 0.95, 0.6, 0.66, hex("2a1e16"))
    blob(g23, [0, 2.6, 1.25, 2, 3.3, 1.6, 4, 1.15], .clear, hex("1a1410"), 0.3)
    blob(g23, [0, 2.4, 2.15, 2, 3.4, 2.55, v38, 2.2], .clear, hair, 0.6)
    blob(g23, [0, 4.3, 0.9, 2, 4.4, -0.2, v39, v40], .clear, hex("000000"), 0.35, 0.12)
    blob(g23, [0, v41, v42, 3, v41, v43, v44, v45, v46, v45, 3, v47, v45, v48, v43, v48, v42, 3, v48, v49, v47, v50, v46, v50, 3, v44, v50, v41, v49, v41, v42, 4], hex("2a1410"), .clear, 0, 0.55)
    blob(g23, [0, 3.55, -2.6, 2, 4, -2.45, 4.42, -2.5], .clear, hex("5a2a24"), 0.34)
    blob(g23, [0, 3.9, -3.3, 1, 4.5, -3.2], .clear, hex("000000"), 0.28, 0.13)
    if k % 3 == 0 {
    blob(g23, [0, -0.6, -1.9, 1, 3.4, -2.4, 1, 4.3, -3.6, 2, v51, -4.7, v52, -5.8, 2, 2.6, v53, 0.3, v54, 1, -1.5, v55, 4], hair, dim(hair, 0.4), 0.3)
    blob(g23, [0, 3.5, -1.45, 1, 4.95, -1.6, 1, 4.7, -2.3, 1, 3.4, -2.2, 4], hair)
    } else {
    if k % 3 == 2 {
    blob(g23, [0, -0.2, -2.6, 1, 3.6, -2.9, 1, 4.3, -3.7, 2, v33, -4.6, v34, -5.4, 2, 2.6, v35, 0.4, v36, 1, -1.2, v56, 4], hex("000000"), .clear, 0, 0.2)
    }
    }
    let style = [0, 1, 4, 2, 3][k % 5]
    switch style {
    case 0:
    oval(g23, -0.9, -0.1, 1.9, 2.8, skin, skinE, 0.26)
    blob(g23, [0, -0.6, 0.6, 2, -1.5, 0.2, -0.8, -0.8], .clear, skinE, 0.3, 0.8)
    blob(g23, [0, 4.25, 3.2, 3, 4.3, 5.4, 2.8, 6.5, 0.7, 6.45, 3, -2.4, 6.6, -5.6, 4.4, -5.05, -0.4, 1, -4.4, -2.9, 1, -2.9, -2.7, 1, -2.5, 0.6, 2, -1.7, 2, -0.2, 1.9, 1, 0.5, 0.5, 1, 1.1, 0.6, 1, 1.3, 3, 2, 2.8, 3.9, 4.25, 3.2, 4], hair, dim(hair, 0.45), 0.35)
    blob(g23, [0, -3.4, 4.4, 2, -0.6, 5.7, 2.4, 5], .clear, hex("ffffff"), 0.4, 0.1)
    case 1:
    blob(g23, [0, 4.25, 3.2, 3, 4.3, 5.4, 2.8, 6.5, 0.7, 6.45, 3, -2.4, 6.6, -5.9, 4.4, -5.5, -0.4, 1, -5.9, -7.6, 2, -4.2, -8.9, -2.3, -7.7, 1, -1.3, -1.2, 2, -0.4, 0.6, 0.5, 0.5, 1, 1.1, 0.6, 1, 1.3, 3, 2, 2.8, 3.9, 4.25, 3.2, 4], hair, dim(hair, 0.45), 0.35)
    blob(g23, [0, -4.2, 1, 1, -4.6, -7], .clear, hex("000000"), 0.35, 0.25)
    blob(g23, [0, -2.8, 1, 1, -3.2, -7.4], .clear, hex("000000"), 0.35, 0.2)
    blob(g23, [0, -3.4, 4.4, 2, -0.6, 5.7, 2.4, 5], .clear, hex("ffffff"), 0.4, 0.1)
    case 2:
    oval(g23, -0.9, -0.1, 1.9, 2.8, skin, skinE, 0.26)
    blob(g23, [0, -0.6, 0.6, 2, -1.5, 0.2, -0.8, -0.8], .clear, skinE, 0.3, 0.8)
    oval(g23, -4.7, 4.9, 4.2, 4, hair, dim(hair, 0.45), 0.35)
    blob(g23, [0, 4.25, 3.2, 3, 4.3, 5.4, 2.8, 6.5, 0.7, 6.45, 3, -2.4, 6.6, -5.6, 4.4, -5.05, -0.4, 1, -4.4, -2.9, 1, -2.9, -2.7, 1, -2.5, 0.6, 2, -1.7, 2, -0.2, 1.9, 1, 0.5, 0.5, 1, 1.1, 0.6, 1, 1.3, 3, 2, 2.8, 3.9, 4.25, 3.2, 4], hair, dim(hair, 0.45), 0.35)
    blob(g23, [0, -3.5, 3.4, 1, -2.9, 5.6], .clear, hex("000000"), 0.4, 0.35)
    case 3:
    oval(g23, -0.9, -0.1, 1.9, 2.8, skin, skinE, 0.26)
    blob(g23, [0, -0.6, 0.6, 2, -1.5, 0.2, -0.8, -0.8], .clear, skinE, 0.3, 0.8)
    blob(g23, [0, -4.95, 1.8, 1, -4.4, -2.9, 1, -2.9, -2.7, 1, -2.5, 0.6, 2, -1.7, 2, -0.2, 1.9, 1, 0.2, 2.9, 2, -2.4, 3.5, -4.95, 1.8, 4], hair, dim(hair, 0.45), 0.3)
    blob(g23, [0, -1.6, 5.1, 2, 1, 5.5, 2.8, 4.6], .clear, hex("ffffff"), 0.5, 0.12)
    default:
    oval(g23, -0.9, -0.1, 1.9, 2.8, skin, skinE, 0.26)
    blob(g23, [0, -0.6, 0.6, 2, -1.5, 0.2, -0.8, -0.8], .clear, skinE, 0.3, 0.8)
    blob(g23, [0, -4.95, 0.2, 1, -4.4, -2.9, 1, -2.9, -2.7, 1, -2.6, 0.4, 4], hair)
    blob(g23, [0, 4.55, 2.5, 3, 4.6, 5.7, 2.8, 7, 0.6, 7, 3, -2.7, 7.1, -5.7, 4.8, -5.3, 1, 1, -5, 0.1, 1, 4.7, 1.8, 4], capc, dim(capc, 0.5), 0.4)
    blob(g23, [0, -5.3, 1.3, 1, 4.65, 3, 1, 4.75, 1.7, 1, -5.05, 0, 4], dim(capc, 0.22))
    blob(g23, [0, -4.2, 0.4, 1, -4.3, 1.5], .clear, hex("000000"), 0.25, 0.3)
    blob(g23, [0, -2.6, 0.67, 1, -2.7, 1.77], .clear, hex("000000"), 0.25, 0.3)
    blob(g23, [0, -1, 0.94, 1, -1.1, 2.04], .clear, hex("000000"), 0.25, 0.3)
    blob(g23, [0, 0.6, 1.21, 1, 0.5, 2.31], .clear, hex("000000"), 0.25, 0.3)
    blob(g23, [0, 2.2, 1.48, 1, 2.1, 2.58], .clear, hex("000000"), 0.25, 0.3)
    blob(g23, [0, 3.8, 1.75, 1, 3.7, 2.85], .clear, hex("000000"), 0.25, 0.3)
    }
    if k % 4 == 2 {
    blob(g23, [0, 2.3, 1.75, 1, 4.25, 1.7, 1, 4.2, 0.2, 1, 2.4, 0.25, 4], hex("ffffff", 0.12), hex("15130f"), 0.42)
    blob(g23, [0, 2.3, 1.3, 1, -0.7, 0.9], .clear, hex("15130f"), 0.4)
    }
    // more that tells one face from another: a moustache, stubble along the jaw, an old scar stitched badly, freckles, dark lenses, grey at the temple
    if k % 5 == 1 && k % 3 != 0 { blob(g23, [0, 3.3, -1.95, 2, 4.1, -1.7, 4.75, -2.15], .clear, hair, 0.75) }
    if k % 4 == 3 && k % 3 != 0 { for sx in 0..<9 { oval(g23, 0.6 + CGFloat(sx % 5) * 0.8, -2.6 - CGFloat(sx / 5) * 0.9 - CGFloat(sx % 2) * 0.3, 0.3, 0.3, hair, .clear, 0, 0.55) } }
    if k % 7 == 3 { blob(g23, [0, 1.1, 0.1, 2, 1.9, -0.9, 2.1, -2.1], .clear, hex("b8746a"), 0.32, 0.85); for st in 0..<3 { let ty = -0.4 - CGFloat(st) * 0.6; blob(g23, [0, 1.25 + CGFloat(st) * 0.22, ty, 1, 2.0 + CGFloat(st) * 0.2, ty + 0.25], .clear, hex("7a4a44"), 0.2, 0.8) } }
    if k % 6 == 5 { for fr in 0..<6 { oval(g23, 1.6 + CGFloat(fr % 3) * 0.7, -0.5 - CGFloat(fr / 3) * 0.6 + CGFloat(fr % 2) * 0.2, 0.28, 0.28, hex("8a5a40"), .clear, 0, 0.5) } }
    if k % 8 == 6 { blob(g23, [0, 2.3, 1.75, 1, 4.25, 1.7, 1, 4.2, 0.2, 1, 2.4, 0.25, 4], hex("0c0c10", 0.92), hex("15130f"), 0.42); blob(g23, [0, 2.6, 1.5, 1, 3.3, 1.5], .clear, hex("ffffff"), 0.2, 0.35) }
    if k % 9 == 4 { blob(g23, [0, -1.6, 1.6, 2, -0.6, 2.6, 0.6, 2.3], .clear, hex("c8c4bc"), 0.5, 0.7) }
    if gear.contains("helmet") {
    blob(g23, [0, 5, 2.2, 3, 5, 6.2, 2.9, 7.5, 0.5, 7.5, 3, -3, 7.5, -5.9, 5.2, -5.6, 0.8, 1, -5.4, -0.6, 1, -3, 0.2, 1, 5.2, 1.5, 4], hex("4a5240"), hex("1c2018"), 0.45)
    blob(g23, [0, -3.6, 5.2, 2, -0.4, 6.7, 2.6, 5.8], .clear, hex("ffffff"), 0.5, 0.14)
    blob(g23, [0, -1, 0.6, 1, 1.6, v57], .clear, hex("1c2018"), 0.45, 0.8)
    } else {
    if gear.contains("woolhat") {
    blob(g23, [0, 4.55, 2.5, 3, 4.6, 5.7, 2.8, 7, 0.6, 7, 3, -2.7, 7.1, -5.7, 4.8, -5.3, 1, 1, -5, 0.1, 1, 4.7, 1.8, 4], hex("7a3a2a"), hex("3a1a14"), 0.4)
    blob(g23, [0, -5.3, 1.3, 1, 4.65, 3, 1, 4.75, 1.7, 1, -5.05, 0, 4], hex("5a2a20"))
    }
    }
    if gear.contains("gasmask") {
    blob(g23, [0, 2.1, 0, 1, 4.6, 0.3, 1, v58, v59, 1, 6.3, -3.4, 1, 4.6, -5.3, 1, 2, -4.6, 4], hex("2a2c2a"), hex("0c0c0c"), 0.45)
    oval(g23, 5.7, -4.5, 3, 2.6, hex("3a3e3a"), hex("0c0c0c"), 0.4)
    oval(g23, 3.4, 0.9, 2.5, 2.2, hex("6a7a7a", 0.5), hex("0c0c0c"), 0.45)
    blob(g23, [0, 2.1, -0.4, 1, -4.6, 0.6], .clear, hex("0c0c0c"), 0.5, 0.9)
    blob(g23, [0, 2, -4, 1, -3.4, -3.2], .clear, hex("0c0c0c"), 0.5, 0.9)
    }
    if gear.contains("boots") { for nm in ["shinL", "shinR"] { guard let bs = rig.childNode(withName: ".//" + nm) else { continue }
    blob(bs, [0, -2.4, -6.6, 1, -2.6, -14, 2, -2.6, -14.7, -1.9, -14.7, 1, 5.4, -14.7, 2, 6.5, -14.6, 6.2, -13.3, 2, 5.6, -12, 3.4, -11.4, 1, 2.3, -6.4, 4], hex("3a2a1c"), hex("14100c"), 0.45)
    blob(bs, [0, -2.6, -13.9, 1, 6.2, -13.9, 1, 6, -14.7, 1, -2, -14.7, 4], hex("000000"), .clear, 0, 0.55)
    blob(bs, [0, -2.4, -7.6, 1, 2.3, -7.4], .clear, hex("14100c"), 0.4, 0.7)
    blob(bs, [0, 0.2, -9, 1, 2.4, -9.4], .clear, hex("9a8a6a"), 0.3, 0.7)
    blob(bs, [0, 0.4, -10.4, 1, 2.7, -10.9], .clear, hex("9a8a6a"), 0.3, 0.7)
    } }
    let g60 = SKNode(); g60.position = CGPoint(x: -0.3, y: 45.6); g60.name = "armR"; rig.addChild(g60)
    blob(g60, [0, -2.4, 1, 2, -3, -5, -2, -10.6, 1, 1.7, -10.8, 2, 2.7, -5, 2.4, 1, 2, 0, 2.9, -2.4, 1, 4], coat, coatE, 0.3)
    blob(g60, [0, -2.4, 1, 2, -3, -5, -2, -10.6, 1, -0.8, -10.7, 2, -1.7, -5, -1.2, 1.6, 4], hex("000000"), .clear, 0, 0.16)
    let g61 = SKNode(); g61.position = CGPoint(x: -0.1, y: -10.5); g61.name = "foreR"; g60.addChild(g61)
    if (k % 2 == 0) == false {
    blob(g61, [0, -1.8, 0.4, 2, -2, -4.5, -1.4, -9.2, 1, 1.2, -9.2, 2, 1.8, -4, 1.8, 0.4, 4], skin, skinE, 0.26)
    blob(g61, [0, -2, 0.7, 2, -2.2, -1.6, -2, -3.6, 1, -1.2, -2.7, 1, -0.5, -4.4, 1, 0.4, -3, 1, 1.1, -4.1, 1, 1.9, -2.8, 2, 2.1, -1, 2, 0.7, 2, 0, 2, -2, 0.7, 4], coat, coatE, 0.3)
    } else {
    blob(g61, [0, -2, 0.7, 2, -2.3, -4.5, -1.5, -9.2, 1, 1.3, -9.2, 2, 2.1, -4, 2, 0.7, 2, 0, 2, -2, 0.7, 4], coat, coatE, 0.3)
    blob(g61, [0, -1.6, -8.2, 1, 1.4, -8.2, 1, 1.3, -9.3, 1, -1.5, -9.3, 4], hex("000000"), .clear, 0, 0.3)
    }
    blob(g61, [0, -1.25, -9, 2, -1.7, -10.6, -1.3, -11.8, 2, -0.9, -12.9, 0.2, -12.8, 2, 1.3, -12.7, 1.5, -11.6, 2, 1.5, -11, 1.1, -10.7, 2, 1.9, -10.2, 1.7, -9.5, 2, 1.5, -9, 1.1, -9, 4], skin, skinE, 0.26)
    blob(g61, [0, 1.1, -10.7, 2, 0.5, -10.5, 0.2, -9.9], .clear, skinE, 0.24, 0.8)
    blob(g61, [0, -0.6, -12.6, 1, -0.5, -11.7], .clear, skinE, 0.22, 0.6)
    blob(g61, [0, 0.3, -12.7, 1, 0.3, -11.8], .clear, skinE, 0.22, 0.6)
    blob(g61, [0, -1.2, -1, 2, 0.2, -0.3, 1.4, -1.2], .clear, hex("000000"), 0.3, 0.22)
    blob(g61, [0, -1, -2.3, 2, 0.3, -1.7, 1.2, -2.4], .clear, hex("000000"), 0.28, 0.14)
    stride(n, 0)
  }
  // A person as a dark shape against the light: the crowd at the Relay Station, the people in the openings.
  func shadowPerson(_ k: Int) -> SKNode { let n = SKNode(), dark = hex("14161a"); buildBody(n, dark, dark, dark, k)
    n.enumerateChildNodes(withName: ".//*") { node, _ in if let s = node as? SKShapeNode { if s.fillColor != UIColor.clear { s.fillColor = dark }; s.strokeColor = .clear; s.alpha = 1 } }
    return n }
}
