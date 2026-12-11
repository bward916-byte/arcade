import SpriteKit
import SceneKit

// A live figure standing in the game: the 3D body drawn where a person is, moved every frame by what the game says they are doing.
// It sits beside the captured picture of the same person (Hero.swift); whichever of the two can show the pose asked for is the one seen.
let FIG_UNIT: CGFloat = 80 / 1.75 * HERO_K   // points to a metre of figure: the same size the captured people were taken at
var FIG_MODE = 0                              // 0: drawn straight into the scene; 1: drawn to a picture first, then shown
let FIG_ALL = NSHashTable<FigNode>.weakObjects()
// the poses the live figure can do; anything else falls back to the captured frames
let FIG_LIVE: Set<String> = ["idle", "walk", "run", "sneak", "sneakidle", "search", "searchlow", "dig", "hammer", "cook", "sit", "warm", "sleep", "climb", "bat", "knife", "pistol", "rifle", "swing", "stab", "punch", "dead"]

final class FigNode: SKNode {
  let body = FigBody()
  var d3: SK3DNode? = nil, spr: SKSpriteNode? = nil, ren: SCNRenderer? = nil
  var pose = "idle", ph: Double = -1, lastX: CGFloat? = nil, v: Float = 0, lastPose = "", snapT = 0.0, seenAlive = false, baseY: CGFloat = 0

  init(_ key: String, _ gear: [String], mode: Int) { super.init()
    body.setLook(figLookNamed(key, gear)); body.apply()
    let S = 3.4 * FIG_UNIT; baseY = 0.42 * S
    if mode == 1 { let r = SCNRenderer(device: nil, options: nil); r.scene = body.scene; r.pointOfView = body.cam; r.autoenablesDefaultLighting = false; ren = r
      let s = SKSpriteNode(color: .clear, size: CGSize(width: S, height: S)); s.position = CGPoint(x: 0, y: baseY); addChild(s); spr = s; snap() }
    else { let d = SK3DNode(viewportSize: CGSize(width: S, height: S)); d.scnScene = body.scene; d.pointOfView = body.cam; d.autoenablesDefaultLighting = false; d.isPlaying = true; d.position = CGPoint(x: 0, y: baseY); addChild(d); d3 = d }
    FIG_ALL.add(self) }
  required init?(coder: NSCoder) { fatalError("not from a file") }

  func snap() { guard let r = ren, let s = spr else { return }; let px = s.size.width * 3
    s.texture = SKTexture(image: r.snapshot(atTime: 0, with: CGSize(width: px, height: px), antialiasingMode: .multisampling4X)) }

  // One frame: what the game last asked for becomes motion.
  func step(_ dt: Double) { guard let own = parent, !isHidden else { lastX = nil; return }
    let rig = body.rig, face = (own.childNode(withName: "rig")?.xScale ?? 1) < 0 ? -1 : 1, x = own.position.x, sc = max(0.01, abs(own.xScale)); var vx: Float = 0
    if let lx = lastX, dt > 0.0001 { vx = Float((x - lx) / CGFloat(dt) / (FIG_UNIT * sc)) }; lastX = x
    if abs(vx) > 12 { vx = 0 }   // put somewhere new, not walked there
    v += (abs(vx) - v) * min(1, Float(dt) * 10)
    var m = FigMotion(); m.facing = face; m.vx = vx
    var work = "", still = true, tool = "", lying = false
    switch pose {
    case "walk": m.speed = v < 0.35 ? 1.3 : fclamp(v, 0.8, 2.4)
    case "run": m.speed = fclamp(max(v * 1.9, 4.4), 4.4, 7)
    case "sneak": work = "sneak"; still = false; m.speed = v < 0.3 ? 0.9 : fclamp(v, 0.7, 1.4)
    case "sneakidle": work = "sneak"; still = false
    case "search": work = "search"
    case "searchlow": work = "searchLow"
    case "dig": work = "dig"; tool = "shovel"
    case "hammer": work = "hammer"; tool = "hammer"
    case "cook": work = "cook"; tool = "spoon"
    case "sit": work = "sit"
    case "warm": work = "warm"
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
    body.hold(tool)
    if lying { if rig.ko == nil { rig.knock(pose == "dead" && seenAlive ? "crumple" : "back", lying: !(pose == "dead" && seenAlive)) }
      if let k = rig.ko { k.t += Float(dt); if k.phase == "fly" && k.t > (k.style == "crumple" ? 0.64 : 0.5) { k.phase = "lie"; k.t = 0 } } }
    else { seenAlive = true; rig.revive()
      if (pose == "swing" || pose == "stab" || pose == "punch") && lastPose != pose { rig.action = nil; rig.play(pose == "swing" ? "slash" : (pose == "stab" ? "thrust" : "punch"), speed: 1.3) } }
    rig.setWork(lying ? "" : work, still); lastPose = pose
    rig.pose(Float(dt), m); body.apply(); body.tick(Float(dt))
    let y = baseY + (pose == "sit" ? 23 : 0); d3?.position.y = y; spr?.position.y = y
    if ren != nil { snapT += dt; if snapT >= 1.0 / 30 { snapT = 0; snap() } } }
}
func clockNow() -> Double { return CACurrentMediaTime() }

extension GameScene {
  func figOf(_ n: SKNode) -> FigNode? { return n.childNode(withName: "fig") as? FigNode }
  // every live figure in the scene takes its step
  func figTick(_ dt: Double) { if dt <= 0 { return }; for f in FIG_ALL.allObjects where f.parent != nil && f.scene != nil { f.step(dt) } }

  // Test pictures of the live figures on their own: two rows, the top with the trunk as one skin drawn straight into the scene, the
  // bottom with the trunk as stacked shapes drawn to a picture first; then a few seen large.
  func figShot(_ big: Bool) { go(.title); world.removeAllChildren(); ui.removeAllChildren(); light.removeAllChildren(); taps.removeAll(); box(0, 0, W, H, fill: hex("3a3632"), to: world)
    if big { let who = ["dale", "ines", "marcus|parka,plate,winter,helmet", "s4", "r1"], poses = ["idle", "walk", "rifle", "searchlow", "dead"]
      for k in 0..<5 { let n = SKNode(); n.setScale(3.3); n.position = CGPoint(x: W * (0.12 + 0.19 * CGFloat(k)), y: H * 0.14); world.addChild(n); if heroBuild(n, who[k]) { heroSet(n, poses[k]) } }
      return }
    let who = [["dale", "noor", "teo", "ines", "marcus", "asha", "s3", "r2", "g0"], ["s0", "s1", "s5", "dale_a|parka,plate,winter,ushanka", "noor|wool,vest,helmet", "r0", "r4", "teo|hardhat,gasmask", "g1"]]
    let poses = [["idle", "walk", "run", "searchlow", "hammer", "climb", "sneak", "swing", "rifle"], ["idle", "dead", "sleep", "sit", "cook", "warm", "search", "stab", "pistol"]]
    for row in 0..<2 { FIG_SKIN = row == 0; FIG_MODE = row
      for k in 0..<9 { let n = SKNode(); n.setScale(1.45); n.position = CGPoint(x: W * (0.07 + 0.107 * CGFloat(k)), y: H * (row == 0 ? 0.55 : 0.07)); world.addChild(n)
        if heroBuild(n, who[row][k]) { heroSet(n, poses[row][k]); if k == 4 && row == 0 { stride(n, 0, -1); heroSet(n, "hammer") } } } }
    FIG_SKIN = true; FIG_MODE = 0 }
}
