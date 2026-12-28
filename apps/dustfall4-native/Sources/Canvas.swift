import Foundation
#if canImport(CoreGraphics)
import CoreGraphics
import CoreText
#endif

// A drawing surface with the web canvas's own calls, over CoreGraphics. Colours are the game's number colours.

protocol Paint {}
extension Double: Paint {}
final class Grad: Paint {
    var stops: [(Double, Double)] = []
    let radial: Bool
    let v: [Double]
    init(radial: Bool, _ v: [Double]) { self.radial = radial; self.v = v }
    func addColorStop(_ t: Double, _ c: Double) { stops.append((clamp(t, 0, 1), c)) }
}
struct TM { var width: Double }
final class Bytes {
    var b: [UInt8]
    init(_ b: [UInt8]) { self.b = b }
    subscript(_ i: Double) -> Double { let k = ii(i); return k >= 0 && k < b.count ? Double(b[k]) : 0 }
    var length: Double { return Double(b.count) }
}
final class ImgData {
    let data: Bytes
    let width: Double
    let height: Double
    init(_ d: [UInt8], _ w: Double, _ h: Double) { data = Bytes(d); width = w; height = h }
}

/// A bitmap, with its size in real pixels as on the web.
final class Cv {
    private var w: Int
    private var h: Int
    private var ctx: Ctx?
    #if canImport(CoreGraphics)
    var cached: CGImage?
    #endif
    var dirty = true
    init(_ w: Double, _ h: Double) { self.w = max(1, Int(w)); self.h = max(1, Int(h)) }
    var width: Double {
        get { return Double(w) }
        set { let n = max(1, Int(newValue)); if n != w { w = n; ctx = nil; dirty = true } }
    }
    var height: Double {
        get { return Double(h) }
        set { let n = max(1, Int(newValue)); if n != h { h = n; ctx = nil; dirty = true } }
    }
    func getContext(_ kind: String = "2d") -> Ctx {
        if let c = ctx { return c }
        let c = Ctx(self, w, h)
        ctx = c
        return c
    }
    #if canImport(CoreGraphics)
    func image() -> CGImage? {
        if dirty || cached == nil { cached = getContext().cg?.makeImage(); dirty = false }
        return cached
    }
    #endif
}
func mkc(_ w: Double, _ h: Double) -> Cv { return Cv(floor(w), floor(h)) }
let NOCV = Cv(1, 1)
let NOCTX = NOCV.getContext()

final class Ctx {
    weak var owner: Cv?
    var canvas: Cv { return owner ?? NOCV }
    var fillStyle: Paint = RGBA(0, 0, 0, 1)
    var strokeStyle: Paint = RGBA(0, 0, 0, 1)
    var font = "10px sans-serif"
    var textAlign = "left"
    var textBaseline = "alphabetic"
    var shadowColor: Double = 0
    private var st: [(Paint, Paint, String, String, String, Double, Double, String, String, String, Double, Double)] = []

    #if canImport(CoreGraphics)
    let cg: CGContext?
    private let ph: CGFloat
    private let space = CGColorSpaceCreateDeviceRGB()
    var lineWidth: Double = 1 { didSet { cg?.setLineWidth(CGFloat(lineWidth)) } }
    var globalAlpha: Double = 1 { didSet { cg?.setAlpha(CGFloat(clamp(globalAlpha, 0, 1))) } }
    var globalCompositeOperation = "source-over" { didSet { cg?.setBlendMode(Ctx.mode(globalCompositeOperation)) } }
    var lineCap = "butt" { didSet { cg?.setLineCap(lineCap == "round" ? .round : (lineCap == "square" ? .square : .butt)) } }
    var lineJoin = "miter" { didSet { cg?.setLineJoin(lineJoin == "round" ? .round : (lineJoin == "bevel" ? .bevel : .miter)) } }
    var imageSmoothingEnabled = true { didSet { cg?.interpolationQuality = imageSmoothingEnabled ? .low : .none } }
    var shadowBlur: Double = 0 { didSet { applyShadow() } }
    var lineDashOffset: Double = 0

