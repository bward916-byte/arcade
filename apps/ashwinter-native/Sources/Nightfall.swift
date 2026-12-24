import SpriteKit
import UIKit

// The two screens that close a day and open the next, and the way into them. Night does not snap shut: the house goes dark, the moon
// comes up, and the plan for the night comes in over it. Both screens have a picture across the top (the night sky over the roofs, the
// sun coming up over them), people shown as cards with their faces and how they are, and a morning report that arrives a line at a time.
extension GameScene {
  // The frame both screens share: the dimmed house behind, a worn panel, and a band for the picture across its top.
  // Returns the space under the band, and the band to draw the picture into (0,0 at its bottom left).
  func scenePanel(_ bandH: CGFloat) -> (CGRect, SKNode) {
    box(0, 0, W, H, fill: UIColor(white: 0, alpha: 0.66)); let x = max(safeL, 14) + 6, w = W - x - max(safeR, 14) - 6, y: CGFloat = max(safeB, 8) + 4, h = H - y - 8
    let psh = SKSpriteNode(texture: softTex); psh.size = CGSize(width: w + 40, height: h + 30); psh.color = .black; psh.colorBlendFactor = 1; psh.alpha = 0.7; psh.position = CGPoint(x: x + w / 2 + 4, y: y + h / 2 - 6); ui.addChild(psh)
    let pb = box(x, y, w, h, fill: PANEL, stroke: LINE, r: 10); pb.fillTexture = surfaceTex("concrete", "1a1c20", ceil(w), ceil(h), 90, edges: 3, ao: 0.35); pb.fillColor = .white
    let band = SKCropNode(), mask = SKNode(), top = SKShapeNode(rect: CGRect(x: 0, y: 0, width: w - 4, height: bandH), cornerRadius: 8), low = SKSpriteNode(color: .white, size: CGSize(width: w - 4, height: bandH / 2))
    top.fillColor = .white; top.strokeColor = .clear; low.anchorPoint = .zero; mask.addChild(top); mask.addChild(low); band.maskNode = mask   // round at the top corners only
    band.position = CGPoint(x: x + 2, y: y + h - 2 - bandH); ui.addChild(band)
    box(x + 2, y + h - 3 - bandH, w - 4, 1.5, fill: hex("c8b898", 0.3))
    return (CGRect(x: x, y: y, width: w, height: h - bandH - 3), band) }

  // Roofs against the sky, with a light in a window here and there.
  func bandRoofs(_ bw: CGFloat, _ seed: Int, _ col: String, lit: Bool, far: String = "") {
    if far != "" { let f = SKSpriteNode(texture: roofsTex(bw, seed + 40)); f.anchorPoint = .zero; f.size = CGSize(width: bw, height: 64 * 1.3); f.color = hex(far); f.colorBlendFactor = 1; pen.addChild(f) }   // the streets behind, paler through the air
    let s = SKSpriteNode(texture: roofsTex(bw, seed)); s.anchorPoint = .zero; s.size = CGSize(width: bw, height: 64); s.color = hex(col); s.colorBlendFactor = 1; pen.addChild(s)
    if lit { for i in 0..<Int(bw / 22) where seeded(seed + i * 5) < 0.5 { q(CGFloat(seeded(seed + i * 9)) * bw, 2 + CGFloat(seeded(seed + i * 4)) * 5, 2.2, 2.6, "d8a050", 0.85) } } }

