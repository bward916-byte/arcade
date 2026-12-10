import SpriteKit

// The places that are dangerous in their own way: the dogs loose at the Dog Pound, the armed guards at the Military Post,
// and the alarms still wired at the police post, the bank, the gun shop and the rest.
let ALARM_PLACES: Set<String> = ["police", "bank", "gunshop", "pawn", "bunker", "powerplant", "jail"]

extension GameScene {
  // Called once a night out is laid out. Dogs replace whoever would have been at the pound; at the post every hostile carries a rifle.
  func setupThreats(_ sc: Scav, _ r: () -> CGFloat) {
    let id = sc.place.id
    if id == "kennel" {
      sc.npcs.removeAll { !$0.scene }
      for k in 0..<(4 + Int(r() * 2)) { let q = ScavNPC(); q.dog = true; q.hostile = true; q.hp = 3; q.floor = 0; q.wpn = ""
        q.x = 300 + (sc.width - 380) * (CGFloat(k) + r() * 0.6) / 5; q.x0 = max(120, q.x - 90); q.x1 = min(sc.width - 40, q.x + 90); q.dir = r() < 0.5 ? -1 : 1; sc.npcs.append(q) } }
    if id == "military" {
      for q in sc.npcs where !q.scene { q.hostile = true }
      for f in 0..<sc.floors where !sc.npcs.contains(where: { $0.floor == f && $0.hostile }) { let q = ScavNPC(); q.hostile = true; q.floor = f; q.x = 300 + (sc.width - 400) * r(); q.x0 = max(120, q.x - 160); q.x1 = min(sc.width - 40, q.x + 160); q.dir = r() < 0.5 ? -1 : 1; sc.npcs.append(q) }
      for q in sc.npcs where q.hostile && !q.scene { q.armed = true; q.wpn = "rifle"; q.hp = 4 } }
    // A locked storeroom at the riskier places, with more in it: a crowbar breaks it open loudly, a lockpick quietly and slowly.
    if sc.place.danger >= 3, let k = sc.spots.indices.filter({ !sc.spots[$0].hide && !sc.spots[$0].body }).max(by: { sc.spots[$0].x + CGFloat(sc.spots[$0].floor) * 500 < sc.spots[$1].x + CGFloat(sc.spots[$1].floor) * 500 }) {
      let sp = sc.spots[k]; sp.locked = true; if let g = game, g.s.flags["lockbonus_" + id] == nil { g.s.flags["lockbonus_" + id] = 1; for it in sc.place.loot.shuffled().prefix(2) { sp.items.append(it) } } }   // the extra is there the first time only
    if ALARM_PLACES.contains(id) { let cands = sc.spots.indices.filter { !sc.spots[$0].hide && !sc.spots[$0].body }
      if !cands.isEmpty { sc.wired = cands[Int(r() * CGFloat(cands.count)) % cands.count] } }
  }

  // A dog: low, long, and fast. Its legs are named the way the walk cycle expects, so `stride` moves them.
  func dogNode(_ k: Int) -> SKNode { let n = SKNode(), rig = SKNode(); rig.name = "rig"; n.addChild(rig)
    let coat = hex(["3a3028", "4a4038", "2a2622", "5a4a36"][k % 4]), dark = hex("16120e")
    func leg(_ x: CGFloat, _ name: String) { let l = SKNode(); l.name = name; l.position = CGPoint(x: x, y: 20); rig.addChild(l)
      let s = SKSpriteNode(color: coat, size: CGSize(width: 4.5, height: 20)); s.anchorPoint = CGPoint(x: 0.5, y: 1); l.addChild(s)
      let paw = SKSpriteNode(color: dark, size: CGSize(width: 6, height: 2.5)); paw.position = CGPoint(x: 1.2, y: -19.5); l.addChild(paw) }
    footShadow(n, 44); leg(-13, "legL"); leg(12, "legR")
    let body = SKShapeNode(ellipseOf: CGSize(width: 40, height: 15)); body.fillColor = coat; body.strokeColor = dark; body.lineWidth = 0.8; body.position = CGPoint(x: 0, y: 24); rig.addChild(body)
    let neck = SKShapeNode(ellipseOf: CGSize(width: 12, height: 15)); neck.fillColor = coat; neck.strokeColor = .clear; neck.position = CGPoint(x: 18, y: 30); neck.zRotation = -0.5; rig.addChild(neck)
    let head = SKShapeNode(ellipseOf: CGSize(width: 15, height: 11)); head.fillColor = coat; head.strokeColor = dark; head.lineWidth = 0.8; head.position = CGPoint(x: 24, y: 36); rig.addChild(head)
    let snout = SKShapeNode(rectOf: CGSize(width: 9, height: 6), cornerRadius: 2.5); snout.fillColor = coat; snout.strokeColor = dark; snout.lineWidth = 0.6; snout.position = CGPoint(x: 31, y: 33.5); rig.addChild(snout)
    let nose = SKShapeNode(circleOfRadius: 1.6); nose.fillColor = dark; nose.strokeColor = .clear; nose.position = CGPoint(x: 35, y: 35); rig.addChild(nose)
    let ear = SKShapeNode(path: { let p = CGMutablePath(); p.move(to: CGPoint(x: 19, y: 39)); p.addLine(to: CGPoint(x: 21, y: 47)); p.addLine(to: CGPoint(x: 25, y: 40)); p.closeSubpath(); return p }()); ear.fillColor = coat; ear.strokeColor = dark; ear.lineWidth = 0.6; rig.addChild(ear)
    let eye = SKShapeNode(circleOfRadius: 1.2); eye.fillColor = hex("e8c060"); eye.strokeColor = .clear; eye.position = CGPoint(x: 26.5, y: 37.5); rig.addChild(eye)
    let tail = SKSpriteNode(color: coat, size: CGSize(width: 3.5, height: 15)); tail.name = "tail"; tail.anchorPoint = CGPoint(x: 0.5, y: 0); tail.position = CGPoint(x: -19, y: 27); tail.zRotation = 1.1; rig.addChild(tail)
    let l = SKLabelNode(fontNamed: FONTR); l.name = "tag"; l.fontSize = 10; l.fontColor = INK; l.position = CGPoint(x: 0, y: 52); l.text = ""; n.addChild(l)
    return n }

