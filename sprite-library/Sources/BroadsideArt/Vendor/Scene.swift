// Vendored from broadside-native @ 6966c55: apps/broadside-native/Sources/Scene.swift
import CoreGraphics
import Foundation

// Sky, sea, the far hills, palms, the player and the title. The island itself is in Island.swift.

extension Game {
    func draw(_ c: Canvas) {
        c.clear(W, H)
        let L = light
        drawSky(c, L)
        if mode == .title {
            drawTitle(c, L)
            return
        }
        if mode != .island {
            drawSea(c, L)
            return
        }
        c.save()
        if shake > 0 { c.translate(rnd(-shake, shake), rnd(-shake, shake)) }
        drawRainbow(c, L)
        drawFarHills(c, L)
        drawRidge(c, L)
        drawBackSea(c, L)
        drawSeaLife(c, L)
        drawDolphins(c, L)
        drawWhale(c, L)
        drawOffshore(c, L)
        drawLand(c, L)
        drawPier(c, L)
        drawMeadow(c, L)
        drawPrints(c, L)
        drawChest(c, L)
        drawCrabs(c, L)
        drawCloudShadows(c, L)
        drawScenery(c, L)
        drawBuildings(c, L)
        drawFolkAll(c, L)
        drawRaiders(c, L)
        drawThings(c, L)
        if dog { drawDog(c, L) }
        if rowPhase == 0 { drawPerson(c, L) }
        drawFishing(c, L)
        drawJumpers(c, L)
        drawRaidBoats(c, L)
        drawFrontSea(c, L)
        drawEastSea(c, L)
        drawSparks(c)
        drawFireworks(c, L)
        drawAir(c, L)
        if L < 0.5 { c.R(-10, -10, W + 20, H + 20, Col(0x060c1c, 0.2 * (0.5 - L) / 0.5)) }
        drawWeather(c, L)
        drawNightLights(c, L)
        c.restore()
        drawForeground(c, L)
        let duskAmt = exp(-pow((L - 0.3) / 0.2, 2))
        if duskAmt > 0.02 {
            c.vfill(0, 0, W, H, [(0, Col(0xff7a3a, 0.02 * duskAmt)), (0.6, Col(0xffa050, 0.16 * duskAmt)), (1, Col(0x8a3a5a, 0.12 * duskAmt))])
        }
        if L > 0.5 {
            let sa = (tod - 0.25) * 2 * PI
            let bx = W * 0.5 - cos(sa) * W * 0.42, by = H * 0.62 - sin(sa) * H * 0.5
            c.blend(.plusLighter)
            c.glow(bx, by, H * 0.9, Col(0xfff0c8, 0.14 * (L - 0.5) * 2), Col(0xfff0c8, 0))
            c.blend(.normal)
        }
        c.vfill(0, 0, W, H * 0.22, [(0, Col(0x02060c, 0.3)), (1, Col(0x02060c, 0))])
        c.vfill(0, H * 0.8, W, H * 0.2, [(0, Col(0x02060c, 0)), (1, Col(0x02060c, 0.34))])
        c.linear(0, 0, W * 0.12, H, 0, 0, W * 0.12, 0, [(0, Col(0x02060c, 0.26)), (1, Col(0x02060c, 0))])
        c.linear(W * 0.88, 0, W * 0.12, H, W * 0.88, 0, W, 0, [(0, Col(0x02060c, 0)), (1, Col(0x02060c, 0.26))])
        drawPops(c)
        drawAdvice(c)
        drawMarkers(c)
        drawRings(c, L)
        drawPad(c)
        drawRaidGuide(c)
        drawHUD(c, L)
        drawLogPanel(c)
    }

    // ---------- sky
    func drawSky(_ c: Canvas, _ L: Double) {
        let top = dn(0x070d1c, 0x2f6ea8, L)
        let dusk = exp(-pow((L - 0.3) / 0.2, 2))
        let lowDay = Col.mix(Col(0xbfd9ea), Col(0xf2a868), dusk)
        let low = Col.mix(Col(0x1a2238), lowDay, L)
        c.vfill(0, 0, W, H, [(0, top), (0.75, low), (1, low)])
        // stars
        if L < 0.45 {
            let na = (0.45 - L) / 0.45
            for i in 0..<70 {
                let fi = Double(i)
                let x = (fi * 197.3 + Double((i * i * 31) % 113)).truncatingRemainder(dividingBy: W)
                let y = (fi * 89.7).truncatingRemainder(dividingBy: H * 0.6)
                let tw = 0.45 + 0.55 * sin(T * (1.2 + Double(i % 5) * 0.5) + fi * 1.9)
                c.R(x, y, i % 9 == 0 ? 1.6 : 1, i % 9 == 0 ? 1.6 : 1, Col(0xf0f4ff, na * tw * 0.9))
            }
        }
        // the milky way and the odd falling star
        if L < 0.3 {
            let na = (0.3 - L) / 0.3
            for i in 0..<24 {
                let fi = Double(i)
                let u = fi / 23
                c.ell(W * (0.15 + u * 0.75), H * (0.42 - u * 0.36) + sin(fi * 1.3) * 6, 46, 14, Col(0xb8c4ff, 0.035 * na))
            }
            for i in 0..<60 {
                let fi = Double(i)
                let u = hashN(fi + 50)
                c.R(W * (0.15 + u * 0.75) + (hashN(fi + 70) - 0.5) * 50, H * (0.42 - u * 0.36) + (hashN(fi + 90) - 0.5) * 26, 0.8, 0.8, Col(0xeef0ff, 0.5 * na))
            }
            let cyc = T.truncatingRemainder(dividingBy: 9)
            if cyc < 0.7 {
                let seed = floor(T / 9)
                let sx0 = W * (0.2 + hashN(seed) * 0.6), sy0 = H * (0.08 + hashN(seed + 1) * 0.2)
                let f = cyc / 0.7
                let hx = sx0 + f * 120, hy = sy0 + f * 50
                c.seg(hx - 40, hy - 17, hx, hy, 1.3, Col(0xffffff, 0.7 * na * sin(f * PI)))
                c.circ(hx, hy, 1.4, Col(0xffffff, na * sin(f * PI)))
            }
        }
        // sun and moon ride an arc across the sky
        let ang = (tod - 0.25) * 2 * PI
        let sunX = W * 0.5 - cos(ang) * W * 0.42
        let sunY = H * 0.62 - sin(ang) * H * 0.5
        if sunY < H * 0.7 {
            // low sun swells and reddens
            let lowSun = clampD((sunY - H * 0.25) / (H * 0.45), 0, 1)
            let sunCol = Col.mix(Col(0xfff3c8), Col(0xffa060), lowSun)
            // soft rays turning slowly
            c.blend(.plusLighter)
            for r in 0..<10 {
                let fr = Double(r)
                let a0 = fr / 10 * 2 * PI + T * 0.03
                let len = (90 + 40 * sin(T * 0.4 + fr * 1.7)) * (0.7 + 0.3 * L)
                c.poly(sunCol.alpha(0.016 * L + 0.008), [sunX, sunY, sunX + cos(a0 - 0.035) * len, sunY + sin(a0 - 0.035) * len, sunX + cos(a0 + 0.035) * len, sunY + sin(a0 + 0.035) * len])
            }
            c.blend(.normal)
            c.glow(sunX, sunY, 120 + lowSun * 60, sunCol.alpha(0.5 * L + 0.15), sunCol.alpha(0))
            c.glow(sunX, sunY, 34, Col(0xffffff, 0.5), Col(0xffffff, 0))
            c.circ(sunX, sunY, 15 + lowSun * 4, sunCol)
        }
        let moonX = W * 0.5 + cos(ang) * W * 0.42
        let moonY = H * 0.62 + sin(ang) * H * 0.5
        if moonY < H * 0.7 {
            c.glow(moonX, moonY, 70, Col(0xc8dcff, 0.22), Col(0xc8dcff, 0))
            c.circ(moonX, moonY, 12, Col(0xf0f0e6))
            c.circ(moonX - 4, moonY + 2, 2.2, Col(0xc8c8bc, 0.7))
            c.circ(moonX - 6.5, moonY - 4, 1.4, Col(0xc8c8bc, 0.6))
            c.circ(moonX + 5, moonY - 3, 11, dn(0x070d1c, 0x2f6ea8, L))
        }
        // clouds drifting: lit tops, shaded flat bases, opaque so lobes merge
        let skyH = H * 0.75
        let skyAt = { (y: Double) -> Col in Col.mix(top, low, clampD(y / skyH, 0, 1)) }
        // high thin streaks first
        for i in 0..<4 {
            let fi = Double(i)
            let span = W + 600
            let cx = (fi * 523 + T * 2.2 - camX * 0.03).truncatingRemainder(dividingBy: span)
            let x = (cx < 0 ? cx + span : cx) - 300
            let y = H * (0.06 + 0.05 * Double(i % 3))
            let col = Col.mix(Col(0x3a4466), Col.mix(Col(0xffffff), Col(0xffc890), dusk), L).alpha(0.16 + 0.1 * L)
            for j in 0..<4 {
                let fj = Double(j)
                c.ell(x + fj * 46, y + sin(fj * 1.7 + fi) * 3, 70 - fj * 9, 3.2, col)
            }
        }
        for i in 0..<6 {
            let fi = Double(i)
            let span = W + 400
            let cx = (fi * 397 + T * (5 + fi * 1.3) - camX * 0.08).truncatingRemainder(dividingBy: span)
            let x = (cx < 0 ? cx + span : cx) - 200
            let y = H * (0.10 + 0.07 * Double(i % 4))
            let sc = 0.7 + 0.25 * Double(i % 3)
            let lit = Col.mix(Col(0x2e3858), Col.mix(Col(0xffffff), Col(0xffd6a6), dusk * 0.8), L)
            let shade = Col.mix(Col(0x1a2034), Col.mix(Col(0xb6c4d8), Col(0xb07a86), dusk), L)
            let sky = skyAt(y)
            let body = Col.mix(sky, Col.mix(shade, lit, 0.55), 0.82)
            let base = Col.mix(sky, shade, 0.8)
            let hi = Col.mix(sky, lit, 0.95)
            let n = 4 + i % 3
            // flat shaded base
            c.ell(x, y + 8 * sc, (26 + Double(n) * 17) * sc, 9 * sc, base)
            for j in 0..<n {
                let fj = Double(j) - Double(n - 1) / 2
                let r = (20 + 9 * cos(fj * 0.9) + 5 * hashN(fi * 7 + Double(j))) * sc
                c.ell(x + fj * 26 * sc, y - abs(cos(fj * 0.7)) * 6 * sc, r * 1.15, r * 0.82, body)
            }
            for j in 0..<n {
                let fj = Double(j) - Double(n - 1) / 2
                let r = (20 + 9 * cos(fj * 0.9) + 5 * hashN(fi * 7 + Double(j))) * sc
                c.ell(x + fj * 26 * sc - r * 0.18, y - abs(cos(fj * 0.7)) * 6 * sc - r * 0.3, r * 0.7, r * 0.45, hi)
            }
            // moonlight silvering the tops at night; the low sun firing the bellies at dusk
            if L < 0.35 {
                let m = (0.35 - L) / 0.35
                for j in 0..<n {
                    let fj = Double(j) - Double(n - 1) / 2
                    let r = (20 + 9 * cos(fj * 0.9) + 5 * hashN(fi * 7 + Double(j))) * sc
                    c.arcStroke(x + fj * 26 * sc, y - abs(cos(fj * 0.7)) * 6 * sc, r * 0.95, PI * 1.15, PI * 1.85, 1.4, Col(0xc8d4f0, 0.35 * m))
                }
            }
            if dusk > 0.05 {
                c.ell(x, y + 6 * sc, (24 + Double(n) * 16) * sc, 6 * sc, Col(0xff8a50, 0.45 * dusk))
            }
        }
    }

