import SpriteKit
import UIKit

// The house, drawn by hand: rooms with their own walls, furniture you can tell apart, stock you can see, and light that follows the hour.
// Plain rectangles are sprites, which a phone draws many of cheaply; only rounded and angled shapes are shape nodes.
let LAMPS: [(Int, CGFloat, CGFloat)] = [(2, 0.49, 40), (1, 0.455, 63), (0, 0.615, 29)]   // floor, how far across, how high the flame sits

extension GameScene {
  // ----- the pen: everything below draws into `pen`
  @discardableResult func q(_ x: CGFloat, _ y: CGFloat, _ w: CGFloat, _ h: CGFloat, _ c: String, _ a: CGFloat = 1) -> SKSpriteNode {
    let n = SKSpriteNode(color: hex(c), size: CGSize(width: w, height: h)); n.anchorPoint = CGPoint(x: 0, y: 0); n.alpha = a; n.position = CGPoint(x: x, y: y); pen.addChild(n); return n }
  @discardableResult func rr(_ x: CGFloat, _ y: CGFloat, _ w: CGFloat, _ h: CGFloat, _ c: String, _ r: CGFloat = 3, _ line: String = "14110e") -> SKShapeNode {
    let n = box(x, y, w, h, fill: hex(c), stroke: hex(line), r: r, to: pen); n.lineWidth = 1; return n }
  @discardableResult func dot(_ x: CGFloat, _ y: CGFloat, _ r: CGFloat, _ c: String, _ a: CGFloat = 1) -> SKShapeNode {
    let n = SKShapeNode(circleOfRadius: r); n.fillColor = hex(c, a); n.strokeColor = .clear; n.position = CGPoint(x: x, y: y); pen.addChild(n); return n }
  @discardableResult func poly(_ pts: [(CGFloat, CGFloat)], _ c: String, _ a: CGFloat = 1) -> SKShapeNode {
    let n = SKShapeNode(); let p = CGMutablePath()
    for (i, t) in pts.enumerated() { let pt = CGPoint(x: t.0, y: t.1); if i == 0 { p.move(to: pt) } else { p.addLine(to: pt) } }
    p.closeSubpath(); n.path = p; n.fillColor = hex(c, a); n.strokeColor = .clear; pen.addChild(n); return n }
  @discardableResult func tilt(_ cx: CGFloat, _ cy: CGFloat, _ w: CGFloat, _ h: CGFloat, _ c: String, _ ang: CGFloat, _ a: CGFloat = 1) -> SKSpriteNode {
    let n = SKSpriteNode(color: hex(c), size: CGSize(width: w, height: h)); n.alpha = a; n.position = CGPoint(x: cx, y: cy); n.zRotation = ang; pen.addChild(n); return n }
  func soft(_ x: CGFloat, _ y: CGFloat, _ w: CGFloat, _ h: CGFloat, _ c: UIColor, _ a: CGFloat) {
    let s = SKSpriteNode(texture: softTex); s.color = c; s.colorBlendFactor = 1; s.size = CGSize(width: w, height: h); s.alpha = a; s.position = CGPoint(x: x, y: y); pen.addChild(s) }
  func ghost(_ x: CGFloat, _ y: CGFloat, _ w: CGFloat, _ h: CGFloat) { let n = box(x - w / 2, y, w, h, fill: .clear, stroke: hex("8a8a8a", 0.5), r: 3, to: pen); n.lineWidth = 1 }
  func puffs(_ x: CGFloat, _ y: CGFloat, _ n: Int, _ rise: CGFloat, to parent: SKNode) {
    for j in 0..<(n * 2) { let s = SKSpriteNode(texture: softTex); let r0 = 12 + CGFloat(j % 3) * 4; s.size = CGSize(width: r0, height: r0); s.color = hex(["5e5e62", "6e6e72", "56565a"][j % 3]); s.colorBlendFactor = 1; s.alpha = 0.55; let p0 = CGPoint(x: x + CGFloat(j % 2) * 2, y: y); s.position = p0; parent.addChild(s)   // soft-edged smoke, not rings
      let up = SKAction.group([.move(to: CGPoint(x: p0.x - 22, y: p0.y + rise), duration: 3.2), .fadeOut(withDuration: 3.2), .scale(to: 2.2, duration: 3.2)])
      let back = SKAction.group([.move(to: p0, duration: 0), .fadeAlpha(to: 0.55, duration: 0), .scale(to: 1, duration: 0)])
      s.run(.sequence([.wait(forDuration: Double(j) * 0.4), .repeatForever(.sequence([up, back]))])) } }
  func plank(_ cx: CGFloat, _ cy: CGFloat, _ w: CGFloat, _ k: Int) {   // a board nailed across, never quite straight
    let ang: CGFloat = k % 2 == 0 ? 0.09 : -0.07
    let sh = tilt(cx + 1.5, cy - 2.5, w, 6, "000000", ang, 0.4)   // its shadow on what it is nailed over
    _ = sh; let p = tilt(cx, cy, w, 6, k % 2 == 0 ? "8a6a44" : "7c5e3c", ang)
    let grain = SKSpriteNode(texture: surfaceTex("grain", k % 2 == 0 ? "8a6a44" : "7c5e3c", 6, ceil(w), 40 + k % 4, edges: 0, ao: 0)); grain.size = CGSize(width: 6, height: w); grain.zRotation = .pi / 2; p.addChild(grain)   // the grain runs along the board
    let lit = SKSpriteNode(color: hex("c8a878"), size: CGSize(width: w, height: 0.8)); lit.alpha = 0.6; lit.position = CGPoint(x: 0, y: 2.6); p.addChild(lit)   // the top edge catching the light
    let e = SKSpriteNode(color: hex("4a3620"), size: CGSize(width: w, height: 1)); e.position = CGPoint(x: 0, y: -2.5); p.addChild(e)
    for sx in [-1, 1] { let nl = SKSpriteNode(color: hex("1c140c"), size: CGSize(width: 1.6, height: 1.6)); nl.position = CGPoint(x: CGFloat(sx) * (w / 2 - 3), y: 0.5); p.addChild(nl) } }

  // ----- wall coverings
  func stripes(_ x: CGFloat, _ y: CGFloat, _ w: CGFloat, _ h: CGFloat, _ c: String, _ step: CGFloat) { var xx = x + 4; while xx < x + w - 2 { q(xx, y, 2, h, c, 0.16); xx += step } }
  func sprigs(_ x: CGFloat, _ y: CGFloat, _ w: CGFloat, _ h: CGFloat, _ c: String) { var row = 0; var yy = y + 4
    while yy < y + h - 3 { let off: CGFloat = row % 2 == 0 ? 0 : 7; var xx = x + 6 + off; while xx < x + w - 3 { q(xx, yy, 2, 2, c, 0.4); xx += 14 }; yy += 9; row += 1 } }
  func bricks(_ x: CGFloat, _ y: CGFloat, _ w: CGFloat, _ h: CGFloat) { var row = 0; var yy = y
    while yy < y + h { q(x, yy, w, 1, "171412", 0.7); let off: CGFloat = row % 2 == 0 ? 0 : 15; var xx = x + off; while xx < x + w { q(xx, yy, 1, 9, "171412", 0.55); xx += 30 }; yy += 9; row += 1 } }
  func tiles(_ x: CGFloat, _ y: CGFloat, _ w: CGFloat, _ h: CGFloat) { q(x, y, w, h, "8a9488", 0.32)
    var xx = x; while xx < x + w { q(xx, y, 1, h, "20261f", 0.5); xx += 11 }
    var yy = y; while yy <= y + h { q(x, yy, w, 1, "20261f", 0.5); yy += 11 } }
  func grime(_ f: Int, _ x: CGFloat, _ y: CGFloat, _ w: CGFloat, _ h: CGFloat) {
    for k in 0..<7 { let u = CGFloat(seeded(f * 31 + k)), v = CGFloat(seeded(f * 17 + k + 9)); let gw = 50 + CGFloat(seeded(k + 3)) * 70, gh = 26 + CGFloat(seeded(k + 5)) * 30
      soft(x + 50 + u * (w - 100), y + 14 + v * (h - 30), gw, gh, .black, 0.3) }
    for k in 0..<3 { let u = CGFloat(seeded(f * 13 + k + 40)); let cx = x + 30 + u * (w - 60); let ang: CGFloat = k % 2 == 0 ? 0.5 : -0.35; tilt(cx, y + h - 22, 1, 16, "0c0a09", ang, 0.7); tilt(cx + 4, y + h - 32, 1, 9, "0c0a09", -ang, 0.6) } }
  // What the weather is doing, seen through the glass: flakes or ash drifting past, rain running down, frost at the edges, fog pressing on it.
  func windowWeather(_ l: CGFloat, _ y: CGFloat, _ w: CGFloat, _ h: CGFloat, _ k: Int) { guard let g = game else { return }; let wx = g.s.weather, host = pen
    let crop = SKCropNode(); let m = SKSpriteNode(color: .white, size: CGSize(width: w, height: h)); m.anchorPoint = .zero; m.position = CGPoint(x: l, y: y); crop.maskNode = m; host.addChild(crop)
    if wx == "snow" || (g.s.camp == "ash" && wx == "storm") { let c = g.s.camp == "ash" && wx != "snow" ? "8a847e" : "eef2f6"
      for i in 0..<5 { let f = SKSpriteNode(color: hex(c), size: CGSize(width: 1.6, height: 1.6)); let x = l + w * CGFloat(seeded(k * 9 + i)); f.position = CGPoint(x: x, y: y + h + 2); crop.addChild(f); let d = 2.2 + seeded(i + k) * 1.6
        f.run(.sequence([.wait(forDuration: Double(i) * 0.45), .repeatForever(.sequence([.move(to: CGPoint(x: x - 5, y: y - 2), duration: d), .move(to: CGPoint(x: x, y: y + h + 2), duration: 0)]))])) } }
    else if wx == "rain" || wx == "storm" { for i in 0..<4 { let r = SKSpriteNode(color: hex("b8c8d8", 0.5), size: CGSize(width: 0.8, height: 5)); let x = l + w * CGFloat(seeded(k * 7 + i * 3)); r.position = CGPoint(x: x, y: y + h); crop.addChild(r); let d = 0.9 + seeded(i * 5 + k) * 1.4
        r.run(.sequence([.wait(forDuration: Double(i) * 0.5), .repeatForever(.sequence([.move(to: CGPoint(x: x + 1, y: y - 4), duration: d), .move(to: CGPoint(x: x, y: y + h), duration: 0), .wait(forDuration: 0.6)]))])) } }
    else if wx == "fog" { let f = SKSpriteNode(color: hex("b8bcc0"), size: CGSize(width: w, height: h)); f.anchorPoint = .zero; f.position = CGPoint(x: l, y: y); f.alpha = 0.4; crop.addChild(f) }
    if g.s.camp != "heat" && g.outdoorTemp(g.s.hour) < -2 { let fr = SKSpriteNode(texture: vignetteTex()); fr.size = CGSize(width: w, height: h); fr.anchorPoint = .zero; fr.position = CGPoint(x: l, y: y); fr.color = hex("dce8f4"); fr.colorBlendFactor = 1; fr.alpha = 0.55; crop.addChild(fr)
      if mode != .scav && g.indoorTemp(g.s.hour) < 0 { let fi = SKSpriteNode(texture: vignetteTex()); fi.size = CGSize(width: w * 1.3, height: h * 1.3); fi.anchorPoint = .zero; fi.position = CGPoint(x: l - w * 0.15, y: y - h * 0.15); fi.color = .white; fi.colorBlendFactor = 1; fi.alpha = 0.45; crop.addChild(fi) } } }   // so cold inside the frost grows on this side of the glass too
  func backWindow(_ cx: CGFloat, _ y: CGFloat, _ w: CGFloat, _ h: CGFloat, _ k: Int) { let sky = skyColors(), l = cx - w / 2
    q(l - 3, y - 3, w + 6, h + 6, "241c17"); q(l, y, w, h, sky.1); q(l, y + h / 2, w, h / 2, sky.0, 0.6); q(l, y, w, h, "0a0c10", 0.32)
    windowWeather(l, y, w, h, k)
    if let g = game, g.s.camp == "storm", g.s.hour >= 19 || g.s.hour < 5 { q(l, y + h * 0.45, w, h * 0.55, k % 2 == 0 ? "3affa0" : "6ae0c8", 0.12) }   // Solar Storm, after dark: the aurora green in the top of the glass
    if let g = game, g.s.camp == "heat" || g.s.camp == "impact", g.s.hour >= 20 || g.s.hour < 5 { q(l, y, w, h * 0.4, g.s.camp == "heat" ? "ff7a30" : "c84a30", 0.1) }   // the heat's far fires, the impact's lit dust: low in the glass after dark
    if let g = game, g.s.hour > 7.5 && g.s.hour < 17, g.s.weather != "storm" && g.s.weather != "fog" {   // daylight slanting in through the glass, dust turning in it
      let beam = SKSpriteNode(texture: softTex); beam.size = CGSize(width: w * 1.3, height: h * 2.6); beam.color = hex(g.s.camp == "heat" ? "ffe0a0" : "e8eef8"); beam.colorBlendFactor = 1; beam.blendMode = .add; beam.alpha = g.s.weather == "clear" ? 0.24 : 0.12; beam.position = CGPoint(x: cx + w * 0.35, y: y - h * 0.9); beam.zRotation = 0.35; pen.addChild(beam)
      let clear = g.s.weather == "clear"; q(l, y, w, h, "f4f8ff", clear ? 0.16 : 0.08)   // the glass itself bright with the day, and the day lying on the floor under it
      let pool = SKSpriteNode(texture: softTex); pool.size = CGSize(width: w * 2.4, height: 9); pool.color = beam.color; pool.colorBlendFactor = 1; pool.blendMode = .add; pool.alpha = clear ? 0.34 : 0.16; pool.position = CGPoint(x: cx + w * 0.8, y: y - h * 0.42); pen.addChild(pool)
      let halo = SKSpriteNode(texture: softTex); halo.size = CGSize(width: w * 2.2, height: h * 1.9); halo.color = beam.color; halo.colorBlendFactor = 1; halo.blendMode = .add; halo.alpha = clear ? 0.12 : 0.06; halo.position = CGPoint(x: cx, y: y + h / 2); pen.addChild(halo)
      for m in 0..<3 { let mo = SKSpriteNode(color: hex("fff8e8"), size: CGSize(width: 1, height: 1)); let p0 = CGPoint(x: cx + CGFloat(m) * 5 - 4, y: y - CGFloat(m) * 6); mo.position = p0; mo.alpha = 0.5; pen.addChild(mo)
        mo.run(.repeatForever(.sequence([.moveBy(x: 6, y: -9, duration: 4 + Double(m)), .fadeOut(withDuration: 0.6), .move(to: p0, duration: 0), .fadeAlpha(to: 0.5, duration: 0.6)]))) } }
    q(cx - 1, y, 2, h, "241c17"); q(l, y + h / 2 - 1, w, 2, "241c17"); q(cx + 1, y, 1, h, "5a4632", 0.5); q(l, y + h / 2 + 1, w, 0.8, "5a4632", 0.5)
    q(l, y + h - 3, w, 3, "000000", 0.4); q(l, y, 2.5, h, "000000", 0.3)   // the sides of the opening, in shadow: the wall is thick
    box3(l - 5, y - 6, w + 10, 3, 6, "4a3826")   // the sill, standing out from the wall
    if let g = game, g.s.camp != "heat", g.s.weather == "snow" || g.outdoorTemp(g.s.hour) < -4 { q(l + 1, y + 0.5, w - 2, 2, g.s.camp == "ash" ? "b8b4ae" : "eef2f6", 0.85) }   // snow banked against the bottom of the glass, outside
    tilt(cx - w / 4, y + h * 0.3, 1, h * 0.5, "c8d0d8", 0.5, 0.45)
    if k % 3 == 0 { let dg = sqrt(w * w + h * h) * 0.92, an = atan2(h, w); tilt(cx, y + h / 2, dg, 1.8, "c8b890", an, 0.75); tilt(cx, y + h / 2, dg, 1.8, "c8b890", -an, 0.75) }   // taped against blast
    else if k % 3 == 1 { let c = SKShapeNode(path: { let p = CGMutablePath(); p.move(to: CGPoint(x: l + w * 0.7, y: y + h)); p.addLine(to: CGPoint(x: l + w * 0.6, y: y + h * 0.7)); p.addLine(to: CGPoint(x: l + w * 0.78, y: y + h * 0.5)); p.addLine(to: CGPoint(x: l + w * 0.66, y: y + h * 0.2)); p.move(to: CGPoint(x: l + w * 0.6, y: y + h * 0.7)); p.addLine(to: CGPoint(x: l + w * 0.85, y: y + h * 0.82)); return p }()); c.strokeColor = hex("dce4ec", 0.55); c.lineWidth = 0.6; pen.addChild(c) }   // a crack across one pane
    q(l - 4, y - 4, w + 8, 2.5, "5a4632"); q(l - 4, y - 4, w + 8, 0.8, "8a6e4c", 0.6)
    let cloth = k % 2 == 0 ? "5a4a52" : "465360"
    self.cloth(poly([(l - 5, y + h + 4), (l + 7, y + h + 4), (l + 4, y - 3), (l - 5, y - 6)], cloth, 0.95), "drape", cloth, k)
    self.cloth(poly([(l + w + 5, y + h + 4), (l + w - 7, y + h + 4), (l + w - 3, y + 6), (l + w + 5, y + 2)], cloth, 0.95), "drape", cloth, k + 9)
    q(l - 7, y + h + 4, w + 14, 2, "17120f")
    if let g = game, g.s.camp == "heat", g.s.flags["shade"] == 1, mode != .scav { q(l, y, w, h, "c8ccd0", 0.9); tilt(l + w * 0.3, y + h * 0.5, 1.2, h * 0.9, "ffffff", 0.3, 0.6); q(l, y + h * 0.5, w, 0.8, "8a8e94", 0.6) }   // the silver sheeting over the glass
    if let g = game, g.s.camp == "heat", g.s.hour > 8 && g.s.hour < 18.5, mode != .scav {   // in the heat, a wet sheet hung over the glass to cool the air coming through, dripping
      self.cloth(poly([(l - 3, y + h + 3), (l + w + 3, y + h + 3), (l + w + 1, y - 2), (l + w * 0.6, y + 1), (l + w * 0.3, y - 3), (l - 1, y)], "d8d4c8", 0.9), "drape", "d8d4c8", k + 40)
      let dr = SKSpriteNode(color: hex("a8c8e0"), size: CGSize(width: 1.2, height: 2.4)); dr.position = CGPoint(x: cx, y: y - 3); pen.addChild(dr); dr.run(.repeatForever(.sequence([.move(to: CGPoint(x: cx, y: y - 3), duration: 0), .fadeIn(withDuration: 0.2), .wait(forDuration: 1.4), .moveBy(x: 0, y: -24, duration: 0.3), .fadeOut(withDuration: 0.05)]))) } }

