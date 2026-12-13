import SpriteKit
import UIKit

// What a body does while it works in the house: down on a knee to go through a cupboard, a hammer swung at a board, a shovel driven
// into rubble and heaved, a spoon in a pot, an ear to the radio, sat back on the sofa. Called after the walk has set the limbs.
extension GameScene {
  func workTool(_ n: SKNode, _ kind: String) { guard heroOf(n) == nil, let hand = limb(n, "foreR") else { return }
    if let t = hand.childNode(withName: "tool") { if (t.userData?["k"] as? String ?? "") == kind { return }; t.removeFromParent() }
    guard kind != "" else { return }
    let t = SKNode(); t.name = "tool"; t.userData = ["k": kind]; t.position = CGPoint(x: 0.2, y: -11.4); t.zPosition = 36; hand.addChild(t)
    func bar(_ x: CGFloat, _ y: CGFloat, _ w: CGFloat, _ h: CGFloat, _ c: String) { let s = SKSpriteNode(color: hex(c), size: CGSize(width: w, height: h)); s.position = CGPoint(x: x, y: y); t.addChild(s) }
    switch kind {
    case "hammer": bar(4, 0, 12, 1.6, "8a6a44"); bar(4, 0.6, 12, 0.5, "b89468"); bar(10, 0, 3.2, 6.5, "6a6e74"); bar(10, 2.4, 3.2, 1, "a8acb0")
    case "shovel": t.zRotation = -0.5; bar(6, 0, 30, 1.8, "8a6a44"); bar(6, 0.6, 30, 0.5, "b89468"); bar(-9.5, 0, 3, 4.5, "6a4a30"); bar(24, 0, 9, 6.5, "6a6e74"); bar(24, 2.2, 9, 1, "a8acb0"); bar(28.6, 0, 1.2, 5, "4a4e54")
    case "spoon": bar(3, 0, 9, 1, "a8a498"); bar(8, 0, 2.6, 2, "a8a498")
    default: break } }

  func workPose(_ n: SKNode, _ doing: String, _ t: Double, _ i: Int) { let rig = n.childNode(withName: "rig") ?? n, dir: CGFloat = rig.xScale < 0 ? -1 : 1
    if heroOf(n) != nil { rig.zRotation = 0; let map = ["Searching": "searchlow", "Boarding": "hammer", "Mending": "hammer", "Building": "hammer", "Breaking": "hammer", "Digging": "dig", "Cooking": "cook", "Listening": "searchlow", "Resting": "sit"]
      if var p = map[doing] { let live = figOf(n) != nil
        if doing == "Searching", let g = game, g.s.survivors.indices.contains(i) { let v = g.s.survivors[i], h = SPOTS.first(where: { "!" + $0.id == v.spot })?.h ?? 30, done = 1 - v.busy / max(0.001, workTotal[i] ?? v.busy)
          // a tall thing is gone through from the top down, a low one on the knees
          if h > 52 { p = done < 0.4 ? (live ? "searchhigh" : "search") : (done < 0.75 ? "search" : "searchlow") } else if h >= 30 { p = done < 0.55 ? "search" : "searchlow" } }
        if doing == "Digging", live, game?.has("shovel") != true { p = "dighand" }   // no shovel: down at it with both hands
        heroSet(n, p); if doing == "Resting" { rig.position.y = -11 } }; return }
    func set(_ name: String, _ a: CGFloat) { limb(n, name)?.zRotation = a }
    func kneel() { rig.position.y = -9; set("legR", 1.2); set("shinR", -1.25); set("legL", -0.35); set("shinL", -1.4) }
    switch doing {
    case "Searching": let k = CGFloat(sin(t * 7 + Double(i))); kneel(); rig.zRotation = -0.1 * dir   // on one knee, both hands in it, turning things over
      set("armR", 0.9 + k * 0.3); set("foreR", 0.5 - k * 0.3); set("armL", 0.7 - k * 0.25); set("foreL", 0.6 + k * 0.2); set("head", -0.12); workTool(n, "")
    case "Boarding", "Mending", "Building", "Breaking": let ph = (t * 1.6 + Double(i) * 0.3).truncatingRemainder(dividingBy: 1), k = CGFloat(ph < 0.7 ? ph / 0.7 : 1 - (ph - 0.7) / 0.3)   // the arm goes back slowly and comes down fast
      set("armR", 0.55 + k * 1.15); set("foreR", 0.9 + k * 0.5); set("armL", 1.05); set("foreL", 0.45); set("head", -0.05 - k * 0.06); rig.zRotation = (-0.04 + k * 0.03) * dir; workTool(n, "hammer")
      if doing == "Mending" { rig.position.y = -4; set("legR", 0.5); set("shinR", -0.9); set("legL", -0.2); set("shinL", -0.5) }
    case "Digging": let ph = (t * 0.9 + Double(i) * 0.3).truncatingRemainder(dividingBy: 1)   // drive it in, lean on it, lift and throw
      let drive = CGFloat(ph < 0.35 ? ph / 0.35 : (ph < 0.55 ? 1 : max(0, 1 - (ph - 0.55) / 0.3)))
      rig.zRotation = -(0.1 + drive * 0.3) * dir; rig.position.y = -drive * 4
      set("legR", 0.45 + drive * 0.15); set("shinR", -0.4 - drive * 0.3); set("legL", -0.35); set("shinL", -0.15 - drive * 0.2)
      set("armR", 0.35 + drive * 0.55); set("foreR", 0.75 - drive * 0.35); set("armL", 0.8 + drive * 0.35); set("foreL", 0.35); set("head", -0.1 - drive * 0.1); workTool(n, "shovel")
    case "Cooking": let k = CGFloat(sin(t * 5 + Double(i))); set("armR", 0.85 + k * 0.12); set("foreR", 0.95 + k * 0.22); set("armL", 0.15); set("foreL", 0.4); set("head", -0.14); workTool(n, "spoon")
    case "Listening": kneel(); set("armR", 0.8); set("foreR", 1.25 + CGFloat(sin(t * 2)) * 0.1); set("armL", 0.3); set("foreL", 1.5); set("head", -0.2); workTool(n, "")   // down by the set, a hand on the dial, the other to an ear
    case "Resting": sitPose(n); rig.position.y = -11; rig.zRotation = 0.1 * dir; set("head", 0.12 + CGFloat(sin(t * 0.8 + Double(i))) * 0.03); workTool(n, "")
    default: workTool(n, "") } }
}
