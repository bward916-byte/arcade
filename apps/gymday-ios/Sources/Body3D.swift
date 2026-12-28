import SwiftUI
import SceneKit
import simd

// The realistic figure. A MakeHuman body (CC0, the same one the people in Ashwinter use) hangs on a 25-bone skeleton,
// and is posed from the very same two-ended moves the drawn figure uses, so every move works in both.

typealias V3 = SIMD3<Float>
typealias Q4 = simd_quatf

private let noTurn = Q4(ix: 0, iy: 0, iz: 0, r: 1)

// The turn that carries one direction onto another.
private func arc(_ from: V3, _ to: V3) -> Q4 {
    let a = simd_normalize(from), b = simd_normalize(to)
    let d = simd_dot(a, b)
    if d > 0.99999 { return noTurn }
    if d < -0.99999 {
        var o = simd_cross(V3(1, 0, 0), a)
        if simd_length(o) < 0.01 { o = simd_cross(V3(0, 0, 1), a) }
        return Q4(angle: .pi, axis: simd_normalize(o))
    }
    let c = simd_cross(a, b)
    return simd_normalize(Q4(ix: c.x, iy: c.y, iz: c.z, r: 1 + d))
}

private func unit(_ v: V3) -> V3 {
    let n = simd_length(v)
    return n > 1e-6 ? v / n : v
}

private func ease(_ a: Float, _ b: Float, _ x: Float) -> Float {
    let t = min(1, max(0, (x - a) / (b - a)))
    return t * t * (3 - 2 * t)
}

// The skeleton at rest: which bone hangs from which, and where each sits when she stands. Read from Art/rig.json.
// The body stands with z up and faces along y.
final class Rig {
    static let shared = Rig()
    var names: [String] = [], parent: [Int] = [], offset: [V3] = [], index: [String: Int] = [:]
    var restTurn: [Q4] = [], restPlace: [V3] = []
    var ok = false

    init() {
        guard let url = Bundle.main.url(forResource: "rig", withExtension: "json"),
              let data = try? Data(contentsOf: url),
              let top = (try? JSONSerialization.jsonObject(with: data)) as? [String: Any],
              let bones = top["bones"] as? [[String: Any]] else { return }
        func numbers(_ any: Any?) -> [Float] { ((any as? [NSNumber]) ?? []).map { $0.floatValue } }
        for (i, bone) in bones.enumerated() {
            let name = (bone["n"] as? String) ?? ""
            let p = (bone["p"] as? NSNumber)?.intValue ?? -1
            let t = numbers(bone["t"]), r = numbers(bone["r"])
            guard t.count == 3, r.count == 4, p < i else { return }
            names.append(name)
            index[name] = i
            parent.append(p)
            offset.append(V3(t[0], t[1], t[2]))
            let own = simd_normalize(Q4(ix: r[0], iy: r[1], iz: r[2], r: r[3]))
            if p < 0 {
                restTurn.append(own)
                restPlace.append(offset[i])
            } else {
                restTurn.append(restTurn[p] * own)
                restPlace.append(restPlace[p] + restTurn[p].act(offset[i]))
            }
        }
        let needed = ["Hips", "Spine", "Spine1", "Spine2", "Neck", "Head", "HeadTop_End", "LeftShoulder", "RightShoulder"]
            + ["Left", "Right"].flatMap { side in ["Arm", "ForeArm", "Hand", "UpLeg", "Leg", "Foot", "ToeBase", "Toe_End"].map { side + $0 } }
        ok = needed.allSatisfy { index[$0] != nil }
    }

    func at(_ name: String) -> Int { index[name] ?? 0 }
    // Which way one bone points to the next while she stands.
    func way(_ from: String, _ to: String) -> V3 { unit(restPlace[at(to)] - restPlace[at(from)]) }
}

// The body itself: points, the bones each point follows, and the triangles of each material. Read from Art/body_f.bin.
final class BodyMesh {
    static let shared = BodyMesh("body_f")
    private static var loaded: [String: BodyMesh] = ["body_f": shared]
    private static let gate = NSLock()
    // One of the six bodies, read once and kept.
    static func named(_ name: String) -> BodyMesh {
        gate.lock()
        defer { gate.unlock() }
        if let have = loaded[name] { return have }
        let made = BodyMesh(name)
        loaded[name] = made
        return made
    }
    var points: [V3] = [], normals: [V3] = [], bones: [UInt16] = [], weights: [Float] = [], shade: [Float] = []
    var parts: [[Int32]] = []
    // The skull in the head's own space, for hair to sit on: half-widths across, up and front to back, then how far up and forward its middle is.
    var skull: [Float] = [8.7, 10, 11.6, 16.7, 2.3]
    var ok = false

