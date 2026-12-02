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
    private var bumpNodes: [(Bump, SCNNode, SCNMaterial)] = []
    private var hamNodes: [(Ham, SCNNode)] = []
    private var spikeNodes: [(Zone, SCNNode, SCNMaterial)] = []
    private var acidNodes: [(Zone, SCNNode)] = []
    private var moverNodes: [(Zone, SCNNode)] = []
    private var liftNodes: [(Zone, SCNNode)] = []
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
    private var tx0: Float = 0, tz0: Float = 0, tst: Float = 2.5
    private var tnx = 0, tnz = 0

    private var camYaw: Float = 0
    var yaw: Float { return camYaw }
    private var camT = SIMD3<Float>(0, 0, 0)
    private var camInit = false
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
                let (k, d) = nearestCoarse(x, z), c = C.S[k]
                let near = c.w / 2 + 4
                let noise = sin(x * 0.21) * sin(z * 0.17) * 1.3 + sin(x * 0.07 + z * 0.05) * 1.6 + sin(x * 0.5 + z * 0.43) * 0.3
                var h = c.y - 9 + noise + max(0, d - near) * 0.3
                h = min(h, c.y - 2.5)
                if d < near + 2 { h = min(h, c.y - 7.5 + noise * 0.3) }
                tg[j * tnx + i] = h
                liq[j * tnx + i] = c.y - 9 + th.liquidUp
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
        let kind: String = key == "ice" ? "snow" : key == "desert" ? "sand" : key == "factory" ? "metal" : key == "lava" ? "basalt" : key == "space" ? "tech" : key == "void" ? "crystal" : key == "storm" ? "slate" : key == "toxic" ? "stone" : "grass"
        let fm = pbr(Tex.surface(key + "-floor", th.floor, th.floor2, kind), rough: 0.9)
        fm.diffuse.contentsTransform = SCNMatrix4MakeScale(1, 1, 1)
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
        if c.gap || c.tube >= 0 { return nil }
        if Float(i) * DS >= C.goalS { return "goal" }
        if c.surf == .crumble { return "crumble" }
        if c.river { return "riverbed" }
        if c.water { return "stream" }
        if c.hz >= 0 { return C.zones[c.hz].type == "spikes" ? "spikes" : "acidbed" }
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
        case "ice": let m = pbr(Tex.surface("ice2", rgb(150, 196, 236), rgb(200, 228, 250), "snow"), rough: 0.08); m.metalness.contents = 0.05; return m
        case "conv", "side":
            let m = pbr(Tex.stripes(rgb(36, 38, 46), rgb(255, 190, 60), chevron: false), rough: 0.55)
            scrollMats.append((m, 0, k == "conv" ? -0.6 : 0.6)); return m
        case "boost":
            let m = pbr(Tex.stripes(rgb(60, 40, 10), rgb(255, 214, 60), chevron: true), rough: 0.4)
            m.emission.contents = Tex.stripes(UIColor.black, rgb(255, 170, 30), chevron: true); m.emission.intensity = 1.2
            scrollMats.append((m, 0, 1.2)); return m
        case "pipe": return pbr(Tex.surface("pipe", rgb(150, 176, 210), rgb(190, 210, 236), "tech"), rough: 0.35, metal: 0.45)
        case "riverbed", "stream": return pbr(Tex.surface("bed", rgb(96, 110, 120), rgb(130, 140, 140), "stone"), rough: 0.7)
        case "crumble": return pbr(Tex.surface("crumble", rgb(196, 160, 120), rgb(160, 120, 90), "stone"), rough: 0.9)
        case "spikes": let m = pbr(Tex.surface("spk", rgb(70, 74, 86), rgb(96, 100, 112), "metal"), rough: 0.4, metal: 0.6); return m
        case "acidbed": return pbr(Tex.surface("acb", rgb(60, 50, 60), rgb(90, 70, 90), "stone"), rough: 0.6)
        case "goal": let m = pbr(Tex.stripes(rgb(255, 214, 70), rgb(255, 245, 190), chevron: false), rough: 0.3, metal: 0.3); m.emission.contents = rgb(255, 190, 40); m.emission.intensity = 0.4; goalMat = m; return m
        default: return pbr(Tex.surface(key, th.top, th.top2, topKind), rough: key == "space" || key == "factory" ? 0.45 : 0.85, metal: key == "factory" ? 0.3 : 0)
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
            let m = pbr(Tex.rock(key, th.cliff, th.cliff2), rough: 0.95)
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
        m.diffuse.contents = th.water
        m.roughness.contents = 0.05
        m.metalness.contents = 0.0
        m.transparency = 0.82
        m.normal.contents = Tex.waterNormal(); m.normal.wrapS = .repeat; m.normal.wrapT = .repeat; m.normal.intensity = 0.8
        if key == "toxic" || key == "lava" || key == "void" || key == "space" { m.emission.contents = th.water; m.emission.intensity = 0.5 }
        m.writesToDepthBuffer = false
        waterMats.append((m, scroll.0, scroll.1))
        return m
    }

    private func fallMat() -> SCNMaterial {
        let m = SCNMaterial()
        m.lightingModel = .physicallyBased
        m.diffuse.contents = Tex.streaks(); m.diffuse.wrapS = .repeat; m.diffuse.wrapT = .repeat
        m.multiply.contents = th.water.withAlphaComponent(1)
        m.emission.contents = Tex.streaks(); m.emission.intensity = key == "lava" || key == "toxic" ? 1.1 : 0.35
        m.roughness.contents = 0.2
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
                let k = Float(q) / 8, o = 0.15 + 0.9 * sqrt(k)
                row.append(p + out * o + SIMD3<Float>(0, -drop[r] * k, 0))
                uv.append(CGPoint(x: CGFloat(Float(r) * 0.25), y: CGFloat(-drop[r] * k * 0.35)))
            }
            rows.append(row); uvs.append(uv)
        }
        let m = Mesh(); m.grid(rows, uvs) { _, _ in out }
        if let n = m.node(fallMat()) { n.renderingOrder = 10; n.castsShadow = false; scene.rootNode.addChildNode(n) }
        // mist and splash where it lands, and a frothy lip
        let mid = lip[lip.count / 2] + out * 1.0 + SIMD3<Float>(0, -drop[lip.count / 2], 0)
        let w = simd_length(lip[lip.count - 1] - lip[0]) + 0.6
        let mistC: UIColor = th.liquidGlow > 0 ? th.water.withAlphaComponent(0.35) : UIColor(white: 1, alpha: 0.4)
        particles(V(mid + SIMD3<Float>(0, 0.4, 0)), w: w, color: mistC, rate: 40, life: 1.6, size: 0.9, up: 1.2, grow: true)
        particles(V(mid + SIMD3<Float>(0, 0.2, 0)), w: w, color: UIColor(white: 1, alpha: 0.8), rate: 50, life: 0.7, size: 0.12, up: 3.2, grow: false)
        let lipC = lip[lip.count / 2] + out * 0.12
        particles(V(lipC), w: w * 0.9, color: UIColor(white: 1, alpha: 0.55), rate: 20, life: 0.5, size: 0.15, up: 0.8, grow: false)
        let pool = SCNNode(geometry: SCNCylinder(radius: CGFloat(w * 0.55), height: 0.02))
        let pm = pbr(UIColor(white: 1, alpha: 0.55), rough: 0.3); pm.transparency = 0.6; pm.writesToDepthBuffer = false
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
            foam.transparency = 0.75; foam.isDoubleSided = true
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
        let m = pbr(on ? rgb(120, 255, 150) : rgb(70, 90, 110), rough: 0.3)
        m.emission.contents = on ? rgb(80, 255, 120) : rgb(20, 30, 40)
        return m
    }

    private func buildItems() {
        let S = C.S
        // checkpoints
        for s in C.checks {
            let c = C.sample(s), f = frameOf(c), hw = c.w / 2
            let g = SCNNode()
            let post = pbr(rgb(230, 230, 236), rough: 0.35, metal: 0.4)
            for sd: Float in [-1, 1] {
                let p = SCNNode(geometry: SCNCylinder(radius: 0.08, height: 2.0)); p.geometry?.firstMaterial = post
                p.position = SCNVector3(sd * (hw + 0.25), 1.0, 0); g.addChildNode(p)
            }
            let bar = SCNNode(geometry: SCNBox(width: CGFloat(c.w + 0.7), height: 0.28, length: 0.12, chamferRadius: 0.06))
            let bm = gateMat(false); checkMats.append(bm); bar.geometry?.firstMaterial = bm
            bar.position = SCNVector3(0, 2.0, 0); g.addChildNode(bar)
            let line = SCNNode(geometry: SCNBox(width: CGFloat(c.w), height: 0.02, length: 0.18, chamferRadius: 0)); line.geometry?.firstMaterial = bm
            line.position = SCNVector3(0, 0.02, 0); g.addChildNode(line)
            g.position = SCNVector3(c.x, c.y, c.z); g.eulerAngles = SCNVector3(0, c.hd, 0)
            _ = f
            scene.rootNode.addChildNode(g)
        }
        // goal arch and beam
        if C.goalS < 1e8 {
            let c = C.sample(C.goalS + 1.5), hw = c.w / 2
            let am = pbr(rgb(255, 214, 70), rough: 0.2, metal: 0.8); am.emission.contents = rgb(255, 170, 30); am.emission.intensity = 0.6
            let holder = SCNNode(); holder.position = SCNVector3(c.x, c.y, c.z); holder.eulerAngles = SCNVector3(0, c.hd, 0)
            let ring = SCNNode(geometry: SCNTorus(ringRadius: CGFloat(hw + 0.5), pipeRadius: 0.14)); ring.geometry?.firstMaterial = am
            ring.eulerAngles = SCNVector3(Float.pi / 2, 0, 0); holder.addChildNode(ring)
            let beam = SCNNode(geometry: SCNCylinder(radius: CGFloat(hw), height: 14))
            let bmm = SCNMaterial(); bmm.lightingModel = .constant
            bmm.diffuse.contents = Tex.img(4, 64) { g in
                let cs = CGColorSpaceCreateDeviceRGB()
                let gr = CGGradient(colorsSpace: cs, colors: [UIColor(red: 1, green: 0.85, blue: 0.3, alpha: 0).cgColor, UIColor(red: 1, green: 0.85, blue: 0.3, alpha: 0.35).cgColor] as CFArray, locations: [0, 1])!
                g.drawLinearGradient(gr, start: .zero, end: CGPoint(x: 0, y: 64), options: [])
            }
            bmm.blendMode = .add; bmm.writesToDepthBuffer = false; bmm.isDoubleSided = true
            beam.geometry?.firstMaterial = bmm
            beam.position = SCNVector3(0, 7, 1.5)
            holder.addChildNode(beam)
            let gl = SCNLight(); gl.type = .omni; gl.color = rgb(255, 200, 90); gl.intensity = 900; gl.attenuationEndDistance = 9
            let gn = SCNNode(); gn.light = gl; gn.position = SCNVector3(0, 1.5, 1.5); holder.addChildNode(gn)
            scene.rootNode.addChildNode(holder)
            spinners.append((ring, 0))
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
        // bumpers
        for bp in C.bumps {
            let p = C.at(bp.s, bp.u)
            let n = SCNNode()
            let base = SCNNode(geometry: SCNCylinder(radius: 0.32, height: 0.32)); base.geometry?.firstMaterial = pbr(rgb(110, 90, 170), rough: 0.3, metal: 0.6)
            base.position = SCNVector3(0, 0.16, 0); n.addChildNode(base)
            let top = SCNNode(geometry: SCNCylinder(radius: 0.3, height: 0.06))
            let tm = pbr(rgb(255, 80, 200), rough: 0.25); tm.emission.contents = rgb(255, 60, 190); tm.emission.intensity = 0.5
            top.geometry?.firstMaterial = tm; top.position = SCNVector3(0, 0.34, 0); n.addChildNode(top)
            let ring = SCNNode(geometry: SCNTorus(ringRadius: 0.32, pipeRadius: 0.04)); ring.geometry?.firstMaterial = pbr(UIColor.white, rough: 0.2, metal: 0.8)
            ring.position = SCNVector3(0, 0.2, 0); n.addChildNode(ring)
            n.position = SCNVector3(p.x, p.y, p.z)
            scene.rootNode.addChildNode(n)
            bumpNodes.append((bp, n, tm))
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
        // spikes, acid, wind, movers, lifts, tubes
        for zn in C.zones {
            let a = C.idx(zn.s0), b = C.idx(zn.s1)
            switch zn.type {
            case "spikes":
                let holder = SCNNode(); let sm = pbr(rgb(230, 232, 240), rough: 0.25, metal: 0.9)
                let plate = pbr(rgb(60, 60, 70), rough: 0.5, metal: 0.6)
                var r = a
                while r <= b {
                    let c = S[r], hw = c.w / 2
                    var u = -hw + 0.35
                    while u < hw - 0.2 {
                        let p = pt(c, u, c.y)
                        let cone = SCNNode(geometry: SCNCone(topRadius: 0, bottomRadius: 0.09, height: 0.42)); cone.geometry?.firstMaterial = sm
                        cone.position = SCNVector3(p.x, p.y - 0.25, p.z); holder.addChildNode(cone)
                        u += 0.55
                    }
                    r += 2
                }
                _ = plate
                let warn = SCNMaterial(); warn.lightingModel = .constant; warn.diffuse.contents = rgb(255, 60, 40); warn.transparency = 0
                let glow = SCNNode()
                let mid = S[(a + b) / 2]
                let gp = SCNNode(geometry: SCNBox(width: CGFloat(mid.w), height: 0.02, length: CGFloat(zn.s1 - zn.s0), chamferRadius: 0)); gp.geometry?.firstMaterial = warn
                gp.position = SCNVector3(mid.x, mid.y + 0.03, mid.z); gp.eulerAngles = SCNVector3(0, mid.hd, 0); glow.addChildNode(gp)
                scene.rootNode.addChildNode(glow)
                scene.rootNode.addChildNode(holder)
                spikeNodes.append((zn, holder, warn))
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
            case "mover":
                let c = S[a], n = SCNNode(geometry: SCNBox(width: CGFloat(c.w), height: 0.45, length: 2, chamferRadius: 0.1))
                let m = pbr(Tex.stripes(rgb(150, 160, 176), rgb(255, 196, 50), chevron: false), rough: 0.4, metal: 0.5)
                n.geometry?.firstMaterial = m; n.castsShadow = true
                n.eulerAngles = SCNVector3(0, c.hd, 0)
                scene.rootNode.addChildNode(n); moverNodes.append((zn, n))
            case "lift":
                let c = S[min(S.count - 1, a + 2)], n = SCNNode(geometry: SCNBox(width: CGFloat(c.w), height: 0.4, length: CGFloat(zn.s1 - zn.s0), chamferRadius: 0.08))
                n.geometry?.firstMaterial = pbr(Tex.stripes(rgb(120, 140, 130), rgb(255, 210, 60), chevron: false), rough: 0.45, metal: 0.5)
                n.eulerAngles = SCNVector3(0, c.hd, 0); n.castsShadow = true
                scene.rootNode.addChildNode(n); liftNodes.append((zn, n))
                let rail = pbr(rgb(90, 96, 110), rough: 0.35, metal: 0.8)
                let midS = (zn.s0 + zn.s1) / 2
                for sd: Float in [-1, 1] {
                    let p = C.at(midS, sd * (c.w / 2 + 0.25))
                    let ty = terrainY(p.x, p.z), h = zn.top + 1.5 - ty
                    let post = SCNNode(geometry: SCNBox(width: 0.18, height: CGFloat(h), length: 0.18, chamferRadius: 0.02)); post.geometry?.firstMaterial = rail
                    post.position = SCNVector3(p.x, ty + h / 2, p.z); scene.rootNode.addChildNode(post)
                }
            case "tube":
                buildTube(a, b)
            default: break
            }
        }
        // warp portals
        for w in C.warps {
            for s in [w.s0, w.s1] {
                let c = C.sample(s), p = C.at(s, 0)
                let ring = SCNNode(geometry: SCNTorus(ringRadius: 0.62, pipeRadius: 0.08))
                let m = pbr(rgb(180, 120, 255), rough: 0.2, metal: 0.6); m.emission.contents = rgb(170, 100, 255); m.emission.intensity = 1.0
                ring.geometry?.firstMaterial = m
                let holder = SCNNode(); holder.position = SCNVector3(p.x, p.y + 0.7, p.z); holder.eulerAngles = SCNVector3(0, c.hd, 0)
                ring.eulerAngles = SCNVector3(Float.pi / 2, 0, 0); holder.addChildNode(ring)
                let disc = SCNNode(geometry: SCNCylinder(radius: 0.55, height: 0.02))
                let dm = SCNMaterial(); dm.lightingModel = .constant; dm.diffuse.contents = rgb(120, 60, 220); dm.blendMode = .add; dm.writesToDepthBuffer = false
                disc.geometry?.firstMaterial = dm; disc.eulerAngles = SCNVector3(Float.pi / 2, 0, 0); holder.addChildNode(disc)
                scene.rootNode.addChildNode(holder)
                spinners.append((ring, 3))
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
    private func propNode(_ k: Int) -> SCNNode {
        let n = SCNNode(), v = rnf(k, 7)
        func add(_ g: SCNGeometry, _ m: SCNMaterial, _ p: SCNVector3, _ s: SCNVector3 = SCNVector3(1, 1, 1)) { let c = SCNNode(geometry: g); c.geometry?.firstMaterial = m; c.position = p; c.scale = s; n.addChildNode(c) }
        let rockM = pbr(Tex.rock(key, th.cliff, th.cliff2), rough: 0.95)
        if v < 0.25 {
            let r = 0.5 + rnf(k, 3) * 1.1, g = SCNSphere(radius: CGFloat(r)); g.segmentCount = 7
            add(g, rockM, SCNVector3(0, r * 0.35, 0), SCNVector3(1.3, 0.75, 1.0))
            return n
        }
        switch th.props {
        case "trees":
            let h = 1.4 + v * 1.6
            add(SCNCylinder(radius: 0.14, height: CGFloat(h)), pbr(rgb(110, 76, 48)), SCNVector3(0, h / 2, 0))
            let leaf = [pbr(rgb(64, 146, 58), rough: 0.8), pbr(rgb(86, 170, 70), rough: 0.8), pbr(rgb(52, 128, 50), rough: 0.8)]
            for (q, o) in [(0, SIMD3<Float>(0, 0, 0)), (1, SIMD3<Float>(-0.45, -0.3, 0.2)), (2, SIMD3<Float>(0.45, -0.25, -0.2)), (1, SIMD3<Float>(0.1, 0.45, 0.1))] {
                let g = SCNSphere(radius: 0.75); g.segmentCount = 12
                add(g, leaf[q], SCNVector3(o.x, h + o.y, o.z))
            }
        case "pines":
            let h = 2 + v * 2
            add(SCNCylinder(radius: 0.13, height: 0.8), pbr(rgb(100, 70, 46)), SCNVector3(0, 0.4, 0))
            for q in 0..<3 {
                let r = Float(1.0 - Double(q) * 0.25), y = 0.6 + Float(q) * h * 0.28
                add(SCNCone(topRadius: 0, bottomRadius: CGFloat(r), height: CGFloat(h * 0.5)), pbr(rgb(40, 100, 70), rough: 0.85), SCNVector3(0, y + h * 0.25, 0))
                add(SCNCone(topRadius: 0, bottomRadius: CGFloat(r * 0.55), height: CGFloat(h * 0.22)), pbr(UIColor.white, rough: 0.6), SCNVector3(0, y + h * 0.42, 0))
            }
        case "cacti":
            let h = 1.6 + v * 1.8, gm = pbr(rgb(64, 150, 76), rough: 0.7)
            add(SCNCapsule(capRadius: 0.22, height: CGFloat(h)), gm, SCNVector3(0, h / 2, 0))
            add(SCNCapsule(capRadius: 0.14, height: 0.9), gm, SCNVector3(0.42, h * 0.55, 0))
            add(SCNCapsule(capRadius: 0.14, height: 0.4), gm, SCNVector3(0.26, h * 0.4, 0), SCNVector3(1, 1, 1))
            if v > 0.6 { add(SCNCapsule(capRadius: 0.13, height: 0.8), gm, SCNVector3(-0.4, h * 0.65, 0)) }
        case "mushrooms":
            let h = 0.8 + v * 1.6
            add(SCNCylinder(radius: 0.14, height: CGFloat(h)), pbr(rgb(220, 210, 190)), SCNVector3(0, h / 2, 0))
            let cm = pbr(rgb(160, 60, 200), rough: 0.5); cm.emission.contents = rgb(120, 255, 80); cm.emission.intensity = 0.25
            add(SCNSphere(radius: 0.7), cm, SCNVector3(0, h, 0), SCNVector3(1, 0.45, 1))
        case "pipes":
            let h = 2 + v * 4, mm = pbr(rgb(120, 130, 126), rough: 0.35, metal: 0.8)
            add(SCNCylinder(radius: 0.5, height: CGFloat(h)), mm, SCNVector3(0, h / 2, 0))
            let rm = pbr(rgb(60, 255, 160)); rm.emission.contents = rgb(60, 255, 160); rm.emission.intensity = 1.2
            add(SCNTorus(ringRadius: 0.52, pipeRadius: 0.06), rm, SCNVector3(0, h * 0.7, 0))
            add(SCNCylinder(radius: 0.18, height: 2.2), mm, SCNVector3(0.8, h * 0.4, 0), SCNVector3(1, 1, 1))
        case "obsidian":
            let h = 1.5 + v * 3, om = pbr(rgb(30, 24, 28), rough: 0.15, metal: 0.3); om.emission.contents = rgb(120, 30, 0); om.emission.intensity = 0.4
            add(SCNPyramid(width: 0.9, height: CGFloat(h), length: 0.8), om, SCNVector3(0, 0, 0))
            add(SCNPyramid(width: 0.5, height: CGFloat(h * 0.6), length: 0.5), om, SCNVector3(0.5, 0, 0.3))
        case "ruins":
            let h = 1.2 + v * 2.6, sm = pbr(rgb(130, 134, 150), rough: 0.9)
            add(SCNCylinder(radius: 0.3, height: CGFloat(h)), sm, SCNVector3(0, h / 2, 0))
            add(SCNBox(width: 0.8, height: 0.25, length: 0.8, chamferRadius: 0.04), sm, SCNVector3(0, h + 0.12, 0))
        case "antennas":
            let h = 2 + v * 3, mm = pbr(rgb(170, 180, 200), rough: 0.3, metal: 0.8)
            add(SCNCylinder(radius: 0.06, height: CGFloat(h)), mm, SCNVector3(0, h / 2, 0))
            add(SCNCone(topRadius: 0.6, bottomRadius: 0.05, height: 0.3), mm, SCNVector3(0, h, 0))
            let lm = SCNMaterial(); lm.lightingModel = .constant; lm.diffuse.contents = rgb(255, 60, 60); lm.emission.contents = rgb(255, 60, 60)
            add(SCNSphere(radius: 0.08), lm, SCNVector3(0, h + 0.25, 0))
        case "crystals":
            let h = 1.2 + v * 2.5, cm = pbr(rgb(255, 120, 230), rough: 0.1, metal: 0.2); cm.emission.contents = rgb(255, 80, 220); cm.emission.intensity = 0.8; cm.transparency = 0.9
            add(SCNPyramid(width: 0.5, height: CGFloat(h), length: 0.5), cm, SCNVector3(0, 0, 0))
            add(SCNPyramid(width: 0.35, height: CGFloat(h * 0.6), length: 0.35), cm, SCNVector3(0.35, 0, 0.2))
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
        for (i, c) in C.S.enumerated() {
            if c.gap || c.tube >= 0 || c.zone >= 0 || c.water || c.river || c.surf != .grass { continue }
            let hw = c.w / 2
            for side: Float in [-1, 1] {
                let k = i * 2 + (side > 0 ? 1 : 0)
                if rnf(k, 21) > density { continue }
                let u = side * (hw - 0.12 + rnf(k, 22) * SHO * 0.6)
                let gp = pt(c, u, hAt(c, u))
                let h0 = hMin + rnf(k, 23) * (hMax - hMin)
                for j in 0..<blades {
                    let a = rnf(k * 7 + j, 24) * 6.283, r = rnf(k * 7 + j, 25) * 0.09
                    let o = gp + SIMD3<Float>(cos(a) * r, -0.02, sin(a) * r)
                    let la = rnf(k * 7 + j, 26) * 6.283, lean = 0.06 + rnf(k * 7 + j, 27) * 0.1
                    let h = h0 * (0.7 + rnf(k * 7 + j, 28) * 0.4)
                    let tp = o + SIMD3<Float>(cos(la) * lean, h, sin(la) * lean)
                    let pa = SIMD3<Float>(-sin(a), 0, cos(a)) * bw
                    tri(o - pa, o + pa, tp, 0, 0.02, 0.02, 0.98)
                }
                if flowers && rnf(k, 29) < 0.35 {
                    let pc = 1 + Int(rnf(k, 30) * 5) % 5
                    let ctr = gp + SIMD3<Float>(0, h0 * 0.9, 0), pr: Float = 0.07
                    for q in 0..<5 {
                        let a0 = Float(q) / 5 * 6.283, a1 = a0 + 0.9
                        tri(ctr, ctr + SIMD3<Float>(cos(a0) * pr, 0.01, sin(a0) * pr), ctr + SIMD3<Float>(cos(a1) * pr, 0.01, sin(a1) * pr), pc, 0.98, 0.98, 0.98)
                    }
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
        m.lightingModel = glow ? .constant : .lambert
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
        while placed < 150 && k < 2500 {
            k += 1
            let x = x0 + rnf(k, 1) * w, z = z0 + rnf(k, 2) * h
            let (i, d) = nearestCoarse(x, z), c = C.S[i]
            if d < c.w / 2 + 3.5 || d > 40 { continue }
            let ty = terrainY(x, z)
            if ty > c.y - 2.5 { continue }
            let liqY = c.y - 9 + th.liquidUp
            if ty < liqY + 0.1 && th.liquidUp > -2.5 { continue }
            let n = propNode(k)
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
        let mm = pbr(Tex.mix(th.cliff2, th.fog, 0.35), rough: 1)
        let snow = pbr(key == "lava" ? rgb(255, 110, 40) : key == "void" ? rgb(255, 120, 230) : UIColor.white, rough: 0.7)
        if key == "lava" || key == "void" { snow.emission.contents = snow.diffuse.contents; snow.emission.intensity = 0.8 }
        for q in 0..<18 {
            let an = Float(q) / 18 * 2 * .pi + rnf(q, 9) * 0.3, rad: Float = 170 + rnf(q, 3) * 90
            let hh = 50 + rnf(q, 4) * 70, br = 40 + rnf(q, 5) * 40
            let m = SCNNode(geometry: SCNCone(topRadius: 0, bottomRadius: CGFloat(br), height: CGFloat(hh))); m.geometry?.firstMaterial = mm
            m.position = SCNVector3(cx + cos(an) * rad, ymin - 30 + hh / 2, cz + sin(an) * rad)
            scene.rootNode.addChildNode(m)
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
        camera.bloomIntensity = th.liquidGlow > 0.5 ? 1.0 : 0.55
        camera.bloomThreshold = key == "ice" || key == "meadow" || key == "desert" ? 1.15 : 0.9
        camera.bloomBlurRadius = 14
        camera.vignettingIntensity = 0.55
        camera.vignettingPower = 0.7
        camera.saturation = 1.04
        camera.contrast = 0.06
        camera.wantsExposureAdaptation = false
        if ProcessInfo.processInfo.physicalMemory > 3_500_000_000 {
            camera.screenSpaceAmbientOcclusionIntensity = 0.8
            camera.screenSpaceAmbientOcclusionRadius = 0.6
            camera.wantsDepthOfField = true
            camera.focusDistance = 15
            camera.fStop = 0.35
            camera.focalBlurSampleCount = 12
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
        case "meadow": w.birthRate = 25; w.particleLifeSpan = 5; w.particleSize = 0.05; w.particleColor = rgb(255, 250, 220, 0.8); w.particleVelocity = 0.4; w.spreadingAngle = 90; w.blendMode = .additive
        case "void", "space": w.birthRate = 40; w.particleLifeSpan = 4; w.particleSize = 0.06; w.particleColor = key == "void" ? rgb(255, 150, 240) : rgb(150, 220, 255); w.particleVelocity = 0.4; w.spreadingAngle = 90; w.blendMode = .additive
        default: use = false
        }
        if use { let wn = SCNNode(); wn.position = SCNVector3(0, key == "lava" || key == "toxic" ? -6 : 9, -6); wn.addParticleSystem(w); cam.addChildNode(wn) }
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
        case "desert": dc = rgb(222, 190, 130, 0.8); ds = 0.16; soft = true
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
        let alive = b.dead <= 0 && b.tube == nil && b.warpTo == nil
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
        n.runAction(.sequence([.wait(duration: 3.5), .removeFromParentNode()]))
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
        for (bp, n, m) in bumpNodes {
            let k = bp.hit / 0.3
            n.scale = SCNVector3(1 + k * 0.25, 1 - k * 0.15, 1 + k * 0.25)
            m.emission.intensity = CGFloat(0.5 + k * 3)
        }
        for (h, piv) in hamNodes { piv.eulerAngles = SCNVector3(0, 0, asin(max(-0.99, min(0.99, h.u / 3.0)))) }
        for (zn, holder, warn) in spikeNodes {
            let u = Game.spikeU(zn, g.t)
            let up: Float = u > 0.55 ? min(1, (u - 0.55) * 14) * min(1, (1 - u) * 14) : 0
            holder.position = SCNVector3(0, up * 0.42, 0)
            warn.transparency = (u > 0.36 && u <= 0.55) ? CGFloat(0.35 + 0.3 * sin(tSec * 30)) : (up > 0 ? 0.15 : 0)
        }
        for (zn, slab) in acidNodes {
            let k = Game.acidK(zn, g.t), mid = C.sample((zn.s0 + zn.s1) / 2)
            slab.position.y = mid.y - 0.85 + k * 0.85
        }
        for (zn, n) in moverNodes {
            let p = C.at(zn.ps, 0)
            n.position = SCNVector3(p.x, zn.y - 0.225, p.z)
        }
        for (zn, n) in liftNodes {
            let p = C.at((zn.s0 + zn.s1) / 2, 0)
            n.position = SCNVector3(p.x, zn.ly - 0.2, p.z)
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
        for (k, m) in checkMats.enumerated() {
            let on = k <= g.ci
            m.diffuse.contents = on ? rgb(120, 255, 150) : rgb(70, 90, 110)
            m.emission.contents = on ? rgb(80, 255, 120) : rgb(20, 30, 40)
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
        let sp = sqrt(b.vx * b.vx + b.vz * b.vz)
        let dist: Float = (title ? 17 : 14.5) + min(3.5, sp * 0.3)
        let back = SIMD3<Float>(-sin(want), 0, -cos(want))
        let pos = camT + back * (dist * 0.62) + SIMD3<Float>(0, dist * 0.82, 0)
        cam.position = V(pos)
        cam.camera?.focusDistance = CGFloat(dist * 1.03)
        cam.look(at: V(camT + SIMD3<Float>(sin(want), 0, cos(want)) * 1.5), up: SCNVector3(0, 1, 0), localFront: SCNVector3(0, 0, -1))
        sun.simdPosition = camT - sun.simdWorldFront * 60
        effects(g, dt)
    }
}
