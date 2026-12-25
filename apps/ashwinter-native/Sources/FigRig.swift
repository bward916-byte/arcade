import Foundation
import simd

// The live figure's skeleton and motion, the web game's figure engine rebuilt here. A person is 25 bones (Art/hero_rig.json: where each
// sits, how it rests, and three recorded motions: idle, walk, run). Every frame the recorded motions are mixed by how fast the person
// is moving, and then poses are laid on top as small turns of single bones: breathing, a task, a climb, a blow, a fall.
// Nothing here draws; FigBody.swift hangs a body on these bones.
typealias FQ = simd_quatf
typealias FV = SIMD3<Float>

func fclamp(_ v: Float, _ a: Float, _ b: Float) -> Float { return v < a ? a : (v > b ? b : v) }
func flerp(_ a: Float, _ b: Float, _ t: Float) -> Float { return a + (b - a) * t }
func fstep(_ a: Float, _ b: Float, _ x: Float) -> Float { let t = fclamp((x - a) / (b - a), 0, 1); return t * t * (3 - 2 * t) }
// keyframes joined by a smooth curve: a move passes through its poses without stopping at each one
func fkf(_ ts: [Float], _ vs: [Float], _ u: Float) -> Float { let n = ts.count; if u <= ts[0] { return vs[0] }
  for i in 1..<n where u <= ts[i] { let t = (u - ts[i - 1]) / (ts[i] - ts[i - 1]), p0 = vs[i > 1 ? i - 2 : 0], p1 = vs[i - 1], p2 = vs[i], p3 = vs[i < n - 1 ? i + 1 : i]
    let a = 2 * p1 + (p2 - p0) * t, b = (2 * p0 - 5 * p1 + 4 * p2 - p3) * t * t, c = (3 * p1 - p0 - 3 * p2 + p3) * t * t * t
    return 0.5 * (a + b + c) }
  return vs[n - 1] }
func fhold(_ u: Float) -> Float { return fstep(0, 0.22, u) * fstep(1, 0.78, u) }
func fjolt(_ u: Float) -> Float { return fstep(0, 0.09, u) * exp(-3.1 * max(0, u - 0.09)) }   // a blow snaps the body away, then it bleeds off
func fwob(_ u: Float) -> Float { return sin(u * 13) * exp(-3.4 * u) }                          // and the wobble while it settles
func fqY(_ a: Float) -> FQ { return FQ(angle: a, axis: FV(0, 1, 0)) }
func fqX(_ a: Float) -> FQ { return FQ(angle: a, axis: FV(1, 0, 0)) }
func fqZ(_ a: Float) -> FQ { return FQ(angle: a, axis: FV(0, 0, 1)) }
func fnums(_ a: Any?) -> [Float] { return ((a as? [NSNumber]) ?? []).map { $0.floatValue } }
let FQ_ID = FQ(ix: 0, iy: 0, iz: 0, r: 1)
// the turn that carries one direction onto another
func fqBetween(_ a: FV, _ b: FV) -> FQ { let d = simd_dot(a, b); if d > 0.99999 { return FQ_ID }
  if d < -0.99999 { var o = simd_cross(FV(1, 0, 0), a); if simd_length(o) < 0.01 { o = simd_cross(FV(0, 0, 1), a) }; return FQ(angle: .pi, axis: simd_normalize(o)) }
  let c = simd_cross(a, b); return simd_normalize(FQ(ix: c.x, iy: c.y, iz: c.z, r: 1 + d)) }

struct RigClip { var dur: Float = 1; var n = 2; var rot: [[FQ]] = []; var hips: [FV] = [] }

final class RigData {
  static let shared = RigData()
  var ok = false
  var names: [String] = [], parent: [Int] = [], pos: [FV] = [], rest: [FQ] = [], index: [String: Int] = [:], isLeg: [Bool] = []
  var restHips = FV(0, 0, 100), ankleH: Float = 0.132, strike: [String: Float] = [:], clips: [String: RigClip] = [:]
  init() {
    guard let url = Bundle.main.url(forResource: "hero_rig", withExtension: "json"), let d = try? Data(contentsOf: url),
      let j = (try? JSONSerialization.jsonObject(with: d)) as? [String: Any], let bl = j["bones"] as? [[String: Any]] else { return }
    let rs = (j["rest"] as? [String: Any]) ?? [:]
    for (i, b) in bl.enumerated() { let n = (b["n"] as? String) ?? ""; names.append(n); index[n] = i; parent.append((b["p"] as? NSNumber)?.intValue ?? -1)
      let t = fnums(b["t"]); pos.append(t.count == 3 ? FV(t[0], t[1], t[2]) : FV(0, 0, 0))
      var r = fnums(rs[n]); if r.count != 4 { r = fnums(b["r"]) }; rest.append(r.count == 4 ? simd_normalize(FQ(ix: r[0], iy: r[1], iz: r[2], r: r[3])) : FQ_ID)
      isLeg.append(n.contains("Leg") || n.contains("Foot") || n.contains("Toe") || n == "Hips") }
    let h = fnums(j["restHips"]); if h.count == 3 { restHips = FV(h[0], h[1], h[2]) }
    if let a = j["ankleH"] as? NSNumber { ankleH = a.floatValue }
    for (k, v) in (j["strike"] as? [String: Any]) ?? [:] { strike[k] = (v as? NSNumber)?.floatValue ?? 0 }
    for (name, cv) in (j["clips"] as? [String: Any]) ?? [:] { guard let c = cv as? [String: Any] else { continue }
      var clip = RigClip(); clip.dur = (c["dur"] as? NSNumber)?.floatValue ?? 1; clip.n = (c["n"] as? NSNumber)?.intValue ?? 2
      let rot = (c["rot"] as? [String: Any]) ?? [:]; clip.rot = Array(repeating: [], count: names.count)
      for (bn, arr) in rot { guard let i = index[bn] else { continue }; let f = fnums(arr); var out: [FQ] = []; out.reserveCapacity(f.count / 4)
        var k = 0; while k + 3 < f.count { out.append(FQ(ix: f[k], iy: f[k + 1], iz: f[k + 2], r: f[k + 3])); k += 4 }; clip.rot[i] = out }
      let hp = fnums(c["hips"]); var k = 0; while k + 2 < hp.count { clip.hips.append(FV(hp[k], hp[k + 1], hp[k + 2])); k += 3 }
      clips[name] = clip }
    ok = names.count > 20 && clips["walk"] != nil && clips["run"] != nil }
}

// What the person is doing this frame, as the game sees it.
struct FigStair { var x0: Float; var x1: Float; var y0: Float; var y1: Float; var steps: Int }
struct FigMotion { var speed: Float = 0; var facing = 1 /* 1 right, -1 left, 0 toward us, 2 away */; var climbing = false; var climbPhase: Float = 0; var crouch = false; var vx: Float = 0
  var ground: ((Float) -> Float)? = nil; var stair: FigStair? = nil; var x: Float = 0 }   // ground: how much higher the floor is that far ahead of the feet; stair and x: the flight they are on and where on it
final class FigGait { var f: [Float] = [0, 0], X: [Float] = [0, 0], Y: [Float] = [0, 0] }
struct FigMove { var dur: Float; var strike = false; var leg = false; var guardUp = false; var flip = false; var pose: (FigRig, Float) -> Void }
final class FigKO { var phase = "lie"; var t: Float = 1; var style = "back"; var sg: Float = -1 }
final class FigWork { var name = ""; var t: Float = 0; var k: Float = 0; var on = true; var still = true }
final class FigSeg { var p: Float = 0; var w: Float = 0; var set = false }

