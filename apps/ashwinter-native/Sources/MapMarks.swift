import SpriteKit
import UIKit

// How the changes show on the town map
extension GameScene {
  // burned down: the building charred black, a last glow low in it, smoke still going up
  func mapBurnt(_ c: CGPoint, _ bh: CGFloat) {
    soft(c.x, c.y + bh / 2, 34, bh + 14, .black, 0.75); tilt(c.x - 5, c.y + bh * 0.55, 1.6, bh * 0.7, "0c0a09", 0.35); tilt(c.x + 4, c.y + bh * 0.5, 1.6, bh * 0.6, "0c0a09", -0.5)
    let em = SKSpriteNode(texture: glowTex); em.size = CGSize(width: 22, height: 12); em.blendMode = .add; em.color = hex("ff6a20"); em.colorBlendFactor = 1; em.alpha = 0.5; em.position = CGPoint(x: c.x, y: c.y + 3); em.zPosition = 0.4; ui.addChild(em)
    em.run(.repeatForever(.sequence([.fadeAlpha(to: 0.22, duration: 1.3), .fadeAlpha(to: 0.5, duration: 0.9)])))
    for k in 0..<3 { let s = SKSpriteNode(texture: softTex); s.color = hex("8a8a8a"); s.colorBlendFactor = 1; s.size = CGSize(width: 9, height: 9); s.alpha = 0; s.zPosition = 0.45; ui.addChild(s)
      let from = CGPoint(x: c.x + CGFloat(k - 1) * 3, y: c.y + bh * 0.7), up = SKAction.group([.moveBy(x: 7, y: 26, duration: 3.6), .scale(to: 2.4, duration: 3.6), .sequence([.fadeAlpha(to: 0.3, duration: 0.8), .fadeAlpha(to: 0, duration: 2.8)])])
      s.run(.sequence([.wait(forDuration: Double(k) * 1.2), .repeatForever(.sequence([.run { s.position = from; s.setScale(1) }, up]))])) } }
  // raiders moved in: their red rag on a pole over the roof, stirring
  func mapFlag(_ c: CGPoint, _ bh: CGFloat) {
    let n = SKNode(); n.position = CGPoint(x: c.x + 7, y: c.y + bh); n.zPosition = 0.45; n.setScale(2.0); ui.addChild(n)
    let rg = SKSpriteNode(texture: glowTex); rg.size = CGSize(width: 30, height: 30); rg.color = hex("ff3a2a"); rg.colorBlendFactor = 1; rg.blendMode = .add; rg.alpha = 0.28; rg.position = CGPoint(x: c.x, y: c.y + bh / 2); rg.zPosition = 0.2; ui.addChild(rg)   // a red cast over the place they hold
    let pole = SKSpriteNode(color: hex("2a2420"), size: CGSize(width: 1.2, height: 14)); pole.anchorPoint = CGPoint(x: 0.5, y: 0); n.addChild(pole)
    let p = CGMutablePath(); p.move(to: CGPoint(x: 0, y: 0)); p.addLine(to: CGPoint(x: 9, y: -1.5)); p.addLine(to: CGPoint(x: 6.5, y: -3.5)); p.addLine(to: CGPoint(x: 9.5, y: -6)); p.addLine(to: CGPoint(x: 0, y: -6.5)); p.closeSubpath()
    let rag = SKShapeNode(path: p); rag.fillColor = hex("b02a22"); rag.strokeColor = hex("5a1410"); rag.lineWidth = 0.5; rag.position = CGPoint(x: 0.6, y: 14); n.addChild(rag)
    rag.run(.repeatForever(.sequence([.scaleX(to: 0.82, duration: 0.7), .scaleX(to: 1, duration: 0.6)]))) }
}

// Someone lives by this: a folded blanket on the floor beside it, a mug, a candle burning. Seen before it is opened.
extension GameScene {
  func ownedMarks(_ n: SKNode, _ seed: Int) { let side: CGFloat = seed % 2 == 0 ? 1 : -1, m = SKNode(); m.position = CGPoint(x: side * 30, y: 0); m.zPosition = -0.5; n.addChild(m)
    func rect(_ x: CGFloat, _ y: CGFloat, _ w: CGFloat, _ h: CGFloat, _ c: String, _ r: CGFloat = 1) { let s = SKShapeNode(rect: CGRect(x: x, y: y, width: w, height: h), cornerRadius: r); s.fillColor = hex(c); s.strokeColor = hex("14110e", 0.6); s.lineWidth = 0.5; m.addChild(s) }
    let cols = ["5a4a6a", "4a5a48", "6a4a3a"], c = cols[seed % 3]
    rect(-11, 0, 22, 3.2, c, 1.4); rect(-10, 3, 20, 3, c, 1.4); rect(-10, 4.2, 20, 0.6, "d8d0b8", 0)   // the blanket, folded in two, a stripe along it
    rect(13, 0, 4, 4.5, "c8c4b8", 0.8); rect(17, 1.4, 1.6, 2, "c8c4b8", 0.6)   // a mug
    rect(-17, 0, 2.6, 5, "e8e0c8", 0.6)   // a candle stub, lit
    let fl = SKShapeNode(ellipseOf: CGSize(width: 2, height: 3.6)); fl.fillColor = hex("ffc860"); fl.strokeColor = .clear; fl.position = CGPoint(x: -15.7, y: 6.8); m.addChild(fl)
    fl.run(.repeatForever(.sequence([.scaleY(to: 0.8, duration: 0.13), .scaleY(to: 1.1, duration: 0.17), .scaleY(to: 0.95, duration: 0.1)])))
    let gl = SKSpriteNode(texture: glowTex); gl.size = CGSize(width: 34, height: 34); gl.color = hex("ffb050"); gl.colorBlendFactor = 1; gl.blendMode = .add; gl.alpha = 0.3; gl.position = CGPoint(x: -15.7, y: 7); m.addChild(gl)
    gl.run(.repeatForever(.sequence([.fadeAlpha(to: 0.22, duration: 0.4), .fadeAlpha(to: 0.32, duration: 0.5)]))) }
}
