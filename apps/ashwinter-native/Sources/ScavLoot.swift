import SpriteKit
import UIKit

// The backpack, opened: what was found on one side, the pack on the other, a slot for each thing it holds.
// Tap a find to take it, tap something in the pack to put it back (or, with the pack on its own, to leave it here).
let PACK_ORDER = ["meal", "canned", "raw", "water", "bandage", "meds", "ammo", "pistol", "rifle", "knife", "bat", "scope", "silencer", "lockpick", "crowbar", "cutters", "shovel", "fuel", "wood", "scrap", "parts", "cloth", "books"]

extension GameScene {
  func lootRedraw() { ui.removeAllChildren(); taps.removeAll(); drawScavHud() }
  func lootTake(_ sc: Scav, _ j: Int) { guard sc.loot >= 0, sc.spots.indices.contains(sc.loot) else { return }; let sp = sc.spots[sc.loot]; guard sp.items.indices.contains(j) else { return }
    if sc.pack.count >= sc.cap { say("The pack is full · put something back to make room"); Sound.shared.tap(); return }
    sc.pack.append(sp.items.remove(at: j)); Sound.shared.found() }
  func lootPut(_ sc: Scav, _ k: Int) { guard sc.pack.indices.contains(k) else { return }; let it = sc.pack.remove(at: k)
    if sc.loot >= 0, sc.spots.indices.contains(sc.loot) { sc.spots[sc.loot].items.append(it) } else { sc.rest.append(it); say("Left the " + (ITEM_NAMES[it] ?? it).lowercased() + " here") }; Sound.shared.tap() }
  func lootAll(_ sc: Scav) { guard sc.loot >= 0, sc.spots.indices.contains(sc.loot) else { return }; let sp = sc.spots[sc.loot]; var n = 0
    while !sp.items.isEmpty && sc.pack.count < sc.cap { sc.pack.append(sp.items.removeFirst()); n += 1 }
    if n > 0 { Sound.shared.found() }; if !sp.items.isEmpty { say("\(sp.items.count) left behind · the pack is full") } }
  func lootArrange(_ sc: Scav) { func rank(_ k: String) -> Int { return PACK_ORDER.firstIndex(of: k) ?? (gearDef(k) != nil ? 50 : 60) }
    sc.pack.sort { rank($0) != rank($1) ? rank($0) < rank($1) : $0 < $1 }; say("Packed by kind"); Sound.shared.tap() }

  func lootTile(_ id: String, _ x: CGFloat, _ y: CGFloat, _ s: CGFloat, _ act: @escaping () -> Void) {
    let rare = RARE_FINDS.contains(id) || gearDef(id) != nil
    box(x, y, s, s, fill: hex(rare ? "2a2414" : "202327"), stroke: rare ? GOLD : hex("4a4e54"), r: 7); itemPic(id, x + s / 2, y + s / 2 + 5)
    text(ITEM_NAMES[id] ?? id.capitalized, x + s / 2, y + 7, 8, rare ? GOLD : INK, font: FONTR, width: s - 2)
    taps.append((CGRect(x: x, y: y, width: s, height: s), act)) }

  func drawLoot(_ sc: Scav) { guard sc.loot != -1 else { return }; pen = ui
    box(0, 0, W, H, fill: UIColor(white: 0, alpha: 0.55)); taps.append((CGRect(x: 0, y: 0, width: W, height: H), { }))
    let pw = min(W - max(safeL, 12) - max(safeR, 12) - 20, 760), ph = min(H - 24, 340), px = (W - pw) / 2, py = (H - ph) / 2
    let sh = SKSpriteNode(texture: softTex); sh.size = CGSize(width: pw + 40, height: ph + 30); sh.color = .black; sh.colorBlendFactor = 1; sh.alpha = 0.7; sh.position = CGPoint(x: px + pw / 2 + 4, y: py + ph / 2 - 6); ui.addChild(sh)
    box(px, py, pw, ph, fill: PANEL, stroke: LINE, r: 10)
    let here = sc.loot >= 0 && sc.spots.indices.contains(sc.loot) ? sc.spots[sc.loot] : nil
    let s: CGFloat = 54, gap: CGFloat = 6, split = here == nil ? px + 12 : px + pw * 0.42
    // what was found
    if let sp = here { text("FOUND HERE", px + 16, py + ph - 22, 15, INK, align: .left, font: FONTB); text(sp.items.isEmpty ? "nothing left" : "tap a thing to take it", px + 130, py + ph - 22, 11, DIM, align: .left, font: FONTR)
      let cols = max(1, Int((split - px - 24 + gap) / (s + gap)))
      for (j, it) in sp.items.enumerated() { let c = j % cols, r = j / cols, x = px + 14 + CGFloat(c) * (s + gap), y = py + ph - 48 - s - CGFloat(r) * (s + gap); if y < py + 56 { break }
        lootTile(it, x, y, s) { self.lootTake(sc, j); self.lootRedraw() } }
      q(split - 1, py + 56, 1, ph - 72, "c8b898", 0.16) }
    // the pack: a slot for each thing it can hold
    let bx = split + 12, full = sc.pack.count >= sc.cap
    text("BACKPACK", bx, py + ph - 22, 15, INK, align: .left, font: FONTB); text("\(sc.pack.count) of \(sc.cap)" + (full ? " · full" : ""), bx + 104, py + ph - 22, 12, full ? GOLD : DIM, align: .left, font: FONTR)
    let load = CGFloat(sc.pack.count) / CGFloat(max(1, sc.cap)); text(load > 0.7 ? "heavy · a full pack slows you down" : (here == nil ? "tap a thing to leave it here" : "tap a thing to put it back"), px + pw - 14, py + ph - 22, 10.5, load > 0.7 ? GOLD : DIM, align: .right, font: FONTR)
    let cols = max(1, Int((px + pw - bx - 12 + gap) / (s + gap)))
    for k in 0..<sc.cap { let c = k % cols, r = k / cols, x = bx + CGFloat(c) * (s + gap), y = py + ph - 48 - s - CGFloat(r) * (s + gap); if y < py + 56 { break }
      if k < sc.pack.count { lootTile(sc.pack[k], x, y, s) { self.lootPut(sc, k); self.lootRedraw() } } else { let e = box(x, y, s, s, fill: hex("15171a"), stroke: hex("2e3136"), r: 7); e.lineWidth = 1 } }
    // what to do with it all
    var bxx = px + 14
    if let sp = here, !sp.items.isEmpty { button(bxx, py + 10, 132, 38, "Take all", primary: true, icon: "pack", size: 13) { self.lootAll(sc); self.lootRedraw() }; bxx += 140 }
    if sc.pack.count > 1 { button(bxx, py + 10, 118, 38, "Arrange", icon: "sort", size: 13) { self.lootArrange(sc); self.lootRedraw() }; bxx += 126 }
    button(px + pw - 124, py + 10, 110, 38, "Done", primary: here == nil || here!.items.isEmpty, icon: "tick", size: 13) { sc.loot = -1; self.msgT = 0; self.lootRedraw() }
    if msgT > 0 && msg != "" { text(msg, (bxx + px + pw - 130) / 2, py + 29, 11.5, GOLD, font: FONTR, width: px + pw - 140 - bxx) }
  }
}