    init(_ name: String) {
        guard let url = Bundle.main.url(forResource: name, withExtension: "bin"),
              let d = try? Data(contentsOf: url), d.count > 64,
              d.subdata(in: 0..<4) == Data("MHB2".utf8) else { return }
        var o = 4
        func count() -> Int {
            let v = d.subdata(in: o..<o + 4).withUnsafeBytes { $0.loadUnaligned(as: UInt32.self) }
            o += 4
            return Int(UInt32(littleEndian: v))
        }
        func floats(_ n: Int) -> [Float]? {
            guard n >= 0, o + n * 4 <= d.count else { return nil }
            let a = d.subdata(in: o..<o + n * 4).withUnsafeBytes { Array($0.bindMemory(to: Float.self)) }
            o += n * 4
            return a
        }
        let n = count(), kinds = count()
        guard n > 0, n < 200_000, kinds > 0, kinds < 32 else { return }
        var lengths: [Int] = []
        for _ in 0..<kinds { lengths.append(count()) }
        guard let hair = floats(5), floats(3) != nil, let p = floats(n * 3), let nn = floats(n * 3), o + n * 8 <= d.count else { return }
        bones = d.subdata(in: o..<o + n * 8).withUnsafeBytes { Array($0.bindMemory(to: UInt16.self)) }
        o += n * 8
        guard let w = floats(n * 4), let s = floats(n) else { return }
        for length in lengths {
            guard length >= 0, o + length * 4 <= d.count else { return }
            parts.append(d.subdata(in: o..<o + length * 4).withUnsafeBytes { Array($0.bindMemory(to: UInt32.self)) }.map { Int32($0) })
            o += length * 4
        }
        skull = hair
        weights = w
        shade = s
        points = (0..<n).map { V3(p[$0 * 3], p[$0 * 3 + 1], p[$0 * 3 + 2]) }
        normals = (0..<n).map { V3(nn[$0 * 3], nn[$0 * 3 + 1], nn[$0 * 3 + 2]) }
        ok = parts.count >= 9
    }
}

// Where every bone is and how it is turned at one moment of a move.
struct Stance {
    var turn: [Q4]
    var place: [V3]
    var onFloor: Bool
}

enum Poser {
    // Usual lengths of the upper arm, forearm, thigh and shin in the drawn figure's units.
    private static let usual: [Float] = [0.115, 0.135, 0.19, 0.19]
    // How far the middle of each part is from its surface, to rest it on the floor.
    private static let thick: [String: Float] = ["Foot": 13.2, "ToeBase": 1.4, "Toe_End": 1.5, "Hand": 3, "Leg": 6, "Hips": 11, "ForeArm": 4,
                                                 "Spine2": 10.5, "Head": 9, "HeadTop_End": 1, "UpLeg": 9.5, "Arm": 5]

    // The picture's right, up and toward-the-viewer directions in the body's space.
    static func axes(front: Bool) -> (V3, V3, V3) {
        front ? (V3(-1, 0, 0), V3(0, 0, 1), V3(0, 1, 0)) : (V3(0, -1, 0), V3(0, 0, 1), V3(-1, 0, 0))
    }

    private static func point(_ p: CGPoint) -> SIMD2<Float> { SIMD2<Float>(Float(p.x), Float(p.y)) }

    // The eight limb bones as drawn: far and near upper arm, forearm, thigh and shin.
    private static func limbs(_ p: [SIMD2<Float>], front: Bool) -> [(SIMD2<Float>, SIMD2<Float>)] {
        let neck = p[1], hip = p[2]
        var spine = hip - neck
        let length = simd_length(spine)
        spine = length > 1e-5 ? spine / length : SIMD2<Float>(0, 1)
        let across = SIMD2<Float>(-spine.y, spine.x)
        let sw: Float = front ? 0.082 : 0, hw: Float = front ? 0.052 : 0
        let farShoulder = neck + across * sw + spine * 0.028, nearShoulder = neck - across * sw + spine * 0.028
        let farHip = hip + across * hw, nearHip = hip - across * hw
        return [(farShoulder, p[3]), (p[3], p[4]), (nearShoulder, p[5]), (p[5], p[6]),
                (farHip, p[7]), (p[7], p[8]), (nearHip, p[9]), (p[9], p[10])]
    }

