import SpriteKit
import UIKit

// Giving the flat things in the house their depth: round bars shaded like round bars, boxes with a lit top,
// and the shadow every solid thing leaves on the wall behind it and on the floor under it.

// Shading across a round bar: dark at the far edge, a bright line where the light catches, falling off to the near edge.
func cylTex(_ col: String, _ vertical: Bool) -> SKTexture { return paint("cyl|\(col)|\(vertical)", vertical ? 16 : 2, vertical ? 2 : 16) { c in
  let cols = [tone(col, 0.5), tone(col, 1.35), tone(col, 1.08), tone(col, 0.82), tone(col, 0.48)] as CFArray
  if let g = CGGradient(colorsSpace: CGColorSpaceCreateDeviceRGB(), colors: cols, locations: [0, 0.28, 0.45, 0.78, 1]) {
    c.drawLinearGradient(g, start: .zero, end: vertical ? CGPoint(x: 16, y: 0) : CGPoint(x: 0, y: 16), options: []) } } }

// The face of a box: a little lighter at the top where the light from above reaches it, darker at its foot.
func faceTex(_ col: String) -> SKTexture { return paint("face|\(col)", 2, 32) { c in
  let cols = [tone(col, 0.72), tone(col, 0.98), tone(col, 1.08)] as CFArray
  if let g = CGGradient(colorsSpace: CGColorSpaceCreateDeviceRGB(), colors: cols, locations: [0, 0.7, 1]) { c.drawLinearGradient(g, start: .zero, end: CGPoint(x: 0, y: 32), options: []) } } }

// The marker over a thing not yet searched: a bead of light, white at its heart, gold at its rim, a shine at the top.
func pipTex() -> SKTexture { return paint("pip", 20, 20) { c in
  radial(c, CGPoint(x: 9, y: 11), 0, 10, [hex("fff6d8"), hex("f0c868"), hex("a8781e"), hex("6a4a10", 0)], [0, 0.35, 0.85, 1])
  c.setFillColor(UIColor(white: 1, alpha: 0.8).cgColor); c.fillEllipse(in: CGRect(x: 6, y: 12, width: 4, height: 3)) } }

// A floor going back from the eye: lighter at the front edge, darker where it runs in under the wall.
func floorTex(_ col: String) -> SKTexture { return paint("floor|\(col)", 2, 16) { c in
  let cols = [tone(col, 1.15), tone(col, 0.92), tone(col, 0.6)] as CFArray
  if let g = CGGradient(colorsSpace: CGColorSpaceCreateDeviceRGB(), colors: cols, locations: [0, 0.5, 1]) { c.drawLinearGradient(g, start: .zero, end: CGPoint(x: 0, y: 16), options: []) } } }

// The whole floor band in one picture, seams and all, so a long building is one sprite and not hundreds.
func floorBandTex(_ col: String, _ w: CGFloat, _ seams: Bool) -> SKTexture { return paint("fband|\(col)|\(Int(w))|\(seams)", w, 8) { c in
  let cols = [tone(col, 1.15), tone(col, 0.92), tone(col, 0.6)] as CFArray
  if let g = CGGradient(colorsSpace: CGColorSpaceCreateDeviceRGB(), colors: cols, locations: [0, 0.5, 1]) { c.drawLinearGradient(g, start: .zero, end: CGPoint(x: 0, y: 8), options: []) }
  if seams { c.setStrokeColor(tone(col, 0.35, 0.5)); c.setLineWidth(0.6); var x: CGFloat = 9; while x < w { c.move(to: CGPoint(x: x, y: 0)); c.addLine(to: CGPoint(x: x + 3, y: 8)); x += 17 }; c.strokePath() }
  c.setFillColor(UIColor(white: 0, alpha: 0.35).cgColor); c.fill(CGRect(x: 0, y: 7.2, width: w, height: 0.8)) } }

