import SceneKit
import UIKit
import simd

/// How one run looks: its palette, the hour of its light, and what grows there. Everything is drawn in flat
/// colours with two-tone shading, ink outlines and glowing lights.
struct Look {
    var sky: SkyArt
    var sunEl: Float            // sun height above the horizon, degrees
    var sunAz: Float            // degrees off the run's overall direction
    var sunCol: C4
    var hi: C4                  // light on faces turned to the sun
    var mid: C4                 // ordinary daylight
    var shade: C4               // faces turned away
    var ink: C4
    var fogEnd: CGFloat
    var chuteBed: C4
    var chuteLip: C4
    var fastLane: C4
    var groundA: C4
    var groundB: C4
    var steep: C4
    var rock: C4
    var snowCap: Bool
    var patch: C4
    var trees: [(String, Float)]
    var treeCount: Int
    var rockCount: Int
    var tufts: C4?
    var tuftCount: Int
    var stream: Bool
    var sea: Bool
    var lava: Bool
    var lanterns: Bool
    var shafts: Bool
    var motes: String           // "sparkle", "pollen", "dust", "embers"
    var spray: UIColor
    var ambience: Int
    var music: Int
}

/// The same country in a different light: a golden evening, or a pale misty morning.
func moodLook(_ base: Look, _ mood: Int) -> Look {
    var l = base
    if mood == 0 || l.sky.stars || l.lava { return l }
    if mood == 1 {
        l.sky.top = mix4(l.sky.top, c4(36, 70, 132), 0.55)
        l.sky.mid = mix4(l.sky.mid, c4(250, 170, 110), 0.5)
        l.sky.horizon = mix4(l.sky.horizon, c4(255, 206, 130), 0.7)
        l.sky.below = mix4(l.sky.below, c4(240, 200, 160), 0.4)
        l.sky.cloudLit = mix4(l.sky.cloudLit, c4(255, 214, 170), 0.6)
        l.sky.cloudShade = mix4(l.sky.cloudShade, c4(176, 124, 104), 0.5)
        l.sky.ranges = l.sky.ranges.map { mix4($0, c4(150, 110, 90), 0.3) }
        l.sky.seed += 5
        l.sunEl = max(12, l.sunEl * 0.5)
        l.sunCol = c4(255, 206, 150)
        l.hi = mix4(l.hi, C4(1.12, 0.96, 0.74, 1), 0.55)
        l.mid = mix4(l.mid, C4(1.0, 0.9, 0.8, 1), 0.4)
        l.shade = mix4(l.shade, C4(0.42, 0.44, 0.6, 1), 0.4)
    } else {
        l.sky.top = mix4(l.sky.top, c4(120, 180, 235), 0.4)
        l.sky.mid = mix4(l.sky.mid, c4(214, 232, 246), 0.5)
        l.sky.horizon = mix4(l.sky.horizon, c4(255, 240, 214), 0.6)
        l.sky.cloudLit = mix4(l.sky.cloudLit, c4(255, 255, 255), 0.6)
        l.sky.ranges = l.sky.ranges.map { mix4($0, c4(214, 228, 240), 0.25) }
        l.sky.seed += 9
        l.sunEl = l.sunEl * 0.8
        l.sunAz += 40
        l.hi = mix4(l.hi, C4(1.1, 1.06, 0.98, 1), 0.4)
        l.fogEnd = l.fogEnd * 0.85
    }
    return l
}

let LOOKS: [String: Look] = [
    // crisp blue morning on the ice
    "glacier": Look(sky: SkyArt(top: c4(58, 128, 214), mid: c4(132, 190, 238), horizon: c4(220, 236, 246), below: c4(214, 230, 244),
                                cloudLit: c4(255, 255, 255), cloudShade: c4(186, 210, 236), ranges: [c4(176, 204, 232), c4(132, 166, 210), c4(96, 132, 184)],
                                rangeHeight: 150, mesas: false, volcano: false, snowCaps: true, sea: nil, seed: 11),
                    sunEl: 32, sunAz: 70, sunCol: c4(255, 246, 226), hi: C4(1.1, 1.07, 1.0, 1), mid: C4(0.97, 0.98, 1.0, 1), shade: C4(0.56, 0.68, 0.9, 1),
                    ink: c4(28, 46, 84), fogEnd: 300,
                    chuteBed: c4(128, 204, 244), chuteLip: c4(232, 248, 255), fastLane: c4(90, 176, 255),
                    groundA: c4(250, 252, 255), groundB: c4(226, 236, 250), steep: c4(112, 126, 152), rock: c4(128, 140, 162), snowCap: true,
                    patch: c4(255, 255, 255), trees: [], treeCount: 0, rockCount: 300, tufts: nil, tuftCount: 0,
                    stream: false, sea: false, lava: false, lanterns: false, shafts: false, motes: "sparkle",
                    spray: UIColor(white: 1, alpha: 0.9), ambience: 4, music: 1),
    // low golden sun through snowy pines
    "pines": Look(sky: SkyArt(top: c4(70, 136, 206), mid: c4(170, 200, 226), horizon: c4(255, 222, 172), below: c4(236, 226, 214),
                              cloudLit: c4(255, 238, 206), cloudShade: c4(196, 196, 214), ranges: [c4(196, 200, 216), c4(140, 158, 190), c4(92, 116, 150)],
                              rangeHeight: 130, mesas: false, volcano: false, snowCaps: true, sea: nil, seed: 23),
                  sunEl: 16, sunAz: 50, sunCol: c4(255, 214, 150), hi: C4(1.16, 1.04, 0.86, 1), mid: C4(1.0, 0.97, 0.93, 1), shade: C4(0.52, 0.62, 0.86, 1),
                  ink: c4(26, 44, 70), fogEnd: 270,
                  chuteBed: c4(150, 210, 240), chuteLip: c4(240, 248, 255), fastLane: c4(100, 180, 255),
                  groundA: c4(252, 250, 248), groundB: c4(232, 236, 246), steep: c4(110, 118, 136), rock: c4(124, 130, 146), snowCap: true,
                  patch: c4(255, 255, 255), trees: [("pinesnow", 1)], treeCount: 560, rockCount: 90, tufts: nil, tuftCount: 0,
                  stream: false, sea: false, lava: false, lanterns: false, shafts: true, motes: "sparkle",
                  spray: UIColor(white: 1, alpha: 0.9), ambience: 4, music: 1),
    // warm afternoon in the woods, wooden flume
    "timber": Look(sky: SkyArt(top: c4(82, 152, 212), mid: c4(156, 204, 230), horizon: c4(236, 238, 206), below: c4(196, 214, 170),
                               cloudLit: c4(255, 255, 248), cloudShade: c4(200, 212, 222), ranges: [c4(170, 196, 190), c4(110, 150, 130), c4(70, 110, 90)],
                               rangeHeight: 110, mesas: false, volcano: false, snowCaps: false, sea: nil, seed: 37),
                   sunEl: 28, sunAz: 60, sunCol: c4(255, 236, 190), hi: C4(1.14, 1.06, 0.88, 1), mid: C4(1.0, 0.98, 0.92, 1), shade: C4(0.5, 0.6, 0.72, 1),
                   ink: c4(40, 36, 30), fogEnd: 250,
                   chuteBed: c4(196, 140, 88), chuteLip: c4(240, 196, 132), fastLane: c4(250, 214, 150),
                   groundA: c4(120, 176, 84), groundB: c4(160, 196, 92), steep: c4(126, 110, 92), rock: c4(140, 140, 128), snowCap: false,
                   patch: c4(130, 96, 66), trees: [("pine", 3), ("leafy", 2)], treeCount: 600, rockCount: 80, tufts: c4(110, 170, 70), tuftCount: 900,
                   stream: true, sea: false, lava: false, lanterns: false, shafts: true, motes: "pollen",
                   spray: UIColor(white: 1, alpha: 0.85), ambience: 1, music: 0),
    // golden hour in red rock country, lanterns lit
    "canyon": Look(sky: SkyArt(top: c4(52, 112, 184), mid: c4(150, 176, 206), horizon: c4(255, 188, 120), below: c4(232, 170, 120),
                               cloudLit: c4(255, 214, 160), cloudShade: c4(206, 150, 140), ranges: [c4(222, 160, 130), c4(186, 104, 80), c4(140, 70, 56)],
                               rangeHeight: 140, mesas: true, volcano: false, snowCaps: false, sea: nil, seed: 41),
                   sunEl: 11, sunAz: 35, sunCol: c4(255, 196, 120), hi: C4(1.2, 1.0, 0.78, 1), mid: C4(1.04, 0.95, 0.86, 1), shade: C4(0.46, 0.5, 0.8, 1),
                   ink: c4(60, 30, 24), fogEnd: 320,
                   chuteBed: c4(224, 136, 86), chuteLip: c4(252, 196, 140), fastLane: c4(255, 222, 170),
                   groundA: c4(240, 196, 146), groundB: c4(226, 166, 116), steep: c4(196, 96, 60), rock: c4(204, 112, 76), snowCap: false,
                   patch: c4(250, 226, 186), trees: [("cactus", 3), ("dead", 1)], treeCount: 200, rockCount: 260, tufts: c4(170, 170, 100), tuftCount: 600,
                   stream: false, sea: false, lava: false, lanterns: true, shafts: false, motes: "dust",
                   spray: rgb(232, 196, 150, 0.85), ambience: 2, music: 2),
    // dusk on black rock, lava glowing in the cracks
    "lava": Look(sky: SkyArt(top: c4(30, 44, 74), mid: c4(96, 84, 96), horizon: c4(240, 118, 60), below: c4(96, 60, 50),
                             cloudLit: c4(255, 140, 90), cloudShade: c4(70, 62, 76), ranges: [c4(110, 70, 66), c4(66, 46, 48), c4(40, 30, 34)],
                             rangeHeight: 120, mesas: false, volcano: true, snowCaps: false, sea: nil, seed: 53, stars: true),
                 sunEl: 5, sunAz: 30, sunCol: c4(255, 140, 70), hi: C4(1.1, 0.78, 0.6, 1), mid: C4(0.86, 0.74, 0.7, 1), shade: C4(0.36, 0.38, 0.52, 1),
                 ink: c4(14, 10, 12), fogEnd: 230,
                 chuteBed: c4(70, 70, 82), chuteLip: c4(118, 116, 128), fastLane: c4(150, 90, 70),
                 groundA: c4(92, 86, 88), groundB: c4(68, 64, 68), steep: c4(44, 40, 44), rock: c4(80, 74, 78), snowCap: false,
                 patch: c4(150, 140, 136), trees: [("dead", 1)], treeCount: 150, rockCount: 320, tufts: nil, tuftCount: 0,
                 stream: false, sea: false, lava: true, lanterns: true, shafts: false, motes: "embers",
                 spray: rgb(140, 128, 122, 0.8), ambience: 5, music: 2),
    // sunset over the sea
    "coast": Look(sky: SkyArt(top: c4(56, 126, 198), mid: c4(160, 190, 214), horizon: c4(255, 204, 140), below: c4(40, 122, 166),
                              cloudLit: c4(255, 210, 160), cloudShade: c4(200, 164, 170), ranges: [c4(150, 170, 186), c4(110, 140, 150)],
                              rangeHeight: 40, mesas: false, volcano: false, snowCaps: false, sea: c4(36, 118, 162), seed: 67),
                  sunEl: 9, sunAz: 30, sunCol: c4(255, 208, 140), hi: C4(1.18, 1.03, 0.84, 1), mid: C4(1.02, 0.98, 0.92, 1), shade: C4(0.46, 0.56, 0.8, 1),
                  ink: c4(30, 40, 48), fogEnd: 340,
                  chuteBed: c4(226, 212, 186), chuteLip: c4(255, 246, 226), fastLane: c4(180, 226, 255),
                  groundA: c4(118, 176, 88), groundB: c4(160, 194, 98), steep: c4(226, 200, 150), rock: c4(210, 198, 176), snowCap: false,
                  patch: c4(240, 220, 176), trees: [("palm", 3), ("leafy", 1)], treeCount: 300, rockCount: 110, tufts: c4(120, 178, 80), tuftCount: 900,
                  stream: true, sea: true, lava: false, lanterns: true, shafts: false, motes: "pollen",
                  spray: UIColor(white: 1, alpha: 0.85), ambience: 3, music: 0),
    // night over the city: glass and light
    "neon": Look(sky: SkyArt(top: c4(6, 10, 30), mid: c4(12, 26, 60), horizon: c4(24, 70, 96), below: c4(10, 16, 30),
                             cloudLit: c4(60, 90, 130), cloudShade: c4(22, 34, 62), ranges: [c4(20, 40, 70), c4(14, 26, 50), c4(8, 14, 30)],
                             rangeHeight: 110, mesas: true, volcano: false, snowCaps: false, sea: nil, seed: 79, stars: true),
                 sunEl: 34, sunAz: 40, sunCol: c4(200, 224, 255), hi: C4(0.8, 0.9, 1.05, 1), mid: C4(0.56, 0.66, 0.86, 1), shade: C4(0.3, 0.36, 0.56, 1),
                 ink: c4(4, 8, 20), fogEnd: 320,
                 chuteBed: c4(50, 84, 140), chuteLip: c4(110, 210, 240), fastLane: c4(70, 230, 255),
                 groundA: c4(40, 50, 78), groundB: c4(30, 40, 64), steep: c4(24, 30, 50), rock: c4(70, 84, 120), snowCap: false,
                 patch: c4(120, 140, 180), trees: [], treeCount: 0, rockCount: 30, tufts: nil, tuftCount: 0,
                 stream: false, sea: false, lava: false, lanterns: true, shafts: false, motes: "dust",
                 spray: rgb(190, 230, 255, 0.85), ambience: 4, music: 1)
]

@inline(__always) func V(_ p: V3) -> SCNVector3 { return SCNVector3(p.x, p.y, p.z) }

struct Rng {
    var s: UInt64
    init(_ seed: Int) { s = UInt64(truncatingIfNeeded: seed &* 2654435761 &+ 88172645463325252) | 1 }
    mutating func f() -> Float {
        s ^= s << 13; s ^= s >> 7; s ^= s << 17
        return Float(s & 0xFFFFFF) / Float(0x1000000)
    }
}

/// Triangles gathered for one material.
final class Mesh {
    var v: [SCNVector3] = []
    var n: [SCNVector3] = []
    var t: [CGPoint] = []
    var c: [C4] = []
    var idx: [Int32] = []

    @discardableResult
    func add(_ p: V3, _ nn: V3, _ uv: CGPoint, _ col: C4 = C4(1, 1, 1, 1)) -> Int32 {
        v.append(SCNVector3(p.x, p.y, p.z)); n.append(SCNVector3(nn.x, nn.y, nn.z)); t.append(uv); c.append(col)
        return Int32(v.count - 1)
    }

    /// Copies another mesh in. push moves every point out along its normal (for ink outlines); col overrides the colour.
    func append(_ o: Mesh, push: Float = 0, col: C4? = nil) {
        let base = Int32(v.count)
        for i in 0..<o.v.count {
            let p = o.v[i], nn = o.n[i]
            v.append(SCNVector3(p.x + nn.x * push, p.y + nn.y * push, p.z + nn.z * push))
            n.append(nn); t.append(o.t[i]); c.append(col ?? o.c[i])
        }
        for i in o.idx { idx.append(i + base) }
    }

    /// Recolours every point from its colour and normal.
    func recolor(_ f: (C4, V3) -> C4) {
        for i in 0..<c.count { c[i] = f(c[i], V3(n[i].x, n[i].y, n[i].z)) }
    }

    /// A flat shape seen from both sides. foot is the middle of its bottom edge, rt half its width, up its full height.
    func card(_ foot: V3, _ rt: V3, _ up: V3, _ nrm: V3, _ col: C4, top: C4? = nil) {
        let b = add(foot - rt, nrm, CGPoint(x: 0, y: 1), col)
        add(foot + rt, nrm, CGPoint(x: 1, y: 1), col)
        add(foot - rt + up, nrm, CGPoint(x: 0, y: 0), top ?? col)
        add(foot + rt + up, nrm, CGPoint(x: 1, y: 0), top ?? col)
        for q: Int32 in [0, 1, 2, 1, 3, 2, 0, 2, 1, 1, 2, 3] { idx.append(b + q) }
    }

    /// A flat patch lying on a slope with normal nrm. r is its half size along its two sides.
    func decal(_ mid: V3, _ nrm: V3, _ r: Float, _ r2: Float? = nil, col: C4 = C4(1, 1, 1, 1)) {
        let ref: V3 = abs(nrm.x) < 0.9 ? V3(1, 0, 0) : V3(0, 0, 1)
        let t1 = simd_normalize(simd_cross(ref, nrm))
        let t2 = simd_cross(nrm, t1)
        let rb = r2 ?? r
        let b = add(mid - t1 * r - t2 * rb, nrm, CGPoint(x: 0, y: 0), col)
        add(mid + t1 * r - t2 * rb, nrm, CGPoint(x: 1, y: 0), col)
        add(mid - t1 * r + t2 * rb, nrm, CGPoint(x: 0, y: 1), col)
        add(mid + t1 * r + t2 * rb, nrm, CGPoint(x: 1, y: 1), col)
        for q: Int32 in [0, 2, 1, 1, 2, 3] { idx.append(b + q) }
    }