final class FigRig {
  let D = RigData.shared
  var q: [FQ], hips: FV, wq: [FQ], wp: [FV], dirty = true
  var heading: Float = .pi / 2, yaw: Float = 0, spinX: Float = 0, spinY: Float = 1, rootY: Float = 0, height: Float = 1
  var wI: Float = 1, wW: Float = 0, wR: Float = 0, tW: Float = 0, tR: Float = 0, sW: Float = 1, sR: Float = 1
  var speed: Float = 0, crouchDrop: Float = 0, footFwd: Float = 0, lifeT = Float.random(in: 0..<9), gestIn = Float.random(in: 4..<16), gest = -1, gestU: Float = 0, gestSide = false, lifeW: Float = 0, cw: Float = 0, phase: Float = 0, crouchW: Float = 0, holdW: Float = 0
  var work: FigWork? = nil, ko: FigKO? = nil, action: (name: String, def: FigMove, t: Float, dur: Float, zone: String)? = nil, side = false
  var held: (hand: String, pose: String)? = nil
  var lastQ: [FQ], snapQ: [FQ], prevQ: [FQ], blendW: Float = 0, smoothT: Float = 0
  var reach: [String: (Float, Float, Float)] = [:], limp: [String: FigSeg] = [:], limpFor: FigKO? = nil
  var detail: ((FigRig, Float) -> Void)? = nil
  // how each one carries themselves: slouch is their own (age, a tired face, habit), droop is today's (worn out, losing heart);
  // heavy walks slower and rolls side to side; pace is their own step rate; swing how freely the arms go
  var slouch: Float = 0, droop: Float = 0, heavy: Float = 0, pace: Float = 1, swing: Float = 1, hurtLimp: Float = 0   // hurtLimp: hurt, favouring one leg
  var turnLeft: Float = 0   // how far they still have to turn
  var stairW: Float = 0, ikW: Float = 0, pelv: Float = 0, lean: Float = 0, footG: [Float] = [0, 0], footA: [Float] = [0, 0], stairRun = false, gaitS = FigGait()

  init() { let d = RigData.shared; q = d.rest; hips = d.restHips; wq = d.rest; wp = Array(repeating: FV(0, 0, 0), count: d.rest.count); lastQ = d.rest; snapQ = d.rest; prevQ = d.rest }

  static let base: FQ = fqY(.pi) * FQ(ix: -0.70710678, iy: 0, iz: 0, r: 0.70710678)   // the model faces away and lies on its back in its file: turned round and stood up
  func rootQ() -> FQ { return fqY(heading + yaw) * fqX(spinX) * FigRig.base }
  func rootP() -> FV { return fqY(heading + yaw).act(FV(0, spinY, 0) + fqX(spinX).act(FV(0, -1, 0))) * height }
  // where every bone is, in the figure's own space: feet at the origin, a unit about a metre
  func solve() { if !dirty { return }; dirty = false; let rq = rootQ(), rp = rootP(), k = 0.01 * height
    for i in 0..<q.count { let p = D.parent[i], pq = p < 0 ? rq : wq[p], pp = p < 0 ? rp : wp[p]; wq[i] = pq * q[i]; wp[i] = pp + pq.act(i == 0 ? hips : D.pos[i]) * k } }
  func parentQ(_ i: Int) -> FQ { solve(); let p = D.parent[i]; return p < 0 ? rootQ() : wq[p] }
  func at(_ n: String) -> FV { solve(); if let i = D.index[n] { return wp[i] }; return FV(0, 0, 0) }

  func axis(_ k: Character) -> FV { let h = heading + yaw; return k == "R" ? FV(cos(h), 0, -sin(h)) : (k == "F" ? FV(sin(h), 0, cos(h)) : FV(0, 1, 0)) }
  func rot(_ n: String, _ ax: FV, _ ang: Float) { guard let i = D.index[n], ang != 0 else { return }; let pw = parentQ(i); q[i] = (pw.inverse * FQ(angle: ang, axis: ax) * pw) * q[i]; dirty = true }
  func R(_ n: String, _ a: Float) { rot(n, axis("R"), a) }   // pitch: + bends forward / swings back, - lifts forward
  func F(_ n: String, _ a: Float) { rot(n, axis("F"), a) }   // roll about the way they face
  func U(_ n: String, _ a: Float) { rot(n, axis("U"), a) }   // twist about upright
  func calm(_ names: [String], _ k: Float) { for n in names { if let i = D.index[n] { q[i] = simd_slerp(q[i], D.rest[i], k) } }; dirty = true }
  // Sat down: the hips lowered by a turn of a, the feet set fwd ahead of them. On a seat the thighs lie level; on the ground the knees come up close.
  func sitDown(_ a: Float, _ fwd: Float) { crouch(a); footFwd += fwd }
  func crouch(_ a: Float) { let d = 0.86 * (1 - cos(a)); rootY -= d; crouchDrop += d }
  func guardArm(_ B: String, _ g: Float) { R(B + "Arm", -g * 0.5); R(B + "ForeArm", -g * 1.85) }
  func reachTo(_ S: String, _ fwd: Float, _ y: Float, _ w: Float) { if w > 0.01 { reach[S] = (fwd * sin(heading + yaw), y, min(1, w)) } }
  func blend() { snapQ = lastQ; blendW = 1 }

  // Two-bone reach in the picture's own plane: put the end bone at (tx, ty), bending the middle joint the way flex says (1 a knee, -1 an elbow).
  func ik2(_ upN: String, _ loN: String, _ endN: String, _ tx: Float, _ ty: Float, _ flex: Float, _ keep: Bool) {
    guard let u = D.index[upN], let l = D.index[loN], let e = D.index[endN] else { return }
    solve(); let a = wp[u], b = wp[l]; var c = wp[e]
    if abs(tx - c.x) + abs(ty - c.y) < 0.002 { return }
    let keepQ = wq[e], l1 = simd_distance(a, b), l2 = simd_distance(b, c), t = FV(tx, ty, c.z)
    if l1 < 0.001 || l2 < 0.001 { return }
    let d = fclamp(simd_distance(a, t), 0.08, (l1 + l2) * 0.999)
    let cur = acos(fclamp(simd_dot(simd_normalize(a - b), simd_normalize(c - b)), -1, 1)), want = acos(fclamp((l1 * l1 + l2 * l2 - d * d) / (2 * l1 * l2), -1, 1))
    rot(loN, axis("R"), flex * (cur - want))
    solve(); c = wp[e]
    let sw = fqBetween(simd_normalize(c - a), simd_normalize(t - a)), pw = parentQ(u); q[u] = (pw.inverse * sw * pw) * q[u]; dirty = true
    if keep { let pq = parentQ(e); q[e] = pq.inverse * keepQ; dirty = true } }
  func legIK(_ S: String, _ tx: Float, _ ty: Float) { ik2(S + "UpLeg", S + "Leg", S + "Foot", tx, ty, 1, true) }

