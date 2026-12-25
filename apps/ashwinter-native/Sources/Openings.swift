import SpriteKit
import UIKit

// The openings: four pictures for each way it ends, one under each line.
extension GameScene {
  // ----- small things the pictures share
  func stars(_ n: Int, _ seed: Int, _ low: CGFloat) {
    for s in 0..<n { let sx = CGFloat(seeded(seed + s * 3)) * W, sy = low + CGFloat(seeded(seed + s * 3 + 1)) * (H - low), a = 0.2 + CGFloat(seeded(seed + s * 3 + 2)) * 0.6; q(sx, sy, 1.4, 1.4, "cfd6e6", a) } }
  @discardableResult func glow(_ x: CGFloat, _ y: CGFloat, _ size: CGFloat, _ a: CGFloat = 1) -> SKSpriteNode {
    let g = SKSpriteNode(texture: glowTex); g.size = CGSize(width: size, height: size); g.blendMode = .add; g.alpha = a; g.position = CGPoint(x: x, y: y); pen.addChild(g); return g }
  @discardableResult func haze(_ x: CGFloat, _ y: CGFloat, _ w: CGFloat, _ h: CGFloat, _ c: String, _ a: CGFloat, _ add: Bool = false) -> SKSpriteNode {
    let s = SKSpriteNode(texture: softTex); s.color = hex(c); s.colorBlendFactor = 1; s.size = CGSize(width: w, height: h); s.alpha = a; s.position = CGPoint(x: x, y: y); if add { s.blendMode = .add }; pen.addChild(s); return s }
  func town(_ base: CGFloat, _ seed: Int, _ c: String, _ tall: CGFloat, far: Bool = true) {
    if far { town(base, seed + 137, c, tall * 1.28, far: false); pen.children.last?.alpha = 0.34 }   // the same town further off, taller and fainter through the air
    var x: CGFloat = -30; var k = seed
    // painted once as one picture: each block with its roof things (a tank on legs, an aerial, a chimney stack, a stepped top), the dark
    // grid of its windows, and a thin edge of sky light along the top
    let key = "town|\(seed)|\(c)|\(Int(tall * 100))|\(Int(W))|\(Int(H))"
    let tex: SKTexture
    if let t = TEXCACHE[key] { tex = t } else {
      let tw = W + 60, th = H * 0.5 * tall + 40, fmt = UIGraphicsImageRendererFormat(); fmt.scale = 2; fmt.opaque = false
      let img = UIGraphicsImageRenderer(size: CGSize(width: tw, height: th), format: fmt).image { ctx in let g = ctx.cgContext; g.translateBy(x: 0, y: th); g.scaleBy(x: 1, y: -1)
        while x < W + 30 { let bw = 14 + CGFloat(seeded(k)) * 30, bh = H * (0.08 + CGFloat(seeded(k + 500)) * 0.26) * tall, bx = x + 30, r = seeded(k + 900)
          g.setFillColor(hex(c).cgColor); g.fill(CGRect(x: bx, y: 0, width: bw, height: bh))
          if r < 0.16 { g.fill(CGRect(x: bx + bw * 0.25, y: bh, width: bw * 0.5, height: 7)); g.fill(CGRect(x: bx + bw * 0.2, y: bh + 7, width: bw * 0.6, height: 3)); g.fill(CGRect(x: bx + bw * 0.28, y: bh - 1, width: 1, height: 3)) }
          else if r < 0.36 { g.fill(CGRect(x: bx + bw * 0.6, y: bh, width: 1.2, height: 16)); g.fill(CGRect(x: bx + bw * 0.6 - 4, y: bh + 11, width: 9, height: 1)); g.fill(CGRect(x: bx + bw * 0.6 - 2.5, y: bh + 6, width: 6, height: 1)) }
          else if r < 0.52 { g.fill(CGRect(x: bx + bw * 0.12, y: bh, width: 4, height: 6)); g.fill(CGRect(x: bx + bw * 0.12 - 0.8, y: bh + 6, width: 5.6, height: 1.4)) }
          else if r < 0.64 { g.fill(CGRect(x: bx + bw * 0.2, y: bh, width: bw * 0.6, height: 8)) }
          g.setFillColor(UIColor(white: 1, alpha: 0.05).cgColor); var wy: CGFloat = 8
          while wy < bh - 6 { var wx = bx + 3; while wx < bx + bw - 5 { g.fill(CGRect(x: wx, y: wy, width: 3, height: 4)); wx += 6 }; wy += 11 }
          g.setFillColor(UIColor(white: 0, alpha: 0.25).cgColor); g.fill(CGRect(x: bx + bw - 3, y: 0, width: 3, height: bh))   // the shaded side
          g.setFillColor(UIColor(red: 0.7, green: 0.76, blue: 0.86, alpha: 0.14).cgColor); g.fill(CGRect(x: bx, y: bh - 1, width: bw, height: 1))   // sky light on the parapet
          x += bw + 2; k += 1 } }
      tex = SKTexture(image: img); TEXCACHE[key] = tex }
    let sp = SKSpriteNode(texture: tex); sp.anchorPoint = .zero; sp.position = CGPoint(x: -30, y: base); sp.size = tex.size(); pen.addChild(sp) }
  // Lit windows on that same town. `out` is when they start to die; 0 leaves them lit.
  func townLights(_ base: CGFloat, _ seed: Int, _ tall: CGFloat, _ out: Double, _ spread: Double) {
    var x: CGFloat = -30; var k = seed; var n = 0
    while x < W + 30 { let bw = 14 + CGFloat(seeded(k)) * 30, bh = H * (0.08 + CGFloat(seeded(k + 500)) * 0.26) * tall; var wy = base + 8
      while wy < base + bh - 6 {
        if seeded(k * 7 + n) > 0.5 { let lw = q(x + 3 + CGFloat(n % 2) * 6, wy, 3, 4, "ffd890", 0.9); let wait = out + seeded(k + n * 3) * spread
          if out > 0 { lw.run(.sequence([.wait(forDuration: wait), .fadeOut(withDuration: 0.15)])) } }
        wy += 11; n += 1 }
      x += bw + 2; k += 1 } }
  @discardableResult func sil(_ x: CGFloat, _ y: CGFloat, _ s: CGFloat, _ k: Int) -> SKNode { let p = shadowPerson(k); p.position = CGPoint(x: x, y: y); p.setScale(s); pen.addChild(p); return p }
  func wire(_ x1: CGFloat, _ y1: CGFloat, _ x2: CGFloat, _ y2: CGFloat, _ c: String, _ a: CGFloat = 1) {
    let dx = x2 - x1, dy = y2 - y1, len = sqrt(dx * dx + dy * dy); tilt((x1 + x2) / 2, (y1 + y2) / 2, len, 1.4, c, atan2(dy, dx), a) }
  func pylon(_ x: CGFloat, _ y: CGFloat, _ h: CGFloat, _ c: String) {
    wire(x - h * 0.16, y, x - h * 0.03, y + h, c); wire(x + h * 0.16, y, x + h * 0.03, y + h, c)
    wire(x - h * 0.13, y + h * 0.25, x + h * 0.1, y + h * 0.5, c); wire(x + h * 0.13, y + h * 0.25, x - h * 0.1, y + h * 0.5, c)
    wire(x - h * 0.1, y + h * 0.5, x + h * 0.06, y + h * 0.75, c); wire(x + h * 0.1, y + h * 0.5, x - h * 0.06, y + h * 0.75, c)
    q(x - h * 0.24, y + h * 0.74, h * 0.48, 2, c); q(x - h * 0.17, y + h * 0.9, h * 0.34, 2, c) }
  func ashFall(_ n: Int, _ seed: Int) { let host: SKNode = pen
    for i in 0..<n { let d = SKShapeNode(circleOfRadius: 1.3 + CGFloat(i % 3) * 0.4); d.fillColor = hex("c8c2b8", 0.75); d.strokeColor = .clear
      let x = CGFloat(seeded(seed + i * 7)) * (W + 60), u = seeded(seed + i + 90), dur = 5 + seeded(seed + i) * 6
      let top = CGPoint(x: x, y: H + 10), bottom = CGPoint(x: x - 40, y: -10)
      d.position = CGPoint(x: x - 40 * CGFloat(u), y: H + 10 - (H + 20) * CGFloat(u)); host.addChild(d)
      d.run(.sequence([.move(to: bottom, duration: dur * (1 - u)), .repeatForever(.sequence([.move(to: top, duration: 0), .move(to: bottom, duration: dur)]))])) } }
  func motes(_ n: Int, _ seed: Int) { let host: SKNode = pen
    for s in 0..<n { let d = SKShapeNode(circleOfRadius: 3 + CGFloat(seeded(seed + s)) * 5); d.fillColor = .clear; d.strokeColor = hex("96dc78", 0.5); d.lineWidth = 1.2
      let x = CGFloat(seeded(seed + s * 5 + 1)) * W, y = CGFloat(seeded(seed + s * 5 + 2)) * H; d.position = CGPoint(x: x, y: y); host.addChild(d)
      d.run(.repeatForever(.sequence([.moveBy(x: 12, y: 46, duration: 5), .moveBy(x: -12, y: 46, duration: 5)]))) } }
  func heatLines(_ base: CGFloat, _ c: String) {
    for s in 0..<3 { let hz = q(-30, base + H * (0.06 + 0.07 * CGFloat(s)), W + 60, 2, c, 0.14); let d = 1.2 + Double(s) * 0.3
      hz.run(.repeatForever(.sequence([.moveBy(x: 0, y: 5, duration: d), .moveBy(x: 0, y: -5, duration: d)]))) } }

