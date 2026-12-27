import UIKit
import CoreText

@main
final class AppDelegate: UIResponder, UIApplicationDelegate {
    func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
        return true
    }
    func application(_ application: UIApplication, configurationForConnecting connectingSceneSession: UISceneSession, options: UIScene.ConnectionOptions) -> UISceneConfiguration {
        let cfg = UISceneConfiguration(name: "Default", sessionRole: connectingSceneSession.role)
        cfg.delegateClass = SceneDelegate.self
        return cfg
    }
}

final class SceneDelegate: UIResponder, UIWindowSceneDelegate {
    var window: UIWindow?
    func scene(_ scene: UIScene, willConnectTo session: UISceneSession, options connectionOptions: UIScene.ConnectionOptions) {
        guard let ws = scene as? UIWindowScene else { return }
        let w = UIWindow(windowScene: ws)
        w.rootViewController = GameViewController()
        w.makeKeyAndVisible()
        window = w
    }
    func sceneWillResignActive(_ scene: UIScene) { (window?.rootViewController as? GameViewController)?.setActive(false) }
    func sceneDidBecomeActive(_ scene: UIScene) { (window?.rootViewController as? GameViewController)?.setActive(true) }
}

/// A round button that reports the moment it is pressed and the moment it is let go.
final class HoldButton: UIButton {
    var down: () -> Void = { }
    var up: () -> Void = { }
    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) { super.touchesBegan(touches, with: event); alpha = 0.75; down() }
    override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) { super.touchesEnded(touches, with: event); alpha = 1; up() }
    override func touchesCancelled(_ touches: Set<UITouch>, with event: UIEvent?) { super.touchesCancelled(touches, with: event); alpha = 1; up() }
}

/// The whole app: the picture the game draws, the three buttons over it, and the menus.
final class GameViewController: UIViewController {
    private let stage = UIView()
    private var link: CADisplayLink?
    private var booted = false
    private var active = true
    private var curW = 0.0, curH = 0.0, curDpr = 2.0
    private var slow = 0, fast = 0
    private var padTouch: UITouch?
    private let hapLight = UIImpactFeedbackGenerator(style: .light)
    private let hapMedium = UIImpactFeedbackGenerator(style: .medium)
    private let hapHeavy = UIImpactFeedbackGenerator(style: .heavy)
    private var lastCoins = 0.0, lastAmmo = 6.0, lastShake = 0.0

    private let coinBtn = HoldButton(type: .custom)
    private let gunBtn = HoldButton(type: .custom)
    private let pauseBtn = UIButton(type: .custom)

    private let shade = UIView()
    private let card = UIView()
    private let titleBox = UIView()
    private let titleLabel = UILabel()
    private let subLabel = UILabel()
    private var cardViews: [UIView] = []
    private var shownScreen = ""
    private let curtain = UIView()
    private var demo = ""
    private var demoT = 0.0

    override var prefersStatusBarHidden: Bool { return true }
    override var prefersHomeIndicatorAutoHidden: Bool { return true }
    override var supportedInterfaceOrientations: UIInterfaceOrientationMask { return .landscape }
    override var preferredScreenEdgesDeferringSystemGestures: UIRectEdge { return .all }