    init(_ cv: Cv, _ w: Int, _ h: Int) {
        owner = cv
        ph = CGFloat(h)
        let info = CGImageAlphaInfo.premultipliedFirst.rawValue | CGBitmapInfo.byteOrder32Little.rawValue
        cg = CGContext(data: nil, width: w, height: h, bitsPerComponent: 8, bytesPerRow: 0, space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: info)
        cg?.translateBy(x: 0, y: ph)
        cg?.scaleBy(x: 1, y: -1)
        cg?.interpolationQuality = .low
    }
    private static func mode(_ s: String) -> CGBlendMode {
        switch s {
        case "lighter": return .plusLighter
        case "destination-out": return .destinationOut
        case "destination-in": return .destinationIn
        case "source-atop": return .sourceAtop
        case "source-in": return .sourceIn
        case "destination-over": return .destinationOver
        case "multiply": return .multiply
        case "screen": return .screen
        case "overlay": return .overlay
        case "soft-light": return .softLight
        case "hard-light": return .hardLight
        case "color-dodge": return .colorDodge
        case "darken": return .darken
        case "lighten": return .lighten
        case "copy": return .copy
        default: return .normal
        }
    }
    private func cgColor(_ c: Double) -> CGColor {
        let p = colParts(c)
        return CGColor(colorSpace: space, components: [CGFloat(p.0 / 255), CGFloat(p.1 / 255), CGFloat(p.2 / 255), CGFloat(p.3)]) ?? CGColor(gray: 0, alpha: 1)
    }
    private func applyShadow() {
        if shadowBlur > 0 && shadowColor != 0 { cg?.setShadow(offset: .zero, blur: CGFloat(shadowBlur), color: cgColor(shadowColor)) } else { cg?.setShadow(offset: .zero, blur: 0, color: nil) }
    }
    private func touch() { owner?.dirty = true }
    private func setFill(_ c: Double) { let p = colParts(c); cg?.setFillColor(red: CGFloat(p.0 / 255), green: CGFloat(p.1 / 255), blue: CGFloat(p.2 / 255), alpha: CGFloat(p.3)) }
    private func setStroke(_ c: Double) { let p = colParts(c); cg?.setStrokeColor(red: CGFloat(p.0 / 255), green: CGFloat(p.1 / 255), blue: CGFloat(p.2 / 255), alpha: CGFloat(p.3)) }
    private func paintGrad(_ g: Grad) {
        guard let cg = cg, !g.stops.isEmpty else { return }
        var comps: [CGFloat] = [], locs: [CGFloat] = []
        for s in g.stops.sorted(by: { $0.0 < $1.0 }) {
            let p = colParts(s.1)
            locs.append(CGFloat(s.0)); comps.append(CGFloat(p.0 / 255)); comps.append(CGFloat(p.1 / 255)); comps.append(CGFloat(p.2 / 255)); comps.append(CGFloat(p.3))
        }
        guard let gr = CGGradient(colorSpace: space, colorComponents: comps, locations: locs, count: locs.count) else { return }
        let opt: CGGradientDrawingOptions = [.drawsBeforeStartLocation, .drawsAfterEndLocation]
        if g.radial {
            cg.drawRadialGradient(gr, startCenter: CGPoint(x: g.v[0], y: g.v[1]), startRadius: CGFloat(g.v[2]), endCenter: CGPoint(x: g.v[3], y: g.v[4]), endRadius: CGFloat(g.v[5]), options: opt)
        } else {
            cg.drawLinearGradient(gr, start: CGPoint(x: g.v[0], y: g.v[1]), end: CGPoint(x: g.v[2], y: g.v[3]), options: opt)
        }
    }

    func save() {
        st.append((fillStyle, strokeStyle, font, textAlign, textBaseline, lineWidth, globalAlpha, globalCompositeOperation, lineCap, lineJoin, shadowBlur, shadowColor))
        cg?.saveGState()
    }
    func restore() {
        guard let s = st.popLast() else { return }
        cg?.restoreGState()
        fillStyle = s.0; strokeStyle = s.1; font = s.2; textAlign = s.3; textBaseline = s.4
        lineWidth = s.5; globalAlpha = s.6; globalCompositeOperation = s.7; lineCap = s.8; lineJoin = s.9; shadowColor = s.11; shadowBlur = s.10
    }
    func translate(_ x: Double, _ y: Double) { if x.isFinite && y.isFinite { cg?.translateBy(x: CGFloat(x), y: CGFloat(y)) } }
    func scale(_ x: Double, _ y: Double) { if x.isFinite && y.isFinite { cg?.scaleBy(x: CGFloat(x == 0 ? 1e-6 : x), y: CGFloat(y == 0 ? 1e-6 : y)) } }
    func rotate(_ a: Double) { if a.isFinite { cg?.rotate(by: CGFloat(a)) } }
    func setTransform(_ a: Double, _ b: Double, _ c: Double, _ d: Double, _ e: Double, _ f: Double) {
        guard let cg = cg else { return }
        cg.concatenate(cg.ctm.inverted())
        cg.translateBy(x: 0, y: ph)
        cg.scaleBy(x: 1, y: -1)
        cg.concatenate(CGAffineTransform(a: CGFloat(a == 0 && b == 0 ? 1e-6 : a), b: CGFloat(b), c: CGFloat(c), d: CGFloat(d == 0 && c == 0 ? 1e-6 : d), tx: CGFloat(e), ty: CGFloat(f)))
    }
    func transform(_ a: Double, _ b: Double, _ c: Double, _ d: Double, _ e: Double, _ f: Double) {
        cg?.concatenate(CGAffineTransform(a: CGFloat(a), b: CGFloat(b), c: CGFloat(c), d: CGFloat(d), tx: CGFloat(e), ty: CGFloat(f)))
    }

