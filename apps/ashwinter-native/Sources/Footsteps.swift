import SpriteKit

// Others moving about the building at night are heard before they are seen: a footfall for every stride each one takes,
// louder the closer they are, fainter through a floor, quicker and heavier when they run; a dog's paws are a light patter.
var STEP_LAST: [ObjectIdentifier: (CGFloat, CGFloat)] = [:]   // per person: where they were, and how far they have gone since their last footfall
extension GameScene {
  func footstepsTick(_ sc: Scav) {
    for q in sc.npcs where q.alive && !q.gone {
      let id = ObjectIdentifier(q), last = STEP_LAST[id] ?? (q.x, 0), moved = abs(q.x - last.0)
      if moved > 40 { STEP_LAST[id] = (q.x, 0); continue }   // put somewhere, not walked there
      var acc = last.1 + moved; let stride: CGFloat = q.dog ? 16 : 30
      if acc >= stride { acc = 0
        let dist = abs(q.x - sc.px) + CGFloat(abs(q.floor - sc.pfloor)) * 260, v = max(0, 1 - dist / 900) * (q.floor == sc.pfloor ? 1 : 0.55)
        if v > 0.04 { Sound.shared.farStep(Double(v), run: moved > 2.5, dog: q.dog) } }
      STEP_LAST[id] = (q.x, acc) } }
}
extension Sound {
  func farStep(_ v: Double, run: Bool, dog: Bool) { if dog { tick(4, 900, 700, 0.02, 0.025 * v); return }
    tick(4, run ? 140 : 110, 90, run ? 0.05 : 0.04, (run ? 0.09 : 0.06) * v); tick(0, 70, 55, 0.06, 0.035 * v) }
}
