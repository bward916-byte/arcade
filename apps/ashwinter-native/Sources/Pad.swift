import SpriteKit

// The walking pad: a round thumb pad on the street and in the rooms you search.
// Put a thumb on it and slide left or right to walk that way; let go to stop. Pressing it twice quickly runs. Things are still tapped.
extension GameScene {
  var padWanted: Bool { if demoI >= 0 || nightFalling { return false }
    if mode == .walk { return !arriving }
    if mode == .scav, let sc = scav { return !sc.peek && sc.card.isEmpty }
    return false }
  var padC: CGPoint { CGPoint(x: max(safeL, 12) + 62, y: (mode == .scav ? 64 : H * 0.08 + 10) + 50) }
  func padIn(_ p: CGPoint) -> Bool { padWanted && hypot(p.x - padC.x, p.y - padC.y) < 66 }
  func padDraw() { childNode(withName: "pad")?.removeFromParent(); padShown = padWanted; padMode = mode; if !padShown { return }
    let n = SKNode(); n.name = "pad"; n.zPosition = 900; n.position = padC; addChild(n)
    let base = SKShapeNode(circleOfRadius: 50); base.fillColor = hex("14171a", 0.7); base.strokeColor = LINE; base.lineWidth = 1.5; n.addChild(base)
    for d in [-1, 1] { let a = CGMutablePath(), s = CGFloat(d); a.move(to: CGPoint(x: s * 43, y: 0)); a.addLine(to: CGPoint(x: s * 34, y: 7)); a.addLine(to: CGPoint(x: s * 34, y: -7)); a.closeSubpath()
      let t = SKShapeNode(path: a); t.fillColor = hex("8a8478"); t.strokeColor = .clear; n.addChild(t) }
    let k = SKShapeNode(circleOfRadius: 23); k.name = "knob"; k.lineWidth = 1.5; n.addChild(k); padKnobShow() }
  func padKnobShow() { guard let k = childNode(withName: "pad")?.childNode(withName: "knob") as? SKShapeNode else { return }
    k.position = CGPoint(x: padKnob, y: 0); k.fillColor = padDir != 0 ? hex("3a5a40") : hex("34383d"); k.strokeColor = padDir != 0 ? GREEN : hex("8a8478") }
  func padMove(_ p: CGPoint) { let dx = p.x - padC.x; padKnob = min(28, max(-28, dx)); let d = dx > 9 ? 1 : (dx < -9 ? -1 : 0)
    if d == 0 && padDir != 0 { padStop() }; padDir = d; padKnobShow() }
  func padPress(_ p: CGPoint) { let fast = isDoubleTap(p)
    if mode == .walk { fx.walkRun = fast }
    if mode == .scav, let sc = scav { sc.run = fast && !sc.sneak; if sc.run { say("Running · everyone will hear", 1.6) } }
    padMove(p) }
  func padStop() { if mode == .walk { walkTX = walkX }
    if mode == .scav, let sc = scav, sc.pfloor == sc.tfloor { sc.tx = sc.px } }
  func padLift() { if padDir != 0 { padStop() }; padDir = 0; padKnob = 0; padKnobShow() }
  func padStep() { if padDir != 0 && !padWanted { padDir = 0; padKnob = 0 }
    if padShown != padWanted || padMode != mode { padDraw() }
    if padDir == 0 { return }; let d = CGFloat(padDir)
    if mode == .walk { walkTX = min(walkLen - 30, max(40, walkX + d * 40)) }
    if mode == .scav, let sc = scav, sc.climb <= 0, sc.pfloor == sc.tfloor {
      sc.hidden = false; sc.goal = -1; sc.armedSpot = -1; sc.searching = 0; sc.toDoor = false
      var to = min(sc.width - 20, max(20, sc.px + d * 40)); if let st = sc.sit, !st.open, sc.pfloor == st.floor { to = min(to, st.door - 26) }
      sc.tx = to } }
}
