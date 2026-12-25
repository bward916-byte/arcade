import SpriteKit
import UIKit

// The bars at the top and bottom of the house screen, and the town map: pictures first, few words.
extension GameScene {
  // ----- small pictures, drawn about their middle
  func icon(_ what: String, _ cx: CGFloat, _ cy: CGFloat) {
    switch what {
    case "food": q(cx - 4, cy - 5, 8, 10, "a85a44"); q(cx - 4, cy - 1.5, 8, 3, "e8e0c8", 0.85); q(cx - 4, cy + 4, 8, 1, "d8d0b8")
    case "water": q(cx - 3, cy - 6, 6, 9, "6a9ab8"); q(cx - 1.2, cy + 3, 2.4, 3, "c8d8e0"); q(cx - 3, cy - 2, 6, 1.5, "ffffff", 0.35)
    case "wood": dot(cx, cy, 5.2, "7a5a3a"); dot(cx, cy, 2.8, "a8845a"); dot(cx, cy, 1, "6a4a2c")
    case "scrap": tilt(cx, cy, 11, 3, "8a8e94", 0.6); tilt(cx, cy, 11, 3, "6a6e74", -0.6)
    case "parts": for t in 0..<6 { let a = CGFloat(t) * 1.047; tilt(cx + cos(a) * 5, cy + sin(a) * 5, 3, 3, "9a9ea4", a) }; dot(cx, cy, 4.4, "9a9ea4"); dot(cx, cy, 1.8, "1a1c1e")
    case "meds": rr(cx - 5, cy - 5, 10, 10, "e8e0d8", 2, "6a6258"); q(cx - 1.2, cy - 3.5, 2.4, 7, "c84a3a"); q(cx - 3.5, cy - 1.2, 7, 2.4, "c84a3a")
    case "sun": dot(cx, cy, 3.4, "e0b860"); for t in 0..<8 { let a = CGFloat(t) * 0.785; tilt(cx + cos(a) * 6, cy + sin(a) * 6, 2.4, 1, "e0b860", a) }
    case "moon": dot(cx, cy, 4.6, "d8d4c8"); dot(cx + 2.4, cy + 1.4, 4, "0c0d10")
    case "temp": q(cx - 1, cy - 4, 2, 9, "c8c2b6"); dot(cx, cy - 4.5, 2.4, "c8c2b6")
    case "rain": dot(cx - 3, cy + 2, 3.2, "8a9098"); dot(cx + 1, cy + 3.4, 3.8, "8a9098"); dot(cx + 4.5, cy + 2, 2.8, "8a9098"); tilt(cx - 2.5, cy - 4, 1, 4, "8ab0d8", -0.3); tilt(cx + 2.5, cy - 4, 1, 4, "8ab0d8", -0.3)
    case "snow", "storm": dot(cx - 3, cy + 2, 3.2, "8a9098"); dot(cx + 1, cy + 3.4, 3.8, "8a9098"); dot(cx + 4.5, cy + 2, 2.8, "8a9098"); dot(cx - 3, cy - 3.5, 1.1, "e8e8e8"); dot(cx + 1, cy - 5, 1.1, "e8e8e8"); dot(cx + 4.5, cy - 3, 1.1, "e8e8e8")
    case "fog", "haze", "smoke": for l in 0..<3 { q(cx - 6 + CGFloat(l % 2) * 2, cy - 4 + CGFloat(l) * 4, 11, 1.6, what == "haze" ? "d0a060" : "8a9098", 0.9) }
    default: break
    } }

  // ----- what a button does, drawn on it: about 20 points across
  func actIcon(_ what: String, _ cx: CGFloat, _ cy: CGFloat, _ c: String) {
    if let nm = ["sneak": "ic_sneak", "throw": "ic_throw", "fist": "ic_fight", "out": "ic_exit"][what], let t = propTex(nm) { let s = SKSpriteNode(texture: t); s.size = CGSize(width: 24, height: 24); s.position = CGPoint(x: cx, y: cy); s.color = hex(c); s.colorBlendFactor = 0.6; pen.addChild(s); return }
    switch what {
    case "sneak":   // two footprints, set down one at a time
      for k in 0..<2 { let sx: CGFloat = k == 0 ? -4.5 : 4.5, sy: CGFloat = k == 0 ? -3 : 4
        let e = SKShapeNode(ellipseOf: CGSize(width: 5.5, height: 8.5)); e.fillColor = hex(c); e.strokeColor = .clear; e.position = CGPoint(x: cx + sx, y: cy + sy + 2); pen.addChild(e); dot(cx + sx, cy + sy - 4.6, 2.1, c) }
    case "fist": rr(cx - 8.5, cy - 6, 6, 6, c, 2); rr(cx - 6, cy - 5, 13, 11, c, 3); q(cx - 2.6, cy + 1.5, 1, 4, "14110e", 0.6); q(cx + 0.6, cy + 1.5, 1, 4, "14110e", 0.6); q(cx + 3.8, cy + 1.5, 1, 4, "14110e", 0.6)
    case "door": rr(cx - 6.5, cy - 10, 13, 20, "6a4a30", 1.5); q(cx - 4, cy - 7, 8, 6, "5a3e28"); q(cx - 4, cy + 1, 8, 6, "5a3e28"); dot(cx + 3.6, cy - 0.5, 1.3, "d8b868")
    case "window": rr(cx - 9, cy - 8, 18, 16, "5a7088", 1.5); q(cx - 0.7, cy - 8, 1.4, 16, "14110e"); q(cx - 9, cy - 0.7, 18, 1.4, "14110e")
    case "throw": dot(cx + 5, cy + 4, 3.2, c); for k in 0..<4 { let u = CGFloat(k); dot(cx - 9 + u * 3.6, cy - 6 + u * 3.4 - u * u * 0.35, 1, c, 0.35 + 0.15 * u) }   // a stone, and the arc it came by
    case "out": rr(cx + 1, cy - 9, 10, 18, "6a4a30", 1.5); dot(cx + 3.6, cy, 1.1, "d8b868"); q(cx - 8, cy - 1, 8, 2, c); poly([(cx - 12, cy), (cx - 7, cy + 4.5), (cx - 7, cy - 4.5)], c)
    default: break
    } }

