import SpriteKit

// The walk to a night's place: a dark street, dead cars, people warming at drums, sometimes someone in the road,
// and the place itself at the far end. Further and more dangerous places are a longer walk. Reaching the door starts the night out.
let WARM_LINES = ["Keep to the middle, friend.", "Truck went by an hour ago. No lights.", "You want warm, stand here a minute.", "Don't go past the canal tonight.", "Seen you before. Still alive, then.", "Dogs are out by the pound.", "Nothing left in the shops this side.", "If you find batteries, I'll trade.", "Pull up close. The wood is wet but it burns.", "Heard a shot down by the depot. Go round.", "You look like you need this more than me.", "Keep your hands where I can see them. Good. Warm up."]
extension GameScene {
  func startWalkOut(_ i: Int) { guard let g = game, let p = g.place(g.s.survivors[i].dest) else { startScav(i); return }
    fx.beamX = -9999; fx.beamHold = 0
    walkOut = i; walkLen = min(1900, 1000 + CGFloat(p.danger) * 170); walkX = max(60, safeL + 52); walkTX = walkX; walkCap = 0; walkFoeDone = false
    var k = g.s.day * 17; for u in p.id.unicodeScalars { k = (k * 31 + Int(u.value)) % 9973 }
    walkFoe = p.danger >= 3 && seeded(k) < 0.25 + Double(p.danger) * 0.1 ? walkLen * (0.45 + 0.2 * CGFloat(seeded(k + 1))) : -1
    go(.walk) }

  func walkOutCaps() -> [(CGFloat, String)] { guard let g = game, walkOut >= 0, let p = g.place(g.s.survivors[walkOut].dest) else { return [] }
    let nm = g.s.survivors[walkOut].name
    let mids = (["outbreak": ["A loudspeaker somewhere, far off: stay in your homes, stay in your homes.", "A red cross on every third door down this street."], "heat": ["The road is still warm through your soles at midnight.", "Something is moving in the dry canal. Leave it be."], "impact": ["The road has a step in it now, a hand high, where the ground moved.", "Salt on the wind from the flooded docks."], "ash": ["The snow squeaks under the boot, grey on top.", "Every window on this street is black."]][g.s.camp] ?? []) + ["Keep to the middle of the road. Doorways hide people.", "Nobody burns a light this late without a reason."] + (g.s.camp == "heat" ? [] : ["The cold gets in through the boots first."])   // what the street is like on the way, by the campaign
    return [(80, nm + " heads out for the " + p.name + " · " + ["safe", "quiet", "some risk", "risky", "dangerous", "deadly"][min(5, p.danger)]),
            (walkLen * 0.3, mids[g.s.day % mids.count]),
            (walkLen - 300, "The " + p.name + ". " + (p.id != "relay" && g.s.signal >= SIGNAL_MAX && g.roads.contains(where: { $0.flag == "relay" && ($0.a == p.id || $0.b == p.id) }) ? "The road to the relay starts past it." : "The door is ahead."))] }

