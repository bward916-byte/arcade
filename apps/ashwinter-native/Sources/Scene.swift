import SpriteKit
import UIKit

func hex(_ h: String, _ a: CGFloat = 1) -> UIColor { var v: UInt64 = 0; Scanner(string: h).scanHexInt64(&v); return UIColor(red: CGFloat((v >> 16) & 255) / 255, green: CGFloat((v >> 8) & 255) / 255, blue: CGFloat(v & 255) / 255, alpha: a) }
let INK = hex("efe8dc"), DIM = hex("9a958a"), GOLD = hex("e0b860"), RED = hex("e0705a"), GREEN = hex("9ccc8c"), PANEL = hex("17191c"), LINE = hex("5a5d62")
let FONT = "AvenirNextCondensed-DemiBold", FONTB = "AvenirNextCondensed-Bold", FONTR = "AvenirNextCondensed-Regular"
let CAMP_SKY: [String: (String, String)] = ["storm": ("070b1c", "1c3a4a"), "heat": ("f0b060", "b8502c"), "outbreak": ("16201a", "24332a"), "impact": ("1a1420", "6a2c20"), "ash": ("2a1c1c", "6a3a26")]

enum Mode { case title, pick, intro, home, craft, plan, map, dawn, end, scav, raid, event, walk, wardrobe, pause, help }
struct Spot { let id: String; let floor: Int; let x: CGFloat; let name: String; let kind: String; let w: CGFloat; let h: CGFloat; let col: String }
let SPOTS: [Spot] = [
  Spot(id: "shelves", floor: 0, x: 0.14, name: "Shelves", kind: "search", w: 46, h: 50, col: "5a4a38"),
  Spot(id: "boxes", floor: 0, x: 0.32, name: "Boxes", kind: "search", w: 40, h: 28, col: "6a5a40"),
  Spot(id: "bench", floor: 0, x: 0.72, name: "Workbench", kind: "bench", w: 70, h: 30, col: "4a4640"),
  Spot(id: "door", floor: 1, x: 0.02, name: "Door", kind: "board0", w: 14, h: 62, col: "3a2c22"),
  Spot(id: "sofa", floor: 1, x: 0.2, name: "Sofa", kind: "search", w: 60, h: 24, col: "5c4a52"),
  Spot(id: "cupboard", floor: 1, x: 0.38, name: "Cupboard", kind: "search", w: 40, h: 54, col: "5a4e3c"),
  Spot(id: "stove", floor: 1, x: 0.66, name: "Stove", kind: "stove", w: 34, h: 40, col: "2c2c30"),
  Spot(id: "fridge", floor: 1, x: 0.82, name: "Fridge", kind: "search", w: 28, h: 56, col: "8a8e90"),
  Spot(id: "win1", floor: 1, x: 0.98, name: "Window", kind: "board1", w: 12, h: 40, col: "3a4a5a"),
  Spot(id: "win2", floor: 2, x: 0.02, name: "Window", kind: "board2", w: 12, h: 40, col: "3a4a5a"),
  Spot(id: "wardrobe", floor: 2, x: 0.2, name: "Wardrobe", kind: "search", w: 40, h: 58, col: "4e3e30"),
  Spot(id: "attic", floor: 2, x: 0.36, name: "Trunk", kind: "search", w: 40, h: 24, col: "5a4630"),
  Spot(id: "bed", floor: 2, x: 0.68, name: "Bed", kind: "bed", w: 70, h: 22, col: "6a6258"),
  Spot(id: "radio", floor: 2, x: 0.88, name: "Radio", kind: "radio", w: 30, h: 26, col: "3c3a34")
]

final class GameScene: SKScene {
  var mode: Mode = .title
  var game: Game?
  var taps: [(CGRect, () -> Void)] = []
  let world = SKNode(), figs = SKNode(), ui = SKNode()
  var safeL: CGFloat = 0, safeR: CGFloat = 0, safeB: CGFloat = 0
  var W: CGFloat { return size.width }
  var H: CGFloat { return size.height }
  var sel = 0, fast = false, planFor = 0
  var introT = 0.0, introCamp = "ash", last: TimeInterval = 0, hudT = 0.0, clock = 0.0
  var msg = "", msgT = 0.0, note = ""
  var shotMode = false
  var scav: Scav?
  var raidS: Raid?
  var event: GEvent?
  var helpBack: Mode = .title
  lazy var glowTex: SKTexture = { let sz = CGSize(width: 128, height: 128); let img = UIGraphicsImageRenderer(size: sz).image { c in
      let cols = [UIColor(red: 1, green: 0.7, blue: 0.38, alpha: 0.30).cgColor, UIColor(red: 1, green: 0.66, blue: 0.34, alpha: 0.10).cgColor, UIColor(red: 1, green: 0.62, blue: 0.3, alpha: 0).cgColor] as CFArray
      if let gr = CGGradient(colorsSpace: CGColorSpaceCreateDeviceRGB(), colors: cols, locations: [0, 0.4, 1]) { c.cgContext.drawRadialGradient(gr, startCenter: CGPoint(x: 64, y: 64), startRadius: 0, endCenter: CGPoint(x: 64, y: 64), endRadius: 64, options: []) } }
    return SKTexture(image: img) }()
  lazy var softTex: SKTexture = { let sz = CGSize(width: 128, height: 128); let img = UIGraphicsImageRenderer(size: sz).image { c in
      let cols = [UIColor(red: 1, green: 1, blue: 1, alpha: 0.5).cgColor, UIColor(red: 1, green: 1, blue: 1, alpha: 0.18).cgColor, UIColor(red: 1, green: 1, blue: 1, alpha: 0).cgColor] as CFArray
      if let gr = CGGradient(colorsSpace: CGColorSpaceCreateDeviceRGB(), colors: cols, locations: [0, 0.45, 1]) { c.cgContext.drawRadialGradient(gr, startCenter: CGPoint(x: 64, y: 64), startRadius: 0, endCenter: CGPoint(x: 64, y: 64), endRadius: 64, options: []) } }
    return SKTexture(image: img) }()
  let wxNode = SKNode()
  var wxKey = ""
  var walkX: CGFloat = 60, walkTX: CGFloat = 60, walkCap = 0, stepT = 0.0

  // ----- layout of the house on the screen
  var hx: CGFloat { return max(safeL, 16) + W * 0.07 }
  var hw: CGFloat { return W - hx - max(safeR, 16) - W * 0.07 }
  var fh: CGFloat { return (H - 50 - 64) / 3 }
  func fy(_ f: Int) -> CGFloat { return 64 + CGFloat(f) * fh }

  override func didMove(to view: SKView) {
    backgroundColor = hex("0b0c0f"); addChild(world); addChild(figs); addChild(ui); Sound.shared.on = !UserDefaults.standard.bool(forKey: "ashwinter_sound_off")
    let a = ProcessInfo.processInfo.arguments
    if a.contains("-bot-report") { let t = Game.botReport(); if let d = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first { try? t.write(to: d.appendingPathComponent("bot.txt"), atomically: true, encoding: .utf8) } }
    if a.contains("-auto-report") { let t = autoReport(); if let d = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first { try? t.write(to: d.appendingPathComponent("auto.txt"), atomically: true, encoding: .utf8) }; shotMode = true; return }
    if let i = a.firstIndex(of: "-shot"), i + 2 < a.count { shotMode = true; shot(a[i + 1], a[i + 2]); return }
    go(.title)
  }
  func shot(_ what: String, _ camp: String) {
    if what == "pick" { go(.pick); return }
    if what == "walk" || what == "fire" { let at: CGFloat = what == "fire" ? 1480 : 900; game = Game.fresh("storm"); walkX = at; walkTX = at; walkCap = 2; msg = WALK_CAPS[what == "fire" ? 2 : 1].1; msgT = 9; go(.walk); walkX = at; walkTX = at; layoutWalk(0); return }
    if what == "intro" { introCamp = camp; introT = 5; go(.intro); return }
    let g = Game.fresh(camp); game = g
    if ["rain", "snow", "storm", "fog"].contains(what) { g.s.weather = what; g.s.hour = 13; go(.home); return }
    if what != "home" { for _ in 0..<4 { g.botDay() } }
    g.s.hour = 13; if g.s.ended != "" { go(.end); return }
    if what == "scav" { if let p = g.places.first(where: { g.reachable($0.id) && $0.id != "relay" && $0.floors > 1 }) ?? g.places.first(where: { g.reachable($0.id) }), let i = g.alive.first { g.s.survivors[i].job = "scav"; g.s.survivors[i].dest = p.id; g.s.day = 9; startScav(i); if let sc = scav { sc.px = 420; sc.tx = 420; layoutScav(0) } }; return }
    if what == "raid" { g.s.day = 8; g.s.boards = [2, 1, 0]; let gs = Array(g.alive.prefix(2)); g.pendingRaid = (3, gs); shotMode = false; startRaid(); shotMode = true; if let r = raidS { r.raiders[0].delay = 0; r.raiders[0].x = -0.02; r.raiders[0].state = 1; r.raiders[1].delay = 0; r.raiders[1].x = 1.08; layoutRaid(0) }; return }
    switch what { case "plan": go(.plan); case "map": go(.map); case "dawn": go(.dawn); case "craft": go(.craft); case "end": g.s.ended = "win"; go(.end); default: go(.home) }
  }
  func relayout() { if mode != .title || !shotMode { go(mode) } }

