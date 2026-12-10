import SpriteKit

// The walk to a night's place: a dark street, dead cars, people warming at drums, sometimes someone in the road,
// and the place itself at the far end. Further and more dangerous places are a longer walk. Reaching the door starts the night out.
extension GameScene {
  func startWalkOut(_ i: Int) { guard let g = game, let p = g.place(g.s.survivors[i].dest) else { startScav(i); return }
    walkOut = i; walkLen = min(1900, 1000 + CGFloat(p.danger) * 170); walkX = 60; walkTX = 60; walkCap = 0; walkFoeDone = false
    var k = g.s.day * 17; for u in p.id.unicodeScalars { k = (k * 31 + Int(u.value)) % 9973 }
    walkFoe = p.danger >= 3 && seeded(k) < 0.25 + Double(p.danger) * 0.1 ? walkLen * (0.45 + 0.2 * CGFloat(seeded(k + 1))) : -1
    go(.walk) }

  func walkOutCaps() -> [(CGFloat, String)] { guard let g = game, walkOut >= 0, let p = g.place(g.s.survivors[walkOut].dest) else { return [] }
    let nm = g.s.survivors[walkOut].name
    return [(80, nm + " heads out for the " + p.name + " · " + ["safe", "quiet", "some risk", "risky", "dangerous", "deadly"][min(5, p.danger)]),
            (walkLen * 0.3, ["Keep to the middle of the road. Doorways hide people.", "Nobody burns a light this late without a reason.", "The cold gets in through the boots first."][g.s.day % 3]),
            (walkLen - 300, "The " + p.name + ". The door is ahead.")] }

  func drawWalkOut(_ g: Game, _ gy: CGFloat) { guard let p = g.place(g.s.survivors[walkOut].dest) else { return }
    var k = g.s.day * 13; for u in p.id.unicodeScalars { k = (k * 33 + Int(u.value)) % 9973 }
    gradient("03050c", "0e1522", to: world); sky(g.s.camp, to: world); skyline(gy, seed: k % 97, to: world)
    let road = SKNode(); road.name = "road"; world.addChild(road)
    box(-300, 0, walkLen + 900, gy, fill: hex("0e0e10"), to: road); box(-300, gy - 4, walkLen + 900, 4, fill: hex("24242a"), to: road)
    var x: CGFloat = 0; while x < walkLen + 400 { box(x, gy * 0.5, 46, 3, fill: hex("2e2e28"), to: road); x += 120 }
    pen = road; walkStreet(gy, len: walkLen - 260, seed: k % 50 + 3)
    let cars = Int(walkLen / 360); for c in 0..<cars { let cx = 300 + CGFloat(c) * 360 + CGFloat(seeded(k + c * 3)) * 80; if cx > walkLen - 420 { break }; walkCar(cx, gy, c + k) }
    // drums burning, with whoever has nowhere else to be
    for d in 0..<max(1, Int(walkLen / 600)) { let dx = 520 + CGFloat(d) * 600 + CGFloat(seeded(k + d * 11)) * 120; if dx > walkLen - 420 { break }
      rr(dx - 9, gy, 18, 24, "3a3430", 2, "141210"); q(dx - 9, gy + 7, 18, 2, "241e1a"); q(dx - 9, gy + 16, 18, 2, "241e1a")
      for j in 0..<3 { flame(dx - 5 + CGFloat(j) * 5, gy + 23, 7, 14 + CGFloat(j % 2) * 6, ["ff8a28", "ffc040", "ff9a30"][j], j + d, to: road) }
      let gl = SKSpriteNode(texture: glowTex); gl.size = CGSize(width: 260, height: 260); gl.blendMode = .add; gl.position = CGPoint(x: dx, y: gy + 30); road.addChild(gl)
      gl.run(.repeatForever(.sequence([.fadeAlpha(to: 0.72, duration: 0.24), .fadeAlpha(to: 1, duration: 0.36)])))
      if seeded(k + d * 5) < 0.7 { let n = person(["5a5448", "476a66", "6a4b5c", "4d5d78"][d % 4], SKINS[(d * 5 + 2) % 6], "", d + 11); n.position = CGPoint(x: dx + 26, y: gy); road.addChild(n); stride(n, 0, -1)
        limb(n, "armL")?.zRotation = 1.2; limb(n, "foreL")?.zRotation = 0.9; limb(n, "armR")?.zRotation = 1.0; limb(n, "foreR")?.zRotation = 1.1 } }   // hands out to the fire
    if walkFoe > 0 { let f = person("3a2420", SKINS[k % 6], "", k % 40 + 20); f.name = "foe"; f.position = CGPoint(x: walkFoe, y: gy); road.addChild(f); stride(f, 0, -1) }
    // the place: a dark front with its name over the door
    let fx = walkLen - 200; q(fx - 40, gy, 300, H * 0.5, "16151a"); q(fx - 40, gy + H * 0.5 - 5, 300, 5, "000000", 0.5)
    q(fx + 50, gy, 42, 66, "0a0a0c"); q(fx + 54, gy, 34, 62, "2a221c"); dot(fx + 84, gy + 32, 1.8, "c8a860")
    q(fx + 10, gy + 82, 140, 26, "201c18"); text(p.name.uppercased(), fx + 80, gy + 95, 12, hex("c8b898"), font: FONTB, to: road)
    for wx in [fx - 20, fx + 170] { q(wx, gy + 40, 30, 40, "0f1418"); q(wx + 14, gy + 40, 2, 40, "16151a") }
    let v = g.s.survivors[walkOut], me = person(v.coat, SKINS[walkOut % 6], "", walkOut, pack: true); me.name = "me"; road.addChild(me)
    layoutWalk(0); drawWalkHud() }

  // Someone in the road: he turns when you come close. With a weapon in hand he lets you by; without one he takes a swing as you pass.
  func walkOutTick(_ dt: Double) { guard walkFoe > 0, !walkFoeDone, let g = game, walkOut >= 0 else { return }
    let road = world.childNode(withName: "road"), foe = road?.childNode(withName: "foe"), d = abs(walkX - walkFoe)
    if d < 200 { stride(foe ?? SKNode(), 0, walkX < walkFoe ? -1 : 1) }
    let warn = "Someone in the road ahead · he has seen you"; if d < 170 && d >= 30 && msg != warn { msg = warn; msgT = 3; hudT = 1 }
    guard d < 30 else { return }; walkFoeDone = true
    if g.bestWeapon() >= 3 { msg = "He sees what you are carrying and steps back"; msgT = 4 }
    else { let v = g.s.survivors[walkOut]; g.s.survivors[walkOut].health = clamp(v.health - 10 * (1 - g.armor(v)), 0, 100); Sound.shared.thud(); msg = "He swung at you as you pushed past"; msgT = 4 }
    foe?.run(.sequence([.moveBy(x: 90, y: 0, duration: 1.2), .fadeOut(withDuration: 0.5), .removeFromParent()])); hudT = 1 }
}
