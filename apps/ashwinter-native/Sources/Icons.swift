import SpriteKit
import UIKit

// A small picture on every button that does something, so no button is words alone.
let BTN_ICONS: [String: String] = ["back": "back", "cancel": "back", "back to day": "back", "close": "close", "resume": "play", "how to play": "help", "save and go to the title": "home", "title": "home",
  "eat": "eat", "read": "read", "treat": "treat", "meds": "meds", "move": "move", "places": "pin", "areas": "pin", "review": "eye", "extras": "star", "demo": "play", "stealth": "sneak", "wear": "coat", "take off": "coat", "new game": "plus",
  "start the day": "sun", "go on": "play", "skip to the door": "door", "skip the walk": "skip", "pass a bandage in": "treat", "nothing to give": "close", "go in": "door", "leave him": "back", "kick the door in": "fist", "slip away": "sneak", "back away": "back"]

func btnIconFor(_ title: String) -> String? { let t = title.lowercased().trimmingCharacters(in: .whitespaces)
  if let k = BTN_ICONS[t] { return k }
  if t.hasPrefix("sound") { return t.hasSuffix("off") ? "mute" : "sound" }
  if t.hasPrefix("on · ") { return "tick" }; if t.hasPrefix("off · ") { return "box" }
  if t == "begin night" { return "moon" }; if t == "end it · start over" { return "restart" }; if t.contains(" · day ") { return "play" }
  return nil }