    static func solve(_ motion: Motion, _ t: Float) -> Stance {
        let rig = Rig.shared
        let front = motion.front
        let a = motion.a.p.map(point), b = motion.b.p.map(point)
        let p = zip(a, b).map { $0 + ($1 - $0) * t }
        let (e1, e2, e3) = axes(front: front)
        func lift(_ v: SIMD2<Float>, _ depth: Float = 0) -> V3 { e1 * v.x + e2 * (-v.y) + e3 * depth }
        func flat(_ v: SIMD2<Float>) -> SIMD2<Float> {
            let n = simd_length(v)
            return n > 1e-5 ? v / n : SIMD2<Float>(0, -1)
        }

        // The trunk: up along the spine, chest to the front.
        let up = unit(lift(flat(p[1] - p[2])))
        let chest: V3
        if front {
            chest = unit(e3 - up * simd_dot(e3, up))
        } else {
            let down = flat(p[2] - p[1])
            var way = SIMD2<Float>(-down.y, down.x)
            if motion.flip { way = -way }
            chest = unit(lift(way))
        }
        let side = simd_cross(chest, up)
        // Her resting spine leans back a little, so she is stood up straight first.
        let trunk = Q4(simd_float3x3(columns: (side, chest, up))) * arc(rig.way("Hips", "Neck"), V3(0, 0, 1))

        var turn = [Q4](repeating: trunk, count: rig.names.count)
        let headWay = unit(lift(flat(p[0] - p[1])))
        let head = arc(trunk.act(rig.way("Head", "HeadTop_End")), headWay) * trunk
        turn[rig.at("Head")] = head
        turn[rig.at("HeadTop_End")] = head

        let now = limbs(p, front: front), first = limbs(a, front: front), last = limbs(b, front: front)
        // A bone drawn shorter than it is must be pointing toward or away from the viewer.
        func way(_ k: Int, _ sign: Float) -> V3 {
            let longest = max(usual[k % 2 + (k >= 4 ? 2 : 0)], simd_length(first[k].1 - first[k].0), simd_length(last[k].1 - last[k].0))
            let v = (now[k].1 - now[k].0) / (longest * 0.9)
            let length = simd_length(v)
            if length >= 1 { return unit(lift(v)) }
            return unit(lift(v) + e3 * sign * (1 - length * length).squareRoot())
        }
        // Which of her sides is nearer the viewer from the side, or on the right of the picture from the front.
        let nearName = simd_dot(side, front ? e1 : e3) < 0 ? "Left" : "Right"
        let farName = nearName == "Left" ? "Right" : "Left"
        for (base, name, out) in [(0, farName, Float(-1)), (2, nearName, Float(1))] {
            let armSign: Float = front ? 1 : out
            let upper = arc(trunk.act(rig.way(name + "Arm", name + "ForeArm")), way(base, armSign)) * trunk
            let fore = arc(upper.act(rig.way(name + "ForeArm", name + "Hand")), way(base + 1, armSign)) * upper
            turn[rig.at(name + "Arm")] = upper
            turn[rig.at(name + "ForeArm")] = fore
            // Propped on her hands with her body leaning over them, the palms lie flat, fingers toward her head.
            let foreWay = fore.act(rig.way(name + "ForeArm", name + "Hand"))
            var fingers = up
            fingers.z = 0
            let propped = ease(0.55, 0.85, -foreWay.z) * ease(0.75, 0.45, up.z)
            if propped > 0, simd_length(fingers) > 0.2 {
                turn[rig.at(name + "Hand")] = simd_slerp(fore, arc(foreWay, unit(fingers)) * fore, propped * 0.85)
            } else {
                turn[rig.at(name + "Hand")] = fore
            }

            let thigh = arc(trunk.act(rig.way(name + "UpLeg", name + "Leg")), way(base + 4, front ? 1 : out)) * trunk
            let shin = arc(thigh.act(rig.way(name + "Leg", name + "Foot")), way(base + 5, front ? -1 : out)) * thigh
            turn[rig.at(name + "UpLeg")] = thigh
            turn[rig.at(name + "Leg")] = shin
            // The foot lies flat under an upright shin, and is carried by the shin otherwise.
            let shinWay = shin.act(rig.way(name + "Leg", name + "Foot"))
            let level = ease(0.5, 0.82, -shinWay.z)
            var toes = shin.act(V3(0, 1, 0))
            toes.z = 0
            if simd_length(toes) < 0.2 { toes = chest; toes.z = 0 }
            if simd_length(toes) < 0.2 { toes = e3 }
            toes = unit(toes)
            let grounded = Q4(simd_float3x3(columns: (simd_cross(toes, e2), toes, e2)))
            // Kneeling, with the knee bent sharply, the foot points back along the shin so its top lies on the floor.
            let thighWay = thigh.act(rig.way(name + "UpLeg", name + "Leg"))
            let bend = acos(min(1, max(-1, simd_dot(thighWay, shinWay))))
            let pointed = arc(shin.act(rig.way(name + "Foot", name + "ToeBase")), shinWay) * shin
            let carried = simd_slerp(shin, pointed, ease(0.7, 1.4, bend) * 0.85)
            let foot = simd_slerp(carried, grounded, level)
            turn[rig.at(name + "Foot")] = foot
            turn[rig.at(name + "ToeBase")] = foot
            turn[rig.at(name + "Toe_End")] = foot
        }

        // From how each part is turned to where it ends up, hips first.
        var world = [Q4](repeating: noTurn, count: rig.names.count)
        var place = [V3](repeating: V3(0, 0, 0), count: rig.names.count)
        for i in 0..<rig.names.count {
            world[i] = turn[i] * rig.restTurn[i]
            let parent = rig.parent[i]
            if parent >= 0 { place[i] = place[parent] + world[parent].act(rig.offset[i]) }
        }
        // Stand her on the floor on whatever is lowest.
        var low = Float.greatestFiniteMagnitude
        for (i, name) in rig.names.enumerated() {
            let part = name.replacingOccurrences(of: "Left", with: "").replacingOccurrences(of: "Right", with: "")
            if let pad = thick[part] { low = min(low, place[i].z - pad) }
        }
        let shift = V3(0, 0, -low) + e1 * ((p[2].x - 0.5) * 270)
        for i in place.indices { place[i] += shift }
        let down = (a[2].y > 0.74 && a[0].y > 0.5) || (b[2].y > 0.74 && b[0].y > 0.5)
        return Stance(turn: world, place: place, onFloor: down)
    }
}

