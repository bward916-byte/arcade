import SpriteKit

// No day and night turns: the clock runs on by itself, anyone can be sent out at any hour, and the day changes at six in the
// morning without stopping the game. What used to be settled on the night screens (sleep, the stove, the cold, the morning's
// news) is settled at that moment by the same rules.
func clockAt(_ hour: Double) -> String { let h = ((hour.truncatingRemainder(dividingBy: 24)) + 24).truncatingRemainder(dividingBy: 24), hh = Int(h), mm = Int((h - Double(hh)) * 6) * 10
  return "\(hh == 0 ? 12 : (hh > 12 ? hh - 12 : hh)):\(mm < 10 ? "0" : "")\(mm) " + (hh < 12 ? "AM" : "PM") }

extension GameScene {
  // The GO OUT button: the selected person, to the map, now.
  func goOut() { guard let g = game, g.s.survivors.indices.contains(sel), g.s.survivors[sel].alive else { return }
    planFor = sel; go(.map) }
  // Called every frame at home, after the clock has moved.
  func dayTurn() { guard let g = game, mode == .home else { return }
    if g.s.hour >= 24 { g.s.hour -= 24 }
    if g.s.hour >= 18 { g.s.flags["dusk"] = 1 }
    if g.s.flags["dusk"] == 1 && g.s.hour >= 6 && g.s.hour < 18 { newDay() } }
  func newDay() { guard let g = game else { return }; let was = g.s.hour, before = g.s.survivors
    g.s.flags["dusk"] = nil; g.endDay(); if g.s.ended != "" { go(.end); return }
    g.s.hour = max(6, was); for i in g.s.survivors.indices where i < before.count && g.s.survivors[i].alive { let b = before[i]; g.s.survivors[i].floor = b.floor; g.s.survivors[i].tfloor = b.tfloor; g.s.survivors[i].x = b.x; g.s.survivors[i].tx = b.tx; g.s.survivors[i].busy = b.busy; g.s.survivors[i].doing = b.doing; g.s.survivors[i].st = b.st; g.s.survivors[i].sdir = b.sdir }   // everyone is where they were, doing what they were doing
    if !g.s.survivors.indices.contains(sel) || !g.s.survivors[sel].alive { sel = g.alive.first ?? 0 }
    Sound.shared.dawn(); let news = g.s.report.filter { $0.tone != 0 && !$0.text.hasPrefix("Stores now") }.sorted { $0.tone > $1.tone }.first?.text
    event = g.rollEvent(); go(event == nil ? .home : .event)
    say("Day \(g.s.day)" + (news.map { " · " + $0 } ?? ""), 6) }
  // Back from a place: straight in at the front door, the day still running.
  func afterTrip() { guard let g = game else { return }; if g.s.ended != "" { go(.end); return }
    if g.s.hour >= 24 { g.s.hour -= 24; g.s.flags["dusk"] = 1 }
    if !g.s.survivors.indices.contains(sel) || !g.s.survivors[sel].alive { sel = g.alive.first ?? 0 }
    let news = g.s.report.filter { $0.tone != 0 }.first?.text; go(.home); doorIn(); if let t = news { say(t, 5) } }
}

// The build machine runs the parts of this a picture cannot show, and writes down what happened.
extension GameScene {
  func autoRoam() -> String { var out = ""; let was = shotMode; shotMode = true; let snd = Sound.shared.on; Sound.shared.on = false
    let g = Game.fresh("ash"); g.noSave = true; game = g; sel = g.alive.first ?? 0; go(.home)
    let d0 = g.s.day; g.s.hour = 17.5; g.tick(1); dayTurn(); g.tick(7); dayTurn()
    out += "past midnight: day \(g.s.day) (started \(d0)), hour \(String(format: "%.1f", g.s.hour)), mode \(mode)\n"
    g.tick(5); dayTurn(); if mode == .event { event = nil; go(.home) }
    out += "past six: day \(g.s.day), hour \(String(format: "%.1f", g.s.hour)), ended '\(g.s.ended)', mode \(mode)\n"
    if let i = g.alive.first, let p = g.places.first(where: { g.reachable($0.id) && $0.id != "relay" }) { let w0 = g.s.inv["wood"] ?? 0, day = g.s.day
      g.s.survivors[i].job = "scav"; g.s.survivors[i].dest = p.id
      g.endDay(Played(got: ["wood", "canned"], health: 77, kills: 0, lines: []), live: true, trip: true); g.tick(2); afterTrip()
      out += "trip to \(p.name): day \(g.s.day) (was \(day)), wood \(g.s.inv["wood"] ?? 0) (was \(w0)), health \(Int(g.s.survivors[i].health)), job \(g.s.survivors[i].job), at x \(g.s.survivors[i].x), mode \(mode)\n" }
    var raids = 0; let keep = g.s.day; for d in 2...40 { g.s.day = d; if g.raidStrength() > 0 { raids += 1 } }; g.s.day = keep; out += "raid nights in days 2 to 40: \(raids)\n"
    var turns = 0; for _ in 0..<(24 * 12) { if g.s.ended != "" { break }; let d = g.s.day; g.tick(1); dayTurn(); if mode == .event { event = nil; go(.home) }; if g.s.day != d { turns += 1 } }
    out += "twelve more days of clock: \(turns) day changes, now day \(g.s.day), alive \(g.alive.count), ended '\(g.s.ended)', mode \(mode)\n"
    Sound.shared.on = snd; shotMode = was; Game.clear(); return out }
}
