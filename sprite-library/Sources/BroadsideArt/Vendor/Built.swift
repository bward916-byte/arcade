// Vendored from broadside-native @ 6966c55: apps/broadside-native/Sources/Built.swift
import CoreGraphics
import Foundation

// What you pay for and what moves: the eight buildings at three levels each, boats, beach finds, the dog,
// the fishing line, night lights, and the controls and HUD.

extension Game {
    func stoneRect(_ c: Canvas, _ x: Double, _ y: Double, _ w: Double, _ h: Double) {
        let k = camS
        c.linear(x, y, w, h, x, 0, x + w, 0, [(0, lc(0xb4ad9c)), (1, lc(0x6f6a5e))])
        let rh = 5 * k
        var r = 1.0
        while r * rh < h {
            c.R(x, y + r * rh, w, max(0.6, 0.5 * k), Col(0x000000, 0.2))
            r += 1
        }
    }
    func flameAt(_ c: Canvas, _ X: Double, _ Y: Double, _ sz: Double) {
        for i in 0..<4 {
            let fi = Double(i)
            let a = (T * 1.6 + fi * 0.27).truncatingRemainder(dividingBy: 1)
            c.ell(X + sin(T * 6 + fi) * sz * 0.25, Y - a * sz * 2.2, sz * (0.8 - a * 0.5), sz * (1.3 - a * 0.7), rgba(255, 130 + fi * 25, 40, 0.85 * (1 - a)))
        }
    }
    func drawBurnt(_ c: Canvas, _ wx: Double) {
        if !vis(wx, 60) { return }
        let k = camS
        let X = sx(wx), Y = sy(ground(wx))
        // firelight on the ground around it
        c.save()
        c.translate(X, Y)
        c.scale(1, 0.3)
        c.glow(0, 0, 70 * k, Col(0xff7a30, 0.35 + 0.08 * sin(T * 9)), Col(0xff7a30, 0))
        c.restore()
        // a tall column of smoke leaning with the wind
        for i in 0..<8 {
            let fi = Double(i)
            let a = (T * 0.18 + fi / 8).truncatingRemainder(dividingBy: 1)
            c.circ(X + a * 46 * k + sin(T * 0.6 + fi) * 4 * k, Y - (24 + a * 120) * k, (8 + a * 22) * k, Col(0x221e1c, 0.32 * (1 - a) * min(1, a * 5)))
        }
        c.R(X - 22 * k, Y - 10 * k, 44 * k, 10 * k, Col(0x1a1410))
        c.poly(Col(0x1a1410), [X - 22 * k, Y - 10 * k, X - 16 * k, Y - 26 * k, X - 10 * k, Y - 10 * k])
        c.poly(Col(0x1a1410), [X + 6 * k, Y - 10 * k, X + 14 * k, Y - 22 * k, X + 20 * k, Y - 10 * k])
        // charred beams with embers glowing in the cracks
        c.seg(X - 18 * k, Y - 10 * k, X + 4 * k, Y - 30 * k, 2.4 * k, Col(0x14100c))
        c.seg(X + 16 * k, Y - 8 * k, X - 2 * k, Y - 22 * k, 2 * k, Col(0x14100c))
        for e in 0..<7 {
            let fe = Double(e)
            let ex = X + (hashN(wx + fe) - 0.5) * 40 * k, ey = Y - (2 + hashN(wx + fe * 3) * 8) * k
            c.R(ex, ey, 3 * k, 0.8 * k, Col(0xff8a30, 0.5 + 0.5 * sin(T * 4 + fe * 2)))
        }
        // sparks lifting off
        for e in 0..<6 {
            let fe = Double(e)
            let a = (T * 0.7 + fe / 6).truncatingRemainder(dividingBy: 1)
            c.circ(X + (fe - 2.5) * 5 * k + sin(T * 3 + fe) * 6 * k * a, Y - (8 + a * 60) * k, 0.9 * k, Col(0xffc060, 1 - a))
        }
        for i in 0..<5 {
            let fi = Double(i)
            let a = (T * 1.4 + fi * 0.37).truncatingRemainder(dividingBy: 1)
            c.ell(X + (fi - 2) * 7 * k + sin(T * 5 + fi) * 2 * k, Y - (6 + a * 26) * k, (5 - a * 3) * k, (9 - a * 5) * k, rgba(255, 120 + fi * 20, 30, 0.8 * (1 - a)))
        }
        for i in 0..<4 {
            let fi = Double(i)
            let a = (T * 0.4 + fi * 0.25).truncatingRemainder(dividingBy: 1)
            c.circ(X + a * 20 * k, Y - (30 + a * 50) * k, (6 + a * 12) * k, Col(0x2a2622, 0.4 * (1 - a)))
        }
    }
    func drawStake(_ c: Canvas, _ wx: Double) {
        if !vis(wx, 20) { return }
        let k = camS
        let X = sx(wx), Y = sy(groundLand(wx))
        c.R(X - 1 * k, Y - 12 * k, 2 * k, 12 * k, Col(0x5a3c1e, 0.75))
        c.R(X - 6 * k, Y - 14 * k, 12 * k, 5 * k, Col(0xd8b86a, 0.75))
    }
    func drawSloop(_ c: Canvas, _ wx: Double, _ sc: Double) {
        if !vis(wx, 90) { return }
        c.save()
        c.translate(sx(wx), sy(wave(wx)))
        c.rotate(cos(wx * 0.02 + T * 1.2) * 0.04)
        c.scale(-camS * sc, camS * sc)
        c.pathFill(lc(0x7a5230)) { p in
            p.move(to: CGPoint(x: -34, y: -10))
            p.addQuadCurve(to: CGPoint(x: 36, y: -12), control: CGPoint(x: 0, y: -13))
            p.addLine(to: CGPoint(x: 24, y: 6))
            p.addLine(to: CGPoint(x: -24, y: 6))
            p.closeSubpath()
        }
        c.R(-32, -10.5, 66, 1.6, Col(0x000000, 0.25))
        c.R(-1.2, -62, 2.4, 52, lc(0x3a2512))
        c.poly(lc(0xeadfc4), [2, -60, 30, -14, 2, -14])
        c.poly(lc(0xd8ccae), [-2, -56, -22, -14, -2, -14])
        c.restore()
    }