  func sample(_ c: RigClip, _ t: Float, _ i: Int) -> FQ? { let a = c.rot[i]; if a.count < 2 { return nil }
    var u = t.truncatingRemainder(dividingBy: c.dur); if u < 0 { u += c.dur }; let f = u / c.dur * Float(a.count - 1), k = min(a.count - 2, Int(f)); return simd_slerp(a[k], a[k + 1], f - Float(k)) }
  func sampleHips(_ c: RigClip, _ t: Float) -> FV { let a = c.hips; if a.count < 2 { return D.restHips }
    var u = t.truncatingRemainder(dividingBy: c.dur); if u < 0 { u += c.dur }; let f = u / c.dur * Float(a.count - 1), k = min(a.count - 2, Int(f)); return a[k] + (a[k + 1] - a[k]) * (f - Float(k)) }
  // the three recorded motions, mixed by their weights
  func mix() { guard let walk = D.clips["walk"], let run = D.clips["run"] else { return }
    for i in 0..<q.count { var acc = D.rest[i], cwt = wI
      if wW > 0.0005, let v = sample(walk, tW, i) { acc = cwt <= 0 ? v : simd_slerp(acc, v, wW / (cwt + wW)); cwt += wW }
      if wR > 0.0005, let v = sample(run, tR, i) { acc = cwt <= 0 ? v : simd_slerp(acc, v, wR / (cwt + wR)); cwt += wR }
      q[i] = acc }
    let tot = max(0.0001, wI + wW + wR); var h = D.restHips * wI
    if wW > 0.0005 { h += sampleHips(walk, tW) * wW } else { h += D.restHips * wW }
    if wR > 0.0005 { h += sampleHips(run, tR) * wR } else { h += D.restHips * wR }
    hips = h / tot; dirty = true }

  func setWork(_ name: String, _ still: Bool) { if name.isEmpty { work?.on = false; return }
    if let w = work, w.name == name { w.on = true; w.still = still; return }
    blend(); let w = FigWork(); w.name = name; w.still = still; work = w }
  func play(_ name: String, speed: Float = 1) { guard let d = FIG_MOVES[name], ko == nil else { return }
    blend(); action = (name, d, 0, d.dur / fclamp(speed, 0.4, 2.5), "head"); if d.flip { side = !side } }
  func hit(_ zone: String = "body", heavy: Bool = false) { if ko != nil { return }; let name = heavy ? "stagger" : (zone == "body" ? "flinchBody" : "flinch")
    guard let d = FIG_MOVES[name] else { return }; blend(); action = (name, d, 0, d.dur, zone) }
  func knock(_ style: String, lying: Bool) { if ko != nil { return }; let k = FigKO(); k.style = style; k.sg = style == "front" ? 1 : -1; k.phase = lying ? "lie" : "fly"; k.t = lying ? 1 : 0; action = nil; blend(); ko = k }
  func revive() { if ko != nil { ko = nil; blend() } }

  func ease(_ v: inout Float, _ on: Bool, _ rate: Float, _ dt: Float) -> Float { v += ((on ? 1 : 0) - v) * min(1, dt * rate); return v }

  func pose(_ dt: Float, _ m: FigMotion) {
    speed = m.speed; if m.climbing { phase = m.climbPhase }
    let target: Float = m.facing == 1 ? .pi / 2 : (m.facing == -1 ? -.pi / 2 : (m.facing == 0 ? 0 : .pi))
    var d = target - heading; d = atan2(sin(d), cos(d)); if abs(d) > 3.0 { d = (heading > 0 ? -1 : 1) * abs(d) }
    heading += d * min(1, dt * 7.5); heading = atan2(sin(heading), cos(heading)); yaw = 0; turnLeft = d * (1 - min(1, dt * 7.5))
    let s = speed, special = m.climbing || action != nil || ko != nil || (work != nil && work!.on && work!.still), dir: Float = m.facing == -1 ? -1 : (m.facing == 1 ? 1 : 0)
    var wi: Float = 0, ww: Float = 0, wr: Float = 0
    if special || m.crouch { wi = 1 } else { wi = fclamp(1 - s / 1.1, 0, 1); wr = fstep(1.7 * 1.4, 5.2 * 0.88, s) * (1 - wi); ww = 1 - wi - wr
      let bk: Float = dir != 0 && m.vx * dir < -0.2 ? -1 : 1; sW = bk * fclamp(s / 1.7, 0.7, 2.2); sR = bk * fclamp(s / 5.2, 0.75, 1.9) }
    let k = min(1, dt * (action != nil ? 18 : 10)); wI += (wi - wI) * k; wW += (ww - wW) * k; wR += (wr - wR) * k
    tW += dt * sW * pace; tR += dt * sR * pace
    // stairs: one tread per step walking, two running; the recorded stride is locked to the same rhythm
    let stairOn = m.stair != nil && m.ground != nil && !m.crouch && !special && dir != 0 && s > 0.6
    stairW += ((stairOn ? 1 : 0) - stairW) * min(1, dt * 10); var gait: FigGait? = nil
    if stairOn && stairW > 0.02, let st = m.stair, let gr = m.ground { let g = gaitFor(st, m.x, dir, s, gr); gait = g
      if let c = D.clips["walk"] { let u = (D.strike["walk"] ?? 0) + g.f[0]; tW = (u - floor(u)) * c.dur }; if let c = D.clips["run"] { let u = (D.strike["run"] ?? 0) + g.f[0]; tR = (u - floor(u)) * c.dur } }
    mix()
    rootY = 0; spinX = 0; crouchDrop = 0; footFwd = 0; reach.removeAll()
    carriage(m)
    if abs(turnLeft) > 0.04 && ko == nil { let t = fclamp(turnLeft, -1.3, 1.3); U("Neck", t * 0.42); U("Spine2", t * 0.16); U("Spine1", t * 0.12) }   // turning round: the head goes first and the shoulders follow

    // something in the hand
    let hk = ease(&holdW, held != nil && !m.climbing && ko == nil && !m.crouch, 10, dt)
    if let hd = held, hk > 0.01 { let S = hd.hand
      if hd.pose == "both" { calm(["LeftArm", "LeftForeArm", "RightArm", "RightForeArm"], hk * 0.9); for Z in ["Left", "Right"] { R(Z + "Arm", -hk * 0.55); R(Z + "ForeArm", -hk * 1.25) } }
      else if hd.pose == "high" { calm([S + "Arm", S + "ForeArm"], hk * 0.85); R(S + "Arm", -hk * 0.3); R(S + "ForeArm", -hk * 0.9) }
      else { calm([S + "Arm", S + "ForeArm"], hk * 0.6); R(S + "ForeArm", -hk * 0.55) } }
    cw += ((m.climbing ? 1 : 0) - cw) * min(1, dt * 9); if cw > 0.01 { climbPose(cw) }
    let cr = ease(&crouchW, m.crouch && action == nil && ko == nil, 10, dt)
    if cr > 0.01 { crouch(cr * 0.95); R("Spine", cr * 0.3); R("Neck", -cr * 0.2) }
    // standing still: breathing and small shifts of weight, so the stance never looks frozen
    let lf = ease(&lifeW, !special && !m.crouch && s < 0.3, 4, dt)
    if lf > 0.02 { lifeT += dt; let t = lifeT, br = sin(t * 1.7), sw = sin(t * 0.55); R("Spine2", -br * 0.022 * lf); R("Spine1", -br * 0.01 * lf); F("LeftArm", -br * 0.02 * lf); F("RightArm", br * 0.02 * lf)
      R("LeftForeArm", -(0.05 + 0.04 * sw) * lf); R("RightForeArm", -(0.05 - 0.04 * sw) * lf); F("Spine", sw * 0.02 * lf); U("Spine1", sin(t * 0.31) * 0.04 * lf); U("Neck", sin(t * 0.37) * 0.12 * lf); R("Neck", sin(t * 0.23) * 0.035 * lf); rootY -= (br + 1) * 0.004 * lf
      // now and then, something a person standing about does: a look over the shoulder, a stretch of the back, a hand to the back of the neck, a shift onto the other foot
      if gest < 0 { gestIn -= dt; if gestIn <= 0 { gest = Int.random(in: 0..<4); gestU = 0; gestSide = Bool.random() } }
      else { let dur: Float = [2.6, 3.0, 2.4, 3.4][gest]; gestU += dt / dur; let u = min(1, gestU), e = fkf([0, 0.25, 0.7, 1], [0, 1, 1, 0], u) * lf, sg: Float = gestSide ? 1 : -1, A = gestSide ? "Left" : "Right"
        switch gest {
        case 0: U("Neck", sg * 0.6 * e); U("Spine2", sg * 0.18 * e); U("Spine1", sg * 0.08 * e)
        case 1: R("Spine2", 0.14 * e); R("Spine1", 0.08 * e); R("Neck", 0.12 * e); for Z in ["Left", "Right"] { R(Z + "Arm", 0.25 * e); F(Z + "Arm", (Z == "Left" ? -1 : 1) * 0.18 * e) }
        case 2: R(A + "Arm", -0.5 * e); F(A + "Arm", sg * -0.35 * e); R(A + "ForeArm", -2.0 * e); R("Neck", -0.14 * e); U("Neck", sg * (0.12 + sin(t * 6) * 0.05) * e)
        default: F("Spine", sg * 0.05 * e); F("Hips", sg * -0.04 * e); R(A + "UpLeg", -0.1 * e); R(A + "Leg", 0.16 * e)
        }
        if gestU >= 1 { gest = -1; gestIn = Float.random(in: 7..<20) } } }
    else if gest >= 0 { gest = -1; gestIn = Float.random(in: 5..<12) }   // moving or working: whatever they were at is dropped
    if var act = action { act.t += dt / act.dur; action = act; let u = min(1, act.t); act.def.pose(self, u); let df = act.def
      if df.strike || df.guardUp {   // every blow is thrown from the legs: sink, set the feet apart, lean in
        let e = df.strike ? fkf([0, 0.22, 0.5, 0.8, 1], [0, 0.55, 1, 0.4, 0], u) : fstep(0, 0.25, u) * fstep(1, 0.75, u); crouch(e * (df.leg ? 0.3 : 0.5))
        if !df.leg { let A = side ? "Left" : "Right", Bk = side ? "Right" : "Left"; R(A + "UpLeg", -e * 0.26); R(A + "Leg", e * 0.16); R(Bk + "UpLeg", e * 0.24); R(Bk + "Leg", e * 0.2); R("Spine", e * 0.09); R("Neck", -e * 0.07) } }
      if act.t >= 1 { action = nil; blend() } }
    if let Wk = work { Wk.t += dt; Wk.k += ((Wk.on && action == nil && ko == nil ? 1 : 0) - Wk.k) * min(1, dt * 9)
      if Wk.k > 0.01 { FIG_WORK[Wk.name]?(self, Wk.t, Wk.k); detail?(self, 1) } else if !Wk.on { work = nil } }
    else { detail?(self, 1) }
    if let k = ko { koPose(k) }
    spinY = 1 + rootY; dirty = true
    if crouchDrop > 0.005 { for S in ["Left", "Right"] { let c = at(S + "Foot"); legIK(S, c.x + footFwd * sin(heading + yaw), c.y + crouchDrop) } }   // footFwd: the feet set down ahead of the hips, for sitting
    let ikOn = m.ground != nil && !m.climbing && ko == nil && !(m.crouch && s > 0.25)
    ikW += ((ikOn ? 1 : 0) - ikW) * min(1, dt * 12)
    if ikW > 0.01 { feet(dt, ikOn ? m.ground : nil, dir, gait) } else { pelv = 0; lean = 0 }
    for S in ["Left", "Right"] { guard let r = reach[S] else { continue }   // hands asked to be somewhere
      for _ in 0..<2 { let c = at(S + "Hand"); ik2(S + "Arm", S + "ForeArm", S + "Hand", flerp(c.x, r.0, r.2), flerp(c.y, r.1, r.2), -1, false) } }
    if let k = ko { limpStep(dt, k) } else { limpFor = nil }
    // flow: fade out of the previous pose, then remember this one
    let bw = blendW
    if bw > 0.01 { let e = bw * bw * (3 - 2 * bw); for i in 0..<q.count { q[i] = simd_slerp(snapQ[i], q[i], 1 - e) }; blendW = max(0, bw - dt / 0.18); dirty = true }
    if action != nil { smoothT = 0.3 } else if smoothT > 0 { smoothT -= dt }
    if smoothT > 0 && bw <= 0.01 { let kk = 1 - exp(-dt * 26), mo = 0.5 * min(1, smoothT / 0.1)   // limbs carry some of their swing through a move
      for i in 0..<q.count where !D.isLeg[i] { let want = q[i], turned = lastQ[i] * prevQ[i].inverse, carried = simd_slerp(FQ_ID, turned, mo) * lastQ[i]; q[i] = simd_slerp(carried, want, kk) }
      dirty = true }
    prevQ = lastQ; lastQ = q }