    /// A tapering round limb from a to b.
    func tube(_ a: V3, _ b: V3, _ r0: Float, _ r1: Float, sides: Int, col: C4, top: C4? = nil) {
        let ax = b - a
        let len = simd_length(ax)
        if len < 1e-4 { return }
        let d = ax / len
        let ref: V3 = abs(d.y) < 0.9 ? V3(0, 1, 0) : V3(1, 0, 0)
        let e1 = simd_normalize(simd_cross(ref, d))
        let e2 = simd_cross(d, e1)
        let base = Int32(v.count)
        for k in 0...sides {
            let ang = Float(k) / Float(sides) * 2 * Float.pi
            let o = e1 * cos(ang) + e2 * sin(ang)
            let uu = CGFloat(Float(k) / Float(sides))
            add(a + o * r0, o, CGPoint(x: uu, y: 0), col)
            add(b + o * r1, o, CGPoint(x: uu, y: 1), top ?? col)
        }
        for k in 0..<sides {
            let a0 = base + Int32(k * 2), b0 = a0 + 1, a1 = a0 + 2, b1 = a0 + 3
            idx += [a0, a1, b0, a1, b1, b0]
        }
    }

    /// A cone standing on base, with a floor so it is solid from below.
    func cone(_ base: V3, _ r: Float, _ h: Float, sides: Int, col: C4, tip: C4? = nil, lean: V3 = V3(0, 0, 0)) {
        let apex = base + V3(0, h, 0) + lean
        let slope = r / h
        let b0 = Int32(v.count)
        for k in 0...sides {
            let a = Float(k) / Float(sides) * 2 * Float.pi
            let o = V3(cos(a), 0, sin(a))
            let nn = simd_normalize(V3(o.x, slope, o.z))
            add(base + o * r, nn, CGPoint(x: CGFloat(Float(k) / Float(sides)), y: 1), col)
            add(apex, nn, CGPoint(x: CGFloat(Float(k) / Float(sides)), y: 0), tip ?? col)
        }
        for k in 0..<sides {
            let a0 = b0 + Int32(k * 2)
            idx += [a0, a0 + 1, a0 + 2]
        }
        let ctr = add(base, V3(0, -1, 0), CGPoint(x: 0.5, y: 0.5), col)
        let r0 = Int32(v.count)
        for k in 0...sides {
            let a = Float(k) / Float(sides) * 2 * Float.pi
            add(base + V3(cos(a), 0, sin(a)) * r, V3(0, -1, 0), CGPoint(x: 0.5, y: 0.5), col)
        }
        for k in 0..<sides { idx += [ctr, r0 + Int32(k), r0 + Int32(k + 1)] }
    }

    /// A lumpy round shape. rad is its size along each axis; col picks a colour from the outward direction.
    func lump(_ mid: V3, _ rad: V3, seed: Int, bump: Float, rows: Int = 7, cols: Int = 10, col: (V3) -> C4) {
        let base = Int32(v.count)
        for i in 0...rows {
            let th = Float(i) / Float(rows) * Float.pi
            for j in 0...cols {
                let jj = j % cols
                let ph = Float(jj) / Float(cols) * 2 * Float.pi
                let dir = V3(sin(th) * cos(ph), cos(th), sin(th) * sin(ph))
                let key = (i == 0 || i == rows) ? i * 31 : i * 31 + jj
                let k = 1 + bump * (rnf(key, seed) - 0.5) * 2
                let p = mid + dir * rad * k
                let nn = simd_normalize(dir / rad)
                add(p, nn, CGPoint(x: CGFloat(Float(j) / Float(cols)), y: CGFloat(Float(i) / Float(rows))), col(nn))
            }
        }
        let w = Int32(cols + 1)
        for i in 0..<Int32(rows) {
            for j in 0..<Int32(cols) {
                let a = base + i * w + j, b = a + 1, d = a + w, e = d + 1
                idx += [a, b, d, b, e, d]
            }
        }
    }

    func node(_ m: SCNMaterial) -> SCNNode? {
        if idx.isEmpty { return nil }
        var srcs = [SCNGeometrySource(vertices: v), SCNGeometrySource(normals: n), SCNGeometrySource(textureCoordinates: t)]
        if c.count == v.count {
            let data = c.withUnsafeBufferPointer { Data(buffer: $0) }
            srcs.append(SCNGeometrySource(data: data, semantic: .color, vectorCount: c.count, usesFloatComponents: true, componentsPerVector: 4,
                                          bytesPerComponent: MemoryLayout<Float>.size, dataOffset: 0, dataStride: MemoryLayout<C4>.stride))
        }
        let g = SCNGeometry(sources: srcs, elements: [SCNGeometryElement(indices: idx, primitiveType: .triangles)])
        g.firstMaterial = m
        return SCNNode(geometry: g)
    }
}

/// Builds the drawn 3D scene for a run and moves the camera, the blob, the sun and the effects each frame.
final class World {
    let scene = SCNScene()
    let cam = SCNNode()
    let blob = Blob()
    let T: Track
    let look: Look
    let sunDir: V3
    private let sun = SCNNode()
    private let sunDisc = SCNNode()
    private let trailN = SCNNode()
    private let sprayL = SCNNode()
    private let sprayR = SCNNode()
    private var sprayR2 = SCNParticleSystem()
    private let glowN = SCNNode()
    private let moteN = SCNNode()
    private let speedN = SCNNode()
    private let shadowN = SCNNode()
    private var spray = SCNParticleSystem()
    private var chips = SCNParticleSystem()
    private var speedLines = SCNParticleSystem()
    private var streamMat: SCNMaterial?
    private var seaMat: SCNMaterial?
    private var glowMats: [(SCNMaterial, CGFloat)] = []
    private var chuteMat = SCNMaterial()
    private var tSec: Float = 0
    private var camPos = V3(0, 0, 0)
    private var camAim = V3(0, 0, 0)
    private var camSp: Float = 0
    private var camRoll: Float = 0
    private var camInit = false
    private let white = C4(1, 1, 1, 1)
    private let chunkLen: Float = 160
    // one solid mesh and one ink mesh for each stretch of the run
    private var solid: [Int: Mesh] = [:]
    private var ink: [Int: Mesh] = [:]
    private var extra: [String: Mesh] = [:]
    private var halos: [(V3, Float, C4)] = []
    private var glowTrail = SCNParticleSystem()
    private var shakeK: Float = 0
    private var flocks: [(SCNNode, Float, Float, Float)] = []   // node, angle, radius, height
    private var panelLit: [(Float, Float, SCNNode)] = []        // from, to, the glow that flashes when rolled over
    private var lastPanel = -1
    private var caveK: Float = 0
    private var burst: Float = 0
    private let shieldN = SCNNode()
    private var boostK: Float = 0       // how deep into a turbo the picture is
    private var boostFlash: Float = 0
    private var bloomBase: CGFloat = 0.9
    private var tubeSC = SIMD2<Float>(0, 1)   // smoothed sine and cosine of the angle round a tube, for the camera

    init(_ track: Track) {
        T = track
        look = moodLook(LOOKS[track.def.theme] ?? LOOKS["glacier"]!, track.def.mood)
        // the sun sits off to one side of the way down
        let a = track.S[0].p, b = track.S[track.L].p
        var fw = V3(b.x - a.x, 0, b.z - a.z)
        fw = simd_length(fw) > 1 ? simd_normalize(fw) : V3(0, 0, 1)
        let az = look.sunAz * Float.pi / 180, el = look.sunEl * Float.pi / 180
        let rt = V3(-fw.z, 0, fw.x)
        let flat = fw * cos(az) + rt * sin(az)
        sunDir = simd_normalize(flat * cos(el) + V3(0, sin(el), 0))
        buildSky()
        buildChute()
        buildLand()
        buildScenery()
        buildItems()
        buildWire()
        buildBoosts()
        flush()
        buildFX()
        blob.makeMarble()
        let bub = SCNSphere(radius: 0.68); bub.segmentCount = 28
        let bm = SCNMaterial(); bm.lightingModel = .constant; bm.diffuse.contents = UIColor.black
        bm.emission.contents = UIColor(red: 0.45, green: 0.9, blue: 1, alpha: 1); bm.blendMode = .add; bm.writesToDepthBuffer = false; bm.isDoubleSided = false
        bm.shaderModifiers = [.fragment: "float rim = 1.0 - abs(dot(normalize(_surface.view), normalize(_surface.normal)));\n_output.color.rgb *= pow(rim, 2.2) * 2.4 + 0.10;"]
        bub.firstMaterial = bm
        shieldN.geometry = bub
        shieldN.position = SCNVector3(0, 0.42, 0)
        shieldN.isHidden = true
        blob.root.addChildNode(shieldN)
        scene.rootNode.addChildNode(blob.root)
        scene.rootNode.addChildNode(cam)
    }

    // MARK: drawn shading

    /// Two-tone shading with a bright edge on faces turned to the sun.
    func toon(_ base: C4, _ nn: V3) -> C4 {
        let d = simd_dot(nn, sunDir)
        let flat = sunDir.y
        let s1 = sstep(-0.06, 0.04, d)
        let s2 = sstep(flat + 0.1, flat + 0.18, d)
        var k = look.shade
        k = mix4(k, look.mid, s1)
        k = mix4(k, look.hi, s2)
        var c = base * k
        c.w = 1
        return c
    }

    private func solidMat(_ tex: UIImage? = nil) -> SCNMaterial {
        let m = SCNMaterial()
        m.lightingModel = .constant
        m.diffuse.contents = tex ?? UIColor.white
        m.diffuse.wrapS = .repeat; m.diffuse.wrapT = .repeat; m.diffuse.mipFilter = .linear; m.diffuse.maxAnisotropy = 8
        return m
    }

    private func inkMat() -> SCNMaterial {
        let m = SCNMaterial()
        m.lightingModel = .constant
        m.diffuse.contents = ui(look.ink)
        m.cullMode = .front
        return m
    }

    private func glowMat(_ col: UIColor, _ k: CGFloat) -> SCNMaterial {
        let m = SCNMaterial()
        m.lightingModel = .constant
        m.diffuse.contents = UIColor.black
        m.emission.contents = col
        m.emission.intensity = k
        return m
    }

    private func addMat(_ tex: UIImage, _ tint: UIColor) -> SCNMaterial {
        let m = SCNMaterial()
        m.lightingModel = .constant
        m.diffuse.contents = tex
        m.multiply.contents = tint
        m.blendMode = .add
        m.writesToDepthBuffer = false
        m.isDoubleSided = true
        return m
    }

    private func chunk(_ s: Float) -> Int { return max(0, Int(s / chunkLen)) }

    /// Adds a drawn object: shaded, into the stretch's solid mesh, with an ink outline of width w.
    private func put(_ m: Mesh, _ s: Float, outline w: Float) {
        m.recolor { c, nn in self.toon(c, nn) }
        let k = chunk(s)
        let sm = solid[k] ?? Mesh(); solid[k] = sm
        sm.append(m)
        if w > 0 {
            let im = ink[k] ?? Mesh(); ink[k] = im
            im.append(m, push: w)
        }
    }

    private func extraMesh(_ name: String, _ s: Float) -> Mesh {
        let key = name + "#" + String(chunk(s))
        if let m = extra[key] { return m }
        let m = Mesh(); extra[key] = m
        return m
    }

    // MARK: sheets of ground

    /// A surface from a grid of points, cut into strips along its rows so far parts are not drawn.
    private func sheet(_ pos: [[V3]], rowsPer: Int, mat: SCNMaterial, uv: (Int, Int, V3) -> CGPoint, col: (Int, Int, V3, V3) -> C4, keep: ((Int, Int) -> Bool)? = nil) {
        let R = pos.count
        guard R >= 2, let C = pos.first?.count, C >= 2 else { return }
        var nrm = [[V3]](repeating: [V3](repeating: V3(0, 1, 0), count: C), count: R)
        for r in 0..<R {
            for c in 0..<C {
                let dr: V3 = pos[min(R - 1, r + 1)][c] - pos[max(0, r - 1)][c]
                let dc: V3 = pos[r][min(C - 1, c + 1)] - pos[r][max(0, c - 1)]
                var nn = simd_cross(dr, dc)
                let l = simd_length(nn)
                nn = l > 1e-7 ? nn / l : V3(0, 1, 0)
                if nn.y < 0 { nn = -nn }
                nrm[r][c] = nn
            }
        }
        var r0 = 0
        while r0 < R - 1 {
            let r1 = min(R - 1, r0 + rowsPer)
            let m = Mesh()
            for r in r0...r1 {
                for c in 0..<C {
                    let p = pos[r][c], nn = nrm[r][c]
                    m.add(p, nn, uv(r, c, p), col(r, c, p, nn))
                }
            }
            for r in r0..<r1 {
                for c in 0..<(C - 1) {
                    if let k = keep, !k(r, c) { continue }
                    let a = Int32((r - r0) * C + c), b = a + 1, d = a + Int32(C), e = d + 1
                    let pa = pos[r][c], pb = pos[r][c + 1], pd = pos[r + 1][c]
                    if simd_cross(pb - pa, pd - pa).y >= 0 { m.idx += [a, b, d, b, e, d] } else { m.idx += [a, d, b, b, d, e] }
                }
            }
            if let nd = m.node(mat) { nd.castsShadow = false; scene.rootNode.addChildNode(nd) }
            r0 = r1
        }
    }

    private func groundCol(_ x: Float, _ z: Float) -> C4 {
        let k = fbm(x * 0.03, z * 0.03, T.def.seed + 40)
        var c = mix4(look.groundA, look.groundB, sstep(0.38, 0.62, k))
        // finer mottling over the broad patches: darker scuffs and a few pale ones
        let k2 = fbm(x * 0.12, z * 0.12, T.def.seed + 71)
        c = mix4(c, C4(0, 0, 0, 1), 0.10 * sstep(0.56, 0.74, k2))
        c = mix4(c, C4(1, 1, 1, 1), 0.07 * (1 - sstep(0.24, 0.4, k2)))
        c.w = 1
        return c
    }