// The earth the cellars are dug into: darker going down, layers of clay and rubble fill, stones and a broken brick or two in it.
func earthTex(_ w: CGFloat, _ h: CGFloat, _ seed: Int) -> SKTexture { return paint("earth|\(Int(w))|\(Int(h))|\(seed)", w, h) { c in var d = Dice(seed * 3 + 1)
  if let g = CGGradient(colorsSpace: CGColorSpaceCreateDeviceRGB(), colors: [hex("0e0b09").cgColor, hex("1c1712").cgColor, hex("2a221a").cgColor] as CFArray, locations: [0, 0.7, 1]) { c.drawLinearGradient(g, start: .zero, end: CGPoint(x: 0, y: h), options: []) }
  for k in 0..<3 { let y = h * (0.25 + 0.25 * CGFloat(k)) + d.r(-4, 4); c.setFillColor(UIColor(red: 0.3, green: 0.22, blue: 0.15, alpha: 0.12).cgColor); c.fill(CGRect(x: 0, y: y, width: w, height: d.r(2, 5))) }   // bands of clay
  for _ in 0..<Int(w * h / 260) { let r = d.r(0.8, 3.2), x = d.r(0, w), y = d.r(0, h); c.setFillColor(UIColor(white: d.r(0.18, 0.32), alpha: 0.7).cgColor); c.fillEllipse(in: CGRect(x: x, y: y, width: r * 1.4, height: r))   // stones, lit on top
    c.setFillColor(UIColor(white: 1, alpha: 0.08).cgColor); c.fillEllipse(in: CGRect(x: x + r * 0.2, y: y + r * 0.5, width: r * 0.8, height: r * 0.4)) }
  for _ in 0..<Int(w / 60) { c.setFillColor(hex("5a2e22", 0.6).cgColor); c.fill(CGRect(x: d.r(0, w), y: d.r(0, h), width: d.r(5, 9), height: d.r(2.5, 4))) } } }   // brick from the houses before