    /// After the rain clears, a rainbow stands over the far hills for a while.
    func drawRainbow(_ c: Canvas, _ L: Double) {
        let ph = T * 0.021 - 1.5
        let sv = sin(ph)
        if cos(ph) >= 0 || sv > 0.84 || sv < 0.5 || L < 0.55 { return }
        let amt = sin((0.84 - sv) / 0.34 * PI) * (L - 0.55) / 0.45
        let cx = W * 0.62 - camX * camS * 0.02, cy = sy(-55) + H * 0.1
        let R = H * 0.62
        let bands: [UInt32] = [0xff4a3a, 0xff9a3a, 0xffe85a, 0x6ae06a, 0x4aa8ff, 0x7a5aff]
        for (i, b) in bands.enumerated() {
            c.arcStroke(cx, cy, R - Double(i) * 4.5, PI * 1.08, PI * 1.92, 4.6, Col(b, 0.13 * amt))
        }
        c.arcStroke(cx, cy, R + 10, PI * 1.1, PI * 1.9, 14, Col(0xffffff, 0.03 * amt))
    }

    func drawFarHills(_ c: Canvas, _ L: Double) {
        let horizon = sy(-55)
        // pale mountains behind everything, with the light on one flank
        let mpar = camX * 0.14
        let sky = dn(0x0b1a30, 0x7fa0c0, L)
        for m in 0..<7 {
            let fm = Double(m)
            let X = (fm * 520 + 200 - mpar) * camS * 0.6
            let mw = (300 + Double((m * 71) % 140)) * camS * 0.6
            let mh = (86 + Double((m * 53) % 60)) * camS * 0.6
            if X < -mw || X > W + mw { continue }
            let body = Col.mix(dn(0x121c28, 0x6a8296, L), sky, 0.68)
            c.poly(body, [X - mw, horizon, X - mw * 0.2, horizon - mh * 0.72, X, horizon - mh, X + mw * 0.26, horizon - mh * 0.6, X + mw, horizon])
            c.poly(Col(0xffffff, 0.1 * L), [X, horizon - mh, X - mw * 0.2, horizon - mh * 0.72, X - mw, horizon, X - mw * 0.3, horizon, X - mw * 0.05, horizon - mh * 0.5])
            c.poly(Col(0x000000, 0.08), [X, horizon - mh, X + mw * 0.26, horizon - mh * 0.6, X + mw, horizon, X + mw * 0.2, horizon])
            // gullies running down from the summit
            for g in 0..<4 {
                let fg = Double(g)
                let gx = X + (fg - 1.5) * mw * 0.12
                c.seg(X + (fg - 1.5) * mw * 0.03, horizon - mh * (0.92 - fg * 0.04), gx + (fg - 1.5) * mw * 0.1, horizon - mh * 0.18, 1, Col(0x000000, 0.06))
            }
            // snow on the tallest peaks, pink at dusk
            if mh > 118 * camS * 0.6 {
                let snow = Col.mix(Col.mix(Col(0x3a4458), Col(0xf4f6fa), L), Col(0xffc8b0), exp(-pow((L - 0.35) / 0.18, 2)) * 0.6)
                let k1 = 0.22
                c.poly(Col.mix(snow, sky, 0.35), [X, horizon - mh, X - mw * 0.2 * k1 / 0.28, horizon - mh * (1 - k1), X - mw * 0.06, horizon - mh * (1 - k1 * 0.7), X + mw * 0.02, horizon - mh * (1 - k1 * 1.05), X + mw * 0.08, horizon - mh * (1 - k1 * 0.8), X + mw * 0.26 * k1 / 0.4, horizon - mh * (1 - k1)])
            }
        }
        for layer in 0..<2 {
            let fl = Double(layer)
            let par = camX * (0.3 + fl * 0.2)
            let col = Col.mix(dn(0x101a20, 0x4a6a5a, L), dn(0x0b1a30, 0x7fa0c0, L), layer == 0 ? 0.6 : 0.35)
            let amp = (layer == 0 ? 100.0 : 60.0) * camS * (0.7 + fl * 0.3)
            c.pathFill(col) { p in
                p.move(to: CGPoint(x: -10, y: horizon))
                var x = -10.0
                while x <= self.W + 10 {
                    let wx = x / self.camS + par
                    let hh = 0.55 + 0.3 * sin(wx * 0.004 + fl) + 0.12 * sin(wx * 0.013) + 0.18 * sin(wx * 0.0021 + fl * 2)
                    p.addLine(to: CGPoint(x: x, y: horizon - amp * hh))
                    x += 16
                }
                p.addLine(to: CGPoint(x: self.W + 10, y: horizon))
                p.closeSubpath()
            }
            // forest along the nearer ridge: rows of rounded crowns
            if layer == 1 {
                let crown = Col.mix(col, dn(0x0a120e, 0x2e4a3a, L), 0.4)
                var x = -10.0
                var n = 0.0
                while x <= W + 10 {
                    let wx = x / camS + par
                    let hh = 0.55 + 0.3 * sin(wx * 0.004 + fl) + 0.12 * sin(wx * 0.013) + 0.18 * sin(wx * 0.0021 + fl * 2)
                    let hv = hashN(floor(wx / 6))
                    let r = (1.8 + hv * hv * 4.5) * camS
                    c.ell(x, horizon - amp * hh + r * 0.55, r * 1.2, r, crown.alpha(0.55 + hv * 0.35))
                    x += (4 + hashN(floor(wx / 6) + 3) * 6) * camS
                    n += 1
                }
            }
        }
        // haze along the horizon
        c.vfill(0, horizon - 60 * camS, W, 70 * camS, [(0, Col(0xe6ecf0, 0)), (0.8, Col(0xe6ecf0, 0.10 + 0.2 * L)), (1, Col(0xe6ecf0, 0))])
    }