// What she is wearing and doing, as handed over from the screen.
struct Look3D: Equatable {
    var a: [CGPoint], b: [CGPoint], flip: Bool, speed: Double
    var weights: Bool
    var top: UIColor, bottom: UIColor, skin: UIColor, hair: UIColor, bar: UIColor
    var eighties: Bool
    var still: Bool
    // Which body: "body_f", "body_m_slim" and so on.
    var body = "body_f"
    var man: Bool { body.hasPrefix("body_m") }
}

// The scene: her body on its bones, her hair, what she holds, the floor under her, and the camera.
final class Stage3D: NSObject, SCNSceneRendererDelegate {
    let scene = SCNScene()
    let camera = SCNNode()
    private var bones: [SCNNode] = []
    private var materials: [SCNMaterial] = []
    private let hairCap = SCNNode(), tail = SCNNode(), tie = SCNNode(), band = SCNNode()
    private var warmers: [SCNNode] = [], bells: [SCNNode] = []
    private let mat = SCNNode(), shadow = SCNNode()
    private let lock = NSLock()
    private var wanted: Look3D?
    private var look: Look3D?
    private var motion: Motion?
    private var figure: SCNNode?
    private var skull: [Float] = [8.7, 10, 11.6, 16.7, 2.3]
    private var worn = ""
    private let hairPaint = SCNMaterial(), trimPaint = SCNMaterial(), barPaint = SCNMaterial(), matPaint = SCNMaterial()

    static var ready: Bool { Rig.shared.ok && BodyMesh.shared.ok }

    private static func paint(_ m: SCNMaterial, _ color: UIColor, shine: CGFloat, glint: CGFloat) {
        m.lightingModel = .blinn
        m.diffuse.contents = color
        m.specular.contents = UIColor(white: glint, alpha: 1)
        m.shininess = shine
        m.isDoubleSided = false
    }

