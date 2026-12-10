// Vendored from broadside-native @ 6966c55: apps/broadside-native/Sources/Sea.swift
import Foundation
import CoreGraphics

/// The open sea: the chart, the voyage, the long-range fight, boarding, the captains' duel and making port.

struct Port {
    let name: String
    let mx: Double
    let my: Double
    let days: Int
    let risk: Double
    let pay: [String: Int]
}

struct Ball {
    var x: Double
    var y: Double
    var vx: Double
    var vy: Double
    var mine: Bool
}

struct SeaBtn {
    let id: String
    let x: Double
    let y: Double
    let w: Double
    let h: Double
}

struct Splash {
    var x: Double
    var t: Double
    var hit: Bool
    var onMe: Bool
}

let PORTS: [Port] = [
    Port(name: "Gull Cay", mx: 0.15, my: 0.5, days: 0, risk: 0, pay: [:]),
    Port(name: "Tortuga Cay", mx: 0.4, my: 0.24, days: 2, risk: 0.35, pay: ["salt fish": 6, "timber": 5, "grain": 7, "iron": 9]),
    Port(name: "Timber Key", mx: 0.64, my: 0.5, days: 3, risk: 0.55, pay: ["salt fish": 9, "timber": 3, "grain": 9, "iron": 12]),
    Port(name: "Ironrock", mx: 0.86, my: 0.26, days: 4, risk: 0.8, pay: ["salt fish": 12, "timber": 10, "grain": 12, "iron": 6])
]
let GOODS_ORDER: [String] = ["salt fish", "timber", "grain", "iron"]

final class SeaState {
    var at = 0
    var dest = 0
    var pick = -1
    var hull = 10.0
    var prog = 0.0
    var willMeet = false
    var tripRisk = 0.0
    var sighted = false
    var foeGuns = 4
    var foeHull = 8.0
    var foeMax = 8.0
    var foeCrew = 6
    var myX = -150.0
    var foeX = 150.0
    var aim = 0.0
    var aimT = 0.0
    var aiming = false
    var reload = 0.0
    var foeReload = 2.5
    var balls: [Ball] = []
    var splashes: [Splash] = []
    var push = 0.5
    var tapT = 0.0
    var duelPos = 0.0
    var duelDir = 1.0
    var duelMe = 3
    var duelFoe = 3
    var zoneC = 0.5
    var zoneW = 0.2
    var duelIdle = 0.0
    var hitMe = 0.0
    var hitFoe = 0.0
    var sold: [(String, Int, Int)] = []
    var soldTotal = 0
    var portT = 0.0
    var btns: [SeaBtn] = []
    var frozen = false
}

extension Game {
    var myGuns: Int { return 4 + (done.contains("powder") ? 2 : 0) + max(0, boat - 3) * 2 }
    var hullMax: Double { return 10 + Double(max(0, boat - 3)) * 4 }
    var canBoard: Bool { return sea.foeHull < sea.foeMax * 0.45 || sea.foeX - sea.myX < 135 }
    var runChance: Double { return clampD(0.75 - sea.tripRisk * 0.4 + (done.contains("charts") ? 0.1 : 0), 0.2, 0.9) }

    func tripDays(_ a: Int, _ b: Int) -> Int {
        if a == b { return 0 }
        if a == 0 { return PORTS[b].days }
        if b == 0 { return PORTS[a].days }
        return 2
    }
    func cargoValue(_ p: Int) -> Int {
        var v = 0
        for g in GOODS_ORDER { v += (goods[g] ?? 0) * (PORTS[p].pay[g] ?? 0) }
        return v
    }
    func cargoText() -> String {
        var parts: [String] = []
        for g in GOODS_ORDER {
            let n = goods[g] ?? 0
            if n > 0 { parts.append(String(n) + " " + g) }
        }
        return parts.isEmpty ? "Hold empty" : "Hold: " + parts.joined(separator: ", ")
    }
    func riskWord(_ r: Double) -> String {
        return r < 0.4 ? "Quiet waters" : (r < 0.7 ? "Pirates about" : "Pirate waters")
    }

    // ---------- leaving and arriving
    func openChart() {
        sea.at = 0
        sea.pick = -1
        sea.hull = hullMax
        pour = nil; padId = nil; padDX = 0; actId = nil
        mode = .chart
        snd?.good()
        save()
    }
    func setSail(_ p: Int) {
        sea.dest = p
        sea.prog = 0
        sea.sighted = false
        sea.tripRisk = max(PORTS[p].risk, PORTS[sea.at].risk)
        sea.willMeet = chance(sea.tripRisk)
        mode = .voyage
        setBanner("BOUND FOR " + PORTS[p].name.uppercased())
        snd?.good()
    }
    func goHome(_ msg: String) {
        sea.at = 0
        mode = .island
        px = 350
        tx = px
        padId = nil; padDX = 0; actId = nil
        snapCam()
        setBanner(msg)
        save()
    }
    func arrive() {
        sea.at = sea.dest
        sea.hull = hullMax
        if sea.at == 0 {
            goHome("HOME AT GULL CAY")
            return
        }
        let port = PORTS[sea.at]
        sea.sold = []
        sea.soldTotal = 0
        for g in GOODS_ORDER {
            let n = goods[g] ?? 0
            if n > 0 {
                let v = n * (port.pay[g] ?? 0)
                sea.sold.append((g, n, v))
                sea.soldTotal += v
            }
        }
        goods = [:]
        coins += sea.soldTotal
        sea.portT = 0
        sea.pick = -1
        mode = .port
        setBanner(port.name.uppercased())
        snd?.good()
        if sea.soldTotal > 0 { snd?.coin() }
        save()
    }
    func seaDefeat() {
        let lost = coins * 3 / 10
        coins -= lost
        goods = [:]
        sea.hull = hullMax
        day += 2
        income(2)
        goHome("LIMPED HOME")
        say("Beaten at sea. They took your cargo and " + String(lost) + " coins.")
        snd?.bad()
    }

