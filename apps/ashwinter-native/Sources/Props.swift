import SpriteKit
import UIKit

// Furniture painted by the web game itself (props.js draws each with the web game's own code and saves it to Art/ at 3x).
// w, h: its size in web units; ax, ay: where the floor under its middle is, from the top-left. The house is drawn at fh / 150 of web size.
struct PropInfo { let w: CGFloat; let h: CGFloat; let ax: CGFloat; let ay: CGFloat }
let PROPS: [String: PropInfo] = [
  "hide_closet": PropInfo(w: 49.33, h: 97, ax: 24.67, ay: 94.33),
  "hide_crate": PropInfo(w: 71.33, h: 69, ax: 35.67, ay: 66.33),
  "hide_under": PropInfo(w: 83.33, h: 52.33, ax: 41.67, ay: 49.67),
  "prop_bedframe": PropInfo(w: 111.33, h: 51.33, ax: 55.67, ay: 49),
  "prop_bench": PropInfo(w: 120, h: 122, ax: 62.33, ay: 119),
  "prop_boiler": PropInfo(w: 74, h: 155.33, ax: 44, ay: 152),
  "prop_bookcase": PropInfo(w: 59.33, h: 100.33, ax: 29.67, ay: 97.67),
  "prop_cabinet": PropInfo(w: 76.67, h: 108.33, ax: 39.33, ay: 105.67),
  "prop_counter": PropInfo(w: 99.33, h: 69, ax: 49.67, ay: 66.33),
  "prop_crates": PropInfo(w: 78, h: 71.33, ax: 39, ay: 68.67),
  "prop_desk": PropInfo(w: 81.33, h: 63.33, ax: 40.67, ay: 61),
  "prop_dresser": PropInfo(w: 60, h: 90, ax: 30, ay: 87.67),
  "prop_fridge": PropInfo(w: 44.67, h: 87, ax: 22.33, ay: 84.67),
  "prop_garshelf": PropInfo(w: 73, h: 103, ax: 36, ay: 100.33),
  "prop_medcab": PropInfo(w: 48.33, h: 37.67, ax: 26.67, ay: 74.67),
  "prop_shelf": PropInfo(w: 59.33, h: 100.33, ax: 29.67, ay: 97.67),
  "prop_sink": PropInfo(w: 32.67, h: 51.33, ax: 16.33, ay: 49.33),
  "prop_sofa": PropInfo(w: 107.33, h: 46, ax: 53.67, ay: 43.33),
  "prop_storeshelf": PropInfo(w: 73, h: 103, ax: 36, ay: 100.33),
  "prop_table": PropInfo(w: 71.33, h: 54.33, ax: 35.67, ay: 51.67),
  "prop_tub": PropInfo(w: 83.33, h: 51.33, ax: 41.67, ay: 49.33),
  "st_bed": PropInfo(w: 102.67, h: 27.67, ax: 51.33, ay: 25),
  "st_collector": PropInfo(w: 72.67, h: 106, ax: 36.33, ay: 103.33),
  "st_radio": PropInfo(w: 63.33, h: 82.33, ax: 33, ay: 79.67),
  "st_stove_cold": PropInfo(w: 64.67, h: 85.33, ax: 23.33, ay: 83),
  "st_stove_lit": PropInfo(w: 68.67, h: 87.33, ax: 27.33, ay: 83)
]
var PROPTEX: [String: SKTexture] = [:]
func propTex(_ n: String) -> SKTexture? { if let t = PROPTEX[n] { return t }; guard let img = UIImage(named: n) else { return nil }; let t = SKTexture(image: img); PROPTEX[n] = t; return t }

extension GameScene {
  // One piece of furniture standing on the floor at (x, y), k times web size. Returns nil if the picture is missing, so the old drawing can stand in.
  @discardableResult func prop(_ name: String, _ x: CGFloat, _ y: CGFloat, _ k: CGFloat, flip: Bool = false, dim: CGFloat = 0, to parent: SKNode? = nil) -> SKSpriteNode? {
    guard let info = PROPS[name], let t = propTex(name) else { return nil }
    let s = SKSpriteNode(texture: t); s.size = CGSize(width: info.w * k, height: info.h * k); s.anchorPoint = CGPoint(x: info.ax / info.w, y: 1 - info.ay / info.h)
    s.position = CGPoint(x: x, y: y); if flip { s.xScale = -1 }; if dim > 0 { s.color = .black; s.colorBlendFactor = dim }; (parent ?? pen).addChild(s); return s }
  func propTop(_ name: String, _ k: CGFloat) -> CGFloat { return (PROPS[name]?.ay ?? 0) * k }
  func propW(_ name: String, _ k: CGFloat) -> CGFloat { return (PROPS[name]?.w ?? 0) * k }
}