    private func rye(_ size: CGFloat) -> UIFont {
        return UIFont(name: "Rye-Regular", size: size) ?? UIFont(name: "Georgia-Bold", size: size) ?? UIFont.boldSystemFont(ofSize: size)
    }
    private func col(_ hex: UInt32, _ a: CGFloat = 1) -> UIColor {
        return UIColor(red: CGFloat((hex >> 16) & 255) / 255, green: CGFloat((hex >> 8) & 255) / 255, blue: CGFloat(hex & 255) / 255, alpha: a)
    }
    /// The face of a round button: a dollar in a ring for the coin, a revolver for the gun.
    private func face(_ name: String, _ d: CGFloat) -> UIImage {
        let r = UIGraphicsImageRenderer(size: CGSize(width: d, height: d))
        return r.image { ctx in
            let g = ctx.cgContext
            if name == "coin" {
                let ink = col(0x8a5a10)
                g.setStrokeColor(ink.cgColor); g.setLineWidth(d * 0.045)
                g.strokeEllipse(in: CGRect(x: d * 0.27, y: d * 0.27, width: d * 0.46, height: d * 0.46))
                let font = UIFont.systemFont(ofSize: d * 0.36, weight: .heavy)
                let str = NSAttributedString(string: "$", attributes: [.font: font, .foregroundColor: ink])
                let sz = str.size()
                str.draw(at: CGPoint(x: (d - sz.width) / 2, y: (d - sz.height) / 2))
            } else {
                let u = d / 62
                g.translateBy(x: d / 2, y: d / 2)
                g.setFillColor(col(0x2a1e18).cgColor)
                g.fill(CGRect(x: -13 * u, y: -7 * u, width: 27 * u, height: 6.5 * u))
                g.fill(CGRect(x: 12 * u, y: -9 * u, width: 2.5 * u, height: 3 * u))
                let grip = UIBezierPath()
                grip.move(to: CGPoint(x: -13 * u, y: -2 * u)); grip.addLine(to: CGPoint(x: -5 * u, y: -2 * u))
                grip.addLine(to: CGPoint(x: -8 * u, y: 10 * u)); grip.addLine(to: CGPoint(x: -15 * u, y: 10 * u)); grip.close()
                g.addPath(grip.cgPath); g.fillPath()
                g.setStrokeColor(col(0x2a1e18).cgColor); g.setLineWidth(1.6 * u)
                g.addArc(center: CGPoint(x: -1 * u, y: 0), radius: 4 * u, startAngle: 0, endAngle: .pi, clockwise: false)
                g.strokePath()
            }
        }
    }
    private func round(_ b: UIButton, _ d: CGFloat, _ a: UInt32, _ z: UInt32, _ iconName: String) {
        b.frame = CGRect(x: 0, y: 0, width: d, height: d)
        let g = CAGradientLayer()
        g.type = .radial
        g.colors = [col(a).cgColor, col(z).cgColor]
        g.startPoint = CGPoint(x: 0.35, y: 0.3); g.endPoint = CGPoint(x: 1.05, y: 1.05)
        g.frame = b.bounds; g.cornerRadius = d / 2
        b.layer.insertSublayer(g, at: 0)
        b.layer.cornerRadius = d / 2
        b.layer.shadowColor = UIColor.black.cgColor; b.layer.shadowOpacity = 0.45; b.layer.shadowRadius = 6; b.layer.shadowOffset = CGSize(width: 0, height: 4)
        b.layer.borderColor = col(0x2a1408, 0.55).cgColor; b.layer.borderWidth = 2
        let iv = UIImageView(image: face(iconName, d))
        iv.frame = b.bounds; iv.isUserInteractionEnabled = false
        b.addSubview(iv)
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .black
        view.isMultipleTouchEnabled = true
        if let url = Bundle.main.url(forResource: "Rye", withExtension: "ttf") { CTFontManagerRegisterFontsForURL(url as CFURL, .process, nil) }
        for a in ProcessInfo.processInfo.arguments where a.hasPrefix("-demo-") { demo = String(a.dropFirst(6)) }

        stage.isUserInteractionEnabled = false
        stage.layer.contentsGravity = .resize
        stage.layer.minificationFilter = .linear
        stage.layer.magnificationFilter = .linear
        view.addSubview(stage)

        round(coinBtn, 76, 0xffe48a, 0xc88a22, "coin")
        round(gunBtn, 62, 0xe9e2d2, 0x8a8478, "gun")
        coinBtn.accessibilityLabel = "Toss a coin"; gunBtn.accessibilityLabel = "Fire"
        coinBtn.down = { [weak self] in self?.press(true) }
        coinBtn.up = { HOLD.coinB = false }
        gunBtn.down = { [weak self] in self?.press(false) }
        gunBtn.up = { HOLD.gunB = false }
        view.addSubview(coinBtn); view.addSubview(gunBtn)
        coinBtn.isHidden = true; gunBtn.isHidden = true; pauseBtn.isHidden = true

        pauseBtn.frame = CGRect(x: 0, y: 0, width: 40, height: 40)
        pauseBtn.backgroundColor = col(0xf1e3bd)
        pauseBtn.layer.cornerRadius = 20
        pauseBtn.layer.borderColor = col(0x2a1408, 0.5).cgColor; pauseBtn.layer.borderWidth = 1.5
        for dx in [13.0, 22.0] {
            let bar = UIView(frame: CGRect(x: dx, y: 11, width: 5, height: 18))
            bar.backgroundColor = col(0x2a1408); bar.layer.cornerRadius = 1.5; bar.isUserInteractionEnabled = false
            pauseBtn.addSubview(bar)
        }
        pauseBtn.accessibilityLabel = "Pause"
        pauseBtn.addTarget(self, action: #selector(pauseTapped), for: .touchUpInside)
        view.addSubview(pauseBtn)

        shade.backgroundColor = UIColor(red: 0.08, green: 0.04, blue: 0.02, alpha: 0.62)
        shade.isHidden = true
        view.addSubview(shade)
        card.backgroundColor = col(0x2a1a10, 0.94)
        card.layer.cornerRadius = 16
        card.layer.borderColor = col(0xd8a850).cgColor; card.layer.borderWidth = 2
        card.layer.shadowColor = UIColor.black.cgColor; card.layer.shadowOpacity = 0.7; card.layer.shadowRadius = 22; card.layer.shadowOffset = CGSize(width: 0, height: 10)
        card.isHidden = true
        view.addSubview(card)

        titleBox.isHidden = true
        view.addSubview(titleBox)
        titleLabel.text = "DUSTFALL IV"
        titleLabel.textAlignment = .center
        titleLabel.textColor = col(0xffe2a0)
        titleLabel.layer.shadowColor = UIColor.black.cgColor; titleLabel.layer.shadowOpacity = 0.9; titleLabel.layer.shadowRadius = 8; titleLabel.layer.shadowOffset = CGSize(width: 0, height: 4)
        titleLabel.adjustsFontSizeToFitWidth = true; titleLabel.minimumScaleFactor = 0.4
        titleBox.addSubview(titleLabel)
        subLabel.text = "—  The Iron Road  —"
        subLabel.textAlignment = .center
        subLabel.textColor = col(0xf6d9b0)
        subLabel.layer.shadowColor = UIColor.black.cgColor; subLabel.layer.shadowOpacity = 0.9; subLabel.layer.shadowRadius = 4; subLabel.layer.shadowOffset = CGSize(width: 0, height: 2)
        titleBox.addSubview(subLabel)

        curtain.backgroundColor = .black
        curtain.isUserInteractionEnabled = false
        view.addSubview(curtain)
        uiChanged = { [weak self] in self?.refreshScreen() }
        let dl = CADisplayLink(target: self, selector: #selector(tick(_:)))
        dl.add(to: .main, forMode: .common)
        link = dl
    }

    private func press(_ coin: Bool) {
        audioStart()
        if G.mode == "duel" { duelTap(); return }
        if G.cine !== NIL { skipCine(); return }
        if coin { HOLD.coinB = true; PRESS.coinB = true } else { HOLD.gunB = true; PRESS.gunB = true }
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        let b = view.bounds
        if b.width < 50 || b.height < 50 || b.width < b.height { return }
        stage.frame = b
        let w = Double(b.width), h = Double(b.height)
        SAFE_L = Double(view.safeAreaInsets.left); SAFE_R = Double(view.safeAreaInsets.right)
        if !booted {
            booted = true
            curW = w; curH = h
            curDpr = min(2, Double(view.window?.screen.scale ?? UIScreen.main.scale))
            boot(w, h, curDpr)
            UIView.animate(withDuration: 0.9, delay: 0.15, options: [.curveEaseOut], animations: { self.curtain.alpha = 0 }, completion: { _ in self.curtain.removeFromSuperview() })
            runDemo()
        } else if w != curW || h != curH {
            curW = w; curH = h
            resize(w, h, curDpr)
        }
        let sr = view.safeAreaInsets.right, sb = view.safeAreaInsets.bottom
        coinBtn.center = CGPoint(x: b.width - 18 - 38 - sr, y: b.height - 22 - 38 - sb * 0.4)
        gunBtn.center = CGPoint(x: coinBtn.center.x - 38 - 14 - 31, y: b.height - 20 - 31 - sb * 0.4)
        pauseBtn.frame.origin = CGPoint(x: b.width - 12 - 40 - sr, y: 10)
        GUNRECT = Ent.mk { $0.x = Double(self.gunBtn.center.x); $0.y = Double(self.gunBtn.center.y); $0.r = 31 }
        shade.frame = b
        curtain.frame = b
        layoutCard()
        refreshScreen()
    }

    func setActive(_ on: Bool) {
        active = on
        if !on && booted { leaveApp() }
        if on { audioMute(G.mute) }
    }

    // ---------- touches on the picture: a thumb on the left rides, a tap skips a scene, fires in a duel, or picks a window
    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard booted, shownScreen == "play", let t = touches.first else { return }
        audioStart()
        let p = t.location(in: view)
        if G.mode == "gallery" { if G.cine !== NIL { skipCine() } else { galleryTap(Double(p.x), Double(p.y)) }; return }
        if G.mode == "duel" { duelTap(); return }
        if G.mode != "play" { return }
        if G.cine !== NIL { skipCine(); return }
        if Double(p.x) < W * 0.6 && padTouch == nil {
            padTouch = t
            PAD.on = true; PAD.x0 = Double(p.x); PAD.y0 = Double(p.y); PAD.dx = 0
        }
    }
    override func touchesMoved(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let t = padTouch, touches.contains(t) else { return }
        let x = Double(t.location(in: view).x)
        PAD.dx = x - PAD.x0
        if abs(PAD.dx) > 70 { PAD.x0 = x - (PAD.dx > 0 ? 70 : -70) }
    }
    override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) { endPad(touches) }
    override func touchesCancelled(_ touches: Set<UITouch>, with event: UIEvent?) { endPad(touches) }
    private func endPad(_ touches: Set<UITouch>) {
        if let t = padTouch, touches.contains(t) { padTouch = nil; PAD.on = false; PAD.dx = 0 }
    }

