import SpriteKit
import UIKit

// From the title: walk any place in the district, unhurt and untimed, with a bat, a rifle and rounds, a lockpick and a crowbar,
// to see what each one is like inside. Nothing found is kept and the saved game is never touched.
// What a stealth run carries: the web game's kit, a quiet one and a heavy one.
let STEALTH_KITS: [(name: String, inv: [String: Int], show: [String])] = [
  ("Standard", ["knife": 1, "pistol": 1, "ammo": 4, "crowbar": 1], ["knife", "pistol", "crowbar"]),
  ("Quiet", ["knife": 1, "pistol": 1, "ammo": 3, "silencer": 1, "lockpick": 1], ["knife", "silencer", "lockpick"]),
  ("Heavy", ["bat": 1, "rifle": 1, "ammo": 6, "scope": 1, "crowbar": 1], ["bat", "rifle", "crowbar"])]

extension GameScene {
  func drawAreas() {
    if reviewTab > 0 { drawReview(); return }
    box(0, 0, W, H, fill: hex("07080b"), to: world); skyline(0, seed: 9, to: world); box(0, 0, W, H, fill: UIColor(white: 0, alpha: 0.72), to: world); pen = ui
    text("WALK ANY PLACE", W / 2, H - 24, 20, INK, font: FONTB); text("cannot be hurt · no time limit · nothing is kept", W / 2, H - 44, 12, DIM, font: FONTR)
    let list = PLACES.filter { $0.id != "relay" }, L = max(safeL, 12) + 8, R = W - max(safeR, 12) - 8, cols = 6, gap: CGFloat = 6, bw = (R - L - gap * CGFloat(cols - 1)) / CGFloat(cols)
    let rows = (list.count + cols - 1) / cols, bh = min(28, (H - 70 - 48) / CGFloat(rows) - 4)
    for (i, p) in list.enumerated() { let c = i % cols, r = i / cols, x = L + CGFloat(c) * (bw + gap), y = H - 64 - CGFloat(r + 1) * (bh + 4)
      let col = p.danger >= 4 ? "3a2020" : (p.danger == 3 ? "3a3220" : "202a24")
      box(x, y, bw, bh, fill: hex(col), stroke: LINE, r: 5); text(p.name, x + bw / 2, y + bh / 2, 10.5, INK, font: FONTR)
      taps.append((CGRect(x: x, y: y, width: bw, height: bh), { self.startPreview(p.id) })) }
    button(L, 8, 90, 30, "BACK", size: 12) { self.go(.title) } }

  func startPreview(_ id: String) { let g = Game.fresh("ash"); g.noSave = true; g.s.day = 12
    for (k, n) in ["bat": 1, "rifle": 1, "ammo": 6, "lockpick": 2, "crowbar": 1] { g.s.inv[k] = n }
    g.s.survivors[0].dest = id; g.s.survivors[0].job = "scav"; game = g; sel = 0; preview = "areas"; startScav(0) }

  // STEALTH from the title: the military post on its own, as in the web game's stealth demo. A knife, a pistol with four rounds, a crowbar
  // for the armoury; the guards are real and so is the damage.
  func startMission() { startStealth("military") }
  // Stealth at any place at all: the same kit, the place's own guards (and one more on any floor that has none), real damage, nothing kept.
  func startStealth(_ id: String) { guard let p = PLACES.first(where: { $0.id == id }) else { return }; let g = Game.fresh("ash"); g.noSave = true; g.s.day = 16; g.s.inv = STEALTH_KITS[min(stealthKit, STEALTH_KITS.count - 1)].inv
    g.s.survivors[0].health = 100; g.s.survivors[0].dest = id; g.s.survivors[0].job = "scav"; game = g; sel = 0; preview = "stealth"; stealthLast = id; startScav(0)
    say((id == "military" ? "The military post" : "The " + p.name) + " · get in, take what you can, get out", 4) }

  func endPreview(_ sc: Scav, _ collapsed: Bool) { let was = preview, got = sc.pack.count, nm = sc.place.name
    scav = nil; game = nil; preview = ""; msgT = 0
    if was == "stealth" { if !collapsed { var rec = UserDefaults.standard.dictionary(forKey: "ashwinter_stealth") as? [String: [Int]] ?? [:]; let old = rec[sc.place.id] ?? [0, 0, 0]   // the best night at each place: most carried out, and whether ever unseen
        rec[sc.place.id] = [max(old[0], got), old[1] == 1 || (!sc.seen && got > 0) ? 1 : 0, old.count > 2 ? old[2] + 1 : 1]; UserDefaults.standard.set(rec, forKey: "ashwinter_stealth") }
      stealthGot = collapsed ? [] : sc.pack; stealthResult = (!collapsed && !sc.seen && got > 0 ? "Never seen · " : "") + (collapsed ? "Beaten down inside the " + nm + " · try it slower, from hiding place to hiding place" : "Out of the " + nm + " with \(got) things · \(sc.kills) down" + (sc.downs > 0 ? " · \(sc.downs) taken down quietly" : "")); reviewTab = 3 }
    go(was == "title" ? .title : .areas) }
}