    func beginPath() { cg?.beginPath() }
    func closePath() { if let cg = cg, !cg.isPathEmpty { cg.closePath() } }
    func moveTo(_ x: Double, _ y: Double) { if x.isFinite && y.isFinite { cg?.move(to: CGPoint(x: x, y: y)) } }
    func lineTo(_ x: Double, _ y: Double) {
        guard let cg = cg, x.isFinite, y.isFinite else { return }
        if cg.isPathEmpty { cg.move(to: CGPoint(x: x, y: y)) } else { cg.addLine(to: CGPoint(x: x, y: y)) }
    }
    func quadraticCurveTo(_ cx: Double, _ cy: Double, _ x: Double, _ y: Double) {
        guard let cg = cg, cx.isFinite, cy.isFinite, x.isFinite, y.isFinite else { return }
        if cg.isPathEmpty { cg.move(to: CGPoint(x: cx, y: cy)) }
        cg.addQuadCurve(to: CGPoint(x: x, y: y), control: CGPoint(x: cx, y: cy))
    }
    func bezierCurveTo(_ ax: Double, _ ay: Double, _ bx: Double, _ by: Double, _ x: Double, _ y: Double) {
        guard let cg = cg, ax.isFinite, ay.isFinite, bx.isFinite, by.isFinite, x.isFinite, y.isFinite else { return }
        if cg.isPathEmpty { cg.move(to: CGPoint(x: ax, y: ay)) }
        cg.addCurve(to: CGPoint(x: x, y: y), control1: CGPoint(x: ax, y: ay), control2: CGPoint(x: bx, y: by))
    }
    func arc(_ x: Double, _ y: Double, _ r: Double, _ a0: Double, _ a1: Double, _ ccw: Bool = false) {
        guard let cg = cg, r >= 0, x.isFinite, y.isFinite, r.isFinite, a0.isFinite, a1.isFinite else { return }
        var e = a1
        if !ccw && a1 - a0 >= TAU { e = a0 + TAU } else if ccw && a0 - a1 >= TAU { e = a0 - TAU }
        cg.addArc(center: CGPoint(x: x, y: y), radius: CGFloat(r), startAngle: CGFloat(a0), endAngle: CGFloat(e), clockwise: ccw)
    }
    func ellipse(_ x: Double, _ y: Double, _ rx: Double, _ ry: Double, _ rot: Double, _ a0: Double, _ a1: Double, _ ccw: Bool = false) {
        guard let cg = cg, rx > 0, ry > 0, x.isFinite, y.isFinite, rx.isFinite, ry.isFinite, rot.isFinite, a0.isFinite, a1.isFinite else { return }
        let t = CGAffineTransform(translationX: CGFloat(x), y: CGFloat(y)).rotated(by: CGFloat(rot)).scaledBy(x: CGFloat(rx), y: CGFloat(ry))
        cg.concatenate(t)
        var e = a1
        if !ccw && a1 - a0 >= TAU { e = a0 + TAU } else if ccw && a0 - a1 >= TAU { e = a0 - TAU }
        cg.addArc(center: .zero, radius: 1, startAngle: CGFloat(a0), endAngle: CGFloat(e), clockwise: ccw)
        cg.concatenate(t.inverted())
    }
    func rect(_ x: Double, _ y: Double, _ w: Double, _ h: Double) { if x.isFinite && y.isFinite && w.isFinite && h.isFinite { cg?.addRect(CGRect(x: x, y: y, width: w, height: h)) } }
    func roundRect(_ x: Double, _ y: Double, _ w: Double, _ h: Double, _ r: Double = 0) {
        if !(w > 0) || !(h > 0) || !x.isFinite || !y.isFinite || !r.isFinite { return }
        let rr = CGFloat(max(0, min(r, min(w, h) / 2)))
        cg?.addPath(CGPath(roundedRect: CGRect(x: x, y: y, width: w, height: h), cornerWidth: rr, cornerHeight: rr, transform: nil))
    }
    func setLineDash(_ d: [Double]) { cg?.setLineDash(phase: CGFloat(lineDashOffset), lengths: d.map { CGFloat($0) }) }

