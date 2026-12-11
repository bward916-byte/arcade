import SpriteKit

// The look of it, from the web game's list of things laid over or under the picture:
// film grain and a soft dark edge over everything, a shadow under everyone's feet,
// the torch beam showing in the air with dust turning in it, the aurora and slow clouds over the house,
// plaster dust shaken down when raiders hit the boards, things worth searching catching the light,
// dark shapes sliding past in front on the walk, and snow or ash close to the lens, out of focus.
extension GameScene {
  // ----- grain and edge: one overlay, the grain shifted a little every frame
  func lookOverlay(_ dt: Double) {
    // (a film-grain layer was tried here; multiplied over the scene it turned every screen black, so only the soft edge remains)
    if childNode(withName: "edge") == nil { let v = SKSpriteNode(texture: vignetteTex()); v.name = "edge"; v.size = CGSize(width: W, height: H); v.position = CGPoint(x: W / 2, y: H / 2); v.zPosition = 839; v.color = .black; v.colorBlendFactor = 1; v.alpha = 0.3; addChild(v) }
    childNode(withName: "edge")?.isHidden = mode == .title || mode == .pick || !extraOn("edge") }
  func grainTex() -> SKTexture { let n = 160; var px = [UInt8](repeating: 255, count: n * n * 4)
    for i in 0..<(n * n) { let v = UInt8(150 + Int.random(in: 0...105)); px[i * 4] = v; px[i * 4 + 1] = v; px[i * 4 + 2] = v }
    let t = SKTexture(data: Data(px), size: CGSize(width: n, height: n)); t.filteringMode = .nearest; return t }

  // ----- a soft shadow on the floor under a figure
  func footShadow(_ n: SKNode, _ w: CGFloat = 26) { let s = SKShapeNode(ellipseOf: CGSize(width: w, height: 5)); s.name = "shadow"; s.fillColor = UIColor(white: 0, alpha: 0.32); s.strokeColor = .clear; s.zPosition = -1; s.position = CGPoint(x: 0, y: 0.5); n.addChild(s) }

  // ----- the torch on a night out: a cone of light in the air with motes drifting through it
  // The torch's light in the air: nested cones, each a little wider and fainter, so the edge is soft; brightest at the lens, gone by the far end
  func beamTex() -> SKTexture { if let t = TEXCACHE["beam"] { return t }
    let w: CGFloat = 240, h: CGFloat = 96, fmt = UIGraphicsImageRendererFormat(); fmt.scale = 2; fmt.opaque = false
    let img = UIGraphicsImageRenderer(size: CGSize(width: w, height: h), format: fmt).image { ctx in let c = ctx.cgContext
      for k in 0..<9 { let spread = 10 + CGFloat(k) * 5.2, p = CGMutablePath(); p.move(to: CGPoint(x: 0, y: h / 2 - 1.5)); p.addLine(to: CGPoint(x: w, y: h / 2 - spread * 2.1)); p.addLine(to: CGPoint(x: w, y: h / 2 + spread * 2.1)); p.addLine(to: CGPoint(x: 0, y: h / 2 + 1.5)); p.closeSubpath()
        c.saveGState(); c.addPath(p); c.clip(); let a: CGFloat = 0.05 - CGFloat(k) * 0.004
        let cols = [UIColor(red: 1, green: 0.93, blue: 0.78, alpha: a).cgColor, UIColor(red: 1, green: 0.9, blue: 0.75, alpha: a * 0.45).cgColor, UIColor(red: 1, green: 0.9, blue: 0.75, alpha: 0).cgColor] as CFArray
        if let g = CGGradient(colorsSpace: CGColorSpaceCreateDeviceRGB(), colors: cols, locations: [0, 0.55, 1]) { c.drawLinearGradient(g, start: .zero, end: CGPoint(x: w, y: 0), options: []) }
        c.restoreGState() } }
    let t = SKTexture(image: img); TEXCACHE["beam"] = t; return t }
  func torchBeam(_ parent: SKNode) -> SKNode { let n = SKNode(); n.name = "beam"; parent.addChild(n)
    let cone = SKSpriteNode(texture: beamTex()); cone.anchorPoint = CGPoint(x: 0, y: 0.5); cone.size = CGSize(width: 240, height: 96); cone.position = CGPoint(x: 0, y: -3); cone.blendMode = .add; cone.alpha = 0.9; n.addChild(cone)   // soft at its edges and fading with distance
    for i in 0..<14 { let m = SKShapeNode(circleOfRadius: 0.9); m.fillColor = hex("fff0d8", 0.7); m.strokeColor = .clear; m.blendMode = .add; let x0 = CGFloat(20 + i * 15), y0 = CGFloat.random(in: -20...20) * x0 / 230
      m.position = CGPoint(x: x0, y: y0); n.addChild(m); let d = Double.random(in: 2.5...5)
      m.run(.repeatForever(.sequence([.group([.moveBy(x: CGFloat.random(in: -10...10), y: CGFloat.random(in: -8...8), duration: d), .fadeAlpha(to: 0.2, duration: d)]), .group([.move(to: CGPoint(x: x0, y: y0), duration: 0), .fadeAlpha(to: 0.8, duration: 0.8)])]))) }
    return n }