  // Posture over the recorded walk: a rounded back and the head carried forward for those who slouch, lower still when
  // worn out; arms that swing less when tired; a heavy body rolling from foot to foot; no two people walk the same.
  func carriage(_ m: FigMotion) { if ko != nil || m.climbing { return }
    let sl = fclamp(slouch + droop, 0, 1.4), mv = wW + wR
    let drop = 0.1 + sl * 0.12; F("LeftShoulder", -drop); F("RightShoulder", drop); U("LeftShoulder", -sl * 0.16); U("RightShoulder", sl * 0.16)   // shoulders let down, rounded forward in a slouch
    F("LeftArm", (drop - 0.1) * 0.85); F("RightArm", -(drop - 0.1) * 0.85)   // and the hands still hang clear of the hips
    if sl > 0.01 { R("Spine", sl * 0.05); R("Spine1", sl * 0.09); R("Spine2", sl * 0.13); R("Neck", sl * 0.13); R("Head", -sl * 0.05 + droop * 0.16)
      R("LeftArm", -sl * 0.07); R("RightArm", -sl * 0.07); R("LeftForeArm", -sl * 0.08); R("RightForeArm", -sl * 0.08) }
    let loose = fclamp(1 - swing + droop * 0.35, 0, 0.8) * mv; if loose > 0.01 { calm(["LeftArm", "RightArm", "LeftForeArm", "RightForeArm"], loose) }
    if mv > 0.05, let c = D.clips["walk"] { let ph = tW / max(0.01, c.dur) * 6.2832
      U("Spine2", sin(ph) * 0.05 * mv); U("Neck", -sin(ph) * 0.035 * mv)   // the shoulders turn against the hips and the head stays on the way ahead
      if heavy > 0.01 { F("Spine", sin(ph) * heavy * 0.07 * wW); F("Neck", -sin(ph) * heavy * 0.04 * wW) }
      if hurtLimp > 0.01 { let dip = max(0, sin(ph)) * hurtLimp * wW; rootY -= dip * 0.04; F("Spine", dip * 0.12); R("Spine1", dip * 0.08) } } }   // a dip and a lean onto the good side every other step
  // Feet on the ground as it really is under each of them: on a slope or a tread the hips ride lower, the feet tip to the slope.
  func feet(_ dt: Float, _ ground: ((Float) -> Float)?, _ dir: Float, _ gait: FigGait?) { let w = ikW, S = ["Left", "Right"], sw: Float = gait != nil ? stairW : 0; var G: [Float] = [0, 0], A: [Float] = [0, 0]
    if let gr = ground { for i in 0..<2 { let fx = at(S[i] + "Foot").x; var g = gr(fx); let g2 = gr(fx + dir * 0.16 * fclamp(speed / 1.5, 0, 1)); if g2 - g > 0.2 { g = g2 }   // toe about to meet a riser: lift early
        if g < -0.5 { g = 0 }; let sl = (gr(fx + 0.12) - gr(fx - 0.12)) / 0.24; A[i] = abs(sl) > 1.2 ? 0 : atan(sl); G[i] = fclamp(g, -0.5, 0.5) } }
    let k2 = min(1, dt * 22); for i in 0..<2 { footG[i] += (G[i] - footG[i]) * k2; footA[i] += (A[i] - footA[i]) * min(1, dt * 14) }
    pelv += (flerp(fclamp(min(footG[0], footG[1]), -0.45, 0.2), -0.1, sw) - pelv) * min(1, dt * 14)
    var sb: Float = 0; if let gr = ground { sb = fclamp((gr(0.3) - gr(-0.3)) / 0.6, -1, 1) }
    lean += (sb * dir * fclamp(speed / 2, 0, 1) - lean) * min(1, dt * 8)
    if abs(lean) > 0.01 { R("Spine", w * lean * 0.32); R("Neck", -w * lean * 0.12) }
    spinY += w * pelv; dirty = true
    for i in 0..<2 { let c = at(S[i] + "Foot"); var tx = c.x, ty = c.y + w * (footG[i] - pelv)
      if let g = gait { tx = flerp(tx, g.X[i], sw * w); ty = flerp(ty, g.Y[i], sw * w) }
      legIK(S[i], tx, ty); let ang = w * footA[i] * (1 - sw); if abs(ang) > 0.005 { rot(S[i] + "Foot", FV(0, 0, 1), ang) } } }
  // Where each foot should be on a flight of stairs. Each is planted on the middle of a tread while the body passes over it, then swings to its next one.
  func gaitFor(_ st: FigStair, _ x: Float, _ dir: Float, _ s: Float, _ ground: (Float) -> Float) -> FigGait {
    let tw = (st.x1 - st.x0) / Float(max(1, st.steps)), r = abs(st.y1 - st.y0) / Float(max(1, st.steps)), nW = max(1, (0.55 / tw).rounded())
    if s > 5.25 { stairRun = true } else if s < 4.75 { stairRun = false }
    let L: Float = tw * nW * (stairRun ? 2 : 1), duty: Float = stairRun ? 0.4 : 0.62, base = st.x0 + tw / 2, g = gaitS
    for i in 0..<2 { let sp: Float = dir * (x - base) / (2 * L) - Float(i) / 2 + duty / 2, k = floor(sp), f = sp - k, X0: Float = base + dir * (2 * k + Float(i)) * L; g.f[i] = f
      if f < duty { g.X[i] = X0 - x; g.Y[i] = ground(X0 - x) + D.ankleH }
      else { let q = (f - duty) / (1 - duty), X1 = X0 + dir * 2 * L, e = fstep(0, 1, q), h0 = ground(X0 - x), h1 = ground(X1 - x)
        g.X[i] = flerp(X0, X1, e) - x; g.Y[i] = flerp(h0, h1, e) + D.ankleH + (0.1 + 0.7 * r) * sin(.pi * q) } }
    return g }

