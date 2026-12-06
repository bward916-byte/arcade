import UIKit
import SceneKit

// Themes and procedurally drawn textures.
struct Theme {
    let top: UIColor, top2: UIColor
    let cliff: UIColor, cliff2: UIColor
    let floor: UIColor, floor2: UIColor
    let skyTop: UIColor, skyHor: UIColor, skyLow: UIColor
    let fog: UIColor
    let sun: UIColor, sunI: CGFloat
    let liquid: UIColor, liquidGlow: CGFloat, liquidUp: Float
    let water: UIColor
    let props: String
    let stars: Bool
    let clouds: Bool
    let rain: Bool
    let lightI: CGFloat
    let texTop: String, texFloor: String, texCliff: String
}

func rgb(_ r: Int, _ g: Int, _ b: Int, _ a: CGFloat = 1) -> UIColor {
    return UIColor(red: CGFloat(r) / 255, green: CGFloat(g) / 255, blue: CGFloat(b) / 255, alpha: a)
}

let THEMES: [String: Theme] = [
    "meadow": Theme(top: rgb(132, 100, 68), top2: rgb(158, 124, 86), cliff: rgb(124, 92, 62), cliff2: rgb(64, 44, 30),
                    floor: rgb(70, 112, 36), floor2: rgb(110, 150, 54), skyTop: rgb(74, 134, 206), skyHor: rgb(214, 228, 240), skyLow: rgb(200, 214, 224),
                    fog: rgb(196, 210, 216), sun: rgb(255, 240, 214), sunI: 1500, liquid: rgb(46, 110, 150), liquidGlow: 0, liquidUp: -0.6,
                    water: rgb(70, 150, 200), props: "trees", stars: false, clouds: true, rain: false, lightI: 1.0,
                    texTop: "dirt", texFloor: "grass", texCliff: "earth"),
    "forest": Theme(top: rgb(84, 62, 42), top2: rgb(104, 78, 52), cliff: rgb(104, 98, 88), cliff2: rgb(50, 46, 42),
                    floor: rgb(42, 70, 28), floor2: rgb(72, 104, 40), skyTop: rgb(92, 128, 168), skyHor: rgb(196, 208, 204), skyLow: rgb(160, 176, 168),
                    fog: rgb(170, 190, 204), sun: rgb(255, 232, 196), sunI: 1150, liquid: rgb(36, 74, 84), liquidGlow: 0, liquidUp: -0.8,
                    water: rgb(60, 120, 140), props: "pines", stars: false, clouds: true, rain: false, lightI: 0.85,
                    texTop: "forest", texFloor: "moss", texCliff: "rock"),
    "desert": Theme(top: rgb(198, 146, 100), top2: rgb(214, 168, 124), cliff: rgb(168, 88, 48), cliff2: rgb(110, 52, 30),
                    floor: rgb(214, 178, 124), floor2: rgb(236, 204, 152), skyTop: rgb(84, 142, 210), skyHor: rgb(244, 224, 190), skyLow: rgb(232, 208, 170),
                    fog: rgb(214, 204, 196), sun: rgb(255, 238, 206), sunI: 1650, liquid: rgb(60, 150, 200), liquidGlow: 0, liquidUp: -3,
                    water: rgb(70, 170, 220), props: "cacti", stars: false, clouds: false, rain: false, lightI: 1.2,
                    texTop: "slab", texFloor: "sand", texCliff: "sandstone"),
    "coast": Theme(top: rgb(150, 110, 70), top2: rgb(176, 136, 92), cliff: rgb(124, 92, 62), cliff2: rgb(70, 52, 36),
                   floor: rgb(214, 186, 132), floor2: rgb(236, 208, 158), skyTop: rgb(66, 140, 214), skyHor: rgb(206, 230, 244), skyLow: rgb(170, 208, 226),
                   fog: rgb(190, 218, 234), sun: rgb(255, 244, 224), sunI: 1550, liquid: rgb(26, 128, 160), liquidGlow: 0, liquidUp: 2.6,
                   water: rgb(60, 170, 200), props: "trees", stars: false, clouds: true, rain: false, lightI: 1.1,
                   texTop: "planks", texFloor: "sand", texCliff: "earth"),
    "ice": Theme(top: rgb(134, 126, 112), top2: rgb(164, 156, 140), cliff: rgb(104, 98, 88), cliff2: rgb(56, 54, 52),
                 floor: rgb(214, 226, 240), floor2: rgb(240, 246, 252), skyTop: rgb(84, 130, 194), skyHor: rgb(206, 222, 238), skyLow: rgb(190, 206, 224),
                 fog: rgb(178, 192, 208), sun: rgb(246, 248, 255), sunI: 1000, liquid: rgb(70, 130, 170), liquidGlow: 0, liquidUp: -0.4,
                 water: rgb(110, 180, 220), props: "pines", stars: false, clouds: true, rain: false, lightI: 0.85,
                 texTop: "rock", texFloor: "snow", texCliff: "rock"),
    "lava": Theme(top: rgb(56, 50, 50), top2: rgb(74, 66, 64), cliff: rgb(40, 34, 34), cliff2: rgb(18, 14, 14),
                  floor: rgb(50, 46, 46), floor2: rgb(70, 62, 60), skyTop: rgb(40, 34, 40), skyHor: rgb(170, 96, 60), skyLow: rgb(110, 60, 40),
                  fog: rgb(104, 92, 84), sun: rgb(255, 206, 160), sunI: 1150, liquid: rgb(255, 96, 20), liquidGlow: 1.5, liquidUp: 0.4,
                  water: rgb(255, 120, 30), props: "obsidian", stars: false, clouds: false, rain: false, lightI: 0.9,
                  texTop: "basalt", texFloor: "ash", texCliff: "basalt")
]

