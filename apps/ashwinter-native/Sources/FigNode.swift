import SpriteKit

var FIG_SHADE: CGFloat = 1   // the light in the room the figures stand in: dark at night in the house, a little dim on a night out
import SceneKit

// A live figure standing in the game: the 3D body drawn where a person is, moved every frame by what the game says they are doing.
// It sits beside the captured picture of the same person (Hero.swift); whichever of the two can show the pose asked for is the one seen.
let FIG_UNIT: CGFloat = 80 / 1.75 * HERO_K   // points to a metre of figure: the same size the captured people were taken at
var FIG_MODE = 0                              // 0: drawn straight into the scene; 1: drawn to a picture first, then shown
let FIG_ALL = NSHashTable<FigNode>.weakObjects()
// the poses the live figure can do; anything else falls back to the captured frames
let FIG_LIVE: Set<String> = ["idle", "walk", "run", "sneak", "sneakidle", "search", "searchlow", "dig", "hammer", "cook", "sit", "warm", "sleep", "climb", "bat", "knife", "pistol", "rifle", "swing", "stab", "punch", "dead", "cold", "kneel", "searchhigh", "dighand", "opendoor", "openlow", "rail", "lid", "cushion", "shelflow", "cry", "huddle", "hug"]

final class FigNode: SKNode {
  let body = FigBody()
  var d3: SK3DNode? = nil, spr: SKSpriteNode? = nil, ren: SCNRenderer? = nil
  var pose = "idle", ph: Double = -1, lastPh: Double = -1, lastX: CGFloat? = nil, v: Float = 0, lastPose = "", snapT = 0.0, seenAlive = false, baseY: CGFloat = 0, seat: CGFloat? = nil, droop: Float = 0, limp: Float = 0, bandage = 0, faceTo: Int? = nil, carry = "", armed = ""   // armed: the weapon they go about with; carry: wood or planks in their arms; faceTo: turned toward us (0) or away (2) whatever way they walk
  var stair: (run: CGFloat, rise: CGFloat, foot: Double, u: Double, up: Bool)? = nil   // set every frame they are on a flight: its run (minus: it climbs to the left) and rise in points, how far up from the foot, how far through the trip

  init(_ look: FigLook, mode: Int) { super.init()
    body.setLook(look); body.apply()
    baseY = 0.42 * 3.4 * FIG_UNIT
    if mode == 1 { asPicture() } else { let S = 3.4 * FIG_UNIT, d = SK3DNode(viewportSize: CGSize(width: S, height: S)); d.scnScene = body.scene; d.pointOfView = body.cam; d.autoenablesDefaultLighting = false; d.isPlaying = true; d.position = CGPoint(x: 0, y: baseY); addChild(d); d3 = d }
    FIG_ALL.add(self) }
  // Drawn to a picture first and the picture shown: slower, but it works where a 3D figure cannot be drawn straight in (behind a mask or an effect).
  func asPicture() { if ren != nil { return }; d3?.removeFromParent(); d3 = nil; let S = 3.4 * FIG_UNIT
    let r = SCNRenderer(device: nil, options: nil); r.scene = body.scene; r.pointOfView = body.cam; r.autoenablesDefaultLighting = false; ren = r
    let s = SKSpriteNode(color: .clear, size: CGSize(width: S, height: S)); s.position = CGPoint(x: 0, y: baseY); addChild(s); spr = s; snap() }
  weak var placedIn: SKNode? = nil
  func checkPlace(_ own: SKNode) { if own === placedIn { return }; placedIn = own; var p: SKNode? = own
    while let q = p { if q is SKCropNode || (q is SKEffectNode && !(q is SKScene)) { asPicture(); return }; p = q.parent } }
  required init?(coder: NSCoder) { fatalError("not from a file") }

  // Struck: the body takes the blow and keeps the mark of it.
  func struck(_ hard: Bool) { let head = Bool.random(); body.rig.hit(head ? "head" : "body", heavy: hard); body.mark(hard || Bool.random() ? "blood" : "bruise", head: head) }

