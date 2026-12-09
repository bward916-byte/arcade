import SceneKit
import UIKit
import simd

/// How one stretch of the mountain looks and sounds.
struct Look {
    let sky: String
    let fog: UIColor
    let fogEnd: CGFloat
    let sun: UIColor
    let sunI: CGFloat
    let env: CGFloat
    let chuteTex: String
    let chuteTint: C4
    let chuteDeep: C4
    let chuteRough: CGFloat
    let fastTint: C4
    let groundTex: String
    let groundA: C4
    let groundB: C4
    let steep: C4
    let rockTex: String
    let rockTint: C4
    let snowCap: Bool
    let patchTex: String
    let patchTint: C4
    let trees: [(String, Float)]
    let treeCount: Int
    let rockCount: Int
    let tufts: [String]
    let tuftCount: Int
    let stream: Bool
    let sea: Bool
    let spray: UIColor
    let ambience: Int
    let music: Int
}

let LOOKS: [String: Look] = [
    "glacier": Look(sky: "ice", fog: rgb(188, 202, 220), fogEnd: 300, sun: rgb(255, 244, 228), sunI: 1250, env: 1.0,
                    chuteTex: "ice", chuteTint: c4(196, 232, 250), chuteDeep: c4(96, 170, 220), chuteRough: 0.14, fastTint: c4(120, 200, 255),
                    groundTex: "snow", groundA: c4(250, 252, 255), groundB: c4(224, 234, 248), steep: c4(120, 128, 142),
                    rockTex: "rock", rockTint: c4(168, 174, 186), snowCap: true, patchTex: "snow", patchTint: c4(255, 255, 255),
                    trees: [], treeCount: 0, rockCount: 300, tufts: [], tuftCount: 0, stream: false, sea: false,
                    spray: UIColor(white: 1, alpha: 0.9), ambience: 4, music: 1),
    "pines": Look(sky: "ice", fog: rgb(190, 204, 220), fogEnd: 270, sun: rgb(255, 240, 220), sunI: 1250, env: 1.0,
                  chuteTex: "ice", chuteTint: c4(206, 234, 248), chuteDeep: c4(120, 182, 222), chuteRough: 0.18, fastTint: c4(120, 200, 255),
                  groundTex: "snow", groundA: c4(250, 252, 255), groundB: c4(226, 236, 248), steep: c4(118, 122, 132),
                  rockTex: "rock", rockTint: c4(160, 164, 174), snowCap: true, patchTex: "snow", patchTint: c4(255, 255, 255),
                  trees: [("pinesnow", 1)], treeCount: 620, rockCount: 90, tufts: [], tuftCount: 0, stream: false, sea: false,
                  spray: UIColor(white: 1, alpha: 0.9), ambience: 4, music: 1),
    "timber": Look(sky: "forest", fog: rgb(184, 200, 204), fogEnd: 250, sun: rgb(255, 236, 204), sunI: 1300, env: 1.0,
                   chuteTex: "planks", chuteTint: c4(232, 208, 172), chuteDeep: c4(150, 122, 92), chuteRough: 0.5, fastTint: c4(255, 236, 190),
                   groundTex: "moss", groundA: c4(255, 255, 255), groundB: c4(196, 206, 170), steep: c4(120, 112, 100),
                   rockTex: "rock", rockTint: c4(140, 146, 130), snowCap: false, patchTex: "forest", patchTint: c4(170, 140, 110),
                   trees: [("pine", 3), ("leafy", 1)], treeCount: 620, rockCount: 80, tufts: ["fern", "grass"], tuftCount: 900, stream: true, sea: false,
                   spray: UIColor(white: 1, alpha: 0.85), ambience: 1, music: 0),
    "canyon": Look(sky: "desert", fog: rgb(226, 196, 166), fogEnd: 320, sun: rgb(255, 238, 208), sunI: 1500, env: 1.1,
                   chuteTex: "sandstone", chuteTint: c4(255, 222, 190), chuteDeep: c4(214, 150, 110), chuteRough: 0.42, fastTint: c4(255, 240, 214),
                   groundTex: "sand", groundA: c4(255, 240, 222), groundB: c4(236, 196, 160), steep: c4(190, 104, 68),
                   rockTex: "sandstone", rockTint: c4(214, 128, 88), snowCap: false, patchTex: "sand", patchTint: c4(255, 236, 200),
                   trees: [("cactus", 3), ("dead", 1)], treeCount: 200, rockCount: 260, tufts: ["sage", "grass"], tuftCount: 700, stream: false, sea: false,
                   spray: rgb(232, 196, 150, 0.85), ambience: 2, music: 2),
    "lava": Look(sky: "lava", fog: rgb(104, 88, 80), fogEnd: 240, sun: rgb(255, 204, 160), sunI: 1500, env: 1.4,
                 chuteTex: "basalt", chuteTint: c4(150, 150, 164), chuteDeep: c4(70, 70, 84), chuteRough: 0.2, fastTint: c4(255, 170, 110),
                 groundTex: "ash", groundA: c4(230, 224, 220), groundB: c4(168, 160, 156), steep: c4(70, 62, 60),
                 rockTex: "basalt", rockTint: c4(96, 90, 92), snowCap: false, patchTex: "ash", patchTint: c4(210, 200, 196),
                 trees: [("dead", 1)], treeCount: 170, rockCount: 320, tufts: [], tuftCount: 0, stream: false, sea: false,
                 spray: rgb(120, 112, 108, 0.8), ambience: 5, music: 2),
    "coast": Look(sky: "coast", fog: rgb(190, 220, 238), fogEnd: 340, sun: rgb(255, 246, 226), sunI: 1450, env: 1.1,
                  chuteTex: "sand", chuteTint: c4(250, 244, 230), chuteDeep: c4(200, 196, 180), chuteRough: 0.35, fastTint: c4(200, 240, 255),
                  groundTex: "grass", groundA: c4(255, 255, 255), groundB: c4(214, 226, 170), steep: c4(206, 186, 140),
                  rockTex: "rock", rockTint: c4(214, 204, 184), snowCap: false, patchTex: "sand", patchTint: c4(214, 190, 150),
                  trees: [("palm", 3), ("leafy", 1)], treeCount: 320, rockCount: 110, tufts: ["grass", "sage"], tuftCount: 900, stream: true, sea: true,
                  spray: UIColor(white: 1, alpha: 0.85), ambience: 3, music: 0)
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

    /// A cut-out card seen from both sides. foot is the middle of its bottom edge, rt half its width, up its full height.
    func card(_ foot: V3, _ rt: V3, _ up: V3, _ nrm: V3, _ col: C4) {
        let b = add(foot - rt, nrm, CGPoint(x: 0, y: 1), col)
        add(foot + rt, nrm, CGPoint(x: 1, y: 1), col)
        add(foot - rt + up, nrm, CGPoint(x: 0, y: 0), col)
        add(foot + rt + up, nrm, CGPoint(x: 1, y: 0), col)
        for q: Int32 in [0, 1, 2, 1, 3, 2, 0, 2, 1, 1, 2, 3] { idx.append(b + q) }
    }

    /// A flat patch lying on a slope with normal nrm.
    func decal(_ mid: V3, _ nrm: V3, _ r: Float) {
        let ref: V3 = abs(nrm.x) < 0.9 ? V3(1, 0, 0) : V3(0, 0, 1)
        let t1 = simd_normalize(simd_cross(ref, nrm))
        let t2 = simd_cross(nrm, t1)
        let b = add(mid - t1 * r - t2 * r, nrm, CGPoint(x: 0, y: 0))
        add(mid + t1 * r - t2 * r, nrm, CGPoint(x: 1, y: 0))
        add(mid - t1 * r + t2 * r, nrm, CGPoint(x: 0, y: 1))
        add(mid + t1 * r + t2 * r, nrm, CGPoint(x: 1, y: 1))
        for q: Int32 in [0, 1, 2, 1, 3, 2] { idx.append(b + q) }
    }

    /// A tapering round limb from a to b.
    func tube(_ a: V3, _ b: V3, _ r0: Float, _ r1: Float, sides: Int, col: C4, wrap: Float = 1) {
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
            let uu = CGFloat(Float(k) / Float(sides) * wrap)
            add(a + o * r0, o, CGPoint(x: uu, y: 0), col)
            add(b + o * r1, o, CGPoint(x: uu, y: CGFloat(len * 0.5)), col)
        }
        for k in 0..<sides {
            let a0 = base + Int32(k * 2), b0 = a0 + 1, a1 = a0 + 2, b1 = a0 + 3
            idx += [a0, a1, b0, a1, b1, b0]
        }
    }

    /// A lumpy boulder. rad is its size along each axis; col picks a colour from the outward direction.
    func lump(_ mid: V3, _ rad: V3, seed: Int, bump: Float, uvs: Float, col: (V3) -> C4) {
        let rows = 7, cols = 10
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
                add(p, nn, CGPoint(x: CGFloat(Float(j) / Float(cols) * uvs), y: CGFloat(Float(i) / Float(rows) * uvs * 0.6)), col(nn))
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

/// Builds the 3D scene for a run and moves the camera, the blob and the spray each frame.
final class World {
    let scene = SCNScene()
    let cam = SCNNode()
    let blob = Blob()
    let T: Track
    let look: Look
    private let sun = SCNNode()
    private let trailN = SCNNode()
    private var spray = SCNParticleSystem()
    private var chips = SCNParticleSystem()
    private var meshes: [String: Mesh] = [:]
    private var waterMats: [SCNMaterial] = []
    private var tSec: Float = 0
    private var camPos = V3(0, 0, 0)
    private var camAim = V3(0, 0, 0)
    private var camSp: Float = 0
    private var camRoll: Float = 0
    private var camInit = false
    private let white = C4(1, 1, 1, 1)

    init(_ track: Track) {
        T = track
        look = LOOKS[track.def.theme] ?? LOOKS["glacier"]!
        buildSky()
        buildChute()
        buildLand()
        buildScenery()
        buildItems()
        buildFX()
        scene.rootNode.addChildNode(blob.root)
        scene.rootNode.addChildNode(cam)
    }

    // MARK: sheets of ground

    /// A surface from a grid of points, cut into strips along its rows so far parts are not drawn.
    private func sheet(_ pos: [[V3]], rowsPer: Int, mat: SCNMaterial, shadow: Bool, uv: (Int, Int, V3) -> CGPoint, col: (Int, Int, V3, V3) -> C4, keep: ((Int, Int) -> Bool)? = nil) {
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
            if let nd = m.node(mat) { nd.castsShadow = shadow; scene.rootNode.addChildNode(nd) }
            r0 = r1
        }
    }

    private func groundCol(_ x: Float, _ z: Float) -> C4 {
        let k = fbm(x * 0.035, z * 0.035, T.def.seed + 40)
        let f = 0.9 + 0.1 * vnoise(x * 0.4, z * 0.4, T.def.seed + 41)
        var c = mix4(look.groundA, look.groundB, sstep(0.3, 0.7, k)) * f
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
        let mat = photoMat(look.chuteTex, rough: look.chuteRough, relief: 0.35)
        let lk = look, tr = T
        sheet(rows, rowsPer: 40, mat: mat, shadow: false, uv: { r, c, _ in
            return CGPoint(x: CGFloat(us[r][c] * 0.42), y: CGFloat(Float(r) * 2 * 0.42))
        }, col: { r, c, _, _ in
            let cs = info[r], u = us[r][c]
            let a = abs(u) / tr.halfw(cs)
            var col = mix4(lk.chuteDeep, lk.chuteTint, sstep(0.0, 0.85, a))
            if cs.fk > 0.05 {
                if (u < 0) == (cs.fs < 0) { col = mix4(col, lk.fastTint, cs.fk * 0.6) }
                let e = (u - cs.fs * 0.9 * cs.fk) / (0.8 + 1.5 * cs.fk)
                col = mix4(col, lk.steep, cs.fk * exp(-e * e) * 0.9)
            }
            return col
        })

        // the banks either side, running out into the land
        let offs: [Float] = [0, 0.8, 2, 4, 6.5, 9.5, 9.6]
        let gm = photoMat(look.groundTex, rough: 0.92, relief: 0.8)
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
            sheet(bank, rowsPer: 40, mat: gm, shadow: false, uv: { _, _, p in
                return CGPoint(x: CGFloat(p.x * 0.11), y: CGFloat(p.z * 0.11))
            }, col: { [unowned self] _, _, p, _ in
                return self.groundCol(p.x, p.z)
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
            wm.lightingModel = .physicallyBased
            wm.diffuse.contents = rgb(70, 130, 150)
            wm.roughness.contents = 0.04; wm.metalness.contents = 0
            wm.transparency = 0.38
            wm.normal.intensity = 0.5
            wm.normal.contents = Tex.file("n_water"); wm.normal.wrapS = .repeat; wm.normal.wrapT = .repeat; wm.normal.mipFilter = .linear
            wm.writesToDepthBuffer = false
            waterMats.append(wm)
            sheet(water, rowsPer: 40, mat: wm, shadow: false, uv: { r, c, _ in
                return CGPoint(x: CGFloat(wu[c] * 0.25), y: CGFloat(Float(r) * 0.5))
            }, col: { _, _, _, _ in return C4(1, 1, 1, 1) }, keep: { r, _ in
                return info[r].fk < 0.08 && info[min(info.count - 1, r + 1)].fk < 0.08
            })
        }

        // drifts and soft patches that slow you down
        let pm = photoMat(look.patchTex, rough: 1.0, relief: 1.0)
        let ptint = look.patchTint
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
            sheet(grid, rowsPer: 200, mat: pm, shadow: false, uv: { _, _, p in
                return CGPoint(x: CGFloat(p.x * 0.3), y: CGFloat(p.z * 0.3))
            }, col: { _, _, _, _ in return ptint })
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
                gap[r][c] = b.d - b.h
                far[r][c] = b.d
            }
        }
        let gm = photoMat(look.groundTex, rough: 0.92, relief: 0.8)
        let steep = look.steep
        sheet(pos, rowsPer: 14, mat: gm, shadow: false, uv: { _, _, p in
            return CGPoint(x: CGFloat(p.x * 0.11), y: CGFloat(p.z * 0.11))
        }, col: { [unowned self] _, _, p, nn in
            let rocky = sstep(0.16, 0.34, 1 - nn.y)
            return mix4(self.groundCol(p.x, p.z), steep, rocky)
        }, keep: { r, c in
            let g = min(min(gap[r][c], gap[r][c + 1]), min(gap[r + 1][c], gap[r + 1][c + 1]))
            let f = min(min(far[r][c], far[r][c + 1]), min(far[r + 1][c], far[r + 1][c + 1]))
            return g > 2.5 && f < reach
        })
        if look.sea {
            let pl = SCNPlane(width: 6000, height: 6000)
            let m = SCNMaterial()
            m.lightingModel = .physicallyBased
            m.diffuse.contents = rgb(28, 110, 150)
            m.roughness.contents = 0.08; m.metalness.contents = 0
            m.normal.contents = Tex.file("n_water"); m.normal.wrapS = .repeat; m.normal.wrapT = .repeat; m.normal.mipFilter = .linear
            m.normal.contentsTransform = SCNMatrix4MakeScale(500, 500, 1)
            m.normal.intensity = 0.6
            pl.firstMaterial = m
            let n = SCNNode(geometry: pl)
            n.eulerAngles = SCNVector3(-Float.pi / 2, 0, 0)
            let e = T.S[T.L].p
            n.position = SCNVector3(e.x, e.y - 0.4, e.z)
            n.castsShadow = false
            scene.rootNode.addChildNode(n)
        }
    }

    // MARK: trees, rocks and plants
    private func mesh(_ name: String, _ chunk: Int) -> Mesh {
        let key = name + "#" + String(chunk)
        if let m = meshes[key] { return m }
        let m = Mesh(); meshes[key] = m
        return m
    }

    private func cardMat(_ name: String) -> SCNMaterial {
        let m = SCNMaterial()
        m.lightingModel = .physicallyBased
        var file = name
        if name == "pinesnow" { file = "pine"; m.multiply.contents = rgb(206, 222, 232) }
        m.diffuse.contents = Tex.file("c_" + file, "png") ?? rgb(70, 120, 50)
        m.diffuse.mipFilter = .linear; m.diffuse.maxAnisotropy = 4
        m.roughness.contents = 0.9; m.metalness.contents = 0
        m.blendMode = .replace
        m.shaderModifiers = [
            .surface: "if (_surface.diffuse.a < 0.5) { discard_fragment(); }\n_surface.diffuse.rgb /= max(_surface.diffuse.a, 0.5);\n_surface.diffuse.a = 1.0;",
            .geometry: "float t = scn_frame.time;\n_geometry.position.x += sin(t * 1.3 + _geometry.position.y * 0.9 + _geometry.position.z * 0.4) * 0.03;\n_geometry.position.z += cos(t * 1.1 + _geometry.position.x * 0.5) * 0.02;"
        ]
        return m
    }

    private func slope(_ x: Float, _ z: Float, _ y: Float) -> V3 {
        let e: Float = 1.2
        let yx = T.terrainY(x + e, z), yz = T.terrainY(x, z + e)
        return simd_normalize(V3(-(yx - y) / e, 1, -(yz - y) / e))
    }

    private func pine(_ ch: Int, _ b: V3, _ h: Float, _ rg: inout Rng, snowy: Bool) {
        let bark = mesh("bark", ch), cards = mesh(snowy ? "pinesnow" : "pine", ch)
        bark.tube(b - V3(0, 0.4, 0), b + V3(0, h * 0.9, 0), h * 0.026 + 0.05, 0.02, sides: 6, col: white)
        let tiers = 7, nb = 5
        let rot0 = rg.f() * 6.283
        for t in 0..<tiers {
            let ft = Float(t) / Float(tiers - 1)
            let y = h * (0.2 + 0.7 * ft)
            let len = h * (0.3 * (1 - ft) + 0.08)
            let droop: Float = 0.3 + 0.3 * (1 - ft)
            let shadeK: Float = 0.62 + 0.38 * ft
            let col = C4(shadeK, shadeK, shadeK, 1)
            for q in 0..<nb {
                let a = rot0 + Float(t) * 0.9 + Float(q) * 6.2832 / Float(nb)
                let out = V3(cos(a), 0, sin(a)), tan = V3(-sin(a), 0, cos(a))
                let dir = simd_normalize(out * cos(droop) - V3(0, sin(droop), 0))
                cards.card(b + V3(0, y, 0), tan * (len * 0.55), dir * len, simd_normalize(V3(0, 0.8, 0) + out * 0.6), col)
            }
        }
        for q in 0..<2 {
            let a = rot0 + Float(q) * 1.5708
            cards.card(b + V3(0, h * 0.74, 0), V3(cos(a), 0, sin(a)) * (h * 0.1), V3(0, h * 0.3, 0), V3(0, 1, 0), white)
        }
    }

    private func leafy(_ ch: Int, _ b: V3, _ h: Float, _ rg: inout Rng) {
        let bark = mesh("bark", ch), cards = mesh("leaf", ch)
        bark.tube(b - V3(0, 0.4, 0), b + V3(0, h * 0.6, 0), h * 0.035 + 0.06, h * 0.015, sides: 6, col: white)
        for _ in 0..<9 {
            let a = rg.f() * 6.283, rr = sqrt(rg.f()) * h * 0.26
            let mid = b + V3(cos(a) * rr, h * (0.5 + rg.f() * 0.38), sin(a) * rr)
            let sz = h * (0.3 + rg.f() * 0.14)
            let k: Float = 0.7 + 0.3 * rg.f()
            let col = C4(k, k, k, 1)
            let ya = rg.f() * 3.14
            for q in 0..<2 {
                let yy = ya + Float(q) * 1.5708
                cards.card(mid - V3(0, sz * 0.5, 0), V3(cos(yy), 0, sin(yy)) * (sz * 0.5), V3(0, sz, 0), V3(0, 1, 0), col)
            }
        }
    }

    private func palm(_ ch: Int, _ b: V3, _ h: Float, _ rg: inout Rng) {
        let bark = mesh("bark", ch), cards = mesh("frond", ch)
        let lean = rg.f() * 6.283, la = 0.1 + rg.f() * 0.2
        var p = b - V3(0, 0.4, 0)
        let segs = 5
        for i in 0..<segs {
            let f = Float(i + 1) / Float(segs)
            let q = b + V3(cos(lean) * la * h * f * f, h * f, sin(lean) * la * h * f * f)
            bark.tube(p, q, 0.2 - 0.07 * (f - 0.2), 0.2 - 0.07 * f, sides: 6, col: white)
            p = q
        }
        let nfr = 9
        for q in 0..<nfr {
            let a = Float(q) * 6.2832 / Float(nfr) + lean
            let out = V3(cos(a), 0, sin(a)), tan = V3(-sin(a), 0, cos(a))
            let up: Float = q % 2 == 0 ? 0.35 : -0.15
            let dir = simd_normalize(out * cos(up) + V3(0, sin(up), 0))
            let len = h * 0.42
            cards.card(p, tan * (len * 0.4), dir * len, simd_normalize(V3(0, 1, 0) + out * 0.3), white)
        }
    }

    private func cactus(_ ch: Int, _ b: V3, _ h: Float, _ rg: inout Rng) {
        let m = mesh("cactus", ch)
        let r: Float = 0.2 + h * 0.03
        m.tube(b - V3(0, 0.3, 0), b + V3(0, h * 0.9, 0), r, r * 0.95, sides: 8, col: white, wrap: 3)
        m.tube(b + V3(0, h * 0.9, 0), b + V3(0, h, 0), r * 0.95, r * 0.4, sides: 8, col: white, wrap: 3)
        let arms = Int(rg.f() * 2.99)
        for k in 0..<arms {
            let a = rg.f() * 6.283
            let out = V3(cos(a), 0, sin(a))
            let y0 = h * (0.35 + 0.2 * Float(k)), reach = r + 0.55
            let elbow = b + V3(0, y0, 0) + out * reach
            m.tube(b + V3(0, y0 - 0.1, 0), elbow, r * 0.75, r * 0.75, sides: 7, col: white, wrap: 3)
            let top = elbow + V3(0, h * (0.25 + 0.15 * rg.f()), 0)
            m.tube(elbow - V3(0, r * 0.6, 0), top, r * 0.75, r * 0.7, sides: 7, col: white, wrap: 3)
            m.tube(top, top + V3(0, r * 0.5, 0), r * 0.7, r * 0.3, sides: 7, col: white, wrap: 3)
        }
    }

    private func dead(_ ch: Int, _ b: V3, _ h: Float, _ rg: inout Rng) {
        let bark = mesh("bark", ch), cards = mesh("dead", ch)
        let grey = C4(0.6, 0.56, 0.52, 1)
        bark.tube(b - V3(0, 0.4, 0), b + V3(0, h * 0.5, 0), h * 0.03 + 0.04, h * 0.02, sides: 5, col: grey)
        let ya = rg.f() * 3.14
        for q in 0..<3 {
            let yy = ya + Float(q) * 1.047
            cards.card(b + V3(0, h * 0.3, 0), V3(cos(yy), 0, sin(yy)) * (h * 0.4), V3(0, h * 0.75, 0), V3(0, 1, 0), white)
        }
    }

    private func boulder(_ ch: Int, _ mid: V3, _ rad: V3, _ seed: Int) {
        let tint = look.rockTint, cap = look.snowCap, snow = look.groundA
        mesh("rock", ch).lump(mid, rad, seed: seed, bump: 0.2, uvs: max(1, rad.x * 0.8)) { nn in
            let k: Float = 0.82 + 0.18 * rnf(seed, Int(nn.x * 7 + nn.z * 5))
            var c = tint * k
            c.w = 1
            if cap { c = mix4(c, snow, sstep(0.45, 0.7, nn.y)) }
            return c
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
            let ch = Int(s / 160)
            let big = 0.75 + rg.f() * 0.7
            var h: Float = 6
            switch kind {
            case "pine": h = 9 * big; pine(ch, b, h, &rg, snowy: false)
            case "pinesnow": h = 8.5 * big; pine(ch, b, h, &rg, snowy: true)
            case "leafy": h = 6.5 * big; leafy(ch, b, h, &rg)
            case "palm": h = 7 * big; palm(ch, b, h, &rg)
            case "cactus": h = 3.6 * big; cactus(ch, b, h, &rg)
            case "dead": h = 4.5 * big; dead(ch, b, h, &rg)
            default: break
            }
            let nn = slope(q.x, q.z, y)
            mesh("shade", ch).decal(b + nn * 0.1, nn, kind == "cactus" || kind == "dead" ? h * 0.22 : h * 0.34)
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
            boulder(Int(s / 160), V3(q.x, y + rad.y * 0.2, q.z), rad, made * 13 + 3)
            made += 1
        }
        // small plants close to the chute
        made = 0; tries = 0
        while made < look.tuftCount && tries < look.tuftCount * 3 && !look.tufts.isEmpty {
            tries += 1
            let s = rg.f() * L
            let c = T.samp(s)
            let sd: Float = rg.f() < 0.5 ? -1 : 1
            let dist = 1.2 + pow(rg.f(), 1.6) * 26
            let q = c.p + c.right * (sd * (T.halfw(c) + dist))
            let tb = T.terrainBase(q.x, q.z)
            if tb.d < tb.h + 1.0 { continue }
            let y = T.ground(q.x, q.z, Int(s)).y
            let name = look.tufts[Int(rg.f() * Float(look.tufts.count) * 0.999)]
            let sz: Float = (name == "sage" ? 1.1 : 0.7) * (0.7 + rg.f() * 0.7)
            let cards = mesh(name, Int(s / 160))
            let ya = rg.f() * 3.14
            let k: Float = 0.75 + 0.25 * rg.f()
            for i in 0..<2 {
                let yy = ya + Float(i) * 1.5708
                cards.card(V3(q.x, y - 0.05, q.z), V3(cos(yy), 0, sin(yy)) * (sz * 0.6), V3(0, sz, 0), V3(0, 1, 0), C4(k, k, k, 1))
            }
            made += 1
        }
        // boulders lying in the chute, and stones on the islands of the forks
        for (k, rk) in T.rocks.enumerated() {
            let y = T.ground(rk.p.x, rk.p.z, Int(rk.s)).y
            boulder(Int(rk.s / 160), V3(rk.p.x, y + rk.r * 0.3, rk.p.z), V3(rk.r * 1.1, rk.r * 0.95, rk.r * 1.1), k * 29 + 900)
        }
        var s: Float = 0
        var q = 0
        while s < L {
            let c = T.samp(s)
            if c.fk > 0.9 {
                let u0 = c.fs * 0.9 * c.fk + (rnf(q, 5) - 0.5) * 0.8
                let r = 0.35 + rnf(q, 6) * 0.45
                let p = c.p + c.right * u0 + V3(0, T.prof(c, u0) + r * 0.2, 0)
                boulder(Int(s / 160), p, V3(r, r * 0.8, r), q * 17 + 400)
            }
            s += 3.5 + rnf(q, 7) * 3; q += 1
        }
        // one node for each material in each stretch
        let shadeM = SCNMaterial()
        shadeM.lightingModel = .constant
        shadeM.diffuse.contents = Tex.shade()
        shadeM.blendMode = .alpha; shadeM.writesToDepthBuffer = false
        let barkM = photoMat("bark", rough: 0.95), cactusM = photoMat("cactus", rough: 0.8), rockM = photoMat(look.rockTex, rough: 0.9)
        var cardMats: [String: SCNMaterial] = [:]
        for (key, m) in meshes {
            let name = String(key.split(separator: "#").first ?? "")
            var mat: SCNMaterial
            var shadow = true
            switch name {
            case "bark": mat = barkM
            case "cactus": mat = cactusM
            case "rock": mat = rockM
            case "shade": mat = shadeM; shadow = false
            default:
                if let cm = cardMats[name] { mat = cm } else { mat = cardMat(name); cardMats[name] = mat }
                shadow = false
            }
            if let nd = m.node(mat) {
                nd.castsShadow = shadow
                if name == "shade" { nd.renderingOrder = 3 }
                scene.rootNode.addChildNode(nd)
            }
        }
        meshes.removeAll()
    }

    // MARK: gates
    private func gateAt(_ s: Float, _ cloth: UIImage) {
        let c = T.samp(s)
        let H = T.halfw(c)
        let n = SCNNode()
        n.position = V(c.p)
        n.eulerAngles = SCNVector3(0, c.hd, 0)
        let wood = photoMat("bark", rough: 0.9)
        let base = min(T.prof(c, -H), T.prof(c, H)) - 0.6
        let top = max(T.prof(c, -H), T.prof(c, H)) + 3.4
        let span = H + 0.7
        for sd: Float in [-1, 1] {
            let post = SCNCylinder(radius: 0.2, height: CGFloat(top - base))
            post.firstMaterial = wood
            let pn = SCNNode(geometry: post)
            pn.position = SCNVector3(sd * span, (top + base) / 2, 0)
            n.addChildNode(pn)
        }
        let bar = SCNBox(width: CGFloat(span * 2 + 0.6), height: 0.22, length: 0.22, chamferRadius: 0.04)
        bar.firstMaterial = wood
        let bn = SCNNode(geometry: bar); bn.position = SCNVector3(0, top - 0.1, 0); n.addChildNode(bn)
        let cm = SCNMaterial()
        cm.lightingModel = .physicallyBased
        cm.diffuse.contents = cloth
        cm.roughness.contents = 0.8; cm.metalness.contents = 0
        cm.isDoubleSided = true
        let ban = SCNPlane(width: CGFloat(span * 2 - 0.3), height: 1.1)
        ban.firstMaterial = cm
        let cn = SCNNode(geometry: ban); cn.position = SCNVector3(0, top - 0.85, 0); n.addChildNode(cn)
        scene.rootNode.addChildNode(n)
    }

    private func buildItems() {
        gateAt(T.startS + 3, Tex.banner(false, rgb(46, 150, 90)))
        for g in T.gates { gateAt(g, Tex.banner(false, rgb(232, 120, 40))) }
        gateAt(T.finishS, Tex.banner(true, .white))
    }

    // MARK: sky, light and camera
    private func buildSky() {
        var sky: Any = look.fog
        if let im = Tex.file("sky_" + look.sky) { sky = im }
        scene.background.contents = sky
        scene.lightingEnvironment.contents = sky
        scene.lightingEnvironment.intensity = look.env
        scene.fogColor = look.fog
        scene.fogStartDistance = 45
        scene.fogEndDistance = look.fogEnd
        scene.fogDensityExponent = 1.4
        let l = SCNLight()
        l.type = .directional
        l.color = look.sun
        l.intensity = look.sunI
        l.castsShadow = true
        l.shadowMode = .forward
        l.shadowSampleCount = 8
        l.shadowRadius = 3
        l.shadowColor = UIColor(red: 0.03, green: 0.05, blue: 0.14, alpha: 0.55)
        l.shadowMapSize = CGSize(width: 2048, height: 2048)
        l.automaticallyAdjustsShadowProjection = true
        l.shadowCascadeCount = 3
        l.maximumShadowDistance = 110
        l.shadowCascadeSplittingFactor = 0.25
        sun.light = l
        sun.eulerAngles = SCNVector3(-0.85, 0.9, 0)
        scene.rootNode.addChildNode(sun)
        let amb = SCNLight()
        amb.type = .ambient
        amb.color = look.fog
        amb.intensity = 120
        let an = SCNNode(); an.light = amb; scene.rootNode.addChildNode(an)
        let camera = SCNCamera()
        camera.fieldOfView = 68
        camera.zNear = 0.25
        camera.zFar = 4000
        camera.wantsHDR = true
        camera.bloomIntensity = 0.3
        camera.bloomThreshold = 1.2
        camera.bloomBlurRadius = 12
        camera.vignettingIntensity = 0.3
        camera.vignettingPower = 0.7
        camera.contrast = 0.08
        camera.wantsExposureAdaptation = false
        if ProcessInfo.processInfo.physicalMemory > 3_500_000_000 {
            camera.screenSpaceAmbientOcclusionIntensity = 0.7
            camera.screenSpaceAmbientOcclusionRadius = 0.8
        }
        cam.camera = camera
    }

    // MARK: spray
    private func trail(_ life: CGFloat, _ size: CGFloat, _ vel: CGFloat, _ spread: CGFloat, _ color: UIColor) -> SCNParticleSystem {
        let ps = SCNParticleSystem()
        ps.particleImage = Tex.dot()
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
        trailN.addParticleSystem(ps)
        return ps
    }

    private func buildFX() {
        scene.rootNode.addChildNode(trailN)
        spray = trail(0.7, 0.22, 2.4, 50, look.spray)
        chips = trail(0.5, 0.1, 5, 70, look.spray)
    }

    /// A burst where the blob flies off the chute.
    func puff(at p: V3) {
        let n = SCNNode(); n.position = SCNVector3(p.x, p.y + 0.4, p.z)
        let ps = SCNParticleSystem()
        ps.particleImage = Tex.dot()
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

    /// Streamers over the finish line.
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
            ps.emitterShape = SCNBox(width: CGFloat(T.halfw(c) * 2), height: 0.1, length: 0.5, chamferRadius: 0); ps.birthLocation = .volume
            ps.blendMode = .alpha
            n.addParticleSystem(ps)
        }
        n.eulerAngles = SCNVector3(0, c.hd, 0)
        scene.rootNode.addChildNode(n)
    }

    /// Drops the costliest effects when the phone cannot hold its frame rate.
    func setQuality(_ q: Int) {
        guard let c = cam.camera else { return }
        if q >= 1 { c.screenSpaceAmbientOcclusionIntensity = 0 }
        if q >= 2, let l = sun.light { l.shadowMapSize = CGSize(width: 1024, height: 1024); l.shadowSampleCount = 4; l.shadowCascadeCount = 2 }
    }

    // MARK: each frame
    func update(_ g: Game, _ dt: Float, title: Bool) {
        tSec += dt
        for m in waterMats { m.normal.contentsTransform = SCNMatrix4MakeTranslation(0, -tSec * 1.6, 0) }
        // the blob sits on the surface and leans with it
        blob.root.simdPosition = g.p
        blob.root.simdOrientation = simd_quatf(from: V3(0, 1, 0), to: g.n)
        let wiping = g.mode == .wipe
        if wiping { blob.tumble(dt) }
        let grow: Float = g.spawnT > 0 ? max(0.05, 1 - g.spawnT / 0.45) : 1
        blob.update(dt, vx: g.v.x, vy: g.v.y, vz: g.v.z, air: false, scale: grow, fast: g.speed > 14)
        // spray thrown up behind
        trailN.simdPosition = g.p + V3(0, 0.1, 0)
        let moving = (g.mode == .play || g.mode == .clear) && g.speed > 2
        var rate = moving ? min(260, g.speed * 7) : 0
        if g.braking && moving { rate = min(500, rate * 2.5 + 80) }
        if g.inPatch && moving { rate = 500 }
        spray.birthRate = CGFloat(rate)
        chips.birthRate = g.scrape > 0 && moving ? 350 : 0
        follow(g, dt, title: title)
    }

    private func follow(_ g: Game, _ dt: Float, title: Bool) {
        camSp += (g.speed - camSp) * min(1, dt * 2)
        let back: Float = (title ? 15 : 7.4) + camSp * 0.07
        let up: Float = title ? 7.5 : 2.3
        let c = T.samp(max(0, g.s - back))
        let H = T.halfw(c)
        let ub = clampf(g.u * 0.6, -(H - 1.3), H - 1.3)
        let want = c.p + c.right * ub + V3(0, T.prof(c, ub) + up, 0)
        let la = T.samp(g.s + 14)
        let ahead = la.p + la.right * clampf(g.u * 0.5, -3, 3) + V3(0, 1.0, 0)
        let aim = (g.p + V3(0, 0.9, 0)) * 0.4 + ahead * 0.6
        if !camInit { camPos = want; camAim = aim; camInit = true }
        camPos += (want - camPos) * min(1, dt * 7)
        camAim += (aim - camAim) * min(1, dt * 9)
        let here = T.samp(g.s)
        camRoll += (clampf(here.k * camSp * 0.22, -0.13, 0.13) - camRoll) * min(1, dt * 3)
        cam.simdPosition = camPos
        let upv = simd_normalize(V3(0, 1, 0) + here.right * camRoll)
        cam.look(at: V(camAim), up: V(upv), localFront: SCNVector3(0, 0, -1))
        cam.camera?.fieldOfView = CGFloat(66 + min(16, camSp * 0.5))
    }
}
