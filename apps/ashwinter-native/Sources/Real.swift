import SpriteKit
import UIKit

// Things painted to look like what they are, and shared by every screen that shows them:
// fire, the moon, the sun's disc, clouds, and the cloud that stood over the city.

func paint(_ key: String, _ w: CGFloat, _ h: CGFloat, _ draw: (CGContext) -> Void) -> SKTexture {
  if let t = TEXCACHE[key] { return t }
  let fmt = UIGraphicsImageRendererFormat(); fmt.scale = 2; fmt.opaque = false
  let img = UIGraphicsImageRenderer(size: CGSize(width: w, height: h), format: fmt).image { ctx in let c = ctx.cgContext; c.translateBy(x: 0, y: h); c.scaleBy(x: 1, y: -1); draw(c) }
  let t = SKTexture(image: img); TEXCACHE[key] = t; return t }

func radial(_ c: CGContext, _ o: CGPoint, _ r0: CGFloat, _ r1: CGFloat, _ cols: [UIColor], _ locs: [CGFloat]) {
  if let g = CGGradient(colorsSpace: CGColorSpaceCreateDeviceRGB(), colors: cols.map { $0.cgColor } as CFArray, locations: locs) {
    c.drawRadialGradient(g, startCenter: o, startRadius: r0, endCenter: o, endRadius: r1, options: []) } }

// One tongue of fire: white at the root, yellow, orange, then red where it thins out, leaning a little, soft at its edge.
func flameTex(_ v: Int) -> SKTexture { return paint("flame\(v)", 48, 96) { c in
  var d = Dice(v * 17 + 3); let lean = d.r(-6, 6), bend = d.r(-5, 5)
  func tongue(_ s: CGFloat) -> CGPath { let p = CGMutablePath(), w = 15 * s, h = 84 * s, bx: CGFloat = 24, by: CGFloat = 6
    let tip = CGPoint(x: bx + lean * s, y: by + h)
    p.move(to: CGPoint(x: bx, y: by))
    p.addCurve(to: tip, control1: CGPoint(x: bx + w * 1.5, y: by + h * 0.02), control2: CGPoint(x: bx + w * 0.5 + bend * s, y: by + h * 0.6))
    p.addCurve(to: CGPoint(x: bx, y: by), control1: CGPoint(x: bx - w * 0.5 + bend * s, y: by + h * 0.6), control2: CGPoint(x: bx - w * 1.5, y: by + h * 0.02))
    p.closeSubpath(); return p }
  let layers: [(CGFloat, CGFloat, CGFloat, CGFloat, CGFloat)] = [(1, 0.8, 0.16, 0.03, 0.45), (0.86, 0.98, 0.36, 0.05, 0.7), (0.7, 1, 0.58, 0.1, 0.9), (0.54, 1, 0.78, 0.26, 1), (0.38, 1, 0.92, 0.55, 1), (0.22, 1, 0.98, 0.88, 1)]
  for (s, r, g, b, a) in layers { let col = UIColor(red: r, green: g, blue: b, alpha: a).cgColor
    c.setShadow(offset: .zero, blur: 3 * s + 1, color: col); c.setFillColor(col); c.addPath(tongue(s)); c.fillPath() } } }

