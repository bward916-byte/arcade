import SceneKit
import UIKit

// A realistic body made with MakeHuman (CC0): its mesh, already set into this rig's standing pose and weighted to its bones,
// read from Art/<name>.bin (made by tools/build.py and tools/export.py). Materials: skin, top, bottom, shoes, white of the eye, iris, lips, eyebrows,
// dark leather (soles). hair: where the cranium is, for the hair to sit on. eye: the middle of the eyes in the head's own space. shade: light and dark kept in the cloth.
var FIG_MH = ""   // which body to use for the figures built while it is set; "" for the usual one
final class MHBody {
  let P: [FV], N: [FV], bi: [UInt16], bw: [Float], mats: [[Int32]], hair: [Float]; var morphs: [([Int], [FV])] = [], eye: [Float] = [0, 9, 8], shade: [Float] = []   // morphs: for a woman, a larger and a smaller bust
  init(_ P: [FV], _ N: [FV], _ bi: [UInt16], _ bw: [Float], _ mats: [[Int32]], _ hair: [Float]) { self.P = P; self.N = N; self.bi = bi; self.bw = bw; self.mats = mats; self.hair = hair }
  static var cache: [String: MHBody] = [:]
  static func load(_ name: String) -> MHBody? { if let c = cache[name] { return c }
    guard let url = Bundle.main.url(forResource: name, withExtension: "bin"), let d = try? Data(contentsOf: url), d.count > 40 else { return nil }
    var o = 0
    func u32() -> Int { let v = d.subdata(in: o..<o + 4).withUnsafeBytes { $0.loadUnaligned(as: UInt32.self) }; o += 4; return Int(UInt32(littleEndian: v)) }
    func f32s(_ n: Int) -> [Float] { let a = d.subdata(in: o..<o + n * 4).withUnsafeBytes { Array($0.bindMemory(to: Float.self)) }; o += n * 4; return a }
    let v2 = d.subdata(in: 0..<4) == Data("MHB2".utf8); guard v2 || d.subdata(in: 0..<4) == Data("MHB1".utf8) else { return nil }; o = 4
    let nV = u32(), nM = u32(); var lens: [Int] = []; for _ in 0..<nM { lens.append(u32()) }
    let hair = f32s(5), eye = v2 ? f32s(3) : [0, 9, 8], p = f32s(nV * 3), n = f32s(nV * 3)
    let bi = d.subdata(in: o..<o + nV * 8).withUnsafeBytes { Array($0.bindMemory(to: UInt16.self)) }; o += nV * 8
    let bw = f32s(nV * 4), shade = v2 ? f32s(nV) : []
    var mats: [[Int32]] = []; for l in lens { mats.append(d.subdata(in: o..<o + l * 4).withUnsafeBytes { Array($0.bindMemory(to: UInt32.self)) }.map { Int32($0) }); o += l * 4 }
    let P = (0..<nV).map { FV(p[$0 * 3], p[$0 * 3 + 1], p[$0 * 3 + 2]) }, N = (0..<nV).map { FV(n[$0 * 3], n[$0 * 3 + 1], n[$0 * 3 + 2]) }
    let b = MHBody(P, N, bi, bw, mats, hair); b.eye = eye; b.shade = shade
    if o + 4 <= d.count { let nm = u32(); for _ in 0..<nm { let c = u32(); let ix = d.subdata(in: o..<o + c * 4).withUnsafeBytes { Array($0.bindMemory(to: UInt32.self)) }.map { Int($0) }; o += c * 4; let f = f32s(c * 3); b.morphs.append((ix, (0..<c).map { FV(f[$0 * 3], f[$0 * 3 + 1], f[$0 * 3 + 2]) })) } }
    cache[name] = b; return b }
}