enum Tex {
    static var cache: [String: UIImage] = [:]

    /// A bundled texture: "t_" colour maps and "n_" surface-relief maps.
    static func file(_ name: String, _ ext: String = "jpg") -> UIImage? {
        if let c = cache["f:" + name] { return c }
        guard let p = Bundle.main.path(forResource: name, ofType: ext), let im = UIImage(contentsOfFile: p) else { return nil }
        cache["f:" + name] = im
        return im
    }

    /// A lit ground material from a bundled texture pair; tiles is how many times it repeats per mesh UV unit.
    static func ground(_ name: String, tint: UIColor, rough: CGFloat = 0.9, tiles: Float = 1, relief: CGFloat = 1) -> SCNMaterial {
        let m = SCNMaterial()
        m.lightingModel = .physicallyBased
        m.diffuse.contents = file("t_" + name) ?? tint
        m.roughness.contents = rough
        m.metalness.contents = 0
        let tr = SCNMatrix4MakeScale(tiles, tiles, 1)
        for pr in [m.diffuse, m.normal] {
            pr.wrapS = .repeat; pr.wrapT = .repeat; pr.mipFilter = .linear; pr.maxAnisotropy = 8; pr.contentsTransform = tr
        }
        if let n = file("n_" + name) { m.normal.contents = n; m.normal.intensity = relief }
        return m
    }

    static func img(_ w: Int, _ h: Int, opaque: Bool = false, _ draw: (CGContext) -> Void) -> UIImage {
        let f = UIGraphicsImageRendererFormat()
        f.scale = 1; f.opaque = opaque
        f.preferredRange = .standard   // always full colour; a grey-only drawing would otherwise become a one-channel image
        return UIGraphicsImageRenderer(size: CGSize(width: w, height: h), format: f).image { ctx in draw(ctx.cgContext) }
    }
    static func rn(_ k: Int, _ s: Int = 0) -> CGFloat {
        let x = sin(Double(k) * 91.7 + Double(s) * 47.3 + 13.1) * 43758.5453
        return CGFloat(x - floor(x))
    }
    static func comps(_ c: UIColor) -> (CGFloat, CGFloat, CGFloat) {
        var r: CGFloat = 0, g: CGFloat = 0, b: CGFloat = 0, a: CGFloat = 0
        c.getRed(&r, green: &g, blue: &b, alpha: &a); return (r, g, b)
    }
    static func mix(_ a: UIColor, _ b: UIColor, _ t: CGFloat) -> UIColor {
        let x = comps(a), y = comps(b)
        return UIColor(red: x.0 + (y.0 - x.0) * t, green: x.1 + (y.1 - x.1) * t, blue: x.2 + (y.2 - x.2) * t, alpha: 1)
    }
    /// Draws at the point and at its wrapped copies, so textures tile without seams.
    static func wrap(_ size: CGFloat, _ x: CGFloat, _ y: CGFloat, _ body: (CGFloat, CGFloat) -> Void) {
        for ox in [-size, 0, size] { for oy in [-size, 0, size] { body(x + ox, y + oy) } }
    }

