import SceneKit
import UIKit

// The body of a live figure: shapes hung on the bones of FigRig, the way the web game builds its people. Limbs are turned profiles with
// the swell of muscle, the trunk is one smooth skin from hips to neck that bends with the spine, the head is a shaped skull with the
// painted face wrapped round it, and hair, beard, hat, glasses and whatever is worn or carried go on top.
var FIG_SKIN = true   // the trunk as one bending skin; off: a stack of rounded shapes instead
var FIG_SHOVEL: Float = 0.5   // how far the shovel tips down from the line of the forearm
var FIG_WORN = true   // cloth and skin with their wear painted on; off: plain colours

func figGeo(_ P: [FV], _ N: [FV], _ uv: [CGPoint]?, _ idx: [Int32]) -> SCNGeometry {
  var src = [SCNGeometrySource(vertices: P.map { SCNVector3($0) }), SCNGeometrySource(normals: N.map { v -> SCNVector3 in let l = simd_length(v); return l > 1e-8 ? SCNVector3(v / l) : SCNVector3(0, 1, 0) })]
  if let t = uv { src.append(SCNGeometrySource(textureCoordinates: t)) }
  return SCNGeometry(sources: src, elements: [SCNGeometryElement(indices: idx, primitiveType: .triangles)]) }
func figFaceNormals(_ P: [FV], _ idx: [Int32]) -> [FV] { var N = Array(repeating: FV(0, 0, 0), count: P.count); var k = 0
  while k + 2 < idx.count { let a = Int(idx[k]), b = Int(idx[k + 1]), c = Int(idx[k + 2]), n = simd_cross(P[b] - P[a], P[c] - P[a]); N[a] += n; N[b] += n; N[c] += n; k += 3 }
  return N }

// A ball, or a patch of one, with the picture co-ordinates the painted face needs; shape moves each point before the surface is made.
func figSphere(_ ws: Int, _ hs: Int, phi0: Float = 0, phiL: Float = 6.2831853, th0: Float = 0, thL: Float = 3.1415927, shape: ((FV) -> FV)? = nil) -> SCNGeometry {
  var P: [FV] = [], UV: [CGPoint] = [], idx: [Int32] = []
  for iy in 0...hs { let v = Float(iy) / Float(hs), th = th0 + v * thL
    for ix in 0...ws { let u = Float(ix) / Float(ws), ph = phi0 + u * phiL; var p = FV(-cos(ph) * sin(th), cos(th), sin(ph) * sin(th)); if let f = shape { p = f(p) }; P.append(p); UV.append(CGPoint(x: CGFloat(u), y: CGFloat(v))) } }
  let thEnd = th0 + thL, row = ws + 1
  for iy in 0..<hs { for ix in 0..<ws { let a = Int32(iy * row + ix + 1), b = Int32(iy * row + ix), c = Int32((iy + 1) * row + ix), d = Int32((iy + 1) * row + ix + 1)
    if iy != 0 || th0 > 0 { idx.append(a); idx.append(b); idx.append(d) }
    if iy != hs - 1 || thEnd < 3.1415 { idx.append(b); idx.append(c); idx.append(d) } } }
  var N = figFaceNormals(P, idx)
  if abs(phiL - 6.2831853) < 0.001 { for iy in 0...hs { let a = iy * row, b = a + ws, n = N[a] + N[b]; N[a] = n; N[b] = n } }   // no seam down the back of the head
  if shape == nil { N = P }
  return figGeo(P, N, UV, idx) }

// A profile turned about the upright: pts are (radius, height) from the bottom up.
func figLathe(_ pts: [(Float, Float)], _ seg: Int) -> SCNGeometry { var P: [FV] = [], N: [FV] = [], UV: [CGPoint] = [], idx: [Int32] = []; let n = pts.count
  for i in 0...seg { let phi = Float(i) / Float(seg) * 6.2831853, s = sin(phi), c = cos(phi)
    for j in 0..<n { let p = pts[j], a = pts[max(0, j - 1)], b = pts[min(n - 1, j + 1)]; var dx = b.0 - a.0, dy = b.1 - a.1; let l = max(1e-5, sqrt(dx * dx + dy * dy)); dx /= l; dy /= l
      P.append(FV(p.0 * s, p.1, p.0 * c)); N.append(FV(dy * s, -dx, dy * c)); UV.append(CGPoint(x: CGFloat(i) / CGFloat(seg), y: 1 - CGFloat(j) / CGFloat(max(1, n - 1)))) } }
  for i in 0..<seg { for j in 0..<(n - 1) { let a = Int32(i * n + j), b = Int32((i + 1) * n + j), c = a + 1, d = b + 1; idx.append(a); idx.append(b); idx.append(c); idx.append(c); idx.append(b); idx.append(d) } }
  return figGeo(P, N, UV, idx) }

// The skull's own shape, from a ball: a jaw that holds its width or tapers, a chin, cheekbones, the ridge of the brow, a nose with its
// bridge, tip and nostrils, eyes set back in their sockets, lips that stand a little proud. plain: without the nose and the rest (a beard).
func figHeadShape(_ L: FigLook, plain: Bool) -> (FV) -> FV {
  let jaw = L.jaw, chin = L.chin, cheek = L.cheek, ridge = L.browRidge, ns = L.noseSize, noseW = L.noseWidth, noseL = L.noseLength, hook = L.noseBridge, lips = L.lips
  let taper = flerp(0.74, 0.06, jaw)   // the jaw decides the shape: low, a long face tapering to a point; high, a short, round or square one
  func bump(_ a: Float, _ wa: Float, _ b: Float, _ wb: Float) -> Float { return exp(-(a * a / wa + b * b / wb)) }
  return { p in var x = p.x, y = p.y, z = p.z
    if y < 0 { let k = -y, sq: Float = jaw * 0.1 * sin(min(1, k / 0.75) * .pi)
      x *= 1 - taper * k * k + sq; z *= z > 0 ? 1 - 0.1 * k * k : 1 - 0.3 * k
      if z > 0 { let w: Float = fstep(0.45, 0.95, k) * min(1, z * 2.2) * (1 - min(1, abs(x) * 1.6)); z += w * (0.1 + chin * 0.3); y -= w * (chin * 0.12) } }
    else if z > 0 { z *= 1 - 0.05 * y }
    if z > 0.15 { let sx: Float = x < 0 ? -1 : 1; var ax = abs(x)
      let w1: Float = bump(ax - 0.6, 0.05, y + 0.1, 0.03) * (cheek - 0.3) * 0.07; x += sx * w1 * 0.8; z += w1; ax = abs(x)
      let w2: Float = bump(ax - 0.52, 0.06, y + 0.42, 0.05) * (0.5 - cheek) * -0.05 * (cheek < 0.5 ? -1 : 0.6); x += sx * w2; z += w2 * 0.6; ax = abs(x)
      let wh: Float = bump(ax - 0.55, 0.04, y + 0.36, 0.04) * 0.06 * fclamp((0.6 - cheek) / 0.35, 0, 1); x -= sx * wh * 0.6; z -= wh; ax = abs(x)   // lean faces: a hollow under the cheekbone
      let wp: Float = bump(ax - 0.5, 0.06, y + 0.3, 0.06) * 0.1 * fstep(0.65, 1, cheek); x += sx * wp * 0.7; z += wp * 0.5; ax = abs(x)   // and some have full, round cheeks
      let e3: Float = exp(-(y - 0.12) * (y - 0.12) / 0.008), w3: Float = e3 * fstep(0.25, 0.6, z) * (1 - min(1, ax * 1.25)) * ridge * 0.07; z += w3 }
    if !plain && z > 0.2 { let ax = abs(x), nw: Float = noseW * (0.82 + 0.18 * ns), y1: Float = -0.47 - 0.1 * (noseL - 1), t: Float = y / y1, pr: Float = 0.215 * ns
      if t > -0.15 && t < 1.45 { let tc = fclamp(t, 0, 1); var hgt: Float = 0
        if t <= 1 { hgt = flerp(0.035, pr, pow(tc, 1.25)) + hook * 0.07 * exp(-(t - 0.4) * (t - 0.4) / 0.03) } else { hgt = pr * pow(max(0, 1 - (t - 1) / 0.42), 1.5) }   // the ridge climbs from between the eyes to the tip, then tucks back in underneath
        let wid: Float = (flerp(0.075, 0.1, tc) + 0.035 * exp(-(t - 0.9) * (t - 0.9) / 0.03)) * nw, sN = ax / wid
        let bell: Float = sN < 1.6 ? pow(max(0, 1 - sN * sN / 2.56), 2) : 0, fade: Float = t < 0 ? fstep(-0.15, 0, t) : 1; z += hgt * bell * fade }
      z += bump(ax - 0.125 * nw, 0.0032 * nw, y - (y1 + 0.045), 0.0035) * pr * 0.42   // the wings of the nostrils
      z += bump(x, 0.008 * nw, y - (y1 + 0.03), 0.006) * pr * 0.2                      // the ball of the tip
      z -= bump(ax - 0.37, 0.014, y + 0.035, 0.006) * 0.045                            // the eyes sit back in their sockets
      z += bump(x, 0.035, y + 0.725, 0.0028) * (0.022 + 0.018 * lips) }                // and the lips stand a little proud
    return FV(x, y, z) } }