    // ---------- the buildings you pay for
    func drawBuildings(_ c: Canvas, _ L: Double) {
        let k = camS
        for id in bldOrder {
            guard let b = bld[id] else { continue }
            if dmg.contains(id) {
                drawBurnt(c, b.x)
            } else if !done.contains(id), let u = upgs.first(where: { $0.id == id }), req(u) {
                drawStake(c, b.x)
            }
        }
        // fisher's hut: drying racks, then barrels and a chimney, then a smokehouse
        if done.contains("hut") {
            let lv = lvl("hut"), fl = Double(lv)
            var st = HouseStyle(wall: lv > 2 ? "plaster" : "wood", roof: lv > 2 ? "tile" : (lv > 1 ? "wood" : "thatch"), rh: 13 + fl, wins: [(12, -18)])
            if lv > 1 { st.wins = [(13, -18), (-13, -18)]; st.chimney = true }
            if lv > 2 { st.wins.append((0, -36)) }
            drawHouse(c, 520, 46 + fl * 4, 24 + fl * 7, st, L)
            for r in 0..<lv {
                let wx = 568 + Double(r) * 27
                if !vis(wx, 30) { continue }
                let X = sx(wx), Y = sy(ground(wx))
                c.seg(X - 12 * k, Y, X - 12 * k, Y - 22 * k, 1.5 * k, lc(0x5a3a1e))
                c.seg(X + 12 * k, Y, X + 12 * k, Y - 22 * k, 1.5 * k, lc(0x5a3a1e))
                c.seg(X - 13 * k, Y - 21 * k, X + 13 * k, Y - 21 * k, 1.5 * k, lc(0x5a3a1e))
                for i in 0..<5 {
                    let fx: Double = X - 9 * k + Double(i) * 4.5 * k
                    c.ell(fx, Y - 16 * k + sin(T * 1.5 + Double(i + r)) * 0.4 * k, 1.3 * k, 4 * k, lc(0x9fb8c8))
                }
            }
            if lv > 1 {
                drawBarrel(c, 486, ground(486) + 3, 4.5, L)
                drawBarrel(c, 477, ground(477) + 3, 4, L)
            }
            if lv > 2 && vis(462, 30) {
                let X = sx(462), Y = sy(ground(462))
                stoneRect(c, X - 9 * k, Y - 22 * k, 18 * k, 22 * k)
                c.poly(lc(0x5a3a1e), [X - 12 * k, Y - 22 * k, X, Y - 33 * k, X + 12 * k, Y - 22 * k])
                c.R(X - 3 * k, Y - 11 * k, 6 * k, 11 * k, Col(0x1a120a))
                for i in 0..<3 {
                    let a = (T * 0.35 + Double(i) * 0.33).truncatingRemainder(dividingBy: 1)
                    c.circ(X + a * 8 * k, Y - (34 + a * 26) * k, (3 + a * 6) * k, Col(0xd8d4cc, 0.35 * (1 - a)))
                }
            }
        }
        // sawmill: a turning blade, log piles, then stone walls and a crane
        if done.contains("mill") {
            let lv = lvl("mill"), fl = Double(lv)
            var st = HouseStyle(wall: lv > 2 ? "stone" : "wood", roof: lv > 2 ? "tile" : "wood", rh: 16 + fl, wins: [(-22, -26)])
            if lv > 1 { st.wins.append((12, -26)) }
            st.chimney = lv > 2
            drawHouse(c, 2745, 72 + fl * 2, 34 + fl * 7, st, L)
            for pl in 0..<lv {
                let wx = 2800 + Double(pl) * 30
                if !vis(wx, 30) { continue }
                let X = sx(wx), Y = sy(ground(wx))
                let rows = 2 + min(2, pl + 1)
                for r in 0..<rows {
                    for i in 0..<(rows - r) {
                        let off: Double = Double(i) * 9 + Double(r) * 4.5 - Double(rows - 1) * 4.5
                        let cx: Double = X + off * k
                        let cy: Double = Y - (4 + Double(r) * 7.5) * k
                        c.circ(cx, cy, 4.4 * k, lc(0x7a5632))
                        c.circStroke(cx, cy, 4.4 * k, 0.8, Col(0x2a180c))
                        c.circ(cx, cy, 1.6 * k, lc(0xb08a58))
                    }
                }
            }
            if vis(2700, 40) {
                let R = 8 + fl * 3.5
                c.save()
                c.translate(sx(2700), sy(ground(2745)) - (18 + fl * 4) * k)
                c.scale(k, k)
                c.R(-2, 0, 4, 18 + fl * 4, lc(0x5a3a1e))
                c.rotate(T * (1.4 + fl * 0.3))
                c.circStroke(0, 0, R, 1.6, lc(0xa8b0b4))
                let teeth = 8 + lv * 2
                for i in 0..<teeth {
                    let a = Double(i) * 2 * PI / Double(teeth)
                    c.seg(cos(a) * R, sin(a) * R, cos(a + 0.25) * (R + 3), sin(a + 0.25) * (R + 3), 1.4, lc(0xa8b0b4))
                }
                c.circ(0, 0, 2, lc(0x4a4e54))
                c.restore()
            }
            if lv > 2 && vis(2668, 40) {
                let X = sx(2668), Y = sy(ground(2668))
                c.seg(X, Y, X, Y - 50 * k, 2.5 * k, lc(0x5a3a1e))
                c.seg(X - 3 * k, Y - 46 * k, X + 26 * k, Y - 56 * k, 2.5 * k, lc(0x5a3a1e))
                c.seg(X, Y - 30 * k, X + 12 * k, Y - 51 * k, 2.5 * k, lc(0x5a3a1e))
                let sw = sin(T * 1.3) * 2 * k
                c.seg(X + 26 * k, Y - 56 * k, X + 26 * k + sw, Y - 24 * k, 0.8 * k, Col(0x222222))
                c.ell(X + 26 * k + sw, Y - 21 * k, 7 * k, 3.4 * k, lc(0x7a5632))
            }
        }
        // farm: crops that ripen, then haystacks, then a silo
        if done.contains("farm") {
            let lv = lvl("farm"), fl = Double(lv)
            var st = HouseStyle(wall: lv > 2 ? "stone" : "plaster", roof: lv > 2 ? "tile" : (lv > 1 ? "wood" : "thatch"), rh: 15 + fl, wins: [(-14, -22)], chimney: true)
            if lv > 1 { st.wins.append((12, -22)) }
            drawHouse(c, 2850, 56 + fl * 2, 28 + fl * 7, st, L)
            for r in 0..<14 {
                let wx = 2900 + Double(r) * 13
                if !vis(wx, 20) { continue }
                let X = sx(wx), Y = sy(ground(wx)), hh = (10 + fl * 4) * k
                c.ell(X, Y + 1 * k, 7 * k, 1.6 * k, Col(0x5a3c1e, 0.5))
                let ripe = min(1.0, (fl - 1) * 0.45 + 0.25 + 0.25 * sin(Double(r)))
                let col = Col.mix(lc(0x5a8a2a), lc(0xd8b83a), ripe)
                for j in -1...1 {
                    let fj = Double(j)
                    let sway = sin(T * 1.4 + wx * 0.1 + fj) * 1.2 * k
                    c.seg(X + fj * 3 * k, Y, X + fj * 3.6 * k + sway, Y - hh, 1.4 * k, col)
                    if lv > 1 { c.ell(X + fj * 3.6 * k + sway, Y - hh, 1.3 * k, 2.6 * k, col) }
                }
            }
            var fx = 2895.0
            while fx <= 3085 {
                if vis(fx, 30) {
                    let X = sx(fx), Y = sy(ground(fx))
                    c.R(X - 1 * k, Y - 11 * k, 2 * k, 11 * k, lc(0x5a3a1e))
                    if fx < 3085 { c.seg(X, Y - 8 * k, sx(fx + 24), sy(ground(fx + 24)) - 8 * k, 1.2 * k, lc(0x5a3a1e)) }
                }
                fx += 24
            }
            for i in 0..<(lv - 1) {
                let wx = 2808 - Double(i) * 20
                if !vis(wx, 20) { continue }
                let X = sx(wx), Y = sy(ground(wx))
                c.pathFill(lc(0xe8cc6a)) { p in
                    p.move(to: CGPoint(x: X - 9 * k, y: Y))
                    p.addQuadCurve(to: CGPoint(x: X, y: Y - 19 * k), control: CGPoint(x: X - 9 * k, y: Y - 17 * k))
                    p.addQuadCurve(to: CGPoint(x: X + 9 * k, y: Y), control: CGPoint(x: X + 9 * k, y: Y - 17 * k))
                    p.closeSubpath()
                }
            }
            if lv > 2 && vis(2888, 30) {
                let X = sx(2888), Y = sy(ground(2888))
                stoneRect(c, X - 8 * k, Y - 44 * k, 16 * k, 44 * k)
                c.poly(lc(0x9a4a32), [X - 10 * k, Y - 44 * k, X, Y - 58 * k, X + 10 * k, Y - 44 * k])
                c.R(X - 2.5 * k, Y - 9 * k, 5 * k, 9 * k, Col(0x1a120a))
            }
            if vis(3010, 30) {
                let X = sx(3010), Y = sy(ground(3010))
                c.seg(X, Y, X, Y - 30 * k, 2 * k, lc(0x4a2e14))
                c.seg(X - 11 * k, Y - 23 * k, X + 11 * k, Y - 23 * k, 2 * k, lc(0x4a2e14))
                c.R(X - 6 * k, Y - 25 * k, 12 * k, 12 * k, lc(0x8a3a2a))
                c.circ(X, Y - 30 * k, 3.6 * k, lc(0xd4b04a))
                c.poly(lc(0x5a4028), [X - 6 * k, Y - 32 * k, X, Y - 39 * k, X + 6 * k, Y - 32 * k])
            }
        }
        // smithy: forge glow, then a weapon rack, then stacked cannon
        if done.contains("smithy") {
            let lv = lvl("smithy"), fl = Double(lv)
            var st = HouseStyle(wall: "stone", roof: "tile", rh: 14 + fl, wins: [(16, -22)], chimney: true)
            if lv > 1 { st.wins.append((-16, -22)) }
            drawHouse(c, 3130, 58 + fl * 2, 30 + fl * 7, st, L)
            if vis(3085, 60) {
                let X = sx(3085), Y = sy(ground(3085))
                for a2 in 0..<(lv > 2 ? 2 : 1) {
                    let AX: Double = X - Double(a2) * 18 * k
                    c.poly(lc(0x3a3a40), [AX - 9 * k, Y - 12 * k, AX + 8 * k, Y - 12 * k, AX + 4 * k, Y - 8 * k, AX + 3 * k, Y, AX - 4 * k, Y, AX - 3 * k, Y - 8 * k])
                }
                for i in 0..<5 {
                    let fi = Double(i)
                    let a = (T * 0.9 + fi * 0.2).truncatingRemainder(dividingBy: 1)
                    c.R(X + sin(fi * 3 + T * 3) * 8 * k, Y - (12 + a * 22) * k, 1.4 * k, 1.4 * k, rgba(255, 160 + fi * 15, 60, 1 - a))
                }
                let gx = sx(3130), gy = sy(ground(3130)) - 14 * k
                c.glow(gx, gy, (20 + fl * 8) * k, Col(0xff8c28, 0.3 + fl * 0.07 + 0.15 * sin(T * 7)), Col(0xff8c28, 0))
            }
            if lv > 1 && vis(3174, 30) {
                let X = sx(3174), Y = sy(ground(3174))
                c.seg(X - 10 * k, Y, X - 10 * k, Y - 20 * k, 1.6 * k, lc(0x5a3a1e))
                c.seg(X + 10 * k, Y, X + 10 * k, Y - 20 * k, 1.6 * k, lc(0x5a3a1e))
                c.seg(X - 11 * k, Y - 18 * k, X + 11 * k, Y - 18 * k, 1.6 * k, lc(0x5a3a1e))
                for i in 0..<4 {
                    let bx: Double = X - 7.5 * k + Double(i) * 5 * k
                    c.seg(bx, Y - 18 * k, bx, Y - 4 * k, 1.2 * k, lc(0xb0b8c0))
                    c.R(bx - 1.6 * k, Y - 16 * k, 3.2 * k, 1 * k, lc(0x8a6a20))
                }
            }
            if lv > 2 && vis(3196, 30) {
                let X = sx(3196), Y = sy(ground(3196))
                for r in 0..<2 {
                    for i in 0..<(2 - r) {
                        let off: Double = Double(i) * 7 + Double(r) * 3.5
                        c.R(X + (off - 10) * k, Y - (5 + Double(r) * 5) * k, 20 * k, 4.4 * k, lc(0x2e3038))
                        c.circ(X + (off + 10) * k, Y - (2.8 + Double(r) * 5) * k, 2.2 * k, Col(0x0a0a0e))
                    }
                }
            }
        }
        // watchtower: timber frame, taller, then stone
        if done.contains("tower") && vis(2275, 60) {
            let lv = lvl("tower")
            let X = sx(2275), Y = sy(ground(2275))
            var topY = Y
            if lv < 3 {
                let hgt = 78 + Double(lv - 1) * 26
                let n = 3 + (lv - 1)
                c.seg(X - 16 * k, Y, X - 10 * k, Y - hgt * k, 4 * k, lc(0x8a6238))
                c.seg(X + 16 * k, Y, X + 10 * k, Y - hgt * k, 4 * k, lc(0x8a6238))
                for i in 0..<n {
                    let f0 = Double(i) / Double(n), f1 = Double(i + 1) / Double(n)
                    let w0: Double = (16 - 6 * f0) * k
                    let w1: Double = (16 - 6 * f1) * k
                    let ya: Double = Y - hgt * f0 * k
                    let yb: Double = Y - hgt * f1 * k
                    c.seg(X - w0, ya, X + w1, yb, 2 * k, lc(0x4a2e14))
                    c.seg(X + w0, ya, X - w1, yb, 2 * k, lc(0x4a2e14))
                    c.seg(X - w1, yb, X + w1, yb, 2 * k, lc(0x4a2e14))
                }
                topY = Y - hgt * k
                c.R(X - 17 * k, topY - 3 * k, 34 * k, 4 * k, lc(0x8a6238))
                c.R(X - 17 * k, topY - 13 * k, 34 * k, 2 * k, lc(0x5a3a1e))
                for dx in [-16.0, -5, 5, 15] { c.R(X + dx * k, topY - 13 * k, 1.6 * k, 11 * k, lc(0x5a3a1e)) }
                c.poly(lc(0x5e4430), [X - 21 * k, topY - 26 * k, X, topY - 40 * k, X + 21 * k, topY - 26 * k])
                c.R(X - 15 * k, topY - 26 * k, 1.6 * k, 14 * k, lc(0x5a3a1e))
                c.R(X + 13.4 * k, topY - 26 * k, 1.6 * k, 14 * k, lc(0x5a3a1e))
                topY -= 40 * k
            } else {
                let hgt = 138.0
                stoneRect(c, X - 15 * k, Y - hgt * k, 30 * k, hgt * k)
                stoneRect(c, X - 19 * k, Y - (hgt + 4) * k, 38 * k, 5 * k)
                for m in 0..<5 { stoneRect(c, X - 19 * k + Double(m) * 8.4 * k, Y - (hgt + 11) * k, 4.6 * k, 7 * k) }
                for wy in [40.0, 78, 112] {
                    c.arch(X - 2.5 * k, Y - (wy + 2.5) * k, 5 * k, 10.5 * k, L < 0.5 ? Col(0xffcc66) : Col(0x141018))
                }
                c.arch(X - 4 * k, Y - 13 * k, 8 * k, 13 * k, Col(0x2a1a0e))
                topY = Y - (hgt + 11) * k
            }
            c.R(X - 0.8 * k, topY - 22 * k, 1.6 * k, 22 * k, lc(0x3a2512))
            c.poly(lc(0x1f4a9c), [X + 0.8 * k, topY - 22 * k, X + 16 * k, topY - 19 * k + sin(T * 5) * 2 * k, X + 0.8 * k, topY - 13 * k])
        }
        // gun battery: three guns, then gabions and a fourth, then a stone parapet and a fifth
        if done.contains("battery") && vis(2215, 120) {
            let lv = lvl("battery")
            let n = 3 + (lv - 1)
            let x0 = 2196 - Double(lv - 1) * 9
            if lv > 2 {
                let a = sx(x0 - 16), b = sx(x0 + Double(n) * 17 + 2), Y = sy(ground(2215))
                stoneRect(c, a, Y - 9 * k, b - a, 9 * k)
                for m in 0...n { stoneRect(c, sx(x0 - 14 + Double(m) * 17), Y - 15 * k, 8 * k, 6 * k) }
            }
            for i in 0..<n {
                let wx = x0 + Double(i) * 17
                let X = sx(wx), Y = sy(ground(wx))
                c.R(X - 6 * k, Y - 7 * k, 12 * k, 5 * k, lc(0x5a3a1e))
                c.circStroke(X - 3 * k, Y - 3 * k, 3.2 * k, 1.5 * k, lc(0x3a2512))
                c.save()
                c.translate(X, Y - 8 * k)
                c.rotate(PI + 0.25)
                c.R(-2 * k, -2.6 * k, 20 * k, 5.2 * k, lc(0x2e3038))
                c.R(16 * k, -3.2 * k, 2.4 * k, 6.4 * k, lc(0x1a1a1e))
                c.restore()
                if lv == 2 && i < n - 1 {
                    let GX = X + 8.5 * k
                    c.R(GX - 3.5 * k, Y - 11 * k, 7 * k, 11 * k, lc(0xa08a5a))
                    for q in 1..<4 { c.R(GX - 3.5 * k, Y - Double(q) * 2.8 * k, 7 * k, 0.7, Col(0x3c2814, 0.6)) }
                }
            }
            for i in 0..<(3 + lv * 2) {
                let r: Double = i > 3 ? 1 : 0
                let up: Double = 2.5 + r * 3.2 + (i > 6 ? 3.2 : 0)
                c.circ(sx(2262) + Double(i % 4) * 3.5 * k + r * 1.7 * k, sy(ground(2262)) - up * k, 2.2 * k, Col(0x1a1a1e))
            }
            if lv > 2 {
                let FX = sx(x0 - 24), FY = sy(ground(x0 - 24))
                c.R(FX, FY - 40 * k, 1.6 * k, 40 * k, lc(0x3a2512))
                c.poly(lc(0xb0171f), [FX + 1.6 * k, FY - 40 * k, FX + 18 * k, FY - 36 * k + sin(T * 5) * 2 * k, FX + 1.6 * k, FY - 30 * k])
            }
            if raiding && sin(T * 9) > 0.93 {
                c.circ(sx(x0 - 6) - 14 * k, sy(ground(x0 - 6)) - 12 * k, 8 * k, Col(0xffdc78, 0.9))
            }
        }
        // palisade: stakes, then taller with torches, then a stone wall and gate
        if done.contains("wall") && vis(3270, 90) {
            let lv = lvl("wall")
            if lv < 3 {
                var wx = 3238.0
                while wx <= 3304 {
                    let X = sx(wx), Y = sy(ground(wx))
                    let h: Double = (30 + Double(lv - 1) * 12 + Double(Int(wx * 7) % 5)) * k
                    c.poly(lc(0x8a6238), [X - 3 * k, Y + 2 * k, X - 3 * k, Y - h, X, Y - h - 6 * k, X + 3 * k, Y - h, X + 3 * k, Y + 2 * k])
                    c.R(X - 3 * k, Y - h, 1.5 * k, h, Col(0x000000, 0.25))
                    wx += 6
                }
                c.R(sx(3236), sy(ground(3270)) - 18 * k, sx(3306) - sx(3236), 2.5 * k, lc(0x4a2e14))
                if lv > 1 {
                    c.R(sx(3236), sy(ground(3270)) - 34 * k, sx(3306) - sx(3236), 2.5 * k, lc(0x4a2e14))
                    for tx2 in [3240.0, 3302] {
                        let X = sx(tx2), Y = sy(ground(tx2)) - 50 * k
                        c.R(X - 1 * k, Y, 2 * k, 8 * k, Col(0x2a1a0e))
                        flameAt(c, X, Y, 2.2 * k)
                    }
                }
            } else {
                let a = sx(3236), b = sx(3306), Y = sy(ground(3270))
                stoneRect(c, a, Y - 50 * k, b - a, 52 * k)
                for m in 0..<6 { stoneRect(c, a + Double(m) * (b - a - 7 * k) / 5, Y - 57 * k, 7 * k, 7 * k) }
                for f in [0.2, 0.8] { c.R(a + (b - a) * f - 1 * k, Y - 36 * k, 2 * k, 9 * k, Col(0x141018)) }
                let gx = (a + b) / 2
                c.arch(gx - 9 * k, Y - 26 * k, 18 * k, 28 * k, Col(0x2a1a0e))
                c.R(gx - 0.5 * k, Y - 24 * k, 1 * k, 26 * k, Col(0x000000, 0.4))
                for tx2 in [a + 6 * k, b - 6 * k] { flameAt(c, tx2, Y - 62 * k, 2.2 * k) }
            }
        }
        // east dock: a jetty and a trader, then a longer jetty, a crane and a second, then lamps and a big ship
        if done.contains("dock2") && vis(3520, 400) {
            let lv = lvl("dock2")
            let deck = sy(-12)
            let xe = 3540 + Double(lv - 1) * 40
            var x = 3440.0
            while x <= xe {
                let X = sx(x)
                c.linear(X - 2.5 * k, deck, 5 * k, H - deck, X - 2.5 * k, 0, X + 2.5 * k, 0, [(0, dn(0x1c120a, 0x6e4a26, L)), (1, dn(0x0a0604, 0x2e1c0e, L))])
                x += 33
            }
            let x0 = sx(3425), x1 = sx(xe + 10)
            c.vfill(x0, deck - 4 * k, x1 - x0, 6 * k, [(0, dn(0x2a1c10, 0x9a7446, L)), (1, dn(0x160e08, 0x5e4226, L))])
            var pl = 3428.0
            while pl < xe + 10 {
                c.R(sx(pl), deck - 4 * k, 1 * k, 6 * k, Col(0x000000, 0.3))
                pl += 9
            }
            drawSloop(c, xe + 60, 1)
            if lv > 1 { drawSloop(c, xe + 150, 0.85) }
            if lv > 2 { drawSloop(c, xe + 250, 1.5) }
            drawBarrel(c, 3445, -13, 4.5, L)
            drawBarrel(c, 3456, -13, 4.5, L)
            if lv > 1 {
                drawBarrel(c, 3470, -13, 4.5, L)
                drawBarrel(c, 3481, -13, 4.5, L)
                let X = sx(3520), Y = deck - 4 * k
                c.seg(X, Y, X, Y - 40 * k, 2.4 * k, lc(0x5a3a1e))
                c.seg(X - 3 * k, Y - 36 * k, X + 24 * k, Y - 46 * k, 2.4 * k, lc(0x5a3a1e))
                c.seg(X, Y - 22 * k, X + 11 * k, Y - 41 * k, 2.4 * k, lc(0x5a3a1e))
                c.seg(X + 24 * k, Y - 46 * k, X + 24 * k, Y - 18 * k, 0.8 * k, Col(0x222222))
                c.R(X + 19 * k, Y - 18 * k, 10 * k, 9 * k, lc(0x8a6238))
            }
            if lv > 2 {
                for wx in [3440.0, 3500, 3560, 3610] {
                    let X = sx(wx), Y = deck - 4 * k
                    c.R(X - 1 * k, Y - 22 * k, 2 * k, 22 * k, Col(0x2a1a0e))
                    c.R(X - 2.5 * k, Y - 27 * k, 5 * k, 6 * k, L < 0.5 ? Col(0xffd27a) : Col(0xb89a5a))
                }
            }
        }
        // coin piles waiting to be collected
        for id in bldOrder {
            guard let b = bld[id], let g = pile[id], g > 0, vis(b.x, 30) else { continue }
            let X = sx(b.x), Y = sy(groundLand(b.x)) - 66 * k + sin(T * 3) * 2 * k
            let n = min(5, (g + 5) / 6)
            c.glow(X, Y - 4, 22, Col(0xffdc6e, 0.35), Col(0xffdc6e, 0))
            for i in 0..<n {
                c.ell(X, Y - Double(i) * 3.2, 8, 3.4, Col(0xffd24a))
                c.ellStroke(X, Y - Double(i) * 3.2, 8, 3.4, 1, Col(0x8a6a10))
            }
        }
    }

