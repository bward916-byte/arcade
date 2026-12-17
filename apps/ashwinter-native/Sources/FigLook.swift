import Foundation

// Who a live figure is: skin, hair, face, build, clothes. Named survivors have their own; everyone else is dealt a look from their
// name, the same way the web game deals it, so no two strangers are alike and the same stranger always looks the same.
struct FigLook {
  var female = false   // picks the made body's build
  var skin = "c98e63", hair = "short", hairColor = "2c1c12", beard = "none", eyeColor = "5a4632", lipColor = "9a5148", hat = "none", hatColor = "b0302c"
  var top = "2f6f9f", sleeves = "long", bottom = "2c3140", legs = "long", shoes = "3a2a20", glasses = ""
  var eyeSize: Float = 1, eyeSpacing: Float = 1, brow: Float = 1, browTilt: Float = 0, mouth: Float = 0.2, build: Float = 0.5, height: Float = 1, headSize: Float = 1.12
  var wear: Float = 0, age: Float = 0.35, grime: Float = 0, tired: Float = 0.3
  var jaw: Float = 0.5, chin: Float = 0.5, cheek: Float = 0.5, browRidge: Float = 0.4, noseSize: Float = 1, noseWidth: Float = 1, noseLength: Float = 1, noseBridge: Float = 0
  var earSize: Float = 1, lips: Float = 1, mouthWidth: Float = 1, eyeTilt: Float = 0, faceWidth: Float = 1, faceLength: Float = 1
  var freckles = false, glassesCracked = false, belt = true, wearSeed = 7, scar = 0, grubby = false
  var coat = "", vest = "", boots = "", head = "", mask = false, pack = false   // what is worn over it, by its name in the game
}
struct FigWho { var name = "", id = "", seed = "", coat = "", pants = "", skin = "", hair = "", hairStyle = ""; var beard = false, raider = false, drifter = false; var scale: Float = 1 }

// The web game's dice: the same numbers in the same order, so the same name deals the same face here as there.
final class FigDice { var s: UInt32
  init(_ s: UInt32) { self.s = s }
  func r() -> Double { s = s &* 1664525 &+ 1013904223; return Double(s) / 4294967296.0 }
  func f() -> Float { return Float(r()) }
  func pick(_ a: [String]) -> String { return a[min(a.count - 1, Int(r() * Double(a.count)))] } }

func figFace(_ L: inout FigLook, _ d: FigDice) {
  L.jaw = d.f(); L.chin = d.f(); L.cheek = d.f(); L.browRidge = 0.2 + d.f() * 0.8; L.noseSize = 0.85 + d.f() * 0.75; L.noseWidth = 0.8 + d.f() * 0.65; L.noseLength = 0.9 + d.f() * 0.26
  L.noseBridge = d.r() < 0.3 ? d.f() : 0; L.earSize = 0.85 + d.f() * 0.45; L.lips = 0.7 + d.f() * 0.7; L.mouthWidth = 0.9 + d.f() * 0.24; L.eyeTilt = (d.f() - 0.4) * 0.2
  L.faceWidth = 0.93 + d.f() * 0.14; L.faceLength = 0.95 + d.f() * 0.12; L.eyeSize = 0.88 + d.f() * 0.26; L.eyeSpacing = 0.93 + d.f() * 0.14 }

