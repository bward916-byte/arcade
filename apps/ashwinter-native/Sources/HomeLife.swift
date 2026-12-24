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
  "\"Whoever you are: it was a good street once. We had a party every August.\"",
  "\"Shift report. Generator 2 down. Generator 3 down. Everyone gone home. I am going home too. Lights out at 0400.\"",
  "\"Ben — the twins are with me. Do not come looking. Do not come looking. Do not come looking.\"",
  "\"Recipe for nettle soup, as told by Mrs. Okafor: nettles (gloves!), an onion if you have it, salt if you have it, patience.\"",
  "\"Lost: one grey cat, answers to nothing. Found: three grey cats, answer to everything. Please take one.\"",
  "\"I owe Jim from the corner shop eleven pounds. If anyone sees Jim, I meant to pay it.\"",
  "\"The men in the green truck are not the army. Whatever they say. Do not open the door.\"",
  "\"A list of everyone who slept in this room, so somebody remembers: Pat, Lou, Hassan, little Emma, the old man who never said his name.\"",
  "\"Water tastes fine boiled twice. The rain from the north is bad. The rain from the south is fine. Nobody knows why.\"",
  "\"Day 31. Sun today. We sat on the roof for an hour and nobody talked about anything.\"",
  "\"To the person who left the bread on our step in week two: thank you. We never found out who you were.\"",
  "\"Gone to the relay. If we are not there, we are on the road. If we are not on the road, light a candle.\"",
  "\"Please return library books by the 14th.\" Someone has written under it: \"Not likely.\"",
  "\"Took the medicine from the cabinet. Left the vitamins. Sorry. — the man from number 12\"",
  "\"Water at the church on Tuesdays and Fridays. Bring your own can. Do not push.\"",
  "\"I counted forty-one candles in the windows on our street last night. Tonight, thirty-six.\"",
  "\"Mum: we are at the school. Room 4. The one with the fish tank. Please.\"",
  "\"The boy upstairs plays the trumpet at six every evening. Same three notes. Nobody has asked him to stop.\"",
  "\"Rule one: never go out alone. Rule two: never go out at all. We have broken both.\"",
  "\"If the light at the end of the pier is on, the boat is coming. It has not been on.\"",
  "\"Written on the back of a gas bill: wool socks, matches, salt, the good knife, Grandad's watch.\"",
  "\"The stove in the back room draws better if you leave the hall door open an inch. Trust me.\"",
  "\"Counted the stars last night because there was nothing else to count. Lost track at four hundred. Started again.\""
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
    sc.lines.append(ReportLine(text: "A note at the " + sc.place.name + ": " + t, tone: 0)); NOTE_WAIT = (t, sc.place.name) }   // shown once the backpack is closed, not over it
  func showNote(_ t: String, _ place: String) {
    let n = SKNode(); n.zPosition = 950; n.position = CGPoint(x: W / 2, y: H * 0.55); addChild(n)
    let paper = SKShapeNode(rectOf: CGSize(width: min(420, W * 0.6), height: 120), cornerRadius: 3); paper.fillColor = hex("e8dfc8"); paper.strokeColor = hex("8a7a5a"); paper.lineWidth = 1; paper.zRotation = -0.02; n.addChild(paper)
    let l = SKLabelNode(fontNamed: FONTR); l.text = t; l.fontSize = 13; l.fontColor = hex("2a2418"); l.numberOfLines = 0; l.preferredMaxLayoutWidth = min(380, W * 0.55); l.verticalAlignmentMode = .center; l.position = CGPoint(x: 0, y: 6); n.addChild(l)
    let w = SKLabelNode(fontNamed: FONTR); w.text = "found at the " + place.lowercased(); w.fontSize = 10; w.fontColor = hex("6a5a40"); w.position = CGPoint(x: 0, y: -50); n.addChild(w)
    n.alpha = 0; n.run(.sequence([.fadeIn(withDuration: 0.3), .wait(forDuration: 6.5), .fadeOut(withDuration: 0.6), .removeFromParent()])); Sound.shared.tap() }
}

