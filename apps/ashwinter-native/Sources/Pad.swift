import SpriteKit

// The walking pad: two held buttons, left and right, on the street and in the rooms you search.
// Holding one walks that way; letting go stops. Pressing twice quickly runs. Things are still tapped.
extension GameScene {
  var padWanted: Bool { if demoI >= 0 || nightFalling { return false }
    if mode == .walk { return !arriving }
    if mode == .scav, let sc = scav { return !sc.peek && sc.card.isEmpty }
    return false }
  func padRect(_ d: Int) -> CGRect { let x = max(safeL, 12) + 4 + (d > 0 ? 74 : 0), y: CGFloat = mode == .scav ? 64 : H * 0.08 + 10; return CGRect(x: x, y: y, width: 66, height: 54) }
  func padHit(_ p: CGPoint) -> Int { if !padWanted { return 0 }; for d in [-1, 1] where padRect(d).insetBy(dx: -5, dy: -8).contains(p) { return d }; return 0 }
  func padDraw() { childNode(withName: "pad")?.removeFromParent(); padShown = padWanted; padDrawn = padDir; padMode = mode; if !padShown { return }
    let n = SKNode(); n.name = "pad"; n.zPosition = 900; addChild(n)
    for d in [-1, 1] { let r = padRect(d), on = padDir == d
      let b = SKShapeNode(rect: r, cornerRadius: 9); b.fillColor = on ? hex("3a5a40") : hex("24272b", 0.86); b.strokeColor = on ? GREEN : LINE; b.lineWidth = 1.5; n.addChild(b)
      let a = CGMutablePath(), cx = r.midX, cy = r.midY, s = CGFloat(d); a.move(to: CGPoint(x: cx + s * 12, y: cy)); a.addLine(to: CGPoint(x: cx - s * 8, y: cy + 12)); a.addLine(to: CGPoint(x: cx - s * 8, y: cy - 12)); a.closeSubpath()
      let t = SKShapeNode(path: a); t.fillColor = on ? hex("dff0d8") : INK; t.strokeColor = .clear; n.addChild(t) } }
  func padPress(_ d: Int, _ p: CGPoint) { padDir = d; let fast = isDoubleTap(p)
    if mode == .walk { fx.walkRun = fast }
    if mode == .scav, let sc = scav { sc.run = fast && !sc.sneak; if sc.run { say("Running · everyone will hear", 1.6) } }
    padDraw() }
  func padLift() { if padDir == 0 { return }; padDir = 0
    if mode == .walk { walkTX = walkX }
    if mode == .scav, let sc = scav, sc.pfloor == sc.tfloor { sc.tx = sc.px }
    padDraw() }
  func padStep() { if padDir != 0 && !padWanted { padDir = 0 }
    if padShown != padWanted || padMode != mode || padDrawn != padDir { padDraw() }
    if padDir == 0 { return }; let d = CGFloat(padDir)
    if mode == .walk { walkTX = min(walkLen - 30, max(40, walkX + d * 40)) }
    if mode == .scav, let sc = scav, sc.climb <= 0, sc.pfloor == sc.tfloor {
      sc.hidden = false; sc.goal = -1; sc.armedSpot = -1; sc.searching = 0; sc.toDoor = false
      var to = min(sc.width - 20, max(20, sc.px + d * 40)); if let st = sc.sit, !st.open, sc.pfloor == st.floor { to = min(to, st.door - 26) }
      sc.tx = to } }
}