    // ---------- the fight
    func meetPirates() {
        let r = sea.tripRisk
        sea.sighted = true
        sea.foeGuns = 3 + Int(r * 4) + min(4, day / 12)
        sea.foeMax = 6 + r * 8
        sea.foeHull = sea.foeMax
        sea.foeCrew = 4 + Int(r * 6)
        setBanner("BLACK SAILS!")
        snd?.bad()
    }
    func startBattle() {
        sea.sighted = false
        sea.myX = -150
        sea.foeX = 150
        sea.balls = []
        sea.splashes = []
        sea.aim = 0
        sea.aiming = false
        sea.reload = 0
        sea.foeReload = 2.5
        padId = nil; padDX = 0; actId = nil
        mode = .battle
        say("Slide the pad to close or open the range. Hold the gun button to raise your aim, let go to fire.")
    }
    func fireMine() {
        if sea.reload > 0 { return }
        let th = (15 + sea.aim * 45) * PI / 180
        for i in 0..<3 {
            let v = 252.0 + Double(i) * 8
            sea.balls.append(Ball(x: sea.myX + 30, y: -16, vx: cos(th) * v, vy: -sin(th) * v, mine: true))
        }
        sea.reload = 2.2
        shake = 4
        snd?.cannon()
        buzz?(true)
    }
    func fireFoe() {
        let th = 40.0 * PI / 180
        for _ in 0..<2 {
            let target = sea.myX + rnd(-110, 110)
            let dist = max(60, sea.foeX - 30 - target)
            let v = (dist * 220 / sin(2 * th)).squareRoot()
            sea.balls.append(Ball(x: sea.foeX - 30, y: -16, vx: -cos(th) * v, vy: -sin(th) * v, mine: false))
        }
        snd?.boom()
    }
    func battleUpdate(_ dt: Double) {
        camS = W / 640
        if padId != nil { sea.myX = clampD(sea.myX + padDX * 45 * dt, -270, sea.foeX - 110) }
        sea.foeX = 150 + sin(T * 0.35) * 35
        if sea.reload > 0 { sea.reload -= dt }
        if sea.aiming {
            sea.aimT += dt
            let u = (sea.aimT / 1.4).truncatingRemainder(dividingBy: 2)
            sea.aim = u <= 1 ? u : 2 - u
        }
        sea.foeReload -= dt
        if sea.foeReload <= 0 {
            sea.foeReload = rnd(3, 4.2)
            fireFoe()
        }
        var keep: [Ball] = []
        for var b in sea.balls {
            b.vy += 220 * dt
            b.x += b.vx * dt
            b.y += b.vy * dt
            if b.y < 0 {
                keep.append(b)
                continue
            }
            if b.mine {
                let hit = abs(b.x - sea.foeX) < 48
                if hit {
                    sea.foeHull -= Double(myGuns) * 0.28
                    snd?.thud()
                } else {
                    snd?.splash()
                }
                sea.splashes.append(Splash(x: b.x, t: 0, hit: hit, onMe: false))
            } else {
                let hit = abs(b.x - sea.myX) < 48
                if hit {
                    sea.hull -= Double(sea.foeGuns) * 0.2
                    shake = 6
                    snd?.thud()
                    buzz?(true)
                }
                sea.splashes.append(Splash(x: b.x, t: 0, hit: hit, onMe: true))
            }
        }
        sea.balls = keep
        for i in sea.splashes.indices { sea.splashes[i].t += dt }
        sea.splashes.removeAll { $0.t > 0.9 }
        if sea.foeHull <= 0 {
            let loot = sea.foeGuns * 8
            coins += loot
            mode = .voyage
            setBanner("SUNK  +" + String(loot))
            say("She goes down by the head. " + String(loot) + " coins fished from the wreckage. Boarding pays more.")
            snd?.good()
        } else if sea.hull <= 0 {
            seaDefeat()
        }
    }
    func startBoard() {
        let frac = clampD(sea.foeHull / max(1, sea.foeMax), 0, 1)
        sea.foeCrew = max(2, Int(Double(sea.foeCrew) * (0.5 + 0.5 * frac)))
        sea.push = 0.5
        sea.tapT = 0
        padId = nil; padDX = 0; actId = nil
        mode = .board
        setBanner("BOARDERS AWAY!")
        say("Tap fast to drive them back across their own deck.")
        snd?.clang()
    }
    func boardUpdate(_ dt: Double) {
        camS = min(W / 560, H / 330)
        if sea.tapT > 0 { sea.tapT -= dt }
        if sea.frozen { return }
        let odds = (Double(sea.foeCrew) / Double(max(1, mates))).squareRoot()
        sea.push -= 0.11 * odds * dt
        if sea.push >= 1 {
            startDuel()
        } else if sea.push <= 0 {
            sea.hull -= 2
            if sea.hull <= 0 {
                seaDefeat()
            } else {
                startBattle()
                say("Thrown back to your own deck. Soften her up with the guns and try again.")
            }
        }
    }
    func newZone() {
        sea.zoneW = 0.26 - sea.tripRisk * 0.1
        sea.zoneC = rnd(sea.zoneW / 2 + 0.05, 1 - sea.zoneW / 2 - 0.05)
    }
    func startDuel() {
        sea.duelMe = 3
        sea.duelFoe = 3
        sea.duelPos = 0
        sea.duelDir = 1
        sea.duelIdle = 0
        sea.hitMe = 0
        sea.hitFoe = 0
        newZone()
        mode = .duel
        setBanner("THE CAPTAIN!")
        say("Tap when the blade is in the green.")
    }
    func duelUpdate(_ dt: Double) {
        camS = min(W / 560, H / 330)
        let speed = 0.9 + sea.tripRisk * 0.8
        sea.duelPos += sea.duelDir * speed * dt
        if sea.duelPos >= 1 { sea.duelPos = 1; sea.duelDir = -1 }
        if sea.duelPos <= 0 { sea.duelPos = 0; sea.duelDir = 1 }
        if sea.hitMe > 0 { sea.hitMe -= dt }
        if sea.hitFoe > 0 { sea.hitFoe -= dt }
        sea.duelIdle += dt
        if sea.duelIdle > 3.2 {
            sea.duelIdle = 0
            duelLose()
        }
    }
    func duelLose() {
        sea.duelMe -= 1
        sea.hitMe = 0.4
        shake = 4
        snd?.bad()
        buzz?(true)
        if sea.duelMe <= 0 {
            sea.hull -= 3
            if sea.hull <= 0 {
                seaDefeat()
            } else {
                startBattle()
                say("Their captain beats you back over the rail. Try her again.")
            }
        }
    }
    func duelTap() {
        sea.duelIdle = 0
        if abs(sea.duelPos - sea.zoneC) <= sea.zoneW / 2 {
            sea.duelFoe -= 1
            sea.hitFoe = 0.4
            snd?.clang()
            newZone()
            if sea.duelFoe <= 0 {
                let loot = sea.foeGuns * 20 + Int(sea.tripRisk * 40)
                coins += loot
                sea.hull = min(hullMax, sea.hull + 3)
                mode = .voyage
                setBanner("PRIZE TAKEN  +" + String(loot))
                say("Their captain yields his sword. " + String(loot) + " coins from her hold.")
                snd?.good(); snd?.coin()
            }
        } else {
            duelLose()
        }
    }

