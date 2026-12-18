import SceneKit
import simd
import UIKit

let BLOB_COLOR = rgb(255, 106, 92)

/// A squishy jelly blob: see-through body with a glowing core, springy squash and wobble, and bounces when he lands.
final class Blob {
    let root = SCNNode()
    let yawN = SCNNode()
    let squash = SCNNode()
    private let tilt = SCNNode()
    private let body = SCNNode()
    private let core = SCNNode()
    private let shine = SCNNode()
    private let bodyMat = SCNMaterial()
    private let coreMat = SCNMaterial()
    private var wetK: Float = 0, dustK: Float = 0, shownWet: Float = -1, shownDust: Float = -1

    private var yaw: Float = 0
    private var sq: Float = 0, sqv: Float = 0          // vertical squash spring
    private var jx: Float = 0, jxv: Float = 0          // side-to-side jiggle spring
    private var jz: Float = 0, jzv: Float = 0          // front-to-back jiggle spring
    private var by: Float = 0, byv: Float = 0          // visual bounce height
    private var wph: Float = 0                          // surface ripple phase
    private var wob: Float = 0                          // surface ripple strength
    private var pvx: Float = 0, pvz: Float = 0
    private var t: Float = 0
    private var phase: Float = 0
    private var splatT: Float = 0
    private var cheerT: Float = 0
    private var cheerLoop = false
    private var tumbleA: Float = 0
    let R: Float = 0.42

    init() {
        let R: Float = 0.42
        let sph = SCNSphere(radius: CGFloat(R)); sph.segmentCount = 56
        bodyMat.lightingModel = .physicallyBased
        bodyMat.roughness.contents = 0.12
        bodyMat.metalness.contents = 0.0
        if #available(iOS 13.0, *) { bodyMat.clearCoat.contents = 1.0; bodyMat.clearCoatRoughness.contents = 0.05 }
        bodyMat.transparency = 0.82
        bodyMat.transparencyMode = .dualLayer
        bodyMat.fresnelExponent = 2.2
        bodyMat.shaderModifiers = [.geometry: """
        #pragma arguments
        float wob;
        float wph;
        #pragma body
        float3 p = _geometry.position.xyz;
        float w = sin(p.y * 11.0 + wph) * 0.55 + sin(p.x * 9.0 - wph * 1.3) * 0.3 + sin(p.z * 10.0 + wph * 0.7) * 0.3;
        _geometry.position.xyz += _geometry.normal * (w * wob);
        """]
        bodyMat.setValue(NSNumber(value: Float(0)), forKey: "wob")
        bodyMat.setValue(NSNumber(value: Float(0)), forKey: "wph")
        sph.firstMaterial = bodyMat
        body.geometry = sph
        body.renderingOrder = 2
        let cs = SCNSphere(radius: CGFloat(R * 0.62)); cs.segmentCount = 32
        coreMat.lightingModel = .physicallyBased; coreMat.roughness.contents = 0.4
        cs.firstMaterial = coreMat
        core.geometry = cs; core.position = SCNVector3(0, -0.04, 0)
        let hs = SCNSphere(radius: 0.09); hs.segmentCount = 16
        let hm = SCNMaterial(); hm.lightingModel = .constant; hm.diffuse.contents = UIColor(white: 1, alpha: 0.85); hm.blendMode = .add
        hs.firstMaterial = hm
        shine.geometry = hs; shine.scale = SCNVector3(1.4, 0.7, 0.5); shine.position = SCNVector3(-0.14, 0.22, 0.26)
        tilt.position = SCNVector3(0, R, 0)
        tilt.addChildNode(core); tilt.addChildNode(body); tilt.addChildNode(shine)
        squash.addChildNode(tilt)
        yawN.addChildNode(squash)
        root.addChildNode(yawN)
                setColor()
        root.castsShadow = true
    }

    private var solidBody = false
    private var isMarble = false
    private var rollA: Float = 0

    /// A real glass marble: glossy, mirror-bright, with a swirl inside that shows him rolling.
    func makeMarble() {
        isMarble = true
        solidBody = true
        bodyMat.lightingModel = .physicallyBased
        bodyMat.transparency = 1
        bodyMat.transparencyMode = .default
        bodyMat.diffuse.contents = Tex.marble()
        bodyMat.diffuse.mipFilter = .linear
        bodyMat.emission.contents = Tex.marble()
        bodyMat.emission.intensity = 0.3
        bodyMat.multiply.contents = UIColor.white
        bodyMat.metalness.contents = 0.35
        bodyMat.roughness.contents = 0.05
        if #available(iOS 13.0, *) { bodyMat.clearCoat.contents = 1.0; bodyMat.clearCoatRoughness.contents = 0.02 }
        body.renderingOrder = 0
        core.isHidden = true
        shine.isHidden = true
    }

