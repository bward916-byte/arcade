import SpriteKit
import UIKit

/// The 2D layer over the 3D world: title, HUD, banners, panels, pause menu and the touch stick.
final class Hud: SKScene {
    var safeTop: CGFloat = 20
    var safeBottom: CGFloat = 20
    private var buttons: [(String, CGRect)] = []
    private let titleL = SKNode(), playL = SKNode(), panelL = SKNode(), pauseL = SKNode(), toastL = SKNode()
    private let stickRing = SKShapeNode(circleOfRadius: 46), stickKnob = SKShapeNode(circleOfRadius: 20)
    private var timerLbl = SKLabelNode(), nameLbl = SKLabelNode(), scoreLbl = SKLabelNode(), fallsLbl = SKLabelNode(), hintLbl = SKLabelNode(), checkLbl = SKLabelNode()
    private var chips: [SKNode] = []
    private var chipBars: [SKSpriteNode] = []
    private var chipKey = "-"
    private lazy var dotTex: SKTexture = {
        let r = UIGraphicsImageRenderer(size: CGSize(width: 64, height: 64))
        let img = r.image { c in
            UIColor.white.setFill(); c.cgContext.fillEllipse(in: CGRect(x: 4, y: 4, width: 56, height: 56))
        }
        return SKTexture(image: img)
    }()
    private var hintN = SKNode()
    private var bannerN = SKNode()
    private var bannerT: CGFloat = 0
    private var lastTimer = ""
    private var lastScore = -1, lastFalls = -1, lastCheck = "-"
    private var timerHot = false

    override init(size: CGSize) {
        super.init(size: size)
        backgroundColor = .clear
        scaleMode = .resizeFill
        anchorPoint = .zero
        for n in [playL, titleL, toastL, panelL, pauseL] { addChild(n) }
        stickRing.strokeColor = UIColor(white: 1, alpha: 0.35); stickRing.lineWidth = 3; stickRing.fillColor = UIColor(white: 1, alpha: 0.06)
        stickKnob.fillColor = UIColor(white: 1, alpha: 0.45); stickKnob.strokeColor = .clear
        stickRing.isHidden = true; stickKnob.isHidden = true
        addChild(stickRing); addChild(stickKnob)
    }
    required init?(coder: NSCoder) { fatalError() }

    // MARK: helpers
    private func label(_ s: String, _ size: CGFloat, _ font: String = "AvenirNext-Heavy", _ color: UIColor = .white) -> SKLabelNode {
        let l = SKLabelNode(fontNamed: font); l.text = s; l.fontSize = size; l.fontColor = color
        l.verticalAlignmentMode = .center; l.horizontalAlignmentMode = .center
        return l
    }
    private func shadowed(_ l: SKLabelNode, _ off: CGFloat = 3) -> SKNode {
        let n = SKNode()
        let s = l.copy() as! SKLabelNode; s.fontColor = UIColor(white: 0, alpha: 0.45); s.position = CGPoint(x: off * 0.4, y: -off)
        n.addChild(s); n.addChild(l); return n
    }
    private func card(_ r: CGRect, _ fill: UIColor, _ stroke: UIColor = UIColor(white: 1, alpha: 0.25), radius: CGFloat = 18) -> SKShapeNode {
        let s = SKShapeNode(rect: r, cornerRadius: radius); s.fillColor = fill; s.strokeColor = stroke; s.lineWidth = 1.5
        return s
    }
    private func button(_ id: String, _ r: CGRect, _ text: String, _ fill: UIColor, size: CGFloat = 26, into parent: SKNode) {
        let s = card(r, fill, UIColor(white: 1, alpha: 0.5), radius: r.height / 2)
        s.glowWidth = 0
        parent.addChild(s)
        let hi = card(CGRect(x: r.minX + 6, y: r.midY + 2, width: r.width - 12, height: r.height / 2 - 6), UIColor(white: 1, alpha: 0.18), .clear, radius: (r.height / 2 - 6) / 2)
        parent.addChild(hi)
        let l = label(text, size); l.position = CGPoint(x: r.midX, y: r.midY - 1); parent.addChild(shadowed(l, 2))
        buttons.append((id, r))
    }
    private func clearButtons(_ prefix: String) { buttons.removeAll { $0.0.hasPrefix(prefix) } }