    // MARK: the chute
    private func buildChute() {
        let NC = 26
        var rows: [[V3]] = []
        var info: [Samp] = []
        var us: [[Float]] = []
        var s: Float = 0
        let end = Float(T.L)
        while s <= end {
            let c = T.samp(s)
            let H = T.halfw(c)
            var row: [V3] = [], ur: [Float] = []
            for j in 0...NC {
                let u = -H + 2 * H * Float(j) / Float(NC)
                row.append(c.p + c.right * u + V3(0, T.prof(c, u), 0))
                ur.append(u)
            }
            rows.append(row); info.append(c); us.append(ur)
            s += 2
        }
        chuteMat = solidMat(Tex.strokes(T.def.seed))
        if look.lava {
            chuteMat.emission.contents = Tex.cracks()
            chuteMat.emission.intensity = 1.6
            chuteMat.emission.wrapS = .repeat; chuteMat.emission.wrapT = .repeat; chuteMat.emission.mipFilter = .linear
            glowMats.append((chuteMat, 1.6))
        }
        let lk = look, tr = T
        sheet(rows, rowsPer: 40, mat: chuteMat, uv: { r, c, _ in
            return CGPoint(x: CGFloat(us[r][c] * 0.22), y: CGFloat(Float(r) * 2 * 0.045))
        }, col: { [unowned self] r, c, _, nn in
            let cs = info[r], u = us[r][c]
            let a = abs(u) / tr.halfw(cs)
            var col = mix4(lk.chuteBed, lk.chuteLip, sstep(0.55, 0.95, a))
            if cs.fk > 0.05 {
                if (u < 0) == (cs.fs < 0) { col = mix4(col, lk.fastLane, cs.fk * 0.7) }
                let e = (u - cs.fs * 0.9 * cs.fk) / (0.8 + 1.5 * cs.fk)
                col = mix4(col, lk.steep, cs.fk * exp(-e * e) * 0.9)
            }
            let lit = self.toon(col, nn)
            return mix4(lit, C4(lit.x * 0.14, lit.y * 0.18, lit.z * 0.28, 1), cs.cv)
        }, keep: { r, _ in
            return info[r].special < 0.5 || info[min(info.count - 1, r + 1)].special < 0.5
        })
        buildSpecial(rows, info, us)
        buildCaves(info)

        // ink lines along both rims
        let rim = Mesh()
        for sg: Float in [-1, 1] {
            let j = sg < 0 ? 0 : NC
            let base = Int32(rim.v.count)
            for (r, c) in info.enumerated() {
                let p = rows[r][j]
                let out = c.right * sg
                let a = p + out * 0.22 + V3(0, 0.05, 0)
                let b = p + V3(0, 0.05, 0)
                let d = p - out * 0.07 - V3(0, 0.14, 0)
                let v = CGFloat(Float(r) * 2)
                rim.add(a, V3(0, 1, 0), CGPoint(x: 0, y: v)); rim.add(b, V3(0, 1, 0), CGPoint(x: 0.5, y: v)); rim.add(d, V3(0, 1, 0), CGPoint(x: 1, y: v))
            }
            for r in 0..<(info.count - 1) {
                if info[r].special >= 0.5 && info[r + 1].special >= 0.5 { continue }
                for q in 0..<2 {
                    let a0 = base + Int32(r * 3 + q), a1 = a0 + 1, b0 = a0 + 3, b1 = a0 + 4
                    rim.idx += [a0, b0, a1, a1, b0, b1, a0, a1, b0, a1, b1, b0]
                }
            }
        }
        let rm = SCNMaterial(); rm.lightingModel = .constant; rm.diffuse.contents = ui(look.ink); rm.isDoubleSided = true
        if let nd = rim.node(rm) { scene.rootNode.addChildNode(nd) }

        // the banks either side, running out into the land
        let offs: [Float] = [0, 0.8, 2, 4, 6.5, 9.5, 9.6]
        let gm = solidMat(Tex.dabs(T.def.seed))
        for sg: Float in [-1, 1] {
            var bank: [[V3]] = []
            for c in info {
                let H = T.halfw(c)
                var row: [V3] = []
                for (k, off) in offs.enumerated() {
                    let u = sg * (H + off)
                    let q = c.p + c.right * u
                    var y = c.p.y + T.prof(c, u)
                    if k > 0 { y = lerpf(y, T.terrainY(q.x, q.z), sstep(0, 6, off)) }
                    if k == 5 { y -= 1.0 }
                    if k == 6 { y -= 6.0 }
                    row.append(V3(q.x, y, q.z))
                }
                bank.append(row)
            }
            sheet(bank, rowsPer: 40, mat: gm, uv: { _, _, p in
                return CGPoint(x: CGFloat(p.x * 0.09), y: CGFloat(p.z * 0.09))
            }, col: { [unowned self] _, _, p, nn in
                return self.toon(self.groundCol(p.x, p.z), nn)
            }, keep: { r, _ in
                return info[r].special < 0.5 || info[min(info.count - 1, r + 1)].special < 0.5
            })
        }

        // running water down the middle of a flume
        if look.stream {
            var water: [[V3]] = []
            let wu: [Float] = [-1.0, -0.5, 0, 0.5, 1.0]
            for c in info {
                var row: [V3] = []
                for u in wu {
                    let edge: Float = u < 0 ? -1.0 : 1.0
                    let level: Float = max(T.prof(c, u), T.prof(c, edge) * 0.6) + 0.03
                    row.append(c.p + c.right * u + V3(0, level, 0))
                }
                water.append(row)
            }
            let wm = SCNMaterial()
            wm.lightingModel = .constant
            wm.diffuse.contents = Tex.waves()
            wm.multiply.contents = rgb(96, 186, 214)
            wm.diffuse.wrapS = .repeat; wm.diffuse.wrapT = .repeat; wm.diffuse.mipFilter = .linear
            wm.transparency = 0.82
            wm.writesToDepthBuffer = false
            streamMat = wm
            sheet(water, rowsPer: 40, mat: wm, uv: { r, c, _ in
                return CGPoint(x: CGFloat(wu[c] * 0.3), y: CGFloat(Float(r) * 0.35))
            }, col: { _, _, _, _ in return C4(1, 1, 1, 1) }, keep: { r, _ in
                return info[r].fk < 0.08 && info[min(info.count - 1, r + 1)].fk < 0.08 && info[r].special < 0.08 && info[min(info.count - 1, r + 1)].special < 0.08
            })
        }

        // drifts and soft patches that slow you down
        let pm = solidMat(Tex.dabs(T.def.seed + 5))
        let ptint = look.patch
        for pt in T.patches {
            var grid: [[V3]] = []
            let n = max(2, Int(pt.s1 - pt.s0))
            for i in 0...n {
                let fs = Float(i) / Float(n)
                let c = T.samp(pt.s0 + (pt.s1 - pt.s0) * fs)
                var row: [V3] = []
                for j in 0...6 {
                    let fu = Float(j) / 6
                    let u = lerpf(pt.u0, pt.u1, fu)
                    let hump: Float = 0.03 + 0.2 * sin(fs * Float.pi) * sin(fu * Float.pi)
                    row.append(c.p + c.right * u + V3(0, T.prof(c, u) + hump, 0))
                }
                grid.append(row)
            }
            sheet(grid, rowsPer: 200, mat: pm, uv: { _, _, p in
                return CGPoint(x: CGFloat(p.x * 0.3), y: CGFloat(p.z * 0.3))
            }, col: { [unowned self] _, _, _, nn in return self.toon(ptint, nn) })
        }
    }

    // MARK: turbo rings

    /// Three glowing rings in a row across the chute: ride through for rocket speed.
    private func buildBoosts() {
        for b in T.boosts {
            for k in 0..<3 {
                let s = b + Float(k) * 5
                let c = T.samp(s)
                let R = T.halfw(c) + 0.5 - Float(k) * 0.35
                let ctr = c.p + V3(0, 1.3, 0)
                let gm = extraMesh("glowc", s)
                var prev = ctr + c.right * R
                for i in 1...28 {
                    let a = Float(i) / 28 * 2 * Float.pi
                    let q = ctr + (c.right * cos(a) + V3(0, 1, 0) * sin(a)) * R
                    gm.tube(prev, q, 0.11, 0.11, sides: 5, col: C4(1, 1, 1, 1))
                    prev = q
                }
            }
            halos.append((T.samp(b).p + V3(0, 1.5, 0), 5.5, C4(1, 0.6, 0.25, 1)))
        }
    }

    /// The blast as a turbo starts: shock rings flying back, a flash, a storm of sparks.
    func boom(at p: V3, dir: V3) {
        burst = 1.3
        boostFlash = 1
        shake(1)
        for k in 0..<3 {
            let tor = SCNTorus(ringRadius: 1.0, pipeRadius: 0.07)
            let m = SCNMaterial(); m.lightingModel = .constant; m.diffuse.contents = UIColor.black
            m.emission.contents = ui(k == 1 ? C4(1, 0.7, 0.3, 1) : C4(1, 1, 1, 1)); m.emission.intensity = 4
            m.blendMode = .add; m.writesToDepthBuffer = false
            tor.firstMaterial = m
            let n = SCNNode(geometry: tor)
            n.simdPosition = p + V3(0, 0.6, 0) + dir * Float(k * 2)
            n.simdOrientation = simd_quatf(from: V3(0, 1, 0), to: simd_normalize(dir))
            n.scale = SCNVector3(0.3, 0.3, 0.3)
            n.opacity = 0
            scene.rootNode.addChildNode(n)
            let d = 0.55 + Double(k) * 0.12
            n.runAction(SCNAction.sequence([SCNAction.wait(duration: Double(k) * 0.07), SCNAction.fadeIn(duration: 0.02),
                SCNAction.group([SCNAction.scale(to: CGFloat(7 + k * 3), duration: d), SCNAction.fadeOut(duration: d)]), SCNAction.removeFromParentNode()]))
        }
        let e = SCNNode(); e.simdPosition = p + V3(0, 0.6, 0)
        let ps = SCNParticleSystem()
        ps.particleImage = Tex.star()
        ps.birthRate = 1400; ps.emissionDuration = 0.12; ps.loops = false
        ps.particleLifeSpan = 0.9; ps.particleLifeSpanVariation = 0.4
        ps.particleSize = 0.3; ps.particleSizeVariation = 0.2
        ps.particleVelocity = 16; ps.particleVelocityVariation = 9
        ps.spreadingAngle = 180; ps.dampingFactor = 1.5
        ps.particleColor = UIColor(red: 1, green: 0.8, blue: 0.45, alpha: 1); ps.particleIntensity = 4
        ps.blendMode = .additive
        e.addParticleSystem(ps)
        scene.rootNode.addChildNode(e)
        e.runAction(SCNAction.sequence([SCNAction.wait(duration: 1.6), SCNAction.removeFromParentNode()]))
    }

    // MARK: the wire ride

    /// Two silver rails with ties and piers, and glowing hoops to fly through.
    private func buildWire() {
        guard let w = T.wire, w.P.count > 4 else { return }
        let silver = C4(0.82, 0.87, 0.95, 1)
        let pier = look.rock * 0.8
        let n = w.P.count
        func side(_ i: Int) -> V3 {
            let a = w.P[max(0, i - 1)], b = w.P[min(n - 1, i + 1)]
            let t = simd_normalize(b - a)
            let x = simd_cross(w.N[i], t)
            let l = simd_length(x)
            return l > 0.001 ? x / l : V3(1, 0, 0)
        }
        func sAt(_ i: Int) -> Float { return w.s0 + (w.s1 - w.s0) * w.D[i] / max(1, w.len) }
        var m = Mesh()
        var i = 0, segs = 0
        while i < n - 1 {
            let j = min(n - 1, i + 2)
            let si = side(i), sj = side(j)
            for sd: Float in [-1, 1] {
                m.tube(w.P[i] + si * (sd * 0.3) - w.N[i] * 0.03, w.P[j] + sj * (sd * 0.3) - w.N[j] * 0.03, 0.06, 0.06, sides: 5, col: silver)
            }
            if segs % 2 == 0 {
                m.tube(w.P[i] - si * 0.3 - w.N[i] * 0.07, w.P[i] + si * 0.3 - w.N[i] * 0.07, 0.04, 0.04, sides: 4, col: silver * 0.8)
            }
            if segs % 12 == 6 && w.N[i].y > 0.85 {
                // a pier wherever the rail runs level and well above the ground
                let ty = T.terrainY(w.P[i].x, w.P[i].z)
                if w.P[i].y - ty > 1.2 {
                    m.tube(V3(w.P[i].x, ty - 1, w.P[i].z), w.P[i] - V3(0, 0.12, 0), 0.24, 0.1, sides: 6, col: pier)
                }
            }
            if segs % 20 == 10 {
                // a glowing hoop round the rail
                let gm = extraMesh("glowc", sAt(i))
                let ctr = w.P[i] + w.N[i] * 0.45
                var prev = ctr + w.N[i] * 1.7
                for k in 1...18 {
                    let a = Float(k) / 18 * 2 * Float.pi
                    let q = ctr + (w.N[i] * cos(a) + si * sin(a)) * 1.7
                    gm.tube(prev, q, 0.06, 0.06, sides: 4, col: C4(1, 1, 1, 1))
                    prev = q
                }
            }
            segs += 1
            i = j
            if segs % 60 == 0 { put(m, sAt(i), outline: 0.025); m = Mesh() }
        }
        put(m, sAt(n - 1), outline: 0.025)
    }

    // MARK: caves

    private var crystalCol: C4 {
        if look.lava { return c4(255, 150, 70) }
        switch T.def.theme {
        case "canyon": return c4(255, 200, 110)
        case "timber": return c4(130, 255, 180)
        default: return c4(110, 226, 255)
        }
    }

    /// A rock tunnel over the chute, dark inside, lit only by clusters of glowing crystals.
    private func buildCaves(_ info: [Samp]) {
        var any = false
        for c in info where c.cv >= 0.5 { any = true }
        if !any { return }
        let n = info.count
        let NA = 10
        var inner: [[V3]] = [], outer: [[V3]] = []
        for (r, c) in info.enumerated() {
            let H = T.halfw(c)
            var ri: [V3] = [], ro: [V3] = []
            for j in 0...NA {
                let ph = Float.pi * Float(j) / Float(NA)
                let x: Float = -(H + 0.35) * cos(ph)
                let wob: Float = (fbm(Float(r) * 0.31, Float(j) * 0.9, T.def.seed + 60) - 0.5) * 1.6
                let rim: Float = T.prof(c, x < 0 ? -H : H) - 0.5
                let y: Float = rim + (5.4 + wob - rim) * pow(sin(ph), 0.7)
                let p = c.p + c.right * x + V3(0, y, 0)
                ri.append(p)
                let out = simd_normalize(V3(0, sin(ph), 0) - c.right * cos(ph))
                var q = p + out * 0.8
                if j == 0 || j == NA { q.y -= 2.5 }
                ro.append(q)
            }
            inner.append(ri); outer.append(ro)
        }
        let inCave: (Int, Int) -> Bool = { r, _ in info[r].cv >= 0.5 && info[min(n - 1, r + 1)].cv >= 0.5 }
        let im = solidMat(); im.isDoubleSided = true
        let seed = T.def.seed
        sheet(inner, rowsPer: 40, mat: im, uv: { _, _, _ in .zero }, col: { r, c, _, _ in
            let k: Float = 0.7 + 0.6 * vnoise(Float(r) * 0.5, Float(c) * 0.7, seed + 61)
            return C4(0.05 * k, 0.075 * k, 0.12 * k, 1)
        }, keep: inCave)
        let om = solidMat(Tex.dabs(seed)); om.isDoubleSided = true
        let rock = look.rock, cap = look.snowCap
        sheet(outer, rowsPer: 40, mat: om, uv: { r, c, _ in
            return CGPoint(x: CGFloat(Float(c) * 0.3), y: CGFloat(Float(r) * 0.3))
        }, col: { [unowned self] _, c, _, _ in
            let ph = Float.pi * Float(c) / Float(NA)
            let nn = simd_normalize(V3(-cos(ph) * 0.6, sin(ph), 0.1))
            let base: C4 = cap && sin(ph) > 0.6 ? C4(0.97, 0.98, 1, 1) : rock
            return self.toon(base, nn)
        }, keep: inCave)
        // crystals growing in from the walls, each with a glow and a pool of light on the floor
        var rg = Rng(seed * 13 + 7)
        let cc = crystalCol
        var r = 2
        while r < n {
            let c = info[r]
            if c.cv >= 0.85 {
                let s = Float(r) * 2
                let j = 1 + Int(rg.f() * Float(NA - 1) * 0.999)
                let base = inner[r][j]
                let heart = c.p + V3(0, 2.4, 0)
                let inward = simd_normalize(heart - base)
                let m = extraMesh("crystal", s)
                for _ in 0..<(3 + Int(rg.f() * 3)) {
                    let jit = V3(rg.f() - 0.5, rg.f() - 0.5, rg.f() - 0.5)
                    let dir = simd_normalize(inward + jit * 0.9)
                    let len: Float = 0.5 + rg.f() * 0.9
                    m.tube(base - dir * 0.2, base + dir * len, 0.11 + rg.f() * 0.07, 0.01, sides: 5, col: C4(1, 1, 1, 1))
                }
                halos.append((base + inward * 0.5, 4.2, cc))
                let H = T.halfw(c)
                let u: Float = clampf(-(H + 0.35) * cos(Float.pi * Float(j) / Float(NA)), -(H - 1), H - 1)
                extraMesh("cpool", s).decal(c.p + c.right * u + V3(0, T.prof(c, u) + 0.12, 0), V3(0, 1, 0), 3.2, 3.2)
            }
            r += 3
        }
    }

    // MARK: glass tubes and panel skyways

