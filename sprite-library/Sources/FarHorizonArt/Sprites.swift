import CoreGraphics
import Foundation
import SpriteCatalog

/// Far Horizon's sprites: ships, sailors, townsfolk and duelists, drawn by the game's own code.
public enum FarHorizonSprites: SpriteSet {
    public static let game = "Far Horizon"
    static let g = Game()
    static let duel = Duel(foes: 1, boss: false, prize: 0, armed: 1)

    static func make(_ name: String, _ group: String, _ w: Int, _ h: Int, frames: Int = 1, loop: Double = 1, scale: Int = 4,
                     foot: Double = 4, _ body: @escaping (Canvas, Double, Double, Double) -> Void) -> Sprite {
        return Sprite(game: game, name: name, group: group, width: w, height: h, frames: frames, fps: Double(frames) / loop, scale: scale) { u, s in
            guard let c = Canvas(w: w, h: h, scale: s) else { return nil }
            g.T = u * loop; g.rough = 0
            body(c, Double(w) / 2, Double(h) - foot, u)
            return c.image()
        }
    }

    public static let sprites: [Sprite] = {
        var out: [Sprite] = []
        let TAU = 2 * PI
        // ---- ships
        for (label, masts) in [("Sloop", 1), ("Brig", 2), ("Frigate", 3)] {
            out.append(make(label, "Ships", 180, 170, frames: 12, loop: TAU / 1.3, scale: 2, foot: 24) { c, x, y, _ in g.drawShip(c, x, y, 120, masts) })
            out.append(make(label + " furled", "Ships", 180, 170, scale: 2, foot: 24) { c, x, y, _ in g.drawShip(c, x, y, 120, masts, furled: true) })
        }
        out.append(make("Pirate ship", "Ships", 180, 170, frames: 12, loop: TAU / 1.3, scale: 2, foot: 24) { c, x, y, _ in g.drawShip(c, x, y, 120, 2, enemy: true) })
        // ---- sailors on deck
        let coats = [Col(0x1c2a4a), Col(0x5a4a3a), Col(0x8a2a22), Col(0x3a5a3a)]
        for (i, col) in coats.enumerated() {
            out.append(make("Sailor \(i + 1) walking", "Crew", 24, 22, frames: 10, loop: TAU / 13) { c, x, y, u in g.tar(c, x, y, col, 1, walk: u * TAU) })
        }
        out.append(make("Sailor standing", "Crew", 24, 22) { c, x, y, _ in g.tar(c, x, y, coats[0], 1) })
        out.append(make("Sailor hauling", "Crew", 24, 22, frames: 8, loop: 1.6) { c, x, y, u in
            g.tar(c, x, y, coats[1], 1, lean: 0.05, aL: 1.3 + sin(u * TAU) * 0.2, aR: 1.5 - sin(u * TAU) * 0.2)
        })
        out.append(make("Sailor kneeling", "Crew", 24, 22) { c, x, y, _ in g.tar(c, x, y, coats[2], 1, kneel: true) })
        out.append(make("Sailor hurt", "Crew", 24, 22) { c, x, y, _ in g.tar(c, x, y, coats[3], 1, hurt: true) })
        // ---- people in port
        for (i, carry) in [0, 1, 2].enumerated() {
            out.append(make("Townsfolk \(i + 1)", "Port", 30, 30, frames: 10, loop: TAU / 7) { c, x, y, _ in
                g.townie(c, x, y, 1, [Col(0x6a4a3a), Col(0x2e4a6a), Col(0x7a3a2a)][i], 1, 0, carry: carry, dark: 1)
            })
        }
        // ---- duelists: the player and each kind of foe
        let fighters = ["You", "Deckhand", "Bruiser", "Duelist", "Captain", "Cutthroat"]
        for (style, who) in fighters.enumerated() {
            out.append(make(who + " en garde", "Duel", 220, 160, scale: 2, foot: 10) { c, x, y, _ in duel.fighter(c, x - 20, y, 120, 1, Pose(), style) })
            out.append(make(who + " advancing", "Duel", 220, 160, frames: 10, loop: 0.8, scale: 2, foot: 10) { c, x, y, u in
                var p = Pose(); p.walking = true; p.step = u * TAU; duel.fighter(c, x - 20, y, 120, 1, p, style)
            })
            out.append(make(who + " lunging", "Duel", 220, 160, scale: 2, foot: 10) { c, x, y, _ in
                var p = Pose(); p.reach = 1; p.ang = -0.05; p.pang = -0.05; p.lean = 0.3; p.grit = true; duel.fighter(c, x - 20, y, 120, 1, p, style)
            })
            out.append(make(who + " parrying", "Duel", 220, 160, scale: 2, foot: 10) { c, x, y, _ in
                var p = Pose(); p.ang = -1.25; p.pang = -1.25; p.lean = -0.05; p.crouch = 0.2; duel.fighter(c, x - 20, y, 120, 1, p, style)
            })
            out.append(make(who + " beaten", "Duel", 220, 160, scale: 2, foot: 10) { c, x, y, _ in
                var p = Pose(); p.fall = 1; p.limp = 1; p.noSword = true; duel.fighter(c, x - 20, y, 120, 1, p, style)
            })
        }
        return out
    }()
}