    func hit(_ p: CGPoint) -> String? {
        for (id, r) in buttons.reversed() where r.insetBy(dx: -8, dy: -8).contains(p) {
            if id.hasPrefix("t.") && titleL.isHidden { continue }
            if id.hasPrefix("p.") && pauseL.isHidden { continue }
            if id.hasPrefix("h.") && playL.isHidden { continue }
            return id
        }
        return nil
    }

    // MARK: title
    func showTitle(cleared: Int, total: Int, skin: Int, level: Int) {
        playL.isHidden = true; panelL.isHidden = true; pauseL.isHidden = true
        titleL.removeAllChildren(); clearButtons("t."); titleL.isHidden = false
        let W = size.width, H = size.height, U = min(W / 390, H / 700)
        let topShade = SKSpriteNode(texture: SKTexture(image: Hud.gradient(dark: true)), size: CGSize(width: W, height: H * 0.42))
        topShade.anchorPoint = CGPoint(x: 0, y: 1); topShade.position = CGPoint(x: 0, y: H); titleL.addChild(topShade)
        let botShade = SKSpriteNode(texture: SKTexture(image: Hud.gradient(dark: false)), size: CGSize(width: W, height: H * 0.48))
        botShade.anchorPoint = .zero; titleL.addChild(botShade)
        let ly = H - safeTop - 120 * U
        let a = label("MARBLE", 62 * U); a.position = CGPoint(x: W / 2, y: ly + 40 * U)
        let b = label("DESCENT", 62 * U, "AvenirNext-Heavy", rgb(140, 200, 255)); b.position = CGPoint(x: W / 2, y: ly - 20 * U)
        titleL.addChild(shadowed(a, 5)); titleL.addChild(shadowed(b, 5))
        let line = SKShapeNode(rect: CGRect(x: W / 2 - 120 * U, y: ly - 62 * U, width: 240 * U, height: 2 * U)); line.fillColor = UIColor(white: 1, alpha: 0.5); line.strokeColor = .clear
        titleL.addChild(line)
        let sub = label("Thirteen worlds. One squishy blob. Don\u{2019}t fall.", 15 * U, "AvenirNext-DemiBold", UIColor(white: 0.92, alpha: 1))
        sub.position = CGPoint(x: W / 2, y: ly - 84 * U); titleL.addChild(shadowed(sub, 2))
        let by = safeBottom + 250 * U
        button("t.play", CGRect(x: W / 2 - 115 * U, y: by, width: 230 * U, height: 74 * U), "\u{25B6}  PLAY", rgb(52, 118, 255), size: 30 * U, into: titleL)
        let lv = label(level == 0 ? "Start at level 1" : "Continue at level \(level + 1)", 14 * U, "AvenirNext-DemiBold", UIColor(white: 0.95, alpha: 1))
        lv.position = CGPoint(x: W / 2, y: by - 18 * U); titleL.addChild(shadowed(lv, 2))
        // skin card
        let cr = CGRect(x: W / 2 - 150 * U, y: safeBottom + 120 * U, width: 300 * U, height: 76 * U)
        titleL.addChild(card(cr, UIColor(red: 0.06, green: 0.08, blue: 0.2, alpha: 0.82)))
        let sk = SKINS[skin]
        let dotN = SKShapeNode(circleOfRadius: 22 * U); dotN.fillColor = sk.color; dotN.strokeColor = UIColor(white: 1, alpha: 0.6); dotN.lineWidth = 2
        dotN.position = CGPoint(x: cr.minX + 44 * U, y: cr.midY); titleL.addChild(dotN)
        let gl = SKShapeNode(ellipseOf: CGSize(width: 14 * U, height: 8 * U)); gl.fillColor = UIColor(white: 1, alpha: 0.7); gl.strokeColor = .clear
        gl.position = CGPoint(x: -7 * U, y: 9 * U); dotN.addChild(gl)
        let nm = label("Blob colour", 19 * U, "AvenirNext-Bold"); nm.horizontalAlignmentMode = .left; nm.position = CGPoint(x: cr.minX + 80 * U, y: cr.midY + 11 * U); titleL.addChild(nm)
        let nx = SKINS.first { $0.need > cleared }
        let nt = label(nx.map { "New colour after level \($0.need)" } ?? "All colours unlocked", 12 * U, "AvenirNext-Medium", rgb(160, 180, 236))
        nt.horizontalAlignmentMode = .left; nt.position = CGPoint(x: cr.minX + 80 * U, y: cr.midY - 13 * U); titleL.addChild(nt)
        let arrow = label("\u{203A}", 34 * U, "AvenirNext-Bold"); arrow.position = CGPoint(x: cr.maxX - 28 * U, y: cr.midY + 2 * U); titleL.addChild(arrow)
        buttons.append(("t.skin", cr))
        // legend of power-ups
        let names = [("Slow-mo", rgb(90, 216, 255)), ("Grip", rgb(255, 160, 64)), ("Shield", rgb(141, 255, 176)), ("+10 sec", rgb(255, 216, 74))]
        for (k, it) in names.enumerated() {
            let x = W / 2 + (CGFloat(k) - 1.5) * 78 * U, y = safeBottom + 72 * U
            let o = SKShapeNode(circleOfRadius: 13 * U); o.fillColor = it.1; o.strokeColor = UIColor(white: 1, alpha: 0.8); o.lineWidth = 1.5; o.position = CGPoint(x: x, y: y)
            titleL.addChild(o)
            let t = label(it.0, 11 * U, "AvenirNext-DemiBold", UIColor(white: 0.95, alpha: 1)); t.position = CGPoint(x: x, y: y - 26 * U); titleL.addChild(t)
        }
        let foot = label("Levels cleared \(cleared) of \(total)", 12 * U, "AvenirNext-Medium", rgb(190, 200, 236))
        foot.position = CGPoint(x: W / 2, y: safeBottom + 18 * U); titleL.addChild(foot)
        if cleared > 0 {
            let r = CGRect(x: W - 120 * U, y: safeBottom + 6 * U, width: 110 * U, height: 26 * U)
            let s = label("Start over", 12 * U, "AvenirNext-DemiBold", rgb(255, 200, 180)); s.position = CGPoint(x: r.midX, y: r.midY); titleL.addChild(s)
            buttons.append(("t.restart", r))
        }
    }

