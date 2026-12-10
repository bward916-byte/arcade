import SpriteKit
import UIKit

// The five pictures on the campaign cards, painted once: a sky graded to the horizon, a far skyline in the haze, a near one with
// water tanks, chimneys and aerials, a few windows still lit, the power lines, and in front whatever this ending is.
func cardPainting(_ id: String, _ w: CGFloat, _ h: CGFloat) -> SKTexture {
  let key = "card|\(id)|\(Int(w))|\(Int(h))"
  if let t = TEXCACHE[key] { return t }
  let fmt = UIGraphicsImageRendererFormat(); fmt.scale = 3; fmt.opaque = true
  let img = UIGraphicsImageRenderer(size: CGSize(width: w, height: h), format: fmt).image { ctx in
    let c = ctx.cgContext; c.translateBy(x: 0, y: h); c.scaleBy(x: 1, y: -1)   // y up, as in the scene
    var d = Dice(id.count * 977 + Int(w))
    func fill(_ col: String, _ a: CGFloat = 1) { c.setFillColor(hex(col, a).cgColor) }
    func sky(_ top: String, _ mid: String, _ low: String) {
      let cols = [hex(low).cgColor, hex(mid).cgColor, hex(top).cgColor] as CFArray
      if let g = CGGradient(colorsSpace: CGColorSpaceCreateDeviceRGB(), colors: cols, locations: [0, 0.4, 1]) { c.drawLinearGradient(g, start: CGPoint(x: 0, y: 0), end: CGPoint(x: 0, y: h), options: []) } }
    func glow(_ x: CGFloat, _ y: CGFloat, _ r: CGFloat, _ col: String, _ a: CGFloat) {
      let cols = [hex(col, a).cgColor, hex(col, 0).cgColor] as CFArray
      if let g = CGGradient(colorsSpace: CGColorSpaceCreateDeviceRGB(), colors: cols, locations: [0, 1]) { c.drawRadialGradient(g, startCenter: CGPoint(x: x, y: y), startRadius: 0, endCenter: CGPoint(x: x, y: y), endRadius: r, options: []) } }
    func stars(_ n: Int, _ a: CGFloat) { for _ in 0..<n { let s = d.r(0.4, 1.1); fill("f0f0ff", d.r(0.3, a)); c.fillEllipse(in: CGRect(x: d.r(0, w), y: d.r(h * 0.45, h), width: s, height: s)) } }
    // a skyline: far is flat and hazy; near has roof things and lit windows; broken tops when the city has been hit
    func skyline(_ base: CGFloat, _ hi: CGFloat, _ col: String, near: Bool, lit: CGFloat, broken: Bool, warm: String = "ffc878") {
      var x: CGFloat = -4
      while x < w { let bw = d.r(8, near ? 20 : 14), bh = h * d.r(0.08, hi); fill(col)
        if broken && d.f() < 0.45 { let p = CGMutablePath(); p.move(to: CGPoint(x: x, y: base)); p.addLine(to: CGPoint(x: x, y: base + bh)); var k: CGFloat = 0
          while k < bw { k += d.r(2, 4); p.addLine(to: CGPoint(x: x + min(k, bw), y: base + bh - d.r(0, bh * 0.35))) }; p.addLine(to: CGPoint(x: x + bw, y: base)); p.closeSubpath(); c.addPath(p); c.fillPath() }
        else { c.fill(CGRect(x: x, y: base, width: bw, height: bh))
          if near { let r = d.f()
            if r < 0.18 { c.fill(CGRect(x: x + bw * 0.3, y: base + bh, width: bw * 0.4, height: 4)); c.fill(CGRect(x: x + bw * 0.25, y: base + bh + 4, width: bw * 0.5, height: 2.4)) }   // a water tank
            else if r < 0.4 { c.fill(CGRect(x: x + bw * 0.5, y: base + bh, width: 0.7, height: 9)); c.fill(CGRect(x: x + bw * 0.5 - 2.5, y: base + bh + 6, width: 5, height: 0.6)) }   // an aerial
            else if r < 0.55 { c.fill(CGRect(x: x + bw * 0.15, y: base + bh, width: 2.4, height: 3.5)) } } }   // a chimney stack
        if near { var wy = base + 3; while wy < base + bh - 4 { var wx = x + 2; while wx < x + bw - 3 { if d.f() < lit { fill(warm, d.r(0.5, 0.95)); c.fill(CGRect(x: wx, y: wy, width: 1.6, height: 2.2)) }; wx += 3.6 }; wy += 4.6 } }
        x += bw + d.r(0, 1.6) } }
    func wires(_ y: CGFloat, _ col: String) {   // poles and the sag of the lines between them
      fill(col); var px: CGFloat = w * 0.08; var pts: [CGFloat] = []; while px < w + 30 { c.fill(CGRect(x: px, y: 0, width: 1.4, height: y)); c.fill(CGRect(x: px - 4, y: y - 2, width: 9.4, height: 1)); pts.append(px); px += w * 0.42 }
      c.setStrokeColor(hex(col, 0.85).cgColor); c.setLineWidth(0.5)
      for i in 0..<(pts.count - 1) { for s in [CGFloat(-3.5), 4.5] { c.move(to: CGPoint(x: pts[i] + s + 0.7, y: y - 2)); c.addQuadCurve(to: CGPoint(x: pts[i + 1] + s + 0.7, y: y - 2), control: CGPoint(x: (pts[i] + pts[i + 1]) / 2, y: y - 12)) } }
      c.strokePath() }
    func ground(_ col: String, _ y: CGFloat) { fill(col); c.fill(CGRect(x: 0, y: 0, width: w, height: y)) }
    func smoke(_ x: CGFloat, _ y: CGFloat, _ col: String, _ n: Int) { for i in 0..<n { let r = 5 + CGFloat(i) * 2.6; fill(col, max(0.08, 0.5 - CGFloat(i) * 0.05)); c.fillEllipse(in: CGRect(x: x - r - CGFloat(i) * 3.2, y: y + CGFloat(i) * 6.5 - r, width: r * 2.2, height: r * 1.8)) } }

    switch id {
    case "storm":   // no power anywhere: the town black under the lights in the sky, one candle in a window
      sky("02040c", "0c1830", "1a3450"); stars(60, 0.9)
      for b in 0..<9 { let bx = w * (0.02 + 0.11 * CGFloat(b)), top = h * d.r(0.7, 0.98), col = b % 3 == 1 ? "e6466e" : "5affaa"   // curtains of light, streaked
        for s in 0..<14 { let sx = bx + CGFloat(s) * 1.6 + sin(CGFloat(s) * 0.7 + CGFloat(b)) * 2; let cols = [hex(col, 0).cgColor, hex(col, d.r(0.12, 0.32)).cgColor, hex(col, 0).cgColor] as CFArray
          if let g = CGGradient(colorsSpace: CGColorSpaceCreateDeviceRGB(), colors: cols, locations: [0, 0.3, 1]) { c.saveGState(); c.clip(to: CGRect(x: sx, y: h * 0.32, width: 1.1, height: top - h * 0.32)); c.drawLinearGradient(g, start: CGPoint(x: 0, y: h * 0.32), end: CGPoint(x: 0, y: top), options: []); c.restoreGState() } } }
      glow(w * 0.5, h * 0.32, w * 0.7, "3a8a7a", 0.25)
      skyline(h * 0.14, 0.34, "10182a", near: false, lit: 0, broken: false); skyline(h * 0.08, 0.3, "05070c", near: true, lit: 0.004, broken: false, warm: "ffb860")
      wires(h * 0.42, "04050a"); ground("05060a", h * 0.09); fill("1a2a3a", 0.5); c.fill(CGRect(x: 0, y: h * 0.088, width: w, height: 0.6))
    case "heat":   // the sun too big over a dry town, the air shaking over the road, the river bed cracked
      sky("e88a38", "f4b45c", "ffe2a0"); glow(w * 0.62, h * 0.6, h * 1.1, "fff4d0", 0.9); glow(w * 0.62, h * 0.6, h * 0.42, "ffffff", 0.7)
      fill("fff8e0"); c.fillEllipse(in: CGRect(x: w * 0.62 - h * 0.15, y: h * 0.6 - h * 0.15, width: h * 0.3, height: h * 0.3))
      c.setStrokeColor(hex("fff4d0", 0.35).cgColor); c.setLineWidth(0.8); for r in [0.22, 0.3] { c.strokeEllipse(in: CGRect(x: w * 0.62 - h * CGFloat(r), y: h * 0.6 - h * CGFloat(r), width: h * CGFloat(r) * 2, height: h * CGFloat(r) * 2)) }
      fill("c87a44", 0.75); let m = CGMutablePath(); m.move(to: CGPoint(x: 0, y: h * 0.2)); m.addLine(to: CGPoint(x: 0, y: h * 0.36)); m.addLine(to: CGPoint(x: w * 0.12, y: h * 0.44)); m.addLine(to: CGPoint(x: w * 0.3, y: h * 0.44)); m.addLine(to: CGPoint(x: w * 0.4, y: h * 0.3)); m.addLine(to: CGPoint(x: w * 0.75, y: h * 0.33)); m.addLine(to: CGPoint(x: w * 0.82, y: h * 0.42)); m.addLine(to: CGPoint(x: w, y: h * 0.42)); m.addLine(to: CGPoint(x: w, y: h * 0.2)); m.closeSubpath(); c.addPath(m); c.fillPath()   // mesas in the haze
      skyline(h * 0.16, 0.26, "a8603a", near: false, lit: 0, broken: false); skyline(h * 0.12, 0.24, "6a3420", near: true, lit: 0, broken: false)
      for i in 0..<5 { fill("ffe8b0", 0.12); c.fill(CGRect(x: 0, y: h * (0.13 + 0.025 * CGFloat(i)), width: w, height: 0.8)) }   // the shimmer
      ground("8a4a2a", h * 0.13); c.setStrokeColor(hex("4a2414", 0.8).cgColor); c.setLineWidth(0.6)
      for _ in 0..<26 { var p = CGPoint(x: d.r(0, w), y: d.r(1, h * 0.12)); c.move(to: p); for _ in 0..<3 { p.x += d.r(-6, 6); p.y += d.r(-2.5, 2.5); c.addLine(to: p) } }; c.strokePath()
      fill("3a1c10"); c.fill(CGRect(x: w * 0.14, y: h * 0.1, width: 1.8, height: h * 0.34)); c.setStrokeColor(hex("3a1c10").cgColor); c.setLineWidth(1.1)   // a dead tree
      for (a, l) in [(0.7, 0.16), (2.3, 0.14), (1.1, 0.1), (2.0, 0.09)] as [(CGFloat, CGFloat)] { let y0 = h * (0.3 + l); c.move(to: CGPoint(x: w * 0.14 + 0.9, y: y0)); c.addLine(to: CGPoint(x: w * 0.14 + 0.9 + cos(a) * h * l, y: y0 + sin(a) * h * l)) }; c.strokePath()
    case "outbreak":   // a green dusk, the town under curfew, the army's wire across the road and a searchlight going over
      sky("0e1612", "26382c", "56684e"); stars(18, 0.5)
      skyline(h * 0.16, 0.3, "2c3c30", near: false, lit: 0, broken: false); skyline(h * 0.1, 0.3, "0e1410", near: true, lit: 0.05, broken: false, warm: "e8d890")
      let cols = [hex("f0f4d8", 0.38).cgColor, hex("f0f4d8", 0).cgColor] as CFArray   // the searchlight from the checkpoint
      c.saveGState(); let beam = CGMutablePath(); beam.move(to: CGPoint(x: w * 0.88, y: h * 0.12)); beam.addLine(to: CGPoint(x: w * 0.18, y: h * 1.02)); beam.addLine(to: CGPoint(x: w * 0.42, y: h * 1.02)); beam.closeSubpath(); c.addPath(beam); c.clip()
      if let g = CGGradient(colorsSpace: CGColorSpaceCreateDeviceRGB(), colors: cols, locations: [0, 1]) { c.drawLinearGradient(g, start: CGPoint(x: w * 0.88, y: h * 0.12), end: CGPoint(x: w * 0.3, y: h), options: []) }; c.restoreGState()
      glow(w * 0.88, h * 0.13, 10, "ffffff", 0.9)
      ground("0a0e0c", h * 0.1)
      fill("1a1e1a"); var fx: CGFloat = 2; while fx < w { c.fill(CGRect(x: fx, y: h * 0.04, width: 1.3, height: h * 0.2)); fx += w * 0.16 }   // the fence: posts, mesh, a coil of wire along the top
      c.setStrokeColor(hex("3a463c", 0.7).cgColor); c.setLineWidth(0.35); var mx: CGFloat = -h * 0.2
      while mx < w { c.move(to: CGPoint(x: mx, y: h * 0.04)); c.addLine(to: CGPoint(x: mx + h * 0.2, y: h * 0.24)); c.move(to: CGPoint(x: mx + h * 0.2, y: h * 0.04)); c.addLine(to: CGPoint(x: mx, y: h * 0.24)); mx += 3.2 }; c.strokePath()
      c.setStrokeColor(hex("6a766a", 0.8).cgColor); c.setLineWidth(0.5); var cx: CGFloat = 0; while cx < w { c.strokeEllipse(in: CGRect(x: cx, y: h * 0.235, width: 5, height: 4)); cx += 3.2 }
      fill("d8d0a0"); c.fill(CGRect(x: w * 0.38, y: h * 0.12, width: w * 0.24, height: 4)); fill("b8241c"); for s in 0..<4 { c.fill(CGRect(x: w * 0.4 + CGFloat(s) * w * 0.06, y: h * 0.12, width: w * 0.03, height: 4)) }   // the barrier across the road
    case "impact":   // the night it came: a long burning trail, fires under the skyline, smoke leaning off them
      sky("0a0610", "3a1420", "c04a20"); stars(30, 0.7)
      let tcols = [hex("ffe0a0", 0).cgColor, hex("ffcf80", 0.85).cgColor] as CFArray
      c.saveGState(); let tr = CGMutablePath(); tr.move(to: CGPoint(x: w * 1.05, y: h * 1.02)); tr.addLine(to: CGPoint(x: w * 0.42, y: h * 0.49)); tr.addLine(to: CGPoint(x: w * 0.44, y: h * 0.46)); tr.addLine(to: CGPoint(x: w * 1.05, y: h * 0.92)); tr.closeSubpath(); c.addPath(tr); c.clip()
      if let g = CGGradient(colorsSpace: CGColorSpaceCreateDeviceRGB(), colors: tcols, locations: [0, 1]) { c.drawLinearGradient(g, start: CGPoint(x: w, y: h), end: CGPoint(x: w * 0.43, y: h * 0.47), options: []) }; c.restoreGState()
      glow(w * 0.43, h * 0.475, h * 0.3, "ffb060", 0.8); glow(w * 0.43, h * 0.475, 5, "ffffff", 1)
      skyline(h * 0.16, 0.3, "3a1a1c", near: false, lit: 0, broken: false)
      for (x, r) in [(0.18, 0.5), (0.55, 0.42), (0.86, 0.36)] as [(CGFloat, CGFloat)] { glow(w * x, h * 0.12, h * r, "ff6a20", 0.85); smoke(w * x, h * 0.36, "1a0e10", 6) }
      skyline(h * 0.08, 0.3, "0a0608", near: true, lit: 0.02, broken: true, warm: "ff9a40"); ground("08050a", h * 0.09)
    default:   // after the bomb: the cloud standing over what is left, the light under it, ash coming down
      sky("1a1012", "4a2a22", "9a5430"); glow(w * 0.6, h * 0.3, h * 1.2, "ffb070", 0.6)
      let cx = w * 0.6
      let st = [hex("e0a070").cgColor, hex("a86844").cgColor] as CFArray   // the stem, lit from below
      c.saveGState(); let sp = CGMutablePath(); sp.move(to: CGPoint(x: cx - 7, y: h * 0.14)); sp.addQuadCurve(to: CGPoint(x: cx - 4, y: h * 0.6), control: CGPoint(x: cx - 2, y: h * 0.36)); sp.addLine(to: CGPoint(x: cx + 4, y: h * 0.6)); sp.addQuadCurve(to: CGPoint(x: cx + 7, y: h * 0.14), control: CGPoint(x: cx + 2, y: h * 0.36)); sp.closeSubpath(); c.addPath(sp); c.clip()
      if let g = CGGradient(colorsSpace: CGColorSpaceCreateDeviceRGB(), colors: st, locations: [0, 1]) { c.drawLinearGradient(g, start: CGPoint(x: 0, y: h * 0.14), end: CGPoint(x: 0, y: h * 0.6), options: []) }; c.restoreGState()
      for (ox, oy, r, tint) in [(-0.13, 0.62, 0.1, "8a5034"), (0.13, 0.62, 0.1, "8a5034"), (-0.07, 0.7, 0.12, "a8684a"), (0.08, 0.7, 0.12, "a8684a"), (0, 0.66, 0.13, "c8885a"), (0, 0.76, 0.11, "e0a878"), (-0.1, 0.74, 0.08, "b87a54"), (0.11, 0.75, 0.08, "b87a54")] as [(CGFloat, CGFloat, CGFloat, String)] {   // the cap: billows, lighter where the fire under them catches
        let px = cx + ox * h * 1.4, py = h * oy, rr = h * r; let bc = [hex(tint).cgColor, hex("3a2018").cgColor] as CFArray
        c.saveGState(); c.addEllipse(in: CGRect(x: px - rr, y: py - rr, width: rr * 2, height: rr * 2)); c.clip()
        if let g = CGGradient(colorsSpace: CGColorSpaceCreateDeviceRGB(), colors: bc, locations: [0, 1]) { c.drawRadialGradient(g, startCenter: CGPoint(x: px, y: py - rr * 0.4), startRadius: 0, endCenter: CGPoint(x: px, y: py), endRadius: rr * 1.3, options: []) }; c.restoreGState() }
      fill("d8a078", 0.35); c.fillEllipse(in: CGRect(x: cx - h * 0.3, y: h * 0.6, width: h * 0.6, height: h * 0.06))   // the ring round the neck
      skyline(h * 0.12, 0.26, "4a2a20", near: false, lit: 0, broken: true); skyline(h * 0.07, 0.3, "120a0a", near: true, lit: 0.01, broken: true, warm: "ff9a50")
      ground("0e0808", h * 0.08); for _ in 0..<40 { let s = d.r(0.6, 1.3); fill("d8d0c8", d.r(0.3, 0.8)); c.fillEllipse(in: CGRect(x: d.r(0, w), y: d.r(h * 0.1, h), width: s, height: s)) }
    }
  }
  let t = SKTexture(image: img); TEXCACHE[key] = t; return t }

