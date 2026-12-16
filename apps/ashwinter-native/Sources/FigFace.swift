import UIKit

// The face of a live figure, painted flat and wrapped round the head: skin that is never one colour, the planes of the face, eyes with
// lids and lashes, brows made of hairs, lips, beard, scars, freckles, grime. The front of the head is a quarter of the way across.
// closed: the same face with the eyes shut, for a blink and for the dead.
func figRGBA(_ r: CGFloat, _ g: CGFloat, _ b: CGFloat, _ a: CGFloat) -> CGColor { return UIColor(red: r / 255, green: g / 255, blue: b / 255, alpha: a).cgColor }

func figFaceImage(_ L: FigLook, closed: Bool, wink: Bool = false) -> UIImage {   // wink: the one eye shut, the other open
  let fmt = UIGraphicsImageRendererFormat(); fmt.scale = 1; fmt.opaque = true
  return UIGraphicsImageRenderer(size: CGSize(width: 512, height: 256), format: fmt).image { ctx in let g = ctx.cgContext, cx: CGFloat = 128
    var sd: UInt32 = 0; for u in ("#" + L.skin + "#" + L.hairColor + L.hair + "#" + L.top).unicodeScalars { sd = sd &* 31 &+ u.value }
    let dice = FigDice(sd); func R() -> CGFloat { return CGFloat(dice.r()) }
    let age = CGFloat(L.age), grime = CGFloat(L.grime), tired = CGFloat(L.tired), skin = hex(L.skin).cgColor, hairC = hex(L.hairColor).cgColor
    let space = CGColorSpaceCreateDeviceRGB()
    func shade(_ x: CGFloat, _ y: CGFloat, _ rx: CGFloat, _ ry: CGFloat, _ col: CGColor) {
      guard let end = col.copy(alpha: 0), let gr = CGGradient(colorsSpace: space, colors: [col, end] as CFArray, locations: [0, 1]) else { return }
      g.saveGState(); g.translateBy(x: x, y: y); g.scaleBy(x: 1, y: ry / rx); g.translateBy(x: -x, y: -y)
      g.drawRadialGradient(gr, startCenter: CGPoint(x: x, y: y), startRadius: 0, endCenter: CGPoint(x: x, y: y), endRadius: rx, options: []); g.restoreGState() }
    func line(_ x0: CGFloat, _ y0: CGFloat, _ x1: CGFloat, _ y1: CGFloat) { g.beginPath(); g.move(to: CGPoint(x: x0, y: y0)); g.addLine(to: CGPoint(x: x1, y: y1)); g.strokePath() }
    func curve(_ x0: CGFloat, _ y0: CGFloat, _ qx: CGFloat, _ qy: CGFloat, _ x1: CGFloat, _ y1: CGFloat) { g.beginPath(); g.move(to: CGPoint(x: x0, y: y0)); g.addQuadCurve(to: CGPoint(x: x1, y: y1), control: CGPoint(x: qx, y: qy)); g.strokePath() }
    func oval(_ x: CGFloat, _ y: CGFloat, _ rx: CGFloat, _ ry: CGFloat) { g.fillEllipse(in: CGRect(x: x - rx, y: y - ry, width: rx * 2, height: ry * 2)) }
    g.setFillColor(skin); g.fill(CGRect(x: 0, y: 0, width: 512, height: 256))
    // skin is never one colour: mottling
    for _ in 0..<90 { let x = R() * 512, y = R() * 256, r = 6 + R() * 16; shade(x, y, r, r, R() < 0.5 ? figRGBA(190, 80, 60, 0.045) : figRGBA(255, 240, 220, 0.04)) }
    g.translateBy(x: 0, y: 17); g.translateBy(x: cx, y: 138); g.scaleBy(x: 1.2, y: 1.16); g.translateBy(x: -cx, y: -138)   // the features take up as much of the head as a real face does
    let ex = 26 * CGFloat(L.eyeSpacing), ey: CGFloat = 117, ew = 12.2 * CGFloat(L.eyeSize), eh = 6.0 * CGFloat(L.eyeSize)
    // the planes of the face: lit forehead, cheekbones and bridge; shadow at the temples, the sockets, under nose, lip and jaw
    shade(cx, 84, 46, 22, figRGBA(255, 240, 225, 0.12)); shade(cx - 34, 138, 20, 11, figRGBA(255, 235, 220, 0.12)); shade(cx + 34, 138, 20, 11, figRGBA(255, 235, 220, 0.12)); shade(cx, 122, 5, 16, figRGBA(255, 240, 225, 0.12))
    shade(cx - 70, 120, 30, 70, figRGBA(40, 15, 5, 0.16)); shade(cx + 70, 120, 30, 70, figRGBA(40, 15, 5, 0.16)); shade(cx, 208, 62, 26, figRGBA(40, 15, 5, 0.18))
    let hol = 0.03 + 0.15 * (1 - CGFloat(L.cheek)); shade(cx - 44, 166, 22, 26, figRGBA(60, 25, 15, hol)); shade(cx + 44, 166, 22, 26, figRGBA(60, 25, 15, hol))   // shadow in under the cheekbones, deeper on a lean face
    let blush = 0.03 + 0.1 * CGFloat(L.cheek) * CGFloat(L.cheek); shade(cx - 36, 150, 18, 11, figRGBA(205, 85, 75, blush)); shade(cx + 36, 150, 18, 11, figRGBA(205, 85, 75, blush))   // colour in full cheeks
    shade(cx - ex, ey - 4, ew + 10, eh + 12, figRGBA(50, 20, 10, 0.26)); shade(cx + ex, ey - 4, ew + 10, eh + 12, figRGBA(50, 20, 10, 0.26))
    shade(cx - ex + 2, ey + 9, ew + 2, 4.6, figRGBA(80, 35, 55, 0.1 + 0.2 * tired)); shade(cx + ex - 2, ey + 9, ew + 2, 4.6, figRGBA(80, 35, 55, 0.1 + 0.2 * tired))   // the nights show under the eyes
    shade(cx - 9, 128, 7, 24, figRGBA(50, 20, 10, 0.07)); shade(cx + 9, 128, 7, 24, figRGBA(50, 20, 10, 0.07)); shade(cx, 160, 11, 4, figRGBA(50, 20, 10, 0.1)); shade(cx, 164, 3.4, 5, figRGBA(50, 20, 10, 0.12))
    g.setLineCap(.round)
    if age > 0.15 { g.setStrokeColor(figRGBA(70, 30, 18, 0.1 + 0.22 * age)); g.setLineWidth(1.1)
      for sx in [CGFloat(-1), 1] { curve(cx + sx * 8.5, 151, cx + sx * 17, 160, cx + sx * 17.5, 174) }   // the fold from nose to mouth
      g.setStrokeColor(figRGBA(70, 30, 18, 0.05 + 0.16 * age)); g.setLineWidth(0.9)
      for k in 0..<3 { let kk = CGFloat(k); curve(cx - 26 + kk * 3, 82 + kk * 6.5, cx, 79 + kk * 6.5 + R() * 2, cx + 26 - kk * 3, 82 + kk * 6.5) }
      for sx in [CGFloat(-1), 1] { for k in 0..<3 { let kk = CGFloat(k); line(cx + sx * (ex + ew + 1), ey + 1 + kk * 0.6, cx + sx * (ex + ew + 6), ey - 2 + kk * 3.2) } }
      line(cx - 2.2, 96, cx - 2.6, 104); line(cx + 2.2, 96, cx + 2.6, 104) }   // and the two between the brows
    if L.beard == "stubble" || L.beard == "full" { let full = L.beard == "full"
      g.setAlpha(full ? 0.8 : 0.22); g.setFillColor(hairC); oval(cx, 182, 50, 42); g.setAlpha(1); g.setFillColor(skin); oval(cx, 168, 15, 6.5)
      g.setStrokeColor(hairC); g.setLineWidth(0.6); g.setAlpha(full ? 0.7 : 0.55)
      for _ in 0..<(full ? 500 : 400) { let a = R() * 6.2832, rr = sqrt(R()), x = cx + cos(a) * rr * 52, y = 184 + sin(a) * rr * 44; let dx = (R() - 0.5) * 1.2, dy = 1.2 + R() * (full ? 3 : 1)
        if hypot((x - cx) / 15, (y - 168) / 6.5) < 1 || y < 148 { continue }; line(x, y, x + dx, y + dy) }
      g.setAlpha(1) }
    for sx in [CGFloat(-1), 1] { let x = cx + sx * ex
      g.saveGState(); g.translateBy(x: x, y: ey); g.rotate(by: -sx * CGFloat(L.eyeTilt)); g.translateBy(x: -x, y: -ey)
      func almond() { g.beginPath(); g.move(to: CGPoint(x: x - ew, y: ey + 0.9)); g.addQuadCurve(to: CGPoint(x: x + ew, y: ey + 0.9), control: CGPoint(x: x - sx * 1.5, y: ey - eh * 1.75)); g.addQuadCurve(to: CGPoint(x: x - ew, y: ey + 0.9), control: CGPoint(x: x, y: ey + eh * 1.3)); g.closePath() }
      if closed || (wink && sx > 0) { g.setStrokeColor(figRGBA(30, 16, 10, 0.8)); g.setLineWidth(1.8); curve(x - ew, ey + 0.6, x, ey + eh * 1.1, x + ew, ey + 0.6); g.setLineWidth(0.7)
        for k in 0..<9 { let t = CGFloat(k) / 8, lx = x - ew + ew * 2 * t, ly = ey + 0.6 + sin(t * .pi) * eh * 0.55; line(lx, ly, lx + (t - 0.5) * 2, ly + 2) } }
      else { almond(); g.setFillColor(hex("e9e3dc").cgColor); g.fillPath()
        g.saveGState(); almond(); g.clip()
        shade(x - ew, ey, ew * 0.5, eh * 2, figRGBA(120, 70, 70, 0.4)); shade(x + ew, ey, ew * 0.5, eh * 2, figRGBA(120, 70, 70, 0.4))   // the white is not white at the corners
        let ir = eh * 1.06, iy = ey - 0.5
        g.setFillColor(hex(L.eyeColor).cgColor); oval(x, iy, ir, ir)
        g.setStrokeColor(figRGBA(255, 255, 255, 0.2)); g.setLineWidth(0.35); for k in 0..<14 { let a = CGFloat(k) / 14 * 6.2832 + R(); line(x + cos(a) * ir * 0.45, iy + sin(a) * ir * 0.45, x + cos(a) * ir * 0.9, iy + sin(a) * ir * 0.9) }   // the fibres of the iris
        if let rim = CGGradient(colorsSpace: space, colors: [figRGBA(0, 0, 0, 0), figRGBA(0, 0, 0, 0), figRGBA(0, 0, 0, 0.25), figRGBA(8, 6, 6, 0.95)] as CFArray, locations: [0, 0.55, 0.86, 1]) {
          g.saveGState(); g.addEllipse(in: CGRect(x: x - ir, y: iy - ir, width: ir * 2, height: ir * 2)); g.clip(); g.drawRadialGradient(rim, startCenter: CGPoint(x: x, y: iy), startRadius: ir * 0.25, endCenter: CGPoint(x: x, y: iy), endRadius: ir, options: [.drawsBeforeStartLocation]); g.restoreGState() }
        g.setFillColor(hex("060505").cgColor); oval(x, iy, ir * 0.42, ir * 0.42)
        g.setFillColor(figRGBA(30, 14, 8, 0.36)); g.fill(CGRect(x: x - ew, y: ey - eh * 2, width: ew * 2, height: eh * 1.3))   // the lid's shadow on the eye
        g.setFillColor(figRGBA(255, 255, 255, 0.9)); oval(x + 1.9, ey - 1.9, 1.05, 1.05); g.setFillColor(figRGBA(255, 255, 255, 0.35)); oval(x - 1.6, ey + 1.2, 0.6, 0.6); g.restoreGState()
        g.setFillColor(figRGBA(200, 110, 110, 0.75)); oval(x - sx * (ew - 1.3), ey + 0.9, 1.15, 1.15)   // the corner by the nose
        g.setStrokeColor(figRGBA(210, 140, 130, 0.5)); g.setLineWidth(0.8); curve(x - ew + 1, ey + 1.4, x, ey + eh * 1.42, x + ew - 1, ey + 1.4)   // the wet edge of the lower lid
        g.setStrokeColor(figRGBA(20, 10, 8, 0.92)); g.setLineWidth(1.9); curve(x - ew, ey + 0.9, x - sx * 1.5, ey - eh * 1.75, x + ew, ey + 0.9)   // lash line
        g.setLineWidth(0.7); for k in 0..<8 { let t = (CGFloat(k) + 0.5) / 8, u = sx > 0 ? t : 1 - t, lx = x - ew + ew * 2 * t, ly = ey + 0.9 - sin(t * .pi) * eh * 1.3, ln = 0.6 + u * 1.2; line(lx, ly, lx + sx * u * 1.4, ly - ln) } }   // lashes, longer at the outer corner
      g.setStrokeColor(figRGBA(60, 25, 15, 0.36)); g.setLineWidth(1.1); curve(x - ew * 0.95, ey - eh * 1.45, x, ey - eh * 2.6, x + ew * 0.95, ey - eh * 1.4)   // crease of the lid
      // a brow is hairs, not a line: laid along the arch, thick by the nose and thinning out
      let bt = CGFloat(L.browTilt) * 3.5, bx0 = x - sx * (ew + 3), by0 = ey - 13 + bt, bx1 = x + sx * (ew + 5), by1 = ey - 12.5 - bt, mxp = x, myp = ey - 18.5 - CGFloat(L.brow)
      for _ in 0..<70 { let t = R(), it = 1 - t; let px: CGFloat = it * it * bx0 + 2 * it * t * mxp + t * t * bx1; let py: CGFloat = it * it * by0 + 2 * it * t * myp + t * t * by1; let th: CGFloat = (1.9 - 1.3 * t) * CGFloat(L.brow)
        let oy: CGFloat = (R() - 0.5) * 2 * th, ln: CGFloat = 2.4 + R() * 2.2, al: CGFloat = 0.45 + R() * 0.5, lw: CGFloat = 0.55 + R() * 0.5
        g.setStrokeColor(hairC.copy(alpha: al) ?? hairC); g.setLineWidth(lw); line(px, py + oy, px + sx * ln, py + oy - ln * (0.5 - t * 0.75)) }
      g.restoreGState() }
    // nostrils
    let nwT = CGFloat(L.noseWidth) * (0.8 + 0.2 * CGFloat(L.noseSize)), nyT = 152.5 + (CGFloat(L.noseLength) - 1) * 12
    g.setFillColor(figRGBA(40, 12, 8, 0.42)); oval(cx - 4.4 * nwT, nyT + 1.5, 2.1 * nwT, 1.2); oval(cx + 4.4 * nwT, nyT + 1.5, 2.1 * nwT, 1.2)
    let lf = CGFloat(L.lips), my: CGFloat = 171, mw = 15.5 * CGFloat(L.mouthWidth), sm = CGFloat(L.mouth) * 6, yE = my - sm * 0.5, yM = my + sm * 0.5, lip = hex(L.lipColor).cgColor
    func upper() { g.beginPath(); g.move(to: CGPoint(x: cx - mw, y: yE)); g.addQuadCurve(to: CGPoint(x: cx - 2.5, y: yM - 3.8 * lf), control: CGPoint(x: cx - 6, y: yM - 5.4 * lf)); g.addLine(to: CGPoint(x: cx, y: yM - 2.7 * lf)); g.addLine(to: CGPoint(x: cx + 2.5, y: yM - 3.8 * lf))
      g.addQuadCurve(to: CGPoint(x: cx + mw, y: yE), control: CGPoint(x: cx + 6, y: yM - 5.4 * lf)); g.addQuadCurve(to: CGPoint(x: cx - mw, y: yE), control: CGPoint(x: cx, y: yM + 1)); g.closePath() }
    g.setFillColor(lip); upper(); g.fillPath(); g.setFillColor(figRGBA(30, 8, 6, 0.28)); upper(); g.fillPath()
    g.setFillColor(lip); g.beginPath(); g.move(to: CGPoint(x: cx - mw, y: yE)); g.addQuadCurve(to: CGPoint(x: cx + mw, y: yE), control: CGPoint(x: cx, y: yM + 1)); g.addQuadCurve(to: CGPoint(x: cx - mw, y: yE), control: CGPoint(x: cx, y: yM + 9.8 * lf)); g.closePath(); g.fillPath()
    shade(cx, yM + 3.6, 8, 2.2, figRGBA(255, 235, 230, 0.3))   // lower lip, with a little light on it
    g.setStrokeColor(figRGBA(35, 10, 8, 0.8)); g.setLineWidth(1.3); curve(cx - mw, yE, cx, yM + 1, cx + mw, yE)
    shade(cx - mw - 0.5, yE, 2.6, 2.6, figRGBA(40, 12, 8, 0.35)); shade(cx + mw + 0.5, yE, 2.6, 2.6, figRGBA(40, 12, 8, 0.35)); shade(cx, yM + 13, 14, 4.5, figRGBA(50, 20, 10, 0.2))
    if L.beard == "mustache" || L.beard == "full" || L.beard == "goatee" { g.setStrokeColor(hairC); g.setLineWidth(5.5); curve(cx - 17, 165, cx, 157.5, cx + 17, 165); g.setLineWidth(0.6)
      for _ in 0..<120 { let t = R(), px = cx - 18 + 36 * t, py = 165 - sin(t * .pi) * 6.6 + (R() - 0.5) * 5; line(px, py, px + (t - 0.5) * 2.4, py + 2.6) } }
    if L.scar > 0 { var q = (L.scar * 9301 + 49297) % 233280; func Rs() -> CGFloat { q = (q * 9301 + 49297) % 233280; return CGFloat(q) / 233280 }
      let side: CGFloat = Rs() < 0.5 ? -1 : 1, sx0 = cx + side * (18 + Rs() * 26), sy0 = 96 + Rs() * 80, ln = 14 + Rs() * 22, an = (Rs() - 0.5) * 1.6 + 1.57, bend = 3 * (Rs() - 0.5)
      g.saveGState(); g.translateBy(x: sx0, y: sy0); g.rotate(by: an); g.setStrokeColor(figRGBA(120, 50, 45, 0.55)); g.setLineWidth(2.6); curve(-ln / 2, 0, 0, bend, ln / 2, 0)
      g.setStrokeColor(figRGBA(245, 215, 205, 0.55)); g.setLineWidth(1); curve(-ln / 2, 0, 0, bend, ln / 2, 0)
      g.setStrokeColor(figRGBA(120, 50, 45, 0.4)); g.setLineWidth(0.8); for k in -2...2 { line(CGFloat(k) * ln / 6, -2.6, CGFloat(k) * ln / 6, 2.6) }; g.restoreGState() }
    if L.beard == "goatee" { g.setAlpha(0.82); g.setFillColor(hairC); oval(cx, 196, 17, 20); g.setAlpha(1); g.setFillColor(skin); oval(cx, 172, 11, 5) }
    if L.freckles { g.setFillColor(figRGBA(120, 60, 30, 0.4)); for _ in 0..<60 { let a = R() * 6.2832, r = sqrt(R()) * 30, fr = 0.5 + R() * 0.7; oval(cx + cos(a) * r * 1.3, 143 + sin(a) * r * 0.42, fr, fr) } }
    if grime > 0 { for _ in 0..<7 { let gx = cx + (R() - 0.5) * 110, gy = 70 + R() * 130, grx = 8 + R() * 16, gry = 5 + R() * 12, ga = grime * (0.08 + R() * 0.16); shade(gx, gy, grx, gry, figRGBA(40, 30, 22, ga)) }
      g.setStrokeColor(figRGBA(40, 30, 22, grime * 0.22)); g.setLineWidth(2.2); for _ in 0..<2 { let x0 = cx + (R() - 0.5) * 70, y0 = 90 + R() * 80, x1 = x0 + 8 + R() * 10, y1 = y0 + (R() - 0.5) * 6; line(x0, y0, x1, y1) } }   // weeks without a wash
  } }


