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

// MARK: drawn art

/// What the painted sky looks like for one run.
struct SkyArt {
    var top: C4
    var mid: C4
    var horizon: C4
    var below: C4
    var cloudLit: C4
    var cloudShade: C4
    var ranges: [C4]      // far to near
    var rangeHeight: Float
    var mesas: Bool
    var volcano: Bool
    var snowCaps: Bool
    var sea: C4?
    var seed: Int
    var stars = false
}

extension Tex {
    private static func cg(_ c: C4, _ a: CGFloat = 1) -> CGColor {
        return UIColor(red: CGFloat(c.x), green: CGFloat(c.y), blue: CGFloat(c.z), alpha: a).cgColor
    }

    /// Draws a shape at every wrap-around copy so the texture tiles without seams.
    private static func wrap(_ w: CGFloat, _ h: CGFloat, _ draw: (CGFloat, CGFloat) -> Void) {
        for dx in [-w, 0, w] { for dy in [-h, 0, h] { draw(dx, dy) } }
    }

    /// Long brush strokes running down the chute; they streak past and show speed.
    static func strokes(_ seed: Int) -> UIImage {
        let ck = "strokes\(seed)"
        if let c = cache[ck] { return c }
        var rg = Rng(seed)
        let W: CGFloat = 256, H: CGFloat = 512
        let im = img(Int(W), Int(H), opaque: true) { g in
            g.setFillColor(UIColor(white: 0.9, alpha: 1).cgColor); g.fill(CGRect(x: 0, y: 0, width: W, height: H))
            g.setLineCap(.round)
            for i in 0..<150 {
                let x = CGFloat(rg.f()) * W, y = CGFloat(rg.f()) * H
                let len = 30 + CGFloat(rg.f()) * 260
                let wd = 1 + CGFloat(rg.f()) * 3.5
                let light = i % 3 != 0
                let a = 0.25 + CGFloat(rg.f()) * 0.5
                g.setStrokeColor(UIColor(white: light ? 1 : 0.72, alpha: a).cgColor)
                g.setLineWidth(wd)
                let bend = (CGFloat(rg.f()) - 0.5) * 6
                wrap(W, H) { dx, dy in
                    g.move(to: CGPoint(x: x + dx, y: y + dy))
                    g.addQuadCurve(to: CGPoint(x: x + dx + bend, y: y + dy + len), control: CGPoint(x: x + dx + bend * 2, y: y + dy + len / 2))
                    g.strokePath()
                }
            }
        }
        cache[ck] = im
        return im
    }

    /// Soft dabs of paint for the land.
    static func dabs(_ seed: Int) -> UIImage {
        let ck = "dabs\(seed)"
        if let c = cache[ck] { return c }
        var rg = Rng(seed)
        let W: CGFloat = 256
        let im = img(256, 256, opaque: true) { g in
            g.setFillColor(UIColor(white: 0.92, alpha: 1).cgColor); g.fill(CGRect(x: 0, y: 0, width: W, height: W))
            for i in 0..<260 {
                let x = CGFloat(rg.f()) * W, y = CGFloat(rg.f()) * W
                let rw = 4 + CGFloat(rg.f()) * 14, rh = 2 + CGFloat(rg.f()) * 5
                let ang = CGFloat(rg.f()) * 0.8 - 0.4
                g.setFillColor(UIColor(white: i % 2 == 0 ? 1 : 0.8, alpha: 0.35).cgColor)
                wrap(W, W) { dx, dy in
                    g.saveGState()
                    g.translateBy(x: x + dx, y: y + dy); g.rotate(by: ang)
                    g.fillEllipse(in: CGRect(x: -rw, y: -rh, width: rw * 2, height: rh * 2))
                    g.restoreGState()
                }
            }
        }
        cache[ck] = im
        return im
    }

    /// Curved white ripple marks for water.
    static func waves() -> UIImage {
        if let c = cache["waves"] { return c }
        var rg = Rng(77)
        let W: CGFloat = 256
        let im = img(256, 256, opaque: true) { g in
            g.setFillColor(UIColor(white: 0.85, alpha: 1).cgColor); g.fill(CGRect(x: 0, y: 0, width: W, height: W))
            g.setLineCap(.round)
            for _ in 0..<70 {
                let x = CGFloat(rg.f()) * W, y = CGFloat(rg.f()) * W
                let len = 10 + CGFloat(rg.f()) * 30
                g.setStrokeColor(UIColor(white: 1, alpha: 0.5 + CGFloat(rg.f()) * 0.5).cgColor)
                g.setLineWidth(1.5 + CGFloat(rg.f()) * 2)
                wrap(W, W) { dx, dy in
                    g.move(to: CGPoint(x: x + dx - len, y: y + dy))
                    g.addQuadCurve(to: CGPoint(x: x + dx + len, y: y + dy), control: CGPoint(x: x + dx, y: y + dy - len * 0.35))
                    g.strokePath()
                }
            }
        }
        cache["waves"] = im
        return im
    }

