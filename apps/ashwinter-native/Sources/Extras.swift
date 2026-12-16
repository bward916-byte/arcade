import SpriteKit

// Small things from the web game that make the house and the night feel lived in:
// the survivors say what is on their minds, a stray cat moves in and sleeps by the stove,
// and on a night out the edge of the screen beats red while someone is hunting you or you are badly hurt.
final class FXState { var wxSnd = 1.0; var boltIn = 12.0; var wins: [(CGFloat, Int)] = []; var powerOff = 0.0; var powerNext = 60.0; var talkIn = 9.0; var talkT = -1.0; var talkWho = -1; var catX = 0.5; var catTX = 0.5; var catT = 0.0; var catSt = "sit"; var catFace: CGFloat = 1; var pulseA: CGFloat = 0; var pulsePh: CGFloat = 0; var flareIn = 8.0; var beamX: CGFloat = -9999; var beamDir: CGFloat = -1; var beamHold = 0.0; var starIn = 6.0; var breathT = 0.0; var ambIn = 6.0; var lastPrint: CGFloat = -999; var printSide = false; var litterIn = 2.0; var idle: [Int: Double] = [:]; var outBreathT = 0.0; var ease: [Int: Double] = [:]; var phase: [Int: Double] = [:]; var tapT = 0.0; var tapP = CGPoint.zero; var run: [Int: Bool] = [:]; var walkRun = false; var nudge: [Int: CGFloat] = [:]; var scam = CGPoint(x: CGFloat.nan, y: 0) }

let TALK: [String: [String]] = [
  "hungry": ["My stomach thinks my throat is cut.", "Is there anything left in a tin?", "I keep dreaming about bread."],
  "tired": ["I could sleep standing up.", "Just ten minutes. That is all I ask.", "My eyes are full of sand."],
  "hurt": ["It only hurts when I breathe.", "Does this look infected to you?", "I have had worse. I think."],
  "sad": ["What are we even holding out for?", "I cannot remember their voices.", "Leave me be for a while."],
  "thirsty": ["My mouth tastes of dust.", "Is there a drop of water anywhere in this house?", "I would trade my boots for a glass of water."],
  "fever": ["I am so cold. Why am I so cold?", "Everything is too loud.", "Do not come close. You will catch it."],
  "bearing": ["We know where it is now. We only have to get there.", "The relay. Say it again. The relay.", "I keep looking at the map as if it might move."],
  "dog": ["The dog sleeps by the stove like it owns the place.", "Who taught that dog to open doors?", "Good dog. Yes. Good dog.", "It brought in another rat. I said thank you. I meant it.", "It growls at the door before anyone knocks. I sleep better for it."],
  "back": ["I am back. Do not ask me where I went.", "There was nowhere else. There is nowhere else.", "Thank you for leaving the door unlocked."],
  "dose": ["My gums are bleeding. That is the ash, is it not?", "I keep being sick, and it is not the food.", "Is my hair coming out, or am I imagining it?"],
  "cold": ["I cannot feel my hands.", "We need that stove lit.", "You can see your breath in here."],
  "stairs": ["Somebody should see to those stairs.", "There is a good bed up there, if we could reach it."],
  "storm": ["Listen to that wind.", "Nobody will come out in this. I hope."],
  "grief": ["I keep setting out one too many cups.", "I can still hear them on the stairs.", "We should say something. Over the grave. Properly.", "They would have known what to do."],
  "held": ["They will think twice before they come back.", "My hands have not stopped shaking.", "The boards held. The boards held."],
  "robbed": ["They took the lot.", "We should have boarded the window too.", "Next time I sleep by the door."],
  "hot": ["Keep the shutters closed. Keep the heat out.", "Is there any water left?", "Even the walls are warm."],
  "fine_storm": ["Everything with a chip in it is dead. My watch still goes, though.", "The sky was green again last night.", "Remember when lights just came on?"],
  "fine_heat": ["Do not touch the window glass. Trust me.", "I dreamt of rain. Just rain.", "Wait for dark. Everything waits for dark now."],
  "fine_outbreak": ["Wash your hands. Then wash them again.", "Nobody coughs. Promise me nobody coughs.", "I keep counting who looks pale."],
  "fine_impact": ["The floor moved again in the night. Or I did.", "Every crack in that wall has a name now.", "Where did the sun go? It is up there somewhere."],
  "fine_ash": ["It keeps coming down. Grey on grey.", "I shook a whole bucket of ash off my coat.", "Was the snow always this dark?"],
  "feared": ["They give this house a wide berth now.", "Word gets round. Good.", "Let them count the marks by the door."],
  "found": ["That was worth going out for.", "Things are looking up. A little.", "We will make good use of that.", "Did you see what came home? We needed that."],
  "fine": ["Quiet today.", "We are still here. That is something.", "I found myself humming. Imagine.", "When this is over I am going to sit in the sun.", "The cat seems to like you.", "Did you hear the birds this morning?", "Somebody should write all this down. For after.", "I dreamt about a supermarket. Just walking up and down it.", "Do you think the birds know?"]
]

