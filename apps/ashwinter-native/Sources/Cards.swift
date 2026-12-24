import SpriteKit
import UIKit

// A title card: two black bars close in, a few words, and they open again. It never blocks a tap. One at a time; the rest wait their turn.
let QUIRK_DESC: [String: String] = ["lightsleeper": "sleeps light", "bigeater": "eats a lot", "frail": "feels the cold", "cook": "cooks well", "loud": "is heard coming"]
let TRAIT_DESC: [String: String] = ["handy": "works fast", "runner": "carries more, moves fast", "medic": "a bandage does more in these hands, and a fever passes sooner", "quiet": "is noticed late", "strong": "carries most, hits hard"]

extension GameScene {
  func titleCard(_ title: String, _ sub: String, _ col: UIColor = INK) { if shotMode { return }; cardQ.append((title, sub, col)); if !cardBusy { nextCard() } }
  func nextCard() { if cardQ.isEmpty { cardBusy = false; return }; cardBusy = true; let c = cardQ.removeFirst()
    if cardLayer.parent == nil { cardLayer.zPosition = 50; addChild(cardLayer) }
    cardLayer.removeAllChildren(); cardLayer.removeAllActions()
    let bar = H * 0.2, hold = 1.95, cy = H * 0.54
    let dim = SKSpriteNode(color: .black, size: CGSize(width: W, height: H)); dim.anchorPoint = .zero; dim.alpha = 0; cardLayer.addChild(dim)
    dim.run(.sequence([.fadeAlpha(to: 0.93, duration: 0.3), .wait(forDuration: hold), .fadeOut(withDuration: 0.6)]))
    let top = SKSpriteNode(color: .black, size: CGSize(width: W, height: bar)); top.anchorPoint = .zero; top.position = CGPoint(x: 0, y: H); cardLayer.addChild(top)
    top.run(.sequence([.moveTo(y: H - bar, duration: 0.45), .wait(forDuration: hold), .moveTo(y: H, duration: 0.6)]))
    let bot = SKSpriteNode(color: .black, size: CGSize(width: W, height: bar)); bot.anchorPoint = .zero; bot.position = CGPoint(x: 0, y: -bar); cardLayer.addChild(bot)
    bot.run(.sequence([.moveTo(y: 0, duration: 0.45), .wait(forDuration: hold), .moveTo(y: -bar, duration: 0.6)]))
    let ts = min(44, W / 11, (W - 60) / (CGFloat(max(1, c.0.count)) * 0.6))
    let show = SKAction.sequence([.wait(forDuration: 0.25), .fadeIn(withDuration: 0.5), .wait(forDuration: hold - 0.65), .fadeOut(withDuration: 0.5)])
    let t = SKLabelNode(fontNamed: FONTB); t.text = c.0; t.fontSize = ts; t.fontColor = c.2; t.verticalAlignmentMode = .center; t.position = CGPoint(x: W / 2, y: cy); t.alpha = 0; cardLayer.addChild(t); t.run(show)
    let rule = SKSpriteNode(color: hex("c9a86a"), size: CGSize(width: 140, height: 1.5)); rule.position = CGPoint(x: W / 2, y: cy - ts * 0.62 - 4); rule.alpha = 0; cardLayer.addChild(rule); rule.run(show)
    let s = SKLabelNode(fontNamed: FONTR); s.text = c.1; s.fontSize = min(15, W / 42); s.fontColor = hex("b9b3a8"); s.verticalAlignmentMode = .center; s.position = CGPoint(x: W / 2, y: cy - ts * 0.62 - 22); s.alpha = 0; cardLayer.addChild(s); s.run(show)
    // a small picture over the words: the moon for a night, the sun for a day, the house with a light on for coming home
    let gph = SKNode(); gph.position = CGPoint(x: W / 2, y: cy + ts * 0.62 + 20); gph.alpha = 0; cardLayer.addChild(gph); gph.run(show)
    func disc(_ r: CGFloat, _ col: String, _ x: CGFloat = 0, _ y: CGFloat = 0) { let d = SKShapeNode(circleOfRadius: r); d.fillColor = hex(col); d.strokeColor = .clear; d.position = CGPoint(x: x, y: y); gph.addChild(d) }
    if c.0.hasPrefix("NIGHT") { let gl = SKSpriteNode(texture: glowTex); gl.size = CGSize(width: 90, height: 90); gl.blendMode = .add; gl.alpha = 0.4; gl.color = hex("a8c0ff"); gl.colorBlendFactor = 0.6; gph.addChild(gl); let m = SKSpriteNode(texture: moonTex(true)); m.size = CGSize(width: 26, height: 26); gph.addChild(m) }
    else if c.0.hasPrefix("DAY") { let gl = SKSpriteNode(texture: glowTex); gl.size = CGSize(width: 110, height: 110); gl.blendMode = .add; gl.alpha = 0.5; gl.color = hex("ffb060"); gl.colorBlendFactor = 0.7; gph.addChild(gl); disc(9, "ffd890")
      for k in 0..<8 { let a = CGFloat(k) / 8 * 2 * .pi, ray = SKSpriteNode(color: hex("ffd890"), size: CGSize(width: 2, height: 6)); ray.position = CGPoint(x: cos(a) * 15, y: sin(a) * 15); ray.zRotation = a - .pi / 2; gph.addChild(ray) } }
    else if c.0.hasSuffix("HOME") { let p = CGMutablePath(); p.move(to: CGPoint(x: -15, y: 0)); p.addLine(to: CGPoint(x: 0, y: 11)); p.addLine(to: CGPoint(x: 15, y: 0)); p.addLine(to: CGPoint(x: 11, y: 0)); p.addLine(to: CGPoint(x: 11, y: -13)); p.addLine(to: CGPoint(x: -11, y: -13)); p.addLine(to: CGPoint(x: -11, y: 0)); p.closeSubpath()
      let hs = SKShapeNode(path: p); hs.fillColor = hex("d8cdb4"); hs.strokeColor = .clear; gph.addChild(hs); let wn = SKSpriteNode(color: hex("e0a050"), size: CGSize(width: 6, height: 7)); wn.position = CGPoint(x: 0, y: -6); gph.addChild(wn)
      let gl = SKSpriteNode(texture: glowTex); gl.size = CGSize(width: 60, height: 60); gl.blendMode = .add; gl.alpha = 0.6; gl.color = hex("ffb060"); gl.colorBlendFactor = 0.7; gl.position = CGPoint(x: 0, y: -6); gph.addChild(gl) }
    cardLayer.run(.sequence([.wait(forDuration: 3.05), .run { [weak self] in self?.nextCard() }])) }
  // ----- first light: nobody goes without being named; then the day, its weather, and how many of you there are. A band of low sun crosses once
  func dawnCards() { guard let g = game, !shotMode else { return }
    if g.s.report.contains(where: { $0.text.lowercased().contains("aftershock") }) { let sh = SKAction.sequence([.moveBy(x: 4, y: -2, duration: 0.05), .moveBy(x: -7, y: 3, duration: 0.05), .moveBy(x: 3, y: -1, duration: 0.05)]); world.run(.sequence([.wait(forDuration: 0.8), .repeat(sh, count: 5)])); Sound.shared.thud() }   // the morning after an aftershock starts with one more
    if g.s.report.contains(where: { $0.text.contains("caught the fever") || $0.text.contains("came back with the fever") }) { run(.sequence([.wait(forDuration: 1.2), .run { Sound.shared.cough() }])) }   // and a morning of fever starts with a cough
    for v in g.s.survivors where !v.alive && g.s.flags["mourn_" + v.name] == nil { g.s.flags["mourn_" + v.name] = 1; titleCard(v.name.uppercased(), "did not see day \(g.s.day)", hex("c9685c")) }
    let n = g.alive.count, wx = g.s.weather, t = Int(g.outdoorTemp(8).rounded())
    let marks: [Int: (String, String)] = [7: ("ONE WEEK", "nobody thought the house would last this long"), 14: ("TWO WEEKS", "the street has learned there are people here"), 21: ("THREE WEEKS", "the days are getting longer, or it feels that way"), 30: ("A MONTH", "a month of nights, and still the stove")]
    if n > 0, let m = marks[g.s.day], g.s.flags["mark\(g.s.day)"] == nil { g.s.flags["mark\(g.s.day)"] = 1; titleCard(m.0, m.1, GOLD) }   // the milestones, marked once
    if n > 0 && g.s.signal >= SIGNAL_MAX && g.s.flags["bearing"] == nil { g.s.flags["bearing"] = 1; titleCard("A BEARING", "The radio got it in the night  ·  the Relay Station is on the map", GOLD) }   // however the bearing came, it is told once
    if n > 0 { titleCard("DAY \(g.s.day)", wx.prefix(1).uppercased() + String(wx.dropFirst()) + "  ·  \(t)° outside  ·  " + (n == 1 ? "one of you left" : "\(n) of you"), hex("efe0c0")) }
    let sun = SKSpriteNode(texture: glowTex); sun.size = CGSize(width: W * 1.3, height: H * 2.2); sun.blendMode = .add; sun.alpha = 0; sun.zPosition = 40; sun.position = CGPoint(x: -W * 0.6, y: H * 0.5); addChild(sun)
    sun.run(.sequence([.group([.moveTo(x: W * 1.6, duration: 2.2), .sequence([.fadeAlpha(to: 0.3, duration: 1.1), .fadeOut(withDuration: 1.1)])]), .removeFromParent()])) }
  func nightCard() { guard let g = game else { return }
    let out = g.alive.first(where: { g.s.survivors[$0].job == "scav" && g.s.survivors[$0].dest != "" }), gs = g.alive.filter { g.s.survivors[$0].job == "guard" }.map { g.s.survivors[$0].name }
    var a = "Nobody goes out"; if let i = out, let p = g.place(g.s.survivors[i].dest) { a = g.s.survivors[i].name + " goes out to the " + p.name }
    titleCard("NIGHT \(g.s.day)", a + "  ·  " + (gs.isEmpty ? "nobody on guard" : gs.joined(separator: " and ") + " on guard"), hex("c9d2e6")) }
}