  // ----- a face for each card: drawn once from the same person who walks the house, then kept
  func portrait(_ i: Int, _ size: CGFloat) -> SKNode { guard let g = game, g.s.survivors.indices.contains(i) else { return SKNode() }; let v = g.s.survivors[i]
    let key = "\(i)|" + v.coat + "|" + (v.gear ?? []).joined(separator: ",")
    if portraitTex[key] == nil, extraOn("live"), extraOn("hero"), let t = figPortrait(figLookNamed(heroLookFor(v.name, v.gear ?? []), v.gear ?? []), 240) { portraitTex[key] = t }
    if portraitTex[key] == nil { let n = figure(i); n.childNode(withName: "ring")?.isHidden = true; n.childNode(withName: "name")?.isHidden = true; n.childNode(withName: "bar")?.isHidden = true
      n.setScale(6); let holder = SKNode(); holder.addChild(n)
      let crop = heroOf(n) != nil ? CGRect(x: -40, y: 278, width: 80, height: 80) : CGRect(x: -60, y: 250, width: 120, height: 120)   // the captured figure is slighter: closer in on the head and shoulders
      if let vw = view, let t = vw.texture(from: holder, crop: crop) { portraitTex[key] = t } }
    if let t = portraitTex[key] { let s = SKSpriteNode(texture: t); s.size = CGSize(width: size, height: size); return s }
    let f = SKShapeNode(circleOfRadius: size * 0.3); f.fillColor = hex(SKINS[i % 6]); f.strokeColor = hex("14120f"); return f }