    // Track surface for a theme (also used, tinted, for the valley floor).
    static func surface(_ key: String, _ a: UIColor, _ b: UIColor, _ kind: String) -> UIImage {
        let ck = "s-" + key + kind
        if let c = cache[ck] { return c }
        let N = 256, S = CGFloat(N)
        let im = img(N, N, opaque: true) { g in
            g.setFillColor(a.cgColor); g.fill(CGRect(x: 0, y: 0, width: S, height: S))
            for k in 0..<90 {
                let c = mix(a, b, rn(k, 3)).withAlphaComponent(0.55)
                g.setFillColor(c.cgColor)
                let r = 10 + rn(k, 4) * 34
                wrap(S, rn(k, 1) * S, rn(k, 2) * S) { x, y in g.fillEllipse(in: CGRect(x: x - r, y: y - r * 0.8, width: r * 2, height: r * 1.6)) }
            }
            switch kind {
            case "grass":
                for k in 0..<900 {
                    let x = rn(k, 5) * S, y = rn(k, 6) * S, l = 4 + rn(k, 7) * 8
                    g.setStrokeColor((k % 3 == 0 ? UIColor(white: 1, alpha: 0.2) : UIColor(red: 0.05, green: 0.2, blue: 0.02, alpha: 0.22)).cgColor)
                    g.setLineWidth(1.4)
                    wrap(S, x, y) { xx, yy in g.move(to: CGPoint(x: xx, y: yy)); g.addLine(to: CGPoint(x: xx + (rn(k, 8) - 0.5) * 4, y: yy - l)); g.strokePath() }
                }
                for k in 0..<40 {
                    let cols: [UIColor] = [.white, rgb(255, 216, 74), rgb(255, 138, 184), rgb(200, 160, 255)]
                    g.setFillColor(cols[k % 4].cgColor)
                    wrap(S, rn(k, 9) * S, rn(k, 10) * S) { x, y in g.fillEllipse(in: CGRect(x: x - 2.5, y: y - 2.5, width: 5, height: 5)) }
                }
            case "snow":
                for k in 0..<500 { g.setFillColor(UIColor(white: 1, alpha: 0.5).cgColor); wrap(S, rn(k, 5) * S, rn(k, 6) * S) { x, y in g.fill(CGRect(x: x, y: y, width: 2, height: 2)) } }
                for k in 0..<14 {
                    g.setStrokeColor(UIColor(white: 1, alpha: 0.5).cgColor); g.setLineWidth(1.5)
                    var x = rn(k, 11) * S, y = rn(k, 12) * S; g.move(to: CGPoint(x: x, y: y))
                    for q in 0..<5 { x += (rn(k * 7 + q, 13) - 0.5) * 50; y += (rn(k * 5 + q, 14) - 0.5) * 50; g.addLine(to: CGPoint(x: x, y: y)) }
                    g.strokePath()
                }
            case "sand":
                for r in 0..<22 {
                    g.setStrokeColor(UIColor(red: 0.45, green: 0.3, blue: 0.1, alpha: 0.18).cgColor); g.setLineWidth(2)
                    let y0 = CGFloat(r) * S / 22
                    g.move(to: CGPoint(x: 0, y: y0)); for q in 0...16 { let x = CGFloat(q) * S / 16; g.addLine(to: CGPoint(x: x, y: y0 + sin(Double(q) * 0.785 + Double(r)) * 3)) }
                    g.strokePath()
                }
            case "metal":
                g.setStrokeColor(UIColor(white: 0, alpha: 0.35).cgColor); g.setLineWidth(3)
                for k in 0...4 { let p = CGFloat(k) * S / 4; g.move(to: CGPoint(x: p, y: 0)); g.addLine(to: CGPoint(x: p, y: S)); g.move(to: CGPoint(x: 0, y: p)); g.addLine(to: CGPoint(x: S, y: p)) }
                g.strokePath()
                g.setFillColor(UIColor(white: 1, alpha: 0.25).cgColor)
                for i in 0..<4 { for j in 0..<4 { for c in [(8, 8), (56, 8), (8, 56), (56, 56)] { g.fillEllipse(in: CGRect(x: CGFloat(i * 64 + c.0) - 2.5, y: CGFloat(j * 64 + c.1) - 2.5, width: 5, height: 5)) } } }
            case "basalt":
                g.setStrokeColor(rgb(255, 120, 30, 0.75).cgColor); g.setLineWidth(2.5)
                for k in 0..<16 {
                    var x = rn(k, 11) * S, y = rn(k, 12) * S; g.move(to: CGPoint(x: x, y: y))
                    for q in 0..<4 { x += (rn(k * 7 + q, 13) - 0.5) * 60; y += (rn(k * 5 + q, 14) - 0.5) * 60; g.addLine(to: CGPoint(x: x, y: y)) }
                    g.strokePath()
                }
            case "tech":
                g.setStrokeColor(UIColor(white: 1, alpha: 0.22).cgColor); g.setLineWidth(2)
                for k in 0...8 { let p = CGFloat(k) * S / 8; g.move(to: CGPoint(x: p, y: 0)); g.addLine(to: CGPoint(x: p, y: S)) }
                g.strokePath()
                g.setStrokeColor(UIColor(white: 0, alpha: 0.35).cgColor); g.setLineWidth(4)
                g.move(to: CGPoint(x: 0, y: S / 2)); g.addLine(to: CGPoint(x: S, y: S / 2)); g.strokePath()
            case "crystal":
                for k in 0..<30 {
                    g.setStrokeColor(UIColor(red: 1, green: 0.8, blue: 1, alpha: 0.25).cgColor); g.setLineWidth(1.6)
                    let x = rn(k, 11) * S, y = rn(k, 12) * S
                    g.move(to: CGPoint(x: x, y: y)); g.addLine(to: CGPoint(x: x + 26, y: y + 12)); g.addLine(to: CGPoint(x: x + 8, y: y + 32)); g.closePath(); g.strokePath()
                }
            case "slate":
                for k in 0..<60 { let x = rn(k, 11) * S, y = rn(k, 12) * S; g.setStrokeColor(UIColor(white: 1, alpha: 0.1).cgColor); g.setLineWidth(1.5); g.move(to: CGPoint(x: x, y: y)); g.addLine(to: CGPoint(x: x + 20 + rn(k, 3) * 40, y: y + 5)); g.strokePath() }
            case "stone":
                for k in 0..<40 { g.setFillColor(UIColor(white: 0, alpha: 0.12 + rn(k, 4) * 0.12).cgColor); let r = 4 + rn(k, 5) * 14; wrap(S, rn(k, 1) * S, rn(k, 2) * S) { x, y in g.fillEllipse(in: CGRect(x: x - r, y: y - r, width: r * 2, height: r * 2)) } }
            default: break
            }
            for k in 0..<700 {
                g.setFillColor((k % 2 == 0 ? UIColor(white: 1, alpha: 0.06) : UIColor(white: 0, alpha: 0.08)).cgColor)
                g.fill(CGRect(x: rn(k, 20) * S, y: rn(k, 21) * S, width: 1 + rn(k, 22) * 2, height: 1 + rn(k, 23) * 2))
            }
        }
        cache[ck] = im
        return im
    }