    // ---------- sea
    func drawBackSea(_ c: Canvas, _ L: Double) {
        let y0 = sy(-50)
        c.vfill(0, y0, W, H - y0, [(0, dn(0x12303e, 0x6aa8b4, L)), (0.1, dn(0x0e2733, 0x3f8c9c, L)), (0.5, dn(0x0c2430, 0x2a7286, L)), (1, dn(0x0b202c, 0x1f5868, L))])
        c.R(0, y0, W, 1.2, Col(0xffffff, 0.22 * L + 0.05))
        // the road of light under the sun or the moon
        let ang = (tod - 0.25) * 2 * PI
        let day = sin(ang) > 0
        let lx: Double = day ? W * 0.5 - cos(ang) * W * 0.42 : W * 0.5 + cos(ang) * W * 0.42
        let road = day ? Col(0xfff0c0) : Col(0xd8e6ff)
        for i in 0..<16 {
            let fi = Double(i)
            let yy = y0 + 2 + fi * fi * 0.42 * camS
            let half = (5 + fi * 3.4) * camS * (0.55 + 0.45 * sin(T * 2.1 + fi * 1.7))
            c.R(lx - half + sin(T * 0.9 + fi * 0.8) * 5, yy, half * 2, 1.3, road.alpha((day ? 0.3 : 0.18) * (1 - fi / 18)))
        }
        // haze where the sea meets the sky, and the sky mirrored just below it
        c.vfill(0, y0 - 14, W, 16, [(0, Col.mix(dn(0x1a2238, 0xcfe2ec, L), Col(0xf2b070), exp(-pow((L - 0.3) / 0.2, 2))).alpha(0)), (1, Col.mix(dn(0x1a2238, 0xcfe2ec, L), Col(0xf2b070), exp(-pow((L - 0.3) / 0.2, 2))).alpha(0.45))])
        c.vfill(0, y0, W, 22 * camS, [(0, dn(0x2a3a58, 0xa8cfdc, L).alpha(0.4)), (1, dn(0x2a3a58, 0xa8cfdc, L).alpha(0))])
        // at sunrise and sunset the bay takes the colour of the sky
        let duskSea = exp(-pow((L - 0.3) / 0.18, 2))
        if duskSea > 0.03 {
            c.vfill(0, y0, W, 90 * camS, [(0, Col(0xff9a5a, 0.32 * duskSea)), (0.5, Col(0xd8607a, 0.14 * duskSea)), (1, Col(0xd8607a, 0))])
        }
        // glints dancing on the water, thickest in the road of light
        for i in 0..<60 {
            let fi = Double(i)
            let tw = sin(T * (2.5 + hashN(fi) * 3) + fi * 2.3)
            if tw < 0.55 { continue }
            let depth = hashN(fi + 11)
            let yy = y0 + 3 + depth * depth * 70 * camS
            let near = hashN(fi + 4) < 0.6
            let xx = near ? lx + (hashN(fi + 7) - 0.5) * (30 + depth * 120) * camS : hashN(fi + 9) * W
            let a = (tw - 0.55) / 0.45 * (near ? 0.85 : 0.35) * (day ? (0.3 + 0.7 * L) : 0.45)
            let len = (1.5 + depth * 3.5) * camS
            c.R(xx - len, yy, len * 2, 1, road.alpha(a))
            if near && tw > 0.93 { c.R(xx - 0.5, yy - len * 0.6, 1, len * 1.2 + 1, road.alpha(a * 0.7)) }
        }
        // whitecaps breaking out on the open water, more of them when the weather turns
        let wind = 0.35 + rainAmt * 0.65
        for i in 0..<Int(18 * wind) {
            let fi = Double(i)
            let life = (T * (0.35 + hashN(fi) * 0.3) + hashN(fi + 13)).truncatingRemainder(dividingBy: 1)
            if life > 0.45 { continue }
            let e = life / 0.45
            let seed = floor(T * (0.35 + hashN(fi) * 0.3) + hashN(fi + 13))
            let depth = hashN(fi + seed * 3.3)
            let xx = hashN(fi * 2.7 + seed) * W
            let yy = y0 + 4 + depth * depth * 60 * camS
            let w = (3 + depth * 9) * camS * (0.6 + sin(e * PI) * 0.6)
            c.ell(xx + e * 6, yy, w, 0.9 * camS * (0.5 + depth), Col(0xf6fbff, 0.5 * sin(e * PI) * (0.4 + 0.6 * L)))
        }
        // crests rolling in
        for i in 0..<34 {
            let fi = Double(i)
            let ph = (T * 0.05 + hashN(fi + 2)).truncatingRemainder(dividingBy: 1)
            let wy = -44 + ph * 40
            var X = ((hashN(fi) * 1400 - camX * (0.5 + ph * 0.5)) * camS).truncatingRemainder(dividingBy: W + 120)
            if X < 0 { X += W + 120 }
            let len = (8 + hashN(fi + 5) * 18) * camS * (0.5 + ph)
            c.curve(X - 60, sy(wy), X - 60 + len / 2, sy(wy) - 1.6 * camS, X - 60 + len, sy(wy), 1.1, Col(0xf0faff, 0.3 * sin(ph * PI) * (0.4 + 0.6 * L)))
        }
        for layer in 0..<3 {
            let fl = Double(layer)
            let base = -34 + fl * 10
            c.pathStroke(Col(0xe1f2f6, 0.10 + 0.16 * L), 1.2) { p in
                var x = -10.0
                var first = true
                while x <= self.W + 10 {
                    let wx = (x - self.W / 2) / self.camS + self.camX
                    let y = base + (3 + fl) * sin(wx * (0.012 + fl * 0.003) + self.T * (0.5 + fl * 0.2) + fl * 2)
                    let pt = CGPoint(x: x, y: self.sy(y))
                    if first { p.move(to: pt); first = false } else { p.addLine(to: pt) }
                    x += 10
                }
            }
        }
    }
    func drawSeaLife(_ c: Canvas, _ L: Double) {
        let k = camS
        // sun glints across the back sea
        for i in 0..<26 {
            let fi = Double(i)
            let tw = sin(T * (1.4 + hashN(fi) * 2) + fi * 2.1)
            if tw < 0.3 { continue }
            let X = (hashN(fi + 5) * (W + 200) - camX * 0.4 * k).truncatingRemainder(dividingBy: W + 200)
            let xx = X < 0 ? X + W + 200 : X
            c.R(xx - 100, sy(-46 + hashN(fi + 9) * 40), (6 + hashN(fi + 3) * 12) * k, 1.1, Col(0xfff6d8, (tw - 0.3) * 0.5 * L))
        }
        // a merchantman crossing the horizon
        let span = W + 300
        var mx = (T * 5 - camX * 0.25 * k).truncatingRemainder(dividingBy: span)
        if mx < 0 { mx += span }
        mx -= 150
        let my = sy(-50)
        let col = dn(0x0a1420, 0x4a6274, L)
        c.poly(col, [mx - 16 * k, my - 4 * k, mx + 18 * k, my - 4 * k, mx + 13 * k, my, mx - 13 * k, my])
        c.poly(col, [mx - 8 * k, my - 5 * k, mx - 9 * k, my - 20 * k, mx + 1 * k, my - 5 * k])
        c.poly(col, [mx + 3 * k, my - 5 * k, mx + 2 * k, my - 24 * k, mx + 13 * k, my - 5 * k])
        // dolphins off the pier, now and then
        let cyc = (T * 0.07).truncatingRemainder(dividingBy: 1)
        if cyc < 0.18 && rowPhase == 0 {
            let n = Int(T * 0.07)
            for d in 0..<2 {
                let u = cyc / 0.18 * 1.3 - Double(d) * 0.3
                if u < 0 || u > 1 { continue }
                let wx = -430 - Double((n * 61) % 120) + u * 46 - Double(d) * 18
                if !vis(wx, 40) { continue }
                c.save()
                c.translate(sx(wx), sy(wave(wx) - sin(u * PI) * 18))
                c.rotate(-cos(u * PI) * 0.9)
                c.scale(k, k)
                c.pathFill(lc(0x5a7a8e)) { p in
                    p.move(to: CGPoint(x: -11, y: 0))
                    p.addQuadCurve(to: CGPoint(x: 11, y: -1), control: CGPoint(x: 0, y: -8))
                    p.addQuadCurve(to: CGPoint(x: -11, y: 0), control: CGPoint(x: 0, y: 4))
                }
                c.poly(lc(0x5a7a8e), [-1, -4, 1, -8.5, 4, -3.4])
                c.poly(lc(0x5a7a8e), [-10, 0, -15, -3.5, -14, 2.5])
                c.restore()
                if u < 0.12 || u > 0.88 { c.ellStroke(sx(wx), sy(wave(wx)), 10 * k, 2.4 * k, 1, Col(0xf0faff, 0.6)) }
            }
        }
    }
    func drawFrontSea(_ c: Canvas, _ L: Double) {
        let wx0 = (0 - W / 2) / camS + camX - 20
        let wx1 = (W - W / 2) / camS + camX + 20
        let shore = 6.0
        if wx0 > shore { return }
        let right = min(wx1, shore)
        let top = sy(-4), bot = H + 2
        c.pathGrad(top, bot, [(0, dn(0x12303e, 0x2f8a96, L).alpha(0.9)), (1, dn(0x081822, 0x15485a, L).alpha(0.94))]) { p in
            p.move(to: CGPoint(x: self.sx(wx0), y: bot))
            var x = wx0
            while x <= right {
                p.addLine(to: CGPoint(x: self.sx(x), y: self.sy(self.wave(x))))
                x += 8
            }
            p.addLine(to: CGPoint(x: self.sx(right), y: self.sy(self.wave(right))))
            p.addLine(to: CGPoint(x: self.sx(right + 26), y: bot))
            p.closeSubpath()
        }
        c.pathStroke(Col(0xdcf0f5, 0.3 + 0.3 * L), 2) { p in
            var x = wx0
            var first = true
            while x <= right {
                let pt = CGPoint(x: self.sx(x), y: self.sy(self.wave(x)))
                if first { p.move(to: pt); first = false } else { p.addLine(to: pt) }
                x += 8
            }
        }
        // light bands under the surface
        for b in 1...5 {
            let fb = Double(b)
            let dep = fb * fb * 2.2 + 6
            c.pathStroke(Col(0x96dce1, (0.16 - fb * 0.02) * (0.4 + 0.6 * L)), 1.3) { p in
                var x = wx0
                var first = true
                while x <= right - fb * 6 {
                    let y = self.wave(x - fb * 14) * (1 - fb * 0.12) + dep + sin(x * 0.02 + self.T * 0.6 + fb) * 2
                    let pt = CGPoint(x: self.sx(x), y: self.sy(y))
                    if first { p.move(to: pt); first = false } else { p.addLine(to: pt) }
                    x += 16
                }
            }
        }
        // dappled light just under the surface
        for i in 0..<26 {
            let fi = Double(i)
            let wx = wx0 + hashN(fi + 31) * (right - wx0)
            let d = 6 + hashN(fi + 37) * 30
            let a = (0.5 + 0.5 * sin(T * 1.4 + fi * 2.1)) * 0.12 * (0.3 + 0.7 * L)
            c.ell(sx(wx + sin(T * 0.7 + fi) * 6), sy(wave(wx) + d), (5 + hashN(fi) * 7) * camS, 1.2 * camS, Col(0xbff0f0, a))
        }
        // a wash that runs up the sand and slides back
        let run = 0.5 + 0.5 * sin(T * 0.9)
        let wash = shore + run * 14
        c.pathFill(Col(0xd8f0f0, 0.22 * (1 - run * 0.5))) { p in
            p.move(to: CGPoint(x: self.sx(shore - 6), y: self.sy(self.wave(shore - 6))))
            p.addQuadCurve(to: CGPoint(x: self.sx(wash), y: self.sy(self.groundLand(wash)) + 1), control: CGPoint(x: self.sx((shore + wash) / 2), y: self.sy(self.groundLand((shore + wash) / 2)) - 2))
            p.addLine(to: CGPoint(x: self.sx(wash), y: self.sy(self.groundLand(wash)) + 3))
            p.addLine(to: CGPoint(x: self.sx(shore - 6), y: self.sy(self.wave(shore - 6)) + 3))
            p.closeSubpath()
        }
        c.curve(sx(shore - 4), sy(wave(shore - 4)), sx((shore + wash) / 2), sy(groundLand((shore + wash) / 2)) - 1.5, sx(wash), sy(groundLand(wash)), 1.4, Col(0xffffff, 0.55 * (1 - run * 0.6)))
        // foam where the water meets the sand
        let fx = sx(shore), fy = sy(wave(shore))
        for i in 0..<5 {
            let fi = Double(i)
            c.ell(fx - 8 * camS + fi * 6 * camS, fy + 2 + sin(T * 2 + fi) * 1.5, 7 * camS, 1.8 * camS, Col(0xf0faff, 0.45 + 0.2 * sin(T * 2 + fi)))
        }
    }