// The days so far: a line or two for every night, newest first, from the morning reports.
var JOURNAL_BACK: Mode = .pause   // where Back goes: the pause screen, or the ending
extension GameScene {
  func drawJournal() { guard let g = game else { go(.home); return }; let r = panel("THE DAYS SO FAR", campaign(g.s.camp).name.capitalized + "  ·  day \(g.s.day)"); pen = ui
    let c0 = ui.children.count; defer { cascade(from: c0, top: r.maxY - 40, span: r.height - 50) }   // the days come up one after another, the earliest first
    let lines = Array((g.s.log ?? []).reversed())
    if lines.isEmpty { text("Nothing written yet. Each morning adds a line.", r.midX, r.midY, 14, DIM, font: FONTR) }
    var y = r.maxY - 16; let few = lines.count <= 8, fs: CGFloat = few ? 14.5 : 12, pad: CGFloat = few ? 16 : 8   // a short journal is set large; a long one closes up
    for (k, l) in lines.enumerated() { let parts = l.components(separatedBy: " · "), head = parts.first ?? "", rest = parts.dropFirst().joined(separator: " · ")   // each night on a band of its own, the night in gold
      let sad = ["died", "was gone", "nobody was left", "walked out"].contains { l.contains($0) }, won = l.contains("reached the Relay"), ill = !sad && ["caught the fever", "badly hurt", "was hurt"].contains { l.contains($0) }   // a loss reads red, the relay green, a sickness amber
      let tone = sad ? RED : (won ? GREEN : (ill ? hex("e0a060") : INK)), t = text(rest.isEmpty ? head : rest, r.minX + 104, y - pad / 2, fs, tone, align: .left, font: FONTR, width: r.width - 132); t.verticalAlignmentMode = .top; t.zPosition = 0.2; let hgt = t.frame.height + pad
      let band = box(r.minX + 14, y - hgt + 1, r.width - 28, hgt - 2, fill: hex(k % 2 == 0 ? "0c0e12" : "14171c", 0.74), r: 5); band.zPosition = 0.05; if sad || won || ill { box(r.minX + 14, y - hgt + 1, 3, hgt - 2, fill: tone, r: 1.5).zPosition = 0.1 }   // a bar in the colour of the news, as on the dawn report
      if !rest.isEmpty { let hl = text(head, r.minX + 26, y - pad / 2, fs, GOLD, align: .left, font: FONT); hl.verticalAlignmentMode = .top; hl.zPosition = 0.2 }
      y -= hgt + 2; if y < r.minY + 56 { break } }
    button(r.midX - 60, r.minY + 8, 120, 34, "Back") { self.go(JOURNAL_BACK) }
  }
}
