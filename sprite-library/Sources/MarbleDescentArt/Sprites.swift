import Foundation
import SpriteCatalog

/// Marble Descent's art is pictures already (made by the game's own drawing scripts): this lists them as sprites.
public enum MarbleDescentSprites: SpriteSet {
    public static let game = "Marble Descent"
    public static let sprites: [Sprite] = PICTURES.map { p in
        Sprite.picture(game: game, name: p.0, group: p.1, width: p.3, height: p.4, scale: p.5,
                       url: Bundle.module.url(forResource: p.2, withExtension: "png", subdirectory: "Res"))
    }
}