    override init() {
        super.init()
        guard Stage3D.ready else { return }
        let rig = Rig.shared

        for i in 0..<rig.names.count {
            let node = SCNNode()
            node.simdOrientation = rig.restTurn[i]
            node.simdPosition = rig.restPlace[i]
            scene.rootNode.addChildNode(node)
            bones.append(node)
        }

        wear("body_f")

        // Hair: a cap over the skull, pulled back into a ponytail.
        let headBone = bones[rig.at("Head")]
        let s = skull
        let cap = SCNSphere(radius: 1)
        cap.segmentCount = 36
        cap.materials = [hairPaint]
        hairCap.geometry = cap
        headBone.addChildNode(hairCap)
        let rope = SCNCapsule(capRadius: 2.7, height: 24)
        rope.materials = [hairPaint]
        tail.geometry = rope
        scene.rootNode.addChildNode(tail)
        let knot = SCNSphere(radius: 3.1)
        knot.materials = [trimPaint]
        tie.geometry = knot
        scene.rootNode.addChildNode(tie)

        // Eighties gear: a headband and leg warmers.
        let ring = SCNTorus(ringRadius: CGFloat(s[0] * 1.07), pipeRadius: 1.3)
        ring.materials = [trimPaint]
        band.geometry = ring
        band.simdOrientation = Q4(angle: -0.22, axis: V3(1, 0, 0))
        headBone.addChildNode(band)
        fitHair()
        for name in ["LeftLeg", "RightLeg"] {
            let tube = SCNCylinder(radius: 6.6, height: 19)
            tube.materials = [trimPaint]
            let node = SCNNode(geometry: tube)
            node.simdPosition = V3(0, 33, 2.6)
            bones[rig.at(name)].addChildNode(node)
            warmers.append(node)
        }

        // A dumbbell for each hand, lying front to back across the palm as she stands.
        for (name, inward) in [("LeftHand", Float(1)), ("RightHand", Float(-1))] {
            let i = rig.at(name)
            let holder = SCNNode()
            let back = rig.restTurn[i].inverse
            holder.simdOrientation = arc(V3(0, 1, 0), back.act(V3(0, 1, 0)))
            holder.simdPosition = V3(0, 8.5, 0) + back.act(V3(inward * 2.6, 0, 0))
            let grip = SCNCylinder(radius: 1.4, height: 15)
            grip.materials = [barPaint]
            holder.addChildNode(SCNNode(geometry: grip))
            for end in [Float(-1), Float(1)] {
                let plate = SCNCylinder(radius: 4.4, height: 4.6)
                plate.materials = [barPaint]
                let node = SCNNode(geometry: plate)
                node.simdPosition = V3(0, end * 7.2, 0)
                holder.addChildNode(node)
            }
            bones[i].addChildNode(holder)
            bells.append(holder)
        }

        // The floor: a mat when she is down on it, and a soft shadow.
        let pad = SCNBox(width: 78, height: 200, length: 1.0, chamferRadius: 0.5)
        pad.materials = [matPaint]
        mat.geometry = pad
        scene.rootNode.addChildNode(mat)
        let pool = SCNPlane(width: 1, height: 1)
        let dark = SCNMaterial()
        dark.lightingModel = .constant
        dark.diffuse.contents = Stage3D.blob
        dark.writesToDepthBuffer = false
        dark.isDoubleSided = true
        pool.materials = [dark]
        shadow.geometry = pool
        scene.rootNode.addChildNode(shadow)

        // Light from above and a little to one side of the camera, with a soft fill so nothing goes black.
        let lens = SCNCamera()
        lens.usesOrthographicProjection = true
        lens.orthographicScale = 110
        lens.zNear = 10
        lens.zFar = 3000
        camera.camera = lens
        scene.rootNode.addChildNode(camera)
        let key = SCNLight()
        key.type = .directional
        key.intensity = 950
        let keyNode = SCNNode()
        keyNode.light = key
        keyNode.eulerAngles = SCNVector3(-0.75, -0.55, 0)
        camera.addChildNode(keyNode)
        let rim = SCNLight()
        rim.type = .directional
        rim.intensity = 320
        let rimNode = SCNNode()
        rimNode.light = rim
        rimNode.eulerAngles = SCNVector3(-0.3, 2.4, 0)
        camera.addChildNode(rimNode)
        let fill = SCNLight()
        fill.type = .ambient
        fill.intensity = 520
        let fillNode = SCNNode()
        fillNode.light = fill
        scene.rootNode.addChildNode(fillNode)
    }

