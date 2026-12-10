import CoreGraphics
import Foundation
import ImageIO
import SpriteCatalog

/// Broadside's sprites: the painted character sheets the islanders use, and the code-drawn town, trees and ships.
public enum BroadsideSprites: SpriteSet {
    public static let game = "Broadside"
    static let g: Game = { let g = Game(); g.camS = 1; return g }()
    static let WX = 900.0

    /// Puts world x `WX` at the canvas centre and the ground under it `foot` points above the bottom edge.
    static func make(_ name: String, _ group: String, _ w: Int, _ h: Int, frames: Int = 1, loop: Double = 1, scale: Int = 3,
                     foot: Double = 6, land: Bool = false, sea: Bool = false, _ body: @escaping (Canvas, Double, Double) -> Void) -> Sprite {
        return Sprite(game: game, name: name, group: group, width: w, height: h, frames: frames, fps: Double(frames) / loop, scale: scale) { u, s in
            guard let c = Canvas(w: w, h: h, scale: s) else { return nil }
            g.W = Double(w); g.H = Double(h); g.camS = 1; g.camX = WX; g.tod = 0.4; g.T = u * loop
            let gy = sea ? g.wave(WX) : (land ? g.groundLand(WX) : g.ground(WX))
            g.baseY = Double(h) - foot - gy
            body(c, WX, u)
            return c.image()
        }
    }

    static func sheet(_ file: String) -> CGImage? {
        guard let url = Bundle.module.url(forResource: file, withExtension: "png"),
              let src = CGImageSourceCreateWithURL(url as CFURL, nil) else { return nil }
        return CGImageSourceCreateImageAtIndex(src, 0, nil)
    }

    /// One row of a painted 16-frame character sheet (192 x 227 pixels a frame).
    static func painted(_ file: String, _ label: String, row: Int) -> Sprite {
        return Sprite(game: game, name: label, group: "Painted characters", width: 96, height: 114, frames: 16, fps: 12, scale: 2) { u, s in
            guard let im = sheet(file), let f = im.cropping(to: CGRect(x: Int(u * 16) * 192, y: row * 227, width: 192, height: 227)) else { return nil }
            let info = CGImageAlphaInfo.premultipliedFirst.rawValue | CGBitmapInfo.byteOrder32Little.rawValue
            guard let cg = CGContext(data: nil, width: 96 * s, height: 114 * s, bitsPerComponent: 8, bytesPerRow: 0,
                                     space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: info) else { return nil }
            cg.interpolationQuality = .high
            cg.draw(f, in: CGRect(x: 0, y: 0, width: 96 * s, height: 114 * s))
            return cg.makeImage()
        }
    }

