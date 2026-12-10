import SpriteKit
import UIKit

// The buildings you search at night, drawn by hand: every floor its own walls and rooms, things left behind, containers that stay open once emptied,
// and the dark, which only the light you carry pushes back.
let WALLS: [(String, String, Int)] = [("3a3540", "stripes", 0), ("46403a", "plaster", 0), ("34403c", "damask", 1), ("3e322c", "brick", 2), ("3a4046", "plaster", 3), ("4a4a46", "block", 2), ("3c3a36", "concrete", 2)]   // wall, surface, what runs along the bottom (0 boards, 1 boards, 2 nothing, 3 tile)

extension GameScene {
  func scavShell(_ sc: Scav) { let w = sc.width, base = scavY(0), top = scavY(sc.floors)
    q(-400, base - 300, w + 800, 300, "0d0c0b")
    q(-10, base, 10, top - base, "1f1a17"); q(w, base, 10, top - base, "1f1a17")
    var yy = base + 6; while yy < top { q(-10, yy, 10, 1, "0d0b0a", 0.8); q(w, yy, 10, 1, "0d0b0a", 0.8); yy += 7 }
    q(-14, top, w + 28, 6, "151110") }

  func scavFloor(_ f: Int, _ sc: Scav, _ dk: Int) { let w = sc.width, y = scavY(f), b = scavY(f) + 5, h = FH
    let pal = WALLS[(dk + f * 2) % WALLS.count]
    wall(0, y, w, h, pal.1, pal.0, dk * 17 + f * 5)
    if pal.2 == 3 { wall(0, b, w, 34, "tile", "5e6a70", dk + f, ao: 0.35); q(0, b + 34, w, 2, "000000", 0.4) }
    else if pal.2 != 2 { wall(0, b, w, 25, "boards", pal.2 == 0 ? "3a3028" : "2e3430", dk + f * 3, ao: 0.4); q(0, b + 25, w, 2, "000000", 0.4) }
    var x: CGFloat = 250 + CGFloat(seeded(dk + f * 7)) * 60; var kk = f * 7 + dk
    while x < w - 90 {
      if sc.ladders.enumerated().contains(where: { ($0.offset == f || $0.offset == f - 1) && abs($0.element - x) < ($0.offset == 0 ? SSPAN + 30 : 34) }) { x += 2 * SSPAN + 40 }
      let wx = x + 70 + CGFloat(seeded(kk + 40)) * 60; if wx < w - 40 { backWindow(wx, y + h * 0.48, 34, 28, kk) }
      q(x - 3, b + 66, 6, h - 71, "211a16"); q(x - 4, b, 2, 66, "32271f"); q(x + 2, b, 2, 66, "32271f"); q(x - 5, b + 64, 10, 3, "32271f")
      kk += 1; x += 250 + CGFloat(seeded(kk)) * 120 }
    var fx: CGFloat = 110 + CGFloat(seeded(dk + f)) * 60; var k = dk + f * 13
    while fx < w - 70 {
      let nearSpot = sc.spots.contains(where: { $0.floor == f && abs($0.x - (fx + 30)) < 68 })
      let nearLadder = sc.ladders.enumerated().contains(where: { ($0.offset == f || $0.offset == f - 1) && abs($0.element - (fx + 30)) < ($0.offset == 0 ? SSPAN + 50 : 54) })
      if nearSpot || nearLadder { k += 1; fx += 60; continue }
      junk(Int(seeded(k) * 9), fx, b, k); k += 1; fx += 130 + CGFloat(seeded(k + 50)) * 150 }
    grime(f + dk, 0, y, w, h)
    q(0, y, w, 5, "241c15"); q(0, y + 4, w, 1, "000000", 0.5); var jx: CGFloat = 18; while jx < w { q(jx, y, 1, 4, "17110c"); jx += 37 }
    if f > 0 { q(0, y - 3, w, 3, "15100c") } }

