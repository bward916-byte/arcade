import SpriteKit
import UIKit

/// The 2D layer over the 3D world: title, clock, speed, banners, panels and the pause menu.
final class Hud: SKScene {
    var safeTop: CGFloat = 20
    var safeBottom: CGFloat = 20
    private var buttons: [(String, CGRect)] = []
    private let titleL = SKNode(), playL = SKNode(), panelL = SKNode(), pauseL = SKNode(), toastL = SKNode()
    private let stickRing = SKShapeNode(circleOfRadius: 46), stickKnob = SKShapeNode(circleOfRadius: 20)
    private var timerLbl = SKLabelNode(), nameLbl = SKLabelNode(), speedLbl = SKLabelNode(), unitLbl = SKLabelNode(), fallsLbl = SKLabelNode(), hintLbl = SKLabelNode(), countLbl = SKLabelNode()
    private var hintN = SKNode(), countN = SKNode(), brakeN = SKNode()
    private var progDot = SKShapeNode(), progFill = SKSpriteNode()
    private var progW: CGFloat = 100, progX: CGFloat = 0
    private var lastTimer = "", lastSpeed = -1, lastFalls = -1, lastCount = -9
    private var timerHot = false

    override init(size: CGSize) {
        super.init(size: size)
        backgroundColor = .clear
        scaleMode = .resizeFill
        anchorPoint = .zero
        for n in [playL, titleL, toastL, panelL, pauseL] { addChild(n) }
        stickRing.strokeColor = UIColor(white: 1, alpha: 0.35); stickRing.lineWidth = 3; stickRing.fillColor = UIColor(white: 1, alpha: 0.06)
        stickKnob.fillColor = UIColor(white: 1, alpha: 0.5); stickKnob.strokeColor = .clear
        stickRing.isHidden = true; stickKnob.isHidden = true
        addChild(stickRing); addChild(stickKnob)
    }
    required init?(coder: NSCoder) { fatalError() }

    private var U: CGFloat { return min(size.width / 390, size.height / 700) }