extension GameScene {
  // A round bar from (x, y), w across and h up; vertical means it stands upright.
  @discardableResult func cyl(_ x: CGFloat, _ y: CGFloat, _ w: CGFloat, _ h: CGFloat, _ col: String, vertical: Bool = true) -> SKSpriteNode {
    let s = SKSpriteNode(texture: cylTex(col, vertical)); s.anchorPoint = .zero; s.position = CGPoint(x: x, y: y); s.size = CGSize(width: w, height: h); pen.addChild(s); return s }
  // A box seen from the front and a little above: its face w by h, and its top going back d.
  func box3(_ x: CGFloat, _ y: CGFloat, _ w: CGFloat, _ h: CGFloat, _ d: CGFloat, _ col: String) {
    let f = SKSpriteNode(texture: faceTex(col)); f.anchorPoint = .zero; f.position = CGPoint(x: x, y: y); f.size = CGSize(width: w, height: h); pen.addChild(f)
    let k = d * 0.45, sh = d * 0.25
    let top = SKShapeNode(path: { let p = CGMutablePath(); p.move(to: CGPoint(x: x, y: y + h)); p.addLine(to: CGPoint(x: x + w, y: y + h)); p.addLine(to: CGPoint(x: x + w - sh, y: y + h + k)); p.addLine(to: CGPoint(x: x + sh, y: y + h + k)); p.closeSubpath(); return p }())
    top.fillColor = UIColor(cgColor: tone(col, 1.32)); top.strokeColor = .clear; pen.addChild(top)
    q(x, y + h - 0.6, w, 0.9, "ffffff", 0.14)   // the front edge catching the light
    q(x, y, 0.8, h, "000000", 0.2); q(x + w - 0.8, y, 0.8, h, "000000", 0.28) }
  // The shadow a thing leaves: soft on the wall just above and behind it, and a dark line where it meets the floor.
  func standShadow(_ cx: CGFloat, _ floorY: CGFloat, _ w: CGFloat, _ h: CGFloat, to parent: SKNode? = nil) {
    let host = parent ?? pen
    let wallS = SKSpriteNode(texture: softTex); wallS.color = .black; wallS.colorBlendFactor = 1; wallS.alpha = 0.32; wallS.size = CGSize(width: w * 1.25 + 10, height: h * 1.12 + 8); wallS.position = CGPoint(x: cx + 3, y: floorY + h * 0.5 + 2); host.addChild(wallS)
    let foot = SKSpriteNode(texture: softTex); foot.color = .black; foot.colorBlendFactor = 1; foot.alpha = 0.5; foot.size = CGSize(width: w * 1.15 + 8, height: 7); foot.position = CGPoint(x: cx, y: floorY + 1); host.addChild(foot) }
  // The shadow of a thing hung on the wall: down and to the right of it, soft, as if lit from the window side. lift is how far it stands off the wall.
  func hung(_ x: CGFloat, _ y: CGFloat, _ w: CGFloat, _ h: CGFloat, _ lift: CGFloat = 2.2) {
    let s = SKSpriteNode(texture: softTex); s.color = .black; s.colorBlendFactor = 1; s.alpha = 0.5; s.size = CGSize(width: w + 6 + lift * 2, height: h + 6 + lift * 2); s.position = CGPoint(x: x + w / 2 + lift, y: y + h / 2 - lift); pen.addChild(s) }
  // The marker over something not yet searched, as a node named "dot": a bead of light with a soft glow round it.
  func bead() -> SKNode { let d = SKNode(); d.name = "dot"; let hl = SKSpriteNode(texture: glowTex); hl.size = CGSize(width: 24, height: 24); hl.color = GOLD; hl.colorBlendFactor = 0.8; hl.blendMode = .add; hl.alpha = 0.45; d.addChild(hl)
    let pp = SKSpriteNode(texture: pipTex()); pp.size = CGSize(width: 10, height: 10); d.addChild(pp); return d }
  // Digging raises dust: a puff off the heap now and then while someone works at it, drifting up and thinning out; breaking furniture throws up wood dust
  func workDust(_ dt: Double) { guard let g = game else { return }; dustT -= dt; guard dustT <= 0 else { return }; dustT = 0.55
    for v in g.s.survivors where v.alive && v.busy > 0 && (v.doing == "Digging" || v.doing == "Breaking" || v.doing == "Cooking") && abs(v.x - v.tx) < 0.004 {
      if v.doing == "Cooking", let st = SPOTS.first(where: { $0.id == "stove" }) { let p = SKSpriteNode(texture: softTex); p.color = .white; p.colorBlendFactor = 1; p.alpha = 0; p.size = CGSize(width: 8, height: 8); p.position = CGPoint(x: hx + hw * st.x + CGFloat.random(in: -6...6), y: fy(st.floor) + 46); p.zPosition = 30; world.addChild(p)   // steam off the pot
        p.run(.sequence([.group([.fadeAlpha(to: 0.35, duration: 0.3), .moveBy(x: CGFloat.random(in: -6...6), y: 30, duration: 1.8), .scale(to: 3, duration: 1.8), .sequence([.wait(forDuration: 0.4), .fadeOut(withDuration: 1.4)])]), .removeFromParent()])); continue }
      let x = hx + hw * CGFloat(v.x) + CGFloat.random(in: -12...18), y = fy(v.floor) + 10
      if v.doing == "Breaking" && Int.random(in: 0...2) == 0 { Sound.shared.knock() } else if v.doing == "Digging" && Int.random(in: 0...3) == 0 { Sound.shared.step() }   // the crack of wood coming apart; the scrape of rubble
      let p = SKSpriteNode(texture: softTex); p.color = hex(v.doing == "Digging" ? "a89c8c" : "8a6a48"); p.colorBlendFactor = 1; p.alpha = 0; p.size = CGSize(width: 14, height: 12); p.position = CGPoint(x: x, y: y); p.zPosition = 30; world.addChild(p)
      p.run(.sequence([.group([.fadeAlpha(to: 0.45, duration: 0.2), .moveBy(x: CGFloat.random(in: -10...10), y: 26, duration: 1.6), .scale(to: 3, duration: 1.6), .sequence([.wait(forDuration: 0.3), .fadeOut(withDuration: 1.3)])]), .removeFromParent()])) } }
  // The first day, a few words at the right moment for someone who has not played: what the gold lights are, where things are made, how the day ends.
  // Later on, a tip at the moment it is useful, each once a game.
  func tipTick() { guard let g = game, !shotMode, mode == .home, msgT <= 0, cardQ.isEmpty, !cardBusy, g.s.hour > 8 && g.s.hour < 18 else { return }
    if g.s.flags["tipCook"] == nil && g.s.built.contains("stove") && g.has("canned") && g.has("water") { g.s.flags["tipCook"] = 1; say("A tin and a bottle at the stove make two meals: more filling, and better for the spirits", 6); return }
    if g.s.flags["tipBreak"] == nil && (g.s.inv["wood"] ?? 0) == 0 && g.indoorTemp(2, noFire: true) < 6 && WOOD_IN.keys.contains(where: { (WOOD_IN[$0] ?? 0) > 0 && (g.s.house[$0] ?? []).isEmpty && g.s.flags["broken_" + $0] != 1 }) { g.s.flags["tipBreak"] = 1; say("Out of wood: anything already searched can be broken up for the stove", 6); return }
    if g.s.flags["tipLow"] == nil, let i = g.alive.first(where: { g.s.survivors[$0].morale <= 15 }) { g.s.flags["tipLow"] = 1; say(g.s.survivors[i].name + " is losing heart · the radio, a hot meal and an evening round the lit stove all help", 7); return }
    if g.s.flags["tipWear"] == nil && (g.s.house["wardrobe"] ?? []).isEmpty && g.indoorTemp(2, noFire: true) < 8 && GEAR.contains(where: { $0.warm > 0 && g.has($0.id) }) { g.s.flags["tipWear"] = 1; say("Clothes in the cupboard warm nobody · tap the wardrobe to put them on", 6); return } }
  func coachTick() { tipTick(); guard let g = game, !shotMode, g.s.day <= 2, msgT <= 0, cardQ.isEmpty, !cardBusy, g.s.survivors.indices.contains(sel) else { return }
    let nm = g.s.survivors[sel].name, searched = g.s.house.count < 7
    if g.s.flags["coach1"] == nil { g.s.flags["coach1"] = 1; say("Gold lights mark things to go through · tap one and " + nm + " walks over · tap it again to open it", 6); return }
    if searched && g.s.flags["coach2"] == nil { g.s.flags["coach2"] = 1; say("The workbench is in the cellar: the stove, the radio and tools are made there", 6); return }
    if g.s.hour >= 11 && g.s.flags["coach4"] == nil, let t = ["ash": "In Ashwinter the cold and the falling ash kill: keep the stove fed, and wear a mask out in the ash", "outbreak": "In the Outbreak the fever is the danger: masks on, and keep the sick apart", "heat": "In the heat, water is everything: there must be enough to drink every night", "impact": "After the impact the cold is coming: get wood in while the days are still warm", "storm": "Alone, for now: others will come to the door"][g.s.camp] { g.s.flags["coach4"] = 1; say(t, 6); return }   // what this ending asks of you, said once
    if g.s.hour >= 16 && g.s.flags["coach3"] == nil { g.s.flags["coach3"] = 1; say("When you are ready, tap NIGHT: each of you sleeps, guards, or goes out", 6) } }
  // Nobody stands stock still for hours: now and then someone not doing anything shifts a few steps, to a window, to the warm, and stops again.
  func idleWander(_ dt: Double) { guard let g = game, !shotMode else { return }; wanderT -= dt; guard wanderT <= 0 else { return }; wanderT = Double.random(in: 7...14)
    let idle = g.alive.filter { $0 != sel && g.s.survivors[$0].busy <= 0 && g.s.survivors[$0].spot == "" && g.s.survivors[$0].st == nil && g.s.survivors[$0].floor == g.s.survivors[$0].tfloor && abs(g.s.survivors[$0].x - g.s.survivors[$0].tx) < 0.004 }
    guard let i = idle.randomElement() else { return }; let v = g.s.survivors[i]
    var to = v.x + Double.random(in: 0.025...0.06) * (Bool.random() ? 1 : -1)
    if let st = SPOTS.first(where: { $0.id == "stove" }), g.s.fire > 0, st.floor == v.floor, g.indoorTemp(g.s.hour) < 12 { to = Double(st.x) - 0.05 + Double.random(in: -0.02...0.02) }   // cold: drawn to the fire
    g.s.survivors[i].tx = min(0.93, max(0.07, to)) }
}