  // ----- drawing helpers
  @discardableResult func text(_ s: String, _ x: CGFloat, _ y: CGFloat, _ sz: CGFloat, _ col: UIColor = INK, align: SKLabelHorizontalAlignmentMode = .center, font: String = FONT, width: CGFloat = 0, to parent: SKNode? = nil) -> SKLabelNode {
    let l = SKLabelNode(fontNamed: font); l.text = s; l.fontSize = sz; l.fontColor = col; l.horizontalAlignmentMode = align; l.verticalAlignmentMode = .center; l.position = CGPoint(x: x, y: y)
    if width > 0 { l.numberOfLines = 0; l.preferredMaxLayoutWidth = width; l.lineBreakMode = .byWordWrapping }
    (parent ?? ui).addChild(l); return l
  }
  @discardableResult func box(_ x: CGFloat, _ y: CGFloat, _ w: CGFloat, _ h: CGFloat, fill: UIColor, stroke: UIColor? = nil, r: CGFloat = 0, to parent: SKNode? = nil) -> SKShapeNode {
    let n = SKShapeNode(rect: CGRect(x: x, y: y, width: w, height: h), cornerRadius: r); n.fillColor = fill; n.strokeColor = stroke ?? .clear; n.lineWidth = stroke == nil ? 0 : 1.5; (parent ?? ui).addChild(n); return n
  }
  func button(_ x: CGFloat, _ y: CGFloat, _ w: CGFloat, _ h: CGFloat, _ title: String, primary: Bool = false, on: Bool = false, size sz: CGFloat = 15, _ act: @escaping () -> Void) {
    box(x, y, w, h, fill: on ? hex("3a5a40") : (primary ? hex("2f4a34") : hex("24272b")), stroke: on ? GREEN : LINE, r: 7)
    text(title, x + w / 2, y + h / 2, sz, primary || on ? hex("dff0d8") : INK)
    taps.append((CGRect(x: x - 4, y: y - 4, width: w + 8, height: h + 8), act))
  }
  func gradient(_ top: String, _ bottom: String, to parent: SKNode) { let n = 14; for i in 0..<n { let u = CGFloat(i) / CGFloat(n - 1); let a = hex(bottom), b = hex(top); var r1: CGFloat = 0, g1: CGFloat = 0, b1: CGFloat = 0, r2: CGFloat = 0, g2: CGFloat = 0, b2: CGFloat = 0, al: CGFloat = 0; a.getRed(&r1, green: &g1, blue: &b1, alpha: &al); b.getRed(&r2, green: &g2, blue: &b2, alpha: &al)
      box(0, H * CGFloat(i) / CGFloat(n), W, H / CGFloat(n) + 1, fill: UIColor(red: r1 + (r2 - r1) * u, green: g1 + (g2 - g1) * u, blue: b1 + (b2 - b1) * u, alpha: 1), to: parent) } }
  func skyline(_ base: CGFloat, seed: Int, to parent: SKNode) { var x: CGFloat = -6; var k = seed; while x < W { let bw = 14 + CGFloat(seeded(k)) * 30, bh = H * (0.08 + CGFloat(seeded(k + 500)) * 0.26); box(x, base, bw, bh, fill: hex("08080a"), to: parent); x += bw + 2; k += 1 } }
  func panel(_ title: String, _ sub: String = "") -> CGRect {
    box(0, 0, W, H, fill: UIColor(white: 0, alpha: 0.62)); let x = max(safeL, 14) + 6, w = W - x - max(safeR, 14) - 6, y: CGFloat = max(safeB, 8) + 4, h = H - y - 8
    box(x, y, w, h, fill: PANEL, stroke: LINE, r: 10); text(title, x + w / 2, y + h - 22, 20, INK, font: FONTB); if sub != "" { text(sub, x + 16, y + h - 22, 12, DIM, align: .left, font: FONTR) }
    return CGRect(x: x, y: y, width: w, height: h - 42)
  }
  func say(_ t: String) { msg = t; msgT = 3.2; hudT = 1 }
  func time12(_ h: Double) -> String { let hh = Int(h) % 24, m = Int((h - floor(h)) * 60) / 10 * 10; let h12 = hh % 12 == 0 ? 12 : hh % 12; return "\(h12):" + (m < 10 ? "0\(m)" : "\(m)") + (hh < 12 ? " AM" : " PM") }

  func go(_ m: Mode) {
    mode = m; ui.removeAllChildren(); taps.removeAll()
    switch m {
    case .title: world.removeAllChildren(); figs.removeAllChildren(); drawTitle()
    case .pick: world.removeAllChildren(); figs.removeAllChildren(); drawPick()
    case .intro: world.removeAllChildren(); figs.removeAllChildren(); drawIntro()
    case .home: drawWorld(); drawHud()
    case .craft: drawWorld(); drawHud(); drawCraft()
    case .plan: drawWorld(); drawPlan()
    case .map: drawWorld(); drawMap()
    case .dawn: drawWorld(); drawDawn()
    case .end: world.removeAllChildren(); figs.removeAllChildren(); drawEnd()
    case .scav: drawScav()
    case .raid: drawRaid()
    case .event: drawWorld(); drawEvent()
    case .walk: drawWalk()
    case .wardrobe: drawWorld(); drawHud(); drawWardrobe()
    case .pause: drawWorld(); drawPause()
    case .help: if game != nil { drawWorld() }; drawHelp()
    }
  }