    // Puts one of the bodies on the bones, in place of whichever was there.
    private func wear(_ name: String) {
        // The body, one skin over all the bones.
        let rig = Rig.shared, mesh = BodyMesh.named(name)
        guard mesh.ok else { return }
        var sources = [SCNGeometrySource(vertices: mesh.points.map { SCNVector3($0.x, $0.y, $0.z) }),
                       SCNGeometrySource(normals: mesh.normals.map { SCNVector3($0.x, $0.y, $0.z) })]
        if mesh.shade.count == mesh.points.count {
            // Light and dark kept in the cloth: the folds, the line of a hem.
            var tones = [Float](repeating: 1, count: mesh.points.count * 3)
            for i in 0..<mesh.points.count {
                let s = min(1, mesh.shade[i] * 0.95)
                tones[i * 3] = s; tones[i * 3 + 1] = s; tones[i * 3 + 2] = s
            }
            sources.append(SCNGeometrySource(data: tones.withUnsafeBufferPointer { Data(buffer: $0) }, semantic: .color, vectorCount: mesh.points.count,
                                             usesFloatComponents: true, componentsPerVector: 3, bytesPerComponent: 4, dataOffset: 0, dataStride: 12))
        }
        let used = mesh.parts.indices.filter { !mesh.parts[$0].isEmpty }
        materials = mesh.parts.indices.map { _ in SCNMaterial() }
        let geometry = SCNGeometry(sources: sources, elements: used.map { SCNGeometryElement(indices: mesh.parts[$0], primitiveType: .triangles) })
        geometry.materials = used.map { materials[$0] }
        let weightSource = SCNGeometrySource(data: mesh.weights.withUnsafeBufferPointer { Data(buffer: $0) }, semantic: .boneWeights, vectorCount: mesh.points.count,
                                             usesFloatComponents: true, componentsPerVector: 4, bytesPerComponent: 4, dataOffset: 0, dataStride: 16)
        let boneSource = SCNGeometrySource(data: mesh.bones.withUnsafeBufferPointer { Data(buffer: $0) }, semantic: .boneIndices, vectorCount: mesh.points.count,
                                           usesFloatComponents: false, componentsPerVector: 4, bytesPerComponent: 2, dataOffset: 0, dataStride: 8)
        let unbind: [NSValue] = (0..<rig.names.count).map { i in
            var m = simd_float4x4(rig.restTurn[i])
            m.columns.3 = SIMD4<Float>(rig.restPlace[i].x, rig.restPlace[i].y, rig.restPlace[i].z, 1)
            return NSValue(scnMatrix4: SCNMatrix4(m.inverse))
        }
        let body = SCNNode(geometry: geometry)
        figure?.removeFromParentNode()
        figure = body
        skull = mesh.skull
        worn = name
        body.skinner = SCNSkinner(baseGeometry: geometry, bones: bones, boneInverseBindTransforms: unbind, boneWeights: weightSource, boneIndices: boneSource)
        // She moves a long way from where she stands at rest, and must not be dropped from view when she does.
        body.boundingBox = (min: SCNVector3(-400, -400, -100), max: SCNVector3(400, 400, 400))
        scene.rootNode.addChildNode(body)
    }

    // Sits the hair and headband on the skull of the body being worn.
    private func fitHair() {
        let s = skull
        hairCap.simdScale = V3(s[0] * 1.05, s[1] * 1.04, s[2] * 1.04)
        hairCap.simdPosition = V3(0, s[3] + 1.3, s[4] - 2.4)
        band.simdScale = V3(1, 1, s[2] / s[0])
        band.simdPosition = V3(0, s[3] + 3.6, s[4] - 0.6)
    }

    // A round patch that fades out, for the shadow under her.
    private static let blob: UIImage = {
        let size = CGSize(width: 128, height: 128)
        return UIGraphicsImageRenderer(size: size).image { ctx in
            let colors = [UIColor(white: 0, alpha: 0.42).cgColor, UIColor(white: 0, alpha: 0).cgColor] as CFArray
            if let gradient = CGGradient(colorsSpace: CGColorSpaceCreateDeviceRGB(), colors: colors, locations: [0, 1]) {
                ctx.cgContext.drawRadialGradient(gradient, startCenter: CGPoint(x: 64, y: 64), startRadius: 0, endCenter: CGPoint(x: 64, y: 64), endRadius: 64, options: [])
            }
        }
    }()

    // Called from the screen whenever what she should be doing or wearing changes.
    func show(_ next: Look3D) {
        lock.lock()
        wanted = next
        lock.unlock()
    }