  // ----- the shell of the house
  // The row it stands in: the neighbours' walls either side, burnt down to different heights, a boarded window and a gaping one,
  // soot above them, and the earth the cellars are dug into.
  func neighbours(_ g: Game) { let x0 = hx, ww = hw
    for side in 0..<2 { let l: CGFloat = side == 0 ? -220 : x0 + ww + 7, r: CGFloat = side == 0 ? x0 - 7 : W + 220, w = r - l, ht = fy(2) + fh * (side == 0 ? 0.7 : 0.35)
      let et = SKSpriteNode(texture: earthTex(ceil(w), ceil(fy(1) - fy(0)), side)); et.anchorPoint = .zero; et.position = CGPoint(x: l, y: fy(0)); et.size = CGSize(width: ceil(w), height: ceil(fy(1) - fy(0))); pen.addChild(et)   // the earth beside the cellar
      wall(l, fy(1), w, ht - fy(1), "brick", side == 0 ? "3a2e28" : "34302c", 70 + side, edges: 0, ao: 0.5)
      var px = l; var k = side * 11; var pts: [(CGFloat, CGFloat)] = [(l, ht)]; while px < r { px += 10 + CGFloat(seeded(k)) * 18; pts.append((min(px, r), ht + CGFloat(seeded(k + 5) - 0.5) * 22)); k += 1 }; pts.append((r, ht - 30)); pts.append((l, ht - 30))
      poly(pts, side == 0 ? "3a2e28" : "34302c"); q(l, ht - 30, w, 30, "000000", 0.35)
      let soot = SKSpriteNode(texture: softTex); soot.size = CGSize(width: w * 1.4, height: 60); soot.color = .black; soot.colorBlendFactor = 1; soot.alpha = 0.6; soot.position = CGPoint(x: (l + r) / 2, y: ht - 4); pen.addChild(soot)
      let wxc = side == 0 ? r - 34 : l + 34, wy = fy(1) + fh * 0.42
      if wxc > l + 14 && wxc < r - 14 { q(wxc - 14, wy - 3, 28, 34, "1c1410"); q(wxc - 11, wy, 22, 28, "050506")
        if side == 0 { plank(wxc, wy + 8, 30, 0); plank(wxc, wy + 19, 30, 1); if game?.s.camp == "outbreak" { tilt(wxc, wy + 14, 26, 2.4, "a8281e", 0.8, 0.85); tilt(wxc, wy + 14, 26, 2.4, "a8281e", -0.8, 0.85) } } else { poly([(wxc - 11, wy + 28), (wxc - 2, wy + 28), (wxc - 11, wy + 12)], "8aa0a8", 0.35) } }   // in the Outbreak, the house next door has been marked
      let pv = SKSpriteNode(texture: floorBandTex("3e3c3a", ceil(w), true)); pv.anchorPoint = .zero; pv.position = CGPoint(x: l, y: fy(1)); pv.size = CGSize(width: ceil(w), height: 8); pen.addChild(pv); q(l, fy(1) - 3, w, 3, "1a1816")   // the pavement in front of the row, its kerb
      if fy(2) + 50 < ht { let ux = side == 0 ? r - 40 : l + 40; if ux > l + 14 && ux < r - 14 { q(ux - 12, fy(2) + 14, 24, 30, "050506"); q(ux - 12, fy(2) + 44, 24, 3, "1c1410"); let fl = SKSpriteNode(texture: glowTex); fl.size = CGSize(width: 60, height: 60); fl.blendMode = .add; fl.alpha = 0.5; fl.position = CGPoint(x: ux, y: fy(2) + 26); pen.addChild(fl) } } } }
  func houseShell(_ g: Game) { let x0 = hx, ww = hw, base = fy(0), top = fy(3)
    neighbours(g); snowLying(g); graves(g); yard(g)
    q(x0 - 9, base - 5, ww + 18, 5, "0e0c0b")
    q(x0 - 7, base, 7, top - base, "1f1a17"); q(x0 + ww, base, 7, top - base, "1f1a17")
    var yy = base + 6; while yy < top { q(x0 - 7, yy, 7, 1, "0d0b0a", 0.8); q(x0 + ww, yy, 7, 1, "0d0b0a", 0.8); yy += 7 }
    q(x0 - 7, base, 1, top - base, "6a5a4c", 0.45); q(x0 + ww + 6, base, 1, top - base, "000000", 0.4); q(x0 - 1, base, 1, top - base, "000000", 0.5); q(x0 + ww, base, 1, top - base, "000000", 0.5)   // the cut ends of the outer walls: lit on the left, shaded on the right, dark where they meet the rooms
    let cx = x0 + ww * 0.68; box3(cx, top + 3, 14, 26, 5, "2b2320"); box3(cx - 2, top + 27, 18, 4, 6, "2a2420"); q(cx + 3, top + 31, 3, 3, "3a2a20"); q(cx + 8, top + 31, 3, 3.5, "3a2a20"); q(cx, top + 14, 14, 1, "15110f"); q(cx, top + 21, 14, 1, "15110f")
    if g.s.built.contains("stove") && g.s.fire > 0 { puffs(cx + 7, top + 34, 4, 60, to: pen) }
    poly([(x0 - 18, top), (x0 + ww / 2, top + 28), (x0 + ww + 18, top)], "1a1514")
    poly([(x0 - 18, top), (x0 + ww / 2, top + 28), (x0 + ww / 2, top + 24), (x0 - 4, top)], "2b2220")
    q(x0 - 18, top - 2, ww + 36, 3, "0e0c0b")
    let rl = sqrt(pow(ww / 2 + 18, 2) + 28 * 28), ra = atan2(28, ww / 2 + 18); tilt(x0 - 18 + (ww / 2 + 18) / 2, top + 14.6, rl, 1.2, "8a7a6a", ra, 0.5); tilt(x0 + ww + 18 - (ww / 2 + 18) / 2, top + 14.6, rl, 1, "4a4038", -ra, 0.5)   // the roof's edge against the sky, lit on the near slope
    // the roof finished: courses of slates, a few slipped or gone, a gutter along the eaves and a downpipe to the ground, an aerial
    for c in 1..<5 { let u = CGFloat(c) / 5, yy = top + 28 * u; let lx = x0 - 18 + (ww / 2 + 18) * u, rx = x0 + ww + 18 - (ww / 2 + 18) * u
      q(lx, yy, rx - lx, 0.8, "0a0808", 0.7); var sx = lx + CGFloat(c % 2) * 6; while sx < rx { q(sx, yy - 5.5, 0.6, 5.5, "0a0808", 0.5); sx += 12 } }
    for m in 0..<4 { let mx = x0 + ww * (0.18 + 0.2 * CGFloat(m)) + CGFloat(seeded(m * 3)) * 20, u = abs(mx - (x0 + ww / 2)) / (ww / 2 + 18); q(mx, top + 28 * (1 - u) * 0.4, 9, 4, "050404") }
    cyl(x0 - 20, top - 5.5, ww + 40, 4, "3a3a40", vertical: false)
    cyl(x0 + ww + 9.5, fy(1), 4.5, top - fy(1) - 4, "3a3a40"); q(x0 + ww + 10, fy(1), 7, 3, "2a2a2e"); for b in 0..<4 { q(x0 + ww + 9, fy(1) + 30 + CGFloat(b) * 60, 5.5, 2, "1a1a1e") }
    let ax = x0 + ww * 0.32, ay = top + 28 * 0.64; q(ax, ay, 1.4, 30, "1a1a1e"); q(ax - 12, ay + 26, 24, 1.2, "1a1a1e"); q(ax - 8, ay + 21, 16, 1.2, "1a1a1e"); tilt(ax + 6, ay + 30, 12, 1, "1a1a1e", -0.4)
    if g.s.built.contains("aerial") { q(ax - 0.4, ay + 30, 2.2, 34, "3a3c40"); for (k, wdt) in [(0, CGFloat(30)), (1, 22), (2, 14)] { q(ax + 1 - wdt / 2, ay + 44 + CGFloat(k) * 9, wdt, 1.4, "3a3c40") }; tilt(ax - 10, ay + 36, 1, 30, "2a2a2e", 0.5, 0.7); tilt(ax + 12, ay + 36, 1, 30, "2a2a2e", -0.5, 0.7); let tip = SKShapeNode(circleOfRadius: 1.6); tip.fillColor = hex("ff3a2a"); tip.strokeColor = .clear; tip.position = CGPoint(x: ax + 0.7, y: ay + 65); pen.addChild(tip); tip.run(.repeatForever(.sequence([.fadeAlpha(to: 0.15, duration: 0.8), .fadeAlpha(to: 1, duration: 0.2)]))) }   // the new aerial: a tall mast, its cross-bars, guy wires, a light at the top
    houseWinter(g, x0, ww, top)
    if g.s.camp == "heat" && g.s.hour > 10 && g.s.hour < 17 { for k in 0..<4 { let ln = q(x0 - 30, top + 30 + CGFloat(k) * 9, ww + 60, 1.4, "fff0c8", 0.09); let d = 1.1 + Double(k) * 0.25; ln.run(.repeatForever(.sequence([.moveBy(x: 5, y: 3, duration: d), .moveBy(x: -5, y: -3, duration: d)]))) } }   // the air over the roof shimmering in the heat of the day
    if g.s.built.contains("collector") {   // the rain collector: a blue drum on the roof by the gutter, a funnel of sheeting over it, a tap
      let cx = x0 + ww * 0.86, u = abs(cx - (x0 + ww / 2)) / (ww / 2 + 18), cy = top + 28 * (1 - u); rr(cx - 9, cy, 18, 22, "2a5a8a", 3, "0c1a2a"); q(cx - 9, cy + 7, 18, 1.4, "1a3a5a"); q(cx - 9, cy + 15, 18, 1.4, "1a3a5a")
      poly([(cx - 16, cy + 30), (cx + 16, cy + 30), (cx + 4, cy + 22), (cx - 4, cy + 22)], "8a9aa8", 0.75); q(cx + 9, cy + 3, 6, 2, "3a3a40")
      if g.s.weather == "rain" && !shotMode { for d in 0..<3 { let dr = SKSpriteNode(color: hex("9ac0e0"), size: CGSize(width: 1, height: 4)); dr.alpha = 0; dr.position = CGPoint(x: cx - 2 + CGFloat(d) * 2, y: cy + 22); pen.addChild(dr); dr.run(.sequence([.wait(forDuration: Double(d) * 0.25), .repeatForever(.sequence([.move(to: CGPoint(x: cx - 2 + CGFloat(d) * 2, y: cy + 22), duration: 0), .fadeAlpha(to: 0.8, duration: 0.05), .moveBy(x: 0, y: -8, duration: 0.35), .fadeOut(withDuration: 0.05)]))])) } } }   // in the rain, water running down the funnel into the drum
    // crows on the ridge by day: black, hunched, now and then one pecks or shuffles, and every so often all of them lift and settle again
    if g.s.hour > 7 && g.s.hour < 17.5 && g.s.weather != "storm" && extraOn("birds") { for c in 0..<3 { let cx = x0 + ww * (0.36 + 0.07 * CGFloat(c)) + CGFloat(seeded(g.s.day + c)) * 14, u = abs(cx - (x0 + ww / 2)) / (ww / 2 + 18), cy = top + 28 * (1 - u) + 1
        let cr = crowNode() ?? pigeon(); for n in cr.children { (n as? SKShapeNode)?.fillColor = hex("141416"); (n as? SKSpriteNode)?.color = hex("2a2a2a") }; cr.position = CGPoint(x: cx, y: cy); cr.xScale = c % 2 == 0 ? 1 : -1; pen.addChild(cr)
        cr.run(.repeatForever(.sequence([.wait(forDuration: 2 + seeded(c + 5) * 4), .rotate(toAngle: -0.4 * cr.xScale, duration: 0.1), .rotate(toAngle: 0, duration: 0.12), .wait(forDuration: 3), .moveBy(x: 4, y: 0, duration: 0.2), .moveBy(x: -4, y: 0, duration: 0.2)])))
        cr.run(.repeatForever(.sequence([.wait(forDuration: 25 + Double(c) * 0.15), .moveBy(x: 0, y: 26, duration: 0.6), .wait(forDuration: 2.5), .moveBy(x: 0, y: -26, duration: 0.8)]))) } } }
  // Snow lying outside when it is cold: banked against the walls of the row, along the neighbours' broken tops and on their sills, and wet
  // footprints in from the door after a snowy night.
  func snowLying(_ g: Game) { guard g.s.camp != "heat", g.outdoorTemp(g.s.hour) < 0 || g.s.weather == "snow" else { return }
    let x0 = hx, ww = hw, gy = fy(1), deep = CGFloat(min(1, max(0.35, -g.outdoorTemp(g.s.hour) / 12)))
    for (l, r) in [(CGFloat(-220), x0 - 7), (x0 + ww + 7, W + 220)] { var pts: [(CGFloat, CGFloat)] = [(l, gy - 2)]; var x = l; var k = Int(l)
      while x < r { x += 14; k += 1; let nearWall = min(abs(x - (x0 - 7)), abs(x - (x0 + ww + 7))); pts.append((min(x, r), gy + 3 + 5 * deep + CGFloat(seeded(k)) * 3 + max(0, 18 - nearWall) * 0.6 * deep)) }
      pts.append((r, gy - 2)); poly(pts, g.s.camp == "ash" ? "b8b4ae" : "d4dce6", 0.96);   // in Ashwinter the snow lies grey with ash
      q(l, gy + 1, r - l, 1, "ffffff", 0.35)
      // snow is not flat white: blue in its hollows and where the wall shades it, bright along the crest, with a glitter here and there
      var crest = pts; crest.removeFirst(); crest.removeLast(); for (i, p) in crest.enumerated() where i > 0 { let a = crest[i - 1]; let dx = p.0 - a.0, dy = p.1 - a.1; tilt((a.0 + p.0) / 2, (a.1 + p.1) / 2 - 0.8, sqrt(dx * dx + dy * dy) + 0.6, 1.6, "ffffff", atan2(dy, dx), 0.55) }
      soft((l + r) / 2, gy + 1, r - l, 10, hex("6a7a9a"), 0.45)
      for side2 in [x0 - 7, x0 + ww + 7] where side2 >= l - 1 && side2 <= r + 1 { soft(side2, gy + 10, 40, 26, hex("5a6a8a"), 0.35) }
      for k2 in 0..<Int((r - l) / 18) { let sx = l + CGFloat(seeded(k2 * 13 + Int(l))) * (r - l), sy = gy + 2 + CGFloat(seeded(k2 * 7 + 3)) * 6 * deep; q(sx, sy, 1, 1, "ffffff", 0.9) } }
    for side in 0..<2 { let wxc = side == 0 ? x0 - 41 : x0 + ww + 41, wy = fy(1) + fh * 0.42; if wxc > -200 && wxc < W + 200 { q(wxc - 15, wy - 4, 30, 2.5, "e6ecf2", 0.9) } }
    if g.s.survivors.indices.contains(where: { (g.s.flags["lj_\($0)"] ?? 0) == 3 }) { for k in 0..<9 { let fp = SKShapeNode(ellipseOf: CGSize(width: 5, height: 1.8)); fp.fillColor = hex(g.s.camp == "ash" ? "5a5650" : "8a96a8", 0.6); fp.strokeColor = .clear; fp.position = CGPoint(x: x0 - 14 - CGFloat(k) * 13, y: gy + 4 + CGFloat(k % 2) * 2.5); pen.addChild(fp) } } }   // tracks in the snow from the door, where someone went out last night and came back
  // Out the side of the house on the row: a drum someone keeps burning at night, a hydrant, and the light of the fire on the wall
  func yard(_ g: Game) { let gx = hx + hw + 40, gy = fy(1), night = g.s.hour >= 18.5 || g.s.hour < 6.5
    _ = prop("street_hydrant", gx + 26, gy, HERO_K)
    let lp = gx + 78; q(lp + 4, gy + 2, 3, fh * 1.85, "000000", 0.25); cyl(lp - 2, gy, 5, fh * 1.9, "2a2a30"); cyl(lp - 2, gy + fh * 1.9 - 2, 26, 3, "2a2a30", vertical: false); box3(lp + 16, gy + fh * 1.9 - 8, 12, 6, 3, "3a3a40"); cyl(lp - 4, gy, 9, 7, "2a2a30")   // a dead street lamp on the corner
    if prop("drum", gx - 6, gy, 0.77) != nil && night { for j in 0..<3 { flame(gx - 11 + CGFloat(j) * 5, gy + 33, 7, 13 + CGFloat(j % 2) * 5, ["ff8a28", "ffc040", "ff9a30"][j], j, to: pen) }
      let gl = SKSpriteNode(texture: glowTex); gl.size = CGSize(width: 200, height: 200); gl.blendMode = .add; gl.position = CGPoint(x: gx - 6, y: gy + 36); pen.addChild(gl); gl.run(.repeatForever(.sequence([.fadeAlpha(to: 0.7, duration: 0.24), .fadeAlpha(to: 1, duration: 0.36)])))
      puffs(gx - 6, gy + 50, 3, 50, to: pen); soft(gx - 6, gy + 2, 150, 18, hex("ff8a30"), 0.25) } }   // and its light on the pavement
  // The ones who did not make it are buried by the wall: a mound, a cross made of two boards, their name scratched on it, and in the cold
  // a cap of snow on the crossbar. The newest has a candle stub at its foot for a few days.
  func graves(_ g: Game) { let dead = g.s.survivors.filter { !$0.alive && $0.gone != true }; guard !dead.isEmpty else { return }
    let gy = fy(1), cold = g.s.camp != "heat" && (g.outdoorTemp(g.s.hour) < 0 || g.s.weather == "snow")
    for (i, v) in dead.enumerated() { let x = hx - 30 - CGFloat(i) * 24
      let mound = SKShapeNode(ellipseOf: CGSize(width: 22, height: 7)); mound.fillColor = hex(cold ? "c8d0d8" : "3a3026"); mound.strokeColor = .clear; mound.position = CGPoint(x: x, y: gy + 1); pen.addChild(mound)
      standShadow(x, gy, 14, 24); soft(x, gy + 3, 22, 6, hex(cold ? "ffffff" : "5a4a3a"), 0.35)   // the cross's shadow behind it, the mound lit on top
      box3(x - 1.5, gy, 3, 24, 3, "6a5038"); box3(x - 7, gy + 15, 14, 3, 3, "6a5038")
      if cold { q(x - 7.5, gy + 18, 15, 1.6, "eef2f6"); q(x - 2, gy + 24, 4, 1.4, "eef2f6") }
      let l = SKLabelNode(fontNamed: FONTR); l.text = v.name; l.fontSize = 6.5; l.fontColor = hex("e8e0c8", 0.8); l.position = CGPoint(x: x, y: gy + 26.5); pen.addChild(l)
      if i == dead.count - 1 { q(x + 8, gy, 2.5, 4, "e8e0c8"); flame(x + 9.2, gy + 4, 3, 5, "ffc860", i, to: pen) } } }
  // Below freezing: snow lying on the roof and the chimney cap, icicles along the eaves, frost creeping in at the corners of the walls.
  func houseWinter(_ g: Game, _ x0: CGFloat, _ ww: CGFloat, _ top: CGFloat) {
    guard g.s.camp != "heat", g.outdoorTemp(g.s.hour) < 0 || g.s.weather == "snow" else { return }
    let deep = CGFloat(min(1, max(0.3, -g.outdoorTemp(g.s.hour) / 15)))
    poly([(x0 - 18, top + 1), (x0 + ww / 2, top + 29), (x0 + ww + 18, top + 1), (x0 + ww + 12, top + 1 + 5 * deep), (x0 + ww / 2, top + 29 - 4 - 3 * deep), (x0 - 12, top + 1 + 5 * deep)], "e6ecf2", 0.92)
    let cx = x0 + ww * 0.68; rr(cx - 3, top + 30, 20, 3 + 3 * deep, "eef2f6", 2, "c8d0d8")
    var ix = x0 - 14; var k = 0; while ix < x0 + ww + 14 { k += 1; let l = 3 + CGFloat(seeded(k * 7)) * 9 * deep; if seeded(k) < 0.7 { poly([(ix - 1.5, top - 1), (ix + 1.5, top - 1), (ix, top - 1 - l)], "dce8f2", 0.85) }; ix += 9 + CGFloat(seeded(k + 30)) * 8 }
    for f in 0..<3 { for side in [x0, x0 + ww - 26] { let fr = SKSpriteNode(texture: softTex); fr.size = CGSize(width: 60, height: 50); fr.color = hex("c8dcf0"); fr.colorBlendFactor = 1; fr.alpha = 0.18 * deep; fr.position = CGPoint(x: side + 13, y: fy(f + 1) - 8); pen.addChild(fr) } } }

