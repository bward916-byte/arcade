import SpriteKit

extension GameScene {
  // Fear shown in how someone holds themselves, never by moving the whole body about. Three ways, dealt by number:
  // crouched low, face in their hands, crying; sat hunched and hugging their knees; standing with their arms wrapped round, rocking slowly.
  // A captured (not live) person has no such poses, so sits or stands cold instead.
  func scaredPose(_ n: SKNode, _ kind: Int) {
    let live = figOf(n) != nil
    switch abs(kind) % 3 {
    case 0: heroSet(n, live ? "cry" : "sit")
    case 1: heroSet(n, live ? "huddle" : "sit")
    default: heroSet(n, live ? "hug" : "cold") }
  }
}
