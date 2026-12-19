import Foundation
import simd

typealias V3 = SIMD3<Float>

@inline(__always) func clampf(_ v: Float, _ a: Float, _ b: Float) -> Float { return max(a, min(b, v)) }
@inline(__always) func lerpf(_ a: Float, _ b: Float, _ t: Float) -> Float { return a + (b - a) * t }
@inline(__always) func sstep(_ a: Float, _ b: Float, _ v: Float) -> Float { let t = clampf((v - a) / (b - a), 0, 1); return t * t * (3 - 2 * t) }
@inline(__always) func rnf(_ k: Int, _ s: Int = 0) -> Float { let x = sin(Double(k) * 12.9898 + Double(s) * 78.233) * 43758.5453; return Float(x - floor(x)) }

func hash2(_ x: Int, _ z: Int, _ seed: Int) -> Float {
    var h = UInt32(truncatingIfNeeded: x &* 374761393 &+ z &* 668265263 &+ seed &* 2147483647)
    h = (h ^ (h >> 13)) &* 1274126177
    h = h ^ (h >> 16)
    return Float(h & 0xFFFF) / 65535
}

/// Smooth noise between 0 and 1.
func vnoise(_ x: Float, _ z: Float, _ seed: Int) -> Float {
    let fx = floor(x), fz = floor(z)
    let ix = Int(fx), iz = Int(fz)
    var tx = x - fx, tz = z - fz
    tx = tx * tx * (3 - 2 * tx); tz = tz * tz * (3 - 2 * tz)
    let a = hash2(ix, iz, seed), b = hash2(ix + 1, iz, seed), c = hash2(ix, iz + 1, seed), d = hash2(ix + 1, iz + 1, seed)
    return lerpf(lerpf(a, b, tx), lerpf(c, d, tx), tz)
}

func fbm(_ x: Float, _ z: Float, _ seed: Int) -> Float {
    let a = vnoise(x, z, seed)
    let b = vnoise(x * 2.07 + 13.1, z * 2.07 + 7.7, seed + 1)
    let c = vnoise(x * 4.3 + 3.3, z * 4.3 + 19.2, seed + 2)
    return a * 0.57 + b * 0.29 + c * 0.14
}

/// One stretch of chute. turn is the total change of direction in degrees, right is positive.
struct Piece {
    var len: Float
    var turn: Float
    var g: Float
    var hw: Float
    var oL: Float
    var oR: Float
    var fork: Float
    var kind: Int = 0       // 0 chute, 1 glass tube, 2 open panels
}

/// A straight. o names the sides with a low open rim: "l", "r" or "lr".
func st(_ len: Float, _ g: Float = 0.14, hw: Float = 4.2, o: String = "") -> Piece {
    return Piece(len: len, turn: 0, g: g, hw: hw, oL: o.contains("l") ? 1 : 0, oR: o.contains("r") ? 1 : 0, fork: 0)
}

/// A bend of deg degrees at radius r. o: "o" outer rim open, "i" inner rim open, "b" both.
func tn(_ deg: Float, _ r: Float, _ g: Float = 0.13, hw: Float = 4.2, o: String = "") -> Piece {
    let right = deg > 0
    var oL: Float = 0, oR: Float = 0
    if o.contains("o") || o.contains("b") { if right { oL = 1 } else { oR = 1 } }
    if o.contains("i") || o.contains("b") { if right { oR = 1 } else { oL = 1 } }
    return Piece(len: abs(deg) * Float.pi / 180 * r, turn: deg, g: g, hw: hw, oL: oL, oR: oR, fork: 0)
}

/// A fork: the chute splits round an island. fast is the side of the quick, risky lane (-1 left, 1 right).
func fo(_ len: Float, _ fast: Float, deg: Float = 0, g: Float = 0.14) -> Piece {
    return Piece(len: len, turn: deg, g: g, hw: 4.2, oL: 0, oR: 0, fork: fast)
}

struct RunDef {
    let name: String
    let theme: String
    let seed: Int
    let rockEvery: Float
    let driftEvery: Float
    let factor: Float
    let relief: Float
    let pieces: [Piece]
}

