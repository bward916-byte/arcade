import SpriteKit
import UIKit

// The person panel (tap a face twice), the supplies panel (tap the stock counts), and what can be done for one person,
// shared by the panel and the quick buttons along the bottom.
let SUPPLY_GROUPS: [(String, [String])] = [
  ("FOOD AND WATER", ["meal", "canned", "raw", "water"]), ("MEDICAL", ["bandage", "meds"]),
  ("MATERIALS", ["wood", "scrap", "parts", "cloth", "fuel"]), ("COMFORT", ["books"]),
  ("WEAPONS", ["knife", "bat", "pistol", "rifle", "ammo", "scope", "silencer"]),
  ("TOOLS", ["lockpick", "crowbar", "shovel", "cutters", "backpack", "rucksack", "medbag"])]

// What each thing does, as the game counts it. Shown when it is tapped in the supplies or the backpack.
let ITEM_INFO: [String: String] = ["meal": "a hot meal · +70 food and lifts the spirits", "canned": "+45 food · with the stove, a tin and a water make two hot meals in the night",
  "raw": "+18 food · eaten raw it can make someone sick", "water": "everyone drinks each night", "bandage": "+25 health · +40 with a medic or the first-aid manual · +15 more with a medic's bag",
  "meds": "breaks a fever · in Ashwinter it also eases a heavy dose", "books": "+24 spirits for one reader · then the pages are kindling",
  "wood": "the stove burns two at a time · about four a night keeps the house warm", "fuel": "feeds the stove when the wood runs out", "scrap": "for the workbench", "parts": "for the workbench", "cloth": "for the workbench: masks, bandages, a warmer coat",
  "knife": "a blade · quiet, but it hits lighter than a bat", "bat": "hits harder than a knife · the blow is heard nearby", "pistol": "loud · needs rounds", "rifle": "loud, long and hard-hitting · needs rounds", "ammo": "rounds for the pistol or the rifle",
  "scope": "the rifle hits more often", "silencer": "a shot is heard in the next room, not the whole building", "lockpick": "opens a locked cupboard quietly, slowly", "crowbar": "breaks open a locked cupboard or a bolted door, loudly",
  "shovel": "digs through rubble far faster", "cutters": "cuts the chain on a gate", "backpack": "+3 in the pack", "rucksack": "+3 in the pack", "medbag": "a bandage does more"]
func itemInfo(_ id: String) -> String { if let t = ITEM_INFO[id] { return t }; if let gd = gearDef(id) { return gd.slot + " · " + gd.note }; return "" }

func needCol(_ v: Double) -> String { return v < 25 ? "c8443a" : (v < 50 ? "e0b860" : "6aa86a") }

extension GameScene {
  // ----- what can be done for someone
  func personEat(_ i: Int, _ k: String) { guard let g = game, g.has(k) else { return }; let v = g.s.survivors[i]
    if v.hunger >= 95 { say(v.name + " is not hungry · it would be wasted"); return }
    let r = g.eat(i, [k]); say(r.hasPrefix("Ate") ? v.name + " " + r.lowercased() : r); Sound.shared.tap() }
  func personTreat(_ i: Int) { guard let g = game, g.has("bandage") else { return }; let v = g.s.survivors[i]
    if v.health > 90 { say(v.sick ? "A bandage will not break a fever · it needs medicine, warmth and rest" : "No need"); return }
    g.add("bandage", -1); let medic = g.alive.contains(where: { g.s.survivors[$0].trait == "medic" }) || g.s.flags["need_manual"] == 2
    g.s.survivors[i].health = clamp(v.health + (medic ? 40 : 25) + (g.has("medbag") ? 15 : 0), 0, 100); say(medic ? "Bandaged, and properly" : "Bandaged"); Sound.shared.found() }
  func personMeds(_ i: Int) { guard let g = game, g.has("meds") else { return }; let v = g.s.survivors[i]
    if !v.sick && v.rad < 40 { say(g.s.camp == "ash" ? "Medicine is kept for a fever, or a heavy dose" : "Medicine is kept for a fever"); return }
    g.add("meds", -1); if v.sick { g.s.survivors[i].sick = false; say(v.name + " took the medicine · the fever will break") } else { g.s.survivors[i].rad = clamp(v.rad - 25, 0, 100); say(v.name + " took the iodine from the medicine box · the dose eases") }; Sound.shared.found() }
  func personRead(_ i: Int) { guard let g = game, g.has("books") else { return }; let v = g.s.survivors[i]
    if v.morale >= 90 { say(v.name + " is in good spirits already"); return }
    g.add("books", -1); g.s.survivors[i].morale = clamp(v.morale + 24, 0, 100); g.add("wood", 1); say(v.name + " read it cover to cover · the pages are kindling now"); Sound.shared.found() }