    private func buildSpecial(_ rows: [[V3]], _ info: [Samp], _ us: [[Float]]) {
        let n = info.count
        let white = C4(1, 1, 1, 1)
        let tint = ui(mix4(look.fastLane, white, 0.55))
        let isGlass: (Int) -> Bool = { r in info[r].gl >= 0.5 && info[min(n - 1, r + 1)].gl >= 0.5 }
        var anyGlass = false, anyPanel = false
        for c in info { if c.gl >= 0.5 { anyGlass = true }; if c.pn >= 0.5 { anyPanel = true } }
        let pier = look.rock * 0.8

        if anyGlass {
            // the floor and walls you ride on
            let gm = SCNMaterial()
            gm.lightingModel = .constant
            gm.diffuse.contents = Tex.glass(0.58)
            gm.multiply.contents = tint
            gm.diffuse.wrapS = .repeat; gm.diffuse.wrapT = .repeat; gm.diffuse.mipFilter = .linear
            gm.blendMode = .alpha
            gm.transparency = 0.97
            gm.isDoubleSided = true
            sheet(rows, rowsPer: 40, mat: gm, uv: { r, c, _ in
                return CGPoint(x: CGFloat(Float(c) * 0.12), y: CGFloat(Float(r) * 0.14))
            }, col: { _, _, _, _ in return white }, keep: { r, _ in return isGlass(r) })
            // the roof closing it in
            let rm = SCNMaterial()
            rm.lightingModel = .constant
            rm.diffuse.contents = Tex.glass()
            rm.multiply.contents = tint
            rm.diffuse.wrapS = .repeat; rm.diffuse.wrapT = .repeat; rm.diffuse.mipFilter = .linear
            rm.blendMode = .alpha
            rm.transparency = 0.6
            rm.writesToDepthBuffer = false
            rm.isDoubleSided = true
            let NR = 12
            var roof: [[V3]] = []
            for c in info {
                let R = T.halfw(c)
                var row: [V3] = []
                for j in 0...NR {
                    let th = Float.pi * (0.5 + Float(j) / Float(NR))
                    row.append(c.p + c.right * (R * sin(th)) + V3(0, R - R * cos(th), 0))
                }
                roof.append(row)
            }
            sheet(roof, rowsPer: 40, mat: rm, uv: { r, c, _ in
                return CGPoint(x: CGFloat(Float(c) * 0.25), y: CGFloat(Float(r) * 0.14))
            }, col: { _, _, _, _ in return white }, keep: { r, _ in
                return info[r].gl >= 0.9 && info[min(n - 1, r + 1)].gl >= 0.9
            })
            // hoops: dark frames, and glowing rings that streak past
            var r = 0
            var count = 0
            while r < n {
                let c = info[r]
                if c.gl >= 0.9 {
                    let s = Float(r) * 2
                    let R = T.halfw(c) + 0.06
                    let glow = count % 2 == 1
                    let m = glow ? extraMesh("glowc", s) : Mesh()
                    let segs = 22
                    var prev = c.p - V3(0, 0.06, 0)
                    for j in 1...segs {
                        let th = Float(j) / Float(segs) * 2 * Float.pi
                        let q = c.p + c.right * (R * sin(th)) + V3(0, R - 0.06 - R * cos(th), 0)
                        m.tube(prev, q, glow ? 0.07 : 0.13, glow ? 0.07 : 0.13, sides: 5, col: glow ? white : look.ink)
                        prev = q
                    }
                    if !glow {
                        // a pier under every dark frame holds the tube up
                        let ty = T.terrainY(c.p.x, c.p.z)
                        m.tube(V3(c.p.x, ty - 1, c.p.z), c.p - V3(0, 0.1, 0), 0.5, 0.3, sides: 7, col: pier)
                        put(m, s, outline: 0)
                    }
                    count += 1
                }
                r += 4
            }
        }

        if anyPanel {
            let litM = SCNMaterial()
            litM.lightingModel = .constant
            litM.diffuse.contents = ui(mix4(look.fastLane, white, 0.3) * 0.7)
            litM.blendMode = .add
            litM.writesToDepthBuffer = false
            litM.isDoubleSided = true
            let colA = mix4(look.chuteLip, white, 0.35), colB = mix4(look.fastLane, white, 0.25)
            var s: Float = 0
            var k = 0
            let L = Float(T.L)
            while s + 6 <= L {
                let mid = T.samp(s + 3)
                if mid.pn >= 0.5 && T.samp(s + 0.3).pn >= 0.4 && T.samp(s + 5.7).pn >= 0.4 {
                    let s0 = s + 0.3, s1 = s + 5.7
                    let NS = 4, NU = 6
                    let top = extraMesh("panel", s)
                    let lit = Mesh()
                    let base = top.v.count
                    var pts: [[V3]] = []
                    for i in 0...NS {
                        let c = T.samp(lerpf(s0, s1, Float(i) / Float(NS)))
                        let H = T.halfw(c) - 0.05
                        var row: [V3] = []
                        for j in 0...NU {
                            let u = -H + 2 * H * Float(j) / Float(NU)
                            row.append(c.p + c.right * u + V3(0, T.prof(c, u), 0))
                        }
                        pts.append(row)
                    }
                    let col = toon(k % 2 == 0 ? colA : colB, V3(0, 1, 0))
                    for i in 0...NS {
                        for j in 0...NU {
                            top.add(pts[i][j], V3(0, 1, 0), .zero, col)
                            lit.add(pts[i][j] + V3(0, 0.05, 0), V3(0, 1, 0), .zero, white)
                        }
                    }
                    let w = Int32(NU + 1)
                    for i in 0..<Int32(NS) {
                        for j in 0..<Int32(NU) {
                            let a = i * w + j, b = a + 1, d = a + w, e = d + 1
                            top.idx += [Int32(base) + a, Int32(base) + d, Int32(base) + b, Int32(base) + b, Int32(base) + d, Int32(base) + e]
                            lit.idx += [a, d, b, b, d, e]
                        }
                    }
                    // a dark skirt all round gives the panel its thickness
                    var edge: [V3] = []
                    for j in 0...NU { edge.append(pts[0][j]) }
                    for i in 1...NS { edge.append(pts[i][NU]) }
                    for j in stride(from: NU - 1, through: 0, by: -1) { edge.append(pts[NS][j]) }
                    for i in stride(from: NS - 1, through: 0, by: -1) { edge.append(pts[i][0]) }
                    let dark = look.ink
                    for i in 0..<(edge.count - 1) {
                        let a = edge[i], b = edge[i + 1]
                        let i0 = top.add(a, V3(0, 1, 0), .zero, dark)
                        top.add(b, V3(0, 1, 0), .zero, dark)
                        top.add(a - V3(0, 0.4, 0), V3(0, 1, 0), .zero, dark)
                        top.add(b - V3(0, 0.4, 0), V3(0, 1, 0), .zero, dark)
                        top.idx += [i0, i0 + 1, i0 + 2, i0 + 1, i0 + 3, i0 + 2]
                    }
                    // glowing strips down both long edges
                    let gmesh = extraMesh("glowc", s)
                    for j in [0, NU] {
                        let inward: Float = j == 0 ? 1 : -1
                        for i in 0..<NS {
                            let c = T.samp(lerpf(s0, s1, (Float(i) + 0.5) / Float(NS)))
                            let off = c.right * (inward * 0.22) + V3(0, 0.04, 0)
                            let a = pts[i][j] + V3(0, 0.04, 0), b = pts[i + 1][j] + V3(0, 0.04, 0)
                            let i0 = gmesh.add(a, V3(0, 1, 0), .zero, white)
                            gmesh.add(b, V3(0, 1, 0), .zero, white)
                            gmesh.add(pts[i][j] + off, V3(0, 1, 0), .zero, white)
                            gmesh.add(pts[i + 1][j] + off, V3(0, 1, 0), .zero, white)
                            gmesh.idx += [i0, i0 + 1, i0 + 2, i0 + 1, i0 + 3, i0 + 2, i0, i0 + 2, i0 + 1, i0 + 1, i0 + 2, i0 + 3]
                        }
                    }
                    if let nd = lit.node(litM) {
                        nd.isHidden = true
                        nd.renderingOrder = 4
                        scene.rootNode.addChildNode(nd)
                        panelLit.append((s, s + 6, nd))
                    }
                    // every other panel stands on a pier
                    if k % 2 == 0 {
                        let m = Mesh()
                        let ty = T.terrainY(mid.p.x, mid.p.z)
                        m.tube(V3(mid.p.x, ty - 1, mid.p.z), mid.p - V3(0, 0.4, 0), 0.45, 0.28, sides: 7, col: pier)
                        m.tube(mid.p - V3(0, 0.7, 0), mid.p - V3(0, 0.38, 0), 0.3, 1.3, sides: 7, col: pier)
                        put(m, s, outline: 0.05)
                    }
                    k += 1
                }
                s += 6
            }
        }
    }

    // MARK: the land around
    private func buildLand() {
        var minX = Float.greatestFiniteMagnitude, maxX = -Float.greatestFiniteMagnitude, minZ = Float.greatestFiniteMagnitude, maxZ = -Float.greatestFiniteMagnitude
        for c in T.S { minX = min(minX, c.p.x); maxX = max(maxX, c.p.x); minZ = min(minZ, c.p.z); maxZ = max(maxZ, c.p.z) }
        let reach: Float = 190, cell: Float = 5
        minX -= reach; maxX += reach; minZ -= reach; maxZ += reach
        let C = Int((maxX - minX) / cell) + 2, R = Int((maxZ - minZ) / cell) + 2
        var pos = [[V3]](repeating: [V3](repeating: V3(0, 0, 0), count: C), count: R)
        var gap = [[Float]](repeating: [Float](repeating: 0, count: C), count: R)
        var far = [[Float]](repeating: [Float](repeating: 0, count: C), count: R)
        for r in 0..<R {
            let z = minZ + Float(r) * cell
            for c in 0..<C {
                let x = minX + Float(c) * cell
                let b = T.terrainBase(x, z)
                var y = b.y
                if b.d < reach + 12 {
                    y += T.relief(x, z, b.d)
                    y -= 1.3 * (1 - sstep(b.h + 5.5, b.h + 7.5, b.d))
                }
                pos[r][c] = V3(x, y, z)
                gap[r][c] = b.sp > 0.5 ? 99 : b.d - b.h
                far[r][c] = b.d
            }
        }
        let gm = solidMat(Tex.dabs(T.def.seed))
        let steep = look.steep
        sheet(pos, rowsPer: 14, mat: gm, uv: { _, _, p in
            return CGPoint(x: CGFloat(p.x * 0.09), y: CGFloat(p.z * 0.09))
        }, col: { [unowned self] _, _, p, nn in
            let rocky = sstep(0.2, 0.3, 1 - nn.y)
            return self.toon(mix4(self.groundCol(p.x, p.z), steep, rocky), nn)
        }, keep: { r, c in
            let g = min(min(gap[r][c], gap[r][c + 1]), min(gap[r + 1][c], gap[r + 1][c + 1]))
            let f = min(min(far[r][c], far[r][c + 1]), min(far[r + 1][c], far[r + 1][c + 1]))
            return g > 2.5 && f < reach
        })
        if look.sea {
            let pl = SCNPlane(width: 6000, height: 6000)
            let m = SCNMaterial()
            m.lightingModel = .constant
            m.diffuse.contents = Tex.waves()
            m.multiply.contents = ui(look.sky.sea ?? c4(36, 118, 162))
            m.diffuse.wrapS = .repeat; m.diffuse.wrapT = .repeat; m.diffuse.mipFilter = .linear
            m.diffuse.contentsTransform = SCNMatrix4MakeScale(300, 300, 1)
            seaMat = m
            pl.firstMaterial = m
            let n = SCNNode(geometry: pl)
            n.eulerAngles = SCNVector3(-Float.pi / 2, 0, 0)
            let e = T.S[T.L].p
            n.position = SCNVector3(e.x, e.y - 0.4, e.z)
            scene.rootNode.addChildNode(n)
        }
        if look.lava {
            // glowing pools out in the black rock
            var rg = Rng(T.def.seed * 5 + 1)
            var made = 0, tries = 0
            while made < 40 && tries < 400 {
                tries += 1
                let s = rg.f() * Float(T.L)
                let c = T.samp(s)
                let sd: Float = rg.f() < 0.5 ? -1 : 1
                let q = c.p + c.right * (sd * (T.halfw(c) + 14 + rg.f() * 90))
                let tb = T.terrainBase(q.x, q.z)
                if tb.d < tb.h + 12 { continue }
                let y = tb.y + T.relief(q.x, q.z, tb.d)
                let r = 3 + rg.f() * 6
                extraMesh("lava", s).decal(V3(q.x, y + 0.15, q.z), V3(0, 1, 0), r, r * (0.6 + rg.f() * 0.4))
                made += 1
            }
        }
    }

    // MARK: drawn trees, rocks and plants
    private func slope(_ x: Float, _ z: Float, _ y: Float) -> V3 {
        let e: Float = 1.2
        let yx = T.terrainY(x + e, z), yz = T.terrainY(x, z + e)
        return simd_normalize(V3(-(yx - y) / e, 1, -(yz - y) / e))
    }

    private func pine(_ s: Float, _ b: V3, _ h: Float, _ rg: inout Rng, snowy: Bool) {
        let m = Mesh()
        let bark = c4(92, 64, 44)
        let g1 = snowy ? c4(36, 92, 82) : c4(40, 104, 66), g2 = snowy ? c4(58, 120, 104) : c4(70, 140, 80)
        m.tube(b - V3(0, 0.4, 0), b + V3(0, h * 0.3, 0), h * 0.035 + 0.05, h * 0.03, sides: 6, col: bark)
        m.cone(b - V3(0, 0.25, 0), h * 0.085 + 0.08, h * 0.13, sides: 6, col: bark)
        let tiers = 5
        let lean = V3(rg.f() - 0.5, 0, rg.f() - 0.5) * (h * 0.04)
        for t in 0..<tiers {
            let ft = Float(t) / Float(tiers)
            let y = h * (0.15 + 0.52 * ft)
            let r = h * (0.38 - 0.064 * Float(t)) * (0.92 + rg.f() * 0.16)
            let ch = h * (0.40 - 0.03 * Float(t))
            let tip = snowy ? c4(240, 246, 255) : g2
            let body = t % 2 == 0 ? g1 : mix4(g1, g2, 0.4)
            // a dark skirt under each tier of boughs, so the tiers read as layers
            m.cone(b + V3(0, y - h * 0.035, 0) + lean * ft, r * 1.03, ch * 0.3, sides: 9, col: mix4(g1, C4(0, 0, 0, 1), 0.38))
            m.cone(b + V3(0, y, 0) + lean * ft, r, ch, sides: 9, col: body, tip: tip, lean: lean * 0.5)
        }
        put(m, s, outline: 0.07 + h * 0.006)
    }

    private func leafy(_ s: Float, _ b: V3, _ h: Float, _ rg: inout Rng) {
        let m = Mesh()
        m.tube(b - V3(0, 0.4, 0), b + V3(0, h * 0.55, 0), h * 0.04 + 0.06, h * 0.02, sides: 6, col: c4(100, 70, 48))
        let leaf = c4(78, 150, 70)
        for k in 0..<4 {
            let a = rg.f() * 6.283, rr = k == 0 ? 0 : h * (0.14 + rg.f() * 0.12)
            let mid = b + V3(cos(a) * rr, h * (0.62 + rg.f() * 0.2) + (k == 0 ? h * 0.08 : 0), sin(a) * rr)
            let sz = h * (k == 0 ? 0.3 : 0.2 + rg.f() * 0.06)
            m.lump(mid, V3(sz, sz * 0.85, sz), seed: k * 7 + Int(rg.f() * 100), bump: 0.1, rows: 6, cols: 9) { _ in leaf }
            // a paler clump on the sunny side, a darker one underneath
            if k < 3 {
                m.lump(mid + sunDir * (sz * 0.55), V3(sz * 0.55, sz * 0.45, sz * 0.55), seed: k * 5 + 2, bump: 0.12, rows: 5, cols: 7) { _ in c4(128, 190, 84) }
                m.lump(mid - V3(0, sz * 0.5, 0), V3(sz * 0.7, sz * 0.4, sz * 0.7), seed: k * 3 + 9, bump: 0.1, rows: 5, cols: 7) { _ in c4(52, 112, 58) }
            }
        }
        // two boughs reaching out under the crown
        for _ in 0..<2 {
            let a = rg.f() * 6.283
            m.tube(b + V3(0, h * 0.38, 0), b + V3(cos(a) * h * 0.2, h * 0.6, sin(a) * h * 0.2), h * 0.018, h * 0.01, sides: 5, col: c4(100, 70, 48))
        }
        put(m, s, outline: 0.07 + h * 0.006)
    }

    private func palm(_ s: Float, _ b: V3, _ h: Float, _ rg: inout Rng) {
        let m = Mesh()
        let lean = rg.f() * 6.283, la = 0.12 + rg.f() * 0.2
        var p = b - V3(0, 0.4, 0)
        let segs = 5
        for i in 0..<segs {
            let f = Float(i + 1) / Float(segs)
            let q = b + V3(cos(lean) * la * h * f * f, h * f, sin(lean) * la * h * f * f)
            let shadeK: Float = i % 2 == 0 ? 1 : 0.86
            let col = C4(0.62 * shadeK, 0.48 * shadeK, 0.34 * shadeK, 1)
            m.tube(p, q, 0.2 - 0.07 * (f - 0.2), 0.2 - 0.07 * f, sides: 6, col: col)
            p = q
        }
        put(m, s, outline: 0.06)
        // fronds: drooping flat leaves, drawn without outlines
        let fr = Mesh()
        let nfr = 8
        let g1 = c4(52, 132, 70), g2 = c4(110, 176, 80)
        for q in 0..<nfr {
            let a = Float(q) * 6.2832 / Float(nfr) + lean
            let out = V3(cos(a), 0, sin(a)), side = V3(-sin(a), 0, cos(a))
            let len = h * 0.45
            var prev = p
            let rise: Float = q % 2 == 0 ? 0.35 : 0.1
            for k in 1...4 {
                let f = Float(k) / 4
                let nxt = p + out * (len * f) + V3(0, len * (rise * f - 0.55 * f * f), 0)
                let w0 = len * 0.16 * (1 - (f - 0.25) * 0.8), w1 = len * 0.16 * (1 - f * 0.8)
                let nn = simd_normalize(V3(0, 1, 0) + out * 0.2)
                let col = mix4(g2, g1, f)
                let i0 = fr.add(prev - side * w0, nn, .zero, col)
                fr.add(prev + side * w0, nn, .zero, col)
                fr.add(nxt - side * w1, nn, .zero, col)
                fr.add(nxt + side * w1, nn, .zero, col)
                fr.idx += [i0, i0 + 1, i0 + 2, i0 + 1, i0 + 3, i0 + 2, i0, i0 + 2, i0 + 1, i0 + 1, i0 + 2, i0 + 3]
                prev = nxt
            }
        }
        put(fr, s, outline: 0)
    }