  func drawWalkOut(_ g: Game, _ gy: CGFloat) { guard let p = g.place(g.s.survivors[walkOut].dest) else { return }
    var k = g.s.day * 13; for u in p.id.unicodeScalars { k = (k * 33 + Int(u.value)) % 9973 }
    gradient("03050c", "0e1522", to: world); if g.s.weather == "clear" || g.s.weather == "rain" { nightSky(world, k, dim: g.s.camp == "ash" ? 0.4 : (g.s.weather == "rain" ? 0.3 : 1)) }; sky(g.s.camp, to: world); walkBackFires(gy, k); skyline(gy, seed: k % 97, to: world)
    if g.s.camp != "storm" && !shotMode { let fl = SKSpriteNode(texture: glowTex); fl.size = CGSize(width: 50, height: 30); fl.blendMode = .add; fl.color = hex("ffd8a0"); fl.colorBlendFactor = 1; fl.alpha = 0; fl.position = CGPoint(x: W * 0.7, y: gy + H * 0.18); world.addChild(fl)   // far off over the roofs, now and then, a flash and then the sound of it
      fl.run(.repeatForever(.sequence([.wait(forDuration: 7, withRange: 8), .run { fl.position.x = CGFloat.random(in: self.W * 0.15...self.W * 0.9) }, .fadeAlpha(to: 0.9, duration: 0.04), .fadeOut(withDuration: 0.25), .wait(forDuration: 0.5), .run { Sound.shared.farShot() }]))) }
    let road = SKNode(); road.name = "road"; world.addChild(road)
    pen = road; wall(-300, 0, walkLen + 900, gy - 14, "concrete", "111113", k % 50, edges: 0, ao: 0.4)   // the road: worn asphalt, cracked, patched, with holes in it
    wall(-300, gy - 14, walkLen + 900, 14, "block", "1c1c20", k % 50 + 1, edges: 0, ao: 0.2); box(-300, gy - 14, walkLen + 900, 2.5, fill: hex("2e2e34"), to: road); box(-300, gy - 16, walkLen + 900, 2, fill: hex("000000", 0.5), to: road)
    var hx0: CGFloat = 180; var hk = k; while hx0 < walkLen + 300 { hk += 1; let hw0 = 20 + CGFloat(seeded(hk)) * 40, hy = 6 + CGFloat(seeded(hk + 3)) * (gy - 40)
      let ph = SKShapeNode(ellipseOf: CGSize(width: hw0, height: hw0 * 0.18)); ph.fillColor = hex("060607", 0.85); ph.strokeColor = hex("2a2a2e", 0.6); ph.lineWidth = 0.8; ph.position = CGPoint(x: hx0, y: hy); road.addChild(ph)
      let cr = SKShapeNode(path: { let p = CGMutablePath(); p.move(to: CGPoint(x: hx0 + hw0 * 0.5, y: hy)); var cx = hx0 + hw0 * 0.5, cy = hy; for j in 0..<5 { cx += 8 + CGFloat(seeded(hk + j)) * 10; cy += CGFloat(seeded(hk * 3 + j) - 0.5) * 6; p.addLine(to: CGPoint(x: cx, y: cy)) }; return p }()); cr.strokeColor = hex("050506", 0.8); cr.lineWidth = 0.7; road.addChild(cr)
      hx0 += 220 + CGFloat(seeded(hk + 9)) * 260 }
    var x: CGFloat = 0; while x < walkLen + 400 { box(x, gy * 0.5, 46, 3, fill: hex("4a4a40", 0.55), to: road); box(x + 30, gy * 0.5, 9, 3, fill: hex("111113", 0.8), to: road); x += 120 }   // the centre line, worn through in places
    var mh: CGFloat = 300; while mh < walkLen { let m = SKShapeNode(ellipseOf: CGSize(width: 26, height: 5)); m.fillColor = hex("1c1c1e"); m.strokeColor = hex("3a3a3e"); m.lineWidth = 1; m.position = CGPoint(x: mh, y: gy * 0.72); road.addChild(m); for gx in -2...2 { let ln = SKSpriteNode(color: hex("0e0e10"), size: CGSize(width: 0.8, height: 3.4 - CGFloat(abs(gx)) * 0.8)); ln.position = CGPoint(x: CGFloat(gx) * 4.5, y: 0); m.addChild(ln) }; let rim = SKSpriteNode(color: hex("6a6a70"), size: CGSize(width: 14, height: 0.6)); rim.alpha = 0.6; rim.position = CGPoint(x: -2, y: 2.2); m.addChild(rim); mh += 640 }   // ribbed, the far rim catching light   // manhole covers
    pen = road; walkStreet(gy, len: walkLen - 260, seed: k % 50 + 3)
    if !shotMode && g.s.weather != "rain" { for p in 0..<4 { let sh = SKSpriteNode(color: hex(["d8d0bc", "c8c0aa", "e0dccc", "b8b0a0"][p]), size: CGSize(width: 7, height: 5)); let y0 = 8 + CGFloat(seeded(k + p * 5)) * (gy - 24); sh.position = CGPoint(x: -40, y: y0); sh.alpha = 0.7; road.addChild(sh)   // a sheet of paper blown along the road
        let len = walkLen + 300, t = 9 + seeded(k + p) * 6
        sh.run(.sequence([.wait(forDuration: Double(p) * 3.5), .repeatForever(.sequence([.move(to: CGPoint(x: -40, y: y0), duration: 0), .group([.moveBy(x: len, y: 0, duration: t), .repeat(.sequence([.moveBy(x: 0, y: 6, duration: 0.25), .moveBy(x: 0, y: -6, duration: 0.3)]), count: Int(t / 0.55)), .rotate(byAngle: 9, duration: t)]), .wait(forDuration: 4)]))])) } }
    let cars = Int(walkLen / 360); for c in 0..<cars { let cx = 300 + CGFloat(c) * 360 + CGFloat(seeded(k + c * 3)) * 80; if cx > walkLen - 420 { break }; walkCar(cx, gy, c + k) }
    // puddles in the road: black water that holds the firelight, or skinned over with cracked ice on a cold night
    let icy = g.s.camp != "heat" && g.outdoorTemp(22) < -2 && g.s.weather != "rain"
    var px: CGFloat = 260; var pk = k; while px < walkLen - 300 { pk += 1; let pw = 34 + CGFloat(seeded(pk)) * 60; if seeded(pk + 40) < 0.65 {
        let pd = SKShapeNode(ellipseOf: CGSize(width: pw * 2, height: 7)); pd.fillColor = icy ? hex("96aabe", 0.22) : hex("08090e", 0.6); pd.strokeColor = icy ? hex("dce6f0", 0.4) : hex("78829a", 0.18); pd.lineWidth = 1; pd.position = CGPoint(x: px, y: gy * 0.25 + CGFloat(seeded(pk + 9)) * gy * 0.35); road.addChild(pd)
        if icy { for c in 0..<3 { let cx = CGFloat(seeded(pk + c * 5) - 0.5) * pw; let cr = SKShapeNode(path: { let p = CGMutablePath(); p.move(to: CGPoint(x: cx - 8, y: -1)); p.addLine(to: CGPoint(x: cx, y: 0.5)); p.addLine(to: CGPoint(x: cx + 9, y: -0.5)); return p }()); cr.strokeColor = hex("e6eef6", 0.4); cr.lineWidth = 0.7; pd.addChild(cr) } }
        else { let gl = SKSpriteNode(color: hex("ff9a40"), size: CGSize(width: 14, height: 5)); gl.alpha = 0.35; gl.blendMode = .add; pd.addChild(gl); gl.run(.repeatForever(.sequence([.fadeAlpha(to: 0.18, duration: 0.3), .fadeAlpha(to: 0.4, duration: 0.4)]))) } }
      px += 340 }
    var lt: CGFloat = 120; var lk = k; while lt < walkLen - 200 { lk += 1; let kind = lk % 3; let s = SKSpriteNode(color: hex(kind == 0 ? "6a6760" : (kind == 1 ? "4a463e" : "4a2e26")), size: kind == 0 ? CGSize(width: 9, height: 6) : (kind == 1 ? CGSize(width: 14, height: 2.4) : CGSize(width: 5, height: 3))); s.alpha = 0.5; s.zRotation = CGFloat(seeded(lk + 40)) * 2 - 1; s.position = CGPoint(x: lt, y: gy * (0.1 + CGFloat(seeded(lk * 7 + 2)) * 0.75)); road.addChild(s); lt += 150 + CGFloat(seeded(lk + 3)) * 230 }   // litter in the road, darker by night
    // drums burning, with whoever has nowhere else to be
    for d in 0..<max(1, Int(walkLen / 600)) { let dx = 520 + CGFloat(d) * 600 + CGFloat(seeded(k + d * 11)) * 120; if dx > walkLen - 420 { break }
      let pool = SKSpriteNode(texture: softTex); pool.size = CGSize(width: 220, height: 34); pool.color = hex("ff8a30"); pool.colorBlendFactor = 1; pool.blendMode = .add; pool.alpha = 0.3; pool.position = CGPoint(x: dx, y: gy - 4); road.addChild(pool)   // the fire's light lying on the pavement and the road
      pool.run(.repeatForever(.sequence([.fadeAlpha(to: 0.22, duration: 0.3), .fadeAlpha(to: 0.32, duration: 0.4)])))
      if prop("drum", dx, gy, 0.56, to: road) == nil { rr(dx - 9, gy, 18, 24, "3a3430", 2, "141210"); q(dx - 9, gy + 7, 18, 2, "241e1a"); q(dx - 9, gy + 16, 18, 2, "241e1a") }
      for j in 0..<3 { flame(dx - 5 + CGFloat(j) * 5, gy + 23, 7, 14 + CGFloat(j % 2) * 6, ["ff8a28", "ffc040", "ff9a30"][j], j + d, to: road) }
      if g.s.camp == "heat" { for m in 0..<4 { let mo = SKSpriteNode(color: hex("e8dcc0"), size: CGSize(width: 1.6, height: 1.2)); mo.position = CGPoint(x: dx, y: gy + 40); road.addChild(mo); mo.run(.repeatForever(.follow(CGPath(ellipseIn: CGRect(x: dx - 14 - CGFloat(m) * 3, y: gy + 30 + CGFloat(m) * 4, width: 28 + CGFloat(m) * 6, height: 14), transform: nil), asOffset: false, orientToPath: false, duration: 1.1 + Double(m) * 0.3))) } }   // on a hot night, moths round the fire
      for s in 0..<5 { let sp = SKSpriteNode(color: hex("ffb050"), size: CGSize(width: 1.4, height: 1.4)); sp.blendMode = .add; let p0 = CGPoint(x: dx - 4 + CGFloat(s % 3) * 4, y: gy + 30); sp.position = p0; sp.alpha = 0; road.addChild(sp)   // sparks going up off the fire
        sp.run(.sequence([.wait(forDuration: Double(s) * 0.5), .repeatForever(.sequence([.move(to: p0, duration: 0), .fadeAlpha(to: 1, duration: 0.05), .group([.moveBy(x: CGFloat(seeded(s + d) - 0.5) * 30, y: 50 + CGFloat(s) * 8, duration: 1.4), .fadeOut(withDuration: 1.4)]), .wait(forDuration: 0.6)]))])) }
      let gl = SKSpriteNode(texture: glowTex); gl.size = CGSize(width: 260, height: 260); gl.blendMode = .add; gl.position = CGPoint(x: dx, y: gy + 30); road.addChild(gl)
      gl.run(.repeatForever(.sequence([.fadeAlpha(to: 0.72, duration: 0.24), .fadeAlpha(to: 1, duration: 0.36)])))
      if seeded(k + d * 5) < 0.7 { let n = person(["5a5448", "476a66", "6a4b5c", "4d5d78"][d % 4], SKINS[(d * 5 + 2) % 6], "", d + 11); n.name = "warm\(d)"; n.position = CGPoint(x: dx + 26, y: gy); road.addChild(n); stride(n, 0, -1)
        limb(n, "armL")?.zRotation = 1.2; limb(n, "foreL")?.zRotation = 0.9; limb(n, "armR")?.zRotation = 1.0; limb(n, "foreR")?.zRotation = 1.1 } }   // hands out to the fire
    // a wet road throws the drum fires back in long streaks, and rain jumps where it lands; fog lies in the street in banks
    if g.s.weather == "rain" || g.s.weather == "storm" { for d in 0..<max(1, Int(walkLen / 600)) { let dx = 520 + CGFloat(d) * 600 + CGFloat(seeded(k + d * 11)) * 120; if dx > walkLen - 420 { break }
        let st = SKSpriteNode(texture: softTex); st.size = CGSize(width: 22, height: gy * 0.9); st.color = hex("ff9a40"); st.colorBlendFactor = 1; st.blendMode = .add; st.alpha = 0.4; st.position = CGPoint(x: dx, y: gy * 0.5); road.addChild(st)
        st.run(.repeatForever(.sequence([.fadeAlpha(to: 0.25, duration: 0.3), .fadeAlpha(to: 0.45, duration: 0.4)]))) }
      for i in 0..<24 { let sp = SKShapeNode(ellipseOf: CGSize(width: 5, height: 1.6)); sp.strokeColor = hex("b8c8d8", 0.5); sp.fillColor = .clear; sp.lineWidth = 0.7; sp.alpha = 0; road.addChild(sp)
        let sx = CGFloat(seeded(k + i * 13)) * walkLen, sy = CGFloat(seeded(k + i * 7)) * (gy - 8) + 4; sp.position = CGPoint(x: sx, y: sy)
        sp.run(.repeatForever(.sequence([.wait(forDuration: seeded(i) * 0.8), .group([.fadeAlpha(to: 0.8, duration: 0.05), .scale(to: 1.6, duration: 0.25)]), .fadeOut(withDuration: 0.15), .scale(to: 1, duration: 0), .moveBy(x: CGFloat(seeded(i + 3) - 0.5) * 40, y: 0, duration: 0)]))) } }
    if g.s.weather == "fog" { for b in 0..<Int(walkLen / 260) { let f = SKSpriteNode(texture: softTex); f.size = CGSize(width: 420, height: 90); f.color = hex("b8bcc4"); f.colorBlendFactor = 1; f.alpha = 0.32; f.zPosition = 20; f.position = CGPoint(x: CGFloat(b) * 260, y: gy + 20 + CGFloat(seeded(k + b)) * 30); road.addChild(f)
        f.run(.repeatForever(.sequence([.moveBy(x: 40, y: 0, duration: 9 + seeded(b) * 5), .moveBy(x: -40, y: 0, duration: 9 + seeded(b) * 5)]))) } }
    if walkFoe > 0 { let f = person("3a2420", SKINS[k % 6], "", k % 40 + 20); f.name = "foe"; f.position = CGPoint(x: walkFoe, y: gy); road.addChild(f); stride(f, 0, -1) }
    // the place: a dark front with its name over the door
    let fx = walkLen - 200; pen = road; wall(fx - 40, gy, 300, H * 0.5, ["brick", "block", "plaster"][k % 3], "1e1a1a", k + 7, edges: 3, ao: 0.8); q(fx - 44, gy + H * 0.5 - 6, 308, 6, "0c0c0e"); q(fx - 44, gy + H * 0.5 - 6, 308, 1, "3a3a40", 0.5)
    q(fx + 46, gy, 50, 70, "0a0a0c"); woodPanel(fx + 54, gy, 34, 62, "2a221c", k); q(fx + 57, gy + 34, 12, 22, "000000", 0.25); q(fx + 73, gy + 34, 12, 22, "000000", 0.25); dot(fx + 84, gy + 32, 1.8, "c8a860"); q(fx + 50, gy, 42, 2, "4a4a50")
    let dgl = SKSpriteNode(texture: softTex); dgl.size = CGSize(width: 60, height: 8); dgl.color = hex("ffb060"); dgl.colorBlendFactor = 1; dgl.blendMode = .add; dgl.alpha = 0.45; dgl.position = CGPoint(x: fx + 71, y: gy + 1); road.addChild(dgl)   // someone's light, under the door
    q(fx + 6, gy + 78, 148, 34, "0c0c0e"); woodPanel(fx + 10, gy + 82, 140, 26, "2a2018", k + 3); text(p.name.uppercased(), fx + 80, gy + 95, 12, hex("d8c8a0"), font: FONTB, to: road); tilt(fx + 140, gy + 88, 12, 1.4, "0c0c0e", 0.5)
    for (j, wx) in [fx - 20, fx + 170].enumerated() { q(wx - 2, gy + 38, 34, 44, "08080a"); q(wx, gy + 40, 30, 40, "0f1418"); q(wx + 14, gy + 40, 2, 40, "16151a"); q(wx - 4, gy + 36, 38, 3, "3a3836"); if (k + j) % 2 == 0 { plank(wx + 15, gy + 52, 36, j); plank(wx + 15, gy + 66, 36, j + 1) } }
    let gl = SKSpriteNode(texture: glowTex); gl.size = CGSize(width: 80, height: 80); gl.blendMode = .add; gl.alpha = 0.6; gl.position = CGPoint(x: fx + 80, y: gy + 118); road.addChild(gl); q(fx + 76, gy + 114, 8, 4, "3a3a40"); q(fx + 79, gy + 112, 2, 2, "ffd890")   // a bulb over the sign, somehow still lit
    pen = road; placeYard(p.id, fx, gy)
    // pigeons picking at the road: they go up when you come close, and anyone ahead looks round
    for f in 0..<(extraOn("birds") ? max(1, Int(walkLen / 700)) : 0) { let fx0 = 380 + CGFloat(f) * 700 + CGFloat(seeded(k + f * 7)) * 160; if fx0 > walkLen - 400 { break }
      let flock = SKNode(); flock.name = "birds\(f)"; flock.position = CGPoint(x: fx0, y: gy); road.addChild(flock)
      for b in 0..<(4 + f % 3) { let p = crowNode() ?? pigeon(); p.position = CGPoint(x: CGFloat(b) * 11 - 20 + CGFloat(seeded(k + b * 3 + f)) * 6, y: 2); p.xScale = seeded(k + b + f * 5) < 0.5 ? -1 : 1; flock.addChild(p)
        p.run(.repeatForever(.sequence([.wait(forDuration: 0.4 + seeded(b + f) * 1.2), .rotate(toAngle: 0.35, duration: 0.08), .rotate(toAngle: 0, duration: 0.1)]))) } }
    let v = g.s.survivors[walkOut], me = person(v.coat, SKINS[walkOut % 6], "", walkOut, pack: true, hero: heroLookFor(v.name, v.gear ?? []), gear: v.gear ?? []); me.name = "me"; road.addChild(me)
    if let rig = me.childNode(withName: "rig") {   // a torch held low in front, its beam on the road ahead and a little haze in it
      let bm = SKSpriteNode(texture: softTex); bm.anchorPoint = CGPoint(x: 0, y: 0.5); bm.size = CGSize(width: 170, height: 46); bm.color = hex("fff0d0"); bm.colorBlendFactor = 1; bm.blendMode = .add; bm.alpha = 0.2; bm.position = CGPoint(x: 9, y: 28); bm.zRotation = -0.22; bm.zPosition = 31; rig.addChild(bm)
      let hs = SKSpriteNode(texture: glowTex); hs.size = CGSize(width: 40, height: 40); hs.blendMode = .add; hs.alpha = 0.6; hs.position = CGPoint(x: 9, y: 28); hs.zPosition = 31; rig.addChild(hs) }
    weather(to: world); wxNode.zPosition = 30   // the same rain, snow and fog as over the house
    walkForeground(road, walkLen, k); if g.s.weather == "snow" || g.s.camp == "ash" { bokeh(g.s.camp == "ash" && g.s.weather != "snow" ? "ash" : "snow") }
    layoutWalk(0); drawWalkHud() }

