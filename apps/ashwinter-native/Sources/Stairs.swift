import SpriteKit

// How the floors of the house join: a ladder down to the cellar, and a proper staircase from the ground floor up to the top floor.
// A survivor going between floors walks to the foot (or the head) of it, then climbs, tread by tread or rung by rung.
struct HLink { let a: Int; let bot: Double; let top: Double; let ladder: Bool }   // a: the lower floor; bot/top: across the house at the foot and the head
let LINKS: [HLink] = [HLink(a: 0, bot: 0.53, top: 0.53, ladder: true), HLink(a: 1, bot: 0.42, top: 0.575, ladder: false)]
let TREADS = 11

extension Game {
  func link(_ floor: Int, up: Bool) -> HLink { return LINKS.first(where: { $0.a == (up ? floor : floor - 1) }) ?? LINKS[0] }
}

extension GameScene {
  // One step of moving between floors. Returns the survivor with x, floor and st (progress) brought on.
  func stairStep(_ v: inout Survivor, _ dt: Double, _ speed: Double, _ g: Game) {
    let up = v.st != nil ? (v.sdir ?? 1) > 0 : v.tfloor > v.floor, l = g.link(v.floor, up: up)   // once on, they finish the flight they started
    if let t = v.st { let rate = (l.ladder ? 0.85 : 0.7) * (fast ? 4 : 1) * (v.trait == "runner" ? 1.2 : 1) * (v.health < 40 ? 0.7 : 1)
      let t2 = t + dt * rate
      if t2 >= 1 { v.floor += up ? 1 : -1; v.x = up ? l.top : l.bot; v.st = nil; v.sdir = nil }
      else { v.st = t2; let p = up ? t2 : 1 - t2; v.x = l.bot + (l.top - l.bot) * p }
      return }
    let entry = up ? l.bot : l.top
    if abs(v.x - entry) > 0.006 { v.x += (entry > v.x ? 1 : -1) * min(speed, abs(entry - v.x)) } else { v.x = entry; v.st = 0; v.sdir = up ? 1 : -1 } }

  // Where a survivor stands on the stairs or the ladder: p is 0 at the foot, 1 at the head. Treads make the rise come in steps.
  func stairPos(_ v: Survivor) -> (CGPoint, HLink, Double)? { guard let t = v.st, let g = game else { return nil }
    let up = (v.sdir ?? 1) > 0, l = g.link(v.floor, up: up), p = up ? t : 1 - t
    let x = hx + hw * CGFloat(l.bot + (l.top - l.bot) * p)
    var rise = CGFloat(p)
    if !l.ladder { let n = Double(TREADS), s = p * n, k = s.rounded(.down), u = s - k; rise = CGFloat((k + min(1, u * 1.6)) / n) }   // a tread at a time: the body lifts, then carries over
    return (CGPoint(x: x, y: fy(l.a) + 5 + fh * rise), l, p) }

  // The pose on the way: on stairs the knee comes up for each tread and the body leans into the climb; on the ladder, hand over hand, face to the rungs.
  // run and rise: the flight's size in points, for the live figure's feet; timed: p counts through the trip, not up from the foot.
  func stairPose(_ n: SKNode, _ l: HLink, _ p: Double, _ up: Bool, run: CGFloat = 0, rise: CGFloat = 0, timed: Bool = false) {
    let rig = n.childNode(withName: "rig") ?? n
    if heroOf(n) != nil { rig.zRotation = 0; if l.ladder { rig.xScale = 1; heroSet(n, "climb", (p * 3).truncatingRemainder(dividingBy: 1)) } else { rig.xScale = up ? 1 : -1; heroSet(n, "walk"); if rise > 0 { figOf(n)?.stair = (run, rise, timed ? (up ? p : 1 - p) : p, timed ? p : (up ? p : 1 - p), up) } }; return }   // hand over hand with their back to you, or tread by tread
    if l.ladder { let k = CGFloat(sin(p * Double.pi * 10)); rig.xScale = 1; rig.zRotation = 0
      limb(n, "armR")?.zRotation = 2.7 + k * 0.35; limb(n, "armL")?.zRotation = 2.7 - k * 0.35; limb(n, "foreR")?.zRotation = 0.4; limb(n, "foreL")?.zRotation = 0.4
      limb(n, "legR")?.zRotation = -0.5 + k * 0.45; limb(n, "legL")?.zRotation = -0.5 - k * 0.45; limb(n, "shinR")?.zRotation = -0.6 - max(0, k) * 0.5; limb(n, "shinL")?.zRotation = -0.6 - max(0, -k) * 0.5; return }
    let face: CGFloat = (l.top > l.bot) == up ? 1 : -1; rig.xScale = face
    let ph = p * Double(TREADS) * Double.pi, k = CGFloat(sin(ph)), lift = CGFloat(abs(sin(ph)))
    rig.zRotation = (up ? -0.1 : 0.06) * face   // lean into it going up, back a little coming down
    limb(n, "legR")?.zRotation = (up ? -0.55 : 0.25) * k - (up ? 0.15 : 0); limb(n, "legL")?.zRotation = -(up ? -0.55 : 0.25) * k - (up ? 0.15 : 0)
    limb(n, "shinR")?.zRotation = -(0.2 + lift * (up ? 0.9 : 0.4)) * (k > 0 ? 1 : 0.3); limb(n, "shinL")?.zRotation = -(0.2 + lift * (up ? 0.9 : 0.4)) * (k < 0 ? 1 : 0.3)
    limb(n, "armR")?.zRotation = -k * 0.5; limb(n, "armL")?.zRotation = k * 0.5
    if !up { limb(n, "armL")?.zRotation = 0.5 } }   // a hand on the rail going down