    // ---------- boats, beach finds, and the catch
    func drawThings(_ c: Canvas, _ L: Double) {
        let k = camS
        for it in items where vis(it.x, 10) {
            let x = sx(it.x), y = sy(ground(it.x))
            c.ell(x, y, 4 * k, 1.2 * k, Col(0x000000, 0.2))
            if it.shell {
                c.dome(x, y - 0.5 * k, 3.5 * k, lc(0xf4e6d6))
                for i in -2...2 { c.seg(x, y - 0.5 * k, x + Double(i) * 1.5 * k, y - 3.6 * k, 0.7, Col(0xb48c78, 0.7)) }
            } else {
                c.save()
                c.translate(x, y - 2 * k)
                c.rotate(-0.5)
                c.RR(-4 * k, -1.8 * k, 8 * k, 3.6 * k, 1.4 * k, lc(0x4a8a5a))
                c.R(3.6 * k, -0.9 * k, 3 * k, 1.8 * k, lc(0x4a8a5a))
                c.R(6.2 * k, -1.1 * k, 1.2 * k, 2.2 * k, lc(0xb08a58))
                c.restore()
            }
            if it.pick { c.circStroke(x, y - 2 * k, 7 * k, 1, GOLD.alpha(0.6 + 0.3 * sin(T * 6))) }
            // a glint now and then, so finds catch the eye
            let tw = sin(T * 2.3 + it.x * 0.37)
            if tw > 0.85 && light > 0.3 {
                let g = (tw - 0.85) / 0.15
                let gx = x + 1.5 * k, gy = y - 3.5 * k
                c.seg(gx - 4 * k * g, gy, gx + 4 * k * g, gy, 1, Col(0xffffff, g))
                c.seg(gx, gy - 4 * k * g, gx, gy + 4 * k * g, 1, Col(0xffffff, g))
            }
        }
        // a castaway slumped against driftwood, waving weakly
        if castawayHere && vis(215, 30) {
            let X = sx(215), Y = sy(groundLand(215))
            c.R(X - 16 * k, Y - 3 * k, 26 * k, 3 * k, lc(0x8a7458))
            c.ell(X - 2 * k, Y - 1 * k, 7 * k, 2.2 * k, lc(0x6a5a48))
            c.R(X - 4 * k, Y - 13 * k, 7 * k, 10 * k, lc(0xd8ccb0))
            c.circ(X - 0.5 * k, Y - 16 * k, 3 * k, lc(0xc89068))
            c.R(X - 3.5 * k, Y - 19.5 * k, 6.5 * k, 2 * k, lc(0x6a4a2a))
            let wv = sin(T * 3) * 0.5
            c.seg(X + 2 * k, Y - 11 * k, X + (6 + wv * 3) * k, Y - (19 - wv * 2) * k, 1.6 * k, lc(0xc89068))
            if L > 0.3 { c.circ(X + (6 + wv * 3) * k, Y - (21 - wv * 2) * k, 1.2 * k, Col(0xffffff, 0.4 + 0.3 * sin(T * 6))) }
        }
        // the X from the treasure map, scratched in the sand, with a shimmer to find it by
        if mapX > 0 && vis(mapX, 20) {
            let X = sx(mapX), Y = sy(groundLand(mapX)) + 1.5 * k
            let pulse = 0.6 + 0.4 * sin(T * 4)
            c.save()
            c.translate(X, Y)
            c.scale(1, 0.4)
            c.glow(0, 0, 22 * k, Col(0xffd24a, 0.35 * pulse), Col(0xffd24a, 0))
            c.seg(-10 * k, -10 * k, 10 * k, 10 * k, 3.2 * k, Col(0xb02a1a, 0.9))
            c.seg(-10 * k, 10 * k, 10 * k, -10 * k, 3.2 * k, Col(0xb02a1a, 0.9))
            c.restore()
            c.circ(X + sin(T * 3) * 6 * k, Y - (6 + abs(sin(T * 2)) * 8) * k, 1 * k, Col(0xfff0b0, pulse))
        }
        // your boat: tied at the pier, or out on the water
        let out = rowPhase > 0
        if out || (boat >= 1 && boat < 3) {
            let bx: Double = out ? rowX : -250
            if vis(bx, 80) {
                // a V of wake spreading behind while rowing, and oar puddles
                let moving = out && (rowPhase == 1 || rowPhase == 3)
                if moving {
                    let dirW: Double = rowPhase == 1 ? 1 : -1
                    for q in 0..<6 {
                        let fq = Double(q)
                        let u = (T * 0.8 + fq / 6).truncatingRemainder(dividingBy: 1)
                        let wx2 = bx + dirW * (20 + u * 90)
                        c.ellStroke(sx(wx2), sy(wave(wx2)) + 2, (6 + u * 26) * k, (1 + u * 2) * k, 1, Col(0xf0faff, 0.45 * (1 - u)))
                    }
                    let stroke = (T * 1.1).truncatingRemainder(dividingBy: 1)
                    for side in [-1.0, 1.0] {
                        let ox2 = bx + side * 8 + dirW * stroke * 6
                        c.ellStroke(sx(ox2), sy(wave(ox2)) + 2, (2 + stroke * 7) * k, (0.6 + stroke) * k, 0.9, Col(0xf0faff, 0.6 * (1 - stroke)))
                    }
                }
                c.save()
                c.translate(sx(bx), sy(wave(bx)) + 1)
                c.rotate(cos(bx * 0.02 + T * 1.2) * 0.045)
                c.scale(k, k)
                c.pathFill(lc(0x7a5230)) { p in
                    p.move(to: CGPoint(x: -26, y: -7))
                    p.addQuadCurve(to: CGPoint(x: 26, y: -7), control: CGPoint(x: 0, y: -9))
                    p.addLine(to: CGPoint(x: 16, y: 5))
                    p.addLine(to: CGPoint(x: -16, y: 5))
                    p.closeSubpath()
                }
                c.R(-24, -7.4, 48, 1.5, lc(0xb08a58))
                c.R(-14, -6, 28, 1.5, lc(0x3a2512))
                if boat >= 2 {
                    c.R(-1, -47, 2.5, 40, lc(0x3a2512))
                    c.pathFill(lc(0xeadfc4)) { p in
                        p.move(to: CGPoint(x: 1, y: -45))
                        p.addQuadCurve(to: CGPoint(x: 22, y: -10), control: CGPoint(x: 14, y: -30))
                        p.addLine(to: CGPoint(x: 1, y: -10))
                        p.closeSubpath()
                    }
                }
                if out {
                    // you, sitting at the oars or the line
                    let rowing = rowPhase != 2
                    let sw: Double = rowing ? sin(T * 3) : 0
                    c.R(-5, -10, 9, 4, lc(0x4a3a28))
                    c.R(-4, -22, 7, 13, lc(0xd9d2c0))
                    c.circ(-0.5, -26, 3.6, lc(0xe0b088))
                    c.dome(-0.5, -26.6, 3.8, lc(0x3a2a1a))
                    c.roundCaps(true)
                    if rowing {
                        c.seg(-1, -19, -8 + sw * 3, -13, 2.6, lc(0xd9d2c0))
                        if boat < 2 { c.seg(-6, -14, -22 + sw * 6, 6, 1.5, lc(0x5a3a1e)) }
                    } else {
                        c.seg(-1, -19, -8, -17, 2.6, lc(0xd9d2c0))
                    }
                    c.roundCaps(false)
                }
                c.restore()
            }
        }
        if done.contains("lantern") && L < 0.5 {
            let X: Double = sx(out ? rowX : -215)
            let Y: Double = sy(out ? -20 : -40)
            c.glow(X, Y, 70 * k, Col(0xffdc78, 0.4), Col(0xffdc78, 0))
        }
    }

    func drawDog(_ c: Canvas, _ L: Double) {
        if !vis(dogX, 30) { return }
        let mv = abs(dogSp) > 6
        let bob = mv ? abs(sin(dogPh * 2)) * 1.2 : 0
        c.save()
        c.translate(sx(dogX), sy(groundLand(dogX)))
        c.scale(dogFace * camS * 1.25, camS * 1.25)
        if dogDigT > 0 { c.rotate(0.28 + sin(T * 22) * 0.06) }
        c.ell(0, 0.5, 10, 1.6, Col(0x000000, 0.14 + 0.1 * L))
        let col = lc(0x9a7646), dk = lc(0x5e4222)
        c.roundCaps(true)
        func leg(_ x: Double, _ ph: Double, _ colr: Col) {
            let a = mv ? sin(dogPh + ph) * 0.7 : 0
            let lift = mv ? max(0, cos(dogPh + ph)) * 1.6 : 0
            c.seg(x, -6, x + sin(a) * 4, -0.3 - lift, 2, colr)
        }
        leg(-5, 0, dk); leg(5.5, PI, dk)
        leg(-6.5, PI, col); leg(4, 0, col)
        c.ell(0, -7.5 - bob, 8.5, 3.6, col)
        c.curve(-8, -8.5 - bob, -12, -12 - bob, -11 + sin(T * (mv ? 16 : 5)) * 2.4, -15.5 - bob, 1.8, col)
        c.roundCaps(false)
        let hy = -11.5 - bob, hx = 9.5
        c.ell(hx, hy, 3.6, 3.1, col)
        c.ell(hx + 3.4, hy + 0.9, 2.3, 1.6, col)
        c.ell(hx - 1.6, hy - 1.5, 1.5, 2.9, dk)
        c.circ(hx + 5.4, hy + 0.6, 0.8, Col(0x0a0a0c))
        c.circ(hx + 1.3, hy - 0.8, 0.6, Col(0x0a0a0c))
        if !mv && sin(T * 5) > 0.2 { c.ell(hx + 3.6, hy + 2.6, 0.8, 1.5, Col(0xd8607a)) }
        c.restore()
    }

    // ---------- the fishing line
    func drawFishing(_ c: Canvas, _ L: Double) {
        if !fishing { return }
        let k = camS
        let out = rowPhase > 0
        let ox: Double = out ? rowX : px
        let oy: Double = out ? wave(rowX) - 16 : groundLand(px) - 25
        let hx = sx(ox - 12), hy = sy(oy)
        let tipX = sx(ox - 38), tipY = sy(oy - 20) + (fishPhase == 1 ? (5 + sin(T * 30) * 1.5) * k : 0)
        c.curve(hx, hy, (hx + tipX) / 2, hy - 14 * k, tipX, tipY, 1.6 * k, lc(0x8a5a2a))
        let fwx = ox - 62
        let bite = fishPhase == 1
        let bob = bite ? sin(T * 26) * 3.2 : sin(T * 2.2) * 0.8
        let fx = sx(fwx), fy = sy(wave(fwx) + bob)
        if fishPhase == 2 {
            // the catch comes up out of the water
            let u = min(1.0, fishT / 0.7)
            let cx2 = lerp(fx, tipX, u), cy2 = lerp(fy, tipY + 10 * k, u) - sin(u * PI) * 16 * k
            c.seg(tipX, tipY, cx2, cy2, 0.8, Col(0xf0f0f0, 0.75))
            // the burst where it broke the surface
            if u < 0.5 {
                let e = u / 0.5
                c.ellStroke(fx, fy, (4 + e * 18) * k, (1.2 + e * 3) * k, 1.2, Col(0xf0faff, 0.8 * (1 - e)))
                for d in 0..<6 {
                    let fd = Double(d) - 2.5
                    c.circ(fx + fd * 4 * k * e, fy - sin(e * PI) * (8 + abs(fd) * 2) * k, 1.1 * k, Col(0xf0faff, 0.8 * (1 - e)))
                }
            }
            // a fish that wriggles on the line, silver catching the light
            c.save()
            c.translate(cx2, cy2 + 4 * k)
            c.rotate(sin(T * 22) * 0.35)
            if fishBottle {
                c.R(-1.8 * k, -5 * k, 3.6 * k, 9 * k, Col(0x5a9a6a, 0.85))
                c.R(-0.9 * k, -7 * k, 1.8 * k, 2.4 * k, Col(0x5a9a6a, 0.85))
                c.R(-1 * k, -8 * k, 2 * k, 1.2 * k, Col(0x8a6238))
                c.R(-1.2 * k, -2 * k, 2.4 * k, 4 * k, Col(0xe8dcb8))
                c.restore()
                return
            }
            let squid = fishGold && light < 0.3
            let fc = squid ? Col(0x7af4ff) : (fishGold ? Col(0xffc832) : lc(0xbfe0f0))
            if squid { c.glow(0, 0, 18 * k, Col(0x6af0ff, 0.7), Col(0x6af0ff, 0)) }
            else if fishGold { c.glow(0, 0, 14 * k, Col(0xffe08a, 0.6), Col(0xffe08a, 0)) }
            c.ell(0, 0, 2.4 * k, 5 * k, fc)
            c.ell(-0.6 * k, -0.5 * k, 0.9 * k, 3.2 * k, Col(0xffffff, 0.5 * light + 0.1))
            c.poly(fishGold ? Col(0xe8a020) : lc(0x9ac0d8), [0, 4 * k, -2.6 * k, 8 * k, 2.6 * k, 8 * k])
            c.circ(0, -3.2 * k, 0.55 * k, Col(0x101418))
            c.restore()
            // drops shaken off it
            for d in 0..<4 {
                let fd = Double(d)
                let du = (T * 2.5 + fd * 0.25).truncatingRemainder(dividingBy: 1)
                c.circ(cx2 + (fd - 1.5) * 2 * k, cy2 + 10 * k + du * 22 * k, 0.8 * k, Col(0xe6f6ff, 0.8 * (1 - du)))
            }
            return
        }
        c.curve(tipX, tipY, (tipX + fx) / 2, (tipY + fy) / 2 + (bite ? 2 : 14) * k, fx, fy, 0.8, Col(0xf0f0f0, 0.75))
        if !bite {
            // a slow ring from the float, and a fish shadow nosing round below
            let u = (T * 0.5).truncatingRemainder(dividingBy: 1)
            c.ellStroke(fx, fy, (3 + u * 12) * k, (0.8 + u * 2) * k, 0.8, Col(0xf0faff, 0.4 * (1 - u)))
            let ang = T * 0.9
            c.save()
            c.translate(fx + cos(ang) * 14 * k, fy + (10 + sin(ang) * 3) * k)
            c.scale(sin(ang) > 0 ? -1 : 1, 1)
            c.ell(0, 0, 6 * k, 1.8 * k, Col(0x06141c, 0.28))
            c.poly(Col(0x06141c, 0.28), [5 * k, 0, 9 * k, -2 * k, 9 * k, 2 * k])
            c.restore()
        }
        c.circ(fx, fy, 2.2 * k, Col(0xd03a2a))
        c.circ(fx, fy - 1.2 * k, 1.3 * k, Col(0xf4f0e6))
        c.circ(fx - 0.7 * k, fy - 1.6 * k, 0.5 * k, Col(0xffffff, 0.8))
        if bite && !strike {
            let hop = abs(sin(T * 9)) * 5 * k
            c.textS("!", fx, fy - 14 * k - hop, 22 * k, Col(0xffe08a), 0, FONTB)
        }
        if bite {
            for i in 0..<3 {
                let u = (fishT * 1.4 + Double(i) * 0.33).truncatingRemainder(dividingBy: 1)
                c.ellStroke(fx, fy, (3 + u * 16) * k, (1 + u * 3) * k, 1, Col(0xf0faff, 0.7 * (1 - u)))
            }
        }
    }

