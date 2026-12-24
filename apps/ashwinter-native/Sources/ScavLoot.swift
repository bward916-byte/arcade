import SpriteKit
import UIKit

// The backpack, opened: what was found on one side, the pack on the other, a slot for each thing it holds.
// Tap a find to take it, tap something in the pack to put it back (or, with the pack on its own, to leave it here).
// With the pack full, a tap on a find picks it out, and a tap on something in the pack swaps the two.
let PACK_ORDER = ["meal", "canned", "raw", "water", "bandage", "meds", "ammo", "pistol", "rifle", "knife", "bat", "scope", "silencer", "lockpick", "crowbar", "cutters", "shovel", "fuel", "wood", "scrap", "parts", "cloth", "books"]
var LOOT_FLY_N = 0; var LOOT_SEL = -1; var LOOT_INFO = ""; var LOOT_FLY: (CGPoint, String)? = nil; var LOOT_PIC: (Int, SKTexture?) = (-9, nil)   // LOOT_PIC: a picture of what it is being taken from

extension GameScene {
  func lootRedraw() { ui.removeAllChildren(); taps.removeAll(); drawScavHud() }
  // What the house is short of tonight, by the house's own counts: these get a gold NEEDED tag in the backpack.
  func lootNeeded() -> Set<String> { guard let g = game else { return [] }; var n: Set<String> = []; let al = g.alive.count
    let drink = g.s.camp == "heat" ? Int((Double(al) * 0.5 + (g.s.day > 8 ? 0.5 : 0)).rounded(.up)) : (al + 1) / 2
    if (g.s.inv["water"] ?? 0) <= drink { n.insert("water") }
    if g.food <= al { n.formUnion(["canned", "meal", "raw"]) }
    if g.alive.contains(where: { g.s.survivors[$0].health < 60 }) && !g.has("bandage") { n.insert("bandage") }
    if g.alive.contains(where: { g.s.survivors[$0].sick || g.s.survivors[$0].rad >= 40 }) && !g.has("meds") { n.insert("meds") }
    if g.s.camp != "heat" && (g.s.inv["wood"] ?? 0) < 4 && !g.has("fuel") { n.formUnion(["wood", "fuel"]) }
    if (g.has("pistol") || g.has("rifle")) && (g.s.inv["ammo"] ?? 0) <= 2 { n.insert("ammo") }
    return n }
  func lootTake(_ sc: Scav, _ j: Int, from: CGPoint) { guard sc.loot >= 0, sc.spots.indices.contains(sc.loot) else { return }; let sp = sc.spots[sc.loot]; guard sp.items.indices.contains(j) else { return }
    LOOT_INFO = sp.items[j]
    if sc.pack.count >= sc.cap { LOOT_SEL = LOOT_SEL == j ? -1 : j; say(LOOT_SEL < 0 ? "" : "The pack is full · tap something in it to swap for this", 4); Sound.shared.tap(); return }
    let it = sp.items.remove(at: j); sc.pack.append(it); LOOT_SEL = -1; LOOT_FLY = (from, it); Sound.shared.found(); Sound.shared.buzz(false) }
  func lootPut(_ sc: Scav, _ k: Int) { guard sc.pack.indices.contains(k) else { return }
    if LOOT_SEL >= 0, sc.loot >= 0, sc.spots.indices.contains(sc.loot), sc.spots[sc.loot].items.indices.contains(LOOT_SEL) {   // the swap
      let sp = sc.spots[sc.loot], inn = sp.items[LOOT_SEL], out = sc.pack[k]; sp.items[LOOT_SEL] = out; sc.pack[k] = inn; LOOT_SEL = -1; LOOT_INFO = inn
      say("Left the " + (ITEM_NAMES[out] ?? out).lowercased() + ", took the " + (ITEM_NAMES[inn] ?? inn).lowercased()); Sound.shared.found(); return }
    let it = sc.pack.remove(at: k); LOOT_INFO = it
    if sc.loot >= 0, sc.spots.indices.contains(sc.loot) { sc.spots[sc.loot].items.append(it) } else { sc.rest.append(it); say("Left the " + (ITEM_NAMES[it] ?? it).lowercased() + " here") }; Sound.shared.tap() }
  func lootAll(_ sc: Scav) { guard sc.loot >= 0, sc.spots.indices.contains(sc.loot) else { return }; let sp = sc.spots[sc.loot]; var n = 0
    let need = lootNeeded(); sp.items.sort { need.contains($0) && !need.contains($1) }   // what the house is short of goes in first
    while !sp.items.isEmpty && sc.pack.count < sc.cap { sc.pack.append(sp.items.removeFirst()); n += 1 }
    LOOT_SEL = -1; if n > 0 { Sound.shared.found() }; if !sp.items.isEmpty { say("\(sp.items.count) left behind · the pack is full") } }
  func lootArrange(_ sc: Scav) { func rank(_ k: String) -> Int { return PACK_ORDER.firstIndex(of: k) ?? (gearDef(k) != nil ? 50 : 60) }
    sc.pack.sort { rank($0) != rank($1) ? rank($0) < rank($1) : $0 < $1 }; say("Packed by kind"); Sound.shared.tap() }