    static func rock(_ key: String, _ a: UIColor, _ b: UIColor) -> UIImage {
        let ck = "r-" + key
        if let c = cache[ck] { return c }
        let N = 256, S = CGFloat(N)
        let im = img(N, N, opaque: true) { g in
            g.setFillColor(a.cgColor); g.fill(CGRect(x: 0, y: 0, width: S, height: S))
            var y: CGFloat = 0, k = 0
            while y < S {
                let h = 10 + rn(k, 1) * 26
                g.setFillColor(mix(a, b, 0.15 + rn(k, 2) * 0.5).withAlphaComponent(0.7).cgColor)
                g.fill(CGRect(x: 0, y: y, width: S, height: h * 0.55))
                g.setFillColor(UIColor(white: 1, alpha: 0.08).cgColor)
                g.fill(CGRect(x: 0, y: y + h * 0.55, width: S, height: 2))
                y += h; k += 1
            }
            for k in 0..<120 {
                g.setFillColor((k % 2 == 0 ? UIColor(white: 0, alpha: 0.22) : UIColor(white: 1, alpha: 0.1)).cgColor)
                let r = 2 + rn(k, 5) * 7
                wrap(S, rn(k, 3) * S, rn(k, 4) * S) { x, y in g.fillEllipse(in: CGRect(x: x - r, y: y - r * 0.6, width: r * 2, height: r * 1.2)) }
            }
            g.setStrokeColor(UIColor(white: 0, alpha: 0.3).cgColor); g.setLineWidth(2)
            for k in 0..<10 {
                var x = rn(k, 11) * S, yy = rn(k, 12) * S; g.move(to: CGPoint(x: x, y: yy))
                for q in 0..<4 { x += (rn(k * 7 + q, 13) - 0.5) * 30; yy += rn(k * 5 + q, 14) * 30; g.addLine(to: CGPoint(x: x, y: yy)) }
                g.strokePath()
            }
        }
        cache[ck] = im
        return im
    }