    // ---------- every frame
    func seaUpdate(_ dt: Double) {
        if logT > 0 { logT -= dt }
        if bannerT > 0 { bannerT -= dt }
        if shake > 0 { shake = max(0, shake - dt * 10) }
        camX = -3000
        baseY = H * 0.62
        switch mode {
        case .port:
            sea.portT += dt
            camS = min(W / 560, H / 330) * 0.9
        case .voyage:
            camS = min(W / 560, H / 330) * 0.95
            if sea.sighted { break }
            let total = Double(max(1, tripDays(sea.at, sea.dest))) * 5
            sea.prog += dt / total
            tod += dt / 5
            if tod >= 1 {
                tod -= 1
                day += 1
                respawnItems()
                income(1)
            }
            if sea.willMeet && sea.prog >= 0.45 {
                sea.willMeet = false
                meetPirates()
            } else if sea.prog >= 1 {
                arrive()
            }
        case .battle: battleUpdate(dt)
        case .board: boardUpdate(dt)
        case .duel: duelUpdate(dt)
        default: break
        }
    }

    // ---------- touch
    func seaPress(_ id: String) {
        snd?.click()
        switch id {
        case "sail":
            if sea.pick >= 0 && sea.pick != sea.at { setSail(sea.pick) }
        case "ashore":
            goHome("BACK ASHORE")
        case "fight":
            startBattle()
        case "run":
            if chance(runChance) {
                sea.sighted = false
                say("You crowd on sail and show them your heels.")
                snd?.good()
            } else {
                sea.hull -= 1
                startBattle()
                say("They run you down and open fire. Fight!")
            }
        case "board":
            startBoard()
        case "chart":
            sea.pick = -1
            mode = .chart
        case "hand":
            if coins >= 40 && mates < 10 {
                coins -= 40
                done.insert("mate" + String(mates + 1))
                recount()
                say("A hand signs on at the quay. " + String(mates) + " hands.")
                snd?.coin()
                save()
            }
        default: break
        }
    }
    func chartPos(_ i: Int) -> (Double, Double) {
        let mx = safeL + 20, my = 46.0
        let mw = W - safeL - safeR - 40, mh = H - 46 - 16
        return (mx + mw * PORTS[i].mx, my + mh * PORTS[i].my)
    }
    func seaTouch(_ x: Double, _ y: Double, _ id: Int) {
        for b in sea.btns {
            if x >= b.x - 6 && x <= b.x + b.w + 6 && y >= b.y - 6 && y <= b.y + b.h + 6 {
                seaPress(b.id)
                return
            }
        }
        switch mode {
        case .chart:
            for i in PORTS.indices where i != sea.at {
                let p = chartPos(i)
                if hypot(x - p.0, y - p.1) < 46 {
                    sea.pick = i
                    snd?.click()
                    return
                }
            }
        case .battle:
            if x < W * 0.45 {
                padId = id
                padDX = clampD((x - padCX) / 60, -1, 1)
                return
            }
            let dx = x - btnX, dy = y - btnY
            if dx * dx + dy * dy <= 70 * 70 {
                actId = id
                sea.aiming = true
                sea.aimT = 0
                sea.aim = 0
            }
        case .board:
            sea.push += 0.045
            sea.tapT = 0.15
            if chance(0.5) { snd?.clang() } else { snd?.whoosh() }
        case .duel:
            duelTap()
        default: break
        }
    }
    func seaTouchUp(_ id: Int) {
        if id == actId && mode == .battle && sea.aiming {
            sea.aiming = false
            fireMine()
        }
    }