  func snap() { guard let r = ren, let s = spr else { return }; let px = s.size.width * 3
    s.texture = SKTexture(image: r.snapshot(atTime: 0, with: CGSize(width: px, height: px), antialiasingMode: .multisampling4X)) }

  // One frame: what the game last asked for becomes motion.
  func step(_ dt: Double) { guard let own = parent, !isHidden else { lastX = nil; return }
    checkPlace(own)
    let rig = body.rig, face = (own.childNode(withName: "rig")?.xScale ?? 1) < 0 ? -1 : 1, x = own.position.x, sc = max(0.01, abs(own.xScale)); var vx: Float = 0
    if let lx = lastX, dt > 0.0001 { vx = Float((x - lx) / CGFloat(dt) / (FIG_UNIT * sc)) }; lastX = x
    if abs(vx) > 12 { vx = 0 }   // put somewhere new, not walked there
    v += (abs(vx) - v) * min(1, Float(dt) * 10)
    var m = FigMotion(); m.facing = faceTo ?? face; m.vx = vx
    var work = "", still = true, tool = "", lying = false
    switch pose {
    case "walk": m.speed = v < 0.35 ? 1.3 : fclamp(v, 0.8, 2.4)
    case "run": m.speed = fclamp(max(v * 1.9, 4.4), 4.4, 7)
    case "sneak": work = "sneak"; still = false; m.speed = v < 0.3 ? 0.9 : fclamp(v, 0.7, 1.4)
    case "sneakidle": work = "sneak"; still = false
    case "search": work = "search"
    case "searchlow": work = "searchLow"
    case "searchhigh": work = "searchHigh"
    case "dig": work = "dig"; tool = "shovel"
    case "dighand": work = "digHand"
    case "hammer": work = "hammer"; tool = "hammer"
    case "cook": work = "cook"; tool = "spoon"
    case "sit": work = "sit"
    case "warm": work = "warm"
    case "cold": work = "cold"
    case "cry": work = "cry"
    case "huddle": work = "huddle"
    case "hug": work = "hug"
    case "kneel": work = "kneel"
    case "opendoor": work = "openDoor"
    case "openlow": work = "openLow"
    case "rail": work = "rail"
    case "lid": work = "lid"
    case "cushion": work = "cushion"
    case "shelflow": work = "shelfLow"
    case "climb": m.climbing = true; m.facing = 2; m.climbPhase = Float((ph < 0 ? clockNow() * 0.9 : ph) * 2 * Double.pi)
    case "bat": work = "guard"; tool = "bat"
    case "knife": work = "guard"; tool = "knife"
    case "pistol": work = "aimP"; tool = "pistol"
    case "rifle": work = "aimR"; tool = "rifle"
    case "swing": tool = "bat"; work = "guard"
    case "stab": tool = "knife"; work = "guard"
    case "punch": break
    case "dead", "sleep": lying = true
    default: break }
    var lift: CGFloat = 0
    if let st = stair, pose == "walk" || pose == "run" { let U = Float(FIG_UNIT * sc), Lr = max(0.1, Float(abs(st.run)) / U), Hh = Float(st.rise) / U, right = st.run > 0, x = Float(right ? st.foot : 1 - st.foot) * Lr
      func h(_ X: Float) -> Float { let c = fclamp(X, 0, Lr) / Lr; return (right ? c : 1 - c) * Hh }
      m.stair = FigStair(x0: 0, x1: Lr, y0: right ? 0 : Hh, y1: right ? Hh : 0, steps: TREADS); m.x = x; m.ground = { dx in h(x + dx) - h(x) }; m.facing = right == st.up ? 1 : -1; m.speed = max(m.speed, 0.9)
      let n = Double(TREADS), s = st.u * n, k = s.rounded(.down), stepped = (k + min(1, (s - k) * 1.6)) / n; lift = CGFloat(st.u - stepped) * st.rise * (st.up ? 1 : -1) / sc }   // the game lifts them a tread at a time; the live figure glides and lets its feet find the treads
    else if pose == "idle" || pose == "walk" || pose == "run" || pose == "sneak" { m.ground = { _ in 0 } }
    stair = nil
    body.hold(tool.isEmpty && !lying && !m.climbing ? (carry.isEmpty ? armed : carry) : tool); body.dim(Float(pow(max(0.05, min(1, own.alpha)), 0.7) * FIG_SHADE))
    if lying { if rig.ko == nil { rig.knock(pose == "dead" && seenAlive ? "crumple" : "back", lying: !(pose == "dead" && seenAlive)) }
      if let k = rig.ko { k.t += Float(dt); if k.phase == "fly" && k.t > (k.style == "crumple" ? 0.64 : 0.5) { k.phase = "lie"; k.t = 0 } } }
    else { seenAlive = true; rig.revive()   // a blow starts when the pose does, and again each time it winds back
      if (pose == "swing" || pose == "stab" || pose == "punch") && (lastPose != pose || ph < lastPh - 0.2) { rig.action = nil; rig.play(pose == "swing" ? "slash" : (pose == "stab" ? "thrust" : "punch"), speed: 1.3) } }
    rig.setWork(lying ? "" : work, still); lastPose = pose; lastPh = ph
    rig.droop += (droop - rig.droop) * min(1, Float(dt) * 1.5)   // worn out or low: it comes on slowly
    rig.hurtLimp = limp; body.setBandage(bandage)
    rig.pose(Float(dt), m); body.apply(); body.tick(Float(dt))
    let y = baseY + (seat ?? (pose == "sit" ? 23 : 0)) + lift; d3?.position.y = y; spr?.position.y = y
    if ren != nil { snapT += dt; if snapT >= 1.0 / 30 { snapT = 0; snap() } } }
}
func clockNow() -> Double { return CACurrentMediaTime() }

