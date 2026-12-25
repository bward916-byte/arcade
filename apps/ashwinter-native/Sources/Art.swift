import SpriteKit
let CAR_K: CGFloat = 1.3
import UIKit

// The title and the five campaign cards, drawn by hand.
extension GameScene {
  func titleFires() {   // the city is still burning, three places along the horizon
    for (i, fx) in [0.1, 0.63, 0.93].enumerated() { let gl = SKSpriteNode(texture: glowTex); gl.size = CGSize(width: H * 1.0, height: H * 0.9); gl.blendMode = .add; gl.position = CGPoint(x: W * CGFloat(fx), y: H * 0.2); world.addChild(gl)
      gl.run(.repeatForever(.sequence([.fadeAlpha(to: 0.5, duration: 0.9 + Double(i) * 0.3), .fadeAlpha(to: 1, duration: 1.2)])))
      // embers going up off each fire, drifting with the wind and winking out; a column of smoke leaning over it
      for e in 0..<8 { let em = SKSpriteNode(color: hex(e % 3 == 0 ? "ffd070" : "ff8a30"), size: CGSize(width: 1.6, height: 1.6)); em.blendMode = .add; em.alpha = 0; let p0 = CGPoint(x: W * CGFloat(fx) + CGFloat(seeded(i * 9 + e) - 0.5) * 60, y: H * 0.16); em.position = p0; world.addChild(em)
        let up = SKAction.group([.moveBy(x: -40 - CGFloat(seeded(e + i)) * 50, y: H * (0.35 + 0.3 * CGFloat(seeded(e * 3 + i))), duration: 4 + seeded(e) * 3), .sequence([.fadeAlpha(to: 0.9, duration: 0.4), .wait(forDuration: 2), .fadeOut(withDuration: 1.6)])])
        em.run(.sequence([.wait(forDuration: seeded(e * 5 + i) * 5), .repeatForever(.sequence([up, .move(to: p0, duration: 0)]))])) }
      for sm in 0..<5 { let s = SKSpriteNode(texture: softTex); s.color = .black; s.colorBlendFactor = 1; s.size = CGSize(width: 70 + CGFloat(sm) * 30, height: 60 + CGFloat(sm) * 24); s.alpha = 0.5 - CGFloat(sm) * 0.07; s.position = CGPoint(x: W * CGFloat(fx) - CGFloat(sm) * 26, y: H * (0.3 + 0.12 * CGFloat(sm))); world.addChild(s)
        s.run(.repeatForever(.sequence([.moveBy(x: -12, y: 4, duration: 6 + Double(sm)), .moveBy(x: 12, y: -4, duration: 6 + Double(sm))]))) } } }
  func titleHouse() { let host: SKNode = pen; let gy = H * 0.14, x0 = W * 0.075, w: CGFloat = 150, h = H * 0.27
    q(x0, gy, w, h, "0b0a0a"); poly([(x0 - 12, gy + h), (x0 + w / 2, gy + h + 46), (x0 + w + 12, gy + h)], "0b0a0a"); q(x0 + w * 0.68, gy + h + 8, 15, 44, "0b0a0a"); q(x0 + w * 0.68 - 2, gy + h + 50, 19, 4, "0b0a0a")
    let wx = x0 + 34, wy = gy + h * 0.4
    let gl = SKSpriteNode(texture: glowTex); gl.size = CGSize(width: 190, height: 190); gl.blendMode = .add; gl.position = CGPoint(x: wx + 13, y: wy + 15); host.addChild(gl); gl.run(.repeatForever(.sequence([.fadeAlpha(to: 0.7, duration: 0.33), .fadeAlpha(to: 1, duration: 0.46)])))
    q(wx - 2, wy - 2, 30, 34, "1a1410"); q(wx, wy, 26, 30, "e0a860"); q(wx + 12, wy, 2, 30, "1a1410"); q(wx, wy + 14, 26, 2, "1a1410")
    q(x0 + w - 44, gy, 22, 46, "060505"); dot(x0 + w - 27, gy + 22, 1.4, "5a4a30")
    puffs(x0 + w * 0.68 + 7, gy + h + 56, 5, 80, to: host) }