// The Sun close up, for the storm's first shot: brighter at the middle and darkening to red at the rim, the boiling grain of its
// surface, bright patches near the edge, dark spots with their grey fringe, and loops of fire standing off the limb.
func sunTex(_ R: CGFloat) -> SKTexture {
  let key = "sun|\(Int(R))"
  if let t = TEXCACHE[key] { return t }
  let S = R * 2.5, fmt = UIGraphicsImageRendererFormat(); fmt.scale = 2; fmt.opaque = false
  let img = UIGraphicsImageRenderer(size: CGSize(width: S, height: S), format: fmt).image { ctx in
    let c = ctx.cgContext, o = CGPoint(x: S / 2, y: S / 2); var d = Dice(Int(R) * 31 + 7)
    let space = CGColorSpaceCreateDeviceRGB()
    for k in 0..<22 { let a = CGFloat(k) / 22 * .pi * 2 + d.r(-0.1, 0.1), l = R * d.r(0.06, 0.16), w = R * d.r(0.05, 0.12)   // loops of fire off the limb
      let p0 = CGPoint(x: o.x + cos(a - w / R) * R * 0.98, y: o.y + sin(a - w / R) * R * 0.98), p1 = CGPoint(x: o.x + cos(a + w / R) * R * 0.98, y: o.y + sin(a + w / R) * R * 0.98)
      let cp = CGPoint(x: o.x + cos(a) * (R + l * 2), y: o.y + sin(a) * (R + l * 2))
      c.setStrokeColor(UIColor(red: 1, green: d.r(0.35, 0.6), blue: 0.15, alpha: d.r(0.25, 0.6)).cgColor); c.setLineWidth(d.r(1.5, 4)); c.setLineCap(.round)
      c.move(to: p0); c.addQuadCurve(to: p1, control: cp); c.strokePath() }
    if let g = CGGradient(colorsSpace: space, colors: [UIColor(red: 1, green: 0.55, blue: 0.15, alpha: 0.5).cgColor, UIColor(red: 1, green: 0.4, blue: 0.1, alpha: 0).cgColor] as CFArray, locations: [0, 1]) {
      c.drawRadialGradient(g, startCenter: o, startRadius: R * 0.98, endCenter: o, endRadius: R * 1.18, options: []) }   // the corona close in
    c.saveGState(); c.addEllipse(in: CGRect(x: o.x - R, y: o.y - R, width: R * 2, height: R * 2)); c.clip()
    let cols = [UIColor(red: 1, green: 0.98, blue: 0.86, alpha: 1), UIColor(red: 1, green: 0.86, blue: 0.48, alpha: 1), UIColor(red: 1, green: 0.66, blue: 0.22, alpha: 1), UIColor(red: 0.86, green: 0.36, blue: 0.08, alpha: 1)].map { $0.cgColor } as CFArray
    if let g = CGGradient(colorsSpace: space, colors: cols, locations: [0, 0.45, 0.8, 1]) { c.drawRadialGradient(g, startCenter: o, startRadius: 0, endCenter: o, endRadius: R, options: []) }
    for _ in 0..<Int(R * 9) { let a = d.r(0, .pi * 2), rr = R * sqrt(d.f()), s = R * d.r(0.012, 0.026)   // the grain
      let bright = d.f() < 0.5; c.setFillColor(bright ? UIColor(red: 1, green: 0.96, blue: 0.8, alpha: 0.12).cgColor : UIColor(red: 0.7, green: 0.3, blue: 0.05, alpha: 0.1).cgColor)
      c.fillEllipse(in: CGRect(x: o.x + cos(a) * rr - s, y: o.y + sin(a) * rr - s, width: s * 2, height: s * 2)) }
    for _ in 0..<14 { let a = d.r(0, .pi * 2), rr = R * d.r(0.8, 0.95), s = R * d.r(0.03, 0.07)   // bright patches near the rim
      c.setFillColor(UIColor(red: 1, green: 0.95, blue: 0.75, alpha: 0.22).cgColor); c.fillEllipse(in: CGRect(x: o.x + cos(a) * rr - s, y: o.y + sin(a) * rr - s * 0.6, width: s * 2, height: s * 1.2)) }
    for k in 0..<7 { let a = d.r(0.3, 1.5) + (k % 2 == 0 ? 0 : 3.1), rr = R * d.r(0.25, 0.75), s = R * d.r(0.015, 0.04)   // spots: grey fringe, dark heart
      let px = o.x + cos(a) * rr, py = o.y + sin(a) * rr
      c.setFillColor(UIColor(red: 0.55, green: 0.24, blue: 0.06, alpha: 0.7).cgColor); c.fillEllipse(in: CGRect(x: px - s * 1.9, y: py - s * 1.6, width: s * 3.8, height: s * 3.2))
      c.setFillColor(UIColor(red: 0.2, green: 0.07, blue: 0.02, alpha: 0.9).cgColor); c.fillEllipse(in: CGRect(x: px - s, y: py - s * 0.8, width: s * 2, height: s * 1.6)) }
    c.restoreGState() }
  let t = SKTexture(image: img); TEXCACHE[key] = t; return t }