  // A guard at the post: helmet, vest, and a rifle held across the body.
  func guardNode(_ k: Int) -> SKNode { let n = SKNode()
    buildBody(n, hex(["4a5038", "3e4632", "525640"][k % 3]), hex(SKINS[(k * 5 + 2) % 6]), hex(HAIRS[k % 7]), k + 3, gear: ["helmet", "vest"])
    let rig = n.childNode(withName: "rig") ?? n
    let gun = SKNode(); gun.name = "gun"; gun.position = CGPoint(x: 6, y: 34); gun.zRotation = 0.35; gun.zPosition = 30; rig.addChild(gun)
    let barrel = SKSpriteNode(color: hex("1c1e22"), size: CGSize(width: 26, height: 2.6)); barrel.anchorPoint = CGPoint(x: 0, y: 0.5); gun.addChild(barrel)
    let stock = SKSpriteNode(color: hex("4a3626"), size: CGSize(width: 10, height: 4.5)); stock.anchorPoint = CGPoint(x: 1, y: 0.5); stock.position = CGPoint(x: 2, y: -0.5); gun.addChild(stock)
    let lamp = SKSpriteNode(color: hex("8a8e94"), size: CGSize(width: 4, height: 3)); lamp.position = CGPoint(x: 20, y: -2.5); gun.addChild(lamp)   // a lamp taped under the barrel, its beam in the air ahead of them
    let beam = SKSpriteNode(texture: softTex); beam.name = "gbeam"; beam.anchorPoint = CGPoint(x: 0, y: 0.5); beam.size = CGSize(width: 190, height: 70); beam.color = hex("fff0c8"); beam.colorBlendFactor = 1; beam.blendMode = .add; beam.alpha = 0.22; beam.position = CGPoint(x: 22, y: -2.5); beam.zRotation = -0.3; gun.addChild(beam)
    beam.run(.repeatForever(.sequence([.rotate(toAngle: -0.45, duration: 1.8), .rotate(toAngle: -0.15, duration: 1.8)])))
    let l = SKLabelNode(fontNamed: FONTR); l.name = "tag"; l.fontSize = 10; l.fontColor = INK; l.position = CGPoint(x: 0, y: 66); l.text = ""; n.addChild(l)
    return n }

  func scavUnlock(_ sc: Scav, _ sp: ScavSpot) -> Bool { guard let g = game else { return false }
    if g.has("lockpick") { sp.locked = false; sc.pickT = 3; say("Picking the lock · slow and quiet"); Sound.shared.click(); sp.node?.childNode(withName: "lock")?.removeFromParent(); return true }
    if g.has("crowbar") { sp.locked = false; sc.pickT = 0.6; scavNoise(sc, sp.x, sp.floor, 420, "glass"); Sound.shared.thud(); say("Prised open with the crowbar · that was loud"); sp.node?.childNode(withName: "lock")?.removeFromParent(); return true }
    say("Locked · a crowbar or a lockpick would open it", 3.4); return false }