    // ---------- lamps and beams, drawn over the dark
    func drawNightLights(_ c: Canvas, _ L: Double) {
        if L >= 0.5 { return }
        let k = camS
        let a = (0.5 - L) * 2
        c.blend(.plusLighter)
        for lx in [915.0, 1148, 1345, 1622, 2400, 2905, 3210] where vis(lx, 80) {
            let X = sx(lx), Y = sy(ground(lx))
            // a living flame: the light breathes a little
            let fl = 0.9 + 0.1 * sin(T * 11 + lx) * sin(T * 7.3 + lx * 0.3)
            c.glow(X, Y - 52 * k, 70 * k * fl, Col(0xffcd78, 0.5 * a * fl), Col(0xffcd78, 0))
            // a flattened pool of light on the ground
            c.save()
            c.translate(X, Y + 1 * k)
            c.scale(1, 0.28)
            c.glow(0, 0, 60 * k, Col(0xffcd78, 0.32 * a * fl), Col(0xffcd78, 0))
            c.restore()
            // moths wheeling round the lamp
            for m in 0..<3 {
                let fm = Double(m)
                let ang = T * (2.4 + fm * 0.7) + fm * 2 + lx
                let mx = X + cos(ang) * (7 + fm * 3) * k, my = Y - 52 * k + sin(ang * 1.3) * (5 + fm * 2) * k
                c.circ(mx, my, 0.9 * k, Col(0xfff0d0, 0.8 * a))
            }
        }
        // fireflies over the grass between town and valley
        if a > 0.3 {
            for i in 0..<40 {
                let fi = Double(i)
                let fx = 640 + hashN(fi + 200) * 2700
                if !vis(fx, 20) { continue }
                let bx = fx + sin(T * 0.4 + fi) * 14
                let by = ground(fx) - 6 - hashN(fi + 300) * 22 + sin(T * 0.7 + fi * 1.3) * 5
                let blink = max(0, sin(T * (1.2 + hashN(fi) * 1.5) + fi * 3))
                if blink < 0.2 { continue }
                c.glow(sx(bx), sy(by), 6 * k, Col(0xd8ff80, 0.6 * blink * a), Col(0xd8ff80, 0))
                c.circ(sx(bx), sy(by), 0.9 * k, Col(0xf4ffc0, blink * a))
            }
        }
        if vis(-229, 80) { c.glow(sx(-229), sy(-22) - 38 * k, 60 * k, Col(0xffc864, 0.45 * a), Col(0xffb450, 0)) }
        var marks: [(Double, Col)] = [(-229, Col(0xffc864))]
        if done.contains("light") { marks.append((-338, Col(0xfff4be))) }
        if done.contains("dock2") && lvl("dock2") > 2 { marks.append((3500, Col(0xffc864))); marks.append((3560, Col(0xffc864))) }
        for (wx, col) in marks where vis(wx, 60) {
            for i in 0..<9 {
                let fi = Double(i)
                let half = (3 + fi * 1.6) * k * (0.6 + 0.4 * sin(T * 3 + fi * 1.9))
                c.R(sx(wx) - half + sin(T * 1.3 + fi) * 2 * k, sy(wave(wx) + 3 + fi * 3.6), half * 2, 1.2 * k, col.alpha(0.3 * a * (1 - fi / 10)))
            }
        }
        for lx in [1226.0, 1274] where vis(lx, 40) {
            let X = sx(lx), Y = sy(ground(1250)) - 30 * k
            c.glow(X, Y, 28 * k, Col(0xffbe5a, 0.5 * a), Col(0xffbe5a, 0))
            c.R(X - 2 * k, Y - 3 * k, 4 * k, 6 * k, Col(0xffcc66))
        }
        // lights doubled in the water as broken, shivering streaks
        func reflect(_ wx: Double, _ col: Col, _ strength: Double) {
            if !vis(wx, 40) { return }
            let X = sx(wx), top = sy(wave(wx)) + 2
            for q in 0..<9 {
                let fq = Double(q)
                let yy = top + fq * 3.2 * k
                let wob = sin(T * 3 + fq * 1.7 + wx) * (1.5 + fq * 0.6) * k
                let w = (6 - fq * 0.4 + sin(T * 5 + fq * 2.3) * 2) * k
                c.R(X + wob - w / 2, yy, w, 1.2 * k, col.alpha(strength * a * (1 - fq / 9)))
            }
        }
        // glowing plankton: the water sparks blue wherever it is stirred at night
        for i in 0..<36 {
            let fi = Double(i)
            let wx = -560 + hashN(fi + 600) * 560
            if !vis(wx, 10) { continue }
            let stir = (fishing && abs(wx - (rowPhase > 0 ? rowX : px) + 62) < 40 ? 1.0 : 0) + (abs(wx + 140) < 120 ? 0.4 : 0.15)
            let tw = max(0, sin(T * (2 + hashN(fi) * 3) + fi * 1.9))
            if tw < 0.3 { continue }
            let yy = sy(wave(wx)) + (2 + hashN(fi + 7) * 14) * k
            c.circ(sx(wx + sin(T * 0.5 + fi) * 4), yy, (0.8 + tw) * k * 0.8, Col(0x6af0ff, 0.6 * tw * a * min(1, stir)))
        }
        reflect(-231, Col(0xffcc66), 0.6)
        if done.contains("light") { reflect(-338, Col(0xfff4be), 0.8) }
        // the lighthouse sweeps the bay
        if done.contains("light") && vis(-338, 900) {
            let X = sx(-338), Y = sy(wave(-338) * 0.3) - (22 + 96 + 7) * k
            c.glow(X, Y, 30 * k, Col(0xfff4be, 0.8 * a), Col(0xfff4be, 0))
            for sd in [0.0, PI] {
                let cs = cos(T * 0.9 + sd)
                if abs(cs) < 0.12 { continue }
                let len = W * 0.7 * abs(cs), d = sgn(cs)
                for layer in 0..<5 {
                    let fl = Double(layer)
                    let reach = len * (1 - fl * 0.17)
                    let spread = (30 - fl * 5) * k
                    c.pathFill(Col(0xfff4be, 0.05 * a * abs(cs))) { p in
                        p.move(to: CGPoint(x: X, y: Y))
                        p.addQuadCurve(to: CGPoint(x: X + d * reach, y: Y + spread), control: CGPoint(x: X + d * reach * 0.6, y: Y + spread * 0.4))
                        p.addQuadCurve(to: CGPoint(x: X + d * reach, y: Y - spread * 0.8), control: CGPoint(x: X + d * reach * 1.08, y: Y))
                        p.addQuadCurve(to: CGPoint(x: X, y: Y), control: CGPoint(x: X + d * reach * 0.6, y: Y - spread * 0.3))
                    }
                }
            }
        }
        c.blend(.normal)
    }

    /// The captain's log: every milestone, ticked when reached, with its reward.
    func drawLogPanel(_ c: Canvas) {
        if !showLog { return }
        c.R(-10, -10, W + 20, H + 20, Col(0x02060c, 0.55))
        let rows = milestones.count
        let w = min(420.0, W - 80), h = 64 + Double(rows) * 24
        let x = W / 2 - w / 2, y = max(12, H / 2 - h / 2)
        c.RR(x, y, w, h, 14, Col(0x1a120a, 0.95))
        c.RRStroke(x, y, w, h, 14, 1.5, GOLD2.alpha(0.8))
        c.text("CAPTAIN'S LOG", W / 2, y + 28, 17, GOLD, 0, FONTB)
        for (i, m) in milestones.enumerated() {
            let ry = y + 54 + Double(i) * 24
            let got = marks.contains(m.0)
            c.circ(x + 26, ry - 4, 8, got ? Col(0x3a7a3a) : Col(0x3a2a1a))
            if got {
                c.seg(x + 22, ry - 4, x + 25, ry - 1, 2, CREAM)
                c.seg(x + 25, ry - 1, x + 31, ry - 8, 2, CREAM)
            }
            c.text(m.1, x + 44, ry, 13.5, got ? CREAM : CREAM.alpha(0.55), -1, got ? FONTB : FONT)
            c.text("+" + String(m.2), x + w - 22, ry, 13, got ? GOLD.alpha(0.6) : GOLD, 1, FONTB)
        }
        c.text("Tap anywhere to close", W / 2, y + h - 10, 11, CREAM.alpha(0.6), 0)
    }

    /// The tavern dice: they tumble, then land showing the throws.
    func drawDice(_ c: Canvas) {
        if diceT <= 0 { return }
        let k = camS
        let tumble = diceT > 1.6
        let a = min(1, diceT / 0.4)
        let X = sx(px), Y = sy(groundLand(px)) - 70 * k
        func die(_ x: Double, _ y: Double, _ v: Int, _ rot: Double, _ mine: Bool) {
            c.save()
            c.translate(x, y)
            c.rotate(rot)
            let s2 = 7.0 * k
            c.RR(-s2, -s2, s2 * 2, s2 * 2, 2 * k, Col(mine ? 0xf6f0e0 : 0xe8d0c0, a))
            c.RRStroke(-s2, -s2, s2 * 2, s2 * 2, 2 * k, 0.8, Col(0x3a2a1a, a))
            let p = s2 * 0.5
            var pts: [(Double, Double)] = []
            switch v {
            case 1: pts = [(0, 0)]
            case 2: pts = [(-p, -p), (p, p)]
            case 3: pts = [(-p, -p), (0, 0), (p, p)]
            case 4: pts = [(-p, -p), (p, -p), (-p, p), (p, p)]
            case 5: pts = [(-p, -p), (p, -p), (0, 0), (-p, p), (p, p)]
            default: pts = [(-p, -p), (p, -p), (-p, 0), (p, 0), (-p, p), (p, p)]
            }
            for q in pts { c.circ(q.0, q.1, 1.2 * k, Col(0x1a1410, a)) }
            c.restore()
        }
        let split = { (t: Int) -> (Int, Int) in let d1 = max(1, min(6, t - 1 - (t % 3 == 0 ? 1 : 0))); return (d1, max(1, min(6, t - d1))) }
        let (m1, m2) = split(diceMe), (t1, t2) = split(diceThem)
        let r = tumble ? T * 14 : 0
        let v = { (n: Int, i: Int) -> Int in tumble ? Int(self.T * 18 + Double(i) * 2) % 6 + 1 : n }
        die(X - 34 * k, Y, v(m1, 0), r, true)
        die(X - 16 * k, Y, v(m2, 1), -r, true)
        die(X + 16 * k, Y, v(t1, 2), r * 0.8, false)
        die(X + 34 * k, Y, v(t2, 3), -r * 0.8, false)
        if !tumble {
            c.textS("YOU " + String(diceMe), X - 25 * k, Y - 13 * k, 12, Col(diceMe >= diceThem ? 0xb8f0a0 : 0xffb0a0, a), 0, FONTB)
            c.textS(String(diceThem), X + 25 * k, Y - 13 * k, 12, CREAM.alpha(a), 0, FONTB)
        }
    }

    func drawPops(_ c: Canvas) {
        for p in pops {
            let a = 1 - p.t / 1.2
            c.textS(p.txt, sx(p.x), sy(p.y) - p.t * 26, 17, Col(0xffd24a, a), 0, FONTB)
        }
    }