func figLook(_ a: FigWho) -> FigLook {
  let hash = a.name + a.id + a.seed; var s: UInt32 = 7, hs = 5
  for u in hash.unicodeScalars { s = s &* 31 &+ u.value; hs = (hs * 131 + Int(u.value)) % 9973 }; hs += 1
  let d = FigDice(s), named = ["Dale", "Noor", "Teo", "Ines", "Marcus"].contains(a.name); var L = FigLook()
  if a.raider { L.wear = a.drifter ? 0.8 : 1; L.wearSeed = hs; L.skin = ["b89a7e", "9a7a5e", "c9a88a", "7a5a40"][min(3, Int(d.r() * 4))]; L.hair = ["buzz", "short", "bald", "short"][min(3, Int(d.r() * 4))]; L.hairColor = "1c1612"
    L.beard = d.r() < 0.5 ? "stubble" : (d.r() < 0.5 ? "full" : "none"); L.hat = d.r() < 0.6 ? "beanie" : "none"; L.hatColor = "22201e"
    let drab = ["3d3a35", "2f3430", "3a2e2a", "33363c", "44403a"]; L.top = a.coat.isEmpty ? drab[min(4, Int(d.r() * 5))] : a.coat; L.bottom = "2d2a28"; L.shoes = "1c1a18"
    L.build = 0.45 + d.f() * 0.4; L.height = a.scale; L.browTilt = 0.9; L.mouth = -0.6; L.brow = 1.3; L.headSize = 1.04; L.age = 0.4 + d.f() * 0.5; L.grime = 0.9; L.tired = 0.8; figFace(&L, d) }
  else { let st = a.hairStyle
    L.wear = 0.45 + Float(hs % 7) * 0.05; L.wearSeed = hs; L.skin = a.skin.isEmpty ? "c9a07a" : a.skin
    L.hair = st == "bald" ? "bald" : (st == "long" || st == "wrap" ? "long" : (st == "curly" ? (a.name == "Teo" ? "short" : "afro") : (st == "tail" ? "ponytail" : "short")))
    L.hairColor = a.hair.isEmpty ? "2c1c12" : a.hair; L.beard = a.beard ? (a.name == "Dale" ? "stubble" : "full") : "none"
    L.hat = a.name == "Dale" ? "cap" : (a.name == "Teo" ? "beanie" : "none"); L.hatColor = a.name == "Teo" ? "8e2a22" : "2a2c30"; L.glasses = a.name == "Teo" ? "round" : ""
    L.top = a.coat.isEmpty ? "5b6a52" : a.coat; L.bottom = a.pants.isEmpty ? "3a3a40" : a.pants; L.shoes = "3a3029"
    L.build = a.name == "Marcus" ? 0.8 : (a.name == "Noor" || a.name == "Ines" ? 0.3 : 0.5); L.height = a.scale; L.mouth = -0.1; L.headSize = 1.04
    let ages: [String: Float] = ["Dale": 0.7, "Marcus": 0.6, "Ines": 0.4, "Noor": 0.35, "Teo": 0.3]; if let ag = ages[a.name] { L.age = ag } else { L.age = 0.3 + d.f() * 0.5 }
    L.grime = 0.5; L.tired = 0.55
    L.eyeColor = ["Dale": "5a6a72", "Noor": "3a2618", "Teo": "4a6a4a", "Ines": "5a7a96", "Marcus": "2e1e12"][a.name] ?? "4a3626"; L.lipColor = ["Noor": "8a4a44", "Ines": "b06a62", "Marcus": "5a3028"][a.name] ?? "96584e"
    L.brow = a.name == "Dale" || a.name == "Marcus" ? 1.35 : 1
    switch a.name {
    case "Dale": L.noseSize = 1.4; L.noseWidth = 1.1; L.noseBridge = 0.7; L.jaw = 0.9; L.chin = 0.75; L.cheek = 0.35; L.browRidge = 0.9; L.faceLength = 1.03; L.earSize = 1.1; L.lips = 0.8
    case "Noor": L.noseSize = 1.05; L.noseWidth = 1.25; L.jaw = 0.3; L.chin = 0.4; L.cheek = 0.9; L.lips = 1.3; L.faceLength = 0.98; L.eyeTilt = 0.12; L.browRidge = 0.2
    case "Teo": L.noseSize = 0.95; L.noseWidth = 0.85; L.noseLength = 1.12; L.jaw = 0.15; L.chin = 0.25; L.cheek = 0.15; L.faceLength = 1.07; L.faceWidth = 0.95; L.earSize = 1.3; L.lips = 0.9; L.browRidge = 0.3
    case "Ines": L.noseSize = 0.85; L.noseWidth = 0.8; L.jaw = 0.3; L.chin = 0.5; L.cheek = 0.65; L.lips = 1.2; L.faceWidth = 0.96; L.eyeTilt = 0.08; L.browRidge = 0.15
    case "Marcus": L.noseSize = 1.35; L.noseWidth = 1.5; L.jaw = 1; L.chin = 0.9; L.cheek = 0.75; L.browRidge = 1; L.faceWidth = 1.07; L.lips = 1.4
    default: figFace(&L, d) } }
  L.grubby = a.raider || a.drifter
  L.female = a.name == "Noor" || a.name == "Ines"
  if named && !a.raider { return L }
  // strangers, traders and raiders: no two alike
  var q: UInt32 = 11; for u in (hash + "v").unicodeScalars { q = q &* 33 &+ u.value }; let r = FigDice(q), z = a.raider
  if !z { if a.coat.isEmpty { L.top = r.pick(["5b6a52", "6a4b5c", "4d5d78", "7a5a3a", "4a4a4e", "5a3a2e", "3f5a5a", "7a6a4a", "42506a", "6a3a3a", "585048"]) }
    if a.pants.isEmpty { L.bottom = r.pick(["3a3a40", "4a4238", "2f3640", "5a5040", "33302c", "3d4a52"]) }
    if a.skin.isEmpty { L.skin = r.pick(["c9a07a", "a3744f", "e0b89a", "f0cdb0", "7a5236", "d9b08a", "8f6240"]) }
    if a.hair.isEmpty { L.hairColor = r.pick(["2c1c12", "1a1410", "6b4a2a", "c9a060", "111111", "7a3a1e", "8a8680", "4a3a2a"]) }
    if a.hairStyle.isEmpty { L.hair = r.pick(["short", "short", "long", "ponytail", "afro", "buzz", "bun", "bald", "long"]) } }
  let fem = !a.beard && !z && (L.hair == "long" || L.hair == "ponytail" || L.hair == "bun"); L.female = fem
  if r.r() < (z ? 0.14 : 0.26) { L.glasses = r.pick(["round", "round", "square", "square", "big", "wire", "wire", z ? "dark" : "round"]); L.glassesCracked = r.r() < (z ? 0.6 : 0.3) }
  if !fem { if L.beard == "full" { L.beard = r.pick(["full", "full", "goatee", "mustache", "stubble"]) } else if L.beard == "none" && r.r() < 0.45 { L.beard = r.pick(["stubble", "stubble", "mustache", "goatee"]) } }
  if r.r() < 0.18 { L.scar = 1 + Int(r.r() * 90) }
  if r.r() < 0.16 && !z { L.freckles = true }
  if !z { if L.hair == "short" && r.r() < 0.5 { L.hair = r.pick(["buzz", "afro", "bald", "mohawk", "short"]) } else if L.hair == "long" && r.r() < 0.4 { L.hair = r.pick(["ponytail", "bun"]) }
    if L.hat == "none" && r.r() < 0.22 { L.hat = r.pick(["beanie", "cap"]); L.hatColor = r.pick(["3a3f4a", "5a3a2e", "40503c", "2a2a2c", "6a5a3a", "4a2f3a"]) } }
  else if r.r() < 0.2 { L.hair = "mohawk" }
  if L.age > 0.62 && r.r() < 0.7 { L.hairColor = r.pick(["8a8680", "b8b4ac", "6a6661"]) }
  L.build = fclamp(L.build + (r.f() - 0.5) * 0.5, 0.12, 0.95); L.height = L.height * (0.95 + r.f() * 0.09)
  if r.r() < 0.2 { L.build = 1.0 + r.f() * 0.3 }   // one in five carries real weight
  return L }