    // ---------- wildflowers and tall grass on the turf, swaying in the wind
    func drawMeadow(_ c: Canvas, _ L: Double) {
        let k = camS
        let petals: [UInt32] = [0xf4e04a, 0xf6f2ea, 0xe86a8a, 0xb07ae0, 0xf2903a]
        for i in 0..<160 {
            let fi = Double(i)
            let wx = 620 + hashN(fi + 400) * 2760
            if wx > 880 && wx < 1720 { continue }   // the town streets stay clear
            if !vis(wx, 10) { continue }
            let gy = ground(wx)
            let X = sx(wx), Y = sy(gy) + 1
            let sway = sin(T * 1.6 + wx * 0.05) * 2.2 + sin(T * 0.5 + fi) * 1.2
            let h = (5 + hashN(fi + 500) * 9) * k
            if i % 3 == 0 {
                // a flower on a thin stem
                let tx = X + sway * k * 0.6, ty = Y - h
                c.curve(X, Y, X + sway * k * 0.2, Y - h * 0.5, tx, ty, 0.7 * k, dn(0x0e1a0a, 0x3c6a2a, L))
                let pc = Col(petals[i % 5])
                let col = Col.mix(Col(0x1a1e2a), pc, L)
                for q in 0..<5 {
                    let a = Double(q) / 5 * 2 * PI
                    c.circ(tx + cos(a) * 1.3 * k, ty + sin(a) * 1.3 * k, 1.1 * k, col)
                }
                c.circ(tx, ty, 0.8 * k, Col.mix(Col(0x1a1408), Col(0x8a5a12), L))
            } else {
                // a clump of tall grass
                for b in 0..<4 {
                    let fb = Double(b) - 1.5
                    let hb = h * (0.8 + 0.25 * cos(fb))
                    c.curve(X + fb * 1.4 * k, Y, X + fb * 2 * k + sway * k * 0.3, Y - hb * 0.6, X + fb * 3 * k + sway * k, Y - hb, 0.8 * k, dn(0x0c160a, b % 2 == 0 ? 0x5a8a3a : 0x7aa04a, L))
                }
            }
        }
    }

    /// A pod of dolphins arcing out of the water now and then, off the pier and off the east cove.
    func drawDolphins(_ c: Canvas, _ L: Double) {
        if L < 0.2 { return }
        let k = camS
        let cyc = 14.0
        let ph = T.truncatingRemainder(dividingBy: cyc)
        if ph > 4 { return }
        let seed = floor(T / cyc)
        let west = hashN(seed) < 0.6
        let base = west ? -480 - hashN(seed + 1) * 300 : 3560 + hashN(seed + 1) * 200
        let dir: Double = hashN(seed + 2) < 0.5 ? -1 : 1
        for d in 0..<3 {
            let fd = Double(d)
            let t = ph - fd * 0.45
            // each dolphin makes two leaps
            let leap = t.truncatingRemainder(dividingBy: 1.6)
            if t < 0 || t > 3.2 || leap > 1.1 { continue }
            let f = leap / 1.1
            let wx = base + dir * (t * 40 + fd * 18)
            if !vis(wx, 30) { continue }
            let surf = sy(wave(wx))
            let X = sx(wx), Y = surf - sin(f * PI) * 16 * k
            let ang = atan2(-cos(f * PI) * 16 * PI, 40 * 1.1) * -1
            c.save()
            c.translate(X, Y)
            c.scale(dir, 1)
            c.rotate(ang * 0.8)
            let body = Col.mix(Col(0x1a2430), Col(0x6a7e90), L)
            c.ell(0, 0, 9 * k, 2.6 * k, body)
            c.ell(1 * k, 1 * k, 7 * k, 1.2 * k, Col.mix(Col(0x2a3440), Col(0xc8d4dc), L))
            c.poly(body, [-1 * k, -2 * k, -4 * k, -6 * k, 2 * k, -2.4 * k])
            c.poly(body, [-8.5 * k, 0, -12 * k, -2.6 * k, -11 * k, 0, -12 * k, 2.6 * k])
            c.ell(9.5 * k, 0.4 * k, 2 * k, 0.9 * k, body)
            c.restore()
            // splash going in and coming out
            if f < 0.15 || f > 0.85 {
                let e = f < 0.15 ? f / 0.15 : (f - 0.85) / 0.15
                c.ellStroke(X, surf + 1, (4 + e * 10) * k, (1 + e * 1.5) * k, 1, Col(0xf0faff, 0.7 * (1 - e)))
                for q in 0..<4 {
                    let fq = Double(q) - 1.5
                    c.circ(X + fq * 3 * k * (1 + e), surf - sin(e * PI) * (5 + abs(fq)) * k, 0.9 * k, Col(0xf0faff, 0.8 * (1 - e)))
                }
            }
        }
    }

    /// Small fish leaping off the pier end, where you cast: more of them with bait out, in rain and in fog.
    func drawJumpers(_ c: Canvas, _ L: Double) {
        if raiding { return }
        let k = camS
        var lively = 1.0
        if done.contains("bait") { lively += 0.6 }
        if rainAmt > 0.3 || fogAmt > 0.3 { lively += 0.6 }
        for j in 0..<2 {
            let fj = Double(j)
            let cyc = (6.5 + fj * 2.3) / lively
            let tt = T + fj * 3.1
            let ph = tt.truncatingRemainder(dividingBy: cyc)
            if ph > 0.8 { continue }
            let seed = floor(tt / cyc) + fj * 17
            let wx0 = -440 + hashN(seed) * 180
            if !vis(wx0, 30) { continue }
            let dir: Double = hashN(seed + 1) < 0.5 ? -1 : 1
            let f = ph / 0.8
            let wx = wx0 + dir * f * 16
            let surf = sy(wave(wx))
            let X = sx(wx), Y = surf - sin(f * PI) * 11 * k
            c.save()
            c.translate(X, Y)
            c.scale(dir, 1)
            c.rotate(-cos(f * PI) * 0.9)
            let body = Col.mix(Col(0x3a4a5a), Col(0xd4e8f2), L)
            c.ell(0, 0, 3.6 * k, 1.3 * k, body)
            c.poly(body, [-3 * k, 0, -5.4 * k, -1.6 * k, -5.4 * k, 1.6 * k])
            c.ell(0.4 * k, -0.4 * k, 2 * k, 0.4 * k, Col(0xffffff, 0.2 + 0.5 * L))
            c.restore()
            if f < 0.2 || f > 0.8 {
                let e = f < 0.2 ? f / 0.2 : (f - 0.8) / 0.2
                c.ellStroke(X, surf + 1, (2 + e * 7) * k, (0.6 + e * 1.2) * k, 1, Col(0xf0faff, 0.7 * (1 - e)))
            }
        }
    }

    /// Dark clumps of foliage right in front of the lens, sliding past faster than the world:
    /// they give the island depth. Only on land, and kept low.
    func drawForeground(_ c: Canvas, _ L: Double) {
        let par = 1.45
        let col = Col.mix(Col(0x02050a), Col(0x0e1a10), L)
        for i in 0..<9 {
            let fi = Double(i)
            let wx = 520 + fi * 360 + hashN(fi) * 120
            let X = W / 2 + (wx - camX) * camS * par
            if X < -120 || X > W + 120 { continue }
            let base = H + 6
            let tall = (30 + hashN(fi + 5) * 26) * camS
            let sway = sin(T * 1.1 + fi) * 4
            c.pathFill(col.alpha(0.88)) { p in
                p.move(to: CGPoint(x: X - 70, y: base))
                for b in 0..<9 {
                    let fb = Double(b) - 4
                    let bx = X + fb * 14
                    let h2 = tall * (1 - abs(fb) / 6) * (0.7 + 0.3 * hashN(fi * 9 + fb))
                    p.addQuadCurve(to: CGPoint(x: bx + sway * (1 - abs(fb) / 6) + fb * 3, y: base - h2), control: CGPoint(x: bx - 6, y: base - h2 * 0.5))
                    p.addQuadCurve(to: CGPoint(x: bx + 7, y: base), control: CGPoint(x: bx + 4, y: base - h2 * 0.4))
                }
                p.addLine(to: CGPoint(x: X + 70, y: base))
                p.closeSubpath()
            }
        }
    }

    /// The dug-up sea chest, lid thrown back and gold catching the light, for a few seconds.
    func drawChest(_ c: Canvas, _ L: Double) {
        if chestT <= 0 || !vis(chestX, 30) { return }
        let k = camS
        let rise = smooth(min(1, (4 - chestT) / 0.5))
        let fade = min(1, chestT)
        let X = sx(chestX), Y = sy(groundLand(chestX)) - rise * 2 * k
        c.alpha(fade)
        c.ell(X, Y + 1 * k, 12 * k, 2 * k, Col(0x5a4220, 0.5))
        c.glow(X, Y - 10 * k, 30 * k, Col(0xffe08a, 0.6), Col(0xffe08a, 0))
        c.R(X - 9 * k, Y - 9 * k, 18 * k, 9 * k, lc(0x6a4424))
        c.R(X - 9 * k, Y - 9 * k, 18 * k, 1.4 * k, lc(0xc8a050))
        c.R(X - 9 * k, Y - 4 * k, 18 * k, 1.2 * k, lc(0x3a2412))
        c.R(X - 1.2 * k, Y - 6 * k, 2.4 * k, 3 * k, lc(0xd8b86a))
        // the lid, thrown back
        c.poly(lc(0x5a3a1c), [X - 9 * k, Y - 9 * k, X + 9 * k, Y - 9 * k, X + 7 * k, Y - 17 * k, X - 7 * k, Y - 17 * k])
        // heaped gold
        for q in 0..<7 {
            let fq = Double(q) - 3
            c.circ(X + fq * 2.2 * k, Y - 9.5 * k - (3 - abs(fq)) * 0.8 * k, 1.8 * k, Col(0xffd24a))
        }
        for q in 0..<4 {
            let fq = Double(q)
            let tw = max(0, sin(T * 6 + fq * 2))
            c.circ(X + (fq - 1.5) * 4 * k, Y - (12 + fq) * k, 1.2 * k * tw, Col(0xffffff, tw))
        }
        c.alpha(1)
    }

