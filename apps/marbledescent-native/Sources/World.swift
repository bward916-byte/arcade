import SceneKit
import UIKit
import simd

// Builds the 3D scene for a course and animates its moving parts.
final class Mesh {
    var v: [SCNVector3] = []
    var n: [SCNVector3] = []
    var t: [CGPoint] = []
    var idx: [Int32] = []

    /// rows[r][c] positions; uv[r][c]; hint gives the side the surface faces.
    func grid(_ rows: [[SIMD3<Float>]], _ uv: [[CGPoint]], _ hint: (Int, Int) -> SIMD3<Float>) {
        let R = rows.count
        guard R >= 2, let C = rows.first?.count, C >= 2 else { return }
        let base = Int32(v.count)
        var acc = [SIMD3<Float>](repeating: .zero, count: R * C)
        var tris: [(Int, Int, Int)] = []
        for r in 0..<(R - 1) {
            for c in 0..<(C - 1) {
                let a = r * C + c, b = r * C + c + 1, d = (r + 1) * C + c, e = (r + 1) * C + c + 1
                let pa = rows[r][c], pb = rows[r][c + 1], pd = rows[r + 1][c], pe = rows[r + 1][c + 1]
                var fn = simd_cross(pb - pa, pd - pa)
                if simd_length(fn) < 1e-9 { fn = simd_cross(pe - pb, pd - pb) }
                let hv = hint(r, c)
                if simd_dot(fn, hv) < 0 { tris.append((a, d, b)); tris.append((b, d, e)); fn = -fn }
                else { tris.append((a, b, d)); tris.append((b, e, d)) }
                let l = simd_length(fn); if l > 1e-9 { fn /= l }
                for k in [a, b, d, e] { acc[k] += fn }
            }
        }
        for r in 0..<R {
            for c in 0..<C {
                let p = rows[r][c]; v.append(SCNVector3(p.x, p.y, p.z))
                var nn = acc[r * C + c]; let l = simd_length(nn); nn = l > 1e-9 ? nn / l : SIMD3<Float>(0, 1, 0)
                n.append(SCNVector3(nn.x, nn.y, nn.z))
                t.append(uv[r][c])
            }
        }
        for tr in tris { idx.append(base + Int32(tr.0)); idx.append(base + Int32(tr.1)); idx.append(base + Int32(tr.2)) }
    }

    func node(_ m: SCNMaterial) -> SCNNode? {
        if idx.isEmpty { return nil }
        let g = SCNGeometry(sources: [SCNGeometrySource(vertices: v), SCNGeometrySource(normals: n), SCNGeometrySource(textureCoordinates: t)],
                            elements: [SCNGeometryElement(indices: idx, primitiveType: .triangles)])
        g.firstMaterial = m
        return SCNNode(geometry: g)
    }
}

@inline(__always) func V(_ p: SIMD3<Float>) -> SCNVector3 { return SCNVector3(p.x, p.y, p.z) }
@inline(__always) func rnf(_ k: Int, _ s: Int = 0) -> Float { let x = sin(Double(k) * 12.9898 + Double(s) * 78.233) * 43758.5453; return Float(x - floor(x)) }

final class World {
    let scene = SCNScene()
    let C: Course
    let th: Theme
    let key: String
    let cam = SCNNode()
    let sun = SCNNode()
    let blob = Blob()
    let fx = SCNNode()

    private var waterMats: [(SCNMaterial, Float, Float)] = []
    private var fallMats: [SCNMaterial] = []
    private var scrollMats: [(SCNMaterial, Float, Float)] = []
    private var powNodes: [(Pow, SCNNode)] = []
    private var hamNodes: [(Ham, SCNNode)] = []
    private var acidNodes: [(Zone, SCNNode)] = []
    private var crumbleNodes: [Int: SCNNode] = [:]
    private var checkMats: [SCNMaterial] = []
    private var spinners: [(SCNNode, Float)] = []
    private var goalMat = SCNMaterial()

    // blob effects
    private let trailN = SCNNode()
    private let sparkN = SCNNode()
    private var dust = SCNParticleSystem()
    private var spray = SCNParticleSystem()
    private var sparkle = SCNParticleSystem()
    private var rings: [(SCNNode, Float)] = []
    private var ringT: Float = 0
    private var ringK = 0

    // terrain heightfield
    private var tg: [Float] = []
    private var tx0: Float = 0, tz0: Float = 0, tst: Float = 1.25
    private var tnx = 0, tnz = 0

    private var camYaw: Float = 0
    var yaw: Float { return camYaw }
    private var camT = SIMD3<Float>(0, 0, 0)
    private var camInit = false
    private var camSp: Float = 0
    private var camSteep: Float = 0
    private var shownCi = -2
    private var tSec: Float = 0

    init(_ C: Course) {
        self.C = C
        let k0 = C.def.theme
        key = k0
        th = THEMES[k0] ?? THEMES["meadow"]!
        scene.rootNode.addChildNode(fx)
        buildTerrain()
        buildTrack()
        buildWater()
        buildItems()
        buildProps()
        buildTufts()
        buildVerge()
        buildLife()
        buildSky()
        scene.rootNode.addChildNode(blob.root)
        buildFX()
    }

    // MARK: terrain
    func terrainY(_ x: Float, _ z: Float) -> Float {
        if tnx < 2 { return -50 }
        let fx = max(0, min(Float(tnx - 1) - 0.001, (x - tx0) / tst)), fz = max(0, min(Float(tnz - 1) - 0.001, (z - tz0) / tst))
        let i = Int(fx), j = Int(fz), u = fx - Float(i), w = fz - Float(j)
        let a = tg[j * tnx + i], b = tg[j * tnx + i + 1], c = tg[(j + 1) * tnx + i], d = tg[(j + 1) * tnx + i + 1]
        return (a * (1 - u) + b * u) * (1 - w) + (c * (1 - u) + d * u) * w
    }

    private func nearestCoarse(_ x: Float, _ z: Float) -> (Int, Float) {
        var best = 0, bd: Float = 1e18
        var i = 0
        while i < C.S.count { let c = C.S[i], dx = c.x - x, dz = c.z - z, d = dx * dx + dz * dz; if d < bd { bd = d; best = i }; i += 3 }
        return (best, sqrt(bd))
    }

    private func buildTerrain() {
        var x0: Float = 1e9, x1: Float = -1e9, z0: Float = 1e9, z1: Float = -1e9
        for c in C.S { x0 = min(x0, c.x); x1 = max(x1, c.x); z0 = min(z0, c.z); z1 = max(z1, c.z) }
        let M: Float = 46
        tx0 = x0 - M; tz0 = z0 - M
        tnx = Int((x1 - x0 + 2 * M) / tst) + 2; tnz = Int((z1 - z0 + 2 * M) / tst) + 2
        tg = [Float](repeating: 0, count: tnx * tnz)
        var liq = [Float](repeating: 0, count: tnx * tnz)
        for j in 0..<tnz {
            for i in 0..<tnx {
                let x = tx0 + Float(i) * tst, z = tz0 + Float(j) * tst
                // the land hugs the track: a bank just under each edge, sloping to rolling ground, sinking to the valley far away
                let noise = sin(x * 0.21) * sin(z * 0.17) * 1.3 + sin(x * 0.07 + z * 0.05) * 1.6 + sin(x * 0.5 + z * 0.43) * 0.3
                func sm(_ v: Float) -> Float { let t = max(0, min(1, v)); return t * t * (3 - 2 * t) }
                func land(_ c: Sample, _ d: Float) -> Float {
                    let e = d - (c.w / 2 + SHO)
                    return c.y - 0.75 - 2.45 * sm((e - 0.4) / 3) - 5.5 * sm((e - 7) / 16) + noise * 0.6 * sm((e - 2) / 6)
                }
                var k = 0, bd: Float = 1e18, low: Float = 1e9, lowY: Float = 1e9
                var q = 0
                while q < C.S.count {
                    let c = C.S[q], dx = c.x - x, dz = c.z - z, d2 = dx * dx + dz * dz
                    if d2 < bd { bd = d2; k = q }
                    let reach = c.w / 2 + SHO + 6
                    if d2 < reach * reach { let v = land(c, sqrt(d2)); if v < low { low = v; lowY = c.y } }
                    q += 3
                }
                let c = C.S[k]
                let h = min(low, land(c, sqrt(bd)))
                tg[j * tnx + i] = h
                // below a plunge the pool level belongs to the lower ground, not the clifftop
                liq[j * tnx + i] = min(c.y, lowY) - 9 + th.liquidUp
            }
        }
        // valley floor mesh
        let mesh = Mesh(), lmesh = Mesh()
        var rows: [[SIMD3<Float>]] = [], uvs: [[CGPoint]] = [], lrows: [[SIMD3<Float>]] = []
        for j in 0..<tnz {
            var r: [SIMD3<Float>] = [], u: [CGPoint] = [], lr: [SIMD3<Float>] = []
            for i in 0..<tnx {
                let x = tx0 + Float(i) * tst, z = tz0 + Float(j) * tst
                r.append(SIMD3<Float>(x, tg[j * tnx + i], z)); u.append(CGPoint(x: CGFloat(x * 0.12), y: CGFloat(z * 0.12)))
                lr.append(SIMD3<Float>(x, liq[j * tnx + i], z))
            }
            rows.append(r); uvs.append(u); lrows.append(lr)
        }
        mesh.grid(rows, uvs) { _, _ in SIMD3<Float>(0, 1, 0) }
        // steep ground becomes bare rock, textured along the face rather than smeared from above
        let cm = Mesh()
        for j in 0..<(tnz - 1) {
            for i in 0..<(tnx - 1) {
                let a = rows[j][i], b = rows[j][i + 1], d = rows[j + 1][i], e = rows[j + 1][i + 1]
                let lo = min(min(a.y, b.y), min(d.y, e.y)), hi = max(max(a.y, b.y), max(d.y, e.y))
                if hi - lo < tst * 1.15 { continue }
                var nrm = simd_cross(d - a, b - a)
                if nrm.y < 0 { nrm = -nrm }
                let l = simd_length(nrm); if l < 1e-6 { continue }
                nrm /= l
                let o = nrm * 0.07, alongX = abs(nrm.x) < abs(nrm.z)
                func fuv(_ p: SIMD3<Float>) -> CGPoint { return CGPoint(x: CGFloat((alongX ? p.x : p.z) * 0.16), y: CGFloat(p.y * 0.16)) }
                cm.grid([[a + o, b + o], [d + o, e + o]], [[fuv(a), fuv(b)], [fuv(d), fuv(e)]]) { _, _ in nrm }
            }
        }
        if let n = cm.node(Tex.ground(th.texCliff, tint: th.cliff, rough: 0.95, tiles: 1, relief: 1.5)) { scene.rootNode.addChildNode(n) }
        let kind: String = key == "ice" ? "snow" : key == "desert" ? "sand" : key == "factory" ? "metal" : key == "lava" ? "basalt" : key == "space" ? "tech" : key == "void" ? "crystal" : key == "storm" ? "slate" : key == "toxic" ? "stone" : "grass"
        _ = kind
        let fm = Tex.ground(th.texFloor, tint: th.floor, rough: key == "ice" ? 0.6 : 0.95, tiles: 2)
        if let n = mesh.node(fm) { scene.rootNode.addChildNode(n) }
        lmesh.grid(lrows, uvs) { _, _ in SIMD3<Float>(0, 1, 0) }
        let lm = pbr(th.liquid, rough: th.liquidGlow > 0 ? 0.35 : 0.06)
        if th.liquidGlow > 0 { lm.emission.contents = th.liquid; lm.emission.intensity = th.liquidGlow }
        else { lm.transparency = 0.86; lm.normal.contents = Tex.waterNormal(); lm.normal.wrapS = .repeat; lm.normal.wrapT = .repeat; lm.normal.intensity = 0.6 }
        lm.writesToDepthBuffer = th.liquidGlow > 0
        if let n = lmesh.node(lm) { n.renderingOrder = 5; scene.rootNode.addChildNode(n) }
        waterMats.append((lm, 0.02, 0.03))
    }