let RUNS: [RunDef] = [
    RunDef(name: "Summit Glacier", theme: "glacier", seed: 3, rockEvery: 0, driftEvery: 0, factor: 1.3, relief: 26, pieces: [
        st(50, 0.12), tn(35, 80), st(40), tn(-60, 70), st(50, 0.16), tn(70, 60), st(30), tn(-80, 55), st(60, 0.18), fo(110, 1), tn(55, 65), st(40),
        tn(-40, 80), st(60, 0.17), tn(-65, 60), st(40), tn(95, 50), st(50, 0.18, hw: 3.4), tn(-70, 55), fo(110, -1), tn(40, 80), st(40, 0.16),
        tn(-50, 70), tn(50, 70), st(70, 0.12)
    ]),
    RunDef(name: "Pine Line", theme: "pines", seed: 5, rockEvery: 0, driftEvery: 95, factor: 1.26, relief: 22, pieces: [
        st(40), tn(-50, 60), st(40, 0.17), tn(90, 50, o: "o"), st(50), tn(-110, 45), st(40, 0.18, hw: 3.3), tn(60, 60, o: "o"), fo(120, -1, deg: -30),
        st(30), tn(-70, 50, o: "o"), tn(80, 50), st(60, 0.16), tn(-45, 70, o: "o"), st(50, 0.19), tn(100, 44, o: "o"), st(40, hw: 3.3), tn(-100, 44),
        st(40, 0.17), fo(110, 1, deg: 20), tn(-60, 55, o: "o"), tn(70, 50, o: "o"), st(50, 0.18), tn(-40, 80), st(60)
    ]),
    RunDef(name: "Timber Flume", theme: "timber", seed: 8, rockEvery: 85, driftEvery: 0, factor: 1.22, relief: 18, pieces: [
        st(40, 0.15), tn(60, 45), tn(-60, 45), st(40, 0.18, hw: 3.3), tn(-95, 40, o: "o"), st(40), tn(120, 38), st(30, 0.17), fo(110, 1, deg: 25),
        tn(-75, 45, o: "o"), st(50, 0.19, hw: 3.2), tn(85, 42, o: "o"), tn(-85, 42), st(40), tn(50, 60, o: "b"), st(40, 0.18), tn(-120, 36, o: "o"),
        st(30), tn(110, 38), st(40, 0.19, hw: 3.1), tn(-60, 46, o: "o"), fo(120, -1, deg: -25), tn(80, 44, o: "o"), tn(-70, 46), st(40, 0.17),
        tn(45, 60, o: "b"), st(60, 0.15)
    ]),
    RunDef(name: "Red Canyon", theme: "canyon", seed: 12, rockEvery: 70, driftEvery: 130, factor: 1.2, relief: 24, pieces: [
        st(40, 0.16), tn(-70, 42, o: "o"), st(35, 0.18), tn(140, 34), st(40, 0.17, hw: 3.2), tn(-140, 34, o: "o"), st(40), fo(120, -1, deg: 35),
        tn(-60, 50, o: "b"), st(45, 0.20), tn(100, 38, o: "o"), st(30), tn(-100, 38), st(50, 0.18, hw: 3.1), tn(70, 45, o: "o"), fo(100, 1),
        tn(-50, 55, o: "o"), st(40, 0.19), tn(-90, 40, o: "o"), st(30), tn(150, 34), st(40, 0.18, hw: 3.1), tn(-120, 36, o: "o"), st(35),
        tn(80, 42, o: "b"), fo(110, 1, deg: -20), tn(60, 50, o: "o"), tn(-75, 44, o: "o"), st(60, 0.15)
    ]),
    RunDef(name: "Black Rock", theme: "lava", seed: 17, rockEvery: 60, driftEvery: 0, factor: 1.18, relief: 22, pieces: [
        st(60, 0.20), tn(50, 70, o: "o"), st(40, 0.20), tn(-90, 48, o: "o"), tn(90, 48, o: "o"), st(50, 0.22, hw: 3.1), fo(130, 1, deg: -40),
        tn(-110, 36), st(40, 0.18), tn(120, 36, o: "b"), st(60, 0.21), tn(-60, 55, o: "o"), st(40, hw: 3.0), tn(75, 44, o: "o"), fo(120, -1, deg: 30),
        tn(-80, 42, o: "b"), tn(60, 50, o: "o"), st(50, 0.21), tn(-130, 34, o: "o"), st(35, 0.19, hw: 3.0), tn(140, 34, o: "o"), st(40, 0.22),
        tn(-70, 46, o: "b"), tn(70, 46, o: "b"), fo(120, 1, deg: 20), tn(-90, 40, o: "o"), st(40, 0.20, hw: 3.0), tn(60, 52, o: "o"), st(70, 0.16)
    ]),
    RunDef(name: "Sea Cliff", theme: "coast", seed: 23, rockEvery: 55, driftEvery: 120, factor: 1.16, relief: 16, pieces: [
        st(50, 0.18), tn(-60, 50, o: "o"), st(40, 0.19, o: "r"), tn(110, 38, o: "o"), st(40, 0.18, hw: 3.1, o: "l"), tn(-130, 34, o: "o"),
        fo(120, 1, deg: 30), st(40, 0.20, o: "lr"), tn(90, 40, o: "b"), tn(-90, 40, o: "b"), st(50, 0.21, hw: 3.0), tn(70, 44, o: "o"),
        fo(130, -1, deg: -35), tn(-100, 36, o: "o"), st(40, 0.19, o: "r"), tn(120, 36, o: "b"), st(40, hw: 3.0), tn(-70, 46, o: "o"),
        tn(50, 60, o: "b"), st(45, 0.21, o: "l"), tn(-110, 36, o: "o"), st(30, hw: 3.0), tn(140, 33, o: "o"), st(40, 0.20, o: "lr"),
        tn(-80, 40, o: "b"), fo(120, 1, deg: 25), tn(95, 38, o: "o"), st(40, 0.19, hw: 3.0, o: "r"), tn(-120, 34, o: "b"), tn(60, 50, o: "o"),
        st(50, 0.20), tn(-45, 60, o: "b"), st(90, 0.14)
    ]),
    RunDef(name: "Neon Skyline", theme: "neon", seed: 31, rockEvery: 0, driftEvery: 0, factor: 1.16, relief: 6, pieces: [
        st(50, 0.16), tn(60, 60), st(60, 0.18), tn(-90, 50), st(70, 0.17), tn(40, 80), st(40), tn(-120, 40), st(50, 0.19), tn(100, 44),
        st(80, 0.18), fo(120, 1, deg: -30), tn(-70, 50), st(60, 0.20), tn(45, 70), st(40), tn(140, 36), st(50, 0.19), tn(-100, 42),
        st(70, 0.18), tn(-40, 80), st(40), tn(110, 40), tn(-110, 40), st(80, 0.18), tn(50, 70),
        tn(-80, 44), st(60, 0.19), tn(120, 38), st(50, 0.20), tn(-90, 50), st(70, 0.18), st(90, 0.14)
    ])
]

