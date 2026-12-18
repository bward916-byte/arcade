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

/// The one window the game lives in.
final class SceneDelegate: UIResponder, UIWindowSceneDelegate {
    var window: UIWindow?

    func scene(_ scene: UIScene, willConnectTo session: UISceneSession, options connectionOptions: UIScene.ConnectionOptions) {
        guard let ws = scene as? UIWindowScene else { return }
        let w = UIWindow(windowScene: ws)
        w.rootViewController = GameViewController()
        w.makeKeyAndVisible()
        window = w
    }
    func sceneWillResignActive(_ scene: UIScene) {
        (window?.rootViewController as? GameViewController)?.setPaused(true)
    }
    func sceneDidBecomeActive(_ scene: UIScene) {
        (window?.rootViewController as? GameViewController)?.setPaused(false)
    }
}

/// The whole app: a bitmap the game draws into, native labels and buttons over it, and touch controls.
final class GameViewController: UIViewController {
    private let game = Game()
    private let sound = Sound()
    private var canvas: Canvas?
    private var renderer: Renderer?
    private var link: CADisplayLink?
    private var last: CFTimeInterval = 0
    private var paused = false
    private var userPaused = false
    private var curW = 0
    private var curH = 0
    private var curScale = 0
    private var demoDone = false

    private let stage = UIView()
    private let purse = UILabel()
    private let folkLabel = UILabel()
    private let ammoLabel = UILabel()
    private let ammoView = AmmoView()
    private let dayLabel = UILabel()
    private let hint = PadLabel()
    private let adviceLabel = PadLabel()
    private let hapLight = UIImpactFeedbackGenerator(style: .light)
    private let hapMedium = UIImpactFeedbackGenerator(style: .medium)
    private let hapHeavy = UIImpactFeedbackGenerator(style: .heavy)
    private let info = PadLabel()
    private var plainInfo = false
    private let menuBtn = UIButton(type: .system)

    private let titleBox = UIView()
    private let titleName = UILabel()
    private let titleSub = UILabel()
    private var titleLayers: [UILabel] = []
    private var numLayers: [UILabel] = []
    private let titleShade = CAGradientLayer()
    private let introTop = UIView()
    private let introBot = UIView()
    private let introCap = UILabel()
    private let introCard = UIView()
    private let burnLogo = BurnLogoView()
    private var logoOn = false
    private var buying = false       // a purchase is with the store: further taps on the button wait
    private var payKey: String?      // the town tapped on the map while the line is still locked
    private var wasIntro = false
    private var cardSeen = false
    private var nameSeen = 0
    private var nameDue = false
    private let shop = Shop()
    private var payOpen = false
    private let payNote = UILabel()
    private let introSkip = UILabel()
    private let cutClip = UIView()
    private let cutPanel = UIView()
    private var cutT = 0.0
    private var cutTyped = -1
    private let cutVig = CAGradientLayer()
    private var cutN = 0
    private let cutMask = CAShapeLayer()
    private var cutIdx = 0
    private let startBtn = UIButton(type: .system)

    private let pauseBox = UIView()
    private let pauseTitle = UILabel()
    private let resumeBtn = UIButton(type: .system)
    private let soundBtn = UIButton(type: .system)
    private let restartBtn = UIButton(type: .system)

    private let stickRing = UIView()
    private let knob = UIView()
    private let fireBtn = UIView()
    private let fireIcon = UIImageView()
    private let coinBtn = UIView()
    private let coinIcon = UIImageView()
    private let newBtn = UIButton(type: .system)
    private let cheatBtn = UIButton(type: .system)
    private let restoreBtn = UIButton(type: .system)
    private let unlockBtn = UIButton(type: .system)     // the full game, offered on the title screen
    private let unlockMenuBtn = UIButton(type: .system) // and again in the pause menu
    private let hapDone = UINotificationFeedbackGenerator()
    private var cleanShots = false   // store pictures only: no hint or advice lines
    private var film: String?        // store preview only: the game plays a short scene by itself
    private var filmT = 0.0
    private var filmN = 0            // frames written so far
    private var filmMax = 0
    private var filmSnd: [Int16] = []      // the scene's own sound, 1470 samples to a picture
    private let mapBtn = UIButton(type: .system)
    private let crewBtn = UIButton(type: .system)
    private let townsBtn = UIButton(type: .system)
    private let sheetBox = UIView()
    private let pauseRule = UILabel()
    private let pauseStats = UILabel()
    private let dawnCard = UIView()
    private var dawnSeen = 0
    private var dawnHideAt = 0.0
    private let mapBox = UIView()
    private var mapChoose = false
    private var hintH: CGFloat = 62
    private let cutBox = UIView()
    private let cutArt = UIImageView()
    private let cutHead = UILabel()
    private let cutCap = UILabel()
    private let cutTap = UILabel()
    private var cutShown = ""
    private let overBox = UIView()
    private var mapLayers: [CALayer] = []
    private let pausePlaque = UIView()
    private let overPlaque = UIView()
    private let overTitle = UILabel()
    private let overText = UILabel()
    private let overBtn = UIButton(type: .system)
    private let saveKey = "dustfall3.save"
    private var demoMode = false

    private var stickTouch: UITouch?
    private var fireTouch: UITouch?
    private var tossTouch: UITouch?
    private var stickCenter = CGPoint.zero
    private var fireCenter = CGPoint.zero
    private var coinCenter = CGPoint.zero
    private var tStick = 0.0
    private var tToss = false
    private var tFire = false
    private var tossLatch = false     // a tap shorter than one frame still counts
    private var fireLatch = false

    private let cream = UIColor(red: 0.96, green: 0.92, blue: 0.82, alpha: 1)
    private let gold = UIColor(red: 0.95, green: 0.76, blue: 0.31, alpha: 1)
    private let dark = UIColor(red: 0.14, green: 0.09, blue: 0.06, alpha: 1)

    override var prefersStatusBarHidden: Bool { return true }
    override var prefersHomeIndicatorAutoHidden: Bool { return true }
    override var supportedInterfaceOrientations: UIInterfaceOrientationMask { return .landscape }

    /// Rye, the web game's display face, shipped with the app.
    private func rye(_ size: CGFloat) -> UIFont {
        return UIFont(name: "Rye-Regular", size: size) ?? UIFont(name: "Georgia-Bold", size: size) ?? UIFont.boldSystemFont(ofSize: size)
    }

    /// One line of the title, as three stacked labels: ink, rust, then the face colour, for the web game's hard double shadow.
    private func stacked(_ into: UIView, _ make: (UIColor) -> NSAttributedString, _ face: UIColor) -> [UILabel] {
        var out: [UILabel] = []
        for col in [UIColor(red: 0.14, green: 0.09, blue: 0.06, alpha: 1), UIColor(red: 0.54, green: 0.18, blue: 0.15, alpha: 1), face] {
            let l = UILabel()
            l.attributedText = make(col)
            l.textAlignment = .center
            l.adjustsFontSizeToFitWidth = true
            l.minimumScaleFactor = 0.4
            into.addSubview(l)
            out.append(l)
        }
        return out
    }

    private func serif(_ size: CGFloat, bold: Bool = true) -> UIFont {
        return UIFont(name: bold ? "Georgia-Bold" : "Georgia", size: size) ?? UIFont.boldSystemFont(ofSize: size)
    }

    private func pill(_ l: UILabel, _ size: CGFloat) {
        l.font = serif(size)
        l.textColor = cream
        l.textAlignment = .center
        l.backgroundColor = UIColor(red: 0.16, green: 0.1, blue: 0.06, alpha: 0.78)
        l.layer.cornerRadius = 7
        l.layer.masksToBounds = true
        l.layer.borderWidth = 1
        l.layer.borderColor = UIColor(red: 0.79, green: 0.6, blue: 0.24, alpha: 0.75).cgColor
        l.adjustsFontSizeToFitWidth = true
        l.minimumScaleFactor = 0.6
        view.addSubview(l)
    }

    /// A revolver, drawn rather than shipped as a picture.
    private func gunImage() -> UIImage {
        return UIGraphicsImageRenderer(size: CGSize(width: 48, height: 48)).image { ctx in
            let c = ctx.cgContext
            cream.setFill(); cream.setStroke()
            c.fill(CGRect(x: 3, y: 15, width: 24, height: 6))            // barrel
            c.fill(CGRect(x: 4, y: 12, width: 2.5, height: 3))           // front sight
            UIBezierPath(roundedRect: CGRect(x: 23, y: 12, width: 14, height: 13), cornerRadius: 3).fill()
            let h = UIBezierPath()                                       // hammer
            h.move(to: CGPoint(x: 36, y: 13)); h.addLine(to: CGPoint(x: 42, y: 8)); h.addLine(to: CGPoint(x: 44, y: 12)); h.addLine(to: CGPoint(x: 38, y: 18)); h.close(); h.fill()
            let g = UIBezierPath()                                       // grip
            g.move(to: CGPoint(x: 30, y: 23)); g.addLine(to: CGPoint(x: 40, y: 20)); g.addLine(to: CGPoint(x: 46, y: 39)); g.addLine(to: CGPoint(x: 36, y: 43)); g.close(); g.fill()
            c.setLineWidth(2)
            c.strokeEllipse(in: CGRect(x: 22, y: 24, width: 10, height: 9))   // trigger guard
            dark.setFill()
            c.fill(CGRect(x: 26, y: 15.5, width: 8, height: 1.5)); c.fill(CGRect(x: 26, y: 20, width: 8, height: 1.5))
        }
    }

    private func coinImage() -> UIImage {
        return UIGraphicsImageRenderer(size: CGSize(width: 44, height: 44)).image { ctx in
            let c = ctx.cgContext
            UIColor(red: 0.72, green: 0.53, blue: 0.16, alpha: 1).setFill()
            c.fillEllipse(in: CGRect(x: 4, y: 4, width: 36, height: 36))
            gold.setFill()
            c.fillEllipse(in: CGRect(x: 6, y: 5, width: 32, height: 32))
            UIColor(red: 0.72, green: 0.53, blue: 0.16, alpha: 1).setStroke()
            c.setLineWidth(2)
            c.strokeEllipse(in: CGRect(x: 11, y: 10, width: 22, height: 22))
            UIColor(red: 1, green: 0.96, blue: 0.78, alpha: 0.9).setFill()
            c.fillEllipse(in: CGRect(x: 12, y: 9, width: 7, height: 5))
        }
    }