  func cardArt(_ id: String, _ w: CGFloat, _ h: CGFloat) {   // one small picture for each way it ends, and what moves in it
    let p = SKSpriteNode(texture: cardPainting(id, w, h)); p.anchorPoint = .zero; p.size = CGSize(width: w, height: h); pen.addChild(p)
    switch id {
    case "storm":   // the lights in the sky breathing
      for i in 0..<4 { let s = SKSpriteNode(texture: softTex); s.color = hex(i % 2 == 0 ? "5affaa" : "e6466e"); s.colorBlendFactor = 1; s.blendMode = .add; s.size = CGSize(width: w * 0.4, height: h * 1.2); s.alpha = 0.3; s.position = CGPoint(x: w * (0.12 + 0.26 * CGFloat(i)), y: h * 0.82); pen.addChild(s)
        s.run(.repeatForever(.sequence([.fadeAlpha(to: 0.08, duration: 1.6 + Double(i) * 0.4), .fadeAlpha(to: 0.32, duration: 1.9)]))) }
    case "heat":   // the shimmer over the road
      for i in 0..<3 { let s = SKSpriteNode(color: hex("fff0c0"), size: CGSize(width: w, height: 1)); s.alpha = 0.18; s.position = CGPoint(x: w / 2, y: h * (0.14 + 0.03 * CGFloat(i))); pen.addChild(s)
        s.run(.repeatForever(.sequence([.moveBy(x: 6, y: 1, duration: 0.7 + Double(i) * 0.2), .moveBy(x: -6, y: -1, duration: 0.7 + Double(i) * 0.2)]))) }
    case "outbreak":   // the searchlight going over, and what is in the air
      let b = SKSpriteNode(texture: softTex); b.anchorPoint = CGPoint(x: 0, y: 0.5); b.size = CGSize(width: h * 1.3, height: 30); b.color = hex("f0f4d8"); b.colorBlendFactor = 1; b.blendMode = .add; b.alpha = 0.2; b.position = CGPoint(x: w * 0.88, y: h * 0.13); b.zRotation = 2.1; pen.addChild(b)
      b.run(.repeatForever(.sequence([.rotate(toAngle: 2.5, duration: 3), .rotate(toAngle: 1.8, duration: 3)])))
      for i in 0..<4 { let r = 3 + CGFloat(seeded(i + 9)) * 4; let ring = SKShapeNode(circleOfRadius: r); ring.fillColor = hex("96dc78", 0.06); ring.strokeColor = hex("96dc78", 0.45); ring.lineWidth = 0.8; ring.position = CGPoint(x: w * (0.15 + 0.22 * CGFloat(i)), y: h * (0.5 + 0.3 * CGFloat(seeded(i * 5)))); pen.addChild(ring)
        ring.run(.repeatForever(.sequence([.group([.moveBy(x: 5, y: 6, duration: 2.4), .scale(to: 1.15, duration: 2.4)]), .group([.moveBy(x: -5, y: -6, duration: 2.4), .scale(to: 1, duration: 2.4)])]))) }
    case "impact":   // the fires breathing under the skyline
      for (i, x) in [0.18, 0.55, 0.86].enumerated() { let g = SKSpriteNode(texture: glowTex); g.size = CGSize(width: h * 0.7, height: h * 0.5); g.blendMode = .add; g.alpha = 0.5; g.position = CGPoint(x: w * CGFloat(x), y: h * 0.12); pen.addChild(g)
        g.run(.repeatForever(.sequence([.fadeAlpha(to: 0.25, duration: 0.3 + Double(i) * 0.1), .fadeAlpha(to: 0.55, duration: 0.4)]))) }
    default:   // ash coming down
      for i in 0..<14 { let a = SKSpriteNode(color: hex("e0d8d0"), size: CGSize(width: 1.3, height: 1.3)); a.alpha = 0.8; let x0 = w * CGFloat(seeded(i * 7 + 2)), y0 = h * (0.2 + CGFloat(seeded(i + 4)) * 0.8); a.position = CGPoint(x: x0, y: y0); pen.addChild(a)
        a.run(.repeatForever(.sequence([.moveBy(x: -8, y: -h * 0.5, duration: 5 + seeded(i) * 3), .moveBy(x: 8, y: h * 0.5, duration: 0)]))) }
    } }
}