  // The night sky over the street: stars that flicker, the moon with its glow, a cloud going over, the roofs below.
  func nightBand(_ g: Game, _ bw: CGFloat, _ bh: CGFloat, _ band: SKNode) {
    skyFill(bw, bh, ["222c4c", "172038", "0f1628", "080c18"])
    let tintSky: [String: (String, CGFloat, CGFloat)] = ["storm": ("4affa0", 0.62, 0.16), "heat": ("ff7a30", 0.1, 0.22), "impact": ("c84a30", 0.2, 0.16), "ash": ("8a4a30", 0.1, 0.12)]   // each end of the world in the night sky: the aurora over Solar Storm, a fire far off in the heat, dust lit red after the impact, the cities still smouldering under the ash
    if let (c, yy, a) = tintSky[g.s.camp] { for k in 0..<2 { let gl = SKSpriteNode(texture: softTex); gl.size = CGSize(width: bw * (0.5 + 0.3 * CGFloat(k)), height: bh * (g.s.camp == "storm" ? 0.3 : 0.6)); gl.color = hex(c); gl.colorBlendFactor = 1; gl.blendMode = .add; gl.alpha = a; gl.position = CGPoint(x: bw * (0.3 + 0.4 * CGFloat(k)), y: bh * yy); band.addChild(gl); if !shotMode && g.s.camp == "storm" { gl.run(.repeatForever(.sequence([.fadeAlpha(to: a * 0.4, duration: 3 + Double(k)), .fadeAlpha(to: a, duration: 3 + Double(k))]))) } } }
    if g.s.camp == "outbreak" { let beam = SKSpriteNode(texture: softTex); beam.size = CGSize(width: 26, height: bh * 1.4); beam.color = hex("e8f0ff"); beam.colorBlendFactor = 1; beam.blendMode = .add; beam.alpha = 0.14; beam.anchorPoint = CGPoint(x: 0.5, y: 0); beam.position = CGPoint(x: bw * 0.7, y: 0); beam.zRotation = 0.4; band.addChild(beam); if !shotMode { beam.run(.repeatForever(.sequence([.rotate(toAngle: -0.4, duration: 9), .rotate(toAngle: 0.4, duration: 9)]))) } }   // the army's searchlight sweeping over the sealed roads
    if g.s.camp == "impact" && !shotMode { let st = SKSpriteNode(texture: softTex); st.size = CGSize(width: 40, height: 1.6); st.color = hex("ffd0a0"); st.colorBlendFactor = 1; st.blendMode = .add; st.alpha = 0; st.zRotation = -0.35; band.addChild(st); st.run(.repeatForever(.sequence([.wait(forDuration: 5, withRange: 6), .run { [weak st] in st?.position = CGPoint(x: bw * CGFloat(0.2 + seeded(Int.random(in: 0...99)) * 0.6), y: bh * 0.9) }, .fadeAlpha(to: 0.8, duration: 0.05), .group([.moveBy(x: 70, y: -26, duration: 0.5), .sequence([.wait(forDuration: 0.3), .fadeOut(withDuration: 0.2)])])]))) }   // after the impact the sky still sheds bits of it: a streak now and then
    if g.s.weather == "storm" && g.s.camp != "heat" && !shotMode { let fl = SKSpriteNode(color: hex("c8d8ff"), size: CGSize(width: bw, height: bh)); fl.anchorPoint = .zero; fl.alpha = 0; fl.blendMode = .add; band.addChild(fl); fl.run(.repeatForever(.sequence([.wait(forDuration: 7, withRange: 8), .fadeAlpha(to: 0.28, duration: 0.04), .fadeAlpha(to: 0.05, duration: 0.08), .fadeAlpha(to: 0.2, duration: 0.04), .fadeOut(withDuration: 0.4)]))) }   // a storm night: the sky goes white now and then
    for i in 0..<46 { let s = q(CGFloat(seeded(i * 7 + g.s.day)) * bw, bh * (0.3 + 0.7 * CGFloat(seeded(i * 3 + 1))), i % 5 == 0 ? 1.6 : 1, i % 5 == 0 ? 1.6 : 1, "e8eef8", 0.35 + 0.5 * CGFloat(seeded(i + 2)))
      if i % 3 == 0 && !shotMode { s.run(.repeatForever(.sequence([.fadeAlpha(to: 0.15, duration: 0.8 + seeded(i) * 1.6), .fadeAlpha(to: 0.9, duration: 0.8 + seeded(i + 4) * 1.6)]))) } }
    let mx = bw * 0.8, my = bh * 0.62, ash = g.s.camp == "ash"
    moonAt(mx, my, 11, to: band, dim: ash ? 0.4 : 1, part: true)
    let cloud = cloudAt(bw * 0.45, bh * 0.72, 150, g.s.day, to: band, tint: "36406a", a: 0.7)
    if !shotMode { cloud.run(.repeatForever(.sequence([.moveTo(x: bw + 100, duration: 60), .moveTo(x: -120, duration: 0)]))) }
    bandRoofs(bw, 3 + g.s.day, "05060a", lit: true, far: "121830")
    let hx0 = bw * 0.36; q(hx0 - 20, 0, 40, 26, "05060a"); poly([(hx0 - 24, 26), (hx0, 37), (hx0 + 24, 26)], "05060a"); q(hx0 + 9, 30, 6, 11, "05060a")   // your own house among them
    let guards = g.alive.filter { g.s.survivors[$0].job == "guard" }.count; for (k, wx) in [hx0 - 6, hx0 + 7].enumerated() where guards > k { q(wx - 3, 10, 6, 7, "e0a050"); let wg = SKSpriteNode(texture: glowTex); wg.size = CGSize(width: 34, height: 34); wg.blendMode = .add; wg.alpha = 0.55; wg.position = CGPoint(x: wx, y: 13.5); band.addChild(wg); if !shotMode { wg.run(.repeatForever(.sequence([.fadeAlpha(to: 0.4, duration: 0.5), .fadeAlpha(to: 0.6, duration: 0.7)]))) } }   // a candle in the window for each one keeping watch, its glow round it
    if g.s.weather == "fog" || g.s.weather == "smoke" { for k in 0..<3 { let fg = SKSpriteNode(texture: softTex); fg.size = CGSize(width: bw * 0.9, height: 26); fg.color = hex(g.s.weather == "smoke" ? "5a5048" : "9aa4b4"); fg.colorBlendFactor = 1; fg.alpha = 0.22; fg.position = CGPoint(x: bw * (0.2 + 0.3 * CGFloat(k)), y: 8 + CGFloat(k % 2) * 10); band.addChild(fg); if !shotMode { fg.run(.repeatForever(.sequence([.moveBy(x: 24, y: 0, duration: 9 + Double(k) * 2), .moveBy(x: -24, y: 0, duration: 9 + Double(k) * 2)]))) } } }   // fog lying in the street, over the roofs' feet
    if !shotMode && ["snow", "rain", "storm"].contains(g.s.weather) && g.s.camp != "heat" { let rain = g.s.weather == "rain", ashy = g.s.camp == "ash"; for k in 0..<(rain ? 30 : 22) { let x0 = CGFloat(seeded(k * 5 + 1)) * bw; let f = SKSpriteNode(color: hex(rain ? "8aa0c0" : (ashy ? "9a948e" : "e8eef4")), size: rain ? CGSize(width: 0.8, height: 6) : CGSize(width: 1.6, height: 1.6)); f.alpha = rain ? 0.45 : 0.7; f.position = CGPoint(x: x0, y: bh + 4); band.addChild(f); let d = rain ? 0.6 + seeded(k) * 0.3 : 4 + seeded(k) * 3; f.run(.sequence([.wait(forDuration: seeded(k + 9) * d), .repeatForever(.sequence([.move(to: CGPoint(x: x0, y: bh + 4), duration: 0), .moveBy(x: rain ? -6 : -18, y: -bh - 8, duration: d)]))])) } }   // snow, rain or ash coming down over the street tonight
    if g.s.flags["need_candles"] == 2 { for (k, wx) in [hx0 - 6, hx0 + 7].enumerated() where guards <= k { q(wx - 3, 10, 6, 7, "a87838", 0.8); let wg = SKSpriteNode(texture: glowTex); wg.size = CGSize(width: 22, height: 22); wg.blendMode = .add; wg.alpha = 0.3; wg.position = CGPoint(x: wx, y: 13.5); band.addChild(wg) } }   // with the box of candles found, the windows nobody watches from still hold a small light
    if g.s.fire > 0 || g.s.built.contains("stove") { puffs(hx0 + 12, 41, 3, 26, to: band) }
    if g.s.built.contains("aerial") { q(hx0 - 8, 30, 1.2, 22, "05060a"); q(hx0 - 13, 46, 11, 1, "05060a"); let tl = SKShapeNode(circleOfRadius: 1.3); tl.fillColor = hex("ff3a2a"); tl.strokeColor = .clear; tl.position = CGPoint(x: hx0 - 7.4, y: 53); band.addChild(tl); if !shotMode { tl.run(.repeatForever(.sequence([.fadeAlpha(to: 0.15, duration: 0.8), .fadeAlpha(to: 1, duration: 0.2)]))) } }   // the aerial on your own roof, its light
    if g.s.camp != "heat" && (g.outdoorTemp(23) < 0 || g.s.weather == "snow") { q(0, 0, bw, 2.5, "c8d0d8", 0.55) } }