    /// A tiling normal map of gentle ripples, for water.
    static func waterNormal() -> UIImage {
        if let f = file("n_water") { return f }
        if let c = cache["wn"] { return c }
        let N = 128
        var px = [UInt8](repeating: 255, count: N * N * 4)
        func h(_ x: Double, _ y: Double) -> Double {
            let t = 2 * Double.pi / Double(N)
            return sin(x * t * 2 + y * t) * 0.6 + sin(x * t * 3 - y * t * 4) * 0.4 + sin(y * t * 5 + 1.3) * 0.3 + sin((x + y) * t * 6) * 0.15
        }
        for y in 0..<N {
            for x in 0..<N {
                let dx = h(Double(x + 1), Double(y)) - h(Double(x - 1), Double(y)), dy = h(Double(x), Double(y + 1)) - h(Double(x), Double(y - 1))
                var nx = -dx * 1.4, ny = -dy * 1.4, nz = 1.0
                let l = sqrt(nx * nx + ny * ny + nz * nz); nx /= l; ny /= l; nz /= l
                let i = (y * N + x) * 4
                px[i] = UInt8((nx * 0.5 + 0.5) * 255); px[i + 1] = UInt8((ny * 0.5 + 0.5) * 255); px[i + 2] = UInt8((nz * 0.5 + 0.5) * 255); px[i + 3] = 255
            }
        }
        let cs = CGColorSpaceCreateDeviceRGB()
        let cg: CGImage? = px.withUnsafeMutableBytes { raw -> CGImage? in
            guard let ctx = CGContext(data: raw.baseAddress, width: N, height: N, bitsPerComponent: 8, bytesPerRow: N * 4, space: cs, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue) else { return nil }
            return ctx.makeImage()
        }
        let im = cg.map { UIImage(cgImage: $0) } ?? dot()
        cache["wn"] = im
        return im
    }