  // ----- one shot: the old picture fades under the new one, and the new one drifts closer
  func introShot(_ camp: String, _ i: Int) {
    if let old = world.childNode(withName: "shot") { old.name = "gone"; old.run(.sequence([.fadeOut(withDuration: 0.6), .removeFromParent()])) }
    let n = SKNode(); n.name = "shot"; n.alpha = 0; world.addChild(n)
    n.run(.fadeIn(withDuration: 0.6)); n.run(.group([.scale(to: 1.04, duration: 5.2), .move(to: CGPoint(x: -W * 0.02, y: -H * 0.02), duration: 5.2)]))
    pen = n; let base = H * 0.22
    switch camp {
    case "storm": shotStorm(i, base)
    case "heat": shotHeat(i, base)
    case "outbreak": shotOutbreak(i, base)
    case "impact": shotImpact(i, base)
    default: shotAsh(i, base)
    }
    pen = world }

  // ----- Solar Storm
  func shotStorm(_ i: Int, _ base: CGFloat) { let n: SKNode = pen
    if i == 0 {   // the Sun, and what left it
      q(-30, -30, W + 60, H + 60, "020204"); stars(90, 2, 0)
      let cx = W * 0.26, cy = -H * 0.2, R = H * 0.74
      glow(cx, cy, R * 3.6, 0.9); let sun = SKSpriteNode(texture: sunTex(R)); sun.size = CGSize(width: R * 2.5, height: R * 2.5); sun.position = CGPoint(x: cx, y: cy); n.addChild(sun)
      sun.run(.repeatForever(.sequence([.scale(to: 1.006, duration: 2.2), .scale(to: 1, duration: 2.2)])))   // it seethes
      let fa: CGFloat = 0.85, nx = cos(fa), ny = sin(fa), fx = cx + nx * R * 0.93, fy = cy + ny * R * 0.93
      dot(fx - R * 0.05, fy - R * 0.05, R * 0.03, "46180a", 0.8); dot(fx + R * 0.02, fy - R * 0.08, R * 0.02, "46180a", 0.8)   // the spots it came from
      let fl = glow(fx, fy, R * 0.5, 0); fl.run(.sequence([.wait(forDuration: 1.2), .fadeAlpha(to: 1, duration: 0.25), .scale(to: 2.2, duration: 0.5), .fadeAlpha(to: 0.45, duration: 1.6)]))
      for s in 0..<6 { let off = CGFloat(s) - 2.5, b = haze(fx, fy, R * 0.16, R * 0.16, s % 2 == 0 ? "ffb060" : "ff7a50", 0, true)
        let tx = fx + nx * R - ny * R * 0.2 * off, ty = fy + ny * R + nx * R * 0.2 * off
        b.run(.sequence([.wait(forDuration: 1.4 + Double(s) * 0.08), .fadeAlpha(to: 0.85, duration: 0.2), .group([.move(to: CGPoint(x: tx, y: ty), duration: 4.2), .scale(to: 4.5, duration: 4.2), .fadeAlpha(to: 0.4, duration: 4.2)])])) }
    } else if i == 1 {   // fifteen hours across
      q(-30, -30, W + 60, H + 60, "020204"); stars(110, 7, 0)
      glow(-W * 0.04, H * 0.62, H * 1.3, 0.9); sunAt(-W * 0.04, H * 0.62, H * 0.07, to: pen)
      let ex = W * 0.76, ey = H * 0.56, r = H * 0.2
      haze(ex, ey, r * 3.0, r * 3.0, "4a90ff", 0.3, true)
      let earth = SKSpriteNode(texture: earthTex(r)); earth.size = CGSize(width: r * 2.4, height: r * 2.4); earth.position = CGPoint(x: ex, y: ey); n.addChild(earth)
      for s in 0..<9 { let off = CGFloat(s) - 4, y0 = ey + off * H * 0.055, b = haze(-W * 0.1, y0, H * 0.3, H * 0.22, s % 2 == 0 ? "ff9a60" : "ff6a70", 0.55, true)
        let lag = Double(abs(s - 4)) * 0.12
        b.run(.sequence([.wait(forDuration: 0.3 + lag), .move(to: CGPoint(x: ex - r * 0.9, y: y0), duration: 3.2), .fadeAlpha(to: 0.15, duration: 0.8)])) }
      let au = haze(ex - r * 0.1, ey + r * 0.86, r * 1.3, r * 0.5, "5affaa", 0, true); au.run(.sequence([.wait(forDuration: 3.4), .fadeAlpha(to: 0.9, duration: 0.6)]))
      let au2 = haze(ex - r * 0.1, ey - r * 0.86, r * 1.3, r * 0.5, "e6466e", 0, true); au2.run(.sequence([.wait(forDuration: 3.5), .fadeAlpha(to: 0.8, duration: 0.6)]))
    } else if i == 2 {   // every wire a fuse
      gradient("070b1c", "1c3a4a", to: n); sky("storm", to: n); pen = n
      town(base, 11, "08080a", 1); townLights(base, 11, 1, 0.9, 2.6); q(-30, -30, W + 60, base + 30, "050506")
      let c = "0c0d12", xs: [CGFloat] = [0.14, 0.5, 0.86], ph = H * 0.44, arm = ph * 0.24, wy = base + ph * 0.75
      for (k, fx) in xs.enumerated() { let px = W * fx, lx = k == 0 ? -W * 0.22 : W * xs[k - 1], mx = (lx + px) / 2; pylon(px, base, ph, c)
        wire(lx - arm, wy, mx - arm, wy - 16, c); wire(mx - arm, wy - 16, px - arm, wy, c); wire(lx + arm, wy, mx + arm, wy - 16, c); wire(mx + arm, wy - 16, px + arm, wy, c)
        let side: CGFloat = k % 2 == 0 ? -1 : 1, sx = px + side * arm, late = Double(k) * 0.5
        let sp = glow(sx, wy, 110, 0)
        sp.run(.sequence([.wait(forDuration: 0.6 + late), .repeatForever(.sequence([.fadeAlpha(to: 1, duration: 0.04), .fadeAlpha(to: 0.1, duration: 0.12), .fadeAlpha(to: 0.9, duration: 0.05), .fadeAlpha(to: 0, duration: 0.3), .wait(forDuration: 0.5 + late * 0.4)]))]))
        for j in 0..<5 { let e = q(sx, wy, 2.4, 2.4, "ffe9a0", 0), dx = CGFloat(j - 2) * 9, fall = ph * 0.5
          e.run(.sequence([.wait(forDuration: 0.7 + late + Double(j) * 0.17), .repeatForever(.sequence([.fadeAlpha(to: 1, duration: 0), .group([.moveBy(x: dx, y: -fall, duration: 0.7), .fadeAlpha(to: 0, duration: 0.7)]), .moveBy(x: -dx, y: fall, duration: 0), .wait(forDuration: 0.4)]))])) } }
      let last = W * xs[2]; wire(last - arm, wy, W + 40, wy - 10, c); wire(last + arm, wy, W + 40, wy - 4, c)
    } else {   // a long way from home
      gradient("070b1c", "1c3a4a", to: n); sky("storm", to: n); pen = n
      town(base + 6, 23, "07080b", 0.8); q(-30, -30, W + 60, base + 36, "0b0c10"); q(-30, base + 4, W + 60, 2, "1a1c22")
      var dx: CGFloat = -10; while dx < W + 30 { q(dx, base - 18, 26, 2, "2a2c30", 0.8); dx += 58 }
      let lamps: [CGFloat] = [0.08, 0.36, 0.64, 0.92]
      for fx in lamps { q(W * fx, base, 2.5, H * 0.3, "0c0d12"); q(W * fx, base + H * 0.3, 22, 2.5, "0c0d12"); q(W * fx + 16, base + H * 0.3 - 3, 8, 3, "1c1e24") }
      let cars: [CGFloat] = [0.1, 0.33, 0.7]
      for (k, fx) in cars.enumerated() { walkCar(W * fx, base - 2, k + 1, scale: 0.82) }
      q(-30, -30, W + 60, base + 80, "04060c", 0.66)   // no lamp is lit, no headlight either
      sil(W * 0.56, base, 1.25, 0); haze(W * 0.56, base + 50, 150, 190, "5affaa", 0.12, true) }
    pen = n }