func figMat(_ c: UIColor, shine: CGFloat = 16, spec: CGFloat = 0.12) -> SCNMaterial { let m = SCNMaterial(); m.lightingModel = .blinn; m.diffuse.contents = c; m.specular.contents = UIColor(white: spec, alpha: 1); m.shininess = shine; m.isDoubleSided = true; return m }
func figWith(_ g: SCNGeometry, _ m: SCNMaterial) -> SCNGeometry { let c = (g.copy() as? SCNGeometry) ?? g; c.materials = [m]; return c }
let FIG_BALL: SCNGeometry = { let s = SCNSphere(radius: 1); s.segmentCount = 20; return s }()
func figEll(_ m: SCNMaterial, _ rx: Float, _ ry: Float, _ rz: Float, _ x: Float = 0, _ y: Float = 0, _ z: Float = 0) -> SCNNode { let n = SCNNode(geometry: figWith(FIG_BALL, m)); n.simdScale = FV(rx, ry, rz); n.simdPosition = FV(x, y, z); return n }
func figBox(_ m: SCNMaterial, _ w: Float, _ h: Float, _ d: Float, _ x: Float = 0, _ y: Float = 0, _ z: Float = 0) -> SCNNode { let g = SCNBox(width: CGFloat(w), height: CGFloat(h), length: CGFloat(d), chamferRadius: 0); g.materials = [m]; let n = SCNNode(geometry: g); n.simdPosition = FV(x, y, z); return n }
func figCyl(_ m: SCNMaterial, _ rTop: Float, _ rBot: Float, _ len: Float, _ seg: Int = 10) -> SCNNode { let g = SCNCone(topRadius: CGFloat(rTop), bottomRadius: CGFloat(rBot), height: CGFloat(len)); g.radialSegmentCount = seg; g.materials = [m]; return SCNNode(geometry: g) }

// Something held: built to lie along the hand the way the web game's tools do.
func figItem(_ name: String) -> SCNNode? { let g = SCNNode()
  func m(_ c: String, _ sh: CGFloat = 20) -> SCNMaterial { return figMat(hex(c), shine: sh, spec: 0.2) }
  func cyl(_ r0: Float, _ r1: Float, _ len: Float, _ c: String, _ y: Float) { let q = figCyl(m(c), r0, r1, len, 8); q.simdPosition = FV(0, y, 0); g.addChildNode(q) }
  func box(_ w: Float, _ hh: Float, _ d: Float, _ c: String, _ x: Float = 0, _ y: Float = 0, _ z: Float = 0, _ sh: CGFloat = 20) { g.addChildNode(figBox(m(c, sh), w, hh, d, x, y, z)) }
  switch name {
  case "bat": cyl(3.6, 1.7, 62, "b08a54", 30); cyl(1.9, 1.9, 5, "3a2a1e", 0)
  case "knife": box(2.6, 17, 0.8, "cfd4da", 0, 15, 0, 70); box(3, 9, 2, "2a2420", 0, 2)
  case "crowbar": cyl(1.2, 1.2, 60, "30343a", 28); box(1.8, 2, 8, "30343a", 0, 58, 3.4)
  case "shovel": cyl(1.5, 1.5, 62, "7a5a3a", 24); box(9, 2.2, 2.4, "5a4028", 0, -8, 0); box(2, 6, 2.2, "5a4028", -3.6, -5, 0); box(2, 6, 2.2, "5a4028", 3.6, -5, 0)   // shaft with a D grip at the top
    box(14, 17, 1.2, "7a7d80", 0, 62, 0, 50); box(10, 5, 1.2, "6a6d70", 0, 72.5, 0, 50); box(3, 5, 2.6, "55585c", 0, 53, 0, 40)                                            // the blade, narrowing to its edge, and its socket
  case "hammer": cyl(1.3, 1.3, 26, "8a6a44", 11); box(4, 4, 11, "5a5d60", 0, 25, 0, 50)
  case "spoon": cyl(0.8, 0.8, 22, "8a6a44", 10); box(4, 5, 1.2, "8a6a44", 0, 22)
  case "pistol": box(2.4, 6, 3, "1c1e22", 0, 0, 0); box(2.4, 4, 13, "2a2c30", 0, 5, 5, 60)
  case "rifle": box(2.6, 5, 78, "3a2e22", 0, 3, 16); box(1.6, 2.2, 40, "22242a", 0, 5.6, 46, 60); box(2.4, 9, 4, "3a2e22", 0, -3, -2)
  default: return nil }
  let gun = name == "pistol" || name == "rifle"; g.simdOrientation = name == "shovel" ? fqX(-.pi / 2 + FIG_SHOVEL) : fqX(gun ? -.pi / 2 : .pi / 2); let hd = SCNNode(); hd.addChildNode(g); hd.simdPosition = FV(0, 9, 3); return hd }

final class FigBody {
  let rig = FigRig(), scene = SCNScene(), holder = SCNNode(), spin = SCNNode(), model = SCNNode(), chr = SCNNode(), cam = SCNNode()
  var bones: [SCNNode] = [], parts: [SCNNode] = [], skull: SCNNode? = nil, faceM: [SCNMaterial] = [], blinkT = Float.random(in: 2..<5), heldNode: SCNNode? = nil, heldName = "", look = FigLook(), shut = false
  var locks: [(n: SCNNode, q0: FQ, ph: Float, amp: Float)] = [], hairT: Float = Float.random(in: 0..<9)   // the hair: locks that hang from the head and swing
  var mhEye: [Float]? = nil, mhEyeM: [SCNMaterial] = [], mhEyeC: [UIColor] = [], mhLid = UIColor.gray   // a made body's eyes: where they are, and what a blink changes
  var headDim: [Float] = [8.3, 12.9, 10, 11.2, 1.2], bandaged = 0   // headDim: the skull the hair sits on (rx, ry, rz, cy, cz); bandaged: 0 none, 1 the forearm, 2 the head too
  var headG: SCNNode? = nil, marksN = [0, 0], trunk: [Float] = [16, 13, 11, 0, 5, 0], lights: [(SCNLight, CGFloat)] = [], dimK: Float = 1

  init() { let D = RigData.shared
    scene.background.contents = UIColor.clear
    func light(_ type: SCNLight.LightType, _ col: UIColor, _ k: CGFloat, _ from: FV?) { let l = SCNLight(); l.type = type; l.color = col; l.intensity = 1000 * k; lights.append((l, 1000 * k)); let n = SCNNode(); n.light = l
      if let p = from { n.simdPosition = p; n.simdLook(at: FV(0, 0, 0)) }; scene.rootNode.addChildNode(n) }
    // Light that shows the body is round: less of the even light from everywhere, a strong warm key from above and to one side so the
    // far side of every limb falls into shade, a cool fill, and a rim from behind that picks out the edges.
    light(.ambient, UIColor(red: 0.775, green: 0.751, blue: 0.735, alpha: 1), 0.52, nil)
    light(.directional, UIColor(red: 0.225, green: 0.249, blue: 0.265, alpha: 1), 0.6, FV(0, 6, 0.01))
    light(.directional, hex("fff1dc"), 0.86, FV(4.2, 5, 3.2)); light(.directional, hex("9db8ff"), 0.2, FV(-4, 1.5, 2.5)); light(.directional, hex("dfe8ff"), 0.42, FV(-2.5, 3.5, -5))
    let c = SCNCamera(); c.usesOrthographicProjection = true; c.orthographicScale = 1.7; c.zNear = 0.1; c.zFar = 50; cam.camera = c; cam.simdPosition = FV(0, 0.42 * 3.4, 12); scene.rootNode.addChildNode(cam)
    spin.simdPosition = FV(0, 1, 0); model.simdPosition = FV(0, -1, 0); model.simdOrientation = fqY(.pi); chr.simdOrientation = FQ(ix: -0.70710678, iy: 0, iz: 0, r: 0.70710678); chr.simdScale = FV(0.01, 0.01, 0.01)
    scene.rootNode.addChildNode(holder); holder.addChildNode(spin); spin.addChildNode(model); model.addChildNode(chr)
    for i in 0..<D.names.count { let n = SCNNode(); n.name = D.names[i]; n.simdPosition = i == 0 ? D.restHips : D.pos[i]; n.simdOrientation = D.rest[i]; bones.append(n); let p = D.parent[i]; (p < 0 ? chr : bones[p]).addChildNode(n) }
    apply() }