// The moon: lit from the upper left, its seas, a few bright craters with rays, darker toward the limb.
func moonTex(_ part: Bool) -> SKTexture { return paint("moon\(part)", 68, 68) { c in
  let R: CGFloat = 32, o = CGPoint(x: 34, y: 34); var d = Dice(77)
  c.saveGState(); c.addEllipse(in: CGRect(x: o.x - R, y: o.y - R, width: R * 2, height: R * 2)); c.clip()
  radial(c, CGPoint(x: o.x - R * 0.25, y: o.y + R * 0.25), 0, R * 1.6, [hex("f6f3e8"), hex("e2dece"), hex("b4b0a2")], [0, 0.55, 1])
  let seas: [(CGFloat, CGFloat, CGFloat, CGFloat)] = [(-0.3, 0.42, 0.3, 0.26), (0.14, 0.4, 0.19, 0.18), (0.32, 0.16, 0.22, 0.2), (-0.56, 0.08, 0.26, 0.4), (-0.16, -0.3, 0.2, 0.16), (0.62, 0.32, 0.1, 0.12), (0.5, -0.06, 0.13, 0.17), (-0.36, -0.12, 0.16, 0.14)]
  for (dx, dy, rw, rh) in seas { let col = hex("7e7c78", 0.42).cgColor; c.setShadow(offset: .zero, blur: 4, color: col); c.setFillColor(col)
    c.fillEllipse(in: CGRect(x: o.x + (dx - rw) * R, y: o.y + (dy - rh) * R, width: rw * 2 * R, height: rh * 2 * R)) }
  c.setShadow(offset: .zero, blur: 0, color: nil)
  for _ in 0..<22 { let a = d.r(0, 6.28), rr = sqrt(d.f()) * R * 0.92, cr = d.r(0.6, 1.8), x = o.x + cos(a) * rr, y = o.y + sin(a) * rr   // small craters: a dark bowl, a lit lip
    c.setFillColor(hex("6e6c66", 0.35).cgColor); c.fillEllipse(in: CGRect(x: x - cr, y: y - cr, width: cr * 2, height: cr * 2))
    c.setFillColor(hex("fffdf4", 0.5).cgColor); c.fillEllipse(in: CGRect(x: x - cr + 0.5, y: y - cr - 0.5, width: cr * 1.4, height: cr * 1.4)) }
  let ty = CGPoint(x: o.x - R * 0.1, y: o.y - R * 0.66); c.setStrokeColor(hex("fffdf4", 0.22).cgColor); c.setLineWidth(0.7)   // the bright crater in the south, and its rays
  for k in 0..<9 { let a = CGFloat(k) * 0.7 + 0.2, l = R * d.r(0.3, 0.7); c.move(to: ty); c.addLine(to: CGPoint(x: ty.x + cos(a) * l, y: ty.y + sin(a) * l)); c.strokePath() }
  c.setFillColor(hex("fffdf4", 0.8).cgColor); c.fillEllipse(in: CGRect(x: ty.x - 1.6, y: ty.y - 1.6, width: 3.2, height: 3.2))
  radial(c, o, R * 0.55, R, [UIColor(white: 0, alpha: 0), UIColor(red: 0.05, green: 0.06, blue: 0.1, alpha: 0.42)], [0, 1])
  if part { c.setBlendMode(.destinationOut); let col = UIColor(white: 0, alpha: 0.94).cgColor; c.setShadow(offset: .zero, blur: 6, color: col); c.setFillColor(col)   // the part in its own shadow is simply sky, soft where the light gives out
    c.fillEllipse(in: CGRect(x: o.x - R + R * 1.15, y: o.y - R + R * 0.2, width: R * 2.1, height: R * 2.1)) }
  c.restoreGState() } }

// The sun's disc: too bright to have an edge. White through the middle, its colour only in the flare around it.
func sunDiscTex() -> SKTexture { return paint("sundisc", 128, 128) { c in let o = CGPoint(x: 64, y: 64)
  radial(c, o, 0, 64, [UIColor(white: 1, alpha: 1), UIColor(red: 1, green: 0.98, blue: 0.9, alpha: 1), UIColor(red: 1, green: 0.9, blue: 0.62, alpha: 0.55), UIColor(red: 1, green: 0.8, blue: 0.45, alpha: 0.16), UIColor(red: 1, green: 0.75, blue: 0.4, alpha: 0)], [0, 0.36, 0.46, 0.68, 1]) } }

