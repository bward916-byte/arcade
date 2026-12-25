import SpriteKit
import UIKit

// The buildings you search at night, drawn by hand: every floor its own walls and rooms, things left behind, containers that stay open once emptied,
// and the dark, which only the light you carry pushes back.
let WALLS: [(String, String, Int)] = [("3a3540", "stripes", 0), ("46403a", "plaster", 0), ("34403c", "damask", 1), ("3e322c", "brick", 2), ("3a4046", "plaster", 3), ("4a4a46", "block", 2), ("3c3a36", "concrete", 2)]   // wall, surface, what runs along the bottom (0 boards, 1 boards, 2 nothing, 3 tile)

extension GameScene {
  func scavShell(_ sc: Scav) { let w = sc.width, base = scavY(0), top = scavY(sc.floors)
    q(-400, base - 300, w + 800, 300, "0d0c0b")
    // over the roof, the night: a sky that pales a little toward the rooftops, stars, the dark shapes of the next streets
    q(-400, top, w + 800, 420, "070a12"); for (j, c) in ["0b101c", "0e1422", "121a2a"].enumerated() { q(-400, top, w + 800, CGFloat(90 - j * 28), c, 0.8) }
    for k in 0..<Int(w / 14) { let sx = -380 + CGFloat(seeded(k * 13 + 1)) * (w + 760), sy = top + 34 + CGFloat(seeded(k * 13 + 2)) * 340; dot(sx, sy, 0.5 + CGFloat(seeded(k * 13 + 3)) * 0.7, "dfe6ff", 0.25 + CGFloat(seeded(k * 13 + 4)) * 0.55) }
    var bx: CGFloat = -380; var bk = Int(w) % 53; while bx < w + 380 { bk += 1; let bw = 50 + CGFloat(seeded(bk * 5 + 1)) * 90, bh = 14 + CGFloat(seeded(bk * 5 + 2)) * 46; q(bx, top, bw, bh, "05070c"); if seeded(bk * 5 + 3) < 0.3 { q(bx + bw * 0.3, top + bh * 0.5, 2.5, 3, "e8b860", 0.5) }; bx += bw + 2 + CGFloat(seeded(bk * 5 + 4)) * 30 }   // here and there a lit window far off
    wall(-10, base, 10, top - base, "brick", "2e2420", 61, edges: 0, ao: 0.3); wall(w, base, 10, top - base, "brick", "2e2420", 62, edges: 0, ao: 0.3)
    box3(-14, top, w + 28, 6, 8, "1e1a18")
    var px: CGFloat = 20; var k = Int(w) % 97; while px < w - 20 { k += 1; if seeded(k) < 0.4 { box3(px, top + 6, 10 + CGFloat(seeded(k + 3)) * 20, 3 + CGFloat(seeded(k + 5)) * 5, 6, "1e1a18") }; px += 40 + CGFloat(seeded(k + 9)) * 60 } }   // the broken parapet along the roof

  func scavFloor(_ f: Int, _ sc: Scav, _ dk: Int) { let w = sc.width, y = scavY(f), b = scavY(f) + 5, h = FH
    var pal = WALLS[(dk + f * 2) % WALLS.count]
    if sc.place.id == "freighter" { pal = ("36424a", "concrete", 2) } else if ["hospital", "general", "vet", "dentist"].contains(sc.place.id) { pal = (f % 2 == 0 ? "4a5658" : "505a54", "plaster", 3) }   // a ship is steel; a ward is tiled to the dado
    wall(0, y, w, h, pal.1, pal.0, dk * 17 + f * 5)
    if sc.place.id == "freighter" { var sx: CGFloat = 90; while sx < w { q(sx, y + 5, 2, h - 5, "1c262c", 0.7); q(sx + 2, y + 5, 1, h - 5, "5a6a74", 0.25); var ry = y + 14; while ry < y + h - 4 { dot(sx - 4, ry, 1.1, "5a6a74", 0.7); dot(sx + 7, ry, 1.1, "5a6a74", 0.7); ry += 16 }; sx += 150 }   // plate seams and rivets, a rust line under each, a porthole now and then
      var px: CGFloat = 165; while px < w - 60 { dot(px, y + h * 0.62, 11, "1a2228"); dot(px, y + h * 0.62, 8, "0c141c"); dot(px - 2.5, y + h * 0.62 + 2.5, 2.4, "8aa0b0", 0.25); q(px - 1, y + h * 0.62 - 26, 2, 15, "6a3a20", 0.35); px += 300 } }
    if pal.2 == 3 { wall(0, b, w, 34, "tile", "5e6a70", dk + f, ao: 0.35); q(0, b + 34, w, 2, "000000", 0.4) }
    else if pal.2 != 2 { wall(0, b, w, 25, "boards", pal.2 == 0 ? "3a3028" : "2e3430", dk + f * 3, ao: 0.4); q(0, b + 25, w, 2, "000000", 0.4) }
    let fl = SKSpriteNode(texture: floorBandTex(sc.place.id == "freighter" ? "3a4248" : "4a3e32", ceil(w), sc.place.id != "freighter")); fl.anchorPoint = .zero; fl.position = CGPoint(x: 0, y: b); fl.size = CGSize(width: ceil(w), height: 8); pen.addChild(fl)   // the floor going back to the wall
    var x: CGFloat = 250 + CGFloat(seeded(dk + f * 7)) * 60; var kk = f * 7 + dk; var wins: [CGFloat] = []
    while x < w - 90 {
      if sc.ladders.enumerated().contains(where: { ($0.offset == f || $0.offset == f - 1) && abs($0.element - x) < ($0.offset == 0 ? SSPAN + 30 : 34) }) { x += 2 * SSPAN + 40 }
      let wx = x + 70 + CGFloat(seeded(kk + 40)) * 60; if wx < w - 40 { backWindow(wx, y + h * 0.48, 34, 28, kk); wins.append(wx); fx.wins.append((wx, f)); if game?.s.camp == "outbreak" && kk % 2 == 0 { for sgn in [1, -1] as [CGFloat] { let tp = tilt(wx, y + h * 0.48, 44, 3, "d8c040", 0.55 * sgn, 0.85); for st in 0..<5 { let sx = CGFloat(st) * 9 - 18; tilt(wx + sx * cos(0.55 * sgn), y + h * 0.48 + sx * sin(0.55 * sgn), 3.5, 3, "1a1a1c", 0.55 * sgn, 0.85) }; _ = tp } } }   // in the Outbreak, warning tape crossed over some of the windows
      q(x - 3, b + 66, 6, h - 71, "211a16"); q(x - 12, b, 8, 66, "000000", 0.15); q(x + 4, b, 8, 66, "000000", 0.15); box3(x - 4, b, 2, 66, 3, "32271f"); box3(x + 2, b, 2, 66, 3, "32271f"); box3(x - 5, b + 64, 10, 3, 4, "32271f"); q(x - 3.5, b + 1, 0.5, 62, "8a6e4c", 0.4)
      kk += 1; x += 250 + CGFloat(seeded(kk)) * 120 }
    var fx: CGFloat = 110 + CGFloat(seeded(dk + f)) * 60; var k = dk + f * 13
    while fx < w - 70 {
      let nearSpot = sc.spots.contains(where: { $0.floor == f && abs($0.x - (fx + 30)) < 68 })
      let nearLadder = sc.ladders.enumerated().contains(where: { ($0.offset == f || $0.offset == f - 1) && abs($0.element - (fx + 30)) < ($0.offset == 0 ? SSPAN + 50 : 54) })
      if nearSpot || nearLadder { k += 1; fx += 60; continue }
      if k % 3 == 1 && themed(sc.place.id, fx, b, k) { } else if seeded(k + 88) < 0.8 && dressItem(sc.place.id, fx + 30, b, k) { } else if seeded(k + 77) < 0.55 && themed(sc.place.id, fx, b, k) { } else { junk(Int(seeded(k) * 12), fx, b, k) }; k += 1; fx += 130 + CGFloat(seeded(k + 50)) * 150 }
    ceiling(f, sc, y + h - 4, w, dk)
    var dx: CGFloat = 160 + CGFloat(seeded(dk * 3 + f)) * 80; var dkk = dk * 5 + f * 11   // what hangs on the walls, by the kind of place
    while dx < w - 60 {
      let clear = !wins.contains(where: { abs($0 - dx) < 46 }) && !sc.ladders.enumerated().contains(where: { ($0.offset == f || $0.offset == f - 1) && abs($0.element - dx) < ($0.offset == 0 ? SSPAN + 30 : 30) })
      if clear { wallDeco(sc.place.id, dx, b, dkk) }
      dkk += 1; dx += 190 + CGFloat(seeded(dkk + 7)) * 160 }
    grime(f + dk, 0, y, w, h)
    if f == 0 { wall(0, y, w, 5, "concrete", "2a2622", dk + 5, edges: 0, ao: 0) } else { wall(0, y - 3, w, 8, "boards", "3a2c1e", dk + f * 9, edges: 0, ao: 0) }
    q(0, y + 4, w, 1, "000000", 0.5); q(0, b, w, 2.5, "3a2e22"); q(0, b + 2.5, w, 0.7, "000000", 0.35)   // skirting
    var rb: CGFloat = 40; var rk = dk + f * 23; while rb < w - 20 { rk += 1; for j in 0..<3 { let gx = rb + CGFloat(j) * 4 + CGFloat(seeded(rk + j)) * 6, gw = 1.5 + CGFloat(seeded(rk * 3 + j)) * 2.5, gh = 1.2 + CGFloat(seeded(rk + j * 5)) * 1.6; q(gx + 0.8, b, gw, 0.8, "000000", 0.5); q(gx, b, gw, gh, ["4a4440", "3a3430", "5a5048"][j]); q(gx, b + gh - 0.5, gw, 0.5, "8a8278", 0.6) }; rb += 70 + CGFloat(seeded(rk)) * 140 }   // grit and plaster crumbs along the wall
    if f < sc.floors - 1 { var jx: CGFloat = 23; while jx < w - 8 { q(jx - 3, y + h - 9, 6, 6, "2a1f15"); q(jx - 3, y + h - 9, 6, 1, "000000", 0.45); jx += 46 } }   // joist ends under the floor above
    if f > 0 { q(0, y - 3, w, 1, "000000", 0.4) } }

