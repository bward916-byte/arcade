import Foundation
import simd

// Course: the downhill track, built from the level text. Mirrors the tested prototype.
let DS: Float = 0.25
let SHO: Float = 0.6
let BR: Float = 0.3
let GS: Float = 14
let GRAV: Float = 30
let STEP: Float = 0.35
let MAXV: Float = 11
let ACC: Float = 13

enum Surf: Int { case grass = 0, ice, conv, crumble, boost, mud, slick }

struct Sample {
    var x: Float, y: Float, z: Float, hd: Float, w: Float
    var surf: Surf
    var lane: Float, spd: Float
    var prof: Int, dep: Float
    var flowA: Float, flowS: Float, wind: Float
    var tube: Int, zone: Int
    var river: Bool, water: Bool
    var hz: Int = -1
}

final class Zone {
    let type: String
    var s0: Float, s1: Float
    var dir: Float = 0, P: Float = 0
    var botGo = false
    init(_ t: String, _ a: Float, _ b: Float) { type = t; s0 = a; s1 = b }
}

final class Pow { let type: String; let s: Float; let u: Float; var got = false
    init(_ t: String, _ s: Float, _ u: Float) { type = t; self.s = s; self.u = u } }
final class Ham { let s: Float; let P: Float; var cd: Float = 0; var u: Float = 0; var du: Float = 0
    init(_ s: Float, _ P: Float) { self.s = s; self.P = P } }

/// Something solid on the track to steer around: a boulder, or one piece of a fallen log.
final class Obs { let s: Float; let u: Float; let r: Float; let log: Bool; var x: Float = 0, y: Float = 0, z: Float = 0
    init(_ s: Float, _ u: Float, _ r: Float, _ log: Bool) { self.s = s; self.u = u; self.r = r; self.log = log } }
/// A fallen log for drawing: it lies across the track from one edge to just past the middle.
struct LogSpan { let s: Float; let side: Float; let hw: Float }

struct LevelDef { var name: String; var theme: String; var time: Float; var ops: [[String]] }

func parseLevels(_ txt: String) -> [LevelDef] {
    var out: [LevelDef] = []
    for raw in txt.components(separatedBy: "\n") {
        let line = raw.trimmingCharacters(in: .whitespaces)
        if line.isEmpty { continue }
        if line.hasPrefix("level ") {
            let parts = String(line.dropFirst(6)).components(separatedBy: "|")
            out.append(LevelDef(name: parts[0], theme: parts.count > 1 ? parts[1] : "meadow", time: parts.count > 2 ? (Float(parts[2]) ?? 90) : 90, ops: []))
        } else if !out.isEmpty {
            out[out.count - 1].ops.append(line.split(separator: " ").map { String($0) })
        }
    }
    return out
}

struct Frame { let t0: Float, t1: Float, r0: Float, r1: Float }
@inline(__always) func frameOf(_ c: Sample) -> Frame { return Frame(t0: sin(c.hd), t1: cos(c.hd), r0: cos(c.hd), r1: -sin(c.hd)) }

final class Course {
    let def: LevelDef
    var S: [Sample] = []
    var zones: [Zone] = []
    var checks: [Float] = []
    var pows: [Pow] = []
    var hams: [Ham] = []
    var obs: [Obs] = []
    var logs: [LogSpan] = []
    var len: Float = 0
    var goalS: Float = 1e9

    init(_ def: LevelDef) {
        self.def = def
        build()
    }