    // ---------- the round controls: actions that spin, and coin circles you pour into
    /// A small circle floating over every upgrade and action you can use, with its cost underneath.
    func drawMarkers(_ c: Canvas) {
        if rowPhase > 0 || (raiding && !raidDone) { return }
        let k = camS
        let active = rings.first?.id ?? ""
        let wood = Art.shared.image("ring_blank")
        var list: [(Double, String, String, Upg?)] = []
        for sp in spots where spotOK(sp.id) { list.append((sp.x, sp.id, sp.id == "row" && boat >= 2 ? "skiff" : sp.id, nil)) }
        if mapX > 0 { list.append((mapX, "dig", "dig", nil)) }
        if castawayHere { list.append((215, "castaway", "castaway", nil)) }
        for u in upgs where !done.contains(u.id) && req(u) { list.append((u.x, u.id, u.icon, u)) }
        list.sort { $0.0 < $1.0 }
        // neighbours that would overlap take turns sitting higher
        var lastX = -1e9
        var step = 0
        let cb = cardBox
        for (wx, id, icon, u) in list {
            step = wx - lastX < 34 ? 1 - step : 0
            lastX = wx
            if !vis(wx, 30) { continue }
            let on = id == active
            let r = (on ? 12.5 : 11) * k
            let X = sx(wx)
            var Y = sy(groundLand(wx)) - (84 + Double(step) * 40) * k + (on ? sin(T * 4) * 2 * k : 0)
            // never under the card over the action button: step up above it instead
            let m = r * 1.2
            let inX: Bool = X + m > cb.0 && X - m < cb.0 + cb.2
            let inY: Bool = Y + m + 16 * k > cb.1 && Y - m < cb.1 + cb.3
            if !on && cb.2 > 0 && inX && inY { Y = cb.1 - (32 + Double(step) * 40) * k }
            let bdx: Double = X - btnX, bdy: Double = Y - btnY
            let reach: Double = 50 + m
            if !on && bdx * bdx + bdy * bdy < reach * reach { continue }
            var can = true
            if let uu = u { can = coins >= costOf(uu) - (paid[uu.id] ?? 0) }
            if can && u != nil && !on {
                c.glow(X, Y, r * 2.1, Col(0xffe08a, 0.3 + 0.16 * sin(T * 3 + wx * 0.1)), Col(0xffe08a, 0))
            }
            c.alpha(on ? 1 : (can ? 0.92 : 0.68))
            c.circ(X, Y + 1.5 * k, r + 1, Col(0x000000, 0.28))
            if let wd = wood {
                c.drawImage(wd, X - r * 1.16, Y - r * 1.16, r * 2.32, r * 2.32)
            } else {
                c.circ(X, Y, r, Col(0x2a1608, 0.9))
                c.circStroke(X, Y, r, 1.5, GOLD)
            }
            c.save()
            c.translate(X, Y)
            c.scale(0.48 * k, 0.48 * k)
            drawIcon(c, icon)
            c.restore()
            if on { c.circStroke(X, Y, r * 1.16 + 2.5 * k, 1.5 * k, GOLD.alpha(0.6 + 0.3 * sin(T * 6))) }
            if let u = u {
                let cost = costOf(u), have = paid[u.id] ?? 0
                if have > 0 {
                    c.roundCaps(true)
                    c.arcStroke(X, Y, r * 1.16 + 2.5 * k, -PI / 2, -PI / 2 + 2 * PI * Double(have) / Double(max(1, cost)), 2 * k, Col(0xffd24a))
                    c.roundCaps(false)
                }
                // what is still to pay, with a coin, under the circle
                let t = String(cost - have)
                let fs = 9.5 * k
                let tw = textW(t, fs, FONTB)
                let py = Y + r * 1.16 + 9 * k
                let w = tw + 15 * k
                c.RR(X - w / 2, py - 6.5 * k, w, 13 * k, 6.5 * k, Col(0x050c14, 0.66))
                c.circ(X - w / 2 + 6.5 * k, py, 3.4 * k, Col(0xffd24a))
                c.circStroke(X - w / 2 + 6.5 * k, py, 3.4 * k, 0.8, Col(0x8a6a10))
                c.text(t, X - w / 2 + 12 * k, py + 3.4 * k, fs, coins >= cost - have ? CREAM : Col(0xffb0a0), -1, FONTB)
            }
            c.alpha(1)
        }
    }

    func drawRings(_ c: Canvas, _ L: Double) {
        rings = []
        cardBox = (0, 0, 0, 0)
        if rowPhase > 0 && !(rowPhase == 2 && fishing) { return }
        // one circle at a time: whatever you are standing closest to
        var best: (Double, String, Bool, String)?
        var bestD = 1e9
        for sp in prompts() {
            let d = abs(px - sp.x)
            if d < bestD { bestD = d; best = (sp.x, sp.id, false, sp.id) }
        }
        for u in upgradesHere() where rowPhase == 0 && !fightOn {
            let d = pour == u.id ? -1 : abs(px - u.x)
            if d < bestD { bestD = d; best = (u.x, u.id, true, u.icon) }
        }
        let r = 40.0
        let x = btnX, y = btnY
        guard let (_, id, isPour, icon) = best else {
            // nothing within reach: an empty, dimmed button
            c.alpha(0.4)
            if let wd = Art.shared.image("ring_blank") { c.drawImage(wd, x - r * 1.16, y - r * 1.16, r * 2.32, r * 2.32) }
            c.alpha(1)
            return
        }
        rings.append(Ring(id: id, x: x, y: y, r: r, pour: isPour))
        let wood = Art.shared.image("ring_blank")
        // pressed in while a thumb is on it
        let rr = r * 1.16 * (actId != nil ? 0.93 : 1)
        if id == "fish" && fishing && fishPhase == 1 && !strike {
            // the bite: the button flares so you strike in time
            let p = 0.5 + 0.5 * sin(T * 18)
            c.glow(x, y, rr + 34, Col(0xffe08a, 0.55 * p + 0.2), Col(0xffe08a, 0))
            c.circStroke(x, y, rr + 6 + p * 4, 3, GOLD.alpha(0.9))
        }
        if celebrate > 0 {
            let e = 1 - celebrate
            c.circStroke(x, y, rr + 6 + e * 40, 3 * celebrate, GOLD.alpha(celebrate))
            c.glow(x, y, rr + 30, Col(0xffe08a, 0.5 * celebrate), Col(0xffe08a, 0))
        }
        c.circ(x, y + 3, rr + 1, Col(0x000000, 0.28))
        if let wd = wood {
            c.drawImage(wd, x - rr, y - rr, rr * 2, rr * 2)
        } else {
            c.circ(x, y, r, Col(0x08121c, 0.8))
            c.circStroke(x, y, r, 2, GOLD)
        }
        var title = "", line = "", price = ""
        if !isPour {
            let busy = (id == "fish" && fishing) || (id == spinId && spinT > 0)
            if busy { c.circStroke(x, y, r + 1, 2, Col(0xfff0c0)) }
            c.save()
            c.translate(x, y)
            if busy { c.rotate(T * 5) }
            c.scale(1.5, 1.5)
            drawIcon(c, id == "row" && boat >= 2 ? "skiff" : id)
            c.restore()
            (title, line) = describeAction(id)
        } else if let u = upgs.first(where: { $0.id == id }) {
            let cost = costOf(u)
            let have = paid[id] ?? 0
            c.circ(x, y, r * 0.8, Col(0x000000, 0.24))
            // progress runs round the outside of the circle
            let pr = rr + 4
            c.circStroke(x, y, pr, 4.5, Col(0x050c14, 0.6))
            if have > 0 {
                c.roundCaps(true)
                c.arcStroke(x, y, pr, -PI / 2, -PI / 2 + 2 * PI * Double(have) / Double(cost), 4.5, Col(0xffd24a))
                c.roundCaps(false)
            }
            c.save()
            c.translate(x, y)
            c.scale(1.5, 1.5)
            drawIcon(c, icon)
            c.restore()
            if u.tier > 0 {
                for i in 0..<u.tier { c.circ(x - Double(u.tier - 1) * 3 + Double(i) * 6, y + r - 5, 1.8, CREAM) }
            }
            if pour == id {
                let fromX = sx(px), fromY = sy(groundLand(px)) - 40 * camS
                for q in 0..<5 {
                    let f = (T * 3.2 + Double(q) * 0.2).truncatingRemainder(dividingBy: 1)
                    let cx2 = lerp(fromX, x, f)
                    let cy2 = lerp(fromY, y, f) - sin(f * PI) * 34
                    // a short glittering trail behind each coin
                    for t in 1..<4 {
                        let ft = max(0, f - Double(t) * 0.03)
                        let tx = lerp(fromX, x, ft), ty = lerp(fromY, y, ft) - sin(ft * PI) * 34
                        c.circ(tx, ty, 2.6 - Double(t) * 0.6, Col(0xffe48a, 0.5 - Double(t) * 0.13))
                    }
                    // coins spin: squash the disc as it turns
                    let spin = abs(cos(T * 14 + Double(q) * 1.3))
                    c.ell(cx2, cy2, 4.2 * max(0.25, spin), 4.2, Col(0xffd24a))
                    c.ellStroke(cx2, cy2, 4.2 * max(0.25, spin), 4.2, 1, Col(0x8a6a10))
                    if spin > 0.85 { c.circ(cx2 - 1.2, cy2 - 1.4, 1.2, Col(0xffffff, 0.8)) }
                    // a clink of light where it lands
                    if f > 0.9 {
                        let e = (f - 0.9) / 0.1
                        for r in 0..<4 {
                            let a = Double(r) / 4 * 2 * PI + Double(q)
                            c.seg(x + cos(a) * (pr + 2), y + sin(a) * (pr + 2), x + cos(a) * (pr + 2 + e * 10), y + sin(a) * (pr + 2 + e * 10), 1.4, Col(0xfff0b0, 1 - e))
                        }
                    }
                }
                c.circStroke(x, y, pr + 5 + sin(T * 14) * 1.5, 2, GOLD.alpha(0.6))
            }
            let full = describe(u)
            if let cut = full.range(of: ": ") {
                title = String(full[full.startIndex..<cut.lowerBound])
                line = String(full[cut.upperBound...])
                line = line.prefix(1).uppercased() + line.dropFirst()
            } else {
                title = full
            }
            price = String(cost - have)
        }
        // a card beside the circle: what it is, what it does, what it costs
        let tw = textW(title, 14, FONTB) + (price.isEmpty ? 0 : textW(price, 13, FONTB) + 30)
        let cw = max(tw, textW(line, 12)) + 24
        let ch: Double = line.isEmpty ? 26 : 44
        let cx = min(x + rr, W - 8 - safeR) - cw
        let cy = y - rr - 14 - ch
        cardBox = (cx, cy, cw, ch)
        c.RR(cx, cy, cw, ch, 10, Col(0x050c14, 0.74))
        c.RRStroke(cx, cy, cw, ch, 10, 1, GOLD2.alpha(0.5))
        c.poly(Col(0x050c14, 0.74), [x - 7, cy + ch, x + 7, cy + ch, x, cy + ch + 7])
        c.text(title, cx + 12, cy + 18, 14, GOLD, -1, FONTB)
        if !price.isEmpty {
            let pw = textW(price, 13, FONTB)
            let pxr = cx + cw - 12 - pw
            c.circ(pxr - 10, cy + 13.5, 6, Col(0xffd24a))
            c.circStroke(pxr - 10, cy + 13.5, 6, 1, Col(0x8a6a10))
            c.text(price, pxr, cy + 18, 13, coins >= (Int(price) ?? 0) ? CREAM : Col(0xe89a8a), -1, FONTB)
        }
        if !line.isEmpty { c.text(line, cx + 12, cy + 36, 12, CREAM.alpha(0.92), -1) }
    }

    /// Raiders who have come up over the pier end: they press forward with cutlass and torch,
    /// reel when you strike, and one goes into the water with every fourth blow.
    func drawRaiders(_ c: Canvas, _ L: Double) {
        if !raiding || raidDone || raidT < RAID_LAND { return }
        let left = 3 - min(2, raidHits / 4)
        let climb = smooth((raidT - RAID_LAND) / 1.2)
        let cloth = lc(0x3a3430), dark = lc(0x24201c), skin = lc(0xb88860), sash = lc(0x8a1e1e), black = lc(0x101010)
        for i in 0..<left {
            let fi = Double(i)
            let hit: Double = slashT > 0 && i == left - 1 ? 1 : 0
            let wx = -238 + fi * 11 + sin(T * 5 + fi * 2) * 1.5 - hit * 5
            if !vis(wx, 40) { continue }
            let lunge = sin(T * 7 + fi * 1.7)
            c.save()
            c.translate(sx(wx), sy(-22 + (1 - climb) * 18))
            c.scale(camS * 0.88, camS * 0.88)
            c.rotate(-hit * 0.22)
            c.ell(0, 0.6, 9, 1.8, Col(0x000000, 0.2))
            c.roundCaps(true)
            c.seg(-1, -20, -4 - lunge, 0, 4.2, dark)
            c.seg(1, -20, 5 + lunge, 0, 4.2, cloth)
            c.roundCaps(false)
            c.R(-4.2, -36, 8.6, 17, cloth)
            c.R(-4.2, -22.5, 8.6, 2.2, sash)
            c.R(-1.2, -39, 2.6, 4, skin.shade(0.85))
            c.circ(0.5, -42.4, 3.7, skin)
            c.dome(0.3, -43, 4, black)
            c.seg(-3.4, -43.4, -7, -40.6, 1.4, black)
            c.circ(2.6, -42.6, 0.5, Col(0x100806))
            if i == 0 {
                // a torch held high in the back hand
                c.seg(-2, -33, -6, -41, 2.6, cloth)
                c.seg(-6, -41, -7, -49, 1.4, lc(0x5a3a1e))
                let fl = 0.8 + 0.2 * sin(T * 17)
                c.glow(-7, -52, 30 * fl, Col(0xffa030, 0.6), Col(0xffa030, 0))
                c.ell(-7, -52, 2.2, 3.6 * fl, Col(0xffc040))
                c.ell(-7, -51.4, 1.1, 2 * fl, Col(0xfff0b0))
            }
            // the cutlass arm, cutting down and back
            let a = -0.9 + lunge * 0.7
            let hx = 2 + cos(a) * 9, hy = -33 + sin(a) * 9
            c.roundCaps(true)
            c.seg(1, -33, hx, hy, 3, cloth)
            c.roundCaps(false)
            c.seg(hx, hy, hx + cos(a - 0.5) * 12, hy + sin(a - 0.5) * 12, 1.6, Col(0xd8dce0, 0.55 + 0.45 * L))
            c.restore()
        }
    }