    // ---------- drawing
    func seaBtn(_ c: Canvas, _ id: String, _ label: String, _ x: Double, _ y: Double, _ w: Double, _ h: Double) {
        sea.btns.append(SeaBtn(id: id, x: x, y: y, w: w, h: h))
        c.RR(x, y + 2, w, h, h / 2, Col(0x000000, 0.3))
        c.RRGrad(x, y, w, h, h / 2, [(0, Col(0x7a4a22)), (1, Col(0x4a2a12))])
        c.RRStroke(x, y, w, h, h / 2, 1.5, GOLD)
        c.text(label, x + w / 2, y + h / 2 + 5, 15, CREAM, 0, FONTB)
    }
    func seaMan(_ c: Canvas, _ x: Double, _ y: Double, _ s: Double, _ dir: Double, _ coat: Col, _ hat: Bool, _ swing: Double, _ lunge: Double) {
        c.save()
        c.translate(x + dir * lunge * 10 * s, y)
        c.scale(dir * s, s)
        c.seg(-2, -9, -3 - lunge * 2, 0, 2.2, Col(0x2a2a30))
        c.seg(2, -9, 4 + lunge * 3, 0, 2.2, Col(0x2a2a30))
        c.RR(-4, -21, 8, 13, 2, coat)
        c.circ(0, -25, 3.6, Col(0xd8a878))
        if hat {
            c.poly(Col(0x1a1612), [-6.5, -27, 6.5, -27, 0, -33.5])
        } else {
            c.R(-3.8, -28.6, 7.6, 2.2, Col(0xa02a2a))
        }
        let a = -0.4 + swing * 1.1 - lunge * 0.3
        let hx = 4 + cos(a) * 7, hy = -17 + sin(a) * 7
        c.seg(3, -18, hx, hy, 2, coat)
        c.seg(hx, hy, hx + cos(a - 0.5) * 13, hy + sin(a - 0.5) * 13, 1.3, Col(0xe8eef4))
        c.restore()
    }
    func drawMyShip(_ c: Canvas, _ wx: Double, _ sc: Double, _ L: Double) {
        drawAnchoredShip(c, wx, sc, boat >= 5 ? 3 : 2, Col(0x6b4423), Col(0xeadfc4), Col(0x1f4a9c), max(L, 0.35), true)
    }
    func drawFoeShip(_ c: Canvas, _ wx: Double, _ sc: Double, _ L: Double) {
        let X = sx(wx)
        c.save()
        c.translate(2 * X, 0)
        c.scale(-1, 1)
        drawAnchoredShip(c, wx, sc, 2, Col(0x241812), Col(0x4a3a36), Col(0xb02020), max(L, 0.35), true)
        c.restore()
    }
    func drawWater(_ c: Canvas, _ L: Double, _ front: Bool) {
        let y0 = sy(0)
        let w = W, t = T, k = camS
        if !front {
            c.vfill(-10, y0 - 4, W + 20, H - y0 + 14, [(0, dn(0x16263a, 0x3f8fb0, L)), (1, dn(0x060c16, 0x14506e, L))])
            c.vfill(-10, y0 - 4, W + 20, 18, [(0, dn(0x2a3a58, 0xbfe0ea, L).alpha(0.5)), (1, dn(0x2a3a58, 0xbfe0ea, L).alpha(0))])
            for i in 0..<26 {
                let fi = Double(i)
                let depth = hashN(fi + 3)
                let xx = (hashN(fi) * (w + 200) - t * (20 + depth * 50)).truncatingRemainder(dividingBy: w + 200)
                let px2 = xx < 0 ? xx + w + 200 : xx
                c.R(px2 - 100, y0 + 6 + depth * (H - y0 - 10), (10 + depth * 30) * k, 1.2, Col(0xffffff, 0.1 + 0.12 * L))
            }
            return
        }
        // rollers in front of the hulls
        for band in 0..<3 {
            let fb = Double(band)
            let by = y0 + (10 + fb * 16) * k
            let col = dn(0x0a1420, band == 0 ? 0x2f86a8 : (band == 1 ? 0x236f90 : 0x185a78), L).alpha(band == 0 ? 0.75 : 0.92)
            c.pathFill(col) { p in
                p.move(to: CGPoint(x: -10, y: Double(1000)))
                var x = -10.0
                while x <= w + 10 {
                    let yy = by + sin(x * 0.018 + t * (1.3 + fb * 0.3) + fb * 2) * 3.5 * k + sin(x * 0.007 - t * 0.8) * 2 * k
                    p.addLine(to: CGPoint(x: x, y: yy))
                    x += 12
                }
                p.addLine(to: CGPoint(x: w + 10, y: Double(1000)))
                p.closeSubpath()
            }
        }
    }
    func drawSeaHUD(_ c: Canvas) {
        let pad = max(12.0, safeL)
        let s = String(coins)
        let tw = textW(s, 15, FONTB)
        c.RR(pad - 4, 8, tw + 36, 26, 13, Col(0x08121c, 0.55))
        c.circ(pad + 9, 21, 7, Col(0xffd24a))
        c.circStroke(pad + 9, 21, 7, 1, Col(0x8a6a10))
        c.text(s, pad + 22, 26, 15, CREAM, -1, FONTB)
        if mode != .chart && mode != .port {
            // your hull
            let hx = pad + tw + 44
            c.RR(hx, 8, 124, 26, 13, Col(0x08121c, 0.55))
            c.text("HULL", hx + 10, 25.5, 11, CREAM.alpha(0.8), -1, FONTB)
            c.RR(hx + 46, 16, 68, 10, 5, Col(0x000000, 0.4))
            let f = clampD(sea.hull / max(1, hullMax), 0, 1)
            if f > 0 { c.RR(hx + 46, 16, max(10, 68 * f), 10, 5, f > 0.35 ? Col(0x6ac86a) : Col(0xe86a4a)) }
        }
        c.textS("DAY " + String(day), W - max(12.0, safeR), 26, 14, CREAM, 1, FONTB)
        if logT > 0 {
            let a = min(1, logT)
            let lines = wrapText(log, W * 0.56, 12.5)
            let lh = 16.0
            let bw = W * 0.56 + 24, bh = Double(lines.count) * lh + 10
            c.RR(W / 2 - bw / 2, 40, bw, bh, 10, Col(0x050c14, 0.62 * a))
            for (i, l) in lines.enumerated() {
                c.text(l, W / 2, 56 + Double(i) * lh, 12.5, CREAM.alpha(a), 0)
            }
        }
        if bannerT > 0 {
            c.textS(banner, W / 2, H * 0.36, 26, GOLD.alpha(min(1, bannerT)), 0, FONTB)
        }
    }