  // Seen less clearly (another floor, a dark room): the light on the figure is turned down.
  func dim(_ k: Float) { if abs(k - dimK) < 0.01 { return }; dimK = k; for (l, base) in lights { l.intensity = base * CGFloat(k) } }

  func bone(_ n: String) -> SCNNode? { if let i = RigData.shared.index[n] { return bones[i] }; return nil }
  func bonePos(_ n: String) -> FV? { if let i = RigData.shared.index[n] { return RigData.shared.pos[i] }; return nil }

  // the skeleton's pose, handed to the shapes
  func apply() { let r = rig; holder.simdOrientation = fqY(r.heading + r.yaw); holder.simdScale = FV(r.height, r.height, r.height); spin.simdPosition = FV(0, r.spinY, 0); spin.simdOrientation = fqX(r.spinX)
    for i in 0..<bones.count { bones[i].simdOrientation = r.q[i] }; if !bones.isEmpty { bones[0].simdPosition = r.hips } }

  func tick(_ dt: Float) { hairT += dt; if !locks.isEmpty { let mv = fclamp(rig.speed / 2, 0, 1), w = 2.1 + mv * 3   // still, the hair barely stirs; walking, it trails and bounces
      for l in locks { let sx = (0.2 * mv + sin(hairT * w + l.ph) * (0.05 + 0.09 * mv)) * l.amp, sz = sin(hairT * 1.6 + l.ph * 1.7) * (0.04 + 0.08 * mv) * l.amp; l.n.simdOrientation = fqX(sx) * fqZ(sz) * l.q0 } }
    blinkT -= dt; if blinkT < -0.11 { blinkT = Float.random(in: 2..<6) }
    let want = blinkT < 0 || rig.ko != nil; if want != shut, faceM.count >= 2, let g = skull?.geometry { shut = want; g.materials = [faceM[want ? 1 : 0]] }
    else if want != shut, mhEyeM.count >= 2 { shut = want; for (k, mm) in mhEyeM.enumerated() { mm.diffuse.contents = want ? mhLid : mhEyeC[k] } } }   // a made body blinks by its lids coming down over the eyes

  func hold(_ name: String, pose: String = "low") { if name == heldName { return }; heldName = name; heldNode?.removeFromParentNode(); heldNode = nil; rig.held = nil
    if name == "wood" || name == "plank" { guard let chest = bone("Spine2") else { return }; let g = SCNNode(); g.simdPosition = FV(0, -8, 27)   // an armful, carried in front in both arms
      if name == "wood" { for (k, c) in ["6a4a2e", "7a5838", "5e4228"].enumerated() { let lg = figCyl(figMat(hex(c), shine: 4, spec: 0.04), 4.2, 4.2, 44, 8); lg.simdOrientation = fqZ(.pi / 2); lg.simdPosition = FV(0, Float(k) * 7.4 - 4, k == 1 ? 3 : 0); g.addChildNode(lg) } }
      else { g.addChildNode(figBox(figMat(hex("8a6a44"), shine: 4, spec: 0.04), 76, 3, 11, 0, 0, 0)); g.addChildNode(figBox(figMat(hex("7a5a38"), shine: 4, spec: 0.04), 72, 3, 11, 2, 3.4, 1)) }
      chest.addChildNode(g); heldNode = g; rig.held = ("Right", "both"); return }
    guard !name.isEmpty, let it = figItem(name), let hand = bone("RightHand") else { return }; hand.addChildNode(it); heldNode = it; rig.held = ("Right", pose) }

  // A mark left on them: a bruise, blood, dirt or a cut, on the head or the body. Small and matte; they stay until the look is set again.
  func mark(_ kind: String, head: Bool) { guard let host = head ? headG : bone("Spine2") else { return }; let slot = head ? 0 : 1; if marksN[slot] >= (head ? 6 : 7) { return }; marksN[slot] += 1
    let col = ["bruise": "4a2b50", "blood": "6a0c0c", "dirt": "6f5d40", "cut": "74100f"][kind] ?? "6a0c0c", soft = kind == "bruise" || kind == "dirt"
    let m = figMat(hex(col), shine: soft ? 2 : 34, spec: soft ? 0 : 0.15); if soft { m.transparency = 0.5; m.writesToDepthBuffer = false }
    let R: [Float] = head ? [8.8, 12.6, 10.2, 0, 11.2, 1.2] : trunk, side: Float = Bool.random() ? -1 : 1
    func rr(_ a: Float, _ b: Float) -> Float { return Float.random(in: a...b) }
    func spot(_ th: Float, _ ph: Float, _ sx: Float, _ sy: Float) { let cs = cos(ph), d = FV(sin(th) * cs, sin(ph), cos(th) * cs)
      let n = figEll(m, sx, sy, 0.15, R[3] + d.x * R[0] * 1.025, R[4] + d.y * R[1] * 1.025, R[5] + d.z * R[2] * 1.025); n.simdOrientation = fqBetween(FV(0, 0, 1), simd_normalize(FV(d.x / R[0], d.y / R[1], d.z / R[2]))); host.addChildNode(n); if !head { parts.append(n) } }
    // people are mostly seen side-on, so marks sit toward the side of the face and body
    if head { if kind == "blood" { let wh = Float.random(in: 0..<1)
        if wh < 0.3 { spot(side * 0.15, -0.12, 1, 1.1); spot(side * 0.2, -0.32, 0.7, 1.8) }                                          // nose, running to the lip
        else if wh < 0.68 { let t = side * rr(0.7, 1.1); spot(t, rr(0.32, 0.42), 1.9, 0.6); spot(t, rr(0.02, 0.18), 0.55, 2.4) }    // cut over the eye, a line down the cheek
        else { let t = side * rr(0.45, 0.75); spot(t, -0.48, 1.3, 0.7); spot(t, -0.66, 0.5, 1.4) } }                                 // split lip, down the chin
      else { spot(side * rr(0.7, 1.25), rr(-0.25, 0.28), rr(2.2, 3.1), rr(1.8, 2.6)) } }                                             // bruise or dirt on the cheek or jaw
    else if kind == "cut" { spot(side * rr(0.4, 1.1), rr(-0.3, 0.4), rr(4.5, 7), 0.6) }
    else if kind == "blood" { let t = side * rr(0.2, 0.9); spot(t, rr(0.25, 0.5), rr(0.8, 1.2), rr(0.9, 1.6)); spot(t + rr(-0.12, 0.12), rr(0, 0.2), rr(0.5, 0.8), rr(0.6, 1.1)) }   // drips on the chest
    else { spot(side * rr(0.4, 1.35), rr(-0.45, 0.45), rr(3.2, 5.8), rr(2.4, 4.2)) } }

  @discardableResult func add(_ bn: String, _ n: SCNNode) -> SCNNode { guard let b = bone(bn) else { return n }; b.addChildNode(n); parts.append(n); return n }

  // The painted pictures (cloth, skin, the face) take a moment to make, so they are painted off to the side and put on when ready; until
  // then the figure wears plain colours. now: paint them before going on (for a portrait, taken at once).
  static let paintQueue = DispatchQueue(label: "ashwinter.fig.paint", qos: .userInitiated)
  var lookGen = 0
  func paint(_ m: SCNMaterial, _ now: Bool, _ make: @escaping () -> UIImage) { if now { m.diffuse.contents = make(); return }; let gen = lookGen
    FigBody.paintQueue.async { let img = make(); DispatchQueue.main.async { [weak self] in if self?.lookGen == gen { m.diffuse.contents = img } } } }