/// Which pieces of each run are built differently: 1 a glass tube (fast, closed in), 2 a skyway of open panels (no walls),
/// 3 a dark cave lit by crystals.
let SPECIAL: [String: [Int: Int]] = [
    "Summit Glacier": [3: 1, 4: 1, 5: 1, 13: 2, 16: 1, 17: 1, 21: 2],
    "Pine Line": [4: 1, 5: 1, 6: 1, 9: 3, 10: 3, 12: 2, 13: 2, 16: 1, 17: 1, 22: 2, 23: 2],
    "Timber Flume": [1: 1, 2: 1, 5: 2, 6: 1, 7: 1, 10: 3, 11: 3, 13: 2, 14: 2, 17: 1, 18: 1, 24: 2, 25: 2],
    "Red Canyon": [3: 1, 4: 1, 6: 2, 8: 3, 9: 3, 12: 1, 13: 1, 16: 2, 17: 2, 21: 1, 22: 1],
    "Black Rock": [1: 2, 2: 2, 4: 3, 5: 3, 7: 1, 8: 1, 10: 2, 12: 3, 13: 3, 18: 1, 19: 1, 20: 1, 21: 2, 26: 2],
    "Sea Cliff": [3: 1, 4: 1, 5: 1, 7: 2, 8: 1, 9: 1, 10: 2, 13: 3, 14: 3, 15: 1, 16: 1, 18: 2, 19: 2, 22: 1, 23: 2, 26: 3, 27: 3, 30: 2, 31: 2],
    "Neon Skyline": [1: 1, 2: 1, 3: 1, 4: 2, 5: 2, 7: 1, 8: 1, 9: 1, 10: 2, 12: 1, 13: 2, 14: 2, 15: 1, 16: 1, 17: 1, 18: 1, 19: 2, 20: 2, 22: 1, 23: 1, 24: 2, 25: 2, 27: 1, 28: 1, 30: 2, 31: 2]
]