  // ----- title and the five campaigns
  func drawTitle() {
    gradient("0b0e16", "3a2a26", to: world); skyline(H * 0.14, seed: 3, to: world); box(0, 0, W, H * 0.14, fill: hex("060607"), to: world)
    for i in 0..<40 { let d = SKShapeNode(circleOfRadius: 1.2); d.fillColor = hex("c8c2b8", 0.7); d.strokeColor = .clear; let x = CGFloat(seeded(i * 7)) * W; d.position = CGPoint(x: x, y: H + 10); world.addChild(d)
      let dur = 7 + seeded(i) * 8; d.run(.sequence([.wait(forDuration: seeded(i + 90) * dur), .repeatForever(.sequence([.move(to: CGPoint(x: x - 30, y: -10), duration: dur), .move(to: CGPoint(x: x, y: H + 10), duration: 0)]))])) }
    text("ASHWINTER", W / 2, H * 0.66, min(72, W / 9), INK, font: FONTB); text("five ways the world ends", W / 2, H * 0.66 - min(46, W / 15), 16, DIM, font: FONTR)
    let bw: CGFloat = 190, by = H * 0.24
    if let g = Game.load() { button(W / 2 - bw - 8, by, bw, 46, "CONTINUE · DAY \(g.s.day)", primary: true) { self.game = g; self.sel = g.alive.first ?? 0; self.go(.home) }; button(W / 2 + 8, by, bw, 46, "NEW GAME") { self.go(.pick) } }
    else { button(W / 2 - bw / 2, by, bw, 46, "NEW GAME", primary: true) { self.go(.pick) } }
    button(max(safeL, 12) + 4, 10, 110, 30, Sound.shared.on ? "SOUND ON" : "SOUND OFF", on: Sound.shared.on, size: 12) { Sound.shared.on.toggle(); UserDefaults.standard.set(!Sound.shared.on, forKey: "ashwinter_sound_off"); self.go(.title) }
    button(max(safeL, 12) + 122, 10, 120, 30, "HOW TO PLAY", size: 12) { self.helpBack = .title; self.go(.help) }
    text("build " + (Bundle.main.infoDictionary?["CFBundleVersion"] as? String ?? "?"), W - max(safeR, 12) - 6, 14, 10, DIM, align: .right, font: FONTR)
  }
  func drawPick() {
    box(0, 0, W, H, fill: hex("07080b"), to: world)
    let x0 = max(safeL, 12) + 4, tw = W - x0 - max(safeR, 12) - 4, gap: CGFloat = 8, n = CGFloat(CAMPAIGNS.count), cw = (tw - gap * (n - 1)) / n, ch = H - 70, y0: CGFloat = max(safeB, 10) + 4
    text("CHOOSE HOW IT ENDS", W / 2, H - 24, 20, INK, font: FONTB)
    button(x0, H - 40, 70, 30, "Back", size: 13) { self.go(.title) }
    for (i, c) in CAMPAIGNS.enumerated() { let x = x0 + CGFloat(i) * (cw + gap), ah = ch * 0.31, sky = CAMP_SKY[c.id] ?? ("202020", "404040")
      box(x, y0, cw, ch, fill: hex("1b1d21"), stroke: LINE, r: 9)
      box(x + 3, y0 + ch - ah - 3, cw - 6, ah, fill: hex(sky.1)); box(x + 3, y0 + ch - ah * 0.55 - 3, cw - 6, ah * 0.55, fill: hex(sky.0))
      let sun = SKShapeNode(circleOfRadius: c.id == "heat" ? 16 : 5); sun.fillColor = hex(["heat": "fff0c8", "impact": "ffd9a0", "outbreak": "96dc78", "storm": "5affaa"][c.id] ?? "d8a070"); sun.strokeColor = .clear; sun.position = CGPoint(x: x + cw * 0.62, y: y0 + ch - ah * 0.5); ui.addChild(sun)
      box(x + 3, y0 + ch - ah - 3, cw - 6, 8, fill: hex("0b0b0e"))
      text("\(i + 1)", x + 14, y0 + ch - 16, 14, .white, font: FONTB)
      var ty = y0 + ch - ah - 22; text(c.name, x + cw / 2, ty, min(17, cw / 8.2), INK, font: FONTB); ty -= 26
      let l = text(c.sub + "\n\n" + c.l1 + "\n" + c.l2, x + cw / 2, ty, 11.5, hex("b9b4a8"), font: FONTR, width: cw - 14); l.verticalAlignmentMode = .top
      for k in 0..<5 { let d = SKShapeNode(circleOfRadius: 3.5); d.fillColor = k <= i ? RED : hex("33353a"); d.strokeColor = .clear; d.position = CGPoint(x: x + cw / 2 - 28 + CGFloat(k) * 14, y: y0 + 48); ui.addChild(d) }
      box(x + 10, y0 + 10, cw - 20, 26, fill: hex("2f4a34"), r: 6); text("PLAY", x + cw / 2, y0 + 23, 13, hex("cfe8c8"), font: FONTB)
      taps.append((CGRect(x: x, y: y0, width: cw, height: ch), { self.introCamp = c.id; self.introT = 0; self.go(.intro) })) }
  }
  var capLabel: SKLabelNode?, nameLabel: SKLabelNode?, subLabel: SKLabelNode?
  func drawIntro() {
    let sky = CAMP_SKY[introCamp] ?? ("101010", "303030"); gradient(sky.0, sky.1, to: world); self.sky(introCamp, to: world); skyline(H * 0.16, seed: 11, to: world); box(0, 0, W, H * 0.16, fill: hex("050506"), to: world); box(0, 0, W, H, fill: UIColor(white: 0, alpha: 0.28), to: world)
    capLabel = text("", W / 2, H * 0.56, min(24, W / 30), INK, width: W * 0.74); let c = campaign(introCamp)
    nameLabel = text(c.name, W / 2, H * 0.58, min(56, W / 11), INK, font: FONTB); subLabel = text(c.sub.lowercased(), W / 2, H * 0.58 - 44, 15, DIM, font: FONTR); nameLabel?.alpha = 0; subLabel?.alpha = 0
    box(0, H - H * 0.07, W, H * 0.07, fill: .black); box(0, 0, W, H * 0.07, fill: .black); text("tap to skip", W - max(safeR, 12) - 8, 14, 11, UIColor(white: 1, alpha: 0.4), align: .right, font: FONTR)
    taps.append((CGRect(x: 0, y: 0, width: W, height: H), { self.begin(self.introCamp) }))
  }
  func begin(_ camp: String) { Game.clear(); let g = Game.fresh(camp); game = g; sel = 0; fast = false; note = campaign(camp).brief; if camp == "storm" && !shotMode { startWalk() } else { go(.home) } }

