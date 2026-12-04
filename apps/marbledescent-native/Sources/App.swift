import UIKit
import SceneKit
import SpriteKit

@main
final class AppDelegate: UIResponder, UIApplicationDelegate {
    var window: UIWindow?
    func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
        let w = UIWindow(frame: UIScreen.main.bounds)
        w.rootViewController = GameViewController()
        w.makeKeyAndVisible()
        window = w
        return true
    }
    func applicationWillResignActive(_ application: UIApplication) {
        (window?.rootViewController as? GameViewController)?.background()
    }
    func applicationDidBecomeActive(_ application: UIApplication) {
        (window?.rootViewController as? GameViewController)?.foreground()
    }
}

enum Screen { case title, play, clear, over, win }

final class GameViewController: UIViewController {
    private let scn = SCNView()
    private let skv = SKView()
    private var hud: Hud!
    private let sound = Sound()
    private var world: World?
    private var game: Game?
    private let levels = parseLevels(LEVEL_TEXT)
    private var screen: Screen = .title
    private var paused = false
    private var li = 0
    private var score = 0
    private var carry: Float = 0
    private var link: CADisplayLink?
    private var last: CFTimeInterval = 0
    private var stickTouch: UITouch?
    private var stickO = CGPoint.zero, stickC = CGPoint.zero
    private var botDrive = false
    private var freezeS: Float = -1   // test shots: stop the action once the blob passes this point
    private var lastTick = -1
    private var panelGuard: Float = 0
    // frame-rate watch: lowers effects when rendering runs slow
    private let frameLock = NSLock()
    private var lastRender: TimeInterval = 0
    private var renderDt: Double = 1.0 / 60
    private var slowT: Float = 0
    private var quality = 0
    private var watchFrames = true

    private let tapL = UIImpactFeedbackGenerator(style: .light)
    private let tapM = UIImpactFeedbackGenerator(style: .medium)
    private let tapH = UIImpactFeedbackGenerator(style: .heavy)

    private var cleared: Int { get { UserDefaults.standard.integer(forKey: "md.cleared") } set { UserDefaults.standard.set(newValue, forKey: "md.cleared") } }
    private var skin: Int { get { UserDefaults.standard.integer(forKey: "md.skin") } set { UserDefaults.standard.set(newValue, forKey: "md.skin") } }
    private var musicOn: Bool { get { !UserDefaults.standard.bool(forKey: "md.musicOff") } set { UserDefaults.standard.set(!newValue, forKey: "md.musicOff"); sound.musicOn = newValue } }
    private var sfxOn: Bool { get { !UserDefaults.standard.bool(forKey: "md.sfxOff") } set { UserDefaults.standard.set(!newValue, forKey: "md.sfxOff"); sound.sfxOn = newValue } }
    private var vibOn: Bool { get { !UserDefaults.standard.bool(forKey: "md.vibOff") } set { UserDefaults.standard.set(!newValue, forKey: "md.vibOff") } }