/// Each run's wire ride: it lifts off 18 m into one piece and lands some metres into another.
let WIRES: [String: (Int, Int, Float)] = [
    "Summit Glacier": (8, 10, 20), "Pine Line": (11, 13, 20), "Timber Flume": (12, 14, 20), "Red Canyon": (17, 19, 15),
    "Black Rock": (15, 17, 35), "Sea Cliff": (28, 30, 25), "Neon Skyline": (24, 26, 20)
]

/// The early runs are eased: only the first pieces are ridden, the chute is wider, the rims are higher and the clock is kinder.
/// From Black Rock on, the runs are ridden whole.
let EASE: [String: (keep: Int, wide: Float, open: Float, time: Float)] = [
    "Summit Glacier": (11, 1.22, 0, 0.30), "Pine Line": (14, 1.14, 0.4, 0.18),
    "Timber Flume": (18, 1.08, 0.7, 0.10), "Red Canyon": (23, 1.03, 0.85, 0.04)
]

/// How much longer than the practised line a rider is given.
func runFactor(_ d: RunDef) -> Float { return d.factor + (EASE[d.name]?.time ?? 0) }

/// A wire rail the marble is carried along: up off the chute, through loops and a corkscrew, and back down.
final class Wire {
    let s0: Float
    let s1: Float
    var P: [V3] = []        // points along the rail
    var N: [V3] = []        // which way is "up" for the marble at each point
    var D: [Float] = []     // distance along
    var len: Float = 0

    init(_ s0: Float, _ s1: Float) { self.s0 = s0; self.s1 = s1 }

    func finish() {
        D = [0]
        if P.count > 1 { for i in 1..<P.count { D.append(D[i - 1] + simd_length(P[i] - P[i - 1])) } }
        len = D.last ?? 0
    }

    /// Position, direction of travel and up at a distance along the wire.
    func at(_ dIn: Float) -> (p: V3, t: V3, n: V3) {
        if P.count < 3 { return (V3(0, 0, 0), V3(0, 0, 1), V3(0, 1, 0)) }
        let d = clampf(dIn, 0, len - 0.01)
        var lo = 0, hi = P.count - 2
        while lo < hi {
            let mid = (lo + hi + 1) / 2
            if D[mid] <= d { lo = mid } else { hi = mid - 1 }
        }
        let i = lo
        let seg = max(0.0001, D[i + 1] - D[i])
        let f = (d - D[i]) / seg
        let p = P[i] + (P[i + 1] - P[i]) * f
        let t = simd_normalize(P[i + 1] - P[i])
        var n = N[i] + (N[i + 1] - N[i]) * f
        n = n - t * simd_dot(n, t)
        let l = simd_length(n)
        n = l > 0.001 ? n / l : V3(0, 1, 0)
        return (p, t, n)
    }
}

/// The chute at one point along its centre line.
struct Samp {
    var p = V3(0, 0, 0)
    var hd: Float = 0
    var k: Float = 0        // bend, right is positive
    var hw: Float = 4.2
    var wl: Float = 0       // 0 high ice wall on the left, 1 low open rim
    var wr: Float = 0
    var fk: Float = 0       // 0 one chute, 1 fully split in two
    var fs: Float = 0       // side of the fast lane
    var g: Float = 0
    var tilt: Float = 0
    var gl: Float = 0       // 1 inside a glass tube
    var pn: Float = 0       // 1 on open panels
    var cv: Float = 0       // 1 inside a cave
    var special: Float { return max(gl, pn) }
    var fwd: V3 { return V3(sin(hd), 0, cos(hd)) }
    var right: V3 { return V3(-cos(hd), 0, sin(hd)) }
}

struct Rock { let s: Float; let u: Float; let r: Float; let p: V3 }
struct Patch { let s0: Float; let s1: Float; let u0: Float; let u1: Float }

private func box(_ a: [Float], _ r: Int) -> [Float] {
    let n = a.count
    var pre = [Float](repeating: 0, count: n + 1)
    for i in 0..<n { pre[i + 1] = pre[i] + a[i] }
    var out = [Float](repeating: 0, count: n)
    for i in 0..<n {
        let lo = max(0, i - r), hi = min(n - 1, i + r)
        out[i] = (pre[hi + 1] - pre[lo]) / Float(hi - lo + 1)
    }
    return out
}