// What is worn changes the look: the coat is the coat you see, boots their own colour, a hat or a helmet over cropped hair.
func figDress(_ L0: FigLook, _ gear: [String]) -> FigLook { var L = L0
  for id in gear { if id == "pack" { L.pack = true; continue }; guard let g = gearDef(id) else { continue }
    switch g.slot {
    case "coat": L.coat = id; L.top = g.col; L.sleeves = "long"
    case "vest": L.vest = id
    case "boots": L.boots = id; L.shoes = g.col
    case "head": L.head = id
      if id == "woolhat" { L.hat = "beanie"; L.hatColor = g.col } else { L.hat = "none"; if id == "helmet" { L.glasses = "" }; if L.hair != "bald" && L.hair != "long" && L.hair != "ponytail" { L.hair = "buzz" } }
    case "face": L.mask = true
    default: break } }
  return L }

// The look that goes with a name the game uses for a person: a survivor, s0 to s9 (strangers), r0 to r5 (raiders), g0 and g1 (guards),
// or anything else, which is dealt a stranger's look of its own.
func figLookNamed(_ key: String, _ gear: [String] = [], _ seed: String = "", _ coat: String = "") -> FigLook {
  var base = key, armoured = false; if base.hasSuffix("_a") { base = String(base.dropLast(2)); armoured = true }
  var a = FigWho(), g = gear
  switch base {
  case "dale": a = FigWho(name: "Dale", coat: "5b6a52", pants: "3a3a40", skin: "c9a07a", hair: "3a2a1e", hairStyle: "short", beard: true)
  case "noor": a = FigWho(name: "Noor", coat: "6a4b5c", pants: "2e2e36", skin: "a3744f", hair: "1a1410", hairStyle: "wrap")
  case "teo": a = FigWho(name: "Teo", coat: "4d5d78", pants: "3b3730", skin: "e0b89a", hair: "6b4a2a", hairStyle: "curly")
  case "ines": a = FigWho(name: "Ines", coat: "7a5a3a", pants: "2a2f35", skin: "f0cdb0", hair: "c9a060", hairStyle: "long")
  case "marcus": a = FigWho(name: "Marcus", coat: "4a4a4a", pants: "333333", skin: "7a5236", hair: "111111", hairStyle: "bald")
  case "asha": a = FigWho(name: "Asha", seed: "asha3", hairStyle: "long")
  default:
    if base.count == 2, let k = Int(base.dropFirst()) {
      if base.hasPrefix("s") { a = FigWho(name: "folk" + (seed.isEmpty ? "\(k * 7)" : seed), drifter: true) }
      else if base.hasPrefix("r") { a = FigWho(id: "r" + (seed.isEmpty ? "\(k * 7919 + 13)_0" : seed), coat: coat.isEmpty ? ["3d3a35", "4a3b3b", "35403a", "4b4335"][k % 4] : coat, raider: true) }
      else if base.hasPrefix("g") { a = FigWho(name: "guard\(k)", seed: "g\(k)", coat: ["4a5038", "3e4632"][k % 2], pants: "33382c"); if g.isEmpty { g = ["plate", "helmet", "combat"] } }
      else { a = FigWho(name: base, drifter: true) } }
    else { a = FigWho(name: base, drifter: true) } }
  if armoured && g.isEmpty { g = ["vest", "helmet"] }
  return figDress(figLook(a), g) }