// The street the walk goes down: dark frontages, dead lamps, cars where they stopped, and the house at the end.
extension GameScene {
  func walkStreet(_ gy: CGFloat, len: CGFloat = WALK_LEN, seed: Int = 5) {
    var x: CGFloat = -260; var k = seed
    let host: SKNode = pen
    while x < len + 520 { let flat = SKNode(), live = SKNode(); pen = flat; let bw = 150 + CGFloat(seeded(k)) * 110, bh = H * (0.3 + CGFloat(seeded(k + 30)) * 0.26), col = ["121318", "16161c", "101216", "17151a"][k % 4]
      wall(x, gy, bw, bh, ["brick", "block", "plaster", "brick"][k % 4], ["221a18", "1c1c1e", "1e1e22", "241c1a"][k % 4], k * 7 + 3, edges: 3, ao: 0.8)
      q(x - 3, gy + bh - 6, bw + 6, 6, "0c0c0e"); q(x - 3, gy + bh - 6, bw + 6, 1, "3a3a40", 0.5); q(x, gy + bh - 13, bw, 7, "000000", 0.35); q(x, gy + bh * 0.5, bw, 2, "000000", 0.3)   // the cornice and a string course
      var wy = gy + 44; var row = 0
      while wy < gy + bh - 26 { var wx = x + 14; var c = 0
        while wx < x + bw - 22 { let r = seeded(k * 13 + row * 7 + c)   // each window: a candle, dark glass, boarded, smashed, or burning
          q(wx - 1.5, wy - 1.5, 16, 21, "08080a"); q(wx - 3, wy - 3.5, 19, 2.5, "3a3836")
          if r > 0.955 { q(wx, wy, 13, 18, "8a6636", 0.8); let gl = SKSpriteNode(texture: glowTex); gl.size = CGSize(width: 50, height: 50); gl.blendMode = .add; gl.alpha = 0.5; gl.position = CGPoint(x: wx + 6.5, y: wy + 9); live.addChild(gl) }
          else if r < 0.018 && wy > gy + 60 && seeded(k * 31 + c * 7 + row) < 0.25 { q(wx, wy, 13, 18, "2a0e06"); for j in 0..<2 { flame(wx + 3 + CGFloat(j) * 6, wy + 1, 6, 15 + CGFloat(j) * 3, j == 0 ? "ff8a28" : "ffc040", k + c + j, to: live) }
            let gl = SKSpriteNode(texture: glowTex); gl.size = CGSize(width: 140, height: 140); gl.blendMode = .add; gl.position = CGPoint(x: wx + 6.5, y: wy + 12); live.addChild(gl); gl.run(.repeatForever(.sequence([.fadeAlpha(to: 0.7, duration: 0.25), .fadeAlpha(to: 1, duration: 0.33)])))
            let sm = SKSpriteNode(texture: softTex); sm.size = CGSize(width: 40, height: 60); sm.color = .black; sm.colorBlendFactor = 1; sm.alpha = 0.7; sm.position = CGPoint(x: wx + 6, y: wy + 40); live.addChild(sm) }
          else if r < 0.2 { q(wx, wy, 13, 18, "0a0b0d"); plank(wx + 6.5, wy + 5, 17, c); plank(wx + 6.5, wy + 12, 17, c + 1) }
          else if r < 0.34 { q(wx, wy, 13, 18, "050608"); poly([(wx, wy + 18), (wx + 5, wy + 18), (wx, wy + 9)], "6a7a84", 0.45); poly([(wx + 13, wy), (wx + 13, wy + 7), (wx + 8, wy)], "6a7a84", 0.4) }
          else { q(wx, wy, 13, 18, "1a242c", 0.85); q(wx + 6, wy, 1, 18, col); q(wx, wy + 9, 13, 1, col); tilt(wx + 4, wy + 12, 0.8, 7, "8aa0b0", 0.5, 0.35) }
          q(wx, wy + 15, 13, 3, "000000", 0.45); q(wx, wy, 2.2, 18, "000000", 0.35); q(wx - 3, wy - 5.5, 19, 2, "000000", 0.4); q(wx - 3, wy - 1.4, 19, 0.6, "8a8682", 0.5)   // set back in the wall: the head and one reveal in shade, the sill lit on top and shadowed under
          wx += 27; c += 1 }
        wy += 34; row += 1 }
      if k % 3 == 0 { q(x + 10, gy, bw - 24, 30, "0c0d10"); q(x + 16, gy + 4, bw - 60, 22, "151c22", 0.9); tilt(x + 30, gy + 15, 1, 20, "8aa0b0", 0.5, 0.25); box3(x + 8, gy + 30, bw - 20, 5, 6, ["4a2a26", "26343a", "3a3626"][k % 3]); q(x + 10, gy + 25, bw - 24, 5, "000000", 0.45)   // the shop window and its fascia, the shade under it
        for s in 0..<Int((bw - 24) / 12) where s % 2 == 0 { poly([(x + 10 + CGFloat(s) * 12, gy + 30), (x + 22 + CGFloat(s) * 12, gy + 30), (x + 21 + CGFloat(s) * 12, gy + 24 - CGFloat(seeded(k + s)) * 4), (x + 11 + CGFloat(s) * 12, gy + 25)], "8a8478", 0.35) } }   // what is left of a striped awning
      else { q(x + bw * 0.4, gy, 16, 30, "0b0b0d"); q(x + bw * 0.4 + 2, gy + 2, 12, 26, "1a1612", 0.9); q(x + bw * 0.4 + 2, gy + 15, 12, 0.8, "0b0b0d"); dot(x + bw * 0.4 + 11.5, gy + 14, 0.9, "8a7a5a"); box3(x + bw * 0.4 - 2, gy + 30, 20, 2, 4, "23232a"); box3(x + bw * 0.4 - 3, gy, 22, 2.5, 5, "2a2a2e"); q(x + bw * 0.4, gy + 26, 16, 4, "000000", 0.5) }   // a door set back in its frame, a step before it
      // what a front carries: a drainpipe down one side, a fire escape on some, and whatever stands on the roof against the sky
      let dpx: CGFloat = k % 2 == 0 ? x + 5 : x + bw - 8
      q(dpx, gy + 3, 3, bh - 12, "1a1b1f"); q(dpx, gy + 3, 1, bh - 12, "4a4c52", 0.5); q(dpx - 1, gy + bh - 11, 6, 5, "202126")
      var dpy: CGFloat = gy + 30; while dpy < gy + bh - 20 { q(dpx - 1, dpy, 5, 2, "0c0c0e"); dpy += 46 }   // the brackets that hold it
      if k % 4 == 1 && bh > 150 { let fx: CGFloat = x + bw * 0.5 - 28; var fl: CGFloat = gy + 74; var fn = 0
        while fl < gy + bh - 34 { q(fx, fl - 3, 56, 3, "000000", 0.3); q(fx, fl, 56, 2, "0a0a0c"); q(fx, fl + 12, 56, 1.2, "2a2b30"); for b in 0..<8 { q(fx + CGFloat(b) * 8, fl + 2, 1, 10, "1c1d22") }   // a landing, its rail and bars, the shade it throws
          if fl + 34 < gy + bh - 34 { for st in 0..<6 { let ft = CGFloat(st) / 5; let stx: CGFloat = fn % 2 == 0 ? fx + 6 + ft * 40 : fx + 46 - ft * 40; q(stx, fl + 2 + ft * 32, 6, 1.2, "17181c") } }   // the flight up to the next
          fl += 34; fn += 1 }
        q(fx + 24, gy + 44, 1, 30, "17181c"); q(fx + 31, gy + 44, 1, 30, "17181c"); for st in 0..<5 { q(fx + 24, gy + 46 + CGFloat(st) * 6, 8, 1, "17181c") } }   // the drop ladder, hanging short of the pavement
      let rtop: CGFloat = gy + bh, wtx: CGFloat = x + bw * 0.62, chx: CGFloat = x + bw * 0.3, aex: CGFloat = x + bw * 0.82
      if k % 3 == 1 { q(wtx, rtop, 3, 4, "0c0c0e"); q(wtx + 19, rtop, 3, 4, "0c0c0e"); q(wtx - 2, rtop + 4, 26, 20, "1a1612"); for st in 0..<6 { q(wtx - 2 + CGFloat(st) * 4.4, rtop + 4, 0.8, 20, "0c0a08") }
        q(wtx - 2, rtop + 9, 26, 1.2, "2a2a2e"); q(wtx - 2, rtop + 18, 26, 1.2, "2a2a2e"); poly([(wtx - 4, rtop + 24), (wtx + 26, rtop + 24), (wtx + 11, rtop + 32)], "14120f") }   // a wooden water tank on its legs, hooped, under a cone of a lid
      else if k % 3 == 2 { q(chx, rtop, 12, 16, "1c1614"); q(chx - 1, rtop + 16, 14, 2.5, "100e0c"); q(chx + 2, rtop + 18.5, 3, 5, "141210"); q(chx + 7, rtop + 18.5, 3, 4, "141210") }   // a chimney stack and its pots
      q(aex, rtop, 1, 22, "14151a"); q(aex - 6, rtop + 17, 13, 0.8, "14151a"); q(aex - 4, rtop + 13, 9, 0.8, "14151a")   // an aerial
      // each frontage is baked into one picture, so a street is a dozen sprites and not a thousand; what glows or burns stays live on top
      pen = host; let rect = CGRect(x: x - 4, y: gy, width: bw + 8, height: bh + 36)
      if let v = view, let t = v.texture(from: flat, crop: rect) { let sp = SKSpriteNode(texture: t); sp.anchorPoint = .zero; sp.size = rect.size; sp.position = rect.origin; host.addChild(sp) } else { host.addChild(flat) }
      host.addChild(live)
      x += bw + 6 + CGFloat(seeded(k + 60)) * 30; k += 1 }
    var pv: CGFloat = -260; while pv < len + 520 { let b = SKSpriteNode(texture: floorBandTex("34322e", 1000, true)); b.anchorPoint = .zero; b.position = CGPoint(x: pv, y: gy); b.size = CGSize(width: 1000, height: 8); pen.addChild(b); q(pv, gy - 3, 1000, 3, "1e1c1a"); q(pv, gy - 0.6, 1000, 0.6, "6a6660", 0.5); var dg = pv + 220; while dg < pv + 1000 { q(dg, gy - 3, 14, 3, "0a0a0a"); for s in 0..<4 { q(dg + 2 + CGFloat(s) * 3, gy - 2.6, 1, 2.2, "3a3a3c") }; dg += 480 }; pv += 1000 }   // the kerb and its drains   // the pavement going back to the shop fronts
    var lx: CGFloat = 140; while lx < len + 300 { cyl(lx - 0.5, gy, 4, H * 0.34, "2a2a30"); cyl(lx, gy + H * 0.34, 24, 3, "2a2a30", vertical: false); box3(lx + 18, gy + H * 0.34 - 5, 11, 5, 3, "2a2a32"); cyl(lx - 2, gy, 7, 6, "2a2a30"); lx += 430 }   // dead street lamps, round posts, their heads dark
    let cold = game.map { $0.s.camp != "heat" && ($0.outdoorTemp(22) < 0 || $0.s.weather == "snow") } ?? true
    if cold { let grey = game?.s.camp == "ash"; var sx0: CGFloat = -260; var sk0 = seed; while sx0 < len + 520 { sk0 += 1; let sw = 40 + CGFloat(seeded(sk0)) * 90; var pts: [(CGFloat, CGFloat)] = [(sx0, gy)]; for j in 1...6 { pts.append((sx0 + sw * CGFloat(j) / 7, gy + 2 + sin(CGFloat(j) / 7 * .pi) * (3 + CGFloat(seeded(sk0 + j)) * 4))) }; pts.append((sx0 + sw, gy)); poly(pts, grey ? "a8a49e" : "d4dce6", 0.9); sx0 += sw + 30 + CGFloat(seeded(sk0 + 5)) * 80 }   // snow drifted along the pavement against the fronts
      var kx: CGFloat = -260; while kx < len + 520 { q(kx, gy - 0.6, 1000, 1.2, grey ? "b8b4ae" : "e6ecf2", 0.8); kx += 1000 } }   // and lying along the kerb
    var tx: CGFloat = 360 + CGFloat(seeded(seed + 4)) * 200; var tk = seed; while tx < len + 200 && extraOn("libart") { tk += 1; if let tr = prop(cold ? "lib_pine_snow" : "lib_pine", tx, gy, 1.2 + CGFloat(seeded(tk)) * 0.3, dim: 0.35), !shotMode {   // the tree leans with the wind and comes back, harder in a storm, each at its own pace
        let wx = game?.s.weather ?? "clear", amp: CGFloat = wx == "storm" ? 0.028 : (wx == "snow" || wx == "rain" ? 0.014 : 0.007), d = 1.7 + seeded(tk + 9) * 1.1
        let out = SKAction.rotate(toAngle: amp, duration: d), back = SKAction.rotate(toAngle: -amp * 0.45, duration: d * 1.15); out.timingMode = .easeInEaseOut; back.timingMode = .easeInEaseOut
        tr.run(.repeatForever(.sequence([out, back]))) }; tx += 860 + CGFloat(seeded(tk + 2)) * 500 }
    // what is left along the pavement: cones round a hole, a bin on its side, a post box, sandbags, a bus shelter with its glass out
    var sx: CGFloat = 330; var sk = seed * 7
    while sx < len - 100 { sk += 1
      let sp = ["street_cones", "street_bins", "street_mailbox", "street_barrier", "street_busstop", "street_hydrant", "street_bench", "street_dumpster", "street_bike", "street_sign"][sk % 10]
      if prop(sp, sx + 20, gy, HERO_K, flip: sk % 2 == 0) != nil { sx += 300 + CGFloat(seeded(sk)) * 260; continue }   // the web game's street furniture
      switch sk % 5 {
      case 0: for c in 0..<3 { let cx = sx + CGFloat(c) * 13; poly([(cx - 5, gy), (cx + 5, gy), (cx + 1.2, gy + 16), (cx - 1.2, gy + 16)], "c85a1e"); q(cx - 3.4, gy + 6, 6.8, 2.4, "e8e0d8"); q(cx - 6, gy, 12, 1.6, "2a2622") }
      case 1: rr(sx, gy, 24, 13, "2a3a2e", 3, "0c0c0e"); q(sx + 22, gy + 1, 3, 11, "1a2a1e"); for b in 0..<4 { tilt(sx + 30 + CGFloat(b) * 6, gy + 1.5, 6, 3, ["5a5448", "3a3a3e", "6a5a44"][b % 3], CGFloat(b) * 0.4) }
      case 2: rr(sx, gy, 12, 30, "8a1e18", 5, "1a0a08"); q(sx + 2, gy + 21, 8, 1.6, "1a0a08"); q(sx - 1, gy + 28, 14, 3, "6a1612")
      case 3: for r in 0..<3 { for c in 0..<(4 - r) { rr(sx + CGFloat(c) * 11 + CGFloat(r) * 5.5, gy + CGFloat(r) * 6.5, 12, 7, ["6a5e44", "5e5440", "726448"][(r + c) % 3], 3, "2a2418") } }
      default: q(sx, gy, 2.5, 40, "2a2a30"); q(sx + 44, gy, 2.5, 40, "2a2a30"); q(sx - 2, gy + 40, 50, 3, "2a2a30"); q(sx + 2, gy + 10, 42, 1.6, "2a2a30"); q(sx + 4, gy + 22, 18, 16, "6a7a84", 0.18); poly([(sx + 24, gy + 22), (sx + 32, gy + 38), (sx + 24, gy + 38)], "6a7a84", 0.25)
        for gl in 0..<4 { tilt(sx + 8 + CGFloat(gl) * 9, gy + 1, 4, 1.2, "a8b8c0", CGFloat(gl), 0.6) } }
      sx += 300 + CGFloat(seeded(sk)) * 260 } }