/// One run down the mountain: the centre line, the shape of the chute across it, and the land around it.
final class Track {
    let def: RunDef
    var S: [Samp] = []
    var L = 0
    let startS: Float = 14
    var finishS: Float = 0
    var gates: [Float] = []
    var rocks: [Rock] = []
    var patches: [Patch] = []
    var wire: Wire?
    var forkOpen: Float = 1     // 0 on the first run: even the fast lane of a fork is walled
    var boosts: [Float] = []    // turbo rings: where they stand along the run
    private var cx: [Float] = [], cz: [Float] = [], cy: [Float] = [], ch: [Float] = [], csp: [Float] = []

    init(_ def: RunDef) {
        self.def = def
        var k: [Float] = [], g: [Float] = [], hw: [Float] = [], oL: [Float] = [], oR: [Float] = [], fkA: [Float] = [], fsA: [Float] = []
        var glA: [Float] = [], pnA: [Float] = [], cvA: [Float] = []
        var pieces: [Piece] = [st(26, 0.10)]
        var starts: [Int] = []
        let marks = SPECIAL[def.name] ?? [:]
        let ez = EASE[def.name]
        var src = def.pieces
        if let e = ez, e.keep < src.count { src = Array(src.prefix(e.keep)); src.append(st(60, 0.14)) }
        if let e = ez, e.open == 0 { forkOpen = 0 }
        for (i, p0) in src.enumerated() {
            var p = p0
            if let e = ez {
                p.hw *= e.wide; p.oL *= e.open; p.oR *= e.open
            }
            if let kd = marks[i], p.fork == 0 {
                p.kind = kd
                if kd == 1 { p.hw = 3.6; p.oL = 0; p.oR = 0 } else if kd == 2 { p.hw = 3.4; p.oL = 1; p.oR = 1 } else { p.oL = 0; p.oR = 0 }
            }
            pieces.append(p)
        }
        pieces.append(Piece(len: 22, turn: 0, g: 0.06, hw: 4.2, oL: 0, oR: 0, fork: 0))
        pieces.append(Piece(len: 48, turn: 0, g: 0, hw: 4.2, oL: 0, oR: 0, fork: 0))
        for p in pieces {
            starts.append(k.count)
            let n = max(1, Int(p.len.rounded(.toNearestOrEven)))
            let kk = (p.turn * Float.pi / 180) / Float(n)
            for _ in 0..<n {
                k.append(kk); g.append(p.g); hw.append(p.hw); oL.append(p.oL); oR.append(p.oR)
                fkA.append(p.fork != 0 ? 1 : 0); fsA.append(p.fork)
                glA.append(p.kind == 1 ? 1 : 0); pnA.append(p.kind == 2 ? 1 : 0); cvA.append(p.kind == 3 ? 1 : 0)
            }
        }
        k = box(box(k, 7), 7); g = box(box(g, 9), 9); hw = box(hw, 6); oL = box(oL, 5); oR = box(oR, 5); fkA = box(box(fkA, 9), 5)
        glA = box(box(glA, 6), 4); pnA = box(box(pnA, 6), 4); cvA = box(box(cvA, 5), 3)
        let n = k.count
        // each point takes the side of the fork nearest to it
        var side = [Float](repeating: 0, count: n)
        var dist = [Int](repeating: Int.max, count: n)
        var last: Float = 0, lastI = -1
        for i in 0..<n {
            if fsA[i] != 0 { last = fsA[i]; lastI = i }
            if lastI >= 0 { side[i] = last; dist[i] = i - lastI }
        }
        last = 0; lastI = -1
        for i in stride(from: n - 1, through: 0, by: -1) {
            if fsA[i] != 0 { last = fsA[i]; lastI = i }
            if lastI >= 0 && lastI - i < dist[i] { side[i] = last; dist[i] = lastI - i }
        }
        var x: Float = 0, y: Float = 0, z: Float = 0, hd: Float = 0
        S.reserveCapacity(n + 1)
        for i in 0...n {
            let j = min(i, n - 1)
            var c = Samp()
            c.p = V3(x, y, z); c.hd = hd; c.k = k[j]; c.hw = hw[j]; c.wl = oL[j]; c.wr = oR[j]; c.fk = fkA[j]; c.fs = side[j]; c.g = g[j]
            c.gl = glA[j]; c.pn = pnA[j]; c.cv = cvA[j]
            c.tilt = -clampf(k[j] * 11, -0.30, 0.30) * (1 - c.gl)
            S.append(c)
            x += sin(hd); z += cos(hd); y -= g[j]; hd -= k[j]
        }
        L = n
        finishS = Float(n - 60)
        gates = [finishS * 0.34, finishS * 0.67]
        var s: Float = 0
        while s <= Float(L) {
            let c = samp(s)
            // under tubes and panels the land falls away into a gorge
            cx.append(c.p.x); cz.append(c.p.z); cy.append(c.p.y + 1.6 - 9.5 * c.special); ch.append(halfw(c)); csp.append(c.special)
            s += 6
        }
        place()
        if let wd = WIRES[def.name], wd.0 + 1 < starts.count, wd.1 + 1 < starts.count {
            let a = Float(starts[wd.0 + 1]) + 18, b = Float(starts[wd.1 + 1]) + wd.2
            if b - a > 90 && b < finishS - 20 { wire = buildWire(a, b, loops: def.seed % 2 == 0 ? 1 : 2) }
        }
        if let w = wire { funnel(w) }
        placeBoosts()
    }

