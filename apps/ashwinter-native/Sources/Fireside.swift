import SpriteKit
import UIKit

// Evenings by the stove: once a night, when the fire is lit and there is more than one of you, someone tells the others something from before.
// Three for each of them, told in turn; everyone's spirits lift a little.
let MEMORIES: [String: [String]] = [
  "Hank": ["I built my daughter a treehouse the summer she was nine. She never once went up it. The cat lived in it for six years.", "There was a diner on Route 9 that did pie at three in the morning. I used to drive forty minutes for it. Cherry. Never apple.", "My father fixed everything with wire. I swore I'd never do that. Look at this stove."],
  "Willow": ["I ran the city half-marathon four times. Never won. I just liked the bit where the whole street cheers for strangers.", "My grandmother kept bees on a roof in the old town. She said they knew when someone in the house was sad.", "First job: a bakery, four in the morning. The whole street smelled of it by six. I still wake up at four."],
  "Eli": ["The first person I stitched up was my little brother. He fell off a wall. I was eleven and I used my mother's sewing kit.", "Night shifts in the ward, there was a man who sang to the whole floor at two in the morning. Nobody ever complained.", "I wanted to be a pilot. Failed the eye test by one line. One line."],
  "June": ["We had a lemon tree in a pot that went inside every winter. Twenty years. I wonder who's watering it.", "My mother could feed twelve people from one chicken and they'd all leave full. I've been trying to work out how ever since.", "I sang in a choir for a while. I was terrible. They let me stay because I brought the cake."],
  "Bruno": ["I worked the docks. You learn to hear a crane cable about to go. It makes a sound like a held breath.", "My brother and I didn't speak for nine years over a car. A car. I'd give anything for that argument now.", "I once carried a piano up five floors for a woman who then asked us to take it back down. We did. She tipped well."],
  "Mira": ["I used to sit in the library reading room every Sunday. The same seat. The old man across always nodded at me, never a word.", "My little sister collected bus tickets. Shoeboxes of them. Every route in the city.", "We drove to the coast every Easter. Two hours. My dad sang the same three songs the whole way, badly."]
]

extension GameScene {
  func firesideTick(_ g: Game) { guard extraOn("fireside") else { return }; guard mode == .home, !shotMode, g.s.fire > 0, g.alive.count >= 2, g.s.hour >= 19.5 && g.s.hour < 23, g.s.flags["fireside\(g.s.day)"] == nil else { return }
    g.s.flags["fireside\(g.s.day)"] = 1; let told = g.s.flags["told"] ?? 0; g.s.flags["told"] = told + 1
    let who = g.alive[told % g.alive.count], v = g.s.survivors[who]; guard let mem = MEMORIES[v.name] else { return }
    let line = mem[(told / max(1, g.alive.count)) % mem.count]; for k in g.alive { g.s.survivors[k].morale = clamp(g.s.survivors[k].morale + 6, 0, 100) }
    let n = SKNode(); n.zPosition = 940; addChild(n)
    let band = SKSpriteNode(color: .black, size: CGSize(width: W, height: 92)); band.anchorPoint = .zero; band.position = CGPoint(x: 0, y: 62); band.alpha = 0.7; n.addChild(band)
    let warm = SKSpriteNode(texture: softTex); warm.size = CGSize(width: W * 0.9, height: 130); warm.color = hex("ff9a40"); warm.colorBlendFactor = 1; warm.blendMode = .add; warm.alpha = 0.18; warm.position = CGPoint(x: W / 2, y: 70); n.addChild(warm)
    warm.run(.repeatForever(.sequence([.fadeAlpha(to: 0.12, duration: 0.4), .fadeAlpha(to: 0.2, duration: 0.5)])))
    let face = portrait(who, 40); face.position = CGPoint(x: max(safeL, 12) + 50, y: 108); n.addChild(face)
    let nm = SKLabelNode(fontNamed: FONTB); nm.text = v.name.uppercased() + "  ·  BY THE STOVE"; nm.fontSize = 11; nm.fontColor = GOLD; nm.horizontalAlignmentMode = .left; nm.position = CGPoint(x: max(safeL, 12) + 82, y: 132); n.addChild(nm)
    let l = SKLabelNode(fontNamed: FONTR); l.text = "\u{201C}" + line + "\u{201D}"; l.fontSize = 13; l.fontColor = INK; l.numberOfLines = 0; l.preferredMaxLayoutWidth = W - max(safeL, 12) - 120; l.horizontalAlignmentMode = .left; l.verticalAlignmentMode = .top; l.position = CGPoint(x: max(safeL, 12) + 82, y: 124); n.addChild(l)
    n.alpha = 0; n.run(.sequence([.fadeIn(withDuration: 0.6), .wait(forDuration: 9), .fadeOut(withDuration: 0.8), .removeFromParent()])) }
}
