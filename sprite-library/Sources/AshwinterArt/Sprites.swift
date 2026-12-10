import Foundation
import SpriteCatalog

/// Ashwinter's art is pictures already (made by the game's own drawing scripts): this lists them as sprites.
public enum AshwinterSprites: SpriteSet {
    public static let game = "Ashwinter"
    public static let sprites: [Sprite] = PICTURES.map { p in
        Sprite.picture(game: game, name: p.0, group: p.1, width: p.3, height: p.4, scale: p.5,
                       url: Bundle.module.url(forResource: p.2, withExtension: "png", subdirectory: "Res"))
    }
}
