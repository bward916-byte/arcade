import SpriteKit

// Aircraft, painted by tools/aircraft.py and saved in Art/ as air_<name>@3x.png. w, h: size in points; ax, ay: the point on the ground under the middle, from the top-left.
// An airliner down on its belly, the pieces of the one that broke up on the walk home (tail, nose, an engine), a four-engined transport and a twin-rotor helicopter.
let AIRCRAFT: [String: PropInfo] = [
  "air_airliner": PropInfo(w: 330, h: 104, ax: 165, ay: 100),
  "air_tail": PropInfo(w: 210, h: 124, ax: 100, ay: 120),
  "air_nose": PropInfo(w: 150, h: 74, ax: 74, ay: 70),
  "air_engine": PropInfo(w: 76, h: 44, ax: 38, ay: 41),
  "air_transport": PropInfo(w: 310, h: 112, ax: 155, ay: 108),
  "air_heli": PropInfo(w: 250, h: 96, ax: 125, ay: 92)
]

extension GameScene {
  // Stand one on the ground at (x, y). dim: how far into the dark it is, 0 to 1.
  @discardableResult func aircraft(_ name: String, _ x: CGFloat, _ y: CGFloat, _ k: CGFloat, flip: Bool = false, dim: CGFloat = 0, to parent: SKNode? = nil) -> SKSpriteNode? {
    guard let info = AIRCRAFT[name], let t = propTex(name) else { return nil }
    let s = SKSpriteNode(texture: t); s.size = CGSize(width: info.w * k, height: info.h * k); s.anchorPoint = CGPoint(x: info.ax / info.w, y: 1 - info.ay / info.h)
    s.position = CGPoint(x: x, y: y); if flip { s.xScale = -1 }; if dim > 0 { s.color = .black; s.colorBlendFactor = dim }; (parent ?? pen).addChild(s); return s }

  // What came down past the flats on the first night, strung along the road the way it broke up: an engine first, then the tail where the fire is, then the nose.
  func crashSite(_ x: CGFloat, _ gy: CGFloat, to road: SKNode) {
    // sized against the people on the road (66 points tall): the cabin stands a little over head height
    aircraft("air_engine", x - 330, gy + 1, 1.6, dim: 0.42, to: road)
    aircraft("air_tail", x + 20, gy + 1, 2.0, dim: 0.22, to: road)
    aircraft("air_nose", x + 370, gy + 1, 2.0, dim: 0.4, to: road)
    if shotMode { return }
    for (ex, ey) in [(x - 300, gy + 40), (x + 440, gy + 44)] {   // the engine and the nose are only smoking now
      for j in 0..<3 { let s = SKSpriteNode(texture: softTex); s.size = CGSize(width: 16 + CGFloat(j) * 5, height: 16 + CGFloat(j) * 5); s.color = hex("5a5a5e"); s.colorBlendFactor = 1; s.alpha = 0.45; let p0 = CGPoint(x: ex, y: ey); s.position = p0; road.addChild(s)
        s.run(.sequence([.wait(forDuration: Double(j) * 1.1), .repeatForever(.sequence([.group([.move(to: CGPoint(x: p0.x - 46, y: p0.y + 120), duration: 3.6), .fadeOut(withDuration: 3.6), .scale(to: 2.4, duration: 3.6)]), .group([.move(to: p0, duration: 0), .fadeAlpha(to: 0.45, duration: 0), .scale(to: 1, duration: 0)])]))])) } } }

  // What stands outside some places on a night out, behind the parked cars: a transport on the apron at the Military Post, an airliner put down
  // on its belly on the road by the diner, the rescue helicopter that never left the County General. fx: where the place's front begins.
  func yardAircraft(_ id: String, _ fx: CGFloat, _ gy: CGFloat, to road: SKNode) {
    switch id {
    case "military": aircraft("air_transport", fx - 530, gy, 2.1, dim: 0.45, to: road)   // a small twin transport: about 17 m long, 6 m to the fin
    case "diner": aircraft("air_airliner", fx - 550, gy, 2.2, dim: 0.45, to: road)   // a regional jet: about 19 m long, 6 m to the fin
    case "general": aircraft("air_heli", fx - 490, gy, 2.2, dim: 0.45, to: road)   // a twin-rotor: about 14.5 m long, 5.3 m high
    default: break } }

  // The helicopter behind the searchlight: small and dark at the top of its beam, rotors a blur, one red light.
  func beamHeli(on beam: SKNode) {
    guard let h = aircraft("air_heli", 0, H - 34, 0.3, dim: 0.82, to: beam) else { return }
    h.zPosition = 1
    for rx in [-17.7, 24.9] { let disc = SKShapeNode(ellipseOf: CGSize(width: 39, height: 2.2))   // where the two rotor heads are in the picture, at this size
      ; disc.fillColor = hex("0a0c10", 0.55); disc.strokeColor = hex("a0a8b8", 0.18); disc.lineWidth = 0.6; disc.position = CGPoint(x: rx, y: rx < 0 ? 17.8 : 23); h.addChild(disc)
      if !shotMode { disc.run(.repeatForever(.sequence([.scaleX(to: 0.94, duration: 0.05), .scaleX(to: 1, duration: 0.05)]))) } }
    let red = SKSpriteNode(texture: glowTex); red.size = CGSize(width: 11, height: 11); red.color = hex("ff3020"); red.colorBlendFactor = 1; red.blendMode = .add; red.position = CGPoint(x: 0, y: 3); h.addChild(red)
    if !shotMode { red.run(.repeatForever(.sequence([.fadeAlpha(to: 0.15, duration: 0.08), .wait(forDuration: 0.9), .fadeAlpha(to: 1, duration: 0.05), .wait(forDuration: 0.12)]))) } }
}