  // A car against a person: people stand 62 points, so a saloon is about 150 long and its roof comes to the chest.
  func walkCar(_ cx: CGFloat, _ gy: CGFloat, _ k: Int, scale CAR_K: CGFloat = CAR_K) { let col = ["3a4450", "503a34", "44483a", "4a4a4e"][k % 4]
    let lib = k % 5 == 4 && extraOn("libart") ? LIB_CARS[(k / 5) % LIB_CARS.count] : ""
    let under = SKSpriteNode(texture: softTex); under.color = .black; under.colorBlendFactor = 1; under.alpha = 0.6; under.size = CGSize(width: 132 * CAR_K, height: 10 * CAR_K); under.position = CGPoint(x: cx + 48, y: gy + 2); pen.addChild(under)   // the dark under a car, where the light never gets
    let plain = k % 3 == 2 ? "car_burnt" : "car_\(k % 4)"; var which = lib
    var painted: SKSpriteNode? = lib.isEmpty ? nil : prop(lib, cx + 48, gy, CAR_K < 1 ? CAR_K : vehicleK(lib, CAR_K), flip: k % 2 == 0)
    if painted == nil { which = plain; painted = prop(plain, cx + 48, gy, CAR_K, flip: k % 2 == 1) }
    if let car = painted {   // the web game's painting of a dead car. When it is cold, snow lies on it where snow would: made from that vehicle's own outline, thick on the roof, bonnet and boot, none on the glass. In Ashwinter it is grey with ash.
      if let g = game, g.s.camp != "heat", g.outdoorTemp(22) < 0 || g.s.weather == "snow", let st = propTex(which + "_snow") { let sn = SKSpriteNode(texture: st); sn.size = car.size; sn.anchorPoint = car.anchorPoint; sn.zPosition = 0.01
        if g.s.camp == "ash" { sn.color = hex("6a6660"); sn.colorBlendFactor = 0.55 }; car.addChild(sn) }
      return }
    rr(cx, gy + 6, 96, 19, col, 6, "0c0c0e"); rr(cx + 20, gy + 23, 50, 17, col, 5, "0c0c0e"); q(cx + 25, gy + 26, 18, 11, "11161c"); q(cx + 46, gy + 26, 19, 11, "11161c"); q(cx + 2, gy + 9, 92, 2, "000000", 0.3)
    q(cx + 1, gy + 15, 4, 5, "7a2a22"); q(cx + 91, gy + 15, 4, 5, "b8b08a"); q(cx + 44, gy + 9, 1, 14, "000000", 0.35)
    for wx in [cx + 19, cx + 75] { dot(wx, gy + 6, 8, "0a0a0b"); dot(wx, gy + 6, 3.2, "3a3a3e") }
    if k % 3 == 1 { poly([(cx + 44, gy + 24), (cx + 46, gy + 24), (cx + 60, gy + 40), (cx + 58, gy + 40)], "0c0c0e"); q(cx + 46, gy + 8, 2, 16, "0c0c0e") }
    // the rest of what a dead car looks like: arches dark over the wheels, a rim catching light, chrome on the bumpers, rust bleeding from the sills,
    // a light in the glass, the door handles; one in three burnt out to bare metal, one in four sat on a flat
    for wx in [cx + 19, cx + 75] { let arch = SKShapeNode(path: { let p = CGMutablePath(); p.addArc(center: CGPoint(x: wx, y: gy + 7), radius: 10, startAngle: 0, endAngle: .pi, clockwise: false); return p }()); arch.fillColor = hex("050506"); arch.strokeColor = .clear; pen.addChild(arch)
      dot(wx, gy + 6, 8, "0a0a0b"); dot(wx, gy + 6, 4.2, "5a5a60"); dot(wx, gy + 6, 2, "2a2a2e"); q(wx - 3, gy + 8.5, 3, 1, "9a9aa0", 0.6) }
    if k % 4 == 2 { q(cx + 11, gy - 2, 16, 4, "0a0a0b") }   // the flat
    q(cx - 1, gy + 8, 7, 3, "8a8e94"); q(cx + 90, gy + 8, 7, 3, "8a8e94"); q(cx + 30, gy + 18, 6, 1.4, "8a8e94", 0.7); q(cx + 56, gy + 18, 6, 1.4, "8a8e94", 0.7)
    for r in 0..<3 { q(cx + 10 + CGFloat(seeded(k * 5 + r)) * 70, gy + 7, 6 + CGFloat(r) * 3, 3, "6a3a1e", 0.55) }
    tilt(cx + 30, gy + 31, 1, 9, "a8b8c8", 0.6, 0.35); tilt(cx + 52, gy + 31, 1, 9, "a8b8c8", 0.6, 0.3)
    if k % 3 == 2 { rr(cx, gy + 6, 96, 19, "2a2420", 6, "0c0c0e"); rr(cx + 20, gy + 23, 50, 17, "1e1a18", 5, "0c0c0e"); q(cx + 25, gy + 26, 40, 11, "050506"); for r in 0..<5 { q(cx + 6 + CGFloat(r) * 18, gy + 10, 10, 8, "5a3018", 0.6) }
      let sm = SKSpriteNode(texture: softTex); sm.size = CGSize(width: 60, height: 40); sm.color = .black; sm.colorBlendFactor = 1; sm.alpha = 0.55; sm.position = CGPoint(x: cx + 48, y: gy + 42); pen.addChild(sm) }
    if let g = game, g.s.camp != "heat", g.outdoorTemp(22) < 0 || g.s.weather == "snow" { rr(cx + 21, gy + 39, 48, 3.5, "e6ecf2", 1.5, "c8d0d8"); q(cx + 2, gy + 24, 18, 2.5, "e6ecf2", 0.9); q(cx + 70, gy + 24, 24, 2.5, "e6ecf2", 0.9) } }   // snow lying on the roof, the bonnet and the boot

