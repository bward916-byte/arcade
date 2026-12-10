import SpriteKit
import UIKit

// Moving the big things, as in the web game: the stove, the bed and the radio can be carried to another room. Stand at one, tap MOVE,
// then tap the floor where it should go. Where each one stands is kept in the saved game (flags "pos_<id>": floor * 10000 + across * 10000).
let MOVABLE: Set<String> = ["stove", "bed", "radio"]
extension GameScene {
  func applyPlacements(_ g: Game) { SPOTS = SPOT_HOME.map { sp in
      guard let v = g.s.flags["pos_" + sp.id] else { return sp }
      return Spot(id: sp.id, floor: v / 10000, x: CGFloat(v % 10000) / 10000, name: sp.name, kind: sp.kind, w: sp.w, h: sp.h, col: sp.col) } }
  // The one chosen is standing at something that can be moved, and it has been built
  func movableHere(_ g: Game) -> Spot? { guard g.s.survivors.indices.contains(sel) else { return nil }; let v = g.s.survivors[sel]; guard v.busy <= 0 else { return nil }
    return SPOTS.first { MOVABLE.contains($0.id) && g.s.built.contains($0.kind) && $0.floor == v.floor && abs(Double($0.x) - v.x) < 0.04 } }
  func placeAt(_ g: Game, _ f: Int, _ x: Double) { guard let sp = SPOTS.first(where: { $0.id == placing }) else { placing = ""; return }
    let half = Double(sp.w / hw) / 2 + 0.02
    var why = ""
    if f == 0 { why = "Not in the cellar" }
    else if x < 0.06 + half || x > 0.94 - half { why = "Too near the wall" }
    else if f == 1 && x > 0.38 && x < 0.62 { why = "That is where the stairs come down" }
    else if f == 2 && x > 0.46 && x < 0.64 { why = "That is where the stairs come up" }
    else if f == 2 && g.s.flags["stairsOut"] == 1 { why = "The stairs are out · nobody can carry it up there" }
    else if let other = SPOTS.first(where: { $0.id != sp.id && $0.floor == f && abs(Double($0.x) - x) < Double(($0.w + sp.w) / hw) / 2 + 0.01 }) { why = "The " + other.name.lowercased() + " is there" }
    if why != "" { say(why + " · tap somewhere else"); Sound.shared.bad(); return }
    g.s.flags["pos_" + sp.id] = f * 10000 + Int(x * 10000); placing = ""
    if g.s.survivors.indices.contains(sel) { g.s.survivors[sel].tfloor = f; g.s.survivors[sel].tx = x; g.s.survivors[sel].spot = "" }   // they go with it
    say("The " + sp.name.lowercased() + " is moved"); Sound.shared.thud(); g.save(); go(.home) }
}
