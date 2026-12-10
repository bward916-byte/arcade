import SpriteKit

// Notes left behind in the places you search, the trader who swaps what you have plenty of for what you are short of,
// and better shelters found on nights out that the house can move into.
let NOTES: [String] = [
  "\"Gone to my sister's at the lake. The key is where it always is. Feed the cat if he comes back.\"",
  "\"Day 9. They took the Hendersons' door off for firewood. I said nothing. I am ashamed of that.\"",
  "\"If you are reading this, take what you need. Leave the photographs.\"",
  "\"Mara — we waited until Thursday. We could not wait longer. North road, then the river. Come.\"",
  "\"Stock count: 14 tins. Stock count: 9 tins. Stock count: 2 tins. I have stopped counting.\"",
  "\"To whoever finds the dog: his name is Biscuit and he is afraid of thunder.\"",
  "\"They say the relay station still answers. I do not believe it. I am going anyway.\"",
  "\"I taught here thirty years. I swept the room before I left. Somebody should.\"",
  "\"Paid in full, the note says. Paid to whom? There is nobody left to owe.\"",
  "\"We buried him under the pear tree. It will flower in spring whether we are here or not.\"",
  "\"Do not drink from the blue barrel.\"",
  "\"Whoever you are: it was a good street once. We had a party every August.\""
]

let TRADE_VAL: [String: Double] = ["wood": 1, "scrap": 1, "cloth": 1, "water": 1.5, "raw": 1.5, "canned": 2.5, "meal": 3, "parts": 2.5, "fuel": 3, "bandage": 3, "books": 2, "ammo": 2, "meds": 6, "lockpick": 4]
// A better roof is not handed out by the calendar: someone has to come across it on a night out. bar: boards it starts with, ins: degrees warmer.
let SHELTERS: [(name: String, bar: Int, ins: Double)] = [("Row house", 0, 0), ("Fire station", 1, 1.5), ("Old library", 2, 3), ("Water works", 2, 4.5), ("Bank vault", 3, 6)]
let SHELTER_AT: [String: Int] = ["hardware": 1, "school": 2, "police": 3, "hospital": 4]

extension Game {
  var homeTier: Int { return s.flags["home"] ?? 0 }
  // One swap from a trader: something you have two or more of, for something you are short of. The id carries the swap.
  func barterEvent() -> GEvent? {
    let have = TRADE_VAL.keys.filter { (s.inv[$0] ?? 0) >= 2 }, want = ["meds", "bandage", "canned", "fuel", "parts", "ammo", "wood", "water", "lockpick", "books"].filter { (s.inv[$0] ?? 0) <= 1 }
    for _ in 0..<30 { guard let w = want.randomElement(), let h = have.randomElement(), w != h, let vw = TRADE_VAL[w], let vh = TRADE_VAL[h] else { continue }
      let qw = vw < 2.5 && rnd() < 0.5 ? 2 : 1, qh = Int((vw * Double(qw) * 1.3 / vh).rounded(.up)); if qh > (s.inv[h] ?? 0) || qh > 8 { continue }
      let nh = (ITEM_NAMES[h] ?? h).lowercased(), nw = (ITEM_NAMES[w] ?? w).lowercased()
      return GEvent(id: "barter:\(h):\(qh):\(w):\(qw)", text: "A trader lays out what she carries. One swap, no more: \(qw) \(nw) for \(qh) of your \(nh).", yes: "Swap", no: "Nothing today") }
    return nil }
  func applyBarter(_ id: String, _ yes: Bool) -> String { let p = id.split(separator: ":").map(String.init)
    guard yes, p.count == 5, let qh = Int(p[2]), let qw = Int(p[4]), (s.inv[p[1]] ?? 0) >= qh else { return "She packed up and went on" }
    add(p[1], -qh); add(p[3], qw); return "Swapped \(qh) " + (ITEM_NAMES[p[1]] ?? p[1]).lowercased() + " for \(qw) " + (ITEM_NAMES[p[3]] ?? p[3]).lowercased() }
  // Called for every place someone reached: a better shelter there is noted, and offered at the next morning.
  func shelterFound(_ placeId: String, _ who: String) { guard let t = SHELTER_AT[placeId], t > homeTier, s.flags["sh\(t)"] == nil else { return }
    s.flags["sh\(t)"] = 1; line(who + " found the " + SHELTERS[t].name.lowercased() + " standing empty", 3) }
  func moveEvent() -> GEvent? { var best = 0; for t in stride(from: SHELTERS.count - 1, to: homeTier, by: -1) where s.flags["sh\(t)"] == 1 { best = t; break }
    if best == 0 || (s.flags["moveAsk"] ?? 0) > s.day { return nil }
    return GEvent(id: "move:\(best)", text: "The " + SHELTERS[best].name.lowercased() + " you found stands empty and sturdier. Move everyone there?", yes: "Move in", no: "Not yet") }
  func applyMove(_ id: String, _ yes: Bool) -> String { guard let t = Int(id.split(separator: ":").last ?? ""), t < SHELTERS.count else { return "" }
    if !yes { s.flags["moveAsk"] = s.day + 3; return "Maybe in a few days" }
    s.flags["home"] = t; s.boards = s.boards.map { max($0, SHELTERS[t].bar) }; s.fire = 0
    for i in alive { s.survivors[i].morale = clamp(s.survivors[i].morale + 12, 0, 100) }
    return "Moved into the " + SHELTERS[t].name.lowercased() + " · everything carried across town in one night" }
}

extension GameScene {
  // The first thing searched at a place may hold a note. Once per place. It lifts everyone a little.
  func scavNote(_ sc: Scav) { guard let g = game, g.s.flags["note_" + sc.place.id] == nil else { return }; g.s.flags["note_" + sc.place.id] = 1
    var k = 0; for u in sc.place.id.unicodeScalars { k = (k * 31 + Int(u.value)) % 9973 }; if k % 5 >= 3 { return }   // about three places in five
    let t = NOTES[k % NOTES.count]; for i in g.alive { g.s.survivors[i].morale = clamp(g.s.survivors[i].morale + 3, 0, 100) }
    sc.lines.append(ReportLine(text: "A note at the " + sc.place.name + ": " + t, tone: 0))
    let n = SKNode(); n.zPosition = 950; n.position = CGPoint(x: W / 2, y: H * 0.55); addChild(n)
    let paper = SKShapeNode(rectOf: CGSize(width: min(420, W * 0.6), height: 120), cornerRadius: 3); paper.fillColor = hex("e8dfc8"); paper.strokeColor = hex("8a7a5a"); paper.lineWidth = 1; paper.zRotation = -0.02; n.addChild(paper)
    let l = SKLabelNode(fontNamed: FONTR); l.text = t; l.fontSize = 13; l.fontColor = hex("2a2418"); l.numberOfLines = 0; l.preferredMaxLayoutWidth = min(380, W * 0.55); l.verticalAlignmentMode = .center; l.position = CGPoint(x: 0, y: 6); n.addChild(l)
    let w = SKLabelNode(fontNamed: FONTR); w.text = "found at the " + sc.place.name.lowercased(); w.fontSize = 10; w.fontColor = hex("6a5a40"); w.position = CGPoint(x: 0, y: -50); n.addChild(w)
    n.alpha = 0; n.run(.sequence([.fadeIn(withDuration: 0.3), .wait(forDuration: 6.5), .fadeOut(withDuration: 0.6), .removeFromParent()])); Sound.shared.tap() }
}