  // Something from the web game's dressing for this kind of place (DRESS_SETS), standing on the floor, or hung from the ceiling
  func dressItem(_ id: String, _ x: CGFloat, _ b: CGFloat, _ k: Int) -> Bool { let set = (DRESS_SETS[id] ?? DRESS_SETS["flats"] ?? []) + (MORE_DRESS[id] ?? []); guard !set.isEmpty else { return false }
    let nm = "dress_" + set[Int(seeded(k * 7 + 3) * Double(set.count)) % set.count], ks = roomK(nm); guard let info = PROPS[nm] ?? MORE_PROPS[nm] else { return false }
    if info.kind == 2 { return prop(nm, x, b + 136 * ks, ks) != nil && junkAlso(id, x, b, k) }
    return prop(nm, x, b, ks, flip: k % 3 == 0) != nil }
  func junkAlso(_ id: String, _ x: CGFloat, _ b: CGFloat, _ k: Int) -> Bool { if !themed(id, x - 30, b, k) { junk(Int(seeded(k) * 12), x - 30, b, k) }; return true }   // a lamp or a web overhead, and something on the floor under it
  // Under each ceiling: a duct or a run of pipe, cables come loose and hanging in loops, dead strip lights, one tube dangling.
  func ceiling(_ f: Int, _ sc: Scav, _ top: CGFloat, _ w: CGFloat, _ dk: Int) { guard extraOn("ceiling") else { return }; let r = seeded(dk * 13 + f * 5)
    if r < 0.45 { q(0, top - 15, w, 4, "000000", 0.25); cyl(0, top - 12, w, 9, "4a4e52", vertical: false); var jx: CGFloat = 40; while jx < w { cyl(jx, top - 13.5, 4, 12, "3a3e42"); jx += 120 } }   // a round duct, its collars, a shadow on the wall under it
    else if r < 0.8 { for (k, c) in ["5a4030", "3e4a52"].enumerated() { let py = top - 6 - CGFloat(k) * 6; q(0, py - 2.5, w, 2, "000000", 0.22); cyl(0, py, w, 3.4, c, vertical: false) }; var bx: CGFloat = 70; while bx < w { q(bx, top - 14, 1.5, 12, "2a2622"); bx += 160 } }
    var cx: CGFloat = 120 + CGFloat(seeded(dk + f * 3)) * 200; var k = dk + f * 17
    while cx < w - 80 {
      if seeded(k) < 0.5 { let span = 60 + CGFloat(seeded(k + 1)) * 70, sag = 10 + CGFloat(seeded(k + 2)) * 16, p = CGMutablePath(); p.move(to: CGPoint(x: cx, y: top - 2)); p.addQuadCurve(to: CGPoint(x: cx + span, y: top - 2), control: CGPoint(x: cx + span / 2, y: top - 2 - sag * 2))
        let c = SKShapeNode(path: p); c.strokeColor = hex("15130f"); c.lineWidth = 1.2; c.fillColor = .clear; pen.addChild(c) }
      else { soft(cx, top - 12, 54, 10, .black, 0.3); q(cx - 18, top - 2, 1, 2, "2a2622"); q(cx + 17, top - 2, 1, 2, "2a2622"); box3(cx - 22, top - 6, 44, 4, 3, "5a5e62"); cyl(cx - 20, top - 8, 40, 2.4, "c8ccc0", vertical: false).alpha = 0.5; if seeded(k + 3) < 0.5 { tilt(cx + 10, top - 14, 1.6, 22, "c8ccc0", 1.1, 0.55); q(cx + 19, top - 7, 1, 3, "2a2622") } }
      k += 1; cx += 220 + CGFloat(seeded(k + 9)) * 200 } }