  // ----- one person, everything about them
  func drawPerson() { guard let g = game, g.s.survivors.indices.contains(sel) else { go(.home); return }; let i = sel, v = g.s.survivors[i]
    let st = g.status(v), r = panel(v.name.uppercased(), st); pen = ui
    // who: the figure, large, with what they are wearing
    let fx = r.minX + 10, fy = r.maxY - 104, fs: CGFloat = 96   // their face, framed like a photograph pinned up
    box(fx - 3, fy - 3, fs + 6, fs + 6, fill: hex("d8d0b8"), stroke: hex("6a6250"), r: 3); box(fx, fy, fs, fs, fill: hex("14161a"), r: 2)
    if extraOn("live"), extraOn("hero"), let lf = LiveFace(figLookNamed(heroLookFor(v.name, v.gear ?? []), v.gear ?? []), fs - 4, morale: v.morale, tired: v.fatigue < 30) { lf.node.position = CGPoint(x: fx + fs / 2, y: fy + fs / 2); ui.addChild(lf.node); liveFace = lf }   // alive: it breathes, looks about, blinks and winks
    else { let face = portrait(i, fs - 4); face.position = CGPoint(x: fx + fs / 2, y: fy + fs / 2); ui.addChild(face) }
    let vg = SKCropNode(); vg.maskNode = SKSpriteNode(color: .white, size: CGSize(width: fs - 4, height: fs - 4)); vg.position = CGPoint(x: fx + fs / 2, y: fy + fs / 2); vg.zPosition = 1; ui.addChild(vg)   // an old photograph: dark in the corners, lamp light from one side
    for (dx, dy) in [(CGFloat(-1), CGFloat(-1)), (1, -1), (-1, 1), (1, 1)] { let c = SKSpriteNode(texture: softTex); c.color = .black; c.colorBlendFactor = 1; c.size = CGSize(width: fs * 0.95, height: fs * 0.95); c.alpha = dy < 0 ? 0.6 : 0.42; c.position = CGPoint(x: dx * fs * 0.52, y: dy * fs * 0.52); vg.addChild(c) }
    let wl = SKSpriteNode(texture: glowTex); wl.color = hex("ffcf90"); wl.colorBlendFactor = 1; wl.blendMode = .add; wl.alpha = 0.13; wl.size = CGSize(width: fs * 1.3, height: fs * 1.3); wl.position = CGPoint(x: fs * 0.3, y: fs * 0.25); vg.addChild(wl)
    let ring = st == "fine" ? GREEN : (["fever", "radiation", "badly hurt", "starving", "freezing", "exhausted"].contains(st) ? RED : GOLD); box(fx - 3, fy - 3, fs + 6, 5, fill: ring.withAlphaComponent(0.85), r: 2)   // a strip under it in the colour of how they are
    dot(fx + fs / 2, fy + fs + 2, 2.6, "8a2a26"); dot(fx + fs / 2 - 0.6, fy + fs + 2.6, 0.9, "e8b0a0")   // the pin
    taps.append((CGRect(x: fx, y: fy, width: fs, height: fs), { self.personSays = self.talkLine(i); self.personSaysT = self.clock; Sound.shared.tap(); self.go(.person) }))   // tap the face and they say what is on their mind
    if personSays != "", clock - personSaysT < 5 { let l = text("\u{201C}" + personSays + "\u{201D}", fx + fs + 14, fy + fs - 6, 11, hex("2a2620"), align: .left, font: FONTR, width: 220); l.verticalAlignmentMode = .top; l.zPosition = 6
      let bh = l.frame.height + 14, bw = min(234, l.frame.width + 16), bb = box(fx + fs + 7, fy + fs - bh + 1, bw, bh, fill: hex("e8e0c8"), stroke: hex("6a6250"), r: 8); bb.zPosition = 5
      let tail = SKShapeNode(path: { let p = CGMutablePath(); p.move(to: CGPoint(x: fx + fs + 8, y: fy + fs - 20)); p.addLine(to: CGPoint(x: fx + fs - 2, y: fy + fs - 30)); p.addLine(to: CGPoint(x: fx + fs + 8, y: fy + fs - 30)); p.closeSubpath(); return p }()); tail.fillColor = hex("e8e0c8"); tail.strokeColor = .clear; tail.zPosition = 5; ui.addChild(tail)
      for n in [l as SKNode, bb, tail] { n.run(.sequence([.wait(forDuration: 4.4), .fadeOut(withDuration: 0.5)])) } }   // the speech bubble, then it fades
    if let (gid, from) = personFly { personFly = nil; let fly = SKNode(); fly.position = from; fly.zPosition = 7; ui.addChild(fly); let old = pen; pen = fly; itemPic(gid, 0, 0); pen = old   // what was given goes to them
      fly.run(.sequence([.group([.move(to: CGPoint(x: fx + fs / 2, y: fy + fs / 2 - 20), duration: 0.35), .sequence([.scale(to: 1.5, duration: 0.17), .scale(to: 0.6, duration: 0.18)])]), .fadeOut(withDuration: 0.12), .removeFromParent()])); Sound.shared.buzz(false) }
    let pv = figure(i); for nm in ["ring", "name", "bar"] { pv.childNode(withName: nm)?.isHidden = true }; pv.setScale(1.8); pv.position = CGPoint(x: r.minX + 124, y: r.minY + 30)   // standing in a pool of lamp light, large enough to see what they wear
    soft(r.minX + 124, r.minY + 92, 84, 150, hex("ffd9a0"), 0.10); soft(r.minX + 124, r.minY + 31, 72, 16, hex("ffe2b0"), 0.16); soft(r.minX + 124, r.minY + 30, 46, 9, .black, 0.5); ui.addChild(pv)
    var ty = fy - 16
    let badge = { (t: String, c: UIColor, fill: String) in let l = self.text(t, r.minX + 14, ty, 11, c, align: .left, font: FONTB); self.box(r.minX + 8, ty - 10, l.frame.width + 12, 20, fill: hex(fill), stroke: c.withAlphaComponent(0.6), r: 6); l.zPosition = 1; ty -= 24 }
    badge(v.trait.uppercased(), GOLD, "3a3320"); text(TRAIT_DESC[v.trait] ?? "", r.minX + 10, ty + 4, 10, DIM, align: .left, font: FONTR, width: 90).verticalAlignmentMode = .top; ty -= 40
    text(QUIRK_DESC[v.quirk] ?? v.quirk, r.minX + 10, ty + 4, 10, hex("a89b7c"), align: .left, font: FONTR, width: 90).verticalAlignmentMode = .top; ty -= 30
    if g.seasoned(i) { badge("SEASONED", hex("e0c070"), "2a2414") }
    // how they are
    let bx = r.minX + 158, bw = min(250, r.width * 0.34); var by = r.maxY - 20
    for (ic, val, lab) in [("hungry", v.hunger, "Food"), ("tired", v.fatigue, "Rest"), ("hurt", v.health, "Health"), ("sad", v.morale, "Spirits")] as [(String, Double, String)] {
      itemPic(ic, bx + 10, by); text(lab, bx + 28, by, 12.5, INK, align: .left); personBar(bx + 86, by - 6, bw - 86, val, needCol(val))
      text("\(Int(val))", bx + bw + 6, by, 10.5, DIM, align: .left, font: FONTR); by -= 28 }
    if g.s.camp == "ash" { itemPic("alert", bx + 10, by); text("Dose", bx + 28, by, 12.5, INK, align: .left); personBar(bx + 86, by - 6, bw - 86, min(100, v.rad), v.rad >= 40 ? "c8443a" : (v.rad >= 20 ? "e0b860" : "8ab06a")); text("\(Int(v.rad))", bx + bw + 6, by, 10.5, DIM, align: .left, font: FONTR); by -= 28 }   // radiation, in Ashwinter
    var notes: [String] = []
    if v.morale <= 8 { notes.append("close to giving up") }
    let fr = g.friends(i).map { g.s.survivors[$0].name }, gr = g.grudges(i).map { g.s.survivors[$0].name }   // who they get on with
    if !fr.isEmpty { notes.append("close to " + fr.joined(separator: ", ")) }; if !gr.isEmpty { notes.append("at odds with " + gr.joined(separator: ", ")) }
    var bxx = r.minX + 178   // the same in faces along the bottom: ringed green for the ones they are close to, red for the ones they are at odds with
    let ties: [(Int, Bool)] = g.friends(i).map { ($0, true) } + g.grudges(i).map { ($0, false) }
    for (k, good) in ties { let col = good ? GREEN : RED
      box(bxx - 13, r.minY + 11, 26, 26, fill: hex("14161a"), stroke: col, r: 13).lineWidth = 1.6; let f = portrait(k, 22); f.position = CGPoint(x: bxx, y: r.minY + 24); ui.addChild(f)
      let mk = SKShapeNode(circleOfRadius: 4.2); mk.fillColor = col; mk.strokeColor = hex("14161a"); mk.lineWidth = 1; mk.position = CGPoint(x: bxx + 10, y: r.minY + 14); mk.zPosition = 2; ui.addChild(mk)
      if good { tilt(bxx + 10, r.minY + 14, 5, 1.3, "14161a", 0).zPosition = 3; tilt(bxx + 10, r.minY + 14, 1.3, 5, "14161a", 0).zPosition = 3 } else { tilt(bxx + 10, r.minY + 14, 5, 1.3, "14161a", 0.785).zPosition = 3; tilt(bxx + 10, r.minY + 14, 5, 1.3, "14161a", -0.785).zPosition = 3 }
      bxx += 31 }
    if v.sick { notes.append("has a fever · medicine breaks it, a bed helps") }
    if g.s.camp != "heat" { let cd = g.coldOf(v, g.indoorTemp(g.s.hour)); if cd > 0.7 { notes.append("freezing indoors") } else if cd > 0.3 { notes.append("cold indoors") } }
    notes.append("warmth \(Int(g.warmth(v) * 100))%  ·  armour \(Int(g.armor(v) * 100))%" + (g.masked(v) ? "  ·  masked" : ""))
    let outs = g.s.flags["outs_\(i)"] ?? 0; notes.append(outs == 0 ? "has not been out yet" : (outs == 1 ? "one night out so far" : "\(outs) nights out so far"))
    let job = v.job == "scav" ? (g.place(v.dest).map { "tonight: out to the " + $0.name } ?? "tonight: going out") : (v.job == "guard" ? "tonight: on guard" : "tonight: sleeping")
    notes.append(job)
    for n in notes { text(n, bx, by, 11, n.hasPrefix("has a fever") || n.hasPrefix("freezing") || n.hasPrefix("close to") ? RED : DIM, align: .left, font: FONTR); by -= 17 }
    // what they wear, and the wardrobe
    let rx = bx + bw + 40, rw = r.maxX - rx - 10; text("WEARING", rx, r.maxY - 16, 11, GOLD, align: .left, font: FONTB)
    let worn = g.worn(v); if worn.isEmpty { text("nothing but their own clothes", rx, r.maxY - 38, 11, DIM, align: .left, font: FONTR) }
    for (k, gd) in worn.prefix(6).enumerated() { let wx = rx + CGFloat(k % 3) * (rw / 3), wy = r.maxY - 42 - CGFloat(k / 3) * 34; itemPic(gd.id, wx + 12, wy); text(gd.name, wx + 28, wy, 9.5, INK, align: .left, font: FONTR, width: rw / 3 - 30) }
    button(rx, r.maxY - 128, 140, 32, "Wardrobe", icon: "coat", size: 12) { self.go(.wardrobe) }
    let wn = g.armOf(i); button(rx + 148, r.maxY - 128, min(170, rw - 148), 32, "Carries: " + (wn == "" ? "nothing" : (ITEM_NAMES[wn] ?? wn).lowercased()), size: 12) { g.armNext(i); Sound.shared.tap(); self.go(.person) }   // one weapon each: a tap gives them the next one free
    // what can be given to them, each with how many there are
    text("GIVE", rx, r.maxY - 150, 11, GOLD, align: .left, font: FONTB)
    let acts: [(String, String, () -> Void)] = [("meal", "Hot meal", { self.personEat(i, "meal") }), ("canned", "Tin", { self.personEat(i, "canned") }), ("raw", "Raw food", { self.personEat(i, "raw") }),
      ("bandage", "Bandage", { self.personTreat(i) }), ("meds", "Medicine", { self.personMeds(i) }), ("books", "Read", { self.personRead(i) })]
    let aw = min(58, (rw + 6) / 6 - 6)
    var best = ""   // the one thing that would do them most good now, ringed in gold
    if v.sick && g.has("meds") { best = "meds" } else if v.rad >= 40 && g.has("meds") { best = "meds" } else if v.health < 60 && g.has("bandage") { best = "bandage" }
    else if v.hunger < 50, let f = ["meal", "canned", "raw"].first(where: { g.has($0) }) { best = f } else if v.morale < 40 && g.has("books") { best = "books" }
    for (k, a) in acts.enumerated() { let n = g.s.inv[a.0] ?? 0, ax = rx + CGFloat(k) * (aw + 6), ay = r.maxY - 214
      if a.0 == best { let gl = SKSpriteNode(texture: softTex); gl.size = CGSize(width: aw * 1.7, height: 80); gl.color = GOLD; gl.colorBlendFactor = 1; gl.blendMode = .add; gl.alpha = 0.22; gl.position = CGPoint(x: ax + aw / 2, y: ay + 26); ui.addChild(gl) }
      if n > 0 { button(ax, ay, aw, 52, "", primary: a.0 == best) { let had = g.s.inv[a.0] ?? 0; a.2(); if (g.s.inv[a.0] ?? 0) < had { self.personFly = (a.0, CGPoint(x: ax + aw / 2, y: ay + 32)) }; self.go(.person) } } else { box(ax, ay, aw, 52, fill: hex("15171a"), stroke: hex("2a2c30"), r: 8) }
      itemPic(a.0, ax + aw / 2, ay + 32); if n <= 0 { box(ax + 2, ay + 2, aw - 4, 48, fill: hex("15171a", 0.6), r: 7) }
      text(a.1, ax + aw / 2, ay + 10, 9.5, n > 0 ? INK : DIM, font: FONTR)
      let bdg = SKShapeNode(circleOfRadius: 8); bdg.fillColor = n > 0 ? hex("3a3320") : hex("1a1c20"); bdg.strokeColor = n > 0 ? GOLD : LINE; bdg.position = CGPoint(x: ax + aw - 8, y: ay + 44); ui.addChild(bdg); text("\(n)", ax + aw - 8, ay + 44, 9, n > 0 ? GOLD : DIM, font: FONTB) }
    // the others, and the way back
    let others = g.alive; if others.count > 1, let at = others.firstIndex(of: i) {
      button(r.maxX - 190, r.minY + 8, 50, 34, "", icon: "prev") { self.sel = others[(at + others.count - 1) % others.count]; self.go(.person) }
      button(r.maxX - 134, r.minY + 8, 50, 34, "", icon: "next") { self.sel = others[(at + 1) % others.count]; self.go(.person) } }
    button(r.maxX - 78, r.minY + 8, 70, 34, "Back") { self.go(.home) }
    if msgT > 0 && msg != "" { let l = text(msg, r.midX + 40, r.minY + 25, 12, INK, font: FONTR); l.zPosition = 2; let bb = box(r.midX + 40 - l.frame.width / 2 - 10, r.minY + 13, l.frame.width + 20, 24, fill: UIColor(white: 0, alpha: 0.85), stroke: hex("c8a860", 0.5), r: 8); bb.zPosition = 1 } }