  // First light over the same roofs: the sky going from night to the colour of the day, the sun up with its rays, crows going over.
  func dawnBand(_ g: Game, _ bw: CGFloat, _ bh: CGFloat, _ band: SKNode) {
    let clear = g.s.weather == "clear" || g.s.camp == "heat", warm = g.s.camp == "heat" ? "c86a30" : (g.s.weather == "clear" ? "a45a34" : "5a4a48")
    skyFill(bw, bh, [warm, warm, "6a4a50", "3e3a50", "262c44", "1a2236"])
    let sx = bw * 0.7; if clear { for k in 0..<9 { tilt(sx, 2, 3, bh * 2.2, "ffd8a0", CGFloat(k - 4) * 0.3, 0.1) } }
    soft(sx, 4, 300, 120, hex("ffb060"), clear ? 0.95 : 0.45); sunAt(sx, 3, 14, to: band, tint: "ffe6b0").alpha = clear ? 1 : 0.5
    for k in 0..<3 { let c = cloudAt(bw * (0.16 + 0.3 * CGFloat(k)), bh * (0.62 + 0.12 * CGFloat(k % 2)), 120 + 30 * CGFloat(k), k + g.s.day, to: band, tint: clear ? "e09a78" : "5a5660", a: 0.7)   // cloud lit from under by the sun coming up
      if !shotMode { c.run(.repeatForever(.sequence([.moveBy(x: 30, y: 0, duration: 40), .moveBy(x: -30, y: 0, duration: 40)]))) } }
    for i in 0..<10 { q(CGFloat(seeded(i * 7 + g.s.day)) * bw * 0.5, bh * (0.6 + 0.4 * CGFloat(seeded(i * 3 + 1))), 1, 1, "e8eef8", 0.3) }   // the last stars, on the side the sun has not reached
    bandRoofs(bw, 3 + g.s.day, "0a0a0c", lit: false, far: clear ? "4a2e30" : "2a282e")
    if clear { let mist = SKSpriteNode(texture: softTex); mist.size = CGSize(width: bw * 1.2, height: 26); mist.color = hex("ffc890"); mist.colorBlendFactor = 1; mist.blendMode = .add; mist.alpha = 0.16; mist.position = CGPoint(x: sx, y: 10); band.addChild(mist) }   // morning mist lying in the streets, lit by the low sun
    if g.s.weather == "fog" || g.s.weather == "smoke" { for k in 0..<3 { let fg = SKSpriteNode(texture: softTex); fg.size = CGSize(width: bw * 0.9, height: 30); fg.color = hex(g.s.weather == "smoke" ? "5a5048" : "c8c4c0"); fg.colorBlendFactor = 1; fg.alpha = 0.26; fg.position = CGPoint(x: bw * (0.2 + 0.3 * CGFloat(k)), y: 10 + CGFloat(k % 2) * 12); band.addChild(fg) } }   // a grey morning: fog still lying in the street
    if !shotMode && (g.s.weather == "snow" || (g.s.weather == "storm" && g.s.camp == "ash")) { for k in 0..<16 { let x0 = CGFloat(seeded(k * 5 + 3)) * bw; let f = SKSpriteNode(color: hex(g.s.camp == "ash" ? "9a948e" : "e8eef4"), size: CGSize(width: 1.6, height: 1.6)); f.alpha = 0.7; f.position = CGPoint(x: x0, y: bh + 4); band.addChild(f); let d = 5 + seeded(k) * 3; f.run(.sequence([.wait(forDuration: seeded(k + 9) * d), .repeatForever(.sequence([.move(to: CGPoint(x: x0, y: bh + 4), duration: 0), .moveBy(x: -16, y: -bh - 8, duration: d)]))])) } }   // still snowing, or still falling ash, as the light comes
    let hx0 = bw * 0.36; q(hx0 - 20, 0, 40, 26, "0a0a0c"); poly([(hx0 - 24, 26), (hx0, 37), (hx0 + 24, 26)], "0a0a0c"); q(hx0 + 9, 30, 6, 11, "0a0a0c"); q(hx0 - 9, 10, 6, 7, g.s.fire > 0 ? "e0a050" : "1a1a1e"); if g.s.fire > 0 { let wg = SKSpriteNode(texture: glowTex); wg.size = CGSize(width: 30, height: 30); wg.blendMode = .add; wg.alpha = 0.45; wg.position = CGPoint(x: hx0 - 6, y: 13.5); band.addChild(wg) }   // the stove still going inside
    if g.s.fire > 0 || g.s.built.contains("stove") { puffs(hx0 + 12, 41, 3, 26, to: band) }
    if g.s.camp != "heat" && (g.outdoorTemp(6) < 0 || g.s.weather == "snow") { q(0, 0, bw, 2.5, "c8d0d8", 0.6); let fr = SKSpriteNode(texture: vignetteTex()); fr.anchorPoint = .zero; fr.size = CGSize(width: bw, height: bh); fr.color = hex("dce8f4"); fr.colorBlendFactor = 1; fr.alpha = 0.35; band.addChild(fr) }   // frost round the edges, as if looking out through a cold pane
    if shotMode { return }
    for c in 0..<3 { let cr = SKShapeNode(path: { let p = CGMutablePath(); p.move(to: CGPoint(x: -4, y: 1)); p.addLine(to: CGPoint(x: 0, y: 0)); p.addLine(to: CGPoint(x: 4, y: 1)); return p }()); cr.strokeColor = hex("0a0a0c"); cr.lineWidth = 1.2
      cr.position = CGPoint(x: -10 - CGFloat(c) * 14, y: bh * 0.62 + CGFloat(c) * 6); band.addChild(cr); cr.run(.repeatForever(.sequence([.moveTo(x: bw + 20, duration: 16 + Double(c) * 2), .moveTo(x: -20, duration: 0)])))
      cr.run(.repeatForever(.sequence([.scaleY(to: -0.6, duration: 0.25), .scaleY(to: 1, duration: 0.25)]))) } }

