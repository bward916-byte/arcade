import SpriteKit

// Room objects added after the web game's set, painted by tools/more1.py and more2.py (Art/dress_<name>@3x.png). Same fields as PROPS.
// The second group are things to search, each with a second picture on the same canvas: <name>_open, standing open and bare.
let MORE_PROPS: [String: PropInfo] = [
  "dress_produce": PropInfo(w: 76, h: 58, ax: 38, ay: 54, kind: 0),
  "dress_dispensary": PropInfo(w: 84, h: 104, ax: 42, ay: 100, kind: 1),
  "dress_scales": PropInfo(w: 28, h: 96, ax: 14, ay: 92, kind: 0),
  "dress_woodstove": PropInfo(w: 62, h: 88, ax: 31, ay: 84, kind: 1),
  "dress_dresser": PropInfo(w: 72, h: 114, ax: 36, ay: 110, kind: 1),
  "dress_radioset": PropInfo(w: 66, h: 66, ax: 33, ay: 62, kind: 0),
  "dress_maptable": PropInfo(w: 88, h: 60, ax: 44, ay: 56, kind: 0),
  "dress_blackboard": PropInfo(w: 66, h: 96, ax: 33, ay: 92, kind: 0),
  "dress_skeleton": PropInfo(w: 32, h: 102, ax: 16, ay: 98, kind: 0),
  "dress_crashcart": PropInfo(w: 46, h: 74, ax: 23, ay: 70, kind: 0),
  "dress_font": PropInfo(w: 42, h: 70, ax: 21, ay: 66, kind: 0),
  "dress_medcab": PropInfo(w: 54, h: 100, ax: 27, ay: 96, kind: 1), "dress_medcab_open": PropInfo(w: 54, h: 100, ax: 27, ay: 96, kind: 1),
  "dress_toolchest": PropInfo(w: 60, h: 84, ax: 30, ay: 80, kind: 0), "dress_toolchest_open": PropInfo(w: 60, h: 84, ax: 30, ay: 80, kind: 0),
  "dress_footlocker": PropInfo(w: 64, h: 54, ax: 32, ay: 50, kind: 0), "dress_footlocker_open": PropInfo(w: 64, h: 54, ax: 32, ay: 50, kind: 0),
  "dress_freezer": PropInfo(w: 80, h: 66, ax: 40, ay: 62, kind: 0), "dress_freezer_open": PropInfo(w: 80, h: 66, ax: 40, ay: 62, kind: 0),
  "dress_wardrobe": PropInfo(w: 90, h: 116, ax: 45, ay: 112, kind: 1), "dress_wardrobe_open": PropInfo(w: 90, h: 116, ax: 45, ay: 112, kind: 1),
  "dress_strongbox": PropInfo(w: 64, h: 74, ax: 32, ay: 70, kind: 0), "dress_strongbox_open": PropInfo(w: 64, h: 74, ax: 32, ay: 70, kind: 0),
  "dress_suitcase": PropInfo(w: 62, h: 60, ax: 31, ay: 56, kind: 0), "dress_suitcase_open": PropInfo(w: 62, h: 60, ax: 31, ay: 56, kind: 0),
  "dress_cashtill": PropInfo(w: 58, h: 74, ax: 29, ay: 70, kind: 0), "dress_cashtill_open": PropInfo(w: 58, h: 74, ax: 29, ay: 70, kind: 0),
  "dress_bureau": PropInfo(w: 72, h: 96, ax: 36, ay: 92, kind: 1), "dress_bureau_open": PropInfo(w: 72, h: 96, ax: 36, ay: 92, kind: 1),
  "dress_gunlocker": PropInfo(w: 62, h: 112, ax: 24, ay: 108, kind: 1), "dress_gunlocker_open": PropInfo(w: 62, h: 112, ax: 24, ay: 108, kind: 1),
  "dress_larder": PropInfo(w: 88, h: 110, ax: 44, ay: 106, kind: 1), "dress_larder_open": PropInfo(w: 88, h: 110, ax: 44, ay: 106, kind: 1),
  "dress_carboot": PropInfo(w: 100, h: 66, ax: 50, ay: 62, kind: 0), "dress_carboot_open": PropInfo(w: 100, h: 66, ax: 50, ay: 62, kind: 0)
]