    // MARK: track
    private func kind(_ c: Sample, _ i: Int) -> String? {
        if c.tube >= 0 { return nil }
        if Float(i) * DS >= C.goalS { return "goal" }
        if c.surf == .crumble { return "crumble" }
        if c.river { return "riverbed" }
        if c.water { return "stream" }
        if c.hz >= 0 { return "acidbed" }
        if c.surf == .ice { return "ice" }
        if c.surf == .conv { return c.flowS != 0 ? "side" : "conv" }
        if c.surf == .boost { return "boost" }
        if c.prof == 1 { return "pipe" }
        return "top"
    }

    private func cols(_ c: Sample) -> [Float] {
        let hw = c.w / 2
        var u: [Float] = [-(hw + SHO), -(hw + SHO * 0.72), -(hw + SHO * 0.38), -hw]
        for k in 1..<8 { u.append(-hw + c.w * Float(k) / 8) }
        u += [hw, hw + SHO * 0.38, hw + SHO * 0.72, hw + SHO]
        return u
    }
    private func hAt(_ c: Sample, _ u: Float) -> Float {
        let hw = c.w / 2, au = abs(u)
        if au <= hw { return c.y + C.prof(c, au) - (c.river ? 0.12 : 0) }
        let e = min(1, (au - hw) / SHO)
        return c.y + C.prof(c, hw) - SHO * (1 - sqrt(max(0, 1 - e * e)))
    }
    private func pt(_ c: Sample, _ u: Float, _ y: Float) -> SIMD3<Float> { let f = frameOf(c); return SIMD3<Float>(c.x + f.r0 * u, y, c.z + f.r1 * u) }

    private func material(_ k: String) -> SCNMaterial {
        let topKind: String = key == "ice" ? "snow" : key == "desert" ? "sand" : key == "factory" ? "metal" : key == "lava" ? "basalt" : key == "space" ? "tech" : key == "void" ? "crystal" : key == "storm" ? "slate" : key == "toxic" ? "stone" : "grass"
        switch k {
        case "ice": let m = Tex.ground("ice", tint: rgb(170, 210, 232), rough: 0.04, tiles: 0.5, relief: 0.35); m.metalness.contents = 0.2; return m
        case "conv", "side":
            let m = pbr(Tex.stripes(rgb(36, 38, 46), rgb(255, 190, 60), chevron: false), rough: 0.55)
            scrollMats.append((m, 0, k == "conv" ? -0.6 : 0.6)); return m
        case "boost":
            let m = pbr(Tex.stripes(rgb(60, 40, 10), rgb(255, 214, 60), chevron: true), rough: 0.4)
            m.emission.contents = Tex.stripes(UIColor.black, rgb(255, 170, 30), chevron: true); m.emission.intensity = 1.2
            scrollMats.append((m, 0, 1.2)); return m
        case "pipe": return Tex.ground("planks", tint: rgb(150, 110, 70), rough: 0.75, tiles: 0.5)
        case "riverbed", "stream": return Tex.ground("bed", tint: rgb(110, 118, 116), rough: 0.22, tiles: 0.5)
        case "crumble": return pbr(Tex.surface("crumble", rgb(196, 160, 120), rgb(160, 120, 90), "stone"), rough: 0.9)
        case "acidbed": return pbr(Tex.surface("acb", rgb(60, 50, 60), rgb(90, 70, 90), "stone"), rough: 0.6)
        case "goal": let m = pbr(Tex.stripes(rgb(236, 232, 220), rgb(60, 56, 52), chevron: false), rough: 0.8); goalMat = m; return m
        default: _ = topKind; return Tex.ground(th.texTop, tint: th.top, rough: 0.9, tiles: 0.5)
        }
    }

    private func buildTrack() {
        var mats: [String: SCNMaterial] = [:]
        var meshes: [String: Mesh] = [:]
        func mesh(_ k: String) -> Mesh { if let m = meshes[k] { return m }; let m = Mesh(); meshes[k] = m; mats[k] = material(k); return m }
        let S = C.S
        // group consecutive samples by kind
        var i = 0
        while i < S.count {
            guard let k = kind(S[i], i) else { i += 1; continue }
            var j = i
            while j + 1 < S.count, kind(S[j + 1], j + 1) == k, !(k == "crumble" && Int(floor(Float(j + 1) * DS)) != Int(floor(Float(i) * DS))) { j += 1 }
            let end = min(S.count - 1, j + 1)
            var rows: [[SIMD3<Float>]] = [], uvs: [[CGPoint]] = []
            let sideways = k == "side"
            for r in i...end {
                let c = S[r]; if kind(c, r) == nil && r != i { break }
                var row: [SIMD3<Float>] = [], uv: [CGPoint] = []
                for u in cols(c) {
                    row.append(pt(c, u, hAt(c, u)))
                    let s = Float(r) * DS
                    uv.append(sideways ? CGPoint(x: CGFloat(s * 0.5), y: CGFloat(u * 0.5)) : CGPoint(x: CGFloat(u * 0.5), y: CGFloat(-s * 0.5)))
                }
                rows.append(row); uvs.append(uv)
            }
            if k == "crumble" {
                let m = Mesh()
                m.grid(rows, uvs) { _, _ in SIMD3<Float>(0, 1, 0) }
                let under = rows.map { row in row.map { p in SIMD3<Float>(p.x, p.y - 0.45, p.z) } }
                m.grid(under, uvs) { _, _ in SIMD3<Float>(0, -1, 0) }
                if mats["crumble"] == nil { mats["crumble"] = material("crumble") }
                if let n = m.node(mats["crumble"]!) { n.castsShadow = true; scene.rootNode.addChildNode(n); crumbleNodes[Int(floor(Float(i) * DS))] = n }
            } else {
                mesh(k).grid(rows, uvs) { _, _ in SIMD3<Float>(0, 1, 0) }
                buildCliffs(i, end)
            }
            // caps where the track stops (gaps, tubes, lifts, movers)
            if i > 0 && kind(S[i - 1], i - 1) == nil { cap(i, back: true) }
            if j + 1 < S.count && kind(S[j + 1], j + 1) == nil { cap(j, back: false) }
            i = j + 1
        }
        for (k, m) in meshes { if let n = m.node(mats[k]!) { scene.rootNode.addChildNode(n) } }
    }

    private var cliffMesh = Mesh()
    private var cliffMat: SCNMaterial? = nil
    private func buildCliffs(_ a: Int, _ b: Int) {
        if cliffMat == nil {
            let m = Tex.ground(th.texCliff, tint: th.cliff, rough: 0.95, tiles: 0.7, relief: 1.4)
            cliffMat = m
            let holder = SCNNode(); holder.name = "cliffs"; scene.rootNode.addChildNode(holder)
        }
        let S = C.S
        for sd: Float in [-1, 1] {
            var rows: [[SIMD3<Float>]] = [], uvs: [[CGPoint]] = []
            for r in a...b {
                let c = S[r], f = frameOf(c), hw = c.w / 2, top = hAt(c, sd * (hw + SHO))
                var row: [SIMD3<Float>] = [], uv: [CGPoint] = []
                let base = SIMD3<Float>(c.x + f.r0 * sd * (hw + SHO), 0, c.z + f.r1 * sd * (hw + SHO))
                let ty = terrainY(base.x + f.r0 * sd * 1.2, base.z + f.r1 * sd * 1.2) - 1.2
                let fr: [Float] = [0, 0.1, 0.3, 0.55, 0.8, 1]
                let out: [Float] = [0, 0.18, 0.32, 0.55, 0.8, 1.3]
                for (q, k) in fr.enumerated() {
                    let jit = q == 0 ? 0 : (rnf(r / 3 + q * 31, Int(sd) + 3) - 0.5) * 0.45
                    let o = out[q] + jit + (q > 0 ? sin(Float(r) * 0.35 + Float(q)) * 0.2 : 0)
                    let y = top + (ty - top) * k
                    row.append(SIMD3<Float>(base.x + f.r0 * sd * o, y, base.z + f.r1 * sd * o))
                    uv.append(CGPoint(x: CGFloat(Float(r) * DS * 0.35), y: CGFloat(-y * 0.35)))
                }
                rows.append(row); uvs.append(uv)
            }
            let outw = { (r: Int, _: Int) -> SIMD3<Float> in let f = frameOf(S[a + min(r, b - a)]); return SIMD3<Float>(f.r0 * sd, 0, f.r1 * sd) }
            cliffMesh.grid(rows, uvs, outw)
        }
    }

    private func cap(_ i: Int, back: Bool) {
        let c = C.S[i], f = frameOf(c)
        var top: [SIMD3<Float>] = [], bot: [SIMD3<Float>] = [], ut: [CGPoint] = [], ub: [CGPoint] = []
        for u in cols(c) {
            let p = pt(c, u, hAt(c, u)); top.append(p)
            let ty = terrainY(p.x, p.z) - 1
            bot.append(SIMD3<Float>(p.x, ty, p.z))
            ut.append(CGPoint(x: CGFloat(u * 0.35), y: CGFloat(-p.y * 0.35))); ub.append(CGPoint(x: CGFloat(u * 0.35), y: CGFloat(-ty * 0.35)))
        }
        let h = back ? SIMD3<Float>(-f.t0, 0, -f.t1) : SIMD3<Float>(f.t0, 0, f.t1)
        cliffMesh.grid([top, bot], [ut, ub]) { _, _ in h }
    }

    // MARK: water and waterfalls
    private func waterMat(_ scroll: (Float, Float)) -> SCNMaterial {
        let m = SCNMaterial()
        m.lightingModel = .physicallyBased
        m.diffuse.contents = Tex.mix(th.water, .black, 0.25)
        m.roughness.contents = 0.04
        m.metalness.contents = 0.0
        m.transparency = 0.72
        m.fresnelExponent = 3
        m.normal.contents = Tex.waterNormal(); m.normal.wrapS = .repeat; m.normal.wrapT = .repeat; m.normal.intensity = 1.0
        m.normal.mipFilter = .linear
        if key == "toxic" || key == "lava" || key == "void" || key == "space" { m.emission.contents = th.water; m.emission.intensity = 0.5 }
        m.writesToDepthBuffer = false
        waterMats.append((m, scroll.0, scroll.1))
        return m
    }

    /// White streaks racing down in front of the falling water.
    private func fallFoamMat() -> SCNMaterial {
        let m = SCNMaterial()
        m.lightingModel = .constant
        m.diffuse.contents = Tex.file("fall", "png") ?? Tex.streaks()
        m.diffuse.wrapS = .repeat; m.diffuse.wrapT = .repeat; m.diffuse.mipFilter = .linear
        m.transparency = 0.9
        m.isDoubleSided = true
        m.writesToDepthBuffer = false
        m.blendMode = .alpha
        scrollMats.append((m, 0, 2.6))
        return m
    }

    private func fallMat() -> SCNMaterial {
        let m = SCNMaterial()
        m.lightingModel = .physicallyBased
        m.diffuse.contents = Tex.mix(th.water, .white, 0.45)
        m.transparency = 0.78
        m.normal.contents = Tex.waterNormal(); m.normal.wrapS = .repeat; m.normal.wrapT = .repeat; m.normal.intensity = 0.8
        m.emission.contents = key == "lava" ? th.water : UIColor.black
        m.roughness.contents = 0.08
        m.isDoubleSided = true
        m.writesToDepthBuffer = false
        m.blendMode = .alpha
        fallMats.append(m)
        return m
    }

