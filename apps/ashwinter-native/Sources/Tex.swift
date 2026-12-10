import SpriteKit
import UIKit

// Surfaces painted once into pictures and kept: plaster, wallpaper, tile, brick, block, boards, each with uneven paint, damp stains,
// cracks and the dark that gathers under a ceiling and in the corners. A wall is laid as strips of these, never wider than 420 points.
var TEXCACHE: [String: SKTexture] = [:]

struct Dice { var s: UInt64
  init(_ seed: Int) { s = UInt64(truncatingIfNeeded: seed &* 2654435761 &+ 40503) | 1 }
  mutating func f() -> CGFloat { s ^= s << 13; s ^= s >> 7; s ^= s << 17; return CGFloat(s % 100000) / 100000 }
  mutating func r(_ a: CGFloat, _ b: CGFloat) -> CGFloat { return a + (b - a) * f() } }

func tone(_ h: String, _ k: CGFloat, _ a: CGFloat = 1) -> CGColor { var r: CGFloat = 0, g: CGFloat = 0, b: CGFloat = 0, al: CGFloat = 0; hex(h).getRed(&r, green: &g, blue: &b, alpha: &al)
  return UIColor(red: min(1, r * k), green: min(1, g * k), blue: min(1, b * k), alpha: a).cgColor }

func linGrad(_ c: CGContext, _ from: CGPoint, _ to: CGPoint, _ col: CGColor, _ a0: CGFloat) {
  let cols = [col.copy(alpha: a0) ?? col, col.copy(alpha: 0) ?? col] as CFArray
  if let g = CGGradient(colorsSpace: CGColorSpaceCreateDeviceRGB(), colors: cols, locations: [0, 1]) { c.drawLinearGradient(g, start: from, end: to, options: []) } }