  // ----- Runaway Heat
  func shotHeat(_ i: Int, _ base: CGFloat) { let n: SKNode = pen
    if i == 0 {   // the summer that did not end
      gradient("f0b060", "b8502c", to: n); sky("heat", to: n); pen = n
      town(base, 11, "2a140e", 1); introScene("heat", base); pen = n; q(-30, -30, W + 60, base + 30, "1c0e08")
    } else if i == 1 {   // the reservoir, empty
      gradient("f4c880", "d8904c", to: n); pen = n; let fl = base + H * 0.07
      glow(W * 0.2, H * 0.8, H * 0.9, 0.8); sunAt(W * 0.2, H * 0.8, H * 0.09, to: pen)
      poly([(-30, fl + H * 0.14), (W * 0.2, fl + H * 0.24), (W * 0.45, fl + H * 0.16), (W * 0.7, fl + H * 0.26), (W + 30, fl + H * 0.18), (W + 30, fl), (-30, fl)], "a8683c")
      pylon(W * 0.14, fl + H * 0.2, H * 0.2, "5a3420"); pylon(W * 0.36, fl + H * 0.17, H * 0.2, "5a3420"); wire(W * 0.14, fl + H * 0.35, W * 0.36, fl + H * 0.32, "5a3420", 0.8)
      // the dam, and the line where the water used to stand
      poly([(W * 0.6, fl), (W * 0.66, fl + H * 0.36), (W + 30, fl + H * 0.36), (W + 30, fl)], "6e6052"); wall(W * 0.66, fl, W * 0.36, H * 0.36, "concrete", "8a7a68", 77, edges: 1, ao: 0.6); q(W * 0.655, fl + H * 0.35, W * 0.4, 4, "6a5c4e")   // the dam: poured concrete, its sloped foot in shade
      q(W * 0.67, fl, W * 0.4, H * 0.26, "4a3e36", 0.4); q(W * 0.662, fl + H * 0.26, W * 0.4, H * 0.014, "d8ccb8", 0.7)
      var sy = fl + H * 0.05; while sy < fl + H * 0.34 { q(W * 0.67, sy, W * 0.4, 1, "5a4c40", 0.5); sy += H * 0.05 }
      // the bed, cracked; a boat where the water left it; the post that measured the depth
      q(-30, -30, W + 60, fl + 30, "7a5236")
      for s in 0..<34 { let cx = CGFloat(seeded(s * 3 + 40)) * W, cy = CGFloat(seeded(s * 3 + 41)) * fl, ln = 14 + CGFloat(seeded(s * 3 + 42)) * 30; tilt(cx, cy, ln, 1.2, "3a2414", CGFloat(seeded(s + 9)) * 3.1, 0.8) }
      let bx = W * 0.3, by = fl - 8
      poly([(bx - 44, by + 16), (bx + 46, by + 25), (bx + 34, by + 5), (bx - 30, by)], "5a6a72"); wire(bx - 42, by + 17, bx + 45, by + 26, "c8c2b4"); wire(bx - 10, by + 8, bx + 40, by + 44, "8a6a44")
      q(bx - 20, by - 3, 70, 4, "000000", 0.3)
      q(W * 0.52, fl - 4, 5, H * 0.24, "d8d0c0"); var my = fl + 6; while my < fl + H * 0.23 { q(W * 0.52, my, 5, 3, "b04a3a"); my += H * 0.035 }
      heatLines(fl, "fff0c8")
    } else if i == 2 {   // noon, and nobody
      gradient("fff0c8", "f0b468", to: n); pen = n
      glow(W * 0.5, H * 0.86, H * 1.5, 1); sunAt(W * 0.5, H * 0.86, H * 0.1, to: pen)
      town(base + H * 0.05, 31, "d0a274", 0.9)
      q(-30, -30, W + 60, base + 30, "6a4a34"); q(-30, base - 3, W + 60, 3, "8a6a4a")
      var x: CGFloat = -20; var k = 0; let cols = ["b88a5c", "a87a52", "c49868", "9c7048"]
      while x < W + 20 { let bw = 96 + CGFloat(seeded(k + 70)) * 60, bh = H * (0.3 + CGFloat(seeded(k + 71)) * 0.16)
        q(x, base, bw, bh, cols[k % 4]); q(x, base + bh - 4, bw, 4, "7a5638"); q(x, base + bh - 14, bw, 10, "000000", 0.2); q(x, base, bw, 5, "6a4a30", 0.6)
        var wx = x + 12; var j = 0
        while wx < x + bw - 26 {
          for row in 0..<2 { let wy = base + bh * (0.36 + 0.3 * CGFloat(row))
            if wy + 26 < base + bh - 6 { q(wx, wy, 20, 26, "4a3422"); var sl = wy + 3; while sl < wy + 24 { q(wx + 2, sl, 16, 1.5, "7a5a3c"); sl += 4 }; q(wx - 2, wy + 26, 24, 3, "e8c898"); q(wx - 2, wy + 20, 24, 6, "000000", 0.28) } }   // the sun straight overhead: a bright lintel and a hard shadow under it
          if j == 0 { q(wx - 1, base, 22, bh * 0.28, "3a2818"); q(wx + 16, base + bh * 0.13, 2, 2, "c8a860") }
          wx += 34; j += 1 }
        q(x + bw - 3, base, 3, bh, "000000", 0.22); x += bw + 3; k += 1 }
      heatLines(base, "fff8e0")
    } else {   // after dark, for water
      gradient("140c1c", "6a2c22", to: n); pen = n; stars(40, 5, H * 0.5)
      moonAt(W * 0.8, H * 0.78, H * 0.05, to: pen, dim: 0.9)
      town(base, 11, "32181a", 1); q(-30, -30, W + 60, base + 30, "0a0706")
      let tx = W * 0.72   // a tank on legs with one tap, and a lantern hung on it
      q(tx - 34, base, 4, 46, "14100e"); q(tx + 30, base, 4, 46, "14100e"); wire(tx - 32, base + 4, tx + 32, base + 44, "14100e"); wire(tx + 32, base + 4, tx - 32, base + 44, "14100e")
      rr(tx - 42, base + 46, 84, 44, "2a2622", 8, "0c0a09"); q(tx - 42, base + 60, 84, 2, "14100e"); q(tx - 42, base + 76, 84, 2, "14100e"); q(tx - 50, base + 50, 10, 4, "3a3632"); q(tx - 50, base + 44, 3, 8, "3a3632")
      let ln = glow(tx - 56, base + 64, 210, 1); ln.run(.repeatForever(.sequence([.fadeAlpha(to: 0.75, duration: 0.4), .fadeAlpha(to: 1, duration: 0.5)]))); q(tx - 58, base + 60, 5, 8, "ffd890")
      for k in 0..<6 { let px = W * (0.08 + 0.09 * CGFloat(k)), p = sil(px, base, 0.95 + CGFloat(seeded(k + 3)) * 0.2, k)
        let can = SKSpriteNode(color: hex("14161a"), size: CGSize(width: 7, height: 9)); can.position = CGPoint(x: 10, y: 22); p.addChild(can)
        p.run(.moveBy(x: 36, y: 0, duration: 6)) } }
    pen = n }