  // things nobody came back for. x is the left edge, b the floor
  func junk(_ kind: Int, _ x: CGFloat, _ b: CGFloat, _ k: Int) {
    switch kind {
    case 0:
      q(x, b, 50, 64, "241d16"); q(x - 1, b, 3, 66, "5a4630"); q(x + 48, b, 3, 66, "5a4630")
      for s in 0..<4 { let sy = b + 1 + CGFloat(s) * 16; q(x, sy, 50, 3, "6a5238"); for c in 0..<5 where seeded(k + s * 5 + c) > 0.6 { let col = ["6a4a3a", "4a5a4a", "5a5a6a"][(k + c) % 3]; q(x + 5 + CGFloat(c) * 9, sy + 3, 6, 9, col) } }
    case 1:
      q(x + 3, b, 3, 22, "3a2e22"); q(x + 56, b, 3, 22, "3a2e22"); q(x, b + 22, 62, 4, "5a4630"); q(x, b + 21, 62, 1, "000000", 0.4)
      q(x + 20, b + 26, 9, 2, "c8c2b4"); q(x + 34, b + 26, 5, 7, "5a6a5a")
      tilt(x + 80, b + 9, 3, 18, "3a2e22", 1.32); tilt(x + 74, b + 4, 3, 10, "3a2e22", 0.2); q(x + 86, b, 12, 3, "4a3a2a")
    case 2:
      q(x, b, 3, 30, "3a3a40"); q(x + 65, b, 3, 20, "3a3a40"); q(x + 2, b + 8, 64, 3, "3a3a40"); rr(x + 3, b + 11, 62, 7, "8a8478", 3); rr(x + 4, b + 16, 16, 7, "b8b2a4", 3); poly([(x + 24, b + 18), (x + 64, b + 19), (x + 66, b + 4), (x + 40, b + 11)], "4a4a56", 0.96)
    case 3:
      q(x, b, 22, 22, "4c3e2a"); q(x + 24, b, 22, 22, "54452e"); q(x + 10, b + 22, 22, 22, "4c3e2a"); q(x, b + 10, 22, 1, "241c12"); q(x + 24, b + 10, 22, 1, "241c12"); q(x + 10, b + 32, 22, 1, "241c12"); q(x + 10, b, 1, 22, "241c12"); q(x + 34, b, 1, 22, "241c12")
    case 4:
      rr(x, b, 24, 34, "3a3e44", 6, "101214"); q(x, b + 9, 24, 1.5, "202226"); q(x, b + 24, 24, 1.5, "202226"); q(x + 4, b + 12, 8, 6, "8a5a2a", 0.6)
    case 5:
      q(x, b + 46, 32, 38, "2a2018"); q(x + 2, b + 48, 28, 34, ["5a3a34", "3a4a5a", "56563a"][k % 3]); q(x + 2, b + 48, 28, 12, "000000", 0.25); tilt(x + 16, b + 64, 34, 1, "0c0a09", 0.5, 0.6)
    case 6:
      for c in 0..<6 { let u = CGFloat(seeded(k + c)); dot(x + CGFloat(c) * 9, b + 3, 3 + u * 5, "38342e") }; tilt(x + 20, b + 9, 30, 4, "4a3a2a", 0.3); tilt(x + 34, b + 5, 22, 3, "5a5a5e", -0.2); q(x + 4, b, 44, 2, "2a2622")
    case 7:
      rr(x, b + 9, 56, 18, "4a4a56", 5); rr(x - 1, b + 3, 58, 10, "3e3e4a", 3); rr(x - 4, b + 3, 8, 18, "3e3e4a", 3); rr(x + 52, b + 3, 8, 18, "3e3e4a", 3); q(x + 14, b + 18, 6, 4, "24242c"); tilt(x + 36, b + 15, 16, 5, "8a8478", 0.2)
    default:
      q(x + 2, b, 3, 24, "3a3e44"); q(x + 51, b, 3, 24, "3a3e44"); q(x, b + 24, 56, 4, "5a5e64"); q(x + 34, b + 4, 18, 18, "4a4e54"); q(x + 40, b + 12, 6, 2, "8a8e94")
      tilt(x + 12, b + 29, 12, 8, "c8c2b4", 0.2); tilt(x + 70, b + 2, 11, 8, "c8c2b4", 0.5, 0.8); tilt(x + 84, b + 2, 10, 7, "b8b2a4", -0.3, 0.8)
    } }