  func climbPose(_ c: Float) { let s = sin(phase), l = max(0, -s), r = max(0, s)
    R("LeftArm", c * (-2.25 - 0.55 * s)); R("RightArm", c * (-2.25 + 0.55 * s)); R("LeftForeArm", c * (-0.55 + 0.35 * s)); R("RightForeArm", c * (-0.55 - 0.35 * s))
    R("LeftUpLeg", c * (-0.25 - 1.0 * l)); R("RightUpLeg", c * (-0.25 - 1.0 * r)); R("LeftLeg", c * (0.45 + 1.25 * l)); R("RightLeg", c * (0.45 + 1.25 * r)) }

  // Knocked down: thrown, lying, and (not used yet) getting up.
  func koPose(_ ko: FigKO) { let sg = ko.sg, crumple = ko.style == "crumple"; var rotA: Float = 0, low: Float = 0, cr: Float = 0, fl: Float = 0
    if ko.phase == "fly" { let e = crumple ? fstep(0.22, 0.6, ko.t) : fstep(0, 0.45, ko.t); rotA = 1.25 * e; low = (crumple ? -0.72 : -0.2) * e; fl = e; if crumple { cr = fstep(0, 0.25, ko.t) * (1 - fstep(0.3, 0.62, ko.t)) * 0.95 } }
    else { let e = fstep(0, 0.12, ko.t); rotA = flerp(1.25, 1.5708, e); low = flerp(crumple ? -0.72 : -0.2, -0.9, e); fl = flerp(1, 0.6, e) }
    spinX = sg * rotA; rootY += low; if cr > 0.01 { crouch(cr) }
    if sg > 0 { R("LeftArm", -fl * 2.5); R("RightArm", -fl * 2.1); R("LeftForeArm", -fl * 0.6); R("RightForeArm", -fl * 0.9); R("RightLeg", fl * 0.45); R("Neck", -fl * 0.5) }   // face down, arms thrown out ahead
    else { R("LeftArm", -fl * 1.9); R("RightArm", -fl * 2.3); R("LeftUpLeg", -fl * 0.35); R("LeftLeg", fl * 0.5); R("Neck", -fl * 0.3) } }

  // Limp limbs: while knocked down every arm and leg swings as a weight, keeps its own momentum as the body turns, bends only the way
  // a joint can, and comes to rest on the ground.
  func limpStep(_ dt: Float, _ ko: FigKO) { let h = heading + yaw, sh = sin(h), ch = cos(h), ax = FV(ch, 0, -sh), fresh = limpFor !== ko; limpFor = ko
    let crumple = ko.style == "crumple", lying = ko.phase == "lie"
    let kA: Float = ko.phase == "fly" ? fstep(0.02, crumple ? 0.3 : 0.16, ko.t) : 1, kL: Float = ko.phase == "fly" ? (crumple ? fstep(0.3, 0.62, ko.t) : fstep(0.05, 0.3, ko.t)) : 1
    func norm(_ a: Float) -> Float { return atan2(sin(a), cos(a)) }
    func body() -> Float { let p0 = at("Spine2"), p1 = at("Hips"); return atan2((p1.x - p0.x) * sh + (p1.z - p0.z) * ch, -(p1.y - p0.y)) }   // which way the trunk points, shoulders to hips
    func seg(_ name: String, _ child: String, _ key: String, _ k: Float, _ G: Float, _ ref: Float, _ refW: Float, _ sign: Float, _ lo: Float, _ hi: Float) -> FigSeg {
      let s = limp[key] ?? FigSeg(); limp[key] = s
      let p0 = at(name), p1 = at(child), df = (p1.x - p0.x) * sh + (p1.z - p0.z) * ch, dy = p1.y - p0.y, len = max(0.01, hypot(df, dy)), pa = atan2(df, -dy)
      if fresh || !s.set { s.p = pa; s.w = Float.random(in: -1.5...1.5); s.set = true }
      s.w += (-G * sin(s.p) - (lying ? 6 : 2.6) * s.w) * dt; s.p = norm(s.p + s.w * dt)
      let c0 = (p0.y - 0.055) / len; if c0 < 1 { let amin = acos(fclamp(c0, -1, 1)); if abs(s.p) < amin { s.p = (s.p >= 0 ? 1 : -1) * amin; s.w = 0 } }   // resting on the ground
      let rel = norm(sign * (s.p - ref)); if rel < lo || rel > hi { s.p = norm(ref + sign * fclamp(rel, lo, hi)); s.w = refW }   // a joint only goes as far as a joint can: this wins over the ground
      rot(name, ax, -norm(s.p - pa) * k); return s }
    for S in ["Left", "Right"] {
      if kA > 0.01 { let a = seg(S + "Arm", S + "ForeArm", S + "a", kA, 46, body(), 0, 1, -1.0, 3.0); _ = seg(S + "ForeArm", S + "Hand", S + "f", kA, 46, a.p, a.w, 1, 0, 2.5) }
      if kL > 0.01 { let t = seg(S + "UpLeg", S + "Leg", S + "t", kL, 34, body(), 0, 1, -0.3, lying ? 0.55 : 1.9); _ = seg(S + "Leg", S + "Foot", S + "c", kL, 34, t.p, t.w, -1, 0, lying ? 0.4 : 2.4) } } }   // once down for good the legs lie out near straight, not folded under
}