  // ----- the house
  func skyColors() -> (String, String) { guard let g = game else { return ("101418", "202830") }; let h = g.s.hour, day = h > 7 && h < 18
    switch g.s.camp { case "heat": return day ? ("f0c070", "d07a3c") : ("5a3020", "8a4428"); case "impact": return g.impPhase == 1 ? ("3a1410", "a8401c") : (g.impPhase == 2 ? ("3a3028", "6a5440") : ("0a0a0e", "1a1a20")); case "outbreak": return day ? ("5a6a5c", "8a9684") : ("121a16", "22302a"); case "storm": return day ? ("5a7a9a", "9ab0c0") : ("070b1c", "14263a"); default: return day ? ("4a4844", "7a726a") : ("14100f", "2a1e1a") } }
  func drawWorld() {
    world.removeAllChildren(); figs.removeAllChildren(); guard let g = game else { return }
    let sky = skyColors(); gradient(sky.0, sky.1, to: world); skyline(fy(1), seed: 21, to: world)
    box(0, 0, W, fy(1), fill: hex("15120f"), to: world)
    if g.s.camp == "ash" || g.impPhase == 3 { box(0, fy(1) - 3, W, 5, fill: hex("c8ccd2", 0.7), to: world) }
    weather(to: world)
    for f in 0..<3 { box(hx, fy(f), hw, fh, fill: hex(["2a2826", "3c3833", "38353a"][f]), stroke: hex("0c0c0d"), to: world); box(hx, fy(f), hw, 5, fill: hex("1a1816"), to: world); for d in [0.5, 0.56] { box(hx + hw * CGFloat(d), fy(f), 2, fh * 0.2, fill: hex("1c1a18"), to: world) } }
    let roof = SKShapeNode(); let p = CGMutablePath(); p.move(to: CGPoint(x: hx - 14, y: fy(3))); p.addLine(to: CGPoint(x: hx + hw / 2, y: fy(3) + 26)); p.addLine(to: CGPoint(x: hx + hw + 14, y: fy(3))); p.closeSubpath(); roof.path = p; roof.fillColor = hex("1c1716"); roof.strokeColor = .clear; world.addChild(roof)
    for f in 0..<2 { let lx = hx + hw * 0.53; box(lx - 9, fy(f) + 5, 2, fh, fill: hex("7a6a50"), to: world); box(lx + 7, fy(f) + 5, 2, fh, fill: hex("7a6a50"), to: world); var y = fy(f) + 14; while y < fy(f + 1) { box(lx - 9, y, 18, 2, fill: hex("7a6a50"), to: world); y += 13 } }
    for sp in SPOTS { let x = hx + hw * sp.x, y = fy(sp.floor) + 5
      let built = !["stove", "bed", "radio"].contains(sp.kind) || g.s.built.contains(sp.kind)
      if sp.kind.hasPrefix("board") { let b = Int(String(sp.kind.last!)) ?? 0, lv = g.s.boards[b]; box(x - sp.w / 2, y + (sp.id == "door" ? 0 : 22), sp.w, sp.h, fill: hex(sp.col), stroke: hex("161412"), to: world); for k in 0..<lv { box(x - sp.w / 2 - 5, y + 12 + CGFloat(k) * 17 + (sp.id == "door" ? 0 : 18), sp.w + 10, 6, fill: hex("8a6a44"), stroke: hex("3a2a18"), to: world) } }
      else { let n = box(x - sp.w / 2, y, sp.w, sp.h, fill: built ? hex(sp.col) : .clear, stroke: built ? hex("161412") : hex("6a6a6a", 0.5), r: 3, to: world); if !built { n.lineWidth = 1 }
        if sp.kind == "stove" && built && g.s.fire > 0 { box(x - 8, y + 8, 16, 12, fill: hex("ff9a3c"), r: 2, to: world) }
        if sp.kind == "search" && !(g.s.house[sp.id] ?? []).isEmpty { let d = SKShapeNode(circleOfRadius: 4); d.fillColor = GOLD; d.strokeColor = .clear; d.position = CGPoint(x: x, y: y + sp.h + 22); world.addChild(d); d.run(.repeatForever(.sequence([.fadeAlpha(to: 0.35, duration: 0.8), .fadeAlpha(to: 1, duration: 0.8)]))) } }
      text(sp.name, x, y + sp.h + (sp.kind.hasPrefix("board") && sp.id != "door" ? 30 : 8), 9.5, hex("b0aa9c", built ? 0.85 : 0.45), font: FONTR, to: world)
      taps.append((CGRect(x: x - max(26, sp.w / 2 + 8), y: fy(sp.floor), width: max(52, sp.w + 16), height: fh - 6), { self.useSpot(sp) })) }
    for f in 0..<3 { for wx in [0.27, 0.9] where !(f == 0 && wx > 0.5) { let px = hx + hw * CGFloat(wx); box(px - 14, fy(f) + fh * 0.5, 28, fh * 0.26, fill: hex("11161c"), stroke: hex("0c0c0d"), to: world); box(px - 1, fy(f) + fh * 0.5, 2, fh * 0.26, fill: hex("0c0c0d"), to: world) }
      box(hx, fy(f) + fh * 0.36, hw, 2, fill: UIColor(white: 0, alpha: 0.18), to: world) }
    if g.s.hour < 7 || g.s.hour > 17.5 || mode == .raid { for (f, cx) in [(1, 0.46), (2, 0.5), (0, 0.5)] { let px = hx + hw * CGFloat(cx), py = fy(f) + 30; box(px - 1.5, py - 12, 3, 12, fill: hex("e8e0c8"), to: world)
        let fl = SKShapeNode(ellipseOf: CGSize(width: 5, height: 9)); fl.fillColor = hex("ffc060"); fl.strokeColor = .clear; fl.position = CGPoint(x: px, y: py + 4); world.addChild(fl); fl.run(.repeatForever(.sequence([.scaleY(to: 0.8, duration: 0.13), .scaleY(to: 1.15, duration: 0.19), .scaleY(to: 0.95, duration: 0.11)])))
        let gl = SKSpriteNode(texture: glowTex); gl.size = CGSize(width: fh * 2.2, height: fh * 2.2); gl.blendMode = .add; gl.position = CGPoint(x: px, y: py + 4); world.addChild(gl); gl.run(.repeatForever(.sequence([.fadeAlpha(to: 0.75, duration: 0.3), .fadeAlpha(to: 1, duration: 0.42)]))) } }
    if g.s.built.contains("collector") { box(hx + hw + 4, fy(1), 16, 22, fill: hex("4a5a66"), stroke: hex("1a1a1a"), to: world) }
    for i in g.s.survivors.indices where g.s.survivors[i].alive { figs.addChild(figure(i)) }
    placeFigures(0)
  }
  func dress(_ n: SKNode, _ coat: UIColor, _ hair: UIColor, _ k: Int) {   // arms, hair, a collar and a worn hem: enough to tell people apart
    for sd in [-1, 1] { let arm = SKShapeNode(rect: CGRect(x: -2, y: -17, width: 4, height: 17), cornerRadius: 2); arm.fillColor = coat; arm.strokeColor = hex("14120f"); arm.lineWidth = 0.8; arm.position = CGPoint(x: CGFloat(sd) * 9.5, y: 41); arm.zRotation = CGFloat(sd) * 0.08; arm.name = sd < 0 ? "armL" : "armR"; n.addChild(arm)
      let hand = SKShapeNode(circleOfRadius: 2.2); hand.fillColor = hex("c9a07a"); hand.strokeColor = .clear; hand.position = CGPoint(x: 0, y: -18); arm.addChild(hand) }
    let hr = SKShapeNode(); let p = CGMutablePath(); p.addArc(center: CGPoint(x: 0, y: 51), radius: 7.6, startAngle: 0.15, endAngle: CGFloat.pi - 0.15, clockwise: false); p.closeSubpath(); hr.path = p; hr.fillColor = hair; hr.strokeColor = .clear; n.addChild(hr)
    if k % 3 == 1 { let bun = SKShapeNode(circleOfRadius: 3.4); bun.fillColor = hair; bun.strokeColor = .clear; bun.position = CGPoint(x: -5, y: 57); n.addChild(bun) }
    if k % 3 == 0 { let beard = SKShapeNode(rect: CGRect(x: -4.5, y: 43, width: 9, height: 4), cornerRadius: 2); beard.fillColor = hair; beard.strokeColor = .clear; n.addChild(beard) }
    let hem = SKShapeNode(rect: CGRect(x: -8, y: 19, width: 16, height: 3)); hem.fillColor = UIColor(white: 0, alpha: 0.25); hem.strokeColor = .clear; n.addChild(hem)
    for e in [-2.6, 2.6] { let eye = SKShapeNode(circleOfRadius: 0.9); eye.fillColor = hex("1a1410"); eye.strokeColor = .clear; eye.position = CGPoint(x: e, y: 50.5); n.addChild(eye) } }
  func figure(_ i: Int) -> SKNode { guard let g = game else { return SKNode() }; let v = g.s.survivors[i], n = SKNode(); n.name = "f\(i)"
    let ring = SKShapeNode(ellipseOf: CGSize(width: 30, height: 9)); ring.name = "ring"; ring.strokeColor = GOLD; ring.fillColor = .clear; ring.lineWidth = 1.5; ring.position = CGPoint(x: 0, y: 1); n.addChild(ring)
    for s in [-1, 1] { let leg = SKShapeNode(rect: CGRect(x: -2.5, y: -20, width: 5, height: 20), cornerRadius: 2); leg.fillColor = hex("2e2e36"); leg.strokeColor = .clear; leg.position = CGPoint(x: CGFloat(s) * 3.5, y: 21); leg.name = s < 0 ? "legL" : "legR"; n.addChild(leg) }
    let body = SKShapeNode(rect: CGRect(x: -8, y: 19, width: 16, height: 24), cornerRadius: 5); body.fillColor = hex(v.coat); body.strokeColor = hex("14120f"); body.lineWidth = 1; n.addChild(body)
    let head = SKShapeNode(circleOfRadius: 7); head.fillColor = hex(["c9a07a", "a3744f", "e0b89a", "f0cdb0", "b98a66", "8a5e44"][i % 6]); head.strokeColor = hex("14120f"); head.lineWidth = 1; head.position = CGPoint(x: 0, y: 50); n.addChild(head)
    let gr = v.gear ?? []; if gr.contains("parka") { body.fillColor = hex("5a6a4a") } else if gr.contains("fancycoat") { body.fillColor = hex("6a2a34") }
    dress(n, body.fillColor, hex(["3a2a1e", "1a1410", "6b4a2a", "c9a060", "2a2a2a", "4a3424"][i % 6]), i)
    if gr.contains("vest") { let vs = SKShapeNode(rect: CGRect(x: -7, y: 24, width: 14, height: 15), cornerRadius: 2); vs.fillColor = hex("22262a"); vs.strokeColor = hex("0c0c0c"); vs.lineWidth = 0.8; n.addChild(vs) }
    if gr.contains("helmet") || gr.contains("woolhat") { let ht = SKShapeNode(); let p = CGMutablePath(); p.addArc(center: CGPoint(x: 0, y: 51), radius: 8.4, startAngle: 0, endAngle: CGFloat.pi, clockwise: false); p.closeSubpath(); ht.path = p; ht.fillColor = hex(gr.contains("helmet") ? "4a5240" : "7a3a2a"); ht.strokeColor = hex("14120f"); ht.lineWidth = 0.8; n.addChild(ht) }
    if gr.contains("gasmask") { let mk = SKShapeNode(rect: CGRect(x: -4.5, y: 43.5, width: 9, height: 6), cornerRadius: 2.5); mk.fillColor = hex("2a2c2a"); mk.strokeColor = hex("0c0c0c"); mk.lineWidth = 0.8; n.addChild(mk) }
    if gr.contains("boots") { for sx in [-3.5, 3.5] { let bt = SKShapeNode(rect: CGRect(x: sx - 3.5, y: 0, width: 7, height: 5), cornerRadius: 1.5); bt.fillColor = hex("3a2a1c"); bt.strokeColor = .clear; n.addChild(bt) } }
    let nm = SKLabelNode(fontNamed: FONT); nm.name = "name"; nm.fontSize = 10; nm.fontColor = INK; nm.position = CGPoint(x: 0, y: 62); nm.text = v.name; n.addChild(nm)
    let bar = SKShapeNode(rect: CGRect(x: -14, y: 74, width: 28, height: 3)); bar.name = "bar"; bar.fillColor = GOLD; bar.strokeColor = .clear; bar.isHidden = true; n.addChild(bar)
    return n }
  func placeFigures(_ t: Double) { guard let g = game else { return }
    for i in g.s.survivors.indices where g.s.survivors[i].alive { guard let n = figs.childNode(withName: "f\(i)") else { continue }; let v = g.s.survivors[i]
      n.position = CGPoint(x: hx + hw * CGFloat(v.x), y: fy(v.floor) + 5); let moving = abs(v.x - v.tx) > 0.004 || v.floor != v.tfloor, sw = moving ? CGFloat(sin(t * 11)) * 0.5 : 0
      n.childNode(withName: "legL")?.zRotation = sw; n.childNode(withName: "legR")?.zRotation = -sw; n.childNode(withName: "armL")?.zRotation = -sw * 0.8 - 0.08; n.childNode(withName: "armR")?.zRotation = sw * 0.8 + 0.08; n.childNode(withName: "ring")?.isHidden = i != sel || mode != .home
      if let b = n.childNode(withName: "bar") { b.isHidden = v.busy <= 0; b.xScale = CGFloat(max(0.05, min(1, v.busy / 2))) }
      if let l = n.childNode(withName: "name") as? SKLabelNode { l.text = v.busy > 0 ? v.doing : v.name } } }
  func useSpot(_ sp: Spot) { guard mode == .home, let g = game, g.s.survivors.indices.contains(sel), g.s.survivors[sel].alive else { return }
    if g.s.survivors[sel].busy > 0 { say(g.s.survivors[sel].name + " is busy"); return }
    g.s.survivors[sel].tx = Double(min(0.96, max(0.04, sp.x + (sp.x < 0.5 ? 0.035 : -0.035)))); g.s.survivors[sel].tfloor = sp.floor; g.s.survivors[sel].spot = sp.id }
  func arrive(_ i: Int) { guard let g = game else { return }; let id = g.s.survivors[i].spot; g.s.survivors[i].spot = ""; guard let sp = SPOTS.first(where: { $0.id == id }) else { return }; let nm = g.s.survivors[i].name
    func work(_ h: Double, _ d: String) { g.s.survivors[i].busy = h * (g.s.survivors[i].trait == "handy" ? 0.8 : 1); g.s.survivors[i].doing = d; g.s.survivors[i].spot = "!" + id }
    switch sp.kind {
    case "search": if (g.s.house[id] ?? []).isEmpty { if id == "wardrobe" { sel = i; go(.wardrobe) } else { say("Nothing left there") } } else { work(1, "Searching") }
    case "bench": sel = i; go(.craft)
    case "stove": if !g.s.built.contains("stove") { say("No stove yet · build one at the workbench") } else if g.has("canned") && g.has("water") { work(1, "Cooking") } else if (g.s.inv["wood"] ?? 0) >= 2 { g.add("wood", -2); g.s.fire = min(18, g.s.fire + 6 + (g.s.flags["need_flue"] == 2 ? 2 : 0)); say("Fire fed · 2 wood"); drawWorldKeepTaps() } else { say("Nothing to cook, nothing to burn") }
    case "bed": work(2, "Resting")
    case "radio": if !g.s.built.contains("radio") { say("No radio yet · build one at the workbench") } else if g.s.flags["radio\(g.s.day)"] != nil { say("Only static now · try tomorrow") } else if g.s.signal >= SIGNAL_MAX { say("The relay station is on the map") } else { work(1, "Listening") }
    default: let b = Int(String(sp.kind.last!)) ?? 0; if g.s.boards[b] >= 3 { say("Boarded as far as it will go") } else if (g.s.inv["wood"] ?? 0) < 2 { say("Boards need 2 wood") } else { g.add("wood", -2); work(1.5, "Boarding") }
    }
    _ = nm }
  func finish(_ i: Int) { guard let g = game else { return }; let id = String(g.s.survivors[i].spot.dropFirst()); g.s.survivors[i].spot = ""; g.s.survivors[i].doing = ""; let nm = g.s.survivors[i].name
    if id.hasPrefix("make:") { let rid = String(id.dropFirst(5)); if let r = RECIPES.first(where: { $0.id == rid }) { if r.build { g.s.built.append(r.id) } else { g.add(r.id) }; say(nm + " made: " + r.name.lowercased()) }; drawWorldKeepTaps(); return }
    guard let sp = SPOTS.first(where: { $0.id == id }) else { return }
    switch sp.kind {
    case "search": let got = g.s.house[id] ?? []; g.s.house[id] = nil; for k in got { g.add(k) }; Sound.shared.found(); say("Found: " + got.map { (ITEM_NAMES[$0] ?? $0).lowercased() }.joined(separator: ", "))
    case "stove": g.add("canned", -1); g.add("water", -1); g.add("meal", g.s.survivors[i].quirk == "cook" ? 3 : 2); say(nm + " cooked a meal")
    case "bed": g.s.survivors[i].fatigue = clamp(g.s.survivors[i].fatigue + (g.s.built.contains("bed") ? 34 : 18), 0, 100); say(nm + " rested" + (g.s.built.contains("bed") ? "" : " on the floor"))
    case "radio": g.s.flags["radio\(g.s.day)"] = 1; g.s.signal = min(SIGNAL_MAX, g.s.signal + (g.s.flags["need_batteries"] == 2 ? 2 : 1)); for k in g.alive { g.s.survivors[k].morale = clamp(g.s.survivors[k].morale + 4, 0, 100) }; say(["", "Radio: a voice, too faint to follow", "Radio: someone is reading out names", "Radio: \"…a relay station, taking people in…\"", "Radio: \"Come at night. Knock three times.\"", "Radio: a bearing. The relay station is on the map"][min(5, g.s.signal)])
    default: let b = Int(String(sp.kind.last!)) ?? 0; g.s.boards[b] = min(3, g.s.boards[b] + 1); say(sp.name + " boarded")
    }
    drawWorldKeepTaps() }
  // ----- the weather, outside the house. It is kept between redraws so the rain does not start again every time the house is drawn
  func weather(to parent: SKNode) { guard let g = game else { return }
    let wx = g.s.weather, key = g.s.camp + wx + "\(Int(W))"
    wxNode.removeFromParent(); parent.addChild(wxNode); if key == wxKey { return }
    wxKey = key; wxNode.removeAllChildren()
    if wx == "rain" { streaks(46, 0.85) }
    else if wx == "snow" { flakes(54, 8, 24) }
    else if wx == "storm" { flakes(110, 3.2, 150) }
    else if wx == "fog" { for i in 0..<4 { let f = SKSpriteNode(texture: softTex); f.size = CGSize(width: W * 0.9, height: H * 0.36); f.alpha = 0.3
        let fx = W * (0.2 + 0.25 * CGFloat(i)), lift = H * 0.08 * CGFloat(i % 2); f.position = CGPoint(x: fx, y: fy(1) + H * 0.06 + lift); wxNode.addChild(f)
        let dx = W * 0.16, d = 9 + Double(i) * 2; f.run(.repeatForever(.sequence([.moveBy(x: dx, y: 0, duration: d), .moveBy(x: -dx, y: 0, duration: d)]))) } }
    else if wx == "smoke" { box(0, 0, W, H, fill: hex("40302a", 0.28), to: wxNode) }
    else if wx == "haze" { box(0, 0, W, H, fill: hex("f0c070", 0.14), to: wxNode) }
  }
  func streaks(_ n: Int, _ dur: Double) { let ground = fy(1) - 4
    for i in 0..<n { let s = SKShapeNode(rect: CGRect(x: 0, y: 0, width: 1.2, height: 16)); s.fillColor = hex("a8c0d8", 0.42); s.strokeColor = .clear; s.zRotation = -0.18
      let x = CGFloat(seeded(i * 11 + 5)) * (W + 60); let d = dur * (0.8 + seeded(i + 200) * 0.5); s.position = CGPoint(x: x, y: H + 20); wxNode.addChild(s)
      let fall = SKAction.sequence([.move(to: CGPoint(x: x - 60, y: ground), duration: d), .move(to: CGPoint(x: x, y: H + 20), duration: 0)])
      s.run(.sequence([.wait(forDuration: seeded(i + 300) * d), .repeatForever(fall)])) } }
  func flakes(_ n: Int, _ dur: Double, _ drift: CGFloat) { let ground = fy(1) - 2
    for i in 0..<n { let s = SKShapeNode(circleOfRadius: 1.1 + CGFloat(seeded(i + 40)) * 1.1); s.fillColor = hex("dcdad4", 0.75); s.strokeColor = .clear
      let x = CGFloat(seeded(i * 13 + 7)) * (W + drift); let d = dur * (0.7 + seeded(i + 500) * 0.7); s.position = CGPoint(x: x, y: H + 10); wxNode.addChild(s)
      let fall = SKAction.sequence([.move(to: CGPoint(x: x - drift, y: ground), duration: d), .move(to: CGPoint(x: x, y: H + 10), duration: 0)])
      s.run(.sequence([.wait(forDuration: seeded(i + 600) * d), .repeatForever(fall)])) } }
  func drawWorldKeepTaps() { if mode == .home { go(.home) } }