    static func gradient(dark: Bool) -> UIImage {
        return Tex.img(4, 256) { g in
            let cs = CGColorSpaceCreateDeviceRGB()
            let a = UIColor(red: 0.02, green: 0.03, blue: 0.1, alpha: dark ? 0.88 : 0).cgColor, b = UIColor(red: 0.02, green: 0.03, blue: 0.1, alpha: dark ? 0 : 0.8).cgColor
            let gr = CGGradient(colorsSpace: cs, colors: [a, b] as CFArray, locations: [0, 1])!
            g.drawLinearGradient(gr, start: .zero, end: CGPoint(x: 0, y: 256), options: [])
        }
    }

    // MARK: play HUD
    func showPlay(levelNo: Int, name: String) {
        titleL.isHidden = true; panelL.isHidden = true; pauseL.isHidden = true
        playL.removeAllChildren(); clearButtons("h."); playL.isHidden = false
        let W = size.width, H = size.height, U = min(W / 390, H / 700)
        let barH = 58 * U
        let bar = SKSpriteNode(texture: SKTexture(image: Hud.gradient(dark: true)), size: CGSize(width: W, height: barH + safeTop + 30 * U))
        bar.anchorPoint = CGPoint(x: 0, y: 1); bar.position = CGPoint(x: 0, y: H); playL.addChild(bar)
        let top = H - safeTop - 8 * U
        nameLbl = label("L\(levelNo) \(name)", 15 * U, "AvenirNext-Bold"); nameLbl.horizontalAlignmentMode = .left; nameLbl.position = CGPoint(x: 14 * U, y: top - 10 * U); playL.addChild(nameLbl)
        scoreLbl = label("", 12 * U, "AvenirNext-DemiBold", rgb(190, 205, 240)); scoreLbl.horizontalAlignmentMode = .left; scoreLbl.position = CGPoint(x: 14 * U, y: top - 30 * U); playL.addChild(scoreLbl)
        timerLbl = label("", 34 * U); timerLbl.position = CGPoint(x: W / 2, y: top - 18 * U); playL.addChild(timerLbl)
        fallsLbl = label("", 13 * U, "AvenirNext-DemiBold", rgb(200, 210, 240)); fallsLbl.horizontalAlignmentMode = .right; fallsLbl.position = CGPoint(x: W - 14 * U, y: top - 10 * U); playL.addChild(fallsLbl)
        checkLbl = label("", 12 * U, "AvenirNext-DemiBold", rgb(140, 255, 170)); checkLbl.horizontalAlignmentMode = .right; checkLbl.position = CGPoint(x: W - 14 * U, y: top - 30 * U); playL.addChild(checkLbl)
        let pr = CGRect(x: 12 * U, y: top - barH - 44 * U, width: 44 * U, height: 44 * U)
        let pb = SKShapeNode(circleOfRadius: 22 * U); pb.fillColor = UIColor(white: 0, alpha: 0.35); pb.strokeColor = UIColor(white: 1, alpha: 0.4); pb.position = CGPoint(x: pr.midX, y: pr.midY); playL.addChild(pb)
        for sd: CGFloat in [-1, 1] { let r = SKShapeNode(rect: CGRect(x: sd * 5 * U - 2.5 * U, y: -8 * U, width: 5 * U, height: 16 * U), cornerRadius: 1.5); r.fillColor = .white; r.strokeColor = .clear; pb.addChild(r) }
        buttons.append(("h.pause", pr))
        hintLbl = label("Drag anywhere to roll", 18 * U, "AvenirNext-Bold"); hintLbl.position = CGPoint(x: W / 2, y: safeBottom + 120 * U)
        hintN = shadowed(hintLbl, 2); playL.addChild(hintN)
        chips = []; chipBars = []; chipKey = "-"
        lastTimer = ""; lastScore = -1; lastFalls = -1; lastCheck = "-"; timerHot = false
        banner(levelNo, name)
    }