    /// Glowing cracks for the lava run: black with orange lines.
    static func cracks() -> UIImage {
        if let c = cache["cracks"] { return c }
        var rg = Rng(31)
        let W: CGFloat = 256, H: CGFloat = 512
        let im = img(256, 512, opaque: true) { g in
            g.setFillColor(UIColor.black.cgColor); g.fill(CGRect(x: 0, y: 0, width: W, height: H))
            g.setLineCap(.round); g.setLineJoin(.round)
            for k in 0..<22 {
                var x = CGFloat(rg.f()) * W, y = CGFloat(rg.f()) * H
                var pts = [CGPoint(x: x, y: y)]
                var dir = CGFloat(rg.f()) * 6.28
                for _ in 0..<(6 + Int(rg.f() * 10)) {
                    dir += (CGFloat(rg.f()) - 0.5) * 1.4
                    x += cos(dir) * 14; y += sin(dir) * 14
                    pts.append(CGPoint(x: x, y: y))
                }
                for (wd, col) in [(CGFloat(6), UIColor(red: 0.9, green: 0.25, blue: 0.05, alpha: 0.5)), (CGFloat(2.2), UIColor(red: 1, green: 0.75, blue: 0.3, alpha: 1))] {
                    g.setStrokeColor(col.cgColor); g.setLineWidth(wd * (k % 3 == 0 ? 1.3 : 0.8))
                    wrap(W, H) { dx, dy in
                        g.move(to: CGPoint(x: pts[0].x + dx, y: pts[0].y + dy))
                        for p in pts.dropFirst() { g.addLine(to: CGPoint(x: p.x + dx, y: p.y + dy)) }
                        g.strokePath()
                    }
                }
            }
        }
        cache["cracks"] = im
        return im
    }

    /// A glowing pool of lava: bright centre, ragged dark rim.
    static func lavaPool() -> UIImage {
        if let c = cache["lavapool"] { return c }
        var rg = Rng(9)
        let im = img(128, 128) { g in
            let cs = CGColorSpaceCreateDeviceRGB()
            let grad = CGGradient(colorsSpace: cs, colors: [UIColor(red: 1, green: 0.85, blue: 0.4, alpha: 1).cgColor, UIColor(red: 1, green: 0.4, blue: 0.08, alpha: 1).cgColor, UIColor(red: 0.6, green: 0.1, blue: 0.02, alpha: 0.9).cgColor, UIColor(red: 0.2, green: 0.03, blue: 0, alpha: 0).cgColor] as CFArray, locations: [0, 0.45, 0.8, 1])!
            g.drawRadialGradient(grad, startCenter: CGPoint(x: 64, y: 64), startRadius: 0, endCenter: CGPoint(x: 64, y: 64), endRadius: 64, options: [])
            g.setFillColor(UIColor(red: 0.12, green: 0.06, blue: 0.05, alpha: 0.85).cgColor)
            for _ in 0..<14 {
                let a = CGFloat(rg.f()) * 6.28, r = 18 + CGFloat(rg.f()) * 26
                let s = 4 + CGFloat(rg.f()) * 8
                g.fillEllipse(in: CGRect(x: 64 + cos(a) * r - s, y: 64 + sin(a) * r - s * 0.6, width: s * 2, height: s * 1.2))
            }
        }
        cache["lavapool"] = im
        return im
    }

    /// A crisp oval shadow, drawn style.
    static func ellipse() -> UIImage {
        if let c = cache["ellipse"] { return c }
        let im = img(64, 64) { g in
            g.setFillColor(UIColor(white: 0, alpha: 0.5).cgColor)
            g.fillEllipse(in: CGRect(x: 4, y: 4, width: 56, height: 56))
            g.setFillColor(UIColor(white: 0, alpha: 0.25).cgColor)
            g.fillEllipse(in: CGRect(x: 1, y: 1, width: 62, height: 62))
        }
        cache["ellipse"] = im
        return im
    }

    /// A beam of sunlight: bright through the middle, fading at the ends and sides.
    static func shaft() -> UIImage {
        if let c = cache["shaft"] { return c }
        let im = img(64, 256) { g in
            for y in 0..<256 {
                let v = CGFloat(y) / 255
                let along = min(1, v / 0.25) * (1 - max(0, (v - 0.55) / 0.45))
                for x in 0..<16 {
                    let u = (CGFloat(x) + 0.5) / 16
                    let across = pow(sin(u * .pi), 2)
                    g.setFillColor(UIColor(white: 1, alpha: along * across).cgColor)
                    g.fill(CGRect(x: CGFloat(x) * 4, y: CGFloat(y), width: 4, height: 1))
                }
            }
        }
        cache["shaft"] = im
        return im
    }