    private func place() {
        let seed = def.seed
        var s: Float = 70
        var q = 0
        while def.rockEvery > 0 && s < finishS - 40 {
            let c = S[Int(s)]
            if c.fk < 0.05 && c.special < 0.05 && c.cv < 0.05 {
                let u = (rnf(q, seed) * 2 - 1) * (c.hw - 1.5)
                let r = 0.55 + rnf(q, seed + 7) * 0.4
                rocks.append(Rock(s: s, u: u, r: r, p: c.p + c.right * u))
            }
            s += def.rockEvery * (0.7 + 0.6 * rnf(q, seed + 3)); q += 1
        }
        s = 110; q = 0
        while def.driftEvery > 0 && s < finishS - 60 {
            let c = S[Int(s)]
            var clear = true
            for r in rocks where abs(r.s - s) <= 14 { clear = false }
            if c.fk < 0.05 && c.special < 0.05 && c.cv < 0.05 && clear {
                let w = 2.2 + rnf(q, seed + 11) * 1.4
                let u0 = (rnf(q, seed + 13) * 2 - 1) * (c.hw - w * 0.5 - 0.6)
                patches.append(Patch(s0: s, s1: s + 9 + rnf(q, seed + 17) * 8, u0: u0 - w / 2, u1: u0 + w / 2))
            }
            s += def.driftEvery * (0.7 + 0.6 * rnf(q, seed + 5)); q += 1
        }
    }

    /// The chute squeezes down to a narrow walled throat that feeds the marble onto the rail, and flares open again where the rail sets him down.
    private func funnel(_ w: Wire) {
        let throat: Float = 1.3
        func squeeze(_ i: Int, _ t: Float) {
            if i < 0 || i >= S.count || t <= 0 { return }
            S[i].hw = lerpf(S[i].hw, throat, t)
            S[i].wl *= 1 - t; S[i].wr *= 1 - t
            S[i].pn *= 1 - t
        }
        var i = Int(w.s0) - 52
        while i <= Int(w.s0) + 24 {
            let f = Float(i)
            squeeze(i, sstep(w.s0 - 52, w.s0 - 8, f) * (1 - sstep(w.s0 + 6, w.s0 + 24, f)))
            i += 1
        }
        i = Int(w.s1) - 20
        while i <= Int(w.s1) + 36 {
            let f = Float(i)
            squeeze(i, sstep(w.s1 - 20, w.s1 - 4, f) * (1 - sstep(w.s1 + 4, w.s1 + 36, f)))
            i += 1
        }
        rocks.removeAll { ($0.s > w.s0 - 58 && $0.s < w.s0 + 28) || ($0.s > w.s1 - 24 && $0.s < w.s1 + 40) }
        patches.removeAll { ($0.s1 > w.s0 - 58 && $0.s0 < w.s0 + 28) || ($0.s1 > w.s1 - 24 && $0.s0 < w.s1 + 40) }
    }

    /// Three turbo rings a run, each with a clear stretch of walled chute after it.
    private func placeBoosts() {
        var last: Float = -1000
        for frac: Float in [0.15, 0.4, 0.64] {
            var s = max(frac * finishS, last + 200)
            let end = min(s + 420, finishS - 150)
            while s < end {
                if boostClear(s) { boosts.append(s); last = s; break }
                s += 5
            }
        }
    }