  // On the wall, above head height: a pegboard of tools in the trade places, aisle signs in the shops, a red cross where the sick were seen,
  // a notice board where people gathered; anywhere, an extinguisher or a dead exit sign.
  func wallDeco(_ id: String, _ x: CGFloat, _ b: CGFloat, _ k: Int) { guard extraOn("walldeco") else { return };
    let kinds = (DECO_SETS[id] ?? ["stain", "peel", "frame", "soot", "poster"]).filter { $0 != "window" && $0 != "breach" }   // the web game's paintings of what is on the walls of this kind of place
    if !kinds.isEmpty && seeded(k * 5 + 1) < 0.8 { let t = kinds[Int(seeded(k * 3 + 2) * Double(kinds.count)) % kinds.count]; if prop("deco_" + t + "\(k % 3)", x, b, roomK("deco_" + t + "\(k % 3)")) != nil { if seeded(k + 9) < 0.5 { _ = prop("deco_litter\(k % 3)", x + 40, b, HERO_K) }; return } }
    let tools = ["hardware", "garage", "scrapyard", "construction", "depot", "firehouse", "substation", "powerplant", "printworks", "freighter"], shops = ["market", "toyshop", "pawn", "bakery", "barber", "gunshop", "cannery", "arcade", "coldstore"]
    let sick = ["pharmacy", "hospital", "general", "vet", "dentist"], halls = ["school", "library", "church", "postoffice", "museum", "station", "police", "jail", "bank"]
    let r = seeded(k * 7 + 3)
    if tools.contains(id) && r < 0.6 {
      q(x - 26, b + 46, 52, 30, "6a5a44"); q(x - 26, b + 46, 52, 1, "000000", 0.5); for py in 0..<5 { for px in 0..<9 { q(x - 23 + CGFloat(px) * 5.6, b + 49 + CGFloat(py) * 5.6, 0.9, 0.9, "2a2016", 0.8) } }
      q(x - 20, b + 54, 2, 16, "8a6a44"); q(x - 23, b + 68, 8, 4, "6a6e74")   // hammer
      tilt(x - 8, b + 62, 1.6, 18, "8a8e94", 0.25); q(x - 11, b + 54, 4, 5, "a83a2a")   // screwdriver
      poly([(x + 2, b + 70), (x + 14, b + 70), (x + 13, b + 52), (x + 3, b + 56)], "9a9ea4"); q(x + 12, b + 66, 4, 6, "5a3a22")   // saw
      dot(x + 20, b + 64, 4, "3a3c40"); dot(x + 20, b + 64, 2.2, "6a6a5a")   // a coil of wire
    } else if shops.contains(id) && r < 0.7 {
      q(x - 0.5, b + 70, 1, 12, "2a2622"); q(x - 22, b + 60, 44, 11, "2a4a6a"); q(x - 22, b + 60, 44, 1, "000000", 0.5)
      let l = SKLabelNode(fontNamed: "AvenirNext-DemiBold"); l.text = "AISLE \(1 + k % 9)"; l.fontSize = 7; l.fontColor = hex("e8e0c8"); l.verticalAlignmentMode = .center; l.position = CGPoint(x: x, y: b + 65.5); pen.addChild(l)
      if r < 0.3 { tilt(x + 18, b + 58, 8, 1, "2a2622", 0.9) }   // hanging by one wire
    } else if sick.contains(id) && r < 0.7 {
      q(x - 11, b + 50, 22, 22, "d8d4c8"); q(x - 3, b + 53, 6, 16, "b83a2a"); q(x - 8, b + 58, 16, 6, "b83a2a"); q(x - 11, b + 50, 22, 1, "000000", 0.4)
      q(x + 18, b + 46, 12, 18, "c8c2b4"); for l in 0..<5 { q(x + 20, b + 49 + CGFloat(l) * 3, 8, 0.8, "5a5a5a") }   // a chart on a clip
    } else if halls.contains(id) && r < 0.7 {
      q(x - 24, b + 44, 48, 30, "5a3a22"); q(x - 22, b + 46, 44, 26, "8a6a44")
      for n in 0..<5 { let nx = x - 19 + CGFloat(n) * 8.5 + CGFloat(seeded(k + n)) * 3, ny = b + 49 + CGFloat(seeded(k * 3 + n)) * 12; tilt(nx + 3, ny + 5, 7, 9, ["e8e0c8", "e8d890", "c8d8e0"][n % 3], CGFloat(seeded(n + k) - 0.5) * 0.3); dot(nx + 3, ny + 9, 0.9, "a83a2a") }
    } else if r < 0.5 {
      hung(x - 4, b + 16, 8, 20, 3); cyl(x - 4, b + 16, 8, 20, "a8281e"); q(x - 4, b + 33, 8, 3, "1a1a1a"); q(x - 1, b + 36, 2, 3, "1a1a1a"); tilt(x + 5, b + 31, 1.2, 8, "1a1a1a", -0.5); q(x - 1, b + 20, 1.2, 12, "ffffff", 0.2)   // an extinguisher on its bracket
      q(x - 6, b + 14, 12, 2, "4a4e52")
    } else {
      q(x - 12, b + 66, 24, 9, "1e3a26"); let l = SKLabelNode(fontNamed: "AvenirNext-Bold"); l.text = "EXIT"; l.fontSize = 6.5; l.fontColor = hex("4a7a52"); l.verticalAlignmentMode = .center; l.position = CGPoint(x: x, y: b + 70.5); pen.addChild(l)
    } }

