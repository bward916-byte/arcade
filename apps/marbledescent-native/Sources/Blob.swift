import SceneKit
import simd
import UIKit

struct Skin { let name: String; let color: UIColor; let need: Int }
let SKINS: [Skin] = [
    Skin(name: "Coral", color: rgb(255, 106, 92), need: 0),
    Skin(name: "Mint", color: rgb(60, 206, 150), need: 2),
    Skin(name: "Sky", color: rgb(76, 160, 255), need: 4),
    Skin(name: "Sunny", color: rgb(255, 192, 52), need: 6),
    Skin(name: "Plum", color: rgb(170, 110, 255), need: 8)
]

/// The round smoosh guy: a jelly body with squash and stretch, a face that looks where he is going, feet and a sprout.
final class Blob {
    let root = SCNNode()
    let yawN = SCNNode()
    let squash = SCNNode()
    private let body = SCNNode()
    private var whites: [SCNNode] = []
    private var pupils: [SCNNode] = []
    private let smile = SCNNode()
    private let mouthO = SCNNode()
    private let sprout = SCNNode()
    private var feet: [SCNNode] = []
    private let bodyMat = SCNMaterial()
    private let footMat = SCNMaterial()

    private var yaw: Float = 0
    private var sq: Float = 0, sqv: Float = 0
    private var phase: Float = 0
    private var blinkT: Float = 2
    private var t: Float = 0
    private var splatT: Float = 0
    private var idleT: Float = 0
    private var cheerT: Float = 0
    private var cheerLoop = false
    let R: Float = 0.42

