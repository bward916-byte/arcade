import SpriteKit
import UIKit

// The radio, heard: a set lit green in the dark, the needle hunting across the dial, static, and then words typed out as they come through.
// Each night's listening brings the relay station nearer (the line for the signal reached) and something else caught on the way.
let RADIO_BITS: [String] = [
  "\u{201C}…this is Marta at the grain store, we have room for two more, no more than two…\u{201D}",
  "\u{201C}…if you can hear this, boil it. Boil all of it. Even the rain…\u{201D}",
  "A child counting to a hundred, slowly, and starting again.",
  "\u{201C}…the bridge at the canal is down. Do not try the bridge…\u{201D}",
  "Music: half a song on a piano, then a door closing.",
  "\u{201C}…Tom, if you get this, we went north. We left the key where you know…\u{201D}",
  "\u{201C}…anyone with a doctor's training, anyone at all, the school on Hale Street…\u{201D}",
  "Someone reading the old shipping forecast to themselves, every area, every wind.",
  "\u{201C}…they come in trucks now, at night, no lights. Keep yours down…\u{201D}",
  "\u{201C}…day forty. Still here. Still here. Still here…\u{201D}",
  "A man laughing at something, a long way off, until the static takes him.",
  "\u{201C}…we have seed. We will trade seed for medicine…\u{201D}",
  "\u{201C}…the hospital generator runs two hours at dusk. Come then if you must come…\u{201D}",
  "Somebody whistling the same four notes over and over, as if tuning something that will not tune.",
  "\u{201C}…a list of names, read slowly. If yours is on it, your family is safe at the depot…\u{201D}",
  "\u{201C}…do not open the door to anyone who says they are from the council…\u{201D}",
  "A woman telling a bedtime story, about a fox and a lantern, to someone who does not answer.",
  "\u{201C}…we hear you. We hear all of you. Keep the set on. Keep listening…\u{201D}",
  "\u{201C}…to the man with the blue van on the ring road: your wife is safe, she is with us, keep driving north…\u{201D}",
  "\u{201C}…a list of names now. Abbott. Adeyemi. Ahmed. Allen. If you are one of them, the church on Hill Street…\u{201D}"
]
let RADIO_STEPS: [String] = ["A voice, too faint to follow.", "Someone is reading out names. Not yours. Not yet.", "\u{201C}…a relay station, taking people in, north of the river…\u{201D}", "\u{201C}…come at night. Knock three times. Bring nothing that rattles…\u{201D}", "A bearing, read twice, slowly. The relay station is on the map."]