  // ----- one floor: its walls, what hangs on them, what stands against them but is never used
  func room(_ f: Int, _ g: Game) { let x0 = hx, ww = hw, y = fy(f), h = fh, b = fy(f) + 5, split = hx + hw * 0.585, lw = split - x0, rw = x0 + ww - split
    func floorBand() {   // the floor seen going back to the wall: lit at the front, darker into the room, the boards' seams running away from you
      let fl = SKSpriteNode(texture: floorBandTex(f == 0 ? "3a342e" : "5e4a36", ceil(ww), f > 0)); fl.anchorPoint = .zero; fl.position = CGPoint(x: x0, y: b); fl.size = CGSize(width: ceil(ww), height: 8); pen.addChild(fl)
      if f > 0 { let bx = x0 + ww * (f == 1 ? 0.43 : 0.26), top = y + h - 4   // a dead bulb on its flex from the ceiling, a little dust on its shoulder
        q(bx - 0.4, top - 16, 0.8, 16, "1a1814"); cyl(bx - 2, top - 20, 4, 4, "3a3630"); dot(bx, top - 24, 3.6, "8a8678", 0.8); dot(bx - 1.2, top - 23, 1.1, "ffffff", 0.45) } }
    if f == 0 {
      wall(x0, y, ww, h, "brick", "3e322c", 11)
      floorBand()
      q(x0, y + h - 16, ww, 3, "000000", 0.22); cyl(x0, y + h - 13.5, ww, 4, "4a4c52", vertical: false); var px = x0 + 40; while px < x0 + ww { cyl(px, y + h - 14.5, 5, 6, "5a5c62"); px += 96 }   // the pipe, round, its shadow on the bricks above
      q(x0 + ww * 0.3, y + h - 22, 3, 9, "3a3c40"); q(x0 + ww * 0.3 - 3, y + h - 25, 9, 4, "6a3a2e")
      let bx = x0 + ww * 0.9; if prop("prop_boiler", bx, b, fh / 150 * 0.86) == nil { q(bx - 2, b + 50, 4, h - 68, "3a3c40"); rr(bx - 13, b, 26, 52, "3a3d42", 8, "15161a"); q(bx - 13, b + 14, 26, 1.5, "202226"); q(bx - 13, b + 38, 26, 1.5, "202226"); dot(bx, b + 27, 4, "c8c4b0"); q(bx - 0.5, b + 27, 3, 1, "8a2a20"); q(bx - 6, b + 4, 12, 7, "17181a"); q(bx + 13, b + 20, 9, 3, "3a3c40") }   // the boiler, painted as the web game paints it
      let wood = min(10, g.s.inv["wood"] ?? 0), wx = x0 + ww * 0.415
      if wood > 0 { standShadow(wx + 15, b, 40, CGFloat((wood + 3) / 4) * 8 + 2) }   // the stack's shadow on the bricks
      for i in 0..<wood { let col = i % 4, rowN = i / 4; let off: CGFloat = rowN % 2 == 0 ? 0 : 4.5; let lx = wx + CGFloat(col) * 9 + off, ly = b + 4.5 + CGFloat(rowN) * 8; dot(lx, ly, 4.4, "5a4028"); dot(lx - 0.4, ly + 0.4, 3.6, "8a6a44"); dot(lx - 0.4, ly + 0.4, 2.2, "b8946a"); dot(lx - 0.4, ly + 0.4, 0.8, "6a4a2c") }   // bark round each cut end, the end lit from above
      backWindow(x0 + ww * 0.27, y + h * 0.6, 26, 14, 3)
      // stock you can see grow and shrink: scrap heaped by the bench, a box of parts, the ammunition tin
      let sc = min(9, g.s.inv["scrap"] ?? 0), sx0 = x0 + ww * 0.805; for i in 0..<sc { tilt(sx0 + CGFloat(i % 4) * 5 - 6, b + 2 + CGFloat(i / 4) * 3.5, 9 + CGFloat(seeded(i)) * 5, 2.4, ["6a6e74", "7a6050", "5a5e64"][i % 3], CGFloat(seeded(i * 3) - 0.5) * 1.2) }
      if (g.s.inv["parts"] ?? 0) > 0 { standShadow(x0 + ww * 0.56, b, 18, 10); box3(x0 + ww * 0.56 - 9, b, 18, 9, 6, "4a5a3a"); q(x0 + ww * 0.56 - 9, b + 7, 18, 1, "2a3a1e"); for p in 0..<min(4, g.s.inv["parts"] ?? 0) { dot(x0 + ww * 0.56 - 5 + CGFloat(p) * 3.5, b + 10, 1.6, "8a8e94") } }
      if (g.s.inv["ammo"] ?? 0) > 0 { let ax = x0 + ww * 0.72 - 33; box3(ax, b + 31, 14, 7, 5, "4a5a32"); q(ax, b + 36, 14, 1, "2a3a1a"); q(ax + 5, b + 38, 4, 1.4, "8a8e94") }
      // the cellar: sacks slumped in the corner, a spade and a broom against the wall, a puddle under a weeping pipe, cobwebs in the corners
      if g.s.built.contains("snare") { let sn = x0 + ww * 0.25; q(sn - 10, b, 20, 2.4, "6a5238"); let lp = SKShapeNode(ellipseOf: CGSize(width: 8, height: 6)); lp.strokeColor = hex("9a9ea4"); lp.lineWidth = 0.8; lp.fillColor = .clear; lp.position = CGPoint(x: sn + 3, y: b + 5); pen.addChild(lp); tilt(sn - 3, b + 4, 9, 0.8, "9a9ea4", 0.5) }   // a snare by the wall where the rats run
      let sk = x0 + ww * 0.045; standShadow(sk + 13, b, 40, 12); for k in 0..<3 { let sx = sk + CGFloat(k) * 13, sh: CGFloat = 16 - CGFloat(k % 2) * 4; poly([(sx - 7, b), (sx + 7, b), (sx + 6, b + sh - 3), (sx + 2, b + sh), (sx - 4, b + sh - 1), (sx - 6, b + sh - 4)], k == 1 ? "6a5a42" : "7a6a4c"); q(sx - 2, b + sh - 4, 4, 1, "3a3020"); soft(sx - 2, b + sh * 0.6, 7, sh * 0.6, hex("ffffff"), 0.12); soft(sx + 4, b + sh * 0.35, 6, sh * 0.7, hex("000000"), 0.28) }
      let tl = x0 + ww * 0.578; tilt(tl, b + 22, 1.6, 44, "6a5038", -0.13); poly([(tl + 1, b), (tl + 7, b + 1), (tl + 6, b + 10), (tl + 1, b + 9)], "6a6e74"); tilt(tl + 12, b + 24, 1.6, 46, "7a6040", -0.1); poly([(tl + 8, b), (tl + 18, b), (tl + 16, b + 8), (tl + 10, b + 8)], "a89060")
      if g.s.camp == "storm" { let fb = x0 + ww * 0.75; soft(fb + 6, b + 66, 34, 30, .black, 0.55); box3(fb, b + 52, 14, 18, 3, "4a4e52"); q(fb + 3, b + 56, 8, 10, "2a2c30"); for k in 0..<3 { q(fb + 4 + CGFloat(k) * 2.4, b + 58, 1.4, 5, "6a2a1e") }; tilt(fb + 18, b + 64, 10, 0.8, "1a1a1e", -0.6) }   // the fuse box the storm burnt out, soot up the bricks over it
      if g.s.flags["need_net"] == 2 { let nx = x0 + ww * 0.15, ny = b + 46; hung(nx, ny, 34, 22); for k in 0..<6 { tilt(nx + CGFloat(k) * 6.5, ny + 11, 0.6, 24, "8a7a5a", 0.35, 0.8); tilt(nx + CGFloat(k) * 6.5, ny + 11, 0.6, 24, "8a7a5a", -0.35, 0.8) }; q(nx - 2, ny + 22, 38, 1.4, "6a5a3a") }   // the fishing net hung up to dry between mornings
      let mh = x0 + ww * 0.665, hole = SKShapeNode(ellipseOf: CGSize(width: 7, height: 8)); hole.fillColor = hex("050404"); hole.strokeColor = hex("2a201a"); hole.lineWidth = 0.8; hole.position = CGPoint(x: mh, y: b + 2); pen.addChild(hole); q(mh - 4, b, 8, 2, "2e2a26")   // a rat hole low in the brick, crumbs of mortar by it
      for k in 0..<3 { q(mh + 5 + CGFloat(k) * 2.5, b + 0.5, 1.2, 0.9, "6a5a4a") }
      let pd = x0 + ww * 0.36; q(pd - 14, b - 0.5, 28, 1.6, "4a5a6a", 0.55); q(pd - 9, b + 0.5, 12, 0.6, "a8c0d0", 0.4); q(pd + 2, y + h - 12, 2, 3, "3a3c40")
      for (cx, dir) in [(x0 + 2, CGFloat(1)), (x0 + ww - 2, CGFloat(-1))] { for k in 0..<4 { tilt(cx + dir * CGFloat(4 + k * 3), y + h - 18 + CGFloat(k) * 2, 0.5, CGFloat(10 + k * 4), "d0d0d0", dir * (0.6 + CGFloat(k) * 0.15), 0.25) } }
    } else if f == 1 {
      wall(x0, y, lw, h, "stripes", "4c4135", 21, edges: 1); wall(x0, b, lw, 25, "boards", "3a3128", 24, edges: 1, ao: 0.4); q(x0, b + 25, lw, 2, "251e18"); q(x0, b + 27, lw, 0.8, "8a6e4c", 0.55); q(x0, b + 23.4, lw, 1.6, "000000", 0.3)
      var pw = x0 + 8; while pw < x0 + lw { q(pw, b + 2, 1, 22, "2a231c", 0.8); pw += 24 }
      wall(split, y, rw, h, "plaster", "3a453d", 22, edges: 2); wall(split, b, rw, 33, "tile", "6a786c", 23, edges: 2, ao: 0.35); q(split, b + 33, rw, 2, "232a25"); q(split, b + 35, rw, 0.7, "c8d0c8", 0.4); q(split, b + 31.6, rw, 1.4, "000000", 0.25)
      floorBand()
      let tm = min(g.s.day - 1, 40); if tm > 0 { let tx0 = x0 + ww * 0.02 + 26, ty0 = b + 40   // the days, scratched into the plaster by the door in fives
        for d in 0..<tm { let grp = d / 5, k = d % 5, gx = tx0 + CGFloat(grp % 4) * 13, gy0 = ty0 + CGFloat(grp / 4) * 10
          if k < 4 { q(gx + CGFloat(k) * 2.2, gy0, 0.8, 7, "d8ccb0", 0.55) } else { tilt(gx + 3.3, gy0 + 3.5, 0.8, 10, "d8ccb0", -1.0, 0.55) } } }
      if g.s.camp != "heat" && (g.outdoorTemp(g.s.hour) < -3 || g.s.weather == "snow") { let dx = x0 + ww * 0.035; poly([(dx - 6, b + 0.5), (dx + 26, b + 0.5), (dx + 6, b + 4), (dx - 6, b + 5)], g.s.camp == "ash" ? "a8a49e" : "dfe6ee", 0.85) }   // snow blown in under the door
      if g.s.flags["raidDay"] == g.s.day { let dx = x0 + ww * 0.05; for k in 0..<7 { tilt(dx + CGFloat(seeded(k * 3 + 1)) * 60, b + 4.5 + CGFloat(seeded(k + 8)) * 1.5, 2 + CGFloat(seeded(k)) * 3, 0.9, "c8dce8", CGFloat(seeded(k * 5)) * 3, 0.7) }; for k in 0..<4 { let fx = dx + 14 + CGFloat(k) * 17; q(fx, b + 4, 6, 1.6, "1e1812", 0.55); q(fx + 1, b + 4.3, 1.4, 1, "1e1812", 0.55) } }   // the morning after a raid: glass on the boards, muddy boot prints in from the door
      let rg1 = x0 + lw * 0.12; poly([(rg1, b + 0.5), (rg1 + 118, b + 0.5), (rg1 + 114, b + 6.5), (rg1 + 4, b + 6.5)], "6a3a34"); poly([(rg1 + 6, b + 1.5), (rg1 + 112, b + 1.5), (rg1 + 109, b + 5.5), (rg1 + 9, b + 5.5)], "8a4e40"); q(rg1 + 8, b + 3.2, 100, 0.8, "c8a070", 0.5)   // the front room's rug, lying on the floor with a border
      let hk = x0 + ww * 0.092; soft(hk + 1, b + 36, 30, 34, .black, 0.4); box3(hk - 11, b + 52, 22, 3, 3, "34281f"); q(hk - 8, b + 49, 2, 4, "8a8474"); q(hk + 6, b + 49, 2, 4, "8a8474")
      poly([(hk - 12, b + 51), (hk - 3, b + 51), (hk - 1, b + 24), (hk - 15, b + 24)], "45503f"); poly([(hk + 3, b + 50), (hk + 10, b + 50), (hk + 11, b + 34), (hk + 2, b + 34)], "6a4a3a"); tilt(hk - 8, b + 38, 1, 22, "000000", 0.05, 0.3); tilt(hk + 6.5, b + 42, 1, 14, "000000", -0.03, 0.3); q(hk - 15, b + 25, 3, 26, "ffffff", 0.06)   // folds in the hanging coats, a little light down one edge
      if g.s.camp == "outbreak" || g.s.camp == "ash" { rr(hk - 2, b + 40, 7, 5, "d8dcd8", 2, "8a8e8a"); tilt(hk - 0.5, b + 47, 0.6, 6, "8a8e8a", 0.5); tilt(hk + 3.5, b + 47, 0.6, 6, "8a8e8a", -0.5) }   // a face mask hung on the hook with the coats
      let pf = x0 + ww * 0.5; hung(pf - 8, b + 44, 16, 20); q(pf - 8, b + 44, 16, 20, "2a2018"); q(pf - 6, b + 46, 12, 16, "6a6a5a"); q(pf - 6, b + 46, 12, 6, "4a5a4a"); tilt(pf - 1, b + 55, 1.2, 14, "ffffff", 0.6, 0.18)
      // the front room: a side table under the window with a dead lamp and a stack of books, a radiator gone cold, a photo of better days
      let st = x0 + ww * 0.285; standShadow(st, b, 22, 20); cyl(st - 9, b, 2.4, 17, "4a3a28"); cyl(st + 6.6, b, 2.4, 17, "4a3a28"); box3(st - 11, b + 16, 22, 3, 7, "5a4632"); box3(st - 9, b + 5.5, 18, 1.6, 4, "3a2c20")
      q(st - 7, b + 19.5, 3, 6, "4a5a6a"); q(st - 8, b + 25.5, 5, 0.9, "c8c2b4"); poly([(st - 9, b + 26), (st - 2, b + 26), (st - 4, b + 32), (st - 7, b + 32)], "c8b890", 0.9)
      for k in 0..<3 { box3(st + 1 - CGFloat(k), b + 19.5 + CGFloat(k) * 2.6, 9, 2.2, 3, ["7a3a2e", "3a5a4a", "8a7a5a"][k]) }
      if g.s.camp == "ash" { box3(st + 2, b + 27.3, 8, 5, 3, "c8a830"); dot(st + 6, b + 29.8, 1.6, "e8e4d0"); tilt(st + 6.4, b + 30.2, 0.4, 1.6, "1a1a1a", -0.6); q(st + 8.5, b + 32, 0.6, 4, "3a3a3a") }   // the radiation counter, its needle, its aerial
      let rd = x0 + ww * 0.118; standShadow(rd + 11.5, b, 24, 22); cyl(rd - 1, b + 4.5, 26, 2.6, "4a4e52", vertical: false); for k in 0..<6 { cyl(rd + CGFloat(k) * 4, b + 6, 3.4, 16, "5e6266") }; cyl(rd - 1, b + 21.5, 26, 2.4, "4e5256", vertical: false); cyl(rd + 1, b, 2, 5, "3a3c40"); cyl(rd + 20, b, 2, 5, "3a3c40"); dot(rd + 24, b + 23, 1.6, "8a6a3a")   // round fins and pipes, the valve wheel
      let md = (g.s.inv["meds"] ?? 0) + (g.s.inv["bandage"] ?? 0); if md > 0 { let mx = x0 + ww * 0.38; q(mx - 8, b + 56, 16, 9, "e8e0d0"); q(mx - 1.5, b + 57.5, 3, 6, "b8281e"); q(mx - 4.5, b + 59, 9, 3, "b8281e"); if md > 2 { q(mx + 9, b + 56, 6, 7, "d8d0c0") } }   // the first-aid tin on the cupboard
      let ph = x0 + ww * 0.44; hung(ph - 6, b + 50, 12, 9); q(ph - 6, b + 50, 12, 9, "8a6a3a"); q(ph - 5, b + 51, 10, 7, "a89a80"); dot(ph - 2, b + 54, 1.6, "5a4a3a"); dot(ph + 2, b + 54.5, 1.4, "5a4a3a"); q(ph - 3.5, b + 51, 7, 2, "c8d0d8", 0.5)
      let kx = x0 + ww * 0.705, counter = prop("prop_counter", kx + 27, b, fitK("prop_counter", storey: fh, want: HOME_K)) != nil; if !counter { q(kx, b, 54, 23, "54452f"); q(kx + 2, b + 3, 24, 18, "63523a"); q(kx + 28, b + 3, 24, 18, "63523a"); q(kx + 22, b + 11, 2, 3, "c8a860"); q(kx + 30, b + 11, 2, 3, "c8a860"); q(kx - 2, b + 23, 58, 3, "8a8474"); q(kx - 2, b + 22, 58, 1, "000000", 0.4) }   // the web game's kitchen counter, pot and kettle and all
      let wat = min(5, g.s.inv["water"] ?? 0), wy: CGFloat = counter ? 28.5 : 26; for i in 0..<wat { let bxx = kx + 22 + CGFloat(i) * 6; cyl(bxx, b + wy, 5, 10, "6a9ab8").alpha = 0.85; q(bxx + 1.5, b + wy + 10, 2, 3, "c8d8e0"); q(bxx + 1, b + wy + 1, 0.8, 8, "ffffff", 0.35) }
      q(kx, b + 52, 54, 3, "54452f"); q(kx + 4, b + 47, 2, 5, "34281f"); q(kx + 48, b + 47, 2, 5, "34281f")
      if g.s.camp == "heat" && g.food > 0 { for k in 0..<2 { let fl = SKSpriteNode(color: hex("141210"), size: CGSize(width: 1.6, height: 1.2)); fl.position = CGPoint(x: kx + 20, y: b + 72); pen.addChild(fl); let path = CGPath(ellipseIn: CGRect(x: kx + 8 + CGFloat(k) * 10, y: b + 64 + CGFloat(k) * 3, width: 26, height: 12), transform: nil); fl.run(.repeatForever(.follow(path, asOffset: false, orientToPath: false, duration: 1.6 + Double(k) * 0.5))) } }   // in the heat, flies at the food
      let cans = min(6, g.food); for i in 0..<cans { let cxx = kx + 3 + CGFloat(i) * 8; cyl(cxx, b + 55, 6, 8, i % 2 == 0 ? "a85a44" : "8a8a6a"); q(cxx, b + 58, 6, 2, "e8e0c8", 0.6); cyl(cxx, b + 62.6, 6, 1.4, "b8b8b0", vertical: false) }   // round tins with a lid catching the light
      backWindow(x0 + ww * 0.27, y + h * 0.5, 30, 25, 0); backWindow(x0 + ww * 0.9, y + h * 0.5, 30, 25, 1)
      if g.s.flags["need_filter"] == 2 { let fx0 = kx + 22; rr(fx0, b + 26, 9, 14, "c8d8e0", 3, "6a7a84"); q(fx0 + 1, b + 27, 7, 6, "6a9ab8", 0.6); q(fx0 + 2, b + 38, 5, 3, "3a4a54") }   // the filter jug, clean water in it
      if g.s.flags["need_flue"] == 2, let sp = SPOTS.first(where: { $0.id == "stove" }) { let px = x0 + ww * sp.x + 3; q(px, b + 52, 7, fh - 57, "8a8e94"); q(px + 5, b + 52, 1.5, fh - 57, "c8ccd0", 0.6); q(px - 1, b + 60, 9, 1.6, "5a5e64") }   // the new flue, bright tin
      // the kitchen: a sink let into the counter with its tap, a drying rack, a clock stopped at the hour it all went, a calendar nobody turned
      if !counter { q(kx + 31, b + 21, 18, 2.5, "8a9094"); q(kx + 32, b + 22, 16, 1, "3a4044"); q(kx + 44, b + 23, 1.6, 7, "a8acb0"); q(kx + 40, b + 29, 6, 1.6, "a8acb0"); dot(kx + 41, b + 26.5, 1, "5a7a90", 0.8) }
      if !counter { for r in 0..<4 { q(kx + 4 + CGFloat(r) * 4.5, b + 26, 1, 9, "8a8474") }; q(kx + 3, b + 26, 17, 1, "8a8474"); rr(kx + 6, b + 27, 9, 7, "c8c2b4", 3, "8a8474") }
      let ck = x0 + ww * 0.62; soft(ck + 2, b + 64, 18, 18, .black, 0.45); dot(ck, b + 66, 6.5, "2a2018"); dot(ck, b + 66, 5.4, "d8d0bc"); tilt(ck, b + 67.6, 0.9, 3.6, "1a1410", 0); tilt(ck + 1.3, b + 66, 0.9, 3, "1a1410", 1.2); dot(ck, b + 66, 0.8, "8a6a3a"); dot(ck - 2.4, b + 68.2, 1.4, "ffffff", 0.35)   // the pin, a shine on the glass
      let cal = x0 + ww * 0.78; hung(cal - 6, b + 54, 12, 15); q(cal - 6, b + 54, 12, 15, "d8d0bc"); q(cal - 6, b + 66, 12, 3, "a83a2a"); for cy in 0..<3 { for cx in 0..<4 { q(cal - 5 + CGFloat(cx) * 2.8, b + 56 + CGFloat(cy) * 3, 1.8, 1.8, "8a8474", 0.6) } }; tilt(cal + 2, b + 60, 5, 0.7, "a83a2a", 0.6)
      for u in 0..<3 { let ux = kx + 10 + CGFloat(u) * 7; q(ux + 1.5, b + 64, 1.2, 12, "000000", 0.25); q(ux, b + 70, 1, 8, "6a6a6e"); cyl(ux - 1.5, b + 66, 4, 4, ["8a8e94", "6a5038", "8a8e94"][u]) }; cyl(kx + 6, b + 77.6, 26, 2, "6a6e74", vertical: false)   // a rail of ladles and a spoon, round, their shadows on the tiles
    } else {
      wall(x0, y, lw, h, "damask", "3d3644", 31, edges: 1); wall(x0, b, lw, 23, "boards", "2e2833", 34, edges: 1, ao: 0.4); q(x0, b + 23, lw, 2, "1f1a23"); q(x0, b + 25, lw, 0.8, "8a7a8a", 0.45); q(x0, b + 21.4, lw, 1.6, "000000", 0.3)
      wall(split, y, rw, h, "stripes", "33403f", 32, edges: 2); wall(split, b, rw, 23, "boards", "283231", 35, edges: 2, ao: 0.4); q(split, b + 23, rw, 2, "1a2221"); q(split, b + 25, rw, 0.8, "7a8a88", 0.45); q(split, b + 21.4, rw, 1.6, "000000", 0.3)
      floorBand()
      let pf = x0 + ww * 0.1; hung(pf - 9, b + 42, 18, 22); q(pf - 9, b + 42, 18, 22, "2a2018"); q(pf - 7, b + 44, 14, 18, "8a7a62"); dot(pf, b + 55, 4, "5a4a3a"); q(pf - 4, b + 44, 8, 7, "5a4a3a"); tilt(pf - 2, b + 54, 1.2, 16, "ffffff", 0.6, 0.18)
      let mr = x0 + ww * 0.775; hung(mr - 7, b + 40, 14, 20); q(mr - 7, b + 40, 14, 20, "2a2018"); q(mr - 5, b + 42, 10, 16, "7a8a92", 0.7); tilt(mr - 1, b + 50, 1, 12, "d0d8e0", 0.6, 0.5)
      let rg2 = x0 + lw * 0.52; poly([(rg2, b + 0.5), (rg2 + 70, b + 0.5), (rg2 + 67, b + 6), (rg2 + 3, b + 6)], "4a5a6a"); poly([(rg2 + 5, b + 1.5), (rg2 + 65, b + 1.5), (rg2 + 63, b + 5), (rg2 + 7, b + 5)], "5a6a7a")
      if g.s.flags["need_seeds"] == 2 {   // the seed crates under the window, something green coming up, more of it as the days go
        let cx = x0 + ww * 0.3, grow = CGFloat(min(1, Double(g.s.day % 9 + 3) / 9)); for c in 0..<2 { let bx = cx - 18 + CGFloat(c) * 20; q(bx, b, 18, 8, "6a5438"); q(bx, b + 7, 18, 1.5, "3a2a18"); q(bx + 1, b + 8, 16, 1.5, "2a2016")
          for s2 in 0..<4 { let sx = bx + 2.5 + CGFloat(s2) * 4.2, sh = (5 + CGFloat(seeded(s2 + c * 5)) * 6) * grow; q(sx, b + 9, 0.9, sh, "4a7a3a"); dot(sx + 1.4, b + 9 + sh, 1.6 * grow + 0.6, "5a9a48"); dot(sx - 1, b + 8 + sh * 0.6, 1.3 * grow + 0.4, "4a8a3a") } } }
      if g.s.weather == "rain" || g.s.weather == "storm" {   // the roof lets the rain in: a bucket under the leak, a drop at a time, the ceiling stained above it
        let bk = x0 + ww * 0.135; poly([(bk - 6, b), (bk + 6, b), (bk + 7.5, b + 11), (bk - 7.5, b + 11)], "5a5e62"); q(bk - 7.5, b + 10, 15, 1.4, "7a7e82"); q(bk - 6, b + 8, 12, 2, "4a6a80", 0.7)
        soft(bk, y + h - 6, 46, 14, hex("4a3418"), 0.6); let dr = SKSpriteNode(color: hex("a8c0d8"), size: CGSize(width: 1.4, height: 2.6)); dr.position = CGPoint(x: bk, y: y + h - 8); pen.addChild(dr)
        dr.run(.repeatForever(.sequence([.move(to: CGPoint(x: bk, y: y + h - 8), duration: 0), .fadeIn(withDuration: 0.3), .wait(forDuration: 0.9), .move(to: CGPoint(x: bk, y: b + 10), duration: 0.42), .fadeOut(withDuration: 0.04), .run { if self.mode == .home { Sound.shared.drip() } }]))) }
      // upstairs: a crate for a nightstand with a candle stub and a glass, a rag rug, boots by the wardrobe, a child's drawing pinned up
      let ns = x0 + ww * 0.765; standShadow(ns, b, 16, 14); box3(ns - 8, b, 16, 13, 7, "6a5438"); q(ns - 8, b + 6, 16, 1, "3a2c1c"); q(ns - 1, b, 2, 13, "8a7050", 0.6); let ch = max(1.2, 4 - CGFloat(g.s.day) * 0.12); q(ns - 5, b + 13, 3, ch, "e8e0c8"); q(ns - 5.6, b + 13, 4.2, 0.8, "e8e0c8", 0.8); q(ns - 4, b + 13 + ch, 0.8, 1.5, "1a1410"); q(ns + 1, b + 13, 4, 5, "a8c0c8", 0.45)
      let rg = x0 + ww * 0.62; poly([(rg, b + 0.5), (rg + 60, b + 0.5), (rg + 57, b + 6), (rg + 3, b + 6)], "6a3a3a"); for k in 0..<6 { let rx = rg + 4 + CGFloat(k) * 9; poly([(rx, b + 0.5), (rx + 4, b + 0.5), (rx + 3.8, b + 6), (rx + 0.6, b + 6)], ["8a6a3a", "4a5a6a", "7a4a4a"][k % 3]) }; q(rg, b + 0.5, 60, 0.8, "ffffff", 0.1)   // a rag rug lying on the boards, going back with them
      if g.s.flags["need_insul"] == 2 { let ix = x0 + ww * 0.56; standShadow(ix + 10, b, 30, 12); for k in 0..<2 { cyl(ix + CGFloat(k) * 13, b, 12, 13, "d8b070"); q(ix + CGFloat(k) * 13 + 2, b + 4, 8, 1, "a8804a", 0.6); q(ix + CGFloat(k) * 13 + 2, b + 8, 8, 1, "a8804a", 0.6) } }   // what is left of the insulation rolls, the rest in the walls
      let bt = x0 + ww * 0.255; standShadow(bt + 9, b, 20, 7); cyl(bt, b, 7, 7, "3a2a1e"); cyl(bt, b, 10.5, 2.8, "2a2018", vertical: false); cyl(bt + 9, b, 7, 6, "42301f"); cyl(bt + 9, b, 10.5, 2.8, "32251a", vertical: false)
      let dr = x0 + ww * 0.43; hung(dr - 6, b + 40, 12, 10, 1.2); q(dr - 6, b + 40, 12, 10, "e8e0c8"); dot(dr - 2, b + 46, 2, "e0a030"); q(dr - 4, b + 41, 8, 0.8, "4a8a4a"); q(dr + 1, b + 42, 1, 3, "8a3a2a"); q(dr + 3, b + 42, 1, 2, "8a3a2a"); dot(dr, b + 49.5, 0.8, "a83a2a")
      backWindow(x0 + ww * 0.27, y + h * 0.5, 30, 25, 2); backWindow(x0 + ww * 0.9, y + h * 0.5, 30, 25, 3)
    }
    grime(f, x0, y, ww, h)
    if g.s.camp == "impact" && g.s.day >= 3 {   // after the tremors: a long crack across the plaster, worse each week
      let n = min(3, 1 + g.s.day / 6); for c in 0..<n { var cx = x0 + ww * CGFloat(0.15 + 0.3 * Double(c) + seeded(f * 7 + c) * 0.1), cy = y + h - 10; let p = CGMutablePath(); p.move(to: CGPoint(x: cx, y: cy))
        for j in 0..<9 { cx += CGFloat(seeded(f * 31 + c * 7 + j) - 0.3) * 12; cy -= 6 + CGFloat(seeded(j + c)) * 3; p.addLine(to: CGPoint(x: cx, y: cy)) }
        let cr = SKShapeNode(path: p); cr.strokeColor = hex("0a0806", 0.8); cr.lineWidth = 1.3; pen.addChild(cr)
        if c == 0 { let t0 = CGPoint(x: x0 + ww * CGFloat(0.15 + seeded(f * 7) * 0.1), y: y + h - 10); for d in 0..<3 { let du = SKSpriteNode(color: hex("a89c8c"), size: CGSize(width: 1.2, height: 1.2)); du.alpha = 0; du.position = t0; pen.addChild(du)   // plaster dust sifting down from the crack now and then
          du.run(.sequence([.wait(forDuration: Double(d) * 0.3 + Double(f) * 2), .repeatForever(.sequence([.move(to: t0, duration: 0), .fadeAlpha(to: 0.8, duration: 0.1), .group([.moveBy(x: CGFloat(d) * 2 - 2, y: -(h - 16), duration: 1.6), .sequence([.wait(forDuration: 1.2), .fadeOut(withDuration: 0.4)])]), .wait(forDuration: 7)]))])) } } } }
    if g.s.flags["need_sheeting"] == 2 && f > 0 { for wx in [0.27, 0.9] { let cx = x0 + ww * CGFloat(wx), cy = y + h * 0.5; q(cx - 19, cy - 16, 38, 32, "dce4e8", 0.2); for (tx, ty) in [(-19, -16), (15, -16), (-19, 12), (15, 12)] as [(CGFloat, CGFloat)] { q(cx + tx, cy + ty, 4, 4, "8a8e94", 0.8) } } }   // plastic sheeting taped over the glass against the ash
    if g.s.flags["need_salt"] == 2 && f == 1 { let sx = x0 + ww * 0.705 + 58; cyl(sx, b + 55, 6, 8, "c8d8e0").alpha = 0.8; q(sx, b + 61, 6, 2, "e8e0c8"); for k in 0..<3 { dot(sx + 1.5 + CGFloat(k) * 1.5, b + 57, 0.7, "ffffff") } }   // the tub of salt tablets by the water
    if g.s.flags["need_batteries"] == 2 && f == 2 { let bx = x0 + ww * 0.88 + 19; for k in 0..<3 { cyl(bx + CGFloat(k) * 4.2, b + 4, 3.6, 8, k == 1 ? "3a3a40" : "2a2a2e"); q(bx + CGFloat(k) * 4.2, b + 10, 3.6, 2, "c8a040"); q(bx + CGFloat(k) * 4.2 + 1.3, b + 12, 1, 0.8, "b8b8b0") } }   // the batteries, stood on end by the radio
    if g.s.flags["need_valve"] == 2 && f == 2 { let vx = x0 + ww * 0.88 - 26; q(vx - 1, b + 4, 8, 3, "2a2622"); let gl = SKShapeNode(ellipseOf: CGSize(width: 7, height: 11)); gl.position = CGPoint(x: vx + 3, y: b + 12); gl.fillColor = hex("c8d8e0", 0.28); gl.strokeColor = hex("e8f0f4", 0.6); gl.lineWidth = 0.6; pen.addChild(gl); q(vx + 2, b + 8, 2, 5, "8a8e94"); dot(vx + 3, b + 12, 1.4, "e0a050", 0.9) }   // the spare radio valve on its socket, a glint of filament
    if g.s.flags["need_letter"] == 2 && f == 1 { let lx = x0 + ww * 0.46, ly = y + h * 0.62; tilt(lx + 1, ly - 1, 14, 18, "000000", 0.06, 0.25); tilt(lx, ly, 14, 18, "e8e0c8", 0.06); for k in 0..<5 { tilt(lx - 0.3 * CGFloat(k - 2), ly + 5 - CGFloat(k) * 2.6, 9, 0.7, "4a4a5a", 0.06, 0.7) }; dot(lx - 0.5, ly + 8.5, 1.2, "a83a2e") }   // the letter, pinned up where everyone can read it again
    if g.s.flags["need_atlas"] == 2 && f == 0 { let ax = x0 + ww * 0.6, ay = y + h * 0.6; q(ax - 14, ay - 10, 30, 22, "000000", 0.25); q(ax - 15, ay - 9, 30, 22, "d8ccb0"); q(ax - 15, ay - 9, 30, 22, "c8b890", 0.3); for k in 0..<3 { tilt(ax, ay - 4 + CGFloat(k) * 7, 26, 0.8, "8a5a3a", CGFloat(k) * 0.3 - 0.3, 0.7) }; tilt(ax - 4, ay + 2, 0.8, 18, "5a6a8a", 0.2, 0.7); dot(ax + 6, ay + 4, 1.4, "c84a3a"); for (px, py) in [(-14, 12), (14, 12)] as [(CGFloat, CGFloat)] { dot(ax + px, ay + py, 1, "8a8e94") } }   // the district atlas, a page of it pinned up over the bench, home marked in red
    if g.s.flags["need_manual"] == 2 && f == 1 { let mx = x0 + ww * 0.705 + 66; q(mx, b + 55, 12, 3.4, "c84a3a"); q(mx, b + 55, 12, 0.8, "e8e0c8", 0.8); q(mx + 5, b + 55.6, 2, 2.4, "ffffff"); q(mx + 4.4, b + 56.2, 3.2, 1, "ffffff") }   // the first-aid manual, lying flat on the shelf
    if g.s.flags["need_saw"] == 2 && f == 0 { let sx = x0 + ww * 0.72 + 6, sy = y + h * 0.52; dot(sx + 15, sy + 6, 1, "8a8e94"); poly([(sx - 16, sy), (sx + 12, sy + 4), (sx + 12, sy - 1), (sx - 16, sy - 2)], "b8bcc0"); for k in 0..<9 { poly([(sx - 15 + CGFloat(k) * 3, sy - 2), (sx - 13.5 + CGFloat(k) * 3, sy - 3.4), (sx - 12 + CGFloat(k) * 3, sy - 1.6)], "9a9ea2") }; rr(sx + 11, sy - 3, 9, 10, "7a4a2e", 2) }   // the good saw, hung on a nail over the bench
    if f == 2 && g.s.built.contains("radio") && g.s.signal >= SIGNAL_MAX { let gl = SKSpriteNode(texture: glowTex); gl.size = CGSize(width: 22, height: 22); gl.color = hex("8aff9a"); gl.colorBlendFactor = 1; gl.blendMode = .add; gl.alpha = 0.5; gl.position = CGPoint(x: x0 + ww * 0.88 + 6, y: b + 30); pen.addChild(gl); if !shotMode { gl.run(.repeatForever(.sequence([.fadeAlpha(to: 0.2, duration: 0.8), .fadeAlpha(to: 0.5, duration: 0.8)]))) } }   // with the bearing, the radio dial glows green
    if g.s.flags["need_bleach"] == 2 && f == 1 { let bx = x0 + ww * 0.705 + 50; cyl(bx, b + 55, 7, 11, "e8ecee"); q(bx + 1.5, b + 66, 4, 2.4, "3a6aa8") }   // the bleach on the kitchen shelf
    if g.s.camp == "outbreak" && f > 0 { for wx in [0.27, 0.9] { let cx = x0 + ww * CGFloat(wx), cy = y + h * 0.5; q(cx - 19, cy - 16, 38, 32, "d8e4e8", 0.22); for (tx, ty) in [(-19, -16), (15, -16), (-19, 12), (15, 12)] as [(CGFloat, CGFloat)] { q(cx + tx, cy + ty, 4, 4, "c8b890", 0.8) } } }   // plastic taped over the windows against what is in the air
    q(x0, b, ww, f == 0 ? 2 : 3.5, f == 0 ? "2e2a26" : "5a4632"); q(x0, b + (f == 0 ? 2 : 3.5), ww, 0.8, "000000", 0.35); if f > 0 { q(x0, b + 3, ww, 0.6, "8a6e4c", 0.5) }
    if f > 0 { q(split - 10, y, 10, h, "000000", 0.18); q(split, y, 10, h, "000000", 0.18)
      var jx = x0 + 14; while jx < x0 + ww - 6 { q(jx, y + 0.5, 4, 4, "241a12", 0.85); q(jx, y + 4, 4, 0.6, "8a6e4c", 0.5); jx += 38 } } }   // the ends of the joists, cut through where the house is opened up

