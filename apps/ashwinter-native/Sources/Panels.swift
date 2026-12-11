import SpriteKit
import UIKit

// The morning report, whoever is at the door, and how to play: each with a picture, and fewer words.
let INTROS: [String: String] = [
  "Noor": "A woman in running shoes at first light, breathing hard. She says her name is Noor and she can be anywhere in the district in ten minutes.",
  "Teo": "A young man with a first-aid bag that is mostly empty. He is Teo; he was a nurse. He asks if anyone here is hurt before he asks to come in.",
  "Ines": "Ines, from the bakery on Mill Lane, with a frying pan tied to her pack. She can make a meal out of almost nothing, she says, and she is very hungry.",
  "Marek": "A big man called Marek, a docker, hands raw from the cold. He says he can carry anything, and asks very quietly for somewhere to sleep.",
  "Asha": "Asha, who barely speaks above a whisper. She has been sleeping in the library. She moves without making a sound."
]
extension GameScene {
  func mark(_ tone: Int, _ x: CGFloat, _ y: CGFloat) {   // good, bad, worth noticing, or plain
    if tone == 1 { tilt(x - 2.4, y - 1.6, 2, 5, "9ccc8c", 0.75); tilt(x + 1.8, y + 0.6, 2, 9.5, "9ccc8c", -0.6) }
    else if tone == 2 { poly([(x - 5, y - 4), (x + 5, y - 4), (x, y + 5.5)], "e0705a"); q(x - 0.6, y - 1.2, 1.2, 3.6, "1a1010"); q(x - 0.6, y - 3, 1.2, 1.1, "1a1010") }
    else if tone == 3 { tilt(x, y, 6.5, 6.5, "e0b860", 0.785) }
    else { dot(x, y, 1.8, "9a958a") } }