    private func cactus(_ s: Float, _ b: V3, _ h: Float, _ rg: inout Rng) {
        let m = Mesh()
        let g = c4(80, 150, 92)
        let r: Float = 0.2 + h * 0.03
        m.tube(b - V3(0, 0.3, 0), b + V3(0, h * 0.9, 0), r, r * 0.95, sides: 8, col: g)
        m.lump(b + V3(0, h * 0.9, 0), V3(r * 0.95, r * 0.7, r * 0.95), seed: 3, bump: 0, rows: 4, cols: 8) { _ in g }
        let arms = Int(rg.f() * 2.99)
        for k in 0..<arms {
            let a = rg.f() * 6.283
            let out = V3(cos(a), 0, sin(a))
            let y0 = h * (0.35 + 0.2 * Float(k)), reach = r + 0.5
            let elbow = b + V3(0, y0, 0) + out * reach
            m.tube(b + V3(0, y0 - 0.1, 0), elbow, r * 0.72, r * 0.72, sides: 7, col: g)
            let top = elbow + V3(0, h * (0.25 + 0.15 * rg.f()), 0)
            m.tube(elbow - V3(0, r * 0.6, 0), top, r * 0.72, r * 0.7, sides: 7, col: g)
            m.lump(top, V3(r * 0.7, r * 0.5, r * 0.7), seed: 5, bump: 0, rows: 4, cols: 7) { _ in g }
        }
        put(m, s, outline: 0.05)
    }

    private func dead(_ s: Float, _ b: V3, _ h: Float, _ rg: inout Rng) {
        let m = Mesh()
        let wood = look.lava ? c4(46, 40, 40) : c4(150, 126, 104)
        let top = b + V3((rg.f() - 0.5) * 0.4, h * 0.6, (rg.f() - 0.5) * 0.4)
        m.tube(b - V3(0, 0.4, 0), top, h * 0.04 + 0.05, h * 0.02, sides: 5, col: wood)
        for _ in 0..<4 {
            let a = rg.f() * 6.283
            let from = b + V3(0, h * (0.3 + rg.f() * 0.3), 0)
            let to = from + V3(cos(a) * h * 0.3, h * (0.2 + rg.f() * 0.2), sin(a) * h * 0.3)
            m.tube(from, to, h * 0.018, h * 0.006, sides: 4, col: wood)
        }
        put(m, s, outline: 0.04)
    }

    private func boulder(_ s: Float, _ mid: V3, _ rad: V3, _ seed: Int) {
        let m = Mesh()
        let tint = look.rock, cap = look.snowCap
        let ph = Float(seed % 17)
        func stone(_ nn: V3) -> C4 {
            // bands of strata, a pale weathered top and a dark foot
            var c = tint
            let band = sin(nn.y * 8 + nn.x * 2.5 + ph)
            if band > 0.45 { c = tint * 1.1 } else if band < -0.55 { c = tint * 0.84 }
            if nn.y < -0.05 { c = c * 0.78 }
            if cap && nn.y > 0.55 { c = C4(0.97, 0.98, 1.0, 1) }
            return C4(min(1, c.x), min(1, c.y), min(1, c.z), 1)
        }
        m.lump(mid, rad, seed: seed, bump: 0.18) { nn in stone(nn) }
        if rad.x > 0.8 {
            // smaller stones tumbled against it
            for k in 0..<3 {
                let a = ph + Float(k) * 2.2
                let rr = rad.x * (0.22 + 0.1 * Float(k % 2))
                let q = mid + V3(cos(a) * rad.x * 1.05, -rad.y * 0.35, sin(a) * rad.z * 1.05)
                m.lump(q, V3(rr, rr * 0.75, rr), seed: seed + k * 3 + 1, bump: 0.2, rows: 5, cols: 7) { nn in stone(nn) }
            }
        }
        put(m, s, outline: 0.04 + rad.x * 0.05)
    }

    private func tuft(_ s: Float, _ b: V3, _ sz: Float, _ col: C4, _ rg: inout Rng) {
        let m = extraMesh("blades", s)
        for _ in 0..<5 {
            let a = rg.f() * 6.283
            let dir = V3(cos(a), 0, sin(a))
            let side = V3(-sin(a), 0, cos(a))
            let tip = b + dir * (sz * 0.35) + V3(0, sz * (0.7 + rg.f() * 0.5), 0)
            let lo = toon(col * 0.75, V3(0, 1, 0)), hi = toon(mix4(col, C4(1, 1, 0.8, 1), 0.3), sunDir)
            let i0 = m.add(b - side * (sz * 0.07), V3(0, 1, 0), .zero, lo)
            m.add(b + side * (sz * 0.07), V3(0, 1, 0), .zero, lo)
            m.add(tip, V3(0, 1, 0), .zero, hi)
            m.idx += [i0, i0 + 1, i0 + 2, i0, i0 + 2, i0 + 1]
        }
    }

    private func buildScenery() {
        var rg = Rng(T.def.seed * 77 + 5)
        let L = Float(T.L)
        var wsum: Float = 0
        for t in look.trees { wsum += t.1 }
        // trees
        var made = 0, tries = 0
        while made < look.treeCount && tries < look.treeCount * 4 {
            tries += 1
            let s = rg.f() * L
            let c = T.samp(s)
            let sd: Float = rg.f() < 0.5 ? -1 : 1
            let dist = 3.5 + pow(rg.f(), 1.8) * 150
            let q = c.p + c.right * (sd * (T.halfw(c) + dist))
            let tb = T.terrainBase(q.x, q.z)
            if tb.d < tb.h + 3.2 { continue }
            let y = tb.y + T.relief(q.x, q.z, tb.d)
            let b = V3(q.x, y, q.z)
            var pick = rg.f() * wsum
            var kind = look.trees.first?.0 ?? ""
            for t in look.trees { if pick < t.1 { kind = t.0; break }; pick -= t.1 }
            let big = 0.75 + rg.f() * 0.7
            var h: Float = 6
            switch kind {
            case "pine": h = 9 * big; pine(s, b, h, &rg, snowy: false)
            case "pinesnow": h = 8.5 * big; pine(s, b, h, &rg, snowy: true)
            case "leafy": h = 6.5 * big; leafy(s, b, h, &rg)
            case "palm": h = 7 * big; palm(s, b, h, &rg)
            case "cactus": h = 3.6 * big; cactus(s, b, h, &rg)
            case "dead": h = 4.5 * big; dead(s, b, h, &rg)
            default: break
            }
            let nn = slope(q.x, q.z, y)
            let rr: Float = kind == "cactus" || kind == "dead" ? h * 0.2 : h * 0.3
            extraMesh("shade", s).decal(b + nn * 0.08 - V3(sunDir.x, 0, sunDir.z) * (rr * 0.6), nn, rr, rr * 0.8)
            made += 1
        }
        // boulders and outcrops
        made = 0; tries = 0
        while made < look.rockCount && tries < look.rockCount * 4 {
            tries += 1
            let s = rg.f() * L
            let c = T.samp(s)
            let sd: Float = rg.f() < 0.5 ? -1 : 1
            let dist = 2.2 + pow(rg.f(), 1.5) * 140
            let q = c.p + c.right * (sd * (T.halfw(c) + dist))
            let tb = T.terrainBase(q.x, q.z)
            let r = 0.5 + pow(rg.f(), 2.2) * (1.2 + dist * 0.06)
            if tb.d < tb.h + 1.5 + r { continue }
            let y = tb.y + T.relief(q.x, q.z, tb.d)
            let rad = V3(r * (0.9 + rg.f() * 0.5), r * (0.6 + rg.f() * 0.6), r * (0.9 + rg.f() * 0.5))
            boulder(s, V3(q.x, y + rad.y * 0.2, q.z), rad, made * 13 + 3)
            made += 1
        }
        // grass close to the chute
        made = 0; tries = 0
        if let tc = look.tufts {
            while made < look.tuftCount && tries < look.tuftCount * 3 {
                tries += 1
                let s = rg.f() * L
                let c = T.samp(s)
                let sd: Float = rg.f() < 0.5 ? -1 : 1
                let dist = 1.2 + pow(rg.f(), 1.6) * 26
                let q = c.p + c.right * (sd * (T.halfw(c) + dist))
                let tb = T.terrainBase(q.x, q.z)
                if tb.d < tb.h + 1.0 { continue }
                let y = T.ground(q.x, q.z, Int(s)).y
                // now and then a clump of wild flowers among the grass
                var bladeCol = tc
                let fr = rg.f()
                if fr < 0.08 { bladeCol = c4(255, 214, 90) } else if fr < 0.15 { bladeCol = c4(250, 130, 150) } else if fr < 0.2 { bladeCol = c4(245, 245, 255) }
                tuft(s, V3(q.x, y - 0.05, q.z), 0.6 + rg.f() * 0.5, bladeCol, &rg)
                made += 1
            }
        }
        // little heaps of stones along the banks
        if !look.sky.stars {
            var ps: Float = T.startS + 6
            while ps < T.finishS {
                let c = T.samp(ps)
                if c.special < 0.05 && c.cv < 0.05 {
                    let sd: Float = rg.f() < 0.5 ? -1 : 1
                    let q = c.p + c.right * (sd * (T.halfw(c) + 0.7 + rg.f() * 2.2))
                    let y = T.ground(q.x, q.z, Int(ps)).y
                    let m = Mesh()
                    let n = 2 + Int(rg.f() * 3)
                    let tint = look.rock
                    for j in 0..<n {
                        let r = 0.12 + rg.f() * 0.2
                        let o = V3((rg.f() - 0.5) * 0.9, r * 0.35, (rg.f() - 0.5) * 0.9)
                        let shadeK = 0.85 + rg.f() * 0.3
                        m.lump(V3(q.x, y, q.z) + o, V3(r, r * 0.7, r), seed: j * 5 + Int(ps), bump: 0.2, rows: 4, cols: 6) { _ in
                            C4(min(1, tint.x * shadeK), min(1, tint.y * shadeK), min(1, tint.z * shadeK), 1)
                        }
                    }
                    put(m, ps, outline: 0.022)
                }
                ps += 7 + rg.f() * 7
            }
        }
        // boulders lying in the chute, and stones on the islands of the forks
        for (k, rk) in T.rocks.enumerated() {
            let y = T.ground(rk.p.x, rk.p.z, Int(rk.s)).y
            boulder(rk.s, V3(rk.p.x, y + rk.r * 0.3, rk.p.z), V3(rk.r * 1.1, rk.r * 0.95, rk.r * 1.1), k * 29 + 900)
        }
        var s: Float = 0
        var q = 0
        while s < L {
            let c = T.samp(s)
            if c.fk > 0.9 {
                let u0 = c.fs * 0.9 * c.fk + (rnf(q, 5) - 0.5) * 0.8
                let r = 0.35 + rnf(q, 6) * 0.45
                let p = c.p + c.right * u0 + V3(0, T.prof(c, u0) + r * 0.2, 0)
                boulder(s, p, V3(r, r * 0.8, r), q * 17 + 400)
            }
            s += 3.5 + rnf(q, 7) * 3; q += 1
        }
        buildFeatures(&rg)
        // shafts of sunlight slanting down between the trees
        if look.shafts {
            var k: Float = 40
            while k < L - 40 {
                let c = T.samp(k)
                let sd: Float = rg.f() < 0.5 ? -1 : 1
                let q = c.p + c.right * (sd * (T.halfw(c) + 3 + rg.f() * 22))
                let y = T.terrainY(q.x, q.z)
                let b = V3(q.x, y - 1, q.z)
                let len: Float = 46
                let top = b + sunDir * len
                let ax = simd_normalize(top - b)
                let p1 = simd_normalize(simd_cross(ax, V3(0, 1, 0)))
                let p2 = simd_normalize(simd_cross(ax, p1))
                let w = 1.6 + rg.f() * 2.2
                let m = extraMesh("shaft", k)
                m.card(b, p1 * w, top - b, V3(0, 1, 0), white)
                m.card(b, p2 * w, top - b, V3(0, 1, 0), white)
                k += 26 + rg.f() * 30
            }
        }
    }

    // MARK: landmarks of each run

    /// A spot out to one side of the chute, clear of it, or nil.
    private func spot(_ rg: inout Rng, near: Float, far: Float, clear: Float) -> (s: Float, p: V3)? {
        let s = rg.f() * Float(T.L)
        let c = T.samp(s)
        let sd: Float = rg.f() < 0.5 ? -1 : 1
        let q = c.p + c.right * (sd * (T.halfw(c) + near + pow(rg.f(), 1.4) * (far - near)))
        let tb = T.terrainBase(q.x, q.z)
        if tb.d < tb.h + clear { return nil }
        return (s, V3(q.x, tb.y + T.relief(q.x, q.z, tb.d), q.z))
    }