// kind: plaster, stripes, damask, tile, brick, block, boards, concrete. edges: 1 dark left end, 2 dark right end, 3 both.
func surfaceTex(_ kind: String, _ base: String, _ w: CGFloat, _ h: CGFloat, _ seed: Int, edges: Int = 0, ao: CGFloat = 1) -> SKTexture {
  let key = "\(kind)|\(base)|\(Int(w))|\(Int(h))|\(seed)|\(edges)|\(ao)"
  if let t = TEXCACHE[key] { return t }
  if TEXCACHE.count > 70 { TEXCACHE.removeAll() }   // a few places' worth; the ones on screen are held by their nodes
  let fmt = UIGraphicsImageRendererFormat(); fmt.scale = 2; fmt.opaque = true
  let img = UIGraphicsImageRenderer(size: CGSize(width: max(2, w), height: max(2, h)), format: fmt).image { ctx in
    let c = ctx.cgContext; var d = Dice(seed &+ Int(w) &* 7)
    c.setFillColor(hex(base).cgColor); c.fill(CGRect(x: 0, y: 0, width: w, height: h))
    for _ in 0..<Int(w * h / 700) { let r = d.r(10, 34); c.setFillColor(tone(base, d.r(0.86, 1.14), 0.22)); c.fillEllipse(in: CGRect(x: d.r(-20, w), y: d.r(-20, h), width: r * 2.2, height: r * 1.3)) }   // uneven paint
    switch kind {
    case "stripes":
      var x: CGFloat = 0; var k = 0
      while x < w { let bw: CGFloat = 9; if k % 2 == 0 { c.setFillColor(tone(base, 1.16, 0.55)); c.fill(CGRect(x: x, y: 0, width: bw, height: h)) }
        c.setFillColor(tone(base, 0.72, 0.5)); c.fill(CGRect(x: x + bw - 0.6, y: 0, width: 0.6, height: h)); x += bw; k += 1 }
    case "damask":
      var row = 0; var y: CGFloat = 4
      while y < h { var x: CGFloat = row % 2 == 0 ? 4 : 12
        while x < w { c.setFillColor(tone(base, 1.4, 0.62)); let p = CGMutablePath(); p.move(to: CGPoint(x: x, y: y - 3.5)); p.addLine(to: CGPoint(x: x + 2.6, y: y)); p.addLine(to: CGPoint(x: x, y: y + 3.5)); p.addLine(to: CGPoint(x: x - 2.6, y: y)); p.closeSubpath(); c.addPath(p); c.fillPath()
          c.setFillColor(tone(base, 0.75, 0.5)); c.fillEllipse(in: CGRect(x: x - 0.8, y: y - 0.8, width: 1.6, height: 1.6)); x += 16 }
        y += 10; row += 1 }
    case "tile":
      let s: CGFloat = 10; var y: CGFloat = 0
      while y < h { var x: CGFloat = 0
        while x < w { c.setFillColor(tone(base, d.r(0.9, 1.12))); c.fill(CGRect(x: x + 0.7, y: y + 0.7, width: s - 1.4, height: s - 1.4))
          c.setFillColor(UIColor(white: 1, alpha: 0.13).cgColor); c.fill(CGRect(x: x + 1, y: y + 1, width: s - 2, height: 1.2))
          if d.f() < 0.05 { c.setStrokeColor(tone(base, 0.4, 0.8)); c.setLineWidth(0.5); c.move(to: CGPoint(x: x + 1, y: y + d.r(1, s))); c.addLine(to: CGPoint(x: x + s - 1, y: y + d.r(1, s))); c.strokePath() }
          x += s }
        y += s }
      c.setFillColor(tone(base, 0.55, 0.9)); var gx: CGFloat = 0; while gx < w { c.fill(CGRect(x: gx, y: 0, width: 0.7, height: h)); gx += s }
      var gy: CGFloat = 0; while gy < h { c.fill(CGRect(x: 0, y: gy, width: w, height: 0.7)); gy += s }
    case "brick", "block":
      let bh: CGFloat = kind == "brick" ? 7 : 14, bw: CGFloat = kind == "brick" ? 20 : 34; var y: CGFloat = 0; var row = 0
      c.setFillColor(tone(base, 0.55)); c.fill(CGRect(x: 0, y: 0, width: w, height: h))
      while y < h { var x: CGFloat = row % 2 == 0 ? 0 : -bw / 2
        while x < w { let k = kind == "brick" ? d.r(0.78, 1.2) : d.r(0.9, 1.08); c.setFillColor(tone(base, k)); c.fill(CGRect(x: x + 0.8, y: y + 0.8, width: bw - 1.6, height: bh - 1.6))
          c.setFillColor(UIColor(white: 1, alpha: 0.08).cgColor); c.fill(CGRect(x: x + 0.8, y: y + 0.8, width: bw - 1.6, height: 1))
          c.setFillColor(UIColor(white: 0, alpha: 0.18).cgColor); c.fill(CGRect(x: x + 0.8, y: y + bh - 1.8, width: bw - 1.6, height: 1))
          if kind == "block" { for _ in 0..<6 { c.setFillColor(UIColor(white: 0, alpha: 0.25).cgColor); c.fill(CGRect(x: x + d.r(2, bw - 2), y: y + d.r(2, bh - 2), width: 1, height: 1)) } }
          x += bw }
        y += bh; row += 1 }
    case "boards":
      var y: CGFloat = 0
      while y < h { let bh = d.r(6, 8); c.setFillColor(tone(base, d.r(0.85, 1.12))); c.fill(CGRect(x: 0, y: y, width: w, height: bh))
        for _ in 0..<Int(w / 18) { c.setStrokeColor(tone(base, 0.7, 0.45)); c.setLineWidth(0.5); let gx = d.r(0, w), gl = d.r(14, 50); c.move(to: CGPoint(x: gx, y: y + d.r(1, bh - 1))); c.addLine(to: CGPoint(x: gx + gl, y: y + d.r(1, bh - 1))); c.strokePath() }
        if d.f() < 0.5 { c.setFillColor(tone(base, 0.55, 0.8)); c.fillEllipse(in: CGRect(x: d.r(0, w), y: y + bh / 2 - 1, width: 3, height: 2)) }
        var jx = d.r(0, 80); while jx < w { c.setFillColor(tone(base, 0.45)); c.fill(CGRect(x: jx, y: y, width: 0.8, height: bh)); jx += d.r(60, 130) }
        c.setFillColor(tone(base, 0.4)); c.fill(CGRect(x: 0, y: y + bh - 0.8, width: w, height: 0.8)); y += bh }
    case "concrete":
      for _ in 0..<Int(w * h / 60) { c.setFillColor(tone(base, d.r(0.75, 1.2), 0.5)); c.fill(CGRect(x: d.r(0, w), y: d.r(0, h), width: d.r(0.6, 1.6), height: d.r(0.6, 1.6))) }
      var sx = d.r(30, 90); while sx < w { c.setFillColor(tone(base, 0.7, 0.6)); c.fill(CGRect(x: sx, y: 0, width: 0.8, height: h)); sx += d.r(90, 150) }
    case "grain":   // wood seen on a door or a lid: grain running up it in long wavering lines, a knot or two
      var gx: CGFloat = 0.6
      while gx < w { c.setStrokeColor(tone(base, d.r(0.62, 0.82), 0.6)); c.setLineWidth(d.r(0.35, 0.7)); c.move(to: CGPoint(x: gx, y: 0)); var yy: CGFloat = 0; var xx = gx
        while yy < h { yy += d.r(4, 9); xx += d.r(-0.5, 0.5); c.addLine(to: CGPoint(x: xx, y: min(h, yy))) }; c.strokePath(); gx += d.r(1.2, 2.6) }
      if d.f() < 0.6 { let kx = d.r(2, max(3, w - 4)), ky = d.r(3, max(4, h - 4)); c.setStrokeColor(tone(base, 0.5, 0.8)); c.setLineWidth(0.5); c.strokeEllipse(in: CGRect(x: kx - 1.5, y: ky - 2.5, width: 3, height: 5)); c.setFillColor(tone(base, 0.45)); c.fillEllipse(in: CGRect(x: kx - 0.7, y: ky - 1.2, width: 1.4, height: 2.4)) }
      c.setFillColor(UIColor(white: 1, alpha: 0.07).cgColor); c.fill(CGRect(x: 0, y: 0, width: 1, height: h))
    case "fabric", "drape", "quilt":   // cloth: a fine weave; a curtain hangs in folds; a quilt is patches stitched together
      if kind == "quilt" { let ps: CGFloat = 8; var yy: CGFloat = 0; while yy < h { var xx: CGFloat = 0; while xx < w { c.setFillColor(tone(["6a4a4a", "4a5a6a", "6a6a4a", "5a4a6a", base][Int(d.r(0, 4.99))], d.r(0.85, 1.1))); c.fill(CGRect(x: xx, y: yy, width: ps, height: ps)); c.setFillColor(UIColor(white: 1, alpha: 0.18).cgColor); c.fill(CGRect(x: xx, y: yy, width: ps, height: 0.4)); xx += ps }; yy += ps } }
      if kind == "drape" { var fx: CGFloat = 0; var k = 0; while fx < w { let fw = d.r(2.5, 4.5); linGrad(c, CGPoint(x: fx, y: 0), CGPoint(x: fx + fw, y: 0), (k % 2 == 0 ? UIColor.black : UIColor.white).cgColor, k % 2 == 0 ? 0.3 : 0.12); fx += fw; k += 1 } }
      c.setStrokeColor(tone(base, 0.7, 0.25)); c.setLineWidth(0.3); var ly: CGFloat = 0.5; while ly < h { c.move(to: CGPoint(x: 0, y: ly)); c.addLine(to: CGPoint(x: w, y: ly)); ly += 1.3 }; c.strokePath()
      c.setStrokeColor(tone(base, 1.2, 0.12)); var lx: CGFloat = 0.5; while lx < w { c.move(to: CGPoint(x: lx, y: 0)); c.addLine(to: CGPoint(x: lx, y: h)); lx += 1.3 }; c.strokePath()
      return
    default: break   // plaster: the paint alone
    }
    for _ in 0..<Int(w * h / 16) { c.setFillColor(tone(base, d.r(0.68, 1.3), 0.3)); c.fill(CGRect(x: d.r(0, w), y: d.r(0, h), width: 0.7, height: 0.7)) }   // grit
    if kind == "grain" { linGrad(c, CGPoint(x: 0, y: 0), CGPoint(x: 0, y: h * 0.3), UIColor.black.cgColor, 0.25); return }   // wood: no damp, no cracks, no corners
    // damp coming through from above: brown tide rings and a run or two down the wall
    for _ in 0..<(d.f() < 0.7 ? 1 + Int(w / 220) : 0) { let sx = d.r(10, w - 10), sw = d.r(26, 70), sh = d.r(14, h * 0.5)
      for k in 0..<3 { c.setFillColor(UIColor(red: 0.35, green: 0.26, blue: 0.14, alpha: 0.1 + 0.04 * CGFloat(k)).cgColor); let inset = CGFloat(k) * 5; c.fillEllipse(in: CGRect(x: sx - sw / 2 + inset, y: -sh / 2 + inset * 0.5, width: sw - inset * 2, height: sh - inset)) }
      for _ in 0..<2 { let rx = sx + d.r(-sw / 3, sw / 3); c.setFillColor(UIColor(red: 0.3, green: 0.22, blue: 0.12, alpha: 0.16).cgColor); c.fill(CGRect(x: rx, y: 0, width: d.r(1, 2.4), height: d.r(sh * 0.6, h * 0.8))) } }
    // fallen plaster: a patch where the wall shows through
    if kind != "brick" && kind != "block" && kind != "concrete" && kind != "boards" && d.f() < 0.6 { let px = d.r(20, w - 60), py = d.r(h * 0.15, h * 0.55), pw = d.r(18, 36), ph = d.r(10, 18)
      let p = CGMutablePath(); p.move(to: CGPoint(x: px, y: py)); for i in 1..<9 { let a = CGFloat(i) / 9 * .pi * 2; p.addLine(to: CGPoint(x: px + pw / 2 + cos(a) * pw / 2 * d.r(0.7, 1.1), y: py + ph / 2 + sin(a) * ph / 2 * d.r(0.7, 1.1))) }; p.closeSubpath()
      c.addPath(p); c.setFillColor(UIColor(red: 0.42, green: 0.3, blue: 0.24, alpha: 1).cgColor); c.fillPath()
      for ly in Swift.stride(from: py + 2, to: py + ph, by: 3) { c.setFillColor(UIColor(red: 0.3, green: 0.22, blue: 0.16, alpha: 1).cgColor); c.fill(CGRect(x: px + 3, y: ly, width: pw - 6, height: 1)) }
      c.addPath(p); c.setStrokeColor(tone(base, 1.3, 0.7)); c.setLineWidth(0.8); c.strokePath() }
    // cracks
    for _ in 0..<(1 + Int(w / 260)) { var x = d.r(0, w), y = d.r(0, h * 0.3); c.setStrokeColor(UIColor(white: 0, alpha: 0.45).cgColor); c.setLineWidth(0.6); c.move(to: CGPoint(x: x, y: y))
      for _ in 0..<Int(d.r(4, 9)) { x += d.r(-5, 5); y += d.r(3, 7); c.addLine(to: CGPoint(x: x, y: y)) }; c.strokePath() }
    // the dark under the ceiling, along the floor, and at the ends
    let blk = UIColor.black.cgColor
    linGrad(c, CGPoint(x: 0, y: 0), CGPoint(x: 0, y: h * 0.42), blk, 0.62 * ao)
    linGrad(c, CGPoint(x: 0, y: h), CGPoint(x: 0, y: h * 0.8), blk, 0.4 * ao)
    if edges & 1 != 0 { linGrad(c, CGPoint(x: 0, y: 0), CGPoint(x: min(46, w * 0.3), y: 0), blk, 0.55 * ao) }
    if edges & 2 != 0 { linGrad(c, CGPoint(x: w, y: 0), CGPoint(x: w - min(46, w * 0.3), y: 0), blk, 0.55 * ao) } }
  let t = SKTexture(image: img); TEXCACHE[key] = t; return t }