// The game redraws a room by throwing its people away and standing them up again. A live figure is too much work to rebuild each time,
// and would lose its place in its stride, so the figures are kept: asked for again by the same name, the one already made comes back.
var FIG_POOL: [String: [FigNode]] = [:]
func figTake(_ key: String, _ look: @autoclosure () -> FigLook) -> FigNode { let k = key + "|\(FIG_MODE)\(FIG_SKIN ? 1 : 0)\(FIG_WORN ? 1 : 0)" + FIG_MH
  for f in FIG_POOL[k] ?? [] where f.parent == nil || f.scene == nil { f.removeFromParent(); f.stair = nil; f.faceTo = nil; f.seat = nil; f.droop = 0; f.limp = 0; f.bandage = 0; f.carry = ""; f.armed = ""; return f }
  var n = 0; for (_, v) in FIG_POOL { n += v.count }
  if n > 28 { for (kk, v) in FIG_POOL { FIG_POOL[kk] = v.filter { $0.parent != nil && $0.scene != nil } } }   // more than a house and a place's worth: let go of whoever is not standing anywhere
  let f = FigNode(look(), mode: FIG_MODE); FIG_POOL[k, default: []].append(f); return f }

// Where a close picture of the face is centred, from the head bone: a made body's face is where its eyes are
func figFaceAim(_ b: FigBody) -> (x: Float, y: Float) { if let e = b.mhEye { return (0.5 * e[2] * 0.01 * 0.45 + 0.012, (e[1] + 1.4) * 0.01) }; return (0.03, 0.115) }
// A face for a card: the live figure turned a little toward us, the picture taken close on the head.
// The face in the person panel, alive: a head drawn live that breathes, turns a little, blinks and now and then winks.
final class LiveFace { let body: FigBody; let node: SK3DNode; let cam0: FV; var t: Double = 0; var winkIn = Double.random(in: 4..<8), winkT = 0.0; var glad = true, low = false, tired = false
  init?(_ look: FigLook, _ px: CGFloat, morale: Double = 70, tired tir: Bool = false) { glad = morale >= 50; low = morale < 30; tired = tir; guard RigData.shared.ok else { return nil }
    let b = FigBody(); b.setLook(look, now: true); let r = b.rig; r.heading = 0; var m = FigMotion(); m.facing = 0; for _ in 0..<5 { r.pose(1 / 30, m) }
    r.yaw = 0.52; r.dirty = true; b.apply(); let hp = r.at("Head"), aim = figFaceAim(b)
    b.cam.camera?.orthographicScale = 0.215; let c = FV(hp.x + aim.x, hp.y + aim.y, 12); b.cam.simdPosition = c; b.scene.background.contents = hex("3e4046")
    let w = SCNMaterial(); w.lightingModel = .blinn; w.diffuse.contents = hex(look.skin); w.diffuse.contents = figFaceImage(look, closed: false, wink: true); w.diffuse.mipFilter = .linear; w.specular.contents = UIColor(white: 0.08, alpha: 1); w.shininess = 10; w.isDoubleSided = true; b.faceM.append(w)
    let d = SK3DNode(viewportSize: CGSize(width: px, height: px)); d.scnScene = b.scene; d.pointOfView = b.cam; d.autoenablesDefaultLighting = false
    body = b; node = d; cam0 = c }
  func step(_ dt: Double) { t += dt; let r = body.rig; var m = FigMotion(); m.facing = 0; r.pose(Float(dt), m)
    let reach: Float = low ? 0.05 : 0.13; r.yaw = 0.52 + Float(sin(t * (low ? 0.25 : 0.45))) * reach + Float(sin(t * 1.3)) * 0.02; r.dirty = true; body.apply(); body.tick(Float(dt))   // a slow look about, and the breath in it; low in spirits, hardly looking up
    if tired { body.blinkT -= Float(dt) * 0.8 }   // tired eyes close more often
    body.cam.simdPosition = cam0 + FV(0, Float(sin(t * 1.7)) * 0.003 + (low ? 0.012 : 0), 0)
    if winkT > 0 { winkT -= dt; if winkT <= 0, let g = body.skull?.geometry, body.faceM.count >= 2 { g.materials = [body.faceM[body.shut ? 1 : 0]] } }
    else if glad { winkIn -= dt; if winkIn <= 0, !body.shut, let g = body.skull?.geometry, body.faceM.count >= 3 { g.materials = [body.faceM[2]]; winkT = 0.38; winkIn = Double.random(in: 7..<14) } } }
}