extension FigBody {
  // The body as one skinned mesh on this figure's bones; nil if the file is missing
  func mhBody(_ name: String, _ mats: [SCNMaterial], cup: Float = 0, grime: Int = 0) -> MHBody? { guard let m = MHBody.load(name), mats.count >= m.mats.count else { return nil }
    var P = m.P; if m.morphs.count >= 2 && cup != 0 { let mo = cup > 0 ? m.morphs[0] : m.morphs[1], k = abs(cup); for (j, i) in mo.0.enumerated() { P[i] += mo.1[j] * k } }   // her own bust
    let D = RigData.shared; var bind: [simd_float4x4] = []
    for i in 0..<D.names.count { var mm = simd_float4x4(D.rest[i]); let t = i == 0 ? D.restHips : D.pos[i]; mm.columns.3 = SIMD4<Float>(t.x, t.y, t.z, 1); let p = D.parent[i]; bind.append(p < 0 ? mm : bind[p] * mm) }
    var src = [SCNGeometrySource(vertices: P.map { SCNVector3($0) }), SCNGeometrySource(normals: m.N.map { SCNVector3($0) })]
    if m.shade.count == P.count {   // light and dark kept in the cloth: the folds, the line of a hem
      var col = [Float](repeating: 1, count: P.count * 3); for i in 0..<P.count { let s = min(1, m.shade[i] * 0.92); col[i * 3] = s; col[i * 3 + 1] = s; col[i * 3 + 2] = s }
      if grime != 0 {   // lived in: a few stains and patches of dirt, each person's their own and never the same on both sides
        for k in 0..<6 { let c = P[Int(seeded(grime &+ k &* 7919) * Double(P.count - 1))], r = Float(3.5 + seeded(grime &+ k &* 131 &+ 5) * 6), d = Float(0.16 + seeded(grime &+ k &* 17 &+ 9) * 0.22)
          for i in 0..<P.count { let q = simd_length_squared(P[i] - c) / (r * r); if q < 6 { let e = d * exp(-q); col[i * 3] *= 1 - e * 0.8; col[i * 3 + 1] *= 1 - e * 0.95; col[i * 3 + 2] *= 1 - e * 1.1 } } } }
      if let hi = D.names.firstIndex(of: "Head"), !m.mats[0].isEmpty {   // winter on the skin: the nose, cheeks, ears and knuckles go red in the cold
        var skin = Set<Int>(); for v in m.mats[0] { skin.insert(Int(v)) }
        func main(_ i: Int) -> Int { var b = 0; for k in 1..<4 where m.bw[i * 4 + k] > m.bw[i * 4 + b] { b = k }; return Int(m.bi[i * 4 + b]) }
        var nose = -1, earL = -1, earR = -1, hands: [Int] = []   // the mesh stands with z up and faces along y
        for i in skin { let b = main(i); if b == hi { if nose < 0 || P[i].y > P[nose].y { nose = i }; if earL < 0 || P[i].x < P[earL].x { earL = i }; if earR < 0 || P[i].x > P[earR].x { earR = i } } else if D.names[b].hasSuffix("Hand") { hands.append(i) } }
        if nose >= 0 { let n = P[nose]; let spots: [(FV, Float, Float)] = [(n, 2.2, 0.17), (n + FV(4.3, -3.3, -0.6), 3.0, 0.12), (n + FV(-4.3, -3.3, -0.6), 3.0, 0.12), (P[earL], 2.6, 0.14), (P[earR], 2.6, 0.14)]
          for i in skin where main(i) == hi { for s in spots { let q = simd_length_squared(P[i] - s.0) / (s.1 * s.1); if q < 5 { let e = s.2 * exp(-q); col[i * 3 + 1] *= 1 - e * 0.9; col[i * 3 + 2] *= 1 - e * 0.75 } } } }
        for i in hands { col[i * 3 + 1] *= 0.94; col[i * 3 + 2] *= 0.94 } }
      src.append(SCNGeometrySource(data: col.withUnsafeBufferPointer { Data(buffer: $0) }, semantic: .color, vectorCount: P.count, usesFloatComponents: true, componentsPerVector: 3, bytesPerComponent: 4, dataOffset: 0, dataStride: 12)) }
    let on = m.mats.indices.filter { !m.mats[$0].isEmpty }, els = on.map { SCNGeometryElement(indices: m.mats[$0], primitiveType: .triangles) }
    let geo = SCNGeometry(sources: src, elements: els); geo.materials = on.map { mats[$0] }
    let wSrc = SCNGeometrySource(data: m.bw.withUnsafeBufferPointer { Data(buffer: $0) }, semantic: .boneWeights, vectorCount: m.P.count, usesFloatComponents: true, componentsPerVector: 4, bytesPerComponent: 4, dataOffset: 0, dataStride: 16)
    let iSrc = SCNGeometrySource(data: m.bi.withUnsafeBufferPointer { Data(buffer: $0) }, semantic: .boneIndices, vectorCount: m.P.count, usesFloatComponents: false, componentsPerVector: 4, bytesPerComponent: 2, dataOffset: 0, dataStride: 8)
    let node = SCNNode(geometry: geo); node.skinner = SCNSkinner(baseGeometry: geo, bones: bones, boneInverseBindTransforms: bind.map { NSValue(scnMatrix4: SCNMatrix4($0.inverse)) }, boneWeights: wSrc, boneIndices: iSrc)
    chr.addChildNode(node); parts.append(node); return m }
}

func mixCol(_ a: UIColor, _ b: UIColor, _ t: CGFloat) -> UIColor { var r1: CGFloat = 0, g1: CGFloat = 0, b1: CGFloat = 0, a1: CGFloat = 0, r2: CGFloat = 0, g2: CGFloat = 0, b2: CGFloat = 0, a2: CGFloat = 0
  a.getRed(&r1, green: &g1, blue: &b1, alpha: &a1); b.getRed(&r2, green: &g2, blue: &b2, alpha: &a2); return UIColor(red: r1 + (r2 - r1) * t, green: g1 + (g2 - g1) * t, blue: b1 + (b2 - b1) * t, alpha: 1) }
