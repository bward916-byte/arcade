import SpriteKit

// Life in a ruin that is not people: rats along the skirting that bolt when you come close (and squeak, which carries a little),
// and the drip of water somewhere.
final class Rat { var x: CGFloat = 0; var floor = 0; var dir: CGFloat = 1; var run: CGFloat = 0; var gone = false; var node: SKNode? }

extension GameScene {
  func setupRats(_ sc: Scav, _ b: SKNode) { guard extraOn("rats") else { return }; sc.rats.removeAll()
    for f in 0..<sc.floors { for _ in 0..<(sc.place.danger >= 3 ? 2 : 1) where rnd() < 0.75 { let r = Rat(); r.floor = f; r.x = 160 + (sc.width - 260) * CGFloat(rnd()); r.dir = rnd() < 0.5 ? -1 : 1
        if let n = ratNode() { n.position = CGPoint(x: r.x, y: scavY(f) + 5); n.xScale = r.dir; n.zPosition = 6; b.addChild(n); r.node = n; sc.rats.append(r); continue }
        let n = SKNode(); let body = SKShapeNode(ellipseOf: CGSize(width: 11, height: 5)); body.fillColor = hex("2a2622"); body.strokeColor = .clear; body.position = CGPoint(x: 0, y: 3); n.addChild(body)
        let head = SKShapeNode(ellipseOf: CGSize(width: 5, height: 3.6)); head.fillColor = hex("332e2a"); head.strokeColor = .clear; head.position = CGPoint(x: 6, y: 3.2); n.addChild(head)
        let tail = SKShapeNode(path: { let p = CGMutablePath(); p.move(to: CGPoint(x: -5, y: 2.5)); p.addQuadCurve(to: CGPoint(x: -14, y: 1), control: CGPoint(x: -10, y: 5)); return p }()); tail.strokeColor = hex("5a4a44"); tail.lineWidth = 0.8; n.addChild(tail)
        let eye = SKShapeNode(circleOfRadius: 0.6); eye.fillColor = hex("d8b060"); eye.strokeColor = .clear; eye.position = CGPoint(x: 7.4, y: 3.8); n.addChild(eye)
        n.position = CGPoint(x: r.x, y: scavY(f) + 5); n.xScale = r.dir; n.zPosition = 6; b.addChild(n); r.node = n; sc.rats.append(r) } } }
  // Cobwebs in the top corners of every floor, and somewhere water coming through the ceiling, a drop at a time.
  func scavDecor(_ sc: Scav, _ b: SKNode) { guard extraOn("decor") else { return };
    for f in 0..<sc.floors { let top = scavY(f) + FH - 10
      for (cx, dir) in [(CGFloat(14), CGFloat(1)), (sc.width - 14, CGFloat(-1))] where rnd() < 0.7 { let p = CGMutablePath()
        for k in 0..<4 { let a = CGFloat(k) * 0.42; p.move(to: CGPoint(x: cx, y: top)); p.addLine(to: CGPoint(x: cx + dir * cos(a) * 30, y: top - sin(a) * 30)) }
        for r in [CGFloat(10), 18, 26] { p.move(to: CGPoint(x: cx + dir * r, y: top)); for k in 1..<4 { let a = CGFloat(k) * 0.42; p.addLine(to: CGPoint(x: cx + dir * cos(a) * r, y: top - sin(a) * r)) } }
        let w = SKShapeNode(path: p); w.strokeColor = hex("b8b4aa", 0.28); w.lineWidth = 0.6; b.addChild(w) } }
    let f = Int(rnd() * Double(sc.floors)) % sc.floors, x = 200 + (sc.width - 300) * CGFloat(rnd()), top = scavY(f) + FH - 12, flo = scavY(f) + 5
    let stain = SKShapeNode(ellipseOf: CGSize(width: 26, height: 6)); stain.fillColor = hex("1a1c1a", 0.5); stain.strokeColor = .clear; stain.position = CGPoint(x: x, y: top + 2); b.addChild(stain)
    let pool = SKShapeNode(ellipseOf: CGSize(width: 22, height: 3)); pool.fillColor = hex("0a0c10", 0.6); pool.strokeColor = hex("6a7a8a", 0.25); pool.position = CGPoint(x: x, y: flo + 1); b.addChild(pool)
    let drop = SKShapeNode(ellipseOf: CGSize(width: 2, height: 3.4)); drop.fillColor = hex("a8c0d4", 0.85); drop.strokeColor = .clear; drop.position = CGPoint(x: x, y: top); b.addChild(drop)
    drop.run(.repeatForever(.sequence([.move(to: CGPoint(x: x, y: top), duration: 0), .fadeIn(withDuration: 0.2), .wait(forDuration: 1.2), .move(to: CGPoint(x: x, y: flo + 2), duration: 0.45), .run { [weak self] in if let sc = self?.scav, sc.pfloor == f, abs(sc.px - x) < 260 { Sound.shared.drip() }; let rg = SKShapeNode(ellipseOf: CGSize(width: 4, height: 1.2)); rg.strokeColor = hex("a8c0d4", 0.7); rg.lineWidth = 0.6; rg.position = CGPoint(x: x, y: flo + 1); b.addChild(rg); rg.run(.sequence([.group([.scale(to: 4, duration: 0.6), .fadeOut(withDuration: 0.6)]), .removeFromParent()])) }, .fadeOut(withDuration: 0.05)]))) }   // and a ring spreading where it lands
  func ratsTick(_ sc: Scav, _ d: CGFloat) {
    for r in sc.rats where !r.gone { guard let n = r.node else { continue }
      let near = r.floor == sc.pfloor && abs(r.x - sc.px) < (sc.sneak ? 45 : 85)
      if near && r.run <= 0 { r.run = 1.6; r.dir = r.x >= sc.px ? 1 : -1; Sound.shared.squeak(); scavNoise(sc, r.x, r.floor, 130, "step") }
      n.childNode(withName: "ratspr")?.speed = r.run > 0 ? 3 : 0.5
      if r.run > 0 { r.run -= d; r.x += r.dir * 240 * d; if r.x < 20 || r.x > sc.width - 20 { r.gone = true; n.run(.fadeOut(withDuration: 0.2)) } }
      else { if rnd() < Double(d) * 0.4 { r.dir = -r.dir }; r.x += r.dir * 14 * d; r.x = min(sc.width - 30, max(30, r.x)) }
      n.position = CGPoint(x: r.x, y: scavY(r.floor) + 5 + (r.run > 0 && n.childNode(withName: "ratspr") == nil ? CGFloat(abs(sin(clock * 30))) * 1.5 : 0)); n.xScale = r.dir; n.alpha = r.floor == sc.pfloor ? 1 : 0.3 } }
}