  // Far off behind the roofs, something still burning: a glow on the underside of the smoke, the smoke leaning with the wind, a spark going up
  func walkBackFires(_ gy: CGFloat, _ k: Int) { for i in 0..<(1 + k % 3) { let fx0 = W * CGFloat(0.15 + 0.35 * Double(i) + seeded(k + i) * 0.2)
      let gl = SKSpriteNode(texture: glowTex); gl.size = CGSize(width: H * 0.9, height: H * 0.6); gl.blendMode = .add; gl.alpha = 0.8; gl.position = CGPoint(x: fx0, y: gy + H * 0.12); world.addChild(gl); gl.run(.repeatForever(.sequence([.fadeAlpha(to: 0.5, duration: 1.1), .fadeAlpha(to: 0.85, duration: 1.4)])))
      for sm in 0..<5 { let s = SKSpriteNode(texture: softTex); s.color = .black; s.colorBlendFactor = 1; s.size = CGSize(width: 60 + CGFloat(sm) * 26, height: 50 + CGFloat(sm) * 20); s.alpha = 0.55 - CGFloat(sm) * 0.08; s.position = CGPoint(x: fx0 - CGFloat(sm) * 22, y: gy + H * (0.22 + 0.1 * CGFloat(sm))); world.addChild(s)
        s.run(.repeatForever(.sequence([.moveBy(x: -10, y: 3, duration: 5 + Double(sm)), .moveBy(x: 10, y: -3, duration: 5 + Double(sm))]))) } } }
  // What stands in front of each kind of place, so you know it before you read the sign.
  func placeYard(_ id: String, _ fx: CGFloat, _ gy: CGFloat) {
    switch id {
    case "station":   // the canopy on its posts, two pumps, a dead price board
      q(fx - 150, gy + 96, 150, 10, "2a2c30"); q(fx - 150, gy + 92, 150, 4, "8a2a22"); for px in [fx - 140, fx - 22] { q(px, gy, 6, 92, "1e2024") }
      for px in [fx - 110, fx - 62] { rr(px, gy, 18, 36, "3a3e44", 2, "121316"); q(px + 4, gy + 22, 10, 7, "101214"); q(px + 16, gy + 10, 4, 14, "1a1c20") }
      q(fx - 190, gy, 5, 70, "1e2024"); q(fx - 204, gy + 70, 34, 30, "2a2c30"); for r in 0..<3 { q(fx - 198, gy + 75 + CGFloat(r) * 8, 22, 4, "4a2a26") }
    case "diner":   // an airliner put down on the road outside, on its belly, slides out
      aircraft("air_airliner", fx - 330, gy, 0.85, dim: 0.5)
    case "hospital", "general":   // an ambulance left with its doors open, and the cross over the entrance
      if id == "general" { aircraft("air_heli", fx - 360, gy, 0.8, dim: 0.5) }   // the rescue helicopter that never left the car park
      rr(fx - 150, gy + 6, 104, 40, "c8c4bc", 3, "4a4844"); rr(fx - 58, gy + 6, 30, 28, "c8c4bc", 3, "4a4844"); q(fx - 54, gy + 20, 20, 11, "1a2028")
      q(fx - 150, gy + 22, 104, 6, "a83028"); q(fx - 108, gy + 30, 14, 4, "a83028"); q(fx - 103, gy + 25, 4, 14, "a83028")
      for wx in [fx - 128, fx - 52] { dot(wx, gy + 6, 8, "0a0a0b"); dot(wx, gy + 6, 3, "3a3a3e") }; q(fx - 160, gy + 8, 9, 34, "bcb8b0")
      q(fx + 62, gy + 118, 18, 6, "a83028"); q(fx + 68, gy + 112, 6, 18, "a83028")
    case "police", "jail":   // a patrol car across the kerb, its light bar dead, and the blue lamp over the door
      rr(fx - 140, gy + 6, 100, 18, "1e2430", 5, "0a0c10"); rr(fx - 118, gy + 22, 54, 16, "e8e8e4", 4, "0a0c10"); q(fx - 112, gy + 25, 20, 10, "11161c"); q(fx - 88, gy + 25, 20, 10, "11161c")
      q(fx - 104, gy + 38, 26, 4, "2a3a6a"); q(fx - 92, gy + 38, 12, 4, "6a2a2a"); for wx in [fx - 120, fx - 60] { dot(wx, gy + 6, 8, "0a0a0b"); dot(wx, gy + 6, 3, "3a3a3e") }
      rr(fx + 64, gy + 112, 14, 12, "2a3a6a", 2, "101420")
    case "pharmacy":   // the green cross, dark, and shutters half down
      q(fx + 154, gy + 96, 22, 7, "2a6a3a"); q(fx + 161, gy + 89, 8, 21, "2a6a3a"); q(fx - 24, gy + 54, 38, 26, "3a3a3e"); for r in 0..<5 { q(fx - 24, gy + 56 + CGFloat(r) * 5, 38, 1, "202024") }
    case "market", "store", "general_store":   // a torn awning and an overturned trolley
      for k in 0..<7 { q(fx - 30 + CGFloat(k) * 18, gy + 78, 18, 14, k % 2 == 0 ? "6a2a26" : "c8c0b0") }; poly([(fx - 30, gy + 78), (fx + 96, gy + 78), (fx + 80, gy + 70), (fx - 14, gy + 72)], "2a1a18")
      q(fx - 120, gy + 4, 30, 2, "6a6a70"); q(fx - 120, gy + 4, 2, 16, "6a6a70"); q(fx - 92, gy + 4, 2, 16, "6a6a70"); q(fx - 120, gy + 18, 30, 2, "6a6a70"); dot(fx - 116, gy + 2, 2.4, "1a1a1c"); dot(fx - 96, gy + 2, 2.4, "1a1a1c")
    case "school":   // a flagpole with nothing on it, and the playground fence
      q(fx - 90, gy, 3, 150, "6a6a70"); dot(fx - 88.5, gy + 150, 3, "8a8a90")
      for k in 0..<9 { q(fx - 200 + CGFloat(k) * 12, gy, 1.5, 40, "3a3a40") }; q(fx - 200, gy + 38, 100, 1.5, "3a3a40"); q(fx - 200, gy + 20, 100, 1, "3a3a40")
    case "military", "bunker":   // sandbags and a striped barrier pole
      if id == "military" { aircraft("air_transport", fx - 330, gy, 0.8, dim: 0.5) }   // a transport stood on the apron behind the wire, ramp down, the hold empty
      for r in 0..<3 { for k in 0..<(5 - r) { rr(fx - 150 + CGFloat(k) * 22 + CGFloat(r) * 11, gy + CGFloat(r) * 10, 22, 11, "6a6040", 4, "2a2618") } }
      q(fx - 30, gy, 6, 34, "3a3e3a"); for k in 0..<6 { q(fx - 24 + CGFloat(k) * 14, gy + 28, 14, 5, k % 2 == 0 ? "c8c0b0" : "8a2a22") }
    case "kennel":   // a run of chain-link with a hole cut in it
      for k in 0..<12 { q(fx - 190 + CGFloat(k) * 14, gy, 1.2, 56, "4a4e52") }; for r in 0..<4 { q(fx - 190, gy + 4 + CGFloat(r) * 16, 168, 1, "4a4e52") }; q(fx - 130, gy, 30, 34, "0e0e10")
    case "hardware", "garage":   // a pallet stack and a dead forklift
      for r in 0..<3 { q(fx - 130, gy + CGFloat(r) * 10, 60, 8, "6a5438"); q(fx - 130, gy + CGFloat(r) * 10 + 8, 60, 2, "2a2018") }
      rr(fx - 56, gy + 4, 36, 26, "a88a2a", 3, "2a2208"); q(fx - 24, gy, 3, 62, "3a3a3e"); q(fx - 20, gy + 4, 14, 2.5, "3a3a3e"); dot(fx - 48, gy + 4, 6, "0a0a0b"); dot(fx - 28, gy + 4, 5, "0a0a0b")
    default:   // a skip full of what people threw out
      q(fx - 130, gy, 70, 30, "3a4a3a"); poly([(fx - 136, gy + 30), (fx - 54, gy + 30), (fx - 60, gy + 24), (fx - 130, gy + 24)], "2a362a"); for k in 0..<5 { q(fx - 126 + CGFloat(k) * 13, gy + 30, 9, 4 + CGFloat(k % 3) * 3, ["5a4a3a", "4a4a50", "6a5a4a"][k % 3]) }
    }
  }
  func pigeon() -> SKNode { let n = SKNode(), c = hex(["5a5a60", "6a6a70", "4a4a50"][Int.random(in: 0...2)])
    let body = SKShapeNode(ellipseOf: CGSize(width: 9, height: 5.5)); body.fillColor = c; body.strokeColor = .clear; body.position = CGPoint(x: 0, y: 3.5); n.addChild(body)
    let head = SKShapeNode(circleOfRadius: 2.2); head.fillColor = c; head.strokeColor = .clear; head.position = CGPoint(x: 4.5, y: 6); n.addChild(head)
    let beak = SKSpriteNode(color: hex("8a7a5a"), size: CGSize(width: 1.8, height: 0.9)); beak.position = CGPoint(x: 7, y: 5.8); n.addChild(beak); return n }
  // The birds go up all at once when you come within reach, and the noise makes anyone near look round.
  func walkBirds() { guard let road = world.childNode(withName: "road") else { return }
    for f in 0..<8 { guard let fl = road.childNode(withName: "birds\(f)"), fl.userData == nil, abs(fl.position.x - walkX) < 80 else { continue }; fl.userData = ["up": 1]
      Sound.shared.flap(); for (i, b) in fl.children.enumerated() { b.removeAllActions(); let dx: CGFloat = (walkX < fl.position.x ? 1 : -1) * (160 + CGFloat(i) * 30)
        b.run(.sequence([.wait(forDuration: Double(i) * 0.05), .group([.moveBy(x: dx, y: 160 + CGFloat(i) * 22, duration: 1.6), .sequence([.wait(forDuration: 1.1), .fadeOut(withDuration: 0.5)])]), .removeFromParent()]))
        if b.childNode(withName: "crow") != nil { crowFly(b) } else { b.run(.repeatForever(.sequence([.scaleY(to: 0.4, duration: 0.06), .scaleY(to: 1, duration: 0.06)]))) } }
      if walkFoe > 0 && !walkFoeDone && abs(walkFoe - fl.position.x) < 420 { msg = "The birds went up · the man ahead is looking this way"; msgT = 3.5; hudT = 1 } } }
  // A helicopter's searchlight sweeps the street on some nights. Caught in it while moving, the raiders learn where you are going home to.
  func walkSearch(_ dt: Double) { guard let g = game, let road = world.childNode(withName: "road") else { return }
    if fx.beamX < -9000 { if g.s.day < 4 || seeded(g.s.day * 7 + 3) > 0.45 { fx.beamX = -99999; return }; fx.beamX = walkX + W * 0.9; fx.beamDir = -1 }
    if fx.beamX < -90000 { return }
    var b = road.childNode(withName: "beam") as? SKShapeNode
    if b == nil { let p = CGMutablePath(); p.move(to: CGPoint(x: -6, y: H)); p.addLine(to: CGPoint(x: 6, y: H)); p.addLine(to: CGPoint(x: 46, y: H * 0.3 - 6)); p.addLine(to: CGPoint(x: -46, y: H * 0.3 - 6)); p.closeSubpath()
      let s = SKShapeNode(path: p); s.name = "beam"; s.fillColor = hex("dce8ff", 0.16); s.strokeColor = .clear; s.blendMode = .add; s.zPosition = 25; road.addChild(s); b = s
      let spot = SKShapeNode(ellipseOf: CGSize(width: 96, height: 14)); spot.fillColor = hex("e8f0ff", 0.3); spot.strokeColor = .clear; spot.position = CGPoint(x: 0, y: H * 0.3 - 4); s.addChild(spot); beamHeli(on: s); Sound.shared.rotor() }
    fx.beamX += fx.beamDir * 70 * CGFloat(dt); if fx.beamX < walkX - W * 0.6 { fx.beamDir = 1 } else if fx.beamX > walkX + W * 0.9 { fx.beamDir = -1 }
    b?.position = CGPoint(x: fx.beamX, y: 0); b?.zRotation = fx.beamDir * 0.06
    let moving = abs(walkX - walkTX) > 2, inBeam = abs(fx.beamX - walkX) < 40
    if inBeam && moving { fx.beamHold += dt } else { fx.beamHold = max(0, fx.beamHold - dt) }
    if inBeam && !moving && msg != "Hold still · let it pass" && s_flagNot(g, "seenByHeli") { msg = "Hold still · let it pass"; msgT = 2; hudT = 1 }
    if fx.beamHold > 0.6 && s_flagNot(g, "seenByHeli") { g.s.flags["seenByHeli"] = g.s.day; g.s.flags["horde"] = 1; msg = "The light found you · they will know where you went home"; msgT = 4; Sound.shared.bad(); hudT = 1 } }
  func s_flagNot(_ g: Game, _ k: String) -> Bool { return g.s.flags[k] != g.s.day }
  // Footprints left in the snow behind you, and paper and litter the wind pushes down the street.
  func walkTracks(_ dt: Double) { guard let g = game, let road = world.childNode(withName: "road") else { return }
    let snowy = g.s.camp != "heat" && (g.s.weather == "snow" || g.outdoorTemp(22) < -4)
    if snowy && abs(walkX - walkTX) > 2 && abs(walkX - fx.lastPrint) > 15 { fx.lastPrint = walkX; fx.printSide.toggle()
      let p = SKShapeNode(ellipseOf: CGSize(width: 7, height: 2.4)); p.fillColor = hex("8a96a4", 0.5); p.strokeColor = .clear; p.position = CGPoint(x: walkX, y: H * 0.3 - (fx.printSide ? 3 : 6)); p.zPosition = 2; road.addChild(p)
      p.run(.sequence([.wait(forDuration: 14), .fadeOut(withDuration: 4), .removeFromParent()])) }
    fx.litterIn -= dt; guard fx.litterIn <= 0 else { return }; fx.litterIn = Double.random(in: 3...8)
    let sheet = SKSpriteNode(color: hex(["d8d0bc", "c8c0aa", "a8a090"][Int.random(in: 0...2)]), size: CGSize(width: 9, height: 7)); let x0 = -road.position.x + W + 20, y0 = H * CGFloat.random(in: 0.06...0.28)
    sheet.position = CGPoint(x: x0, y: y0); sheet.zPosition = 3; road.addChild(sheet); let dur = Double.random(in: 5...9)
    sheet.run(.sequence([.group([.moveBy(x: -(W + 80), y: CGFloat.random(in: -10...30), duration: dur), .repeat(.sequence([.rotate(byAngle: 2.2, duration: 0.5), .scaleY(to: 0.3, duration: 0.25), .scaleY(to: 1, duration: 0.25)]), count: Int(dur))]), .removeFromParent()])) }
  // On a clear night, now and then a star falls.
  func walkStars(_ dt: Double) { guard let g = game, g.s.weather == "clear", g.s.camp != "impact" else { return }; fx.starIn -= dt; guard fx.starIn <= 0 else { return }; fx.starIn = 14 + Double.random(in: 0...30)
    let x0 = W * CGFloat.random(in: 0.15...0.85), y0 = H * CGFloat.random(in: 0.9...0.99), dx: CGFloat = (Bool.random() ? -1 : 1) * CGFloat.random(in: 160...300)
    let p = CGMutablePath(); p.move(to: .zero); p.addLine(to: CGPoint(x: -dx * 0.16, y: 14)); let st = SKShapeNode(path: p); st.strokeColor = hex("ffffff", 0.85); st.lineWidth = 1.3; st.position = CGPoint(x: x0, y: y0); st.zPosition = 1; addChild(st)
    st.run(.sequence([.group([.moveBy(x: dx * 0.7, y: -40, duration: 0.7), .fadeOut(withDuration: 0.7)]), .removeFromParent()])) }
  // Now and then a parachute flare hangs over the street and lights everything for a few seconds.
  func walkFlare(_ dt: Double) { guard extraOn("flares") else { return }; fx.flareIn -= dt; guard fx.flareIn <= 0, let road = world.childNode(withName: "road") else { return }; fx.flareIn = 22 + Double.random(in: 0...20)
    let x = walkX + CGFloat.random(in: -120...260), f = SKNode(); f.position = CGPoint(x: x, y: H * 0.95); f.zPosition = 30; road.addChild(f)
    let core = SKShapeNode(circleOfRadius: 3); core.fillColor = hex("fff0d0"); core.strokeColor = .clear; core.glowWidth = 5; f.addChild(core)
    let gl = SKSpriteNode(texture: glowTex); gl.size = CGSize(width: 360, height: 360); gl.blendMode = .add; gl.color = hex("ffd8a0"); gl.colorBlendFactor = 1; gl.alpha = 0.8; f.addChild(gl)
    let chute = SKShapeNode(path: { let p = CGMutablePath(); p.addArc(center: CGPoint(x: 0, y: 16), radius: 8, startAngle: 0, endAngle: .pi, clockwise: false); return p }()); chute.strokeColor = hex("8a8478", 0.7); chute.lineWidth = 1; f.addChild(chute)
    f.run(.sequence([.group([.moveBy(x: 40, y: -H * 0.4, duration: 9), .sequence([.wait(forDuration: 6.5), .fadeOut(withDuration: 2.5)])]), .removeFromParent()]))
    let lit = SKSpriteNode(color: hex("ffe0b0"), size: CGSize(width: W, height: H)); lit.position = CGPoint(x: W / 2, y: H / 2); lit.zPosition = 860; lit.blendMode = .add; lit.alpha = 0; addChild(lit)
    lit.run(.sequence([.fadeAlpha(to: 0.12, duration: 0.6), .wait(forDuration: 5.5), .fadeOut(withDuration: 2.5), .removeFromParent()])); Sound.shared.flareHiss() }

