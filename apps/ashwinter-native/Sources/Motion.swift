import SpriteKit
import UIKit

// Small movements that make the screens answer the hand: a button lights where it was pressed, a panel rises into place.
extension GameScene {
  // What was pressed lights for a moment and lets go. Drawn over everything, outside the layer that is cleared when a screen is redrawn.
  func tapFlash(_ r: CGRect) { if shotMode || r.width > W * 0.7 || r.height > H * 0.5 { return }
    let s = SKShapeNode(rect: CGRect(x: -r.width / 2, y: -r.height / 2, width: r.width, height: r.height), cornerRadius: min(8, r.height / 2)); s.fillColor = hex("fff4d8", 0.22); s.strokeColor = hex("fff4d8", 0.5); s.lineWidth = 1
    s.position = CGPoint(x: r.midX, y: r.midY); s.zPosition = 60; s.setScale(0.96); addChild(s)
    s.run(.sequence([.group([.scale(to: 1.04, duration: 0.2), .fadeOut(withDuration: 0.2)]), .removeFromParent()])) }
}
