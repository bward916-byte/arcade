import Foundation

// What the browser did for the web game: the screen, the clock, the saved game, and which menu is up.

var W = 800.0, H = 450.0, DPR = 1.0, S = 1.0, GY = 340.0
let NOXY = -99999.0
var SAFE_L = 0.0, SAFE_R = 0.0
var C = Cv(8, 8)
var X = C.getContext()

/// Fits the picture to a screen of w by h points, drawn at dpr pixels a point.
func resize(_ w: Double, _ h: Double, _ dpr: Double) {
    W = max(200, w.rounded()); H = max(160, h.rounded()); DPR = dpr
    C = Cv((W * DPR).rounded(), (H * DPR).rounded())
    X = C.getContext()
    S = min(H / 430, W / 640)
    GY = (H - 104 * S - (H > W ? H * 0.10 : 0)).rounded()
    LC = mkc(ceil(W / 3), ceil(H / 3)); LX = LC.getContext("2d")
    WCV = mkc(C.width, C.height); WX = WCV.getContext("2d")
    clearSprites()
}

// ---------- things that wait on the real clock, not the game's
private var REAL: [(Double, () -> Void)] = []
func afterReal(_ s: Double, _ fn: @escaping () -> Void) { REAL.append((s, fn)) }
func realTick(_ rdt: Double) {
    var due: [() -> Void] = []
    for i in stride(from: REAL.count - 1, through: 0, by: -1) {
        REAL[i].0 -= rdt
        if REAL[i].0 <= 0 { due.append(REAL[i].1); REAL.remove(at: i) }
    }
    for f in due.reversed() { f() }
}

// ---------- menus: the app shows the named screen over the game
var uiScreen = "title"
var uiChanged: () -> Void = { }
var uiCineOn = false
func uiCine(_ on: Bool) { if on != uiCineOn { uiCineOn = on; uiChanged() } }
var uiGalOn = false
func uiGal(_ on: Bool) { uiGalOn = on; uiChanged() }
private func screen(_ s: String) { uiScreen = s; uiChanged() }
func hideAll() { screen("play") }
func gunRect() { }
func showTitle() {
    G.mode = "title"
    screen("title")
    if TITLE_T === NIL { makeTitle() }
    T = TITLE_T; HIDEX = 99999; makeLand(0); G.cine = NIL; G.duel = NIL; G.barK = 0
}
func startFromTitle(_ fn: @escaping () -> Void) {
    audioStart(); SFX.whoosh()
    screen("burn")
    afterReal(1.15) { hideAll(); G.fade = 1; fn() }
}
func openPause() {
    if G.mode != "play" && G.mode != "gallery" { return }
    G.pmode = G.mode; G.mode = "pause"
    screen("pause")
}
func closePause() { G.mode = or(G.pmode, "play"); screen("play") }
func openMap() { screen("map") }
func showWon(_ last: Bool) { G.mode = "pause"; screen("won") }
/// One line for each place on the territory card: its name, what it is, how it stands, and whether you may ride there.
func mapRows() -> [(String, String, String, Bool)] {
    var out: [(String, String, String, Bool)] = []
    for (i, tw) in TOWNS.enumerated() {
        let t = G.towns[i], open = Double(i) < G.opened, here = Double(i) == G.town
        var line = "Ride there"
        if here { line = "You are here" } else if !open { line = (TOWNS[i - 1].kind == "hideout" ? "Clear " : "Build ") + TOWNS[i - 1].name + " first" } else if tw.kind == "hideout" { line = t.won ? "Cleared" : "Ride there" } else if t.won { line = "Free. Ride back" } else if t.started { line = "Day " + str(t.day) + ". Ride there" }
        out.append((tw.name, tw.sub, line, open && !here))
    }
    return out
}
func mapPick(_ i: Int) { SFX.ui(); if G.gal !== NIL { endGallery() }; travel(Double(i), "") }
func newFromTitle() { startFromTitle { newGame() } }
func continueFromTitle() {
    startFromTitle {
        if let s = readSaveData() { loadSave(s); G.mode = "play"; if isFinal() && !T.won { startGallery() } } else { newGame() }
    }
}
func quitToTitle() { if G.gal !== NIL { endGallery() }; save(); showTitle() }
func stayAfterWin() { G.mode = "play"; screen("play") }
func toggleMute() { G.mute = !G.mute; audioMute(G.mute) }
func leaveApp() { save(); if G.mode == "play" && G.cine === NIL { openPause() } }

