import CoreGraphics
import Foundation
import SpriteCatalog

/// Quartzsite Winter's sprites, drawn by the game's own renderer.
/// Its drawing calls take a screen x and a ground line, so a sprite is drawn centred on the canvas with its feet near the bottom.
public enum QuartzsiteSprites: SpriteSet {
    public static let game = "Quartzsite Winter"
    static let g = Game()

    static func make(_ name: String, _ group: String, _ w: Int, _ h: Int, frames: Int = 1, loop: Double = 1,
                     foot: Double = 4, _ body: @escaping (Renderer, Double, Double, Double) -> Void) -> Sprite {
        return Sprite(game: game, name: name, group: group, width: w, height: h, frames: frames, fps: Double(frames) / loop) { u, s in
            guard let c = Canvas(w: w, h: h, scale: s) else { return nil }
            let r = Renderer(game: g, canvas: c)
            r.W = Double(w); r.H = Double(h); r.GY = Double(h) - foot; r.cam = 0; r.NOW = u * loop
            body(r, Double(w) / 2, Double(h) - foot, u)
            return c.image()
        }
    }

    public static let sprites: [Sprite] = {
        var out: [Sprite] = []
        let TAU = 2 * PI
        // ---- the player and folks around camp
        for look in 0..<4 {
            out.append(make("Player look \(look + 1) walking", "People", 30, 40, frames: 10, loop: TAU / 11) { r, x, b, u in
                r.person(x, b, look, 1, u * TAU, true)
            })
        }
        for look in [4, 7, 11, 15, 23, 31, 42, 57] {
            out.append(make("Snowbird \(look)", "People", 30, 40) { r, x, b, _ in r.person(x, b, look, 1, 0, false) })
        }
        out.append(make("Villager (1,000 years ago)", "People", 30, 40) { r, x, b, _ in r.villager(x, b, 3, 0) })
        out.append(make("Hunter (Ice Age)", "People", 34, 40, frames: 10, loop: TAU / 5) { r, x, b, u in r.hunter(x, b, 61, u * TAU) })
        // ---- rigs
        let rigNames = ["Tent", "Minivan", "Full-size van", "Used skoolie", "Class B", "Class C", "Class A"]
        for k in 0..<rigNames.count {
            guard let kind = RigKind(rawValue: k) else { continue }
            let def = RIGS[k]
            let w = Int(def.len) + 30, h = Int(def.high) + 24
            out.append(make(rigNames[k], "Rigs", w, h) { r, x, b, _ in r.rig(kind, x, b, 0, 1) })
            if k > 0 {
                out.append(make(rigNames[k] + " with solar", "Rigs", w, h + 4) { r, x, b, _ in r.rig(kind, x, b, 2, 1) })
            }
        }
        let camperNames = ["Fifth wheel", "Travel trailer", "Airstream", "Truck camper", "Teardrop", "Toy hauler", "Canned-ham trailer",
                           "Box-truck build", "Small travel trailer", "Bus conversion", "Overland pickup", "Expedition truck", "Egg trailer",
                           "1980s mini motorhome", "Pop-top van", "1970s motorhome", "Off-road trailer"]
        for (i, n) in camperNames.enumerated() {
            out.append(make(n, "Rigs", 170, 70) { r, x, b, _ in r.camper(i, x, b, 1, Double(i) * 7 + 3, 1) })
        }
        // ---- toys and other vehicles
        let toyNames = ["Bicycle", "E-bike", "Dirt bike", "Quad", "Used car", "Side-by-side", "Supercharged side-by-side"]
        for (k, n) in toyNames.enumerated() {
            out.append(make(n, "Vehicles", Int(TOYS[k].len) + 24, 40) { r, x, b, _ in r.toy(k, x, b, 1, -1, 0) })
            out.append(make(n + " ridden", "Vehicles", Int(TOYS[k].len) + 24, 46, frames: 8, loop: TAU / 11) { r, x, b, u in r.toy(k, x, b, 1, 1, u * TAU) })
        }
        for brand in 0..<7 {
            out.append(make("Side-by-side brand \(brand + 1)", "Vehicles", 60, 40) { r, x, b, _ in r.sxs(x, b, 1, brand, brand % 3 == 0) })
        }
        out.append(make("Golf cart", "Vehicles", 40, 30) { r, x, b, _ in r.golfCart(x, b, 1, 3) })
        // ---- desert plants
        out.append(make("Saguaro", "Plants", 50, 70) { r, x, b, _ in r.saguaro(x, b, 54, 3, r.SAG, true) })
        out.append(make("Saguaro young", "Plants", 30, 40) { r, x, b, _ in r.saguaro(x, b, 26, 11, r.SAG, true) })
        out.append(make("Saguaro skeleton", "Plants", 50, 60) { r, x, b, _ in r.sagSkeleton(x, b, 46, 5) })
        out.append(make("Teddy bear cholla", "Plants", 30, 34) { r, x, b, _ in r.cholla(x, b, 1, 4) })
        out.append(make("Beavertail", "Plants", 24, 16) { r, x, b, _ in r.beavertail(x, b, 2) })
        out.append(make("Barrel cactus", "Plants", 20, 20) { r, x, b, _ in r.barrel(x, b, 1, 6) })
        out.append(make("Ocotillo", "Plants", 40, 50) { r, x, b, _ in r.ocotillo(x, b, 8) })
        out.append(make("Creosote", "Plants", 36, 26) { r, x, b, _ in r.creosote(x, b, 9) })
        out.append(make("Brittlebush", "Plants", 26, 18) { r, x, b, _ in r.brittlebush(x, b, 10) })
        out.append(make("Palo verde", "Plants", 70, 60) { r, x, b, _ in r.paloverde(x, b, 12) })
        out.append(make("Mesquite", "Plants", 70, 60) { r, x, b, _ in r.mesquite(x, b, 13) })
        out.append(make("Ironwood", "Plants", 70, 60) { r, x, b, _ in r.ironwood(x, b, 14) })
        out.append(make("Cottonwood", "Plants", 80, 90) { r, x, b, _ in r.cottonwood(x, b, 15) })
        out.append(make("Palm", "Plants", 90, 130) { r, x, b, _ in r.palm(x, b, 60, 16) })
        out.append(make("Joshua tree", "Plants", 50, 50) { r, x, b, _ in r.joshua(x, b, 38, 17) })
        out.append(make("Juniper", "Plants", 40, 34) { r, x, b, _ in r.juniper(x, b, 1.1, 18) })
        // ---- desert animals
        out.append(make("Burro", "Animals", 40, 36, frames: 10, loop: 1) { r, x, b, u in r.burro(x, b, u * TAU) })
        out.append(make("Javelina", "Animals", 30, 20, frames: 10, loop: 0.8) { r, x, b, u in r.javelina(x, b, u * TAU) })
        out.append(make("Quail", "Animals", 16, 14, frames: 8, loop: 0.5) { r, x, b, u in r.quail(x, b, u * TAU) })
        out.append(make("Roadrunner", "Animals", 30, 20, frames: 8, loop: 0.5) { r, x, b, u in r.roadrunner(x, b, u * TAU) })
        out.append(make("Coyote", "Animals", 34, 24, frames: 10, loop: 0.8) { r, x, b, u in r.coyote(x, b, u * TAU) })
        out.append(make("Jackrabbit", "Animals", 24, 20, frames: 8, loop: 0.6) { r, x, b, u in r.jackrabbit(x, b, u * TAU) })
        out.append(make("Dog", "Animals", 20, 14, frames: 8, loop: 0.6) { r, x, b, u in r.dog(x, b, 1, u * TAU, false) })
        out.append(make("Bighorn ram", "Animals", 30, 30) { r, x, b, _ in r.bighorn(x, b, 4, true) })
        out.append(make("Bighorn ewe", "Animals", 30, 30) { r, x, b, _ in r.bighorn(x, b, 5, false) })
        out.append(make("Camel", "Animals", 50, 50, frames: 10, loop: 1.2) { r, x, b, u in r.camel(x, b, u * TAU) })
        out.append(make("Hawk", "Animals", 40, 24, frames: 8, loop: 1, foot: 12) { r, x, _, u in r.hawk(x, 10, u * TAU) })
        out.append(make("Owl", "Animals", 20, 24, frames: 8, loop: 2, foot: 12) { r, x, _, u in r.owl(x, 12, u * 2) })
        // ---- the Ice Age, back in time
        out.append(make("Mammoth", "Ice Age", 80, 70, frames: 10, loop: 3) { r, x, b, _ in r.mammoth(x, b, 1, 0) })
        out.append(make("Gomphothere", "Ice Age", 70, 56, frames: 10, loop: 3) { r, x, b, _ in r.gomphothere(x, b, 1, 0) })
        out.append(make("Ancient bison", "Ice Age", 60, 44, frames: 10, loop: 3) { r, x, b, _ in r.bisonAntiquus(x, b, 1, 0) })
        out.append(make("Glyptodont", "Ice Age", 50, 30, frames: 10, loop: 3) { r, x, b, _ in r.glyptodont(x, b, 1, 0) })
        out.append(make("Short-faced bear", "Ice Age", 56, 44, frames: 10, loop: 3) { r, x, b, _ in r.shortFacedBear(x, b, 1, 0) })
        out.append(make("Smilodon", "Ice Age", 50, 34) { r, x, b, _ in r.smilodon(x, b, 1.1) })
        out.append(make("Dire wolf", "Ice Age", 44, 30, frames: 10, loop: 3) { r, x, b, _ in r.direWolf(x, b, 1.1, 0) })
        out.append(make("Ice Age camel", "Ice Age", 50, 50) { r, x, b, _ in r.grazer(x, b, 1.05, 2, true) })
        out.append(make("Ice Age horse", "Ice Age", 50, 44) { r, x, b, _ in r.grazer(x, b, 1, 1, false) })
        // ---- props
        out.append(make("Outhouse", "Props", 36, 40) { r, x, b, _ in r.outhouse(x, b, 1) })
        out.append(make("Rock", "Props", 30, 20) { r, x, b, _ in r.rock(x, b, 8) })
        out.append(make("Clay pot", "Props", 16, 16) { r, x, b, _ in r.pot(x, b, 1) })
        out.append(make("Coin", "Props", 16, 16, foot: 8) { r, x, b, _ in r.coin(x, b, 5) })
        out.append(make("Campfire", "Props", 30, 30, frames: 8, loop: 0.8) { r, x, b, _ in r.fire(x, b) })
        out.append(make("Camel sculpture (tire rims)", "Props", 60, 60) { r, x, b, _ in r.camelSculpture(x, b, 0) })
        out.append(make("Dust devil", "Props", 40, 80, frames: 10, loop: 1.5) { r, x, b, _ in r.dustDevil(x, b) })
        return out
    }()
}