    // MARK: helpers
    private func label(_ s: String, _ size: CGFloat, _ font: String = "AvenirNext-Heavy", _ color: UIColor = .white) -> SKLabelNode {
        let l = SKLabelNode(fontNamed: font); l.text = s; l.fontSize = size; l.fontColor = color
        l.verticalAlignmentMode = .center; l.horizontalAlignmentMode = .center
        return l
    }
    private func shadowed(_ l: SKLabelNode, _ off: CGFloat = 3) -> SKNode {
        let n = SKNode()
        let s = l.copy() as! SKLabelNode; s.fontColor = UIColor(white: 0, alpha: 0.5); s.position = CGPoint(x: l.position.x + off * 0.4, y: l.position.y - off)
        n.addChild(s); n.addChild(l); return n
    }
    private func card(_ r: CGRect, _ fill: UIColor, _ stroke: UIColor = UIColor(white: 1, alpha: 0.25), radius: CGFloat = 18) -> SKShapeNode {
        let s = SKShapeNode(rect: r, cornerRadius: radius); s.fillColor = fill; s.strokeColor = stroke; s.lineWidth = 1.5
        return s
    }
    private func button(_ id: String, _ r: CGRect, _ text: String, _ fill: UIColor, size: CGFloat = 26, into parent: SKNode) {
        let s = card(r, fill, UIColor(white: 1, alpha: 0.55), radius: r.height / 2)
        parent.addChild(s)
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

    static func gradient(dark: Bool) -> UIImage {
        return Tex.img(4, 256) { g in
            let cs = CGColorSpaceCreateDeviceRGB()
            let a = UIColor(red: 0.02, green: 0.04, blue: 0.1, alpha: dark ? 0.8 : 0).cgColor, b = UIColor(red: 0.02, green: 0.04, blue: 0.1, alpha: dark ? 0 : 0.85).cgColor
            let gr = CGGradient(colorsSpace: cs, colors: [a, b] as CFArray, locations: [0, 1])!
            g.drawLinearGradient(gr, start: .zero, end: CGPoint(x: 0, y: 256), options: [])
        }
    }

    static func clock(_ t: Float) -> String {
        let m = Int(t) / 60, s = t - Float(m * 60)
        return m > 0 ? String(format: "%ld:%04.1f", m, s) : String(format: "%.1f", s)
    }

    // MARK: title
    /// names: every run; bests: best time for runs already cleared; open: how many runs can be played.
    /// The start screen: the logo, and one run at a time. Arrows (or a swipe) move between the runs already unlocked.
    func showTitle(index: Int, open: Int, name: String, best: Float?, perk: Int, cleared: Int) {
        playL.isHidden = true; panelL.isHidden = true; pauseL.isHidden = true
        titleL.removeAllChildren(); clearButtons("t."); titleL.isHidden = false
        let W = size.width, H = size.height, U = self.U
        let topShade = SKSpriteNode(texture: SKTexture(image: Hud.gradient(dark: true)), size: CGSize(width: W, height: H * 0.42))
        topShade.anchorPoint = CGPoint(x: 0, y: 1); topShade.position = CGPoint(x: 0, y: H); titleL.addChild(topShade)
        let botShade = SKSpriteNode(texture: SKTexture(image: Hud.gradient(dark: false)), size: CGSize(width: W, height: H * 0.55))
        botShade.anchorPoint = .zero; titleL.addChild(botShade)
        let lw = min(W - 24 * U, 350 * U), lh = lw * 620 / 1200
        let logo = SKSpriteNode(texture: SKTexture(image: Tex.logo()), size: CGSize(width: lw, height: lh))
        logo.position = CGPoint(x: W / 2, y: H - safeTop - 20 * U - lh / 2)
        titleL.addChild(logo)
        logo.run(SKAction.repeatForever(SKAction.sequence([SKAction.moveBy(x: 0, y: 5 * U, duration: 1.6), SKAction.moveBy(x: 0, y: -5 * U, duration: 1.6)])))

        // the run card
        let by = safeBottom + 58 * U
        let cardR = CGRect(x: W / 2 - 112 * U, y: by + 92 * U, width: 224 * U, height: 104 * U)
        titleL.addChild(card(cardR, UIColor(red: 0.03, green: 0.07, blue: 0.16, alpha: 0.62), UIColor(white: 1, alpha: 0.5), radius: 18 * U))
        let no = label("RUN \(index + 1) OF \(RUNS.count)", 13 * U, "AvenirNext-Heavy", rgb(150, 214, 255))
        no.position = CGPoint(x: cardR.midX, y: cardR.maxY - 22 * U); titleL.addChild(no)
        let nm = label(name.uppercased(), 23 * U, "AvenirNext-Heavy")
        nm.position = CGPoint(x: cardR.midX, y: cardR.midY + 2 * U); titleL.addChild(shadowed(nm, 2))
        var line = "Not ridden yet"
        if let bt = best { line = "Best  " + Hud.clock(bt) }
        let bl = label(line, 14 * U, "AvenirNext-DemiBold", UIColor(white: 1, alpha: 0.9))
        bl.position = CGPoint(x: cardR.midX, y: cardR.minY + 22 * U); titleL.addChild(bl)
        // one dot for each run unlocked so far
        if open > 1 {
            let gap = min(14 * U, 230 * U / CGFloat(open - 1))
            let x0 = W / 2 - gap * CGFloat(open - 1) / 2
            for k in 0..<open {
                let d = SKShapeNode(circleOfRadius: (k == index ? 4.5 : (open > 12 ? 2 : 3)) * U)
                d.fillColor = UIColor(white: 1, alpha: k == index ? 1 : 0.45); d.strokeColor = .clear
                d.position = CGPoint(x: x0 + gap * CGFloat(k), y: cardR.minY - 14 * U)
                titleL.addChild(d)
            }
        }
        // power-ups: one filled round button each; locked ones are grey with a padlock
        let pb = 50 * U, pg = 14 * U
        let rowW = pb * CGFloat(PERKS.count) + pg * CGFloat(PERKS.count - 1)
        let rowY = cardR.maxY + 40 * U
        let head = label("POWER-UP", 12 * U, "AvenirNext-Heavy", UIColor.white)
        head.position = CGPoint(x: W / 2, y: rowY + pb + 14 * U); titleL.addChild(shadowed(head, 2))
        for (k, pk) in PERKS.enumerated() {
            let r = CGRect(x: W / 2 - rowW / 2 + CGFloat(k) * (pb + pg), y: rowY, width: pb, height: pb)
            let have = cleared >= pk.need
            let on = have && k == perk
            let fill = on ? rgb(255, 160, 36) : (have ? rgb(36, 124, 220) : UIColor(white: 0.22, alpha: 0.9))
            button("t.perk.\(k)", r, "", fill, size: 10 * U, into: titleL)
            let ic = SKSpriteNode(texture: SKTexture(image: Tex.glyph(pk.icon)), size: CGSize(width: 30 * U, height: 30 * U))
            ic.position = CGPoint(x: r.midX, y: r.midY); ic.alpha = have ? 1 : 0.3
            titleL.addChild(ic)
            if !have {
                let lock = SKSpriteNode(texture: SKTexture(image: Tex.glyph("\u{1F512}")), size: CGSize(width: 20 * U, height: 20 * U))
                lock.position = CGPoint(x: r.maxX - 8 * U, y: r.minY + 8 * U); titleL.addChild(lock)
            }
            if on {
                let ring = SKShapeNode(circleOfRadius: pb / 2 + 5 * U)
                ring.strokeColor = UIColor(red: 1, green: 0.9, blue: 0.5, alpha: 1); ring.lineWidth = 3 * U; ring.fillColor = .clear; ring.glowWidth = 3 * U
                ring.position = CGPoint(x: r.midX, y: r.midY); titleL.addChild(ring)
                ring.run(SKAction.repeatForever(SKAction.sequence([SKAction.scale(to: 1.12, duration: 0.5), SKAction.scale(to: 1.0, duration: 0.5)])))
                ic.run(SKAction.repeatForever(SKAction.sequence([SKAction.scale(to: 1.15, duration: 0.5), SKAction.scale(to: 1.0, duration: 0.5)])))
            }
        }
        var tip = "Clear Run 1 to earn your first power-up"
        var tipCol = UIColor(white: 0.92, alpha: 1)
        if perk >= 0 && perk < PERKS.count && cleared >= PERKS[perk].need {
            tip = PERKS[perk].name + "  \u{00B7}  " + PERKS[perk].blurb; tipCol = rgb(255, 214, 120)
        } else if cleared >= 1 { tip = "Tap a power-up to take it on this ride" }
        let tl = label(tip, 12 * U, "AvenirNext-DemiBold", tipCol)
        tl.position = CGPoint(x: W / 2, y: rowY - 20 * U); titleL.addChild(shadowed(tl, 2))
        let ar = 50 * U
        if index > 0 {
            button("t.prev", CGRect(x: cardR.minX - 12 * U - ar, y: cardR.midY - ar / 2, width: ar, height: ar), "\u{25C0}", rgb(36, 124, 220), size: 20 * U, into: titleL)
        }
        if index < open - 1 {
            button("t.next", CGRect(x: cardR.maxX + 12 * U, y: cardR.midY - ar / 2, width: ar, height: ar), "\u{25B6}", rgb(36, 124, 220), size: 20 * U, into: titleL)
        }
        button("t.play", CGRect(x: W / 2 - 115 * U, y: by, width: 230 * U, height: 66 * U), "\u{25B6}  RIDE", rgb(36, 124, 220), size: 28 * U, into: titleL)
        let foot = label("Slide to steer  \u{00B7}  pull down to brake", 12 * U, "AvenirNext-DemiBold", UIColor(white: 0.92, alpha: 1))
        foot.position = CGPoint(x: W / 2, y: safeBottom + 30 * U); titleL.addChild(foot)
    }

    // MARK: play HUD
    func showPlay(runNo: Int, name: String) {
        titleL.isHidden = true; panelL.isHidden = true; pauseL.isHidden = true
        playL.removeAllChildren(); clearButtons("h."); playL.isHidden = false
        let W = size.width, H = size.height, U = self.U
        let bar = SKSpriteNode(texture: SKTexture(image: Hud.gradient(dark: true)), size: CGSize(width: W, height: safeTop + 110 * U))
        bar.anchorPoint = CGPoint(x: 0, y: 1); bar.position = CGPoint(x: 0, y: H); playL.addChild(bar)
        let top = H - safeTop - 8 * U
        nameLbl = label("\(runNo)  \(name)", 12 * U, "AvenirNext-Bold"); nameLbl.horizontalAlignmentMode = .left; nameLbl.position = CGPoint(x: 14 * U, y: top - 10 * U); playL.addChild(nameLbl)
        fallsLbl = label("", 12 * U, "AvenirNext-DemiBold", rgb(200, 214, 240)); fallsLbl.horizontalAlignmentMode = .left; fallsLbl.position = CGPoint(x: 14 * U, y: top - 30 * U); playL.addChild(fallsLbl)
        timerLbl = label("", 30 * U); timerLbl.position = CGPoint(x: W / 2, y: top - 20 * U); playL.addChild(timerLbl)
        speedLbl = label("0", 26 * U); speedLbl.horizontalAlignmentMode = .right; speedLbl.position = CGPoint(x: W - 44 * U, y: top - 16 * U); playL.addChild(speedLbl)
        unitLbl = label("mph", 12 * U, "AvenirNext-DemiBold", rgb(200, 214, 240)); unitLbl.horizontalAlignmentMode = .left; unitLbl.position = CGPoint(x: W - 40 * U, y: top - 20 * U); playL.addChild(unitLbl)
        // how far down the mountain
        progW = W - 120 * U; progX = 60 * U
        let py = top - 52 * U
        let track = SKSpriteNode(color: UIColor(white: 1, alpha: 0.25), size: CGSize(width: progW, height: 4 * U)); track.anchorPoint = CGPoint(x: 0, y: 0.5); track.position = CGPoint(x: progX, y: py); playL.addChild(track)
        progFill = SKSpriteNode(color: rgb(150, 214, 255), size: CGSize(width: progW, height: 4 * U)); progFill.anchorPoint = CGPoint(x: 0, y: 0.5); progFill.position = CGPoint(x: progX, y: py); progFill.xScale = 0.001; playL.addChild(progFill)
        progDot = SKShapeNode(circleOfRadius: 6 * U); progDot.fillColor = BLOB_COLOR; progDot.strokeColor = .white; progDot.lineWidth = 1.5; progDot.position = CGPoint(x: progX, y: py); playL.addChild(progDot)
        let flag = label("\u{2691}", 14 * U); flag.position = CGPoint(x: progX + progW + 12 * U, y: py + 2 * U); playL.addChild(flag)
        let pr = CGRect(x: 12 * U, y: top - 108 * U, width: 44 * U, height: 44 * U)
        let pb = SKShapeNode(circleOfRadius: 20 * U); pb.fillColor = UIColor(white: 0, alpha: 0.35); pb.strokeColor = UIColor(white: 1, alpha: 0.4); pb.position = CGPoint(x: pr.midX, y: pr.midY); playL.addChild(pb)
        for sd: CGFloat in [-1, 1] { let r = SKShapeNode(rect: CGRect(x: sd * 5 * U - 2.5 * U, y: -7 * U, width: 5 * U, height: 14 * U), cornerRadius: 1.5); r.fillColor = .white; r.strokeColor = .clear; pb.addChild(r) }
        buttons.append(("h.pause", pr))
        hintLbl = label("Slide to steer  \u{00B7}  pull down to brake", 16 * U, "AvenirNext-Bold"); hintLbl.position = CGPoint(x: W / 2, y: safeBottom + 110 * U)
        hintN = shadowed(hintLbl, 2); playL.addChild(hintN)
        countLbl = label("", 110 * U); countLbl.position = CGPoint(x: W / 2, y: H * 0.62)
        countN = shadowed(countLbl, 6); playL.addChild(countN); countN.isHidden = true
        let bl = label("BRAKE", 15 * U, "AvenirNext-Heavy", rgb(255, 120, 100)); bl.position = CGPoint(x: W / 2, y: safeBottom + 60 * U)
        brakeN = shadowed(bl, 2); playL.addChild(brakeN); brakeN.isHidden = true
        lastTimer = ""; lastSpeed = -1; lastFalls = -1; lastCount = -9; timerHot = false
        let a = label("RUN \(runNo)", 16 * U, "AvenirNext-Bold", UIColor(white: 0.92, alpha: 1)); a.position = CGPoint(x: W / 2, y: H * 0.78 + 30 * U)
        let b = label(name.uppercased(), 32 * U); b.position = CGPoint(x: W / 2, y: H * 0.78)
        let bn = SKNode(); bn.addChild(shadowed(a, 2)); bn.addChild(shadowed(b, 4)); playL.addChild(bn)
        bn.alpha = 0
        bn.run(SKAction.sequence([SKAction.fadeIn(withDuration: 0.3), SKAction.wait(forDuration: 2.6), SKAction.fadeOut(withDuration: 0.6)]))
    }

    /// count: 3, 2, 1 before the start, 0 once riding.
    func updatePlay(left: Float, speed: Float, falls: Int, progress: Float, count: Int, braking: Bool, moved: Bool) {
        let t = left > 3600 ? "" : Hud.clock(max(0, left))
        if t != lastTimer { timerLbl.text = t; lastTimer = t }
        if left < 10 { timerHot = true; timerLbl.fontColor = UIColor(red: 1, green: 0.35 + 0.3 * CGFloat(abs(sin(Double(left) * 6))), blue: 0.3, alpha: 1) }
        else if timerHot { timerHot = false; timerLbl.fontColor = .white }
        let mph = Int((speed * 2.237).rounded())
        if mph != lastSpeed { lastSpeed = mph; speedLbl.text = "\(mph)" }
        if falls != lastFalls { lastFalls = falls; fallsLbl.text = falls == 0 ? "" : "Wipeouts \(falls)" }
        let pr = CGFloat(max(0, min(1, progress)))
        progFill.xScale = max(0.001, pr)
        progDot.position.x = progX + progW * pr
        if count != lastCount {
            lastCount = count
            countN.isHidden = count <= 0
            if count > 0 {
                countLbl.text = "\(count)"
                if let sh = countN.children.first as? SKLabelNode { sh.text = "\(count)" }
                countN.setScale(1.5); countN.run(SKAction.scale(to: 1, duration: 0.25))
            }
        }
        hintN.isHidden = moved
        brakeN.isHidden = !braking
    }

    func toast(_ s: String, _ color: UIColor, big: Bool = false) {
        let W = size.width, H = size.height, U = self.U
        let l = label(s, (big ? 54 : 24) * U, "AvenirNext-Heavy", color)
        let n = shadowed(l, 3); n.position = CGPoint(x: W / 2, y: H * 0.64); n.setScale(0.6)
        toastL.addChild(n)
        n.run(SKAction.sequence([SKAction.group([SKAction.scale(to: 1, duration: 0.15), SKAction.moveBy(x: 0, y: 30 * U, duration: 1.1)]), SKAction.fadeOut(withDuration: 0.3), SKAction.removeFromParent()]))
    }

    // MARK: panels
    func showPanel(_ title: String, _ lines: [String], _ color: UIColor, tap: String = "CONTINUE") {
        panelL.removeAllChildren(); panelL.isHidden = false
        let W = size.width, H = size.height, U = self.U
        let r = CGRect(x: W / 2 - 150 * U, y: H / 2 - 110 * U, width: 300 * U, height: 220 * U)
        panelL.addChild(card(r, UIColor(red: 0.04, green: 0.07, blue: 0.16, alpha: 0.88), UIColor(white: 1, alpha: 0.35), radius: 24 * U))
        let t = label(title, 30 * U, "AvenirNext-Heavy", color); t.position = CGPoint(x: W / 2, y: r.maxY - 46 * U); panelL.addChild(shadowed(t, 3))
        for (k, s) in lines.enumerated() {
            let l = label(s, 16 * U, s.hasPrefix("NEW ") ? "AvenirNext-Heavy" : "AvenirNext-DemiBold", s.hasPrefix("NEW ") ? rgb(255, 214, 74) : UIColor(white: 0.92, alpha: 1)); l.position = CGPoint(x: W / 2, y: r.maxY - 94 * U - CGFloat(k) * 26 * U); panelL.addChild(l)
        }
        let br = CGRect(x: W / 2 - 120 * U, y: r.minY - 26 * U, width: 240 * U, height: 52 * U)
        panelL.addChild(card(br, rgb(36, 124, 220), UIColor(white: 1, alpha: 0.55), radius: 26 * U))
        let tp = label(tap, 18 * U, "AvenirNext-Heavy"); tp.position = CGPoint(x: W / 2, y: br.midY - 1); panelL.addChild(shadowed(tp, 2))
        panelL.alpha = 0; panelL.run(SKAction.fadeIn(withDuration: 0.25))
    }
    func hidePanel() { panelL.isHidden = true; panelL.removeAllChildren() }

    func showPause(music: Bool, sound: Bool, vib: Bool) {
        pauseL.removeAllChildren(); clearButtons("p."); pauseL.isHidden = false
        let W = size.width, H = size.height, U = self.U
        let dim = SKSpriteNode(color: UIColor(white: 0, alpha: 0.5), size: CGSize(width: W, height: H)); dim.anchorPoint = .zero; pauseL.addChild(dim)
        let rows = [("p.resume", "Resume"), ("p.restart", "Restart run"), ("p.music", "Music: " + (music ? "on" : "off")), ("p.sound", "Sound: " + (sound ? "on" : "off")), ("p.vib", "Vibration: " + (vib ? "on" : "off")), ("p.quit", "Quit to title")]
        let rh = 54 * U, total = rh * CGFloat(rows.count) + 70 * U
        let r = CGRect(x: W / 2 - 145 * U, y: H / 2 - total / 2, width: 290 * U, height: total)
        pauseL.addChild(card(r, UIColor(red: 0.05, green: 0.08, blue: 0.18, alpha: 0.94), UIColor(white: 1, alpha: 0.3), radius: 24 * U))
        let t = label("PAUSED", 24 * U); t.position = CGPoint(x: W / 2, y: r.maxY - 34 * U); pauseL.addChild(t)
        for (k, it) in rows.enumerated() {
            let rr = CGRect(x: r.minX + 18 * U, y: r.maxY - 70 * U - CGFloat(k + 1) * rh + 6 * U, width: r.width - 36 * U, height: rh - 10 * U)
            button(it.0, rr, it.1, k == 0 ? rgb(36, 124, 220) : UIColor(white: 1, alpha: 0.1), size: 17 * U, into: pauseL)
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
}