    private func dress(_ l: Look3D) {
        guard materials.count >= 9 else { return }
        var r: CGFloat = 0, g: CGFloat = 0, b: CGFloat = 0, a: CGFloat = 0
        l.skin.getRed(&r, green: &g, blue: &b, alpha: &a)
        let lips = UIColor(red: r * 0.6 + 0.6 * 0.4, green: g * 0.6 + 0.23 * 0.4, blue: b * 0.6 + 0.21 * 0.4, alpha: 1)
        Stage3D.paint(materials[0], l.skin, shine: 14, glint: 0.09)
        Stage3D.paint(materials[1], l.top, shine: 5, glint: 0.04)
        Stage3D.paint(materials[2], l.bottom, shine: 9, glint: 0.08)
        Stage3D.paint(materials[3], UIColor(white: 0.96, alpha: 1), shine: 30, glint: 0.2)
        Stage3D.paint(materials[4], UIColor(white: 0.97, alpha: 1), shine: 40, glint: 0.3)
        Stage3D.paint(materials[5], UIColor(red: 0.28, green: 0.2, blue: 0.14, alpha: 1), shine: 60, glint: 0.4)
        Stage3D.paint(materials[6], lips, shine: 30, glint: 0.2)
        Stage3D.paint(materials[7], l.hair, shine: 4, glint: 0.02)
        Stage3D.paint(materials[8], UIColor(white: 0.22, alpha: 1), shine: 6, glint: 0.04)
        if materials.count > 9 { Stage3D.paint(materials[9], UIColor(white: 0.03, alpha: 1), shine: 60, glint: 0.4) }
        Stage3D.paint(hairPaint, l.hair, shine: 22, glint: 0.16)
        Stage3D.paint(trimPaint, l.eighties ? UIColor(red: 1, green: 0.86, blue: 0.2, alpha: 1) : l.top, shine: 8, glint: 0.06)
        Stage3D.paint(barPaint, l.bar, shine: 50, glint: 0.4)
        Stage3D.paint(matPaint, l.top.withAlphaComponent(1), shine: 4, glint: 0.03)
        matPaint.transparency = 0.6
        band.isHidden = !l.eighties
        for node in warmers { node.isHidden = !l.eighties }
    }

    // Frames the whole move: the camera sits square on from the front, and a little round toward her front from the side.
    private func frame(_ m: Motion) {
        let (e1, e2, e3) = Poser.axes(front: m.front)
        let swing: Float = m.front ? 0 : 0.3, rise: Float = 0.2
        let right = e1 * cos(swing) + e3 * sin(swing)
        let level = e3 * cos(swing) - e1 * sin(swing)
        let back = unit(level * cos(rise) + e2 * sin(rise))
        let up = unit(e2 * cos(rise) - level * sin(rise))
        var x0 = Float.greatestFiniteMagnitude, x1 = -x0, y0 = x0, y1 = -x0
        for t in [Float(0), 0.5, 1] {
            let stance = Poser.solve(m, t)
            for p in stance.place {
                x0 = min(x0, simd_dot(p, right)); x1 = max(x1, simd_dot(p, right))
                y0 = min(y0, simd_dot(p, up)); y1 = max(y1, simd_dot(p, up))
            }
        }
        y0 = min(y0, 0)
        let half = max(84, max(x1 - x0, y1 - y0) / 2 + 22)
        let middle = right * ((x0 + x1) / 2) + up * ((y0 + y1) / 2)
        camera.simdPosition = middle + back * 900
        camera.simdOrientation = Q4(simd_float3x3(columns: (right, up, back)))
        camera.camera?.orthographicScale = Double(half)
    }

