@_exported import SpriteCatalog
@_exported import Dustfall3Art
@_exported import DunefallArt
@_exported import QuartzsiteArt
@_exported import FloorZeroArt
@_exported import FarHorizonArt
@_exported import BroadsideArt

/// Every hand-drawn sprite from the native games, in one place.
public enum SpriteLibrary {
    public static var sets: [(String, [Sprite])] {
        return [
            (Dustfall3Sprites.game, Dustfall3Sprites.sprites),
            (DunefallSprites.game, DunefallSprites.sprites),
            (QuartzsiteSprites.game, QuartzsiteSprites.sprites),
            (FloorZeroSprites.game, FloorZeroSprites.sprites),
            (FarHorizonSprites.game, FarHorizonSprites.sprites),
            (BroadsideSprites.game, BroadsideSprites.sprites),
        ]
    }
    public static var all: [Sprite] { return sets.flatMap { $0.1 } }
    public static func sprite(_ id: String) -> Sprite? { return all.first { $0.id == id } }
}