func figPortrait(_ look: FigLook, _ px: CGFloat) -> SKTexture? { guard RigData.shared.ok else { return nil }
  let b = FigBody(); b.setLook(look, now: true); let r = b.rig; r.heading = 0; var m = FigMotion(); m.facing = 0; for _ in 0..<5 { r.pose(1 / 30, m) }
  r.yaw = 0.52; r.dirty = true; b.apply(); let hp = r.at("Head"), aim = figFaceAim(b)
  b.cam.camera?.orthographicScale = 0.215; b.cam.simdPosition = FV(hp.x + aim.x, hp.y + aim.y, 12); b.scene.background.contents = hex("3e4046")
  let ren = SCNRenderer(device: nil, options: nil); ren.scene = b.scene; ren.pointOfView = b.cam; ren.autoenablesDefaultLighting = false
  return SKTexture(image: ren.snapshot(atTime: 0, with: CGSize(width: px, height: px), antialiasingMode: .multisampling4X)) }

extension GameScene {
  func figOf(_ n: SKNode) -> FigNode? { return n.childNode(withName: "fig") as? FigNode }
  // every live figure in the scene takes its step
  func figTick(_ dt: Double) { if dt <= 0 { return }; for f in FIG_ALL.allObjects where f.parent != nil && f.scene != nil { f.step(dt) } }