    func fill() {
        guard let cg = cg, !cg.isPathEmpty, let p = cg.path else { return }
        touch()
        if let g = fillStyle as? Grad {
            cg.saveGState(); cg.clip(); paintGrad(g); cg.restoreGState()
        } else if let c = fillStyle as? Double { setFill(c); cg.fillPath() } else { cg.beginPath() }
        cg.beginPath(); cg.addPath(p)
    }
    func stroke() {
        guard let cg = cg, !cg.isPathEmpty, let p = cg.path else { return }
        touch()
        if let g = strokeStyle as? Grad {
            cg.saveGState(); cg.replacePathWithStrokedPath(); cg.clip(); paintGrad(g); cg.restoreGState()
        } else if let c = strokeStyle as? Double { setStroke(c); cg.strokePath() } else { cg.beginPath() }
        cg.beginPath(); cg.addPath(p)
    }
    func clip() {
        guard let cg = cg else { return }
        if cg.isPathEmpty { cg.clip(to: .zero); return }
        guard let p = cg.path else { return }
        cg.clip()
        cg.beginPath(); cg.addPath(p)
    }
    func clip(_ rule: String) {
        guard let cg = cg, !cg.isPathEmpty, let p = cg.path else { return }
        cg.clip(using: rule == "evenodd" ? .evenOdd : .winding)
        cg.beginPath(); cg.addPath(p)
    }
    func fillRect(_ x: Double, _ y: Double, _ w: Double, _ h: Double) {
        guard let cg = cg, x.isFinite, y.isFinite, w.isFinite, h.isFinite else { return }
        touch()
        let r = CGRect(x: x, y: y, width: w, height: h).standardized
        if let g = fillStyle as? Grad {
            cg.saveGState(); cg.clip(to: r); paintGrad(g); cg.restoreGState()
        } else if let c = fillStyle as? Double { setFill(c); cg.fill(r) }
    }
    func strokeRect(_ x: Double, _ y: Double, _ w: Double, _ h: Double) {
        guard let cg = cg else { return }
        touch()
        if let c = strokeStyle as? Double { setStroke(c); cg.stroke(CGRect(x: x, y: y, width: w, height: h).standardized) }
    }
    func clearRect(_ x: Double, _ y: Double, _ w: Double, _ h: Double) { touch(); cg?.clear(CGRect(x: x, y: y, width: w, height: h)) }

    func drawImage(_ img: Cv, _ x: Double, _ y: Double) { drawImage(img, x, y, img.width, img.height) }
    /// Lays a decoded picture over the whole of this canvas, smoothly scaled.
    func drawCG(_ im: CGImage, _ w: Double, _ h: Double) {
        guard let cg = cg else { return }
        touch()
        cg.saveGState()
        cg.interpolationQuality = .high
        cg.translateBy(x: 0, y: CGFloat(h))
        cg.scaleBy(x: 1, y: -1)
        cg.draw(im, in: CGRect(x: 0, y: 0, width: w, height: h))
        cg.restoreGState()
    }
    func drawImage(_ img: Cv, _ x: Double, _ y: Double, _ w: Double, _ h: Double) {
        guard let cg = cg, img !== owner, let im = img.image(), w.isFinite, h.isFinite, x.isFinite, y.isFinite else { return }
        touch()
        cg.saveGState()
        cg.translateBy(x: CGFloat(x), y: CGFloat(y + h))
        cg.scaleBy(x: 1, y: -1)
        cg.draw(im, in: CGRect(x: 0, y: 0, width: w, height: h))
        cg.restoreGState()
    }
    func drawImage(_ img: Cv, _ sx: Double, _ sy: Double, _ sw: Double, _ sh: Double, _ x: Double, _ y: Double, _ w: Double, _ h: Double) {
        guard let cg = cg, img !== owner, let full = img.image(), let im = full.cropping(to: CGRect(x: sx, y: sy, width: sw, height: sh)) else { return }
        touch()
        cg.saveGState()
        cg.translateBy(x: CGFloat(x), y: CGFloat(y + h))
        cg.scaleBy(x: 1, y: -1)
        cg.draw(im, in: CGRect(x: 0, y: 0, width: w, height: h))
        cg.restoreGState()
    }
    func getImageData(_ x: Double, _ y: Double, _ w: Double, _ h: Double) -> ImgData {
        let wi = max(1, Int(w)), hi = max(1, Int(h))
        var out = [UInt8](repeating: 0, count: wi * hi * 4)
        guard let cg = cg, let raw = cg.data else { return ImgData(out, Double(wi), Double(hi)) }
        let bpr = cg.bytesPerRow, src = raw.assumingMemoryBound(to: UInt8.self), x0 = Int(x), y0 = Int(y)
        for yy in 0..<hi {
            let sy = yy + y0
            if sy < 0 || sy >= cg.height { continue }
            for xx in 0..<wi {
                let sx = xx + x0
                if sx < 0 || sx >= cg.width { continue }
                let s = sy * bpr + sx * 4, d = (yy * wi + xx) * 4
                out[d] = src[s + 2]; out[d + 1] = src[s + 1]; out[d + 2] = src[s]; out[d + 3] = src[s + 3]
            }
        }
        return ImgData(out, Double(wi), Double(hi))
    }