  // ----- Outbreak
  func shotOutbreak(_ i: Int, _ base: CGFloat) { let n: SKNode = pen
    if i == 0 {   // a cough on a train
      gradient("0c1410", "24332a", to: n); pen = n; town(base + H * 0.02, 41, "0a100c", 0.9); q(-30, -30, W + 60, base + 30, "060a08")
      let ty = base + H * 0.07, th = H * 0.2
      q(-30, ty - 10, W + 60, 8, "141c18"); var ax: CGFloat = -10; while ax < W + 30 { q(ax, base, 10, ty - 10 - base, "141c18"); ax += 90 }
      let tr = SKNode(); n.addChild(tr); pen = tr
      var cx = -W * 0.25; var k = 0; let cw = W * 0.42
      while cx < W * 1.3 {
        rr(cx, ty, cw - 8, th, "243430", 6, "0a100c"); q(cx, ty + th * 0.16, cw - 8, 3, "c8c040", 0.7); q(cx + 2, ty + 2, cw - 12, 4, "0a100c")
        var wx = cx + 16; var j = 0
        while wx < cx + cw - 50 { q(wx, ty + th * 0.42, 34, th * 0.4, "e0d49a"); let sp = SKSpriteNode(texture: softTex); sp.size = CGSize(width: 50, height: 16); sp.color = hex("e0d49a"); sp.colorBlendFactor = 1; sp.blendMode = .add; sp.alpha = 0.18; sp.position = CGPoint(x: wx + 17, y: ty - 14); tr.addChild(sp)   // each window's light thrown down on the bank below
          if seeded(k * 9 + j) > 0.3 { let hd = wx + 10 + CGFloat(seeded(k * 9 + j + 1)) * 14; dot(hd, ty + th * 0.6, 5, "101814"); q(hd - 7, ty + th * 0.42, 14, th * 0.12, "101814") }
          wx += 46; j += 1 }
        q(cx + cw - 40, ty + 6, 20, th - 12, "1a2622"); dot(cx + 30, ty - 1, 6, "060a08"); dot(cx + cw - 40, ty - 1, 6, "060a08")
        cx += cw; k += 1 }
      tr.run(.moveBy(x: W * 0.12, y: 0, duration: 6)); pen = n
      motes(14, 2); haze(W * 0.5, ty + th * 0.6, 190, 120, "96dc78", 0.22, true)
    } else if i == 1 {   // the roads closed
      gradient("16201a", "2c3c30", to: n); pen = n; town(base + H * 0.03, 11, "0a100c", 0.8)
      q(-30, -30, W + 60, base + 30, "080c0a"); q(-30, base - 2, W + 60, 2, "1a241e")
      walkCar(W * 0.04, base - 2, 0, scale: 0.82); walkCar(W * 0.2, base - 2, 2, scale: 0.82)   // turned back, lights still on
      q(-30, -30, W * 0.36 + 30, base + 76, "04080a", 0.45); glow(W * 0.2 + 100, base + 16, 120, 0.9); glow(W * 0.04 + 100, base + 16, 90, 0.7)
      let bx = W * 0.42; soft(bx + W * 0.1, base + 1, W * 0.24, 8, .black, 0.6); cyl(bx, base, 6, 34, "c8c8c0"); var sx = bx + 6; var k = 0   // the barrier, round posts, the boom with depth
      while sx < bx + W * 0.2 { box3(sx, base + 26, 18, 7, 4, k % 2 == 0 ? "c03a2a" : "e8e4d8"); sx += 18; k += 1 }
      cyl(bx + W * 0.2, base, 5, 30, "c8c8c0")
      let tx = W * 0.72   // the truck, and who came with it
      rr(tx, base + 8, 130, 56, "2a3a2c", 5, "0a100c"); rr(tx - 42, base + 8, 44, 40, "34463a", 5, "0a100c"); q(tx - 36, base + 28, 22, 14, "10181a"); q(tx - 44, base + 6, 178, 6, "0a100c")
      soft(tx + 40, base + 2, 200, 12, .black, 0.7); for wx in [tx - 20, tx + 50, tx + 100] { dot(wx, base + 6, 11, "050706"); dot(wx, base + 6, 5, "2a302c"); dot(wx, base + 6, 2, "0a0c0a") }   // its wheels, hubs and all, the dark under it
      var rb = tx + 22; while rb < tx + 126 { q(rb, base + 12, 1.5, 50, "1a281e"); soft(rb + 13, base + 36, 18, 44, hex("5a6a5a"), 0.12); rb += 26 }   // the canvas sagging between its ribs
      q(tx - 41, base + 46, 42, 1.4, "6a7a6a", 0.4); q(tx + 2, base + 62, 126, 1.2, "6a7a6a", 0.35)
      q(W * 0.66, base, 3, H * 0.4, "0a100c"); q(W * 0.66 - 8, base + H * 0.4, 20, 6, "c8d0c0"); glow(W * 0.66, base + H * 0.4, 260, 0.9)   // a light on a pole
      poly([(W * 0.66 - 6, base + H * 0.4), (W * 0.66 + 10, base + H * 0.4), (W * 0.62, base), (W * 0.44, base)], "e8f0e0", 0.1)
      for k2 in 0..<3 { let px = W * (0.48 + 0.055 * CGFloat(k2)), p = sil(px, base, 1.05, k2 + 2)
        let gun = SKSpriteNode(color: hex("14161a"), size: CGSize(width: 2.4, height: 30)); gun.position = CGPoint(x: 5, y: 40); gun.zRotation = -0.5; p.addChild(gun) }
      q(W * 0.4 - 1, base, 2.5, 46, "1a2a1e"); tilt(W * 0.4, base + 54, 17, 17, "d8c040", 0.785); dot(W * 0.4, base + 54, 3.4, "1a1a12")
    } else if i == 2 {   // already in the house
      gradient("0c1410", "1c2a22", to: n); pen = n; stars(30, 3, H * 0.55); town(base, 51, "080d0a", 0.7); q(-30, -30, W + 60, base + 30, "060a08")
      let x0 = W * 0.34, w0 = W * 0.3, hh = H * 0.36
      q(x0, base, w0, hh, "0d1411"); poly([(x0 - 16, base + hh), (x0 + w0 / 2, base + hh + H * 0.16), (x0 + w0 + 16, base + hh)], "0a100d"); q(x0 + w0 * 0.74, base + hh + 10, 18, H * 0.14, "0a100d")
      var sl = base + 8; while sl < base + hh { q(x0, sl, w0, 1, "070b09", 0.8); sl += 9 }
      let dx = x0 + w0 * 0.14   // the door, marked
      q(dx - 3, base, 40, 66, "070b09"); q(dx, base, 34, 62, "1c2620"); tilt(dx + 17, base + 34, 3, 40, "c8c040", 0.6, 0.9); tilt(dx + 17, base + 34, 3, 40, "c8c040", -0.6, 0.9)
      q(x0 + w0 * 0.58, base + 22, 44, 40, "070b09"); q(x0 + w0 * 0.58 + 3, base + 25, 38, 34, "121a18")
      let wx = x0 + w0 * 0.56, wy = base + hh * 0.6   // upstairs one window lit, and someone in it
      let gl = glow(wx + 24, wy + 20, 230, 0.9); gl.run(.repeatForever(.sequence([.fadeAlpha(to: 0.65, duration: 0.5), .fadeAlpha(to: 0.9, duration: 0.6)])))
      q(wx - 3, wy - 3, 54, 46, "070b09"); q(wx, wy, 48, 40, "d8d48a"); q(wx + 23, wy, 2, 40, "070b09")
      dot(wx + 12, wy + 22, 7, "1a201a"); q(wx + 2, wy, 20, 15, "1a201a"); q(wx - 3, wy - 6, 54, 4, "0a100d")
      poly([(wx, wy + 40), (wx + 7, wy + 40), (wx + 4, wy), (wx, wy)], "8a7a4a", 0.9); poly([(wx + 48, wy + 40), (wx + 40, wy + 40), (wx + 44, wy), (wx + 48, wy)], "8a7a4a", 0.9)   // the curtains drawn back
      let spill = SKSpriteNode(texture: softTex); spill.size = CGSize(width: 90, height: 40); spill.color = hex("d8d48a"); spill.colorBlendFactor = 1; spill.blendMode = .add; spill.alpha = 0.16; spill.position = CGPoint(x: wx + 24, y: wy - 18); n.addChild(spill)   // its light on the wall under it
      motes(16, 4); haze(wx + 24, wy + 20, 200, 150, "96dc78", 0.2, true)
      var fx: CGFloat = -10; while fx < W + 20 { q(fx, base, 3, 24, "0a0f0c"); fx += 22 }
      q(-30, base + 16, W + 60, 2, "0a0f0c")
    } else {   // nobody in, nobody out
      gradient("101812", "24332a", to: n); pen = n; town(base, 11, "080d0a", 1); townLights(base, 11, 1, 0, 0); q(-30, -30, W + 60, base + 30, "050806")
      let tx = W * 0.84, th = H * 0.42   // the tower and its light
      wire(tx - 18, base, tx - 8, base + th, "0a0f0c"); wire(tx + 18, base, tx + 8, base + th, "0a0f0c"); wire(tx - 15, base + th * 0.3, tx + 10, base + th * 0.7, "0a0f0c"); wire(tx + 15, base + th * 0.3, tx - 10, base + th * 0.7, "0a0f0c")
      q(tx - 20, base + th, 40, 22, "0a0f0c"); poly([(tx - 26, base + th + 22), (tx, base + th + 36), (tx + 26, base + th + 22)], "0a0f0c"); q(tx - 12, base + th + 8, 10, 8, "c8d0c0")
      let beam = SKNode(); beam.position = CGPoint(x: tx - 8, y: base + th + 12); n.addChild(beam); pen = beam
      poly([(0, -3), (0, 3), (-W * 0.8, 46), (-W * 0.8, -46)], "e8f0e0", 0.13); pen = n
      beam.zRotation = 0.1; beam.run(.repeatForever(.sequence([.rotate(toAngle: 0.42, duration: 3.2), .rotate(toAngle: 0.08, duration: 3.2)])))
      glow(tx - 8, base + th + 12, 120, 1)
      let ftop = base - 6 + H * 0.24   // the fence
      var fx: CGFloat = -10; var k = 0
      while fx < W + 30 { q(fx, base - 6, 4, H * 0.24, "0c120e"); tilt(fx + 5, ftop, 3, 16, "0c120e", -0.6)
        if k % 4 == 1 { tilt(fx + 30, base + H * 0.12, 18, 18, "d8c040", 0.785); dot(fx + 30, base + H * 0.12, 3.6, "1a1a12") }
        fx += 60; k += 1 }
      for r in 0..<5 { q(-30, base + H * 0.04 * CGFloat(r) + 6, W + 60, 1.4, "3a4a3a", 0.9) }
      var cx: CGFloat = -10
      while cx < W + 30 { let cl = SKShapeNode(circleOfRadius: 7); cl.fillColor = .clear; cl.strokeColor = hex("3a4a3a"); cl.lineWidth = 1.2; cl.position = CGPoint(x: cx, y: ftop + 6); n.addChild(cl); cx += 11 }
      motes(10, 8) }
    pen = n }