    private func boostClear(_ s: Float) -> Bool {
        if let w = wire, s > w.s0 - 125 && s < w.s1 + 15 { return false }
        var j = Int(s) - 10
        let stop = min(L - 1, Int(s) + 135)
        while j <= stop {
            let c = S[max(0, j)]
            if c.fk > 0.05 { return false }
            if j < Int(s) + 40 && c.gl > 0.05 { return false }
            j += 2
        }
        return true
    }

    private func buildWire(_ a: Float, _ b: Float, loops: Int) -> Wire {
        let w = Wire(a, b)
        let S = b - a
        let up = V3(0, 1, 0)
        let top: Float = 13
        // the plain line: rising off the chute, swinging out over the land, and coming back down
        func base(_ q: Float) -> V3 {
            let c = samp(a + q)
            let env = sstep(0, 0.2 * S, q) * (1 - sstep(0.8 * S, S, q))
            let swing = 6 * sin(2 * Float.pi * q / S) * env
            return c.p + up * (0.05 + top * env) + c.right * swing
        }
        var loopAt: [(Float, Float)] = [(0.33 * S, 6)]
        if loops > 1 { loopAt.append((0.76 * S, 5)) }
        let ca = 0.47 * S, cb = 0.47 * S + 30
        let rho: Float = 1.7
        var q: Float = 0
        var li = 0
        while q <= S {
            if li < loopAt.count && q >= loopAt[li].0 {
                // a full vertical loop, stepping sideways so the rail clears itself
                let q0 = loopAt[li].0, r = loopAt[li].1
                let c = samp(a + q0)
                var ph: Float = 0
                while ph < 2 * Float.pi {
                    let side = -1.0 + 2.0 * ph / (2 * Float.pi)
                    w.P.append(base(q0 + r * sin(ph)) + up * (r * (1 - cos(ph))) + c.right * side)
                    w.N.append(up * cos(ph) - c.fwd * sin(ph))
                    ph += 0.5 / r
                }
                li += 1
                q = q0 + 0.25
                continue
            }
            let c = samp(a + q)
            var p = base(q)
            var n = up
            // ease sideways before and after each loop to meet its ends
            for lp in loopAt {
                if q < lp.0 { p += c.right * (-1.0 * sstep(lp.0 - 14, lp.0, q)) }
                else { p += c.right * (1.0 * (1 - sstep(lp.0, lp.0 + 14, q))) }
            }
            if q > ca && q < cb {
                // a corkscrew: once round a line just above the rail
                let ps = 2 * Float.pi * sstep(ca, cb, q)
                p += c.right * (rho * sin(ps)) + up * (rho * (1 - cos(ps)))
                n = up * cos(ps) - c.right * sin(ps)
            }
            w.P.append(p); w.N.append(n)
            q += 0.5
        }
        w.finish()
        return w
    }

    func samp(_ sIn: Float) -> Samp {
        let s = clampf(sIn, 0, Float(L) - 0.001)
        let i = Int(s), f = s - Float(i)
        let a = S[i], b = S[i + 1]
        var c = a
        c.p = a.p + (b.p - a.p) * f
        c.hd = lerpf(a.hd, b.hd, f); c.k = lerpf(a.k, b.k, f); c.hw = lerpf(a.hw, b.hw, f)
        c.wl = lerpf(a.wl, b.wl, f); c.wr = lerpf(a.wr, b.wr, f); c.fk = lerpf(a.fk, b.fk, f)
        c.g = lerpf(a.g, b.g, f); c.tilt = lerpf(a.tilt, b.tilt, f)
        c.gl = lerpf(a.gl, b.gl, f); c.pn = lerpf(a.pn, b.pn, f); c.cv = lerpf(a.cv, b.cv, f)
        return c
    }

    /// Half the width of the chute, rim to centre.
    func halfw(_ c: Samp) -> Float { return c.hw * (1 + 0.85 * c.fk) }

    /// How open the rim is on the side of u: 0 a high wall, 1 a low lip you can fly over.
    func openness(_ c: Samp, _ u: Float) -> Float {
        var op = u < 0 ? c.wl : c.wr
        if c.fk > 0.02 && ((u < 0) == (c.fs < 0)) { op = max(op, min(1, c.fk * 1.2) * forkOpen) }
        return op
    }