// A steady number from a string (the same on every run), to seed the hair.
func figSeed(_ t: String) -> UInt32 { var sd: UInt32 = 7; for u in t.unicodeScalars { sd = sd &* 31 &+ u.value }; return sd | 1 }

// Hair is strands, not paint: streaks running from the crown down, lighter and darker than the colour, so the light catches it in lines.
func figHairImage(_ col: String, _ seed: UInt32) -> UIImage {
  let fmt = UIGraphicsImageRendererFormat(); fmt.scale = 1; fmt.opaque = true
  return UIGraphicsImageRenderer(size: CGSize(width: 128, height: 256), format: fmt).image { ctx in let g = ctx.cgContext, d = FigDice(seed)
    g.setFillColor(hex(col).cgColor); g.fill(CGRect(x: 0, y: 0, width: 128, height: 256)); g.setLineCap(.round)
    for k in 0..<170 { let x = CGFloat(d.r()) * 128, y0 = CGFloat(d.r()) * 80 - 30, y1 = y0 + 120 + CGFloat(d.r()) * 160, bend = (CGFloat(d.r()) - 0.5) * 10
      let light = k % 3 == 0; g.setStrokeColor(light ? UIColor(white: 1, alpha: 0.12 + CGFloat(d.r()) * 0.12).cgColor : UIColor(white: 0, alpha: 0.16 + CGFloat(d.r()) * 0.16).cgColor)
      g.setLineWidth(0.7 + CGFloat(d.r()) * 1.1); g.beginPath(); g.move(to: CGPoint(x: x, y: y0)); g.addQuadCurve(to: CGPoint(x: x + bend * 0.4, y: y1), control: CGPoint(x: x + bend, y: (y0 + y1) / 2)); g.strokePath() } } }