// The Earth from far off, for the storm's second shot: deep blue sea, brown and green land, white cloud in bands and curls, a pale
// cap at the pole, the thin blue air round the edge, and night coming over the far side.
func earthTex(_ r: CGFloat) -> SKTexture {
  let key = "earth|\(Int(r))"
  if let t = TEXCACHE[key] { return t }
  let S = r * 2.4, fmt = UIGraphicsImageRendererFormat(); fmt.scale = 2; fmt.opaque = false
  let img = UIGraphicsImageRenderer(size: CGSize(width: S, height: S), format: fmt).image { ctx in
    let c = ctx.cgContext, o = CGPoint(x: S / 2, y: S / 2); var d = Dice(Int(r) * 17 + 3); let space = CGColorSpaceCreateDeviceRGB()
    if let g = CGGradient(colorsSpace: space, colors: [UIColor(red: 0.35, green: 0.6, blue: 1, alpha: 0.55).cgColor, UIColor(red: 0.3, green: 0.5, blue: 1, alpha: 0).cgColor] as CFArray, locations: [0, 1]) {
      c.drawRadialGradient(g, startCenter: o, startRadius: r * 0.98, endCenter: o, endRadius: r * 1.14, options: []) }   // the air
    c.saveGState(); c.addEllipse(in: CGRect(x: o.x - r, y: o.y - r, width: r * 2, height: r * 2)); c.clip()
    if let g = CGGradient(colorsSpace: space, colors: [UIColor(red: 0.16, green: 0.42, blue: 0.66, alpha: 1).cgColor, UIColor(red: 0.04, green: 0.16, blue: 0.34, alpha: 1).cgColor] as CFArray, locations: [0, 1]) {
      c.drawRadialGradient(g, startCenter: CGPoint(x: o.x - r * 0.3, y: o.y + r * 0.25), startRadius: 0, endCenter: o, endRadius: r * 1.05, options: []) }
    for (lx, ly, s) in [(-0.45, 0.3, 0.42), (-0.15, -0.35, 0.36), (0.25, 0.4, 0.3), (-0.6, -0.25, 0.2), (0.35, -0.2, 0.22)] as [(CGFloat, CGFloat, CGFloat)] {   // land: many overlapping lumps
      for k in 0..<26 { let a = d.r(0, .pi * 2), dd = r * s * sqrt(d.f()), rr = r * s * d.r(0.18, 0.4)
        let cx = o.x + lx * r + cos(a) * dd, cy = o.y + ly * r + sin(a) * dd * 0.7
        c.setFillColor(UIColor(red: d.r(0.32, 0.5), green: d.r(0.38, 0.5), blue: d.r(0.2, 0.28), alpha: 1).cgColor); c.fillEllipse(in: CGRect(x: cx - rr, y: cy - rr * 0.75, width: rr * 2, height: rr * 1.5))
        if k % 3 == 0 { c.setFillColor(UIColor(red: 0.62, green: 0.52, blue: 0.34, alpha: 0.6).cgColor); c.fillEllipse(in: CGRect(x: cx - rr * 0.5, y: cy - rr * 0.3, width: rr, height: rr * 0.6)) } } }
    c.setFillColor(UIColor(white: 0.95, alpha: 0.9).cgColor); c.fillEllipse(in: CGRect(x: o.x - r * 0.5, y: o.y + r * 0.86, width: r, height: r * 0.3))   // the cap
    c.setLineCap(.round)
    for _ in 0..<40 { let y = o.y + d.r(-0.9, 0.9) * r, x0 = o.x + d.r(-1, 0.6) * r, l = r * d.r(0.15, 0.6)   // cloud
      c.setStrokeColor(UIColor(white: 1, alpha: d.r(0.25, 0.6)).cgColor); c.setLineWidth(r * d.r(0.02, 0.06))
      c.move(to: CGPoint(x: x0, y: y)); c.addQuadCurve(to: CGPoint(x: x0 + l, y: y + d.r(-0.08, 0.08) * r), control: CGPoint(x: x0 + l / 2, y: y + d.r(-0.12, 0.12) * r)); c.strokePath() }
    for _ in 0..<4 { let cx = o.x + d.r(-0.6, 0.4) * r, cy = o.y + d.r(-0.6, 0.6) * r, rr = r * d.r(0.06, 0.12)
      c.setStrokeColor(UIColor(white: 1, alpha: 0.5).cgColor); c.setLineWidth(r * 0.025); c.addArc(center: CGPoint(x: cx, y: cy), radius: rr, startAngle: 0, endAngle: 4.4, clockwise: false); c.strokePath() }
    if let g = CGGradient(colorsSpace: space, colors: [UIColor(red: 0.01, green: 0.03, blue: 0.07, alpha: 0).cgColor, UIColor(red: 0.01, green: 0.03, blue: 0.07, alpha: 0.93).cgColor] as CFArray, locations: [0, 1]) {
      c.drawLinearGradient(g, start: CGPoint(x: o.x + r * 0.05, y: o.y), end: CGPoint(x: o.x + r * 0.7, y: o.y), options: [.drawsAfterEndLocation]) }   // night on the far side
    c.restoreGState() }
  let t = SKTexture(image: img); TEXCACHE[key] = t; return t }