    private func buildFeatures(_ rg: inout Rng) {
        switch T.def.theme {
        case "glacier":
            // ice spires catching the light
            var made = 0, tries = 0
            while made < 170 && tries < 800 {
                tries += 1
                guard let sp = spot(&rg, near: 6, far: 130, clear: 5) else { continue }
                let m = Mesh()
                for k in 0..<(2 + Int(rg.f() * 3)) {
                    let off = V3(rg.f() - 0.5, 0, rg.f() - 0.5) * 3
                    let h = 3 + rg.f() * 8 * (k == 0 ? 1 : 0.6)
                    let lean = V3(rg.f() - 0.5, 0, rg.f() - 0.5) * (h * 0.15)
                    m.cone(sp.p + off - V3(0, 0.5, 0), 0.7 + h * 0.13, h, sides: 5, col: c4(150, 214, 248), tip: c4(240, 250, 255), lean: lean)
                }
                put(m, sp.s, outline: 0.06)
                made += 1
            }
        case "lava":
            // basalt columns
            var made = 0, tries = 0
            while made < 110 && tries < 800 {
                tries += 1
                guard let sp = spot(&rg, near: 5, far: 120, clear: 5) else { continue }
                let m = Mesh()
                let col = c4(64, 60, 68)
                for _ in 0..<(3 + Int(rg.f() * 5)) {
                    let off = V3(rg.f() - 0.5, 0, rg.f() - 0.5) * 3.4
                    let r: Float = 0.45 + rg.f() * 0.25
                    let h = 1.5 + rg.f() * 5.5
                    let b = sp.p + off - V3(0, 0.6, 0)
                    m.tube(b, b + V3(0, h, 0), r, r, sides: 6, col: col)
                    m.cone(b + V3(0, h, 0), r, 0.06, sides: 6, col: c4(96, 90, 98))
                }
                put(m, sp.s, outline: 0.05)
                made += 1
            }
        case "canyon":
            // hoodoos: banded rock stacks with a hard cap
            var made = 0, tries = 0
            while made < 90 && tries < 800 {
                tries += 1
                guard let sp = spot(&rg, near: 6, far: 120, clear: 5) else { continue }
                let m = Mesh()
                var y: Float = -0.5
                let n = 3 + Int(rg.f() * 3)
                let w0: Float = 0.9 + rg.f() * 0.8
                for k in 0..<n {
                    let r = w0 * (1 - Float(k) * 0.12)
                    let h = 1.2 + rg.f() * 0.8
                    let band = k % 2 == 0 ? c4(214, 112, 72) : c4(240, 168, 116)
                    m.lump(sp.p + V3(0, y + h * 0.5, 0), V3(r, h * 0.62, r), seed: made * 9 + k, bump: 0.12, rows: 5, cols: 8) { _ in band }
                    y += h * 0.9
                }
                m.lump(sp.p + V3(0, y + 0.3, 0), V3(w0 * 1.1, 0.4, w0 * 1.1), seed: made, bump: 0.15, rows: 4, cols: 8) { _ in c4(120, 78, 60) }
                put(m, sp.s, outline: 0.06)
                made += 1
            }
        case "neon":
            // a city below: dark towers with lit windows
            var made = 0, tries = 0
            let wall = c4(26, 34, 60)
            while made < 150 && tries < 1200 {
                tries += 1
                guard let sp = spot(&rg, near: 9, far: 150, clear: 8) else { continue }
                let yaw = rg.f() * 3.14
                let ax = V3(cos(yaw), 0, sin(yaw)), az = V3(-sin(yaw), 0, cos(yaw))
                let hw: Float = 1.6 + rg.f() * 2.2, hd: Float = 1.6 + rg.f() * 2.2
                let h: Float = 6 + pow(rg.f(), 2) * 26
                let b = sp.p - V3(0, 1, 0)
                let m = Mesh()
                let warm = rg.f() < 0.5
                let win = extraMesh(warm ? "glow" : "glowc", sp.s)
                let faces: [(V3, V3, Float, Float)] = [(az, ax, hd, hw), (-az, -ax, hd, hw), (ax, -az, hw, hd), (-ax, az, hw, hd)]
                for (nrm, side, dist, half) in faces {
                    let mid = b + nrm * dist
                    let i0 = m.add(mid - side * half, nrm, .zero, wall)
                    m.add(mid + side * half, nrm, .zero, wall)
                    m.add(mid - side * half + V3(0, h, 0), nrm, .zero, wall)
                    m.add(mid + side * half + V3(0, h, 0), nrm, .zero, wall)
                    m.idx += [i0, i0 + 1, i0 + 2, i0 + 1, i0 + 3, i0 + 2, i0, i0 + 2, i0 + 1, i0 + 1, i0 + 2, i0 + 3]
                    let cols = max(1, Int(half * 2 / 1.2)), rowsN = max(1, Int((h - 2) / 1.7))
                    for ci in 0..<cols {
                        for ri in 0..<rowsN {
                            if rg.f() >= 0.4 { continue }
                            let cu: Float = (Float(ci) + 0.5) / Float(cols) * 2 * half - half
                            let wy: Float = 2 + Float(ri) * 1.7
                            let wc = mid + side * cu + V3(0, wy, 0) + nrm * 0.04
                            let j0 = win.add(wc - side * 0.32, nrm, .zero)
                            win.add(wc + side * 0.32, nrm, .zero)
                            win.add(wc - side * 0.32 + V3(0, 0.75, 0), nrm, .zero)
                            win.add(wc + side * 0.32 + V3(0, 0.75, 0), nrm, .zero)
                            win.idx += [j0, j0 + 1, j0 + 2, j0 + 1, j0 + 3, j0 + 2, j0, j0 + 2, j0 + 1, j0 + 1, j0 + 2, j0 + 3]
                        }
                    }
                }
                let top = V3(0, h, 0)
                let t0 = m.add(b + top - ax * hw - az * hd, V3(0, 1, 0), .zero, wall)
                m.add(b + top + ax * hw - az * hd, V3(0, 1, 0), .zero, wall)
                m.add(b + top - ax * hw + az * hd, V3(0, 1, 0), .zero, wall)
                m.add(b + top + ax * hw + az * hd, V3(0, 1, 0), .zero, wall)
                m.idx += [t0, t0 + 1, t0 + 2, t0 + 1, t0 + 3, t0 + 2, t0, t0 + 2, t0 + 1, t0 + 1, t0 + 2, t0 + 3]
                put(m, sp.s, outline: 0)
                made += 1
            }
        case "coast":
            // a lighthouse near the bottom, its beam sweeping round
            let s = T.finishS - 70
            let c = T.samp(s)
            let p0 = c.p + c.right * (T.halfw(c) + 22)
            let y = T.terrainY(p0.x, p0.z)
            let b = V3(p0.x, y - 0.5, p0.z)
            let m = Mesh()
            let H: Float = 16
            for k in 0..<6 {
                let f0 = Float(k) / 6, f1 = Float(k + 1) / 6
                let col = k % 2 == 0 ? c4(245, 245, 240) : c4(214, 60, 56)
                m.tube(b + V3(0, H * f0, 0), b + V3(0, H * f1, 0), 1.7 - 0.6 * f0, 1.7 - 0.6 * f1, sides: 10, col: col)
            }
            m.tube(b + V3(0, H, 0), b + V3(0, H + 0.3, 0), 1.6, 1.6, sides: 10, col: c4(40, 44, 50))
            m.cone(b + V3(0, H + 2.4, 0), 1.3, 1.6, sides: 10, col: c4(200, 56, 52))
            put(m, s, outline: 0.09)
            let lamp = b + V3(0, H + 1.3, 0)
            extraMesh("glow", s).lump(lamp, V3(0.9, 1.0, 0.9), seed: 2, bump: 0, rows: 6, cols: 10) { _ in C4(1, 1, 1, 1) }
            halos.append((lamp, 9, C4(1, 0.8, 0.5, 1)))
            let bm = Mesh()
            let len: Float = 90
            bm.card(V3(0, 0, 0), V3(0, 0.9, 0), V3(len, 0, 0), V3(0, 1, 0), C4(1, 1, 1, 1))
            bm.card(V3(0, 0, 0), V3(0, 0, 0.9), V3(len, 0, 0), V3(0, 1, 0), C4(1, 1, 1, 1))
            bm.card(V3(0, 0, 0), V3(0, 0.9, 0), V3(-len, 0, 0), V3(0, 1, 0), C4(1, 1, 1, 1))
            bm.card(V3(0, 0, 0), V3(0, 0, 0.9), V3(-len, 0, 0), V3(0, 1, 0), C4(1, 1, 1, 1))
            let mat = addMat(Tex.beam(), ui(C4(0.55, 0.48, 0.34, 1)))
            if let nd = bm.node(mat) {
                nd.simdPosition = lamp
                nd.renderingOrder = 8
                nd.runAction(SCNAction.repeatForever(SCNAction.rotateBy(x: 0, y: CGFloat.pi * 2, z: 0, duration: 7)))
                scene.rootNode.addChildNode(nd)
            }
        default:
            break
        }
    }

    // MARK: gates and lanterns
    private func lantern(_ s: Float, _ base: V3, _ height: Float) {
        let m = Mesh()
        let wood = look.lava ? c4(40, 34, 34) : c4(80, 56, 40)
        let top = base + V3(0, height, 0)
        m.tube(base - V3(0, 0.5, 0), top, 0.09, 0.07, sides: 6, col: wood)
        m.tube(top, top + V3(0, 0.08, 0), 0.2, 0.2, sides: 6, col: wood)
        m.cone(top + V3(0, 0.5, 0), 0.24, 0.24, sides: 6, col: wood)
        put(m, s, outline: 0.035)
        extraMesh("glow", s).lump(top + V3(0, 0.3, 0), V3(0.16, 0.2, 0.16), seed: 1, bump: 0, rows: 5, cols: 7) { _ in C4(1, 1, 1, 1) }
        halos.append((top + V3(0, 0.3, 0), 2.6, C4(1, 0.7, 0.35, 1)))
    }

    private func gateAt(_ s: Float, _ cloth: UIImage) {
        let c = T.samp(s)
        let H = T.halfw(c)
        let base = min(T.prof(c, -H), T.prof(c, H)) - 0.6
        let top = max(T.prof(c, -H), T.prof(c, H)) + 3.4
        let span = H + 0.7
        let m = Mesh()
        let wood = c4(120, 84, 56)
        let L = c.p + c.right * (-span), R = c.p + c.right * span
        m.tube(L + V3(0, base, 0), L + V3(0, top, 0), 0.22, 0.2, sides: 7, col: wood)
        m.tube(R + V3(0, base, 0), R + V3(0, top, 0), 0.22, 0.2, sides: 7, col: wood)
        m.tube(L + V3(0, top - 0.1, 0) - c.right * 0.4, R + V3(0, top - 0.1, 0) + c.right * 0.4, 0.15, 0.15, sides: 6, col: wood)
        put(m, s, outline: 0.05)
        for p in [L, R] {
            extraMesh("glow", s).lump(p + V3(0, top + 0.35, 0), V3(0.2, 0.24, 0.2), seed: 1, bump: 0, rows: 5, cols: 7) { _ in C4(1, 1, 1, 1) }
            halos.append((p + V3(0, top + 0.35, 0), 3.2, C4(1, 0.72, 0.38, 1)))
        }
        let cm = SCNMaterial()
        cm.lightingModel = .constant
        cm.diffuse.contents = cloth
        cm.isDoubleSided = true
        let ban = SCNPlane(width: CGFloat(span * 2 - 0.3), height: 1.1)
        ban.firstMaterial = cm
        let cn = SCNNode(geometry: ban)
        cn.position = V(c.p + V3(0, top - 0.85, 0))
        cn.eulerAngles = SCNVector3(0, c.hd, 0)
        scene.rootNode.addChildNode(cn)
    }

    /// A board on two posts above the outer wall of a bend, with glowing arrows showing which way it turns.
    private func bendBoard(_ s: Float, _ c: Samp) {
        let side: Float = c.k > 0 ? -1 : 1
        let H = T.halfw(c)
        let q = c.p + c.right * (side * (H + 1.5))
        let y = T.ground(q.x, q.z, Int(s)).y
        let up = V3(0, 1, 0)
        let mid = V3(q.x, y + 1.55, q.z)
        let f = c.fwd
        let inward = c.right * (-side)
        let m = Mesh()
        let post = look.lava || look.sky.stars ? c4(46, 46, 60) : c4(92, 66, 46)
        for e: Float in [-1, 1] {
            m.tube(V3(q.x, y - 0.6, q.z) + f * (e * 1.05), mid + f * (e * 1.05) - up * 0.4, 0.07, 0.06, sides: 5, col: post)
        }
        let boardCol = c4(28, 36, 64)
        m.card(mid - up * 0.5 + inward * 0.02, f * 1.3, up * 1.0, inward, boardCol)
        put(m, s, outline: 0.04)
        let gm = extraMesh("glowc", s)
        for k in -1...1 {
            let x = Float(k) * 0.78
            let tipP = mid + f * (x + 0.26) + inward * 0.09
            gm.tube(mid + f * (x - 0.2) + up * 0.3 + inward * 0.09, tipP, 0.07, 0.07, sides: 4, col: C4(1, 1, 1, 1))
            gm.tube(mid + f * (x - 0.2) - up * 0.3 + inward * 0.09, tipP, 0.07, 0.07, sides: 4, col: C4(1, 1, 1, 1))
        }
    }

    /// A tall pole with a pennant streaming down the hill.
    private func pennant(_ s: Float, _ c: Samp, _ side: Float, _ n: Int) {
        let H = T.halfw(c)
        let q = c.p + c.right * (side * (H + 1.3))
        let y = T.ground(q.x, q.z, Int(s)).y
        let top = V3(q.x, y + 3.4, q.z)
        let m = Mesh()
        m.tube(V3(q.x, y - 0.5, q.z), top, 0.06, 0.04, sides: 5, col: c4(230, 232, 240))
        m.lump(top + V3(0, 0.08, 0), V3(0.1, 0.1, 0.1), seed: 3, bump: 0, rows: 4, cols: 6) { _ in c4(255, 214, 74) }
        let cols: [C4] = [look.fastLane, c4(250, 250, 255), c4(255, 120, 80)]
        let col = cols[n % 3]
        let nn = c.right * side
        let sag = V3(0, -0.12, 0)
        let i0 = m.add(top - V3(0, 0.05, 0), nn, .zero, col)
        m.add(top - V3(0, 0.75, 0), nn, .zero, mix4(col, C4(0, 0, 0, 1), 0.15))
        m.add(top - V3(0, 0.4, 0) + c.fwd * 1.25 + sag, nn, .zero, col)
        m.idx += [i0, i0 + 1, i0 + 2, i0, i0 + 2, i0 + 1]
        put(m, s, outline: 0.03)
    }

    private func buildItems() {
        gateAt(T.startS + 3, Tex.banner(false, rgb(46, 150, 90)))
        for g in T.gates { gateAt(g, Tex.banner(false, rgb(232, 120, 40))) }
        gateAt(T.finishS, Tex.banner(true, .white))
        // glowing arrows painted down the fast side of every fork
        var prev: Float = 0
        var sc: Float = 0
        while sc < T.finishS {
            let fk = T.samp(sc).fk
            if fk > 0.35 && prev <= 0.35 {
                var a = sc - 6
                while a < sc + 56 {
                    let c = T.samp(a)
                    let H = T.halfw(c)
                    let side: Float = c.fs == 0 ? 1 : c.fs
                    let uc = (side * 0.9 * c.fk + side * (H - 0.7)) * 0.5
                    let p = c.p + c.right * uc + V3(0, T.prof(c, uc) + 0.06, 0)
                    let m = extraMesh("arrow", a)
                    let f = c.fwd, r = c.right
                    let i0 = m.add(p - f * 0.9 - r * 0.9, V3(0, 1, 0), CGPoint(x: 0, y: 1))
                    m.add(p - f * 0.9 + r * 0.9, V3(0, 1, 0), CGPoint(x: 1, y: 1))
                    m.add(p + f * 0.9 - r * 0.9, V3(0, 1, 0), CGPoint(x: 0, y: 0))
                    m.add(p + f * 0.9 + r * 0.9, V3(0, 1, 0), CGPoint(x: 1, y: 0))
                    m.idx += [i0, i0 + 1, i0 + 2, i0 + 1, i0 + 3, i0 + 2, i0, i0 + 2, i0 + 1, i0 + 1, i0 + 2, i0 + 3]
                    a += 7
                }
            }
            prev = fk
            sc += 1
        }
        // arrow boards on the outside of the sharp bends, and pennants along the straights
        var bs: Float = T.startS + 24
        var bn = 0
        while bs < T.finishS - 16 {
            let c = T.samp(bs)
            var step: Float = 20
            if c.special < 0.05 && c.cv < 0.05 && c.fk < 0.05 {
                if abs(c.k) > 0.013 { bendBoard(bs, c); step = 15 }
                else if abs(c.k) < 0.004 { pennant(bs, c, bn % 2 == 0 ? 1 : -1, bn) }
            }
            bs += step; bn += 1
        }
        if look.lanterns {
            var s: Float = T.startS + 30
            var side: Float = 1
            while s < T.finishS - 10 {
                let c = T.samp(s)
                if c.fk < 0.05 && c.special < 0.05 && c.cv < 0.05 {
                    let H = T.halfw(c)
                    let p = c.p + c.right * (side * (H + 1.1))
                    let y = T.ground(p.x, p.z, Int(s)).y
                    lantern(s, V3(p.x, y, p.z), 2.0)
                    // a warm pool of light on the chute floor beside it
                    let u = side * (H - 1.3)
                    let fp = c.p + c.right * u + V3(0, T.prof(c, u) + 0.12, 0)
                    extraMesh("pool", s).decal(fp, V3(0, 1, 0), 2.6, 2.6)
                    side = -side
                }
                s += 34
            }
        }
    }

    /// Turns the gathered meshes into scene nodes.
    private func flush() {
        let sm = solidMat(), im = inkMat()
        for (_, m) in solid { if let nd = m.node(sm) { scene.rootNode.addChildNode(nd) } }
        for (_, m) in ink { if let nd = m.node(im) { scene.rootNode.addChildNode(nd) } }
        solid.removeAll(); ink.removeAll()
        let shadeM = SCNMaterial()
        shadeM.lightingModel = .constant
        shadeM.diffuse.contents = Tex.ellipse()
        shadeM.multiply.contents = ui(look.shade * 0.35)
        shadeM.blendMode = .alpha; shadeM.writesToDepthBuffer = false
        let bladeM = solidMat(); bladeM.isDoubleSided = true
        let glowM = glowMat(rgb(255, 196, 110), 3.2)
        glowMats.append((glowM, 3.2))
        let poolM = addMat(Tex.dot(), ui(C4(0.55, 0.36, 0.16, 1)))
        let shaftM = addMat(Tex.shaft(), ui(look.sunCol * (look.motes == "sparkle" ? 0.22 : 0.3)))
        let lavaM = SCNMaterial()
        lavaM.lightingModel = .constant
        lavaM.diffuse.contents = UIColor.black
        lavaM.transparent.contents = Tex.lavaPool()
        lavaM.emission.contents = Tex.lavaPool()
        lavaM.emission.intensity = 2.4
        lavaM.writesToDepthBuffer = false
        glowMats.append((lavaM, 2.4))
        let arrowM = SCNMaterial()
        arrowM.lightingModel = .constant
        arrowM.diffuse.contents = UIColor.black
        arrowM.transparent.contents = Tex.chevron()
        arrowM.emission.contents = Tex.chevron()
        arrowM.multiply.contents = ui(mix4(look.fastLane, C4(1, 1, 1, 1), 0.4))
        arrowM.emission.intensity = 1.5
        arrowM.writesToDepthBuffer = false
        glowMats.append((arrowM, 1.5))
        let glowcM = glowMat(ui(mix4(look.fastLane, C4(1, 1, 1, 1), 0.35)), 2.6)
        glowMats.append((glowcM, 2.6))
        let crystalM = glowMat(ui(crystalCol), 3.0)
        glowMats.append((crystalM, 3.0))
        let cpoolM = addMat(Tex.dot(), ui(crystalCol * 0.4))
        let panelM = solidMat()
        panelM.transparency = 0.86
        panelM.isDoubleSided = true
        for (key, m) in extra {
            let name = String(key.split(separator: "#").first ?? "")
            var mat: SCNMaterial
            var order = 0
            switch name {
            case "shade": mat = shadeM; order = 3
            case "blades": mat = bladeM
            case "glow": mat = glowM
            case "pool": mat = poolM; order = 4
            case "shaft": mat = shaftM; order = 6
            case "glowc": mat = glowcM
            case "crystal": mat = crystalM
            case "cpool": mat = cpoolM; order = 4
            case "panel": mat = panelM
            case "lava": mat = lavaM; order = 3
            case "arrow": mat = arrowM; order = 4
            default: mat = solidMat()
            }
            if let nd = m.node(mat) { nd.renderingOrder = order; scene.rootNode.addChildNode(nd) }
        }
        extra.removeAll()
        // soft halos round every lamp
        var haloMats: [String: SCNMaterial] = [:]
        for (p, sz, hc) in halos {
            let key = "\(Int(hc.x * 20))-\(Int(hc.y * 20))-\(Int(hc.z * 20))"
            var hm = haloMats[key]
            if hm == nil { hm = addMat(Tex.dot(), ui(C4(hc.x, hc.y * 0.88, hc.z * 0.85, 1))); haloMats[key] = hm }
            let pl = SCNPlane(width: CGFloat(sz), height: CGFloat(sz))
            pl.firstMaterial = hm
            let n = SCNNode(geometry: pl)
            n.position = V(p)
            n.constraints = [SCNBillboardConstraint()]
            n.renderingOrder = 7
            scene.rootNode.addChildNode(n)
        }
        halos.removeAll()
    }

