import CoreGraphics
import Foundation
import ImageIO
import UniformTypeIdentifiers
import XCTest
import HandDrawnSprites

/// Renders every sprite to a PNG sheet plus a manifest, for the gallery page.
/// Output goes to $GALLERY_OUT (set TEST_RUNNER_GALLERY_OUT when running xcodebuild test).
final class GalleryTests: XCTestCase {
    func testRenderGallery() throws {
        let outPath = ProcessInfo.processInfo.environment["GALLERY_OUT"] ?? NSTemporaryDirectory() + "gallery"
        let out = URL(fileURLWithPath: outPath)
        try FileManager.default.createDirectory(at: out, withIntermediateDirectories: true)
        let scale = 4
        var manifest: [[String: Any]] = []
        for (game, sprites) in SpriteLibrary.sets {
            for s in sprites {
                print("render", s.id)
                let file = s.id.replacingOccurrences(of: "/", with: "__") + ".png"
                guard let im = s.sheet(scale: scale) else { XCTFail("no image for \(s.id)"); continue }
                let url = out.appendingPathComponent(file)
                guard let dst = CGImageDestinationCreateWithURL(url as CFURL, UTType.png.identifier as CFString, 1, nil) else { continue }
                CGImageDestinationAddImage(dst, im, nil)
                CGImageDestinationFinalize(dst)
                manifest.append(["id": s.id, "game": game, "name": s.name, "group": s.group, "w": s.width, "h": s.height,
                                 "frames": s.frames, "fps": s.fps, "scale": scale, "file": file])
                let data = try JSONSerialization.data(withJSONObject: manifest, options: [.prettyPrinted])
                try data.write(to: out.appendingPathComponent("manifest.json"))
            }
        }
        XCTAssertFalse(manifest.isEmpty)
    }
}