  func drawDawn() { guard let g = game else { return }; let r = panel(g.s.ended == "" ? "DAWN · DAY \(g.s.day)" : "THE NIGHT", g.s.weather)
    // first light over the roofs: the sky going from night to the colour of the day, the sun coming up with rays, the house among the roofs with
    // its chimney smoking if the stove was lit, crows going over, and snow on the ground when it is cold
    let sh: CGFloat = 58, sw = r.width - 40, strip = SKCropNode(), mask = SKSpriteNode(color: .white, size: CGSize(width: sw, height: sh)); mask.anchorPoint = CGPoint(x: 0, y: 0); strip.maskNode = mask; strip.position = CGPoint(x: r.minX + 20, y: r.maxY - sh - 6); ui.addChild(strip); pen = strip
    let warm = g.s.camp == "heat" ? "c86a30" : (g.s.weather == "clear" ? "8a4a2e" : "4a4040")
    for i in 0..<8 { let u = CGFloat(i) / 8; q(0, sh * u, sw, sh / 8 + 1, i < 3 ? warm : (i < 5 ? "3a3440" : "1a2230"), i < 3 ? 0.9 - u : 1) }
    let sx = sw * 0.62; if g.s.weather == "clear" || g.s.camp == "heat" { for k in 0..<7 { tilt(sx, 4, 2.4, sh * 1.6, "ffd8a0", CGFloat(k - 3) * 0.32, 0.12) } }
    soft(sx, 4, 220, 90, hex("ffb060"), g.s.weather == "clear" ? 0.95 : 0.45); dot(sx, 2, 12, "ffe0a0", g.s.weather == "clear" ? 1 : 0.5)
    var bx: CGFloat = 0; var k = g.s.day; while bx < sw { let bw = 10 + CGFloat(seeded(k)) * 18, bh = 6 + CGFloat(seeded(k + 9)) * 20; q(bx, 0, bw, bh, "0a0a0c"); if seeded(k + 3) < 0.2 { q(bx + bw * 0.5, bh, 1, 6, "0a0a0c") }; bx += bw + 1; k += 1 }
    let hx0 = sw * 0.22; q(hx0 - 22, 0, 44, 30, "0a0a0c"); poly([(hx0 - 26, 30), (hx0, 42), (hx0 + 26, 30)], "0a0a0c"); q(hx0 + 10, 34, 6, 12, "0a0a0c"); q(hx0 - 8, 12, 6, 7, g.s.fire > 0 ? "e0a050" : "1a1a1e")
    if g.s.fire > 0 || g.s.built.contains("stove") { puffs(hx0 + 13, 46, 3, 30, to: strip) }
    if g.s.camp != "heat" && (g.outdoorTemp(6) < 0 || g.s.weather == "snow") { q(0, 0, sw, 3, "c8d0d8", 0.6) }
    for c in 0..<3 { let cr = SKShapeNode(path: { let p = CGMutablePath(); p.move(to: CGPoint(x: -4, y: 1)); p.addLine(to: CGPoint(x: 0, y: 0)); p.addLine(to: CGPoint(x: 4, y: 1)); return p }()); cr.strokeColor = hex("0a0a0c"); cr.lineWidth = 1.2
      let y0 = sh * 0.6 + CGFloat(c) * 6; cr.position = CGPoint(x: -10 - CGFloat(c) * 14, y: y0); strip.addChild(cr); cr.run(.repeatForever(.sequence([.moveTo(x: sw + 20, duration: 14 + Double(c) * 2), .moveTo(x: -20, duration: 0)])))
      cr.run(.repeatForever(.sequence([.scaleY(to: -0.6, duration: 0.25), .scaleY(to: 1, duration: 0.25)]))) }
    pen = ui
    let lines = g.s.report.isEmpty ? [ReportLine(text: "A quiet night.", tone: 0)] : g.s.report, lh = min(24, (r.height - 138) / CGFloat(max(6, lines.count))); var y = r.maxY - sh - 26
    for l in lines.prefix(14) { let lb = text(l.text, r.midX + 8, y, min(15, lh * 0.66), [INK, GREEN, RED, GOLD][min(3, l.tone)], font: l.tone == 0 ? FONTR : FONT); mark(l.tone, r.midX + 8 - lb.frame.width / 2 - 13, y); y -= lh }
    button(r.midX - 70, r.minY + 8, 140, 38, "OK", primary: true) { if g.s.ended != "" { self.go(.end); return }; self.event = self.shotMode ? nil : g.rollEvent(); self.go(self.event == nil ? .home : .event) }
  }

