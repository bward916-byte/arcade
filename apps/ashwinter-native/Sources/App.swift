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
  func applicationWillResignActive(_ application: UIApplication) { ((window?.rootViewController?.view as? SKView)?.scene as? GameScene)?.game?.save() }
}

final class GameViewController: UIViewController {
  override func loadView() { view = SKView(frame: UIScreen.main.bounds) }
  override func viewDidLayoutSubviews() {
    super.viewDidLayoutSubviews()
    guard let v = view as? SKView else { return }
    let ins = v.safeAreaInsets
    if let sc = v.scene as? GameScene { sc.safeL = ins.left; sc.safeR = ins.right; sc.safeB = ins.bottom; if sc.size != v.bounds.size { sc.size = v.bounds.size; sc.relayout() }; return }
    if v.bounds.width < v.bounds.height { return }   // wait until the screen has turned
    let sc = GameScene(size: v.bounds.size); sc.scaleMode = .resizeFill; sc.safeL = ins.left; sc.safeR = ins.right; sc.safeB = ins.bottom
    v.ignoresSiblingOrder = false; v.presentScene(sc)
  }
  override var prefersStatusBarHidden: Bool { return true }
  override var prefersHomeIndicatorAutoHidden: Bool { return true }
  override var supportedInterfaceOrientations: UIInterfaceOrientationMask { return .landscape }
}
