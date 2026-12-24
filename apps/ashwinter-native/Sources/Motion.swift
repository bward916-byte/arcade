import SpriteKit
import UIKit

// Small movements that make the screens answer the hand: a button lights where it was pressed, a panel rises into place,
// a count jumps when it changes.
extension GameScene {
  // What was pressed lights for a moment and lets go. Drawn over everything, outside the layer that is cleared when a screen is redrawn.
  func tapFlash(_ r: CGRect) { if shotMode || r.width > W * 0.7 || r.height > H * 0.5 { return }
    let s = SKShapeNode(rect: CGRect(x: -r.width / 2, y: -r.height / 2, width: r.width, height: r.height), cornerRadius: min(8, r.height / 2)); s.fillColor = hex("fff4d8", 0.22); s.strokeColor = hex("fff4d8", 0.5); s.lineWidth = 1
    s.position = CGPoint(x: r.midX, y: r.midY); s.zPosition = 60; s.setScale(0.96); addChild(s)
    s.run(.sequence([.group([.scale(to: 1.04, duration: 0.2), .fadeOut(withDuration: 0.2)]), .removeFromParent()])) }
}

// What the house holds, as last shown: a count that has changed since jumps, and the change floats up from it
var HUD_LAST: [String: Int] = [:], HUD_GAME: ObjectIdentifier? = nil
extension GameScene {
  func countPop(_ key: String, _ n: Int, _ l: SKLabelNode) { guard let g = game else { return }
    if HUD_GAME != ObjectIdentifier(g) { HUD_GAME = ObjectIdentifier(g); HUD_LAST = [:] }   // another game: nothing to compare with yet
    defer { HUD_LAST[key] = n }
    guard !shotMode, let old = HUD_LAST[key], old != n else { return }
    let up = n > old; l.setScale(1.5); l.fontColor = up ? GREEN : RED; let back = SKAction.scale(to: 1, duration: 0.35); back.timingMode = .easeOut
    l.run(.sequence([back, .run { l.fontColor = n > 0 ? INK : DIM }]))
    let f = SKLabelNode(text: (up ? "+" : "−") + "\(abs(n - old))"); f.fontName = FONTB; f.fontSize = 13; f.fontColor = up ? GREEN : RED; f.verticalAlignmentMode = .center; f.horizontalAlignmentMode = .left
    f.position = CGPoint(x: l.position.x, y: l.position.y + 14); f.zPosition = 60; addChild(f)
    f.run(.sequence([.group([.moveBy(x: 0, y: 16, duration: 0.9), .sequence([.wait(forDuration: 0.5), .fadeOut(withDuration: 0.4)])]), .removeFromParent()])) }
}

// True while a screen is being drawn for the first time since another one was up (not when it is only drawn again after a tap):
// the moment for things on it to arrive.
var SCREEN_FRESH = false
// The choice last made on the night menu (its row and which of the three), so the button that took it can answer.
var PLAN_POP = ""

extension GameScene {
  // What was added to a panel since `idx` comes in from the top down, each row a moment after the one above it.
  func cascade(from idx: Int, top: CGFloat, span: CGFloat) { guard SCREEN_FRESH, idx < ui.children.count else { return }
    for n in ui.children[idx...] { let fr = n.calculateAccumulatedFrame(); guard fr.height < span * 0.8 else { continue }   // the big backings stay put
      let a = n.alpha, d = Double(max(0, min(1, (top - fr.midY) / max(1, span)))) * 0.4; n.alpha = 0; n.run(.sequence([.wait(forDuration: 0.08 + d), .fadeAlpha(to: a, duration: 0.2)])) } }
  // The same, spreading outward from a point: the places on the map come up nearest first.
  func cascade(from idx: Int, around c: CGPoint, reach: CGFloat) { guard SCREEN_FRESH, idx < ui.children.count else { return }
    for n in ui.children[idx...] { let fr = n.calculateAccumulatedFrame(), a = n.alpha, d = Double(min(1, hypot(fr.midX - c.x, fr.midY - c.y) / max(1, reach))) * 0.55
      n.alpha = 0; n.run(.sequence([.wait(forDuration: 0.1 + d), .fadeAlpha(to: a, duration: 0.22)])) } }
  // Taking a blow out in a place: the edges of the sight go red for a moment.
  func hitFlash(_ big: Bool) { guard !shotMode else { return }; childNode(withName: "hitfl")?.removeFromParent()
    let v = SKSpriteNode(texture: vignetteTex()); v.name = "hitfl"; v.size = CGSize(width: W, height: H); v.anchorPoint = .zero; v.position = .zero; v.color = hex("c81e14"); v.colorBlendFactor = 1; v.zPosition = 900; v.alpha = big ? 0.85 : 0.6; addChild(v)
    v.run(.sequence([.fadeOut(withDuration: big ? 0.7 : 0.45), .removeFromParent()])) }
}

// How long each bar on the people's cards was when last drawn (person and bar), so a change can be shown as one.
var CARD_BARS: [String: Double] = [:]

// Who has just eaten (their place among the survivors), so the food can be shown going to them; -1 when nobody.
var HUD_FLY = -1
var HUD_FLY_ITEM = "canned"   // and what it was

// What has just been built in the house, until its arrival has been shown.
var BUILT_FX = ""

extension GameScene {
  // Something newly built: dust rolls out from its foot and settles, and a few bright flecks jump from the last blows of the hammer.
  func builtFx() { let id = BUILT_FX; BUILT_FX = ""; guard !shotMode, let sp = SPOTS.first(where: { $0.id == id }) else { return }
    let c = CGPoint(x: hx + hw * sp.x, y: fy(sp.floor) + 6)
    for k in 0..<9 { let d = SKSpriteNode(texture: softTex); d.color = hex("b8a890"); d.colorBlendFactor = 1; d.size = CGSize(width: 16, height: 12); d.alpha = 0; d.position = CGPoint(x: c.x + CGFloat(k - 4) * 3, y: c.y + CGFloat(k % 3) * 3); d.zPosition = 30; world.addChild(d)
      let dx = CGFloat(k - 4) * 9, mv = SKAction.moveBy(x: dx, y: 10 + CGFloat(k % 4) * 5, duration: 1.1); mv.timingMode = .easeOut
      d.run(.sequence([.wait(forDuration: Double(k % 3) * 0.05), .group([mv, .scale(to: 2.6, duration: 1.1), .sequence([.fadeAlpha(to: 0.5, duration: 0.15), .fadeOut(withDuration: 0.95)])]), .removeFromParent()])) }
    for k in 0..<7 { let s = SKSpriteNode(color: hex("ffd890"), size: CGSize(width: 1.6, height: 1.6)); s.blendMode = .add; s.position = CGPoint(x: c.x, y: c.y + 14); s.zPosition = 31; world.addChild(s)
      let a = Double(k) / 7 * Double.pi, up = SKAction.moveBy(x: CGFloat(cos(a)) * 26, y: CGFloat(sin(a)) * 22 + 6, duration: 0.3), down = SKAction.moveBy(x: CGFloat(cos(a)) * 8, y: -26, duration: 0.35); up.timingMode = .easeOut; down.timingMode = .easeIn
      s.run(.sequence([up, .group([down, .fadeOut(withDuration: 0.35)]), .removeFromParent()])) } }
}