// A cloud: heaped at the top where the light is, flat and grey underneath.
func cloudTex(_ v: Int) -> SKTexture { return paint("cloud\(v)", 260, 100) { c in var d = Dice(v * 53 + 11)
  var puffs: [(CGFloat, CGFloat, CGFloat)] = []
  for i in 0..<16 { let u = CGFloat(i) / 15, x = 34 + u * 192 + d.r(-8, 8), hump = sin(u * .pi), r = 12 + hump * d.r(10, 22); puffs.append((x, 30 + r * 0.55 + hump * d.r(0, 12), r)) }
  func lay(_ col: UIColor, _ dy: CGFloat, _ k: CGFloat, _ blur: CGFloat) { c.setShadow(offset: .zero, blur: blur, color: col.cgColor); c.setFillColor(col.cgColor)
    for (x, y, r) in puffs { c.fillEllipse(in: CGRect(x: x - r * k, y: y + dy - r * k, width: r * 2 * k, height: r * 2 * k)) } }
  lay(UIColor(white: 0.46, alpha: 0.5), -5, 1.0, 9)      // the underside
  lay(UIColor(white: 0.74, alpha: 0.8), 0, 0.92, 6)      // the body
  lay(UIColor(white: 1, alpha: 0.9), 5, 0.66, 5)         // the lit tops
  c.setShadow(offset: .zero, blur: 0, color: nil); c.setBlendMode(.destinationOut)   // a flat base, fading out
  linGrad(c, CGPoint(x: 0, y: 14), CGPoint(x: 0, y: 36), UIColor.black.cgColor, 1); c.setFillColor(UIColor.black.cgColor); c.fill(CGRect(x: 0, y: 0, width: 260, height: 14)) } }

// The cloud over the city: a stem with a skirt at its foot, a rolled collar under the cap, the cap heaped like a cauliflower,
// lit orange from the fire under it and from the low sun to the left, dark across the top.
func mushroomTex() -> SKTexture { return paint("mushroom", 300, 330) { c in var d = Dice(41); let mx: CGFloat = 150
  func puff(_ x: CGFloat, _ y: CGFloat, _ r: CGFloat, _ heat: CGFloat) {   // heat: how much of the fire's light reaches it
    let lit = CGPoint(x: x - r * 0.3, y: y - r * 0.38)
    let hi = UIColor(red: 0.62 + 0.36 * heat, green: 0.4 + 0.26 * heat, blue: 0.3 + 0.08 * heat, alpha: 1)
    let mid = UIColor(red: 0.42 + 0.2 * heat, green: 0.27 + 0.08 * heat, blue: 0.22, alpha: 1), lo = UIColor(red: 0.2, green: 0.13, blue: 0.13, alpha: 1)
    c.saveGState(); c.addEllipse(in: CGRect(x: x - r, y: y - r, width: r * 2, height: r * 2)); c.clip(); radial(c, lit, 0, r * 1.5, [hi, mid, lo], [0, 0.5, 1]); c.restoreGState() }
  // the stem
  let stem = CGMutablePath(); stem.move(to: CGPoint(x: mx - 62, y: 0)); stem.addCurve(to: CGPoint(x: mx - 17, y: 120), control1: CGPoint(x: mx - 26, y: 14), control2: CGPoint(x: mx - 16, y: 60))
  stem.addLine(to: CGPoint(x: mx - 26, y: 215)); stem.addLine(to: CGPoint(x: mx + 26, y: 215)); stem.addLine(to: CGPoint(x: mx + 17, y: 120))
  stem.addCurve(to: CGPoint(x: mx + 62, y: 0), control1: CGPoint(x: mx + 16, y: 60), control2: CGPoint(x: mx + 26, y: 14)); stem.closeSubpath()
  c.saveGState(); c.addPath(stem); c.clip()
  if let g = CGGradient(colorsSpace: CGColorSpaceCreateDeviceRGB(), colors: [hex("3a2420").cgColor, hex("c8804c").cgColor, hex("f0b070").cgColor, hex("8a543c").cgColor, hex("2c1c1a").cgColor] as CFArray, locations: [0, 0.3, 0.45, 0.72, 1]) {
    c.drawLinearGradient(g, start: CGPoint(x: mx - 40, y: 0), end: CGPoint(x: mx + 40, y: 0), options: [.drawsBeforeStartLocation, .drawsAfterEndLocation]) }
  for _ in 0..<26 { let x = mx + d.r(-24, 24); c.setStrokeColor(UIColor(white: 0, alpha: d.r(0.04, 0.12)).cgColor); c.setLineWidth(d.r(0.8, 2.4)); c.move(to: CGPoint(x: x + d.r(-12, 12), y: 0)); c.addLine(to: CGPoint(x: x, y: 215)); c.strokePath() }
  c.restoreGState()
  for i in 0..<14 { let u = CGFloat(i) / 13; puff(mx - 76 + u * 152 + d.r(-4, 4), 6 + d.r(0, 8), 13 + d.r(0, 8), 0.3) }                 // dust thrown out along the ground
  for i in 0..<9 { let u = CGFloat(i) / 8; puff(mx - 40 + u * 80, 128 + sin(u * .pi) * 5 + d.r(-2, 2), 8 + d.r(0, 4), 0.55) }            // the skirt round the stem
  // the cap, back to front and top to bottom: the crown in shadow, the shoulders, then the rolled collar lit from below
  let cy: CGFloat = 250, R: CGFloat = 54
  for i in 0..<16 { let a = CGFloat(i) / 15 * .pi, x = mx + cos(a) * R * 1.75 + d.r(-4, 4), y = cy + sin(a) * R * 0.95 + d.r(-3, 3); puff(x, y, R * d.r(0.4, 0.56), 0.05 + 0.25 * (1 - sin(a))) }
  for i in 0..<18 { let u = CGFloat(i) / 17, x = mx + (u - 0.5) * R * 3.5 + d.r(-5, 5), y = cy + sin(u * .pi) * R * 0.5 + d.r(-6, 8); puff(x, y, R * d.r(0.42, 0.6), 0.3) }
  for i in 0..<15 { let u = CGFloat(i) / 14, x = mx + (u - 0.5) * R * 4.3 + d.r(-4, 4), y = cy - R * 0.32 - sin(u * .pi) * R * 0.12 + d.r(-4, 4); puff(x, y, R * d.r(0.36, 0.5), 0.6) }
  for i in 0..<12 { let u = CGFloat(i) / 11, x = mx + (u - 0.5) * R * 3.3 + d.r(-3, 3), y = cy - R * 0.78 + abs(u - 0.5) * R * 0.5 + d.r(-3, 3); puff(x, y, R * d.r(0.26, 0.38), 0.95) } } }