  // What only this kind of place would have in it: beds and a drip stand in the hospital, desks and a blackboard in the school, pews and a
  // coloured window in the church, high shelves of books in the library, gondolas of tins in the shops, kennels at the pound, lockers and
  // sandbags at the military post. Returns false where the place has nothing of its own.
  func themed(_ id: String, _ x: CGFloat, _ b: CGFloat, _ k: Int) -> Bool {
    var shelf = ""; if ["market", "pharmacy", "cannery", "coldstore"].contains(id) { shelf = "prop_storeshelf" } else if ["library", "museum", "printworks", "postoffice"].contains(id) { shelf = "prop_bookcase" } else if ["hardware", "garage", "scrapyard", "construction"].contains(id) { shelf = "prop_garshelf" }
    if shelf != "" && k % 2 == 0, prop(shelf, x + 36, b, roomK(shelf)) != nil { return true }   // every other one the web game's painting of the shelving; the rest drawn here
    let keep = pen, grown = drawnBigger(x, b, in: keep, by: BED_PLACES[id] ?? 1.15); pen = grown; defer { pen = keep }   // what is drawn here was measured for the smaller rooms: set against the people now
    switch id {
    case "hospital", "general", "vet", "dentist":
      cyl(x, b, 3, 18, "8a8e94"); cyl(x + 54, b, 3, 22, "8a8e94"); cyl(x, b + 16, 57, 3, "8a8e94", vertical: false); for wh in [x + 1.5, x + 55.5] { dot(wh, b + 1.6, 1.8, "2a2c30") }; cloth(rr(x + 2, b + 19, 53, 6, "c8d0d4", 2), "fabric", "c8d0d4", k); rr(x + 4, b + 24, 14, 5, "e8ecee", 2); cyl(x + 54, b + 22, 3, 10, "8a8e94")
      cyl(x + 69.5, b, 2, 52, "a8acb0"); cyl(x + 64, b, 14, 2, "a8acb0", vertical: false); rr(x + 66, b + 40, 9, 12, "c8e0e8", 2, "6a8a94"); tilt(x + 72, b + 30, 0.8, 22, "c8e0e8", 0.4, 0.6); return true
    case "school":
      for d in 0..<2 { let dx = x + CGFloat(d) * 34; standShadow(dx + 12, b, 26, 18); cyl(dx, b, 2.4, 16, "5a5e64"); cyl(dx + 22, b, 2.4, 16, "5a5e64"); woodPanel(dx - 1, b + 16, 26, 3, "8a6a44", k + d); q(dx + 4, b + 19, 8, 1.4, "e8e0c8") }
      hung(x + 6, b + 42, 70, 34); q(x + 6, b + 42, 70, 34, "3a2a1a"); q(x + 9, b + 45, 64, 28, "1e3026"); soft(x + 30, b + 52, 40, 14, hex("c8d0c8"), 0.08); for w in 0..<3 { tilt(x + 22 + CGFloat(w) * 16, b + 62 - CGFloat(w) * 5, 12, 0.8, "c8d0c8", 0.05, 0.6) }; q(x + 9, b + 44, 64, 1.5, "8a6a44"); return true
    case "church":
      for p in 0..<2 { let px = x + CGFloat(p) * 40; woodPanel(px, b + 10, 34, 3, "4a3422", k + p); woodPanel(px, b + 13, 3, 22, "4a3422", k + p + 3); q(px + 2, b, 2, 10, "3a2a1a"); q(px + 30, b, 2, 10, "3a2a1a") }
      let wx = x + 40, wy = b + 46; q(wx - 12, wy, 24, 30, "1a1410"); for r in 0..<3 { for c in 0..<2 { q(wx - 10 + CGFloat(c) * 10, wy + 2 + CGFloat(r) * 9, 9, 8, ["7a2a3a", "2a4a7a", "8a7a2a", "2a6a4a"][(r + c + k) % 4], 0.8) } }
      let gl = SKSpriteNode(texture: softTex); gl.size = CGSize(width: 50, height: 60); gl.color = hex("c8a8ff"); gl.colorBlendFactor = 1; gl.blendMode = .add; gl.alpha = 0.18; gl.position = CGPoint(x: wx, y: wy + 14); pen.addChild(gl); return true
    case "library", "museum", "printworks", "postoffice":
      standShadow(x + 28, b, 58, 78); q(x, b, 56, 76, "241d16"); box3(x - 1, b, 3, 78, 4, "5a4630"); box3(x + 54, b, 3, 78, 4, "5a4630"); box3(x - 2, b + 77, 60, 2.5, 6, "5a4630")
      for sh in 0..<5 { let sy = b + 1 + CGFloat(sh) * 15; q(x, sy, 56, 2.5, "6a5238"); var bx = x + 2; var j = 0; while bx < x + 52 { let bw = 2.5 + CGFloat(seeded(k + sh * 13 + j)) * 2.5, bh = 8 + CGFloat(seeded(k * 3 + j + sh)) * 4; if seeded(k + j * 7 + sh) > 0.18 { q(bx, sy + 2.5, bw, bh, ["6a3a2e", "3a4a5a", "4a5a3a", "7a6a4a", "5a3a4a"][(j + sh) % 5]); q(bx, sy + 2.5 + bh * 0.7, bw, 0.6, "d8c890", 0.45); q(bx + bw - 0.5, sy + 2.5, 0.5, bh, "000000", 0.35) }; bx += bw + 0.6; j += 1 } }
      for f in 0..<4 { tilt(x + 66 + CGFloat(f) * 7, b + 1.5, 7, 2.5, ["6a3a2e", "3a4a5a", "e8e0c8"][f % 3], CGFloat(seeded(f + k)) * 2) }; return true
    case "market", "pharmacy", "cannery", "coldstore":
      standShadow(x + 32, b, 64, 50); q(x, b, 64, 50, "3a3e44"); for sh in 0..<3 { let sy = b + 4 + CGFloat(sh) * 15; q(x, sy + 13, 64, 2, "000000", 0.3); box3(x, sy, 64, 2, 5, "8a8e94"); for c in 0..<7 where seeded(k + sh * 9 + c) > 0.55 { cyl(x + 3 + CGFloat(c) * 8.5, sy + 2, 6, 8, ["a85a44", "8a8a6a", "5a7a9a", "c8a860"][(c + sh) % 4]); q(x + 3 + CGFloat(c) * 8.5, sy + 5, 6, 2, "e8e0c8", 0.5) } }
      q(x + 2, b + 50, 60, 6, "a83a2a"); for t in 0..<3 { tilt(x + 76 + CGFloat(t) * 6, b + 2, 5, 6, "a85a44", CGFloat(t)) }; return true
    case "flats" where k % 2 == 0:   // the fire went through here: soot up the wall in a plume, a charred beam down, a heap of black ash, a chair burnt to its frame
      soft(x + 34, b + 46, 90, 80, .black, 0.55); soft(x + 34, b + 20, 60, 30, hex("1a1008"), 0.5); tilt(x + 30, b + 8, 70, 5, "1a1410", 0.32); for k2 in 0..<5 { q(x + 4 + CGFloat(k2) * 12, b + 5 + CGFloat(k2 % 2) * 7, 2, 1.2, "c85a2a", 0.35) }
      poly([(x + 52, b), (x + 76, b), (x + 64, b + 7)], "2a2622"); for k2 in 0..<3 { dot(x + 58 + CGFloat(k2) * 5, b + 3, 1.2, "6a6460", 0.6) }
      q(x + 80, b, 2, 16, "1a1410"); q(x + 94, b, 2, 16, "1a1410"); q(x + 80, b + 12, 16, 2, "1a1410"); q(x + 94, b + 12, 2, 14, "1a1410"); return true
    case "kennel":
      for c in 0..<2 { let cx = x + CGFloat(c) * 40; standShadow(cx + 17, b, 34, 30); q(cx, b, 34, 30, "141418"); q(cx + 2, b + 2, 30, 1.5, "5a4a30", 0.6); for bar in 0..<7 { cyl(cx + 1.5 + CGFloat(bar) * 5, b, 2, 30, "6a6e74") }; cyl(cx, b + 29, 34, 2.4, "6a6e74", vertical: false) }; tilt(x + 90, b + 2, 12, 5, "8a8e94", 0.1); return true
    case "diner", "tavern", "brewery":   // a counter with stools along it, bottles on the shelf behind, nobody serving
      standShadow(x + 36, b, 74, 28); box3(x, b, 72, 26, 6, "5a3e2a"); q(x, b + 24, 72, 2, "8a6a44"); q(x + 2, b + 10, 68, 1.2, "000000", 0.3); q(x, b + 50, 72, 2.5, "4a3422"); for k2 in 0..<7 where seeded(k + k2 * 3) > 0.3 { let bx = x + 4 + CGFloat(k2) * 10; cyl(bx, b + 52.5, 4, 9, ["3a5a3a", "6a3a2a", "8a7a4a", "2a3a5a"][k2 % 4]); q(bx + 1.2, b + 61.5, 1.6, 3, "1a1410") }
      for s in 0..<3 { let sx = x + 10 + CGFloat(s) * 24; cyl(sx + 3, b, 1.6, 15, "8a8e94"); dot(sx + 3.8, b + 16, 5, "8a2a26"); q(sx - 1, b + 15, 9.6, 1.4, "5a1a16") }; return true
    case "garage", "scrapyard", "depot", "construction":   // a stack of old tyres, an oil drum, a jack left under nothing
      standShadow(x + 16, b, 34, 40); for t in 0..<4 { let ty = b + CGFloat(t) * 9; rr(x, ty, 32, 9, "1a1a1c", 4, "0a0a0a"); q(x + 4, ty + 3.5, 24, 2, "2a2a2e") }
      standShadow(x + 52, b, 22, 30); cyl(x + 42, b, 20, 30, "2a4a6a"); q(x + 42, b + 10, 20, 1.4, "1a2a3a"); q(x + 42, b + 20, 20, 1.4, "1a2a3a"); soft(x + 52, b + 1, 30, 4, hex("0a0806"), 0.7)
      q(x + 70, b, 18, 3, "a83a2a"); tilt(x + 80, b + 6, 14, 2, "a83a2a", 0.5); return true
    case "laundry":   // a row of front-loading machines, one door hanging open, a basket of clothes nobody came for
      for m in 0..<3 { let mx = x + CGFloat(m) * 25; standShadow(mx + 12, b, 24, 30); box3(mx, b, 23, 30, 5, "c8ccd0"); q(mx + 1, b + 26, 21, 3, "8a8e94"); let dr = SKShapeNode(circleOfRadius: 7); dr.position = CGPoint(x: mx + 11.5, y: b + 13); dr.fillColor = hex("2a3a44"); dr.strokeColor = hex("6a6e72"); dr.lineWidth = 1.6; pen.addChild(dr); if m == 1 { dot(mx + 18, b + 13, 6, "3a3e42", 0.8) } else { dot(mx + 9.5, b + 15, 1.6, "8ab0c8", 0.5) } }
      rr(x + 80, b, 18, 10, "8a6a44", 3); for c in 0..<3 { dot(x + 84 + CGFloat(c) * 5, b + 10, 2.6, ["6a3a5a", "3a5a6a", "8a7a5a"][c]) }; return true
    case "barber":   // the chair, the mirror over it gone dark and cracked, the striped pole by the door
      standShadow(x + 20, b, 34, 30); cyl(x + 18, b, 4, 10, "8a8e94"); rr(x + 6, b + 10, 28, 6, "6a1a1a", 2); rr(x + 8, b + 16, 6, 22, "6a1a1a", 2); q(x + 4, b + 18, 30, 2, "8a8e94"); q(x + 30, b + 6, 2, 6, "8a8e94")
      q(x - 2, b + 44, 44, 30, "1a1e22"); q(x - 3, b + 43, 46, 1.5, "8a8e94"); q(x - 3, b + 74, 46, 1.5, "8a8e94"); tilt(x + 20, b + 60, 30, 0.7, "8a9aa8", 0.7, 0.5); tilt(x + 14, b + 56, 18, 0.7, "8a9aa8", -0.4, 0.5)
      cyl(x + 62, b + 30, 6, 30, "e8e4dc"); for st in 0..<4 { tilt(x + 65, b + 34 + CGFloat(st) * 7, 7, 2, st % 2 == 0 ? "c83a2a" : "2a4a8a", 0.5) }; dot(x + 65, b + 61, 3.2, "c8ccd0"); return true
    case "bank", "exchange", "pawn":   // a counter behind bars, and a round vault door standing open on an empty vault
      standShadow(x + 24, b, 50, 30); box3(x, b, 48, 28, 6, "4a3a2a"); q(x, b + 26, 48, 2.4, "6a5238"); for bar in 0..<7 { cyl(x + 2 + CGFloat(bar) * 7, b + 28, 1.6, 26, "8a8e94") }; q(x, b + 54, 48, 2, "6a6e72")
      let vx = x + 76, vy = b + 30; let vd = SKShapeNode(circleOfRadius: 22); vd.position = CGPoint(x: vx, y: vy); vd.fillColor = hex("0a0a0c"); vd.strokeColor = hex("5a5e64"); vd.lineWidth = 3; pen.addChild(vd)
      let door = SKShapeNode(ellipseOf: CGSize(width: 12, height: 44)); door.position = CGPoint(x: vx + 26, y: vy); door.fillColor = hex("7a7e84"); door.strokeColor = hex("3a3e44"); door.lineWidth = 1.2; pen.addChild(door); dot(vx + 26, vy, 3, "c8ccd0"); for c in 0..<4 { dot(vx - 14 + CGFloat(c) * 7 + CGFloat(seeded(c + k)) * 3, b + 1.2, 1.3, "c8a040", 0.8) }; return true
    case "gym":   // a weight bench with the bar still racked, dumbbells on their stand, a punchbag hanging still
      standShadow(x + 22, b, 46, 24); q(x + 4, b, 3, 12, "3a3a3e"); q(x + 36, b, 3, 12, "3a3a3e"); rr(x + 2, b + 12, 40, 5, "1a1a1e", 2); q(x + 6, b + 17, 2, 18, "5a5e64"); q(x + 34, b + 17, 2, 18, "5a5e64"); cyl(x - 6, b + 33, 56, 2, "a8acb0", vertical: false); for px in [x - 4, x + 44] { rr(px - 2, b + 26, 4, 16, "2a2a2e", 1.5) }
      box3(x + 54, b, 26, 14, 4, "3a3a3e"); for d in 0..<3 { let dx = x + 57 + CGFloat(d) * 8; q(dx, b + 15, 6, 2, "5a5e64"); dot(dx, b + 16, 2.2, "2a2a2e"); dot(dx + 6, b + 16, 2.2, "2a2a2e") }
      q(x + 92, b + 74, 1.2, 14, "5a5e64"); rr(x + 86, b + 28, 13, 46, "6a2a1e", 5); q(x + 86, b + 50, 13, 1.4, "3a1410"); return true
    case "cinema", "arcade", "funfair":   // two dead game cabinets, screens dark, and a strip of torn tickets on the floor
      for c in 0..<2 { let cx = x + CGFloat(c) * 30; standShadow(cx + 12, b, 26, 50); poly([(cx, b), (cx + 24, b), (cx + 24, b + 52), (cx + 18, b + 58), (cx, b + 58)], ["2a2a5a", "5a1a3a"][c]); q(cx + 3, b + 32, 18, 16, "0a0c10"); q(cx + 4, b + 33, 16, 14, "1a2a3a", 0.4); q(cx + 2, b + 24, 20, 6, "1a1a1e"); dot(cx + 8, b + 27, 1.8, "c83a2a"); dot(cx + 15, b + 27, 1.8, "3a8a3a"); q(cx + 2, b + 50, 20, 6, ["c8a040", "40a0c8"][c], 0.7) }
      for t in 0..<5 { tilt(x + 64 + CGFloat(t) * 5, b + 1.5, 6, 2.4, "c84a3a", CGFloat(seeded(t + k)) * 1.2 - 0.6, 0.8) }; return true
    case "bakery", "dairy":   // the big oven, cold, its door down; a rack of empty trays; flour spilt on the floor
      standShadow(x + 22, b, 46, 50); box3(x, b, 44, 50, 6, "6a6e72"); q(x + 4, b + 20, 36, 20, "1a1a1c"); q(x + 4, b + 40, 36, 2, "8a8e94"); q(x + 4, b + 16, 36, 4, "5a5e64"); dot(x + 8, b + 46, 1.6, "c8ccd0"); dot(x + 14, b + 46, 1.6, "c8ccd0")
      for tr in 0..<5 { q(x + 54, b + 6 + CGFloat(tr) * 10, 26, 1.6, "a8acb0") }; q(x + 54, b, 1.6, 54, "8a8e94"); q(x + 78, b, 1.6, 54, "8a8e94")
      soft(x + 30, b + 1, 50, 5, hex("e8e4dc"), 0.35); return true
    case "farm", "greenhouse":   // a long planter of dead stalks, a watering can, a sack of feed slumped against it
      standShadow(x + 36, b, 74, 20); box3(x, b, 72, 16, 5, "5a3e2a"); q(x + 2, b + 14, 68, 2, "2a1e14"); for st in 0..<9 { let sx = x + 6 + CGFloat(st) * 7.5; tilt(sx, b + 22, 0.9, 14, "6a5a3a", CGFloat(seeded(st + k)) * 0.6 - 0.3); tilt(sx + 2, b + 27, 4, 1.2, "7a6a44", CGFloat(seeded(st * 3)) * 1.4 - 0.7, 0.8) }
      cyl(x + 80, b, 12, 12, "4a6a4a"); tilt(x + 95, b + 9, 10, 1.6, "4a6a4a", 0.5); poly([(x + 104, b), (x + 120, b), (x + 118, b + 20), (x + 108, b + 22)], "a89068"); return true
    case "firehouse":   // a hose reel on the wall, helmets and coats on their hooks, boots stood ready under them
      let hx = x + 18, hy = b + 50; let reel = SKShapeNode(circleOfRadius: 15); reel.position = CGPoint(x: hx, y: hy); reel.fillColor = hex("a83a2a"); reel.strokeColor = hex("5a1a14"); reel.lineWidth = 2; pen.addChild(reel); let core = SKShapeNode(circleOfRadius: 7); core.position = reel.position; core.fillColor = hex("c8b890"); core.strokeColor = hex("8a7a5a"); core.lineWidth = 3; pen.addChild(core); dot(hx, hy, 2, "5a5e64")
      for h in 0..<3 { let kx = x + 48 + CGFloat(h) * 16; dot(kx, b + 64, 1.4, "8a8e94"); rr(kx - 6, b + 30, 12, 32, "3a3022", 3); q(kx - 6, b + 38, 12, 1.6, "c8c040"); poly([(kx - 7, b + 62), (kx + 7, b + 62), (kx + 5, b + 70), (kx - 5, b + 70)], "c8a040"); q(kx - 5, b, 4, 10, "1a1a1c"); q(kx + 1, b, 4, 10, "1a1a1c") }; return true
    case "waterworks", "powerplant", "substation":   // big pipes along the wall with a wheel valve, a gauge with its needle on nothing, a panel of dead lamps
      cyl(x - 10, b + 8, 110, 10, "5a6a5a", vertical: false); cyl(x + 20, b + 18, 10, 60, "5a6a5a"); let wv = SKShapeNode(circleOfRadius: 8); wv.position = CGPoint(x: x + 25, y: b + 46); wv.fillColor = .clear; wv.strokeColor = hex("a83a2a"); wv.lineWidth = 2.4; pen.addChild(wv); q(x + 17, b + 45, 16, 2, "a83a2a"); q(x + 24, b + 38, 2, 16, "a83a2a")
      let gg = SKShapeNode(circleOfRadius: 7); gg.position = CGPoint(x: x + 50, y: b + 40); gg.fillColor = hex("e8e4dc"); gg.strokeColor = hex("3a3e44"); gg.lineWidth = 2; pen.addChild(gg); tilt(x + 48, b + 39, 6, 0.9, "1a1a1c", 2.4)
      box3(x + 66, b + 20, 28, 40, 4, "4a5248"); for l in 0..<6 { dot(x + 72 + CGFloat(l % 3) * 8, b + 50 - CGFloat(l / 3) * 9, 2, "2a1a1a") }; return true
    case "motel":   // a bed with the cover thrown back, a television on the chest of drawers, a framed print of a beach crooked over it
      standShadow(x + 26, b, 54, 20); box3(x, b, 52, 14, 5, "5a4630"); rr(x + 1, b + 14, 50, 6, "c8c0b0", 2); poly([(x + 20, b + 20), (x + 50, b + 20), (x + 48, b + 14), (x + 26, b + 13)], "6a3a4a"); rr(x - 2, b + 14, 10, 18, "5a4630", 2)
      box3(x + 64, b, 28, 26, 4, "6a5238"); q(x + 64, b + 13, 28, 1, "3a2a1a"); rr(x + 68, b + 26, 20, 16, "1a1a1e", 2); q(x + 70, b + 28, 16, 12, "2a3a44", 0.6); tilt(x + 78, b + 56, 20, 14, "3a2a1a", 0.08); tilt(x + 78, b + 56, 17, 11, "6a9ab8", 0.08); tilt(x + 78, b + 52, 17, 4, "c8b890", 0.08); return true
    case "gunshop":   // the rack on the wall, emptied, the outlines of what hung there, a glass counter smashed in
      q(x, b + 40, 60, 34, "3a2e22"); for r in 0..<3 { let ry = b + 46 + CGFloat(r) * 10; q(x + 2, ry, 56, 1.4, "5a4630"); for p in 0..<4 { q(x + 6 + CGFloat(p) * 14, ry + 1.4, 1.4, 3, "8a8e94") }; q(x + 8, ry + 3.5, 44, 2.6, "2a2018", 0.8) }
      standShadow(x + 80, b, 40, 26); box3(x + 62, b, 38, 24, 5, "3a3e44"); q(x + 63, b + 14, 36, 8, "8ab0c8", 0.25); for s in 0..<5 { tilt(x + 66 + CGFloat(s) * 7, b + 2, 4, 1.6, "c8dce8", CGFloat(seeded(s + k)) * 3, 0.7) }; return true
    case "toyshop":   // a shelf of toys nobody bought, a rocking horse, a ball gone under the counter
      standShadow(x + 28, b, 58, 60); q(x, b, 56, 60, "241d16"); for s in 0..<3 { let sy = b + 1 + CGFloat(s) * 20; q(x, sy, 56, 2.5, "6a5238"); for t in 0..<4 where seeded(k + s * 5 + t) > 0.3 { let tx = x + 4 + CGFloat(t) * 13; if (s + t) % 2 == 0 { rr(tx, sy + 2.5, 9, 10, ["c83a2a", "3a6ac8", "e0b860", "5aa05a"][(s + t) % 4], 2) } else { dot(tx + 4.5, sy + 7, 4.5, ["e0b860", "c85a8a", "6ac8c8"][(s + t) % 3]); dot(tx + 4.5, sy + 13, 2.6, "c8a878") } } }
      let hx = x + 78; poly([(hx - 14, b + 2), (hx + 14, b + 2), (hx + 10, b), (hx - 10, b)], "8a4a2a"); q(hx - 9, b + 2, 2, 12, "8a4a2a"); q(hx + 7, b + 2, 2, 12, "8a4a2a"); rr(hx - 12, b + 14, 22, 9, "e8dcc8", 4); rr(hx + 6, b + 20, 8, 12, "e8dcc8", 3); q(hx - 12, b + 20, 4, 6, "6a3a2a"); dot(x + 100, b + 4, 4, "c83a2a"); return true
    case "boathouse", "freighter", "lighthouse":   // a life ring on the wall, oars stood in the corner, a coil of rope on the boards
      let lr = SKShapeNode(circleOfRadius: 11); lr.position = CGPoint(x: x + 16, y: b + 50); lr.fillColor = .clear; lr.strokeColor = hex("e05a2a"); lr.lineWidth = 6; pen.addChild(lr); for a in 0..<4 { let an = CGFloat(a) * .pi / 2 + 0.4; tilt(x + 16 + cos(an) * 11, b + 50 + sin(an) * 11, 4, 6.4, "e8e4dc", an) }
      for o in 0..<2 { tilt(x + 44 + CGFloat(o) * 6, b + 34, 3, 66, "8a6a44", 0.12 + CGFloat(o) * 0.08); tilt(x + 49 + CGFloat(o) * 6, b + 64, 7, 16, "8a6a44", 0.12 + CGFloat(o) * 0.08) }
      for r in 0..<3 { let rc = SKShapeNode(ellipseOf: CGSize(width: 26 - CGFloat(r) * 6, height: 7 - CGFloat(r) * 1.5)); rc.position = CGPoint(x: x + 80, y: b + 3 + CGFloat(r) * 1.5); rc.fillColor = .clear; rc.strokeColor = hex("b89a68"); rc.lineWidth = 2.2; pen.addChild(rc) }; return true
    case "radiostation", "observatory", "tower":   // a desk of dials and faders, a microphone on its arm, a sign over it that once lit up
      standShadow(x + 34, b, 70, 30); q(x + 4, b, 3, 24, "2a2a2e"); q(x + 62, b, 3, 24, "2a2a2e"); poly([(x, b + 24), (x + 68, b + 24), (x + 64, b + 34), (x + 4, b + 34)], "3a3e44"); for f in 0..<8 { let fx = x + 8 + CGFloat(f) * 7; q(fx, b + 26, 1, 6, "1a1a1c"); q(fx - 1.5, b + 27 + CGFloat(seeded(f + k)) * 4, 4, 1.6, "c8ccd0") }
      q(x + 70, b + 24, 1.6, 26, "5a5e64"); tilt(x + 62, b + 52, 18, 1.6, "5a5e64", -0.3); rr(x + 50, b + 50, 6, 9, "2a2a2e", 3)
      rr(x + 10, b + 62, 46, 12, "2a1a1a", 3); q(x + 14, b + 66, 38, 4, "6a2a2a", 0.8); return true
    case "station":   // a long bench for waiting, the departures board above it gone dark, a suitcase nobody came back for
      standShadow(x + 32, b, 64, 16); q(x + 4, b, 3, 10, "3a3a3e"); q(x + 56, b, 3, 10, "3a3a3e"); for s in 0..<3 { q(x, b + 10 + CGFloat(s) * 2.6, 64, 1.8, "6a5238") }; for s in 0..<3 { q(x, b + 20 + CGFloat(s) * 3, 64, 2, "6a5238") }
      q(x + 2, b + 56, 70, 22, "0e1012"); q(x + 1, b + 55, 72, 1.5, "3a3e44"); for l in 0..<4 { q(x + 6, b + 60 + CGFloat(l) * 4.5, 40, 2, "3a3a24", 0.6); q(x + 52, b + 60 + CGFloat(l) * 4.5, 14, 2, "3a3a24", 0.6) }; q(x + 36, b + 78, 2, 10, "3a3e44")
      box3(x + 76, b, 22, 15, 4, "6a3a2a"); q(x + 84, b + 15, 6, 3, "2a1a14"); return true
    case "hardware":   // a pegboard of hooks with nearly nothing left on them, paint tins stacked, a spool of chain
      q(x, b + 30, 56, 40, "8a7a5a"); for r in 0..<4 { for c in 0..<7 { dot(x + 4 + CGFloat(c) * 8, b + 34 + CGFloat(r) * 9, 0.7, "3a3022") } }; for hk in 0..<5 { q(x + 6 + CGFloat(hk) * 11, b + 58, 1, 5, "8a8e94") }; tilt(x + 19, b + 52, 2, 12, "a83a2a", 0); q(x + 15, b + 44, 9, 3, "5a5e64")
      for t in 0..<5 { let tx = x + 62 + CGFloat(t % 3) * 11 + (t >= 3 ? 5 : 0), ty = b + (t >= 3 ? 12 : 0); cyl(tx, ty, 10, 12, ["c8c8c0", "6a9ab8", "c86a3a"][t % 3]); q(tx, ty + 9, 10, 1.4, "8a8e94") }
      let sp = SKShapeNode(circleOfRadius: 9); sp.position = CGPoint(x: x + 106, y: b + 9); sp.fillColor = hex("5a4630"); sp.strokeColor = hex("6a6e72"); sp.lineWidth = 4; pen.addChild(sp); return true
    case "military", "bunker", "police", "jail":
      standShadow(x + 22, b, 46, 60); for l in 0..<3 { let lx = x + CGFloat(l) * 15; box3(lx, b, 14, 60, 6, "4a5244"); q(lx + 1, b + 1, 12, 58, "5a6254", 0.5); for v in 0..<3 { q(lx + 3, b + 46 + CGFloat(v) * 3, 8, 1, "2a3224") }; q(lx + 10, b + 30, 1.5, 6, "c8ccce") }
      for r in 0..<2 { for c in 0..<(3 - r) { rr(x + 52 + CGFloat(c) * 12 + CGFloat(r) * 6, b + CGFloat(r) * 7, 13, 8, "6a6448", 3, "2a2418"); q(x + 54 + CGFloat(c) * 12 + CGFloat(r) * 6, b + CGFloat(r) * 7 + 6, 9, 1, "ffffff", 0.12); q(x + 58 + CGFloat(c) * 12 + CGFloat(r) * 6, b + CGFloat(r) * 7 + 3.5, 1, 1.4, "2a2418") } }; return true
    default: return false } }