    /// During a raid (and the dusk before it): where they are, and how the fight stands.
    func drawRaidGuide(_ c: Canvas) {
        let warn = !raiding && raidIn <= 0 && raidWarned
        if !raiding && !warn { return }
        if raiding && raidDone { return }
        let pulse = 0.6 + 0.4 * sin(T * 6)
        let red = Col(0xff6a4a)
        // the pier end: off screen means an arrow at the left edge
        func edgeArrow(_ sub: String) {
            let ay = H * 0.46
            let ax = safeL + 14
            c.RR(ax - 4, ay - 26, 150, 52, 26, Col(0x2a0806, 0.72))
            c.RRStroke(ax - 4, ay - 26, 150, 52, 26, 1.5, red.alpha(pulse))
            c.poly(red.alpha(pulse), [ax + 2, ay, ax + 24, ay - 16, ax + 24, ay + 16])
            c.text("RAIDERS", ax + 34, ay - 3, 14, Col(0xffd0c0), -1, FONTB)
            c.text(sub, ax + 34, ay + 14, 11.5, CREAM.alpha(0.9), -1)
        }
        let bx = lerp(-1000, -262, smooth(clampD(raidT / RAID_LAND, 0, 1)))
        if px >= 20 {
            edgeArrow("Pier · " + String(Int(max(0, px + 200) / 10)) + " paces")
        } else if raiding && sx(bx) < 70 {
            edgeArrow("Coming in from the sea")
        } else if raiding {
            // over the boats themselves
            let mx = sx(bx), my = sy(wave(bx)) - 40 * camS - sin(T * 6) * 5
            c.poly(red.alpha(pulse), [mx - 10, my - 12, mx + 10, my - 12, mx, my])
            c.textS("RAIDERS", mx, my - 18, 13, Col(0xffd0c0), 0, FONTB)
        }
        if !raiding { return }
        // the fight card under the HUD
        let def = defence(), you = youDef(), thr = threat()
        let w = 300.0, h = raidsSeen < 3 ? 70.0 : 52.0
        let x = W / 2 - w / 2, y = 58.0
        c.RR(x, y, w, h, 12, Col(0x2a0806, 0.78))
        c.RRStroke(x, y, w, h, 12, 1.5, red.alpha(0.7))
        let landing = raidT < RAID_LAND
        c.text(landing ? "RAIDERS ROWING IN" : "RAID: FIGHTING AT THE PIER", W / 2, y + 18, 13, Col(0xffd0c0), 0, FONTB)
        let line = "Defence " + String(def) + (you > 0 ? " + you " + String(you) : "") + "   vs   Raiders " + String(thr)
        let winning = def + you >= thr
        c.text(line, W / 2, y + 36, 12.5, winning ? Col(0xb8f0a0) : Col(0xffb0a0), 0, FONTB)
        if raidsSeen < 3 {
            c.text(you > 0 ? (landing ? "Hold the pier: they land soon" : "Tap the fight button to beat them back") : "Stand on the pier for +2 defence", W / 2, y + 52, 11.5, CREAM.alpha(0.85), 0)
        }
        // time left until it is decided
        let f = clampD(raidT / RAID_END, 0, 1)
        c.R(x + 14, y + h - 8, w - 28, 3, Col(0x000000, 0.4))
        c.R(x + 14, y + h - 8, (w - 28) * f, 3, red)
    }

    /// The walking pad: drag left or right, further to run.
    func drawPad(_ c: Canvas) {
        let x = padCX, y = padCY
        let on = padId != nil
        c.circ(x, y + 3, 62, Col(0x000000, 0.22))
        c.circ(x, y, 60, Col(0x050c14, on ? 0.5 : 0.36))
        c.circStroke(x, y, 60, 1.5, GOLD2.alpha(on ? 0.7 : 0.45))
        for s in [-1.0, 1.0] {
            let lit = on && sgn(padDX) == s && abs(padDX) >= 0.2
            let ax = x + s * 44
            c.poly(GOLD.alpha(lit ? 0.95 : 0.55), [ax + s * 9, y, ax - s * 4, y - 11, ax - s * 4, y + 11])
        }
        let kx = x + padDX * 34
        c.circ(kx, y + 2, 25, Col(0x000000, 0.25))
        if let wd = Art.shared.image("ring_blank") {
            c.alpha(on ? 1 : 0.8)
            c.drawImage(wd, kx - 25, y - 25, 50, 50)
            c.alpha(1)
        } else {
            c.circ(kx, y, 24, Col(0x2a1608, 0.9))
            c.circStroke(kx, y, 24, 2, GOLD)
        }
    }

    /// What an action does, as a title and one line.
    func describeAction(_ id: String) -> (String, String) {
        switch id {
        case "fish":
            if fishing && fishPhase == 1 && !strike { return ("STRIKE!", "Tap now for a bigger catch") }
            if !fishing && fish >= fishCap { return ("Hold full", "Sell your catch at the market up in town") }
            return fishing ? ("Fishing", "Tap when the float dips to strike") : ("Fish", "Cast a line off the pier end")
        case "row": return (boat >= 2 ? "Sail to the reef" : "Row out", "Three deep catches, bigger fish")
        case "haul": return ("Haul crates", (done.contains("cart") ? "4" : "3") + " coins each, " + String(crates) + " left today")
        case "market":
            let g = Int((Double(fish * (traderIn ? 8 : 4) + shellV) * (done.contains("deal") ? 1.5 : 1)).rounded())
            let order = orderDone == day ? "" : (fish >= orderN ? " + order bonus " + String(orderBonus) : ". Today's order: " + String(orderN) + " fish for +" + String(orderBonus))
            return ("Sell", (g > 0 ? "Your catch and finds for " + String(g) + " coins" : "Nothing to sell yet") + order)
        case "tavern": return ("Tavern", "Hear a tale from the old salts")
        case "look": return ("Lookout", "See what's coming: raiders, traders")
        case "dig": return ("Dig", "X marks the spot: a sea chest")
        case "castaway": return ("Castaway", "Give water and bread: a free hand for your crew")
        case "fight": return ("Fight!", "Tap fast: every 4 blows is +1 defence (up to +3)")
        case "wright": return ("Set sail", mates < shipCrew ? "Needs " + String(shipCrew) + " hands; you have " + String(mates) : "Your crew is aboard")
        case "dog": return ("Feed the dog", "One fish and he follows you")
        default: return ("", "")
        }
    }

    /// One short line on what an upgrade gives you.
    func describe(_ u: Upg) -> String {
        let names: [String: String] = ["hut": "Fisher's hut", "mill": "Sawmill", "farm": "Farm", "smithy": "Smithy", "tower": "Watchtower", "battery": "Gun battery", "wall": "Palisade", "dock2": "East dock"]
        let key = u.tier > 0 ? u.base : u.id
        if let b = bld[key], let nm = names[key] {
            let lv = max(1, u.tier)
            var parts: [String] = []
            if b.inc > 0 { parts.append(String(b.inc * lv) + " coins a day") }
            if b.def > 0 { parts.append("+" + String(b.def * lv) + " defence") }
            let gain = parts.joined(separator: ", ")
            if dmg.contains(u.id) { return "Rebuild the " + nm.lowercased() + ": " + gain }
            return (u.tier > 0 ? "Improve the " + nm.lowercased() : nm) + ": " + gain
        }
        switch u.id {
        case "rod": return "Fishing rod: faster bites, bigger fish"
        case "bait": return "Bait bucket: fish bite sooner"
        case "boots": return "Sea boots: walk and run a quarter faster"
        case "fishcart": return "Fish cart: carry 12 fish instead of 5"
        case "cart": return "Hand cart: 10 crates a day, 4 coins each"
        case "sack": return "Beachcomber's sack: more finds on the sand"
        case "boat1": return "Rowboat: row out for bigger fish"
        case "boat2": return "Skiff: sail to the reef, and the town grows"
        case "boat3": return "Sloop: a ship of your own. Needs 6 hands"
        case "boat4": return "Brig: 5 guns a side. Needs 8 hands"
        case "boat5": return "Frigate: 7 guns a side. Needs 10 hands"
        case "deal": return "Merchant's deal: everything sells for half as much again"
        case "nets": return "Nets: one more fish on every deep catch"
        case "lantern": return "Lantern: better fishing after dark"
        case "hook": return "Salvage hook: reef fishing drags up salvage worth 8"
        case "light": return "Lighthouse: +2 defence"
        case "provisions": return "Provisions: a fed crew, +2 defence"
        case "powder": return "Powder and shot: +1 defence, harder-hitting guns"
        case "charts": return "Charts: twice the treasure maps, richer chests"
        default:
            if u.id.hasPrefix("mate") { return "Sign on a hand: crew for your ship, and defence" }
            return ""
        }
    }

    // ---------- HUD
    func drawHUD(_ c: Canvas, _ L: Double) {
        let pad = max(12.0, safeL)
        // coins arcing up from where they were collected into the purse
        for f in flies where f.2 > 0 {
            let u = smooth(f.2 / 0.75)
            let x0 = sx(f.0), y0 = sy(f.1)
            let x = lerp(x0, pad + 9, u), y = lerp(y0, 20, u) - sin(u * PI) * 40
            let spin = abs(cos(T * 16 + f.0))
            c.ell(x, y, 4.5 * max(0.3, spin), 4.5, Col(0xffd24a))
            c.ellStroke(x, y, 4.5 * max(0.3, spin), 4.5, 1, Col(0x8a6a10))
        }
        let s = String(Int(shownCoins.rounded()))
        let tw = textW(s, 15, FONTB)
        c.RR(pad - 4, 8, tw + 40, 24, 12, Col(0x08121c, 0.55))
        c.RRStroke(pad - 4, 8, tw + 40, 24, 12, 1, GOLD2.alpha(0.55))
        c.circ(pad + 9, 20, 8, Col(0xffd24a))
        c.circStroke(pad + 9, 20, 8, 1, Col(0x8a6a10))
        c.circStroke(pad + 9, 20, 5, 1, Col(0x8a6a10, 0.6))
        if coinBump > 0 {
            c.glow(pad + 9, 20, 16, Col(0xffe08a, 0.6 * coinBump), Col(0xffe08a, 0))
        }
        c.text(s, pad + 24, 25 - coinBump * 2, 15 + coinBump * 2, coinBump > 0.5 ? Col(0xffe08a) : CREAM, -1, FONTB)
        var x = pad + tw + 46
        func chip(_ icon: String, _ txt: String, _ col: Col = CREAM) {
            let w2 = textW(txt, 14, FONTB) + 36
            c.RR(x, 8, w2, 24, 12, Col(0x08121c, 0.55))
            c.save()
            c.translate(x + 14, 20)
            c.scale(0.72, 0.72)
            drawIcon(c, icon)
            c.restore()
            c.text(txt, x + 27, 25, 14, col, -1, FONTB)
            x += w2 + 6
        }
        fishChipX = x + 14
        if fish > 0 || done.contains("fishcart") || !fishFlies.isEmpty { chip("fish", String(fish) + "/" + String(fishCap), fish >= fishCap ? Col(0xffb49a) : (orderDone != day && fish >= orderN ? Col(0xffe08a) : CREAM)) }
        for f in fishFlies where f.2 > 0 {
            let u = smooth(f.2 / 0.7)
            let fx = lerp(f.0, fishChipX, u), fy = lerp(f.1, 20, u) - sin(u * PI) * 46
            c.save()
            c.translate(fx, fy)
            c.rotate(sin(T * 20 + f.0) * 0.4)
            c.scale(1.5 - 0.7 * u, 1.5 - 0.7 * u)
            drawIcon(c, "fish")
            c.restore()
        }
        if shells > 0 { chip("sack", String(shells)) }
        if mates > 0 { chip("mate", String(mates) + "/" + String(shipCrew)) }

        // the book that opens the captain's log
        let lbx = pad - 4, lby = 38.0
        logBtn = (lbx, lby, 34, 24)
        c.RR(lbx, lby, 34, 24, 12, Col(0x08121c, 0.55))
        c.RRStroke(lbx, lby, 34, 24, 12, 1, GOLD2.alpha(0.55))
        c.R(lbx + 10, lby + 6, 14, 12, Col(0x8a3a2a))
        c.R(lbx + 11, lby + 7, 12, 10, Col(0xf0e4c4))
        c.R(lbx + 16.6, lby + 6, 0.8, 12, Col(0x8a3a2a))
        c.text(String(marks.count) + "/" + String(milestones.count), lbx + 40, lby + 16.5, 11.5, CREAM.alpha(0.8), -1, FONTB)
        let right = W - max(12.0, safeR)
        let part = L > 0.5 ? (tod < 0.5 ? "Morning" : "Afternoon") : (tod < 0.5 ? "Night" : "Evening")
        c.textS("GULL CAY  ·  DAY " + String(day) + "  ·  " + part, right, 24, 14, CREAM, 1, FONTB)
        // a little dial: sky above the line, night below, the sun or moon riding round it
        let title = "GULL CAY  ·  DAY " + String(day) + "  ·  " + part
        let dx = right - textW(title, 14, FONTB) - 16, dy = 19.0
        c.circ(dx, dy + 1, 10, Col(0x000000, 0.3))
        c.arcFill(dx, dy, 9, PI, 2 * PI, Col(0x6aa8d8))
        c.arcFill(dx, dy, 9, 0, PI, Col(0x14203a))
        c.R(dx - 9, dy - 0.4, 18, 0.8, Col(0xffffff, 0.35))
        c.circStroke(dx, dy, 9, 1, GOLD2.alpha(0.7))
        let ang = (tod - 0.25) * 2 * PI + PI
        let isDay = L > 0.5
        c.circ(dx + cos(ang) * 6, dy + sin(ang) * 6, 2.6, isDay ? Col(0xffd24a) : Col(0xeef0e6))
        if day >= 2 || defence() > 0 {
            // shield against black sail, then how long until they come
            let def = defence(), thr = threat()
            let when = raiding ? "NOW" : (raidIn <= 0 ? "TONIGHT" : String(raidIn) + (raidIn == 1 ? " DAY" : " DAYS"))
            let weak = def < thr
            let w3 = textW(when, 12, FONTB) + 34
            var rx = right - w3
            c.RR(rx, 32, w3, 22, 11, Col(raidIn <= 1 ? 0x4a1410 : 0x08121c, 0.6))
            c.save(); c.translate(rx + 13, 43); c.scale(0.62, 0.62); drawIcon(c, "raid"); c.restore()
            c.text(when, rx + 25, 47.5, 12, raidIn <= 1 ? Col(0xffc8b8) : CREAM, -1, FONTB)
            let sd = String(def), st = String(thr)
            let w4 = textW(sd, 12, FONTB) + textW(st, 12, FONTB) + 62
            rx -= w4 + 6
            c.RR(rx, 32, w4, 22, 11, Col(0x08121c, 0.6))
            if weak { c.RRStroke(rx, 32, w4, 22, 11, 1, Col(0xff8a70, 0.5 + 0.4 * sin(T * 4))) }
            c.save(); c.translate(rx + 13, 43); c.scale(0.62, 0.62); drawIcon(c, "shield"); c.restore()
            c.text(sd, rx + 24, 47.5, 12, weak ? Col(0xffc8b8) : CREAM, -1, FONTB)
            let x2 = rx + 30 + textW(sd, 12, FONTB)
            c.save(); c.translate(x2 + 9, 43); c.scale(0.62, 0.62); drawIcon(c, "raid"); c.restore()
            c.text(st, x2 + 21, 47.5, 12, CREAM, -1, FONTB)
        }

        // a badge while the trader is in: fish fetch double
        if traderIn {
            let t = "FISH ×2"
            let tw = textW(t, 12, FONTB) + 30
            let bx = right - tw, by = 58.0
            c.RR(bx, by, tw, 22, 11, Col(0x3a2a08, 0.7))
            c.RRStroke(bx, by, tw, 22, 11, 1, GOLD.alpha(0.5 + 0.3 * sin(T * 3)))
            c.save(); c.translate(bx + 13, by + 11); c.scale(0.62, 0.62); drawIcon(c, "fish"); c.restore()
            c.text(t, bx + 24, by + 15.5, 12, GOLD, -1, FONTB)
        }
        var bannerY = H * 0.3
        if raiding && !raidDone { bannerY = max(bannerY, 58 + (raidsSeen < 3 ? 70 : 52) + 30) }
        if logT > 0 && !log.isEmpty {
            let a = min(1.0, logT)
            let maxW = min(W - 2 * pad - 60, 520.0)
            let key = log + "|" + String(Int(maxW))
            if key != logWrapKey { logWrapKey = key; logWrap = wrapText(log, maxW - 32, 14) }
            let lines = logWrap
            var widest = 0.0
            for ln in lines { widest = max(widest, textW(ln, 14)) }
            let w = widest + 36
            let h = Double(lines.count) * 18 + 12
            let y0 = raiding && !raidDone ? 140.0 : 60.0
            c.RR(W / 2 - w / 2, y0, w, h, min(15, h / 2), Col(0x050c14, 0.66 * a))
            c.RRStroke(W / 2 - w / 2, y0, w, h, min(15, h / 2), 1, GOLD2.alpha(0.45 * a))
            for (i, ln) in lines.enumerated() {
                c.text(ln, W / 2, y0 + 20 + Double(i) * 18, 14, CREAM.alpha(a))
            }
            bannerY = max(bannerY, y0 + h + 30)
        }
        if bannerT > 0 {
            let a = min(1.0, bannerT)
            // a dark ribbon with gold rules, fading out at both ends
            let bw = textW(banner, 26, FONTB) + 120
            let bx0 = W / 2 - bw / 2, bx1 = W / 2 + bw / 2
            c.linear(bx0, bannerY - 29, bw, 42, bx0, 0, bx1, 0, [(0, Col(0x050c14, 0)), (0.22, Col(0x050c14, 0.62 * a)), (0.78, Col(0x050c14, 0.62 * a)), (1, Col(0x050c14, 0))])
            c.linear(bx0, bannerY - 29, bw, 1.2, bx0, 0, bx1, 0, [(0, GOLD.alpha(0)), (0.5, GOLD.alpha(0.85 * a)), (1, GOLD.alpha(0))])
            c.linear(bx0, bannerY + 12, bw, 1.2, bx0, 0, bx1, 0, [(0, GOLD.alpha(0)), (0.5, GOLD.alpha(0.85 * a)), (1, GOLD.alpha(0))])
            c.textS(banner, W / 2, bannerY, 26, GOLD.alpha(a), 0, FONTB)
        }
    }

