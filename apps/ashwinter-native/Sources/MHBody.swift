import SceneKit

// A realistic body made with MakeHuman (CC0): its mesh, already set into this rig's standing pose and weighted to its bones,
// read from Art/<name>.bin. Materials: skin, top, bottom, shoes, white of the eye, iris. hair: where the cranium is, for the hair to sit on.
var FIG_MH = ""   // which body to use for the figures built while it is set; "" for the usual one
final class MHBody {
  let P: [FV], N: [FV], bi: [UInt16], bw: [Float], mats: [[Int32]], hair: [Float]; var morphs: [([Int], [FV])] = []   // morphs: for a woman, a larger and a smaller bust
  init(_ P: [FV], _ N: [FV], _ bi: [UInt16], _ bw: [Float], _ mats: [[Int32]], _ hair: [Float]) { self.P = P; self.N = N; self.bi = bi; self.bw = bw; self.mats = mats; self.hair = hair }
  static var cache: [String: MHBody] = [:]
  static func load(_ name: String) -> MHBody? { if let c = cache[name] { return c }
    guard let url = Bundle.main.url(forResource: name, withExtension: "bin"), let d = try? Data(contentsOf: url), d.count > 40 else { return nil }
    var o = 0
    func u32() -> Int { let v = d.subdata(in: o..<o + 4).withUnsafeBytes { $0.loadUnaligned(as: UInt32.self) }; o += 4; return Int(UInt32(littleEndian: v)) }
    func f32s(_ n: Int) -> [Float] { let a = d.subdata(in: o..<o + n * 4).withUnsafeBytes { Array($0.bindMemory(to: Float.self)) }; o += n * 4; return a }
    guard d.subdata(in: 0..<4) == Data("MHB1".utf8) else { return nil }; o = 4
    let nV = u32(), nM = u32(); var lens: [Int] = []; for _ in 0..<nM { lens.append(u32()) }
    let hair = f32s(5), p = f32s(nV * 3), n = f32s(nV * 3)
    let bi = d.subdata(in: o..<o + nV * 8).withUnsafeBytes { Array($0.bindMemory(to: UInt16.self)) }; o += nV * 8
    let bw = f32s(nV * 4)
    var mats: [[Int32]] = []; for l in lens { mats.append(d.subdata(in: o..<o + l * 4).withUnsafeBytes { Array($0.bindMemory(to: UInt32.self)) }.map { Int32($0) }); o += l * 4 }
    let P = (0..<nV).map { FV(p[$0 * 3], p[$0 * 3 + 1], p[$0 * 3 + 2]) }, N = (0..<nV).map { FV(n[$0 * 3], n[$0 * 3 + 1], n[$0 * 3 + 2]) }
    let b = MHBody(P, N, bi, bw, mats, hair)
    if o + 4 <= d.count { let nm = u32(); for _ in 0..<nm { let c = u32(); let ix = d.subdata(in: o..<o + c * 4).withUnsafeBytes { Array($0.bindMemory(to: UInt32.self)) }.map { Int($0) }; o += c * 4; let f = f32s(c * 3); b.morphs.append((ix, (0..<c).map { FV(f[$0 * 3], f[$0 * 3 + 1], f[$0 * 3 + 2]) })) } }
    cache[name] = b; return b }
}

extension FigBody {
  // The body as one skinned mesh on this figure's bones; nil if the file is missing
  func mhBody(_ name: String, _ mats: [SCNMaterial], cup: Float = 0) -> MHBody? { guard let m = MHBody.load(name), mats.count >= m.mats.count else { return nil }
    var P = m.P; if m.morphs.count >= 2 && cup != 0 { let mo = cup > 0 ? m.morphs[0] : m.morphs[1], k = abs(cup); for (j, i) in mo.0.enumerated() { P[i] += mo.1[j] * k } }   // her own bust
    let D = RigData.shared; var bind: [simd_float4x4] = []
    for i in 0..<D.names.count { var mm = simd_float4x4(D.rest[i]); let t = i == 0 ? D.restHips : D.pos[i]; mm.columns.3 = SIMD4<Float>(t.x, t.y, t.z, 1); let p = D.parent[i]; bind.append(p < 0 ? mm : bind[p] * mm) }
    let src = [SCNGeometrySource(vertices: P.map { SCNVector3($0) }), SCNGeometrySource(normals: m.N.map { SCNVector3($0) })]
    let els = m.mats.map { SCNGeometryElement(indices: $0, primitiveType: .triangles) }
    let geo = SCNGeometry(sources: src, elements: els); geo.materials = Array(mats.prefix(m.mats.count))
    let wSrc = SCNGeometrySource(data: m.bw.withUnsafeBufferPointer { Data(buffer: $0) }, semantic: .boneWeights, vectorCount: m.P.count, usesFloatComponents: true, componentsPerVector: 4, bytesPerComponent: 4, dataOffset: 0, dataStride: 16)
    let iSrc = SCNGeometrySource(data: m.bi.withUnsafeBufferPointer { Data(buffer: $0) }, semantic: .boneIndices, vectorCount: m.P.count, usesFloatComponents: false, componentsPerVector: 4, bytesPerComponent: 2, dataOffset: 0, dataStride: 8)
    let node = SCNNode(geometry: geo); node.skinner = SCNSkinner(baseGeometry: geo, bones: bones, boneInverseBindTransforms: bind.map { NSValue(scnMatrix4: SCNMatrix4($0.inverse)) }, boneWeights: wSrc, boneIndices: iSrc)
    chr.addChildNode(node); parts.append(node); return m }
}
