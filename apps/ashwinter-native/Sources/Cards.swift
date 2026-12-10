import SpriteKit
import UIKit

// A title card: two black bars close in, a few words, and they open again. It never blocks a tap. One at a time; the rest wait their turn.
let TRAIT_DESC: [String: String] = ["handy": "works fast", "runner": "carries more, moves fast", "medic": "a bandage does more in these hands", "quiet": "is noticed late", "strong": "carries most, hits hard"]

extension GameScene {
  func titleCard(_ title: String, _ sub: String, _ col: UIColor = INK) { if shotMode { return }; cardQ.append((title, sub, col)); if !cardBusy { nextCard() } }
  func nextCard() { if cardQ.isEmpty { cardBusy = false; return }; cardBusy = true; let c = cardQ.removeFirst()
    if cardLayer.parent == nil { cardLayer.zPosition = 50; addChild(cardLayer) }
    cardLayer.removeAllChildren(); cardLayer.removeAllActions()
    let bar = H * 0.2, hold = 1.95, cy = H * 0.54
    let dim = SKSpriteNode(color: .black, size: CGSize(width: W, height: H)); dim.anchorPoint = .zero; dim.alpha = 0; cardLayer.addChild(dim)
    dim.run(.sequence([.fadeAlpha(to: 0.6, duration: 0.45), .wait(forDuration: hold), .fadeOut(withDuration: 0.6)]))
    let top = SKSpriteNode(color: .black, size: CGSize(width: W, height: bar)); top.anchorPoint = .zero; top.position = CGPoint(x: 0, y: H); cardLayer.addChild(top)
    top.run(.sequence([.moveTo(y: H - bar, duration: 0.45), .wait(forDuration: hold), .moveTo(y: H, duration: 0.6)]))
    let bot = SKSpriteNode(color: .black, size: CGSize(width: W, height: bar)); bot.anchorPoint = .zero; bot.position = CGPoint(x: 0, y: -bar); cardLayer.addChild(bot)
    bot.run(.sequence([.moveTo(y: 0, duration: 0.45), .wait(forDuration: hold), .moveTo(y: -bar, duration: 0.6)]))
    let ts = min(44, W / 11, (W - 60) / (CGFloat(max(1, c.0.count)) * 0.6))
    let show = SKAction.sequence([.wait(forDuration: 0.25), .fadeIn(withDuration: 0.5), .wait(forDuration: hold - 0.65), .fadeOut(withDuration: 0.5)])
    let t = SKLabelNode(fontNamed: FONTB); t.text = c.0; t.fontSize = ts; t.fontColor = c.2; t.verticalAlignmentMode = .center; t.position = CGPoint(x: W / 2, y: cy); t.alpha = 0; cardLayer.addChild(t); t.run(show)
    let rule = SKSpriteNode(color: hex("c9a86a"), size: CGSize(width: 140, height: 1.5)); rule.position = CGPoint(x: W / 2, y: cy - ts * 0.62 - 4); rule.alpha = 0; cardLayer.addChild(rule); rule.run(show)
    let s = SKLabelNode(fontNamed: FONTR); s.text = c.1; s.fontSize = min(15, W / 42); s.fontColor = hex("b9b3a8"); s.verticalAlignmentMode = .center; s.position = CGPoint(x: W / 2, y: cy - ts * 0.62 - 22); s.alpha = 0; cardLayer.addChild(s); s.run(show)
    cardLayer.run(.sequence([.wait(forDuration: 3.05), .run { [weak self] in self?.nextCard() }])) }
  // ----- first light: nobody goes without being named; then the day, its weather, and how many of you there are. A band of low sun crosses once
  func dawnCards() { guard let g = game, !shotMode else { return }
    for v in g.s.survivors where !v.alive && g.s.flags["mourn_" + v.name] == nil { g.s.flags["mourn_" + v.name] = 1; titleCard(v.name.uppercased(), "did not see day \(g.s.day)", hex("c9685c")) }
    let n = g.alive.count, wx = g.s.weather, t = Int(g.outdoorTemp(8).rounded())
    let marks: [Int: (String, String)] = [7: ("ONE WEEK", "nobody thought the house would last this long"), 14: ("TWO WEEKS", "the street has learned there are people here"), 21: ("THREE WEEKS", "the days are getting longer, or it feels that way"), 30: ("A MONTH", "a month of nights, and still the stove")]
    if n > 0, let m = marks[g.s.day], g.s.flags["mark\(g.s.day)"] == nil { g.s.flags["mark\(g.s.day)"] = 1; titleCard(m.0, m.1, GOLD) }   // the milestones, marked once
    if n > 0 { titleCard("DAY \(g.s.day)", wx.prefix(1).uppercased() + String(wx.dropFirst()) + "  ·  \(t)° outside  ·  " + (n == 1 ? "one of you left" : "\(n) of you"), hex("efe0c0")) }
    let sun = SKSpriteNode(texture: glowTex); sun.size = CGSize(width: W * 1.3, height: H * 2.2); sun.blendMode = .add; sun.alpha = 0; sun.zPosition = 40; sun.position = CGPoint(x: -W * 0.6, y: H * 0.5); addChild(sun)
    sun.run(.sequence([.group([.moveTo(x: W * 1.6, duration: 2.2), .sequence([.fadeAlpha(to: 0.3, duration: 1.1), .fadeOut(withDuration: 1.1)])]), .removeFromParent()])) }
  func nightCard() { guard let g = game else { return }
    let out = g.alive.first(where: { g.s.survivors[$0].job == "scav" && g.s.survivors[$0].dest != "" }), gs = g.alive.filter { g.s.survivors[$0].job == "guard" }.map { g.s.survivors[$0].name }
    var a = "Nobody goes out"; if let i = out, let p = g.place(g.s.survivors[i].dest) { a = g.s.survivors[i].name + " goes out to the " + p.name }
    titleCard("NIGHT \(g.s.day)", a + "  ·  " + (gs.isEmpty ? "nobody on guard" : gs.joined(separator: " and ") + " on guard"), hex("c9d2e6")) }
}
