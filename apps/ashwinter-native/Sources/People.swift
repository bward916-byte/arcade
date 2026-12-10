import SpriteKit
import UIKit

// People, drawn by hand: a narrower head on a longer body, clothes that are worn and stained on one side and not the other, and no two built alike.
let SKINS = ["c9a07a", "a3744f", "e0b89a", "f0cdb0", "b98a66", "8a5e44"]
let HAIRS = ["3a2a1e", "1a1410", "6b4a2a", "c9a060", "2a2a2a", "4a3424", "8a8a86"]

extension GameScene {
  // Builds a standing person into n. Legs and arms are named so the walk can swing them. k picks everything that varies.
  func buildBody(_ n: SKNode, _ coat: UIColor, _ skin: UIColor, _ hair: UIColor, _ k: Int) {
    let ink = hex("14120f"), trousers = hex(["2e2e36", "3a342c", "2a3038", "3c3a34"][k % 4]), shoe = hex(["1c1a18", "3a2a1c", "22262a"][k % 3]), shirt = hex(["8a8474", "5a6a7a", "7a5a4a", "6a7a5a", "a89a80"][k % 5])
    for s in [-1, 1] { let leg = SKNode(); leg.position = CGPoint(x: CGFloat(s) * 3.1, y: 27); leg.name = s < 0 ? "legL" : "legR"; n.addChild(leg)
      let lg = SKShapeNode(rect: CGRect(x: -2.4, y: -25, width: 4.8, height: 26), cornerRadius: 2); lg.fillColor = trousers; lg.strokeColor = ink; lg.lineWidth = 0.6; leg.addChild(lg)
      let sh = SKShapeNode(rect: CGRect(x: -2.8, y: -27.5, width: 6.6, height: 3.6), cornerRadius: 1.4); sh.fillColor = shoe; sh.strokeColor = .clear; leg.addChild(sh)
      let worn = (k + (s < 0 ? 0 : 1)) % 3 == 0
      if worn { let kn = SKSpriteNode(color: hex("0c0b0a"), size: CGSize(width: 3.4, height: 2.2)); kn.alpha = 0.55; kn.position = CGPoint(x: 0, y: -12); leg.addChild(kn) } }
    // the coat: shoulders to a hem that has been torn on one side
    let torso = SKShapeNode(); let tp = CGMutablePath(); tp.move(to: CGPoint(x: -7.6, y: 46)); tp.addLine(to: CGPoint(x: 7.6, y: 46)); tp.addLine(to: CGPoint(x: 6.4, y: 30)); tp.addLine(to: CGPoint(x: 6.8, y: 23))
    if k % 2 == 0 { tp.addLine(to: CGPoint(x: 3.4, y: 24.6)); tp.addLine(to: CGPoint(x: 1.2, y: 21.8)) } else { tp.addLine(to: CGPoint(x: 2, y: 22.4)) }
    tp.addLine(to: CGPoint(x: -2.5, y: 23.4)); if k % 3 == 1 { tp.addLine(to: CGPoint(x: -4.4, y: 20.8)) }; tp.addLine(to: CGPoint(x: -6.8, y: 22.6)); tp.addLine(to: CGPoint(x: -6.4, y: 30)); tp.closeSubpath()
    torso.path = tp; torso.fillColor = coat; torso.strokeColor = ink; torso.lineWidth = 0.8; torso.lineJoin = .round; torso.name = "torso"; n.addChild(torso)
    let vp = CGMutablePath(); vp.move(to: CGPoint(x: -2.4, y: 46)); vp.addLine(to: CGPoint(x: 2.4, y: 46)); vp.addLine(to: CGPoint(x: 0.2, y: 40.5)); vp.closeSubpath(); let vn = SKShapeNode(path: vp); vn.fillColor = shirt; vn.strokeColor = .clear; n.addChild(vn)
    let seam = SKSpriteNode(color: .black, size: CGSize(width: 0.7, height: 17)); seam.alpha = 0.4; seam.position = CGPoint(x: 0.2, y: 32); n.addChild(seam)
    for j in 0..<2 { let u = CGFloat(seeded(k * 5 + j + 1)), v = CGFloat(seeded(k * 7 + j + 4)); let st = SKShapeNode(ellipseOf: CGSize(width: 3.5 + u * 3.5, height: 2.6 + v * 2.6)); st.fillColor = UIColor(white: 0, alpha: 0.24); st.strokeColor = .clear; st.position = CGPoint(x: -4 + u * 8, y: 26.5 + v * 14); n.addChild(st) }
    if k % 3 == 1 { let pt = SKShapeNode(rect: CGRect(x: 1.6, y: 29.5, width: 3.6, height: 3.4)); pt.fillColor = shirt; pt.strokeColor = ink; pt.lineWidth = 0.5; n.addChild(pt) }
    // neck, head, face
    let neck = SKSpriteNode(color: skin, size: CGSize(width: 3.6, height: 4)); neck.position = CGPoint(x: 0, y: 47.4); n.addChild(neck)
    let nsh = SKSpriteNode(color: .black, size: CGSize(width: 3.6, height: 1.4)); nsh.alpha = 0.25; nsh.position = CGPoint(x: 0, y: 48.4); n.addChild(nsh)
    for e in [-4.9, 4.9] { let ear = SKShapeNode(circleOfRadius: 1.1); ear.fillColor = skin; ear.strokeColor = ink; ear.lineWidth = 0.4; ear.position = CGPoint(x: e, y: 54); n.addChild(ear) }
    let head = SKShapeNode(ellipseOf: CGSize(width: 9.6, height: 11.6)); head.fillColor = skin; head.strokeColor = ink; head.lineWidth = 0.7; head.position = CGPoint(x: 0, y: 54); head.name = "head"; n.addChild(head)
    for e in [-1.9, 1.9] { let eye = SKShapeNode(circleOfRadius: 0.72); eye.fillColor = hex("1a1410"); eye.strokeColor = .clear; eye.position = CGPoint(x: e, y: 54.5); n.addChild(eye)
      let brow = SKSpriteNode(color: hair, size: CGSize(width: 2.3, height: 0.6)); brow.position = CGPoint(x: e, y: 56.1); n.addChild(brow) }
    let nose = SKSpriteNode(color: .black, size: CGSize(width: 0.8, height: 2)); nose.alpha = 0.22; nose.position = CGPoint(x: 0, y: 52.7); n.addChild(nose)
    let mouth = SKSpriteNode(color: hex("3a1c18"), size: CGSize(width: 2.6, height: 0.6)); mouth.alpha = 0.7; mouth.position = CGPoint(x: 0, y: 50.7); n.addChild(mouth)
    if k % 3 == 0 { let beard = SKShapeNode(rect: CGRect(x: -3.5, y: 48.3, width: 7, height: 3.6), cornerRadius: 1.7); beard.fillColor = hair; beard.strokeColor = .clear; n.addChild(beard)
      let m2 = SKSpriteNode(color: hex("1a0c0a"), size: CGSize(width: 2.2, height: 0.5)); m2.alpha = 0.7; m2.position = CGPoint(x: 0, y: 50.6); n.addChild(m2) }
    // hair: five ways
    let style = [0, 1, 4, 2, 3][k % 5]
    if style != 3 { let hp = CGMutablePath(); let rad: CGFloat = style == 4 ? 5.5 : 5.1; hp.addArc(center: CGPoint(x: 0, y: 54.8), radius: rad, startAngle: 0.18, endAngle: CGFloat.pi - 0.18, clockwise: false); hp.closeSubpath()
      let hr = SKShapeNode(path: hp); hr.fillColor = style == 4 ? hex(["7a3a2a", "3a4a5a", "4a5240", "5a4a3a"][k % 4]) : hair; hr.strokeColor = ink; hr.lineWidth = 0.4; n.addChild(hr) }
    if style == 1 { for sx in [-5.7, 3.1] { let fall = SKShapeNode(rect: CGRect(x: sx, y: 46.6, width: 2.6, height: 9), cornerRadius: 1.2); fall.fillColor = hair; fall.strokeColor = .clear; n.addChild(fall) } }
    if style == 2 { let bun = SKShapeNode(circleOfRadius: 2.6); bun.fillColor = hair; bun.strokeColor = ink; bun.lineWidth = 0.4; bun.position = CGPoint(x: -3, y: 60.3); n.addChild(bun) }
    if style == 3 { for sx in [-5.3, 3.7] { let side = SKShapeNode(rect: CGRect(x: sx, y: 53.4, width: 1.6, height: 4.2), cornerRadius: 0.7); side.fillColor = hair; side.strokeColor = .clear; n.addChild(side) } }
    if style == 4 { let band = SKSpriteNode(color: .black, size: CGSize(width: 10.8, height: 1.7)); band.alpha = 0.3; band.position = CGPoint(x: 0, y: 56.4); n.addChild(band) }
    if k % 4 == 2 { for e in [-1.9, 1.9] { let rim = SKShapeNode(circleOfRadius: 1.55); rim.fillColor = UIColor(white: 1, alpha: 0.12); rim.strokeColor = hex("15130f"); rim.lineWidth = 0.5; rim.position = CGPoint(x: e, y: 54.5); n.addChild(rim) }
      let br = SKSpriteNode(color: hex("15130f"), size: CGSize(width: 1.1, height: 0.45)); br.position = CGPoint(x: 0, y: 54.6); n.addChild(br) }
    if k % 4 == 1 { let sc = SKShapeNode(rect: CGRect(x: -4.7, y: 44.3, width: 9.4, height: 3.2), cornerRadius: 1.4); sc.fillColor = hex(["6a3a34", "3a4a3a", "5a5a6a"][k % 3]); sc.strokeColor = ink; sc.lineWidth = 0.4; n.addChild(sc)
      let tail = SKShapeNode(rect: CGRect(x: 1.6, y: 35.5, width: 2.8, height: 9.6), cornerRadius: 1); tail.fillColor = sc.fillColor; tail.strokeColor = ink; tail.lineWidth = 0.4; n.addChild(tail) }
    // arms, hung from the shoulder so they swing; one sleeve is torn
    for sd in [-1, 1] { let arm = SKShapeNode(rect: CGRect(x: -1.9, y: -19, width: 3.8, height: 19.5), cornerRadius: 1.8); arm.fillColor = coat; arm.strokeColor = ink; arm.lineWidth = 0.7; arm.position = CGPoint(x: CGFloat(sd) * 8.5, y: 45.4); arm.zRotation = CGFloat(sd) * 0.08; arm.name = sd < 0 ? "armL" : "armR"; n.addChild(arm)
      let hand = SKShapeNode(circleOfRadius: 1.9); hand.fillColor = skin; hand.strokeColor = ink; hand.lineWidth = 0.4; hand.position = CGPoint(x: 0, y: -20); arm.addChild(hand)
      let cuff = SKSpriteNode(color: .black, size: CGSize(width: 3.6, height: 1.5)); cuff.alpha = 0.3; cuff.position = CGPoint(x: 0, y: -17.6); arm.addChild(cuff)
      let torn = (k % 2 == 0) == (sd < 0)
      if torn { let rip = SKSpriteNode(color: shirt, size: CGSize(width: 3.2, height: 2.6)); rip.position = CGPoint(x: 0, y: -8.5 - CGFloat(k % 3) * 2); arm.addChild(rip) } }
  }
  // A person as a dark shape against the light: the crowd at the Relay Station.
  func shadowPerson(_ k: Int) -> SKNode { let n = SKNode(), dark = hex("14161a")
    for sx in [-3.1, 3.1] { let lg = SKShapeNode(rect: CGRect(x: sx - 2.4, y: 0, width: 4.8, height: 28), cornerRadius: 2); lg.fillColor = dark; lg.strokeColor = .clear; n.addChild(lg) }
    let wide: CGFloat = k % 2 == 0 ? 15 : 13.4
    let body = SKShapeNode(rect: CGRect(x: -wide / 2, y: 22, width: wide, height: 25), cornerRadius: 3); body.fillColor = dark; body.strokeColor = .clear; n.addChild(body)
    for sx in [-1, 1] { let arm = SKShapeNode(rect: CGRect(x: -1.9, y: -19, width: 3.8, height: 19.5), cornerRadius: 1.8); arm.fillColor = dark; arm.strokeColor = .clear; arm.position = CGPoint(x: CGFloat(sx) * (wide / 2 + 1), y: 45.4); arm.zRotation = CGFloat(sx) * 0.08; n.addChild(arm) }
    let head = SKShapeNode(ellipseOf: CGSize(width: 9.6, height: 11.6)); head.fillColor = dark; head.strokeColor = .clear; head.position = CGPoint(x: 0, y: 54); n.addChild(head)
    if k % 3 == 1 { let bun = SKShapeNode(circleOfRadius: 2.6); bun.fillColor = dark; bun.strokeColor = .clear; bun.position = CGPoint(x: -3, y: 60.3); n.addChild(bun) }
    return n }
}
