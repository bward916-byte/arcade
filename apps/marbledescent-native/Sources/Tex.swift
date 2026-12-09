import UIKit
import SceneKit

func rgb(_ r: Int, _ g: Int, _ b: Int, _ a: CGFloat = 1) -> UIColor {
    return UIColor(red: CGFloat(r) / 255, green: CGFloat(g) / 255, blue: CGFloat(b) / 255, alpha: a)
}

typealias C4 = SIMD4<Float>

func c4(_ r: Int, _ g: Int, _ b: Int) -> C4 { return C4(Float(r) / 255, Float(g) / 255, Float(b) / 255, 1) }
func mix4(_ a: C4, _ b: C4, _ t: Float) -> C4 { return a + (b - a) * max(0, min(1, t)) }
func ui(_ c: C4) -> UIColor { return UIColor(red: CGFloat(c.x), green: CGFloat(c.y), blue: CGFloat(c.z), alpha: 1) }

/// Bundled photo textures and a few drawn ones.
enum Tex {
    static var cache: [String: UIImage] = [:]

    /// A bundled texture: "t_" colour maps, "n_" surface-relief maps, "c_" cut-out foliage, "sky_" skies.
    static func file(_ name: String, _ ext: String = "jpg") -> UIImage? {
        if let c = cache["f:" + name] { return c }
        guard let p = Bundle.main.path(forResource: name, ofType: ext), let im = UIImage(contentsOfFile: p) else { return nil }
        cache["f:" + name] = im
        return im
    }

    static func img(_ w: Int, _ h: Int, opaque: Bool = false, _ draw: (CGContext) -> Void) -> UIImage {
        let f = UIGraphicsImageRendererFormat()
        f.scale = 1; f.opaque = opaque
        f.preferredRange = .standard
        return UIGraphicsImageRenderer(size: CGSize(width: w, height: h), format: f).image { ctx in draw(ctx.cgContext) }
    }

    static func comps(_ c: UIColor) -> (CGFloat, CGFloat, CGFloat) {
        var r: CGFloat = 0, g: CGFloat = 0, b: CGFloat = 0, a: CGFloat = 0
        c.getRed(&r, green: &g, blue: &b, alpha: &a); return (r, g, b)
    }

    static func mix(_ a: UIColor, _ b: UIColor, _ t: CGFloat) -> UIColor {
        let x = comps(a), y = comps(b)
        return UIColor(red: x.0 + (y.0 - x.0) * t, green: x.1 + (y.1 - x.1) * t, blue: x.2 + (y.2 - x.2) * t, alpha: 1)
    }

    /// A soft round dot, for particles and shadows.
    static func dot(_ soft: Bool = true) -> UIImage {
        let ck = soft ? "dot" : "dotH"
        if let c = cache[ck] { return c }
        let im = img(64, 64) { g in
            let cs = CGColorSpaceCreateDeviceRGB()
            let grad = CGGradient(colorsSpace: cs, colors: [UIColor.white.cgColor, UIColor(white: 1, alpha: soft ? 0.5 : 0.9).cgColor, UIColor(white: 1, alpha: 0).cgColor] as CFArray, locations: [0, soft ? 0.35 : 0.6, 1])!
            g.drawRadialGradient(grad, startCenter: CGPoint(x: 32, y: 32), startRadius: 0, endCenter: CGPoint(x: 32, y: 32), endRadius: 32, options: [])
        }
        cache[ck] = im
        return im
    }

    /// A dark soft patch laid on the ground under trees.
    static func shade() -> UIImage {
        if let c = cache["shade"] { return c }
        let im = img(64, 64) { g in
            let cs = CGColorSpaceCreateDeviceRGB()
            let grad = CGGradient(colorsSpace: cs, colors: [UIColor(white: 0, alpha: 0.55).cgColor, UIColor(white: 0, alpha: 0.4).cgColor, UIColor(white: 0, alpha: 0).cgColor] as CFArray, locations: [0, 0.45, 1])!
            g.drawRadialGradient(grad, startCenter: CGPoint(x: 32, y: 32), startRadius: 0, endCenter: CGPoint(x: 32, y: 32), endRadius: 32, options: [])
        }
        cache["shade"] = im
        return im
    }

    /// Chequered cloth for the finish banner, or plain cloth with a stripe for the split gates.
    static func banner(_ chequer: Bool, _ color: UIColor) -> UIImage {
        let ck = "ban-\(chequer)-\(color)"
        if let c = cache[ck] { return c }
        let im = img(256, 64, opaque: true) { g in
            g.setFillColor(color.cgColor); g.fill(CGRect(x: 0, y: 0, width: 256, height: 64))
            if chequer {
                g.setFillColor(UIColor(white: 0.08, alpha: 1).cgColor)
                for i in 0..<16 { for j in 0..<4 where (i + j) % 2 == 0 { g.fill(CGRect(x: i * 16, y: j * 16, width: 16, height: 16)) } }
            } else {
                g.setFillColor(UIColor(white: 1, alpha: 0.9).cgColor); g.fill(CGRect(x: 0, y: 24, width: 256, height: 16))
            }
        }
        cache[ck] = im
        return im
    }
}

/// A lit material from a bundled texture pair. The mesh's own UVs set how often it repeats.
func photoMat(_ name: String, tint: UIColor = .white, rough: CGFloat = 0.9, relief: CGFloat = 1, metal: CGFloat = 0) -> SCNMaterial {
    let m = SCNMaterial()
    m.lightingModel = .physicallyBased
    m.diffuse.contents = Tex.file("t_" + name) ?? tint
    m.multiply.contents = tint
    m.roughness.contents = rough
    m.metalness.contents = metal
    if let n = Tex.file("n_" + name) { m.normal.contents = n; m.normal.intensity = relief }
    for pr in [m.diffuse, m.normal] {
        pr.wrapS = .repeat; pr.wrapT = .repeat; pr.mipFilter = .linear; pr.maxAnisotropy = 8
    }
    return m
}

func plainMat(_ color: Any, rough: CGFloat = 0.8, metal: CGFloat = 0) -> SCNMaterial {
    let m = SCNMaterial()
    m.lightingModel = .physicallyBased
    m.diffuse.contents = color
    m.roughness.contents = rough
    m.metalness.contents = metal
    m.diffuse.wrapS = .repeat; m.diffuse.wrapT = .repeat; m.diffuse.mipFilter = .linear
    return m
}