// The district seen from above at night: roofs with a lit edge and a shadow thrown to one side, yards and the dark heads of trees,
// blocks burnt out, a street lamp or a fire here and there, the river with its banks and the bridges over it.
func districtTex(_ w: CGFloat, _ h: CGFloat) -> SKTexture { let key = "district|\(Int(w))|\(Int(h))"; if let t = TEXCACHE[key] { return t }
  let fmt = UIGraphicsImageRendererFormat(); fmt.scale = 2; fmt.opaque = true
  let img = UIGraphicsImageRenderer(size: CGSize(width: w, height: h), format: fmt).image { ctx in let c = ctx.cgContext; var d = Dice(77)
    c.setFillColor(hex("1d1e20").cgColor); c.fill(CGRect(x: 0, y: 0, width: w, height: h))
    for _ in 0..<500 { c.setFillColor(UIColor(white: d.r(0.1, 0.2), alpha: 0.5).cgColor); c.fill(CGRect(x: d.r(0, w), y: d.r(0, h), width: d.r(1, 3), height: 1)) }   // worn asphalt
    let rv = CGMutablePath(); rv.move(to: CGPoint(x: -10, y: h * 0.7)); rv.addCurve(to: CGPoint(x: w + 10, y: h * 0.82), control1: CGPoint(x: w * 0.35, y: h * 0.42), control2: CGPoint(x: w * 0.65, y: h * 1.0))
    let bank = rv.copy(strokingWithWidth: 30, lineCap: .butt, lineJoin: .round, miterLimit: 1)
    var lamps: [CGPoint] = []
    c.saveGState(); c.translateBy(x: w / 2, y: h / 2); c.rotate(by: -0.06)
    let ca = cos(CGFloat(-0.06)), sa = sin(CGFloat(-0.06))
    func page(_ x: CGFloat, _ y: CGFloat) -> CGPoint { return CGPoint(x: w / 2 + x * ca - y * sa, y: h / 2 + x * sa + y * ca) }   // where a point of the tilted grid lands on the page
    var yy = -h; var row = 0
    while yy < h { let bh = d.r(28, 46); var xx = -w; var col = 0
      while xx < w { let bw = d.r(36, 72), kind = d.f(), rect = CGRect(x: xx + 4, y: yy + 4, width: bw - 8, height: bh - 8)
        let onRiver = bank.contains(page(rect.midX, rect.midY))
        if !onRiver && kind < 0.9 {
          if kind < 0.07 {   // a yard or a small park: bare ground and the heads of trees
            c.setFillColor(hex("1f2420").cgColor); c.fill(rect)
            for _ in 0..<Int(d.r(4, 9)) { let r = d.r(3, 6), x = d.r(rect.minX + 6, rect.maxX - 6), y = d.r(rect.minY + 6, rect.maxY - 6)
              c.setFillColor(hex("0c0e0c", 0.7).cgColor); c.fillEllipse(in: CGRect(x: x - r + 2, y: y - r + 2, width: r * 2, height: r * 2))
              c.setFillColor(hex(d.f() < 0.5 ? "2a3328" : "262a22").cgColor); c.fillEllipse(in: CGRect(x: x - r, y: y - r, width: r * 2, height: r * 2)) }
          } else {
            let burnt = kind < 0.16, roof = burnt ? "16130f" : ["34363a", "383a3e", "2f3135", "3c3d40", "3a3632"][Int(d.r(0, 4.99))]
            // one block is several buildings side by side, each roof its own height
            var bx = rect.minX; while bx < rect.maxX - 6 { let pw = min(rect.maxX - bx, d.r(12, 30)), inset = d.r(0, 5), r2 = CGRect(x: bx, y: rect.minY + inset, width: pw - 1.5, height: rect.height - inset - d.r(0, 4))
              c.setFillColor(UIColor(white: 0, alpha: 0.55).cgColor); c.fill(r2.offsetBy(dx: 3, dy: 3))                       // its shadow on the street
              c.setFillColor(hex(roof).cgColor); c.fill(r2)
              if burnt { c.setFillColor(hex("0a0908").cgColor); c.fill(r2.insetBy(dx: 2.5, dy: 2.5)); for _ in 0..<3 { c.setFillColor(hex("3a2c22", 0.8).cgColor); c.fill(CGRect(x: d.r(r2.minX + 2, r2.maxX - 4), y: d.r(r2.minY + 2, r2.maxY - 3), width: d.r(2, 7), height: 1.2)) } }   // open to the sky, a few rafters left
              else {
                c.setFillColor(UIColor(white: 1, alpha: 0.09).cgColor); c.fill(CGRect(x: r2.minX, y: r2.minY, width: r2.width, height: 1.2)); c.fill(CGRect(x: r2.minX, y: r2.minY, width: 1.2, height: r2.height))   // the parapet catching what light there is
                if d.f() < 0.4 { c.setFillColor(UIColor(white: 0, alpha: 0.22).cgColor); c.fill(CGRect(x: r2.minX, y: r2.midY, width: r2.width, height: r2.height / 2)); c.setFillColor(UIColor(white: 1, alpha: 0.06).cgColor); c.fill(CGRect(x: r2.minX, y: r2.midY - 0.6, width: r2.width, height: 1.2)) }   // a pitched roof: one slope in shade, the ridge between
                else { for _ in 0..<Int(d.r(0, 3)) { let vx = d.r(r2.minX + 2, max(r2.minX + 3, r2.maxX - 6)), vy = d.r(r2.minY + 2, max(r2.minY + 3, r2.maxY - 6)), vw = d.r(2.5, 5)   // a flat one: vents, a tank, a stair head
                    c.setFillColor(UIColor(white: 0, alpha: 0.5).cgColor); c.fill(CGRect(x: vx + 1.2, y: vy + 1.2, width: vw, height: vw)); c.setFillColor(hex("4a4c50").cgColor); c.fill(CGRect(x: vx, y: vy, width: vw, height: vw)) } } }
              bx += pw }
            if d.f() < 0.07 { lamps.append(page(rect.maxX + 3, rect.minY - 2)) } } }
        xx += bw + (col % 5 == 4 ? 10 : 0); col += 1 }
      yy += bh + (row % 4 == 3 ? 9 : 0); row += 1 }
    c.restoreGState()
    // the river: mud banks, dark water, a little sky on it; then the bridges
    c.addPath(rv); c.setStrokeColor(hex("26221c").cgColor); c.setLineWidth(24); c.strokePath()
    c.addPath(rv); c.setStrokeColor(hex("101a24").cgColor); c.setLineWidth(17); c.strokePath()
    c.addPath(rv); c.setStrokeColor(hex("1c2c3c").cgColor); c.setLineWidth(11); c.strokePath()
    c.addPath(rv); c.setStrokeColor(hex("3a5068", 0.35).cgColor); c.setLineWidth(1.2); c.setLineDash(phase: 0, lengths: [14, 22]); c.strokePath(); c.setLineDash(phase: 0, lengths: [])
    for u in [0.16, 0.4, 0.63, 0.86] as [CGFloat] { let t = u, a = CGPoint(x: -10, y: h * 0.7), p1 = CGPoint(x: w * 0.35, y: h * 0.42), p2 = CGPoint(x: w * 0.65, y: h * 1.0), b = CGPoint(x: w + 10, y: h * 0.82), m = 1 - t
      let k0: CGFloat = m * m * m, k1: CGFloat = 3 * m * m * t, k2: CGFloat = 3 * m * t * t, k3: CGFloat = t * t * t
      let px: CGFloat = k0 * a.x + k1 * p1.x + k2 * p2.x + k3 * b.x
      let py: CGFloat = k0 * a.y + k1 * p1.y + k2 * p2.y + k3 * b.y
      c.saveGState(); c.translateBy(x: px, y: py); c.rotate(by: -0.06)
      c.setFillColor(UIColor(white: 0, alpha: 0.5).cgColor); c.fill(CGRect(x: -3, y: -15, width: 10, height: 34)); c.setFillColor(hex("3e3f42").cgColor); c.fill(CGRect(x: -5, y: -17, width: 10, height: 34))
      c.setFillColor(hex("56575a").cgColor); c.fill(CGRect(x: -5, y: -17, width: 1.2, height: 34)); c.fill(CGRect(x: 3.8, y: -17, width: 1.2, height: 34)); c.restoreGState() }
    for (i, p) in lamps.enumerated() { let fire = i % 4 == 0, col = fire ? UIColor(red: 1, green: 0.5, blue: 0.15, alpha: 1) : UIColor(red: 1, green: 0.85, blue: 0.6, alpha: 1)   // a lamp someone has lit, or something still burning
      radial(c, p, 0, fire ? 16 : 10, [col.withAlphaComponent(fire ? 0.4 : 0.28), col.withAlphaComponent(0)], [0, 1]); c.setFillColor(col.cgColor); c.fillEllipse(in: CGRect(x: p.x - 1, y: p.y - 1, width: 2, height: 2)) }
    linGrad(c, CGPoint(x: 0, y: 0), CGPoint(x: 0, y: h * 0.25), UIColor.black.cgColor, 0.35); linGrad(c, CGPoint(x: 0, y: h), CGPoint(x: 0, y: h * 0.75), UIColor.black.cgColor, 0.35) }
  let t = SKTexture(image: img); TEXCACHE[key] = t; return t }

