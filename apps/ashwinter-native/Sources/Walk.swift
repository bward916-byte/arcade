import SpriteKit
import UIKit

// Solar Storm, the walk in: one person, a dead ring road, and a house at the far end of it. Played, not watched.
let WALK_LEN: CGFloat = 2500
let WALK_CAPS: [(CGFloat, String)] = [(120, "The car died on the ring road. So did every other one."), (760, "Nobody's phone works. People keep trying them anyway."), (1420, "Something came down past the flats. It is still burning."), (2060, "Calder Row. The house is dark, like all of them.")]

extension GameScene {
  func sky(_ camp: String, to parent: SKNode) {   // what moves in the sky of each ending
    switch camp {
    case "storm": for i in 0..<10 { let b = box(W * CGFloat(i) / 10, H * 0.42, W / 10 + 2, H * 0.52, fill: hex(i % 3 == 0 ? "e6466e" : "5affaa", 0.10), to: parent); b.run(.repeatForever(.sequence([.fadeAlpha(to: 0.25, duration: 1.4 + Double(i % 4) * 0.4), .fadeAlpha(to: 1, duration: 1.7 + Double(i % 3) * 0.3)]))) }
    case "heat": for (k, rr) in [0.30, 0.22, 0.15].enumerated() { let s = SKShapeNode(circleOfRadius: H * CGFloat(rr)); s.fillColor = hex(["ffd98a", "ffe9b0", "fff6d8"][k], k == 2 ? 1 : 0.35); s.strokeColor = .clear; s.position = CGPoint(x: W * 0.5, y: H * 0.62); parent.addChild(s); s.run(.repeatForever(.sequence([.scale(to: 1.04, duration: 2.2), .scale(to: 1, duration: 2.2)]))) }
    case "outbreak": for i in 0..<14 { let d = SKShapeNode(circleOfRadius: 3 + CGFloat(seeded(i)) * 5); d.fillColor = .clear; d.strokeColor = hex("96dc78", 0.5); d.lineWidth = 1.2; let x = CGFloat(seeded(i * 5 + 1)) * W; d.position = CGPoint(x: x, y: -10); parent.addChild(d); let dur = 9 + seeded(i + 30) * 8
        d.run(.sequence([.wait(forDuration: seeded(i + 60) * dur), .repeatForever(.sequence([.move(to: CGPoint(x: x + 30, y: H + 10), duration: dur), .move(to: CGPoint(x: x, y: -10), duration: 0)]))])) }
    case "impact": let st = SKShapeNode(rect: CGRect(x: -110, y: -1.5, width: 110, height: 3), cornerRadius: 1.5); st.fillColor = hex("ffdca0"); st.strokeColor = .clear; st.zRotation = -0.6; parent.addChild(st)
      st.run(.repeatForever(.sequence([.move(to: CGPoint(x: W * 0.95, y: H * 1.05), duration: 0), .move(to: CGPoint(x: W * 0.35, y: H * 0.3), duration: 2.4), .wait(forDuration: 1.6)])))
      let gl = SKShapeNode(circleOfRadius: H * 0.3); gl.fillColor = hex("ff6020", 0.18); gl.strokeColor = .clear; gl.position = CGPoint(x: W * 0.3, y: H * 0.16); parent.addChild(gl); gl.run(.repeatForever(.sequence([.fadeAlpha(to: 0.5, duration: 1.2), .fadeAlpha(to: 1, duration: 1.2)])))
    default: let gl = SKShapeNode(circleOfRadius: H * 0.34); gl.fillColor = hex("d8a070", 0.16); gl.strokeColor = .clear; gl.position = CGPoint(x: W * 0.62, y: H * 0.16); parent.addChild(gl)
      for i in 0..<36 { let d = SKShapeNode(circleOfRadius: 1.3); d.fillColor = hex("c8c2b8", 0.7); d.strokeColor = .clear; let x = CGFloat(seeded(i * 7)) * W; d.position = CGPoint(x: x, y: H + 10); parent.addChild(d); let dur = 7 + seeded(i) * 8
        d.run(.sequence([.wait(forDuration: seeded(i + 90) * dur), .repeatForever(.sequence([.move(to: CGPoint(x: x - 30, y: -10), duration: dur), .move(to: CGPoint(x: x, y: H + 10), duration: 0)]))])) }
    }
  }
  func startWalk() { walkX = 60; walkTX = 60; walkCap = 0; go(.walk) }
  func drawWalk() { world.removeAllChildren(); figs.removeAllChildren(); guard let g = game else { return }; let gy = H * 0.3
    gradient("070b1c", "14263a", to: world); sky("storm", to: world); skyline(gy, seed: 31, to: world)
    let road = SKNode(); road.name = "road"; world.addChild(road)
    box(-300, 0, WALK_LEN + 900, gy, fill: hex("121214"), to: road); box(-300, gy - 4, WALK_LEN + 900, 4, fill: hex("2a2a2e"), to: road)
    var x: CGFloat = 0; while x < WALK_LEN + 400 { box(x, gy * 0.5, 46, 3, fill: hex("3a3a30"), to: road); x += 120 }
    let fire = SKShapeNode(circleOfRadius: 90); fire.fillColor = hex("ff7a28", 0.22); fire.strokeColor = .clear; fire.position = CGPoint(x: 1560, y: gy + 30); road.addChild(fire); fire.run(.repeatForever(.sequence([.fadeAlpha(to: 0.55, duration: 0.5), .fadeAlpha(to: 1, duration: 0.7)])))
    for k in 0..<7 { let cx = 230 + CGFloat(k) * 330 + CGFloat(seeded(k + 3)) * 90, col = hex(["3a4450", "503a34", "44483a"][k % 3])
      box(cx, gy + 6, 92, 20, fill: col, stroke: hex("0c0c0e"), r: 5, to: road); box(cx + 20, gy + 26, 46, 16, fill: col, stroke: hex("0c0c0e"), r: 4, to: road); box(cx + 26, gy + 29, 34, 10, fill: hex("11161c"), to: road)
      for wx in [cx + 18, cx + 72] { let w = SKShapeNode(circleOfRadius: 7); w.fillColor = hex("0a0a0b"); w.strokeColor = hex("2a2a2a"); w.position = CGPoint(x: wx, y: gy + 6); road.addChild(w) }
      if k % 2 == 0 { for j in 0..<4 { let s = SKShapeNode(circleOfRadius: 6 + CGFloat(j) * 2); s.fillColor = hex("8a8a8a", 0.28); s.strokeColor = .clear; let p0 = CGPoint(x: cx + 6, y: gy + 26); s.position = p0; road.addChild(s)
          s.run(.sequence([.wait(forDuration: Double(j) * 0.7), .repeatForever(.sequence([.group([.move(to: CGPoint(x: p0.x - 26, y: p0.y + 90), duration: 2.8), .fadeOut(withDuration: 2.8), .scale(to: 2.2, duration: 2.8)]), .group([.move(to: p0, duration: 0), .fadeIn(withDuration: 0), .scale(to: 1, duration: 0)])]))])) } } }
    for k in 0..<7 { let n = person(["5a5448", "476a66", "6a4b5c", "4d5d78"][k % 4], ["c9a07a", "a3744f", "e0b89a"][k % 3], ""); let px = 420 + CGFloat(k) * 300 + CGFloat(seeded(k + 70)) * 80; n.position = CGPoint(x: px, y: gy); road.addChild(n)
      switch k % 4 {
      case 0: n.run(.repeatForever(.sequence([.moveBy(x: 1.6, y: 0, duration: 0.05), .moveBy(x: -1.6, y: 0, duration: 0.05)])))   // shaking
      case 1: n.run(.repeatForever(.sequence([.moveBy(x: 46, y: 0, duration: 1.6), .wait(forDuration: 0.5), .moveBy(x: -46, y: 0, duration: 1.6), .wait(forDuration: 0.8)])))   // pacing
      case 2: n.yScale = 0.72; n.childNode(withName: "armL")?.zRotation = -1.2; n.childNode(withName: "armR")?.zRotation = 1.2   // sat on the kerb, head in hands
      default: n.childNode(withName: "armR")?.zRotation = 2.6; n.run(.repeatForever(.sequence([.rotate(toAngle: 0.04, duration: 0.6), .rotate(toAngle: -0.04, duration: 0.6)]))) } }   // holding a phone up to the sky
    let hxp = WALK_LEN - 60; box(hxp, gy, 150, 120, fill: hex("1c1a18"), stroke: hex("0a0a0a"), to: road); box(hxp + 20, gy, 26, 50, fill: hex("3a2c22"), to: road); box(hxp + 80, gy + 60, 34, 30, fill: hex("11161c"), to: road)
    let rf = SKShapeNode(); let p = CGMutablePath(); p.move(to: CGPoint(x: hxp - 12, y: gy + 120)); p.addLine(to: CGPoint(x: hxp + 75, y: gy + 160)); p.addLine(to: CGPoint(x: hxp + 162, y: gy + 120)); p.closeSubpath(); rf.path = p; rf.fillColor = hex("141110"); rf.strokeColor = .clear; road.addChild(rf)
    let v = g.s.survivors[0], me = person(v.coat, "c9a07a", ""); me.name = "me"; road.addChild(me)
    layoutWalk(0); drawWalkHud() }
  func drawWalkHud() { let L = max(safeL, 12) + 4, R = W - max(safeR, 12) - 4
    box(0, H - H * 0.08, W, H * 0.08, fill: .black); box(0, 0, W, H * 0.08, fill: .black)
    text("tap ahead to walk", L, H * 0.04, 12, DIM, align: .left, font: FONTR); button(R - 110, 4, 110, max(26, H * 0.08 - 8), "Skip the walk", size: 12) { self.endWalk() }
    if msgT > 0 && msg != "" { text(msg, W / 2, H * 0.78, min(20, W / 36), INK, width: W * 0.7) } }
  func layoutWalk(_ t: Double) { guard let road = world.childNode(withName: "road"), let me = road.childNode(withName: "me") else { return }
    road.position = CGPoint(x: -min(max(walkX - W * 0.35, 0), WALK_LEN - W * 0.6), y: 0); me.position = CGPoint(x: walkX, y: H * 0.3)
    let moving = abs(walkX - walkTX) > 2, sw = moving ? CGFloat(sin(t * 10)) * 0.5 : 0; me.childNode(withName: "legL")?.zRotation = sw; me.childNode(withName: "legR")?.zRotation = -sw; me.childNode(withName: "armL")?.zRotation = -sw * 0.8; me.childNode(withName: "armR")?.zRotation = sw * 0.8 }
  func updateWalk(_ dt: Double) { if msgT > 0 { msgT -= dt; if msgT <= 0 { hudT = 1 } }
    if abs(walkX - walkTX) > 2 { walkX += (walkTX > walkX ? 1 : -1) * min(CGFloat(120 * dt), abs(walkTX - walkX)); stepT -= dt; if stepT <= 0 { stepT = 0.42; Sound.shared.step() } }
    if walkCap < WALK_CAPS.count && walkX >= WALK_CAPS[walkCap].0 { msg = WALK_CAPS[walkCap].1; msgT = 6; walkCap += 1; hudT = 1 }
    layoutWalk(clock); hudT += dt; if hudT > 0.4 { hudT = 0; ui.removeAllChildren(); taps.removeAll(); drawWalkHud() }
    if walkX >= WALK_LEN - 50 { endWalk() } }
  func walkTap(_ p: CGPoint) { guard let road = world.childNode(withName: "road") else { return }; walkTX = min(WALK_LEN - 30, max(40, p.x - road.position.x)) }
  func endWalk() { msgT = 0; msg = ""; go(.home) }
}