    // MARK: sky, sun, light and camera
    /// Clouds that really hang in the air beside the run, drifting, so the sky has depth.
    private func buildClouds() {
        if look.sky.stars { return }
        var rg = Rng(T.def.seed * 13 + 2)
        let mat = SCNMaterial()
        mat.lightingModel = .constant
        mat.diffuse.contents = Tex.cloud(look.lava ? c4(120, 96, 92) : look.sky.cloudLit, look.lava ? c4(60, 48, 50) : look.sky.cloudShade)
        mat.blendMode = .alpha
        mat.writesToDepthBuffer = false
        mat.isDoubleSided = true
        var s: Float = 0
        while s < Float(T.L) {
            let c = T.samp(s)
            let sd: Float = rg.f() < 0.5 ? -1 : 1
            let q = c.p + c.right * (sd * (70 + rg.f() * 230)) + V3(0, 48 + rg.f() * 70, 0)
            let w = CGFloat(55 + rg.f() * 75)
            let pl = SCNPlane(width: w, height: w * 0.42)
            pl.firstMaterial = mat
            let n = SCNNode(geometry: pl)
            n.simdPosition = q
            n.castsShadow = false
            n.opacity = CGFloat(0.75 + rg.f() * 0.2)
            n.constraints = [SCNBillboardConstraint()]
            let d = CGFloat(18 + rg.f() * 22) * (rg.f() < 0.5 ? 1 : -1)
            let t = Double(50 + rg.f() * 40)
            n.runAction(SCNAction.repeatForever(SCNAction.sequence([SCNAction.moveBy(x: d, y: 0, z: d * 0.4, duration: t), SCNAction.moveBy(x: -d, y: 0, z: -d * 0.4, duration: t)])))
            scene.rootNode.addChildNode(n)
            s += 80 + rg.f() * 90
        }
    }

    private func buildSky() {
        let sky = Tex.sky(look.sky)
        scene.background.contents = sky
        scene.lightingEnvironment.contents = sky
        scene.lightingEnvironment.intensity = 1.0
        scene.fogColor = ui(look.sky.horizon)
        scene.fogStartDistance = 40
        scene.fogEndDistance = look.fogEnd
        scene.fogDensityExponent = 1.25
        // the sun's light only falls on the blob; the land is drawn with its light painted in
        let l = SCNLight()
        l.type = .directional
        l.color = ui(look.sunCol)
        l.intensity = 900
        l.castsShadow = false
        sun.light = l
        sun.simdPosition = V3(0, 0, 0)
        sun.simdLook(at: -sunDir)
        scene.rootNode.addChildNode(sun)
        let amb = SCNLight()
        amb.type = .ambient
        amb.color = ui(look.shade * 0.8)
        amb.intensity = 380
        let an = SCNNode(); an.light = amb; scene.rootNode.addChildNode(an)
        // the sun itself: a glowing disc in a wide halo, always behind the land
        let disc = SCNPlane(width: 2.6, height: 2.6)
        let dm = SCNMaterial()
        dm.lightingModel = .constant
        dm.diffuse.contents = Tex.dot(false)
        dm.multiply.contents = ui(mix4(look.sunCol, C4(1, 1, 1, 1), 0.5))
        dm.blendMode = .add
        disc.firstMaterial = dm
        let halo = SCNPlane(width: 22, height: 22)
        halo.firstMaterial = addMat(Tex.dot(), ui(look.sunCol * 0.75))
        let wide = SCNPlane(width: 60, height: 60)
        wide.firstMaterial = addMat(Tex.dot(), ui(look.sunCol * 0.3))
        let rp = SCNPlane(width: 30, height: 30)
        rp.firstMaterial = addMat(Tex.rays(), ui(look.sunCol * 0.32))
        for (k, g) in [wide, rp, halo, disc].enumerated() {
            g.firstMaterial?.readsFromDepthBuffer = false
            g.firstMaterial?.writesToDepthBuffer = false
            let n = SCNNode(geometry: g)
            n.renderingOrder = -30 + k
            n.castsShadow = false
            sunDisc.addChildNode(n)
            if g === rp { n.runAction(SCNAction.repeatForever(SCNAction.rotateBy(x: 0, y: 0, z: CGFloat.pi * 2, duration: 120))) }
        }
        sunDisc.constraints = [SCNBillboardConstraint()]
        scene.rootNode.addChildNode(sunDisc)
        buildClouds()
        let camera = SCNCamera()
        camera.fieldOfView = 68
        camera.zNear = 0.25
        camera.zFar = 4000
        camera.wantsHDR = true
        camera.bloomIntensity = bloomBase
        camera.bloomThreshold = 0.92
        camera.bloomBlurRadius = 14
        camera.vignettingIntensity = 0.45
        camera.vignettingPower = 0.8
        camera.saturation = 1.12
        camera.contrast = 0.06
        camera.wantsExposureAdaptation = false
        cam.camera = camera
    }

    // MARK: spray, drifting motes and speed lines
    private func trail(_ life: CGFloat, _ size: CGFloat, _ vel: CGFloat, _ spread: CGFloat, _ color: UIColor, on host: SCNNode? = nil) -> SCNParticleSystem {
        let ps = SCNParticleSystem()
        ps.particleImage = Tex.dot(false)
        ps.birthRate = 0
        ps.particleLifeSpan = life; ps.particleLifeSpanVariation = life * 0.4
        ps.particleSize = size; ps.particleSizeVariation = size * 0.5
        ps.particleVelocity = vel; ps.particleVelocityVariation = vel * 0.5
        ps.emittingDirection = SCNVector3(0, 1, 0); ps.spreadingAngle = spread
        ps.acceleration = SCNVector3(0, -5, 0)
        ps.particleColor = color
        ps.blendMode = .alpha
        ps.emitterShape = SCNSphere(radius: 0.2); ps.birthLocation = .volume
        let op = CAKeyframeAnimation(); op.values = [0.0, 1.0, 0.0]; op.keyTimes = [0, 0.15, 1]
        ps.propertyControllers = [.opacity: SCNParticlePropertyController(animation: op)]
        (host ?? trailN).addParticleSystem(ps)
        return ps
    }

    private func buildFX() {
        scene.rootNode.addChildNode(trailN)
        scene.rootNode.addChildNode(sprayL); scene.rootNode.addChildNode(sprayR)
        spray = trail(0.6, 0.16, 2.6, 30, look.spray, on: sprayL)
        sprayR2 = trail(0.6, 0.16, 2.6, 30, look.spray, on: sprayR)
        chips = trail(0.5, 0.1, 5, 70, look.spray)
        let gt = SCNParticleSystem()
        gt.particleImage = Tex.dot()
        gt.birthRate = 0
        gt.particleLifeSpan = 0.45
        gt.particleSize = 0.24
        gt.particleVelocity = 0
        gt.particleColor = rgb(255, 130, 100)
        gt.particleIntensity = 1.1
        gt.blendMode = .additive
        gt.emitterShape = SCNSphere(radius: 0.15); gt.birthLocation = .volume
        let gs = CAKeyframeAnimation(); gs.values = [1.0, 0.0]; gs.keyTimes = [0, 1]
        let go = CAKeyframeAnimation(); go.values = [0.7, 0.0]; go.keyTimes = [0, 1]
        gt.propertyControllers = [.size: SCNParticlePropertyController(animation: gs), .opacity: SCNParticlePropertyController(animation: go)]
        glowN.addParticleSystem(gt)
        scene.rootNode.addChildNode(glowN)
        glowTrail = gt
        // drifting motes round the camera: sparkles on snow, pollen in the woods, dust, embers
        let ps = SCNParticleSystem()
        ps.emitterShape = SCNBox(width: 46, height: 14, length: 46, chamferRadius: 0)
        ps.birthLocation = .volume
        ps.particleLifeSpan = 4; ps.particleLifeSpanVariation = 2
        ps.spreadingAngle = 180
        ps.blendMode = .additive
        let op = CAKeyframeAnimation(); op.values = [0.0, 1.0, 1.0, 0.0]; op.keyTimes = [0, 0.2, 0.7, 1]
        ps.propertyControllers = [.opacity: SCNParticlePropertyController(animation: op)]
        switch look.motes {
        case "sparkle":
            ps.particleImage = Tex.star(); ps.birthRate = 90; ps.particleSize = 0.16; ps.particleSizeVariation = 0.08
            ps.particleLifeSpan = 1.0; ps.particleLifeSpanVariation = 0.5; ps.particleVelocity = 0.05
            ps.particleColor = .white; ps.particleIntensity = 3
            ps.emitterShape = SCNBox(width: 34, height: 3, length: 34, chamferRadius: 0)
        case "embers":
            ps.particleImage = Tex.dot(false); ps.birthRate = 70; ps.particleSize = 0.07; ps.particleSizeVariation = 0.04
            ps.particleVelocity = 1.4; ps.particleVelocityVariation = 0.8; ps.emittingDirection = SCNVector3(0, 1, 0); ps.spreadingAngle = 30
            ps.acceleration = SCNVector3(0.3, 0.6, 0)
            ps.particleColor = rgb(255, 140, 60); ps.particleIntensity = 4
        case "dust":
            ps.particleImage = Tex.dot(); ps.birthRate = 40; ps.particleSize = 0.09; ps.particleSizeVariation = 0.05
            ps.particleVelocity = 0.4; ps.particleColor = ui(look.sunCol); ps.particleIntensity = 1.6
        default:
            ps.particleImage = Tex.dot(); ps.birthRate = 45; ps.particleSize = 0.07; ps.particleSizeVariation = 0.04
            ps.particleVelocity = 0.3; ps.particleColor = rgb(255, 236, 170); ps.particleIntensity = 2
        }
        moteN.addParticleSystem(ps)
        scene.rootNode.addChildNode(moteN)
        // speed lines rushing past the edge of the view when going fast
        let sl = SCNParticleSystem()
        sl.particleImage = Tex.dot(false)
        sl.emitterShape = SCNTube(innerRadius: 4.5, outerRadius: 7.5, height: 0.5)
        sl.birthLocation = .volume
        sl.birthRate = 0
        sl.particleLifeSpan = 0.6
        sl.particleSize = 0.035
        sl.particleVelocity = 70
        sl.emittingDirection = SCNVector3(0, 1, 0); sl.spreadingAngle = 0
        sl.stretchFactor = 0.08
        sl.particleColor = UIColor(white: 1, alpha: 0.5)
        sl.blendMode = .additive
        sl.isLocal = true
        speedLines = sl
        speedN.eulerAngles = SCNVector3(Float.pi / 2, 0, 0)
        speedN.position = SCNVector3(0, 0, -30)
        speedN.addParticleSystem(sl)
        cam.addChildNode(speedN)
        // flocks of birds wheeling high over the run
        let bm = SCNMaterial(); bm.lightingModel = .constant; bm.diffuse.contents = ui(look.ink); bm.isDoubleSided = true
        for f in 0..<3 {
            let flock = SCNNode()
            for k in 0..<(4 + f) {
                let w = Mesh()
                let up = V3(0, 1, 0)
                for sd: Float in [-1, 1] {
                    let i0 = w.add(V3(0, 0, 0.14), up, .zero)
                    w.add(V3(0, 0, -0.14), up, .zero)
                    w.add(V3(sd * 0.75, 0.2, -0.1), up, .zero)
                    w.idx += [i0, i0 + 1, i0 + 2, i0, i0 + 2, i0 + 1]
                }
                guard let bird = w.node(bm) else { continue }
                let row = Float((k + 1) / 2), sd: Float = k % 2 == 0 ? 1 : -1
                bird.simdPosition = V3(sd * row * 1.6, Float.random(in: -0.4...0.4), -row * 1.4)
                bird.scale = SCNVector3(1.6, 1.6, 1.6)
                let flap = Double.random(in: 0.28...0.4)
                bird.runAction(SCNAction.sequence([SCNAction.wait(duration: Double.random(in: 0...0.4)), SCNAction.repeatForever(SCNAction.sequence([
                    SCNAction.scale(to: 0.5, duration: flap), SCNAction.scale(to: 1.6, duration: flap)]))]))
                flock.addChildNode(bird)
            }
            scene.rootNode.addChildNode(flock)
            flocks.append((flock, Float(f) * 2.1, 55 + Float(f) * 18, 20 + Float(f) * 7))
        }
        // the blob's drawn shadow
        let sp = SCNPlane(width: 1.0, height: 1.0)
        let sm = SCNMaterial()
        sm.lightingModel = .constant
        sm.diffuse.contents = Tex.ellipse()
        sm.multiply.contents = ui(look.shade * 0.3)
        sm.blendMode = .alpha; sm.writesToDepthBuffer = false
        sp.firstMaterial = sm
        shadowN.geometry = sp
        shadowN.renderingOrder = 5
        scene.rootNode.addChildNode(shadowN)
    }

    /// A burst where the blob flies off the chute.
    func puff(at p: V3) {
        let n = SCNNode(); n.position = SCNVector3(p.x, p.y + 0.4, p.z)
        let ps = SCNParticleSystem()
        ps.particleImage = Tex.dot(false)
        ps.birthRate = 500; ps.emissionDuration = 0.15; ps.loops = false
        ps.particleLifeSpan = 1.3; ps.particleLifeSpanVariation = 0.5
        ps.particleSize = 0.5; ps.particleSizeVariation = 0.3
        ps.particleVelocity = 5; ps.particleVelocityVariation = 3
        ps.emittingDirection = SCNVector3(0, 1, 0); ps.spreadingAngle = 80
        ps.acceleration = SCNVector3(0, -6, 0); ps.dampingFactor = 1.5
        ps.particleColor = look.spray
        ps.blendMode = .alpha
        let op = CAKeyframeAnimation(); op.values = [0.0, 0.9, 0.0]; op.keyTimes = [0, 0.1, 1]
        ps.propertyControllers = [.opacity: SCNParticlePropertyController(animation: op)]
        n.addParticleSystem(ps)
        scene.rootNode.addChildNode(n)
    }

    /// A comic impact star that pops and fades.
    func pop(at p: V3, size: Float) {
        let pl = SCNPlane(width: CGFloat(size), height: CGFloat(size))
        let m = SCNMaterial(); m.lightingModel = .constant; m.diffuse.contents = Tex.burst()
        m.readsFromDepthBuffer = false; m.writesToDepthBuffer = false
        pl.firstMaterial = m
        let n = SCNNode(geometry: pl)
        n.simdPosition = p + V3(0, 0.6, 0)
        n.constraints = [SCNBillboardConstraint()]
        n.renderingOrder = 20
        n.scale = SCNVector3(0.3, 0.3, 0.3)
        n.eulerAngles.z = Float.random(in: -0.5...0.5)
        scene.rootNode.addChildNode(n)
        n.runAction(SCNAction.sequence([SCNAction.scale(to: 1.15, duration: 0.08), SCNAction.scale(to: 1.0, duration: 0.06),
                                        SCNAction.wait(duration: 0.12), SCNAction.group([SCNAction.fadeOut(duration: 0.18), SCNAction.scale(to: 1.3, duration: 0.18)]),
                                        SCNAction.removeFromParentNode()]))
    }

    /// A flash of gold sparkles across a split gate as you pass it.
    func gateFlash(at s: Float) {
        let c = T.samp(s)
        let n = SCNNode(); n.simdPosition = c.p + V3(0, 2.4, 0)
        n.eulerAngles = SCNVector3(0, c.hd, 0)
        let ps = SCNParticleSystem()
        ps.particleImage = Tex.star()
        ps.birthRate = 900; ps.emissionDuration = 0.1; ps.loops = false
        ps.particleLifeSpan = 0.9; ps.particleLifeSpanVariation = 0.3
        ps.particleSize = 0.28; ps.particleSizeVariation = 0.12
        ps.particleVelocity = 4; ps.particleVelocityVariation = 2
        ps.spreadingAngle = 180; ps.dampingFactor = 2
        ps.particleColor = rgb(255, 214, 110); ps.particleIntensity = 3.5
        ps.blendMode = .additive
        ps.emitterShape = SCNBox(width: CGFloat(T.halfw(c) * 2 + 1), height: 3, length: 0.3, chamferRadius: 0); ps.birthLocation = .volume
        let op = CAKeyframeAnimation(); op.values = [1.0, 1.0, 0.0]; op.keyTimes = [0, 0.5, 1]
        ps.propertyControllers = [.opacity: SCNParticlePropertyController(animation: op)]
        n.addParticleSystem(ps)
        scene.rootNode.addChildNode(n)
        n.runAction(SCNAction.sequence([SCNAction.wait(duration: 1.5), SCNAction.removeFromParentNode()]))
    }