  // things nobody came back for. x is the left edge, b the floor
  func junk(_ kind: Int, _ x: CGFloat, _ b: CGFloat, _ k: Int) {
    let pics: [Int: (String, CGFloat)] = [0: ("prop_bookcase", 25), 1: ("prop_table", 30), 2: ("prop_bedframe", 36), 3: ("prop_crates", 24), 7: ("prop_sofa", 30), 8: ("prop_desk", 28)]   // the web game's paintings where it has one
    if let pc = pics[kind], prop(pc.0, x + pc.1, b, roomK(pc.0), flip: k % 2 == 1) != nil { return }
    let keep = pen, grown = drawnBigger(x, b, in: keep); pen = grown; defer { pen = keep }
    if kind != 5 { soft(x + 30, b + 1, 80, 9, .black, 0.55) }
    switch kind {
    case 0:
      q(x, b, 50, 64, "241d16"); box3(x - 1, b, 3, 66, 4, "5a4630"); box3(x + 48, b, 3, 66, 4, "5a4630")
      for s in 0..<4 { let sy = b + 1 + CGFloat(s) * 16; q(x, sy, 50, 3, "6a5238"); for c in 0..<5 where seeded(k + s * 5 + c) > 0.6 { let col = ["6a4a3a", "4a5a4a", "5a5a6a"][(k + c) % 3]; q(x + 5 + CGFloat(c) * 9, sy + 3, 6, 9, col) } }
    case 1:
      cyl(x + 3, b, 3, 22, "3a2e22"); cyl(x + 56, b, 3, 22, "3a2e22"); box3(x, b + 22, 62, 4, 8, "5a4630"); q(x, b + 21, 62, 1, "000000", 0.4)
      q(x + 20, b + 27.6, 9, 2, "c8c2b4"); cyl(x + 34, b + 27.6, 5, 7, "5a6a5a")
      tilt(x + 80, b + 9, 3, 18, "3a2e22", 1.32); tilt(x + 74, b + 4, 3, 10, "3a2e22", 0.2); q(x + 86, b, 12, 3, "4a3a2a")
    case 2:
      cyl(x, b, 3, 30, "3a3a40"); cyl(x + 65, b, 3, 20, "3a3a40"); cyl(x + 2, b + 8, 64, 3, "3a3a40", vertical: false); dot(x + 1.5, b + 30, 2, "5a5a60"); dot(x + 66.5, b + 20, 2, "5a5a60"); rr(x + 3, b + 11, 62, 7, "8a8478", 3); rr(x + 4, b + 16, 16, 7, "b8b2a4", 3); poly([(x + 24, b + 18), (x + 64, b + 19), (x + 66, b + 4), (x + 40, b + 11)], "4a4a56", 0.96)
    case 3:
      box3(x, b, 22, 22, 7, "4c3e2a"); box3(x + 24, b, 22, 22, 7, "54452e"); box3(x + 10, b + 22, 22, 22, 7, "4c3e2a"); q(x, b + 10, 22, 1, "241c12"); q(x + 24, b + 10, 22, 1, "241c12"); q(x + 10, b + 32, 22, 1, "241c12"); q(x + 10, b, 1, 22, "241c12"); q(x + 34, b, 1, 22, "241c12")
    case 4:
      rr(x, b, 24, 34, "3a3e44", 6, "101214"); q(x, b + 9, 24, 1.5, "202226"); q(x, b + 24, 24, 1.5, "202226"); q(x + 4, b + 12, 8, 6, "8a5a2a", 0.6)
    case 5:
      q(x, b + 46, 32, 38, "2a2018"); q(x + 2, b + 48, 28, 34, ["5a3a34", "3a4a5a", "56563a"][k % 3]); q(x + 2, b + 48, 28, 12, "000000", 0.25); tilt(x + 16, b + 64, 34, 1, "0c0a09", 0.5, 0.6)
    case 6:
      for c in 0..<6 { let u = CGFloat(seeded(k + c)); dot(x + CGFloat(c) * 9, b + 3, 3 + u * 5, "38342e") }; tilt(x + 20, b + 9, 30, 4, "4a3a2a", 0.3); tilt(x + 34, b + 5, 22, 3, "5a5a5e", -0.2); q(x + 4, b, 44, 2, "2a2622")
    case 7:
      rr(x, b + 9, 56, 18, "4a4a56", 5); rr(x - 1, b + 3, 58, 10, "3e3e4a", 3); rr(x - 4, b + 3, 8, 18, "3e3e4a", 3); rr(x + 52, b + 3, 8, 18, "3e3e4a", 3); q(x + 14, b + 18, 6, 4, "24242c"); tilt(x + 36, b + 15, 16, 5, "8a8478", 0.2)
    case 9:   // a chair on its back
      q(x, b, 26, 3, "4a3a2a"); q(x + 22, b, 3, 24, "4a3a2a"); tilt(x + 6, b + 9, 2.5, 18, "4a3a2a", 1.2); tilt(x + 16, b + 9, 2.5, 18, "4a3a2a", 1.2); woodPanel(x + 24, b + 3, 3, 20, "5a4630", k)
    case 10:   // a slab of ceiling down, its rebar bent out of it, and the hole above
      poly([(x, b), (x + 58, b), (x + 52, b + 9), (x + 6, b + 12)], "4a4644"); q(x + 6, b + 11, 46, 1, "6a6662", 0.6); for r in 0..<4 { tilt(x + 12 + CGFloat(r) * 11, b + 14, 1, 9, "6a4a3a", CGFloat(r) * 0.3 - 0.4) }
      q(x + 10, b + FH - 10, 40, 8, "050506"); for r in 0..<3 { tilt(x + 16 + CGFloat(r) * 12, b + FH - 14, 1, 8, "6a4a3a", 0.3) }; for d in 0..<6 { dot(x + 4 + CGFloat(d) * 10, b + 1.5, 1.6 + CGFloat(seeded(k + d)) * 2, "5a5652") }
    case 11:   // a mattress stood against the wall, stained
      cloth(rr(x, b, 30, 58, "8a8478", 6), "fabric", "8a8478", k); soft(x + 14, b + 30, 18, 22, hex("5a4020"), 0.5); for t in 0..<4 { dot(x + 8 + CGFloat(t % 2) * 14, b + 14 + CGFloat(t / 2) * 26, 1, "5a5448") }
    default:
      cyl(x + 2, b, 3, 24, "3a3e44"); cyl(x + 51, b, 3, 24, "3a3e44"); box3(x, b + 24, 56, 4, 8, "5a5e64"); box3(x + 34, b + 4, 18, 18, 5, "4a4e54"); q(x + 40, b + 12, 6, 2, "8a8e94"); q(x + 34, b + 13, 18, 0.8, "000000", 0.35)
      tilt(x + 12, b + 31, 12, 8, "c8c2b4", 0.2); tilt(x + 70, b + 2, 11, 8, "c8c2b4", 0.5, 0.8); tilt(x + 84, b + 2, 10, 7, "b8b2a4", -0.3, 0.8)
    } }