  func drawHud() { guard let g = game else { return }; let s = g.s, L = max(safeL, 12) + 4, R = W - max(safeR, 12) - 4
    box(0, H - 42, W, 42, fill: UIColor(white: 0, alpha: 0.55))
    text("DAY \(s.day)", L, H - 21, 19, INK, align: .left, font: FONTB); text(time12(s.hour), L + 82, H - 21, 15, GOLD, align: .left)
    let t = Int(g.indoorTemp(s.hour).rounded()); text("\(t)° indoors · " + s.weather + " · " + g.townName, L + 164, H - 21, 13, t < 6 || t > 34 ? RED : hex("c8c2b6"), align: .left, font: FONTR)
    button(R - 78, H - 37, 78, 30, "NIGHT", primary: true, size: 13) { self.go(.plan) }
    button(R - 78 - 62, H - 37, 54, 30, fast ? "FAST" : "x1", on: fast, size: 13) { self.fast.toggle(); self.go(.home) }
    button(R - 78 - 62 - 46, H - 37, 38, 30, "II", size: 13) { self.go(.pause) }
    box(0, 0, W, 58, fill: UIColor(white: 0, alpha: 0.6))
    var x = L
    for i in s.survivors.indices where s.survivors[i].alive { let v = s.survivors[i], w: CGFloat = 92
      box(x, 5, w, 48, fill: hex("202327"), stroke: i == sel ? GOLD : LINE, r: 7); text(v.name, x + 8, 42, 13, INK, align: .left); let st = g.status(v); var stc = RED; if st == "fine" { stc = GREEN } else if ["tired", "hungry", "low", "hurt"].contains(st) { stc = GOLD }; text(st, x + w - 8, 42, 10.5, stc, align: .right, font: FONTR)
      for (k, val) in [v.health, v.hunger, v.fatigue].enumerated() { box(x + 8, 27 - CGFloat(k) * 8, w - 16, 4, fill: hex("101113")); box(x + 8, 27 - CGFloat(k) * 8, (w - 16) * CGFloat(val / 100), 4, fill: [hex("d8644e"), hex("e0b860"), hex("6a9ad0")][k]) }
      taps.append((CGRect(x: x, y: 0, width: w, height: 58), { self.sel = i; self.go(.home) })); x += w + 6 }
    button(x + 2, 9, 50, 40, "EAT", size: 13) { if let g = self.game, g.s.survivors.indices.contains(self.sel) { self.say(g.eat(self.sel)); self.go(.home) } }
    if g.has("bandage") { button(x + 58, 9, 58, 40, "TREAT", size: 13) { if let g = self.game { if g.s.survivors[self.sel].health > 90 { self.say("No need") } else { g.add("bandage", -1); g.s.survivors[self.sel].health = clamp(g.s.survivors[self.sel].health + 25, 0, 100); self.say("Bandaged") }; self.go(.home) } } }
    var inv = "food \(g.food)"; for k in ["water", "wood", "scrap", "parts", "meds"] { inv += "   " + k + " \(s.inv[k] ?? 0)" }
    text(inv, R, 40, 13, INK, align: .right); var tl: [String] = []; for k in s.inv.keys.sorted() where !["canned", "raw", "meal", "water", "wood", "scrap", "parts", "meds"].contains(k) { let q = s.inv[k] ?? 0, nm = (ITEM_NAMES[k] ?? k).lowercased(); tl.append(q > 1 ? nm + " \(q)" : nm) }; let tools = tl.joined(separator: " · ")
    text(tools, R, 20, 11, DIM, align: .right, font: FONTR)
    if msgT > 0 { let l = text(msg, W / 2, H - 62, 14, INK); let bw = l.frame.width + 26; let b = box(W / 2 - bw / 2, H - 76, bw, 28, fill: UIColor(white: 0, alpha: 0.75), r: 8); b.zPosition = 1; l.zPosition = 2 }
    if note != "" { let w = min(W * 0.62, 460), nx = W / 2 - w / 2; box(nx, H / 2 - 58, w, 126, fill: hex("d8d0b8"), stroke: hex("6a6250"), r: 4); text(g.townName.uppercased(), nx + 14, H / 2 + 52, 11, hex("5a5446"), align: .left); text(note, W / 2, H / 2 + 4, 14, hex("2a2620"), font: FONTR, width: w - 28); text("tap to go on", nx + w - 12, H / 2 - 48, 10, hex("5a5446"), align: .right, font: FONTR)
      taps.append((CGRect(x: 0, y: 0, width: W, height: H), { self.note = ""; self.go(.home) })) }
  }
  func drawCraft() { guard let g = game else { return }; let r = panel("WORKBENCH", g.s.survivors[sel].name), cols = 3, cw = (r.width - 32) / CGFloat(cols), rh: CGFloat = min(46, (r.height - 50) / 4)
    for (k, rc) in RECIPES.enumerated() { let cx = r.minX + 12 + CGFloat(k % cols) * (cw + 4), cy = r.maxY - 8 - CGFloat(k / cols + 1) * (rh + 5), have = rc.build ? g.s.built.contains(rc.id) : g.has(rc.id), ok = g.can(rc.cost) && !have
      box(cx, cy, cw, rh, fill: hex(ok ? "26302a" : "1e2023"), stroke: ok ? GREEN : LINE, r: 6); text(rc.name, cx + 10, cy + rh / 2 + 8, 14, have ? DIM : INK, align: .left)
      var cs: [String] = []; for ck in rc.cost.keys.sorted() { cs.append("\(rc.cost[ck] ?? 0) " + ck) }; text(have ? "have it" : cs.joined(separator: " · "), cx + 10, cy + rh / 2 - 9, 11, ok ? GREEN : DIM, align: .left, font: FONTR)
      if ok { taps.append((CGRect(x: cx, y: cy, width: cw, height: rh), { g.pay(rc.cost); g.s.survivors[self.sel].busy = rc.hours; g.s.survivors[self.sel].doing = "Building"; g.s.survivors[self.sel].spot = "!make:" + rc.id; self.go(.home) })) } }
    button(r.midX - 60, r.minY + 8, 120, 34, "Close") { self.go(.home) }
  }
  func drawWardrobe() { guard let g = game else { return }; let v = g.s.survivors[sel], r = panel("WARDROBE", v.name); var y = r.maxY - 14; var any = false
    for gd in GEAR { let on = (v.gear ?? []).contains(gd.id), have = g.has(gd.id); if !on && !have { continue }; any = true; y -= 35
      box(r.minX + 16, y, r.width - 32, 30, fill: hex(on ? "26302a" : "1e2023"), stroke: on ? GREEN : LINE, r: 6); text(gd.name, r.minX + 28, y + 15, 15, INK, align: .left); text(gd.note, r.minX + 190, y + 15, 12, DIM, align: .left, font: FONTR)
      button(r.maxX - 126, y + 2, 100, 26, on ? "Take off" : "Wear", primary: !on, size: 13) { if on { g.takeOff(self.sel, gd.id) } else { g.wear(self.sel, gd.id) }; self.go(.wardrobe) } }
    if !any { text("Nothing to wear yet. Good clothes turn up in the places you search: warm coats in ordinary places, a vest or a helmet where it is dangerous.", r.midX, r.midY, 14, DIM, font: FONTR, width: r.width - 120) }
    button(r.midX - 60, r.minY + 8, 120, 34, "Close") { self.go(.home) }
  }
  func drawPause() { guard let g = game else { return }; let r = panel("PAUSED", "day \(g.s.day) · " + campaign(g.s.camp).name.capitalized), bw: CGFloat = 220, x = r.midX - bw / 2; var y = r.maxY - 60
    button(x, y, bw, 40, "Resume", primary: true) { self.go(.home) }; y -= 48
    button(x, y, bw, 40, Sound.shared.on ? "Sound: on" : "Sound: off", on: Sound.shared.on) { Sound.shared.on.toggle(); UserDefaults.standard.set(!Sound.shared.on, forKey: "ashwinter_sound_off"); self.go(.pause) }; y -= 48
    button(x, y, bw, 40, "How to play") { self.helpBack = .pause; self.go(.help) }; y -= 48
    button(x, y, bw, 40, "Save and go to the title") { g.save(); self.game = nil; self.go(.title) }
  }
  func drawHelp() { if game == nil { gradient("0b0e16", "3a2a26", to: world) }; let r = panel("HOW TO PLAY")
    let lines = ["By day: tap a person at the bottom, then tap something in the house. They walk over and use it.", "Gold dots are places not yet searched. Board the door and windows with wood. Build at the workbench.", "NIGHT: choose who sleeps, who guards, and who goes out, and where.", "Out at night: tap to walk, tap a box to search it, tap a doorway marked hide. SNEAK is slower and quieter. Get back to the door.", "Most people you meet are frightened, not dangerous. A few are not.", "A raid: send whoever is on guard to the door or the window. Boards buy time.", "Build the radio and listen every day. When you have a bearing, go to the Relay Station."]
    var y = r.maxY - 16; for l in lines { let lb = text(l, r.minX + 24, y, 13, INK, align: .left, font: FONTR, width: r.width - 48); lb.verticalAlignmentMode = .top; y -= max(20, lb.frame.height + 7) }
    button(r.midX - 60, r.minY + 8, 120, 34, "Close") { self.go(self.helpBack) }
  }
  func drawPlan() { guard let g = game else { return }; let r = panel("NIGHT · DAY \(g.s.day)", "who does what"); var y = r.maxY - 12
    for i in g.alive { let v = g.s.survivors[i]; y -= 46; text(v.name, r.minX + 18, y + 20, 16, INK, align: .left); text(g.status(v), r.minX + 18, y + 5, 11, DIM, align: .left, font: FONTR)
      let bx = r.minX + 110, bw = min(96, (r.width - 300) / 3)
      button(bx, y, bw, 36, "Sleep", on: v.job == "sleep", size: 14) { g.s.survivors[i].job = "sleep"; self.go(.plan) }
      button(bx + bw + 8, y, bw, 36, "Guard", on: v.job == "guard", size: 14) { g.s.survivors[i].job = "guard"; self.go(.plan) }
      button(bx + (bw + 8) * 2, y, bw, 36, "Go out", on: v.job == "scav", size: 14) { self.planFor = i; self.go(.map) }
      if v.job == "scav", let p = g.place(v.dest) { text("to the " + p.name, bx + (bw + 8) * 3 + 4, y + 18, 13, GOLD, align: .left, font: FONTR) } }
    let wx = g.s.weather, tn = Int(g.indoorTemp(2, noFire: true).rounded()), wtr = g.s.inv["water"] ?? 0; var warn = ""
    if g.s.camp == "ash" && (wx == "snow" || wx == "storm") { warn = "Ash is falling tonight: a night out is a dose" } else if g.s.camp == "heat" { warn = "Everyone drinks tonight · water \(wtr)" } else if tn < 6 { warn = "\(tn)° indoors tonight without a fire" }
    if warn != "" { text(warn, r.midX, r.minY + 58, 13, RED, font: FONTR) }
    button(r.minX + 16, r.minY + 8, 110, 36, "Back to day") { if g.s.hour >= 20 { self.say("It is dark") }; self.go(g.s.hour >= 20 ? .plan : .home) }
    button(r.maxX - 176, r.minY + 8, 160, 36, "BEGIN NIGHT", primary: true) { if let i = g.alive.first(where: { g.s.survivors[$0].job == "scav" && g.s.survivors[$0].dest != "" && g.s.survivors[$0].dest != "relay" }) { self.startScav(i); return }; g.endDay(nil, live: true); self.afterNight() }
  }
  func drawMap() { guard let g = game else { return }; let r = panel(g.townName.uppercased(), "\(g.s.visited.count) of \(g.places.count) places searched"), mx = r.minX + 50, mw = r.width - 100, my = r.minY + 52, mh = r.height - 70
    var drawnRoads: Set<String> = []
    func pt(_ id: String) -> CGPoint { let p = g.pos(id); return CGPoint(x: mx + p.x * mw, y: my + (1 - min(1, p.y)) * mh) }
    for rd in g.roads where g.known(rd.a) && g.known(rd.b) { let key = rd.a < rd.b ? rd.a + rd.b : rd.b + rd.a; if drawnRoads.contains(key) { continue }; drawnRoads.insert(key); let a = pt(rd.a), b = pt(rd.b), bl = g.blocked(rd); let n = SKShapeNode(); let p = CGMutablePath(); p.move(to: a); p.addLine(to: b); n.path = p; n.strokeColor = bl == "" ? hex("6a6d72") : hex("7a3a30"); n.lineWidth = 2; ui.addChild(n)
      if bl != "" { text(bl, (a.x + b.x) / 2, (a.y + b.y) / 2, 9, RED, font: FONTR) } }
    let many = g.places.filter { g.known($0.id) }.count > 14
    let hp = pt("home"); box(hp.x - 22, hp.y - 10, 44, 20, fill: hex("3a3020"), stroke: GOLD, r: 5); text("home", hp.x, hp.y, 11, GOLD)
    for p in g.places where g.known(p.id) { let c = pt(p.id), ok = g.reachable(p.id), seen = g.s.visited.contains(p.id), empty = seen && (g.s.left[p.id] ?? []).isEmpty && p.id != "relay"
      let danger = ["safe", "quiet", "some risk", "risky", "dangerous", "deadly"][min(5, p.danger)], bw: CGFloat = many ? 62 : 96, bh: CGFloat = many ? 22 : 32
      box(c.x - bw / 2, c.y - bh / 2, bw, bh, fill: hex(ok ? "22262b" : "17181a"), stroke: p.id == "relay" ? GOLD : (ok ? hex("8a8d92") : hex("3a3c40")), r: 6)
      text(p.name, c.x, c.y + (many ? 0 : 6), many ? 8.5 : 11.5, ok ? INK : DIM); if !many { var dc = hex("a8c8a0"); if empty { dc = DIM } else if p.danger >= 4 { dc = RED } else if p.danger == 3 { dc = GOLD }; var dl = empty ? "picked clean" : (seen ? danger + " · been" : danger); if let nd = g.activeNeed, nd.at.contains(p.id) { dl = "NEEDED: " + nd.name.lowercased(); dc = GOLD }; text(dl, c.x, c.y - 8, 9.5, dc, font: FONTR) }
      if ok { taps.append((CGRect(x: c.x - bw / 2, y: c.y - bh / 2, width: bw, height: bh), { for k in g.s.survivors.indices where g.s.survivors[k].job == "scav" { g.s.survivors[k].job = "sleep"; g.s.survivors[k].dest = "" }; g.s.survivors[self.planFor].job = "scav"; g.s.survivors[self.planFor].dest = p.id; self.go(.plan) })) } }
    button(r.minX + 16, r.minY + 8, 100, 34, "Cancel") { self.go(.plan) }
    text("Tap a place for " + g.s.survivors[planFor].name + " to search tonight", r.midX, r.minY + 25, 13, DIM, font: FONTR)
  }
  func drawDawn() { guard let g = game else { return }; let r = panel(g.s.ended == "" ? "DAWN · DAY \(g.s.day)" : "THE NIGHT", g.s.weather); var y = r.maxY - 16; let lines = g.s.report.isEmpty ? [ReportLine(text: "A quiet night.", tone: 0)] : g.s.report, lh = min(24, (r.height - 70) / CGFloat(max(6, lines.count)))
    for l in lines.prefix(14) { text(l.text, r.midX, y, min(15, lh * 0.66), [INK, GREEN, RED, GOLD][min(3, l.tone)], font: l.tone == 0 ? FONTR : FONT); y -= lh }
    button(r.midX - 70, r.minY + 8, 140, 38, "OK", primary: true) { if g.s.ended != "" { self.go(.end); return }; self.event = self.shotMode ? nil : g.rollEvent(); self.go(self.event == nil ? .home : .event) }
  }
  func drawEvent() { guard let g = game, let e = event else { go(.home); return }; let r = panel("AT THE DOOR", "day \(g.s.day)")
    text(e.text, r.midX, r.midY + 20, 17, INK, font: FONTR, width: min(r.width - 80, 520))
    let done: (Bool) -> Void = { yes in let m = g.applyEvent(e, yes); self.event = nil; g.save(); self.go(.home); self.say(m) }
    if e.no == "" { button(r.midX - 90, r.minY + 14, 180, 42, e.yes, primary: true) { done(true) } }
    else { button(r.midX - 190, r.minY + 14, 180, 42, e.yes, primary: true) { done(true) }; button(r.midX + 10, r.minY + 14, 180, 42, e.no) { done(false) } }
  }
  func drawEnd() { guard let g = game else { go(.title); return }; let won = g.s.ended == "win", c = campaign(g.s.camp)
    gradient(won ? "060912" : "0a0808", won ? "172334" : "241412", to: world); skyline(H * 0.14, seed: 5, to: world); box(0, 0, W, H * 0.14, fill: hex("050506"), to: world)
    if won { for i in 0..<9 { let d = SKShapeNode(circleOfRadius: 2.2); d.fillColor = hex("ffd890"); d.strokeColor = .clear; d.position = CGPoint(x: W * (0.2 + 0.07 * CGFloat(i)), y: H * 0.2); d.alpha = 0; world.addChild(d); d.run(.sequence([.wait(forDuration: 0.5 + Double(i) * 0.35), .fadeIn(withDuration: 0.6)])) } }
    if won { for i in 0..<8 { let n = person("14161a", "14161a", ""); n.position = CGPoint(x: W * (0.18 + 0.085 * CGFloat(i)), y: H * 0.14); n.setScale(0.8 + CGFloat(seeded(i + 5)) * 0.25); world.addChild(n) } }
    text(won ? "THE LIGHTS STAY ON" : "NO ONE IS LEFT", W / 2, H * 0.74, min(44, W / 14), won ? GOLD : RED, font: FONTB)
    text(won ? c.epi[0] + "\n" + c.epi[1] : "The house on the row stands open. Snow, or dust, or ash, comes in at the door.", W / 2, H * 0.56, 15, INK, font: FONTR, width: W * 0.7)
    text("\(c.name.capitalized) · day \(g.s.day) · \(g.s.visited.count) places · \(g.alive.count) alive · \(g.s.lost) lost", W / 2, H * 0.4, 13, DIM, font: FONTR)
    button(W / 2 - 80, H * 0.2, 160, 44, "TITLE", primary: true) { Game.clear(); self.game = nil; self.go(.title) }
  }