  // ----- drawing the staircase: a stringer, treads with their shadows, a handrail on posts, and the well cut in the floor above
  func drawStairs() { if game?.s.flags["stairsOut"] == 1 { drawBrokenStairs(); return }; let l = LINKS[1], x0 = hx + hw * CGFloat(l.bot), x1 = hx + hw * CGFloat(l.top), y0 = fy(l.a) + 5, y1 = fy(l.a + 1) + 5
    let well = SKSpriteNode(color: hex("0c0a09"), size: CGSize(width: x1 - x0 + 10, height: 6)); well.anchorPoint = CGPoint(x: 0, y: 0); well.position = CGPoint(x: x0 - 14, y: fy(l.a + 1)); pen.addChild(well)
    let st = CGMutablePath(); st.move(to: CGPoint(x: x0 - 6, y: y0)); st.addLine(to: CGPoint(x: x1 - 6, y: y1 - 2)); st.addLine(to: CGPoint(x: x1 + 6, y: y1 - 2)); st.addLine(to: CGPoint(x: x0 + 6, y: y0)); st.closeSubpath()
    let under = SKShapeNode(path: { let p = CGMutablePath(); p.move(to: CGPoint(x: x0, y: y0)); p.addLine(to: CGPoint(x: x1, y: y1 - 4)); p.addLine(to: CGPoint(x: x1, y: y0)); p.closeSubpath(); return p }()); under.fillColor = hex("000000", 0.28); under.strokeColor = .clear; pen.addChild(under)   // the dark under the flight
    for i in 0..<TREADS { let u0 = CGFloat(i) / CGFloat(TREADS), u1 = CGFloat(i + 1) / CGFloat(TREADS), tx = x0 + (x1 - x0) * u0, ty = y0 + (y1 - y0 - 4) * u1, tw = (x1 - x0) / CGFloat(TREADS)
      q(tx - 2, y0 + (y1 - y0 - 4) * u0, 3, ty - (y0 + (y1 - y0 - 4) * u0), "2a2018")   // riser
      q(tx - 3, ty - 5.5, tw + 6, 2.5, "000000", 0.35); box3(tx - 3, ty - 3, tw + 6, 3.5, 5, i % 2 == 0 ? "6a5038" : "644a34"); q(tx - 3, ty + 0.2, tw + 6, 0.7, "a8865c", 0.6); q(tx + tw * 0.3, ty - 2, tw * 0.5, 0.5, "3a2a1c", 0.5) }   // tread, its worn nosing, its shadow
    let sg = SKShapeNode(path: st); sg.fillColor = hex("3a2c20"); sg.strokeColor = hex("1a1410"); sg.lineWidth = 1; sg.zPosition = 1; pen.addChild(sg)   // the stringer in front
    for i in 0...TREADS { let u = CGFloat(i) / CGFloat(TREADS), px = x0 + (x1 - x0) * u, py = y0 + (y1 - y0 - 4) * u; if i == 4 || i == 8 { continue }; q(px - 0.8, py, 1.6, 33 - (i % 2 == 0 ? 0 : 1), "4a3828"); q(px - 0.8, py + 10, 1.6, 1.2, "6a5038") }   // balusters, two of them gone
    let rail = SKShapeNode(path: { let p = CGMutablePath(); p.move(to: CGPoint(x: x0 - 4, y: y0 + 34)); p.addLine(to: CGPoint(x: x1 + 4, y: y1 + 30)); return p }()); rail.strokeColor = hex("5a4430"); rail.lineWidth = 3; rail.zPosition = 2; pen.addChild(rail)
    let hi = SKShapeNode(path: { let p = CGMutablePath(); p.move(to: CGPoint(x: x0 - 4, y: y0 + 35.2)); p.addLine(to: CGPoint(x: x1 + 4, y: y1 + 31.2)); return p }()); hi.strokeColor = hex("a07a52", 0.7); hi.lineWidth = 0.8; hi.zPosition = 2; pen.addChild(hi)   // the rail worn pale on top by hands
    for (nx, ny, nh) in [(x0 - 6, y0, CGFloat(40)), (x1 + 1, y1 - 2, CGFloat(38))] { q(nx, ny, 5, nh, "4a3626"); q(nx + 3.6, ny, 1.4, nh, "000000", 0.3); q(nx - 1, ny + nh, 7, 2.5, "5a4430"); q(nx + 0.8, ny + nh + 2.5, 3.4, 2, "6a5038") } }   // newel posts with their caps

