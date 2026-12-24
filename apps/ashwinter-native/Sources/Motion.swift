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