  // ----- each thing you can use, drawn as itself. x is its middle, y the floor it stands on
  func furnish(_ sp: Spot, _ x: CGFloat, _ y: CGFloat, _ built: Bool, _ g: Game) { let full = !(g.s.house[sp.id] ?? []).isEmpty
    // the web game's own paintings of each piece, where there is one; searched and emptied, it sits a shade darker
    if sp.kind == "dig" { drawRubble(sp, x, y, g); return }
    if g.s.flags["broken_" + sp.id] == 1 {   // broken up for the stove: a few splintered ends left on the floor, a clean patch on the wall where it stood
      q(x - sp.w / 2, y + 2, sp.w, sp.h * 0.9, "ffffff", 0.04); standShadow(x, y, sp.w * 0.6, 4)
      for k in 0..<4 { tilt(x - sp.w * 0.3 + CGFloat(k) * sp.w * 0.18, y + 2 + CGFloat(k % 2) * 2, 10 + CGFloat(seeded(k + sp.id.count)) * 8, 2, ["6a5238", "5a4630", "7a6040"][k % 3], CGFloat(seeded(k * 5 + 3)) - 0.5) }
      return }
    let kh = fh / 150, pic = HOUSE_PIC
    if sp.id == "stove" && built, prop(g.s.fire > 0 ? "st_stove_lit" : "st_stove_cold", x, y, fitK("st_stove_lit", storey: fh, want: HOME_K)) != nil { let top = propTop("st_stove_lit", fitK("st_stove_lit", storey: fh, want: HOME_K)); q(x - 2.4, y + top - 3, 4.8, fh - top - 2, "4a4c4a"); q(x - 2.4, y + top - 3, 1.2, fh - top - 2, "7a7c7a", 0.6); return }   // the flue on up through the ceiling
    if let nm = pic[sp.id], built || !["bed", "radio"].contains(sp.id), let ps = prop(nm, x, y, fitK(nm, storey: fh, want: HOME_K), dim: sp.kind == "search" && !full ? 0.35 : 0) { ps.name = "pp_" + sp.id; return }
    switch sp.id {
    case "shelves":
      q(x - 23, y, 46, 50, "241d16"); q(x - 24, y, 3, 52, "5a4630"); q(x + 21, y, 3, 52, "5a4630")
      for s in 0..<3 { let sy = y + 1 + CGFloat(s) * 17; q(x - 23, sy, 46, 3, "6a5238"); q(x - 23, sy - 1, 46, 1, "000000", 0.4); let cut: Double = full ? 0.2 : 0.78
        for c in 0..<5 where seeded(s * 7 + c + 3) > cut { let col = ["8a4a3a", "5a7a5a", "6a6a8a", "a89060", "7a7a72"][(s + c * 2) % 5]; let ih: CGFloat = 7 + CGFloat((s + c) % 3) * 2, ix = x - 19 + CGFloat(c) * 8; q(ix, sy + 3, 6, ih, col); q(ix, sy + 1 + ih, 6, 1, "e8e0c8", 0.35) } }
    case "boxes":
      q(x - 21, y, 24, 17, "7a6242"); q(x - 21, y + 12, 24, 1, "4a3a26"); q(x - 10, y, 3, 17, "a08a62", 0.7)
      q(x + 5, y, 17, 13, "6a5438"); q(x + 12, y, 2, 13, "94805a", 0.7)
      q(x - 15, y + 17, 20, 12, "856a48"); q(x - 6, y + 17, 2, 12, "a89268", 0.7)
      if full { q(x - 15, y + 26, 20, 1, "4a3a26") } else { poly([(x - 15, y + 29), (x - 20, y + 36), (x - 8, y + 30)], "7a6040"); poly([(x + 5, y + 29), (x + 10, y + 36), (x - 2, y + 30)], "6e5638"); q(x - 13, y + 27, 16, 2, "1c150e") }
    case "bench":
      q(x - 34, y, 4, 26, "3a2e22"); q(x + 30, y, 4, 26, "3a2e22"); q(x - 32, y + 9, 64, 3, "4a3a2a"); q(x - 37, y + 26, 74, 5, "6a5238"); q(x - 37, y + 25, 74, 1, "000000", 0.4)
      q(x - 24, y + 12, 17, 8, "7a3a2e"); q(x - 18, y + 20, 5, 2, "3a3a3e")
      q(x + 16, y + 31, 12, 6, "4a4e54"); q(x + 20, y + 37, 4, 4, "5a5e64"); q(x + 10, y + 33, 6, 2, "8a8e94")
      q(x - 31, y + 44, 62, 26, "33291f"); q(x - 31, y + 44, 62, 1, "1a1510")
      q(x - 24, y + 49, 2, 15, "8a6a44"); q(x - 27, y + 62, 8, 4, "8a8e94")
      q(x - 12, y + 48, 2, 16, "8a8e94"); q(x - 14, y + 62, 6, 3, "8a8e94")
      poly([(x - 2, y + 65), (x + 16, y + 65), (x + 16, y + 57), (x - 2, y + 61)], "9a9ea4"); q(x + 16, y + 56, 5, 10, "6a4a2e")
      q(x + 25, y + 49, 2, 15, "5a5e64")
    case "door":
      if g.s.built.contains("trap") {   // the door trap: a wire across just inside at shin height, tins strung on it to rattle, a board of nails on the floor
        q(x + 9, y + 12, 46, 0.8, "a8acb0"); for t in 0..<3 { let tx = x + 18 + CGFloat(t) * 12; q(tx, y + 6, 5, 6, ["a85a44", "8a8a6a", "8a8e94"][t]); q(tx + 2, y + 12, 0.6, 1, "a8acb0") }
        q(x + 12, y, 30, 2.5, "5a4630"); for nl in 0..<6 { q(x + 14 + CGFloat(nl) * 4.6, y + 2.5, 0.8, 3, "a8acb0") } }
      if g.s.kills > 0 { for t in 0..<min(15, g.s.kills) { let grp = t / 5, j = t % 5, tx = x + 30 + CGFloat(grp) * 13 + CGFloat(j) * 2.2, ty = y + 44; if j < 4 { q(tx, ty, 0.9, 8, "d8d4c8", 0.55) } else { tilt(tx - 4.4, ty + 4, 11, 0.9, "d8d4c8", 0.6, 0.55) } } }   // chalk tallies by the door, one for each raider put down
      // a front door wide enough to carry things through: frame, four panels, a letter flap, the handle, a kick plate, the step
      q(x - 9, y, 34, 68, "1c1512"); woodPanel(x - 7, y, 30, 65, "5a3f2a", 9); q(x - 7, y, 2, 65, "6e4e34", 0.6)
      q(x - 7, y + 61, 30, 4, "000000", 0.45); q(x + 20, y, 3, 65, "000000", 0.35)   // the lintel and the far jamb throw shade on the door: it is set back in a thick wall
      for (px, py, ph) in [(x - 4, y + 36, 24), (x + 10, y + 36, 24), (x - 4, y + 9, 22), (x + 10, y + 9, 22)] as [(CGFloat, CGFloat, CGFloat)] { q(px, py, 11, ph, "4a3322"); q(px, py + ph - 1, 11, 1, "2a1c12", 0.7); q(px, py, 11, 1, "7a5a3c", 0.4) }
      q(x + 2, y + 32, 12, 2.4, "8a7440"); dot(x + 19, y + 33, 1.9, "c8a860"); q(x + 18.4, y + 27, 1.2, 5, "8a7440"); q(x - 7, y, 30, 5, "3a2a1c"); q(x - 7, y, 30, 2, "2a1c12"); box3(x - 11, y - 3, 38, 3, 6, "4a4440")   // the step, worn stone
    case "hatch":   // the coal hatch: an iron door low in the cellar wall, a chute down from the street
      q(x - 8, y + 18, 16, 30, "1c1512"); q(x - 6, y + 42, 12, 4, "000000", 0.4); rr(x - 6, y + 20, 12, 26, "3a3c40", 2, "14161a"); q(x - 5, y + 32, 10, 1, "14161a"); dot(x + 3, y + 30, 1.2, "8a8e94"); for rv in 0..<4 { dot(x - 4 + CGFloat(rv % 2) * 8, y + 23 + CGFloat(rv / 2) * 20, 0.9, "4a4e54"); dot(x - 4.3 + CGFloat(rv % 2) * 8, y + 23.3 + CGFloat(rv / 2) * 20, 0.45, "a8acb0") }
      poly([(x - 8, y + 18), (x - 22, y), (x - 10, y), (x + 2, y + 18)], "2a2622"); for c in 0..<5 { dot(x - 20 + CGFloat(c) * 4, y + 1.5 + CGFloat(c % 2) * 2, 2, "0c0c0e") }
    case "win1", "win2", "win3":
      let sky = skyColors(); q(x - 8, y + 19, 16, 46, "1c1512"); q(x - 6, y + 21, 12, 42, sky.1); q(x - 6, y + 21, 12, 42, "0a0c10", 0.3); q(x - 6, y + 41, 12, 2, "1c1512"); q(x - 1, y + 21, 2, 42, "1c1512"); q(x - 9, y + 17, 18, 3, "34281f"); q(x - 6, y + 59, 12, 4, "000000", 0.4); q(x - 6, y + 21, 2, 42, "000000", 0.3); box3(x - 9, y + 15, 18, 2.5, 5, "4a3826"); tilt(x - 3, y + 50, 0.8, 14, "c8d0d8", 0.5, 0.4)   // set into the thick side wall: shaded head and reveal, a sill, a gleam on the glass
    case "sofa":
      q(x - 27, y, 3, 4, "2a2018"); q(x + 24, y, 3, 4, "2a2018")
      cloth(rr(x - 30, y + 9, 60, 19, "6a5660", 5), "fabric", "6a5660", 1); cloth(rr(x - 31, y + 3, 62, 11, "5c4a52", 3), "fabric", "5c4a52", 2)
      cloth(rr(x - 27, y + 10, 26, 8, "77636d", 3), "fabric", "77636d", 3); cloth(rr(x + 1, y + 10, 26, 8, "77636d", 3), "fabric", "77636d", 4)
      cloth(rr(x - 34, y + 3, 8, 19, "5c4a52", 3), "fabric", "5c4a52", 5); cloth(rr(x + 26, y + 3, 8, 19, "5c4a52", 3), "fabric", "5c4a52", 6)
      poly([(x + 6, y + 27), (x + 29, y + 28), (x + 31, y + 8), (x + 12, y + 12)], "6a7260", 0.96); q(x - 18, y + 21, 5, 4, "3a2e34")
      if !full { poly([(x - 26, y + 18), (x - 4, y + 21), (x - 6, y + 12), (x - 27, y + 11)], "8a7680") }
    case "cupboard":
      q(x - 18, y, 4, 3, "2a2018"); q(x + 14, y, 4, 3, "2a2018"); rr(x - 20, y + 2, 40, 52, "5a4e3c", 2); q(x - 22, y + 53, 44, 3, "463b2d")
      woodPanel(x - 17, y + 6, 16, 44, "6a5c46", 1); woodPanel(x + 1, y + 6, 16, 44, "6a5c46", 2); q(x - 15, y + 30, 12, 17, "5a4e3c", 0.55); q(x + 3, y + 30, 12, 17, "5a4e3c", 0.55); q(x - 15, y + 9, 12, 17, "5a4e3c", 0.55); q(x + 3, y + 9, 12, 17, "5a4e3c", 0.55)
      dot(x - 3, y + 28, 1.4, "c8a860"); dot(x + 3, y + 28, 1.4, "c8a860")
      if !full { q(x + 1, y + 6, 16, 44, "1c1712"); q(x + 2, y + 20, 14, 1.5, "463b2d"); q(x + 2, y + 35, 14, 1.5, "463b2d"); q(x + 17, y + 5, 5, 46, "6a5c46") }
    case "stove":
      if !built { ghost(x, y, sp.w, sp.h); break }
      q(x + 3, y + 36, 7, fh - 41, "232327"); q(x + 2, y + 52, 9, 2, "34343a")
      q(x - 13, y, 3, 5, "1a1a1c"); q(x + 10, y, 3, 5, "1a1a1c"); rr(x - 16, y + 4, 32, 30, "2c2c30", 3, "101012"); q(x - 18, y + 33, 36, 3, "3a3a40")
      rr(x - 9, y + 9, 18, 14, "161618", 2, "45454c"); q(x - 12, y + 27, 24, 2, "1a1a1c")
      if g.s.fire > 0 { q(x - 6, y + 11, 12, 10, "ff8a28"); flame(x - 3, y + 11, 5, 9, "ffd060", 1, to: pen); flame(x + 3, y + 11, 5, 8, "ffb038", 2, to: pen)
        for gx in 0..<4 { q(x - 7 + CGFloat(gx) * 4.2, y + 9, 1.4, 14, "161618") }   // the grate bars in front of the fire
        let fl = SKSpriteNode(texture: softTex); fl.size = CGSize(width: 70, height: 10); fl.color = hex("ff9a40"); fl.colorBlendFactor = 1; fl.blendMode = .add; fl.alpha = 0.55; fl.position = CGPoint(x: x, y: y + 1); pen.addChild(fl)   // the floor lit in front of it
        fl.run(.repeatForever(.sequence([.fadeAlpha(to: 0.35, duration: 0.2), .fadeAlpha(to: 0.6, duration: 0.3), .fadeAlpha(to: 0.45, duration: 0.15)])))
        for e in 0..<5 { let em = SKSpriteNode(color: hex("ffb050"), size: CGSize(width: 1.2, height: 1.2)); em.blendMode = .add; em.alpha = 0; let p0 = CGPoint(x: x - 4 + CGFloat(e) * 2, y: y + 22); em.position = p0; pen.addChild(em)   // sparks out of the door now and then
          let out = SKAction.group([.moveBy(x: CGFloat(seeded(e * 7) - 0.3) * 18, y: 10 + CGFloat(seeded(e)) * 12, duration: 0.9), .sequence([.fadeAlpha(to: 0.9, duration: 0.1), .fadeOut(withDuration: 0.8)])])
          em.run(.repeatForever(.sequence([.wait(forDuration: 1.5 + seeded(e + 3) * 4), out, .move(to: p0, duration: 0)]))) } }
      else { for gx in 0..<4 { q(x - 7 + CGFloat(gx) * 4.2, y + 9, 1.4, 14, "2a2a2e") }; q(x - 6, y + 10, 12, 3, "3a3634"); dot(x - 2, y + 12, 1.2, "5a2a1a", 0.8) }   // cold: grey ash and one ember
      rr(x - 13, y + 36, 11, 7, "4a4e54", 3, "1a1a1c"); q(x - 3, y + 39, 4, 2, "4a4e54")
    case "fridge":
      q(x - 13, y, 4, 2, "1a1a1c"); q(x + 9, y, 4, 2, "1a1a1c"); rr(x - 14, y + 1, 28, 55, "868b8c", 3, "2a2c2e"); q(x - 13, y + 36, 26, 1.5, "44484a"); q(x + 8, y + 40, 2, 11, "c8ccce"); q(x + 8, y + 17, 2, 15, "c8ccce")
      q(x - 9, y + 3, 3, 14, "7a4a30", 0.45); q(x + 2, y + 2, 2, 8, "7a4a30", 0.35); q(x - 9, y + 44, 6, 6, "e0d8b0", 0.85); q(x - 1, y + 46, 5, 5, "b05a4a", 0.8)
      if !full { q(x - 13, y + 38, 26, 17, "1e2224"); q(x - 12, y + 46, 24, 1, "5a5e60"); q(x - 18, y + 38, 5, 17, "9a9ea0") }
    case "wardrobe":
      q(x - 18, y, 4, 3, "2a2018"); q(x + 14, y, 4, 3, "2a2018"); rr(x - 20, y + 2, 40, 56, "4e3e30", 2); q(x - 23, y + 57, 46, 4, "3c2f24")
      woodPanel(x - 17, y + 6, 16, 48, "5c4a3a", 3); woodPanel(x + 1, y + 6, 16, 48, "5c4a3a", 4); q(x - 15, y + 10, 12, 40, "4e3e30", 0.5); q(x + 3, y + 22, 12, 28, "8a9aa4", 0.45); q(x + 3, y + 10, 12, 10, "4e3e30")
      dot(x - 2.5, y + 30, 1.4, "c8a860"); dot(x + 2.5, y + 30, 1.4, "c8a860")
      if !full { q(x - 17, y + 6, 16, 48, "17120e"); q(x - 16, y + 50, 14, 1.5, "8a8474"); q(x - 13, y + 20, 5, 30, "5a6a4a", 0.9); q(x - 6, y + 24, 4, 26, "6a4a3a", 0.9); q(x - 22, y + 5, 5, 50, "5c4a3a") }
    case "attic":
      rr(x - 20, y, 40, 22, "5a4630", 3); woodPanel(x - 19, y + 1, 38, 20, "5a4630", 5); q(x - 20, y + 14, 40, 1.5, "2a2016"); q(x - 13, y, 4, 22, "3a2c1c"); q(x + 9, y, 4, 22, "3a2c1c"); q(x - 2, y + 10, 4, 6, "c8a860")
      if !full { poly([(x - 20, y + 15), (x + 20, y + 15), (x + 17, y + 30), (x - 17, y + 30)], "4a3826"); q(x - 17, y + 15, 34, 2, "17120e") }
    case "bed":
      if !built { ghost(x, y, sp.w, sp.h); break }
      q(x - 36, y, 3, 34, "3a3a40"); q(x + 33, y, 3, 22, "3a3a40"); q(x - 36, y + 26, 3, 1, "6a6a72"); q(x - 36, y + 20, 3, 1, "6a6a72"); q(x - 34, y + 8, 68, 3, "3a3a40")
      rr(x - 33, y + 11, 66, 8, "8a8478", 3); rr(x - 31, y + 17, 17, 7, "c8c2b4", 3); cloth(rr(x - 10, y + 12, 43, 10, "4f5f70", 3), "quilt", "4f5f70", 7); q(x - 9, y + 17, 41, 1, "3a4858"); q(x + 4, y + 13, 1, 8, "3a4858")
    case "radio":
      if !built { ghost(x, y, sp.w, sp.h); break }
      q(x - 13, y, 2, 18, "3a2e22"); q(x + 11, y, 2, 18, "3a2e22"); q(x - 16, y + 18, 32, 3, "5a4630"); q(x - 15, y + 21, 4, 5, "22262a")
      rr(x - 9, y + 21, 22, 13, "3c3a34", 2); for l in 0..<4 { q(x - 6, y + 24 + CGFloat(l) * 2, 9, 1, "1a1916") }; dot(x + 8, y + 28, 2.4, "c8a860"); tilt(x + 11, y + 44, 1, 22, "8a8e94", -0.12)
    default:
      if built { rr(x - sp.w / 2, y, sp.w, sp.h, sp.col, 3) } else { ghost(x, y, sp.w, sp.h) }
    } }