    /// A four-point twinkle for sparkles.
    static func star() -> UIImage {
        if let c = cache["star"] { return c }
        let im = img(64, 64) { g in
            let cs = CGColorSpaceCreateDeviceRGB()
            let grad = CGGradient(colorsSpace: cs, colors: [UIColor.white.cgColor, UIColor(white: 1, alpha: 0).cgColor] as CFArray, locations: [0, 1])!
            g.drawRadialGradient(grad, startCenter: CGPoint(x: 32, y: 32), startRadius: 0, endCenter: CGPoint(x: 32, y: 32), endRadius: 10, options: [])
            g.setFillColor(UIColor.white.cgColor)
            let p = CGMutablePath()
            p.move(to: CGPoint(x: 32, y: 0)); p.addLine(to: CGPoint(x: 35, y: 29)); p.addLine(to: CGPoint(x: 64, y: 32)); p.addLine(to: CGPoint(x: 35, y: 35))
            p.addLine(to: CGPoint(x: 32, y: 64)); p.addLine(to: CGPoint(x: 29, y: 35)); p.addLine(to: CGPoint(x: 0, y: 32)); p.addLine(to: CGPoint(x: 29, y: 29)); p.closeSubpath()
            g.addPath(p); g.fillPath()
        }
        cache["star"] = im
        return im
    }