    override var prefersStatusBarHidden: Bool { return true }
    override var prefersHomeIndicatorAutoHidden: Bool { return true }
    override var supportedInterfaceOrientations: UIInterfaceOrientationMask { return .portrait }
    override var preferredScreenEdgesDeferringSystemGestures: UIRectEdge { return .bottom }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .black
        scn.frame = view.bounds
        scn.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        scn.antialiasingMode = .multisampling4X
        scn.preferredFramesPerSecond = 60
        scn.rendersContinuously = true
        scn.isPlaying = true
        scn.backgroundColor = .black
        scn.isUserInteractionEnabled = false
        scn.delegate = self
        view.addSubview(scn)
        // the 2D layer sits in its own view so it can be changed from the main thread
        skv.frame = view.bounds
        skv.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        skv.allowsTransparency = true
        skv.backgroundColor = .clear
        skv.isUserInteractionEnabled = false
        view.addSubview(skv)
        view.isMultipleTouchEnabled = true
        sound.musicOn = musicOn; sound.sfxOn = sfxOn
        if skin >= SKINS.count || SKINS[skin].need > cleared { skin = 0 }
    }

    private var started = false
    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        if started { return }
        if view.bounds.width < 10 { return }
        started = true
        hud = Hud(size: view.bounds.size)
        hud.safeTop = max(12, view.safeAreaInsets.top)
        hud.safeBottom = max(12, view.safeAreaInsets.bottom)
        skv.presentScene(hud)
        let args = ProcessInfo.processInfo.arguments
        if args.contains("-bot-report") {
            DispatchQueue.global().async {
                let rep = runBotReport()
                if let dir = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first {
                    try? rep.write(to: dir.appendingPathComponent("bot.txt"), atomically: true, encoding: .utf8)
                }
            }
        }
        if let k = args.firstIndex(of: "-shot"), k + 2 < args.count, let lv = Int(args[k + 1]), let s = Float(args[k + 2]) {
            startLevel(max(0, min(levels.count - 1, lv)))
            if let g = game { g.resp = s; g.spawn(); g.started = true }
            botDrive = true
            watchFrames = false
            if let q = args.firstIndex(of: "-freeze"), q + 1 < args.count, let fs = Float(args[q + 1]) { freezeS = fs }
        } else {
            showTitle()
        }
        sound.start()
        let l = CADisplayLink(target: self, selector: #selector(tick(_:)))
        l.add(to: .main, forMode: .common)
        link = l
    }

    func background() { if screen == .play && !paused { setPaused(true) } }
    func foreground() { sound.resume() }

    private func themeIndex(_ t: String) -> Int { return ["meadow": 0, "forest": 1, "desert": 0, "coast": 0, "ice": 1, "lava": 2][t] ?? 0 }

    private func load(_ i: Int) {
        let C = Course(levels[i])
        let g = Game(C)
        let w = World(C)
        w.blob.setSkin(skin)
        w.setQuality(quality)
        game = g; world = w
        scn.scene = w.scene
        scn.pointOfView = w.cam
        sound.theme = themeIndex(levels[i].theme)
    }

    private func showTitle() {
        screen = .title; paused = false
        let demo = levels.firstIndex { $0.name == "Cascade Falls" } ?? 0
        load(demo)
        game?.time = 1e9; game?.started = true
        hud.hidePause(); hud.hidePanel()
        hud.showTitle(cleared: cleared, total: levels.count, skin: skin, level: min(cleared, levels.count - 1))
        sound.quiet = true
    }

    private func startLevel(_ i: Int) {
        li = i
        load(i)
        if let g = game { g.time = levels[i].time + carry }
        screen = .play; paused = false
        hud.hidePause(); hud.hidePanel()
        hud.showPlay(levelNo: i + 1, name: levels[i].name)
        sound.quiet = false
        lastTick = -1
    }

    private func setPaused(_ p: Bool) {
        paused = p
        if p { hud.showPause(music: musicOn, sound: sfxOn, vib: vibOn); endStick() } else { hud.hidePause() }
        sound.quiet = p
    }

    private func buzz(_ k: Int) {
        if !vibOn { return }
        if k == 0 { tapL.impactOccurred() } else if k == 1 { tapM.impactOccurred() } else { tapH.impactOccurred() }
    }

    // MARK: loop
    @objc private func tick(_ l: CADisplayLink) {
        let now = l.timestamp
        var dt = Float(last == 0 ? 1.0 / 60 : now - last); last = now
        dt = max(0.001, min(1.0 / 30, dt))
        guard let g = game, let w = world else { return }
        if panelGuard > 0 { panelGuard -= dt }
        watchQuality(dt)
        sound.roll = 0
        switch screen {
        case .title:
            let inp = g.botInput()
            g.update(dt, inp.0, inp.1)
            if g.mode != .play { showTitle(); return }
            consume(g, w, quiet: true)
            w.update(g, dt); w.follow(g, dt, title: true); blobUpdate(g, w, dt)
        case .play:
            if paused { return }
            if freezeS >= 0 && g.b.s >= freezeS { w.follow(g, dt, title: false); return }
            var ix: Float = 0, iz: Float = 0
            if botDrive {
                let inp = g.botInput(); ix = inp.0; iz = inp.1
            } else if stickTouch != nil {
                var dx = Float(stickC.x - stickO.x) / 60, dy = Float(stickC.y - stickO.y) / 60
                let m = sqrt(dx * dx + dy * dy); if m > 1 { dx /= m; dy /= m }
                if m < 0.08 { dx = 0; dy = 0 }
                let yaw = w.yaw, fx = sin(yaw), fz = cos(yaw), rx = -cos(yaw), rz = sin(yaw)
                ix = rx * dx + fx * (-dy); iz = rz * dx + fz * (-dy)
            }
            g.update(dt, ix, iz)
            consume(g, w, quiet: false)
            w.update(g, dt); w.follow(g, dt, title: false); blobUpdate(g, w, dt)
            hud.updatePlay(time: g.time, score: score, falls: g.deaths, slow: g.slow, grip: g.grip, shield: g.shield, started: g.started && !(g.b.hold && g.b.spawnT <= 0 && g.b.dead <= 0), check: g.ci + 1, checks: g.C.checks.count)
            sound.slowmo = g.slow > 0
            if g.b.on && g.b.dead <= 0 && g.b.tube == nil { sound.roll = Double(min(1, hypot(g.b.vx, g.b.vz) / 9)) }
            var rush: Double = 0
            for zn in g.C.zones where zn.type == "river" {
                let p = g.C.at((zn.s0 + zn.s1) / 2, 0)
                let d = Double(hypot(p.x - g.b.x, p.z - g.b.z))
                rush = max(rush, max(0, 1 - d / 16))
            }
            sound.rush = rush
            let tk = Int(g.time)
            if g.time < 10 && g.started && tk != lastTick { lastTick = tk; sound.sfx("tick") }
            if g.mode == .clear {
                endStick()
                let bonus = Int(g.time) * 100
                score += 1000 + bonus
                carry = min(30, floor(g.time))
                cleared = max(cleared, li + 1)
                if li == levels.count - 1 {
                    screen = .win
                    hud.showPanel("YOU MADE IT DOWN!", ["All \(levels.count) worlds cleared", "Final score \(score)", "Falls this level \(g.deaths)"], rgb(255, 216, 74))
                } else {
                    screen = .clear
                    let used = g.el, bk = "md.best2.\(li)"
                    let best = UserDefaults.standard.object(forKey: bk) as? Float
                    let fresh = best == nil || used < best!
                    if fresh { UserDefaults.standard.set(used, forKey: bk) }
                    let tl = String(format: "Time %.1fs", used) + (fresh ? "  NEW BEST!" : String(format: "  (best %.1fs)", best!))
                    hud.showPanel("LEVEL CLEAR!", [tl, "Time bonus +\(bonus)", "Score \(score)  \u{00B7}  Falls \(g.deaths)"], rgb(140, 255, 170))
                }
                panelGuard = 0.8
            } else if g.mode == .over {
                endStick()
                screen = .over
                carry = 0
                hud.showPanel("TIME\u{2019}S UP", ["\(levels[li].name)", "Try again from the start"], rgb(255, 120, 100))
                panelGuard = 0.8
            }
        case .clear, .over, .win:
            g.tickWorld(dt); g.t += dt
            w.update(g, dt); w.follow(g, dt, title: false); blobUpdate(g, w, dt)
        }
    }

    private func blobUpdate(_ g: Game, _ w: World, _ dt: Float) {
        let b = g.b
        if b.landImpact > 0 { w.blob.landed(b.landImpact); b.landImpact = 0 }
        let scale: Float = b.spawnT > 0 ? max(0, 1 - b.spawnT / 0.45) : 1
        if b.dead > 0 {
            w.blob.splat()
            w.blob.update(dt, vx: b.vx, vy: b.vy, vz: b.vz, air: true, scale: 1, fast: true)
            return
        }
        if b.spawnT > 0.4 { w.blob.reset() }
        let sp = sqrt(b.vx * b.vx + b.vz * b.vz)
        w.blob.update(dt, vx: b.vx, vy: b.vy, vz: b.vz, air: !b.on, scale: scale, fast: sp > 6.5 || b.tube != nil || (!b.on && b.vy < -6), look: w.yaw)
    }

    private func consume(_ g: Game, _ w: World, quiet: Bool) {
        if let c = g.C.S[safe: g.b.hint] {
            if !c.water { inWater = false }
            else if g.b.on && g.b.dead <= 0 && !inWater { inWater = true; if !quiet { sound.sfx("splash") } }
        }
        if g.events.isEmpty { return }
        let evs = g.events; g.events.removeAll()
        if quiet { return }
        for e in evs {
            switch e {
            case "land": sound.sfx("land"); buzz(0)
            case "bump": sound.sfx("bump"); buzz(0); w.blob.bumped()
            case "clack": sound.sfx("clack"); buzz(1); w.blob.bumped()
            case "splat", "acid": sound.sfx("splat"); buzz(2)
            case "fell": sound.sfx("splat"); buzz(1)
            case "check":
                sound.sfx("check"); buzz(1); hud.toast("CHECKPOINT", rgb(140, 255, 170))
                if let s = g.C.checks[safe: g.ci] { w.confetti(at: s, big: false) }
                w.blob.cheer()
            case "goal": sound.sfx("goal"); buzz(2); w.confetti(at: g.C.goalS, big: true); w.blob.cheer(loop: true)
            case "crack": sound.sfx("crack")
            case "plunge": sound.sfx("fell"); buzz(0)
            case "plungewet": sound.sfx("splash"); sound.sfx("land"); buzz(2); w.blob.landed(11)
            case "plungedry": sound.sfx("land"); buzz(2); w.blob.landed(11)
            case "tube": sound.sfx("tube")
            case "tubeout": sound.sfx("pop")
            case "shield": sound.sfx("shield"); buzz(1); hud.toast("SHIELD SAVED YOU", rgb(141, 255, 176))
            case "over": sound.sfx("over")
            default:
                if e.hasPrefix("pow:") {
                    sound.sfx("pow"); buzz(1)
                    let t = String(e.dropFirst(4))
                    let names = ["slow": ("SLOW-MO", rgb(90, 216, 255)), "grip": ("GRIP", rgb(255, 160, 64)), "time": ("+10 SEC", rgb(255, 216, 74)), "shield": ("SHIELD", rgb(141, 255, 176))]
                    if let n = names[t] { hud.toast(n.0, n.1) }
                }
            }
        }
    }
    private var inWater = false

    // MARK: quality
    private func watchQuality(_ dt: Float) {
        if !watchFrames || quality >= 2 { return }
        frameLock.lock(); let rd = renderDt; frameLock.unlock()
        if rd > 1.0 / 48 { slowT += dt } else { slowT = max(0, slowT - dt * 0.5) }
        if slowT < 3 { return }
        slowT = 0
        quality += 1
        world?.setQuality(quality)
        if quality >= 2 { scn.antialiasingMode = .multisampling2X }
        frameLock.lock(); renderDt = 1.0 / 60; frameLock.unlock()
    }

    // MARK: touches
    private func hudPoint(_ t: UITouch) -> CGPoint { let p = t.location(in: view); return CGPoint(x: p.x, y: view.bounds.height - p.y) }

    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        sound.resume()
        for t in touches {
            let hp = hudPoint(t)
            if let id = hud.hit(hp) { button(id); continue }
            switch screen {
            case .title: break
            case .play:
                if paused { continue }
                if stickTouch == nil { stickTouch = t; stickO = t.location(in: view); stickC = stickO; hud.stick(hp, hp) }
            case .clear:
                if panelGuard > 0 { continue }
                hud.hidePanel(); startLevel(li + 1)
            case .over:
                if panelGuard > 0 { continue }
                hud.hidePanel(); startLevel(li)
            case .win:
                if panelGuard > 0 { continue }
                carry = 0; score = 0; showTitle()
            }
        }
    }
    override func touchesMoved(_ touches: Set<UITouch>, with event: UIEvent?) {
        for t in touches where t === stickTouch {
            stickC = t.location(in: view)
            hud.stick(CGPoint(x: stickO.x, y: view.bounds.height - stickO.y), hudPoint(t))
        }
    }
    override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) { for t in touches where t === stickTouch { endStick() } }
    override func touchesCancelled(_ touches: Set<UITouch>, with event: UIEvent?) { for t in touches where t === stickTouch { endStick() } }
    private func endStick() { stickTouch = nil; hud?.stick(nil, nil) }

    private func button(_ id: String) {
        sound.sfx("tap")
        switch id {
        case "t.play": score = 0; carry = 0; startLevel(min(cleared, levels.count - 1))
        case "t.restart": score = 0; carry = 0; startLevel(0)
        case "t.skin":
            var k = skin
            repeat { k = (k + 1) % SKINS.count } while SKINS[k].need > cleared
            skin = k; world?.blob.setSkin(k)
            hud.showTitle(cleared: cleared, total: levels.count, skin: skin, level: min(cleared, levels.count - 1))
        case "h.pause": setPaused(true)
        case "p.resume": setPaused(false)
        case "p.restart": carry = 0; startLevel(li)
        case "p.music": musicOn.toggle(); hud.showPause(music: musicOn, sound: sfxOn, vib: vibOn)
        case "p.sound": sfxOn.toggle(); hud.showPause(music: musicOn, sound: sfxOn, vib: vibOn)
        case "p.vib": vibOn.toggle(); buzz(1); hud.showPause(music: musicOn, sound: sfxOn, vib: vibOn)
        case "p.quit": carry = 0; score = 0; showTitle()
        default: break
        }
    }
}

extension GameViewController: SCNSceneRendererDelegate {
    // runs on the render thread; only measures how long frames really take
    func renderer(_ renderer: SCNSceneRenderer, didRenderScene scene: SCNScene, atTime time: TimeInterval) {
        frameLock.lock()
        let d = time - lastRender
        if lastRender > 0 && d > 0 && d < 0.5 { renderDt += (d - renderDt) * 0.05 }
        lastRender = time
        frameLock.unlock()
    }
}

extension Array {
    subscript(safe i: Int) -> Element? { return i >= 0 && i < count ? self[i] : nil }
}