  // The words on a band: the name of the hour large, what it is about under it.
  func bandTitle(_ band: SKNode, _ bh: CGFloat, _ title: String, _ sub: String) {
    text(title, 19.5, bh * 0.6 - 1.5, 30, hex("000000", 0.6), align: .left, font: FONTB, to: band); text(title, 18, bh * 0.6, 30, hex("f4eee0"), align: .left, font: FONTB, to: band)   // its shadow first, then the word
    text(sub, 19.5, bh * 0.25 - 1, 12.5, hex("000000", 0.6), align: .left, font: FONTR, to: band); text(sub, 19, bh * 0.25, 12.5, hex("e0dacc"), align: .left, font: FONTR, to: band) }

  // How someone is, as three short bars: health, food, rest.
  func miniBars(_ v: Survivor, _ x: CGFloat, _ y: CGFloat, _ w: CGFloat, to parent: SKNode) {
    for (k, pair) in [(v.health, "c96a5a"), (v.hunger, "d0a850"), (v.fatigue, "6a94c8")].enumerated() { let yy = y - CGFloat(k) * 5.5
      box(x, yy, w, 3, fill: hex("000000", 0.5), r: 1.5, to: parent); let bw0 = max(2, w * CGFloat(min(100, max(0, pair.0)) / 100)); box(x, yy, bw0, 3, fill: hex(pair.1), r: 1.5, to: parent); box(x + 0.5, yy + 1.9, max(1, bw0 - 1), 0.8, fill: hex("ffffff", 0.3), to: parent) } }   // each bar lit along its top
  func statusColor(_ st: String) -> UIColor { return st == "fine" ? DIM : (["badly hurt", "starving", "fever", "radiation", "exhausted", "dead", "freezing"].contains(st) ? RED : GOLD) }