    /// A painted sky all the way round: gradient, stylised clouds and layered distant ranges.
    static func sky(_ a: SkyArt) -> UIImage {
        let W: CGFloat = 2048, H: CGFloat = 1024, hz: CGFloat = 512
        var rg = Rng(a.seed)
        return img(2048, 1024, opaque: true) { g in
            let cs = CGColorSpaceCreateDeviceRGB()
            let grad = CGGradient(colorsSpace: cs, colors: [cg(a.top), cg(a.mid), cg(a.horizon)] as CFArray, locations: [0, 0.62, 1])!
            g.drawLinearGradient(grad, start: CGPoint(x: 0, y: 0), end: CGPoint(x: 0, y: hz), options: [])
            g.setFillColor(cg(a.below)); g.fill(CGRect(x: 0, y: hz, width: W, height: H - hz))
            if let sea = a.sea {
                let sg = CGGradient(colorsSpace: cs, colors: [cg(mix4(sea, a.horizon, 0.55)), cg(sea)] as CFArray, locations: [0, 1])!
                g.drawLinearGradient(sg, start: CGPoint(x: 0, y: hz), end: CGPoint(x: 0, y: hz + 60), options: [.drawsAfterEndLocation])
            }
            if a.stars {
                for _ in 0..<420 {
                    let x = CGFloat(rg.f()) * W, y = pow(CGFloat(rg.f()), 1.6) * 330
                    let r = 0.6 + CGFloat(rg.f()) * 1.6
                    g.setFillColor(UIColor(white: 1, alpha: (0.35 + CGFloat(rg.f()) * 0.65) * (1 - y / 360)).cgColor)
                    g.fillEllipse(in: CGRect(x: x - r, y: y - r, width: r * 2, height: r * 2))
                }
            }
            // high wisps of cloud, long and thin
            for _ in 0..<11 {
                let wx = CGFloat(rg.f()) * W, wy = 50 + CGFloat(rg.f()) * 150
                let ww = 240 + CGFloat(rg.f()) * 300, wh = 4 + CGFloat(rg.f()) * 7
                g.setFillColor(cg(a.cloudLit, 0.16 + CGFloat(rg.f()) * 0.12))
                for dx in [-W, 0, W] {
                    g.fillEllipse(in: CGRect(x: wx + dx - ww / 2, y: wy, width: ww, height: wh))
                    g.fillEllipse(in: CGRect(x: wx + dx - ww * 0.2, y: wy + wh * 1.6, width: ww * 0.7, height: wh * 0.7))
                }
            }
            // clouds: flat-bottomed puffs, shaded underneath, lit on top
            for _ in 0..<16 {
                let cx = CGFloat(rg.f()) * W, cy = 200 + CGFloat(rg.f()) * 230
                let sc = 0.6 + CGFloat(rg.f()) * 1.1
                var puffs: [CGRect] = []
                let n = 5 + Int(rg.f() * 5)
                for i in 0..<n {
                    let px = (CGFloat(i) - CGFloat(n) / 2) * 34 * sc + CGFloat(rg.f()) * 12
                    let r = (22 + CGFloat(rg.f()) * 26) * sc * (1 - abs(CGFloat(i) - CGFloat(n) / 2) / CGFloat(n))
                    puffs.append(CGRect(x: px - r, y: -r * 1.2, width: r * 2, height: r * 2))
                }
                let fade = 0.55 + 0.45 * (cy - 200) / 230
                for dx in [-W, 0, W] {
                    g.saveGState()
                    g.translateBy(x: cx + dx, y: cy)
                    g.clip(to: CGRect(x: -400, y: -300, width: 800, height: 300 + 6 * sc))
                    g.setFillColor(cg(mix4(a.cloudShade, a.horizon, Float(1 - fade) * 0.6)))
                    for p in puffs { g.fillEllipse(in: p) }
                    g.setFillColor(cg(mix4(a.cloudLit, a.horizon, Float(1 - fade) * 0.5)))
                    for p in puffs { g.fillEllipse(in: p.insetBy(dx: p.width * 0.08, dy: p.height * 0.08).offsetBy(dx: -3 * sc, dy: -7 * sc)) }
                    g.restoreGState()
                }
            }
            // distant ranges, far ones paler
            for (k, col) in a.ranges.enumerated() {
                let fk = Float(k) / Float(max(1, a.ranges.count - 1))
                let hgt = CGFloat(a.rangeHeight) * CGFloat(0.55 + 0.45 * (1 - fk))
                let f1 = CGFloat(2 + k * 2 + Int(rg.f() * 3)), f2 = f1 * 2 + 1, f3 = f1 * 4 + 3
                let p1 = CGFloat(rg.f()) * 6.28, p2 = CGFloat(rg.f()) * 6.28, p3 = CGFloat(rg.f()) * 6.28
                let path = CGMutablePath()
                path.move(to: CGPoint(x: 0, y: hz + 8))
                var x: CGFloat = 0
                var tops: [CGPoint] = []
                while x <= W {
                    let t = x / W * 2 * .pi
                    let s1: CGFloat = 0.3 * sin(t * f1 + p1)
                    let s2: CGFloat = 0.14 * sin(t * f2 + p2) + 0.06 * sin(t * f3 + p3)
                    var h: CGFloat = 0.5 + s1 + s2
                    h = 1 - abs(h * 2 - 1) * 0.6
                    if a.mesas { h = (h * 4).rounded() / 4 }
                    let y = hz - hgt * max(0.05, h) + CGFloat(k) * 6
                    path.addLine(to: CGPoint(x: x, y: y))
                    tops.append(CGPoint(x: x, y: y))
                    x += 6
                }
                path.addLine(to: CGPoint(x: W, y: hz + 8)); path.closeSubpath()
                g.addPath(path); g.setFillColor(cg(col)); g.fillPath()
                // each range is drawn, not just filled: shadowed faces under the peaks, a lit ridge line, haze pooling at its foot
                g.saveGState()
                g.addPath(path); g.clip()
                let dark = mix4(col, C4(0.02, 0.03, 0.10, 1), 0.26)
                var lastPeak = -10
                if tops.count > 4 {
                    for i in 1..<(tops.count - 1) where tops[i].y < tops[i - 1].y && tops[i].y <= tops[i + 1].y && i - lastPeak > 4 {
                        lastPeak = i
                        let pk = tops[i]
                        let drop = hz + 8 - pk.y
                        let wd = drop * (0.5 + CGFloat(rg.f()) * 0.5)
                        g.move(to: pk)
                        g.addLine(to: CGPoint(x: pk.x + wd, y: hz + 8))
                        g.addLine(to: CGPoint(x: pk.x + wd * 0.2, y: hz + 8))
                        g.addLine(to: CGPoint(x: pk.x + wd * 0.16, y: pk.y + drop * 0.55))
                        g.addLine(to: CGPoint(x: pk.x - wd * 0.03, y: pk.y + drop * 0.3))
                        g.closePath()
                        g.setFillColor(cg(dark, 0.55)); g.fillPath()
                    }
                }
                g.setStrokeColor(cg(mix4(col, a.cloudLit, 0.4), 0.8)); g.setLineWidth(2.5); g.setLineJoin(.round)
                g.addLines(between: tops); g.strokePath()
                let haze = CGGradient(colorsSpace: cs, colors: [cg(a.horizon, 0), cg(a.horizon, 0.42)] as CFArray, locations: [0, 1])!
                g.drawLinearGradient(haze, start: CGPoint(x: 0, y: hz - hgt * 0.45), end: CGPoint(x: 0, y: hz + 8), options: [])
                g.restoreGState()
                if a.snowCaps && k < a.ranges.count - 1 {
                    let peak = tops.map { $0.y }.min() ?? hz
                    g.saveGState()
                    g.addPath(path); g.clip()
                    g.setFillColor(cg(mix4(C4(1, 1, 1, 1), col, 0.2)))
                    let snow = CGMutablePath()
                    snow.move(to: CGPoint(x: 0, y: 0))
                    var sx: CGFloat = 0
                    while sx <= W {
                        let wob: CGFloat = 6 * sin(sx * 0.05) + 4 * sin(sx * 0.13 + 1)
                        snow.addLine(to: CGPoint(x: sx, y: peak + hgt * 0.3 + wob))
                        sx += 8
                    }
                    snow.addLine(to: CGPoint(x: W, y: 0)); snow.closeSubpath()
                    g.addPath(snow); g.fillPath()
                    g.restoreGState()
                }
            }
            if a.volcano {
                let vx = W * 0.25
                let path = CGMutablePath()
                path.move(to: CGPoint(x: vx - 330, y: hz + 4)); path.addLine(to: CGPoint(x: vx - 50, y: hz - 230))
                path.addLine(to: CGPoint(x: vx + 50, y: hz - 226)); path.addLine(to: CGPoint(x: vx + 340, y: hz + 4)); path.closeSubpath()
                g.addPath(path); g.setFillColor(cg(a.ranges.last ?? a.below)); g.fillPath()
                let glow = CGGradient(colorsSpace: cs, colors: [UIColor(red: 1, green: 0.55, blue: 0.2, alpha: 0.9).cgColor, UIColor(red: 1, green: 0.3, blue: 0.05, alpha: 0).cgColor] as CFArray, locations: [0, 1])!
                g.drawRadialGradient(glow, startCenter: CGPoint(x: vx, y: hz - 232), startRadius: 0, endCenter: CGPoint(x: vx, y: hz - 232), endRadius: 120, options: [])
                g.setStrokeColor(UIColor(red: 1, green: 0.5, blue: 0.15, alpha: 0.9).cgColor); g.setLineWidth(5)
                g.move(to: CGPoint(x: vx - 10, y: hz - 228)); g.addLine(to: CGPoint(x: vx - 40, y: hz - 150)); g.addLine(to: CGPoint(x: vx - 30, y: hz - 90)); g.strokePath()
            }
        }
    }