  func drawEvent() { guard let g = game, let e = event else { go(.home); return }; let r = panel("AT THE DOOR", "day \(g.s.day)")
    let sw: CGFloat = 170, sh = r.height - 84, scene = SKCropNode(), mask = SKSpriteNode(color: .white, size: CGSize(width: sw, height: sh)); mask.anchorPoint = CGPoint(x: 0, y: 0); scene.maskNode = mask; scene.position = CGPoint(x: r.minX + 24, y: r.minY + 64); ui.addChild(scene); pen = scene
    let sky = skyColors()
    wall(0, 0, sw, sh, "stripes", "3a3028", 51); wall(0, 0, sw, 30, "boards", "2a231d", 52, edges: 3, ao: 0.4); woodPanel(40, 22, 10, sh - 40, "4a3626", 53); woodPanel(120, 22, 10, sh - 40, "4a3626", 54); q(40, sh - 20, 90, 6, "4a3626")
    q(44, 22, 82, sh - 40, "0e0b09"); q(50, 22, 70, sh - 46, sky.0); q(50, 22, 70, (sh - 46) * 0.4, sky.1); soft(85, 50, 170, 150, .white, 0.22); q(50, 22, 70, 9, "15120f")
    if g.s.camp != "heat" && (g.outdoorTemp(7) < 0 || g.s.weather == "snow") { q(50, 31, 70, 6, "dfe6ee", 0.9); for i in 0..<6 { let f = SKSpriteNode(color: .white, size: CGSize(width: 1.6, height: 1.6)); let x = 52 + CGFloat(seeded(i * 5)) * 66; f.position = CGPoint(x: x, y: sh - 26); scene.addChild(f)
        f.run(.sequence([.wait(forDuration: seeded(i) * 2), .repeatForever(.sequence([.move(to: CGPoint(x: x - 6, y: 34), duration: 2.6 + seeded(i + 4)), .move(to: CGPoint(x: x, y: sh - 26), duration: 0)]))])) } }   // snow lying on the step and coming down behind them
    func caller(_ x: CGFloat, _ scale: CGFloat, _ seed: Int, _ coat: String) -> SKNode { let n = person(coat, SKINS[(seed * 5 + 2) % 6], "", seed); n.setScale(scale); n.position = CGPoint(x: x, y: 28); scene.addChild(n); return n }
    switch e.id.hasPrefix("barter:") ? "trader" : (e.id.hasPrefix("move:") ? "move" : (e.id.hasPrefix("memo:") ? "stranger" : (["medbeg", "warm"].contains(e.id) ? "neighbor" : e.id))) {
    case "dog": let dn = dogNode(5); dn.setScale(2.2); dn.position = CGPoint(x: 85, y: 30); scene.addChild(dn)   // on the step, waiting
      let rope = SKSpriteNode(color: hex("8a7a5a"), size: CGSize(width: 2, height: 22)); rope.zRotation = 0.6; rope.position = CGPoint(x: 60, y: 92); scene.addChild(rope)
    case "horde": for k in 0..<4 { let n = caller(62 + CGFloat(k) * 16, 0.8, k + 20, "2a2420"); n.alpha = 0.75; n.position.y = 44 }   // far down the street, several of them
    case "move": _ = caller(70, 1.9, 2, "5a5448"); _ = caller(104, 1.7, 6, "476a66")   // the household, packed to go
    case "stranger": let j = g.s.survivors.count, isNew = e.id == "stranger" && j < PEOPLE.count   // the one at the door looks as they will in the house
      let n: SKNode; if isNew { n = person(PEOPLE[j].3, SKINS[j % 6], "", j, hero: heroLookFor(PEOPLE[j].0, [])); n.setScale(1.9); n.position = CGPoint(x: 85, y: 28); scene.addChild(n) } else { n = caller(85, 1.9, 9, "4a4a44") }; limb(n, "armL")?.zRotation = 2.3; limb(n, "armR")?.zRotation = 2.0; limb(n, "foreL")?.zRotation = 0.5; limb(n, "foreR")?.zRotation = 0.6   // hands up, where you can see them
    case "trader": _ = caller(78, 1.9, 4, "54483e"); q(100, 28, 24, 20, "6a5438"); q(100, 40, 24, 1.5, "3a2c1c"); q(110, 28, 3, 20, "94805a", 0.7)
    case "neighbor": _ = caller(85, 1.9, 6, "3e4650")
    case "kids": _ = caller(72, 1.25, 7, "6a4b5c"); _ = caller(100, 1.1, 12, "476a66")
    case "woodtrade": _ = caller(76, 1.9, 10, "4a5248"); let pn = SKNode(); pn.setScale(1.8); pn.position = CGPoint(x: 106, y: 44); scene.addChild(pn); pen = pn; icon("parts", 0, 0); pen = scene
    case "rain": for i in 0..<16 { tilt(54 + CGFloat(seeded(i * 3 + 1)) * 62, 40 + CGFloat(seeded(i * 5 + 2)) * (sh - 80), 1.2, 14, "a8c0d8", -0.18, 0.6) }; q(74, 28, 22, 18, "5a6a76"); q(72, 45, 26, 2.5, "7a8a96"); q(76, 40, 18, 4, "8ab0d8", 0.8)
    default: let pn = SKNode(); pn.setScale(4.5); pn.position = CGPoint(x: 85, y: 70); scene.addChild(pn); pen = pn; itemPic("radio", 0, 0); pen = scene
    }
    q(0, 0, sw, 24, "2a2018"); q(0, 23, sw, 1, "000000", 0.5); poly([(44, 24), (28, 10), (28, sh - 26), (44, sh - 18)], "4a3322"); q(126, 22, 4, sh - 40, "34281f"); q(40, 22, 4, sh - 40, "34281f"); q(40, sh - 20, 90, 4, "34281f")
    pen = ui
    let tx = r.minX + 210 + (r.width - 234) / 2
    var et = e.text; if e.id == "stranger", g.s.survivors.count < PEOPLE.count, let intro = INTROS[PEOPLE[g.s.survivors.count].0] { et = intro }   // who it is at the door, in a line or two
    text(et, tx, r.midY + 20, 17, INK, font: FONTR, width: min(r.width - 270, 420))
    let done: (Bool) -> Void = { yes in let n0 = g.s.survivors.count, s0 = g.s.signal, m = g.applyEvent(e, yes); self.event = nil; g.save(); self.go(.home); self.say(m)
      if g.s.survivors.count > n0, let nv = g.s.survivors.last { self.titleCard(nv.name.uppercased() + " JOINS YOU", TRAIT_DESC[nv.trait] ?? "", hex("bfe0b0")) }
      if g.s.signal >= SIGNAL_MAX && s0 < SIGNAL_MAX { self.titleCard("A BEARING", "The Relay Station is on the map  ·  go at night", GOLD) } }
    if e.no == "" { button(tx - 90, r.minY + 14, 180, 42, e.yes, primary: true) { done(true) } }
    else { button(tx - 190, r.minY + 14, 180, 42, e.yes, primary: true) { done(true) }; button(tx + 10, r.minY + 14, 180, 42, e.no) { done(false) } }
  }