  // something worth opening. Drawn about its own middle; "open" shows once it has been emptied
  // What there is to search, by the kind of place: counters and coolers in the shops, filing cabinets and lockers in offices, shelving and
  // workbenches in the trades, dressers, cabinets and fridges in homes
  func searchPics(_ id: String) -> [String] {
    if ["market", "cannery", "coldstore", "toyshop", "pawn", "bakery", "diner", "tavern", "arcade"].contains(id) { return ["prop_counter", "prop_storeshelf", "dress_cooler", "prop_crates", "dress_freezer"] }
    if ["police", "bank", "exchange", "postoffice", "station", "jail", "school", "library", "museum", "radiostation", "church"].contains(id) { return ["dress_filing", "prop_desk", "dress_lockers", "prop_cabinet", "dress_strongbox"] }
    if ["hospital", "vet", "dentist", "pharmacy"].contains(id) { return ["dress_filing", "prop_cabinet", "dress_cooler", "prop_dresser", "dress_medcab"] }
    if ["hardware", "garage", "scrapyard", "construction", "depot", "firehouse", "substation", "powerplant", "printworks", "freighter", "brewery", "dairy", "boathouse", "military", "bunker", "gunshop"].contains(id) { return ["prop_garshelf", "prop_crates", "prop_bench", "dress_lockers", "dress_toolchest", "dress_footlocker"] }
    return ["prop_dresser", "prop_crates", "prop_cabinet", "prop_desk", "prop_fridge", "dress_wardrobe", "dress_footlocker"] }
  func container(_ kind: Int, in n: SKNode, place: String = "") -> CGFloat { let o = SKNode(); o.name = "open"; o.isHidden = true; pen = n
    soft(0, 1, 62, 9, .black, 0.65)
    let pics = SHOT_PICS ?? (searchPics(place) + (MORE_SEARCH[place] ?? [])), nm = pics[kind % pics.count], ks = roomK(nm)   // the web game's painting of it; emptied, a darker copy shows over it
    if prop(nm, 0, 0, ks, to: n) != nil { n.userData = ["pic": nm]; n.addChild(o); let stood = propTex(nm + "_open") != nil; _ = prop(stood ? nm + "_open" : nm, 0, 0, ks, dim: stood ? 0.3 : 0.5, to: o)   // emptied: left standing open if it has an open picture, else a darker copy
      for j in 0..<6 { let sx = CGFloat(seeded(kind * 11 + j) - 0.5) * 70, c = ["d8d0bc", "c8c2b4", "8a6a44", "5a6a7a", "a83a2a", "e8e0c8"][j]; let t = SKSpriteNode(color: hex(c), size: CGSize(width: 3 + CGFloat(seeded(j + kind)) * 5, height: 1.4 + CGFloat(seeded(j * 3)) * 1.6)); t.position = CGPoint(x: sx + (sx > 0 ? 14 : -14), y: 1); t.zRotation = CGFloat(seeded(j * 5 + kind)) * 3; t.alpha = 0.85; o.addChild(t) }
      return propTop(nm, ks) + 4 }
    pen = o; for j in 0..<6 { let sx = CGFloat(seeded(kind * 11 + j) - 0.5) * 70, c = ["d8d0bc", "c8c2b4", "8a6a44", "5a6a7a", "a83a2a", "e8e0c8"][j]; tilt(sx + (sx > 0 ? 14 : -14), 1, 3 + CGFloat(seeded(j + kind)) * 5, 1.4 + CGFloat(seeded(j * 3)) * 1.6, c, CGFloat(seeded(j * 5 + kind)) * 3, 0.85) }; pen = n   // what was turned out of it onto the floor
    switch kind {
    case 0:
      q(-18, 0, 4, 3, "2a2018"); q(14, 0, 4, 3, "2a2018"); rr(-20, 2, 40, 38, "5a4e3c", 2); q(-22, 39, 44, 3, "463b2d"); woodPanel(-17, 5, 16, 32, "6a5c46", 11); woodPanel(1, 5, 16, 32, "6a5c46", 12); dot(-3, 21, 1.4, "c8a860"); dot(3, 21, 1.4, "c8a860")
      n.addChild(o); pen = o; q(1, 5, 16, 32, "1c1712"); q(2, 20, 14, 1.5, "463b2d"); q(17, 4, 5, 34, "6a5c46"); pen = n; return 50
    case 1:
      rr(-22, 0, 44, 24, "5a4630", 3); woodPanel(-21, 1, 42, 22, "5a4630", 13); q(-22, 15, 44, 1.5, "2a2016"); q(-14, 0, 4, 24, "3a2c1c"); q(10, 0, 4, 24, "3a2c1c"); q(-2, 11, 4, 6, "c8a860")
      n.addChild(o); pen = o; poly([(-22, 16), (22, 16), (19, 32), (-19, 32)], "4a3826"); q(-19, 16, 38, 2, "17120e"); pen = n; return 40
    case 2:
      rr(-14, 0, 28, 54, "4a5258", 2, "1a1c1e"); q(-1, 2, 1.5, 50, "2a3034"); for l in 0..<3 { q(-10, 42 + CGFloat(l) * 3, 7, 1, "23282c"); q(4, 42 + CGFloat(l) * 3, 7, 1, "23282c") }; q(-4, 26, 2, 5, "c8ccce"); q(9, 26, 2, 5, "c8ccce"); q(-9, 4, 4, 10, "7a4a30", 0.4)
      n.addChild(o); pen = o; q(0, 2, 13, 50, "121416"); q(1, 30, 11, 1.5, "3a4044"); q(13, 1, 5, 52, "5a6268"); pen = n; return 64
    default:
      q(-19, 0, 4, 3, "2a2018"); q(15, 0, 4, 3, "2a2018"); rr(-22, 2, 44, 34, "54452f", 2); for d in 0..<3 { let dy = 5 + CGFloat(d) * 10; woodPanel(-19, dy, 38, 8, "63523a", 14 + d); q(-2, dy + 3, 4, 2, "c8a860") }; q(-24, 35, 48, 3, "463b2d")
      n.addChild(o); pen = o; q(-19, 15, 38, 8, "17120e"); q(-21, 10, 42, 7, "6e5c42"); q(-21, 9, 42, 1, "2a2016"); q(-2, 12, 4, 2, "c8a860"); pen = n; return 46
    } }