// A sky as one smooth wash, colours given from the horizon up.
func skyTex(_ cols: [String]) -> SKTexture { return paint("sky|" + cols.joined(), 8, 128) { c in
  if let g = CGGradient(colorsSpace: CGColorSpaceCreateDeviceRGB(), colors: cols.map { hex($0).cgColor } as CFArray, locations: nil) { c.drawLinearGradient(g, start: .zero, end: CGPoint(x: 0, y: 128), options: []) } } }

// A row of roofs against the sky, in white so it can be given any colour: pitched roofs with chimneys, flat ones with a tank on legs,
// an aerial or the head of a stair.
func roofsTex(_ w: CGFloat, _ seed: Int) -> SKTexture { return paint("roofs|\(Int(w))|\(seed)", w, 64) { c in
  var d = Dice(seed * 7 + 5); var x: CGFloat = -4; c.setFillColor(UIColor.white.cgColor)
  while x < w { let bw = d.r(12, 32), bh = d.r(9, 30), kind = d.f()
    c.fill(CGRect(x: x, y: 0, width: bw, height: bh))
    if kind < 0.3 { c.move(to: CGPoint(x: x - 1.5, y: bh)); c.addLine(to: CGPoint(x: x + bw / 2, y: bh + bw * 0.3)); c.addLine(to: CGPoint(x: x + bw + 1.5, y: bh)); c.closePath(); c.fillPath()
      c.fill(CGRect(x: x + bw * 0.7, y: bh + 1, width: 3, height: bw * 0.3)) }
    else if kind < 0.44 { c.fill(CGRect(x: x + bw * 0.3, y: bh, width: 1, height: 5)); c.fill(CGRect(x: x + bw * 0.3 + 6, y: bh, width: 1, height: 5)); c.fill(CGRect(x: x + bw * 0.3 - 1.5, y: bh + 5, width: 10, height: 6)) }
    else if kind < 0.6 { c.fill(CGRect(x: x + bw * 0.6, y: bh, width: 0.9, height: 11)); c.fill(CGRect(x: x + bw * 0.6 - 3, y: bh + 8, width: 7, height: 0.8)); c.fill(CGRect(x: x + bw * 0.6 - 2, y: bh + 5, width: 5, height: 0.8)) }
    else if kind < 0.74 { c.fill(CGRect(x: x + bw * 0.15, y: bh, width: bw * 0.4, height: 5)) }
    x += bw + d.r(0, 2) } } }