  // A tap in the house that is not on anything: on a person, choose them; on a floor, walk the chosen one there, by the stairs if need be.
  func homeTapWalk(_ p: CGPoint) { guard let g = game, p.y > 62, p.y < H - 46 else { return }
    let w = CGPoint(x: (p.x - world.position.x) / camZ, y: (p.y - world.position.y) / camZ)
    for i in g.alive where i != sel { if let n = figs.childNode(withName: "f\(i)"), abs(n.position.x - w.x) < 16, w.y > n.position.y - 4, w.y < n.position.y + 72 { sel = i; Sound.shared.tap(); hudT = 1; go(.home); return } }
    guard let f = (0..<3).first(where: { w.y >= fy($0) && w.y < fy($0 + 1) }), g.s.survivors.indices.contains(sel), g.s.survivors[sel].alive else { return }
    if placing != "" { placeAt(g, f, Double((w.x - hx) / hw)); return }
    if f == 2 && g.s.flags["stairsOut"] == 1 && g.s.survivors[sel].floor < 2 { say("The stairs are out · mend them first"); return }
    if g.s.survivors[sel].busy > 0 { stopWork(sel); return }   // a tap away from the job stops it, and that is all it does
    if let id = armed[sel], clock - armedT < 8, hypot(p.x - armedAt.x, p.y - armedAt.y) < 46, let sp = SPOTS.first(where: { $0.id == id }) { useSpot(sp); return }   // the camera moved the thing from under the finger: the same place on the glass still means it
    armed[sel] = nil
    let fx0 = Double(min(0.97, max(0.03, (w.x - hx) / hw))); Sound.shared.tap(); camOff = .zero
    g.s.survivors[sel].tx = fx0; g.s.survivors[sel].tfloor = f; g.s.survivors[sel].spot = ""; fx.run[sel] = isDoubleTap(p); showRoute(sel)
    let m = SKShapeNode(ellipseOf: CGSize(width: 22, height: 6)); m.strokeColor = hex("e0b860", 0.9); m.lineWidth = 1.5; m.fillColor = .clear; m.position = CGPoint(x: hx + hw * CGFloat(fx0), y: fy(f) + 6); m.zPosition = 3; figs.addChild(m)
    m.run(.sequence([.group([.scale(to: 1.6, duration: 0.7), .fadeOut(withDuration: 0.7)]), .removeFromParent()])) }
  // A running foot kicks up a little grit behind it.
  func kickDust(_ parent: SKNode, _ at: CGPoint, _ face: CGFloat) { for k in 0..<3 { let d = SKShapeNode(circleOfRadius: 2 + CGFloat(k)); d.fillColor = hex("8a8478", 0.35); d.strokeColor = .clear; d.position = CGPoint(x: at.x - face * 6, y: at.y + 2); d.zPosition = 2; parent.addChild(d)
      d.run(.sequence([.group([.moveBy(x: -face * CGFloat(8 + k * 6), y: CGFloat(4 + k * 3), duration: 0.5), .scale(to: 2, duration: 0.5), .fadeOut(withDuration: 0.5)]), .removeFromParent()])) } }
  // The flight before it is mended: the top half fallen in, a few treads hanging, the rest a heap at the foot.
  func drawBrokenStairs() { let l = LINKS[1], x0 = hx + hw * CGFloat(l.bot), x1 = hx + hw * CGFloat(l.top), y0 = fy(l.a) + 5, y1 = fy(l.a + 1) + 5
    for i in 0..<5 { let u0 = CGFloat(i) / CGFloat(TREADS), u1 = CGFloat(i + 1) / CGFloat(TREADS), tx = x0 + (x1 - x0) * u0, tw = (x1 - x0) / CGFloat(TREADS), ty = y0 + (y1 - y0 - 4) * u1
      q(tx - 2, y0 + (y1 - y0 - 4) * u0, 3, ty - (y0 + (y1 - y0 - 4) * u0), "2a2018"); q(tx - 3, ty - 3, tw + 6, 3.5, "5a4430") }
    poly([(x0 - 6, y0), (x0 + (x1 - x0) * 0.45, y0 + (y1 - y0) * 0.45), (x0 + (x1 - x0) * 0.45 + 12, y0 + (y1 - y0) * 0.45 - 4), (x0 + 6, y0)], "32261c")
    for k in 0..<3 { tilt(x1 - 10 - CGFloat(k) * 9, y1 - 12 - CGFloat(k) * 10, 14, 3, "5a4430", 0.9 + CGFloat(k) * 0.3) }   // treads hanging from the top
    for k in 0..<7 { tilt(x0 + 30 + CGFloat(k) * 8, y0 + CGFloat(k % 3) * 3, 16, 3, ["5a4430", "4a3828", "6a5038"][k % 3], CGFloat(k) * 0.5 - 1.2) }   // the heap at the foot
    q(x1 + 1, y1 - 2, 5, 38, "4a3626"); q(x1, y1 + 36, 7, 2.5, "5a4430")
    tilt(x1 - 22, y1 + 22, 40, 2.6, "5a4430", 0.62); for k in 0..<3 { q(x1 - 30 + CGFloat(k) * 9, y1 + 2 + CGFloat(k) * 6, 1.6, 16 - CGFloat(k) * 3, "4a3828") }   // the rail hanging loose with a few balusters
    q(x0 - 6, y0, 5, 30, "4a3626"); tilt(x0 - 3, y0 + 31, 6, 3, "6a5038", 0.5)   // the post at the foot, snapped
    for k in 0..<5 { tilt(x0 + (x1 - x0) * 0.45 + 2 + CGFloat(k) * 2, y0 + (y1 - y0) * 0.45 - 3 + CGFloat(k % 2) * 3, 1.2, 7, "8a6a48", 0.3 * CGFloat(k) - 0.6) } }   // splinters where it broke
  // The way someone will go, shown for a moment: along the floor, up or down the flight or the ladder, and on to the spot.
  func showRoute(_ i: Int) { guard let g = game, g.s.survivors.indices.contains(i) else { return }; let v = g.s.survivors[i]
    var pts: [CGPoint] = [CGPoint(x: hx + hw * CGFloat(v.x), y: fy(v.floor) + 8)]; var f = v.floor, x = v.x
    while f != v.tfloor { let up = v.tfloor > f, l = g.link(f, up: up); let a = up ? l.bot : l.top, b = up ? l.top : l.bot
      pts.append(CGPoint(x: hx + hw * CGFloat(a), y: fy(f) + 8)); f += up ? 1 : -1; x = b; pts.append(CGPoint(x: hx + hw * CGFloat(x), y: fy(f) + 8)) }
    pts.append(CGPoint(x: hx + hw * CGFloat(v.tx), y: fy(v.tfloor) + 8)); guard pts.count > 2 else { return }
    let p = CGMutablePath(); p.move(to: pts[0]); for q in pts.dropFirst() { p.addLine(to: q) }
    let dash = SKShapeNode(path: p.copy(dashingWithPhase: 0, lengths: [5, 5])); dash.strokeColor = hex("e0b860", 0.75); dash.lineWidth = 1.6; dash.zPosition = 2; figs.addChild(dash)
    dash.run(.sequence([.wait(forDuration: 0.8), .fadeOut(withDuration: 0.6), .removeFromParent()])) }
}