  func drawHud() { guard let g = game else { return }; let s = g.s, L = max(safeL, 12) + 4, R = W - max(safeR, 12) - 4; pen = ui
    q(0, H - 42, W, 42, "0a0c10", 0.94); q(0, H - 42, W, 1, "c8b898", 0.12); q(0, H - 43, W, 1, "000000", 0.5)
    text("DAY \(s.day)", L, H - 21, 19, INK, align: .left, font: FONTB)
    let night = s.hour < 6.5 || s.hour > 18.5; icon(night ? "moon" : "sun", L + 80, H - 21); text(time12(s.hour), L + 92, H - 21, 15, GOLD, align: .left)
    let t = Int(g.indoorTemp(s.hour).rounded()), bad = t < 6 || t > 34; icon("temp", L + 166, H - 21); text("\(t)°", L + 174, H - 21, 15, t < 6 ? hex("8ec0f0") : (bad ? RED : INK), align: .left)   // cold in ice blue, heat in red
    if s.weather == "clear" { icon(night ? "moon" : "sun", L + 222, H - 21) } else { icon(s.weather, L + 222, H - 21) }
    text(s.weather, L + 234, H - 21, 13, hex("c8c2b6"), align: .left, font: FONTR); text(g.homeTier > 0 ? SHELTERS[g.homeTier].name + " · " + g.townName : g.townName, L + 282, H - 21, 12, g.homeTier > 0 ? GOLD : DIM, align: .left, font: FONTR)
    if s.hour >= 18.5 { let ng = SKSpriteNode(texture: softTex); ng.size = CGSize(width: 120, height: 54); ng.color = GOLD; ng.colorBlendFactor = 1; ng.blendMode = .add; ng.alpha = 0.18 + 0.12 * CGFloat(sin(clock * 3)); ng.position = CGPoint(x: R - 39, y: H - 22); ui.addChild(ng) }   // at dusk the way into the night glows
    button(R - 84, H - 37, 84, 30, "GO OUT", primary: true, size: 13) { self.goOut() }
    button(R - 78 - 62, H - 37, 54, 30, "", on: fast, size: 13) { self.fast.toggle(); self.go(.home) }
    let fc = fast ? "dff0d8" : "efe8dc", fx = R - 113, fy0 = H - 22; poly([(fx - 9, fy0 - 5), (fx - 9, fy0 + 5), (fx - 2, fy0)], fc); poly([(fx, fy0 - 5), (fx, fy0 + 5), (fx + 7, fy0)], fc, fast ? 1 : 0.35)
    let zx = R - 78 - 62 - 46 - 44, close = zoomHome > ZOOM_MIN + 0.1   // the zoom button: close on one person, or the house as large as it goes across
    button(zx, H - 37, 38, 30, "", on: close) { self.zoomHome = close ? ZOOM_MIN : 1.5; UserDefaults.standard.set(Double(self.zoomHome), forKey: "ashwinter_zoom"); self.go(.home) }
    let zr = SKShapeNode(circleOfRadius: 5.2); zr.fillColor = .clear; zr.strokeColor = hex("efe8dc"); zr.lineWidth = 1.6; zr.position = CGPoint(x: zx + 17, y: H - 20.5); ui.addChild(zr)
    tilt(zx + 23.2, H - 27.4, 6.5, 2.2, "efe8dc", -0.85); q(zx + 14.4, H - 21.1, 5.2, 1.3, "efe8dc"); if !close { q(zx + 16.35, H - 23.1, 1.3, 5.2, "efe8dc") }
    button(R - 78 - 62 - 46, H - 37, 38, 30, "", size: 13) { self.go(.pause) }; q(R - 171, H - 27, 3, 10, "efe8dc"); q(R - 166, H - 27, 3, 10, "efe8dc")
    if let nd = g.activeNeed {   // what the house needs, and where it might be found, just above the bottom bar until it is found
      let wh = g.needPlaces(nd).filter { g.known($0.id) }.prefix(2).map { $0.name }, t = "NEEDED · " + nd.name.lowercased() + (wh.isEmpty ? " · somewhere past the map's edge" : " · " + wh.joined(separator: " / "))
      let tw = CGFloat(t.count) * 5.6 + 24; box(L - 2, 62, tw, 18, fill: hex("1a1610", 0.85), stroke: hex("8a6a2a"), r: 6); dot(L + 8, 71, 2.6, "e0b860"); text(t, L + 15, 71, 10, GOLD, align: .left, font: FONTR) }   // low on the left, clear of the room labels and of what is said at the top
    q(0, 0, W, 58, "000000", 0.6); q(0, 57, W, 1, "c8b898", 0.12)
    var x = L
    // the cards share the room the counts and the buttons leave: with a full house they close up to a face and a name
    var cntW: CGFloat = 28; for n in [g.food, s.inv["water"] ?? 0, s.inv["wood"] ?? 0, s.inv["scrap"] ?? 0, s.inv["parts"] ?? 0, s.inv["meds"] ?? 0] { cntW += CGFloat("\(n)".count) * 8 + 26 }
    let nAlive = max(1, g.alive.count), room = R - L - cntW - 62 - (g.has("bandage") || g.has("meds") ? 64 : 0), cardW = min(98, max(44, (room / CGFloat(nAlive)).rounded(.down) - 6)), tight = cardW < 80
    for i in s.survivors.indices where s.survivors[i].alive { let v = s.survivors[i], w: CGFloat = cardW
      box(x, 5, w, 48, fill: hex("202327"), stroke: i == sel ? GOLD : LINE, r: 7)
      let st = g.status(v); var stc = RED; if st == "fine" { stc = GREEN } else if ["tired", "hungry", "low", "hurt", "cold"].contains(st) { stc = GOLD }
      if tight { let ring = SKShapeNode(circleOfRadius: 15); ring.fillColor = hex("14161a"); ring.strokeColor = stc; ring.lineWidth = 1.6; ring.position = CGPoint(x: x + w / 2, y: 33); ui.addChild(ring)
        let face = portrait(i, 30); face.position = CGPoint(x: x + w / 2, y: 33); ui.addChild(face); text(v.name, x + w / 2, 13, 9.5, INK, width: 0)
        box(x + 6, 7.5, w - 12, 3, fill: hex("0a0b0d"), r: 1.5); box(x + 6, 7.5, max(2, (w - 12) * CGFloat(v.health / 100)), 3, fill: hex(needCol(v.health)), r: 1.5)   // a close card still shows how hurt they are
        taps.append((CGRect(x: x, y: 0, width: w, height: 58), { if self.sel == i { self.go(.person) } else { self.sel = i; self.go(.home) } })); x += w + 6; continue }
      let ring = SKShapeNode(circleOfRadius: 15); ring.fillColor = hex("14161a"); ring.strokeColor = stc; ring.lineWidth = 1.2; ring.position = CGPoint(x: x + 20, y: 29); ui.addChild(ring)
      let face = portrait(i, 30); face.position = CGPoint(x: x + 20, y: 29); ui.addChild(face)
      text(v.name, x + 40, 43, 13, INK, align: .left); text(st, x + 40, 12, 10, stc, align: .left, font: FONTR); if g.s.camp == "ash" && v.rad >= 10 && st != "radiation" { text("dose \(Int(v.rad))", x + w - 8, 12, 9, v.rad >= 30 ? GOLD : DIM, align: .right, font: FONTR) }   // in Ashwinter, the dose they carry
      for (k, val) in [v.health, v.hunger, v.fatigue].enumerated() { let by = 32 - CGFloat(k) * 6; q(x + 39.5, by - 0.5, w - 47, 4.5, "050506"); q(x + 40, by, w - 48, 3.5, "1a1c20"); let fw = (w - 48) * CGFloat(val / 100); let fill = q(x + 40, by, fw, 3.5, ["d8644e", "e0b860", "6a9ad0"][k]); q(x + 40, by + 2.3, fw, 1, "ffffff", 0.28); if val < 25 { q(x + 40, by, fw, 3.5, "ff3020", 0.35) }
        let key = "\(i)_\(k)", old = CARD_BARS[key] ?? val; CARD_BARS[key] = val   // a bar that has just changed (a meal, a blow, a night's sleep) slides to its new length and lights, green up or red down
        if !shotMode, abs(old - val) > 0.8, val > 0.5 { fill.xScale = CGFloat(old / val); let sl = SKAction.scaleX(to: 1, duration: 0.5); sl.timingMode = .easeOut; fill.run(sl)
          let fl = q(x + 40, by - 1, (w - 48) * CGFloat(max(old, val) / 100), 5.5, old < val ? "9aff9a" : "ff8a7a", 0.7); fl.run(.sequence([.fadeOut(withDuration: 0.6), .removeFromParent()])) } }
      if i == sel { btnIcon("person", x + w - 10, 46, "c8a860") }   // tapped again, the chosen one opens up
      taps.append((CGRect(x: x, y: 0, width: w, height: 58), { if self.sel == i { self.go(.person) } else { self.sel = i; self.go(.home) } })); x += w + 6 }
    button(x + 2, 9, 50, 40, "EAT", size: 13) { if let g = self.game, g.s.survivors.indices.contains(self.sel) {   // whoever is hungriest eats; the one chosen if it is close
        var who = self.sel; if let h = g.alive.min(by: { g.s.survivors[$0].hunger < g.s.survivors[$1].hunger }), g.s.survivors[h].hunger < g.s.survivors[who].hunger - 0.5 { who = h }
        if g.s.survivors[who].hunger > 85 { self.say("Nobody is hungry enough to eat yet · it would be wasted"); self.go(.home); return }   // food is not thrown at the full
        let kinds = ["meal", "canned", "raw"], had = kinds.map { g.s.inv[$0] ?? 0 }; let r = g.eat(who); if r.hasPrefix("Ate") { HUD_FLY = who; HUD_FLY_ITEM = kinds.enumerated().first(where: { (g.s.inv[$0.element] ?? 0) < had[$0.offset] })?.element ?? "canned" }; self.say(r.hasPrefix("Ate") ? g.s.survivors[who].name + " " + r.lowercased() : r); self.go(.home) } }
    if HUD_FLY >= 0 && !shotMode { var xx = L; for i in s.survivors.indices where s.survivors[i].alive { if i == HUD_FLY {   // what was eaten goes from the stores to the one who ate it
          let fly = SKNode(); fly.position = CGPoint(x: ["bandage", "meds"].contains(HUD_FLY_ITEM) ? R - 28 : R - cntW + 16, y: 30); fly.zPosition = 6; fly.setScale(0.8); ui.addChild(fly); let old = pen; pen = fly; itemPic(HUD_FLY_ITEM, 0, 0); pen = old
          let mv = SKAction.move(to: CGPoint(x: xx + min(20, cardW / 2), y: 30), duration: 0.45); mv.timingMode = .easeInEaseOut
          fly.run(.sequence([.group([mv, .sequence([.scale(to: 1.2, duration: 0.22), .scale(to: 0.5, duration: 0.23)])]), .fadeOut(withDuration: 0.1), .removeFromParent()])) }; xx += cardW + 6 } }; HUD_FLY = -1
    if g.has("books") { let bx = x + (g.has("bandage") ? 122 : 58); button(bx, 9, 54, 40, "READ", size: 13) { if let g = self.game, g.s.survivors.indices.contains(self.sel) { let v = g.s.survivors[self.sel]   // a book, read cover to cover: lifts the spirits a long way, and then it is gone for kindling
        if v.morale >= 90 { self.say(v.name + " is in good spirits already") } else { g.add("books", -1); g.s.survivors[self.sel].morale = clamp(v.morale + 24, 0, 100); g.add("wood", 1); self.say(v.name + " read it cover to cover · the pages are kindling now"); Sound.shared.found(); self.go(.home) } } } }
    if let mv = movableHere(g) { let mx = x + 58 + (g.has("bandage") ? 64 : 0) + (g.has("books") ? 60 : 0); button(mx, 9, 58, 40, placing == mv.id ? "CANCEL" : "MOVE", on: placing == mv.id, size: 13) { if self.placing == mv.id { self.placing = ""; self.say("Left where it is") } else { self.placing = mv.id; self.say("Tap the floor where the " + mv.name.lowercased() + " should go") }; self.go(.home) } }
    let dosed = g.s.survivors.indices.contains(sel) && !g.s.survivors[sel].sick && g.s.survivors[sel].rad >= 40
    if g.has("bandage") && !(g.has("meds") && g.s.survivors.indices.contains(sel) && (g.s.survivors[sel].sick || dosed)) { button(x + 58, 9, 58, 40, "TREAT", size: 13) { if let g = self.game { if g.s.survivors[self.sel].health > 90 { self.say(g.s.survivors[self.sel].sick ? "A bandage will not break a fever · it needs medicine, warmth and rest" : "No need") } else { g.add("bandage", -1); HUD_FLY = self.sel; HUD_FLY_ITEM = "bandage"; let medic = g.alive.contains(where: { g.s.survivors[$0].trait == "medic" }) || g.s.flags["need_manual"] == 2; g.s.survivors[self.sel].health = clamp(g.s.survivors[self.sel].health + (medic ? 40 : 25) + (g.has("medbag") ? 15 : 0), 0, 100); self.say(medic ? "Bandaged, and properly" : "Bandaged") }; self.go(.home) } } }
    if g.has("meds"), g.s.survivors.indices.contains(sel), g.s.survivors[sel].sick || dosed { button(x + 58, 9, 58, 40, "MEDS", size: 13) { if let g = self.game { g.add("meds", -1); HUD_FLY = self.sel; HUD_FLY_ITEM = "meds"; if g.s.survivors[self.sel].sick { g.s.survivors[self.sel].sick = false; self.say(g.s.survivors[self.sel].name + " took the medicine · the fever will break") } else { g.s.survivors[self.sel].rad = clamp(g.s.survivors[self.sel].rad - 25, 0, 100); self.say(g.s.survivors[self.sel].name + " took the iodine from the medicine box · the dose eases") }; self.go(.home) } } }   // medicine given now, not left for the night
    let counts: [(String, Int)] = [("food", g.food), ("water", s.inv["water"] ?? 0), ("wood", s.inv["wood"] ?? 0), ("scrap", s.inv["scrap"] ?? 0), ("parts", s.inv["parts"] ?? 0), ("meds", s.inv["meds"] ?? 0)]
    do { var cw: CGFloat = 0; for c in counts { cw += CGFloat("\(c.1)".count) * 8 + 26 }; button(R - cw - 14, 26, cw + 14, 24, "") { self.go(.supplies) } }   // the counts are a button: everything in the house, by kind
    var cxr = R - 8; for c in counts.reversed() { let l = text("\(c.1)", 0, 38, 13, c.1 > 0 ? INK : DIM, align: .left); cxr -= l.frame.width; l.position.x = cxr; icon(c.0, cxr - 8, 38); countPop(c.0, c.1, l); cxr -= 26 }   // laid out from the right, each count as wide as its number, so two digits never run into the next picture
    var tl: [String] = []; for k in s.inv.keys.sorted() where !["canned", "raw", "meal", "water", "wood", "scrap", "parts", "meds"].contains(k) { let n = s.inv[k] ?? 0, nm = (ITEM_NAMES[k] ?? k).lowercased(); tl.append(n > 1 ? nm + " \(n)" : nm) }
    text(tl.joined(separator: " · "), R, 18, 11, DIM, align: .right, font: FONTR)
    if msgT > 0 { let l = text(msg, W / 2, H - 62, 14, INK); let bw = l.frame.width + 26; let b = box(W / 2 - bw / 2, H - 76, bw, 28, fill: UIColor(white: 0, alpha: 0.75), r: 8); b.zPosition = 1; l.zPosition = 2 }
    if note != "" { let w = min(W * 0.62, 460), nx = W / 2 - w / 2; box(nx, H / 2 - 58, w, 126, fill: hex("d8d0b8"), stroke: hex("6a6250"), r: 4); text(g.townName.uppercased(), nx + 14, H / 2 + 52, 11, hex("5a5446"), align: .left); text(note, W / 2, H / 2 + 4, 14, hex("2a2620"), font: FONTR, width: w - 28); text("tap to go on", nx + w - 12, H / 2 - 48, 10, hex("5a5446"), align: .right, font: FONTR)
      taps.append((CGRect(x: 0, y: 0, width: W, height: H), { self.note = ""; self.go(.home) })) }
  }

