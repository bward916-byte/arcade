import SpriteKit

extension GameScene {
  // Now and then, while it snows, the wind gets up for a few seconds: the whole fall slants and quickens, loose snow races low across the ground, and it is heard.
  // Then it drops and the snow comes straight down again. Never in test pictures.
  func snowGusts() { guard !shotMode else { return }
    let blow = SKAction.run { [weak self] in guard let me = self else { return }
      Sound.shared.wind(0.5)
      for j in 0..<3 { let b = SKSpriteNode(texture: me.softTex); b.size = CGSize(width: me.W * 0.6, height: 14 + CGFloat(j) * 8); b.color = hex("eef2f6"); b.colorBlendFactor = 1; b.alpha = 0; b.zPosition = 1
        b.position = CGPoint(x: me.W * 1.3, y: me.H * (0.16 + 0.07 * CGFloat(j))); me.wxNode.addChild(b)
        let across = SKAction.moveBy(x: -me.W * 1.9, y: 6, duration: 1.5)
        let show = SKAction.sequence([.fadeAlpha(to: 0.13, duration: 0.4), .wait(forDuration: 0.6), .fadeOut(withDuration: 0.5)])
        b.run(.sequence([.wait(forDuration: Double(j) * 0.35), .group([across, show]), .removeFromParent()])) } }
    let lean = SKAction.moveBy(x: -46, y: -6, duration: 0.8); lean.timingMode = .easeIn
    let settle = SKAction.moveBy(x: 46, y: 6, duration: 3.0); settle.timingMode = .easeOut
    let rise = SKAction.group([lean, .speed(to: 1.9, duration: 0.6)]), fall = SKAction.group([settle, .speed(to: 1, duration: 2.0)])
    let gust = SKAction.sequence([.wait(forDuration: 9, withRange: 8), blow, rise, .wait(forDuration: 1.6, withRange: 1.2), fall])
    wxNode.run(.repeatForever(gust), withKey: "gust") }
}