  // ----- what is in front of the rooms: the floors between them, the wall that parts them, the ladder, and what holds a flame
  func houseFront(_ g: Game) { let x0 = hx, ww = hw
    for f in 0..<3 { let y = fy(f)   // the floors: a concrete slab below, boards on joists above, the joist ends showing under each ceiling
      if f == 0 { wall(x0, y, ww, 5, "concrete", "2a2826", 3, edges: 0, ao: 0) } else { wall(x0, y - 3, ww, 8, "boards", "3e2e1f", 40 + f, edges: 0, ao: 0); q(x0, y + 4, ww, 1, "8a6a48", 0.25) }
      q(x0, y + 4, ww, 1, "000000", 0.5)
      if f > 0 { var xx = x0 + 23; while xx < x0 + ww - 8 { q(xx - 3, y - 9, 6, 6, "2a1f15"); q(xx - 3, y - 9, 6, 1, "000000", 0.45); q(xx - 3, y - 4, 6, 1, "5a4632", 0.4); xx += 46 } } }
    q(x0 - 2, fy(3) - 4, ww + 4, 5, "1c1611"); var rx = x0 + 23; while rx < x0 + ww - 8 { q(rx - 3, fy(3) - 10, 6, 6, "2a1f15"); rx += 46 }
    for f in 1..<3 { let y = fy(f) + 5, sx = x0 + ww * 0.585; q(sx - 3, y + 64, 6, fh - 69, "241c17"); q(sx - 4, y, 2, 64, "34281f"); q(sx + 2, y, 2, 64, "34281f"); q(sx - 5, y + 62, 10, 3, "34281f")
      // the door between the rooms, stood open into the far room: its leaf seen edge-on and swung back, a hinge, a handle, the frame's moulding
      soft(sx + 12, y + 1, 26, 6, .black, 0.45); soft(sx + 20, y + 32, 14, 60, .black, 0.25)   // the open door's shadow on the floor and the wall behind it
      poly([(sx + 3, y), (sx + 15, y + 3), (sx + 15, y + 59), (sx + 3, y + 62)], f == 1 ? "4a3626" : "3e3a44"); poly([(sx + 5, y + 6), (sx + 13, y + 8), (sx + 13, y + 28), (sx + 5, y + 28)], "000000", 0.2); poly([(sx + 5, y + 34), (sx + 13, y + 34), (sx + 13, y + 54), (sx + 5, y + 56)], "000000", 0.2)
      dot(sx + 13, y + 31, 1.3, "c8a860"); q(sx + 2.5, y + 12, 1.5, 4, "8a8474"); q(sx + 2.5, y + 48, 1.5, 4, "8a8474"); q(sx - 6, y + 65, 12, 1, "6a5038", 0.6); q(sx - 5, y, 1, 62, "6a5038", 0.4) }
    drawStairs()
    for f in 0..<1 { let lx = x0 + ww * 0.53
      q(lx - 6, fy(f) + 2, 3, fh, "000000", 0.28); q(lx + 10, fy(f) + 2, 3, fh, "000000", 0.28)   // its shadow on the wall, a little up and to the right
      var y = fy(f) + 14; while y < fy(f + 1) { q(lx - 6, y - 3, 18, 2, "000000", 0.25); cyl(lx - 8, y - 0.5, 17, 2.6, "7a6a50", vertical: false); y += 13 }
      cyl(lx - 10, fy(f) + 5, 3.4, fh, "7a6a50"); cyl(lx + 6.6, fy(f) + 5, 3.4, fh, "6e5e46") }
    for (k, lp) in LAMPS.enumerated() { let px = x0 + ww * lp.1, y = fy(lp.0) + 5
      if k == 0 { hung(px - 5, y + 20, 10, 9, 1.5); box3(px - 5, y + 26.5, 10, 2, 3, "3a2e22"); q(px - 1, y + 20, 2, 7, "3a2e22"); cyl(px - 4, y + 28.5, 8, 2, "a89a70", vertical: false); cyl(px - 1.5, y + 30.5, 3, 8.5, "e8e0c8"); q(px + 0.5, y + 33, 1, 4, "f4ecd8", 0.8) }   // a candle on a wall bracket: its brass dish, a run of wax down one side
      else if k == 1 {   // a hurricane lantern on a hook: the chain, the brass cap and handle, the glass globe with a shine, the fount below
        var cy = y + 76; while cy < fy(2) - 2 { q(px - 0.8, cy, 1.6, 2.2, "5a4a32"); cy += 3 }
        let hd = SKShapeNode(path: { let p = CGMutablePath(); p.addArc(center: CGPoint(x: px, y: y + 72), radius: 5, startAngle: 0, endAngle: .pi, clockwise: false); return p }()); hd.strokeColor = hex("8a6a3a"); hd.lineWidth = 1; hd.fillColor = .clear; pen.addChild(hd)
        poly([(px - 5, y + 70), (px + 5, y + 70), (px + 3, y + 73), (px - 3, y + 73)], "8a6a3a"); q(px - 5.5, y + 69, 11, 1.6, "6a5028")
        let gl = SKShapeNode(ellipseOf: CGSize(width: 10, height: 13)); gl.fillColor = hex("e8d8b0", 0.2); gl.strokeColor = hex("c8b890", 0.5); gl.lineWidth = 0.6; gl.position = CGPoint(x: px, y: y + 62.5); pen.addChild(gl)
        q(px - 3, y + 60, 1, 6, "ffffff", 0.35); q(px - 5, y + 57, 1, 12, "6a5028"); q(px + 4, y + 57, 1, 12, "6a5028")
        rr(px - 6, y + 52, 12, 5, "8a6a3a", 2, "4a3418"); q(px - 4, y + 53.5, 8, 1, "c8a060", 0.6) }
      else { standShadow(px, y, 18, 22); box3(px - 9, y, 18, 14, 6, "5a452e"); q(px - 9, y + 9, 18, 1, "3a2c1c"); cyl(px - 2.5, y + 14, 5, 8, "3a5a40"); cyl(px - 1.2, y + 22, 2.4, 6, "e8e0c8"); q(px - 2.8, y + 17, 1, 4, "ffffff", 0.3) } } }   // a candle stuck in a bottle on a crate