  func drawHelp() { if game == nil { gradient("0b0e16", "3a2a26", to: world) }; let r = panel("HOW TO PLAY"); pen = ui
    let rows = ["Tap a person, then tap a thing in the house.", "A gold dot means not searched yet.", "Wood boards the door and the windows.", "NIGHT: each person sleeps, guards, or goes out.", "Out at night: tap to walk, tap a box to search, tap HIDE to hide. Get back to the door.", "Most people you meet are frightened. A few are not.", "A raid: send a guard to the door or the window.", "Build the radio. Follow the signal to the Relay Station."]
    let cw = (r.width - 48) / 2, rh = (r.height - 64) / 4
    for (k, line) in rows.enumerated() { let x = r.minX + 24 + CGFloat(k / 4) * cw, y = r.maxY - 24 - CGFloat(k % 4) * rh, ix = x + 14
      box(x, y - rh / 2 + 4, cw - 10, rh - 8, fill: hex("1e2023"), stroke: LINE, r: 6)
      switch k {
      case 0: q(ix - 3.5, y - 9, 7, 9, "5a6a4a"); dot(ix, y + 3.5, 3.6, SKINS[0])
      case 1: dot(ix, y, 4.5, "e0b860")
      case 2: plank(ix, y, 20, 0)
      case 3: icon("moon", ix, y)
      case 4: soft(ix, y, 44, 44, hex("ffb060"), 0.8); q(ix - 5, y - 6, 10, 8, "5a4e3c"); q(ix - 5, y + 2, 10, 2, "463b2d")
      case 5: mark(2, ix, y)
      case 6: q(ix - 5, y - 9, 10, 18, "5a3f2a"); dot(ix + 2.5, y, 1.2, "c8a860"); plank(ix, y + 3, 16, 1)
      default: itemPic("radio", ix, y)
      }
      let lb = text(line, x + 34, y, 12.5, INK, align: .left, font: FONTR, width: cw - 54); lb.verticalAlignmentMode = .center }
    button(r.midX - 60, r.minY + 8, 120, 34, "Close") { self.go(self.helpBack) }
  }
}