    func drawChart(_ c: Canvas) {
        c.R(0, 0, W, H, Col(0x0a1a2a, 0.6))
        let mx = safeL + 20, my = 46.0
        let mw = W - safeL - safeR - 40, mh = H - 46 - 16
        c.RR(mx + 3, my + 4, mw, mh, 14, Col(0x000000, 0.35))
        c.RR(mx, my, mw, mh, 14, Col(0xe6d3a3))
        c.RRStroke(mx, my, mw, mh, 14, 2, Col(0x8a6a3a))
        for i in 1..<8 {
            let gx = mx + mw * Double(i) / 8
            c.R(gx, my + 6, 0.8, mh - 12, Col(0x8a6a3a, 0.18))
        }
        for i in 1..<5 {
            let gy = my + mh * Double(i) / 5
            c.R(mx + 6, gy, mw - 12, 0.8, Col(0x8a6a3a, 0.18))
        }
        // compass rose
        let cx = mx + mw - 44, cy = my + mh - 44
        c.circStroke(cx, cy, 20, 1, Col(0x8a6a3a, 0.7))
        c.poly(Col(0x8a3a2a), [cx, cy - 26, cx - 5, cy, cx + 5, cy])
        c.poly(Col(0x8a6a3a), [cx, cy + 26, cx - 5, cy, cx + 5, cy])
        c.text("N", cx, cy - 30, 11, Col(0x5a3a1a), 0, FONTB)
        // routes from where you lie
        let here = chartPos(sea.at)
        c.dash(6, 6, T * 8)
        for i in PORTS.indices where i != sea.at {
            let p = chartPos(i)
            c.seg(here.0, here.1, p.0, p.1, i == sea.pick ? 2.4 : 1.2, i == sea.pick ? Col(0x8a3a2a) : Col(0x5a3a1a, 0.5))
        }
        c.noDash()
        for i in PORTS.indices {
            let p = chartPos(i)
            c.ell(p.0, p.1 + 3, 30, 15, Col(0xcdb078))
            c.ell(p.0, p.1, 22, 11, Col(0x7a9a4a))
            c.ell(p.0 - 5, p.1 - 3, 9, 5, Col(0x5a7a3a))
            if i == sea.pick { c.circStroke(p.0, p.1, 36 + sin(T * 5) * 2, 2.5, Col(0x8a3a2a)) }
            c.text(PORTS[i].name, p.0, p.1 + 32, 13, Col(0x3a2412), 0, FONTB)
            if i == sea.at {
                // your ship lying off it
                let bx = p.0 + 30, by = p.1 - 14 + sin(T * 2) * 1.5
                c.poly(Col(0x6b4423), [bx - 10, by, bx + 12, by, bx + 8, by + 5, bx - 8, by + 5])
                c.R(bx - 0.6, by - 14, 1.2, 14, Col(0x3a2412))
                c.poly(Col(0xf4ead6), [bx + 1, by - 13, bx + 10, by - 3, bx + 1, by - 3])
            }
        }
        c.text(cargoText(), mx + 16, my + 22, 12.5, Col(0x3a2412), -1, FONTB)
        if sea.at == 0 { seaBtn(c, "ashore", "ASHORE", mx + 14, my + mh - 54, 120, 40) }
        if sea.pick >= 0 {
            let p = PORTS[sea.pick]
            let risk = max(p.risk, PORTS[sea.at].risk)
            let cw = 250.0, ch = 92.0
            let x = W / 2 - cw / 2, y = my + mh - ch - 12
            c.RR(x, y, cw, ch, 12, Col(0x1a120a, 0.92))
            c.RRStroke(x, y, cw, ch, 12, 1.5, GOLD2)
            c.text(p.name, x + 14, y + 24, 16, GOLD, -1, FONTB)
            let d = tripDays(sea.at, sea.pick)
            c.text(String(d) + " days  ·  " + riskWord(risk), x + 14, y + 44, 12.5, risk < 0.4 ? Col(0xb8f0a0) : (risk < 0.7 ? Col(0xffe08a) : Col(0xffb0a0)), -1)
            let v = sea.pick == 0 ? 0 : cargoValue(sea.pick)
            c.text(sea.pick == 0 ? "Home" : (v > 0 ? "Your cargo sells for " + String(v) : "No cargo to sell"), x + 14, y + 62, 12.5, CREAM, -1)
            seaBtn(c, "sail", "SAIL", x + cw - 96, y + ch - 46, 84, 36)
        } else {
            c.text("Tap an island to plot a course", W / 2, my + mh - 20, 13, Col(0x5a3a1a), 0)
        }
    }