  func walkHome(_ x: CGFloat, _ gy: CGFloat) {
    q(x, gy, 156, 122, "1d1a18"); var yy = gy + 8; while yy < gy + 122 { q(x, yy, 156, 1, "110f0e", 0.8); yy += 8 }
    poly([(x - 14, gy + 122), (x + 78, gy + 166), (x + 170, gy + 122)], "141110"); box3(x + 108, gy + 140, 14, 34, 5, "221e1c"); box3(x + 106, gy + 172, 18, 3, 6, "2a2420"); q(x - 14, gy + 120, 184, 3, "0c0a09")
    q(x + 18, gy, 30, 54, "100d0b"); q(x + 21, gy, 24, 50, "3a2c22"); q(x + 24, gy + 27, 18, 19, "30241b"); q(x + 24, gy + 4, 18, 19, "30241b"); dot(x + 41, gy + 25, 1.6, "c8a860"); box3(x + 12, gy, 42, 4, 6, "2e2a26"); q(x + 21, gy + 4, 3, 46, "000000", 0.35)
    backWindow(x + 104, gy + 58, 36, 34, 0); backWindow(x + 46, gy + 80, 26, 24, 1) }
}

// Windows across the skyline: going dark one by one when the power dies, coming on one by one when it is over.
extension GameScene {
  func cityLights(_ base: CGFloat, _ seed: Int, _ comingOn: Bool) { var x: CGFloat = -6; var k = seed; var n = 0
    while x < W { let bw = 14 + CGFloat(seeded(k)) * 30, bh = H * (0.08 + CGFloat(seeded(k + 500)) * 0.26); var wy = base + 8
      while wy < base + bh - 6 {
        if seeded(k * 7 + n) > 0.5 { let lw = q(x + 3 + CGFloat(n % 2) * 6, wy, 3, 4, "ffd890", comingOn ? 0 : 0.9); let wait = 0.8 + seeded(k + n * 3) * 8
          if comingOn { lw.run(.sequence([.wait(forDuration: wait), .fadeAlpha(to: 0.9, duration: 0.5)])) } else { lw.run(.sequence([.wait(forDuration: wait), .fadeOut(withDuration: 0.2)])) } }
        wy += 11; n += 1 }
      x += bw + 2; k += 1 } }
}