extension GameScene {
  // Sounds from far off, now and then: a shot across the river, a dog, the wind. At home only after dark.
  // Lightning on a wet night or in a storm away from the ash: the sky goes white for a breath, twice, and the thunder comes after,
  // later the further off it was. Inside a place it shows only at the windows' edges.
  func lightningTick(_ dt: Double) { guard extraOn("lightning") else { return }; guard let g = game, !shotMode, mode == .home || mode == .walk || mode == .scav || mode == .plan else { return }
    guard g.s.weather == "rain" || (g.s.weather == "storm" && g.s.camp != "ash") else { return }
    fx.boltIn -= dt; guard fx.boltIn <= 0 else { return }; fx.boltIn = Double.random(in: 14...34)
    let fl = SKSpriteNode(color: hex("dce6ff"), size: CGSize(width: W * 3, height: H * 3)); fl.position = CGPoint(x: W / 2, y: H / 2); fl.zPosition = 45; fl.blendMode = .add; fl.alpha = 0; addChild(fl)
    let peak: CGFloat = mode == .scav ? 0.12 : 0.32
    fl.run(.sequence([.fadeAlpha(to: peak, duration: 0.04), .fadeAlpha(to: 0.02, duration: 0.08), .fadeAlpha(to: peak * 0.8, duration: 0.05), .fadeOut(withDuration: 0.35), .removeFromParent()]))
    let far = Double.random(in: 0.6...3.2); DispatchQueue.main.asyncAfter(deadline: .now() + far) { Sound.shared.thunder(far) } }
  // The weather heard: rain hissing on the roof and the glass, a storm's wind moaning round the walls, softer indoors than out
  func weatherSound(_ dt: Double) { guard let g = game, !shotMode, Sound.shared.on, [.home, .walk, .scav, .plan, .raid].contains(mode) else { return }
    fx.wxSnd -= dt; guard fx.wxSnd <= 0 else { return }; let inside = mode != .walk
    switch g.s.weather {
    case "rain": fx.wxSnd = 1.6; Sound.shared.rain(inside ? 0.6 : 1)
    case "storm": fx.wxSnd = 2.4; Sound.shared.wind(inside ? 0.6 : 1)
    case "snow": fx.wxSnd = 5; if rnd() < 0.4 { Sound.shared.wind(inside ? 0.3 : 0.5) }
    default: fx.wxSnd = 4 } }
  func ambientTick(_ dt: Double) { lightningTick(dt); weatherSound(dt); guard let g = game, !shotMode else { return }
    let out = mode == .scav || mode == .walk, night = g.s.hour >= 19.5 || g.s.hour < 6
    guard out || (mode == .home && night) || mode == .plan else { return }
    fx.ambIn -= dt; guard fx.ambIn <= 0 else { return }; fx.ambIn = Double.random(in: 7...19)
    let r = rnd(); if r < 0.3 && g.s.camp != "storm" { Sound.shared.farShot(); if rnd() < 0.5 { DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) { Sound.shared.farShot() } } }
    else if r < 0.55 { Sound.shared.bark() } else if g.s.camp == "outbreak" && r < 0.75 { Sound.shared.siren() } else if g.s.camp == "heat" { Sound.shared.cicadas() } else if g.s.camp == "impact" && r < 0.7 { Sound.shared.thunder(2.2) } else if g.s.camp != "heat" { Sound.shared.gust() } }   // in the Outbreak, an ambulance somewhere across the town
  func homeExtras(_ dt: Double) { guard let g = game else { return }; firesideTick(g); homeTalk(g, dt); homeCat(g, dt); homeBodies(g, dt); if g.s.hour >= 19.5 || g.s.hour < 5.5 { walkStars(dt) } }   // falling stars over the house too

  // How each person is, shown on them: breath in a cold house, shivering with no fire, z's when resting,
  // a bandage round the head when badly hurt, sweat on the sick.
  func homeBodies(_ g: Game, _ dt: Double) {
    let cold = g.s.camp != "heat" && g.indoorTemp(g.s.hour) < 6, freezing = cold && g.indoorTemp(g.s.hour) < 1
    fx.breathT -= dt; let puff = fx.breathT <= 0; if puff { fx.breathT = 1.4 }
    for i in g.alive { guard let n = figs.childNode(withName: "f\(i)") else { continue }; let v = g.s.survivors[i]
      let still = abs(v.x - v.tx) <= 0.004 && v.floor == v.tfloor && v.busy <= 0
      fx.idle[i] = still ? (fx.idle[i] ?? 0) + dt : 0
      if still, let t = fx.idle[i], t > 2.5 {   // standing about: weight shifts, a look over the shoulder, arms folded against the cold
        let rig = n.childNode(withName: "rig") ?? n; rig.zRotation = CGFloat(sin(clock * 0.9 + Double(i) * 2)) * 0.025
        if Int(t / 7) % 2 == 1 && sin(Double(i) * 3.1 + floor(t / 7)) > 0.3 { rig.xScale = -abs(rig.xScale) } else if Int(t / 7) % 2 == 1 { rig.xScale = abs(rig.xScale) }
        if cold || v.morale < 40 { limb(n, "armR")?.zRotation = 0.9; limb(n, "foreR")?.zRotation = 1.8; limb(n, "armL")?.zRotation = 0.8; limb(n, "foreL")?.zRotation = 1.9 }
        if v.morale < 30 { rig.zRotation = 0.08 } }   // shoulders down
      let face: CGFloat = (n.childNode(withName: "rig")?.xScale ?? 1) < 0 ? -1 : 1
      if freezing && v.busy <= 0 { n.position.x += CGFloat(sin(clock * 47 + Double(i))) * 0.7 }
      if cold && puff && !(v.busy > 0 && v.doing == "Resting") { let b = SKSpriteNode(texture: softTex); b.size = CGSize(width: 6, height: 5); b.color = hex("e8eef4"); b.colorBlendFactor = 1; b.alpha = 0.5; b.position = CGPoint(x: n.position.x + face * 7, y: n.position.y + 58); b.zPosition = 50; figs.addChild(b)
        b.run(.sequence([.group([.moveBy(x: face * 10, y: 7, duration: 1.1), .scale(to: 2.8, duration: 1.1), .fadeOut(withDuration: 1.1)]), .removeFromParent()])) }
      if v.busy > 0 && v.doing == "Resting" && puff { let z = SKLabelNode(fontNamed: FONTB); z.text = "z"; z.fontSize = 10; z.fontColor = hex("c8d0dc", 0.8); z.position = CGPoint(x: n.position.x + 8, y: n.position.y + 62); z.zPosition = 50; figs.addChild(z)
        z.run(.sequence([.group([.moveBy(x: 8, y: 16, duration: 1.6), .scale(to: 1.6, duration: 1.6), .fadeOut(withDuration: 1.6)]), .removeFromParent()])) }
      let band = n.childNode(withName: "band"); if v.health < 45 && band == nil { let bd = SKSpriteNode(color: hex("e8e2d4"), size: CGSize(width: 13, height: 3)); bd.name = "band"; bd.position = CGPoint(x: 0, y: 62); bd.zPosition = 40; n.addChild(bd)
        let st = SKSpriteNode(color: hex("a83028"), size: CGSize(width: 3, height: 2.4)); st.position = CGPoint(x: 3, y: 0); bd.addChild(st) } else if v.health >= 45 { band?.removeFromParent() }
      if v.sick && puff && rnd() < 0.5 { let d = SKShapeNode(circleOfRadius: 1.1); d.fillColor = hex("bcd8f0", 0.8); d.strokeColor = .clear; d.position = CGPoint(x: n.position.x - face * 3, y: n.position.y + 62); d.zPosition = 50; figs.addChild(d)
        d.run(.sequence([.group([.moveBy(x: 0, y: -12, duration: 0.8), .fadeOut(withDuration: 0.8)]), .removeFromParent()])) } } }

  // Every half minute or so someone says something, picked from how they are.
  // What someone in the house would say now, by how they are and what has happened.
  func talkLine(_ i: Int) -> String { guard let g = game, g.s.survivors.indices.contains(i) else { return "" }; let v = g.s.survivors[i]
    let cold = g.s.camp != "heat" && g.s.fire <= 0 && g.outdoorTemp(g.s.hour) < 2
    let k = v.sick ? "fever" : v.rad >= 40 ? "dose" : (v.health < 50 ? "hurt" : ((g.s.inv["water"] ?? 0) == 0 && rnd() < 0.5 ? "thirsty" : (v.hunger < 35 ? "hungry" : (v.fatigue < 30 ? "tired" : (v.morale < 35 ? "sad" : (g.s.camp == "heat" && rnd() < 0.4 ? "hot" : (cold && rnd() < 0.6 ? "cold" : (g.s.weather == "storm" && rnd() < 0.4 ? "storm" : (g.s.flags["stairsOut"] == 1 && rnd() < 0.3 ? "stairs" : "fine")))))))))
    var kk = k; if let c = g.s.flags["came_\(i)"], c >= g.s.day - 2, rnd() < 0.6 { kk = "back" } else if k == "fine" && g.s.signal >= SIGNAL_MAX && rnd() < 0.5 { kk = "bearing" } else if k == "fine" && g.s.flags["dog"] == 1 && rnd() < 0.3 { kk = "dog" }
    if kk == "fine" || kk == "sad" { let lost = g.s.survivors.contains { !$0.alive }; if lost && (g.s.flags["lastDeath"] ?? -9) >= g.s.day - 2 && rnd() < 0.6 { kk = "grief" } else if let rr = g.s.flags["raidDay"], rr >= g.s.day - 1, rnd() < 0.6 { kk = (g.s.flags["raidHeld"] ?? 0) == 1 ? "held" : "robbed" } }   // what happened lately is on their minds
    if kk == "fine" && g.s.flags["feared"] == 1 && rnd() < 0.2 { kk = "feared" }   // the house has a name on the streets now
    if kk == "fine", let nd = g.s.flags["needDay"], nd >= g.s.day - 1, rnd() < 0.5 { kk = "found" }   // what was found for the house is still the talk of it
    if kk == "fine" && rnd() < 0.35 && TALK["fine_" + g.s.camp] != nil { kk = "fine_" + g.s.camp }   // and what this end of the world is like
    var line = TALK[kk]?.randomElement() ?? ""; if line.contains("cat") && g.s.day < 2 { line = TALK["fine"]![0] }
    return line }

  func homeTalk(_ g: Game, _ dt: Double) {
    if fx.talkT >= 0 { fx.talkT += dt
      guard let b = figs.childNode(withName: "talk") else { fx.talkT = -1; return }
      if let n = figs.childNode(withName: "f\(fx.talkWho)") { b.position = CGPoint(x: n.position.x, y: n.position.y + 92) }
      if fx.talkT > 4.2 || !g.s.survivors.indices.contains(fx.talkWho) || !g.s.survivors[fx.talkWho].alive { b.removeFromParent(); fx.talkT = -1 }
      return }
    fx.talkIn -= dt; guard fx.talkIn <= 0 else { return }; fx.talkIn = 16 + Double.random(in: 0...14)
    let live = g.alive.filter { g.s.survivors[$0].busy <= 0 }; guard let i = live.randomElement() else { return }; let v = g.s.survivors[i]
    let line = talkLine(i)
    let b = SKNode(); b.name = "talk"; b.zPosition = 60; figs.addChild(b)
    let l = SKLabelNode(fontNamed: FONTR); l.text = line; l.fontSize = 11; l.fontColor = hex("e8e2d0"); l.verticalAlignmentMode = .center
    let w = l.frame.width + 18, bg = SKShapeNode(rectOf: CGSize(width: w, height: 22), cornerRadius: 8); bg.fillColor = hex("18191c", 0.92); bg.strokeColor = .clear
    let tail = SKShapeNode(path: { let p = CGMutablePath(); p.move(to: CGPoint(x: -5, y: -10)); p.addLine(to: CGPoint(x: 0, y: -17)); p.addLine(to: CGPoint(x: 5, y: -10)); p.closeSubpath(); return p }()); tail.fillColor = hex("18191c", 0.92); tail.strokeColor = .clear
    b.addChild(bg); b.addChild(tail); b.addChild(l); b.alpha = 0; b.run(.sequence([.fadeIn(withDuration: 0.25), .wait(forDuration: 3.4), .fadeOut(withDuration: 0.5)]))
    if let n = figs.childNode(withName: "f\(i)") { b.position = CGPoint(x: n.position.x, y: n.position.y + 92) }
    fx.talkWho = i; fx.talkT = 0 }

  // From the second day a stray cat lives on the ground floor. With the stove lit it sleeps beside it.
  func homeCat(_ g: Game, _ dt: Double) {
    guard g.s.day >= 2 else { return }
    let stoveX = SPOTS.first(where: { $0.id == "stove" })?.x ?? 0.66, warm = g.s.fire > 0 && g.s.built.contains("stove"), homeX = warm ? stoveX - 0.06 : 0.4
    var c = figs.childNode(withName: "cat"); if c == nil { let n = catNode(); n.name = "cat"; n.zPosition = 4; figs.addChild(n); c = n }
    fx.catT -= dt
    if fx.catT <= 0 { if fx.catSt == "walk" { fx.catSt = abs(fx.catX - homeX) < 0.03 && warm ? "sleep" : "sit"; fx.catT = 6 + Double.random(in: 0...12) }
      else { fx.catSt = "walk"; fx.catTX = rnd() < 0.6 ? homeX + (rnd() - 0.5) * 0.04 : 0.3 + rnd() * 0.45; fx.catT = 30 } }
    if fx.catSt == "walk" { let d = fx.catTX - fx.catX; fx.catFace = d >= 0 ? 1 : -1; fx.catX += Double(fx.catFace) * min(abs(d), 0.035 * dt); if abs(d) < 0.003 { fx.catT = 0 } }
    guard let n = c else { return }; n.position = CGPoint(x: hx + hw * CGFloat(fx.catX), y: fy(1) + 5); n.xScale = fx.catFace
    n.childNode(withName: "up")?.isHidden = fx.catSt == "sleep"; n.childNode(withName: "curl")?.isHidden = fx.catSt != "sleep"
    let step = fx.catSt == "walk" ? CGFloat(sin(clock * 11)) * 0.5 : 0; n.childNode(withName: "up")?.childNode(withName: "legF")?.zRotation = step; n.childNode(withName: "up")?.childNode(withName: "legB")?.zRotation = -step }

  func catNode() -> SKNode { let n = SKNode(), up = SKNode(), curl = SKNode(); up.name = "up"; curl.name = "curl"; n.addChild(up); n.addChild(curl)
    let c = hex("2a2622"), c2 = hex("3a342e")
    func sh(_ s: SKShapeNode, _ p: CGPoint, _ to: SKNode, _ col: UIColor = hex("2a2622")) { s.fillColor = col; s.strokeColor = .clear; s.position = p; to.addChild(s) }
    for (nm, x) in [("legB", CGFloat(-6)), ("legF", CGFloat(6))] { let l = SKNode(); l.name = nm; l.position = CGPoint(x: x, y: 8); up.addChild(l); let s = SKSpriteNode(color: c, size: CGSize(width: 2.6, height: 8)); s.anchorPoint = CGPoint(x: 0.5, y: 1); l.addChild(s) }
    sh(SKShapeNode(ellipseOf: CGSize(width: 20, height: 9)), CGPoint(x: 0, y: 10), up)
    sh(SKShapeNode(circleOfRadius: 4.6), CGPoint(x: 10, y: 15), up, c2)
    for ex in [CGFloat(8), 12] { sh(SKShapeNode(path: { let p = CGMutablePath(); p.move(to: CGPoint(x: ex - 2, y: 18)); p.addLine(to: CGPoint(x: ex, y: 22.5)); p.addLine(to: CGPoint(x: ex + 2, y: 18)); p.closeSubpath(); return p }()), .zero, up, c2) }
    sh(SKShapeNode(circleOfRadius: 0.9), CGPoint(x: 12, y: 15.5), up, hex("c8b040"))
    let tail = SKSpriteNode(color: c, size: CGSize(width: 2.2, height: 12)); tail.anchorPoint = CGPoint(x: 0.5, y: 0); tail.position = CGPoint(x: -9, y: 11); tail.zRotation = 0.5; up.addChild(tail)
    tail.run(.repeatForever(.sequence([.rotate(toAngle: 0.8, duration: 1.1), .rotate(toAngle: 0.35, duration: 1.3)])))
    sh(SKShapeNode(ellipseOf: CGSize(width: 20, height: 10)), CGPoint(x: 0, y: 5), curl); sh(SKShapeNode(circleOfRadius: 4), CGPoint(x: 7, y: 6), curl, c2)
    curl.run(.repeatForever(.sequence([.scaleY(to: 1.05, duration: 1.6), .scaleY(to: 1, duration: 1.6)])))
    return n }

  // Out in the cold, your own breath shows: on the walk and inside the dead buildings.
  func outBreath(_ dt: Double, _ parent: SKNode?, _ at: CGPoint, _ face: CGFloat, _ hard: Bool) { guard let g = game, let parent = parent, g.s.camp != "heat", g.outdoorTemp(23) < 5 else { return }
    fx.outBreathT -= dt; guard fx.outBreathT <= 0 else { return }; fx.outBreathT = hard ? 0.7 : 1.3
    let b = SKShapeNode(circleOfRadius: 2.2); b.fillColor = hex("e8eef4", 0.45); b.strokeColor = .clear; b.position = CGPoint(x: at.x + face * 7, y: at.y + 58); b.zPosition = 50; parent.addChild(b)
    b.run(.sequence([.group([.moveBy(x: face * 12, y: 6, duration: 1.0), .scale(to: 3, duration: 1.0), .fadeOut(withDuration: 1.0)]), .removeFromParent()])) }
  // A night out: the screen's edge beats red while anyone is coming for you, slower and fainter when you are only badly hurt.
  func scavPulse(_ sc: Scav, _ dt: Double) {
    let hunted = sc.npcs.contains(where: { $0.alive && !$0.gone && $0.chase && $0.hostile }), hurt = sc.health < 30
    let target: CGFloat = !extraOn("pulse") ? 0 : (hunted ? 1 : (hurt ? 0.55 : 0)); fx.pulseA += (target - fx.pulseA) * CGFloat(min(1, dt * 2))
    var v = childNode(withName: "pulse") as? SKSpriteNode
    if fx.pulseA < 0.03 { v?.isHidden = true; return }
    if v == nil { let s = SKSpriteNode(texture: vignetteTex()); s.name = "pulse"; s.size = CGSize(width: W, height: H); s.position = CGPoint(x: W / 2, y: H / 2); s.zPosition = 47; s.color = hex("96140f"); s.colorBlendFactor = 1; addChild(s); v = s }
    let rate: CGFloat = hunted ? 2.3 : 1.4, before = fx.pulsePh; fx.pulsePh = (fx.pulsePh + CGFloat(dt) * rate).truncatingRemainder(dividingBy: 1); if fx.pulsePh < before { Sound.shared.beat(Double(fx.pulseA)) }
    let beat = pow(1 - fx.pulsePh, 3) + 0.5 * pow(max(0, 1 - abs(fx.pulsePh - 0.28) * 9), 2)
    v?.isHidden = false; v?.alpha = fx.pulseA * (0.25 + 0.4 * beat) }   // under the buttons, and lighter, so SNEAK, HIT and THROW can still be read

  func vignetteTex() -> SKTexture { if let t = VIGNETTE { return t }; let sz = CGSize(width: 256, height: 128)
    let fmt = UIGraphicsImageRendererFormat(); fmt.opaque = false; fmt.scale = 1   // clear in the middle, not black
    let img = UIGraphicsImageRenderer(size: sz, format: fmt).image { ctx in let cs = CGColorSpaceCreateDeviceRGB()
      let gr = CGGradient(colorsSpace: cs, colors: [UIColor(white: 1, alpha: 0).cgColor, UIColor(white: 1, alpha: 0).cgColor, UIColor(white: 1, alpha: 1).cgColor] as CFArray, locations: [0, 0.55, 1])!
      ctx.cgContext.scaleBy(x: 1, y: 0.5); ctx.cgContext.drawRadialGradient(gr, startCenter: CGPoint(x: 128, y: 128), startRadius: 0, endCenter: CGPoint(x: 128, y: 128), endRadius: 150, options: .drawsAfterEndLocation) }
    let t = SKTexture(image: img); VIGNETTE = t; return t }
}
var VIGNETTE: SKTexture? = nil   // made once, used by the pulse, the edge and frosted glass