    /// Two chevrons pointing up the texture: painted on the fast lane.
    static func chevron() -> UIImage {
        if let c = cache["chevron"] { return c }
        let im = img(128, 128) { g in
            g.setLineCap(.round); g.setLineJoin(.round)
            for (y0, a) in [(CGFloat(40), CGFloat(1)), (CGFloat(84), CGFloat(0.7))] {
                g.setStrokeColor(UIColor(white: 1, alpha: a).cgColor)
                g.setLineWidth(16)
                g.move(to: CGPoint(x: 18, y: y0 + 26)); g.addLine(to: CGPoint(x: 64, y: y0 - 10)); g.addLine(to: CGPoint(x: 110, y: y0 + 26))
                g.strokePath()
            }
        }
        cache["chevron"] = im
        return im
    }

    /// A comic-book impact star, yellow with an ink edge.
    static func burst() -> UIImage {
        if let c = cache["burst"] { return c }
        var rg = Rng(5)
        let im = img(128, 128) { g in
            let p = CGMutablePath()
            let n = 12
            for i in 0..<(n * 2) {
                let a = CGFloat(i) / CGFloat(n * 2) * 2 * .pi
                let r: CGFloat = i % 2 == 0 ? 54 + CGFloat(rg.f()) * 8 : 26 + CGFloat(rg.f()) * 6
                let q = CGPoint(x: 64 + cos(a) * r, y: 64 + sin(a) * r)
                if i == 0 { p.move(to: q) } else { p.addLine(to: q) }
            }
            p.closeSubpath()
            g.addPath(p); g.setFillColor(UIColor(red: 1, green: 0.86, blue: 0.3, alpha: 1).cgColor); g.fillPath()
            g.addPath(p); g.setStrokeColor(UIColor(red: 0.2, green: 0.12, blue: 0.08, alpha: 1).cgColor); g.setLineWidth(5); g.strokePath()
            g.setFillColor(UIColor(white: 1, alpha: 0.95).cgColor)
            g.fillEllipse(in: CGRect(x: 46, y: 46, width: 36, height: 36))
        }
        cache["burst"] = im
        return im
    }