extension GameScene {
  // Cloth over a shape that was filled flat: the shape keeps its outline and takes the weave
  func cloth(_ n: SKShapeNode, _ kind: String, _ base: String, _ seed: Int) { let fr = n.frame; guard fr.width > 1, fr.height > 1 else { return }
    n.fillTexture = surfaceTex(kind, base, ceil(fr.width), ceil(fr.height), seed, edges: 0, ao: 0); n.fillColor = .white }
  // A panel of wood (a door, a lid) laid over where it was drawn flat
  func woodPanel(_ x: CGFloat, _ y: CGFloat, _ w: CGFloat, _ h: CGFloat, _ base: String, _ seed: Int) {
    let s = SKSpriteNode(texture: surfaceTex("grain", base, ceil(w), ceil(h), seed, edges: 0, ao: 0)); s.anchorPoint = .zero; s.size = CGSize(width: w, height: h); s.position = CGPoint(x: x, y: y); pen.addChild(s) }
  // A wall from x across w, from y up h, laid in strips. edges as above.
  func wall(_ x: CGFloat, _ y: CGFloat, _ w: CGFloat, _ h: CGFloat, _ kind: String, _ base: String, _ seed: Int, edges: Int = 3, ao: CGFloat = 1) {
    let n = max(1, Int(ceil(w / 420))), cw = w / CGFloat(n)
    for i in 0..<n { var e = 0; if i == 0 && edges & 1 != 0 { e |= 1 }; if i == n - 1 && edges & 2 != 0 { e |= 2 }
      let s = SKSpriteNode(texture: surfaceTex(kind, base, ceil(cw), ceil(h), seed &+ i &* 31, edges: e, ao: ao)); s.anchorPoint = .zero; s.size = CGSize(width: ceil(cw) + 0.5, height: h); s.position = CGPoint(x: x + CGFloat(i) * cw, y: y); pen.addChild(s) } }
}
