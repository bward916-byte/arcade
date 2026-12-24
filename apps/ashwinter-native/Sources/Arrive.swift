import SpriteKit

extension GameScene {
  // The end of the walk home. The survivor goes up to the front door, it swings in on the dark, they go inside and the street goes black.
  // Then the house opens seen whole, cellar and all, so the ground floor reads as the ground floor, and only after a moment does the view settle in on them.
  // "Skip the walk" comes here too: it sets them down a few steps short of the house and plays the same ending.
  func arriveHome() { if arriving { return }; arriving = true
    guard !shotMode, let road = world.childNode(withName: "road"), let me = road.childNode(withName: "me") else { arrived(); return }
    let doorL: CGFloat = WALK_LEN - 60 + 21, gy: CGFloat = H * 0.3
    if walkX < WALK_LEN - 90 { walkX = WALK_LEN - 90 }
    walkTX = doorL + 12; fx.walkRun = false
    let dark = SKSpriteNode(color: hex("040303"), size: CGSize(width: 24, height: 50)); dark.anchorPoint = .zero; dark.position = CGPoint(x: doorL, y: gy)
    let leaf = SKSpriteNode(color: hex("3a2c22"), size: CGSize(width: 24, height: 50)); leaf.anchorPoint = .zero; leaf.position = dark.position
    let edge = SKSpriteNode(color: hex("5a4636"), size: CGSize(width: 2, height: 50)); edge.anchorPoint = CGPoint(x: 1, y: 0); edge.position = CGPoint(x: 24, y: 0); leaf.addChild(edge)
    let at = road.children.firstIndex(of: me) ?? road.children.count   // under the survivor, over the painted door
    road.insertChild(dark, at: at); road.insertChild(leaf, at: at + 1)
    Sound.shared.creak()
    let swing = SKAction.scaleX(to: 0.12, duration: 0.55); swing.timingMode = .easeOut
    leaf.run(.sequence([.wait(forDuration: 0.35), swing]))
    me.run(.sequence([.wait(forDuration: 0.95), .fadeOut(withDuration: 0.4)]))
    let bk = SKSpriteNode(color: .black, size: CGSize(width: W, height: H)); bk.position = CGPoint(x: W / 2, y: H / 2); bk.zPosition = 950; bk.alpha = 0; addChild(bk)
    let done = SKAction.run { [weak self] in self?.arrived() }
    bk.run(.sequence([.wait(forDuration: 1.4), .fadeIn(withDuration: 0.45), done, .removeFromParent()])) }

  func arrived() { arriving = false
    if let g = game, g.s.survivors.indices.contains(0) { g.s.survivors[0].floor = 1; g.s.survivors[0].tfloor = 1; g.s.survivors[0].x = 0.025; g.s.survivors[0].tx = 0.3 }   // in at the front door, walking on into the room
    go(.home); if !shotMode { camZ = 1; arriveHold = 1.4 }; doorIn() }
}