// ---------- tasks: a looping pose laid over the stance: fn(figure, seconds, weight)
let FIG_WORK: [String: (FigRig, Float, Float) -> Void] = {
  func strike(_ t: Float) -> Float { let q = (sin(t * 7) + 1) / 2; return q * q }
  var W: [String: (FigRig, Float, Float) -> Void] = [:]
  W["search"] = { h, t, k in let s = sin(t * 6) * k; h.R("Spine1", k * 0.22); h.R("LeftArm", -k * 1.15 - s * 0.25); h.R("RightArm", -k * 1.15 + s * 0.25); h.R("LeftForeArm", -k * 0.75 + s * 0.4); h.R("RightForeArm", -k * 0.75 - s * 0.4); h.R("Neck", k * 0.12) }
  W["searchLow"] = { h, t, k in let s = sin(t * 6) * k; h.crouch(k * 1.05); h.R("Spine", k * 0.4); h.R("Spine1", k * 0.35); h.R("Neck", -k * 0.2); h.R("LeftArm", -k * 0.95 - s * 0.28); h.R("RightArm", -k * 0.95 + s * 0.28); h.R("LeftForeArm", -k * 0.5 + s * 0.3); h.R("RightForeArm", -k * 0.5 - s * 0.3) }
  W["searchHigh"] = { h, t, k in let s = sin(t * 6) * k; h.rootY += k * 0.05; h.R("Spine1", -k * 0.1); h.R("Neck", -k * 0.4); h.R("LeftArm", -k * 2.6 - s * 0.2); h.R("RightArm", -k * 2.6 + s * 0.2); h.R("LeftForeArm", -k * 0.3 + s * 0.3); h.R("RightForeArm", -k * 0.3 - s * 0.3) }
  // going through the things in the house, each its own way
  W["openDoor"] = { h, t, k in let s = sin(t * 5) * k; h.R("Spine", k * 0.2); h.R("Spine1", k * 0.1); h.R("Neck", k * 0.12); h.calm(["LeftArm", "LeftForeArm", "RightArm", "RightForeArm"], k * 0.8)   // one hand holds the door wide, the other is in among what is there
    h.R("LeftArm", -k * 1.35); h.F("LeftArm", k * 0.3); h.R("LeftForeArm", -k * 0.2); h.R("RightArm", -k * (1.0 + 0.15 * s)); h.R("RightForeArm", -k * (0.6 - 0.35 * s)) }
  W["openLow"] = { h, t, k in let s = sin(t * 5) * k; h.crouch(k * 0.75); h.R("Spine", k * 0.35); h.R("Neck", -k * 0.1); h.calm(["LeftArm", "LeftForeArm", "RightArm", "RightForeArm"], k * 0.8)   // down on the haunches at a low door
    h.R("LeftArm", -k * 0.95); h.R("LeftForeArm", -k * 0.2); h.R("RightArm", -k * (0.8 + 0.2 * s)); h.R("RightForeArm", -k * (0.45 - 0.3 * s)) }
  W["rail"] = { h, t, k in let s = sin(t * 3) * k; h.R("Neck", -k * 0.15); h.calm(["LeftArm", "LeftForeArm", "RightArm", "RightForeArm"], k * 0.8)   // both hands up at the rail, pushing the hangers along
    h.R("LeftArm", -k * 1.75); h.R("RightArm", -k * 1.6); h.U("LeftArm", s * 0.3); h.U("RightArm", s * 0.3); h.R("LeftForeArm", -k * 0.35); h.R("RightForeArm", -k * 0.45) }
  W["lid"] = { h, t, k in let s = sin(t * 6) * k; h.crouch(k * 0.45); h.R("Spine", k * 0.6); h.R("Spine1", k * 0.25); h.R("Neck", -k * 0.3)   // bent over an open lid, both hands down inside
    h.R("LeftArm", -k * 0.9 - s * 0.3); h.R("RightArm", -k * 0.9 + s * 0.3); h.R("LeftForeArm", -k * 0.3 + s * 0.3); h.R("RightForeArm", -k * 0.3 - s * 0.3) }
  W["cushion"] = { h, t, k in let s = sin(t * 4) * k; h.crouch(k * 0.3); h.R("Spine", k * 0.55); h.R("Neck", -k * 0.25); h.calm(["LeftArm", "LeftForeArm", "RightArm", "RightForeArm"], k * 0.8)   // one hand lifts the cushion, the other feels under it
    h.R("LeftArm", -k * 1.2); h.R("LeftForeArm", -k * 0.9); h.R("RightArm", -k * (0.7 + 0.15 * s)); h.R("RightForeArm", -k * (0.2 + 0.2 * s)) }
  W["shelfLow"] = { h, t, k in let s = sin(t * 6) * k; h.crouch(k * 0.7); h.R("Spine", k * 0.3); h.R("Neck", -k * 0.1); h.R("LeftArm", -k * 1.0 - s * 0.25); h.R("RightArm", -k * 1.0 + s * 0.25); h.R("LeftForeArm", -k * 0.5 + s * 0.3); h.R("RightForeArm", -k * 0.5 - s * 0.3) }   // the bottom shelf, on the haunches
  W["hammer"] = { h, t, k in let e = strike(t); h.R("Spine", k * 0.16); h.R("Neck", k * 0.12); h.calm(["RightArm", "RightForeArm"], k * 0.8); h.R("RightArm", -k * 0.55); h.R("RightForeArm", -k * (2.2 - 1.35 * e)); h.R("LeftArm", -k * 0.6); h.R("LeftForeArm", -k * 0.9) }
  W["nail"] = { h, t, k in let e = strike(t); h.R("Spine", k * 0.1); h.calm(["RightArm", "RightForeArm"], k * 0.8); h.R("RightArm", -k * 1.15); h.R("RightForeArm", -k * (1.9 - 1.3 * e)); h.R("LeftArm", -k * 1.35); h.R("LeftForeArm", -k * 0.35) }
  W["cook"] = { h, t, k in h.R("Spine", k * 0.2); h.R("Neck", k * 0.18); h.calm(["RightArm", "RightForeArm"], k * 0.7); h.R("RightArm", -k * (0.7 + 0.08 * sin(t * 3.2))); h.R("RightForeArm", -k * (1.0 + 0.12 * cos(t * 3.2))); h.U("RightArm", k * 0.18 * sin(t * 3.2)); h.R("LeftArm", -k * 0.3); h.R("LeftForeArm", -k * 0.7) }
  W["eat"] = { h, t, k in let b = (sin(t * 2.4) + 1) / 2; h.calm(["RightArm", "RightForeArm"], k * 0.8); h.R("RightArm", -k * (0.45 + 0.3 * b)); h.R("RightForeArm", -k * (1.2 + 1.2 * b)); h.R("Neck", k * 0.15 * b); h.R("LeftArm", -k * 0.35); h.R("LeftForeArm", -k * 1.1) }
  W["pry"] = { h, t, k in let p = (sin(t * 4.2) + 1) / 2; h.crouch(k * (0.3 + 0.2 * p)); h.R("Spine", k * (0.3 + 0.22 * p)); h.R("Neck", -k * 0.15); for Z in ["Left", "Right"] { h.calm([Z + "Arm", Z + "ForeArm"], k * 0.8); h.R(Z + "Arm", -k * (1.2 - 0.3 * p)); h.R(Z + "ForeArm", -k * (0.5 + 0.35 * p)) } }
  W["dig"] = { h, t, k in let p = (sin(t * 3.6) + 1) / 2; h.crouch(k * (0.35 + 0.3 * p)); h.R("Spine", k * (0.3 + 0.3 * p)); h.R("Neck", -k * 0.15); for Z in ["Left", "Right"] { h.calm([Z + "Arm", Z + "ForeArm"], k * 0.8); h.R(Z + "Arm", -k * (0.75 + 0.35 * p)); h.R(Z + "ForeArm", -k * (0.75 - 0.3 * p)) } }
  W["digHand"] = { h, t, k in let p = (sin(t * 4.4) + 1) / 2, s = sin(t * 4.4) * k; h.crouch(k * (0.75 + 0.2 * p)); h.R("Spine", k * (0.42 + 0.14 * p)); h.R("Spine1", k * 0.25); h.R("Neck", -k * 0.25)   // down at the heap, pulling it apart with both hands
    h.R("LeftArm", -k * 1.0 - s * 0.3); h.R("RightArm", -k * 1.0 + s * 0.3); h.R("LeftForeArm", -k * 0.5 + s * 0.35); h.R("RightForeArm", -k * 0.5 - s * 0.35) }
  W["sit"] = { h, t, k in h.sitDown(k * 1.05, k * 0.4); h.R("Spine", -k * 0.1); h.R("Neck", k * 0.08); h.R("LeftArm", -k * 0.35); h.R("RightArm", -k * 0.35); h.R("LeftForeArm", -k * 0.6); h.R("RightForeArm", -k * 0.6) }   // on a seat: thighs level, feet on the floor, hands on the knees
  W["warm"] = { h, t, k in let r = sin(t * 5) * 0.05; h.crouch(k * 0.5); h.R("Spine", k * 0.22); for Z in ["Left", "Right"] { h.calm([Z + "Arm", Z + "ForeArm"], k * 0.8); h.R(Z + "Arm", -k * 1.1); h.R(Z + "ForeArm", -k * (0.45 + (Z == "Left" ? r : -r))) } }
  W["sneak"] = { h, t, k in h.crouch(k * 0.55); h.R("Spine", k * 0.3); h.R("Neck", -k * 0.28); h.R("LeftForeArm", -k * 0.7); h.R("RightForeArm", -k * 0.7) }
  W["guard"] = { h, t, k in h.R("Spine", k * 0.08); h.calm(["RightArm", "RightForeArm"], k * 0.8); h.R("RightArm", -k * 0.5); h.R("RightForeArm", -k * 1.7); h.R("LeftArm", -k * 0.55); h.R("LeftForeArm", -k * 1.5) }
  W["aimR"] = { h, t, k in h.R("Spine", k * 0.05); h.calm(["RightArm", "RightForeArm", "LeftArm", "LeftForeArm"], k * 0.9); h.R("RightArm", -k * 1.3); h.R("RightForeArm", -k * 0.28); h.R("LeftArm", -k * 1.5); h.R("LeftForeArm", -k * 0.12); h.R("Neck", k * 0.1) }
  W["aimP"] = { h, t, k in h.calm(["RightArm", "RightForeArm", "LeftArm", "LeftForeArm"], k * 0.9); h.R("RightArm", -k * 1.5); h.R("RightForeArm", -k * 0.08); h.R("LeftArm", -k * 1.4); h.R("LeftForeArm", -k * 0.35) }
  W["kneel"] = { h, t, k in let r = sin(t * 1.3) * 0.04; h.crouch(k * 1.15); h.R("Spine", k * (0.34 + r)); h.R("Neck", k * 0.3); for Z in ["Left", "Right"] { h.calm([Z + "Arm", Z + "ForeArm"], k * 0.8); h.R(Z + "Arm", -k * 0.6); h.F(Z + "Arm", (Z == "Left" ? 1 : -1) * k * 0.25); h.R(Z + "ForeArm", -k * 1.6) } }
  W["cold"] = { h, t, k in let r = sin(t * 9) * 0.1;   // a little hunched, hands together in front of the chest, rubbing them quickly
    h.R("Spine", k * 0.1); h.R("Neck", k * 0.08); for Z in ["Left", "Right"] { let s: Float = Z == "Left" ? 1 : -1; h.calm([Z + "Arm", Z + "ForeArm"], k * 0.7); h.R(Z + "Arm", -k * (0.5 + s * r * 0.4)); h.R(Z + "ForeArm", -k * (1.55 - s * r)) } }
  // Fear, held in the body and never shaken: sat on the ground with the knees drawn up close and the face in the hands and the shoulders heaving; sat hunched round the knees; stood with the arms wrapped round, rocking
  W["cry"] = { h, t, k in let b = sin(t * 2.3) * 0.5 + sin(t * 5.1) * 0.2; h.sitDown(k * 1.45, k * 0.3); h.R("Spine", k * (0.46 + b * 0.07)); h.R("Spine1", k * (0.3 + b * 0.08)); h.R("Neck", k * 0.42)
    for Z in ["Left", "Right"] { h.calm([Z + "Arm", Z + "ForeArm"], k * 0.8); h.R(Z + "Arm", -k * (0.95 + b * 0.04)); h.F(Z + "Arm", (Z == "Left" ? 1 : -1) * k * 0.22); h.R(Z + "ForeArm", -k * 2.15) } }
  W["huddle"] = { h, t, k in let r = sin(t * 1.1) * 0.05; h.sitDown(k * 1.45, k * 0.3); h.R("Spine", k * (0.4 + r)); h.R("Spine1", k * 0.22); h.R("Neck", k * 0.3)
    for Z in ["Left", "Right"] { h.calm([Z + "Arm", Z + "ForeArm"], k * 0.8); h.R(Z + "Arm", -k * 0.95); h.F(Z + "Arm", (Z == "Left" ? 1 : -1) * k * 0.15); h.R(Z + "ForeArm", -k * 1.1) } }
  W["hug"] = { h, t, k in let r = sin(t * 1.4) * 0.05; h.R("Spine", k * (0.14 + r)); h.R("Spine1", k * 0.08); h.R("Neck", k * (0.2 - r * 0.5))
    for Z in ["Left", "Right"] { h.calm([Z + "Arm", Z + "ForeArm"], k * 0.8); h.R(Z + "Arm", -k * 0.5); h.F(Z + "Arm", (Z == "Left" ? 1 : -1) * k * 0.4); h.R(Z + "ForeArm", -k * 1.75) } }
  return W }()