// What stands in front of the skyline in each opening.
extension GameScene {
  func introScene(_ camp: String, _ base: CGFloat) { let host: SKNode = pen
    if camp == "heat" {
      poly([(0, base), (0, base + H * 0.05), (W * 0.22, base + H * 0.1), (W * 0.5, base + H * 0.04), (W * 0.78, base + H * 0.11), (W, base + H * 0.05), (W, base)], "3a1c12")
      for (i, fx) in [0.14, 0.58, 0.86].enumerated() { let tx = W * CGFloat(fx), ty = base + H * 0.05; tilt(tx, ty + 22, 3, 46, "1a0c08", 0.05 * CGFloat(i - 1)); tilt(tx - 8, ty + 40, 2, 22, "1a0c08", 0.7); tilt(tx + 9, ty + 34, 2, 20, "1a0c08", -0.8); tilt(tx + 4, ty + 50, 1.5, 14, "1a0c08", -0.4) }
      for i in 0..<3 { let hz = q(0, base + H * (0.12 + 0.05 * CGFloat(i)), W, 2, "fff0c8", 0.10); let d = 1.3 + Double(i) * 0.3; hz.run(.repeatForever(.sequence([.moveBy(x: 0, y: 5, duration: d), .moveBy(x: 0, y: -5, duration: d)]))) }
    } else if camp == "outbreak" {
      q(0, base + 30, W, 1.5, "3a4a3a"); q(0, base + 18, W, 1.5, "3a4a3a"); var x: CGFloat = 20; var k = 0
      while x < W { q(x, base, 3, 40, "1a2a1e"); if k % 5 == 2 { tilt(x + 20, base + 24, 15, 15, "d8c040", 0.785); dot(x + 20, base + 24, 3, "1a1a12") }; x += 40; k += 1 }
    } else if camp == "impact" {
      for (i, fx) in [0.18, 0.47, 0.8].enumerated() { let px = W * CGFloat(fx), py = base + H * (0.1 + 0.05 * CGFloat(i % 2)); flame(px - 5, py, 8, 16, "ff8a28", i, to: host); flame(px + 4, py, 7, 13, "ffc040", i + 1, to: host)
        let gl = SKSpriteNode(texture: glowTex); gl.size = CGSize(width: 160, height: 160); gl.blendMode = .add; gl.position = CGPoint(x: px, y: py + 8); host.addChild(gl) }
    } }
}