    /// Long rays fanning out of the sun, fading with distance.
    static func rays() -> UIImage {
        if let c = cache["rays"] { return c }
        var rg = Rng(12)
        let im = img(256, 256) { g in
            let n = 18
            for i in 0..<n {
                let a = CGFloat(i) / CGFloat(n) * 2 * .pi + CGFloat(rg.f()) * 0.2
                let w: CGFloat = 0.035 + CGFloat(rg.f()) * 0.05
                let len: CGFloat = 70 + CGFloat(rg.f()) * 58
                g.saveGState()
                let p = CGMutablePath()
                p.move(to: CGPoint(x: 128, y: 128))
                p.addLine(to: CGPoint(x: 128 + cos(a - w) * len, y: 128 + sin(a - w) * len))
                p.addLine(to: CGPoint(x: 128 + cos(a + w) * len, y: 128 + sin(a + w) * len))
                p.closeSubpath()
                g.addPath(p); g.clip()
                let cs = CGColorSpaceCreateDeviceRGB()
                let grad = CGGradient(colorsSpace: cs, colors: [UIColor(white: 1, alpha: 0.9).cgColor, UIColor(white: 1, alpha: 0).cgColor] as CFArray, locations: [0, 1])!
                g.drawRadialGradient(grad, startCenter: CGPoint(x: 128, y: 128), startRadius: 0, endCenter: CGPoint(x: 128, y: 128), endRadius: len, options: [])
                g.restoreGState()
            }
        }
        cache["rays"] = im
        return im
    }

    /// A lighthouse beam: bright at the lamp, fading out to nothing.
    static func beam() -> UIImage {
        if let c = cache["beam"] { return c }
        let im = img(64, 256) { g in
            for y in 0..<256 {
                let v = CGFloat(y) / 255
                for x in 0..<16 {
                    let u = (CGFloat(x) + 0.5) / 16
                    let across = pow(sin(u * .pi), 1.5)
                    g.setFillColor(UIColor(white: 1, alpha: pow(v, 1.6) * across).cgColor)
                    g.fill(CGRect(x: CGFloat(x) * 4, y: CGFloat(y), width: 4, height: 1))
                }
            }
        }
        cache["beam"] = im
        return im
    }

    /// Tinted glass with slanting glints.
    static func glass(_ fill: CGFloat = 0.3) -> UIImage {
        let ck = "glass\(fill)"
        if let c = cache[ck] { return c }
        var rg = Rng(21)
        let W: CGFloat = 256
        let im = img(256, 256) { g in
            g.setFillColor(UIColor(red: 0.8, green: 0.94, blue: 1, alpha: fill).cgColor); g.fill(CGRect(x: 0, y: 0, width: W, height: W))
            g.setLineCap(.round)
            for _ in 0..<26 {
                let x = CGFloat(rg.f()) * W, y = CGFloat(rg.f()) * W
                let len = 20 + CGFloat(rg.f()) * 70
                g.setStrokeColor(UIColor(white: 1, alpha: 0.25 + CGFloat(rg.f()) * 0.45).cgColor)
                g.setLineWidth(1.5 + CGFloat(rg.f()) * 5)
                wrap(W, W) { dx, dy in
                    g.move(to: CGPoint(x: x + dx, y: y + dy))
                    g.addLine(to: CGPoint(x: x + dx + len * 0.35, y: y + dy + len))
                    g.strokePath()
                }
            }
        }
        cache[ck] = im
        return im
    }

    /// The marble's skin, wrapped round the ball: glass-red with white and dark ribbons swirling through it.
    static func marble() -> UIImage {
        if let c = cache["marble"] { return c }
        let W: CGFloat = 512, H: CGFloat = 256
        let im = img(512, 256, opaque: true) { g in
            let cs = CGColorSpaceCreateDeviceRGB()
            let grad = CGGradient(colorsSpace: cs, colors: [UIColor(red: 1, green: 0.45, blue: 0.36, alpha: 1).cgColor, UIColor(red: 0.86, green: 0.16, blue: 0.14, alpha: 1).cgColor, UIColor(red: 0.5, green: 0.05, blue: 0.08, alpha: 1).cgColor] as CFArray, locations: [0, 0.55, 1])!
            g.drawLinearGradient(grad, start: .zero, end: CGPoint(x: 0, y: H), options: [])
            g.setLineCap(.round)
            let bands: [(CGFloat, CGFloat, UIColor, CGFloat)] = [
                (70, 26, UIColor(white: 1, alpha: 0.95), 0), (112, 12, UIColor(red: 1, green: 0.82, blue: 0.3, alpha: 0.95), 1.3),
                (150, 20, UIColor(red: 0.2, green: 0.02, blue: 0.05, alpha: 0.8), 2.2), (190, 9, UIColor(white: 1, alpha: 0.85), 3.4)]
            for (y0, wd, col, phs) in bands {
                g.setStrokeColor(col.cgColor); g.setLineWidth(wd)
                var x: CGFloat = -8
                g.move(to: CGPoint(x: x, y: y0 + 34 * sin(phs)))
                while x <= W + 8 {
                    let t = x / W * 2 * .pi
                    g.addLine(to: CGPoint(x: x, y: y0 + 34 * sin(t * 2 + phs) + 10 * sin(t * 5 + phs)))
                    x += 6
                }
                g.strokePath()
            }
        }
        cache["marble"] = im
        return im
    }