  // ----- over the house: slow clouds by day, the aurora on some clear nights
  // Stars, some of them twinkling, and the moon with its seas and a halo, dimmed by ash or cloud
  func nightSky(_ parent: SKNode, _ seed: Int, dim: CGFloat) {
    for i in 0..<70 { let st = SKSpriteNode(color: hex(i % 9 == 0 ? "ffe8c8" : "e8eef8"), size: CGSize(width: i % 11 == 0 ? 1.8 : 1.1, height: i % 11 == 0 ? 1.8 : 1.1)); st.alpha = (0.35 + CGFloat(seeded(seed + i * 3)) * 0.6) * dim
      st.position = CGPoint(x: CGFloat(seeded(seed + i * 7)) * W, y: H * (0.45 + 0.55 * CGFloat(seeded(seed + i * 13)))); parent.addChild(st)
      if i % 5 == 0 { st.run(.repeatForever(.sequence([.wait(forDuration: seeded(i) * 3), .fadeAlpha(to: 0.1, duration: 0.5), .fadeAlpha(to: st.alpha, duration: 0.7)]))) } }
    let mx = W * 0.8, my = H * 0.83, mr = H * 0.045
    let halo = SKSpriteNode(texture: softTex); halo.size = CGSize(width: mr * 9, height: mr * 9); halo.color = hex("c8d8f0"); halo.colorBlendFactor = 1; halo.blendMode = .add; halo.alpha = 0.35 * dim; halo.position = CGPoint(x: mx, y: my); parent.addChild(halo)
    let m = SKShapeNode(circleOfRadius: mr); m.fillColor = hex("e8e6dc"); m.strokeColor = .clear; m.alpha = 0.95 * dim; m.position = CGPoint(x: mx, y: my); parent.addChild(m)
    for (dx, dy, r) in [(-0.3, 0.25, 0.32), (0.25, -0.1, 0.22), (-0.05, -0.4, 0.18), (0.35, 0.35, 0.12)] as [(CGFloat, CGFloat, CGFloat)] { let c = SKShapeNode(circleOfRadius: mr * r); c.fillColor = hex("b8b6ac", 0.7); c.strokeColor = .clear; c.position = CGPoint(x: dx * mr, y: dy * mr); m.addChild(c) }
    let sh = SKShapeNode(circleOfRadius: mr); sh.fillColor = hex("0a0c14", 0.55); sh.strokeColor = .clear; sh.position = CGPoint(x: mr * 0.55, y: mr * 0.15); m.addChild(sh) }   // the dark limb
  func homeSky(_ g: Game) { let h = g.s.hour, night = h >= 19.5 || h < 5.5
    if night && g.s.weather != "storm" && g.s.weather != "snow" && g.s.weather != "fog" { nightSky(world, g.s.day, dim: g.s.camp == "ash" || g.s.weather == "rain" ? 0.4 : 1) }
    if !night && g.s.camp != "heat" { for i in 0..<3 { let c = SKSpriteNode(texture: softTex); c.size = CGSize(width: W * 0.5, height: H * 0.12); c.alpha = g.s.weather == "clear" ? 0.12 : 0.3; c.color = hex("e8e4dc"); c.colorBlendFactor = 1
        let y = H * (0.8 + 0.06 * CGFloat(i)); c.position = CGPoint(x: W * CGFloat(seeded(g.s.day + i * 3)), y: y); world.addChild(c); let dur = 140 + Double(i) * 40
        c.run(.repeatForever(.sequence([.moveTo(x: W * 1.3, duration: dur * Double(1.3 - c.position.x / W)), .moveTo(x: -W * 0.3, duration: 0), .moveTo(x: c.position.x, duration: dur * Double(c.position.x / W + 0.3))]))) } }
    if night && g.s.weather == "clear" && (g.s.day % 3 == 0 || g.s.camp == "storm") {
      for b in 0..<3 { let a = SKSpriteNode(texture: softTex); a.size = CGSize(width: W * 0.8, height: H * 0.22); a.color = hex(b == 1 ? "e6466e" : "5affaa"); a.colorBlendFactor = 1; a.blendMode = .add; a.alpha = 0.16
        a.position = CGPoint(x: W * (0.3 + 0.2 * CGFloat(b)), y: H * (0.84 + 0.04 * CGFloat(b))); a.zRotation = 0.08 - 0.06 * CGFloat(b); world.addChild(a)
        a.run(.repeatForever(.sequence([.group([.fadeAlpha(to: 0.06, duration: 3 + Double(b)), .moveBy(x: 30, y: 0, duration: 3 + Double(b))]), .group([.fadeAlpha(to: 0.18, duration: 4), .moveBy(x: -30, y: 0, duration: 4)])]))) } } }