    private func particles(_ at: SCNVector3, w: Float, color: UIColor, rate: CGFloat, life: CGFloat, size: CGFloat, up: CGFloat, grow: Bool) {
        let ps = SCNParticleSystem()
        ps.particleImage = Tex.dot()
        ps.birthRate = rate
        ps.particleLifeSpan = life
        ps.particleLifeSpanVariation = life * 0.4
        ps.particleSize = size
        ps.particleSizeVariation = size * 0.5
        ps.particleColor = color
        ps.particleVelocity = up
        ps.particleVelocityVariation = up * 0.6
        ps.spreadingAngle = 50
        ps.emitterShape = SCNBox(width: CGFloat(w), height: 0.2, length: 0.6, chamferRadius: 0)
        ps.birthLocation = .volume
        ps.acceleration = SCNVector3(0, -0.6, 0)
        ps.blendMode = .alpha
        ps.isAffectedByGravity = false
        if grow {
            let anim = CAKeyframeAnimation(); anim.values = [0.4, 1.6]; anim.keyTimes = [0, 1]
            ps.propertyControllers = [.size: SCNParticlePropertyController(animation: anim)]
        }
        let op = CAKeyframeAnimation(); op.values = [0.0, 1.0, 0.0]; op.keyTimes = [0, 0.2, 1]
        var pc = ps.propertyControllers ?? [:]; pc[.opacity] = SCNParticlePropertyController(animation: op); ps.propertyControllers = pc
        let n = SCNNode(); n.position = at; n.addParticleSystem(ps)
        fx.addChildNode(n)
    }

    /// A sheet of falling water from a lip (left to right edge points) down by drop, bowing outward.
    private func waterfall(_ lip: [SIMD3<Float>], out: SIMD3<Float>, drop: [Float], s: Float) {
        guard lip.count >= 2 else { return }
        var rows: [[SIMD3<Float>]] = [], uvs: [[CGPoint]] = []
        for (r, p) in lip.enumerated() {
            var row: [SIMD3<Float>] = [], uv: [CGPoint] = []
            for q in 0...8 {
                let k = Float(q) / 8, o = 0.03 + 0.8 * sqrt(k)   // the sheet falls just behind anything riding over it
                row.append(p + out * o + SIMD3<Float>(0, -drop[r] * k, 0))
                uv.append(CGPoint(x: CGFloat(Float(r) * 0.25), y: CGFloat(-drop[r] * k * 0.35)))
            }
            rows.append(row); uvs.append(uv)
        }
        let m = Mesh(); m.grid(rows, uvs) { _, _ in out }
        if let n = m.node(fallMat()) { n.renderingOrder = 10; n.castsShadow = false; scene.rootNode.addChildNode(n) }
        let on = simd_normalize(out) * 0.1
        let m2 = Mesh(); m2.grid(rows.map { row in row.map { q in q + on } }, uvs) { _, _ in out }
        if let n = m2.node(fallFoamMat()) { n.renderingOrder = 11; n.castsShadow = false; scene.rootNode.addChildNode(n) }
        // mist and splash where it lands, and a frothy lip
        let mid = lip[lip.count / 2] + out * 0.83 + SIMD3<Float>(0, -drop[lip.count / 2], 0)
        let w = simd_length(lip[lip.count - 1] - lip[0]) + 0.6
        let mistC: UIColor = th.liquidGlow > 0 ? th.water.withAlphaComponent(0.35) : UIColor(white: 1, alpha: 0.4)
        let big = CGFloat(min(3.5, 1 + drop[lip.count / 2] / 7))
        particles(V(mid + SIMD3<Float>(0, 0.4, 0)), w: w, color: mistC, rate: 40 * big, life: 1.6 + 0.5 * big, size: 0.9 + 0.5 * big, up: 1.2 + 0.5 * big, grow: true)
        particles(V(mid + SIMD3<Float>(0, 0.2, 0)), w: w, color: UIColor(white: 1, alpha: 0.8), rate: 50 * big, life: 0.7, size: 0.12, up: 3.2 + big, grow: false)
        let lipC = lip[lip.count / 2] + out * 0.12
        particles(V(lipC), w: w * 0.9, color: UIColor(white: 1, alpha: 0.55), rate: 20, life: 0.5, size: 0.15, up: 0.8, grow: false)
        let pool = SCNNode(geometry: SCNCylinder(radius: CGFloat(w * 0.55), height: 0.02))
        let pm = SCNMaterial(); pm.lightingModel = .constant
        pm.diffuse.contents = Tex.foam(); pm.diffuse.wrapS = .repeat; pm.diffuse.wrapT = .repeat
        pm.diffuse.contentsTransform = SCNMatrix4MakeScale(2, 2, 1); pm.diffuse.mipFilter = .linear
        pm.blendMode = .alpha; pm.writesToDepthBuffer = false
        pool.geometry?.firstMaterial = pm
        pool.position = V(mid + SIMD3<Float>(0, 0.05, 0))
        scene.rootNode.addChildNode(pool)
        spinners.append((pool, 0))
    }

    private func buildWater() {
        let S = C.S
        for zn in C.zones where zn.type == "river" || zn.type == "stream" {
            let a = C.idx(zn.s0), b = C.idx(zn.s1)
            if b <= a { continue }
            var rows: [[SIMD3<Float>]] = [], uvs: [[CGPoint]] = []
            for r in a...b {
                let c = S[r], hw = c.w / 2 + SHO + (zn.type == "river" ? 0.25 : -SHO + 0.05)
                var row: [SIMD3<Float>] = [], uv: [CGPoint] = []
                for q in 0...6 {
                    let u = -hw + 2 * hw * Float(q) / 6
                    let y = zn.type == "river" ? c.y - 0.03 : hAt(c, u) + 0.05
                    row.append(pt(c, u, y))
                    uv.append(CGPoint(x: CGFloat(u * 0.3), y: CGFloat(Float(r) * DS * 0.3)))
                }
                rows.append(row); uvs.append(uv)
            }
            let m = Mesh(); m.grid(rows, uvs) { _, _ in SIMD3<Float>(0, 1, 0) }
            let mat = waterMat(zn.type == "river" ? (-0.35 * zn.dir, 0) : (0, -0.5))
            if let n = m.node(mat) { n.renderingOrder = 6; scene.rootNode.addChildNode(n) }
            let fm = Mesh(); fm.grid(rows.map { row in row.map { q in q + SIMD3<Float>(0, 0.012, 0) } }, uvs) { _, _ in SIMD3<Float>(0, 1, 0) }
            let foam = SCNMaterial()
            foam.lightingModel = .constant
            foam.diffuse.contents = Tex.foam(); foam.diffuse.wrapS = .repeat; foam.diffuse.wrapT = .repeat
            foam.transparency = 0.6; foam.isDoubleSided = true; foam.diffuse.mipFilter = .linear
            foam.blendMode = .alpha; foam.writesToDepthBuffer = false
            scrollMats.append((foam, zn.type == "river" ? -0.62 * zn.dir : 0, zn.type == "river" ? 0 : -0.85))
            if let n = fm.node(foam) { n.renderingOrder = 7; n.castsShadow = false; scene.rootNode.addChildNode(n) }
            if zn.type == "river" {
                // falls off the downstream edge into the valley
                var lip: [SIMD3<Float>] = [], drop: [Float] = []
                var r = a
                while r <= b {
                    let c = S[r], p = pt(c, zn.dir * (c.w / 2 + SHO + 0.25), c.y - 0.03)
                    lip.append(p); drop.append(max(2, p.y - terrainY(p.x, p.z) + 0.6))
                    r += 2
                }
                let f = frameOf(S[(a + b) / 2])
                waterfall(lip, out: SIMD3<Float>(f.r0 * zn.dir, 0, f.r1 * zn.dir), drop: drop, s: zn.s0)
                // and pours in from a rocky outcrop on the upstream side
                let mid = S[(a + b) / 2], hw = mid.w / 2
                let rockC = pt(mid, -zn.dir * (hw + SHO + 1.6), mid.y)
                let ty = terrainY(rockC.x, rockC.z)
                let hgt = mid.y + 3.2 - ty
                let rock = SCNNode(geometry: SCNBox(width: 2.6, height: CGFloat(hgt), length: CGFloat(zn.s1 - zn.s0 + 1.6), chamferRadius: 0.5))
                rock.geometry?.firstMaterial = cliffMat ?? pbr(th.cliff)
                rock.position = SCNVector3(rockC.x, ty + hgt / 2, rockC.z)
                rock.eulerAngles = SCNVector3(0, mid.hd, 0)
                rock.castsShadow = true
                scene.rootNode.addChildNode(rock)
                let cap = SCNNode(geometry: SCNBox(width: 2.8, height: 0.35, length: CGFloat(zn.s1 - zn.s0 + 1.9), chamferRadius: 0.17))
                cap.geometry?.firstMaterial = material("top")
                cap.position = SCNVector3(rockC.x, mid.y + 3.25, rockC.z); cap.eulerAngles = rock.eulerAngles
                scene.rootNode.addChildNode(cap)
                var lip2: [SIMD3<Float>] = [], drop2: [Float] = []
                r = a
                while r <= b { let c = S[r]; lip2.append(pt(c, -zn.dir * (c.w / 2 + SHO + 0.3), mid.y + 3.1)); drop2.append(3.15); r += 2 }
                waterfall(lip2, out: SIMD3<Float>(f.r0 * zn.dir * 0.35, 0, f.r1 * zn.dir * 0.35), drop: drop2, s: zn.s0)
            }
        }
    }

    // MARK: items
    private func gateMat(_ on: Bool) -> SCNMaterial {
        let m = pbr(on ? rgb(56, 150, 70) : rgb(176, 48, 40), rough: 0.8)
        m.emission.contents = on ? rgb(20, 70, 30) : rgb(50, 10, 8)
        return m
    }