    private static func word(_ text: String, _ font: UIFont, _ top: UIColor, _ bottom: UIColor) -> UIImage {
        let str = NSAttributedString(string: text, attributes: [.font: font, .foregroundColor: UIColor.white, .kern: 2])
        let sz = str.size()
        let w = Int(sz.width.rounded(.up)) + 8, h = Int(sz.height.rounded(.up)) + 8
        return img(w, h) { g in
            str.draw(at: CGPoint(x: 4, y: 4))
            g.setBlendMode(.sourceIn)
            let cs = CGColorSpaceCreateDeviceRGB()
            let grad = CGGradient(colorsSpace: cs, colors: [top.cgColor, bottom.cgColor] as CFArray, locations: [0.15, 0.9])!
            g.drawLinearGradient(grad, start: .zero, end: CGPoint(x: 0, y: CGFloat(h)), options: [.drawsBeforeStartLocation, .drawsAfterEndLocation])
            // a hard shine across the top half, comic style
            g.setBlendMode(.sourceAtop)
            g.setFillColor(UIColor(white: 1, alpha: 0.28).cgColor)
            g.fill(CGRect(x: 0, y: 0, width: CGFloat(w), height: CGFloat(h) * 0.47))
        }
    }

    /// The game's logo: chunky slanted letters running downhill, a wire rail under them and the marble racing along it.
    static func logo() -> UIImage {
        if let c = cache["logo"] { return c }
        let W: CGFloat = 1200, H: CGFloat = 620
        let f1 = UIFont(name: "AvenirNext-HeavyItalic", size: 190) ?? UIFont.italicSystemFont(ofSize: 190)
        let f2 = UIFont(name: "AvenirNext-HeavyItalic", size: 214) ?? UIFont.italicSystemFont(ofSize: 214)
        let ink = UIColor(red: 0.05, green: 0.1, blue: 0.24, alpha: 1)
        let im = img(Int(W), Int(H)) { g in
            g.translateBy(x: W / 2, y: H / 2)
            g.rotate(by: 0.085)
            g.translateBy(x: -W / 2, y: -H / 2)
            let lines: [(String, UIFont, CGFloat, UIColor, UIColor)] = [
                ("MARBLE", f1, 30, UIColor.white, UIColor(red: 0.78, green: 0.9, blue: 1, alpha: 1)),
                ("DESCENT", f2, 205, UIColor(red: 0.5, green: 0.9, blue: 1, alpha: 1), UIColor(red: 0.1, green: 0.5, blue: 0.95, alpha: 1))]
            for (text, font, y, top, bottom) in lines {
                let sz = NSAttributedString(string: text, attributes: [.font: font, .kern: 2]).size()
                let x = (W - sz.width) / 2
                // drop shadow, then a thick ink edge, then the bright face
                let shadow = NSAttributedString(string: text, attributes: [.font: font, .kern: 2, .strokeWidth: 9, .strokeColor: UIColor(white: 0, alpha: 0.35), .foregroundColor: UIColor.clear])
                shadow.draw(at: CGPoint(x: x + 8, y: y + 14))
                let edge = NSAttributedString(string: text, attributes: [.font: font, .kern: 2, .strokeWidth: 9, .strokeColor: ink, .foregroundColor: UIColor.clear])
                edge.draw(at: CGPoint(x: x, y: y))
                word(text, font, top, bottom).draw(at: CGPoint(x: x - 4, y: y - 4))
            }
            // the wire: two rails sweeping down under the words
            g.setLineCap(.round)
            for (dy, wd) in [(CGFloat(0), CGFloat(9)), (CGFloat(20), CGFloat(6))] {
                g.setStrokeColor(ink.cgColor); g.setLineWidth(wd + 8)
                g.move(to: CGPoint(x: 90, y: 470 + dy)); g.addQuadCurve(to: CGPoint(x: 1010, y: 500 + dy), control: CGPoint(x: 560, y: 560 + dy)); g.strokePath()
                g.setStrokeColor(UIColor(white: 0.92, alpha: 1).cgColor); g.setLineWidth(wd)
                g.move(to: CGPoint(x: 90, y: 470 + dy)); g.addQuadCurve(to: CGPoint(x: 1010, y: 500 + dy), control: CGPoint(x: 560, y: 560 + dy)); g.strokePath()
            }
            // speed lines and the marble itself
            g.setStrokeColor(UIColor(white: 1, alpha: 0.7).cgColor)
            for (k, len) in [CGFloat(150), 110, 70].enumerated() {
                g.setLineWidth(7 - CGFloat(k) * 1.5)
                let yy = 428 + CGFloat(k) * 26
                g.move(to: CGPoint(x: 960 - len, y: yy)); g.addLine(to: CGPoint(x: 975, y: yy + 3)); g.strokePath()
            }
            let mc = CGPoint(x: 1050, y: 452), mr: CGFloat = 62
            g.setFillColor(ink.cgColor); g.fillEllipse(in: CGRect(x: mc.x - mr - 7, y: mc.y - mr - 7, width: (mr + 7) * 2, height: (mr + 7) * 2))
            g.saveGState()
            g.addEllipse(in: CGRect(x: mc.x - mr, y: mc.y - mr, width: mr * 2, height: mr * 2)); g.clip()
            let cs = CGColorSpaceCreateDeviceRGB()
            let ball = CGGradient(colorsSpace: cs, colors: [UIColor(red: 1, green: 0.62, blue: 0.5, alpha: 1).cgColor, UIColor(red: 0.92, green: 0.2, blue: 0.16, alpha: 1).cgColor, UIColor(red: 0.45, green: 0.04, blue: 0.08, alpha: 1).cgColor] as CFArray, locations: [0, 0.5, 1])!
            g.drawRadialGradient(ball, startCenter: CGPoint(x: mc.x - 20, y: mc.y - 24), startRadius: 2, endCenter: mc, endRadius: mr * 1.15, options: [.drawsAfterEndLocation])
            g.setStrokeColor(UIColor(white: 1, alpha: 0.85).cgColor); g.setLineWidth(11)
            g.move(to: CGPoint(x: mc.x - 70, y: mc.y + 18)); g.addQuadCurve(to: CGPoint(x: mc.x + 70, y: mc.y - 6), control: CGPoint(x: mc.x, y: mc.y + 46)); g.strokePath()
            g.restoreGState()
            g.setFillColor(UIColor(white: 1, alpha: 0.95).cgColor)
            g.fillEllipse(in: CGRect(x: mc.x - 36, y: mc.y - 42, width: 30, height: 20))
        }
        cache["logo"] = im
        return im
    }