// The road going back to the kerb: old tarmac, patched and cracked, oil where cars stood, darker toward you.
func roadTex(_ w: CGFloat, _ h: CGFloat, _ seed: Int) -> SKTexture { return paint("road|\(Int(w))|\(Int(h))|\(seed)", w, h) { c in var d = Dice(seed * 5 + 7)
  if let g = CGGradient(colorsSpace: CGColorSpaceCreateDeviceRGB(), colors: [hex("0c0c0e").cgColor, hex("141416").cgColor, hex("1c1c1e").cgColor] as CFArray, locations: [0, 0.6, 1]) { c.drawLinearGradient(g, start: .zero, end: CGPoint(x: 0, y: h), options: []) }
  for _ in 0..<Int(w * h / 90) { c.setFillColor(UIColor(white: d.r(0.04, 0.22), alpha: 0.5).cgColor); c.fill(CGRect(x: d.r(0, w), y: d.r(0, h), width: 1, height: 1)) }   // the grit in it
  for _ in 0..<Int(w / 160) { let pw = d.r(40, 110), ph = d.r(8, h * 0.35); c.setFillColor(UIColor(white: d.r(0.03, 0.12), alpha: 0.7).cgColor); c.fill(CGRect(x: d.r(0, w - pw), y: d.r(0, h - ph), width: pw, height: ph)) }   // patches laid over it
  for _ in 0..<Int(w / 120) { c.setFillColor(UIColor(white: 0, alpha: 0.35).cgColor); let ow = d.r(20, 50); c.fillEllipse(in: CGRect(x: d.r(0, w), y: d.r(h * 0.3, h * 0.8), width: ow, height: ow * 0.18)) }   // oil
  c.setStrokeColor(UIColor(white: 0, alpha: 0.7).cgColor); c.setLineWidth(0.8)
  for _ in 0..<Int(w / 90) { var x = d.r(0, w), y = d.r(0, h); c.move(to: CGPoint(x: x, y: y)); for _ in 0..<5 { x += d.r(-14, 14); y += d.r(-5, 5); c.addLine(to: CGPoint(x: x, y: y)) }; c.strokePath() } } }   // cracks