    func drawPort(_ c: Canvas, _ L: Double) {
        drawWater(c, L, false)
        let y0 = sy(0)
        let k = camS
        // the town on its quay
        let qx = W * 0.5
        for i in 0..<7 {
            let fi = Double(i)
            let hx = qx + 30 + fi * 62 * k
            let hh = (46 + hashN(fi + 20) * 40) * k
            let hw = 52 * k
            c.R(hx, y0 - 14 * k - hh, hw, hh, dn(0x1a1a22, i % 2 == 0 ? 0xd8c8a0 : 0xc8b890, L))
            c.poly(dn(0x241410, 0xa8482a, L), [hx - 4 * k, y0 - 14 * k - hh, hx + hw + 4 * k, y0 - 14 * k - hh, hx + hw / 2, y0 - 14 * k - hh - 20 * k])
            for wy in 0..<2 {
                for wxi in 0..<2 {
                    c.R(hx + (10 + Double(wxi) * 22) * k, y0 - 14 * k - hh + (10 + Double(wy) * 22) * k, 9 * k, 11 * k, L < 0.5 ? Col(0xffcc66) : Col(0x3a4a5a))
                }
            }
        }
        c.R(qx - 10, y0 - 14 * k, W - qx + 20, 14 * k + 4, dn(0x14100c, 0x8a7a66, L))
        for i in 0..<10 { c.R(qx + Double(i) * 44 * k, y0 - 2, 5 * k, 30 * k, dn(0x0a0806, 0x4a3420, L)) }
        drawMyShip(c, camX - 60, 0.85, L)
        drawWater(c, L, true)
        // fireworks to welcome you in
        if sea.portT < 9 {
            let cols: [UInt32] = [0xffd24a, 0xff6a5a, 0x7ad8ff, 0xb8ff7a, 0xff9ae0]
            c.blend(.plusLighter)
            for f in 0..<3 {
                let ff = Double(f)
                let cyc = 2.4 + ff * 0.5
                let ph = (sea.portT + ff * 0.9).truncatingRemainder(dividingBy: cyc)
                let seed = floor((sea.portT + ff * 0.9) / cyc) * 5 + ff
                let X = W * (0.25 + hashN(seed) * 0.6), Y = H * (0.16 + hashN(seed + 1) * 0.16)
                if ph > 0.5 {
                    let e = min(1, (ph - 0.5) / 1.6)
                    let r = (8 + 54 * (1 - pow(1 - e, 3))) * k
                    let col = Col(cols[Int(hashN(seed + 2) * 5) % 5])
                    for q in 0..<18 {
                        let a = Double(q) / 18 * 2 * PI
                        c.circ(X + cos(a) * r, Y + sin(a) * r + e * e * 18, 1.6 * (1 - e * 0.5), col.alpha(1 - e))
                    }
                }
            }
            c.blend(.normal)
        }
        // what the cargo fetched
        let rows = max(1, sea.sold.count)
        let pw = 290.0, ph2 = 126 + Double(rows) * 20
        let x = max(12.0, safeL) + 4, y = 46.0
        c.RR(x, y, pw, ph2, 12, Col(0x1a120a, 0.9))
        c.RRStroke(x, y, pw, ph2, 12, 1.5, GOLD2)
        c.text(PORTS[sea.at].name, x + 14, y + 24, 16, GOLD, -1, FONTB)
        if sea.sold.isEmpty {
            c.text("No cargo to sell. Your hut, mill, farm", x + 14, y + 46, 12, CREAM.alpha(0.85), -1)
            c.text("and smithy fill the hold at home.", x + 14, y + 62, 12, CREAM.alpha(0.85), -1)
        } else {
            for (i, row) in sea.sold.enumerated() {
                let ry = y + 46 + Double(i) * 20
                c.text(String(row.1) + " " + row.0, x + 14, ry, 12.5, CREAM, -1)
                c.text("+" + String(row.2), x + pw - 14, ry, 12.5, GOLD, 1, FONTB)
            }
            c.text("Sold for " + String(sea.soldTotal) + " coins", x + 14, y + 50 + Double(rows) * 20, 13, GOLD, -1, FONTB)
        }
        seaBtn(c, "chart", "CHART", x + 12, y + ph2 - 46, 110, 36)
        if mates < 10 && coins >= 40 { seaBtn(c, "hand", "HIRE  40", x + 134, y + ph2 - 46, 130, 36) }
    }

