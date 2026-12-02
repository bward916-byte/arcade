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
}

func rgb(_ r: Int, _ g: Int, _ b: Int, _ a: CGFloat = 1) -> UIColor {
    return UIColor(red: CGFloat(r) / 255, green: CGFloat(g) / 255, blue: CGFloat(b) / 255, alpha: a)
}

let THEMES: [String: Theme] = [
    "meadow": Theme(top: rgb(104, 182, 72), top2: rgb(146, 206, 90), cliff: rgb(150, 112, 76), cliff2: rgb(98, 70, 48),
                    floor: rgb(84, 150, 62), floor2: rgb(120, 176, 80), skyTop: rgb(70, 132, 214), skyHor: rgb(255, 228, 186), skyLow: rgb(238, 226, 206),
                    fog: rgb(214, 228, 240), sun: rgb(255, 238, 205), sunI: 1450, liquid: rgb(52, 140, 210), liquidGlow: 0, liquidUp: -0.6,
                    water: rgb(64, 160, 225), props: "trees", stars: false, clouds: true, rain: false, lightI: 1.05),
    "ice": Theme(top: rgb(196, 216, 236), top2: rgb(170, 198, 228), cliff: rgb(110, 132, 166), cliff2: rgb(60, 78, 110),
                 floor: rgb(206, 222, 240), floor2: rgb(176, 200, 228), skyTop: rgb(70, 124, 200), skyHor: rgb(196, 220, 244), skyLow: rgb(180, 204, 230),
                 fog: rgb(176, 198, 226), sun: rgb(240, 246, 255), sunI: 950, liquid: rgb(120, 190, 236), liquidGlow: 0, liquidUp: -0.4,
                 water: rgb(110, 196, 240), props: "pines", stars: false, clouds: true, rain: false, lightI: 0.85),
    "toxic": Theme(top: rgb(122, 96, 160), top2: rgb(150, 120, 186), cliff: rgb(78, 62, 96), cliff2: rgb(40, 30, 52),
                   floor: rgb(56, 70, 40), floor2: rgb(80, 96, 50), skyTop: rgb(26, 40, 20), skyHor: rgb(120, 170, 70), skyLow: rgb(60, 90, 40),
                   fog: rgb(70, 100, 50), sun: rgb(200, 255, 170), sunI: 1000, liquid: rgb(110, 255, 70), liquidGlow: 0.9, liquidUp: 0.6,
                   water: rgb(110, 255, 80), props: "mushrooms", stars: false, clouds: false, rain: false, lightI: 0.9),
    "desert": Theme(top: rgb(222, 180, 112), top2: rgb(236, 200, 140), cliff: rgb(190, 120, 70), cliff2: rgb(140, 80, 44),
                    floor: rgb(226, 186, 120), floor2: rgb(240, 206, 150), skyTop: rgb(80, 140, 210), skyHor: rgb(255, 220, 160), skyLow: rgb(240, 210, 160),
                    fog: rgb(240, 220, 186), sun: rgb(255, 236, 200), sunI: 1600, liquid: rgb(60, 150, 200), liquidGlow: 0, liquidUp: -3,
                    water: rgb(70, 170, 220), props: "cacti", stars: false, clouds: false, rain: false, lightI: 1.3),
    "factory": Theme(top: rgb(120, 136, 128), top2: rgb(150, 166, 156), cliff: rgb(64, 74, 70), cliff2: rgb(30, 36, 34),
                     floor: rgb(46, 54, 52), floor2: rgb(70, 82, 76), skyTop: rgb(14, 28, 24), skyHor: rgb(70, 110, 90), skyLow: rgb(30, 46, 40),
                     fog: rgb(40, 60, 52), sun: rgb(210, 255, 230), sunI: 1100, liquid: rgb(60, 230, 200), liquidGlow: 0.6, liquidUp: -0.2,
                     water: rgb(70, 220, 210), props: "pipes", stars: false, clouds: false, rain: false, lightI: 1.0),
    "lava": Theme(top: rgb(92, 74, 66), top2: rgb(120, 96, 84), cliff: rgb(56, 40, 36), cliff2: rgb(24, 16, 14),
                  floor: rgb(40, 26, 22), floor2: rgb(70, 40, 30), skyTop: rgb(30, 6, 2), skyHor: rgb(190, 70, 20), skyLow: rgb(120, 30, 8),
                  fog: rgb(110, 36, 12), sun: rgb(255, 190, 140), sunI: 1100, liquid: rgb(255, 96, 20), liquidGlow: 1.6, liquidUp: 0.9,
                  water: rgb(255, 120, 30), props: "obsidian", stars: false, clouds: false, rain: false, lightI: 0.9),
    "storm": Theme(top: rgb(108, 114, 158), top2: rgb(134, 140, 180), cliff: rgb(60, 64, 90), cliff2: rgb(30, 32, 48),
                   floor: rgb(40, 44, 60), floor2: rgb(60, 66, 86), skyTop: rgb(12, 14, 36), skyHor: rgb(90, 100, 150), skyLow: rgb(40, 46, 70),
                   fog: rgb(46, 52, 84), sun: rgb(190, 205, 255), sunI: 900, liquid: rgb(40, 60, 100), liquidGlow: 0, liquidUp: 0.8,
                   water: rgb(80, 110, 170), props: "ruins", stars: false, clouds: false, rain: true, lightI: 0.85),
    "space": Theme(top: rgb(92, 168, 196), top2: rgb(130, 196, 220), cliff: rgb(44, 64, 100), cliff2: rgb(18, 26, 50),
                   floor: rgb(16, 22, 50), floor2: rgb(30, 44, 90), skyTop: rgb(4, 6, 20), skyHor: rgb(40, 60, 140), skyLow: rgb(10, 14, 40),
                   fog: rgb(16, 22, 56), sun: rgb(200, 220, 255), sunI: 1200, liquid: rgb(80, 200, 255), liquidGlow: 0.8, liquidUp: -0.3,
                   water: rgb(90, 210, 255), props: "antennas", stars: true, clouds: false, rain: false, lightI: 1.0),
    "void": Theme(top: rgb(176, 84, 160), top2: rgb(206, 120, 190), cliff: rgb(60, 22, 70), cliff2: rgb(24, 6, 30),
                  floor: rgb(30, 8, 40), floor2: rgb(60, 20, 70), skyTop: rgb(6, 0, 14), skyHor: rgb(110, 30, 120), skyLow: rgb(30, 6, 40),
                  fog: rgb(50, 12, 60), sun: rgb(255, 200, 250), sunI: 1000, liquid: rgb(255, 90, 230), liquidGlow: 1.0, liquidUp: 0.5,
                  water: rgb(255, 110, 230), props: "crystals", stars: true, clouds: false, rain: false, lightI: 0.9)
]

enum Tex {
    static var cache: [String: UIImage] = [:]

    static func img(_ w: Int, _ h: Int, opaque: Bool = false, _ draw: (CGContext) -> Void) -> UIImage {
        let f = UIGraphicsImageRendererFormat()
        f.scale = 1; f.opaque = opaque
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