    /// A humpback rising beside the boat: the back rolls up, a spout, then the flukes go down.
    func drawWhale(_ c: Canvas, _ L: Double) {
        if whaleT <= 0 || whaleT > 5 || !vis(whaleX, 120) { return }
        let k = camS
        let f = 1 - whaleT / 5
        let X = sx(whaleX), surf = sy(wave(whaleX))
        let body = Col.mix(Col(0x10161e), Col(0x3a4a5a), L)
        if f < 0.55 {
            // the long back rising and rolling
            let u = f / 0.55
            let rise = sin(u * PI) * 30 * k
            c.save()
            c.translate(X + u * 30 * k, surf + 4 * k)
            c.pathFill(body) { p in
                p.move(to: CGPoint(x: -70 * k, y: 0))
                p.addQuadCurve(to: CGPoint(x: 70 * k, y: 0), control: CGPoint(x: 0, y: -rise * 2))
                p.closeSubpath()
            }
            // wet light along the top of the back
            c.curve(-50 * k, -rise * 0.5, 0, -rise * 1.05, 50 * k, -rise * 0.5, 1.4 * k, Col(0xffffff, 0.25 * L + 0.05))
            c.poly(body, [10 * k, -rise * 0.85, 16 * k, -rise * 0.85 - 6 * k, 20 * k, -rise * 0.8])
            c.restore()
            // the spout
            if u > 0.1 && u < 0.6 {
                let e = (u - 0.1) / 0.5
                for q in 0..<12 {
                    let fq = Double(q)
                    let a = -PI / 2 + (fq - 5.5) * 0.09
                    let r = e * (30 + hashN(fq) * 14) * k
                    c.circ(X - 26 * k + u * 30 * k + cos(a) * r, surf - 8 * k + sin(a) * r + e * e * 10 * k, (1.5 + e * 2.5) * k, Col(0xf0f6fa, 0.6 * (1 - e)))
                }
            }
        } else {
            // the flukes lifting clear and sliding under
            let u = (f - 0.55) / 0.45
            let up = sin(u * PI) * 26 * k
            c.save()
            c.translate(X + 40 * k, surf - up + 4 * k)
            c.R(-2.5 * k, 0, 5 * k, up, body)
            c.pathFill(body) { p in
                p.move(to: CGPoint(x: 0, y: 0))
                p.addQuadCurve(to: CGPoint(x: -18 * k, y: -6 * k), control: CGPoint(x: -8 * k, y: 2 * k))
                p.addQuadCurve(to: CGPoint(x: 0, y: -2 * k), control: CGPoint(x: -8 * k, y: -6 * k))
                p.addQuadCurve(to: CGPoint(x: 18 * k, y: -6 * k), control: CGPoint(x: 8 * k, y: -6 * k))
                p.addQuadCurve(to: CGPoint(x: 0, y: 0), control: CGPoint(x: 8 * k, y: 2 * k))
            }
            c.restore()
            for q in 0..<6 {
                let fq = Double(q) - 2.5
                c.circ(X + 40 * k + fq * 4 * k, surf - up - 2 * k + abs(fq) * 2 * k * u, 1 * k, Col(0xf0faff, 0.7 * (1 - u)))
            }
        }
        c.ellStroke(X + 10 * k, surf + 2, (40 + f * 30) * k, (3 + f * 2) * k, 1.2, Col(0xf0faff, 0.4 * (1 - f)))
    }

    /// Every seventh night is a feast night: fireworks over the town (none while raiders are about).
    func drawFireworks(_ c: Canvas, _ L: Double) {
        if day % 7 != 0 || L > 0.3 || raiding { return }
        let cols: [UInt32] = [0xffd24a, 0xff6a5a, 0x7ad8ff, 0xb8ff7a, 0xff9ae0, 0xffffff]
        c.blend(.plusLighter)
        for f in 0..<4 {
            let ff = Double(f)
            let cyc = 3.2 + ff * 0.7
            let ph = (T + ff * 1.3).truncatingRemainder(dividingBy: cyc)
            let seed = floor((T + ff * 1.3) / cyc) * 7 + ff
            let wx = 900 + hashN(seed) * 800
            if !vis(wx, 200) { continue }
            let top = -150 - hashN(seed + 1) * 60
            let col = Col(cols[Int(hashN(seed + 2) * 6) % 6])
            let X = sx(wx)
            if ph < 0.9 {
                // the rocket climbing on a spark trail
                let u = ph / 0.9
                let y = lerp(ground(wx), top, 1 - (1 - u) * (1 - u))
                c.circ(X, sy(y), 1.4 * camS, Col(0xfff0c0))
                c.seg(X, sy(y), X, sy(y) + 14 * camS, 1, Col(0xffc860, 0.5))
            } else if ph < 2.6 {
                // the burst: a ring of falling stars
                let e = (ph - 0.9) / 1.7
                let cy = sy(top)
                let r = (10 + 60 * (1 - pow(1 - e, 3))) * camS
                let fall = e * e * 26 * camS
                for q in 0..<22 {
                    let a = Double(q) / 22 * 2 * PI + seed
                    let px2 = X + cos(a) * r, py2 = cy + sin(a) * r + fall
                    c.seg(px2, py2, X + cos(a) * r * 0.82, cy + sin(a) * r * 0.82 + fall * 0.8, 1.4, col.alpha(1 - e))
                    c.circ(px2, py2, 1.5 * camS * (1 - e * 0.6), col.alpha(1 - e))
                }
                if e < 0.15 { c.glow(X, cy, 90 * camS, col.alpha(0.4 * (1 - e / 0.15)), col.alpha(0)) }
            }
        }
        c.blend(.normal)
    }

    /// Footprints in the sand that slowly fill back in.
    func drawPrints(_ c: Canvas, _ L: Double) {
        let k = camS
        for (x, t, foot, f) in prints {
            let age = T - t
            if age > 14 || !vis(x, 10) { continue }
            let a = 0.22 * (1 - age / 14) * (0.4 + 0.6 * L)
            let X = sx(x) + f * 1.5 * k, Y = sy(groundLand(x)) + (foot == 0 ? 1.2 : 2.4) * k
            c.ell(X, Y, 2.2 * k, 0.7 * k, Col(0x5a4220, a))
            c.ell(X + f * 2.2 * k, Y, 0.9 * k, 0.5 * k, Col(0x5a4220, a * 0.8))
        }
    }

    /// Crabs on the beach: scuttle, stop, scuttle, and bolt for a hole when you come close.
    func drawCrabs(_ c: Canvas, _ L: Double) {
        if L < 0.15 { return }
        let k = camS
        for i in 0..<4 {
            let fi = Double(i)
            let home = 60 + fi * 120
            // jerky sideways runs with pauses between them
            let ph = T * 0.5 + fi * 1.9
            let run = floor(ph) + smooth(min(1, (ph - floor(ph)) * 3))
            var x = home + sin(run * 1.3 + fi) * 30
            let near = abs(px - x) < 45
            if near { x += sgn(x - px) * 20 }
            if !vis(x, 10) { continue }
            let X = sx(x), Y = sy(groundLand(x))
            let leg = sin(T * 30) * (near || (ph - floor(ph)) < 0.33 ? 1 : 0)
            let body = Col.mix(Col(0x2a1410), Col(0xd0562e), L)
            c.ell(X, Y + 0.5 * k, 4 * k, 0.8 * k, Col(0x000000, 0.18))
            for l in 0..<3 {
                let fl = Double(l) - 1
                c.seg(X - 2 * k, Y - 1.4 * k + fl * 0.4 * k, X - 4.5 * k, Y + leg * 0.6 * k * (l % 2 == 0 ? 1 : -1), 0.6 * k, body.shade(0.8))
                c.seg(X + 2 * k, Y - 1.4 * k + fl * 0.4 * k, X + 4.5 * k, Y - leg * 0.6 * k * (l % 2 == 0 ? 1 : -1), 0.6 * k, body.shade(0.8))
            }
            c.ell(X, Y - 2 * k, 3.2 * k, 1.9 * k, body)
            c.circ(X - 3.6 * k, Y - 3.4 * k, 1.1 * k, body)
            c.circ(X + 3.6 * k, Y - 3.4 * k, 1.1 * k, body)
            c.circ(X - 1 * k, Y - 4.2 * k, 0.45 * k, Col(0x101010))
            c.circ(X + 1 * k, Y - 4.2 * k, 0.45 * k, Col(0x101010))
            c.ell(X - 0.8 * k, Y - 2.6 * k, 1.4 * k, 0.5 * k, Col(0xffffff, 0.2 * L))
        }
    }

    /// Shadows of passing clouds sliding over the land and water.
    func drawCloudShadows(_ c: Canvas, _ L: Double) {
        if L < 0.45 { return }
        let k = camS
        let a = 0.1 * (L - 0.45) / 0.55
        for i in 0..<5 {
            let fi = Double(i)
            let span = 4200.0
            let wx = (fi * 870 + T * (9 + fi * 2)).truncatingRemainder(dividingBy: span) - 500
            if !vis(wx, 260) { continue }
            let gy = sy(ground(wx))
            c.save()
            c.translate(sx(wx), gy + 30 * k)
            c.scale(1, 0.32)
            c.glow(0, 0, (150 + fi * 20) * k, Col(0x0a1420, a), Col(0x0a1420, 0))
            c.restore()
        }
    }

