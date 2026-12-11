import UIKit

// Cloth that has been lived in: faded unevenly, a weave, grime, old stains, a patch stitched on by hand, tears with what is under
// them showing through, hems gone to threads. wear 0 is new, 1 is rags. The same seed always gives the same cloth.
func figClothImage(_ color: String, _ seed: Int, _ wear: Float, _ under: String) -> UIImage {
  let fmt = UIGraphicsImageRendererFormat(); fmt.scale = 1; fmt.opaque = true; let S: CGFloat = 256, w = CGFloat(fclamp(wear, 0, 1))
  return UIGraphicsImageRenderer(size: CGSize(width: S, height: S), format: fmt).image { ctx in let g = ctx.cgContext, space = CGColorSpaceCreateDeviceRGB()
    let dice = FigDice(UInt32(truncatingIfNeeded: seed == 0 ? 1 : seed)); func R() -> CGFloat { return CGFloat(dice.r()) }
    func blot(_ x: CGFloat, _ y: CGFloat, _ rx: CGFloat, _ ry: CGFloat, _ col: CGColor) { guard let end = col.copy(alpha: 0), let gr = CGGradient(colorsSpace: space, colors: [col, end] as CFArray, locations: [0, 1]) else { return }
      for ox in [-S, 0, S] { g.saveGState(); g.translateBy(x: x + ox, y: y); g.scaleBy(x: 1, y: ry / rx); g.translateBy(x: -x - ox, y: -y)
        g.drawRadialGradient(gr, startCenter: CGPoint(x: x + ox, y: y), startRadius: 0, endCenter: CGPoint(x: x + ox, y: y), endRadius: rx, options: []); g.restoreGState() } }
    g.setFillColor(hex(color).cgColor); g.fill(CGRect(x: 0, y: 0, width: S, height: S))
    for _ in 0..<26 { let x = R() * S, y = R() * S, rx = 20 + R() * 46, ry = 14 + R() * 40; blot(x, y, rx, ry, R() < 0.5 ? figRGBA(255, 250, 235, 0.03 + 0.07 * w) : figRGBA(0, 0, 0, 0.04 + 0.08 * w)) }   // sun and washing have not faded it evenly
    g.setAlpha(0.025 + 0.02 * w); g.setFillColor(UIColor.black.cgColor); var yy: CGFloat = 0; while yy < S { g.fill(CGRect(x: 0, y: yy, width: S, height: 1)); yy += 3 }
    g.setFillColor(UIColor.white.cgColor); var xx: CGFloat = 0; while xx < S { g.fill(CGRect(x: xx, y: 0, width: 1, height: S)); xx += 3 }; g.setAlpha(1)   // the weave
    for _ in 0..<Int(8 + 22 * w) { let x = R() * S, y = R() * S, rx = 6 + R() * 26, ry = 5 + R() * 20, cr = 46 + floor(R() * 20), cg = 36 + floor(R() * 14), cb = 24 + floor(R() * 10), ca = 0.08 + 0.22 * w * R(); blot(x, y, rx, ry, figRGBA(cr, cg, cb, ca)) }   // grime
    for _ in 0..<Int(2 + 5 * w) { let x = R() * S, y = R() * S, r = 12 + R() * 24, kind = R()   // stains: old blood, oil, mud
      let col: (CGFloat, CGFloat, CGFloat) = kind < 0.25 ? (70, 14, 10) : (kind < 0.6 ? (24, 20, 16) : (58, 44, 22)); g.setFillColor(figRGBA(col.0, col.1, col.2, 0.2 + 0.3 * w))
      var pts: [(CGFloat, CGFloat)] = []; for k in 0...14 { let a = CGFloat(k) / 14 * 6.2832; let wob: CGFloat = abs(sin(a * 3 + x) * cos(a * 2 + y)); let rr: CGFloat = r * (0.6 + 0.5 * wob + R() * 0.15); pts.append((cos(a) * rr, sin(a) * rr * 0.8)) }
      for ox in [-S, 0, S] { g.beginPath(); for (k, p) in pts.enumerated() { let q = CGPoint(x: x + ox + p.0, y: y + p.1); if k == 0 { g.move(to: q) } else { g.addLine(to: q) } }; g.closePath(); g.fillPath() }
      blot(x, y, r * 1.5, r * 1.2, figRGBA(col.0, col.1, col.2, 0.12 + 0.16 * w)) }
    let patches = Int((w * 1.3 * R() + w * 0.4).rounded())
    for _ in 0..<patches { let x = 20 + R() * (S - 70), y = 20 + R() * (S - 70), pw = 22 + R() * 26, ph = 18 + R() * 24, rot = (R() - 0.5) * 0.5   // a patch, stitched on by hand
      g.saveGState(); g.translateBy(x: x + pw / 2, y: y + ph / 2); g.rotate(by: rot)
      g.setFillColor(hex(["5a5248", "6a5a44", "4a505a", "6a4a40", "55604a"][min(4, Int(R() * 5))]).cgColor); g.fill(CGRect(x: -pw / 2, y: -ph / 2, width: pw, height: ph)); g.setFillColor(figRGBA(0, 0, 0, 0.14)); g.fill(CGRect(x: -pw / 2, y: -ph / 2, width: pw, height: ph * 0.5))
      g.setStrokeColor(figRGBA(225, 215, 190, 0.75)); g.setLineWidth(1.2); g.setLineDash(phase: 0, lengths: [3, 3]); g.stroke(CGRect(x: -pw / 2 + 2, y: -ph / 2 + 2, width: pw - 4, height: ph - 4)); g.setLineDash(phase: 0, lengths: []); g.restoreGState() }
    let tears = Int((w * 4.5 * R() + w * 2).rounded())
    for _ in 0..<tears { let x = 16 + R() * (S - 32), y = 16 + R() * (S - 32), ln = 12 + R() * 34 * w, ang = R() * 3.14, wd = 4 + R() * 10 * w   // a tear: ragged, dark at the edge, with what is under it showing through
      g.saveGState(); g.translateBy(x: x, y: y); g.rotate(by: ang)
      let path = CGMutablePath(); path.move(to: CGPoint(x: -ln, y: 0))
      for k in 1...8 { let t = CGFloat(k) / 8; path.addLine(to: CGPoint(x: -ln + ln * 2 * t, y: -wd * sin(t * .pi) * (0.6 + R() * 0.7))) }
      for k in stride(from: 7, through: 0, by: -1) { let t = CGFloat(k) / 8; path.addLine(to: CGPoint(x: -ln + ln * 2 * t, y: wd * sin(t * .pi) * (0.6 + R() * 0.7))) }
      path.closeSubpath()
      g.addPath(path); g.setFillColor(hex(under).cgColor); g.fillPath(); g.addPath(path); g.setFillColor(figRGBA(0, 0, 0, 0.16)); g.fillPath(); g.addPath(path); g.setStrokeColor(figRGBA(12, 10, 8, 0.85)); g.setLineWidth(1.4); g.strokePath()
      g.setStrokeColor(figRGBA(230, 222, 200, 0.5)); g.setLineWidth(0.7)
      for _ in 0..<9 { let tx = -ln + R() * ln * 2, sg: CGFloat = R() < 0.5 ? -1 : 1, ex = tx + (R() - 0.5) * 5, ey = sg * (wd + 2 + R() * 5); g.beginPath(); g.move(to: CGPoint(x: tx, y: sg * wd * 0.6)); g.addLine(to: CGPoint(x: ex, y: ey)); g.strokePath() }
      g.restoreGState() }
    g.setFillColor(figRGBA(14, 11, 9, 0.6))
    for y0 in [CGFloat(0), S] { var x: CGFloat = 0; while x < S { let d = (2 + R() * 9) * (0.3 + w); g.beginPath(); g.move(to: CGPoint(x: x, y: y0)); g.addLine(to: CGPoint(x: x + 2.5, y: y0 + (y0 > 0 ? -d : d))); g.addLine(to: CGPoint(x: x + 5, y: y0)); g.closePath(); g.fillPath(); x += 5 } }   // hems gone to threads
  } }

