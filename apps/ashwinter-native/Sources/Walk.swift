import SpriteKit
import UIKit

// Solar Storm, the walk in: one person, a dead ring road, and a house at the far end of it. Played, not watched.
let WALK_LEN: CGFloat = 2500
let WALK_CAPS: [(CGFloat, String)] = [(120, "The car died on the ring road. So did every other one."), (760, "Nobody's phone works. People keep trying them anyway."), (1420, "Something came down past the flats. It is still burning."), (2060, "Calder Row. The house is dark, like all of them.")]

extension GameScene {
  func sky(_ camp: String, to parent: SKNode) {   // what moves in the sky of each ending
    switch camp {
    case "storm": for i in 0..<9 { let a = SKSpriteNode(texture: softTex); a.size = CGSize(width: W * 0.26, height: H * 1.0); a.color = hex(i % 3 == 0 ? "e6466e" : "5affaa"); a.colorBlendFactor = 1; a.blendMode = .add; a.alpha = 0.7
        a.position = CGPoint(x: W * (0.04 + 0.115 * CGFloat(i)), y: H * 0.72); parent.addChild(a); let slow = 5 + Double(i % 3)
        a.run(.repeatForever(.sequence([.fadeAlpha(to: 0.22, duration: 1.6 + Double(i % 4) * 0.5), .fadeAlpha(to: 0.7, duration: 1.9 + Double(i % 3) * 0.4)])))
        a.run(.repeatForever(.sequence([.moveBy(x: 26, y: 0, duration: slow), .moveBy(x: -26, y: 0, duration: slow)]))) }
    case "heat": let s = sunAt(W * 0.5, H * 0.62, H * 0.15, to: parent, tint: "ffe9b0"); s.run(.repeatForever(.sequence([.scale(to: 1.04, duration: 2.2), .scale(to: 1, duration: 2.2)])))
      let hz = SKSpriteNode(texture: glowTex); hz.size = CGSize(width: H * 1.9, height: H * 1.9); hz.blendMode = .add; hz.alpha = 0.55; hz.position = CGPoint(x: W * 0.5, y: H * 0.62); parent.addChild(hz)
    case "outbreak": for i in 0..<14 { let d = SKShapeNode(circleOfRadius: 3 + CGFloat(seeded(i)) * 5); d.fillColor = .clear; d.strokeColor = hex("96dc78", 0.5); d.lineWidth = 1.2; let x = CGFloat(seeded(i * 5 + 1)) * W; d.position = CGPoint(x: x, y: -10); parent.addChild(d); let dur = 9 + seeded(i + 30) * 8
        d.run(.sequence([.wait(forDuration: seeded(i + 60) * dur), .repeatForever(.sequence([.move(to: CGPoint(x: x + 30, y: H + 10), duration: dur), .move(to: CGPoint(x: x, y: -10), duration: 0)]))])) }
    case "impact": let st = SKShapeNode(rect: CGRect(x: -110, y: -1.5, width: 110, height: 3), cornerRadius: 1.5); st.fillColor = hex("ffdca0"); st.strokeColor = .clear; st.zRotation = -0.6; parent.addChild(st)
      st.run(.repeatForever(.sequence([.move(to: CGPoint(x: W * 0.95, y: H * 1.05), duration: 0), .move(to: CGPoint(x: W * 0.35, y: H * 0.3), duration: 2.4), .wait(forDuration: 1.6)])))
      let gl = SKSpriteNode(texture: softTex); gl.size = CGSize(width: H * 1.1, height: H * 1.1); gl.color = hex("ff6020"); gl.colorBlendFactor = 1; gl.blendMode = .add; gl.alpha = 0.6; gl.position = CGPoint(x: W * 0.3, y: H * 0.16); parent.addChild(gl); gl.run(.repeatForever(.sequence([.fadeAlpha(to: 0.5, duration: 1.2), .fadeAlpha(to: 1, duration: 1.2)])))
    default: let gl = SKSpriteNode(texture: softTex); gl.size = CGSize(width: H * 1.2, height: H * 1.2); gl.color = hex("d8a070"); gl.colorBlendFactor = 1; gl.blendMode = .add; gl.alpha = 0.4; gl.position = CGPoint(x: W * 0.62, y: H * 0.16); parent.addChild(gl)
      pen = parent; let mx = W * 0.62, my = H * 0.16;   // what is left of the cloud, a long way off
      let far = SKSpriteNode(texture: mushroomTex()); far.anchorPoint = CGPoint(x: 0.5, y: 0); far.size = CGSize(width: H * 0.4, height: H * 0.44); far.position = CGPoint(x: mx, y: my); far.alpha = 0.85; far.color = hex("6a5a54"); far.colorBlendFactor = 0.45; parent.addChild(far)
      for i in 0..<36 { let d = SKShapeNode(circleOfRadius: 1.3); d.fillColor = hex("c8c2b8", 0.7); d.strokeColor = .clear; let x = CGFloat(seeded(i * 7)) * W; d.position = CGPoint(x: x, y: H + 10); parent.addChild(d); let dur = 7 + seeded(i) * 8
        d.run(.sequence([.wait(forDuration: seeded(i + 90) * dur), .repeatForever(.sequence([.move(to: CGPoint(x: x - 30, y: -10), duration: dur), .move(to: CGPoint(x: x, y: H + 10), duration: 0)]))])) }
    }
  }
  func flame(_ x: CGFloat, _ y: CGFloat, _ w: CGFloat, _ h: CGFloat, _ col: String, _ k: Int, to parent: SKNode) {   // one tongue of fire, standing on its base
    let n = SKNode(); n.position = CGPoint(x: x, y: y); parent.addChild(n)
    let halo = SKSpriteNode(texture: glowTex); halo.size = CGSize(width: h * 2.6, height: h * 2.6); halo.blendMode = .add; halo.alpha = 0.16; halo.position = CGPoint(x: 0, y: h * 0.45); n.addChild(halo)
    let f = SKSpriteNode(texture: flameTex(k % 3)); f.anchorPoint = CGPoint(x: 0.5, y: 0.06); f.size = CGSize(width: w * 1.7, height: h * 1.2); f.color = hex(col); f.colorBlendFactor = 0.18; n.addChild(f)
    let d = 0.09 + Double(k % 4) * 0.03
    f.run(.repeatForever(.sequence([.scaleY(to: 0.72, duration: d), .scaleY(to: 1.16, duration: d * 1.4), .scaleY(to: 0.88, duration: d * 0.8), .scaleY(to: 1.05, duration: d * 1.2)])))
    f.run(.repeatForever(.sequence([.scaleX(to: 0.84, duration: d * 1.7), .scaleX(to: 1.1, duration: d * 2.1)])))
    f.run(.repeatForever(.animate(with: [flameTex(k % 3), flameTex((k + 1) % 3), flameTex((k + 2) % 3)], timePerFrame: 0.13 + d * 0.4)))   // its shape changes as well as its size
    halo.run(.repeatForever(.sequence([.fadeAlpha(to: 0.1, duration: d * 2.3), .fadeAlpha(to: 0.18, duration: d * 1.9)])))
    if h >= 14 && !shotMode { for i in 0..<(h >= 30 ? 4 : 2) {   // sparks going up and out
        let sp = SKSpriteNode(color: hex("ffd890"), size: CGSize(width: 1.3, height: 1.3)); sp.blendMode = .add; sp.alpha = 0; n.addChild(sp)
        let dx = CGFloat(seeded(k * 13 + i * 7)) * h - h * 0.5, up = h * (1.5 + CGFloat(seeded(k + i * 3))), t = 0.8 + seeded(k * 5 + i) * 0.9
        sp.run(.sequence([.wait(forDuration: seeded(k + i * 11) * 1.5), .repeatForever(.sequence([.group([.move(to: CGPoint(x: 0, y: h * 0.5), duration: 0), .fadeAlpha(to: 0.9, duration: 0)]), .group([.moveBy(x: dx, y: up, duration: t), .fadeOut(withDuration: t)]), .wait(forDuration: t * 0.6)]))])) } } }
  func wreck(_ x: CGFloat, _ gy: CGFloat, to road: SKNode) {   // what came down past the flats: a tail section, still burning
    let gl = SKSpriteNode(texture: glowTex); gl.size = CGSize(width: 440, height: 440); gl.blendMode = .add; gl.position = CGPoint(x: x, y: gy + 40); road.addChild(gl)
    gl.run(.repeatForever(.sequence([.fadeAlpha(to: 0.7, duration: 0.21), .fadeAlpha(to: 1, duration: 0.33), .fadeAlpha(to: 0.82, duration: 0.17)])))
    for j in 0..<5 { let s = SKSpriteNode(texture: softTex); s.size = CGSize(width: 30 + CGFloat(j) * 6, height: 30 + CGFloat(j) * 6); s.color = hex("4a4a4e"); s.colorBlendFactor = 1; s.alpha = 0.55; let p0 = CGPoint(x: x + CGFloat(j % 3) * 14 - 14, y: gy + 60); s.position = p0; road.addChild(s)
      s.run(.sequence([.wait(forDuration: Double(j) * 0.8), .repeatForever(.sequence([.group([.move(to: CGPoint(x: p0.x - 70, y: p0.y + 190), duration: 4), .fadeOut(withDuration: 4), .scale(to: 2.6, duration: 4)]), .group([.move(to: p0, duration: 0), .fadeAlpha(to: 0.55, duration: 0), .scale(to: 1, duration: 0)])]))])) }
    let body = SKShapeNode(rect: CGRect(x: -70, y: 0, width: 140, height: 30), cornerRadius: 14); body.fillColor = hex("26282c"); body.strokeColor = hex("0a0a0b"); body.zRotation = -0.16; body.position = CGPoint(x: x, y: gy + 4); road.addChild(body)
    for s in 0..<5 { let seam = SKSpriteNode(color: hex("121316"), size: CGSize(width: 0.8, height: 28)); seam.position = CGPoint(x: -50 + CGFloat(s) * 24, y: 15); body.addChild(seam) }; let lit = SKSpriteNode(color: hex("ff9a50"), size: CGSize(width: 120, height: 1.4)); lit.alpha = 0.55; lit.position = CGPoint(x: 0, y: 28.5); body.addChild(lit); let belly = SKSpriteNode(texture: softTex); belly.size = CGSize(width: 150, height: 8); belly.color = .black; belly.colorBlendFactor = 1; belly.alpha = 0.6; belly.position = CGPoint(x: x, y: gy - 1); road.addChild(belly)   // panel seams, the top edge lit by the fire, the dark under it
    let fin = SKShapeNode(); let p = CGMutablePath(); p.move(to: CGPoint(x: x + 30, y: gy + 20)); p.addLine(to: CGPoint(x: x + 78, y: gy + 92)); p.addLine(to: CGPoint(x: x + 96, y: gy + 88)); p.addLine(to: CGPoint(x: x + 74, y: gy + 12)); p.closeSubpath(); fin.path = p; fin.fillColor = hex("2e3036"); fin.strokeColor = hex("0a0a0b"); road.addChild(fin)
    for k in 0..<4 { box(x - 52 + CGFloat(k) * 20, gy + 18 - CGFloat(k) * 3, 9, 7, fill: hex("ff9a3c", 0.8), to: road) }
    let cols = ["ff7a20", "ff9a30", "ffc040", "ff8a28", "ffd060", "ffb038"]
    for k in 0..<6 { let fw = 20 + CGFloat(k % 3) * 6, fh2 = 38 + CGFloat((k * 7) % 4) * 12; flame(x - 56 + CGFloat(k) * 22, gy + 22 - CGFloat(k) * 2, fw, fh2, cols[k], k, to: road) }
    for k in 0..<4 { let fw = 9 + CGFloat(k % 2) * 4, fh2 = 20 + CGFloat(k % 3) * 6; flame(x - 44 + CGFloat(k) * 26, gy + 24, fw, fh2, "ffe9a0", k + 2, to: road) }
  }
  func startWalk() { walkOut = -1; walkLen = WALK_LEN; walkX = max(60, safeL + 52); walkTX = walkX; walkCap = 0; go(.walk) }
  func drawWalk() { world.removeAllChildren(); figs.removeAllChildren(); guard let g = game else { return }; let gy = H * 0.3
    if walkOut >= 0 { drawWalkOut(g, gy); return }
    gradient("070b1c", "14263a", to: world); sky("storm", to: world); skyline(gy, seed: 31, to: world)
    let road = SKNode(); road.name = "road"; world.addChild(road)
    box(-300, 0, WALK_LEN + 900, gy, fill: hex("121214"), to: road); var rx: CGFloat = -300; var rk = 0; while rx < WALK_LEN + 600 { let rt = SKSpriteNode(texture: roadTex(1000, ceil(gy), rk % 3)); rt.anchorPoint = .zero; rt.position = CGPoint(x: rx, y: 0); rt.size = CGSize(width: 1000, height: ceil(gy)); road.addChild(rt); rx += 1000; rk += 1 }   // old tarmac, patched and cracked
    box(-300, gy - 4, WALK_LEN + 900, 4, fill: hex("2a2a2e"), to: road)
    var x: CGFloat = 0; while x < WALK_LEN + 400 { box(x, gy * 0.5, 46, 3, fill: hex("3a3a30"), to: road); x += 120 }
    var pd: CGFloat = 180; var pk = 0; while pd < WALK_LEN + 300 { pk += 1; let pw = 50 + CGFloat(seeded(pk * 3)) * 60, py = gy * (0.2 + CGFloat(seeded(pk)) * 0.6); let p = SKShapeNode(ellipseOf: CGSize(width: pw, height: pw * 0.1)); p.fillColor = hex("1e2a3a", 0.7); p.strokeColor = .clear; p.position = CGPoint(x: pd, y: py); road.addChild(p)   // puddles holding the sky, a streak of light across each
      let st = SKSpriteNode(texture: softTex); st.size = CGSize(width: pw * 0.6, height: 2); st.color = hex("8aa0c0"); st.colorBlendFactor = 1; st.blendMode = .add; st.alpha = 0.35; st.position = CGPoint(x: pd - pw * 0.1, y: py + 0.5); road.addChild(st); pd += 260 + CGFloat(seeded(pk + 9)) * 300 }
    var lt: CGFloat = 90; var lk = 0; while lt < WALK_LEN + 300 { lk += 1; let ly = gy * (0.1 + CGFloat(seeded(lk * 7 + 2)) * 0.78), kind = lk % 3; let s = SKSpriteNode(color: hex(kind == 0 ? "8a8780" : (kind == 1 ? "6a6458" : "5a3a2e")), size: kind == 0 ? CGSize(width: 9, height: 6) : (kind == 1 ? CGSize(width: 14, height: 2.4) : CGSize(width: 5, height: 3))); s.alpha = 0.55; s.zRotation = CGFloat(seeded(lk + 40)) * 2 - 1; s.position = CGPoint(x: lt, y: ly); road.addChild(s); lt += 140 + CGFloat(seeded(lk + 3)) * 220 }   // litter in the road: a sheet of newspaper, a strip of something, a flattened can
    pen = road; walkStreet(gy)
    wreck(1560, gy, to: road)
    for k in 0..<7 { let cx = 230 + CGFloat(k) * 330 + CGFloat(seeded(k + 3)) * 90
      walkCar(cx, gy, k)
      if k % 2 == 0 { for j in 0..<4 { let s = SKSpriteNode(texture: softTex); s.size = CGSize(width: 16 + CGFloat(j) * 4, height: 16 + CGFloat(j) * 4); s.color = hex("6a6a6e"); s.colorBlendFactor = 1; s.alpha = 0.5; let p0 = CGPoint(x: cx + 6, y: gy + 26); s.position = p0; road.addChild(s)
          s.run(.sequence([.wait(forDuration: Double(j) * 0.7), .repeatForever(.sequence([.group([.move(to: CGPoint(x: p0.x - 26, y: p0.y + 90), duration: 2.8), .fadeOut(withDuration: 2.8), .scale(to: 2.2, duration: 2.8)]), .group([.move(to: p0, duration: 0), .fadeAlpha(to: 0.5, duration: 0), .scale(to: 1, duration: 0)])]))])) } } }
    for k in 0..<7 { let n = person(["5a5448", "476a66", "6a4b5c", "4d5d78"][k % 4], SKINS[(k * 5 + 2) % 6], "", k + 1); let px = 420 + CGFloat(k) * 300 + CGFloat(seeded(k + 70)) * 80; n.position = CGPoint(x: px, y: gy); road.addChild(n)
      switch k % 4 {
      case 0: scaredPose(n, k == 0 ? 0 : 2)   // too frightened to go anywhere: one down on their haunches crying into their hands, one stood hugging themselves and rocking
      case 1:   // pacing, turning at each end
        let step = SKAction.customAction(withDuration: 1.6, actionBlock: { node, t in self.stride(node, sin(t * 9) * 0.4) })
        let right = SKAction.run({ self.stride(n, 0, 1) }), left = SKAction.run({ self.stride(n, 0, -1) }), halt = SKAction.run({ self.stride(n, 0) })
        let there = SKAction.group([.moveBy(x: 46, y: 0, duration: 1.6), step]), back = SKAction.group([.moveBy(x: -46, y: 0, duration: 1.6), step])
        n.run(.repeatForever(.sequence([right, there, halt, .wait(forDuration: 0.5), left, back, halt, .wait(forDuration: 0.8)])))
      case 2: if heroOf(n) != nil { scaredPose(n, k == 2 ? 1 : 0); break }   // sat on the kerb hunched round their knees, or crouched and crying
        n.position = CGPoint(x: px, y: gy - 12); limb(n, "legL")?.zRotation = 1.25; limb(n, "legR")?.zRotation = 1.1; limb(n, "shinL")?.zRotation = -1.4; limb(n, "shinR")?.zRotation = -1.25
        limb(n, "armL")?.zRotation = 1.5; limb(n, "armR")?.zRotation = 1.3; limb(n, "foreL")?.zRotation = 1.5; limb(n, "foreR")?.zRotation = 1.6; n.zRotation = -0.12   // sat on the kerb, head in hands
      default: limb(n, "armR")?.zRotation = 2.5; limb(n, "foreR")?.zRotation = 0.3; n.run(.repeatForever(.sequence([.rotate(toAngle: 0.04, duration: 0.6), .rotate(toAngle: -0.04, duration: 0.6)]))) } }   // holding a phone up to the sky
    pen = road; walkHome(WALK_LEN - 60, gy)
    let v = g.s.survivors[0], me = person(v.coat, SKINS[0], "", 0, hero: heroLookFor(v.name, v.gear ?? []), gear: v.gear ?? []); me.name = "me"; road.addChild(me)
    layoutWalk(0); drawWalkHud() }
  func drawWalkHud() { let L = max(safeL, 12) + 4, R = W - max(safeR, 12) - 4
    box(0, H - H * 0.08, W, H * 0.08, fill: .black); box(0, 0, W, H * 0.08, fill: .black)
    text("tap ahead to walk", L, H * 0.04, 12, DIM, align: .left, font: FONTR); let skip = walkOut >= 0 ? "Skip to the door" : "Skip the walk"; button(R - 130, 4, 130, max(26, H * 0.08 - 8), skip, size: 12) { self.endWalk() }
    if msgT > 0 && msg != "" { text(msg, W / 2, H * 0.78, min(20, W / 36), INK, width: W * 0.7) } }
  func layoutWalk(_ t: Double) { guard let road = world.childNode(withName: "road"), let me = road.childNode(withName: "me") else { return }
    walkForegroundMove()
    road.position = CGPoint(x: -min(max(walkX - W * 0.35, 0), walkLen - W * 0.6), y: 0); me.position = CGPoint(x: walkX, y: H * 0.3)
    let moving = abs(walkX - walkTX) > 2, sw = moving ? CGFloat(sin(t * (fx.walkRun ? 15 : 10))) * (fx.walkRun ? 0.65 : 0.5) : 0; stride(me, sw, 0); turn(me, moving ? (walkTX > walkX ? 1 : -1) : 0); (me.childNode(withName: "rig") ?? me).zRotation = moving ? (fx.walkRun ? -0.13 : -0.04) * (walkTX > walkX ? 1 : -1) : 0 }
  func updateWalk(_ dt: Double) { if msgT > 0 { msgT -= dt; if msgT <= 0 { hudT = 1 } }
    if abs(walkX - walkTX) > 2 { walkX += (walkTX > walkX ? 1 : -1) * min(CGFloat((fx.walkRun ? 215 : 120) * dt), abs(walkTX - walkX)); stepT -= dt; if stepT <= 0 { stepT = fx.walkRun ? 0.26 : 0.42; Sound.shared.step(); if fx.walkRun, let road = world.childNode(withName: "road") { kickDust(road, CGPoint(x: walkX, y: H * 0.3), walkTX > walkX ? 1 : -1) } } } else { fx.walkRun = false }
    let caps = walkOut >= 0 ? walkOutCaps() : WALK_CAPS
    if walkCap < caps.count && walkX >= caps[walkCap].0 { msg = caps[walkCap].1; msgT = 6; walkCap += 1; hudT = 1 }
    if walkOut >= 0 { walkOutTick(dt); walkBirds(); walkFlare(dt); walkSearch(dt); walkStars(dt); walkTracks(dt); outBreath(dt, world.childNode(withName: "road"), CGPoint(x: walkX, y: H * 0.3), walkTX >= walkX ? 1 : -1, false) }
    layoutWalk(clock); hudT += dt; if hudT > 0.4 { hudT = 0; ui.removeAllChildren(); taps.removeAll(); drawWalkHud() }
    if walkX >= walkLen - 50 { endWalk() } }
  func walkTap(_ p: CGPoint) { guard let road = world.childNode(withName: "road") else { return }; walkTX = min(walkLen - 30, max(40, p.x - road.position.x)); if walkTX > walkLen - 260 { walkTX = walkLen - 30 }; fx.walkRun = isDoubleTap(p) }
  func endWalk() { msgT = 0; msg = ""; if walkOut >= 0 { let i = walkOut; walkOut = -1; walkLen = WALK_LEN; startScav(i) } else { if let g = game, g.s.survivors.indices.contains(0) { g.s.survivors[0].floor = 1; g.s.survivors[0].tfloor = 1; g.s.survivors[0].x = 0.025; g.s.survivors[0].tx = 0.3 }; go(.home); doorIn() } }   // home at last: the door opens on the dark house and they come in at the front door, not standing in the middle of a room
}