    func banner(_ levelNo: Int, _ name: String) {
        bannerN.removeFromParent(); bannerN = SKNode()
        let W = size.width, H = size.height, U = min(W / 390, H / 700)
        let a = label("LEVEL \(levelNo)", 16 * U, "AvenirNext-Bold", UIColor(white: 0.9, alpha: 1)); a.position = CGPoint(x: W / 2, y: H * 0.7 + 30 * U)
        let b = label(name.uppercased(), 36 * U); b.position = CGPoint(x: W / 2, y: H * 0.7)
        bannerN.addChild(shadowed(a, 2)); bannerN.addChild(shadowed(b, 4))
        playL.addChild(bannerN)
        bannerN.alpha = 0
        bannerN.run(SKAction.sequence([SKAction.fadeIn(withDuration: 0.3), SKAction.wait(forDuration: 2.0), SKAction.fadeOut(withDuration: 0.6)]))
    }

    func updatePlay(time: Float, score: Int, falls: Int, slow: Float, grip: Float, shield: Bool, started: Bool, check: Int, checks: Int) {
        let t = String(format: "%.1f", max(0, time))
        if t != lastTimer { timerLbl.text = t; lastTimer = t }
        if time < 10 { timerHot = true; timerLbl.fontColor = UIColor(red: 1, green: 0.35 + 0.3 * CGFloat(abs(sin(Double(time) * 6))), blue: 0.3, alpha: 1) }
        else if timerHot { timerHot = false; timerLbl.fontColor = .white }
        if score != lastScore { lastScore = score; scoreLbl.text = "Score \(score)" }
        if falls != lastFalls { lastFalls = falls; fallsLbl.text = "Falls \(falls)" }
        let ck = checks > 0 ? "Checkpoint \(max(0, check))/\(checks)" : ""
        if ck != lastCheck { lastCheck = ck; checkLbl.text = ck }
        hintN.isHidden = started
        let W = size.width, H = size.height, U = min(W / 390, H / 700)
        var act: [(UIColor, CGFloat)] = []
        var key = ""
        if slow > 0 { act.append((rgb(90, 216, 255), CGFloat(slow / 4))); key += "s" }
        if grip > 0 { act.append((rgb(255, 160, 64), CGFloat(grip / 9))); key += "g" }
        if shield { act.append((rgb(141, 255, 176), 1)); key += "h" }
        if key != chipKey {
            chipKey = key
            for c in chips { c.removeFromParent() }
            chips = []; chipBars = []
            for (k, a) in act.enumerated() {
                let x = W / 2 + (CGFloat(k) - CGFloat(act.count - 1) / 2) * 64 * U, y = H - safeTop - 74 * U
                let n = SKNode(); n.position = CGPoint(x: x, y: y)
                let o = SKSpriteNode(texture: dotTex, color: a.0, size: CGSize(width: 18 * U, height: 18 * U))
                o.colorBlendFactor = 1; o.position = CGPoint(x: -18 * U, y: 0); n.addChild(o)
                let bg = SKSpriteNode(color: UIColor(white: 1, alpha: 0.25), size: CGSize(width: 32 * U, height: 6 * U)); bg.anchorPoint = CGPoint(x: 0, y: 0.5); bg.position = CGPoint(x: -4 * U, y: 0); n.addChild(bg)
                let fg = SKSpriteNode(color: a.0, size: CGSize(width: 32 * U, height: 6 * U)); fg.anchorPoint = CGPoint(x: 0, y: 0.5); fg.position = CGPoint(x: -4 * U, y: 0); n.addChild(fg)
                playL.addChild(n); chips.append(n); chipBars.append(fg)
            }
        }
        for (k, a) in act.enumerated() where k < chipBars.count {
            chipBars[k].xScale = max(0.001, min(1, a.1))
        }
    }