  func setLook(_ L: FigLook, now: Bool = false, made: Bool = true) { look = L; lookGen += 1; for p in parts { p.removeFromParentNode() }; parts = []; locks = []; skull = nil; faceM = []; shut = false; marksN = [0, 0]
    var skinM = figMat(hex(L.skin)), topM = figMat(hex(L.top)), botM = figMat(hex(L.bottom)), shoeM = figMat(hex(L.shoes)), hatM = figMat(hex(L.hatColor))
    let hairM = figMat(hex(L.hairColor), shine: 22, spec: 0.14); do { let hc = L.hairColor, hsd = figSeed(L.hairColor); paint(hairM, now) { figHairImage(hc, hsd) }; hairM.diffuse.mipFilter = .linear }   // strands in it, and a sheen
    let beltM = figMat(hex("2a2018")), darkM = figMat(hex("1a1a1e"))
    var topL = topM, botL = botM, shoeL = shoeM   // the left arm and leg wear a different stretch of the same cloth
    if L.wear > 0 && FIG_WORN { let sd = max(1, L.wearSeed), wTop: Float = L.coat.isEmpty ? L.wear : 0.15
      func tx(_ col: String, _ k: Int, _ wr: Float, _ un: String) -> SCNMaterial { let m = figMat(hex(col), shine: 5, spec: 0.05); paint(m, now) { figClothImage(col, sd * 31 + k * 977, wr, un) }; m.diffuse.wrapS = .repeat; m.diffuse.wrapT = .clamp; m.diffuse.mipFilter = .linear; return m }
      topM = tx(L.top, 1, wTop, L.skin); botM = tx(L.bottom, 2, min(1, L.wear * 1.1), L.skin); shoeM = tx(L.shoes, 3, L.wear * 0.6, "14110f"); hatM = tx(L.hatColor, 4, L.wear * 0.5, "14110f")
      topL = tx(L.top, 5, wTop, L.skin); botL = tx(L.bottom, 6, min(1, L.wear * 1.1), L.skin); shoeL = shoeM
      skinM = figMat(hex(L.skin), shine: 12, spec: 0.08); let wr = L.wear, sk = L.skin; paint(skinM, now) { figSkinImage(sk, sd, wr) }; skinM.diffuse.wrapS = .repeat; skinM.diffuse.wrapT = .repeat }
    let b = fclamp(L.build, 0, 1.3), fat = flerp(0.86, 1.24, b), limb = flerp(0.88, 1.16, b), bw = flerp(0.94, 1.1, b), belly = flerp(0.95, 1.4, b)
    let mhName = FIG_MH.isEmpty ? (made && extraOn("madeBody") ? "mh_" + (L.female ? "f" : "m") + (L.build > 0.95 ? "_heavy" : (L.build < 0.32 ? "_slim" : "")) : "") : (FIG_MH == "-" ? "" : FIG_MH)   // the made body: by sex and build
    let eyeW = figMat(hex("eeeae2"), shine: 40, spec: 0.3), eyeI = figMat(hex(L.eyeColor), shine: 60, spec: 0.5); mhEyeM = []; mhEye = nil; let eyeP = figMat(hex("0a0806"), shine: 80, spec: 0.7)   // the dark of the eye, wet
    let mh = mhName.isEmpty ? nil : mhBody(mhName, [figMat(hex(L.skin), shine: 12, spec: 0.08), figMat(hex(L.top), shine: 3, spec: 0.03), figMat(mixCol(hex(L.bottom), .black, 0.06), shine: 7, spec: 0.07), figMat(hex(L.shoes), shine: 30, spec: 0.22), eyeW, eyeI, figMat(mixCol(hex(L.skin), hex("9a3a36"), 0.42), shine: 34, spec: 0.2), figMat(mixCol(hex(L.hairColor), hex(L.skin), 0.25), shine: 3, spec: 0.02), figMat(mixCol(hex(L.shoes), .black, 0.6), shine: 6, spec: 0.04), eyeP], cup: L.female ? Float(figSeed(L.skin + L.top + L.hairColor + "cup") % 1000) / 1000 * 1.7 - 0.75 : 0, grime: Int(figSeed(L.skin + L.top + L.bottom + L.hair + "grime") % 100000))
    if let m = mh { mhEye = m.eye; mhEyeM = [eyeW, eyeI, eyeP]; mhEyeC = [hex("eeeae2"), hex(L.eyeColor), hex("0a0806")]; mhLid = mixCol(hex(L.skin), .black, 0.12) }
    if mh == nil && !(FIG_SKIN && torso(L, topM, botM, beltM, skinM, fat, bw, belly, limb)) {
      add("Hips", figEll(botM, 15.2 * fat, 11.5, 10.6 * fat, 0, 1, 0)); if L.belt { add("Hips", figEll(beltM, 15.6 * fat, 2.2, 11 * fat, 0, 8.5, 0)) }
      add("Spine", figEll(topM, 14.6 * fat * flerp(1, 1.12, b), 17, 10 * fat * flerp(1, 1.2, b), 0, 5, 0.5))
      add("Spine1", figEll(topM, 15.6 * fat, 17, 10.4 * fat, 0, 6, 0)); add("Spine2", figEll(topM, 17 * bw, 13, 10.8 * fat, 0, 5, 0)); add("Neck", figEll(skinM, 4.9 * limb, 7, 4.9 * limb, 0, 1, 0)) }
    // limbs: turned profiles with the swell of muscle, round at the joints; cloth sits a little proud of the skin
    func part(_ m: SCNMaterial, _ child: String, _ ts: [Float], _ vs: [Float], _ t0: Float, _ t1: Float, _ grow: Float = 0, cap: Float = 1) -> SCNNode { let d = bonePos(child) ?? FV(0, 10, 0), len = simd_length(d)
      func r(_ t: Float) -> Float { return fkf(ts, vs, t) * limb + grow }
      var pts: [(Float, Float)] = []; let r0 = r(t0), r1 = r(t1)
      if t0 <= 0 { for i in 0..<6 { let a = -1.5708 + Float(i) * 0.2618; pts.append((max(0.001, r0 * cos(a)), r0 * sin(a) * cap)) } }   // cap: how tall the rounded top is; a shoulder's is low, so it sits under the slope of the trunk and not on it like a pad
      for i in 0...14 { let t = flerp(t0, t1, Float(i) / 14); pts.append((r(t), t * len)) }
      if t1 >= 1 { for i in 1...6 { let a = Float(i) * 0.2618; pts.append((max(0.001, r1 * cos(a)), len + r1 * sin(a))) } } else { pts.append((r1 - 1.1, t1 * len - 0.2)) }
      let n = SCNNode(geometry: figWith(figLathe(pts, 18), m)); n.simdOrientation = fqBetween(FV(0, 1, 0), simd_normalize(d)); return n }
    func capsule(_ m: SCNMaterial, _ child: String, _ r0: Float, _ r1: Float) -> SCNNode { let d = bonePos(child) ?? FV(0, 10, 0), len = simd_length(d); var pts: [(Float, Float)] = []
      for i in 0...5 { let a = -1.5708 + Float(i) * 0.31416; pts.append((max(0.001, r0 * cos(a)), r0 * sin(a))) }
      for i in 0...5 { let a = Float(i) * 0.31416; pts.append((max(0.001, r1 * cos(a)), len + r1 * sin(a))) }
      let n = SCNNode(geometry: figWith(figLathe(pts, 14), m)); n.simdOrientation = fqBetween(FV(0, 1, 0), simd_normalize(d)); return n }
    let AT: [Float] = [0, 0.3, 0.7, 1], AV: [Float] = [5.3, 5.5, 4.5, 4.1], FT: [Float] = [0, 0.22, 0.7, 1], FVV: [Float] = [4.1, 4.5, 3.3, 2.9], TT: [Float] = [0, 0.25, 0.7, 1], TV: [Float] = [9.5, 9.6, 7.3, 6.2], ST: [Float] = [0, 0.25, 0.62, 1], SV: [Float] = [5.9, 6.3, 4.6, 3.8]
    let slv = L.sleeves, shorts = L.legs == "shorts"
    for S in ["Left", "Right"] where mh == nil { let bare = slv == "none", tM = S == "Left" ? topL : topM, bM = S == "Left" ? botL : botM, sM = S == "Left" ? shoeL : shoeM, sh: Float = 5.3 * limb + (bare ? 0 : 0.8)
      add(S + "Arm", figEll(bare ? skinM : tM, sh * 0.96, sh * 0.5, sh * 0.96))
      if slv == "long" { add(S + "Arm", part(tM, S + "ForeArm", AT, AV, 0, 1, 0.7, cap: 0.5)) } else { add(S + "Arm", part(skinM, S + "ForeArm", AT, AV, 0, 1, cap: 0.5)); if slv == "short" { add(S + "Arm", part(tM, S + "ForeArm", AT, AV, 0, 0.56, 0.9, cap: 0.5)) } }
      add(S + "ForeArm", part(skinM, S + "Hand", FT, FVV, 0, 1)); if slv == "long" { add(S + "ForeArm", part(tM, S + "Hand", FT, [4.9, 5.1, 4.4, 4.0], 0, 0.93, 0)) }
      let sx: Float = S == "Left" ? -1 : 1, fin = figEll(skinM, 3.5, 4.3, 1.55, 0, 10.6, 0.7); fin.simdOrientation = fqX(0.3)   // palm, fingers curled a little, thumb
      add(S + "Hand", figEll(skinM, 3.9, 4.8, 1.9, 0, 4.6, 0)); add(S + "Hand", fin); let th = figEll(skinM, 1.35, 3.3, 1.4, sx * 3.7, 4.6, 1.3); th.simdOrientation = fqZ(sx * 0.45); add(S + "Hand", th)
      if shorts { add(S + "UpLeg", part(skinM, S + "Leg", TT, TV, 0, 1)); add(S + "UpLeg", part(bM, S + "Leg", TT, TV, 0, 0.7, 1.2)) } else { add(S + "UpLeg", part(bM, S + "Leg", TT, TV, 0, 1, 0.8)) }
      if shorts { add(S + "Leg", part(skinM, S + "Foot", ST, SV, 0, 1)) } else { add(S + "Leg", part(bM, S + "Foot", ST, [7, 7.1, 6.3, 6.0], 0, 0.95, 0)); add(S + "Leg", part(skinM, S + "Foot", ST, SV, 0.8, 1)) }
      add(S + "Foot", capsule(sM, S + "ToeBase", 5.2, 4.6)); add(S + "ToeBase", figEll(sM, 4.8, 6.4, 3.6, 0, 3.2, 0)) }
    // head: skull with a painted face, ears, hair, beard, hat, glasses
    let H = SCNNode(); H.simdScale = FV(L.headSize, L.headSize, L.headSize); add("Head", H); headG = H; trunk = [16.4 * bw, 13, 11.3 * fat, 0, 5, 0]
    var rx: Float = 8.3 * L.faceWidth * flerp(0.97, 1.07, L.jaw), ry: Float = 12.9 * L.faceLength * flerp(1.05, 0.9, L.jaw), rz: Float = 10.0, cy: Float = 11.2, cz: Float = 1.2
    if let m = mh, m.hair.count == 5 { let k = 1 / L.headSize; rx = m.hair[0] * k; ry = m.hair[1] * k; rz = m.hair[2] * k; cy = m.hair[3] * k; cz = m.hair[4] * k }   // hair sits on the made body's own skull
    headDim = [rx, ry, rz, cy, cz]; bandaged = 0
    if mh == nil {
    for shutEyes in [false, true] { let m = SCNMaterial(); m.lightingModel = .blinn; m.diffuse.contents = hex(L.skin); paint(m, now) { figFaceImage(L, closed: shutEyes) }; m.diffuse.mipFilter = .linear; m.specular.contents = UIColor(white: 0.08, alpha: 1); m.shininess = 10; m.isDoubleSided = true; faceM.append(m) }
    let sk = SCNNode(geometry: figWith(figSphere(96, 64, shape: figHeadShape(L, plain: false)), faceM[0])); sk.simdScale = FV(rx, ry, rz); sk.simdPosition = FV(0, cy, cz); H.addChildNode(sk); skull = sk
    let er = L.earSize; H.addChildNode(figEll(skinM, 1 * er, 2.5 * er, 1.7 * er, -rx + 0.15, cy - 2.2, cz - 0.8)); H.addChildNode(figEll(skinM, 1 * er, 2.5 * er, 1.7 * er, rx - 0.15, cy - 2.2, cz - 0.8)) }
    func dome(_ m: SCNMaterial, _ s: Float, _ th: Float, _ tilt: Float, _ yo: Float = 0) -> SCNNode { let ca = cos(-tilt), sa = sin(-tilt)   // tipped back first, then stretched: the cap follows the skull whatever its shape
      let n = SCNNode(geometry: figWith(figSphere(24, 14, thL: th, shape: { p in FV(p.x, p.y * ca - p.z * sa, p.y * sa + p.z * ca) }), m)); n.simdScale = FV(rx * s, ry * s, rz * s); n.simdPosition = FV(0, cy + yo, cz); return n }
    let hs = L.hair
    if hs == "buzz" { H.addChildNode(dome(hairM, 1.035, 1.5, 0.42)) }
    else if hs == "short" { H.addChildNode(dome(hairM, 1.07, 1.62, 0.5, 0.3)) }
    else if hs == "long" { H.addChildNode(dome(hairM, 1.09, 1.7, 0.5, 0.3)); H.addChildNode(figEll(hairM, 10.2, 15, 6.2, 0, cy - 7, cz - 5.4)) }
    else if hs == "ponytail" { H.addChildNode(dome(hairM, 1.06, 1.62, 0.5, 0.3)); H.addChildNode(figEll(hairM, 3, 3, 3, 0, cy + 4, cz - 10.6)) }
    else if hs == "bun" { H.addChildNode(dome(hairM, 1.06, 1.62, 0.5, 0.3)); H.addChildNode(figEll(hairM, 4.4, 4.2, 4.4, 0, cy + 11.5, cz - 5)) }
    else if hs == "afro" { H.addChildNode(dome(hairM, 1.38, 1.6, 0.62, 1.5)) }
    else if hs == "mohawk" { H.addChildNode(figEll(hairM, 1.5, 6.5, 10.5, 0, cy + 8.2, cz - 1.5)); H.addChildNode(dome(hairM, 1.015, 1.2, 0.5)) }
    // Real hair: locks rooted round the head that hang, swing as they move and trail behind when they walk. A ponytail is a chain that whips.
    let hd = FigDice(figSeed(L.hairColor + hs + L.skin))
    func on(_ a: Float, _ e: Float, _ k: Float = 1.06) -> FV { return FV(sin(e) * sin(a) * rx * k, cy + cos(e) * ry * k, cz + sin(e) * cos(a) * rz * k) }
    func lock(_ root: FV, _ dir: FV, _ len: Float, _ r0: Float, _ amp: Float, _ segs: Int = 1, into: SCNNode? = nil) { var host: SCNNode = into ?? H, at = root, ph = hd.f() * 6.28
      for k in 0..<segs { let pv = SCNNode(); pv.simdPosition = at; let q0 = k == 0 ? fqBetween(FV(0, -1, 0), simd_normalize(dir)) : FQ(ix: 0, iy: 0, iz: 0, r: 1); pv.simdOrientation = q0
        let t0 = Float(k) / Float(segs), t1 = Float(k + 1) / Float(segs), sl = len / Float(segs), c = figCyl(hairM, r0 * (1 - t0 * 0.75), r0 * (1 - t1 * 0.75) + 0.12, sl, 7); c.simdPosition = FV(0, -sl / 2, 0); pv.addChildNode(c)
        host.addChildNode(pv); locks.append((pv, q0, ph, amp)); host = pv; at = FV(0, -sl * 0.92, 0); ph += 0.7 } }
    func out(_ a: Float) -> FV { return FV(sin(a), 0, cos(a)) }
    if hs == "short" { for _ in 0..<16 { let a = 1.2 + hd.f() * 3.9, e = 1.05 + hd.f() * 0.45; lock(on(a, e), FV(0, -1, 0) + out(a) * 0.35, 3 + hd.f() * 1.8, 1.25, 0.5) }
      for _ in 0..<5 { let a = (hd.f() - 0.5) * 1.3; lock(on(a, 0.72), FV(0, -1, 0) + out(a) * 0.7, 2.4 + hd.f() * 0.8, 1.05, 0.4) } }   // a fringe over the forehead, short of the eyes
    else if hs == "long" { for _ in 0..<28 { let a = 1.0 + hd.f() * 4.3, e = 0.85 + hd.f() * 0.6; lock(on(a, e), FV(0, -1, 0) + out(a) * 0.22, 13 + hd.f() * 6, 2.7, 0.8, 2) }
      for _ in 0..<4 { let a = (hd.f() - 0.5) * 1.2; lock(on(a, 0.62), FV(0, -1, 0) + out(a) * 0.8, 2.6, 1.1, 0.4) } }
    else if hs == "ponytail" { lock(FV(0, cy + 3, cz - 11.4), FV(0, -1, -0.45), 15, 2.6, 1.2, 4); for _ in 0..<3 { let a = 2.6 + hd.f() * 1.1; lock(on(a, 1.45), FV(0, -1, 0) + out(a) * 0.3, 3, 0.8, 0.6) } }
    else if hs == "bun" { for _ in 0..<4 { let a = 2.5 + hd.f() * 1.3; lock(on(a, 1.5), FV(0, -1, 0) + out(a) * 0.3, 3.5 + hd.f() * 1.5, 0.7, 0.7) } }
    else if hs == "afro" { for _ in 0..<26 { let a = hd.f() * 6.28, e = hd.f() * 1.45; if e > 0.9 && cos(a) > 0.45 { continue }; let c = figEll(hairM, 2.1 + hd.f() * 0.6, 2.1 + hd.f() * 0.6, 2.1 + hd.f() * 0.6); c.simdPosition = FV(sin(e) * sin(a) * rx * 1.36, cy + 1.5 + cos(e) * ry * 1.3, cz + sin(e) * cos(a) * rz * 1.36); H.addChildNode(c) } }   // tight curls over the round of it
    let hatless = L.hat == "none" && L.head.isEmpty
    if L.wear > 0.3 && hs != "bald" && hs != "buzz" && hatless { let dice = FigDice(UInt32(truncatingIfNeeded: max(1, L.wearSeed) * 53 + 11))   // tufts that stand out from the head at whatever angle they slept at
      for _ in 0..<Int((4 + L.wear * 8).rounded()) { let a = dice.f() * 6.2832, e = 0.15 + dice.f() * 1.15, nx = sin(e) * cos(a), ny = cos(e), nz = sin(e) * sin(a) - 0.25, ln = 1.6 + dice.f() * 2.2
        let w1 = 1.1 + dice.f() * 1.2, w2 = 1.0 + dice.f() * 1.0, q = figEll(hairM, w1, ln, w2, nx * rx * 1.05, cy + ny * ry * 1.05 + 0.3, cz + nz * rz * 1.05)
        let dir = FV(nx * 0.5 + (dice.f() - 0.5) * 1.6, ny * 0.5 + (dice.f() - 0.5) * 0.9, nz * 0.5 + (dice.f() - 0.5) * 1.6); q.simdOrientation = fqBetween(FV(0, 1, 0), simd_normalize(dir)); H.addChildNode(q) } }
    if L.beard == "full" { let g = SCNNode(geometry: figWith(figSphere(20, 10, phi0: 0.35, phiL: 2.44, th0: 1.78, thL: 1.05, shape: figHeadShape(L, plain: true)), hairM)); g.simdScale = FV(rx * 1.06, ry * 1.1, rz * 1.07); g.simdPosition = FV(0, cy, cz); H.addChildNode(g) }
    if L.head.isEmpty { if L.hat == "cap" { H.addChildNode(dome(hatM, 1.1, 1.38, 0.32, 0.6)); H.addChildNode(figEll(hatM, 7.6, 0.7, 6.5, 0, cy + 6.6, cz + 12.2)) }
      else if L.hat == "beanie" { H.addChildNode(dome(hatM, 1.1, 1.52, 0.38, 0.5)); H.addChildNode(figEll(hatM, 2, 2, 2, 0, cy + 13.4, cz - 2)) } }
    if !L.glasses.isEmpty { let gs = L.glasses, big = gs == "big", sq = gs == "square", fm = gs == "wire" ? figMat(hex("8a8478")) : darkM, rr: Float = big ? 3.1 : (sq ? 2.7 : 2.5)   // round, square, big, wire or dark; one lens may be cracked
      let lens = figMat(hex(gs == "dark" ? "14161a" : "bfd6e0"), shine: 90, spec: 0.5); lens.transparency = gs == "dark" ? 0.82 : 0.2; lens.writesToDepthBuffer = false
      for sx in [Float(-1), 1] { let piv = SCNNode(); piv.simdPosition = FV(sx * 3.95 * L.eyeSpacing, cy - 0.1, cz + rz - 0.55); piv.simdOrientation = fqY(sx * 0.38)
        let tg = SCNTorus(ringRadius: CGFloat(rr), pipeRadius: gs == "wire" ? 0.2 : 0.34); tg.ringSegmentCount = sq ? 4 : 18; tg.pipeSegmentCount = 6; tg.materials = [fm]; let ring = SCNNode(geometry: tg)
        ring.simdOrientation = fqX(.pi / 2) * fqY(sq ? .pi / 4 : 0); let k: Float = sq ? 1.12 : 1.06; ring.simdScale = FV(k, 1, k); piv.addChildNode(ring)
        let lg = SCNCylinder(radius: CGFloat(rr * (sq ? 0.78 : 1)), height: 0.05); lg.radialSegmentCount = sq ? 4 : 16; lg.materials = [lens]; let ln = SCNNode(geometry: lg); ln.simdOrientation = fqX(.pi / 2) * fqY(sq ? .pi / 4 : 0); piv.addChildNode(ln)
        if L.glassesCracked && sx > 0 { for a in [Float(0.4), 2.3, 4.1] { let ck = figCyl(figMat(hex("e8eef0")), 0.07, 0.07, rr * 1.5, 4); ck.simdOrientation = fqZ(a); ck.simdPosition = FV(cos(a) * 0.4, sin(a) * 0.4, 0.05); piv.addChildNode(ck) } }
        H.addChildNode(piv)
        let arm = figCyl(fm, 0.22, 0.22, 9, 5); arm.simdOrientation = fqX(.pi / 2); arm.simdPosition = FV(sx * (rx * 0.87), cy + 0.2, cz + rz - 5.6); H.addChildNode(arm)
        if sx > 0 { let br = figCyl(fm, 0.28, 0.28, 2.4, 6); br.simdOrientation = fqZ(.pi / 2); br.simdPosition = FV(0, cy + 0.1, cz + rz - 0.1); H.addChildNode(br) } } }
    dress(L, H, fat, bw, topM, rx, ry, rz, cy, cz)
    rig.height = L.height
    let ps = figSeed(L.skin + L.hairColor + L.top + L.hair + L.bottom), pr = Float(ps % 1000) / 1000, pq = Float((ps / 1000) % 1000) / 1000   // their own way of carrying themselves
    rig.slouch = fclamp(0.1 + L.tired * 0.35 + L.age * 0.3 + (pr - 0.45) * 0.7 + max(0, L.build - 0.8) * 0.4, 0, 1)
    rig.heavy = fclamp((L.build - 0.75) / 0.5, 0, 1); rig.pace = 0.93 + pq * 0.14 - rig.heavy * 0.2 - L.age * 0.06; rig.swing = fclamp(1.05 - L.tired * 0.3 - rig.heavy * 0.2 - pr * 0.2, 0.45, 1)
    if L.grubby { mark("dirt", head: false); mark("dirt", head: true) } }

