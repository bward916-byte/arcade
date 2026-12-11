import SpriteKit
import UIKit

// REVIEW from the title (for now): every place with a keep or drop mark and a tap to walk it, and a page of switches for the extras,
// so each can be looked at with and without. What is dropped or switched off is remembered on this phone.
let EXTRA_LIST: [(String, String)] = [("music", "Music"), ("edge", "Dark soft edge"), ("pulse", "Red pulse when hunted"), ("blackouts", "Power cuts"), ("lightning", "Lightning"),
  ("fireside", "Fireside stories"), ("rats", "Rats"), ("decor", "Cobwebs and drips"), ("walldeco", "Things on the walls"), ("birds", "Crows and pigeons"), ("flares", "Parachute flares"),
  ("libart", "Library vehicles, trees, animals"), ("weather", "Rain, snow and fog drawn"), ("ceiling", "Ducts, pipes and lights overhead"), ("hero", "People from the web game"), ("live", "People drawn live in 3D")]
var EXTRA_OFF: Set<String> = Set(UserDefaults.standard.stringArray(forKey: "ashwinter_extra_off") ?? [])
var REVIEW_DROP: Set<String> = Set(UserDefaults.standard.stringArray(forKey: "ashwinter_drop") ?? [])
func extraOn(_ k: String) -> Bool { return !EXTRA_OFF.contains(k) }

extension GameScene {
  func drawReview() {
    box(0, 0, W, H, fill: hex("07080b"), to: world); pen = ui
    let L = max(safeL, 12) + 8, R = W - max(safeR, 12) - 8
    button(L, H - 40, 80, 30, "BACK", size: 12) { self.reviewTab = 0; self.go(.title) }
    button(L + 88, H - 40, 96, 30, "PLACES", on: reviewTab == 1, size: 12) { self.reviewTab = 1; self.go(.areas) }
    button(L + 192, H - 40, 96, 30, "EXTRAS", on: reviewTab == 2, size: 12) { self.reviewTab = 2; self.go(.areas) }
    if reviewTab == 2 {
      text("tap to switch each off or on · look again to compare", R, H - 25, 11, DIM, align: .right, font: FONTR)
      let cols = 3, gap: CGFloat = 8, bw = (R - L - gap * CGFloat(cols - 1)) / CGFloat(cols), bh: CGFloat = 38
      for (i, e) in EXTRA_LIST.enumerated() { let x = L + CGFloat(i % cols) * (bw + gap), y = H - 56 - CGFloat(i / cols + 1) * (bh + 8), on = extraOn(e.0)
        button(x, y, bw, bh, (on ? "ON · " : "OFF · ") + e.1, on: on, size: 11.5) { if on { EXTRA_OFF.insert(e.0) } else { EXTRA_OFF.remove(e.0) }; UserDefaults.standard.set(Array(EXTRA_OFF), forKey: "ashwinter_extra_off"); TEXCACHE.removeAll(); self.go(.areas) } }
      return }
    let list = PLACES.filter { $0.id != "relay" }, cols = 5, gap: CGFloat = 6, bw = (R - L - gap * CGFloat(cols - 1)) / CGFloat(cols)
    text("\(list.count - REVIEW_DROP.count) kept · \(REVIEW_DROP.count) dropped · tap a name to walk it", R, H - 25, 11, DIM, align: .right, font: FONTR)
    let rows = (list.count + cols - 1) / cols, bh = min(26, (H - 56) / CGFloat(rows) - 3)
    for (i, p) in list.enumerated() { let x = L + CGFloat(i % cols) * (bw + gap), y = H - 48 - CGFloat(i / cols + 1) * (bh + 3), drop = REVIEW_DROP.contains(p.id)
      box(x, y, bw - 46, bh, fill: hex(drop ? "1a1a1c" : (p.danger >= 4 ? "3a2020" : (p.danger == 3 ? "3a3220" : "202a24"))), stroke: LINE, r: 5); text(p.name, x + (bw - 46) / 2, y + bh / 2, 9.5, drop ? DIM : INK, font: FONTR)
      taps.append((CGRect(x: x, y: y, width: bw - 46, height: bh), { self.startPreview(p.id) }))
      box(x + bw - 44, y, 44, bh, fill: hex(drop ? "5a2420" : "24402a"), stroke: LINE, r: 5); text(drop ? "DROP" : "KEEP", x + bw - 22, y + bh / 2, 9.5, INK, font: FONTB)
      taps.append((CGRect(x: x + bw - 44, y: y, width: 44, height: bh), { if drop { REVIEW_DROP.remove(p.id) } else { REVIEW_DROP.insert(p.id) }; UserDefaults.standard.set(Array(REVIEW_DROP), forKey: "ashwinter_drop"); Sound.shared.tap(); self.go(.areas) })) } }
}