    func toast(_ s: String, _ color: UIColor) {
        let W = size.width, H = size.height, U = min(W / 390, H / 700)
        let l = label(s, 24 * U, "AvenirNext-Heavy", color)
        let n = shadowed(l, 3); n.position = CGPoint(x: W / 2, y: H * 0.6); n.setScale(0.6)
        toastL.addChild(n)
        n.run(SKAction.sequence([SKAction.group([SKAction.scale(to: 1, duration: 0.15), SKAction.moveBy(x: 0, y: 30 * U, duration: 1.1)]), SKAction.fadeOut(withDuration: 0.3), SKAction.removeFromParent()]))
    }

    // MARK: panels
    func showPanel(_ title: String, _ lines: [String], _ color: UIColor) {
        panelL.removeAllChildren(); panelL.isHidden = false
        let W = size.width, H = size.height, U = min(W / 390, H / 700)
        let r = CGRect(x: W / 2 - 150 * U, y: H / 2 - 110 * U, width: 300 * U, height: 220 * U)
        panelL.addChild(card(r, UIColor(red: 0.04, green: 0.06, blue: 0.16, alpha: 0.86), UIColor(white: 1, alpha: 0.35), radius: 24 * U))
        let t = label(title, 30 * U, "AvenirNext-Heavy", color); t.position = CGPoint(x: W / 2, y: r.maxY - 46 * U); panelL.addChild(shadowed(t, 3))
        for (k, s) in lines.enumerated() {
            let l = label(s, 16 * U, "AvenirNext-DemiBold", UIColor(white: 0.92, alpha: 1)); l.position = CGPoint(x: W / 2, y: r.maxY - 94 * U - CGFloat(k) * 26 * U); panelL.addChild(l)
        }
        let tap = label("Tap to continue", 14 * U, "AvenirNext-Bold", rgb(140, 200, 255)); tap.position = CGPoint(x: W / 2, y: r.minY + 24 * U); panelL.addChild(tap)
        tap.run(SKAction.repeatForever(SKAction.sequence([SKAction.fadeAlpha(to: 0.4, duration: 0.6), SKAction.fadeAlpha(to: 1, duration: 0.6)])))
        panelL.setScale(1); panelL.alpha = 0; panelL.run(SKAction.fadeIn(withDuration: 0.25))
    }
    func hidePanel() { panelL.isHidden = true; panelL.removeAllChildren() }

