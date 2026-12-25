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
