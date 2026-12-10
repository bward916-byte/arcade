import SpriteKit

// Life in a ruin that is not people: rats along the skirting that bolt when you come close (and squeak, which carries a little),
// and the drip of water somewhere.
final class Rat { var x: CGFloat = 0; var floor = 0; var dir: CGFloat = 1; var run: CGFloat = 0; var gone = false; var node: SKNode? }

extension GameScene {
  func setupRats(_ sc: Scav, _ b: SKNode) { sc.rats.removeAll()
    for f in 0..<sc.floors { for _ in 0..<(sc.place.danger >= 3 ? 2 : 1) where rnd() < 0.75 { let r = Rat(); r.floor = f; r.x = 160 + (sc.width - 260) * CGFloat(rnd()); r.dir = rnd() < 0.5 ? -1 : 1
        let n = SKNode(); let body = SKShapeNode(ellipseOf: CGSize(width: 11, height: 5)); body.fillColor = hex("2a2622"); body.strokeColor = .clear; body.position = CGPoint(x: 0, y: 3); n.addChild(body)
        let head = SKShapeNode(ellipseOf: CGSize(width: 5, height: 3.6)); head.fillColor = hex("332e2a"); head.strokeColor = .clear; head.position = CGPoint(x: 6, y: 3.2); n.addChild(head)
        let tail = SKShapeNode(path: { let p = CGMutablePath(); p.move(to: CGPoint(x: -5, y: 2.5)); p.addQuadCurve(to: CGPoint(x: -14, y: 1), control: CGPoint(x: -10, y: 5)); return p }()); tail.strokeColor = hex("5a4a44"); tail.lineWidth = 0.8; n.addChild(tail)
        let eye = SKShapeNode(circleOfRadius: 0.6); eye.fillColor = hex("d8b060"); eye.strokeColor = .clear; eye.position = CGPoint(x: 7.4, y: 3.8); n.addChild(eye)
        n.position = CGPoint(x: r.x, y: scavY(f) + 5); n.xScale = r.dir; n.zPosition = 6; b.addChild(n); r.node = n; sc.rats.append(r) } } }
  func ratsTick(_ sc: Scav, _ d: CGFloat) {
    for r in sc.rats where !r.gone { guard let n = r.node else { continue }
      let near = r.floor == sc.pfloor && abs(r.x - sc.px) < (sc.sneak ? 45 : 85)
      if near && r.run <= 0 { r.run = 1.6; r.dir = r.x >= sc.px ? 1 : -1; Sound.shared.squeak(); scavNoise(sc, r.x, r.floor, 130, "step") }
      if r.run > 0 { r.run -= d; r.x += r.dir * 240 * d; if r.x < 20 || r.x > sc.width - 20 { r.gone = true; n.run(.fadeOut(withDuration: 0.2)) } }
      else { if rnd() < Double(d) * 0.4 { r.dir = -r.dir }; r.x += r.dir * 14 * d; r.x = min(sc.width - 30, max(30, r.x)) }
      n.position = CGPoint(x: r.x, y: scavY(r.floor) + 5 + (r.run > 0 ? CGFloat(abs(sin(clock * 30))) * 1.5 : 0)); n.xScale = r.dir; n.alpha = r.floor == sc.pfloor ? 1 : 0.3 } }
}