    /// A ring of light and a burst of sparkles where the marble is set back on the track.
    func respawnFX(at p: V3) {
        let tor = SCNTorus(ringRadius: 0.7, pipeRadius: 0.06)
        let m = SCNMaterial(); m.lightingModel = .constant; m.diffuse.contents = UIColor.black
        m.emission.contents = ui(mix4(look.fastLane, C4(1, 1, 1, 1), 0.4)); m.emission.intensity = 3
        tor.firstMaterial = m
        let n = SCNNode(geometry: tor)
        n.simdPosition = p + V3(0, 0.25, 0)
        n.scale = SCNVector3(0.2, 0.2, 0.2)
        scene.rootNode.addChildNode(n)
        n.runAction(SCNAction.sequence([SCNAction.group([SCNAction.scale(to: 3.2, duration: 0.55), SCNAction.fadeOut(duration: 0.55)]), SCNAction.removeFromParentNode()]))
        let e = SCNNode(); e.simdPosition = p + V3(0, 0.5, 0)
        let ps = SCNParticleSystem()
        ps.particleImage = Tex.star()
        ps.birthRate = 500; ps.emissionDuration = 0.08; ps.loops = false
        ps.particleLifeSpan = 0.7; ps.particleLifeSpanVariation = 0.3
        ps.particleSize = 0.22; ps.particleSizeVariation = 0.1
        ps.particleVelocity = 5; ps.particleVelocityVariation = 2
        ps.spreadingAngle = 180; ps.dampingFactor = 2.5
        ps.particleColor = .white; ps.particleIntensity = 3
        ps.blendMode = .additive
        e.addParticleSystem(ps)
        scene.rootNode.addChildNode(e)
        e.runAction(SCNAction.sequence([SCNAction.wait(duration: 1.3), SCNAction.removeFromParentNode()]))
    }

    /// A small puff of dust where he bounces.
    func thud(at p: V3) {
        let n = SCNNode(); n.simdPosition = p + V3(0, 0.2, 0)
        let ps = SCNParticleSystem()
        ps.particleImage = Tex.dot(false)
        ps.birthRate = 220; ps.emissionDuration = 0.08; ps.loops = false
        ps.particleLifeSpan = 0.7; ps.particleLifeSpanVariation = 0.3
        ps.particleSize = 0.3; ps.particleSizeVariation = 0.15
        ps.particleVelocity = 3; ps.particleVelocityVariation = 1.5
        ps.emittingDirection = SCNVector3(0, 1, 0); ps.spreadingAngle = 85
        ps.acceleration = SCNVector3(0, -4, 0); ps.dampingFactor = 2
        ps.particleColor = look.spray
        ps.blendMode = .alpha
        let op = CAKeyframeAnimation(); op.values = [0.0, 0.8, 0.0]; op.keyTimes = [0, 0.1, 1]
        ps.propertyControllers = [.opacity: SCNParticlePropertyController(animation: op)]
        n.addParticleSystem(ps)
        scene.rootNode.addChildNode(n)
        n.runAction(SCNAction.sequence([SCNAction.wait(duration: 1.3), SCNAction.removeFromParentNode()]))
        shake(0.5)
    }

    /// Coming out of a cave: a moment of dazzle.
    func daylight() { burst = 1 }

    /// Jolts the camera; k from 0 to 1.
    func shake(_ k: Float) { shakeK = min(1, max(shakeK, k)) }

    /// Glowing fireworks bursting over the finish.
    private func fireworks(at s: Float) {
        let c = T.samp(s)
        let cols = [rgb(255, 90, 80), rgb(255, 210, 70), rgb(90, 220, 255), rgb(130, 255, 140), rgb(255, 170, 90)]
        for k in 0..<7 {
            let off = c.right * Float.random(in: -9...9) + c.fwd * Float.random(in: 4...22) + V3(0, Float.random(in: 11...18), 0)
            let n = SCNNode(); n.simdPosition = c.p + off
            scene.rootNode.addChildNode(n)
            let col = cols[k % cols.count]
            n.runAction(SCNAction.sequence([SCNAction.wait(duration: 0.15 + Double(k) * 0.32), SCNAction.run { node in
                let ps = SCNParticleSystem()
                ps.particleImage = Tex.dot(false)
                ps.birthRate = 3000; ps.emissionDuration = 0.05; ps.loops = false
                ps.particleLifeSpan = 1.5; ps.particleLifeSpanVariation = 0.4
                ps.particleSize = 0.16; ps.particleSizeVariation = 0.05
                ps.particleVelocity = 9; ps.particleVelocityVariation = 1.5
                ps.spreadingAngle = 180
                ps.dampingFactor = 1.6
                ps.acceleration = SCNVector3(0, -2.5, 0)
                ps.stretchFactor = 0.03
                ps.particleColor = col
                ps.particleIntensity = 4
                ps.blendMode = .additive
                let op = CAKeyframeAnimation(); op.values = [1.0, 1.0, 0.0]; op.keyTimes = [0, 0.6, 1]
                ps.propertyControllers = [.opacity: SCNParticlePropertyController(animation: op)]
                node.addParticleSystem(ps)
            }, SCNAction.wait(duration: 3), SCNAction.removeFromParentNode()]))
        }
    }

    /// Glowing streamers over the finish line.
    func confetti(at s: Float) {
        let c = T.samp(s)
        let n = SCNNode(); n.position = SCNVector3(c.p.x, c.p.y + 3.5, c.p.z)
        for col in [rgb(255, 84, 92), rgb(255, 214, 64), rgb(80, 210, 255), rgb(120, 240, 120), rgb(255, 255, 255)] {
            let ps = SCNParticleSystem()
            ps.particleImage = Tex.dot(false)
            ps.birthRate = 120; ps.emissionDuration = 0.15; ps.loops = false
            ps.particleLifeSpan = 2.4; ps.particleLifeSpanVariation = 0.6
            ps.particleSize = 0.12; ps.particleSizeVariation = 0.04
            ps.particleVelocity = 10; ps.particleVelocityVariation = 4
            ps.emittingDirection = SCNVector3(0, 1, 0); ps.spreadingAngle = 50
            ps.acceleration = SCNVector3(0, -7, 0); ps.dampingFactor = 1.2
            ps.particleColor = col
            ps.particleIntensity = 2
            ps.emitterShape = SCNBox(width: CGFloat(T.halfw(c) * 2), height: 0.1, length: 0.5, chamferRadius: 0); ps.birthLocation = .volume
            ps.blendMode = .additive
            n.addParticleSystem(ps)
        }
        n.eulerAngles = SCNVector3(0, c.hd, 0)
        scene.rootNode.addChildNode(n)
        fireworks(at: s)
    }

    /// Drops the costliest effects when the phone cannot hold its frame rate.
    func setQuality(_ q: Int) {
        guard let c = cam.camera else { return }
        if q >= 1 { c.bloomBlurRadius = 8 }
        if q >= 2 { bloomBase = 0.5; c.bloomIntensity = 0.5; moteN.particleSystems?.forEach { $0.birthRate *= 0.5 } }
    }

    // MARK: each frame
    func update(_ g: Game, _ dt: Float, title: Bool) {
        tSec += dt
        streamMat?.diffuse.contentsTransform = SCNMatrix4MakeTranslation(0, -tSec * 1.4, 0)
        if let m = seaMat {
            var tf = SCNMatrix4MakeScale(300, 300, 1)
            tf.m42 = -tSec * 0.03
            m.diffuse.contentsTransform = tf
        }
        let pulse = CGFloat(1 + 0.12 * sin(tSec * 2.3) + 0.05 * sin(tSec * 7.1))
        for (m, base) in glowMats { m.emission.intensity = base * pulse }
        // the blob sits on the surface and leans with it
        blob.root.simdPosition = g.p
        if g.inWire, let wr = T.wire {
            let f = wr.at(g.wireD)
            let x = simd_normalize(simd_cross(f.n, f.t))
            blob.root.simdOrientation = simd_quatf(simd_float3x3(columns: (x, f.n, f.t)))
        } else if g.inTube {
            blob.root.simdOrientation = simd_quatf(angle: -g.theta, axis: T.samp(g.s).fwd)
        } else {
            blob.root.simdOrientation = simd_quatf(from: V3(0, 1, 0), to: g.n)
        }
        // caves: the daylight fades, the fog goes dark, and coming out is dazzling
        caveK += (T.samp(g.s).cv - caveK) * min(1, dt * 4)
        burst = max(0, burst - dt * 1.1)
        scene.fogColor = ui(mix4(look.sky.horizon, C4(0.02, 0.04, 0.08, 1), caveK))
        scene.fogEndDistance = CGFloat(lerpf(Float(look.fogEnd), 110, caveK))
        sunDisc.opacity = CGFloat(1 - caveK)
        cam.camera?.bloomIntensity = bloomBase + CGFloat(burst) * 1.6
        cam.camera?.exposureOffset = CGFloat(burst) * 1.1
        let wiping = g.mode == .wipe
        if wiping { blob.tumble(dt) }
        let grow: Float = g.spawnT > 0 ? max(0.05, 1 - g.spawnT / 0.45) : 1
        if g.inWire { blob.update(dt, vx: 0, vy: 0, vz: g.speed, air: false, scale: grow, fast: true) }
        else { blob.update(dt, vx: g.v.x, vy: g.v.y, vz: g.v.z, air: false, scale: grow, fast: g.speed > 14) }
        shadowN.simdPosition = g.p + g.n * 0.04 - V3(sunDir.x, 0, sunDir.z) * 0.25
        shadowN.simdOrientation = simd_quatf(from: V3(0, 0, 1), to: g.n)
        shadowN.isHidden = wiping || g.inWire
        shieldN.isHidden = !g.shield || title
        // spray thrown up behind
        let back = g.speed > 0.5 ? g.v / g.speed : V3(0, 0, 0)
        // spray fans out from both sides; the camera is behind, so nothing is thrown towards it
        var side = simd_cross(back, g.n)
        side = simd_length(side) > 0.01 ? simd_normalize(side) : V3(1, 0, 0)
        trailN.simdPosition = g.p + g.n * 0.05
        sprayL.simdPosition = g.p - side * 0.42 + g.n * 0.08
        sprayR.simdPosition = g.p + side * 0.42 + g.n * 0.08
        sprayL.simdOrientation = simd_quatf(from: V3(0, 1, 0), to: simd_normalize(-side + g.n * 0.7 - back * 0.25))
        sprayR.simdOrientation = simd_quatf(from: V3(0, 1, 0), to: simd_normalize(side + g.n * 0.7 - back * 0.25))
        glowN.simdPosition = g.p - back * 0.5 + g.n * 0.06
        let moving = (g.mode == .play || g.mode == .clear) && g.speed > 2
        var rate = moving && !g.inWire ? min(260, g.speed * 7) : 0
        if g.braking && moving { rate = min(500, rate * 2.5 + 80) }
        if g.inPatch && moving { rate = 500 }
        spray.birthRate = CGFloat(rate * 0.5)
        sprayR2.birthRate = CGFloat(rate * 0.5)
        chips.birthRate = g.scrape > 0 && moving ? 350 : 0
        speedLines.birthRate = moving ? CGFloat(g.boostT > 0 ? 260 : max(0, min(90, (g.speed - 18) * 9))) : 0
        boostK += ((g.boostT > 0 ? 1 : 0) - boostK) * min(1, dt * (g.boostT > 0 ? 9 : 2.5))
        boostFlash = max(0, boostFlash - dt * 2)
        if boostK > 0.05 { shakeK = max(shakeK, 0.42 * boostK) }
        glowTrail.birthRate = moving ? CGFloat(max(0, min(140, (g.speed - 12) * 10))) : 0
        // the panel under the blob flashes as he rolls onto it
        if g.zone == 2 && g.mode == .play {
            for (i, pl) in panelLit.enumerated() where g.s >= pl.0 && g.s < pl.1 && i != lastPanel {
                lastPanel = i
                pl.2.removeAllActions()
                pl.2.opacity = g.streak >= 3 ? 1.0 : 0.6
                pl.2.isHidden = false
                pl.2.runAction(SCNAction.sequence([SCNAction.fadeOut(duration: 0.8), SCNAction.hide()]))
            }
        }
        follow(g, dt, title: title)
        moteN.simdPosition = cam.simdPosition + V3(0, -2, 0)
        sunDisc.simdPosition = cam.simdPosition + sunDir * 34
        for i in 0..<flocks.count {
            var f = flocks[i]
            f.1 += dt * (0.05 + Float(i) * 0.012)
            flocks[i] = f
            let ctr = cam.simdPosition
            f.0.simdPosition = ctr + V3(cos(f.1) * f.2, f.3 + sin(f.1 * 3) * 2, sin(f.1) * f.2)
            f.0.simdEulerAngles = V3(0, -f.1, 0)
        }
    }

    private func follow(_ g: Game, _ dt: Float, title: Bool) {
        camSp += (g.speed - camSp) * min(1, dt * 2)
        let back: Float = (title ? 15 : 10.2) + camSp * 0.07 + boostK * 0.8 - boostFlash * 2.0
        let up: Float = title ? 7.5 : 3.1
        let c = T.samp(max(0, g.s - back))
        let H = T.halfw(c)
        let la = T.samp(g.s + 14)
        var want: V3, aim: V3
        var tubeUp: V3? = nil
        let target: SIMD2<Float> = g.inTube ? SIMD2<Float>(sin(g.theta), cos(g.theta)) : SIMD2<Float>(0, 1)
        tubeSC += (target - tubeSC) * min(1, dt * 7)
        if g.mode == .wipe && camInit {
            // hold still and watch him go
            want = camPos
            aim = g.p + V3(0, 0.5, 0)
        } else if g.inWire, let wr = T.wire {
            // chase him along the rail, rolling through the loops with him
            let b = wr.at(g.wireD - (title ? 13 : 10.2))
            want = b.p + b.n * 3.4
            let f = wr.at(g.wireD + 4.5)
            aim = f.p + f.n * 0.6
            tubeUp = wr.at(g.wireD - 3).n
        } else if g.inTube {
            // the camera rides round the tube with the blob, so he stays at the bottom of the screen
            let l = simd_length(tubeSC)
            let sc = l > 0.05 ? tubeSC / l : SIMD2<Float>(0, 1)
            let out = c.right * sc.x - V3(0, sc.y, 0)
            want = c.p + V3(0, H, 0) + out * (H - (title ? 3.2 : 2.2))
            let Hl = T.halfw(la)
            let outL = la.right * sc.x - V3(0, sc.y, 0)
            let ahead = la.p + V3(0, Hl, 0) + outL * (Hl - 1.0)
            aim = (g.p + g.n * 0.9) * 0.4 + ahead * 0.6
            let hr = T.samp(g.s).right
            tubeUp = V3(0, sc.y, 0) - hr * sc.x
        } else {
            let ub = clampf(g.u * 0.6, -(H - 1.3), H - 1.3)
            want = c.p + c.right * ub + V3(0, T.prof(c, ub) + up, 0)
            let ahead = la.p + la.right * clampf(g.u * 0.5, -3, 3) + V3(0, 1.0, 0)
            aim = (g.p + V3(0, 0.9, 0)) * 0.4 + ahead * 0.6
        }
        if !camInit { camPos = want; camAim = aim; camInit = true }
        camPos += (want - camPos) * min(1, dt * 7)
        camAim += (aim - camAim) * min(1, dt * 9)
        let here = T.samp(g.s)
        camRoll += (clampf(here.k * camSp * 0.22, -0.13, 0.13) - camRoll) * min(1, dt * 3)
        shakeK = max(0, shakeK - dt * 2.5)
        let jolt = V3(sin(tSec * 61) , sin(tSec * 47 + 1), sin(tSec * 53 + 2)) * (shakeK * shakeK * 0.35)
        cam.simdPosition = camPos + jolt
        let upv = tubeUp ?? simd_normalize(V3(0, 1, 0) + here.right * camRoll)
        cam.look(at: V(camAim), up: V(upv), localFront: SCNVector3(0, 0, -1))
        cam.camera?.fieldOfView = CGFloat(66 + min(18, camSp * 0.55) + here.gl * 5 + boostK * 11 + (g.inWire ? 6 : 0) - (g.mode == .wipe ? 10 : 0))
    }
}