    /// Tiling clumps of white froth with soft alpha, drifted over rivers and streams.
    static func foam() -> UIImage {
        if let c = cache["fo"] { return c }
        if let f = file("foam", "png") { cache["fo"] = f; return f }
        let N = 256, S = CGFloat(N)
        let im = img(N, N) { g in
            let cs = CGColorSpaceCreateDeviceRGB()
            for k in 0..<140 {
                let x = rn(k, 11) * S, y = rn(k, 12) * S, r = 3 + rn(k, 13) * 13, a = 0.25 + rn(k, 14) * 0.5
                let grad = CGGradient(colorsSpace: cs, colors: [UIColor(white: 1, alpha: a).cgColor, UIColor(white: 1, alpha: 0).cgColor] as CFArray, locations: [0.3, 1])!
                for ox in [-S, 0, S] { for oy in [-S, 0, S] {
                    let c = CGPoint(x: x + ox, y: y + oy)
                    g.drawRadialGradient(grad, startCenter: c, startRadius: 0, endCenter: c, endRadius: r, options: [])
                } }
            }
        }
        cache["fo"] = im
        return im
    }

    /// A thin bright ring, for ripples.
    static func ring() -> UIImage {
        if let c = cache["rg"] { return c }
        let im = img(128, 128) { g in
            g.setStrokeColor(UIColor(white: 1, alpha: 0.9).cgColor); g.setLineWidth(7)
            g.strokeEllipse(in: CGRect(x: 8, y: 8, width: 112, height: 112))
            g.setStrokeColor(UIColor(white: 1, alpha: 0.35).cgColor); g.setLineWidth(14)
            g.strokeEllipse(in: CGRect(x: 14, y: 14, width: 100, height: 100))
        }
        cache["rg"] = im
        return im
    }

    /// White falling streaks with transparent gaps, for waterfalls.
    static func streaks() -> UIImage {
        if let c = cache["st"] { return c }
        let N = 128, S = CGFloat(N)
        let im = img(N, N * 2) { g in
            for k in 0..<70 {
                let x = rn(k, 1) * S, y = rn(k, 2) * S * 2, l = 30 + rn(k, 3) * 120, w = 2 + rn(k, 4) * 5
                g.setFillColor(UIColor(white: 1, alpha: 0.35 + rn(k, 5) * 0.55).cgColor)
                for oy in [-S * 2, 0, S * 2] { g.fill(CGRect(x: x, y: y + oy, width: w, height: l)) }
            }
            g.setFillColor(UIColor(red: 0.75, green: 0.9, blue: 1, alpha: 0.35).cgColor)
            g.fill(CGRect(x: 0, y: 0, width: S, height: S * 2))
        }
        cache["st"] = im
        return im
    }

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

    static func stripes(_ a: UIColor, _ b: UIColor, chevron: Bool) -> UIImage {
        let ck = "str-\(chevron)-\(a)-\(b)"
        if let c = cache[ck] { return c }
        let im = img(128, 128, opaque: true) { g in
            g.setFillColor(a.cgColor); g.fill(CGRect(x: 0, y: 0, width: 128, height: 128))
            g.setFillColor(b.cgColor)
            if chevron {
                for k in 0..<2 {
                    let y0 = CGFloat(k) * 64 + 10
                    g.move(to: CGPoint(x: 14, y: y0 + 40)); g.addLine(to: CGPoint(x: 64, y: y0)); g.addLine(to: CGPoint(x: 114, y: y0 + 40))
                    g.addLine(to: CGPoint(x: 114, y: y0 + 54)); g.addLine(to: CGPoint(x: 64, y: y0 + 16)); g.addLine(to: CGPoint(x: 14, y: y0 + 54)); g.closePath(); g.fillPath()
                }
            } else {
                for k in 0..<4 { g.fill(CGRect(x: 0, y: CGFloat(k) * 32 + 4, width: 128, height: 10)) }
                g.setFillColor(UIColor(white: 0, alpha: 0.4).cgColor)
                g.fill(CGRect(x: 0, y: 0, width: 8, height: 128)); g.fill(CGRect(x: 120, y: 0, width: 8, height: 128))
            }
        }
        cache[ck] = im
        return im
    }

