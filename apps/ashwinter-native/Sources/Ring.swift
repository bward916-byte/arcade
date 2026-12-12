import SpriteKit
import UIKit

// A small ring that fills as a piece of work gets done, over the head of whoever is doing it.
// p: how far along, 0 to 1; nil takes the ring away.
func progRing(_ host: SKNode, _ at: CGPoint, _ p: CGFloat?) {
  guard let p = p else { host.childNode(withName: "prog")?.removeFromParent(); return }
  var n = host.childNode(withName: "prog")
  if n == nil { let r = SKNode(); r.name = "prog"; r.zPosition = 44; host.addChild(r); n = r
    let back = SKShapeNode(circleOfRadius: 9); back.fillColor = hex("0c0d10", 0.72); back.strokeColor = hex("5a564c"); back.lineWidth = 1; r.addChild(back)
    let arc = SKShapeNode(); arc.name = "arc"; arc.strokeColor = GOLD; arc.fillColor = .clear; arc.lineWidth = 3; arc.lineCap = .round; r.addChild(arc) }
  n?.position = at
  let f = max(0.02, min(1, p)), steps = max(2, Int(40 * f)), path = CGMutablePath()   // from the top, round the way a clock goes
  for k in 0...steps { let a = CGFloat.pi / 2 - 2 * CGFloat.pi * f * CGFloat(k) / CGFloat(steps), pt = CGPoint(x: cos(a) * 6, y: sin(a) * 6); if k == 0 { path.move(to: pt) } else { path.addLine(to: pt) } }
  (n?.childNode(withName: "arc") as? SKShapeNode)?.path = path }