    func renderer(_ renderer: SCNSceneRenderer, updateAtTime time: TimeInterval) {
        guard Stage3D.ready else { return }
        lock.lock()
        let next = wanted
        lock.unlock()
        guard let l = next else { return }
        if l != look {
            let moved = look.map { $0.a != l.a || $0.b != l.b || $0.flip != l.flip } ?? true
            if l.body != worn {
                wear(l.body)
                fitHair()
            }
            look = l
            dress(l)
            if moved {
                var m = Motion(a: Pose(points: l.a), b: Pose(points: l.b))
                m.flip = l.flip
                m.speed = l.speed
                motion = m
                frame(m)
            }
        }
        guard let m = motion else { return }
        let raw = l.still ? 0.85 : (1 - cos(time * m.speed * 2.6)) / 2
        let t = Float(raw * raw * (3 - 2 * raw))
        let stance = Poser.solve(m, t)
        for i in bones.indices {
            bones[i].simdOrientation = stance.turn[i]
            bones[i].simdPosition = stance.place[i]
        }
        let rig = Rig.shared, s = skull
        // The ponytail hangs from the back of her head, mostly straight down.
        let h = rig.at("Head")
        let root = stance.place[h] + stance.turn[h].act(V3(0, s[3] + 4.5, s[4] - s[2] * 1.0))
        let sway = l.still ? 0 : Float(sin(time * 2.3)) * 0.06
        var hang = unit(V3(sway, 0, -1) + stance.turn[h].act(V3(0, 0, -1)) * 0.45)
        // Lying down, it trails along the floor instead of dropping through it.
        let room = root.z - 3.5
        if hang.z * 24 < -room {
            var along = stance.turn[h].act(V3(0, 1, -0.4))
            along.z = 0
            let drop = max(-1, min(0, -room / 24))
            hang = unit(unit(simd_length(along) > 0.1 ? along : V3(0, 1, 0)) * (1 - drop * drop).squareRoot() + V3(0, 0, drop))
        }
        // A man wears his hair short.
        tail.isHidden = l.man
        tie.isHidden = l.man
        tie.simdPosition = root
        tail.simdPosition = root + hang * 12
        tail.simdOrientation = arc(V3(0, 1, 0), hang)
        for node in bells { node.isHidden = !l.weights }

        // Under her: the mat and the shadow follow where she is.
        var x0 = Float.greatestFiniteMagnitude, x1 = -x0, y0 = x0, y1 = -x0
        for p in stance.place { x0 = min(x0, p.x); x1 = max(x1, p.x); y0 = min(y0, p.y); y1 = max(y1, p.y) }
        let cx = (x0 + x1) / 2, cy = (y0 + y1) / 2
        shadow.simdPosition = V3(cx, cy, stance.onFloor ? 1.9 : 0.4)
        shadow.simdScale = V3(x1 - x0 + 46, y1 - y0 + 46, 1)
        mat.isHidden = !stance.onFloor
        if stance.onFloor {
            // Long way along her body.
            let long = (y1 - y0) >= (x1 - x0)
            mat.simdOrientation = long ? noTurn : Q4(angle: .pi / 2, axis: V3(0, 0, 1))
            mat.simdPosition = V3(cx, cy, 0.7)
        }
    }
}

// The realistic figure on screen. It moves on its own, like the drawn one.
struct Figure3D: UIViewRepresentable {
    let motion: Motion
    var weights = false
    var bar: Color = Color(white: 0.78)
    var top: Color = Look.accent

    func makeCoordinator() -> Stage3D { Stage3D() }

    func makeUIView(context: Context) -> SCNView {
        let view = SCNView()
        view.backgroundColor = .clear
        view.isOpaque = false
        view.antialiasingMode = .multisampling4X
        view.isUserInteractionEnabled = false
        view.scene = context.coordinator.scene
        view.pointOfView = context.coordinator.camera
        view.delegate = context.coordinator
        view.rendersContinuously = !Stage.still
        view.isPlaying = !Stage.still
        return view
    }

    func updateUIView(_ view: SCNView, context: Context) {
        let rad = Era.on
        let shirt = rad ? Era.pink : top
        let legs: Color = rad ? Era.cyan : Color(red: 0.13, green: 0.14, blue: 0.2)
        context.coordinator.show(Look3D(a: motion.a.p, b: motion.b.p, flip: motion.flip, speed: motion.speed, weights: weights && motion.weights,
                                        top: UIColor(shirt), bottom: UIColor(legs), skin: UIColor(Avatar.skinColor), hair: UIColor(Avatar.hairColor),
                                        bar: UIColor(bar), eighties: rad, still: Stage.still, body: Partner.file))
        view.setNeedsDisplay()
    }
}

// The workout partner: who does the moves with her. Picked in Settings.
enum Partner {
    static let builds = ["Slim", "Medium", "Full"]
    static var man: Bool { UserDefaults.standard.bool(forKey: "partnerMan") }
    static var build: Int { UserDefaults.standard.object(forKey: "partnerBuild") == nil ? 1 : UserDefaults.standard.integer(forKey: "partnerBuild") }
    static var file: String { "body_" + (man ? "m" : "f") + ["_slim", "", "_heavy"][min(2, max(0, build))] }
}

// Whichever figure she has chosen: the realistic one, or the drawn one.
struct Mover: View {
    @AppStorage("realistic") private var realistic = true
    // Read so the figure is redrawn when the partner is changed.
    @AppStorage("partnerMan") private var partnerMan = false
    @AppStorage("partnerBuild") private var partnerBuild = 1
    let motion: Motion
    var weights = false
    var bar: Color = Color(white: 0.78)
    var top: Color = Look.accent
    var prop = Gear.none

    var body: some View {
        if realistic && Stage3D.ready {
            Figure3D(motion: motion, weights: weights && prop == .none, bar: bar, top: top)
                .id("\(partnerMan)-\(partnerBuild)")
        } else {
            Figure(motion: motion, weights: weights, bar: bar, top: top, prop: prop)
        }
    }
}
