import CoreGraphics
import Foundation
import SpriteCatalog

/// Floor Zero's sprites: the three heroes and every kind of zombie, drawn by the game's skeletal figure renderer.
/// Figures are drawn at full screen size (the ground line is at y = 410), so these sprites are large.
public enum FloorZeroSprites: SpriteSet {
    public static let game = "Floor Zero"
    static let g = Game()
    static let r: Renderer = { let r = Renderer(); r.rdt = 100; return r }()

    static func make(_ name: String, _ group: String, _ w: Int, _ h: Int, frames: Int = 1, loop: Double = 1,
                     foot: Double = 10, _ body: @escaping (Canvas, Double, Double, Double) -> Void) -> Sprite {
        return Sprite(game: game, name: name, group: group, width: w, height: h, frames: frames, fps: Double(frames) / loop, scale: 1) { u, s in
            guard let c = Canvas(w: w, h: h, scale: Double(s)) else { return nil }
            body(c, Double(w) / 2, Double(h) - foot, u)
            return c.image()
        }
    }

    public static let sprites: [Sprite] = {
        var out: [Sprite] = []
        let TAU = 2 * PI
        let styles = ["overhead", "backhand", "thrust", "low sweep", "kick", "uppercut", "spin", "jump slam", "launcher", "punch"]
        for tw in TOWERS {
            let who = tw.who.capitalized
            out.append(make(who + " standing", "Heroes", 200, 230, frames: 10, loop: TAU / 2.6) { c, x, y, u in
                let h = g.hero; h.moving = false; h.atkT = -1; h.hurtT = 0; g.t = u * TAU / 2.6; g.supT = -1; g.swapT = -1
                r.figure(c, x, y, 1, 1, r.heroLook(tw), r.heroPose(g))
            })
            out.append(make(who + " running", "Heroes", 200, 230, frames: 12, loop: 0.6) { c, x, y, u in
                let h = g.hero; h.moving = true; h.atkT = -1; h.hurtT = 0; h.walk = u * TAU / 0.042; g.supT = -1; g.swapT = -1
                r.figure(c, x, y, 1, 1, r.heroLook(tw), r.heroPose(g))
                h.moving = false
            })
            for (i, style) in styles.enumerated() {
                let dur = i == 2 ? 0.2 : 0.25
                out.append(make(who + " attack " + style, "Heroes", 260, 240, frames: 8, loop: dur) { c, x, y, u in
                    let h = g.hero; h.moving = false; h.atkT = u * dur; h.atkStyle = i; h.atkI = 0; h.crit = -1; h.hurtT = 0; g.supT = -1; g.swapT = -1
                    r.figure(c, x, y, 1, 1, r.heroLook(tw), r.heroPose(g))
                    h.atkT = -1
                })
            }
        }
        let kinds: [(String, ZKind, Int, Int)] = [("Zombie", .zed, 200, 220), ("Runner", .runner, 200, 220), ("Dog", .dog, 200, 130), ("Rat", .rat, 90, 50),
                                                  ("Bloater", .bloater, 240, 240), ("Boss", .boss, 320, 340), ("Crawler", .crawler, 220, 110),
                                                  ("Spitter", .spitter, 200, 230), ("Crow", .crow, 90, 70), ("Wheelchair", .wheel, 220, 220),
                                                  ("Riot cop", .riot, 230, 230), ("Burner", .burner, 230, 260), ("Screamer", .screamer, 200, 230)]
        for (label, kind, w, h) in kinds {
            let rate = kind == .runner ? 0.05 : (kind == .dog || kind == .rat ? 0.085 : (kind == .crawler ? 0.075 : 0.07))
            for v in 0..<(kind == .zed ? 4 : 1) {
                let seed = 0.13 + Double(v) * 0.21
                out.append(make(label + (kind == .zed ? " \(v + 1)" : "") + " walking", "Zombies", w, h, frames: 12, loop: 1.2,
                                foot: kind == .crow ? 30 : 10) { c, x, y, u in
                    let z = Zed(id: v, kind: kind, x: kind == .crawler ? x + 40 : x, depth: 0, seed: seed)
                    z.face = 1; z.aware = true; z.walk = u * TAU / rate
                    r.drawZed(c, z, y, u * 1.2)
                })
            }
        }
        return out
    }()
}