// More callers at the door, and the ones who come back: kindness is repaid, a door shut in someone's face is not forgotten.
let MORE_EVENTS: [GEvent] = [
  GEvent(id: "medbeg", text: "A man begs for medicine for his daughter.", yes: "Give medicine", no: "Refuse"),
  GEvent(id: "warm", text: "A half-frozen traveller asks to sit by your stove.", yes: "Let him warm up", no: "Keep the door shut"),
  GEvent(id: "horde", text: "A gang is sweeping the street. Stay quiet today.", yes: "OK", no: ""),
  GEvent(id: "dog", text: "A thin dog on the step, a chewed rope still round its neck. It does not bark. It just waits.", yes: "Let it in", no: "Shoo it off"),
  GEvent(id: "ration", text: "An army truck at the end of the row is handing out ration packs. You would have to queue in the open, among people coughing.", yes: "Queue for it", no: "Stay in"),
  GEvent(id: "cleansnow", text: "Snow fell in the last hour before dawn, and for once there is no grey in it. Enough to melt down.", yes: "Gather it", no: ""),
  GEvent(id: "beam", text: "The house shook at first light. A beam in the cellar has split along its length.", yes: "Shore it up · 2 wood", no: "Leave it"),
  GEvent(id: "windup", text: "A woman with a wind-up radio, the kind that needs no batteries. She will part with it for a meal.", yes: "Give a meal for it", no: "No"),
  GEvent(id: "boots", text: "A man with a sack of boots over his shoulder. He does not say where they came from. A pair of winter boots for two bottles of water.", yes: "Trade", no: "No"),
  GEvent(id: "shade", text: "A woman with a roll of silver sheeting off a greenhouse roof. Three pieces of scrap and it covers your windows: the sun stays outside.", yes: "Trade", no: "No"),
  GEvent(id: "nurse", text: "A woman in a stained apron, a nurse once. She heard there is fever in the house. She will sit with them a night for two tins of food.", yes: "Let her in", no: "No"),
  GEvent(id: "aurora", text: "The lights in the sky were so bright before dawn you could have read by them. Everyone went up to the window. Nobody said much.", yes: "OK", no: ""),
  GEvent(id: "leak", text: "A neighbour knows a water main that leaks after dark, two streets over. She will show you.", yes: "Go with her", no: "Not tonight"),
  GEvent(id: "bonesetter", text: "A man with a doctor's bag and no shoes. He will see to the worst hurt of you for two parts, which he says he can trade for shoes.", yes: "Let him", no: "No"),
  GEvent(id: "thief", text: "At first light you catch a boy with his arm in the cupboard and a tin in his fist. He does not run. He just looks at you.", yes: "Let him keep it", no: "Take it back"),
  GEvent(id: "jerrycan", text: "A man with a jerrycan sloshing at his side. Two measures of fuel for three pieces of scrap. It burns hotter than wood, he says.", yes: "Trade", no: "No"),
  GEvent(id: "mapseller", text: "A woman with a satchel of hand-drawn maps of the district, every street and what is left on it. One for two tins of food.", yes: "Buy one", no: "No"),
  GEvent(id: "violin", text: "At dusk someone across the street played a violin, badly, for nearly an hour. Nobody in the house said a word until it stopped.", yes: "OK", no: ""),
  GEvent(id: "streetlights", text: "At three in the morning every street lamp on the row came on together, buzzing, for nearly a minute. Then they went out again.", yes: "OK", no: ""),
  GEvent(id: "watertruck", text: "A council water truck at the end of the road, handing out what it has. The queue is in full sun and it will be hours.", yes: "Queue for it", no: "Stay in the shade"),
  GEvent(id: "crates", text: "The tide in the night brought a spill of crates up onto the shore road. People are already going down to them.", yes: "Go down", no: "Leave them"),
  GEvent(id: "generator", text: "A man two doors down has a petrol generator and one hour of fuel. He will run your radio off it for a tin of food.", yes: "Give a tin", no: "No"),
  GEvent(id: "sunset", text: "For ten minutes last night the ash in the air turned the sunset every colour there is. Everyone stood at the back window until it was gone.", yes: "OK", no: ""),
  GEvent(id: "convoy", text: "Army trucks went through at first light and did not stop. One of them lost a crate off the back at the corner. Nobody else has seen it yet.", yes: "Fetch it", no: "Leave it"),
  GEvent(id: "chemist", text: "A woman in a chemist's white coat, a scarf over her mouth, knocks with a box of bandages under her arm. She wants a tin for it. Nothing else.", yes: "Give a tin", no: "Send her on"),
  GEvent(id: "ice", text: "A boy pulling a cool box on a pram, water running out of the bottom. Ice, he says, from a freezer that still works somewhere. One tin for a bag.", yes: "Give a tin", no: "Send him on")
]
let MEMO: [String: (text: String, yes: String, give: [String: Int], kind: String)] = [
  "med+": ("The father you gave medicine to is back. His girl lived. He leaves what he can spare.", "Take it", ["canned": 2, "bandage": 1, "ammo": 2], "gift"),
  "med-": ("The man you turned away buried his daughter. He has told the gang where you live.", "OK", [:], "grudge"),
  "kids+": ("The two children are back, with something they dug out of the rubble for you.", "Take it", ["parts": 2, "fuel": 1], "gift"),
  "kids-": ("The children you sent away talked. The gang knows there is food in this house.", "OK", [:], "grudge"),
  "nb+": ("Your neighbour knocks: a gang is coming tonight. She has brought boards.", "Thank her", ["wood": 4], "warn"),
  "boy+": ("The boy you let go is back, his sister holding his hand. They have brought what they could carry.", "Take it", ["wood": 3, "parts": 1], "gift"),
  "str-": ("The stranger you turned away is back at the end of the street. He is not alone.", "OK", [:], "grudge")
]