    private func build() {
        var x: Float = 0, y: Float = 30, z: Float = 0, hd: Float = 0, w: Float = 6
        var surf: Surf = .grass
        var lane: Float = 0, spd: Float = 0
        var prof = 0, dep: Float = 0, flowA: Float = 0, flowS: Float = 0, wind: Float = 0
        var tube = -1, zone = -1, river = false, water = false
        func push() {
            S.append(Sample(x: x, y: y, z: z, hd: hd, w: w, surf: surf, lane: lane, spd: spd, prof: prof, dep: dep,
                            flowA: flowA + (surf == .conv ? 2.4 : 0), flowS: flowS, wind: wind, tube: tube, zone: zone, river: river, water: water))
        }
        func adv(_ dy: Float) { x += sin(hd) * DS; z += cos(hd) * DS; y += dy; push() }
        func run(_ L: Float, _ D: Float) { let n = max(1, Int((L / DS).rounded())); for _ in 0..<n { adv(-D / Float(n)) } }
        func sNow() -> Float { return Float(S.count - 1) * DS }
        func reset() { prof = 0; dep = 0; flowA = 0; flowS = 0; wind = 0; tube = -1; zone = -1; river = false; water = false }
        push()
        run(4, 0.1)
        for p in def.ops {
            let a: [Float] = p.dropFirst().map { Float($0) ?? 0 }
            func A(_ i: Int) -> Float { return i < a.count ? a[i] : 0 }
            switch p[0] {
            case "w": w = A(0)
            case "lane": lane = A(0)
            case "spd": spd = A(0)
            case "surf":
                let n = p.count > 1 ? p[1] : "grass"
                surf = n == "ice" ? .ice : n == "conv" ? .conv : n == "crumble" ? .crumble : n == "boost" ? .boost : n == "mud" ? .mud : n == "slick" ? .slick : .grass
            case "run": run(A(0), A(1))
            case "bend":
                let L = abs(A(0)) * .pi / 180 * A(1), n = max(1, Int((L / DS).rounded())), dh = A(0) * .pi / 180 / Float(n)
                for _ in 0..<n { hd += dh / 2; adv(-A(2) / Float(n)); hd += dh / 2 }
            case "hills":
                let n = max(1, Int((A(0) / DS).rounded())), m = Float(max(1, Int((A(0) / 7).rounded()))), y0 = y
                for k in 1...n { let u = Float(k) / Float(n); let ny = y0 - A(1) * u + A(2) * sin(.pi * m * u); adv(ny - y) }
            case "pipe": prof = 1; dep = A(2); run(A(0), A(1)); reset()
            case "river":
                let s0 = sNow(); river = true; water = true; flowS = A(1) * 2.8; run(A(0), 0); reset()
                let zn = Zone("river", s0, sNow()); zn.dir = A(1); zones.append(zn)
            case "stream":
                let s0 = sNow(); water = true; flowA = 2.8; run(A(0), A(1)); reset(); zones.append(Zone("stream", s0, sNow()))
            case "side":
                let s0 = sNow(); let sv = surf; surf = .conv; flowS = A(2) * 2.4; flowA = -2.4; run(A(0), A(1)); reset(); surf = sv
                let zn = Zone("side", s0, sNow()); zn.dir = A(2); zones.append(zn)
            case "tube":
                let id = zones.count, s0 = sNow(), n = max(1, Int((A(0) / DS).rounded())), dh = A(2) * .pi / 180 / Float(n)
                zones.append(Zone("tube", s0, 0)); tube = id; zone = id
                for _ in 0..<n { hd += dh / 2; adv(-A(1) / Float(n)); hd += dh / 2 }
                reset(); zones[id].s1 = sNow()
            case "plunge":
                // a sheer drop: the lip holds its height for two steps, then the ground steps down by A(1); A(2) = 1 pours a waterfall over it
                let id = zones.count, s0 = sNow(), n = max(4, Int((A(0) / DS).rounded()))
                let zn = Zone("plunge", s0, 0); zn.P = A(1); zn.dir = A(2); zones.append(zn); tube = id; zone = id
                adv(0); adv(0); adv(-A(1))
                for _ in 3..<n { adv(0) }
                reset(); zones[id].s1 = sNow()
            case "rock": obs.append(Obs(sNow(), A(0), A(1), false))
            case "log":
                let hw = w / 2, sd: Float = A(0) < 0 ? -1 : 1
                var u = hw + 0.3
                while u > -0.1 { obs.append(Obs(sNow(), sd * u, 0.3, true)); u -= 0.5 }
                logs.append(LogSpan(s: sNow(), side: sd, hw: hw))
            case "check": checks.append(max(0, sNow() - 1))
            case "pow": pows.append(Pow(p.count > 1 ? p[1] : "time", max(1, sNow() - 1.5), A(1)))
            case "ham": hams.append(Ham(sNow() - A(1), A(0)))
            case "wind":
                let s0 = sNow(); wind = A(2); run(A(0), A(1)); reset(); let zn = Zone("wind", s0, sNow()); zn.dir = A(2); zones.append(zn)
            case "acid":
                let s0 = sNow(); run(A(0), 0.3); let zn = Zone("acid", s0, sNow()); zn.P = A(1); zones.append(zn)
            case "goal":
                w += 1; let s0 = sNow(); run(6, 0.2); zones.append(Zone("goal", s0 + 2.5, sNow()))
            default: break
            }
        }
        len = sNow()
        for o in obs { let p = at(o.s, o.u); o.x = p.x; o.y = p.y; o.z = p.z }
        for (k, zn) in zones.enumerated() {
            if zn.type == "goal" { goalS = zn.s0 }
            if zn.type == "acid" {
                let a = Int((zn.s0 / DS).rounded()), b = min(S.count - 1, Int((zn.s1 / DS).rounded()))
                if a <= b { for i in a...b { S[i].hz = k } }
            }
        }
    }