    private func style(_ b: UIButton, _ title: String, primary: Bool) {
        b.setTitle(title, for: .normal)
        b.titleLabel?.font = rye(primary ? 19 : 16)
        b.setTitleColor(primary ? dark : cream, for: .normal)
        b.backgroundColor = primary ? gold : UIColor(red: 0.2, green: 0.13, blue: 0.08, alpha: 0.86)
        b.layer.cornerRadius = 9
        b.layer.borderWidth = primary ? 2 : 1
        b.layer.borderColor = primary ? UIColor(red: 0.45, green: 0.3, blue: 0.08, alpha: 1).cgColor : UIColor(red: 0.79, green: 0.6, blue: 0.24, alpha: 0.75).cgColor
        b.layer.shadowColor = UIColor.black.cgColor
        b.layer.shadowOpacity = 0.55
        b.layer.shadowRadius = 5
        b.layer.shadowOffset = CGSize(width: 0, height: 3)
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .black
        if let url = Bundle.main.url(forResource: "Rye", withExtension: "ttf") { CTFontManagerRegisterFontsForURL(url as CFURL, .process, nil) }
        view.isMultipleTouchEnabled = true
        game.sfx = sound

        stage.isUserInteractionEnabled = false
        stage.layer.magnificationFilter = .nearest
        stage.layer.contentsGravity = .resize
        view.addSubview(stage)

        // the stick on the left and the gun on the right
        stickRing.isUserInteractionEnabled = false
        let brass = UIColor(red: 0.95, green: 0.76, blue: 0.31, alpha: 0.85)
        stickRing.layer.borderColor = brass.withAlphaComponent(0.6).cgColor
        stickRing.layer.borderWidth = 2.5
        stickRing.backgroundColor = UIColor(red: 0.16, green: 0.1, blue: 0.06, alpha: 0.32)
        knob.isUserInteractionEnabled = false
        knob.backgroundColor = UIColor(red: 0.86, green: 0.68, blue: 0.3, alpha: 0.85)
        knob.layer.borderColor = UIColor(red: 0.3, green: 0.19, blue: 0.08, alpha: 0.9).cgColor
        knob.layer.borderWidth = 3
        knob.layer.shadowColor = UIColor.black.cgColor; knob.layer.shadowOpacity = 0.45; knob.layer.shadowRadius = 4; knob.layer.shadowOffset = CGSize(width: 0, height: 2)
        view.addSubview(stickRing)
        view.addSubview(knob)
        fireBtn.isUserInteractionEnabled = false
        fireBtn.backgroundColor = UIColor(red: 0.55, green: 0.12, blue: 0.1, alpha: 0.7)
        fireBtn.layer.borderColor = brass.cgColor
        fireBtn.layer.borderWidth = 3
        fireBtn.layer.shadowColor = UIColor.black.cgColor; fireBtn.layer.shadowOpacity = 0.45; fireBtn.layer.shadowRadius = 5; fireBtn.layer.shadowOffset = CGSize(width: 0, height: 2)
        fireIcon.image = gunImage()
        fireIcon.contentMode = .center
        fireBtn.addSubview(fireIcon)
        view.addSubview(fireBtn)
        coinBtn.isUserInteractionEnabled = false
        coinBtn.backgroundColor = UIColor(red: 0.3, green: 0.2, blue: 0.08, alpha: 0.7)
        coinBtn.layer.borderColor = brass.cgColor
        coinBtn.layer.borderWidth = 3
        coinBtn.layer.shadowColor = UIColor.black.cgColor; coinBtn.layer.shadowOpacity = 0.45; coinBtn.layer.shadowRadius = 5; coinBtn.layer.shadowOffset = CGSize(width: 0, height: 2)
        coinIcon.image = coinImage()
        coinIcon.contentMode = .center
        coinBtn.addSubview(coinIcon)
        view.addSubview(coinBtn)
        game.onSave = { [weak self] in self?.saveGame() }
        game.unlocked = shop.owned
        shop.onChange = { [weak self] in if let s = self { s.game.unlocked = s.game.unlocked || s.shop.owned; s.refreshTitle(); if s.payOpen && s.shop.owned { s.payFinish() } } }      // the store may confirm a purchase late: the card closes and the game rides on by itself
        shop.start()
        game.onBuzz = { [weak self] n in
            guard let me = self else { return }
            (n == 0 ? me.hapLight : (n == 1 ? me.hapMedium : me.hapHeavy)).impactOccurred()
        }
        pill(adviceLabel, 12)
        adviceLabel.textAlignment = .left
        adviceLabel.backgroundColor = UIColor(red: 0.16, green: 0.1, blue: 0.06, alpha: 0.6)
        adviceLabel.layer.borderWidth = 0
        adviceLabel.isHidden = true
        view.addSubview(adviceLabel)

        pill(purse, 17); pill(folkLabel, 15); pill(ammoLabel, 15); pill(dayLabel, 15)
        pill(hint, 15); pill(info, 14)
        purse.font = rye(17); folkLabel.font = rye(14); dayLabel.font = rye(14)
        ammoLabel.text = ""
        ammoView.backgroundColor = .clear
        ammoView.isUserInteractionEnabled = false
        view.addSubview(ammoView)
        hint.numberOfLines = 0
        hint.adjustsFontSizeToFitWidth = false
        hint.backgroundColor = UIColor(red: 0.14, green: 0.09, blue: 0.06, alpha: 0.86)
        info.numberOfLines = 3
        purse.textColor = gold

        style(menuBtn, "Menu", primary: false)
        menuBtn.titleLabel?.font = rye(14)
        menuBtn.backgroundColor = UIColor(red: 0.16, green: 0.1, blue: 0.06, alpha: 0.78)
        menuBtn.layer.cornerRadius = 7
        menuBtn.layer.borderColor = UIColor(red: 0.79, green: 0.6, blue: 0.24, alpha: 0.75).cgColor
        menuBtn.addTarget(self, action: #selector(openMenu), for: .touchUpInside)
        view.addSubview(menuBtn)

        // title
        // the title, as in the web game: the name in Rye over the live scene, with thunder on the wind
        titleBox.backgroundColor = .clear
        titleShade.colors = [UIColor(red: 0.14, green: 0.09, blue: 0.06, alpha: 0.1).cgColor, UIColor(red: 0.14, green: 0.09, blue: 0.06, alpha: 0.68).cgColor]
        titleBox.layer.addSublayer(titleShade)
        titleLayers = stacked(titleBox, { col in
            NSAttributedString(string: "Dustfall", attributes: [.font: self.rye(110), .foregroundColor: col, .kern: 4])
        }, UIColor(red: 0.96, green: 0.9, blue: 0.74, alpha: 1))
        numLayers = stacked(titleBox, { col in
            let m = NSMutableAttributedString()
            let star: [NSAttributedString.Key: Any] = [.font: UIFont.systemFont(ofSize: 34, weight: .black), .foregroundColor: col, .baselineOffset: 12]
            m.append(NSAttributedString(string: "\u{2605} ", attributes: star))
            m.append(NSAttributedString(string: "III", attributes: [.font: self.rye(72), .foregroundColor: col, .kern: 6]))
            m.append(NSAttributedString(string: " \u{2605}", attributes: star))
            return m
        }, gold)
        titleSub.text = "Open range, wide skies, and thunder on the wind."
        titleSub.font = serif(17, bold: false)
        titleSub.textColor = cream
        titleSub.textAlignment = .center
        titleSub.numberOfLines = 1
        titleSub.adjustsFontSizeToFitWidth = true
        titleSub.layer.shadowColor = UIColor.black.cgColor; titleSub.layer.shadowOpacity = 0.9; titleSub.layer.shadowRadius = 4; titleSub.layer.shadowOffset = CGSize(width: 0, height: 1)
        style(startBtn, "Ride in", primary: true)
        startBtn.addTarget(self, action: #selector(startTapped), for: .touchUpInside)
        style(newBtn, "New game", primary: false)
        newBtn.addTarget(self, action: #selector(startGame), for: .touchUpInside)
        titleBox.addSubview(titleSub); titleBox.addSubview(startBtn); titleBox.addSubview(newBtn)
        style(cheatBtn, "Cheat: +200 coins", primary: false)
        cheatBtn.titleLabel?.font = rye(12)
        cheatBtn.addTarget(self, action: #selector(cheatTapped), for: .touchUpInside)
        titleBox.addSubview(cheatBtn)
        style(restoreBtn, "Restore purchase", primary: false)
        restoreBtn.titleLabel?.font = serif(12)
        restoreBtn.addTarget(self, action: #selector(restoreTapped), for: .touchUpInside)
        titleBox.addSubview(restoreBtn)
        style(unlockBtn, "Unlock all towns", primary: true)
        unlockBtn.titleLabel?.font = rye(14)
        unlockBtn.titleLabel?.adjustsFontSizeToFitWidth = true
        unlockBtn.addTarget(self, action: #selector(unlockTapped), for: .touchUpInside)
        titleBox.addSubview(unlockBtn)
        startBtn.titleLabel?.adjustsFontSizeToFitWidth = true
        refreshTitle()
        view.addSubview(titleBox)
        // the opening: black bars, a line of story, and the name of the game as the sun comes up
        for v in [introTop, introBot] { v.backgroundColor = .black; v.isHidden = true; v.isUserInteractionEnabled = false; view.addSubview(v) }
        introCap.font = serif(19, bold: false); introCap.textColor = cream; introCap.textAlignment = .center; introCap.numberOfLines = 2
        introCap.layer.shadowColor = UIColor.black.cgColor; introCap.layer.shadowOpacity = 1; introCap.layer.shadowRadius = 5; introCap.layer.shadowOffset = .zero
        introCap.isHidden = true
        view.addSubview(introCap)
        introSkip.text = "Tap to skip"; introSkip.font = serif(12, bold: false); introSkip.textColor = cream.withAlphaComponent(0.55); introSkip.textAlignment = .right
        introSkip.isHidden = true
        view.addSubview(introSkip)
        introCard.isHidden = true; introCard.isUserInteractionEnabled = false
        introCard.addSubview(burnLogo)
        burnLogo.onStart = { [weak self] in self?.sound.whoosh() }
        view.addSubview(introCard)

        // pause menu
        pauseBox.backgroundColor = UIColor(red: 0.06, green: 0.03, blue: 0.02, alpha: 0.6)
        pauseBox.isHidden = true
        pauseTitle.text = "Paused"
        pauseTitle.font = rye(22)
        pauseTitle.adjustsFontSizeToFitWidth = true
        pauseTitle.minimumScaleFactor = 0.5
        pauseTitle.textColor = gold
        pauseTitle.textAlignment = .center
        style(resumeBtn, "Resume", primary: true)
        style(soundBtn, "Sound: on", primary: false)
        style(restartBtn, "Start over", primary: false)
        resumeBtn.addTarget(self, action: #selector(closeMenu), for: .touchUpInside)
        soundBtn.addTarget(self, action: #selector(toggleSound), for: .touchUpInside)
        restartBtn.addTarget(self, action: #selector(restart), for: .touchUpInside)
        style(mapBtn, "Map", primary: false)
        mapBtn.addTarget(self, action: #selector(openMap), for: .touchUpInside)
        style(crewBtn, "Crew", primary: false)
        crewBtn.addTarget(self, action: #selector(openCrew), for: .touchUpInside)
        style(unlockMenuBtn, "Unlock towns", primary: true)
        unlockMenuBtn.titleLabel?.font = rye(14)
        unlockMenuBtn.addTarget(self, action: #selector(unlockTapped), for: .touchUpInside)
        style(townsBtn, "Towns", primary: false)
        townsBtn.addTarget(self, action: #selector(openTowns), for: .touchUpInside)
        townsBtn.isHidden = !TESTBUILD      // a testing tool: free to use, and gone from the App Store build
        for pl in [pausePlaque, overPlaque] {
            pl.backgroundColor = UIColor(red: 0.17, green: 0.11, blue: 0.07, alpha: 0.96)
            pl.layer.cornerRadius = 12
            pl.layer.borderWidth = 2
            pl.layer.borderColor = UIColor(red: 0.79, green: 0.6, blue: 0.24, alpha: 0.9).cgColor
            pl.layer.shadowColor = UIColor.black.cgColor; pl.layer.shadowOpacity = 0.7; pl.layer.shadowRadius = 14; pl.layer.shadowOffset = CGSize(width: 0, height: 6)
            pl.isUserInteractionEnabled = false
        }
        pauseBox.addSubview(pausePlaque); overBox.addSubview(overPlaque)
        pauseBox.addSubview(pauseTitle); pauseBox.addSubview(resumeBtn); pauseBox.addSubview(soundBtn); pauseBox.addSubview(restartBtn); pauseBox.addSubview(mapBtn); pauseBox.addSubview(crewBtn); pauseBox.addSubview(townsBtn); pauseBox.addSubview(unlockMenuBtn)
        pauseRule.text = "\u{2500}\u{2500}\u{2500}\u{2500}  \u{2605}  \u{2500}\u{2500}\u{2500}\u{2500}"
        pauseRule.font = serif(12); pauseRule.textColor = gold; pauseRule.textAlignment = .center
        pauseStats.font = serif(13, bold: false); pauseStats.textColor = cream; pauseStats.textAlignment = .center
        pauseBox.addSubview(pauseRule); pauseBox.addSubview(pauseStats)
        dawnCard.backgroundColor = UIColor(red: 0.17, green: 0.11, blue: 0.07, alpha: 0.92)
        dawnCard.layer.cornerRadius = 10; dawnCard.layer.borderWidth = 1.5
        dawnCard.layer.borderColor = UIColor(red: 0.79, green: 0.6, blue: 0.24, alpha: 0.85).cgColor
        dawnCard.isUserInteractionEnabled = true
        dawnCard.addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(closeDawn)))
        dawnCard.isHidden = true
        view.addSubview(dawnCard)
        sheetBox.backgroundColor = UIColor(red: 0.06, green: 0.03, blue: 0.02, alpha: 0.7)
        sheetBox.isHidden = true
        view.addSubview(sheetBox)
        view.addSubview(pauseBox)
        mapBox.backgroundColor = UIColor(red: 0.1, green: 0.06, blue: 0.04, alpha: 0.94)
        mapBox.isHidden = true
        view.addSubview(mapBox)
        // story scenes: a picture, a heading, a line, and a tap to go on
        cutBox.backgroundColor = UIColor(red: 0.047, green: 0.027, blue: 0.02, alpha: 1)
        cutBox.isHidden = true
        cutClip.clipsToBounds = true
        cutClip.layer.mask = cutMask
        cutArt.layer.magnificationFilter = .nearest
        cutArt.contentMode = .scaleToFill
        cutClip.addSubview(cutArt)
        cutVig.type = .radial
        cutVig.colors = [UIColor(white: 0, alpha: 0).cgColor, UIColor(white: 0, alpha: 0).cgColor, UIColor(red: 0.05, green: 0.02, blue: 0.01, alpha: 0.62).cgColor]
        cutVig.locations = [0, 0.55, 1]
        cutVig.startPoint = CGPoint(x: 0.5, y: 0.5)
        cutVig.endPoint = CGPoint(x: 1.08, y: 1.08)
        cutClip.layer.addSublayer(cutVig)
        cutPanel.backgroundColor = UIColor(red: 0.047, green: 0.027, blue: 0.02, alpha: 1)
        cutPanel.layer.borderColor = UIColor(red: 0.42, green: 0.29, blue: 0.18, alpha: 1).cgColor
        cutPanel.layer.borderWidth = 0
        let rule = UIView(frame: CGRect(x: 0, y: 0, width: 4000, height: 2))
        rule.backgroundColor = UIColor(red: 0.42, green: 0.29, blue: 0.18, alpha: 1)
        cutPanel.addSubview(rule)
        cutHead.font = rye(15); cutHead.textColor = gold; cutHead.textAlignment = .center; cutHead.adjustsFontSizeToFitWidth = true
        cutCap.font = serif(20, bold: false); cutCap.textColor = cream; cutCap.textAlignment = .center; cutCap.numberOfLines = 3
        cutCap.adjustsFontSizeToFitWidth = true; cutCap.minimumScaleFactor = 0.7
        cutTap.font = serif(13, bold: false); cutTap.textColor = gold.withAlphaComponent(0.75); cutTap.textAlignment = .right
        cutBox.addSubview(cutClip); cutBox.addSubview(cutPanel); cutBox.addSubview(cutHead); cutBox.addSubview(cutCap); cutBox.addSubview(cutTap)
        cutBox.addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(nextBeat)))
        view.addSubview(cutBox)
        // run out of town
        overBox.backgroundColor = UIColor(red: 0.06, green: 0.03, blue: 0.02, alpha: 0.66)
        overBox.isHidden = true
        overTitle.text = "Run out of town"; overTitle.font = rye(34); overTitle.textColor = gold; overTitle.textAlignment = .center
        overText.font = serif(16, bold: false); overText.textColor = cream; overText.textAlignment = .center; overText.numberOfLines = 0
        style(overBtn, "Ride again", primary: true)
        overBtn.addTarget(self, action: #selector(rideAgain), for: .touchUpInside)
        overBox.addSubview(overTitle); overBox.addSubview(overText); overBox.addSubview(overBtn)
        view.addSubview(overBox)

        sound.muted = UserDefaults.standard.bool(forKey: "dustfall3.muted")
        soundBtn.setTitle(sound.muted ? "Sound: off" : "Sound: on", for: .normal)

        let dl = CADisplayLink(target: self, selector: #selector(tick(_:)))
        dl.add(to: .main, forMode: .common)
        link = dl
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        let bw = view.bounds.width, bh = view.bounds.height
        let s = view.safeAreaInsets
        let l = max(s.left, 12), r = max(s.right, 12), top = max(s.top, 8), bot = max(s.bottom, 8)
        stage.frame = view.bounds
        purse.frame = CGRect(x: l, y: top, width: 92, height: 30)
        folkLabel.frame = CGRect(x: l + 98, y: top, width: 74, height: 30)
        ammoLabel.frame = CGRect(x: l + 178, y: top, width: 96, height: 30)
        ammoView.frame = ammoLabel.frame
        menuBtn.frame = CGRect(x: bw - r - 70, y: top, width: 70, height: 32)
        dayLabel.frame = CGRect(x: bw - r - 70 - 166, y: top, width: 160, height: 30)
        let hw = min(bw - l - r - 40, 520)
        hint.frame = CGRect(x: (bw - hw) / 2, y: top + 38, width: hw, height: hintH)
        fireCenter = CGPoint(x: bw - r - 58, y: bh - bot - 62)
        coinCenter = CGPoint(x: fireCenter.x - 96, y: fireCenter.y + 8)
        let iw = max(160, min(bw * 0.5, 420, 2 * (coinCenter.x - 46 - bw / 2)))
        info.frame = CGRect(x: (bw - iw) / 2, y: bh - bot - 62, width: iw, height: 58)
        stickCenter = CGPoint(x: l + 74, y: bh - bot - 70)
        stickRing.frame = CGRect(x: stickCenter.x - 54, y: stickCenter.y - 54, width: 108, height: 108)
        stickRing.layer.cornerRadius = 54
        knob.bounds = CGRect(x: 0, y: 0, width: 46, height: 46)
        knob.center = stickCenter
        knob.layer.cornerRadius = 23
        fireBtn.frame = CGRect(x: fireCenter.x - 40, y: fireCenter.y - 40, width: 80, height: 80)
        fireBtn.layer.cornerRadius = 40
        fireIcon.frame = fireBtn.bounds
        coinBtn.frame = CGRect(x: coinCenter.x - 36, y: coinCenter.y - 36, width: 72, height: 72)
        coinBtn.layer.cornerRadius = 36
        coinIcon.frame = coinBtn.bounds
        titleBox.frame = view.bounds
        CATransaction.begin(); CATransaction.setDisableActions(true)
        titleShade.frame = CGRect(x: 0, y: 0, width: max(bw, bh), height: max(bw, bh))
        CATransaction.commit()
        let th = min(bh * 0.3, 118), ty = bh * 0.07
        for (i, lb) in titleLayers.enumerated() { lb.frame = CGRect(x: 20, y: ty + CGFloat([6, 3, 0][i]), width: bw - 40, height: th) }
        for (i, lb) in numLayers.enumerated() { lb.frame = CGRect(x: 20, y: ty + th * 0.8 + CGFloat([5, 3, 0][i]), width: bw - 40, height: th * 0.62) }
        let by = ty + th * 1.46
        titleSub.frame = CGRect(x: 40, y: by, width: bw - 80, height: 24)
        introTop.frame = CGRect(x: 0, y: 0, width: bw, height: bh * 0.11)
        introBot.frame = CGRect(x: 0, y: bh * 0.89, width: bw, height: bh * 0.11)
        introCap.frame = CGRect(x: 40, y: bh * 0.89 - 62, width: bw - 80, height: 54)
        introSkip.frame = CGRect(x: bw - r - 140, y: bh * 0.89 + 6, width: 130, height: 18)
        introCard.frame = view.bounds
        burnLogo.frame = view.bounds
        burnLogo.build(size: view.bounds.size, title: rye(min(102, bw * 0.118)), day: serif(min(36, bw * 0.042), bold: false), gold: gold, cream: cream)
        startBtn.frame = CGRect(x: bw / 2 - 150, y: by + 32, width: 300, height: 48)
        pauseBox.frame = view.bounds
        // the pause card: centred, with room round the heading and between the buttons
        let py = max(6, (bh - 318) / 2)
        pausePlaque.frame = CGRect(x: bw / 2 - 180, y: py, width: 360, height: 318)
        sheetBox.frame = view.bounds
        pauseTitle.frame = CGRect(x: bw / 2 - 156, y: py + 12, width: 312, height: 32)
        pauseRule.frame = CGRect(x: bw / 2 - 156, y: py + 44, width: 312, height: 14)
        pauseStats.frame = CGRect(x: bw / 2 - 156, y: py + 59, width: 312, height: 18)
        overPlaque.frame = CGRect(x: bw / 2 - 250, y: bh * 0.2 - 18, width: 500, height: 196)
        resumeBtn.frame = CGRect(x: bw / 2 - 140, y: py + 86, width: 280, height: 46)
        soundBtn.frame = CGRect(x: bw / 2 - 140, y: py + 142, width: 134, height: 42)
        mapBtn.frame = CGRect(x: bw / 2 + 6, y: py + 142, width: 134, height: 42)
        crewBtn.frame = CGRect(x: bw / 2 - 140, y: py + 194, width: TESTBUILD ? 134 : 280, height: 42)
        townsBtn.frame = CGRect(x: bw / 2 + 6, y: py + 194, width: 134, height: 42)
        unlockMenuBtn.frame = townsBtn.frame
        restartBtn.frame = CGRect(x: bw / 2 - 140, y: py + 252, width: 280, height: 42)
        mapBox.frame = view.bounds
        cutBox.frame = view.bounds
        overBox.frame = view.bounds
        overTitle.frame = CGRect(x: 0, y: bh * 0.2, width: bw, height: 44)
        overText.frame = CGRect(x: 40, y: bh * 0.2 + 50, width: bw - 80, height: 50)
        overBtn.frame = CGRect(x: bw / 2 - 110, y: bh * 0.2 + 112, width: 220, height: 50)
        newBtn.frame = CGRect(x: bw / 2 - 150, y: by + 86, width: 300, height: 38)
        cheatBtn.frame = CGRect(x: bw / 2 - 90, y: by + 130, width: 180, height: 28)
        restoreBtn.frame = CGRect(x: bw - max(view.safeAreaInsets.right, 16) - 176, y: bh - 44, width: 170, height: 30)
        unlockBtn.frame = CGRect(x: max(view.safeAreaInsets.left, 16) + 6, y: bh - 48, width: 236, height: 36)
        // the closeup fills the top of the frame, as in the web game; the words sit on a panel under it
        let ph = bh * 0.7
        let csc = max(bw / 200, ph / 78)
        cutClip.frame = CGRect(x: 0, y: 0, width: bw, height: ph)
        cutArt.transform = .identity
        cutArt.frame = CGRect(x: (bw - 200 * csc) / 2, y: bh * 0.35 - 57 * csc, width: 200 * csc, height: 112 * csc)
        cutPanel.frame = CGRect(x: 0, y: ph, width: bw, height: bh - ph)
        cutHead.frame = CGRect(x: 30, y: ph + 8, width: bw - 60, height: 22)
        let cm = max(l, 40)
        cutCap.frame = CGRect(x: cm, y: ph + 30, width: bw - 2 * cm, height: bh - ph - 30 - 22)
        cutTap.frame = CGRect(x: bw - r - 320, y: bh - 22, width: 310, height: 18)

        rebuild()
    }

    /// Sizes the game bitmap the way the web version sizes its canvas: about 185 game pixels tall.
    private func rebuild() {
        let sw = Double(view.bounds.width), sh = Double(view.bounds.height)
        if sw < 50 || sh < 50 { return }
        let dpr = Double(view.window?.screen.scale ?? UIScreen.main.scale)
        let sc = max(2.0, 2 * (sh * dpr / 370).rounded())
        let w = Int(ceil(sw * dpr / sc)), h = Int(ceil(sh * dpr / sc))
        let ps = max(2, Int(sc) / 2)
        if w == curW && h == curH && ps == curScale && renderer != nil { return }
        guard let cv = Canvas(w: w, h: h, scale: ps) else { return }
        curW = w; curH = h; curScale = ps
        canvas = cv
        game.W = Double(w); game.H = Double(h)
        game.GY = Double(h) - clampD((Double(h) * 0.24).rounded(), 30, 46)
        game.cam = clampD(game.px - game.W / 2, WEST, WORLD - game.W)
        renderer = Renderer(game: game, canvas: cv)
        if !demoDone && sw > sh {
            demoDone = true
            let args = ProcessInfo.processInfo.arguments
            for name in ["day", "night", "train", "snow", "storm", "map", "duel", "coach", "west", "west2", "fire", "yard", "over", "lv0", "lv1", "lv2", "lv3", "lv4", "sig1", "sig2", "sig3", "sig4", "mist1", "mist2", "ferry1", "cold4", "buy1", "finale", "finale2", "gone", "wild0", "wild1", "wild2", "wild3", "wild4", "lv5", "lv6", "lv7", "fort", "post", "mission", "gate0", "march", "rout", "rally", "see0", "see1", "see2", "see3", "see4", "see5", "see6", "see7", "see8", "see9"] where args.contains("-demo-" + name) { demoMode = true; game.demo(name) }
            if args.contains("-demo-map") { showMap(choose: true) }
            if args.contains("-demo-intro") { game.beginIntro() }
            if args.contains("-demo-visit0") { demoMode = true; game.demo("lv2"); game.front = 2; game.visit(0); game.fade = 0 }
            if args.contains("-demo-visit") { demoMode = true; game.demo("lv2"); game.front = 2; game.visit(0); game.visit(2); game.fade = 0 }
            if args.contains("-demo-crane") { demoMode = true; game.demo("day"); game.cut = [Beat(art: "eyes", who: "crane", head: "Silas Crane", cap: "Crane is here himself.")] }
            if args.contains("-demo-eyes") { demoMode = true; game.demo("day"); game.cut = [Beat(art: "eyes", who: "rider", head: "The rider", cap: "He rides in.")] }
            for kind in ["badge", "brand", "hand", "map", "poster", "runout", "saucer", "shut", "star", "storm", "train", "vista", "wire", "gun", "hobo"] where args.contains("-demo-art" + kind) {
                let all = STORY.values.flatMap { $0 }
                let who = kind == "gun" || kind == "hobo"
                if let bt = all.first(where: { who ? $0.who == kind : $0.art == kind }) { demoMode = true; game.demo("day"); game.cut = [bt] }
            }
            for nm in ["depart", "depart2"] where args.contains("-demo-" + nm) { demoMode = true; game.demo(nm) }
            if args.contains("-clean") { cleanShots = true }
            for nm in ["town", "street", "dusk", "raid", "train"] where args.contains("-film-" + nm) {
                demoMode = true; cleanShots = true; film = nm
                sound.startOffline()
                filmMax = ["town": 150, "street": 120, "dusk": 150, "raid": 330, "train": 240][nm] ?? 150
                switch nm {
                case "town": game.demo("town"); game.px = 1150; game.cam = game.px - game.W / 2
                case "street": game.demo("lv3"); game.px -= 60
                case "dusk": game.demo("lv1"); game.demoT = 0.86; game.raidPic = 4.6
                case "raid":
                    game.demo("night")
                    for i in 0..<6 { game.bandits.append(Bandit(x: 2170 + Double(i) * 26, rider: i % 2 == 0, side: 1, hp: 3)) }
                    game.scoutDay = game.day; game.scoutSide = 1; game.scoutX = 2100; game.scoutWait = 1.2
                default: game.demo("depart"); game.demoTrip = nil; game.unlocked = true
                }
            }
            if args.contains("-demo-menu") { demoMode = true; game.demo("day"); DispatchQueue.main.asyncAfter(deadline: .now() + 3) { [weak self] in self?.openMenu() } }
            if args.contains("-demo-maplock") { demoMode = true; game.demo("day"); showMap(choose: false) }
            if args.contains("-demo-unlock") { DispatchQueue.main.asyncAfter(deadline: .now() + 6) { [weak self] in self?.unlockTapped() } }
            if args.contains("-demo-raidpic") { demoMode = true; game.demo("lv1"); game.demoT = 0.86; game.holdPic = true; game.raidPic = 2.5 }
            if args.contains("-demo-scout") { demoMode = true; game.demo("night"); game.demoT = 0.8; for bn in game.bandits { bn.hp = 60 }; game.px = 1300; game.cam = 1300 - game.W / 2; game.holdScout = true; game.scoutDay = game.day; game.scoutSide = 1; game.scoutX = 2070; game.scoutT = 0 }
            if args.contains("-demo-pay") { demoMode = true; game.demo("day"); showPay() }
            if args.contains("-demo-plain") { demoMode = true; game.demo("day"); plainInfo = true }
            if args.contains("-demo-burn") { demoMode = true; game.demo("day"); logoOn = true; burnLogo.frozen = 0.52; burnLogo.reset(); burnLogo.ignite(after: 0) }
            if args.contains("-demo-gallery") { demoMode = true; game.demo("gallery") }
            if args.contains("-demo-gallery2") { demoMode = true; game.demo("gallery2") }
            if args.contains("-demo-town") { demoMode = true; game.demo("town") }
            if args.contains("-demo-cut3") { demoMode = true; game.demo("day"); game.cut = [Beat(art: "vista", who: "coldcreek", head: "Cold Creek", cap: ARRIVE["coldcreek"] ?? "")] }
            if args.contains("-demo-cut") { demoMode = true; game.demo("day"); game.cut = [STORY["varney"]![0]] }
            if args.contains("-demo-cut2") { demoMode = true; game.demo("day"); game.cut = [Beat(art: "vista", who: "irongulch", head: "Iron Gulch", cap: ARRIVE["irongulch"] ?? "")] }
            if args.contains("-demo-name") { demoMode = true; game.demo("day"); burnLogo.retitle("Iron Gulch", "Day 9"); logoOn = true; burnLogo.frozen = 0.45; burnLogo.reset(); burnLogo.ignite(after: 0) }
            if args.contains("-demo-cutrun") { demoMode = true; game.demo("day"); game.cut = [STORY["end"]![0]] }
            if args.contains("-demo-cutshut") { demoMode = true; game.demo("day"); game.cut = [STORY["locked"]![0]] }
            if args.contains("-demo-cut4") { demoMode = true; game.demo("day"); game.cut = [STORY["end"]![4]] }
        }
    }

    func setPaused(_ p: Bool) {
        paused = p
        last = 0
        if !p { sound.resume() }
        if p { saveGame() }
        if p && game.state == .play && !userPaused && !payOpen { openMenu() }       // not over the store's own sheet
    }

    // ---------- the saved game: written at every dawn, when something is built, and whenever the app is left
    private func saveGame() {
        if demoMode || game.state != .play || game.tripT >= 0 || game.over { return }
        if let d = try? JSONEncoder().encode(game.snapshot()) { UserDefaults.standard.set(d, forKey: saveKey) }
    }
    private func loadSave() -> SaveData? {
        guard let d = UserDefaults.standard.data(forKey: saveKey) else { return nil }
        return try? JSONDecoder().decode(SaveData.self, from: d)
    }
    private func refreshTitle() {
        restoreBtn.setTitle(game.unlocked ? "Full game unlocked" : "Restore purchase", for: .normal)
        restoreBtn.isUserInteractionEnabled = !game.unlocked
        unlockBtn.isHidden = game.unlocked
        unlockBtn.setTitle("Unlock all towns  \u{00B7}  " + (shop.product?.displayPrice ?? "$1.99"), for: .normal)
        if let s = loadSave() {
            let stage = stageOf(max(0, s.town))
            let key = s.place.flatMap { stage.contains($0) ? $0 : nil } ?? stage[0]
            startBtn.setTitle("Continue: day \(s.day), \(nice(PLACES[key]?.name ?? "Dustfall"))", for: .normal)
            newBtn.isHidden = false
            cheatBtn.isHidden = !TESTBUILD
            cheatBtn.setTitle("Cheat: +200 coins (now \(s.coins))", for: .normal)
        } else {
            startBtn.setTitle("Ride in", for: .normal)
            newBtn.isHidden = true
            cheatBtn.isHidden = true
        }
    }
    private func clearTouches() {
        stickTouch = nil; fireTouch = nil; tossTouch = nil; tStick = 0; tToss = false; tFire = false
        tossLatch = false; fireLatch = false
        knob.center = stickCenter
    }

    /// The cheat on the title screen: 200 coins straight into the saved game.
    @objc private func unlockTapped() { if !game.unlocked { showPay() } }
    @objc private func restoreTapped() {
        if game.unlocked { return }
        restoreBtn.setTitle("Looking\u{2026}", for: .normal)
        Task { [weak self] in
            let ok = await self?.shop.restore() ?? false
            guard let me = self else { return }
            if ok { me.game.unlocked = true; me.refreshTitle() } else { me.restoreBtn.setTitle("No purchase found", for: .normal) }
        }
    }
    @objc private func cheatTapped() {
        guard var s = loadSave() else { return }
        s.coins += 200
        if let d = try? JSONEncoder().encode(s) { UserDefaults.standard.set(d, forKey: saveKey) }
        refreshTitle()
    }

    @objc private func startTapped() {
        guard let s = loadSave() else { startGame(); return }
        sound.start()
        game.restore(s)
        clearTouches()
    }

    @objc private func startGame() {
        UserDefaults.standard.removeObject(forKey: saveKey)
        sound.start()
        game.beginIntro()
        clearTouches()
    }

    @objc private func openMenu() {
        if game.state != .play { return }
        userPaused = true
        pauseBox.isHidden = false
        pauseTitle.text = "Paused: \(nice(game.townName)), day \(game.day)"
        pauseStats.text = "\(game.coins) coins   \u{00B7}   \(game.folk.count) townsfolk   \u{00B7}   \(game.bank) in the bank"
        // the card drops into place and its buttons follow one after another; the star on the rule keeps a slow pulse
        unlockMenuBtn.isHidden = game.unlocked || TESTBUILD
        crewBtn.frame.size.width = (TESTBUILD || !game.unlocked) ? 134 : 280
        let items: [UIView] = [pausePlaque, pauseTitle, pauseRule, pauseStats, resumeBtn, soundBtn, mapBtn, crewBtn, townsBtn, unlockMenuBtn, restartBtn]
        for (i, v) in items.enumerated() {
            v.layer.removeAllAnimations()
            v.alpha = 0
            v.transform = i == 0 ? CGAffineTransform(scaleX: 0.9, y: 0.9) : CGAffineTransform(translationX: 0, y: 16)
            UIView.animate(withDuration: 0.34, delay: Double(i) * 0.04, usingSpringWithDamping: 0.78, initialSpringVelocity: 0.5, options: [.allowUserInteraction], animations: {
                v.alpha = 1; v.transform = .identity
            }, completion: nil)
        }
        UIView.animate(withDuration: 1.1, delay: 0.6, options: [.autoreverse, .repeat, .allowUserInteraction], animations: { self.pauseRule.alpha = 0.45 }, completion: nil)
        clearTouches()
        saveGame()
    }

    @objc private func closeMenu() {
        userPaused = false
        pauseBox.isHidden = true
        sheetBox.isHidden = true
        last = 0
        sound.resume()
    }

    /// The morning's takings, source by source: each row slides in after the last, with a coin for every coin paid.
    @objc private func closeDawn() { dawnHideAt = 0 }

    private func showDawn() {
        for v in dawnCard.subviews { v.removeFromSuperview() }
        let rows = game.dawnRows
        if rows.isEmpty { dawnCard.isHidden = true; return }
        let w: CGFloat = 236, rowH: CGFloat = 19
        let head = UILabel(frame: CGRect(x: 0, y: 6, width: w, height: 20))
        head.text = "Morning takings"; head.font = rye(14); head.textColor = gold; head.textAlignment = .center
        dawnCard.addSubview(head)
        var moving: [UIView] = []
        for (i, row) in rows.enumerated() {
            let y = 30 + CGFloat(i) * rowH
            let line = UIView(frame: CGRect(x: 0, y: y, width: w, height: rowH))
            let nm = UILabel(frame: CGRect(x: 12, y: 0, width: 96, height: rowH))
            nm.text = row.0; nm.font = serif(12.5); nm.textColor = cream; nm.adjustsFontSizeToFitWidth = true; nm.minimumScaleFactor = 0.7
            let dots = UILabel(frame: CGRect(x: 110, y: 0, width: 78, height: rowH))
            dots.text = row.1 > 0 ? String(repeating: "\u{25CF}", count: min(row.1, 9)) : ""
            dots.font = UIFont.systemFont(ofSize: 8); dots.textColor = gold
            let amt = UILabel(frame: CGRect(x: w - 66, y: 0, width: 54, height: rowH))
            amt.text = row.1 < 0 ? "robbed" : "+\(row.1)"
            amt.font = serif(13); amt.textAlignment = .right
            amt.textColor = row.1 < 0 ? UIColor(red: 0.9, green: 0.4, blue: 0.32, alpha: 1) : gold
            line.addSubview(nm); line.addSubview(dots); line.addSubview(amt)
            dawnCard.addSubview(line)
            moving.append(line)
        }
        let ty = 30 + CGFloat(rows.count) * rowH + 3
        let rule = UIView(frame: CGRect(x: 12, y: ty, width: w - 24, height: 1))
        rule.backgroundColor = gold.withAlphaComponent(0.5)
        let total = UILabel(frame: CGRect(x: 12, y: ty + 3, width: w - 24, height: 22))
        total.text = "\(game.dawnTotal) coins to pick up"; total.font = rye(14); total.textColor = gold; total.textAlignment = .right
        dawnCard.addSubview(rule); dawnCard.addSubview(total)
        moving.append(total)
        let bw = view.bounds.width, r = view.safeAreaInsets.right
        dawnCard.frame = CGRect(x: bw - max(r, 12) - w - 4, y: dayLabel.frame.maxY + 8, width: w, height: ty + 30)
        dawnCard.layer.removeAllAnimations()
        dawnCard.isHidden = false
        dawnCard.alpha = 0
        UIView.animate(withDuration: 0.3) { self.dawnCard.alpha = 1 }
        for (i, v) in moving.enumerated() {
            v.alpha = 0; v.transform = CGAffineTransform(translationX: 24, y: 0)
            UIView.animate(withDuration: 0.3, delay: 0.25 + Double(i) * 0.22, options: [], animations: { v.alpha = 1; v.transform = .identity }, completion: nil)
        }
        dawnHideAt = CACurrentMediaTime() + 5.5 + Double(rows.count) * 0.35
    }

    // ---------- two cards off the pause menu: who holds which job, and a way to step off the train at any town
    private func sheet(_ title: String, height: CGFloat) -> UIView {
        for v in sheetBox.subviews { v.removeFromSuperview() }
        let bw = view.bounds.width, bh = view.bounds.height
        let card = UIView(frame: CGRect(x: bw / 2 - 230, y: max(6, (bh - height) / 2), width: 460, height: height))
        card.backgroundColor = UIColor(red: 0.17, green: 0.11, blue: 0.07, alpha: 0.97)
        card.layer.cornerRadius = 12; card.layer.borderWidth = 2
        card.layer.borderColor = UIColor(red: 0.79, green: 0.6, blue: 0.24, alpha: 0.9).cgColor
        let head = UILabel(frame: CGRect(x: 16, y: 12, width: 428, height: 30))
        head.text = title; head.font = rye(20); head.textColor = gold; head.textAlignment = .center
        card.addSubview(head)
        let back = UIButton(type: .system)
        style(back, "Back", primary: true)
        back.frame = CGRect(x: 150, y: height - 54, width: 160, height: 42)
        back.addTarget(self, action: #selector(closeSheet), for: .touchUpInside)
        card.addSubview(back)
        sheetBox.addSubview(card)
        view.bringSubviewToFront(sheetBox)
        sheetBox.isHidden = false
        return card
    }
    @objc private func closeSheet() { sheetBox.isHidden = true }

    @objc private func openCrew() {
        let card = sheet("The crew", height: 300)
        let names: [Role: (String, String)] = [.folk: ("Townsfolk", "They build, and every two pay a coin at dawn."), .deputy: ("Deputies", "They guard the gates at night."), .miner: ("Prospectors", "Each brings a coin from the mine at dawn."), .rancher: ("Ranchers", "They raise the cattle east of town.")]
        for (i, row) in game.crew().enumerated() {
            let y = 50 + CGFloat(i) * 46
            let nm = names[row.0] ?? ("", "")
            let l1 = UILabel(frame: CGRect(x: 22, y: y, width: 290, height: 20))
            l1.text = "\(nm.0): \(row.1)"; l1.font = serif(16); l1.textColor = cream
            let l2 = UILabel(frame: CGRect(x: 22, y: y + 20, width: 290, height: 16))
            l2.text = nm.1; l2.font = serif(11.5, bold: false); l2.textColor = cream.withAlphaComponent(0.75)
            l2.adjustsFontSizeToFitWidth = true; l2.minimumScaleFactor = 0.7
            card.addSubview(l1); card.addSubview(l2)
            if row.0 != .folk && row.1 > 0 {
                let b = UIButton(type: .system)
                style(b, "Release one", primary: false)
                b.titleLabel?.font = serif(13)
                b.frame = CGRect(x: 320, y: y + 1, width: 122, height: 34)
                b.tag = i
                b.addTarget(self, action: #selector(releaseOne(_:)), for: .touchUpInside)
                card.addSubview(b)
            }
        }
    }
    @objc private func releaseOne(_ b: UIButton) {
        let rows = game.crew()
        if b.tag >= 0 && b.tag < rows.count { game.release(rows[b.tag].0) }
        openCrew()
    }

    @objc private func openTowns() {
        let card = sheet("Step off at any town", height: 300)
        for (i, stop) in STOPS.enumerated() {
            let b = UIButton(type: .system)
            style(b, nice(PLACES[stop.0]?.name ?? stop.0), primary: false)
            b.titleLabel?.font = serif(14)
            b.frame = CGRect(x: 22 + CGFloat(i % 2) * 212, y: 50 + CGFloat(i / 2) * 46, width: 204, height: 38)
            b.tag = i
            b.addTarget(self, action: #selector(jumpTown(_:)), for: .touchUpInside)
            card.addSubview(b)
        }
    }
    // ---------- the rest of the line: asked for once the first town is done, and whenever a locked town is picked
    private func showPay() {
        payOpen = true
        let card = sheet("Ride the whole line", height: TESTBUILD ? 310 : 268)
        for v in card.subviews where v is UIButton { v.removeFromSuperview() }
        let body = UILabel(frame: CGRect(x: 24, y: 44, width: 412, height: 78))
        body.numberOfLines = 0; body.textAlignment = .center; body.font = serif(15, bold: false); body.textColor = cream
        body.text = ((game.choosing || game.payAsk) ? "Dustfall is yours." : "The first town, Dustfall, is free to play.") + " Four bigger towns wait down the track: a river ferry, a sawmill in the pines, a copper smelter in the canyon, and Silas Crane at the end of the rails."
        card.addSubview(body)
        let buy = UIButton(type: .system)
        let price = shop.product?.displayPrice ?? "$1.99"
        style(buy, "Unlock all towns  \u{00B7}  " + price, primary: true)
        buy.frame = CGRect(x: 80, y: 130, width: 300, height: 46)
        buy.addTarget(self, action: #selector(payBuy), for: .touchUpInside)
        card.addSubview(buy)
        let rest = UIButton(type: .system)
        style(rest, "Restore purchase", primary: false)
        rest.titleLabel?.font = serif(14)
        rest.frame = CGRect(x: 40, y: 188, width: 184, height: 38)
        rest.addTarget(self, action: #selector(payRestore), for: .touchUpInside)
        card.addSubview(rest)
        let later = UIButton(type: .system)
        style(later, "Not now", primary: false)
        later.titleLabel?.font = serif(14)
        later.frame = CGRect(x: 236, y: 188, width: 184, height: 38)
        later.addTarget(self, action: #selector(payLater), for: .touchUpInside)
        card.addSubview(later)
        if TESTBUILD {
            // testers only: through the gate without the store
            let free = UIButton(type: .system)
            style(free, "Unlock for free (testing)", primary: false)
            free.titleLabel?.font = serif(14)
            free.frame = CGRect(x: 110, y: 234, width: 240, height: 36)
            free.addTarget(self, action: #selector(payFree), for: .touchUpInside)
            card.addSubview(free)
        }
        payNote.frame = CGRect(x: 24, y: TESTBUILD ? 276 : 234, width: 412, height: 22)
        payNote.textAlignment = .center; payNote.font = serif(13, bold: false); payNote.textColor = gold; payNote.text = ""
        card.addSubview(payNote)
    }
    private func payFinish() {
        game.unlocked = true
        sheetBox.isHidden = true; payOpen = false
        refreshTitle()
        if userPaused { closeMenu() }      // the store's sheet may have paused the game: bought, it rides straight on
        if game.payAsk { game.payDone() }
        hapDone.notificationOccurred(.success)
        if game.choosing, let key = payKey { payKey = nil; mapBox.isHidden = true; mapChoose = false; game.arrive(key) }
        else if !mapBox.isHidden { showMap(choose: mapChoose) }      // the padlocks come off the sheet
        last = 0
    }
    @objc private func payFree() { shop.grant(true); payFinish() }
    @objc private func payBuy() {
        if shop.product == nil {
            payNote.text = "The store can\u{2019}t be reached just now. Try again in a moment."
            Task { [weak self] in await self?.shop.refresh() }
            return
        }
        if buying { return }
        buying = true
        payNote.text = "Asking the store\u{2026}"
        Task { [weak self] in
            let ok = await self?.shop.buy() ?? false
            self?.buying = false
            if ok { self?.payFinish() } else if self?.game.unlocked == true { self?.payFinish() } else { self?.payNote.text = "Nothing was bought." }
        }
    }
    @objc private func payRestore() {
        payNote.text = "Looking\u{2026}"
        Task { [weak self] in
            let ok = await self?.shop.restore() ?? false
            if ok { self?.payFinish() } else { self?.payNote.text = "No purchase found on this Apple ID." }
        }
    }
    @objc private func payLater() {
        sheetBox.isHidden = true; payOpen = false
        if game.payAsk || game.choosing { payKey = nil; mapBox.isHidden = true; mapChoose = false; game.payLater() }
        last = 0
    }

    @objc private func jumpTown(_ b: UIButton) {
        closeMenu()
        game.jump(b.tag)
        last = 0
    }

    // ---------- the territory, drawn as a surveyor's sheet: the country in its own colours, a river off the snow range,
    // the railroad running town to town across it
    private func showMap(choose: Bool) {
        mapChoose = choose
        for v in mapBox.subviews { v.removeFromSuperview() }
        mapBox.frame = view.bounds
        mapBox.isHidden = false
        let bw = view.bounds.width, bh = view.bounds.height
        let ins = view.safeAreaInsets
        let l = max(ins.left, 16), r = max(ins.right, 16)
        let ink = UIColor(red: 0.16, green: 0.1, blue: 0.06, alpha: 1)
        let rust = UIColor(red: 0.54, green: 0.18, blue: 0.15, alpha: 1)
        let paper = UIColor(red: 0.93, green: 0.86, blue: 0.68, alpha: 1)
        let n = STAGES.count
        let cur = game.town % n, nxt = (cur + 1) % n
        let reach = max(cur, min(n - 1, game.front))
        // the sheet inside its margins
        let mx = l + 18, my: CGFloat = 50
        let mw = bw - l - r - 36, mh = bh - my - 58
        func P(_ fx: CGFloat, _ fy: CGFloat) -> CGPoint { return CGPoint(x: mx + fx * mw, y: my + fy * mh) }
        let spots: [CGPoint] = [P(0.09, 0.70), P(0.29, 0.36), P(0.50, 0.68), P(0.70, 0.34), P(0.90, 0.60)]
        let above: [Bool] = [false, true, false, true, false]
        func stop(_ i: Int) -> CGPoint { return spots[max(0, min(i, spots.count - 1))] }
        for ly in mapLayers { ly.removeAllAnimations(); ly.removeFromSuperlayer() }
        mapLayers = []
        var zi: UInt32 = 0
        func put(_ ly: CALayer) { mapBox.layer.insertSublayer(ly, at: zi); zi += 1; mapLayers.append(ly) }
        let parch = CAGradientLayer()
        parch.type = .radial
        parch.colors = [UIColor(red: 0.91, green: 0.83, blue: 0.63, alpha: 1).cgColor, UIColor(red: 0.82, green: 0.7, blue: 0.47, alpha: 1).cgColor, UIColor(red: 0.5, green: 0.36, blue: 0.2, alpha: 1).cgColor]
        parch.locations = [0, 0.72, 1]
        parch.startPoint = CGPoint(x: 0.5, y: 0.5)
        parch.endPoint = CGPoint(x: 1.06, y: 1.2)
        parch.frame = view.bounds
        put(parch)
        // the rails bend their way between towns
        func bend(_ a: CGPoint, _ b: CGPoint, _ i: Int) -> CGPoint {
            let dx = b.x - a.x, dy = b.y - a.y
            let len = max(1, (dx * dx + dy * dy).squareRoot())
            let k: CGFloat = i % 2 == 0 ? 24 : -24
            return CGPoint(x: (a.x + b.x) / 2 - dy / len * k, y: (a.y + b.y) / 2 + dx / len * k)
        }
        func quad(_ a: CGPoint, _ c: CGPoint, _ b: CGPoint, _ u: CGFloat) -> CGPoint {
            let v = 1 - u
            let x = v * v * a.x + 2 * v * u * c.x + u * u * b.x
            let y = v * v * a.y + 2 * v * u * c.y + u * u * b.y
            return CGPoint(x: x, y: y)
        }
        var railPts: [CGPoint] = []
        for i in 0..<(n - 1) {
            let a = stop(i), b = stop(i + 1)
            let c = bend(a, b, i)
            for q in 0...16 { railPts.append(quad(a, c, b, CGFloat(q) / 16)) }
        }
        // a smooth line through a handful of points, with a little wander put on it
        func spline(_ w: [CGPoint], _ per: Int, _ wander: CGFloat) -> [CGPoint] {
            var out: [CGPoint] = []
            if w.count < 2 { return w }
            for i in 0..<(w.count - 1) {
                let p0 = w[max(0, i - 1)], p1 = w[i], p2 = w[i + 1], p3 = w[min(w.count - 1, i + 2)]
                for q in 0..<per {
                    let u = CGFloat(q) / CGFloat(per)
                    let u2 = u * u, u3 = u2 * u
                    let ax = 2 * p1.x + (p2.x - p0.x) * u
                    let bx = (2 * p0.x - 5 * p1.x + 4 * p2.x - p3.x) * u2
                    let cx = (3 * p1.x - p0.x - 3 * p2.x + p3.x) * u3
                    let ay = 2 * p1.y + (p2.y - p0.y) * u
                    let by = (2 * p0.y - 5 * p1.y + 4 * p2.y - p3.y) * u2
                    let cy = (3 * p1.y - p0.y - 3 * p2.y + p3.y) * u3
                    let m = CGFloat(out.count)
                    out.append(CGPoint(x: 0.5 * (ax + bx + cx) + sin(m * 0.83) * wander, y: 0.5 * (ay + by + cy) + cos(m * 0.57) * wander * 0.8))
                }
            }
            out.append(w[w.count - 1])
            return out
        }
        func path(_ pts: [CGPoint]) -> UIBezierPath {
            let p = UIBezierPath()
            p.move(to: pts[0])
            for q in pts.dropFirst() { p.addLine(to: q) }
            p.lineCapStyle = .round; p.lineJoinStyle = .round
            return p
        }
        // the river rises at a lake in the snow range, takes a creek from the north, passes Redwater and runs out south-west
        let lake = P(0.82, 0.09)
        let riverPts = spline([lake, P(0.64, 0.12), P(0.50, 0.22), P(0.38, 0.41), P(0.33, 0.58), P(0.24, 0.80), P(0.19, 1.12)], 12, 3)
        let creekPts = spline([P(0.39, -0.14), P(0.43, 0.06), P(0.50, 0.22)], 10, 2)
        let river = path(riverPts)
        let nameAt = riverPts[min(riverPts.count - 1, 54)]
        // what the country may not be drawn over
        var keep: [CGRect] = []
        let cart = CGRect(x: l + 16, y: 15, width: 216, height: 42)
        keep.append(cart)
        keep.append(CGRect(x: bw / 2 - 86, y: bh - 54, width: 172, height: 48))
        keep.append(CGRect(x: l + 6, y: bh - 74, width: 58, height: 62))
        keep.append(CGRect(x: bw - r - 168, y: bh - 44, width: 160, height: 34))
        keep.append(CGRect(x: nameAt.x - 22, y: nameAt.y - 20, width: 62, height: 50))
        for q in [P(0.0, 0.45), P(0.13, 0.07), P(0.41, 0.94), P(0.57, 0.0), P(0.82, 0.92)] { keep.append(CGRect(x: q.x - 4, y: q.y - 2, width: 124, height: 18)) }
        var plates: [CGRect] = []
        for i in 0..<n {
            let p = stop(i)
            let rc = CGRect(x: p.x - 58, y: above[i % above.count] ? p.y - 44 : p.y + 9, width: 116, height: 34)
            plates.append(rc)
            keep.append(rc.insetBy(dx: 6, dy: 0))
            keep.append(CGRect(x: p.x - 11, y: p.y - 11, width: 22, height: 22))
        }
        let seeds: [(CGPoint, Int)] = [(spots[0], 0), (spots[1], 1), (spots[2], 2), (spots[3], 3), (spots[4], 4), (P(0.87, 0.03), 4), (P(-0.03, 0.3), 0)]
        func biome(_ x: CGFloat, _ y: CGFloat, _ j: Int) -> Int {
            var best = 0
            var bd = CGFloat.greatestFiniteMagnitude
            for (k, s) in seeds.enumerated() {
                let dx = x - s.0.x, dy = (y - s.0.y) * 1.2
                let d = (dx * dx + dy * dy).squareRoot() + CGFloat(hashN(Double(k) * 7.31 + Double(j) * 0.173)) * 44
                if d < bd { bd = d; best = s.1 }
            }
            return best
        }
        func blocked(_ x: CGFloat, _ y: CGFloat, _ d: CGFloat) -> Bool {
            for p in railPts where abs(p.x - x) < d + 3 && abs(p.y - y) < d + 3 { return true }
            for p in riverPts where abs(p.x - x) < d && abs(p.y - y) < d { return true }
            for p in creekPts where abs(p.x - x) < d - 3 && abs(p.y - y) < d - 3 { return true }
            if abs(lake.x - x) < d + 12 && abs(lake.y - y) < d + 6 { return true }
            for rc in keep where rc.insetBy(dx: -d * 0.7, dy: -d * 0.5).contains(CGPoint(x: x, y: y)) { return true }
            return false
        }
        let land = UIGraphicsImageRenderer(size: view.bounds.size).image { rc in
            let cg = rc.cgContext
            let inkC = ink.withAlphaComponent(0.6)
            func hh(_ a: Int, _ b: Int) -> CGFloat { return CGFloat(hashN(Double(a) * 12.9898 + Double(b) * 78.233 + 0.5)) }
            func line(_ pts: [CGFloat], _ col: UIColor, _ w: CGFloat) {
                let p = UIBezierPath()
                p.move(to: CGPoint(x: pts[0], y: pts[1]))
                var i = 2
                while i + 1 < pts.count { p.addLine(to: CGPoint(x: pts[i], y: pts[i + 1])); i += 2 }
                col.setStroke(); p.lineWidth = w; p.lineCapStyle = .round; p.lineJoinStyle = .round; p.stroke()
            }
            func shape(_ pts: [CGFloat], _ fill: UIColor, outline: Bool = true) {
                let p = UIBezierPath()
                p.move(to: CGPoint(x: pts[0], y: pts[1]))
                var i = 2
                while i + 1 < pts.count { p.addLine(to: CGPoint(x: pts[i], y: pts[i + 1])); i += 2 }
                p.close()
                fill.setFill(); p.fill()
                if outline { inkC.setStroke(); p.lineWidth = 1; p.lineJoinStyle = .round; p.stroke() }
            }
            // paper: stains, foxing and the grain of it
            for i in 0..<26 {
                UIColor(red: 0.55, green: 0.38, blue: 0.18, alpha: 0.05).setFill()
                UIBezierPath(ovalIn: CGRect(x: hh(i, 1) * bw - 30, y: hh(i, 2) * bh - 20, width: 30 + hh(i, 3) * 90, height: 16 + hh(i, 4) * 44)).fill()
            }
            UIColor(red: 0.3, green: 0.2, blue: 0.1, alpha: 0.1).setFill()
            for i in 0..<420 { UIBezierPath(rect: CGRect(x: hh(i, 51) * bw, y: hh(i, 52) * bh, width: 1, height: 1)).fill() }
            // the lie of the land, washed in: sand, meadow, forest, red rock and snow
            let space = CGColorSpaceCreateDeviceRGB()
            let tints: [UIColor] = [
                UIColor(red: 0.93, green: 0.72, blue: 0.38, alpha: 0.2),
                UIColor(red: 0.5, green: 0.64, blue: 0.3, alpha: 0.22),
                UIColor(red: 0.2, green: 0.42, blue: 0.24, alpha: 0.24),
                UIColor(red: 0.8, green: 0.38, blue: 0.22, alpha: 0.2),
                UIColor(red: 0.95, green: 0.97, blue: 1, alpha: 0.5)]
            var wy: CGFloat = 0
            var wj = 0
            while wy < bh + 30 {
                var wx: CGFloat = 0
                while wx < bw + 30 {
                    let c = tints[biome(wx, wy, 900 + wj)]
                    if let g = CGGradient(colorsSpace: space, colors: [c.cgColor, c.withAlphaComponent(0).cgColor] as CFArray, locations: [0, 1]) {
                        let at = CGPoint(x: wx, y: wy)
                        cg.drawRadialGradient(g, startCenter: at, startRadius: 0, endCenter: at, endRadius: 62, options: [])
                    }
                    wx += 44; wj += 1
                }
                wy += 40
            }
            // the surveyor's grid, with its degrees along the top
            let small = UIFont(name: "Georgia-Italic", size: 8) ?? UIFont.systemFont(ofSize: 8)
            for q in 0..<5 {
                let gx = mx + mw * (0.1 + CGFloat(q) * 0.2)
                line([gx, 10, gx - 6, bh - 10], ink.withAlphaComponent(0.13), 0.6)
                ("\(113 - q)\u{00B0}" as NSString).draw(at: CGPoint(x: gx + 3, y: 11), withAttributes: [.font: small, .foregroundColor: ink.withAlphaComponent(0.55)])
            }
            for q in 0..<3 {
                let gy = my + mh * (0.12 + CGFloat(q) * 0.38)
                line([10, gy, bw - 10, gy + 4], ink.withAlphaComponent(0.13), 0.6)
                ("\(37 - q)\u{00B0}" as NSString).draw(at: CGPoint(x: 12, y: gy + 1), withAttributes: [.font: small, .foregroundColor: ink.withAlphaComponent(0.55)])
            }
            // the old wagon road in from the west
            let road = path(spline([P(-0.14, 0.9), P(-0.02, 0.84), stop(0)], 8, 1.5))
            ink.withAlphaComponent(0.55).setStroke()
            road.lineWidth = 1; road.setLineDash([3, 3], count: 2, phase: 0); road.stroke()
            // water: banks inked dark, the stream widening as it runs down
            let bank = UIColor(red: 0.16, green: 0.3, blue: 0.42, alpha: 0.75)
            let water = UIColor(red: 0.5, green: 0.7, blue: 0.8, alpha: 1)
            func stream(_ pts: [CGPoint], _ w0: CGFloat, _ w1: CGFloat, _ over: CGFloat, _ col: UIColor) {
                col.setStroke()
                for i in 1..<pts.count {
                    let seg = UIBezierPath()
                    seg.move(to: pts[i - 1]); seg.addLine(to: pts[i])
                    seg.lineCapStyle = .round
                    seg.lineWidth = w0 + (w1 - w0) * CGFloat(i) / CGFloat(pts.count) + over
                    seg.stroke()
                }
            }
            stream(creekPts, 1, 2.2, 1.4, bank); stream(riverPts, 2, 7, 1.6, bank)
            stream(creekPts, 1, 2.2, 0, water); stream(riverPts, 2, 7, 0, water)
            let lk = UIBezierPath(ovalIn: CGRect(x: lake.x - 15, y: lake.y - 8, width: 32, height: 15))
            water.setFill(); lk.fill(); bank.setStroke(); lk.lineWidth = 1; lk.stroke()
            line([lake.x - 7, lake.y - 2, lake.x + 5, lake.y - 2], bank.withAlphaComponent(0.4), 0.7)
            line([lake.x - 3, lake.y + 2, lake.x + 9, lake.y + 2], bank.withAlphaComponent(0.4), 0.7)
            func cactus(_ x: CGFloat, _ y: CGFloat, _ k: CGFloat) {
                let g2 = UIColor(red: 0.33, green: 0.46, blue: 0.26, alpha: 0.8)
                line([x, y, x, y - 13 * k], g2, 2.8 * k)
                line([x - 4 * k, y - 9 * k, x - 4 * k, y - 5 * k, x, y - 5 * k], g2, 2 * k)
                line([x + 4 * k, y - 11 * k, x + 4 * k, y - 7 * k, x, y - 7 * k], g2, 2 * k)
            }
            func mesa(_ x: CGFloat, _ y: CGFloat, _ w: CGFloat, _ t: CGFloat, _ red: Bool) {
                shape([x - w / 2, y, x - w * 0.36, y - t, x + w * 0.3, y - t, x + w / 2, y], red ? UIColor(red: 0.76, green: 0.42, blue: 0.26, alpha: 0.6) : UIColor(red: 0.8, green: 0.56, blue: 0.34, alpha: 0.55))
                shape([x + w * 0.12, y, x + w * 0.16, y - t, x + w * 0.3, y - t, x + w / 2, y], ink.withAlphaComponent(0.2), outline: false)
                line([x - w * 0.4, y - t * 0.62, x + w * 0.36, y - t * 0.62], inkC.withAlphaComponent(0.3), 0.8)
                line([x - w * 0.45, y - t * 0.3, x + w * 0.43, y - t * 0.3], inkC.withAlphaComponent(0.3), 0.8)
            }
            func mountain(_ x: CGFloat, _ y: CGFloat, _ w: CGFloat, _ t: CGFloat) {
                shape([x - w / 2, y, x, y - t, x + w / 2, y], UIColor(red: 0.6, green: 0.56, blue: 0.54, alpha: 0.7), outline: false)
                shape([x, y - t, x + w / 2, y, x + w * 0.1, y, x + w * 0.04, y - t * 0.45], ink.withAlphaComponent(0.24), outline: false)
                shape([x - w * 0.17, y - t * 0.66, x, y - t, x + w * 0.17, y - t * 0.66, x + w * 0.07, y - t * 0.56, x, y - t * 0.68, x - w * 0.08, y - t * 0.54], UIColor(white: 1, alpha: 0.92), outline: false)
                line([x - w / 2, y, x, y - t, x + w / 2, y], inkC, 1.1)
                line([x - w * 0.2, y - t * 0.2, x - w * 0.1, y - t * 0.38], inkC.withAlphaComponent(0.35), 0.8)
            }
            func pine(_ x: CGFloat, _ y: CGFloat, _ k: CGFloat, _ snow: Bool) {
                line([x, y, x, y - 4 * k], UIColor(red: 0.3, green: 0.2, blue: 0.12, alpha: 0.8), 1.4)
                let g2 = snow ? UIColor(red: 0.3, green: 0.42, blue: 0.38, alpha: 0.85) : UIColor(red: 0.2, green: 0.38, blue: 0.24, alpha: 0.85)
                for j in 0..<3 {
                    let yy = y - 3 * k - CGFloat(j) * 4 * k, ww = (6 - CGFloat(j) * 1.5) * k
                    shape([x - ww, yy, x, yy - 6 * k, x + ww, yy], g2, outline: false)
                    if snow { shape([x - ww * 0.5, yy - 3 * k, x, yy - 6 * k, x + ww * 0.5, yy - 3 * k], UIColor(white: 1, alpha: 0.85), outline: false) }
                }
            }
            func dune(_ x: CGFloat, _ y: CGFloat, _ w: CGFloat) {
                let p = UIBezierPath()
                p.move(to: CGPoint(x: x - w / 2, y: y))
                p.addQuadCurve(to: CGPoint(x: x + w / 2, y: y), controlPoint: CGPoint(x: x - w * 0.1, y: y - w * 0.36))
                UIColor(red: 0.86, green: 0.7, blue: 0.42, alpha: 0.5).setFill(); p.fill()
                inkC.withAlphaComponent(0.4).setStroke(); p.lineWidth = 0.9; p.stroke()
                for j in 0..<3 { UIBezierPath(ovalIn: CGRect(x: x - w * 0.3 + CGFloat(j) * w * 0.3, y: y + 3, width: 1.4, height: 1.4)).fill() }
            }
            func tree(_ x: CGFloat, _ y: CGFloat, _ k: CGFloat) {
                line([x, y, x, y - 5 * k], UIColor(red: 0.3, green: 0.2, blue: 0.12, alpha: 0.8), 1.4)
                UIColor(red: 0.34, green: 0.5, blue: 0.26, alpha: 0.8).setFill()
                UIBezierPath(ovalIn: CGRect(x: x - 5 * k, y: y - 13 * k, width: 10 * k, height: 9 * k)).fill()
                UIBezierPath(ovalIn: CGRect(x: x - 2 * k, y: y - 15 * k, width: 7 * k, height: 7 * k)).fill()
            }
            func tuft(_ x: CGFloat, _ y: CGFloat) {
                let g2 = UIColor(red: 0.36, green: 0.52, blue: 0.28, alpha: 0.75)
                line([x - 2, y, x - 3, y - 4], g2, 1); line([x, y, x, y - 5], g2, 1); line([x + 2, y, x + 3.4, y - 4], g2, 1)
            }
            // the country itself, row by row so the nearer hills stand in front of the farther
            var gyI = 0
            var yy: CGFloat = 20
            while yy < bh - 12 {
                var gxI = 0
                var xx: CGFloat = 16
                while xx < bw - 10 {
                    let jx = xx + (hh(gxI, gyI) - 0.5) * 22, jy = yy + (hh(gxI + 31, gyI + 7) - 0.5) * 14
                    let rr = hh(gxI + 5, gyI + 13), kk = 0.55 + hh(gxI + 9, gyI + 3) * 0.35
                    let bi = biome(jx, jy, gxI * 17 + gyI * 5)
                    gxI += 1; xx += 30
                    if blocked(jx, jy - 5, bi == 4 ? 21 : 13) { continue }
                    if bi == 0 {
                        if rr < 0.2 { cactus(jx, jy, kk) } else if rr < 0.32 { mesa(jx, jy, 30 * kk, 13 * kk, false) } else if rr < 0.5 { dune(jx, jy, 26 * kk) }
                    } else if bi == 1 {
                        if rr < 0.4 { tuft(jx, jy) } else if rr < 0.64 { tree(jx, jy, kk) }
                    } else if bi == 2 {
                        if rr < 0.84 { pine(jx, jy, kk, false); pine(jx + 8 * kk, jy + 3, kk * 0.8, false) }
                    } else if bi == 3 {
                        if rr < 0.5 { mesa(jx, jy, 30 * kk, 22 * kk, true) } else if rr < 0.64 { cactus(jx, jy, kk * 0.9) }
                    } else {
                        if rr < 0.62 { mountain(jx, jy, 46 * kk, 36 * kk) } else if rr < 0.8 { pine(jx, jy, kk, true) }
                    }
                }
                yy += 22; gyI += 1
            }
            // the names of the country, lettered wide
            let wide = UIFont(name: "Georgia-Italic", size: 10) ?? UIFont.systemFont(ofSize: 10)
            func letter(_ s: String, _ at: CGPoint) {
                (s as NSString).draw(at: at, withAttributes: [.font: wide, .foregroundColor: ink.withAlphaComponent(0.5), .kern: 3.2])
            }
            letter("HIGH DESERT", P(0.0, 0.45))
            letter("RIVER VALLEY", P(0.13, 0.07))
            letter("PINE COUNTRY", P(0.41, 0.94))
            letter("CANYON LANDS", P(0.57, 0.0))
            letter("SNOW RANGE", P(0.82, 0.92))
            // the river's name, set along its bank
            cg.saveGState()
            cg.translateBy(x: nameAt.x + 9, y: nameAt.y + 6)
            cg.rotate(by: -0.82)
            ("Red Water R." as NSString).draw(at: CGPoint(x: -26, y: 0), withAttributes: [.font: UIFont(name: "Georgia-Italic", size: 9) ?? UIFont.systemFont(ofSize: 9), .foregroundColor: UIColor(red: 0.14, green: 0.27, blue: 0.4, alpha: 0.9)])
            cg.restoreGState()
            // a scale of miles
            let sx = bw - r - 158, sy = bh - 24
            for q in 0..<4 {
                (q % 2 == 0 ? ink.withAlphaComponent(0.8) : paper).setFill()
                UIBezierPath(rect: CGRect(x: sx + CGFloat(q) * 26, y: sy, width: 26, height: 4)).fill()
            }
            ink.withAlphaComponent(0.8).setStroke()
            let sb = UIBezierPath(rect: CGRect(x: sx, y: sy, width: 104, height: 4)); sb.lineWidth = 0.7; sb.stroke()
            ("0" as NSString).draw(at: CGPoint(x: sx - 2, y: sy - 11), withAttributes: [.font: small, .foregroundColor: ink])
            ("50" as NSString).draw(at: CGPoint(x: sx + 47, y: sy - 11), withAttributes: [.font: small, .foregroundColor: ink])
            ("100 miles" as NSString).draw(at: CGPoint(x: sx + 96, y: sy - 11), withAttributes: [.font: small, .foregroundColor: ink])
            // the title block
            paper.withAlphaComponent(0.9).setFill(); UIBezierPath(rect: cart).fill()
            inkC.setStroke()
            let c1 = UIBezierPath(rect: cart); c1.lineWidth = 1.6; c1.stroke()
            let c2 = UIBezierPath(rect: cart.insetBy(dx: 3, dy: 3)); c2.lineWidth = 0.6; c2.stroke()
            // a ruled border, as on a surveyor's sheet
            let b1 = UIBezierPath(rect: view.bounds.insetBy(dx: 5, dy: 5)); b1.lineWidth = 2; b1.stroke()
            let b2 = UIBezierPath(rect: view.bounds.insetBy(dx: 9, dy: 9)); b2.lineWidth = 0.7; b2.stroke()
            // the creases where the sheet has been folded
            for q in 1...2 {
                let fx = bw * CGFloat(q) / 3
                line([fx, 0, fx, bh], ink.withAlphaComponent(0.09), 1)
                line([fx + 1.2, 0, fx + 1.2, bh], UIColor(white: 1, alpha: 0.16), 1)
            }
            line([0, bh * 0.5, bw, bh * 0.5], ink.withAlphaComponent(0.08), 1)
            line([0, bh * 0.5 + 1.2, bw, bh * 0.5 + 1.2], UIColor(white: 1, alpha: 0.14), 1)
        }
        let landLayer = CALayer()
        landLayer.frame = view.bounds
        landLayer.contents = land.cgImage
        put(landLayer)
        // light running down the river
        let flow = CAShapeLayer()
        flow.frame = view.bounds
        flow.path = river.cgPath
        flow.fillColor = nil
        flow.strokeColor = UIColor(white: 1, alpha: 0.6).cgColor
        flow.lineWidth = 1.2
        flow.lineDashPattern = [4, 17]
        flow.lineCap = .round
        let fa = CABasicAnimation(keyPath: "lineDashPhase")
        fa.fromValue = 0; fa.toValue = -21; fa.duration = 1.5; fa.repeatCount = .infinity
        flow.add(fa, forKey: "flow")
        put(flow)
        // the railroad: a rail with ties across it
        let tp = UIBezierPath()
        for i in 0..<(n - 1) { let a = stop(i), b = stop(i + 1); tp.move(to: a); tp.addQuadCurve(to: b, controlPoint: bend(a, b, i)) }
        let ties = CAShapeLayer()
        ties.frame = view.bounds; ties.path = tp.cgPath; ties.fillColor = nil
        ties.strokeColor = ink.withAlphaComponent(0.8).cgColor; ties.lineWidth = 6; ties.lineDashPattern = [1.3, 4.7]
        put(ties)
        let track = CAShapeLayer()
        track.frame = view.bounds; track.path = tp.cgPath; track.fillColor = nil
        track.strokeColor = ink.withAlphaComponent(0.9).cgColor; track.lineWidth = 1.6
        put(track)
        // cloud shadows crossing the country
        for i in 0..<2 {
            let cs = CAShapeLayer()
            let cwid: CGFloat = 220 + CGFloat(i) * 90
            cs.path = UIBezierPath(ovalIn: CGRect(x: -cwid / 2, y: -34, width: cwid, height: 68 + CGFloat(i) * 20)).cgPath
            cs.fillColor = UIColor(red: 0.2, green: 0.12, blue: 0.05, alpha: 0.08).cgColor
            cs.position = CGPoint(x: -200, y: bh * (i == 0 ? 0.36 : 0.7))
            let ca = CABasicAnimation(keyPath: "position.x")
            ca.fromValue = -200; ca.toValue = bw + 200; ca.duration = 34 + Double(i) * 17; ca.repeatCount = .infinity; ca.timeOffset = Double(i) * 9
            cs.add(ca, forKey: "drift")
            put(cs)
        }
        // a train working the line you have already opened
        if reach > 0 {
            let rp = UIBezierPath()
            rp.move(to: stop(0))
            for k in 1...reach { rp.addQuadCurve(to: stop(k), controlPoint: bend(stop(k - 1), stop(k), k - 1)) }
            let loco = CAShapeLayer()
            let lp = UIBezierPath(roundedRect: CGRect(x: -7, y: -3, width: 14, height: 6), cornerRadius: 1.5)
            lp.append(UIBezierPath(rect: CGRect(x: 2, y: -6, width: 3, height: 4)))
            lp.append(UIBezierPath(rect: CGRect(x: -17, y: -2.5, width: 8, height: 5)))
            loco.path = lp.cgPath
            loco.fillColor = UIColor(red: 0.48, green: 0.14, blue: 0.11, alpha: 1).cgColor
            loco.strokeColor = ink.cgColor; loco.lineWidth = 1
            loco.position = stop(0)
            let ka = CAKeyframeAnimation(keyPath: "position")
            ka.path = rp.cgPath; ka.calculationMode = .paced; ka.rotationMode = .rotateAuto
            ka.duration = 3.2 * Double(reach); ka.repeatCount = .infinity
            loco.add(ka, forKey: "run")
            put(loco)
        }
        // a compass rose, its needle never quite still
        let rose = CAShapeLayer()
        let cp = UIBezierPath(ovalIn: CGRect(x: -17, y: -17, width: 34, height: 34))
        for q in 0..<4 {
            let an = CGFloat(q) * .pi / 2
            let tip = CGPoint(x: sin(an) * 22, y: -cos(an) * 22)
            cp.move(to: tip); cp.addLine(to: CGPoint(x: sin(an + 0.5) * 5, y: -cos(an + 0.5) * 5)); cp.addLine(to: CGPoint(x: sin(an - 0.5) * 5, y: -cos(an - 0.5) * 5)); cp.close()
        }
        rose.path = cp.cgPath
        rose.fillColor = UIColor(red: 0.54, green: 0.18, blue: 0.15, alpha: 0.75).cgColor
        rose.strokeColor = ink.withAlphaComponent(0.8).cgColor; rose.lineWidth = 1
        rose.position = CGPoint(x: l + 34, y: bh - 44)
        let wa = CABasicAnimation(keyPath: "transform.rotation.z")
        wa.fromValue = -0.07; wa.toValue = 0.07; wa.duration = 2.3; wa.autoreverses = true; wa.repeatCount = .infinity
        wa.timingFunction = CAMediaTimingFunction(name: .easeInEaseOut)
        rose.add(wa, forKey: "wobble")
        put(rose)
        // the title block's lettering
        let head = UILabel(frame: CGRect(x: cart.minX + 6, y: cart.minY + 4, width: cart.width - 12, height: 21))
        head.text = choose ? (cur == reach ? "Next stop" : "Where to?") : "The Territory"
        head.font = rye(17); head.textColor = rust; head.textAlignment = .center
        head.adjustsFontSizeToFitWidth = true; head.minimumScaleFactor = 0.6
        mapBox.addSubview(head)
        let sub = UILabel(frame: CGRect(x: cart.minX + 6, y: cart.minY + 24, width: cart.width - 12, height: 13))
        sub.text = choose ? (cur == reach ? "You step off at \(nice(PLACES[STAGES[nxt][0]]?.name ?? "the next town")) with \(game.carryOut()) coins" : "Tap any town you have reached") : (reach > 0 ? "Tap a town you have reached to ride back to it" : "The Crane C. & R. line and its five towns")
        sub.font = UIFont(name: "Georgia-Italic", size: 9.5) ?? serif(9.5, bold: false); sub.textColor = ink; sub.textAlignment = .center
        sub.adjustsFontSizeToFitWidth = true; sub.minimumScaleFactor = 0.7
        mapBox.addSubview(sub)
        // the towns: a ringed dot each, filled where you have been, red where you stand
        for (i, opts) in STAGES.enumerated() {
            guard let key = opts.first, let pl = PLACES[key] else { continue }
            let p = stop(i)
            let been = i != cur && i <= reach
            let hereNow = i == cur && key == game.place
            let pick = choose && i == nxt && cur == reach
            let shut = i > 0 && !game.unlocked && !been && !hereNow
            let ring = CAShapeLayer()
            ring.path = UIBezierPath(ovalIn: CGRect(x: -6, y: -6, width: 12, height: 12)).cgPath
            ring.fillColor = paper.cgColor; ring.strokeColor = ink.cgColor; ring.lineWidth = 1.7
            ring.position = p
            put(ring)
            if been || hereNow {
                let dot = CAShapeLayer()
                dot.path = UIBezierPath(ovalIn: CGRect(x: -3.2, y: -3.2, width: 6.4, height: 6.4)).cgPath
                dot.fillColor = (hereNow ? rust : ink).cgColor
                dot.position = p
                put(dot)
            }
            if shut {
                // the line past the first town is chained until it is bought: a padlock by each town
                let at = CGPoint(x: p.x + 12, y: p.y - 9)
                let bow = CAShapeLayer()
                bow.path = UIBezierPath(arcCenter: CGPoint(x: 0, y: -1), radius: 3, startAngle: .pi, endAngle: 0, clockwise: true).cgPath
                bow.fillColor = nil; bow.strokeColor = ink.cgColor; bow.lineWidth = 1.7; bow.position = at
                put(bow)
                let body = CAShapeLayer()
                body.path = UIBezierPath(roundedRect: CGRect(x: -4.5, y: -1, width: 9, height: 7.5), cornerRadius: 1.5).cgPath
                body.fillColor = gold.cgColor; body.strokeColor = ink.cgColor; body.lineWidth = 1.2; body.position = at
                put(body)
            }
            if hereNow || pick {
                // where you are, and where you may go, glow slowly
                let halo = CAShapeLayer()
                halo.path = UIBezierPath(ovalIn: CGRect(x: -11, y: -11, width: 22, height: 22)).cgPath
                halo.fillColor = nil; halo.strokeColor = (hereNow ? gold : UIColor.white).cgColor; halo.lineWidth = 2.4
                halo.position = p
                let ga = CABasicAnimation(keyPath: "opacity")
                ga.fromValue = 0.15; ga.toValue = 1; ga.duration = 0.9; ga.autoreverses = true; ga.repeatCount = .infinity
                halo.add(ga, forKey: "glow")
                put(halo)
            }
            let b = UIButton(type: .custom)
            // the name and the dot are one target: tap either
            let up = above[i % above.count]
            b.frame = plates[i].union(CGRect(x: p.x - 22, y: p.y - 22, width: 44, height: 44))
            b.contentVerticalAlignment = up ? .top : .bottom
            b.contentHorizontalAlignment = .center
            let second = hereNow ? "Here, day \(game.day - game.day0)" : (been ? (i == reach ? "Tap to return" : "Tap to visit") : (pick ? (shut ? "Tap to unlock" : "Tap to ride on") : (shut ? "Tap to unlock" : pl.land)))
            let ps = NSMutableParagraphStyle()
            ps.alignment = .center
            let at = NSMutableAttributedString(string: nice(pl.name), attributes: [.font: rye(14), .foregroundColor: hereNow ? rust : ink, .paragraphStyle: ps])
            at.append(NSAttributedString(string: "\n" + second, attributes: [.font: UIFont(name: "Georgia-Italic", size: 10.5) ?? serif(10.5, bold: false), .foregroundColor: ink.withAlphaComponent(0.85), .paragraphStyle: ps]))
            b.setAttributedTitle(at, for: .normal)
            b.titleLabel?.numberOfLines = 2
            b.titleLabel?.textAlignment = .center
            b.titleLabel?.layer.shadowColor = paper.cgColor
            b.titleLabel?.layer.shadowOffset = .zero; b.titleLabel?.layer.shadowRadius = 2; b.titleLabel?.layer.shadowOpacity = 1
            b.isUserInteractionEnabled = pick || been || shut
            b.tag = i
            if pick {
                let plate = UIView(frame: plates[i])
                plate.backgroundColor = gold; plate.layer.cornerRadius = 8; plate.layer.borderWidth = 2; plate.layer.borderColor = ink.cgColor
                plate.isUserInteractionEnabled = false
                mapBox.addSubview(plate)
                b.titleLabel?.layer.shadowOpacity = 0
            }
            b.accessibilityIdentifier = key
            b.addTarget(self, action: #selector(pickPlace(_:)), for: .touchUpInside)
            mapBox.addSubview(b)
        }
        if !choose {
            let back = UIButton(type: .system)
            style(back, "Back", primary: true)
            back.frame = CGRect(x: bw / 2 - 80, y: bh - 50, width: 160, height: 40)
            back.addTarget(self, action: #selector(closeMap), for: .touchUpInside)
            mapBox.addSubview(back)
        } else {
            // not ready to go: step back down and keep building here
            let stay = UIButton(type: .system)
            style(stay, "Stay in " + nice(game.townName), primary: false)
            stay.titleLabel?.font = rye(15); stay.titleLabel?.adjustsFontSizeToFitWidth = true
            stay.frame = CGRect(x: bw / 2 - 110, y: bh - 50, width: 220, height: 40)
            stay.addTarget(self, action: #selector(stayHere), for: .touchUpInside)
            mapBox.addSubview(stay)
        }
    }

    @objc private func nextBeat() { if !game.cut.isEmpty && cutT > 0.9 { game.cut.removeFirst(); sound.click() } }
    @objc private func openMap() { showMap(choose: false) }
    @objc private func closeMap() { mapBox.isHidden = true }
    @objc private func stayHere() {
        mapBox.isHidden = true; mapChoose = false; payKey = nil
        game.payLater()
        last = 0
    }
    @objc private func pickPlace(_ b: UIButton) {
        let i = b.tag
        if i == game.town { return }
        if i <= game.front {
            // a town already reached: ride back to it, as it was left
            mapBox.isHidden = true; mapChoose = false; payKey = nil
            if userPaused { closeMenu() }
            game.visit(i)
            last = 0
            return
        }
        // the first town is free; the rest of the line is asked for here, at the map, from any locked town
        if !game.unlocked {
            payKey = (mapChoose && game.town == game.front && i == game.town + 1) ? b.accessibilityIdentifier : nil
            showPay(); return
        }
        guard mapChoose, game.town == game.front, i == game.town + 1, let key = b.accessibilityIdentifier else { return }
        mapBox.isHidden = true
        mapChoose = false
        game.arrive(key)
        last = 0
    }

    @objc private func toggleSound() {
        sound.muted = !sound.muted
        UserDefaults.standard.set(sound.muted, forKey: "dustfall3.muted")
        soundBtn.setTitle(sound.muted ? "Sound: off" : "Sound: on", for: .normal)
    }

    @objc private func rideAgain() {
        overBox.isHidden = true
        UserDefaults.standard.removeObject(forKey: saveKey)
        game.reset()
        refreshTitle()
    }

    @objc private func restart() {
        closeMenu()
        UserDefaults.standard.removeObject(forKey: saveKey)
        game.reset()
        refreshTitle()
    }

    @objc private func tick(_ l: CADisplayLink) {
        let now = l.timestamp
        let raw = film != nil ? 1.0 / 30 : (last == 0 ? 1.0 / 60 : now - last)      // filmed scenes step evenly, however slowly they are drawn
        last = now
        if paused { return }
        if let f = film {
            // the scene's own hands on the controls
            filmT += min(0.05, max(0, raw))
            switch f {
            case "town", "street": tStick = 0.55
            case "dusk": tStick = filmT < 3 ? 0.4 : 0
            case "raid": tStick = 0; tFire = filmT > 5.2
            default: break
            }
        }
        game.input.stick = tStick
        game.input.toss = tToss || tossLatch
        game.input.fire = tFire || fireLatch
        tossLatch = false; fireLatch = false
        game.holdHint = logoOn || nameDue
        if !userPaused { game.update(min(0.05, max(0, raw))) }
        // the name over the first morning stands through the end of the opening, then burns off as the day starts
        let st = game.state
        if st == .intro && !wasIntro { burnLogo.retitle("Dustfall III", "Day 1"); burnLogo.reset(); cardSeen = false; logoOn = false; nameDue = false; nameSeen = game.nameSeq }
        // stepping off in a new town: its name stands over the street, then burns away
        if game.nameSeq != nameSeen { nameSeen = game.nameSeq; nameDue = true }
        if nameDue && st == .play && game.cut.isEmpty && game.fade < 0.5 && !logoOn && !userPaused {
            nameDue = false
            burnLogo.retitle(nice(game.townName), "Day \(game.day)")
            burnLogo.reset(); logoOn = true; burnLogo.ignite(after: 1.4)
        }
        if game.payAsk && game.cut.isEmpty && !payOpen { showPay() }
        // the last scene and the thanks are done: back to the title, the finished game kept on disk
        if game.toTitle && game.cut.isEmpty && game.seen.contains("st_end") {
            game.toTitle = false
            saveGame()
            game.state = .title
            refreshTitle()
        }
        if st == .intro && game.introCard { cardSeen = true }
        if wasIntro && st == .play { logoOn = true; burnLogo.ignite(after: cardSeen ? 0.25 : 1.1) }
        wasIntro = st == .intro
        if logoOn {
            if st != .play { logoOn = false; burnLogo.reset() }
            else if !userPaused && game.cut.isEmpty && !burnLogo.step(min(0.05, max(0, raw))) { logoOn = false; burnLogo.reset() }
        }
        if game.choosing && mapBox.isHidden && game.cut.isEmpty && !payOpen { showMap(choose: true) }
        if game.over && overBox.isHidden {
            UserDefaults.standard.removeObject(forKey: saveKey)
            overText.text = "They caught you without a coin to your name. You lasted \(game.day) \(game.day > 1 ? "days" : "day")."
            overBox.isHidden = false
            clearTouches()
        }
        if let bt = game.cut.first {
            let key = bt.head + bt.cap
            if key != cutShown {
                cutShown = key
                cutT = 0
                cutIdx += 1
                sound.whoosh(); sound.sting()
                cutN = max(cutN, game.cut.count)
                let k = NSAttributedString(string: bt.head.uppercased(), attributes: [.font: rye(15), .foregroundColor: gold, .kern: 2.5])
                cutHead.attributedText = k
                cutTyped = -1
                clearTouches()
            }
            cutT += min(0.05, max(0, raw))
            // the line is set down a letter at a time, without the words shifting as it goes
            let capNS = bt.cap as NSString
            let typed = min(capNS.length, Int(cutT * 44))
            if typed != cutTyped {
                cutTyped = typed
                let m = NSMutableAttributedString(string: bt.cap, attributes: [.font: serif(20, bold: false), .foregroundColor: cream])
                if typed < capNS.length { m.addAttribute(.foregroundColor, value: UIColor.clear, range: NSRange(location: typed, length: capNS.length - typed)) }
                cutCap.attributedText = m
                cutCap.textAlignment = .center
            }
            let i = cutN - game.cut.count + 1
            cutTap.text = (cutN > 1 ? "\(i) of \(cutN)  \u{00B7}  " : "") + (game.cut.count > 1 ? "Tap to go on \u{25B8}" : "Tap to ride on \u{25B8}")
            cutTap.alpha = cutT > 0.9 ? 1 : 0
            if let img = renderer?.art(bt, cutT) { cutArt.image = UIImage(cgImage: img) }
            // it drifts slowly inward, and each new picture comes up out of the dark
            let z = CGFloat(1 + 0.05 * min(cutT, 9) / 9)
            cutArt.transform = CGAffineTransform(scaleX: z, y: z)
            let fa = CGFloat(min(1, cutT / 0.4))
            cutHead.alpha = fa; cutCap.alpha = fa
            // each picture opens differently, as in the web game: an iris, a wipe, blinds
            let cb = cutClip.bounds
            let u = CGFloat(min(1, cutT / 0.55)), e = u * u * (3 - 2 * u)
            let path = UIBezierPath()
            switch cutIdx % 3 {
            case 1:
                let rad = e * (cb.width * cb.width + cb.height * cb.height).squareRoot() * 0.56
                path.append(UIBezierPath(ovalIn: CGRect(x: cb.midX - rad, y: cb.midY - rad, width: rad * 2, height: rad * 2)))
            case 2:
                path.append(UIBezierPath(rect: CGRect(x: 0, y: 0, width: cb.width * e, height: cb.height)))
            default:
                let n = 9
                let bh2 = cb.height / CGFloat(n)
                for i in 0..<n { path.append(UIBezierPath(rect: CGRect(x: 0, y: CGFloat(i) * bh2, width: cb.width, height: bh2 * e + 0.5))) }
            }
            CATransaction.begin(); CATransaction.setDisableActions(true)
            cutMask.frame = cb
            cutVig.frame = cb
            cutMask.path = path.cgPath
            CATransaction.commit()
            cutBox.isHidden = false
        } else if !cutBox.isHidden { cutBox.isHidden = true; cutShown = ""; cutN = 0; last = 0 }
        guard let r = renderer, let cv = canvas else { return }
        r.draw()
        stage.layer.contents = cv.image()
        updateHUD()
        if let f = film { filmFrame(f) }
    }

    /// Store preview only: each frame of a self-playing scene is saved as a picture, then a marker when the scene is done.
    private func filmFrame(_ name: String) {
        if filmN > filmMax { return }
        guard let dir = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first?.appendingPathComponent("film") else { return }
        if filmN == 0 { try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true) }
        if filmN == 0 {
            // drawn this way, a round border comes out with flat sides: the rings are put on as circles instead
            for v in [stickRing, knob, fireBtn, coinBtn] as [UIView] {
                let w = v.layer.borderWidth
                if w <= 0 { continue }
                let ring = CAShapeLayer()
                ring.frame = v.bounds
                ring.path = UIBezierPath(ovalIn: v.bounds.insetBy(dx: w / 2, dy: w / 2)).cgPath
                ring.fillColor = nil; ring.strokeColor = v.layer.borderColor; ring.lineWidth = w
                v.layer.borderWidth = 0
                v.layer.addSublayer(ring)
            }
        }
        if filmN == filmMax {
            filmSound(to: dir.appendingPathComponent(name + ".wav"))
            try? Data("done".utf8).write(to: dir.appendingPathComponent(name + ".done"))
            filmN += 1
            return
        }
        let fm = UIGraphicsImageRendererFormat()
        fm.scale = 1920 / max(1, view.bounds.width); fm.opaque = true
        let img = UIGraphicsImageRenderer(size: view.bounds.size, format: fm).image { ctx in view.layer.render(in: ctx.cgContext) }
        if let d = img.jpegData(compressionQuality: 0.9) { try? d.write(to: dir.appendingPathComponent(String(format: "%@_%04d.jpg", name, filmN))) }
        // now and then a full-size still as well, the size the store wants
        if filmN % 15 == 0 && ["dusk", "raid", "train"].contains(name) {
            fm.scale = 3
            let big = UIGraphicsImageRenderer(size: view.bounds.size, format: fm).image { ctx in view.layer.render(in: ctx.cgContext) }
            if let d = big.jpegData(compressionQuality: 0.92) { try? d.write(to: dir.appendingPathComponent(String(format: "still-%@-%04d.jpg", name, filmN))) }
        }
        for v in sound.take(1470) { filmSnd.append(Int16(max(-1, min(1, v)) * 32000)) }
        filmN += 1
    }

    /// The filmed scene's sound as a plain WAV: one channel, 16 bits, 44,100 a second.
    private func filmSound(to url: URL) {
        var d = Data()
        func put32(_ v: Int) { withUnsafeBytes(of: UInt32(v).littleEndian) { d.append(contentsOf: $0) } }
        func put16(_ v: Int) { withUnsafeBytes(of: UInt16(v).littleEndian) { d.append(contentsOf: $0) } }
        let bytes = filmSnd.count * 2
        d.append(contentsOf: Array("RIFF".utf8)); put32(36 + bytes)
        d.append(contentsOf: Array("WAVEfmt ".utf8)); put32(16); put16(1); put16(1); put32(44100); put32(88200); put16(2); put16(16)
        d.append(contentsOf: Array("data".utf8)); put32(bytes)
        filmSnd.withUnsafeBytes { d.append(contentsOf: $0) }
        try? d.write(to: url)
    }

    private func set(_ l: UILabel, _ text: String) {
        if l.text != text { l.text = text }
    }

    private func updateHUD() {
        let playing = game.state == .play && game.gallery == nil
        titleBox.isHidden = game.state != .title
        if game.state == .title, let face = titleLayers.last {
            // lightning lights the name, as on the web title
            let fl = Float(min(1, max(0, game.bolt / 0.35)))
            face.layer.shadowColor = UIColor(red: 0.75, green: 0.82, blue: 1, alpha: 1).cgColor
            face.layer.shadowOffset = .zero
            face.layer.shadowRadius = 16
            face.layer.shadowOpacity = fl
        }
        let intro = game.state == .intro
        introTop.isHidden = !intro; introBot.isHidden = !intro; introSkip.isHidden = !intro
        introCap.isHidden = !intro || game.introCap.isEmpty
        if intro && introCap.text != game.introCap && !game.introCap.isEmpty {
            introCap.text = game.introCap
            introCap.alpha = 0
            UIView.animate(withDuration: 0.6) { self.introCap.alpha = 1 }
        }
        let showCard = (intro && game.introCard) || logoOn
        if introCard.isHidden == showCard {
            introCard.isHidden = !showCard
            if !introCard.isHidden { introCard.alpha = 0; UIView.animate(withDuration: 0.5) { self.introCard.alpha = 1 } }
        }
        for v in [purse, folkLabel, ammoLabel, ammoView, dayLabel, menuBtn, stickRing, knob, fireBtn, coinBtn] as [UIView] { v.isHidden = !playing }
        fireBtn.alpha = tFire ? 1 : 0.8
        coinBtn.alpha = tToss ? 1 : 0.8
        if !playing { hint.isHidden = true; info.isHidden = true; adviceLabel.isHidden = true; return }
        set(purse, "\u{25CF} \(game.coins)" + (game.bank > 0 ? " +\(game.bank)" : ""))
        set(folkLabel, "Folk \(game.folk.count)")
        let rk = game.reloadT > 0 ? 1 - game.reloadT / max(0.1, game.reloadMax) : -1
        if ammoView.ammo != game.ammo || abs(ammoView.reload - rk) > 0.01 { ammoView.ammo = game.ammo; ammoView.reload = rk; ammoView.setNeedsDisplay() }
        let tm = game.dark() > 0.5 ? "night" : (game.t > 0.6 ? "dusk" : "")
        let wn = game.cloudI() > 0.2 || game.wx == 1 || (game.wx == 2) ? game.wxName() : ""
        set(dayLabel, wn.isEmpty ? "Day \(game.day)" + (tm.isEmpty ? "" : ", " + tm) : "Day \(game.day), \(wn.lowercased())")
        hint.isHidden = game.hintT <= 0 || userPaused || logoOn
        // the morning's takings: a card that fills in row by row, then goes
        if game.dawnSeq != dawnSeen { dawnSeen = game.dawnSeq; showDawn() }
        if !dawnCard.isHidden {
            dawnCard.frame.origin.y = hint.isHidden ? dayLabel.frame.maxY + 8 : hint.frame.maxY + 6
            if CACurrentMediaTime() > dawnHideAt || userPaused || !game.cut.isEmpty {
                dawnHideAt = .greatestFiniteMagnitude
                UIView.animate(withDuration: 0.5, animations: { self.dawnCard.alpha = 0 }, completion: { _ in self.dawnCard.isHidden = true })
            }
        }
        // the next thing worth doing, shown small under the purse whenever no message is up
        let adv = hint.isHidden && !userPaused && !logoOn ? game.advice() : ""
        adviceLabel.isHidden = adv.isEmpty
        if !adv.isEmpty && adviceLabel.text != adv {
            adviceLabel.text = adv
            let aw = min(view.bounds.width * 0.6, adviceLabel.sizeThatFits(CGSize(width: 600, height: 24)).width + 4)
            adviceLabel.frame = CGRect(x: purse.frame.minX, y: purse.frame.maxY + 6, width: aw, height: 22)
        }
        if game.hintT > 0 && hint.text != game.hintText {
            // the box grows to fit what it has to say
            hint.text = game.hintText
            let w = hint.frame.width
            let h = min(view.bounds.height * 0.5, max(34, hint.sizeThatFits(CGSize(width: w - 16, height: 400)).height + 12))
            hintH = h
            hint.frame = CGRect(x: hint.frame.minX, y: hint.frame.minY, width: w, height: h)
        }
        info.isHidden = game.info.isEmpty || userPaused
        if !game.info.isEmpty { set(info, game.info) }
        if plainInfo && info.backgroundColor != .clear {
            // the other way to show it: dark lettering straight on the ground, no plate behind
            info.backgroundColor = .clear; info.layer.borderWidth = 0; info.textColor = UIColor(red: 0.1, green: 0.06, blue: 0.04, alpha: 1)
        }
        if cleanShots { hint.isHidden = true; adviceLabel.isHidden = true; info.isHidden = true }
    }

    // ---------- touch: the left of the screen is the stick; the coin and gun buttons repeat for as long as they are held
    private func moveStick(_ p: CGPoint) {
        let dx = max(-44, min(44, p.x - stickCenter.x))
        tStick = abs(dx) < 8 ? 0 : Double(dx / 44)
        knob.center = CGPoint(x: stickCenter.x + dx, y: stickCenter.y)
    }

    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        if game.gallery != nil && !userPaused {
            // at the shooting gallery a tap is a shot, where you touched
            for t in touches {
                let p = t.location(in: view)
                game.galleryShot(Double(p.x / view.bounds.width) * game.W, Double(p.y / view.bounds.height) * game.H)
            }
            return
        }
        if game.state == .intro { if game.introT > 0.8 { game.endIntro(); last = 0 }; return }
        if game.state != .play || userPaused { return }
        for t in touches {
            let p = t.location(in: view)
            if p.x < view.bounds.width * 0.4 {
                if stickTouch == nil { stickTouch = t; moveStick(p) }
                continue
            }
            let df = hypot(p.x - fireCenter.x, p.y - fireCenter.y), dc = hypot(p.x - coinCenter.x, p.y - coinCenter.y)
            if df < 56 && df <= dc {
                if fireTouch == nil { fireTouch = t; tFire = true; fireLatch = true }
            } else if dc < 54 {
                if tossTouch == nil { tossTouch = t; tToss = true; tossLatch = true }
            }
        }
    }
    override func touchesMoved(_ touches: Set<UITouch>, with event: UIEvent?) {
        for t in touches where t === stickTouch { moveStick(t.location(in: view)) }
    }
    private func lift(_ touches: Set<UITouch>) {
        for t in touches {
            if t === stickTouch { stickTouch = nil; tStick = 0; knob.center = stickCenter }
            if t === tossTouch { tossTouch = nil; tToss = false }
            if t === fireTouch { fireTouch = nil; tFire = false }
        }
    }
    override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) { lift(touches) }
    override func touchesCancelled(_ touches: Set<UITouch>, with event: UIEvent?) { lift(touches) }
}


/// Six rounds in the cylinder: brass when loaded, dark when spent, and filling one by one while he reloads.
final class AmmoView: UIView {
    var ammo = 6
    var reload = -1.0        // 0 to 1 while reloading, under 0 otherwise

    override func draw(_ rect: CGRect) {
        guard let c = UIGraphicsGetCurrentContext() else { return }
        let brass = UIColor(red: 0.95, green: 0.76, blue: 0.31, alpha: 1), tip = UIColor(red: 0.78, green: 0.5, blue: 0.3, alpha: 1)
        let spent = UIColor(white: 1, alpha: 0.2)
        let n = reload >= 0 ? Int(reload * 6) : ammo
        let bw: CGFloat = 8, gap: CGFloat = 5, total = 6 * bw + 5 * gap
        let x0 = (bounds.width - total) / 2, y0 = (bounds.height - 20) / 2
        for i in 0..<6 {
            let x = x0 + CGFloat(i) * (bw + gap)
            let on = i < n
            let body = UIBezierPath(roundedRect: CGRect(x: x, y: y0 + 7, width: bw, height: 13), cornerRadius: 1.5)
            (on ? brass : spent).setFill(); body.fill()
            let nose = UIBezierPath()
            nose.move(to: CGPoint(x: x + 0.8, y: y0 + 7)); nose.addQuadCurve(to: CGPoint(x: x + bw - 0.8, y: y0 + 7), controlPoint: CGPoint(x: x + bw / 2, y: y0 - 5)); nose.close()
            (on ? tip : spent).setFill(); nose.fill()
            if on { UIColor(white: 1, alpha: 0.45).setFill(); c.fill(CGRect(x: x + 1.5, y: y0 + 8, width: 1.6, height: 11)) }
            UIColor(red: 0.16, green: 0.1, blue: 0.06, alpha: on ? 0.55 : 0.3).setFill(); c.fill(CGRect(x: x, y: y0 + 17.5, width: bw, height: 1.2))
        }
        if reload >= 0 {
            // the bar under them runs as he loads
            UIColor(white: 0, alpha: 0.5).setFill(); c.fill(CGRect(x: x0, y: bounds.height - 4, width: total, height: 2.5))
            brass.setFill(); c.fill(CGRect(x: x0, y: bounds.height - 4, width: total * CGFloat(reload), height: 2.5))
        }
    }
}

/// A label that keeps its words off its own edges.
final class PadLabel: UILabel {
    var pad = UIEdgeInsets(top: 5, left: 14, bottom: 5, right: 14)
    override func drawText(in rect: CGRect) { super.drawText(in: rect.inset(by: pad)) }
    override func textRect(forBounds bounds: CGRect, limitedToNumberOfLines n: Int) -> CGRect {
        let r = super.textRect(forBounds: bounds.inset(by: pad), limitedToNumberOfLines: n)
        return CGRect(x: r.minX - pad.left, y: r.minY - pad.top, width: r.width + pad.left + pad.right, height: r.height + pad.top + pad.bottom)
    }
}