    init() {
        let R: Float = 0.42
        let sph = SCNSphere(radius: CGFloat(R)); sph.segmentCount = 48
        bodyMat.lightingModel = .physicallyBased
        bodyMat.roughness.contents = 0.3
        bodyMat.metalness.contents = 0.0
        if #available(iOS 13.0, *) { bodyMat.clearCoat.contents = 1.0; bodyMat.clearCoatRoughness.contents = 0.12 }
        sph.firstMaterial = bodyMat
        body.geometry = sph
        body.position = SCNVector3(0, R, 0)
        squash.addChildNode(body)
        yawN.addChildNode(squash)
        root.addChildNode(yawN)

        footMat.lightingModel = .physicallyBased; footMat.roughness.contents = 0.45
        for sd: Float in [-1, 1] {
            let f = SCNNode(geometry: SCNSphere(radius: 0.13)); f.geometry?.firstMaterial = footMat
            f.scale = SCNVector3(1.0, 0.5, 1.35); f.position = SCNVector3(sd * 0.2, 0.05, 0.06)
            yawN.addChildNode(f); feet.append(f)
        }
        let white = pbr(UIColor.white, rough: 0.15)
        let black = pbr(rgb(20, 20, 34), rough: 0.1)
        let glint = SCNMaterial(); glint.lightingModel = .constant; glint.diffuse.contents = UIColor.white
        for sd: Float in [-1, 1] {
            let dir = simd_normalize(SIMD3<Float>(sd * 0.34, 0.28, 0.9))
            let w = SCNNode(geometry: SCNSphere(radius: 0.125)); w.geometry?.firstMaterial = white
            let p0 = dir * (R * 0.86) + SIMD3<Float>(0, R, 0)
            w.position = SCNVector3(p0.x, p0.y, p0.z); w.scale = SCNVector3(1, 1.1, 0.75)
            squash.addChildNode(w); whites.append(w)
            let p = SCNNode(geometry: SCNSphere(radius: 0.072)); p.geometry?.firstMaterial = black
            p.position = SCNVector3(0, -0.01, 0.085); w.addChildNode(p); pupils.append(p)
            let g = SCNNode(geometry: SCNSphere(radius: 0.024)); g.geometry?.firstMaterial = glint
            g.position = SCNVector3(-0.025, 0.03, 0.06); p.addChildNode(g)
            let ck = SCNNode(geometry: SCNSphere(radius: 0.07)); ck.geometry?.firstMaterial = pbr(rgb(255, 120, 150, 0.6), rough: 0.6)
            let cd = simd_normalize(SIMD3<Float>(sd * 0.62, 0.02, 0.78)) * (R * 0.97) + SIMD3<Float>(0, R, 0)
            ck.position = SCNVector3(cd.x, cd.y, cd.z); ck.scale = SCNVector3(1.3, 0.75, 0.4)
            squash.addChildNode(ck)
        }
        let arc = UIBezierPath(arcCenter: .zero, radius: 0.085, startAngle: .pi * 1.15, endAngle: .pi * 1.85, clockwise: true)
        let outline = arc.cgPath.copy(strokingWithWidth: 0.03, lineCap: .round, lineJoin: .round, miterLimit: 1)
        let bp = UIBezierPath(cgPath: outline)
        bp.flatness = 0.002
        let shape = SCNShape(path: bp, extrusionDepth: 0.03)
        shape.firstMaterial = pbr(rgb(60, 18, 30), rough: 0.4)
        smile.geometry = shape
        let md = simd_normalize(SIMD3<Float>(0, -0.02, 1)) * (R * 0.99) + SIMD3<Float>(0, R, 0)
        smile.position = SCNVector3(md.x, md.y + 0.02, md.z)
        squash.addChildNode(smile)
        mouthO.geometry = SCNSphere(radius: 0.06); mouthO.geometry?.firstMaterial = pbr(rgb(60, 18, 30), rough: 0.4)
        mouthO.scale = SCNVector3(1, 1.25, 0.45); mouthO.position = SCNVector3(md.x, md.y - 0.02, md.z)
        mouthO.isHidden = true
        squash.addChildNode(mouthO)
        // sprout
        let stem = SCNNode(geometry: SCNCylinder(radius: 0.018, height: 0.16)); stem.geometry?.firstMaterial = pbr(rgb(60, 150, 60), rough: 0.6)
        stem.position = SCNVector3(0, 0.08, 0)
        sprout.addChildNode(stem)
        for sd: Float in [-1, 1] {
            let leaf = SCNNode(geometry: SCNSphere(radius: 0.08)); leaf.geometry?.firstMaterial = pbr(sd > 0 ? rgb(126, 232, 106) : rgb(92, 207, 82), rough: 0.5)
            leaf.scale = SCNVector3(1.7, 0.3, 0.85); leaf.position = SCNVector3(sd * 0.11, 0.17, 0); leaf.eulerAngles = SCNVector3(0, 0, sd * 0.5)
            sprout.addChildNode(leaf)
        }
        sprout.position = SCNVector3(0.04, R * 2 - 0.02, -0.02)
        squash.addChildNode(sprout)
        setSkin(0)
        root.castsShadow = true
    }

    func setSkin(_ i: Int) {
        let c = SKINS[max(0, min(SKINS.count - 1, i))].color
        let img = Tex.img(4, 128, opaque: true) { g in
            let cs = CGColorSpaceCreateDeviceRGB()
            let grad = CGGradient(colorsSpace: cs, colors: [Tex.mix(c, .white, 0.45).cgColor, Tex.mix(c, .white, 0.12).cgColor, c.cgColor, Tex.mix(c, .black, 0.35).cgColor] as CFArray, locations: [0, 0.25, 0.6, 1])!
            g.drawLinearGradient(grad, start: .zero, end: CGPoint(x: 0, y: 128), options: [])
        }
        bodyMat.diffuse.contents = img
        bodyMat.emission.contents = Tex.mix(c, .black, 0.82)
        footMat.diffuse.contents = Tex.mix(c, .black, 0.45)
    }

    func landed(_ impact: Float) { sqv -= min(1.6, impact * 0.1) }

    func splat() { splatT = 0.001 }

    /// A happy hop and spin; loop keeps cheering (level clear).
    func cheer(loop: Bool = false) { cheerT = 1; cheerLoop = loop }

    func reset() { cheerT = 0; cheerLoop = false; splatT = 0; sq = 0; sqv = 0; squash.opacity = 1; squash.scale = SCNVector3(1, 1, 1) }