  // ----- Asteroid Impact
  func shotImpact(_ i: Int, _ base: CGFloat) { let n: SKNode = pen
    if i == 0 {   // nine days out
      gradient("04060f", "16203a", to: n); pen = n; stars(120, 12, base)
      poly([(-30, base), (-30, base + H * 0.1), (W * 0.3, base + H * 0.2), (W * 0.62, base + H * 0.07), (W + 30, base + H * 0.12), (W + 30, base)], "080a10")
      q(-30, -30, W + 60, base + 30, "06080c")
      let ox = W * 0.3, oy = base + H * 0.19   // the dome with its slit open, and a dish beside it
      q(ox - 34, oy - 6, 68, 22, "10141c"); halfDisc(ox, oy + 16, 34, "161c28"); poly([(ox + 2, oy + 16), (ox + 12, oy + 16), (ox + 20, oy + 44), (ox + 12, oy + 48)], "04060a")
      q(ox - 6, oy - 2, 10, 12, "ffd890", 0.9)
      let dxp = W * 0.44, dyp = base + H * 0.13; q(dxp - 2, dyp, 4, 26, "10141c"); tilt(dxp, dyp + 32, 36, 6, "1a2030", -0.6); wire(dxp, dyp + 32, dxp + 15, dyp + 52, "1a2030")
      let px = W * 0.72, py = H * 0.74   // what they were looking at
      let g1 = glow(px, py, 90, 1); g1.run(.repeatForever(.sequence([.fadeAlpha(to: 0.6, duration: 0.8), .fadeAlpha(to: 1, duration: 0.8)])))
      dot(px, py, 2.6, "fff6e0"); tilt(px + 12, py + 7, 26, 1.6, "ffdca0", 0.52, 0.6)
      for k in 0..<9 { let u = CGFloat(k + 1) / 11; dot(ox + 20 + (px - ox - 20) * u, oy + 46 + (py - oy - 46) * u, 1, "8aa0c8", 0.4) }
    } else if i == 1 {   // a little after noon
      gradient("5a8ac0", "dfe6dc", to: n); pen = n
      glow(W * 0.5, H * 0.86, H * 0.6, 0.7); sunAt(W * 0.5, H * 0.86, H * 0.05, to: pen)
      for k in 0..<4 { cloudAt(W * (0.15 + 0.24 * CGFloat(k)), H * (0.6 + 0.05 * CGFloat(k % 2)), W * (0.24 + 0.05 * CGFloat(k % 3)), k, to: pen, a: 0.85) }
      let x0 = W * 1.02, y0 = H * 0.98, x1 = W * 0.16, y1 = base + H * 0.1
      for k in 0..<16 { let u = CGFloat(k) / 15, b = haze(x0 + (x1 - x0) * u, y0 + (y1 - y0) * u, 120 - 50 * u, 54 - 24 * u, "fff4e0", 0)
        b.run(.sequence([.wait(forDuration: 0.5 + Double(u) * 1.9), .fadeAlpha(to: 0.7, duration: 0.2)])) }
      let tdx = x1 - x0, tdy = y1 - y0, tr = SKSpriteNode(color: hex("fffaf0"), size: CGSize(width: sqrt(tdx * tdx + tdy * tdy), height: 4))
      tr.anchorPoint = CGPoint(x: 0, y: 0.5); tr.position = CGPoint(x: x0, y: y0); tr.zRotation = atan2(tdy, tdx); tr.xScale = 0.001; tr.alpha = 0.9; n.addChild(tr)
      tr.run(.sequence([.wait(forDuration: 0.5), .scaleX(to: 1, duration: 1.9)]))
      let head = glow(x0, y0, 130, 1); head.run(.sequence([.wait(forDuration: 0.5), .move(to: CGPoint(x: x1, y: y1), duration: 1.9), .fadeOut(withDuration: 0.1)]))
      let fl = glow(x1, y1, 80, 0); fl.run(.sequence([.wait(forDuration: 2.4), .fadeAlpha(to: 1, duration: 0.1), .scale(to: 9, duration: 1.6)]))
      town(base, 11, "39424c", 1); q(-30, -30, W + 60, base + 30, "20262c")
      for k in 0..<4 { sil(W * (0.52 + 0.07 * CGFloat(k)), base, 1.0 + CGFloat(k % 2) * 0.12, k + 1) }
    } else if i == 2 {   // the light, then the wind
      gradient("ffb060", "fff4d8", to: n); pen = n
      let fx = W * 0.16, fy = base + H * 0.08
      let big = glow(fx, fy, H * 2.6, 1); big.run(.sequence([.scale(to: 1.25, duration: 1.2), .scale(to: 1, duration: 2.6)]))
      dot(fx, fy, H * 0.16, "ffffff", 0.9)
      let dim = q(-30, -30, W + 60, H + 60, "501808", 0); dim.run(.sequence([.wait(forDuration: 1.3), .fadeAlpha(to: 0.5, duration: 2.2)]))
      town(base, 11, "120806", 1); q(-30, -30, W + 60, base + 30, "0c0504")
      let wind = SKNode(); wind.alpha = 0; n.addChild(wind); pen = wind
      for k in 0..<46 { let y = base + CGFloat(seeded(k * 3 + 1)) * (H - base), ln = 18 + CGFloat(seeded(k * 3 + 2)) * 50, dur = 0.5 + seeded(k * 3) * 0.6
        let e = q(-80, y, ln, k % 5 == 0 ? 3 : 1.6, k % 3 == 0 ? "ffd070" : "ff8a30", 0.9)
        e.run(.sequence([.wait(forDuration: seeded(k + 7)), .repeatForever(.sequence([.moveBy(x: W + 200, y: -20, duration: dur), .moveBy(x: -(W + 200), y: 20, duration: 0)]))])) }
      pen = n; wind.run(.sequence([.wait(forDuration: 1.7), .fadeIn(withDuration: 0.4)]))
      for k in 0..<5 { let px = W * (0.1 + 0.2 * CGFloat(k)), py = base + H * (0.1 + 0.06 * CGFloat(k % 3)); let f1 = SKNode(); f1.alpha = 0; n.addChild(f1)
        flame(px, py, 12, 24, "ff8a28", k, to: f1); flame(px + 7, py, 9, 17, "ffc040", k + 1, to: f1); f1.run(.sequence([.wait(forDuration: 2.2 + Double(k) * 0.2), .fadeIn(withDuration: 0.3)])) }
    } else {   // the ground, not yet
      gradient("1a1420", "6a2c20", to: n); pen = n
      let gl = haze(W * 0.16, base + H * 0.05, H * 1.5, H * 1.0, "ff6020", 0.5, true); gl.run(.repeatForever(.sequence([.fadeAlpha(to: 0.3, duration: 1.2), .fadeAlpha(to: 0.5, duration: 1.2)])))
      let sh = SKNode(); n.addChild(sh); pen = sh
      town(base, 11, "08080a", 1); introScene("impact", base); pen = sh; q(-30, -30, W + 60, base + 30, "050506")
      for k in 0..<6 { haze(W * (0.05 + 0.18 * CGFloat(k)), H * (0.74 + 0.06 * CGFloat(k % 2)), W * 0.4, H * 0.3, "1a1014", 0.7) }   // smoke standing over all of it
      let a1 = SKAction.sequence([.moveBy(x: 3, y: -2, duration: 0.05), .moveBy(x: -5, y: 3, duration: 0.05), .moveBy(x: 2, y: -1, duration: 0.05)])
      sh.run(.sequence([.wait(forDuration: 3.1), .repeat(a1, count: 4), .wait(forDuration: 2.2), .repeat(a1, count: 7)])) }
    pen = n }