    private func buildItems() {
        let S = C.S
        // checkpoints
        for s in C.checks {
            let c = C.sample(s), f = frameOf(c), hw = c.w / 2
            let g = SCNNode()
            let post = Tex.ground("bark", tint: rgb(96, 72, 52), rough: 0.9, tiles: 1)
            for sd: Float in [-1, 1] {
                let p = SCNNode(geometry: SCNCylinder(radius: 0.1, height: 2.3)); p.geometry?.firstMaterial = post
                p.position = SCNVector3(sd * (hw + 0.25), 1.0, 0); g.addChildNode(p)
            }
            let bar = SCNNode(geometry: SCNBox(width: CGFloat(c.w + 0.5), height: 0.5, length: 0.04, chamferRadius: 0))
            let bm = gateMat(false); checkMats.append(bm); bar.geometry?.firstMaterial = bm
            bar.position = SCNVector3(0, 1.9, 0); g.addChildNode(bar)
            let line = SCNNode(geometry: SCNBox(width: CGFloat(c.w), height: 0.02, length: 0.18, chamferRadius: 0)); line.geometry?.firstMaterial = bm
            line.position = SCNVector3(0, 0.02, 0); g.addChildNode(line)
            g.position = SCNVector3(c.x, c.y, c.z); g.eulerAngles = SCNVector3(0, c.hd, 0)
            _ = f
            scene.rootNode.addChildNode(g)
        }
        // goal arch and beam
        if C.goalS < 1e8 {
            let c = C.sample(C.goalS + 1.5), hw = c.w / 2
            let holder = SCNNode(); holder.position = SCNVector3(c.x, c.y, c.z); holder.eulerAngles = SCNVector3(0, c.hd, 0)
            let wood = Tex.ground("bark", tint: rgb(96, 72, 52), rough: 0.9, tiles: 1)
            for sd: Float in [-1, 1] {
                let p = SCNNode(geometry: SCNCylinder(radius: 0.14, height: 3.4)); p.geometry?.firstMaterial = wood
                p.position = SCNVector3(sd * (hw + 0.35), 1.7, 0); holder.addChildNode(p)
            }
            let top = SCNNode(geometry: SCNCylinder(radius: 0.12, height: CGFloat(c.w + 1.3))); top.geometry?.firstMaterial = wood
            top.eulerAngles = SCNVector3(0, 0, Float.pi / 2); top.position = SCNVector3(0, 3.3, 0); holder.addChildNode(top)
            let flag = SCNMaterial(); flag.lightingModel = .physicallyBased; flag.roughness.contents = 0.9; flag.isDoubleSided = true
            flag.diffuse.contents = Tex.img(64, 16, opaque: true) { g in
                for y in 0..<2 { for x in 0..<8 {
                    g.setFillColor(((x + y) % 2 == 0 ? rgb(244, 240, 228) : rgb(34, 30, 26)).cgColor)
                    g.fill(CGRect(x: x * 8, y: y * 8, width: 8, height: 8))
                } }
            }
            flag.diffuse.magnificationFilter = .nearest
            let banner = SCNNode(geometry: SCNBox(width: CGFloat(c.w + 0.5), height: 0.7, length: 0.04, chamferRadius: 0)); banner.geometry?.firstMaterial = flag
            banner.position = SCNVector3(0, 2.8, 0); holder.addChildNode(banner)
            let beam = SCNNode(geometry: SCNCylinder(radius: CGFloat(hw), height: 14))
            let bmm = SCNMaterial(); bmm.lightingModel = .constant
            bmm.diffuse.contents = Tex.img(4, 64) { g in
                let cs = CGColorSpaceCreateDeviceRGB()
                let gr = CGGradient(colorsSpace: cs, colors: [UIColor(red: 1, green: 0.85, blue: 0.3, alpha: 0).cgColor, UIColor(red: 1, green: 0.9, blue: 0.6, alpha: 0.14).cgColor] as CFArray, locations: [0, 1])!
                g.drawLinearGradient(gr, start: .zero, end: CGPoint(x: 0, y: 64), options: [])
            }
            bmm.blendMode = .add; bmm.writesToDepthBuffer = false; bmm.isDoubleSided = true
            beam.geometry?.firstMaterial = bmm
            beam.position = SCNVector3(0, 7, 1.5)
            holder.addChildNode(beam)
            let gl = SCNLight(); gl.type = .omni; gl.color = rgb(255, 200, 90); gl.intensity = 250; gl.attenuationEndDistance = 9
            let gn = SCNNode(); gn.light = gl; gn.position = SCNVector3(0, 1.5, 1.5); holder.addChildNode(gn)
            scene.rootNode.addChildNode(holder)
        }
        // power-ups
        for pw in C.pows {
            let p = C.at(pw.s, pw.u)
            let col: UIColor = pw.type == "slow" ? rgb(90, 216, 255) : pw.type == "grip" ? rgb(255, 160, 64) : pw.type == "time" ? rgb(255, 216, 74) : rgb(141, 255, 176)
            let n = SCNNode()
            let orb = SCNNode(geometry: SCNSphere(radius: 0.26))
            let om = pbr(col, rough: 0.08, metal: 0.1); om.emission.contents = col; om.emission.intensity = 0.7; om.transparency = 0.92
            orb.geometry?.firstMaterial = om
            n.addChildNode(orb)
            let ring = SCNNode(geometry: SCNTorus(ringRadius: 0.4, pipeRadius: 0.03)); ring.geometry?.firstMaterial = om
            n.addChildNode(ring)
            let icon = SCNNode(); icon.constraints = [SCNBillboardConstraint()]
            let wm = SCNMaterial(); wm.lightingModel = .constant; wm.diffuse.contents = UIColor.white
            func bar(_ w: CGFloat, _ h: CGFloat, _ x: Float, _ y: Float, _ a: Float = 0) { let b = SCNNode(geometry: SCNBox(width: w, height: h, length: 0.02, chamferRadius: 0.01)); b.geometry?.firstMaterial = wm; b.position = SCNVector3(x, y, 0.27); b.eulerAngles = SCNVector3(0, 0, a); icon.addChildNode(b) }
            switch pw.type {
            case "slow": bar(0.04, 0.14, 0, 0.05); bar(0.04, 0.1, 0.035, -0.02, -1.0)
            case "grip": for k in -1...1 { bar(0.24, 0.035, 0, Float(k) * 0.07) }
            case "time": bar(0.22, 0.05, 0, 0); bar(0.05, 0.22, 0, 0)
            default: bar(0.18, 0.05, 0, 0.05); bar(0.05, 0.16, 0, -0.02)
            }
            n.addChildNode(icon)
            n.position = SCNVector3(p.x, p.y + 0.6, p.z)
            scene.rootNode.addChildNode(n)
            powNodes.append((pw, n))
            spinners.append((ring, 2))
        }
        // hammers: a gantry and a swinging pendulum
        for h in C.hams {
            let c = C.sample(h.s), hw = c.w / 2
            let holder = SCNNode(); holder.position = SCNVector3(c.x, c.y, c.z); holder.eulerAngles = SCNVector3(0, c.hd, 0)
            let steel = pbr(rgb(80, 86, 100), rough: 0.35, metal: 0.8)
            for sd: Float in [-1, 1] { let p = SCNNode(geometry: SCNBox(width: 0.18, height: 3.4, length: 0.18, chamferRadius: 0.03)); p.geometry?.firstMaterial = steel; p.position = SCNVector3(sd * (hw + 0.45), 1.7, 0); holder.addChildNode(p) }
            let top = SCNNode(geometry: SCNBox(width: CGFloat(c.w + 1.1), height: 0.22, length: 0.22, chamferRadius: 0.04)); top.geometry?.firstMaterial = steel; top.position = SCNVector3(0, 3.35, 0); holder.addChildNode(top)
            let piv = SCNNode(); piv.position = SCNVector3(0, 3.3, 0); holder.addChildNode(piv)
            let arm = SCNNode(geometry: SCNCylinder(radius: 0.05, height: 3.0)); arm.geometry?.firstMaterial = steel; arm.position = SCNVector3(0, -1.5, 0); piv.addChildNode(arm)
            let head = SCNNode(geometry: SCNBox(width: 0.5, height: 0.55, length: 0.8, chamferRadius: 0.08))
            let hm = pbr(rgb(200, 50, 40), rough: 0.4, metal: 0.5); head.geometry?.firstMaterial = hm
            head.position = SCNVector3(0, -3.0, 0); piv.addChildNode(head)
            head.castsShadow = true
            scene.rootNode.addChildNode(holder)
            hamNodes.append((h, piv))
        }
        // acid, wind, tubes
        for zn in C.zones {
            let a = C.idx(zn.s0), b = C.idx(zn.s1)
            switch zn.type {
            case "acid":
                let mid = S[(a + b) / 2]
                let slab = SCNNode(geometry: SCNBox(width: CGFloat(mid.w + 1.4), height: 0.5, length: CGFloat(zn.s1 - zn.s0 + 0.5), chamferRadius: 0.2))
                let m = pbr(th.liquid, rough: 0.2); m.emission.contents = th.liquid; m.emission.intensity = 1.2; m.transparency = 0.85
                slab.geometry?.firstMaterial = m
                slab.position = SCNVector3(mid.x, mid.y - 0.8, mid.z); slab.eulerAngles = SCNVector3(0, mid.hd, 0)
                scene.rootNode.addChildNode(slab)
                acidNodes.append((zn, slab))
            case "wind":
                let mid = S[(a + b) / 2], f = frameOf(mid)
                let ps = SCNParticleSystem(); ps.particleImage = Tex.dot(false); ps.birthRate = 40; ps.particleLifeSpan = 1.0
                ps.particleSize = 0.06; ps.particleColor = UIColor(white: 1, alpha: 0.7); ps.particleVelocity = 7; ps.spreadingAngle = 4
                ps.emitterShape = SCNBox(width: 0.1, height: 1.0, length: CGFloat(zn.s1 - zn.s0), chamferRadius: 0)
                ps.birthLocation = .volume; ps.emittingDirection = SCNVector3(1, 0, 0); ps.isLocal = true
                ps.stretchFactor = 0.08
                let n = SCNNode(); n.addParticleSystem(ps)
                let side = -zn.dir
                let pp = pt(mid, side * (mid.w / 2 + 1.0), mid.y + 0.5)
                n.position = V(pp); n.eulerAngles = SCNVector3(0, mid.hd + (zn.dir > 0 ? 0 : Float.pi), 0)
                fx.addChildNode(n)
                let fan = SCNNode(geometry: SCNCylinder(radius: 0.8, height: 0.25)); fan.geometry?.firstMaterial = pbr(rgb(120, 130, 150), rough: 0.4, metal: 0.7)
                let fp = pt(mid, side * (mid.w / 2 + 1.4), mid.y + 0.6)
                fan.position = V(fp); fan.eulerAngles = SCNVector3(0, mid.hd, Float.pi / 2)
                scene.rootNode.addChildNode(fan)
                let blades = SCNNode(geometry: SCNBox(width: 1.4, height: 0.12, length: 0.05, chamferRadius: 0.02)); blades.geometry?.firstMaterial = pbr(UIColor(white: 0.9, alpha: 1), rough: 0.3)
                blades.position = SCNVector3(0, 0.15, 0); fan.addChildNode(blades); spinners.append((blades, 14))
                _ = f
            case "tube":
                buildTube(a, b)
            case "plunge":
                if zn.dir > 0 {
                    let c0 = C.sample(zn.s0 + 0.4), f = frameOf(c0), hw = c0.w / 2 - 0.15
                    let mid = SIMD3<Float>(c0.x, c0.y - 0.1, c0.z), side = SIMD3<Float>(f.r0, 0, f.r1)
                    let out = SIMD3<Float>(f.t0, 0, f.t1) * (zn.s1 - zn.s0)
                    var lip: [SIMD3<Float>] = []
                    for q in 0...4 { lip.append(mid + side * (hw * (Float(q) / 2 - 1))) }
                    waterfall(lip, out: out, drop: [Float](repeating: zn.P + 0.1, count: 5), s: zn.s0)
                }
            default: break
            }
        }
        if let cm = cliffMat, let n = cliffMesh.node(cm) { n.castsShadow = true; scene.rootNode.addChildNode(n) }
    }

    private func buildTube(_ a: Int, _ b: Int) {
        let S = C.S, R: Float = 0.62, segs = 14
        var rows: [[SIMD3<Float>]] = [], uvs: [[CGPoint]] = []
        var r = max(0, a - 2)
        let last = min(S.count - 1, b + 1)
        while r <= last {
            let c = S[r], f = frameOf(c), ctr = SIMD3<Float>(c.x, c.y + 0.45, c.z)
            let right = SIMD3<Float>(f.r0, 0, f.r1)
            var row: [SIMD3<Float>] = [], uv: [CGPoint] = []
            for q in 0...segs {
                let an = Float(q) / Float(segs) * 2 * .pi
                row.append(ctr + right * (cos(an) * R) + SIMD3<Float>(0, sin(an) * R, 0))
                uv.append(CGPoint(x: CGFloat(Float(q) / Float(segs)), y: CGFloat(Float(r) * DS * 0.5)))
            }
            rows.append(row); uvs.append(uv)
            if (r - a) % 7 == 0 {
                let ring = SCNNode(geometry: SCNTorus(ringRadius: CGFloat(R), pipeRadius: 0.035)); ring.geometry?.firstMaterial = pbr(rgb(220, 236, 255), rough: 0.2, metal: 0.8)
                ring.position = V(ctr); ring.eulerAngles = SCNVector3(Float.pi / 2, c.hd, 0)
                scene.rootNode.addChildNode(ring)
            }
            if (r - a) % 18 == 9 {
                let ty = terrainY(c.x, c.z), h = c.y - ty
                if h > 1 { let p = SCNNode(geometry: SCNCylinder(radius: 0.06, height: CGFloat(h))); p.geometry?.firstMaterial = pbr(rgb(150, 160, 190), rough: 0.3, metal: 0.8); p.position = SCNVector3(c.x, ty + h / 2, c.z); scene.rootNode.addChildNode(p) }
            }
            r += 1
        }
        let m = Mesh(); m.grid(rows, uvs) { rr, q in let c = S[min(last, max(0, a - 2) + rr)], f = frameOf(c), an = Float(q) / Float(segs) * 2 * .pi; return SIMD3<Float>(f.r0 * cos(an), sin(an), f.r1 * cos(an)) }
        let gm = SCNMaterial(); gm.lightingModel = .physicallyBased
        gm.diffuse.contents = UIColor(red: 0.75, green: 0.9, blue: 1, alpha: 1); gm.roughness.contents = 0.04; gm.metalness.contents = 0.2
        gm.transparency = 0.28; gm.isDoubleSided = true; gm.writesToDepthBuffer = false; gm.transparencyMode = .dualLayer
        if let n = m.node(gm) { n.renderingOrder = 20; n.castsShadow = false; scene.rootNode.addChildNode(n) }
    }

