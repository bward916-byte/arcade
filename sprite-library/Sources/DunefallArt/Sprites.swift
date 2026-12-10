import CoreGraphics
import Foundation
import SpriteCatalog

/// Dunefall's sprites, drawn by the game's own renderer.
/// The renderer draws in world space; with `cam` at 0 a world x is a screen x, so a sprite is drawn at the canvas centre.
public enum DunefallSprites: SpriteSet {
    public static let game = "Dunefall"
    static let g = Game()
    static let spare = Canvas(w: 4, h: 4, scale: 1)!

    static func make(_ name: String, _ group: String, _ w: Int, _ h: Int, frames: Int = 1, loop: Double = 1,
                     foot: Double = 4, _ body: @escaping (Renderer, Double, Double) -> Void) -> Sprite {
        return Sprite(game: game, name: name, group: group, width: w, height: h, frames: frames, fps: Double(frames) / loop) { u, s in
            guard let c = Canvas(w: w, h: h, scale: s) else { return nil }
            let r = Renderer(game: g, canvas: c, overlay: spare)
            r.W = Double(w); r.H = Double(h); r.GY = Double(h) - foot; r.cam = 0; r.NOW = u * loop
            body(r, Double(w) / 2, u)
            return c.image()
        }
    }

    public static let sprites: [Sprite] = {
        var out: [Sprite] = []
        let TAU = 2 * PI
        // ---- the player: a camel rider in white and gold
        for (label, trot, gal, amp, loop) in [("standing", false, false, 0.0, 3.0), ("walking", false, false, 0.8, 1.2), ("trotting", true, false, 1.0, 0.9), ("galloping", false, true, 1.15, 0.7)] {
            out.append(make("Camel rider " + label, "Player", 60, 56, frames: amp == 0 ? 1 : 12, loop: loop) { r, x, u in
                var co = CamelOpt()
                co.trot = trot; co.gallop = gal; co.saddle = Col(0x9c6650); co.plain = true
                _ = r.camel(x, 1, u * TAU, amp, co) { by in
                    r.rider(x - 1, by, 1, RiderOpt(robe: Col(0xf6efdc), skin: Col(0xb8804e), turban: GOLD, sash: TEAL, veil: nil, fl: amp / 1.15, jewel: true))
                }
            })
        }
        // ---- camels
        out.append(make("Camel kneeling", "Animals", 50, 40) { r, x, _ in var o = CamelOpt(); o.kneel = 1; _ = r.camel(x, 1, 0, 0, o) })
        out.append(make("Camel grazing", "Animals", 50, 40) { r, x, _ in var o = CamelOpt(); o.graze = 1; _ = r.camel(x, 1, 0, 0, o) })
        out.append(make("Pack camel", "Animals", 50, 44, frames: 12, loop: 1.2) { r, x, u in
            var o = CamelOpt(); o.plain = true; o.load = Col(0xb89a6a); _ = r.camel(x, 1, u * TAU, 0.8, o)
        })
        out.append(make("Camel rearing", "Animals", 50, 48) { r, x, _ in var o = CamelOpt(); o.rear = 1; _ = r.camel(x, 1, 0, 0, o) })
        // ---- townsfolk, each one made from who they are
        let roles: [(String, Role)] = [("Townsfolk", .folk), ("Digger", .digger), ("Guard", .guard), ("Herder", .herder)]
        for (label, role) in roles {
            for id in [1, 4, 7] {
                out.append(make("\(label) \(id) walking", "People", 30, 34, frames: 10, loop: TAU / 10) { r, x, u in
                    let f = Folk(id: id, x: x, dir: 1, role: role)
                    f.moving = true; f.walk = u * TAU / 10
                    r.folk(f)
                })
            }
            out.append(make("\(label) standing", "People", 30, 34) { r, x, _ in r.folk(Folk(id: 2, x: x, dir: 1, role: role)) })
        }
        out.append(make("Townsfolk cheering", "People", 30, 40, frames: 8, loop: 0.6) { r, x, u in
            let f = Folk(id: 3, x: x, dir: 1, role: .folk); f.cheer = 0.05 + u * 0.57; r.folk(f)
        })
        // ---- raiders
        for (label, kind, w, h) in [("Bandit", RaidKind.bandit, 34, 34), ("Raider on camel", .rider, 60, 56), ("Raider chief", .boss, 80, 76), ("Mummy", .mummy, 30, 34)] {
            out.append(make(label, "Raiders", w, h, frames: 10, loop: kind == .mummy ? 1.2 : 0.7) { r, x, u in
                let rd = Raider(id: 1, kind: kind, x: x, side: -1, hp: 3)
                rd.walk = u * (kind == .mummy ? TAU / 5 : TAU / 10)
                r.raider(rd)
            })
        }
        // ---- small animals
        out.append(make("Goat walking", "Animals", 24, 20, frames: 8, loop: TAU / 12) { r, x, u in
            let gt = Goat(x: x); gt.kid = false; gt.moving = true; gt.walk = u * TAU / 12; r.goat(gt)
        })
        out.append(make("Goat kid", "Animals", 20, 16) { r, x, _ in r.goat(Goat(x: x)) })
        out.append(make("Cat walking", "Animals", 20, 14, frames: 8, loop: TAU / 14) { r, x, u in
            g.cat = (x: x, tx: x, dir: 1, t: 0, walk: u * TAU / 14, moving: true); r.cat()
        })
        out.append(make("Cat sitting", "Animals", 20, 16) { r, x, _ in g.cat = (x: x, tx: x, dir: 1, t: 0, walk: 0, moving: false); r.cat() })
        out.append(make("Hare", "Animals", 20, 16, frames: 8, loop: 0.6) { r, x, u in
            let h = Hare(x: x, west: false); h.hop = 0.01 + u * PI; r.hare(h)
        })
        // ---- plants and props
        out.append(make("Date palm", "Plants", 50, 60) { r, x, _ in r.palm(x, 40, 1, 7, true) })
        out.append(make("Palm", "Plants", 50, 60) { r, x, _ in r.palm(x, 34, 1, 21, false) })
        out.append(make("Fire", "Props", 20, 24, frames: 8, loop: 0.5, foot: 4) { r, x, _ in r.fire(x, Double(20), 1) })
        out.append(make("Dust devil", "Props", 40, 70, frames: 10, loop: 1.4) { r, x, u in r.devil(x, r.GY, 60, u * TAU, 3) })
        out.append(make("Urn", "Props", 16, 16) { r, x, _ in r.urn(Urn(x: x, n: 1)) })
        // ---- buildings: every level from empty plot to the top
        let town: [BType] = [.market, .tea, .guard, .pen, .well, .temple, .gw, .bank]
        for t in town {
            guard let d = DEF[t] else { continue }
            for lv in 0...d.cost.count {
                let tall = d.h[min(lv, d.h.count - 1)]
                let w = Int(d.w) + 40, h = Int(tall) + 50
                out.append(make(d.name.capitalized + (lv == 0 ? " (plot)" : " level \(lv)"), "Buildings", w, h) { r, x, _ in
                    let b = Building(t, x - d.w / 2); b.level = lv; b.hp = 99; r.front(b)
                })
            }
        }
        for (t, draw) in [(BType.sphinx, { (r: Renderer, b: Building) in r.sphinx(b) }), (.tomb, { r, b in r.tomb(b) }),
                          (.hermit, { r, b in r.hermit(b) }), (.btemple, { r, b in r.btemple(b) }), (.dock, { r, b in r.dock(b) })] {
            guard let d = DEF[t] else { continue }
            for lv in 0...d.cost.count {
                let w = Int(d.w) + 40, h = Int(d.h.max() ?? 40) + 50
                out.append(make(d.name.capitalized + " level \(lv)", "Sites", w, h) { r, x, _ in
                    let b = Building(t, x - d.w / 2); b.level = lv; draw(r, b)
                })
            }
        }
        return out
    }()
}