// Which places the new dressing stands in, on top of DRESS_SETS
let MORE_DRESS: [String: [String]] = [
  "market": ["produce"], "greenhouse": ["produce"], "pharmacy": ["dispensary", "scales"], "funfair": ["scales"],
  "farm": ["woodstove", "dresser"], "lighthouse": ["woodstove"], "pawn": ["dresser"],
  "military": ["radioset", "maptable"], "bunker": ["radioset"], "radiostation": ["radioset"], "police": ["maptable"],
  "school": ["blackboard", "skeleton"], "general": ["skeleton", "crashcart"], "hospital": ["crashcart"], "vet": ["crashcart"],
  "church": ["font"]
]

// For the things with an open picture: where what is in them lies when they are open, in the picture (x from the left, y from the top, 0 to 1; the last y is what they rest on)
let STATE_OPEN: [String: (CGFloat, CGFloat, CGFloat, CGFloat)] = [
  "dress_medcab": (0.2, 0.1, 0.8, 0.62), "dress_toolchest": (0.18, 0.18, 0.82, 0.25), "dress_footlocker": (0.1, 0.47, 0.9, 0.56),
  "dress_freezer": (0.08, 0.38, 0.92, 0.47), "dress_wardrobe": (0.45, 0.2, 0.78, 0.71), "dress_strongbox": (0.2, 0.42, 0.64, 0.66),
  "dress_suitcase": (0.14, 0.42, 0.86, 0.5), "dress_cashtill": (0.2, 0.36, 0.8, 0.45), "dress_bureau": (0.14, 0.3, 0.86, 0.46),
  "dress_gunlocker": (0.15, 0.25, 0.63, 0.73), "dress_larder": (0.22, 0.1, 0.78, 0.54), "dress_carboot": (0.6, 0.4, 0.9, 0.5)
]

var SHOT_PICS: [String]? = nil   // test pictures only: search spots take their pictures from this list

// Things to search that belong to particular places, on top of what searchPics gives that kind of place
let MORE_SEARCH: [String: [String]] = {
  var m: [String: [String]] = [:]
  let put: [(String, [String])] = [
    ("dress_suitcase", ["motel", "depot", "flats", "tower", "farm"]),
    ("dress_cashtill", ["market", "bakery", "diner", "tavern", "toyshop", "pawn", "pharmacy", "barber", "arcade", "hardware", "station", "gunshop"]),
    ("dress_bureau", ["bank", "postoffice", "library", "museum", "exchange", "lighthouse", "observatory", "radiostation", "printworks", "police"]),
    ("dress_gunlocker", ["police", "military", "bunker", "gunshop", "jail"]),
    ("dress_larder", ["farm", "flats", "tower", "bakery", "diner", "motel"]),
    ("dress_carboot", ["garage", "scrapyard", "station"])]
  for (pic, places) in put { for p in places { m[p, default: []].append(pic) } }
  return m }()

extension GameScene {
  // Searching one of these: its open picture comes up over the shut one, and what is in it is laid where it would lie. true if this thing has an open picture.
  func stateOpenMake(_ n: SKNode, _ nm: String, _ items: [String]) -> Bool {
    guard let r = STATE_OPEN[nm], let info = MORE_PROPS[nm], let tex = propTex(nm + "_open") else { return false }
    let ks = roomK(nm), L = -info.ax * ks, T = info.ay * ks, W = info.w * ks, H = info.h * ks
    let o = SKNode(); o.name = "opn"; o.zPosition = 0.6; n.addChild(o)
    let s = SKSpriteNode(texture: tex); s.name = "state"; s.size = CGSize(width: W, height: H); s.anchorPoint = CGPoint(x: info.ax / info.w, y: 1 - info.ay / info.h); s.alpha = 0; if extraOn("propLight") { s.shader = PROP_SHADE }; o.addChild(s)   // lit by the room the same way the shut picture is
    s.run(.fadeIn(withDuration: 0.28))
    openItems(items, L + (r.0 + r.2) / 2 * W, T - r.3 * H + 1, (r.2 - r.0) * W * 0.8, to: o)
    if let it = o.childNode(withName: "items") { it.alpha = 0; it.run(.sequence([.wait(forDuration: 0.25), .fadeIn(withDuration: 0.3)])) }
    return true }
}
