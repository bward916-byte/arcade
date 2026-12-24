import SpriteKit

// Small movements that make standing things look alive. Called once for each picture as it is placed (never in test pictures).
func eased(_ a: SKAction) -> SKAction { a.timingMode = .easeInEaseOut; return a }

extension GameScene {
  func propLife(_ name: String, _ s: SKSpriteNode, _ info: PropInfo, _ k: CGFloat) {
    let sd = Int(abs(s.position.x) * 3 + abs(s.position.y)) + name.count * 7
    let r1 = CGFloat(seeded(sd)), r2 = CGFloat(seeded(sd + 5))
    // What hangs sways: a light on its flex swings like a pendulum from the ceiling, a sign on its rods barely moves
    if name.hasPrefix("deco_wires") || name.hasPrefix("deco_sign") {
      s.anchorPoint = CGPoint(x: s.anchorPoint.x, y: 1); s.position.y += info.ay * k   // turn about the top of the picture, where it is fixed
      let amp: CGFloat = name.hasPrefix("deco_wires") ? 0.035 + r1 * 0.03 : 0.012 + r1 * 0.01
      let d: Double = 1.6 + Double(r2) * 0.9
      let swing = SKAction.sequence([eased(.rotate(toAngle: amp, duration: d)), eased(.rotate(toAngle: -amp, duration: d))])
      s.zRotation = -amp
      s.run(.sequence([.wait(forDuration: Double(r1) * 1.5), .repeatForever(swing)]))
    }
    // Cloth stirs: a curtain or a tarp hung from above breathes in the draught and leans a hair one way, then back
    if (name == "dress_curtain" || name == "dress_tarp") && info.ay < info.h * 0.25 {
      let d: Double = 2.4 + Double(r2) * 1.4
      let breathe = SKAction.sequence([eased(.scaleX(by: 1.014, y: 1.0, duration: d)), eased(.scaleX(by: 1 / 1.014, y: 1.0, duration: d))])
      let lean = SKAction.sequence([eased(.rotate(byAngle: 0.008, duration: d * 1.3)), eased(.rotate(byAngle: -0.008, duration: d * 1.3))])
      s.run(.sequence([.wait(forDuration: Double(r1) * 2), .repeatForever(.group([breathe, lean]))]))
    }
  }
}
