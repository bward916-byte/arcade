import SpriteKit
import UIKit

// The morning report, whoever is at the door, and how to play: each with a picture, and fewer words.
let INTROS: [String: String] = [
  "Willow": "A woman in running shoes at first light, breathing hard. She says her name is Willow and she can be anywhere in the district in ten minutes.",
  "Eli": "A young man with a first-aid bag that is mostly empty. He is Eli; he was a nurse. He asks if anyone here is hurt before he asks to come in.",
  "Nora": "Nora, from the bakery on Mill Lane, with a frying pan tied to her pack. She can make a meal out of almost nothing, she says, and she is very hungry.",
  "Bruno": "A big man called Bruno, a docker, hands raw from the cold. He says he can carry anything, and asks very quietly for somewhere to sleep.",
  "Tess": "Tess, who barely speaks above a whisper. She has been sleeping in the library. She moves without making a sound."
]
extension GameScene {
  func mark(_ tone: Int, _ x: CGFloat, _ y: CGFloat) {   // good, bad, worth noticing, or plain
    if tone == 1 { tilt(x - 2.4, y - 1.6, 2, 5, "9ccc8c", 0.75); tilt(x + 1.8, y + 0.6, 2, 9.5, "9ccc8c", -0.6) }
    else if tone == 2 { poly([(x - 5, y - 4), (x + 5, y - 4), (x, y + 5.5)], "e0705a"); q(x - 0.6, y - 1.2, 1.2, 3.6, "1a1010"); q(x - 0.6, y - 3, 1.2, 1.1, "1a1010") }
    else if tone == 3 { tilt(x, y, 6.5, 6.5, "e0b860", 0.785) }
    else { dot(x, y, 1.8, "9a958a") } }

