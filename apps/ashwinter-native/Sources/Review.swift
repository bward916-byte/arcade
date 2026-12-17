import SpriteKit
import UIKit

// REVIEW from the title (for now): every place with a keep or drop mark and a tap to walk it, and a page of switches for the extras,
// so each can be looked at with and without. What is dropped or switched off is remembered on this phone.
let EXTRA_LIST: [(String, String)] = [("music", "Music"), ("edge", "Dark soft edge"), ("pulse", "Red pulse when hunted"), ("blackouts", "Power cuts"), ("lightning", "Lightning"),
  ("fireside", "Fireside stories"), ("rats", "Rats"), ("decor", "Cobwebs and drips"), ("walldeco", "Things on the walls"), ("birds", "Crows and pigeons"), ("flares", "Parachute flares"),
  ("libart", "Library vehicles, trees, animals"), ("weather", "Rain, snow and fog drawn"), ("ceiling", "Ducts, pipes and lights overhead"), ("hero", "People from the web game"), ("madeBody", "Realistic bodies"), ("live", "People drawn live in 3D")]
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
    button(L + 296, H - 40, 104, 30, "STEALTH", on: reviewTab == 3, size: 12) { self.stealthResult = ""; self.reviewTab = 3; self.go(.areas) }
    if reviewTab == 3 { drawStealthPick(L, R); return }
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

  // STEALTH: every place in every town, to get into and out of with a knife, a pistol with four rounds and a crowbar. Red is guarded hardest.
  func drawStealthPick(_ L: CGFloat, _ R: CGFloat) {
    var top = H - 50
    // the kit to carry in: three to choose from, each shown by what is in it
    let kw: CGFloat = 150; var kx = L + 54; text("KIT", L + 4, top - 15, 12, GOLD, align: .left, font: FONTB)   // a row of its own, under the tabs
    for (k, kit) in STEALTH_KITS.enumerated() { button(kx, top - 30, kw, 30, "", on: stealthKit == k) { self.stealthKit = k; Sound.shared.tap(); self.go(.areas) }
      text(kit.name, kx + 8, top - 15, 11, stealthKit == k ? hex("dff0d8") : INK, align: .left, font: FONTB); for (j, it) in kit.show.enumerated() { let hold = SKNode(); hold.setScale(0.7); hold.position = CGPoint(x: kx + 78 + CGFloat(j) * 22, y: top - 15); ui.addChild(hold); let old = pen; pen = hold; itemPic(it, 0, 0); pen = old }
      kx += kw + 6 }
    top -= 38
    let rec = UserDefaults.standard.dictionary(forKey: "ashwinter_stealth") as? [String: [Int]] ?? [:]
    if stealthResult != "" { let l = text(stealthResult, L + 6, top - 14, 13, INK, align: .left, font: FONTR); let shown = Array(stealthGot.prefix(8)), iw = CGFloat(shown.count) * 20
      for (k, it) in shown.enumerated() { let hold = SKNode(); hold.setScale(0.7); hold.position = CGPoint(x: L + l.frame.width + 20 + CGFloat(k) * 20, y: top - 14); hold.zPosition = 1; ui.addChild(hold); let old = pen; pen = hold; itemPic(it, 0, 0); pen = old }   // what was carried out, one picture each
      let b = box(L, top - 28, l.frame.width + 12 + iw + (iw > 0 ? 6 : 0), 28, fill: hex("1a1610", 0.9), stroke: hex("8a6a2a"), r: 6); b.zPosition = -0.1
      let lastName = PLACES.first(where: { $0.id == stealthLast })?.name ?? "it"; button(L + l.frame.width + 22 + iw + (iw > 0 ? 6 : 0), top - 30, 170, 32, "Again · " + lastName, primary: true, icon: "restart", size: 11.5) { self.startStealth(self.stealthLast) }; top -= 40 }
    let list = PLACES.filter { $0.id != "relay" }.sorted { $0.id == "military" ? true : ($1.id == "military" ? false : ($0.danger != $1.danger ? $0.danger > $1.danger : $0.name < $1.name)) }
    let cols = 5, gap: CGFloat = 6, bw = (R - L - gap * CGFloat(cols - 1)) / CGFloat(cols), rows = (list.count + cols - 1) / cols, bh = min(30, (top - 24) / CGFloat(rows) - 3)
    for (i, p) in list.enumerated() { let x = L + CGFloat(i % cols) * (bw + gap), y = top - CGFloat(i / cols + 1) * (bh + 3)
      button(x, y, bw, bh, "", primary: p.id == "military") { self.startStealth(p.id) }
      q(x + 6, y + bh / 2 - 3, 6, 6, p.danger >= 4 ? "c8443a" : (p.danger == 3 ? "e0b860" : "6aa86a"))
      text(p.name, x + 16, y + bh / 2, 10, INK, align: .left, font: FONTR, width: bw - 58)
      if let r = rec[p.id] { text("\(r[0])", x + bw - 10, y + bh / 2, 10.5, GOLD, align: .right, font: FONTB); if r.count > 2 && r[2] > 1 { text("×\(r[2])", x + bw - 48, y + bh / 2, 8.5, DIM, align: .right, font: FONTR) }; if r[1] == 1 { let hold = SKNode(); hold.setScale(0.55); hold.position = CGPoint(x: x + bw - 32, y: y + bh / 2); ui.addChild(hold); let old = pen; pen = hold; itemPic("eyeOff", 0, 0); pen = old } } }   // the best haul here, and an eye shut if it was done unseen
    text("red guarded hardest · gold number: the most carried out · closed eye: done unseen · nothing is kept", L, 10, 10, DIM, align: .left, font: FONTR) }
}