  // Someone in the road: he turns when you come close. With a weapon in hand he lets you by; without one he takes a swing as you pass.
  // The ones at the drums say something as you pass: a warning, a kindness, a bit of news
  func walkTalk() { guard let road = world.childNode(withName: "road"), let g = game else { return }
    for d in 0..<8 { guard let n = road.childNode(withName: "warm\(d)"), n.userData == nil, abs(n.position.x - walkX) < 110 else { continue }; n.userData = ["said": 1]
      let t = WARM_LINES[(g.s.day * 3 + d) % WARM_LINES.count], b = SKNode(); b.position = CGPoint(x: n.position.x, y: n.position.y + 86); road.addChild(b)
      let l = SKLabelNode(fontNamed: FONTR); l.text = t; l.fontSize = 10.5; l.fontColor = hex("2a2418"); l.verticalAlignmentMode = .center; let w = l.frame.width + 14
      let bg = SKShapeNode(rectOf: CGSize(width: w, height: 18), cornerRadius: 6); bg.fillColor = hex("e8e0c8", 0.92); bg.strokeColor = .clear; b.addChild(bg); b.addChild(l)
      b.alpha = 0; b.run(.sequence([.fadeIn(withDuration: 0.25), .wait(forDuration: 3.6), .fadeOut(withDuration: 0.4), .removeFromParent()])) } }
  func walkOutTick(_ dt: Double) { walkTalk(); guard walkFoe > 0, !walkFoeDone, let g = game, walkOut >= 0 else { return }
    let road = world.childNode(withName: "road"), foe = road?.childNode(withName: "foe"), d = abs(walkX - walkFoe)
    if d < 200 { stride(foe ?? SKNode(), 0, walkX < walkFoe ? -1 : 1) }
    let warn = "Someone in the road ahead · he has seen you"; if d < 170 && d >= 30 && msg != warn { msg = warn; msgT = 3; hudT = 1 }
    guard d < 30 else { return }; walkFoeDone = true
    if g.armPower(walkOut) >= 3 { msg = "He sees what you are carrying and steps back"; msgT = 4 }
    else { let v = g.s.survivors[walkOut]; g.s.survivors[walkOut].health = clamp(v.health - 10 * (1 - g.armor(v)), 0, 100); Sound.shared.thud(); msg = "He swung at you as you pushed past"; msgT = 4 }
    foe?.run(.sequence([.moveBy(x: 90, y: 0, duration: 1.2), .fadeOut(withDuration: 0.5), .removeFromParent()])); hudT = 1 }
}