  // ----- the night's plan
  func drawPlan() { guard let g = game else { return }; pen = ui
    let bandH: CGFloat = min(72, H * 0.19), (r, band) = scenePanel(bandH); pen = band; nightBand(g, r.width - 4, bandH, band); bandTitle(band, bandH, "NIGHT", "day \(g.s.day)  ·  who does what tonight"); pen = ui
    let ch0 = g.raidChance(), mood = ch0 > 0.55 ? "gangs close by" : (ch0 > 0.36 ? "the street is uneasy" : "the street is quiet"), mc = ch0 > 0.55 ? RED : (ch0 > 0.36 ? GOLD : hex("9ccc8c"))
    let mw = CGFloat(mood.count) * 5.6, mr = r.width - 4 - 16   // how the street feels tonight, in a chip at the corner of the picture
    box(mr - mw - 24, 3, mw + 34, 20, fill: hex("05070d", 0.72), stroke: hex("ffffff", 0.14), r: 10, to: band); text(mood, mr, 13, 12, mc, align: .right, font: FONT, to: band)
    if g.s.day > 1 && g.alive.allSatisfy({ g.s.survivors[$0].job == "sleep" }) && g.alive.contains(where: { (g.s.flags["lj_\($0)"] ?? 1) > 1 }) {   // the same as last night, in one tap
      button(r.maxX - 22 - mw - 34 - 132, r.maxY + 6, 124, 24, "As last night", icon: "restart", size: 11) { for i in g.alive { let j = g.s.flags["lj_\(i)"] ?? 1, d = (g.s.flags["ld_\(i)"] ?? 0) - 1; if j == 2 { g.s.survivors[i].job = "guard" } else if j == 3, d >= 0, d < g.places.count, g.s.survivors[i].health >= 35, !g.s.survivors[i].sick, g.reachable(g.places[d].id), !(g.s.left[g.places[d].id]?.isEmpty ?? false) { g.s.survivors[i].job = "scav"; g.s.survivors[i].dest = g.places[d].id } }
        let out = g.alive.filter { g.s.survivors[$0].job == "scav" }.compactMap { i in g.place(g.s.survivors[i].dest).map { g.s.survivors[i].name + " to the " + $0.name } }, gd = g.alive.filter { g.s.survivors[$0].job == "guard" }.map { g.s.survivors[$0].name }
        self.say("As last night" + (out.isEmpty ? "" : ": " + out.joined(separator: ", ")) + (gd.isEmpty ? "" : " · " + gd.joined(separator: " and ") + " on guard"), 3.5); self.go(.plan) } }
    let cd = SKShapeNode(circleOfRadius: 3); cd.fillColor = mc; cd.strokeColor = .clear; cd.position = CGPoint(x: mr - mw - 12, y: 13); band.addChild(cd)
    let foot: CGFloat = 52, top = r.maxY - 8, x0 = r.minX + 14, listW = r.width - 28, n = g.alive.count   // one plain list, the full width: a name, how they are, three choices
    let rowH = min(64, (top - r.minY - foot - 26) / CGFloat(max(1, n))); var y = top   // rows as tall as the room allows, with the stores line kept under them
    for i in g.alive { let v = g.s.survivors[i]; y -= rowH; let ch = rowH - 6, ps = min(48, ch - 8), st = g.status(v)
      box(x0, y, listW, ch, fill: hex("0c0e12", 0.78), stroke: hex("ffffff", 0.1), r: 8); box(x0 + 3, y + 6, 3, ch - 12, fill: statusColor(st), r: 1.5)   // a bar down the side in the colour of how they are
      let face = portrait(i, ps); face.position = CGPoint(x: x0 + 8 + ps / 2, y: y + ch / 2); ui.addChild(face)
      let tx = x0 + ps + 16; text(v.name, tx, y + ch / 2 + 9, 15, INK, align: .left); text(st, tx, y + ch / 2 - 7, 11, statusColor(st), align: .left, font: FONTR)
      let bx = tx + 100, bw = (x0 + listW - 8 - bx - 12) / 3, bh = min(46, ch - 8), by = y + (ch - bh) / 2
      var dest = ""; if v.job == "scav", let p = g.place(v.dest) { dest = p.name + (p.id == "relay" ? "" : " · " + ["safe", "quiet", "some risk", "risky", "dangerous", "deadly"][min(5, p.danger)]) }
      jobButton(bx, by, bw, bh, "sleep", "Sleep", "rest", v.job == "sleep") { g.s.survivors[i].job = "sleep"; self.go(.plan) }
      jobButton(bx + bw + 6, by, bw, bh, "guard", "Guard", "watch the house", v.job == "guard") { g.s.survivors[i].job = "guard"; self.go(.plan) }
      jobButton(bx + (bw + 6) * 2, by, bw, bh, "out", "Go out", dest == "" ? "pick a place" : dest, v.job == "scav") { self.planFor = i; self.go(.map) } }
    // what the house has, and how long it lasts, under the people when there is room
    if y - (r.minY + foot) >= 24 { let n0 = max(1, n), fd = g.food, wt = g.s.inv["water"] ?? 0, wd = g.s.inv["wood"] ?? 0, days = fd / n0
      let sy = y - 14; text("STORES", x0 + 4, sy, 10.5, DIM, align: .left, font: FONT)
      let line = "food \(fd)  ·  water \(wt)  ·  wood \(wd)" + ((g.s.inv["fuel"] ?? 0) > 0 ? "  ·  fuel \(g.s.inv["fuel"] ?? 0)" : "") + (g.alive.contains(where: { g.s.survivors[$0].sick }) ? "  ·  medicine \(g.s.inv["meds"] ?? 0)" : ""), warmNeed = g.indoorTemp(2, noFire: true) < 6
      let pics = ["food": "canned", "water": "water", "wood": "wood", "fuel": "fuel", "medicine": "meds"]   // each store as its picture and a number
      var lx0 = x0 + 62; for part in line.components(separatedBy: "  ·  ") { let w = part.components(separatedBy: " "), none = part.hasSuffix(" 0"); let pc = SKNode(); pc.position = CGPoint(x: lx0, y: sy + 1); pc.setScale(0.72); ui.addChild(pc); pen = pc; itemPic(pics[w.first ?? ""] ?? "canned", 0, 0); pen = ui
        let l = text(w.last ?? "", lx0 + 13, sy, 13, none ? RED : INK, align: .left, font: FONTB); lx0 += 13 + l.frame.width + 22 }   // anything run out shows red
      let last = fd == 0 ? "no food in the house" : (days <= 1 ? "food for a day" : "food for \(days) days"), lc = days <= 1 ? RED : (days <= 3 ? GOLD : DIM)
      let nights = wd / 4 + (g.s.inv["fuel"] ?? 0) / 2, burn = !warmNeed ? "" : (wd < 2 && !g.has("fuel") ? "  ·  nothing to burn" : (nights <= 1 ? "  ·  wood for one night" : "  ·  wood for \(nights) nights"))   // a night by the stove takes about four pieces of wood
      let bl = text(burn, x0 + listW - 6, sy, 11.5, (warmNeed && nights <= 1) ? RED : DIM, align: .right, font: FONT); text(last, x0 + listW - 6 - bl.frame.width, sy, 11.5, lc, align: .right, font: FONT) }   // the food and the wood each in their own colour
    // what to know before choosing
    let wx = g.s.weather, tn = Int(g.indoorTemp(2, noFire: true).rounded()), wtr = g.s.inv["water"] ?? 0; var warn = ""
    if let w = g.alive.first(where: { g.s.survivors[$0].job == "scav" && (g.s.survivors[$0].health < 35 || g.s.survivors[$0].sick) }) { warn = g.s.survivors[w].name + (g.s.survivors[w].health < 35 ? " is badly hurt · beaten down out there, they will die" : " is in no state to go out tonight") }
    else if let w = g.alive.first(where: { g.s.survivors[$0].job == "guard" && g.s.survivors[$0].health < 35 }) { warn = g.s.survivors[w].name + " is badly hurt · beaten down on guard, they will die" }
    else if let w = g.alive.first(where: { g.s.survivors[$0].job == "scav" && g.s.survivors[$0].dest != "" && g.s.survivors[$0].fatigue < 20 }) { warn = g.s.survivors[w].name + " is exhausted · slower out there" }
    else if g.s.camp == "ash" && (wx == "snow" || wx == "storm"), let o = g.alive.first(where: { g.s.survivors[$0].job == "scav" && g.s.survivors[$0].dest != "" }), !g.masked(g.s.survivors[o]) { warn = "Ash is falling tonight: " + g.s.survivors[o].name + " has no mask" } else if ch0 > 0.36 && !g.alive.contains(where: { g.s.survivors[$0].job == "guard" }) && g.alive.count > 1 { warn = (ch0 > 0.55 ? "Gangs close by" : "The street is uneasy") + " · nobody is on guard" } else if g.s.camp == "heat" { warn = "Everyone drinks tonight · water \(wtr)" } else if tn < 6 && g.s.built.contains("stove") && ((g.s.inv["wood"] ?? 0) >= 2 || g.has("fuel")) && !g.alive.contains(where: { g.s.survivors[$0].job == "guard" }) { warn = "\(tn)° tonight · nobody up to keep the stove going: set a guard" } else if tn < 6 && g.s.built.contains("stove") && (g.s.inv["wood"] ?? 0) < 2 && !g.has("fuel") { warn = "\(tn)° tonight · no wood: break up something emptied" } else if tn < 6 { warn = "\(tn)° indoors tonight without a fire" } else if let lo = g.alive.first(where: { g.s.survivors[$0].morale <= 8 }), g.alive.count > 1 { warn = g.s.survivors[lo].name + " is near giving up · a fire, a meal, a book" } else if wtr == 0 { warn = "Nothing to drink in the house tonight" } else if g.food < g.alive.count && !g.alive.contains(where: { g.s.survivors[$0].job == "scav" && g.s.survivors[$0].dest != "" }) { warn = "Food for less than a day, and nobody is going out" } else if g.s.camp == "outbreak", let ill = g.alive.first(where: { g.s.survivors[$0].sick && g.s.survivors[$0].job == "sleep" }), g.alive.count > 1 { warn = g.s.survivors[ill].name + " sleeps among you with the fever · on watch they are apart" }
    let late = g.s.hour >= 20, lx = r.minX + 14 + (late ? 0 : 118), rx = r.maxX - 190
    if warn != "" { let fw = min(rx - lx - 4, CGFloat(warn.count) * 6.1 + 50), mid = (lx + rx) / 2   // a warning, in a band of its own colour
      box(mid - fw / 2, r.minY + 11, fw, 30, fill: hex("3a1410", 0.75), stroke: hex("e0705a", 0.55), r: 15)
      let wl = text(warn, mid + 9, r.minY + 26, 12.5, hex("f0a090"), font: FONT); pen = ui; mark(2, mid + 9 - wl.frame.width / 2 - 12, r.minY + 26) }
    let toRelay = g.alive.contains(where: { g.s.survivors[$0].job == "scav" && g.s.survivors[$0].dest == "relay" })
    if warn == "" && g.reachable("relay") { let t = toRelay ? "Tonight someone goes for the Relay Station" : "The Relay Station can be reached tonight", fw = min(rx - lx - 4, CGFloat(t.count) * 6.1 + 50), mid = (lx + rx) / 2   // the way out, in gold, when it is open
      box(mid - fw / 2, r.minY + 11, fw, 30, fill: hex("2a2210", 0.8), stroke: hex("e0b860", 0.6), r: 15); text(t, mid + 9, r.minY + 26, 12.5, GOLD, font: FONT); pen = ui; dot(mid + 9 - CGFloat(t.count) * 3 - 10, r.minY + 26, 3, "e0b860") }
    else if warn == "", let nd = g.activeNeed, let o = g.alive.first(where: { g.s.survivors[$0].job == "scav" && nd.at.contains(g.s.survivors[$0].dest) }), let pl = g.place(g.s.survivors[o].dest) { let t = "Tonight's place has what the house needs: " + nd.name.lowercased(), fw = min(rx - lx - 4, CGFloat(t.count) * 6.1 + 50), mid = (lx + rx) / 2   // what the house needs is where they are going
      box(mid - fw / 2, r.minY + 11, fw, 30, fill: hex("2a2210", 0.8), stroke: hex("e0b860", 0.6), r: 15); text(t, mid + 9, r.minY + 26, 12.5, GOLD, font: FONT); pen = ui; dot(mid + 9 - CGFloat(t.count) * 3 - 10, r.minY + 26, 3, "e0b860") }
    else if warn == "" { barLegend(lx + 24, r.minY + 26) }
    if msgT > 0 && msg.hasPrefix("As last night") { let l = text(msg, (lx + rx) / 2, r.minY + 58, 12.5, INK, font: FONTR); l.zPosition = 2; let bb = box(l.position.x - l.frame.width / 2 - 12, r.minY + 46, l.frame.width + 24, 24, fill: UIColor(white: 0, alpha: 0.85), stroke: hex("c8a860", 0.5), r: 8); bb.zPosition = 1 }   // a word in answer to a tap, over the list
    if !late { button(r.minX + 14, r.minY + 8, 110, 36, "Back to day") { self.go(.home) } }
    button(r.maxX - 176, r.minY + 8, 162, 38, "BEGIN NIGHT", primary: true) { if let i = g.alive.first(where: { g.s.survivors[$0].job == "scav" && g.s.survivors[$0].dest != "" && g.s.survivors[$0].dest != "relay" }) { self.startWalkOut(i); return }; self.nightCard(); g.endDay(nil, live: true); self.afterNight() } }