extension GameScene {
  // The moon in a sky, with the light it throws round itself.
  @discardableResult func moonAt(_ x: CGFloat, _ y: CGFloat, _ r: CGFloat, to parent: SKNode, dim: CGFloat = 1, part: Bool = false) -> SKNode {
    let n = SKNode(); n.position = CGPoint(x: x, y: y); parent.addChild(n)
    let halo = SKSpriteNode(texture: softTex); halo.size = CGSize(width: r * 9, height: r * 9); halo.color = hex("c8d8f0"); halo.colorBlendFactor = 1; halo.blendMode = .add; halo.alpha = 0.32 * dim; n.addChild(halo)
    let m = SKSpriteNode(texture: moonTex(part)); m.size = CGSize(width: r * 2.125, height: r * 2.125); m.alpha = (0.4 + 0.6 * dim); n.addChild(m); return n }
  // The sun as a disc of light, r being the white of it.
  @discardableResult func sunAt(_ x: CGFloat, _ y: CGFloat, _ r: CGFloat, to parent: SKNode, tint: String = "ffffff") -> SKSpriteNode {
    let s = SKSpriteNode(texture: sunDiscTex()); s.size = CGSize(width: r * 5, height: r * 5); s.position = CGPoint(x: x, y: y); s.color = hex(tint); s.colorBlendFactor = tint == "ffffff" ? 0 : 0.35; parent.addChild(s); return s }
  // A cloud drifting; w is its length.
  @discardableResult func cloudAt(_ x: CGFloat, _ y: CGFloat, _ w: CGFloat, _ v: Int, to parent: SKNode, tint: String = "ffffff", a: CGFloat = 1) -> SKSpriteNode {
    let s = SKSpriteNode(texture: cloudTex(v % 4)); s.size = CGSize(width: w, height: w * 100 / 260); s.position = CGPoint(x: x, y: y); s.color = hex(tint); s.colorBlendFactor = tint == "ffffff" ? 0 : 0.75; s.alpha = a; parent.addChild(s); return s }
  // Fill w by h with a sky, colours from the horizon up.
  @discardableResult func skyFill(_ w: CGFloat, _ h: CGFloat, _ cols: [String]) -> SKSpriteNode { let s = SKSpriteNode(texture: skyTex(cols)); s.anchorPoint = .zero; s.size = CGSize(width: w, height: h); pen.addChild(s); return s }
  // What the three bars on a person mean.
  func barLegend(_ x: CGFloat, _ y: CGFloat) { var lx = x
    for (name, col) in [("health", "c96a5a"), ("food", "d0a850"), ("rest", "6a94c8")] { box(lx, y - 1.5, 10, 3, fill: hex(col), r: 1.5); text(name, lx + 14, y, 9.5, DIM, align: .left, font: FONTR); lx += 58 } }
}