    /// A drawn ink line round him; the jelly turns opaque so the line does not show through.
    func outline(_ c: UIColor) {
        let s = SCNSphere(radius: CGFloat(R * 1.09)); s.segmentCount = 32
        let m = SCNMaterial(); m.lightingModel = .constant; m.diffuse.contents = c; m.cullMode = .front
        s.firstMaterial = m
        let n = SCNNode(geometry: s); n.renderingOrder = 1
        tilt.addChildNode(n)
        solidBody = true
        bodyMat.lightingModel = .lambert
        bodyMat.transparency = 1
        bodyMat.transparencyMode = .default
        bodyMat.diffuse.contents = BLOB_COLOR
        bodyMat.emission.contents = Tex.mix(BLOB_COLOR, .black, 0.5)
        body.renderingOrder = 0
        core.isHidden = true
        // a crisp drawn highlight instead of a soft glow
        let hm = SCNMaterial(); hm.lightingModel = .constant; hm.diffuse.contents = UIColor(white: 1, alpha: 0.95)
        shine.geometry?.firstMaterial = hm
        shine.scale = SCNVector3(1.0, 0.55, 0.35)
        shine.position = SCNVector3(-0.15, 0.24, 0.27)
    }

    func setColor() {
        let c = BLOB_COLOR
        bodyMat.diffuse.contents = Tex.mix(c, .white, 0.18)
        bodyMat.emission.contents = Tex.mix(c, .black, 0.7)
        coreMat.diffuse.contents = Tex.mix(c, .black, 0.15)
        coreMat.emission.contents = Tex.mix(c, .black, 0.45)
    }

    /// Called when he hits the ground; harder landings squash and bounce more.
    func landed(_ impact: Float) {
        sqv -= min(2.2, impact * 0.14)
        wob = min(0.06, wob + impact * 0.005)
        if impact > 3 && by <= 0.001 { byv = min(4.5, impact * 0.32) }
    }

    /// Wet and glossy for a few seconds after water; a film of dust builds up on dry desert ground.
    /// What the ground rubs off on the blob in this world: dust, snow or ash.
    var dirt = rgb(150, 116, 80)
    private var mudK: Float = 0

    /// The blob shines when wet, picks up the ground it rolls over, cakes in mud, and washes clean in water.
    func surface(wet: Bool, dusty: Bool, muddy: Bool, _ dt: Float) {
        wetK = wet ? 1 : max(0, wetK - dt / 5)
        if wet { dustK = max(0, dustK - dt * 2); mudK = max(0, mudK - dt * 1.5) }
        else {
            if dusty { dustK = min(0.6, dustK + dt / 16) } else { dustK = max(0, dustK - dt / 20) }
            if muddy { mudK = min(0.8, mudK + dt / 2.5) } else { mudK = max(0, mudK - dt / 25) }
        }
        if abs(wetK - shownWet) > 0.04 {
            shownWet = wetK
            bodyMat.roughness.contents = 0.14 - 0.12 * wetK
            bodyMat.transparency = solidBody ? 1 : CGFloat(0.82 + 0.1 * wetK)
        }
        if abs(dustK + mudK * 2 - shownDust) > 0.04 {
            shownDust = dustK + mudK * 2
            let c = Tex.mix(Tex.mix(.white, dirt, CGFloat(dustK)), rgb(96, 70, 46), CGFloat(mudK))
            bodyMat.multiply.contents = c
        }
    }

    func splat() { if splatT <= 0 { splatT = 0.001 } }

    /// A knock against a wall or a hammer: a quick shudder through the jelly.
    func bumped() { wob = min(0.07, wob + 0.03); sqv += 0.8 }

    /// Happy bounces; loop keeps bouncing (level clear).
    func cheer(loop: Bool = false) { cheerT = 1; cheerLoop = loop; if by <= 0.001 { byv = 5 } }

    /// Head over heels after flying off the chute.
    func tumble(_ dt: Float) { tumbleA += dt * 13; wob = min(0.07, wob + dt * 0.2) }

    func reset() {
        cheerT = 0; cheerLoop = false; splatT = 0; tumbleA = 0
        sq = 0; sqv = 0; jx = 0; jxv = 0; jz = 0; jzv = 0; by = 0; byv = 0; wob = 0
        squash.opacity = 1; squash.scale = SCNVector3(1, 1, 1)
    }