extension GameScene {
  func btnIcon(_ kind: String, _ cx: CGFloat, _ cy: CGFloat, _ c: String) { let old = pen; pen = ui; defer { pen = old }
    switch kind {
    case "back": q(cx - 3, cy - 1, 10, 2.4, c); poly([(cx - 8, cy + 0.2), (cx - 2, cy + 5.5), (cx - 2, cy - 5.1)], c)
    case "close": tilt(cx, cy, 13, 2.4, c, 0.785); tilt(cx, cy, 13, 2.4, c, -0.785)
    case "play": poly([(cx - 4.5, cy - 6), (cx - 4.5, cy + 6), (cx + 6, cy)], c)
    case "help": let r = SKShapeNode(circleOfRadius: 7); r.strokeColor = hex(c); r.lineWidth = 1.6; r.fillColor = .clear; r.position = CGPoint(x: cx, y: cy); ui.addChild(r); text("?", cx, cy, 10, hex(c), font: FONTB)
    case "home": poly([(cx - 8, cy + 1), (cx, cy + 7.5), (cx + 8, cy + 1)], c); q(cx - 6, cy - 6.5, 12, 7.5, c); q(cx - 1.6, cy - 6.5, 3.2, 4.6, "14110e", 0.7)
    case "eat": cyl(cx - 6, cy - 6, 8, 11, "a85a44"); q(cx - 6, cy - 2, 8, 3, "e8e0c8", 0.7); cyl(cx - 6, cy + 4.4, 8, 1.6, "c8c8c0", vertical: false); tilt(cx + 5, cy, 1.6, 13, c, -0.2); dot(cx + 6.2, cy + 6, 2.2, c)
    case "read": poly([(cx, cy - 5), (cx - 9, cy - 3), (cx - 9, cy + 6), (cx, cy + 4)], "e8e0c8"); poly([(cx, cy - 5), (cx + 9, cy - 3), (cx + 9, cy + 6), (cx, cy + 4)], "d8d0bc"); q(cx - 0.5, cy - 5, 1, 9, "5a4a3a"); for l in 0..<3 { q(cx - 7, cy - 1 + CGFloat(l) * 2.2, 5, 0.6, "8a8474"); q(cx + 2, cy - 1 + CGFloat(l) * 2.2, 5, 0.6, "8a8474") }
    case "treat": rr(cx - 8, cy - 4, 16, 8, "e8e0d0", 2); q(cx - 1.4, cy - 3, 2.8, 6, "b8281e"); q(cx - 3.4, cy - 1, 6.8, 2, "b8281e")
    case "meds": cyl(cx - 4.5, cy - 7, 9, 11, "d89a3a"); box3(cx - 5, cy + 4, 10, 3, 3, "e8e0d0"); q(cx - 4.5, cy - 4, 9, 4, "e8e0d0")
    case "move": q(cx - 7, cy - 0.8, 14, 1.6, c); q(cx - 0.8, cy - 7, 1.6, 14, c); for (dx, dy) in [(1, 0), (-1, 0), (0, 1), (0, -1)] as [(CGFloat, CGFloat)] { let tx = cx + dx * 8, ty = cy + dy * 8; poly([(tx + dx * 1.5, ty + dy * 1.5), (tx - dx * 2.5 - dy * 3, ty - dy * 2.5 - dx * 3), (tx - dx * 2.5 + dy * 3, ty - dy * 2.5 + dx * 3)], c) }
    case "pin": dot(cx, cy + 2.5, 5, c); dot(cx, cy + 2.5, 2, "14110e", 0.8); poly([(cx - 4, cy + 0.5), (cx + 4, cy + 0.5), (cx, cy - 7)], c)
    case "eye": let e = SKShapeNode(ellipseOf: CGSize(width: 18, height: 9)); e.strokeColor = hex(c); e.lineWidth = 1.5; e.fillColor = .clear; e.position = CGPoint(x: cx, y: cy); ui.addChild(e); dot(cx, cy, 2.6, c)
    case "star": var pts: [(CGFloat, CGFloat)] = []; for k in 0..<10 { let a = CGFloat(k) * .pi / 5 + .pi / 2, r: CGFloat = k % 2 == 0 ? 7.5 : 3.2; pts.append((cx + cos(a) * r, cy + sin(a) * r)) }; poly(pts, c)
    case "coat": coatPic(cx, cy, "6a5a48", c)
    case "sound", "mute": q(cx - 8, cy - 3, 4, 6, c); poly([(cx - 4, cy - 3), (cx + 1, cy - 7), (cx + 1, cy + 7), (cx - 4, cy + 3)], c); if kind == "sound" { for r in [CGFloat(5), 8.5] { let a = SKShapeNode(path: { let p = CGMutablePath(); p.addArc(center: CGPoint(x: cx + 1, y: cy), radius: r, startAngle: -0.7, endAngle: 0.7, clockwise: false); return p }()); a.strokeColor = hex(c); a.lineWidth = 1.4; ui.addChild(a) } } else { tilt(cx + 6, cy, 8, 1.6, c, 0.785); tilt(cx + 6, cy, 8, 1.6, c, -0.785) }
    case "sun": dot(cx, cy, 4.2, c); for k in 0..<8 { let a = CGFloat(k) * .pi / 4; tilt(cx + cos(a) * 7.2, cy + sin(a) * 7.2, 3, 1.4, c, a) }
    case "skip": poly([(cx - 8, cy - 5.5), (cx - 8, cy + 5.5), (cx - 1, cy)], c); poly([(cx - 1, cy - 5.5), (cx - 1, cy + 5.5), (cx + 6, cy)], c); q(cx + 6, cy - 5.5, 2, 11, c)
    case "plus": q(cx - 7, cy - 1.2, 14, 2.4, c); q(cx - 1.2, cy - 7, 2.4, 14, c)
    case "tick": tilt(cx - 3, cy - 1, 6, 2.2, c, -0.8); tilt(cx + 2, cy + 1, 11, 2.2, c, 0.9)
    case "box": let b = box(cx - 5.5, cy - 5.5, 11, 11, fill: .clear, stroke: hex(c), r: 2); b.lineWidth = 1.4
    case "moon": dot(cx, cy, 7, c); dot(cx + 3.6, cy + 2.4, 6, "2f4a34")
    case "restart": let a = SKShapeNode(path: { let p = CGMutablePath(); p.addArc(center: CGPoint(x: cx, y: cy), radius: 6, startAngle: 0.4, endAngle: 5.6, clockwise: false); return p }()); a.strokeColor = hex(c); a.lineWidth = 1.8; ui.addChild(a); poly([(cx + 8.5, cy + 1.5), (cx + 2.5, cy + 2.5), (cx + 6.5, cy + 7)], c)
    case "pack": rr(cx - 6, cy - 7, 12, 12, c, 3); q(cx - 3.5, cy + 5, 7, 2.2, c); q(cx - 4, cy - 2.5, 8, 1.4, "14161a", 0.8); q(cx - 1, cy - 4, 2, 3, "14161a", 0.8)   // a backpack
    case "sort": for k in 0..<3 { q(cx - 6, cy + 3.5 - CGFloat(k) * 4.2, 12 - CGFloat(k) * 3.5, 2.2, c) }   // stacked, longest first
    case "list": for k in 0..<3 { dot(cx - 5, cy + 4 - CGFloat(k) * 4.2, 1.2, c); q(cx - 2.5, cy + 3.1 - CGFloat(k) * 4.2, 9, 1.8, c) }
    case "person": dot(cx, cy + 3.5, 3.2, c); poly([(cx - 6, cy - 6.5), (cx + 6, cy - 6.5), (cx + 4, cy - 0.5), (cx - 4, cy - 0.5)], c)
    case "prev": poly([(cx + 3.5, cy - 6), (cx + 3.5, cy + 6), (cx - 4.5, cy)], c)
    case "next": poly([(cx - 3.5, cy - 6), (cx - 3.5, cy + 6), (cx + 4.5, cy)], c)
    default: actIcon(kind, cx, cy, c) } }
}
