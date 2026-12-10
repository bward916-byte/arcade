import SpriteKit
import UIKit

// The title and the five campaign cards, drawn by hand.
extension GameScene {
  func titleFires() {   // the city is still burning, three places along the horizon
    for (i, fx) in [0.1, 0.63, 0.93].enumerated() { let gl = SKSpriteNode(texture: glowTex); gl.size = CGSize(width: H * 1.0, height: H * 0.9); gl.blendMode = .add; gl.position = CGPoint(x: W * CGFloat(fx), y: H * 0.2); world.addChild(gl)
      gl.run(.repeatForever(.sequence([.fadeAlpha(to: 0.5, duration: 0.9 + Double(i) * 0.3), .fadeAlpha(to: 1, duration: 1.2)]))) } }
  func titleHouse() { pen = world; let gy = H * 0.14, x0 = W * 0.075, w: CGFloat = 150, h = H * 0.27
    q(x0, gy, w, h, "0b0a0a"); poly([(x0 - 12, gy + h), (x0 + w / 2, gy + h + 46), (x0 + w + 12, gy + h)], "0b0a0a"); q(x0 + w * 0.68, gy + h + 8, 15, 44, "0b0a0a"); q(x0 + w * 0.68 - 2, gy + h + 50, 19, 4, "0b0a0a")
    let wx = x0 + 34, wy = gy + h * 0.4
    let gl = SKSpriteNode(texture: glowTex); gl.size = CGSize(width: 190, height: 190); gl.blendMode = .add; gl.position = CGPoint(x: wx + 13, y: wy + 15); world.addChild(gl); gl.run(.repeatForever(.sequence([.fadeAlpha(to: 0.7, duration: 0.33), .fadeAlpha(to: 1, duration: 0.46)])))
    q(wx - 2, wy - 2, 30, 34, "1a1410"); q(wx, wy, 26, 30, "e0a860"); q(wx + 12, wy, 2, 30, "1a1410"); q(wx, wy + 14, 26, 2, "1a1410")
    q(x0 + w - 44, gy, 22, 46, "060505"); dot(x0 + w - 27, gy + 22, 1.4, "5a4a30")
    puffs(x0 + w * 0.68 + 7, gy + h + 56, 5, 80, to: world) }

  func cardArt(_ id: String, _ w: CGFloat, _ h: CGFloat) {   // one small picture for each way it ends
    func town(_ seed: Int) { var x: CGFloat = 0; var k = seed; while x < w { let bw = 9 + CGFloat(seeded(k)) * 11, bh = h * (0.14 + CGFloat(seeded(k + 50)) * 0.3); q(x, 0, bw, bh, "08080a"); x += bw + 1; k += 1 } }
    switch id {
    case "storm":
      q(0, 0, w, h, "070b1c"); q(0, 0, w, h * 0.4, "14263a", 0.8)
      for i in 0..<5 { let s = SKSpriteNode(texture: softTex); s.color = hex(i % 2 == 0 ? "5affaa" : "e6466e"); s.colorBlendFactor = 1; s.blendMode = .add; s.size = CGSize(width: w * 0.42, height: h * 1.5); s.alpha = 0.85; s.position = CGPoint(x: w * (0.1 + 0.2 * CGFloat(i)), y: h * 0.8); pen.addChild(s)
        s.run(.repeatForever(.sequence([.fadeAlpha(to: 0.35, duration: 1.5 + Double(i) * 0.4), .fadeAlpha(to: 0.85, duration: 1.8)]))) }
      town(3)
    case "heat":
      q(0, 0, w, h, "f0b060"); q(0, 0, w, h * 0.5, "e08a3c"); soft(w * 0.6, h * 0.56, h * 1.3, h * 1.3, .white, 0.7); dot(w * 0.6, h * 0.56, h * 0.15, "fff0c8")
      poly([(0, 0), (0, h * 0.26), (w * 0.28, h * 0.4), (w * 0.55, h * 0.24), (w * 0.8, h * 0.34), (w, h * 0.28), (w, 0)], "8a4428"); poly([(0, 0), (0, h * 0.12), (w * 0.4, h * 0.2), (w, h * 0.1), (w, 0)], "6a3220")
    case "outbreak":
      q(0, 0, w, h, "121c16"); q(0, 0, w, h * 0.3, "1e2c22")
      for i in 0..<7 { let u = CGFloat(seeded(i * 3 + 1)), v = CGFloat(seeded(i * 5 + 2)), r = 4 + CGFloat(seeded(i + 9)) * 9; let cx = w * (0.1 + u * 0.8), cy = h * (0.2 + v * 0.65)
        let ring = SKShapeNode(circleOfRadius: r); ring.fillColor = hex("96dc78", 0.08); ring.strokeColor = hex("96dc78", 0.7); ring.lineWidth = 1; ring.position = CGPoint(x: cx, y: cy); pen.addChild(ring)
        for j in 0..<7 { let a = CGFloat(j) * 0.9; dot(cx + cos(a) * (r + 3), cy + sin(a) * (r + 3), 1.1, "96dc78", 0.8) }
        ring.run(.repeatForever(.sequence([.scale(to: 1.12, duration: 1.4 + Double(i) * 0.2), .scale(to: 1, duration: 1.4)]))) }
    case "impact":
      q(0, 0, w, h, "1a1420"); q(0, 0, w, h * 0.5, "6a2c20"); q(0, h * 0.42, w, h * 0.12, "3a1c20", 0.7); soft(w * 0.3, h * 0.2, h * 1.4, h * 1.1, hex("ff7030"), 0.7)
      tilt(w * 0.66, h * 0.72, w * 0.55, 2.4, "ffdca0", 0.55, 0.9); tilt(w * 0.72, h * 0.775, w * 0.4, 1, "ffdca0", 0.55, 0.4); dot(w * 0.43, h * 0.47, 3.4, "fff0d0")
      town(21)
    default:
      q(0, 0, w, h, "2a1c1c"); q(0, 0, w, h * 0.5, "6a3a26"); soft(w * 0.6, h * 0.3, h * 1.5, h * 1.2, hex("ffb070"), 0.55)
      q(w * 0.6 - 4, h * 0.18, 8, h * 0.44, "d8a078"); dot(w * 0.6, h * 0.66, h * 0.13, "e8b890"); dot(w * 0.6 - h * 0.11, h * 0.62, h * 0.1, "e0b088"); dot(w * 0.6 + h * 0.11, h * 0.62, h * 0.1, "e0b088"); dot(w * 0.6, h * 0.58, h * 0.11, "c89468")
      dot(w * 0.6 - 9, h * 0.2, 7, "c89468", 0.8); dot(w * 0.6 + 9, h * 0.2, 7, "c89468", 0.8)
      town(40)
      for i in 0..<12 { dot(w * CGFloat(seeded(i * 7 + 2)), h * (0.3 + CGFloat(seeded(i + 4)) * 0.65), 0.9, "d8d4cc", 0.8) }
    } }
}