// Skin that has not seen soap either: the same colour with dirt worked in.
func figSkinImage(_ skin: String, _ seed: Int, _ wear: Float) -> UIImage {
  let fmt = UIGraphicsImageRendererFormat(); fmt.scale = 1; fmt.opaque = true; let w = CGFloat(wear)
  return UIGraphicsImageRenderer(size: CGSize(width: 128, height: 128), format: fmt).image { ctx in let g = ctx.cgContext, space = CGColorSpaceCreateDeviceRGB()
    let dice = FigDice(UInt32(truncatingIfNeeded: max(1, seed) * 131)); func R() -> CGFloat { return CGFloat(dice.r()) }
    g.setFillColor(hex(skin).cgColor); g.fill(CGRect(x: 0, y: 0, width: 128, height: 128))
    for _ in 0..<Int(22 * w + 4) { let x = R() * 128, y = R() * 128, r = 6 + R() * 20, col = figRGBA(48, 36, 26, 0.12 + 0.3 * w * R())
      guard let end = col.copy(alpha: 0), let gr = CGGradient(colorsSpace: space, colors: [col, end] as CFArray, locations: [0, 1]) else { continue }
      g.drawRadialGradient(gr, startCenter: CGPoint(x: x, y: y), startRadius: 0, endCenter: CGPoint(x: x, y: y), endRadius: r, options: []) } } }