    // ---------- icons, drawn in gold around the origin
    func drawIcon(_ c: Canvas, _ id: String) {
        let u = 10.0
        let g = Col(0xf6dc96)
        let dark = Col(0x2a1608)
        switch id {
        case "fish":
            c.ell(-2, 0, u * 0.55, u * 0.3, g)
            c.poly(g, [u * 0.4, 0, u * 0.85, -u * 0.35, u * 0.85, u * 0.35])
            c.circ(-u * 0.4, -u * 0.08, 1.2, dark)
        case "row":
            c.poly(g, [-u * 0.8, -u * 0.1, u * 0.8, -u * 0.1, u * 0.5, u * 0.35, -u * 0.5, u * 0.35])
            c.seg(-u * 0.1, -u * 0.1, -u * 0.6, -u * 0.85, 1.6, g)
        case "skiff":
            c.poly(g, [-u * 0.8, u * 0.2, u * 0.8, u * 0.2, u * 0.5, u * 0.6, -u * 0.5, u * 0.6])
            c.poly(g, [0, u * 0.1, 0, -u * 0.9, u * 0.6, u * 0.1])
        case "ship", "wright":
            c.poly(g, [-u * 0.9, u * 0.3, u * 0.9, u * 0.3, u * 0.6, u * 0.7, -u * 0.7, u * 0.7])
            for mx in [-u * 0.35, u * 0.3] {
                c.R(mx - 0.8, -u * 0.9, 1.6, u * 1.2, g)
                c.poly(g, [mx - u * 0.3, -u * 0.7, mx + u * 0.3, -u * 0.7, mx + u * 0.25, -u * 0.2, mx - u * 0.25, -u * 0.2])
            }
        case "haul":
            c.RRStroke(-u * 0.55, -u * 0.55, u * 1.1, u * 1.1, 1, 1.6, g)
            c.seg(-u * 0.55, -u * 0.55, u * 0.55, u * 0.55, 1.6, g)
            c.seg(u * 0.55, -u * 0.55, -u * 0.55, u * 0.55, 1.6, g)
        case "market":
            for i in 0..<3 {
                c.ell(0, u * 0.35 - Double(i) * u * 0.28, u * 0.55, u * 0.22, g)
                c.ellStroke(0, u * 0.35 - Double(i) * u * 0.28, u * 0.55, u * 0.22, 1, dark)
            }
        case "rod":
            c.seg(-u * 0.6, u * 0.7, u * 0.6, -u * 0.7, 2, g)
            c.seg(u * 0.6, -u * 0.7, u * 0.6, u * 0.2, 1, g)
            c.circStroke(u * 0.5, u * 0.4, u * 0.2, 1.4, g)
        case "wheel":
            c.circStroke(0, 0, u * 0.75, 1.6, g)
            for i in 0..<4 {
                let a = Double(i) * PI / 4
                c.seg(-cos(a) * u * 0.75, -sin(a) * u * 0.75, cos(a) * u * 0.75, sin(a) * u * 0.75, 1.4, g)
            }
        case "scales":
            c.R(-1, -u * 0.8, 2, u * 1.5, g)
            c.R(-u * 0.8, -u * 0.6, u * 1.6, 1.6, g)
            for d in [-1.0, 1] {
                c.seg(d * u * 0.75, -u * 0.6, d * u * 0.75, u * 0.1, 1.2, g)
                c.arcFill(d * u * 0.75, u * 0.15, u * 0.3, 0, PI, g)
            }
        case "mate":
            c.circ(0, -u * 0.4, u * 0.3, g)
            c.pathFill(g) { p in
                p.move(to: CGPoint(x: -u * 0.6, y: u * 0.8))
                p.addQuadCurve(to: CGPoint(x: u * 0.6, y: u * 0.8), control: CGPoint(x: 0, y: -u * 0.3))
                p.closeSubpath()
            }
        case "dog":
            c.save()
            c.rotate(-0.5)
            c.R(-u * 0.6, -u * 0.14, u * 1.2, u * 0.28, g)
            for sx2 in [-1.0, 1] {
                for sy2 in [-1.0, 1] { c.circ(sx2 * u * 0.66, sy2 * u * 0.2, u * 0.24, g) }
            }
            c.restore()
        case "light":
            c.poly(g, [-u * 0.45, u * 0.85, -u * 0.26, -u * 0.35, u * 0.26, -u * 0.35, u * 0.45, u * 0.85])
            c.R(-u * 0.34, -u * 0.72, u * 0.68, u * 0.3, g)
            c.poly(g, [-u * 0.4, -u * 0.72, 0, -u * 1.02, u * 0.4, -u * 0.72])
            c.seg(u * 0.4, -u * 0.57, u * 1.05, -u * 0.8, 1.2, g)
            c.seg(u * 0.4, -u * 0.57, u * 1.05, -u * 0.34, 1.2, g)
        case "boots":
            c.pathFill(g) { p in
                p.move(to: CGPoint(x: -u * 0.35, y: -u * 0.9))
                p.addLine(to: CGPoint(x: u * 0.2, y: -u * 0.9))
                p.addLine(to: CGPoint(x: u * 0.2, y: u * 0.25))
                p.addLine(to: CGPoint(x: u * 0.85, y: u * 0.4))
                p.addLine(to: CGPoint(x: u * 0.85, y: u * 0.75))
                p.addLine(to: CGPoint(x: -u * 0.35, y: u * 0.75))
                p.closeSubpath()
            }
            c.R(-u * 0.45, -u * 0.95, u * 0.75, u * 0.2, g)
            c.R(-u * 0.35, u * 0.55, u * 1.2, u * 0.12, dark)
        case "dig":
            c.save()
            c.rotate(0.6)
            c.R(-u * 0.08, -u * 1.0, u * 0.16, u * 1.2, g)
            c.R(-u * 0.3, -u * 1.05, u * 0.6, u * 0.14, g)
            c.pathFill(g) { p in
                p.move(to: CGPoint(x: -u * 0.35, y: u * 0.2))
                p.addLine(to: CGPoint(x: u * 0.35, y: u * 0.2))
                p.addQuadCurve(to: CGPoint(x: 0, y: u * 0.95), control: CGPoint(x: u * 0.35, y: u * 0.75))
                p.addQuadCurve(to: CGPoint(x: -u * 0.35, y: u * 0.2), control: CGPoint(x: -u * 0.35, y: u * 0.75))
            }
            c.restore()
        case "look":
            c.save()
            c.rotate(-0.5)
            c.R(-u * 0.9, -u * 0.25, u * 1.1, u * 0.5, g)
            c.R(u * 0.2, -u * 0.35, u * 0.7, u * 0.7, g)
            c.restore()
        case "bait":
            c.R(-u * 0.5, -u * 0.2, u * 1.0, u * 0.8, g)
            c.arcStroke(0, -u * 0.2, u * 0.5, PI, 2 * PI, 1.6, g)
            for i in -1...1 { c.R(Double(i) * u * 0.25 - 1, -u * 0.05, 2, 2, dark) }
        case "sack":
            c.pathFill(g) { p in
                p.move(to: CGPoint(x: -u * 0.5, y: u * 0.7))
                p.addQuadCurve(to: CGPoint(x: -u * 0.2, y: -u * 0.5), control: CGPoint(x: -u * 0.7, y: -u * 0.1))
                p.addLine(to: CGPoint(x: u * 0.2, y: -u * 0.5))
                p.addQuadCurve(to: CGPoint(x: u * 0.5, y: u * 0.7), control: CGPoint(x: u * 0.7, y: -u * 0.1))
                p.closeSubpath()
            }
            c.R(-u * 0.25, -u * 0.6, u * 0.5, 2, dark)
        case "net":
            for i in -2...2 {
                let fi = Double(i)
                c.seg(fi * u * 0.3, -u * 0.7, fi * u * 0.3 + u * 0.3, u * 0.7, 1, g)
                c.seg(fi * u * 0.3, -u * 0.7, fi * u * 0.3 - u * 0.3, u * 0.7, 1, g)
            }
        case "lamp":
            c.R(-u * 0.4, -u * 0.5, u * 0.8, u * 0.9, g)
            c.R(-u * 0.15, -u * 0.8, u * 0.3, u * 0.3, g)
            c.R(-u * 0.3, u * 0.4, u * 0.6, u * 0.15, g)
            c.R(-u * 0.25, -u * 0.35, u * 0.5, u * 0.6, dark)
            c.circ(0, -u * 0.05, u * 0.15, Col(0xfff0a0))
        case "hook":
            c.seg(0, -u * 0.9, 0, u * 0.1, 2.2, g)
            c.arcStroke(-u * 0.3, u * 0.1, u * 0.3, 0, PI * 0.9, 2.2, g)
            c.circStroke(0, -u * 0.8, u * 0.18, 1.6, g)
        case "barrel":
            c.R(-u * 0.55, -u * 0.7, u * 1.1, u * 1.4, g)
            c.R(-u * 0.55, -u * 0.35, u * 1.1, 1.5, dark)
            c.R(-u * 0.55, u * 0.25, u * 1.1, 1.5, dark)
        case "cannon":
            c.save()
            c.rotate(-0.4)
            c.R(-u * 0.9, -u * 0.2, u * 1.5, u * 0.4, g)
            c.restore()
            c.circ(-u * 0.3, u * 0.4, u * 0.3, g)
            c.circ(-u * 0.3, u * 0.4, u * 0.1, dark)
        case "chart":
            c.R(-u * 0.75, -u * 0.55, u * 1.5, u * 1.1, g)
            c.curve(-u * 0.5, u * 0.3, -u * 0.1, -u * 0.5, u * 0.5, -u * 0.2, 1, dark)
            c.R(u * 0.3, -u * 0.3, 2, 2, dark)
        case "fishcart":
            c.R(-u * 0.7, -u * 0.4, u * 1.4, u * 0.6, g)
            c.circ(-u * 0.35, u * 0.5, u * 0.25, g)
            c.circ(u * 0.35, u * 0.5, u * 0.25, g)
            c.ell(-u * 0.2, -u * 0.1, u * 0.3, u * 0.14, dark)
            c.ell(u * 0.25, -u * 0.1, u * 0.3, u * 0.14, dark)
        case "bhut":
            c.R(-u * 0.6, -u * 0.1, u * 1.2, u * 0.8, g)
            c.poly(g, [-u * 0.85, -u * 0.1, 0, -u * 0.85, u * 0.85, -u * 0.1])
            c.R(-u * 0.15, u * 0.2, u * 0.3, u * 0.5, dark)
        case "saw":
            c.circStroke(0, 0, u * 0.6, 1.6, g)
            for i in 0..<8 {
                let a = Double(i) * PI / 4
                c.seg(cos(a) * u * 0.6, sin(a) * u * 0.6, cos(a + 0.3) * u * 0.9, sin(a + 0.3) * u * 0.9, 1.6, g)
            }
            c.circ(0, 0, u * 0.15, g)
        case "wheat":
            for dx in [-u * 0.45, 0, u * 0.45] {
                c.seg(dx, u * 0.8, dx, -u * 0.3, 1.6, g)
                for i in 0..<3 {
                    let yy: Double = -u * 0.3 - Double(i) * u * 0.22
                    c.ell(dx - u * 0.14, yy, u * 0.1, u * 0.16, g)
                    c.ell(dx + u * 0.14, yy, u * 0.1, u * 0.16, g)
                }
            }
        case "anvil":
            let shape: [Double] = [-0.9, -0.4, 0.7, -0.4, 0.4, 0, 0.2, 0, 0.2, 0.35, 0.6, 0.7, -0.6, 0.7, -0.2, 0.35, -0.2, 0, -0.5, -0.1]
            c.poly(g, shape.map { $0 * u })
        case "tower":
            c.R(-u * 0.5, -u * 0.8, u * 1.0, u * 0.5, g)
            c.seg(-u * 0.4, -u * 0.3, -u * 0.6, u * 0.85, 1.8, g)
            c.seg(u * 0.4, -u * 0.3, u * 0.6, u * 0.85, 1.8, g)
            c.seg(-u * 0.5, u * 0.3, u * 0.5, u * 0.3, 1.8, g)
        case "wall":
            for i in -2...2 {
                let cx: Double = Double(i) * u * 0.36
                c.poly(g, [cx - u * 0.15, u * 0.8, cx - u * 0.15, -u * 0.4, cx, -u * 0.8, cx + u * 0.15, -u * 0.4, cx + u * 0.15, u * 0.8])
            }
        case "shield":
            c.pathFill(g) { p in
                p.move(to: CGPoint(x: -u * 0.75, y: -u * 0.8))
                p.addLine(to: CGPoint(x: u * 0.75, y: -u * 0.8))
                p.addQuadCurve(to: CGPoint(x: 0, y: u * 0.95), control: CGPoint(x: u * 0.8, y: u * 0.5))
                p.addQuadCurve(to: CGPoint(x: -u * 0.75, y: -u * 0.8), control: CGPoint(x: -u * 0.8, y: u * 0.5))
            }
            c.R(-0.9, -u * 0.6, 1.8, u * 1.2, dark)
            c.R(-u * 0.5, -u * 0.2, u * 1.0, 1.8, dark)
        case "fight":
            for d in [-1.0, 1.0] {
                c.save()
                c.rotate(d * 0.75)
                c.R(-u * 0.09, -u * 1.0, u * 0.18, u * 1.35, g)
                c.R(-u * 0.32, u * 0.3, u * 0.64, u * 0.14, g)
                c.R(-u * 0.08, u * 0.44, u * 0.16, u * 0.36, Col(0xc8a060))
                c.restore()
            }
        case "raid":
            c.poly(Col(0xe8a090), [-u * 0.9, u * 0.35, u * 0.9, u * 0.35, u * 0.6, u * 0.8, -u * 0.65, u * 0.8])
            c.R(-0.9, -u * 0.95, 1.8, u * 1.3, Col(0xe8a090))
            c.poly(Col(0xe8a090), [-u * 0.6, -u * 0.8, u * 0.65, -u * 0.8, u * 0.5, u * 0.1, -u * 0.5, u * 0.1])
            c.circ(0, -u * 0.38, u * 0.2, dark)
        case "castaway":
            // a hand held up out of the waves
            c.circ(0, -u * 0.5, u * 0.26, g)
            c.seg(0, -u * 0.25, 0, u * 0.3, 2.4, g)
            c.seg(0, -u * 0.1, u * 0.55, -u * 0.75, 1.8, g)
            c.seg(0, -u * 0.1, -u * 0.5, u * 0.15, 1.8, g)
            c.curve(-u * 0.9, u * 0.5, -u * 0.45, u * 0.2, 0, u * 0.5, 1.6, g)
            c.curve(0, u * 0.5, u * 0.45, u * 0.8, u * 0.9, u * 0.5, 1.6, g)
        case "tavern":
            c.R(-u * 0.45, -u * 0.4, u * 0.75, u * 0.9, g)
            c.arcStroke(u * 0.4, 0, u * 0.25, -1.3, 1.3, 1.6, g)
            c.ell(-u * 0.08, -u * 0.45, u * 0.45, u * 0.18, Col(0xfff8e0))
        default:
            c.circ(0, 0, 3, g)
        }
    }