    // MARK: props, mountains, sky
    private var propMats: [String: SCNMaterial] = [:]
    /// Shared scenery materials, so the flattened scenery batches well.
    private func pm(_ name: String, _ tint: UIColor, _ mul: UIColor? = nil, tiles: Float = 1, rough: CGFloat = 0.9) -> SCNMaterial {
        let k = name + (mul?.description ?? "")
        if let m = propMats[k] { return m }
        let m = Tex.ground(name, tint: tint, rough: rough, tiles: tiles, relief: 1.3)
        if let c = mul { m.multiply.contents = c }
        if name == "leaves" || name == "needles" {
            m.shaderModifiers = [.geometry: """
            float t = scn_frame.time;
            _geometry.position.x += sin(t * 1.3 + _geometry.position.y * 0.9 + _geometry.position.z * 0.4) * 0.04;
            _geometry.position.z += cos(t * 1.1 + _geometry.position.x * 0.5) * 0.03;
            """]
        }
        propMats[k] = m
        return m
    }

    /// A lumpy closed shape: boulders, bushes and clumps of leaves.
    private func lump(_ seed: Int, _ r: Float, _ sq: SIMD3<Float>, bump: Float, _ m: SCNMaterial) -> SCNNode {
        let R = 9, Cn = 14
        var rows: [[SIMD3<Float>]] = [], uvs: [[CGPoint]] = []
        let p1 = rnf(seed, 41) * 6.28, p2 = rnf(seed, 42) * 6.28, p3 = rnf(seed, 43) * 6.28
        for a in 0...R {
            let la = Float(a) / Float(R) * .pi
            var row: [SIMD3<Float>] = [], uv: [CGPoint] = []
            for b in 0...Cn {
                let lo = Float(b % Cn) / Float(Cn) * 2 * .pi
                let d = SIMD3<Float>(sin(la) * cos(lo), cos(la), sin(la) * sin(lo))
                let w1 = sin(d.x * 3.1 + p1) * sin(d.y * 2.7 + p2)
                let w2 = 0.6 * sin(d.z * 4.3 + p3) * sin(d.x * 5.2 + p2)
                let w3 = 0.35 * sin(d.y * 7.1 + p1 + d.z * 6.3)
                let rad = r * (1 + bump * (w1 + w2 + w3))
                row.append(d * rad * sq)
                uv.append(CGPoint(x: CGFloat(Float(b) / Float(Cn) * 2), y: CGFloat(Float(a) / Float(R))))
            }
            rows.append(row); uvs.append(uv)
        }
        let me = Mesh()
        me.grid(rows, uvs) { a, b in
            let q = min(R - 1, max(1, a))
            return rows[q][b] + rows[q][b + 1]
        }
        return me.node(m) ?? SCNNode()
    }

    private func propNode(_ k: Int, small: Bool) -> SCNNode {
        let n = SCNNode(), v = rnf(k, 7)
        func add(_ g: SCNGeometry, _ m: SCNMaterial, _ p: SCNVector3, _ s: SCNVector3 = SCNVector3(1, 1, 1), _ e: SCNVector3 = SCNVector3(0, 0, 0)) {
            let c = SCNNode(geometry: g); c.geometry?.firstMaterial = m; c.position = p; c.scale = s; c.eulerAngles = e; n.addChildNode(c)
        }
        func put(_ c: SCNNode, _ p: SCNVector3) { c.position = p; n.addChildNode(c) }
        let rockM = pm(th.texCliff, th.cliff)
        let leafTint: UIColor? = key == "forest" ? rgb(170, 190, 150) : (key == "coast" ? rgb(230, 240, 190) : nil)
        let leaves = pm("leaves", rgb(64, 116, 40), leafTint, tiles: 2)
        let leaves2 = pm("leaves", rgb(64, 116, 40), rgb(190, 205, 160), tiles: 2)
        let bark = pm("bark", rgb(96, 72, 52))
        if small || v < 0.22 {
            // boulders, and bushes where anything grows
            if (key == "forest" || key == "meadow" || key == "coast") && rnf(k, 15) < 0.14 {
                let len = 1.6 + rnf(k, 3) * 1.2
                add(SCNCylinder(radius: 0.17, height: CGFloat(len)), bark, SCNVector3(0, 0.14, 0), SCNVector3(1, 1, 1), SCNVector3(0, 0, Float.pi / 2))
                return n
            }
            let bush = th.props != "obsidian" && key != "ice" && key != "desert" && rnf(k, 8) < (key == "forest" ? 0.7 : 0.45)
            if bush {
                let r = 0.35 + rnf(k, 3) * 0.4
                put(lump(k, r, SIMD3<Float>(1.2, 0.8, 1.1), bump: 0.16, leaves), SCNVector3(0, r * 0.45, 0))
                put(lump(k + 7, r * 0.7, SIMD3<Float>(1, 0.8, 1), bump: 0.16, leaves2), SCNVector3(r * 0.8, r * 0.3, r * 0.3))
            } else {
                let r = (small ? 0.3 : 0.5) + rnf(k, 3) * (small ? 0.5 : 1.1)
                put(lump(k, r, SIMD3<Float>(1.25, 0.7, 1.0), bump: 0.12, rockM), SCNVector3(0, r * 0.3, 0))
                if rnf(k, 9) < 0.5 { put(lump(k + 3, r * 0.5, SIMD3<Float>(1.1, 0.7, 1.2), bump: 0.12, rockM), SCNVector3(r * 1.1, r * 0.15, r * 0.4)) }
            }
            return n
        }
        var kind = th.props
        if key == "coast" { kind = "palms" }
        switch kind {
        case "trees":
            let h = 1.8 + v * 1.8
            add(SCNCone(topRadius: 0.09, bottomRadius: 0.2, height: CGFloat(h)), bark, SCNVector3(0, h / 2, 0))
            let offs: [SIMD3<Float>] = [SIMD3<Float>(0, 0.25, 0), SIMD3<Float>(-0.6, -0.15, 0.25), SIMD3<Float>(0.6, -0.1, -0.25), SIMD3<Float>(0.1, -0.2, 0.65), SIMD3<Float>(-0.15, -0.2, -0.65), SIMD3<Float>(0.05, 0.75, 0.05)]
            for (q, o) in offs.enumerated() {
                let r = 0.62 + rnf(k * 5 + q, 3) * 0.3
                put(lump(k * 5 + q, r, SIMD3<Float>(1, 0.85, 1), bump: 0.14, q % 2 == 0 ? leaves : leaves2), SCNVector3(o.x, h + o.y, o.z))
            }
        case "pines":
            let h = 2.6 + v * 2.4
            add(SCNCone(topRadius: 0.06, bottomRadius: 0.17, height: CGFloat(h * 0.5)), bark, SCNVector3(0, h * 0.25, 0))
            let ndTint: UIColor? = key == "ice" ? rgb(215, 232, 240) : nil
            let nd = pm("needles", rgb(36, 76, 44), ndTint, tiles: 2)
            let snowM = pm("snow", UIColor.white)
            for q in 0..<5 {
                let f = Float(q) / 4
                let r = 1.15 * (1 - f * 0.78), y = h * (0.22 + f * 0.62), ch = h * 0.34
                add(SCNCone(topRadius: 0, bottomRadius: CGFloat(r), height: CGFloat(ch)), nd, SCNVector3(0, y + ch / 2, 0))
                if key == "ice" { add(SCNCone(topRadius: 0, bottomRadius: CGFloat(r * 0.62), height: CGFloat(ch * 0.62)), snowM, SCNVector3(0, y + ch * 0.72, 0)) }
            }
        case "cacti":
            let h = 2.0 + v * 2.2, gm = pm("cactus", rgb(64, 120, 70), nil, tiles: 1, rough: 0.7)
            add(SCNCapsule(capRadius: 0.26, height: CGFloat(h)), gm, SCNVector3(0, h / 2, 0))
            let arms = v > 0.75 ? 2 : (v > 0.4 ? 1 : 0)
            for a in 0..<arms {
                let sd: Float = a == 0 ? 1 : -1
                let ay = h * (a == 0 ? 0.45 : 0.58), ah = h * (a == 0 ? 0.38 : 0.28)
                add(SCNCapsule(capRadius: 0.17, height: 0.75), gm, SCNVector3(sd * 0.42, ay, 0), SCNVector3(1, 1, 1), SCNVector3(0, 0, Float.pi / 2))
                add(SCNCapsule(capRadius: 0.17, height: CGFloat(ah + 0.34)), gm, SCNVector3(sd * 0.72, ay + ah / 2, 0))
            }
        case "palms":
            let h = 2.6 + v * 1.8
            let lean = (rnf(k, 11) - 0.5) * 0.9
            for q in 0..<6 {
                let f = Float(q) / 6
                let tr = CGFloat(0.13 - f * 0.03), br = CGFloat(0.16 - f * 0.03)
                add(SCNCone(topRadius: tr, bottomRadius: br, height: CGFloat(h / 6 + 0.04)), bark, SCNVector3(lean * f * f, h * (f + 1.0 / 12), 0))
            }
            for q in 0..<8 {
                let a = Float(q) / 8 * 2 * .pi + rnf(k, 12)
                let fr = SCNNode(geometry: SCNCapsule(capRadius: 0.16, height: 1.9)); fr.geometry?.firstMaterial = leaves
                fr.scale = SCNVector3(1.5, 1, 0.12)
                let piv = SCNNode(); piv.position = SCNVector3(lean * 0.7, h, 0); piv.eulerAngles = SCNVector3(0, a, 0)
                let droop: Float = -Float.pi / 2 - 0.45 - rnf(k + q, 13) * 0.25
                fr.eulerAngles = SCNVector3(0, 0, droop); fr.position = SCNVector3(0.8, -0.18, 0)
                piv.addChildNode(fr); n.addChildNode(piv)
            }
        case "obsidian":
            // basalt columns
            let cols = 4 + Int(v * 4), bm = pm("basalt", rgb(56, 50, 50), nil, tiles: 1, rough: 0.6)
            for q in 0..<cols {
                let hh = 0.8 + rnf(k * 3 + q, 4) * 2.6
                let g = SCNCylinder(radius: 0.34, height: CGFloat(hh)); g.radialSegmentCount = 6
                let a = Float(q) * 2.4, rr = 0.6 * sqrt(Float(q))
                add(g, bm, SCNVector3(cos(a) * rr, hh / 2 - 0.2, sin(a) * rr))
            }
        default: break
        }
        return n
    }

