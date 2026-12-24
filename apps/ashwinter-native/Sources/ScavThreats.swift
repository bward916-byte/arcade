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
    if preview == "stealth" && id != "military" && id != "kennel" {   // stealth anywhere: someone keeps watch on every floor
      for f in 0..<sc.floors where !sc.npcs.contains(where: { $0.floor == f && $0.hostile && !$0.scene }) { let q = ScavNPC(); q.hostile = true; q.floor = f; q.x = 320 + (sc.width - 420) * r(); q.x0 = max(140, q.x - 150); q.x1 = min(sc.width - 40, q.x + 150); q.dir = r() < 0.5 ? -1 : 1
        if sc.place.danger >= 4 { q.armed = true; q.wpn = "pistol"; q.hp = 3 } else { q.wpn = r() < 0.5 ? "bat" : "knife" }; sc.npcs.append(q) } }
    // A locked storeroom at the riskier places, with more in it: a crowbar breaks it open loudly, a lockpick quietly and slowly.
    if sc.place.danger >= 3, let k = sc.spots.indices.filter({ !sc.spots[$0].hide && !sc.spots[$0].body }).max(by: { sc.spots[$0].x + CGFloat(sc.spots[$0].floor) * 500 < sc.spots[$1].x + CGFloat(sc.spots[$1].floor) * 500 }) {
      let sp = sc.spots[k]; sp.locked = true; if let g = game, g.s.flags["lockbonus_" + id] == nil { g.s.flags["lockbonus_" + id] = 1; for it in sc.place.loot.shuffled().prefix(2) { sp.items.append(it) } } }   // the extra is there the first time only
    if ALARM_PLACES.contains(id) { let cands = sc.spots.indices.filter { !sc.spots[$0].hide && !sc.spots[$0].body }
      if !cands.isEmpty { sc.wired = cands[Int(r() * CGFloat(cands.count)) % cands.count] } }
  }

  // A dog, drawn as a dog: deep chest and tucked belly, a neck that carries the head forward, a long muzzle, a folded ear, four legs with
  // the hock in the hind ones, a tail. The near legs are named as the walk expects and the far pair as arms, so they swing against them.
  func dogNode(_ k: Int) -> SKNode { let n = SKNode(), rig = SKNode(); rig.name = "rig"; n.addChild(rig)
    let coat = hex(["5a4634", "6a5a48", "3a322c", "7a6244"][k % 4]), dark = dim(coat, 0.55), far = dim(coat, 0.2), pale = hex(["8a7458", "a89678", "5a4e44", "b89a6e"][k % 4])
    footShadow(n, 46)
    func leg(_ x: CGFloat, _ y: CGFloat, _ name: String, _ hind: Bool, _ c: UIColor, _ z: CGFloat) { let l = SKNode(); l.name = name; l.position = CGPoint(x: x, y: y); l.zPosition = z; rig.addChild(l)
      if hind { blob(l, [0, -4.4, 0, 2, -1, 6, 4, 0, 2, 3.6, -5, 1.6, -8.5, 1, -1, -12.5, 1, 0.4, -19, 1, -1.8, -19, 1, -3.4, -12.6, 2, -4.6, -7, -4.4, 0, 4], c, dark, 0.4) }
      else { blob(l, [0, -2.6, 0, 2, 0, 5, 2.8, 0, 2, 2.4, -5, 1.5, -9.5, 1, 1.2, -19, 1, -1, -19, 1, -1.4, -9.5, 2, -2.4, -4, -2.6, 0, 4], c, dark, 0.4) }
      oval(l, hind ? 0.4 : 0.9, -19.5, 5, 2.3, c, dark, 0.4) }
    leg(-13.5, 20, "armL", true, far, -1); leg(12.5, 20, "armR", false, far, -1)
    let tail = SKNode(); tail.name = "tail"; tail.position = CGPoint(x: -20, y: 28); tail.zRotation = 1.1; rig.addChild(tail)
    blob(tail, [0, -1.8, 0, 2, -2.4, 8, -0.6, 15, 2, 0.4, 16.5, 1, 14.5, 2, 2, 8, 1.8, 0, 4], coat, dark, 0.4); blob(tail, [0, 0.6, 3, 2, 0.9, 9, 0.6, 14], .clear, pale, 0.7, 0.5)
    blob(rig, [0, -20, 29, 2, -6, 33.5, 12, 32, 2, 18, 31.5, 20.5, 27, 2, 21.5, 20.5, 15, 16.5, 2, 6, 14.6, -4, 18.6, 2, -10, 20.4, -17, 17.6, 2, -23.5, 19, -23, 25, 2, -22.6, 28, -20, 29, 4], coat, dark, 0.5)   // rump, back, withers, chest, the tuck of the belly, haunch
    blob(rig, [0, -18, 29.4, 2, -4, 33.6, 12, 32, 2, 2, 28.5, -14, 26.5, 4], dark, .clear, 0, 0.3)   // the darker saddle along the back
    blob(rig, [0, 6, 16.6, 2, 13, 15.4, 19, 20.5, 2, 12, 18.4, 6, 18.2, 4], pale, .clear, 0, 0.45)   // pale under the chest
    blob(rig, [0, -9, 21, 2, -6, 25, -8, 29], .clear, dark, 0.5, 0.4); blob(rig, [0, 8, 19, 2, 10.5, 24, 9, 29.5], .clear, dark, 0.5, 0.35)   // where haunch and shoulder turn under the coat
    leg(-14.5, 20, "legL", true, coat, 2); leg(13.5, 20, "legR", false, coat, 2)
    blob(rig, [0, 9, 31.6, 2, 15, 35, 20, 38.6, 1, 26, 33, 2, 23.5, 27, 19.6, 22.5, 4], coat, dark, 0.45)   // the neck
    let head = SKNode(); head.name = "head"; head.position = CGPoint(x: 24, y: 35.5); head.zPosition = 3; rig.addChild(head)
    blob(head, [0, -4.5, 3.6, 2, -1, 6.6, 3.4, 4, 2, 5.2, 2.6, 9, 1.4, 2, 13.4, 0.4, 13.6, -1.6, 2, 13.4, -3.2, 9.5, -3.6, 1, 4, -4.6, 2, -1, -6, -4.4, -3.2, 2, -6.4, 0, -4.5, 3.6, 4], coat, dark, 0.45)   // skull, stop, muzzle, jaw
    blob(head, [0, 4.5, -2.6, 2, 9, -2.2, 13, -2.6], .clear, dark, 0.45, 0.8); oval(head, 13, -0.4, 2.6, 2.2, hex("14100c")); blob(head, [0, 5, -3.6, 2, 9, -4.4, 12.6, -3.4, 1, 9, -3.2, 4], pale, .clear, 0, 0.5)
    blob(head, [0, -3.6, 4, 2, -6.5, 2.5, -5.4, -3.2, 2, -2.6, -1, -1, 3.6, 4], dark, hex("14100c"), 0.35)   // the ear, folded over
    oval(head, 3.2, 1.3, 2, 1.7, hex("1a120c")); oval(head, 3.5, 1.6, 0.7, 0.6, hex("e8d8b0"), .clear, 0, 0.9); blob(head, [0, 1.6, 2.7, 2, 3.4, 3.3, 5, 2.4], .clear, dark, 0.4, 0.7)
    let l = SKLabelNode(fontNamed: FONTR); l.name = "tag"; l.fontSize = 10; l.fontColor = INK; l.position = CGPoint(x: 0, y: 52); l.text = ""; n.addChild(l)
    return n }

  // A guard at the post: helmet, vest, and a rifle held across the body.
  func guardNode(_ k: Int) -> SKNode { let n = SKNode()
    buildBody(n, hex(["4a5038", "3e4632", "525640"][k % 3]), hex(SKINS[(k * 5 + 2) % 6]), hex(HAIRS[k % 7]), k + 3, gear: ["helmet", "vest"], hero: "g\(k % 2)")
    let rig = n.childNode(withName: "rig") ?? n
    let gun = SKNode(); gun.name = "gun"; gun.position = CGPoint(x: 6, y: 34); gun.zRotation = 0.35; gun.zPosition = 30; rig.addChild(gun)
    let barrel = SKSpriteNode(color: hex("1c1e22"), size: CGSize(width: 26, height: 2.6)); barrel.anchorPoint = CGPoint(x: 0, y: 0.5); gun.addChild(barrel)
    let stock = SKSpriteNode(color: hex("4a3626"), size: CGSize(width: 10, height: 4.5)); stock.anchorPoint = CGPoint(x: 1, y: 0.5); stock.position = CGPoint(x: 2, y: -0.5); gun.addChild(stock)
    let lamp = SKSpriteNode(color: hex("8a8e94"), size: CGSize(width: 4, height: 3)); lamp.position = CGPoint(x: 20, y: -2.5); gun.addChild(lamp)   // a lamp taped under the barrel, its beam in the air ahead of them
    let beam = SKSpriteNode(texture: softTex); beam.name = "gbeam"; beam.anchorPoint = CGPoint(x: 0, y: 0.5); beam.size = CGSize(width: 190, height: 70); beam.color = hex("fff0c8"); beam.colorBlendFactor = 1; beam.blendMode = .add; beam.alpha = 0.22; beam.position = CGPoint(x: 22, y: -2.5); beam.zRotation = -0.3; gun.addChild(beam)
    beam.run(.repeatForever(.sequence([.rotate(toAngle: -0.45, duration: 1.8), .rotate(toAngle: -0.15, duration: 1.8)])))
    if heroOf(n) != nil { barrel.isHidden = true; stock.isHidden = true; lamp.isHidden = true }   // the captured guard carries his own rifle
    figOf(n)?.armed = "rifle"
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
          if q.aimT >= 1.0 { q.aimT = -0.25; let vest = (g.s.survivors[sc.who].gear ?? []).contains(where: { $0 == "vest" || $0 == "plate" })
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