  // ----- light: the dark comes down over the rooms and the people in them, and flames push it back
  func lighting(_ g: Game) { let x0 = hx, ww = hw, h = g.s.hour
    if g.homeTier > 0 { let tint = ["", "8a2a1e", "6a4a2a", "4a6a7a", "6a6a6a"][min(4, g.homeTier)]; q(x0, fy(0), ww, fh * 3, tint, 0.07); text(SHELTERS[min(SHELTERS.count - 1, g.homeTier)].name.uppercased(), x0 + ww / 2, fy(3) + 40, 10, hex("c8b898", 0.55), font: FONTB, to: pen) }   // a sturdier place moved into: its own cast to the walls, its name over the roof
    var dark: CGFloat = 0
    if h < 5.5 || h > 19 || mode == .raid { dark = 0.46 } else if h < 7.5 { dark = 0.46 * CGFloat((7.5 - h) / 2) } else if h > 17 { dark = 0.46 * CGFloat((h - 17) / 2) }
    if (h > 16.5 && h < 19.5) || (h > 5 && h < 8) { let k2 = h > 12 ? CGFloat(1 - abs(h - 18) / 1.5) : CGFloat(1 - abs(h - 6.5) / 1.5)   // the low sun colours the rooms: amber before dark, rose at first light
      let tint = SKSpriteNode(color: hex(h > 12 ? "ff9040" : "ff9a8a"), size: CGSize(width: ww, height: fh * 3)); tint.anchorPoint = .zero; tint.position = CGPoint(x: x0, y: fy(0)); tint.blendMode = .add; tint.alpha = max(0, k2) * 0.09; pen.addChild(tint) }
    if dark > 0.02 { q(x0, fy(0), ww, fh * 3, "04050a", dark) }
    FIG_SHADE = 1 - dark * 0.85   // the people darken with the rooms at night
    if dark > 0.12 {
      for (k, lp) in LAMPS.enumerated() { let px = x0 + ww * lp.1, py = fy(lp.0) + 5 + lp.2
        flame(px, py, 4.5, 8, "ffc860", k, to: pen)
        let gl = SKSpriteNode(texture: glowTex); gl.size = CGSize(width: fh * 2.6, height: fh * 2.6); gl.blendMode = .add; gl.position = CGPoint(x: px, y: py + 4); pen.addChild(gl)
        gl.run(.repeatForever(.sequence([.fadeAlpha(to: 0.72, duration: 0.3 + Double(k) * 0.07), .fadeAlpha(to: 1, duration: 0.42)])))
        // now and then a draught catches a flame: it gutters almost out, and the room goes dark around it for a moment
        let holder = SKNode(); gl.removeFromParent(); holder.addChild(gl); pen.addChild(holder)   // the flicker is on the glow; the gutter dims the holder around it
        holder.run(.repeatForever(.sequence([.wait(forDuration: 9 + Double(k) * 5, withRange: 10), .fadeAlpha(to: 0.2, duration: 0.08), .wait(forDuration: 0.5), .fadeAlpha(to: 1, duration: 0.3)])))
        let pool = SKSpriteNode(texture: softTex); pool.size = CGSize(width: fh * 2.2, height: 14); pool.color = hex("ffb860"); pool.colorBlendFactor = 1; pool.blendMode = .add; pool.alpha = 0.5; pool.position = CGPoint(x: px, y: fy(lp.0) + 6); holder.addChild(pool)   // the light lying on the floor below it
        let wash = SKSpriteNode(texture: softTex); wash.size = CGSize(width: fh * 1.5, height: fh * 0.95); wash.color = hex("ffc070"); wash.colorBlendFactor = 1; wash.blendMode = .add; wash.alpha = 0.32; wash.position = CGPoint(x: px, y: py + 6); holder.addChild(wash)
        for m in 0..<3 { let mo = SKSpriteNode(color: hex("ffe0b0"), size: CGSize(width: 1, height: 1)); mo.blendMode = .add; mo.alpha = 0.6; let p0 = CGPoint(x: px - 14 + CGFloat(m) * 12, y: py - 10 + CGFloat(m % 2) * 14); mo.position = p0; holder.addChild(mo); mo.run(.repeatForever(.sequence([.moveBy(x: CGFloat(m) * 3 - 3, y: 8, duration: 3 + Double(m)), .moveBy(x: CGFloat(3 - m * 3), y: -8, duration: 3 + Double(m))]))) } }   // and warm on the wall behind, dust turning in it
      if g.s.flags["need_candles"] == 2 { for (f, u) in [(1, 0.2), (1, 0.82), (2, 0.66), (0, 0.3)] as [(Int, CGFloat)] { let cx = x0 + ww * u, cy = fy(f) + 5 + 8; q(cx - 3, fy(f) + 5, 6, 1.4, "8a8478"); q(cx - 1.2, cy - 7, 2.4, 7, "e8e0c8"); flame(cx, cy, 3, 5, "ffc860", f + Int(u * 10), to: pen); let cg = SKSpriteNode(texture: glowTex); cg.size = CGSize(width: fh * 1.2, height: fh * 1.2); cg.blendMode = .add; cg.alpha = 0.55; cg.position = CGPoint(x: cx, y: cy + 3); pen.addChild(cg) } }   // a candle in every room
      // moonlight, cold, through each window and across the floor
      if g.s.weather != "storm" { for f in 1..<3 { for wx in [0.27, 0.9] { let cx = x0 + ww * CGFloat(wx), cy = fy(f) + fh * 0.5 + 12, m = SKSpriteNode(texture: softTex); m.size = CGSize(width: 30, height: fh * 1.2); m.color = hex("8aa8d8"); m.colorBlendFactor = 1; m.blendMode = .add; m.alpha = 0.16
          m.anchorPoint = CGPoint(x: 0.5, y: 1); m.position = CGPoint(x: cx, y: cy); m.zRotation = wx < 0.5 ? 0.55 : -0.55; pen.addChild(m) } } }
    } else {
      for f in 1..<3 { for wx in [0.27, 0.9] { soft(x0 + ww * CGFloat(wx), fy(f) + fh * 0.55, 130, 110, .white, 0.16) } }
      if (h >= 6.5 && h < 10 || h > 15.5 && h < 18.5) && g.s.weather == "clear" {   // low sun through the glass: a shaft of light with dust in it, across the floor
        let morning = h < 12, warm = hex(g.s.camp == "heat" ? "ffd890" : (morning ? "fff0d0" : "ffc890"))
        for f in 1..<3 { for wx in [0.27, 0.9] { let cx = x0 + ww * CGFloat(wx), cy = fy(f) + fh * 0.5 + 12, sh = SKSpriteNode(texture: softTex); sh.size = CGSize(width: 34, height: fh * 1.4); sh.color = warm; sh.colorBlendFactor = 1; sh.blendMode = .add; sh.alpha = 0.22
            sh.anchorPoint = CGPoint(x: 0.5, y: 1); sh.position = CGPoint(x: cx, y: cy); sh.zRotation = morning ? 0.75 : -0.75; pen.addChild(sh)
            for d in 0..<4 { let m = SKShapeNode(circleOfRadius: 0.8); m.fillColor = hex("fff4e0", 0.7); m.strokeColor = .clear; m.blendMode = .add; let p0 = CGPoint(x: cx + (morning ? 1 : -1) * CGFloat(8 + d * 9), y: cy - CGFloat(10 + d * 9)); m.position = p0; pen.addChild(m)
              m.run(.repeatForever(.sequence([.moveBy(x: 4, y: 5, duration: 2.5 + Double(d) * 0.4), .moveBy(x: -4, y: -5, duration: 2.5 + Double(d) * 0.4)]))) } } } }
      if h >= 10 && h <= 15.5 && g.s.weather != "storm" && g.s.weather != "fog" {   // the middle of the day: the windows bright, the light falling steeply in and lying on the boards under them
        let clear = g.s.weather == "clear", day = hex(g.s.camp == "heat" ? "ffe0a0" : "f0f5ff")
        func lightAt(_ x: CGFloat, _ y: CGFloat, _ w: CGFloat, _ hh: CGFloat, _ a: CGFloat, _ rot: CGFloat = 0, top: Bool = false) { let s = SKSpriteNode(texture: softTex); s.size = CGSize(width: w, height: hh); s.color = day; s.colorBlendFactor = 1; s.blendMode = .add; s.alpha = a * (clear ? 1 : 0.5); if top { s.anchorPoint = CGPoint(x: 0.5, y: 1) }; s.position = CGPoint(x: x, y: y); s.zRotation = rot; pen.addChild(s) }
        for f in 1..<3 { for wx in [0.27, 0.9] { let cx = x0 + ww * CGFloat(wx), cy = fy(f) + fh * 0.5 + 12
            lightAt(cx, cy + 4, 76, 70, 0.6); lightAt(cx, cy, 58, fh * 1.15, 0.4, 0.3, top: true); lightAt(cx + 18, fy(f) + 4, 110, 14, 0.42)
            for d in 0..<5 { let m = SKShapeNode(circleOfRadius: 0.7); m.fillColor = hex("ffffff", 0.75); m.strokeColor = .clear; m.blendMode = .add; let p0 = CGPoint(x: cx + CGFloat(d * 5) - 4, y: cy - CGFloat(8 + d * 8)); m.position = p0; m.alpha = 0; pen.addChild(m)   // dust turning in the beam
              let dur = 3.2 + Double(d) * 0.7; m.run(.sequence([.wait(forDuration: Double(d) * 0.6), .repeatForever(.sequence([.fadeAlpha(to: 0.8, duration: 0.5), .moveBy(x: 5, y: -7, duration: dur), .fadeOut(withDuration: 0.5), .move(to: p0, duration: 0)]))])) } } } }   // the soft picture is only half bright at its middle, so these are set high
    }
    if g.s.built.contains("stove") && g.s.fire > 0, let sp = SPOTS.first(where: { $0.id == "stove" }) {
      let gl = SKSpriteNode(texture: glowTex); gl.size = CGSize(width: fh * 2.2, height: fh * 2.2); gl.blendMode = .add; gl.position = CGPoint(x: x0 + ww * sp.x, y: fy(sp.floor) + 20); pen.addChild(gl)
      gl.run(.repeatForever(.sequence([.fadeAlpha(to: 0.6, duration: 0.25), .fadeAlpha(to: 1, duration: 0.36), .fadeAlpha(to: 0.8, duration: 0.2)])))
      let sx = x0 + ww * sp.x, pool = SKSpriteNode(texture: softTex); pool.size = CGSize(width: fh * 1.6, height: 12); pool.color = hex("ff8a30"); pool.colorBlendFactor = 1; pool.blendMode = .add; pool.alpha = 0.45; pool.position = CGPoint(x: sx, y: fy(sp.floor) + 6); pen.addChild(pool); pool.run(.repeatForever(.sequence([.fadeAlpha(to: 0.3, duration: 0.3), .fadeAlpha(to: 0.5, duration: 0.4)])))   // the firelight on the floor in front of it
      for e in 0..<2 { let em = SKSpriteNode(color: hex("ffb050"), size: CGSize(width: 1.2, height: 1.2)); em.blendMode = .add; em.alpha = 0; let p0 = CGPoint(x: sx + CGFloat(e) * 4 - 2, y: fy(sp.floor) + 14); em.position = p0; pen.addChild(em)   // now and then a spark out of the door
        em.run(.sequence([.wait(forDuration: Double(e) * 2.3), .repeatForever(.sequence([.move(to: p0, duration: 0), .fadeAlpha(to: 1, duration: 0.05), .group([.moveBy(x: CGFloat(e) * 10 - 5, y: 14, duration: 0.7), .fadeOut(withDuration: 0.7)]), .wait(forDuration: 3.5)]))])) } } }
}