// ---------- moves: each is a pose laid on the stance, u goes 0 to 1 over dur seconds
let FIG_MOVES: [String: FigMove] = {
  let K4: [Float] = [0, 0.3, 0.55, 1]
  func AB(_ h: FigRig) -> (String, String, Float) { return h.side ? ("Left", "Right", -1) : ("Right", "Left", 1) }
  var M: [String: FigMove] = [:]
  M["punch"] = FigMove(dur: 0.46, strike: true, flip: true, pose: { h, u in let (A, B, sg) = AB(h), g = fhold(u), K: [Float] = [0, 0.2, 0.45, 0.62, 1]
    h.R(A + "Arm", fkf(K, [0, 0.45, -1.5, -1.42, 0], u)); h.R(A + "ForeArm", fkf(K, [0, -1.8, -0.05, -0.1, 0], u)); h.U("Spine1", sg * fkf(K, [0, -0.4, 0.5, 0.42, 0], u)); h.U("Spine", sg * fkf(K, [0, -0.2, 0.28, 0.22, 0], u)); h.R("Spine", fkf(K, [0, -0.05, 0.2, 0.16, 0], u)); h.guardArm(B, g) })
  M["jab"] = FigMove(dur: 0.3, strike: true, flip: true, pose: { h, u in let (A, B, sg) = AB(h), g = fhold(u)
    h.R(A + "Arm", fkf(K4, [0, 0.1, -1.45, 0], u)); h.R(A + "ForeArm", fkf(K4, [0, -1.6, -0.05, 0], u)); h.U("Spine1", sg * fkf(K4, [0, -0.15, 0.28, 0], u)); h.guardArm(B, g) })
  M["elbow"] = FigMove(dur: 0.36, strike: true, flip: true, pose: { h, u in let (A, B, sg) = AB(h), g = fhold(u)
    h.R(A + "Arm", fkf(K4, [0, -0.6, -1.55, 0], u)); h.R(A + "ForeArm", fkf(K4, [0, -2.3, -2.2, 0], u)); h.U("Spine1", sg * fkf(K4, [0, -0.4, 0.55, 0], u)); h.R("Spine", g * 0.25); h.guardArm(B, g) })
  M["uppercut"] = FigMove(dur: 0.52, strike: true, flip: true, pose: { h, u in let (A, B, sg) = AB(h), g = fhold(u), K: [Float] = [0, 0.28, 0.52, 0.66, 1]
    h.crouch(fkf(K, [0, 0.5, 0.05, 0, 0], u)); h.R(A + "Arm", fkf(K, [0, 0.55, -2.3, -2.4, 0], u)); h.R(A + "ForeArm", fkf(K, [0, -1.7, -1.5, -1.4, 0], u)); h.U("Spine1", sg * fkf(K, [0, -0.45, 0.5, 0.45, 0], u)); h.R("Spine", fkf(K, [0, 0.3, -0.22, -0.2, 0], u))
    h.guardArm(B, g); h.rootY += fkf(K, [0, 0, 0.12, 0.1, 0], u) })
  M["shove"] = FigMove(dur: 0.46, strike: true, pose: { h, u in for S in ["Left", "Right"] { h.R(S + "Arm", fkf(K4, [0, -0.4, -1.45, 0], u)); h.R(S + "ForeArm", fkf(K4, [0, -1.9, -0.1, 0], u)) }; h.R("Spine", fkf(K4, [0, -0.1, 0.3, 0], u)) })
  M["slash"] = FigMove(dur: 0.54, strike: true, pose: { h, u in let S = h.held?.hand ?? "Right", sg: Float = S == "Left" ? -1 : 1, K: [Float] = [0, 0.3, 0.52, 0.7, 1]
    h.R(S + "Arm", fkf(K, [0, -2.7, -0.25, 0.3, 0], u)); h.R(S + "ForeArm", fkf(K, [0, -1.1, 0.3, 0.2, 0], u)); h.U("Spine1", sg * fkf(K, [0, -0.35, 0.45, 0.6, 0], u)); h.R("Spine", fkf(K, [0, -0.12, 0.3, 0.4, 0], u)); h.crouch(fkf(K, [0, 0, 0.15, 0.25, 0], u)) })
  M["sideSlash"] = FigMove(dur: 0.54, strike: true, pose: { h, u in let S = h.held?.hand ?? "Right", sg: Float = S == "Left" ? -1 : 1, K: [Float] = [0, 0.3, 0.52, 0.7, 1], tw = fkf(K, [0, -0.85, 0.9, 1.1, 0], u)
    h.U("Spine", sg * tw); h.U("Spine1", sg * tw * 0.5); h.R(S + "Arm", fkf(K, [0, -1.3, -1.3, -1.0, 0], u)); h.R(S + "ForeArm", fkf(K, [0, -0.9, -0.2, -0.35, 0], u)) })
  M["thrust"] = FigMove(dur: 0.42, strike: true, pose: { h, u in let S = h.held?.hand ?? "Right", sg: Float = S == "Left" ? -1 : 1
    h.R(S + "Arm", fkf(K4, [0, 0.4, -1.2, 0], u)); h.R(S + "ForeArm", fkf(K4, [0, -1.4, 0.1, 0], u)); h.R(S + "Hand", fkf(K4, [0, 0, 1.25, 0], u)); h.R("Spine", fkf(K4, [0, -0.05, 0.32, 0], u)); h.U("Spine1", sg * fkf(K4, [0, -0.3, 0.4, 0], u)); h.crouch(fhold(u) * 0.22) })
  M["flinch"] = FigMove(dur: 0.42, pose: { h, u in let k = fjolt(u), kl = fjolt(max(0, u - 0.05)), w = fwob(u)
    h.R("Spine", -k * 0.38 - w * 0.08); h.R("Spine1", -k * 0.25); h.R("Neck", -kl * 0.65 + w * 0.15); h.R("Head", -kl * 0.36); h.R("LeftArm", -k * 0.75 - w * 0.2); h.R("RightArm", -k * 0.5 + w * 0.2); h.R("LeftForeArm", -k * 0.9); h.R("RightForeArm", -k * 0.7) })
  M["flinchBody"] = FigMove(dur: 0.46, pose: { h, u in let k = fjolt(u), kl = fjolt(max(0, u - 0.05)), w = fwob(u)
    h.crouch(k * 0.36); h.R("Spine", k * 0.58 + w * 0.08); h.R("Spine1", k * 0.4); h.R("Neck", kl * 0.32 - w * 0.12); h.R("LeftArm", -k * 0.45); h.R("LeftForeArm", -k * 1.5); h.R("RightArm", -k * 0.35 + w * 0.15); h.R("RightForeArm", -k * 1.6) })
  M["stagger"] = FigMove(dur: 0.76, pose: { h, u in let k = fstep(0, 0.1, u) * (1 - fstep(0.45, 1, u)), kl = fstep(0.04, 0.16, u) * (1 - fstep(0.5, 1, u)), st = sin(u * 10), body = h.action?.zone == "body"
    if body { h.R("Spine", k * (0.52 + 0.08 * st)); h.R("Spine1", k * 0.32); h.R("Neck", kl * 0.25); h.crouch(k * 0.28) } else { h.R("Spine", -k * (0.4 + 0.08 * st)); h.R("Spine1", -k * 0.22); h.R("Neck", -kl * 0.55); h.R("Head", -kl * 0.28) }
    h.R("LeftArm", -k * (0.95 + 0.45 * st)); h.R("RightArm", -k * (0.6 - 0.45 * st)); h.R("LeftForeArm", -k * 0.7); h.R("RightForeArm", -k * 0.9) })
  M["block"] = FigMove(dur: 0.55, guardUp: true, pose: { h, u in let g = fhold(u); for S in ["Left", "Right"] { h.R(S + "Arm", -g * 1.15); h.R(S + "ForeArm", -g * 2.1) }; h.R("Spine", g * 0.15); h.crouch(g * 0.18) })
  return M }()
