import SpriteKit
import UIKit

// The locked room. Some nights there is one, and someone in it: a woman being questioned, two men planning a raid on your house,
// or a man alone with a bad leg. You hear them through the wall, you can look through the door, and then it is your choice.
final class Sit { var kind = ""; var floor = 0; var door: CGFloat = 0; var x: CGFloat = 0; var open = false; var done = false; var peeked = false; var heardAll = false; var told = false
  var captors: [ScavNPC] = []; var who: ScavNPC?; var peekT = 0.0; var murmur: CGFloat = 0 }
let SIT_LINES: [String: [String]] = [
  "hostage": ["\"Where is it. Where did you bury it.\"", "\"I told you. There is nothing. Please.\"", "\"Then you are no use to us, are you.\"", "\"Give her till the lamp burns down.\""],
  "plotters": ["\"The house on the row. Three of them, maybe four.\"", "\"They have got a stove going. Means food.\"", "\"Tonight, then. After the patrol goes by.\"", "\"Bring the bar for the door.\""],
  "wounded": ["\"Is someone there?\"", "\"I can hear you breathing. Please.\"", "\"My leg. I cannot stand on it.\"", "\"I have things. I will tell you where. Only help me.\""]]

extension GameScene {
  func makeSit(_ sc: Scav, _ p: Place, _ g: Game, force: String = "") {
    if force == "" && g.s.flags["sit_" + p.id] == g.s.day { return }
    var k = g.s.day * 131; for u in p.id.unicodeScalars { k = (k * 37 + Int(u.value)) % 99991 }
    if force == "" && seeded(k) > (p.danger >= 2 ? 0.5 : 0.3) { return }
    let r2 = seeded(k + 1); var kind = p.danger <= 1 ? "wounded" : (r2 < 0.42 ? "hostage" : (r2 < 0.6 ? "plotters" : "wounded"))
    if g.s.camp == "storm" && g.s.day < 4 { kind = "wounded" }
    if force != "" { kind = force }
    if kind == "wounded" && force == "" { if let last = g.s.flags["sitW"], g.s.day - last < 6 { return }; g.s.flags["sitW"] = g.s.day }   // the same hurt man is not behind every door
    let st = Sit(); st.kind = kind; st.floor = sc.floors - 1; st.door = sc.width; st.x = sc.width + 150; sc.width += 290
    func add(_ x: CGFloat, _ dir: CGFloat, _ hostile: Bool) -> ScavNPC { let q = ScavNPC(); q.hostile = hostile; q.scene = true; q.floor = st.floor; q.x = x; q.x0 = x; q.x1 = x; q.dir = dir; q.hp = p.danger >= 4 ? 3 : 2; q.met = true; q.mind = 1; sc.npcs.append(q); return q }
    if kind == "hostage" { st.captors = [add(st.x - 46, 1, true), add(st.x + 58, -1, true)]; st.captors[0].wpn = "bat"; st.who = add(st.x + 6, -1, false) }
    else if kind == "plotters" { st.captors = [add(st.x - 26, 1, true), add(st.x + 26, -1, true)]; st.captors[1].wpn = "knife" }
    else { st.who = add(st.x, -1, false) }
    sc.sit = st }
  // the door and the dark behind it, drawn into the building
  func drawSitRoom(_ sc: Scav) { guard let st = sc.sit else { return }; let y = scavY(st.floor)
    let cover = q(st.door + 4, y, sc.width - st.door - 4, FH, "050506", 0.95); cover.name = "sitcover"
    q(st.door - 5, y, 9, FH, "1c1512")
    let leaf = SKNode(); leaf.name = "sitdoor"; pen.addChild(leaf); let host: SKNode = pen; pen = leaf
    q(st.door - 4, y + 5, 7, 68, "5a3f2a"); q(st.door - 4, y + 5, 2, 68, "3a2a1c"); dot(st.door - 6, y + 38, 1.6, "c8a860"); q(st.door - 9, y + 30, 4, 6, "8a8478")
    pen = host; text("locked", st.door - 4, y + 82, 9.5, hex("9a9488"), font: FONTR, to: leaf) }
  func sitTick(_ sc: Scav, _ d: CGFloat) { guard let st = sc.sit, let g = game, !st.done else { return }
    if !st.open { st.murmur += d; if st.murmur > 1.7 { st.murmur = 0; scavRing(st.x, st.floor, 170, "96beff") }; return }   // talk coming through the wall
    let dead = st.captors.allSatisfy({ !$0.alive }), nm = g.s.survivors[sc.who].name
    if st.kind == "hostage" && dead { sitDone(sc, st, g); if let w = st.who { w.scene = false; w.flee = true }
      if sc.pack.count < sc.cap { sc.pack.append("meds") }; if sc.pack.count < sc.cap { sc.pack.append("canned") }
      for i in g.alive { g.s.survivors[i].morale = clamp(g.s.survivors[i].morale + 8, 0, 100) }; Sound.shared.found()
      sc.lines.append(ReportLine(text: nm + " set someone free at the " + sc.place.name, tone: 1))
      sc.card = ["SET FREE", "\"I thought nobody was coming. Nobody comes any more.\" She presses what they took from her into your hands, and is gone down the stairs before you can answer."] }
    else if st.kind == "plotters" && dead { sitDone(sc, st, g); g.s.flags["warned"] = nil; g.s.flags["noRaid"] = g.s.day
      sc.lines.append(ReportLine(text: "Two men at the " + sc.place.name + " meant to come for the house tonight. They will not", tone: 1))
      sc.card = ["NOBODY IS COMING", "Whatever they had planned for the house tonight went no further than this room."] }
    else if st.kind == "wounded", let w = st.who, sc.pfloor == st.floor, abs(sc.px - w.x) < 46 {
      if sc.pack.contains("bandage") { sitGive(true) } else if !st.told { st.told = true; say("\"A bandage. Have you a bandage?\"") } } }
  func sitDone(_ sc: Scav, _ st: Sit, _ g: Game) { st.done = true; g.s.flags["sit_" + sc.place.id] = g.s.day; g.s.flags["saved"] = (g.s.flags["saved"] ?? 0) + (st.kind == "plotters" ? 0 : 1); hudT = 1 }
  func sitKick() { guard let sc = scav, let st = sc.sit else { return }
    sc.peek = false; st.open = true; sc.sneak = false; scavNoise(sc, st.door, st.floor, 800, "scream"); Sound.shared.thud(); Sound.shared.knock()
    for q in st.captors where q.alive { q.scene = false; q.chase = true; q.alert = 1; q.cool = 0.6; q.lost = 0 }
    if st.kind != "wounded" { say("The door goes in. They are on their feet") }; hudT = 1 }
  func sitGive(_ inside: Bool) { guard let sc = scav, let st = sc.sit, let g = game, !st.done else { return }
    var it = ""; if sc.pack.contains("bandage") { it = "bandage" } else if !inside && sc.pack.contains("meds") { it = "meds" }
    if it == "" { return }; if let ix = sc.pack.firstIndex(of: it) { sc.pack.remove(at: ix) }
    sc.peek = false; sitDone(sc, st, g); sc.pack.append("parts"); if sc.pack.count < sc.cap { sc.pack.append("parts") }
    for i in g.alive { g.s.survivors[i].morale = clamp(g.s.survivors[i].morale + 6, 0, 100) }; Sound.shared.found()
    sc.lines.append(ReportLine(text: g.s.survivors[sc.who].name + " gave a bandage to a hurt man at the " + sc.place.name, tone: 1))
    sc.card = ["A BANDAGE", inside ? "He lets you tie it, then presses a twist of cloth into your hand, heavy. \"Take it. I will not be needing to run anywhere.\"" : "You push it through the gap. After a while something is pushed back: a twist of cloth, heavy. \"It is all I have. Go on.\""] }
  // what is carried home from a room you looked into and left
  func sitLeave(_ sc: Scav, _ g: Game) { guard let st = sc.sit, !st.done else { return }; let nm = g.s.survivors[sc.who].name
    if st.kind == "plotters" { g.s.flags["warned"] = 1; if st.peeked { sc.lines.append(ReportLine(text: nm + " heard it through a door: they mean to come for the house tonight", tone: 3)) } }
    else if st.kind == "hostage" && st.peeked { g.s.survivors[sc.who].morale = clamp(g.s.survivors[sc.who].morale - 6, 0, 100)
      sc.lines.append(ReportLine(text: nm + " saw what was in that room and walked away from it. It was the sensible thing", tone: 2)) } }