  // What is worn over the body: a long coat's skirt, a fur collar, a hood, a vest with its plates and pouches, boots, a hat or helmet, a pack.
  func dress(_ L: FigLook, _ H: SCNNode, _ fat: Float, _ bw: Float, _ topM: SCNMaterial, _ rx: Float, _ ry: Float, _ rz: Float, _ cy: Float, _ cz: Float) {
    let cream = figMat(hex("e6dcc2"), shine: 4, spec: 0.05)
    func darker(_ c: String, _ k: CGFloat) -> UIColor { var r: CGFloat = 0, g: CGFloat = 0, b: CGFloat = 0, al: CGFloat = 0; hex(c).getRed(&r, green: &g, blue: &b, alpha: &al); return UIColor(red: r * k, green: g * k, blue: b * k, alpha: 1) }
    if !L.coat.isEmpty { if L.coat == "wool" { let skn = figCyl(topM, 15.4 * fat, 17.6 * fat, 30, 16); skn.simdPosition = FV(0, -12, 0); skn.simdScale = FV(1, 1, 0.72); add("Hips", skn) }
      if L.coat == "parka" || L.coat == "fancycoat" { let tg = SCNTorus(ringRadius: 6.6, pipeRadius: 2.9); tg.materials = [cream]; let col = SCNNode(geometry: tg); col.simdPosition = FV(0, 0.6, 0.6); col.simdScale = FV(1.25, 1, 1); add("Neck", col) }
      if L.coat == "parka" { add("Spine2", figEll(topM, 8.4, 7.4, 5.2, 0, 15, -8.6)) } }
    if !L.vest.isEmpty, let V = gearDef(L.vest) { let vm = figMat(hex(V.col), shine: 6, spec: 0.06)
      add("Spine1", figEll(vm, 16.9 * fat, 16.5, 11.9 * fat, 0, 6, 0.3)); add("Spine2", figEll(vm, 18.2 * bw, 11.5, 12.2 * fat, 0, 2.5, 0.3)); add("Spine", figEll(vm, 15.9 * fat, 12, 11.4 * fat, 0, 8, 0.6))
      if L.vest == "vest" || L.vest == "plate" { add("Spine1", figBox(figMat(darker(V.col, 0.7), shine: 4, spec: 0.05), 20 * fat, 17, 3, 0, 8, 11 * fat)) }
      if L.vest == "plate" { let pm = figMat(darker(V.col, 0.82), shine: 4, spec: 0.05); for px in [Float(-7.5), 0, 7.5] { add("Spine", figBox(pm, 6, 8, 4, px * fat, 9, 11.6 * fat)) } } }
    if !L.boots.isEmpty, let Bt = gearDef(L.boots) { let bm = figMat(hex(Bt.col), shine: 14)
      for S in ["Left", "Right"] { guard let fp = bonePos(S + "Foot") else { continue }; let len = simd_length(fp), qd = fqBetween(FV(0, 1, 0), simd_normalize(fp))
        let q = figCyl(bm, 7.3, 6.6, len * 0.34, 12); q.simdOrientation = qd; q.simdPosition = fp * 0.85; add(S + "Leg", q)
        if L.boots == "winter" { let c2 = figCyl(cream, 7.9, 7.9, 4.5, 12); c2.simdOrientation = qd; c2.simdPosition = fp * 0.69; add(S + "Leg", c2) } } }
    if !L.head.isEmpty && L.head != "woolhat", let Hd = gearDef(L.head) { let hm = figMat(hex(Hd.col), shine: L.head == "ushanka" ? 4 : 40, spec: L.head == "ushanka" ? 0.04 : 0.25)
      func dome(_ m: SCNMaterial, _ s: Float, _ th: Float, _ tilt: Float, _ yo: Float) -> SCNNode { let ca = cos(-tilt), sa = sin(-tilt)
        let n = SCNNode(geometry: figWith(figSphere(24, 14, thL: th, shape: { p in FV(p.x, p.y * ca - p.z * sa, p.y * sa + p.z * ca) }), m)); n.simdScale = FV(rx * s, ry * s, rz * s); n.simdPosition = FV(0, cy + yo, cz); return n }
      if L.head == "hardhat" { H.addChildNode(dome(hm, 1.15, 1.3, 0.1, 1.2)); H.addChildNode(figEll(hm, 12.4, 0.9, 13.2, 0, cy + 4.6, cz + 1.6)); H.addChildNode(figEll(hm, 1.2, 2.2, 9, 0, cy + 12.6, cz)) }
      else if L.head == "ushanka" { H.addChildNode(dome(hm, 1.14, 1.5, 0.3, 0.6)); H.addChildNode(figEll(hm, 2.4, 7.2, 5.6, -rx * 1.03, cy - 2.4, cz - 1)); H.addChildNode(figEll(hm, 2.4, 7.2, 5.6, rx * 1.03, cy - 2.4, cz - 1)); H.addChildNode(figEll(cream, 8.4, 2.4, 2.0, 0, cy + 8.6, cz + 7.6)) }
      else { H.addChildNode(dome(hm, 1.17, 1.72, 0.22, 0.5))   // a riot helmet, with its visor
        let vm = figMat(hex("9fc4d8"), shine: 90, spec: 0.5); vm.transparency = 0.38; vm.writesToDepthBuffer = false
        let vz = SCNNode(geometry: figWith(figSphere(20, 10, phi0: 0.52, phiL: 2.1, th0: 1.25, thL: 0.62), vm)); vz.simdScale = FV(rx * 1.2, ry * 1.2, rz * 1.26); vz.simdPosition = FV(0, cy + 0.5, cz); H.addChildNode(vz) } }
    if L.head == "woolhat", let Hd = gearDef(L.head) { let hm = figMat(hex(Hd.col)), ca = cos(Float(-0.38)), sa = sin(Float(-0.38))
      let n = SCNNode(geometry: figWith(figSphere(24, 14, thL: 1.52, shape: { p in FV(p.x, p.y * ca - p.z * sa, p.y * sa + p.z * ca) }), hm)); n.simdScale = FV(rx * 1.1, ry * 1.1, rz * 1.1); n.simdPosition = FV(0, cy + 0.5, cz); H.addChildNode(n); H.addChildNode(figEll(hm, 2, 2, 2, 0, cy + 13.4, cz - 2)) }
    if L.mask { let mm = figMat(hex("2a2c2a"), shine: 30, spec: 0.2); H.addChildNode(figEll(mm, 5.4, 5.6, 4.2, 0, cy - 5.2, cz + rz - 1.6)); let can = figCyl(mm, 2.2, 2.2, 4.4, 10); can.simdOrientation = fqX(.pi / 2); can.simdPosition = FV(0, cy - 6.4, cz + rz + 2.6); H.addChildNode(can) }
    if L.pack { add("Spine2", figBox(figMat(hex("6b5a40"), shine: 6, spec: 0.05), 27, 34, 13, 0, 4, -15)) } }