  func drawEvent() { guard let g = game, let e = event else { go(.home); return }; let r = panel("AT THE DOOR", "day \(g.s.day)")
    let sw: CGFloat = 170, sh = r.height - 84, scene = SKCropNode(), mask = SKSpriteNode(color: .white, size: CGSize(width: sw, height: sh)); mask.anchorPoint = CGPoint(x: 0, y: 0); scene.maskNode = mask; scene.position = CGPoint(x: r.minX + 24, y: r.minY + 64); ui.addChild(scene); pen = scene
    let sky = skyColors()
    wall(0, 0, sw, sh, "stripes", "3a3028", 51); wall(0, 0, sw, 30, "boards", "2a231d", 52, edges: 3, ao: 0.4); woodPanel(40, 22, 10, sh - 40, "4a3626", 53); woodPanel(120, 22, 10, sh - 40, "4a3626", 54); q(40, sh - 20, 90, 6, "4a3626")
    q(44, 22, 82, sh - 40, "0e0b09"); q(50, 22, 70, sh - 46, sky.0); q(50, 22, 70, (sh - 46) * 0.4, sky.1); soft(85, 50, 170, 150, .white, 0.22); q(50, 22, 70, 9, "15120f"); q(50, 22, 5, sh - 46, "000000", 0.35); q(50, sh - 30, 70, 6, "000000", 0.3)   // the jamb and the head of the opening in shade
    poly([(50, 22), (120, 22), (150, 6), (24, 6)], sky.0, 0.22); box3(44, 18, 82, 4, 6, "4a3626")   // the light from outside lying in on the boards, the threshold worn
    if g.s.camp != "heat" && (g.outdoorTemp(7) < 0 || g.s.weather == "snow") { q(50, 31, 70, 6, "dfe6ee", 0.9); for i in 0..<6 { let f = SKSpriteNode(color: .white, size: CGSize(width: 1.6, height: 1.6)); let x = 52 + CGFloat(seeded(i * 5)) * 66; f.position = CGPoint(x: x, y: sh - 26); scene.addChild(f)
        f.run(.sequence([.wait(forDuration: seeded(i) * 2), .repeatForever(.sequence([.move(to: CGPoint(x: x - 6, y: 34), duration: 2.6 + seeded(i + 4)), .move(to: CGPoint(x: x, y: sh - 26), duration: 0)]))])) } }   // snow lying on the step and coming down behind them
    if g.s.weather == "rain" && e.id != "rain" { for i in 0..<10 { let r0 = SKSpriteNode(color: hex("a8c0d8"), size: CGSize(width: 0.9, height: 9)); r0.alpha = 0.55; r0.zRotation = -0.18; let x0 = 54 + CGFloat(seeded(i * 3 + 1)) * 62; r0.position = CGPoint(x: x0, y: sh - 26); scene.addChild(r0); r0.run(.sequence([.wait(forDuration: seeded(i) * 0.6), .repeatForever(.sequence([.move(to: CGPoint(x: x0 - 4, y: 30), duration: 0.6), .move(to: CGPoint(x: x0, y: sh - 26), duration: 0)]))])) } }   // rain coming down behind whoever is at the door
    func caller(_ x: CGFloat, _ scale: CGFloat, _ seed: Int, _ coat: String) -> SKNode { let n = person(coat, SKINS[(seed * 5 + 2) % 6], "", seed); n.setScale(scale); n.position = CGPoint(x: x, y: 28); scene.addChild(n); return n }
    switch e.id.hasPrefix("barter:") ? "trader" : (e.id.hasPrefix("move:") ? "move" : (e.id.hasPrefix("memo:") ? "stranger" : (["medbeg", "warm", "nurse", "bonesetter", "mapseller", "generator"].contains(e.id) ? "neighbor" : (["boots", "shade", "jerrycan"].contains(e.id) ? "trader" : e.id)))) {
    case "dog": let dn = dogNode(5); dn.setScale(2.2); dn.position = CGPoint(x: 85, y: 30); scene.addChild(dn)   // on the step, waiting
      let rope = SKSpriteNode(color: hex("8a7a5a"), size: CGSize(width: 2, height: 22)); rope.zRotation = 0.6; rope.position = CGPoint(x: 60, y: 92); scene.addChild(rope)
    case "horde": for k in 0..<4 { let n = caller(62 + CGFloat(k) * 16, 0.8, k + 20, "2a2420"); n.alpha = 0.75; n.position.y = 44 }   // far down the street, several of them
    case "move": _ = caller(70, 1.9, 2, "5a5448"); _ = caller(104, 1.7, 6, "476a66")   // the household, packed to go
    case "stranger": let j = g.s.survivors.count, isNew = e.id == "stranger" && j < PEOPLE.count   // the one at the door looks as they will in the house
      let n: SKNode; if isNew { n = person(PEOPLE[j].3, SKINS[j % 6], "", j, hero: heroLookFor(PEOPLE[j].0, [])); n.setScale(1.9); n.position = CGPoint(x: 85, y: 28); scene.addChild(n) } else { n = caller(85, 1.9, 9, "4a4a44") }; limb(n, "armL")?.zRotation = 2.3; limb(n, "armR")?.zRotation = 2.0; limb(n, "foreL")?.zRotation = 0.5; limb(n, "foreR")?.zRotation = 0.6   // hands up, where you can see them
    case "trader": _ = caller(78, 1.9, 4, "54483e")
      if e.id == "boots" { for k in 0..<3 { cyl(100 + CGFloat(k) * 8, 28, 6, 10, ["3a2a1e", "6e6a60", "42301f"][k]); cyl(100 + CGFloat(k) * 8, 28, 9, 3.5, "2a2018", vertical: false) } }   // boots on the step
      else if e.id == "jerrycan" { box3(100, 28, 16, 20, 5, "8a2a1e"); q(104, 48, 8, 2.4, "3a3a3e"); tilt(108, 38, 14, 1.4, "5a1a14", 0.8) }   // the jerrycan, red, its spout
      else if e.id == "shade" { cyl(98, 28, 28, 10, "c8ccd0", vertical: false); q(98, 33, 28, 1, "ffffff", 0.6) }   // a roll of silver sheeting
      else { q(100, 28, 24, 20, "6a5438"); q(100, 40, 24, 1.5, "3a2c1c"); q(110, 28, 3, 20, "94805a", 0.7) }
    case "neighbor": _ = caller(85, 1.9, 6, e.id == "nurse" ? "b8b4a8" : "3e4650")   // the nurse in her pale apron
      if e.id == "bonesetter" { rr(102, 28, 20, 13, "1a1a1e", 4, "0a0a0c"); q(108, 40, 8, 2.4, "6a6a6e") }   // his doctor's bag on the step
      else if e.id == "mapseller" { rr(102, 28, 18, 14, "6a5438", 3, "2a2016"); for k in 0..<3 { tilt(108 + CGFloat(k) * 3, 44, 10, 3, "e8e0c8", 0.3 + CGFloat(k) * 0.2) } }   // a satchel with maps rolled in it
    case "kids": _ = caller(72, 1.25, 7, "6a4b5c"); _ = caller(100, 1.1, 12, "476a66")
    case "woodtrade": _ = caller(76, 1.9, 10, "4a5248"); let pn = SKNode(); pn.setScale(1.8); pn.position = CGPoint(x: 106, y: 44); scene.addChild(pn); pen = pn; icon("parts", 0, 0); pen = scene
    case "rain": for i in 0..<16 { tilt(54 + CGFloat(seeded(i * 3 + 1)) * 62, 40 + CGFloat(seeded(i * 5 + 2)) * (sh - 80), 1.2, 14, "a8c0d8", -0.18, 0.6) }; q(74, 28, 22, 18, "5a6a76"); q(72, 45, 26, 2.5, "7a8a96"); q(76, 40, 18, 4, "8ab0d8", 0.8)
    case "ration": q(52, 30, 66, 30, "2e3a28"); q(52, 58, 40, 14, "2e3a28"); q(54, 60, 14, 9, "8aa0a8", 0.4); dot(62, 30, 6, "0c0c0e"); dot(104, 30, 6, "0c0c0e")   // the truck down the row, its tailboard down
      for k in 0..<3 { let n = caller(60 + CGFloat(k) * 14, 0.7, k + 30, "3a3c38"); n.alpha = 0.8; n.position.y = 34 }
    case "cleansnow": rr(68, 28, 34, 22, "5a5e62", 4, "2a2c2e"); poly([(66, 48), (104, 48), (98, 60), (74, 60)], "eef2f6"); soft(86, 56, 40, 14, .white, 0.4)   // a pot heaped with clean snow on the step
    case "beam": tilt(85, sh * 0.55, 80, 9, "5a4630", 0.35); tilt(85, sh * 0.55, 30, 2, "0c0806", 0.35); for k in 0..<4 { dot(60 + CGFloat(k) * 14, 34, 3, "6a6662") }   // the split beam, plaster fallen under it
    case "windup", "leak": _ = caller(85, 1.9, e.id == "windup" ? 14 : 15, e.id == "windup" ? "5a4a3a" : "4a4e5a")
    case "thief": let n = caller(85, 1.2, 17, "4a4e3a"); n.position.y = 28   // a boy, a tin in his fist
    case "violin": if !shotMode { Sound.shared.violin() }; for k in 0..<4 { let nt = SKLabelNode(fontNamed: FONTB); nt.text = k % 2 == 0 ? "\u{266A}" : "\u{266B}"; nt.fontSize = 14; nt.fontColor = hex("e8e0c8", 0.8); nt.position = CGPoint(x: 64 + CGFloat(k) * 14, y: sh * 0.45 + CGFloat(k % 2) * 12); scene.addChild(nt); nt.run(.repeatForever(.sequence([.moveBy(x: 4, y: 8, duration: 1.4), .moveBy(x: -4, y: -8, duration: 0), .fadeAlpha(to: 0.3, duration: 0.2), .fadeAlpha(to: 0.8, duration: 0.4)]))) }   // music coming over the street
    case "streetlights": if !shotMode { Sound.shared.flareHiss() }; for k in 0..<3 { let lx = 56 + CGFloat(k) * 24; q(lx, 30, 2, sh * 0.5, "1a1a1e"); let lg = SKSpriteNode(texture: glowTex); lg.size = CGSize(width: 40, height: 40); lg.blendMode = .add; lg.position = CGPoint(x: lx + 1, y: 30 + sh * 0.5); scene.addChild(lg); lg.run(.repeatForever(.sequence([.fadeAlpha(to: 0.4, duration: 0.08), .fadeAlpha(to: 1, duration: 0.12), .wait(forDuration: 1.2)]))) }   // lamps along the row, lit and buzzing
    case "watertruck": rr(54, 28, 62, 28, "c8c8c0", 4, "5a5a5a"); cyl(60, 40, 50, 14, "8aa8c0", vertical: false); dot(64, 28, 6, "0c0c0e"); dot(104, 28, 6, "0c0c0e")   // the water truck down the road
    case "crates": for k in 0..<3 { box3(58 + CGFloat(k) * 18, 28, 16, 12 + CGFloat(k % 2) * 4, 5, ["6a5438", "4a5a3a", "5a4a3a"][k]) }; q(50, 28, 70, 3, "4a5a6a", 0.6)   // crates on the wet shore road
    case "sunset": for (k, c) in ["ff8a40", "e0506a", "a060c0"].enumerated() { let a = SKSpriteNode(texture: softTex); a.size = CGSize(width: 90, height: 30); a.color = hex(c); a.colorBlendFactor = 1; a.blendMode = .add; a.alpha = 0.45; a.position = CGPoint(x: 85, y: sh * (0.38 + 0.12 * CGFloat(k))); scene.addChild(a) }   // the sky through the door, every colour
    case "ice": box3(68, 30, 32, 16, 6, "3a6aa8"); q(68, 42, 32, 4, "e8ecee"); for k in 0..<3 { dot(78 + CGFloat(k) * 6, 27, 1.4, "8ab8e0", 0.8) }   // the cool box, dripping
    case "chemist": box3(72, 28, 26, 14, 5, "e8e4dc"); q(80, 33, 10, 3, "c84a3a"); q(83.5, 29.5, 3, 10, "c84a3a")   // the box of bandages on the step, a red cross on it
    case "convoy": box3(70, 28, 30, 18, 6, "4a5a3a"); q(70, 36, 30, 1.4, "2a3a1e"); text("\u{2605}", 85, 38, 9, hex("c8c8b8"), font: FONTB, to: scene)   // the crate at the corner, a star stencilled on it
    case "aurora": for k in 0..<3 { let a = SKSpriteNode(texture: softTex); a.size = CGSize(width: 40, height: sh * 0.7); a.color = hex(["5affaa", "e6466e", "6ae0c8"][k]); a.colorBlendFactor = 1; a.blendMode = .add; a.alpha = 0.5; a.position = CGPoint(x: 62 + CGFloat(k) * 22, y: sh * 0.62); scene.addChild(a); a.run(.repeatForever(.sequence([.fadeAlpha(to: 0.2, duration: 1.4 + Double(k) * 0.3), .fadeAlpha(to: 0.55, duration: 1.6)]))) }   // the lights in the sky, through the open door
    default: let pn = SKNode(); pn.setScale(4.5); pn.position = CGPoint(x: 85, y: 70); scene.addChild(pn); pen = pn; itemPic("radio", 0, 0); pen = scene
    }
    q(0, 0, sw, 24, "2a2018"); q(0, 23, sw, 1, "000000", 0.5); poly([(44, 24), (28, 10), (28, sh - 26), (44, sh - 18)], "4a3322"); q(126, 22, 4, sh - 40, "34281f"); q(40, 22, 4, sh - 40, "34281f"); q(40, sh - 20, 90, 4, "34281f")
    pen = ui
    let tx = r.minX + 210 + (r.width - 234) / 2
    var et = e.text; if e.id == "stranger", g.s.survivors.count < PEOPLE.count, let intro = INTROS[PEOPLE[g.s.survivors.count].0] { et = intro }   // who it is at the door, in a line or two
    text(et, tx, r.midY + 20, 17, INK, font: FONTR, width: min(r.width - 270, 420))
    let done: (Bool) -> Void = { yes in let n0 = g.s.survivors.count, s0 = g.s.signal, m = g.applyEvent(e, yes); self.event = nil; g.save(); self.go(.home); self.say(m)
      if g.s.survivors.count > n0, let nv = g.s.survivors.last { self.titleCard(nv.name.uppercased() + " JOINS YOU", (TRAIT_DESC[nv.trait] ?? "") + (QUIRK_DESC[nv.quirk].map { "  ·  " + $0 } ?? ""), hex("bfe0b0")) }
      if g.s.signal >= SIGNAL_MAX && s0 < SIGNAL_MAX && g.s.flags["bearing"] == nil { g.s.flags["bearing"] = 1; self.titleCard("A BEARING", "The Relay Station is on the map  ·  go at night", GOLD) } }
    if e.no == "" { button(tx - 90, r.minY + 14, 180, 42, e.yes, primary: true, icon: "tick") { done(true) } }
    else { button(tx - 190, r.minY + 14, 180, 42, e.yes, primary: true, icon: "tick") { done(true) }; button(tx + 10, r.minY + 14, 180, 42, e.no, icon: "close") { done(false) } }
  }