    func showPause(music: Bool, sound: Bool, vib: Bool) {
        pauseL.removeAllChildren(); clearButtons("p."); pauseL.isHidden = false
        let W = size.width, H = size.height, U = min(W / 390, H / 700)
        let dim = SKSpriteNode(color: UIColor(white: 0, alpha: 0.5), size: CGSize(width: W, height: H)); dim.anchorPoint = .zero; pauseL.addChild(dim)
        let rows = [("p.resume", "Resume"), ("p.restart", "Restart level"), ("p.music", "Music: " + (music ? "on" : "off")), ("p.sound", "Sound: " + (sound ? "on" : "off")), ("p.vib", "Vibration: " + (vib ? "on" : "off")), ("p.quit", "Quit to title")]
        let rh = 54 * U, total = rh * CGFloat(rows.count) + 70 * U
        let r = CGRect(x: W / 2 - 145 * U, y: H / 2 - total / 2, width: 290 * U, height: total)
        pauseL.addChild(card(r, UIColor(red: 0.05, green: 0.07, blue: 0.18, alpha: 0.94), UIColor(white: 1, alpha: 0.3), radius: 24 * U))
        let t = label("PAUSED", 24 * U); t.position = CGPoint(x: W / 2, y: r.maxY - 34 * U); pauseL.addChild(t)
        for (k, it) in rows.enumerated() {
            let rr = CGRect(x: r.minX + 18 * U, y: r.maxY - 70 * U - CGFloat(k + 1) * rh + 6 * U, width: r.width - 36 * U, height: rh - 10 * U)
            button(it.0, rr, it.1, k == 0 ? rgb(52, 118, 255) : UIColor(white: 1, alpha: 0.1), size: 17 * U, into: pauseL)
        }
    }
    func hidePause() { pauseL.isHidden = true; pauseL.removeAllChildren(); clearButtons("p.") }

    func stick(_ origin: CGPoint?, _ cur: CGPoint?) {
        guard let o = origin, let c = cur else { stickRing.isHidden = true; stickKnob.isHidden = true; return }
        stickRing.isHidden = false; stickKnob.isHidden = false
        stickRing.position = o
        var d = CGPoint(x: c.x - o.x, y: c.y - o.y)
        let l = hypot(d.x, d.y); if l > 46 { d.x *= 46 / l; d.y *= 46 / l }
        stickKnob.position = CGPoint(x: o.x + d.x, y: o.y + d.y)
    }

    override func update(_ currentTime: TimeInterval) { }
}