    /// A picture of one character (an emoji) for a button.
    static func glyph(_ ch: String) -> UIImage {
        if let c = cache["glyph" + ch] { return c }
        let im = img(96, 96) { _ in
            let str = NSAttributedString(string: ch, attributes: [.font: UIFont.systemFont(ofSize: 72)])
            let sz = str.size()
            str.draw(at: CGPoint(x: (96 - sz.width) / 2, y: (96 - sz.height) / 2))
        }
        cache["glyph" + ch] = im
        return im
    }

    /// One drawn cloud on clear glass: a heap of puffs, flat underneath, lit on top and shaded below.
    static func cloud(_ lit: C4, _ shade: C4) -> UIImage {
        var rg = Rng(21)
        return img(512, 256) { g in
            var puffs: [CGRect] = []
            let n = 9
            for i in 0..<n {
                let f = (CGFloat(i) + 0.5) / CGFloat(n)
                let r = (34 + CGFloat(rg.f()) * 34) * (1 - abs(f - 0.5) * 1.25)
                let px = 60 + f * 392 + CGFloat(rg.f()) * 16
                puffs.append(CGRect(x: px - r, y: 190 - r * 1.25, width: r * 2, height: r * 2))
            }
            g.clip(to: CGRect(x: 0, y: 0, width: 512, height: 196))
            g.setFillColor(UIColor(red: CGFloat(shade.x), green: CGFloat(shade.y), blue: CGFloat(shade.z), alpha: 0.92).cgColor)
            for p in puffs { g.fillEllipse(in: p) }
            g.fillEllipse(in: CGRect(x: 70, y: 150, width: 372, height: 80))
            g.setFillColor(UIColor(red: CGFloat(lit.x), green: CGFloat(lit.y), blue: CGFloat(lit.z), alpha: 0.96).cgColor)
            for p in puffs { g.fillEllipse(in: p.insetBy(dx: p.width * 0.09, dy: p.height * 0.09).offsetBy(dx: -5, dy: -10)) }
        }
    }
}