    // MARK: grass tufts, flowers and crystals along the track edges
    private func buildTufts() {
        typealias C4 = SIMD4<Float>
        func c4(_ r: Float, _ g: Float, _ b: Float) -> C4 { return C4(r / 255, g / 255, b / 255, 1) }
        var base = c4(52, 112, 38), tip = c4(160, 222, 96), hMin: Float = 0.2, hMax: Float = 0.44
        var blades = 6, bw: Float = 0.035, glow = false, flowers = false, density: Float = 0.6
        switch key {
        case "meadow": flowers = true
        case "forest": base = c4(26, 60, 22); tip = c4(96, 140, 60); hMax = 0.5
        case "coast": base = c4(120, 124, 60); tip = c4(206, 200, 120); hMin = 0.28; hMax = 0.55; density = 0.3
        case "desert": base = c4(140, 108, 60); tip = c4(232, 206, 140); hMax = 0.38
        case "ice": base = c4(170, 200, 230); tip = c4(250, 252, 255); hMin = 0.1; hMax = 0.24
        case "storm": base = c4(40, 62, 46); tip = c4(110, 140, 110)
        case "toxic": base = c4(40, 150, 40); tip = c4(170, 255, 110); glow = true; density = 0.35
        case "space": base = c4(40, 120, 200); tip = c4(150, 240, 255); blades = 3; bw = 0.09; hMin = 0.22; hMax = 0.5; glow = true; density = 0.25
        case "void": base = c4(140, 50, 160); tip = c4(255, 150, 240); blades = 3; bw = 0.09; hMin = 0.22; hMax = 0.5; glow = true; density = 0.25
        default: return
        }
        let petals: [C4] = [c4(255, 120, 170), c4(255, 230, 90), c4(255, 255, 255), c4(190, 140, 255), c4(255, 150, 80)]
        var vs: [SCNVector3] = [], ns: [SCNVector3] = [], uv: [CGPoint] = [], ix: [Int32] = []
        let up = SCNVector3(0, 1, 0)
        // palette strip: column 0 is the blade ramp (base at top, tip at bottom), columns 1...5 are petal colours
        func col(_ k: Int) -> CGFloat { return (CGFloat(k) + 0.5) / 6 }
        func tri(_ a: SIMD3<Float>, _ b: SIMD3<Float>, _ c: SIMD3<Float>, _ k: Int, _ ha: CGFloat, _ hb: CGFloat, _ hc: CGFloat) {
            let i0 = Int32(vs.count)
            vs += [V(a), V(b), V(c)]; ns += [up, up, up]
            uv += [CGPoint(x: col(k), y: ha), CGPoint(x: col(k), y: hb), CGPoint(x: col(k), y: hc)]
            ix += [i0, i0 + 1, i0 + 2]
        }
        func tuft(_ gp: SIMD3<Float>, _ k: Int, _ hs: Float, _ fl: Bool) {
            let h0 = (hMin + rnf(k, 23) * (hMax - hMin)) * hs
            for j in 0..<blades {
                let a = rnf(k * 7 + j, 24) * 6.283, r = rnf(k * 7 + j, 25) * 0.09
                let o = gp + SIMD3<Float>(cos(a) * r, -0.02, sin(a) * r)
                let la = rnf(k * 7 + j, 26) * 6.283, lean = 0.06 + rnf(k * 7 + j, 27) * 0.1
                let h = h0 * (0.7 + rnf(k * 7 + j, 28) * 0.4)
                let tp = o + SIMD3<Float>(cos(la) * lean, h, sin(la) * lean)
                let pa = SIMD3<Float>(-sin(a), 0, cos(a)) * bw
                tri(o - pa, o + pa, tp, 0, 0.02, 0.02, 0.98)
            }
            if fl && flowers && rnf(k, 29) < 0.35 {
                let pc = 1 + Int(rnf(k, 30) * 5) % 5
                let ctr = gp + SIMD3<Float>(0, h0 * 0.9, 0), pr: Float = 0.07
                for q in 0..<5 {
                    let a0 = Float(q) / 5 * 6.283, a1 = a0 + 0.9
                    tri(ctr, ctr + SIMD3<Float>(cos(a0) * pr, 0.01, sin(a0) * pr), ctr + SIMD3<Float>(cos(a1) * pr, 0.01, sin(a1) * pr), pc, 0.98, 0.98, 0.98)
                }
            }
        }
        let bankN = key == "meadow" || key == "forest" ? 5 : (key == "coast" || key == "desert" ? 2 : 0)
        for (i, c) in C.S.enumerated() {
            if c.tube >= 0 { continue }
            let hw = c.w / 2, wet = c.water || c.river
            for side: Float in [-1, 1] {
                let k = i * 2 + (side > 0 ? 1 : 0)
                // along the trail's edge
                if !wet && c.zone < 0 && c.surf == .grass && rnf(k, 21) <= density {
                    let u = side * (hw - 0.12 + rnf(k, 22) * SHO * 0.6)
                    tuft(pt(c, u, hAt(c, u)), k, 1, true)
                }
                // scattered over the ground beside it; tall reeds where there is water
                for q in 0..<bankN {
                    let kk = k * 11 + q + 5000
                    let e = (wet ? 0.5 : 1.3) + rnf(kk, 31) * (wet ? 1.6 : 5.5)
                    let g0 = pt(c, side * (hw + SHO + e), 0)
                    let x = g0.x + (rnf(kk, 32) - 0.5) * 0.3, z = g0.z + (rnf(kk, 33) - 0.5) * 0.3
                    let ty = terrainY(x, z)
                    if ty > c.y - 0.5 || ty < c.y - 9 + th.liquidUp + 0.05 { continue }
                    tuft(SIMD3<Float>(x, ty + 0.02, z), kk, wet ? 2.2 : 1.15, !wet)
                }
            }
        }
        if ix.isEmpty { return }
        let el = SCNGeometryElement(indices: ix, primitiveType: .triangles)
        let geo = SCNGeometry(sources: [SCNGeometrySource(vertices: vs), SCNGeometrySource(normals: ns), SCNGeometrySource(textureCoordinates: uv)], elements: [el])
        func ui(_ c: C4) -> UIColor { return UIColor(red: CGFloat(c.x), green: CGFloat(c.y), blue: CGFloat(c.z), alpha: 1) }
        let pal = Tex.img(96, 64, opaque: true) { g in
            for y in 0..<64 {
                let t = Float(y) / 63, c = base + (tip - base) * t
                g.setFillColor(ui(c).cgColor); g.fill(CGRect(x: 0, y: y, width: 16, height: 1))
            }
            for (k, p) in petals.enumerated() { g.setFillColor(ui(p).cgColor); g.fill(CGRect(x: 16 * (k + 1), y: 0, width: 16, height: 64)) }
        }
        let m = SCNMaterial()
        m.lightingModel = .constant
        m.diffuse.contents = pal
        m.diffuse.magnificationFilter = .nearest; m.diffuse.minificationFilter = .nearest; m.diffuse.mipFilter = .none
        m.isDoubleSided = true
        m.shaderModifiers = [.geometry: """
        float h = _geometry.texcoords[0].y;
        float t = scn_frame.time;
        _geometry.position.x += sin(t * 2.1 + _geometry.position.z * 0.9) * 0.05 * h;
        _geometry.position.z += cos(t * 1.7 + _geometry.position.x * 0.8) * 0.04 * h;
        """]
        geo.materials = [m]
        let n = SCNNode(geometry: geo); n.castsShadow = false
        scene.rootNode.addChildNode(n)
    }

    private func buildProps() {
        let holder = SCNNode()
        var placed = 0, k = 0
        let x0 = tx0, z0 = tz0, w = Float(tnx - 1) * tst, h = Float(tnz - 1) * tst
        let wantProps = min(key == "forest" ? 900 : 620, max(230, C.S.count / (key == "forest" ? 2 : 3)))
        while placed < wantProps && k < wantProps * 18 {
            k += 1
            let x = x0 + rnf(k, 1) * w, z = z0 + rnf(k, 2) * h
            let (i, d) = nearestCoarse(x, z), c = C.S[i]
            let small = d < c.w / 2 + 6.5
            if d < c.w / 2 + SHO + 1.6 || d > 42 { continue }
            if small && rnf(k, 14) > 0.5 { continue }
            let ty = terrainY(x, z)
            if !small && ty > c.y - 2.5 { continue }
            let liqY = c.y - 9 + th.liquidUp
            if ty < liqY + 0.1 && th.liquidUp > -2.5 { continue }
            let n = propNode(k, small: small)
            n.position = SCNVector3(x, ty - 0.05, z)
            n.eulerAngles = SCNVector3(0, rnf(k, 5) * 6.28, 0)
            let sc = 0.8 + rnf(k, 6) * 0.6
            n.scale = SCNVector3(sc, sc, sc)
            holder.addChildNode(n)
            placed += 1
        }
        let flat = holder.flattenedClone()
        flat.castsShadow = true
        scene.rootNode.addChildNode(flat)
        // distant mountains
        var cx: Float = 0, cz: Float = 0, ymin: Float = 1e9
        for c in C.S { cx += c.x; cz += c.z; ymin = min(ymin, c.y) }
        cx /= Float(C.S.count); cz /= Float(C.S.count)
        let mm = Tex.ground(th.texCliff, tint: th.cliff2, rough: 1, tiles: 5, relief: 1.5)
        mm.multiply.contents = Tex.mix(.white, th.fog, 0.35)
        let snow = pbr(key == "lava" ? rgb(255, 110, 40) : key == "void" ? rgb(255, 120, 230) : UIColor.white, rough: 0.7)
        if key == "lava" || key == "void" { snow.emission.contents = snow.diffuse.contents; snow.emission.intensity = 0.8 }
        for q in 0..<18 {
            let an = Float(q) / 18 * 2 * .pi + rnf(q, 9) * 0.3, rad: Float = 170 + rnf(q, 3) * 90
            let hh = 50 + rnf(q, 4) * 70, br = 40 + rnf(q, 5) * 40
            let m = SCNNode(geometry: SCNCone(topRadius: 0, bottomRadius: CGFloat(br), height: CGFloat(hh))); m.geometry?.firstMaterial = mm
            m.position = SCNVector3(cx + cos(an) * rad, ymin - 30 + hh / 2, cz + sin(an) * rad)
            scene.rootNode.addChildNode(m)
            if key == "desert" || key == "coast" || key == "forest" { continue }
            let cap = SCNNode(geometry: SCNCone(topRadius: 0, bottomRadius: CGFloat(br * 0.25), height: CGFloat(hh * 0.25))); cap.geometry?.firstMaterial = snow
            cap.position = SCNVector3(0, hh * 0.38, 0); m.addChildNode(cap)
        }
    }

