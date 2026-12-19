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
    private var screen: Screen = .title
    private var paused = false
    private var ri = 0
    private var link: CADisplayLink?
    private var last: CFTimeInterval = 0
    // steering: one finger slides left and right, pulling down or a second finger brakes
    private var steerTouch: UITouch?
    private var steerO = CGPoint.zero, steerC = CGPoint.zero
    private var extraTouches = 0
    private var moved = false
    private var botDrive = false
    private var lastTick = -1
    private var panelGuard: Float = 0
    private var limits: [Int: Float] = [:]
    private var scrapeCool: Float = 0
    private var seenZones: Set<Int> = []
    private var spinTest = false
    private var wipeTestT: Float = -1
    private var titleIx = -1          // which run the start screen is showing
    private var titleFresh = true     // after a ride, the start screen goes back to the newest run
    private var swipeT: UITouch?
    private var swipeX: CGFloat = 0
    private var freezeT: Float = -1   // test shots: let the bot ride a moment, then hold the picture
    private var frozen = false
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

    private var cleared: Int { get { UserDefaults.standard.integer(forKey: "md3.cleared") } set { UserDefaults.standard.set(newValue, forKey: "md3.cleared") } }
    private var musicOn: Bool { get { !UserDefaults.standard.bool(forKey: "md.musicOff") } set { UserDefaults.standard.set(!newValue, forKey: "md.musicOff"); sound.musicOn = newValue } }
    private var sfxOn: Bool { get { !UserDefaults.standard.bool(forKey: "md.sfxOff") } set { UserDefaults.standard.set(!newValue, forKey: "md.sfxOff"); sound.sfxOn = newValue } }
    private var vibOn: Bool { get { !UserDefaults.standard.bool(forKey: "md.vibOff") } set { UserDefaults.standard.set(!newValue, forKey: "md.vibOff") } }
    private func best(_ k: Int) -> Float? { return UserDefaults.standard.object(forKey: "md3.best.\(k)") as? Float }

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
        if let k = args.firstIndex(of: "-shot"), k + 2 < args.count, let rn = Int(args[k + 1]), let s = Float(args[k + 2]) {
            startRun(max(0, min(RUNS.count - 1, rn)))
            var from = s
            if s == -1, let b = game?.T.boosts.first { from = b - 6 }
            if s == -2, let wr = game?.T.wire { from = wr.s0 - 8 }
            if s == -3, let wr = game?.T.wire { from = wr.s0 - 48 }
            if let g = game { g.go(at: from); g.left = 9999 }
            if args.contains("-shield") { game?.shield = true }
            botDrive = true
            watchFrames = false
            freezeT = 1.2
            if let j = args.firstIndex(of: "-wait"), j + 1 < args.count, let wv = Float(args[j + 1]) { freezeT = wv }
            if args.contains("-wipe") { wipeTestT = 0.6 }
            spinTest = args.contains("-spin")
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

    private func load(_ i: Int) {
        let t = Track(RUNS[i])
        let g = Game(t)
        let w = World(t)
        w.setQuality(quality)
        game = g; world = w
        scn.scene = w.scene
        scn.pointOfView = w.cam
        sound.theme = w.look.music
        sound.ambience = w.look.ambience
    }

    private func limit(_ i: Int) -> Float {
        if let l = limits[i] { return l }
        let r = botRun(RUNS[i])
        let l = (r.time * runFactor(RUNS[i])).rounded(.up)
        limits[i] = l
        return l
    }

    private func showTitle() {
        screen = .title; paused = false
        let open = min(RUNS.count, cleared + 1)
        if titleIx < 0 || titleIx >= open || titleFresh { titleIx = open - 1 }
        titleFresh = false
        load(titleIx)
        // the flyover starts a little before the wire ride, so the title shows it off
        var from: Float = 60
        if let wr = game?.T.wire { from = max(60, wr.s0 - 70) }
        if let g = game { g.left = 9999; g.go(at: from) }
        hud.hidePause(); hud.hidePanel()
        drawTitle()
        sound.quiet = true
    }

    /// The power-up picked for the next ride, or -1; only one already earned counts.
    private var perkSel: Int {
        get {
            let k = UserDefaults.standard.integer(forKey: "md3.perk") - 1
            return k >= 0 && k < PERKS.count && cleared >= PERKS[k].need ? k : -1
        }
        set { UserDefaults.standard.set(newValue + 1, forKey: "md3.perk") }
    }

    private func drawTitle() {
        let open = min(RUNS.count, cleared + 1)
        hud.showTitle(index: titleIx, open: open, name: RUNS[titleIx].name, best: best(titleIx), perk: perkSel, cleared: cleared)
    }

    private func pickPerk(_ k: Int) {
        if k < 0 || k >= PERKS.count { return }
        if cleared < PERKS[k].need {
            sound.sfx("tick")
            hud.toast("Clear Run \(PERKS[k].need) to unlock", UIColor.white)
            return
        }
        perkSel = perkSel == k ? -1 : k
        sound.sfx(perkSel == k ? "check" : "tap")
        drawTitle()
    }

    /// Scroll the start screen to the run before or after, among those unlocked.
    private func pageTitle(_ d: Int) {
        let open = min(RUNS.count, cleared + 1)
        let k = titleIx + d
        if k < 0 || k >= open { return }
        titleIx = k
        sound.sfx("tap")
        showTitle()
    }

    private func startRun(_ i: Int) {
        ri = i
        titleFresh = true
        load(i)
        if let g = game {
            g.perk = perkSel
            g.limit = limit(i) + (perkSel == 2 ? 10 : 0); g.left = g.limit
        }
        screen = .play; paused = false; moved = false
        seenZones = []
        endSteer()
        hud.hidePause(); hud.hidePanel()
        hud.showPlay(runNo: i + 1, name: RUNS[i].name)
        sound.quiet = false
        lastTick = -1
    }

    private func setPaused(_ p: Bool) {
        paused = p
        if p { hud.showPause(music: musicOn, sound: sfxOn, vib: vibOn); endSteer() } else { hud.hidePause() }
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
        if scrapeCool > 0 { scrapeCool -= dt }
        watchQuality(dt)
        sound.roll = 0; sound.rush = 0
        switch screen {
        case .title:
            let inp = g.botInput()
            g.update(dt, inp.0, inp.1)
            g.events.removeAll()
            if g.mode == .clear { showTitle(); return }
            w.update(g, dt, title: true)
        case .play:
            if paused { return }
            if frozen { w.update(g, dt, title: false); return }
            if freezeT > 0 { freezeT -= dt; if freezeT <= 0 { frozen = true } }
            var steer: Float = 0
            var brake = false
            if botDrive {
                let inp = g.botInput(); steer = inp.0; brake = inp.1
                if spinTest && g.inTube { steer = 1 }
            } else if steerTouch != nil {
                let dx = Float(steerC.x - steerO.x) / 62
                steer = clampf(dx, -1, 1)
                if abs(steer) < 0.06 { steer = 0 }
                let pull = Float(steerC.y - steerO.y), sideways = abs(Float(steerC.x - steerO.x))
                brake = (pull > 75 && pull > sideways) || extraTouches > 0
                if abs(dx) > 0.15 || brake { moved = true }
            }
            if wipeTestT > 0 { wipeTestT -= dt; if wipeTestT <= 0 { g.testWipe() } }
            // a wipeout starts in slow motion
            let slow: Float = g.mode == .wipe && g.wipeT > 1.3 ? 0.4 : 1
            g.update(dt * slow, steer, brake)
            consume(g, w)
            w.update(g, dt, title: false)
            let count = g.mode == .ready ? Int(g.countdown.rounded(.up)) : 0
            hud.updatePlay(left: g.left, speed: g.speed, falls: g.falls, progress: (g.s - g.T.startS) / (g.T.finishS - g.T.startS), count: min(3, count), braking: g.braking && g.speed > 1.5 && g.mode == .play, moved: moved || botDrive)
            if g.mode == .play {
                sound.roll = Double(min(1, g.speed / 30))
                sound.rush = Double(min(1, g.speed / 36)) * (g.zone == 1 ? 1.0 : 0.7)
                if g.scrape > 0 && scrapeCool <= 0 { scrapeCool = 0.12; sound.sfx("scrape") }
            }
            let tk = Int(g.left)
            if g.left < 10 && g.mode == .play && tk != lastTick { lastTick = tk; sound.sfx("tick") }
            if g.mode == .clear { finished(g) } else if g.mode == .over { timedOut(g) }
        case .clear, .over, .win:
            g.update(dt, 0, false)
            g.events.removeAll()
            w.update(g, dt, title: false)
        }
    }

    private func finished(_ g: Game) {
        endSteer()
        let used = g.el
        let old = best(ri)
        let fresh = old == nil || used < old!
        if fresh { UserDefaults.standard.set(used, forKey: "md3.best.\(ri)") }
        let before = cleared
        cleared = max(cleared, ri + 1)
        var earned = ""
        for (k, pk) in PERKS.enumerated() where before < pk.need && cleared >= pk.need { earned = pk.name; perkSel = k }
        var lines = ["Time " + Hud.clock(used) + (fresh ? "   NEW BEST!" : "   (best " + Hud.clock(old!) + ")")]
        lines.append(String(format: "%.1f s to spare", g.left))
        lines.append(g.falls == 0 ? "Clean run \u{2014} no wipeouts" : "Wipeouts \(g.falls)")
        if !earned.isEmpty { lines.append("NEW POWER-UP:  " + earned) }
        if ri == RUNS.count - 1 {
            screen = .win
            hud.showPanel("ALL RUNS CLEAR!", lines, rgb(255, 216, 74))
        } else {
            screen = .clear
            hud.showPanel("RUN CLEAR!", lines, rgb(140, 255, 170), tap: "NEXT:  " + RUNS[ri + 1].name.uppercased())
        }
        panelGuard = 1.0
    }

    private func timedOut(_ g: Game) {
        endSteer()
        screen = .over
        let pct = Int(max(0, min(1, (g.s - g.T.startS) / (g.T.finishS - g.T.startS))) * 100)
        hud.showPanel("OUT OF TIME", [RUNS[ri].name, "You got \(pct)% of the way down", "Brake less, cut the bends"], rgb(255, 120, 100), tap: "RIDE AGAIN")
        panelGuard = 1.0
    }

    private func consume(_ g: Game, _ w: World) {
        if g.events.isEmpty { return }
        let evs = g.events; g.events.removeAll()
        for e in evs {
            switch e {
            case "beep": sound.sfx("beep"); buzz(0)
            case "go": sound.sfx("go"); buzz(1); hud.toast("GO!", rgb(140, 255, 170), big: true)
            case "cave":
                if !seenZones.contains(3) { seenZones.insert(3); hud.toast("CRYSTAL CAVE", rgb(150, 226, 255)) }
            case "daylight": w.daylight()
            case "streak":
                sound.note(g.streak); buzz(0)
                if [3, 5, 8, 12, 16, 20, 25, 30].contains(g.streak) { hud.toast("STREAK \u{00D7}\(g.streak)", rgb(255, 216, 74)) }
            case "streakLost": hud.toast("STREAK LOST", rgb(255, 130, 110))
            case "tube":
                buzz(0)
                if !seenZones.contains(1) { seenZones.insert(1); sound.sfx("check"); hud.toast("GLASS TUBE \u{2014} FULL SPEED", rgb(150, 226, 255)) }
            case "skyway":
                buzz(0)
                if !seenZones.contains(2) { seenZones.insert(2); sound.sfx("check"); hud.toast("SKYWAY \u{2014} NO WALLS", rgb(255, 216, 74)) }
            case "bump": sound.sfx("bump"); buzz(0); w.blob.bumped(); w.shake(0.35)
            case "clack": sound.sfx("clack"); buzz(1); w.blob.bumped(); w.pop(at: g.p, size: 1.6); w.shake(0.7)
            case "drift": sound.sfx("drift"); buzz(0)
            case "wipe": sound.sfx("wipe"); buzz(2); w.puff(at: g.p); w.pop(at: g.p, size: 2.6); w.shake(1); hud.toast("WIPEOUT", rgb(255, 130, 110))
            case "respawn": w.blob.reset(); w.respawnFX(at: g.p); sound.sfx("check")
            case "thud": sound.sfx("bump"); buzz(1); w.thud(at: g.p)
            case "wire": sound.sfx("go"); sound.sfx("boom"); buzz(2); w.boom(at: g.p, dir: g.T.samp(g.s).fwd); hud.toast("WIRE RIDE!", rgb(255, 216, 74), big: true)
            case "boost": sound.sfx("boom"); buzz(2); w.boom(at: g.p, dir: g.T.samp(g.s).fwd); hud.toast("TURBO!", rgb(255, 150, 60), big: true)
            case "boostEnd": buzz(0)
            case "shieldPop": sound.sfx("clack"); sound.sfx("check"); buzz(2); w.pop(at: g.p, size: 3.4); w.respawnFX(at: g.p); w.shake(0.8); hud.toast("SHIELD!", rgb(120, 230, 255), big: true)
            case "smash": sound.sfx("clack"); buzz(2); w.pop(at: g.p, size: 3.2); w.puff(at: g.p); w.shake(1)
            case "wireEnd": sound.sfx("check"); buzz(1); w.shake(0.5)
            case "gate":
                sound.sfx("check"); buzz(1)
                if g.gate >= 1 && g.gate <= g.T.gates.count { w.gateFlash(at: g.T.gates[g.gate - 1]) }
                var msg = "SPLIT " + Hud.clock(g.el)
                let k = g.gate - 1
                if let old = UserDefaults.standard.array(forKey: "md3.splits.\(ri)") as? [Float], k >= 0, k < old.count {
                    let d = g.el - old[k]
                    msg += String(format: "  %@%.1f", d <= 0 ? "\u{2212}" : "+", abs(d))
                }
                hud.toast(msg, rgb(255, 216, 74))
            case "goal":
                sound.sfx("goal"); buzz(2); w.confetti(at: g.T.finishS); w.blob.cheer(loop: true)
                let old = best(ri)
                if old == nil || g.el < old! { UserDefaults.standard.set(g.splits, forKey: "md3.splits.\(ri)") }
            case "over": sound.sfx("over")
            default: break
            }
        }
    }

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
            case .title: swipeT = t; swipeX = t.location(in: view).x
            case .play:
                if paused { continue }
                if steerTouch == nil { steerTouch = t; steerO = t.location(in: view); steerC = steerO; hud.stick(hp, hp) }
                else { extraTouches += 1 }
            case .clear:
                if panelGuard > 0 { continue }
                hud.hidePanel(); startRun(ri + 1)
            case .over:
                if panelGuard > 0 { continue }
                hud.hidePanel(); startRun(ri)
            case .win:
                if panelGuard > 0 { continue }
                showTitle()
            }
        }
    }
    override func touchesMoved(_ touches: Set<UITouch>, with event: UIEvent?) {
        for t in touches where t === steerTouch {
            steerC = t.location(in: view)
            hud.stick(CGPoint(x: steerO.x, y: view.bounds.height - steerO.y), hudPoint(t))
        }
    }
    override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) { lift(touches) }
    override func touchesCancelled(_ touches: Set<UITouch>, with event: UIEvent?) { lift(touches) }
    private func lift(_ touches: Set<UITouch>) {
        for t in touches {
            if t === swipeT {
                swipeT = nil
                let dx = t.location(in: view).x - swipeX
                if screen == .title && abs(dx) > 50 { pageTitle(dx < 0 ? 1 : -1) }
                continue
            }
            if t === steerTouch { endSteer() } else if extraTouches > 0 { extraTouches -= 1 }
        }
    }
    private func endSteer() { steerTouch = nil; extraTouches = 0; hud?.stick(nil, nil) }

    private func button(_ id: String) {
        sound.sfx("tap")
        switch id {
        case "t.play": startRun(max(0, min(titleIx, RUNS.count - 1)))
        case "t.perk.0": pickPerk(0)
        case "t.perk.1": pickPerk(1)
        case "t.perk.2": pickPerk(2)
        case "t.perk.3": pickPerk(3)
        case "t.prev": pageTitle(-1)
        case "t.next": pageTitle(1)
        case "h.pause": if screen == .play { setPaused(true) }
        case "p.resume": setPaused(false)
        case "p.restart": startRun(ri)
        case "p.music": musicOn.toggle(); hud.showPause(music: musicOn, sound: sfxOn, vib: vibOn)
        case "p.sound": sfxOn.toggle(); hud.showPause(music: musicOn, sound: sfxOn, vib: vibOn)
        case "p.vib": vibOn.toggle(); buzz(1); hud.showPause(music: musicOn, sound: sfxOn, vib: vibOn)
        case "p.quit": showTitle()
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
