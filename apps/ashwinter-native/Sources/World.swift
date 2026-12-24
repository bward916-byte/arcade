import Foundation

// People and the town over time: who in the house gets on with whom, and the places out there changing on their own.
extension Game {
  // ---------- how two people get on: -5 (cannot stand each other) to +5 (would go out for each other); kept in flags as 10 more than that
  func bondKey(_ a: Int, _ b: Int) -> String { return "bond_\(min(a, b))_\(max(a, b))" }
  func bond(_ a: Int, _ b: Int) -> Int { return (s.flags[bondKey(a, b)] ?? 10) - 10 }
  func addBond(_ a: Int, _ b: Int, _ d: Int) { s.flags[bondKey(a, b)] = 10 + max(-5, min(5, bond(a, b) + d)) }
  func friends(_ i: Int) -> [Int] { return alive.filter { $0 != i && bond(i, $0) >= 3 } }
  func grudges(_ i: Int) -> [Int] { return alive.filter { $0 != i && bond(i, $0) <= -3 } }

  // Each night: talk round a lit stove or on a good day brings two closer; one going hungry while the other is well fed pushes them apart.
  // A friend in the house lifts spirits every day; a grudge wears them down; losing a friend is the worst of all.
  func bondsNight(_ scav: Int?) {
    let home = alive.filter { $0 != scav }, lit = s.flags["lit"] == s.day
    for (n, a) in home.enumerated() { for b in home[(n + 1)...] {
      let va = s.survivors[a], vb = s.survivors[b], was = bond(a, b)
      if (va.hunger < 25 && vb.hunger > 65) || (vb.hunger < 25 && va.hunger > 65) { if rnd() < 0.5 { addBond(a, b, -1) } }
      else if (lit && rnd() < 0.3) || (va.morale >= 50 && vb.morale >= 50 && rnd() < 0.25) { addBond(a, b, 1) }
      let now = bond(a, b)
      if was < 3 && now >= 3 { line(va.name + " and " + vb.name + " have become close · they look out for each other", 1) }
      if was > -3 && now <= -3 { line(va.name + " and " + vb.name + " are barely speaking · it is about the food", 2) } } }
    for i in alive { let up = Double(friends(i).count) * 1.5 - Double(grudges(i).count) * 2; if up != 0 { s.survivors[i].morale = clamp(s.survivors[i].morale + up, 0, 100) } }
    for d in s.survivors.indices where !s.survivors[d].alive && s.survivors[d].gone != true && s.flags["grieved_\(d)"] == nil { s.flags["grieved_\(d)"] = 1
      for f in alive where bond(f, d) >= 3 { s.survivors[f].morale = clamp(s.survivors[f].morale - 15, 0, 100); line(s.survivors[f].name + " has lost a friend in " + s.survivors[d].name + " · give them time", 2) } }
  }

  // ---------- the town: every few days somewhere changes. Others strip it, raiders move in for a while, or it burns down.
  // A place that holds something the house needs, a shelter to move to, or the relay, never burns.
  func townChanges() {
    if s.day < 5 || s.day % 3 != 0 || rnd() > 0.6 { return }
    for p in places where (s.flags["raiders_" + p.id] ?? 0) > 0 && s.day - (s.flags["raiders_" + p.id] ?? 0) >= 6 { s.flags["raiders_" + p.id] = nil; line("The raiders have moved on from the " + p.name, 1) }
    let needy = Set(NEEDS.flatMap { $0.at }).union(SHELTER_AT.keys).union(["relay"]).union(ARMED_PLACES)
    let pool = places.filter { $0.id != "relay" && s.flags["burnt_" + $0.id] == nil && known($0.id) }
    guard let p = pool.randomElement() else { return }
    let r = rnd()
    if r < 0.25 && !needy.contains(p.id) { s.flags["burnt_" + p.id] = s.day; s.left[p.id] = []; line("A glow in the sky last night: the " + p.name + " burned down · there is nothing left there", 2) }
    else if r < 0.6 && s.flags["raiders_" + p.id] == nil { s.flags["raiders_" + p.id] = s.day; line("Raiders have moved into the " + p.name + " · more dangerous for a week", 2) }
    else { let stock = s.left[p.id] ?? placeStock(p).shuffled(); if stock.count >= 2 { s.left[p.id] = Array(stock.prefix(stock.count / 2)); line("Someone got to the " + p.name + " first · half of what was there has gone", 0) } }
  }
  func burnt(_ id: String) -> Bool { return s.flags["burnt_" + id] != nil }
  func raided(_ id: String) -> Bool { return s.flags["raiders_" + id] != nil }
}
