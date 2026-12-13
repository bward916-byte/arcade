import SpriteKit
import UIKit

// The people of the web game, as the web game draws them: every survivor, stranger, raider and guard captured from its 3D figures
// (heroes.js) as one sheet of frames per look in Art/hero_<look>.png. Every sheet has the same grid. A person here is one sprite
// showing one frame; the walk, the work and the fall are picked by name.
let HERO_POSES: [String: (Int, Int)] = ["idle": (0, 4), "walk": (4, 8), "run": (12, 8), "sneak": (20, 8), "sneakidle": (28, 1), "search": (29, 6), "searchlow": (35, 6), "dig": (41, 8),
  "hammer": (49, 8), "cook": (57, 6), "sit": (63, 1), "warm": (64, 4), "sleep": (68, 1), "climb": (69, 8), "bat": (77, 1), "knife": (78, 1), "pistol": (79, 1), "rifle": (80, 1),
  "swing": (81, 6), "stab": (87, 5), "punch": (92, 5), "dead": (97, 1)]
let HERO_RATE: [String: Double] = ["idle": 1.3, "walk": 8.5, "run": 15, "sneak": 8, "search": 5, "searchlow": 5, "dig": 7, "hammer": 9, "cook": 5, "warm": 3, "climb": 9]   // frames a second
let HERO_COLS = 12, HERO_ROWS = 9, HERO_W: CGFloat = 64, HERO_H: CGFloat = 88, HERO_K: CGFloat = 0.83   // the web figure stands a little taller than the rooms here were built for
let HERO_HALF: Set<String> = ["dale", "dale_a", "s0", "s2", "s4", "s6", "s7", "s8", "s9", "r1", "r3", "r4", "r5", "g1"]   // these walks were captured as one step, the rest as two: they play twice as fast to keep pace
var HEROTEX: [String: [SKTexture]] = [:]

func heroFrames(_ look: String) -> [SKTexture]? {
  guard extraOn("hero") else { return nil }
  if let f = HEROTEX[look] { return f.isEmpty ? nil : f }
  guard let img = UIImage(named: "hero_" + look) else { HEROTEX[look] = []; return nil }
  if HEROTEX.count > 14 { HEROTEX.removeAll() }   // a house and a place's worth of faces; the ones on screen are held by their sprites
  let sheet = SKTexture(image: img); var out: [SKTexture] = []
  for i in 0..<(HERO_COLS * HERO_ROWS) { let c = CGFloat(i % HERO_COLS), r = CGFloat(i / HERO_COLS)
    out.append(SKTexture(rect: CGRect(x: c / CGFloat(HERO_COLS), y: 1 - (r + 1) / CGFloat(HERO_ROWS), width: 1 / CGFloat(HERO_COLS), height: 1 / CGFloat(HERO_ROWS)), in: sheet)) }
  HEROTEX[look] = out; return out }

// Which captured look a survivor wears: their own, the armoured one when they have a vest or a helmet on.
func heroLookFor(_ name: String, _ gear: [String]) -> String {
  let base = ["Hank": "dale", "Willow": "noor", "Eli": "teo", "June": "ines", "Bruno": "marcus", "Mira": "asha", "Dale": "dale", "Noor": "noor", "Teo": "teo", "Ines": "ines", "Marek": "marcus", "Asha": "asha"][name] ?? ""
  if base.isEmpty { var h = 0; for u in name.unicodeScalars { h += Int(u.value) }; return "s\(h % 10)" }
  let armoured = base != "asha" && gear.contains(where: { (gearDef($0)?.armor ?? 0) >= 0.3 || $0.contains("helmet") })
  return armoured ? base + "_a" : base }

extension GameScene {
  func heroOf(_ n: SKNode) -> SKSpriteNode? { return (n.childNode(withName: "rig") ?? n).childNode(withName: "hero") as? SKSpriteNode }

  // Stands a captured person in n the way buildBody stands a drawn one: a shadow, a rig that turns, the sprite with its feet at the origin.
  // gear, seed and coat are for the live figure: what is worn, a name of their own to be dealt a look from, the coat the game gave them.
  func heroBuild(_ n: SKNode, _ look: String, gear: [String] = [], seed: String = "", coat: String = "") -> Bool { guard let fr = heroFrames(look) else { return false }
    footShadow(n); let rig = SKNode(); rig.name = "rig"; n.addChild(rig)
    let s = SKSpriteNode(texture: fr[0]); s.name = "hero"; s.size = CGSize(width: HERO_W * HERO_K, height: HERO_H * HERO_K); s.anchorPoint = CGPoint(x: 0.5, y: 1 - 84 / HERO_H)
    s.userData = ["look": look, "pose": "idle", "amp": 0.0, "at": 0.0]; rig.addChild(s)
    if extraOn("live") && RigData.shared.ok { let f = figTake(look + "|" + gear.joined(separator: ",") + "|" + seed + "|" + coat, figLookNamed(look, gear, seed, coat)); f.name = "fig"; f.isHidden = true; n.addChild(f) }   // the live figure waits beside the picture until a pose is asked for
    return true }

  // Shows a pose. ph < 0: the pose runs on the clock at its own rate; otherwise ph (0 to 1) picks how far through it is.
  func heroSet(_ n: SKNode, _ pose: String, _ ph: Double = -1) {
    if HERO_POSES[pose] == nil, let f = n.childNode(withName: "fig") as? FigNode, FIG_LIVE.contains(pose) { f.isHidden = false; heroOf(n)?.isHidden = true; f.pose = pose; f.ph = ph; return }   // a pose only the live figure knows
    guard let s = heroOf(n), let look = s.userData?["look"] as? String, let fr = heroFrames(look), let pr = HERO_POSES[pose] else { return }
    var i = 0
    if ph >= 0 { i = min(pr.1 - 1, Int(ph * Double(pr.1))) } else if pr.1 > 1 { i = Int(clock * (HERO_RATE[pose] ?? 6) * (pose == "walk" && HERO_HALF.contains(look) ? 2 : 1) + Double(look.count)) % pr.1 }
    s.texture = fr[pr.0 + i]
    let lying = pose == "dead" || pose == "sleep"   // those two were captured stood on end; laid back down here, head to the left
    if lying != ((s.userData?["lying"] as? Bool) ?? false) { s.userData?["lying"] = lying
      s.anchorPoint = lying ? CGPoint(x: 36 / HERO_W, y: 1 - 48 / HERO_H) : CGPoint(x: 0.5, y: 1 - 84 / HERO_H); s.zRotation = lying ? -.pi / 2 : 0 }
    s.position.y = pose == "sit" ? 23 : 0   // whoever sits is lowered by the caller for the drawn body's legs; the captured one squats on its own feet
    s.userData?["pose"] = pose
    if let f = n.childNode(withName: "fig") as? FigNode { let live = FIG_LIVE.contains(pose); f.isHidden = !live; s.isHidden = live; if live { f.pose = pose; f.ph = ph } } }
}