    @inline(__always) func idx(_ s: Float) -> Int { if !s.isFinite { return 0 }; let k = (s / DS).rounded(); if k <= 0 { return 0 }; if k >= Float(S.count - 1) { return S.count - 1 }; return Int(k) }
    func sample(_ s: Float) -> Sample { return S[idx(s)] }
    func at(_ s: Float, _ u: Float) -> SIMD3<Float> {
        let c = S[idx(s)], f = frameOf(c)
        return SIMD3<Float>(c.x + f.r0 * u, c.y, c.z + f.r1 * u)
    }

    /// Like at(), but blends between neighbouring samples so motion along the track is smooth.
    func atSmooth(_ s: Float, _ u: Float) -> SIMD3<Float> {
        if !s.isFinite || S.count < 2 { return at(0, u) }
        let x = max(0, min(Float(S.count - 1), s / DS))
        let i = min(S.count - 2, Int(x)), t = x - Float(i)
        let a = S[i], b = S[i + 1], fa = frameOf(a), fb = frameOf(b)
        let pa = SIMD3<Float>(a.x + fa.r0 * u, a.y, a.z + fa.r1 * u)
        let pb = SIMD3<Float>(b.x + fb.r0 * u, b.y, b.z + fb.r1 * u)
        return pa + (pb - pa) * t
    }

    func nearest(_ x: Float, _ z: Float, _ yq: Float, _ hint: Int) -> Int {
        var best = -1, bd: Float = 1e9
        func scan(_ a: Int, _ b: Int) {
            if a > b { return }
            for i in a...b {
                let c = S[i]
                if abs(c.y - yq) > 3.5 { continue }
                let dx = c.x - x, dz = c.z - z, d = dx * dx + dz * dz
                if d < bd { bd = d; best = i }
            }
        }
        scan(max(0, hint - 120), min(S.count - 1, hint + 120))
        if best < 0 || bd > (S[best].w / 2 + 3) * (S[best].w / 2 + 3) {
            let b0 = best, d0 = bd
            scan(0, S.count - 1)
            if best < 0 { best = b0; bd = d0 }
        }
        return best
    }

    @inline(__always) func prof(_ c: Sample, _ au: Float) -> Float {
        let hw = c.w / 2, k = au / hw
        return c.prof == 1 ? c.dep * k * k : -0.08 * k * k
    }
}