    // ---------- menus
    private func button(_ title: String, _ sel: Selector, tag: Int = 0) -> UIButton {
        let b = UIButton(type: .custom)
        b.setTitle(title, for: .normal)
        b.setTitleColor(col(0x2a1408), for: .normal)
        b.setTitleColor(col(0x2a1408, 0.45), for: .disabled)
        b.titleLabel?.font = rye(17)
        b.titleLabel?.adjustsFontSizeToFitWidth = true
        b.backgroundColor = col(0xf2b84c)
        b.layer.cornerRadius = 12
        b.layer.borderColor = col(0x7a4a14).cgColor; b.layer.borderWidth = 1.5
        b.titleLabel?.layer.shadowColor = col(0xfff0c0).cgColor; b.titleLabel?.layer.shadowOpacity = 0.7; b.titleLabel?.layer.shadowRadius = 0; b.titleLabel?.layer.shadowOffset = CGSize(width: 0, height: 1)
        b.layer.shadowColor = col(0x7a4a14).cgColor; b.layer.shadowOpacity = 1; b.layer.shadowRadius = 0; b.layer.shadowOffset = CGSize(width: 0, height: 4)
        b.tag = tag
        b.addTarget(self, action: sel, for: .touchUpInside)
        return b
    }
    private func label(_ text: String, _ size: CGFloat, _ color: UInt32, display: Bool = false) -> UILabel {
        let l = UILabel()
        l.text = text
        l.font = display ? rye(size) : (UIFont(name: "Georgia", size: size) ?? UIFont.systemFont(ofSize: size))
        l.textColor = col(color)
        l.textAlignment = .center
        l.numberOfLines = 0
        l.adjustsFontSizeToFitWidth = true; l.minimumScaleFactor = 0.6
        return l
    }
    private func clearCard() { for v in cardViews { v.removeFromSuperview() }; cardViews = [] }
    private func put(_ v: UIView, _ into: UIView, _ frame: CGRect) { v.frame = frame; into.addSubview(v); cardViews.append(v) }
    private func layoutCard() {
        let b = view.bounds
        titleBox.frame = b
        titleLabel.font = rye(min(64, b.height * 0.17))
        titleLabel.frame = CGRect(x: 20, y: b.height * 0.12, width: b.width - 40, height: b.height * 0.24)
        subLabel.font = rye(min(20, b.height * 0.055))
        subLabel.frame = CGRect(x: 20, y: titleLabel.frame.maxY - 6, width: b.width - 40, height: 28)
    }
    private func refreshScreen() {
        if !booted { return }
        let s = uiScreen, b = view.bounds
        let inGame = s == "play"
        _ = inGame
        if s == shownScreen { return }
        let was = shownScreen
        shownScreen = s
        clearCard()
        padTouch = nil; PAD.on = false; HOLD.coinB = false; HOLD.gunB = false
        if s == "burn" {
            UIView.animate(withDuration: 1.0, animations: { self.titleBox.alpha = 0 }, completion: { _ in self.titleBox.isHidden = true; self.titleBox.alpha = 1 })
            return
        }
        titleBox.layer.removeAllAnimations()
        titleBox.alpha = 1
        titleBox.isHidden = s != "title"
        shade.isHidden = !(s == "pause" || s == "map" || s == "won")
        card.isHidden = shade.isHidden
        if s == "title" {
            let bh: CGFloat = 48, gap: CGFloat = 16
            let has = readSave()
            let bw: CGFloat = 190, cwid: CGFloat = min(330, b.width * 0.42)
            let total = has ? cwid + bw + gap : bw
            var x = (b.width - total) / 2
            let y = min(b.height - bh - 30, b.height * 0.72)
            if has { put(button(continueLabel(), #selector(contTapped)), titleBox, CGRect(x: x, y: y, width: cwid, height: bh)); x += cwid + gap }
            put(button("New game", #selector(newTapped)), titleBox, CGRect(x: x, y: y, width: bw, height: bh))
        } else if s == "pause" {
            let cw = min(b.width - 60, 460), ch = min(b.height - 30, 250)
            card.frame = CGRect(x: (b.width - cw) / 2, y: (b.height - ch) / 2, width: cw, height: ch)
            put(label("Paused", 24, 0xffe2a0, display: true), card, CGRect(x: 10, y: 14, width: cw - 20, height: 34))
            let bw = (cw - 60) / 2, bh: CGFloat = 46
            put(button("Ride on", #selector(resumeTapped)), card, CGRect(x: 20, y: 66, width: bw, height: bh))
            put(button("Territory", #selector(mapTapped)), card, CGRect(x: 40 + bw, y: 66, width: bw, height: bh))
            put(button(G.mute ? "Sound is off" : "Sound is on", #selector(soundTapped)), card, CGRect(x: 20, y: 66 + bh + 22, width: bw, height: bh))
            put(button("Title screen", #selector(quitTapped)), card, CGRect(x: 40 + bw, y: 66 + bh + 22, width: bw, height: bh))
        } else if s == "map" {
            let rows = mapRows()
            let cw = min(b.width - 40, 620), rowH: CGFloat = min(52, (b.height - 110) / CGFloat(max(1, rows.count)))
            let ch = 56 + CGFloat(rows.count) * (rowH + 8) + 56
            card.frame = CGRect(x: (b.width - cw) / 2, y: max(6, (b.height - ch) / 2), width: cw, height: min(ch, b.height - 12))
            put(label("Territory", 22, 0xffe2a0, display: true), card, CGRect(x: 10, y: 10, width: cw - 20, height: 32))
            for (i, r) in rows.enumerated() {
                let y = 50 + CGFloat(i) * (rowH + 8)
                let bt = button(r.0, #selector(placeTapped(_:)), tag: i)
                bt.isEnabled = r.3
                bt.backgroundColor = r.3 ? col(0xf2b84c) : col(0x8a7a5c)
                put(bt, card, CGRect(x: 16, y: y, width: cw * 0.42, height: rowH - 4))
                let info = label(r.1 + "\n" + r.2, 12.5, 0xf1e3bd)
                info.textAlignment = .left
                put(info, card, CGRect(x: 28 + cw * 0.42, y: y - 2, width: cw * 0.58 - 44, height: rowH))
            }
            put(button("Back", #selector(mapBackTapped)), card, CGRect(x: (cw - 160) / 2, y: card.frame.height - 54, width: 160, height: 42))
        } else if s == "won" {
            let cw = min(b.width - 60, 520), ch = min(b.height - 30, 240)
            card.frame = CGRect(x: (b.width - cw) / 2, y: (b.height - ch) / 2, width: cw, height: ch)
            put(label("The line is open", 26, 0xffe2a0, display: true), card, CGRect(x: 10, y: 16, width: cw - 20, height: 38))
            put(label("Two towns built, a hideout burned, and Whitewater taken back, window by window. Dustfall IV, end of the line.", 15, 0xf1e3bd), card, CGRect(x: 24, y: 62, width: cw - 48, height: ch - 62 - 74))
            put(button("Stay a while", #selector(stayTapped)), card, CGRect(x: (cw - 200) / 2, y: ch - 62, width: 200, height: 46))
        }
        _ = was
    }
    @objc private func pauseTapped() { audioStart(); SFX.ui(); openPause() }
    @objc private func resumeTapped() { SFX.ui(); closePause() }
    @objc private func mapTapped() { SFX.ui(); openMap() }
    @objc private func mapBackTapped() { SFX.ui(); uiScreen = "pause"; refreshScreen() }
    @objc private func soundTapped() { toggleMute(); SFX.ui(); shownScreen = ""; refreshScreen() }
    @objc private func quitTapped() { SFX.ui(); quitToTitle() }
    @objc private func stayTapped() { SFX.ui(); stayAfterWin() }
    @objc private func newTapped() { audioStart(); SFX.ui(); newFromTitle() }
    @objc private func contTapped() { audioStart(); SFX.ui(); continueFromTitle() }
    @objc private func placeTapped(_ b: UIButton) { mapPick(b.tag) }

    // ---------- test scenes for simulator screenshots: launch with -demo-<name>
    private func runDemo() {
        if demo == "" { return }
        G.mute = true
        if demo == "title" { return }
        newGame(); hideAll(); G.cine = NIL; G.fade = 0
        let lv: [String: Double]
        switch demo {
        case "build": lv = ["hall": 2, "store": 2, "sheriff": 1, "wallW": 1, "wallE": 1, "saloon": 1]
        case "start": lv = ["hall": 1]
        default: lv = ["hall": 4, "store": 3, "sheriff": 3, "wallW": 2, "wallE": 2, "saloon": 3, "ranch": 2, "smith": 2, "towerW": 1, "towerE": 1, "stable": 2, "bank": 2, "church": 2, "mansion": 2, "station": 2]
        }
        for (k, v) in lv { T.b[k].lvl = v; if k.hasPrefix("wall") { T.b[k].hp = wallMax(k) } }
        G.coins = 14
        for _ in 0..<6 { _ = addPerson("idle", rnd(-300, 300)) }
        for _ in 0..<3 { setJob(addPerson("idle", rnd(-200, 200)), "builder") }
        for _ in 0..<3 { setJob(addPerson("idle", rnd(-200, 200)), "deputy") }
        switch demo {
        case "build": T.b.saloon.build = true; T.b.saloon.prog = 0.55; T.queue.append("saloon"); P.x = -420; T.tod = 0.3
        case "night": T.tod = 0.74; P.x = 200
        case "raid": T.tod = 0.72; P.x = 1380; T.day = 5; planRaid()
        case "hideout": G.opened = 2; travel(1, "west")
        case "gallery": G.opened = 4; travel(3, "west")
        case "pause": P.x = 0; T.tod = 0.3
        default: P.x = -120; T.tod = 0.3
        }
        G.cam.x = P.x
    }

    @objc private func tick(_ l: CADisplayLink) {
        if !booted || !active { return }
        let t0 = CACurrentMediaTime()
        if demo != "" {
            demoT += 1.0 / 60
            if G.cine !== NIL && demoT > 1.2 { skipCine() }
            if demo == "raid" || demo == "hideout" { PRESS.gunB = Int(demoT * 60) % 20 == 0 }
            if demo == "pause" && demoT > 2 && uiScreen == "play" { openPause() }
        }
        hostFrame(l.timestamp * 1000)
        stage.layer.contents = C.image()
        refreshButtons()
        // a tap in the hand for a coin spent, a shot fired, and anything that shakes the street
        if G.mode == "play" || G.mode == "gallery" || G.mode == "duel" {
            let ammo = G.gal !== NIL ? G.gal.ammo : P.ammo
            if G.coins < lastCoins { hapLight.impactOccurred() }
            if ammo < lastAmmo { hapMedium.impactOccurred() }
            if G.cam.shake > 5 && lastShake <= 5 { hapHeavy.impactOccurred() }
            lastAmmo = ammo
        }
        lastCoins = G.coins; lastShake = G.cam.shake
        // a picture too slow to draw is drawn with fewer pixels; one drawn with room to spare gets them back
        let ms = (CACurrentMediaTime() - t0) * 1000
        if ms > 21 { slow += 1; fast = 0 } else if ms < 9 { fast += 1; slow = max(0, slow - 1) } else { slow = max(0, slow - 1); fast = 0 }
        if slow > 45 && curDpr > 1 { slow = 0; fast = 0; curDpr = max(1, curDpr - 0.25); resize(curW, curH, curDpr) }
    }
    private var lastButtons = false, lastPause = false
    private func refreshButtons() {
        let inGame = uiScreen == "play"
        let buttons = inGame && !uiCineOn && !uiGalOn && G.mode != "title" && G.duel === NIL
        let pause = inGame && !uiCineOn && G.mode != "title"
        if buttons != lastButtons { lastButtons = buttons; coinBtn.isHidden = !buttons; gunBtn.isHidden = !buttons }
        if pause != lastPause { lastPause = pause; pauseBtn.isHidden = !pause }
    }
}