    /// Height of the chute surface above its centre line, u metres to the right.
    func prof(_ c: Samp, _ u: Float) -> Float {
        let H = halfw(c)
        let a = abs(u) / H
        let op = openness(c, u)
        let wallH = lerpf(2.6, 1.0, op)
        let p = lerpf(3.0, 2.0, op)
        var h: Float = a <= 1 ? wallH * pow(a, p) : wallH + (a - 1) * H * 0.12
        if c.fk > 0.02 {
            let iw = 0.8 + 1.5 * c.fk
            let u0 = c.fs * 0.9 * c.fk
            let e = (u - u0) / iw
            h += 1.9 * c.fk * exp(-e * e)
        }
        if c.gl > 0.01 {
            // a round tube: the floor curves up into the walls
            let uu = min(abs(u), H * 0.985)
            var t = H - sqrt(H * H - uu * uu)
            if abs(u) > H { t += (abs(u) - H) * 3 }
            h = lerpf(h, t, c.gl)
        }
        if c.pn > 0.01 {
            // flat panels with the faintest dish, and nothing past the edge
            var t = 0.25 * a * a
            if a > 1 { t = 0.25 - (a - 1) * H * 1.5 }
            h = lerpf(h, t, c.pn)
        }
        return h + c.tilt * u
    }

    func locate(_ x: Float, _ z: Float, _ hint: Int) -> (s: Float, u: Float, c: Samp) {
        var best = max(0, min(L - 1, hint))
        var bd = Float.greatestFiniteMagnitude
        let lo = max(0, hint - 6), hi = min(L - 1, hint + 14)
        if lo <= hi {
            for i in lo...hi {
                let dx = x - S[i].p.x, dz = z - S[i].p.z, dd = dx * dx + dz * dz
                if dd < bd { bd = dd; best = i }
            }
        }
        var i = best
        var c = S[i]
        var t = (x - c.p.x) * sin(c.hd) + (z - c.p.z) * cos(c.hd)
        if t < 0 && i > 0 {
            i -= 1; c = S[i]
            t = (x - c.p.x) * sin(c.hd) + (z - c.p.z) * cos(c.hd)
        }
        let s = Float(i) + clampf(t, 0, 1)
        let cc = samp(s)
        let r = cc.right
        let u = (x - cc.p.x) * r.x + (z - cc.p.z) * r.z
        return (s, u, cc)
    }

    /// Height of the ground the blob rolls on: the chute, and past its rim the bank that runs out into the land.
    func ground(_ x: Float, _ z: Float, _ hint: Int) -> (y: Float, s: Float, u: Float, c: Samp) {
        let q = locate(x, z, hint)
        let H = halfw(q.c), au = abs(q.u)
        var y = q.c.p.y + prof(q.c, q.u)
        if au > H {
            let b = sstep(0, 6, au - H)
            if b > 0.001 { y = lerpf(y, terrainY(x, z), b) }
        }
        return (y, q.s, q.u, q.c)
    }

    /// The lie of the land from the chute alone: its height, the distance to the chute, and the chute's half width there.
    func terrainBase(_ x: Float, _ z: Float) -> (y: Float, d: Float, h: Float, sp: Float) {
        var sw: Float = 0, sy: Float = 0, best = Float.greatestFiniteMagnitude, bh: Float = 4.2, bs: Float = 0
        for i in 0..<cx.count {
            let dx = x - cx[i], dz = z - cz[i], d2 = dx * dx + dz * dz
            let q = d2 + 20
            let w = 1 / (q * q)
            sw += w; sy += w * cy[i]
            if d2 < best { best = d2; bh = ch[i]; bs = csp[i] }
        }
        if sw <= 0 { return (0, 0, bh, bs) }
        return (sy / sw, sqrt(best), bh, bs)
    }

    /// Height of the land at a spot, with hills that grow away from the chute.
    func terrainY(_ x: Float, _ z: Float) -> Float {
        let b = terrainBase(x, z)
        return b.y + relief(x, z, b.d)
    }

    func relief(_ x: Float, _ z: Float, _ d: Float) -> Float {
        let big = (fbm(x * 0.011, z * 0.011, def.seed) - 0.42) * def.relief * 2 * sstep(10, 80, d)
        let fine = (fbm(x * 0.07, z * 0.07, def.seed + 9) - 0.5) * 1.8 * sstep(5, 18, d)
        return big + fine
    }
}