    // ---------- lettering
    private var fontCache: [String: CTFont] = [:]
    private func ctFont() -> CTFont {
        if let f = fontCache[font] { return f }
        var size = 10.0, bold = false
        for part in font.split(separator: " ") {
            if part.hasSuffix("px"), let v = Double(part.dropLast(2)) { size = v }
            if part == "bold" || part == "700" || part == "800" || part == "900" || part == "600" { bold = true }
        }
        let f: CTFont
        if font.contains("Rye") { f = CTFontCreateWithName("Rye-Regular" as CFString, CGFloat(size), nil) }
        else if font.contains("Georgia") { f = CTFontCreateWithName((bold ? "Georgia-Bold" : "Georgia") as CFString, CGFloat(size), nil) }
        else { f = CTFontCreateUIFontForLanguage(bold ? .emphasizedSystem : .system, CGFloat(size), nil) ?? CTFontCreateWithName("Helvetica" as CFString, CGFloat(size), nil) }
        fontCache[font] = f
        return f
    }
    private func line(_ s: String, _ col: Double) -> CTLine {
        let attrs: [NSAttributedString.Key: Any] = [
            NSAttributedString.Key(kCTFontAttributeName as String): ctFont(),
            NSAttributedString.Key(kCTForegroundColorAttributeName as String): cgColor(col)
        ]
        return CTLineCreateWithAttributedString(NSAttributedString(string: s, attributes: attrs))
    }
    func measureText(_ s: String) -> TM { return TM(width: Double(CTLineGetTypographicBounds(line(s, 0), nil, nil, nil))) }
    func fillText(_ s: String, _ x: Double, _ y: Double, _ maxW: Double = 0) {
        guard let cg = cg, x.isFinite, y.isFinite else { return }
        touch()
        let col = (fillStyle as? Double) ?? RGBA(255, 255, 255, 1)
        let ln = line(s, col)
        var asc: CGFloat = 0, desc: CGFloat = 0
        let w = Double(CTLineGetTypographicBounds(ln, &asc, &desc, nil))
        var k = 1.0
        if maxW > 0 && w > maxW { k = maxW / w }
        var ox = 0.0
        if textAlign == "center" { ox = -w * k / 2 } else if textAlign == "right" || textAlign == "end" { ox = -w * k }
        var oy = 0.0
        if textBaseline == "middle" { oy = Double(asc - desc) / 2 * 0.86 } else if textBaseline == "top" || textBaseline == "hanging" { oy = Double(asc) * 0.9 } else if textBaseline == "bottom" { oy = -Double(desc) }
        cg.saveGState()
        cg.translateBy(x: CGFloat(x + ox), y: CGFloat(y + oy))
        cg.scaleBy(x: CGFloat(k), y: -1)
        cg.textMatrix = .identity
        cg.textPosition = .zero
        CTLineDraw(ln, cg)
        cg.restoreGState()
    }
    func strokeText(_ s: String, _ x: Double, _ y: Double, _ maxW: Double = 0) {
        // an outline is drawn as the same word in the stroke colour, nudged round the letter
        guard let c = strokeStyle as? Double else { return }
        let keep = fillStyle, d = max(0.6, lineWidth / 2)
        fillStyle = c
        for (dx, dy) in [(-d, 0.0), (d, 0.0), (0.0, -d), (0.0, d), (-d * 0.7, -d * 0.7), (d * 0.7, -d * 0.7), (-d * 0.7, d * 0.7), (d * 0.7, d * 0.7)] { fillText(s, x + dx, y + dy, maxW) }
        fillStyle = keep
    }
    func createLinearGradient(_ x0: Double, _ y0: Double, _ x1: Double, _ y1: Double) -> Grad { return Grad(radial: false, [x0, y0, x1, y1]) }
    func createRadialGradient(_ x0: Double, _ y0: Double, _ r0: Double, _ x1: Double, _ y1: Double, _ r1: Double) -> Grad { return Grad(radial: true, [x0, y0, max(0, r0), x1, y1, max(0, r1)]) }
    #else
    // ---------- the same calls with nothing behind them, for checking the game code off a Mac
    var lineWidth: Double = 1
    var globalAlpha: Double = 1
    var globalCompositeOperation = "source-over"
    var lineCap = "butt"
    var lineJoin = "miter"
    var imageSmoothingEnabled = true
    var shadowBlur: Double = 0
    var lineDashOffset: Double = 0
    init(_ cv: Cv, _ w: Int, _ h: Int) { owner = cv }
    func save() {}
    func restore() {}
    func translate(_ x: Double, _ y: Double) {}
    func scale(_ x: Double, _ y: Double) {}
    func rotate(_ a: Double) {}
    func setTransform(_ a: Double, _ b: Double, _ c: Double, _ d: Double, _ e: Double, _ f: Double) {}
    func transform(_ a: Double, _ b: Double, _ c: Double, _ d: Double, _ e: Double, _ f: Double) {}
    func beginPath() {}
    func closePath() {}
    func moveTo(_ x: Double, _ y: Double) {}
    func lineTo(_ x: Double, _ y: Double) {}
    func quadraticCurveTo(_ cx: Double, _ cy: Double, _ x: Double, _ y: Double) {}
    func bezierCurveTo(_ ax: Double, _ ay: Double, _ bx: Double, _ by: Double, _ x: Double, _ y: Double) {}
    func arc(_ x: Double, _ y: Double, _ r: Double, _ a0: Double, _ a1: Double, _ ccw: Bool = false) {}
    func ellipse(_ x: Double, _ y: Double, _ rx: Double, _ ry: Double, _ rot: Double, _ a0: Double, _ a1: Double, _ ccw: Bool = false) {}
    func rect(_ x: Double, _ y: Double, _ w: Double, _ h: Double) {}
    func roundRect(_ x: Double, _ y: Double, _ w: Double, _ h: Double, _ r: Double = 0) {}
    func setLineDash(_ d: [Double]) {}
    func fill() {}
    func stroke() {}
    func clip() {}
    func clip(_ rule: String) {}
    func fillRect(_ x: Double, _ y: Double, _ w: Double, _ h: Double) {}
    func strokeRect(_ x: Double, _ y: Double, _ w: Double, _ h: Double) {}
    func clearRect(_ x: Double, _ y: Double, _ w: Double, _ h: Double) {}
    func drawImage(_ img: Cv, _ x: Double, _ y: Double) {}
    func drawImage(_ img: Cv, _ x: Double, _ y: Double, _ w: Double, _ h: Double) {}
    func drawImage(_ img: Cv, _ sx: Double, _ sy: Double, _ sw: Double, _ sh: Double, _ x: Double, _ y: Double, _ w: Double, _ h: Double) {}
    func getImageData(_ x: Double, _ y: Double, _ w: Double, _ h: Double) -> ImgData { return ImgData([], w, h) }
    func measureText(_ s: String) -> TM { return TM(width: 0) }
    func fillText(_ s: String, _ x: Double, _ y: Double, _ maxW: Double = 0) {}
    func strokeText(_ s: String, _ x: Double, _ y: Double, _ maxW: Double = 0) {}
    func createLinearGradient(_ x0: Double, _ y0: Double, _ x1: Double, _ y1: Double) -> Grad { return Grad(radial: false, [x0, y0, x1, y1]) }
    func createRadialGradient(_ x0: Double, _ y0: Double, _ r0: Double, _ x1: Double, _ y1: Double, _ r1: Double) -> Grad { return Grad(radial: true, [x0, y0, r0, x1, y1, r1]) }
    #endif
}