  // ----- touch and time
  override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) { guard let t = touches.first else { return }; let p = t.location(in: self); for k in taps.indices.reversed() where taps[k].0.contains(p) { Sound.shared.tap(); taps[k].1(); return }; if mode == .scav { scavTap(p) }; if mode == .walk { walkTap(p) } }
  override func update(_ now: TimeInterval) { let dt = last == 0 ? 0 : min(0.1, now - last); last = now; clock += dt
    if mode == .intro { if shotMode { introT = max(introT, 5) } else { introT += dt }; let c = campaign(introCamp), per = 4.2, n = c.shots.count, i = min(n - 1, Int(introT / per)), u = introT - Double(i) * per
      if introT < Double(n) * per { capLabel?.text = c.shots[i]; capLabel?.alpha = CGFloat(clamp(min(u / 0.7, (per - u) / 0.7), 0, 1)) } else { capLabel?.alpha = 0; let b = CGFloat(clamp((introT - Double(n) * per) / 0.9, 0, 1)); nameLabel?.alpha = b; subLabel?.alpha = b; if introT > Double(n) * per + 3.4 { begin(introCamp) } }
      return }
    if !shotMode { Sound.shared.music(dt, mode == .raid ? 3 : (mode == .scav ? 2 : 1)) }
    if mode == .walk && !shotMode { updateWalk(dt); return }
    if mode == .scav && !shotMode { updateScav(dt); return }
    if mode == .raid && !shotMode { updateRaid(dt); return }
    guard mode == .home, let g = game, !shotMode else { return }
    if msgT > 0 { msgT -= dt; if msgT <= 0 { hudT = 1 } }
    if note != "" { return }
    let dh = dt * 14 / 110 * (fast ? 6 : 1); g.tick(dh)
    for i in g.s.survivors.indices where g.s.survivors[i].alive { var v = g.s.survivors[i]
      if v.busy > 0 { v.busy -= dh; g.s.survivors[i] = v; if v.busy <= 0 { finish(i); if mode != .home { return } }; continue }
      let sp = 0.16 * dt * (fast ? 4 : 1) * (v.trait == "runner" ? 1.25 : 1); var arrived = false
      if v.floor != v.tfloor { if abs(v.x - 0.53) > 0.006 { v.x += (0.53 > v.x ? 1 : -1) * min(sp, abs(0.53 - v.x)) } else { v.floor += v.tfloor > v.floor ? 1 : -1 } }
      else if abs(v.x - v.tx) > 0.004 { v.x += (v.tx > v.x ? 1 : -1) * min(sp, abs(v.tx - v.x)); if abs(v.x - v.tx) <= 0.004 { arrived = true } }
      g.s.survivors[i] = v; if arrived && v.spot != "" && !v.spot.hasPrefix("!") { arrive(i); if mode != .home { return } } }
    placeFigures(clock)
    hudT += dt; if hudT > 0.5 { hudT = 0; ui.removeAllChildren(); let keep = taps; taps.removeAll(); taps = Array(keep.prefix(SPOTS.count)); drawHud() }
    if g.s.hour >= 20 { say(""); msgT = 0; go(.plan) }
    if g.alive.isEmpty { g.s.ended = "lose"; go(.end) }
  }
}