  // One of the three things a person can do with the night: a picture of it, its name, and where to if they are going out.
  func jobButton(_ x: CGFloat, _ y: CGFloat, _ w: CGFloat, _ h: CGFloat, _ kind: String, _ title: String, _ sub: String, _ on: Bool, _ act: @escaping () -> Void) {
    box(x, y, w, h, fill: on ? hex("3a5a40") : hex("22252a"), stroke: on ? GREEN : hex("ffffff", 0.16), r: 7); pen = ui
    let cx = x + 15, cy = y + h / 2, ink = on ? "e8f4e0" : "a8a498", bg = on ? "3a5a40" : "22252a"
    if kind == "sleep" { dot(cx, cy, 6, ink); dot(cx + 2.8, cy + 1.6, 5, bg) }                                                   // a crescent moon
    else if kind == "guard" { poly([(cx - 5.5, cy + 6), (cx + 5.5, cy + 6), (cx + 5.5, cy - 1), (cx, cy - 7), (cx - 5.5, cy - 1)], ink); q(cx - 0.8, cy - 3.5, 1.6, 7, bg, 0.8) }   // a shield
    else { q(cx - 6, cy - 6.5, 9, 13, ink); q(cx - 4.5, cy - 5, 6, 11.5, bg); q(cx + 1, cy - 1, 7, 2, ink); poly([(cx + 6, cy - 4), (cx + 10, cy), (cx + 6, cy + 4)], ink) }   // a door, and the way out of it
    let tx = x + 28 + (w - 30) / 2
    if sub == "" { text(title, tx, cy, min(14, w / 6.2), on ? hex("dff0d8") : INK) }
    else { text(title, tx, cy + 7, 13, on ? hex("dff0d8") : INK); text(sub, tx, cy - 8, min(10.5, (w - 34) * 1.9 / CGFloat(max(6, sub.count))), on ? GOLD : DIM, font: FONTR) }
    let key = "\(Int(y))" + kind
    if on && PLAN_POP == key && !shotMode { PLAN_POP = ""   // the choice just made answers: the button flashes and a ring of its green opens out from it
      let fl = box(x, y, w, h, fill: hex("ffffff", 0.4), r: 7); fl.zPosition = 3; fl.run(.sequence([.fadeOut(withDuration: 0.3), .removeFromParent()]))
      let ring = SKShapeNode(rect: CGRect(x: -w / 2, y: -h / 2, width: w, height: h), cornerRadius: 7); ring.position = CGPoint(x: x + w / 2, y: y + h / 2); ring.strokeColor = GREEN; ring.fillColor = .clear; ring.lineWidth = 2; ring.zPosition = 3; ui.addChild(ring)
      ring.run(.sequence([.group([.scaleX(to: 1.12, y: 1.5, duration: 0.35), .fadeOut(withDuration: 0.35)]), .removeFromParent()])) }
    taps.append((CGRect(x: x - 3, y: y - 3, width: w + 6, height: h + 6), { PLAN_POP = key; act() })) }