    /// vx/vz: ground velocity; scale: spawn grow; air: not on the ground.
    /// look: the camera's facing yaw, so he can turn round and look at the player when he slows down.
    func update(_ dt: Float, vx: Float, vy: Float, vz: Float, air: Bool, scale: Float, fast: Bool, look: Float? = nil) {
        t += dt
        if splatT > 0 {
            splatT += dt
            let k = min(1, splatT / 0.18)
            squash.scale = SCNVector3(1 + 0.9 * k, 1 - 0.85 * k, 1 + 0.9 * k)
            squash.opacity = CGFloat(max(0, 1 - (splatT - 0.5) * 2))
            return
        }
        let sp = sqrt(vx * vx + vz * vz)
        idleT = sp < 1.0 && !air ? idleT + dt : 0
        var face: Float? = nil, rate: Float = 10
        if sp > 0.35 && idleT < 0.35 && cheerT <= 0 { face = atan2(vx, vz) }
        else if let l = look, idleT >= 0.35 || cheerT > 0 { face = l + .pi; rate = 5 }
        if let ty = face {
            var d = ty - yaw
            while d > .pi { d -= 2 * .pi }
            while d < -.pi { d += 2 * .pi }
            yaw += d * min(1, dt * rate)
        }
        var spin: Float = 0, jump: Float = 0
        if cheerT > 0 {
            cheerT -= dt * 0.9
            let k = 1 - max(0, cheerT)
            spin = min(1, k * 1.6) * 2 * .pi
            jump = abs(sin(k * .pi * 3)) * 0.55
            if cheerT <= 0 && cheerLoop { cheerT = 1 }
        }
        yawN.eulerAngles = SCNVector3(0, yaw + spin, 0)
        yawN.position = SCNVector3(0, jump, 0)
        sqv += (-190 * sq - 11 * sqv) * dt
        sq += sqv * dt
        sq = max(-0.4, min(0.35, sq))
        var st = air ? min(0.25, abs(vy) * 0.02) : min(0.2, sp * 0.017)
        if air { st = -st }
        phase += sp * dt * 2.4
        let hop = air ? 0 : abs(sin(phase)) * 0.06 * min(1, sp / 3)
        let breathe = sin(t * 3) * 0.025
        var sy = 1 + sq + breathe - (air ? -abs(st) : st * 0.45)
        let sz = 1 + (air ? 0 : st)
        sy = max(0.45, sy)
        let sx = 1 / max(0.5, sqrt(sy * sz))
        let k = max(0.001, scale)
        squash.scale = SCNVector3(sx * k, sy * k, sz * k)
        squash.position = SCNVector3(0, hop, 0)
        squash.eulerAngles = SCNVector3(min(0.28, sp * 0.028), 0, 0)
        sprout.eulerAngles = SCNVector3(-min(0.5, sp * 0.06), 0, sin(t * 3.2) * 0.22)
        for (i, f) in feet.enumerated() {
            let p = phase * 1.0 + (i == 0 ? 0 : .pi)
            let lift = air ? 0.04 : max(0, sin(p)) * 0.07 * min(1, sp / 2)
            f.position = SCNVector3(Float(i == 0 ? -0.2 : 0.2), 0.05 + lift, 0.06 + (air ? 0 : cos(p) * 0.07 * min(1, sp / 2)))
            f.scale = SCNVector3(k, 0.5 * k, 1.35 * k)
        }
        blinkT -= dt
        let blink = blinkT < 0.12
        if blinkT < 0 { blinkT = 2.5 + Float.random(in: 0...2.5) }
        let wide: Float = fast ? 1.15 : 1
        let happy = cheerT > 0
        for w in whites { w.scale = SCNVector3(wide, blink ? 0.12 : (happy ? 0.45 : 1.1 * wide), 0.75) }
        for p in pupils { p.position = SCNVector3(0, -0.01 - (air ? 0.015 : 0), 0.085) }
        smile.isHidden = fast && !happy
        mouthO.isHidden = !fast || happy
        smile.scale = happy ? SCNVector3(1.5, 1.5, 1) : SCNVector3(1, 1, 1)
    }
}