    private func buildSky() {
        let sky = Tex.sky(key, th)
        scene.background.contents = sky
        scene.lightingEnvironment.contents = sky
        scene.lightingEnvironment.intensity = th.lightI
        scene.fogColor = th.fog
        scene.fogStartDistance = 38
        scene.fogEndDistance = 210
        scene.fogDensityExponent = 1.4
        let l = SCNLight(); l.type = .directional; l.color = th.sun; l.intensity = th.sunI
        l.castsShadow = true; l.shadowMode = .forward; l.shadowSampleCount = 8; l.shadowRadius = 2.5
        l.shadowColor = UIColor(white: 0, alpha: 0.5); l.shadowMapSize = CGSize(width: 2048, height: 2048)
        l.automaticallyAdjustsShadowProjection = false; l.orthographicScale = 16; l.zNear = 1; l.zFar = 140
        sun.light = l
        sun.eulerAngles = SCNVector3(-0.95, 0.55, 0)
        scene.rootNode.addChildNode(sun)
        let amb = SCNLight(); amb.type = .ambient; amb.color = Tex.mix(th.skyHor, th.skyTop, 0.5); amb.intensity = 180
        let an = SCNNode(); an.light = amb; scene.rootNode.addChildNode(an)
        let camera = SCNCamera()
        camera.fieldOfView = 50
        camera.zNear = 0.2; camera.zFar = 800
        camera.wantsHDR = true
        camera.bloomIntensity = th.liquidGlow > 0.5 ? 0.9 : 0.35
        camera.bloomThreshold = key == "lava" ? 0.95 : 1.25
        camera.bloomBlurRadius = 14
        camera.vignettingIntensity = 0.25
        camera.vignettingPower = 0.7
        camera.saturation = 1.0
        camera.contrast = 0.06
        camera.wantsExposureAdaptation = false
        if ProcessInfo.processInfo.physicalMemory > 3_500_000_000 {
            camera.screenSpaceAmbientOcclusionIntensity = 0.8
            camera.screenSpaceAmbientOcclusionRadius = 0.6
        }
        cam.camera = camera
        scene.rootNode.addChildNode(cam)
        // weather that follows the camera
        let w = SCNParticleSystem(); w.particleImage = Tex.dot(false)
        w.emitterShape = SCNBox(width: 26, height: 1, length: 26, chamferRadius: 0); w.birthLocation = .volume
        w.isAffectedByGravity = false; w.blendMode = .alpha
        var use = true
        switch key {
        case "storm": w.birthRate = 600; w.particleLifeSpan = 0.9; w.particleSize = 0.03; w.stretchFactor = 0.05; w.particleColor = UIColor(white: 0.85, alpha: 0.5); w.acceleration = SCNVector3(0, -30, 0); w.particleVelocity = 16; w.emittingDirection = SCNVector3(0.1, -1, 0)
        case "ice": w.birthRate = 140; w.particleLifeSpan = 4; w.particleSize = 0.07; w.particleColor = UIColor(white: 1, alpha: 0.9); w.particleVelocity = 1.5; w.emittingDirection = SCNVector3(0.2, -1, 0); w.spreadingAngle = 25
        case "lava": w.birthRate = 70; w.particleLifeSpan = 3; w.particleSize = 0.08; w.particleColor = rgb(255, 150, 60); w.particleVelocity = 1.4; w.emittingDirection = SCNVector3(0, 1, 0); w.spreadingAngle = 40; w.blendMode = .additive
        case "toxic": w.birthRate = 50; w.particleLifeSpan = 4; w.particleSize = 0.09; w.particleColor = rgb(150, 255, 100, 0.7); w.particleVelocity = 0.6; w.emittingDirection = SCNVector3(0, 1, 0); w.spreadingAngle = 60; w.blendMode = .additive
        case "meadow", "forest": w.birthRate = 25; w.particleLifeSpan = 5; w.particleSize = 0.05; w.particleColor = rgb(255, 250, 220, 0.8); w.particleVelocity = 0.4; w.spreadingAngle = 90; w.blendMode = .additive
        case "void", "space": w.birthRate = 40; w.particleLifeSpan = 4; w.particleSize = 0.06; w.particleColor = key == "void" ? rgb(255, 150, 240) : rgb(150, 220, 255); w.particleVelocity = 0.4; w.spreadingAngle = 90; w.blendMode = .additive
        default: use = false
        }
        if use { let wn = SCNNode(); wn.position = SCNVector3(0, key == "lava" || key == "toxic" ? -6 : 9, -6); wn.addParticleSystem(w); cam.addChildNode(wn) }
    }

    // MARK: ground blending, puddles and wildlife
    private func buildVerge() {
        guard let mask = Tex.file("verge", "png") else { return }
        let m = Tex.ground(th.texCliff, tint: th.cliff, rough: 0.95, tiles: 1)
        m.transparent.contents = mask; m.transparent.wrapS = .clamp; m.transparent.wrapT = .repeat
        m.diffuse.contentsTransform = SCNMatrix4MakeScale(1.2, 1, 1); m.normal.contentsTransform = SCNMatrix4MakeScale(1.2, 1, 1)
        m.blendMode = .alpha; m.writesToDepthBuffer = false
        let me = Mesh()
        let es: [Float] = [1.0, 1.7, 2.5, 3.4]
        func row(_ c: Sample, _ side: Float, _ v: Float) -> ([SIMD3<Float>], [CGPoint]) {
            var r: [SIMD3<Float>] = [], uv: [CGPoint] = []
            for (q, e) in es.enumerated() {
                let g = pt(c, side * (c.w / 2 + SHO + e), 0)
                r.append(SIMD3<Float>(g.x, terrainY(g.x, g.z) + 0.05, g.z))
                uv.append(CGPoint(x: CGFloat(q) / 3, y: CGFloat(v)))
            }
            return (r, uv)
        }
        var i = 0
        while i + 3 < C.S.count {
            let a = C.S[i], b = C.S[i + 3]
            if a.tube < 0 && b.tube < 0 && !a.river && !b.river {
                for side: Float in [-1, 1] {
                    let (r0, u0) = row(a, side, Float(i) * DS * 0.3)
                    let (r1, u1) = row(b, side, Float(i + 3) * DS * 0.3)
                    me.grid([r0, r1], [u0, u1]) { _, _ in SIMD3<Float>(0, 1, 0) }
                }
            }
            i += 3
        }
        if let n = me.node(m) { n.renderingOrder = 2; n.castsShadow = false; scene.rootNode.addChildNode(n) }
        // puddles on the damp worlds: flat, dark and mirror-smooth
        if key == "forest" || key == "meadow" || key == "coast" {
            let pmat = pbr(rgb(30, 34, 36), rough: 0.02)
            pmat.transparent.contents = Tex.dot(); pmat.blendMode = .alpha; pmat.writesToDepthBuffer = false; pmat.transparency = 0.75
            let pme = Mesh()
            var s: Float = 14
            var k = 0
            while s < C.len - 8 {
                k += 1
                let c0 = C.sample(s)
                if c0.tube < 0 && c0.zone < 0 && !c0.water && !c0.river && c0.surf == .grass {
                    let u0 = (rnf(k, 51) - 0.5) * (c0.w - 2.4), lenP: Float = 1.6 + rnf(k, 52) * 1.2, wid: Float = 1.0 + rnf(k, 53) * 0.6
                    var rows: [[SIMD3<Float>]] = [], uvs: [[CGPoint]] = []
                    for a in 0...4 {
                        let c = C.sample(s + lenP * Float(a) / 4)
                        var r: [SIMD3<Float>] = [], uv: [CGPoint] = []
                        for b in 0...4 {
                            let u = u0 + wid * (Float(b) / 4 - 0.5)
                            r.append(pt(c, u, hAt(c, u)) + SIMD3<Float>(0, 0.02, 0))
                            uv.append(CGPoint(x: CGFloat(b) / 4, y: CGFloat(a) / 4))
                        }
                        rows.append(r); uvs.append(uv)
                    }
                    pme.grid(rows, uvs) { _, _ in SIMD3<Float>(0, 1, 0) }
                }
                s += 16 + rnf(k, 54) * 22
            }
            if let n = pme.node(pmat) { n.renderingOrder = 3; n.castsShadow = false; scene.rootNode.addChildNode(n) }
        }
    }

    private let birdsN = SCNNode()
    private let fliesN = SCNNode()
    private let blobShadow = SCNNode()
    private func flapper(_ span: CGFloat, _ depth: CGFloat, _ color: UIColor, _ beat: Double) -> SCNNode {
        let n = SCNNode()
        let wm = SCNMaterial(); wm.lightingModel = .constant; wm.diffuse.contents = color; wm.isDoubleSided = true
        for sd: Float in [-1, 1] {
            let hinge = SCNNode()
            let wing = SCNNode(geometry: SCNPlane(width: span, height: depth)); wing.geometry?.firstMaterial = wm
            wing.eulerAngles = SCNVector3(-Float.pi / 2, 0, 0); wing.position = SCNVector3(sd * Float(span) / 2, 0, 0)
            hinge.addChildNode(wing)
            let up = SCNAction.rotateTo(x: 0, y: 0, z: CGFloat(sd) * 0.7, duration: beat), down = SCNAction.rotateTo(x: 0, y: 0, z: CGFloat(-sd) * 0.45, duration: beat)
            up.timingMode = .easeInEaseOut; down.timingMode = .easeInEaseOut
            hinge.runAction(.repeatForever(.sequence([up, down])))
            n.addChildNode(hinge)
        }
        return n
    }
    private func buildLife() {
        // a soft dark patch that keeps the blob planted on the ground
        let sm = SCNMaterial(); sm.lightingModel = .constant; sm.diffuse.contents = Tex.dot(); sm.multiply.contents = UIColor.black
        sm.blendMode = .alpha; sm.writesToDepthBuffer = false; sm.transparency = 0.5
        blobShadow.geometry = SCNPlane(width: 1.3, height: 1.3); blobShadow.geometry?.firstMaterial = sm
        blobShadow.eulerAngles = SCNVector3(-Float.pi / 2, 0, 0); blobShadow.renderingOrder = 9; blobShadow.castsShadow = false
        scene.rootNode.addChildNode(blobShadow)
        scene.rootNode.addChildNode(birdsN); scene.rootNode.addChildNode(fliesN)
        if key != "lava" {
            for q in 0..<5 {
                let orbit = SCNNode(), b = flapper(0.55, 0.16, UIColor(white: 0.12, alpha: 1), 0.28 + Double(q) * 0.03)
                let rad = 7 + Float(q) * 2.6
                b.position = SCNVector3(rad, 9 + Float(q) * 0.9, 0); b.eulerAngles = SCNVector3(0, 0, 0)
                orbit.eulerAngles = SCNVector3(0, Float(q) * 1.3, 0)
                orbit.addChildNode(b)
                orbit.runAction(.repeatForever(.rotateBy(x: 0, y: -2 * CGFloat.pi, z: 0, duration: 16 + Double(q) * 3)))
                birdsN.addChildNode(orbit)
            }
        }
        if key == "meadow" || key == "forest" || key == "coast" {
            let cols = [rgb(255, 170, 60), rgb(250, 250, 240), rgb(120, 180, 255), rgb(255, 220, 80), rgb(255, 130, 150), rgb(250, 250, 240)]
            for (q, col) in cols.enumerated() {
                let orbit = SCNNode(), f = flapper(0.11, 0.1, col, 0.09)
                f.position = SCNVector3(1.6 + Float(q) * 0.7, 0.7 + Float(q % 3) * 0.35, 0)
                let bob = SCNAction.sequence([.moveBy(x: 0, y: 0.35, z: 0, duration: 0.9 + Double(q) * 0.1), .moveBy(x: 0, y: -0.35, z: 0, duration: 0.9 + Double(q) * 0.1)])
                f.runAction(.repeatForever(bob))
                orbit.eulerAngles = SCNVector3(0, Float(q) * 1.9, 0)
                orbit.addChildNode(f)
                let turn: CGFloat = (q % 2 == 0 ? 2 : -2) * CGFloat.pi
                orbit.runAction(.repeatForever(.rotateBy(x: 0, y: turn, z: 0, duration: 9 + Double(q) * 2.5)))
                fliesN.addChildNode(orbit)
            }
        }
    }

    // MARK: blob effects
    private func trailSys(_ on: SCNNode, img: UIImage, life: CGFloat, size: CGFloat, vel: CGFloat, spread: CGFloat, grav: Float, color: UIColor, add: Bool) -> SCNParticleSystem {
        let ps = SCNParticleSystem()
        ps.particleImage = img; ps.birthRate = 0
        ps.particleLifeSpan = life; ps.particleLifeSpanVariation = life * 0.4
        ps.particleSize = size; ps.particleSizeVariation = size * 0.5
        ps.particleVelocity = vel; ps.particleVelocityVariation = vel * 0.5
        ps.emittingDirection = SCNVector3(0, 1, 0); ps.spreadingAngle = spread
        ps.acceleration = SCNVector3(0, grav, 0)
        ps.particleColor = color
        ps.blendMode = add ? .additive : .alpha
        ps.emitterShape = SCNSphere(radius: 0.16); ps.birthLocation = .volume
        let op = CAKeyframeAnimation(); op.values = [0.0, 1.0, 0.0]; op.keyTimes = [0, 0.15, 1]
        ps.propertyControllers = [.opacity: SCNParticlePropertyController(animation: op)]
        on.addParticleSystem(ps)
        return ps
    }