    func drawOpenSea(_ c: Canvas, _ L: Double) {
        let k = camS
        let y0 = sy(0)
        c.save()
        if shake > 0 { c.translate(rnd(-shake, shake), rnd(-shake, shake)) }
        drawWater(c, L, false)
        let close = mode == .board || mode == .duel
        let mineX: Double = mode == .battle ? camX + sea.myX : (close ? camX - 78 : camX - 60)
        let foeX: Double = mode == .battle ? camX + sea.foeX : (close ? camX + 78 : camX + 200)
        let foeOn = mode != .voyage || sea.sighted
        let sc: Double = mode == .battle ? 0.6 : 0.85
        if foeOn { drawFoeShip(c, foeX, sc, L) }
        drawMyShip(c, mineX, sc, L)
        if mode == .voyage && !sea.sighted {
            // spray off the bow as she runs
            for q in 0..<6 {
                let fq = Double(q)
                let u = (T * 1.4 + fq / 6).truncatingRemainder(dividingBy: 1)
                c.circ(sx(mineX) + (78 + u * 14) * k * sc, y0 - (2 + sin(u * PI) * 9) * k, (1.2 + u) * k, Col(0xf0faff, 0.7 * (1 - u)))
            }
        }
        if mode == .battle {
            for b in sea.balls {
                let X = sx(camX + b.x), Y = sy(b.y)
                c.circ(X - b.vx * 0.02 * k, Y - b.vy * 0.02 * k, 2 * k, Col(0x202020, 0.4))
                c.circ(X, Y, 2.8 * k, Col(0x101010))
            }
            if sea.aiming {
                // where the shot will fly
                let th = (15 + sea.aim * 45) * PI / 180
                let vx = cos(th) * 260, vy0 = -sin(th) * 260
                for q in 1..<9 {
                    let tt = Double(q) * 0.11
                    let bx = sea.myX + 30 + vx * tt
                    let by = -16 + vy0 * tt + 110 * tt * tt
                    c.circ(sx(camX + bx), sy(by), 1.8 * k, Col(0xffffff, 0.75 - Double(q) * 0.07))
                }
            }
            // smoke at the guns just after a broadside
            if sea.reload > 1.5 {
                let e = (2.2 - sea.reload) / 0.7
                for q in 0..<5 {
                    let fq = Double(q)
                    c.circ(sx(mineX) + (20 + fq * 10 + e * 20) * k, y0 - (14 + e * 10) * k, (5 + e * 8) * k, Col(0xe8e4dc, 0.5 * (1 - e)))
                }
            }
        }
        if close {
            let deck = y0 - 17 * k * sc
            if mode == .board {
                let line = W / 2 + (sea.push - 0.5) * 150 * k
                let mineN = min(8, max(1, mates)), foeN = min(8, max(1, sea.foeCrew))
                for i in 0..<mineN {
                    let fi = Double(i)
                    seaMan(c, line - (10 + fi * 13) * k, deck + (i % 2 == 0 ? 0 : 2 * k), 0.95 * k, 1, Col(i % 2 == 0 ? 0x2c5f7a : 0x8b2f2f), false, 0.5 + 0.5 * sin(T * 11 + fi * 1.7), sea.tapT > 0 && i < 3 ? 0.6 : 0)
                }
                for i in 0..<foeN {
                    let fi = Double(i)
                    seaMan(c, line + (10 + fi * 13) * k, deck + (i % 2 == 0 ? 0 : 2 * k), 0.95 * k, -1, Col(0x2a2622), false, 0.5 + 0.5 * sin(T * 9 + fi * 2.3), 0)
                }
                if sea.tapT > 0 {
                    for q in 0..<5 {
                        let a = Double(q) / 5 * 2 * PI + T
                        c.seg(line, deck - 18 * k, line + cos(a) * 12 * k, deck - 18 * k + sin(a) * 12 * k, 1.4, Col(0xfff0b0, sea.tapT / 0.15))
                    }
                }
            } else {
                let lm = sea.hitFoe > 0 ? sin(sea.hitFoe / 0.4 * PI) : 0
                let lf = sea.hitMe > 0 ? sin(sea.hitMe / 0.4 * PI) : 0
                seaMan(c, W / 2 - 20 * k, deck, 1.7 * k, 1, Col(0x1f4a9c), true, 0.5 + 0.5 * sin(T * 6), lm)
                seaMan(c, W / 2 + 20 * k, deck, 1.7 * k, -1, Col(0x5a1a1a), true, 0.5 + 0.5 * sin(T * 5 + 2), lf)
                if sea.hitFoe > 0 || sea.hitMe > 0 {
                    c.circ(W / 2 + (sea.hitFoe > 0 ? 14 : -14) * k, deck - 34 * k, 6 * k, Col(0xfff0b0, 0.8))
                }
            }
        }
        drawWater(c, L, true)
        if mode == .battle {
            for s in sea.splashes {
                let X = sx(camX + s.x)
                let e = s.t / 0.9
                if s.hit {
                    c.glow(X, y0 - 14 * k, (16 + e * 26) * k, Col(0xff9a3a, 0.8 * (1 - e)), Col(0xff9a3a, 0))
                    for q in 0..<6 {
                        let a = -PI * (0.15 + Double(q) * 0.14)
                        c.R(X + cos(a) * e * 34 * k, y0 - 14 * k + sin(a) * e * 34 * k + e * e * 20 * k, 3 * k, 1.6 * k, Col(0x3a2412, 1 - e))
                    }
                } else {
                    c.R(X - 2 * k, y0 - sin(e * PI) * 30 * k, 4 * k, sin(e * PI) * 30 * k + 2, Col(0xf0faff, 0.8 * (1 - e)))
                    c.ellStroke(X, y0 + 2, (6 + e * 18) * k, (1.5 + e * 3) * k, 1.2, Col(0xf0faff, 0.7 * (1 - e)))
                }
            }
        }
        c.restore()

        // ---------- what sits on top, per stage
        if mode == .voyage {
            let bw = min(360.0, W * 0.44), bx = W / 2 - bw / 2, by = 48.0
            c.RR(bx - 10, by - 8, bw + 20, 30, 15, Col(0x08121c, 0.55))
            c.RR(bx, by + 4, bw, 6, 3, Col(0x000000, 0.4))
            c.RR(bx, by + 4, max(6, bw * clampD(sea.prog, 0, 1)), 6, 3, GOLD)
            let sxp = bx + bw * clampD(sea.prog, 0, 1)
            c.poly(CREAM, [sxp - 7, by + 2, sxp + 8, by + 2, sxp + 5, by + 6, sxp - 5, by + 6])
            c.poly(CREAM, [sxp, by - 6, sxp + 6, by + 1, sxp, by + 1])
            c.text(PORTS[sea.dest].name, bx + bw, by + 34, 11.5, CREAM.alpha(0.85), 1, FONTB)
            c.text(PORTS[sea.at].name, bx, by + 34, 11.5, CREAM.alpha(0.6), -1)
            if sea.sighted {
                let cw = 300.0, ch = 132.0
                let x = W / 2 - cw / 2, y = H * 0.5 - ch / 2 + 20
                c.RR(x, y, cw, ch, 14, Col(0x2a0806, 0.9))
                c.RRStroke(x, y, cw, ch, 14, 1.5, Col(0xff6a4a, 0.8))
                c.text("PIRATES", W / 2, y + 28, 18, Col(0xffd0c0), 0, FONTB)
                let gOK = myGuns >= sea.foeGuns, cOK = mates >= sea.foeCrew
                c.text("Guns: yours " + String(myGuns) + "  ·  theirs " + String(sea.foeGuns), W / 2, y + 50, 13, gOK ? Col(0xb8f0a0) : Col(0xffb0a0), 0, FONTB)
                c.text("Crew: yours " + String(mates) + "  ·  theirs " + String(sea.foeCrew), W / 2, y + 70, 13, cOK ? Col(0xb8f0a0) : Col(0xffb0a0), 0, FONTB)
                seaBtn(c, "fight", "FIGHT", x + 16, y + ch - 46, 120, 36)
                seaBtn(c, "run", "RUN  " + String(Int(runChance * 100)) + "%", x + cw - 146, y + ch - 46, 130, 36)
            }
        }
        if mode == .battle || mode == .board || mode == .duel {
            // their hull, top right under the day
            let right = W - max(12.0, safeR)
            c.RR(right - 150, 38, 150, 24, 12, Col(0x2a0806, 0.7))
            c.text("THEIRS", right - 140, 54.5, 11, Col(0xffd0c0), -1, FONTB)
            c.RR(right - 82, 45, 72, 10, 5, Col(0x000000, 0.4))
            let f = clampD(sea.foeHull / max(1, sea.foeMax), 0, 1)
            if f > 0 { c.RR(right - 82, 45, max(10, 72 * f), 10, 5, Col(0xe86a4a)) }
        }
        if mode == .battle {
            drawPad(c)
            let x = btnX, y = btnY, r = 46.0
            c.circ(x, y + 3, r + 1, Col(0x000000, 0.28))
            if let wd = Art.shared.image("ring_blank") {
                c.drawImage(wd, x - r, y - r, r * 2, r * 2)
            } else {
                c.circ(x, y, r, Col(0x2a1608, 0.9))
            }
            c.save()
            c.translate(x, y)
            c.scale(1.5, 1.5)
            drawIcon(c, "cannon")
            c.restore()
            c.circStroke(x, y, r + 5, 4.5, Col(0x050c14, 0.6))
            c.roundCaps(true)
            if sea.reload > 0 {
                c.arcStroke(x, y, r + 5, -PI / 2, -PI / 2 + 2 * PI * (1 - sea.reload / 2.2), 4.5, Col(0x9ab0c0))
            } else if sea.aiming {
                c.arcStroke(x, y, r + 5, -PI / 2, -PI / 2 + 2 * PI * max(0.02, sea.aim), 4.5, GOLD)
            } else {
                c.arcStroke(x, y, r + 5, -PI / 2, PI * 1.5, 4.5, Col(0x6ac86a, 0.8))
            }
            c.roundCaps(false)
            if canBoard { seaBtn(c, "board", "BOARD", W / 2 - 70, H - max(10.0, safeB) - 50, 140, 42) }
        }
        if mode == .board {
            let bw = min(340.0, W * 0.44), bx = W / 2 - bw / 2, by = H - max(10.0, safeB) - 40
            c.RR(bx, by, bw, 16, 8, Col(0x2a0806, 0.85))
            c.RR(bx, by, max(16, bw * clampD(sea.push, 0, 1)), 16, 8, Col(0x2c7fb0))
            c.RRStroke(bx, by, bw, 16, 8, 1.5, GOLD2)
            c.textS("TAP!  TAP!  TAP!", W / 2, by - 12, 16 + sin(T * 12) * 1.5, GOLD, 0, FONTB)
        }
        if mode == .duel {
            let bw = min(360.0, W * 0.46), bx = W / 2 - bw / 2, by = H - max(10.0, safeB) - 44
            c.RR(bx, by, bw, 20, 10, Col(0x1a120a, 0.9))
            c.RR(bx + bw * (sea.zoneC - sea.zoneW / 2), by, bw * sea.zoneW, 20, 6, Col(0x4ab04a))
            c.RRStroke(bx, by, bw, 20, 10, 1.5, GOLD2)
            let mxp = bx + bw * sea.duelPos
            c.R(mxp - 2, by - 5, 4, 30, WHITE)
            c.poly(WHITE, [mxp - 7, by - 6, mxp + 7, by - 6, mxp, by + 1])
            for i in 0..<3 {
                c.circ(W / 2 - 60 - Double(i) * 16, by - 22, 5.5, i < sea.duelMe ? Col(0x4a9ae0) : Col(0x000000, 0.4))
                c.circ(W / 2 + 60 + Double(i) * 16, by - 22, 5.5, i < sea.duelFoe ? Col(0xe05a4a) : Col(0x000000, 0.4))
            }
            c.textS("YOU", W / 2 - 60 - 16, by - 34, 11, CREAM, 0, FONTB)
            c.textS("CAPTAIN", W / 2 + 60 + 16, by - 34, 11, CREAM, 0, FONTB)
        }
    }