  // ----- the room, seen through a gap in the door: lit by their lamp, ringed by the dark of where you are standing
  func drawPeek(_ sc: Scav) { guard let st = sc.sit else { return }
    taps.append((CGRect(x: 0, y: 0, width: W, height: H), { }))
    box(0, 0, W, H, fill: hex("060504"))
    let cx = W / 2, cy = H * 0.58, rx = min(W * 0.34, H * 0.62), ry = H * 0.3
    let crop = SKCropNode(), mask = SKShapeNode(ellipseOf: CGSize(width: rx * 2, height: ry * 2)); mask.fillColor = .white; mask.strokeColor = .clear; crop.maskNode = mask; crop.position = CGPoint(x: cx, y: cy); ui.addChild(crop)
    let hold = SKNode(); crop.addChild(hold); pen = hold; let fy = -ry * 0.66
    // a real room: papered wall gone brown, a skirting board, floorboards, a window with the night in it, their things against the wall
    wall(-rx, fy, rx * 2, ry - fy, "stripes", "3a2a20", 31, edges: 0); wall(-rx, -ry, rx * 2, ry + fy, "boards", "241810", 32, edges: 0, ao: 0)
    q(-rx, fy, rx * 2, 2, "0c0806"); q(-rx, fy + 2, rx * 2, 8, "2c2018"); q(-rx, fy + 10, rx * 2, 1, "140e0a")
    q(-rx * 0.62 - 4, fy + 40, 52, 66, "1c140e"); q(-rx * 0.62, fy + 44, 44, 58, "0a0e16"); q(-rx * 0.62 + 21, fy + 44, 2, 58, "1c140e"); q(-rx * 0.62, fy + 72, 44, 2, "1c140e"); q(-rx * 0.62 - 6, fy + 38, 56, 3, "2c2018")
    if prop("prop_crates", rx * 0.3 + 38, fy + 2, 1.15) == nil { q(rx * 0.3, fy, 70, 26, "3a2a1c"); q(rx * 0.3 + 4, fy + 26, 62, 3, "4a3624") }
    prop("dress_sacks", rx * 0.72, fy + 2, 1.7); prop("dress_coats", -rx * 0.2, fy + 2, 1.5)
    let top = SKSpriteNode(texture: softTex); top.size = CGSize(width: rx * 3, height: ry * 1.2); top.color = .black; top.colorBlendFactor = 1; top.alpha = 0.55; top.position = CGPoint(x: 0, y: ry); hold.addChild(top)   // the dark that gathers under the ceiling
    let lampX: CGFloat = st.kind == "wounded" ? 46 : 4; q(lampX - 3, fy, 6, 9, "8a6a3a"); flame(lampX, fy + 9, 5, 10, "ffc860", 3, to: hold)
    let gl = SKSpriteNode(texture: glowTex); gl.size = CGSize(width: rx * 2.2, height: rx * 2.2); gl.blendMode = .add; gl.position = CGPoint(x: lampX, y: fy + 30); hold.addChild(gl); gl.run(.repeatForever(.sequence([.fadeAlpha(to: 0.75, duration: 0.33), .fadeAlpha(to: 1, duration: 0.41)])))
    let people = SKNode(); people.position = crop.position; people.zPosition = 1; ui.addChild(people)   // live figures do not draw from inside a cropped node, and they stand well within the opening, so they go over it
    func fig(_ coat: String, _ x: CGFloat, _ face: CGFloat, _ seed: Int, _ low: Bool) { let n = person(coat, SKINS[seed % 6], "", seed); n.position = CGPoint(x: x, y: fy + 2); n.setScale(2.1); if heroOf(n) != nil { stride(n, 0, face) } else { n.xScale = 2.1 * face }   // a captured or live person turns by their own rig, never by being mirrored whole
      if low { sitPose(n); n.position = CGPoint(x: x, y: fy + 2 - 23 * 2.1) }   // on the floor, legs out in front
      people.addChild(n) }
    if st.kind == "hostage" { fig("3a2420", -96, 1, 11, false); fig("6a5a6a", 12, -1, 8, true); fig("2c2a30", 122, -1, 13, false) }
    else if st.kind == "plotters" { fig("3a2420", -60, 1, 11, false); fig("2c2a30", 60, -1, 13, false) }
    else { fig("4a5248", 0, -1, 9, true) }
    pen = ui
    for k in 0..<12 { let a = CGFloat(seeded(k * 7 + 3)) * 6.283, len = 10 + CGFloat(seeded(k * 7 + 4)) * 22; tilt(cx + cos(a) * (rx + len * 0.4), cy + sin(a) * (ry + len * 0.4), len, 2, "5a4228", a, 0.6) }
    let what = st.kind == "hostage" ? "two of them · someone on the floor between" : (st.kind == "plotters" ? "two of them · talking low" : "one, alone · hurt")
    text(what, W / 2, H - 16, 12, DIM, font: FONTR)
    let lines = SIT_LINES[st.kind] ?? [], n = min(lines.count, Int(st.peekT / 2.4) + 1)
    if n >= 2 { text(lines[n - 2], W / 2, 98, 14, hex("e8e2d0", 0.45), font: FONTR) }; if n >= 1 { text(lines[n - 1], W / 2, 76, 15, hex("e8e2d0"), font: FONTR) }
    if st.peekT < 1.2 { return }
    let hasB = sc.pack.contains("bandage") || sc.pack.contains("meds")
    var bs: [(String, Bool, () -> Void)] = []
    if st.kind == "wounded" { bs = [(hasB ? "PASS A BANDAGE IN" : "NOTHING TO GIVE", hasB, { self.sitGive(false) }), ("GO IN", false, { self.sitKick() }), ("LEAVE HIM", false, { sc.peek = false; self.hudT = 1 })] }
    else { bs = [("KICK THE DOOR IN", true, { self.sitKick() }), (st.kind == "plotters" ? "SLIP AWAY" : "BACK AWAY", false, { sc.peek = false; self.hudT = 1 })] }
    let bw = min(210, (W - 60 - CGFloat(bs.count - 1) * 10) / CGFloat(bs.count)), x0 = (W - CGFloat(bs.count) * bw - CGFloat(bs.count - 1) * 10) / 2
    for (i, b) in bs.enumerated() { button(x0 + CGFloat(i) * (bw + 10), 10, bw, 42, b.0, primary: b.1, size: 13, b.2) } }
  // ----- a card: what just happened, in a few lines. A tap and the night goes on
  func drawSitCard(_ sc: Scav) { if sc.card.count < 2 { return }
    taps.append((CGRect(x: 0, y: 0, width: W, height: H), { sc.card = []; self.hudT = 1 }))
    box(0, 0, W, H, fill: UIColor(white: 0, alpha: 0.7)); let w = min(W - 120, 520), x = (W - w) / 2, y = H * 0.5 - 70
    box(x, y, w, 150, fill: hex("14110e"), stroke: hex("6a5a3a"), r: 8)
    text(sc.card[0], W / 2, y + 122, 19, GOLD, font: FONTB); box(W / 2 - 40, y + 104, 80, 1.5, fill: hex("c9a86a", 0.8))
    text(sc.card[1], W / 2, y + 60, 13.5, INK, font: FONTR, width: w - 44); text("tap to go on", W / 2, y + 12, 10.5, DIM, font: FONTR) }
}
