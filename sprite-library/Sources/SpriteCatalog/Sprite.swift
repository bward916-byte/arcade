import CoreGraphics
import Foundation

/// One hand-drawn sprite from a game: its name, its size in game points, and how to draw it.
/// Sprites that move loop over `frames` pictures; `frame(_:)` gives one, `sheet()` gives them all in a row.
public struct Sprite {
    public let game: String
    public let name: String
    public let group: String
    public let width: Int
    public let height: Int
    public let frames: Int
    public let fps: Double
    /// Draws the sprite at `u` (0..<1 through its loop) at `scale` device pixels per game point.
    public let draw: (_ u: Double, _ scale: Int) -> CGImage?

    public init(game: String, name: String, group: String, width: Int, height: Int,
                frames: Int = 1, fps: Double = 10, draw: @escaping (_ u: Double, _ scale: Int) -> CGImage?) {
        self.game = game; self.name = name; self.group = group
        self.width = width; self.height = height
        self.frames = max(1, frames); self.fps = fps; self.draw = draw
    }

    /// A stable id such as "dustfall-iii/horse-gallop".
    public var id: String { return Sprite.slug(game) + "/" + Sprite.slug(name) }

    public func frame(_ i: Int, scale: Int = 3) -> CGImage? {
        return draw(Double(i % frames) / Double(frames), scale)
    }

    /// Every frame side by side, ready to use as a sprite sheet.
    public func sheet(scale: Int = 3) -> CGImage? {
        let fw = width * scale, fh = height * scale
        let info = CGImageAlphaInfo.premultipliedFirst.rawValue | CGBitmapInfo.byteOrder32Little.rawValue
        guard let cg = CGContext(data: nil, width: fw * frames, height: fh, bitsPerComponent: 8, bytesPerRow: 0,
                                 space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: info) else { return nil }
        for i in 0..<frames {
            if let im = frame(i, scale: scale) { cg.draw(im, in: CGRect(x: i * fw, y: 0, width: fw, height: fh)) }
        }
        return cg.makeImage()
    }

    public static func slug(_ s: String) -> String {
        let low = s.lowercased().map { $0.isLetter || $0.isNumber ? $0 : "-" }
        return String(low).split(separator: "-").joined(separator: "-")
    }
}

/// A group of sprites from one game.
public protocol SpriteSet {
    static var game: String { get }
    static var sprites: [Sprite] { get }
}