    /// vx/vz: ground velocity; scale: spawn grow; air: not on the ground.
    func update(_ dt: Float, vx: Float, vy: Float, vz: Float, air: Bool, scale: Float, fast: Bool, look: Float? = nil) {
        t += dt
        if splatT > 0 {
            splatT += dt
            let k = min(1, splatT / 0.18)
            squash.scale = SCNVector3(1 + 0.9 * k, 1 - 0.85 * k, 1 + 0.9 * k)
            squash.opacity = CGFloat(max(0, 1 - (splatT - 0.5) * 2))
            return
        }
        let h = max(dt, 0.001)
        let sp = sqrt(vx * vx + vz * vz)
        if sp > 0.35 {
            var d = atan2(vx, vz) - yaw
            while d > .pi { d -= 2 * .pi }
            while d < -.pi { d += 2 * .pi }
            yaw += d * min(1, dt * 8)
        }
        // acceleration in his own frame drives the jelly jiggle
        let ax = (vx - pvx) / h, az = (vz - pvz) / h
        pvx = vx; pvz = vz
        let cy = cos(yaw), sy = sin(yaw)
        let fwd = ax * sy + az * cy, side = ax * cy - az * sy
        jxv += (-95 * jx - 4.5 * jxv - side * 0.035) * dt; jx += jxv * dt
        jzv += (-95 * jz - 4.5 * jzv - fwd * 0.035) * dt; jz += jzv * dt
        jx = max(-0.45, min(0.45, jx)); jz = max(-0.45, min(0.45, jz))
        // squash spring, softer so he keeps wobbling after a landing
        sqv += (-120 * sq - 5 * sqv) * dt
        sq += sqv * dt
        sq = max(-0.45, min(0.4, sq))
        // bounces
        if byv != 0 || by > 0 {
            byv -= 30 * dt; by += byv * dt
            if by <= 0 {
                by = 0
                let imp = -byv
                sqv -= min(1.8, imp * 0.16)
                wob = min(0.06, wob + imp * 0.004)
                byv = imp > 1.4 ? imp * 0.45 : 0
            }
        }
        if cheerT > 0 {
            cheerT -= dt * 0.8
            if cheerT <= 0 && cheerLoop { cheerT = 1; if by <= 0.001 { byv = 5 } }
        }
        // surface ripples settle to a gentle idle wobble, more when moving
        let base = 0.006 + min(0.02, sp * 0.0018)
        wob += (base - wob) * min(1, dt * 2.5)
        bodyMat.setValue(NSNumber(value: wob), forKey: "wob")
        wph += dt * (6 + min(10, sp))
        if wph > 6283.185 { wph -= 6283.185 }
        bodyMat.setValue(NSNumber(value: wph), forKey: "wph")
        // stretch along travel, flatten in the air on the way down
        var st = air ? min(0.25, abs(vy) * 0.022) : min(0.22, sp * 0.02)
        if air && vy < 0 { st = -st * 0.5 }
        phase += sp * dt * 2.2
        let roll = air ? 0 : sin(phase) * 0.035 * min(1, sp / 4)
        let breathe = sin(t * 2.6) * 0.03
        var syv = 1 + sq + breathe - st * 0.5 + roll
        syv = max(0.45, syv)
        let szv = 1 + st
        let sxv = 1 / max(0.5, sqrt(syv * szv))
        let k = max(0.001, scale)
        yawN.eulerAngles = SCNVector3(0, yaw, 0)
        yawN.position = SCNVector3(0, by, 0)
        squash.scale = SCNVector3(sxv * k, syv * k, szv * k)
        tilt.eulerAngles = SCNVector3(jz * 1.3 + min(0.18, sp * 0.02) + tumbleA, 0, -jx * 1.3)
        tilt.position = SCNVector3(jx * 0.12, R, jz * 0.12)
        if isMarble {
            // rigid: no jelly, just rolling at the speed he travels
            let sp3 = sqrt(vx * vx + vy * vy + vz * vz)
            rollA += sp3 * dt / R
            if rollA > 6283.185 { rollA -= 6283.185 }
            bodyMat.setValue(NSNumber(value: Float(0)), forKey: "wob")
            squash.scale = SCNVector3(k, k, k)
            tilt.eulerAngles = SCNVector3(tumbleA, 0, 0)
            tilt.position = SCNVector3(0, R, 0)
            body.eulerAngles = SCNVector3(rollA, 0, 0.35)
        }
    }
}
