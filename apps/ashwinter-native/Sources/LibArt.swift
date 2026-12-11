import SpriteKit
import UIKit

// Pictures brought over from the sprite library (drawn by the other games' own painters, exported to Art/ as lib_*): the rats in the
// ruins, the crows, the dogs gone wild at the kennels, more kinds of dead vehicle on the street, and pine trees along the pavement.
// The vehicles and trees stand like props (web units, ground at ay); the animals are frame runs.
let LIBPROPS: [String: PropInfo] = [
  "lib_minivan": PropInfo(w: 124, h: 55.33, ax: 62, ay: 53.5),
  "lib_van": PropInfo(w: 130, h: 49, ax: 65, ay: 47.2),
  "lib_oldcar": PropInfo(w: 110, h: 43.67, ax: 55, ay: 41.9),
  "lib_bus": PropInfo(w: 186.67, h: 73.33, ax: 93, ay: 71.3),
  "lib_pickup": PropInfo(w: 143.33, h: 49.33, ax: 71.7, ay: 47.5),
  "lib_camper": PropInfo(w: 150, h: 51.67, ax: 75, ay: 49.8),
  "lib_pine_snow": PropInfo(w: 90, h: 136.67, ax: 45, ay: 136.67),
  "lib_pine": PropInfo(w: 90, h: 136.67, ax: 45, ay: 136.67),
]
let LIB_CARS = ["lib_minivan", "lib_van", "lib_oldcar", "lib_pickup", "lib_camper", "lib_bus"]
var LIBFRAMES: [String: [SKTexture]] = [:]

// Every frame of one run, or nil if the pictures are missing.
func libFrames(_ name: String, _ n: Int) -> [SKTexture]? { guard extraOn("libart") else { return nil };
  if let t = LIBFRAMES[name] { return t.isEmpty ? nil : t }
  var out: [SKTexture] = []
  for i in 0..<n { guard let img = UIImage(named: "\(name)_\(i)") else { LIBFRAMES[name] = []; return nil }; out.append(SKTexture(image: img)) }
  LIBFRAMES[name] = out; return out }

extension GameScene {
  // A run of frames standing on its feet at the node's origin, w by h, playing at `per` seconds a frame (0: held on `hold`).
  func libAnim(_ name: String, _ n: Int, _ w: CGFloat, _ h: CGFloat, per: Double, hold: Int = 0) -> SKSpriteNode? {
    guard let fr = libFrames(name, n) else { return nil }
    let s = SKSpriteNode(texture: fr[min(hold, n - 1)]); s.size = CGSize(width: w, height: h); s.anchorPoint = CGPoint(x: 0.5, y: 0)
    if per > 0 { s.run(.repeatForever(.animate(with: fr, timePerFrame: per))) }
    return s }

  // A crow: perched with its wings in, or beating them when it goes up.
  func crowNode() -> SKNode? { guard let s = libAnim("lib_crow", 4, 15, 11.7, per: 0, hold: 3) else { return nil }
    s.name = "crow"; let n = SKNode(); s.position = CGPoint(x: 0, y: 0.5); n.addChild(s); return n }
  func crowFly(_ n: SKNode) { guard let s = n.childNode(withName: "crow") as? SKSpriteNode, let fr = libFrames("lib_crow", 4) else { return }
    s.run(.repeatForever(.animate(with: fr, timePerFrame: 0.07))) }

  // A rat along the skirting, its legs going faster when it bolts.
  func ratNode() -> SKNode? { guard let s = libAnim("lib_rat", 6, 26, 8.7, per: 0.09) else { return nil }
    s.name = "ratspr"; let n = SKNode(); s.position = CGPoint(x: 0, y: -4); n.addChild(s); return n }

  // A dog gone wild: thin, the ribs showing, its lips back. Only the kennel dogs; the household dog keeps its own drawing.
  func feralDog(_ k: Int) -> SKNode? { guard let s = libAnim("lib_dog", 6, 56, 39.5, per: 0.1) else { return nil }
    let n = SKNode(), rig = SKNode(); rig.name = "rig"; n.addChild(rig); footShadow(n, 46)
    s.name = "dogspr"; s.color = hex(["000000", "2a1a10", "1a1a1a", "3a2a18"][k % 4]); s.colorBlendFactor = CGFloat(k % 4) * 0.08; rig.addChild(s)
    let l = SKLabelNode(fontNamed: FONTR); l.name = "tag"; l.fontSize = 10; l.fontColor = INK; l.position = CGPoint(x: 0, y: 48); l.text = ""; n.addChild(l)
    return n }
}