    private func buildFX() {
        scene.rootNode.addChildNode(trailN)
        sparkN.position = SCNVector3(0, 0.42, 0); blob.root.addChildNode(sparkN)
        var dc = rgb(150, 210, 100, 0.85), ds: CGFloat = 0.08, add = false, soft = false
        switch key {
        case "ice": dc = UIColor(white: 1, alpha: 0.9); ds = 0.1
        case "desert", "coast": dc = rgb(222, 190, 130, 0.8); ds = 0.16; soft = true
        case "forest": dc = rgb(120, 92, 60, 0.8); ds = 0.12; soft = true
        case "meadow": dc = rgb(150, 118, 80, 0.8); ds = 0.12; soft = true
        case "lava": dc = rgb(255, 140, 50); ds = 0.07; add = true
        case "toxic": dc = rgb(140, 255, 90, 0.8); ds = 0.07; add = true
        case "factory": dc = rgb(255, 200, 90); ds = 0.05; add = true
        case "storm": dc = rgb(190, 196, 210, 0.7); ds = 0.14; soft = true
        case "space": dc = rgb(140, 220, 255); ds = 0.06; add = true
        case "void": dc = rgb(255, 140, 240); ds = 0.06; add = true
        default: break
        }
        dust = trailSys(trailN, img: Tex.dot(soft), life: soft ? 0.9 : 0.6, size: ds, vel: soft ? 0.7 : 1.6, spread: 55, grav: soft ? 0.2 : -4, color: dc, add: add)
        spray = trailSys(trailN, img: Tex.dot(false), life: 0.6, size: 0.07, vel: 2.6, spread: 35, grav: -9, color: th.liquidGlow > 0 ? th.water : UIColor(white: 1, alpha: 0.9), add: th.liquidGlow > 0)
        sparkle = trailSys(sparkN, img: Tex.dot(), life: 0.45, size: 0.14, vel: 0.2, spread: 180, grav: 0, color: UIColor(white: 1, alpha: 0.8), add: true)
        let rm = SCNMaterial()
        rm.lightingModel = .constant; rm.diffuse.contents = Tex.ring()
        rm.blendMode = .alpha; rm.writesToDepthBuffer = false; rm.isDoubleSided = true
        for _ in 0..<8 {
            let n = SCNNode(geometry: SCNPlane(width: 1, height: 1)); n.geometry?.firstMaterial = rm
            n.eulerAngles = SCNVector3(-Float.pi / 2, 0, 0); n.renderingOrder = 8; n.castsShadow = false; n.isHidden = true
            scene.rootNode.addChildNode(n); rings.append((n, 9))
        }
    }

    private func effects(_ g: Game, _ dt: Float) {
        let b = g.b, sp = hypot(b.vx, b.vz)
        let c = C.S[safe: b.hint]
        let alive = b.dead <= 0 && b.tube == nil
        let wet = alive && b.on && (c?.water ?? false)
        trailN.position = SCNVector3(b.x, b.y + 0.08, b.z)
        dust.birthRate = alive && b.on && !wet && sp > 1.2 ? CGFloat(min(70, sp * 7)) : 0
        spray.birthRate = wet && sp > 0.4 ? CGFloat(20 + min(60, sp * 9)) : 0
        sparkle.birthRate = alive && sp > 7 ? CGFloat(min(80, (sp - 7) * 25)) : 0
        ringT -= dt
        if wet && ringT <= 0, let c = c {
            ringT = sp > 1 ? 0.22 : 0.6
            let y = c.river ? c.y - 0.005 : b.y + 0.07
            ringK = (ringK + 1) % rings.count
            rings[ringK].0.position = SCNVector3(b.x, y, b.z); rings[ringK].1 = 0
        }
        for k in rings.indices {
            rings[k].1 += dt
            let a = rings[k].1 / 1.1, n = rings[k].0
            if a >= 1 { n.isHidden = true; continue }
            n.isHidden = false
            let sc = 0.5 + 1.9 * a
            n.scale = SCNVector3(sc, sc, sc); n.opacity = CGFloat((1 - a) * 0.75)
        }
    }

    /// A burst of confetti across the track at distance s.
    func confetti(at s: Float, big: Bool) {
        let p = C.at(s, 0), w = C.sample(s).w
        let n = SCNNode(); n.position = SCNVector3(p.x, p.y + 1.4, p.z)
        for col in [rgb(255, 84, 92), rgb(255, 214, 64), rgb(80, 210, 255), rgb(120, 240, 120), rgb(200, 130, 255)] {
            let ps = SCNParticleSystem()
            ps.particleImage = Tex.dot(false)
            ps.birthRate = big ? 90 : 40; ps.emissionDuration = 0.1; ps.loops = false
            ps.particleLifeSpan = 2.0; ps.particleLifeSpanVariation = 0.6
            ps.particleSize = 0.06; ps.particleSizeVariation = 0.02
            ps.particleVelocity = big ? 9 : 7; ps.particleVelocityVariation = 3
            ps.emittingDirection = SCNVector3(0, 1, 0); ps.spreadingAngle = 40
            ps.acceleration = SCNVector3(0, -7, 0); ps.dampingFactor = 1.2
            ps.particleColor = col
            ps.emitterShape = SCNBox(width: CGFloat(w), height: 0.1, length: 0.5, chamferRadius: 0); ps.birthLocation = .volume
            ps.blendMode = .alpha
            n.addParticleSystem(ps)
        }
        n.eulerAngles = SCNVector3(0, C.sample(s).hd, 0)
        scene.rootNode.addChildNode(n)
        // left in place: taking the node away while its last particles are still alive can crash the renderer
    }

    /// Drops the costliest effects when the phone cannot hold its frame rate. 0 full, 1 no blur or contact shading, 2 lighter shadows too.
    func setQuality(_ q: Int) {
        guard let c = cam.camera else { return }
        if q >= 1 { c.screenSpaceAmbientOcclusionIntensity = 0 }
        if q >= 2, let l = sun.light { l.shadowMapSize = CGSize(width: 1024, height: 1024); l.shadowSampleCount = 4 }
    }

    // MARK: per frame
    func update(_ g: Game, _ dt: Float) {
        tSec += dt
        for (m, su, sv) in waterMats {
            let tr = SCNMatrix4MakeTranslation(tSec * su, tSec * sv, 0)
            m.normal.contentsTransform = SCNMatrix4Mult(SCNMatrix4MakeScale(1, 1, 1), tr)
        }
        for m in fallMats { m.diffuse.contentsTransform = SCNMatrix4MakeTranslation(0, -tSec * 1.6, 0); m.emission.contentsTransform = m.diffuse.contentsTransform }
        for (m, su, sv) in scrollMats { m.diffuse.contentsTransform = SCNMatrix4MakeTranslation(tSec * su, tSec * sv, 0); m.emission.contentsTransform = m.diffuse.contentsTransform }
        for (n, sp) in spinners where sp != 0 { n.eulerAngles.y += sp * dt }
        for (pw, n) in powNodes {
            n.isHidden = pw.got
            let p = C.at(pw.s, pw.u)
            n.position = SCNVector3(p.x, p.y + 0.62 + sin(tSec * 2.6 + pw.s) * 0.1, p.z)
        }
        for (h, piv) in hamNodes { piv.eulerAngles = SCNVector3(0, 0, asin(max(-0.99, min(0.99, h.u / 3.0)))) }
        for (zn, slab) in acidNodes {
            let k = Game.acidK(zn, g.t), mid = C.sample((zn.s0 + zn.s1) / 2)
            slab.position.y = mid.y - 0.85 + k * 0.85
        }
        for (k, n) in crumbleNodes {
            if let st = g.crumble[k] {
                if st.gone {
                    let f = 3.2 - st.goneT
                    n.position = SCNVector3(0, -f * f * 6, 0)
                    n.opacity = CGFloat(max(0, 1 - f / 0.8))
                } else {
                    n.position = SCNVector3(Float.random(in: -0.04...0.04), 0, Float.random(in: -0.04...0.04))
                    n.opacity = 1
                }
            } else { n.position = SCNVector3(0, 0, 0); n.opacity = 1 }
        }
        if g.ci != shownCi {
            shownCi = g.ci
            for (k, m) in checkMats.enumerated() {
                let on = k <= g.ci
                m.diffuse.contents = on ? rgb(56, 150, 70) : rgb(176, 48, 40)
                m.emission.contents = on ? rgb(20, 70, 30) : rgb(50, 10, 8)
            }
        }
        goalMat.emission.intensity = CGFloat(0.35 + 0.25 * sin(tSec * 4))
    }

    /// Blob, camera and sun follow the ball.
    func follow(_ g: Game, _ dt: Float, title: Bool) {
        let b = g.b
        let inTube = b.tube != nil
        blob.root.position = SCNVector3(b.x, b.y + (inTube ? 0.05 : 0), b.z)
        let target = SIMD3<Float>(b.x, max(b.y, b.refY - 3), b.z)
        let c = C.sample(b.s + 3)
        var want = c.hd
        if !camInit { camYaw = want; camT = target; camInit = true }
        var d = want - camYaw
        while d > .pi { d -= 2 * .pi }
        while d < -.pi { d += 2 * .pi }
        camYaw += d * min(1, dt * (title ? 0.8 : 1.6))
        want = camYaw
        let k = min(1, dt * 5)
        camT += (target - camT) * k
        // speed is eased so a knock, a respawn or the chute never snaps the zoom
        let plunging = b.tube?.type == "plunge"
        camSp += ((plunging ? 14 : sqrt(b.vx * b.vx + b.vz * b.vz)) - camSp) * min(1, dt * 2.5)
        let dist: Float = (title ? 16 : 13.5) + min(3.5, camSp * 0.3)
        // over a plunge the camera swings almost overhead so the cliff behind never blocks the view, then eases back
        var steep: Float = plunging ? 1 : 0
        if !plunging {
            for zn in C.zones where zn.type == "plunge" && b.s >= zn.s1 && b.s < zn.s1 + 14 { steep = max(steep, 1 - (b.s - zn.s1) / 14) }
        }
        camSteep += (steep - camSteep) * min(1, dt * 4)
        let back = SIMD3<Float>(-sin(want), 0, -cos(want))
        let bk = 0.78 + (0.1 - 0.78) * camSteep, upk = 0.63 + (1.02 - 0.63) * camSteep
        let pos = camT + back * (dist * bk) + SIMD3<Float>(0, dist * upk, 0)
        cam.position = V(pos)
        cam.look(at: V(camT + SIMD3<Float>(sin(want), 0, cos(want)) * (3.2 - 2.7 * camSteep)), up: SCNVector3(0, 1, 0), localFront: SCNVector3(0, 0, -1))
        sun.simdPosition = camT - sun.simdWorldFront * 60
        birdsN.simdPosition = camT
        fliesN.simdPosition += (camT - fliesN.simdPosition) * min(1, dt * 0.8)
        let riding = b.tube != nil
        blobShadow.isHidden = riding || b.dead > 0
        if !blobShadow.isHidden {
            let gy = b.on ? b.y : min(b.y, b.refY)
            let hgt = max(0, b.y - gy)
            blobShadow.position = SCNVector3(b.x, gy + 0.03, b.z)
            let sc = 1 / (1 + hgt * 0.3)
            blobShadow.scale = SCNVector3(sc, sc, sc); blobShadow.opacity = CGFloat(sc)
        }
        blob.surface(wet: b.on && (C.S[safe: b.hint]?.water ?? false), dusty: key == "desert" && b.on && !riding, dt)
        effects(g, dt)
    }
}