  // ----- the town, as someone in the house might have drawn it
  func mapBuilding(_ c: CGPoint, _ floors: Int, _ ok: Bool, _ gold: Bool, _ small: Bool) -> CGFloat { let bw: CGFloat = small ? 11 : 16, st: CGFloat = small ? 3.2 : 4.4, bh = 4 + CGFloat(max(1, min(6, floors))) * st
    let sd: CGFloat = small ? 3 : 4; poly([(c.x + bw / 2 + 1, c.y - 1), (c.x + bw / 2 + 1 + sd, c.y + sd * 0.6), (c.x + bw / 2 + 1 + sd, c.y + bh + 1 + sd * 0.6), (c.x - bw / 2 - 1 + sd, c.y + bh + 1 + sd * 0.6), (c.x - bw / 2 - 1, c.y + bh + 1)], "000000", 0.5)   // its shadow thrown up and to the right
    q(c.x - bw / 2 - 1, c.y - 1, bw + 2, bh + 2, gold ? "e0b860" : "0e0f10"); q(c.x - bw / 2, c.y, bw, bh, ok ? "5a5d5a" : "2e3030"); q(c.x - bw / 2, c.y + bh - 1.5, bw, 1.5, ok ? "7a7d78" : "3a3c3c")
    for f in 0..<max(1, min(6, floors)) { let wy = c.y + 2.6 + CGFloat(f) * st; q(c.x - bw / 2 + 2, wy, 2, 1.8, "14161a"); q(c.x - 1, wy, 2, 1.8, "14161a"); q(c.x + bw / 2 - 4, wy, 2, 1.8, "14161a") }
    return bh }
  // The district seen from above, painted once: dark blocks of buildings between streets that run a little off square, a few wide avenues, the river
  func mapTex(_ w: CGFloat, _ h: CGFloat) -> SKTexture { let key = "map|\(Int(w))|\(Int(h))"; if let t = TEXCACHE[key] { return t }
    let fmt = UIGraphicsImageRendererFormat(); fmt.scale = 2; fmt.opaque = true
    let img = UIGraphicsImageRenderer(size: CGSize(width: w, height: h), format: fmt).image { ctx in let c = ctx.cgContext; var d = Dice(77)
      c.setFillColor(hex("232427").cgColor); c.fill(CGRect(x: 0, y: 0, width: w, height: h))
      c.saveGState(); c.translateBy(x: w / 2, y: h / 2); c.rotate(by: -0.06)
      var yy = -h; var row = 0
      while yy < h { let bh = d.r(26, 44); var xx = -w; var col = 0
        while xx < w { let bw = d.r(34, 70)
          if d.f() < 0.9 { c.setFillColor(hex(["2d2f33", "303236", "2a2c30", "34363a"][Int(d.r(0, 3.99))]).cgColor); c.fill(CGRect(x: xx + 4, y: yy + 4, width: bw - 8, height: bh - 8))
            for _ in 0..<Int(d.r(1, 4)) { c.setFillColor(hex("3a3c40", 0.6).cgColor); c.fill(CGRect(x: xx + d.r(6, bw - 16), y: yy + d.r(6, bh - 14), width: d.r(6, 12), height: d.r(4, 8))) } }
          xx += bw + (col % 5 == 4 ? 10 : 0); col += 1 }
        yy += bh + (row % 4 == 3 ? 9 : 0); row += 1 }
      c.restoreGState()
      let rv = CGMutablePath(); rv.move(to: CGPoint(x: 0, y: h * 0.7)); rv.addCurve(to: CGPoint(x: w, y: h * 0.82), control1: CGPoint(x: w * 0.35, y: h * 0.42), control2: CGPoint(x: w * 0.65, y: h * 1.0))
      c.addPath(rv); c.setStrokeColor(hex("1a2633").cgColor); c.setLineWidth(16); c.strokePath(); c.addPath(rv); c.setStrokeColor(hex("2a3a4c", 0.8).cgColor); c.setLineWidth(10); c.strokePath()
      linGrad(c, CGPoint(x: 0, y: 0), CGPoint(x: 0, y: h * 0.25), UIColor.black.cgColor, 0.35); linGrad(c, CGPoint(x: 0, y: h), CGPoint(x: 0, y: h * 0.75), UIColor.black.cgColor, 0.35) }
    let t = SKTexture(image: img); TEXCACHE[key] = t; return t }
  func drawMap() { guard let g = game else { return }; let r = panel(g.townName.uppercased(), "\(g.s.visited.count) of \(g.places.count) places searched  ·  now: " + g.s.weather + ", \(Int(g.outdoorTemp(23).rounded()))°"), mx = r.minX + 50, mw = r.width - 100, my = r.minY + 56, mh = r.height - 84; pen = ui
    let mapBg = SKSpriteNode(texture: districtTex(r.width - 20, r.height - 50)); mapBg.anchorPoint = .zero; mapBg.position = CGPoint(x: r.minX + 10, y: r.minY + 46); ui.addChild(mapBg); let vg = SKSpriteNode(texture: vignetteTex()); vg.anchorPoint = .zero; vg.position = mapBg.position; vg.size = mapBg.size; vg.color = .black; vg.colorBlendFactor = 1; vg.alpha = 0.7; ui.addChild(vg)
    for f in 1..<3 { let fxp = mapBg.position.x + mapBg.size.width * CGFloat(f) / 3; box(fxp, mapBg.position.y, 1, mapBg.size.height, fill: hex("000000", 0.28)); box(fxp + 1, mapBg.position.y, 1, mapBg.size.height, fill: hex("ffffff", 0.06)) }; let fyp = mapBg.position.y + mapBg.size.height / 2; box(mapBg.position.x, fyp, mapBg.size.width, 1, fill: hex("000000", 0.28)); box(mapBg.position.x, fyp + 1, mapBg.size.width, 1, fill: hex("ffffff", 0.06))   // the creases where it has been folded and folded again   // darker toward its edges, like a lamp held over it   // the district from above: streets, blocks, a river
    let edge = box(r.minX + 10, r.minY + 46, r.width - 20, r.height - 50, fill: .clear, stroke: hex("3a3c40"), r: 6); edge.lineWidth = 1
    let cpx = r.maxX - 30, cpy = r.maxY - 22; poly([(cpx, cpy + 12), (cpx - 3, cpy), (cpx + 3, cpy)], "c8b898", 0.7); poly([(cpx, cpy - 12), (cpx - 3, cpy), (cpx + 3, cpy)], "5a5448", 0.7); text("N", cpx, cpy + 18, 8, hex("c8b898", 0.7), font: FONTB)
    func pt(_ id: String) -> CGPoint { let p = g.pos(id); return CGPoint(x: mx + p.x * mw, y: my + (1 - min(1, p.y)) * mh) }
    // The town nobody has walked yet lies in the dark; what is known stands out of it.
    do { let lit = [pt("home")] + g.places.filter { g.known($0.id) }.map { pt($0.id) }, cell: CGFloat = 26, bx0 = mapBg.position.x, by0 = mapBg.position.y, nx = Int(mapBg.size.width / cell), ny = Int(mapBg.size.height / cell)
      for ix in 0...nx { for iy in 0...ny { let c = CGPoint(x: bx0 + (CGFloat(ix) + 0.5) * cell, y: by0 + (CGFloat(iy) + 0.5) * cell); var near = CGFloat(9999); for p in lit { near = min(near, hypot(p.x - c.x, p.y - c.y)) }
          if near > 70, c.x < bx0 + mapBg.size.width - 8, c.y < by0 + mapBg.size.height - 8 { let f = SKSpriteNode(texture: softTex); f.color = hex("06080c"); f.colorBlendFactor = 1; f.size = CGSize(width: cell * 2.6, height: cell * 2.6); f.alpha = min(0.72, (near - 70) / 110 * 0.6 + 0.2); f.position = c; ui.addChild(f) } } } }
    // Roads follow the streets: along one, round the corner, up the next. The same corner whichever way it is walked.
    for p in g.places where g.known(p.id) && p.danger >= 4 && !(g.s.visited.contains(p.id) && (g.s.left[p.id] ?? []).isEmpty) { let c = pt(p.id)   // the bad ground round a dangerous place: fallen buildings, scorch, a fire still going
      soft(c.x, c.y + 4, 90, 60, .black, 0.4); let fg = SKSpriteNode(texture: glowTex); fg.size = CGSize(width: 60, height: 40); fg.color = hex("c84a20"); fg.colorBlendFactor = 1; fg.blendMode = .add; fg.alpha = 0.22; fg.position = CGPoint(x: c.x + 18, y: c.y + 14); ui.addChild(fg)
      for k in 0..<7 { let a = Double(k) * 0.9 + seeded(k + p.name.count), d = 22 + CGFloat(seeded(k * 3 + p.name.count)) * 18, rx = c.x + cos(a) * d * 1.3, ry = c.y + 8 + sin(a) * d * 0.7, w = 6 + CGFloat(seeded(k + 5)) * 8; poly([(rx - w, ry - 3), (rx + w, ry - 3), (rx + w * 0.5, ry + 3), (rx - w * 0.3, ry + 4)], k % 2 == 0 ? "4a4844" : "3a3632", 0.95); dot(rx + w * 0.3, ry, 1.2, "6a6660") } }
    let mc0 = ui.children.count; defer { cascade(from: mc0, around: pt("home"), reach: mw * 0.6) }   // opening the map, the places come up outward from home, nearest first
    // No lines between places: somewhere that can be reached tonight is lit; somewhere cut off says what is in the way.
    var cutOff: [String: String] = [:]; for rd in g.roads { let bl = g.blocked(rd); if bl == "" { continue }; let mk = rd.need != "" && !g.has(rd.need) && RECIPES.contains(where: { $0.id == rd.need }) ? " (bench)" : ""; for id in [rd.a, rd.b] where !g.reachable(id) && cutOff[id] == nil { cutOff[id] = bl + mk } }
    let many = g.places.filter { g.known($0.id) }.count > 14
    let hp = pt("home"); soft(hp.x + 4, hp.y + 4, 30, 24, .black, 0.5); box3(hp.x - 8, hp.y - 1, 16, 8, 4, "e0b860"); poly([(hp.x - 10, hp.y + 7), (hp.x, hp.y + 15), (hp.x + 10, hp.y + 7)], "c89a40"); poly([(hp.x - 10, hp.y + 7), (hp.x, hp.y + 15), (hp.x, hp.y + 13), (hp.x - 7, hp.y + 7)], "f0d080"); q(hp.x - 2, hp.y - 1, 4, 6, "3a3020"); q(hp.x + 3, hp.y + 2, 3, 3, "ffd890"); let hg = SKSpriteNode(texture: glowTex); hg.size = CGSize(width: 40, height: 40); hg.blendMode = .add; hg.alpha = 0.5; hg.position = CGPoint(x: hp.x + 4.5, y: hp.y + 3.5); ui.addChild(hg); text("home", hp.x, hp.y - 9, 10, GOLD)   // a light on at home
    for p in g.places where g.known(p.id) { let c = pt(p.id), ok = g.reachable(p.id), seen = g.s.visited.contains(p.id), empty = seen && (g.s.left[p.id] ?? []).isEmpty && p.id != "relay"
      let danger = ["safe", "quiet", "some risk", "risky", "dangerous", "deadly"][min(5, p.danger)]
      var need = false; if let nd = g.activeNeed, nd.at.contains(p.id) { need = true }
      let bh = mapBuilding(c, p.floors, ok && !empty, p.id == "relay" || need, many)
      if many && !empty && g.s.flags["refill_" + p.id] != nil { let gd = SKShapeNode(circleOfRadius: 2.6); gd.fillColor = GOLD; gd.strokeColor = .clear; gd.glowWidth = 2; gd.position = CGPoint(x: c.x - 9, y: c.y + bh + 3); ui.addChild(gd); gd.run(.repeatForever(.sequence([.fadeAlpha(to: 0.3, duration: 0.7), .fadeAlpha(to: 1, duration: 0.7)]))) }   // worth another look, on a crowded map: a gold light
      if seen && many && p.id != "relay" { tilt(c.x + 8, c.y + bh + 2, 3, 1.4, empty ? "6a6a6a" : "9ccc8c", -0.8); tilt(c.x + 11, c.y + bh + 3.5, 6, 1.4, empty ? "6a6a6a" : "9ccc8c", 0.9) }   // a tick over somewhere already searched
      if p.id == "relay" { q(c.x - 0.8, c.y + bh, 1.6, 26, "c8b898"); tilt(c.x - 4, c.y + bh + 8, 1, 18, "c8b898", 0.25, 0.7); tilt(c.x + 4, c.y + bh + 8, 1, 18, "c8b898", -0.25, 0.7); let rl = SKShapeNode(circleOfRadius: 2); rl.fillColor = hex("ff3a2a"); rl.strokeColor = .clear; rl.glowWidth = 3; rl.position = CGPoint(x: c.x, y: c.y + bh + 27); ui.addChild(rl); rl.run(.repeatForever(.sequence([.fadeAlpha(to: 0.15, duration: 0.6), .fadeAlpha(to: 1, duration: 0.15), .wait(forDuration: 0.5)]))) }   // the relay's mast with its red light beating
      // each place on its own label: the name, and under it in the same label how dangerous it is, so no label hides another's words
      var dc = hex("a8c8a0"); if empty { dc = DIM } else if p.danger >= 4 { dc = RED } else if p.danger == 3 { dc = GOLD }; var hint: [String] = []; for it in p.loot { let k = ["canned": "food", "raw": "food", "water": "water", "wood": "wood", "meds": "medicine", "bandage": "medicine", "parts": "parts"][it] ?? ""; if k != "" && !hint.contains(k) { hint.append(k) } }   // what people say is there
      var dl = empty ? "picked clean" : (seen ? danger + " · been" : danger + (hint.isEmpty ? "" : " · " + hint.prefix(2).joined(separator: ", "))); if !empty && g.s.flags["refill_" + p.id] != nil { dl = "worth another look"; dc = GOLD }; if need, let nd = g.activeNeed { dl = "NEEDED: " + nd.name.lowercased(); dc = GOLD }
      if !ok { dl = cutOff[p.id] ?? "no way there yet"; dc = hex("c87a6a") }   // cut off: say why
      if g.burnt(p.id) { dl = "burned down"; dc = DIM } else if g.raided(p.id) && ok { dl = "raiders moved in"; dc = RED }   // the town changing on its own (World.swift)
      if g.burnt(p.id) { mapBurnt(c, bh) } else if g.raided(p.id) && ok { mapFlag(c, bh) }
      if g.s.signal >= SIGNAL_MAX && g.roads.contains(where: { $0.flag == "relay" && ($0.a == p.id || $0.b == p.id) }) && p.id != "relay" { dl = "the road to the relay"; dc = GOLD }   // with the bearing, where the way out begins
      let nl = text(p.name, c.x, c.y - 8, many ? 8 : 10.5, !ok ? DIM : (many ? dc : INK));  nl.zPosition = 0.5; var pw = nl.frame.width, pbot = c.y - 8 - nl.frame.height / 2 - 2
      if !many { let sl = text(dl, c.x, c.y - 19, 8.5, dc, font: FONTR); sl.zPosition = 0.5; pw = max(pw, sl.frame.width); pbot = c.y - 19 - sl.frame.height / 2 - 2 }
      let pill = box(c.x - pw / 2 - 4, pbot, pw + 8, c.y - 8 + nl.frame.height / 2 + 2 - pbot, fill: hex("15161a", 0.86), stroke: hex(ok ? "4a4c50" : "2a2c30"), r: 4); pill.zPosition = 0.3
      if ok { taps.append((CGRect(x: c.x - 44, y: c.y - 26, width: 88, height: bh + 30), { for k in g.s.survivors.indices where g.s.survivors[k].job == "scav" { g.s.survivors[k].job = "sleep"; g.s.survivors[k].dest = "" }; g.s.survivors[self.planFor].job = "scav"; g.s.survivors[self.planFor].dest = p.id; g.s.survivors[self.planFor].busy = 0; g.s.survivors[self.planFor].doing = ""; self.startWalkOut(self.planFor) })) } }
    button(r.minX + 16, r.minY + 8, 100, 34, "Cancel") { self.go(.home) }
    text("Tap a place for " + g.s.survivors[planFor].name + " to go to now", r.midX, r.minY + 25, 13, DIM, font: FONTR)
    if many { var lx = r.maxX - 16; for (t, c) in [("dangerous", RED), ("risky", GOLD), ("safer", hex("a8c8a0"))] { let l = text(t, lx, r.minY + 25, 10, c, align: .right, font: FONTR); lx -= l.frame.width + 14 } }   // what the colours of the names mean
  }
}