extension GameScene {
  func radioCard(_ g: Game) { let n = SKNode(); n.name = "radiocard"; n.zPosition = 950; n.position = CGPoint(x: W / 2, y: H * 0.56); addChild(n)
    let w = min(460, W * 0.66), h: CGFloat = 150
    let ttl = SKLabelNode(fontNamed: FONTB); ttl.text = "THE RADIO · LISTENING"; ttl.fontSize = 11; ttl.fontColor = hex("c8b890"); ttl.position = CGPoint(x: 0, y: h / 2 + 8); n.addChild(ttl)
    let hint = SKLabelNode(fontNamed: FONTR); hint.text = g.s.signal >= SIGNAL_MAX ? "the Relay Station is on the map · go at night · tap to put it down" : "\(g.s.signal) of \(SIGNAL_MAX) · most nights the signal gets clearer · tap to put it down"; hint.fontSize = 10; hint.fontColor = hex("a89878"); hint.position = CGPoint(x: 0, y: -h / 2 - 16); n.addChild(hint)
    let set = SKShapeNode(rectOf: CGSize(width: w, height: h), cornerRadius: 10); set.fillColor = hex("1e1a14"); set.strokeColor = hex("5a4a32"); set.lineWidth = 2; n.addChild(set)
    let dial = SKShapeNode(rectOf: CGSize(width: w - 40, height: 30), cornerRadius: 4); dial.fillColor = hex("1c3a26"); dial.strokeColor = hex("0c1a10"); dial.position = CGPoint(x: 0, y: 42); n.addChild(dial)
    let glow = SKSpriteNode(texture: softTex); glow.size = CGSize(width: w, height: 80); glow.color = hex("6aff9a"); glow.colorBlendFactor = 1; glow.blendMode = .add; glow.alpha = 0.25; glow.position = CGPoint(x: 0, y: 42); n.addChild(glow)
    for t in 0..<19 { let tk = SKSpriteNode(color: hex("8ae0a0"), size: CGSize(width: 1, height: t % 3 == 0 ? 10 : 5)); tk.position = CGPoint(x: -w / 2 + 30 + CGFloat(t) * (w - 60) / 18, y: 46); tk.alpha = 0.7; n.addChild(tk) }
    let needle = SKSpriteNode(color: hex("ff5a3a"), size: CGSize(width: 1.6, height: 24)); needle.position = CGPoint(x: -w / 2 + 40, y: 42); n.addChild(needle)
    let to = -w / 2 + 30 + (w - 60) * CGFloat(min(g.s.signal, SIGNAL_MAX)) / CGFloat(SIGNAL_MAX)
    needle.run(.sequence([.moveTo(x: w / 2 - 40, duration: 0.7), .moveTo(x: -w / 2 + 60, duration: 0.6), .moveTo(x: to + 8, duration: 0.4), .moveTo(x: to, duration: 0.3)]))
    for k in 0..<2 { let kn = SKShapeNode(circleOfRadius: 9); kn.fillColor = hex("3a3026"); kn.strokeColor = hex("6a5a40"); kn.position = CGPoint(x: k == 0 ? -w / 2 + 24 : w / 2 - 24, y: -50); n.addChild(kn); let mk = SKSpriteNode(color: hex("c8b890"), size: CGSize(width: 1.4, height: 6)); mk.position = CGPoint(x: 0, y: 4); kn.addChild(mk); if k == 0 { kn.run(.sequence([.rotate(byAngle: 1.6, duration: 1.4), .rotate(byAngle: -0.6, duration: 0.6)])) } }
    let line = RADIO_STEPS[max(0, min(RADIO_STEPS.count - 1, Int((Double(g.s.signal) / Double(SIGNAL_MAX) * Double(RADIO_STEPS.count)).rounded(.up)) - 1))], bit = RADIO_BITS[(g.s.day * 7 + g.s.signal) % RADIO_BITS.count]   // the story keeps step with how clear the bearing is, however many steps this campaign needs
    let full = line + "\n" + bit
    let l = SKLabelNode(fontNamed: FONTR); l.fontSize = 12.5; l.fontColor = hex("c8e8c8"); l.numberOfLines = 0; l.preferredMaxLayoutWidth = w - 50; l.verticalAlignmentMode = .center; l.position = CGPoint(x: 0, y: -10); l.text = ""; n.addChild(l)
    var acts: [SKAction] = [.wait(forDuration: 2.0)]; var shown = ""
    for ch in full { shown.append(ch); let s = shown; acts.append(.run { l.text = s }); acts.append(.wait(forDuration: ch == "\n" ? 0.5 : 0.028)) }
    l.run(.sequence(acts))
    let static1 = SKNode(); n.addChild(static1); for i in 0..<14 { let s = SKSpriteNode(color: hex("8ae0a0"), size: CGSize(width: 1, height: 4)); s.position = CGPoint(x: -w / 2 + 40 + CGFloat(i) * 6, y: -54); static1.addChild(s); s.run(.repeatForever(.sequence([.scaleY(to: CGFloat(1 + seeded(i) * 3), duration: 0.08 + seeded(i + 4) * 0.1), .scaleY(to: 0.4, duration: 0.09)]))) }
    static1.run(.sequence([.wait(forDuration: 2.0), .fadeAlpha(to: 0.25, duration: 0.4)]))
    n.alpha = 0; n.run(.sequence([.fadeIn(withDuration: 0.3), .wait(forDuration: 2.4 + Double(full.count) * 0.028 + 4.5), .fadeOut(withDuration: 0.6), .removeFromParent()]))
    Sound.shared.radioStatic() }
}