  // ----- plaster dust: a few trickles down from the ceilings of the floor that took the blow
  func plasterDust(_ floor: Int, _ n: Int = 5) { for _ in 0..<n { let x = hx + hw * CGFloat.random(in: 0.08...0.92), top = fy(floor + 1) - 6
      let s = SKSpriteNode(color: hex("d0c8b4"), size: CGSize(width: CGFloat.random(in: 3...8), height: 4)); s.anchorPoint = CGPoint(x: 0.5, y: 1); s.position = CGPoint(x: x, y: top); s.alpha = 0.5; s.zPosition = 30; world.addChild(s)
      s.run(.sequence([.group([.resize(toHeight: fy(floor + 1) - fy(floor) - 14, duration: 0.9), .fadeOut(withDuration: 2)]), .removeFromParent()]))
      for k in 0..<4 { let d = SKSpriteNode(color: hex("e2d8c8"), size: CGSize(width: 1.4, height: 1.4)); d.position = CGPoint(x: x + CGFloat(k - 2) * 2, y: top); d.zPosition = 31; world.addChild(d)
        d.run(.sequence([.wait(forDuration: Double(k) * 0.15), .group([.moveBy(x: CGFloat.random(in: -6...6), y: -(fy(floor + 1) - fy(floor) - 16), duration: 1.4), .fadeOut(withDuration: 1.6)]), .removeFromParent()])) } } }

  // ----- a container with something left in it catches the light now and then
  func glint(_ node: SKNode, _ y: CGFloat) { let s = SKShapeNode(path: { let p = CGMutablePath(); p.move(to: CGPoint(x: -4, y: 0)); p.addLine(to: CGPoint(x: 4, y: 0)); p.move(to: CGPoint(x: 0, y: -4)); p.addLine(to: CGPoint(x: 0, y: 4)); return p }())
    s.name = "glint"; s.strokeColor = hex("fff4d8"); s.lineWidth = 1.1; s.blendMode = .add; s.position = CGPoint(x: 8, y: y - 6); s.alpha = 0; node.addChild(s)
    s.run(.repeatForever(.sequence([.wait(forDuration: Double.random(in: 2...6)), .group([.fadeIn(withDuration: 0.15), .scale(to: 1.4, duration: 0.15)]), .group([.fadeOut(withDuration: 0.35), .scale(to: 0.6, duration: 0.35)])]))) }

  // ----- the walk: dark posts and wire close to the eye, sliding past faster than the street
  func walkForeground(_ road: SKNode, _ len: CGFloat, _ k: Int) { let fg = SKNode(); fg.name = "fg"; fg.zPosition = 40; addChild(fg)
    var x: CGFloat = 200; var i = k; while x < len * 1.5 { i += 1; let kind = seeded(i)
      if kind < 0.4 { let p = SKSpriteNode(color: hex("050506"), size: CGSize(width: 16, height: H * 0.5)); p.anchorPoint = CGPoint(x: 0.5, y: 0); p.position = CGPoint(x: x, y: 0); fg.addChild(p) }
      else if kind < 0.7 { let f = SKShapeNode(path: { let p = CGMutablePath(); for j in 0..<6 { p.move(to: CGPoint(x: CGFloat(j) * 14, y: 0)); p.addLine(to: CGPoint(x: CGFloat(j) * 14, y: H * 0.16)) }; p.move(to: CGPoint(x: 0, y: H * 0.16)); p.addLine(to: CGPoint(x: 70, y: H * 0.16)); return p }()); f.strokeColor = hex("050506"); f.lineWidth = 2; f.position = CGPoint(x: x, y: 0); fg.addChild(f) }
      else { let b = SKShapeNode(ellipseOf: CGSize(width: 120, height: 40)); b.fillColor = hex("040405"); b.strokeColor = .clear; b.position = CGPoint(x: x, y: 6); fg.addChild(b) }
      x += 380 + CGFloat(seeded(i + 50)) * 420 } }
  func walkForegroundMove() { guard let road = world.childNode(withName: "road"), let fg = childNode(withName: "fg") else { return }; fg.position = CGPoint(x: road.position.x * 1.5, y: 0) }

  // ----- snow or ash close to the lens: big soft flakes, out of focus, drifting across
  func bokeh(_ kind: String) { let b = SKNode(); b.name = "bokeh"; b.zPosition = 45; addChild(b)
    for i in 0..<9 { let f = SKSpriteNode(texture: softTex); let s = CGFloat.random(in: 18...42); f.size = CGSize(width: s, height: s); f.color = hex(kind == "ash" ? "8a8480" : "f0f4f8"); f.colorBlendFactor = 1; f.alpha = 0.22
      let x = W * CGFloat(seeded(i * 11)); f.position = CGPoint(x: x, y: H + 30); b.addChild(f); let d = Double.random(in: 5...9)
      f.run(.sequence([.wait(forDuration: Double(i) * 0.7), .repeatForever(.sequence([.move(to: CGPoint(x: x - 60, y: -30), duration: d), .move(to: CGPoint(x: x, y: H + 30), duration: 0)]))])) } }
}