  func drawHelp() { if game == nil { gradient("0b0e16", "3a2a26", to: world) }; let r = panel("HOW TO PLAY"); pen = ui
    let rows = ["Tap a person, then tap a thing in the house.", "A gold light means not searched yet. Emptied, it can be broken up for firewood.", "Wood boards the door and the windows.", "NIGHT: each person sleeps, guards or goes out. Tap Carries on a card to change their weapon.", "Out at night: hold an arrow to walk. Tap a box to search, a wardrobe or curtain to hide.", "Most people you meet are frightened. A few are not. Beaten down while already badly hurt, a person dies.", "A raid: send a guard to the door or the window. One with a gun fires through the boards from there.", "Build the radio. Follow the signal to the Relay Station, get to its far door upstairs and knock.", "The cold hurts. A night by the stove takes about four pieces of wood.", "Ash and fever: wear a mask out. The workbench makes a cloth one."]
    let cw = (r.width - 48) / 2, rh = (r.height - 64) / 5
    for (k, line) in rows.enumerated() { let x = r.minX + 24 + CGFloat(k / 5) * cw, y = r.maxY - 24 - CGFloat(k % 5) * rh, ix = x + 14
      box(x, y - rh / 2 + 4, cw - 10, rh - 8, fill: hex("1e2023"), stroke: LINE, r: 6)
      switch k {
      case 0: q(ix - 3.5, y - 9, 7, 9, "5a6a4a"); dot(ix, y + 3.5, 3.6, SKINS[0])
      case 1: dot(ix, y, 4.5, "e0b860")
      case 2: plank(ix, y, 20, 0)
      case 3: icon("moon", ix, y)
      case 4: soft(ix, y, 44, 44, hex("ffb060"), 0.8); q(ix - 5, y - 6, 10, 8, "5a4e3c"); q(ix - 5, y + 2, 10, 2, "463b2d")
      case 5: mark(2, ix, y)
      case 6: q(ix - 5, y - 9, 10, 18, "5a3f2a"); dot(ix + 2.5, y, 1.2, "c8a860"); plank(ix, y + 3, 16, 1)
      case 7: itemPic("radio", ix, y)
      case 8: itemPic("stove", ix, y)
      default: itemPic("ragmask", ix, y)
      }
      let lb = text(line, x + 34, y, 12.5, INK, align: .left, font: FONTR, width: cw - 54); lb.verticalAlignmentMode = .center
      if lb.frame.height > rh - 14 { lb.fontSize = 12.5 * (rh - 14) / lb.frame.height * 0.96; if lb.frame.height > rh - 14 { lb.fontSize = 10 } } }   // a long line is set smaller until it sits inside its box
    button(r.midX - 60, r.minY + 8, 120, 34, "Close") { self.go(self.helpBack) }
  }
}