  // ----- the morning after
  func drawDawn() { guard let g = game else { return }; pen = ui
    let bandH: CGFloat = min(72, H * 0.19), (r, band) = scenePanel(bandH); pen = band; dawnBand(g, r.width - 4, bandH, band)
    let n = g.alive.count, wxs = g.s.weather.prefix(1).uppercased() + String(g.s.weather.dropFirst())
    bandTitle(band, bandH, g.s.ended == "" ? "DAWN" : "THE NIGHT", g.s.ended == "" ? "day \(g.s.day)  ·  " + wxs + "  ·  " + (n == 1 ? "one of you left" : "\(n) of you") : wxs); pen = ui
    let rollW: CGFloat = n > 0 ? min(176, r.width * 0.27) : 0, x0 = r.minX + 12, listW = r.width - 24 - (n > 0 ? rollW + 12 : 0), top = r.maxY - 8, foot: CGFloat = 50
    let stores = g.s.report.first(where: { $0.text.hasPrefix("Stores now: ") }), rep1 = g.s.report.filter { !$0.text.hasPrefix("Stores now: ") }   // the stores go in the footer, not among the news
    let rep0 = rep1.isEmpty ? [ReportLine(text: "A quiet night.", tone: 0)] : rep1, loss = rep0.filter { $0.text.contains("died in the night") || $0.text.contains("was gone in the morning") }   // the worst news first
    let lines = Array((loss + rep0.filter { l in !loss.contains(where: { $0.text == l.text }) }).prefix(14)), wait0 = cardBusy ? 2.6 : 0.25
    // every line gets a row of its own, as tall as its words need; what was carried home is laid out under the line that says so
    let fs0: CGFloat = 14.5, perLine = max(24, Int((listW - 46) / (fs0 * 0.47)))
    var units: [CGFloat] = [], trays: [[(String, Int)]] = []
    for l in lines { var tray: [(String, Int)] = []
      if let rg = l.text.range(of: " brought back ") { for part in l.text[rg.upperBound...].components(separatedBy: ", ") { var nm = part, qn = 1
          if let sp = part.firstIndex(of: " "), let k = Int(part[..<sp]) { qn = k; nm = String(part[part.index(after: sp)...]) }
          if let id = ITEM_NAMES.first(where: { $0.value.lowercased() == nm })?.key { tray.append((id, qn)) } } }
      trays.append(tray); units.append(CGFloat(max(1, Int((Double(l.text.count) / Double(perLine)).rounded(.up)))) + (tray.isEmpty ? 0 : 1.5)) }
    var total: CGFloat = 0; for u in units { total += u }
    let rowU = min(30, (top - r.minY - foot - 2) / max(1, total)), fs = min(fs0, rowU * 0.58); var y = top   // a short report is set large, a long one closes up
    for (k, l) in lines.enumerated() { let hgt = units[k] * rowU, tray = trays[k], textH = hgt - (tray.isEmpty ? 0 : 1.5 * rowU); y -= hgt
      let row = SKNode(); ui.addChild(row); let tone = [hex("8a857a"), GREEN, RED, GOLD][min(3, l.tone)]
      box(x0, y + 1, listW, hgt - 2, fill: hex(k % 2 == 0 ? "0c0e12" : "14171c", 0.74), r: 5, to: row); box(x0, y + 1, 3, hgt - 2, fill: tone, r: 1.5, to: row)
      pen = row; mark(l.tone, x0 + 17, y + hgt - textH / 2)
      text(l.text, x0 + 32, y + hgt - textH / 2, fs, l.tone == 0 ? INK : tone, align: .left, font: l.tone == 0 ? FONTR : FONT, width: listW - 44, to: row)
      for (j, it) in tray.prefix(Int((listW - 40) / 44)).enumerated() { let cx = x0 + 48 + CGFloat(j) * 44, cy = y + 1.5 * rowU / 2 + 1, sz = min(30, 1.5 * rowU - 5)   // what came home, laid out
        box(cx - 19, cy - sz / 2, 38, sz, fill: hex("000000", 0.4), stroke: hex("ffffff", 0.12), r: 5, to: row)
        let hold = SKNode(); hold.position = CGPoint(x: cx - (it.1 > 1 ? 6 : 0), y: cy); hold.setScale(min(1, sz / 26)); row.addChild(hold); pen = hold; itemPic(it.0, 0, 0); pen = row
        if it.1 > 1 { text("×\(it.1)", cx + 10, cy - 1, 10.5, INK, font: FONT, to: row) } }
      if !shotMode { row.alpha = 0; row.position.x = -14; row.run(.sequence([.wait(forDuration: wait0 + Double(k) * 0.16), .group([.fadeIn(withDuration: 0.35), .moveTo(x: 0, duration: 0.35)])])) } }
    pen = ui
    // who is in the house this morning, and how each of them is
    if n > 0 { let rx = r.maxX - rollW - 12; text("THIS MORNING", rx + 2, top - 8, 10.5, DIM, align: .left, font: FONT); var ry = top - 18
      let roll = g.s.survivors.indices.filter { g.s.survivors[$0].alive || g.s.flags["lost_\($0)"] == g.s.day }   // and whoever was lost in the night, greyed, once
      let cardH = min(58, (ry - r.minY - foot) / CGFloat(max(n, roll.count)))
      for (j, i) in roll.enumerated() { let v = g.s.survivors[i]; ry -= cardH; let ch = cardH - 5, ps = min(44, ch - 6), st = g.status(v), card = SKNode(); ui.addChild(card)
        box(rx, ry, rollW, ch, fill: hex("0c0e12", 0.78), stroke: hex("ffffff", 0.1), r: 7, to: card); if v.alive { box(rx + 3, ry + 5, 3, ch - 10, fill: statusColor(st), r: 1.5, to: card) }   // the same plain card as on the night menu: a face, a name, how they are
        let face = portrait(i, ps); face.position = CGPoint(x: rx + 10 + ps / 2, y: ry + ch / 2); card.addChild(face)
        text(v.name, rx + ps + 18, ry + ch / 2 + 8, 14.5, INK, align: .left, to: card); text(st, rx + ps + 18, ry + ch / 2 - 7, 11, statusColor(st), align: .left, font: FONTR, to: card)
        if !v.alive { card.alpha = 0.55; face.alpha = 0.4; text(v.gone == true ? "walked out" : "died in the night", rx + rollW - 8, ry + ch / 2 - 6, 9.5, DIM, align: .right, font: FONTR, to: card) }
        if !shotMode { card.alpha = 0; card.run(.sequence([.wait(forDuration: wait0 + 0.2 + Double(j) * 0.18), .fadeAlpha(to: v.alive ? 1 : 0.55, duration: 0.4)])) } } }
    if let st = stores { text("STORES", x0 + 4, r.minY + 27, 10.5, DIM, align: .left, font: FONT); var sx = x0 + 64; let pics = ["food": "canned", "water": "water", "wood": "wood", "fuel": "fuel", "medicine": "meds", "bandages": "bandage"]
      for part in String(st.text.dropFirst(12)).components(separatedBy: " · ") { let w = part.split(separator: " ").map(String.init), none = w.dropFirst().first == "0"   // each store as its picture, its number, and what the night did to it
        let pc = SKNode(); pc.position = CGPoint(x: sx, y: r.minY + 28); pc.setScale(0.72); ui.addChild(pc); pen = pc; itemPic(pics[w.first ?? ""] ?? "canned", 0, 0); pen = ui
        let l = text(w.dropFirst().joined(separator: " "), sx + 13, r.minY + 27, 13, none ? RED : INK, align: .left, font: FONTB); sx += 13 + l.frame.width + 22 } }   // anything run out shows red
    button(r.maxX - 168, r.minY + 8, 154, 38, g.s.ended == "" ? "START THE DAY" : "GO ON", primary: true) { if g.s.ended != "" { self.go(.end); return }; self.event = self.shotMode ? nil : g.rollEvent(); self.go(self.event == nil ? .home : .event) } }