    // ---------- raiders' longboats pulling for the pier, and the fires they light
    func drawRaidBoats(_ c: Canvas, _ L: Double) {
        if !raiding { return }
        let k = camS
        let u = clampD(raidT / RAID_LAND, 0, 1)
        let back = clampD((raidT - RAID_END - 0.4) / (RAID_GONE - RAID_END), 0, 1)
        for i in 0..<3 {
            let fi = Double(i)
            let wx = lerp(-1000 + fi * 40, -262 - fi * 34, smooth(u)) - back * (420 + fi * 30)
            if !vis(wx, 60) { continue }
            c.save()
            c.translate(sx(wx), sy(wave(wx)) + 1)
            c.rotate(cos(wx * 0.02 + T * 1.2) * 0.05)
            c.scale(k * (back > 0 ? -1 : 1), k)
            c.pathFill(Col(0x14100c)) { p in
                p.move(to: CGPoint(x: -22, y: -6))
                p.addQuadCurve(to: CGPoint(x: 24, y: -7), control: CGPoint(x: 0, y: -8))
                p.addLine(to: CGPoint(x: 15, y: 4))
                p.addLine(to: CGPoint(x: -14, y: 4))
                p.closeSubpath()
            }
            for m in 0..<4 {
                let mx = -12 + Double(m) * 8
                c.R(mx - 1.6, -14, 3.2, 8, Col(0x1c1814))
                c.circ(mx, -16, 2.2, Col(0x2a2420))
                let sw = sin(T * 4 + fi + Double(m) * 0.2)
                c.seg(mx, -11, mx - 9 + sw * 4, 3, 1, Col(0x2a2018))
            }
            c.circ(18, -13, 2, Col(0xffb040))
            c.glow(18, -13, 16, Col(0xffa030, 0.5), Col(0xffa030, 0))
            if raidDone && lastWon {
                // beaten: they pull away with a boat afire
                for q in 0..<5 {
                    let fq = Double(q)
                    let a = (T * 1.6 + fq * 0.2 + fi).truncatingRemainder(dividingBy: 1)
                    c.ell(-8 + fq * 5 + sin(T * 7 + fq) * 1.5, -8 - a * 16, 3 - a * 2, 5 - a * 3, rgba(255, 110 + fq * 25, 30, 0.85 * (1 - a)))
                }
                for q in 0..<3 {
                    let fq = Double(q)
                    let a = (T * 0.5 + fq / 3).truncatingRemainder(dividingBy: 1)
                    c.circ(a * 14, -20 - a * 40, 5 + a * 10, Col(0x1e1a18, 0.4 * (1 - a)))
                }
                c.glow(0, -6, 30, Col(0xff8030, 0.4), Col(0xff8030, 0))
            }
            c.restore()
        }
        // a red wash over everything while the guns are speaking
        let heat = (raidDone ? max(0, 1 - (raidT - RAID_END) / 3) : clampD((raidT - RAID_LAND) / 1.5, 0, 1)) * (0.07 + 0.04 * sin(T * 9))
        c.R(-10, -10, W + 20, H + 20, Col(0xff5020, heat))
    }

    // ---------- rain now and then
    func drawWeather(_ c: Canvas, _ L: Double) {
        let rain = rainAmt
        if rain <= 0 { return }
        c.R(-10, -10, W + 20, H + 20, Col(0x3a4654, 0.22 * rain))
        let n = Int(90 * rain)
        for i in 0..<n {
            let fi = Double(i)
            let fall = (T * (1.5 + hashN(fi) * 0.6) + hashN(fi + 7)).truncatingRemainder(dividingBy: 1)
            let x = hashN(fi + 3) * (W + 80) - fall * 50
            let y = fall * (H + 40) - 20
            c.seg(x, y, x - 5, y + 14, 1, Col(0xc8dceb, 0.4))
        }
        // little crowns where drops hit the ground
        for i in 0..<Int(30 * rain) {
            let fi = Double(i)
            let u = (T * 2.2 + fi * 0.29).truncatingRemainder(dividingBy: 1)
            let wx = camX - 320 + hashN(fi * 1.7 + floor(T * 2.2 + fi * 0.29)) * 640
            if wx < 0 || wx > XEND { continue }
            let X = sx(wx), Y = sy(ground(wx))
            let a = 0.55 * (1 - u) * rain
            c.seg(X, Y, X - 2.5 * u * camS - 0.5, Y - 3 * u * camS, 0.8, Col(0xe0f0ff, a))
            c.seg(X, Y, X + 2.5 * u * camS + 0.5, Y - 3 * u * camS, 0.8, Col(0xe0f0ff, a))
        }
        // a wet sheen along the ground line
        c.R(-10, sy(ground(camX)) - 1, W + 20, 1.2, Col(0xd0e4f0, 0.12 * rain))
        // in heavy rain, lightning: a flash over everything and a bolt far out at sea
        if rain > 0.6 {
            let cyc = (T + 3.7).truncatingRemainder(dividingBy: 11)
            if cyc < 0.45 {
                let seed = floor((T + 3.7) / 11)
                let f = cyc < 0.08 ? 1 : (cyc > 0.18 && cyc < 0.24 ? 0.7 : max(0, 0.4 - cyc))
                c.R(-10, -10, W + 20, H + 20, Col(0xe8eeff, 0.35 * f * rain))
                var bx = W * (0.15 + hashN(seed) * 0.7), by = 0.0
                let bottom = sy(-30)
                c.pathStroke(Col(0xf4f6ff, 0.9 * f), 2) { p in
                    p.move(to: CGPoint(x: bx, y: by))
                    var q = 0.0
                    while by < bottom {
                        by += 14 + hashN(seed + q) * 12
                        bx += (hashN(seed + q + 50) - 0.5) * 22
                        p.addLine(to: CGPoint(x: bx, y: min(by, bottom)))
                        q += 1
                    }
                }
            }
        }
        // rings where it lands on the sea
        for i in 0..<8 {
            let fi = Double(i)
            let u = (T * 1.3 + fi * 0.37).truncatingRemainder(dividingBy: 1)
            let wx = camX - 300 + hashN(fi + floor(T * 1.3 + fi * 0.37)) * 600
            if wx > 0 && wx < XEND { continue }
            c.ellStroke(sx(wx), sy(wave(wx)), (2 + u * 7) * camS, (0.6 + u * 1.6) * camS, 1, Col(0xf0faff, 0.5 * (1 - u) * rain))
        }
    }

    // ---------- one quiet line of advice: what is worth doing next
    func advice() -> String {
        adviceX = nil
        if raiding { return "" }
        if mapX > 0 { return "Dig at the red X on the beach" }
        if castawayHere { adviceX = 215; return "Someone washed up on the beach: help them" }
        // coins piling up somewhere you have not been for a while
        let names: [String: String] = ["hut": "fisher's hut", "mill": "sawmill", "farm": "farm", "smithy": "smithy", "dock2": "east dock"]
        var bestId = "", bestG = 0
        for (id, nm) in names {
            if let g = pile[id], g > bestG, let b = bld[id], abs(px - b.x) > 200, !nm.isEmpty { bestG = g; bestId = id }
        }
        if bestG >= 15, let b = bld[bestId] {
            adviceX = b.x
            return String(bestG) + " coins waiting at the " + (names[bestId] ?? "") + ": walk past to collect"
        }
        if traderIn && fish > 0 { return "A trader is in: fish sell for double at the market today" }
        let b = boat
        if fish >= fishCap { return "Hold full: sell at the market up in town" }
        if coins < 8 && fish == 0 && !done.contains("rod") { return "Fish from the end of the pier, or haul crates by the warehouse" }
        if fish > 0 && coins < 8 && !done.contains("rod") { return "Sell your catch at the market up in town" }
        if !done.contains("rod") { return "A rod on the pier makes the fish bite faster" }
        if b == 0 { return "Save 40 coins for a rowboat at the shipwright's shed" }
        if !done.contains("hut") && !dmg.contains("hut") { return "Build the fisher's hut on the beach: coins every day" }
        if defence() < threat() && raidIn <= 2 {
            if !done.contains("tower") { return "Raiders outgun you: build the watchtower on the headland" }
            return "Raiders outgun you: stand on the pier when they land, and fight"
        }
        if b == 1 { return "Row out for bigger fish. A skiff is 150 at the shed" }
        if !dmg.isEmpty { return "A building lies burnt: rebuild it for less than it cost" }
        if b == 2 && mates < 6 { return "Buy rounds at the tavern to sign on six hands" }
        if b == 2 { return "A sloop is 300 at the shipwright's shed" }
        if mates < shipCrew { return "Your " + shipName + " needs " + String(shipCrew) + " hands: the tavern" }
        if !done.contains("mill") || !done.contains("farm") { return "The east valley has room for a sawmill and a farm" }
        // nothing pressing: point at the cheapest thing your purse can cover
        var pick: Upg? = nil
        for u in upgs where !done.contains(u.id) && req(u) && costOf(u) <= coins && abs(px - u.x) > 60 {
            if pick == nil || costOf(u) < costOf(pick!) { pick = u }
        }
        if let u = pick {
            let full = describe(u)
            var nm = full
            if let cut = full.range(of: ": ") { nm = String(full[full.startIndex..<cut.lowerBound]) }
            if !nm.isEmpty {
                adviceX = u.x
                return "You can afford: " + nm
            }
        }
        return ""
    }
    func drawAdvice(_ c: Canvas) {
        let s = advice()
        if s.isEmpty || rowPhase > 0 || logT > 0.4 { return }
        // which way the advice points, if the place is not right here
        let low = s.lowercased()
        var target: Double? = adviceX
        if target != nil { }
        else if low.contains("red x") && mapX > 0 { target = mapX }
        else if low.contains("market") || low.contains("sell") { target = 1000 }
        else if low.contains("end of the pier") { target = -222 }
        else if low.contains("rod on the pier") { target = -170 }
        else if low.contains("shipwright") || low.contains("at the shed") { target = 330 }
        else if low.contains("fisher's hut") { target = 520 }
        else if low.contains("watchtower") { target = 2275 }
        else if low.contains("tavern") { target = 1300 }
        else if low.contains("valley") { target = 2800 }
        else if low.contains("row out") { target = -196 }
        var tail = ""
        var dir = 0.0
        if let t = target, abs(t - px) > 40 {
            dir = t > px ? 1 : -1
            tail = String(Int(abs(t - px) / 10)) + " paces"
        }
        let tw2 = tail.isEmpty ? 0 : textW(tail, 11.5, FONTB) + 26
        let w = textW(s, 12.5) + 40 + tw2
        let x = W / 2 - w / 2
        let edge = max(12.0, safeL)
        let y: Double = (x < edge + 90 || x + w > W - max(12.0, safeR) - 180) ? 62.0 : 40.0
        c.RR(x, y, w, 22, 11, Col(0x050c14, 0.5))
        c.poly(GOLD.alpha(0.9), [x + 11, y + 6, x + 18, y + 11, x + 11, y + 16])
        c.text(s, x + 26, y + 15.5, 12.5, CREAM.alpha(0.92), -1)
        if dir != 0 {
            let ax = x + w - tw2 + 8, ay = y + 11
            let bob = sin(T * 5) * 1.5 * dir
            if dir > 0 {
                c.poly(GOLD, [ax + bob, ay - 5, ax + 8 + bob, ay, ax + bob, ay + 5])
                c.text(tail, ax + 13, y + 15.5, 11.5, GOLD, -1, FONTB)
            } else {
                c.poly(GOLD, [ax + 8 + bob, ay - 5, ax + bob, ay, ax + 8 + bob, ay + 5])
                c.text(tail, ax + 13, y + 15.5, 11.5, GOLD, -1, FONTB)
            }
        }
    }
}