  func lootTile(_ id: String, _ x: CGFloat, _ y: CGFloat, _ s: CGFloat, sel: Bool = false, need: Bool = false, _ act: @escaping () -> Void) {
    let rare = RARE_FINDS.contains(id) || gearDef(id) != nil
    if rare { let gl = SKSpriteNode(texture: softTex); gl.size = CGSize(width: s * 1.5, height: s * 1.5); gl.color = GOLD; gl.colorBlendFactor = 1; gl.blendMode = .add; gl.alpha = 0.16; gl.position = CGPoint(x: x + s / 2, y: y + s / 2); ui.addChild(gl) }   // a rare find glows
    box(x, y, s, s, fill: hex(rare ? "2a2414" : "202327"), stroke: sel ? hex("ffe08a") : (rare ? GOLD : hex("4a4e54")), r: 7).lineWidth = sel ? 2.4 : 1
    if rare && !shotMode { let cr = SKCropNode(); cr.maskNode = SKSpriteNode(color: .white, size: CGSize(width: s - 4, height: s - 4)); cr.position = CGPoint(x: x + s / 2, y: y + s / 2); cr.zPosition = 2; ui.addChild(cr)   // now and then a gleam crosses a rare find
      let bar = SKSpriteNode(color: hex("fff0c0"), size: CGSize(width: s * 0.22, height: s * 1.8)); bar.zRotation = -0.5; bar.alpha = 0.22; bar.blendMode = .add; bar.position = CGPoint(x: -s, y: 0); cr.addChild(bar)
      bar.run(.repeatForever(.sequence([.wait(forDuration: 1.2 + Double(Int(x) % 7) * 0.2), .moveTo(x: s, duration: 0.55), .moveTo(x: -s, duration: 0), .wait(forDuration: 2.2)]))) }
    q(x + 3, y + s - 14, s - 6, 11, "ffffff", 0.04); q(x + 3, y + 3, s - 6, 8, "000000", 0.18)   // lit from above, a little shadow in the bottom of the slot
    q(x + 5, y + s - 2.2, s - 10, 1, "ffffff", 0.16); q(x + 5, y + 1.2, s - 10, 1, "000000", 0.4); soft(x + s / 2, y + s / 2 + 5, s * 0.95, s * 0.8, hex(rare ? "ffd680" : "cfd6e0"), 0.07)   // a pressed-in tray: a bright lip above, a dark one below, a little light pooled in the middle
    let pc = SKNode(); pc.position = CGPoint(x: x + s / 2, y: y + s / 2 + 6); pc.setScale(1.45); pen.addChild(pc); let op = pen; pen = pc; itemPic(id, 0, 0); pen = op   // the picture large in its tile
    text(ITEM_NAMES[id] ?? id.capitalized, x + s / 2, y + 7, 8, rare ? GOLD : INK, font: FONTR, width: s - 2)
    if need { box(x + 3, y + s - 12, 40, 10, fill: hex("6a4a14"), stroke: GOLD, r: 3); text("NEEDED", x + 23, y + s - 7, 6.5, hex("ffe08a"), font: FONTB) }
    taps.append((CGRect(x: x, y: y, width: s, height: s), act)) }