  // The trunk as skinned tubes in the standing pose: trousers to the waist, shirt to the collar, neck above. Each ring of the tube
  // follows the bones nearest it, so the body bends without seams.
  func torso(_ L: FigLook, _ topM: SCNMaterial, _ botM: SCNMaterial, _ beltM: SCNMaterial, _ skinM: SCNMaterial, _ fat: Float, _ bw: Float, _ belly: Float, _ limb: Float) -> Bool {
    let D = RigData.shared; var bind: [simd_float4x4] = []
    for i in 0..<D.names.count { var m = simd_float4x4(D.rest[i]); let t = i == 0 ? D.restHips : D.pos[i]; m.columns.3 = SIMD4<Float>(t.x, t.y, t.z, 1); let p = D.parent[i]; bind.append(p < 0 ? m : bind[p] * m) }
    func P(_ n: String) -> FV? { guard let i = D.index[n] else { return nil }; let c = bind[i].columns.3; return FV(c.x, c.y, c.z) }
    guard let hips = P("Hips"), let sp = P("Spine"), let s1 = P("Spine1"), let s2 = P("Spine2"), let nk = P("Neck"), let hd = P("Head"), let la = P("LeftArm"), let ra = P("RightArm") else { return false }
    let up = simd_normalize(hd - hips); var lx = la - ra; lx = simd_normalize(lx - up * simd_dot(lx, up)); let fr = simd_normalize(simd_cross(lx, up)), sw = simd_distance(la, ra) / 2
    struct Ring { var c: FV; var rx: Float; var rf: Float; var rb: Float; var w: [String: Float] }
    func at(_ p: FV, _ dy: Float) -> FV { return p + up * dy }
    func R(_ c: FV, _ rx: Float, _ rf: Float, _ rb: Float, _ w: [String: Float]) -> Ring { return Ring(c: c, rx: rx, rf: rf * 1.12, rb: rb * 1.1, w: w) }
    func cr(_ a: Float, _ b: Float, _ c: Float, _ d: Float, _ t: Float) -> Float { let l = (c - a) * t, q = (2 * a - 5 * b + 4 * c - d) * t * t, k = (3 * b - a - 3 * c + d) * t * t * t; return 0.5 * (2 * b + l + q + k) }
    func tube(_ rings: [Ring], _ mat: SCNMaterial, _ cap0: Bool, _ cap1: Bool) { let N = 22, K = 4; var fine: [Ring] = []
      for i in 0..<(rings.count - 1) { let a = rings[max(0, i - 1)], b = rings[i], c = rings[i + 1], d = rings[min(rings.count - 1, i + 2)]
        for j in 0..<(i == rings.count - 2 ? K + 1 : K) { let t = Float(j) / Float(K); var w: [String: Float] = [:]; for (k, v) in b.w { w[k, default: 0] += v * (1 - t) }; for (k, v) in c.w { w[k, default: 0] += v * t }
          let cc = FV(cr(a.c.x, b.c.x, c.c.x, d.c.x, t), cr(a.c.y, b.c.y, c.c.y, d.c.y, t), cr(a.c.z, b.c.z, c.c.z, d.c.z, t))
          fine.append(Ring(c: cc, rx: cr(a.rx, b.rx, c.rx, d.rx, t), rf: cr(a.rf, b.rf, c.rf, d.rf, t), rb: cr(a.rb, b.rb, c.rb, d.rb, t), w: w)) } }
      var pos: [FV] = [], uvs: [CGPoint] = [], si: [UInt16] = [], wt: [Float] = [], ix: [Int32] = []
      func put(_ p: FV, _ w: [String: Float], _ uu: CGFloat = 0.5, _ vv: CGFloat = 0.5) { pos.append(p); uvs.append(CGPoint(x: uu, y: 1 - vv)); var e: [(String, Float)] = []; for (k, v) in w where v > 0.001 && D.index[k] != nil { e.append((k, v)) }; e.sort { $0.1 > $1.1 }; if e.count > 4 { e = Array(e[0..<4]) }
        var tot: Float = 0; for q in e { tot += q.1 }; tot = max(0.0001, tot)
        for k in 0..<4 { if k < e.count { si.append(UInt16(D.index[e[k].0] ?? 0)); wt.append(e[k].1 / tot) } else { si.append(0); wt.append(0) } } }
      for (fi, r) in fine.enumerated() { for j in 0..<N { let th = Float(j) / Float(N) * 6.2832, sn = sin(th), cs = cos(th); var w = r.w   // "_sh": how much the sides of this ring go with the collarbones, so the shoulders move with the arms
        if let k = w["_sh"] { w["_sh"] = nil; let s = k * cs * cs; for key in Array(w.keys) { w[key] = (w[key] ?? 0) * (1 - s) }; w[cs > 0 ? "LeftShoulder" : "RightShoulder"] = s }
        put(r.c + lx * (cs * r.rx) + fr * (sn * (sn > 0 ? r.rf : r.rb)), w, CGFloat(j) / CGFloat(N), 0.08 + 0.84 * CGFloat(fi) / CGFloat(max(1, fine.count - 1))) } }
      for i in 0..<(fine.count - 1) { for j in 0..<N { let A = Int32(i * N + j), Bq = Int32(i * N + (j + 1) % N), C = A + Int32(N), Dq = Bq + Int32(N); ix.append(A); ix.append(C); ix.append(Bq); ix.append(Bq); ix.append(C); ix.append(Dq) } }
      if cap0 { let c = Int32(pos.count); put(fine[0].c, fine[0].w); for j in 0..<N { ix.append(c); ix.append(Int32(j)); ix.append(Int32((j + 1) % N)) } }
      if cap1 { let c = Int32(pos.count), o = (fine.count - 1) * N; put(fine[fine.count - 1].c, fine[fine.count - 1].w); for j in 0..<N { ix.append(c); ix.append(Int32(o + (j + 1) % N)); ix.append(Int32(o + j)) } }
      let geo = figGeo(pos, figFaceNormals(pos, ix), uvs, ix); geo.materials = [mat]
      let wSrc = SCNGeometrySource(data: wt.withUnsafeBufferPointer { Data(buffer: $0) }, semantic: .boneWeights, vectorCount: pos.count, usesFloatComponents: true, componentsPerVector: 4, bytesPerComponent: 4, dataOffset: 0, dataStride: 16)
      let iSrc = SCNGeometrySource(data: si.withUnsafeBufferPointer { Data(buffer: $0) }, semantic: .boneIndices, vectorCount: pos.count, usesFloatComponents: false, componentsPerVector: 4, bytesPerComponent: 2, dataOffset: 0, dataStride: 8)
      let node = SCNNode(geometry: geo); node.skinner = SCNSkinner(baseGeometry: geo, bones: bones, boneInverseBindTransforms: bind.map { NSValue(scnMatrix4: SCNMatrix4($0.inverse)) }, boneWeights: wSrc, boneIndices: iSrc)
      chr.addChildNode(node); parts.append(node) }
    let Hw: [String: Float] = ["Hips": 1], tuck = L.belt
    tube([R(at(hips, -15), 5 * fat, 4.5, 4.5, Hw), R(at(hips, -11), 12.6 * fat, 8.4, 9.4 * fat, Hw), R(at(hips, -5), 16 * fat, 9.6 * fat, 11.2 * fat, Hw), R(at(hips, 2), 15.6 * fat, 9.9 * belly, 10.4 * fat, Hw), R(at(hips, 9), 14.5 * fat, 9.8 * belly, 9.4 * fat, ["Hips": 0.55, "Spine": 0.45])], botM, true, true)
    if tuck { tube([R(at(hips, 6.4), 15.3 * fat, 10.3 * belly, 10.1 * fat, Hw), R(at(hips, 7.8), 15.5 * fat, 10.6 * belly, 10.3 * fat, ["Hips": 0.7, "Spine": 0.3]), R(at(hips, 9.4), 15.1 * fat, 10.4 * belly, 9.9 * fat, ["Hips": 0.55, "Spine": 0.45])], beltM, true, true) }
    var shirt: [Ring] = tuck ? [R(at(hips, 8), 14.3 * fat, 9.6 * belly, 9.2 * fat, ["Hips": 0.6, "Spine": 0.4])] : [R(at(hips, 1.5), 16.5 * fat, 10.6 * belly, 11.2 * fat, Hw), R(at(hips, 8), 15.3 * fat, 10.5 * belly, 10.1 * fat, ["Hips": 0.6, "Spine": 0.4])]
    shirt.append(R(at(sp, 4), 14.3 * fat, 9.9 * belly, 9.2 * fat, ["Spine": 1])); shirt.append(R(s1, 14.9 * fat, 10.3 * flerp(1, belly, 0.5) * fat, 9.5 * fat, ["Spine": 0.5, "Spine1": 0.5])); shirt.append(R(at(s1, 6), 15.8 * bw, 10.9 * fat, 9.9 * fat, ["Spine1": 1]))
    shirt.append(R(s2, 16.6 * bw, 11.3 * fat, 10.1 * fat, ["Spine1": 0.5, "Spine2": 0.5])); shirt.append(R(at(s2, 6), max(16.2 * bw, sw + 1.2), 10.9 * fat, 10.2 * fat, ["Spine2": 1, "_sh": 0.25])); shirt.append(R(at(s2, 8.6), max(14.6 * bw, sw - 0.6), 9.8 * fat, 9.6 * fat, ["Spine2": 1, "_sh": 0.6])); shirt.append(R(at(s2, 10.6), sw - 2.6, 8.6, 8.7, ["Spine2": 1, "_sh": 0.75]))
    shirt.append(R(at(s2, 12.4), sw * 0.72, 7.4, 7.7, ["Spine2": 1, "_sh": 0.45])); shirt.append(R(at(s2, 14.2), sw * 0.5, 6.6, 7.0, ["Spine2": 1])); shirt.append(R(at(nk, 1.2), 6.7 * limb, 6.1 * limb, 6.5 * limb, ["Spine2": 0.5, "Neck": 0.5]))   // the shoulders slope from the neck down over the tops of the arms
    tube(shirt, topM, true, false)
    tube([R(at(s2, 11), 7 * limb, 6.4 * limb, 6.6 * limb, ["Spine2": 1]), R(nk, 5.7 * limb, 5.5 * limb, 5.7 * limb, ["Spine2": 0.5, "Neck": 0.5]), R(hd, 5.2 * limb, 5.3 * limb, 5.4 * limb, ["Neck": 0.5, "Head": 0.5]), R(at(hd, 5), 5 * limb, 5.2 * limb, 5.2 * limb, ["Head": 1])], skinM, false, false)
    return true }
}

