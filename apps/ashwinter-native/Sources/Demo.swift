import SpriteKit
import UIKit

// DEMO from the title: a tour of the game, one scene at a time with a line about each. A tap moves on; it ends back at the title.
// Nothing in it touches the saved game.
let DEMO_STEPS: [(String, String, String)] = [
  ("home", "ash", "The house by day · search it, dig out the rubble, board the door, build at the workbench"),
  ("built", "ash", "A stove, a bed and a radio make it somewhere you can last"),
  ("night", "ash", "After dark · firelight, and someone awake by the door"),
  ("plan", "ash", "Each night you choose · who sleeps, who guards, who goes out"),
  ("map", "ash", "The district · places open up as you find a way through to them"),
  ("walkout", "ash", "The walk out, in the dark, with whatever you are carrying"),
  ("scav", "ash", "Inside · search what is left, creep, hide, and be out before dawn"),
  ("scav_military", "ash", "Some places are guarded, and they do not ask twice"),
  ("raid", "ash", "And some nights they come to you"),
  ("dawn", "ash", "Dawn · what the night cost, and what it brought"),
  ("intro1", "storm", "Five ways the world ends · each with its own town, its own rules, its own way through")
]

extension GameScene {
  func demoStart() { demoI = -1; demoNext() }
  func demoNext() { demoI += 1; childNode(withName: "demo")?.removeFromParent(); cardQ.removeAll()
    guard demoI < DEMO_STEPS.count else { demoStop(); return }
    let st = DEMO_STEPS[demoI]; scav = nil; raidS = nil; shotMode = true; shot(st.0, st.1); game?.noSave = true; demoT = 7
    let n = SKNode(); n.name = "demo"; n.zPosition = 960; addChild(n)
    let bar = SKSpriteNode(color: UIColor(white: 0, alpha: 0.78), size: CGSize(width: W, height: 46)); bar.anchorPoint = .zero; bar.position = CGPoint(x: 0, y: H - 46); n.addChild(bar)
    let l = SKLabelNode(fontNamed: FONTR); l.text = st.2; l.fontSize = min(14, W / 56); l.fontColor = INK; l.verticalAlignmentMode = .center; l.position = CGPoint(x: W / 2, y: H - 20); n.addChild(l)
    let c = SKLabelNode(fontNamed: FONTR); c.text = "DEMO \(demoI + 1) of \(DEMO_STEPS.count) · tap for the next"; c.fontSize = 9.5; c.fontColor = hex("c8a860"); c.verticalAlignmentMode = .center; c.position = CGPoint(x: W / 2, y: H - 37); n.addChild(c)
    n.alpha = 0; n.run(.fadeIn(withDuration: 0.4)) }
  func demoStop() { demoI = -1; childNode(withName: "demo")?.removeFromParent(); shotMode = false; scav = nil; raidS = nil; game = nil; msg = ""; msgT = 0; go(.title) }
}