  func drawLoot(_ sc: Scav) { guard sc.loot != -1 else { return }; pen = ui
    box(0, 0, W, H, fill: UIColor(white: 0, alpha: 0.55)); taps.append((CGRect(x: 0, y: 0, width: W, height: H), { }))
    let pw = min(W - max(safeL, 12) - max(safeR, 12) - 20, 760), ph = min(H - 24, 340), px = (W - pw) / 2, py = (H - ph) / 2
    let sh = SKSpriteNode(texture: softTex); sh.size = CGSize(width: pw + 40, height: ph + 30); sh.color = .black; sh.colorBlendFactor = 1; sh.alpha = 0.7; sh.position = CGPoint(x: px + pw / 2 + 4, y: py + ph / 2 - 6); ui.addChild(sh)
    let pb = box(px, py, pw, ph, fill: PANEL, stroke: LINE, r: 10); pb.fillTexture = surfaceTex("concrete", "1a1c20", ceil(pw), ceil(ph), 77, edges: 3, ao: 0.35); pb.fillColor = .white
    let here = sc.loot >= 0 && sc.spots.indices.contains(sc.loot) ? sc.spots[sc.loot] : nil, need = lootNeeded()
    let s: CGFloat = 54, gap: CGFloat = 6, split = here == nil ? px + 12 : px + pw * 0.47, picW: CGFloat = here == nil ? 0 : pw * 0.22, fx0 = px + picW   // fx0: where what was found starts, right of the picture
    // the pack itself: canvas, stitched at the edge, with straps across the top
    let cx = split + 4, cw = px + pw - cx - 8, ch = ph - 104
    let canvas = box(cx, py + 56, cw, ch, fill: hex("3a3a2c"), stroke: hex("6a6650"), r: 12); canvas.fillTexture = surfaceTex("fabric", "3e3c2e", ceil(cw), ceil(ch), 31, edges: 2, ao: 0.5); canvas.fillColor = .white
    let st = SKShapeNode(rect: CGRect(x: cx + 5, y: py + 61, width: cw - 10, height: ch - 10), cornerRadius: 9); st.strokeColor = hex("c8b890", 0.35); st.lineWidth = 1; st.fillColor = .clear; st.path = st.path?.copy(dashingWithPhase: 0, lengths: [4, 3]); ui.addChild(st)
    for k in 0..<2 { let sx = cx + cw * (0.3 + 0.4 * CGFloat(k)); q(sx - 6, py + ch + 50, 12, 14, "4a3a26"); q(sx - 4, py + ch + 51, 8, 4, "8a8a80") }
    var spots: [CGPoint] = []   // where each slot of the pack is, for the thing that flies into it
    // what was found
    if let sp = here {   // on the left, the thing itself: the body, the cupboard, the fridge
      if LOOT_PIC.0 != sc.loot { LOOT_PIC = (sc.loot, sp.node.flatMap { view?.texture(from: $0) }) }
      let fb = box(px + 10, py + 56, picW - 14, ch, fill: hex("0c0d10", 0.85), stroke: hex("4a4a52"), r: 10); fb.lineWidth = 1
      let pcx = px + 10 + (picW - 14) / 2, pcw = picW - 14   // seen by torchlight: a beam from above, the floor it stands on, its shadow
      q(px + 12, py + 58, pcw - 4, ch * 0.2, "1c1a17"); q(px + 12, py + 58 + ch * 0.2, pcw - 4, 1, "2e2a25")
      let beam = SKSpriteNode(texture: glowTex); beam.size = CGSize(width: pcw * 1.25, height: ch * 1.15); beam.color = hex("ffe6b8"); beam.colorBlendFactor = 1; beam.blendMode = .add; beam.alpha = 0.2; beam.position = CGPoint(x: pcx, y: py + 56 + ch * 0.52); let crop = SKCropNode(); crop.maskNode = SKSpriteNode(color: .white, size: CGSize(width: pcw - 4, height: ch - 4)); crop.maskNode?.position = CGPoint(x: pcx, y: py + 56 + ch / 2); crop.addChild(beam); ui.addChild(crop)
      if let t = LOOT_PIC.1, t.size().width > 1 { let sz = t.size(), k = min((picW - 30) / sz.width, ch * 0.84 / sz.height, 2.4), im = SKSpriteNode(texture: t); im.size = CGSize(width: sz.width * k, height: sz.height * k); im.position = CGPoint(x: pcx, y: py + 58 + ch * 0.09 + im.size.height / 2)   // standing on the floor, not hung in the middle of the frame
        soft(pcx, im.position.y - im.size.height / 2 + 3, min(pcw - 10, im.size.width * 0.9), 10, .black, 0.55); ui.addChild(im) }
      if sp.body { text("a body", px + 10 + (picW - 14) / 2, py + 64, 10, DIM, font: FONTR) }
      text("FOUND HERE", fx0 + 6, py + ph - 22, 15, INK, align: .left, font: FONTB); text(sp.items.isEmpty ? "nothing left" : "\(sp.items.count) " + (sp.items.count == 1 ? "thing" : "things"), fx0 + 6, py + ph - 38, 11, DIM, align: .left, font: FONTR)
      if sp.owned { text("THEIRS · THEY LIVE HERE", px + 10 + (picW - 14) / 2, py + 56 + ch - 16, 9, RED, font: FONTB, width: picW - 20); text("a swap is a trade · taking it is not", px + 10 + (picW - 14) / 2, py + 76, 9, RED, font: FONTR, width: picW - 20) }
      let cols = max(1, Int((split - fx0 - 12 + gap) / (s + gap)))
      for (j, it) in sp.items.enumerated() { let c = j % cols, r = j / cols, x = fx0 + 4 + CGFloat(c) * (s + gap), y = py + ph - 52 - s - CGFloat(r) * (s + gap); if y < py + 56 { break }
        lootTile(it, x, y, s, sel: LOOT_SEL == j, need: need.contains(it)) { self.lootTake(sc, j, from: CGPoint(x: x + s / 2, y: y + s / 2)); self.lootRedraw() } } }
    // the pack: a slot for each thing it can hold
    let bx = cx + 10, full = sc.pack.count >= sc.cap
    text("BACKPACK", bx, py + ph - 22, 15, INK, align: .left, font: FONTB); text("\(sc.pack.count) of \(sc.cap)" + (full ? " · full" : ""), bx + 104, py + ph - 22, 12, full ? GOLD : DIM, align: .left, font: FONTR)
    let load = CGFloat(sc.pack.count) / CGFloat(max(1, sc.cap)), lw: CGFloat = 90, lx = px + pw - lw - 16   // how heavy it is: the fuller, the slower
    text("load", lx - 6, py + ph - 22, 10, DIM, align: .right, font: FONTR); scavBar(lx, py + ph - 27, lw, load, hex(load > 0.85 ? "c8443a" : (load > 0.6 ? "e0b860" : "6aa86a")), warn: load >= 1)   // the same trough as the gauges outside; a full pack beats
    let cols = max(1, Int((px + pw - bx - 18 + gap) / (s + gap)))
    for k in 0..<sc.cap { let c = k % cols, r = k / cols, x = bx + CGFloat(c) * (s + gap), y = py + ph - 58 - s - CGFloat(r) * (s + gap); if y < py + 58 { break }; spots.append(CGPoint(x: x + s / 2, y: y + s / 2))
      if k < sc.pack.count { lootTile(sc.pack[k], x, y, s, need: need.contains(sc.pack[k])) { self.lootPut(sc, k); self.lootRedraw() } }
      else { let e = box(x, y, s, s, fill: hex("1c1c16", 0.75), stroke: hex("5a5644", 0.8), r: 7); e.lineWidth = 1 } }
    // taken all at once, each thing flies to its own slot, one after another
    if LOOT_FLY_N > 0 { let n = min(LOOT_FLY_N, sc.pack.count); LOOT_FLY_N = 0; let from = CGPoint(x: bx - 110, y: py + ph * 0.55)
      for j in 0..<n { let k = sc.pack.count - n + j; guard k >= 0, k < spots.count else { continue }; let fly = SKNode(); fly.position = from; fly.zPosition = 5; fly.alpha = 0; ui.addChild(fly); let old = pen; pen = fly; itemPic(sc.pack[k], 0, 0); pen = old
        let mv = SKAction.move(to: spots[k], duration: 0.26); mv.timingMode = .easeOut
        fly.run(.sequence([.wait(forDuration: Double(j) * 0.07), .fadeIn(withDuration: 0.04), .group([mv, .sequence([.scale(to: 1.4, duration: 0.13), .scale(to: 1, duration: 0.13)])]), .fadeOut(withDuration: 0.08), .removeFromParent()])) } }
    // the last thing taken flies into its slot
    if let (from, it) = LOOT_FLY, sc.pack.count > 0, sc.pack.count - 1 < spots.count { LOOT_FLY = nil; let to = spots[sc.pack.count - 1], fly = SKNode(); fly.position = from; fly.zPosition = 5; ui.addChild(fly); let old = pen; pen = fly; itemPic(it, 0, 0); pen = old
      fly.run(.sequence([.group([.move(to: to, duration: 0.22), .sequence([.scale(to: 1.35, duration: 0.11), .scale(to: 1, duration: 0.11)])]), .fadeOut(withDuration: 0.08), .removeFromParent()])) } else { LOOT_FLY = nil }
    // what to do with it all
    var bxx = px + 14
    if let sp = here, !sp.items.isEmpty { button(bxx, py + 10, 132, 38, "Take all", primary: true, icon: "pack", size: 13) { let had = sc.pack.count; self.lootAll(sc); LOOT_FLY_N = sc.pack.count - had; self.lootRedraw() }; bxx += 140 }
    if sc.pack.count > 1 { button(bxx, py + 10, 118, 38, "Arrange", icon: "sort", size: 13) { self.lootArrange(sc); self.lootRedraw() }; bxx += 126 }
    button(px + pw - 124, py + 10, 110, 38, "Done", primary: here == nil || here!.items.isEmpty, icon: "tick", size: 13) { sc.loot = -1; LOOT_SEL = -1; LOOT_INFO = ""; self.msgT = 0; self.lootRedraw() }
    let mid = (bxx + px + pw - 130) / 2, mw = px + pw - 140 - bxx
    if msgT > 0 && msg != "" { text(msg, mid, py + 36, 11.5, GOLD, font: FONTR, width: mw) }
    if LOOT_INFO != "" { text((ITEM_NAMES[LOOT_INFO] ?? LOOT_INFO.capitalized) + " · " + itemInfo(LOOT_INFO), mid, py + 18, 10, DIM, font: FONTR, width: mw) }   // what the last thing touched is for
  }
}