// Where the power is still on (a hospital, the power station, the bunker...), strip lights burn under the ceilings; now and then the power
// drops out for a while and they go dark with a clunk, and come back flickering.
let POWERED: Set<String> = ["hospital", "powerplant", "substation", "bunker", "military", "police", "radiostation", "jail", "exchange"]
extension GameScene {
  func setupPower(_ sc: Scav, _ b: SKNode) { guard POWERED.contains(sc.place.id) else { return }
    for f in 0..<sc.floors { var x: CGFloat = 200 + CGFloat(rnd()) * 100
      while x < sc.width - 120 { let top = scavY(f) + FH - 6, n = SKNode(); n.name = "plamp"; n.alpha = fx.powerOff > 0 ? 0.06 : 1; b.addChild(n)
        let fix = SKSpriteNode(color: hex("8a8e90"), size: CGSize(width: 40, height: 4)); fix.position = CGPoint(x: x, y: top); n.addChild(fix)
        let tube = SKSpriteNode(color: hex("f4f8f0"), size: CGSize(width: 36, height: 2)); tube.name = "tube"; tube.position = CGPoint(x: x, y: top - 3); n.addChild(tube)
        let gl = SKSpriteNode(texture: softTex); gl.name = "lit"; gl.color = hex("e8f0e0"); gl.colorBlendFactor = 1; gl.blendMode = .add; gl.size = CGSize(width: 260, height: FH * 1.3); gl.alpha = 0.42; gl.position = CGPoint(x: x, y: top - FH * 0.5); n.addChild(gl)
        let pool = SKSpriteNode(texture: softTex); pool.name = "lit"; pool.color = hex("e8f0e0"); pool.colorBlendFactor = 1; pool.blendMode = .add; pool.size = CGSize(width: 160, height: 12); pool.alpha = 0.4; pool.position = CGPoint(x: x, y: scavY(f) + 6); n.addChild(pool)
        x += 280 + CGFloat(rnd()) * 160 } } }
  func powerTick(_ dt: Double, _ sc: Scav) { guard extraOn("blackouts") else { return }; guard POWERED.contains(sc.place.id), let b = world.childNode(withName: "bld") else { return }
    let lamps = b.children.filter { $0.name == "plamp" }
    if fx.powerOff > 0 { fx.powerOff -= dt
      if fx.powerOff <= 0 { fx.powerNext = 60 + rnd() * 90; Sound.shared.click(); for l in lamps { l.removeAllActions(); l.run(.sequence([.fadeAlpha(to: 0.6, duration: 0.05), .fadeAlpha(to: 0.1, duration: 0.08), .fadeAlpha(to: 1, duration: 0.05), .fadeAlpha(to: 0.3, duration: 0.1), .fadeAlpha(to: 1, duration: 0.2)])) }; say("The lights come back") }
      return }
    fx.powerNext -= dt
    if fx.powerNext <= 0 { fx.powerOff = 7 + rnd() * 14; Sound.shared.thud(); for l in lamps { l.removeAllActions(); l.run(.fadeAlpha(to: 0.06, duration: 0.15)) }; say("The power goes") } }
}
