import SpriteKit

// One scale for everything that stands beside a person. People are drawn at HERO_K of the web game's size (1.75 m is 66 points),
// so the pictures taken from it are right at the same HERO_K. Rooms were first laid out smaller than that; a piece is now drawn
// at the people's scale, or as near to it as its storey allows when it is too tall for the ceiling. Things hung from the
// ceiling keep the scale their fixing height was worked out for.
let PT_PER_M: CGFloat = 80 * HERO_K / 1.75
func sizeInfo(_ name: String) -> PropInfo? { let base = name.hasSuffix("_open") ? String(name.dropLast(5)) : name; return PROPS[name] ?? LIBPROPS[name] ?? MORE_PROPS[name] ?? MORE_PROPS[base] ?? PROPS[base] }
func fitK(_ name: String, storey: CGFloat, want: CGFloat = HERO_K) -> CGFloat { let old = storey / 150; guard let i = sizeInfo(name) else { return old }
  if i.kind == 2 { return old }
  return min(want * (LONGER[name] ?? 1), max(old, (storey - 8) / max(1, i.ay))) }
// The house is a little tighter than the places searched (its rooms were set out by hand), so its pieces stop a little short of full size.
let HOME_K: CGFloat = 0.75
func roomK(_ name: String) -> CGFloat { return fitK(name, storey: FH) }
// A vehicle by its real height: the pictures of them were all drawn to much the same size, whatever they are.
let VEHICLE_M: [String: CGFloat] = ["lib_minivan": 1.75, "lib_van": 2.0, "lib_oldcar": 1.45, "lib_pickup": 1.8, "lib_camper": 2.6, "lib_bus": 3.0]
func vehicleK(_ name: String, _ fallback: CGFloat) -> CGFloat { guard let m = VEHICLE_M[name], let i = LIBPROPS[name] else { return fallback }; return max(fallback, m * PT_PER_M / i.ay) }

  // Beds drawn in code were the shortest of all: a bed is two metres, so the places with one are grown until theirs is.
let BED_PLACES: [String: CGFloat] = ["hospital": 1.35, "general": 1.35, "vet": 1.35, "dentist": 1.35, "motel": 1.45]
// Painted beds that came out short at the people's scale, grown to a bed's length.
let LONGER: [String: CGFloat] = ["dress_cot": 1.3, "dress_bunk": 1.15, "prop_bedframe": 1.15, "dress_stretcher": 1.15, "dress_gurney": 1.15]

extension GameScene {
  // A holder that draws what is put in it 15% bigger about the point (x, b) on the floor, for room pieces drawn in code at the old room scale.
  func drawnBigger(_ x: CGFloat, _ b: CGFloat, in parent: SKNode, by s: CGFloat = 1.15) -> SKNode { let n = SKNode(); n.setScale(s); n.position = CGPoint(x: x * (1 - s), y: b * (1 - s)); parent.addChild(n); return n }
}
