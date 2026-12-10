import UIKit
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
  func application(_ application: UIApplication, supportedInterfaceOrientationsFor window: UIWindow?) -> UIInterfaceOrientationMask { return .landscape }
  func applicationWillResignActive(_ application: UIApplication) { (((window?.rootViewController as? GameViewController)?.skv.scene) as? GameScene)?.game?.save() }
}

final class GameViewController: UIViewController {
  let skv = SKView()
  override func loadView() { let root = UIView(frame: UIScreen.main.bounds); root.backgroundColor = .black; root.addSubview(skv); view = root }
  override func viewDidLayoutSubviews() {
    super.viewDidLayoutSubviews()
    let ins = view.safeAreaInsets; let v = skv
    v.frame = CGRect(x: 0, y: 0, width: view.bounds.width, height: view.bounds.height - ins.bottom * 0.75)   // the game stops above the home bar, so nothing sits under it
    if let sc = v.scene as? GameScene { sc.safeL = ins.left; sc.safeR = ins.right; sc.safeB = 0; if sc.size != v.bounds.size { sc.size = v.bounds.size; sc.relayout() }; return }
    if v.bounds.width < v.bounds.height { return }   // wait until the screen has turned
    let sc = GameScene(size: v.bounds.size); sc.scaleMode = .resizeFill; sc.safeL = ins.left; sc.safeR = ins.right; sc.safeB = 0
    v.ignoresSiblingOrder = false; v.presentScene(sc)
  }
  override var prefersStatusBarHidden: Bool { return true }
  override var prefersHomeIndicatorAutoHidden: Bool { return true }
  override var supportedInterfaceOrientations: UIInterfaceOrientationMask { return .landscape }
}