extension Game {
  // A deed to be answered some days from now. Stored as the day it comes due.
  func remember(_ k: String, _ lo: Int, _ hi: Int) { s.flags["memo_" + k] = s.day + Int.random(in: lo...hi) }
  func memoEvent() -> GEvent? { for k in MEMO.keys.sorted() { if let due = s.flags["memo_" + k], due <= s.day, let m = MEMO[k] { s.flags["memo_" + k] = nil; return GEvent(id: "memo:" + k, text: m.text, yes: m.yes, no: "") } }; return nil }
  func memoFor(_ id: String, _ yes: Bool) {
    switch id { case "medbeg": remember(yes ? "med+" : "med-", 2, 4); case "kids": remember(yes ? "kids+" : "kids-", 2, 3)
    case "neighbor": if yes { remember("nb+", 2, 5) }; case "stranger": if !yes { remember("str-", 3, 5) }; default: break } }
  func moreEvents() -> [GEvent] { var out: [GEvent] = []
    if has("meds") { out.append(MORE_EVENTS[0]) }
    if s.built.contains("stove") && s.fire > 0 && s.camp != "heat" { out.append(MORE_EVENTS[1]) }
    if s.day > 4 { out.append(MORE_EVENTS[2]) }
    if s.day >= 4 && s.flags["dog"] == nil && s.flags["dogGone"] == nil { out.append(MORE_EVENTS[3]) }
    if s.camp == "outbreak" && s.day >= 3 { out.append(MORE_EVENTS[4]) }
    if s.camp == "ash" && s.weather != "storm" && s.weather != "rain" { out.append(MORE_EVENTS[5]) }
    if s.camp == "impact" && s.day >= 5 && (s.inv["wood"] ?? 0) >= 2 { out.append(MORE_EVENTS[6]) }
    if s.camp == "storm" && food >= 1 && s.signal < SIGNAL_MAX { out.append(MORE_EVENTS[7]) }
    if s.camp == "heat" { out.append(MORE_EVENTS[12]) }
    if alive.contains(where: { s.survivors[$0].health < 50 }) && (s.inv["parts"] ?? 0) >= 2 { out.append(MORE_EVENTS[13]) }
    if s.day >= 4 && (s.inv["canned"] ?? 0) >= 2 { out.append(MORE_EVENTS[14]) }
    if s.camp != "heat" && s.built.contains("stove") && (s.inv["scrap"] ?? 0) >= 3 { out.append(MORE_EVENTS[15]) }
    if s.flags["need_atlas"] != 2 && s.flags["mapBought"] == nil && food >= 2 && s.day >= 3 { out.append(MORE_EVENTS[16]) }
    if s.day >= 5 && s.flags["violin"] == nil { out.append(MORE_EVENTS[17]) }
    if s.camp == "storm" && s.flags["streetlights"] == nil && s.day >= 4 { out.append(MORE_EVENTS[18]) }
    if s.camp == "heat" && s.day >= 3 { out.append(MORE_EVENTS[19]) }
    if s.camp == "impact" && s.day >= 4 { out.append(MORE_EVENTS[20]) }
    if s.camp == "storm" && s.built.contains("radio") && s.signal < SIGNAL_MAX && food >= 1 { out.append(MORE_EVENTS[21]) }
    if s.camp == "ash" && s.day >= 3 && s.flags["sunset\(s.day / 6)"] == nil { out.append(MORE_EVENTS[22]) }
    if (s.camp == "ash" || s.camp == "impact") && s.day >= 6 && s.flags["convoy"] == nil { out.append(MORE_EVENTS[23]) }
    if s.camp == "outbreak" && s.day >= 4 && food >= 2 && s.flags["chemist"] == nil { out.append(MORE_EVENTS[24]) }
    if s.camp == "heat" && s.day >= 3 && food >= 2 && s.flags["ice\(s.day / 5)"] == nil { out.append(MORE_EVENTS[25]) }
    if s.camp == "storm" && s.weather == "clear" && s.flags["auroraSeen"] == nil { out.append(MORE_EVENTS[11]) }
    if s.camp == "outbreak" && (s.inv["canned"] ?? 0) >= 2 && alive.contains(where: { s.survivors[$0].sick }) { out.append(MORE_EVENTS[10]) }
    if s.camp == "heat" && s.flags["shade"] == nil && (s.inv["scrap"] ?? 0) >= 3 && s.day >= 3 { out.append(MORE_EVENTS[9]) }
    if ["ash", "impact", "storm"].contains(s.camp) && s.day >= 3 && (s.inv["water"] ?? 0) >= 2 && !has("winter") && !alive.contains(where: { (s.survivors[$0].gear ?? []).contains("winter") }) { out.append(MORE_EVENTS[8]) }
    return out }
  func applyMore(_ e: GEvent, _ yes: Bool) -> String? {
    func mood(_ m: Double) { for i in alive { s.survivors[i].morale = clamp(s.survivors[i].morale + m, 0, 100) } }
    if e.id.hasPrefix("memo:") { let k = String(e.id.dropFirst(5)); guard let m = MEMO[k] else { return "" }
      switch m.kind {
      case "gift": for (it, n) in m.give { add(it, n) }; mood(8); return "A kindness repaid · " + m.give.keys.sorted().map { "\(m.give[$0] ?? 0) " + (ITEM_NAMES[$0] ?? $0).lowercased() }.joined(separator: ", ")
      case "warn": for (it, n) in m.give { add(it, n) }; s.flags["warned"] = 1; return "+4 wood · board up and post a guard tonight"
      default: s.flags["warned"] = 1; s.flags["horde"] = 1; mood(-6); return "Board up · they will come tonight" } }
    switch e.id {
    case "medbeg": if !yes { mood(-13); return "Nobody speaks for a while" }; add("meds", -1); mood(14); return "He will not forget it"
    case "warm": if !yes { mood(-6); return "He went on into the cold" }; let gift = ["bandage", "ammo", "fuel", "parts"].randomElement() ?? "parts"; add(gift); mood(6); return "He left something behind: " + (ITEM_NAMES[gift] ?? gift).lowercased()
    case "horde": s.flags["horde"] = 1; return "Keep the noise down · a raid is likelier tonight"
    case "dog": if !yes { s.flags["dogGone"] = 1; mood(-3); return "It went back down the road, slowly, looking back" }; s.flags["dog"] = 1; s.log = (s.log ?? []) + ["Day \(s.day) · a thin dog came in off the step and stayed"]; if food > 0 { for k in ["raw", "canned"] where has(k) { add(k, -1); break } }; mood(10); return "It ate, and then \(s.built.contains("stove") ? "slept by the stove" : "slept in the front room") for eleven hours · it will hear them coming before you do"
    case "ration": if !yes { return "You watched them from the window" }; add("canned", 3); if let i = alive.first, rnd() < 0.3, !masked(s.survivors[i]) { s.survivors[i].sick = true; return "Three ration packs · and " + s.survivors[i].name + " came back with a cough that turned to fever" }; return "Three ration packs, and nobody close enough to cough on you"
    case "cleansnow": add("water", 3); mood(3); return s.built.contains("stove") ? "Three pots of clean snow melting by the stove" : "Three pots of clean snow, melting slowly indoors"
    case "beam": if !yes { if let b = s.boards.indices.filter({ s.boards[$0] > 0 }).randomElement() { s.boards[b] -= 1 }; mood(-4); return "It held, mostly. The next tremor shook a board loose" }; add("wood", -2); mood(3); return "Propped with two lengths of timber · it will hold"
    case "windup": if !yes { return "She went on to the next door" }; for k in ["meal", "canned", "raw"] where has(k) { add(k, -1); break }; s.signal = min(SIGNAL_MAX, s.signal + 1); mood(5); return "Turned the handle and the dial lit · signal \(s.signal) of \(SIGNAL_MAX)"
    case "boots": if !yes { return "He shouldered the sack and went" }; add("water", -2); add("winter"); mood(2); return "Winter boots, hardly worn · in the wardrobe"
    case "shade": if !yes { return "She rolled it up and went on" }; add("scrap", -3); s.flags["shade"] = 1; mood(4); return "Silver sheeting over the glass · the rooms are cooler by day"
    case "nurse": if !yes { mood(-3); return "She nodded as if she had expected it, and went" }; add("canned", -2); if let i = alive.first(where: { s.survivors[$0].sick }) { s.survivors[i].sick = false; s.survivors[i].health = clamp(s.survivors[i].health + 10, 0, 100); mood(6); return "She sat up with " + s.survivors[i].name + " all night · by morning the fever had broken" }; return "She stayed a while and went"
    case "aurora": s.flags["auroraSeen"] = 1; mood(6); return "A little lighter, all of them, for having seen it"
    case "bonesetter": if !yes { return "He went off barefoot down the road" }; add("parts", -2); if let i = alive.min(by: { s.survivors[$0].health < s.survivors[$1].health }) { s.survivors[i].health = clamp(s.survivors[i].health + 40, 0, 100); mood(3); return "He set " + s.survivors[i].name + "'s arm and stitched the rest · it will mend" }; return "He looked them all over and went"
    case "thief": if yes { add("canned", -1); mood(5); remember("boy+", 3, 5); return "He put it in his coat and was gone without a word" }; mood(-4); return "He let go of it and walked off, not fast"
    case "jerrycan": if !yes { return "He sloshed off down the row" }; add("scrap", -3); add("fuel", 2); return "Two measures of fuel · about a night of fire between them"
    case "mapseller": if !yes { return "She buckled the satchel and went on" }; for _ in 0..<2 { for k in ["canned", "raw", "meal"] where has(k) { add(k, -1); break } }; s.flags["mapBought"] = 1; s.flags["need_atlas"] = 2; mood(3); return "Every place in the district is on the map now"
    case "violin": s.flags["violin"] = 1; mood(5); return "Somebody hummed it afterwards, all evening"
    case "streetlights": s.flags["streetlights"] = 1; mood(6); return "Somebody, somewhere, is getting the power back"
    case "watertruck": if !yes { return "You watched the queue shrink in the heat" }; add("water", 4); if let i = alive.first { s.survivors[i].fatigue = clamp(s.survivors[i].fatigue - 25, 0, 100); return s.survivors[i].name + " stood four hours in the sun · four bottles of water" }; return "Four bottles of water"
    case "crates": if !yes { return "By noon there was nothing left on the shore road" }; let got = [["canned", "canned", "wood"], ["parts", "canned", "water"], ["wood", "wood", "scrap"]][s.day % 3]; for k in got { add(k) }; if let i = alive.first, rnd() < 0.25 { s.survivors[i].health = clamp(s.survivors[i].health - 15, 0, 100); return "Three things off the shore · and " + s.survivors[i].name + " was hurt in the scramble" }; return "Three things carried up from the shore road"
    case "generator": if !yes { return "The generator coughed into life for someone else" }; for k in ["canned", "raw", "meal"] where has(k) { add(k, -1); break }; s.signal = min(SIGNAL_MAX, s.signal + 1); mood(4); return "An hour on full power · signal \(s.signal) of \(SIGNAL_MAX)"
    case "sunset": s.flags["sunset\(s.day / 6)"] = 1; mood(8); return "Nobody said it was beautiful. Everybody thought it"
    case "ice": s.flags["ice\(s.day / 5)"] = 1; if !yes { return "He went on down the road, leaving a wet line behind him" }; for k in ["canned", "raw", "meal"] where has(k) { add(k, -1); break }; add("water", 2); mood(4); return "A bag of ice, melting into two bottles of cold water · everyone had a piece to hold"
    case "chemist": s.flags["chemist"] = 1; if !yes { return "She nodded through the scarf and went to the next door" }; for k in ["canned", "raw", "meal"] where has(k) { add(k, -1); break }; add("bandage", 2); mood(1); return "A tin for two clean bandages, still in their paper"
    case "convoy": s.flags["convoy"] = 1; if !yes { return "By noon somebody else had found it" }; add("canned", 3); add("meds", 1); if s.camp == "ash" && (s.weather == "snow" || s.weather == "storm"), let i = alive.first { s.survivors[i].rad = clamp(s.survivors[i].rad + 8, 0, 100); return "Three tins and a box of medicine · and a dose of the falling ash for " + s.survivors[i].name }; return "Three tins and a box of medicine, army issue"
    case "leak": if !yes { return "She went without you" }; add("water", 3); mood(2); return "Three bottles filled in the dark from a split in the pipe"
    default: return nil } }
}