  func hideSpot(_ kind: Int, in n: SKNode, place: String = "") { pen = n
    let hk = HIDE_SETS[place] ?? ["closet", "curtain", "under"]; if prop("hide_" + hk[kind % hk.count], 0, 0, roomK("hide_" + hk[kind % hk.count]), to: n) != nil { return }   // the web game's hiding places for this kind of place
    if kind % 2 == 0 { q(-16, 0, 4, 3, "2a2018"); q(12, 0, 4, 3, "2a2018"); rr(-18, 2, 36, 66, "3e3228", 2); q(-21, 67, 42, 4, "2e251d"); q(-15, 6, 30, 58, "0f0c0a"); woodPanel(-15, 6, 13, 58, "4a3c30", 31); woodPanel(9, 5, 9, 60, "4a3c30", 32); dot(-4, 34, 1.4, "c8a860") }
    else { q(-18, 0, 36, 68, "0f0c0a"); q(-21, 66, 42, 3, "2a221c"); cloth(poly([(-19, 67), (-2, 67), (-5, 2), (-20, 0)], "4a3a44", 0.97), "drape", "4a3a44", 33); cloth(poly([(4, 67), (19, 67), (20, 0), (8, 3)], "4a3a44", 0.97), "drape", "4a3a44", 34); q(-21, 66, 42, 2, "6a6a70"); q(-12, 2, 1, 64, "000000", 0.3); q(12, 2, 1, 64, "000000", 0.3) } }
}