// ---------- the saved game: written each dawn and whenever something is built
private let SAVEKEY = "dustfall4-save-v2"
private let JOBS = ["drifter", "idle", "builder", "deputy", "rancher"]
func save() {
    if G.mode == "title" || T === TITLE_T || G.towns.isEmpty { return }
    var towns: [[String: Any]] = []
    for t in G.towns {
        var b: [String: [Double]] = [:]
        for k in BKEYS { b[k] = [t.b[k].lvl, t.b[k].dmg > 0 ? 1 : 0, t.b[k].build ? 1 : 0] }
        var tools: [String: Double] = [:]
        for k in keys(t.tools) { tools[k] = t.tools[k] }
        towns.append(["day": t.day, "tod": t.tod, "won": t.won, "rails": t.rails, "seen": t.trainSeen, "alive": t.hide.alive, "hp": t.hide.hp.rounded(),
                      "cows": t.cows.length, "tools": tools, "snow": t.wx.snowCover, "b": b, "started": t.started,
                      "jobs": JOBS.map { j in Double(t.people.filter { $0.job == j }.count) }])
    }
    let root: [String: Any] = ["v": 2, "town": G.town, "coins": G.coins, "opened": G.opened, "px": P.x.rounded(), "towns": towns]
    if let d = try? JSONSerialization.data(withJSONObject: root) { UserDefaults.standard.set(d, forKey: SAVEKEY) }
}
func readSaveData() -> [String: Any]? {
    guard let d = UserDefaults.standard.data(forKey: SAVEKEY), let s = (try? JSONSerialization.jsonObject(with: d)) as? [String: Any] else { return nil }
    guard (s["v"] as? Double) == 2 || (s["v"] as? Int) == 2, let tw = s["towns"] as? [[String: Any]], tw.count == TOWNS.count else { return nil }
    return s
}
func readSave() -> Bool { return readSaveData() != nil }
/// What the Continue button says: where the saved game stands.
func continueLabel() -> String {
    guard let s = readSaveData(), let list = s["towns"] as? [[String: Any]] else { return "Continue" }
    let i = max(0, min(TOWNS.count - 1, Int((s["town"] as? Double) ?? Double((s["town"] as? Int) ?? 0))))
    let day = Int((list[i]["day"] as? Double) ?? Double((list[i]["day"] as? Int) ?? 1))
    let name = TOWNS[i].name.capitalized
    return TOWNS[i].kind == "town" ? "Continue: \(name), day \(max(1, day))" : "Continue: \(name)"
}
private func num(_ v: Any?) -> Double { return (v as? Double) ?? Double((v as? Int) ?? 0) }
private func flag(_ v: Any?) -> Bool { return (v as? Bool) ?? (num(v) != 0) }
func loadSave(_ s: [String: Any]) {
    G.towns = []; G.coins = num(s["coins"]); G.opened = max(1, num(s["opened"]))
    let list = (s["towns"] as? [[String: Any]]) ?? []
    for (i, d) in list.enumerated() {
        let t = newTown(Double(i)); T = t; G.towns.append(t)
        let hideout = TOWNS[i].kind == "hideout", alive = flag(d["alive"])
        t.day = max(1, num(d["day"])); t.tod = num(d["tod"]); t.won = flag(d["won"]); t.rails = num(d["rails"]); t.trainSeen = flag(d["seen"])
        t.hide.alive = alive; t.hide.hp = num(d["hp"])
        if let tools = d["tools"] as? [String: Any] { for (k, v) in tools { t.tools[k] = num(v) } }
        t.wx.snowCover = num(d["snow"]); t.started = flag(d["started"]) && !(hideout && alive)
        if hideout && alive { t.hide.hp = t.hide.max }
        let b = (d["b"] as? [String: Any]) ?? [:]
        for k in BKEYS {
            let v = (b[k] as? [Any]) ?? [0, 0, 0]
            t.b[k].lvl = num(v[0]); t.b[k].dmg = num(v[1])
            if num(v[2]) != 0 { t.b[k].build = true; t.queue.append(k) }
            if k.hasPrefix("wall") { t.b[k].hp = num(v[1]) != 0 ? 0 : wallMax(k) }
        }
        let jobs = (d["jobs"] as? [Any]) ?? []
        for (j, nv) in jobs.enumerated() where j < JOBS.count {
            let job = JOBS[j]
            for q in 0..<Int(num(nv)) {
                let x = job == "drifter" ? (q % 2 == 1 ? CAMPE : CAMPW) + rnd(-90, 90) : (job == "rancher" ? DEF.ranch.x + rnd(-150, 150) : rnd(-300, 300))
                let p = addPerson(job == "drifter" ? "drifter" : "idle", x)
                if job != "drifter" && job != "idle" { setJob(p, job) }
            }
        }
        for _ in 0..<Int(num(d["cows"])) {
            t.cows.append(Ent.mk { $0.x = DEF.ranch.x + rnd(-240, 180); $0.tx = DEF.ranch.x + rnd(-240, 180); $0.z = rnd(-4, 6); $0.face = 1; $0.ph = rnd(6); $0.v = floor(rnd(4)); $0.wait = rnd(5) })
        }
    }
    enterTown(clamp(num(s["town"]), 0, TOWNS.length - 1), false, "")
    if !isHide() { P.x = clamp(num(s["px"]), -1400, 1400) }
    G.cam.x = P.x
}