  // Each frame, for a dog or an armed guard that has seen you. Returns true when it has dealt with this NPC's turn.
  func threatChase(_ sc: Scav, _ q: ScavNPC, _ same: Bool, _ dx: CGFloat, _ dist: CGFloat, _ moving: Bool, _ d: CGFloat) -> Bool {
    guard let g = game else { return false }
    if q.dog {   // nothing to reason with: it runs you down and bites
      if same && !sc.hidden { q.lost = 0; q.dir = dx > 0 ? 1 : -1
        if dist > 22 { q.x += q.dir * 215 * d } else { q.cool -= d; if q.cool <= 0 { q.cool = 0.75; sc.health = clamp(sc.health - Double(6 + sc.place.danger) * (1 - sc.armor), 0, 100); Sound.shared.thud(); scavBlood(sc, sc.px, sc.pfloor, false); say("Bitten · hit it, or get up a ladder"); hudT = 1 } } }
      else { q.lost += d; if q.lost > 2.2 { q.chase = false; q.alert = 0; hudT = 1 } }
      return true }
    if q.armed {   // he stops, raises the rifle, and fires; up close he swings the butt
      if same && !sc.hidden { q.lost = 0; q.dir = dx > 0 ? 1 : -1
        if dist < 26 { q.aimT = 0; q.cool -= d; if q.cool <= 0 { q.cool = 1.1; sc.health = clamp(sc.health - Double(8 + sc.place.danger * 2) * (1 - sc.armor), 0, 100); Sound.shared.thud(); scavBlood(sc, sc.px, sc.pfloor, false); say("Clubbed with the rifle"); hudT = 1 } }
        else if dist < 430 { q.aimT += d
          if q.aimT >= 1.0 { q.aimT = -0.25; let vest = (g.s.survivors[sc.who].gear ?? []).contains("vest")
            var hit: Double = moving ? 0.38 : 0.6; if sc.sneak { hit -= 0.1 }; if dist > 300 { hit -= 0.12 }
            Sound.shared.shot(); scavNoise(sc, q.x, q.floor, 900, "shot")
            if let b = world.childNode(withName: "bld") { let y = scavY(q.floor) + 44; gunFlash(b, CGPoint(x: q.x + q.dir * 30, y: y), CGPoint(x: sc.px, y: y - 4)) }
            if rnd() < hit { let dmg = Double(16 + sc.place.danger * 2) * (vest ? 0.35 : 1) * (1 - sc.armor * 0.5); sc.health = clamp(sc.health - dmg, 0, 100); scavBlood(sc, sc.px, sc.pfloor, true)
              say(vest ? "Shot · the vest stopped most of it" : "Shot · get out of his sight"); Sound.shared.bad() } else { say("A shot · it missed · move") }
            hudT = 1 } }
        else { q.aimT = 0; q.x += q.dir * 90 * d } }
      else { q.aimT = 0; q.lost += d; if q.lost > 4 { q.chase = false; q.alert = 0; hudT = 1 } }
      return true }
    return false }

  // The wired cupboard: opening it sets off the alarm, unless you were sneaking and got lucky. The whole street hears it.
  func checkAlarm(_ sc: Scav, _ spot: Int) {
    guard spot == sc.wired, !sc.alarmDone else { return }; sc.alarmDone = true
    if sc.sneak && rnd() < 0.4 { say("A wire on the door · you eased it open without a sound", 3.6); return }
    sc.alarmT = 14; let sp = sc.spots[spot]; scavNoise(sc, sp.x, sp.floor, 1400, "scream")
    sc.arrivals = max(sc.arrivals, 2); sc.arriveT = min(sc.arriveT, 18)
    say("An alarm · they will come to see what set it off", 4); Sound.shared.bad()
    sc.lines.append(ReportLine(text: "An alarm went off at the " + sc.place.name, tone: 2)) }

  // While the alarm rings: the bell every half second and a red pulse at the top of the screen.
  func alarmTick(_ sc: Scav, _ d: CGFloat) {
    guard sc.alarmT > 0 else { return }; let before = sc.alarmT; sc.alarmT -= d
    if Int(before * 2) != Int(sc.alarmT * 2) { Sound.shared.alarm() }
    if Int(before * 2) != Int(sc.alarmT * 2) && Int(sc.alarmT * 2) % 2 == 0 {
      let f = SKSpriteNode(color: hex("ff3a2a"), size: CGSize(width: W, height: 26)); f.position = CGPoint(x: W / 2, y: H - 13); f.alpha = 0.35; f.zPosition = 899; addChild(f)
      f.run(.sequence([.fadeOut(withDuration: 0.45), .removeFromParent()])) } }
}