extension FigBody {
  // Hurt, and it shows: a bandage round the forearm, and when it is bad one round the head as well
  func setBandage(_ k: Int) { if k == bandaged { return }; bandaged = k
    for n in parts where n.name == "bandage" { n.removeFromParentNode() }; parts.removeAll { $0.name == "bandage" }
    let m = figMat(hex("ece6d8"), shine: 4, spec: 0.02)
    let m2 = figMat(hex("d8d0be"), shine: 4, spec: 0.02), blood = figMat(hex("7a2018"), shine: 2, spec: 0)
    if k >= 1 { let n = SCNNode(); n.name = "bandage"; n.simdPosition = FV(0, 11, 0); add("LeftForeArm", n)   // wound round in overlapping turns, not one clean sleeve
      for j in 0..<4 { let t = SCNTube(innerRadius: 2.2, outerRadius: CGFloat(3.25 + Float(j % 2) * 0.12), height: 1.9); t.materials = [j % 2 == 0 ? m : m2]; let w = SCNNode(geometry: t); w.simdPosition = FV(0, Float(j) * 1.45 - 2.2, 0); w.simdOrientation = fqX(j % 2 == 0 ? 0.13 : -0.1) * fqZ(j % 2 == 0 ? -0.08 : 0.1); n.addChildNode(w) }
      let sp = SCNNode(geometry: SCNSphere(radius: 1.25)); sp.geometry?.materials = [blood]; sp.simdScale = FV(1, 1.25, 0.35); sp.simdPosition = FV(0.6, 0.4, 3.2); n.addChildNode(sp)   // it has bled through
      let tail = SCNNode(geometry: SCNBox(width: 0.9, height: 2.6, length: 0.25, chamferRadius: 0.1)); tail.geometry?.materials = [m2]; tail.simdPosition = FV(-2.6, -3.4, 1.9); tail.simdOrientation = fqZ(0.5); n.addChildNode(tail) }   // the loose end of the knot
    if k >= 2, let H = headG { let d = headDim, t = SCNTube(innerRadius: CGFloat(d[0] * 0.99), outerRadius: CGFloat(d[0] * 1.07), height: 2.6); t.materials = [m]
      let n = SCNNode(geometry: t); n.name = "bandage"; n.simdScale = FV(1, 1, d[2] / d[0]); n.simdPosition = FV(0, d[3] + d[1] * 0.42, d[4]); H.addChildNode(n); parts.append(n)
      let spot = SCNNode(geometry: SCNSphere(radius: 1.1)); spot.geometry?.materials = [figMat(hex("8a2a20"), shine: 2, spec: 0)]; spot.simdScale = FV(1, 0.8, 0.3); spot.simdPosition = FV(d[0] * 0.4, 0, d[0] * 1.08); n.addChildNode(spot)
      let t2 = SCNTube(innerRadius: CGFloat(d[0] * 1.0), outerRadius: CGFloat(d[0] * 1.085), height: 2.2); t2.materials = [m2]; let n2 = SCNNode(geometry: t2); n2.simdPosition = FV(0, 0.9, 0); n2.simdOrientation = fqZ(0.16); n.addChildNode(n2)   // a second turn, crossing the first
      let kn = SCNNode(geometry: SCNSphere(radius: 1.3)); kn.geometry?.materials = [m2]; kn.simdScale = FV(1.2, 0.8, 0.6); kn.simdPosition = FV(0, 0.2, -d[0] * 1.08); n.addChildNode(kn) } }
}