// Small pictures of the things you make and wear, for the workbench and the wardrobe.
extension GameScene {
  @discardableResult func halfDisc(_ cx: CGFloat, _ cy: CGFloat, _ r: CGFloat, _ c: String) -> SKShapeNode {
    let p = CGMutablePath(); p.addArc(center: CGPoint(x: cx, y: cy), radius: r, startAngle: 0, endAngle: CGFloat.pi, clockwise: false); p.closeSubpath()
    let n = SKShapeNode(path: p); n.fillColor = hex(c); n.strokeColor = .clear; pen.addChild(n); return n }
  func coatPic(_ cx: CGFloat, _ cy: CGFloat, _ c: String, _ trim: String) {
    poly([(cx - 7, cy - 8), (cx + 7, cy - 8), (cx + 6, cy + 7), (cx - 6, cy + 7)], c); tilt(cx - 8.5, cy, 3.4, 12, c, -0.12); tilt(cx + 8.5, cy, 3.4, 12, c, 0.12); q(cx - 0.4, cy - 8, 0.8, 14, "000000", 0.4); q(cx - 4, cy + 6, 8, 2.6, trim) }
  func itemPic(_ id: String, _ cx: CGFloat, _ cy: CGFloat) {
    // the web game's own icon for it, where it has one
    let alias = ["fancycoat": "g_leather", "woolhat": "g_beanie", "gasmask": "g_helmet"]
    // ic2_: painted for this game (tools/icons/paint.py)
    for nm in ["ic2_" + id, "ic_g_" + id, "ic_" + (alias[id] ?? id)] { if let t = propTex(nm) { let s = SKSpriteNode(texture: t); s.size = CGSize(width: 25, height: 25); s.position = CGPoint(x: cx, y: cy)
        if nm.hasPrefix("ic2_") { soft(cx + 0.8, cy - 10.5, 20, 5.5, .black, 0.5) }; pen.addChild(s)   // a painted thing rests on something: its shadow under it
      if nm.hasPrefix("ic2_"), ["scrap", "knife"].contains(id) { let sp = SKSpriteNode(texture: glowTex); sp.size = CGSize(width: 9, height: 9); sp.color = hex("fffbe8"); sp.colorBlendFactor = 1; sp.blendMode = .add; sp.position = CGPoint(x: id == "scrap" ? 2 : 5, y: id == "scrap" ? 5 : -6); sp.alpha = 0; s.addChild(sp)   // a glint that comes and goes on bright metal
        sp.run(.repeatForever(.sequence([.wait(forDuration: Double.random(in: 0.6...2.2)), .group([.fadeAlpha(to: 0.95, duration: 0.12), .scale(to: 1.6, duration: 0.12)]), .group([.fadeAlpha(to: 0, duration: 0.35), .scale(to: 0.6, duration: 0.35)])]))) }
      return } }
    switch id {
    case "stove": q(cx + 2, cy + 5, 3, 5, "232327"); rr(cx - 7, cy - 7, 14, 12, "2c2c30", 2, "101012"); q(cx - 3, cy - 4, 6, 5, "ff8a28")
    case "aerial": q(cx - 0.8, cy - 9, 1.6, 18, "8a8e94"); q(cx - 8, cy + 5, 16, 1.4, "8a8e94"); q(cx - 5, cy + 1, 10, 1.4, "8a8e94"); q(cx - 3, cy - 3, 6, 1.4, "8a8e94")   // a mast with its cross-bars
    case "ragmask": rr(cx - 7, cy - 4, 14, 8, "c8c0b0", 3, "6a6458"); for k in 0..<3 { q(cx - 5, cy - 2 + CGFloat(k) * 2, 10, 0.6, "8a8478") }; tilt(cx - 9, cy + 2, 5, 1, "8a8478", 0.5); tilt(cx + 9, cy + 2, 5, 1, "8a8478", -0.5)   // a folded cloth with ties
    case "snare": dot(cx, cy, 7, "8a8e94"); dot(cx, cy, 5.6, "1e2023"); q(cx - 9, cy - 8, 18, 2.4, "6a5238"); tilt(cx + 6, cy - 3, 9, 1, "8a8e94", 0.9)   // a wire noose pegged to a board
    case "collector": poly([(cx - 8, cy + 8), (cx + 8, cy + 8), (cx + 2, cy + 1), (cx - 2, cy + 1)], "6a7a86"); rr(cx - 5, cy - 8, 10, 9, "4a5a66", 2)
    case "bed": q(cx - 9, cy - 6, 2, 11, "5a5a62"); q(cx + 7, cy - 6, 2, 7, "5a5a62"); q(cx - 9, cy - 3, 18, 3, "8a8478"); q(cx - 8, cy, 6, 3, "c8c2b4"); q(cx - 2, cy, 9, 2.4, "4f5f70")
    case "radio": tilt(cx + 6, cy + 8, 1, 8, "8a8e94", -0.2); rr(cx - 8, cy - 6, 16, 10, "3c3a34", 2); dot(cx + 4, cy - 1, 2, "c8a860"); q(cx - 6, cy - 3, 6, 1, "1a1916"); q(cx - 6, cy - 1, 6, 1, "1a1916")
    case "trap": q(cx - 9, cy - 6, 18, 2, "5a5e64"); poly([(cx - 8, cy - 4), (cx, cy + 6), (cx - 3, cy - 4)], "8a8e94"); poly([(cx + 8, cy - 4), (cx, cy + 6), (cx + 3, cy - 4)], "8a8e94")
    case "shovel": tilt(cx + 1, cy + 2, 2, 14, "8a6a44", 0.5); tilt(cx - 4.5, cy - 6, 7, 7, "8a8e94", 0.5)
    case "lockpick": tilt(cx - 2, cy, 1.4, 15, "a8a8ac", 0.3); tilt(cx + 2, cy, 1.4, 13, "8a8a8e", 0.15); q(cx - 4, cy - 8, 8, 3, "5a4630")
    case "crowbar": tilt(cx, cy, 2.4, 17, "8a2a22", 0.6); tilt(cx + 5.5, cy + 7, 5, 2.4, "8a2a22", 0.6)
    case "cutters": tilt(cx - 2, cy - 3, 2.4, 11, "b04a3a", 0.35); tilt(cx + 2, cy - 3, 2.4, 11, "b04a3a", -0.35); tilt(cx - 1.5, cy + 5, 2, 6, "8a8e94", -0.3); tilt(cx + 1.5, cy + 5, 2, 6, "8a8e94", 0.3)
    case "pistol": q(cx - 7, cy + 1, 14, 4, "3a3e42"); tilt(cx - 4, cy - 4, 4.4, 8, "2a2c30", 0.2); q(cx - 1, cy - 1, 3, 2, "2a2c30")
    case "rifle": tilt(cx + 1, cy + 1, 22, 2.4, "3a3e42", 0.5); tilt(cx - 6.5, cy - 3.5, 9, 4.4, "6a4a30", 0.5)
    case "knife": tilt(cx + 3, cy + 3, 3, 10, "c8ccce", 0.8); tilt(cx - 4, cy - 4, 3.4, 7, "5a4630", 0.8)
    case "ammo": rr(cx - 7, cy - 6, 14, 9, "5a5a3a", 1.5, "2a2a1a"); for k in 0..<4 { let bx = cx - 5.5 + CGFloat(k) * 3.6; q(bx, cy + 3, 2.4, 4, "c8a050"); q(bx, cy + 6, 2.4, 1.4, "8a6a3a") }
    case "bat": tilt(cx, cy, 3.6, 18, "a8845a", 0.7); tilt(cx - 5.5, cy - 6.5, 2.4, 5, "5a4630", 0.7)
    case "backpack": q(cx - 2, cy + 7, 4, 2, "3a2e22"); rr(cx - 6, cy - 7, 12, 14, "5a6a4a", 3); q(cx - 4, cy - 4, 8, 5, "4a5a3c")
    case "parka": coatPic(cx, cy, "55683f", "c8b890")
    case "patched": coatPic(cx, cy, "6a5a44", "4a3a2a"); q(cx - 4, cy - 2, 4, 4, "8a6a4a"); q(cx + 2, cy + 3, 3, 3, "4a5a6a")
    case "wool": coatPic(cx, cy, "3a3f4a", "22262e")
    case "padded", "stab", "plate": let c = gearDef(id)?.col ?? "22262a"; poly([(cx - 7, cy - 7), (cx + 7, cy - 7), (cx + 6, cy + 7), (cx + 3, cy + 7), (cx, cy + 3), (cx - 3, cy + 7), (cx - 6, cy + 7)], c)
      if id == "padded" { for l in 0..<3 { q(cx - 6, cy - 4 + CGFloat(l) * 4, 12, 0.8, "5a3a1a") } } else if id == "plate" { q(cx - 5, cy - 4, 10, 7, "5c6350"); q(cx - 5, cy - 6, 3, 2, "3a4030"); q(cx + 2, cy - 6, 3, 2, "3a4030") } else { q(cx - 1, cy - 6, 2, 12, "1a1c20") }
    case "work", "winter", "combat": let c = gearDef(id)?.col ?? "4a3626"; poly([(cx - 6, cy - 7), (cx + 7, cy - 7), (cx + 7, cy - 3), (cx - 1, cy - 3), (cx - 1, cy + 7), (cx - 6, cy + 7)], c); q(cx - 6, cy - 7, 13, 1.5, "1c140c"); if id == "winter" { q(cx - 6, cy + 4, 5, 3, "d8d0c0") }
    case "hardhat": halfDisc(cx, cy - 3, 7.6, "d8b23a"); q(cx - 9, cy - 4, 18, 2, "a8862a")
    case "ushanka": halfDisc(cx, cy - 3, 7.2, "5a4030"); q(cx - 8, cy - 8, 4, 7, "6a5040"); q(cx + 4, cy - 8, 4, 7, "6a5040"); q(cx - 7.5, cy - 4, 15, 2.5, "7a6050")
    case "scope": rr(cx - 8, cy - 2, 16, 5, "2a2c30", 2); dot(cx + 8, cy + 0.5, 2.6, "4a6a8a"); q(cx - 3, cy - 4, 2, 2, "2a2c30"); q(cx + 2, cy - 4, 2, 2, "2a2c30")
    case "silencer": rr(cx - 9, cy - 2.5, 18, 5, "1c1e22", 2); q(cx - 9, cy - 0.5, 18, 1, "3a3e44")
    case "rucksack": rr(cx - 7, cy - 8, 14, 16, "4a5a3a", 3); q(cx - 5, cy - 2, 10, 5, "3a4a2a"); q(cx - 8, cy + 5, 16, 2, "2a2a22")
    case "medbag": rr(cx - 8, cy - 6, 16, 12, "b8281e", 3); q(cx - 1.2, cy - 4, 2.4, 8, "e8e0d0"); q(cx - 4, cy - 1.2, 8, 2.4, "e8e0d0")
    case "fancycoat": coatPic(cx, cy, "6a2a34", "3a1418"); dot(cx + 2, cy + 2, 0.9, "c8a860"); dot(cx + 2, cy - 3, 0.9, "c8a860")
    case "woolhat": halfDisc(cx, cy - 4, 7, "7a3a2a"); q(cx - 7.5, cy - 5, 15, 3, "5a2a1e"); dot(cx, cy + 4, 2, "8a4a3a")
    case "helmet": halfDisc(cx, cy - 3, 7.6, "4a5240"); q(cx - 8.6, cy - 4, 17.2, 2, "363e2e")
    case "vest": poly([(cx - 7, cy - 7), (cx + 7, cy - 7), (cx + 6, cy + 7), (cx + 3, cy + 7), (cx, cy + 3), (cx - 3, cy + 7), (cx - 6, cy + 7)], "22262a"); q(cx - 5, cy - 4, 4, 4, "3a3e42"); q(cx + 1, cy - 4, 4, 4, "3a3e42")
    case "boots": poly([(cx - 6, cy - 7), (cx + 7, cy - 7), (cx + 7, cy - 3), (cx - 1, cy - 3), (cx - 1, cy + 7), (cx - 6, cy + 7)], "4a3626"); q(cx - 6, cy - 7, 13, 1.5, "1c140c")
    case "gasmask": dot(cx + 3.4, cy - 5, 3, "3a3e3a"); dot(cx, cy + 1, 6.5, "2a2c2a"); dot(cx - 2.6, cy + 2.5, 1.8, "8ab0c0", 0.75); dot(cx + 2.6, cy + 2.5, 1.8, "8ab0c0", 0.75)
    default: break
    } }
}