  // ----- night falling: the house goes dark, the moon climbs, and only then does the plan for the night come in
  func nightFalls() { guard let g = game else { return }; if shotMode { go(.plan); return }; if nightFalling { return }; nightFalling = true; say(""); msgT = 0
    let veil = SKNode(); veil.zPosition = 46; addChild(veil)
    let dark = SKSpriteNode(color: hex("04060c"), size: CGSize(width: W, height: H)); dark.anchorPoint = .zero; dark.alpha = 0; veil.addChild(dark); dark.run(.fadeAlpha(to: 0.8, duration: 1.7))
    let dusk = SKSpriteNode(texture: glowTex); dusk.size = CGSize(width: W * 1.8, height: H * 1.6); dusk.color = hex("3a4a8a"); dusk.colorBlendFactor = 1; dusk.blendMode = .add; dusk.alpha = 0; dusk.position = CGPoint(x: W / 2, y: H * 1.1); veil.addChild(dusk)   // the last blue of the sky, coming down
    dusk.run(.sequence([.group([.fadeAlpha(to: 0.5, duration: 0.9), .moveTo(y: H * 0.75, duration: 1.8)]), .fadeAlpha(to: 0.15, duration: 0.8)]))
    let moon = SKNode(); moon.position = CGPoint(x: W * 0.5, y: H * 0.42); moon.alpha = 0; veil.addChild(moon)
    let halo = SKSpriteNode(texture: glowTex); halo.size = CGSize(width: 170, height: 170); halo.blendMode = .add; halo.alpha = 0.55; halo.color = hex("a8c0ff"); halo.colorBlendFactor = 0.6; moon.addChild(halo)
    let disc = SKSpriteNode(texture: moonTex(true)); disc.size = CGSize(width: 34, height: 34); moon.addChild(disc)
    moon.run(.group([.fadeIn(withDuration: 1.0), .moveTo(y: H * 0.7, duration: 2.0)])); moon.run(.sequence([.wait(forDuration: 2.0), .fadeOut(withDuration: 0.6)]))
    let t = SKLabelNode(fontNamed: FONTB); t.text = "NIGHT FALLS"; t.fontSize = 30; t.fontColor = hex("dfe6f6"); t.verticalAlignmentMode = .center; t.position = CGPoint(x: W / 2, y: H * 0.42); t.alpha = 0; veil.addChild(t)
    let s = SKLabelNode(fontNamed: FONTR); s.text = "day \(g.s.day) is over"; s.fontSize = 13; s.fontColor = hex("9aa6c0"); s.verticalAlignmentMode = .center; s.position = CGPoint(x: W / 2, y: H * 0.42 - 26); s.alpha = 0; veil.addChild(s)
    for l in [t, s] { l.run(.sequence([.wait(forDuration: 0.5), .fadeIn(withDuration: 0.7), .wait(forDuration: 0.8), .fadeOut(withDuration: 0.5)])) }
    Sound.shared.tap()
    veil.run(.sequence([.wait(forDuration: 2.3), .run { [weak self] in self?.nightFalling = false; self?.go(.plan) }, .fadeOut(withDuration: 0.8), .removeFromParent()])) }
}
