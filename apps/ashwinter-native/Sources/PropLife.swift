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
    // Candles gutter: the stand's light on the wall behind it jumps and settles, never twice the same
    if name == "dress_candles" {
      let gl = SKSpriteNode(texture: glowTex); gl.size = CGSize(width: 90 * k, height: 80 * k); gl.blendMode = .add; gl.alpha = 0.3; gl.zPosition = 0.01
      gl.position = CGPoint(x: (info.w / 2 - info.ax) * k, y: (info.ay - 12) * k); s.addChild(gl)
      var steps: [SKAction] = []
      for j in 0..<6 { let a: CGFloat = 0.2 + CGFloat(seeded(sd + j * 3)) * 0.22; let t: Double = 0.07 + seeded(sd + j) * 0.22; steps.append(.fadeAlpha(to: a, duration: t)) }
      gl.run(.repeatForever(.sequence(steps)))
      gl.run(.repeatForever(.sequence([.scale(to: 1.06, duration: 0.31), .scale(to: 0.97, duration: 0.23), .scale(to: 1.0, duration: 0.4)])))
    }
    // The fire drum throws sparks: five, each on its own clock, rising off the mouth, drifting, and going out
    if name == "drum" {
      for j in 0..<5 { let e = SKSpriteNode(color: hex(j % 2 == 0 ? "ffb040" : "ff7a20"), size: CGSize(width: 1.3, height: 1.3)); e.blendMode = .add; e.alpha = 0; e.zPosition = 0.01
        let x0: CGFloat = (CGFloat(seeded(sd + j * 11)) - 0.5) * 12 * k, dx: CGFloat = (CGFloat(seeded(sd + j * 7 + 1)) - 0.5) * 22, up: CGFloat = 26 + CGFloat(seeded(sd + j * 5 + 2)) * 30
        let t: Double = 0.9 + seeded(sd + j * 3 + 4) * 0.9, gap: Double = 0.4 + seeded(sd + j * 17) * 2.2, first: Double = seeded(sd + j * 13) * 3
        e.position = CGPoint(x: x0, y: (info.ay - 5) * k); s.addChild(e)
        let rise = SKAction.group([.moveBy(x: dx, y: up, duration: t), .sequence([.wait(forDuration: t * 0.5), .fadeOut(withDuration: t * 0.5)])])
        let loop = SKAction.sequence([.fadeAlpha(to: 0.95, duration: 0.05), rise, .moveBy(x: -dx, y: -up, duration: 0), .wait(forDuration: gap)])
        e.run(.sequence([.wait(forDuration: first), .repeatForever(loop)])) }
    }
    // Where it is warm (Runaway Heat, Outbreak), flies circle over the bins and the dumpster
    if name == "street_bins" || name == "street_dumpster", let camp = game?.s.camp, camp == "heat" || camp == "outbreak" {
      for j in 0..<4 { let f = SKSpriteNode(color: hex("0a0a0a"), size: CGSize(width: 1.1, height: 1.1)); f.zPosition = 0.01
        let cxp: CGFloat = (info.w / 2 - info.ax) * k + (CGFloat(seeded(sd + j * 3)) - 0.5) * info.w * k * 0.5, cyp: CGFloat = info.ay * k + 3 + CGFloat(seeded(sd + j * 5)) * 10
        let fw: CGFloat = 8 + CGFloat(seeded(sd + j * 7)) * 14, fh: CGFloat = 4 + CGFloat(seeded(sd + j * 9)) * 8
        let path = CGPath(ellipseIn: CGRect(x: cxp - fw / 2, y: cyp - fh / 2, width: fw, height: fh), transform: nil)
        let t: Double = 0.9 + seeded(sd + j * 11) * 1.1
        s.addChild(f); f.run(.repeatForever(.follow(path, asOffset: false, orientToPath: false, duration: t))) }
    }
  }
}