    // ---------- the air: gulls over the bay, morning mist, drifting leaves
    func drawAir(_ c: Canvas, _ L: Double) {
        let k = camS
        if L > 0.25 {
            for g in 0..<3 {
                let fg = Double(g)
                let ang = T * (0.22 + fg * 0.05) + fg * 2.1
                let wx = -120 + fg * 160 + cos(ang) * (90 + fg * 30)
                if !vis(wx, 40) { continue }
                let wy = -110 - fg * 18 + sin(ang * 2) * 14
                let dir: Double = -sin(ang) >= 0 ? 1 : -1
                // long glides with a few flaps
                let flap = sin(T * 9 + fg) * (sin(T * 0.8 + fg * 2) > 0.3 ? 1 : 0.15)
                let X = sx(wx), Y = sy(wy)
                c.save()
                c.translate(X, Y)
                c.scale(k * dir, k)
                let wc = Col.mix(Col(0x40444c), Col(0xf6f6f2), L)
                let tip = Col.mix(Col(0x202228), Col(0x50545c), L)
                c.curve(-1, 0, -6, -4 - flap * 4, -12, -1 - flap * 6, 2, wc)
                c.curve(1, 0, 6, -4 - flap * 4, 12, -1 - flap * 6, 2, wc)
                c.seg(-12, -1 - flap * 6, -10, -1.6 - flap * 5, 2, tip)
                c.seg(12, -1 - flap * 6, 10, -1.6 - flap * 5, 2, tip)
                c.ell(0, 0.5, 4.5, 1.8, wc)
                c.circ(4, -0.4, 1.5, wc)
                c.seg(5.2, -0.3, 7, 0.2, 0.9, Col(0xe8b030))
                c.restore()
            }
        }
        // now and then a gull folds its wings and plunges for a fish
        if L > 0.3 {
            let cyc = 11.0
            let ph = (T + 5).truncatingRemainder(dividingBy: cyc)
            if ph < 2.2 {
                let seed = floor((T + 5) / cyc)
                let wx0 = -420 + hashN(seed * 1.3) * 340
                if vis(wx0, 60) {
                    let f = ph / 2.2
                    let surf = wave(wx0)
                    var wy = 0.0, wxp = wx0
                    if f < 0.45 {
                        let u = f / 0.45
                        wy = lerp(-140, surf, u * u); wxp = wx0 - (1 - u) * 40
                    } else if f < 0.55 {
                        wy = surf + 4
                    } else {
                        let u = (f - 0.55) / 0.45
                        wy = lerp(surf, -120, sqrt(u)); wxp = wx0 + u * 60
                    }
                    let X = sx(wxp), Y = sy(wy)
                    if f < 0.45 {
                        // wings folded back like a dart
                        c.poly(Col.mix(Col(0x40444c), Col(0xf6f6f2), L), [X, Y + 4 * k, X - 3 * k, Y - 6 * k, X + 3 * k, Y - 6 * k])
                    } else if f >= 0.55 {
                        let flap = sin(T * 14) * 4
                        let wc = Col.mix(Col(0x40444c), Col(0xf6f6f2), L)
                        c.curve(X, Y, X - 6 * k, Y - (4 + flap) * k, X - 12 * k, Y - flap * 1.5 * k, 2 * k, wc)
                        c.curve(X, Y, X + 6 * k, Y - (4 + flap) * k, X + 12 * k, Y - flap * 1.5 * k, 2 * k, wc)
                        c.ell(X + 2 * k, Y + 2 * k, 1.5 * k, 0.8 * k, Col(0xc8d8e0))
                    }
                    if f > 0.42 && f < 0.75 {
                        let e = (f - 0.42) / 0.33
                        let SX = sx(wx0), SY = sy(surf)
                        c.ellStroke(SX, SY, (3 + e * 14) * k, (1 + e * 2) * k, 1.2, Col(0xf0faff, 0.8 * (1 - e)))
                        for q in 0..<5 {
                            let fq = Double(q) - 2
                            c.circ(SX + fq * 3 * k * (1 + e), SY - sin(e * PI) * (7 + abs(fq) * 2) * k, 1 * k, Col(0xf0faff, 0.8 * (1 - e)))
                        }
                    }
                }
            }
        }
        // mist lying on the water and the low ground at dawn
        let fog = fogAmt
        if fog > 0.01 {
            // thicker low down, thinner up in the sky
            c.vfill(-10, -10, W + 20, H + 20, [(0, Col(0xdfe6ea, 0.22 * fog)), (0.55, Col(0xdfe6ea, 0.5 * fog)), (1, Col(0xdfe6ea, 0.35 * fog))])
        }
        let mist = max(exp(-pow((tod - 0.26) / 0.05, 2)), fog * 2.2)
        if mist > 0.02 {
            for b in 0..<5 {
                let fb = Double(b)
                let y = sy(-30 + fb * 9) + sin(T * 0.2 + fb) * 3
                let drift = (T * (4 + fb) + fb * 200).truncatingRemainder(dividingBy: 400)
                for j in 0..<6 {
                    let fj = Double(j)
                    c.ell(fj * W / 5 - drift + 100, y, 160, 9 + fb * 2, Col(0xf0f2f6, 0.07 * mist))
                }
            }
        }
        // fine sand skating over the beach in the sea breeze
        if L > 0.45 {
            for i in 0..<18 {
                let fi = Double(i)
                let span = 520.0
                let u = (T * (60 + hashN(fi) * 40) + hashN(fi + 2) * span).truncatingRemainder(dividingBy: span)
                let wx = 60 + u
                if !vis(wx, 10) { continue }
                let Y = sy(groundLand(wx)) - (1 + hashN(fi + 5) * 5) * k
                let a = 0.25 * sin(u / span * PI)
                c.seg(sx(wx), Y, sx(wx) - (6 + hashN(fi) * 8) * k, Y + 0.6 * k, 0.8, Col(0xf4e4c0, a))
            }
        }
        // leaves blown through the town and the valley
        if L > 0.3 {
            for i in 0..<14 {
                let fi = Double(i)
                let span = 700.0
                let u = (T * (18 + hashN(fi) * 14) + hashN(fi + 3) * span).truncatingRemainder(dividingBy: span)
                let wx = 900 + hashN(fi + 6) * 2300 + u - span / 2
                if !vis(wx, 10) { continue }
                let wy = ground(wx) - 8 - (1 - u / span) * 50 * hashN(fi + 9) - abs(sin(T * 2 + fi)) * 8
                let spin = T * (3 + hashN(fi) * 4) + fi
                c.save()
                c.translate(sx(wx), sy(wy))
                c.rotate(spin)
                c.ell(0, 0, 2.6 * k, 1.1 * k * abs(cos(spin * 0.7)) + 0.3, i % 3 == 0 ? Col(0xc89a3a, 0.85) : Col(0x6a9a3a, 0.85))
                c.restore()
            }
        }
    }

    // ---------- land
    func drawBarrel(_ c: Canvas, _ wx: Double, _ wy: Double, _ r: Double, _ L: Double) {
        let X = sx(wx), Y = sy(wy) - 3 * camS, w = r * camS, hh = r * 2.4 * camS
        c.ell(X + w * 0.25, Y + 0.5, w * 1.25, w * 0.3, Col(0x000000, 0.2))
        c.linear(X - w, Y - hh, w * 2, hh, X - w, 0, X + w, 0, [(0, dn(0x150e08, 0x5a3c20, L)), (0.3, dn(0x22170c, 0xa47a48, L)), (1, dn(0x080503, 0x2c1b0e, L))])
        for f in [0.16, 0.5, 0.84] {
            c.R(X - w, Y - hh * f - 0.9 * camS, w * 2, 1.8 * camS, dn(0x0a0a0c, 0x3a3c42, L))
        }
        c.ell(X, Y - hh, w, w * 0.24, dn(0x1a120a, 0x8a6a40, L))
    }

    // ---------- the edge of town: market stall and two houses
    func drawPalm(_ c: Canvas, _ wx: Double, _ h: Double, _ lean: Double, _ L: Double) {
        let sw = sin(T * 0.7 + wx) * 0.05 + sin(T * 1.9 + wx) * 0.02
        c.save()
        c.translate(sx(wx), sy(ground(wx)))
        c.scale(camS, camS)
        c.ell(lean * 18, 1, 24, 3.5, Col(0x000000, 0.12 + 0.12 * L))
        // trunk: a tapered curve with ring scars
        let steps = 16
        c.pathFill(dn(0x18110a, 0x7a5c38, L)) { p in
            for q in 0...steps {
                let f = Double(q) / Double(steps)
                let tw = 6.6 - 3.4 * f + (f < 0.12 ? (0.12 - f) * 22 : 0)
                let pt = CGPoint(x: lean * f * f * 30 - tw, y: -f * h)
                if q == 0 { p.move(to: pt) } else { p.addLine(to: pt) }
            }
            for q in stride(from: steps, through: 0, by: -1) {
                let f = Double(q) / Double(steps)
                let tw = 6.6 - 3.4 * f + (f < 0.12 ? (0.12 - f) * 22 : 0)
                p.addLine(to: CGPoint(x: lean * f * f * 30 + tw, y: -f * h))
            }
            p.closeSubpath()
        }
        // light down one side of the trunk, shade down the other
        c.pathStroke(Col(0xffe8b8, 0.16 * L + 0.03), 2.2) { p in
            for q in 0...steps {
                let f = Double(q) / Double(steps)
                let tw = 6.6 - 3.4 * f + (f < 0.12 ? (0.12 - f) * 22 : 0)
                let pt = CGPoint(x: lean * f * f * 30 - tw * 0.45, y: -f * h)
                if q == 0 { p.move(to: pt) } else { p.addLine(to: pt) }
            }
        }
        c.pathStroke(Col(0x000000, 0.22), 2.4) { p in
            for q in 0...steps {
                let f = Double(q) / Double(steps)
                let tw = 6.6 - 3.4 * f + (f < 0.12 ? (0.12 - f) * 22 : 0)
                let pt = CGPoint(x: lean * f * f * 30 + tw * 0.65, y: -f * h)
                if q == 0 { p.move(to: pt) } else { p.addLine(to: pt) }
            }
        }
        for q in 1..<30 {
            let f = Double(q) / 30
            let tw = 6.6 - 3.4 * f
            let x = lean * f * f * 30
            c.curve(x - tw, -f * h, x, -f * h + 1.6, x + tw, -f * h - 0.4, 0.8, Col(0x140c06, 0.4))
            if q % 2 == 0 { c.curve(x - tw, -f * h - 1.2, x, -f * h + 0.4, x + tw * 0.2, -f * h - 1.4, 0.6, Col(0xffe8c0, 0.12 * L)) }
        }
        let tx0 = lean * 30, ty0 = -h
        // a skirt of dead fronds hanging under the crown
        for d in 0..<5 {
            let fd = Double(d) - 2
            let sway = sin(T * 0.9 + wx + fd) * 1.2
            c.curve(tx0 + fd * 2, ty0 + 2, tx0 + fd * 5 + sway, ty0 + 10, tx0 + fd * 4.2 + sway * 1.5, ty0 + 17 + abs(fd) * -1.5, 2.2, dn(0x1a120a, d % 2 == 0 ? 0x8a6a3a : 0x6e5230, L))
        }
        // fronds: a curved spine with drooping leaflets
        for a in 0..<11 {
            let fa = Double(a)
            let back = a < 5
            let an = -PI * 1.0 + fa / 10 * PI * 1.0 + sw * (1.2 + Double(a % 3) * 0.4)
            let len = 40 + Double(a % 3) * 6
            let droop = 16 + abs(cos(an)) * 16
            let leaf = back ? dn(0x07140a, 0x1f5a2a, L) : dn(0x0c2412, a % 2 == 0 ? 0x58a646 : 0x3f8f3c, L)
            var pts: [(Double, Double)] = []
            for q in 0...10 {
                let u = Double(q) / 10
                pts.append((tx0 + cos(an) * len * u, ty0 + sin(an) * len * u + droop * u * u))
            }
            c.pathStroke(leaf, back ? 1.4 : 1.8) { p in
                for q in 1...10 {
                    let u = Double(q) / 10
                    let a0 = pts[q - 1], a1 = pts[q]
                    let dx = a1.0 - a0.0, dy = a1.1 - a0.1
                    let d = max(0.001, (dx * dx + dy * dy).squareRoot())
                    let nx = -dy / d, ny = dx / d
                    let ll = 3 + 10 * pow(sin(PI * min(1, u * 1.08)), 0.7)
                    for sd in [-1.0, 1.0] {
                        p.move(to: CGPoint(x: a1.0, y: a1.1))
                        let ex: Double = a1.0 + nx * sd * ll * 0.75 + dx * 1.1
                        let ey: Double = a1.1 + ny * sd * ll * 0.75 + dy * 1.1 + ll * 0.45
                        p.addLine(to: CGPoint(x: ex, y: ey))
                    }
                }
            }
            c.pathStroke(dn(0x14280e, 0xa2bc58, L), 1.1) { p in
                p.move(to: CGPoint(x: pts[0].0, y: pts[0].1))
                for q in 1...10 { p.addLine(to: CGPoint(x: pts[q].0, y: pts[q].1)) }
            }
            // sun catching the upper leaflets of the front fronds
            if !back && L > 0.3 {
                c.pathStroke(Col(0xe8f8a0, 0.22 * L), 0.9) { p in
                    for q in stride(from: 2, through: 9, by: 1) {
                        let a0 = pts[q - 1], a1 = pts[q]
                        let dx = a1.0 - a0.0, dy = a1.1 - a0.1
                        let d = max(0.001, (dx * dx + dy * dy).squareRoot())
                        let ll = 6.0 * Double(min(q, 10 - q + 2)) / 5
                        p.move(to: CGPoint(x: a1.0, y: a1.1))
                        p.addLine(to: CGPoint(x: a1.0 + dy / d * ll * 0.7 + dx, y: a1.1 - dx / d * ll * 0.7 + dy))
                    }
                }
            }
        }
        c.circ(tx0 - 3, ty0 + 4, 2.7, dn(0x140c06, 0x5a3a16, L))
        c.circ(tx0 + 2.5, ty0 + 5, 2.7, dn(0x140c06, 0x5a3a16, L))
        c.circ(tx0 - 0.5, ty0 + 6.5, 2.6, dn(0x100a04, 0x4a3012, L))
        c.circ(tx0 - 3.8, ty0 + 3.2, 0.9, Col(0xffe8b8, 0.25 * L))
        c.circ(tx0 + 1.7, ty0 + 4.2, 0.9, Col(0xffe8b8, 0.25 * L))
        c.ell(tx0, ty0, 4.4, 3.2, dn(0x140e08, 0x6a4a26, L))
        c.restore()
    }

