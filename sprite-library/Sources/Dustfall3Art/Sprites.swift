import CoreGraphics
import Foundation
import SpriteCatalog

/// Dustfall III's sprites, drawn by the game's own renderer.
public enum Dustfall3Sprites: SpriteSet {
    public static let game = "Dustfall III"

    /// The renderer draws in world space on a 400 x 185 screen with the ground at `GY`.
    /// A sprite is shot by placing its foot at x = 200 on the ground line and shifting the canvas under it.
    static let g: Game = { let g = Game(); g.cam = 0; return g }()
    static let X = 200.0

    static func shot(_ w: Int, _ h: Int, _ scale: Int, clock: Double, foot: Double = 4, x: Double = X,
                     _ body: (Renderer) -> Void) -> CGImage? {
        guard let c = Canvas(w: w, h: h, scale: scale) else { return nil }
        g.cam = 0
        g.clock = clock
        c.translate(Double(w) / 2 - x, Double(h) - foot - g.GY)
        body(Renderer(game: g, canvas: c))
        return c.image()
    }

    static func make(_ name: String, _ group: String, _ w: Int, _ h: Int, frames: Int = 1, loop: Double = 1,
                     foot: Double = 4, _ body: @escaping (Renderer, Double) -> Void) -> Sprite {
        return Sprite(game: game, name: name, group: group, width: w, height: h, frames: frames,
                      fps: Double(frames) / loop) { u, s in
            shot(w, h, s, clock: u * loop, foot: foot) { r in body(r, u) }
        }
    }

    static let coats: [(String, UInt32, UInt32)] = [("bay", 0x9a5a34, 0x4a2a18), ("palomino", 0xc9a36a, 0x8a6a40),
                                                    ("grey", 0x8a8480, 0x4a4642), ("black", 0x3a3230, 0x1c1816)]

    public static let sprites: [Sprite] = {
        var out: [Sprite] = []
        // ---- the rider
        for (label, speed, loop) in [("standing", 0.0, 4.0), ("walking", 30.0, 2 * PI / (30 * 0.085) / 2), ("galloping", 110.0, 2 * PI / (110 * 0.085) / 1.15)] {
            out.append(make("Rider " + label, "Player", 60, 62, frames: speed == 0 ? 1 : 12, loop: loop) { r, u in
                g.px = X; g.pvx = speed; g.pdir = 1; g.pphase = speed == 0 ? 0 : u * 2 * PI / (speed > 55 ? 1.15 : 2)
                g.gunT = 0; g.tossT = 0; g.hurtT = 0; g.reloadT = 0; g.wind = 1
                r.rider()
            })
        }
        out.append(make("Rider shooting", "Player", 70, 62) { r, _ in
            g.px = X; g.pvx = 0; g.pdir = 1; g.pphase = 0; g.gunT = 0.1; g.hurtT = 0; g.reloadT = 0; g.wind = 1
            r.rider()
            g.gunT = 0
        })
        // ---- horses
        for (label, coat, dark) in coats {
            out.append(make("Horse \(label) galloping", "Animals", 60, 40, frames: 12, loop: 0.8) { r, u in
                _ = r.horse(X, 1, u * 2 * PI / 1.15, 110, Col(coat), Col(dark))
            })
            out.append(make("Horse \(label) walking", "Animals", 60, 40, frames: 12, loop: 1.2) { r, u in
                _ = r.horse(X, 1, u * PI, 30, Col(coat), Col(dark))
            })
        }
        out.append(make("Horse standing (tack)", "Animals", 60, 40, loop: 6) { r, _ in
            _ = r.horse(X, 1, 0, 0, Col(0x9a5a34), Col(0x4a2a18), tack: true)
        })
        // ---- cattle
        for (label, seed, s, horns) in [("Longhorn", 0.0, 1.0, true), ("Cow brown", 1.0, 1.0, false), ("Cow spotted", 2.0, 1.0, false), ("Calf", 1.0, 0.6, false)] {
            out.append(make(label + " walking", "Animals", 50, 34, frames: 10, loop: 2 * PI / 12) { r, u in
                r.cowAt(X, 1, s, seed, u * 2 * PI, horns: horns)
            })
        }
        // ---- townsfolk
        let roles: [(String, Role, Double, Bool)] = [("Townsman", .folk, 0, false), ("Townswoman", .folk, 1, false), ("Townsman bowler", .folk, 3, false),
                                                     ("Deputy", .deputy, 2, false), ("Miner", .miner, 4, false), ("Rancher", .rancher, 6, false),
                                                     ("Drifter", .folk, 8, true)]
        for (label, role, seed, ragged) in roles {
            out.append(make(label + " walking", "People", 30, 34, frames: 10, loop: 2 * PI / 9) { r, u in
                r.person(X, u * 2 * PI, 1, true, seed, role, false, ragged: ragged)
            })
            out.append(make(label + " standing", "People", 30, 34) { r, _ in
                r.person(X, 0, 1, false, seed, role, false, ragged: ragged)
            })
        }
        out.append(make("Worker hammering", "People", 34, 36, frames: 10, loop: 2 * PI / 9) { r, _ in
            r.person(X, 0, 1, false, 5, .folk, true)
        })
        // ---- outlaws
        for (label, rider, boss) in [("Outlaw riding", true, false), ("Outlaw on foot", false, false), ("Outlaw boss", false, true)] {
            out.append(make(label, "Outlaws", 60, 50, frames: 12, loop: 2 * PI / 10) { r, u in
                let b = Bandit(x: X, rider: rider, side: -1, hp: 3)
                b.boss = boss; b.st = 0; b.phase = u * 2 * PI
                r.bandit(b)
            })
        }
        // ---- plants and rocks
        out.append(make("Saguaro", "Plants", 24, 40) { r, _ in r.cactus(X, 30) })
        out.append(make("Cottonwood", "Plants", 30, 40) { r, _ in r.tree(X, 34) })
        out.append(make("Pine", "Plants", 30, 46) { r, _ in r.pine(X, 40, snow: false) })
        out.append(make("Pine in snow", "Plants", 30, 46) { r, _ in r.pine(X, 40, snow: true) })
        out.append(make("Brush", "Plants", 20, 14) { r, _ in r.brush(X) })
        out.append(make("Rock", "Scenery", 24, 16) { r, _ in r.rock(X, 9) })
        out.append(make("Rock spire", "Scenery", 30, 64) { r, _ in r.spire(X, 58) })
        // ---- props
        out.append(make("Campfire", "Props", 24, 24, frames: 8, loop: 0.6) { r, _ in r.campfire(X, 1) })
        out.append(make("Coin", "Props", 12, 12, frames: 8, loop: 2 * PI / 4, foot: 6) { r, _ in r.coinAt(X, g.GY) })
        // ---- buildings, from burned-out shell to fully built
        let kinds: [BType] = [.store, .saloon, .sheriff, .stable, .bank, .bordello, .doctor, .church, .forge, .telegraph, .station, .hall]
        for t in kinds {
            guard let d = DEFS[t] else { continue }
            for lv in 0...d.cost.count {
                let bw = Int(d.w) + 40, bh = Int(d.h + Double(max(0, lv - 1)) * 5) + 60
                let name = d.name.capitalized + (lv == 0 ? " (ruin)" : " level \(lv)")
                out.append(make(name, "Buildings", bw, bh, loop: 1) { r, _ in
                    let bl = Building(t, X - d.w / 2)
                    bl.level = lv
                    r.building(bl, 0)
                })
            }
        }
        return out
    }()
}