/// Called once when the app has a screen to draw on.
func boot(_ w: Double, _ h: Double, _ dpr: Double) {
    __init_01_core()
    __init_03_env()
    resize(w, h, dpr)
    makeClouds()
    showTitle()
}
/// One picture: steps the game by the time since the last, and draws it into C.
func hostFrame(_ nowMs: Double) {
    realTick(min(0.05, max(0, (nowMs - lastT) / 1000)))
    frame(nowMs)
}

// Pictures that ship with the app: the title, the story cards and the far country behind each town.
// Each is decoded once and kept scaled to the width it is drawn at, so a frame only copies pixels.
#if canImport(UIKit)
import UIKit
private var picSrc: [String: CGImage] = [:]
private var picCache: [String: Cv] = [:]
private let picNone = Cv(1, 1)
func pic(_ name: String, _ wpx: Double) -> Cv {
    let w = max(2, Int(wpx.rounded()))
    let key = name + "|" + String(w)
    if let c = picCache[key] { return c }
    if picSrc[name] == nil {
        let url = Bundle.main.url(forResource: name, withExtension: "png") ?? Bundle.main.url(forResource: name, withExtension: "jpg")
        if let u = url, let img = UIImage(contentsOfFile: u.path)?.cgImage { picSrc[name] = img }
    }
    guard let src = picSrc[name] else { picCache[key] = picNone; return picNone }
    let h = max(1, Int((Double(w) * Double(src.height) / Double(src.width)).rounded()))
    let cv = Cv(Double(w), Double(h))
    cv.getContext("2d").drawCG(src, Double(w), Double(h))
    if picCache.count > 6 { picCache.removeAll() }
    picCache[key] = cv
    return cv
}
#else
func pic(_ name: String, _ wpx: Double) -> Cv { return Cv(1, 1) }
#endif