  // Test pictures of the live figures on their own: two rows, the top with the trunk as one skin drawn straight into the scene, the
  // bottom with the trunk as stacked shapes drawn to a picture first; then a few seen large.
  // the made (MakeHuman) body beside the usual one: standing front on, and walking side on
  func figShotMH() { go(.title); world.removeAllChildren(); ui.removeAllChildren(); light.removeAllChildren(); taps.removeAll(); box(0, 0, W, H, fill: hex("3a3632"), to: world)
    for k in 0..<8 { let n = SKNode(); n.setScale(2.6); n.position = CGPoint(x: W * (0.08 + 0.12 * CGFloat(k)), y: H * 0.12); world.addChild(n); FIG_MH = k % 2 == 1 ? "" : "-"
      if heroBuild(n, ["dale", "dale", "noor", "noor", "ines", "ines", "noor", "noor"][k], seed: "") { heroSet(n, k < 6 ? "idle" : "walk"); if k < 6 { figOf(n)?.faceTo = 0 } }
      let l = SKLabelNode(fontNamed: FONT); l.text = k % 2 == 1 ? "made body" : "current"; l.fontSize = 13; l.fontColor = INK; l.position = CGPoint(x: n.position.x, y: H * 0.9); world.addChild(l) }
    FIG_MH = "" }
  func figShot(_ big: Bool) { go(.title); world.removeAllChildren(); ui.removeAllChildren(); light.removeAllChildren(); taps.removeAll(); box(0, 0, W, H, fill: hex("3a3632"), to: world)
    if big { let who = ["dale", "dale", "ines", "marcus", "noor", "s4", "r1"], poses = ["idle", "idle", "idle", "rifle", "walk", "idle", "idle"], gear: [[String]] = [[], [], [], ["parka", "plate", "winter", "helmet"], [], [], []]
      for k in 0..<7 { let n = SKNode(); n.setScale(3.3); n.position = CGPoint(x: W * (0.1 + 0.135 * CGFloat(k)), y: H * 0.14); world.addChild(n)
        if heroBuild(n, who[k], gear: gear[k], seed: k >= 5 ? "big\(k)" : "") { heroSet(n, poses[k]); if k != 0 && k != 4 { figOf(n)?.faceTo = 0 } } }
      for i in 0..<3 { let p = portrait(i, 54); p.position = CGPoint(x: W * 0.4 + CGFloat(i) * 64, y: H - 40); world.addChild(p) }
      return }
    let who = [["dale", "noor", "teo", "ines", "marcus", "asha", "s3", "r2", "g0"], ["s0", "s1", "s5", "dale", "noor", "r0", "r4", "teo", "g1"]]
    let gear: [Int: [String]] = [3: ["parka", "plate", "winter", "ushanka"], 4: ["wool", "vest", "helmet"], 7: ["hardhat", "gasmask"]]
    let poses = [["idle", "walk", "run", "searchlow", "hammer", "climb", "sneak", "swing", "rifle"], ["dig", "dead", "sleep", "sit", "cook", "warm", "searchhigh", "dighand", "dig"]]
    for row in 0..<2 { FIG_SKIN = row == 0; FIG_MODE = row; FIG_WORN = row == 0
      for k in 0..<9 { let n = SKNode(); n.setScale(1.45); n.position = CGPoint(x: W * (0.07 + 0.107 * CGFloat(k)), y: H * (row == 0 ? 0.55 : 0.07)); world.addChild(n)
        if heroBuild(n, who[row][k], gear: row == 1 ? (gear[k] ?? []) : [], seed: row == 1 && k < 3 ? "place\(k)" : "") { heroSet(n, poses[row][k]); if k == 4 && row == 0 { stride(n, 0, -1); heroSet(n, "hammer") } } } }
    FIG_SKIN = true; FIG_MODE = 0; FIG_WORN = true
    for k in 0..<4 { let hold = SKNode(); hold.setScale(1.7); hold.position = CGPoint(x: W * (0.16 + 0.22 * CGFloat(k)), y: H * 0.33); world.addChild(hold); pen = hold; setRubble(rubblePile(0, 0), [1, 0.66, 0.33, 0.1][k]) }   // the heap, whole and three stages down
    pen = world }
}