    public static let sprites: [Sprite] = {
        var out: [Sprite] = []
        let TAU = 2 * PI
        // ---- the painted sheets the player and townsfolk are drawn from
        let sheets: [(String, String, Int)] = [("boy", "Boy", 3), ("captain", "Captain", 3), ("sailor", "Sailor", 3), ("mate", "Mate", 2),
                                               ("mate2", "Mate (red)", 2), ("merchant", "Merchant", 2), ("towns", "Townsman", 2),
                                               ("towns2", "Townsman (blue)", 2), ("worker", "Worker", 2)]
        
        for (file, label, rows) in sheets {
            for r in 0..<rows {
                let what = rows == 3 ? ["walking", "running", "standing"][r] : ["walking", "standing"][r]
                out.append(painted("hero_" + file, label + " " + what, row: r))
                out.append(painted("hero_" + file + "_night", label + " " + what + " (night)", row: r))
            }
        }
        // ---- the code-drawn islanders the game falls back on
        let folk: [(String, UInt32, UInt32, Int, Bool)] = [("Islander", 0x4e6b3a, 0x3a3d52, 0, false), ("Merchant", 0xd9d2c0, 0x5a4632, 1, false),
                                                           ("Deckhand", 0x3a4a5a, 0x2a2a30, 2, false), ("Smith", 0x4a3a30, 0x4a3d32, 0, true)]
        for (label, shirt, pants, hat, work) in folk {
            out.append(make(label + " (drawn) walking", "Islanders", 40, 56, frames: 10, loop: 0.7, land: true) { c, wx, u in
                g.heroOn = false; g.drawFolk(c, wx, 1, 1, u * TAU, true, shirt, pants, hat, 0x6a5a42, false); g.heroOn = true
            })
            out.append(make(label + " (drawn)", "Islanders", 40, 56, frames: work ? 10 : 1, loop: work ? TAU / 5 : 1, land: true) { c, wx, _ in
                g.heroOn = false; g.drawFolk(c, wx, 1, 1, 0, false, shirt, pants, hat, 0x6a5a42, work); g.heroOn = true
            })
        }
        // ---- sea battle crew
        for (label, hat, coat) in [("Pirate", true, Col(0x2a2a3a)), ("Sailor", false, Col(0x2e4a6a))] {
            out.append(make(label + " cutlass swing", "Battle crew", 50, 44, frames: 8, loop: 0.5, foot: 4) { _c, _, u in
                g.seaMan(_c, 25, 40, 1, 1, coat, hat, sin(u * TAU) * 0.5 + 0.5, 0)
            })
            out.append(make(label + " lunge", "Battle crew", 60, 44, foot: 4) { _c, _, _ in g.seaMan(_c, 22, 40, 1, 1, coat, hat, 0.6, 1) })
        }
        // ---- trees, rocks and town
        for seed in [0.0, 1.0, 2.0] {
            out.append(make("Tree \(Int(seed) + 1)", "Scenery", 90, 100, frames: 10, loop: TAU / 0.7, scale: 2) { c, wx, _ in g.drawTree(c, wx, 70, seed) })
        }
        out.append(make("Cypress", "Scenery", 30, 70, scale: 2) { c, wx, _ in g.drawCypress(c, wx, 56) })
        out.append(make("Rock", "Scenery", 40, 24) { c, wx, _ in g.drawRock(c, wx, 12, 3) })
        out.append(make("Street lamp", "Scenery", 30, 50) { c, wx, _ in g.drawLamp(c, wx, 1) })
        let houses: [(String, HouseStyle, Double, Double)] = [
            ("Hut", HouseStyle(wall: "wood", roof: "thatch", rh: 13, wins: [(12, -18)]), 46, 24),
            ("Cottage", HouseStyle(wall: "plaster", roof: "thatch", rh: 15, wins: [(-14, -22)], chimney: true), 56, 28),
            ("Wood house", HouseStyle(wall: "wood", roof: "wood", rh: 16, wins: [(-22, -26)]), 72, 34),
            ("Stone house", HouseStyle(wall: "stone", roof: "wood", rh: 14, wins: [(-20, -24)]), 70, 38),
            ("Town house", HouseStyle(wall: "plaster", roof: "tile", rh: 16, wins: [(-14, -22), (14, -22)], chimney: true, timber: true), 64, 44),
            ("Stone hall", HouseStyle(wall: "stone", roof: "tile", rh: 18, wins: [(16, -22), (-16, -22)], chimney: true), 80, 46)]
        for (label, st, w, h) in houses {
            out.append(make(label, "Buildings", Int(w) + 90, Int(h + st.rh) + 30, scale: 2) { c, wx, _ in g.drawHouse(c, wx, w, h, st, 1) })
        }
        // ---- ships at anchor
        out.append(make("Your ship", "Ships", 220, 200, frames: 12, loop: TAU / 1.2, scale: 2, foot: 40, sea: true) { c, wx, _ in
            g.drawAnchoredShip(c, wx, 1, 2, Col(0x6b4423), Col(0xeadfc4), Col(0x1f4a9c), 1, true)
        })
        out.append(make("Your ship (three masts)", "Ships", 220, 220, frames: 12, loop: TAU / 1.2, scale: 2, foot: 40, sea: true) { c, wx, _ in
            g.drawAnchoredShip(c, wx, 1, 3, Col(0x6b4423), Col(0xeadfc4), Col(0x1f4a9c), 1, true)
        })
        out.append(make("Pirate ship", "Ships", 220, 200, frames: 12, loop: TAU / 1.2, scale: 2, foot: 40, sea: true) { c, wx, _ in
            g.drawAnchoredShip(c, wx, 1, 2, Col(0x241812), Col(0x4a3a36), Col(0xb02020), 1, true)
        })
        out.append(make("Merchantman", "Ships", 220, 220, frames: 12, loop: TAU / 1.2, scale: 2, foot: 40, sea: true) { c, wx, _ in
            g.drawAnchoredShip(c, wx, 1, 3, Col(0x7a2a1a), Col(0xf2ead6), Col(0xe8c040), 1, true)
        })
        out.append(make("Sloop", "Ships", 120, 110, frames: 12, loop: 3, scale: 2, foot: 30, sea: true) { c, wx, _ in g.drawSloop(c, wx, 1) })
        return out
    }()
}