  // ----- Ashwinter
  func shotAsh(_ i: Int, _ base: CGFloat) { let n: SKNode = pen
    if i == 0 {   // dusk, and a second sun
      gradient("2a2c4a", "d08a5a", to: n); pen = n
      haze(W * 0.2, base + H * 0.06, W * 0.7, H * 0.5, "ffb070", 0.5, true)   // where the real one went down
      let bx = W * 0.74, by = base + H * 0.1
      let fl = glow(bx, by, H * 0.5, 0); fl.run(.sequence([.wait(forDuration: 1.5), .fadeAlpha(to: 1, duration: 0.08), .scale(to: 6, duration: 0.9), .scale(to: 4.2, duration: 2.5)]))
      let core = sunAt(bx, by, H * 0.07, to: pen); core.alpha = 0; core.run(.sequence([.wait(forDuration: 1.5), .fadeIn(withDuration: 0.08), .scale(to: 1.8, duration: 2.6)]))
      town(base, 11, "0c0a10", 1); townLights(base, 11, 1, 1.55, 0.25); q(-30, -30, W + 60, base + 30, "07060a")
      let white = q(-30, -30, W + 60, H + 60, "fff6e0", 0); white.run(.sequence([.wait(forDuration: 1.5), .fadeAlpha(to: 0.85, duration: 0.1), .fadeAlpha(to: 0.12, duration: 1.8)]))
    } else if i == 1 {   // the cloud, standing
      gradient("1a1014", "7a3e26", to: n); pen = n
      let mx = W * 0.6, my = base + H * 0.04, R = H * 0.14, cy = my + H * 0.39
      glow(mx, my, H * 1.4, 0.9)
      let cl = SKNode(); n.addChild(cl); pen = cl
      let mc = SKSpriteNode(texture: mushroomTex()); mc.anchorPoint = CGPoint(x: 0.5, y: 0); mc.size = CGSize(width: H * 0.56, height: H * 0.616); mc.position = CGPoint(x: mx, y: my); cl.addChild(mc)
      mc.run(.repeatForever(.sequence([.scaleX(to: 1.015, y: 1.01, duration: 2.6), .scaleX(to: 1, y: 1, duration: 2.6)])))
      func blob(_ w: CGFloat, _ h: CGFloat, _ y: CGFloat, _ c: UIColor) { let e = SKSpriteNode(texture: softTex); e.size = CGSize(width: w, height: h); e.color = c; e.colorBlendFactor = 1; e.position = CGPoint(x: mx, y: y); cl.addChild(e) }
      blob(W * 0.5, H * 0.12, my, hex("5a4034"))
      // the cloud given body: lit hot from beneath, its top in shadow, turbulence boiling round the rim, the stem glowing inside
      func hot(_ x: CGFloat, _ y: CGFloat, _ w: CGFloat, _ h: CGFloat, _ c: String, _ a: CGFloat) { let g = SKSpriteNode(texture: softTex); g.size = CGSize(width: w, height: h); g.color = hex(c); g.colorBlendFactor = 1; g.blendMode = .add; g.alpha = a; g.position = CGPoint(x: x, y: y); cl.addChild(g) }
      hot(mx, cy - R * 0.5, R * 3, R * 0.8, "ff8a40", 0.3); hot(mx, my + H * 0.18, R * 0.7, H * 0.36, "ff9a50", 0.25)
      cl.run(.moveBy(x: 0, y: 8, duration: 6)); pen = n
      town(base, 11, "08080a", 1); q(-30, -30, W + 60, base + 30, "050506")
    } else if i == 2 {   // grey, and warm to the touch
      gradient("2a2422", "6a4a3a", to: n); pen = n; town(base + H * 0.04, 61, "14100f", 0.9)
      q(-30, -30, W + 60, base + H * 0.04 + 30, "4a4642")
      for k in 0..<9 { haze(W * (0.02 + 0.125 * CGFloat(k)), base + H * 0.035, W * 0.18, 16, "8a8680", 0.8) }
      let car = SKNode(); car.position = CGPoint(x: W * 0.5, y: base - 4); car.setScale(1.9); n.addChild(car); pen = car
      walkCar(0, 0, 3, scale: 0.82); q(21, 39, 48, 3, "9a968e"); q(2, 24, 18, 2.4, "9a968e"); q(72, 24, 22, 2.4, "9a968e"); pen = n
      let p = person("4a4038", SKINS[2], "", 4); p.position = CGPoint(x: W * 0.36, y: base - 2); p.setScale(1.9); n.addChild(p)
      limb(p, "armR")?.zRotation = 1.15; limb(p, "foreR")?.zRotation = 0.25
      for k in 0..<6 { let fp = SKShapeNode(ellipseOf: CGSize(width: 9, height: 2.6)); fp.fillColor = hex("2a2624", 0.7); fp.strokeColor = .clear; fp.position = CGPoint(x: W * 0.36 - 22 - CGFloat(k) * 20, y: base - 6 + CGFloat(k % 2) * 4); n.addChild(fp) }   // the footprints behind them, dark where the grey was pressed down
      q(-30, -30, W + 60, H + 60, "0a0808", 0.25); ashFall(70, 3)
    } else {   // still falling
      gradient("141012", "3a2a26", to: n); pen = n; town(base, 5, "0a0808", 0.8)
      q(-30, -30, W + 60, base + 30, "3a3836"); for k in 0..<8 { haze(W * (0.04 + 0.14 * CGFloat(k)), base - 2, W * 0.2, 22, "6a6662", 0.9) }
      let hn = SKNode(); hn.position = CGPoint(x: W * 0.26, y: base - H * 0.14); n.addChild(hn); pen = hn; titleHouse()
      let x0 = W * 0.075, top = H * 0.14 + H * 0.27; tilt(x0 + 31.5, top + 25, 98, 3, "8a8680", 0.486); tilt(x0 + 118.5, top + 25, 98, 3, "8a8680", -0.486)
      pen = n; ashFall(90, 11) }
    pen = n }
}