    func drawSea(_ c: Canvas, _ L: Double) {
        sea.btns = []
        switch mode {
        case .chart: drawChart(c)
        case .port: drawPort(c, L)
        default: drawOpenSea(c, L)
        }
        drawSeaHUD(c)
    }

    /// Set pieces for the screenshot run.
    func seaDemo(_ name: String) {
        done.insert("boat1"); done.insert("boat2"); done.insert("boat3")
        for i in 1...6 { done.insert("mate" + String(i)) }
        recount()
        coins = 120
        tod = 0.42
        goods = ["salt fish": 8, "timber": 5, "grain": 4]
        sea.at = 0
        sea.dest = 2
        sea.hull = hullMax
        sea.tripRisk = 0.55
        sea.foeGuns = 5; sea.foeMax = 10; sea.foeHull = 6; sea.foeCrew = 7
        logT = 0
        switch name {
        case "seachart":
            mode = .chart
            sea.pick = 2
        case "seavoyage":
            mode = .voyage
            sea.prog = 0.45
            sea.sighted = true
        case "seabattle":
            startBattle()
            logT = 0
            sea.aiming = true
            sea.aimT = 0.7
            sea.balls = [Ball(x: 40, y: -90, vx: -120, vy: 30, mine: false)]
            sea.splashes = [Splash(x: 150, t: 0.3, hit: true, onMe: false)]
        case "seaboard":
            mode = .board
            sea.push = 0.6
            sea.frozen = true
        case "seaduel":
            startDuel()
            logT = 0
            sea.duelIdle = -999
        default:
            sea.at = 2
            sea.sold = [("salt fish", 8, 72), ("timber", 5, 15), ("grain", 4, 36)]
            sea.soldTotal = 123
            sea.portT = 1.2
            mode = .port
        }
        bannerT = 0
    }
}