    /// Equirectangular sky for the background and the image-based lighting.
    static func sky(_ key: String, _ th: Theme) -> UIImage {
        let ck = "sky-" + key
        if let c = cache[ck] { return c }
        if let f = file("sky_" + key) { return f }
        let W = 1024, H = 512, w = CGFloat(W), h = CGFloat(H)
        let im = img(W, H, opaque: true) { g in
            let cs = CGColorSpaceCreateDeviceRGB()
            let grad = CGGradient(colorsSpace: cs, colors: [th.skyTop.cgColor, mix(th.skyTop, th.skyHor, 0.55).cgColor, th.skyHor.cgColor, th.skyLow.cgColor, mix(th.skyLow, th.cliff2, 0.5).cgColor] as CFArray, locations: [0, 0.32, 0.5, 0.56, 1])!
            g.drawLinearGradient(grad, start: CGPoint(x: 0, y: 0), end: CGPoint(x: 0, y: h), options: [])
            if th.stars {
                for k in 0..<500 { g.setFillColor(UIColor(white: 1, alpha: 0.3 + rn(k, 3) * 0.7).cgColor); let z = 1 + rn(k, 4) * 1.8; g.fill(CGRect(x: rn(k, 1) * w, y: rn(k, 2) * h * 0.5, width: z, height: z)) }
            }
            let sx = w * 0.62, sy = h * 0.3
            let sg = CGGradient(colorsSpace: cs, colors: [th.sun.withAlphaComponent(0.95).cgColor, th.sun.withAlphaComponent(0.35).cgColor, th.sun.withAlphaComponent(0).cgColor] as CFArray, locations: [0, 0.08, 1])!
            g.drawRadialGradient(sg, startCenter: CGPoint(x: sx, y: sy), startRadius: 0, endCenter: CGPoint(x: sx, y: sy), endRadius: 170, options: [])
            g.setFillColor(UIColor.white.cgColor); g.fillEllipse(in: CGRect(x: sx - 12, y: sy - 12, width: 24, height: 24))
            if th.clouds {
                for k in 0..<26 {
                    let cx = rn(k, 5) * w, cy = h * (0.18 + rn(k, 6) * 0.26), sz = 20 + rn(k, 7) * 50
                    g.setFillColor(UIColor(white: 1, alpha: 0.55 + rn(k, 8) * 0.3).cgColor)
                    for p in [(0.0, 0.0, 1.0), (-0.9, 0.15, 0.7), (0.9, 0.18, 0.75), (0.35, -0.3, 0.7), (-0.35, -0.2, 0.6)] {
                        let r = sz * CGFloat(p.2)
                        for ox in [-w, 0, w] { g.fillEllipse(in: CGRect(x: cx + CGFloat(p.0) * sz - r + ox, y: cy + CGFloat(p.1) * sz - r * 0.55, width: r * 2, height: r * 1.1)) }
                    }
                }
            }
            if key == "space" {
                let px = w * 0.3, py = h * 0.28, pr: CGFloat = 70
                let pg = CGGradient(colorsSpace: cs, colors: [rgb(157, 184, 255).cgColor, rgb(58, 79, 174).cgColor, rgb(12, 18, 64).cgColor] as CFArray, locations: [0, 0.6, 1])!
                g.saveGState(); g.addEllipse(in: CGRect(x: px - pr, y: py - pr, width: pr * 2, height: pr * 2)); g.clip()
                g.drawRadialGradient(pg, startCenter: CGPoint(x: px - pr * 0.4, y: py - pr * 0.4), startRadius: 5, endCenter: CGPoint(x: px, y: py), endRadius: pr, options: [])
                g.restoreGState()
                g.setStrokeColor(UIColor(white: 0.85, alpha: 0.5).cgColor); g.setLineWidth(5)
                g.strokeEllipse(in: CGRect(x: px - pr * 1.8, y: py - pr * 0.35, width: pr * 3.6, height: pr * 0.7))
            }
        }
        cache[ck] = im
        return im
    }
}

// PBR material helpers.
func pbr(_ color: Any, rough: CGFloat = 0.8, metal: CGFloat = 0, emit: Any? = nil) -> SCNMaterial {
    let m = SCNMaterial()
    m.lightingModel = .physicallyBased
    m.diffuse.contents = color
    m.roughness.contents = rough
    m.metalness.contents = metal
    if let e = emit { m.emission.contents = e }
    m.diffuse.wrapS = .repeat; m.diffuse.wrapT = .repeat
    m.diffuse.mipFilter = .linear
    return m
}