  // A bar in ten steps, lit from above, with the step it has fallen into a little brighter.
  func personBar(_ x: CGFloat, _ y: CGFloat, _ w: CGFloat, _ val: Double, _ col: String) {
    box(x - 1, y - 1, w + 2, 14, fill: hex("0a0b0d"), stroke: hex("2a2c30"), r: 3); let seg = (w - 9 * 2) / 10, lit = Int((val / 10).rounded(.up))
    for k in 0..<10 { let sx = x + CGFloat(k) * (seg + 2); q(sx, y + 1, seg, 10, "1a1c20"); if k < lit { let a: CGFloat = k == lit - 1 ? 1 : 0.82, s1 = q(sx, y + 1, seg, 10, col, a), s2 = q(sx, y + 7, seg, 3, "ffffff", 0.22)
        if SCREEN_FRESH { s1.alpha = 0; s2.alpha = 0; let w8 = SKAction.wait(forDuration: 0.15 + Double(k) * 0.045); s1.run(.sequence([w8, .fadeAlpha(to: a, duration: 0.08)])); s2.run(.sequence([w8, .fadeAlpha(to: 0.22, duration: 0.08)])) } } } }   // on opening the screen each bar fills, piece by piece

  // ----- everything in the house, by kind
  func drawSupplies() { guard let g = game else { go(.home); return }; let r = panel("SUPPLIES", g.townName); pen = ui
    let c0 = ui.children.count; defer { cascade(from: c0, top: r.maxY - 40, span: r.height - 50) }   // the shelves fill from the top down as the screen opens
    var groups: [(String, [(String, String, Int)])] = []
    let always: Set<String> = ["meal", "canned", "water", "bandage", "meds", "wood"]   // the things a house cannot do without show even when there are none, in red
    for (nm, ids) in SUPPLY_GROUPS { groups.append((nm, ids.map { ($0, ITEM_NAMES[$0] ?? $0, g.s.inv[$0] ?? 0) }.filter { $0.2 > 0 || always.contains($0.0) })) }
    let clothes = GEAR.filter { g.has($0.id) }.map { ($0.id, $0.name, g.s.inv[$0.id] ?? 0) }
    groups.append(("CLOTHES IN THE CUPBOARD", clothes))
    let listed = Set(SUPPLY_GROUPS.flatMap { $0.1 } + GEAR.map { $0.id })
    let other = g.s.inv.keys.sorted().filter { !listed.contains($0) && (g.s.inv[$0] ?? 0) > 0 }.map { ($0, ITEM_NAMES[$0] ?? $0.capitalized, g.s.inv[$0] ?? 0) }
    if !other.isEmpty { groups.append(("OTHER", other)) }
    let found = NEEDS.filter { g.s.flags["need_" + $0.id] == 2 }.map { ($0.id, $0.name, 1) } + (g.s.flags["dog"] == 1 ? [("dog", "A dog", 1)] : [])
    groups.append(("FOUND FOR THE HOUSE", found))
    let built = g.s.built.map { b in (b, RECIPES.first(where: { $0.id == b })?.name ?? b.capitalized, 1) }
    groups.append(("BUILT", built))
    var units: CGFloat = 0; for gr in groups { units += CGFloat(max(1, gr.1.count)) + 1.7 }   // rows as tall as the shelves allow: roomy early on, closing up as the house fills
    let cols = 4, cw = (r.width - 20) / CGFloat(cols), rh: CGFloat = min(26, max(19, (r.height - 84) / (units / CGFloat(cols) * 1.3))); var colH = [CGFloat](repeating: 0, count: cols)
    for (nm, items) in groups { let c = colH.indices.min(by: { colH[$0] < colH[$1] }) ?? 0, x = r.minX + 10 + CGFloat(c) * cw; var y = r.maxY - 14 - colH[c]
      text(nm, x + 4, y, 10.5, GOLD, align: .left, font: FONTB); q(x + 4, y - 9, cw - 16, 1, "c8b898", 0.18); y -= 22; let y0 = y
      if items.isEmpty { text(nm == "BUILT" ? "nothing yet" : (nm.hasPrefix("FOUND") ? "nothing yet" : "none"), x + 8, y, 10.5, DIM, align: .left, font: FONTR); y -= rh }
      for it in items { let none = it.2 == 0 && !(nm == "FOUND FOR THE HOUSE" || nm == "BUILT"), on = supplyPick == it.0
        if on { box(x + 2, y - rh / 2 + 1, cw - 10, rh - 2, fill: hex("3a3320", 0.8), stroke: GOLD, r: 5) } else { box(x + 2, y - rh / 2 + 1, cw - 10, rh - 2, fill: hex("ffffff", 0.035), r: 5) }   // each thing on its own faint tile
        itemPic(it.0, x + 14, y); if none { box(x + 2, y - 10, 24, 20, fill: hex("15171a", 0.6), r: 4) }
        text(it.1, x + 34, y, rh > 23 ? 13 : 11.5, none ? RED : INK, align: .left, font: FONTR, width: cw - 70); if !(nm == "FOUND FOR THE HOUSE" || nm == "BUILT") { text("\(it.2)", x + cw - 14, y, 12.5, none ? RED : INK, align: .right, font: FONTB) }
        let id = it.0; if itemInfo(id) != "" { taps.append((CGRect(x: x, y: y - rh / 2, width: cw - 6, height: rh), { self.supplyPick = self.supplyPick == id ? "" : id; Sound.shared.tap(); self.go(.supplies) })) }; y -= rh }
      if !items.isEmpty { let sh = SKSpriteNode(texture: softTex); sh.size = CGSize(width: cw - 4, height: 14); sh.color = .black; sh.colorBlendFactor = 1; sh.alpha = 0.35; sh.position = CGPoint(x: x + cw / 2 - 4, y: y + rh / 2 - 6); ui.addChild(sh)
        let plank = box(x + 2, y + rh / 2 - 4, cw - 10, 4, fill: hex("5a4630"), stroke: hex("2a2018"), r: 1.5); plank.lineWidth = 0.6; _ = y0 }   // a shelf under each kind
      colH[c] = r.maxY - 14 - y + 8 }
    // what the stores come to, as the house counts them
    let al = g.alive.count, drink = g.s.camp == "heat" ? Int((Double(al) * 0.5 + (g.s.day > 8 ? 0.5 : 0)).rounded(.up)) : (al + 1) / 2, wd = g.s.inv["wood"] ?? 0, nights = wd / 4 + (g.s.inv["fuel"] ?? 0) / 2
    if supplyPick != "" { let wh = g.places.filter { g.known($0.id) && $0.id != "relay" && (g.s.left[$0.id] == nil ? $0.loot.contains(supplyPick) : (g.s.left[$0.id] ?? []).contains(supplyPick)) }.prefix(3).map { $0.name }   // and where more of it turns up, among the places on the map
      let t = (ITEM_NAMES[supplyPick] ?? supplyPick.capitalized) + " · " + itemInfo(supplyPick) + (wh.isEmpty ? "" : "  ·  turns up at " + wh.joined(separator: ", ")); let l = text(t, r.minX + 16, r.minY + 25, 11.5, GOLD, align: .left, font: FONTR, width: r.width - 140); l.zPosition = 1 }
    else { text("\(al) to feed  ·  the house drinks \(drink) water a night" + (g.s.camp == "heat" ? "" : (nights <= 0 ? "  ·  not enough wood for a night" : (nights == 1 ? "  ·  wood for about one night" : "  ·  wood for about \(nights) nights"))) + "  ·  tap a thing to see what it does", r.minX + 16, r.minY + 25, 11, DIM, align: .left, font: FONTR) }
    button(r.maxX - 98, r.minY + 8, 90, 34, "Back") { self.go(.home) } }
}