    // ---------- the fishing line
    // ---------- the player
    func drawPerson(_ c: Canvas, _ L: Double) {
        if heroOn && drawHero(c, L) {
            drawCapacity(c)
            return
        }
        let moving = abs(speed) > 4
        let amt = min(1.0, abs(speed) / 40)
        let bob = moving ? abs(sin(walkPh)) * 1.1 * amt : sin(T * 1.6) * 0.3
        c.save()
        let grow: Double = [0.74, 0.78, 0.84, 0.9, 0.9, 0.9][min(5, boat)]
        c.translate(sx(px), sy(groundLand(px)))
        c.scale(camS * face * grow, camS * grow)
        c.ell(0, 0.6, 9, 1.8, Col(0x000000, 0.16 + 0.12 * L))
        let skin = dn(0x4a3626, 0xe0b088, L)
        let shirt = dn(0x3a382e, 0xd9d2c0, L)
        let pants = dn(0x14110c, 0x4a3a28, L)
        let boot = dn(0x0a0806, 0x2a1c10, L)
        let hipY = -20.0 - bob
        // legs: far one first
        for side in 0..<2 {
            let ph = walkPh + (side == 0 ? PI : 0)
            let swing = moving ? sin(ph) * 0.55 * amt : 0
            let bend = moving ? max(0, -cos(ph)) * 0.8 * amt : 0
            let kx = sin(swing) * 10, ky = hipY + cos(swing) * 10
            let fx = kx + sin(swing - bend) * 10
            let fy = min(0.0, ky + cos(swing - bend) * 10)
            let col = side == 0 ? pants.shade(0.75) : pants
            c.roundCaps(true)
            c.seg(0, hipY, kx, ky, 4.4, col)
            c.seg(kx, ky, fx, fy, 3.8, col)
            c.roundCaps(false)
            c.ell(fx + 1.6, fy - 0.9, 3.4, 1.6, boot)
        }
        // far arm
        let shY = -34.0 - bob
        let armSwing = moving ? sin(walkPh) * 0.6 * amt : 0
        c.roundCaps(true)
        if !fishing {
            let ax = sin(armSwing) * 8, ay = shY + cos(armSwing) * 8
            c.seg(0, shY, ax, ay, 3, shirt.shade(0.72))
            c.seg(ax, ay, ax + sin(armSwing + 0.3) * 7, ay + cos(armSwing + 0.3) * 7, 2.6, skin.shade(0.78))
        }
        c.roundCaps(false)
        // torso
        c.pathFill(shirt) { p in
            p.move(to: CGPoint(x: -4.2, y: shY - 2))
            p.addLine(to: CGPoint(x: 4.4, y: shY - 2))
            p.addQuadCurve(to: CGPoint(x: 3.8, y: hipY + 1), control: CGPoint(x: 5.4, y: (shY + hipY) / 2))
            p.addLine(to: CGPoint(x: -3.6, y: hipY + 1))
            p.addQuadCurve(to: CGPoint(x: -4.2, y: shY - 2), control: CGPoint(x: -5, y: (shY + hipY) / 2))
        }
        c.pathFill(Col(0x000000, 0.14)) { p in
            p.move(to: CGPoint(x: -4.2, y: shY - 2))
            p.addLine(to: CGPoint(x: -1, y: shY - 2))
            p.addLine(to: CGPoint(x: -1.4, y: hipY + 1))
            p.addLine(to: CGPoint(x: -3.6, y: hipY + 1))
            p.closeSubpath()
        }
        c.R(-3.8, hipY - 1, 7.8, 2, dn(0x0a0806, 0x3a2512, L))
        // neck and head
        c.R(-1.2, shY - 5, 2.6, 4, skin.shade(0.85))
        let headY = shY - 8.4
        c.circ(0.5, headY, 3.7, skin)
        c.pathFill(dn(0x0a0806, 0x3a2a1a, L)) { p in
            p.addArc(center: CGPoint(x: 0.3, y: headY - 0.4), radius: 3.9, startAngle: CGFloat(PI * 0.95), endAngle: CGFloat(PI * 1.95), clockwise: false)
            p.addLine(to: CGPoint(x: -3.4, y: headY + 1.6))
            p.closeSubpath()
        }
        c.circ(2.6, headY - 0.2, 0.5, Col(0x1a1008))
        if stage >= 2 {
            // captain: a tricorn with gold trim, and a blue coat's collar
            c.poly(self.lc(0x1c1c24), [-6.5, headY - 2.2, 7.5, headY - 2.2, 4.5, headY - 6.4, -3.5, headY - 6.4])
            c.poly(self.lc(0x1c1c24), [-6.5, headY - 2.2, -3, headY - 4.6, -5, headY - 1])
            c.R(-6, headY - 2.9, 13, 0.9, self.lc(0xd8b86a))
            c.R(-4.4, shY - 2.4, 9, 2.2, self.lc(0x1f3a6a))
        } else if stage == 1 {
            // young sailor: a red bandana with its tail flying
            c.pathFill(self.lc(0xa82020)) { p in
                p.addArc(center: CGPoint(x: 0.3, y: headY - 0.6), radius: 4.0, startAngle: CGFloat(PI * 1.02), endAngle: CGFloat(PI * 1.98), clockwise: false)
                p.closeSubpath()
            }
            c.seg(-3.4, headY - 1, -7 - sin(T * 6) * 0.8, headY + 1.4, 1.4, self.lc(0xa82020))
        } else {
            // dock boy: a flat cap
            c.pathFill(self.lc(0x6a5a42)) { p in
                p.addArc(center: CGPoint(x: 0.3, y: headY - 1.6), radius: 3.9, startAngle: CGFloat(PI), endAngle: CGFloat(PI * 2), clockwise: false)
                p.closeSubpath()
            }
            c.R(2.6, headY - 2.2, 4, 1, self.lc(0x4a3e2c))
        }
        // near arm: swings when walking, holds the rod when fishing
        c.roundCaps(true)
        if fishing {
            c.seg(0.5, shY, 7, shY + 4, 3.1, shirt)
            c.seg(7, shY + 4, 13, shY + 7, 2.7, skin)
        } else if haul == 2 {
            c.seg(0.5, shY, 6, shY - 6, 3.1, shirt)
            c.seg(6, shY - 6, 4, shY - 14, 2.7, skin)
            c.R(-9, shY - 31, 18, 16, self.lc(0x8a6238))
            c.R(-9, shY - 31, 18, 1.4, self.lc(0x4a2e14))
            c.R(-9, shY - 16.4, 18, 1.4, self.lc(0x4a2e14))
            c.seg(-9, shY - 31, 9, shY - 15, 1, self.lc(0x4a2e14))
        } else {
            let a2 = -armSwing
            let ax = sin(a2) * 8, ay = shY + cos(a2) * 8
            c.seg(0.5, shY, ax, ay, 3.1, shirt)
            c.seg(ax, ay, ax + sin(a2 + 0.3) * 7, ay + cos(a2 + 0.3) * 7, 2.7, skin)
        }
        c.roundCaps(false)
        c.restore()

        drawCapacity(c)
    }

    func drawCapacity(_ c: Canvas) {
        // how full the hold is: fish shapes over your head, shown for a moment
        if capShow > 0 {
            let n = fishCap
            let a = min(1.0, capShow / 0.6)
            let gap = 13.0
            let x0 = sx(px) - Double(n - 1) * gap / 2
            let y = sy(groundLand(px)) - 62 * camS
            for i in 0..<n {
                let x = x0 + Double(i) * gap
                let col = i < fish ? Col(0xbfe0f0, a) : Col(0x101820, 0.55 * a)
                c.ell(x, y, 4.6, 2.2, col)
                c.poly(col, [x - 3.6, y, x - 7, y - 2.4, x - 7, y + 2.4])
            }
        }
    }

    func drawSparks(_ c: Canvas) {
        for s in sparks {
            let a = 1 - s.life / s.max
            c.circ(sx(s.x), sy(s.y), s.r * camS, s.c.alpha(a))
        }
    }