  // something worth opening. Drawn about its own middle; "open" shows once it has been emptied
  func container(_ kind: Int, in n: SKNode) -> CGFloat { let o = SKNode(); o.name = "open"; o.isHidden = true; pen = n
    switch kind {
    case 0:
      q(-18, 0, 4, 3, "2a2018"); q(14, 0, 4, 3, "2a2018"); rr(-20, 2, 40, 38, "5a4e3c", 2); q(-22, 39, 44, 3, "463b2d"); q(-17, 5, 16, 32, "6a5c46"); q(1, 5, 16, 32, "6a5c46"); dot(-3, 21, 1.4, "c8a860"); dot(3, 21, 1.4, "c8a860")
      n.addChild(o); pen = o; q(1, 5, 16, 32, "1c1712"); q(2, 20, 14, 1.5, "463b2d"); q(17, 4, 5, 34, "6a5c46"); pen = n; return 50
    case 1:
      rr(-22, 0, 44, 24, "5a4630", 3); q(-22, 15, 44, 1.5, "2a2016"); q(-14, 0, 4, 24, "3a2c1c"); q(10, 0, 4, 24, "3a2c1c"); q(-2, 11, 4, 6, "c8a860")
      n.addChild(o); pen = o; poly([(-22, 16), (22, 16), (19, 32), (-19, 32)], "4a3826"); q(-19, 16, 38, 2, "17120e"); pen = n; return 40
    case 2:
      rr(-14, 0, 28, 54, "4a5258", 2, "1a1c1e"); q(-1, 2, 1.5, 50, "2a3034"); for l in 0..<3 { q(-10, 42 + CGFloat(l) * 3, 7, 1, "23282c"); q(4, 42 + CGFloat(l) * 3, 7, 1, "23282c") }; q(-4, 26, 2, 5, "c8ccce"); q(9, 26, 2, 5, "c8ccce"); q(-9, 4, 4, 10, "7a4a30", 0.4)
      n.addChild(o); pen = o; q(0, 2, 13, 50, "121416"); q(1, 30, 11, 1.5, "3a4044"); q(13, 1, 5, 52, "5a6268"); pen = n; return 64
    default:
      q(-19, 0, 4, 3, "2a2018"); q(15, 0, 4, 3, "2a2018"); rr(-22, 2, 44, 34, "54452f", 2); for d in 0..<3 { let dy = 5 + CGFloat(d) * 10; q(-19, dy, 38, 8, "63523a"); q(-2, dy + 3, 4, 2, "c8a860") }; q(-24, 35, 48, 3, "463b2d")
      n.addChild(o); pen = o; q(-19, 15, 38, 8, "17120e"); q(-21, 10, 42, 7, "6e5c42"); q(-21, 9, 42, 1, "2a2016"); q(-2, 12, 4, 2, "c8a860"); pen = n; return 46
    } }

  func hideSpot(_ kind: Int, in n: SKNode) { pen = n
    if kind % 2 == 0 { q(-16, 0, 4, 3, "2a2018"); q(12, 0, 4, 3, "2a2018"); rr(-18, 2, 36, 66, "3e3228", 2); q(-21, 67, 42, 4, "2e251d"); q(-15, 6, 30, 58, "0f0c0a"); q(-15, 6, 13, 58, "4a3c30"); q(9, 5, 9, 60, "4a3c30"); dot(-4, 34, 1.4, "c8a860") }
    else { q(-18, 0, 36, 68, "0f0c0a"); q(-21, 66, 42, 3, "2a221c"); poly([(-19, 67), (-2, 67), (-5, 2), (-20, 0)], "4a3a44", 0.97); poly([(4, 67), (19, 67), (20, 0), (8, 3)], "4a3a44", 0.97); q(-12, 2, 1, 64, "000000", 0.3); q(12, 2, 1, 64, "000000", 0.3) } }
}