    // ---------- the round controls: actions that spin, and coin circles you pour into
    // ---------- HUD
    // ---------- title
    func drawTitle(_ c: Canvas, _ L: Double) {
        if drawSplash(c) { return }
        let horizon = H * 0.62
        c.vfill(0, horizon, W, H - horizon, [(0, dn(0x0e2733, 0x3f8494, L)), (1, dn(0x081822, 0x15485a, L))])
        // a far island with its light, on the horizon
        let ix = W * 0.8
        c.pathFill(dn(0x0a141c, 0x35586a, L)) { p in
            p.move(to: CGPoint(x: ix - 170, y: horizon))
            p.addQuadCurve(to: CGPoint(x: ix - 40, y: horizon - 34), control: CGPoint(x: ix - 120, y: horizon - 30))
            p.addQuadCurve(to: CGPoint(x: ix + 60, y: horizon - 20), control: CGPoint(x: ix + 10, y: horizon - 40))
            p.addQuadCurve(to: CGPoint(x: ix + 150, y: horizon), control: CGPoint(x: ix + 110, y: horizon - 6))
            p.closeSubpath()
        }
        c.R(ix + 96, horizon - 34, 5, 30, dn(0x0a141c, 0x8fa6b4, L))
        c.poly(dn(0x0a141c, 0x35586a, L), [ix + 94, horizon - 34, ix + 98.5, horizon - 40, ix + 103, horizon - 34])
        let beam = 0.5 + 0.5 * sin(T * 1.3)
        c.glow(ix + 98.5, horizon - 36, 26 + 30 * beam, Col(0xfff0b4, 0.55 * beam), Col(0xfff0b4, 0))
        // the sun's road on the water
        for i in 0..<22 {
            let fi = Double(i)
            let yy = horizon + 4 + fi * fi * 0.34
            let half = (10 + fi * 4.5) * (0.6 + 0.4 * sin(T * 1.7 + fi * 1.3))
            c.R(W * 0.12 - half + sin(T * 0.8 + fi) * 6, yy, half * 2, 1.4, Col(0xffe6a8, 0.22 * (1 - fi / 24)))
        }
        for layer in 0..<4 {
            let fl = Double(layer)
            c.pathStroke(Col(0xe1f2f6, 0.14 + 0.1 * fl), 1.4) { p in
                var x = -10.0
                var first = true
                while x <= self.W + 10 {
                    let y = horizon + 14 + fl * 22 + (3 + fl * 2) * sin(x * (0.012 - fl * 0.002) + self.T * (0.6 + fl * 0.2) + fl * 2)
                    let pt = CGPoint(x: x, y: y)
                    if first { p.move(to: pt); first = false } else { p.addLine(to: pt) }
                    x += 10
                }
            }
        }
        // your ship, under full sail, and a black sail far behind her
        camS = H / 330 * 0.3
        baseY = horizon + 3
        camX = 0 - (W * 0.56 - W / 2) / camS
        drawAnchoredShip(c, 0, 1, 2, Col(0x16110d), Col(0x2a2622), Col(0x101010), L, true)
        camS = H / 330 * 0.92
        baseY = horizon + 40
        camX = 0 - (W * 0.2 - W / 2) / camS
        drawAnchoredShip(c, 0, 1, 2, Col(0x6b4423), Col(0xeadfc4), Col(0x1f4a9c), max(L, 0.45), true)
        // bow wave and wake
        for i in 0..<6 {
            let u = (T * 0.5 + Double(i) / 6).truncatingRemainder(dividingBy: 1)
            c.ell(W * 0.2 + 84 * camS - u * 60, horizon + 52 + u * 6, (8 + u * 26), 2.2 + u * 2, Col(0xf0faff, 0.5 * (1 - u)))
            c.ell(W * 0.2 - 90 * camS - u * 90, horizon + 54 + u * 4, (10 + u * 30), 2 + u * 2, Col(0xf0faff, 0.3 * (1 - u)))
        }
        // gulls
        for i in 0..<5 {
            let fi = Double(i)
            let bx = (T * (18 + fi * 4) + fi * 190).truncatingRemainder(dividingBy: W + 120) - 60
            let by = H * (0.16 + 0.05 * fi) + sin(T * 0.7 + fi) * 10
            let f = sin(T * 6 + fi * 2) * 3
            c.curve(bx - 7, by, bx - 3.5, by - 3 - f, bx, by, 1.4, Col(0xf4f0e6, 0.8))
            c.curve(bx, by, bx + 3.5, by - 3 - f, bx + 7, by, 1.4, Col(0xf4f0e6, 0.8))
        }
        c.vfill(0, 0, W, H * 0.5, [(0, Col(0x04080e, 0.5)), (1, Col(0x04080e, 0))])
        let fs = min(64.0, W * 0.11)
        let ty = H * 0.3
        c.text("BROADSIDE", W / 2 + 2, ty + 3, fs, Col(0x000000, 0.6), 0, FONTB)
        c.text("BROADSIDE", W / 2, ty, fs, GOLD, 0, FONTB)
        c.R(W / 2 - fs * 2.3, ty + 14, fs * 2.3 - 12, 1.5, GOLD2.alpha(0.8))
        c.R(W / 2 + 12, ty + 14, fs * 2.3 - 12, 1.5, GOLD2.alpha(0.8))
        c.save()
        c.translate(W / 2, ty + 14.75)
        c.rotate(PI / 4)
        c.R(-4, -4, 8, 8, GOLD)
        c.restore()
        c.textS("From a pier and a fishing line to a ship of your own.", W / 2, ty + 44, 16, CREAM)
        let bw = 190.0, bh = 44.0
        let bx = W / 2 - bw / 2, by = min(H - 64, ty + 70)
        titleBtn = (bx, by, bw, bh)
        let pulse = 0.5 + 0.5 * sin(T * 2.4)
        c.glow(W / 2, by + bh / 2, 120, Col(0xffd27a, 0.16 + 0.12 * pulse), Col(0xffd27a, 0))
        c.RR(bx, by + 2.5, bw, bh, 10, Col(0x000000, 0.38))
        c.RRGrad(bx, by, bw, bh, 10, [(0, Col(0xf0d48c)), (1, Col(0xb98a34))])
        c.RRStroke(bx, by, bw, bh, 10, 1.3, Col(0xfff3cc))
        c.text(done.isEmpty && coins == 0 ? "BEGIN" : "CONTINUE", W / 2, by + bh / 2 + 6, 17, Col(0x2a1c08), 0, FONTB)
    }

    /// The painted splash, filling the screen, with the wooden BEGIN or CONTINUE button. False if the art is missing.
    func drawSplash(_ c: Canvas) -> Bool {
        guard let img = Art.shared.image("splash", "jpg") else { return false }
        let iw = Double(img.width), ih = Double(img.height)
        let sc = max(W / iw, H / ih)
        let w = iw * sc, h = ih * sc
        // keep the title at the top and the sloop's hull at the bottom in view
        let y0 = -min(h - H, h * 0.03)
        c.drawImage(img, (W - w) / 2, y0, w, h)
        // light on the water, so the picture is not still
        for i in 0..<14 {
            let fi = Double(i)
            let tw = sin(T * (1.2 + hashN(fi) * 1.6) + fi * 2.3)
            if tw < 0.2 { continue }
            c.R(hashN(fi + 4) * W, y0 + h * (0.62 + hashN(fi + 8) * 0.24), 10 + hashN(fi + 2) * 22, 1.3, Col(0xfff2d0, (tw - 0.2) * 0.35))
        }
        // low mist drifting across the bay
        for b in 0..<4 {
            let fb = Double(b)
            let drift = (T * (6 + fb * 2) + fb * 300).truncatingRemainder(dividingBy: W + 400) - 200
            c.ell(drift, y0 + h * (0.6 + fb * 0.05), 260, 14 + fb * 3, Col(0xfff4e6, 0.06))
            c.ell(drift - W * 0.6, y0 + h * (0.62 + fb * 0.05), 220, 12, Col(0xfff4e6, 0.05))
        }
        // gulls wheeling over the masts
        for g in 0..<4 {
            let fg = Double(g)
            let ang = T * (0.3 + fg * 0.06) + fg * 1.7
            let gx = W * (0.3 + fg * 0.12) + cos(ang) * W * 0.12
            let gy = y0 + h * (0.22 + fg * 0.04) + sin(ang * 2) * 14
            let flap = sin(T * 8 + fg * 2) * (sin(T * 0.7 + fg) > 0.2 ? 1 : 0.2)
            let sz = 1.0 + fg * 0.15
            c.curve(gx, gy, gx - 5 * sz, gy - (3 + flap * 4) * sz, gx - 11 * sz, gy - flap * 6 * sz, 1.6, Col(0x2a2a30, 0.8))
            c.curve(gx, gy, gx + 5 * sz, gy - (3 + flap * 4) * sz, gx + 11 * sz, gy - flap * 6 * sz, 1.6, Col(0x2a2a30, 0.8))
        }
        // a slow warm breath of light across the whole picture
        c.vfill(0, 0, W, H, [(0, Col(0xffd8a0, 0.04 + 0.03 * sin(T * 0.5))), (1, Col(0xffd8a0, 0))])
        let fresh = done.isEmpty && coins == 0
        let bw = min(230.0, W * 0.27)
        let cx = W * 0.83, cy = min(H - 44, y0 + h * 0.71)
        let pulse = 0.5 + 0.5 * sin(T * 2.4)
        c.glow(cx, cy, bw * 0.75, Col(0xffd27a, 0.2 + 0.16 * pulse), Col(0xffd27a, 0))
        if let b = Art.shared.image(fresh ? "btn_begin" : "btn_continue") {
            let bh = bw * Double(b.height) / Double(b.width)
            let grow = 1 + 0.015 * sin(T * 2.4)
            c.drawImage(b, cx - bw * grow / 2, cy - bh * grow / 2, bw * grow, bh * grow)
            titleBtn = (cx - bw / 2, cy - bh / 2, bw, bh)
        } else {
            c.RRGrad(cx - bw / 2, cy - 22, bw, 44, 10, [(0, Col(0xf0d48c)), (1, Col(0xb98a34))])
            c.text(fresh ? "BEGIN" : "CONTINUE", cx, cy + 6, 17, Col(0x2a1c08), 0, FONTB)
        }
        return true
    }
}
