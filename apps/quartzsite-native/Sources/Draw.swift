import CoreGraphics
import Foundation

/// Paints the whole frame with CoreGraphics: sky, ridges, cactus, the camp strip, rigs, people, rings and the HUD.
final class Renderer {
    let g: Game
    let c: Canvas
    var W = 0.0
    var H = 0.0
    var GY = 0.0
    var cam = 0.0
    var NOW = 0.0
    var rigPaintSeed = -1.0
    /// Where shadows fall: the low winter sun rises in the east (to the right along the road) and sets in the west, so
    /// morning shadows reach left, evening shadows reach right, and at noon they sit underfoot. -1...1.
    var sunLean: Double { return g.phase == .play ? clampD((g.hour() - 12.4) / 5.2, -1, 1) : 0.35 }
    var shadowA: Double { return 0.22 * (1 - dark * 0.7) }
    var passRV = false
    var passOn = false, passX = 0.0, passDir = 1.0, passWait = 3.0, passSeed = 0.0, passLast = 0.0, passBike = false, passBrand = 0, passFour = false, passSpeed = 50.0, passArea = -1
    var dark = 0.0
    var lights: [(Double, Double, Double)] = []

    let SKY: [(Double, Col, Col)] = [
        (0, Col(0x6f6aa8), Col(0xf7b98c)), (0.08, Col(0x4aa6dc), Col(0xf3e2c0)), (0.5, Col(0x3f9fdc), Col(0xf5e6c6)),
        (0.6, Col(0x5a4a96), Col(0xf89a4a)), (0.66, Col(0x3a2466), Col(0xea5a3a)), (0.73, Col(0x080c26), Col(0x262456)),
        (0.93, Col(0x080c26), Col(0x262456)), (1.001, Col(0x6f6aa8), Col(0xf7b98c))
    ]
    let SAG = Col(0x4f7a4a)
    let SAGD = Col(0x355a36)

    init(game: Game, canvas: Canvas) {
        g = game
        c = canvas
    }

    // MARK: frame

    func draw() {
        W = g.W; H = g.H; GY = g.GY; NOW = g.time
        g.texts.removeAll(keepingCapacity: true)
        g.hits.removeAll(keepingCapacity: true)
        lights.removeAll(keepingCapacity: true)
        if g.showRigs { rigSheet(); return }
        switch g.phase {
        case .title:
            cam = (g.WORLD - W / ZOOM) * (0.5 - 0.5 * cos(NOW * 0.045))
            scene(0.615)
            titleOverlay()
        case .pick:
            cam = 560
            scene(0.3)
            pickOverlay()
        case .play:
            if g.driving { if g.offroad { offScene() } else { driveScene() }; return }
            cam = g.quickT >= 0 ? g.quickCam : g.cam
            scene(g.dayT)
            if g.quickT >= 0 { quickCutFrame(); return }
            hud()
            if g.mapOpen { mapOverlay() }
            if g.townOpen { townOverlay() }
            if g.browseOpen { browseOverlay() }
            if g.phoneOpen { phoneOverlay() }
            if g.tourOpen { tourOverlay() }
            if g.alsOpen { alsOverlay() }
            if g.poolOpen { poolOverlay() }
            if g.customOpen { customOverlay() }
            if g.mineOpen { mineOverlay() }
            if g.boardOpen { boardOverlay() }
            if g.skill != nil { skillOverlay() }
            if g.choice != nil { choiceOverlay() }
            if g.seasonCard { seasonOverlay() }
            if g.ended { endOverlay() }
            if g.inCine { cinematic() }
        }
    }

    /// Every rig side by side with a person, for checking shapes and scale.
    private func rigSheet() {
        dark = 0
        c.vfill(0, 0, W, H, [(0, Col(0x4aa6dc)), (1, Col(0xf3e2c0))])
        let k = 0.86
        c.save()
        c.scale(k, k)
        let y1 = H * 0.5 / k, y2 = H * 0.97 / k
        c.R(0, y1, W / k, 3, Col(0xcaa878)); c.R(0, y2, W / k, 3, Col(0xcaa878))
        let l = g.safeL / k + 10
        rig(.tent, l + 16, y1, 0, 1)
        person(l + 44, y1, 0, 1, 0, false)
        rig(.minivan, l + 86, y1, 1, 1)
        rig(.van, l + 158, y1, 1, 1)
        rig(.classB, l + 236, y1, 2, 1)
        person(l + 284, y1, 2, -1, 0, false)
        rig(.skoolie, l + 52, y2, 2, 1)
        person(l + 112, y2, 1, 1, 0, false)
        rig(.classC, l + 170, y2, 2, 1)
        rig(.classA, l + 290, y2, 2, 1)
        let y0 = H * 0.2 / k
        c.R(0, y0, W / k, 2, Col(0xcaa878))
        for n in 0..<7 { toy(n, l + 22 + Double(n) * 52, y0, 1, n % 2 == 0 ? n % 4 : -1, 0) }
        c.restore()
    }

    private func skyAt(_ t: Double) -> (Col, Col) {
        var i = 0
        while i + 2 < SKY.count && t >= SKY[i + 1].0 { i += 1 }
        let a = SKY[i], b = SKY[i + 1]
        let f = clampD((t - a.0) / max(0.0001, b.0 - a.0), 0, 1)
        return (Col.mix(a.1, b.1, f), Col.mix(a.2, b.2, f))
    }
    private func darkness(_ t: Double) -> Double {
        if t < 0.6 { return 0 }
        if t < 0.73 { return (t - 0.6) / 0.13 }
        if t < 0.93 { return 1 }
        return clampD(1 - (t - 0.93) / 0.07, 0, 1)
    }

    private func scene(_ t: Double) {
        dark = darkness(t)
        let ar = g.phase == .play ? g.area : Area.ltva
        let seed = Double(ar.rawValue) * 3.1
        let sk = skyAt(t)
        c.vfill(0, 0, W, GY + 1, [(0, sk.0), (1, sk.1)])
        // a band of colour along the horizon at sunrise and sunset; by day a pale one where the dust hangs
        let hzK = max(clampD(1 - abs(t - 0.02) / 0.1, 0, 1), clampD(1 - abs(t - 0.64) / 0.1, 0, 1))
        if hzK > 0 {
            c.vfill(0, GY - 70, W, 71, [(0, Col(0xffa860, 0)), (0.7, Col(0xff9a50, 0.26 * hzK)), (1, Col(0xffd08a, 0.4 * hzK))])
        } else if dark < 0.2 {
            c.vfill(0, GY - 30, W, 31, [(0, Col(0xfff4dc, 0)), (1, Col(0xfff4dc, 0.22))])
        }

        // stars
        if dark > 0.3 {
            // a desert sky: faint, middling and bright stars, some blue-white, some warm, the brightest with a cross of light
            let tints: [Col] = [Col(0xffffff), Col(0xcfe0ff), Col(0xfff0d0), Col(0xffd8b0)]
            for i in 0..<120 {
                let n = Double(i)
                let tw = 0.6 + 0.4 * sin(NOW * (1 + hashN(n + 7) * 2) + n)
                let mag = hashN(n + 400)
                let sz: Double = mag > 0.9 ? 1.2 : (mag > 0.55 ? 0.8 : 0.5)
                let stx = hashN(n) * W, sty = hashN(n + 200) * GY * 0.8
                let sa = (dark - 0.3) * 1.2 * tw * (0.4 + 0.6 * mag)
                let tc = tints[Int(hashN(n + 600) * 4) % 4]
                c.R(stx, sty, sz, sz, tc.alpha(sa))
                if mag > 0.94 {
                    c.R(stx - 1.4, sty + sz / 2 - 0.15, 2.8 + sz, 0.3, tc.alpha(sa * 0.5))
                    c.R(stx + sz / 2 - 0.15, sty - 1.4, 0.3, 2.8 + sz, tc.alpha(sa * 0.5))
                }
            }
            if g.phase != .play || g.weather < 2 {
                // Orion stands over the winter desert, red Betelgeuse at the shoulder and blue Rigel at the foot; Sirius follows below
                let ox = W * 0.3, oy = GY * 0.3, oa = (dark - 0.3) * 1.3
                let orion: [(Double, Double, Double, UInt32)] = [(-6, -10, 1.3, 0xffb090), (6, -9, 1.0, 0xdfe8ff), (-2, -1, 0.9, 0xffffff), (0, 0, 0.9, 0xffffff), (2, 1, 0.9, 0xffffff), (-5, 10, 1.0, 0xdfe8ff), (7, 9, 1.3, 0xbcd4ff), (0.6, 4.6, 0.6, 0xffd0e0)]
                for st in orion { c.circ(ox + st.0, oy + st.1, st.2 * 0.6, Col(st.3, oa)) }
                c.circ(ox + 26, oy + 24, 1, Col(0xe8f2ff, oa)); c.glow(ox + 26, oy + 24, 5, Col(0xcfe0ff, 0.3 * oa), Col(0xcfe0ff, 0))
                // Jupiter riding high, steady and bright, and Venus low in the west while any dusk is left
                c.circ(W * 0.62, GY * 0.22, 0.9, Col(0xfff4d8, oa)); c.glow(W * 0.62, GY * 0.22, 4, Col(0xfff4d8, 0.25 * oa), Col(0xfff4d8, 0))
                if dark < 0.85 { c.circ(W * 0.12, GY * 0.7, 1.1, Col(0xffffff, oa)); c.glow(W * 0.12, GY * 0.7, 6, Col(0xffffff, 0.3 * oa), Col(0xffffff, 0)) }
                // a satellite crossing, steady and silent
                let sat = (NOW * 0.02).truncatingRemainder(dividingBy: 1.7)
                if sat < 1 { c.R(W * sat, GY * (0.16 + sat * 0.12), 0.7, 0.7, Col(0xffffff, 0.7 * oa * sin(sat * PI))) }
            }
        }
        // the Milky Way on clear desert nights, and now and then a shooting star
        let clearSky = g.phase != .play || g.weather < 2
        if dark > 0.6 && clearSky {
            let a = (dark - 0.6) * 2.5
            for i in 0..<160 {
                let n = Double(i) + 900
                let u = hashN(n)
                let bx = u * W * 1.1 - W * 0.05
                let by = GY * 0.75 - u * GY * 0.62 + (hashN(n + 1) - 0.5) * 22 * (0.6 + hashN(n + 2))
                c.R(bx, by, 0.6, 0.6, Col(0xe8eaff, a * (0.15 + 0.45 * hashN(n + 3))))
            }
            for i in 0..<7 {
                let u = Double(i) / 6
                c.glow(W * (0.05 + u * 0.95), GY * 0.75 - u * GY * 0.62, 26, Col(0xb8c0ff, 0.06 * a), Col(0xb8c0ff, 0))
            }
            let st = (NOW + 3).truncatingRemainder(dividingBy: 17)
            if st < 0.8 {
                let sx0 = W * (0.2 + hashN(floor((NOW + 3) / 17)) * 0.5), sy0 = GY * 0.12
                let p = st / 0.8
                c.seg(sx0 + p * 60 - 18, sy0 + p * 22 - 6.6, sx0 + p * 60, sy0 + p * 22, 0.7, Col(0xffffff, (1 - p) * 0.9))
            }
        }
        // New Year's Eve fireworks over town
        if g.fireworks {
            let cols: [Col] = [Col(0xff5a5a), Col(0xffd24a), Col(0x6ad0ff), Col(0xb48aff), Col(0x7aff9a), Col(0xffffff)]
            for k in 0..<5 {
                let cyc = 2.2 + Double(k) * 0.37
                let tt = (NOW + Double(k) * 0.9).truncatingRemainder(dividingBy: cyc) / cyc
                let id = floor((NOW + Double(k) * 0.9) / cyc) + Double(k) * 17
                let cx = W * (0.12 + hashN(id) * 0.76), cy = GY * (0.12 + hashN(id + 1) * 0.3)
                let col = cols[Int(hashN(id + 2) * 6) % 6]
                if tt < 0.25 {
                    let up = tt / 0.25
                    c.circ(cx, GY - (GY - cy) * up, 0.9, Col(0xfff0c0, 0.9))
                } else {
                    let p = (tt - 0.25) / 0.75
                    for j in 0..<18 {
                        let a = Double(j) / 18 * PI * 2
                        let r = p * (40 + hashN(id + 3) * 26)
                        let ex = cx + cos(a) * r, ey = cy + sin(a) * r + p * p * 12
                        c.seg(ex - cos(a) * 6 * (1 - p), ey - sin(a) * 6 * (1 - p), ex, ey, 0.9, col.alpha(0.5 * (1 - p)))
                        c.circ(ex, ey, 1.8 * (1 - p) + 0.4, col.alpha(1 - p * 0.9))
                    }
                    if p < 0.3 { c.glow(cx, cy, 60, col.alpha(0.4 * (1 - p * 3.3)), col.alpha(0)) }
                }
            }
        }
        // a rainbow the morning after rain
        if g.phase == .play && g.afterRain > 0 && t > 0.05 && t < 0.35 && g.weather < 3 {
            let rb: [Col] = [Col(0xff5a4a), Col(0xffa040), Col(0xffe060), Col(0x60d070), Col(0x5a9aff), Col(0x8a6aff)]
            for (k, col) in rb.enumerated() {
                c.arcStroke(W * 0.62, GY + 10, GY * 0.78 - Double(k) * 2.2, PI * 1.05, PI * 1.95, 2.2, col.alpha(0.22))
            }
        }
        // sun by day, moon by night
        if t < 0.7 {
            let f = t / 0.68
            let sx = W * (0.08 + 0.84 * f)
            let sy = GY - sin(PI * f) * GY * 0.82 + 4
            // high and white at noon, big and orange near the horizon, with slow rays and a thin halo
            let low = 1 - sin(PI * f)
            let disc = Col.mix(Col(0xfff6dc), Col(0xffb060), low * low)
            c.glow(sx, sy, 46 + low * 26, Col.mix(Col(0xfff0c0), Col(0xff9a50), low * low).alpha(0.55), Col(0xfff0c0, 0))
            for q in 0..<12 {
                let a = Double(q) / 12 * PI * 2 + NOW * 0.05
                let r0 = 9.0, r1 = 15 + 5 * sin(NOW * 0.7 + Double(q) * 1.9)
                c.seg(sx + cos(a) * r0, sy + sin(a) * r0, sx + cos(a) * r1, sy + sin(a) * r1, 0.6, disc.alpha(0.22))
            }
            c.ellStroke(sx, sy, 22, 22, 0.5, Col(0xffffff, 0.09))
            c.circ(sx, sy, 6.5 + low * 2.2, disc)
            c.circ(sx, sy, 4.6 + low * 1.6, Col.mix(Col(0xffffff), disc, 0.5))
        } else {
            // the moon: grey seas and a couple of craters, a phase that changes through the month, a faint ring
            let mx = W * 0.72, my = GY * 0.24
            c.glow(mx, my, 26, Col(0xdfe6ff, 0.3), Col(0xdfe6ff, 0))
            c.ellStroke(mx, my, 13, 13, 0.4, Col(0xffffff, 0.1))
            let ph = abs(sin(Double(g.day) * 0.105))
            moonDisc(mx, my, 5, ph > 0.92 ? 1 : ph)
        }

        // clouds: a few on clear days, a grey ceiling when it rains
        let wx = g.phase == .play ? g.weather : 0
        if wx >= 2 { c.R(0, 0, W, GY, Col(0x5a6274, wx == 3 ? 0.5 : 0.28)) }
        clouds(wx, sk.1)
        if g.phase == .play && wx < 2 && !g.inPast && !g.iceAge && !g.deep { contrails() }

        // from here down the world is drawn closer in: bigger people, rigs and plants, less empty sky
        let fullW = W, fullH = H
        let gys = GY + 2
        let text0 = g.texts.count, hit0 = g.hits.count
        c.save()
        c.translate(0, gys - GY * ZOOM)
        c.scale(ZOOM, ZOOM)
        W = fullW / ZOOM
        H = GY + (fullH - gys) / ZOOM

        // the ranges: far and hazy, then nearer and darker; each place has its own skyline
        let haze = sk.1
        ridge(0.06, 1.3 + seed, GY - 6, 62, Col.mix(Col(0x6a5a80), haze, 0.55).shade(1 - dark * 0.55))
        if ar == .dome {
            // Dome Rock itself: a big rounded granite dome close behind the camps
            let dx = W * 0.62 + 260 - cam * 0.14
            let rock = Col.mix(Col(0x8a5a44), haze, 0.22).shade(1 - dark * 0.6)
            c.ell(dx, GY + 4, 118, 64, rock)
            c.ell(dx + 30, GY + 2, 80, 52, rock.shade(0.9))
            c.ell(dx - 50, GY - 8, 40, 26, rock.shade(1.08))
        }
        let nearH = ar == .dome ? 30.0 : (FLAT_AREAS.contains(ar) ? 10.0 : 40.0)
        ridge(0.14, 4.1 + seed, GY - 2, nearH, Col.mix(Col(0x7a4f48), haze, 0.3).shade(1 - dark * 0.6))
        hillDetail(0.14, 4.1 + seed, GY - 2, nearH, Col.mix(Col(0x7a4f48), haze, 0.3).shade(1 - dark * 0.6))
        ridge(0.3, 8.7 + seed, GY + 1, ar == .skoolie ? 8 : (ar == .trail ? 24 : 17), Col.mix(Col(0x8a5a3e), haze, 0.12).shade(1 - dark * 0.65))
        hillDetail(0.3, 8.7 + seed, GY + 1, ar == .skoolie ? 8 : (ar == .trail ? 24 : 17), Col.mix(Col(0x8a5a3e), haze, 0.12).shade(1 - dark * 0.65))

        // a far stand of saguaros on the low hills
        if g.iceAge || g.deep {
            // ice age hills carry juniper and pinyon woodland, not cactus
            var jn = floor((cam * 0.3 - 20) / 13)
            while jn * 13 < cam * 0.3 + W + 20 {
                let wx = jn * 13 + hashN(jn + 8800) * 10
                let top = ridgeY(wx, 8.7 + seed, GY + 1, ar == .skoolie ? 8 : (ar == .trail ? 24 : 17))
                let jy = top + 1 + hashN(jn + 8810) * max(0, GY - top - 3)
                c.ell(wx - cam * 0.3, jy, 2.2 + hashN(jn + 8820) * 1.6, 1.6, (g.deep ? Col(0x5e8a4c) : Col(0x3e5a40)).shade(1 - dark * 0.6))
                jn += 1
            }
        } else if g.inPast || [Area.ltva, .dome, .trail, .scaddan, .roadrunner, .hijolly, .plomosa, .crystal, .palms, .desertbar].contains(ar) {
            var n = floor((cam * 0.3 - 20) / 46)
            while n * 46 < cam * 0.3 + W + 20 {
                if hashN(n + 900 + seed) < (g.inPast || ar == .dome || ar == .trail ? 0.85 : 0.5) {
                    let wx = n * 46 + hashN(n + 910) * 30
                    let sx = wx - cam * 0.3
                    let base = ridgeY(sx + cam * 0.3, 8.7 + seed, GY + 1, ar == .trail ? 24 : 17) + 2
                    saguaro(sx, base, 9 + hashN(n + 920) * 7, n + 930, Col.mix(Col(0x4a5a44), haze, 0.25).shade(1 - dark * 0.6), false)
                }
                n += 1
            }
        }
        if ar == .skoolie { river(haze) }
        if g.inPast { pastBackground(ar) } else { background(ar, haze) }
        // alpenglow: in the last half hour of sun the ranges go rose and gold, then fade to blue
        let t0 = g.dayT
        if t0 > 0.56 && t0 < 0.7 {
            let a = sin((t0 - 0.56) / 0.14 * PI)
            c.vfill(0, GY - 120, W, 120, [(0, Col(0xff9a7a, 0)), (0.6, Col(0xff8a6a, 0.16 * a)), (1, Col(0xffb07a, 0.1 * a))])
        }

        // the desert floor and the dirt road
        let paved = !g.inPast && (ar == .main || ar == .tyson)
        let dirt = paved ? Col(0xd2b488) : (ar == .trail ? Col(0xd4b282) : Col(0xdcbc8c))
        c.vfill(0, GY, W, H - GY, [(0, dirt), (1, Col(0xb48a5a))])
        c.R(0, GY, W, 1, Col(0xf0d8ac, 0.7))
        // far off, traffic on the interstate after dark: a crawl of headlights one way and tail lights the other along the foot of the ranges
        if dark > 0.4 && !g.inPast {
            for q in 0..<7 {
                let tq = Double(q)
                let dirq = q % 2 == 0 ? 1.0 : -1.0
                let raw = (hashN(tq + 7950) * (W + 40) + NOW * (5 + tq * 1.3) * dirq - cam * 0.05).truncatingRemainder(dividingBy: W + 40)
                let tfx = (raw < 0 ? raw + W + 40 : raw) - 20
                c.R(tfx, GY - 1.4 - Double(q % 2) * 0.5, 1, 0.5, (dirq > 0 ? Col(0xfff2c0) : Col(0xff5040)).alpha(0.8 * dark))
            }
        }
        // cloud shadows sliding slowly over the flats on a fair day
        if dark < 0.25 && wx < 2 {
            for q in 0..<3 {
                let cd = Double(q)
                let csx = (hashN(cd + 7900) * (W + 300) + NOW * (3 + cd)).truncatingRemainder(dividingBy: W + 300) - 150
                c.ell(csx, GY + 6 + cd * 9, 70 + cd * 20, 5 + cd * 2, Col(0x3a2c40, 0.07))
            }
        }
        washes()
        clutter()
        if !g.inPast && !g.iceAge && !g.deep && !paved && g.day >= 48 && g.day <= 100 { wildflowers(ar) }
        if g.area == .dome && !g.inPast { goldRoad() }
        if g.area == .palms && !g.inPast { palmTrailhead() }
        if g.area == .ltva && !g.inPast && dark > 0.55 && g.weather < 2 { starParty() }
        if g.deep && [Area.skoolie, .intaglios, .plomosa, .ltva, .roadrunner].contains(g.area) {
            // five million years back the lower valley holds water: a long arm of the Bouse sea lies between you and the hills
            let sea = Col(0x3f93b4).shade(1 - dark * 0.5)
            c.R(0, GY - 8, W, 9, sea)
            c.R(0, GY - 8.3, W, 0.6, Col(0xe8dcb8).shade(1 - dark * 0.5))
            for q in 0..<26 {
                let d = Double(q)
                let wx0 = (hashN(d + 9060) * (W + 40) + NOW * (2 + hashN(d + 9061) * 3)).truncatingRemainder(dividingBy: W + 40) - 20
                c.R(wx0, GY - 7 + hashN(d + 9062) * 7, 5 + hashN(d + 9063) * 9, 0.3, Col(0xe8f6ff, 0.55))
            }
            c.R(0, GY, W, 1.4, Col(0xf4ead0).shade(1 - dark * 0.5))
        }
        if g.iceAge || g.deep {
            // wetter country: the flats are grassy between the shrubs
            c.R(0, GY, W, H - GY, Col(0x7a8a4a, 0.24))
            var gn = floor(cam / 7) - 1
            while gn * 7 < cam + W + 7 {
                let gx = gn * 7 + hashN(gn + 8900) * 7 - cam
                let gy = GY + 2 + hashN(gn + 8910) * (H - GY - 4)
                for q in 0..<3 { c.seg(gx + Double(q) - 1, gy, gx + (Double(q) - 1) * 1.8, gy - 1.6 - hashN(gn + Double(q)) * 1.4, 0.3, Col(0x8a9a4e).shade(1 - dark * 0.5)) }
                gn += 1
            }
        }
        if paved {
            // Main Street and Kuehn Street are paved
            c.R(0, GY + 6, W, 11, Col(0x5a5450))
            var lx = -((cam).truncatingRemainder(dividingBy: 30))
            while lx < W { c.R(lx, GY + 11.2, 12, 0.8, Col(0xf2c14e, 0.8)); lx += 30 }
            // old asphalt: a concrete curb, white edge lines, patches, tar-sealed cracks, oil spots, a manhole here and there
            c.R(0, GY + 5.2, W, 0.9, Col(0xb8b0a4)); c.R(0, GY + 17, W, 0.7, Col(0x3a3632, 0.5))
            c.R(0, GY + 6.7, W, 0.4, Col(0xf4f0e8, 0.55)); c.R(0, GY + 16.1, W, 0.4, Col(0xf4f0e8, 0.55))
            var pn = floor(cam / 55) - 1
            while pn * 55 < cam + W + 55 {
                let px1 = pn * 55 + hashN(pn + 7700) * 40 - cam
                let pk = hashN(pn + 7710)
                if pk < 0.3 {
                    c.R(px1, GY + 7.4 + hashN(pn + 7720) * 5, 9 + hashN(pn + 7730) * 8, 3.4, Col(0x4a4541, 0.7))
                } else if pk < 0.65 {
                    var qx = px1, qy = GY + 7.5 + hashN(pn + 7720) * 7
                    for q in 0..<5 {
                        let ex = qx + 2.6, ey = qy + (hashN(pn * 5 + Double(q) + 7740) - 0.5) * 2.2
                        c.seg(qx, qy, ex, ey, 0.35, Col(0x2a2624, 0.75)); qx = ex; qy = ey
                    }
                } else if pk < 0.8 {
                    c.ell(px1, GY + 13.6, 3.2, 1, Col(0x2a2624, 0.35))
                } else if pk > 0.95 {
                    c.ell(px1, GY + 9, 2.6, 1, Col(0x3a3632)); c.ellStroke(px1, GY + 9, 2.6, 1, 0.3, Col(0x8a8580))
                }
                pn += 1
            }
        } else if g.inPast {
            // no road yet: just a foot trail worn into the desert
            c.R(0, GY + 9, W, 2.4, Col(0xe6cba0, 0.45))
        } else if ar == .trail {
            c.R(0, GY + 6, W, 11, Col(0xc9a372, 0.7))
            c.R(0, GY + 8.2, W, 1.3, Col(0x9a7448, 0.75))
            c.R(0, GY + 13.8, W, 1.3, Col(0x9a7448, 0.75))
        } else {
            c.R(0, GY + 7, W, 9, Col(0xe6cba0, 0.55))
            c.R(0, GY + 10, W, 0.8, Col(0xa98558, 0.5))
            c.R(0, GY + 13, W, 0.8, Col(0xa98558, 0.4))
            // a graded dirt road: a low berm on each edge, tyre tread pressed into the ruts, washboard across it
            c.R(0, GY + 6.6, W, 0.6, Col(0xf0dcb4, 0.5)); c.R(0, GY + 16, W, 0.6, Col(0x9a7a50, 0.35))
            var tr = -(cam.truncatingRemainder(dividingBy: 3))
            while tr < W {
                c.R(tr, GY + 9.9, 1.3, 0.35, Col(0x7a5a38, 0.35)); c.R(tr + 1.5, GY + 10.4, 1.3, 0.35, Col(0x7a5a38, 0.3))
                c.R(tr, GY + 12.9, 1.3, 0.35, Col(0x7a5a38, 0.3)); c.R(tr + 1.5, GY + 13.4, 1.3, 0.35, Col(0x7a5a38, 0.25))
                tr += 3
            }
            var wb = -(cam.truncatingRemainder(dividingBy: 7))
            while wb < W { c.R(wb, GY + 7.4, 0.5, 8.2, Col(0x8a6a44, 0.1)); wb += 7 }
        }
        if ar == .trail && g.phase == .play {
            var pts: [Double] = [0, GY + 3]
            var x = 0.0
            while x <= W + 4 { pts.append(x); pts.append(GY + g.ground(x + cam)); x += 4 }
            pts.append(W + 4); pts.append(GY + 3)
            c.poly(Col(0xc9a372), pts)
            x = 0
            while x <= W { c.R(x, GY + g.ground(x + cam) - 0.4, 4.4, 0.9, Col(0xe0c49a)); x += 4 }
        }
        if !paved {
            var r0 = floor((cam - 40) / 90)
            while r0 * 90 < cam + W + 40 {
                if hashN(r0 + 2100 + seed) < 0.55 { rock(r0 * 90 + hashN(r0 + 2110) * 60 - cam, GY + 2 + hashN(r0 + 2120) * 3, 1.6 + hashN(r0 + 2130) * 2.6) }
                r0 += 1
            }
            if ar != .trail {
                // bunches of dry winter grass, stirring a little in the air
                var tn = floor(cam / 23) - 1
                while tn * 23 < cam + W + 23 {
                    if hashN(tn + 7800 + seed) < 0.6 {
                        let tx0 = tn * 23 + hashN(tn + 7810) * 23 - cam
                        let far = hashN(tn + 7820) < 0.4
                        let ty0 = far ? GY + 2 + hashN(tn + 7830) * 3.6 : GY + 18 + hashN(tn + 7830) * max(1, H - GY - 21)
                        let tk = far ? 0.8 : 1.25
                        let tc = (hashN(tn + 7840) < 0.5 ? Col(0xc8b070) : Col(0xa89a5a)).shade(1 - dark * 0.45)
                        c.ell(tx0, ty0 + 0.2, 1.8 * tk, 0.4, Col(0x000000, 0.12))
                        for q in 0..<6 {
                            let dq = Double(q) - 2.5
                            c.seg(tx0 + dq * 0.4 * tk, ty0, tx0 + dq * 1.1 * tk + sin(NOW * 1.6 + tn) * 0.3, ty0 - (2.6 - abs(dq) * 0.5) * tk, 0.3, tc)
                        }
                    }
                    tn += 1
                }
            }
        }
        // the desert floor is strewn with rock everywhere: gravel, fist-sized stones, a few as big as a bowling ball,
        // dark with desert varnish and lit on top
        let tones: [Col] = [Col(0x6a4a38), Col(0x7e5a44), Col(0x5a4a44), Col(0x8a6a50), Col(0x4e3c34)]
        var n = floor(cam / 5) - 2
        while n * 5 < cam + W + 10 {
            for q in 0..<2 {
                let d = n * 2 + Double(q)
                let sx = n * 5 + hashN(d + 50) * 5 - cam
                let depth = hashN(d + 60)
                let sy = GY + 2.5 + depth * (H - GY - 4)
                if paved && sy < GY + 18.5 { continue }
                let big = hashN(d + 70)
                let r: Double = big > 0.96 ? 1.1 + hashN(d + 75) * 0.5 : (big > 0.75 ? 0.6 + hashN(d + 75) * 0.4 : 0.25 + hashN(d + 75) * 0.3)
                let k = r * (0.8 + depth * 0.5)
                let col = tones[Int(hashN(d + 80) * 5) % 5].shade(1 - dark * 0.45)
                c.ell(sx, sy, k * 1.25, k * 0.8, col)
                if k > 0.6 { c.ell(sx - k * 0.25, sy - k * 0.28, k * 0.7, k * 0.35, col.shade(1.3)) }
            }
            n += 1
        }

        // cactus and brush along the strip: dense at Dome Rock, sparse in town, palms by the river
        let skip = g.inPast ? 0 : (paved ? 0.7 : (ar == .ltva ? 0.3 : 0))
        let sagCut = g.inPast ? 0.5 : 0.3
        n = floor((cam - 80) / 64)
        while n * 64 < cam + W + 80 {
            if hashN(n + 77 + seed) >= skip {
                let wx = n * 64 + hashN(n + 3) * 44
                let sx = wx - cam
                let k = hashN(n + 31 + seed)
                if g.deep { deepPlant(sx, k, n) }
                else if g.iceAge { icePlant(sx, k, n) }
                else if ar == .dome && wx > 2700 && !g.inPast {
                    // Gold Nugget Road is thick with it: two or three plants where the flats have one
                    goldPlant(sx, k, n)
                    goldPlant(sx + 24 + hashN(n + 41) * 10, hashN(n + 131 + seed), n + 500)
                    if hashN(n + 43) < 0.6 { goldPlant(sx - 20 - hashN(n + 47) * 8, hashN(n + 231 + seed), n + 900) }
                }
                else if ar == .skoolie && g.inPast && k < 0.4 { cottonwood(sx, GY + 1, n) }
                else if ar == .skoolie && k < 0.25 { palm(sx, GY + 1, 40 + hashN(n + 5) * 22, n) }
                else if k < sagCut && CALIFORNIA_AREAS.contains(ar) {
                    // saguaros stop at the river: on the California side it's ironwood, palo verde and smoke tree in the washes
                    let t2 = hashN(n + 93)
                    if t2 < 0.4 { ironwood(sx, GY + 1, n) } else if t2 < 0.75 { paloverde(sx, GY + 1, n) } else { creosote(sx, GY + 1, n) }
                }
                else if k < sagCut {
                    if hashN(n + 91) < 0.1 { sagSkeleton(sx, GY + 1, 30 + hashN(n + 5) * 24, n) } else { saguaro(sx, GY + 1, 22 + hashN(n + 5) * 36, n, SAG, true) }
                }
                else if k < 0.48 { cholla(sx, GY + 1, 0.8 + hashN(n + 6) * 0.5, n) }
                else if k < 0.57 { creosote(sx, GY + 1, n) }
                else if k < 0.62 { brittlebush(sx, GY + 1, n) }
                else if k < 0.72 { ocotillo(sx, GY + 1, n) }
                else if k < 0.78 { barrel(sx, GY + 1, 0.9 + hashN(n + 8) * 0.5, n) }
                else if k < 0.85 { beavertail(sx, GY + 1, n) }
                else if k < 0.91 { paloverde(sx, GY + 1, n) }
                else if k < 0.96 { mesquite(sx, GY + 1, n) }
                else { ironwood(sx, GY + 1, n) }
            }
            n += 1
        }

        if g.zooShow {
            let zx = g.px - cam
            bisonAntiquus(zx - 100, GY + 2, 1, NOW); glyptodont(zx - 62, GY + 2, 1, NOW); shortFacedBear(zx - 24, GY + 2, 1, NOW)
            let zy = GY + 20.0
            hoofed(zx - 104, zy, 1, 0, 0); hoofed(zx - 78, zy, 1, 1, 1); hoofed(zx - 52, zy, 1, 3, 2); burro(zx - 28, zy, 3)
            coyote(zx + 22, zy, NOW * 2); javelina(zx + 42, zy, NOW * 8); quail(zx + 54, zy, NOW * 6); roadrunner(zx + 70, zy, NOW * 8); jackrabbit(zx + 92, zy, 0.2)
            smilodon(zx + 22, GY + 2, 1.1); hunter(zx + 46, GY + 2, 61, NOW * 5); direWolf(zx + 68, GY + 2, 1.1, NOW); grazer(zx + 100, GY + 2, 1.05, 2, true)
        }
        if g.plantShow {
            let px0 = 30.0
            beavertail(px0, GY + 1, 5); beavertail(px0 + 22, GY + 1, 19); cholla(px0 + 44, GY + 1, 1, 3); cholla(px0 + 64, GY + 1, 0.8, 17)
            paloverde(px0 + 100, GY + 1, 7); mesquite(px0 + 160, GY + 1, 11); ironwood(px0 + 225, GY + 1, 13); cottonwood(px0 + 285, GY + 1, 2)
        }
        if g.phase == .title {
            // a rig rolling in at sunset, dust behind it
            let rx = (NOW * 24).truncatingRemainder(dividingBy: W + 160) - 80
            for i in 0..<5 {
                let d = Double(i)
                c.circ(rx - 50 - d * 9, GY + 9 - d * 1.2, 3 + d * 1.6, Col(0xe8d0a8, 0.3 - d * 0.05))
            }
            rig(.skoolie, rx, GY + 12, 2, 1)
        } else {
            if g.phase == .play {
                let town = !g.inPast && (ar == .main || ar == .tyson)
                let kl = g.inPast ? 0 : (town ? 2 : Int(hashN(Double(ar.rawValue) * 7.3 + 1) * 4) % 4)
                let kr = g.inPast ? 0 : (town ? 3 : Int(hashN(Double(ar.rawValue) * 5.1 + 2) * 4) % 4)
                if ar == .main { mainWestEnd(20 - cam) } else { edgeBlock(20 - cam, kl, 1) }
                edgeBlock(g.WORLD - 20 - cam, kr, -1)
            }
            if !g.inPast && (ar == .main || ar == .tyson) { parkRow(ar == .main ? PARK_ROW_MAIN : PARK_ROW_TYSON, ar == .main ? 7220 : 3360) }
            for (i, sp) in g.spots.enumerated() { spot(i, sp) }
            if g.phase == .play && g.inPast {
                pastWild(ar)
            } else if g.phase == .play {
                critters(ar)
                eventCrowds(ar)
                if ar == .main { mainDecor() }
                manners()
            }
            if g.phase == .play && !g.inPast && g.area == .main && g.on(EV_PARADE) { parade() }
            if g.phase == .play { drawYou(); drawPassing(); coldMorning() }
            if g.phase == .play && !g.inPast && (ar == .main || ar == .tyson) { streetTraffic(ar) }
        }

        if wx == 1 { wind() }
        if wx == 3 { rain() }

        // dusk colour, then night, then the fires and lamps
        let dusk = clampD(1 - abs(t - 0.62) / 0.08, 0, 1)
        if dusk > 0 { c.R(0, 0, W, H, Col(0xff7a30, 0.1 * dusk)) }
        if dark > 0 { c.R(0, 0, W, H, Col(0x0a1030, 0.42 * dark)) }
        if dark > 0.15 {
            for l in lights {
                c.glow(l.0, l.1, l.2, Col(0xffb050, 0.5 * dark), Col(0xffb050, 0))
                c.glow(l.0, l.1, l.2 * 0.42, Col(0xffe0a0, 0.26 * dark), Col(0xffe0a0, 0))
                // and each one lays a pool of light on the ground beneath it
                if l.1 > GY - 60 { c.ell(l.0, GY + 3, l.2 * 0.9, 2.2, Col(0xffb050, 0.07 * dark)) }
            }
        }

        if g.iceAge { c.R(0, 0, W, H, Col(0x9ab8c8, 0.1)) }
        if g.deep { c.R(0, 0, W, H, Col(0xffe6a8, 0.07)) }
        // the step through time: a bright flash that fades
        if g.flashT > 0 { c.R(0, 0, W, H, Col(0xfff4d8, clampD(g.flashT, 0, 1))) }

        // floating notes and the ring
        for f in g.floaters {
            // each note pops in a little big with a ring opening under it, then drifts up and fades
            let pop = 1 + 0.45 * max(0, 0.22 - f.t) / 0.22
            if f.t < 0.5 {
                let rp = f.t / 0.5
                c.ellStroke(f.x - cam, f.y + 5 + f.t * 9, 4 + rp * 14, 1.2 + rp * 3.4, 0.5, f.col.alpha(0.55 * (1 - rp)))
            }
            g.text(f.s, f.x - cam, f.y, 6.5 * pop, f.col.alpha(clampD(1.8 - f.t, 0, 1)), bold: true)
        }
        if g.phase == .play && g.active >= 0 { ring(g.active) }

        // back to screen units; move the labels and tap targets drawn in the world to where they landed
        c.restore()
        W = fullW; H = fullH
        // the light itself has a colour: warm gold in the hour after sunrise and before sunset, a cool blue wash at night
        let gh = g.hour()
        let warm = max(clampD(1 - abs(gh - 7.2) / 1.4, 0, 1), clampD(1 - abs(gh - 17) / 1.4, 0, 1))
        if warm > 0 && g.phase == .play { c.R(0, 0, W, H, Col(0xffb060, 0.07 * warm)) }
        if dark > 0.6 { c.R(0, 0, W, H, Col(0x2a3a6a, 0.08 * (dark - 0.6) / 0.4)) }
        // the frame falls off a little toward its edges, like a lens
        c.linear(0, 0, 44, H, 0, 0, 44, 0, [(0, Col(0x000000, 0.14)), (1, Col(0x000000, 0))])
        c.linear(W - 44, 0, 44, H, W - 44, 0, W, 0, [(0, Col(0x000000, 0)), (1, Col(0x000000, 0.14))])
        c.vfill(0, 0, W, 22, [(0, Col(0x000000, 0.12)), (1, Col(0x000000, 0))])
        c.vfill(0, H - 20, W, 20, [(0, Col(0x000000, 0)), (1, Col(0x000000, 0.16))])
        for i in text0..<g.texts.count {
            g.texts[i].x *= ZOOM
            g.texts[i].y = gys + (g.texts[i].y - GY) * ZOOM
            g.texts[i].size *= ZOOM
            g.texts[i].wrap *= ZOOM
            // a speech bubble or label near the edge slides in so none of it is cut off
            if g.texts[i].plate && g.texts[i].align == 0 && g.texts[i].wrap == 0 {
                let tw = Double(g.texts[i].s.count) * g.texts[i].size * 0.5 + 10
                if g.texts[i].y < 28 { g.texts[i].y = 28 }
                let rightPad = g.texts[i].y < 124 ? 52.0 : 2.0
                if tw < fullW - 8 - rightPad { g.texts[i].x = clampD(g.texts[i].x, g.safeL + tw / 2 + 2, fullW - g.safeR - tw / 2 - rightPad) }
            }
        }
        // two plated labels never sit on each other: the later one steps up until it is clear
        var placed: [(Double, Double, Double, Double)] = []
        for i in text0..<g.texts.count where g.texts[i].plate && g.texts[i].align == 0 && g.texts[i].wrap == 0 {
            let tw = Double(g.texts[i].s.count) * g.texts[i].size * 0.5 + 10, th = g.texts[i].size * 1.9
            var tries = 0
            while tries < 5, placed.contains(where: { abs($0.0 - g.texts[i].x) < ($0.2 + tw) / 2 && abs($0.1 - g.texts[i].y) < ($0.3 + th) / 2 }) {
                g.texts[i].y -= th + 1; tries += 1
            }
            if g.texts[i].y < 28 { g.texts[i].y += (th + 1) * Double(tries + 1) }
            placed.append((g.texts[i].x, g.texts[i].y, tw, th))
        }
        for i in hit0..<g.hits.count {
            let h = g.hits[i]
            g.hits[i] = Hit(id: h.id, x: h.x * ZOOM, y: gys + (h.y - GY) * ZOOM, w: h.w * ZOOM, h: h.h * ZOOM)
        }
    }

    /// Your rig, your toy and you, with a soft glow on whatever you can tap.
    /// Desert winter mornings are cold: before about nine your breath shows, and frost silvers the ground until the sun gets on it.
    private func coldMorning() {
        let h = g.hour()
        if h < 5.5 || h > 9.5 || g.inPast || g.deep || g.iceAge { return }
        let k = h < 7.5 ? 1.0 : (9.5 - h) / 2
        // frost: a pale sheen on the ground and a few glints
        c.vfill(0, GY, W, 16, [(0, Col(0xeef4fa, 0.34 * k)), (1, Col(0xeef4fa, 0.08 * k))])
        // ground mist lying in the low places until the sun gets on it, and frost stars winking on the dirt
        for q in 0..<6 {
            let md = Double(q) + 9320
            let mx = (hashN(md) * (W + 240) + NOW * (2 + hashN(md + 1) * 2)).truncatingRemainder(dividingBy: W + 240) - 120
            c.ell(mx, GY - 1 - hashN(md + 2) * 5, 46 + hashN(md + 3) * 30, 2.6 + hashN(md + 4) * 1.6, Col(0xeef4fa, 0.13 * k))
        }
        var fn = floor(cam / 29) - 1
        while fn * 29 < cam + W + 29 {
            let fd = fn + 9340
            let tw = sin(NOW * 2.4 + fd * 1.7)
            if tw > 0.7 {
                let fsx = fn * 29 + hashN(fd) * 29 - cam, fsy = GY + 3 + hashN(fd + 1) * (H - GY - 6)
                let fa = (tw - 0.7) / 0.3 * k
                c.R(fsx - 1.3, fsy - 0.12, 2.6, 0.25, Col(0xffffff, 0.8 * fa)); c.R(fsx - 0.12, fsy - 1.3, 0.25, 2.6, Col(0xffffff, 0.8 * fa))
            }
            fn += 1
        }
        for q in 0..<26 { let d2 = Double(q) + 9300; let fx = (hashN(d2) * 1400 - cam * 1.0).truncatingRemainder(dividingBy: W + 40); if fx > 0 && sin(NOW * 3 + d2) > 0.6 { c.circ(fx, GY + 2 + hashN(d2 + 1) * 10, 0.6, Col(0xffffff, 0.8 * k)) } }
        if g.inRig || g.onToy { return }
        // your breath, a soft puff every couple of seconds
        let cyc = (NOW * 0.55).truncatingRemainder(dividingBy: 1)
        if cyc < 0.5 {
            let p = cyc / 0.5
            let bx = g.px - cam + g.face * (3 + p * 7), by = GY - 21 - p * 3
            c.ell(bx, by, 2 + p * 4.4, 1.5 + p * 2.6, Col(0xf8fbff, 0.75 * (1 - p) * k))
        }
    }

    private func drawYou() {
        let pulse = 0.3 + 0.14 * sin(NOW * 4)
        if let t = g.moveTarget {
            // where you pointed
            let mx = t - cam, b = abs(sin(NOW * 5)) * 1.6
            c.ell(mx, GY + 6, 4.4, 1.3, GOLD.alpha(0.45)); c.arcStroke(mx, GY + 6, 5.4 + b, 0, PI * 2, 0.3, GOLD.alpha(0.5))
            c.poly(GOLD, [mx - 2.4, GY - 3 - b, mx + 2.4, GY - 3 - b, mx, GY + 1.6 - b])
        }
        if g.rigHere && !g.inRig {
            // always know which way home is; when you're run down, the camp itself is pointed out
            let rx0 = g.rigX - cam
            // mid-March your visiting friend sits out by your rig in a borrowed camp chair
            if g.day >= 72 && g.day <= 75 && g.rigArea == g.area && dark < 0.6 && rx0 > -40 && rx0 < W + 40 {
                let fx = rx0 + 34
                c.seg(fx - 2, GY + 0.5, fx + 1.6, GY - 3.5, 0.5, Col(0x3a3a3e)); c.seg(fx + 2, GY + 0.5, fx - 1.6, GY - 3.5, 0.5, Col(0x3a3a3e)); c.R(fx - 2.4, GY - 4.1, 4.8, 1, Col(0xc8281e))
                seated(fx, GY - 4.1, 955, 1)
                c.RR(fx + 2.4, GY - 8.4, 1.4, 1.8, 0.4, Col(0xf4f1ea))
            }
            let b = abs(sin(NOW * 4)) * 2.4
            let lx = g.safeL / ZOOM
            if rx0 < -70 {
                c.poly(GOLD, [lx + 8 - b, GY - 20, lx + 15 - b, GY - 24.4, lx + 15 - b, GY - 15.6])
                g.text("your camp", lx + 18 - b, GY - 20, 4.2, GOLD, align: 1, bold: true, plate: true)
            } else if rx0 > W + 70 {
                let rx1 = W - g.safeR / ZOOM
                c.poly(GOLD, [rx1 - 8 + b, GY - 20, rx1 - 15 + b, GY - 24.4, rx1 - 15 + b, GY - 15.6])
                g.text("your camp", rx1 - 18 + b, GY - 20, 4.2, GOLD, align: 2, bold: true, plate: true)
            } else if g.health < 60 && !g.nearRig && !g.onToy {
                tapArrow(rx0 + 44, GY - 30, "Rest by your fire here")
            }
        }
        if g.rigHere {
            let rx = g.rigX - cam
            let def = RIGS[g.rig.rawValue]
            if g.nearRig && !g.inRig {
                c.glow(rx, GY - def.high * 0.45, def.len * 0.85, Col(0xffe9a0, pulse), Col(0xffe9a0, 0))
            }
            rig(g.rig, rx, GY + (g.inRig ? 12 : 0), g.panels, g.rigFace)
            if g.rig != .tent { rigCustom(rx, GY + (g.inRig ? 12 : 0), def, g.rigFace, 1) }
            if g.rig != .tent { gear(rx, GY + (g.inRig ? 12 : 0), def, g.rigFace, !g.inRig) }
            if g.nearRig && !g.inRig && !g.onToy && g.rig != .tent && g.phase == .play {
                g.text("Paint & flag", rx, GY + 8, 4, GOLD, bold: true, plate: true)
            }
            if g.nearRig {
                g.hits.append(Hit(id: 50, x: rx - def.len / 2 - 8, y: GY - def.high - 12, w: def.len + 16, h: def.high + 14))
                if !g.inRig && !g.onToy && g.rig != .tent { g.hits.append(Hit(id: 59, x: rx - 24, y: GY + 2, w: 48, h: 13)) }
                if !g.inRig && !g.onToy {
                    if g.rig != .tent && !g.shown.contains("rigUsed") { tapArrow(rx, GY - def.high - 4, "Tap here to drive") }
                    else { g.text(g.rig == .tent ? "Your tent" : "Tap to drive", rx, GY - def.high - 8, 5.5, CREAM) }
                }
            }
        }
        if g.toy >= 0 && g.toyHere && !g.inRig {
            let tx = (g.onToy ? g.px : g.toyX) - cam
            let len = TOYS[g.toy].len
            if g.onToy && abs(g.vx) > 25 {
                for i in 0..<4 {
                    let d = Double(i)
                    c.circ(tx - g.face * (14 + d * 7), GY + 3 - d * 1.1, 2.2 + d * 1.2, Col(0xe8d0a8, 0.28 - d * 0.05))
                }
            }
            if g.nearToy && !g.onToy {
                c.glow(tx, GY - 8, len * 0.9, Col(0xffe9a0, pulse), Col(0xffe9a0, 0))
                if !g.shown.contains("toyUsed") { tapArrow(tx, GY - 22, "Tap here to ride") } else { g.text("Tap to ride", tx, GY - 36, 5, CREAM, plate: true) }
            }
            let gx = (g.onToy ? g.px : g.toyX)
            let tb = (g.onToy ? GY + 7 : GY + 2) + g.ground(gx)
            if g.area == .trail {
                // tilt with the ground, and buck a little at speed
                let hop = g.onToy ? abs(sin(gx * 0.09)) * min(1, abs(g.vx) / 160) * 2.4 : 0
                c.save()
                c.translate(tx, tb - hop)
                c.rotate(g.slope(gx) * 0.9)
                toy(g.toy, 0, 0, g.onToy ? g.face : 1, g.onToy ? g.look : -1, g.onToy ? g.walk : 0)
                toyFlag(0, 0, g.onToy ? g.face : 1)
                c.restore()
            } else {
                toy(g.toy, tx, tb, g.onToy ? g.face : 1, g.onToy ? g.look : -1, g.onToy ? g.walk : 0)
                toyFlag(tx, tb, g.onToy ? g.face : 1)
            }
            if g.nearToy || (!g.inRig && !g.onToy) {
                g.hits.append(Hit(id: 51, x: tx - len / 2 - 18, y: GY - 40, w: len + 36, h: 60))
            }
        }
        if g.hasDog && !g.inRig {
            let dx = g.px - g.face * (g.onToy ? 26 : 13)
            let happy = NOW - g.petT < 2.5
            dog(dx - cam, GY + 6 + g.ground(dx) - (happy ? abs(sin(NOW * 12)) * 2 : 0), g.face, g.walk * (g.onToy ? 1.6 : 1) + (abs(g.vx) > 4 ? 0 : NOW * (happy ? 6 : 0.5)), g.dogCholla)
            if happy {
                let t = (NOW - g.petT) / 2.5
                for k in 0..<3 {
                    let hx = dx - cam + Double(k - 1) * 5, hy = GY - 4 - t * 18 - Double(k) * 3
                    c.circ(hx - 1, hy, 1.3, Col(0xe0405a, 1 - t)); c.circ(hx + 1, hy, 1.3, Col(0xe0405a, 1 - t))
                    c.poly(Col(0xe0405a, 1 - t), [hx - 2.3, hy + 0.4, hx + 2.3, hy + 0.4, hx, hy + 3])
                }
            }
            if !g.onToy && g.phase == .play { g.hits.append(Hit(id: 76, x: dx - cam - 12, y: GY - 10, w: 24, h: 22)) }
        }
        if !g.inRig && !g.onToy {
            let ux = g.px - cam, uy = GY + 6 + g.ground(g.px)
            let going = abs(g.vx) > 4
            if !g.inPast && g.area != .main && g.area != .tyson {
                // boot prints in the dust behind you, fading out
                let step = 7.0
                let k0 = floor(g.px / step)
                for q in 1..<7 {
                    let wx = (k0 - g.face * Double(q)) * step
                    let fy = GY + 6.6 + g.ground(wx) + (Int(abs(k0) + Double(q)) % 2 == 0 ? 0.5 : -0.3)
                    c.ell(wx - cam, fy, 1.1, 0.45, Col(0x7a5a3a, 0.3 - Double(q) * 0.04))
                }
            }
            if going {
                // each step kicks up a little dust at the heel
                let kick = abs(sin(g.walk))
                for q in 0..<3 {
                    let dq = Double(q)
                    c.circ(ux - g.face * (3 + dq * 2.4), uy - 0.4 - dq * 0.7 * kick, 0.9 + dq * 0.6, Col(0xe8d0a8, (0.26 - dq * 0.07) * kick))
                }
            }
            if dark > 0.5 {
                // a headlamp after dark: a soft cone on the ground ahead of you
                let hk = min(1, (dark - 0.5) * 3)
                c.poly(Col(0xfff2c0, 0.1 * hk), [ux + g.face * 1.5, uy - 19.5, ux + g.face * 34, uy - 4, ux + g.face * 34, uy + 1.5, ux + g.face * 8, uy + 1.5])
                c.ell(ux + g.face * 24, uy + 0.6, 12, 1.8, Col(0xfff2c0, 0.16 * hk))
                lights.append((ux + g.face * 16, uy - 4, 15))
            }
            person(ux, uy, g.look, g.face, g.walk, going)
            if dark > 0.5 { c.circ(ux + g.face * 1.6, uy - 19.6, 0.7, Col(0xfffbe0)) }
        }
    }

    /// The extras on your own rig: a roof rack, a Starlink dish, and the awning rolled out when you're parked.
    private func gear(_ rx: Double, _ base: Double, _ def: RigDef, _ dir: Double, _ parked: Bool) {
        let roof = base - def.high - 0.5
        let half = def.len / 2
        if g.upgrades.contains(UP_RACK) {
            let fx = rx + dir * half * 0.42
            c.R(fx - 9, roof - 4, 18, 0.8, Col(0x2a2a2a))
            c.R(fx - 9, roof - 4, 0.8, 4, Col(0x2a2a2a)); c.R(fx + 8.2, roof - 4, 0.8, 4, Col(0x2a2a2a))
            c.RR(fx - 7, roof - 8, 8, 4.4, 0.8, Col(0x3a5a7a)); c.RR(fx + 1.4, roof - 7, 5, 3.4, 0.6, Col(0x8a6238))
            // a ratchet strap over the load, a red fuel can on the end, a second rail under the basket
            c.R(fx - 3.4, roof - 8.2, 0.5, 4.6, Col(0xf2c14e)); c.R(fx + 3.6, roof - 7.2, 0.5, 3.6, Col(0xf2c14e))
            c.RR(fx + 7, roof - 9.4, 2.6, 5.4, 0.5, Col(0xc8281e)); c.R(fx + 7.8, roof - 10, 1, 0.8, Col(0x2a2a2a))
            c.R(fx - 9, roof - 2, 18, 0.4, Col(0x2a2a2a))
        }
        if g.upgrades.contains(UP_STARLINK) {
            let dx = rx - dir * half * 0.62
            c.R(dx - 0.5, roof - 4, 1, 4, Col(0x8a8a8a))
            c.RR(dx - 4, roof - 6, 8, 2.4, 1.2, Col(0xf4f4f0))
            // the dish face catching the sky, a green status light, the cable running off along the roof
            c.R(dx - 3.4, roof - 5.9, 6.8, 0.4, Col(0xd8d8d4)); c.circ(dx + 3, roof - 4.4, 0.3, Col(0x40e070))
            c.curve(dx, roof - 1, dx + dir * 3, roof + 0.4, dx + dir * 6, roof, 0.25, Col(0x2a2a2a))
        }
        if g.upgrades.contains(UP_AWNING) && parked {
            // rolled out over the door side, striped, on two poles
            let a0 = rx - half * 0.55, a1 = rx + half * 0.35
            let top = roof + 2.4, low = roof + 2.4 + def.high * 0.15
            let stripes: [Col] = [Col(0x3a6ea5), Col(0xf4f1ea)]
            let n = 6
            for k in 0..<n {
                let u0 = Double(k) / Double(n), u1 = Double(k + 1) / Double(n)
                c.poly(stripes[k % 2], [a0 + (a1 - a0) * u0, top, a0 + (a1 - a0) * u1, top, a0 + (a1 - a0) * u1 + 2, low, a0 + (a1 - a0) * u0 + 2, low])
            }
            c.R(a0 + 1.6, low, 0.8, base - low + 2, Col(0x9a9a9a)); c.R(a1 + 1.6, low, 0.8, base - low + 2, Col(0x9a9a9a))
            c.ell(rx - half * 0.1, base + 0.4, half * 0.5, 1.4, Col(0x000000, 0.12))
            // a scalloped valance along the front edge, guy lines pegged out, an outdoor mat, and a string of warm bulbs after dark
            for k in 0..<n {
                c.arcFill(a0 + (a1 - a0) * (Double(k) + 0.5) / Double(n) + 2, low, (a1 - a0) / Double(n) / 2, 0, PI, stripes[k % 2])
            }
            c.seg(a0 + 2, low, a0 - 4, base + 1, 0.2, Col(0xd8d8d4, 0.7)); c.seg(a1 + 2, low, a1 + 8, base + 1, 0.2, Col(0xd8d8d4, 0.7))
            c.R(rx - half * 0.5, base + 0.6, half * 0.8, 1.2, Col(0x4a7a6a).shade(1 - dark * 0.4))
            if dark > 0.3 {
                for k in 0..<7 { c.circ(a0 + 2 + (a1 - a0) * Double(k) / 6, low + 2.6 + sin(Double(k) * 1.1) * 0.3, 0.5, Col(0xffd68a)) }
                lights.append((rx - half * 0.1, low + 3, 16))
            }
        }
    }

    private func river(_ haze: Col) {
        let top = GY - 11
        let water = Col.mix(Col(0x2e6f8e), haze, 0.25).shade(1 - dark * 0.6)
        c.vfill(0, top, W, GY - top + 1, [(0, water.shade(1.15)), (1, water)])
        c.R(0, top - 1, W, 1.4, Col.mix(Col(0x4a6a3a), haze, 0.3).shade(1 - dark * 0.6))
        // the far bank: tamarisk and arrowweed
        var n = floor((cam * 0.5 - 20) / 18)
        while n * 18 < cam * 0.5 + W + 20 {
            let sx = n * 18 + hashN(n + 1500) * 10 - cam * 0.5
            let fr = 3 + hashN(n + 1510) * 3
            let fc = Col.mix(Col(0x5a7048), haze, 0.35).shade(1 - dark * 0.6)
            if hashN(n + 1520) < 0.22 {
                // a cottonwood or willow standing over the brush
                let th = 9 + hashN(n + 1530) * 6
                c.seg(sx, top, sx + 0.6, top - th * 0.6, 0.8, Col.mix(Col(0x6a5a48), haze, 0.3).shade(1 - dark * 0.6))
                c.seg(sx + 0.4, top - th * 0.45, sx - 2.4, top - th * 0.8, 0.45, Col.mix(Col(0x6a5a48), haze, 0.3).shade(1 - dark * 0.6))
                let lc = Col.mix(Col(0x8a8a48), haze, 0.35).shade(1 - dark * 0.6)
                c.ell(sx - 2.4, top - th * 0.82, 3.4, 2.2, lc.shade(0.86)); c.ell(sx + 1.8, top - th * 0.9, 3.8, 2.6, lc); c.ell(sx, top - th * 1.05, 2.8, 2, lc.shade(1.1))
            } else {
                c.ell(sx - fr * 0.5, top - 1.4, fr * 0.8, fr * 0.55, fc.shade(0.86)); c.ell(sx + fr * 0.5, top - 1.8, fr * 0.7, fr * 0.7, fc)
                c.ell(sx, top - fr * 0.7, fr * 0.6, fr * 0.5, fc.shade(1.1))
                for q in 0..<3 { c.seg(sx - fr + Double(q) * fr, top, sx - fr + Double(q) * fr + 0.6, top - fr * 1.25, 0.25, fc.shade(0.9)) }
            }
            n += 1
        }
        // glints drifting downstream
        for i in 0..<18 {
            let d = Double(i)
            let gx = (hashN(d + 1600) * W + NOW * (6 + hashN(d + 1610) * 6) - cam * 0.6).truncatingRemainder(dividingBy: W + 20)
            let gy = top + 2 + hashN(d + 1620) * 8
            c.R(gx < 0 ? gx + W + 20 : gx, gy, 3 + hashN(d + 1630) * 5, 0.6, Col(0xffffff, 0.35 * (0.5 + 0.5 * sin(NOW * 2 + d))))
        }
        // the far bank mirrored dark in the water; mallards trailing wakes, a great blue heron in the shallows, a kayak going by
        let rs = 1 - dark * 0.5
        c.vfill(0, top, W, 3.4, [(0, Col(0x2a4a30, 0.35 * rs)), (1, Col(0x2a4a30, 0))])
        var rn = floor((cam * 0.8) / 150) - 1
        while rn * 150 < cam * 0.8 + W + 150 {
            let rx = rn * 150 + hashN(rn + 1640) * 110 - cam * 0.8
            let rk = hashN(rn + 1650)
            let ry = top + 3 + hashN(rn + 1660) * 5
            if rk < 0.4 {
                for q in 0..<2 {
                    let dkx = rx + Double(q) * 6 + sin(NOW * 0.5 + rn) * 6, dky = ry + Double(q) * 1.2
                    c.seg(dkx - 2, dky + 0.4, dkx - 8, dky + 0.5, 0.3, Col(0xffffff, 0.35))
                    c.ell(dkx, dky, 1.8, 0.8, (q == 0 ? Col(0x8a8478) : Col(0x7a5a3e)).shade(rs))
                    c.circ(dkx + 1.6, dky - 0.8, 0.6, (q == 0 ? Col(0x2a6a4a) : Col(0x7a5a3e)).shade(rs)); c.R(dkx + 2, dky - 0.9, 0.7, 0.25, Col(0xe8c040))
                }
            } else if rk < 0.6 {
                let hy = GY - 1.5
                c.seg(rx, hy, rx, hy - 4, 0.3, Col(0x5a5a4a)); c.seg(rx + 0.8, hy, rx + 0.8, hy - 4, 0.3, Col(0x5a5a4a))
                c.ell(rx, hy - 5, 2.4, 1.3, Col(0x7a8a9a).shade(rs))
                c.curve(rx + 1.6, hy - 5.4, rx + 3.4, hy - 7, rx + 1.8, hy - 9.4, 0.6, Col(0x9aa8b4).shade(rs))
                c.circ(rx + 1.9, hy - 9.6, 0.6, Col(0xe8e8e4).shade(rs)); c.seg(rx + 2.2, hy - 9.6, rx + 4.4, hy - 9.2, 0.35, Col(0xe8b040))
                c.ellStroke(rx + 0.4, hy, 2.4, 0.5, 0.2, Col(0xffffff, 0.3))
            } else if rk < 0.78 {
                let kx = rx + sin(NOW * 0.2 + rn) * 30
                c.ell(kx, ry + 1, 7, 0.6, Col(0x000000, 0.15))
                c.poly(Col(0xd9412e).shade(rs), [kx - 6, ry, kx - 4, ry + 0.9, kx + 4, ry + 0.9, kx + 6, ry, kx + 4, ry - 0.5, kx - 4, ry - 0.5])
                c.R(kx - 0.6, ry - 2.6, 1.2, 2.2, Col(0x3a6ea5).shade(rs)); c.circ(kx, ry - 3.2, 0.7, Col(0xe0b89a).shade(rs))
                c.seg(kx - 3.4, ry - 2.8 + sin(NOW * 2) * 1.4, kx + 3.4, ry - 1.4 - sin(NOW * 2) * 1.4, 0.3, Col(0x2a2420))
            }
            rn += 1
        }
        // cattails along the near bank, nodding
        var cn = floor(cam / 37) - 1
        while cn * 37 < cam + W + 37 {
            if hashN(cn + 1670) < 0.45 {
                let cx0 = cn * 37 + hashN(cn + 1680) * 30 - cam
                for q in 0..<4 {
                    let cq = Double(q)
                    let lean = (cq - 1.5) * 0.8 + sin(NOW * 1.3 + cn + cq) * 0.4
                    c.seg(cx0 + cq * 1.1, GY + 0.5, cx0 + cq * 1.1 + lean, GY - 6 - cq * 0.6, 0.3, Col(0x6a8a4a).shade(rs))
                    if q % 2 == 0 { c.RR(cx0 + cq * 1.1 + lean - 0.4, GY - 8 - cq * 0.6, 0.8, 2.4, 0.4, Col(0x5a3a22).shade(rs)) }
                }
            }
            cn += 1
        }
    }

    /// The middle distance: rows of RVs at the LTVA, false-front stores in town, buses by the river.
    private func background(_ ar: Area, _ haze: Col) {
        let par = 0.72
        switch ar {
        case .bouse:
            // the Bouse Hills behind town, low and brown, and the line of the old railroad grade
            let hx = W * 0.5 - cam * 0.22
            massif([hx - 460, GY + 1, hx - 360, GY - 30, hx - 260, GY - 24, hx - 180, GY - 42, hx - 80, GY - 36, hx + 20, GY - 50, hx + 120, GY - 38, hx + 240, GY - 46, hx + 340, GY - 26, hx + 460, GY + 1], Col(0x8a6e58).shade(1 - dark * 0.6))
            c.R(0, GY - 5, W, 1.6, Col(0x9a8670).shade(1 - dark * 0.5))
            // the Arizona and California line still runs through Bouse: a short freight now and then, locomotives and a string of cars
            let tc = (NOW + 12).truncatingRemainder(dividingBy: 80)
            if tc < 30 {
                let tx = -260 + tc / 30 * (W + 520)
                let sd = 1 - dark * 0.55
                for q in 0..<12 {
                    let cx = tx - Double(q) * 22
                    if cx < -30 || cx > W + 30 { continue }
                    if q < 2 { c.R(cx - 10, GY - 15, 20, 9, Col(0xd8a02a).shade(sd)); c.R(cx - 10, GY - 15, 20, 2, Col(0x2a2a2a).shade(sd)); c.R(cx + 4, GY - 18, 6, 3, Col(0xd8a02a).shade(sd)) }
                    else { c.R(cx - 10, GY - 14, 20, 8, [Col(0x8a3a2a), Col(0x5a6a7a), Col(0x9a8a6a), Col(0x3a4a5a)][q % 4].shade(sd)) }
                    for w2 in [-7.0, 7.0] { c.circ(cx + w2, GY - 5.4, 1.4, Col(0x1e1e1e)) }
                }
                if dark > 0.3 { c.glow(tx + 10, GY - 12, 26, Col(0xfff2c0, 0.4), Col(0xfff2c0, 0)) }
            }
        case .swansea:
            // the Buckskin Mountains: steep, rust-red copper country
            let hx = W * 0.5 - cam * 0.22
            massif([hx - 460, GY + 1, hx - 380, GY - 52, hx - 300, GY - 40, hx - 220, GY - 74, hx - 120, GY - 58, hx - 40, GY - 82, hx + 60, GY - 60, hx + 160, GY - 70, hx + 260, GY - 44, hx + 360, GY - 56, hx + 460, GY + 1], Col(0x8a4e3a).shade(1 - dark * 0.6))
            massif([hx - 400, GY + 1, hx - 260, GY - 24, hx - 100, GY - 30, hx + 60, GY - 20, hx + 220, GY - 28, hx + 400, GY + 1], Col(0xa8705a).shade(1 - dark * 0.6))
        case .cibola:
            // green river-bottom fields under the Trigo Mountains, a line of cottonwoods along the river
            let hx = W * 0.5 - cam * 0.2
            massif([hx - 460, GY - 10, hx - 340, GY - 40, hx - 240, GY - 32, hx - 140, GY - 52, hx - 40, GY - 44, hx + 80, GY - 58, hx + 200, GY - 38, hx + 320, GY - 46, hx + 460, GY - 10], Col(0x8a7060).shade(1 - dark * 0.6))
            c.R(0, GY - 12, W, 12, Col(0x7a8a4a).shade(1 - dark * 0.55))
            let tx = W * 0.5 - cam * 0.5
            for k in 0..<14 { let d2 = Double(k); c.ell(tx - 500 + d2 * 76 + hashN(d2 + 7700) * 30, GY - 16 - hashN(d2 + 7701) * 6, 16, 8, Col(0x5a7a42).shade(1 - dark * 0.6)) }
        case .salome:
            // McMullen Valley: wide and flat, the Harquahala range far off, and US 60 running straight through
            let hx = W * 0.5 - cam * 0.15
            massif([hx - 520, GY - 6, hx - 400, GY - 26, hx - 300, GY - 22, hx - 180, GY - 40, hx - 60, GY - 34, hx + 60, GY - 52, hx + 180, GY - 40, hx + 320, GY - 30, hx + 520, GY - 6], Col(0x9a8a9a).shade(1 - dark * 0.6))
        case .poston:
            // the Parker Valley: green irrigated fields, a line of tamarisk, and bare mountains beyond
            let hx = W * 0.5 - cam * 0.18
            massif([hx - 480, GY - 8, hx - 360, GY - 34, hx - 240, GY - 28, hx - 120, GY - 46, hx, GY - 36, hx + 140, GY - 50, hx + 280, GY - 32, hx + 480, GY - 8], Col(0x8a7a6a).shade(1 - dark * 0.6))
            c.R(0, GY - 10, W, 10, Col(0x7a9a4a).shade(1 - dark * 0.55))
        case .mulemtn:
            // the Mule Mountains: dark, broken ridges, Thumb Peak standing up to the south, smoke trees in the washes
            let hx = W * 0.5 - cam * 0.22
            massif([hx - 460, GY + 1, hx - 360, GY - 38, hx - 280, GY - 30, hx - 200, GY - 54, hx - 120, GY - 44, hx - 60, GY - 70, hx - 40, GY - 82, hx - 20, GY - 70, hx + 60, GY - 48, hx + 180, GY - 56, hx + 300, GY - 34, hx + 460, GY + 1], Col(0x6a5048).shade(1 - dark * 0.6))
            for k in 0..<7 { let d2 = Double(k) + 7900; let tx = hx - 360 + hashN(d2) * 720; for r in 0..<4 { c.ell(tx + Double(r) * 3 - 4, GY - 8 - Double(r % 2) * 4, 5, 3.2, Col(0x9aa0a8, 0.85).shade(1 - dark * 0.6)) } }
        case .havasu:
            // Lake Havasu: blue water across the whole view, the Chemehuevi Mountains on the California side
            let hx = W * 0.5 - cam * 0.15
            massif([hx - 520, GY - 14, hx - 380, GY - 40, hx - 260, GY - 32, hx - 140, GY - 56, hx - 20, GY - 44, hx + 120, GY - 60, hx + 260, GY - 40, hx + 400, GY - 48, hx + 520, GY - 14], Col(0x8a6a70).shade(1 - dark * 0.6))
            c.vfill(0, GY - 16, W, 12, [(0, Col(0x3a7aa8).shade(1 - dark * 0.6)), (1, Col(0x2a5a88).shade(1 - dark * 0.6))])
            for k in 0..<10 { let d2 = Double(k) + 8100; c.R(hx - 400 + hashN(d2) * 800 + sin(NOW * 0.6 + d2) * 4, GY - 12 + hashN(d2 + 1) * 6, 8, 0.6, Col(0xd8e8f4, 0.5)) }
        case .yuma:
            // the bluff above the Colorado at Yuma: low hills, the river crossing, palms in the valley
            let hx = W * 0.5 - cam * 0.18
            massif([hx - 500, GY - 8, hx - 360, GY - 26, hx - 220, GY - 20, hx - 80, GY - 34, hx + 60, GY - 26, hx + 220, GY - 38, hx + 380, GY - 22, hx + 500, GY - 8], Col(0x9a8068).shade(1 - dark * 0.6))
        case .parkerdam:
            // the river gorge below the dam: steep dark walls on both sides and blue water at the bottom
            let hx = W * 0.5 - cam * 0.2
            massif([hx - 480, GY - 6, hx - 380, GY - 60, hx - 300, GY - 52, hx - 220, GY - 78, hx - 120, GY - 62, hx, GY - 70, hx + 120, GY - 56, hx + 220, GY - 82, hx + 340, GY - 58, hx + 480, GY - 6], Col(0x6a4a40).shade(1 - dark * 0.6))
            c.vfill(0, GY - 8, W, 8, [(0, Col(0x2a7a98).shade(1 - dark * 0.6)), (1, Col(0x1e5a78).shade(1 - dark * 0.6))])
        case .algodones:
            // flat river country at the border: date palms, the levee, and the low line of the Cargo Muchacho range far off
            let hx = W * 0.5 - cam * 0.15
            massif([hx - 520, GY - 6, hx - 380, GY - 22, hx - 240, GY - 18, hx - 100, GY - 30, hx + 60, GY - 22, hx + 220, GY - 34, hx + 380, GY - 20, hx + 520, GY - 6], Col(0x9a8a8a).shade(1 - dark * 0.6))
            let px = W * 0.5 - cam * 0.45
            for k in 0..<12 { let d2 = Double(k) + 8300; let tx = px - 500 + d2.truncatingRemainder(dividingBy: 12) * 90 + hashN(d2) * 30; c.R(tx - 1.4, GY - 30, 2.8, 30, Col(0x7a5a3a).shade(1 - dark * 0.6)); for r in 0..<7 { let a = Double(r) / 7 * PI * 2; c.seg(tx, GY - 30, tx + cos(a) * 10, GY - 30 + sin(a) * 4 + 3, 1.6, Col(0x5a7a3a).shade(1 - dark * 0.6)) } }
        case .blythe:
            // the Palo Verde Valley: green alfalfa to the edge of the view, palms along the farm roads, the Big Maria range beyond
            let hx = W * 0.5 - cam * 0.15
            massif([hx - 520, GY - 10, hx - 400, GY - 36, hx - 280, GY - 30, hx - 160, GY - 48, hx - 40, GY - 40, hx + 100, GY - 54, hx + 240, GY - 36, hx + 380, GY - 42, hx + 520, GY - 10], Col(0x9a7a6a).shade(1 - dark * 0.6))
            c.R(0, GY - 12, W, 12, Col(0x6a9a42).shade(1 - dark * 0.55))
            for k in 0..<10 { let d2 = Double(k) + 8500; let tx = W * 0.5 - cam * 0.45 - 400 + Double(k) * 90; c.R(tx - 1.2, GY - 34, 2.4, 34, Col(0x7a5a3a).shade(1 - dark * 0.6)); for r in 0..<7 { let a = Double(r) / 7 * PI * 2 + d2; c.seg(tx, GY - 34, tx + cos(a) * 9, GY - 34 + sin(a) * 4 + 3, 1.4, Col(0x4a7a3a).shade(1 - dark * 0.6)) } }
        case .imperial:
            // rocky desert hills above the reservoir, and a slice of blue water
            let hx = W * 0.5 - cam * 0.2
            massif([hx - 480, GY + 1, hx - 380, GY - 34, hx - 280, GY - 28, hx - 180, GY - 48, hx - 80, GY - 38, hx + 40, GY - 52, hx + 160, GY - 36, hx + 300, GY - 44, hx + 480, GY + 1], Col(0x7a6052).shade(1 - dark * 0.6))
            c.vfill(hx + 120, GY - 6, 360, 6, [(0, Col(0x3a7aa8).shade(1 - dark * 0.6)), (1, Col(0x2a5a88).shade(1 - dark * 0.6))])
        case .glamis:
            // the Imperial Sand Dunes: tall pale ridges of sand rolling off in both directions
            let hx = W * 0.5 - cam * 0.25
            let sand = Col(0xe8cc9a).shade(1 - dark * 0.6)
            for k in 0..<6 {
                let dx = hx - 520 + Double(k) * 190
                c.poly(sand.shade(0.92 + 0.04 * Double(k % 2)), [dx - 120, GY + 1, dx - 20, GY - 40 - Double(k % 3) * 14, dx + 10, GY - 44 - Double(k % 3) * 14, dx + 130, GY + 1])
                c.poly(sand.shade(0.8), [dx + 10, GY - 44 - Double(k % 3) * 14, dx + 130, GY + 1, dx + 60, GY + 1])
            }
        case .ironwood:
            // in town: rooftops and palms behind the street, and the low ridges past them
            let hx = W * 0.5 - cam * 0.4
            // the street behind: stucco houses and manufactured homes, palms over the roofs, a line of power poles
            let sd2 = 1 - dark * 0.6
            for k in 0..<12 {
                let d2 = Double(k) + 9800
                let bx = hx - 520 + Double(k) * 95, bw2 = 50 + hashN(d2 + 1) * 26, bh = 12 + hashN(d2) * 6
                let wall = [Col(0xe0ccaa), Col(0xd8c0a0), Col(0xe8dcc8), Col(0xc8b898)][k % 4].shade(sd2)
                c.R(bx, GY - 6 - bh, bw2, bh, wall)
                if k % 3 == 0 { c.poly(Col(0x9a5a3a).shade(sd2), [bx - 3, GY - 6 - bh, bx + bw2 / 2, GY - 14 - bh, bx + bw2 + 3, GY - 6 - bh]) }
                else { c.R(bx - 2, GY - 8 - bh, bw2 + 4, 2.4, Col(0xb8bcc0).shade(sd2)) }
                for w in 0..<Int(bw2 / 16) { c.R(bx + 6 + Double(w) * 16, GY - 2 - bh, 6, 5, dark > 0.5 ? Col(0xffd890, 0.8) : Col(0x6a7a88).shade(sd2)) }
                if hashN(d2 + 2) < 0.5 {
                    let px = bx + bw2 + 6
                    c.R(px - 1.2, GY - 44, 2.4, 38, Col(0x8a6a4a).shade(sd2))
                    for r in 0..<7 { let a = Double(r) / 7 * PI * 2; c.seg(px, GY - 44, px + cos(a) * 11, GY - 44 + sin(a) * 4 + 3, 1.6, Col(0x4a7a3a).shade(sd2)) }
                }
            }
            for k in 0..<9 { let px = hx - 480 + Double(k) * 120; c.R(px, GY - 40, 1.6, 34, Col(0x6a5a48).shade(sd2)); c.R(px - 5, GY - 38, 11.6, 1.2, Col(0x6a5a48).shade(sd2)); if k < 8 { c.curve(px - 4, GY - 37, px + 56, GY - 30, px + 116, GY - 37, 0.4, Col(0x2a2a28, 0.6)); c.curve(px + 6, GY - 37, px + 66, GY - 31, px + 126, GY - 37, 0.4, Col(0x2a2a28, 0.6)) } }
        case .dripping:
            // rough, dark volcanic hills close in on both sides of the wash
            let hx = W * 0.5 - cam * 0.25
            massif([hx - 420, GY + 1, hx - 360, GY - 44, hx - 300, GY - 30, hx - 230, GY - 70, hx - 160, GY - 52, hx - 80, GY - 78, hx, GY - 48, hx + 90, GY - 66, hx + 170, GY - 40, hx + 260, GY - 58, hx + 360, GY - 28, hx + 440, GY + 1], Col(0x5a4238).shade(1 - dark * 0.6))
            massif([hx - 300, GY + 1, hx - 200, GY - 22, hx - 60, GY - 30, hx + 80, GY - 18, hx + 260, GY - 26, hx + 380, GY + 1], Col(0x7a5a46).shade(1 - dark * 0.6))
        case .castledome:
            // the Castle Dome Mountains, and the dome itself standing up above the range
            let hx = W * 0.5 - cam * 0.2
            massif([hx - 460, GY + 1, hx - 380, GY - 40, hx - 300, GY - 34, hx - 220, GY - 58, hx - 140, GY - 50, hx - 90, GY - 64, hx - 60, GY - 98, hx - 30, GY - 102, hx, GY - 96, hx + 20, GY - 64, hx + 120, GY - 54, hx + 220, GY - 70, hx + 320, GY - 40, hx + 460, GY + 1], Col(0x8a6a58).shade(1 - dark * 0.6))
        case .hauser:
            // the Black Hills: dark volcanic tops over pale slopes of old ash, pocked with diggings
            let hx = W * 0.5 - cam * 0.22
            massif([hx - 420, GY + 1, hx - 330, GY - 30, hx - 250, GY - 46, hx - 150, GY - 40, hx - 60, GY - 56, hx + 40, GY - 44, hx + 140, GY - 52, hx + 260, GY - 34, hx + 420, GY + 1], Col(0x3e3634).shade(1 - dark * 0.6))
            massif([hx - 380, GY + 1, hx - 260, GY - 22, hx - 120, GY - 26, hx + 20, GY - 20, hx + 180, GY - 24, hx + 380, GY + 1], Col(0xcab89a).shade(1 - dark * 0.6))
            for k in 0..<16 { let d2 = Double(k) + 7300; c.ell(hx - 300 + hashN(d2) * 600, GY - 4 - hashN(d2 + 1) * 16, 2.4, 0.9, Col(0x8a7a62, 0.8)) }
        case .ltva, .tysonwash, .midland:
            let gap = 40.0
            var n = floor((cam * par - 70) / gap)
            while n * gap < cam * par + W + 70 {
                let h = hashN(n + 1200)
                let sx = n * gap + hashN(n + 1210) * 18 - cam * par
                if h < 0.8 {
                    let kinds: [RigKind] = [.classA, .classC, .classA, .classB, .classC, .van, .classA, .skoolie]
                    let k = kinds[Int(hashN(n + 1220) * 8) % 8]
                    let face = hashN(n + 1240) < 0.5 ? 1.0 : -1.0
                    let st = hashN(n + 1250)
                    if st < 0.36 { camper(0, sx, GY + 0.5, face, n, 0.56) }
                    else if st < 0.5 { camper(Int(hashN(n + 1260) * 21) % 21, sx, GY + 0.5, face, n, 0.5) }
                    else { rigPaintSeed = n; rig(k, sx, GY + 0.5, hashN(n + 1230) < 0.5 ? 2 : 0, face, 0.5); rigPaintSeed = -1 }
                    campDress(sx, n)
                } else if h < 0.8 {
                    rig(.tent, sx, GY + 0.5, 0, 1, 0.55)
                } else if h < 0.88 {
                    outhouse(sx, GY + 0.5, 0.5)
                }
                n += 1
            }
        case .tyson:
            // Tyson Wells as it looks: white metal buildings, big peaked white show tents, flags on tall poles
            let showOn = g.phase == .play && (g.tysonShow() != nil || g.on(EV_RV))
            let gap = 150.0
            var n = floor((cam * par - 160) / gap)
            while n * gap < cam * par + W + 160 {
                let sx = n * gap - cam * par
                if hashN(n + 1800) < 0.42 {
                    let w = 96 + hashN(n + 1810) * 30, h = 22 + hashN(n + 1811) * 6
                    let col = Col(0xeceae4).shade(1 - dark * 0.5)
                    c.R(sx, GY - h, w, h + 1, col)
                    var rx = sx
                    while rx < sx + w { c.R(rx, GY - h, 0.5, h, col.shade(0.93)); rx += 3.4 }
                    c.poly(col.shade(0.88), [sx - 2, GY - h, sx + w / 2, GY - h - 7, sx + w + 2, GY - h])
                    var d = 0.0
                    while d + 20 < w {
                        c.R(sx + 8 + d, GY - 15, 16, 15, col.shade(0.84))
                        for l in 0..<5 { c.R(sx + 8 + d, GY - 14 + Double(l) * 3, 16, 0.5, col.shade(0.74)) }
                        d += 30
                    }
                } else {
                    let w = 120 + hashN(n + 1820) * 40
                    let tent = Col(0xf6f4f0).shade(1 - dark * 0.5)
                    let peaks = max(2, Int(w / 38))
                    let pw = w / Double(peaks)
                    for p in 0..<peaks {
                        let px0 = sx + Double(p) * pw
                        c.poly(tent.shade(0.95), [px0, GY - 17, px0 + pw / 2, GY - 29, px0 + pw, GY - 17])
                        c.seg(px0 + pw / 2, GY - 29, px0 + pw / 2, GY - 32, 0.5, Col(0x9a9a9a))
                    }
                    c.R(sx, GY - 17, w, 18, tent)
                    if showOn {
                        let wares: [Col] = [Col(0x9a5ad0), Col(0x2fa7a0), Col(0xe2742e), Col(0xd04a8a), Col(0x3a6ea5), Col(0xf2c14e)]
                        var j = sx + 4
                        while j < sx + w - 6 { c.R(j, GY - 13 + hashN(j * 0.1) * 3, 4, 6 + hashN(j * 0.2) * 5, wares[Int(hashN(j * 0.3) * 6) % 6].shade(1 - dark * 0.5)); j += 6 }
                    } else {
                        var j = sx + 12
                        while j < sx + w { c.R(j, GY - 17, 0.5, 18, tent.shade(0.88)); j += 12 }
                    }
                }
                // flags on tall poles, and feather flags along the aisles during a show
                if hashN(n + 1830) < 0.75 {
                    let fx = sx + gap * 0.82
                    c.R(fx - 0.5, GY - 50, 1, 50, Col(0xb8b8b4).shade(1 - dark * 0.5))
                    let wv = sin(NOW * 3 + n) * 1.2
                    let kind = Int(hashN(n + 1840) * 3)
                    if kind == 0 {
                        for st in 0..<5 { c.poly((st % 2 == 0 ? Col(0xc8281e) : Col(0xf4f4f0)).shade(1 - dark * 0.4), [fx + 0.5, GY - 50 + Double(st) * 1.5, fx + 13, GY - 50 + Double(st) * 1.5 + wv, fx + 13, GY - 48.5 + Double(st) * 1.5 + wv, fx + 0.5, GY - 48.5 + Double(st) * 1.5]) }
                        c.R(fx + 0.5, GY - 50, 5.4, 4.4, Col(0x24324a).shade(1 - dark * 0.4))
                    } else {
                        let fc = (kind == 1 ? Col(0xf2c14e) : Col(0x2f5a9a)).shade(1 - dark * 0.4)
                        c.poly(fc, [fx + 0.5, GY - 50, fx + 13, GY - 50 + wv, fx + 13, GY - 42.5 + wv, fx + 0.5, GY - 42.5])
                        if kind == 1 { c.circ(fx + 7, GY - 46.4 + wv * 0.5, 1.6, Col(0xc8281e).shade(1 - dark * 0.4)) }
                    }
                }
                if showOn {
                    for j in 0..<3 { featherFlag(sx + 18 + Double(j) * 46, GY + 1, Int(hashN(n * 3 + Double(j) + 1850) * 5), n + Double(j)) }
                }
                n += 1
            }
            // chain-link along the lot
            c.R(0, GY - 9, W, 0.5, Col(0x9a9a98, 0.6))
            var fp = -((cam * par).truncatingRemainder(dividingBy: 24))
            while fp < W { c.R(fp, GY - 9, 0.6, 9, Col(0x8a8a88, 0.6)); fp += 24 }
            if g.phase == .play && g.tysonShow() != nil {
                let tops: [Col] = [Col(0xf6f4f0), Col(0xf6f4f0), Col(0x3a6ea5), Col(0xf6f4f0), Col(0xd9412e)]
                var k = floor((cam * 0.85 - 40) / 34)
                while k * 34 < cam * 0.85 + W + 40 {
                    let sx = k * 34 - cam * 0.85
                    let tc = tops[Int(hashN(k + 1700) * 5) % 5].shade(1 - dark * 0.5)
                    c.R(sx - 12, GY - 14, 0.6, 14, Col(0xcccccc)); c.R(sx + 11.4, GY - 14, 0.6, 14, Col(0xcccccc))
                    c.poly(tc, [sx - 14, GY - 14, sx - 9, GY - 19, sx + 9, GY - 19, sx + 14, GY - 14])
                    if hashN(k + 1710) < 0.6 { person(sx + (hashN(k + 1720) - 0.5) * 16, GY + 1, Int(hashN(k + 1730) * 4), hashN(k + 1740) < 0.5 ? 1 : -1, 0, false) }
                    k += 1
                }
            }
        case .main:
            let gap = 74.0
            var n = floor((cam * par - 80) / gap)
            let walls: [Col] = [Col(0xd9b48a), Col(0xe8dcc4), Col(0xb98a6a), Col(0x9fb7b0), Col(0xe0c890)]
            while n * gap < cam * par + W + 80 {
                let sx = n * gap - cam * par
                let w = 46 + hashN(n + 1300) * 20
                let h = 18 + hashN(n + 1310) * 12
                let col = walls[Int(hashN(n + 1320) * 5) % 5].shade(1 - dark * 0.5)
                c.R(sx, GY - h, w, h + 1, col)
                for i in 0..<18 { let d = n * 7.1 + Double(i); c.R(sx + hashN(d) * w, GY - h + hashN(d + 3) * h, 0.7, 0.7, hashN(d + 5) < 0.5 ? col.shade(0.9) : col.shade(1.07)) }
                let vr = Int(hashN(n + 1360) * 6) % 6
                if vr == 0 {
                    // brick: courses and a soldier row
                    var by = GY - h + 3
                    while by < GY - 1 { c.R(sx, by, w, 0.25, col.shade(0.84)); by += 2.2 }
                    c.R(sx, GY - h + 1.6, w, 1.2, col.shade(0.9))
                } else if vr == 1 {
                    // board and batten
                    var bx = sx + 2
                    while bx < sx + w { c.R(bx, GY - h, 0.35, h, col.shade(0.84)); bx += 3 }
                } else if vr == 2 {
                    // a row of small upper windows and a painted band
                    for i in 0..<4 { c.RR(sx + w * 0.62 + Double(i % 2) * 6, GY - h + 3.4 + Double(i / 2) * 5, 4, 3, 0.3, GLASS.shade(1 - dark * 0.3)) }
                    c.R(sx, GY - h * 0.56, w, 1.6, signs_band(n).shade(1 - dark * 0.4))
                } else if vr == 3 {
                    // a mural: desert sunset on the side wall
                    c.R(sx + w * 0.6, GY - h + 3, w * 0.34, h * 0.42, Col(0xf2a44e).shade(1 - dark * 0.4))
                    c.dome(sx + w * 0.77, GY - h + 3 + h * 0.42, w * 0.09, Col(0xf8e08a).shade(1 - dark * 0.4))
                    c.poly(Col(0x7a4a6a).shade(1 - dark * 0.4), [sx + w * 0.6, GY - h + 3 + h * 0.42, sx + w * 0.68, GY - h + 3 + h * 0.2, sx + w * 0.76, GY - h + 3 + h * 0.34, sx + w * 0.86, GY - h + 3 + h * 0.16, sx + w * 0.94, GY - h + 3 + h * 0.42])
                } else if vr == 4 {
                    // corrugated metal siding with rust streaks
                    var bx = sx + 1
                    while bx < sx + w { c.R(bx, GY - h, 0.5, h, col.shade(1.1)); bx += 2 }
                    for i in 0..<4 { c.R(sx + hashN(n + Double(i) + 1370) * w, GY - h, 0.8, 4 + hashN(n + Double(i) + 1380) * 9, Col(0x8a4a2a, 0.45)) }
                }
                // rooftop: a swamp cooler, a water tank, a dish or a flag, by turns
                let rf = Int(hashN(n + 1390) * 5) % 5
                if rf == 0 {
                    c.R(sx + 3, GY - h - 7, 0.8, 7, Col(0x6a6a6a)); c.R(sx + 6.2, GY - h - 7, 0.8, 7, Col(0x6a6a6a)); c.RR(sx + 1.6, GY - h - 12, 7, 5.4, 1.4, Col(0x9aa0a4).shade(1 - dark * 0.5))
                } else if rf == 1 {
                    c.R(sx + 4, GY - h - 13, 0.4, 13, Col(0xc8c8c4))
                    c.poly(Col(0xc8281e).shade(1 - dark * 0.4), [sx + 4.4, GY - h - 13, sx + 10, GY - h - 12.4 + sin(NOW * 4 + n) * 0.5, sx + 4.4, GY - h - 10])
                } else if rf == 2 {
                    c.R(sx + 5, GY - h - 4, 0.5, 4, Col(0x6a6a6a)); c.arcFill(sx + 5.2, GY - h - 4.6, 2.4, PI * 0.2, PI * 1.2, Col(0xd8d8d4).shade(1 - dark * 0.5))
                } else if rf == 3 {
                    c.R(sx + 4, GY - h - 9, 0.4, 9, Col(0x5a5a5a)); for i in 0..<3 { c.R(sx + 2.4, GY - h - 8.6 + Double(i) * 1.8, 3.6, 0.3, Col(0x5a5a5a)) }
                }
                c.R(sx + w * 0.2, GY - h - 5, w * 0.6, 5, col)
                c.R(sx + w * 0.2 - 0.6, GY - h - 5.6, w * 0.6 + 1.2, 1, col.shade(1.12))
                c.R(sx - 0.6, GY - h - 0.6, w + 1.2, 1, col.shade(1.12))
                c.R(sx, GY - h + 0.4, w, 1.2, Col(0x000000, 0.14))
                let signs: [Col] = [Col(0xb5452f), Col(0x2f5a7a), Col(0x3f8f6a), Col(0x7a4a8a), Col(0x2a2a2e)]
                c.RR(sx + w * 0.26, GY - h - 4.2, w * 0.48, 3.4, 0.6, signs[Int(hashN(n + 1340) * 5) % 5].shade(1 - dark * 0.4))
                for i in 0..<5 { c.R(sx + w * 0.3 + Double(i) * w * 0.08, GY - h - 3.1, w * 0.05, 1.2, Col(0xf4f1ea, 0.7)) }
                let awn = [Col(0xd9412e), Col(0x3a6ea5), Col(0x4f9a5a), Col(0xf2c14e)][Int(hashN(n + 1350) * 4) % 4].shade(1 - dark * 0.4)
                pane(sx + 5, GY - h * 0.45, w * 0.3, h * 0.33)
                c.poly(awn, [sx + 3, GY - h * 0.5, sx + 7 + w * 0.3, GY - h * 0.5, sx + 9 + w * 0.3, GY - h * 0.5 + 3.4, sx + 1, GY - h * 0.5 + 3.4])
                for i in 0..<4 { c.R(sx + 3 + Double(i) * (w * 0.3 + 4) / 4, GY - h * 0.5, (w * 0.3 + 4) / 8, 3.4, Col(0xf4f1ea, 0.5)) }
                doorway(sx + w * 0.55, GY - h * 0.45, 7, h * 0.45, col.shade(0.55))
                c.R(sx + w * 0.72, GY - h - 3, 6, 3, Col(0xc0c0bc).shade(1 - dark * 0.5))
                c.R(sx + w * 0.72 + 1, GY - h - 2.2, 4, 0.5, Col(0x8a8a88))
                if hashN(n + 1330) < 0.5 {
                    c.R(sx + w + 8, GY - 30, 0.8, 31, Col(0x5a4a3a).shade(1 - dark * 0.5))
                    c.R(sx + w + 5, GY - 29, 7, 0.8, Col(0x5a4a3a).shade(1 - dark * 0.5))
                }
                n += 1
            }
            if ar == .tyson && g.phase == .play && g.tysonShow() != nil {
                let tops: [Col] = [Col(0xf4f1ea), Col(0x3a6ea5), Col(0xd9412e), Col(0xf2c14e), Col(0x4f9a5a)]
                var k = floor((cam * 0.85 - 40) / 34)
                while k * 34 < cam * 0.85 + W + 40 {
                    let sx = k * 34 - cam * 0.85
                    let tc = tops[Int(hashN(k + 1700) * 5) % 5].shade(1 - dark * 0.5)
                    c.R(sx - 12, GY - 14, 0.6, 14, Col(0xcccccc)); c.R(sx + 11.4, GY - 14, 0.6, 14, Col(0xcccccc))
                    c.poly(tc, [sx - 14, GY - 14, sx - 9, GY - 19, sx + 9, GY - 19, sx + 14, GY - 14])
                    if hashN(k + 1710) < 0.6 { person(sx + (hashN(k + 1720) - 0.5) * 16, GY + 1, Int(hashN(k + 1730) * 4), hashN(k + 1740) < 0.5 ? 1 : -1, 0, false) }
                    k += 1
                }
            }
        case .dome:
            // a few other boondockers spread far apart
            let gap = 130.0
            var n = floor((cam * par - 70) / gap)
            while n * gap < cam * par + W + 70 {
                if hashN(n + 1400) < 0.78 {
                    let sx = n * gap + hashN(n + 1410) * 60 - cam * par
                    let kinds: [RigKind] = [.van, .classB, .skoolie, .classC, .tent]
                    campRig(n, kinds[Int(hashN(n + 1420) * 5) % 5], sx, 1, hashN(n + 1430) < 0.5 ? 1 : -1); campDress(sx, n)
                }
                n += 1
            }
        case .skoolie:
            // the Colorado River at the west end, and the I-10 bridge over to Blythe, California
            let bx0 = 40 - cam * 0.55
            if bx0 < W + 40 && bx0 + 420 > -40 {
                let deck = Col(0xc8c0b0).shade(1 - dark * 0.5)
                for k in 0..<6 { c.R(bx0 + 20 + Double(k) * 72, GY - 30, 7, 30, deck.shade(0.85)) }
                c.R(bx0, GY - 36, 420, 6, deck)
                c.R(bx0, GY - 37.4, 420, 1.4, deck.shade(1.1))
                for k in 0..<42 { c.R(bx0 + Double(k) * 10, GY - 40, 0.7, 3, deck.shade(0.8)) }
                c.R(bx0, GY - 40, 420, 0.7, deck.shade(0.8))
                let tc = (NOW * 30).truncatingRemainder(dividingBy: 520) - 50
                rig(.classC, bx0 + tc, GY - 36, 0, 1, 0.32)
                let tc2 = 470 - (NOW * 38 + 200).truncatingRemainder(dividingBy: 520)
                c.save(); c.translate(bx0 + tc2, GY - 36); c.scale(0.32, 0.32)
                toy(4, 0, 0, -1, -1, 0)
                c.restore()
                c.R(bx0 + 30, GY - 50, 1, 10, Col(0x6a6a6a)); c.RR(bx0 + 14, GY - 58, 34, 8, 1, Col(0x1f4a8a))
                g.text("CALIFORNIA", bx0 + 31, GY - 54, 2.8, CREAM, bold: true)
            }
            let rx1 = 560 - cam
            if rx1 > -20 {
                c.vfill(-cam - 40, GY - 9, rx1 + cam + 40, 9, [(0, Col(0x4a7a8a).shade(1 - dark * 0.55)), (1, Col(0x2f5a6a).shade(1 - dark * 0.55))])
                for k in 0..<14 {
                    let d = Double(k)
                    let wx = (hashN(d + 70) * 540 + NOW * 6).truncatingRemainder(dividingBy: 540) - cam
                    c.R(wx, GY - 7.4 + hashN(d + 71) * 5, 6 + hashN(d + 72) * 8, 0.6, Col(0xffffff, 0.3 * (1 - dark * 0.6)))
                }
                for k in 0..<5 { palm(rx1 - 10 - Double(k) * 110 + hashN(Double(k) + 80) * 30, GY - 6, 34 + hashN(Double(k) + 81) * 16, Double(k) + 82) }
            }
            let gather = g.phase == .play && g.on(EV_SKOOL)
            let gap = gather ? 62.0 : 300.0
            var n = floor((cam * par - 70) / gap)
            while n * gap < cam * par + W + 70 {
                let sx = n * gap + hashN(n + 1450) * 20 - cam * par
                let h = hashN(n + 1460)
                if gather {
                    if h < 0.6 { rig(.skoolie, sx, GY + 0.5, 2, hashN(n + 1470) < 0.5 ? 1 : -1, 0.5); campDress(sx, n) }
                    else if h < 0.85 { rig(.van, sx, GY + 0.5, 1, 1, 0.5); campDress(sx, n) }
                    else { rig(.tent, sx, GY + 0.5, 0, 1, 0.55) }
                } else if h < 0.5 {
                    rig(.van, sx, GY + 0.5, 1, 1, 0.5); campDress(sx, n)
                }
                n += 1
            }
        case .trail:
            let gap = 420.0
            var n = floor((cam * par - 70) / gap)
            while n * gap < cam * par + W + 70 {
                if hashN(n + 1480) < 0.45 {
                    let sx = n * gap + hashN(n + 1490) * 160 - cam * par
                    toy(5, sx, GY + 0.5, hashN(n + 1495) < 0.5 ? 1 : -1, 1, 0)
                }
                n += 1
            }
        case .desertbar:
            // the Buckskin Mountains, rough and red, and a dirt lot full of trucks and side-by-sides
            let bx = W * 0.5 + 200 - cam * 0.2
            let rock = Col(0x9a5a3e).shade(1 - dark * 0.6)
            massif([bx - 360, GY + 1, bx - 300, GY - 46, bx - 240, GY - 30, bx - 180, GY - 66, bx - 100, GY - 40, bx - 40, GY - 58, bx + 40, GY - 34, bx + 120, GY - 50, bx + 220, GY + 1], rock)
            var n = floor((cam * par - 70) / 90)
            while n * 90 < cam * par + W + 70 {
                if hashN(n + 2100) < 0.6 {
                    let sx = n * 90 + hashN(n + 2110) * 30 - cam * par
                    let pk = hashN(n + 2120)
                    if pk < 0.45 { sxs(sx, GY + 0.5, hashN(n + 2125) < 0.5 ? 1 : -1, Int(hashN(n + 2130) * 7), hashN(n + 2140) < 0.45, false) }
                    else if pk < 0.7 { toy(5, sx, GY + 0.5, 1, -1, 0, carTint(n)) }
                    else if pk < 0.85 { toy(2, sx, GY + 0.5, -1, -1, 0) }
                    else { toy(4, sx, GY + 0.5, -1, -1, 0, carTint(n + 5)) }
                }
                n += 1
            }
        case .intaglios:
            // flat desert pavement running to the Big Maria Mountains
            let mx = W * 0.5 - cam * 0.15
            massif([mx - 400, GY + 1, mx - 300, GY - 36, mx - 200, GY - 28, mx - 100, GY - 50, mx, GY - 40, mx + 120, GY - 56, mx + 260, GY - 30, mx + 400, GY + 1], Col(0x7a5a52).shade(1 - dark * 0.6))
        case .hijolly, .plomosa:
            // boondockers spread out across the open desert
            let gap = ar == .hijolly ? 120.0 : 150.0
            var n = floor((cam * par - 70) / gap)
            while n * gap < cam * par + W + 70 {
                if hashN(n + 1900 + Double(ar.rawValue)) < 0.75 {
                    let sx = n * gap + hashN(n + 1910) * 50 - cam * par
                    let kinds: [RigKind] = [.classA, .classC, .van, .skoolie, .classB, .minivan]
                    campRig(n, kinds[Int(hashN(n + 1920 + Double(ar.rawValue)) * 6) % 6], sx, 2, hashN(n + 1930) < 0.5 ? 1 : -1); campDress(sx, n)
                }
                n += 1
            }
        case .crystal:
            // the Kofa's jagged volcanic ridges, a few campers, quartz glinting on the slope
            let kx = W * 0.5 - cam * 0.18
            let kofa = Col(0x7a5a4a).shade(1 - dark * 0.6)
            massif([kx - 260, GY + 1, kx - 200, GY - 40, kx - 170, GY - 28, kx - 130, GY - 62, kx - 90, GY - 44, kx - 40, GY - 70, kx + 10, GY - 38, kx + 60, GY - 52, kx + 120, GY - 30, kx + 200, GY + 1], kofa)
            var n = floor((cam * par - 70) / 400)
            while n * 400 < cam * par + W + 70 {
                if hashN(n + 1950) < 0.5 { rig([.van, .classB, .classC][Int(hashN(n + 1960) * 3) % 3], n * 400 + hashN(n + 1970) * 120 - cam * par, GY + 0.5, 1, 1, 0.5); campDress(n * 400 - cam * par, n) }
                n += 1
            }
            for k in 0..<30 {
                let d = Double(k) + 1980
                let gx = (hashN(d) * 2000 - cam * 0.9)
                if gx > -10 && gx < W + 10 && sin(NOW * 2 + d) > 0.7 { c.circ(gx, GY - 2 - hashN(d + 1) * 10, 0.8, Col(0xffffff, 0.9)) }
            }
        case .palms:
            canyonWall(W * 0.5 + 300 - cam * 0.3)
        case .roadrunner:
            let fest = g.phase == .play && g.on(EV_QFEST)
            let gap = fest ? 80.0 : 150.0
            var n = floor((cam * par - 70) / gap)
            while n * gap < cam * par + W + 70 {
                if hashN(n + 1560) < (fest ? 0.85 : 0.7) {
                    let sx = n * gap + hashN(n + 1570) * 30 - cam * par
                    let kinds: [RigKind] = [.classA, .classC, .van, .classB]
                    campRig(n, kinds[Int(hashN(n + 1580) * 4) % 4], sx, 1, hashN(n + 1590) < 0.5 ? 1 : -1); campDress(sx, n)
                    if fest {
                        // a tall mast with a wire antenna strung off it
                        let h = 34 + hashN(n + 1600) * 20
                        c.R(sx + 8, GY - h, 0.6, h, Col(0x6a6a6a))
                        c.seg(sx + 8.3, GY - h, sx + 30, GY - 4, 0.3, Col(0x5a5a5a, 0.7))
                        c.R(sx + 4, GY - h, 9, 0.5, Col(0x6a6a6a))
                    }
                }
                n += 1
            }
        case .scaddan:
            // the wash itself: a line of palo verde and ironwood, and far rigs back in the bajada
            var fw = floor((cam * 0.5 - 40) / 46)
            while fw * 46 < cam * 0.5 + W + 40 {
                if hashN(fw + 1700) < 0.6 {
                    let fx = fw * 46 + hashN(fw + 1710) * 20 - cam * 0.5
                    rig([.classC, .classA, .van, .skoolie][Int(hashN(fw + 1720) * 4) % 4], fx, GY - 9, 0, hashN(fw + 1730) < 0.5 ? 1 : -1, 0.3)
                    if dark > 0.4 && hashN(fw + 1740) < 0.5 { c.circ(fx + 10, GY - 10, 0.9, Col(0xffb050)); lights.append((fx + 10, GY - 10, 8)) }
                }
                fw += 1
            }
            var tw = floor((cam * 0.85 - 60) / 70)
            while tw * 70 < cam * 0.85 + W + 60 {
                if hashN(tw + 1750) < 0.75 {
                    let tx = tw * 70 + hashN(tw + 1760) * 40 - cam * 0.85
                    let pick = hashN(tw + 1770)
                    if pick < 0.4 { paloverde(tx, GY - 2, tw, 0.6) }
                    else if pick < 0.7 { mesquite(tx, GY - 2, tw, 0.6) }
                    else { ironwood(tx, GY - 2, tw, 0.6) }
                }
                tw += 1
            }
            let gap = 130.0
            var n = floor((cam * par - 70) / gap)
            while n * gap < cam * par + W + 70 {
                if hashN(n + 1520) < 0.75 {
                    let sx = n * gap + hashN(n + 1530) * 50 - cam * par
                    let kinds: [RigKind] = [.classC, .skoolie, .van, .classA, .minivan]
                    campRig(n, kinds[Int(hashN(n + 1540) * 5) % 5], sx, 2, hashN(n + 1550) < 0.5 ? 1 : -1); campDress(sx, n)
                }
                n += 1
            }
        }
        // haze over the middle distance so it sits back
        c.vfill(0, GY - 34, W, 35, [(0, haze.alpha(0)), (1, haze.alpha(0.3 * (1 - dark)))])
    }

    private func ridgeY(_ wx: Double, _ seed: Double, _ base: Double, _ amp: Double) -> Double {
        let a = sin(wx * 0.011 + seed) * 0.5
        let b = sin(wx * 0.027 + seed * 2.3) * 0.3
        let d = sin(wx * 0.063 + seed * 5.1) * 0.2
        return base - amp * (0.5 + 0.5 * (a + b + d))
    }
    private func ridge(_ par: Double, _ seed: Double, _ base: Double, _ amp: Double, _ col: Col) {
        var p: [Double] = [0, GY + 1]
        var x = 0.0
        while x <= W + 5 {
            p.append(x)
            p.append(ridgeY(x + cam * par, seed, base, amp))
            x += 5
        }
        p.append(W + 5)
        p.append(GY + 1)
        c.poly(col, p)
        // the skyline catches the light: a thin bright edge along the crest, fading out as night comes on
        if dark < 0.7 {
            var i = 2
            while i + 3 < p.count - 2 {
                c.seg(p[i], p[i + 1] + 0.3, p[i + 2], p[i + 3] + 0.3, 0.6, col.shade(1.3).alpha(0.5 * (1 - dark)))
                i += 2
            }
        }
    }

    // MARK: the drive

    private func driveScene() {
        dark = darkness(g.dayT)
        let sk = skyAt(g.dayT)
        cam = g.driveScroll
        let hz = GY - 38
        c.vfill(0, 0, W, hz + 1, [(0, sk.0), (1, sk.1)])
        if dark > 0.3 {
            for i in 0..<60 {
                let n = Double(i)
                let tw = 0.6 + 0.4 * sin(NOW * (1 + hashN(n + 7) * 2) + n)
                let big = hashN(n + 400) > 0.9
                c.R(hashN(n) * W, hashN(n + 200) * hz * 0.85, big ? 1.2 : 0.8, big ? 1.2 : 0.8, Col(0xffffff, (dark - 0.3) * tw * (0.4 + 0.6 * hashN(n + 400))))
            }
            c.glow(W * 0.78, hz * 0.3, 24, Col(0xdfe6ff, 0.3), Col(0xdfe6ff, 0))
            let mph = abs(sin(Double(g.day) * 0.105))
            moonDisc(W * 0.78, hz * 0.3, 5, mph > 0.92 ? 1 : mph)
        } else {
            c.glow(W * 0.8, hz * 0.32, 42, Col(0xfff0c0, 0.55), Col(0xfff0c0, 0))
            for q in 0..<12 {
                let ra = Double(q) / 12 * PI * 2 + NOW * 0.05
                let r1 = 15 + 5 * sin(NOW * 0.7 + Double(q) * 1.9)
                c.seg(W * 0.8 + cos(ra) * 9, hz * 0.32 + sin(ra) * 9, W * 0.8 + cos(ra) * r1, hz * 0.32 + sin(ra) * r1, 0.6, Col(0xfff6dc, 0.22))
            }
            c.circ(W * 0.8, hz * 0.32, 6.5, Col(0xfff6dc)); c.circ(W * 0.8, hz * 0.32, 4.6, Col(0xffffff, 0.6))
            // heat shimmer low over the flats
            if dark < 0.15 { for q in 0..<4 { c.R(0, hz + 1.2 + Double(q) * 1.5 + sin(NOW * 2 + Double(q)) * 0.3, W, 0.4, Col(0xffffff, 0.07)) } }
        }
        clouds(g.weather, sk.1)
        ridge(0.03, 1.3, hz - 4, 46, Col.mix(Col(0x6a5a80), sk.1, 0.55).shade(1 - dark * 0.55))
        ridge(0.09, 4.1, hz + 1, 24, Col.mix(Col(0x8a5a4a), sk.1, 0.35).shade(1 - dark * 0.6))
        c.vfill(0, hz, W, H - hz, [(0, Col(0xdcbc8c).shade(1 - dark * 0.6)), (1, Col(0xc49464).shade(1 - dark * 0.6))])
        // far side of the road: small cactus and brush drifting by
        let fp = cam * 0.35
        var n = floor(fp / 34) - 1
        while n * 34 < fp + W + 40 {
            let sx = n * 34 + hashN(n + 900) * 22 - fp
            let k = hashN(n + 910)
            if k < 0.28 { saguaro(sx, hz + 10, 13 + hashN(n + 920) * 10, n, SAG, false) }
            else if k < 0.5 { creosote(sx, hz + 10, n) }
            else if k < 0.62 { cholla(sx, hz + 10, 0.55, n) }
            else if k < 0.7 { ocotillo(sx, hz + 10, n) }
            n += 1
        }
        // the power line along the highway, a hawk now and then
        if !g.driveDirt {
            let pp = cam * 0.55
            var m = floor(pp / 96) - 1
            var tops: [(Double, Double)] = []
            while m * 96 < pp + W + 100 { tops.append((m * 96 - pp, m)); m += 1 }
            let pole = Col(0x6a4e36).shade(1 - dark * 0.5), wire = Col(0x2a2420, 0.55)
            let ty = hz - 24
            for (i, t) in tops.enumerated() {
                c.R(t.0 - 0.8, ty, 1.6, 36, pole)
                c.R(t.0 - 6, ty + 2, 12, 1.2, pole)
                if i + 1 < tops.count {
                    let u = tops[i + 1].0
                    c.curve(t.0 - 5, ty + 2, (t.0 + u) / 2 - 5, ty + 8, u - 5, ty + 2, 0.4, wire)
                    c.curve(t.0 + 5, ty + 2, (t.0 + u) / 2 + 5, ty + 8, u + 5, ty + 2, 0.4, wire)
                }
                if dark < 0.3 && hashN(t.1 + 500) < 0.2 {
                    let hk = Col(0x4a3426)
                    c.ell(t.0, ty - 2.4, 1.4, 2.4, hk); c.circ(t.0 + 0.4, ty - 5, 1, hk)
                    c.poly(Col(0xe8c040), [t.0 + 1.2, ty - 5.2, t.0 + 2.4, ty - 4.8, t.0 + 1.2, ty - 4.4])
                }
            }
            // a billboard now and then
            let bp = cam * 0.45
            var q = floor(bp / 520) - 1
            let ads = ["ROCKS · GEMS · FOSSILS  NEXT EXIT", "QUARTZSITE  ROCK & RV CAPITAL", "FREE DUMP & WATER  WITH FILL-UP", "METEORITES! SKULLS! ODDITIES!", "TYSON WELLS  ROCK & GEM SHOW"]
            while q * 520 < bp + W + 200 {
                let bx = q * 520 + 300 - bp
                let sgn = W + 80 - (cam * 0.9).truncatingRemainder(dividingBy: W + 260)
                if hashN(q + 700) < 0.6 && abs(bx - sgn) > 95 {
                    let leg = Col(0x5a4a3a).shade(1 - dark * 0.5)
                    c.R(bx - 18, hz - 8, 1.6, 18, leg); c.R(bx + 16, hz - 8, 1.6, 18, leg)
                    c.R(bx - 32, hz - 30, 64, 22, Col(0x2a2420).shade(1 - dark * 0.3))
                    c.R(bx - 31, hz - 29, 62, 20, [Col(0xf2c14e), Col(0xf4f1ea), Col(0x3a6ea5), Col(0xd9412e)][Int(hashN(q + 710) * 4) % 4].shade(1 - dark * 0.5))
                    let ad = ads[Int(hashN(q + 720) * Double(ads.count)) % ads.count]
                    let parts = ad.components(separatedBy: "  ")
                    let ink = hashN(q + 710) * 4 >= 2 ? Col(0xf4f1ea) : INK
                    g.text(parts[0], bx, hz - 22, 4, ink, bold: true)
                    if parts.count > 1 { g.text(parts[1], bx, hz - 15, 3.4, ink) }
                }
                q += 1
            }
        }
        let ry0 = GY - 25, ry1 = GY + 15
        if g.driveDirt {
            c.R(0, ry0 + 4, W, ry1 - ry0 - 8, Col(0xb8925e).shade(1 - dark * 0.6))
            let lb = g.laneBase(1)
            c.R(0, lb - 7, W, 2.4, Col(0x9a7448).shade(1 - dark * 0.6))
            c.R(0, lb - 1.4, W, 2.6, Col(0x9a7448).shade(1 - dark * 0.6))
            for i in 0..<40 {
                let d = Double(i)
                let x = (hashN(d + 30) * (W + 60) - cam).truncatingRemainder(dividingBy: W + 60)
                c.ell(x < -30 ? x + W + 60 : x, ry0 + 6 + hashN(d + 31) * (ry1 - ry0 - 12), 0.8 + hashN(d + 32) * 1.4, 0.6, Col(0x7a5a3a, 0.6))
            }
        } else {
            let asphalt = Col(0x48484c).shade(1 - dark * 0.5)
            c.R(0, ry0 - 2, W, 2, Col(0xa89070).shade(1 - dark * 0.6))
            c.R(0, ry0, W, ry1 - ry0, asphalt)
            for i in 0..<50 {
                let d = Double(i)
                let x = (hashN(d + 50) * (W + 20) - cam).truncatingRemainder(dividingBy: W + 20)
                c.R(x < -10 ? x + W + 20 : x, ry0 + hashN(d + 51) * (ry1 - ry0), 1, 0.6, asphalt.shade(1.25))
            }
            c.R(0, ry0 + 1.6, W, 0.9, Col(0xf2c14e, 0.85))
            c.R(0, ry1 - 2.4, W, 0.9, Col(0xf4f1ea, 0.85))
            var d = -cam.truncatingRemainder(dividingBy: 40)
            while d < W { c.R(d, (ry0 + ry1) / 2 - 0.5, 18, 1, Col(0xf4f1ea, 0.9)); d += 40 }
            c.R(0, ry1, W, 2, Col(0xa89070).shade(1 - dark * 0.6))
            // a rumble strip inside the edge line, tar-sealed cracks, a wire fence and reflector posts along the far shoulder
            var rs = -(cam.truncatingRemainder(dividingBy: 4))
            while rs < W { c.R(rs, ry1 - 4.2, 1.6, 0.5, asphalt.shade(0.72)); rs += 4 }
            for i in 0..<9 {
                let cd = Double(i)
                let cx0 = (hashN(cd + 80) * (W + 40) - cam).truncatingRemainder(dividingBy: W + 40)
                let cx1 = cx0 < -20 ? cx0 + W + 40 : cx0
                let cy0 = ry0 + 4 + hashN(cd + 81) * (ry1 - ry0 - 8)
                let cy1 = cy0 + (hashN(cd + 82) - 0.5) * 3
                c.seg(cx1, cy0, cx1 + 5, cy1, 0.35, asphalt.shade(0.6)); c.seg(cx1 + 5, cy1, cx1 + 9, cy0 + (hashN(cd + 83) - 0.5) * 3, 0.35, asphalt.shade(0.6))
            }
            let fpost = Col(0x6a4e36).shade(1 - dark * 0.5)
            c.R(0, ry0 - 8.4, W, 0.25, Col(0x2a2420, 0.45)); c.R(0, ry0 - 6.2, W, 0.25, Col(0x2a2420, 0.45))
            var fx0 = -(cam.truncatingRemainder(dividingBy: 26))
            while fx0 < W + 2 { c.R(fx0, ry0 - 10, 0.7, 8, fpost); fx0 += 26 }
            var rf = -(cam.truncatingRemainder(dividingBy: 80)) + 40
            while rf < W + 4 {
                c.R(rf - 0.4, ry0 - 6.4, 0.8, 4.6, Col(0xe8e8e4).shade(1 - dark * 0.4)); c.R(rf - 0.6, ry0 - 6.4, 1.2, 1.2, Col(0xf2a03a))
                if dark > 0.3 { c.glow(rf, ry0 - 5.8, 3.5, Col(0xffb040, 0.6 * dark), Col(0xffb040, 0)) }
                rf += 80
            }
            // mile posts on the shoulder
            var mp = -(cam.truncatingRemainder(dividingBy: 220)) + 200
            while mp < W + 10 {
                c.R(mp - 0.8, ry1 + 2, 1.6, 9, Col(0x1f6a3a).shade(1 - dark * 0.4))
                c.R(mp - 0.8, ry1 + 3, 1.6, 1.4, Col(0xf4f1ea, 0.9))
                mp += 220
            }
        }
        // a green sign now and then, counting down
        let sgx = W + 80 - (cam * 0.9).truncatingRemainder(dividingBy: W + 260)
        if !g.driveDirt && sgx > -60 {
            let post = Col(0x8a8a88).shade(1 - dark * 0.5)
            c.R(sgx - 20, ry0 - 30, 1.4, 30, post); c.R(sgx + 19, ry0 - 30, 1.4, 30, post)
            c.RR(sgx - 26, ry0 - 44, 52, 17, 2, Col(0x1f6a3a).shade(1 - dark * 0.4))
            c.RR(sgx - 24.6, ry0 - 42.6, 49.2, 14.2, 1.4, Col(0xf4f1ea, 0.9))
            c.RR(sgx - 24, ry0 - 42, 48, 13, 1.2, Col(0x1f6a3a).shade(1 - dark * 0.4))
            let name = (g.driveTo == .skoolie ? "Ehrenberg" : AREAS[g.driveTo.rawValue].name).uppercased()
            g.text(name.count > 12 ? String(name.prefix(12)) : name, sgx, ry0 - 38.5, 3.6, Col(0xf4f1ea), bold: true)
            g.text("\(Int(g.driveLeft.rounded(.up))) mi", sgx, ry0 - 32.5, 3.8, Col(0xf4f1ea), bold: true)
        }
        // traffic and you, far lane first
        let me = W * 0.3
        let bob = g.driveDirt ? abs(sin(NOW * 9)) * 1.2 : sin(NOW * 22) * 0.25
        let mb = g.laneBase(g.driveLaneY) - bob
        for lane in 0...1 {
            for car in g.driveCars where car.lane == lane { traffic(car) }
            if (lane == 0) == (g.driveLaneY < 0.5) { driveYou(me, mb) }
        }
        // your headlights after dark: a beam down the road and a pool of light on it
        if dark > 0.3 {
            let hx1 = me + g.driveLen / 2
            c.poly(Col(0xfff2c0, 0.12 * dark), [hx1, mb - 9, hx1 + 90, mb - 16, hx1 + 90, mb + 3, hx1, mb - 5])
            c.ell(hx1 + 60, mb + 1, 34, 2.4, Col(0xfff2c0, 0.12 * dark))
            c.glow(hx1, mb - 7, 9, Col(0xfff2c0, 0.6 * dark), Col(0xfff2c0, 0))
        }
        // dust kicked up behind you on the dirt
        if g.driveDirt {
            for i in 0..<7 {
                let t = (NOW * 1.6 + Double(i) / 7).truncatingRemainder(dividingBy: 1)
                c.circ(me - g.driveLen / 2 - 2 - t * 56, mb - 2 - t * 9, 2 + t * 7, Col(0xd8b88a, (1 - t) * 0.45).shade(1 - dark * 0.5))
            }
        }
        // something on the near shoulder: tap it to pull over
        if !g.stopDone && g.stopX > -80 {
            let sx = g.stopX, sb = g.laneBase(1) + 14
            if g.stopKind == 0 {
                rig(.van, sx, sb, 0, -1, 0.8)
                c.poly(Col(0xf4f1ea, 0.85).shade(1 - dark * 0.4), [sx + 30, sb - 15, sx + 34, sb - 23, sx + 34, sb - 15])
                person(sx + 30, sb + 1, 2, -1, NOW * 6, false)
                c.seg(sx + 31, sb - 15, sx + 33 + sin(NOW * 8) * 2, sb - 22, 0.9, Col(0xd9a88a))
                c.poly(Col(0xf2862e), [sx - 40, sb, sx - 38, sb - 5, sx - 36, sb])
            } else {
                for k in 0..<3 { c.R(sx - 12 + Double(k) * 7, sb - 6 - Double(k % 2) * 2, 6, 6 + Double(k % 2) * 2, Col(0xb8925e).shade(0.9 + Double(k) * 0.06)) }
                c.R(sx + 12, sb - 14, 1, 14, Col(0x6a4e30))
                c.R(sx + 6, sb - 18, 13, 6, Col(0xf4f1ea))
                g.text("FREE", sx + 12.5, sb - 15, 3.6, Col(0xd9412e), bold: true)
                c.circ(sx - 6, sb - 9, 1.2, Col(0x2fa7a0)); c.circ(sx + 2, sb - 11, 1, Col(0xd04a8a))
            }
            let pulse = 0.5 + 0.5 * sin(NOW * 5)
            c.glow(sx, sb - 10, 30, Col(0xfff0b0, 0.22 + 0.15 * pulse), Col(0xfff0b0, 0))
            g.text(g.stopKind == 0 ? "Help?" : "Stop?", sx, sb - 34, 5, CREAM, bold: true, plate: true)
            g.hits.append(Hit(id: 66, x: sx - 46, y: sb - 44, w: 92, h: 52))
        }
        // the near shoulder: bigger plants rushing past
        let np = cam * 1.6
        n = floor(np / 120) - 1
        while n * 120 < np + W + 120 {
            let sx = n * 120 + hashN(n + 960) * 70 - np
            let k = hashN(n + 970)
            if k < 0.12 { saguaro(sx, H + 6, 30 + hashN(n + 980) * 8, n, SAG, true) }
            else if k < 0.35 { barrel(sx, H - 2, 1.2, n) }
            else if k < 0.55 { creosote(sx, H - 1, n) }
            else if k < 0.68 { cholla(sx, H - 1, 1.1, n) }
            else if k < 0.78 { rock(sx, H - 3, 3 + hashN(n + 990) * 3) }
            n += 1
        }
        // where you're headed, and a way to skip
        let left = g.driveLeft
        let mi = left == left.rounded() ? "\(Int(left))" : String(format: "%.1f", left)
        c.RR(W / 2 - 74, 6, 148, 18, 9, Col(0x1c1410, 0.7))
        g.text("To " + AREAS[g.driveTo.rawValue].name + "  ·  " + mi + " mi to go", W / 2, 13, 5.4, CREAM, bold: true)
        c.RR(W / 2 - 60, 19, 120, 2.4, 1.2, Col(0xffffff, 0.2))
        c.RR(W / 2 - 60, 19, 120 * clampD(1 - left / max(0.01, g.driveMiles), 0, 1), 2.4, 1.2, GOLD)
        let r = W - g.safeR - 8
        c.RR(r - 44, 6, 44, 18, 9, Col(0x1c1410, 0.7))
        g.text("SKIP", r - 22, 15, 5.4, CREAM, bold: true)
        g.hits.append(Hit(id: 65, x: r - 50, y: 0, w: 56, h: 32))
        if g.driveBump > 0.5 { g.text("Bump!", me, mb - 44, 8, REDC, bold: true) }
        if g.stopMsgT > 0 { g.text(g.stopMsg, W / 2, 38, 5.6, GOLD, bold: true, plate: true) }
        if !g.shown.contains("drive") && !g.driveDirt {
            g.text("Tap high or low to change lanes. Pass the slow traffic.", W / 2, H - 10, 5, CREAM, bold: true, plate: true)
        }
    }

    /// The off-road run, side on: the trail rolls under you, hold for gas, let go to brake.
    private func offScene() {
        dark = darkness(g.dayT)
        let sk = skyAt(g.dayT)
        c.vfill(0, 0, W, H, [(0, sk.0), (1, sk.1)])
        if dark > 0.3 {
            for i in 0..<60 { let n = Double(i); c.R(hashN(n) * W, hashN(n + 200) * H * 0.5, 0.8, 0.8, Col(0xffffff, (dark - 0.3) * (0.6 + 0.4 * sin(NOW * (1 + hashN(n + 7) * 2) + n)) * (0.4 + 0.6 * hashN(n + 400)))) }
        }
        // the sun or the moon over the trail, a few clouds drifting, a hawk riding the air, and haze where sky meets the ranges
        if dark > 0.3 {
            let mph = abs(sin(Double(g.day) * 0.105))
            c.glow(W * 0.76, H * 0.16, 24, Col(0xdfe6ff, 0.3), Col(0xdfe6ff, 0))
            moonDisc(W * 0.76, H * 0.16, 5, mph > 0.92 ? 1 : mph)
        } else {
            let sux = W * 0.78, suy = H * 0.17
            c.glow(sux, suy, 42, Col(0xfff0c0, 0.55), Col(0xfff0c0, 0))
            for q in 0..<12 {
                let ra = Double(q) / 12 * PI * 2 + NOW * 0.05
                let r1 = 15 + 5 * sin(NOW * 0.7 + Double(q) * 1.9)
                c.seg(sux + cos(ra) * 9, suy + sin(ra) * 9, sux + cos(ra) * r1, suy + sin(ra) * r1, 0.6, Col(0xfff6dc, 0.22))
            }
            c.circ(sux, suy, 6.5, Col(0xfff6dc)); c.circ(sux, suy, 4.6, Col(0xffffff, 0.6))
            let hwx = W * 0.4 + cos(NOW * 0.3) * 70, hwy = H * 0.2 + sin(NOW * 0.3) * 9
            let tilt = sin(NOW * 0.3) * 1.2
            c.seg(hwx - 5, hwy - tilt, hwx, hwy + 0.6, 0.8, Col(0x3a2a20)); c.seg(hwx, hwy + 0.6, hwx + 5, hwy + tilt, 0.8, Col(0x3a2a20)); c.circ(hwx, hwy + 0.4, 0.8, Col(0x3a2a20))
        }
        for q in 0..<4 {
            let cd = Double(q)
            let clx = (hashN(cd + 4700) * (W + 160) + NOW * (1.5 + cd * 0.6) - g.offX * 0.03).truncatingRemainder(dividingBy: W + 160)
            let cx1 = (clx < 0 ? clx + W + 160 : clx) - 80
            let cly = H * (0.1 + hashN(cd + 4710) * 0.22), cw = 22 + hashN(cd + 4720) * 18
            let cc = Col(0xffffff, 0.75).shade(1 - dark * 0.6)
            c.ell(cx1, cly, cw, cw * 0.2, cc); c.ell(cx1 - cw * 0.35, cly - cw * 0.1, cw * 0.4, cw * 0.2, cc); c.ell(cx1 + cw * 0.25, cly - cw * 0.14, cw * 0.45, cw * 0.24, cc)
            c.ell(cx1, cly + cw * 0.1, cw * 0.9, cw * 0.1, Col(0x8a90a8, 0.25).shade(1 - dark * 0.6))
        }
        c.vfill(0, H - 46 - 130, W, 80, [(0, Col(0xfff4dc, 0)), (1, Col(0xfff4dc, 0.2 * (1 - dark)))])
        let base = H - 46
        let camX = g.offX - W * 0.32
        cam = camX
        let sh = 1 - dark * 0.55
        // far ranges, sliding slowly
        var far: [Double] = [-4, H], mid: [Double] = [-4, H]
        var x = -4.0
        while x <= W + 8 {
            let u = x + camX * 0.12, m = x + camX * 0.3
            far.append(x); far.append(base - 74 - 18 * sin(u / 96 + g.offSeed) - 9 * sin(u / 37) - 4 * sin(u / 13))
            mid.append(x); mid.append(base - 40 - 14 * sin(m / 120 + 2 + g.offSeed) - 7 * sin(m / 43))
            x += 8
        }
        far.append(W + 8); far.append(H); mid.append(W + 8); mid.append(H)
        let mtn = g.trailMode > 0
        c.poly(Col.mix(mtn ? Col(0x6a5a58) : Col(0x8a6a78), sk.1, mtn ? 0.3 : 0.45).shade(sh), far)
        c.poly(Col.mix(mtn ? Col(0x5a4a40) : Col(0xa8744e), sk.1, mtn ? 0.12 : 0.2).shade(sh), mid)
        if mtn {
            // the mountain right above you: dark rock in ledges and talus, a cairn on the skyline
            var cliff: [Double] = [-4, H]
            x = -4
            while x <= W + 8 { let m = x + camX * 0.45; cliff.append(x); cliff.append(base - 58 - 26 * sin(m / 90 + g.offSeed) - 12 * sin(m / 31) - 5 * abs(sin(m / 9))); x += 6 }
            cliff.append(W + 8); cliff.append(H)
            c.poly(Col(0x4a3c34).shade(sh), cliff)
            var ln = floor((camX * 0.45 - 20) / 26)
            while ln * 26 < camX * 0.45 + W + 20 {
                let lx = ln * 26 - camX * 0.45 + hashN(ln + 4400) * 12
                let ly = base - 30 - hashN(ln + 4410) * 40
                c.poly(Col(0x5e4c40).shade(sh), [lx - 9, ly, lx - 4, ly - 4 - hashN(ln + 4420) * 4, lx + 7, ly - 3, lx + 10, ly + 1])
                c.seg(lx - 8, ly + 1, lx + 9, ly + 1.4, 0.5, Col(0x2e2620, 0.6))
                ln += 1
            }
        }
        // saguaros and brush standing back from the trail
        var bn = floor((camX * 0.6 - 40) / 46)
        while bn * 46 < camX * 0.6 + W + 40 {
            let bx = bn * 46 + hashN(bn + 610) * 30 - camX * 0.6
            let by = base - 22 - 8 * sin((bx + camX * 0.6) / 150 + g.offSeed)
            if hashN(bn + 620) < (mtn ? 0.55 : 0.4) { saguaro(bx, by, 16 + hashN(bn + 630) * 10, bn, Col.mix(SAG, sk.1, 0.25), false) }
            else if hashN(bn + 620) < 0.7 { c.dome(bx, by, 3 + hashN(bn + 640) * 2, Col.mix(Col(0x6a7a4a), sk.1, 0.25).shade(sh)) }
            bn += 1
        }
        var bench: [Double] = [-4, H]
        x = -4
        while x <= W + 8 { bench.append(x); bench.append(base - 20 - 8 * sin((x + camX * 0.6) / 150 + g.offSeed)); x += 8 }
        bench.append(W + 8); bench.append(H)
        c.poly((mtn ? Col(0x8a6e58) : Col(0xc08a5a)).shade(sh), bench)
        // the trail itself
        var top: [Double] = [-6, H], rut: [Double] = []
        x = -6
        while x <= W + 6 { let ty = base - g.offTerr(x + camX); top.append(x); top.append(ty); rut.append(x); rut.append(ty); x += 4 }
        top.append(W + 6); top.append(H)
        // roadside plants sit on the ground line, behind the dirt's edge
        var n = floor((camX - 60) / 64)
        while n * 64 < camX + W + 60 {
            let wx = n * 64 + hashN(n + 700) * 40
            let sx = wx - camX, gy = base - g.offTerr(wx) + 1.5
            let k = hashN(n + 710)
            if wx > 120 {
                if k < 0.16 { saguaro(sx, gy, 34 + hashN(n + 720) * 20, n, SAG, true) }
                else if mtn && k < 0.3 { ocotillo(sx, gy, n) }
                else if k < 0.4 { creosote(sx, gy, n) }
                else if k < 0.5 { barrel(sx, gy, 1.1, n) }
                else if k < 0.6 { cholla(sx, gy, 1.1, n) }
            }
            n += 1
        }
        c.poly((mtn ? Col(0xa88a6a) : Col(0xcf9c66)).shade(sh), top)
        // outcrops beside the trail: dark country rock, some with a white quartz seam through it
        if mtn {
            for (k, ox) in g.trailOutcrops().enumerated() {
                let sx = ox - camX
                if sx < -40 || sx > W + 40 { continue }
                let oy = base - g.offTerr(ox) - 1
                let d = Double(k) + g.offSeed
                c.poly(Col(0x4e4038).shade(sh), [sx - 20, oy + 2, sx - 16, oy - 14, sx - 6, oy - 22 - hashN(d) * 6, sx + 8, oy - 19, sx + 18, oy - 8, sx + 22, oy + 2])
                c.poly(Col(0x66564a).shade(sh), [sx - 14, oy - 12, sx - 6, oy - 21 - hashN(d) * 6, sx + 6, oy - 18, sx, oy - 9])
                c.seg(sx - 16, oy - 6, sx + 18, oy - 3, 0.5, Col(0x2e2620, 0.6))
                if let qi = g.trailQuartz.firstIndex(where: { abs($0 - ox) < 70 }) {
                    let got = g.trailGot.contains(qi)
                    let qc = Col(0xf0ece4).shade(sh)
                    c.seg(sx - 13, oy - 15, sx + 1, oy - 7, got ? 0.8 : 2.2, qc); c.seg(sx + 1, oy - 7, sx + 15, oy - 9, got ? 0.6 : 1.6, qc)
                    if !got && sin(NOW * 5 + d) > 0.7 { c.circ(sx - 5, oy - 11.4, 0.8, Col(0xffffff)) }
                    if got { for q in 0..<4 { c.circ(sx - 4 + Double(q) * 2.4, oy + 1, 0.7, qc) } }
                }
            }
            // rock cairns marking the way
            var cn2 = floor(camX / 260)
            while cn2 * 260 < camX + W + 20 {
                let wx = cn2 * 260 + 90
                if wx > 100 && wx < g.offLen - 60 {
                    let cx = wx - camX, cy = base - g.offTerr(wx)
                    c.ell(cx, cy - 1.4, 3.6, 1.8, Col(0x6a5a4e).shade(sh)); c.ell(cx, cy - 4, 2.8, 1.5, Col(0x7a6a5c).shade(sh)); c.ell(cx, cy - 6.2, 2, 1.1, Col(0x5e4e44).shade(sh)); c.ell(cx, cy - 7.8, 1.3, 0.8, Col(0x7a6a5c).shade(sh))
                }
                cn2 += 1
            }
        }
        var i = 0
        while i + 3 < rut.count { c.seg(rut[i], rut[i + 1] + 0.8, rut[i + 2], rut[i + 3] + 0.8, 1.8, Col(0x9a6e44).shade(sh)); i += 2 }
        i = 0
        while i + 3 < rut.count { c.seg(rut[i], rut[i + 1] + 9, rut[i + 2], rut[i + 3] + 9.6, 0.6, Col(0xb88654, 0.7).shade(sh)); i += 6 }
        // stones in the dirt, and the boulders you have to deal with
        var pn = floor(camX / 23)
        while pn * 23 < camX + W + 10 {
            let wx = pn * 23 + hashN(pn + 800) * 18
            c.ell(wx - camX, base - g.offTerr(wx) + 4 + hashN(pn + 810) * 30, 1 + hashN(pn + 820) * 1.6, 0.8, Col(0x8a6040, 0.7).shade(sh))
            pn += 1
        }
        let rn = Int(camX / 400)
        for q in (rn - 1)...(rn + 3) {
            if let r = g.offRock(q) {
                let rx = r.x - camX + 4, ry = base - g.offTerr(r.x) + 1
                c.poly(Col(0x6a5648).shade(sh), [rx - r.h * 1.1, ry, rx - r.h * 0.8, ry - r.h * 0.7, rx - r.h * 0.2, ry - r.h, rx + r.h * 0.6, ry - r.h * 0.8, rx + r.h * 1.1, ry])
                c.poly(Col(0x8a7460).shade(sh), [rx - r.h * 0.7, ry - r.h * 0.66, rx - r.h * 0.2, ry - r.h, rx + r.h * 0.5, ry - r.h * 0.8, rx, ry - r.h * 0.5])
            }
        }
        // the sand wash: pale, soft, churned with tracks
        let sx0 = g.offSandX - camX
        if sx0 < W + 10 && sx0 + 260 > -10 {
            var sp: [Double] = []
            var u = max(sx0, -6)
            while u <= min(sx0 + 260, W + 6) { sp.append(u); sp.append(base - g.offTerr(u + camX) + 0.6); u += 4 }
            u = min(sx0 + 260, W + 6)
            while u >= max(sx0, -6) { sp.append(u); sp.append(base - g.offTerr(u + camX) + 9); u -= 4 }
            if sp.count > 6 { c.poly(Col(0xe2c494, 0.6).shade(sh), sp) }
            for q in 0..<18 { let d = Double(q); let tx = sx0 + 8 + d * 14; if tx > -6 && tx < W + 6 { let ty = base - g.offTerr(tx + camX); c.curve(tx, ty + 2 + hashN(d) * 3, tx + 4, ty + 1.4 + hashN(d) * 3, tx + 8, ty + 2.4 + hashN(d) * 3, 0.5, Col(0xb89870, 0.8).shade(sh)) } }
            if sx0 > -40 && sx0 < W - 30 { let ty = base - g.offTerr(g.offSandX - 20); c.R(sx0 - 20, ty - 14, 1, 14, Col(0x5a4a3a)); c.RR(sx0 - 30, ty - 21, 20, 7, 1, Col(0xf2c14e).shade(sh)); c.R(sx0 - 26, ty - 18, 12, 0.9, Col(0x1c1a1a)) }
        }
        // the tortoise, out on the road
        let tx = g.offTortX - camX
        if tx > -30 && tx < W + 30 && g.offTortGone < 1 {
            let ty = base - g.offTerr(g.offTortX) + 1 + g.offTortGone * 10
            let ta = 1 - g.offTortGone
            let shell = Col(0x6a5a3a, ta), lite = Col(0x8a7448, ta), skin = Col(0x7a6a50, ta)
            let step = g.offTortState >= 2 ? sin(NOW * 3) * 0.8 : 0
            c.R(tx - 5 + step, ty - 2.6, 2, 2.6, skin); c.R(tx + 3 - step, ty - 2.6, 2, 2.6, skin)
            c.dome(tx, ty - 1.6, 7, shell); c.dome(tx, ty - 1.6, 5, lite)
            for q in 0..<3 { c.arcStroke(tx - 3 + Double(q) * 3, ty - 3.4, 1.6, PI, PI * 2, 0.35, Col(0x3a2e1e, ta * 0.7)) }
            c.ell(tx + 8.6, ty - 3, 2.2, 1.6, skin); c.circ(tx + 9.6, ty - 3.4, 0.4, Col(0x1c1a1a, ta))
        }
        // brown carsonite route posts every few hundred yards
        var cn = floor(camX / 320)
        while cn * 320 < camX + W + 20 {
            let wx = cn * 320 + 140
            if wx > 60 && wx < g.offLen - 80 {
                let cx = wx - camX, cy = base - g.offTerr(wx) + 1
                c.R(cx - 0.9, cy - 14, 1.8, 14, Col(0x7a5030).shade(sh)); c.R(cx - 0.9, cy - 12, 1.8, 2, Col(0xf4f1ea).shade(sh))
            }
            cn += 1
        }
        // the sign where the dirt starts
        let sgx = 90 - camX
        if sgx > -60 {
            let sy = base - g.offTerr(90) + 1
            c.R(sgx - 12, sy - 20, 1.2, 20, Col(0x5a4a3a)); c.R(sgx + 12, sy - 20, 1.2, 20, Col(0x5a4a3a))
            c.RR(sgx - 18, sy - 30, 37, 12, 1.2, Col(0x5a3a22).shade(sh))
            g.text(g.offRoadName.uppercased(), sgx + 0.5, sy - 26.4, 2.4, Col(0xf2e2b8), bold: true)
            g.text("STAY ON ROUTES · TREAD LIGHTLY", sgx + 0.5, sy - 21.6, 1.6, Col(0xf2e2b8, 0.8))
        }
        // someone coming the other way
        let onx = g.offOnX - camX
        if onx > -60 && onx < W + 60 {
            let oy = base - g.offTerr(g.offOnX) - 3
            for q in 0..<6 { let d = Double(q), ph = (NOW * 2 + d * 0.31).truncatingRemainder(dividingBy: 1)
                c.circ(onx + 18 + ph * 26, oy - 2 - ph * 8, 2 + ph * 5, Col(0xdcb88a, (1 - ph) * 0.4)) }
            let sl = (g.offTerr(g.offOnX + 2) - g.offTerr(g.offOnX - 2)) / 4
            c.save(); c.translate(onx, oy); c.rotate(-atan(sl)); c.scale(0.92, 0.92)
            sxs(0, 0, -1, g.offOnBrand, g.offOnBrand % 3 == 0)
            c.restore()
        }
        // the finish: a flag where the trail comes out
        let fx = g.offLen - 40 - camX
        if fx < W + 20 { let fy = base - g.offTerr(g.offLen - 40); c.R(fx, fy - 30, 1, 30, Col(0x5a4a3a)); c.poly(GOLD, [fx + 1, fy - 30, fx + 15, fy - 26, fx + 1, fy - 22]) }
        // you
        let me = W * 0.32, my = base - g.offY
        let gy = base - g.offTerr(g.offX)
        c.ell(me, gy + 1.4, 20 * clampD(1 - (gy - my) / 70, 0.4, 1), 1.8, Col(0x000000, 0.22))
        if !g.offAir && g.offV > 60 {
            for q in 0..<7 { let d = Double(q), ph = (NOW * 2.2 + d * 0.37).truncatingRemainder(dividingBy: 1)
                c.circ(me - 18 - ph * (22 + g.offV * 0.12), gy - 2 - ph * 9 - hashN(d) * 3, 2 + ph * 5, Col(0xdcb88a, (1 - ph) * 0.45)) }
        }
        c.save()
        c.translate(me, my + 0.5)
        c.rotate(-g.offRot)
        if g.trailHike { person(0, 0, g.look, 1, g.trailWalkPh, g.offV > 1) } else { toy(g.toy, 0, 0, 1, g.look, g.offX * 0.25) }
        c.restore()
        if dark > 0.3 { lights.append((me + 34, my - 8, 40)) }
        // where you're headed, and a way to skip
        let left = g.driveLeft
        let mi = left == left.rounded() ? "\(Int(left))" : String(format: "%.1f", left)
        c.RR(W / 2 - 78, 6, 156, 18, 9, Col(0x1c1410, 0.7))
        g.text((g.trailMode == 1 ? "Dome Rock Trail" : g.trailMode == 2 ? "Ridgeline Jeep Trail" : "Dirt road to " + AREAS[g.driveTo.rawValue].name) + "  ·  " + mi + " mi", W / 2, 13, 5.2, CREAM, bold: true)
        c.RR(W / 2 - 60, 19, 120, 2.4, 1.2, Col(0xffffff, 0.2))
        c.RR(W / 2 - 60, 19, 120 * clampD(g.offX / g.offLen, 0, 1), 2.4, 1.2, GOLD)
        let r = W - g.safeR - 8
        c.RR(r - 44, 6, 44, 18, 9, Col(0x1c1410, 0.7))
        g.text("SKIP", r - 22, 15, 5.4, CREAM, bold: true)
        g.hits.append(Hit(id: 65, x: r - 50, y: 0, w: 56, h: 32))
        let l = g.safeL + 8
        c.RR(l, 6, 62, 18, 9, Col(0x1c1410, 0.7))
        g.text(g.trailHike ? (g.offV > 1 ? "hiking" : "resting") : "\(Int(g.offV * 0.16)) mph", l + 31, 15, 5.4, g.input.gas ? GOLD : CREAM, bold: true)
        if g.offMsgT > 0 {
            let mw = Double(g.offMsg.count) * 8 * 0.5
            g.text(g.offMsg, clampD(me, g.safeL + mw / 2 + 8, W - g.safeR - mw / 2 - 8), min(my, gy) - 38, mw > W * 0.8 ? 6 : 8, g.driveBump > 0 ? REDC : GOLD, bold: true, plate: true)
        }
        if !g.shown.contains("offroad") && g.trailMode == 0 {
            g.text("Hold anywhere for gas. Let go to brake. Slow down for boulders and hard landings.", W / 2, H - 10, 5, CREAM, bold: true, plate: true)
        }
    }

    /// The Camel Express dial-a-ride: a white cutaway shuttle bus with a tan camel stripe.
    private func shuttleBus(_ x: Double, _ base: Double) {
        c.save(); c.translate(x, base)
        let w = Col(0xf4f1ea).shade(1 - dark * 0.35), tan = Col(0xc8964a).shade(1 - dark * 0.35)
        c.poly(w, [-30, -4, -30, -26, -27, -28, 20, -28, 21, -18, 28, -16, 31, -11, 31, -4])
        c.R(-30, -11, 61, 2.4, tan); c.R(-30, -8.2, 61, 0.8, Col(0x7a4a24))
        for q in 0..<5 { c.RR(-27 + Double(q) * 9, -25, 7.4, 8, 0.8, GLASS) }
        c.poly(GLASS, [21.6, -26, 24.6, -17.4, 21.6, -17.4]); c.RR(16, -25, 4.4, 20, 0.6, Col(0x5a6a7a))
        c.R(-29, -29.4, 48, 1.4, Col(0xd8d4cc))
        c.RR(28.6, -14, 2, 2, 0.6, Col(0xfff2c0)); c.RR(-30.4, -24, 1.2, 4, 0.4, Col(0xc8281e))
        // riders at the windows, the folding door, a mirror, bumpers, the roof air unit, amber markers, wheel arches
        let sk0 = 1 - dark * 0.35
        for q in 0..<5 where hashN(Double(q) + 9300) < 0.7 {
            let hx0 = -23.3 + Double(q) * 9
            c.circ(hx0, -19.8, 1.5, SKINS[q % 4].shade(sk0)); c.RR(hx0 - 2, -18.5, 4, 1.5, 0.6, SHIRTS[(q + 1) % 4].shade(sk0))
            if q % 2 == 0 { c.R(hx0 - 1.6, -21.6, 3.2, 0.8, Col(0xe8e8e8).shade(sk0)) }
        }
        c.R(18.1, -25, 0.3, 20, Col(0x2a3440)); c.RR(16.5, -23.6, 1.4, 7, 0.3, GLASS); c.RR(18.5, -23.6, 1.4, 7, 0.3, GLASS)
        c.RR(22.6, -22.4, 2.2, 3, 0.5, Col(0x24211f)); c.seg(22, -19.6, 23.4, -20.4, 0.35, Col(0x24211f))
        c.RR(-31.6, -6.6, 2.4, 2.6, 0.8, Col(0x6a6a6a)); c.RR(29.8, -6.6, 2.4, 2.6, 0.8, Col(0x6a6a6a))
        c.RR(-12, -31.8, 14, 2.6, 0.8, Col(0xc8c4bc).shade(sk0)); c.R(-10.6, -30.9, 11, 0.4, Col(0x8a8680))
        for q in 0..<4 { c.circ(-26 + Double(q) * 15, -28.7, 0.5, Col(0xf2a03a)) }
        c.arcStroke(-18, -4, 5.8, PI, PI * 2, 0.8, Col(0x8a8680)); c.arcStroke(20, -4, 5.8, PI, PI * 2, 0.8, Col(0x8a8680))
        c.poly(Col(0xffffff, 0.2), [-22, -24.6, -20.4, -24.6, -22.4, -17.4, -24, -17.4]); c.poly(Col(0xffffff, 0.2), [5, -24.6, 6.6, -24.6, 4.6, -17.4, 3, -17.4])
        g.text("CAMEL EXPRESS", x - 6, base - 13.6, 2.4, Col(0x7a4a24), bold: true)
        wheel(-18, 4); wheel(20, 4)
        c.restore()
    }

    /// Your rig, your ride, or the shuttle you caught, rolling right.
    private func driveYou(_ x: Double, _ base: Double) {
        if dark > 0.3 {
            let nose = x + g.driveLen / 2
            c.poly(Col(0xfff2c0, 0.16 * dark), [nose, base - 9, nose + 110, base - 20, nose + 110, base + 6])
        }
        switch g.driveVeh {
        case 0:
            if g.driveTow {
                let back = x - RIGS[g.rig.rawValue].len / 2
                if g.toy < 3 {
                    // bike rack off the back
                    c.R(back - 4, base - 8, 5, 1.2, Col(0x2a2a2e))
                    toy(g.toy, back - 7, base - 7.5, 1, -1, 0)
                } else {
                    // a little utility trailer
                    let tx = back - 26
                    c.R(back - 6, base - 4, 7, 1.2, Col(0x3a3a3e))
                    c.R(tx - 22, base - 5.5, 44, 2.4, Col(0x4a4a4e))
                    c.circ(tx, base - 2.6, 2.8, Col(0x22201e)); c.circ(tx, base - 2.6, 1.2, Col(0x9a9a98))
                    // a fender over the wheel, a tail lamp, the tongue jack, and yellow straps cinched over the load
                    c.arcStroke(tx, base - 2.6, 3.6, PI, PI * 2, 0.7, Col(0x3a3a3e)); c.RR(tx - 22.6, base - 5.2, 1, 1.6, 0.3, Col(0xc8281e))
                    c.R(tx + 20, base - 4, 0.8, 4, Col(0x6a6a6e)); c.R(tx - 22, base - 6.2, 44, 0.5, Col(0x6a6a6e))
                    toy(g.toy, tx, base - 5.5, 1, -1, 0)
                    c.seg(tx - 9, base - 5.6, tx - 2, base - 11.6, 0.3, Col(0xf2c14e)); c.seg(tx + 9, base - 5.6, tx + 2, base - 11.6, 0.3, Col(0xf2c14e))
                }
            }
            rig(g.rig, x, base, g.panels, 1)
        case 1: toy(g.toy, x, base, 1, g.look, g.driveScroll * 0.12)
        case 3: rig(.skoolie, x, base, 0, 1)
        default: shuttleBus(x, base)
        }
    }

    private func traffic(_ car: Game.Car) {
        let b = g.laneBase(Double(car.lane))
        let kinds: [RigKind] = [.minivan, .minivan, .van, .classC, .classA, .skoolie]
        if car.kind == 0 { toy(4, car.x, b, 1, Int(hashN(car.v) * 4), g.driveScroll * 0.1, carTint(car.v)) }
        else { rig(kinds[car.kind], car.x, b, 0, 1) }
        if dark > 0.3 {
            let tail = car.x - CAR_LEN[car.kind] / 2
            c.glow(tail, b - 7, 7, Col(0xff3020, 0.5 * dark), Col(0xff3020, 0))
            // their headlights too: a glow at the nose and a short wash of light on the road ahead
            let nose = car.x + CAR_LEN[car.kind] / 2
            c.glow(nose, b - 7, 9, Col(0xfff2c0, 0.4 * dark), Col(0xfff2c0, 0))
            c.ell(nose + 22, b + 0.6, 22, 1.8, Col(0xfff2c0, 0.09 * dark))
        }
    }

    // MARK: plants



    // MARK: rigs and people

    /// How an RV is painted, from a seed: 0 the classic swoosh (the caller draws it), 1 modern full-body paint, 2 old
    /// stacked stripes, 3 a bold swirl, 4 plain fleet white with a pinstripe and dark skirt, 5 two-tone split.
    func liveryStyle(_ seed: Double) -> Int { return Int(hashN(seed * 2.31 + 8800) * 6) % 6 }
    /// Paints the livery over a box of the body (x0...x1, from yt down to yb). Returns false for the classic swoosh.
    @discardableResult func livery(_ seed: Double, _ x0: Double, _ x1: Double, _ yt: Double, _ yb: Double) -> Bool {
        let st = liveryStyle(seed)
        if st == 0 { return false }
        let w = x1 - x0, h = yb - yt
        let pick = { (n: Double, m: Int) -> Int in Int(hashN(seed * 3.7 + n) * Double(m)) % m }
        switch st {
        case 1:
            let deep: [Col] = [Col(0x2e2e32), Col(0x5a4632), Col(0x1e2a44), Col(0x4a1e22), Col(0x3a3e44), Col(0x6a5a46)]
            let line: [Col] = [Col(0xc8ccd0), Col(0xc8a860), Col(0xe0d8c8), Col(0xa83a2a)]
            let dc = deep[pick(1, 6)], lc = line[pick(2, 4)]
            c.poly(dc, [x0, yb, x0, yb - h * 0.42, x0 + w * 0.3, yb - h * 0.46, x0 + w * 0.62, yb - h * 0.6, x0 + w * 0.86, yb - h * 0.9, x1, yb - h * 0.94, x1, yb])
            c.poly(dc.shade(1.25), [x0 + w * 0.2, yb - h * 0.44, x0 + w * 0.5, yb - h * 0.52, x0 + w * 0.7, yb - h * 0.66, x0 + w * 0.5, yb - h * 0.48])
            c.curve(x0, yb - h * 0.46, x0 + w * 0.55, yb - h * 0.48, x1, yb - h * 0.98, 0.8, lc)
        case 2:
            let sets: [[Col]] = [[Col(0xd9772e), Col(0x8a4a22), Col(0xe8b84a)], [Col(0x2e6aa5), Col(0x1e3a5a), Col(0x5aa8c8)], [Col(0xb5281e), Col(0x6a1e1a), Col(0xe8782e)], [Col(0x4a7a3a), Col(0x2a4a22), Col(0xa8b84a)]]
            let cs = sets[pick(3, 4)]
            for (i, cc) in cs.enumerated() {
                let y = yb - h * 0.52 + Double(i) * h * 0.09
                c.poly(cc, [x0, y, x1 - w * 0.16, y, x1 - w * 0.06, y - h * 0.22, x1, y - h * 0.22, x1, y - h * 0.22 + h * 0.07, x1 - w * 0.05, y - h * 0.15, x1 - w * 0.15, y + h * 0.07, x0, y + h * 0.07])
            }
        case 3:
            let bold: [Col] = [Col(0xb5281e), Col(0x2e6aa5), Col(0x2f8a86), Col(0xd9772e), Col(0x6a4a8a)]
            let bc = bold[pick(4, 5)]
            c.curve(x0, yb - h * 0.2, x0 + w * 0.4, yb - h * 0.95, x1, yb - h * 0.35, 3.2, Col(0x2e2e32))
            c.curve(x0 + w * 0.05, yb - h * 0.14, x0 + w * 0.45, yb - h * 0.85, x1, yb - h * 0.25, 1.6, bc)
            c.curve(x0, yb - h * 0.6, x0 + w * 0.2, yb - h * 0.75, x0 + w * 0.42, yb - h * 0.62, 1.2, bc.shade(0.8))
        case 4:
            c.R(x0, yb - h * 0.12, w, h * 0.12, Col(0x3a3a3e))
            c.R(x0, yb - h * 0.5, w, 0.5, Col(0x6a6a70))
        default:
            let two: [Col] = [Col(0x8a9a7a), Col(0x6a7a8e), Col(0xb89a6a), Col(0x7a5a4a), Col(0x9aa0a8)]
            let tc = two[pick(5, 5)]
            c.R(x0, yb - h * 0.42, w, h * 0.42, tc)
            c.R(x0, yb - h * 0.44, w, h * 0.04, tc.shade(0.6))
        }
        return true
    }
    /// A rig centred on `cx` with its wheels on `base`, drawn to the same scale as the people
    /// (about 3.5 game pixels to the foot). `dir` 1 faces right; `s` shrinks it for menu cards.
    /// Other people's rigs are not all white: cream, tan, silver-grey, champagne, sage, charcoal, burgundy, navy.
    func bodyPaint(_ stock: Col) -> Col {
        if rigPaintSeed < 0 { return stock }
        let k = hashN(rigPaintSeed * 1.37 + 7790)
        if k < 0.3 { return stock }
        let pal: [Col] = [Col(0xd8cdb8), Col(0xc8b48a), Col(0xc4c6c8), Col(0xe0d0b0), Col(0xa8b49a), Col(0x4a4a4e), Col(0x7a2e2a), Col(0x2e3e5e), Col(0x8a8f96), Col(0xb89a6a)]
        return pal[Int((k - 0.3) / 0.7 * 10) % 10]
    }
    func rig(_ kind: RigKind, _ cx: Double, _ base: Double, _ panels: Int, _ dir: Double, _ s: Double = 1) {
        if cx < -130 || cx > W + 130 { return }
        c.save()
        c.translate(cx, base)
        c.scale(dir * s, s)
        let rl = RIGS[kind.rawValue].len
        c.ell(sunLean * rl * 0.32 * dir, 0.6, rl * 0.5 * (1 + abs(sunLean) * 0.7), 2.2, Col(0x000000, shadowA))
        var roof = 0.0
        var px0 = 0.0
        let lamp = Col(0xfff2c0), tail = Col(0xc8281e), trim = Col(0x24211f)
        switch kind {
        case .tent:
            c.poly(Col(0xd9772e), [-13, 0, 0, -14, 13, 0])
            c.poly(Col(0xb55a1e), [0, -14, 13, 0, 3, 0])
            c.poly(Col(0x3a2416), [-4, 0, -1, -9, 2, 0])
            c.seg(-13, 0, -17, 1, 0.5, Col(0xeeeeee, 0.7))
            c.seg(13, 0, 17, 1, 0.5, Col(0xeeeeee, 0.7))
            // a real little camp: fly seams and a zipper, stakes, the pole tip, a chair, a cooler, a lantern, boots by the door
            c.seg(0, -14, -6.5, 0, 0.3, Col(0xb55a1e)); c.seg(0, -14, 7.6, 0, 0.3, Col(0x8a4416))
            c.poly(Col(0xf2a05a, 0.5), [-13, 0, 0, -14, -9, 0])
            c.seg(-1, -9, -1, 0, 0.25, Col(0xf4d0a0, 0.9)); c.circ(0, -14.2, 0.6, Col(0x9a9a9a))
            c.R(-17.6, 0.2, 0.8, 1.4, Col(0x9a9a9a)); c.R(16.8, 0.2, 0.8, 1.4, Col(0x9a9a9a))
            c.seg(0, -14, -20, 0.6, 0.25, Col(0xeeeeee, 0.55)); c.seg(0, -14, 20, 0.6, 0.25, Col(0xeeeeee, 0.55))
            c.R(19, -5.4, 5.4, 0.9, Col(0x3a6ea5)); c.R(19, -10, 0.9, 5.4, Col(0x3a6ea5)); c.seg(19.4, -5, 24, 0, 0.5, Col(0x8a8f96)); c.seg(24, -5, 19.4, 0, 0.5, Col(0x8a8f96))
            c.RR(-25, -4.6, 6.4, 4.6, 0.6, Col(0xc8402e)); c.R(-25, -4.6, 6.4, 1.3, Col(0xf4f0e8)); c.R(-22.6, -5.2, 1.6, 0.6, Col(0x8a8f96))
            c.RR(14.6, -3.6, 1.8, 3.2, 0.5, Col(0x3f8f6a)); c.R(14.9, -2.8, 1.2, 1.4, dark > 0.4 ? Col(0xfff2c0) : Col(0xd8e8d8)); c.arcStroke(15.5, -3.8, 1, PI, PI * 2, 0.25, Col(0x8a8f96))
            c.RR(-4.6, -1.4, 1.6, 1.4, 0.4, Col(0x5a3a22)); c.RR(-2.6, -1.4, 1.6, 1.4, 0.4, Col(0x5a3a22))

        case .minivan:
            // 17 ft long, under 6 ft tall: one box, a long raked windshield running into a short sloped hood
            let col = bodyPaint(Col(0x8fa3b0))
            let body: [Double] = [-27.5, -4, -27.5, -19, -25.5, -25.4, 5, -25.4, 15.5, -15.6, 25, -13.4, 27.5, -9.6, 27.5, -3.6]
            c.poly(col, body)
            c.poly(GLASS, [-24.6, -23.8, 4.4, -23.8, 12.8, -16, -25.4, -16])
            c.R(-15, -23.8, 1.2, 7.8, col); c.R(-3, -23.8, 1.4, 7.8, col)
            c.R(-25.5, -26, 29, 0.7, trim); c.R(-21, -26.8, 0.7, 1, trim); c.R(-1, -26.8, 0.7, 1, trim)
            c.R(-27.4, -9.4, 54.6, 0.6, col.shade(0.78))
            c.R(-27.5, -5, 55, 1.6, col.shade(0.6))
            c.R(-15, -15.8, 0.5, 10.6, col.shade(0.8)); c.R(-2.6, -15.8, 0.5, 10.6, col.shade(0.8)); c.R(9.6, -15.4, 0.5, 10.2, col.shade(0.8))
            c.R(-14, -13.6, 11.4, 0.7, col.shade(0.7)); c.RR(-5.4, -12.6, 2, 0.8, 0.3, trim); c.RR(6.4, -12.6, 2, 0.8, 0.3, trim)
            c.R(-27.5, -19, 0.6, 14, col.shade(0.75))
            c.RR(25.2, -12.6, 2.2, 2.2, 0.8, lamp); c.RR(-27.7, -18, 1.4, 5, 0.5, tail)
            wheel(-17.5, 3.8); wheel(16.5, 3.8)
            // the small stuff: mirror, wiper, bumpers, wheel arches, a roof box, fuel door, stickers on the back glass
            c.RR(13.2, -17.8, 2.4, 1.7, 0.5, trim); c.seg(13.6, -16.2, 9.4, -18.8, 0.35, trim)
            c.RR(24.6, -6.8, 3.4, 2.8, 0.9, col.shade(0.5)); c.RR(-28.3, -6.8, 2.6, 2.8, 0.9, col.shade(0.5))
            c.RR(26.4, -5.4, 1.2, 0.9, 0.3, Col(0xf2a03a))
            c.arcStroke(-17.5, -3.8, 5.6, PI, PI * 2, 0.8, col.shade(0.58)); c.arcStroke(16.5, -3.8, 5.6, PI, PI * 2, 0.8, col.shade(0.58))
            c.RR(-19, -29.8, 18, 3.4, 1.6, Col(0x2a2c30)); c.R(-18, -28.4, 16, 0.4, Col(0x60646a)); c.RR(-12, -27.2, 3, 0.8, 0.3, Col(0x8a8f96))
            c.RR(-23.4, -13.2, 2.2, 2.2, 0.5, col.shade(0.84))
            c.poly(Col(0xffffff, 0.2), [-10, -23.6, -7.4, -23.6, -10.4, -16.2, -13, -16.2]); c.poly(Col(0xffffff, 0.22), [6.4, -23.4, 8, -23.4, 12.6, -16.6, 10.6, -16.6])
            c.circ(-23.2, -18.2, 0.8, Col(0xf2c14e)); c.RR(-22, -21.4, 2.4, 1.2, 0.3, Col(0xd85a4a)); c.circ(-20.4, -18, 0.7, Col(0x3f8f6a))
            c.RR(-28.3, -10.6, 0.9, 2.6, 0.2, Col(0xf4f0e8))
            roof = -29.8; px0 = -19.5

        case .van:
            // an older full-size van, 18 ft by 7 ft: tall slab sides, a stubby hood, barn doors at the back
            let col = bodyPaint(Col(0xe6e0d2))
            let body: [Double] = [-31.5, -5, -31.5, -22, -29.5, -24, 12, -24, 20.5, -15, 30, -13.4, 31.5, -10.5, 31.5, -4.4]
            c.poly(col, body)
            c.poly(GLASS, [2.5, -22.2, 11.4, -22.2, 17.6, -15.4, 2.5, -15.4])
            c.RR(-12.5, -22, 11, 6.4, 1, GLASS)
            c.RR(-27.5, -22, 8, 6.4, 1, GLASS)
            c.R(-31.5, -12.6, 62, 1.8, Col(0x3f8f8a)); c.R(-31.5, -10.4, 62, 0.8, Col(0xb5651d))
            c.R(1.4, -22.5, 0.5, 18, col.shade(0.78)); c.R(-14.6, -22.5, 0.5, 18, col.shade(0.78))
            c.R(-31.5, -6, 63, 1.8, trim)
            c.RR(-22, -26, 7, 2.2, 0.8, Col(0xf4f1ea)); c.R(-8, -25, 16, 0.7, trim); c.R(-6, -25, 0.7, 1.2, trim); c.R(6, -25, 0.7, 1.2, trim)
            c.RR(29.6, -12.6, 2, 2.4, 0.6, lamp); c.RR(-31.7, -16, 1.3, 5, 0.4, tail)
            c.RR(30.4, -6.6, 2.2, 2.6, 0.6, Col(0xb8b8b4))
            wheel(-19, 4.2); wheel(20, 4.2)
            // the small stuff: mirror, wiper, grille, rear ladder, curtains, a tarp roll on the rack, a little rust
            c.RR(19.6, -17.6, 1.7, 3.2, 0.5, trim); c.seg(17.2, -15.8, 12.4, -18.6, 0.35, trim)
            for q in 0..<3 { c.R(30.3, -11.4 + Double(q) * 1.3, 1.3, 0.5, trim) }
            c.R(-33.2, -22, 0.6, 16.4, Col(0xb8b8b4)); c.R(-34.8, -22, 0.6, 16.4, Col(0xb8b8b4))
            for q in 0..<5 { c.R(-34.8, -21 + Double(q) * 3.4, 2.2, 0.5, Col(0xb8b8b4)) }
            c.R(-12.5, -22, 3, 6.4, Col(0xb8553a, 0.85)); c.R(-4.2, -22, 2.7, 6.4, Col(0xb8553a, 0.85)); c.R(-27.5, -22, 2.4, 6.4, Col(0xb8553a, 0.85))
            c.RR(-7, -27.6, 13, 2.6, 1.3, Col(0x4a6a3a)); c.R(-3.4, -27.6, 0.5, 2.6, Col(0x2a2a2a)); c.R(2.4, -27.6, 0.5, 2.6, Col(0x2a2a2a))
            c.arcStroke(-19, -4.2, 6, PI, PI * 2, 0.8, col.shade(0.6)); c.arcStroke(20, -4.2, 6, PI, PI * 2, 0.8, col.shade(0.6))
            c.ell(-26, -8.2, 1.8, 0.8, Col(0x8a4a2a, 0.55)); c.ell(-12, -7.6, 1.2, 0.6, Col(0x8a4a2a, 0.45))
            c.R(-14, -17.6, 15, 0.4, col.shade(0.7)); c.RR(-1.4, -14.6, 2, 0.8, 0.3, trim); c.RR(5, -13.8, 2, 0.8, 0.3, trim)
            c.poly(Col(0xffffff, 0.22), [4.4, -21.8, 6.2, -21.8, 11.2, -15.8, 9, -15.8])
            c.RR(-31.9, -9.6, 0.9, 2.6, 0.2, Col(0xf4f0e8))
            roof = -24; px0 = -4

        case .skoolie:
            // a conventional "dog-nose" school bus, seven windows, about 28 ft by 10 ft: body, cowl, long hood
            let col = bodyPaint(Col(0x3f8f8a))
            c.RR(-48, -35, 75, 12, 4.5, Col(0xf1ede2))
            c.R(-48, -29, 75, 23, col)
            c.R(-48, -8, 75, 2.4, trim)
            // hood and fender
            c.poly(col.shade(0.94), [26, -20, 43, -17, 47, -14.4, 47.6, -6, 26, -6])
            c.R(26, -20.4, 17, 0.7, col.shade(0.7))
            c.R(45.8, -14, 1.6, 6, Col(0x2a2a2a))
            c.RR(46.2, -7.8, 2.6, 3, 0.6, trim)
            c.RR(44.8, -12.6, 1.6, 2.2, 0.6, lamp)
            // windshield, entry door, seven sash windows
            c.poly(GLASS, [22.2, -31, 26, -30, 26.8, -20.6, 22.2, -20.6])
            c.R(14.6, -30.4, 6.2, 22.6, GLASS); c.R(17.5, -30.4, 0.6, 22.6, col.shade(0.7)); c.R(14.6, -19.6, 6.2, 0.6, col.shade(0.7))
            for i in 0..<7 {
                let wx = -45.4 + Double(i) * 8.4
                c.RR(wx, -30.2, 6.6, 7.2, 0.8, GLASS)
                c.R(wx, -26.8, 6.6, 0.5, Col(0x8a9aa0, 0.7))
            }
            c.R(-48, -21.6, 62, 0.9, trim); c.R(-48, -16.6, 62, 0.9, trim); c.R(-48, -12, 62, 0.9, trim)
            c.R(-48, -19.6, 62, 2, Col(0xf2c14e))
            c.RR(-49.4, -8.4, 2, 3, 0.5, trim); c.RR(-48.6, -24, 1.2, 4, 0.4, tail)
            // what makes it a skoolie: roof deck with a rail, stovepipe, mirror on a long arm
            c.R(-44, -37.2, 26, 1.6, Col(0x8a6238))
            c.R(-44, -40.6, 26, 0.7, Col(0x8a6238))
            c.R(-44, -40.6, 0.8, 3.6, Col(0x8a6238)); c.R(-31, -40.6, 0.8, 3.6, Col(0x8a6238)); c.R(-18.8, -40.6, 0.8, 3.6, Col(0x8a6238))
            c.R(6, -41, 1.6, 6.4, Col(0x444444)); c.R(5.4, -41.8, 2.8, 1, Col(0x333333))
            c.seg(26.6, -27, 31, -25.4, 0.6, trim); c.RR(30.4, -28, 1.6, 4.4, 0.5, trim)
            wheel(-27, 5.4); wheel(36, 5.4)
            // what the owners added: curtains and a plant in the windows, a painted sun, a kayak and crates on the deck,
            // bikes on the back, marker lights, rivets along the rub rail, grille bars, a mud flap, the step
            for i in 0..<7 where i % 2 == 0 { let wx = -45.4 + Double(i) * 8.4; c.R(wx, -30.2, 1.9, 7.2, Col(0xd8a04a, 0.9)); c.R(wx + 4.7, -30.2, 1.9, 7.2, Col(0xd8a04a, 0.9)) }
            c.R(-27.6, -24.4, 2.2, 1.4, Col(0xb8643a)); c.circ(-26.5, -25.6, 1.5, Col(0x4a8a4a)); c.circ(-27.4, -26.6, 0.9, Col(0x5a9a4a))
            c.arcFill(-34, -8, 5.4, PI, PI * 2, Col(0xf2c14e, 0.95))
            for q in 0..<5 { let a = PI + Double(q + 1) * PI / 6; c.seg(-34 + cos(a) * 6.4, -8 + sin(a) * 6.4, -34 + cos(a) * 8.6, -8 + sin(a) * 8.6, 0.7, Col(0xf2c14e, 0.95)) }
            c.poly(Col(0xe2742e), [-42, -41.4, -39, -43.4, -24, -43.4, -21, -41.4, -24, -40.8, -39, -40.8])
            c.R(-17, -40, 5, 2.8, Col(0x6a8a5a)); c.R(-17, -38.8, 5, 0.4, Col(0x3a4a2a))
            c.ellStroke(-52, -11.4, 2.8, 2.8, 0.5, trim); c.ellStroke(-52, -20, 2.8, 2.8, 0.5, trim); c.seg(-52, -11.4, -51, -16, 0.5, Col(0xc8402e)); c.seg(-51, -16, -52, -20, 0.5, Col(0xc8402e)); c.R(-50, -26, 0.8, 18, trim)
            for q in 0..<3 { c.RR(16 + Double(q) * 2.6, -35.8, 1.4, 0.8, 0.3, Col(0xf2a03a)) }
            c.RR(-47, -35.8, 1.4, 0.8, 0.3, tail); c.RR(-43, -35.8, 1.4, 0.8, 0.3, tail)
            for q in 0..<18 { c.circ(-46.4 + Double(q) * 4.2, -10.2, 0.28, col.shade(0.68)) }
            for q in 0..<4 { c.R(45.9, -13.6 + Double(q) * 1.4, 1.4, 0.4, Col(0x9a9a9a)) }
            c.R(-34.4, -6.4, 0.9, 5.4, trim); c.R(14.6, -7.6, 6.2, 0.8, Col(0x8a8f96))
            c.arcStroke(-27, -5.4, 7.2, PI, PI * 2, 0.9, col.shade(0.6))
            c.poly(Col(0xffffff, 0.2), [22.8, -30.4, 24, -30.2, 26, -21, 24.4, -21])
            roof = -35.4; px0 = -14

        case .classB:
            // a high-roof camper van (Sprinter-sized, about 20 ft by 9 ft): tall roof, short dropped hood
            let col = bodyPaint(Col(0xdcdfe2))
            let body: [Double] = [-35, -5, -35, -29, -33, -32, 14, -32, 19.5, -29, 27, -17.4, 33.5, -14.2, 35, -10.4, 35, -4.4]
            c.poly(col, body)
            c.R(-35, -9.4, 70, 4.6, Col(0x3a3d40))
            if rigPaintSeed < 0 || !livery(rigPaintSeed, -35, 20, -30, -9.4) { c.curve(-34, -12.5, 0, -15, 26, -15.5, 1.6, Col(0x3a6ea5)) }
            c.poly(GLASS, [15.2, -27, 19.4, -27, 25.6, -17.6, 15.2, -17.6])
            c.RR(0.5, -27, 12, 8, 1.2, GLASS)
            c.RR(-29, -27, 15, 8, 1.2, GLASS)
            c.R(14.2, -28, 0.5, 23, col.shade(0.75)); c.R(-0.6, -28, 0.5, 23, col.shade(0.75))
            c.R(-31, -31.6, 44, 2, Col(0x2f3236))
            c.RR(-20, -35, 12, 3.2, 1.2, Col(0xf4f4f2)); c.RR(2, -33.6, 5, 1.8, 0.6, Col(0xf4f4f2))
            c.RR(32.8, -13.6, 2.2, 2.6, 0.7, lamp); c.RR(-35.2, -24, 1.2, 9, 0.4, tail)
            wheel(-22, 4.3); wheel(21, 4.3)
            // camper van gear: awning case along the roof, a light bar, mirror and wiper, the slider's track and handle,
            // a running board, fender flares, a reflective shade in the back window, a ladder and spare on the rear door
            c.RR(-30, -31.4, 42, 2, 1, Col(0xf4f4f2)); c.R(-30, -30.2, 42, 0.4, Col(0x9a9a9a)); c.R(-30, -31.4, 1.2, 2, Col(0x2f3236)); c.R(10.8, -31.4, 1.2, 2, Col(0x2f3236))
            c.RR(12, -33.8, 6, 1.3, 0.5, trim); c.R(12.6, -33.5, 4.8, 0.5, lamp)
            c.RR(24.8, -19.8, 1.8, 3.4, 0.6, trim); c.seg(23, -17.8, 18.6, -20.8, 0.35, trim)
            c.R(-0.6, -17.2, 15, 0.4, col.shade(0.7)); c.RR(11, -15.8, 2.2, 0.8, 0.3, trim)
            c.R(0, -5.6, 14, 1.1, Col(0x8a8f96))
            c.arcStroke(-22, -4.3, 6.2, PI, PI * 2, 1.3, Col(0x3a3d40)); c.arcStroke(21, -4.3, 6.2, PI, PI * 2, 1.3, Col(0x3a3d40))
            c.R(-29, -27, 15, 2.6, Col(0xd8dde2, 0.75))
            c.R(-36.6, -28, 0.6, 20, Col(0xb8b8b4)); for q in 0..<5 { c.R(-37.6, -27 + Double(q) * 4, 1.6, 0.5, Col(0xb8b8b4)) }
            c.circ(-37.4, -12, 3.2, Col(0x1c1a18)); c.circ(-37.4, -12, 1.4, Col(0x8a8f96))
            for q in 0..<3 { c.R(33.2, -9.6 + Double(q) * 1.1, 1.5, 0.4, Col(0x9a9a9a)) }
            c.poly(Col(0xffffff, 0.22), [16, -26.6, 17.4, -26.6, 23, -18, 21.2, -18]); c.poly(Col(0xffffff, 0.2), [4, -26.8, 6.4, -26.8, 4.4, -19.2, 2, -19.2])
            roof = -32.4; px0 = -6

        case .classC:
            // a 25 ft Class C: van cab up front, the house box behind it, and the bunk hanging over the cab
            let col = bodyPaint(Col(0xf0ece2))
            // cab
            c.poly(col.shade(0.95), [18, -22, 27, -22, 35, -14.2, 42, -12.6, 43.5, -9.4, 43.5, -4.4, 18, -4.4])
            c.poly(GLASS, [22.4, -20.8, 26.6, -20.8, 32.6, -14.6, 22.4, -14.6])
            c.RR(41.4, -12, 2, 2.4, 0.6, lamp)
            c.RR(42, -6.6, 2.4, 2.6, 0.6, Col(0xb8b8b4))
            // house, with the tail cut up for clearance, and the cab-over
            c.poly(col, [-43.5, -11, -38, -6, 22, -6, 22, -38, -41, -38, -43.5, -35.5])
            c.poly(col, [21, -38, 30, -38, 34.4, -34, 34.4, -25.4, 21, -23])
            if rigPaintSeed < 0 || !livery(rigPaintSeed, -41, 21, -37, -6) {
                c.curve(-43, -15, -8, -20, 33, -27, 2, Col(0xb5651d))
                c.curve(-43, -12, -8, -16.4, 33, -24.4, 0.9, Col(0x7a4a2a))
            }
            c.RR(24.6, -34.2, 7.4, 5, 1, GLASS)
            c.RR(-35, -29, 15, 8.4, 1, GLASS)
            c.RR(-14, -29, 12, 8.4, 1, GLASS)
            c.R(3.6, -28, 8.4, 22, col.shade(0.9)); c.RR(5.2, -26.4, 5, 5, 0.8, GLASS); c.R(4.6, -5.6, 6.4, 1.4, trim)
            c.R(-41, -10.4, 44, 0.5, col.shade(0.75)); c.R(-30, -10.4, 0.5, 4.4, col.shade(0.75)); c.R(-8, -10.4, 0.5, 4.4, col.shade(0.75))
            c.R(-32, -37.4, 34, 2, Col(0x8a8f96))
            c.RR(-22, -41.2, 12, 3.2, 1.2, Col(0xf7f7f4)); c.RR(4, -39.8, 5, 1.8, 0.6, Col(0xf7f7f4))
            c.R(-42.6, -34, 0.6, 24, Col(0xb8b8b4)); c.R(-41.2, -34, 0.6, 24, Col(0xb8b8b4))
            c.RR(-43.8, -20, 1.2, 6, 0.4, tail)
            wheel(-20, 4.5); wheel(33, 4.5)
            // RV details: the awning in its case, a fold-down step, porch light and grab handle, marker lights,
            // pulled shades, fridge vent and water fill, ladder rungs, TV antenna, cab mirror, door seam, mud flaps
            c.RR(-36, -36.8, 40, 2.2, 1.1, Col(0xf4f1ea)); c.R(-36, -35.4, 40, 0.5, Col(0xb5651d)); c.R(-36, -36.8, 1.2, 2.2, Col(0x6a6a6a)); c.R(2.8, -36.8, 1.2, 2.2, Col(0x6a6a6a))
            c.R(4.2, -3.6, 7.2, 0.9, Col(0x8a8f96)); c.RR(10, -17.4, 1.1, 2.2, 0.4, trim); c.RR(13.2, -27.2, 1.3, 1.3, 0.4, lamp); c.R(13.6, -24, 0.5, 9, Col(0xc8c8c4))
            for q in 0..<3 { c.RR(23.4 + Double(q) * 3.2, -38.6, 1.5, 0.8, 0.3, Col(0xf2a03a)) }
            c.RR(-42.6, -38.6, 1.5, 0.8, 0.3, tail)
            c.R(-35, -29, 15, 2.4, Col(0xe8e2d0, 0.85)); c.R(-14, -29, 12, 2.4, Col(0xe8e2d0, 0.85))
            c.R(-7, -18.6, 6.4, 5.4, col.shade(0.88)); for q in 0..<4 { c.R(-6.4, -17.8 + Double(q) * 1.2, 5.2, 0.4, col.shade(0.68)) }
            c.circ(-25, -13.4, 1, col.shade(0.7)); c.circ(-25, -13.4, 0.5, trim); c.RR(-37, -15, 3, 2.4, 0.4, col.shade(0.86))
            for q in 0..<5 { c.R(-42.6, -32 + Double(q) * 5, 2, 0.5, Col(0xb8b8b4)) }
            c.seg(-8, -39.4, -4, -43.4, 0.5, Col(0x8a8f96)); c.R(-7.4, -44, 8, 0.7, Col(0x8a8f96)); c.R(-5, -45, 0.5, 2.4, Col(0x8a8f96)); c.R(-1.6, -45, 0.5, 2.4, Col(0x8a8f96))
            c.seg(32.4, -17.2, 35.8, -18.4, 0.6, trim); c.RR(35.2, -20.8, 1.7, 4.4, 0.5, trim)
            c.R(22, -14.6, 0.4, 10, col.shade(0.72)); c.RR(24, -12.8, 2, 0.8, 0.3, trim)
            for q in 0..<3 { c.R(42, -9.2 + Double(q) * 1.1, 1.5, 0.4, Col(0x9a9a9a)) }
            c.R(-26.4, -5.6, 1, 5, trim); c.arcStroke(-20, -4.5, 6.4, PI, PI * 2, 0.9, col.shade(0.62)); c.arcStroke(33, -4.5, 6.4, PI, PI * 2, 0.9, col.shade(0.62))
            c.poly(Col(0xffffff, 0.22), [23.4, -20.6, 25, -20.6, 30.4, -15, 28.4, -15])
            roof = -38.4; px0 = -8

        case .classA:
            // a 34 ft Class A: one tall bus-shaped body with a flat face, a huge windshield and a long rear overhang
            let col = bodyPaint(Col(0xe6dfd0))
            let body: [Double] = [-59, -8, -59, -40, -56, -43, 52, -43, 57, -40.4, 59, -24, 59, -6.4, 54, -5, -52, -5]
            c.poly(col, body)
            // full-body paint first, so the windows and the door sit on top of it
            if rigPaintSeed < 0 || !livery(rigPaintSeed, -58, 56, -42, -5) {
                c.curve(-58, -12, -10, -17, 40, -30, 3, Col(0x7a4a2a))
                c.curve(-58, -16.4, -10, -21, 40, -34, 1.2, GOLD)
                c.curve(-58, -8.6, -10, -12, 58, -18, 1.4, Col(0x3a3230))
            }
            c.poly(GLASS, [53.4, -36.4, 57.4, -35.2, 58.6, -21.6, 53.4, -21.6])
            c.RR(42, -34.4, 10, 12.4, 1.2, GLASS)
            c.RR(-48, -33.4, 18, 10, 1.2, GLASS)
            c.RR(-22, -33.4, 16, 10, 1.2, GLASS)
            c.RR(2, -33.4, 14, 10, 1.2, GLASS)
            c.R(28.4, -34.4, 9, 28, col.shade(0.9)); c.RR(30.2, -32.4, 5.4, 8, 0.8, GLASS); c.R(29.4, -6, 7, 1.6, trim)
            // the basement doors
            c.R(-52, -16, 78, 0.5, col.shade(0.72))
            for i in 0..<5 { c.R(-52 + Double(i) * 16, -16, 0.5, 10.4, col.shade(0.72)) }
            c.R(-50, -42.4, 74, 2.2, Col(0x9a4a3a))
            c.RR(-34, -46.6, 13, 3.6, 1.2, Col(0xf7f7f4)); c.RR(8, -46.6, 13, 3.6, 1.2, Col(0xf7f7f4))
            c.dome(-8, -43, 3.2, Col(0xf7f7f4))
            c.seg(58.4, -33, 62.4, -31, 0.7, trim); c.RR(61.6, -33.4, 1.8, 5.4, 0.6, trim)
            c.RR(57, -12.4, 2.2, 3, 0.7, lamp); c.RR(-59.3, -26, 1.3, 10, 0.4, tail)
            c.R(54, -7, 5.4, 2, trim)
            wheel(-30, 5.6); wheel(40, 5.6)
            // motorhome details: a slide-out's outline, pulled day shades, step, grab bar and porch light,
            // marker lights, wipers, a satellite dome and dish, rear ladder, latches on the basement doors, hitch, flaps
            c.R(-50, -36, 22, 0.5, col.shade(0.66)); c.R(-50, -36, 0.5, 19.6, col.shade(0.66)); c.R(-28.4, -36, 0.5, 19.6, col.shade(0.66)); c.R(-50, -16.8, 22, 0.6, col.shade(0.6))
            c.R(-48, -33.4, 18, 2.6, Col(0xe8e2d0, 0.85)); c.R(-22, -33.4, 16, 2.6, Col(0xe8e2d0, 0.85)); c.R(2, -33.4, 14, 2.6, Col(0xe8e2d0, 0.85))
            c.R(30, -3.8, 6, 0.9, Col(0x8a8f96)); c.RR(35.4, -20.4, 1.2, 2.6, 0.4, trim); c.R(38.6, -27, 0.5, 11, Col(0xc8c8c4)); c.RR(39.2, -33.4, 1.4, 1.4, 0.4, lamp)
            for q in 0..<5 { c.RR(34 + Double(q) * 4, -43.7, 1.6, 0.8, 0.3, Col(0xf2a03a)) }
            c.RR(-57, -43.7, 1.6, 0.8, 0.3, tail); c.RR(-53, -43.7, 1.6, 0.8, 0.3, tail)
            c.seg(54.6, -22, 56.4, -31, 0.4, trim); c.seg(56.4, -22, 58, -29, 0.4, trim)
            c.arcFill(-46, -44.6, 3.2, PI * 0.9, PI * 1.9, Col(0xf7f7f4)); c.seg(-46, -44.6, -44, -47.6, 0.4, Col(0x8a8f96)); c.R(-46.6, -44.8, 1.2, 1.4, Col(0x8a8f96))
            c.R(-60.8, -38, 0.6, 30, Col(0xb8b8b4)); c.R(-62.4, -38, 0.6, 30, Col(0xb8b8b4)); for q in 0..<7 { c.R(-62.4, -36 + Double(q) * 4.4, 2.2, 0.5, Col(0xb8b8b4)) }
            for i in 0..<5 { c.RR(-45 + Double(i) * 16, -11.4, 1.8, 0.7, 0.2, trim) }
            c.R(-63, -7.2, 4, 1, trim); c.circ(-63.4, -7.4, 0.9, Col(0xb8b8b4))
            c.R(-37, -6.4, 1, 5.6, trim); c.R(33, -6.4, 1, 5.6, trim)
            for q in 0..<3 { c.R(56.4, -11 + Double(q) * 1.3, 2.4, 0.4, Col(0x9a9a9a)) }
            c.arcStroke(-30, -5.6, 7.4, PI, PI * 2, 1, col.shade(0.6)); c.arcStroke(40, -5.6, 7.4, PI, PI * 2, 1, col.shade(0.6))
            c.poly(Col(0xffffff, 0.22), [54, -36, 55.4, -35.6, 57.8, -22.4, 56, -22.4]); c.poly(Col(0xffffff, 0.2), [44, -34, 46.4, -34, 44.6, -22.6, 42.4, -22.6])
            roof = -43.4; px0 = -52
        }
        if kind != .tent {
            c.vfill(-rl / 2 + 2, -10, rl - 4, 5.4, [(0, Col(0xc8a878, 0)), (1, Col(0xc8a878, 0.3))])
            for i in 0..<panels {
                let x = px0 + Double(i) * 12
                c.RR(x, roof - 1.6, 11, 1.8, 0.4, Col(0x1c2f6b))
                c.R(x + 0.5, roof - 1.6, 10, 0.5, Col(0x7fa0e0, 0.8))
            }
        }
        // home at night: your windows lit warm, a curtain half drawn, someone's shadow now and then, light spilling on the ground
        if dark > 0.45 && rigPaintSeed < 0 {
            let k = min(1, (dark - 0.45) * 3)
            var wins: [(Double, Double, Double, Double)] = []
            switch kind {
            case .tent: c.poly(Col(0xffc070, 0.45 * k), [-13, 0, 0, -14, 13, 0])
            case .minivan: wins = [(-24.4, -23.4, 8.6, 7), (-13.6, -23.4, 10.2, 7)]
            case .van: wins = [(-12.5, -22, 11, 6.4), (-27.5, -22, 8, 6.4)]
            case .skoolie: for i in 0..<7 { wins.append((-45.4 + Double(i) * 8.4, -30.2, 6.6, 7.2)) }
            case .classB: wins = [(0.5, -27, 12, 8), (-29, -27, 15, 8)]
            case .classC: wins = [(-35, -29, 15, 8.4), (-14, -29, 12, 8.4), (5.2, -26.4, 5, 5), (24.6, -34.2, 7.4, 5)]
            case .classA: wins = [(-48, -33.4, 18, 10), (-22, -33.4, 16, 10), (2, -33.4, 14, 10), (30.2, -32.4, 5.4, 8)]
            }
            for (i, w) in wins.enumerated() {
                c.RR(w.0, w.1, w.2, w.3, 0.9, Col(0xffd890, 0.82 * k))
                c.R(w.0, w.1, w.2 * 0.22, w.3, Col(0xc87a3a, 0.55 * k)); c.R(w.0 + w.2 * 0.78, w.1, w.2 * 0.22, w.3, Col(0xc87a3a, 0.55 * k))
                c.R(w.0, w.1 + w.3 * 0.48, w.2, 0.4, Col(0x6a4a2a, 0.5 * k))
                if i == 1 && sin(NOW * 0.3) > 0.2 { c.circ(w.0 + w.2 * 0.5, w.1 + w.3 * 0.62, 1.6, Col(0x2a1c14, 0.6 * k)); c.R(w.0 + w.2 * 0.5 - 2.2, w.1 + w.3 * 0.78, 4.4, w.3 * 0.22, Col(0x2a1c14, 0.6 * k)) }
            }
            if kind != .tent { c.ell(4, 0.8, rl * 0.34, 1.8, Col(0xffd890, 0.16 * k)) }
        }
        c.restore()
        if dark > 0.3 && kind != .tent { lights.append((cx, base - 12 * s, 22 * s)) }
    }
    private func wheel(_ x: Double, _ r: Double) {
        c.circ(x, -r, r + 1.3, Col(0x15120f))
        for q in 0..<14 { let a = Double(q) / 14 * PI * 2; c.seg(x + cos(a) * (r + 0.5), -r + sin(a) * (r + 0.5), x + cos(a) * (r + 1.3), -r + sin(a) * (r + 1.3), 0.5, Col(0x2e2a26)) }
        c.circ(x, -r, r, TIRE)
        c.circ(x, -r, r * 0.62, Col(0x3a3836))
        c.circ(x, -r, r * 0.54, HUB)
        c.circ(x, -r, r * 0.4, HUB.shade(0.86))
        for q in 0..<5 { let a = Double(q) / 5 * PI * 2 - PI / 2; c.circ(x + cos(a) * r * 0.3, -r + sin(a) * r * 0.3, r * 0.07, Col(0x3a3836)) }
        c.circ(x, -r, r * 0.14, Col(0x55524e))
        c.arcStroke(x, -r, r * 0.47, PI * 1.1, PI * 1.6, 0.35, Col(0xffffff, 0.55))
        c.ell(x, -0.3, r * 0.7, 0.5, Col(0x000000, 0.25))
    }

    /// A bike, quad or side-by-side centred on `cx`, wheels on `base`. `rider` is a look index, or -1 for none.
    func toy(_ k: Int, _ cx: Double, _ base: Double, _ dir: Double, _ rider: Int, _ spin: Double, _ tint: Col? = nil) {
        if cx < -60 || cx > W + 60 { return }
        c.save()
        c.translate(cx, base)
        c.scale(dir, 1)
        let tl = TOYS[max(0, min(k, TOYS.count - 1))].len
        c.ell(sunLean * tl * 0.3 * dir, 0.4, tl * 0.5 * (1 + abs(sunLean) * 0.7), 1.4, Col(0x000000, shadowA))
        let dk = Col(0x22201e)
        let seat: [(Double, Double)] = [(-2.4, -10.6), (-2.4, -10.6), (-4, -11.4), (-1.6, -12.4), (-2, -7), (-3.4, -14.8), (-3.2, -19.4)]
        let sp = seat[max(0, min(k, 6))]
        // in the car the driver sits behind the glass, so draw them first
        if rider >= 0 && k == 4 { seated(sp.0, sp.1, rider, 1.0) }
        // knobby tread that turns with the wheel, and a flag on a whip for the dunes
        func knobs(_ wx: Double, _ wy: Double, _ r: Double) {
            for q in 0..<12 { let a = Double(q) / 12 * PI * 2 + spin; c.circ(wx + cos(a) * r, wy + sin(a) * r, 0.55, dk) }
            c.seg(wx - (r - 1.6) * cos(spin), wy - (r - 1.6) * sin(spin), wx + (r - 1.6) * cos(spin), wy + (r - 1.6) * sin(spin), 0.3, Col(0x8a8a86))
        }
        func whip(_ fx: Double, _ fy: Double, _ h: Double, _ col: Col) {
            let sw = sin(NOW * 5 + cx * 0.1) * 0.8
            c.seg(fx, fy, fx - 1.4 + sw * 0.3, fy - h, 0.25, Col(0x9a9a96))
            c.poly(col, [fx - 1.4 + sw * 0.3, fy - h, fx - 6.4, fy - h + 1.2 + sw, fx - 1.4 + sw * 0.2, fy - h + 2.6])
        }
        c.roundCaps(true)
        switch k {
        case 0, 1:
            // bicycle, or an e-bike with a battery on the down tube
            let fr = k == 0 ? Col(0xb5452f) : Col(0x2f6f8a)
            for wx in [-7.0, 7.0] {
                c.ellStroke(wx, -3.6, 3.4, 3.4, 1, dk)
                c.seg(wx - 2.6 * cos(spin), -3.6 - 2.6 * sin(spin), wx + 2.6 * cos(spin), -3.6 + 2.6 * sin(spin), 0.3, Col(0x9a9a96))
            }
            c.seg(-7, -3.6, -2, -10, 1.1, fr); c.seg(-2, -10, 5, -10.6, 1.1, fr); c.seg(5, -10.6, 7, -3.6, 1.1, fr)
            c.seg(-2, -10, 0, -4, 1.1, fr); c.seg(0, -4, -7, -3.6, 1.1, fr)
            if k == 1 { c.RR(-1.6, -9.6, 2.4, 5, 0.8, Col(0x3a3a3a)) }
            c.seg(-2, -10, -3, -12, 0.8, dk); c.R(-5, -12.6, 4, 1.2, dk)
            c.seg(5, -10.6, 5.6, -13.4, 0.8, dk); c.seg(4.4, -13.6, 7, -13.4, 0.8, dk)
            // spokes, hubs, chainring and pedals, fenders, and a basket or a pannier
            for wx in [-7.0, 7.0] {
                c.seg(wx - 2.6 * cos(spin + PI / 2), -3.6 - 2.6 * sin(spin + PI / 2), wx + 2.6 * cos(spin + PI / 2), -3.6 + 2.6 * sin(spin + PI / 2), 0.3, Col(0x9a9a96))
                c.circ(wx, -3.6, 0.7, Col(0x8a8f96)); c.arcStroke(wx, -3.6, 4.3, PI * 1.15, PI * 1.85, 0.5, fr.shade(0.8))
            }
            c.circ(0, -4, 1.3, Col(0x8a8f96)); c.seg(0, -5, -7, -4.3, 0.25, dk); c.seg(0, -3.1, -7, -3, 0.25, dk)
            c.seg(-1.5 * cos(spin), -4 - 1.5 * sin(spin), 1.5 * cos(spin), -4 + 1.5 * sin(spin), 0.5, dk)
            c.R(1.5 * cos(spin) - 0.8, -4 + 1.5 * sin(spin) - 0.3, 1.6, 0.6, dk)
            if k == 0 { c.RR(6.4, -15, 4.2, 3, 0.5, Col(0x8a6238)); for q in 0..<3 { c.R(6.8 + Double(q) * 1.3, -15, 0.3, 3, Col(0x5a3e22)) } }
            else { c.R(-10, -9.6, 6.4, 0.5, dk); c.RR(-9.8, -9.2, 4.2, 4.8, 0.8, Col(0xc8402e)); c.R(-9.8, -7.6, 4.2, 0.4, Col(0x8a2a1e)); c.circ(7.6, -12.2, 0.8, Col(0xfff2c0)) }
            c.circ(-10.4, -6.6, 0.6, Col(0xc8281e))
        case 2:
            // dirt bike: knobby tires, high fender, tank and long seat
            let red = Col(0xc8281e)
            for wx in [-8.0, 8.4] { c.circ(wx, -4, 4, dk); c.circ(wx, -4, 1.8, HUB) }
            c.seg(8.4, -4, 5.6, -13, 1.2, Col(0xb8b8b4))
            c.poly(red, [5, -12.6, 11, -11.6, 8, -10.4])
            c.poly(red, [-2, -10, 5, -12.6, 6, -9, -1, -7.6])
            c.R(-9, -11, 9, 1.6, dk)
            c.poly(Col(0xf4f4f0), [-12, -10.6, -6, -11.4, -8, -9])
            c.seg(-8, -4, -1, -7, 1.4, Col(0x6a6a6a)); c.seg(-1, -7, 4, -5, 1.2, Col(0x6a6a6a))
            c.seg(5.6, -13, 4.4, -15, 0.9, dk); c.seg(3, -15.2, 7, -15, 0.9, dk)
            knobs(-8, -4, 4); knobs(8.4, -4, 4)
            c.RR(-1.8, -7.8, 4.2, 3.6, 0.6, Col(0x4a4a4a)); c.R(-1.2, -7, 3, 0.4, Col(0x8a8a86)); c.R(-1.2, -6, 3, 0.4, Col(0x8a8a86))
            c.seg(-1, -5.4, -11.4, -8.6, 1.1, Col(0xa8a8a4)); c.seg(0, -4.6, -8, -4, 0.3, dk)
            c.seg(-4, -9.4, -6.4, -5, 0.7, GOLD); c.seg(9.4, -4, 6.6, -13, 0.6, Col(0x8a8a86))
            c.RR(8.4, -15, 2.8, 2.8, 0.4, Col(0xf4f4f0)); c.circ(9.8, -13.6, 0.7, dk)
        case 3:
            // quad: four fat wheels (two showing), fenders, racks front and back
            let body = Col(0x3a6a3a)
            for wx in [-8.4, 8.6] { c.circ(wx, -4.4, 4.4, dk); c.circ(wx, -4.4, 2, HUB) }
            c.poly(body, [-13, -8, -11, -11, -5, -11, -3, -8.4, 3, -8.4, 5, -11.4, 11, -11.4, 13, -8, 13, -6.6, -13, -6.6])
            c.R(-6, -12.6, 9, 2.2, dk)
            c.R(-13, -13, 6, 0.8, Col(0x2a2a2a)); c.R(7, -13.2, 6, 0.8, Col(0x2a2a2a))
            c.seg(4, -11.4, 3, -15, 0.9, dk); c.seg(1.6, -15.4, 5.4, -15, 0.9, dk)
            c.circ(13, -9.4, 0.9, Col(0xfff2c0))
            knobs(-8.4, -4.4, 4.4); knobs(8.6, -4.4, 4.4)
            c.seg(13, -6.8, 15.2, -9.4, 0.7, dk); c.seg(15.2, -9.4, 13.4, -11, 0.7, dk)
            c.RR(-12.8, -16, 5.4, 3, 0.6, Col(0xc8402e)); c.seg(-12.8, -14.6, -7.4, -14.6, 0.3, Col(0xf2c14e))
            c.R(-3, -7.6, 6, 0.9, dk); c.seg(-10.6, -11, -5.4, -11, 0.35, body.shade(1.35)); c.seg(5.4, -11.4, 10.6, -11.4, 0.35, body.shade(1.35))
            whip(-12, -13, 15, Col(0xf28a2a))
        case 4:
            // a small used SUV, the kind people tow behind a motorhome
            let body = tint ?? Col(0x6a7a5a)
            c.poly(body, [-23, -5, -23, -17, -20, -21, 6, -21, 12, -14, 21, -12.6, 23, -9.6, 23, -5])
            c.poly(GLASS.alpha(0.55), [-18, -19.6, -6, -19.6, -6, -14, -19, -14])
            c.poly(GLASS.alpha(0.55), [-4.6, -19.6, 5, -19.6, 10, -14, -4.6, -14])
            c.R(-5.6, -20, 1.2, 15, body.shade(0.8))
            c.R(-23, -9, 46, 1, body.shade(0.75))
            c.R(-23, -6.6, 46, 2, Col(0x2a2a2a))
            c.circ(-24.4, -12, 3.4, dk); c.circ(-24.4, -12, 1.6, HUB)
            c.R(-18, -22.4, 22, 1, dk)
            c.RR(21.4, -11.6, 1.8, 2, 0.6, Col(0xfff2c0))
            for wx in [-14.0, 14.0] { c.circ(wx, -4.6, 4.6, Col(0x15120f)); c.circ(wx, -4.6, 3.6, TIRE); c.circ(wx, -4.6, 1.8, HUB); c.circ(wx, -4.6, 0.6, TIRE); c.arcStroke(wx, -4.6, 5.5, PI, PI * 2, 0.8, body.shade(0.58)) }
            c.RR(9.8, -15.6, 1.9, 1.5, 0.4, dk); c.RR(-11, -12.6, 2, 0.7, 0.3, dk); c.RR(1.6, -12.6, 2, 0.7, 0.3, dk)
            c.RR(-23.4, -15.6, 1, 3.4, 0.3, Col(0xc8281e)); c.seg(23, -6, 27.4, -5.2, 0.6, Col(0x9a9a9a))
            c.poly(Col(0xffffff, 0.22), [-2, -19.4, 0, -19.4, 4.4, -14.2, 2.2, -14.2]); c.poly(Col(0xffffff, 0.2), [-15, -19.4, -13, -19.4, -14.6, -14.2, -16.6, -14.2])
            c.vfill(-22, -9.6, 44, 3.2, [(0, Col(0xc8a878, 0)), (1, Col(0xc8a878, 0.3))])
        case 5:
            // side-by-side: a stock utility side-by-side with half doors, a roof, a cargo bed and knobby tires
            let body = tint ?? Col(0x5a6a3a)
            for wx in [-12.0, 12.6] { c.circ(wx, -5.2, 5.2, dk); c.circ(wx, -5.2, 2.4, Col(0x4a4a4a)); c.circ(wx, -5.2, 1, HUB) }
            c.poly(body, [-19, -8, -19, -13.4, -8, -13.4, -7, -10.6, 9, -10.6, 12, -14.4, 18.6, -12.6, 19.6, -8])
            c.poly(body.shade(1.12), [-6.6, -10.6, 7, -10.6, 7, -15.4, -6.6, -15.4])
            c.R(-6.2, -15, 13, 0.8, body.shade(0.7))
            c.R(-19, -8, 39, 2.2, Col(0x2a2a2a))
            c.R(-19, -16.2, 10, 2.8, Col(0x3a3a3a))
            c.seg(-19, -16.2, -19, -13.4, 0.8, dk); c.seg(-9, -16.2, -9, -13.4, 0.8, dk)
            c.seg(-8, -10.6, -8, -26, 1.1, dk); c.seg(-8, -26, 8, -26, 1.1, dk); c.seg(8, -26, 12, -14.4, 1.1, dk)
            c.seg(0, -15.4, 0, -26, 0.8, dk)
            c.R(-9, -27.4, 18, 1.6, Col(0x2a2a2a))
            c.R(-5, -17, 3.6, 6.4, Col(0x1e1e1e))
            c.RR(17.4, -13.4, 2, 1.6, 0.6, Col(0xfff2c0))
            knobs(-12, -5.2, 5.2); knobs(12.6, -5.2, 5.2)
            c.seg(12.6, -5.2, 10, -11, 0.7, GOLD); c.seg(-12, -5.2, -10, -11, 0.7, GOLD)
            c.ellStroke(3.4, -14.8, 1.3, 1.8, 0.45, dk)
            c.RR(-17.6, -19.6, 5.2, 3.4, 0.5, Col(0x3a6ea5)); c.R(-17.6, -19.6, 5.2, 0.9, Col(0xf4f0e8)); c.RR(-11.6, -19.8, 2.4, 3.6, 0.4, Col(0xc8281e)); c.R(-11, -20.4, 1, 0.7, Col(0x2a2a2a))
            c.RR(19.2, -10.4, 1.7, 2.2, 0.3, dk); c.R(-6.4, -12.6, 13, 0.4, body.shade(0.6))
            whip(-18, -16, 20, Col(0xd8282e))
        default:
            // supercharged side-by-side: lifted on long-travel arms, light bar, hood scoop
            let red = Col(0xb8231a)
            for wx in [-15.0, 16.0] {
                c.seg(wx, -5.8, wx * 0.45, -12, 0.9, Col(0x6a6a6a))
                c.seg(wx, -5.8, wx * 0.5, -16, 1.2, GOLD)
                c.circ(wx, -5.8, 5.8, dk); c.circ(wx, -5.8, 2.6, Col(0x2a2a2a)); c.circ(wx, -5.8, 1.2, Col(0xb8b8b4))
            }
            c.poly(red, [-24, -11, -22, -17, -9, -17, -7, -14, 10, -14, 15, -18, 23, -16.4, 24, -11])
            c.R(-24, -11, 48, 2, Col(0x1e1e1e))
            c.poly(Col(0x2a2a2a), [12, -17.4, 17, -19, 18, -17.4])
            c.seg(-9, -14, -8, -31, 1.1, dk); c.seg(-8, -31, 9, -31, 1.1, dk); c.seg(9, -31, 15, -18, 1.1, dk)
            c.seg(0, -14, 0, -31, 0.9, dk)
            c.R(-4, -33.2, 12, 1.8, Col(0x2a2a2a)); c.R(-3.4, -33, 10.8, 1, Col(0xfff2c0))
            c.R(-22, -20, 9, 3, Col(0x4a4a4a))
            c.R(-6.4, -20, 4.4, 6, Col(0x2a2a2a))
            c.circ(23.6, -13.6, 1, Col(0xfff2c0))
            knobs(-15, -5.8, 5.8); knobs(16, -5.8, 5.8)
            c.circ(-25.4, -21, 3.6, dk); c.circ(-25.4, -21, 1.5, Col(0x4a4a4a))
            c.circ(1, -11.6, 1.9, Col(0xf4f4f0)); c.seg(-8.6, -22, 0, -31, 0.6, dk); c.seg(8.6, -24, 0, -14, 0.5, dk)
            c.poly(Col(0xf2c14e), [-20, -12.4, -10, -15.4, -10, -14.4, -20, -11.6])
            whip(-22, -20, 22, Col(0xf28a2a))
            if dark > 0.3 { lights.append((cx + dir * 26, base - 14, 26)) }
        }
        c.roundCaps(false)
        if rider >= 0 && k != 4 { seated(sp.0, sp.1, rider, k >= 5 ? 1.0 : 1.4) }
        // trail dirt splashed up the lower body, and dust rolling off the back when it's moving
        if k >= 2 {
            for q in 0..<9 { let sd = Double(q) + Double(k) * 9 + 5400; c.circ(-tl * 0.45 + hashN(sd) * tl * 0.9, -2.4 - hashN(sd + 1) * 4, 0.3 + hashN(sd + 2) * 0.4, Col(0x8a6a44, 0.45)) }
        }
        if spin != 0 {
            for q in 0..<4 {
                let p = (NOW * 2 + Double(q) / 4).truncatingRemainder(dividingBy: 1)
                c.circ(-tl * 0.5 - p * 14, -2 - p * 5, 1.2 + p * 3.4, Col(0xe0c8a0, 0.35 * (1 - p)))
            }
        }
        c.restore()
    }

    /// A rider sitting at (x, hip) in the current transform, facing right, hands forward.
    private func seated(_ x: Double, _ hip: Double, _ look: Int, _ reach: Double) {
        let lk = lookOf(look)
        let skin = lk.skin, shirt = lk.shirt, pants = lk.pants
        c.roundCaps(true)
        c.seg(x, hip, x + 4.4, hip - 0.4, 2.2, pants)
        c.seg(x + 4.4, hip - 0.4, x + 5, hip + 4.4, 2, pants.shade(0.85))
        c.RR(x - 2.6, hip - 8.6, 5.2, 9, 2, shirt)
        c.seg(x + 0.6, hip - 6.8, x + 4 + reach * 2, hip - 4.6, 1.5, shirt.shade(0.85))
        c.roundCaps(false)
        let hy = hip - 11.6
        let hair = hairOf(look)
        c.circ(x + 4.4 + reach * 2, hip - 4.6, 0.8, skin)
        c.ell(x + 6, hip + 4.6, 1.6, 0.75, Col(0x3a2a1e))
        c.R(x - 0.5, hy + 1.6, 1.4, 1.6, skin.shade(0.88))
        c.ell(x - 0.3, hy - 0.1, 1.9, 2.2, hair)
        c.ell(x + 0.4, hy, 2.0, 2.3, skin)
        c.poly(skin, [x + 2.1, hy - 0.3, x + 2.9, hy + 0.7, x + 2, hy + 0.9])
        c.R(x + 1.1, hy - 0.5, 0.6, 0.6, Col(0x2a1c14))
        c.R(x + 1.1, hy + 1.3, 0.8, 0.22, Col(0x8a4a3a))
        // a helmet on the bikes and quads, the usual hat otherwise
        if reach > 1.2 {
            c.dome(x + 0.3, hy + 0.2, 2.7, Col(0x2a2a2a))
            c.R(x + 1.2, hy - 1, 2, 1, Col(0x5a8aaa))
        } else {
            c.dome(x + 0.3, hy - 1.1, 2.1, lk.hat == 4 ? hair : lk.hatCol)
            if lk.hat != 4 && lk.hat != 1 { c.ell(x + 0.7, hy - 1.2, 3.6, 0.55, lk.hatCol.shade(0.9)) }
        }
        // an ear, a light in the eye, a shaded side to the shirt, a belt, the knee catching the light, the shoe's sole
        c.circ(x - 0.4, hy + 0.3, 0.55, skin.shade(0.84))
        c.R(x + 1.35, hy - 0.45, 0.2, 0.2, Col(0xffffff, 0.8))
        c.RR(x - 2.6, hip - 8.6, 1.6, 9, 0.8, Col(0x000000, 0.1))
        c.R(x - 2.6, hip - 0.9, 5.2, 0.8, Col(0x2a1c14, 0.7))
        c.circ(x + 4.4, hip - 0.4, 1.15, pants.shade(1.12))
        c.R(x + 4.5, hip + 5.1, 3.1, 0.35, Col(0x1c1410, 0.6))
        if reach > 1.2 { c.R(x + 1.6, hy - 0.8, 1.2, 0.3, Col(0xffffff, 0.5)) }
    }


    /// A wheel drawn in screen space, outside a rig's own transform.
    private func wheelAt(_ x: Double, _ base: Double, _ r: Double) {
        c.circ(x, base - r, r + 1, Col(0x15120f))
        c.circ(x, base - r, r, TIRE)
        c.circ(x, base - r, r * 0.5, HUB)
        c.circ(x, base - r, r * 0.2, Col(0x8a8a88)); c.arcStroke(x, base - r, r * 0.78, PI * 1.1, PI * 1.6, max(0.3, r * 0.12), Col(0xffffff, 0.16))
    }

    /// Colours and headwear for a look: 0–3 are the player looks; higher numbers are townsfolk, each a little different.
    private func lookOf(_ look: Int) -> (skin: Col, shirt: Col, pants: Col, hat: Int, hatCol: Col) {
        if look >= 0 && look < 4 {
            return (SKINS[look], SHIRTS[look], PANTS[look], look, [Col(0xd9c07a), Col(0x8a3a5a), Col(0x2f4f7a), Col(0xefe6cf)][look])
        }
        let h = Double(look) * 1.618
        let skins = [Col(0xf0c8a0), Col(0xd9a37a), Col(0xc48a62), Col(0xa8744c), Col(0x8a5a3a), Col(0x6a4430)]
        let shirts = [Col(0xb5452f), Col(0x4a5a6e), Col(0x3f8f8a), Col(0xd9c9a8), Col(0x7a4a8a), Col(0xe2a03a), Col(0x2f6a4a), Col(0xf4f1ea), Col(0x3a6ea5), Col(0xc85a7a), Col(0x5a5a5e)]
        let pants = [Col(0x3d4a66), Col(0x2c2c30), Col(0x7a6a4e), Col(0x5a6a7a), Col(0x8a7a5a)]
        let hats = [Col(0xd9c07a), Col(0x8a3a5a), Col(0x2f4f7a), Col(0xefe6cf), Col(0x3a2a1e), Col(0x8a6a3a), Col(0xb5452f), Col(0x6a5a4a)]
        func pick(_ a: [Col], _ s: Double) -> Col { return a[Int(hashN(h + s) * Double(a.count)) % a.count] }
        return (pick(skins, 1), pick(shirts, 2), pick(pants, 3), Int(hashN(h + 4) * 6) % 6, pick(hats, 5))
    }

    /// The hair colour that goes with a look.
    private func hairOf(_ look: Int) -> Col {
        if look >= 0 && look < 4 { return [Col(0x3a2a1e), Col(0x6a3a22), Col(0x2a1c14), Col(0xd8d8d4)][look] }
        return [Col(0x2a1c14), Col(0x4a3220), Col(0x6a4a2a), Col(0xa8843e), Col(0xc8c8c4), Col(0x8a8a88), Col(0xe8e4dc)][Int(hashN(Double(look) + 9) * 7) % 7]
    }
    /// A person, side-on: shoes, legs that bend at the knee, a torso with shoulders and a waist, two arms with hands,
    /// a neck, and a head with a face. Build, sleeves, shorts, hair, beards and glasses vary by look.
    func person(_ x: Double, _ base: Double, _ look: Int, _ face: Double, _ ph: Double, _ moving: Bool) {
        if x < -20 || x > W + 20 { return }
        let lk = lookOf(look)
        let skin = lk.skin, shirt = lk.shirt, pants = lk.pants
        let hl = Double(look)
        let build = 0.88 + hashN(hl + 21) * 0.34
        let belly = hashN(hl + 22) > 0.62 ? 0.5 + hashN(hl + 23) * 0.9 : 0.0
        let shorts = hashN(hl + 24) < 0.28
        let longSleeve = hashN(hl + 25) < 0.45
        let longHair = look < 4 ? look == 1 : hashN(hl + 26) < 0.36
        let beard = !longHair && hashN(hl + 27) < 0.3
        let glasses = hashN(hl + 28) < 0.24
        let hair = hairOf(look)
        let shoe = [Col(0x3a2a1e), Col(0x2a2a2e), Col(0x8a6a4a), Col(0xe8e4dc)][Int(hashN(hl + 29) * 4) % 4]
        let s = moving ? sin(ph) : 0.0
        let bob = moving ? abs(sin(ph)) * 0.45 : sin(NOW * 2 + hl) * 0.15
        let hip = base - 9.4
        let sh = hip - 7.4 - bob
        c.ell(x + sunLean * 6, base + 0.4, 4 + abs(sunLean) * 6, 1, Col(0x000000, shadowA * 0.9))
        c.roundCaps(true)
        // legs: thigh to knee, shin to ankle, the trailing foot lifting off the ground
        func leg(_ a: Double, _ shade: Double) {
            let kx = x + a * 2.0 + face * 0.25, ky = hip + 4.7
            let back = a * face < 0
            let fx = x + a * 3.5, fy = base - 0.5 - (back && moving ? abs(a) * 0.9 : 0)
            c.seg(x, hip, kx, ky, 2.2, pants.shade(shade))
            c.seg(kx, ky, fx, fy, 1.8, (shorts ? skin : pants).shade(shade))
            c.ell(fx + face * 0.8, fy + 0.1, 1.6, 0.75, shoe.shade(shade))
            // a dark sole, a turned-up cuff or a sock above the shoe
            c.R(fx + face * 0.8 - 1.5, fy + 0.5, 3, 0.35, Col(0x1c1410, 0.6))
            if shorts { c.R(fx - 0.8, fy - 1.9, 1.6, 0.9, Col(0xf4f1ea).shade(shade)) } else { c.R(fx - 1, fy - 1.3, 2, 0.4, pants.shade(shade * 0.72)) }
        }
        func arm(_ a: Double, _ shade: Double) {
            let ex = x + a * 1.5 - face * 0.3, ey = sh + 3.6
            let hx0 = x + a * 3.0 + face * 0.6, hy0 = sh + 6.8 - abs(a) * 0.5
            c.seg(x, sh + 0.8, ex, ey, 1.7, shirt.shade(shade))
            c.seg(ex, ey, hx0, hy0, 1.4, (longSleeve ? shirt : skin).shade(shade))
            c.circ(hx0, hy0, 0.8, skin.shade(shade))
            // a buttoned cuff on a long sleeve; on a bare arm, sometimes a watch
            let wx0 = hx0 - (hx0 - ex) * 0.28, wy0 = hy0 - (hy0 - ey) * 0.28
            if longSleeve { c.circ(wx0, wy0, 0.8, shirt.shade(shade * 0.76)) }
            else if hashN(hl + 36) < 0.3 { c.circ(wx0, wy0, 0.75, Col(0x2a2a2e)); c.circ(wx0, wy0, 0.35, Col(0xc8d8e8)) }
        }
        leg(-s, 0.78)
        arm(-s, 0.8)
        leg(s, 1)
        c.roundCaps(false)
        // torso: shoulders wider than the waist, a belly on some, a belt, the shirt's own details
        let hw = 2.5 * build
        c.poly(shirt, [x - hw, sh + 1, x - hw + 0.9, sh, x + hw - 0.9, sh, x + hw, sh + 1, x + hw * 0.84 + face * belly, hip - 2.6, x + hw * 0.8, hip + 0.4, x - hw * 0.8, hip + 0.4, x - hw * 0.84, hip - 2.6])
        c.circ(x - hw + 0.9, sh + 0.9, 0.9, shirt); c.circ(x + hw - 0.9, sh + 0.9, 0.9, shirt)
        c.poly(shirt.shade(0.88), [x - face * hw, sh + 1, x - face * hw * 0.84, hip - 2.6, x - face * hw * 0.8, hip + 0.4, x - face * hw * 0.3, hip + 0.4, x - face * hw * 0.4, sh + 1])
        switch Int(hashN(hl + 30) * 5) % 5 {
        case 0: c.R(x + face * 0.7 - 0.12, sh + 1.6, 0.25, 5.6, shirt.shade(0.75)); for q in 0..<3 { c.R(x + face * 0.7 - 0.25, sh + 2.4 + Double(q) * 1.6, 0.5, 0.4, shirt.shade(0.6)) }
        case 1: for q in 0..<3 { c.R(x - hw * 0.84, sh + 2 + Double(q) * 1.9, hw * 1.68, 0.5, shirt.shade(1.22)) }
        case 2: c.R(x + face * 0.4, sh + 2.4, 1.5, 1.4, shirt.shade(0.84))
        case 3: c.poly(shirt.shade(0.7), [x - hw * 0.8, sh + 0.4, x - hw * 0.3, sh + 0.2, x - hw * 0.2, hip + 0.4, x - hw * 0.8, hip + 0.4]); c.poly(shirt.shade(0.7), [x + hw * 0.8, sh + 0.4, x + hw * 0.3, sh + 0.2, x + hw * 0.2, hip + 0.4, x + hw * 0.8, hip + 0.4])
        default: break
        }
        c.poly(skin.shade(0.94), [x - 0.9 + face * 0.4, sh, x + 0.9 + face * 0.4, sh, x + face * 0.7, sh + 1.5])
        // the collar turned at the neck, and the shadow the chin throws
        c.seg(x - 1.1 + face * 0.4, sh - 0.1, x + face * 0.7, sh + 1.5, 0.35, shirt.shade(1.2)); c.seg(x + 1.1 + face * 0.4, sh - 0.1, x + face * 0.7, sh + 1.5, 0.35, shirt.shade(1.2))
        c.R(x - 0.8 + face * 0.4, sh, 1.6, 0.4, Col(0x000000, 0.14))
        let extra = hashN(hl + 31)
        if extra < 0.16 {
            // a day pack
            c.RR(x - face * (hw + 2.2) - 1.4, sh + 0.8, 2.8, 5.6, 1, shirt.shade(0.55)); c.R(x - face * hw * 0.5 - 0.2, sh + 0.2, 0.5, 5, shirt.shade(0.55))
        } else if extra < 0.3 {
            // a bag on a long strap
            c.seg(x - hw * 0.7, sh + 0.4, x + hw * 0.7, hip - 0.4, 0.4, Col(0x5a3a22)); c.RR(x + face * hw * 0.5 - 1.6, hip - 1, 3.2, 2.8, 0.8, Col(0x7a4a2a))
        } else if extra < 0.38 {
            // a camera round the neck
            c.seg(x - 0.8, sh, x + face * 0.6, sh + 3.4, 0.25, Col(0x1c1a1a)); c.RR(x + face * 0.6 - 1, sh + 3, 2, 1.5, 0.3, Col(0x1c1a1a)); c.circ(x + face * 0.6, sh + 3.8, 0.5, Col(0x6a8aa8))
        }
        if !longSleeve && hashN(hl + 32) < 0.2 { c.R(x + face * 0.2, sh + 4.4, 1.2, 0.4, Col(0x2e4a5a, 0.5)) }
        c.R(x - hw * 0.84, hip - 0.9, hw * 1.68, 0.3, shirt.shade(0.7))
        c.RR(x - hw * 0.8, hip - 0.2, hw * 1.6, 1.9, 0.6, pants)
        if shorts { c.R(x - hw * 0.8, hip + 4.4, hw * 1.6, 0.4, pants.shade(0.75)) }
        else { c.R(x - 0.15, hip + 1.6, 0.3, 3, pants.shade(0.8)) }
        c.R(x - hw * 0.8, hip - 0.4, hw * 1.6, 0.7, Col(0x2a1c14, 0.75)); c.R(x + face * 0.5 - 0.4, hip - 0.5, 0.8, 0.9, Col(0xc8b060))
        // neck, the near arm, then the head
        c.R(x - 0.7 + face * 0.3, sh - 1.3, 1.4, 1.8, skin.shade(0.88))
        c.roundCaps(true)
        arm(s, 1)
        c.roundCaps(false)
        let hx = x + face * 0.5, hy = sh - 3.2
        if longHair { c.ell(hx - face * 1.3, hy + 1.6, 1.5, 3.6, hair) }
        c.ell(hx - face * 0.7, hy - 0.1, 1.9, 2.2, hair)
        c.ell(hx, hy, 2.0, 2.3, skin)
        c.circ(hx - face * 0.6, hy + 0.3, 0.55, skin.shade(0.84))
        c.poly(skin, [hx + face * 1.7, hy - 0.3, hx + face * 2.5, hy + 0.7, hx + face * 1.6, hy + 0.9])
        // a little colour in the cheek
        c.circ(hx + face * 0.5, hy + 0.8, 0.65, Col(0xe07a6a, 0.22))
        // eyes that blink now and then, a light in them, a shine on the hair
        let blink = sin(NOW * 0.9 + hl * 3.1) > 0.985
        c.R(hx + face * 1.0 - 0.3, hy - (blink ? 0.3 : 0.5), 0.6, blink ? 0.18 : 0.6, Col(0x2a1c14))
        if !blink { c.R(hx + face * 1.0 - 0.05, hy - 0.45, 0.2, 0.2, Col(0xffffff, 0.8)) }
        c.ell(hx - face * 0.9, hy - 1.3, 0.9, 0.45, hair.shade(1.3))
        c.R(hx + face * 1.0 - 0.5, hy - 1.2, 1, 0.25, hair.shade(0.8))
        c.R(hx + face * 1.1 - 0.4, hy + 1.3, 0.8, 0.22, Col(0x8a4a3a))
        if beard { c.ell(hx + face * 0.6, hy + 1.7, 1.6, 1.1, hair); c.R(hx + face * 1.1 - 0.4, hy + 1.3, 0.8, 0.2, Col(0x6a3a2e)) }
        if longHair && hashN(hl + 33) < 0.45 { c.curve(hx - face * 1.8, hy - 0.6, hx - face * 3.6, hy + 0.6, hx - face * 3 + sin(NOW * 3 + hl) * 0.4, hy + 3.4, 1, hair) }
        if !beard && hashN(hl + 34) < 0.16 { c.R(hx + face * 0.9 - 0.5, hy + 0.9, 1.1, 0.35, hair) }
        c.circ(hx + face * 0.5, hy + 0.7, 0.55, Col(0xd8684a, 0.18))
        if !glasses && hashN(hl + 35) < 0.22 { c.RR(hx + face * 1.1 - 0.9, hy - 0.8, 1.8, 0.9, 0.3, Col(0x1c1a1a)); c.seg(hx + face * 0.3, hy - 0.5, hx - face * 0.7, hy - 0.2, 0.2, Col(0x1c1a1a)) }
        if glasses { c.ellStroke(hx + face * 1.1, hy - 0.3, 0.75, 0.65, 0.2, Col(0x1c1a1a)); c.seg(hx + face * 0.4, hy - 0.4, hx - face * 0.7, hy - 0.2, 0.2, Col(0x1c1a1a)) }
        let hc = lk.hatCol
        switch lk.hat {
        case 0:     // straw hat
            c.dome(hx, hy - 1.2, 2.1, hc)
            c.ell(hx, hy - 1.2, 4.1, 0.75, hc.shade(0.92))
            c.R(hx - 2.1, hy - 1.9, 4.2, 0.5, hc.shade(0.7))
        case 1:     // beanie
            c.dome(hx - face * 0.1, hy - 0.5, 2.2, hc); c.R(hx - 2.2 - face * 0.1, hy - 0.9, 4.4, 0.8, hc.shade(0.85))
        case 2:     // ball cap
            c.dome(hx, hy - 0.9, 2.15, hc)
            c.R(face > 0 ? hx + 1.2 : hx - 4.2, hy - 1.3, 3, 0.7, hc.shade(0.85))
        case 3:     // grey hair and a wide sun hat
            c.ell(hx, hy - 1.9, 4.6, 0.8, hc)
            c.dome(hx, hy - 1.9, 1.9, hc); c.R(hx - 1.9, hy - 2.5, 3.8, 0.5, hc.shade(0.75))
        case 4:     // just hair
            c.dome(hx - face * 0.2, hy - 0.5, 2.15, hair)
            c.poly(hair, [hx + face * 1.2, hy - 1.6, hx + face * 2.1, hy - 0.9, hx + face * 1.2, hy - 0.5])
        default:    // cowboy hat
            c.dome(hx, hy - 1.7, 1.9, hc)
            c.ell(hx, hy - 1.5, 4.4, 0.7, hc.shade(0.9))
            c.R(hx - 4.6, hy - 2.4, 0.9, 1.1, hc.shade(0.9)); c.R(hx + 3.7, hy - 2.4, 0.9, 1.1, hc.shade(0.9))
            c.R(hx - 1.9, hy - 2.2, 3.8, 0.45, Col(0x2a1c14))
        }
        // what folks carry around town and camp: a daypack, a walking stick, a mug, a rock bucket, a little dog on a leash, a camera
        if look >= 4 {
            let kit = hashN(hl + 41)
            let hx1 = x + face * 3.2, hy1 = sh + 6.6
            if kit < 0.1 {
                c.RR(x - face * 3.4, sh + 0.6, 2.4, 5.4, 0.8, [Col(0x3a5a3a), Col(0xb5452f), Col(0x2f4f7a)][Int(hashN(hl + 42) * 3) % 3])
                c.seg(x - face * 1.4, sh + 0.8, x - face * 1, sh + 4, 0.4, Col(0x1c1a1a))
            } else if kit < 0.18 {
                c.seg(hx1, hy1 - 1, x + face * 4.6 + s * 0.8, base, 0.6, Col(0x8a6a44))
            } else if kit < 0.26 {
                c.RR(hx1 - 0.7, hy1 - 2.2, 1.6, 2, 0.4, [Col(0xf4f1ea), Col(0x2a5a8a), Col(0xc8281e)][Int(hashN(hl + 43) * 3) % 3])
                if !moving { c.circ(hx1 + 0.1, hy1 - 3.4 - (NOW * 0.8 + hl).truncatingRemainder(dividingBy: 1) * 2, 0.5, Col(0xffffff, 0.25)) }
            } else if kit < 0.33 {
                c.RR(hx1 - 1.6, hy1 - 0.4, 3.2, 3.6, 0.5, Col(0xe8702a)); c.curve(hx1 - 1.4, hy1 - 0.2, hx1, hy1 - 2, hx1 + 1.4, hy1 - 0.2, 0.3, Col(0x8a8f96))
                for q in 0..<3 { c.circ(hx1 - 0.8 + Double(q) * 0.8, hy1 - 0.6, 0.6, [Col(0xa8a49a), Col(0xc84a3a), Col(0xe8e0d0)][q]) }
            } else if kit < 0.41 {
                let dx = x + face * 10, db = base
                let fur = [Col(0xf4f0e8), Col(0x3a2a1e), Col(0xc8a070), Col(0x8a8a88)][Int(hashN(hl + 44) * 4) % 4]
                let st = moving ? sin(ph * 1.6) : 0
                c.curve(hx1, hy1, (hx1 + dx) / 2, hy1 + 3, dx - face * 1.2, db - 3, 0.3, Col(0xc8281e))
                c.ell(dx, db - 2.6, 2.2, 1.2, fur); c.circ(dx + face * 2.2, db - 3.6, 1, fur); c.ell(dx + face * 2.4, db - 4.6, 0.4, 0.8, fur.shade(0.8))
                c.circ(dx + face * 2.8, db - 3.8, 0.25, Col(0x1c1a1a))
                c.seg(dx - face * 2, db - 3, dx - face * 3, db - 4.2 + sin(NOW * 12) * 0.5, 0.5, fur)
                for k in 0..<4 { let lx = dx - 1.4 + Double(k) * 0.9; c.seg(lx, db - 1.8, lx + st * (k % 2 == 0 ? 0.6 : -0.6), db, 0.45, fur.shade(0.9)) }
            } else if kit < 0.46 {
                c.seg(x - face * 0.6, sh + 0.4, x + face * 1.6, sh + 4.4, 0.3, Col(0x1c1a1a)); c.RR(x + face * 1.2 - 1.2, sh + 4.2, 2.4, 1.6, 0.3, Col(0x2a2a2e)); c.circ(x + face * 1.2 + face * 0.8, sh + 5, 0.5, Col(0x5a6a7a))
            }
        }
    }

    private func fire(_ x: Double, _ base: Double) {
        c.ell(x, base, 7, 1.9, Col(0x2e2824))
        c.ell(x, base - 0.2, 4.6, 1.1, Col(0x5a5048))
        for i in 0..<7 {
            let sx = x - 6.3 + Double(i) * 2.1, sy = base + (i % 2 == 0 ? 0.7 : -0.3), sr = 1.1 + hashN(Double(i) + 61) * 0.5
            c.circ(sx, sy, sr, [Col(0x7a7068), Col(0x8a7a6a), Col(0x6a6460)][i % 3]); c.circ(sx - 0.3, sy - 0.4, sr * 0.45, Col(0xb0a498, 0.7))
        }
        c.seg(x - 4.4, base - 0.4, x + 3.6, base - 2.6, 1.5, Col(0x3a2416)); c.seg(x + 4.4, base - 0.4, x - 3.6, base - 2.6, 1.5, Col(0x4a2e1c))
        c.circ(x + 3.6, base - 2.6, 0.8, Col(0xff8a3a, 0.7 + 0.3 * sin(NOW * 5))); c.circ(x - 3.6, base - 2.6, 0.8, Col(0xff8a3a, 0.7 + 0.3 * sin(NOW * 4 + 1)))
        for i in 0..<3 {
            let d = Double(i)
            let fl = sin(NOW * (9 + d * 3) + d * 2) * 1.2
            let fh = 7 + sin(NOW * (7 + d * 2) + d) * 2 - d * 1.4
            c.poly(i == 0 ? Col(0xe2562a) : (i == 1 ? Col(0xf2982e) : Col(0xffe07a)), [x - 3 + d, base - 0.5, x + fl, base - fh, x + 3 - d, base - 0.5])
        }
        // a bed of coals breathing under the logs, a white-hot heart to the flame, firelight on the ground around it
        for q in 0..<6 { c.circ(x - 3.2 + Double(q) * 1.3, base - 0.7, 0.5, Col(0xff5a2a, 0.55 + 0.45 * sin(NOW * 3 + Double(q) * 1.7))) }
        c.poly(Col(0xfff8d8, 0.85), [x - 1.1, base - 0.5, x + sin(NOW * 11) * 0.5, base - 3.6 - sin(NOW * 8) * 0.6, x + 1.1, base - 0.5])
        c.ell(x, base + 0.6, 15, 2.6, Col(0xff9a4a, 0.1 + 0.04 * sin(NOW * 7)))
        for q in 0..<7 {
            let dq = Double(q)
            let p = (NOW * (0.45 + hashN(dq + 71) * 0.3) + dq * 0.17).truncatingRemainder(dividingBy: 1)
            c.circ(x + sin(dq * 2.3 + NOW * 1.4) * (1 + p * 4), base - 6 - p * 18, 0.45 * (1 - p * 0.5), Col(0xffb050, 1 - p))
        }
        for q in 0..<4 {
            let dq = Double(q)
            let p = (NOW * 0.16 + dq * 0.25).truncatingRemainder(dividingBy: 1)
            c.ell(x + sin(dq * 1.7 + NOW * 0.5) * 3 * p + p * 5, base - 12 - p * 26, 2 + p * 5, 1.6 + p * 3.4, Col(0xb8b0a8, 0.13 * (1 - p)))
        }
        lights.append((x, base - 5, 46 + sin(NOW * 8) * 3))
    }

    private func canopy(_ x: Double, _ half: Double, _ top: Col, _ trim: Col) {
        // pooled shade under it, weights on the legs, a striped top with a lit ridge, a scalloped valance
        c.ell(x, GY + 0.6, half * 0.95, 1.6, Col(0x000000, 0.14))
        c.seg(x - half + 3, GY, x - half + 3, GY - 27, 1, Col(0xdddddd))
        c.seg(x + half - 3, GY, x + half - 3, GY - 27, 1, Col(0xdddddd))
        c.RR(x - half + 1.8, GY - 2, 2.4, 2, 0.5, Col(0x8a8a88)); c.RR(x + half - 4.2, GY - 2, 2.4, 2, 0.5, Col(0x8a8a88))
        c.poly(top, [x - half, GY - 27, x - half + 9, GY - 37, x + half - 9, GY - 37, x + half, GY - 27])
        for q in stride(from: 1, to: 9, by: 2) {
            let u0 = Double(q) / 9, u1 = Double(q + 1) / 9
            c.poly(top.shade(0.86), [x - half + 2 * half * u0, GY - 27, x - half + 9 + (2 * half - 18) * u0, GY - 37, x - half + 9 + (2 * half - 18) * u1, GY - 37, x - half + 2 * half * u1, GY - 27])
        }
        c.R(x - half + 9, GY - 37.4, half * 2 - 18, 0.8, top.shade(1.2))
        c.R(x - half, GY - 27, half * 2, 3, trim)
        var scx = x - half + 1.5
        while scx < x + half - 0.5 { c.arcFill(scx, GY - 24.1, 1.5, 0, PI, trim); scx += 3 }
        c.R(x - half, GY - 24.3, half * 2, 0.4, Col(0x000000, 0.12))
    }
    private func gem(_ x: Double, _ y: Double, _ r: Double, _ col: Col) {
        c.poly(col, [x - r, y, x - r * 0.4, y - r * 1.3, x + r * 0.5, y - r * 1.1, x + r, y])
        c.poly(col.shade(1.35), [x - r * 0.4, y - r * 1.3, x, y - r * 0.4, x - r, y])
        // a third facet in shade, a dark girdle along the base, and now and then a star of light off the crown
        c.poly(col.shade(0.75), [x + r * 0.5, y - r * 1.1, x + r, y, x, y - r * 0.4])
        c.R(x - r, y - 0.1, r * 2, max(0.2, r * 0.1), col.shade(0.55))
        if sin(NOW * 3 + x * 0.7) > 0.85 {
            c.R(x - r * 0.9, y - r * 1.3 - 0.1, r, 0.2, Col(0xffffff, 0.9)); c.R(x - r * 0.4 - 0.1, y - r * 1.8, 0.2, r, Col(0xffffff, 0.9))
        }
    }
    /// The rest of the town's RV parks: each a short frontage with its sign, a fence or wall, and rigs parked in rows behind it.
    private func parkRow(_ names: [String], _ x0: Double) {
        let boards: [Col] = [Col(0x2f6a5a), Col(0x8a3030), Col(0x2e4a7a), Col(0x5a4a3a), Col(0xb5651d), Col(0x3a3a3e), Col(0xf4f1ea)]
        let kinds: [RigKind] = [.classA, .classC, .van, .classB, .classA, .classC]
        for (k, name) in names.enumerated() {
            let d = Double(k) + x0 * 0.01
            let x = x0 + 55 + Double(k) * 110 - cam
            if x < -80 || x > W + 80 { continue }
            let sh = 1 - dark * 0.5
            // rigs in two rows behind the frontage
            for q in 0..<3 { let rx = x - 34 + Double(q) * 34
                if hashN(d * 3 + Double(q)) < 0.5 { rig(kinds[Int(hashN(d + Double(q) * 5) * 6) % 6], rx, GY - 9, 1, q % 2 == 0 ? 1 : -1, 0.42) } else { camper(Int(hashN(d + Double(q) * 9) * 3), rx, GY - 9, q % 2 == 0 ? 1 : -1, d * 7 + Double(q), 0.42) } }
            let style = Int(hashN(d + 4) * 3)
            if style != 1 { palm(x - 46, GY + 1, 34 + hashN(d + 5) * 16, d + 6) }
            if style != 0 { mesquite(x + 44, GY + 1, d + 8, 0.8) }
            for q in 0..<2 { let rx = x - 22 + Double(q) * 44
                if hashN(d * 5 + Double(q) + 2) < 0.55 { rig(kinds[Int(hashN(d + Double(q) * 11 + 1) * 6) % 6], rx, GY, 1, q == 0 ? 1 : -1, 0.6) } else { camper(Int(hashN(d + Double(q) * 13) * 3), rx, GY, q == 0 ? 1 : -1, d * 11 + Double(q), 0.6) } }
            // the frontage: block wall, split rail or chain link, with the drive left open
            if style == 0 {
                c.R(x - 52, GY - 6, 40, 6, Col(0xc9a87a).shade(sh)); c.R(x + 12, GY - 6, 40, 6, Col(0xc9a87a).shade(sh))
                for j in 0..<5 { c.R(x - 52 + Double(j) * 10, GY - 6, 0.5, 6, Col(0xa8885a).shade(sh)); c.R(x + 12 + Double(j) * 10, GY - 6, 0.5, 6, Col(0xa8885a).shade(sh)) }
            } else if style == 1 {
                for j in 0..<5 { c.R(x - 52 + Double(j) * 10, GY - 6, 1, 6, Col(0x8a6a48).shade(sh)); c.R(x + 12 + Double(j) * 10, GY - 6, 1, 6, Col(0x8a6a48).shade(sh)) }
                c.R(x - 52, GY - 5, 41, 0.8, Col(0x9a7a58).shade(sh)); c.R(x - 52, GY - 2.6, 41, 0.8, Col(0x9a7a58).shade(sh)); c.R(x + 12, GY - 5, 41, 0.8, Col(0x9a7a58).shade(sh)); c.R(x + 12, GY - 2.6, 41, 0.8, Col(0x9a7a58).shade(sh))
            } else {
                c.R(x - 52, GY - 7, 40, 7, Col(0xb8bcc0, 0.3)); c.R(x + 12, GY - 7, 40, 7, Col(0xb8bcc0, 0.3))
                c.R(x - 52, GY - 7, 40, 0.5, Col(0x8a8f96)); c.R(x + 12, GY - 7, 40, 0.5, Col(0x8a8f96))
                for j in 0..<5 { c.R(x - 52 + Double(j) * 10, GY - 7, 0.5, 7, Col(0x8a8f96)); c.R(x + 12 + Double(j) * 10, GY - 7, 0.5, 7, Col(0x8a8f96)) }
            }
            // a small office on some, with an OFFICE shingle and a propane tank
            if hashN(d + 14) < 0.45 {
                facade(x + 16, GY - 15, 20, 15, Col(0xe2d0ac)); c.poly(Col(0x7a4a34).shade(sh), [x + 14, GY - 15, x + 26, GY - 20, x + 38, GY - 15])
                doorway(x + 19, GY - 10, 5, 10, Col(0x6a4a2e)); pane(x + 27, GY - 11, 7, 5)
                c.RR(x + 39, GY - 5, 8, 4, 2, Col(0xf4f1ea).shade(sh))
            }
            // the sign, up on two posts
            let bw = Double(name.count) * 2.25 + 8
            let bc = boards[Int(hashN(d + 16) * 7) % 7]
            let sy = GY - 34 - hashN(d + 17) * 8
            c.R(x - bw / 2 + 3, sy, 1, GY - sy, Col(0x5a4a3a).shade(sh)); c.R(x + bw / 2 - 4, sy, 1, GY - sy, Col(0x5a4a3a).shade(sh))
            c.RR(x - bw / 2, sy - 5, bw, 10, 1.5, bc.shade(sh)); c.RR(x - bw / 2 + 0.8, sy - 4.2, bw - 1.6, 8.4, 1, Col(0xffffff, 0.12))
            g.text(name, x, sy, 3.5, bc.r > 0.8 ? INK : CREAM, bold: true)
            let tag = ["FULL HOOKUPS", "55+ · PETS OK", "DAILY · WEEKLY · MONTHLY", "SHOWERS · LAUNDRY", "NO VACANCY", "DRY CAMPING"][Int(hashN(d + 18) * 6) % 6]
            c.RR(x - 20, sy + 6, 40, 5, 1, Col(0xf4f1ea).shade(sh)); g.text(tag, x, sy + 8.5, 2.3, INK, bold: true)
            // a spotlight on the sign after dark, a bank of mailboxes, a SLOW 5 sign at the drive, and a flag over the office
            if dark > 0.3 {
                c.glow(x, sy, bw * 0.7, Col(0xfff2c0, 0.3 * dark), Col(0xfff2c0, 0)); c.RR(x - 2, GY - 2.4, 4, 2.4, 0.8, Col(0x3a3a3e)); c.poly(Col(0xfff2c0, 0.08 * dark), [x - 1, GY - 2.4, x + 1, GY - 2.4, x + bw / 2, sy + 5, x - bw / 2, sy + 5])
            }
            c.R(x - 8.4, GY - 7, 0.6, 7, Col(0x5a5a5e).shade(sh)); for q in 0..<4 { c.RR(x - 11 + Double(q) * 1.6, GY - 9.6, 1.4, 2.6, 0.3, Col(0xb8bcc0).shade(sh)) }
            c.R(x + 7.6, GY - 9, 0.5, 9, Col(0x8a8f96)); c.RR(x + 5.6, GY - 13.6, 4.6, 4.6, 0.5, Col(0xf4f4f0).shade(sh)); g.text("SLOW", x + 7.9, GY - 12.3, 1.3, INK, bold: true); g.text("5", x + 7.9, GY - 10.4, 2, INK, bold: true)
            if hashN(d + 14) < 0.45 {
                c.R(x + 37, GY - 30, 0.5, 15, Col(0xc8c8c4)); let fw = sin(NOW * 4 + d) * 0.6
                for q in 0..<5 { c.R(x + 37.5, GY - 30 + Double(q) * 0.8 + fw * Double(q % 2) * 0.3, 6, 0.8, (q % 2 == 0 ? Col(0xc8281e) : Col(0xf4f4f0)).shade(sh)) }
                c.R(x + 37.5, GY - 30, 2.6, 2.4, Col(0x24324a).shade(sh))
            }
        }
    }
    /// One piece on a dealer's table, drawn as what it is. `y` is the table top it sits on.
    private func specimen(_ n: Int, _ x: Double, _ y: Double, _ r: Double, _ col: Col) {
        switch n {
        case 0:   // amethyst cluster: points crowding up off a grey base
            c.ell(x, y - r * 0.2, r, r * 0.34, Col(0x8a8478))
            for q in 0..<6 { let d = Double(q); let px = x - r * 0.75 + d * r * 0.3; let ph = r * (0.7 + hashN(d + 3) * 0.7); let lean = (d - 2.5) * r * 0.09
                c.poly(col.shade(0.8 + hashN(d) * 0.4), [px - r * 0.17, y - r * 0.2, px + r * 0.17, y - r * 0.2, px + r * 0.17 + lean, y - ph, px + lean, y - ph - r * 0.3, px - r * 0.17 + lean, y - ph])
                c.seg(px + lean * 0.5, y - r * 0.3, px + lean, y - ph - r * 0.2, 0.25, Col(0xffffff, 0.45)) }
        case 1, 8:   // a sawn slab, polished, bands running through it
            c.poly(col.shade(0.7), [x - r, y, x - r * 1.05, y - r * 1.0, x - r * 0.3, y - r * 1.3, x + r * 0.9, y - r * 1.1, x + r * 1.05, y - r * 0.2, x + r * 0.6, y])
            c.poly(col, [x - r * 0.9, y - r * 0.1, x - r * 0.95, y - r * 0.95, x - r * 0.3, y - r * 1.2, x + r * 0.8, y - r * 1.0, x + r * 0.94, y - r * 0.25, x + r * 0.55, y - r * 0.1])
            for q in 0..<3 { let d = Double(q); c.curve(x - r * 0.85, y - r * (0.3 + d * 0.25), x, y - r * (0.75 + d * 0.12), x + r * 0.8, y - r * (0.35 + d * 0.22), 0.5, n == 1 ? Col(0xf2c14e, 0.8).shade(1 - d * 0.2) : Col(0x5a2a1a, 0.6)) }
            c.seg(x - r * 0.6, y - r * 1.0, x + r * 0.2, y - r * 1.1, 0.3, Col(0xffffff, 0.5))
        case 2:   // a single clear quartz point, six-sided, on end
            c.poly(col.shade(0.82), [x - r * 0.42, y, x - r * 0.42, y - r * 1.5, x, y - r * 2.1, x, y])
            c.poly(col, [x, y, x, y - r * 2.1, x + r * 0.42, y - r * 1.5, x + r * 0.42, y])
            c.poly(Col(0xffffff, 0.55), [x - r * 0.16, y, x - r * 0.16, y - r * 1.7, x, y - r * 2.1, x + r * 0.1, y - r * 1.7, x + r * 0.1, y])
        case 3:   // a geode cracked in two, crystal lining each half
            for q in 0..<2 { let gx = x + (q == 0 ? -r * 0.55 : r * 0.6), gr = r * (q == 0 ? 0.62 : 0.52)
                c.circ(gx, y - gr, gr, Col(0x7a6a58)); c.circ(gx, y - gr, gr * 0.78, Col(0xe8e4f0)); c.circ(gx, y - gr, gr * 0.5, Col(0x9a7ac8)); c.circ(gx, y - gr, gr * 0.22, Col(0x3a2a4a))
                for k in 0..<6 { let a = Double(k) * PI / 3; c.seg(gx + cos(a) * gr * 0.5, y - gr + sin(a) * gr * 0.5, gx + cos(a) * gr * 0.74, y - gr + sin(a) * gr * 0.74, 0.3, Col(0xffffff, 0.7)) } }
        case 4:   // a round of petrified wood: bark edge, rings, a check split
            c.ell(x, y - r * 0.6, r, r * 0.66, Col(0x4a3a2a)); c.ell(x, y - r * 0.6, r * 0.88, r * 0.56, col)
            c.ell(x, y - r * 0.6, r * 0.62, r * 0.4, col.shade(0.8)); c.ell(x, y - r * 0.6, r * 0.4, r * 0.25, col.shade(1.15)); c.ell(x, y - r * 0.6, r * 0.16, r * 0.1, Col(0x3a2a1c))
            c.seg(x, y - r * 0.6, x + r * 0.8, y - r * 0.82, 0.3, Col(0x2a1e14))
        case 7:   // a desert rose: blades of sandy gypsum set like petals
            for q in 0..<7 { let a = Double(q) * PI * 2 / 7; c.ell(x + cos(a) * r * 0.45, y - r * 0.6 + sin(a) * r * 0.3, r * 0.5, r * 0.26, col.shade(0.8 + Double(q % 3) * 0.14)) }
            c.ell(x, y - r * 0.66, r * 0.34, r * 0.2, col.shade(1.2)); c.ell(x, y - r * 0.7, r * 0.14, r * 0.08, col.shade(0.7))
        case 9:   // a chip of opal, flashing colour
            c.ell(x, y - r * 0.4, r * 0.8, r * 0.44, Col(0xb8a890)); c.ell(x, y - r * 0.46, r * 0.66, r * 0.34, col)
            let fl: [Col] = [Col(0x4ad0c0), Col(0xf06a8a), Col(0x6a8af0), Col(0xf2c14e), Col(0x5ad06a)]
            for q in 0..<8 { let d = Double(q); c.ell(x - r * 0.46 + hashN(d + 40) * r * 0.9, y - r * 0.6 + hashN(d + 41) * r * 0.3, r * 0.1, r * 0.06, fl[q % 5]) }
        default:   // a nugget: lumpy, with dark matrix running through it
            c.ell(x - r * 0.3, y - r * 0.45, r * 0.7, r * 0.5, col.shade(0.82)); c.ell(x + r * 0.35, y - r * 0.5, r * 0.6, r * 0.55, col); c.ell(x, y - r * 0.85, r * 0.5, r * 0.36, col.shade(1.14))
            c.curve(x - r * 0.7, y - r * 0.4, x - r * 0.1, y - r * 0.7, x + r * 0.2, y - r * 0.2, 0.4, Col(0x3a2a1c, 0.7)); c.curve(x + r * 0.1, y - r * 1.0, x + r * 0.4, y - r * 0.6, x + r * 0.8, y - r * 0.55, 0.35, Col(0x3a2a1c, 0.7))
            c.ell(x - r * 0.1, y - r * 0.95, r * 0.18, r * 0.08, Col(0xffffff, 0.5))
        }
    }
    private func skull(_ x: Double, _ y: Double, _ s: Double) {
        let bone = Col(0xefe6d2)
        c.curve(x - 2 * s, y - 4 * s, x - 6 * s, y - 6 * s, x - 6.5 * s, y - 9 * s, 0.9 * s, bone)
        c.curve(x + 2 * s, y - 4 * s, x + 6 * s, y - 6 * s, x + 6.5 * s, y - 9 * s, 0.9 * s, bone)
        c.poly(bone, [x - 2.6 * s, y - 5 * s, x + 2.6 * s, y - 5 * s, x + 1.2 * s, y, x - 1.2 * s, y])
        c.circ(x - 1.2 * s, y - 3.6 * s, 0.7 * s, Col(0x2a1c14))
        c.circ(x + 1.2 * s, y - 3.6 * s, 0.7 * s, Col(0x2a1c14))
        // sun-bleached: darker horn tips, the nasal opening, a crack down the brow, a row of teeth, a shadow under the jaw
        c.circ(x - 6.5 * s, y - 9 * s, 0.5 * s, Col(0x8a7a5e)); c.circ(x + 6.5 * s, y - 9 * s, 0.5 * s, Col(0x8a7a5e))
        c.poly(Col(0x2a1c14, 0.8), [x - 0.5 * s, y - 1.8 * s, x + 0.5 * s, y - 1.8 * s, x, y - 0.5 * s])
        c.seg(x, y - 5 * s, x + 0.3 * s, y - 3 * s, 0.2 * s, Col(0x8a7a5e))
        for q in 0..<3 { c.R(x - 0.9 * s + Double(q) * 0.7 * s, y - 0.3 * s, 0.4 * s, 0.5 * s, Col(0xc8bca4)) }
        c.ell(x, y + 0.3 * s, 2.6 * s, 0.5 * s, Col(0x000000, 0.14))
        c.poly(Col(0xffffff, 0.35), [x - 2.4 * s, y - 4.9 * s, x - 0.6 * s, y - 4.9 * s, x - 0.9 * s, y - 2.6 * s])
    }

    // MARK: the places along the strip

    private func spot(_ i: Int, _ sp: Spot) {
        let x = sp.x - cam
        let reach = sp.kind == .gemworld ? 170.0 : (sp.kind == .hike && sp.arg == 1 ? 640.0 : 130.0)
        if x < -reach || x > W + reach { return }
        let near = g.phase == .play && g.active == i
        if near {
            let pulse = 0.28 + 0.12 * sin(NOW * 4)
            c.glow(x, GY - 16, 62, Col(0xffe9a0, pulse), Col(0xffe9a0, 0))
        }
        var top = 44.0
        var label = true
        let wood = Col(0x8a6238)
        switch sp.kind {
        case .wash:
            if g.weather == 3 && g.phase == .play {
                // a flash flood: muddy water running fast through the wash
                c.vfill(x - 60, GY - 3, 120, 9, [(0, Col(0x9a7a52).shade(1 - dark * 0.5)), (1, Col(0x6a4e30).shade(1 - dark * 0.5))])
                for k in 0..<16 {
                    let d = Double(k)
                    let fx = (hashN(d + 120) * 120 + NOW * (40 + hashN(d + 121) * 30)).truncatingRemainder(dividingBy: 120) - 60
                    c.R(x + fx, GY - 2 + hashN(d + 122) * 6, 5 + hashN(d + 123) * 7, 0.7, Col(0xe8d8b8, 0.55))
                }
                c.RR(x + 36, GY - 22, 26, 12, 1, Col(0xf2c14e))
                g.text("FLOODED", x + 49, GY - 17.6, 3.2, INK, bold: true)
                c.R(x + 48.4, GY - 10, 1.2, 10, Col(0x6a6a6a))
            }
            let dw = Col(0x5a4230)
            c.roundCaps(true)
            c.seg(x - 20, GY, x - 22, GY - 22, 2.4, dw)
            c.seg(x - 22, GY - 14, x - 32, GY - 26, 1.5, dw)
            c.seg(x - 22, GY - 18, x - 12, GY - 30, 1.5, dw)
            c.seg(x - 21, GY - 22, x - 24, GY - 33, 1.2, dw)
            for j in 0..<5 {
                let d = Double(j)
                c.seg(x - 4 + d * 1.5, GY - 1 - d * 1.6, x + 16 - d * 1.5, GY - 2 - d * 1.6, 1.8, j % 2 == 0 ? Col(0x7a5a3a) : Col(0x8f6c46))
            }
            c.roundCaps(false)
            if g.phase == .play && g.weather == 3 {
                // the wash is running: muddy water sheeting across
                c.vfill(x - 70, GY + 0.5, 140, 6, [(0, Col(0x9a8c74, 0.8)), (1, Col(0x7a6a54, 0.85))])
                c.R(x - 70, GY + 0.5, 140, 0.8, Col(0xd8d0c0, 0.6))
                for j in 0..<12 {
                    let fx = x - 66 + ((NOW * 30 + Double(j) * 23).truncatingRemainder(dividingBy: 132))
                    c.R(fx, GY + 1 + Double(j % 3) * 2, 6, 0.6, Col(0xd8c0a0, 0.7))
                }
            }
            top = 38
            // the wash bed when it's dry: rounded cobbles, a wrack line of sticks the last flood left, coyote tracks across the sand
            if !(g.phase == .play && g.weather == 3) {
                let wsd = 1 - dark * 0.5
                for k in 0..<14 { let d = Double(k) + 7400; c.ell(x - 40 + hashN(d) * 80, GY + 1.5 + hashN(d + 1) * 4, 0.8 + hashN(d + 2) * 1.4, 0.5 + hashN(d + 2) * 0.8, [Col(0x9a8a78), Col(0xb8a890), Col(0x7a6a5e)][k % 3].shade(wsd)) }
                for k in 0..<7 { let d = Double(k) + 7420; let wx0 = x - 52 + Double(k) * 15 + hashN(d) * 6; c.seg(wx0, GY + 0.6, wx0 + 4 + hashN(d + 1) * 3, GY + 0.2 + hashN(d + 2), 0.4, Col(0x8a6a48).shade(wsd)) }
                for k in 0..<8 { c.ell(x - 30 + Double(k) * 5, GY + 4 + (k % 2 == 0 ? 0.6 : -0.2), 0.45, 0.3, Col(0x6a4e30, 0.5)) }
            }
        case .camp:
            if g.neighborVisit {
                // a neighbor over for coffee, mug in hand
                person(x + 30, GY + 3, 505 + g.day * 7, -1, 0, false)
                c.R(x + 25.4, GY - 12, 2.4, 2.6, Col(0xf4f1ea))
                for k in 0..<2 {
                    let t = (NOW * 0.7 + Double(k) / 2).truncatingRemainder(dividingBy: 1)
                    c.circ(x + 26.6 + sin(t * 6) * 0.8, GY - 13.5 - t * 6, 0.6 + t, Col(0xffffff, (1 - t) * 0.5))
                }
                if !near { g.text("Morning! It's " + g.neighbor(0).0 + ".", x + 30, GY - 32, 4.4, CREAM, bold: true, plate: true) }
            }
            if g.rigHere || g.phase != .play {
                fire(x + 4, GY + 3)
            } else {
                c.ell(x + 4, GY + 3, 6, 1.6, Col(0x4a4038))
                for j in 0..<5 { c.circ(x - 1 + Double(j) * 2.5, GY + 3, 1.2, Col(0x7a7068)) }
            }
            c.poly(Col(0x3f6a8a), [x + 16, GY + 2, x + 17, GY - 8, x + 19, GY - 8, x + 20, GY - 2, x + 25, GY - 2, x + 25, GY + 2])
            if g.rigHere && g.phase == .play {
                // home: an outdoor rug, a second chair, a little table with a lantern, the solar suitcase, the dog's bowl
                let rug = [Col(0xb5452f), Col(0xf2c14e), Col(0x3a6ea5), Col(0x3f8f6a)]
                for k in 0..<8 { c.R(x - 34 + Double(k) * 4, GY + 4.5, 4, 2.4, rug[k % 4].shade(1 - dark * 0.5)) }
                c.poly(Col(0xb5452f).shade(1 - dark * 0.4), [x - 12, GY + 2, x - 11, GY - 8, x - 9, GY - 8, x - 8, GY - 2, x - 3, GY - 2, x - 3, GY + 2])
                c.R(x + 28, GY - 7, 10, 1.4, Col(0xe8e0d0).shade(1 - dark * 0.4))
                c.R(x + 29, GY - 6, 0.8, 7, Col(0x8a8a88)); c.R(x + 36, GY - 6, 0.8, 7, Col(0x8a8a88))
                c.RR(x + 31, GY - 11, 3, 4, 0.8, Col(0x2a2a2e)); c.circ(x + 32.5, GY - 9, 1, Col(0xffd68a))
                if dark > 0.3 { lights.append((x + 32.5, GY - 9, 22)) }
                if g.panels > 0 {
                    c.poly(Col(0x24324a).shade(1 - dark * 0.3), [x + 44, GY + 2, x + 48, GY - 10, x + 62, GY - 10, x + 58, GY + 2])
                    for k in 0..<3 { c.seg(x + 46.6 + Double(k) * 4.4, GY - 1, x + 50 + Double(k) * 4.4, GY - 9.6, 0.3, Col(0x6a8aaa)) }
                }
                if g.hasDog { c.ell(x - 22, GY + 2.4, 2.4, 0.9, Col(0x3a6ea5)); c.ell(x - 22, GY + 2, 1.6, 0.5, Col(0x8ab4d8)) }
            }
            top = 30
            // a grate over the fire with the blue enamel pot on it in the mornings, a bundle of split wood, a poker leaning on the ring
            if g.phase != .play || g.rigHere {
                let hr = g.hour()
                c.R(x - 2, GY - 1.4, 12, 0.6, Col(0x3a3a3e))
                if hr > 5.5 && hr < 10.5 {
                    c.RR(x + 1.4, GY - 6, 4.4, 4.6, 1, Col(0x2e5a9a)); for q in 0..<10 { c.circ(x + 1.8 + hashN(Double(q) + 7430) * 3.6, GY - 5.6 + hashN(Double(q) + 7431) * 4, 0.2, Col(0xf4f4f0, 0.8)) }
                    c.seg(x + 5.8, GY - 4.6, x + 7.4, GY - 5.6, 0.5, Col(0x2e5a9a)); c.arcStroke(x + 3.6, GY - 6, 1.6, PI, PI * 2, 0.3, Col(0x8a8f96))
                    let st = (NOW * 0.8).truncatingRemainder(dividingBy: 1); c.circ(x + 7.6 + st * 2, GY - 6.4 - st * 6, 0.5 + st * 1.4, Col(0xffffff, 0.4 * (1 - st)))
                }
                for q in 0..<4 { c.RR(x + 12 + Double(q % 2) * 0.6, GY + 3.4 - Double(q) * 1.1, 6, 1, 0.5, Col(0x7a5232).shade(1 - dark * 0.4)) }
                c.seg(x - 5, GY + 3, x - 9, GY - 5, 0.4, Col(0x3a3a3e))
            }
        case .bench:
            c.R(x + 13.6, GY - 26, 0.7, 26, Col(0x8a8a88)); c.poly(Col(0x3f8f8a).shade(1 - dark * 0.4), [x - 2, GY - 24, x + 14, GY - 30, x + 30, GY - 24]); c.poly(Col(0xf4f1ea).shade(1 - dark * 0.4), [x + 8, GY - 27.6, x + 14, GY - 30, x + 20, GY - 27.6, x + 14, GY - 24])
            c.R(x + 18, GY - 5, 0.7, 5, Col(0x6a6a6a)); c.ell(x + 18.3, GY - 5.4, 2.6, 0.9, Col(0x8a5a32))
            c.RR(x - 20, GY - 6, 6, 6, 0.6, Col(0xc8281e).shade(1 - dark * 0.4)); c.R(x - 19.4, GY - 4, 4.8, 0.3, Col(0x7a1812)); c.R(x - 19.4, GY - 2, 4.8, 0.3, Col(0x7a1812))
            c.seg(x + 9, GY - 9.2, x + 10, GY - 15, 0.4, Col(0x3a3a3e)); c.poly(Col(0x3a3a3e), [x + 8.4, GY - 15, x + 11.6, GY - 16.4, x + 12, GY - 14.4]); if dark > 0.3 { lights.append((x + 6, GY - 10, 14)) }
            // a rock tumbler on a crate, the barrel turning while a batch grinds
            if g.xv("tumbler") == 1 {
                let tx = x + 22, tb = GY
                c.R(tx - 4, tb - 4, 8, 4, Col(0x9a7a4a).shade(1 - dark * 0.4)); c.R(tx - 4, tb - 2.2, 8, 0.4, Col(0x6a5030))
                c.R(tx - 3.6, tb - 5.2, 7.2, 1.2, Col(0x3a3a3e))
                let spin = g.xv("tumbleDay") > 0 ? NOW * 4 : 0
                c.ell(tx, tb - 7.4, 3.2, 2.2, Col(0x1c1a1a)); c.ell(tx, tb - 7.4, 2.2, 1.4, Col(0x2a2a2e))
                c.seg(tx + cos(spin) * 1.8, tb - 7.4 + sin(spin) * 1.2, tx - cos(spin) * 1.8, tb - 7.4 - sin(spin) * 1.2, 0.4, Col(0x5a5a5e))
                if g.xv("tumbleDay") > 0 { c.circ(tx + 3.6, tb - 4.6, 0.4, Col(0x4ae04a, 0.6 + 0.4 * abs(sin(NOW * 2)))) }
            }
            c.R(x - 12, GY - 9, 24, 1.6, Col(0xd8d4cc))
            c.seg(x - 10, GY - 7.4, x - 7, GY, 0.8, Col(0x6a6a6a)); c.seg(x - 7, GY - 7.4, x - 10, GY, 0.8, Col(0x6a6a6a))
            c.seg(x + 10, GY - 7.4, x + 7, GY, 0.8, Col(0x6a6a6a)); c.seg(x + 7, GY - 7.4, x + 10, GY, 0.8, Col(0x6a6a6a))
            c.R(x - 9, GY - 12, 4, 3, Col(0x4a4a4e)); c.R(x - 8, GY - 13.4, 2, 1.4, Col(0x4a4a4e))
            c.seg(x - 2, GY - 9.2, x + 2, GY - 12, 0.6, Col(0xb8b8b4))
            c.curve(x + 4, GY - 9.2, x + 6, GY - 14, x + 8, GY - 9.2, 0.4, Col(0xd9b46a))
            gem(x + 6, GY - 10, 1.2, Col(0x2fa7a0))
            c.R(x + 9, GY - 13, 1.8, 3.8, Col(0x3a3a3a)); c.circ(x + 9.9, GY - 13.4, 1.6, Col(0xffe7a0))
            if dark > 0.3 { lights.append((x + 10, GY - 13, 18)) }
            top = 28
            // pendants hanging off the umbrella's edge, turning in the breeze, a cash box and an OPEN card leaning on the table leg
            for q in 0..<5 {
                let px = x + 2 + Double(q) * 5.4, sw = sin(NOW * 2 + Double(q)) * 0.6
                c.seg(px, GY - 24.6, px + sw, GY - 20.6, 0.15, Col(0xd9b46a))
                gem(px + sw, GY - 19.4, 0.9, [Col(0x2fa7a0), Col(0x8a5ad8), Col(0xd9412e), Col(0x4ad0c0), Col(0xf2c14e)][q])
            }
            c.RR(x - 4.6, GY - 11.6, 4, 2.6, 0.4, Col(0x3a6a4a).shade(1 - dark * 0.4)); c.R(x - 4.6, GY - 11, 4, 0.3, Col(0x2a4a3a))
            c.poly(Col(0xf4f1ea).shade(1 - dark * 0.4), [x - 14, GY, x - 13, GY - 5, x - 9, GY - 5, x - 10, GY]); g.text("OPEN", x - 11.5, GY - 2.6, 1.3, Col(0xc8281e), bold: true)
        case .fire:
            rig(.minivan, x - 62, GY, 0, -1)
            rig(.van, x + 70, GY, 1, 1)
            fire(x, GY + 3)
            person(x - 16, GY + 3, 1, 1, 0, false)
            person(x + 15, GY + 3, 3, -1, 0, false)
            person(x + 24, GY + 2, 2, -1, 0, false)
            top = 34
            // a log to sit on, a marshmallow on a stick turning gold over the coals, a guitar on its stand, a cooler with the lid up
            let fsd = 1 - dark * 0.4
            c.RR(x - 30, GY + 1.4, 12, 2.4, 1.2, Col(0x6a4a2e).shade(fsd)); c.circ(x - 30, GY + 2.6, 1.2, Col(0xc8a070).shade(fsd))
            c.seg(x - 13, GY - 9, x - 2, GY - 2, 0.3, Col(0x8a6238)); c.RR(x - 2.6, GY - 3, 1.8, 1.4, 0.6, Col(0xe8b060))
            c.seg(x + 34, GY, x + 35, GY - 3, 0.4, Col(0x3a3a3e)); c.seg(x + 37, GY, x + 36, GY - 3, 0.4, Col(0x3a3a3e))
            c.ell(x + 35.5, GY - 5.6, 2.4, 3, Col(0xb8742e).shade(fsd)); c.circ(x + 35.5, GY - 5.6, 0.7, Col(0x2a1a14)); c.R(x + 35.1, GY - 15, 0.8, 7, Col(0x5a3a22))
            c.RR(x - 46, GY - 3.6, 7, 4.4, 0.6, Col(0x3a6ea5).shade(fsd)); c.poly(Col(0xf4f1ea).shade(fsd), [x - 46, GY - 3.6, x - 47, GY - 7.4, x - 40, GY - 8.4, x - 39, GY - 3.6])
        case .host where sp.arg == 1:
            // the La Posa LTVA contact station at the entrance: a small block office with a drive-up window under an
            // awning, the fee board, a flag, and a rig waiting its turn to check in
            let sd = 1 - dark * 0.45
            let wall = Col(0xd2b48a)
            facade(x - 30, GY - 24, 50, 24, wall)
            c.poly(Col(0x6a4a32).shade(sd), [x - 34, GY - 24, x - 28, GY - 30, x + 18, GY - 30, x + 24, GY - 24])
            c.R(x - 4, GY - 19, 16, 10, GLASS.shade(1 - dark * 0.3)); c.R(x - 4, GY - 9.6, 16, 1.2, Col(0x8a8a88).shade(sd))
            c.poly(Col(0x5a6a3a).shade(sd), [x - 7, GY - 22, x + 15, GY - 22, x + 19, GY - 18, x - 11, GY - 18])
            doorway(x - 24, GY - 16, 9, 16, Col(0x5a4a3a))
            c.RR(x - 30, GY - 42, 50, 11, 1, Col(0x5a3e2a).shade(1 - dark * 0.3))
            g.text("LA POSA LTVA", x - 5, GY - 38.6, 3.4, CREAM, bold: true)
            g.text("CONTACT STATION · CHECK IN", x - 5, GY - 34.4, 2.1, Col(0xf2c14e), bold: true)
            c.R(x - 6, GY - 31, 0.8, 1, Col(0x6a6a6a))
            // the fee board by the lane
            c.R(x + 30, GY - 22, 1.2, 22, wood); c.R(x + 50, GY - 22, 1.2, 22, wood)
            c.RR(x + 27, GY - 34, 27, 14, 0.8, Col(0xf4f1ea).shade(1 - dark * 0.3))
            g.text("PERMITS", x + 40.5, GY - 31, 2.4, Col(0x5a3e2a), bold: true)
            g.text("SEASON  180", x + 40.5, GY - 27.6, 2, INK, bold: true)
            g.text("14 DAYS  40", x + 40.5, GY - 24.6, 2, INK, bold: true)
            g.text("OPEN 9 TO 4 DAILY", x + 40.5, GY - 21.4, 1.6, Col(0xb0201a), bold: true)
            // the flag
            c.R(x - 44, GY - 46, 0.9, 46, Col(0xc8c8c4).shade(sd))
            let wv = sin(NOW * 4) * 0.8
            for j in 0..<5 {
                let yy = GY - 45 + Double(j) * 1.5
                c.poly((j % 2 == 0 ? Col(0xc8281e) : Col(0xf4f4f0)).shade(sd), [x - 43, yy, x - 37, yy + wv * 0.5, x - 31, yy + wv, x - 31, yy + wv + 1.5, x - 37, yy + wv * 0.5 + 1.5, x - 43, yy + 1.5])
            }
            c.R(x - 43, GY - 45, 5, 4.4, Col(0x24324a).shade(sd))
            // the lane: a stop line and a rig waiting at the window
            c.R(x - 14, GY + 2, 30, 1.4, Col(0xf4f4f0, 0.7))
            if g.phase == .play && g.hour() >= 9 && g.hour() < 16 { rig(.classC, x - 70, GY + 1, 1, 1, 0.6) }
            if dark > 0.3 { lights.append((x + 4, GY - 14, 28)) }
            label = false
            top = 50
            // the station's yard: a pair of planters with ocotillo, trash and recycling bins, a rack of maps and rules, a curb stop at the window
            let hsd = 1 - dark * 0.45
            for px in [x - 40.0, x + 22.0] {
                c.RR(px - 3, GY - 3.6, 6, 3.6, 0.6, Col(0xb89a74).shade(hsd))
                for q in 0..<5 { c.seg(px - 1 + Double(q) * 0.5, GY - 3.6, px - 3 + Double(q) * 1.4, GY - 11 - Double(q % 2), 0.3, Col(0x5a5a3a).shade(hsd)) }
            }
            c.RR(x + 56, GY - 6, 4.4, 6, 0.6, Col(0x3a5a3a).shade(hsd)); c.RR(x + 61, GY - 6, 4.4, 6, 0.6, Col(0x2e5a9a).shade(hsd)); c.R(x + 61.8, GY - 4, 2.8, 0.5, Col(0xf4f4f0))
            c.R(x - 51, GY - 10, 0.6, 10, Col(0x6a6a6a)); c.RR(x - 54, GY - 15, 6.6, 6, 0.4, Col(0x5a3e2a).shade(hsd))
            for q in 0..<3 { c.R(x - 53.4 + Double(q) * 2, GY - 14.4, 1.6, 4.6, [Col(0xf4f1ea), Col(0xa8d8e8), Col(0xf2e08a)][q].shade(hsd)) }
            c.RR(x - 2, GY + 0.2, 8, 1.4, 0.4, Col(0xd8d4cc).shade(hsd))
        case .host where sp.arg == 3:
            // the Midland host trailer: a travel trailer by the entrance, the LTVA sign, and the iron ranger for cash or check
            let sd = 1 - dark * 0.45
            c.RR(x - 30, GY - 22, 40, 17, 4, Col(0xe6e0d2).shade(sd))
            c.R(x - 30, GY - 13, 40, 2, Col(0x4a6a8a).shade(sd))
            c.R(x - 24, GY - 19, 9, 5, GLASS.shade(1 - dark * 0.3)); c.R(x - 4, GY - 19, 6, 13, Col(0x8a8478).shade(sd))
            c.circ(x - 12, GY - 4, 3.6, Col(0x222222)); c.circ(x - 12, GY - 4, 1.4, Col(0x9a9a9a))
            c.R(x + 10, GY - 8, 8, 1.4, Col(0x5a5a5a))
            c.R(x + 22, GY - 9, 1.8, 9, Col(0x4a4a48)); c.R(x + 20, GY - 13, 6, 5, Col(0x6a6a66).shade(sd)); c.R(x + 22, GY - 11.6, 2, 0.6, Col(0x222222))
            c.R(x + 32, GY - 20, 1.2, 20, wood); c.R(x + 50, GY - 20, 1.2, 20, wood)
            c.RR(x + 29, GY - 31, 25, 12, 1, Col(0x5a3e2a).shade(1 - dark * 0.4))
            g.text(g.area == .mulemtn ? "MULE MOUNTAIN" : (g.area == .imperial ? "IMPERIAL DAM" : "MIDLAND"), x + 41.5, GY - 27.2, g.area == .midland ? 2.6 : 2, CREAM, bold: true)
            g.text("LONG TERM VISITOR AREA", x + 41.5, GY - 23.2, 1.5, Col(0xf2c14e), bold: true)
            if dark > 0.3 { lights.append((x - 20, GY - 16, 18)) }
            top = 38
            // the Midland host himself in a camp chair under the trailer's awning, a solar panel on the roof, his golf cart, a flag
            let msd = 1 - dark * 0.45
            c.poly(Col(0x3a6ea5).shade(msd), [x - 30, GY - 21, x + 10, GY - 21, x + 14, GY - 17, x - 26, GY - 17])
            c.R(x - 26, GY - 17, 0.5, 17, Col(0x9a9a9a)); c.R(x + 13.5, GY - 17, 0.5, 17, Col(0x9a9a9a))
            c.R(x - 26, GY - 23.6, 16, 1.4, Col(0x24324a)); c.R(x - 25.4, GY - 23.6, 15, 0.4, Col(0x7fa0e0, 0.8))
            c.seg(x + 4, GY + 1, x + 8, GY - 4, 0.5, Col(0x8a8f96)); c.seg(x + 8, GY + 1, x + 4, GY - 4, 0.5, Col(0x8a8f96)); c.R(x + 3, GY - 5, 6, 0.9, Col(0x3f8f6a))
            seated(x + 6, GY - 4, 940, 0)
            c.R(x - 44, GY - 30, 0.6, 30, Col(0xc8c8c4)); for q in 0..<4 { c.R(x - 43.4, GY - 30 + Double(q) * 1.1, 6 + sin(NOW * 3 + Double(q)) * 0.4, 1.1, (q % 2 == 0 ? Col(0xc8281e) : Col(0xf4f4f0)).shade(msd)) }; c.R(x - 43.4, GY - 30, 2.6, 2.4, Col(0x24324a))
        case .host where sp.arg == 2:
            // the second window's sign: season permits
            c.R(x - 0.6, GY - 20, 1.2, 20, wood)
            c.RR(x - 14, GY - 30, 28, 11, 1, Col(0x5a3e2a).shade(1 - dark * 0.3))
            g.text("SEASON PERMITS", x, GY - 26.6, 2.3, CREAM, bold: true)
            g.text("GOOD TO APRIL 15", x, GY - 22.8, 1.9, Col(0xf2c14e), bold: true)
            label = false
            top = 38
        case .host:
            // the camp host's trailer, a flag and a sign
            let tc = Col(0xefe9dc)
            c.RR(x - 34, GY - 26, 46, 21, 6, tc)
            c.R(x - 34, GY - 14, 46, 1.6, Col(0x3a6ea5))
            pane(x - 28, GY - 22, 9, 6); pane(x + 1, GY - 22, 7, 6)
            c.R(x - 14, GY - 22, 7, 16, tc.shade(0.88))
            c.seg(x + 12, GY - 8, x + 18, GY - 3, 1, Col(0x4a4a4a))
            wheelAt(x - 14, GY, 3.6)
            c.R(x + 22, GY - 40, 0.8, 40, Col(0xb8b8b4))
            for j in 0..<4 { c.R(x + 23, GY - 40 + Double(j) * 2, 10 + sin(NOW * 3 + Double(j)) * 0.6, 1, j % 2 == 0 ? Col(0xc8281e) : Col(0xf4f4f0)) }
            c.R(x + 23, GY - 40, 4, 4, Col(0x2a3a7a))
            c.R(x - 46, GY - 14, 0.8, 14, wood); c.RR(x - 54, GY - 21, 17, 8, 1, Col(0x5a4a3a))
            g.text("HOST", x - 45.5, GY - 17, 3.8, CREAM, bold: true)
            top = 48
            // the host's porch: a whiteboard of what's on this week, a rock-bordered cactus bed, a wind spinner, a golf cart with a sign on it
            if sp.arg == 0 {
                let hsd = 1 - dark * 0.45
                c.R(x - 62, GY - 9, 0.6, 9, Col(0x6a6a6a)); c.R(x - 70, GY - 17, 17, 9, Col(0xf4f4f0).shade(hsd)); c.R(x - 70, GY - 17, 17, 0.6, Col(0x8a8f96))
                g.text("POTLUCK SAT 5PM", x - 61.5, GY - 14.4, 1.4, Col(0x2e5a9a), bold: true); g.text("HAPPY HOUR DAILY", x - 61.5, GY - 11.6, 1.4, Col(0xc8281e), bold: true)
                for q in 0..<7 { c.circ(x - 32 + Double(q) * 2.6, GY + 1.5, 0.8, Col(0xd8d0c0).shade(hsd)) }
                c.RR(x - 28, GY - 4, 2.6, 4, 1.2, Col(0x5a8a4a).shade(hsd)); c.RR(x - 23, GY - 3, 2, 3, 1, Col(0x6a9a5a).shade(hsd))
                let wa = NOW * 3; c.R(x - 18, GY - 9, 0.3, 9, Col(0x8a8a88))
                for q in 0..<4 { let a = wa + Double(q) * PI / 2; c.seg(x - 18, GY - 9, x - 18 + cos(a) * 2, GY - 9 + sin(a) * 2, 0.5, [Col(0xf2c14e), Col(0xd9412e), Col(0x3a6ea5), Col(0x3fb06a)][q]) }
                golfCart(x + 44, GY + 1, -1, 3)
            }
        case .outhouse:
            outhouse(x, GY, 1)
            top = 40
        case .board:
            c.R(x - 15, GY - 28, 1.8, 28, wood); c.R(x + 13.2, GY - 28, 1.8, 28, wood)
            c.poly(Col(0x5a3e24), [x - 21, GY - 38, x, GY - 43, x + 21, GY - 38])
            c.R(x - 19, GY - 38, 38, 19, wood)
            c.R(x - 17.5, GY - 36.5, 35, 16, Col(0xc49a68))
            let paper: [Col] = [Col(0xf4f1ea), Col(0xf2e08a), Col(0xa8d8e8), Col(0xf4c4c4), Col(0xf4f1ea), Col(0xc8e8b0)]
            for j in 0..<6 {
                let d = Double(j)
                let fx = x - 16 + d * 5.6 + hashN(d + 7) * 1.2
                let fy = GY - 35 + hashN(d + 3) * 5
                c.R(fx, fy, 4.4, 5.4 + sin(NOW * 2 + d) * 0.3, paper[j])
                c.circ(fx + 2.2, fy + 0.4, 0.5, REDC)
            }
            if g.phase == .play && g.adDays > 0 {
                c.R(x - 5, GY - 30, 10, 8, GOLD)
                g.text("YOU", x, GY - 26, 3.4, INK, bold: true)
            }
            top = 50
            // a bench by the board, a trash can, a rain-streaked roof edge, and now and then somebody stopped to read the notes
            let bsd = 1 - dark * 0.45
            c.R(x - 19, GY - 37.6, 38, 0.6, Col(0x000000, 0.18))
            c.R(x + 22, GY - 5, 12, 1.2, wood.shade(bsd)); c.R(x + 23, GY - 4, 0.8, 4, wood.shade(bsd * 0.8)); c.R(x + 32, GY - 4, 0.8, 4, wood.shade(bsd * 0.8))
            c.RR(x - 26, GY - 6, 4.4, 6, 0.6, Col(0x4a6a4a).shade(bsd)); c.R(x - 26.6, GY - 6.6, 5.6, 0.9, Col(0x3a4a3a).shade(bsd))
            if g.phase == .play && sin(NOW * 0.09 + 2) > 0.2 && dark < 0.5 { person(x - 6, GY + 3, 612 + g.day, 1, 0, false) }
        case .grocery:
            // Roadrunner Market: a long tan stucco front. ROADRUNNER MARKET in big red letters along the top with a
            // roadrunner at each end, a row of little white signs, and an arcade of arches painted with desert sunsets
            let sd = 1 - dark * 0.45
            let wall = Col(0xdcc8a4)
            facade(x - 60, GY - 38, 120, 38, wall)
            c.R(x - 62, GY - 39.4, 124, 1.6, wall.shade(sd * 0.82))
            g.text("ROADRUNNER MARKET", x, GY - 34.2, 5.6, Col(0xc8281e), bold: true)
            roadrunnerSign(x - 53, GY - 34, 1, Col(0x5a4a3a)); roadrunnerSign(x + 53, GY - 34, -1, Col(0x5a4a3a))
            let tags = ["BEER WINE", "DELI", "ICE", "SNACKS", "ATM", "LOTTERY", "LIQUOR"]
            for (q, t) in tags.enumerated() {
                let tx = x - 51 + Double(q) * 17
                c.R(tx - 7, GY - 29.6, 14, 4.4, Col(0xf8f6f2).shade(1 - dark * 0.3)); c.R(tx - 7, GY - 25.4, 14, 0.4, Col(0x8a7a6a))
                g.text(t, tx, GY - 27.4, t.count > 6 ? 1.8 : 2.3, INK, bold: true)
            }
            // the arcade: four arches, each painted with a sunset over the mountains
            for q in 0..<4 {
                let ax = x - 45 + Double(q) * 30
                c.vfill(ax - 11, GY - 14, 22, 14, [(0, Col(0xf2c890).shade(sd)), (1, Col(0xe8885a).shade(sd))])
                c.arcFill(ax, GY - 14, 11, PI, PI * 2, Col(0x8aa8d0).shade(sd))
                c.arcFill(ax, GY - 14, 8, PI, PI * 2, Col(0xf2c890).shade(sd))
                c.poly(Col(0x9a6a8a).shade(sd), [ax - 11, GY - 6, ax - 5, GY - 12, ax, GY - 8, ax + 6, GY - 13, ax + 11, GY - 7, ax + 11, GY - 3, ax - 11, GY - 3])
                c.R(ax - 11, GY - 3, 22, 3, Col(0x6a4a3a).shade(sd))
                c.arcStroke(ax, GY - 14, 11.4, PI, PI * 2, 1.2, wall.shade(sd * 0.85))
            }
            doorway(x - 4, GY - 14, 8, 14, Col(0x5a4a3a))
            c.R(x + 46, GY - 9, 12, 9, Col(0xf4f4f8).shade(1 - dark * 0.4)); g.text("ICE", x + 52, GY - 5, 2.8, Col(0x3a6ea5), bold: true)
            if dark > 0.3 { lights.append((x - 30, GY - 16, 30)); lights.append((x + 30, GY - 16, 30)) }
            label = false
            top = 56
            // out front: a rack of firewood bundles for sale, newspaper boxes, two carts left by the door, a bench in the arcade's shade
            let msd = 1 - dark * 0.45
            c.R(x - 64, GY - 10, 10, 10, Col(0x8a8f96, 0.5).shade(msd)); for q in 0..<6 { c.RR(x - 63.4 + Double(q % 3) * 3.2, GY - 9 + Double(q / 3) * 4.4, 3, 3.8, 0.4, Col(0x9a6a3e).shade(msd)) }
            g.text("FIREWOOD", x - 59, GY - 11.6, 1.6, Col(0xf4f1ea), bold: true)
            c.RR(x + 32, GY - 8, 4, 8, 0.4, Col(0x2e5a9a).shade(msd)); c.RR(x + 37, GY - 8, 4, 8, 0.4, Col(0xd9a81e).shade(msd)); c.R(x + 32.6, GY - 6.4, 2.8, 1.8, Col(0xf4f1ea, 0.8)); c.R(x + 37.6, GY - 6.4, 2.8, 1.8, Col(0xf4f1ea, 0.8))
            for q in 0..<2 { let cx0 = x + 14 + Double(q) * 2.2; c.R(cx0, GY - 6, 6, 3.6, Col(0xb8bcc0, 0.8)); c.seg(cx0 + 6, GY - 6, cx0 + 7, GY - 8, 0.4, Col(0xc8281e)); c.circ(cx0 + 1, GY - 0.6, 0.6, Col(0x2a2a2e)); c.circ(cx0 + 5, GY - 0.6, 0.6, Col(0x2a2a2e)) }
            c.R(x - 37, GY - 5, 14, 1.2, wood.shade(msd)); c.R(x - 36, GY - 4, 0.8, 4, wood.shade(msd)); c.R(x - 24.6, GY - 4, 0.8, 4, wood.shade(msd))
            c.vfill(x - 60, GY - 2, 120, 3, [(0, Col(0x000000, 0.14)), (1, Col(0x000000, 0))])
        case .tour:
            // a converted bus with its door open and an A-frame sign out front
            rig(.skoolie, x, GY, 2, 1, 1)
            c.R(x + 30, GY - 22, 6, 19, Col(0x2a1e14))
            c.poly(Col(0x8a6a44), [x - 74, GY + 1, x - 68, GY - 16, x - 62, GY + 1])
            c.RR(x - 76, GY - 16, 16, 11, 1, Col(0x2a2a2e))
            g.text("OPEN", x - 68, GY - 12.6, 3, CREAM, bold: true)
            g.text("HOUSE", x - 68, GY - 8.4, 3, CREAM, bold: true)
            if g.phase == .play && g.on(EV_SKOOL) { person(x + 46, GY + 3, 777 + g.day, -1, 0, false) }
            top = 62
            // the open house: a welcome mat at the bus door, a potted plant, string lights over the door, folks' shoes lined up
            let tsd = 1 - dark * 0.45
            c.R(x + 28, GY + 1, 10, 1.4, Col(0x8a5a3a).shade(tsd))
            c.RR(x + 40, GY - 4, 4, 4, 0.6, Col(0xb8643a).shade(tsd)); c.circ(x + 42, GY - 6, 2.4, Col(0x4a8a4a).shade(tsd)); c.circ(x + 41, GY - 7.6, 1.4, Col(0x5a9a5a).shade(tsd))
            for q in 0..<8 { c.circ(x + 26 + Double(q) * 1.6, GY - 24 + sin(Double(q) * 0.9) * 0.6, 0.4, [Col(0xffd68a), Col(0xff8a6a), Col(0x8ad0ff)][q % 3].alpha(dark > 0.3 ? 1 : 0.6)) }
            for q in 0..<3 { c.ell(x + 24 - Double(q) * 2.6, GY + 1.4, 1, 0.5, [Col(0x5a3a22), Col(0x3a3a3e), Col(0xc8281e)][q].shade(tsd)) }
        case .pizza:
            // Silly Al's: low stucco under a red tile roof, a patio out front
            saguaro(x - 58, GY + 1, 82, 4242, SAG, true)
            facade(x - 40, GY - 26, 80, 26, Col(0xe8d8bc))
            if g.phase == .play && !g.inPast {
                g.hits.append(Hit(id: 56, x: x - 40, y: GY - 34, w: 80, h: 36))
                if near { g.text("tap the building to go inside", x, GY + 6, 3.6, CREAM, plate: true) }
            }
            c.poly(Col(0xb8422e).shade(1 - dark * 0.4), [x - 46, GY - 26, x - 38, GY - 34, x + 38, GY - 34, x + 46, GY - 26])
            for j in 0..<16 { c.R(x - 42 + Double(j) * 5.4, GY - 30, 0.6, 3.6, Col(0x8a2e1e).shade(1 - dark * 0.4)) }
            c.RR(x - 32, GY - 47, 64, 11, 2, Col(0x2a2a2e))
            g.text("SILLY AL'S PIZZA", x, GY - 41.5, 4.4, Col(0xf2c14e), bold: true)
            pane(x - 34, GY - 20, 18, 11); pane(x + 16, GY - 20, 18, 11)
            doorway(x - 6, GY - 20, 12, 20, Col(0x5a2e1e))
            c.R(x + 54, GY - 22, 1, 22, Col(0x6a6a6a))
            c.poly(Col(0xd9412e).shade(1 - dark * 0.4), [x + 42, GY - 20, x + 54.5, GY - 26, x + 67, GY - 20])
            c.R(x + 47, GY - 7, 15, 1.4, wood); c.R(x + 48, GY - 6, 1, 6, wood); c.R(x + 60, GY - 6, 1, 6, wood)
            if dark > 0.3 { g.text("OPEN", x + 25, GY - 14, 3.2, Col(0xff5a6a), bold: true); lights.append((x + 25, GY - 14, 16)) }
            label = false
            top = 54
            // the patio: red umbrellas over two tables, folks with a slice, a pizza box on the table, a chalkboard special by the door
            let psd = 1 - dark * 0.4
            for tx in [x + 72.0, x + 86.0] {
                c.R(tx, GY - 16, 0.6, 16, Col(0x8a8a88)); c.poly(Col(0xc8281e).shade(psd), [tx - 6, GY - 14, tx + 0.3, GY - 18, tx + 6.6, GY - 14])
                c.R(tx - 3, GY - 6, 6.6, 0.9, Col(0xe8e0d0).shade(psd)); c.R(tx - 2, GY - 5.4, 0.5, 5.4, Col(0x6a6a6a))
            }
            c.RR(x + 70, GY - 7.4, 4, 1.4, 0.2, Col(0xf4f1ea).shade(psd)); c.poly(Col(0xe8b04a).shade(psd), [x + 84, GY - 6, x + 88, GY - 6, x + 86, GY - 9])
            if g.phase == .play && dark < 0.6 { seated(x + 78, GY - 4, 650 + g.day, 0.2) }
            c.poly(Col(0x5a3a22).shade(psd), [x + 8, GY, x + 10, GY - 9, x + 15, GY - 9, x + 17, GY]); c.R(x + 9.6, GY - 8.4, 5.8, 6, Col(0x24322a))
            g.text("SPECIAL", x + 12.5, GY - 7, 1.1, Col(0xf2c14e), bold: true); g.text("2 SLICES", x + 12.5, GY - 5, 1, Col(0xf4f1ea)); g.text("+ SODA", x + 12.5, GY - 3.4, 1, Col(0xf4f1ea))
        case .post:
            // the post office: tan brick, the flag out front, a blue collection box
            facade(x - 36, GY - 26, 72, 26, Col(0xc9a07a))
            c.R(x - 40, GY - 36, 80, 10, Col(0xe8e0d0).shade(1 - dark * 0.4)); c.R(x - 40, GY - 26.6, 80, 0.8, Col(0xb8a890).shade(1 - dark * 0.4))
            g.text("UNITED STATES POST OFFICE", x, GY - 32.4, 3.3, Col(0x24324a), bold: true)
            g.text("QUARTZSITE  ARIZONA  85346", x, GY - 28.4, 2.3, Col(0x24324a))
            doorway(x - 7, GY - 14, 14, 14, Col(0x3a4a5a)); pane(x - 30, GY - 13, 14, 8); pane(x + 16, GY - 13, 14, 8)
            c.R(x - 54, GY - 50, 1, 50, Col(0xc8c8c4).shade(1 - dark * 0.4))
            let wv = sin(NOW * 4) * 0.8
            for j in 0..<5 {
                let yy = GY - 49 + Double(j) * 1.6
                c.poly((j % 2 == 0 ? Col(0xc8281e) : Col(0xf4f4f0)).shade(1 - dark * 0.4), [x - 53, yy, x - 46, yy + wv * 0.5, x - 39, yy + wv, x - 39, yy + wv + 1.6, x - 46, yy + wv * 0.5 + 1.6, x - 53, yy + 1.6])
            }
            c.R(x - 53, GY - 49, 6, 4.8, Col(0x24324a).shade(1 - dark * 0.4))
            c.RR(x + 44, GY - 12, 7, 10, 2.5, Col(0x2a4a8a).shade(1 - dark * 0.4))
            c.R(x + 44.6, GY - 2, 1, 2, Col(0x2a2a2e)); c.R(x + 49.4, GY - 2, 1, 2, Col(0x2a2a2e))
            label = false
            top = 56
            // the PO boxes seen through the glass, a bike rack, the drop slot, people coming for general delivery, the noon line in winter
            let osd = 1 - dark * 0.4
            c.R(x + 37.6, GY - 9.4, 4.6, 0.5, Col(0x1a2a4a)); c.R(x + 44.6, GY - 9, 5.8, 0.6, Col(0x1a2a4a))
            for q in 0..<4 { c.arcStroke(x + 20 + Double(q) * 3, GY - 0.2, 1.4, PI, PI * 2, 0.4, Col(0x8a8f96)) }
            c.R(x + 18.4, GY - 1.8, 12, 0.4, Col(0x8a8f96))
            if g.phase == .play && g.hour() > 10 && g.hour() < 14 && dark < 0.3 {
                for q in 0..<3 { person(x - 22 + Double(q) * 6, GY + 3, 670 + q + g.day, 1, 0, false) }
            }
            c.R(x - 36, GY - 25.4, 72, 0.6, Col(0x000000, 0.15))
        case .laundry:
            // Main Street Laundromat: a tan metal building, a palm, an old orange van parked out front
            let tan = Col(0xc8b89a)
            facade(x - 34, GY - 24, 68, 24, tan)
            var rib = x - 34.0
            while rib < x + 34 { c.R(rib, GY - 24, 0.6, 24, tan.shade(0.88 - dark * 0.4)); rib += 3.4 }
            c.poly(tan.shade(1.08 - dark * 0.45), [x - 38, GY - 24, x, GY - 33, x + 38, GY - 24])
            pane(x - 26, GY - 18, 14, 9); doorway(x - 4, GY - 18, 10, 18, Col(0x5a5a5e)); pane(x + 12, GY - 18, 14, 9)
            c.R(x + 52, GY - 38, 1.4, 38, Col(0x8a8a88))
            c.RR(x + 40, GY - 51, 26, 14, 2, Col(0xf4f4f0).shade(1 - dark * 0.3))
            g.text("LAUNDRY", x + 53, GY - 46.5, 3.2, Col(0x2f5a8a), bold: true)
            g.text("SHOWERS", x + 53, GY - 41.5, 3.2, Col(0x2f5a8a), bold: true)
            palm(x - 46, GY + 1, 36, 11)
            let vo = Col(0xe2862e).shade(1 - dark * 0.4)
            c.RR(x - 30, GY - 9, 32, 9, 3, vo)
            c.R(x - 26, GY - 7.4, 5, 3, GLASS); c.R(x - 19, GY - 7.4, 5, 3, GLASS); c.R(x - 12, GY - 7.4, 5, 3, GLASS)
            c.poly(GLASS, [x - 5, GY - 7.4, x - 1, GY - 7.4, x + 1.4, GY - 4.4, x - 5, GY - 4.4])
            c.R(x - 31, GY - 1.6, 34, 1, Col(0xc8c8c4))
            for wx in [-23.0, -4.0] { c.circ(x + wx, GY + 0.4, 2.4, TIRE); c.circ(x + wx, GY + 0.4, 1, HUB) }
            label = false
            top = 56
            // the laundromat's dryer vents puffing warm air, a folding bench out front, a soda machine glowing, a laundry cart parked by the door
            let lsd = 1 - dark * 0.4
            for q in 0..<2 {
                let vx = x + 20 + Double(q) * 6; c.RR(vx - 1.4, GY - 22, 2.8, 2.4, 0.6, Col(0xb8bcc0).shade(lsd))
                let p = (NOW * 0.9 + Double(q) * 0.5).truncatingRemainder(dividingBy: 1); c.circ(vx + 2 + p * 6, GY - 21 - p * 4, 1 + p * 2.2, Col(0xffffff, 0.35 * (1 - p)))
            }
            c.RR(x + 26, GY - 13, 6, 13, 0.6, Col(0x2e7a9a).shade(lsd)); c.R(x + 27, GY - 11.6, 4, 5, Col(0xd8f0ff, dark > 0.3 ? 0.9 : 0.6)); if dark > 0.3 { lights.append((x + 29, GY - 9, 12)) }
            c.R(x - 10.6, GY - 7, 5.6, 4, Col(0x3a6ea5, 0.8)); c.R(x - 10.6, GY - 3, 5.6, 0.5, Col(0x8a8f96)); c.circ(x - 10, GY - 0.6, 0.6, Col(0x2a2a2e)); c.circ(x - 5.6, GY - 0.6, 0.6, Col(0x2a2a2e))
            c.ell(x - 8, GY - 7.4, 2.6, 1, Col(0xf4f1ea).shade(lsd))
        case .shop:
            label = false
            switch sp.arg {
            case 0:
                // Big Market: a long off-white ribbed metal front. BIG MARKET in white on a red band at the left with
                // FOOD & LIQUOR under it, HARDWARE in big red letters at the right, a lower brown-roofed annex beside it
                let sd = 1 - dark * 0.45
                let wall = Col(0xe8e4da)
                c.R(x - 92, GY - 20, 30, 20, Col(0xd8c4a0).shade(sd))
                c.poly(Col(0x7a4a32).shade(sd), [x - 95, GY - 19, x - 88, GY - 25, x - 60, GY - 25, x - 60, GY - 19])
                pane(x - 86, GY - 14, 12, 8)
                c.R(x - 62, GY - 34, 124, 34, wall.shade(sd))
                var rb = x - 61.0
                while rb < x + 62 { c.R(rb, GY - 34, 0.5, 34, wall.shade(sd * 0.9)); rb += 3 }
                c.R(x - 64, GY - 35.4, 128, 1.6, Col(0xb8b4aa).shade(sd))
                c.R(x - 56, GY - 30, 50, 8, Col(0xb5281e).shade(1 - dark * 0.3))
                g.text("BIG MARKET", x - 31, GY - 26, 4.6, CREAM, bold: true)
                g.text("FOOD & LIQUOR", x - 31, GY - 19.6, 2.6, Col(0xb5281e), bold: true)
                g.text("HARDWARE", x + 32, GY - 26, 6.2, Col(0xc8281e), bold: true)
                pane(x - 50, GY - 15, 16, 9); pane(x + 38, GY - 15, 16, 9)
                doorway(x - 10, GY - 15, 18, 15, Col(0x5a5a5e))
                for q in 0..<4 { c.R(x - 26 + Double(q) * 18, GY - 5, 1.4, 5, Col(0xe8c418).shade(sd)) }
                c.R(x + 64, GY - 14, 14, 14, Col(0x8a8a88, 0.45))
                for j in 0..<3 { c.RR(x + 65.4 + Double(j) * 4.2, GY - 9, 3.4, 8, 1.6, Col(0xf4f4f0)) }
                if g.phase == .play { toy(4, x + 16, GY + 2, -1, -1, 0, carTint(sp.x + 41)) }
                top = 44
            case 1, 5:
                // an RV park with a propane fill out front
                if sp.arg == 1 {
                    c.R(x - 1, GY - 40, 2, 40, Col(0x7a6a5a))
                    c.RR(x - 32, GY - 53, 64, 14, 2, Col(0x2f5a7a).shade(1 - dark * 0.3))
                    g.text("Q VIEW RV PARK", x, GY - 48.5, 3.8, CREAM, bold: true)
                    g.text("RV SPACES · PROPANE", x, GY - 43, 2.8, CREAM.alpha(0.85))
                } else {
                    c.R(x - 26, GY - 40, 2, 40, Col(0x4a4a4e)); c.R(x + 24, GY - 40, 2, 40, Col(0x4a4a4e))
                    c.RR(x - 30, GY - 54, 60, 16, 2, Col(0xf8f6f2).shade(1 - dark * 0.3))
                    g.text("PATTIE'S RV PARK", x, GY - 49, 3.8, Col(0x2a2a2e), bold: true)
                    g.text("& PROPANE", x, GY - 43.5, 3.2, Col(0xb5281e), bold: true)
                    c.R(x + 90, GY - 14, 22, 14, Col(0xe2662e).shade(1 - dark * 0.4))
                    for cr in 0..<5 { c.R(x + 91 + Double(cr) * 4.4, GY - 14, 0.5, 14, Col(0xb84a1e)) }
                    // the pump sign out by the road, and the hand-painted OPEN board
                    c.R(x + 58, GY - 34, 1.4, 34, Col(0x8a8a88))
                    c.RR(x + 49, GY - 46, 20, 14, 1, Col(0xf8f6f2).shade(1 - dark * 0.3))
                    c.R(x + 49, GY - 46, 20, 4.4, Col(0xc8281e).shade(1 - dark * 0.3))
                    g.text("RV & CAR", x + 59, GY - 43.8, 2.4, CREAM, bold: true)
                    g.text("PROPANE", x + 59, GY - 38.8, 2.8, Col(0xc8281e), bold: true)
                    g.text("PUMP", x + 59, GY - 35, 2.6, Col(0xe8a818), bold: true)
                    c.poly(Col(0x7a5a38), [x - 6, GY + 1, x - 2, GY - 13, x + 2, GY + 1])
                    c.RR(x - 9, GY - 13, 14, 9, 1, Col(0xf4f1ea).shade(1 - dark * 0.3))
                    g.text("OPEN", x - 2, GY - 8.6, 3, Col(0x2a5aa8), bold: true)
                }
                rig(.classC, x + 72, GY - 2, 1, -1, 0.5); rig(.classA, x - 70, GY - 2, 2, 1, 0.5)
                facade(x - 44, GY - 18, 26, 18, Col(0xd9c9a8))
                pane(x - 41, GY - 14, 8, 6); doorway(x - 29, GY - 14, 7, 14, Col(0x5a3a22))
                c.RR(x + 12, GY - 12, 32, 9, 4.5, Col(0xf4f4f0).shade(1 - dark * 0.4))
                c.R(x + 16, GY - 3, 1.4, 3, Col(0x6a6a6a)); c.R(x + 38, GY - 3, 1.4, 3, Col(0x6a6a6a))
                c.R(x + 26, GY - 14, 4, 2, Col(0x8a8a88))
                g.text("PROPANE", x + 28, GY - 7.5, 2.6, Col(0xc8281e), bold: true)
                top = 60
            case 2:
                // Happy Valley Pharmacy
                facade(x - 30, GY - 26, 60, 26, Col(0xe0d4bc))
                c.RR(x - 32, GY - 36, 64, 9, 2, Col(0x2f6a4a).shade(1 - dark * 0.3))
                g.text("HAPPY VALLEY PHARMACY", x, GY - 31.5, 3.2, CREAM, bold: true)
                c.R(x + 16, GY - 21, 8, 2.4, Col(0x3fb06a)); c.R(x + 18.8, GY - 23.8, 2.4, 8, Col(0x3fb06a))
                pane(x - 24, GY - 18, 16, 10); doorway(x - 4, GY - 18, 10, 18, Col(0x4a5a5a))
                top = 44
            case 3:
                // the auto parts store next to the market
                facade(x - 40, GY - 24, 80, 24, Col(0xf0ece4))
                c.poly(Col(0x9aa0a6).shade(1 - dark * 0.4), [x - 44, GY - 24, x - 40, GY - 28, x + 40, GY - 28, x + 44, GY - 24])
                g.text("AUTO PARTS", x - 12, GY - 19.5, 4.4, Col(0xc8281e), bold: true)
                pane(x - 34, GY - 14, 14, 8); pane(x - 4, GY - 14, 14, 8); doorway(x + 24, GY - 16, 10, 16, Col(0x3a3a3e))
                c.circ(x + 34, GY - 22, 3, Col(0x3a6ea5)); g.text("P", x + 34, GY - 22, 3, CREAM, bold: true)
                top = 40
            case 6:
                // Quartzsite Outpost, military surplus and RV supplies: a long white metal building on the west side
                // of its lot, and the yard in front full of old army trucks and stacks of ammo cans
                let sd = 1 - dark * 0.45
                let wall = Col(0xc8b48e)
                let bx0 = x - 84.0, bw2 = 64.0, bh = 30.0
                c.R(bx0, GY - bh, bw2, bh + 1, wall.shade(sd))
                var ry = GY - bh + 2
                while ry < GY { c.R(bx0, ry, bw2, 0.5, wall.shade(sd * 0.86)); ry += 2.6 }
                c.poly(Col(0xb8bcc0).shade(sd), [bx0 - 2, GY - bh, bx0 + bw2 * 0.5, GY - bh - 6, bx0 + bw2 + 2, GY - bh])
                c.R(bx0 - 2, GY - bh - 0.6, bw2 + 4, 1.2, Col(0x8a8e92).shade(sd))
                c.R(bx0 + 3, GY - bh + 3, 26, 11, Col(0xf4f1ea).shade(1 - dark * 0.3))
                g.text("QUARTZSITE", bx0 + 16, GY - bh + 6.4, 2.9, Col(0xc8281e), bold: true)
                g.text("OUTPOST", bx0 + 16, GY - bh + 10.8, 3.4, Col(0xc8281e), bold: true)
                c.R(bx0 + 32, GY - bh + 3, 29, 11, Col(0x2e5a3a).shade(1 - dark * 0.3))
                g.text("SURPLUS · RV", bx0 + 46.5, GY - bh + 6.6, 2.3, CREAM, bold: true)
                g.text("TOOLS", bx0 + 46.5, GY - bh + 10.8, 3.2, Col(0xf2c14e), bold: true)
                pane(bx0 + 34, GY - 14, 12, 8)
                doorway(bx0 + 49, GY - 15, 11, 15, Col(0x4a4a4e))
                if dark > 0.3 { lights.append((bx0 + 54, GY - 10, 26)) }
                // the white pop-up canopy out front: tables of gear, a rolled tarp leaning on a post, a flag
                let cw = Col(0xf4f4f2).shade(1 - dark * 0.4)
                c.poly(cw, [bx0 - 2, GY - 19, bx0 + 3, GY - 24, bx0 + 27, GY - 24, bx0 + 32, GY - 19])
                c.R(bx0 - 2, GY - 19, 34, 1.6, cw.shade(0.9))
                for px in [bx0, bx0 + 29.6] { c.R(px, GY - 18, 0.8, 18, Col(0xc8c8c4).shade(1 - dark * 0.4)) }
                c.R(bx0 + 3, GY - 7, 24, 1.2, Col(0xd8d8d4).shade(sd)); c.R(bx0 + 4, GY - 6, 0.6, 6, Col(0x8a8a88)); c.R(bx0 + 25.4, GY - 6, 0.6, 6, Col(0x8a8a88))
                let gear: [Col] = [Col(0x5a5e3a), Col(0x7a6a4a), Col(0x3a4a5a), Col(0x8a3a2a), Col(0xb8a27a), Col(0x2a2a2e)]
                for q in 0..<6 { c.RR(bx0 + 4.4 + Double(q) * 3.8, GY - 10.4 - hashN(Double(q) + 40) * 2, 3.2, 3.4 + hashN(Double(q) + 40) * 2, 0.5, gear[q].shade(sd)) }
                c.seg(bx0 + 33, GY, bx0 + 31, GY - 15, 2.2, Col(0x2e7a4a).shade(sd))
                c.R(bx0 + 22, GY - 3, 12, 3, Col(0xb8b4aa).shade(sd))
                let od = Col(0x5a5e3a).shade(sd), odk = Col(0x44482c).shade(sd), tire = Col(0x1e1c1a)
                func star(_ sx: Double, _ sy: Double, _ r: Double) {
                    var p: [Double] = []
                    for k in 0..<10 { let a = -PI / 2 + Double(k) * PI / 5; let rr = k % 2 == 0 ? r : r * 0.42; p += [sx + cos(a) * rr, sy + sin(a) * rr] }
                    c.poly(Col(0xf4f1ea).shade(1 - dark * 0.4), p)
                }
                // ammo cans stacked on a pallet by the door
                c.R(x - 18, GY - 1.6, 16, 1.6, Col(0x8a6238).shade(sd))
                for r in 0..<3 {
                    for q in 0..<(3 - r) {
                        let ax = x - 17 + Double(q) * 5 + Double(r) * 2.5, ay = GY - 5.2 - Double(r) * 3.6
                        c.R(ax, ay, 4.6, 3.6, od); c.R(ax + 1.4, ay - 0.6, 1.8, 0.6, odk); c.R(ax + 0.6, ay + 1.6, 3.4, 0.5, Col(0xe8c84a).shade(sd))
                    }
                }
                // a Humvee in desert tan
                let hx = x + 14.0, tan = Col(0xb8a27a).shade(sd)
                c.RR(hx - 15, GY - 12, 30, 7, 1.2, tan)
                c.poly(tan, [hx - 8, GY - 12, hx - 5, GY - 18, hx + 9, GY - 18, hx + 12, GY - 12])
                c.R(hx - 4, GY - 16.8, 5.4, 4, GLASS.shade(1 - dark * 0.3)); c.R(hx + 2.6, GY - 16.8, 5.4, 4, GLASS.shade(1 - dark * 0.3))
                c.R(hx - 16, GY - 9, 2, 3, tan.shade(0.7))
                for wx in [-9.0, 9.0] { c.circ(hx + wx, GY - 3.4, 3.4, tire); c.circ(hx + wx, GY - 3.4, 1.3, tan.shade(0.75)) }
                // a six-wheel army cargo truck with its canvas on, cab facing the street
                let tx = x + 60.0
                c.R(tx - 24, GY - 9, 50, 2.6, odk)
                c.RR(tx - 24, GY - 18, 13, 10, 1, od); c.R(tx - 25.4, GY - 16, 1.6, 7, odk)
                for q in 0..<4 { c.R(tx - 23 + Double(q) * 3, GY - 16, 0.5, 5, odk) }
                c.RR(tx - 12, GY - 24, 11, 16, 1, od)
                c.R(tx - 10.6, GY - 22.6, 7, 5.6, GLASS.shade(1 - dark * 0.3))
                star(tx - 6.4, GY - 12.6, 2)
                c.RR(tx, GY - 26, 26, 17, 2.4, Col(0x6a6c48).shade(sd))
                for q in 0..<4 { c.R(tx + 3 + Double(q) * 6.4, GY - 26, 0.6, 17, odk) }
                for wx in [-17.0, 9.0, 18.0] { c.circ(tx + wx, GY - 3.6, 3.7, tire); c.circ(tx + wx, GY - 3.6, 1.4, odk) }
                top = 46
            case 7:
                // Co-Pilot Travel Center (the game's joke name for the big chain truck stop on Main). A tall price sign, the store, a wide canopy over the
                // diesel lanes with a rig fueling under it
                let sd = 1 - dark * 0.45
                c.R(x - 92, GY - 70, 2.4, 70, Col(0x8a8a88).shade(sd))
                c.RR(x - 108, GY - 88, 34, 18, 1.5, Col(0xc8281e).shade(1 - dark * 0.3))
                g.text("CO-PILOT", x - 91, GY - 82, 4.4, Col(0xf2c418), bold: true)
                g.text("TRAVEL CENTER", x - 91, GY - 75.6, 2.2, CREAM, bold: true)
                c.RR(x - 106, GY - 68, 30, 9, 1, Col(0x1c1a1a)); g.text("DIESEL  4.19", x - 91, GY - 63.6, 2.4, Col(0x7aff8a), bold: true)
                // the burrito chain inside the truck stop gets its own panel on the pole (the game's joke name)
                c.RR(x - 106, GY - 57, 30, 10, 1, Col(0x2a8a8a).shade(1 - dark * 0.3))
                g.text("TACO BELLY", x - 91, GY - 52.4, 2.8, Col(0xf2a03a), bold: true)
                c.R(x - 14, GY - 24, 10, 6, Col(0x2a8a8a).shade(1 - dark * 0.35)); g.text("TACOS", x - 9, GY - 21.4, 1.6, Col(0xf2a03a), bold: true)
                facade(x - 70, GY - 26, 56, 26, Col(0xe8e2d6))
                c.R(x - 72, GY - 30, 60, 5, Col(0xc8281e).shade(1 - dark * 0.35)); c.R(x - 72, GY - 25.4, 60, 1, Col(0xf2c418).shade(1 - dark * 0.35))
                g.text("CO-PILOT", x - 42, GY - 27.5, 3.2, Col(0xf2c418), bold: true)
                pane(x - 64, GY - 19, 14, 11); pane(x - 46, GY - 19, 14, 11); doorway(x - 28, GY - 20, 11, 20, Col(0x4a6a7a))
                let can = Col(0xf4f4f0).shade(sd)
                c.R(x - 6, GY - 42, 104, 6, can); c.R(x - 6, GY - 37.4, 104, 1.6, Col(0xc8281e).shade(sd))
                for q in 0..<4 {
                    let px2 = x + 6 + Double(q) * 26
                    c.R(px2 - 0.9, GY - 36, 1.8, 36, Col(0xd8d8d4).shade(sd))
                    c.RR(px2 - 4, GY - 12, 8, 10, 0.5, Col(0xe8e8e4).shade(sd)); c.R(px2 - 3, GY - 11, 6, 2.4, Col(0x1a2a3a))
                }
                if g.phase == .play {
                    // a semi fueling: the cab, the sleeper and a long trailer
                    let tc = [Col(0x2e4a7a), Col(0xc8281e), Col(0xf4f4f0), Col(0x2a2a2e)][Int(hashN(sp.x + 3) * 4) % 4].shade(sd)
                    c.R(x - 4, GY - 27, 70, 21, Col(0xeeeee8).shade(sd)); c.R(x - 4, GY - 8, 70, 2, Col(0x5a5a5e))
                    c.poly(tc, [x + 67, GY - 6, x + 67, GY - 26, x + 80, GY - 26, x + 82, GY - 20, x + 90, GY - 17, x + 91, GY - 6])
                    c.poly(GLASS, [x + 80.6, GY - 24.6, x + 81.6, GY - 19, x + 86, GY - 17.6, x + 80.6, GY - 17.6])
                    c.R(x + 68.4, GY - 30, 1.2, 6, Col(0xb8bcc0))
                    for wx in [4.0, 12.0, 70.0, 84.0] { c.circ(x + wx, GY - 3.6, 3.6, Col(0x1c1a1a)); c.circ(x + wx, GY - 3.6, 1.4, Col(0x8a8a88)) }
                }
                if dark > 0.3 { lights.append((x + 40, GY - 20, 50)); lights.append((x - 42, GY - 14, 30)) }
                top = 48
            case 10:
                // McSnowbird's: the big burger chain by the freeway (the game's joke name), where snowbirds hold court over senior coffee
                let sd = 1 - dark * 0.45
                facade(x - 34, GY - 20, 60, 20, Col(0xe8dcc8))
                c.R(x - 36, GY - 24, 64, 4, Col(0x2a7a6a).shade(sd))
                pane(x - 30, GY - 15, 16, 9); pane(x - 10, GY - 15, 16, 9); doorway(x + 10, GY - 16, 9, 16, Col(0x3a4a48))
                c.R(x + 40, GY - 58, 2.4, 58, Col(0x8a8a88).shade(sd))
                c.RR(x + 14, GY - 76, 56, 20, 2, Col(0x2a7a6a).shade(1 - dark * 0.3))
                // a little cartoon snowbird in a sun visor on the sign
                c.ell(x + 20, GY - 66, 4, 3, CREAM); c.circ(x + 23, GY - 69, 2.2, CREAM); c.poly(Col(0xf2a03a), [x + 25, GY - 69, x + 28, GY - 68.4, x + 25, GY - 68])
                c.R(x + 21, GY - 71.6, 4, 0.9, Col(0xf2c14e))
                g.text("McSNOWBIRD'S", x + 47, GY - 70.4, 3.2, CREAM, bold: true)
                g.text("BILLIONS OF SNOWBIRDS SERVED", x + 42, GY - 59.6, 1.6, Col(0xf2c14e), bold: true)
                if dark > 0.3 { lights.append((x + 42, GY - 66, 34)); lights.append((x - 10, GY - 10, 26)) }
                top = 80
            case 11:
                // Dollar Corporal: the dollar store chain on Main (the game's joke name), with two stripes on the sign
                let sd = 1 - dark * 0.45
                facade(x - 40, GY - 22, 70, 22, Col(0xd8ccb4))
                c.R(x - 40, GY - 22, 70, 2, Col(0x8a7a66).shade(sd))
                c.R(x - 30, GY - 20, 50, 8, Col(0x3a5a3a).shade(1 - dark * 0.3))
                for q in 0..<2 { let cy = GY - 17.8 + Double(q) * 2.6; c.seg(x - 27, cy + 1.6, x - 24.5, cy, 0.9, Col(0xf2c14e)); c.seg(x - 24.5, cy, x - 22, cy + 1.6, 0.9, Col(0xf2c14e)) }
                g.text("DOLLAR CORPORAL", x - 3, GY - 16, 3.4, CREAM, bold: true)
                pane(x - 34, GY - 10, 14, 8); doorway(x - 10, GY - 11, 12, 11, GLASS.shade(1 - dark * 0.3)); pane(x + 10, GY - 10, 14, 8)
                c.R(x + 24, GY - 6, 4, 6, Col(0x5a6a7a).shade(sd))
                if dark > 0.3 { lights.append((x - 4, GY - 14, 30)) }
                top = 30
            case 12:
                // Echate: a small, bright Mexican food stand with a painted sign, papel picado and patio tables
                let sd = 1 - dark * 0.45
                facade(x - 26, GY - 20, 46, 20, Col(0xe8a050))
                c.R(x - 28, GY - 22, 50, 2.4, Col(0x2a8a6a).shade(sd))
                c.RR(x - 24, GY - 34, 42, 11, 1.5, Col(0xc83a2a).shade(1 - dark * 0.3))
                g.text("ECHATE", x - 3, GY - 29.6, 4.2, CREAM, bold: true)
                g.text("ANTOJITOS", x - 3, GY - 25.4, 2, Col(0xf2c14e), bold: true)
                let flags = [Col(0xe83a6a), Col(0xf2c14e), Col(0x3aa0d8), Col(0x5ac85a), Col(0xf28a3a)]
                for q in 0..<8 { let fx = x - 26 + Double(q) * 6; c.poly(flags[q % 5], [fx, GY - 21, fx + 5, GY - 21, fx + 4.4, GY - 17.6, fx + 0.6, GY - 17.6]) }
                pane(x - 22, GY - 15, 12, 8); doorway(x - 6, GY - 15, 8, 15, Col(0x4a3424)); pane(x + 6, GY - 15, 10, 8)
                for q in 0..<2 { let tx = x + 28 + Double(q) * 12; c.R(tx, GY - 6, 8, 1.2, Col(0xe8e0d0).shade(sd)); c.R(tx + 3.4, GY - 5, 1, 5, Col(0x8a8a88)); c.poly(Col(0x2a8a6a).shade(sd), [tx - 2, GY - 14, tx + 10, GY - 14, tx + 4, GY - 18]); c.R(tx + 3.6, GY - 14, 0.6, 8, Col(0x8a8a88)) }
                if dark > 0.3 { lights.append((x - 3, GY - 28, 26)) }
                top = 38
            case 13:
                // Family Dollar-ish: the other dollar store chain on Main (the game's joke name)
                let sd = 1 - dark * 0.45
                facade(x - 38, GY - 22, 66, 22, Col(0xe0d8c8))
                c.R(x - 30, GY - 20, 50, 8, Col(0xd85a2a).shade(1 - dark * 0.3))
                g.text("FAMILY DOLLAR-ISH", x - 5, GY - 16, 3.2, CREAM, bold: true)
                pane(x - 32, GY - 10, 14, 8); doorway(x - 10, GY - 11, 12, 11, GLASS.shade(1 - dark * 0.3)); pane(x + 8, GY - 10, 14, 8)
                c.R(x + 22, GY - 5, 4, 5, Col(0x8a8a88).shade(sd))
                if dark > 0.3 { lights.append((x - 4, GY - 14, 28)) }
                top = 30
            case 14:
                // Desert Gardens: the rock, gem and mineral show, white canopies over long tables of rough and slabs
                let sd = 1 - dark * 0.45
                c.R(x - 8, GY - 30, 1.6, 30, wood); c.R(x + 30, GY - 30, 1.6, 30, wood)
                c.RR(x - 12, GY - 42, 48, 13, 1.5, Col(0x3a6a4a).shade(1 - dark * 0.3))
                g.text("DESERT GARDENS", x + 12, GY - 37.4, 3, CREAM, bold: true)
                g.text("ROCK GEM & MINERAL SHOW", x + 12, GY - 33, 1.6, Col(0xf2c14e), bold: true)
                for q in 0..<3 {
                    let tx = x - 60 + Double(q) * 36
                    c.poly(Col(0xf4f0e8).shade(sd), [tx - 2, GY - 16, tx + 16, GY - 24, tx + 34, GY - 16])
                    c.R(tx - 2, GY - 16, 36, 2, Col(0xe0dcd2).shade(sd))
                    c.R(tx, GY - 14, 0.8, 14, Col(0x9a9a96)); c.R(tx + 31, GY - 14, 0.8, 14, Col(0x9a9a96))
                    c.R(tx + 3, GY - 7, 26, 1.4, Col(0xd8d0c0).shade(sd)); c.R(tx + 5, GY - 6, 0.8, 6, Col(0x6a6a66)); c.R(tx + 26, GY - 6, 0.8, 6, Col(0x6a6a66))
                    for r in 0..<6 { let rc = [Col(0x9a6ad8), Col(0xe8e4f0), Col(0x5aa0a0), Col(0xd8a04a), Col(0xa04a3a), Col(0x7a7a7a)][(r + q) % 6]; c.ell(tx + 6 + Double(r) * 3.8, GY - 8.2, 1.6, 1, rc.shade(sd)) }
                }
                if dark > 0.3 { lights.append((x - 24, GY - 14, 40)) }
                top = 46
            case 15:
                // Dentist Row in Los Algodones: a block of painted storefronts, every one a dental office or a pharmacy
                let sd = 1 - dark * 0.45
                let fronts = [Col(0xe8a050), Col(0x5ab0c8), Col(0xe86a7a), Col(0xf2d06a), Col(0x8ac86a)]
                let names = ["DENTAL", "FARMACIA", "DENTISTA", "DENTAL", "OPTICA"]
                for q in 0..<5 {
                    let fx = x - 90 + Double(q) * 36
                    facade(fx, GY - 22, 34, 22, fronts[q])
                    c.R(fx + 2, GY - 21, 30, 6, Col(0xf4f0e8).shade(sd))
                    g.text(names[q], fx + 17, GY - 17.4, 2.4, Col(0x2a4a7a), bold: true)
                    doorway(fx + 12, GY - 12, 9, 12, Col(0x4a3424)); pane(fx + 3, GY - 11, 7, 6)
                }
                c.R(x - 8, GY - 8, 1, 8, Col(0x5a5a56)); c.RR(x - 14, GY - 16, 12, 8, 1, Col(0xf4f0e8)); g.text("CLEANING", x - 8, GY - 12.6, 1.4, Col(0xc83a2a), bold: true)
                top = 26
            case 16:
                // Blythe Cactus Farm: shade houses full of cactus, rows of potted plants out front, the farm sign
                let sd = 1 - dark * 0.45
                for q in 0..<2 {
                    let hx = x - 60 + Double(q) * 56
                    c.R(hx, GY - 22, 48, 22, Col(0x3a4a3a, 0.35)); c.R(hx - 1, GY - 24, 50, 2.4, Col(0x2a3a2a).shade(sd))
                    for r in 0..<5 { c.R(hx + Double(r) * 11.6, GY - 22, 1, 22, Col(0x8a8a86).shade(sd)) }
                    for r in 0..<8 { let px = hx + 3 + Double(r) * 5.6; c.R(px - 1.6, GY - 3, 3.2, 3, Col(0xb8643a).shade(sd)); c.RR(px - 1.2, GY - 9 - Double(r % 3) * 2, 2.4, 6 + Double(r % 3) * 2, 1.2, Col(0x4a8a4a).shade(sd)) }
                }
                for r in 0..<7 { let px = x + 2 + Double(r) * 7; c.R(px - 2, GY - 3.6, 4, 3.6, Col(0xb8643a).shade(sd)); c.ell(px, GY - 6, 2.6, 2.4, [Col(0x5a9a4a), Col(0x7aa85a), Col(0x4a7a5a)][r % 3].shade(sd)); if r % 2 == 0 { c.circ(px, GY - 8.6, 0.9, Col(0xe8507a)) } }
                c.R(x - 64, GY - 34, 1.4, 10, wood); c.R(x - 18, GY - 34, 1.4, 10, wood)
                c.RR(x - 68, GY - 42, 54, 10, 1.5, Col(0x3a5a3a).shade(1 - dark * 0.3))
                g.text("BLYTHE CACTUS FARM", x - 41, GY - 36.6, 2.8, CREAM, bold: true)
                top = 46
            case 17:
                // Glamis Beach Store: a low desert store on Highway 78 with a big sign, ice chest out front, trailers in the lot
                let sd = 1 - dark * 0.45
                facade(x - 34, GY - 18, 58, 18, Col(0xe8dcc0))
                c.R(x - 36, GY - 20, 62, 2.4, Col(0x2a6a9a).shade(sd))
                c.RR(x - 30, GY - 32, 50, 11, 1.5, Col(0x2a6a9a).shade(1 - dark * 0.3))
                g.text("GLAMIS BEACH STORE", x - 5, GY - 26, 2.6, CREAM, bold: true)
                pane(x - 28, GY - 13, 14, 8); doorway(x - 10, GY - 14, 9, 14, Col(0x4a3424)); pane(x + 4, GY - 13, 14, 8)
                c.R(x + 26, GY - 9, 12, 9, Col(0xe8f0f8).shade(sd)); g.text("ICE", x + 32, GY - 4.6, 2.6, Col(0x2a6a9a), bold: true)
                if dark > 0.3 { lights.append((x - 5, GY - 26, 30)) }
                top = 36
            case 18:
                // the QIA community center: a long low hall with a big sign, a banner for the Pow Wow, folks out front
                let sd = 1 - dark * 0.45
                facade(x - 60, GY - 22, 110, 22, Col(0xe0d4bc))
                c.R(x - 62, GY - 25, 114, 3, Col(0x8a5a3a).shade(sd))
                c.RR(x - 40, GY - 36, 70, 11, 1.5, Col(0x3a5a8a).shade(1 - dark * 0.3))
                g.text("QIA  ·  QUARTZSITE IMPROVEMENT ASSN", x - 5, GY - 29.6, 2.2, CREAM, bold: true)
                c.R(x - 52, GY - 19, 40, 6, Col(0xf2c14e).shade(sd)); g.text("POW WOW ROCK & GEM SHOW", x - 32, GY - 15.4, 1.6, Col(0x5a3e2a), bold: true)
                doorway(x - 6, GY - 16, 12, 16, Col(0x4a3424)); pane(x + 12, GY - 15, 14, 8); pane(x + 30, GY - 15, 14, 8)
                if dark > 0.3 { lights.append((x - 5, GY - 26, 40)) }
                top = 40
            case 19:
                // the Roadrunners gem and mineral club workshop: a metal shop building, the club sign, slabs and rough on a table out front
                let sd = 1 - dark * 0.45
                facade(x - 36, GY - 20, 64, 20, Col(0xb8bcc0))
                for q in 0..<9 { c.R(x - 34 + Double(q) * 7, GY - 20, 0.6, 20, Col(0x9a9ea2).shade(sd)) }
                c.RR(x - 30, GY - 32, 52, 10, 1.5, Col(0x8a3a2a).shade(1 - dark * 0.3))
                g.text("ROADRUNNERS GEM & MINERAL CLUB", x - 4, GY - 26.4, 1.8, CREAM, bold: true)
                c.R(x - 22, GY - 16, 16, 16, Col(0x3a3a38).shade(sd))
                c.R(x + 30, GY - 6, 20, 1.4, Col(0x8a6a4a).shade(sd)); c.R(x + 31, GY - 5, 0.8, 5, Col(0x5a5a56)); c.R(x + 48, GY - 5, 0.8, 5, Col(0x5a5a56))
                for r in 0..<6 { c.ell(x + 33 + Double(r) * 3, GY - 7, 1.4, 0.8, [Col(0x9a6ad8), Col(0x5aa0a0), Col(0xd8a04a)][r % 3].shade(sd)) }
                top = 36
            case 8:
                // Daniel's Really Good Fresh Jerky: a roadside store under a giant sign, and the Jerky Mine out front
                let sd = 1 - dark * 0.45
                facade(x - 30, GY - 22, 52, 22, Col(0xe8d8b8))
                c.R(x - 32, GY - 25, 56, 3, Col(0x8a2a1e).shade(sd))
                c.RR(x - 34, GY - 44, 60, 16, 1.5, Col(0xf2c418).shade(1 - dark * 0.3))
                g.text("DANIEL'S", x - 4, GY - 39.6, 3.8, Col(0x8a2a1e), bold: true)
                g.text("REALLY GOOD FRESH JERKY", x - 4, GY - 34.2, 2.5, Col(0x3a2a1e), bold: true)
                c.R(x - 18, GY - 28, 1.2, 3, Col(0x6a6a6a)); c.R(x + 10, GY - 28, 1.2, 3, Col(0x6a6a6a))
                pane(x - 26, GY - 16, 14, 9); doorway(x - 6, GY - 17, 10, 17, Col(0x5a3a22)); pane(x + 8, GY - 16, 10, 9)
                // the Jerky Mine: a little timbered portal for your photo
                c.poly(Col(0x9a7a5a).shade(sd), [x + 26, GY + 1, x + 30, GY - 16, x + 46, GY - 18, x + 52, GY + 1])
                c.arch(x + 33, GY - 12, 12, 13, Col(0x1c1410))
                c.R(x + 31.6, GY - 14, 14.8, 2, Col(0x7a5632).shade(sd)); c.R(x + 31.6, GY - 12, 1.6, 12, Col(0x7a5632).shade(sd)); c.R(x + 44.8, GY - 12, 1.6, 12, Col(0x7a5632).shade(sd))
                g.text("JERKY MINE", x + 39, GY - 19.6, 2, Col(0x3a2a1e), bold: true)
                if dark > 0.3 { lights.append((x - 4, GY - 36, 30)) }
                top = 50
            case 9:
                // Camel Camp Coffeehouse: a little shop with a shaded porch and a camel on the sign
                let sd = 1 - dark * 0.45
                facade(x - 26, GY - 22, 46, 22, Col(0xd8b890))
                c.poly(Col(0x6a4a32).shade(sd), [x - 30, GY - 15, x + 24, GY - 15, x + 28, GY - 11, x - 34, GY - 11])
                for px2 in [-30.0, -2.0, 24.0] { c.R(x + px2, GY - 11, 1, 11, Col(0x6a4a32).shade(sd)) }
                c.RR(x - 24, GY - 34, 42, 11, 1.5, Col(0x3a2a1e).shade(1 - dark * 0.3))
                g.text("CAMEL CAMP", x - 3, GY - 30.2, 3.2, Col(0xf2c14e), bold: true)
                g.text("COFFEEHOUSE", x - 3, GY - 26.4, 2.2, CREAM, bold: true)
                camelSculpture(x + 30, GY + 1, 2)
                for q in 0..<2 { let tx = x - 22 + Double(q) * 14; c.R(tx, GY - 5, 7, 1, Col(0xe8e0d0).shade(sd)); c.R(tx + 3, GY - 4, 1, 4, Col(0x8a8a88)) }
                doorway(x - 6, GY - 15, 8, 15, Col(0x4a3424)); pane(x + 6, GY - 14, 10, 8)
                if dark > 0.3 { lights.append((x - 4, GY - 10, 24)) }
                top = 42
            default:
                // Coyote Fresh Foods, with a howling coyote on the sign
                // rustic board-and-batten front under a pitched roof, a camel out front, feather flags
                let boards = Col(0x8a5a3a).shade(1 - dark * 0.45)
                facade(x - 40, GY - 26, 80, 26, Col(0x9a6a44))
                var bb = x - 40.0
                while bb < x + 40 { c.R(bb, GY - 26, 0.7, 26, boards); bb += 4 }
                c.poly(Col(0x6a4430).shade(1 - dark * 0.4), [x - 44, GY - 26, x, GY - 34, x + 44, GY - 26])
                camelSculpture(x - 58, GY + 1, 4)
                featherFlag(x + 50, GY + 1, 3, 4); featherFlag(x + 60, GY + 1, 0, 5)
                c.RR(x - 34, GY - 44, 68, 10, 2, Col(0x3a2a1e))
                g.text("COYOTE FRESH FOODS", x + 5, GY - 39, 3.4, Col(0xf2c14e), bold: true)
                let cy = Col(0xf2c14e)
                c.ell(x - 26, GY - 35, 2.6, 1.3, cy); c.circ(x - 23.4, GY - 37.6, 1, cy)
                c.seg(x - 23, GY - 38, x - 21.6, GY - 40.2, 0.6, cy); c.seg(x - 28.4, GY - 35, x - 30.6, GY - 33.6, 0.6, cy)
                c.seg(x - 27.6, GY - 34, x - 28, GY - 32.4, 0.5, cy); c.seg(x - 24.6, GY - 34, x - 24.4, GY - 32.4, 0.5, cy)
                pane(x - 34, GY - 20, 18, 10); pane(x + 16, GY - 20, 18, 10); doorway(x - 6, GY - 20, 12, 20, Col(0x4a3424))
                let fruit: [Col] = [Col(0xd9412e), Col(0xf29a2e), Col(0x6aa84a)]
                for j in 0..<3 {
                    let bx = x + 46 + Double(j) * 9
                    c.RR(bx, GY - 6, 8, 6, 1, Col(0xa98558))
                    for q in 0..<3 { c.circ(bx + 1.6 + Double(q) * 2.4, GY - 6.4, 1.3, fruit[j]) }
                }
                top = 50
            }
        case .tools:
            // K&B Tools sets up under a big white frame tent at the show grounds: open sides, tables and racks of tools
            let vinyl = Col(0xf4f2ec).shade(1 - dark * 0.4)
            for q in 0..<5 { c.R(x - 60 + Double(q) * 30 - 0.6, GY - 26, 1.2, 26, Col(0x8a8f96)) }
            for q in 0..<4 {
                let px = x - 60 + Double(q) * 30
                c.poly(vinyl, [px - 1, GY - 26, px + 15, GY - 40, px + 31, GY - 26])
                c.poly(vinyl.shade(0.9), [px + 15, GY - 40, px + 31, GY - 26, px + 22, GY - 26])
                c.R(px - 1, GY - 26, 32, 3.4, vinyl.shade(0.94))
            }
            c.RR(x - 36, GY - 54, 72, 12, 2, Col(0xf2c418).shade(1 - dark * 0.3))
            g.text("K&B", x - 14, GY - 48, 7.4, Col(0x2a1e14), bold: true)
            g.text("TOOLS", x + 12, GY - 48, 4.6, Col(0x2a1e14), bold: true)
            c.R(x - 30, GY - 42, 0.8, 4, Col(0x6a6a6a)); c.R(x + 30, GY - 42, 0.8, 4, Col(0x6a6a6a))
            // everything under the sun: a pegboard wall of hand tools, shelves of boxed goods, bins, buckets,
            // tarps, hoses, cords, ladders, a row of red tool chests, generators, and the dollar tables out front
            let sh = 1 - dark * 0.4
            c.R(x - 57, GY - 23, 114, 15, Col(0xb89a6a).shade(1 - dark * 0.5))
            for q in 0..<38 { for r in 0..<4 { c.circ(x - 55.5 + Double(q) * 3, GY - 21.6 + Double(r) * 3.6, 0.15, Col(0x6a5238, 0.6)) } }
            let tc: [Col] = [Col(0xc8281e), Col(0x2e4a7a), Col(0xf2c418), Col(0x3a3a3e), Col(0x3f8f6a), Col(0xe8782e)]
            for q in 0..<9 {
                let hx = x - 53 + Double(q) * 4.2
                switch q % 3 {
                case 0: c.R(hx, GY - 21, 0.6, 6, Col(0x8a6238)); c.R(hx - 1, GY - 21.6, 2.8, 1.4, Col(0x5a5a5e))
                case 1: c.R(hx, GY - 21, 0.7, 6.4, Col(0xa8a8ac)); c.arcStroke(hx + 0.35, GY - 21.6, 1, PI * 0.2, PI * 1.8, 0.5, Col(0xa8a8ac))
                default: c.R(hx, GY - 15.6, 0.7, 1.4, tc[q % 6].shade(sh)); c.poly(Col(0xc8c8cc), [hx - 0.6, GY - 15.6, hx + 0.35, GY - 21.6, hx + 1.3, GY - 15.6])
                }
            }
            for q in 0..<4 { c.poly(Col(0xc8c8cc), [x - 13 + Double(q) * 6, GY - 21, x - 8.4 + Double(q) * 6, GY - 21, x - 9.4 + Double(q) * 6, GY - 18.6, x - 13 + Double(q) * 6, GY - 18.6]); c.RR(x - 14 + Double(q) * 6, GY - 19.6, 1.6, 3, 0.4, tc[(q + 1) % 6].shade(sh)) }
            for q in 0..<5 { c.ellStroke(x + 16 + Double(q) * 5, GY - 18.4, 1.9, 1.9, 0.7, [Col(0xe8782e), Col(0xf2c418), Col(0x3f8f6a), Col(0x2a2a2e), Col(0xe8782e)][q].shade(sh)) }
            for q in 0..<7 { c.R(x + 42 + Double(q) * 2, GY - 22, 0.9, 5 + Double(q % 3), tc[q % 6].shade(sh)) }
            // a shelf of boxed goods
            c.R(x - 57, GY - 15.4, 114, 0.6, Col(0x6a5238))
            for q in 0..<26 { c.R(x - 56 + Double(q) * 4.3, GY - 14.6 + Double(q % 2), 3.6, 4.4 - Double(q % 2), [Col(0xf2c418), Col(0xc8281e), Col(0x2e4a7a), Col(0xe8e4dc), Col(0x3f8f6a), Col(0x1c1a1a), Col(0xe8782e)][q % 7].shade(sh)); c.R(x - 55.4 + Double(q) * 4.3, GY - 13 + Double(q % 2), 2.4, 0.5, Col(0xffffff, 0.6)) }
            // ladders leaning on a pole, a stack of tarps, coiled hose
            c.seg(x - 59, GY, x - 55.6, GY - 24, 0.5, Col(0xc8c8cc)); c.seg(x - 56.4, GY, x - 53, GY - 24, 0.5, Col(0xc8c8cc)); for q in 0..<8 { c.seg(x - 58.6 + Double(q) * 0.42, GY - 2 - Double(q) * 2.8, x - 56 + Double(q) * 0.42, GY - 2 - Double(q) * 2.8, 0.35, Col(0xc8c8cc)) }
            for q in 0..<6 { c.RR(x + 46, GY - 2 - Double(q) * 1.6, 11, 1.5, 0.4, [Col(0x2e5a9a), Col(0x8a6238), Col(0x4a6a4a), Col(0xc8c8cc), Col(0x2e5a9a), Col(0xe8782e)][q].shade(sh)) }
            c.ellStroke(x + 62, GY - 3.6, 3.2, 3.2, 1.1, Col(0x3f8f6a).shade(sh)); c.ellStroke(x + 62, GY - 3.6, 1.6, 1.6, 0.9, Col(0x3f8f6a).shade(sh * 0.85))
            // three long tables, each a different heap
            for q in 0..<3 {
                let tx = x - 52 + Double(q) * 33
                c.R(tx, GY - 8, 29, 1.4, Col(0x8a6238)); c.R(tx + 1, GY - 6.6, 1, 6.6, Col(0x6a6a6a)); c.R(tx + 27, GY - 6.6, 1, 6.6, Col(0x6a6a6a))
                c.R(tx, GY - 6.6, 29, 2.6, Col(0xf2c418).shade(sh)); g.text(["1 COIN TABLE", "5 COIN TABLE", "TOOLS · KNIVES · LIGHTS"][q], tx + 14.5, GY - 5.2, 1.7, Col(0x2a1e14), bold: true)
                if q == 0 {
                    for k in 0..<7 { c.RR(tx + 1 + Double(k) * 4, GY - 12, 3.4, 4, 0.5, tc[k % 6].shade(sh)); c.R(tx + 1.4 + Double(k) * 4, GY - 12.8, 2.6, 0.8, Col(0x3a3a3e)) }
                } else if q == 1 {
                    for k in 0..<5 { c.poly(tc[(k + 2) % 6].shade(sh), [tx + 1 + Double(k) * 5.6, GY - 8, tx + 1.6 + Double(k) * 5.6, GY - 12.4, tx + 5 + Double(k) * 5.6, GY - 12.4, tx + 5.6 + Double(k) * 5.6, GY - 8]); c.arcStroke(tx + 3.3 + Double(k) * 5.6, GY - 12.4, 1.8, PI, PI * 2, 0.3, Col(0x8a8f96)) }
                } else {
                    for k in 0..<9 { c.RR(tx + 1 + Double(k) * 3.1, GY - 9.6 - Double(k % 3) * 0.8, 2.6, 1.6 + Double(k % 3) * 0.8, 0.4, k % 2 == 0 ? Col(0x1c1a1a) : Col(0xa8a8ac)); c.circ(tx + 1.4 + Double(k) * 3.1, GY - 9 - Double(k % 3) * 0.8, 0.5, Col(0xfff2c0)) }
                }
            }
            // red rolling tool chests and a pair of generators by the entrance
            for q in 0..<2 {
                let cx0 = x - 74 + Double(q) * 9
                c.RR(cx0, GY - 13, 8, 12, 0.6, Col(0xc8281e).shade(sh)); for k in 0..<5 { c.R(cx0 + 0.8, GY - 12 + Double(k) * 2.2, 6.4, 0.3, Col(0x7a1812)); c.R(cx0 + 2.6, GY - 11.4 + Double(k) * 2.2, 2.8, 0.4, Col(0xc8c8cc)) }
                c.circ(cx0 + 1.4, GY - 0.6, 0.8, Col(0x1c1a1a)); c.circ(cx0 + 6.6, GY - 0.6, 0.8, Col(0x1c1a1a))
            }
            for q in 0..<2 { let gx = x + 68 + Double(q) * 9; c.RR(gx, GY - 6.4, 7.4, 6, 0.8, [Col(0xc8281e), Col(0xf2c418)][q].shade(sh)); c.R(gx + 1, GY - 7.6, 5.4, 1.2, Col(0x2a2a2a)); c.R(gx + 1.2, GY - 4.6, 2.4, 1.6, Col(0x1c1a1a)); c.circ(gx + 5.4, GY - 3.6, 0.8, Col(0x1c1a1a)) }
            // flags along the eave, and the shoppers
            for q in 0..<14 { c.poly([Col(0xc8281e), Col(0xf4f4f0), Col(0x2e4a7a)][q % 3].shade(sh), [x - 58 + Double(q) * 8.4, GY - 26, x - 53 + Double(q) * 8.4, GY - 26, x - 55.5 + Double(q) * 8.4, GY - 22.6]) }
            if g.phase == .play && dark < 0.7 { person(x - 20, GY + 1, 516, 1, 0, false); person(x + 18, GY + 1, 519, -1, 0, false) }
            if g.phase == .play { person(x + 40, GY + 1, 512, -1, 0, false) }
            if dark > 0.3 { lights.append((x - 30, GY - 22, 24)); lights.append((x + 30, GY - 22, 24)) }
            label = false
            top = 62
        case .skoolie:
            if g.phase == .play && !g.on(EV_SKOOL) {
                c.R(x - 1, GY - 22, 2, 22, wood)
                c.RR(x - 34, GY - 36, 68, 16, 2, Col(0x7a5a3a))
                g.text("SKOOLIEPALOOZA", x, GY - 31, 5, GOLD, bold: true)
                g.text("Jan 16–26 (projected)", x, GY - 25, 3.6, CREAM)
                label = false
                top = 44
                break
            }
            rig(.skoolie, x - 58, GY, 2, -1)
            // a painted awning off the bus, a table of skulls, antlers and bottles, and prayer flags
            c.seg(x + 30, GY, x + 30, GY - 24, 1, wood)
            c.poly(Col(0xb5452f), [x - 2, GY - 25, x + 32, GY - 23, x + 32, GY - 20, x - 2, GY - 22])
            let flags: [Col] = [Col(0xd9412e), Col(0xf2c14e), Col(0x3f8f8a), Col(0x9a5ad0), Col(0xf29a2e)]
            for j in 0..<5 {
                let fx = x + 1 + Double(j) * 6
                c.poly(flags[j], [fx, GY - 21, fx + 4, GY - 21 + Double(j) * 0.4, fx + 2, GY - 16.5])
            }
            c.R(x + 2, GY - 9, 28, 9, Col(0x4a2f4a))
            c.R(x + 1, GY - 10, 30, 1.4, Col(0x6a4a6a))
            skull(x + 8, GY - 10, 1)
            skull(x + 17, GY - 10, 0.75)
            c.RR(x + 22, GY - 15, 2, 5, 0.6, Col(0x3f8f8a)); c.RR(x + 25.5, GY - 14, 2, 4, 0.6, Col(0xb5651d))
            person(x + 38, GY + 2, 1, -1, 0, false)
            g.text("SKOOLIEPALOOZA", x - 30, GY - 54, 6.5, GOLD, bold: true)
            g.text("Be nice · leave no trace · pay it forward", x - 30, GY - 47, 4, CREAM.alpha(0.9))
            label = false
            top = 46
            // a drum circle going by the table, macrame hung from the awning pole, a chalkboard of the day's open buses
            let ksd = 1 - dark * 0.4
            for q in 0..<2 {
                let dx0 = x + 50 + Double(q) * 9
                c.RR(dx0 - 1.6, GY - 5, 3.2, 5, 1, Col(0x8a5a32).shade(ksd)); c.ell(dx0, GY - 5, 1.8, 0.6, Col(0xe8dcc4).shade(ksd))
                seated(dx0 - 4, GY - 3, 960 + q, sin(NOW * 9 + Double(q)) * 0.4)
            }
            for q in 0..<5 { c.curve(x + 30, GY - 23, x + 28 + Double(q) * 0.8, GY - 18, x + 29 + Double(q) * 0.6, GY - 13 - Double(q % 2) * 2, 0.25, Col(0xe8dcc4).shade(ksd)) }
            c.R(x + 67, GY - 12, 0.6, 12, wood.shade(ksd)); c.R(x + 72, GY - 12, 0.6, 12, wood.shade(ksd)); c.R(x + 65, GY - 17, 10, 8, Col(0x24322a))
            g.text("BUS TOURS", x + 70, GY - 15, 1.4, Col(0xf2c14e), bold: true); g.text("2PM · 4PM", x + 70, GY - 12.6, 1.3, Col(0xf4f1ea))
        case .hall:
            // Town Hall: adobe with a parapet and a flag
            let adobe = Col(0xd9b48a)
            facade(x - 40, GY - 32, 80, 32, adobe)
            c.R(x - 42, GY - 36, 84, 5, adobe.shade(1.08))
            c.R(x - 12, GY - 40, 24, 5, adobe.shade(1.08))
            for j in 0..<6 { c.R(x - 36 + Double(j) * 14, GY - 30, 1.4, 2, Col(0x6a4a2a)) }
            doorway(x - 7, GY - 22, 14, 22, Col(0x5a3a22)); c.R(x - 0.3, GY - 22, 0.6, 22, Col(0x3a2414))
            pane(x - 33, GY - 22, 14, 10); pane(x + 19, GY - 22, 14, 10)
            g.text("TOWN HALL", x, GY - 29, 4.6, Col(0x5a3a22), bold: true)
            c.R(x + 48, GY - 48, 0.8, 48, Col(0xb8b8b4))
            for j in 0..<4 { c.R(x + 49, GY - 48 + Double(j) * 2, 10 + sin(NOW * 3 + Double(j)) * 0.6, 1, j % 2 == 0 ? Col(0xc8281e) : Col(0xf4f4f0)) }
            c.R(x + 49, GY - 48, 4, 4, Col(0x2a3a7a))
            label = false
            top = 50
            // a bronze plaque by the door, agave in a planter, a bench, a bike at the rack, the council notice in a glass case
            let tsd = 1 - dark * 0.4
            c.RR(x + 9, GY - 18, 5, 4, 0.6, Col(0x8a6a2a).shade(tsd)); c.R(x + 9.8, GY - 16.6, 3.4, 0.3, Col(0xd8b048)); c.R(x + 9.8, GY - 15.6, 3.4, 0.3, Col(0xd8b048))
            for px in [x - 22.0, x + 22.0] {
                c.RR(px - 3.4, GY - 3.6, 6.8, 3.6, 0.6, Col(0xb88a5a).shade(tsd))
                for q in 0..<7 { let a = -PI + Double(q) / 6 * PI; c.seg(px, GY - 3.4, px + cos(a) * 4, GY - 3.4 + sin(a) * 4.2, 0.6, Col(0x6a8a6a).shade(tsd)) }
            }
            c.R(x - 54, GY - 5, 12, 1.2, wood.shade(tsd)); c.R(x - 53, GY - 4, 0.8, 4, Col(0x3a3a3e)); c.R(x - 43.4, GY - 4, 0.8, 4, Col(0x3a3a3e))
            c.ellStroke(x + 31, GY - 2, 2, 2, 0.4, Col(0x2a2a2e)); c.ellStroke(x + 37, GY - 2, 2, 2, 0.4, Col(0x2a2a2e)); c.seg(x + 31, GY - 2, x + 34, GY - 5, 0.5, Col(0x2e5a9a)); c.seg(x + 34, GY - 5, x + 37, GY - 2, 0.5, Col(0x2e5a9a)); c.seg(x + 34, GY - 5, x + 35.6, GY - 6, 0.4, Col(0x2a2a2e))
            c.RR(x + 36, GY - 22, 8, 9, 0.6, Col(0x3a3a3e).shade(tsd)); c.R(x + 37, GY - 21, 6, 7, Col(0xdcd4c0).shade(tsd)); for q in 0..<4 { c.R(x + 37.8, GY - 20 + Double(q) * 1.5, 4.4, 0.3, Col(0x3a3a3e, 0.6)) }
        case .lot:
            c.seg(x - 72, GY, x - 72, GY - 58, 1.2, Col(0xdddddd))
            c.seg(x + 72, GY, x + 72, GY - 58, 1.2, Col(0xdddddd))
            c.curve(x - 72, GY - 58, x, GY - 50, x + 72, GY - 58, 0.6, Col(0xffffff, 0.8))
            let pen: [Col] = [Col(0xd9412e), Col(0xf2c14e), Col(0x3a6ea5), Col(0xf4f1ea)]
            for j in 0..<13 {
                let f = (Double(j) + 0.5) / 13
                let fx = x - 72 + f * 144
                let fy = GY - 58 + 4 * (1 - (2 * f - 1) * (2 * f - 1))
                c.poly(pen[j % 4], [fx - 2.4, fy, fx + 2.4, fy, fx, fy + 5 + sin(NOW * 3 + Double(j)) * 0.6])
            }
            if g.phase == .play, let nx = g.nextRig() { rig(nx, x + 4, GY, 0, -1) } else { rig(.classC, x + 4, GY, 0, -1) }
            top = 66
            // the sales office trailer, a salesman out front, feather flags along the curb, a TRADE-INS WELCOME banner on the fence
            let lsd = 1 - dark * 0.4
            c.RR(x - 66, GY - 14, 22, 12, 2, Col(0xf4f1ea).shade(lsd)); c.R(x - 66, GY - 9, 22, 1, Col(0x2e5a9a).shade(lsd)); pane(x - 62, GY - 12, 5, 3.4); c.R(x - 52, GY - 12, 4.4, 10, Col(0xd8d0c0).shade(lsd))
            g.text("SALES", x - 55, GY - 15.4, 2, Col(0x2e5a9a), bold: true)
            for q in 0..<3 { featherFlag(x - 40 + Double(q) * 44, GY + 1, q + 1, Double(q) + 40) }
            if g.phase == .play && dark < 0.5 { person(x - 34, GY + 3, 880, 1, 0, false) }
            c.R(x + 46, GY - 14, 24, 6, Col(0xc8281e).shade(lsd)); g.text("TRADE-INS WELCOME", x + 58, GY - 11, 1.8, Col(0xf4f1ea), bold: true)
        case .rides:
            c.seg(x - 40, GY, x - 40, GY - 30, 1, Col(0xdddddd))
            c.seg(x + 40, GY, x + 40, GY - 30, 1, Col(0xdddddd))
            c.RR(x - 30, GY - 40, 60, 11, 2, Col(0x2a2a2e))
            g.text("RIDES FOR SALE", x, GY - 34.4, 4.8, GOLD, bold: true)
            let shown = g.phase == .play ? min(g.toy + 1, TOYS.count - 1) : 5
            toy(shown, x + 6, GY + 2, -1, -1, 0)
            label = false
            top = 46
            // a helmet rack, a stack of tires, a price tag swinging off the handlebar, a ramp for loading
            let rsd = 1 - dark * 0.4
            c.R(x - 32, GY - 10, 0.6, 10, Col(0x6a6a6a)); c.R(x - 36, GY - 10, 8.6, 0.6, Col(0x6a6a6a))
            for q in 0..<3 { c.dome(x - 35 + Double(q) * 3, GY - 9, 1.4, [Col(0xc8281e), Col(0x2a2a2e), Col(0xf4f4f0)][q].shade(rsd)) }
            for q in 0..<3 { c.ell(x + 34, GY - 1.2 - Double(q) * 2.4, 4, 1.3, Col(0x1c1a1a)); c.ell(x + 34, GY - 1.2 - Double(q) * 2.4, 2, 0.6, Col(0x3a3a3e)) }
            let tg = sin(NOW * 2) * 0.6
            c.seg(x - 2, GY - 15, x - 2 + tg, GY - 11.6, 0.2, Col(0xf4f1ea)); c.RR(x - 3.4 + tg, GY - 11.6, 3, 2, 0.3, Col(0xf2c14e)); g.text("SALE", x - 1.9 + tg, GY - 10.6, 0.9, INK, bold: true)
            c.poly(Col(0x8a8f96).shade(rsd), [x + 18, GY + 1, x + 28, GY + 1, x + 28, GY - 4])
        case .station:
            // the La Posa South dump lanes and water faucets
            c.R(x - 30, GY - 1, 60, 1.6, Col(0x8a8580))
            c.R(x - 4, GY - 1.6, 8, 1, Col(0x3a3a3a))
            for side in [-18.0, 18.0] {
                c.R(x + side - 0.8, GY - 14, 1.6, 14, Col(0x4a6a8a))
                c.R(x + side - 3, GY - 15, 6, 1.6, Col(0x4a6a8a))
                c.circ(x + side, GY - 12, 1.4, Col(0x2a6aa8))
            }
            c.R(x - 1, GY - 26, 1.6, 26, Col(0x8a8f96)); c.RR(x - 16, GY - 34, 32, 9, 1.4, Col(0x2a5a8a))
            g.text("DUMP · WATER", x, GY - 29.6, 3.6, CREAM, bold: true)
            label = false
            top = 42
            // a wet patch under each faucet with a drip falling, the hoses coiled on their hooks, the rules sign, a grate at the dump inlet
            let ssd = 1 - dark * 0.45
            for side in [-18.0, 18.0] {
                c.ell(x + side, GY + 0.6, 4, 0.8, Col(0x5a4a3a, 0.5))
                let dp = (NOW * 1.5 + side).truncatingRemainder(dividingBy: 1); c.circ(x + side, GY - 11 + dp * 10, 0.35, Col(0x8ab4e8, 0.8 * (1 - dp)))
                c.ellStroke(x + side + (side < 0 ? -3.4 : 3.4), GY - 8, 1.8, 2.4, 0.5, side < 0 ? Col(0x3a8a4a) : Col(0x2e5a9a))
            }
            for q in 0..<4 { c.R(x - 3.4 + Double(q) * 2, GY - 1.6, 0.5, 1, Col(0x1a1a1a)) }
            c.R(x + 32, GY - 12, 0.6, 12, Col(0x8a8f96)); c.R(x + 28, GY - 20, 10, 8, Col(0xf4f4f0).shade(ssd))
            g.text("NOT FOR", x + 33, GY - 17.6, 1.3, Col(0xc8281e), bold: true); g.text("DRINKING", x + 33, GY - 15.8, 1.3, Col(0xc8281e), bold: true); g.text("RINSE HOSE", x + 33, GY - 13.6, 1.1, INK)
        case .gemworld:
            // Gem World on Main Street: a plain, tall metal warehouse. Tan ribbed siding, a low-pitched roof, a
            // simple sign, big roll-up doors. Out by the left corner stands the camel somebody welded from tire rims.
            // It sits well back from Main behind its own parking lot: the lot runs from the sidewalk up to the building,
            // and the warehouse is drawn smaller and higher at the back of it so it reads as farther away
            let S = 0.78, back = GY - 16.0
            let X = { (v: Double) -> Double in x + (v - x) * S }
            let gy = GY
            let Y = { (v: Double) -> Double in back + (v - gy) * S }
            let lotL = x - 166.0, lotR = x + 150.0
            c.R(lotL, back - 0.6, lotR - lotL, GY - back + 1.6, Col(0x86847e).shade(1 - dark * 0.5))
            c.R(lotL, back - 0.6, lotR - lotL, 1, Col(0x5e5c58).shade(1 - dark * 0.5))
            for k in 0..<13 { let lx = lotL + 8 + Double(k) * 24; c.seg(lx, GY - 0.6, lx + 5, back + 1.4, 0.5, Col(0xf4f1ea, 0.65 - dark * 0.3)) }
            for k in 0..<5 { c.R(lotL + 30 + Double(k) * 60, GY - 1.6, 8, 1.4, Col(0xd8d2c6).shade(1 - dark * 0.5)) }
            c.save(); c.translate(x, back); c.scale(S, S); c.translate(-x, -GY)
            let wall = Col(0xcfc4ac)
            let x0 = x - 145.0, bw = 290.0
            let hh = 62.0
            let sd = 1 - dark * 0.45
            c.R(x0, GY - hh, bw, hh + 1, wall.shade(sd))
            var sx = x0 + 2
            while sx < x0 + bw { c.R(sx, GY - hh, 0.5, hh, wall.shade(sd * 0.9)); c.R(sx + 1.2, GY - hh, 0.3, hh, wall.shade(sd * 1.06)); sx += 3.6 }
            c.R(x0, GY - 9, bw, 9, wall.shade(sd * 0.92)); c.R(x0, GY - 9.4, bw, 0.6, wall.shade(sd * 0.76))
            let roof = Col(0x9a9c9e).shade(sd)
            c.poly(roof, [x0 - 3, GY - hh, x0 + bw * 0.5, GY - hh - 9, x0 + bw + 3, GY - hh])
            c.R(x0 - 3, GY - hh - 0.6, bw + 6, 1.6, roof.shade(0.78))
            for q in 0..<3 { c.RR(x0 + 60 + Double(q) * 85, GY - hh - 8.6 + abs(Double(q) - 1) * 4.6, 6, 3, 1, roof.shade(0.86)) }
            c.R(x0 + 3, GY - hh + 2, 1, hh - 2, wall.shade(sd * 0.7)); c.R(x0 + bw - 4, GY - hh + 2, 1, hh - 2, wall.shade(sd * 0.7))
            // the sign: plain painted letters on a white board
            c.RR(x - 62, GY - hh + 6, 124, 15, 1, Col(0xf4f1ea).shade(1 - dark * 0.3)); c.R(x - 62, GY - hh + 19.4, 124, 1.6, Col(0x3a2c1e).shade(1 - dark * 0.3))
            g.text("GEM WORLD", x, Y(GY - hh + 12.4), 8.6 * S, Col(0x3a2c1e), bold: true)
            g.text("WHOLESALE  ·  ROUGH  ·  SLABS  ·  BEADS  ·  FINDINGS", x, Y(GY - hh + 25), 2.8 * S, Col(0x3a2c1e), bold: true)
            // three tall roll-up doors: steel shelving and crates in the dim inside
            let jewel: [Col] = [Col(0x9a5ad0), Col(0xf0f0f4), Col(0xe2742e), Col(0x2fa7a0), Col(0xc85a3a), Col(0x5a8ad0)]
            for d in 0..<3 {
                let dx = x0 + 34 + Double(d) * 90
                c.R(dx - 1, GY - 37, 44, 37, Col(0x8a8c8e).shade(sd))
                c.R(dx, GY - 35, 42, 35, Col(0x24201c))
                for r in 0..<4 { c.R(dx, GY - 35 + Double(r) * 1.6, 42, 0.5, Col(0xa8aaac).shade(sd)) }
                if dark > 0.35 { c.R(dx, GY - 28, 42, 28, Col(0xffc060, 0.2)); lights.append((X(dx + 21), Y(GY - 14), 30 * S)) }
                for r in 0..<4 {
                    let sy = GY - 25 + Double(r) * 6.2
                    c.R(dx + 2, sy + 4.2, 38, 0.6, Col(0x6a6e72))
                    for q in 0..<7 { c.R(dx + 3 + Double(q) * 5.2, sy + 0.6, 4.4, 3.6, [Col(0x9a8466), Col(0x8a7456), Col(0xa89474)][(q + r) % 3].shade(0.8 - dark * 0.3)); c.circ(dx + 5.2 + Double(q) * 5.2, sy + 0.9, 0.7, jewel[(q + r + d) % 6].shade(0.8 - dark * 0.3)) }
                }
                c.R(dx + 2, GY - 26, 0.7, 26, Col(0x6a6e72)); c.R(dx + 39.4, GY - 26, 0.7, 26, Col(0x6a6e72))
            }
            c.RR(x0 + bw - 20, GY - 20, 11, 20, 0.6, Col(0x6a6e72).shade(sd)); c.RR(x0 + bw - 18.4, GY - 17, 7.8, 6, 0.4, GLASS.shade(1 - dark * 0.3)); c.circ(x0 + bw - 11, GY - 9, 0.6, Col(0xd8c060))
            for w in 0..<2 { pane(x0 + 8 + Double(w) * 180, GY - 24, 16, 10) }
            // the rim camel: wheel rims for the body and hump, pipe legs and neck, a hubcap head
            let cx = x0 - 26.0
            let iron = Col(0x7a6a5e).shade(sd), rust = Col(0x8a4a2a).shade(sd), chrome = Col(0xb8bcc0).shade(sd)
            for lx in [-9.0, -5.0, 5.0, 9.0] { c.R(cx + lx - 0.6, GY - 14, 1.2, 14, iron); c.R(cx + lx - 1.4, GY - 1, 2.8, 1, iron.shade(0.8)) }
            for q in 0..<3 { c.ellStroke(cx - 7 + Double(q) * 7, GY - 17, 4.6, 4.6, 1.4, q == 1 ? rust : iron); c.circ(cx - 7 + Double(q) * 7, GY - 17, 1.4, chrome); for k in 0..<5 { let a2 = Double(k) / 5 * PI * 2; c.seg(cx - 7 + Double(q) * 7, GY - 17, cx - 7 + Double(q) * 7 + cos(a2) * 4, GY - 17 + sin(a2) * 4, 0.4, iron.shade(0.8)) } }
            c.ellStroke(cx, GY - 24.6, 4, 4, 1.3, rust); c.circ(cx, GY - 24.6, 1.2, chrome)
            c.seg(cx + 10, GY - 19, cx + 15, GY - 31, 1.6, iron); c.ellStroke(cx + 16.6, GY - 33, 2.6, 2.2, 1, chrome); c.circ(cx + 17.4, GY - 33.4, 0.4, INK)
            c.seg(cx + 15, GY - 35, cx + 14.4, GY - 37, 0.6, iron); c.seg(cx - 11, GY - 18, cx - 13.6, GY - 12, 0.6, iron)
            c.R(cx - 12, GY - 0.6, 26, 0.8, Col(0x5a4a3e))
            // the yard: pallets of flats, bins of rough rock, and a few boulders of rose quartz and amethyst
            for k in 0..<6 {
                let px = x0 + 12 + Double(k) * 48
                c.R(px, GY - 1.6, 20, 1.6, Col(0x8a6238))
                for r in 0..<(2 + k % 2) {
                    c.R(px + 1, GY - 4.6 - Double(r) * 3, 18, 3, Col(0xb8925e).shade(1 - Double(r) * 0.06 - dark * 0.3))
                    for q in 0..<5 { c.circ(px + 3 + Double(q) * 3.6, GY - 4 - Double(r) * 3, 0.9, jewel[(q + r + k) % 6]) }
                }
            }
            for k in 0..<4 {
                let bx = x0 + 36 + Double(k) * 62
                c.R(bx, GY - 6, 10, 6, Col(0x6a6a70).shade(1 - dark * 0.4))
                for q in 0..<4 { c.circ(bx + 1.6 + Double(q) * 2.3, GY - 6.2, 1.5, [Col(0xe8a8b8), Col(0x9a5ad0), Col(0xf0f0f4), Col(0x7ac0a0)][(q + k) % 4].shade(1 - dark * 0.3)) }
            }
            c.restore()
            // cars parked in the lot, nose-in and nose-out
            if g.phase == .play {
                toy(4, x - 118, GY - 1, 1, -1, 0, carTint(sp.x + 7)); toy(4, x + 22, GY - 1, -1, -1, 0, carTint(sp.x + 19)); toy(4, x + 112, GY - 1, 1, -1, 0, carTint(sp.x + 31))
                g.hits.append(Hit(id: 52, x: X(x0), y: Y(GY - 60), w: bw * S, h: GY - Y(GY - 60)))
            }
            let fc = Col(0xf4f4f0).shade(1 - dark * 0.45)
            for (f0, f1) in [(lotL + 2, x - 74.0), (x - 34.0, lotR - 2)] {
                c.R(f0, GY - 7, f1 - f0, 0.8, fc); c.R(f0, GY - 3.6, f1 - f0, 0.6, fc)
                var fp = f0
                while fp <= f1 { c.R(fp - 0.5, GY - 7.6, 1, 7.6, fc); fp += 12 }
            }
            label = false
            top = 76
            // the lot: somebody pushing a flatbed cart of rough, a couple carrying flats to the car, a forklift by the yard, a banner on the fence
            if g.phase == .play && dark < 0.5 {
                let gsd = 1 - dark * 0.4
                let wx0 = x - 70 + sin(NOW * 0.2) * 20
                person(wx0, GY + 2, 720, 1, NOW * 6, true)
                c.R(wx0 + 4, GY - 4, 10, 1, Col(0x6a6e72)); c.circ(wx0 + 5, GY - 2.6, 0.9, INK); c.circ(wx0 + 13, GY - 2.6, 0.9, INK); c.R(wx0 + 4, GY - 7, 0.6, 3, Col(0x6a6e72))
                for q in 0..<4 { c.circ(wx0 + 6 + Double(q) * 2, GY - 5, 1, [Col(0x9a5ad0), Col(0xe8a8b8), Col(0x8a7456), Col(0xf0f0f4)][q].shade(gsd)) }
                person(x + 60, GY + 2, 721, -1, 0, false); c.RR(x + 54.6, GY - 12, 5, 2.4, 0.3, Col(0xb8925e).shade(gsd))
            }
            c.R(x - 150, GY - 7, 36, 5, Col(0x2e5a9a).shade(1 - dark * 0.4)); g.text("OPEN 7 DAYS", x - 132, GY - 4.4, 2, Col(0xf4f1ea), bold: true)
            // Saturday evening: the potluck tables out front, a crowd with plates, string lights overhead
            if g.phase == .play && g.weekday == 6 && g.dayT > 0.5 && g.dayT < 0.8 && !g.inPast {
                for k in 0..<2 {
                    let tx = x + 30 + Double(k) * 26
                    c.R(tx - 10, GY - 6, 20, 1.2, Col(0xf4f1ea)); c.R(tx - 10, GY - 6, 20, 0.4, Col(0xc8281e))
                    c.seg(tx - 8, GY - 5, tx - 6, GY, 0.5, Col(0x8a8a88)); c.seg(tx + 8, GY - 5, tx + 6, GY, 0.5, Col(0x8a8a88))
                    for q in 0..<4 { let dx = tx - 7 + Double(q) * 4.6; c.ell(dx, GY - 7, 1.9, 0.8, [Col(0x8a3a1e), Col(0xd8b04a), Col(0x4a7a3a), Col(0xc85a3a)][(q + k) % 4]); c.ell(dx, GY - 6.4, 2.1, 0.5, Col(0xd8d8d4)) }
                }
                for k in 0..<6 { person(x + 22 + Double(k) * 9.5, GY + 2 + Double(k % 2), 300 + k, k % 2 == 0 ? 1 : -1, 0, false) }
                for k in 0..<12 { let lx = x + 18 + Double(k) * 5; c.circ(lx, GY - 22 + abs(sin(Double(k) * 0.6)) * 2, 0.6, Col(0xffd890, dark > 0.3 ? 1 : 0.5)) }
                if dark > 0.3 { lights.append((x + 44, GY - 14, 40)) }
            }
        case .park:
            // Town Park: shade ramadas and palms; banners and a crowd during the Rubber Tramp Rendezvous
            let rtr = g.phase == .play && g.on(EV_RTR)
            // Sunday mornings: a big griddle, volunteers in aprons, folding tables and a line for pancakes
            if g.phase == .play && g.weekday == 0 && g.dayT < 0.3 && !g.inPast {
                c.R(x - 62, GY - 8, 14, 1.4, Col(0x2a2a2a)); c.R(x - 62, GY - 6.6, 1, 6.6, Col(0x5a5a5e)); c.R(x - 49, GY - 6.6, 1, 6.6, Col(0x5a5a5e))
                for q in 0..<4 { c.ell(x - 59 + Double(q) * 3, GY - 8.6, 1.2, 0.4, Col(0xe8b860)) }
                for q in 0..<3 { let t = (NOW * 0.7 + Double(q) / 3).truncatingRemainder(dividingBy: 1); c.circ(x - 56 + Double(q) * 2, GY - 10 - t * 8, 0.8 + t, Col(0xffffff, 0.3 * (1 - t))) }
                person(x - 55, GY - 1, 410, 1, 0, false); c.R(x - 56.4, GY - 12, 2.8, 5, Col(0xf4f4f0, 0.9))
                for k in 0..<5 { person(x - 44 + Double(k) * 6, GY + 2, 420 + k, -1, NOW * 2, false) }
            }
            // the Off-Road Rendezvous: side-by-sides lined up on the grass with flags on whips
            if g.phase == .play && g.on(EV_ORR) {
                for k in 0..<3 {
                    let sx = x + 56 + Double(k) * 26
                    c.RR(sx - 10, GY - 9, 20, 5, 1.4, [Col(0xd9412e), Col(0x3a3a3e), Col(0xf2c14e)][k])
                    c.seg(sx - 6, GY - 9, sx - 3, GY - 16, 0.8, Col(0x1c1a1a)); c.seg(sx + 6, GY - 9, sx + 3, GY - 16, 0.8, Col(0x1c1a1a)); c.R(sx - 4, GY - 16.6, 8, 1, Col(0x1c1a1a))
                    wheelAt(sx - 6, GY, 3.4); wheelAt(sx + 6, GY, 3.4)
                    c.seg(sx - 9, GY - 9, sx - 10, GY - 26, 0.3, Col(0x1c1a1a)); c.poly(Col(0xf28a1e), [sx - 10, GY - 26, sx - 5 + sin(NOW * 4 + Double(k)) * 0.5, GY - 24.6, sx - 10, GY - 23])
                }
            }
            for side in [-22.0, 22.0] {
                c.R(x + side - 12, GY - 16, 1, 16, Col(0x8a8f96)); c.R(x + side + 11, GY - 16, 1, 16, Col(0x8a8f96))
                c.poly(Col(0x4f7a6a), [x + side - 15, GY - 16, x + side, GY - 22, x + side + 15, GY - 16])
                c.R(x + side - 8, GY - 7, 16, 1.4, wood)
            }
            palm(x - 48, GY + 1, 46, 3); palm(x + 50, GY + 1, 52, 7)
            if g.phase == .play && g.on(EV_WESTERN) {
                c.R(x - 26, GY - 6, 52, 6, Col(0x8a6238))
                c.R(x - 26, GY - 30, 1.4, 24, Col(0x5a3e24)); c.R(x + 24.6, GY - 30, 1.4, 24, Col(0x5a3e24))
                c.R(x - 30, GY - 38, 60, 9, Col(0x7a2f1e))
                g.text("BUCK CONNORS WESTERN DAYS", x, GY - 33.4, 3.4, GOLD, bold: true)
                for j in 0..<3 {
                    let bx = x - 12 + Double(j) * 12
                    person(bx, GY - 6, 0, 1, sin(NOW * 4 + Double(j)), false)
                    c.ell(bx + 2.6, GY - 13, 2.4, 1.6, Col(0x9a5a2a)); c.seg(bx + 4, GY - 13.6, bx + 8, GY - 17, 0.5, Col(0x6a4a2a))
                }
                for j in 0..<7 { person(x - 42 + Double(j) * 14, GY + 4, j % 4, j % 2 == 0 ? 1 : -1, 0, false) }
                label = false
            } else if rtr {
                c.R(x - 30, GY - 36, 60, 9, Col(0x3f8f8a))
                g.text("RUBBER TRAMP RENDEZVOUS", x, GY - 31.4, 3.6, CREAM, bold: true)
                for j in 0..<6 { person(x - 30 + Double(j) * 12, GY + 2, j % 4, j % 2 == 0 ? 1 : -1, 0, false) }
                label = false
            }
            top = 44
            // a swing set with a swing going, a drinking fountain, a picnic table, a trash can and a dog walker crossing the grass
            let psd = 1 - dark * 0.4
            let sx0 = x - 84.0
            c.seg(sx0 - 8, GY, sx0 - 5, GY - 16, 0.7, Col(0x8a8f96)); c.seg(sx0 - 2, GY, sx0 - 5, GY - 16, 0.7, Col(0x8a8f96))
            c.seg(sx0 + 8, GY, sx0 + 5, GY - 16, 0.7, Col(0x8a8f96)); c.seg(sx0 + 2, GY, sx0 + 5, GY - 16, 0.7, Col(0x8a8f96)); c.R(sx0 - 5, GY - 16.4, 10, 0.8, Col(0x8a8f96))
            let swa = sin(NOW * 2.2) * 0.4
            c.seg(sx0 - 2, GY - 16, sx0 - 2 + sin(swa) * 11, GY - 16 + cos(swa) * 11, 0.25, Col(0x3a3a3e)); c.seg(sx0 + 2, GY - 16, sx0 + 2 + sin(swa) * 11, GY - 16 + cos(swa) * 11, 0.25, Col(0x3a3a3e))
            c.R(sx0 - 2.4 + sin(swa) * 11, GY - 5.4 + cos(swa) * 0.2, 4.8, 0.8, Col(0xc8281e).shade(psd))
            c.RR(x + 70, GY - 6, 2.6, 6, 0.6, Col(0x8a8f96).shade(psd)); c.R(x + 69.4, GY - 6.6, 3.8, 0.8, Col(0x8a8f96).shade(psd))
            c.R(x + 76, GY - 4.4, 12, 0.9, wood.shade(psd)); c.seg(x + 78, GY - 3.6, x + 80, GY, 0.5, wood.shade(psd)); c.seg(x + 86, GY - 3.6, x + 84, GY, 0.5, wood.shade(psd)); c.R(x + 75, GY - 2, 14, 0.6, wood.shade(psd))
            c.RR(x + 92, GY - 5, 3.6, 5, 0.5, Col(0x3a5a3a).shade(psd))
            if g.phase == .play && dark < 0.5 { let dw = x - 30 + sin(NOW * 0.15) * 40; person(dw, GY + 3, 733, cos(NOW * 0.15) > 0 ? 1 : -1, NOW * 6, true); dog(dw + (cos(NOW * 0.15) > 0 ? 12 : -12), GY + 3, cos(NOW * 0.15) > 0 ? 1 : -1, NOW * 8, false) }
        case .yacht:
            // the Quartzsite Yacht Club: a low white bar with blue trim and a grey roof, nowhere near water. A tall sign
            // with an anchor and a readerboard, strings of signal flags, blue-and-white bunting on the rail, a sailboat on a trailer
            let sd = 1 - dark * 0.45
            let wall = Col(0xf2f0ea)
            facade(x - 34, GY - 24, 74, 24, wall)
            c.poly(Col(0x8a9096).shade(sd), [x - 38, GY - 24, x - 30, GY - 31, x + 36, GY - 31, x + 44, GY - 24])
            c.R(x - 34, GY - 24, 74, 1.4, Col(0x2f5a9a).shade(sd))
            doorway(x + 2, GY - 15, 11, 15, Col(0x2a2018))
            pane(x - 28, GY - 16, 13, 8); pane(x - 12, GY - 16, 11, 8); pane(x + 20, GY - 16, 13, 8)
            // the rail out front with bunting
            c.R(x - 36, GY - 7, 80, 1, Col(0xf4f4f0).shade(sd))
            for q in 0..<9 { c.R(x - 36 + Double(q) * 10, GY - 7, 0.8, 7, Col(0xf4f4f0).shade(sd)) }
            for q in 0..<16 { c.poly([Col(0x2f5a9a), Col(0xf4f4f0)][q % 2].shade(sd), [x - 36 + Double(q) * 5, GY - 6.2, x - 31 + Double(q) * 5, GY - 6.2, x - 33.5 + Double(q) * 5, GY - 3.4]) }
            // the tall sign
            let sx = x - 44.0
            c.R(sx - 1, GY - 58, 2, 58, Col(0x8a8a88).shade(sd))
            c.RR(sx - 14, GY - 66, 28, 16, 1, Col(0xf4f4f0).shade(1 - dark * 0.3))
            g.text("QUARTZSITE", sx, GY - 62.4, 2.6, Col(0x24324a), bold: true)
            g.text("YACHT CLUB", sx, GY - 58.4, 3.2, Col(0x24324a), bold: true)
            c.ellStroke(sx, GY - 53.6, 1.6, 1.6, 0.5, Col(0x24324a)); c.R(sx - 0.3, GY - 55, 0.6, 3.6, Col(0x24324a)); c.R(sx - 1.6, GY - 54, 3.2, 0.5, Col(0x24324a))
            c.RR(sx - 13, GY - 48, 26, 11, 0.6, Col(0xf4f4f0).shade(1 - dark * 0.3))
            g.text("OPEN TO THE PUBLIC", sx, GY - 45.4, 1.9, INK, bold: true)
            g.text("WELCOME ABOARD", sx, GY - 41.4, 2, Col(0xb0201a), bold: true)
            // signal flags strung from the sign to the roof
            let fl: [Col] = [Col(0xd9412e), Col(0xf2c418), Col(0x2f5a9a), Col(0xf4f4f0), Col(0x2e8a5a)]
            for q in 0..<10 {
                let t = Double(q) / 10, fx = sx + 2 + t * 70, fy = GY - 50 + t * 19 + sin(t * PI) * 4
                c.R(fx, fy, 3, 3, fl[q % 5].shade(1 - dark * 0.4))
            }
            c.curve(sx + 2, GY - 50, sx + 37, GY - 37, sx + 72, GY - 31, 0.3, Col(0x6a6a6a))
            // a little sailboat on its trailer
            let bx = x + 62.0
            c.R(bx - 14, GY - 4, 28, 1, Col(0x5a5a5e)); c.circ(bx - 4, GY - 2.4, 2.4, Col(0x1e1c1a)); c.circ(bx + 4, GY - 2.4, 2.4, Col(0x1e1c1a))
            c.poly(Col(0xf8f8f6).shade(sd), [bx - 15, GY - 10, bx + 16, GY - 10, bx + 12, GY - 4.6, bx - 12, GY - 4.6])
            c.R(bx - 15, GY - 8.4, 31, 0.8, Col(0x2f5a9a).shade(sd))
            c.R(bx - 0.4, GY - 30, 0.8, 20, Col(0xc8c8c4).shade(sd))
            if dark > 0.3 { lights.append((x, GY - 12, 30)); lights.append((sx, GY - 58, 20)) }
            label = false
            top = 54
            // the nautical joke kept going: a life ring on the rail, a ship's wheel over the door, a fishing net on the wall, flamingos in the gravel
            let ysd = 1 - dark * 0.45
            c.ellStroke(x - 18, GY - 3.6, 2.6, 2.6, 1.2, Col(0xf4f4f0).shade(ysd)); for q in 0..<4 { let a = Double(q) * PI / 2 + PI / 4; c.seg(x - 18 + cos(a) * 1.9, GY - 3.6 + sin(a) * 1.9, x - 18 + cos(a) * 3.3, GY - 3.6 + sin(a) * 3.3, 1.2, Col(0xc8281e).shade(ysd)) }
            c.ellStroke(x + 7.5, GY - 19.4, 2.4, 2.4, 0.5, Col(0x8a5a2a).shade(ysd)); for q in 0..<8 { let a = Double(q) * PI / 4; c.seg(x + 7.5, GY - 19.4, x + 7.5 + cos(a) * 3.4, GY - 19.4 + sin(a) * 3.4, 0.35, Col(0x8a5a2a).shade(ysd)) }
            for q in 0..<5 { c.seg(x - 33 + Double(q) * 1.4, GY - 22, x - 32 + Double(q) * 1.2, GY - 12, 0.15, Col(0x6a5a4a, 0.8)); c.seg(x - 33, GY - 21 + Double(q) * 2, x - 26, GY - 21 + Double(q) * 2, 0.15, Col(0x6a5a4a, 0.8)) }
            for q in 0..<2 {
                let fx = x + 47 + Double(q) * 5
                c.seg(fx, GY, fx, GY - 4, 0.25, Col(0x2a2a2e)); c.ell(fx, GY - 5, 1.8, 1.1, Col(0xf28aa8).shade(ysd)); c.curve(fx + 1.2, GY - 5.4, fx + 2, GY - 8, fx + 1, GY - 8.6, 0.5, Col(0xf28aa8).shade(ysd)); c.poly(INK, [fx + 1, GY - 8.8, fx + 2, GY - 8.4, fx + 1, GY - 8.2])
            }
        case .panorama:
            // Prospectors Panorama: gems, gold and prospecting gear, January into February
            let open = g.phase != .play || g.on(EV_PAN)
            canopy(x, 34, Col(0xe8d08a), Col(0x7a4a2a))
            if open {
                c.R(x - 28, GY - 10, 56, 10, Col(0x4a3a2a))
                c.circ(x - 16, GY - 12, 4.6, Col(0x6a6a6a)); c.circ(x - 16, GY - 12, 3.4, Col(0x8a8a86)); c.circ(x - 16, GY - 12, 1.2, GOLD)
                c.seg(x + 6, GY - 10, x + 2, GY - 24, 0.8, Col(0x2a2a2a)); c.ell(x + 6.6, GY - 10.4, 3.4, 1, Col(0x2a2a2a))
                c.seg(x + 16, GY - 10, x + 12, GY - 24, 0.8, Col(0x2a2a2a)); c.ell(x + 16.6, GY - 10.4, 3.4, 1, Col(0x2a2a2a))
            }
            top = 46
            // a sluice box running water down its riffles, a prospector panning beside it, a GOLD BUYER sign on an easel
            if open {
                let psd = 1 - dark * 0.4
                c.poly(Col(0x8a6238).shade(psd), [x + 30, GY - 8, x + 50, GY - 3, x + 50, GY - 1, x + 30, GY - 6])
                for q in 0..<5 { c.R(x + 32 + Double(q) * 3.6, GY - 7.4 + Double(q) * 0.9, 0.5, 1.2, Col(0x5a3a22)) }
                for q in 0..<6 { let p = (NOW * 0.8 + Double(q) / 6).truncatingRemainder(dividingBy: 1); c.R(x + 31 + p * 18, GY - 7.6 + p * 4.6, 2, 0.4, Col(0x8ab4e8, 0.8)) }
                c.ell(x + 54, GY - 0.6, 4, 0.9, Col(0x8ab4e8, 0.5))
                seated(x - 40, GY - 2, 990, 0.6); c.ell(x - 34, GY - 4, 3, 1, Col(0x6a6a6a)); c.circ(x - 34, GY - 4.2, 0.5, GOLD)
                c.seg(x + 60, GY, x + 63, GY - 12, 0.5, wood); c.seg(x + 66, GY, x + 63, GY - 12, 0.5, wood); c.R(x + 58, GY - 12, 10, 7, Col(0xf4f1ea).shade(psd))
                g.text("GOLD", x + 63, GY - 10, 1.8, Col(0xb8862a), bold: true); g.text("BUYER", x + 63, GY - 7.4, 1.6, INK, bold: true)
            }
        case .vendors:
            // the Tyson Wells grounds: rows of canopies on show days, an empty lot between shows
            let show: Int? = g.phase == .play ? g.tysonShow() : Optional(EV_GEM)
            if let e = show {
                for j in 0..<3 {
                    let cx = x - 46 + Double(j) * 46
                    canopy(cx, 20, [Col(0xf4f1ea), Col(0x3a6ea5), Col(0xd9412e)][j], Col(0xf2c14e))
                    c.R(cx - 16, GY - 9, 32, 9, Col(0x4a3a4a))
                    // every table its own trade
                    for q in 0..<5 {
                        let gx = cx - 13 + Double(q) * 6.4
                        if e == EV_GEM {
                            if j == 0 { gem(gx, GY - 9, 1.8 + hashN(Double(q + j * 5)) * 1.2, [Col(0x9a5ad0), Col(0xf0f0f4), Col(0xe2742e), Col(0x2fa7a0), Col(0xd04a6a)][q]) }
                            else if j == 1 {
                                // geodes cracked open, crystal-lined halves face up
                                c.ell(gx, GY - 10.4, 2.6, 1.8, Col(0x8a8478)); c.ell(gx, GY - 10.6, 1.9, 1.2, [Col(0x8a5ab0), Col(0xe8e4f0), Col(0x6a7ab0), Col(0xc8a0d8), Col(0xf4f0e8)][q])
                                c.circ(gx - 0.6, GY - 10.9, 0.35, Col(0xffffff, 0.8))
                            } else {
                                // slabs on little easels and bins of tumbled stones
                                if q % 2 == 0 { c.seg(gx, GY - 9, gx + 1, GY - 15, 0.3, Col(0x8a6a44)); c.ell(gx + 0.4, GY - 13, 2.4, 2.8, [Col(0xc8643a), Col(0x3a7a6a), Col(0x9a6a9a)][q / 2]); c.ell(gx + 0.4, GY - 13, 1.4, 1.8, Col(0xf4e8d0, 0.5)) }
                                else { c.R(gx - 2.4, GY - 11, 4.8, 2, Col(0x5a4a3a)); for k in 0..<4 { c.circ(gx - 1.6 + Double(k) * 1.1, GY - 11.2, 0.7, [Col(0xe86a8a), Col(0x7ab0e0), Col(0xf2c14e), Col(0x4ae0a0)][(k + q) % 4]) } }
                            }
                        } else if e == EV_SELL {
                            if j == 0 {
                                // old tools: a wrench, a hand saw, a hammer
                                if q % 3 == 0 { c.seg(gx - 2, GY - 9.6, gx + 2, GY - 11.6, 0.6, Col(0x8a8f96)) }
                                else if q % 3 == 1 { c.poly(Col(0xb8b8b4), [gx - 2.4, GY - 9.4, gx + 2.4, GY - 9.4, gx + 2.4, GY - 11.4]); c.R(gx + 1.6, GY - 12, 1.4, 2.6, Col(0x8a5a2a)) }
                                else { c.seg(gx, GY - 9.4, gx, GY - 13, 0.6, Col(0x8a5a2a)); c.R(gx - 1.4, GY - 13.6, 2.8, 1, Col(0x5a5e64)) }
                            } else if j == 1 {
                                // old bottles in blue, green and amber catching the light
                                let bc = [Col(0x3a6ab0, 0.8), Col(0x4a9a5a, 0.8), Col(0xc8862a, 0.8), Col(0x9a6ac8, 0.7), Col(0xe8e8f0, 0.6)][q]
                                c.RR(gx - 1.2, GY - 13.4, 2.4, 4.4, 0.8, bc); c.R(gx - 0.5, GY - 15, 1, 1.8, bc); c.R(gx - 0.8, GY - 12.6, 0.4, 2.4, Col(0xffffff, 0.5))
                            } else {
                                // a stack of old books and a hat or two
                                if q < 3 { for k in 0..<3 { c.R(gx - 2.2, GY - 10.2 - Double(k) * 1.2, 4.4 - Double(k) * 0.4, 1.1, [Col(0x8a3030), Col(0x2e4a7a), Col(0x4a6a3a)][(k + q) % 3]) } }
                                else { c.ell(gx, GY - 9.6, 3, 0.7, Col(0xd9c07a)); c.dome(gx, GY - 9.8, 1.6, Col(0xd9c07a)) }
                            }
                        } else {
                            if j == 0 {
                                // quilts hung from the frame
                                c.R(gx - 2.6, GY - 23, 5.2, 9, [Col(0xd9412e), Col(0x3a6ea5), Col(0xf2c14e), Col(0x4a9a5a), Col(0xc84aa0)][q])
                                c.R(gx - 2.6, GY - 19, 5.2, 0.6, Col(0xf4f1ea)); c.R(gx - 0.3, GY - 23, 0.6, 9, Col(0xf4f1ea, 0.7))
                            } else if j == 1 {
                                // pottery in earth colors
                                c.ell(gx, GY - 11.4, 2.2, 2.4, [Col(0xb8643a), Col(0xd8b890), Col(0x6a4a3a), Col(0x3a6a7a), Col(0xc8a060)][q]); c.R(gx - 1, GY - 14.4, 2, 1.2, [Col(0xb8643a), Col(0xd8b890), Col(0x6a4a3a), Col(0x3a6a7a), Col(0xc8a060)][q].shade(0.85))
                                c.curve(gx - 1.8, GY - 11.6, gx, GY - 10.4, gx + 1.8, GY - 11.6, 0.3, Col(0x1c1410, 0.6))
                            } else {
                                // metal yard art: spinners and a cut-steel saguaro
                                if q % 2 == 0 { let a = NOW * 3 + Double(q); c.R(gx, GY - 16, 0.3, 7, Col(0x5a4a3a)); for k in 0..<4 { let aa = a + Double(k) * PI / 2; c.seg(gx, GY - 16, gx + cos(aa) * 2.4, GY - 16 + sin(aa) * 2.4, 0.6, [Col(0x3a8aa5), Col(0xe2742e)][k % 2]) } }
                                else { c.R(gx - 0.5, GY - 16, 1, 7, Col(0x8a4a2a)); c.R(gx - 2.6, GY - 13.6, 2, 0.8, Col(0x8a4a2a)); c.R(gx - 2.6, GY - 15.4, 0.8, 2.6, Col(0x8a4a2a)); c.R(gx + 0.5, GY - 12.6, 2, 0.8, Col(0x8a4a2a)); c.R(gx + 1.7, GY - 14.4, 0.8, 2.6, Col(0x8a4a2a)) }
                            }
                        }
                    }
                    // a hand-lettered price card on each table
                    c.R(cx + 9, GY - 13.4, 5, 3, Col(0xf4f1ea)); c.seg(cx + 9.6, GY - 12.6, cx + 13.4, GY - 12.6, 0.3, Col(0x1c1410, 0.6)); c.seg(cx + 9.6, GY - 11.4, cx + 12.4, GY - 11.4, 0.3, Col(0x1c1410, 0.6))
                    person(cx + 8, GY + 3, (j + 1) % 4, -1, 0, false)
                }
                g.text(EVENTS[e].name.uppercased(), x, GY - 46, 4.6, GOLD, bold: true)
                if g.phase == .play && e == EV_GEM {
                    g.hits.append(Hit(id: 52, x: x - 66, y: GY - 34, w: 132, h: 40))
                    if near { g.text("Tap a table to look closer", x, GY + 12, 4.6, CREAM, plate: true) }
                }
                label = false
                top = 52
            } else {
                c.R(x - 1, GY - 22, 2, 22, wood)
                c.RR(x - 30, GY - 36, 60, 16, 2, Col(0x7a5a3a))
                g.text("TYSON WELLS", x, GY - 31, 5, CREAM, bold: true)
                g.text("Next: " + g.nextOf([EV_GEM, EV_SELL, EV_CRAFT]), x, GY - 25, 3.2, CREAM, wrap: 56)
                label = false
                top = 44
            }
            // the grounds between canopies: row markers on poles, a barrel for trash, a golf-cart tram ferrying people down the aisle
            if g.phase == .play && g.tysonShow() != nil {
                let vsd = 1 - dark * 0.4
                for (q, row) in ["ROW A", "ROW B"].enumerated() {
                    let rx = x - 70 + Double(q) * 140
                    c.R(rx, GY - 24, 0.6, 24, Col(0x8a8f96)); c.RR(rx - 6, GY - 28, 12, 5, 0.6, Col(0x2e5a9a).shade(vsd)); g.text(row, rx, GY - 25.5, 1.8, Col(0xf4f1ea), bold: true)
                }
                c.RR(x + 70, GY - 6, 4.4, 6, 0.6, Col(0x3a5a3a).shade(vsd))
                let tx = x - 80 + (NOW * 9).truncatingRemainder(dividingBy: 200)
                golfCart(tx, GY + 4, 1, 11)
            }
        case .office:
            // on show days a parking flagger in an orange vest waves cars into the lot
            if g.phase == .play && g.tysonShow() != nil && dark < 0.5 {
                let fx = x - 40
                person(fx, GY + 8, 520, 1, 0, false)
                c.R(fx - 2.2, GY - 6.6, 4.4, 5, Col(0xf28a1e, 0.9)); c.R(fx - 2.2, GY - 4.6, 4.4, 0.5, Col(0xe8e8a0))
                let wv = sin(NOW * 3) * 3
                c.seg(fx + 2, GY - 3, fx + 6 + wv * 0.3, GY - 11, 0.4, Col(0x2a2a2a)); c.poly(Col(0xf2e040), [fx + 6 + wv * 0.3, GY - 11, fx + 10 + wv, GY - 10.4, fx + 6 + wv * 0.3, GY - 8.6])
                c.RR(fx - 14, GY + 4, 7, 3, 0.6, Col(0xf4f4f0)); g.text("PARK", fx - 10.5, GY + 5.6, 1.6, Col(0xc8281e), bold: true)
            }
            let tc = Col(0xefe9dc)
            c.RR(x - 22, GY - 22, 44, 18, 4, tc)
            pane(x - 16, GY - 19, 10, 6)
            c.R(x + 2, GY - 19, 8, 15, tc.shade(0.88))
            c.R(x - 22, GY - 12, 44, 1.4, Col(0x3a6ea5))
            wheelAt(x - 8, GY, 3.4)
            c.RR(x - 18, GY - 30, 36, 7, 1, Col(0x2a2a2e))
            g.text("SHOW OFFICE", x, GY - 26.4, 3.6, GOLD, bold: true)
            label = false
            top = 38
            // a cooler of water bottles by the step, a VENDOR SPACES sandwich board, a short line at the window
            let osd = 1 - dark * 0.4
            c.RR(x + 26, GY - 4.4, 7, 4.4, 0.6, Col(0x3a6ea5).shade(osd)); c.R(x + 26, GY - 5, 7, 0.8, Col(0xf4f1ea).shade(osd))
            for q in 0..<3 { c.RR(x + 27 + Double(q) * 2, GY - 7, 1.2, 2.6, 0.4, Col(0xd8f0ff, 0.8)) }
            c.poly(Col(0x5a3a22).shade(osd), [x - 40, GY, x - 38, GY - 10, x - 30, GY - 10, x - 28, GY]); c.R(x - 37.4, GY - 9.4, 6.8, 7, Col(0xf4f1ea).shade(osd))
            g.text("VENDOR", x - 34, GY - 7.6, 1.4, Col(0xc8281e), bold: true); g.text("SPACES", x - 34, GY - 5.8, 1.4, Col(0xc8281e), bold: true); g.text("AVAILABLE", x - 34, GY - 4, 1.1, INK)
            if g.phase == .play && g.hour() > 8 && g.hour() < 16 { for q in 0..<2 { person(x - 6 + Double(q) * 6, GY + 3, 760 + q + g.day, -1, 0, false) } }
        case .booth:
            if g.phase == .play && !g.boothOpen(i) {
                c.R(x - 14, GY - 1, 28, 1, Col(0xb48a5a))
                for q in [-14.0, 14.0] { c.R(x + q - 0.5, GY - 3, 1, 3, Col(0xd9412e)) }
                top = 28
                break
            }
            canopy(x, 22, Col(0x9a5ad0), Col(0xf4f1ea))
            // shoppers at your table, and a hand-lettered sign
            if g.phase == .play {
                person(x - 26, GY + 3, 600 + g.day * 3, 1, 0, false)
                person(x + 25, GY + 3, 611 + g.day * 5, -1, 0, false)
                if Int(NOW / 6) % 2 == 0 { person(x + 33, GY + 4, 622 + g.day, -1, 0, false) }
            }
            c.RR(x - 12, GY - 30, 24, 7, 1, Col(0xf4f1ea))
            g.text("ROCKS · ODDITIES", x, GY - 26.5, 2.6, Col(0x7a2f3a), bold: true)
            c.R(x - 16, GY - 9, 32, 9, Col(0x7a2f3a))
            c.R(x - 17, GY - 10, 34, 1.4, Col(0x9a4a54))
            for j in 0..<g.rocks { gem(x - 12 + Double(j) * 5, GY - 10, 2.2, [Col(0x9a5ad0), Col(0xe2742e), Col(0x2fa7a0)][j % 3]) }
            for j in 0..<g.odd { skull(x + 3 + Double(j) * 5, GY - 10, 0.65) }
            for j in 0..<min(6, g.rocks + g.odd) { c.R(x - 13 + Double(j) * 5, GY - 7.4, 2.4, 1.6, Col(0xf4f1ea)) }
            for j in 0..<g.jewelry { c.curve(x - 14 + Double(j) * 4, GY - 10, x - 12 + Double(j) * 4, GY - 15, x - 10 + Double(j) * 4, GY - 10, 0.4, Col(0xd9b46a)) }
            top = 40
            // your own touches: a cloth over the table, a tip jar, a folding chair behind it, and a little rug in front
            let bsd = 1 - dark * 0.4
            for q in 0..<8 { c.R(x - 16 + Double(q) * 4, GY - 9, 4, 2.4, (q % 2 == 0 ? Col(0xf2c14e) : Col(0x7a2f3a)).shade(bsd)) }
            c.RR(x + 13, GY - 14, 2.4, 4, 0.6, Col(0xd8f0ff, 0.6)); c.circ(x + 14.2, GY - 11, 0.6, GOLD)
            c.seg(x - 22, GY, x - 19, GY - 6, 0.5, Col(0x8a8f96)); c.seg(x - 19, GY, x - 22, GY - 6, 0.5, Col(0x8a8f96)); c.R(x - 23, GY - 6.6, 5, 1, Col(0x3a6ea5).shade(bsd)); c.R(x - 23, GY - 11, 1, 5, Col(0x3a6ea5).shade(bsd))
            for q in 0..<6 { c.R(x - 12 + Double(q) * 4, GY + 2.4, 4, 1.6, [Col(0xb5452f), Col(0xf2c14e), Col(0x3a6ea5)][q % 3].shade(bsd)) }
        case .bigtent:
            if g.phase != .play || g.on(EV_RV) {
                // the Big Tent: a long white show tent with peaks and flags
                let tw = Col(0xf4f4f0).shade(1 - dark * 0.4)
                c.R(x - 90, GY - 30, 180, 30, tw)
                for j in 0..<4 {
                    let px0 = x - 90 + Double(j) * 45
                    c.poly(tw.shade(0.96), [px0, GY - 30, px0 + 22.5, GY - 48, px0 + 45, GY - 30])
                    c.seg(px0 + 22.5, GY - 48, px0 + 22.5, GY - 58, 0.6, Col(0x8a8a8a))
                    c.poly([Col(0xd9412e), Col(0x3a6ea5), Col(0xf2c14e), Col(0x4f9a5a)][j], [px0 + 23, GY - 58, px0 + 31 + sin(NOW * 3 + Double(j)) * 0.8, GY - 55.5, px0 + 23, GY - 53])
                }
                for j in 0..<9 { c.R(x - 88 + Double(j) * 20, GY - 30, 0.8, 30, Col(0xcfcfc8)) }
                c.R(x - 14, GY - 22, 28, 22, Col(0x3a3a3e))
                c.RR(x - 46, GY - 28, 92, 8, 2, Col(0xb5452f))
                g.text("SPORTS, VACATION & RV SHOW", x, GY - 24, 3.8, CREAM, bold: true)
                if g.phase == .play, let nx = g.nextRig() { rig(nx, x + 140, GY, 2, -1) }
                label = false
                top = 66
            } else {
                c.R(x - 1, GY - 22, 2, 22, wood)
                c.RR(x - 34, GY - 36, 68, 16, 2, Col(0x7a5a3a))
                g.text("THE BIG TENT", x, GY - 31, 5, CREAM, bold: true)
                g.text("RV Show " + EVENTS[EV_RV].when, x, GY - 25, 3.6, CREAM)
                label = false
                top = 44
            }
            // show days: a FREE ADMISSION banner, a line at the entry, a tram dropping folks off; a single guard rope across the door otherwise
            if g.phase != .play || g.on(EV_RV) {
                let tsd = 1 - dark * 0.4
                c.R(x - 86, GY - 18, 30, 6, Col(0x2e5a9a).shade(tsd)); g.text("FREE ADMISSION", x - 71, GY - 15, 2, Col(0xf4f1ea), bold: true)
                c.R(x + 56, GY - 18, 30, 6, Col(0x2e5a9a).shade(tsd)); g.text("FREE PARKING", x + 71, GY - 15, 2, Col(0xf4f1ea), bold: true)
                if g.phase == .play { for q in 0..<4 { person(x - 30 + Double(q) * 6, GY + 3, 780 + q + g.day, 1, 0, false) } }
                c.R(x - 14, GY - 22, 28, 0.6, Col(0x000000, 0.25))
            }
        case .cabin where sp.arg == 2:
            // a ruined stone cabin: two walls still standing to shoulder height, the rest a heap
            let sd = 1 - dark * 0.35
            let st = Col(0x8a7460)
            for (bx, bh) in [(-30.0, 16.0), (-4.0, 12.0)] {
                var ry = GY - bh
                while ry < GY { var rx = x + bx; while rx < x + bx + 22 { c.RR(rx, ry, 3.6, 2.4, 0.6, st.shade((0.8 + hashN(rx * 0.3 + ry) * 0.3) * sd)); rx += 4 }; ry += 2.8 }
            }
            c.R(x - 22, GY - 12, 5, 12, Col(0x1c1410))
            for q in 0..<10 { let d2 = Double(q) + 640; c.ell(x + 20 + hashN(d2) * 20, GY - 0.6 - hashN(d2 + 1) * 3, 2, 1.2, st.shade((0.75 + hashN(d2 + 2) * 0.3) * sd)) }
            top = 30
            // in the rubble: a rusted stove on its side, a fallen lintel beam, a packrat's nest of sticks, bottle glass glinting
            c.RR(x + 26, GY - 5, 7, 5, 0.6, Col(0x6a3a22).shade(sd)); c.circ(x + 29.5, GY - 2.6, 1.2, Col(0x2a1a14)); c.R(x + 33, GY - 4.4, 2, 1.2, Col(0x5a3020).shade(sd))
            c.seg(x - 24, GY - 12.6, x - 14, GY - 10, 1.4, Col(0x6a4a2e).shade(sd))
            for q in 0..<9 { c.seg(x + 8 + Double(q) * 0.9, GY, x + 10 + Double(q) * 0.5, GY - 3 - Double(q % 3), 0.35, Col(0x7a5a3a).shade(sd)) }
            for q in 0..<4 { if sin(NOW * 2 + Double(q) * 1.7) > 0.7 { c.circ(x + 20 + Double(q) * 4, GY - 1, 0.5, [Col(0x8ad0a0), Col(0xc89a5a), Col(0xa8c8e8), Col(0xffffff)][q]) } }
        case .cabin where sp.arg == 1:
            // Joseph Cone's two stone cabins off Dome Rock Road. The small one he lived in: white quartz set around the
            // doors and window, cans set into the main wall, three doorways for the air, a second roof over the first with
            // a gap between them for the heat. The bigger one was his workshop and is falling down. A memorial behind it.
            let sd = 1 - dark * 0.35
            let stone = Col(0x9a8470), mortar = Col(0xb8a68e)
            func wall(_ x0: Double, _ w: Double, _ h: Double, _ seed: Double) {
                c.R(x0, GY - h, w, h, mortar.shade(sd))
                var ry = GY - h + 0.5, row = 0.0
                while ry < GY - 0.5 {
                    var rx = x0 + (row.truncatingRemainder(dividingBy: 2) == 0 ? 0 : -2)
                    while rx < x0 + w {
                        let d = seed + rx * 0.7 + ry * 1.3
                        let sw = 3 + hashN(d) * 3
                        let bw = min(sw - 0.6, x0 + w - max(x0, rx + 0.3))
                        if bw > 0.4 { c.RR(max(x0, rx + 0.3), ry, bw, 2.4, 0.8, stone.shade((0.82 + hashN(d + 1) * 0.3) * sd)) }
                        rx += sw
                    }
                    ry += 2.8; row += 1
                }
            }
            func quartzFrame(_ fx: Double, _ fy: Double, _ fw: Double, _ fh: Double) {
                var q = 0.0
                while q < fw + 2 { c.ell(fx - 1 + q, fy - 0.8, 1.1, 0.8, Col(0xf4f2ec).shade(sd)); q += 2.2 }
                var v = 0.0
                while v < fh { c.ell(fx - 1.2, fy + v, 0.8, 1.1, Col(0xf4f2ec).shade(sd)); c.ell(fx + fw + 1.2, fy + v, 0.8, 1.1, Col(0xeae6dc).shade(sd)); v += 2.2 }
            }
            // the house
            let hx = x - 46
            wall(hx, 40, 20, 41)
            c.R(hx - 2, GY - 21.4, 44, 1.6, Col(0x6a5a48).shade(sd))
            c.R(hx - 1, GY - 25, 42, 1.4, Col(0x8a7a66).shade(sd))
            for q in 0..<5 { c.R(hx + 2 + Double(q) * 9, GY - 23.6, 1, 2.2, Col(0x6a5a48).shade(sd)) }
            for (k, dx) in [3.0, 17.0, 31.0].enumerated() {
                c.R(hx + dx, GY - 14, 6, 14, Col(0x1c1410))
                quartzFrame(hx + dx, GY - 14, 6, 14)
                if k == 1 { c.R(hx + dx + 0.6, GY - 10, 4.8, 0.5, Col(0x3a2a1a)) }
            }
            c.R(hx + 10.4, GY - 15, 4, 4, Col(0x1c1410)); quartzFrame(hx + 10.4, GY - 15, 4, 4)
            for q in 0..<7 { c.circ(hx + 25 + Double(q % 4) * 3, GY - 17.6 + Double(q / 4) * 2.6, 0.7, Col(0xa8acb0).shade(sd)) }
            // the workshop, bigger, roof gone, one corner down
            let wx = x + 4
            wall(wx, 48, 22, 77)
            c.poly(Col(0x2a2018).shade(sd), [wx + 30, GY - 22, wx + 48, GY - 22, wx + 48, GY - 9, wx + 40, GY - 14])
            for (dx, w) in [(6.0, 7.0), (22.0, 7.0), (38.0, 6.0)] { c.R(wx + dx, GY - 13, w, 13, Col(0x1c1410)) }
            for q in 0..<9 { let d = Double(q) + 81; c.ell(wx + 44 + hashN(d) * 18, GY - 0.6 - hashN(d + 1) * 2, 1.4 + hashN(d + 2), 1, stone.shade((0.8 + hashN(d + 3) * 0.3) * sd)) }
            c.seg(wx + 2, GY - 23, wx + 26, GY - 21, 1.2, Col(0x6a4a2e).shade(sd))
            // the memorial behind it
            c.R(wx + 60, GY - 8, 1, 8, Col(0x8a7a66).shade(sd)); c.R(wx + 57.5, GY - 6, 6, 1, Col(0x8a7a66).shade(sd))
            for q in 0..<5 { c.ell(wx + 56 + Double(q) * 2, GY - 0.4, 1, 0.7, Col(0xe8e4dc).shade(sd)) }
            label = true
            top = 40
            // a brown sign telling his story, a heap of old cans out back, a cairn, and visitors' coins left on the memorial
            c.R(x - 68, GY - 12, 0.8, 12, Col(0x5a4030).shade(sd)); c.R(x - 60, GY - 12, 0.8, 12, Col(0x5a4030).shade(sd))
            c.RR(x - 72, GY - 20, 16, 9, 0.6, Col(0x6a4a2e).shade(sd)); g.text("JOSEPH", x - 64, GY - 17.4, 1.7, Col(0xf2e8c8), bold: true); g.text("CONE", x - 64, GY - 15, 1.7, Col(0xf2e8c8), bold: true); g.text("1900s", x - 64, GY - 12.8, 1.3, Col(0xf2e8c8, 0.8))
            for q in 0..<12 { let d = Double(q) + 91; c.RR(wx + 50 + hashN(d) * 12, GY - 1.4 - hashN(d + 1) * 2.4, 1.4, 1.8, 0.3, Col(0x8a4a2a).shade(sd * (0.8 + hashN(d + 2) * 0.4))) }
            for q in 0..<4 { c.ell(hx - 10, GY - 1 - Double(q) * 1.6, 2.6 - Double(q) * 0.5, 1, stone.shade(sd * (0.85 + Double(q) * 0.05))) }
            for q in 0..<3 { c.circ(wx + 58 + Double(q) * 1.4, GY - 1.2, 0.4, Col(0xc8a050)) }
        case .cabin:
            let woodD = Col(0x6a4a2e).shade(1 - dark * 0.35)
            c.R(x - 24, GY - 22, 34, 22, woodD)
            c.poly(Col(0x4a3420).shade(1 - dark * 0.35), [x - 27, GY - 22, x - 7, GY - 31, x + 13, GY - 22])
            doorway(x - 11, GY - 15, 8, 15, Col(0x241810))
            c.R(x - 20, GY - 16, 6, 6, Col(0x1c1410))
            let st = Col(0x9a8a78).shade(1 - dark * 0.35)
            c.RR(x + 16, GY - 14, 18, 14, 2, st)
            c.R(x + 15, GY - 15, 20, 2, st.shade(0.8))
            top = 38
            // somebody's living here: a thread of smoke from the stovepipe, a woodpile, a rusted wheelbarrow, a hitching rail
            if sp.arg == 0 {
                let csd = 1 - dark * 0.35
                c.R(x + 2, GY - 33, 1.6, 6, Col(0x3a3a3e))
                for k in 0..<4 { let st = (NOW * 0.3 + Double(k) / 4).truncatingRemainder(dividingBy: 1); c.circ(x + 2.8 + sin(st * 4 + Double(k)) * 2, GY - 34 - st * 18, 1 + st * 3, Col(0xe8e4dc, 0.3 * (1 - st))) }
                for q in 0..<6 { c.circ(x - 34 + Double(q % 3) * 2.2, GY - 1 - Double(q / 3) * 2, 1, Col(0x8a6238).shade(csd)) }
                c.poly(Col(0x7a4a2a).shade(csd), [x + 38, GY - 5, x + 46, GY - 5, x + 44, GY - 2, x + 40, GY - 2]); c.circ(x + 37, GY - 1.4, 1.4, Col(0x2a2a2e)); c.seg(x + 46, GY - 4.4, x + 50, GY - 2, 0.4, Col(0x6a4a2e))
                c.R(x - 44, GY - 6, 12, 0.8, Col(0x6a4a2e).shade(csd)); c.R(x - 43, GY - 6, 0.8, 6, Col(0x6a4a2e).shade(csd)); c.R(x - 33.6, GY - 6, 0.8, 6, Col(0x6a4a2e).shade(csd))
            }
        case .parade:
            // the corner of Moon Mountain Avenue and Main Street, where the parade passes
            c.R(x - 0.6, GY - 30, 1.2, 30, Col(0x8a8f96))
            c.RR(x - 20, GY - 34, 40, 6, 1, Col(0x1f6b3a)); g.text("MOON MOUNTAIN AV", x, GY - 31, 3, CREAM, bold: true)
            c.RR(x - 14, GY - 27, 28, 5, 1, Col(0x1f6b3a)); g.text("MAIN ST", x, GY - 24.6, 3, CREAM, bold: true)
            if g.phase == .play && g.on(EV_PARADE) {
                for j in 0..<9 { person(x - 60 + Double(j) * 15 + (j % 2 == 0 ? 0 : 4), GY + 1, j % 4, j % 3 == 0 ? -1 : 1, 0, false) }
                c.R(x - 70, GY - 46, 140, 8, Col(0xb5452f))
                g.text("HI JOLLY PARADE · TODAY", x, GY - 42, 4, CREAM, bold: true)
                label = false
            }
            top = 40
            // parade day: confetti drifting down, little flags waving in the crowd, a patrol car parked across the corner with its lights going
            if g.phase == .play && g.on(EV_PARADE) {
                for k in 0..<30 {
                    let d = Double(k) + 7700
                    let p = (NOW * (0.2 + hashN(d) * 0.2) + hashN(d + 1)).truncatingRemainder(dividingBy: 1)
                    c.R(x - 70 + hashN(d + 2) * 140 + sin(NOW * 3 + d) * 2, GY - 50 + p * 50, 0.8, 0.6, [Col(0xd9412e), Col(0xf2c14e), Col(0x3a6ea5), Col(0x3fb06a)][k % 4])
                }
                for j in 0..<4 { let fx = x - 54 + Double(j) * 30; c.seg(fx, GY - 12, fx + 1, GY - 18, 0.25, Col(0x6a6a6a)); c.R(fx + 1, GY - 18 + sin(NOW * 6 + Double(j)), 3, 2, j % 2 == 0 ? Col(0xc8281e) : Col(0x3a6ea5)) }
                toy(4, x + 70, GY + 1, -1, -1, 0, Col(0xf4f4f0))
                let bl = sin(NOW * 8) > 0
                c.RR(x + 66, GY - 15.6, 4, 1.2, 0.4, bl ? Col(0xff3030) : Col(0x3050ff)); c.glow(x + 68, GY - 15, 8, (bl ? Col(0xff3030) : Col(0x3050ff)).alpha(0.4), Col(0xff3030, 0))
            }
        case .rvpark:
            // Holiday Palms: a block wall, palms, RVs parked in rows
            palm(x - 70, GY + 1, 54, 11); palm(x + 72, GY + 1, 48, 13)
            // the clubhouse at the back, the shuffleboard court in front of it
            let sh = 1 - dark * 0.45
            facade(x - 22, GY - 30, 44, 18, Col(0xe8d8b8)); c.poly(Col(0x8a5a3a).shade(sh), [x - 26, GY - 30, x, GY - 37, x + 26, GY - 30])
            pane(x - 16, GY - 25, 9, 6); pane(x + 7, GY - 25, 9, 6)
            rig(.classA, x - 30, GY, 2, 1, 0.62)
            rig(.classC, x + 36, GY, 1, -1, 0.62)
            if g.phase == .play && dark < 0.6 {
                // shuffleboard behind the wall: two players leaning on their cues
                let push = (NOW * 0.5).truncatingRemainder(dividingBy: 1)
                person(x - 74, GY - 2, 840, 1, 0, false); c.seg(x - 71, GY - 12, x - 64 + push * 3, GY - 7.4, 0.45, Col(0xb8bcc0))
                person(x - 86, GY - 2, 841, 1, 0, false); c.seg(x - 83, GY - 12, x - 80, GY - 7.4, 0.45, Col(0xb8bcc0))
                // a golf cart doing a slow lap of the park
                let gc = sin(NOW * 0.18)
                let gx = x + gc * 60, gd: Double = cos(NOW * 0.18) >= 0 ? 1 : -1
                c.save(); c.translate(gx, GY - 7); c.scale(gd, 1)
                c.R(-6, -12, 12, 1, Col(0xf4f1ea).shade(sh)); c.R(-5, -11, 0.6, 7, Col(0x8a8f96)); c.R(4.4, -11, 0.6, 7, Col(0x8a8f96))
                c.RR(-7, -5, 14, 4, 1, Col(0xf4f1ea).shade(sh)); c.R(5, -6, 3, 2, Col(0xf4f1ea).shade(sh))
                c.circ(-4, -1, 1.6, TIRE); c.circ(4.4, -1, 1.6, TIRE)
                c.RR(-0.6, -9.6, 3.2, 5, 1, Col(0x3a6ea5).shade(sh)); c.circ(1, -10.8, 1.5, Col(0xd8a888).shade(sh)); c.R(-0.4, -12.4, 2.8, 0.8, Col(0xf4f1ea).shade(sh))
                c.restore()
            }
            c.R(x - 80, GY - 7, 160, 7, Col(0xc9a87a))
            for j in 0..<16 { c.R(x - 80 + Double(j) * 10, GY - 7, 0.6, 7, Col(0xa8885a)) }
            c.R(x - 4, GY - 7, 8, 7, Col(0x5a4a3a, 0.0))
            c.RR(x - 34, GY - 50, 68, 12, 2, Col(0x2f6a5a))
            g.text("HOLIDAY PALMS RV PARK", x, GY - 44, 4.2, CREAM, bold: true)
            if g.phase == .play && g.resident { c.RR(x - 14, GY - 18, 28, 7, 1, GOLD); g.text("YOUR SITE", x, GY - 14.6, 3.2, INK, bold: true) }
            label = false
            top = 58
            // bougainvillea spilling over the wall, the gate arm at the drive, office hours on a little sign, the pool umbrellas peeking over
            for q in 0..<18 { let d = Double(q) + 7720; c.circ(x - 78 + hashN(d) * 40, GY - 7 - hashN(d + 1) * 3, 1 + hashN(d + 2) * 0.8, Col(0xd02a7a, 0.85).shade(sh)) }
            for q in 0..<10 { let d = Double(q) + 7740; c.circ(x + 40 + hashN(d) * 36, GY - 7 - hashN(d + 1) * 3, 1 + hashN(d + 2) * 0.8, Col(0xe04a8a, 0.85).shade(sh)) }
            c.R(x - 4, GY - 4, 0.8, 4, Col(0x3a3a3e)); c.R(x - 4, GY - 4.4, 18, 0.8, (Int(NOW * 2) % 2 == 0 ? Col(0xc8281e) : Col(0xf4f4f0)).shade(sh))
            c.RR(x + 26, GY - 20, 10, 6, 0.4, Col(0xf4f1ea).shade(sh)); g.text("OFFICE", x + 31, GY - 18.4, 1.4, INK, bold: true); g.text("8-4", x + 31, GY - 16.2, 1.4, Col(0x2f6a5a), bold: true)
            for q in 0..<2 { let ux = x + 50 + Double(q) * 12; c.R(ux, GY - 12, 0.5, 5, Col(0x8a8a88)); c.poly(Col(0x3a8ac8).shade(sh), [ux - 5, GY - 11, ux + 0.25, GY - 14, ux + 5.5, GY - 11]) }
        case .house:
            // a small block house with a carport and a gravel yard
            let wall = Col(0xe2d0ac)
            facade(x - 30, GY - 24, 44, 24, wall)
            c.poly(Col(0x7a4a34), [x - 34, GY - 24, x - 8, GY - 36, x + 18, GY - 24])
            doorway(x - 6, GY - 16, 9, 16, Col(0x6a4a2e))
            pane(x - 24, GY - 18, 12, 8)
            c.R(x + 14, GY - 20, 26, 2, Col(0x8a8f96)); c.R(x + 38, GY - 20, 1, 20, Col(0x8a8f96))
            c.R(x + 30, GY - 30, 8, 6, Col(0xb8b8b4))
            for j in 0..<8 { c.ell(x - 34 + Double(j) * 10, GY - 0.6, 3, 1, Col(0xa89880)) }
            saguaro(x + 52, GY + 1, 34, 77, SAG, true)
            if g.phase == .play && g.house {
                if dark > 0.3 { lights.append((x - 18, GY - 14, 26)) }
                c.R(x - 44, GY - 14, 0.8, 14, wood); c.RR(x - 52, GY - 20, 16, 7, 1, GOLD); g.text("HOME", x - 44, GY - 16.6, 3.2, INK, bold: true)
            } else {
                c.R(x - 44, GY - 14, 0.8, 14, wood); c.RR(x - 54, GY - 21, 20, 8, 1, Col(0xd9412e)); g.text("FOR SALE", x - 44, GY - 17, 3, CREAM, bold: true)
            }
            label = false
            top = 44
            // a gravel yard dressed up: a mailbox with its flag up, painted rocks along the walk, an old wagon wheel against the wall, a cat on the step
            let hsd = 1 - dark * 0.4
            c.R(x - 60, GY - 8, 0.8, 8, wood.shade(hsd)); c.RR(x - 63, GY - 11, 6, 3.4, 1.4, Col(0x3a3a3e).shade(hsd)); c.R(x - 57, GY - 13, 0.5, 3, Col(0xc8281e)); c.R(x - 57, GY - 13, 1.6, 1, Col(0xc8281e))
            for q in 0..<6 { c.ell(x - 4 + Double(q) * 2.2, GY + 1.6, 0.9, 0.6, [Col(0xd9412e), Col(0xf2c14e), Col(0x3a6ea5), Col(0x3fb06a), Col(0x9a5ad0), Col(0xf4f1ea)][q].shade(hsd)) }
            c.ellStroke(x - 28, GY - 5, 4.4, 4.4, 0.6, Col(0x6a4a2e).shade(hsd)); for q in 0..<6 { let a = Double(q) * PI / 3; c.seg(x - 28, GY - 5, x - 28 + cos(a) * 4.4, GY - 5 + sin(a) * 4.4, 0.35, Col(0x6a4a2e).shade(hsd)) }
            let cc = Col(0xe8862e).shade(hsd); c.ell(x + 1, GY - 0.8, 2, 0.9, cc); c.circ(x + 2.8, GY - 1.4, 0.9, cc); c.poly(cc, [x + 2.2, GY - 2.1, x + 2.5, GY - 2.9, x + 2.9, GY - 2.2]); c.poly(cc, [x + 3, GY - 2.2, x + 3.4, GY - 2.9, x + 3.6, GY - 2])
            c.curve(x - 1, GY - 0.6, x - 2.6, GY - 0.2, x - 2.4, GY + 0.4, 0.4, cc)
        case .radio:
            if g.phase == .play && g.on(EV_TCR) {
                for k in 0..<4 {
                    let tx = x - 120 + Double(k) * 38
                    if k == 1 { continue }
                    rig(.classB, tx, GY + 0.5, 1, k % 2 == 0 ? 1 : -1, 0.5)
                }
                c.RR(x - 140, GY - 30, 40, 9, 1.4, Col(0x2e4a6a)); g.text("TRUCK CAMPER RALLY", x - 120, GY - 25.6, 2.6, CREAM, bold: true)
                c.R(x - 121, GY - 21, 1, 21, Col(0x8a8a88))
            }
            if g.phase == .play && !g.on(EV_QFEST) {
                c.R(x - 1, GY - 22, 2, 22, wood)
                c.RR(x - 30, GY - 36, 60, 16, 2, Col(0x7a5a3a))
                g.text("QUARTZFEST", x, GY - 31, 5, CREAM, bold: true)
                g.text("Ham radio week, Jan 17–23", x, GY - 25, 3.4, CREAM)
                label = false
                top = 44
                break
            }
            canopy(x, 30, Col(0xf4f1ea), Col(0x3a6ea5))
            c.R(x - 24, GY - 10, 48, 10, Col(0x4a4a4e))
            for j in 0..<3 { c.RR(x - 20 + Double(j) * 14, GY - 16, 10, 6, 1, Col(0x2a2a2e)); c.circ(x - 17 + Double(j) * 14, GY - 13, 1, Col(0xf2c14e)); c.R(x - 14 + Double(j) * 14, GY - 14, 3, 2, Col(0x5ad06a)) }
            person(x - 10, GY + 2, 2, 1, 0, false); person(x + 12, GY + 2, 3, -1, 0, false)
            c.R(x + 40, GY - 60, 1, 60, Col(0x7a7a7a))
            for j in 0..<4 { c.R(x + 34 + Double(j) * 0.0, GY - 60 + Double(j) * 4, 13 - Double(j) * 2, 0.7, Col(0x7a7a7a)) }
            c.RR(x - 22, GY - 44, 44, 8, 1.4, Col(0x2a2a2e))
            g.text("QUARTZFEST", x, GY - 40, 4.4, Col(0x8ad0f0), bold: true)
            label = false
            top = 50
            // the operators' screens flickering green, coax running off to the mast, a dipole sagging between two poles, a red light on top at night
            for j in 0..<3 { for q in 0..<4 { c.R(x - 19 + Double(j) * 14 + Double(q) * 2, GY - 15.4 + hashN(Double(q) + floor(NOW * 6) + Double(j) * 7) * 2, 1.4, 0.3, Col(0x6aff8a, 0.8)) } }
            c.curve(x + 20, GY - 10, x + 30, GY - 2, x + 40, GY - 10, 0.5, Col(0x1a1a1a))
            c.R(x - 70, GY - 40, 0.8, 40, Col(0x7a7a7a)); c.curve(x - 70, GY - 40, x - 15, GY - 28, x + 40, GY - 46, 0.25, Col(0x3a3a3a))
            c.RR(x - 74, GY - 14, 8, 5, 0.6, Col(0xf4f1ea)); g.text("CQ CQ", x - 70, GY - 11.4, 1.6, Col(0x2e5a9a), bold: true)
            if dark > 0.3 && sin(NOW * 3) > 0 { c.circ(x + 40.5, GY - 60.6, 1, Col(0xff3030)); c.glow(x + 40.5, GY - 60.6, 6, Col(0xff3030, 0.5), Col(0xff3030, 0)) }
        case .camel:
            camelSculpture(x, GY, sp.arg)
            if g.phase == .play && g.camels.contains(sp.arg) { c.circ(x + 14, GY - 30, 3, GOLD); c.seg(x + 12.6, GY - 30, x + 13.6, GY - 29, 0.6, INK); c.seg(x + 13.6, GY - 29, x + 15.6, GY - 31.4, 0.6, INK) }
            top = 40
        case .dogpark:
            // a fenced off-leash park with a gate and a water bowl
            for j in 0..<13 { c.R(x - 48 + Double(j) * 8, GY - 12, 0.6, 12, Col(0x8a8f96)) }
            c.R(x - 48, GY - 12, 96, 0.6, Col(0x8a8f96)); c.R(x - 48, GY - 6, 96, 0.5, Col(0x8a8f96))
            c.ell(x + 20, GY - 0.5, 3, 1, Col(0x3a6ea5))
            if g.phase == .play && g.hasDog && g.seen.contains(22) { dog(x - 10 + sin(NOW * 2) * 30, GY + 1, cos(NOW * 2) > 0 ? 1 : -1, NOW * 12, false) }
            else { dog(x - 20, GY + 1, 1, NOW * 3, false); dog(x + 6, GY + 1, -1, NOW * 3 + 1, false) }
            top = 26
        case .stray:
            if g.phase == .play && g.hasDog { top = 20; label = false; break }
            dog(x, GY + 2, -1, NOW * 1.5, false)
            top = 22
            // an agility jump, a bench for the owners, a bag dispenser on a post, a tennis ball rolling
            c.R(x - 36, GY - 6, 0.6, 6, Col(0xf2c14e)); c.R(x - 28, GY - 6, 0.6, 6, Col(0xf2c14e)); c.R(x - 36, GY - 4, 8.6, 0.6, Col(0x3a6ea5))
            c.R(x + 28, GY - 4, 12, 1, wood); c.R(x + 29, GY - 3, 0.8, 3, wood); c.R(x + 38, GY - 3, 0.8, 3, wood)
            c.R(x + 44, GY - 10, 0.6, 10, Col(0x6a6a6a)); c.RR(x + 42.6, GY - 13, 3.6, 3.6, 0.4, Col(0x3fb06a)); c.R(x + 43.4, GY - 11.4, 2, 0.4, Col(0xf4f4f0))
            let bp = (NOW * 0.3).truncatingRemainder(dividingBy: 1); c.circ(x - 40 + bp * 80, GY + 0.4 - abs(sin(bp * PI * 6)) * 3, 0.8, Col(0xd8f05a))
        case .cleanup:
            // a cleanup crew's pickup with trash bags, a sign and a couple of volunteers
            c.poly(Col(0x9a3a2a), [x - 26, GY - 4, x - 26, GY - 12, x - 4, GY - 12, x, GY - 17, x + 12, GY - 17, x + 16, GY - 11, x + 24, GY - 10, x + 24, GY - 4])
            c.poly(GLASS, [x + 1, GY - 16, x + 11, GY - 16, x + 14, GY - 11.4, x + 1, GY - 11.4])
            for wx in [-16.0, 14.0] { c.circ(x + wx, GY - 3.4, 3.4, TIRE); c.circ(x + wx, GY - 3.4, 1.4, HUB) }
            for j in 0..<3 { c.circ(x - 22 + Double(j) * 6, GY - 14, 3, Col(0x2a2a2a)); c.R(x - 22.6 + Double(j) * 6, GY - 17.6, 1.2, 1.4, Col(0x2a2a2a)) }
            person(x + 34, GY + 2, 0, -1, 0, false); person(x + 46, GY + 2, 2, -1, 0, false)
            c.R(x - 44, GY - 16, 0.8, 16, wood); c.RR(x - 56, GY - 24, 24, 9, 1, Col(0x4f9a5a))
            g.text("CLEANUP", x - 44, GY - 19.6, 3.4, CREAM, bold: true)
            label = false
            top = 32
            // orange safety vests on the volunteers, grabbers in hand, a pile of full bags by the tailgate, cones out on the road edge
            for vx in [x + 34.0, x + 46.0] { c.RR(vx - 2.2, GY - 15, 4.4, 5, 0.8, Col(0xff7a1a, 0.9)); c.R(vx - 2.2, GY - 13, 4.4, 0.5, Col(0xf4f4f0, 0.9)); c.seg(vx - 3, GY - 10, vx - 6, GY + 1, 0.4, Col(0x8a8f96)) }
            for q in 0..<4 { c.circ(x - 34 + Double(q % 2) * 4, GY - 2 - Double(q / 2) * 3, 2.2, Col(0x2a2a2a)) }
            for q in 0..<3 { let cx0 = x + 58 + Double(q) * 8; c.poly(Col(0xff7a1a), [cx0 - 2, GY, cx0, GY - 5, cx0 + 2, GY]); c.R(cx0 - 1, GY - 3, 2, 0.6, Col(0xf4f4f0)) }
        case .computer:
            // The Computer Corner: a small shop with a dish on the roof
            let wall = Col(0xd8d4cc)
            facade(x - 26, GY - 24, 52, 24, wall)
            c.R(x - 28, GY - 26, 56, 3, Col(0x3a6ea5))
            doorway(x - 6, GY - 16, 12, 16, Col(0x3a3a3e))
            pane(x - 22, GY - 18, 12, 8); pane(x + 10, GY - 18, 12, 8)
            c.R(x + 14, GY - 32, 1, 6, Col(0x8a8a8a)); c.RR(x + 9.6, GY - 34, 10, 3, 1.4, Col(0xf4f4f0))
            c.RR(x - 27, GY - 37, 38, 8, 1.4, Col(0x2a2a2e)); c.R(x - 20, GY - 29, 1, 3, Col(0x5a5a5a)); c.R(x + 3, GY - 29, 1, 3, Col(0x5a5a5a))
            g.text("COMPUTER CORNER", x - 8, GY - 33, 3, Col(0x8ad0f0), bold: true)
            label = false
            top = 44
            // monitors glowing in the window, a sign of what they fix, a cat asleep on the sill, cables everywhere
            let csd = 1 - dark * 0.4
            for q in 0..<2 { c.RR(x - 20 + Double(q) * 4.6, GY - 15, 3.6, 2.6, 0.3, Col(0x2a2a2e)); c.R(x - 19.6 + Double(q) * 4.6, GY - 14.6, 2.8, 1.8, Col(0x8ad0f0, 0.8)) }
            c.RR(x + 28, GY - 18, 14, 10, 0.6, Col(0xf4f1ea).shade(csd)); g.text("REPAIRS", x + 35, GY - 15.6, 1.5, Col(0x3a6ea5), bold: true); g.text("WIFI", x + 35, GY - 13.2, 1.5, Col(0x3a6ea5), bold: true); g.text("PRINTING", x + 35, GY - 10.8, 1.3, Col(0x3a6ea5), bold: true)
            c.ell(x + 15, GY - 10.6, 2, 0.8, Col(0x3a3a3e).shade(csd)); c.circ(x + 13.2, GY - 11, 0.8, Col(0x3a3a3e).shade(csd))
            c.curve(x + 14, GY - 32, x + 20, GY - 26, x + 24, GY - 4, 0.3, Col(0x1a1a1a))
        case .circle:
            if g.phase == .play && !g.on(EV_SKOOL) { top = 28; label = false; break }
            fire(x, GY + 3)
            for j in 0..<6 {
                let a = Double(j) / 6 * PI * 2
                person(x + cos(a) * 22, GY + 2 + sin(a) * 1.5, j % 4, cos(a) > 0 ? -1 : 1, 0, false)
            }
            c.R(x + 30, GY - 8, 18, 1.4, wood); c.R(x + 31, GY - 6.6, 1, 6.6, wood); c.R(x + 46, GY - 6.6, 1, 6.6, wood)
            for q in 0..<4 { c.ell(x + 34 + Double(q) * 3.6, GY - 9, 1.6, 0.9, [Col(0xd9412e), Col(0xf2c14e), Col(0x6aa84a), Col(0xb5651d)][q]) }
            top = 36
            // the circle at night: sparks going up, a guitar and a hand drum, a dog stretched out by the warm stones, firelight on the ground
            if !(g.phase == .play && !g.on(EV_SKOOL)) {
                for k in 0..<6 { let p = (NOW * 0.7 + Double(k) / 6).truncatingRemainder(dividingBy: 1); c.circ(x + sin(NOW * 2 + Double(k) * 2) * 3, GY - 6 - p * 30, 0.4, Col(0xffb040, 1 - p)) }
                c.ell(x, GY + 3, 30, 3, Col(0xff9a4a, 0.12 * (0.6 + dark)))
                c.ell(x - 14, GY - 3, 2.4, 3, Col(0xb8742e)); c.R(x - 14.4, GY - 11, 0.8, 6, Col(0x5a3a22))
                c.RR(x + 12, GY - 3, 3, 3.4, 0.8, Col(0x8a5a32)); c.ell(x + 13.5, GY - 3, 1.6, 0.5, Col(0xe8dcc4))
                dog(x + 4, GY + 6, -1, 0, false)
            }
        case .mine:
            // the Gold Eye: a timbered adit in a rocky hillside, an ore cart on its rails
            let rock = Col(0x8a6248).shade(1 - dark * 0.4)
            c.poly(rock, [x - 70, GY + 1, x - 46, GY - 34, x - 16, GY - 52, x + 20, GY - 46, x + 50, GY - 24, x + 72, GY + 1])
            c.poly(rock.shade(0.86), [x + 20, GY - 46, x + 50, GY - 24, x + 72, GY + 1, x + 34, GY + 1])
            for j in 0..<9 { let d = Double(j); c.ell(x - 50 + d * 12, GY - 6 - hashN(d + 40) * 18, 3 + hashN(d + 41) * 3, 1.6, rock.shade(0.75)) }
            c.arch(x - 9, GY - 26, 18, 26, Col(0x120c08))
            c.R(x - 11, GY - 27, 2.6, 27, Col(0x6a4a2a)); c.R(x + 8.4, GY - 27, 2.6, 27, Col(0x6a4a2a))
            c.R(x - 13, GY - 29, 26, 3, Col(0x7a5632))
            c.R(x + 6, GY - 1.2, 40, 0.8, Col(0x4a4a4a)); c.R(x + 6, GY + 0.6, 40, 0.8, Col(0x4a4a4a))
            c.poly(Col(0x6a5a4a), [x + 20, GY - 9, x + 34, GY - 9, x + 32, GY - 2, x + 22, GY - 2])
            c.circ(x + 24, GY - 1.4, 1.6, TIRE); c.circ(x + 30, GY - 1.4, 1.6, TIRE)
            c.R(x - 34, GY - 14, 0.8, 14, wood); c.RR(x - 44, GY - 22, 20, 9, 1, Col(0xe8dcc4))
            g.text(sp.arg == 1 ? "NUGGET" : "GOLD EYE", x - 34, GY - 17.6, 3.6, REDC, bold: true)
            top = 62
            // the warnings the BLM puts up, a rusted winch drum, an ore bucket, tailings stained red and yellow, cool air wavering at the adit
            c.R(x - 60, GY - 12, 0.8, 12, wood); c.RR(x - 66, GY - 20, 13, 9, 0.6, Col(0xf4f4f0).shade(1 - dark * 0.4)); c.R(x - 66, GY - 20, 13, 2.6, Col(0xc8281e))
            g.text("DANGER", x - 59.5, GY - 18.7, 1.6, Col(0xf4f4f0), bold: true); g.text("STAY OUT", x - 59.5, GY - 15.6, 1.4, INK, bold: true); g.text("STAY ALIVE", x - 59.5, GY - 13.2, 1.3, INK, bold: true)
            c.RR(x + 48, GY - 8, 10, 6, 1, Col(0x6a3a22)); c.ellStroke(x + 48, GY - 5, 1.4, 3, 0.6, Col(0x4a2a18)); c.R(x + 50, GY - 2, 1, 2, Col(0x4a2a18)); c.R(x + 55, GY - 2, 1, 2, Col(0x4a2a18))
            c.poly(Col(0x6a3a22), [x - 24, GY, x - 20, GY - 5, x - 16, GY]); c.seg(x - 22, GY - 5, x - 18, GY - 5, 0.4, Col(0x4a2a18))
            c.ell(x + 40, GY - 4, 10, 2, Col(0xb8642e, 0.4)); c.ell(x + 54, GY - 2, 6, 1.4, Col(0xd8b040, 0.35))
            for k in 0..<3 { c.R(x - 8, GY - 22 + Double(k) * 6 + sin(NOW * 3 + Double(k)) * 0.4, 16, 0.4, Col(0xffffff, 0.06)) }
        case .detect:
            // old placer diggings: spoil piles and a cabin with the roof gone
            for j in 0..<4 { let d = Double(j); c.ell(x - 30 + d * 18, GY, 8 + hashN(d + 60) * 4, 4 + hashN(d + 61) * 3, Col(0xb99068)) }
            c.R(x + 22, GY - 16, 1.6, 16, Col(0x5a4230)); c.R(x + 40, GY - 13, 1.6, 13, Col(0x5a4230))
            c.R(x + 22, GY - 9, 20, 1.4, Col(0x5a4230)); c.R(x + 24, GY - 5, 16, 1.4, Col(0x5a4230))
            c.seg(x + 22, GY - 16, x + 34, GY - 20, 1.2, Col(0x5a4230))
            c.R(x - 4, GY - 3, 8, 1.2, Col(0x7a6a5a))
            top = 34
            // a detectorist sweeping the old spoil, a little flag on his last hole, and a dry washer chugging on its stand
            let dsd = 1 - dark * 0.4
            let swp = sin(NOW * 1.6) * 4
            person(x - 14, GY + 2, 905, 1, 0, false); c.seg(x - 11, GY - 10, x - 6 + swp, GY - 1, 0.5, Col(0x3a3a3e)); c.ell(x - 6 + swp, GY - 0.6, 2.4, 0.7, Col(0x2a2a2e))
            c.ell(x + 6, GY + 0.4, 2, 0.7, Col(0x5a4230)); c.R(x + 8, GY - 4, 0.3, 4, Col(0x6a6a6a)); c.poly(Col(0xff5a2a), [x + 8.3, GY - 4, x + 10.6, GY - 3.4, x + 8.3, GY - 2.8])
            c.poly(Col(0x8a8f96).shade(dsd), [x + 50, GY - 14, x + 60, GY - 14, x + 57, GY - 8, x + 53, GY - 8]); c.poly(Col(0x6a6e72).shade(dsd), [x + 46, GY - 8, x + 62, GY - 4, x + 62, GY - 3, x + 46, GY - 7])
            c.R(x + 47, GY - 7, 0.6, 7, Col(0x5a5a5e)); c.R(x + 60, GY - 3.6, 0.6, 3.6, Col(0x5a5a5e)); c.RR(x + 64, GY - 4, 5, 4, 0.6, Col(0xc8281e).shade(dsd))
            for k in 0..<3 { let p = (NOW * 1.4 + Double(k) / 3).truncatingRemainder(dividingBy: 1); c.circ(x + 63 + p * 8, GY - 4 - p * 4, 0.8 + p * 2, Col(0xd8b88a, 0.4 * (1 - p))) }
        case .rockhound:
            // what rockhounding really looks like: drab rock everywhere, the good stuff rare and dug for
            let sh = 1 - dark * 0.4
            if g.area == .crystal {
                // a rough hillside, dug over: pits, spoil piles, a sifting screen, and only a rare glint
                c.poly(Col(0x7a6250).shade(sh), [x - 56, GY + 1, x - 34, GY - 16, x - 8, GY - 24, x + 22, GY - 19, x + 54, GY + 1])
                c.poly(Col(0x8a7260).shade(sh), [x - 30, GY - 14, x - 8, GY - 24, x + 20, GY - 19, x + 6, GY - 12])
                for j in 0..<4 { let d = Double(j); c.ell(x - 30 + d * 18, GY - 6 - hashN(d + 70) * 8, 4, 1.6, Col(0x3a2c22).shade(sh)); c.ell(x - 25 + d * 18, GY - 7 - hashN(d + 70) * 8, 3, 1.4, Col(0x9a8470).shade(sh)) }
                for j in 0..<30 { let d = Double(j); c.ell(x - 48 + hashN(d + 80) * 96, GY - 1 - hashN(d + 81) * 15, 0.8 + hashN(d + 82) * 1.4, 0.6 + hashN(d + 83) * 0.8, Col(hashN(d + 84) < 0.15 ? 0xc8c4bc : 0x6a5a4c).shade(sh)) }
                if sin(NOW * 3) > 0.92 { c.circ(x + 8, GY - 12, 0.7, Col(0xffffff)) }
                c.R(x + 30, GY - 9, 14, 1, Col(0x8a6a44)); c.R(x + 30, GY - 9, 1, 9, Col(0x8a6a44)); c.R(x + 43, GY - 9, 1, 9, Col(0x8a6a44))
                for q in 0..<6 { c.seg(x + 31 + Double(q) * 2.2, GY - 8.4, x + 31 + Double(q) * 2.2, GY - 7.4, 0.3, Col(0x8a8f96)) }
            } else if g.area == .dome {
                // an old mine dump: flat-topped, grey and rust, a few white chunks of vein quartz in it
                c.poly(Col(0x8a8078).shade(sh), [x - 46, GY + 1, x - 30, GY - 14, x + 20, GY - 15, x + 44, GY + 1])
                c.poly(Col(0x9a6a4e, 0.5).shade(sh), [x - 20, GY - 14, x + 12, GY - 15, x + 30, GY - 4, x - 6, GY - 3])
                for j in 0..<26 { let d = Double(j); c.ell(x - 38 + hashN(d + 90) * 76, GY - 1 - hashN(d + 91) * 12, 0.9 + hashN(d + 92) * 1.6, 0.7 + hashN(d + 93), Col(hashN(d + 94) < 0.12 ? 0xece8e0 : (hashN(d + 95) < 0.5 ? 0x6a625a : 0x7a5a44)).shade(sh)) }
            } else {
                // a gravel bar in the wash: sand and pebbles, mostly drab, the odd red jasper or banded agate
                c.poly(Col(0xc8a880).shade(sh), [x - 54, GY + 1, x - 40, GY - 5, x + 38, GY - 6, x + 54, GY + 1])
                for j in 0..<44 { let d = Double(j); c.ell(x - 48 + hashN(d + 96) * 96, GY - 0.6 - hashN(d + 97) * 5, 0.7 + hashN(d + 98), 0.5 + hashN(d + 99) * 0.6, Col(hashN(d + 100) < 0.06 ? 0xa84a32 : (hashN(d + 101) < 0.5 ? 0x8a7a6a : 0xa89a88)).shade(sh)) }
            }
            c.seg(x + 30, GY - 4, x + 36, GY - 14, 0.9, Col(0x6a4a2a)); c.R(x + 34, GY - 15.6, 5, 1.6, Col(0x5a5a5a))
            top = 36
            // the kit you'd really carry: a five-gallon bucket with the day's keepers, a spray bottle to wet a rock and see its colour, a kneeling pad, a loupe on a cord
            c.RR(x - 46, GY - 5.6, 4.6, 5.6, 0.6, Col(0xf28a1e).shade(sh)); c.R(x - 46.4, GY - 6, 5.4, 0.8, Col(0xd8701a).shade(sh)); c.arcStroke(x - 43.7, GY - 6, 2.4, PI, PI * 2, 0.3, Col(0x8a8f96))
            for q in 0..<3 { c.circ(x - 45 + Double(q) * 1.4, GY - 6.2, 0.7, [Col(0xb5452f), Col(0x9a8a78), Col(0xe8d8c0)][q].shade(sh)) }
            c.RR(x - 38, GY - 4.4, 2, 4.4, 0.6, Col(0xf4f4f0, 0.8)); c.R(x - 37.6, GY - 5.6, 1.2, 1.2, Col(0x3a6ea5))
            c.RR(x - 34, GY - 0.6, 6, 1.4, 0.6, Col(0x3a6ea5).shade(sh))
            c.ellStroke(x - 26, GY - 1, 0.8, 0.8, 0.3, Col(0x2a2a2e)); c.curve(x - 26, GY - 1.8, x - 24, GY - 3, x - 22, GY - 1, 0.15, Col(0x2a2a2e))
        case .landmark:
            if sp.arg == 0 {
                // Hi Jolly's tomb: a stone pyramid with a copper camel on top
                let st = Col(0x8a7a66)
                c.poly(st.shade(0.7), [x - 15, GY + 0.6, x + 15, GY + 0.6, x + 15, GY - 2, x - 15, GY - 2])
                c.poly(st, [x - 13, GY - 1, x - 4, GY - 30, x + 4, GY - 30, x + 13, GY - 1])
                c.poly(st.shade(0.82), [x, GY - 30, x + 4, GY - 30, x + 13, GY - 1, x + 4, GY - 1])
                for j in 0..<22 { let d = Double(j); let yy = hashN(d + 90) * 28; let w2 = 12 - yy * 0.3; c.ell(x + (hashN(d + 91) - 0.5) * 2 * w2, GY - 2 - yy, 1.6, 1.1, hashN(d + 92) < 0.5 ? st.shade(0.82) : Col(0xf0ece4)) }
                let cu = Col(0x8a5a3a)
                c.ell(x, GY - 36, 5, 2.4, cu); c.circ(x - 1, GY - 38.4, 2, cu)
                c.seg(x + 4, GY - 36, x + 6.4, GY - 41, 1.1, cu); c.ell(x + 7.2, GY - 41.4, 1.6, 0.9, cu)
                for q in [-3.4, -1.6, 1.8, 3.4] { c.seg(x + q, GY - 35, x + q, GY - 30.6, 0.7, cu) }
                c.R(x - 6, GY - 10, 12, 5, Col(0x6a5040)); g.text("HI JOLLY", x, GY - 7.6, 2.6, CREAM, bold: true)
                top = 52
                // Hi Jolly's grave: the plaque set in the stone, a fence of white posts round it, offerings left at the foot, the town cemetery's gate behind
                let lk = 1 - dark * 0.4
                c.RR(x - 4, GY - 20, 8, 5, 0.6, Col(0x8a6a2a).shade(lk)); c.R(x - 3, GY - 18.6, 6, 0.4, Col(0xd8b048)); c.R(x - 3, GY - 17.2, 6, 0.4, Col(0xd8b048))
                for q in 0..<7 { c.R(x - 21 + Double(q) * 7, GY - 6, 0.9, 6, Col(0xf4f1ea).shade(lk)) }; c.R(x - 21, GY - 4.6, 43, 0.6, Col(0xf4f1ea).shade(lk))
                c.circ(x - 6, GY - 0.6, 0.7, Col(0xd9412e)); c.circ(x - 4.6, GY - 0.9, 0.6, Col(0xf2c14e)); c.R(x + 4, GY - 2, 1.4, 2, Col(0xf4f4f0))
                c.R(x + 30, GY - 16, 1, 16, Col(0x5a4a3a).shade(lk)); c.R(x + 48, GY - 16, 1, 16, Col(0x5a4a3a).shade(lk)); c.curve(x + 30, GY - 16, x + 39.5, GY - 21, x + 49, GY - 16, 0.6, Col(0x3a3a3e)); g.text("CEMETERY", x + 39.5, GY - 17.6, 1.4, Col(0x3a3a3e), bold: true)
            } else if sp.arg == 1 {
                // Reader's Oasis: the desert bookstore with tables of books out front
                // weathered brown wood, a flat roof with a long sign across the front, a shaded porch
                let wall = Col(0x8a6a4a)
                facade(x - 34, GY - 26, 68, 26, wall)
                c.R(x - 42, GY - 28, 84, 3, Col(0x5a4030).shade(1 - dark * 0.4))
                for px2 in [-41.0, -15.0, 14.0, 40.0] { c.R(x + px2, GY - 26, 1.4, 26, Col(0x5a4030).shade(1 - dark * 0.4)) }
                c.RR(x - 38, GY - 39, 76, 11, 0.6, Col(0x5a3e2a).shade(1 - dark * 0.4))
                for q in 0..<3 { c.R(x - 38, GY - 36 + Double(q) * 3, 76, 0.4, Col(0x4a3222).shade(1 - dark * 0.4)) }
                g.text("READER'S OASIS BOOKS", x, GY - 33.5, 4.2, Col(0xefe6cf), bold: true)
                doorway(x - 6, GY - 20, 12, 20, Col(0x4a3424))
                let spines: [Col] = [Col(0xb5452f), Col(0x3a6ea5), Col(0xf2c14e), Col(0x3f8f8a), Col(0x7a4a8a), Col(0xe8dcc4)]
                for side in [-1.0, 1.0] {
                    let tx = x + side * 22
                    c.R(tx - 9, GY - 8, 18, 1.4, wood)
                    c.R(tx - 8, GY - 6.6, 1, 6.6, wood); c.R(tx + 7, GY - 6.6, 1, 6.6, wood)
                    for j in 0..<8 { c.R(tx - 8 + Double(j) * 2, GY - 8 - 3.6 - hashN(Double(j) + side * 9) * 1.4, 1.6, 3.6 + hashN(Double(j) + side * 9) * 1.4, spines[j % 6]) }
                }
                label = false
                top = 56
                // Reader's Oasis: a bench of free-to-a-good-home paperbacks, a hand-painted OPEN sign, someone browsing, a cat on the porch, wind chimes
                let lk = 1 - dark * 0.4
                c.RR(x + 36, GY - 11, 10, 8, 0.6, Col(0xf4f1ea).shade(lk)); g.text("FREE", x + 41, GY - 8.6, 1.8, Col(0xc8281e), bold: true); g.text("BOOKS", x + 41, GY - 5.8, 1.6, INK, bold: true)
                if g.phase == .play && dark < 0.5 { person(x - 34, GY + 3, 801 + g.day, 1, 0, false) }
                let cc = Col(0x3a3a3e).shade(lk); c.ell(x + 12, GY - 0.8, 2, 0.9, cc); c.circ(x + 13.8, GY - 1.4, 0.9, cc)
                for q in 0..<4 { c.R(x - 30 + Double(q) * 1.2, GY - 25, 0.15, 3 + Double(q % 2), Col(0xb8bcc0)); c.R(x - 30.3 + Double(q) * 1.2 + sin(NOW * 3 + Double(q)) * 0.3, GY - 22 + Double(q % 2), 0.7, 1.4, Col(0xd8d8dc)) }
            } else if sp.arg == 4 {
                // Celia's Rainbow Gardens: desert plantings, a rainbow arch, a little pioneer village
                // painted rocks along the path, and yours among them once you've left one
                let pcols = [Col(0xd9412e), Col(0x3a6ea5), Col(0xf2c14e), Col(0x4a9a5a), Col(0xc84aa0), Col(0xf28a1e), Col(0xf4f4f0)]
                for q in 0..<(14 + min(10, g.xv("rocksLeft") * 2)) { let rx = x - 40 + Double(q) * 6.2; c.ell(rx, GY + 4.4 + Double(q % 2) * 0.8, 1.6, 0.9, pcols[(q * 3) % pcols.count].shade(1 - dark * 0.4)); c.circ(rx - 0.4, GY + 4.1 + Double(q % 2) * 0.8, 0.35, Col(0xffffff, 0.6)) }
                c.curve(x - 26, GY, x, GY - 52, x + 26, GY, 1.2, Col(0xd9412e))
                c.curve(x - 23, GY, x, GY - 46, x + 23, GY, 1.2, Col(0xf2c14e))
                c.curve(x - 20, GY, x, GY - 40, x + 20, GY, 1.2, Col(0x4f9a5a))
                c.curve(x - 17, GY, x, GY - 34, x + 17, GY, 1.2, Col(0x3a6ea5))
                for j in 0..<3 { let hx = x - 12 + Double(j) * 9; doorway(hx - 3, GY - 5, 6, 5, Col(0xb89a74)); c.poly(Col(0x7a4a34), [hx - 4, GY - 5, hx, GY - 8, hx + 4, GY - 5]) }
                cholla(x - 34, GY + 1, 0.8, 12); creosote(x + 34, GY + 1, 13)
                c.R(x - 1, GY - 16, 2, 0.1, wood)
                g.text("CELIA'S RAINBOW GARDENS", x, GY - 58, 3.8, CREAM, bold: true, plate: true)
                label = false
                top = 60
                // Celia's: painted rocks lining the path, a wishing well, pinwheels turning, a bench, and the little sign that she started it for her daughter
                let lk = 1 - dark * 0.4
                for q in 0..<12 { c.ell(x - 30 + Double(q) * 5.4, GY + 2, 1.2, 0.7, [Col(0xd9412e), Col(0xf2c14e), Col(0x4f9a5a), Col(0x3a6ea5), Col(0x9a5ad0)][q % 5].shade(lk)) }
                c.RR(x + 40, GY - 6, 8, 6, 0.6, Col(0x8a7a66).shade(lk)); c.R(x + 39.4, GY - 13, 0.8, 7, wood); c.R(x + 47.6, GY - 13, 0.8, 7, wood); c.poly(Col(0x7a4a34).shade(lk), [x + 38, GY - 13, x + 44, GY - 16, x + 50, GY - 13])
                for q in 0..<3 { let px = x - 44 + Double(q) * 6; c.R(px, GY - 8, 0.3, 8, Col(0x8a8a88)); let a = NOW * 4 + Double(q); for k in 0..<4 { let b = a + Double(k) * PI / 2; c.poly([Col(0xd9412e), Col(0xf2c14e), Col(0x3a6ea5), Col(0x4f9a5a)][k], [px, GY - 8, px + cos(b) * 2, GY - 8 + sin(b) * 2, px + cos(b + 0.6) * 1.4, GY - 8 + sin(b + 0.6) * 1.4]) } }
            } else if sp.arg == 6 || sp.arg == 7 {
                // a jumble of boulders black with desert varnish, figures pecked into them in pale lines
                let sd = 1 - dark * 0.4
                let var1 = Col(0x3a2a22).shade(sd), var2 = Col(0x4a3428).shade(sd), peck = Col(0xc8a888).shade(sd)
                c.poly(var2, [x - 52, GY + 1, x - 48, GY - 18, x - 30, GY - 28, x - 8, GY - 24, x + 4, GY - 10, x + 2, GY + 1])
                c.poly(var1, [x - 10, GY + 1, x - 6, GY - 26, x + 14, GY - 38, x + 38, GY - 30, x + 50, GY - 12, x + 48, GY + 1])
                c.poly(var2, [x + 40, GY + 1, x + 44, GY - 12, x + 60, GY - 16, x + 70, GY - 4, x + 68, GY + 1])
                c.seg(x + 14, GY - 38, x + 26, GY - 26, 0.6, Col(0x6a5040).shade(sd))
                // a spiral, a bighorn sheep, a stick figure, a row of dots, a sun
                var a = 0.0
                while a < 10 { let r = a * 0.55; c.circ(x + 6 + cos(a) * r, GY - 22 + sin(a) * r, 0.35, peck); a += 0.3 }
                let sx = x + 26.0, sy = GY - 22.0
                c.seg(sx - 4, sy, sx + 4, sy, 0.5, peck); c.seg(sx - 3, sy, sx - 3, sy + 4, 0.4, peck); c.seg(sx + 3, sy, sx + 3, sy + 4, 0.4, peck)
                c.seg(sx + 4, sy, sx + 6, sy - 2, 0.4, peck); c.curve(sx + 6, sy - 2, sx + 4, sy - 6, sx + 1, sy - 4, 0.4, peck); c.curve(sx + 6, sy - 2, sx + 9, sy - 6, sx + 9, sy - 2, 0.4, peck)
                let fx = x - 30.0, fy = GY - 18.0
                c.circ(fx, fy - 4, 1, peck); c.seg(fx, fy - 3, fx, fy + 3, 0.45, peck); c.seg(fx - 3, fy - 1, fx + 3, fy - 1, 0.45, peck); c.seg(fx, fy + 3, fx - 2, fy + 6, 0.4, peck); c.seg(fx, fy + 3, fx + 2, fy + 6, 0.4, peck)
                for q in 0..<6 { c.circ(x + 32 + Double(q) * 2.2, GY - 13, 0.4, peck) }
                c.ellStroke(x - 18, GY - 12, 2, 2, 0.4, peck)
                for q in 0..<8 { let an = Double(q) / 8 * PI * 2; c.seg(x - 18 + cos(an) * 2.6, GY - 12 + sin(an) * 2.6, x - 18 + cos(an) * 3.8, GY - 12 + sin(an) * 3.8, 0.35, peck) }
                c.R(x + 70, GY - 12, 0.8, 12, wood); c.RR(x + 60, GY - 20, 22, 8, 1, Col(0xe8dcc4).shade(sd))
                g.text("LOOK · DON'T TOUCH", x + 71, GY - 16, 1.9, Col(0x3a2a1e), bold: true)
                label = true
                top = 44
                // the petroglyph site: a register box, a hiker taking a photo, a raven on the tallest boulder, a second figure partly flaked away
                c.R(x - 64, GY - 10, 0.8, 10, wood); c.RR(x - 66.6, GY - 14, 6, 4.4, 0.6, Col(0x6a6a6a).shade(sd))
                if g.phase == .play && dark < 0.5 { person(x - 52, GY + 3, 820 + g.day, 1, 0, false); c.RR(x - 49.6, GY - 13, 2.4, 1.6, 0.3, Col(0x2a2a2e)) }
                if dark < 0.5 { c.ell(x + 14, GY - 39.4, 1.8, 1.1, INK); c.circ(x + 15.6, GY - 40.4, 0.8, INK); c.seg(x + 16.2, GY - 40.2, x + 17.6, GY - 39.8, 0.45, INK) }
                c.circ(x + 46, GY - 8, 0.8, peck.alpha(0.6)); c.seg(x + 46, GY - 7.2, x + 46, GY - 3, 0.4, peck.alpha(0.6)); c.seg(x + 44, GY - 6, x + 48, GY - 6, 0.4, peck.alpha(0.4))
            } else if sp.arg == 15 {
                // the Quartzsite Museum: Tyson's Well stage station, thick adobe walls, vigas, the sign out front
                let sd = 1 - dark * 0.4
                let adobe = Col(0xc8a27a)
                facade(x - 36, GY - 22, 64, 22, adobe)
                for q in 0..<8 { c.circ(x - 32 + Double(q) * 8, GY - 19, 0.9, Col(0x5a3e28).shade(sd)) }
                c.R(x - 38, GY - 23.6, 68, 1.8, adobe.shade(0.8 * sd))
                doorway(x - 8, GY - 15, 10, 15, Col(0x4a3020)); pane(x - 28, GY - 14, 10, 7); pane(x + 12, GY - 14, 10, 7)
                c.R(x + 36, GY - 18, 1, 18, wood); c.R(x + 52, GY - 18, 1, 18, wood)
                c.RR(x + 32, GY - 30, 25, 13, 1, Col(0xefe6cf).shade(1 - dark * 0.3))
                g.text("QUARTZSITE", x + 44.5, GY - 26.4, 2.4, Col(0x5a3e2a), bold: true)
                g.text("MUSEUM", x + 44.5, GY - 22.6, 3, Col(0x5a3e2a), bold: true)
                g.text("TYSON'S WELL STAGE STATION", x - 4, GY - 26.6, 2, Col(0x3a2a1e), bold: true)
                label = false
                top = 40
                // the museum yard: an old ore wagon and a stagecoach wheel, a hitching rail, a ramada over the picnic table, the OPEN flag
                c.R(x - 70, GY - 6, 18, 2, Col(0x6a4a2e).shade(sd)); c.ellStroke(x - 66, GY - 3, 3, 3, 0.6, Col(0x4a3424).shade(sd)); c.ellStroke(x - 56, GY - 3, 3, 3, 0.6, Col(0x4a3424).shade(sd))
                c.poly(Col(0x7a5a3a).shade(sd), [x - 70, GY - 6, x - 52, GY - 6, x - 54, GY - 12, x - 68, GY - 12])
                c.ellStroke(x - 44, GY - 5, 5, 5, 0.7, Col(0x5a3e28).shade(sd)); for q in 0..<8 { let a = Double(q) * PI / 4; c.seg(x - 44, GY - 5, x - 44 + cos(a) * 5, GY - 5 + sin(a) * 5, 0.4, Col(0x5a3e28).shade(sd)) }
                c.R(x + 60, GY - 9, 0.8, 9, wood); c.poly(Col(0xc8281e).shade(sd), [x + 60.8, GY - 9, x + 66, GY - 8 + sin(NOW * 4) * 0.5, x + 60.8, GY - 6]); g.text("OPEN", x + 63, GY - 7.6, 0.9, Col(0xf4f4f0), bold: true)
            } else if sp.arg == 16 {
                // the airmail arrow: whitewashed rocks laid in the desert pavement, fenced off from the parking area
                let sd = 1 - dark * 0.4
                let rock = Col(0xf0ece2).shade(sd)
                c.poly(rock, [x - 46, GY - 3, x + 22, GY - 3, x + 22, GY - 6, x + 36, GY - 1.5, x + 22, GY + 3, x + 22, GY + 0, x - 46, GY + 0])
                c.poly(Col(0xb8a68a).shade(sd), [x - 42, GY - 2.2, x + 20, GY - 2.2, x + 20, GY - 0.8, x - 42, GY - 0.8])
                g.text("Q U A R T Z S I T E", x - 12, GY + 6.6, 2.4, rock, bold: true)
                for q in 0..<7 { let fx = x - 52 + Double(q) * 16; c.R(fx, GY - 9, 1, 9, Col(0x6a6a66).shade(sd)) }
                c.R(x - 52, GY - 8, 96, 0.6, Col(0x8a8a86).shade(sd)); c.R(x - 52, GY - 5, 96, 0.6, Col(0x8a8a86).shade(sd))
                label = true
                top = 20
                // the arrow site: the brass survey disc in the concrete, a kiosk that tells the airmail story, a beacon tower's footing
                c.circ(x + 30, GY - 1.6, 1, Col(0xb8862a).shade(sd)); c.circ(x + 30, GY - 1.6, 0.5, Col(0x8a6a2a).shade(sd))
                c.R(x + 50, GY - 12, 0.8, 12, wood); c.R(x + 60, GY - 12, 0.8, 12, wood); c.RR(x + 47, GY - 20, 17, 9, 0.6, Col(0x5a3e2a).shade(sd))
                g.text("AIRMAIL", x + 55.5, GY - 17.4, 1.7, CREAM, bold: true); g.text("ROUTE 1929", x + 55.5, GY - 14.6, 1.4, Col(0xf2c14e), bold: true)
                c.R(x - 62, GY - 3, 10, 3, Col(0xb8b2a6).shade(sd)); for q in 0..<4 { c.circ(x - 61 + Double(q) * 2.6, GY - 3, 0.5, Col(0x6a6a66).shade(sd)) }
            } else if sp.arg == 17 {
                // the Bouse Fisherman: pale scraped lines in the dark desert pavement, a low fence, the BLM sign
                let sd = 1 - dark * 0.4
                let pale = Col(0xd8c8a8).shade(sd)
                c.poly(Col(0x7a6650).shade(sd), [x - 50, GY + 1, x - 44, GY - 4, x + 46, GY - 4, x + 52, GY + 1])
                c.seg(x - 20, GY - 1.5, x - 6, GY - 3.2, 1.2, pale); c.seg(x - 6, GY - 3.2, x + 4, GY - 1.2, 1.2, pale)
                c.seg(x - 13, GY - 2.4, x - 15, GY - 0.4, 1, pale); c.seg(x - 9, GY - 2.8, x - 7, GY - 0.6, 1, pale)
                c.seg(x - 24, GY - 3.6, x + 10, GY - 2.0, 0.8, pale)
                c.ell(x + 20, GY - 2.2, 5, 1, pale); c.ell(x + 32, GY - 1.6, 4, 0.8, pale)
                for q in 0..<9 { let fx = x - 52 + Double(q) * 13; c.R(fx, GY - 8, 1, 8, Col(0x7a6a5a).shade(sd)) }
                c.R(x - 52, GY - 7, 104, 0.6, Col(0x9a9a94).shade(sd)); c.R(x - 52, GY - 4.2, 104, 0.6, Col(0x9a9a94).shade(sd))
                c.R(x - 64, GY - 16, 1.2, 16, wood)
                c.RR(x - 76, GY - 24, 26, 9, 1, Col(0x5a3e2a).shade(1 - dark * 0.4))
                g.text("BOUSE FISHERMAN", x - 63, GY - 20.6, 1.8, CREAM, bold: true)
                g.text("INTAGLIO", x - 63, GY - 17.4, 1.6, Col(0xf2c14e), bold: true)
                label = false
                top = 28
                // the Fisherman: a raven on a fence post, the trail of footprints visitors leave along the fence, and a hiker reading the sign
                c.ell(x - 52, GY - 9.4, 1.6, 1, INK); c.circ(x - 50.6, GY - 10.2, 0.7, INK); c.seg(x - 50, GY - 10, x - 48.8, GY - 9.8, 0.4, INK)
                for q in 0..<10 { c.ell(x - 50 + Double(q) * 9, GY + 2.2 + (q % 2 == 0 ? 0.4 : -0.2), 0.7, 0.35, Col(0x6a5040, 0.4)) }
                if g.phase == .play && dark < 0.5 { person(x - 72, GY + 3, 830 + g.day, 1, 0, false) }
            } else if sp.arg == 18 {
                // the old Midland townsite: concrete slabs, a set of steps to nowhere, a tamarisk that outlived the town
                let sd = 1 - dark * 0.4
                let conc = Col(0xb8b2a6).shade(sd)
                c.R(x - 44, GY - 2, 30, 2, conc); c.R(x - 8, GY - 2.6, 26, 2.6, conc); c.R(x + 24, GY - 1.6, 20, 1.6, conc)
                for q in 0..<4 { c.R(x - 2 + Double(q) * 2.4, GY - 2.6 - Double(q) * 2, 8 - Double(q) * 2.4, 2, conc.shade(0.92)) }
                c.R(x - 40, GY - 5, 1.6, 3, Col(0x6a4a32).shade(sd)); c.R(x + 30, GY - 4, 6, 2.4, Col(0x8a5a3a).shade(sd))
                c.R(x + 50, GY - 14, 2, 14, Col(0x5a4a3a).shade(sd))
                for q in 0..<6 { c.ell(x + 51 + sin(Double(q) * 1.7) * 7, GY - 16 - Double(q % 3) * 4, 8, 4, Col(0x7a8a6a).shade(sd)) }
                label = true
                top = 26
                // Midland: a rusted car body sunk in the sand, bottle glass glinting, the old water tank on its stand, a jackrabbit in the tamarisk's shade
                c.poly(Col(0x7a3a22).shade(sd), [x - 30, GY, x - 28, GY - 5, x - 20, GY - 7, x - 12, GY - 5, x - 10, GY]); c.R(x - 25, GY - 5.6, 6, 2.4, Col(0x2a1a14).shade(sd))
                for q in 0..<4 { if sin(NOW * 2 + Double(q) * 2.1) > 0.7 { c.circ(x + 4 + Double(q) * 6, GY - 0.6, 0.5, [Col(0x8ad0a0), Col(0xc89a5a), Col(0xa8c8e8), Col(0xffffff)][q]) } }
                c.R(x + 66, GY - 14, 0.8, 14, Col(0x5a4a3a).shade(sd)); c.R(x + 74, GY - 14, 0.8, 14, Col(0x5a4a3a).shade(sd)); c.seg(x + 66, GY - 14, x + 74.8, GY, 0.4, Col(0x5a4a3a).shade(sd))
                c.RR(x + 64, GY - 22, 13, 8, 1, Col(0x8a6a4a).shade(sd)); for q in 0..<3 { c.R(x + 64, GY - 20 + Double(q) * 2.4, 13, 0.4, Col(0x5a3e2a).shade(sd)) }
                jackrabbit(x + 50, GY + 2, 0)
            } else if sp.arg == 19 {
                // Monument Row: a line of stone bases with bronze plaques, and the flag on its pole
                let sd = 1 - dark * 0.4
                for q in 0..<6 {
                    let bx = x - 50 + Double(q) * 17
                    c.R(bx, GY - 9, 12, 9, Col(0x9a8a78).shade(sd)); c.R(bx - 1, GY - 10, 14, 1.4, Col(0xb0a08c).shade(sd))
                    c.R(bx + 2, GY - 7.6, 8, 5, Col(0x6a5a3a).shade(sd)); c.R(bx + 3, GY - 6.6, 6, 0.6, Col(0xb89a5a).shade(sd))
                }
                c.R(x + 54, GY - 44, 1.2, 44, Col(0xc8c8c4).shade(sd))
                let wave = sin(NOW * 2.2) * 1.2
                c.poly(Col(0xb22234), [x + 55, GY - 43, x + 71, GY - 43 + wave, x + 71, GY - 33 + wave, x + 55, GY - 33])
                for s in 0..<3 { c.R(x + 55, GY - 41.4 + Double(s) * 3.2, 16, 1.4, Col(0xf4f0e8)) }
                c.R(x + 55, GY - 43, 7, 5.4, Col(0x3c3b6e))
                label = true
                top = 48
                // Monument Row: wreaths at the bases, small flags stuck in the gravel, a bench, a walkway of pavers
                for q in 0..<6 {
                    let bx = x - 44 + Double(q) * 17
                    c.R(bx, GY - 4, 0.25, 4, Col(0x6a6a6a)); c.R(bx + 0.25, GY - 4, 2.2, 1.4, Col(0xb22234)); c.R(bx + 0.25, GY - 4, 1, 0.8, Col(0x3c3b6e))
                    if q % 2 == 0 { c.ellStroke(bx - 2, GY - 3, 1.6, 1.6, 0.7, Col(0x3a6a3a).shade(sd)); c.circ(bx - 2, GY - 4.4, 0.5, Col(0xc8281e)) }
                }
                for q in 0..<12 { c.R(x - 52 + Double(q) * 9, GY + 0.6, 8.4, 1.2, Col(0xc8bca8).shade(sd)) }
                c.R(x - 70, GY - 5, 12, 1.2, wood.shade(sd)); c.R(x - 69, GY - 4, 0.8, 4, Col(0x3a3a3e)); c.R(x - 59.6, GY - 4, 0.8, 4, Col(0x3a3a3e))
            } else if sp.arg == 20 {
                // the 1902 assay office: a small stone building with a tin roof and a hand-painted sign
                let sd = 1 - dark * 0.4
                facade(x - 22, GY - 18, 36, 18, Col(0x9a8068))
                for q in 0..<12 { c.ell(x - 18 + hashN(Double(q) + 4100) * 28, GY - 3 - hashN(Double(q) + 4101) * 13, 2.2, 1.2, Col(0x7a6450).shade(sd)) }
                c.poly(Col(0x8a8e90).shade(sd), [x - 25, GY - 18, x - 4, GY - 26, x + 17, GY - 18])
                doorway(x - 6, GY - 13, 8, 13, Col(0x4a3424)); pane(x + 5, GY - 12, 6, 6)
                c.RR(x - 20, GY - 34, 32, 8, 1, Col(0xefe6cf).shade(1 - dark * 0.3))
                g.text("ASSAY OFFICE 1902", x - 4, GY - 29.4, 2.2, Col(0x5a3e2a), bold: true)
                c.R(x - 18, GY - 26, 0.8, 1, wood); c.R(x + 9, GY - 26, 0.8, 1, wood)
                label = false
                top = 38
                // the assay office: an ore cart by the door, a scale in the window, a stovepipe, a rattlesnake coiled in the doorway shade
                c.poly(Col(0x5a5a5e).shade(sd), [x + 18, GY - 6, x + 28, GY - 6, x + 26, GY - 1, x + 20, GY - 1]); c.circ(x + 21, GY - 0.6, 0.9, TIRE); c.circ(x + 25, GY - 0.6, 0.9, TIRE)
                for q in 0..<3 { c.ell(x + 21 + Double(q) * 2, GY - 6.4, 1.1, 0.7, Col(0x8a6a5a).shade(sd)) }
                c.R(x + 6.6, GY - 9, 3, 0.4, Col(0xb8862a)); c.R(x + 7.9, GY - 11, 0.3, 2, Col(0xb8862a))
                c.R(x - 14, GY - 28, 1.4, 6, Col(0x3a3a3e))
                c.ellStroke(x - 2, GY - 0.8, 1.6, 0.6, 0.6, Col(0x8a7a5a).shade(sd)); c.circ(x - 0.2, GY - 1.4, 0.5, Col(0x8a7a5a).shade(sd))
            } else if sp.arg == 21 {
                // the smelter ruins: tall adobe-brick walls with empty windows, a slag heap, a rusted flue
                let sd = 1 - dark * 0.4
                let brick = Col(0xa0705a).shade(sd)
                c.poly(brick, [x - 40, GY, x - 40, GY - 30, x - 30, GY - 34, x - 18, GY - 28, x - 18, GY])
                c.poly(brick.shade(0.9), [x - 10, GY, x - 10, GY - 22, x + 4, GY - 24, x + 14, GY - 16, x + 14, GY])
                c.R(x - 34, GY - 24, 6, 8, Col(0x2a1c16)); c.R(x - 4, GY - 16, 5, 7, Col(0x2a1c16))
                for q in 0..<10 { c.R(x - 40 + hashN(Double(q) + 4300) * 52, GY - 2 - hashN(Double(q) + 4301) * 28, 3, 1, brick.shade(0.8)) }
                c.R(x + 22, GY - 40, 4, 40, Col(0x7a4a32).shade(sd)); c.R(x + 21, GY - 41, 6, 2, Col(0x5a3624).shade(sd))
                c.poly(Col(0x2e2a2a).shade(sd), [x + 30, GY + 1, x + 38, GY - 8, x + 50, GY - 10, x + 60, GY + 1])
                label = true
                top = 44
                // the smelter: glassy black slag catching the light, a rusted ore car tipped on its side, a few firebricks scattered, a swallow's mud nest under the arch
                for q in 0..<6 { if sin(NOW * 1.5 + Double(q) * 1.9) > 0.6 { c.circ(x + 36 + Double(q) * 3.4, GY - 3 - Double(q % 3) * 1.8, 0.5, Col(0xc8d8e8)) } }
                c.save(); c.translate(x - 54, GY - 2); c.rotate(-0.4); c.poly(Col(0x6a3a22).shade(sd), [-5, -4, 5, -4, 4, 2, -4, 2]); c.restore(); c.circ(x - 50, GY - 0.6, 1.2, TIRE)
                for q in 0..<5 { c.RR(x - 16 + Double(q) * 5, GY - 1.4 - Double(q % 2), 2.6, 1.2, 0.2, Col(0xd8b890).shade(sd)) }
                c.ell(x - 33, GY - 23.4, 1.6, 1.2, Col(0x8a6a4a).shade(sd))
            } else if sp.arg == 22 {
                // the cemetery: rock-piled graves, a few weathered crosses, a sagging wire fence
                let sd = 1 - dark * 0.4
                for q in 0..<5 {
                    let gx = x - 36 + Double(q) * 18
                    c.ell(gx, GY - 1, 7, 2.4, Col(0x8a7a66).shade(sd))
                    for r in 0..<5 { c.circ(gx - 5 + Double(r) * 2.5, GY - 2 - hashN(Double(q * 5 + r) + 4400) * 1.6, 1.3, Col(0x6a5a4a).shade(sd)) }
                    if q % 2 == 0 { c.R(gx - 0.6, GY - 11, 1.2, 9, Col(0x9a8466).shade(sd)); c.R(gx - 3, GY - 9, 6, 1.1, Col(0x9a8466).shade(sd)) }
                }
                for q in 0..<6 { c.R(x - 46 + Double(q) * 18, GY - 7, 0.8, 7, Col(0x6a5a4a).shade(sd)) }
                c.seg(x - 46, GY - 6, x + 44, GY - 5, 0.4, Col(0x8a8a86).shade(sd))
                label = true
                top = 18
                // the cemetery: plastic flowers faded by the sun, a hand-made sign at the gate, a few names painted on stones, a lizard on a rock
                for q in 0..<5 { let gx = x - 36 + Double(q) * 18; c.circ(gx + 3, GY - 3.6, 0.7, [Col(0xe8a0b0), Col(0xf2e08a), Col(0xa8c8e8)][q % 3].shade(sd)); c.seg(gx + 3, GY - 3, gx + 3, GY - 1, 0.25, Col(0x6a8a5a)) }
                c.R(x - 58, GY - 12, 0.8, 12, wood.shade(sd)); c.RR(x - 66, GY - 18, 17, 7, 0.6, Col(0xe8dcc4).shade(sd)); g.text("PIONEER", x - 57.5, GY - 15.8, 1.5, Col(0x3a2a1e), bold: true); g.text("CEMETERY", x - 57.5, GY - 13.6, 1.4, Col(0x3a2a1e), bold: true)
                c.ell(x + 30, GY - 1.6, 3, 1.4, Col(0x8a7a66).shade(sd)); c.seg(x + 28, GY - 3, x + 32, GY - 3.3, 0.5, Col(0x8a7a5a)); c.circ(x + 32.4, GY - 3.4, 0.4, Col(0x8a7a5a))
            } else if sp.arg == 23 {
                // the farm fields: a flock of sandhill cranes, tall and gray with red crowns, some feeding, two flying in
                let sd = 1 - dark * 0.4
                c.R(x - 70, GY - 4, 140, 4, Col(0xb8a868).shade(sd))
                for q in 0..<9 {
                    let bx = x - 60 + Double(q) * 14 + hashN(Double(q) + 4500) * 6
                    let head = hashN(Double(q) + 4501) < 0.4
                    let gray = Col(0x9a9894).shade(sd)
                    c.ell(bx, GY - 11, 5.6, 3.2, gray); c.poly(Col(0x7a7874).shade(sd), [bx - 5, GY - 12, bx - 9, GY - 9, bx - 4, GY - 9.6])
                    c.R(bx - 1.6, GY - 8, 0.7, 8, Col(0x3a3a38)); c.R(bx + 1, GY - 8, 0.7, 8, Col(0x3a3a38))
                    if head { c.seg(bx + 4, GY - 12, bx + 7, GY - 5, 1.6, gray); c.circ(bx + 7.2, GY - 4.6, 1.3, gray) } else { c.seg(bx + 4, GY - 12, bx + 6, GY - 20, 1.6, gray); c.circ(bx + 6.4, GY - 20.8, 1.5, gray); c.circ(bx + 6.2, GY - 21.6, 0.9, Col(0xc83a2a)); c.R(bx + 7.4, GY - 21, 2.4, 0.7, Col(0x5a5a56)) }
                }
                for q in 0..<2 {
                    let fx = x - 20 + Double(q) * 30 + sin(NOW * 0.5 + Double(q)) * 8, fy = GY - 46 - Double(q) * 8
                    let flap = sin(NOW * 5 + Double(q) * 2) * 4
                    c.seg(fx - 7, fy, fx + 7, fy, 1.2, Col(0x8a8884)); c.seg(fx, fy, fx - 3, fy - flap, 1.4, Col(0x8a8884)); c.seg(fx, fy, fx + 3, fy - flap, 1.4, Col(0x8a8884))
                }
                label = true
                top = 54
                // the fields: rows of furrows, a pivot sprinkler arm out across them with its spray catching light, a farm truck on the levee road
                for q in 0..<8 { c.R(x - 70, GY - 3.6 + Double(q) * 0.45, 140, 0.15, Col(0x8a7a4a, 0.5)) }
                c.R(x - 70, GY - 18, 140, 0.8, Col(0x8a8f96).shade(sd)); for q in 0..<6 { let tx = x - 70 + Double(q) * 28; c.seg(tx, GY - 18, tx - 2, GY - 4, 0.4, Col(0x8a8f96).shade(sd)); c.seg(tx, GY - 18, tx + 2, GY - 4, 0.4, Col(0x8a8f96).shade(sd)) }
                for q in 0..<20 { let p = (NOW * 1.5 + Double(q) / 20).truncatingRemainder(dividingBy: 1); c.circ(x - 68 + Double(q) * 7, GY - 17 + p * 12, 0.3, Col(0xc8e0f0, 0.6 * (1 - p))) }
                toy(4, x + 90, GY - 4, -1, -1, 0, Col(0xf4f4f0))
            } else if sp.arg == 24 {
                // the viewing deck at the end of the trail: a raised wooden platform with rails and a bench
                let sd = 1 - dark * 0.4
                let wd = Col(0x8a6a48).shade(sd)
                c.R(x - 26, GY - 18, 52, 3, wd)
                for q in 0..<4 { c.R(x - 24 + Double(q) * 16, GY - 15, 2, 15, wd.shade(0.85)) }
                c.R(x - 26, GY - 28, 52, 1.4, wd); c.R(x - 26, GY - 23, 52, 1, wd)
                for q in 0..<7 { c.R(x - 26 + Double(q) * 8.6, GY - 28, 1, 10, wd) }
                c.poly(wd.shade(0.9), [x + 26, GY - 16, x + 46, GY, x + 42, GY, x + 24, GY - 14])
                c.R(x - 12, GY - 22, 14, 1.6, wd.shade(1.1))
                label = true
                top = 32
                // the deck: a scope on a post, a brass mileage marker set in the floor, binoculars hung on a hook, a couple taking in the view
                c.R(x + 16, GY - 24, 0.8, 6, Col(0x3a3a3e)); c.RR(x + 14, GY - 27, 6, 3, 1, Col(0x2e5a9a)); c.R(x + 19.6, GY - 26.6, 1, 2.2, Col(0x2a2a2e))
                c.circ(x - 4, GY - 18.6, 0.8, Col(0xb8862a))
                if g.phase == .play && dark < 0.6 { person(x - 18, GY - 18, 850 + g.day, 1, 0, false); person(x - 11, GY - 18, 851 + g.day, 1, 0, false) }
            } else if sp.arg == 25 {
                // the sign leaving Hope on US 60
                let sd = 1 - dark * 0.4
                c.R(x - 20, GY - 20, 1.6, 20, Col(0x8a8a88).shade(sd)); c.R(x + 18, GY - 20, 1.6, 20, Col(0x8a8a88).shade(sd))
                c.RR(x - 28, GY - 36, 56, 18, 1.5, Col(0x1e5a3a).shade(1 - dark * 0.3))
                c.RR(x - 26.6, GY - 34.6, 53.2, 15.2, 1, Col(0xf4f0e8).shade(1 - dark * 0.3)); c.RR(x - 25.8, GY - 33.8, 51.6, 13.6, 0.8, Col(0x1e5a3a).shade(1 - dark * 0.3))
                g.text("IF YOU CAN READ THIS", x, GY - 29.4, 2.6, CREAM, bold: true)
                g.text("YOU'RE BEYOND HOPE", x, GY - 24.6, 2.8, CREAM, bold: true)
                label = false
                top = 40
                // the Hope sign: bullet holes and stickers, a reply someone painted on the back of the post, a creosote, a hubcap in the ditch
                for q in 0..<5 { c.circ(x - 22 + hashN(Double(q) + 4600) * 44, GY - 33 + hashN(Double(q) + 4601) * 12, 0.35, Col(0x2a2a2e)) }
                for q in 0..<3 { c.RR(x - 18 + Double(q) * 2.6, GY - 15 + Double(q) * 2, 2.2, 1.4, 0.3, [Col(0xd9412e), Col(0xf2c14e), Col(0x3a6ea5)][q]) }
                creosote(x + 34, GY + 1, 26); c.ellStroke(x - 34, GY + 1.4, 2.2, 0.8, 0.5, Col(0xc8c8c4))
            } else if sp.arg == 26 {
                // Dick Wick Hall's stone obelisk between two saguaros, and the roadside marker
                let sd = 1 - dark * 0.4
                c.R(x - 10, GY - 3, 20, 3, Col(0x9a8a78).shade(sd))
                c.poly(Col(0x8a7a66).shade(sd), [x - 6, GY - 3, x - 3, GY - 30, x + 3, GY - 30, x + 6, GY - 3])
                c.poly(Col(0x8a7a66).shade(sd * 0.85), [x, GY - 34, x - 3, GY - 30, x + 3, GY - 30])
                for s2 in [-26.0, 26.0] { c.R(x + s2 - 2, GY - 34, 4, 34, Col(0x4a7a3a).shade(sd)); c.R(x + s2 + 2, GY - 22, 5, 3, Col(0x4a7a3a).shade(sd)); c.R(x + s2 + 5, GY - 28, 3, 9, Col(0x4a7a3a).shade(sd)) }
                c.R(x + 40, GY - 14, 1.4, 14, wood)
                c.RR(x + 32, GY - 26, 18, 12, 1, Col(0x6a4a2a).shade(1 - dark * 0.4))
                g.text("SALOME", x + 41, GY - 21.6, 2.4, CREAM, bold: true)
                g.text("WHERE SHE DANCED", x + 41, GY - 17.8, 1.4, Col(0xf2c14e), bold: true)
                label = true
                top = 38
                // Salome: a camp chair facing the obelisk, a horned toad on the base, a little cairn of visitors' stones, the old frog-sign joke hand-lettered on a board
                c.ellStroke(x - 12, GY - 1, 1.4, 0.7, 0.4, Col(0x8a7a5a).shade(sd)); c.circ(x - 10.4, GY - 1.4, 0.5, Col(0x8a7a5a).shade(sd))
                for q in 0..<4 { c.ell(x + 14, GY - 0.8 - Double(q) * 1.2, 2 - Double(q) * 0.4, 0.7, Col(0x9a8a78).shade(sd * (0.9 + Double(q) * 0.05))) }
                c.R(x - 46, GY - 10, 0.8, 10, wood.shade(sd)); c.RR(x - 54, GY - 17, 17, 7.6, 0.6, Col(0xe8dcc4).shade(sd))
                g.text("FROG THAT", x - 45.5, GY - 15, 1.4, Col(0x3a2a1e), bold: true); g.text("NEVER LEARNED", x - 45.5, GY - 13, 1.2, Col(0x3a2a1e), bold: true); g.text("TO SWIM", x - 45.5, GY - 11, 1.3, Col(0x3a2a1e), bold: true)
            } else if sp.arg == 27 {
                // the Poston memorial: a tall white column on a round base, the kiosk beside it, and trees planted by families
                let sd = 1 - dark * 0.4
                c.ell(x, GY - 1, 22, 3.4, Col(0xb8b0a2).shade(sd))
                c.R(x - 14, GY - 4, 28, 3, Col(0xc8c0b2).shade(sd))
                c.poly(Col(0xe8e4da).shade(sd), [x - 4, GY - 4, x - 2.4, GY - 54, x + 2.4, GY - 54, x + 4, GY - 4])
                c.poly(Col(0xd0ccc2).shade(sd), [x + 0.4, GY - 4, x + 0.4, GY - 54, x + 2.4, GY - 54, x + 4, GY - 4])
                c.R(x + 30, GY - 14, 18, 14, Col(0xd8ccb4).shade(sd)); c.poly(Col(0x7a5a3a).shade(sd), [x + 27, GY - 14, x + 39, GY - 20, x + 51, GY - 14])
                for q in 0..<3 { let tx = x - 46 + Double(q) * 12; c.R(tx, GY - 10, 1.6, 10, Col(0x5a4a3a).shade(sd)); c.ell(tx + 0.8, GY - 14, 6, 5, Col(0x5a7a3a).shade(sd)) }
                label = true
                top = 58
                // Poston: paper cranes strung on the kiosk rail, stones placed on the base, a plaque, the shade of the planted trees on the ground
                for q in 0..<6 { let px = x + 30 + Double(q) * 3; let sw = sin(NOW * 2 + Double(q)) * 0.4; c.seg(px, GY - 14, px + sw, GY - 10, 0.15, Col(0x6a6a6a)); c.poly([Col(0xd9412e), Col(0xf2c14e), Col(0x3a6ea5), Col(0xf4f4f0), Col(0x4f9a5a), Col(0xe8a0b0)][q], [px - 1 + sw, GY - 10, px + sw, GY - 11, px + 1 + sw, GY - 10, px + sw, GY - 9.2]) }
                for q in 0..<5 { c.ell(x - 10 + Double(q) * 4.6, GY - 4.6, 0.9, 0.6, Col(0x8a7a66).shade(sd)) }
                c.RR(x - 6, GY - 22, 12, 8, 0.6, Col(0x8a6a2a).shade(sd)); for q in 0..<4 { c.R(x - 5, GY - 20.6 + Double(q) * 1.6, 10, 0.3, Col(0xd8b048)) }
                for q in 0..<3 { c.ell(x - 46 + Double(q) * 12 + 2, GY + 0.6, 7, 1.2, Col(0x000000, 0.12)) }
            } else if sp.arg == 28 {
                // the London Bridge: five granite arches over the channel, lamp posts along the top, a boat passing under
                let sd = 1 - dark * 0.4
                let st = Col(0xb8ac98).shade(sd)
                c.vfill(x - 90, GY - 10, 180, 10, [(0, Col(0x3a7aa8).shade(sd)), (1, Col(0x2a5a88).shade(sd))])
                c.R(x - 90, GY - 34, 180, 8, st)
                c.R(x - 92, GY - 36, 184, 2.4, st.shade(1.08))
                for q in 0..<5 {
                    let ax = x - 72 + Double(q) * 36
                    c.R(ax - 18, GY - 26, 6, 26, st.shade(0.92))
                    c.arcFill(ax, GY - 8, 13, PI, PI * 2, Col(0x24465e).shade(sd))
                }
                c.R(x + 72, GY - 26, 6, 26, st.shade(0.92))
                for q in 0..<9 { let lx = x - 84 + Double(q) * 21; c.R(lx, GY - 46, 0.9, 10, Col(0x2a2a28)); c.circ(lx + 0.45, GY - 47, 1.4, dark > 0.3 ? Col(0xfff2c0) : Col(0x4a4a46)); if dark > 0.3 { lights.append((lx, GY - 47, 12)) } }
                let bx = x - 100 + (NOW * 14).truncatingRemainder(dividingBy: 200)
                c.poly(Col(0xf4f0e8).shade(sd), [bx - 8, GY - 6, bx + 8, GY - 6, bx + 6, GY - 3, bx - 6, GY - 3]); c.R(bx - 3, GY - 9, 6, 3, Col(0x2a6a9a).shade(sd))
                label = true
                top = 52
                // the bridge: lamplight reflected and broken on the water, pigeons on the parapet, a jet ski's wake, Union Jacks along the top
                for q in 0..<9 { let lx = x - 84 + Double(q) * 21; if dark > 0.3 { c.R(lx - 0.6, GY - 9 + sin(NOW * 3 + Double(q)) * 0.4, 1.8, 0.4, Col(0xfff2c0, 0.6)); c.R(lx - 1, GY - 6.6, 2.4, 0.3, Col(0xfff2c0, 0.4)) } }
                for q in 0..<5 { c.ell(x - 60 + Double(q) * 23, GY - 37, 1, 0.7, Col(0x8a8a90).shade(sd)); c.circ(x - 59 + Double(q) * 23, GY - 37.8, 0.45, Col(0x6a6a70).shade(sd)) }
                let jx = x + 100 - (NOW * 30).truncatingRemainder(dividingBy: 200)
                c.RR(jx - 2.4, GY - 5, 4.8, 1.6, 0.6, Col(0xf2c14e).shade(sd)); seated(jx - 0.6, GY - 5, 860, 1.4); for q in 0..<5 { c.R(jx + 3 + Double(q) * 3, GY - 3.6, 3, 0.4, Col(0xffffff, 0.6 - Double(q) * 0.1)) }
                for q in 0..<3 { let fx = x - 40 + Double(q) * 40; c.R(fx, GY - 44, 0.5, 8, Col(0x6a6a6a)); c.R(fx + 0.5, GY - 44, 4, 2.6, Col(0x24324a)); c.R(fx + 0.5, GY - 42.9, 4, 0.5, Col(0xc8281e)); c.R(fx + 2.3, GY - 44, 0.5, 2.6, Col(0xc8281e)) }
            } else if sp.arg == 29 {
                // the channel walk: a palm-lined promenade with benches and a lamp
                let sd = 1 - dark * 0.4
                c.R(x - 60, GY - 3, 120, 3, Col(0xd8ccb4).shade(sd))
                for q in 0..<3 { let px = x - 44 + Double(q) * 44; c.R(px - 1.2, GY - 34, 2.4, 31, Col(0x8a6a4a).shade(sd)); for r in 0..<6 { let a = Double(r) / 6 * PI * 2; c.seg(px, GY - 34, px + cos(a) * 11, GY - 34 + sin(a) * 4 + 3, 1.6, Col(0x4a7a3a).shade(sd)) } }
                for q in 0..<2 { let bx = x - 24 + Double(q) * 44; c.R(bx, GY - 7, 12, 1.4, Col(0x6a4a2a).shade(sd)); c.R(bx, GY - 11, 12, 1, Col(0x6a4a2a).shade(sd)); c.R(bx + 1, GY - 6, 0.8, 6, Col(0x2a2a28)); c.R(bx + 10, GY - 6, 0.8, 6, Col(0x2a2a28)) }
                label = true
                top = 40
                // the channel walk: ducks paddling, a family on the bench, a boat tied at the dock cleat, the lamp's glow after dark
                c.vfill(x - 60, GY, 120, 6, [(0, Col(0x3a7aa8).shade(sd)), (1, Col(0x2a5a88).shade(sd))])
                for q in 0..<3 { let dx = x - 30 + Double(q) * 9 + sin(NOW * 0.4 + Double(q)) * 4; c.ell(dx, GY + 2.4, 1.6, 0.7, Col(0x7a5a3e).shade(sd)); c.circ(dx + 1.4, GY + 1.6, 0.55, Col(0x2a6a4a).shade(sd)); c.ellStroke(dx - 2, GY + 2.8, 1.6, 0.3, 0.2, Col(0xffffff, 0.4)) }
                if g.phase == .play && dark < 0.6 { seated(x - 20, GY - 7, 870, 0); seated(x - 14, GY - 7, 871, 0.2) }
                c.poly(Col(0xf4f0e8).shade(sd), [x + 30, GY + 1, x + 50, GY + 1, x + 47, GY + 4, x + 33, GY + 4]); c.R(x + 36, GY - 1.6, 6, 2.6, Col(0x2a6a9a).shade(sd))
                // Winterfest: vendor tents down the boulevard and a crowd under the bridge lights
                if g.phase == .play && g.on(EV_WINTER) {
                    for k in 0..<4 { canopy(x - 70 + Double(k) * 30, 12, [Col(0xd9412e), Col(0x3a6ea5), Col(0xf2c14e), Col(0x4f9a5a)][k], Col(0xf4f1ea)) }
                    crowd(x - 80, x + 40, 9, 2207)
                }
            } else if sp.arg == 30 {
                // the prison: the sally port gate in thick adobe walls, the cell block with strap-iron doors
                let sd = 1 - dark * 0.4
                let ad = Col(0xc8a882).shade(sd)
                c.R(x - 70, GY - 26, 140, 26, ad)
                c.R(x - 72, GY - 28, 144, 2.4, ad.shade(1.06))
                c.arch(x - 9, GY - 22, 18, 22, Col(0x2a1e16))
                for q in 0..<6 { c.R(x - 7 + Double(q) * 2.8, GY - 20, 0.8, 20, Col(0x4a4a46)) }
                c.R(x - 9, GY - 12, 18, 0.8, Col(0x4a4a46))
                for q in 0..<4 { let cx = x - 62 + Double(q) * 13; c.R(cx, GY - 18, 8, 12, Col(0x3a2c22)); for r in 0..<3 { c.R(cx + 1 + Double(r) * 2.6, GY - 18, 0.6, 12, Col(0x6a6a66)) }; c.R(cx, GY - 13, 8, 0.6, Col(0x6a6a66)) }
                c.RR(x + 16, GY - 24, 46, 9, 1, Col(0xefe6cf).shade(1 - dark * 0.3))
                g.text("YUMA TERRITORIAL PRISON", x + 39, GY - 19.4, 1.9, Col(0x5a3e2a), bold: true)
                label = false
                top = 34
                // the prison: a tour group by the gate with a ranger, a wooden sign of the rules, swallows round the walls, a tumbleweed caught at the gate
                if g.phase == .play && dark < 0.5 { person(x + 30, GY + 3, 890, -1, 0, false); for q in 0..<3 { person(x + 40 + Double(q) * 6, GY + 3, 891 + q + g.day, -1, 0, false) } }
                for q in 0..<4 { let a = NOW * 1.4 + Double(q) * 1.6; let bx = x + cos(a) * 50, by = GY - 34 + sin(a * 1.3) * 6; c.seg(bx - 1.6, by - sin(NOW * 9 + Double(q)), bx, by, 0.4, INK); c.seg(bx, by, bx + 1.6, by - sin(NOW * 9 + Double(q)), 0.4, INK) }
                for q in 0..<6 { let a = Double(q) / 6 * PI * 2; c.arcStroke(x + 4 + cos(a) * 1, GY - 2.6 + sin(a) * 1, 2.4, a, a + 2.4, 0.3, Col(0x8a6a44).shade(sd)) }
                // Midnight at the Oasis week: classic cars rolling past on their way to the stadium
                if g.phase == .play && g.on(EV_OASIS) {
                    for k in 0..<3 {
                        let cx = (x - 160 + (NOW * 14 + Double(k) * 60).truncatingRemainder(dividingBy: 320))
                        let cc = [Col(0x2fb0a8), Col(0xc8281e), Col(0xf2e0b0)][k]
                        c.RR(cx - 12, GY + 4, 24, 4.6, 1.8, cc); c.RR(cx - 6, GY + 0.6, 12, 4, 2, cc.shade(0.9)); c.RR(cx - 4.6, GY + 1.2, 9.2, 2.6, 1, GLASS)
                        c.R(cx - 13, GY + 7, 26, 0.8, Col(0xd8d8d4)); wheelAt(cx - 7, GY + 10, 2.4); wheelAt(cx + 7, GY + 10, 2.4)
                        c.ell(cx + 11, GY + 2.6, 2, 0.6, cc.shade(1.1))
                    }
                    c.RR(x - 70, GY - 44, 56, 8, 1.2, Col(0x1c2f6b)); g.text("MIDNIGHT AT THE OASIS", x - 42, GY - 40, 2.6, Col(0xf2c14e), bold: true)
                }
            } else if sp.arg == 31 {
                // the guard tower on the bluff: a round stone base with a lookout on top
                let sd = 1 - dark * 0.4
                c.R(x - 9, GY - 30, 18, 30, Col(0xb89a78).shade(sd))
                for q in 0..<8 { c.ell(x - 6 + hashN(Double(q) + 4900) * 12, GY - 4 - hashN(Double(q) + 4901) * 24, 2, 1.1, Col(0x9a7e60).shade(sd)) }
                c.R(x - 12, GY - 32, 24, 3, Col(0x8a6a4a).shade(sd))
                c.R(x - 10, GY - 42, 1, 10, Col(0x6a4a2a).shade(sd)); c.R(x + 9, GY - 42, 1, 10, Col(0x6a4a2a).shade(sd))
                c.poly(Col(0x7a5a3a).shade(sd), [x - 14, GY - 42, x, GY - 50, x + 14, GY - 42])
                c.R(x - 10, GY - 37, 20, 0.8, Col(0x6a4a2a).shade(sd))
                label = true
                top = 54
                // the guard tower: a flag on the lookout, a stair cut in the bluff, a bench for the view, the river glinting below
                c.R(x + 2, GY - 66, 0.5, 10, Col(0x6a6a6a)); c.R(x + 2.5, GY - 66, 5, 3, Col(0xb22234)); c.R(x + 2.5, GY - 65, 5, 0.8, Col(0xf4f0e8)); c.R(x + 2.5, GY - 66, 2, 1.6, Col(0x3c3b6e))
                for q in 0..<6 { c.R(x - 30 + Double(q) * 3, GY - 2 - Double(q) * 2.4, 3.2, 0.8, Col(0x9a8a78).shade(sd)) }
                c.R(x + 30, GY - 4, 10, 1, wood.shade(sd)); c.R(x + 31, GY - 3, 0.6, 3, wood.shade(sd)); c.R(x + 38.4, GY - 3, 0.6, 3, wood.shade(sd))
                for q in 0..<4 { if sin(NOW * 2 + Double(q) * 1.4) > 0.5 { c.R(x + 50 + Double(q) * 6, GY - 1, 3, 0.4, Col(0xffffff, 0.6)) } }
            } else if sp.arg == 32 {
                // Parker Dam: a concrete arch across the gorge, the gate towers along the top, the road across it, the powerplant below
                let sd = 1 - dark * 0.4
                let conc = Col(0xd8d2c4).shade(sd)
                c.poly(conc, [x - 80, GY - 8, x - 70, GY - 40, x + 70, GY - 40, x + 80, GY - 8])
                c.poly(conc.shade(0.9), [x - 80, GY - 8, x - 70, GY - 40, x - 60, GY - 40, x - 68, GY - 8])
                c.R(x - 74, GY - 42, 148, 3, conc.shade(1.05))
                for q in 0..<5 { let tx = x - 60 + Double(q) * 30; c.R(tx - 5, GY - 62, 10, 20, conc.shade(0.96)); c.R(tx - 6, GY - 64, 12, 2.4, conc.shade(0.85)); c.R(tx - 2, GY - 58, 4, 6, Col(0x3a3a38).shade(sd)) }
                c.R(x - 70, GY - 46, 140, 1.2, Col(0x6a6a66).shade(sd))
                c.R(x + 40, GY - 18, 30, 10, Col(0xc8c0b0).shade(sd)); for q in 0..<4 { c.R(x + 43 + Double(q) * 7, GY - 15, 4, 4, GLASS.shade(sd)) }
                for q in 0..<6 { c.R(x - 60 + Double(q) * 22 + sin(NOW * 3 + Double(q)) * 2, GY - 7, 10, 0.8, Col(0xf4f8fc, 0.6)) }
                if dark > 0.3 { for q in 0..<5 { lights.append((x - 60 + Double(q) * 30, GY - 46, 14)) } }
                label = true
                top = 68
                // the dam: spillway mist, a pelican sitting on the boom, the powerhouse lights after dark, a boat at the foot
                for q in 0..<8 { let p = (NOW * 0.4 + Double(q) / 8).truncatingRemainder(dividingBy: 1); c.circ(x + 50 + p * 20, GY - 6 - p * 10, 2 + p * 5, Col(0xf4f8ff, 0.18 * (1 - p))) }
                c.ell(x - 40, GY - 40, 2.6, 1.6, Col(0xf4f0e8).shade(sd)); c.circ(x - 38, GY - 42, 1, Col(0xf4f0e8).shade(sd)); c.poly(Col(0xe8b040), [x - 37.4, GY - 42, x - 33, GY - 41, x - 37.4, GY - 41.2])
                if dark > 0.3 { for q in 0..<6 { c.R(x - 20 + Double(q) * 7, GY - 12, 2, 1.4, Col(0xffe7a0)) }; lights.append((x, GY - 10, 30)) }
                c.poly(Col(0xf4f0e8).shade(sd), [x + 70, GY - 2, x + 84, GY - 2, x + 82, GY + 1, x + 72, GY + 1])
            } else if sp.arg == 33 {
                // the Andrade crossing: the border fence, the walk-through gate, and the big gravel parking lot full of RV toads
                let sd = 1 - dark * 0.4
                for q in 0..<24 { c.R(x - 60 + Double(q) * 5, GY - 30, 1.6, 30, Col(0x6a5a4a).shade(sd)) }
                c.R(x - 8, GY - 22, 16, 22, Col(0xc8c0b0).shade(sd)); c.R(x - 5, GY - 18, 10, 18, Col(0x3a3a38).shade(sd))
                c.RR(x - 22, GY - 40, 44, 8, 1, Col(0x2a4a7a).shade(1 - dark * 0.3))
                g.text("ANDRADE  ·  PORT OF ENTRY", x, GY - 35.4, 2.2, CREAM, bold: true)
                for q in 0..<5 { let cx = x + 40 + Double(q) * 18; c.RR(cx, GY - 7, 14, 5, 1.5, carTint(Double(q) + 8400).shade(sd)); c.circ(cx + 3, GY - 2, 1.6, Col(0x1e1e1e)); c.circ(cx + 11, GY - 2, 1.6, Col(0x1e1e1e)) }
                label = false
                top = 44
                // the Andrade crossing: folks walking back with bags from the pharmacy and the dentist, a water vendor, a shade tent at the gate
                if g.phase == .play && dark < 0.5 {
                    for q in 0..<4 { let px = x - 50 + Double(q) * 10 + sin(NOW * 0.3 + Double(q)) * 6; person(px, GY + 3, 900 + q + g.day, q % 2 == 0 ? 1 : -1, NOW * 6 + Double(q), true); c.RR(px + 2.4, GY - 8, 2.4, 3, 0.4, Col(0xf4f4f0)) }
                }
                c.poly(Col(0xf4f4f0).shade(sd), [x - 14, GY - 14, x, GY - 18, x + 14, GY - 14]); c.R(x - 13, GY - 14, 0.5, 14, Col(0x8a8f96)); c.R(x + 12.5, GY - 14, 0.5, 14, Col(0x8a8f96))
                c.RR(x + 18, GY - 5, 7, 5, 0.6, Col(0x3a6ea5).shade(sd)); g.text("AGUA", x + 21.5, GY - 7, 1.5, CREAM, bold: true)
            } else if sp.arg == 34 {
                // Senator Wash: the reservoir shore, a few ducks, a fisherman on a bucket
                let sd = 1 - dark * 0.4
                c.vfill(x - 70, GY - 6, 140, 6, [(0, Col(0x3a7aa8).shade(sd)), (1, Col(0x2a5a88).shade(sd))])
                for q in 0..<5 { let dx = x - 50 + Double(q) * 18 + sin(NOW * 0.4 + Double(q)) * 4; c.ell(dx, GY - 6.6, 2.4, 1.2, Col(0x5a4a3a).shade(sd)); c.circ(dx + 2, GY - 8, 0.9, Col(0x2a6a3a).shade(sd)) }
                c.R(x + 40, GY - 4, 3, 4, Col(0xe8e0d0).shade(sd)); c.circ(x + 41.5, GY - 9, 1.6, Col(0xe0b89a).shade(sd)); c.R(x + 40, GY - 8, 3, 4, Col(0x3a6a9a).shade(sd))
                c.seg(x + 42, GY - 7, x + 26, GY - 18, 0.5, Col(0x5a4a3a)); c.seg(x + 26, GY - 18, x + 24, GY - 6, 0.2, Col(0xe8e8e8, 0.7))
                label = true
                top = 22
                // Senator Wash: a heron working the shallows, a kayak, a cooler by the fisherman, reeds along the shore, a bobber twitching
                c.seg(x + 40, GY - 2, x + 40, GY - 6, 0.3, Col(0x5a5a4a)); c.ell(x + 40, GY - 7, 2.4, 1.3, Col(0x7a8a9a).shade(sd)); c.curve(x + 41.6, GY - 7.4, x + 43, GY - 9, x + 41.6, GY - 11, 0.6, Col(0x9aa8b4).shade(sd)); c.seg(x + 41.8, GY - 11.2, x + 44, GY - 10.8, 0.35, Col(0xe8b040))
                for q in 0..<8 { c.seg(x - 64 + Double(q) * 1.4, GY, x - 64 + Double(q) * 1.4 + sin(NOW + Double(q)) * 0.5, GY - 6 - Double(q % 3), 0.3, Col(0x6a8a4a).shade(sd)) }
                c.circ(x + 14, GY - 4 + sin(NOW * 4) * 0.4, 0.6, Col(0xd9412e)); c.RR(x - 2, GY - 4, 5, 3, 0.4, Col(0xc8281e).shade(sd))
            } else if sp.arg == 35 {
                // Oldsmobile Hill: a huge sand face with side-by-sides and dirt bikes climbing, flags on whips, a crowd up top
                let sd = 1 - dark * 0.4
                c.poly(Col(0xe0c08a).shade(sd), [x - 90, GY + 1, x - 10, GY - 56, x + 20, GY - 58, x + 100, GY + 1])
                c.poly(Col(0xc8a472).shade(sd), [x + 20, GY - 58, x + 100, GY + 1, x + 50, GY + 1])
                for q in 0..<4 {
                    let p = ((NOW * 0.12 + Double(q) * 0.27).truncatingRemainder(dividingBy: 1))
                    let vx = x - 80 + p * 75, vy = GY - p * 52
                    c.RR(vx - 4, vy - 4, 8, 3.4, 1, carTint(Double(q) + 9500).shade(sd)); c.circ(vx - 2.6, vy - 0.4, 1.4, Col(0x1e1e1e)); c.circ(vx + 2.6, vy - 0.4, 1.4, Col(0x1e1e1e))
                    c.seg(vx - 3, vy - 4, vx - 4, vy - 12, 0.4, Col(0x8a8a88)); c.poly(Col(0xf28a2a), [vx - 4, vy - 12, vx - 8, vy - 11, vx - 4, vy - 10])
                    c.ell(vx - 7, vy + 1, 4 + p * 2, 1.6, Col(0xe8d0a8, 0.5))
                }
                for q in 0..<7 { c.circ(x - 10 + Double(q) * 4, GY - 60, 1.4, [Col(0xd85a6a), Col(0x5a8ad8), Col(0x2a2a2a)][q % 3].shade(sd)) }
                label = true
                top = 66
                // the hill: a crowd under canopies cheering up top, a flagger at the bottom, dust hanging over the face, a tow strap ready on a quad
                for q in 0..<4 { canopy(x + 40 + Double(q) * 26, 10, [Col(0xd9412e), Col(0x3a6ea5), Col(0xf2c14e), Col(0x4f9a5a)][q], Col(0xf4f1ea)) }
                c.R(x - 86, GY - 12, 0.5, 12, Col(0x6a6a6a)); c.poly(Col(0x3fb06a), [x - 85.5, GY - 12, x - 81, GY - 11 + sin(NOW * 6), x - 85.5, GY - 9])
                for q in 0..<5 { let p = (NOW * 0.15 + Double(q) / 5).truncatingRemainder(dividingBy: 1); c.circ(x - 70 + Double(q) * 14, GY - 20 - p * 30, 6 + p * 10, Col(0xe0c8a0, 0.12 * (1 - p))) }
                // Presidents' Day weekend: sand rails and buggies everywhere, flags on whips, a crowd on the dune
                if g.phase == .play && g.day >= 48 && g.day <= 50 {
                    for k in 0..<5 {
                        let bx = x - 90 + Double(k) * 40 + sin(NOW * 0.7 + Double(k)) * 6, bb = GY - 2 - Double(k % 2) * 6
                        c.RR(bx - 8, bb - 5, 16, 4, 1.2, [Col(0x1c1a1a), Col(0xd9412e), Col(0x3a6ea5), Col(0xf2c14e), Col(0x4a9a5a)][k])
                        c.seg(bx - 5, bb - 5, bx - 2, bb - 10, 0.7, Col(0x2a2a2a)); c.seg(bx + 4, bb - 5, bx + 1, bb - 10, 0.7, Col(0x2a2a2a)); c.R(bx - 3, bb - 10.5, 5, 0.8, Col(0x2a2a2a))
                        wheelAt(bx - 5, bb, 2.8); wheelAt(bx + 5, bb, 2.8)
                        c.seg(bx - 7, bb - 5, bx - 8, bb - 22, 0.3, Col(0x2a2a2a))
                        let wc = dark > 0.4 ? Col([0x6aff6a, 0xff6ad8, 0x6ad8ff, 0xffd86a, 0xff6a6a][k], 0.9) : Col(0xf28a1e)
                        c.poly(wc, [bx - 8, bb - 22, bx - 3 + sin(NOW * 5 + Double(k)) * 0.6, bb - 20.6, bx - 8, bb - 19])
                    }
                    crowd(x + 60, x + 130, 8, 3501)
                }
            } else if sp.arg == 11 {
                // Castle Dome City: a street of weathered board buildings with false fronts, a boardwalk in front
                let sd = 1 - dark * 0.4
                let boards: [Col] = [Col(0x8a6a4a), Col(0x7a5a3c), Col(0x9a7a56), Col(0x6a4e36)]
                let names = ["SALOON", "ASSAY OFFICE", "GENERAL STORE", "HOTEL"]
                for k in 0..<4 {
                    let bx = x - 96 + Double(k) * 48, bh = 28 + Double(k % 2) * 8
                    c.R(bx, GY - bh, 42, bh, boards[k].shade(sd))
                    var rx = bx + 3
                    while rx < bx + 42 { c.R(rx, GY - bh, 0.4, bh, boards[k].shade(sd * 0.8)); rx += 3.4 }
                    c.R(bx - 1, GY - bh - 6, 44, 7, boards[k].shade(sd * 0.9))
                    g.text(names[k], bx + 21, GY - bh - 2.5, 2.6, Col(0xe8dcc4), bold: true)
                    c.R(bx + 16, GY - 16, 10, 16, Col(0x1c1410)); c.R(bx + 4, GY - 20, 8, 8, Col(0x2a2018)); c.R(bx + 30, GY - 20, 8, 8, Col(0x2a2018))
                }
                c.R(x - 98, GY - 2, 196, 2, Col(0x6a4e36).shade(sd))
                label = true
                top = 48
                // Castle Dome City: a hitching rail with a mule, an old wagon, a water trough, lanterns on the boardwalk posts, a tumbleweed against the saloon
                c.R(x - 90, GY - 6, 16, 0.8, Col(0x6a4a2e).shade(sd)); c.R(x - 89, GY - 6, 0.8, 6, Col(0x6a4a2e).shade(sd)); c.R(x - 75, GY - 6, 0.8, 6, Col(0x6a4a2e).shade(sd))
                burro(x - 82, GY + 1, 3)
                c.RR(x + 98, GY - 4, 10, 4, 0.5, Col(0x6a4a2e).shade(sd)); c.R(x + 99, GY - 3.4, 8, 0.8, Col(0x5a7a8a, 0.8))
                c.poly(Col(0x7a5a3a).shade(sd), [x + 110, GY - 4, x + 126, GY - 4, x + 124, GY - 9, x + 112, GY - 9]); c.ellStroke(x + 113, GY - 2, 3, 3, 0.6, Col(0x4a3424).shade(sd)); c.ellStroke(x + 123, GY - 2, 3, 3, 0.6, Col(0x4a3424).shade(sd))
                for q in 0..<4 { let lx = x - 70 + Double(q) * 48; c.RR(lx, GY - 16, 1.4, 2, 0.4, Col(0x3a3a3e)); if dark > 0.3 { c.circ(lx + 0.7, GY - 15, 0.6, Col(0xffd68a)); lights.append((lx, GY - 15, 10)) } }
            } else if sp.arg == 12 {
                // the barbershop: a small board shack, every inch inside signed in marker
                let sd = 1 - dark * 0.4
                c.R(x - 22, GY - 26, 44, 26, Col(0x8a6a4a).shade(sd))
                c.R(x - 18, GY - 22, 36, 20, Col(0xe8dcc4).shade(sd))
                for q in 0..<40 { let d2 = Double(q) + 7400; c.seg(x - 17 + hashN(d2) * 32, GY - 21 + hashN(d2 + 1) * 18, x - 13 + hashN(d2) * 32, GY - 20.4 + hashN(d2 + 1) * 18, 0.35, [Col(0x2a3a7a), Col(0x1c1410), Col(0xb5281e)][q % 3]) }
                c.RR(x - 6, GY - 14, 12, 8, 1, Col(0x8a2a24).shade(sd)); c.R(x - 1, GY - 6, 2, 6, Col(0x8a8a88))
                c.R(x + 24, GY - 22, 2.4, 18, Col(0xf4f4f0)); for q in 0..<4 { c.seg(x + 24, GY - 20 + Double(q) * 4.4, x + 26.4, GY - 17.6 + Double(q) * 4.4, 1, Col(0xb5281e)) }
                g.text("BARBER", x, GY - 29, 3, Col(0x3a2a1e), bold: true)
                label = true
                top = 36
                // the barbershop: the striped pole by the door, a visitor signing the wall with a marker, an old barber chair seen through the doorway
                c.R(x + 20, GY - 16, 2, 10, Col(0xf4f4f0).shade(sd)); for q in 0..<4 { let o = (NOW * 4 + Double(q) * 2.5).truncatingRemainder(dividingBy: 10); c.R(x + 20, GY - 16 + o, 2, 0.8, q % 2 == 0 ? Col(0xc8281e) : Col(0x2e5a9a)) }; c.dome(x + 21, GY - 16, 1.2, Col(0xc8c8c4))
                if g.phase == .play && dark < 0.5 { person(x - 26, GY + 3, 910 + g.day, 1, 0, false); c.seg(x - 23, GY - 12, x - 20, GY - 15, 0.4, Col(0x2a2a2e)) }
                c.RR(x - 3, GY - 9, 5, 4, 0.6, Col(0xc8281e).shade(sd)); c.R(x - 1.2, GY - 5, 1.4, 5, Col(0xc8c8c4).shade(sd))
            } else if sp.arg == 13 {
                // the Hull Mine: a timbered portal, the little mine train, and rocks glowing under the ultraviolet inside
                let sd = 1 - dark * 0.4
                c.poly(Col(0x7a5a4a).shade(sd), [x - 60, GY + 1, x - 40, GY - 36, x, GY - 48, x + 40, GY - 36, x + 60, GY + 1])
                c.arch(x - 11, GY - 26, 22, 26, Col(0x0c0614))
                for q in 0..<9 { let d2 = Double(q) + 7500; c.circ(x - 7 + hashN(d2) * 14, GY - 4 - hashN(d2 + 1) * 18, 1.2 + hashN(d2 + 2), [Col(0x6aff6a), Col(0xff4a6a), Col(0xffa04a)][q % 3].alpha(0.6 + 0.4 * sin(NOW * 2 + Double(q)))) }
                c.R(x - 13, GY - 28, 26, 3, Col(0x6a4a2e).shade(sd)); c.R(x - 13, GY - 26, 2.4, 26, Col(0x6a4a2e).shade(sd)); c.R(x + 10.6, GY - 26, 2.4, 26, Col(0x6a4a2e).shade(sd))
                c.R(x + 14, GY - 1.2, 50, 0.8, Col(0x5a5a5e))
                for q in 0..<3 { let tx = x + 20 + Double(q) * 14; c.RR(tx, GY - 8, 11, 6, 1, [Col(0xc8a818), Col(0x2e5a8a), Col(0x8a2a24)][q].shade(sd)); c.circ(tx + 2.4, GY - 1.6, 1.4, Col(0x1c1a1a)); c.circ(tx + 8.6, GY - 1.6, 1.4, Col(0x1c1a1a)) }
                label = true
                top = 52
                // the Hull Mine: a hand-lettered TOURS sign, a guide in a hard hat, the glow of the UV lamps spilling purple out of the portal
                c.R(x - 40, GY - 10, 0.8, 10, wood.shade(sd)); c.RR(x - 46, GY - 16, 13, 6, 0.6, Col(0xf2e8c8).shade(sd)); g.text("MINE TOURS", x - 39.5, GY - 13, 1.5, Col(0x8a2a24), bold: true)
                if g.phase == .play && dark < 0.6 { person(x - 22, GY + 3, 920, 1, 0, false); c.dome(x - 21.6, GY - 21.4, 2.2, Col(0xf2c14e)) }
                c.glow(x, GY - 12, 18, Col(0xa040ff, 0.25), Col(0xa040ff, 0))
            } else if sp.arg == 14 {
                // the rockhounds' sign pointing the way to the beds
                c.R(x - 0.8, GY - 22, 1.6, 22, wood); c.R(x + 20, GY - 22, 1.6, 22, wood)
                c.RR(x - 6, GY - 32, 34, 12, 1, Col(0x5a3e2a).shade(1 - dark * 0.4))
                g.text("HAUSER GEODE BEDS", x + 11, GY - 28.4, 2.4, CREAM, bold: true)
                g.text("BLM · CFMS", x + 11, GY - 24.4, 1.9, Col(0xf2c14e), bold: true)
                label = false
                top = 38
                // the rockhound sign: arrows painted on rocks along the turnoff, a bucket left upside down as a marker, a cairn
                let lk = 1 - dark * 0.4
                for q in 0..<4 { let rx = x + 20 + Double(q) * 9; c.ell(rx, GY - 0.8, 2.4, 1.2, Col(0x8a7a66).shade(lk)); c.poly(Col(0xf4f4f0).shade(lk), [rx - 1.4, GY - 1.2, rx + 0.6, GY - 1.2, rx + 0.6, GY - 1.8, rx + 1.8, GY - 0.8, rx + 0.6, GY + 0.2, rx + 0.6, GY - 0.4, rx - 1.4, GY - 0.4]) }
                c.RR(x - 30, GY - 4.6, 4.4, 4.6, 0.6, Col(0xf28a1e).shade(lk))
                for q in 0..<4 { c.ell(x - 40, GY - 1 - Double(q) * 1.6, 2.4 - Double(q) * 0.4, 1, Col(0x9a8a78).shade(lk)) }
            } else if sp.arg == 9 {
                // grinding holes worn into a low shelf of bedrock
                let sd = 1 - dark * 0.4
                c.poly(Col(0x8a7a66).shade(sd), [x - 40, GY + 1, x - 34, GY - 6, x + 30, GY - 7, x + 42, GY + 1])
                for q in 0..<5 { c.ell(x - 26 + Double(q) * 12, GY - 5.6, 3.2, 1.1, Col(0x3a3028).shade(sd)); c.ell(x - 26 + Double(q) * 12, GY - 6.2, 3.2, 0.5, Col(0xa89880).shade(sd)) }
                c.ell(x + 34, GY - 1, 3, 2, Col(0x6a5a4a).shade(sd))
                label = true
                top = 26
                // grinding holes: a mano stone left in one, rainwater standing in another, a lizard sunning on the shelf
                c.ell(x - 4, GY - 4, 1.4, 0.8, Col(0x9a8a78).shade(sd)); c.ell(x + 8, GY - 3.6, 1.8, 0.5, Col(0x6a8aa8, 0.6))
                c.seg(x + 18, GY - 5, x + 22, GY - 5.4, 0.7, Col(0x8a7a5a).shade(sd)); c.circ(x + 22.4, GY - 5.6, 0.45, Col(0x8a7a5a).shade(sd)); c.seg(x + 18, GY - 5, x + 15.6, GY - 4.6, 0.3, Col(0x8a7a5a).shade(sd))
            } else if sp.arg == 8 {
                // the arrastre: a ring of flat paving stones, the drag stone, the post in the middle
                let sd = 1 - dark * 0.4
                c.ell(x, GY - 1, 26, 4, Col(0x8a7a66).shade(sd)); c.ell(x, GY - 1.4, 22, 3.2, Col(0x9a8a74).shade(sd))
                for q in 0..<9 { c.ell(x - 20 + Double(q) * 5, GY - 1.2 + sin(Double(q)) * 0.6, 2.2, 1, Col(0x7a6a58).shade(sd)) }
                c.R(x - 0.8, GY - 14, 1.6, 13, Col(0x5a4a3a).shade(sd))
                c.ell(x + 12, GY - 4, 6, 3.6, Col(0x6a5e52).shade(sd))
                c.seg(x, GY - 12, x + 12, GY - 6, 0.6, Col(0x5a4a3a).shade(sd))
                label = true
                top = 26
                // the arrastre: rust on the old drag chain, the ore pile beside it, a mule's worn track round the ring, a sign
                c.ellStroke(x, GY - 1, 22, 3, 0.6, Col(0x8a6a48, 0.4))
                for q in 0..<6 { c.circ(x + 6 + Double(q) * 1.2, GY - 3.6 + sin(Double(q)) * 0.3, 0.5, Col(0x7a3a22).shade(sd)) }
                for q in 0..<6 { c.ell(x + 30 + hashN(Double(q) + 4700) * 8, GY - 1 - hashN(Double(q) + 4701) * 3, 1.6, 1, Col(0x8a6a5a).shade(sd)) }
                c.R(x - 34, GY - 10, 0.8, 10, wood.shade(sd)); c.RR(x - 40, GY - 16, 13, 6, 0.6, Col(0x5a3e2a).shade(sd)); g.text("ARRASTRE", x - 33.5, GY - 13, 1.5, CREAM, bold: true)
            } else if sp.arg == 10 {
                // the cave: a dark mouth in the rock, water dripping from its roof into a still green pool
                let sd = 1 - dark * 0.4
                c.poly(Col(0x5a4238).shade(sd), [x - 50, GY + 1, x - 40, GY - 34, x - 10, GY - 46, x + 26, GY - 40, x + 48, GY - 20, x + 52, GY + 1])
                c.arch(x - 20, GY - 24, 40, 25, Col(0x120c08))
                c.ell(x, GY - 1, 16, 2.4, Col(0x2e5a4a).shade(sd)); c.ell(x, GY - 1.4, 12, 1.2, Col(0x5a8a7a).shade(sd))
                let dp = (NOW * 0.9).truncatingRemainder(dividingBy: 1)
                for q in 0..<3 { c.circ(x - 6 + Double(q) * 6, GY - 22 + dp * 20, 0.5, Col(0xbfe0f0, 0.8)) }
                c.ellStroke(x - 6, GY - 1.2, 2 + dp * 4, 0.5 + dp, 0.3, Col(0xbfe0f0, 1 - dp))
                for q in 0..<5 { c.seg(x - 40 + Double(q) * 4, GY - 8 - Double(q % 2) * 4, x - 38 + Double(q) * 4, GY - 2, 0.5, Col(0x4a7a3a).shade(sd)) }
                label = true
                top = 52
                // the cave: maidenhair fern on the wet rock, rings spreading on the pool where the drips land, a bat leaving at dusk
                for q in 0..<8 { c.seg(x - 8 + Double(q) * 2, GY - 24, x - 9 + Double(q) * 2, GY - 21 + Double(q % 2), 0.3, Col(0x5a9a4a).shade(sd)) }
                c.ellStroke(x, GY - 1, 2 + dp * 6, 0.6 + dp * 1.2, 0.3, Col(0xffffff, 0.5 * (1 - dp)))
                if dark > 0.3 && dark < 0.8 { let bp = (NOW * 0.5).truncatingRemainder(dividingBy: 1); let bx = x + bp * 60, by = GY - 20 - bp * 30, fl = sin(NOW * 18) * 1.2; c.poly(INK, [bx - 2.4, by - fl, bx - 1, by + 0.4, bx, by - 0.3, bx + 1, by + 0.4, bx + 2.4, by - fl, bx, by + 0.8]) }
            } else if sp.arg == 5 {
                // the Potty Garden by the Gold Eye: a long row of old toilets along a gravel berm, every bowl planted
                // with silk flowers, and one of them wearing a plunger
                let sd = 1 - dark * 0.4
                c.poly(Col(0xb89a74).shade(sd), [x - 76, GY + 1, x - 70, GY - 5, x + 70, GY - 6, x + 78, GY + 1])
                for k in 0..<9 { let d = Double(k) + 510; c.ell(x - 70 + hashN(d) * 140, GY - 2 - hashN(d + 1) * 3, 1.2, 0.8, Col(0x8a7a66).shade(sd)) }
                let blooms: [Col] = [Col(0xd9412e), Col(0xf2c14e), Col(0xe86aa8), Col(0x9a5ad0), Col(0xf4f4f0), Col(0x3a6ea5), Col(0xe8782e)]
                for k in 0..<30 {
                    let tx = x - 67 + Double(k) * 4.6
                    let by = GY - 5.4
                    let por = (hashN(Double(k) + 520) < 0.2 ? Col(0xe8dcc0) : Col(0xf4f4f2)).shade(sd)
                    c.RR(tx - 1.3, by - 7, 2.6, 3.4, 0.5, por)
                    c.poly(por, [tx - 2, by - 3.8, tx + 2, by - 3.8, tx + 1.2, by - 1.4, tx + 0.6, by, tx - 0.6, by, tx - 1.2, by - 1.4])
                    c.R(tx - 2.1, by - 4.2, 4.2, 0.6, por.shade(0.88))
                    for q in 0..<3 {
                        let fx = tx - 1.2 + Double(q) * 1.2, fy = by - 5.4 - hashN(Double(k * 3 + q) + 530) * 2.4
                        c.seg(fx, by - 4, fx, fy, 0.25, Col(0x4a7a3a).shade(sd))
                        c.circ(fx, fy, 0.75, blooms[Int(hashN(Double(k * 3 + q) + 540) * 7) % 7].shade(sd))
                    }
                    if k == 17 { c.R(tx + 1.6, by - 12, 0.4, 6, Col(0x8a6a44).shade(sd)); c.ell(tx + 1.8, by - 12, 1.2, 0.8, Col(0xb5281e).shade(sd)) }
                }
                c.R(x + 72, GY - 14, 0.8, 14, wood); c.RR(x + 64, GY - 21, 18, 7, 1, Col(0xe8dcc4).shade(sd))
                g.text("POTTY GARDEN", x + 73, GY - 17.5, 2.2, Col(0x3a2a1e), bold: true)
                label = false
                top = 30
                // the Potty Garden: a hand-painted welcome sign, a toilet-paper roll flag, a visitors' guest book in a mailbox, a pink flamingo among the bowls
                c.R(x - 78, GY - 12, 0.8, 12, wood.shade(sd)); c.RR(x - 86, GY - 19, 17, 8, 0.6, Col(0xf2e8c8).shade(sd)); g.text("POTTY", x - 77.5, GY - 16.6, 1.8, Col(0x2e5a9a), bold: true); g.text("GARDEN", x - 77.5, GY - 14, 1.6, Col(0xc8281e), bold: true)
                c.R(x + 72, GY - 14, 0.5, 14, Col(0x8a8f96)); c.R(x + 72.5, GY - 14, 4 + sin(NOW * 3) * 0.5, 3, Col(0xf8f8f4)); c.R(x + 76, GY - 14, 0.6, 3, Col(0xe8e8e4))
                c.R(x + 64, GY - 8, 0.8, 8, wood.shade(sd)); c.RR(x + 62, GY - 11, 5, 3, 1.4, Col(0x3a3a3e).shade(sd))
                c.seg(x + 20, GY, x + 20, GY - 4, 0.25, INK); c.ell(x + 20, GY - 5, 1.8, 1.1, Col(0xf28aa8).shade(sd)); c.curve(x + 21.2, GY - 5.4, x + 22, GY - 8, x + 21, GY - 8.6, 0.5, Col(0xf28aa8).shade(sd))
            } else if sp.arg == 2 {
                // Tyson's Well: a horse trough and hand pump marking the old well, a wagon-wheel bench, the plaque's own little roof
                let lk = 1 - dark * 0.4
                c.RR(x + 14, GY - 4, 12, 4, 0.5, Col(0x6a4a2e).shade(lk)); c.R(x + 15, GY - 3.4, 10, 0.8, Col(0x5a7a8a, 0.8))
                c.R(x + 28, GY - 9, 1.2, 9, Col(0x3a3a3e)); c.seg(x + 28.6, GY - 9, x + 32, GY - 11 + sin(NOW * 0.5) * 0.5, 0.6, Col(0x3a3a3e)); c.seg(x + 28, GY - 7, x + 26, GY - 6, 0.5, Col(0x3a3a3e))
                c.ellStroke(x - 20, GY - 3, 3, 3, 0.5, Col(0x5a3e28).shade(lk)); c.R(x - 24, GY - 4, 8, 1, wood.shade(lk))
                c.poly(Col(0x6a4a2e).shade(lk), [x - 9, GY - 13, x, GY - 16, x + 9, GY - 13])
                // Tyson's Well: the 1864 stage stop, marked by a plaque on a stone base
                doorway(x - 8, GY - 12, 16, 12, Col(0xa89880))
                for j in 0..<10 { let d = Double(j); c.ell(x - 6 + hashN(d + 140) * 12, GY - 2 - hashN(d + 141) * 9, 1.8, 1.2, Col(0x8a7a64)) }
                c.RR(x - 6, GY - 20, 12, 9, 1, Col(0x6a4a2a))
                c.RR(x - 5, GY - 19, 10, 7, 0.6, Col(0x9a7a3a))
                g.text("1864", x, GY - 15.4, 3, CREAM, bold: true)
                c.seg(x + 16, GY, x + 16, GY - 18, 0.9, wood); c.seg(x + 26, GY, x + 26, GY - 18, 0.9, wood)
                c.R(x + 14, GY - 19, 14, 1.4, wood); doorway(x + 18, GY - 12, 6, 12, Col(0x6a6a6a))
                top = 34
            } else {
                // the old Ehrenberg pioneer cemetery: a wooden arch, rock-covered graves, a few crosses
                // behind it: a mesquite for shade, the river glinting through the tamarisk, and the BLM sign with the date of the town
                let ek = 1 - dark * 0.4
                mesquite(x + 52, GY + 1, 4711, 0.9)
                for q in 0..<5 { if sin(NOW * 1.5 + Double(q) * 1.7) > 0.4 { c.R(x - 70 + Double(q) * 9, GY - 3, 4, 0.4, Col(0xffffff, 0.5)) } }
                c.R(x - 46, GY - 12, 0.8, 12, wood.shade(ek)); c.RR(x - 54, GY - 19, 17, 8, 0.6, Col(0x5a3e2a).shade(ek)); g.text("EHRENBERG", x - 45.5, GY - 16.6, 1.6, CREAM, bold: true); g.text("FOUNDED 1863", x - 45.5, GY - 14.2, 1.3, Col(0xf2c14e), bold: true)
                c.seg(x - 24, GY, x - 24, GY - 26, 1.2, wood); c.seg(x + 24, GY, x + 24, GY - 26, 1.2, wood)
                c.R(x - 26, GY - 28, 52, 3, wood)
                g.text("PIONEER CEMETERY", x, GY - 32, 3.6, CREAM, bold: true)
                for j in 0..<5 {
                    let gx = x - 18 + Double(j) * 9
                    c.ell(gx, GY - 0.5, 3.6, 1.6, Col(0xb8a088))
                    c.R(gx - 0.4, GY - 7, 0.8, 6, Col(0xd8d0c0)); c.R(gx - 2, GY - 5.4, 4, 0.8, Col(0xd8d0c0))
                }
                label = false
                top = 40
            }
        case .hike where sp.arg == 2:
            // a sagging stretch of cable, and a sign nobody should need
            c.R(x - 14, GY - 6, 1, 7, Col(0x7a6a5a)); c.R(x + 14, GY - 6, 1, 7, Col(0x7a6a5a))
            c.curve(x - 14, GY - 4.6, x, GY + 1, x + 14, GY - 4.6, 0.6, Col(0x8a8a88))
            c.R(x + 18, GY - 12, 1, 12, Col(0x5a4030))
            c.RR(x + 12, GY - 19, 14, 8, 1, Col(0xf4f1ea))
            g.text("KEEP OUT", x + 19, GY - 15, 2.4, REDC, bold: true)
            label = false
            top = 30
            // the fenced-off edge: a second KEEP OUT down the line, a cholla right where you'd step, a lizard on the post
            c.R(x - 40, GY - 10, 0.8, 10, Col(0x5a4030)); c.RR(x - 45, GY - 16, 11, 6, 0.6, Col(0xf4f1ea)); g.text("CLIFF", x - 39.5, GY - 13, 2, REDC, bold: true)
            cholla(x + 30, GY + 1, 0.7, 41)
            c.seg(x - 14.4, GY - 6, x - 14.6, GY - 9, 0.5, Col(0x8a7a5a)); c.circ(x - 14.5, GY - 9.4, 0.45, Col(0x8a7a5a))
        case .hike where sp.arg == 1:
            // the giant: 171 feet from head to toe, far longer than the screen is wide, scraped into dark desert pavement.
            // it lies in front of the trail, behind a cable fence that runs the whole length
            let pave = Col(0x7a5c46).shade(1 - dark * 0.5), line = Col(0xe2d0ac).shade(1 - dark * 0.5)
            let berm = Col(0x5a4232).shade(1 - dark * 0.5)
            let depth = H - GY
            let cy = GY + depth * 0.56
            let reachY = depth * 0.36
            c.R(x - 380, GY + 3, 980, depth, pave)
            // desert pavement: a tight carpet of dark varnished stones. The figures are where the stones were raked away
            for q in 0..<420 {
                let d = Double(q)
                let rr = 0.4 + hashN(d + 5002) * hashN(d + 5003) * 1.3
                let rx = x - 378 + hashN(d + 5000) * 976
                let ry = GY + 4 + hashN(d + 5001) * (depth - 5)
                let rc = (q % 3 == 0 ? Col(0x4e3a30) : (q % 3 == 1 ? Col(0x66483a) : Col(0x5a4a44))).shade(1 - dark * 0.45)
                c.ell(rx, ry, rr * 1.25, rr * 0.8, rc)
                if rr > 0.8 { c.ell(rx - rr * 0.25, ry - rr * 0.25, rr * 0.7, rr * 0.3, rc.shade(1.3)) }
            }
            c.roundCaps(true)
            for pass in 0..<2 {
                let col = pass == 0 ? berm : line
                let o = pass == 0 ? 1.0 : 0.0
                let wide = pass == 0 ? 2.0 : 0.0
                // head, body, arms flung wide, legs apart, feet turned out
                c.ell(x - 300, cy + o, 13 + wide * 0.4, 5.4 + wide * 0.3, col)
                c.seg(x - 286, cy + o, x - 60, cy + o, 6 + wide, col)
                c.seg(x - 244, cy + o, x - 226, cy - reachY + o, 3.2 + wide, col)
                c.seg(x - 244, cy + o, x - 222, cy + reachY + o, 3.2 + wide, col)
                c.seg(x - 226, cy - reachY + o, x - 204, cy - reachY - 1 + o, 2.6 + wide, col)
                c.seg(x - 222, cy + reachY + o, x - 200, cy + reachY + 1 + o, 2.6 + wide, col)
                c.seg(x - 60, cy + o, x + 110, cy - reachY * 0.6 + o, 4.4 + wide, col)
                c.seg(x - 60, cy + o, x + 110, cy + reachY * 0.6 + o, 4.4 + wide, col)
                c.seg(x + 110, cy - reachY * 0.6 + o, x + 126, cy - reachY * 0.9 + o, 3 + wide, col)
                c.seg(x + 110, cy + reachY * 0.6 + o, x + 126, cy + reachY * 0.9 + o, 3 + wide, col)
                // the four-legged animal, and the spiral, farther along the fence
                c.seg(x + 300, cy + o, x + 420, cy + o, 5 + wide, col)
                c.seg(x + 420, cy + o, x + 446, cy - reachY * 0.5 + o, 3.4 + wide, col)
                c.seg(x + 300, cy + o, x + 276, cy + reachY * 0.4 + o, 2.2 + wide, col)
                for q in 0..<4 {
                    let lx = x + 316 + Double(q) * 30
                    c.seg(lx, cy + o, lx + (q < 2 ? -5.0 : 5.0), cy + (q % 2 == 0 ? -reachY * 0.8 : reachY * 0.8) + o, 2.6 + wide, col)
                }
                c.arcStroke(x + 520, cy + o, 9, 0, PI * 1.6, 2 + wide * 0.6, col)
                c.arcStroke(x + 520, cy + o, 4.4, PI, PI * 2.6, 1.8 + wide * 0.6, col)
            }
            c.roundCaps(false)
            // the fence: posts and two cables between the trail and the figures
            var fx = x - 380.0
            while fx <= x + 600 { c.R(fx, GY - 5, 1, 8, Col(0x7a6a5a).shade(1 - dark * 0.4)); fx += 20 }
            c.R(x - 380, GY - 3.6, 981, 0.6, Col(0x8a8a88)); c.R(x - 380, GY - 0.6, 981, 0.6, Col(0x8a8a88))
            let ny = GY + (H - GY) * 0.97
            fx = x - 380
            while fx <= x + 600 { c.R(fx, ny - 9, 1.4, 11, Col(0x6a5a4a).shade(1 - dark * 0.4)); fx += 26 }
            c.R(x - 380, ny - 7, 981, 0.7, Col(0x9a9a98)); c.R(x - 380, ny - 3, 981, 0.7, Col(0x9a9a98))
            c.RR(x - 18, GY - 26, 36, 12, 1.4, Col(0x5a3a22).shade(1 - dark * 0.4))
            c.R(x - 1, GY - 14, 2, 14, Col(0x5a4030))
            // an interpretive panel with the giant drawn whole, since from the fence you only ever see a piece of him
            let bx = x + 62.0
            c.R(bx - 15, GY - 12, 1.4, 12, Col(0x5a4030)); c.R(bx + 13.6, GY - 12, 1.4, 12, Col(0x5a4030))
            c.RR(bx - 22, GY - 38, 44, 27, 1.6, Col(0x5a3a22).shade(1 - dark * 0.4))
            c.RR(bx - 20.4, GY - 36.4, 40.8, 18.4, 1, Col(0x7a5c46).shade(1 - dark * 0.3))
            let ch = Col(0xeedcb8)
            c.roundCaps(true)
            c.circ(bx - 14, GY - 27, 1.8, ch); c.seg(bx - 12, GY - 27, bx + 2, GY - 27, 1.3, ch)
            c.seg(bx - 9, GY - 27, bx - 8, GY - 33, 0.8, ch); c.seg(bx - 9, GY - 27, bx - 8, GY - 21, 0.8, ch)
            c.seg(bx - 8, GY - 33, bx - 5.4, GY - 33.4, 0.7, ch); c.seg(bx - 8, GY - 21, bx - 5.4, GY - 20.6, 0.7, ch)
            c.seg(bx + 2, GY - 27, bx + 15, GY - 31, 1, ch); c.seg(bx + 2, GY - 27, bx + 15, GY - 23, 1, ch)
            c.seg(bx + 15, GY - 31, bx + 16.6, GY - 32.6, 0.7, ch); c.seg(bx + 15, GY - 23, bx + 16.6, GY - 21.4, 0.7, ch)
            c.roundCaps(false)
            c.circ(bx - 3, GY - 30.6, 0.5, Col(0xd9412e))
            g.text("you are here", bx + 4, GY - 33.6, 1.7, Col(0xf2e8c8))
            g.text("THE GIANT · 171 FEET · 450–2,000 YEARS OLD", bx, GY - 14.6, 1.7, Col(0xf2e8c8), bold: true)
            g.text("BLYTHE INTAGLIOS", x, GY - 22.4, 3, Col(0xf2e8c8), bold: true)
            g.text("PLEASE STAY OUTSIDE", x, GY - 17.6, 2.4, Col(0xf2e8c8, 0.85))
            label = false
            top = 36
            // the giant: a photographer on the viewing step, a dust devil far out on the pavement, a raven walking the cable
            if g.phase == .play && dark < 0.5 { person(x + 40, GY + 2, 960, -1, 0, false); c.RR(x + 35, GY - 12, 2.6, 1.8, 0.3, Col(0x2a2a2e)) }
            if dark < 0.4 { let rx = x + 120 + sin(NOW * 0.2) * 40; c.ell(rx, GY - 4.4, 1.6, 1, INK); c.circ(rx + 1.4, GY - 5.2, 0.7, INK); c.seg(rx + 2, GY - 5, rx + 3.2, GY - 4.8, 0.4, INK) }
        case .bar:
            // the Desert Bar: a hand-built steel church, a long bar under shade, solar panels, a little stage
            let steel = Col(0xb8bcc0).shade(1 - dark * 0.5)
            c.R(x - 70, GY - 30, 34, 30, steel)
            c.poly(steel.shade(0.9), [x - 74, GY - 30, x - 53, GY - 48, x - 32, GY - 30])
            c.R(x - 54, GY - 62, 2, 16, steel); c.R(x - 58, GY - 58, 10, 2, steel)
            c.arch(x - 59, GY - 18, 10, 18, Col(0x2a2a2e))
            c.R(x - 20, GY - 26, 70, 2.4, Col(0x8a6a44).shade(1 - dark * 0.4))
            for k in 0..<5 { c.R(x - 18 + Double(k) * 17, GY - 24, 1.2, 24, Col(0x6a4a2e)) }
            c.R(x - 16, GY - 10, 62, 10, Col(0x6a4a2e).shade(1 - dark * 0.4))
            for k in 0..<4 { c.poly(Col(0x24324a), [x - 14 + Double(k) * 16, GY - 27, x - 2 + Double(k) * 16, GY - 27, x + Double(k) * 16, GY - 32, x - 12 + Double(k) * 16, GY - 32]) }
            c.R(x + 58, GY - 6, 30, 6, Col(0x5a4030)); c.R(x + 58, GY - 26, 30, 2, Col(0x5a4030))
            // the church is welded plate: seams, rivets, a rusted patina creeping up, a round window, a bell
            let rust = Col(0x8a4a2a)
            for k in 0..<5 { c.R(x - 70 + Double(k) * 8.5, GY - 30, 0.3, 30, steel.shade(0.8)) }
            for k in 0..<4 { c.R(x - 70, GY - 30 + Double(k) * 8, 34, 0.3, steel.shade(0.82)) }
            for k in 0..<7 { c.R(x - 69 + hashN(Double(k) + 8700) * 32, GY - 3 - hashN(Double(k) + 8710) * 10, 1 + hashN(Double(k) + 8720) * 2, 3 + hashN(Double(k) + 8710) * 10, rust.alpha(0.35)) }
            c.circ(x - 53, GY - 36, 3, Col(0x2a2a2e)); c.circ(x - 53, GY - 36, 2.3, Col(0x6aa0c8).shade(1 - dark * 0.3)); c.seg(x - 55.3, GY - 36, x - 50.7, GY - 36, 0.3, Col(0x2a2a2e)); c.seg(x - 53, GY - 38.3, x - 53, GY - 33.7, 0.3, Col(0x2a2a2e))
            c.R(x - 54, GY - 47, 2, 2.4, Col(0x2a2a2e)); c.dome(x - 53, GY - 43.4, 1.6, Col(0xb8924a))
            c.seg(x - 74, GY - 30, x - 53, GY - 48, 0.5, steel.shade(1.15))
            // the bar itself: corrugated shade, a back shelf of bottles, stools, a cooler, strings of lights
            for k in 0..<17 { c.R(x - 20 + Double(k) * 4.2, GY - 26, 0.4, 2.4, Col(0x6a5238)) }
            c.R(x - 14, GY - 20, 58, 0.6, Col(0x8a6238)); for k in 0..<14 { c.RR(x - 12 + Double(k) * 4, GY - 23.6, 1.3, 3.6, 0.4, [Col(0x4a9a6a), Col(0xd8a850), Col(0xb86a4a), Col(0x6a90d0)][k % 4].shade(1 - dark * 0.3)) }
            c.R(x - 17, GY - 11, 64, 1.4, Col(0xb8742e).shade(1 - dark * 0.4))
            for k in 0..<6 { c.R(x - 12 + Double(k) * 10.4 - 0.3, GY - 5, 0.6, 5, Col(0x8a8f96)); c.ell(x - 12 + Double(k) * 10.4, GY - 5.4, 2.2, 0.8, Col(0x5a3a22)) }
            c.RR(x + 34, GY - 8, 9, 8, 0.8, Col(0xc8281e).shade(1 - dark * 0.4)); c.R(x + 34, GY - 8.6, 9, 1, Col(0xf4f4f0).shade(1 - dark * 0.4))
            for k in 0..<16 {
                let t = Double(k) / 15
                c.circ(x - 20 + t * 70, GY - 24.6 + sin(t * PI * 4) * 1.2, 0.6, [Col(0xffd68a), Col(0xff8a6a), Col(0x8ad0ff)][k % 3])
            }
            // the stage: a tin back wall, two amps, a drum; and out front, the hand-lettered rules
            c.R(x + 58, GY - 24, 30, 18, Col(0x9aa0a4).shade(1 - dark * 0.5)); for k in 0..<10 { c.R(x + 59 + Double(k) * 3, GY - 24, 0.4, 18, Col(0x7a8084).shade(1 - dark * 0.5)) }
            c.RR(x + 60, GY - 13, 6, 7, 0.6, Col(0x1c1a1a)); c.circ(x + 63, GY - 9.6, 2, Col(0x3a3a3e)); c.RR(x + 81, GY - 13, 6, 7, 0.6, Col(0x1c1a1a)); c.circ(x + 84, GY - 9.6, 2, Col(0x3a3a3e))
            c.RR(x - 96, GY - 22, 20, 12, 1, Col(0xf2e8c8).shade(1 - dark * 0.4)); c.R(x - 87, GY - 10, 1.4, 10, Col(0x6a4a2e))
            g.text("NO CELL", x - 86, GY - 19, 2.4, REDC, bold: true); g.text("NO CARDS", x - 86, GY - 16, 2.4, REDC, bold: true); g.text("NO WORRIES", x - 86, GY - 13, 2.2, INK, bold: true)
            // the wreck that's been parked out front for forty years, and the cooling tower
            c.poly(rust.shade(1 - dark * 0.4), [x + 98, GY - 1, x + 98, GY - 7, x + 104, GY - 8, x + 107, GY - 13, x + 118, GY - 13, x + 121, GY - 8, x + 128, GY - 7, x + 128, GY - 1])
            c.RR(x + 108.6, GY - 12, 8, 3.6, 0.5, Col(0x2a2420)); c.ell(x + 104, GY - 0.6, 2.6, 1, Col(0x2a2420)); c.ell(x + 122, GY - 0.6, 2.6, 1, Col(0x2a2420))
            for k in 0..<4 { c.R(x - 28 + Double(k) * 0.9, GY - 44, 0.5, 44, steel.shade(0.9)) }
            c.poly(steel.shade(0.95), [x - 31, GY - 44, x - 22, GY - 44, x - 24, GY - 50, x - 29, GY - 50])
            if g.barOpen && g.phase == .play {
                person(x + 66, GY - 6, 920, 1, 0, false); person(x + 80, GY - 6, 921, -1, 0, false)
                for k in 0..<3 { let t = (NOW * 0.6 + Double(k) / 3).truncatingRemainder(dividingBy: 1); g.text("♪", x + 72 + sin(t * 6) * 6, GY - 30 - t * 20, 4.4, CREAM.alpha(1 - t)) }
                for k in 0..<6 { person(x - 10 + Double(k) * 11, GY + 3, 930 + k, k % 2 == 0 ? 1 : -1, 0, false) }
            } else {
                c.RR(x + 4, GY - 20, 22, 8, 1, Col(0xf4f1ea)); g.text("CLOSED", x + 15, GY - 16, 2.8, REDC, bold: true)
            }
            g.text("THE DESERT BAR", x + 10, GY - 40, 5, GOLD, bold: true)
            label = false
            top = 66
            // the Desert Bar: generators humming behind the bar, the parking lot full of side-by-sides with whip flags, the bell rope swinging, a dog asleep under a stool
            c.RR(x + 46, GY - 7, 6, 5, 0.6, Col(0xc8281e).shade(1 - dark * 0.4)); for q in 0..<2 { let p = (NOW * 1.2 + Double(q) / 2).truncatingRemainder(dividingBy: 1); c.circ(x + 50 + p * 4, GY - 8 - p * 5, 0.6 + p, Col(0xcccccc, 0.4 * (1 - p))) }
            c.seg(x - 53, GY - 43, x - 53 + sin(NOW * 2) * 0.6, GY - 36, 0.25, Col(0xd8c8a0))
            if g.barOpen && g.phase == .play { dog(x + 6, GY + 4, 1, 0, false) }
            for q in 0..<2 { c.seg(x + 136 + Double(q) * 14, GY - 4, x + 135 + Double(q) * 14, GY - 26, 0.3, Col(0x8a8a88)); c.poly(Col(0xff6a2a), [x + 135 + Double(q) * 14, GY - 26, x + 131 + Double(q) * 14, GY - 24.6, x + 135 + Double(q) * 14, GY - 23.4]) }
        case .hike where sp.arg >= 10:
            // a brown BLM trailhead sign, a register box, and the trail heading up the slope
            let post = Col(0x5a4030).shade(1 - dark * 0.4)
            c.poly(Col(0xa88a6a).shade(1 - dark * 0.4), [x + 8, GY, x + 40, GY - 14, x + 70, GY - 22, x + 76, GY - 20, x + 46, GY - 10, x + 16, GY + 1])
            c.R(x - 18, GY - 26, 2, 26, post); c.R(x + 16, GY - 26, 2, 26, post)
            c.RR(x - 24, GY - 40, 48, 15, 1.5, Col(0x5a3a22).shade(1 - dark * 0.4))
            g.text(sp.arg == 10 ? "DOME ROCK TRAIL" : "RIDGELINE TRAIL", x, GY - 35, 3.4, Col(0xf2e8c8), bold: true)
            g.text(sp.arg == 10 ? "FOOT TRAFFIC ONLY · 1.4 MI" : "JEEPS · ATVs · HIKERS · 3 MI", x, GY - 29.6, 2.4, Col(0xf2e8c8, 0.85))
            c.R(x + 26, GY - 12, 1.4, 12, post); c.RR(x + 22, GY - 18, 10, 7, 1, Col(0x8a8a88))
            for q in 0..<3 { let d = Double(q); c.ell(x - 30 + d * 3, GY - 1.4 - d * 2.6, 3 - d * 0.6, 1.4, Col(0x6a5a4e).shade(1 - dark * 0.4)) }
            label = false
            top = 48
            // Dome Rock and Ridgeline trailheads: a trail register with a pen on a string, a rock cairn, a dog bowl someone keeps filled, a hiker heading up
            c.seg(x + 30, GY - 14, x + 31, GY - 8, 0.2, Col(0x3a3a3e)); c.R(x + 30.4, GY - 8, 0.4, 2, Col(0x2e5a9a))
            c.ell(x + 40, GY + 0.6, 2, 0.7, Col(0x3a6ea5)); c.ell(x + 40, GY + 0.3, 1.4, 0.4, Col(0x8ab4e8))
            if g.phase == .play && dark < 0.5 { let hx = x + 54 + (NOW * 3).truncatingRemainder(dividingBy: 30); person(hx, GY - (hx - x - 54) * 0.4, 965, 1, NOW * 6, true) }
        case .hike:
            // a brown refuge trailhead sign and a sign-in box
            let post = Col(0x5a4030).shade(1 - dark * 0.4)
            c.R(x - 16, GY - 24, 2, 24, post); c.R(x + 14, GY - 24, 2, 24, post)
            c.RR(x - 22, GY - 38, 44, 15, 1.5, Col(0x5a3a22).shade(1 - dark * 0.4))
            g.text("PALM CANYON", x, GY - 33, 3.6, Col(0xf2e8c8), bold: true)
            g.text("TRAIL · 0.5 MI", x, GY - 27.6, 2.8, Col(0xf2e8c8, 0.85))
            c.R(x + 30, GY - 12, 1.4, 12, post); c.RR(x + 26, GY - 18, 10, 7, 1, Col(0x8a8a88))
            label = false
            top = 46
            // Palm Canyon trailhead: a water warning sign, a bighorn crossing sign, gravel parking curbs, a hiker sitting on the tailgate lacing boots
            let tsd = 1 - dark * 0.4
            c.R(x - 36, GY - 12, 0.8, 12, post); c.RR(x - 42, GY - 19, 13, 7, 0.6, Col(0xf2c14e).shade(tsd)); g.text("CARRY", x - 35.5, GY - 16.6, 1.6, INK, bold: true); g.text("WATER", x - 35.5, GY - 14.4, 1.6, INK, bold: true)
            c.R(x + 46, GY - 12, 0.8, 12, post); c.poly(Col(0xf2c14e).shade(tsd), [x + 46.4, GY - 20, x + 51, GY - 15.4, x + 46.4, GY - 10.8, x + 41.8, GY - 15.4]); bighorn(x + 46.4, GY - 16, 3, true)
            for q in 0..<4 { c.R(x - 60 + Double(q) * 9, GY - 0.6, 6, 1.2, Col(0xc8c0b0).shade(tsd)) }
        case .camelkiss:
            // Camelpalooza: live camels in town for the week, and one who gives kisses for the camera
            let on = g.phase == .play && g.on(EV_CAMEL)
            let sh = 1 - dark * 0.45
            c.R(x - 40, GY - 34, 1.4, 34, wood); c.R(x + 38.6, GY - 34, 1.4, 34, wood)
            c.RR(x - 44, GY - 44, 88, 12, 2, Col(0x7a2e5a).shade(1 - dark * 0.3))
            g.text("CAMELPALOOZA", x, GY - 38, 5.4, GOLD, bold: true)
            for q in 0..<11 { c.poly([Col(0xd9412e), Col(0xf2c14e), Col(0x3f8f8a)][q % 3].shade(sh), [x - 40 + Double(q) * 7.3, GY - 32, x - 34 + Double(q) * 7.3, GY - 32, x - 37 + Double(q) * 7.3, GY - 28]) }
            if on {
                c.RR(x - 24, GY - 30, 48, 7, 1.5, Col(0xf4f1ea).shade(1 - dark * 0.3)); g.text("KISS A CAMEL · 3 COINS", x, GY - 26.4, 2.8, Col(0x7a2e5a), bold: true)
                // the kissing camel: saddle blanket, halter, head stretched out and lips pushed forward
                grazer(x - 44, GY + 1, 1.05, 1, true)
                let kx = x + 2.0, lean = g.kissT > 0 ? 3.0 : sin(NOW * 1.2) * 1.2
                let coat = Col(0xa88458).shade(sh), dk = Col(0x7a5c3a).shade(sh)
                c.roundCaps(true)
                for lx in [-8.0, -4.0, 5.0, 9.0] { c.seg(kx + lx, GY - 14, kx + lx, GY - 6, 2.3, coat.shade(lx < 0 ? 0.84 : 1)); c.seg(kx + lx, GY - 6, kx + lx, GY, 1.6, coat.shade(0.9)); c.R(kx + lx - 0.9, GY - 0.6, 1.8, 1, Col(0x1c1612)) }
                c.ell(kx, GY - 18, 10, 5, coat); c.ell(kx - 1, GY - 23, 4.6, 3.2, coat)
                c.RR(kx - 6, GY - 24, 10, 7, 1.4, Col(0xb5452f).shade(sh)); for q in 0..<4 { c.R(kx - 5 + Double(q) * 2.4, GY - 24, 1, 7, Col(0xf2c14e).shade(sh)) }
                c.seg(kx - 10, GY - 18, kx - 12, GY - 12, 0.9, dk)
                let hx = kx + 16 + lean, hy = GY - 27.0
                c.curve(kx + 8, GY - 20, kx + 13, GY - 30, hx, hy, 2.8, coat)
                c.seg(hx, hy, hx + 4, hy + 1, 2.6, coat); c.ell(hx + 5.2, hy + 1.6, 1.6, 1.3, dk.shade(1.2))
                c.ell(hx + 6.4, hy + 2, 1, 0.8, Col(0xd88a8a).shade(sh))
                c.poly(coat.shade(0.84), [hx - 0.8, hy - 1, hx - 0.4, hy - 3.4, hx + 0.8, hy - 1.2])
                c.circ(hx + 1.6, hy - 0.4, 0.5, INK); c.seg(hx + 0.8, hy - 1.3, hx + 2.6, hy - 1, 0.25, INK)
                c.seg(hx + 3.4, hy - 0.6, hx + 3.6, hy + 2.6, 0.3, Col(0xc8281e)); c.seg(hx + 0.6, hy + 1.6, hx + 3.6, hy + 2.6, 0.3, Col(0xc8281e))
                c.roundCaps(false)
                // the handler, and a photographer framing the shot
                person(x + 34, GY + 1, 771, -1, 0, false)
                c.RR(x + 29.6, GY - 15.4, 3.6, 2.4, 0.4, Col(0x1c1a1a)); c.circ(x + 29.4, GY - 14.2, 0.8, Col(0x6a8aa8))
                person(x - 20, GY + 1, 774, 1, 0, false)
                if g.kissT > 0 {
                    for q in 0..<5 {
                        let u = (NOW * 0.5 + Double(q) / 5).truncatingRemainder(dividingBy: 1)
                        let px0 = hx + 8 + sin(u * 6 + Double(q)) * 3, py0 = hy - u * 18
                        c.circ(px0 - 0.9, py0, 1.1, Col(0xe8486a, 1 - u)); c.circ(px0 + 0.9, py0, 1.1, Col(0xe8486a, 1 - u)); c.poly(Col(0xe8486a, 1 - u), [px0 - 1.9, py0 + 0.4, px0 + 1.9, py0 + 0.4, px0, py0 + 2.8])
                    }
                    c.glow(x + 30, GY - 14, 14, Col(0xffffff, 0.5 * max(0, sin(NOW * 9))), Col(0xffffff, 0))
                }
            } else {
                c.RR(x - 24, GY - 30, 48, 7, 1.5, Col(0xf4f1ea).shade(1 - dark * 0.3)); g.text("LIVE CAMELS · " + EVENTS[EV_CAMEL].when.uppercased(), x, GY - 26.4, 2.8, Col(0x7a2e5a), bold: true)
                c.R(x - 30, GY - 8, 60, 0.6, wood); c.R(x - 30, GY - 4, 60, 0.6, wood); for q in 0..<6 { c.R(x - 30 + Double(q) * 12, GY - 10, 1, 10, wood) }
            }
            label = false
            top = 50
            // Camelpalooza: hay bales round the pen, a water trough, a kid on a parent's shoulders, a camel-shaped balloon bobbing on a string
            for q in 0..<4 { c.RR(x - 70 + Double(q) * 10, GY - 4, 9, 4, 0.6, Col(0xe0c070).shade(sh)); c.R(x - 69 + Double(q) * 10, GY - 2, 7, 0.4, Col(0xb89a50).shade(sh)) }
            c.RR(x + 44, GY - 4, 12, 4, 0.6, Col(0x8a8f96).shade(sh)); c.R(x + 45, GY - 3.4, 10, 0.8, Col(0x5a7a8a, 0.8))
            if on {
                person(x - 56, GY + 2, 775, 1, 0, false); c.circ(x - 55.4, GY - 24, 1.4, Col(0xd8a888)); c.RR(x - 56.6, GY - 23, 2.4, 2.4, 0.6, Col(0xf2c14e))
                let bb = sin(NOW * 1.6) * 1.2; c.seg(x - 53, GY - 20, x - 50 + bb, GY - 36, 0.2, Col(0x6a6a6a)); c.ell(x - 50 + bb, GY - 38.6, 3, 2.2, Col(0xf28a1e)); c.ell(x - 48 + bb, GY - 41, 1.2, 1, Col(0xf28a1e)); c.circ(x - 51 + bb, GY - 40.4, 1.2, Col(0xf28a1e))
            }
        case .solar:
            // Solar Bill RV: a low shop under a roof of panels, more panels racked out front, a service bay with a rig on charge
            let wall = Col(0xf0e6c8)
            facade(x - 40, GY - 24, 80, 24, wall)
            for q in 0..<8 {
                let px = x - 40 + Double(q) * 10
                c.poly(Col(0x1e3a5c).shade(1 - dark * 0.4), [px + 0.6, GY - 25, px + 9.4, GY - 25, px + 8.4, GY - 31, px + 1.6, GY - 31])
                c.seg(px + 5, GY - 25, px + 5, GY - 31, 0.25, Col(0xc8d8e8, 0.7)); c.seg(px + 1, GY - 28, px + 9, GY - 28, 0.25, Col(0xc8d8e8, 0.7))
            }
            // the sign: SOLAR BILL in big blue letters with a rising sun, RV SOLAR under it, on white ribbed siding
            let sw = Col(0xf4f2ec).shade(1 - dark * 0.35)
            c.R(x - 34, GY - 49, 68, 17, sw)
            var sr = x - 33.0
            while sr < x + 34 { c.R(sr, GY - 49, 0.4, 17, sw.shade(0.9)); sr += 2.4 }
            c.arcFill(x - 25, GY - 38, 4.6, PI, PI * 2, Col(0xf08a5a).shade(1 - dark * 0.3))
            for q in 0..<7 { let a = PI + Double(q) / 6 * PI; c.seg(x - 25 + cos(a) * 5.6, GY - 38 + sin(a) * 5.6, x - 25 + cos(a) * 7.6, GY - 38 + sin(a) * 7.6, 0.7, Col(0xf2c418).shade(1 - dark * 0.3)) }
            c.R(x - 31, GY - 38, 13, 0.8, Col(0x2a5aa8).shade(1 - dark * 0.3))
            g.text("SOLAR BILL", x + 6, GY - 42.6, 5.6, Col(0x2a5aa8), bold: true)
            g.text("RV SOLAR", x + 6, GY - 36.4, 2.8, Col(0x1e2a4a), bold: true)
            c.R(x - 20, GY - 34, 0.8, 4, Col(0x6a6a6a)); c.R(x + 20, GY - 34, 0.8, 4, Col(0x6a6a6a))
            pane(x - 34, GY - 18, 16, 10); doorway(x - 12, GY - 18, 10, 18, Col(0x4a3424))
            c.R(x + 6, GY - 20, 30, 20, Col(0x2a2420).shade(1 - dark * 0.2)); c.R(x + 6, GY - 22, 30, 2.4, Col(0x9a9a98).shade(1 - dark * 0.4))
            for q in 0..<4 { c.RR(x + 9 + Double(q) * 6.6, GY - 9, 5.4, 9, 0.6, Col(0x2e4a7a).shade(1 - dark * 0.4)); c.R(x + 10 + Double(q) * 6.6, GY - 8, 3.4, 1, Col(0xf2c418)) }
            for q in 0..<3 {
                let px = x + 50 + Double(q) * 13
                c.seg(px + 8, GY, px + 7.4, GY - 8, 0.6, Col(0x8a8a88))
                c.poly(Col(0x1e3a5c).shade(1 - dark * 0.4), [px - 2, GY, px + 7.4, GY - 10, px + 12, GY - 10, px + 3, GY])
                c.seg(px + 0.5, GY - 2.6, px + 9.6, GY - 7.4, 0.25, Col(0xc8d8e8, 0.7))
            }
            g.text("PANELS · BATTERIES · INVERTERS", x, GY + 6, 2.6, CREAM.alpha(0.8))
            top = 52
            // Solar Bill: a tech on a ladder bolting panels to a rig's roof in the bay, a battery bank on a pallet, cable reels, the sun glinting off the panels
            let ssd = 1 - dark * 0.4
            if g.phase == .play && dark < 0.5 && g.hour() > 8 && g.hour() < 16 { c.seg(x + 38, GY, x + 34, GY - 16, 0.5, Col(0xb8b8b4)); c.seg(x + 41, GY, x + 37, GY - 16, 0.5, Col(0xb8b8b4)); for q in 0..<5 { c.seg(x + 37.2 - Double(q) * 0.8, GY - 3 - Double(q) * 3, x + 40.2 - Double(q) * 0.8, GY - 3 - Double(q) * 3, 0.4, Col(0xb8b8b4)) }; person(x + 34, GY - 14, 980, -1, 0, false) }
            c.R(x + 40, GY - 1.6, 14, 1.6, Col(0x8a6238).shade(ssd)); for q in 0..<4 { c.RR(x + 40.6 + Double(q) * 3.4, GY - 6, 3, 4.4, 0.4, Col(0x2a2a2e).shade(ssd)); c.R(x + 41 + Double(q) * 3.4, GY - 6.6, 0.8, 0.6, Col(0xc8281e)) }
            c.ellStroke(x - 48, GY - 3, 3, 3, 1.4, Col(0x2a2a2e).shade(ssd)); c.ellStroke(x - 48, GY - 3, 1, 1, 0.6, Col(0x8a6238).shade(ssd))
            if dark < 0.3 && sin(NOW * 1.3) > 0.85 { c.R(x - 20, GY - 29, 6, 0.4, Col(0xffffff, 0.9)); c.R(x - 17.2, GY - 31.8, 0.4, 6, Col(0xffffff, 0.9)) }
        case .beerbelly:
            // Beer Belly's Adult Day Care: an open-air bar under shade cloth, a little stage, string lights
            for q in 0..<5 { c.R(x - 52 + Double(q) * 26 - 0.7, GY - 28, 1.4, 28, wood) }
            c.poly(Col(0xd8c8a0).shade(1 - dark * 0.45), [x - 58, GY - 28, x - 50, GY - 34, x + 50, GY - 34, x + 58, GY - 28])
            for q in 0..<12 { c.R(x - 54 + Double(q) * 9, GY - 28, 8, 1.6, (q % 2 == 0 ? Col(0xc8281e) : Col(0xf4f4f0)).shade(1 - dark * 0.4)) }
            c.RR(x - 46, GY - 50, 92, 14, 2, Col(0x3a2414).shade(1 - dark * 0.2))
            g.text("BEER BELLY'S", x, GY - 45.4, 5.4, GOLD, bold: true)
            g.text("ADULT DAY CARE", x, GY - 39.6, 3.4, CREAM, bold: true)
            c.R(x - 30, GY - 36, 0.8, 3, Col(0x6a6a6a)); c.R(x + 30, GY - 36, 0.8, 3, Col(0x6a6a6a))
            c.R(x - 46, GY - 20, 50, 8, Col(0x2a1a14)); for q in 0..<9 { c.RR(x - 44 + Double(q) * 5.4, GY - 19, 2, 5.4, 0.7, [Col(0x8ad0a0), Col(0xd8a850), Col(0xb86a4a)][q % 3]) }
            c.R(x - 48, GY - 10, 54, 2, Col(0xb8742e).shade(1 - dark * 0.3)); c.R(x - 46, GY - 8, 50, 8, Col(0x7a4a2a).shade(1 - dark * 0.3))
            if g.phase == .play && (dark < 0.7 || g.hour() >= 17) {
                for q in 0..<4 {
                    let sx0 = x - 40 + Double(q) * 12
                    c.R(sx0 - 0.4, GY - 5, 0.8, 5, Col(0x8a8f96)); c.ell(sx0, GY - 5.4, 2.6, 0.9, Col(0x8a2e1e))
                    if q != 2 { seated(sx0, GY - 5.8, 700 + q, 0.3) }
                }
                // the stage: one guitar, one amp, a few people dancing in the dust
                c.R(x + 18, GY - 3, 34, 3, Col(0x5a4030).shade(1 - dark * 0.3))
                person(x + 30, GY - 2, 720, -1, 0, false)
                c.seg(x + 26, GY - 13, x + 34, GY - 9, 1.2, Col(0xb8742e)); c.ell(x + 34.6, GY - 8.6, 2.4, 1.8, Col(0xd8a850))
                c.RR(x + 42, GY - 10, 7, 7, 0.8, Col(0x1c1a1a)); c.circ(x + 45.5, GY - 6.5, 2.2, Col(0x3a3a3e))
                for q in 0..<2 { person(x + 66 + Double(q) * 12, GY + 2 - abs(sin(NOW * 5 + Double(q) * 1.4)) * 1.6, 730 + q, q == 0 ? -1 : 1, NOW * 6, true) }
            }
            for q in 0..<14 {
                let t = Double(q) / 13
                let lx = x - 52 + 104 * t, ly = GY - 27 + sin(PI * t * 4) * 1.4
                c.circ(lx, ly, 0.7, [Col(0xffd68a), Col(0xff8a6a), Col(0x8ad0ff), Col(0xb8ff8a)][q % 4])
            }
            if dark > 0.3 { lights.append((x - 20, GY - 18, 30)); lights.append((x + 30, GY - 14, 26)) }
            label = false
            top = 58
            // Beer Belly's: a tip jar on the bar, a dartboard on a post, picnic tables with pitchers, a hand-painted rules board
            c.RR(x - 8, GY - 13, 2.4, 3, 0.6, Col(0xd8f0ff, 0.6)); c.circ(x - 6.8, GY - 11, 0.5, GOLD)
            c.R(x + 58, GY - 16, 1, 16, wood); c.circ(x + 58.5, GY - 18, 3, Col(0x2a2a2e)); c.circ(x + 58.5, GY - 18, 2.2, Col(0xe8dcc4)); c.circ(x + 58.5, GY - 18, 1.2, Col(0xc8281e)); c.circ(x + 58.5, GY - 18, 0.4, Col(0x3a8a4a))
            c.R(x - 76, GY - 5, 14, 1, wood); c.R(x - 75, GY - 4, 0.8, 4, wood); c.R(x - 63.6, GY - 4, 0.8, 4, wood); c.RR(x - 71, GY - 8, 2.6, 3, 0.6, Col(0xf2c14e, 0.8))
            c.R(x + 68, GY - 12, 0.8, 12, wood); c.RR(x + 62, GY - 20, 13, 8, 0.6, Col(0x2a1a14)); g.text("BE NICE", x + 68.5, GY - 17.6, 1.6, CREAM, bold: true); g.text("OR LEAVE", x + 68.5, GY - 15.2, 1.4, GOLD, bold: true)
        case .carls:
            // Carl's Sr. (the game's joke name for the burger chain by the freeway): a drive-thru lane wrapping round with a car at the window
            // the cross street, Main Event Way, runs past Carl's east side: Terrible's is across it, catty-corner
            let ix = x + 72.0, road = Col(0x48484c).shade(1 - dark * 0.5)
            c.poly(road, [ix - 11, GY + 1, ix + 11, GY + 1, ix + 3.4, GY - 15, ix - 3.4, GY - 15])
            for q in 0..<4 { let t = Double(q) / 4; c.R(ix - 0.4 + 0.2 * t, GY - 1.5 - t * 13, 0.8 - t * 0.4, 2 - t, Col(0xf2c14e, 0.85)) }
            for q in 0..<5 { c.R(ix - 9 + Double(q) * 4, GY + 3, 2.2, 13, Col(0xf4f1ea, 0.8)) }
            c.R(ix - 13.4, GY - 17, 0.8, 17, Col(0x8a8f96)); c.poly(Col(0xc8281e).shade(1 - dark * 0.3), [ix - 15, GY - 21, ix - 11, GY - 21, ix - 9.4, GY - 19.4, ix - 9.4, GY - 15.6, ix - 11, GY - 14, ix - 15, GY - 14, ix - 16.6, GY - 15.6, ix - 16.6, GY - 19.4])
            g.text("STOP", ix - 13, GY - 17.5, 1.9, Col(0xf4f1ea), bold: true)
            let wall = Col(0xe8dcc0)
            facade(x - 34, GY - 26, 62, 26, wall)
            c.R(x - 36, GY - 30, 66, 5, Col(0xc8281e).shade(1 - dark * 0.35)); c.R(x - 36, GY - 25.4, 66, 1, Col(0xf2c418).shade(1 - dark * 0.35))
            pane(x - 30, GY - 19, 14, 11); pane(x - 14, GY - 19, 14, 11); doorway(x + 3, GY - 19, 9, 19, Col(0x5a5a5e))
            c.RR(x + 16, GY - 17, 9, 7, 0.8, GLASS.shade(1 - dark * 0.3)); c.R(x + 15, GY - 10, 11, 1, Col(0x8a8f96))
            c.R(x - 3.8, GY - 36, 1.6, 10, Col(0x8a8a88))
            c.RR(x - 17, GY - 49, 28, 14, 2, Col(0xc8281e).shade(1 - dark * 0.3))
            g.text("CARL'S SR.", x - 3, GY - 42, 3.8, Col(0xf8e8a0), bold: true)
            c.RR(x + 30, GY - 38, 24, 6, 1, Col(0xf4f4f0).shade(1 - dark * 0.3))
            g.text("DRIVE THRU", x + 42, GY - 35, 2.6, INK, bold: true)
            c.RR(x + 36, GY - 20, 12, 14, 1, Col(0x2a2a2e)); c.R(x + 41.4, GY - 6, 1.2, 6, Col(0x5a5a5a))
            for q in 0..<4 { c.R(x + 37.4, GY - 18.6 + Double(q) * 3, 9.2, 2, [Col(0xf2c418), Col(0xe8782e), Col(0xf4f4f0), Col(0xc8281e)][q].shade(0.9)) }
            // the hand-lettered card taped to Carl's own menu board
            c.RR(x + 31, GY - 26, 22, 5, 0.6, Col(0xf4f1ea).shade(1 - dark * 0.3)); c.R(x + 40.5, GY - 26.6, 3, 1.2, Col(0xc8c0a8, 0.9))
            g.text("SORRY, NO RANCH", x + 42, GY - 23.5, 2.1, Col(0xb0201a), bold: true)
            if g.phase == .play { toy(4, x + 30, GY + 2, 1, 740, 0, carTint(sp.x)) }
            c.poly(Col(0xf4f4f0, 0.8), [x + 52, GY + 5, x + 58, GY + 3, x + 58, GY + 7])
            if dark > 0.3 { lights.append((x - 3, GY - 42, 24)); lights.append((x - 10, GY - 14, 30)) }
            label = false
            top = 66
            // Carl's Sr.: the menu board lit at night, a trash can and a bench out front, a palm in the planter, the line of cars backed round the lane at noon
            c.RR(x - 34, GY - 4, 3.6, 4, 0.5, Col(0x8a8f96)); c.R(x - 28, GY - 4, 10, 1, Col(0xc8281e)); c.R(x - 27, GY - 3, 0.6, 3, Col(0x8a8f96)); c.R(x - 19.6, GY - 3, 0.6, 3, Col(0x8a8f96))
            palm(x - 46, GY + 1, 30, 87)
            if dark > 0.3 { c.glow(x + 42, GY - 13, 10, Col(0xfff2c0, 0.4), Col(0xfff2c0, 0)) }
            if g.phase == .play && g.hour() > 11.5 && g.hour() < 13.5 { toy(4, x + 6, GY + 2, 1, 741, 0, carTint(sp.x + 3)) }
        case .terribles:
            // Horrible's (the game's joke name for the travel centre chain off the exit). A long canopy over rows of pumps, the store with a
            // coffee counter inside, a line of EV chargers along the side
            let wall = Col(0xe6e0d4)
            facade(x - 104, GY - 30, 70, 30, wall)
            c.R(x - 106, GY - 35, 74, 6, Col(0xc8281e).shade(1 - dark * 0.35))
            g.text("HORRIBLE'S", x - 69, GY - 32, 4.6, Col(0xf8e8a0), bold: true)
            for q in 0..<3 { pane(x - 100 + Double(q) * 16, GY - 21, 13, 12) }
            doorway(x - 50, GY - 20, 11, 20, Col(0x4a6a7a))
            c.RR(x - 100, GY - 27.6, 30, 5, 1, Col(0x1e5a44).shade(1 - dark * 0.3))
            g.text("COFFEE · SNACKS", x - 85, GY - 25, 2.3, CREAM, bold: true)
            // the canopy and its islands
            let can = Col(0xf4f4f0).shade(1 - dark * 0.35)
            c.R(x - 26, GY - 40, 132, 6, can); c.R(x - 26, GY - 35.4, 132, 1.4, Col(0xc8281e).shade(1 - dark * 0.35))
            for q in 0..<6 {
                let px = x - 16 + Double(q) * 22.4
                c.R(px - 0.9, GY - 34, 1.8, 34, Col(0xd8d8d4).shade(1 - dark * 0.4))
                c.RR(px - 5, GY - 2, 10, 2.6, 0.6, Col(0xb8b8b4).shade(1 - dark * 0.4))
                for k in 0..<2 {
                    let ux = px - 4.4 + Double(k) * 5.4
                    c.RR(ux, GY - 12, 3.4, 10.4, 0.5, Col(0xe8e8e4).shade(1 - dark * 0.4)); c.R(ux + 0.4, GY - 11, 2.6, 2.4, Col(0x1a2a3a)); c.R(ux + 0.4, GY - 8, 2.6, 1.2, [Col(0xc8281e), Col(0x3a8a4a)][k])
                    c.curve(ux + 3.4, GY - 8, ux + 5, GY - 4, ux + 3.6, GY - 5.6, 0.3, Col(0x1c1a1a))
                }
                if dark > 0.3 { c.R(px - 8, GY - 34.2, 16, 0.8, Col(0xfff2c0)); lights.append((px, GY - 18, 26)) }
            }
            if g.phase == .play {
                rig(.classC, x + 40, GY + 1, 0, 1, 0.62); toy(4, x + 86, GY + 2, -1, 750, 0, carTint(sp.x + 3))
                person(x + 14, GY + 1, 760, 1, 0, false)
            }
            // the EV chargers
            for q in 0..<3 {
                let ex = x + 112 + Double(q) * 8
                c.RR(ex - 1.4, GY - 13, 2.8, 13, 0.8, Col(0xf4f4f0).shade(1 - dark * 0.4)); c.R(ex - 0.9, GY - 11.6, 1.8, 2.6, Col(0x3ad07a))
                c.curve(ex + 1.4, GY - 8, ex + 4, GY - 3, ex + 2, GY - 1, 0.3, Col(0x1c1a1a))
            }
            c.RR(x + 107, GY - 22, 26, 6, 1, Col(0x2e8a5a).shade(1 - dark * 0.3))
            g.text("EV CHARGING", x + 120, GY - 19, 2.3, CREAM, bold: true)
            // the tall price sign you can read from the freeway
            c.R(x - 122, GY - 70, 2.4, 70, Col(0x8a8a88))
            c.RR(x - 138, GY - 86, 34, 18, 2, Col(0xc8281e).shade(1 - dark * 0.3))
            g.text("HORRIBLE'S", x - 121, GY - 80, 3.4, Col(0xf8e8a0), bold: true)
            g.text("GAS · DIESEL · EV", x - 121, GY - 74, 2.2, CREAM, bold: true)
            c.RR(x - 136, GY - 66, 30, 9, 1, Col(0x1c1a1a)); g.text("3.89  4.29", x - 121, GY - 61.4, 2.8, Col(0x7aff8a), bold: true)
            if dark > 0.3 { lights.append((x - 121, GY - 78, 28)); lights.append((x - 69, GY - 16, 36)) }
            label = false
            top = 94
            // Horrible's: a semi idling at the diesel island with its stack puffing, the ice chest by the door, a dog-walk patch, wind-sock on the canopy
            let hs = 1 - dark * 0.4
            for q in 0..<3 { let p = (NOW * 0.9 + Double(q) / 3).truncatingRemainder(dividingBy: 1); c.circ(x - 60 + sin(p * 4) * 1.5, GY - 30 - p * 12, 1 + p * 2.4, Col(0x5a5a5e, 0.35 * (1 - p))) }
            c.RR(x - 30, GY - 8, 10, 8, 0.6, Col(0xf4f4f8).shade(hs)); g.text("ICE", x - 25, GY - 4.6, 2.4, Col(0x3a6ea5), bold: true)
            c.R(x + 140, GY - 1, 20, 1.4, Col(0x6a9a4a).shade(hs)); c.R(x + 150, GY - 8, 0.5, 8, Col(0x6a6a6a)); c.RR(x + 148.6, GY - 10.6, 3.4, 2.6, 0.3, Col(0x3fb06a))
        case .pool:
            // Rice Ranch RV Park and its new pool: a gate sign, a low block wall, blue water, umbrellas and palms
            palm(x - 64, GY + 1, 40, 21); palm(x + 66, GY + 1, 34, 23)
            camper(0, x - 104, GY - 1, 1, 81, 0.7); camper(2, x + 110, GY - 1, -1, 83, 0.7)
            c.R(x - 46, GY - 30, 1.6, 30, wood); c.R(x + 44.4, GY - 30, 1.6, 30, wood)
            c.RR(x - 48, GY - 40, 96, 12, 2, Col(0x2f6f8a).shade(1 - dark * 0.3))
            g.text("RICE RANCH RV PARK", x, GY - 34, 5, CREAM, bold: true)
            c.RR(x - 20, GY - 27, 40, 7, 1.5, Col(0xf2c418).shade(1 - dark * 0.3))
            g.text("NEW POOL NOW OPEN", x, GY - 23.4, 3, INK, bold: true)
            let deck = Col(0xe8e0d0).shade(1 - dark * 0.45)
            c.R(x - 42, GY - 6, 84, 7, deck)
            c.RR(x - 36, GY - 5, 72, 4.6, 1.6, Col(0x3aa8d8).shade(1 - dark * 0.35))
            for q in 0..<9 {
                let wx0 = x - 33 + Double(q) * 7.6 + sin(NOW * 1.4 + Double(q)) * 1.2
                c.R(wx0, GY - 4 + Double(q % 2) * 1.6, 4, 0.4, Col(0xdff4ff, 0.8))
            }
            if g.phase == .play && dark < 0.6 {
                for q in 0..<3 {
                    let hx = x - 20 + Double(q) * 19 + sin(NOW * 0.7 + Double(q) * 2) * 3
                    c.circ(hx, GY - 4.6, 1.8, [Col(0xc89a7a), Col(0x8a5a3a), Col(0xe0b090)][q]); c.dome(hx, GY - 5.2, 1.9, [Col(0xf4f4f0), Col(0xd9412e), Col(0x3a3a3e)][q])
                }
            }
            c.arcStroke(x + 30, GY - 6, 2.4, PI, PI * 2, 0.5, Col(0xc8c8c4)); c.arcStroke(x + 33, GY - 6, 2.4, PI, PI * 2, 0.5, Col(0xc8c8c4))
            for q in 0..<2 {
                let ux = x - 28 + Double(q) * 54
                c.R(ux - 0.3, GY - 22, 0.6, 16, Col(0x8a8a88))
                c.poly([Col(0xd9412e), Col(0xf2c14e)][q].shade(1 - dark * 0.4), [ux - 10, GY - 20, ux, GY - 25, ux + 10, GY - 20])
                c.poly(Col(0xf4f4f0).shade(1 - dark * 0.4), [ux - 7, GY - 8, ux + 3, GY - 8, ux + 6, GY - 11, ux + 7, GY - 11, ux + 4, GY - 7, ux - 7, GY - 7])
            }
            if dark > 0.35 { c.glow(x, GY - 3, 44, Col(0x6ad0ff, 0.35), Col(0x6ad0ff, 0)) }
            label = false
            top = 46
            // the new pool: a lifeguard-style chair, a beach ball drifting, wet footprints on the deck, the POOL RULES sign
            c.R(x + 30, GY - 12, 0.6, 12, Col(0xf4f4f0)); c.R(x + 34, GY - 12, 0.6, 12, Col(0xf4f4f0)); c.R(x + 29.6, GY - 12, 5.4, 1, Col(0xf4f4f0))
            let bbx = x - 10 + sin(NOW * 0.3) * 12; c.circ(bbx, GY - 1, 1.6, Col(0xf4f4f0)); c.arcFill(bbx, GY - 1, 1.6, 0, PI * 0.66, Col(0xd9412e)); c.arcFill(bbx, GY - 1, 1.6, PI * 0.66, PI * 1.33, Col(0x3a6ea5))
            for q in 0..<5 { c.ell(x + 40 + Double(q) * 2.4, GY + 0.8 + (q % 2 == 0 ? 0.3 : -0.2), 0.5, 0.3, Col(0x5a7aa0, 0.4)) }
            c.R(x - 54, GY - 10, 0.8, 10, Col(0x8a8f96)); c.RR(x - 59, GY - 17, 11, 7, 0.6, Col(0xf4f4f0).shade(1 - dark * 0.45)); g.text("POOL", x - 53.5, GY - 15, 1.6, Col(0x2e5a9a), bold: true); g.text("RULES", x - 53.5, GY - 12.6, 1.4, INK, bold: true)
        case .labyrinth:
            // a walking labyrinth laid out in small rocks on the desert floor, seen at a slant
            let depth = H - GY
            let cy = GY + depth * 0.56
            let stone = Col(0x5e4a3e).shade(1 - dark * 0.45)
            for ring in 1...5 {
                let rx = Double(ring) * 11.5, ry = Double(ring) * depth * 0.085
                let gap = Double(ring % 2) * PI + 0.3
                let steps = ring * 16
                for q in 0..<steps {
                    let a = Double(q) / Double(steps) * PI * 2
                    var da = abs(a - gap); if da > PI { da = PI * 2 - da }
                    if da < 0.34 { continue }
                    let rr = 0.7 + hashN(Double(ring * 97 + q)) * 0.6
                    c.ell(x + cos(a) * rx, cy + sin(a) * ry, rr, rr * 0.7, q % 3 == 0 ? stone.shade(1.25) : stone)
                }
            }
            c.ell(x, cy, 2.2, 1.2, Col(0xe8d8b8).shade(1 - dark * 0.4))
            if near && g.ringProg > 0 {
                // you, walking the rings inward as you hold
                let pp = min(1, g.ringProg)
                let ringF = 5.5 - pp * 5
                let a = pp * PI * 9
                let wx = x + cos(a) * ringF * 11.5, wy = cy + sin(a) * ringF * depth * 0.085
                c.ell(wx, wy + 0.6, 1.6, 0.6, Col(0x000000, 0.25))
                c.seg(wx, wy, wx, wy - 4, 1.4, Col(0x3a4a6a)); c.circ(wx, wy - 5.2, 1.3, Col(0xc89a7a))
            }
            c.R(x - 44, GY - 12, 1, 12, Col(0x6a5a48)); c.RR(x - 52, GY - 19, 17, 8, 1, Col(0xf2e8c8).shade(1 - dark * 0.4))
            g.text("LABYRINTH", x - 43.5, GY - 15, 2.4, INK, bold: true)
            top = 34
            // the labyrinth: a bench at the entrance, a jar of offerings at the centre, a few walkers' footprints in the sand between the rocks
            c.R(x - 70, GY + 1, 10, 1, wood); c.R(x - 69, GY + 2, 0.6, 3, wood); c.R(x - 61, GY + 2, 0.6, 3, wood)
            c.RR(x - 1.2, cy - 2.6, 2.4, 2.6, 0.5, Col(0xd8f0ff, 0.6)); c.circ(x, cy - 1.2, 0.5, Col(0xd9412e)); c.circ(x + 0.6, cy - 0.8, 0.4, Col(0xf2c14e))
            for q in 0..<8 { let a = Double(q) * 0.7; c.ell(x + cos(a) * 30, cy + sin(a) * depth * 0.2, 0.5, 0.25, Col(0x8a6a48, 0.4)) }
        case .magic:
            // the Magic Circle: rigs drawn up behind a windbreak of tarps. All you see from the track is hats
            camper(1, x - 62, GY - 1, 1, 71, 0.8); camper(6, x + 66, GY - 1, -1, 73, 0.8)
            let cloth: [Col] = [Col(0x8a5a9a), Col(0xd8a850), Col(0x3f8f8a), Col(0xc8684a), Col(0x5a7ab0)]
            for q in 0..<9 {
                let px = x - 38 + Double(q) * 8.6
                c.R(px, GY - 16, 0.8, 16, Col(0x6a5a48))
                c.R(px + 0.8, GY - 15, 7.8, 13, cloth[q % 5].shade(1 - dark * 0.45))
            }
            if g.phase == .play && dark < 0.6 {
                for q in 0..<4 {
                    let hx = x - 26 + Double(q) * 16 + sin(NOW * 0.6 + Double(q)) * 1.5
                    c.circ(hx, GY - 17.4, 2.4, [Col(0xc89a7a), Col(0x8a5a3a), Col(0xe0b090), Col(0xa87850)][q])
                    c.ell(hx, GY - 19.4, 4.2, 1.1, [Col(0xd8c8a0), Col(0x4a6a8a), Col(0xb5452f), Col(0xe8e0d0)][q]); c.dome(hx, GY - 19.4, 2.4, [Col(0xd8c8a0), Col(0x4a6a8a), Col(0xb5452f), Col(0xe8e0d0)][q])
                }
            }
            c.R(x - 48, GY - 14, 1, 14, Col(0x6a5a48)); c.RR(x - 58, GY - 22, 21, 9, 1, Col(0xf2e8c8).shade(1 - dark * 0.4))
            g.text(g.foundMagic ? "MAGIC CIRCLE" : "KNOCK FIRST", x - 47.5, GY - 17.6, 2.3, Col(0x6a3a7a), bold: true)
            label = false
            top = 34
            // the Magic Circle: smoke from the shared fire rising over the tarps, a hand-drawn welcome sign on the windbreak, drums faintly
            for k in 0..<4 { let st = (NOW * 0.3 + Double(k) / 4).truncatingRemainder(dividingBy: 1); c.circ(x + sin(st * 4 + Double(k)) * 3, GY - 12 - st * 26, 2 + st * 4, Col(0xe8e4dc, 0.25 * (1 - st))) }
            c.RR(x - 50, GY - 14, 12, 7, 0.6, Col(0xf4f1ea).shade(1 - dark * 0.4)); g.text("WELCOME", x - 44, GY - 11.8, 1.4, Col(0x7a2e5a), bold: true); g.text("HOME", x - 44, GY - 9.6, 1.6, Col(0x7a2e5a), bold: true)
            if dark > 0.3 { g.text("♪", x + 30 + sin(NOW) * 4, GY - 26 - (NOW * 4).truncatingRemainder(dividingBy: 10), 4, CREAM.alpha(0.5)) }
        case .watch:
            pastSight(sp.arg, x)
            top = sp.arg == 100 ? 66 : ((sp.arg == 102 || sp.arg == 201 || sp.arg == 206) ? 50 : 40)
        case .village:
            village(x)
            label = false
            top = 62
        case .river:
            c.seg(x - 4, GY, x - 2, GY - 7, 0.8, Col(0xb8b8b4)); c.seg(x + 4, GY, x + 2, GY - 7, 0.8, Col(0xb8b8b4))
            c.R(x - 4, GY - 7.6, 8, 1.4, Col(0x3a8a6a)); c.R(x - 3.6, GY - 13, 1.2, 6, Col(0x3a8a6a))
            c.RR(x + 7, GY - 5, 7, 5, 1, Col(0xd8412e)); c.R(x + 7, GY - 5, 7, 1.2, Col(0xf4f4f0))
            // folks fishing off the bank by day: a rod in a holder, a line out to a red-and-white bobber, a bucket
            if g.hour() >= 6 && g.hour() < 19 {
                for k in 0..<2 {
                    let ax = x - 30 - Double(k) * 34
                    if k == 0 { seated(ax, GY - 3.6, 61, 1) } else { person(ax, GY + 1, 62, -1, 0, false) }
                    let rx = ax - 2, ry = GY - (k == 0 ? 9 : 12)
                    let bob = sin(NOW * 2.2 + Double(k) * 2) * 0.5
                    let tip = (rx - 14, ry - 10)
                    c.seg(rx, ry, tip.0, tip.1, 0.4, Col(0x2a2a2a))
                    c.curve(tip.0, tip.1, tip.0 - 8, ry - 2, tip.0 - 14, GY + 7 + bob, 0.15, Col(0xe8e8e8, 0.6))
                    c.circ(tip.0 - 14, GY + 6.6 + bob, 0.8, Col(0xd9412e)); c.R(tip.0 - 14.8, GY + 6.6 + bob, 1.6, 0.8, Col(0xf4f4f0))
                    c.RR(ax + 5, GY - 3, 3.4, 3.6, 0.5, Col(0xf4f4f0)); c.curve(ax + 5.2, GY - 3, ax + 6.7, GY - 5, ax + 8.2, GY - 3, 0.3, Col(0x8a8f96))
                }
                // your own line, once you have a license
                if g.xv("fishlic") == g.year && g.xv("fishd") == g.day {
                    let lx = x - 4, ly = GY - 13
                    c.curve(lx, ly, lx - 6, GY - 4, lx - 10, GY + 7 + sin(NOW * 2.6) * 0.5, 0.15, Col(0xe8e8e8, 0.6))
                    c.circ(lx - 10, GY + 6.6 + sin(NOW * 2.6) * 0.5, 0.8, Col(0xf2c14e))
                }
            }
            top = 30
        }
        if g.holidays && dark > 0.25 && !g.inPast && (g.area == .main || g.area == .tyson) && ![SpotKind.camel, .parade, .board, .landmark, .gemworld, .lot, .rides, .park, .dogpark].contains(sp.kind) {
            // the town strung with Christmas lights along the rooflines
            let ry = GY - max(22, min(36, top - 14))
            let bulbs = [Col(0xff4a4a), Col(0x4aff7a), Col(0x4a8aff), Col(0xffd040), Col(0xffffff)]
            for k in 0..<17 {
                let t = Double(k) / 16
                let lx = x - 34 + 68 * t, ly = ry + abs(sin(t * PI * 4)) * 2.2
                let tw = 0.6 + 0.4 * sin(NOW * 3 + Double(k) * 1.7 + sp.x)
                let bc = bulbs[(k + Int(sp.x)) % 5]
                c.circ(lx, ly, 2.4, bc.alpha(0.22 * tw)); c.circ(lx, ly, 1.15, bc.alpha(tw))
            }
            lights.append((x, ry + 2, 26))
        }
        // after sundown the stores still open light an OPEN sign in the window: red letters in a blue ring, the tube flickering now and then
        if dark > 0.3 && g.hour() < 21 && !g.inPast && (g.area == .main || g.area == .tyson) && [SpotKind.shop, .pizza, .post, .laundry, .computer, .grocery, .carls, .terribles].contains(sp.kind) && hashN(sp.x + 9400) < 0.8 {
            let nx = x + (hashN(sp.x + 9410) < 0.5 ? -16 : 12), ny = GY - 13
            let fl = hashN(floor(NOW * 6) + sp.x) < 0.04 ? 0.35 : 1.0
            c.RR(nx - 8.5, ny - 3.6, 17, 7.2, 3.6, Col(0x101418, 0.75))
            c.glow(nx, ny, 16, Col(0xff3a5a, 0.35 * fl), Col(0xff3a5a, 0))
            c.ellStroke(nx, ny, 7.8, 3.3, 0.7, Col(0x5ab0ff, 0.95 * fl))
            g.text("OPEN", nx, ny + 0.9, 3.1, Col(0xff5a6a, fl), bold: true)
        }
        if sp.kind == .board && g.phase == .play && !g.inRig {
            g.hits.append(Hit(id: 53, x: x - 22, y: GY - 44, w: 44, h: 46))
            if !g.shown.contains("boardUsed") { tapArrow(x, GY - 40, "Tap here to read"); label = false }
        }
        if label && !near {
            let nm = sp.kind == .fire && g.phase == .play ? { let n = g.neighbor(sp.x > 1400 ? 2 : 4).0; return (n + (n.hasSuffix("s") ? "' FIRE" : "'S FIRE")).uppercased() }() : sp.name
            g.text(niceName(nm), x, GY - top - 2, 3.8, CREAM, bold: true, plate: true)
        }
    }

    /// A stucco or block wall: a little texture, a shadow under the roofline, a darker footing.
    private func facade(_ x: Double, _ y: Double, _ w: Double, _ h: Double, _ col: Col) {
        let cc = col.shade(1 - dark * 0.45)
        c.R(x, y, w, h, cc)
        let n = min(90, Int(w * h / 40))
        for i in 0..<n {
            let d = Double(i) * 1.37 + w * 0.13 + h * 0.71
            c.R(x + hashN(d) * w, y + hashN(d + 9) * h, 0.8, 0.6, hashN(d + 5) < 0.5 ? cc.shade(0.92) : cc.shade(1.06))
        }
        c.R(x, y, w, 1.8, Col(0x000000, 0.16))
        c.R(x, y + h - 1.6, w, 1.6, cc.shade(0.8))
        if w < 36 || h < 18 { return }
        // parapet cap, a painted wainscot, vigas or a cornice, a downspout, the meter and conduit, rooftop gear, and wear
        let hsh = hashN(w * 1.31 + h * 0.77)
        c.R(x - 0.8, y - 1.2, w + 1.6, 1.6, cc.shade(0.76))
        c.R(x, y + h * 0.74, w, 0.5, cc.shade(0.84))
        c.R(x, y + h * 0.74 + 0.5, w, h * 0.26 - 2.1, Col(0x000000, 0.05))
        if hsh < 0.45 {
            var vx = x + 4
            while vx < x + w - 3 { c.circ(vx, y + 3.4, 0.8, Col(0x5a3e28).shade(1 - dark * 0.4)); vx += 7 }
        } else {
            c.R(x, y + 2.6, w, 0.6, cc.shade(1.12))
        }
        c.R(x + w - 2.4, y + 1, 0.9, h - 1.4, cc.shade(0.68))
        c.R(x + 2.2, y + h - 10, 2.6, 3.6, Col(0x8a8f96).shade(1 - dark * 0.4)); c.R(x + 3.2, y + 2, 0.5, h - 12, Col(0x8a8f96, 0.7))
        if hsh > 0.3 {
            let ax = x + w * (0.25 + hsh * 0.4)
            c.RR(ax, y - 6, 8, 4.8, 0.6, Col(0xb8bcc0).shade(1 - dark * 0.45))
            for q in 0..<3 { c.R(ax + 1.2 + Double(q) * 2.2, y - 5, 0.6, 2.8, Col(0x6a6e72)) }
        }
        if hsh > 0.6 { c.R(x + w * 0.12, y - 8, 0.6, 8, Col(0x5a5a5a)); c.dome(x + w * 0.12, y - 8, 2.2, Col(0xd8d8d4).shade(1 - dark * 0.4)) }
        c.seg(x + w * (0.3 + hsh * 0.3), y + h * 0.2, x + w * (0.34 + hsh * 0.3), y + h * 0.36, 0.3, cc.shade(0.8))
        c.RR(x + w * 0.5 - 1, y + 5, 2, 1.6, 0.5, Col(0x3a3634))
        if dark > 0.35 { c.glow(x + w * 0.5, y + 7.4, 7, Col(0xffd68a, 0.45), Col(0xffd68a, 0)) }
        // rain streaks down from the parapet, and the dark line where the wall meets the walk
        for q in 0..<5 { c.R(x + 3 + hashN(hsh * 10 + Double(q)) * (w - 6), y + 0.6, 0.5, 3 + hashN(hsh * 20 + Double(q)) * 5, Col(0x000000, 0.06)) }
        c.R(x, y + h - 0.5, w, 0.7, Col(0x000000, 0.2))
    }
    /// A framed window with a sill, a glint by day and warm light at night.
    private func pane(_ x: Double, _ y: Double, _ w: Double, _ h: Double) {
        let frame = Col(0xefe8da).shade(1 - dark * 0.5)
        c.R(x - 0.9, y - 0.9, w + 1.8, h + 1.8, frame)
        if dark > 0.35 {
            c.R(x, y, w, h, Col(0xffd68a))
            // lit from inside: brighter up by the fixture, and either someone at the glass or the curtains half drawn
            let nk = hashN(floor(x + cam) * 0.37 + w * 3.1 + h + 5)
            c.vfill(x, y, w, h, [(0, Col(0xfff0c0, 0.5)), (1, Col(0xe8a850, 0.4))])
            if nk < 0.35 && w >= 6 {
                c.circ(x + w * 0.6, y + h * 0.5, 1.2, Col(0x3a2414, 0.6)); c.RR(x + w * 0.6 - 1.8, y + h * 0.5 + 1, 3.6, h * 0.5 - 1, 1, Col(0x3a2414, 0.6))
            } else if nk < 0.6 {
                c.R(x, y, w * 0.22, h, Col(0xb86a4a, 0.5)); c.R(x + w * 0.78, y, w * 0.22, h, Col(0xb86a4a, 0.5))
            }
            lights.append((x + w / 2, y + h / 2, max(10, w * 1.3)))
        } else {
            c.vfill(x, y, w, h, [(0, Col(0x7a98b4)), (1, Col(0x2b3a4a))])
            // what's in the window: a shelf of goods, a hanging sign or a plant, steady from day to day
            let wk = hashN(floor(x + cam) * 0.37 + w * 3.1 + h)
            if w >= 8 && h >= 6 {
                let goods: [Col] = [Col(0xd9412e), Col(0xf2c14e), Col(0x3a8a6a), Col(0xe8e2d4), Col(0x3a6ea5), Col(0xc8742e)]
                c.R(x + 0.6, y + h - 1.2, w - 1.2, 0.5, Col(0x8a6238, 0.9))
                let cnt = Int(w / 2.2)
                for q in 0..<cnt {
                    let gh = 1.4 + hashN(wk * 50 + Double(q)) * (h * 0.36)
                    c.RR(x + 1 + Double(q) * 2.1, y + h - 1.2 - gh, 1.6, gh, 0.3, goods[(q + Int(wk * 40)) % 6].shade(0.85 - dark * 0.3))
                }
                if wk < 0.3 { c.RR(x + w * 0.5 - 2.6, y + 0.8, 5.2, 2, 0.4, wk < 0.15 ? Col(0xc8281e) : Col(0x2e7a4a)); c.R(x + w * 0.5 - 1.8, y + 1.5, 3.6, 0.5, Col(0xffffff, 0.85)) }
                else if wk < 0.5 { c.seg(x + w * 0.76, y, x + w * 0.76, y + 1.6, 0.2, Col(0x8a7a5a)); for q in 0..<4 { c.curve(x + w * 0.76, y + 1.6, x + w * 0.76 - 1.4 + Double(q), y + 3, x + w * 0.76 - 2 + Double(q) * 1.3, y + 4.2, 0.3, Col(0x4f9a5a)) } }
                else if wk > 0.86 { c.RR(x + 1, y + 1, 3.4, 4.2, 0.4, Col(0xf2e8c8, 0.9)); for q in 0..<3 { c.R(x + 1.5, y + 1.8 + Double(q) * 1.1, 2.4, 0.3, Col(0x3a2c1e, 0.7)) } }
            }
            c.poly(Col(0xffffff, 0.2), [x + w * 0.12, y + h, x + w * 0.42, y, x + w * 0.6, y, x + w * 0.3, y + h])
        }
        c.R(x + w / 2 - 0.3, y, 0.6, h, frame)
        c.R(x - 1.6, y + h + 0.9, w + 3.2, 1.2, frame.shade(0.88))
        // the head of the frame shading the glass, and the sill's shadow on the wall
        c.R(x, y, w, 0.7, Col(0x000000, 0.2))
        c.R(x - 1.6, y + h + 2.1, w + 3.2, 0.6, Col(0x000000, 0.12))
    }
    /// A paneled door with a frame and a brass knob.
    private func doorway(_ x: Double, _ y: Double, _ w: Double, _ h: Double, _ col: Col) {
        let cc = col.shade(1 - dark * 0.3)
        c.R(x - 0.8, y - 0.8, w + 1.6, h + 0.8, Col(0xefe8da).shade(1 - dark * 0.5))
        c.R(x, y, w, h, cc)
        if w > 4 {
            c.R(x + 1.2, y + 1.4, w - 2.4, h * 0.4, cc.shade(1.14))
            c.R(x + 1.2, y + h * 0.5, w - 2.4, h * 0.4, cc.shade(1.14))
        }
        c.circ(x + w - 1.6, y + h * 0.56, 0.6, GOLD)
        // a brass kick plate, a mail slot, a red OPEN card hung in the top panel by day, the jamb's shadow, a mat on the step
        c.R(x + 0.6, y + h - 2.2, w - 1.2, 1.6, Col(0xb8a070).shade(1 - dark * 0.4))
        if w > 4 {
            c.R(x + w * 0.5 - 1.2, y + h * 0.47, 2.4, 0.5, Col(0x2a2420))
            if dark < 0.35 { c.RR(x + w * 0.5 - 2, y + 2.4, 4, 2.2, 0.4, Col(0xc8281e)); c.R(x + w * 0.5 - 1.3, y + 3.2, 2.6, 0.5, Col(0xffffff, 0.9)) }
        }
        c.R(x, y, 0.6, h, Col(0x000000, 0.18))
        c.RR(x - 1, y + h, w + 2, 1.2, 0.4, Col(0x5a4a3a).shade(1 - dark * 0.4))
    }

    /// Life around a parked rig in the background: a flag, camp chairs, string lights at night.
    /// One more thing that makes a camp somebody's: picked per camp, so no two rows look alike.
    private func campExtras(_ x: Double, _ seed: Double) {
        let b = GY + 0.5
        let sh = 1 - dark * 0.5
        let e = hashN(seed + 2611)
        let ex = x + (hashN(seed + 2612) < 0.5 ? -46.0 : 46.0)
        if e < 0.1 {
            // a hummingbird feeder on a shepherd's hook, and by day a hummer working it
            c.R(ex, b - 12, 0.4, 12, Col(0x2a2a2a).shade(sh)); c.curve(ex, b - 12, ex + 1.6, b - 13.4, ex + 2.4, b - 11.6, 0.4, Col(0x2a2a2a).shade(sh))
            c.RR(ex + 1.6, b - 11, 1.6, 3, 0.6, Col(0xd9412e, 0.85).shade(sh)); c.ell(ex + 2.4, b - 7.8, 1.6, 0.6, Col(0xd9412e).shade(sh))
            if dark < 0.4 {
                let hx = ex + 5 + sin(NOW * 2.1 + seed) * 1.2, hy = b - 9 + sin(NOW * 3.3 + seed) * 0.8
                c.ell(hx, hy, 0.9, 0.5, Col(0x3a7a4a)); c.circ(hx - 0.8, hy - 0.2, 0.35, Col(0xb03050)); c.seg(hx - 1.1, hy - 0.2, hx - 2.2, hy - 0.4, 0.15, Col(0x1a1a1a))
                c.ell(hx + 0.2, hy - 0.6, 0.7, 0.25 + abs(sin(NOW * 60)) * 0.4, Col(0xc8d8c8, 0.5))
            }
        } else if e < 0.2 {
            // a windsock on a mast: limp on a calm day, straight out when it blows
            let wnd = g.weather == 1 ? 1.0 : 0.35
            c.R(ex, b - 16, 0.4, 16, Col(0xb8b8b4).shade(sh))
            for k in 0..<4 {
                let t0 = Double(k) / 4, t1 = Double(k + 1) / 4
                let flap = sin(NOW * (3 + wnd * 4) - Double(k)) * (1 - wnd * 0.6)
                let x0 = ex + 0.4 + t0 * 7 * wnd + (1 - wnd) * t0 * 2, x1 = ex + 0.4 + t1 * 7 * wnd + (1 - wnd) * t1 * 2
                let y0 = b - 16 + t0 * 6 * (1 - wnd) + flap * 0.4, y1 = b - 16 + t1 * 6 * (1 - wnd) + flap * 0.4
                c.poly((k % 2 == 0 ? Col(0xf28a1e) : Col(0xf4f4f0)).shade(sh), [x0, y0 - 1.3 + t0 * 0.5, x1, y1 - 1.3 + t1 * 0.5, x1, y1 + 1.3 - t1 * 0.5, x0, y0 + 1.3 - t0 * 0.5])
            }
        } else if e < 0.3 {
            // tiki torches at the corners of the camp, lit after dark
            for tx in [ex - 6, ex + 6] {
                c.R(tx, b - 9, 0.6, 9, Col(0x8a6a44).shade(sh)); c.RR(tx - 0.6, b - 10.6, 1.8, 2, 0.4, Col(0x6a4a2a).shade(sh))
                if dark > 0.35 {
                    let f = sin(NOW * 9 + tx) * 0.3
                    c.glow(tx + 0.3, b - 12, 9, Col(0xffb050, 0.35 * dark), Col(0xffb050, 0))
                    c.poly(Col(0xffd070), [tx - 0.6, b - 10.6, tx + 0.3 + f, b - 13.6, tx + 1.2, b - 10.6])
                    c.poly(Col(0xfff2c0), [tx - 0.1, b - 10.6, tx + 0.3 + f * 0.5, b - 12.2, tx + 0.7, b - 10.6])
                }
            }
        } else if e < 0.4 {
            // a circle of painted rocks around a little yard, each a different color
            let cols = [Col(0xd9412e), Col(0x3a6ea5), Col(0xf2c14e), Col(0x4a9a5a), Col(0xc84aa0), Col(0xf4f4f0), Col(0xf28a1e)]
            for k in 0..<9 { let a = Double(k) / 9 * PI * 2; c.ell(ex + cos(a) * 9, b + 1.2 + sin(a) * 1.4, 1, 0.7, cols[(k + Int(seed)) % cols.count].shade(sh)) }
            c.ell(ex, b + 1.2, 2.4, 0.9, Col(0x8a7a5a).shade(sh))
        } else if e < 0.5 {
            // a flagpole off the ladder, the flag lifting in the breeze
            let fh = 20.0
            c.R(ex, b - fh, 0.4, fh, Col(0xc8ccd0).shade(sh)); c.circ(ex + 0.2, b - fh, 0.5, GOLD.shade(sh))
            let fc = [Col(0x2e4a7a), Col(0xc8281e), Col(0x4a6a3a), Col(0xf2c14e)][Int(hashN(seed + 2613) * 4) % 4]
            var pts: [Double] = []
            for k in 0...5 { let t = Double(k) / 5; pts += [ex + 0.4 + t * 8, b - fh + 0.6 + sin(NOW * 4 - t * 4 + seed) * t * 0.8] }
            for k in stride(from: 5, through: 0, by: -1) { let t = Double(k) / 5; pts += [ex + 0.4 + t * 8, b - fh + 5.4 + sin(NOW * 4 - t * 4 + seed) * t * 0.8] }
            c.poly(fc.shade(sh), pts)
        } else if e < 0.58 {
            // a wooden welcome sign staked by the path
            c.R(ex - 0.2, b - 6, 0.6, 6, Col(0x6a4a2a).shade(sh)); c.RR(ex - 5, b - 8.6, 10.4, 3.6, 0.6, Col(0x9a6a3a).shade(sh))
            g.text(["WELCOME", "RELAX", "SLOW", "HAPPY HOUR"][Int(hashN(seed + 2614) * 4) % 4], ex + 0.2, b - 7.6, 1.6, CREAM.shade(sh), bold: true)
        } else if e < 0.68 {
            // an outdoor kitchen: a folding table, a two-burner stove, a pot steaming at mealtimes, a dish tub
            c.R(ex - 7, b - 5.4, 14, 1, Col(0xd8d4cc).shade(sh)); c.seg(ex - 6, b - 4.4, ex - 4, b, 0.4, Col(0x8a8a88)); c.seg(ex + 6, b - 4.4, ex + 4, b, 0.4, Col(0x8a8a88))
            c.RR(ex - 5.6, b - 7.4, 6, 2, 0.4, Col(0x2e6a3a).shade(sh)); c.R(ex - 5, b - 7.8, 4.8, 0.4, Col(0x2a2a2a))
            c.RR(ex - 4.6, b - 10, 3, 2.4, 0.4, Col(0x8a8f96).shade(sh))
            let meal = (g.dayT > 0.0 && g.dayT < 0.08) || (g.dayT > 0.6 && g.dayT < 0.75)
            if meal { for k in 0..<3 { let t = (NOW * 0.6 + Double(k) / 3).truncatingRemainder(dividingBy: 1); c.circ(ex - 3.2 + sin(t * 6 + Double(k)) * 0.8, b - 10.6 - t * 7, 0.7 + t * 1.2, Col(0xffffff, 0.35 * (1 - t))) } }
            c.RR(ex + 1.4, b - 7, 4, 1.6, 0.4, Col(0x3a6ea5).shade(sh))
        } else if e < 0.76 {
            // a Dutch oven on a bed of coals, a lid lifter leaning on it
            c.ell(ex, b + 0.4, 4.4, 1, Col(0x3a3634).shade(sh))
            for k in 0..<5 { c.circ(ex - 3 + Double(k) * 1.5, b, 0.6, Col(0xe86a2a, 0.5 + 0.4 * abs(sin(NOW * 2 + Double(k))))) }
            c.RR(ex - 2.6, b - 3.4, 5.2, 3.2, 1.2, Col(0x1c1a1a)); c.R(ex - 3, b - 3.8, 6, 0.6, Col(0x2a2826))
            for k in 0..<3 { c.circ(ex - 1.6 + Double(k) * 1.6, b - 4.2, 0.5, Col(0xe86a2a, 0.7)) }
            c.seg(ex + 4, b, ex + 5.6, b - 5, 0.4, Col(0x8a8f96))
        } else if e < 0.84 {
            // an e-bike on its kickstand, battery charging off the solar
            let bc = [Col(0x2a2a2e), Col(0x3a6ea5), Col(0xc8281e), Col(0x4a6a3a)][Int(hashN(seed + 2615) * 4) % 4].shade(sh)
            c.ellStroke(ex - 4, b - 2.6, 2.6, 2.6, 0.7, Col(0x1c1a1a)); c.ellStroke(ex + 4, b - 2.6, 2.6, 2.6, 0.7, Col(0x1c1a1a))
            c.seg(ex - 4, b - 2.6, ex - 0.6, b - 6, 0.7, bc); c.seg(ex - 0.6, b - 6, ex + 4, b - 2.6, 0.7, bc); c.seg(ex - 0.6, b - 6, ex + 2.6, b - 6.4, 0.7, bc); c.seg(ex + 2.6, b - 6.4, ex + 4, b - 2.6, 0.7, bc)
            c.RR(ex - 2.4, b - 6.2, 3, 1.4, 0.4, Col(0x1c1a1a)); c.seg(ex + 2.6, b - 6.4, ex + 2.2, b - 8.4, 0.5, Col(0x2a2a2a)); c.R(ex + 1.2, b - 8.8, 2.4, 0.6, Col(0x2a2a2a))
            c.seg(ex - 1, b - 5.4, ex - 4, b - 1, 0.5, Col(0x2a2a2a)); c.R(ex - 5.4, b - 6.6, 2.6, 0.7, Col(0x2a2a2a))
            c.circ(ex - 1, b - 5.6, 0.35, Col(0x4ae04a, 0.5 + 0.5 * abs(sin(NOW * 2))))
        } else if e < 0.92 {
            // two kayaks on a stand, waiting for a day on the river
            c.R(ex - 7, b - 5, 0.6, 5, Col(0x8a8a88).shade(sh)); c.R(ex + 7, b - 5, 0.6, 5, Col(0x8a8a88).shade(sh))
            c.ell(ex, b - 5.6, 11, 1.4, Col(0xf28a1e).shade(sh)); c.ell(ex, b - 8.6, 10, 1.3, Col(0x2e8a9a).shade(sh))
            c.ell(ex - 1, b - 6.3, 2.4, 0.5, Col(0x1c1a1a)); c.ell(ex + 1, b - 9.2, 2.2, 0.5, Col(0x1c1a1a))
        } else {
            // solar path lights along the walk, glowing after dark
            for k in 0..<5 {
                let lx = ex - 10 + Double(k) * 5
                c.R(lx, b - 2.6, 0.4, 2.6, Col(0x3a3a3a)); c.RR(lx - 0.8, b - 3.6, 2, 1.2, 0.4, Col(0x2a2a2a))
                if dark > 0.4 { c.glow(lx + 0.2, b - 2.8, 4, Col(0xfff2c0, 0.5 * dark), Col(0xfff2c0, 0)); c.R(lx - 0.6, b - 2.6, 1.6, 0.6, Col(0xfff2c0)) }
            }
        }
    }

    /// A second, rarer layer of camp life, so a long row of camps keeps surprising you.
    private func campExtras2(_ x: Double, _ seed: Double) {
        let b = GY + 0.5
        let sh = 1 - dark * 0.5
        let e = hashN(seed + 2621)
        let ex = x + (hashN(seed + 2622) < 0.5 ? -24.0 : 26.0)
        if e < 0.08 {
            // a cornhole game set up between camps, a bag or two on the board
            for (k, bx) in [ex - 10, ex + 10].enumerated() {
                c.poly(Col(0xd8c08a).shade(sh), [bx - 3, b, bx + 3, b, bx + 2.4, b - 3, bx - 2.4, b - 3])
                c.circ(bx, b - 2, 0.7, Col(0x1c1a1a))
                c.R(bx - 1 + Double(k), b - 1.2, 1.4, 0.6, k == 0 ? Col(0xc8281e) : Col(0x2e4a7a))
            }
        } else if e < 0.15 {
            // a bird bath, and in daylight a sparrow at the rim
            c.R(ex - 0.6, b - 4, 1.2, 4, Col(0xb8b0a0).shade(sh)); c.ell(ex, b - 4.2, 3.2, 0.9, Col(0xc8c0b0).shade(sh)); c.ell(ex, b - 4.4, 2.4, 0.5, Col(0x7ab0d0, 0.8).shade(sh))
            if dark < 0.4 { let hop = sin(NOW * 5 + seed) > 0.7 ? 0.5 : 0; c.ell(ex + 2.4, b - 5.6 - hop, 1, 0.7, Col(0x8a6a4a)); c.circ(ex + 3.2, b - 6.2 - hop, 0.5, Col(0x8a6a4a)); c.seg(ex + 3.6, b - 6.2 - hop, ex + 4.2, b - 6 - hop, 0.25, Col(0x2a2a2a)) }
        } else if e < 0.22 {
            // a ham radio vertical antenna with guy lines, a red light on top after dark
            c.R(ex, b - 26, 0.4, 26, Col(0xc8ccd0).shade(sh))
            c.seg(ex + 0.2, b - 20, ex - 8, b, 0.2, Col(0xd8d8d4, 0.6)); c.seg(ex + 0.2, b - 20, ex + 8, b, 0.2, Col(0xd8d8d4, 0.6))
            for q in 0..<3 { c.R(ex - 2, b - 24 + Double(q) * 3, 4.4, 0.3, Col(0xc8ccd0).shade(sh)) }
            if dark > 0.4 { c.circ(ex + 0.2, b - 26.4, 0.6, Col(0xff3a2a, 0.5 + 0.5 * abs(sin(NOW * 1.5)))) }
        } else if e < 0.3 {
            // two camp chairs turned to face the sunset, two neighbors in them at the end of the day
            for k in 0..<2 {
                let cx = ex + Double(k) * 7
                c.seg(cx - 2, b, cx + 1.6, b - 4, 0.5, Col(0x3a3a3e)); c.seg(cx + 2, b, cx - 1.6, b - 4, 0.5, Col(0x3a3a3e))
                c.R(cx - 2.4, b - 4.6, 4.8, 1, [Col(0x2e6a3a), Col(0x2e4a7a)][k].shade(sh)); c.R(cx - 2.6, b - 8.4, 1, 4, [Col(0x2e6a3a), Col(0x2e4a7a)][k].shade(sh))
                if g.dayT > 0.5 && g.dayT < 0.75 { seated(cx, b - 4.6, Int(seed) * 5 + k + 11, 1) }
            }
        } else if e < 0.36 {
            // a string of prayer flags from the ladder to a pole
            c.R(ex + 14, b - 12, 0.4, 12, Col(0x8a8a88).shade(sh))
            let fc = [Col(0x3a6ea5), Col(0xf4f4f0), Col(0xc8281e), Col(0x4a9a5a), Col(0xf2c14e)]
            for q in 0..<9 {
                let t = Double(q) / 9, fx = ex - 6 + t * 20, fy = b - 14 + sin(t * PI) * 3 + 2
                c.R(fx, fy, 1.6, 2 + sin(NOW * 3 + Double(q)) * 0.3, fc[q % 5].shade(sh))
            }
            c.curve(ex - 6, b - 12, ex + 4, b - 6.6, ex + 14, b - 12, 0.2, Col(0xd8d8d4, 0.6))
        } else if e < 0.39 {
            // the site marked out with a line of rocks, the way long-timers do
            for q in 0..<14 { let rx = x - 34 + Double(q) * 5; c.ell(rx, b + 2.6 + sin(Double(q)) * 0.3, 1.2, 0.6, Col(0xc8b8a0).shade(sh)); c.ell(rx - 0.3, b + 2.4, 0.5, 0.2, Col(0xf4f0e8, 0.5).shade(sh)) }
        } else if e < 0.42 {
            // café lights strung along the awning, warm after dark
            for q in 0..<10 {
                let lx = ex - 14 + Double(q) * 3.2, ly = b - 15 + abs(sin(Double(q) * 0.5)) * 1.6
                c.circ(lx, ly, 0.55, dark > 0.35 ? Col(0xffd890) : Col(0xd8d4cc).shade(sh))
                if dark > 0.35 { c.circ(lx, ly, 1.6, Col(0xffd890, 0.18 * dark)) }
            }
            c.curve(ex - 14, b - 15, ex + 1, b - 13, ex + 15, b - 15, 0.2, Col(0x2a2a2a, 0.6))
        } else if e < 0.46 {
            // the camp dog asleep in the shade, tail thumping now and then
            let fur = [Col(0x8a5a2a), Col(0x2a2420), Col(0xe8dcc8), Col(0xb08a5a), Col(0x6a6a6e)][Int(hashN(seed + 2623) * 5) % 5].shade(sh)
            c.ell(ex, b - 1.6, 4, 1.8, fur); c.circ(ex + 3.8, b - 2, 1.6, fur); c.ell(ex + 4.4, b - 1, 1.2, 0.6, fur.shade(0.9))
            c.ell(ex + 3, b - 3.2, 0.7, 1, fur.shade(0.8))
            c.seg(ex - 4, b - 1.6, ex - 6.6, b - 1.6 + (sin(NOW * 6 + seed) > 0.7 ? -1.4 : 0.6), 0.7, fur)
            c.ell(ex, b + 0.4, 5, 0.6, Col(0x000000, 0.12))
            c.ell(ex + 7, b - 0.4, 1.4, 0.6, Col(0x8a8f96)); c.ell(ex + 7, b - 0.6, 1, 0.35, Col(0x7ab0d0, 0.7))
        } else if e < 0.48 {
            // a cargo carrier on the hitch with the generator chained down, a gas can beside it
            c.R(ex - 6, b - 4.6, 12, 1, Col(0x2a2a2a)); c.R(ex - 6, b - 4.6, 0.6, 2, Col(0x2a2a2a)); c.R(ex + 5.4, b - 4.6, 0.6, 2, Col(0x2a2a2a))
            c.RR(ex - 4.4, b - 9, 6.4, 4.4, 0.6, Col(0xc8281e).shade(sh)); c.R(ex - 4.4, b - 9.6, 6.4, 0.8, Col(0x2a2a2a))
            c.seg(ex - 5, b - 7, ex + 3, b - 7, 0.3, Col(0x8a8f96))
            c.RR(ex + 2.6, b - 8, 2.6, 3.4, 0.4, Col(0xd8b020).shade(sh))
        } else if e < 0.5 {
            // a cat on the dash of the rig, or on the step
            let cx0 = ex + 2, cyy = b - 2
            let fur = [Col(0xe8a040), Col(0x2a2420), Col(0x8a8a8e)][Int(hashN(seed + 2624) * 3) % 3].shade(sh)
            c.ell(cx0, cyy, 1.8, 1.4, fur); c.circ(cx0 + 1.6, cyy - 1.4, 1, fur)
            c.poly(fur, [cx0 + 1, cyy - 2, cx0 + 1.2, cyy - 3, cx0 + 1.7, cyy - 2.2]); c.poly(fur, [cx0 + 1.8, cyy - 2.2, cx0 + 2.3, cyy - 3, cx0 + 2.5, cyy - 2])
            c.curve(cx0 - 1.6, cyy + 0.6, cx0 - 3.4, cyy, cx0 - 3 + sin(NOW * 2) * 0.5, cyy - 2, 0.5, fur)
            c.R(cx0 - 3, b - 0.4, 7, 0.6, Col(0x8a8a88).shade(sh))
        }
    }

    /// Somebody at the camp doing something: chores by day, music in the evening.
    private func campActivity(_ x: Double, _ seed: Double) {
        let b = GY + 0.5
        let e = hashN(seed + 2631)
        if e > 0.42 { return }
        let ax = x + (hashN(seed + 2632) < 0.5 ? -14.0 : 16.0)
        let lk = Int(seed * 7) % 900 + 40
        let t = g.dayT
        if t > 0.6 && t < 0.9 && e < 0.12 {
            // evening: a guitar in a camp chair, strumming
            c.seg(ax - 2, b, ax + 1.6, b - 4, 0.5, Col(0x3a3a3e)); c.seg(ax + 2, b, ax - 1.6, b - 4, 0.5, Col(0x3a3a3e)); c.R(ax - 2.4, b - 4.6, 4.8, 1, Col(0x2e4a7a))
            seated(ax, b - 4.6, lk, 1)
            let strum = sin(NOW * 9) * 0.4
            c.ell(ax + 2.6, b - 7.4, 2.2, 1.5, Col(0x9a5a2a)); c.circ(ax + 2.6, b - 7.4, 0.5, Col(0x1c1a1a))
            c.seg(ax + 4, b - 8, ax + 8, b - 11, 0.6, Col(0x6a3a1a)); c.seg(ax + 1.6, b - 7.4 + strum, ax + 2.4, b - 8.6 + strum, 0.5, Col(0xd9a37a))
            if Int(NOW * 2 + seed) % 3 == 0 { c.circ(ax + 6, b - 15 - (NOW * 2).truncatingRemainder(dividingBy: 1) * 3, 0.6, CREAM.alpha(0.6)); c.seg(ax + 6.5, b - 15.4 - (NOW * 2).truncatingRemainder(dividingBy: 1) * 3, ax + 6.5, b - 17.4 - (NOW * 2).truncatingRemainder(dividingBy: 1) * 3, 0.25, CREAM.alpha(0.6)) }
            return
        }
        if dark > 0.45 { return }
        if e < 0.1 {
            // washing the rig: a long squeegee pole working up and down the side
            person(ax, b, lk, 1, 0, false)
            let up = sin(NOW * 1.6 + seed) * 4
            c.seg(ax + 3, b - 8, ax + 9, b - 18 + up, 0.5, Col(0x8a8f96)); c.R(ax + 7.4, b - 19 + up, 3.2, 1, Col(0x2a2a2a))
            c.RR(ax - 6, b - 3, 3.4, 3, 0.6, Col(0x3a6ea5)); c.ell(ax - 4.3, b - 3, 1.4, 0.4, Col(0xffffff, 0.6))
        } else if e < 0.2 {
            // sweeping the outdoor rug
            c.R(ax - 10, b + 0.6, 20, 1.4, [Col(0x2e6a5a), Col(0xc85a3a), Col(0x3a4a8a)][Int(hashN(seed + 2633) * 3) % 3].shade(0.95))
            let sw = sin(NOW * 3 + seed) * 2.4
            person(ax + sw * 0.3, b, lk, sw > 0 ? 1 : -1, NOW * 3, false)
            c.seg(ax + 2.4, b - 7, ax + 5 + sw, b + 0.6, 0.5, Col(0x8a6a44)); c.poly(Col(0xc8a060), [ax + 3.8 + sw, b + 1, ax + 6.4 + sw, b + 1, ax + 5.6 + sw, b - 1.4, ax + 4.4 + sw, b - 1.4])
        } else if e < 0.28 {
            // up a ladder checking the roof seals
            c.seg(ax, b, ax + 4, b - 22, 0.5, Col(0xb8b8b4)); c.seg(ax + 3, b, ax + 7, b - 22, 0.5, Col(0xb8b8b4))
            for q in 0..<6 { let yy = b - 3 - Double(q) * 3.4; c.seg(ax + 0.5 + Double(q) * 0.62, yy, ax + 3.5 + Double(q) * 0.62, yy, 0.4, Col(0xb8b8b4)) }
            person(ax + 4.6, b - 12, lk, 1, 0, false)
        } else if e < 0.36 && t < 0.25 {
            // morning stretches on a yoga mat
            c.R(ax - 6, b + 0.6, 12, 1, Col(0x6a4a9a))
            let up = abs(sin(NOW * 0.8 + seed))
            if up > 0.5 { person(ax, b, lk, 1, 0, false); c.seg(ax, b - 15, ax - 1, b - 20, 0.8, Col(0xd9a37a)); c.seg(ax, b - 15, ax + 1, b - 20, 0.8, Col(0xd9a37a)) }
            else { seated(ax, b, lk, 0.4) }
        } else {
            // reading in the shade with a cold drink on the cooler
            c.seg(ax - 2, b, ax + 1.6, b - 4, 0.5, Col(0x3a3a3e)); c.seg(ax + 2, b, ax - 1.6, b - 4, 0.5, Col(0x3a3a3e)); c.R(ax - 2.4, b - 4.6, 4.8, 1, Col(0x2e6a3a))
            seated(ax, b - 4.6, lk, 1)
            c.R(ax + 2.2, b - 9.4, 2.6, 2, [Col(0xc8281e), Col(0x3a6ea5), Col(0xf2c14e)][Int(hashN(seed + 2634) * 3) % 3]); c.R(ax + 2.2, b - 9.4, 0.3, 2, Col(0xf4f4f0))
            c.RR(ax - 7, b - 3, 4.4, 3, 0.5, Col(0x2e6aa5)); c.R(ax - 7, b - 3, 4.4, 0.8, Col(0xf4f4f0)); c.RR(ax - 5.6, b - 4.6, 1, 1.6, 0.3, Col(0xc8862a))
        }
    }

    private func campDress(_ x: Double, _ seed: Double) {
        if campGone(seed) { return }
        let b = GY + 0.5
        campExtras(x, seed)
        campExtras2(x, seed)
        campActivity(x, seed)
        if hashN(seed + 1611) < 0.42 {
            // a pair of solar panels on the ground, propped toward the south sun, a cord running back to the rig
            let sxp = x + (hashN(seed + 1612) < 0.5 ? -34.0 : 34.0)
            for k in 0..<2 {
                let px = sxp + Double(k) * 5.4
                c.seg(px + 3.6, b, px + 3.2, b - 3.4, 0.4, Col(0x8a8a88))
                c.poly(Col(0x1e3a5c).shade(1 - dark * 0.4), [px - 1.4, b, px + 3.2, b - 4.2, px + 7.6, b - 4.2, px + 3.2, b])
                c.seg(px + 0.9, b - 2.1, px + 5.4, b - 2.1, 0.25, Col(0xc8d8e8, 0.7))
                c.seg(px + 1.4, b, px + 5.6, b - 4.2, 0.25, Col(0xc8d8e8, 0.7))
            }
            c.curve(sxp, b, (sxp + x) / 2, b + 1.4, x, b, 0.3, Col(0x2a2a2a, 0.7))
        }
        let odd = hashN(seed + 1613)
        if odd < 0.14 {
            // a blue water barrel and jugs
            c.RR(x - 30, b - 5, 3.4, 5, 0.8, Col(0x2e5a9a).shade(1 - dark * 0.5)); c.RR(x - 26, b - 2.4, 1.8, 2.4, 0.4, Col(0x7ab0e0).shade(1 - dark * 0.5))
        } else if odd < 0.28 {
            // a generator humming away
            c.RR(x + 16, b - 3.2, 4.4, 3.2, 0.5, Col(0xc8281e).shade(1 - dark * 0.5)); c.R(x + 16.6, b - 4, 3.2, 0.8, Col(0x2a2a2a))
        } else if odd < 0.4 {
            // a rock-ringed yard with a little cactus garden and a whirligig
            for q in 0..<6 { c.circ(x - 20 + Double(q) * 2.2, b + 0.4, 0.6, Col(0xd8d0c0).shade(1 - dark * 0.5)) }
            c.R(x - 15, b - 4, 0.3, 4, Col(0x8a8a88))
            let wa = NOW * 4 + seed
            c.seg(x - 15 + cos(wa) * 1.6, b - 4 + sin(wa) * 1.6, x - 15 - cos(wa) * 1.6, b - 4 - sin(wa) * 1.6, 0.4, Col(0xf2c14e))
            c.seg(x - 15 - sin(wa) * 1.6, b - 4 + cos(wa) * 1.6, x - 15 + sin(wa) * 1.6, b - 4 - cos(wa) * 1.6, 0.4, Col(0xd9412e))
        } else if odd < 0.5 {
            // a Starlink dish on a short pole
            c.R(x + 12, b - 7, 0.4, 7, Col(0x8a8a88)); c.poly(Col(0xeeeeea).shade(1 - dark * 0.5), [x + 10.4, b - 8.6, x + 13.8, b - 7.8, x + 13.6, b - 6.8, x + 10.2, b - 7.6])
        } else if odd < 0.6 {
            // a clothesline between two poles
            c.R(x + 30, b - 7, 0.3, 7, Col(0x8a8a88)); c.R(x + 42, b - 7, 0.3, 7, Col(0x8a8a88)); c.seg(x + 30, b - 6.8, x + 42, b - 6.8, 0.2, Col(0xeeeeee, 0.7))
            for q in 0..<4 { c.R(x + 31.4 + Double(q) * 2.6, b - 6.8, 1.8, 2.6 + Double(q % 2), [Col(0xd9412e), Col(0xf4f4f0), Col(0x3a6ea5), Col(0xf2c14e)][q].shade(1 - dark * 0.5)) }
        }
        // more camp life: a hammock slung off the rig, a picnic table set for supper, a woodpile with the axe in the stump, an exercise pen for the dog
        // through the holidays some camps put out a little lit tree, and a few a blow-up snowman that sways in the breeze
        if g.holidays && !g.inPast {
            let hk = hashN(seed + 1630)
            let hsh = 1 - dark * 0.5
            if hk < 0.3 {
                let tx = x + 26
                c.poly(Col(0x2a5a3a).shade(hsh), [tx - 3.6, b, tx, b - 9, tx + 3.6, b]); c.R(tx - 0.4, b - 0.6, 0.8, 0.8, Col(0x5a3a22))
                for q in 0..<7 {
                    let lyq = b - 1.4 - Double(q) * 1.1, lxq = tx + (q % 2 == 0 ? -1 : 1) * (3 - Double(q) * 0.4)
                    let on = sin(NOW * 3 + Double(q) + seed) > -0.3
                    c.circ(lxq, lyq, 0.45, [Col(0xff4a4a), Col(0x4a8aff), Col(0xf2d23a), Col(0x4aff7a)][q % 4].alpha(on ? 1 : 0.3))
                }
                c.poly(Col(0xf2d23a), [tx, b - 10.4, tx + 0.6, b - 9, tx - 0.6, b - 9])
                if dark > 0.3 { lights.append((tx, b - 4, 10)) }
            } else if hk < 0.38 {
                let sx0 = x + 26, sw = sin(NOW * 1.4 + seed) * 0.08
                c.save(); c.translate(sx0, b); c.rotate(sw)
                c.circ(0, -3, 3, Col(0xf4f4f0).shade(hsh)); c.circ(0, -7.6, 2.1, Col(0xf4f4f0).shade(hsh))
                c.R(-1.6, -10.6, 3.2, 1.6, Col(0x2a2a2e)); c.R(-2.2, -9.2, 4.4, 0.5, Col(0x2a2a2e)); c.R(-2, -6.2, 4, 0.8, Col(0xc8281e))
                c.circ(-0.7, -8, 0.25, INK); c.circ(0.7, -8, 0.25, INK); c.poly(Col(0xf28a1e), [0, -7.6, 1.8, -7.3, 0, -7.1])
                c.restore()
            }
        }
        let extra = hashN(seed + 1620)
        let esh = 1 - dark * 0.5
        let ex = x - 46
        if extra < 0.14 {
            c.R(ex - 6, b - 8, 0.5, 8, Col(0x6a5a4a).shade(esh)); c.R(ex + 6, b - 8, 0.5, 8, Col(0x6a5a4a).shade(esh))
            let sway = sin(NOW * 0.8 + seed) * 0.6
            c.curve(ex - 5.8, b - 7.4, ex + sway, b - 2.4, ex + 6, b - 7.4, 1.4, [Col(0xd9412e), Col(0x3a6ea5), Col(0xf2c14e)][Int(hashN(seed + 1621) * 3) % 3].shade(esh))
            c.curve(ex - 5.8, b - 7.4, ex + sway, b - 3.4, ex + 6, b - 7.4, 0.3, Col(0xf4f1ea, 0.7))
        } else if extra < 0.28 {
            c.R(ex - 6, b - 4.4, 12, 0.9, Col(0x8a6238).shade(esh)); for q in 0..<6 { c.R(ex - 6 + Double(q) * 2, b - 4.4, 1, 0.9, Col(0xc8281e, q % 2 == 0 ? 0.7 : 0.2)) }
            c.seg(ex - 4, b - 3.6, ex - 2, b, 0.5, Col(0x6a4a2e).shade(esh)); c.seg(ex + 4, b - 3.6, ex + 2, b, 0.5, Col(0x6a4a2e).shade(esh))
            c.R(ex - 7, b - 2, 14, 0.6, Col(0x7a5232).shade(esh))
            c.RR(ex - 2, b - 5.6, 1.4, 1.2, 0.3, Col(0xf4f1ea).shade(esh)); c.circ(ex + 2.4, b - 5, 0.7, Col(0xe8a050).shade(esh))
        } else if extra < 0.42 {
            for q in 0..<9 { let r = Double(q / 4), col = Double(q % 4); c.circ(ex - 4 + col * 1.9 + r * 0.9, b - 0.9 - r * 1.6, 0.9, Col(0x9a6a3e).shade(esh)); c.circ(ex - 4 + col * 1.9 + r * 0.9, b - 0.9 - r * 1.6, 0.35, Col(0xd8b07a).shade(esh)) }
            c.ell(ex + 7, b - 1, 2.2, 1, Col(0x8a6a44).shade(esh)); c.R(ex + 5, b - 2, 4, 2, Col(0x8a6a44).shade(esh)); c.ell(ex + 7, b - 2, 2, 0.6, Col(0xc8a070).shade(esh))
            c.seg(ex + 7, b - 2.4, ex + 8.6, b - 6, 0.4, Col(0x8a6238)); c.poly(Col(0x8a8f96), [ex + 6.2, b - 2.6, ex + 7.8, b - 2.2, ex + 7.4, b - 3.4])
        } else if extra < 0.52 {
            for q in 0..<6 { c.R(ex - 5 + Double(q) * 2, b - 3.4, 0.3, 3.4, Col(0x2a2a2e, 0.7)) }
            c.R(ex - 5, b - 3.4, 10.4, 0.3, Col(0x2a2a2e, 0.7)); c.R(ex - 5, b - 1.6, 10.4, 0.25, Col(0x2a2a2e, 0.5))
            c.ell(ex, b - 0.8, 2.2, 1.2, Col(0xc8a070).shade(esh)); c.circ(ex + 2, b - 1.6, 0.9, Col(0xc8a070).shade(esh)); c.RR(ex - 4, b - 0.8, 2.4, 0.8, 0.3, Col(0x3a6ea5).shade(esh))
        }
        if hashN(seed + 1601) < 0.55 {
            // flags on a telescoping pole: plenty of Stars and Stripes, a lot of maple leaves (half the LTVA is
            // Canadian in January), and the odd team or state flag
            let fx = x - 24
            c.R(fx - 0.35, b - 18, 0.7, 18, Col(0xc8c8c4).shade(1 - dark * 0.5))
            let kind = hashN(seed + 1602)
            let sd = 1 - dark * 0.5
            let wv = sin(NOW * 5 + seed) * 0.8
            func slice(_ i: Int) -> (Double, Double) { let t = Double(i) / 3; return (fx + t * 6, wv * sin(t * PI) ) }
            if kind < 0.4 {
                for i in 0..<3 {
                    let (sx, dy) = slice(i)
                    for k in 0..<7 { c.R(sx, b - 18 + Double(k) * 0.6 + dy, 2.05, 0.6, (k % 2 == 0 ? Col(0xc8281e) : Col(0xf4f4f0)).shade(sd)) }
                }
                c.R(fx, b - 18, 2.6, 2.4, Col(0x24324a).shade(sd))
            } else if kind < 0.72 {
                for i in 0..<3 {
                    let (sx, dy) = slice(i)
                    c.R(sx, b - 18 + dy, 2.05, 4.2, (i == 1 ? Col(0xf4f4f0) : Col(0xc8281e)).shade(sd))
                }
                let (lx, ldy) = slice(1)
                c.poly(Col(0xc8281e).shade(sd), [lx + 1, b - 17.2 + ldy, lx + 1.8, b - 16 + ldy, lx + 1.2, b - 15.2 + ldy, lx + 1, b - 14.6 + ldy, lx + 0.8, b - 15.2 + ldy, lx + 0.2, b - 16 + ldy])
            } else {
                let fc = [Col(0xd9412e), Col(0x3a6ea5), Col(0xf2c14e), Col(0x4f9a5a), Col(0x8a4aa8)][Int(hashN(seed + 1606) * 5) % 5].shade(sd)
                c.poly(fc, [fx, b - 18, fx + 3, b - 17.6 + wv, fx + 6, b - 18 + wv * 0.4, fx + 6, b - 14.6 + wv * 0.4, fx + 3, b - 14.4 + wv, fx, b - 14.8])
            }
        }
        // an awning rolled out over the door, a mat under it; at night some of them glow with LED strip lights
        if hashN(seed + 1607) < 0.5 {
            let ac = [Col(0x8a8f96), Col(0x6a4a3a), Col(0x2e4a6a), Col(0x5a6a4a), Col(0xd8cdb8)][Int(hashN(seed + 1608) * 5) % 5].shade(1 - dark * 0.5)
            let ax0 = x - 6, ax1 = x + 14
            c.poly(ac, [ax0, b - 15, ax1, b - 15, ax1 + 2, b - 12.4, ax0 + 2, b - 12.4])
            for q in 0..<4 { c.R(ax0 + 2 + Double(q) * 5, b - 13.2, 1.2, 0.8, ac.shade(0.8)) }
            c.seg(ax1 + 1.6, b - 12.4, ax1 + 1.6, b, 0.3, Col(0x9a9a98))
            c.R(ax0, b - 0.2, ax1 - ax0 + 2, 0.9, [Col(0x3a6a8a), Col(0x8a5a3a), Col(0x4a6a4a)][Int(hashN(seed + 1609) * 3) % 3].shade(1 - dark * 0.5))
            if dark > 0.45 && hashN(seed + 1610) < 0.6 {
                let led = [Col(0x4a8aff), Col(0xa04aff), Col(0x4affa0), Col(0xff4a6a), Col(0xffd68a)][Int(hashN(seed + 1614) * 5) % 5]
                c.R(ax0 + 2, b - 12.6, ax1 - ax0, 0.6, led)
                c.glow(x + 6, b - 8, 16, led.alpha(0.3 * dark), led.alpha(0))
            }
        }
        if g.holidays && dark > 0.3 && hashN(seed + 1616) < 0.35 {
            // a little desert Christmas: an ocotillo strung with lights
            let ox = x + 26
            let bulbs = [Col(0xff4a4a), Col(0x4aff7a), Col(0xffd040), Col(0x4a8aff)]
            for w in 0..<5 {
                let a = (Double(w) - 2) * 0.22
                c.seg(ox, b, ox + sin(a) * 14, b - cos(a) * 14, 0.4, Col(0x4a5a3a).shade(1 - dark * 0.5))
                for q in 1..<6 { let f = Double(q) / 6; c.circ(ox + sin(a) * 14 * f, b - cos(a) * 14 * f, 0.5, bulbs[(w + q) % 4].alpha(0.6 + 0.4 * sin(NOW * 3 + Double(w * 6 + q)))) }
            }
            lights.append((ox, b - 7, 12))
        }
        if g.phase == .play && g.hour() >= 17 && g.hour() < 23 && hashN(seed + 1617) < (g.holidays ? 0.22 : 0.14) {
            // a party at somebody's camp: a pop-up canopy hung with lights, music going, folks dancing
            c.save(); c.translate(x - 4, b); c.scale(0.6, 0.6)
            let cw = [Col(0xf4f4f0), Col(0x3a6ea5), Col(0xd9412e)][Int(hashN(seed + 1618) * 3) % 3].shade(1 - dark * 0.45)
            c.poly(cw, [-22, -24, 22, -24, 26, -20, -26, -20]); c.R(-22, -20, 0.8, 20, Col(0xb8b8b4)); c.R(21.2, -20, 0.8, 20, Col(0xb8b8b4))
            let bl = g.holidays ? [Col(0xff4a4a), Col(0x4aff7a), Col(0xffffff), Col(0xffd040)] : [Col(0xffd68a), Col(0xff8a6a), Col(0x8ad0ff), Col(0xb8ff8a)]
            for k in 0..<12 { let t = Double(k) / 11; c.circ(-24 + 48 * t, -19 + sin(t * PI) * 2.4, 0.9, bl[k % 4].alpha(0.5 + 0.5 * dark)) }
            c.RR(14, -8, 6, 8, 1, Col(0x2a2a2e)); c.circ(17, -5.4, 1.6, Col(0x5a5a5e))
            if g.holidays {
                // a little artificial tree under the canopy, lit up
                c.poly(Col(0x2e5a3a), [-34, 0, -26, -18, -18, 0]); c.R(-26.6, 0, 1.2, 1.4, Col(0x6a4a2e))
                for q in 0..<9 { let tq = Double(q) / 9; c.circ(-26 + (hashN(Double(q) + seed) - 0.5) * 12 * (1 - tq * 0.9), -1.5 - tq * 15, 1, [Col(0xff4a4a), Col(0xffd040), Col(0x4a8aff), Col(0xffffff)][q % 4]) }
                c.poly(Col(0xffd040), [-26, -20.4, -25, -18.4, -27, -18.4])
            }
            c.RR(-20, -6, 9, 6, 1, Col(0x2e6aa5)); c.R(-20, -6, 9, 1.4, Col(0xf4f4f0))
            for k in 0..<4 {
                let bounce = abs(sin(NOW * 6 + Double(k) * 1.3)) * 1.4
                person(-12 + Double(k) * 7.5, -bounce, 950 + Int(seed) % 40 + k, k % 2 == 0 ? 1 : -1, NOW * 7 + Double(k), true)
            }
            for k in 0..<3 {
                let t = (NOW * 0.7 + Double(k) * 0.33).truncatingRemainder(dividingBy: 1)
                let nx = 18 + sin(t * 9) * 3, ny = -12 - t * 22
                c.circ(nx, ny, 1.1, CREAM.alpha(1 - t)); c.R(nx + 0.8, ny - 4, 0.4, 4, CREAM.alpha(1 - t))
            }
            c.restore()
            if dark > 0.3 { lights.append((x - 4, b - 10, 26)) }
        }
        // after supper, a fire in a ring of rocks
        if g.phase == .play && g.hour() >= 17 && g.hour() < 22 && hashN(seed + 1615) < 0.3 {
            let fx = x - 14
            for q in 0..<6 { c.ell(fx - 3 + Double(q) * 1.2, b + 0.2, 0.7, 0.5, Col(0x8a8278)) }
            let fl = sin(NOW * 11 + seed) * 0.4
            c.poly(Col(0xff8a2a), [fx - 1.8, b, fx - 0.4, b - 3.2 - fl, fx + 0.4, b - 1.6, fx + 1.2, b - 3.8 + fl, fx + 2, b])
            c.poly(Col(0xffd060), [fx - 0.8, b, fx + 0.2, b - 2 - fl, fx + 1, b])
            c.glow(fx, b - 2, 18, Col(0xff9a40, 0.35 * dark), Col(0xff9a40, 0))
            lights.append((fx, b - 2, 14))
        }
        if hashN(seed + 1603) < 0.5 {
            let chair = [Col(0x2f6a8a), Col(0xb5452f), Col(0x3f8f6a)][Int(hashN(seed + 1604) * 3) % 3].shade(1 - dark * 0.5)
            for k in 0..<2 {
                let cx = x + 22 + Double(k) * 5
                c.seg(cx - 1.4, b, cx + 1.4, b - 2.4, 0.4, Col(0x5a5a5a)); c.seg(cx + 1.4, b, cx - 1.4, b - 2.4, 0.4, Col(0x5a5a5a))
                c.R(cx - 1.6, b - 2.8, 3.2, 0.9, chair); c.R(cx - 1.6, b - 5.4, 0.9, 2.8, chair)
            }
            if dark < 0.3 { c.R(x + 30, b - 2, 2, 2, Col(0xd8d4cc)) }
        }
        if dark > 0.3 && hashN(seed + 1605) < 0.65 {
            let bulbs = g.holidays ? [Col(0xff4a4a), Col(0x4aff7a), Col(0xffffff), Col(0xffd040)] : [Col(0xffd68a), Col(0xff8a6a), Col(0x8ad0ff), Col(0xb8ff8a)]
            for i in 0..<10 {
                let t = Double(i) / 9
                let lx = x - 14 + 34 * t, ly = b - 13 + sin(PI * t) * 3
                let bc = bulbs[((i + Int(seed)) % 4 + 4) % 4]
                c.circ(lx, ly, 2, bc.alpha(0.2 * dark)); c.circ(lx, ly, 1, bc.alpha(0.6 + 0.4 * dark))
            }
            lights.append((x + 3, b - 11, 16))
        }
    }








    /// A tapered limb: wide at the root, narrow at the tip, with a round joint.
    private func taper(_ x0: Double, _ y0: Double, _ x1: Double, _ y1: Double, _ w0: Double, _ w1: Double, _ col: Col) {
        let dx = x1 - x0, dy = y1 - y0
        let len = max(0.001, (dx * dx + dy * dy).squareRoot())
        let nx = -dy / len, ny = dx / len
        let a0 = w0 / 2, a1 = w1 / 2
        c.poly(col, [x0 + nx * a0, y0 + ny * a0, x1 + nx * a1, y1 + ny * a1, x1 - nx * a1, y1 - ny * a1, x0 - nx * a0, y0 - ny * a0])
        c.circ(x1, y1, a1, col)
    }

    /// A crooked, tapering bough that forks as it goes. With ink off it only measures, collecting the twig tips.
    private func bough(_ x: Double, _ y: Double, _ a: Double, _ len: Double, _ w: Double, _ depth: Int, _ seed: Double, _ bark: Col, _ spread: Double, _ droop: Double, _ ink: Bool, _ tips: inout [(Double, Double, Double)]) {
        let a2 = a + (hashN(seed) - 0.5) * 0.7
        let mx = x + cos(a) * len * 0.5
        let my = y + sin(a) * len * 0.5
        let ex = mx + cos(a2) * len * 0.5
        let ey = my + sin(a2) * len * 0.5
        if ink {
            taper(x, y, mx, my, w, w * 0.84, bark)
            taper(mx, my, ex, ey, w * 0.84, w * 0.7, bark)
        }
        if depth == 0 { tips.append((ex, ey, a2)); return }
        let n = hashN(seed + 1) < 0.3 ? 3 : 2
        for k in 0..<n {
            let d = Double(k)
            let f = d / Double(n - 1) - 0.5
            var na: Double = a2 + f * spread * 2 + (hashN(seed + 2 + d) - 0.5) * 0.35
            na += na > -PI / 2 ? droop : -droop
            na = max(-PI - 0.3, min(0.3, na))
            let s2 = abs(seed * 1.7 + d * 13.1 + 3).truncatingRemainder(dividingBy: 9973)
            let nl = len * (0.66 + hashN(seed + 5 + d) * 0.16)
            bough(ex, ey, na, nl, w * 0.7, depth - 1, s2, bark, spread, droop, ink, &tips)
        }
    }


    /// Foothill palo verde: a short green trunk forking low into smooth green limbs, and a wide broom of fine green twigs. Nearly leafless in winter.
    private func paloverde(_ x: Double, _ base: Double, _ seed: Double, _ s: Double = 1) {
        if x < -50 * s || x > W + 50 * s { return }
        let k = 1 - dark * 0.45
        let h = 44 * s * (0.85 + hashN(seed + 1) * 0.3)
        let bark = Col(0x7fa35c).shade(k)
        let n = 3 + Int(hashN(seed + 3) * 2)
        let y0 = base - h * 0.1
        c.ell(x + sunLean * h * 0.3, base + 0.6, h * 0.42, 1.8 * s, Col(0x000000, shadowA * 0.8))
        var tips: [(Double, Double, Double)] = []
        for i in 0..<n {
            let f = Double(i) / Double(n - 1) - 0.5
            bough(x + f * 1.5 * s, y0, -PI / 2 + f * 1.25, h * 0.24, 2.4 * s, 3, seed + Double(i) * 7.7, bark, 0.42, 0, false, &tips)
        }
        let haze = Col(0xb9c860, 0.13).shade(k)
        for t in tips { c.circ(t.0, t.1 - h * 0.03, h * 0.085, haze) }
        taper(x, base, x, y0, 3.4 * s, 2.8 * s, bark.shade(0.88))
        c.R(x - 1.7 * s, base - 0.6, 3.4 * s, 1, bark.shade(0.7))
        var unused: [(Double, Double, Double)] = []
        for i in 0..<n {
            let f = Double(i) / Double(n - 1) - 0.5
            bough(x + f * 1.5 * s, y0, -PI / 2 + f * 1.25, h * 0.24, 2.4 * s, 3, seed + Double(i) * 7.7, bark, 0.42, 0, true, &unused)
        }
        let twig = Col(0x9dba62, 0.9).shade(k)
        let nt = s > 0.7 ? 6 : 3
        let tw = 0.32 * s + 0.1
        for (i, t) in tips.enumerated() {
            let d = Double(i)
            for q in 0..<nt {
                let e = Double(q)
                let a: Double = t.2 + (e / Double(nt - 1) - 0.5) * 1.5 + (hashN(seed + d * 5 + e) - 0.5) * 0.3
                let L = h * (0.07 + hashN(seed + d * 3 + e + 9) * 0.05)
                c.seg(t.0, t.1, t.0 + cos(a) * L, t.1 + sin(a) * L, tw, twig)
            }
        }
        // in spring the whole crown goes yellow with blossom, and petals lie under the tree
        if g.day >= 75 && g.day <= 115 {
            for t in tips { c.circ(t.0, t.1 - h * 0.02, h * 0.06, Col(0xf2d23a, 0.45).shade(k)) }
            for q in 0..<10 { let e = Double(q); c.circ(x + (hashN(seed + e + 90) - 0.5) * h * 0.7, base + 0.4 + hashN(seed + e + 91) * 1.6, 0.4, Col(0xf2d23a, 0.7).shade(k)) }
        }
    }

    /// Velvet mesquite: crooked near-black trunks leaning apart, a low wide crown, thin olive leaves that hang and sway.
    private func mesquite(_ x: Double, _ base: Double, _ seed: Double, _ s: Double = 1) {
        if x < -55 * s || x > W + 55 * s { return }
        let k = 1 - dark * 0.45
        let h = 38 * s * (0.85 + hashN(seed + 1) * 0.3)
        let bark = Col(0x3e3026).shade(1 - dark * 0.35)
        let n = 2 + Int(hashN(seed + 4) * 2)
        c.ell(x + sunLean * h * 0.3, base + 0.6, h * 0.5, 1.9 * s, Col(0x000000, shadowA * 0.85))
        var tips: [(Double, Double, Double)] = []
        var unused: [(Double, Double, Double)] = []
        for pass in 0..<2 {
            if pass == 1 {
                let back = Col(0x5f6f3e, 0.5).shade(k)
                for t in tips { c.ell(t.0, t.1 + h * 0.01, h * 0.11, h * 0.06, back) }
            }
            for i in 0..<n {
                let d = Double(i)
                let f = d / Double(n - 1) - 0.5
                let a: Double = -PI / 2 + f * 1.3 + (hashN(seed + d) - 0.5) * 0.2
                if pass == 0 { bough(x + f * 5 * s, base, a, h * 0.27, 3 * s, 4, seed + d * 5.3, bark, 0.5, 0.12, false, &tips) }
                else { bough(x + f * 5 * s, base, a, h * 0.27, 3 * s, 4, seed + d * 5.3, bark, 0.5, 0.12, true, &unused) }
            }
        }
        let leaf = Col(0x76873f, 0.6).shade(k)
        let leaf2 = Col(0x8e9c52, 0.6).shade(k)
        let lw = 0.5 * s + 0.1
        c.roundCaps(true)
        for (i, t) in tips.enumerated() {
            let d = Double(i)
            c.ell(t.0 + (hashN(seed + d) - 0.5) * h * 0.06, t.1 - h * 0.02, h * 0.1, h * 0.045, i % 2 == 0 ? leaf2 : leaf)
            for q in 0..<3 {
                let e = Double(q)
                let lx = t.0 + (hashN(seed + d * 4 + e + 20) - 0.5) * h * 0.2
                let ly = t.1 + hashN(seed + d * 4 + e + 40) * h * 0.03
                let sway = sin(NOW * 1.1 + d + e) * 0.3 * s
                let drop = h * (0.05 + hashN(seed + d * 2 + e) * 0.05)
                c.seg(lx, ly, lx + (hashN(seed + d + e) - 0.5) * 1.5 * s + sway, ly + drop, lw, q % 2 == 0 ? leaf2 : leaf)
            }
        }
        // tan bean pods hanging under the twigs, and often a dark clump of desert mistletoe with its red berries
        for (i, t) in tips.enumerated() where i % 3 == 0 { c.seg(t.0, t.1 + h * 0.02, t.0 + 0.6 * s, t.1 + h * 0.09, 0.35 * s + 0.1, Col(0xc8a86a).shade(k)) }
        if hashN(seed + 60) < 0.6, let mt = tips.first {
            c.circ(mt.0, mt.1 + h * 0.05, h * 0.07, Col(0x6a4a2e, 0.85).shade(k)); c.circ(mt.0 - h * 0.02, mt.1 + h * 0.03, h * 0.022, Col(0xc85a4a, 0.8).shade(k)); c.circ(mt.0 + h * 0.03, mt.1 + h * 0.07, h * 0.022, Col(0xc85a4a, 0.8).shade(k))
        }
        c.roundCaps(false)
    }

    /// Desert ironwood: a stout grey trunk, heavy grey limbs, one dense blue-grey evergreen crown lit from above.
    private func ironwood(_ x: Double, _ base: Double, _ seed: Double, _ s: Double = 1) {
        if x < -55 * s || x > W + 55 * s { return }
        let k = 1 - dark * 0.45
        let h = 46 * s * (0.85 + hashN(seed + 1) * 0.3)
        let bark = Col(0x857e74).shade(k)
        let y0 = base - h * 0.16
        c.ell(x + sunLean * h * 0.3, base + 0.6, h * 0.42, 2 * s, Col(0x000000, shadowA * 0.9))
        var tips: [(Double, Double, Double)] = []
        var unused: [(Double, Double, Double)] = []
        for i in 0..<3 {
            let f = Double(i) - 1
            bough(x + f * 1.2 * s, y0, -PI / 2 + f * 0.55, h * 0.2, 3 * s, 3, seed + Double(i) * 6.1, bark, 0.36, 0, false, &tips)
        }
        taper(x, base, x, base - h * 0.17, 4.6 * s, 3.6 * s, bark.shade(0.85))
        for i in 0..<3 {
            let f = Double(i) - 1
            bough(x + f * 1.2 * s, y0, -PI / 2 + f * 0.55, h * 0.2, 3 * s, 3, seed + Double(i) * 6.1, bark, 0.36, 0, true, &unused)
        }
        let under = Col(0x4a5a52).shade(k)
        let mid = Col(0x66786c).shade(k)
        let top = Col(0x84968a).shade(k)
        let r = h * 0.11
        var mx = 0.0, my = 0.0
        for t in tips { mx += t.0; my += t.1 }
        mx /= Double(max(1, tips.count)); my /= Double(max(1, tips.count))
        c.ell(mx, my + r * 0.3, h * 0.3, h * 0.17, under)
        for t in tips { c.circ(t.0, t.1 + r * 0.35, r, under) }
        for t in tips { c.circ(t.0 + (mx - t.0) * 0.45 - r * 0.2, t.1 + (my - t.1) * 0.45 - r * 0.2, r * 0.85, mid) }
        for (i, t) in tips.enumerated() { c.circ(t.0 - r * 0.2 + (hashN(seed + Double(i)) - 0.5) * r * 0.5, t.1 - r * 0.15, r * 0.8, mid) }
        for (i, t) in tips.enumerated() where hashN(seed + Double(i) + 50) < 0.6 { c.circ(t.0 - r * 0.35, t.1 - r * 0.5, r * 0.42, top) }
        // a phainopepla, glossy black with a ragged crest, perched on top where it can watch its mistletoe
        if hashN(seed + 70) < 0.5 && dark < 0.5 {
            let py = my - h * 0.16
            c.ell(mx, py, 1.4 * s, 0.9 * s, INK); c.circ(mx + 1.1 * s, py - 0.8 * s, 0.6 * s, INK)
            c.seg(mx + 1 * s, py - 1.2 * s, mx + 0.6 * s, py - 2.2 * s, 0.3, INK); c.seg(mx - 1.2 * s, py + 0.2 * s, mx - 3 * s, py + 0.8 * s, 0.5 * s, INK)
            c.circ(mx + 1.3 * s, py - 0.9 * s, 0.18 * s, Col(0xd8282e))
        }
    }

    /// Fremont cottonwood by the river: a pale trunk, big bare limbs in winter, the last gold leaves hanging on.
    private func cottonwood(_ x: Double, _ base: Double, _ seed: Double) {
        if x < -60 || x > W + 60 { return }
        let k = 1 - dark * 0.45
        let h = 58 + hashN(seed + 7) * 20
        let bark = Col(0xa39686).shade(k)
        var tips: [(Double, Double, Double)] = []
        taper(x, base, x + 1, base - h * 0.3, 5.5, 4.2, bark.shade(0.9))
        for i in 0..<3 {
            let f = Double(i) - 1
            bough(x + 1, base - h * 0.3, -PI / 2 + f * 0.6, h * 0.2, 3.4, 3, seed + Double(i) * 4.1, bark, 0.4, 0, true, &tips)
        }
        let gold = Col(0xd9b23c, 0.8).shade(k)
        let twig = bark.shade(1.1)
        // a long shadow, gold leaves letting go and drifting down, more of them lying in the dirt underneath
        c.ell(x + sunLean * h * 0.3, base + 0.6, h * 0.34, 2, Col(0x000000, shadowA * 0.8))
        for q in 0..<5 {
            let e = Double(q)
            let p = (NOW * 0.12 + hashN(seed + e + 80)).truncatingRemainder(dividingBy: 1)
            c.R(x - 14 + hashN(seed + e + 81) * 30 + sin(NOW * 2 + e) * 2, base - h * 0.8 * (1 - p), 0.9, 0.6, gold)
        }
        for q in 0..<9 { let e = Double(q); c.R(x - 16 + hashN(seed + e + 84) * 34, base + 0.2 + hashN(seed + e + 85) * 1.8, 0.9, 0.5, gold) }
        for (i, t) in tips.enumerated() {
            let d = Double(i)
            for q in 0..<4 {
                let a = t.2 + (Double(q) / 3 - 0.5) * 1.4
                c.seg(t.0, t.1, t.0 + cos(a) * h * 0.06, t.1 + sin(a) * h * 0.06, 0.3, twig)
            }
            if hashN(seed + d * 3) < 0.45 {
                for q in 0..<3 {
                    let e = Double(q)
                    c.circ(t.0 + (hashN(seed + d + e) - 0.5) * 5, t.1 + (hashN(seed + d + e + 9) - 0.5) * 5, 0.9, gold)
                }
            }
        }
    }

    /// Beavertail prickly pear: a low clump, barely ankle high, of blue-grey pads each about the size of a hand. No flowers till spring.
    private func beavertail(_ x: Double, _ base: Double, _ seed: Double) {
        if x < -16 || x > W + 16 { return }
        let lit = clampD(1 - dark, 0.3, 1)
        let padC = Col.mix(Col(0x7f9c98), Col(0x8c7f9c), hashN(seed + 4) * 0.5).shade(0.55 + 0.45 * lit)
        let n = 4 + Int(hashN(seed) * 4)
        let wid = 2.2 + hashN(seed + 7) * 2.2
        var pads: [(Double, Double, Double, Double)] = []
        for i in 0..<n {
            let d = Double(i)
            let f = d / Double(n - 1) - 0.5
            let pa: Double = f * 1.7 + (hashN(seed + d + 1) - 0.5) * 0.5
            let pl: Double = 2.9 + hashN(seed + d + 2) * 0.9
            pads.append((x + f * wid * 2, base + 0.4, pa, pl))
        }
        let ground = pads
        for (i, p) in ground.enumerated() where hashN(seed + Double(i) + 11) < 0.7 {
            let qx: Double = p.0 + sin(p.2) * p.3 * 0.9
            let qy: Double = p.1 - cos(p.2) * p.3 * 0.9
            let qa: Double = p.2 + (hashN(seed + Double(i) + 12) - 0.5) * 1.2
            pads.append((qx, qy, qa, p.3 * 0.85))
        }
        c.ell(x, base + 0.6, wid + 2, 0.9, Col(0x000000, 0.12))
        for (i, p) in pads.enumerated() {
            pad(p.0, p.1, p.2, p.3, padC.shade(0.78), false)
            pad(p.0 - 0.12, p.1 - 0.1, p.2, p.3 * 0.9, padC.shade(0.95 + Double(i % 3) * 0.05), true)
        }
        // from March the pads carry magenta flowers on their rims, gold at the heart
        if g.day >= 60 && g.day <= 110 {
            for (i, p) in pads.enumerated() where i % 2 == 0 {
                let fx = p.0 + sin(p.2) * p.3, fy = p.1 - cos(p.2) * p.3
                c.circ(fx, fy, 0.9, Col(0xe0408a).shade(0.6 + 0.4 * lit)); c.circ(fx, fy, 0.35, Col(0xf2d23a).shade(0.6 + 0.4 * lit))
            }
        }
    }
    /// One pad: egg-shaped, narrow at the joint, with a few red-brown glochid dots.
    private func pad(_ x: Double, _ y: Double, _ a: Double, _ L: Double, _ col: Col, _ dots: Bool) {
        let ca = cos(a), sa = sin(a)
        var right: [Double] = []
        var left: [Double] = []
        for i in 0...8 {
            let t = Double(i) / 8
            let sn: Double = max(0, sin(PI * (0.12 + 0.88 * t)))
            let hw: Double = i == 8 ? 0 : L * 0.42 * pow(sn, 0.8) * (0.55 + 0.45 * t)
            let py: Double = -t * L
            right += [x + hw * ca - py * sa, y + hw * sa + py * ca]
            left = [x - hw * ca - py * sa, y - hw * sa + py * ca] + left
        }
        c.poly(col, right + left)
        if !dots { return }
        let gl = Col(0x6a3e2e, 0.6)
        for r in 0..<2 {
            for q in 0..<2 {
                let px: Double = (Double(q) - 0.5) * L * 0.3
                let py: Double = -L * (0.38 + Double(r) * 0.26)
                c.circ(x + px * ca - py * sa, y + px * sa + py * ca, 0.14, gl)
            }
        }
    }


    /// Creosote: an open vase of thin grey stems with small dark olive leaves toward the tips.
    private func creosote(_ x: Double, _ base: Double, _ seed: Double) {
        if x < -24 || x > W + 24 { return }
        let k = 1 - dark * 0.35
        let stem = Col(0x6e6658).shade(k)
        let leaf = Col(0x55682f).shade(k)
        let leaf2 = Col(0x6c7d3a).shade(k)
        c.ell(x + sunLean * 4, base + 0.4, 9, 1.2, Col(0x000000, shadowA * 0.7))
        let n = 11 + Int(hashN(seed) * 5)
        for i in 0..<n {
            let f = Double(i) / Double(n - 1) - 0.5
            let m = seed + Double(i) * 3.1
            let h = 9 + hashN(m + 1) * 8
            let sx: Double = x + f * 3
            let ex: Double = x + f * h * 1.5 + (hashN(m) - 0.5) * 3
            let ey: Double = base - h * (1 - abs(f) * 0.5)
            c.curve(sx, base, x + f * 5, base - h * 0.5, ex, ey, 0.4, stem)
            for q in 0..<5 {
                let e = Double(q)
                let t = 0.45 + e * 0.13
                let lx: Double = sx + (ex - sx) * t + (hashN(m + e) - 0.5) * 2.4
                let ly: Double = base + (ey - base) * t + (hashN(m + e + 7) - 0.5) * 2
                c.circ(lx, ly, 0.75 + hashN(m + e + 3) * 0.5, (i + q) % 2 == 0 ? leaf2 : leaf)
            }
        }
        // small yellow flowers in spring; the rest of the winter, the fuzzy white seed balls they leave
        let inFlower = g.day >= 48 && g.day <= 110
        for q in 0..<8 {
            let e = Double(q)
            let fx = x + (hashN(seed + e * 2.3 + 40) - 0.5) * 16, fy = base - 5 - hashN(seed + e * 1.7 + 41) * 9
            c.circ(fx, fy, 0.5, (inFlower ? Col(0xf2d23a) : Col(0xe8e4d4, 0.8)).shade(k))
        }
    }
    /// Brittlebush: a low silver-grey mound.
    private func brittlebush(_ x: Double, _ base: Double, _ seed: Double) {
        if x < -12 || x > W + 12 { return }
        let k = 1 - dark * 0.35
        let r = 4 + hashN(seed) * 2.5
        c.ell(x + sunLean * 2, base + 0.3, r * 1.1, 0.9, Col(0x000000, shadowA * 0.7))
        for i in 0..<9 {
            let a = PI + Double(i) / 8 * PI
            c.circ(x + cos(a) * r * 0.75, base - 1 + sin(a) * r * 0.55, r * 0.42, (i % 2 == 0 ? Col(0xb4bca6) : Col(0x9fa890)).shade(k))
        }
        c.ell(x, base - 0.6, r * 0.9, r * 0.4, Col(0xa9b29a).shade(k))
        // silver leaves catching the light, and thin stalks standing over the mound: yellow daisies in season, dry heads the rest of the time
        c.ell(x - r * 0.25, base - r * 0.5, r * 0.4, r * 0.2, Col(0xc8d0bc, 0.7).shade(k))
        let inBloom = g.day >= 40 && g.day <= 110
        for i in 0..<6 {
            let e = Double(i)
            let fx = x + (e - 2.5) * r * 0.3 + (hashN(seed + e) - 0.5), fy = base - r * 0.9 - 2 - hashN(seed + e + 5) * 3
            c.seg(x + (e - 2.5) * r * 0.2, base - r * 0.5, fx, fy, 0.25, Col(0x8a8a6a).shade(k))
            if inBloom { c.circ(fx, fy, 0.9, Col(0xf2cc2e).shade(k)); c.circ(fx, fy, 0.35, Col(0xc8862a).shade(k)) }
            else { c.circ(fx, fy, 0.4, Col(0x8a7a5a).shade(k)) }
        }
    }
    /// Ocotillo: a spray of long thorny grey-green canes. Bare in winter; no flowers till spring.
    private func ocotillo(_ x: Double, _ base: Double, _ seed: Double) {
        if x < -30 || x > W + 30 { return }
        let k = 1 - dark * 0.35
        let c1 = Col(0x7c7f62).shade(k)
        let c2 = Col(0x5f6a4c).shade(k)
        let n = 9 + Int(hashN(seed) * 5)
        c.ell(x + sunLean * 5, base + 0.4, 7, 1, Col(0x000000, shadowA * 0.6))
        let ocBloom = g.day >= 55 && g.day <= 110
        let ocLeaf = g.afterRain > 0
        c.roundCaps(true)
        for i in 0..<n {
            let f = Double(i) / Double(n - 1) - 0.5
            let m = seed + Double(i) * 5.7
            let h = 24 + hashN(m + 1) * 16
            let lean: Double = f * h * 0.75 + (hashN(m) - 0.5) * 3
            let wob: Double = (hashN(m + 3) - 0.5) * 5
            let sx: Double = x + f * 2.4
            c.curve(sx, base, sx + lean * 0.2 + wob, base - h * 0.55, x + lean, base - h, 0.75, i % 2 == 0 ? c2 : c1)
            // thorn nodes up each cane, green with leaves for a while after rain; a red flame of flowers at the tip in spring
            for q in 1..<6 {
                let tq = Double(q) / 6, uq = 1 - tq
                let nx = uq * uq * sx + 2 * uq * tq * (sx + lean * 0.2 + wob) + tq * tq * (x + lean)
                let ny = uq * uq * base + 2 * uq * tq * (base - h * 0.55) + tq * tq * (base - h)
                c.circ(nx, ny, ocLeaf ? 0.7 : 0.45, ocLeaf ? Col(0x5a9a3a).shade(k) : c2.shade(0.78))
            }
            if ocBloom { c.seg(x + lean, base - h, x + lean + f * 2.4, base - h - 3, 1.1, Col(0xe2452a).shade(k)) }
        }
        c.roundCaps(false)
    }
    /// Compass barrel: a ribbed column leaning toward the sun, red spines down the ribs, a ring of yellow fruit on top.
    private func barrel(_ x: Double, _ base: Double, _ s: Double, _ seed: Double) {
        if x < -20 || x > W + 20 { return }
        let k = 1 - dark * 0.35
        let h = (7 + hashN(seed + 1) * 5) * s
        let w = 4.6 * s
        let lean = (hashN(seed + 2) - 0.3) * 1.4 * s
        let body = Col(0x5d8454).shade(k)
        let tx = x + lean * 0.5
        let ty = base - h + w * 0.3
        c.ell(x + sunLean * 3, base + 0.3, w * 0.8, 0.8, Col(0x000000, shadowA * 0.7))
        c.poly(body, [x - w / 2, base, tx - w / 2, ty, tx + w / 2, ty, x + w / 2, base])
        c.ell(tx, ty, w / 2, w * 0.36, body)
        c.ell(x, base, w / 2, 0.8, body.shade(0.8))
        let spine = Col(0xc8525a, 0.75).shade(k)
        for i in 0..<5 {
            let fx = (Double(i) / 4 - 0.5) * w * 0.82
            c.seg(x + fx, base - 0.4, tx + fx, base - h + w * 0.18, 0.35 * s, spine)
        }
        // lit on one side, shaded on the other, with clusters of pale spines up each rib
        c.poly(Col(0xffffff, 0.1), [x - w / 2, base, tx - w / 2, ty, tx - w * 0.2, ty, x - w * 0.2, base])
        c.poly(Col(0x000000, 0.12), [x + w * 0.25, base, tx + w * 0.25, ty, tx + w / 2, ty, x + w / 2, base])
        for q in 1..<4 {
            let v = Double(q) / 4
            let yy = base - (h - w * 0.3) * v, xx = x + lean * 0.5 * v
            for i in 0..<5 {
                let fx = (Double(i) / 4 - 0.5) * w * 0.82
                c.seg(xx + fx - 0.5 * s, yy, xx + fx + 0.5 * s, yy, 0.25 * s, Col(0xf0d0c0, 0.7).shade(k))
            }
        }
        c.ell(tx, base - h + w * 0.1, w * 0.36, w * 0.16, Col(0xd8a868).shade(k))
        for i in 0..<3 { c.circ(tx + (Double(i) - 1) * w * 0.2, base - h + w * 0.02, 0.5 * s, Col(0xe8c83a).shade(k)) }
    }
    /// California fan palm: a stout ringed trunk, a skirt of dead thatch, a round crown of fan leaves.
    /// A palm, one of three kinds that grow around Quartzsite, each its own height and build:
    /// California fan palm (stout, a long brown skirt of dead fronds), Mexican fan palm (very tall and skinny, a small
    /// crown up top) and date palm (feather fronds arching out, a cross-hatched trunk, dates hanging in winter).
    private func palm(_ x: Double, _ base: Double, _ h0: Double, _ seed: Double) {
        if x < -50 || x > W + 50 { return }
        defer {
            if g.holidays && dark > 0.3 && !g.inPast && hashN(seed + 3300) < 0.6 {
                // a palm wrapped in lights for the holidays, the way half of Quartzsite does it
                let lc = [Col(0xffffff), Col(0x4a8aff), Col(0xff4a4a), Col(0x4aff7a)][Int(hashN(seed + 3301) * 4) % 4]
                var t = 0.0
                while t < 0.82 {
                    let yy = base - h0 * t, xx = x + sin(t * 40) * 1.6
                    c.circ(xx, yy, 1.8, lc.alpha(0.18)); c.circ(xx, yy, 0.9, lc.alpha(0.7 + 0.3 * sin(NOW * 4 + t * 30)))
                    t += 0.035
                }
                lights.append((x, base - h0 * 0.4, 18))
            }
        }
        if abs(sunLean) > 0.15 {
            let len = h0 * abs(sunLean) * 1.1 * (sunLean < 0 ? -1 : 1)
            c.poly(Col(0x000000, shadowA * 0.7), [x - 1, base + 0.2, x + 1, base + 0.2, x + len + 0.6, base + 1.4, x + len - 0.6, base + 1.4])
            c.ell(x + len, base + 1.4, 5 + abs(sunLean) * 3, 0.8, Col(0x000000, shadowA * 0.7))
        }
        let k = 1 - dark * 0.4
        // only the native California fan palm before modern times; date and Mexican fan palms came with the town
        let kind = g.inPast ? 0 : Int(hashN(seed + 41) * 100) % 3
        let girth = 0.8 + hashN(seed + 43) * 0.45
        var h = h0 * (0.78 + hashN(seed + 42) * 0.44)
        if kind == 1 { h *= 1.35 } else if kind == 2 { h *= 0.85 }
        let lean = (hashN(seed + 3) - 0.5) * (kind == 1 ? 14 : 6)
        let trunk = (kind == 2 ? Col(0x8a6a48) : Col(0x7a6450)).shade(k * (0.9 + hashN(seed + 44) * 0.2))
        let tx = x + lean, ty = base - h
        let w0 = (kind == 0 ? 5.4 : kind == 1 ? 2.8 : 4.0) * girth, w1 = (kind == 0 ? 4.2 : kind == 1 ? 1.9 : 3.4) * girth
        if kind == 1 {
            // a slight S-bend to the tall skinny ones
            let mx = x + lean * 0.35 + (hashN(seed + 45) - 0.5) * 4, my = base - h * 0.5
            taper(x, base, mx, my, w0, (w0 + w1) / 2, trunk); taper(mx, my, tx, ty + 6, (w0 + w1) / 2, w1, trunk)
        } else {
            taper(x, base, tx, ty + 8, w0, w1, trunk)
        }
        let step = kind == 2 ? 3.2 : 5.0
        for i in 0..<Int(h / step) {
            let d = Double(i), f = d * step / h
            let rx = x + lean * f, ry = base - 3 - d * step
            let rw = w0 + (w1 - w0) * f
            if kind == 2 {
                c.seg(rx - rw / 2, ry, rx + rw / 2, ry - 2.4, 0.4, trunk.shade(0.72)); c.seg(rx - rw / 2, ry - 2.4, rx + rw / 2, ry, 0.4, trunk.shade(0.72))
            } else {
                c.R(rx - rw / 2, ry, rw, 0.5, trunk.shade(0.75))
            }
        }
        let leaf = Col(kind == 2 ? 0x6a8a58 : 0x55803e).shade(k)
        let leaf2 = Col(kind == 2 ? 0x7a9a64 : 0x6a9448).shade(k)
        if kind == 2 {
            // date palm: long feather fronds arching out and down
            for i in 0..<12 {
                let d = Double(i)
                let a: Double = -PI * 1.08 + d * PI * 1.16 / 11 + sin(NOW * 1.1 + seed + d) * 0.03
                let r = (14 + hashN(seed + d) * 5) * girth
                let ex = tx + cos(a) * r, ey = ty + sin(a) * r * 0.7 + 7 + abs(cos(a)) * 5
                let cx = tx + cos(a) * r * 0.55, cy = ty + sin(a) * r * 0.75 - 2
                c.curve(tx, ty, cx, cy, ex, ey, 0.6, leaf.shade(0.8))
                for q in 1..<8 {
                    let t = Double(q) / 8
                    let px = (1 - t) * (1 - t) * tx + 2 * (1 - t) * t * cx + t * t * ex
                    let py = (1 - t) * (1 - t) * ty + 2 * (1 - t) * t * cy + t * t * ey
                    let ln = 3.4 * (1 - t * 0.5)
                    c.seg(px, py, px - ln * 0.5, py + ln, 0.45, i % 2 == 0 ? leaf2 : leaf)
                    c.seg(px, py, px + ln * 0.5, py + ln * 0.8, 0.45, i % 2 == 0 ? leaf : leaf2)
                }
            }
            if hashN(seed + 47) < 0.6 {
                for q in 0..<2 { let dx = (q == 0 ? -3.0 : 3.0); c.seg(tx + dx * 0.4, ty + 2, tx + dx, ty + 9, 0.5, Col(0xc8902e).shade(k)); c.ell(tx + dx, ty + 10.5, 2, 2.8, Col(0xb5651d).shade(k)) }
            }
            return
        }
        // the skirt of dead fronds: long and full on the California fans, a short trimmed collar on the Mexican ones
        let thatch = Col(0xa8946a).shade(k * (0.92 + hashN(seed + 46) * 0.16))
        let sk = kind == 0 ? (10 + h * (0.12 + hashN(seed + 48) * 0.25)) : (3 + hashN(seed + 48) * 4)
        let sw = (kind == 0 ? 4.6 : 2.6) * girth
        c.poly(thatch, [tx - sw * 0.55, ty + 1, tx + sw * 0.55, ty + 1, tx + sw, ty + sk * 0.8, tx + sw * 0.5, ty + sk, tx - sw * 0.5, ty + sk, tx - sw, ty + sk * 0.8])
        for i in 0..<6 {
            let d = Double(i)
            c.seg(tx - sw * 0.8 + d * sw * 0.32, ty + 4, tx - sw * 0.9 + d * sw * 0.36, ty + sk - 1, 0.35, thatch.shade(0.75))
        }
        let n = kind == 0 ? 13 : 9
        let rr = (kind == 0 ? 10.5 : 7.0) * (0.9 + girth * 0.15)
        for i in 0..<n {
            let d = Double(i)
            let a: Double = -PI * 1.05 + d * PI * 1.1 / Double(n - 1) + sin(NOW * 1.2 + seed + d) * 0.03
            let r = rr + hashN(seed + d) * 3
            let fx: Double = tx + cos(a) * r
            let fy: Double = ty + sin(a) * r * 0.8 + (sin(a) > -0.4 ? 2.5 : 0)
            c.seg(tx, ty, fx, fy, 0.6, leaf.shade(0.8))
            var pts: [Double] = [tx + (fx - tx) * 0.5, ty + (fy - ty) * 0.5]
            let fan = kind == 0 ? 6.2 : 4.6
            for q in 0..<7 {
                let b = a + (Double(q) / 6 - 0.5) * 1.5
                pts.append(fx + cos(b) * fan); pts.append(fy + sin(b) * fan)
            }
            c.poly(i % 2 == 0 ? leaf2 : leaf, pts)
            // the fan palms' white threads hanging off the leaf edges, and a sunlit rib down each fan
            if kind != 2 {
                c.seg(fx - cos(a) * 1.5, fy - sin(a) * 1.5, fx + cos(a) * fan * 0.8, fy + sin(a) * fan * 0.8, 0.3, leaf.shade(1.35))
                for q in 0..<3 { let tx2 = fx + cos(a + (Double(q) - 1) * 0.5) * fan; let ty2 = fy + sin(a + (Double(q) - 1) * 0.5) * fan; c.seg(tx2, ty2, tx2 + 0.3, ty2 + 2.4, 0.15, Col(0xf4f0e4, 0.6)) }
            }
        }
    }

    /// Palm Canyon in the Kofa: a jagged volcanic wall with one narrow shadowed slot, the palms green in its throat.
    private func canyonWall(_ cx: Double) {
        let k = 1 - dark * 0.6
        let wall = Col(0x8a6450).shade(k)
        c.poly(wall, [cx - 330, GY + 1, cx - 300, GY - 48, cx - 250, GY - 62, cx - 200, GY - 54, cx - 150, GY - 70, cx - 90, GY - 60, cx - 44, GY - 74, cx - 27, GY - 67, cx - 18, GY - 57, cx - 9, GY - 70, cx + 40, GY - 64, cx + 90, GY - 72, cx + 150, GY - 56, cx + 210, GY - 66, cx + 270, GY - 50, cx + 340, GY + 1])
        // lit and shaded faces, and the bedding in the rock
        c.poly(wall.shade(1.1), [cx - 150, GY - 70, cx - 90, GY - 60, cx - 110, GY - 20, cx - 170, GY - 24])
        c.poly(wall.shade(0.88), [cx + 90, GY - 72, cx + 150, GY - 56, cx + 130, GY - 18, cx + 70, GY - 22])
        for i in 0..<9 {
            let d = Double(i) + 2000
            c.R(cx - 300 + hashN(d) * 600, GY - 52 + hashN(d + 1) * 30, 14 + hashN(d + 2) * 16, 0.6, wall.shade(0.84))
        }
        // talus at the foot of the wall
        c.poly(wall.shade(1.14), [cx - 330, GY + 1, cx - 290, GY - 14, cx - 120, GY - 18, cx - 40, GY - 12, cx + 60, GY - 18, cx + 240, GY - 13, cx + 340, GY + 1])
        // the slot
        let shadow = Col(0x3e2c26).shade(1 - dark * 0.5)
        c.poly(shadow, [cx - 27, GY - 67, cx - 18, GY - 57, cx - 9, GY - 70, cx - 13, GY - 34, cx - 17, GY - 15, cx - 22, GY - 34])
        c.poly(shadow.shade(1.35), [cx - 18, GY - 57, cx - 9, GY - 70, cx - 13, GY - 34, cx - 17, GY - 15])
        for i in 0..<5 {
            let d = Double(i)
            let px = cx - 21 + d * 1.9
            let py = GY - 30 - Double(i % 2) * 5 - d
            c.R(px - 0.35, py, 0.7, 6, Col(0x6a5040).shade(k))
            c.R(px - 0.8, py, 1.6, 2.2, Col(0xa8946a).shade(k))
            c.dome(px, py + 0.4, 2.3, Col(0x5a8a40).shade(1 - dark * 0.5))
        }
        // desert varnish streaking down the cliff from the rim, lit ledges, lichen, a lit rim line, and a raven on a ledge
        for i in 0..<16 {
            let vd = Double(i) + 2100
            let vx = cx - 290 + hashN(vd) * 580
            if abs(vx - cx + 18) < 14 { continue }
            c.R(vx, GY - 62 + hashN(vd + 1) * 10, 1 + hashN(vd + 2) * 2.4, 12 + hashN(vd + 3) * 22, Col(0x2a1a14, 0.2).shade(k))
        }
        for i in 0..<6 {
            let ld = Double(i) + 2200
            let lx = cx - 270 + hashN(ld) * 540, ly = GY - 46 + hashN(ld + 1) * 24
            c.R(lx, ly, 10 + hashN(ld + 2) * 10, 0.7, wall.shade(1.3)); c.R(lx, ly + 0.7, 10 + hashN(ld + 2) * 10, 1.4, wall.shade(0.7))
        }
        for i in 0..<10 { let ld = Double(i) + 2300; c.ell(cx - 260 + hashN(ld) * 520, GY - 40 + hashN(ld + 1) * 30, 1.6, 1, (i % 2 == 0 ? Col(0xd8a040) : Col(0xa8b060)).alpha(0.5).shade(k)) }
        if dark < 0.5 {
            let rx = cx + 104, ry = GY - 44
            c.ell(rx, ry, 1.8, 1.1, INK); c.circ(rx + 1.5, ry - 0.9, 0.8, INK); c.seg(rx + 2.1, ry - 0.8, rx + 3.3, ry - 0.5, 0.45, INK); c.poly(INK, [rx - 1.4, ry, rx - 3.4, ry + 0.6, rx - 1.2, ry + 0.8])
        }
        // the wash spilling out of the canyon mouth
        c.poly(Col(0xe2c898, 0.55).shade(k), [cx - 19, GY - 15, cx - 15, GY - 15, cx + 2, GY + 1, cx - 40, GY + 1])
    }

    /// A mountain range with some form to it: shaded faces falling away from every peak, a ridge line, and haze where it meets the desert floor.
    private func massif(_ pts: [Double], _ col: Col) {
        c.poly(col, pts)
        let n = pts.count / 2
        if n < 3 { return }
        for i in 1..<(n - 1) {
            let px = pts[i * 2], py = pts[i * 2 + 1]
            let lx = pts[i * 2 - 2], ly = pts[i * 2 - 1]
            let rx = pts[i * 2 + 2], ry = pts[i * 2 + 3]
            if py >= ly || py >= ry { continue }
            // the shaded side, with a spur running down from the peak
            c.poly(col.shade(0.9), [px, py, rx, ry, rx - (rx - px) * 0.1, GY + 1, px + (rx - px) * 0.45, GY + 1])
            c.poly(col.shade(1.05), [px, py, px - (px - lx) * 0.45, py + (ly - py) * 0.5, px - (px - lx) * 0.35, GY + 1, px + (rx - px) * 0.12, GY + 1])
            c.seg(px, py, px + (rx - px) * 0.18, py + (GY - py) * 0.4, 0.4, col.shade(0.8).alpha(0.6))
        }
        var lo = pts[0], hi = pts[0]
        for i in 0..<n { lo = min(lo, pts[i * 2]); hi = max(hi, pts[i * 2]) }
        // rock texture: gullies running down from the crest, ledges and banding across the faces, scree at the foot
        func crest(_ x: Double) -> Double {
            for i in 0..<(n - 1) {
                let ax = pts[i * 2], bx = pts[i * 2 + 2]
                if x >= ax && x <= bx && bx > ax { return pts[i * 2 + 1] + (pts[i * 2 + 3] - pts[i * 2 + 1]) * (x - ax) / (bx - ax) }
            }
            return GY
        }
        if hi - lo > 40 && hi > 0 && lo < W {
            let cnt = Int((hi - lo) / 15)
            for k in 0..<cnt {
                let d = Double(k)
                let x = lo + (d + hashN(d + lo * 0.01 + 8600)) * (hi - lo) / Double(cnt)
                if x < -10 || x > W + 10 { continue }
                let top = crest(x)
                let room = GY - top
                if room < 6 { continue }
                let hk = hashN(d * 1.9 + lo * 0.013 + 8610)
                if hk < 0.4 {
                    let lean = (hashN(d + 8620) - 0.5) * 8
                    c.seg(x, top + 1.5, x + lean, top + room * (0.25 + hk * 0.6), 0.6, col.shade(0.78).alpha(0.6))
                    c.seg(x + 0.8, top + 2, x + lean + 0.8, top + room * (0.2 + hk * 0.6), 0.25, col.shade(1.12).alpha(0.6))
                } else if hk < 0.75 {
                    let y = top + room * (0.2 + hashN(d + 8630) * 0.65)
                    let len = 5 + hashN(d + 8640) * 12
                    c.seg(x - len / 2, y, x + len / 2, y + (hashN(d + 8650) - 0.5) * 1.6, 0.8, col.shade(0.72))
                    c.seg(x - len / 2, y - 0.6, x + len / 2, y - 0.6 + (hashN(d + 8650) - 0.5) * 1.6, 0.25, col.shade(1.18))
                } else {
                    let y = GY - hashN(d + 8660) * min(room * 0.3, 8)
                    let r = 1 + hashN(d + 8670) * 2.2
                    c.poly(col.shade(0.72), [x - r, y + r * 0.5, x - r * 0.5, y - r * 0.6, x + r * 0.5, y - r * 0.7, x + r, y + r * 0.5])
                    c.poly(col.shade(1.2), [x - r * 0.5, y - r * 0.6, x + r * 0.5, y - r * 0.7, x, y])
                }
            }
        }
        let haze = Col(0xe6c8a0).shade(1 - dark * 0.6)
        c.vfill(lo, GY - 22, hi - lo, 23, [(0, haze.alpha(0)), (1, haze.alpha(0.42))])
        // air between you and the range: the base fades into haze, the crest catches the light,
        // so a range reads as far-off mountains instead of a painted cliff
        var top = GY
        for i in 0..<n { top = min(top, pts[i * 2 + 1]) }
        let hz = Col.mix(col, Col(0xe8d8c8), 0.6)
        c.polyShade(pts, top, GY + 1, [(0, Col(0xfff0d8, 0.12 * (1 - dark))), (0.2, hz.alpha(0.08 * (1 - dark * 0.5))), (1, hz.alpha(0.6 * (1 - dark * 0.5)))])
        if dark < 0.7 {
            for i in 0..<(n - 1) {
                let ax = pts[i * 2], ay = pts[i * 2 + 1], bx = pts[i * 2 + 2], by = pts[i * 2 + 3]
                if ay > GY - 4 && by > GY - 4 { continue }
                c.seg(ax, ay + 0.4, bx, by + 0.4, 0.9, col.shade(1.28).alpha(0.55 * (1 - dark)))
            }
        }
    }

    /// Teddy bear cholla: a dark trunk carrying a rounded, fuzzy head of short stubby joints, pale straw on top and
    /// darker underneath, glowing where the sun catches the spines. Dropped joints litter the ground around it.
    private func cholla(_ x: Double, _ base: Double, _ s: Double, _ seed: Double) {
        if x < -30 * s || x > W + 30 * s { return }
        let lit = clampD(1 - dark, 0.3, 1)
        let dead = Col(0x2a201a).shade(1 - dark * 0.3)
        c.ell(x + sunLean * 4 * s, base + 0.6, 7 * s, 1 * s, Col(0x000000, shadowA * 0.7))
        for i in 0..<6 {
            let d = Double(i)
            c.ell(x + (hashN(seed + d + 60) - 0.5) * 18 * s, base + 0.5, 1.2 * s, 0.7 * s, Col(0xa89a62).shade(0.5 + 0.5 * lit))
        }
        let th = (7 + hashN(seed + 1) * 4) * s
        taper(x, base, x + 0.3 * s, base - th, 2.4 * s, 1.9 * s, dead)
        let cx = x + 0.3 * s
        let cy = base - th - 3.2 * s
        let n = 16 + Int(hashN(seed + 2) * 8)
        var js: [(Double, Double, Double, Double, Double)] = []
        for i in 0..<n {
            let d = Double(i)
            let a = hashN(seed + d * 1.7 + 10) * PI * 2
            let rr = hashN(seed + d * 2.3 + 11).squareRoot()
            let ox = cos(a) * rr * 5.2 * s
            let oy = sin(a) * rr * 4.2 * s
            let dir = atan2(oy - 0.5 * s, ox)
            let L = (1.5 + hashN(seed + d + 30)) * s
            js.append((cx + ox, cy + oy, cx + ox + cos(dir) * L, cy + oy + sin(dir) * L * 0.9, oy))
        }
        js.sort { $0.4 > $1.4 }
        c.roundCaps(true)
        let halo = Col(0xfff3c4, 0.16 * lit)
        for j in js { c.seg(j.0, j.1, j.2, j.3, 3.3 * s, halo) }
        for j in js {
            let t = clampD((j.4 / (4.2 * s) + 1) / 2, 0, 1)
            c.seg(j.0, j.1, j.2, j.3, 2.1 * s, Col.mix(Col(0xd9d08c), Col(0x7c7440), t).shade(0.5 + 0.5 * lit))
        }
        let spine = Col(0xf6ebb8, 0.7 * lit)
        for (i, j) in js.enumerated() {
            let t = clampD((j.4 / (4.2 * s) + 1) / 2, 0, 1)
            if t < 0.75 { c.seg(j.0 - 0.3 * s, j.1 - 0.35 * s, j.2 - 0.3 * s, j.3 - 0.35 * s, 0.8 * s, Col(0xfffbe0, 0.6 * (1 - t) * lit)) }
            let mx = (j.0 + j.2) / 2, my = (j.1 + j.3) / 2
            for q in 0..<5 {
                let a = hashN(seed + Double(i * 5 + q) + 70) * PI * 2
                c.seg(mx + cos(a) * s, my + sin(a) * s, mx + cos(a) * 1.9 * s, my + sin(a) * 1.9 * s, 0.22 * s, spine)
            }
        }
        c.roundCaps(false)
    }

    /// One saguaro column: a little fuller through the middle, pleated with alternating shadowed and sunlit ribs.
    private func sagColumn(_ x: Double, _ y0: Double, _ y1: Double, _ w: Double, _ body: Col, _ detail: Bool, _ flat: Bool) {
        let top = y1 + w / 2
        var right: [Double] = []
        var left: [Double] = []
        for i in 0...8 {
            let t = Double(i) / 8
            let ww = w / 2 * (0.9 + 0.14 * sin(PI * t))
            let yy = y0 + (top - y0) * t
            right += [x + ww, yy]
            left = [x - ww, yy] + left
        }
        c.poly(body, right + left)
        c.ell(x, top, w / 2 * 0.9, w / 2, body)
        if !flat { c.circ(x, y0, w / 2 * 0.9, body) }
        if detail {
            let nr = max(3, Int(w / 1.1))
            for i in 0..<nr {
                let rx = x - w * 0.45 + w * 0.9 * (Double(i) + 0.5) / Double(nr)
                c.R(rx - 0.18, y1 + w * 0.4, 0.36, y0 - y1 - w * 0.4, i % 2 == 0 ? SAGD.alpha(0.6) : Col(0xa9c88a, 0.35))
            }
            c.R(x - w * 0.42, y1 + w * 0.5, 0.5, y0 - y1 - w * 0.5, Col(0xe4f0bc, 0.4))
            c.R(x + w * 0.3, y1 + w * 0.5, w * 0.14, y0 - y1 - w * 0.5, Col(0x24402a, 0.25))
        }
    }
    /// Saguaro: young ones are plain spears; old ones grow arms at different heights, most curving up, now and then one drooping.
    /// A corky brown base, and sometimes a woodpecker hole.
    private func saguaro(_ x: Double, _ base: Double, _ h: Double, _ seed: Double, _ col: Col, _ detail: Bool) {
        if x < -50 || x > W + 50 { return }
        if detail && base >= GY - 1 && abs(sunLean) > 0.15 {
            let len = h * abs(sunLean) * 1.1 * (sunLean < 0 ? -1 : 1)
            c.poly(Col(0x000000, shadowA * 0.8), [x - 1.6, base + 0.2, x + 1.6, base + 0.2, x + len + 0.8, base + 1.6, x + len - 0.8, base + 1.6])
        }
        let w = max(1.6, h < 70 ? min(7.5, h * 0.13 + 1.2) : h * 0.15)
        let body = detail ? col.shade(1 - dark * 0.35) : col
        let arms = h < 12 ? 0 : (h < 44 ? Int(hashN(seed + 11) * 2.4 + 0.6) : 1 + Int(hashN(seed + 11) * 3.6))
        let flip = Int(hashN(seed + 5) * 2)
        c.roundCaps(true)
        for i in 0..<arms {
            let n = seed + Double(i) * 17
            let side = (i + flip) % 2 == 0 ? -1.0 : 1.0
            let ay = base - h * (0.34 + hashN(n + 2) * 0.28)
            let reach = w * (1.2 + hashN(n + 3) * 0.7)
            let ah = h * (0.14 + hashN(n + 4) * 0.26)
            let aw = w * (0.58 + hashN(n + 6) * 0.14)
            let ax = x + side * reach
            if hashN(n + 7) < 0.12 {
                c.curve(x, ay, ax, ay, ax + side * reach * 0.3, ay + reach * 0.7, aw, body)
            } else {
                c.curve(x, ay, ax, ay + reach * 0.15, ax, ay - reach * 0.9, aw, body)
                sagColumn(ax, ay - reach * 0.8, ay - reach * 0.9 - ah, aw, body, detail, false)
            }
        }
        c.roundCaps(false)
        sagColumn(x, base + 1, base - h, w, body, detail, true)
        if detail {
            c.poly(Col(0x6a5a3e, 0.75).shade(1 - dark * 0.35), [x - w * 0.46, base + 1, x - w * 0.46, base - h * 0.07, x - w * 0.2, base - h * 0.1, x + w * 0.1, base - h * 0.06, x + w * 0.46, base - h * 0.09, x + w * 0.46, base + 1])
            if h > 40 && hashN(seed + 21) < 0.5 { c.ell(x + w * 0.1, base - h * 0.7, 0.7, 0.9, Col(0x1a241a)) }
            // spine clusters catching the light down the ribs, and from late spring a crown of white blossoms
            var sy0 = base - h + w
            while sy0 < base - h * 0.12 {
                c.circ(x - w * 0.22, sy0, 0.22, Col(0xf4f0d8, 0.55 * (1 - dark * 0.5))); c.circ(x + w * 0.12, sy0 + 1.2, 0.22, Col(0xf4f0d8, 0.4 * (1 - dark * 0.5)))
                sy0 += 2.4
            }
            if g.day >= 95 {
                for q in 0..<4 {
                    let fa = PI + Double(q + 1) / 5 * PI
                    let bx0 = x + cos(fa) * w * 0.42, by0 = base - h + w * 0.3 + sin(fa) * w * 0.3
                    c.circ(bx0, by0, 0.8, Col(0xfbf8ee)); c.circ(bx0, by0, 0.3, Col(0xf2d23a))
                }
            }
            // more old woodpecker holes higher up, and now and then a Gila woodpecker clinging by one
            if h > 50 && hashN(seed + 22) < 0.5 { c.ell(x - w * 0.2, base - h * 0.82, 0.6, 0.8, Col(0x1a241a)); c.ell(x + w * 0.25, base - h * 0.55, 0.6, 0.8, Col(0x1a241a)) }
            if h > 46 && hashN(seed + 24) < 0.18 && dark < 0.5 {
                let wy = base - h * 0.62
                c.ell(x + w * 0.5 + 1, wy, 1.1, 1.8, Col(0xc8b090)); c.R(x + w * 0.5 + 0.4, wy - 1.6, 1.2, 1.4, Col(0x3a3a38))
                c.R(x + w * 0.5 + 0.6, wy - 2.4, 0.6, 0.6, Col(0xd8282e))
            }
            // a red-tailed hawk on the very top of a tall one, watching the flats
            if h > 52 && hashN(seed + 23) < 0.14 && dark < 0.55 {
                let hy = base - h - 1
                let look = sin(NOW * 0.4 + seed) > 0 ? 1.0 : -1.0
                c.ell(x, hy - 2.6, 1.8, 3, Col(0x6a4a30)); c.ell(x, hy - 1.8, 1.1, 2, Col(0xe8dcc8))
                c.circ(x + look * 0.4, hy - 5.6, 1.2, Col(0x5a3e28)); c.poly(Col(0xf2c14e), [x + look * 1.4, hy - 5.8, x + look * 2.4, hy - 5.4, x + look * 1.4, hy - 5])
                c.R(x - 1, hy - 0.4, 2, 1.4, Col(0xb84a2a))
            }
        }
    }

    /// A bouncing arrow that says what to do, for the first time you meet something you can use.
    private func tapArrow(_ x: Double, _ y: Double, _ words: String) {
        let b = abs(sin(NOW * 4)) * 4
        // a spot on the ground where it points, a dark edge so it reads on any background, a lit side
        c.ell(x, y + 0.6, 3.2 - b * 0.3, 0.8, Col(0x000000, 0.22))
        c.R(x - 2, y - 14.6 - b, 4, 7.2, Col(0x3a2810, 0.8))
        c.poly(Col(0x3a2810, 0.8), [x - 5.4, y - 8.5 - b, x + 5.4, y - 8.5 - b, x, y - 0.2 - b])
        c.R(x - 1.4, y - 14 - b, 2.8, 6.6, GOLD)
        c.poly(GOLD, [x - 4.4, y - 8 - b, x + 4.4, y - 8 - b, x, y - 1 - b])
        c.R(x - 1.4, y - 14 - b, 0.9, 6.6, Col(0xfff4c0, 0.7))
        c.poly(Col(0xfff4c0, 0.5), [x - 4.4, y - 8 - b, x - 1.4, y - 8 - b, x, y - 1 - b])
        g.text(words, x, y - 19 - b, 4.8, GOLD, bold: true, plate: true)
    }

    /// What stops you at each end of a place: boulders, a wire fence, a closed road or a work site.
    /// The west end of Main Street, past Carl's Jr.: the on-ramp up to westbound I-10, the freeway itself with trucks
    /// on it, and across it the truck stop at Exit 17 (Like's, the game's joke name).
    private func mainWestEnd(_ x: Double) {
        if x < -260 || x > W + 60 { return }
        let sd = 1 - dark * 0.5
        // open desert where the town stops, so nothing from the row of stores shows through
        c.vfill(x - 400, GY - 34, 470, 34, [(0, Col(0xd8bc90, 0).shade(sd)), (0.4, Col(0xd2b488).shade(sd)), (1, Col(0xd2b488).shade(sd))])
        // across the freeway: the truck stop, small with distance
        let tx = x + 6
        c.R(tx - 1, GY - 74, 2, 60, Col(0x8a8a88).shade(sd))
        c.RR(tx - 17, GY - 90, 34, 17, 1.5, Col(0xf2c418).shade(1 - dark * 0.3))
        g.text("LIKE'S", tx, GY - 84, 5, Col(0xc8281e), bold: true)
        g.text("TRAVEL STOP", tx, GY - 77.6, 2.4, Col(0xc8281e), bold: true)
        c.R(tx - 70, GY - 30, 60, 2.6, Col(0xf4f4f0).shade(sd)); c.R(tx - 70, GY - 27.4, 60, 1, Col(0xf2c418).shade(sd))
        for q in 0..<5 { c.R(tx - 66 + Double(q) * 13, GY - 27, 0.9, 10, Col(0xb8b8b4).shade(sd)) }
        c.R(tx - 120, GY - 26, 40, 9, Col(0xe6dcc8).shade(sd)); c.R(tx - 120, GY - 27, 40, 1.4, Col(0xc8281e).shade(sd))
        for q in 0..<3 {
            let sx = tx - 220 + Double(q) * 30
            c.R(sx, GY - 28, 24, 10, [Col(0xf4f4f0), Col(0xc8c8c4), Col(0x2e4a7a)][q].shade(sd)); c.RR(sx + 24.6, GY - 26, 6, 8, 1, [Col(0xc8281e), Col(0x2a2a2e), Col(0xf4f4f0)][q].shade(sd))
        }
        // the freeway, a little higher than Main Street, with trucks going by
        c.R(x - 400, GY - 18, 470, 5, Col(0x6a6a6e).shade(sd)); c.R(x - 400, GY - 18.6, 470, 0.8, Col(0xb8b8b4).shade(sd))
        for q in 0..<3 {
            let dirq = q % 2 == 0 ? 1.0 : -1.0
            let span = 700.0
            var tw = (NOW * (40 + Double(q) * 9) + Double(q) * 230).truncatingRemainder(dividingBy: span)
            if dirq < 0 { tw = span - tw }
            let tx2 = x - 420 + tw
            if tx2 < x + 60 {
                c.R(tx2 - 15, GY - 25, 22, 7, [Col(0xf4f4f0), Col(0xc8c8c4), Col(0x8a2a24)][q].shade(sd))
                c.RR(dirq > 0 ? tx2 + 7.4 : tx2 - 21, GY - 24, 5.4, 6, 0.8, [Col(0x2e4a7a), Col(0xc8281e), Col(0x2a2a2e)][q].shade(sd))
            }
        }
        // the on-ramp climbing west off Main Street onto the freeway, with its guardrail
        let asphalt = Col(0x5a5a5e).shade(sd)
        c.poly(asphalt, [x + 56, GY + 22, x + 56, GY + 1, x - 10, GY - 9, x - 200, GY - 13, x - 200, GY - 8, x - 10, GY - 4, x + 30, GY + 22])
        c.poly(Col(0xb8b8b4).shade(sd), [x + 56, GY + 1, x - 10, GY - 9, x - 200, GY - 13, x - 200, GY - 12, x - 10, GY - 8, x + 56, GY + 2])
        var gp = x - 190.0
        while gp < x + 54 { let t = (x + 56 - gp) / 66; c.R(gp, GY + 1 - min(1, t) * 10 - 2.6, 0.8, 2.6, Col(0x8a8a88).shade(sd)); gp += 7 }
        // the big green sign
        c.R(x + 33, GY - 44, 1.4, 45, Col(0x8a8a88).shade(sd)); c.R(x + 53, GY - 44, 1.4, 45, Col(0x8a8a88).shade(sd))
        c.RR(x + 24, GY - 62, 40, 20, 1.6, Col(0x1e6a3a).shade(1 - dark * 0.3)); c.RR(x + 25, GY - 61, 38, 18, 1.2, Col(0x1e6a3a).shade(1 - dark * 0.3))
        c.R(x + 25.4, GY - 60.6, 37.2, 0.5, Col(0xf4f4f0, 0.8))
        c.poly(Col(0x2a4a9a).shade(1 - dark * 0.3), [x + 28, GY - 58, x + 36, GY - 58, x + 36, GY - 52, x + 32, GY - 49, x + 28, GY - 52])
        c.R(x + 28, GY - 58, 8, 1.6, Col(0xc8281e).shade(1 - dark * 0.3))
        g.text("10", x + 32, GY - 54, 3, CREAM, bold: true)
        g.text("WEST", x + 50, GY - 56, 3.4, CREAM, bold: true)
        g.text("Blythe", x + 44, GY - 49.4, 3.4, CREAM, bold: true)
        c.poly(CREAM.shade(1 - dark * 0.3), [x + 56, GY - 46, x + 61, GY - 49, x + 61, GY - 43])
    }
    private func edgeBlock(_ x: Double, _ kind: Int, _ flipX: Double) {
        if x < -60 || x > W + 60 { return }
        let k = 1 - dark * 0.45
        switch kind {
        case 0:
            let rk = Col(0x7a6250).shade(k)
            c.ell(x, GY - 5, 12, 9, rk); c.ell(x + flipX * 13, GY - 3, 9, 6, rk.shade(0.88)); c.ell(x - flipX * 10, GY - 2, 7, 4.6, rk.shade(1.1))
            c.ell(x - 3, GY - 9, 7, 3.4, rk.shade(1.2)); c.ell(x + flipX * 20, GY - 1, 4, 2.6, rk.shade(0.8))
        case 1:
            let post = Col(0x6a5a48).shade(k)
            for i in 0..<5 { let px = x - 24 + Double(i) * 12; c.R(px, GY - 13, 1.2, 14, post) }
            for i in 0..<3 { c.R(x - 24, GY - 11 + Double(i) * 3.6, 49, 0.4, Col(0x8a8a88)) }
            c.RR(x - 11, GY - 22, 22, 9, 1, Col(0xf4f1ea).shade(k))
            g.text("PRIVATE LAND", x, GY - 19.4, 2.4, REDC, bold: true)
            g.text("NO ENTRY", x, GY - 16, 2.2, INK)
        case 2:
            for i in 0..<2 {
                let bx = x - 12 + Double(i) * 24
                c.seg(bx - 4, GY, bx, GY - 11, 0.9, Col(0x8a8a88)); c.seg(bx + 4, GY, bx, GY - 11, 0.9, Col(0x8a8a88))
            }
            for r in 0..<2 {
                let by = GY - 12 + Double(r) * 5
                c.R(x - 18, by, 36, 3, Col(0xf4f1ea).shade(k))
                for q in 0..<6 { c.poly(Col(0xe2742e).shade(k), [x - 18 + Double(q) * 6, by + 3, x - 15 + Double(q) * 6, by + 3, x - 12 + Double(q) * 6, by, x - 15 + Double(q) * 6, by]) }
            }
            c.RR(x - 12, GY - 23, 24, 8, 1, Col(0xe2742e).shade(k))
            g.text("ROAD CLOSED", x, GY - 19, 2.6, INK, bold: true)
            for i in 0..<2 { let cx = x + flipX * (24 + Double(i) * 8); c.poly(Col(0xe2742e).shade(k), [cx - 2, GY, cx + 2, GY, cx, GY - 6]); c.R(cx - 1.4, GY - 3.4, 2.8, 1, Col(0xf4f1ea)) }
        default:
            // a work site: a dirt pile, barrels and a small excavator
            c.poly(Col(0xb48a5a).shade(k), [x - 26, GY, x - 12, GY - 12, x + 2, GY])
            let yel = Col(0xe8b020).shade(k)
            c.R(x + 4, GY - 4, 20, 4, Col(0x2a2624)); c.RR(x + 8, GY - 13, 12, 9, 1, yel); c.RR(x + 14, GY - 12, 5, 4, 0.6, GLASS)
            c.seg(x + 9, GY - 11, x - 2, GY - 20, 2, yel); c.seg(x - 2, GY - 20, x - 8, GY - 10, 1.6, yel)
            c.poly(Col(0x3a3634), [x - 10, GY - 10, x - 5, GY - 10, x - 8, GY - 6])
            for i in 0..<2 { let bx = x + flipX * 34 + Double(i) * 6; c.RR(bx - 2, GY - 7, 4, 7, 1, Col(0xe2742e).shade(k)); c.R(bx - 2, GY - 5, 4, 1, Col(0xf4f1ea)); c.R(bx - 2, GY - 2.6, 4, 1, Col(0xf4f1ea)) }
        }
    }

    /// Life on the hills behind: scattered small rocks, a few outcrops, a dirt track winding across, and far-off campers.
    private func hillDetail(_ par: Double, _ seed: Double, _ base: Double, _ amp: Double, _ col: Col) {
        let rockC = col.shade(0.76)
        let track = Col(0xe8d0a8, 0.42).shade(1 - dark * 0.5)
        var px = -6.0
        var lastY = 0.0
        var have = false
        while px <= W + 6 {
            let wx = px + cam * par
            let top = ridgeY(wx, seed, base, amp)
            let room = GY - top
            if room > 7 {
                let y = top + room * (0.5 + 0.22 * sin(wx * 0.021 + seed))
                if have { c.seg(px - 6, lastY, px, y, 0.6, track) }
                lastY = y; have = true
            } else { have = false }
            px += 6
        }
        // far saguaros standing on the slopes, and boulders with a lit top
        var sn = floor((cam * par - 20) / 23)
        while sn * 23 < cam * par + W + 20 {
            let wx2 = sn * 23 + hashN(sn + seed * 7 + 8100) * 20
            let px2 = wx2 - cam * par
            let top2 = ridgeY(wx2, seed, base, amp)
            let room2 = GY - top2
            if room2 > 10 && hashN(sn + seed + 8110) < 0.5 {
                let y = top2 + room2 * (0.25 + hashN(sn + 8120) * 0.6)
                let hh = 2 + hashN(sn + 8130) * 2.6
                if hashN(sn + 8140) < 0.6 {
                    c.R(px2 - 0.3, y - hh, 0.6, hh, col.shade(0.62)); c.R(px2 - 1.4, y - hh * 0.7, 0.4, hh * 0.35, col.shade(0.62)); c.R(px2 - 1.4, y - hh * 0.4, 1.2, 0.4, col.shade(0.62))
                } else {
                    c.ell(px2, y, 1.2, 0.7, rockC); c.ell(px2 - 0.3, y - 0.3, 0.7, 0.3, col.shade(1.15))
                }
            }
            sn += 1
        }
        // a second track lower down, switchbacks climbing toward the ridge, and somebody raising dust on the main one
        px = -6.0; have = false
        while px <= W + 6 {
            let wx = px + cam * par
            let top = ridgeY(wx, seed, base, amp)
            let room = GY - top
            if room > 12 {
                let y = top + room * (0.8 + 0.1 * sin(wx * 0.017 + seed * 2))
                if have { c.seg(px - 6, lastY, px, y, 0.5, track) }
                lastY = y; have = true
            } else { have = false }
            px += 6
        }
        var zn = floor((cam * par - 80) / 150)
        while zn * 150 < cam * par + W + 80 {
            let wx = zn * 150 + hashN(zn + seed * 5 + 6100) * 90
            let top = ridgeY(wx, seed, base, amp)
            let room = GY - top
            if room > 14 {
                let sx = wx - cam * par
                var y = top + room * 0.5
                var xx = sx
                for q in 0..<4 {
                    let nx = sx + (q % 2 == 0 ? 9.0 : -7.0), ny = y - room * 0.1
                    c.seg(xx, y, nx, ny, 0.5, track)
                    xx = nx; y = ny
                }
            }
            zn += 1
        }
        if !g.inPast && g.phase == .play && dark < 0.6 {
            let span = W + 60
            let vx = (NOW * (5 + par * 10) + seed * 53).truncatingRemainder(dividingBy: span) - 30
            let wx = vx + cam * par
            let top = ridgeY(wx, seed, base, amp)
            let room = GY - top
            if room > 7 {
                let y = top + room * (0.5 + 0.22 * sin(wx * 0.021 + seed))
                for q in 0..<4 { c.circ(vx - 2 - Double(q) * 2.4, y - 0.4 - Double(q) * 0.3, 0.8 + Double(q) * 0.5, Col(0xe8d0a8, 0.3 - Double(q) * 0.06)) }
                c.RR(vx - 1.4, y - 1.5, 2.8, 1.3, 0.3, Col(0xc8281e).shade(1 - dark * 0.5))
            }
        }
        // In the busy places the hills themselves are camped solid: little knots of rigs on every bench, trucks and
        // trailers, tents, flags, smoke by day and fires and lit windows by night.
        let busyAreas: [Area] = [.ltva, .dome, .scaddan, .plomosa, .hijolly, .roadrunner, .tyson, .main]
        if busyAreas.contains(g.area) && !g.inPast && g.phase == .play {
            let sc = par < 0.2 ? 0.7 : 1.0
            let sh2 = 1 - dark * 0.5
            let paints: [Col] = [Col(0xe8e2d4), Col(0xe8e2d4), Col(0xd8cdb8), Col(0xc8b48a), Col(0xc4c6c8), Col(0x5a5a5e), Col(0x8a2e2a), Col(0x2e4a6a), Col(0xa8b49a)]
            var cn = floor((cam * par - 40) / 24)
            while cn * 24 < cam * par + W + 40 {
                let ck = hashN(cn * 1.9 + seed * 7 + 6200)
                let cwx = cn * 24 + ck * 12
                cn += 1
                if ck < 0.18 { continue }
                let ctop = ridgeY(cwx, seed, base, amp)
                let croom = GY - ctop
                if croom < 7 { continue }
                let bench = 0.3 + hashN(cn + seed * 3 + 6210) * 0.6
                let cnt = 2 + Int(hashN(cn + seed + 6220) * 5)
                for j in 0..<cnt {
                    let d = Double(j)
                    let wx = cwx + (d - Double(cnt) / 2) * 5.6 * sc + (hashN(cn * 3 + d + 6230) - 0.5) * 2
                    let top = ridgeY(wx, seed, base, amp)
                    let room = GY - top
                    if room < 5 { continue }
                    let y = top + room * min(0.95, bench + (hashN(cn + d + 6240) - 0.5) * 0.12)
                    let sx = wx - cam * par
                    if sx < -8 || sx > W + 8 { continue }
                    let hv = hashN(cn * 5 + d + seed + 6250)
                    let col = paints[Int(hv * 90) % 9].shade(sh2)
                    c.ell(sx, y + 0.3 * sc, 2.6 * sc, 0.5 * sc, Col(0x000000, 0.16))
                    if hv < 0.16 {
                        // a tent
                        c.poly([Col(0xd9772e), Col(0x3f8f8a), Col(0x8a9a4a)][Int(hv * 60) % 3].shade(sh2), [sx - 1.6 * sc, y, sx, y - 2.2 * sc, sx + 1.6 * sc, y])
                    } else if hv < 0.42 {
                        // a trailer and the truck that pulled it
                        c.RR(sx - 2.6 * sc, y - 2.1 * sc, 3.8 * sc, 2 * sc, 0.4 * sc, col); c.R(sx - 2 * sc, y - 1.7 * sc, 1 * sc, 0.6 * sc, Col(0x3a4a5a)); c.R(sx - 2.6 * sc, y - 1 * sc, 3.8 * sc, 0.25 * sc, col.shade(0.7))
                        c.RR(sx + 1.6 * sc, y - 1.2 * sc, 2.4 * sc, 1.1 * sc, 0.3 * sc, paints[Int(hv * 500) % 9].shade(sh2 * 0.9)); c.R(sx + 2.6 * sc, y - 1.9 * sc, 1 * sc, 0.8 * sc, paints[Int(hv * 500) % 9].shade(sh2 * 0.9))
                        c.circ(sx - 1 * sc, y, 0.4 * sc, Col(0x1a1614)); c.circ(sx + 2.2 * sc, y, 0.4 * sc, Col(0x1a1614)); c.circ(sx + 3.5 * sc, y, 0.4 * sc, Col(0x1a1614))
                    } else {
                        // a motorhome or van
                        let long = hv > 0.7
                        let w2 = (long ? 4.8 : 3.4) * sc
                        c.RR(sx - w2 / 2, y - (long ? 2.4 : 1.9) * sc, w2, (long ? 2.3 : 1.8) * sc, 0.4 * sc, col)
                        c.R(sx - w2 / 2 + 0.5 * sc, y - (long ? 2 : 1.6) * sc, w2 * 0.3, 0.6 * sc, Col(0x3a4a5a)); c.R(sx + w2 * 0.1, y - (long ? 2 : 1.6) * sc, w2 * 0.25, 0.6 * sc, Col(0x3a4a5a))
                        c.R(sx - w2 / 2, y - 1.1 * sc, w2, 0.25 * sc, [Col(0x2f7f86), Col(0x8a3030), Col(0xc8742e), Col(0x2e4a7a)][Int(hv * 40) % 4].shade(sh2))
                        c.circ(sx - w2 * 0.28, y, 0.4 * sc, Col(0x1a1614)); c.circ(sx + w2 * 0.28, y, 0.4 * sc, Col(0x1a1614))
                        if hv > 0.86 { c.poly(Col(0xd8c8a0).shade(sh2), [sx - w2 / 2, y - 2.2 * sc, sx - w2 / 2 - 2 * sc, y - 1.5 * sc, sx - w2 / 2, y - 1.6 * sc]) }
                    }
                    if dark > 0.45 {
                        c.R(sx - 0.8 * sc, y - 1.6 * sc, 0.8 * sc, 0.5 * sc, Col(0xffd68a, 0.9))
                    }
                }
                let csx = cwx - cam * par
                let cy = ctop + croom * min(0.95, bench) + 0.4
                if hashN(cn + seed + 6260) < 0.5 { c.R(csx - 0.1, cy - 5 * sc, 0.2, 5 * sc, Col(0xc8c8c4)); c.poly([Col(0xd9412e), Col(0x2e4a7a), Col(0xf2c14e)][Int(ck * 30) % 3], [csx, cy - 5 * sc, csx + 1.8 * sc, cy - 4.6 * sc + sin(NOW * 4 + cwx) * 0.2, csx, cy - 4.1 * sc]) }
                if dark > 0.45 {
                    c.glow(csx + 1.5, cy, 3.2 * sc, Col(0xff9a40, 0.5 + 0.2 * sin(NOW * 6 + cwx)), Col(0xff9a40, 0)); c.circ(csx + 1.5, cy - 0.2, 0.45 * sc, Col(0xffd080))
                } else if hashN(cn + seed + 6270) < 0.35 {
                    for q in 0..<4 { let u = (NOW * 0.12 + Double(q) / 4 + ck).truncatingRemainder(dividingBy: 1); c.circ(csx + 1.5 + u * 3, cy - u * 7 * sc, (0.4 + u * 1.3) * sc, Col(0xe8e0d8, (1 - u) * 0.28)) }
                }
                // people standing about
                for q in 0..<2 { let px = csx - 3 + Double(q) * 7 * sc + hashN(cn + Double(q) + 6280) * 2; c.R(px - 0.15 * sc, cy - 1.3 * sc, 0.35 * sc, 1.3 * sc, [Col(0x3a6ea5), Col(0xb5452f), Col(0x4a8a4a), Col(0xe8e2d4)][(Int(ck * 50) + q) % 4].shade(sh2)); c.circ(px, cy - 1.6 * sc, 0.28 * sc, Col(0xc89a7a).shade(sh2)) }
            }
        }
        var n = floor((cam * par - 10) / 9)
        while n * 9 < cam * par + W + 10 {
            let wx = n * 9 + hashN(n + seed * 31 + 6000) * 9
            let sx = wx - cam * par
            let top = ridgeY(wx, seed, base, amp)
            let room = GY - top
            if room > 4 {
                let y = top + 1.5 + hashN(n + seed * 17 + 6010) * (room - 3)
                let kind = hashN(n + seed * 13 + 6020)
                if kind > 0.93 {
                    c.poly(rockC, [sx - 4, y + 1, sx - 2.4, y - 2.6, sx + 0.6, y - 3.4, sx + 3.6, y - 1.4, sx + 4.6, y + 1])
                    c.poly(rockC.shade(1.25), [sx - 2.4, y - 2.6, sx + 0.6, y - 3.4, sx + 0.2, y - 1.6])
                } else if kind > 0.64 && !g.inPast && g.phase == .play && abs(ridgeY(wx + 4, seed, base, amp) - ridgeY(wx - 4, seed, base, amp)) < 1.5 {
                    let hv = hashN(n + seed * 11 + 6030)
                    if hv < 0.3 {
                        // a trailer with its truck
                        c.RR(sx + 2.2, y - 1.2, 2.4, 1.2, 0.3, [Col(0x3a3a3e), Col(0x8a2a24), Col(0x2e4a6a)][Int(hv * 10) % 3].shade(1 - dark * 0.5))
                    } else if hv < 0.45 {
                        c.poly(Col(0xd9772e).shade(1 - dark * 0.5), [sx + 2.4, y, sx + 3.6, y - 1.6, sx + 4.8, y])
                    }
                    if hv > 0.8 { c.R(sx - 3.2, y - 3.4, 0.2, 3.4, Col(0xc8c8c4)); c.R(sx - 3.2, y - 3.4, 1.2, 0.7, Col(0xd9412e)) }
                    c.RR(sx - 1.8, y - 1.6, 3.6, 1.6, 0.4, (hv > 0.6 ? Col(0xc8bca4) : Col(0xddd6c6)).shade(1 - dark * 0.5))
                    c.R(sx - 1, y - 1.3, 1.2, 0.6, Col(0x3a4a5a))
                    c.circ(sx - 0.9, y + 0.1, 0.35, Col(0x1a1614)); c.circ(sx + 0.9, y + 0.1, 0.35, Col(0x1a1614))
                    if dark > 0.5 { c.circ(sx + 2.6, y - 0.2, 0.5, Col(0xffb050, 0.9)) }
                } else {
                    c.ell(sx, y, 0.5 + kind * 0.7, 0.35 + kind * 0.35, rockC)
                }
            }
            n += 1
        }
    }

    /// A tow vehicle in local units, nose to the right.
    private func towTruck(_ x0: Double, _ col: Col, _ suv: Bool) {
        let len = suv ? 52.0 : 62.0
        let rw = x0 + (suv ? 11.0 : 13.0), fw = x0 + len - 12
        if suv {
            c.poly(col, [x0, -6, x0, -19, x0 + 3, -26, x0 + 32, -26, x0 + 39.6, -17.4, x0 + 50, -15.6, x0 + 52, -12, x0 + 52, -6])
            c.RR(x0 + 3.6, -24.6, 8.4, 6.6, 0.8, GLASS); c.RR(x0 + 13.4, -24.6, 8.4, 6.6, 0.8, GLASS); c.RR(x0 + 23.2, -24.6, 7.6, 6.6, 0.8, GLASS)
            c.poly(GLASS, [x0 + 32, -24.6, x0 + 37.6, -18, x0 + 32, -18])
            c.R(x0 + 4, -26.8, 26, 0.7, Col(0x3a3a3e))
            c.R(x0 + 12.4, -17.4, 0.4, 10.6, col.shade(0.78)); c.R(x0 + 22.2, -17.4, 0.4, 10.6, col.shade(0.78)); c.R(x0 + 31.6, -17.4, 0.4, 10.6, col.shade(0.78))
            c.RR(x0 - 0.4, -17.6, 1.4, 4, 0.4, Col(0xc8281e))
        } else {
            // a crew-cab pickup: long bed, four doors, a tall hood
            c.poly(col, [x0, -6, x0, -16.4, x0 + 23, -16.4, x0 + 24, -27, x0 + 43, -27, x0 + 49.6, -17.6, x0 + 60, -16, x0 + 62, -12, x0 + 62, -6])
            c.RR(x0 + 25.4, -25.6, 7.8, 7.4, 0.8, GLASS); c.RR(x0 + 34.4, -25.6, 7.6, 7.4, 0.8, GLASS)
            c.poly(GLASS, [x0 + 43, -25.6, x0 + 47.8, -18.2, x0 + 43, -18.2])
            c.R(x0, -17, 23, 1, col.shade(0.7)); c.R(x0 + 22.6, -16.4, 0.5, 9.6, col.shade(0.72))
            c.R(x0 + 33.6, -17.6, 0.4, 10.8, col.shade(0.78)); c.R(x0 + 42.6, -17.6, 0.4, 10.8, col.shade(0.78))
            c.RR(x0 + 30, -16, 2, 0.8, 0.3, Col(0xc8c8c8)); c.RR(x0 + 39, -16, 2, 0.8, 0.3, Col(0xc8c8c8))
            c.RR(x0 - 0.4, -15.6, 1.4, 4.6, 0.4, Col(0xc8281e)); c.R(x0 - 1.4, -8.4, 2.4, 2.2, Col(0xb8bcc0))
        }
        c.R(x0, -8, len, 2, col.shade(0.62))
        c.poly(Col(0x3a3a3e), [x0 + len - 14.6, -19.4, x0 + len - 13, -21.4, x0 + len - 11.6, -19.4])
        c.RR(x0 + len - 2.4, -14.6, 2.2, 3, 0.6, Col(0xfff2c0)); c.R(x0 + len - 1, -9, 2.2, 2.6, Col(0xb8bcc0))
        // door handles, chrome bumpers, a hitch ball, light along the shoulder line, a tail lamp and bed rail on the pickup, wheel-arch lips
        let dh: [Double] = suv ? [x0 + 16, x0 + 26] : [x0 + 29, x0 + 38]
        for hx0 in dh { c.RR(hx0, -16, 2.4, 0.8, 0.4, Col(0xd8d8d4)) }
        c.R(x0 + len - 0.6, -8.6, 1.6, 2.4, Col(0xd8d8d4)); c.R(x0 - 1, -8.6, 1.6, 2.4, Col(0xd8d8d4))
        c.R(x0 - 2.6, -7.4, 2, 0.8, Col(0x3a3a3e)); c.circ(x0 - 2.8, -7.8, 0.8, Col(0xc8c8c4))
        c.R(x0 + 2, suv ? -18 : -15.6, len - 8, 0.4, Col(0xffffff, 0.22))
        if !suv { c.RR(x0 - 0.4, -15.6, 1.2, 3.4, 0.4, Col(0xc8281e)); c.R(x0 + 1, -13, 21, 0.3, col.shade(0.75)) }
        c.circ(rw, -5.6, 7, Col(0x1c1a1a)); c.circ(fw, -5.6, 7, Col(0x1c1a1a))
        c.arcStroke(rw, -5.6, 7.6, PI, PI * 2, 1, col.shade(0.6)); c.arcStroke(fw, -5.6, 7.6, PI, PI * 2, 1, col.shade(0.6))
        wheel(rw, 5.4); wheel(fw, 5.4)
    }

    /// The other kinds of rig you see camped out there: fifth wheels, travel trailers, Airstreams, truck campers,
    /// teardrops, toy haulers, old canned hams, box-truck conversions and pop-ups. Local units, nose to the right.
    func camper(_ style: Int, _ cx: Double, _ base: Double, _ dir: Double, _ seed: Double, _ s: Double) {
        if cx < -80 || cx > W + 80 { return }
        let accents: [Col] = [Col(0x2f7f86), Col(0x8a3030), Col(0x2e4a7a), Col(0x4a6a3a), Col(0xc8742e), Col(0x6a4a8a), Col(0x8a7a5a)]
        let trucks: [Col] = [Col(0xd8d4cc), Col(0x3a3a3e), Col(0x8a2a24), Col(0x2e4a6a), Col(0x9a9a98), Col(0x5a6a4a)]
        let acc = accents[Int(hashN(seed + 7720) * 7) % 7]
        let tcol = trucks[Int(hashN(seed + 7730) * 6) % 6]
        let bodies: [Col] = [Col(0xeeeae0), Col(0xeeeae0), Col(0xd8cdb8), Col(0xc8b48a), Col(0xc4c6c8), Col(0xe0d0b0), Col(0x5a5a5e), Col(0xa8b49a), Col(0xb89a6a), Col(0x3e4a5e)]
        let white = bodies[Int(hashN(seed + 7740) * 10) % 10]
        c.save()
        c.translate(cx, base)
        c.scale(dir * s, s)
        c.ell(6 + sunLean * 20 * dir, 0.6, 58 * (1 + abs(sunLean) * 0.5), 2.4, Col(0x000000, shadowA))
        switch style {
        case 0:
            // fifth wheel: the tall nose rides over the pickup's bed
            // the pickup out front, cab clear of the nose, the pin box dropping into the bed
            towTruck(11, tcol, false)
            c.R(22, -24, 3, 8, Col(0x3a3634)); c.R(20, -17.6, 7, 1.6, Col(0x2a2a2a))
            c.poly(white, [-52, -8, -52, -41, 20, -41, 30, -37, 30, -24, 8, -24, 8, -8])
            c.poly(white.shade(0.86), [8, -24, 30, -24, 30, -26, 8, -26])
            c.R(4, -8, 1.4, 8, Col(0x6a6a6a)); c.R(2.6, -0.8, 4.2, 0.8, Col(0x6a6a6a))
            if !livery(seed, -51, 8, -40, -8) { c.curve(-51, -18, -20, -22, 28, -30, 2, acc); c.curve(-51, -14.6, -20, -18, 28, -26.6, 0.8, acc.shade(0.7)) }
            c.RR(-44, -34, 12, 8, 1, GLASS); c.RR(-26, -34, 10, 8, 1, GLASS); c.RR(12, -36, 12, 6, 1, GLASS)
            c.R(-10, -32, 8, 24, white.shade(0.9)); c.RR(-8.4, -30, 4.8, 5, 0.8, GLASS)
            c.RR(-40, -44.4, 12, 3.4, 1.2, Col(0xf7f7f4))
            wheel(-30, 4); wheel(-20, 4)
            // fifth wheel: a slide-out boxed out of the side, the awning rolled in its case, landing-gear legs down, entry steps, a ladder at the back
            c.R(-46, -38, 22, 0.6, white.shade(0.7)); c.R(-46, -38, 0.6, 26, white.shade(0.7)); c.R(-24.6, -38, 0.6, 26, white.shade(0.7))
            c.RR(-50, -39.6, 44, 1.8, 0.9, Col(0xf4f4f0)); c.R(-50, -38.4, 44, 0.4, acc.shade(0.7))
            c.R(16, -24, 1, 24, Col(0x3a3a3e)); c.R(14.6, -1, 3.8, 1, Col(0x3a3a3e))
            for q in 0..<3 { c.R(-11, -6 + Double(q) * 2, 6, 0.6, Col(0x8a8f96)) }
            c.R(-53.6, -40, 0.5, 30, Col(0xb8b8b4)); for q in 0..<6 { c.R(-54.6, -38 + Double(q) * 5, 1.6, 0.4, Col(0xb8b8b4)) }
        case 1:
            // travel trailer behind an SUV
            towTruck(14, tcol, true)
            c.RR(-50, -34, 58, 28, 4, white)
            if !livery(seed, -49, 7, -33, -7) { c.R(-50, -18, 58, 2.4, acc); c.R(-50, -14.4, 58, 0.8, acc.shade(0.7)) }
            c.RR(-44, -30, 12, 8, 1, GLASS); c.RR(-12, -30, 12, 8, 1, GLASS)
            c.R(-28, -30, 8, 22, white.shade(0.9)); c.RR(-26.4, -28, 4.8, 5, 0.8, GLASS)
            c.seg(8, -8, 16, -7, 1, Col(0x3a3634)); c.RR(-36, -37.4, 12, 3.4, 1.2, Col(0xf7f7f4))
            wheel(-24, 4)
            // travel trailer: an A-frame tongue with two propane bottles and a battery box, the awning case, entry steps, stabilizer jacks, the sewer-hose tube on the bumper
            c.RR(8, -14, 2.4, 5, 1, Col(0xf4f4f0)); c.RR(10.6, -14, 2.4, 5, 1, Col(0xf4f4f0)); c.RR(8.4, -9, 4.4, 2, 0.4, Col(0x2a2a2e))
            c.RR(-50, -35.8, 44, 1.8, 0.9, Col(0xf4f4f0)); c.R(-50, -34.6, 44, 0.4, acc.shade(0.7))
            for q in 0..<3 { c.R(-29, -6 + Double(q) * 2, 6, 0.6, Col(0x8a8f96)) }
            c.R(-46, -6, 0.8, 6, Col(0x3a3a3e)); c.R(4, -6, 0.8, 6, Col(0x3a3a3e)); c.R(-53, -8, 4, 1.2, Col(0x6a6a6a))
        case 2:
            // a polished aluminum Airstream
            towTruck(14, tcol, false)
            let silver = Col(0xc4c8cc)
            c.RR(-50, -32, 58, 26, 12, silver)
            c.RR(-48, -31, 54, 9, 8, Col(0xe4e8ec, 0.7))
            for i in 0..<4 { c.R(-38 + Double(i) * 12, -31, 0.4, 24, silver.shade(0.82)) }
            c.RR(-44, -27, 10, 6, 2, GLASS); c.RR(-14, -27, 10, 6, 2, GLASS); c.RR(-28, -27, 7, 20, 2, silver.shade(0.9))
            c.R(-50, -14, 58, 1, acc)
            c.seg(8, -8, 16, -7, 1, Col(0x3a3634))
            wheel(-26, 4); wheel(-16, 4)
            // polished skin: the sky mirrored along the top, the warm ground along the bottom, rows of rivets, a bright streak,
            // propane bottles on the tongue, the door handle, wraparound glass up front
            c.RR(-47, -30.6, 52, 2.4, 1.2, Col(0x9ac8f0, 0.4)); c.R(-48.6, -11.4, 56, 2.6, Col(0xc8a878, 0.35))
            for q in 0..<26 { c.circ(-48 + Double(q) * 2.2, -22.4, 0.18, silver.shade(0.7)); c.circ(-48 + Double(q) * 2.2, -15.4, 0.18, silver.shade(0.7)) }
            c.poly(Col(0xffffff, 0.35), [-6, -31, -3, -31, -8, -7, -11, -7])
            c.RR(9.4, -13.6, 2.4, 5, 1, Col(0xf4f4f0)); c.RR(12.2, -13.6, 2.4, 5, 1, Col(0xf4f4f0)); c.R(9.4, -14.4, 5.2, 0.8, Col(0x8a8f96))
            c.R(-22.6, -17, 1.4, 0.5, Col(0x3a3a3e))
            c.RR(1, -26, 6, 5, 2, GLASS)
        case 3:
            // a truck camper: the box sits in the bed and reaches out over the cab
            towTruck(-30, tcol, false)
            c.poly(white, [-32, -16.4, -32, -44, 12, -44, 15, -34, 10, -28.4, -7, -28.4, -7, -16.4])
            // corner jacks, a ladder up the back, clearance lights, a roof vent and a little awning over the door
            c.R(-33.6, -22, 1.4, 16, Col(0x3a3a3e)); c.R(-34.4, -6.6, 3, 1, Col(0x3a3a3e))
            c.R(-35.2, -43, 0.5, 26, Col(0xb8b8b4)); for q in 0..<6 { c.R(-36.4, -41 + Double(q) * 4, 1.8, 0.4, Col(0xb8b8b4)) }
            for q in 0..<3 { c.RR(4 + Double(q) * 2.4, -45.2, 1.2, 0.7, 0.3, Col(0xf2a03a)) }
            c.RR(-16, -46.2, 6, 2.2, 0.8, Col(0xf4f4f0))
            c.poly(acc.shade(0.85), [-18.4, -40, -8.6, -40, -9.6, -38.4, -17.4, -38.4])
            c.R(-32, -29, 25, 1.8, acc); c.RR(-27, -41, 10, 7, 1, GLASS); c.RR(-1, -42, 10, 6, 1, GLASS); c.R(-17, -39, 7, 22, white.shade(0.9))
        case 4:
            // a teardrop behind a small car
            towTruck(2, tcol, true)
            c.poly(acc, [-34, -5, -34, -14, -28, -20, -18, -21, -8, -14, -6, -5])
            c.R(-34, -9, 28, 1, Col(0xf4f1ea)); c.RR(-27, -17, 8, 5, 2, GLASS); c.circ(-20, -3.4, 4.2, Col(0x15120f)); c.circ(-20, -3.4, 3, TIRE); c.circ(-20, -3.4, 1.4, HUB)
            c.seg(-6, -7, 4, -7, 0.9, Col(0x3a3634))
            // the teardrop's chrome edge trim, the galley hatch seam, a tail lamp, a little fender
            c.curve(-34, -14, -28, -21, -18, -21.6, 0.5, Col(0xd8d8d4)); c.seg(-18, -21.6, -7.6, -14, 0.5, Col(0xd8d8d4))
            c.seg(-31, -14.6, -29, -6, 0.3, acc.shade(0.7)); c.RR(-34.6, -10.4, 1, 1.8, 0.3, Col(0xc8281e))
            c.arcStroke(-20, -3.4, 5, PI, PI * 2, 0.8, acc.shade(0.7))
        case 5:
            // a toy hauler: a big boxy trailer with loud graphics and the ramp door down
            towTruck(12, tcol, false)
            c.poly(white, [-54, -8, -54, -42, 4, -42, 10, -36, 10, -8])
            c.poly(acc, [-54, -30, -30, -30, -14, -12, -54, -12]); c.poly(Col(0x1c1a1a), [-54, -26, -34, -26, -22, -12, -54, -12])
            c.RR(-8, -36, 12, 8, 1, GLASS); c.R(-22, -34, 8, 26, white.shade(0.9))
            c.poly(Col(0x6a6a70), [-54, -8, -72, 0, -70, 0, -54, -5])
            c.seg(4, -9, 14, -8, 1, Col(0x3a3634))
            wheel(-34, 4); wheel(-24, 4)
            // the ramp let down as a patio: rail posts, a quad parked in the dark garage, fender skirts and a stripe of chrome
            c.R(-72, -6, 0.5, 6, Col(0x8a8f96)); c.R(-63, -9.6, 0.5, 6, Col(0x8a8f96)); c.seg(-72, -6, -63, -9.6, 0.4, Col(0x8a8f96))
            c.RR(-52, -11.4, 8, 3.4, 1, Col(0x5a7a3a)); c.circ(-50.6, -8.6, 1.4, Col(0x15120f)); c.circ(-45.4, -8.6, 1.4, Col(0x15120f))
            c.RR(-38, -9.6, 18, 2, 0.8, white.shade(0.85)); c.R(-54, -8.6, 64, 0.4, Col(0xd8d8d4))
        case 6:
            // an old canned-ham trailer, two-tone, behind a wagon
            towTruck(8, tcol, true)
            c.RR(-44, -30, 46, 24, 10, Col(0xf2ecdc))
            c.poly(acc, [-44, -16, 2, -16, 2, -10, -2, -6, -40, -6, -44, -10])
            c.poly(Col(0xf2ecdc), [-44, -17, -20, -20, 2, -17, 2, -16, -44, -16])
            c.RR(-38, -27, 10, 7, 2, GLASS); c.RR(-10, -27, 8, 7, 2, GLASS); c.RR(-24, -27, 7, 20, 2, Col(0xe4dcc8))
            c.seg(2, -8, 10, -7, 1, Col(0x3a3634))
            wheel(-22, 3.6)
            // a vintage canned ham: a chrome J-rail round the waist, jalousie slats in the windows, a porch light,
            // a propane bottle on the tongue, and a little shine on the dome of the roof
            c.R(-44, -16.6, 46, 0.5, Col(0xd8d8d4))
            for q in 0..<4 { c.R(-38, -26.4 + Double(q) * 1.6, 10, 0.3, Col(0xffffff, 0.35)); c.R(-10, -26.4 + Double(q) * 1.6, 8, 0.3, Col(0xffffff, 0.35)) }
            c.RR(-16, -25, 1.4, 1.4, 0.4, Col(0xfff2c0)); if dark > 0.4 { c.glow(-15.3, -24.3, 5, Col(0xfff2c0, 0.5), Col(0xfff2c0, 0)) }
            c.RR(3.6, -12.6, 2.4, 4.6, 1, Col(0xf4f4f0))
            c.poly(Col(0xffffff, 0.3), [-36, -29, -20, -29.4, -22, -27.6, -34, -27.4])
        case 7:
            // a box truck somebody built out themselves: a painted side, a stovepipe, a deck on the roof
            c.poly(tcol, [20, -5, 20, -22, 30, -22, 36, -14, 40, -12.4, 40, -5])
            c.RR(22, -20.4, 7, 6, 0.8, GLASS)
            c.R(-38, -36, 58, 31, acc)
            c.poly(Col(0xf2c14e), [-38, -12, -20, -24, -6, -16, 8, -28, 20, -18, 20, -5, -38, -5])
            c.circ(8, -29, 3.4, Col(0xfff0c0))
            c.RR(-30, -30, 9, 7, 1, GLASS); c.RR(-14, -30, 9, 7, 1, GLASS)
            c.R(-34, -39, 40, 1, Col(0x6a4a2e)); for i in 0..<5 { c.R(-34 + Double(i) * 10, -42, 0.8, 3, Col(0x6a4a2e)) }; c.R(-34, -42.6, 41, 0.8, Col(0x6a4a2e))
            c.R(12, -43, 1.6, 7, Col(0x3a3634)); c.R(11, -44, 3.6, 1.2, Col(0x3a3634))
            wheel(-22, 4.4); wheel(30, 4.4)
            // the box truck's roof deck: potted plants, a camp chair, solar on the rest; a side door with fold-down steps and a porch light; a bike on the back
            for q in 0..<3 { c.RR(-32 + Double(q) * 5, -45, 3, 2.6, 0.6, Col(0xb8643a)); c.circ(-30.5 + Double(q) * 5, -46, 1.8, Col(0x4a8a4a)) }
            c.seg(-14, -43, -11, -39, 0.4, Col(0x8a8f96)); c.seg(-11, -43, -14, -39, 0.4, Col(0x8a8f96)); c.R(-15, -44, 5, 0.9, Col(0x3a6ea5))
            c.R(-6, -39.6, 12, 1.4, Col(0x1c2f6b)); c.R(-5.4, -39.6, 11, 0.4, Col(0x7fa0e0, 0.8))
            c.R(-2, -28, 8, 23, acc.shade(0.85)); c.RR(-0.6, -26, 5, 5, 0.8, GLASS); for q in 0..<2 { c.R(-1, -4 + Double(q) * 2, 8, 0.6, Col(0x8a8f96)) }
            c.RR(6.4, -29.6, 1.4, 1.4, 0.4, Col(0xfff2c0)); if dark > 0.4 { c.glow(7, -29, 6, Col(0xfff2c0, 0.5), Col(0xfff2c0, 0)) }
            c.ellStroke(-42, -14, 3, 3, 0.5, Col(0x2a2a2e)); c.ellStroke(-42, -24, 3, 3, 0.5, Col(0x2a2a2e)); c.seg(-42, -14, -41, -19, 0.5, Col(0xd9412e)); c.seg(-41, -19, -42, -24, 0.5, Col(0xd9412e))
        case 9:
            // a bus conversion: a long coach, dark paint, a row of tinted windows, chrome, three axles
            let bus = [Col(0x2a2a2e), Col(0x3a3e44), Col(0xc8b89a), Col(0x5a4632), Col(0xe8e4dc)][Int(hashN(seed + 7801) * 5) % 5]
            c.poly(bus, [-64, -7, -64, -42, -60, -47, 54, -47, 60, -43, 62, -30, 62, -7])
            c.R(-58, -38, 104, 11, Col(0x14161a)); for i in 0..<7 { c.R(-56 + Double(i) * 15, -38, 0.6, 11, bus.shade(0.8)) }
            c.poly(Col(0x14161a), [50, -44, 58, -42, 60.6, -28, 50, -28])
            livery(seed + 3, -62, 50, -46, -8)
            c.R(-64, -9.4, 126, 1.2, Col(0xc8ccd0)); c.R(-60, -26, 108, 0.6, Col(0xc8ccd0, 0.6))
            for i in 0..<4 { c.R(-46 + Double(i) * 16, -24, 0.5, 15, bus.shade(0.7)) }
            wheel(-42, 5); wheel(-30, 5); wheel(44, 5)
            // the coach: luggage-bay doors with chrome handles, two roof air units, bug-eye mirrors out front, the entry door, amber markers along the roofline
            for i in 0..<5 { c.R(-56 + Double(i) * 20, -22, 18, 0.5, bus.shade(0.72)); c.R(-48 + Double(i) * 20, -16, 3, 0.6, Col(0xc8ccd0)) }
            c.RR(-40, -50, 12, 3, 1, Col(0xe8e8e4)); c.RR(10, -50, 12, 3, 1, Col(0xe8e8e4))
            c.seg(60, -40, 66, -44, 0.6, Col(0x2a2a2e)); c.RR(64.6, -46, 2, 4, 0.8, Col(0x2a2a2e))
            c.R(40, -42, 8, 34, Col(0x14161a)); c.R(43.6, -42, 0.5, 34, bus.shade(0.7))
            for q in 0..<6 { c.RR(-56 + Double(q) * 20, -48, 1.4, 0.8, 0.3, Col(0xf2a03a)) }
        case 10:
            // an overland pickup with a black pop-up camper: roof rack, solar, a spare on the back, a light bar
            towTruck(-30, [Col(0x3a3a3e), Col(0x6a6a5a), Col(0xd8d4cc), Col(0x8a2a24)][Int(hashN(seed + 7802) * 4) % 4], false)
            c.poly(Col(0x2a2a2e), [-31, -16.4, -31, -33, 2, -33, 4, -30, 4, -28.4, -7, -28.4, -7, -16.4])
            c.R(-29, -38, 31, 5, Col(0x8a8a6a)); c.R(-31, -39, 35, 1.4, Col(0x2a2a2e))
            c.RR(-25, -31, 8, 5, 1, GLASS); c.R(-16, -31, 6, 14, Col(0x3a3a3e))
            c.R(-29, -42, 28, 1, Col(0x5a5a5e)); c.R(-26, -44, 22, 2, Col(0x1c2f6b))
            c.circ(-33.6, -20, 4.4, Col(0x1c1a1a)); c.circ(-33.6, -20, 2, Col(0x5a5a5e))
            c.R(12, -28.4, 16, 1.4, Col(0x1c1a1a))
            // overlander kit: orange recovery boards and jerry cans on the rack, a snorkel up the A-pillar, a light bar that comes on at night, the rolled awning
            c.RR(-27, -46.4, 12, 1.6, 0.6, Col(0xf28a1e)); c.RR(-13, -46.4, 10, 1.6, 0.6, Col(0xf28a1e))
            c.RR(-4, -48, 3, 4, 0.5, Col(0x3a5a3a)); c.RR(-0.6, -48, 3, 4, 0.5, Col(0xc8281e))
            c.R(16, -32, 1.2, 10, Col(0x1c1a1a)); c.R(14.8, -33, 3, 1.4, Col(0x1c1a1a))
            if dark > 0.3 { c.R(12, -28.4, 16, 1.4, Col(0xfffbe0)); c.poly(Col(0xfffbe0, 0.08 * dark), [28, -28, 90, -34, 90, -10, 28, -26]) }
            c.RR(-31, -34.4, 33, 1.8, 0.9, Col(0x6a6a5a))
        case 11:
            // an expedition truck: a tall composite box on a big cab-chassis, huge tires, a ladder up the back
            let shell = [Col(0xc8b48a), Col(0x9a9a94), Col(0xd8d4cc), Col(0x6a6a5a)][Int(hashN(seed + 7803) * 4) % 4]
            c.poly(Col(0x3a3a3e), [12, -9, 12, -30, 26, -30, 32, -20, 40, -18, 41, -9])
            c.RR(14, -28.6, 8, 7, 0.8, GLASS); c.poly(GLASS, [24, -28.6, 29.6, -21, 24, -21])
            c.RR(-40, -48, 52, 39, 3, shell)
            c.R(-40, -18, 52, 9, shell.shade(0.82))
            c.RR(-32, -42, 10, 7, 1.4, GLASS); c.RR(-12, -42, 14, 7, 1.4, GLASS); c.R(-24, -34, 8, 16, shell.shade(0.9))
            for q in 0..<6 { c.R(-43, -44 + Double(q) * 6, 3, 0.8, Col(0x5a5a5e)) }
            c.R(-43, -46, 0.8, 37, Col(0x5a5a5e))
            c.R(-38, -50, 44, 2, Col(0x1c2f6b))
            c.circ(-24, -6.4, 7.6, Col(0x1c1a1a)); wheel(-24, 6.2); c.circ(30, -6.4, 7.6, Col(0x1c1a1a)); wheel(30, 6.2)
            // the expedition truck: two spares hung on the back, jerry cans, solar on the roof, mud caked up the box, window frames, a satellite dome
            c.circ(-45, -30, 5, Col(0x1c1a1a)); c.circ(-45, -30, 2.4, Col(0x5a5a5e)); c.circ(-45, -16, 5, Col(0x1c1a1a)); c.circ(-45, -16, 2.4, Col(0x5a5a5e))
            c.RR(8, -16, 3, 5, 0.5, Col(0x3a5a3a)); c.RR(4.4, -16, 3, 5, 0.5, Col(0xc8281e))
            for q in 0..<3 { c.R(-36 + Double(q) * 14, -51, 12, 1.2, Col(0x1c2f6b)) }
            for q in 0..<14 { let d = Double(q) + 7810; c.ell(-38 + hashN(d) * 48, -10 - hashN(d + 1) * 8, 1 + hashN(d + 2) * 1.6, 0.6, Col(0x8a6a44, 0.5)) }
            c.dome(6, -50, 2.4, Col(0xf4f4f0))
        case 12:
            // a little fiberglass egg trailer behind an SUV
            towTruck(6, tcol, true)
            c.RR(-38, -28, 42, 22, 11, Col(0xf4f2ea))
            c.R(-37, -15, 40, 2.4, acc); c.R(-37, -11.6, 40, 0.8, acc.shade(0.7))
            c.RR(-30, -24, 10, 6, 3, GLASS); c.RR(-14, -25, 6, 18, 2, Col(0xe4e0d4)); c.RR(-4, -23, 6, 5, 2, GLASS)
            c.seg(4, -8, 8, -7, 1, Col(0x3a3634))
            wheel(-17, 3.6)
            // the egg: the fiberglass seam round its middle, rubber-framed windows, a propane bottle on the tongue, a little awning over the door
            c.ellStroke(-17, -17, 20.6, 10.6, 0.3, Col(0xd8d4c8))
            c.ellStroke(-25, -21, 5.4, 3.4, 0.4, Col(0x2a2a2e)); c.ellStroke(-1, -20.5, 3.4, 2.8, 0.4, Col(0x2a2a2e))
            c.RR(5, -14, 2.4, 4.4, 1, Col(0xf4f4f0))
            c.poly(acc.shade(0.9), [-15.4, -26, -6.6, -26, -5.6, -24, -16.4, -24]); c.R(-9.6, -16, 0.6, 1.4, Col(0x3a3a3e))
        case 13:
            // a 1980s mini motorhome: a rounded fiberglass house on a small pickup, cab-over bunk, brown stripes
            let shell = Col(0xeee6d4)
            c.poly(tcol, [12, -6, 12, -19, 20, -19, 26, -13, 30, -12, 30, -6])
            c.poly(GLASS, [14, -18, 19.4, -18, 24, -13.4, 14, -13.4])
            c.RR(-34, -36, 48, 30, 7, shell); c.RR(6, -36, 18, 12, 5, shell)
            for (i, cc) in [Col(0x8a4a22), Col(0xd9772e), Col(0xe8b84a)].enumerated() { c.R(-34, -22 + Double(i) * 2.2, 52, 1.6, cc) }
            c.RR(-28, -32, 9, 6, 2, GLASS); c.RR(10, -33, 9, 5, 2, GLASS); c.RR(-14, -31, 7, 22, 2, shell.shade(0.9))
            wheel(-18, 3.8); wheel(22, 3.8)
            // the mini motorhome: a roof vent and ladder, a chrome bumper, a side mirror, a porch light by the door, a spare on the back
            c.RR(-20, -38.4, 8, 2.4, 1, Col(0xf4f4f0)); c.R(-36, -34, 0.5, 26, Col(0xb8b8b4)); for q in 0..<5 { c.R(-37, -32 + Double(q) * 5, 1.6, 0.4, Col(0xb8b8b4)) }
            c.R(28, -7.6, 3, 1.6, Col(0xd8d8d4)); c.RR(25, -18, 1.4, 3, 0.4, Col(0x2a2a2e))
            c.RR(-6.6, -30, 1.2, 1.2, 0.4, Col(0xfff2c0))
            c.circ(-36, -14, 3.6, Col(0x1c1a1a)); c.circ(-36, -14, 1.6, Col(0x8a8f96))
        case 14:
            // a pop-top camper van from the seventies: two-tone, canvas up, a spare on the nose
            let vc = [Col(0xd9772e), Col(0x5a8a6a), Col(0x2e6aa5), Col(0xe8c84a), Col(0x8a2a24)][Int(hashN(seed + 7804) * 5) % 5]
            c.poly(Col(0xd8c8a0), [-22, -26, -20, -34, 8, -34, 14, -26])
            c.RR(-26, -26, 50, 20, 3, Col(0xf4f1ea)); c.R(-26, -15, 50, 9, vc)
            c.RR(-22, -23, 8, 6, 1, GLASS); c.RR(-10, -23, 8, 6, 1, GLASS); c.RR(16, -23, 7, 7, 1, GLASS)
            c.circ(23.6, -11, 3, Col(0x1c1a1a))
            wheel(-14, 3.8); wheel(14, 3.8)
            // the pop-top: zip windows in the canvas, curtains in the side glass, a chrome bumper, white-wall tyres, a sun painted on the door
            c.RR(-14, -32, 6, 4, 1, Col(0x8aa0b0, 0.7)); c.RR(-2, -32, 6, 4, 1, Col(0x8aa0b0, 0.7))
            c.R(-22, -23, 2, 6, Col(0xe8a050, 0.9)); c.R(-10, -23, 2, 6, Col(0xe8a050, 0.9))
            c.R(22, -8, 3, 1.6, Col(0xd8d8d4)); c.R(-27, -8, 3, 1.6, Col(0xd8d8d4))
            c.ellStroke(-14, -3.8, 2.4, 2.4, 0.6, Col(0xf4f4f0)); c.ellStroke(14, -3.8, 2.4, 2.4, 0.6, Col(0xf4f4f0))
            c.circ(4, -12, 2, Col(0xf2c14e)); for q in 0..<6 { let a = Double(q) * PI / 3; c.seg(4 + cos(a) * 2.6, -12 + sin(a) * 2.6, 4 + cos(a) * 3.4, -12 + sin(a) * 3.4, 0.4, Col(0xf2c14e)) }
        case 15:
            // a 1970s front-wheel-drive motorhome: long, low and rounded at both ends, a two-tone band, curved glass
            let band = [Col(0x6a4a8a), Col(0x8a4a22), Col(0x2e6aa5), Col(0x4a7a3a), Col(0xb5281e)][Int(hashN(seed + 7805) * 5) % 5]
            c.RR(-50, -32, 100, 26, 11, Col(0xf2eee4))
            c.R(-49, -17, 98, 7, band); c.R(-49, -18, 98, 0.8, band.shade(0.7))
            c.RR(36, -29, 12, 10, 4, GLASS); c.RR(-46, -27, 12, 7, 3, GLASS)
            for i in 0..<4 { c.RR(-30 + Double(i) * 15, -28, 11, 8, 2, GLASS) }
            wheel(-30, 3.6); wheel(-20, 3.6); wheel(34, 3.6)
            // the seventies coach: a roof air unit, a door with a round window, curtains drawn in the band of glass, chrome hubcaps, a grille in the nose
            c.RR(-10, -35, 12, 3.4, 1.2, Col(0xe8e8e4))
            c.R(16, -28, 9, 22, Col(0xe8e4da)); c.ellStroke(20.5, -23, 2, 2, 0.5, Col(0x2a2a2e))
            for i in 0..<4 { c.R(-30 + Double(i) * 15, -28, 3, 8, Col(0xe8a050, 0.85)); c.R(-22 + Double(i) * 15, -28, 3, 8, Col(0xe8a050, 0.85)) }
            for wx in [-30.0, -20.0, 34.0] { c.circ(wx, -3.6, 2, Col(0xd8d8d4)) }
            for q in 0..<3 { c.R(46, -15 + Double(q) * 1.4, 3, 0.5, Col(0x8a8f96)) }
        case 16:
            // an off-road travel trailer: dark grey, high clearance, a roof rack and big tires
            towTruck(10, tcol, false)
            c.RR(-46, -36, 52, 26, 3, Col(0x4a4c50))
            c.R(-46, -18, 52, 8, Col(0x2a2a2e)); c.R(-46, -36, 52, 2, Col(0x2a2a2e))
            c.RR(-40, -32, 10, 7, 1, GLASS); c.RR(-14, -32, 12, 7, 1, GLASS); c.R(-27, -32, 8, 22, Col(0x3a3c40))
            c.R(-44, -40, 48, 1.2, Col(0x1c1a1a)); for q in 0..<5 { c.R(-42 + Double(q) * 11, -40, 0.8, 4, Col(0x1c1a1a)) }
            c.seg(6, -12, 12, -10, 1.4, Col(0x2a2a2e))
            c.circ(-22, -6, 6.4, Col(0x1c1a1a)); wheel(-22, 5)
            // the off-road trailer: the side kitchen hatch swung up with a stove on the slide, jerry cans, recovery boards on the rack, a big mud flap
            c.poly(Col(0x3a3c40), [-6, -30, 6, -30, 8, -38, -4, -38]); c.R(-6, -24, 12, 1.2, Col(0x8a8f96)); c.RR(-4, -27, 5, 3, 0.4, Col(0x2a2a2e)); c.circ(-2.4, -27.4, 0.9, Col(0x5a5a5e))
            c.RR(-50, -18, 3, 6, 0.5, Col(0x3a5a3a)); c.RR(-50, -26, 3, 6, 0.5, Col(0xc8281e))
            c.RR(-38, -44, 14, 1.8, 0.6, Col(0xf28a1e)); c.RR(-20, -44, 14, 1.8, 0.6, Col(0xf28a1e))
            c.R(-30, -8, 1, 6, Col(0x1c1a1a)); c.R(-30, -2, 3, 2, Col(0x1c1a1a))
        case 17:
            // a retired ambulance turned camper: the box still white, the old stripe painted over, solar on top, a ladder at the back
            let cab = [Col(0xf4f4f0), Col(0x3a3a3e), Col(0x8a2a24)][Int(hashN(seed + 7811) * 3) % 3]
            c.poly(cab, [10, -8, 10, -27, 20, -27, 27, -18, 31, -16, 31, -8])
            c.poly(GLASS, [12, -26, 19, -26, 24.6, -18.6, 12, -18.6])
            c.RR(-42, -42, 53, 34, 2, Col(0xf4f4f0)); c.R(-42, -26, 53, 3, Col(0xe8e4dc)); c.R(-42, -23, 53, 0.6, Col(0xd8d4cc))
            c.RR(-38, -38, 9, 6, 1, GLASS); c.R(-20, -38, 10, 27, Col(0xece8e0)); c.RR(-18.4, -36, 6.8, 6, 1, GLASS)
            c.R(-43, -40, 0.6, 30, Col(0xb8b8b4)); for q in 0..<6 { c.R(-44, -38 + Double(q) * 5, 1.8, 0.4, Col(0xb8b8b4)) }
            for q in 0..<2 { c.R(-36 + Double(q) * 18, -44.4, 16, 1.6, Col(0x1c2f6b)) }
            c.RR(-2, -44, 6, 2, 0.6, Col(0xe8e8e4)); c.circ(-40, -41, 0.7, Col(0xf2a03a)); c.circ(8, -41, 0.7, Col(0xf2a03a))
            c.R(30, -9, 2.4, 1.6, Col(0xd8d8d4))
            wheel(-30, 4.6); wheel(20, 4.4)
        case 18:
            // a tiny house on a trailer: cedar siding, a pitched metal roof, a window box, a porch light, two axles
            let cedar = [Col(0xb07a4a), Col(0x8a5a3a), Col(0xc8a070), Col(0x5a6a5a)][Int(hashN(seed + 7812) * 4) % 4]
            c.R(-44, -40, 56, 32, cedar)
            for q in 0..<7 { c.R(-44, -36 + Double(q) * 4.4, 56, 0.4, cedar.shade(0.82)) }
            c.poly(Col(0x5a5e64), [-47, -39, -16, -54, 15, -39])
            c.seg(-47, -39, -16, -54, 0.8, Col(0x3a3e44)); c.seg(-16, -54, 15, -39, 0.8, Col(0x3a3e44))
            c.RR(-36, -34, 9, 9, 0.6, GLASS); c.R(-36.4, -24.6, 9.8, 2, Col(0x6a4a2a)); for q in 0..<4 { c.circ(-35 + Double(q) * 2.4, -25.2, 0.9, [Col(0xd9412e), Col(0xf2c14e), Col(0xc84aa0), Col(0x4a9a5a)][q]) }
            c.R(-14, -34, 9, 26, cedar.shade(0.7)); c.RR(-12.6, -32, 6.2, 7, 1, GLASS); c.circ(-7, -21, 0.5, GOLD)
            c.RR(-3, -35, 1.4, 1.4, 0.4, Col(0xfff2c0))
            c.RR(1, -32, 8, 8, 0.6, GLASS); c.seg(5, -32, 5, -24, 0.4, cedar.shade(0.6)); c.seg(1, -28, 9, -28, 0.4, cedar.shade(0.6))
            c.R(-44, -8.6, 56, 2, Col(0x2a2a2a)); c.seg(12, -7, 22, -6, 1, Col(0x2a2a2a)); c.RR(14, -11, 2.4, 4, 1, Col(0xf4f4f0))
            wheel(-26, 3.6); wheel(-16, 3.6)
        case 19:
            // a gooseneck horse trailer turned living quarters: brushed aluminum, slat windows, the old feed door now the front door
            towTruck(11, tcol, false)
            let al = Col(0xc8ccd0)
            c.poly(al, [-56, -8, -56, -38, 8, -38, 26, -36, 26, -27, 8, -27, 8, -8])
            c.poly(al.shade(0.88), [8, -27, 26, -27, 26, -29, 8, -29])
            for q in 0..<9 { c.R(-55 + Double(q) * 7, -38, 0.4, 30, al.shade(0.86)) }
            for q in 0..<4 { c.RR(-48 + Double(q) * 10, -34, 7, 3, 0.8, GLASS) }
            c.RR(12, -36, 10, 5, 1, GLASS)
            c.R(-4, -30, 9, 22, al.shade(0.9)); c.RR(-2.4, -28, 5.8, 5, 0.8, GLASS)
            c.R(-56, -38, 64, 1.2, al.shade(1.08)); c.R(-20, -40, 12, 2, Col(0x1c2f6b))
            wheel(-42, 4); wheel(-32, 4)
        default:
            // a pop-up tent trailer with its canvas bunk ends out
            towTruck(10, tcol, true)
            c.R(-40, -14, 40, 9, white); c.R(-40, -12, 40, 1.2, acc)
            let canvas = Col(0xd8c8a0)
            c.poly(canvas, [-36, -14, -34, -26, -6, -26, -4, -14])
            c.poly(canvas.shade(0.9), [-40, -14, -52, -16, -46, -24, -34, -26, -36, -14]); c.poly(canvas.shade(0.9), [0, -14, 10, -16, 6, -24, -6, -26, -4, -14])
            c.R(-35, -27.4, 30, 1.6, white)
            c.RR(-28, -23, 8, 5, 1, Col(0x8aa0b0, 0.8)); c.RR(-16, -23, 8, 5, 1, Col(0x8aa0b0, 0.8))
            c.seg(0, -8, 12, -7, 1, Col(0x3a3634))
            // the pop-up: support poles under the bunk ends, zip panels in the canvas, the lift crank, a step by the door
            c.seg(-48, -16, -48, -5, 0.4, Col(0x8a8f96)); c.seg(6, -16, 6, -5, 0.4, Col(0x8a8f96))
            c.RR(-48, -22, 6, 4, 1, Col(0x8aa0b0, 0.6)); c.RR(-2, -22, 6, 4, 1, Col(0x8aa0b0, 0.6))
            c.R(-41, -10, 1.6, 0.6, Col(0x3a3a3e)); c.circ(-41.6, -10, 0.6, Col(0x3a3a3e))
            c.R(-24, -4, 6, 0.6, Col(0x8a8f96))
            wheel(-20, 3.6)
        }
        if style <= 1 && liveryStyle(seed) == 0 && hashN(seed + 7750) < 0.4 {
            // a second sweep of colour on about a third of them, the way the newer ones are painted
            let a2 = accents[Int(hashN(seed + 7760) * 7) % 7]
            c.curve(-50, -11, -24, -13, 6, -22, 1.4, a2); c.curve(-50, -26, -30, -30, -12, -39, 1.2, a2.alpha(0.8))
        }
        c.restore()
        if dark > 0.3 { lights.append((cx, base - 12 * s, 20 * s)) }
    }

    /// One camp in the background: more often than not something other than a motorhome.
    /// Early on the loops are still filling, and from mid-March they empty out as the snowbirds head north.
    private func campGone(_ n: Double) -> Bool {
        if g.inPast || g.phase != .play { return false }
        let early = g.day < 8 ? Double(8 - g.day) / 18 : 0
        let late = g.day > 88 ? Double(g.day - 88) / 34 : 0
        return hashN(n * 1.7 + 7790) < early + late
    }
    private func campRig(_ n: Double, _ kind: RigKind, _ sx: Double, _ panels: Int, _ dir: Double) {
        if campGone(n) { c.ell(sx, GY + 1, 14, 1.2, Col(0x6a5a40, 0.25)); c.ell(sx + 10, GY + 0.4, 2, 0.8, Col(0x3a3634, 0.4)); return }
        let pick = hashN(n * 3.3 + 7700 + Double(g.area.rawValue))
        if pick < 0.3 { camper(0, sx, GY + 0.5, dir, n, 0.56) }
        else if pick < 0.6 { camper(Int(hashN(n + 7710 + Double(g.area.rawValue) * 3) * 21) % 21, sx, GY + 0.5, dir, n, 0.5) }
        else { rigPaintSeed = n; rig(kind, sx, GY + 0.5, panels, dir, 0.5); rigPaintSeed = -1 }
        // after dark the camps light up window by window: warm lamps in most, the blue flicker of a TV in some
        if dark > 0.5 {
            let lit = hashN(n + 7720)
            if lit < 0.7 {
                let tv = lit < 0.25
                let f = tv ? 0.55 + 0.45 * abs(sin(NOW * 7.3 + n) * sin(NOW * 3.1 + n * 2)) : 1
                let col = tv ? Col(0x8ab8ff) : Col(0xffd890)
                let wx = sx + (hashN(n + 7730) - 0.5) * 16, wy = GY - 13 - hashN(n + 7740) * 3
                c.R(wx - 3, wy - 1.6, 6, 3.2, col.alpha(0.85 * f))
                c.glow(wx, wy, 14, col.alpha(0.22 * f), col.alpha(0))
            }
        }
    }

    /// A dead saguaro: the grey woody ribs left standing in a bundle, some fallen at its foot.
    private func sagSkeleton(_ x: Double, _ base: Double, _ h: Double, _ seed: Double) {
        if x < -30 || x > W + 30 { return }
        let wood = Col(0x9a8e7c).shade(1 - dark * 0.45)
        c.ell(x + sunLean * h * 0.3, base + 0.5, 6 + h * 0.12, 1, Col(0x000000, shadowA * 0.7))
        c.roundCaps(true)
        for i in 0..<7 {
            let d = Double(i)
            let lean = (d - 3) * 0.9 + (hashN(seed + d) - 0.5)
            let hh = h * (0.55 + hashN(seed + d + 5) * 0.45)
            c.seg(x + (d - 3) * 0.7, base, x + lean * 1.6, base - hh, 0.6, i % 2 == 0 ? wood : wood.shade(0.82))
        }
        c.seg(x - 4, base, x - 16, base - 1.4, 0.6, wood.shade(0.9)); c.seg(x + 3, base + 0.6, x + 15, base - 0.6, 0.6, wood)
        c.ell(x, base, 3.4, 1.2, Col(0x6a5a48).shade(1 - dark * 0.45))
        // the ribs still bound together low down by the last of the dried flesh, and a woodpecker's "boot" lying where it fell
        c.seg(x - 2.6, base - h * 0.16, x + 2.8, base - h * 0.18, 0.5, wood.shade(0.7)); c.seg(x - 3.4, base - h * 0.3, x + 3.6, base - h * 0.33, 0.35, wood.shade(0.75))
        c.ell(x + 9, base + 0.5, 1.7, 1, Col(0x5a4a3a).shade(1 - dark * 0.45)); c.ell(x + 9.4, base + 0.4, 0.7, 0.45, Col(0x2a1c14))
        c.roundCaps(false)
    }

    /// Joshua tree: a shaggy trunk forking into a few thick arms, each ending in a spiky ball of leaves.
    private func joshua(_ x: Double, _ base: Double, _ h: Double, _ seed: Double) {
        if x < -40 || x > W + 40 { return }
        let bark = Col(0x6a5a44).shade(1 - dark * 0.45)
        let leaf = Col(0x6a8a4a).shade(1 - dark * 0.45)
        c.ell(x + sunLean * h * 0.3, base + 0.5, h * 0.3, 1.4, Col(0x000000, shadowA * 0.8))
        var tips: [(Double, Double, Double)] = []
        taper(x, base, x, base - h * 0.4, h * 0.11, h * 0.09, bark)
        // the trunk keeps its dead leaves as a shaggy grey-brown thatch
        for q in 0..<14 {
            let d = Double(q)
            let ty = base - h * 0.03 - d * h * 0.027
            c.seg(x - h * 0.05, ty, x - h * 0.05 - 1.6 - hashN(seed + d) * 1.2, ty + 1.8, 0.35, bark.shade(1.25))
            c.seg(x + h * 0.05, ty, x + h * 0.05 + 1.6 + hashN(seed + d + 9) * 1.2, ty + 1.8, 0.35, bark.shade(0.85))
        }
        for i in 0..<2 {
            let f = Double(i) - 0.5
            bough(x, base - h * 0.4, -PI / 2 + f * 1.1, h * 0.3, h * 0.085, 1, seed + Double(i) * 4.3, bark, 0.5, 0, true, &tips)
        }
        c.roundCaps(true)
        for (i, t) in tips.enumerated() {
            c.circ(t.0, t.1, h * 0.06, leaf.shade(0.8))
            for q in 0..<11 {
                let a = Double(q) / 11 * PI * 2 + Double(i)
                c.seg(t.0, t.1, t.0 + cos(a) * h * 0.13, t.1 + sin(a) * h * 0.13, 0.5, q % 2 == 0 ? leaf : leaf.shade(1.2))
            }
            // in spring a heavy cluster of cream flowers stands up out of the rosette
            if g.day >= 70 && g.day <= 110 && i % 2 == 0 {
                c.ell(t.0, t.1 - h * 0.1, h * 0.035, h * 0.06, Col(0xf4f0dc).shade(1 - dark * 0.45)); c.ell(t.0 - h * 0.01, t.1 - h * 0.11, h * 0.015, h * 0.03, Col(0xffffff, 0.6))
            }
        }
        c.roundCaps(false)
    }
    /// Juniper: a low, dense, dark evergreen with a twisted trunk.
    private func juniper(_ x: Double, _ base: Double, _ s: Double, _ seed: Double) {
        if x < -30 || x > W + 30 { return }
        let g1 = Col(0x3e5a40).shade(1 - dark * 0.45)
        c.ell(x + sunLean * 10 * s, base + 0.5, 11 * s, 1.2 * s, Col(0x000000, shadowA * 0.8))
        c.seg(x, base, x + 1.5 * s, base - 8 * s, 2 * s, Col(0x6a5a4a).shade(1 - dark * 0.45))
        c.seg(x + 1.5 * s, base - 8 * s, x - 3 * s, base - 13 * s, 1.1 * s, Col(0x6a5a4a).shade(1 - dark * 0.45)); c.seg(x + 1.5 * s, base - 8 * s, x + 5 * s, base - 14 * s, 1 * s, Col(0x6a5a4a).shade(1 - dark * 0.45))
        for q in 0..<4 { c.seg(x - 0.6 * s + Double(q) * 0.4 * s, base - 1 * s - Double(q) * 1.6 * s, x - 0.2 * s + Double(q) * 0.4 * s, base - 2.4 * s - Double(q) * 1.6 * s, 0.25 * s, Col(0xa89a88).shade(1 - dark * 0.45)) }
        for i in 0..<7 {
            let d = Double(i)
            let jx = x + (hashN(seed + d) - 0.5) * 16 * s, jy = base - 9 * s - hashN(seed + d + 3) * 10 * s, jr = (4 + hashN(seed + d + 6) * 3) * s
            c.circ(jx, jy, jr, i % 2 == 0 ? g1 : g1.shade(1.18))
            c.arcFill(jx, jy, jr, PI * 0.15, PI * 0.85, g1.shade(0.9))
            for q in 0..<3 { c.circ(jx + (hashN(d + Double(q) + seed) - 0.5) * jr * 1.4, jy + (hashN(d + Double(q) + seed + 2) - 0.5) * jr, 0.35 * s, Col(0x7a8ab0).shade(1 - dark * 0.45)) }
        }
    }
    /// What grows on the valley floor in the ice age: Joshua trees, creosote, yucca, juniper and bunchgrass.
    private func icePlant(_ sx: Double, _ k: Double, _ n: Double) {
        if k < 0.28 { joshua(sx, GY + 1, 26 + hashN(n + 5) * 16, n) }
        else if k < 0.56 { creosote(sx, GY + 1, n) }
        else if k < 0.7 { juniper(sx, GY + 1, 0.9 + hashN(n + 6) * 0.4, n) }
        else if k < 0.84 {
            let leaf = Col(0x7a9a5a).shade(1 - dark * 0.45)
            for q in 0..<9 { let a = -PI + Double(q) / 8 * PI; c.seg(sx, GY + 1, sx + cos(a) * 5, GY + 1 + sin(a) * 5, 0.6, leaf) }
            c.seg(sx, GY - 2, sx + 0.6, GY - 13, 0.5, Col(0x9a8a5a)); c.ell(sx + 0.6, GY - 14, 1.2, 2.4, Col(0xe8e0c0).shade(1 - dark * 0.4))
            // the yucca's bells hanging down the stalk, and dry fibres curling off the leaf tips
            for q in 0..<5 { c.ell(sx + 0.4 + (q % 2 == 0 ? -0.9 : 0.9), GY - 11.4 + Double(q) * 1.4, 0.6, 0.8, Col(0xf4ecd0).shade(1 - dark * 0.4)) }
            for q in 0..<3 { let a = -PI * 0.8 + Double(q) * 0.6; c.curve(sx + cos(a) * 5, GY + 1 + sin(a) * 5, sx + cos(a) * 6.4, GY + sin(a) * 5.6, sx + cos(a) * 6.6, GY - 0.6 + sin(a) * 6, 0.2, Col(0xd8d0b0)) }
        } else {
            for q in 0..<8 { c.seg(sx + Double(q) - 4, GY + 1, sx + (Double(q) - 4) * 1.6, GY - 4 - hashN(n + Double(q)) * 3, 0.4, Col(0xb0a860).shade(1 - dark * 0.45)) }
        }
    }

    /// A Columbian mammoth.
    /// Light and shadow over an animal's body: sun on the back, a soft core shadow, dark under the belly.
    private func form(_ es: [(Double, Double, Double, Double)], _ top: Double, _ bot: Double, _ k: Double = 1) {
        let lit = 1 - dark * 0.8
        c.formShade(es, top, bot, [(0, Col(0xfff0d4, 0.36 * lit * k)), (0.28, Col(0xfff0d4, 0.06 * lit * k)), (0.5, Col(0x000000, 0)), (0.78, Col(0x1a1008, 0.28 * k)), (1, Col(0x120a04, 0.55 * k))])
    }
    /// Short strokes of hair laid over a body in its own darker colour, following the slope of the back.
    private func hair(_ cx: Double, _ cy: Double, _ rx: Double, _ ry: Double, _ n: Int, _ col: Col, _ seed: Double, _ len: Double = 2.2) {
        for q in 0..<n {
            let d = Double(q) + seed
            let a = hashN(d) * PI * 2, r = hashN(d + 1).squareRoot()
            let px = cx + cos(a) * rx * r, py = cy + sin(a) * ry * r
            c.seg(px, py, px - len * 0.4, py + len, 0.3, col)
        }
    }
    private func mammoth(_ x: Double, _ base: Double, _ s: Double, _ ph: Double) {
        if x < -60 * s || x > W + 60 * s { return }
        // A Columbian mammoth, thirteen feet at the shoulder: a high domed head, a back that slopes away from the
        // shoulder hump, column legs, long tusks that sweep down, out and back up, and only a thin coat of hair.
        let sh = 1 - dark * 0.5
        let hide = Col(0x6e5240).shade(sh), deep = Col(0x4e3a2c).shade(sh), lite = Col(0x8a6c54).shade(sh)
        let ivory = Col(0xf0e6d0).shade(1 - dark * 0.4)
        let k = s * 0.92
        let sw = sin(NOW * 1.1 + ph)
        c.save()
        c.translate(x, base)
        c.scale(k, k)
        c.ell(0, 0.6, 26, 2.4, Col(0x000000, 0.2))
        c.roundCaps(true)
        func leg(_ lx: Double, _ a: Double, _ col: Col) {
            let kx = lx + a * 1.6, ky = -9.5
            c.seg(lx, -21, kx, ky, 6.4, col)
            c.seg(kx, ky, lx + a * 2.6, -2.2, 5.4, col)
            c.seg(lx - 1.8, -20, kx - 1.6, ky, 2, col.shade(0.72)); c.seg(kx - 1.4, ky, lx + a * 2.6 - 1.4, -2.6, 1.8, col.shade(0.72))
            c.seg(lx + 2, -20, kx + 1.8, ky, 0.9, col.shade(1.18))
            for q in 0..<4 { let yy = -18 + Double(q) * 4.2; c.seg(lx - 2.2 + a * (yy + 21) * 0.12, yy, lx + 1.6 + a * (yy + 21) * 0.12, yy + 0.5, 0.25, col.shade(0.6)) }
            c.ell(lx + a * 2.6 + 0.4, -1.4, 3.4, 1.8, col)
            for q in 0..<3 { c.arcStroke(lx + a * 2.6 + 1.2 + Double(q) * 1.1, -0.4, 0.6, PI, PI * 2, 0.35, Col(0xd8ccb4).shade(sh)) }
            c.arcStroke(kx, ky + 0.6, 2.6, PI * 0.15, PI * 0.85, 0.3, deep)
        }
        // far tusk and far legs
        c.curve(20, -27, 35, -9, 37.5, -25, 1.9, ivory.shade(0.8))
        leg(-12, -sw, deep); leg(10, sw, deep)
        // tail
        c.curve(-21.4, -27, -24.6, -20, -23.6 + sw * 0.8, -13, 1.2, deep)
        for q in 0..<4 { c.seg(-23.6 + sw * 0.8, -13, -24.6 + sw * 0.8 + Double(q) * 0.7, -10.2, 0.35, deep) }
        // the body: rump, barrel, the mass of the shoulder and the hump above it
        c.ell(-11, -24, 12, 9.4, hide)
        c.ell(3, -26.5, 12, 12, hide)
        c.ell(5, -36, 7.4, 5.4, hide)
        c.poly(hide, [-18, -31, -6, -33.2, 3, -40, 11, -37, 12, -20, -16, -18])
        c.ell(-4, -17.6, 14, 3.4, deep.shade(1.12))
        form([(-11, -24, 12, 9.4), (3, -26.5, 12, 12), (5, -36, 7.4, 5.4)], -42, -14)
        hair(-4, -27, 18, 9, 46, deep.shade(0.9), ph * 13 + 100)
        // the skin folds behind the shoulder and over the haunch
        c.curve(-5, -34, -7, -26, -4, -18, 0.45, deep.shade(0.8)); c.curve(-18, -30, -21, -24, -17, -17, 0.4, deep.shade(0.8))
        // thin hair: a fringe along the belly and flank
        for q in 0..<16 {
            let d = Double(q)
            c.seg(-16 + d * 1.9, -15.2 + sin(d) * 0.5, -16.4 + d * 1.9, -12.2 - hashN(d + ph) * 1.6, 0.35, deep)
        }
        for q in 0..<9 { let d = Double(q); c.seg(-14 + d * 3, -26 + hashN(d + 3) * 6, -14.6 + d * 3, -23 + hashN(d + 3) * 6, 0.3, deep.shade(1.1)) }
        // near legs
        leg(-16, sw, hide); leg(6, -sw, hide)
        // head: high crown, steep forehead
        c.ell(17, -37, 6.6, 8.2, hide)
        c.ell(16, -43.6, 4.6, 3.6, hide)
        c.poly(hide, [20, -43, 23.4, -36, 23.6, -30, 18, -29])
        form([(17, -37, 6.6, 8.2), (16, -43.6, 4.6, 3.6)], -48, -28, 0.9)
        for q in 0..<6 { c.seg(13 + Double(q) * 1.1, -46.4, 12.7 + Double(q) * 1.1, -47.3, 0.4, lite) }
        // the small ear of a cold-country elephant
        c.ell(11.6, -36, 3.2, 4.8, deep.shade(1.1)); c.arcStroke(11.6, -36, 2.2, PI * 0.6, PI * 1.5, 0.3, deep)
        // eye
        c.circ(20, -38.4, 0.85, Col(0x1c1410)); c.circ(20.25, -38.65, 0.25, Col(0xf4f0e4)); c.arcStroke(20, -38.6, 1.5, PI * 1.1, PI * 1.9, 0.3, deep)
        // trunk: thick at the brow, tapering, ringed, the tip curling as it feeds
        let curl = sin(NOW * 0.8 + ph) * 2.6
        c.curve(22.4, -33, 27, -22, 25, -12, 5, hide)
        c.curve(25, -12, 24, -6, 21 + curl, -4.4 - abs(curl) * 0.5, 3.2, hide)
        c.curve(24.6, -31, 29, -21, 26.8, -12, 1.4, deep.shade(0.85)); c.curve(21.4, -32, 25.4, -22, 23.4, -12, 0.7, lite)
        c.circ(21 + curl, -4.4 - abs(curl) * 0.5, 1.5, hide)
        for q in 0..<8 { let t = Double(q) / 8; c.seg(22.6 + t * 1.6 - 1.8, -31 + t * 22, 22.6 + t * 1.6 + 2.2, -30.4 + t * 22, 0.25, deep) }
        // near tusk: out of the socket, down and forward, then sweeping up and in
        c.curve(20.6, -28.4, 37, -8, 40.5, -26, 2.5, ivory)
        c.curve(34, -13, 39.6, -14, 40.5, -26, 1.5, ivory)
        c.curve(22, -26.4, 35, -11, 39.4, -22, 0.35, Col(0xc8b89a).shade(sh))
        c.ell(21, -29, 2.2, 2, hide.shade(0.9))
        c.roundCaps(false)
        c.restore()
    }
    /// A wild horse or a western camel, drawn to the animal: legs that fold at the knee, deep chest, a neck that
    /// drops to graze. The horse is dun with a dark upright mane and legs; the camel tall, long-necked, one low hump.
    private func grazer(_ x: Double, _ base: Double, _ s: Double, _ ph: Double, _ camel: Bool) {
        if x < -40 * s || x > W + 40 * s { return }
        let sh = 1 - dark * 0.5
        let coat = (camel ? Col(0x94744c) : Col(0xb8925e)).shade(sh)
        let dk = (camel ? Col(0x6a5034) : Col(0x33261e)).shade(sh)
        let leg = camel ? 13.0 : 9.0
        let by = -(leg + (camel ? 4.6 : 4.2))
        let bl = camel ? 9.5 : 8.5
        let sw = sin(NOW * 1.6 + ph)
        c.save()
        c.translate(x, base)
        c.scale(s, s)
        c.ell(0, 0.4, bl + 3, 1.2, Col(0x000000, 0.18))
        c.roundCaps(true)
        func legAt(_ lx: Double, _ a: Double, _ shade: Double) {
            let kx = lx + a * 1.2, ky = -leg * 0.5
            c.seg(lx, -leg - 0.5, kx, ky, camel ? 2.3 : 2.1, coat.shade(shade))
            c.seg(kx, ky, lx + a * 2.2, -0.8, camel ? 1.6 : 1.3, (camel ? coat : dk).shade(shade))
            c.R(lx + a * 2.2 - 0.8, -1.1, 1.7, 1.1, Col(0x1c1612))
        }
        legAt(-bl * 0.62, -sw, 0.76); legAt(bl * 0.55, sw, 0.76)
        if camel { c.seg(-bl, by, -bl - 1.4, by + 5, 0.9, dk) }
        else { c.curve(-bl, by - 1, -bl - 3, by + 3, -bl - 2 + sw * 0.6, by + 9.4, 1.5, dk) }
        c.ell(0, by, bl, camel ? 4.6 : 4.2, coat)
        c.ell(bl * 0.55, by - 0.4, bl * 0.5, camel ? 5 : 4.6, coat)
        c.ell(-bl * 0.55, by - 0.2, bl * 0.5, 4.4, coat)
        if camel { c.ell(-0.5, by - 4.6, 4.6, 3, coat.shade(0.94)) }
        c.ell(0, by + 2.6, bl * 0.8, 1.5, coat.shade(camel ? 0.86 : 1.14))
        form([(0, by, bl, camel ? 4.6 : 4.2), (bl * 0.55, by - 0.4, bl * 0.5, camel ? 5 : 4.6), (-bl * 0.55, by - 0.2, bl * 0.5, 4.4)], by - 6, by + 4.6, 0.85)
        c.curve(bl * 0.3, by - 3.6, bl * 0.42, by, bl * 0.3, by + 3.4, 0.35, coat.shade(0.78))
        if !camel { c.R(-bl * 0.7, by - 4.1, bl * 1.3, 0.35, dk.alpha(0.35)) }
        legAt(-bl * 0.5, sw, 1); legAt(bl * 0.68, -sw, 1)
        let graze = sin(NOW * 0.5 + ph) > 0.4
        let nx0 = bl * 0.8, ny0 = by - 2
        let nl = camel ? 12.0 : 7.5
        let hx = nx0 + (graze ? 4.6 : (camel ? 4.0 : 4.6))
        let hy = graze ? -2.6 : ny0 - nl
        let bend = camel && !graze ? 3.0 : 0.0
        c.curve(nx0, ny0, nx0 + (camel ? 5 : 2), (ny0 + hy) / 2 + bend, hx, hy, camel ? 2.6 : 3.4, coat)
        if !camel { c.curve(nx0 - 1.4, ny0 - 1.8, nx0 + 0.4, (ny0 + hy) / 2 - 1.6, hx - 1.2, hy - 1.4, 1.2, dk) }
        else { for q in 0..<5 { c.seg(nx0 + 2 + Double(q) * 0.5, ny0 - 1 - Double(q), nx0 + 2.6 + Double(q) * 0.5, ny0 + 0.6 - Double(q), 0.3, dk) } }
        let dip = graze ? 1.2 : 1.7
        c.seg(hx, hy, hx + 3.4, hy + dip, camel ? 2.2 : 2.6, coat)
        c.circ(hx + 3.9, hy + dip + 0.2, camel ? 1.0 : 1.2, camel ? coat.shade(0.9) : dk)
        c.poly(coat.shade(0.82), [hx - 0.6, hy - 1, hx - 0.2, hy - 3.2, hx + 0.8, hy - 1.2])
        c.circ(hx + 1.2, hy - 0.2, 0.35, INK)
        c.roundCaps(false)
        c.restore()
    }
    /// A dire wolf: a wolf, only heavier in the head and chest.
    /// Any wild dog, side on: deep chest, tucked waist, legs that fold, a brush of a tail, pricked ears, a pale
    /// throat and belly. The colours and the proportions make it a coyote or a dire wolf.
    private func canid(_ x: Double, _ base: Double, _ kx: Double, _ ky: Double, _ ph: Double, _ fur: Col, _ under: Col, _ dk: Col) {
        let sw = sin(ph * 3)
        c.save(); c.translate(x, base); c.scale(kx, ky)
        c.ell(0, 0.3, 9, 0.9, Col(0x000000, 0.16))
        c.roundCaps(true)
        for (lx, a) in [(-5.0, -sw), (5.0, sw)] { c.seg(lx, -7, lx + a * 1.6, -3.4, 1.5, dk); c.seg(lx + a * 1.6, -3.4, lx + a * 2.6, -0.3, 1.0, dk) }
        c.curve(-7.4, -9, -10.6, -8.4, -11.6, -4.6 + sw * 0.6, 2.2, fur); c.circ(-11.6, -4.6 + sw * 0.6, 1, dk)
        c.ell(-1, -8.6, 6.8, 3, fur); c.ell(4.2, -8.8, 4, 4.2, fur)
        c.poly(fur, [-7, -10.6, 4, -12.6, 7, -11, 6, -6, -6, -6.4])
        c.ell(0, -6.4, 5.6, 1.2, under)
        form([(-1, -8.6, 6.8, 3), (4.2, -8.8, 4, 4.2)], -13.4, -5.4, 0.8)
        hair(0, -9, 7, 2.4, 16, dk.alpha(0.6), ph * 7, 1.4)
        c.poly(dk.alpha(0.5), [-6, -11.2, 5, -12.8, 5, -11.6, -6, -10.2])
        for (lx, a) in [(-4.0, sw), (6.0, -sw)] { c.seg(lx, -7, lx + a * 1.6, -3.4, 1.6, fur); c.seg(lx + a * 1.6, -3.4, lx + a * 2.6, -0.3, 1.1, fur.shade(0.9)); c.ell(lx + a * 2.6 + 0.5, -0.3, 1, 0.5, dk) }
        c.seg(6.4, -10.6, 9.6, -12.4, 3.2, fur)
        c.poly(under, [6.4, -9, 9.6, -11, 8, -8])
        c.ell(10.8, -12.8, 2.8, 2.4, fur); c.poly(fur, [12.4, -13.6, 16.2, -12.2, 12.8, -10.9]); c.poly(under, [12.4, -11.8, 15.8, -11.7, 12.6, -10.9])
        c.circ(16, -12.3, 0.5, INK)
        c.poly(fur, [9.2, -14.4, 9.4, -17.6, 11, -15]); c.poly(dk, [9.7, -15, 9.8, -16.8, 10.6, -15.2])
        c.poly(fur, [11, -14.8, 11.8, -17.4, 12.8, -14.6])
        c.circ(12.4, -13.4, 0.42, Col(0xe8c040)); c.circ(12.5, -13.4, 0.2, INK)
        // a pale ruff at the throat, whiskers, and after dark the eyes throwing back the light
        c.ell(8.6, -9.8, 1.6, 1.2, under.alpha(0.8)); c.seg(15.6, -11.9, 17.6, -11.4, 0.12, Col(0xe8e0d0, 0.6)); c.seg(15.6, -11.7, 17.4, -10.8, 0.12, Col(0xe8e0d0, 0.6))
        if dark > 0.55 { c.glow(12.4, -13.4, 1.8, Col(0xd8f0a0, 0.8), Col(0xd8f0a0, 0)); c.circ(12.4, -13.4, 0.45, Col(0xeaffc8)) }
        c.roundCaps(false)
        c.restore()
    }
    /// A dire wolf: a wolf, only heavier in the head and chest.
    private func direWolf(_ x: Double, _ base: Double, _ s: Double, _ ph: Double) {
        if x < -30 * s || x > W + 30 * s { return }
        let sh = 1 - dark * 0.5
        canid(x, base, s * 0.8, s * 1.02, ph, Col(0x7a6c5e).shade(sh), Col(0xc8bca8).shade(sh), Col(0x4a4038).shade(sh))
    }
    /// A big cat: tawny and spotted for the jaguar, heavier with long teeth for the sabertooth.
    private func cat(_ x: Double, _ base: Double, _ s: Double, _ col: Col, _ saber: Bool, _ spots: Bool, _ drink: Bool) {
        let cc = col.shade(1 - dark * 0.45)
        c.roundCaps(true)
        for lx in [-5.0, -3.0, 4.0, 6.0] { c.seg(x + lx * s, base - 5 * s, x + lx * s, base, 1.5 * s, cc.shade(0.85)) }
        c.ell(x, base - 7 * s, 8 * s, 3.2 * s, cc)
        form([(x, base - 7 * s, 8 * s, 3.2 * s)], base - 10.2 * s, base - 3.8 * s, 0.8)
        let hx = x + 9 * s, hy = drink ? base - 3 * s : base - 10 * s
        c.seg(x + 6 * s, base - 8 * s, hx, hy, 2.6 * s, cc)
        c.circ(hx + 1 * s, hy, 2.4 * s, cc)
        c.poly(cc, [hx, hy - 2 * s, hx + 0.6 * s, hy - 4 * s, hx + 1.6 * s, hy - 2 * s])
        if saber { c.seg(hx + 2.4 * s, hy + 1 * s, hx + 2.6 * s, hy + 4 * s, 0.6 * s, Col(0xf4f0e4)) }
        c.curve(x - 8 * s, base - 7 * s, x - 14 * s, base - 4 * s, x - 15 * s, base - 9 * s + sin(NOW * 2) * s, 1 * s, cc)
        if spots { for q in 0..<9 { c.circ(x - 6 * s + Double(q) * 1.5 * s, base - 8 * s + Double(q % 3) * 1.2 * s, 0.5 * s, Col(0x2a1e14, 0.8)) } }
        c.roundCaps(false)
    }
    /// The big animals moving through the ice age valley.
    private func iceWild(_ ar: Area) {
        if dark > 0.5 { return }
        // hunters on the move: a small band with spears, following the herds
        let span = g.WORLD + 260
        let hx0 = (NOW * 6 + Double(ar.rawValue) * 270).truncatingRemainder(dividingBy: span) - 130
        for k in 0..<3 {
            let vx = hx0 - Double(k) * 12 - cam
            let bob = abs(sin(NOW * 5 + Double(k) * 1.3)) * 0.8
            if g.spots.contains(where: { abs($0.x - (vx + cam)) < 90 }) { continue }
            hunter(vx, GY + 2 - bob, 60 + Double(k), NOW * 5 + Double(k) * 1.3)
        }
        // and all along the valley, the rest of the ice-age country
        var n = floor((cam - 80) / 250)
        while n * 250 < cam + W + 80 {
            let hk = hashN(n * 2.7 + Double(ar.rawValue) * 9 + 9150)
            let wx = n * 250 + hk * 150
            let sx = wx - cam
            n += 1
            if wx < 100 || wx > g.WORLD - 100 || g.spots.contains(where: { abs($0.x - wx) < 120 }) { continue }
            let sh = 1 - dark * 0.5
            switch Int(hk * 100) % 9 {
            case 0:
                for q in 0..<3 {
                    let t = NOW * 0.07 + wx + Double(q) * 1.7
                    c.save(); c.translate(sx + Double(q) * 30 + sin(t) * 22, 0); c.scale(cos(t) >= 0 ? 1 : -1, 1)
                    bisonAntiquus(0, GY + 2 + Double(q % 2), q == 1 ? 0.8 : 1, NOW + Double(q))
                    c.restore()
                }
            case 1:
                let t = NOW * 0.05 + wx
                c.save(); c.translate(sx + sin(t) * 18, 0); c.scale(cos(t) >= 0 ? 1 : -1, 1)
                glyptodont(0, GY + 2, 1, NOW)
                c.restore()
            case 2:
                let t = NOW * 0.06 + wx
                c.save(); c.translate(sx + sin(t) * 30, 0); c.scale(cos(t) >= 0 ? 1 : -1, 1)
                shortFacedBear(0, GY + 2, 1, NOW)
                c.restore()
            case 3:
                // mammoth bones bleaching by a dry pond
                c.ell(sx, GY + 3, 16, 2, Col(0xc8b89a, 0.7))
                for q in 0..<6 { c.arcStroke(sx - 8 + Double(q) * 3, GY + 1, 4.4 - abs(Double(q) - 2.5) * 0.5, PI * 1.05, PI * 1.9, 0.6, Col(0xeee8d8).shade(sh)) }
                c.curve(sx + 12, GY + 1, sx + 20, GY - 6, sx + 16, GY - 11, 1, Col(0xeee8d8).shade(sh)); c.ell(sx + 11, GY - 0.4, 2.6, 1.8, Col(0xe4dcc8).shade(sh))
            case 4:
                // a spring: open water, reeds, and the tracks of everything that drinks here
                c.ell(sx, GY + 4, 20, 2.6, Col(0x4a8aa8, 0.8)); c.ell(sx - 3, GY + 3.6, 9, 0.7, Col(0xdff4ff, 0.5))
                for q in 0..<9 { let rx = sx - 18 + Double(q) * 1.6; c.seg(rx, GY + 2, rx + sin(NOW + Double(q)) * 0.5, GY - 8 - hashN(wx + Double(q)) * 4, 0.35, Col(0x5a8a4a).shade(sh)) }
                for q in 0..<7 { c.ell(sx + 22 + Double(q) * 5, GY + 3 + Double(q % 2) * 1.4, 1.1, 0.7, Col(0x6a5238, 0.6)) }
            case 5:
                for q in 0..<4 { grazer(sx + Double(q) * 26 + sin(NOW * 0.12 + wx) * 30, GY + 2 + Double(q % 2), 0.95, Double(q) * 1.2, q == 3) }
            case 6:
                for q in 0..<2 { direWolf(sx + Double(q) * 22 + sin(NOW * 0.2 + wx) * 40, GY + 2, 1.1, NOW + Double(q)) }
            case 7:
                // a giant tortoise
                let tx = sx + sin(NOW * 0.05 + wx) * 8
                c.dome(tx, GY + 1, 7, Col(0x6a6a3e).shade(sh)); c.circ(tx + 8.4, GY - 2.6, 1.5, Col(0x8a8a5a).shade(sh)); c.R(tx - 5, GY, 2, 1.6, Col(0x5a5a34)); c.R(tx + 3.4, GY, 2, 1.6, Col(0x5a5a34))
            default:
                juniper(sx, GY + 1, 1.3, wx); joshua(sx + 26, GY + 1, 34, wx + 3)
            }
        }
        let t = NOW * 0.2
        soar(W * 0.5 + cos(t) * W * 0.3, GY * 0.44 + sin(t * 1.3) * 8, 34, true)
        if [Area.main, .tyson, .hijolly, .roadrunner, .scaddan].contains(ar) {
            let hx = (NOW * 5).truncatingRemainder(dividingBy: g.WORLD + 400) - 200
            for k in 0..<3 { mammoth(hx + Double(k) * 46 - cam, GY + 2, 0.8 + Double(k % 2) * 0.25, Double(k) * 1.4) }
        }
        if [Area.dome, .trail, .plomosa, .crystal, .desertbar].contains(ar) {
            let hx = g.WORLD - (NOW * 11).truncatingRemainder(dividingBy: g.WORLD + 400) + 200
            for k in 0..<5 { grazer(hx + Double(k) * 26 - cam, GY + 2 + Double(k % 2), 0.95, Double(k), false) }
        }
    }
    /// What there is to watch, 13,000 years back.
    private func iceSight(_ k: Int, _ x: Double) {
        let base = GY + 1
        switch k {
        case 0:
            // the family grazes its way up and down the wash
            let herd: [(Double, Double, Double)] = [(-34, 1.1, 0), (30, 0.9, 1.6), (0, 0.55, 3)]
            for (ox, sc, ph) in herd {
                let t = NOW * 0.08 + ph
                let dirM = cos(t) >= 0 ? 1.0 : -1.0
                c.save(); c.translate(x + ox + sin(t) * 46, 0); c.scale(dirM, 1)
                mammoth(0, base + (sc < 0.6 ? 1 : 0), sc, ph)
                c.restore()
            }
        case 1:
            for q in 0..<4 { joshua(x - 50 + Double(q) * 32, base, 34 + hashN(Double(q) + 9100) * 14, Double(q) + 9110) }
        case 2:
            for q in 0..<3 {
                let cx = x - 34 + Double(q) * 34 + sin(NOW * 0.07 + Double(q)) * 8
                grazer(cx, base + Double(q % 2), 1.05, Double(q) * 1.3, true)
            }
        case 3:
            // a Shasta ground sloth, propped on its tail and hind feet, hauling down a Joshua tree limb with its claws
            joshua(x + 16, base, 44, 9200)
            let sh = 1 - dark * 0.5
            let fur = Col(0xb09468).shade(sh), dk = Col(0x8a6e48).shade(sh)
            c.roundCaps(true)
            c.curve(x - 6, base - 5, x - 16, base - 2, x - 22, base, 4.4, dk)
            c.seg(x - 5, base - 5, x - 1, base, 4.4, dk); c.ell(x + 1.4, base - 0.4, 3.4, 1.4, dk)
            for q in 0..<3 { c.seg(x + 3.6, base - 0.6 + Double(q) * 0.3, x + 6 , base - 0.2 + Double(q) * 0.5, 0.4, Col(0x2a2018)) }
            c.ell(x - 4, base - 12, 7.4, 9.4, fur); c.ell(x - 1.6, base - 21, 5.4, 6, fur)
            c.formShade([(x - 4, base - 12, 7.4, 9.4), (x - 1.6, base - 21, 5.4, 6)], base - 27, base - 2, [(0, Col(0xfff0d4, 0.3 * (1 - dark * 0.8))), (0.4, Col(0xfff0d4, 0)), (0.6, Col(0x000000, 0)), (1, Col(0x120a04, 0.45))])
            for q in 0..<22 { let d = Double(q); c.seg(x - 10 + hashN(d + 9210) * 12, base - 4 - hashN(d + 9211) * 20, x - 10.6 + hashN(d + 9210) * 12, base - 1.6 - hashN(d + 9211) * 20, 0.35, dk) }
            c.seg(x + 0.6, base - 25, x + 3.4, base - 28.6, 3.2, fur)
            c.ell(x + 5, base - 30, 3, 2.4, fur); c.ell(x + 7.6, base - 29.4, 1.8, 1.4, fur.shade(0.86)); c.circ(x + 8.8, base - 29.6, 0.45, Col(0x2a2018))
            c.circ(x + 5.4, base - 30.8, 0.4, INK); c.circ(x + 3.2, base - 31.6, 0.8, dk)
            let pull = sin(NOW * 1.4) * 1.4
            c.seg(x + 1, base - 22, x + 7, base - 22 + pull * 0.4, 2.8, fur); c.seg(x + 7, base - 22 + pull * 0.4, x + 12.6, base - 27 + pull, 2.2, fur)
            for q in 0..<3 { c.curve(x + 12.6, base - 27 + pull, x + 14.6 + Double(q) * 0.5, base - 28.6 + pull, x + 14 + Double(q) * 0.8, base - 30.4 + pull, 0.45, Col(0x2a2018)) }
            c.seg(x - 1, base - 20, x + 4, base - 15.6, 2.4, dk); for q in 0..<3 { c.seg(x + 4, base - 15.6, x + 6, base - 14.4 + Double(q) * 0.7, 0.4, Col(0x2a2018)) }
            c.roundCaps(false)
        case 4:
            c.R(x - 80, base + 4, 160, 5, Col(0x5a8aa0, 0.6))
            for q in 0..<8 { let u = (NOW * 0.3 + Double(q) / 8).truncatingRemainder(dividingBy: 1); c.R(x - 80 + u * 160, base + 5 + Double(q % 3), 8, 0.6, Col(0xe8f0f4, 0.6)) }
        case 5:
            for q in 0..<4 {
                let t = NOW * 0.25 + Double(q) * 0.9
                c.save(); c.translate(x - 30 + Double(q) * 20 + sin(t) * 26, 0); c.scale(cos(t) >= 0 ? 1 : -1, 1)
                direWolf(0, base + 1 + Double(q % 2), 1.15, NOW + Double(q))
                c.restore()
            }
        case 6:
            for q in 0..<4 {
                let hx = x - 42 + Double(q) * 28 + sin(NOW * 0.09 + Double(q) * 2) * 10
                grazer(hx, base + Double(q % 2), 1.0, Double(q) * 1.1, false)
            }
        case 7:
            for q in 0..<16 { let d = Double(q); c.seg(x - 8 + hashN(d + 9300) * 16, base, x - 8 + hashN(d + 9310) * 16, base - 2 - hashN(d + 9320) * 6, 0.5, Col(0x7a6248)) }
            c.ell(x + 12, base - 1.4, 2.4, 1.4, Col(0x8a7a6a)); c.circ(x + 14.4, base - 2, 1, Col(0x8a7a6a)); c.seg(x + 9.6, base - 1, x + 6, base - 0.4, 0.3, Col(0x8a7a6a))
        case 8:
            let t = NOW * 0.22
            soar(x + cos(t) * 60, GY - 78 + sin(t) * 10, 44, true)
        case 9:
            // a small hunting band: a hide shelter, a fire, a stone point being worked
            c.poly(Col(0x9a7a56).shade(1 - dark * 0.5), [x - 44, base, x - 30, base - 18, x - 14, base])
            c.seg(x - 30, base - 18, x - 31, base - 22, 0.6, Col(0x5a4030)); c.seg(x - 30, base - 18, x - 28, base - 22, 0.6, Col(0x5a4030))
            fire(x, base + 2)
            villager(x - 12, base, 31, 2); villager(x + 14, base, 32, 0); villager(x + 26, base + 1, 33, 3)
            c.seg(x + 17, base - 1, x + 19, base - 26, 0.5, Col(0x6a4a2e)); c.poly(Col(0xc8c0b0), [x + 18, base - 26, x + 19, base - 30, x + 20, base - 26])
        case 10:
            for q in 0..<5 { juniper(x - 50 + Double(q) * 25, base, 1.1 + hashN(Double(q) + 9400) * 0.5, Double(q) + 9410) }
        case 11:
            for q in 0..<4 {
                let px = x - 30 + Double(q) * 20
                c.R(px - 0.8, base - 14, 1.6, 14, Col(0x5a4030).shade(1 - dark * 0.45))
                for r in 0..<4 { c.poly(Col(0x3a5a3e).shade(1 - dark * 0.45 + Double(r) * 0.04), [px - 8 + Double(r) * 1.6, base - 8 - Double(r) * 5, px, base - 17 - Double(r) * 5, px + 8 - Double(r) * 1.6, base - 8 - Double(r) * 5]) }
            }
        case 12:
            let rock = Col(0x7a6a5a).shade(1 - dark * 0.5)
            c.poly(rock, [x - 38, base, x - 30, base - 12, x - 22, base - 22, x - 4, base - 26.4, x + 12, base - 25, x + 22, base - 14, x + 32, base])
            c.poly(rock.shade(1.22), [x - 22, base - 22, x - 4, base - 26.4, x + 12, base - 25, x + 4, base - 20, x - 14, base - 18])
            c.poly(rock.shade(0.8), [x + 12, base - 25, x + 22, base - 14, x + 32, base, x + 14, base, x + 6, base - 12])
            c.poly(rock.shade(0.9), [x - 38, base, x - 30, base - 12, x - 20, base - 8, x - 22, base])
            c.seg(x - 14, base - 18, x - 18, base, 0.4, rock.shade(0.7)); c.seg(x + 4, base - 20, x + 2, base - 6, 0.4, rock.shade(0.7))
            for q in 0..<5 { c.ell(x - 40 + Double(q) * 19, base + 0.6, 3 - Double(q % 2), 1.4, rock.shade(0.85)) }
            smilodon(x - 6, base - 25.4, 1.1)
        default:
            c.ell(x, base + 8, 110, 7, Col(0x5a4636).shade(1 - dark * 0.5))
        }
    }

    /// A side-by-side in one of the makes you see out here, two seats or four, helmets on, whip flag up.
    private func carTint(_ seed: Double) -> Col {
        let cs: [Col] = [Col(0xd8d4cc), Col(0x3a3a3e), Col(0x8a2a24), Col(0x2e4a6a), Col(0x9a9a98), Col(0xb8a070), Col(0x6a7a5a), Col(0xf4f1ea), Col(0x4a3a2e), Col(0x2f6a6a)]
        return cs[Int(hashN(seed + 31) * 10) % 10].shade(1 - dark * 0.3)
    }
    private func sxs(_ cx: Double, _ base: Double, _ dir: Double, _ brand: Int, _ four: Bool, _ riders: Bool = true) {
        if cx < -60 || cx > W + 60 { return }
        let paints: [(Col, Col)] = [(Col(0xc8281e), Col(0xf4f4f0)), (Col(0xf2c418), Col(0x1c1a1a)), (Col(0x3a9a3a), Col(0x1c1a1a)), (Col(0x2a5ad0), Col(0xf4f4f0)), (Col(0x2a2a2e), Col(0xc8281e)), (Col(0xe8782e), Col(0x1c1a1a)), (Col(0x2fa7a0), Col(0xf4f4f0))]
        let p = paints[brand % 7]
        let body = p.0.shade(1 - dark * 0.4), trim = p.1.shade(1 - dark * 0.4)
        let ext = four ? 9.0 : 0.0
        c.save()
        c.translate(cx, base)
        c.scale(dir, 1)
        c.ell(0, 0.6, 20 + ext / 2, 2, Col(0x000000, 0.22))
        c.poly(body, [-17 - ext, -5, -17 - ext, -11, -9 - ext, -13, 6, -13, 14, -9.6, 19, -8.4, 19, -5])
        c.poly(trim, [-17 - ext, -8, -6 - ext, -10.6, 6, -10.6, 14, -8, 14, -7, -17 - ext, -7])
        let cage = Col(0x1c1a1a)
        c.seg(-14 - ext, -12, -11 - ext, -22, 0.9, cage); c.seg(-11 - ext, -22, 4, -22, 0.9, cage); c.seg(4, -22, 9, -12.6, 0.9, cage)
        c.seg(-3 - ext / 2, -22, -3 - ext / 2, -13, 0.7, cage)
        let seats = riders ? (four ? 2 : 1) : 0
        if !riders { c.RR(-1.4, -17, 4.4, 5.6, 1.4, Col(0x2a2a2e)); if four { c.RR(-10.4, -17, 4.4, 5.6, 1.4, Col(0x2a2a2e)) } }
        for k in 0..<seats {
            let hx = 1.0 - Double(k) * 9
            c.RR(hx - 2.4, -17, 4.4, 5.6, 1.4, [Col(0x3a4a6a), Col(0x7a3a3a)][k % 2])
            c.circ(hx, -18.6, 2.5, [Col(0xf4f4f0), Col(0x2a2a2e), Col(0xe2742e)][(brand + k) % 3]); c.R(hx + 0.6, -19.4, 2, 1.3, Col(0x1a2030))
        }
        c.seg(-15 - ext, -12, -17 - ext, -30, 0.3, Col(0x8a8a88)); c.poly(Col(0xff6a2a), [-17 - ext, -30, -22 - ext, -28.4, -17 - ext, -27])
        c.RR(17.6, -9.4, 1.8, 1.8, 0.5, Col(0xfff2c0))
        // a hard top on the cage with an LED bar, door nets, fender flares, a spare strapped on behind, a skid plate and the number plate
        c.R(-12 - ext, -23.2, 16.4 + ext, 1.4, cage); c.RR(-6, -24.8, 9, 1.4, 0.6, Col(0x2a2a2e)); c.R(-5.4, -24.4, 7.8, 0.6, dark > 0.3 ? Col(0xfffbe0) : Col(0xd8e0e8))
        for q in 0..<3 { c.seg(-7 - ext + Double(q) * 2.4, -12.6, -6 - ext + Double(q) * 2.4, -19, 0.25, Col(0x2a2a2e, 0.8)) }
        c.arcStroke(-11 - ext, -4.6, 6, PI, PI * 2, 1.2, trim.shade(0.5)); c.arcStroke(12, -4.6, 6, PI, PI * 2, 1.2, trim.shade(0.5))
        c.circ(-19.4 - ext, -11, 3.2, Col(0x15120f)); c.circ(-19.4 - ext, -11, 1.4, Col(0x6a6a6a)); c.R(-19.8 - ext, -14.4, 0.8, 6.8, Col(0xf2c14e, 0.8))
        c.R(4, -4.2, 14, 1, Col(0x6a6a70)); c.RR(-17.8 - ext, -8, 2.4, 1.6, 0.3, Col(0xf4f4f0))
        wheel(-11 - ext, 4.6); wheel(12, 4.6)
        c.restore()
        if dark > 0.3 { lights.append((cx + dir * 22, base - 8, 16)) }
    }

    /// Inside Silly Al's: the bar down one side, the pool table in the back room.
    /// The pool table, from above: felt, rails, six pockets, the balls, and your cue when you pull back.
    private func poolOverlay() {
        g.hits.removeAll(keepingCapacity: true)
        g.texts.removeAll(keepingCapacity: true)
        c.R(0, 0, W, H, Col(0x0c0a08, 0.86))
        let t = g.poolRect, R = g.BALL_R
        // rails, felt, diamonds
        c.RR(t.x - 13, t.y - 13, t.w + 26, t.h + 26, 6, Col(0x5a3420))
        c.RR(t.x - 11, t.y - 11, t.w + 22, t.h + 22, 5, Col(0x7a4a2c))
        c.RR(t.x - 5, t.y - 5, t.w + 10, t.h + 10, 3, Col(0x1f6a44))
        c.vfill(t.x, t.y, t.w, t.h, [(0, Col(0x2a8a58)), (0.5, Col(0x2f9660)), (1, Col(0x27824f))])
        // the lamp over the table pooling light on the felt, a shadow under each cushion, grain in the rails, brass corners, a cube of chalk
        c.glow(t.x + t.w / 2, t.y + t.h / 2, t.w * 0.55, Col(0xfff2c0, 0.12), Col(0xfff2c0, 0))
        c.vfill(t.x, t.y, t.w, 3, [(0, Col(0x000000, 0.22)), (1, Col(0x000000, 0))]); c.vfill(t.x, t.y + t.h - 3, t.w, 3, [(0, Col(0x000000, 0)), (1, Col(0x000000, 0.16))])
        for q in 0..<4 {
            c.R(t.x - 9, t.y - 11.6 + Double(q) * 1.5, t.w + 18, 0.25, Col(0x3a2010, 0.3)); c.R(t.x - 9, t.y + t.h + 6 + Double(q) * 1.5, t.w + 18, 0.25, Col(0x3a2010, 0.3))
        }
        let brass: [(Double, Double)] = [(t.x - 13, t.y - 13), (t.x + t.w + 7, t.y - 13), (t.x - 13, t.y + t.h + 7), (t.x + t.w + 7, t.y + t.h + 7)]
        for b0 in brass { c.RR(b0.0, b0.1, 6, 6, 1.5, Col(0xc8a04a)); c.circ(b0.0 + 3, b0.1 + 3, 0.8, Col(0x8a6a2a)) }
        c.RR(t.x + t.w * 0.56, t.y + t.h + 6.2, 3.4, 3.4, 0.5, Col(0x3a6ea5)); c.R(t.x + t.w * 0.56 + 0.8, t.y + t.h + 7, 1.8, 1.8, Col(0x8ab4e8))
        for q in 1..<8 where q != 4 { let dx = t.x + t.w * Double(q) / 8; c.circ(dx, t.y - 8, 0.9, Col(0xf4f1ea)); c.circ(dx, t.y + t.h + 8, 0.9, Col(0xf4f1ea)) }
        for q in 1..<4 { let dy = t.y + t.h * Double(q) / 4; c.circ(t.x - 8, dy, 0.9, Col(0xf4f1ea)); c.circ(t.x + t.w + 8, dy, 0.9, Col(0xf4f1ea)) }
        c.R(t.x + t.w * 0.25, t.y, 0.5, t.h, Col(0xffffff, 0.14)); c.circ(t.x + t.w * 0.7, t.y + t.h / 2, 0.9, Col(0xffffff, 0.3))
        for p in g.pockets { c.circ(p.0, p.1, 7.4, Col(0x2a1a10)); c.circ(p.0, p.1, 6, Col(0x0a0806)) }
        let cols: [Col] = [Col(0xf6f2e6), Col(0xf2c14e), Col(0x2e5aa8), Col(0xc8281e), Col(0x6a3a8a), Col(0xe8782e), Col(0x2f8a4a), Col(0x141414)]
        for b in g.balls where !b.inn {
            c.circ(b.x + 1, b.y + 1.4, R, Col(0x000000, 0.3))
            c.circ(b.x, b.y, R, cols[b.k])
            if b.k == 7 { c.circ(b.x, b.y, 1.7, Col(0xf6f2e6)); g.text("8", b.x, b.y + 0.3, 2.2, INK, bold: true) }
            else if b.k > 0 { c.circ(b.x, b.y, 1.5, Col(0xf6f2e6, 0.9)) }
            c.circ(b.x - 1.4, b.y - 1.5, 1.1, Col(0xffffff, 0.65))
            c.arcStroke(b.x, b.y, R - 0.5, PI * 0.05, PI * 0.6, 1, Col(0x000000, 0.2))
        }
        // aiming: a guide line out from the white ball, and the cue drawn back behind it
        if let a = g.poolAim, let cue = g.balls.first, !cue.inn {
            let dx = cue.x - a.0, dy = cue.y - a.1, d = (dx * dx + dy * dy).squareRoot()
            if d > 8 {
                let ux = dx / d, uy = dy / d, pw = min(d, 70) / 70
                var s = R + 2
                while s < 40 + pw * 120 { c.circ(cue.x + ux * s, cue.y + uy * s, 0.7, Col(0xffffff, 0.6)); s += 5 }
                let back = R + 3 + pw * 18
                c.seg(cue.x - ux * back, cue.y - uy * back, cue.x - ux * (back + 120), cue.y - uy * (back + 120), 2.2, Col(0xd8b07a))
                c.seg(cue.x - ux * (back + 70), cue.y - uy * (back + 70), cue.x - ux * (back + 120), cue.y - uy * (back + 120), 2.8, Col(0x3a2414))
                c.seg(cue.x - ux * back, cue.y - uy * back, cue.x - ux * (back + 2), cue.y - uy * (back + 2), 2.2, Col(0x5a8ac8))
                c.RR(W / 2 - 40, H - 14, 80, 4, 2, Col(0xffffff, 0.2)); c.RR(W / 2 - 40, H - 14, 80 * pw, 4, 2, pw > 0.8 ? REDC : GOLD)
            }
        }
        // the score line, the balls still up, and a way out
        g.text("POOL AT SILLY AL'S", t.x - 10, 14, 5.6, GOLD, align: 1, bold: true)
        g.text("Shots left: \(g.poolShots)", t.x - 10, 24, 4.6, CREAM, align: 1)
        var lx = t.x + t.w / 2 - 30
        for k in 1...7 {
            let up = g.balls.contains { $0.k == k && !$0.inn }
            if k == 7 { c.circ(lx, 18, 4, Col(0xf6f2e6, up ? 0.8 : 0.2)) }
            c.circ(lx, 18, 3.4, cols[k].alpha(up ? 1 : 0.22)); if k == 7 { g.text("8", lx, 18.3, 2, up ? CREAM : CREAM.alpha(0.3), bold: true) }
            lx += 10
        }
        let r = W - g.safeR - 10
        c.RR(r - 50, 8, 50, 18, 9, Col(0x3a2a20))
        g.text(g.poolDone == 0 ? "LEAVE" : "DONE", r - 25, 17, 5.2, CREAM, bold: true)
        g.hits.append(Hit(id: 350, x: r - 56, y: 2, w: 62, h: 30))
        if g.poolMsgT > 0 { g.text(g.poolMsg, W / 2, t.y + t.h + 20, 5, g.poolDone == 1 ? GOLD : CREAM, bold: true, plate: true) }
        if g.poolDone != 0 { g.text("Tap anywhere to go back to the bar", W / 2, t.y + t.h / 2, 6, CREAM, bold: true, plate: true) }
    }

    private func alsOverlay() {
        g.hits.removeAll(keepingCapacity: true)
        g.texts.removeAll(keepingCapacity: true)
        c.R(0, 0, W, H, Col(0x0c0a08, 0.7))
        g.hits.append(Hit(id: -2, x: 0, y: 0, w: W, h: H))
        let x0 = g.safeL + 10, x1 = W - g.safeR - 10, y0 = 5.0, y1 = H - 5
        let w = x1 - x0
        // the room is drawn big: a low ceiling, so people fill it
        let RW = 118.0
        let S = min((w - 6) / RW, (y1 - y0 - 20) / 46.5)
        let ox = x0 + (w - RW * S) / 2, oy = y1 - 4 - 12 * S
        func sx(_ u: Double) -> Double { return ox + u * S }
        func sy(_ v: Double) -> Double { return oy + v * S }
        let pt = sy(-34) - 14
        c.RR(x0, pt, w, y1 - pt, 5, Col(0x21140f))
        g.text("SILLY AL'S", x0 + 9, pt + 7.4, 7, GOLD, align: 1, bold: true)
        g.text("\(Int(g.money)) coins  ·  \(g.cred) cred      order off the chalkboard  ·  tap the pool table  ·  tap the floor to leave", x1 - 9, pt + 7.4, 3.4, CREAM.alpha(0.85), align: 2)
        g.hits.append(Hit(id: 62, x: ox, y: sy(-34), w: RW * S, h: 34 * S))
        c.save()
        c.translate(ox, oy)
        c.scale(S, S)
        let woodD = Col(0x4a2a1a), woodM = Col(0x7a4a2a), woodL = Col(0xb8742e), brass = Col(0xd8b048)
        // plaster wall, stained and patched, over dark plank wainscot
        c.R(0, -34, RW, 34, Col(0xd6b676))
        for q in 0..<90 {
            let d = Double(q)
            c.R(hashN(d + 9601) * RW, -31 + hashN(d + 9602) * 17, 0.3 + hashN(d + 9603) * 1.4, 0.2, Col(0xbf9e5e, 0.7))
        }
        c.ell(60, -27, 9, 2.4, Col(0xc8a868, 0.6)); c.ell(20, -19, 6, 3, Col(0xdcc088, 0.5))
        c.R(0, -13, RW, 13, Col(0x6a3e26))
        var pl = 0.0
        while pl < RW { c.R(pl, -13, 0.2, 13, woodD); c.R(pl + 1.2, -13 + hashN(pl) * 9, 0.15, 2.4, Col(0x5a321e)); pl += 2.6 }
        c.R(0, -13.7, RW, 0.9, Col(0x8a5a36)); c.R(0, -0.9, RW, 0.9, Col(0x3a2418))
        // a low ceiling: stained drop tiles between dark beams
        c.R(0, -34, RW, 3, Col(0xe4dccb))
        var tl = 0.0
        while tl < RW { c.R(tl, -34, 0.15, 3, Col(0xb4ac9c)); tl += 5 }
        c.ell(44, -32.6, 4, 0.8, Col(0xc8b48a, 0.8)); c.ell(97, -32.4, 3, 0.7, Col(0xc8b48a, 0.8))
        c.R(0, -31.2, RW, 0.6, woodD)
        for q in 0..<5 { c.R(8 + Double(q) * 25, -34, 1.8, 3.6, Col(0x5a3a26)) }
        // red and cream checkerboard tile, scuffed
        c.R(0, 0, RW, 12, Col(0xe6dcc8))
        for r in 0..<3 {
            var q = 0
            while Double(q) * 4 < RW { if (q + r) % 2 == 0 { c.R(Double(q) * 4, Double(r) * 4, min(4, RW - Double(q) * 4), 4, Col(0xa63a2c)) }; q += 1 }
        }
        for q in 0..<14 { c.ell(hashN(Double(q) + 9611) * RW, 1 + hashN(Double(q) + 9612) * 10, 2.4, 0.5, Col(0x3a2418, 0.12)) }
        // a string of pennants and a row of old licence plates up under the ceiling
        for q in 0..<24 {
            let u = 2 + Double(q) * 3.5
            if u > 84 { break }
            c.poly([Col(0xc8281e), Col(0xf2c418), Col(0x2e5a9a), Col(0x3a8a4a)][q % 4], [u, -30.6, u + 2.6, -30.6, u + 1.3, -28.4 + sin(Double(q)) * 0.3])
        }
        // ---- the bar ----
        // back bar: carved shelves around a spotted mirror, bottles two deep, a register, a TV with the game on
        c.R(3, -28, 36, 15, woodD); c.R(3, -28.8, 36, 1, woodL)
        c.R(4.4, -27, 33.2, 12.4, Col(0x9ab0b4)); c.poly(Col(0xffffff, 0.25), [8, -27, 14, -27, 8, -14.6, 4.4, -14.6])
        for q in 0..<7 { c.circ(6 + hashN(Double(q) + 9620) * 30, -26 + hashN(Double(q) + 9621) * 10, 0.3, Col(0x6a7a7c, 0.6)) }
        let glassC: [Col] = [Col(0x4a9a6a), Col(0xd8a850), Col(0xb86a4a), Col(0x6a90d0), Col(0xe8e0c0), Col(0x7a3a2a)]
        for r in 0..<2 {
            let sv = -21.4 + Double(r) * 6.4
            c.R(4.4, sv, 33.2, 0.6, woodL)
            for q in 0..<16 {
                let bu = 5.4 + Double(q) * 2
                let bh = 3 + hashN(Double(q + r * 20) + 9630) * 1.6
                c.RR(bu, sv - bh, 1.3, bh, 0.4, glassC[(q * 3 + r) % 6]); c.R(bu + 0.4, sv - bh - 0.9, 0.5, 1, glassC[(q * 3 + r) % 6].shade(0.8))
                c.R(bu + 0.15, sv - bh * 0.6, 1, 1, Col(0xf4f0e0, 0.8))
            }
        }
        c.R(3, -13.6, 36, 0.8, woodL)
        // the TV
        c.RR(41, -30, 11, 7.4, 0.6, Col(0x141414)); c.R(41.6, -29.4, 9.8, 6.2, Col(0x3a8a4a))
        c.R(46.4, -29.4, 0.2, 6.2, Col(0xffffff, 0.6)); c.circ(46.5 + sin(NOW * 1.3) * 3.4, -26.4 + cos(NOW * 1.9) * 1.6, 0.4, Col(0xffffff))
        c.R(41.6, -24, 9.8, 0.8, Col(0x1a2a5a)); c.R(46, -22.6, 1, 1.2, Col(0x2a2a2a))
        // the bartender, behind the counter
        person(25, -0.4, 640, -1, 0, false)
        c.seg(21.4, -13.4, 19, -12.2, 1.2, Col(0xe8e0d0))
        // the counter: thick wood top, padded rail, panelled front, brass foot rail
        c.R(2.4, -12.4, 45.2, 1.3, woodL); c.R(2.4, -12.4, 45.2, 0.35, Col(0xd89848)); c.RR(2, -11.3, 46, 1.2, 0.6, Col(0x5a1e16))
        c.R(3.4, -10.1, 43.6, 10.1, woodM)
        for q in 0..<6 { c.RR(4.4 + Double(q) * 7.2, -9, 6, 7, 0.5, Col(0x6a3e22)); c.RR(5.2 + Double(q) * 7.2, -8.2, 4.4, 5.4, 0.4, woodM) }
        c.R(3.4, -1.9, 43.6, 0.45, brass); for q in 0..<5 { c.R(6 + Double(q) * 9.6, -1.9, 0.4, 1.9, brass) }
        // on the bar: a tap tower, glasses, a pizza on a stand, shakers, a tip jar
        c.R(31.2, -16.4, 3.6, 1, Col(0xc8c8cc)); c.R(32.6, -15.4, 0.8, 3, Col(0xa8a8ac))
        for q in 0..<3 { c.R(31.5 + Double(q) * 1.1, -18.6, 0.6, 2.3, [Col(0xc8281e), Col(0xf2c418), Col(0x2e5a9a)][q]) }
        for q in 0..<4 { c.poly(Col(0xf0d890, 0.9), [36 + Double(q) * 2.2, -12.4, 36.3 + Double(q) * 2.2, -15, 37.5 + Double(q) * 2.2, -15, 37.8 + Double(q) * 2.2, -12.4]); c.R(36.3 + Double(q) * 2.2, -15.4, 1.2, 0.5, Col(0xffffff)) }
        c.R(11.6, -13.6, 0.5, 1.2, Col(0xc8c8cc)); c.ell(11.8, -13.8, 4.2, 0.8, Col(0xc8c8cc)); c.ell(11.8, -14.2, 3.8, 0.7, Col(0xe0a84a)); for q in 0..<5 { c.circ(9.4 + Double(q) * 1.2, -14.3, 0.3, Col(0xa82a1e)) }
        c.RR(17, -14.4, 0.9, 2, 0.3, Col(0xf4f4f0)); c.RR(18.2, -14.4, 0.9, 2, 0.3, Col(0xa83a2c)); c.RR(4.4, -15, 1.8, 2.6, 0.4, Col(0xc8e0e8, 0.8)); c.R(4.8, -13.6, 1, 1, Col(0x5a8a4a))
        // stools and the regulars
        for q in 0..<5 {
            let u = 7.5 + Double(q) * 9
            c.R(u - 0.3, -7.2, 0.6, 7.2, Col(0x9a9ea4)); c.ell(u, -0.2, 2.2, 0.5, Col(0x6a6e74)); c.R(u - 1.4, -3, 2.8, 0.3, Col(0x9a9ea4))
            c.RR(u - 2.2, -8.2, 4.4, 1.3, 0.6, Col(0x8a2e1e)); c.R(u - 2.2, -7.2, 4.4, 0.3, brass)
            if q == 0 || q == 2 || q == 3 { seated(u, -8.4, 610 + q, 0.3) }
        }
        // three pendant lamps over the bar
        for q in 0..<3 {
            let u = 9 + Double(q) * 14
            c.R(u - 0.1, -31, 0.2, 4.4, Col(0x2a2a2a)); c.poly(Col(0x8a2e1e), [u - 2.2, -24.6, u - 1, -26.8, u + 1, -26.8, u + 2.2, -24.6])
            c.glow(u, -23, 9, Col(0xffe0a0, 0.3), Col(0xffe0a0, 0))
        }
        // ---- the middle of the room ----
        // the chalkboard menu
        c.RR(52, -30, 22, 15.4, 0.6, woodL); c.R(52.8, -29.2, 20.4, 13.8, Col(0x243028))
        for q in 0..<12 { c.R(53.4 + hashN(Double(q) + 9640) * 18, -28.6 + hashN(Double(q) + 9641) * 12.6, 1.6, 0.15, Col(0xffffff, 0.08)) }
        c.R(52, -14.8, 22, 0.6, woodM); c.R(58, -15.2, 1.6, 0.4, Col(0xf4f4f0)); c.R(61, -15.2, 1.2, 0.4, Col(0xf2c418))
        // a ceiling fan turning slowly
        for fu in [46.0, 79.0] {
            c.R(fu - 0.2, -31, 0.4, 1.4, Col(0x3a3a3a)); c.ell(fu, -29.4, 1.2, 0.5, brass)
            for k in 0..<4 { let a = NOW * 2.4 + Double(k) * PI / 2; c.seg(fu, -29.4, fu + cos(a) * 7, -29.4 + sin(a) * 0.7, 0.8, woodM) }
        }
        // a booth: red vinyl benches, a checked cloth, a pie and a pitcher
        c.RR(50.4, -13, 4.4, 13, 1, Col(0x8a2e1e)); c.R(51, -12, 0.3, 10, Col(0x6a1e12)); c.R(53.2, -12, 0.3, 10, Col(0x6a1e12))
        c.RR(71.2, -13, 4.4, 13, 1, Col(0x8a2e1e)); c.R(72, -12, 0.3, 10, Col(0x6a1e12)); c.R(74.2, -12, 0.3, 10, Col(0x6a1e12))
        c.R(62.4, -7.6, 1.2, 7.6, Col(0x5a5a5a)); c.R(56, -8.8, 14, 1, woodL)
        for q in 0..<7 { c.R(56 + Double(q) * 2, -8.8, 1, 2.6, q % 2 == 0 ? Col(0xc8281e) : Col(0xf4f4f0)); c.R(57 + Double(q) * 2, -8.8, 1, 2.6, q % 2 == 0 ? Col(0xf4f4f0) : Col(0xc8281e)) }
        c.ell(62.4, -9.2, 3.6, 0.7, Col(0xc8c8cc)); c.ell(62.4, -9.5, 3.2, 0.6, Col(0xe0a84a)); for q in 0..<4 { c.circ(60.6 + Double(q) * 1.2, -9.6, 0.3, Col(0xa82a1e)) }
        c.poly(Col(0xf0d890, 0.9), [67, -8.8, 66.8, -12.4, 69, -12.4, 68.8, -8.8]); c.RR(58, -11.4, 0.9, 2.6, 0.3, Col(0xa83a2c))
        // framed photos, a dartboard, a jukebox glowing in the corner
        for q in 0..<3 {
            let fu = 76.4 + Double(q % 2) * 4.6, fv = -27.4 + Double(q / 2) * 5.4
            c.R(fu, fv, 3.8, 4.4, woodD); c.R(fu + 0.5, fv + 0.5, 2.8, 3.4, [Col(0xc8b89a), Col(0x9ab0c8), Col(0xd8c0a0)][q]); c.ell(fu + 1.9, fv + 2.6, 1, 0.8, Col(0x5a4a3a, 0.7))
        }
        c.circ(82.4, -19.4, 2.6, Col(0x1c1a1a)); c.circ(82.4, -19.4, 2.1, Col(0xe8e0c8)); c.circ(82.4, -19.4, 1.3, Col(0x2a6a3a)); c.circ(82.4, -19.4, 0.5, Col(0xc8281e))
        for q in 0..<8 { let a = Double(q) / 8 * PI * 2; c.seg(82.4, -19.4, 82.4 + cos(a) * 2.1, -19.4 + sin(a) * 2.1, 0.1, Col(0x1c1a1a)) }
        c.RR(77, -13.4, 6.4, 13.4, 2.4, Col(0x7a2218)); c.RR(77.8, -12.4, 4.8, 5.4, 2, Col(0xf8d880))
        for q in 0..<3 { c.R(78.2 + Double(q) * 1.5, -12 , 1, 4.6, [Col(0xff5a6a), Col(0x5ad0ff), Col(0x8aff7a)][q].alpha(0.5 + 0.4 * sin(NOW * 3 + Double(q) * 2))) }
        c.R(77.8, -6, 4.8, 0.5, brass); c.R(78.4, -4.6, 3.6, 3, Col(0x3a2418)); c.glow(80.2, -9, 8, Col(0xffd880, 0.22), Col(0xffd880, 0))
        // ---- the back room: deep green walls, the table under a long shaded lamp ----
        c.R(86, -31, 32, 18, Col(0x2e4a3a)); c.R(84.6, -31, 1.6, 31, Col(0x5a3a26)); c.R(84.6, -31, 33.4, 1, Col(0x5a3a26))
        for q in 0..<30 { c.R(86.4 + hashN(Double(q) + 9650) * 31, -30 + hashN(Double(q) + 9651) * 16, 1.2, 0.15, Col(0x24402e)) }
        // cue rack, score beads, a beer mirror
        c.R(108.4, -27, 7, 12, woodD); for q in 0..<4 { c.seg(109.6 + Double(q) * 1.5, -26.2, 109.6 + Double(q) * 1.5, -15.6, 0.3, Col(0xd8b878)); c.R(109.4 + Double(q) * 1.5, -17, 0.4, 1.4, Col(0x1c1a1a)) }
        c.seg(88, -28.6, 100, -28.6, 0.15, Col(0x1c1a1a)); for q in 0..<14 { c.circ(88.6 + Double(q) * 0.8 + (q > 8 ? 1.4 : 0), -28.6, 0.35, q % 2 == 0 ? Col(0xc8281e) : Col(0xf4f4f0)) }
        c.R(88, -25.4, 6.4, 5, brass); c.R(88.5, -24.9, 5.4, 4, Col(0x8aa8b0)); c.ell(91.2, -22.9, 1.8, 1.2, Col(0xc8281e, 0.7))
        // the lamp
        c.seg(97, -31, 97, -24, 0.15, brass); c.seg(107, -31, 107, -24, 0.15, brass)
        c.poly(Col(0x2a6a3a), [93, -21.4, 95.4, -24, 108.6, -24, 111, -21.4]); c.R(93, -21.6, 18, 0.5, brass)
        c.poly(Col(0xffe8b0, 0.16), [94, -21, 110, -21, 115, -10.6, 89, -10.6])
        // the table, side on
        c.RR(89.6, -10.8, 24.8, 2.4, 0.8, Col(0x5a3018)); c.R(90.6, -10.8, 22.8, 0.7, Col(0x2f8a4a))
        for q in 0..<3 { c.circ(90.4 + Double(q) * 11.6, -9.4, 0.6, Col(0x12100e)); c.circ(92.6 + Double(q) * 9.2, -8.9, 0.25, Col(0xe8e0d0)) }
        c.R(91.4, -8.4, 21.2, 2.4, Col(0x4a2814)); c.poly(Col(0x3a2010), [92, -6, 95, -6, 94.2, 0, 92.6, 0]); c.poly(Col(0x3a2010), [109, -6, 112, -6, 111.4, 0, 109.8, 0])
        let balls: [Col] = [Col(0xf2c418), Col(0x2a5ad0), Col(0xc8281e), Col(0x6a3a8a), Col(0xe8782e), Col(0x1c1a1a), Col(0xf4f4f0)]
        for q in 0..<7 { c.circ(93 + hashN(Double(q) + 9500) * 18, -11.4, 0.6, balls[q]) }
        person(87.4, 0.6, 655, 1, 0, false); c.seg(88.6, -10.4, 96, -12.2, 0.3, Col(0xd8b878))
        person(115.4, 0.6, 660, -1, 0, false); c.seg(116.6, 0, 116, -17, 0.3, Col(0xd8b878))
        // the air in the room: dust turning in the lamplight, a haze hanging under the ceiling, peanut shells on the tile
        for q in 0..<26 {
            let md = Double(q)
            c.circ(hashN(md + 9690) * RW + sin(NOW * 0.4 + md) * 1.5, -30 + hashN(md + 9691) * 26 + sin(NOW * 0.3 + md * 2) * 1.2, 0.12 + hashN(md + 9692) * 0.1, Col(0xffe8b0, 0.2 + 0.25 * abs(sin(NOW * 0.9 + md))))
        }
        c.vfill(0, -31, RW, 7, [(0, Col(0xd8c8a8, 0.16)), (1, Col(0xd8c8a8, 0))])
        for q in 0..<18 { let md = Double(q); c.ell(hashN(md + 9693) * RW, 1 + hashN(md + 9694) * 10, 0.5, 0.25, Col(0xc8a070, 0.7)) }
        // soft dark at the corners so the lamps do the lighting
        c.poly(Col(0x000000, 0.22), [0, -34, 10, -34, 0, -20]); c.poly(Col(0x000000, 0.22), [RW, -34, RW - 10, -34, RW, -20])
        c.restore()
        // words and taps, in screen space
        g.text("TODAY", sx(63), sy(-27.6), 1.5 * S, Col(0xf2e8c8), bold: true)
        let menu: [(String, String)] = [("Pizza", "10"), ("Big salad", "8"), ("Cold beer", "5")]
        for q in 0..<3 {
            let v = -24.4 + Double(q) * 3.2
            g.text(menu[q].0, sx(54), sy(v), 1.45 * S, Col(0xf4f4f0), align: 1, bold: true)
            g.text(menu[q].1, sx(72), sy(v), 1.45 * S, GOLD, align: 2, bold: true)
            g.hits.append(Hit(id: 340 + q, x: sx(52), y: sy(v - 1.6), w: 22 * S, h: 3.2 * S))
        }
        g.hits.append(Hit(id: 58, x: sx(87), y: sy(-25), w: 30 * S, h: 26 * S))
        tapArrow(sx(102), sy(-13.4), "Tap for a game")
        if g.mapMsgT > 0 { g.text(g.mapMsg, (x0 + x1) / 2, sy(4), 5.4, CREAM.alpha(clampD(g.mapMsgT, 0, 1)), bold: true, plate: true) }
    }

    /// Your own touches on your rig: a painted stripe down the side and a flag flying off the back.
    private func rigCustom(_ cx: Double, _ base: Double, _ def: RigDef, _ dir: Double, _ s: Double) {
        let len = def.len * s, high = def.high * s
        if g.stripe > 0 {
            let col = STRIPES[g.stripe % STRIPES.count].shade(1 - dark * 0.4)
            c.R(cx - len * 0.36, base - high * 0.44, len * 0.72, 1.5 * s, col)
            c.R(cx - len * 0.36, base - high * 0.44 - 1.3 * s, len * 0.72, 0.5 * s, col.shade(1.3))
        }
        if g.flag > 0 {
            let fx = cx - dir * len * 0.47
            let ty = base - high - 15 * s
            c.R(fx - 0.3 * s, ty, 0.6 * s, 15 * s + high * 0.4, Col(0xc8c8c4).shade(1 - dark * 0.4))
            let wv = sin(NOW * 5) * 0.9 * s
            let a = FLAGS[g.flag % FLAGS.count]
            c.poly(a.0.shade(1 - dark * 0.4), [fx, ty, fx - dir * 5 * s, ty + 0.4 * s + wv, fx - dir * 10 * s, ty + wv * 0.4, fx - dir * 10 * s, ty + 6 * s + wv * 0.4, fx - dir * 5 * s, ty + 6.4 * s + wv, fx, ty + 6 * s])
            c.poly(a.1.shade(1 - dark * 0.4), [fx, ty + 2 * s, fx - dir * 5 * s, ty + 2.4 * s + wv, fx - dir * 10 * s, ty + 2 * s + wv * 0.4, fx - dir * 10 * s, ty + 4 * s + wv * 0.4, fx - dir * 5 * s, ty + 4.4 * s + wv, fx, ty + 4 * s])
        }
    }
    /// The flag you picked flies from a whip on your toy too.
    private func toyFlag(_ x: Double, _ y: Double, _ dir: Double) {
        if g.flag <= 0 { return }
        let fx = x - dir * 9, ty = y - 27
        c.seg(fx, y - 8, fx - dir * 0.8, ty, 0.3, Col(0xc8c8c4))
        let wv = sin(NOW * 6) * 0.7
        let a = FLAGS[g.flag % FLAGS.count]
        c.poly(a.0.shade(1 - dark * 0.4), [fx - dir * 0.8, ty, fx - dir * 7, ty + 0.6 + wv, fx - dir * 7, ty + 4.2 + wv, fx - dir * 0.8, ty + 4])
        c.poly(a.1.shade(1 - dark * 0.4), [fx - dir * 0.8, ty + 1.4, fx - dir * 7, ty + 1.9 + wv, fx - dir * 7, ty + 3 + wv, fx - dir * 0.8, ty + 2.7])
    }
    private func customOverlay() {
        g.hits.removeAll(keepingCapacity: true)
        g.texts.removeAll(keepingCapacity: true)
        c.R(0, 0, W, H, Col(0x0c0a08, 0.6))
        g.hits.append(Hit(id: -2, x: 0, y: 0, w: W, h: H))
        let pw = 230.0, ph = min(H - 12, 150.0), x0 = W / 2 - pw / 2, y0 = (H - ph) / 2
        c.RR(x0, y0, pw, ph, 6, Col(0xeadfc4))
        g.hits.append(Hit(id: 62, x: x0, y: y0, w: pw, h: ph))
        let ink = Col(0x3a2c1e)
        g.text("MAKE IT YOURS", x0 + 10, y0 + 10, 7, ink, align: 1, bold: true)
        g.text("tap outside to finish", x0 + pw - 10, y0 + 10, 3.4, ink.alpha(0.6), align: 2)
        let def = RIGS[g.rig.rawValue]
        let sc = min(1.0, 150 / def.len)
        c.RR(x0 + 10, y0 + 18, pw - 20, ph - 74, 3, Col(0xbfd8e8))
        c.R(x0 + 10, y0 + ph - 64, pw - 20, 8, Col(0xd8bc90))
        rig(g.rig, W / 2, y0 + ph - 62, g.panels, 1, sc)
        rigCustom(W / 2, y0 + ph - 62, def, 1, sc)
        g.text("Stripe", x0 + 12, y0 + ph - 41, 4.2, ink, align: 1, bold: true)
        for q in 0..<8 {
            let bx = x0 + 44 + Double(q) * 22
            c.RR(bx, y0 + ph - 48, 18, 13, 3, q == 0 ? Col(0xffffff, 0.6) : STRIPES[q])
            if q == 0 { g.text("none", bx + 9, y0 + ph - 41.4, 3, ink) }
            if q == g.stripe { c.RR(bx - 1.2, y0 + ph - 49.2, 20.4, 15.4, 3.6, GOLD.alpha(0.0)); c.R(bx + 2, y0 + ph - 34, 14, 1.4, ink) }
            g.hits.append(Hit(id: 310 + q, x: bx - 2, y: y0 + ph - 50, w: 22, h: 18))
        }
        g.text("Flag", x0 + 12, y0 + ph - 19, 4.2, ink, align: 1, bold: true)
        for q in 0..<7 {
            let bx = x0 + 44 + Double(q) * 22
            c.RR(bx, y0 + ph - 26, 18, 13, 3, q == 0 ? Col(0xffffff, 0.6) : FLAGS[q].0)
            if q > 0 { c.R(bx, y0 + ph - 21.6, 18, 4.2, FLAGS[q].1) } else { g.text("none", bx + 9, y0 + ph - 19.4, 3, ink) }
            if q == g.flag { c.R(bx + 2, y0 + ph - 12, 14, 1.4, ink) }
            g.hits.append(Hit(id: 320 + q, x: bx - 2, y: y0 + ph - 28, w: 22, h: 18))
        }
    }

    /// A real desert wash now and then: a pale sandy channel cutting across the flat, cut banks, cobbles, drift, trees along it.
    private func washes() {
        let ar = g.area
        if [Area.main, .tyson, .intaglios].contains(ar) { return }
        for k in 0..<2 {
            let hk = hashN(Double(ar.rawValue) * 3.7 + Double(k) * 11 + 9800)
            if hk < 0.25 { continue }
            let wx = g.WORLD * (k == 0 ? 0.2 + hk * 0.14 : 0.62 + hk * 0.16)
            if g.spots.contains(where: { abs($0.x - wx) < 110 }) { continue }
            let sx = wx - cam
            if sx < -140 || sx > W + 140 { continue }
            let d = H - GY
            let lean = (hk - 0.5) * 90
            let tl = sx - 20, tr = sx + 20, bl = sx - 44 + lean, br = sx + 44 + lean
            let sand = Col(0xf0e0bc).shade(1 - dark * 0.5)
            c.poly(sand, [tl, GY, tr, GY, br, H, bl, H])
            c.seg(tl, GY, bl, H, 1.6, Col(0x8a6a48, 0.8).shade(1 - dark * 0.5))
            c.seg(tl - 1.4, GY, bl - 2.4, H, 0.6, Col(0xf8ecd0, 0.6))
            c.seg(tr, GY, br, H, 1.1, Col(0xa8845c, 0.7).shade(1 - dark * 0.5))
            for q in 0..<22 {
                let dq = Double(q)
                let v = hashN(dq + hk * 100 + 9810), uu = 0.08 + hashN(dq + hk * 100 + 9820) * 0.84
                let lx = tl + (bl - tl) * v, rx = tr + (br - tr) * v
                let px = lx + (rx - lx) * uu, py = GY + v * d
                if q % 3 == 0 { c.seg(px - 3, py, px + 3, py + 0.5, 0.3, Col(0xc8b088, 0.7)) }
                else { let r = 0.5 + hashN(dq + 9830) * (0.8 + v * 1.4); c.ell(px, py, r, r * 0.7, [Col(0x8a8078), Col(0xb0a090), Col(0x6a5a50)][q % 3].shade(1 - dark * 0.5)) }
            }
            // ripple marks left by the last flood, and a line of coyote tracks wandering down the sand
            for q in 0..<7 {
                let v = 0.12 + Double(q) * 0.125
                let lx = tl + (bl - tl) * v, rx = tr + (br - tr) * v, py = GY + v * d
                c.curve(lx + 4, py, (lx + rx) / 2, py + 1.2 + v * 1.4, rx - 4, py, 0.3, Col(0xd8c49a, 0.8).shade(1 - dark * 0.5))
            }
            for q in 0..<9 {
                let v = 0.1 + Double(q) * 0.1
                let lx = tl + (bl - tl) * v, rx = tr + (br - tr) * v
                c.ell(lx + (rx - lx) * 0.68 + (q % 2 == 0 ? 0.8 : -0.8), GY + v * d, 0.5 + v * 0.4, 0.3 + v * 0.2, Col(0x8a6a48, 0.5))
            }
            let vd = 0.55
            c.roundCaps(true)
            c.seg(tl + (bl - tl) * vd + 6, GY + vd * d, tl + (bl - tl) * vd + 22, GY + vd * d - 1.6, 1.2, Col(0x9a8a78).shade(1 - dark * 0.5))
            c.seg(tl + (bl - tl) * vd + 14, GY + vd * d - 0.8, tl + (bl - tl) * vd + 17, GY + vd * d - 3.4, 0.5, Col(0x9a8a78).shade(1 - dark * 0.5))
            c.roundCaps(false)
            if g.weather == 3 && g.phase == .play {
                c.poly(Col(0x8a6a48, 0.75), [tl + 3, GY, tr - 3, GY, br - 6, H, bl + 6, H])
            }
            if !g.iceAge && !g.deep { paloverde(sx - 38, GY + 1, hk * 50 + 3); ironwood(sx + 40, GY + 1, hk * 70 + 5, 0.8); mesquite(sx + 4, GY + 1, hk * 90 + 7, 0.5) }
        }
    }

    /// The small stuff lying around: fire rings, cairns, old tires, signs and stakes out in the desert; street furniture in town.
    private func clutter() {
        if g.inPast || g.phase == .title { return }
        let ar = g.area
        let town = ar == .main || ar == .tyson
        let cell = town ? 74.0 : 96.0
        let sh = 1 - dark * 0.5
        // smaller still: sparrows pecking and a blown flyer in town; out in the desert burrows, ant hills and dead cholla wood
        var m = floor((cam - 40) / 61)
        while m * 61 < cam + W + 40 {
            let hm = hashN(m * 2.3 + Double(ar.rawValue) * 7 + 9950)
            let mx = m * 61 + hashN(m + 9960) * 50 - cam
            let mseed = m
            m += 1
            if hm < 0.45 { continue }
            if town {
                if hm < 0.7 && dark < 0.5 {
                    for q in 0..<3 {
                        let bq = Double(q)
                        let bx = mx + bq * 3.4, by = GY + 3 + bq * 0.8
                        let peck = sin(NOW * 6 + mseed + bq * 2) > 0.5 ? 0.6 : 0.0
                        c.ell(bx, by - 1, 1.1, 0.8, Col(0x8a6a4a).shade(sh)); c.circ(bx + 0.9, by - 1.5 + peck, 0.55, Col(0x6a4a34).shade(sh)); c.seg(bx - 1, by - 1, bx - 2, by - 1.4, 0.3, Col(0x5a4030).shade(sh))
                    }
                } else if hm > 0.85 {
                    c.poly(Col(0xf4f1ea, 0.9).shade(sh), [mx, GY + 4, mx + 2.4, GY + 3.6, mx + 2.8, GY + 5.2, mx + 0.4, GY + 5.6])
                }
            } else {
                let my = GY + 19 + hashN(mseed + 9970) * max(1, H - GY - 23)
                if hm < 0.62 {
                    c.ell(mx, my, 3.4, 1, Col(0xe8d4ac).shade(sh)); c.ell(mx + 0.4, my - 0.1, 1.4, 0.6, Col(0x2a1c14))
                } else if hm < 0.8 {
                    c.ell(mx, my, 2.6, 0.8, Col(0xc8a878).shade(sh)); c.circ(mx, my - 0.1, 0.35, Col(0x3a2a1c))
                    for q in 0..<7 {
                        let p = (NOW * 0.25 + Double(q) / 7).truncatingRemainder(dividingBy: 1)
                        c.R(mx + 1 + p * 16, my + 0.4 + sin(p * 9) * 0.5, 0.45, 0.3, INK)
                    }
                } else if hm < 0.86 {
                    c.seg(mx - 4, my, mx + 4, my - 0.8, 0.7, Col(0xb8a888).shade(sh)); c.seg(mx - 1, my - 0.2, mx + 1.4, my - 2.2, 0.4, Col(0xb8a888).shade(sh))
                    for q in 0..<4 { c.circ(mx - 3 + Double(q) * 2, my - 0.3, 0.2, Col(0x6a5a40)) }
                } else if hm < 0.9 {
                    // old bottle glass turned purple by a century of desert sun, glinting
                    for q in 0..<3 { c.poly(Col(0xa080c8, 0.8).shade(sh), [mx - 1 + Double(q) * 1.6, my, mx + Double(q) * 1.6, my - 1, mx + 0.9 + Double(q) * 1.6, my - 0.2]) }
                    if sin(NOW * 2 + mseed) > 0.9 && dark < 0.4 { c.R(mx + 1, my - 1.6, 0.3, 1.4, Col(0xffffff, 0.9)); c.R(mx + 0.45, my - 1.05, 1.4, 0.3, Col(0xffffff, 0.9)) }
                } else if hm < 0.94 {
                    // a lizard's tracks and drag line, crossing the sand
                    for q in 0..<5 { let tx = mx - 4 + Double(q) * 2; c.circ(tx, my - 0.5, 0.2, Col(0x6a5a40, 0.7)); c.circ(tx + 1, my + 0.5, 0.2, Col(0x6a5a40, 0.7)) }
                    c.seg(mx - 4.4, my, mx + 5, my, 0.15, Col(0x6a5a40, 0.5))
                } else if hm < 0.97 {
                    // a rusty can lid and a square nail, the leavings of a hundred-year-old camp
                    c.ell(mx, my, 1.6, 0.5, Col(0x8a4a2a).shade(sh)); c.seg(mx + 2.4, my - 0.2, mx + 4, my - 0.6, 0.35, Col(0x5a3a2a).shade(sh))
                } else {
                    // a packrat's midden of sticks and cholla joints at the base of a bush
                    c.ell(mx, my - 0.8, 3.6, 1.6, Col(0x8a7a5a).shade(sh))
                    for q in 0..<6 { let a = Double(q) * 0.6; c.seg(mx - 3 + Double(q), my - 0.4, mx - 2 + Double(q) + cos(a), my - 2.2, 0.3, Col(0x6a5a40).shade(sh)) }
                    for q in 0..<3 { c.circ(mx - 1.6 + Double(q) * 1.6, my - 1.8, 0.5, Col(0x9a9a6a).shade(sh)) }
                }
            }
        }
        var n = floor((cam - 40) / cell)
        while n * cell < cam + W + 40 {
            let hk = hashN(n * 1.7 + Double(ar.rawValue) * 13 + 9900)
            let wx = n * cell + hashN(n + 9910) * (cell - 20)
            n += 1
            if hk < 0.3 || wx < 60 || wx > g.WORLD - 60 { continue }
            if g.spots.contains(where: { abs($0.x - wx) < (town ? 52 : 44) }) { continue }
            let x = wx - cam, b = GY + 1
            let kind = Int(hk * 1000) % 12
            if town {
                switch kind {
                case 0, 1:
                    c.RR(x - 2, b - 7, 4, 7, 0.6, [Col(0x2e5a9a), Col(0xc8281e)][kind].shade(sh)); c.R(x - 1.4, b - 6, 2.8, 2.2, Col(0xe8e8e0).shade(sh))
                case 2:
                    c.RR(x - 2.2, b - 6, 4.4, 6, 1, Col(0x4a6a4a).shade(sh)); c.R(x - 2.6, b - 6.6, 5.2, 0.9, Col(0x3a4a3a).shade(sh))
                case 3:
                    c.RR(x - 1.2, b - 5, 2.4, 5, 0.8, Col(0xd9a81e).shade(sh)); c.R(x - 2, b - 3.6, 4, 1, Col(0xd9a81e).shade(sh)); c.dome(x, b - 5, 1.3, Col(0xd9a81e).shade(sh))
                case 4:
                    c.R(x - 7, b - 4, 14, 1, Col(0x8a6238).shade(sh)); c.R(x - 7, b - 7.4, 14, 0.9, Col(0x8a6238).shade(sh)); c.R(x - 6, b - 4, 0.8, 4, Col(0x3a3a3e)); c.R(x + 5.2, b - 7.4, 0.8, 7.4, Col(0x3a3a3e)); c.R(x - 6, b - 7.4, 0.8, 3.4, Col(0x3a3a3e))
                case 5:
                    c.poly(Col(0x8a5a32).shade(sh), [x - 3.4, b, x - 4, b - 4.4, x + 4, b - 4.4, x + 3.4, b])
                    for q in 0..<5 { c.circ(x - 3 + Double(q) * 1.5, b - 5.4 - Double(q % 2), 1.1, [Col(0xe25a8a), Col(0xf2c14e), Col(0xd9412e)][q % 3].shade(sh)) }
                case 6:
                    c.poly(Col(0xf4f4f0).shade(sh), [x - 3, b, x, b - 8, x + 3, b]); c.R(x - 1.6, b - 5, 3.2, 1.6, Col(0xc8281e).shade(sh))
                case 7:
                    c.poly(Col(0xe8782e).shade(sh), [x - 1.8, b, x - 0.5, b - 5, x + 0.5, b - 5, x + 1.8, b]); c.R(x - 1.1, b - 3.2, 2.2, 0.9, Col(0xf4f4f0))
                case 8:
                    for q in 0..<4 { c.arcStroke(x - 4.5 + Double(q) * 3, b - 0.2, 1.6, PI, PI * 2, 0.4, Col(0x8a8f96)) }
                case 9:
                    c.R(x - 0.4, b - 8, 0.8, 8, Col(0x6a5238).shade(sh)); c.RR(x - 2.6, b - 11, 5.2, 3.4, 1.4, Col(0x3a3a3e).shade(sh)); c.R(x + 2.4, b - 11.6, 0.4, 2, Col(0xc8281e))
                case 10:
                    c.RR(x - 3, b - 8, 6, 8, 0.8, Col(0xe8e8e8).shade(sh)); c.R(x - 2.2, b - 7, 4.4, 3.4, Col(0x7ab0e0).shade(sh)); g.text("ICE", x, b - 2.4, 1.8, Col(0x2e5a9a), bold: true)
                default:
                    c.RR(x - 2, b - 5.4, 4, 5.4, 1.6, Col(0xf0f0ea).shade(sh)); c.R(x - 1, b - 6.4, 2, 1, Col(0x8a8f96))
                }
            } else {
                switch kind {
                case 0, 1:
                    for q in 0..<8 { let a = Double(q) / 8 * PI * 2; c.ell(x + cos(a) * 4, b + 3 + sin(a) * 1.4, 1.1, 0.8, Col(0x7a6a5e).shade(sh)) }
                    c.ell(x, b + 3, 2.4, 0.9, Col(0x2a2420)); c.seg(x - 1.6, b + 3, x + 1.8, b + 2.4, 0.5, Col(0x4a3a30))
                case 2:
                    c.ell(x, b - 1, 3.4, 1.6, Col(0x8a7a6a).shade(sh)); c.ell(x + 0.4, b - 3.2, 2.4, 1.2, Col(0x9a8a78).shade(sh)); c.ell(x - 0.2, b - 4.8, 1.6, 0.9, Col(0x7a6a5e).shade(sh)); c.ell(x, b - 6, 0.9, 0.6, Col(0xa89a88).shade(sh))
                case 3:
                    c.ellStroke(x, b - 2.6, 2.6, 2.6, 1.4, Col(0x1c1a1a)); c.ell(x + 5, b + 0.4, 3, 1, Col(0x1c1a1a))
                case 4:
                    c.R(x - 0.5, b - 12, 1, 12, Col(0x6a4a2e).shade(sh)); c.RR(x - 8, b - 20, 16, 9, 1, Col(0x6a4a2e).shade(sh))
                    let lt = Col(0xf2e8c8).shade(sh)
                    c.R(x - 5.4, b - 18.4, 4, 1, lt); c.R(x - 0.6, b - 18.4, 6, 1, lt); c.R(x - 4.6, b - 15.2, 9.2, 1, lt)
                case 5:
                    c.ell(x, b + 1, 2.2, 1.4, Col(0xeeeadc).shade(sh)); c.curve(x - 2, b + 0.4, x - 5, b - 1.6, x - 4.4, b - 3, 0.5, Col(0xeeeadc).shade(sh)); c.curve(x + 2, b + 0.4, x + 5, b - 1.6, x + 4.4, b - 3, 0.5, Col(0xeeeadc).shade(sh)); c.circ(x - 0.8, b + 0.6, 0.4, INK); c.circ(x + 0.8, b + 0.6, 0.4, INK)
                case 6:
                    c.R(x - 0.3, b - 7, 0.6, 7, Col(0xd8c8a0).shade(sh)); c.poly(Col(0xff5a9a), [x + 0.3, b - 7, x + 3.4, b - 6 + sin(NOW * 5 + wx) * 0.5, x + 0.3, b - 5])
                case 7:
                    // a desert tortoise, in no hurry
                    let tx = x + sin(NOW * 0.08 + wx) * 10
                    c.dome(tx, b + 1.6, 3, Col(0x6a6a3e).shade(sh)); c.circ(tx + 3.4, b + 0.8, 0.9, Col(0x8a8a5a).shade(sh)); c.R(tx - 2.2, b + 1.4, 1, 1, Col(0x5a5a34)); c.R(tx + 1.2, b + 1.4, 1, 1, Col(0x5a5a34))
                case 8:
                    for q in 0..<5 { c.R(x - 5, b - 1.2 - Double(q) * 1.3, 10, 1.1, (q % 2 == 0 ? Col(0x8a6238) : Col(0x7a5228)).shade(sh)) }
                case 9:
                    c.poly(Col(0xf0f0f4).shade(sh), [x - 4, b + 1, x - 2.4, b - 4, x + 1, b - 5.4, x + 4, b - 2, x + 4.6, b + 1]); c.poly(Col(0xffffff, 0.8), [x - 2.4, b - 4, x + 1, b - 5.4, x + 0.4, b - 2.6])
                case 10:
                    c.RR(x - 1.6, b - 4.4, 3.2, 4.4, 0.6, Col(0x2e5a9a).shade(sh)); c.RR(x + 2.4, b - 3.6, 2.6, 3.6, 0.5, Col(0xc8281e).shade(sh)); c.R(x + 3, b - 4.4, 1, 0.8, Col(0xf2c14e))
                default:
                    c.ell(x, b + 2, 3.6, 1, Col(0x6a4e30).shade(sh)); for q in 0..<5 { c.circ(x - 2 + Double(q), b + 1.6, 0.25, INK) }
                }
            }
        }
    }

    /// Gold Nugget Road, past the cleanup at Dome Rock: two-tracks branching everywhere, tailings, a headframe,
    /// stone ruins, rusted iron, prospect holes, and claim posts.
    private func goldPlant(_ sx: Double, _ k: Double, _ n: Double) {
        if k < 0.36 {
            if hashN(n + 91) < 0.08 { sagSkeleton(sx, GY + 1, 30 + hashN(n + 5) * 24, n) } else { saguaro(sx, GY + 1, 30 + hashN(n + 5) * 36, n, SAG, true) }
        }
        else if k < 0.52 { paloverde(sx, GY + 1, n) }
        else if k < 0.64 { ironwood(sx, GY + 1, n) }
        else if k < 0.75 { mesquite(sx, GY + 1, n) }
        else if k < 0.81 { barrel(sx, GY + 1, 0.9 + hashN(n + 8) * 0.6, n) }
        else if k < 0.9 {
            // teddy bear cholla comes in patches, a few big ones and their dropped joints rooting around them
            let cnt = 3 + Int(hashN(n + 9) * 3)
            for q in 0..<cnt { cholla(sx + (Double(q) - Double(cnt) / 2) * 7 + hashN(n + Double(q)) * 3, GY + 1 + Double(q % 2), 0.6 + hashN(n + Double(q) + 6) * 0.6, n + Double(q)) }
        }
        else if k < 0.95 { creosote(sx, GY + 1, n) }
        else { brittlebush(sx, GY + 1, n) }
    }
    /// The Palm Canyon trailhead: a dirt lot at the mouth of the canyon, a kiosk, the refuge boundary, people heading up.
    /// A star party out past the fire on clear nights: telescopes pointed up, red lights only, someone's green laser
    /// tracing out constellations for the newcomers.
    private func starParty() {
        let x = 1960 - cam
        if x < -90 || x > W + 90 { return }
        let red = Col(0xff3a2a)
        // a big dobsonian: a fat tube on a rocker box
        c.R(x - 44, GY - 7, 12, 7, Col(0x2a2a2e)); c.save(); c.translate(x - 38, GY - 7); c.rotate(-0.95)
        c.RR(-3, -3.4, 30, 6.8, 1, Col(0xc8ccd4, 0.9)); c.R(4, -3.4, 1, 6.8, Col(0x2a2a2e)); c.R(25, -3.6, 2.4, 7.2, Col(0x2a2a2e)); c.restore()
        person(x - 30, GY + 1, 830, -1, 0, false)
        // a refractor on a tripod, and someone bent to the eyepiece
        c.seg(x, GY, x + 4, GY - 14, 0.6, Col(0x5a5a5e)); c.seg(x + 8, GY, x + 4, GY - 14, 0.6, Col(0x5a5a5e)); c.seg(x + 4, GY, x + 4, GY - 14, 0.6, Col(0x5a5a5e))
        c.save(); c.translate(x + 4, GY - 15); c.rotate(-0.7); c.RR(-6, -1.6, 20, 3.2, 1, Col(0xd8d8dc, 0.9)); c.R(12, -2, 2, 4, Col(0x2a2a2e)); c.restore()
        person(x - 5, GY + 1, 831, 1, 0, false)
        // a small group on camp chairs, red headlamps
        for q in 0..<3 {
            let px = x + 26 + Double(q) * 12
            person(px, GY + 1, 832 + q, q == 1 ? -1 : 1, 0, false)
            c.circ(px + (q == 1 ? -1.4 : 1.4), GY - 19.4, 0.8, red); c.glow(px, GY - 19, 6, Col(0xff3a2a, 0.25), Col(0xff3a2a, 0))
        }
        c.glow(x - 30, GY - 19, 8, Col(0xff3a2a, 0.2), Col(0xff3a2a, 0)); c.circ(x - 31.4, GY - 19.4, 0.8, red)
        // the laser, now and then
        let lp = (NOW * 0.25).truncatingRemainder(dividingBy: 1)
        if lp < 0.6 {
            let a = -1.2 + sin(NOW * 0.6) * 0.25
            c.seg(x + 38, GY - 16, x + 38 + cos(a) * 160, GY - 16 + sin(a) * 160, 0.5, Col(0x5aff6a, 0.7 * (1 - lp / 0.6)))
        }
        // a folding table under a red lamp, a star chart held down by a thermos, a step stool for the big scope, and now and then a shooting star
        c.R(x + 12, GY - 8, 12, 0.8, Col(0x4a4a4e)); c.seg(x + 13, GY - 7.4, x + 14, GY, 0.4, Col(0x4a4a4e)); c.seg(x + 23, GY - 7.4, x + 22, GY, 0.4, Col(0x4a4a4e))
        c.R(x + 13.4, GY - 8.5, 6.4, 0.5, Col(0x8a3a3a)); c.RR(x + 21, GY - 11.4, 1.6, 3.4, 0.5, Col(0x3a5a4a)); c.glow(x + 17, GY - 9, 7, Col(0xff3a2a, 0.22), Col(0xff3a2a, 0))
        c.R(x - 34, GY - 3, 5, 3, Col(0x6a4a2e)); c.R(x - 33, GY - 5.4, 3, 2.4, Col(0x6a4a2e))
        let mt = (NOW * 0.13).truncatingRemainder(dividingBy: 1)
        if mt < 0.08 {
            let mp = mt / 0.08
            let mx0 = x - 60 + mp * 70, my0 = GY * 0.2 + mp * 22
            c.seg(mx0, my0, mx0 - 16, my0 - 5, 0.5, Col(0xffffff, 0.8 * (1 - mp))); c.circ(mx0, my0, 0.7, Col(0xffffff, 1 - mp))
        }
    }
    private func palmTrailhead() {
        let sh = 1 - dark * 0.5
        // the lot: graded dirt, a few parked rigs and side-by-sides, a rock line along its edge
        let lx = 600 - cam
        if lx > -200 && lx < W + 200 {
            c.R(lx - 150, GY - 4, 300, 5, Col(0xcfae84).shade(sh))
            for q in 0..<16 { c.ell(lx - 148 + Double(q) * 19.6, GY + 1.2, 2.6, 1.4, Col(0x8a7058).shade(sh)) }
            sxs(lx - 110, GY - 2, 1, 2, false, false)
            toy(4, lx - 55, GY - 2, -1, -1, 0, carTint(41))
            rig(.van, lx + 10, GY - 2, 0, 1, 0.82)
            sxs(lx + 80, GY - 2, -1, 4, true, false)
        }
        // the kiosk with the refuge map, and the boundary sign
        let kx = 860 - cam
        if kx > -60 && kx < W + 60 {
            c.R(kx - 12, GY - 22, 1.6, 22, Col(0x5a4030).shade(sh)); c.R(kx + 10.4, GY - 22, 1.6, 22, Col(0x5a4030).shade(sh))
            c.poly(Col(0x6a4a32).shade(sh), [kx - 16, GY - 22, kx, GY - 28, kx + 16, GY - 22])
            c.RR(kx - 11, GY - 21, 22, 13, 1, Col(0xe8dcc0).shade(sh))
            c.poly(Col(0xc8a070).shade(sh), [kx - 9, GY - 10, kx - 4, GY - 18, kx + 1, GY - 13, kx + 5, GY - 19, kx + 9, GY - 10])
            c.seg(kx - 6, GY - 11, kx + 4, GY - 17, 0.4, REDC)
            let bx = kx + 40
            c.R(bx - 0.6, GY - 16, 1.2, 16, Col(0x8a8a88)); c.RR(bx - 9, GY - 24, 18, 9, 1, Col(0x3a5a3a).shade(sh))
            c.R(bx - 6, GY - 21.4, 12, 0.9, Col(0xf4f1ea).shade(sh)); c.R(bx - 5, GY - 18.6, 10, 0.9, Col(0xf4f1ea).shade(sh))
        }
        // brittlebush, ocotillo and a cairn up the wash
        var n = floor((cam - 40) / 90)
        while n * 90 < cam + W + 40 {
            let wx = n * 90 + hashN(n + 6100) * 50
            let sx = wx - cam
            let k = hashN(n + 6110)
            if wx > 1050 || wx < 420 {
                if k < 0.35 { brittlebush(sx, GY + 1, n) } else if k < 0.55 { ocotillo(sx, GY + 1, n) } else if k < 0.65 {
                    c.ell(sx, GY - 1, 4, 2, Col(0x7a6a5a).shade(sh)); c.ell(sx, GY - 3.6, 3, 1.6, Col(0x8a7a6a).shade(sh)); c.ell(sx, GY - 5.6, 2, 1.2, Col(0x6a5a4a).shade(sh))
                }
            }
            n += 1
        }
        // hikers on their way up, and one coming back down
        if dark < 0.5 && g.phase == .play {
            let t = NOW * 6
            for q in 0..<3 {
                let hx = 1100 + (t + Double(q) * 37).truncatingRemainder(dividingBy: 500) - cam
                if hx > -20 && hx < W + 20 { person(hx, GY + 1 - Double(q) * 0.5, 800 + q, 1, t * 0.4 + Double(q), true); c.R(hx - 4, GY - 16, 3, 7, Col(0x2e5a7a).shade(sh)) }
            }
            let dx = 1550 - (t * 0.9).truncatingRemainder(dividingBy: 600) - cam
            if dx > -20 && dx < W + 20 { person(dx, GY + 1, 812, -1, t * 0.4, true) }
        }
    }
    private func goldRoad() {
        let x0 = 2640.0
        if cam + W < x0 - 140 { return }
        let sh = 1 - dark * 0.5
        // the mountains close in: a dark volcanic range behind, rocky foothills in front, saguaros standing all over the slopes
        for layer in 0..<2 {
            let step = layer == 0 ? 70.0 : 46.0
            let col = (layer == 0 ? Col(0x6e5246) : Col(0x8a6850)).shade(1 - dark * 0.55)
            var pts: [Double] = []
            var tops: [(Double, Double)] = []
            let a = max(0, floor((cam - 200 - x0) / step)), b = floor((cam + W + 200 - x0) / step)
            if b < a { continue }
            var i = a
            pts.append(x0 + (a - 1) * step - cam); pts.append(GY + 1)
            while i <= b {
                let wx = x0 + i * step
                let ramp = min(1, (wx - x0 + 40) / 260)
                let hh = (layer == 0 ? 46 + hashN(i * 1.7 + 9200) * 52 : 16 + hashN(i * 2.3 + 9300) * 30) * ramp
                pts.append(wx - cam); pts.append(GY - hh)
                tops.append((wx - cam, hh))
                i += 1
            }
            pts.append(x0 + (b + 1) * step - cam); pts.append(GY + 1)
            if pts.count >= 8 { massif(pts, col) }
            for (q, t) in tops.enumerated() where t.1 > 12 {
                for r in 0..<3 {
                    let d = Double(q) * 3 + Double(r) + Double(layer) * 50 + floor(a)
                    let px = t.0 + (hashN(d + 9400) - 0.5) * step * 0.8
                    let py = GY - t.1 * (0.15 + hashN(d + 9410) * 0.45)
                    let hgt = layer == 0 ? 4.0 : 6.5
                    c.R(px - 0.4, py - hgt, 0.9, hgt, Col(0x4a6a3e).shade(1 - dark * 0.5))
                    if r != 1 { c.R(px - 1.6, py - hgt * 0.6, 1.3, 0.5, Col(0x4a6a3e).shade(1 - dark * 0.5)); c.R(px - 1.6, py - hgt * 0.8, 0.5, hgt * 0.25, Col(0x4a6a3e).shade(1 - dark * 0.5)) }
                    if layer == 1 { c.ell(px + 4, py + 1, 2.6, 1.4, Col(0x5e463a).shade(1 - dark * 0.5)); c.ell(px + 3.4, py + 0.4, 1.4, 0.6, Col(0xa88a70).shade(1 - dark * 0.5)) }
                }
            }
        }
        // boulders and outcrops shouldering up along the track
        var bn = max(0, floor((cam - 60 - x0) / 58))
        while x0 + bn * 58 < cam + W + 60 {
            let wx = x0 + 30 + bn * 58 + hashN(bn + 9500) * 30
            let hk = hashN(bn + 9510)
            if !g.spots.contains(where: { abs($0.x - wx) < 40 }) {
                rock(wx - cam, GY + 1, 3 + hk * 5)
                if hk > 0.5 { rock(wx - cam + 7, GY + 1.6, 2 + hk * 2); rock(wx - cam - 5, GY + 2, 1.6 + hk) }
            }
            bn += 1
        }
        let d = H - GY
        let sgn = x0 + 60 - cam
        c.R(sgn - 0.5, GY - 26, 1, 27, Col(0x8a8f96))
        c.RR(sgn - 20, GY - 31, 40, 7, 1, Col(0x2e6a3e).shade(sh))
        g.text("GOLD NUGGET RD", sgn, GY - 27.4, 2.8, CREAM, bold: true)
        // two-tracks wandering off across the flat and forking
        let track = Col(0xf0dcb4, 0.5).shade(sh)
        var n = floor((cam - x0 - 120) / 170)
        while x0 + n * 170 < cam + W + 120 {
            if n >= 0 {
                let wx = x0 + n * 170 + hashN(n + 9950) * 60
                let sx = wx - cam
                let lean = (hashN(n + 9951) - 0.5) * 120
                for o in [-1.6, 1.6] {
                    c.curve(sx + o, GY + 0.5, sx + lean * 0.3 + o * 1.6, GY + d * 0.5, sx + lean + o * 3, H, 0.8, track)
                }
                if hashN(n + 9952) < 0.6 {
                    let fx = sx + lean * 0.25, fy = GY + d * 0.4
                    for o in [-1.2, 1.2] { c.curve(fx + o, fy, fx + 40, fy + d * 0.1 + o, fx + 90, fy + d * 0.3 + o * 2, 0.6, track) }
                }
                // what the miners left
                let px = sx + 70
                switch Int(hashN(n + 9953) * 6) % 6 {
                case 0:
                    // a tailings pile with a prospect hole
                    c.poly(Col(0xb89a78).shade(sh), [px - 20, GY + 1, px - 8, GY - 10, px + 6, GY - 12, px + 22, GY + 1])
                    c.poly(Col(0xd0b490).shade(sh), [px - 8, GY - 10, px + 6, GY - 12, px + 2, GY - 5])
                    c.ell(px + 30, GY + 4, 5, 1.6, Col(0x1c1410))
                case 1:
                    // a wooden headframe over a shaft, fenced with rusty wire
                    let tim = Col(0x6a4a2e).shade(sh)
                    c.seg(px - 8, GY + 1, px - 3, GY - 26, 1.2, tim); c.seg(px + 8, GY + 1, px + 3, GY - 26, 1.2, tim)
                    c.seg(px - 4, GY - 26, px + 4, GY - 26, 1.2, tim); c.seg(px - 6.4, GY - 10, px + 6.4, GY - 10, 0.8, tim); c.seg(px - 6.4, GY - 10, px + 4.4, GY - 18, 0.6, tim)
                    c.circ(px, GY - 24, 1.8, Col(0x5a4a40)); c.seg(px, GY - 22, px, GY + 1, 0.3, Col(0x3a3a3a))
                    c.ell(px, GY + 2, 6, 1.6, Col(0x1c1410))
                    for q in 0..<4 { c.R(px - 16 + Double(q) * 10.6, GY - 6, 0.5, 7, Col(0x8a5a3a)) }
                    c.seg(px - 16, GY - 4, px + 16, GY - 4, 0.25, Col(0x8a5a3a)); c.seg(px - 16, GY - 1.6, px + 16, GY - 1.6, 0.25, Col(0x8a5a3a))
                case 2:
                    // a roofless stone cabin
                    let st = Col(0x9a8068).shade(sh)
                    c.poly(st, [px - 16, GY + 1, px - 16, GY - 12, px - 10, GY - 15, px - 6, GY - 11, px - 6, GY - 5, px + 2, GY - 5, px + 2, GY - 13, px + 12, GY - 10, px + 14, GY + 1])
                    for q in 0..<10 { c.seg(px - 15 + hashN(Double(q) + 9960) * 26, GY - 2 - hashN(Double(q) + 9961) * 8, px - 12 + hashN(Double(q) + 9960) * 26, GY - 2 - hashN(Double(q) + 9961) * 8, 0.3, st.shade(0.75)) }
                    c.seg(px - 20, GY + 1, px - 30, GY - 1, 0.8, Col(0x6a4a2e).shade(sh))
                case 3:
                    // an ore cart off its rails, and a boiler rusting in the sun
                    c.poly(Col(0x7a4a32).shade(sh), [px - 8, GY - 8, px + 6, GY - 8, px + 4, GY - 2, px - 6, GY - 2]); c.circ(px - 4, GY - 0.6, 1.4, Col(0x2a2420)); c.circ(px + 2, GY - 0.6, 1.4, Col(0x2a2420))
                    c.RR(px + 16, GY - 7, 18, 7, 3.4, Col(0x8a4a2a).shade(sh)); c.R(px + 22, GY - 12, 2.4, 5.4, Col(0x7a4028).shade(sh)); for q in 0..<4 { c.circ(px + 19 + Double(q) * 4, GY - 3.6, 0.4, Col(0x3a2418)) }
                case 4:
                    // claim posts and a stacked-rock corner marker
                    c.R(px - 0.6, GY - 12, 1.2, 13, Col(0xf0f0ea).shade(sh)); c.RR(px - 5, GY - 17, 10, 5.4, 0.6, Col(0xf0f0ea).shade(sh))
                    g.text("CLAIM", px, GY - 14.2, 1.9, REDC, bold: true)
                    for q in 0..<4 { c.ell(px + 24, GY - Double(q) * 2.2, 3.4 - Double(q) * 0.6, 1.3, Col(0x8a7a6a).shade(sh - Double(q) * 0.03)) }
                default:
                    // an old truck gone to rust, and a rocker box
                    c.poly(Col(0x8a4a2a).shade(sh), [px - 14, GY - 2, px - 14, GY - 8, px - 4, GY - 8, px - 2, GY - 13, px + 8, GY - 13, px + 10, GY - 8, px + 16, GY - 7, px + 16, GY - 2])
                    c.RR(px - 0.6, GY - 12, 7, 3.6, 0.5, Col(0x2a2420)); c.ellStroke(px - 8, GY - 1.6, 2.4, 2.4, 0.8, Col(0x2a2420))
                    c.poly(Col(0x8a6238).shade(sh), [px + 26, GY + 1, px + 28, GY - 5, px + 42, GY - 3, px + 42, GY + 1])
                }
                // quartz float and dark desert-varnished rock scattered thick out here
                for q in 0..<10 {
                    let dq = Double(q)
                    let rx = sx + hashN(n * 7 + dq + 9970) * 170, ry = GY + 2 + hashN(n * 5 + dq + 9971) * (d - 4)
                    let r = 0.6 + hashN(n + dq + 9972) * 1.6
                    c.ell(rx, ry, r, r * 0.7, (q % 4 == 0 ? Col(0xf0f0f4) : Col(0x4e3e36)).shade(sh))
                }
            }
            n += 1
        }
    }

    private func signs_band(_ n: Double) -> Col {
        return [Col(0xb5452f), Col(0x2f5a7a), Col(0x3f8f6a), Col(0x7a4a8a), Col(0xd9a02e)][Int(hashN(n + 1365) * 5) % 5]
    }

    /// Five million years back: warm and wet. Fan palms, cottonwood, tall grass, reeds.
    private func deepPlant(_ sx: Double, _ k: Double, _ n: Double) {
        if k < 0.24 { palm(sx, GY + 1, 26 + hashN(n + 5) * 22, n) }
        else if k < 0.4 { cottonwood(sx, GY + 1, n) }
        else if k < 0.52 { mesquite(sx, GY + 1, n) }
        else if k < 0.76 {
            for q in 0..<10 { c.seg(sx + Double(q) - 5, GY + 1, sx + (Double(q) - 5) * 1.7 + sin(NOW * 1.5 + Double(q)) * 0.5, GY - 6 - hashN(n + Double(q)) * 5, 0.4, (q % 2 == 0 ? Col(0x6a9a4a) : Col(0x9ab05a)).shade(1 - dark * 0.45)) }
        } else if k < 0.9 {
            for q in 0..<7 {
                let rx = sx + Double(q) * 1.6 - 5
                c.seg(rx, GY + 1, rx + sin(NOW + Double(q)) * 0.6, GY - 11 - hashN(n + Double(q)) * 4, 0.35, Col(0x5a8a4a).shade(1 - dark * 0.45))
                if q % 2 == 0 { c.RR(rx - 0.5, GY - 13 - hashN(n + Double(q)) * 4, 1, 3, 0.5, Col(0x6a4a2e).shade(1 - dark * 0.45)) }
            }
        } else { juniper(sx, GY + 1, 0.9, n) }
    }
    /// A four-tusked gomphothere: an elephant cousin, lower and longer in the head, with short straight tusks above and below.
    /// A gomphothere: an elephant's cousin, lower and longer. A flat brow, a long jaw, four tusks (two above, two
    /// short ones in the lower jaw), a thin coat on wrinkled hide.
    private func gomphothere(_ x: Double, _ base: Double, _ s: Double, _ ph: Double) {
        if x < -50 * s || x > W + 50 * s { return }
        let sh = 1 - dark * 0.5
        let hide = Col(0x7c6a58).shade(sh), deep = Col(0x58483a).shade(sh), lite = Col(0x968270).shade(sh)
        let ivory = Col(0xf0e6d0).shade(1 - dark * 0.4)
        let sw = sin(NOW * 1.1 + ph)
        c.save(); c.translate(x, base); c.scale(s * 0.9, s * 0.9)
        c.ell(0, 0.5, 22, 2, Col(0x000000, 0.2))
        c.roundCaps(true)
        func leg(_ lx: Double, _ a: Double, _ col: Col) {
            c.seg(lx, -15, lx + a * 1.4, -7.4, 5.4, col); c.seg(lx + a * 1.4, -7.4, lx + a * 2.2, -1.8, 4.6, col); c.ell(lx + a * 2.2 + 0.3, -1.2, 2.9, 1.5, col)
            for q in 0..<3 { c.arcStroke(lx + a * 2.2 + 0.8 + Double(q), -0.4, 0.5, PI, PI * 2, 0.3, Col(0xd8ccb4).shade(sh)) }
        }
        c.curve(18, -19, 30, -14, 34, -19, 1.5, ivory.shade(0.8))
        leg(-10, -sw, deep); leg(9, sw, deep)
        c.curve(-18.6, -22, -21, -17, -20.4 + sw * 0.6, -11, 1, deep); c.circ(-20.4 + sw * 0.6, -10.6, 0.9, deep)
        c.ell(-8, -19, 11, 7.6, hide); c.ell(4, -20, 10, 8.6, hide)
        c.poly(hide, [-16, -25, -4, -27, 6, -29, 12, -26, 12, -14, -14, -13])
        c.ell(-2, -13, 12, 2.6, deep.shade(1.12))
        form([(-8, -19, 11, 7.6), (4, -20, 10, 8.6)], -29, -11)
        c.curve(-1, -27, -3, -20, -1, -13, 0.4, deep.shade(0.8)); c.curve(-14, -24, -17, -19, -14, -13, 0.35, deep.shade(0.8))
        for q in 0..<10 { let d = Double(q); c.curve(-16 + d * 3, -21 + hashN(d + ph) * 4, -15 + d * 3, -19 + hashN(d + ph) * 4, -16.4 + d * 3, -17 + hashN(d + ph) * 4, 0.25, deep.shade(0.85)) }
        for q in 0..<8 { let d = Double(q); c.arcStroke(-12 + d * 3.2, -19 + hashN(d) * 3, 2.4, PI * 0.2, PI * 0.8, 0.3, deep) }
        leg(-13, sw, hide); leg(5, -sw, hide)
        // the long low head
        c.ell(15, -24, 6, 6, hide); c.poly(hide, [12, -29, 20, -28.6, 25, -21, 23, -15, 14, -16])
        form([(15, -24, 6, 6), (19, -22, 5.4, 5.6)], -30, -16, 0.85)
        c.ell(10.4, -23.4, 2.8, 4, deep.shade(1.1))
        c.circ(18.4, -25, 0.75, Col(0x1c1410)); c.circ(18.6, -25.2, 0.22, Col(0xf4f0e4))
        // lower jaw, with its own pair of short tusks
        c.poly(deep.shade(1.15), [15, -17, 24, -15.6, 29, -12.4, 28, -11, 16, -13.6])
        c.seg(27, -12.4, 32, -11, 0.9, ivory); c.seg(26, -13, 30.4, -12.2, 0.7, ivory.shade(0.85))
        // trunk and upper tusks
        let curl = sin(NOW * 0.8 + ph) * 2
        c.curve(23, -20, 28, -14, 26.4, -7, 3.6, hide); c.curve(26.4, -7, 26, -3.4, 23.4 + curl, -2.4, 2.4, hide)
        for q in 0..<6 { let t = Double(q) / 6; c.seg(23.6 + t * 2.4, -19 + t * 13, 26.6 + t * 1.6, -18.6 + t * 13, 0.22, deep) }
        c.curve(19.6, -19.6, 31, -15, 36, -20.4, 1.9, ivory); c.curve(21, -18.8, 30, -15.4, 35, -18.6, 0.3, Col(0xc8b89a).shade(sh))
        c.curve(-15, -24.6, -3, -27.4, 7, -29.4, 0.5, lite)
        c.roundCaps(false)
        c.restore()
    }
    private func deepWild(_ ar: Area) {
        if dark > 0.5 { return }
        var dn = floor((cam - 80) / 240)
        while dn * 240 < cam + W + 80 {
            let hk = hashN(dn * 3.1 + Double(ar.rawValue) * 7 + 9180)
            let wx = dn * 240 + hk * 140
            let sx = wx - cam
            dn += 1
            if wx < 100 || wx > g.WORLD - 100 || g.spots.contains(where: { abs($0.x - wx) < 80 }) { continue }
            let sh = 1 - dark * 0.5
            let t = NOW * 0.06 + wx
            switch Int(hk * 100) % 7 {
            case 0:
                c.save(); c.translate(sx + sin(t) * 26, 0); c.scale(cos(t) >= 0 ? 1 : -1, 1); gomphothere(0, GY + 2, 0.9, wx); c.restore()
            case 1:
                for q in 0..<4 { grazer(sx + Double(q) * 22 + sin(NOW * 0.1 + wx) * 24, GY + 2 + Double(q % 2), 0.72, Double(q) * 1.3, false) }
            case 2:
                for q in 0..<2 { grazer(sx + Double(q) * 34 + sin(NOW * 0.07 + wx) * 16, GY + 2, 1.3, Double(q) * 1.7, true) }
            case 3:
                let tx = sx + sin(NOW * 0.05 + wx) * 10
                c.dome(tx, GY + 1, 9, Col(0x6a6a3e).shade(sh)); c.dome(tx, GY + 1, 6.4, Col(0x7a7a48).shade(sh)); c.circ(tx + 11, GY - 3.4, 1.7, Col(0x8a8a5a).shade(sh)); c.R(tx - 6.4, GY, 2.4, 1.8, Col(0x5a5a34)); c.R(tx + 4, GY, 2.4, 1.8, Col(0x5a5a34))
            case 4:
                for q in 0..<9 { let d = Double(q); let bx = sx + d * 6 + sin(NOW * 0.5 + d) * 2; c.seg(bx, GY + 2, bx, GY - 3, 0.25, Col(0x3a3a3a)); c.ell(bx, GY - 4, 1.6, 1, Col(0xf4f4f0).shade(sh)); c.seg(bx + 1, GY - 4.4, bx + 2.2, GY - 6.4 + (sin(NOW * 3 + d) > 0.4 ? 5.0 : 0.0), 0.3, Col(0xf4f4f0).shade(sh)) }
            case 5:
                for q in 0..<2 { direWolf(sx + Double(q) * 22 + sin(NOW * 0.2 + wx) * 36, GY + 2, 1.2, NOW + Double(q)) }
            default:
                if ![Area.skoolie, .intaglios, .plomosa, .ltva, .roadrunner].contains(g.area) {
                    // up on the dry ground: a tortoise the size of a footstool
                    let tx = sx + sin(NOW * 0.03 + wx) * 8
                    c.dome(tx, GY + 1, 11, Col(0x6a6040).shade(sh)); c.dome(tx, GY + 1, 8, Col(0x7a7048).shade(sh)); c.circ(tx + 13, GY - 4, 2.2, Col(0x8a7a58).shade(sh))
                    for q in 0..<5 { c.arcStroke(tx - 6 + Double(q) * 3, GY - 3, 2.4, PI, PI * 2, 0.4, Col(0x4a4430, 0.6)) }
                    break
                }
                // a fish jumping out on the water
                let u = (NOW * 0.4 + hk * 5).truncatingRemainder(dividingBy: 3)
                if u < 1 { let fy = GY - 4 - sin(u * PI) * 7; c.ell(sx + u * 10, fy, 1.8, 0.7, Col(0xd8e8f0)); c.poly(Col(0xd8e8f0), [sx + u * 10 - 1.6, fy, sx + u * 10 - 3, fy - 0.9, sx + u * 10 - 3, fy + 0.9]) }
                c.arcStroke(sx + 5, GY - 3.6, 3 + u * 2, PI, PI * 2, 0.25, Col(0xe8f6ff, max(0, 0.6 - u * 0.2)))
            }
        }
        // birds over the water, and something always moving along the shore
        for k in 0..<7 {
            let bx = (NOW * 9 + Double(k) * 23).truncatingRemainder(dividingBy: W + 80) - 40
            let by = GY - 26 - Double(k % 3) * 5 + sin(NOW * 2 + Double(k)) * 1.6
            let f = sin(NOW * 9 + Double(k)) * 1.6
            c.seg(bx - 2.4, by - f, bx, by, 0.4, Col(0xf4f4f0)); c.seg(bx, by, bx + 2.4, by - f, 0.4, Col(0xf4f4f0))
        }
        if [Area.main, .tyson, .hijolly, .roadrunner, .ltva].contains(ar) {
            let hx = (NOW * 4).truncatingRemainder(dividingBy: g.WORLD + 400) - 200
            for k in 0..<3 { gomphothere(hx + Double(k) * 50 - cam, GY + 2, 0.75 + Double(k % 2) * 0.25, Double(k) * 1.4) }
        } else {
            let hx = g.WORLD - (NOW * 13).truncatingRemainder(dividingBy: g.WORLD + 400) + 200
            for k in 0..<7 { hoofed(hx + Double(k) * 15 - cam, GY + 2 + Double(k % 2), 0.8, 2, Double(k)) }
        }
    }
    private func deepSight(_ k: Int, _ x: Double) {
        let base = GY + 1
        let sh = 1 - dark * 0.5
        switch k {
        case 0:
            // wave-rippled sand and a line of wrack
            for q in 0..<9 { c.curve(x - 60 + Double(q) * 14, base + 3 + Double(q % 3), x - 53 + Double(q) * 14, base + 1.6 + Double(q % 3), x - 46 + Double(q) * 14, base + 3 + Double(q % 3), 0.4, Col(0xc8b088, 0.8)) }
            for q in 0..<12 { c.ell(x - 50 + hashN(Double(q) + 9070) * 100, base + 0.6, 1.2, 0.5, [Col(0x5a7a4a), Col(0xf0e8d8), Col(0x8a6a4a)][q % 3].shade(sh)) }
        case 1:
            gomphothere(x - 28, base, 1.1, 0); gomphothere(x + 30, base, 0.9, 1.7); cottonwood(x + 2, base, 9080)
        case 2:
            for q in 0..<6 { hoofed(x - 44 + Double(q) * 17, base + Double(q % 2), 0.85, 2, Double(q) * 1.1) }
        case 3:
            c.ell(x, base - 1, 9, 2.4, Col(0x8a6a58).shade(sh)); for q in 0..<5 { c.arcStroke(x - 4 + Double(q) * 2, base - 2, 2.6, PI * 1.1, PI * 1.9, 0.5, Col(0xf0e8d8).shade(sh)) }
            for q in 0..<3 {
                c.save(); c.translate(x - 22 + Double(q) * 22, base + 1 + Double(q % 2)); c.scale(1.7, 1.5)
                coyote(0, 0, NOW * 2 + Double(q))
                c.restore()
            }
        case 4:
            c.R(x - 70, base + 3, 140, 4.4, Col(0x8a7a66, 0.6))
            for q in 0..<8 { c.ell(x - 60 + Double(q) * 17, base + 5, 6, 0.8, Col(0x4a9ab8, 0.6)) }
            c.poly(Col(0x6a5e56).shade(sh), [x - 12, base + 1, x - 8, base - 7, x + 4, base - 9, x + 12, base + 1])
            for q in 0..<12 { c.circ(x - 8 + hashN(Double(q) + 9090) * 16, base - 1 - hashN(Double(q) + 9091) * 6, 0.6, Col(0xe8e0d0).shade(sh)) }
        case 5:
            let tx = x + sin(NOW * 0.07) * 12
            c.dome(tx, base, 11, Col(0x6a6a3e).shade(sh)); c.dome(tx, base, 8, Col(0x7a7a48).shade(sh))
            for q in 0..<4 { c.seg(tx - 7 + Double(q) * 4.6, base - 9 + abs(Double(q) - 1.5) * 2, tx - 7 + Double(q) * 4.6, base - 1, 0.3, Col(0x4a4a2a)) }
            c.seg(tx + 10, base - 4, tx + 16, base - 7, 2.2, Col(0x8a8a5a).shade(sh)); c.circ(tx + 16.6, base - 7.6, 1.8, Col(0x8a8a5a).shade(sh)); c.circ(tx + 17.2, base - 8, 0.3, INK)
            c.R(tx - 8, base - 1, 2.6, 2.2, Col(0x5a5a34)); c.R(tx + 5, base - 1, 2.6, 2.2, Col(0x5a5a34))
        case 6:
            for q in 0..<3 {
                let cx = x - 30 + Double(q) * 30
                hoofed(cx, base + Double(q % 2), 2.1, 2, Double(q) * 1.3)
                c.ell(cx - 1.4, base - 27, 6, 4, Col(0x9a8468).shade(sh))
                c.seg(cx + 10, base - 26, cx + 15, base - 40, 3, Col(0x9a8468).shade(sh)); c.ell(cx + 16.4, base - 41, 3.4, 2, Col(0x9a8468).shade(sh))
            }
        case 7:
            for q in 0..<16 {
                let d = Double(q)
                let bx = x - 54 + d * 7 + sin(NOW * 0.5 + d) * 2
                c.seg(bx, base + 1, bx, base - 4, 0.25, Col(0x3a3a3a)); c.ell(bx, base - 5, 1.6, 1, (q % 3 == 0 ? Col(0xe89a9a) : Col(0xf4f4f0)).shade(sh))
                c.seg(bx + 1, base - 5.6, bx + 2.4, base - 7.6 + (sin(NOW * 3 + d) > 0.4 ? 5.0 : 0.0), 0.3, Col(0xf4f4f0).shade(sh))
            }
        case 8:
            c.poly(Col(0x7a6a5a).shade(sh), [x - 34, base, x - 22, base - 20, x + 12, base - 24, x + 32, base])
            cat(x - 4, base - 23, 1.35, Col(0xc0985e), true, false, false)
        case 9:
            for q in 0..<6 { palm(x - 52 + Double(q) * 21, base, 26 + hashN(Double(q) + 9100) * 20, Double(q) + 9110) }
        case 10:
            for q in 0..<5 {
                let px = x - 36 + Double(q) * 18
                hoofed(px, base + Double(q % 2), 0.75, 0, Double(q))
                c.seg(px + 5.6, base - 12.6, px + 5, base - 16, 0.4, INK); c.seg(px + 5, base - 16, px + 6.4, base - 17.4, 0.4, INK); c.seg(px + 5, base - 16, px + 3.8, base - 17.6, 0.4, INK)
            }
        case 11:
            // Teleoceras: barrel-bodied and short-legged like a hippo, one small horn on the nose, wallowing
            c.ell(x, base + 3.4, 50, 2.6, Col(0x4a9ab8, 0.55))
            for q in 0..<2 {
                let rx = x - 22 + Double(q) * 44 + sin(NOW * 0.06 + Double(q) * 2) * 6
                let hide = Col(0x8a8078).shade(sh), dk2 = Col(0x625a54).shade(sh)
                let sw2 = sin(NOW * 1.2 + Double(q)) * 0.8
                c.roundCaps(true)
                for (lx, a2) in [(-8.0, -sw2), (7.0, sw2)] { c.seg(rx + lx, base - 5, rx + lx + a2, base, 3.6, dk2) }
                c.ell(rx - 3, base - 9.4, 11, 6.6, hide); c.ell(rx + 6, base - 10, 8, 7, hide)
                c.poly(hide, [rx - 12, base - 13, rx, base - 16, rx + 10, base - 16.4, rx + 13, base - 9, rx - 12, base - 4])
                c.ell(rx - 1, base - 4.6, 11, 2, dk2.shade(1.14))
                form([(rx - 3, base - 9.4, 11, 6.6), (rx + 6, base - 10, 8, 7)], base - 17, base - 3)
                c.curve(rx + 2, base - 16, rx, base - 10, rx + 2, base - 4, 0.4, dk2.shade(0.8))
                for (lx, a2) in [(-10.0, sw2), (5.0, -sw2)] { c.seg(rx + lx, base - 5, rx + lx + a2, base, 3.8, hide); c.ell(rx + lx + a2 + 0.4, base - 0.4, 2.4, 1, dk2) }
                for k in 0..<5 { c.arcStroke(rx - 8 + Double(k) * 4, base - 10, 3, PI * 0.2, PI * 0.8, 0.3, dk2) }
                c.seg(rx + 11, base - 11.4, rx + 15, base - 10.4, 5.6, hide)
                c.ell(rx + 17.4, base - 9.6, 5, 3.6, hide); c.ell(rx + 21, base - 8.6, 2.4, 2.4, hide.shade(0.94))
                c.poly(Col(0xd8ccb8).shade(sh), [rx + 20.4, base - 10.6, rx + 21.6, base - 14, rx + 22.6, base - 10.2])
                c.poly(hide.shade(0.86), [rx + 13.6, base - 12.6, rx + 13.8, base - 15.4, rx + 15.4, base - 13])
                c.circ(rx + 17.6, base - 11, 0.5, INK); c.seg(rx + 20, base - 7, rx + 22.4, base - 7.2, 0.3, dk2)
                c.seg(rx - 13.4, base - 11, rx - 14.6, base - 6.6, 0.8, dk2)
                c.roundCaps(false)
            }
        case 12:
            cottonwood(x + 12, base, 9120)
            let fur = Col(0x8a6a48).shade(sh)
            c.roundCaps(true)
            c.ell(x - 4, base - 6, 5, 6.4, fur); c.circ(x - 2, base - 14, 2.4, fur.shade(1.05))
            c.seg(x - 2, base - 10, x + 6, base - 16 + sin(NOW * 1.5) * 1.2, 1.8, fur)
            c.seg(x - 6, base - 1, x - 6, base + 1, 2.2, fur.shade(0.85)); c.seg(x - 2, base - 1, x - 2, base + 1, 2.2, fur.shade(0.85))
            c.seg(x - 8, base - 3, x - 14, base, 2, fur.shade(0.85))
            c.roundCaps(false)
        default:
            c.ell(x, base + 4, 60, 3.4, Col(0x4aa0c0, 0.75))
            for q in 0..<14 {
                let d = Double(q)
                let fx = x - 50 + ((NOW * (4 + hashN(d) * 4) + d * 9).truncatingRemainder(dividingBy: 100))
                let fy = base + 3 + hashN(d + 9130) * 2
                c.ell(fx, fy, 1.6, 0.5, Col(0xd8e8f0)); c.poly(Col(0xd8e8f0), [fx - 1.4, fy, fx - 2.6, fy - 0.7, fx - 2.6, fy + 0.7])
            }
        }
    }

    /// Bison antiquus: taller and longer-horned than a living bison. A great hump, a shaggy front end and beard,
    /// lean hindquarters, a tufted tail.
    private func bisonAntiquus(_ x: Double, _ base: Double, _ s: Double, _ ph: Double) {
        let sh = 1 - dark * 0.5
        let fur = Col(0x4a3426).shade(sh), wool = Col(0x33241a).shade(sh), hind = Col(0x6a4a34).shade(sh)
        let sw = sin(ph * 1.4)
        c.save(); c.translate(x, base); c.scale(s, s)
        c.ell(0, 0.4, 15, 1.4, Col(0x000000, 0.18))
        c.roundCaps(true)
        func leg(_ lx: Double, _ a: Double, _ col: Col, _ w: Double) {
            c.seg(lx, -9, lx + a * 1.1, -4.4, w, col); c.seg(lx + a * 1.1, -4.4, lx + a * 2, -0.8, w * 0.62, col); c.R(lx + a * 2 - 0.9, -1.1, 1.8, 1.1, Col(0x1c1612))
        }
        leg(-9, -sw, wool, 2.4); leg(6, sw, wool, 2.8)
        c.curve(-13, -13, -15.4, -9, -14.6 + sw * 0.6, -5, 0.8, hind); c.circ(-14.6 + sw * 0.6, -4.6, 0.9, wool)
        c.ell(-6, -12.6, 8.4, 5.4, hind)
        c.ell(4, -14.6, 8, 7.6, fur)
        c.ell(4.6, -20.6, 6, 4.4, fur)
        form([(-6, -12.6, 8.4, 5.4), (4, -14.6, 8, 7.6), (4.6, -20.6, 6, 4.4)], -25, -7)
        hair(4, -16, 8, 8, 30, fur.shade(0.7), ph * 5 + 30, 1.8)
        c.poly(fur, [-12, -16.6, -2, -19, 3, -24.6, 9, -22, 10, -12, -10, -9])
        leg(-11, sw, hind, 2.4); leg(4, -sw, fur, 2.9)
        for q in 0..<12 { let d = Double(q); c.seg(-1 + d * 0.9, -8.6 + sin(d) * 0.6, -1.3 + d * 0.9, -6.4 - hashN(d + 4) * 1.4, 0.4, wool) }
        // the head carried low, horns long and swept
        c.ell(11.4, -13.6, 4.6, 5, wool)
        c.ell(14.4, -11, 3, 3.4, wool.shade(1.15)); c.ell(15.8, -9.6, 1.5, 1.2, Col(0x1c1612))
        c.curve(11.4, -17.4, 14, -20.6, 13.2, -23.4, 0.9, Col(0xe4dcc8).shade(sh)); c.curve(10.4, -17.6, 8.6, -20, 9.8, -22.6, 0.8, Col(0xb8ae98).shade(sh))
        c.circ(13.4, -14, 0.45, Col(0xf0e0b0)); c.circ(13.5, -14, 0.25, INK)
        for q in 0..<6 { c.seg(11 + Double(q) * 0.7, -9, 10.8 + Double(q) * 0.7, -5.6 - Double(q % 2), 0.4, wool) }
        for q in 0..<7 { c.seg(1 + Double(q) * 1.1, -24.4, 0.6 + Double(q) * 1.1, -25.6, 0.35, wool) }
        c.roundCaps(false)
        c.restore()
    }
    /// A glyptodont: a domed shell of bony rosettes, an armoured cap on the head, a ringed tail, short thick legs.
    private func glyptodont(_ x: Double, _ base: Double, _ s: Double, _ ph: Double) {
        let sh = 1 - dark * 0.5
        let shell = Col(0x7a6a52).shade(sh), plate = Col(0x5c4e3c).shade(sh), skin = Col(0x6a5a46).shade(sh)
        let sw = sin(ph * 0.9)
        c.save(); c.translate(x, base); c.scale(s, s)
        c.ell(0, 0.4, 14, 1.3, Col(0x000000, 0.18))
        c.roundCaps(true)
        for (lx, a) in [(-6.0, -sw), (6.0, sw)] { c.seg(lx, -4, lx + a, -0.8, 3, skin.shade(0.8)); c.ell(lx + a + 0.6, -0.6, 2, 1, Col(0x3a3026)) }
        // the tail, in armoured rings
        for q in 0..<6 { let d = Double(q); c.ell(-11.6 - d * 1.9, -4.4 + d * 0.6, 1.9 - d * 0.16, 1.7 - d * 0.14, q % 2 == 0 ? shell : plate) }
        c.dome(0, -2.4, 12, shell)
        c.ell(0, -2.4, 12, 2, shell.shade(0.82))
        for r in 0..<4 {
            let rr = 10.4 - Double(r) * 2.7
            let cnt = 9 - r * 2
            for q in 0..<cnt {
                let a2 = PI + (Double(q) + 0.5) / Double(cnt) * PI
                let px = cos(a2) * rr, py = -2.6 + sin(a2) * rr
                c.circ(px, py, 1.15, plate); c.circ(px, py, 0.5, shell.shade(1.15))
            }
        }
        c.arcStroke(0, -2.4, 12, PI, PI * 2, 0.4, plate)
        c.save(); c.clipRect(-13, -15, 26, 13)
        form([(0, -2.4, 12, 12)], -14.4, -2.4, 0.9)
        c.restore()
        for (lx, a) in [(-4.0, sw), (8.0, -sw)] { c.seg(lx, -4, lx + a, -0.8, 3.2, skin); c.ell(lx + a + 0.6, -0.6, 2.1, 1, Col(0x3a3026)) }
        c.ell(13.4, -5, 3.2, 2.8, skin); c.dome(13, -5.6, 2.9, plate); c.ell(15.8, -4.2, 1.5, 1.3, skin.shade(0.85))
        c.circ(14.6, -5.4, 0.35, INK); c.circ(11.4, -7.2, 0.8, skin.shade(0.85))
        c.roundCaps(false)
        c.restore()
    }
    /// The short-faced bear: long-legged, on all fours taller at the shoulder than you are, a short broad muzzle.
    private func shortFacedBear(_ x: Double, _ base: Double, _ s: Double, _ ph: Double) {
        let sh = 1 - dark * 0.5
        let fur = Col(0x5a4030).shade(sh), dk = Col(0x3e2c20).shade(sh), lt = Col(0x7a5a42).shade(sh)
        let sw = sin(ph * 1.2)
        c.save(); c.translate(x, base); c.scale(s, s)
        c.ell(0, 0.4, 15, 1.4, Col(0x000000, 0.18))
        c.roundCaps(true)
        func leg(_ lx: Double, _ a: Double, _ col: Col) {
            c.seg(lx, -13, lx + a * 1.4, -6.4, 3.6, col); c.seg(lx + a * 1.4, -6.4, lx + a * 2.4, -1.2, 2.8, col); c.ell(lx + a * 2.4 + 1, -0.7, 2.6, 1.1, col)
            for q in 0..<3 { c.seg(lx + a * 2.4 + 2.4 + Double(q) * 0.5, -0.9, lx + a * 2.4 + 3.2 + Double(q) * 0.5, -0.3, 0.3, Col(0xe8e0d0)) }
        }
        leg(-8, -sw, dk); leg(7, sw, dk)
        c.ell(-5, -17, 9, 6.4, fur); c.ell(5, -18.6, 7.6, 7.4, fur); c.ell(4, -24, 5, 3, fur)
        form([(-5, -17, 9, 6.4), (5, -18.6, 7.6, 7.4), (4, -24, 5, 3)], -27, -10)
        hair(0, -18, 12, 6, 34, fur.shade(0.66), ph * 3 + 60, 1.8)
        c.poly(fur, [-12, -21, 0, -23, 6, -26.6, 11, -22, 10, -13, -12, -12])
        c.ell(-1, -12.4, 9, 1.8, dk.shade(1.15))
        leg(-10, sw, fur); leg(5, -sw, fur)
        c.seg(9, -22, 13, -22.6, 5.4, fur)
        c.ell(14.6, -22.6, 4, 3.8, fur); c.ell(17.6, -21.6, 2.4, 2.2, lt); c.ell(19.2, -22, 0.9, 0.7, INK)
        c.circ(12.6, -26, 1.3, fur); c.circ(12.6, -26, 0.6, dk); c.circ(15.6, -26.2, 1.2, fur)
        c.circ(15.8, -23.6, 0.4, INK); c.seg(16.4, -20.6, 18.6, -20.4, 0.3, dk)
        for q in 0..<14 { let d = Double(q); c.seg(-11 + d * 1.6, -11.6 + sin(d) * 0.5, -11.3 + d * 1.6, -10 - hashN(d + 6), 0.35, dk) }
        c.ell(-13.4, -18.4, 1.4, 1.2, dk)
        c.roundCaps(false)
        c.restore()
    }
    /// Smilodon: built like a bear more than a lion. Massive forequarters, a sloping back, a bobtail, and the sabres.
    private func smilodon(_ x: Double, _ base: Double, _ s: Double) {
        let sh = 1 - dark * 0.5
        let fur = Col(0xb8925e).shade(sh), dk = Col(0x8a6a40).shade(sh), under = Col(0xe0cca0).shade(sh)
        c.save(); c.translate(x, base); c.scale(s, s)
        c.roundCaps(true)
        c.seg(-7, -5, -8, 0, 2.2, dk); c.seg(5, -6, 5, 0, 2.8, dk)
        c.curve(-9.4, -8.6, -11.6, -9, -12.2, -7 + sin(NOW * 2) * 0.6, 1.4, fur)
        c.ell(-4.4, -7.4, 6, 3.4, fur); c.ell(3.4, -8.6, 5.4, 4.6, fur)
        c.poly(fur, [-9, -9.6, 0, -11, 5, -13.4, 8, -11, 7, -6, -9, -5])
        c.ell(0, -5.4, 6.4, 1.3, under)
        form([(-4.4, -7.4, 6, 3.4), (3.4, -8.6, 5.4, 4.6)], -13.2, -4, 0.85)
        c.seg(-5, -5, -5.6, 0, 2.3, fur); c.seg(7, -6, 7.4, 0, 3, fur); c.ell(8.4, -0.4, 2, 0.9, fur); c.ell(-4.8, -0.4, 1.8, 0.8, fur)
        c.seg(7, -11, 9.6, -12.6, 4, fur)
        c.ell(10.6, -13, 3.2, 2.9, fur); c.ell(13, -12, 1.9, 1.7, under); c.poly(Col(0x3a2a20), [14.2, -12.6, 15, -12, 14.2, -11.6])
        c.poly(dk, [8.4, -15, 8.6, -17, 10, -15.4]); c.poly(dk, [10.2, -15.4, 10.8, -17.2, 11.8, -15.2])
        c.circ(11.4, -13.6, 0.4, Col(0xd8c040)); c.circ(11.5, -13.6, 0.2, INK)
        c.curve(12.6, -11, 12.4, -8.6, 13.2, -6.6, 0.7, Col(0xf4f0e4)); c.curve(11.6, -11, 11.4, -9, 12, -7.4, 0.55, Col(0xd8d0c0))
        for q in 0..<7 { c.circ(-7 + Double(q) * 2.1, -8.6 + Double(q % 2) * 1.6, 0.4, dk.alpha(0.6)) }
        c.roundCaps(false)
        c.restore()
    }
    /// A hunter of the end of the ice age: hide tunic and leggings, long hair tied back, a spear with a fluted
    /// stone point, a pack on the back.
    private func hunter(_ x: Double, _ base: Double, _ seed: Double, _ ph: Double) {
        if x < -20 || x > W + 20 { return }
        let sh = 1 - dark * 0.45
        let skin = Col(0x8a5a3a).shade(sh), hide = (hashN(seed) < 0.5 ? Col(0xa8845a) : Col(0x8f6e48)).shade(sh), hair = Col(0x1a1412)
        let s = sin(ph)
        let hip = base - 9.4, top = hip - 7.4
        c.ell(x + sunLean * 6, base + 0.4, 4 + abs(sunLean) * 6, 1, Col(0x000000, shadowA * 0.9))
        c.roundCaps(true)
        for (a, d) in [(-s, 0.8), (s, 1.0)] {
            c.seg(x, hip, x + a * 2, hip + 4.7, 2.2, hide.shade(d)); c.seg(x + a * 2, hip + 4.7, x + a * 3.5, base - 0.5, 1.8, hide.shade(d * 0.9))
            c.ell(x + a * 3.5 + 0.8, base - 0.3, 1.6, 0.8, Col(0x5a4030).shade(d))
        }
        c.RR(x - 4.6, top + 0.4, 3, 6, 1.2, Col(0x6a5238).shade(sh))
        c.poly(hide, [x - 2.6, top + 1, x - 1.6, top, x + 1.6, top, x + 2.6, top + 1, x + 2.4, hip + 2.4, x - 2.4, hip + 2.4])
        for q in 0..<6 { c.seg(x - 2.2 + Double(q) * 0.9, hip + 2.4, x - 2.2 + Double(q) * 0.9, hip + 3.6, 0.3, hide.shade(0.8)) }
        c.R(x - 2.4, hip - 0.6, 4.8, 0.6, Col(0x3a2a1e))
        c.seg(x, top + 0.8, x + 2.6, top + 4, 1.6, hide); c.seg(x + 2.6, top + 4, x + 3.6, top + 2.4, 1.3, skin); c.circ(x + 3.6, top + 2.2, 0.8, skin)
        c.roundCaps(false)
        c.seg(x + 3.4, base - 2, x + 4, top - 12, 0.45, Col(0x6a4a2e))
        c.poly(Col(0xd8d0c0), [x + 3.5, top - 12, x + 4.1, top - 15.4, x + 4.7, top - 12]); c.R(x + 3.6, top - 12.4, 0.9, 1, Col(0x3a2a1e))
        c.R(x - 0.4, top - 1.3, 1.4, 1.8, skin.shade(0.88))
        let hx = x + 0.5, hy = top - 3.2
        c.ell(hx - 1.3, hy + 1.8, 1.3, 3.2, hair)
        c.ell(hx - 0.7, hy - 0.1, 1.9, 2.2, hair)
        c.ell(hx, hy, 2.0, 2.3, skin)
        c.poly(skin, [hx + 1.7, hy - 0.3, hx + 2.5, hy + 0.7, hx + 1.6, hy + 0.9])
        c.R(hx + 0.7, hy - 0.5, 0.6, 0.6, hair); c.R(hx + 0.7, hy + 1.3, 0.8, 0.22, Col(0x6a3a2e))
        c.dome(hx - 0.2, hy - 0.5, 2.1, hair)
    }

    /// The moon at a given phase: the dark side barely there, the lit side a true crescent, half or gibbous shape.
    private func moonDisc(_ mx: Double, _ my: Double, _ r: Double, _ lit: Double) {
        // a wide faint halo, the kind thin high cloud puts round the moon, and earthshine on the dark side
        c.ellStroke(mx, my, r * 4.6, r * 4.6, 0.5, Col(0xdfe6ff, 0.07)); c.ellStroke(mx, my, r * 4.9, r * 4.9, 0.4, Col(0xffe0c0, 0.04))
        c.circ(mx, my, r, Col(0x4a5478, 0.55))
        let k = 1 - 2 * clampD(lit, 0.12, 1)
        var pts: [Double] = []
        for q in 0...16 { let a = -PI / 2 + PI * Double(q) / 16; pts.append(mx + cos(a) * r); pts.append(my + sin(a) * r) }
        for q in 0...16 { let a = PI / 2 - PI * Double(q) / 16; pts.append(mx + cos(a) * r * k); pts.append(my + sin(a) * r) }
        c.poly(Col(0xeef0fa), pts)
        c.ell(mx + r * 0.3, my - r * 0.2, r * 0.3, r * 0.24, Col(0xc4cade, 0.8)); c.ell(mx + r * 0.5, my + r * 0.36, r * 0.2, r * 0.16, Col(0xc8cee0, 0.8)); c.circ(mx + r * 0.1, my + r * 0.5, r * 0.1, Col(0xbcc2d6, 0.8))
    }

    /// A desert rock with a lit top.
    private func rock(_ x: Double, _ base: Double, _ r: Double) {
        let col = Col(0x8a6a54).shade(1 - dark * 0.4)
        // sits in its own shadow, dark on the lee side, lit on top; the big ones crack, carry lichen and shed a chip or two
        c.ell(x + r * 0.2, base + 0.3, r * 1.15, r * 0.22, Col(0x000000, 0.17))
        c.ell(x, base - r * 0.4, r, r * 0.6, col)
        c.ell(x + r * 0.25, base - r * 0.25, r * 0.7, r * 0.4, col.shade(0.82))
        c.ell(x - r * 0.2, base - r * 0.65, r * 0.6, r * 0.25, col.shade(1.25))
        if r > 2 {
            c.seg(x - r * 0.1, base - r * 0.88, x + r * 0.12, base - r * 0.5, 0.25, col.shade(0.6)); c.seg(x + r * 0.12, base - r * 0.5, x + r * 0.02, base - r * 0.1, 0.25, col.shade(0.6))
            c.circ(x - r * 0.5, base - r * 0.38, r * 0.13, Col(0xb8c07a, 0.6).shade(1 - dark * 0.4)); c.circ(x - r * 0.3, base - r * 0.26, r * 0.08, Col(0xd8a04a, 0.6).shade(1 - dark * 0.4))
            c.ell(x + r * 1.25, base, r * 0.28, r * 0.18, col.shade(0.9)); c.ell(x - r * 1.2, base + 0.2, r * 0.18, r * 0.12, col.shade(1.1))
        }
    }

    /// A concrete vault toilet like the ones at the LTVA.
    private func outhouse(_ x: Double, _ base: Double, _ s: Double) {
        if x < -30 || x > W + 30 { return }
        c.save()
        c.translate(x, base)
        c.scale(s, s)
        let wall = Col(0xcdb894).shade(1 - dark * 0.4)
        c.R(-12, -26, 24, 26, wall)
        var y = -26.0
        while y < 0 { c.R(-12, y, 24, 0.4, wall.shade(0.88)); y += 3 }
        c.poly(Col(0x6a4a34), [-15, -26, 0, -31, 15, -26])
        c.R(6, -36, 2.2, 8, Col(0x2a2a2a))
        c.R(-6, -21, 11, 21, Col(0x7a5a44))
        c.R(-4, -17, 3, 3, Col(0x2a4a8a))
        c.R(-12, -2, 24, 2, wall.shade(0.8))
        // a shadow alongside, a shingled roof with a vent cap, strap hinges, a latch, the occupied flag, a worn path to the door
        c.ell(6, 0.6, 15, 1.6, Col(0x000000, 0.14))
        for q in 0..<5 { c.seg(-12 + Double(q) * 2.4, -26.8 - Double(q) * 0.8, -9.6 + Double(q) * 2.4, -27.6 - Double(q) * 0.8, 0.3, Col(0x4a3222)); c.seg(12 - Double(q) * 2.4, -26.8 - Double(q) * 0.8, 9.6 - Double(q) * 2.4, -27.6 - Double(q) * 0.8, 0.3, Col(0x4a3222)) }
        c.R(5.4, -37, 3.4, 1.2, Col(0x3a3a3a))
        c.R(-6, -18, 2.6, 0.7, Col(0x3a3a3a)); c.R(-6, -5, 2.6, 0.7, Col(0x3a3a3a))
        c.circ(3.6, -10.4, 0.7, Col(0xc8c4bc)); c.R(2.2, -12.6, 2.2, 1.1, Col(0x3fb06a))
        c.R(-6, -21, 0.5, 21, Col(0x5a3e2c)); c.R(4.5, -21, 0.5, 21, Col(0x5a3e2c))
        c.ell(-0.5, 1.2, 6, 1, Col(0xe8d4ac, 0.5))
        c.restore()
    }

    /// A gold coin, the game's money.
    /// A dark HUD pill with a shadow under it, a lit top edge and a faint rim.
    private func hudPill(_ x: Double, _ y: Double, _ w: Double, _ h: Double) {
        c.RR(x, y + 1.2, w, h, h / 2, Col(0x000000, 0.25))
        c.RR(x - 0.5, y - 0.5, w + 1, h + 1, h / 2 + 0.5, Col(0xf5ead2, 0.2))
        c.RR(x, y, w, h, h / 2, Col(0x1c1410, 0.78))
        c.RR(x + 4, y + 1.2, w - 8, h * 0.28, h * 0.14, Col(0xffffff, 0.12))
    }
    func coin(_ x: Double, _ y: Double, _ r: Double) {
        c.circ(x, y + r * 0.14, r, Col(0x7a5a1a, 0.55))
        c.circ(x, y, r, Col(0xb8862a))
        c.circ(x, y, r * 0.82, GOLD)
        c.arcStroke(x, y, r * 0.8, PI * 1.05, PI * 1.55, max(0.3, r * 0.1), Col(0xfff2c0, 0.75))
        // every so often a bar of light sweeps across the face
        let sw = (NOW * 0.5 + x * 0.01).truncatingRemainder(dividingBy: 1)
        if sw < 0.25 { c.R(x - r * 0.62 + sw * 4 * r, y - r * 0.6, r * 0.24, r * 1.2, Col(0xffffff, 0.5 * sin(sw * 4 * PI))) }
        c.arcStroke(x, y, r * 0.55, 0, PI * 2, max(0.4, r * 0.12), Col(0xb8862a))
        c.circ(x - r * 0.3, y - r * 0.3, r * 0.22, Col(0xfff2c0, 0.8))
    }

    // MARK: ring, HUD, screens

    private func ring(_ i: Int) {
        // the ring stays on screen, clear of the edges
        let x = clampD(g.spots[i].x - cam, 46, W - 46)
        // never up under the coins, health and cred bar
        let y = max(GY - (g.spots[i].kind == .gemworld ? 70.0 : (g.spots[i].kind == .skoolie ? 72.0 : 68.0)), GY + (50 - GY - 2) / ZOOM)
        guard let o = g.offer(i) else {
            g.text(g.note(i), x, y, 5, CREAM, plate: true)
            return
        }
        let r = 11.0
        // a soft halo that breathes, a dark dial with tick marks, and a bright bead leading the fill
        let rc = o.earn > 0 ? GREEN : GOLD
        c.glow(x, y, r + 9 + sin(NOW * 3) * 1.5, rc.alpha(0.16), rc.alpha(0))
        c.circ(x, y, r + 2.5, Col(0x1c1410, 0.62))
        c.circ(x, y, r - 1.9, Col(0x2e2018, 0.55))
        c.arcStroke(x, y, r, 0, PI * 2, 2.6, Col(0xffffff, 0.22))
        for q in 0..<12 {
            let ta = Double(q) / 12 * PI * 2
            c.seg(x + cos(ta) * (r + 1.5), y + sin(ta) * (r + 1.5), x + cos(ta) * (r + 2.3), y + sin(ta) * (r + 2.3), 0.3, Col(0xffffff, 0.3))
        }
        if g.ringProg > 0 {
            let pa = -PI / 2 + PI * 2 * min(1, g.ringProg)
            c.roundCaps(true)
            c.arcStroke(x, y, r, -PI / 2, pa, 2.6, rc)
            c.roundCaps(false)
            c.circ(x + cos(pa) * r, y + sin(pa) * r, 1.9, Col(0xffffff, 0.85))
        }
        let label = o.earn > 0 ? "+\(o.earn)" : "\(o.cost)"
        let short = Double(o.cost) > g.money + g.ringPaid
        g.text(label, x, y, label.count > 4 ? 5.6 : 7, short ? REDC : (o.earn > 0 ? GREEN : CREAM), bold: true)
        // the words sit above the ring on a dark plate, clear of shop signs and place names below
        g.text(o.label, x, y - 19, 5, CREAM, plate: true)
    }

    /// The gamepad in the bottom-left corner. Outside it is left and right; in the mine up and down climb too.
    private func pad(full: Bool) {
        let (cx, cy) = g.padC, a = 15.5, b = 14.0
        if full { c.circ(cx, cy, 30, Col(0x000000, 0.18)) } else { c.RR(cx - a - b / 2 - 2, cy - b / 2 - 2, 2 * a + b + 4, b + 4, (b + 4) / 2, Col(0x000000, 0.3)) }
        var dirs: [(Int, Int)] = [(-1, 0), (1, 0)]
        if full { dirs += [(0, -1), (0, 1)] }
        for (dx, dy) in dirs {
            let on = g.padX == dx && g.padY == dy && (dx != 0 || dy != 0)
            let x = cx + Double(dx) * a, y = cy + Double(dy) * a
            c.RR(x - b / 2, y - b / 2, b, b, 4, Col(0xffffff, on ? 0.42 : (full ? 0.16 : 0.22)))
            let s = 4.0, fx = Double(dx), fy = Double(dy)
            // a small arrow pointing out from the middle
            c.poly(CREAM.alpha(on ? 1 : 0.8), [x + fx * s, y + fy * s, x - fx * s * 0.6 + fy * s, y - fy * s * 0.6 + fx * s, x - fx * s * 0.6 - fy * s, y - fy * s * 0.6 - fx * s])
        }
        if full { c.circ(cx, cy, 3, Col(0xffffff, 0.12)) }
    }

    private func hud() {
        let l = g.safeL + 8, r = W - g.safeR - 8
        c.RR(l, 5, 132, 14, 7, Col(0x1c1410, 0.68))
        c.RR(l + 5, 5.8, 122, 0.9, 0.45, Col(0xffffff, 0.14))
        c.R(l + 39, 8, 0.5, 8, Col(0xffffff, 0.14)); c.R(l + 93, 8, 0.5, 8, Col(0xffffff, 0.14))
        coin(l + 10, 12, 4)
        g.text("\(Int((g.money + 0.0001).rounded(.down)))", l + 17, 12, 7.5, GOLD, align: 1, bold: true)
        // health
        let hx = l + 46
        // the heart beats, faster and bigger when you're run down
        let beat = g.health < 35 ? 1 + 0.22 * abs(sin(NOW * 6)) : 1 + 0.05 * abs(sin(NOW * 2.2))
        c.save(); c.translate(hx + 1.5, 12.4); c.scale(beat, beat)
        c.circ(-1.5, -1.4, 2, REDC); c.circ(1.5, -1.4, 2, REDC)
        c.poly(REDC, [-3.4, -0.4, 3.4, -0.4, 0, 3.6])
        c.circ(-2, -2, 0.7, Col(0xffffff, 0.55))
        c.restore()
        c.RR(hx + 8, 10, 34, 4, 2, Col(0xffffff, 0.2))
        let hw2 = 34 * g.health / 100
        c.RR(hx + 8, 10, hw2, 4, 2, g.health < 35 ? REDC : GREEN)
        if hw2 > 4 { c.RR(hx + 9, 10.5, hw2 - 2, 1.2, 0.6, Col(0xffffff, 0.3)) }
        for q in 1..<4 { c.R(hx + 8 + 34 * Double(q) / 4, 10, 0.4, 4, Col(0x000000, 0.22)) }
        // cred
        let sx = l + 100
        var star: [Double] = []
        for k in 0..<10 {
            let a = -PI / 2 + Double(k) * PI / 5
            let rr = k % 2 == 0 ? 4.0 : 1.7
            star.append(sx + cos(a) * rr); star.append(12.2 + sin(a) * rr)
        }
        c.glow(sx, 12.2, 9, GOLD.alpha(0.14 + 0.08 * sin(NOW * 2)), GOLD.alpha(0))
        c.poly(GOLD, star)
        c.poly(Col(0xfff4c0, 0.7), [sx, 8.2, sx + 1, 11, sx, 12.2, sx - 1, 11])
        c.poly(Col(0x8a5a1a, 0.3), [sx, 12.2, sx + 3.8, 11, sx + 1.6, 13.4, sx + 2.4, 15.4])
        if g.credPopT > 0 {
            // cred going up is the point of the game: make it land
            let u = clampD(g.credPopT / 1.6, 0, 1)
            let pop = sin((1 - u) * PI)
            c.glow(sx, 12.2, 18 + pop * 22, GOLD.alpha(0.55 * u), GOLD.alpha(0))
            for q in 0..<8 {
                let a = Double(q) / 8 * PI * 2 + NOW * 2
                let r0 = 6 + (1 - u) * 10, r1 = r0 + 5 * u
                c.seg(sx + cos(a) * r0, 12.2 + sin(a) * r0, sx + cos(a) * r1, 12.2 + sin(a) * r1, 1, GOLD.alpha(u))
            }
            var big: [Double] = []
            for q in 0..<10 {
                let a = -PI / 2 + Double(q) * PI / 5
                let rr = (q % 2 == 0 ? 4.0 : 1.7) * (1 + pop * 1.3)
                big.append(sx + cos(a) * rr); big.append(12.2 + sin(a) * rr)
            }
            c.poly(Col(0xfff0a0), big)
            g.text("+\(g.credPopN) cred", sx + 2, 30 - pop * 3, 8 + pop * 3, GOLD, bold: true, plate: true)
        }
        g.text("\(g.cred)", sx + 7, 12, 7, CREAM, align: 1, bold: true)
        if g.phase == .play && !g.overlay && g.hintT <= 0 && g.arriveT <= 0 {
            // the strip you are on, end to end: where the places are, where your camp and ride are, where you stand
            let mw = min(130.0, W * 0.36), mx = W / 2 - mw / 2, my = H - 9.0
            c.RR(mx - 4, my - 5, mw + 8, 10.6, 5.3, Col(0x14202a, 0.72))
            c.R(mx, my - 0.3, mw, 0.6, Col(0xf2e8c8, 0.35))
            func at(_ wx: Double) -> Double { return mx + clampD(wx / g.WORLD, 0, 1) * mw }
            c.R(at(cam), my - 2.6, max(3, at(cam + W / ZOOM) - at(cam)), 5.2, Col(0xffffff, 0.1))
            for (i, sp) in g.spots.enumerated() {
                let left = g.offer(i) != nil
                c.circ(at(sp.x), my, left ? 1.25 : 0.9, left ? Col(0xf2c14e) : Col(0xf2e8c8, 0.5))
            }
            if g.rigHere && !g.inPast {
                let rxm = at(g.rigX)
                c.poly(Col(0xe8684a), [rxm - 2, my + 0.6, rxm, my - 3, rxm + 2, my + 0.6]); c.R(rxm - 1.4, my + 0.6, 2.8, 1.6, Col(0xe8684a))
            }
            if g.toy >= 0 && g.toyHere && !g.onToy && !g.inPast { c.RR(at(g.toyX) - 1.4, my + 1, 2.8, 1.5, 0.5, Col(0x8ad0ff)) }
            let pm = at(g.px)
            c.circ(pm, my, 2.1, Col(0x14202a)); c.circ(pm, my, 1.5, Col(0xffffff))
            c.poly(Col(0xffffff), [pm + g.face * 2.2, my - 1, pm + g.face * 3.6, my, pm + g.face * 2.2, my + 1])
            g.hits.append(Hit(id: 60, x: mx - 4, y: my - 6, w: mw + 8, h: 13))
        }
        if g.credPopT > 0 && !g.overlay {
            // and say it out loud in the middle of the screen: a starburst, a banner, stars flying up to the count
            let u = clampD(g.credPopT / 1.6, 0, 1), t = 1 - u
            let cx = W / 2, cy = H * 0.34
            c.R(0, 0, W, H, GOLD.alpha(0.2 * u * u * u))
            for q in 0..<14 {
                let a = Double(q) / 14 * PI * 2 + NOW * 0.8
                c.poly(GOLD.alpha(0.22 * u), [cx, cy, cx + cos(a) * 70, cy + sin(a) * 70, cx + cos(a + 0.12) * 70, cy + sin(a + 0.12) * 70])
            }
            for q in 0..<12 {
                let a = Double(q) / 12 * PI * 2 + 0.4
                let rr = 10 + t * 64
                let px = cx + cos(a) * rr, py = cy + sin(a) * rr * 0.6 + t * t * 26
                var st: [Double] = []
                for k in 0..<10 {
                    let b = -PI / 2 + Double(k) * PI / 5 + NOW * 3
                    let r2 = (k % 2 == 0 ? 3.0 : 1.3) * u
                    st.append(px + cos(b) * r2); st.append(py + sin(b) * r2)
                }
                c.poly([GOLD, Col(0xfff0a0), Col(0xffb040)][q % 3], st)
            }
            let fly = clampD(t * 1.8 - 0.5, 0, 1)
            if fly > 0 && fly < 1 {
                let fx = cx + (sx - cx) * fly, fy = cy + (12.2 - cy) * fly - sin(fly * PI) * 20
                c.glow(fx, fy, 9, GOLD.alpha(0.7), GOLD.alpha(0)); c.circ(fx, fy, 2.6, Col(0xfff0a0))
            }
            let grow = min(1, t * 6)
            if u > 0.25 { g.text("+\(g.credPopN) CRED", cx, cy, 10 + grow * 8, GOLD, bold: true, plate: true) }
        }
        if g.coinPopT > 0 {
            // coins arc up from where you stand and land in the purse; a big payday rains them
            let u = clampD(g.coinPopT / 1.5, 0, 1), t = 1 - u
            let cnt = min(16, 3 + g.coinPopN / 4)
            for q in 0..<cnt {
                let d = Double(q) / Double(cnt)
                let tt = t * 1.7 - d * 0.6
                if tt <= 0 || tt >= 1 { continue }
                let fx0 = W / 2 + (hashN(Double(q) + 9700) - 0.5) * 40
                let fx = fx0 + (l + 10 - fx0) * tt
                let fy = H * 0.6 + (12 - H * 0.6) * tt - sin(tt * PI) * 34
                coin(fx, fy, 3.2)
            }
            let pop = sin(min(1, t * 3) * PI)
            c.glow(l + 10, 12, 10 + pop * 10, GOLD.alpha(0.5 * u), GOLD.alpha(0))
            g.text("+\(g.coinPopN)", l + 12, 30 - pop * 2, 7 + pop * 3, GREEN, align: 1, bold: true, plate: true)
            if g.coinPopN >= 25 && !g.overlay {
                for q in 0..<18 {
                    let d = Double(q)
                    let fx = W * (0.2 + hashN(d + 9720) * 0.6)
                    let fy = -10 + (t * 1.4 - hashN(d + 9730) * 0.4) * (H * 0.9)
                    if fy > 0 && fy < H { coin(fx, fy, 2.6 + hashN(d + 9740) * 1.6) }
                }
                if u > 0.3 { g.text("+\(g.coinPopN) COINS", W / 2, H * 0.5, 11, GREEN, bold: true, plate: true) }
            }
        }

        var pack = (g.inPast ? "Winter 1026" : dateText(g.day + (g.dayT > 0.66 && g.hour() < 7 ? 1 : 0))) + "  " + g.clockText() + "  ·  " + g.areaName(g.area)
        if g.inPast { pack = (g.deep ? "5 million years ago" : g.iceAge ? "Ice age, 11,000 BC" : "Winter 1026") + "  " + g.clockText() + "  ·  " + g.areaName(g.area) + "  ·  field notes \(g.notesHere)/\(g.notesTotal)" }
        var extras: [String] = []
        if g.wood > 0 { extras.append("firewood \(g.wood)") }
        if g.jewelry > 0 { extras.append("pendants \(g.jewelry)") }
        if g.rocks > 0 { extras.append("specimens \(g.rocks)") }
        if g.odd > 0 { extras.append("oddities \(g.odd)") }
        if g.rig != .tent && !g.resident && !g.house {
            if g.tanks < 40 { extras.insert("tanks \(Int(100 - g.tanks))% full", at: 0) }
            if g.propane < 40 { extras.insert("propane \(Int(g.propane))%", at: 0) }
        }
        if g.page { extras.append("\(g.followersText()) followers") }
        let room = r - (l + 132) - 14
        for e in extras where Double(pack.count + e.count + 5) * 2.75 < room { pack += "  ·  " + e }
        g.text(pack, r, 12, 5.5, CREAM, align: 2, bold: true, plate: true)
        if g.previewing {
            c.RR(l, 23, 74, 14, 7, REDC.alpha(0.9))
            g.text("PREVIEW  ·  tap to exit", l + 37, 30, 4.2, CREAM, bold: true)
            g.hits.append(Hit(id: 86, x: l - 4, y: 19, w: 82, h: 22))
        }
        // the map button
        hudPill(r - 30, 24, 30, 13)
        c.arcStroke(r - 22, 30.5, 3.2, 0, PI * 2, 0.8, GOLD)
        c.poly(GOLD, [r - 22, 34.6, r - 24.4, 31.4, r - 19.6, 31.4])
        g.text("MAP", r - 11, 30.5, 5, CREAM, bold: true)
        g.hits.append(Hit(id: 60, x: r - 36, y: 20, w: 40, h: 22))
        // in town: the view from above
        if g.inTown && !g.previewing {
            let ty = 92.0
            hudPill(r - 30, ty, 30, 13)
            c.R(r - 26, ty + 3.4, 7, 1, GOLD); c.R(r - 26, ty + 6, 7, 1, GOLD); c.R(r - 23, ty + 2.4, 1, 7.4, GOLD)
            g.text("TOWN", r - 9.6, ty + 6.5, 4, CREAM, bold: true)
            g.hits.append(Hit(id: 383, x: r - 36, y: ty - 1, w: 40, h: 16))
        }
        // sound on / off
        hudPill(r - 30, 41, 30, 13)
        c.poly(CREAM, [r - 25, 45.6, r - 22.6, 45.6, r - 19.6, 43, r - 19.6, 52, r - 22.6, 49.4, r - 25, 49.4])
        if g.muted { c.seg(r - 18, 44.4, r - 13, 50.6, 0.9, REDC); c.seg(r - 13, 44.4, r - 18, 50.6, 0.9, REDC) }
        else { c.arcStroke(r - 19.6, 47.5, 3, -0.8, 0.8, 0.7, CREAM); c.arcStroke(r - 19.6, 47.5, 5.4, -0.8, 0.8, 0.7, CREAM.alpha(0.7)) }
        g.text(g.muted ? "OFF" : "ON", r - 7, 47.5, 4, CREAM.alpha(0.8), bold: true)
        g.hits.append(Hit(id: 63, x: r - 36, y: 42, w: 40, h: 18))
        // a quick way for testers to write in
        let fy = 74.0
        hudPill(r - 30, fy, 30, 13)
        g.text("?", r - 21, fy + 6.5, 5.2, CREAM, bold: true)
        g.text("bug", r - 10, fy + 6.5, 3.4, CREAM.alpha(0.8))
        g.hits.append(Hit(id: 69, x: r - 36, y: fy + 1, w: 40, h: 16))
        // your phone
        do {
            hudPill(r - 30, 58, 30, 13)
            c.RR(r - 25.6, 59.6, 5.6, 9.8, 1.2, CREAM); c.R(r - 24.6, 61, 3.6, 6.6, Col(0x3b5bdb))
            g.text(g.page ? g.followersText() : "goals", r - 10, 64.5, g.page ? 4 : 3.4, CREAM, bold: true)
            if g.page && !g.seen.contains(26) { c.circ(r - 2, 59.5, 2.8 + sin(NOW * 4) * 0.6, REDC.alpha(0.35)); c.circ(r - 2, 59.5, 2, REDC); c.circ(r - 2.6, 58.9, 0.6, Col(0xffffff, 0.6)) }
            g.hits.append(Hit(id: 67, x: r - 36, y: 60, w: 40, h: 18))
        }

        // the pad and the hold button
        let py = H - 24
        pad(full: false)
        let bx = W - g.safeR - 34
        c.circ(bx, py, 13, Col(0xffffff, g.input.hold ? 0.34 : 0.14))
        c.arcStroke(bx, py, 13, 0, PI * 2, 1, Col(0xffffff, 0.45))
        // a glass button: light along the top, shade along the bottom, a gold ring while it's held
        c.arcStroke(bx, py, 10.6, PI * 1.15, PI * 1.85, 0.9, Col(0xffffff, 0.28))
        c.arcStroke(bx, py, 10.6, PI * 0.2, PI * 0.8, 0.9, Col(0x000000, 0.16))
        if g.input.hold { c.arcStroke(bx, py, 14.6 + sin(NOW * 8) * 0.5, 0, PI * 2, 1, GOLD.alpha(0.7)) }
        g.text("HOLD", bx, py, 4.6, CREAM.alpha(0.85), bold: true)

        if g.arriveT > 0 {
            let a = clampD(min(g.arriveT, (4.5 - g.arriveT) * 2), 0, 1)
            let d = AREAS[g.area.rawValue]
            g.text(d.name.uppercased(), W / 2, H * 0.3, 17, CREAM.alpha(a), bold: true)
            g.text(d.sub, W / 2, H * 0.3 + 15, 6.5, GOLD.alpha(a), bold: true)
        }
        if g.hintT > 0 {
            g.text(g.hintText, W / 2, H - 22, 5.4, CREAM.alpha(clampD(g.hintT, 0, 1)), wrap: W * 0.46, plate: true)
        }
    }

    /// The travel map: a sketch of Quartzsite with the five places, how you'd get to each, and the event calendar.
    /// Quartzsite from above, drawn from the real lot lines: every parcel around Main Street, with the roads showing as
    /// the gaps between them; Main running up to the northeast, I-10 below, Central Avenue and US 95 crossing it.
    /// The places in the game sit on their real lots. Tap one to go there.
    private func townOverlay() {
        g.hits.removeAll(keepingCapacity: true)
        g.texts.removeAll(keepingCapacity: true)
        g.hits.append(Hit(id: -2, x: 0, y: 0, w: W, h: H))
        let tm = TownMap.shared
        let L = g.safeL + 6, R = W - g.safeR - 6
        let viewM = 1300.0, sc = (R - L) / viewM
        let c0 = tm.point(tm.sOf(g.townCenter))
        let cxm = c0.0, cym = c0.1
        let SX = { (m: Double) -> Double in (L + R) / 2 + (m - cxm) * sc }
        let midY = H * 0.5
        let SY = { (m: Double) -> Double in midY + (m - cym) * sc }
        // the desert, and the roads underneath everything
        c.R(0, 0, W, H, Col(0xcfb488))
        for k in 0..<140 { let d = Double(k) + 900; c.circ(hashN(d) * W, hashN(d + 1) * H, 0.7 + hashN(d + 2) * 1.3, Col(0x7a8a5a, 0.45)) }
        func road(_ pts: [(Double, Double)], _ w: Double, _ col: Col) {
            for i in 1..<pts.count { c.seg(SX(pts[i - 1].0), SY(pts[i - 1].1), SX(pts[i].0), SY(pts[i].1), w * sc, col) }
        }
        c.roundCaps(true)
        road(TOWN_I10, 80, Col(0x5a5a5e)); road(TOWN_I10, 6, Col(0xb89a6a))
        road(TOWN_MAIN, 26, Col(0x606064)); road(TOWN_CENTRAL, 20, Col(0x606064))
        road(TOWN_MAIN, 1.2, Col(0xf2c14e, 0.9))
        c.roundCaps(false)
        // traffic: trucks and RVs on the interstate both ways, and a few cars on Main
        func along(_ pts: [(Double, Double)], _ f: Double) -> (Double, Double) {
            var tot = 0.0
            for i in 1..<pts.count { tot += hypot(pts[i].0 - pts[i - 1].0, pts[i].1 - pts[i - 1].1) }
            var want = f * tot
            for i in 1..<pts.count {
                let seg = hypot(pts[i].0 - pts[i - 1].0, pts[i].1 - pts[i - 1].1)
                if want <= seg && seg > 0 { let t = want / seg; return (pts[i - 1].0 + (pts[i].0 - pts[i - 1].0) * t, pts[i - 1].1 + (pts[i].1 - pts[i - 1].1) * t) }
                want -= seg
            }
            return pts[pts.count - 1]
        }
        for q in 0..<16 {
            let dq = Double(q)
            let east = q % 2 == 0
            var f = (NOW * 0.006 * (0.8 + hashN(dq + 9400) * 0.4) + hashN(dq + 9410)).truncatingRemainder(dividingBy: 1)
            if !east { f = 1 - f }
            let p = along(TOWN_I10, f), p2 = along(TOWN_I10, min(1, f + 0.002))
            let ang = atan2(p2.1 - p.1, p2.0 - p.0)
            let off = (east ? 18.0 : -18.0) * sc
            c.save(); c.translate(SX(p.0) - sin(ang) * off, SY(p.1) + cos(ang) * off); c.rotate(ang)
            let truck = hashN(dq + 9420) < 0.5
            c.RR(truck ? -4.5 : -2.4, -1.2, truck ? 9 : 4.8, 2.4, 0.6, truck ? Col(0xf4f4f0) : carTint(dq + 9430))
            c.restore()
        }
        for q in 0..<6 {
            let dq = Double(q)
            var f = (NOW * 0.01 * (0.8 + hashN(dq + 9440) * 0.4) + hashN(dq + 9450)).truncatingRemainder(dividingBy: 1)
            if q % 2 == 1 { f = 1 - f }
            let p = along(TOWN_MAIN, f)
            c.RR(SX(p.0) - 2, SY(p.1) - 1.1, 4, 2.2, 0.6, carTint(dq + 9460))
        }
        // the lots
        let vx0 = cxm - viewM * 0.6, vx1 = cxm + viewM * 0.6, vy0 = cym - H / sc * 0.6, vy1 = cym + H / sc * 0.6
        let named = Set(TOWN_ANCHORS.values.map { $0.0 })
        for (i, poly) in tm.lots.enumerated() {
            let bx = tm.boxes[i]
            if bx.2 < vx0 || bx.0 > vx1 || bx.3 < vy0 || bx.1 > vy1 { continue }
            var pts: [Double] = []
            for p in poly { pts.append(SX(p.0)); pts.append(SY(p.1)) }
            let big = (bx.2 - bx.0) * (bx.3 - bx.1) > 60000
            c.poly(named.contains(i) ? Col(0xf2e6c8) : (big ? Col(0xd8c49c) : Col(0xe6dabe)), pts)
            for j in 0..<poly.count { let a = poly[j], b2 = poly[(j + 1) % poly.count]; c.seg(SX(a.0), SY(a.1), SX(b2.0), SY(b2.1), 0.35, Col(0x9a8a70)) }
            // what sits on the lot, seen from above: a roof with its shadow, or rows of RVs in the big parks
            let fi = Double(i)
            let cx2 = SX((bx.0 + bx.2) / 2), cy2 = SY((bx.1 + bx.3) / 2)
            let lw = (bx.2 - bx.0) * sc, lh = (bx.3 - bx.1) * sc
            if big {
                if hashN(fi + 9300) < 0.55 {
                    let cols = max(2, min(7, Int(lw / 7))), rows = max(1, min(5, Int(lh / 10)))
                    for rr in 0..<rows { for cc in 0..<cols {
                        if hashN(fi * 7 + Double(rr * 9 + cc) + 9310) < 0.25 { continue }
                        let rx = cx2 - lw * 0.32 + (Double(cc) + 0.5) * lw * 0.64 / Double(cols), ry = cy2 - lh * 0.3 + (Double(rr) + 0.5) * lh * 0.6 / Double(rows)
                        c.R(rx - 1.1 + 0.5, ry - 2.6 + 0.6, 2.2, 5.2, Col(0x5a4a3a, 0.3))
                        c.RR(rx - 1.1, ry - 2.6, 2.2, 5.2, 0.6, [Col(0xf6f4f0), Col(0xe8e2d4), Col(0xdcd6ca), Col(0xc8d0d8)][Int(hashN(fi + Double(cc) + 9320) * 4) % 4])
                    } }
                } else if hashN(fi + 9330) < 0.5 {
                    for q in 0..<4 { let d2 = fi * 5 + Double(q); c.circ(cx2 + (hashN(d2 + 9340) - 0.5) * lw * 0.6, cy2 + (hashN(d2 + 9350) - 0.5) * lh * 0.6, 1.4, Col(0x6a7a4a, 0.7)) }
                }
            } else if hashN(fi + 9360) < 0.72 && lw > 4 && lh > 4 {
                let rw2 = min(lw * 0.55, 14), rh2 = min(lh * 0.5, 10)
                let roof = [Col(0xe8e8e4), Col(0xb8bcc0), Col(0xc89a6a), Col(0x9a5a3a), Col(0xd8ccb0)][Int(hashN(fi + 9370) * 5) % 5]
                c.R(cx2 - rw2 / 2 + 1, cy2 - rh2 / 2 + 1.2, rw2, rh2, Col(0x3a2a1a, 0.28))
                c.R(cx2 - rw2 / 2, cy2 - rh2 / 2, rw2, rh2, roof)
                c.R(cx2 - rw2 / 2, cy2 - 0.25, rw2, 0.5, roof.shade(0.82))
                if hashN(fi + 9380) < 0.35 { c.circ(cx2 + rw2 / 2 + 2, cy2 - rh2 / 2, 1.6, Col(0x4a6a3a, 0.8)); c.circ(cx2 + rw2 / 2 + 2.6, cy2 - rh2 / 2 + 0.8, 1.6, Col(0x2a1a10, 0.15)) }
            }
        }
        // the places in the game: on their own lot where it's known, otherwise beside the road where they fall
        let spots = AREAS[Area.main.rawValue].spots
        for (i, sp) in spots.enumerated() {
            var mx: Double, my: Double
            if let a = TOWN_ANCHORS[sp.name] { mx = Double(a.1); my = Double(a.2) }
            else {
                let p = tm.point(tm.sOf(sp.x))
                let side = g.townSide(sp.name)
                mx = p.0 + p.3 * 34 * side; my = p.1 - p.2 * 34 * side
            }
            let px = SX(mx), py = SY(my)
            if px < -40 || px > W + 40 || py < -20 || py > H + 20 { continue }
            let known = TOWN_ANCHORS[sp.name] != nil
            c.circ(px, py, known ? 3.2 : 2.2, known ? Col(0xb5281e) : Col(0x6a5a48))
            c.circ(px, py, known ? 1.4 : 0.9, CREAM)
            g.text(niceName(sp.name), px, py - 5.5 - Double(i % 2) * 4.5, 2.4, Col(0x1c1410), bold: true)
            g.hits.append(Hit(id: 400 + i, x: px - 12, y: py - 14, w: 24, h: 22))
        }
        // Tyson Wells, the show grounds south of Main
        if let ty = TOWN_ANCHORS["TYSON WELLS"] {
            let px = SX(Double(ty.1)), py = SY(Double(ty.2))
            for q in 0..<5 { let tx = px - 14 + Double(q) * 6; c.poly(Col(0xf6f4f0), [tx, py, tx + 3, py - 4, tx + 6, py]); c.R(tx, py, 6, 3, Col(0xf6f4f0)) }
            g.text("TYSON WELLS", px, py + 8, 3, Col(0x1c1410), bold: true)
            g.hits.append(Hit(id: 399, x: px - 22, y: py - 10, w: 44, h: 24))
        }
        // labels for the big roads
        let lbl = tm.point(tm.sOf(g.townCenter) - 260)
        g.text("MAIN ST", SX(lbl.0), SY(lbl.1) - 7, 3, Col(0x1c1410), bold: true)
        g.text("I-10", SX(cxm - 300), SY(cym + 330), 3.4, CREAM, bold: true)
        if SX(636) > 0 && SX(636) < W { g.text("CENTRAL · US 95", SX(636) + 6, 30, 2.8, Col(0x1c1410), align: 1, bold: true) }
        // you, or you on your way
        let anim = g.townAnim
        let ugx: Double
        if anim >= 0 { let e = anim * anim * (3 - 2 * anim); ugx = g.townFrom + (g.townTo - g.townFrom) * e } else { ugx = g.area == .main ? g.px : 2470 }
        var up = tm.point(tm.sOf(ugx))
        if g.area == .tyson && anim < 0, let ty = TOWN_ANCHORS["TYSON WELLS"] { up = (Double(ty.1), Double(ty.2), 1, 0) }
        let ux = SX(up.0), uy = SY(up.1)
        if anim >= 0 {
            c.save(); c.translate(ux, uy); c.rotate(atan2(up.3, up.2) + (g.townTo < g.townFrom ? PI : 0))
            c.RR(-5, -2.6, 10, 5.2, 1.4, g.inRig ? Col(0xf4f1ea) : Col(0x3a6ea5)); c.R(2, -2, 1.6, 4, GLASS)
            c.restore()
        } else {
            c.circ(ux, uy, 5 + sin(NOW * 5), GOLD.alpha(0.35)); c.circ(ux, uy, 3, GOLD); c.circ(ux, uy, 1.4, Col(0x1c1410))
            g.text("YOU", ux, uy - 8, 3, Col(0x1c1410), bold: true)
        }
        // the frame: title, slide arrows, close
        c.RR(L, 6, 186, 16, 8, Col(0x1c1410, 0.72))
        g.text("QUARTZSITE FROM ABOVE  ·  tap a place to go", L + 8, 14, 3.6, CREAM, align: 1, bold: true)
        c.RR(L, H - 24, 34, 16, 8, Col(0x1c1410, 0.72)); g.text("◀ WEST", L + 17, H - 16, 3.6, CREAM, bold: true)
        c.RR(R - 34, H - 24, 34, 16, 8, Col(0x1c1410, 0.72)); g.text("EAST ▶", R - 17, H - 16, 3.6, CREAM, bold: true)
        g.hits.append(Hit(id: 380, x: L - 4, y: H - 28, w: 42, h: 24)); g.hits.append(Hit(id: 381, x: R - 38, y: H - 28, w: 42, h: 24))
        c.circ(R - 10, 14, 8, Col(0x1c1410, 0.72)); c.seg(R - 13, 11, R - 7, 17, 1, CREAM); c.seg(R - 7, 11, R - 13, 17, 1, CREAM)
        g.hits.append(Hit(id: 382, x: R - 22, y: 2, w: 24, h: 24))
        g.text("Lot lines: La Paz County parcels", R - 2, H - 30, 2.2, Col(0x1c1410, 0.6), align: 2)
    }

    /// The fast cutscene over the scene: black bars slide in, the place name big, its line under it, then they slide away.
    private func quickCutFrame() {
        g.hits.removeAll(keepingCapacity: true)
        g.hits.append(Hit(id: -3, x: 0, y: 0, w: W, h: H))
        let t = g.quickT, q = g.QUICK
        let a = clampD(min(t * 3, (q - t) * 3), 0, 1)
        let bar = 26 * a
        c.R(0, 0, W, bar, Col(0x000000)); c.R(0, H - bar, W, bar, Col(0x000000))
        let ta = clampD(min((t - 0.25) * 3, (q - t) * 3), 0, 1)
        c.vfill(0, H * 0.62 - 26, W, 52, [(0, Col(0x000000, 0)), (0.5, Col(0x000000, 0.35 * ta)), (1, Col(0x000000, 0))])
        // a gold hairline inside each letterbox bar, a rule that draws itself between the caption and the line under it, a little film grain
        c.R(0, bar, W, 0.6, GOLD.alpha(0.5 * a)); c.R(0, H - bar - 0.6, W, 0.6, GOLD.alpha(0.5 * a))
        c.R(W / 2 - 60 * ta, H * 0.62 + 4.4, 120 * ta, 0.5, GOLD.alpha(0.8 * ta))
        c.poly(GOLD.alpha(ta), [W / 2 - 2, H * 0.62 + 4.6, W / 2, H * 0.62 + 3.2, W / 2 + 2, H * 0.62 + 4.6, W / 2, H * 0.62 + 6])
        for k in 0..<40 {
            let gd = Double(k) + floor(NOW * 12) * 7
            c.R(hashN(gd) * W, bar + hashN(gd + 1) * max(1, H - bar * 2), 0.5, 0.5, Col(0xffffff, 0.06 * a))
        }
        g.text(g.quickCap.uppercased(), W / 2 + (1 - ta) * 20, H * 0.62 - 4, 14, CREAM.alpha(ta), bold: true)
        g.text(g.quickSub, W / 2 - (1 - ta) * 20, H * 0.62 + 10, 5, GOLD.alpha(ta), bold: true)
        g.text("tap to skip", W - g.safeR - 30, 7 + (1 - a) * 0, 4, CREAM.alpha(0.4 * a))
    }

    private func mapOverlay() {
        g.hits.removeAll(keepingCapacity: true)
        g.texts.removeAll(keepingCapacity: true)
        c.R(0, 0, W, H, Col(0x0c0a08, 0.55))
        let x0 = g.safeL + 14, x1 = W - g.safeR - 14, y0 = 8.0, y1 = H - 8
        let paper = Col(0xeadfc4), ink = Col(0x3a2c1e)
        c.RR(x0 + 1.5, y0 + 3, x1 - x0, y1 - y0, 6, Col(0x000000, 0.35))
        c.RR(x0 - 1.2, y0 - 1.2, x1 - x0 + 2.4, y1 - y0 + 2.4, 7, Col(0x8a6a3a))
        c.RR(x0, y0, x1 - x0, y1 - y0, 6, paper)
        c.vfill(x0 + 3, y0 + 3, x1 - x0 - 6, 30, [(0, Col(0xfff8e4, 0.55)), (1, Col(0xfff8e4, 0))])
        g.text("WHERE TO?", x0 + 10, y0 + 10, 8, ink, align: 1, bold: true)
        g.text(dateText(g.day + (g.dayT > 0.66 && g.hour() < 7 ? 1 : 0)) + "  ·  age \(g.age)  ·  season \(g.year)", x0 + 10, y0 + 18.4, 3.6, ink.alpha(0.7), align: 1, bold: true)
        // close
        c.circ(x1 - 11, y0 + 10, 6, ink.alpha(0.12))
        c.seg(x1 - 14, y0 + 7, x1 - 8, y0 + 13, 1, ink); c.seg(x1 - 8, y0 + 7, x1 - 14, y0 + 13, 1, ink)
        g.hits.append(Hit(id: 62, x: x0, y: y0, w: x1 - x0, h: y1 - y0))
        g.hits.append(Hit(id: 61, x: x1 - 22, y: y0, w: 22, h: 22))

        // the sketch map
        let big = g.mapQuad >= 0
        let mx0 = x0 + 10, my0 = y0 + 22, mw = big ? x1 - x0 - 20 : (x1 - x0) * 0.5, mh = y1 - y0 - 58
        c.RR(mx0, my0, mw, mh, 3, Col(0xe2cfa4))
        g.hits.append(Hit(id: 55, x: mx0, y: my0, w: mw, h: mh))
        g.text(big ? "tap a pin to go  ·  tap the map to zoom back out" : "tap a quarter of the map to zoom in", mx0 + mw - 1, my0 - 2.6, 3, ink.alpha(0.55), align: 2)
        if !g.inPast { g.text("Places you know: \(g.knownCount) of \(AREAS.count)", mx0 + 1, my0 - 2.6, 3, ink.alpha(0.7), align: 1, bold: true) }
        var lonA = -114.42, lonB = -114.09, latA = 33.50, latB = 33.77
        if big {
            // one quarter of the country, with some overlap so nothing sits right on the edge
            let lw = (lonB - lonA) * 0.6, lh = (latB - latA) * 0.6
            if g.mapQuad % 2 == 1 { lonA = lonB - lw } else { lonB = lonA + lw }
            if g.mapQuad / 2 == 0 { latA = latB - lh } else { latB = latA + lh }
            let qn = ["NORTHWEST", "NORTHEAST", "SOUTHWEST", "SOUTHEAST"][max(0, min(3, g.mapQuad))]
            g.text(qn, mx0 + 6, my0 + mh - 6, 4.4, ink.alpha(0.6), align: 1, bold: true)
        } else {
            c.seg(mx0 + mw / 2, my0 + 2, mx0 + mw / 2, my0 + mh - 2, 0.4, ink.alpha(0.25))
            c.seg(mx0 + 2, my0 + mh / 2, mx0 + mw - 2, my0 + mh / 2, 0.4, ink.alpha(0.25))
            for q in 0..<4 { g.hits.append(Hit(id: 300 + q, x: mx0 + Double(q % 2) * mw / 2, y: my0 + Double(q / 2) * mh / 2, w: mw / 2, h: mh / 2)) }
        }
        // a hand-drawn desert map: hatched ranges, dry washes, fold creases, a coffee ring, a compass rose and a scale bar
        c.save(); c.clipRect(mx0, my0, mw, mh)
        for q in 0..<9 {
            let hd = Double(q) + (big ? Double(g.mapQuad) * 17 : 0)
            let hx = mx0 + hashN(hd + 6100) * mw, hy = my0 + hashN(hd + 6110) * mh
            let hw = 10 + hashN(hd + 6120) * 12
            c.ell(hx, hy, hw, hw * 0.38, Col(0xc8a878, 0.4))
            for k in 0..<5 {
                let kx = hx - hw * 0.6 + Double(k) * hw * 0.3
                c.seg(kx, hy - hw * 0.16, kx + 2, hy + hw * 0.14, 0.3, Col(0x8a6a44, 0.4))
            }
        }
        for q in 0..<5 {
            let wd = Double(q)
            let wy = my0 + mh * (0.12 + wd * 0.19)
            c.curve(mx0, wy, mx0 + mw * 0.5, wy + (hashN(wd + 6130) - 0.5) * 24, mx0 + mw, wy + (hashN(wd + 6140) - 0.5) * 16, 0.4, Col(0x8ab0c8, 0.4))
        }
        c.R(mx0 + mw / 3, my0, 0.5, mh, Col(0x3a2c1e, 0.07)); c.R(mx0 + mw * 2 / 3, my0, 0.5, mh, Col(0x3a2c1e, 0.07))
        c.R(mx0 + mw / 3 + 0.5, my0, 1.2, mh, Col(0xffffff, 0.12)); c.R(mx0 + mw * 2 / 3 + 0.5, my0, 1.2, mh, Col(0xffffff, 0.12))
        c.ellStroke(mx0 + mw * 0.8, my0 + mh * 0.78, 9, 7.4, 0.9, Col(0x8a5a2a, 0.12))
        c.restore()
        let cpx = mx0 + 10, cpy = my0 + 14
        c.circ(cpx, cpy, 7, Col(0xeadfc4, 0.6)); c.ellStroke(cpx, cpy, 7, 7, 0.4, ink.alpha(0.4))
        c.poly(ink.alpha(0.35), [cpx - 6, cpy, cpx, cpy - 1.2, cpx + 6, cpy, cpx, cpy + 1.2])
        c.poly(Col(0xb5452f), [cpx, cpy - 6, cpx + 1.6, cpy, cpx - 1.6, cpy]); c.poly(ink.alpha(0.6), [cpx, cpy + 6, cpx + 1.6, cpy, cpx - 1.6, cpy])
        c.circ(cpx, cpy, 0.8, paper)
        g.text("N", cpx, cpy - 9.4, 3, ink.alpha(0.7), bold: true)
        let mile = mw / ((lonB - lonA) * 57.6)
        let sbx = mx0 + mw - 6 - mile * 5, sby = my0 + mh - 4.5
        c.R(sbx, sby, mile * 5, 0.5, ink.alpha(0.6)); c.R(sbx, sby - 1.3, 0.5, 1.8, ink.alpha(0.6)); c.R(sbx + mile * 5 - 0.5, sby - 1.3, 0.5, 1.8, ink.alpha(0.6)); c.R(sbx + mile * 2.5, sby - 0.8, 0.4, 1.3, ink.alpha(0.6))
        g.text("5 miles", sbx + mile * 2.5, sby - 3.4, 2.6, ink.alpha(0.6))
        func inside(_ lat: Double, _ lon: Double) -> Bool { return lon >= lonA && lon <= lonB && lat >= latA && lat <= latB }
        func mp(_ lat: Double, _ lon: Double) -> (Double, Double) {
            // places off the sketch sit on its edge, pointing the way
            let x = mx0 + (lon - lonA) / (lonB - lonA) * mw, y = my0 + (latB - lat) / (latB - latA) * mh
            return (clampD(x, mx0 + 6, mx0 + mw - 6), clampD(y, my0 + 6, my0 + mh - 6))
        }
        // the Dome Rock Mountains and the river side
        let dr = mp(33.635, -114.345)
        if !big || inside(33.635, -114.345) { c.ell(dr.0, dr.1, 16, 7, Col(0xb48a62)); c.ell(dr.0 + 6, dr.1 - 2, 9, 5, Col(0xa47a52)) }
        let riverSide = !big || g.mapQuad % 2 == 0
        if riverSide { c.curve(mx0 + 3, my0 + 4, mx0 + 8, my0 + mh * 0.5, mx0 + 2, my0 + mh - 4, 1.6, Col(0x4a86b0)) }
        // I-10 and Highway 95
        let road = Col(0x6a5a4a)
        let i10: [(Double, Double)] = [(33.622, -114.42), (33.648, -114.33), (33.662, -114.25), (33.664, -114.18), (33.655, -114.13)]
        for k in 0..<(i10.count - 1) {
            let a = mp(i10[k].0, i10[k].1), b = mp(i10[k + 1].0, i10[k + 1].1)
            c.seg(a.0, a.1, b.0, b.1, 1.6, road)
        }
        let n95 = mp(33.69, -114.216), s95 = mp(33.57, -114.216)
        c.seg(n95.0, n95.1, s95.0, s95.1, 1.2, road)
        let lab10 = mp(33.652, -114.29), lab95 = mp(33.60 + 0.02, -114.211)
        g.text("I-10", lab10.0, lab10.1 - 5, 3.6, ink.alpha(0.6), bold: true)
        g.text("95", lab95.0 - 4, min(lab95.1 + 13, my0 + mh - 5), 3.6, ink.alpha(0.6), bold: true)
        if riverSide { g.text("to the river", mx0 + 14, my0 + mh - 20, 3.2, Col(0x2a5a80), align: 1) }
        for a in AREAS.indices {
            let d = AREAS[a]
            // places past the edge of the sketch sit on its border, so they belong to the quarter on that side
            if big && !inside(clampD(d.lat, 33.50, 33.77), clampD(d.lon, -114.42, -114.09)) { continue }
            let p = mp(d.lat, d.lon)
            let here = a == g.area.rawValue
            if !g.known(a) {
                // not heard of yet: a dark smudge and a question mark
                c.circ(p.0, p.1, big ? 9 : 5, ink.alpha(0.13))
                c.circ(p.0, p.1, big ? 5 : 3, ink.alpha(0.12))
                c.circ(p.0, p.1, big ? 2 : 1.4, ink.alpha(0.35))
                if big || inside(d.lat, d.lon) { g.text("?", p.0, p.1 - (big ? 4.6 : 3.4), big ? 4.6 : 3.4, ink.alpha(0.4), bold: true) }
                g.hits.append(Hit(id: 70 + a, x: p.0 - 7, y: p.1 - 7, w: 14, h: 14))
                continue
            }
            if !big && !inside(d.lat, d.lon) && !here {
                c.circ(p.0, p.1, 1.6, REDC.alpha(0.6))
                g.hits.append(Hit(id: 70 + a, x: p.0 - 6, y: p.1 - 6, w: 12, h: 12))
                continue
            }
            if here { c.circ(p.0, p.1, 5 + sin(NOW * 4) * 0.8, GOLD.alpha(0.5)) }
            // a quest waiting out there: a paw print for the lost dog, a red X for the old map
            if !g.inPast && g.xv("dogQ\(g.year)") == 1 && g.xv("dogArea") == a { c.circ(p.0 + 5, p.1 - 5, 2.4, Col(0xf4f1ea)); c.circ(p.0 + 5, p.1 - 4.6, 1, Col(0x5a3a1e)); for q in 0..<3 { c.circ(p.0 + 3.6 + Double(q) * 1.4, p.1 - 6.6, 0.45, Col(0x5a3a1e)) } }
            if !g.inPast && g.xv("mapQ\(g.year)") == 1 && g.xv("mapArea") == a { c.seg(p.0 + 3, p.1 - 7, p.0 + 7, p.1 - 3, 0.9, REDC); c.seg(p.0 + 7, p.1 - 7, p.0 + 3, p.1 - 3, 0.9, REDC) }
            // heard of but never been: a soft pulse to draw you out there
            if !here && !g.inPast && g.xv("kinit") == 1 && g.xv("v\(a)") == 0 { c.circ(p.0, p.1, 4 + abs(sin(NOW * 2.4)) * 3, Col(0x3fb06a, 0.35)) }
            c.ell(p.0 + 0.7, p.1 + 2.5, 2.6, 0.9, Col(0x000000, 0.18))
            c.circ(p.0, p.1, 3.1, ink.alpha(0.6))
            c.circ(p.0, p.1, 2.6, here ? GOLD : REDC)
            c.circ(p.0, p.1, 1, CREAM)
            c.circ(p.0 - 0.9, p.1 - 0.9, 0.6, Col(0xffffff, 0.45))
            let off: [(Double, Double, Int)] = [(-4, 9, 2), (4, -5, 1), (-5, 7, 2), (0, -6, 0), (0, 6, 0), (4, 6.5, 1), (5, 1, 1), (-4, 3, 2), (5, 1, 1), (-5, 1, 2), (-5, -6, 2), (-5, 1, 2), (3, 7, 2), (5, 2, 1), (-5, -5, 2), (0, 8, 0), (-5, 1, 2), (5, 1, 1), (-5, 1, 2), (5, -5, 1), (5, 1, 1), (-5, 1, 2), (5, 1, 1), (-5, 1, 2), (5, 1, 1), (5, 1, 1), (5, 1, 1), (5, 1, 1), (-5, 1, 2), (-5, 6, 2), (5, 1, 1), (5, 1, 1), (4, -11, 1)]
            let o = a < off.count ? off[a] : (0.0, -6.0, 0)
            let camp = !g.inPast && a == g.rigArea.rawValue
            // keep every name inside the map: flip it to the other side of its pin, or lift it, when it would run off
            let nm = d.name + (camp ? " (camp)" : "")
            let fs = big ? 4.8 : 3.6
            let tw = Double(nm.count) * fs * 0.52
            var lx = p.0 + o.0, ly = p.1 + o.1, al = o.2
            if al == 1 && lx + tw > mx0 + mw - 2 { al = 2; lx = p.0 - abs(o.0) - 1 }
            if al == 2 && lx - tw < mx0 + 2 { al = 1; lx = p.0 + abs(o.0) + 1 }
            if al == 0 { lx = clampD(lx, mx0 + tw / 2 + 2, mx0 + mw - tw / 2 - 2) }
            if ly > my0 + mh - 3 { ly = p.1 - 6 }
            if ly < my0 + 4 { ly = p.1 + 6 }
            g.text(nm, lx, ly, fs, ink, align: al, bold: true)
            if !here { g.hits.append(Hit(id: 70 + a, x: p.0 - 9, y: p.1 - 9, w: 18, h: 18)) }
        }
        if !g.inPast && (!big || inside(33.618, -114.305)) {
            // Gold Nugget Road: the old mines out past Dome Rock
            let gn = mp(33.618, -114.305)
            c.circ(gn.0, gn.1, big ? 2.4 : 1.8, Col(0xb8862e)); c.circ(gn.0, gn.1, big ? 1 : 0.7, Col(0xfff0a0))
            g.text("Gold Nugget Rd", gn.0 - 3.4, gn.1 + 4.4, big ? 4.2 : 3.2, Col(0x6a4a1e), align: 2, bold: true)
            g.hits.append(Hit(id: 304, x: gn.0 - 48, y: gn.1 - 6, w: 56, h: 16))
        }
        if !g.inPast && (!big || inside(33.607, -114.204)) {
            let mc = mp(33.607, -114.204)
            c.circ(mc.0, mc.1, 1.6, Col(0x6a3a7a))
            g.text(g.foundMagic ? "Magic Circle" : "?", mc.0 + 3, mc.1 + 1, 3.2, Col(0x6a3a7a), align: 1, bold: true)
        }
        if !big {

        // the list of places: tap one to go
        let lx = mx0 + mw + 10, lw = x1 - 10 - lx
        let how: String = g.inRig ? "In your " + RIGS[g.rig.rawValue].name.lowercased() : (g.onToy ? "On your " + TOYS[g.toy].name.lowercased() : "On foot: Camel Express dial-a-ride")
        g.text(how, lx, y0 + 24, 4.4, ink.alpha(0.75), align: 1, bold: true)
        // three columns now that the trips run as far as Yuma and Havasu
        let cols = AREAS.count > 24 ? 3 : 2
        let perCol = (AREAS.count + cols - 1) / cols
        let rowH = (mh - 6) / Double(perCol)
        let cw = (lw - 4 * Double(cols - 1)) / Double(cols)
        let nameF = cols == 3 ? 3.5 : 4.4, subF = cols == 3 ? 2.5 : 3.2
        for a in AREAS.indices {
            let to = Area(rawValue: a) ?? .main
            let ry = my0 + 8 + Double(a % perCol) * rowH
            let cx0 = lx + Double(a / perCol) * (cw + 4)
            let t = g.trip(to)
            let here = to == g.area
            if !g.known(a) {
                // not heard of yet: a blank row
                c.RR(cx0, ry, cw, rowH - 3, 3, ink.alpha(0.12))
                g.text("? ? ?", cx0 + 3, ry + rowH * 0.32, nameF, ink.alpha(0.35), align: 1, bold: true)
                g.text("Not heard of yet", cx0 + 3, ry + rowH * 0.68, subF, ink.alpha(0.4), align: 1)
                g.hits.append(Hit(id: 70 + a, x: cx0, y: ry, w: cw, h: rowH - 3))
                continue
            }
            c.RR(cx0, ry, cw, rowH - 3, 3, here ? GOLD.alpha(0.35) : (t.ok ? Col(0xffffff, 0.45) : ink.alpha(0.08)))
            g.text(AREAS[a].name, cx0 + 3, ry + rowH * 0.32, nameF, ink.alpha(t.ok || here ? 1 : 0.5), align: 1, bold: true)
            var sub: String
            if here { sub = "You're here" }
            else if !g.inPast && a == g.rigArea.rawValue && t.ok { sub = "Your camp · " + coinsText(t.cost) }
            else if t.ok { let m = milesBetween(g.area, to); sub = (m == m.rounded() ? "\(Int(m))" : "\(m)") + " mi · " + coinsText(t.cost) }
            else { sub = t.how }
            g.text(sub, cx0 + 3, ry + rowH * 0.68, subF, here ? ink.alpha(0.7) : (t.ok ? Col(0x2f6a3a) : REDC.shade(0.8)), align: 1)
            if !here { g.hits.append(Hit(id: 70 + a, x: cx0, y: ry, w: cw, h: rowH - 3)) }
        }

        }
        if !g.inPast && !g.inRig {
            c.RR(x1 - 98, y1 - 21, 88, 13, 6.5, GOLD)
            g.text("BACK TO MY CAMP", x1 - 54, y1 - 14.5, 4.2, INK, bold: true)
            g.hits.append(Hit(id: 54, x: x1 - 102, y: y1 - 25, w: 96, h: 21))
        }
        // the calendar
        var now: [String] = []
        for e in EVENTS.indices where g.on(e) && e != EV_PAN { now.append(EVENTS[e].name) }
        var next: [Int] = []
        for e in EVENTS.indices where EVENTS[e].start > g.day && e != EV_PAN { next.append(e) }
        next.sort { EVENTS[$0].start < EVENTS[$1].start }
        let cy = y1 - 28
        let nowLine = g.deep ? "Five million years ago: the Bouse sea fills the low river valley, palms on its shore, and no people anywhere." : g.iceAge ? "The ice age, 13,000 years ago: mammoths, camels and horses, and a few hunters following them." : g.inPast ? "Winter, 1026: no shows, no swap meets. Just the desert, the animals and the river people." : "Happening now: " + (now.isEmpty ? "nothing big this week" : now.joined(separator: ", "))
        g.text(nowLine, x0 + 10, cy, 4.4, ink, align: 1, bold: true, wrap: x1 - x0 - 20)
        if !next.isEmpty && !g.inPast {
            let up = next.prefix(2).map { EVENTS[$0].name + " (" + EVENTS[$0].when + ", " + AREAS[EVENTS[$0].area.rawValue].name + ")" }
            g.text("Coming up: " + up.joined(separator: " · "), x0 + 10, cy + 11, 4, ink.alpha(0.75), align: 1, wrap: x1 - x0 - 130)
        }
        #if DEBUG
        // testing only, never in a released build: skip a week to reach the events
        c.RR(x1 - 66, y0 + 4, 48, 12, 6, REDC.alpha(0.85))
        g.text("TEST: +1 WEEK", x1 - 42, y0 + 10, 3.8, CREAM, bold: true)
        g.hits.append(Hit(id: 64, x: x1 - 68, y: y0 + 2, w: 52, h: 16))
        #endif
        // the ways back in time, side by side, and home again
        #if DEBUG
        let tr = x1 - 70.0
        #else
        let tr = x1 - 22.0
        #endif
        let eras: [(String, Int, Int)] = [("1,000 YEARS", 85, 1), ("13,000 YEARS", 57, 2), ("5 MILLION YEARS", 305, 3)]
        let bw = 46.0
        for (q, e) in eras.enumerated() {
            let bx = tr - Double(3 - q) * (bw + 2.5)
            let on = g.era == e.2
            c.RR(bx, y0 + 4, bw, 12, 6, on ? Col(0x3b5bdb) : [Col(0x8a5a2e), Col(0x4a6a8a), Col(0x2e7a6a)][q])
            g.text(on ? "BACK TO 2026" : e.0, bx + bw / 2, y0 + 10, 3.4, CREAM, bold: true)
            g.hits.append(Hit(id: e.1, x: bx - 1, y: y0 + 2, w: bw + 2, h: 16))
        }
        g.text("GO BACK", tr - 3 * (bw + 2.5) - 3, y0 + 10, 3.6, ink.alpha(0.7), align: 2, bold: true)
        if g.mapMsgT > 0 {
            g.text(g.mapMsg, (x0 + x1) / 2, my0 + mh * 0.5, 6, CREAM.alpha(clampD(g.mapMsgT, 0, 1)), bold: true, plate: true)
        }
    }

    /// Up close at the Rock & Gem Show: six things on the tables, who's selling, and what each should fetch.
    /// Your phone: the page, its followers and what it pays, and today's photo.
    private func phoneOverlay() {
        g.hits.removeAll(keepingCapacity: true)
        g.texts.removeAll(keepingCapacity: true)
        c.R(0, 0, W, H, Col(0x000000, 0.5))
        g.hits.append(Hit(id: -1, x: 0, y: 0, w: W, h: H))
        let pw = 132.0, ph = 176.0, x0 = W / 2 - pw / 2, y0 = (H - ph) / 2
        // the handset: a shadow under it, side buttons, a lit bezel edge, then the screen with its status bar
        c.RR(x0 - 1, y0 + 1, pw + 8, ph + 8, 14, Col(0x000000, 0.4))
        c.RR(x0 - 5.4, y0 + 30, 1.8, 11, 0.9, Col(0x2e2e34)); c.RR(x0 - 5.4, y0 + 45, 1.8, 11, 0.9, Col(0x2e2e34)); c.RR(x0 + pw + 3.6, y0 + 38, 1.8, 18, 0.9, Col(0x2e2e34))
        c.RR(x0 - 4, y0 - 4, pw + 8, ph + 8, 14, Col(0x1a1a1e))
        c.RR(x0 - 3.2, y0 - 3.4, pw + 6.4, 6, 3, Col(0xffffff, 0.08))
        c.RR(x0, y0, pw, ph, 11, Col(0xf2f3f5))
        c.RR(x0 + pw / 2 - 16, y0 + 2, 32, 5, 2.5, Col(0x1a1a1e))
        c.circ(x0 + pw / 2 + 11, y0 + 4.5, 1, Col(0x2a3a5a)); c.circ(x0 + pw / 2 + 10.7, y0 + 4.2, 0.35, Col(0x8ab4f8))
        let phh = Int(g.hour()), pmm = Int((g.hour() - Double(Int(g.hour()))) * 60)
        g.text("\(phh % 12 == 0 ? 12 : phh % 12):\(pmm < 10 ? "0" : "")\(pmm)", x0 + 16, y0 + 5.4, 3, Col(0x1a1a1e), bold: true)
        for q in 0..<4 { c.R(x0 + pw - 32 + Double(q) * 2.2, y0 + 7 - (1 + Double(q) * 0.9), 1.4, 1 + Double(q) * 0.9, Col(0x1a1a1e, q < 3 ? 1 : 0.3)) }
        c.RR(x0 + pw - 20, y0 + 3.4, 9, 4, 1, Col(0x1a1a1e)); c.RR(x0 + pw - 19.3, y0 + 4.1, 6.2, 2.6, 0.6, Col(0x3fb06a)); c.R(x0 + pw - 10.8, y0 + 4.6, 0.8, 1.6, Col(0x1a1a1e))
        // header
        c.R(x0, y0 + 9, pw, 30, Col(0x3b5bdb))
        c.vfill(x0, y0 + 9, pw, 30, [(0, Col(0x4c6ef5)), (1, Col(0x364fc7))])
        c.R(x0, y0 + 38.4, pw, 0.6, Col(0x000000, 0.18))
        c.circ(x0 + 16, y0 + 24, 9, CREAM)
        c.circ(x0 + 16, y0 + 24, 8, Col(0x8ab4f8))
        let k = max(0, min(3, g.look))
        c.dome(x0 + 16, y0 + 32, 6.4, SHIRTS[k])
        c.circ(x0 + 16, y0 + 22.6, 4, SKINS[k])
        c.dome(x0 + 16, y0 + 20.4, 4.2, Col(0x5a3a22))
        g.text(g.page ? (g.life == .nomad ? "Nomad Life in Quartzsite" : "Snowbird Days in Quartzsite") : "Your phone", x0 + 29, y0 + 19, 4.4, CREAM, align: 1, bold: true)
        g.text(g.page ? "\(g.followersText()) followers  ·  \(g.cred) cred" : "\(g.cred) cred  ·  no page yet", x0 + 29, y0 + 27, 3.6, CREAM.alpha(0.85), align: 1)
        if !g.page {
            g.text("Start one at the Computer Corner", x0 + 29, y0 + 34, 3.2, CREAM.alpha(0.8), align: 1)
        } else if g.followers >= 1000 {
            g.text("Monetized  ·  paid \(g.pagePay) coins this morning", x0 + 29, y0 + 34, 3.2, Col(0xb8f0c0), align: 1, bold: true)
        } else {
            c.RR(x0 + 29, y0 + 32.6, 70, 2.6, 1.3, Col(0xffffff, 0.3))
            c.RR(x0 + 29, y0 + 32.6, 70 * Double(g.followers) / 1000, 2.6, 1.3, GOLD)
            g.text("\(1000 - g.followers) to go", x0 + 102, y0 + 34, 3, CREAM, align: 1)
        }
        if g.phoneTab == 2 {
            // the winter log: what you've done and found so far
            g.text("YOUR WINTER SO FAR", x0 + 8, y0 + 46, 4, Col(0x3b5bdb), align: 1, bold: true)
            let rows = g.winterLog()
            let rh = min(9, (ph - 74) / Double(max(1, rows.count)))
            for (i, row) in rows.enumerated() {
                let gy = y0 + 54 + Double(i) * rh
                c.RR(x0 + 5, gy - rh / 2, pw - 10, rh - 0.8, 2, i % 2 == 0 ? Col(0xffffff) : Col(0xf2f2f6))
                g.text(row.0, x0 + 9, gy, min(3.5, rh * 0.42), Col(0x3a3a3e), align: 1)
                g.text(row.1, x0 + pw - 9, gy, min(3.5, rh * 0.42), Col(0x1c1c1e), align: 2, bold: true)
            }
        } else if g.phoneTab == 1 {
            // goals: a checklist for a Quartzsite life
            let gl = g.goals()
            let doneN = gl.filter { $0.1 }.count
            g.text("GOALS  ·  \(doneN) of \(gl.count) done", x0 + 8, y0 + 46, 4, Col(0x3b5bdb), align: 1, bold: true)
            let pbx = x0 + 70, pbw = pw - 78
            c.RR(pbx, y0 + 44.6, pbw, 3, 1.5, Col(0xd8d8dc))
            if doneN > 0 { c.RR(pbx, y0 + 44.6, max(3, pbw * Double(doneN) / Double(max(1, gl.count))), 3, 1.5, Col(0x3fb06a)) }
            for (i, item) in gl.enumerated() {
                let gy = y0 + 54 + Double(i) * 9
                c.RR(x0 + 5, gy - 4, pw - 10, 8, 2.5, item.1 ? Col(0xdff3e4) : Col(0xffffff))
                c.RR(x0 + 8, gy - 3, 6, 6, 1.4, item.1 ? Col(0x3fb06a) : Col(0xd8d8dc))
                if item.1 { c.seg(x0 + 9.4, gy, x0 + 10.6, gy + 1.4, 0.7, CREAM); c.seg(x0 + 10.6, gy + 1.4, x0 + 12.8, gy - 1.6, 0.7, CREAM) }
                g.text(item.0, x0 + 18, gy, 3.6, item.1 ? Col(0x8a8a8e) : Col(0x1c1c1e), align: 1, bold: !item.1)
            }
        } else {
        // the weather: today, tonight, tomorrow
        let td = g.temps(g.weather, g.day), tm = g.temps(g.tomorrow, g.day + 1)
        c.RR(x0 + 6, y0 + 42, pw - 12, 12, 3, Col(0xfff4d8))
        weatherIcon(x0 + 13, y0 + 48, g.weather)
        g.text(g.weatherName(g.weather) + " \(td.0)°  ·  tonight \(td.1)°", x0 + 20, y0 + 48, 3.4, Col(0x5a3a1e), align: 1, bold: true)
        weatherIcon(x0 + pw - 40, y0 + 48, g.tomorrow)
        g.text("Tmrw \(tm.0)°", x0 + pw - 33, y0 + 48, 3.2, Col(0x5a3a1e), align: 1)
        if !g.page {
            g.text("No page yet. Start one at the Computer Corner on Main Street to post photos, grow followers and get paid.", x0 + pw / 2, y0 + 90, 3.8, Col(0x5a5a5e), wrap: pw - 20)
        } else {
        // today's photo
        let subj = g.photoSubject()
        let can = !g.seen.contains(26)
        let py = y0 + 57
        c.RR(x0 + 6, py, pw - 12, 18, 4, can ? Col(0x3b5bdb, 0.12) : Col(0x000000, 0.05))
        c.RR(x0 + 9, py + 3, 16, 12, 2, Col(0x8ab4f8))
        c.circ(x0 + 17, py + 9, 3.4, Col(0x2a2a2e)); c.circ(x0 + 17, py + 9, 2, Col(0x5a7ab4))
        g.text(can ? "Post today's photo" : "Posted today's photo", x0 + 30, py + 6.5, 4, can ? Col(0x3b5bdb) : Col(0x6a6a6e), align: 1, bold: true)
        g.text(can ? "a photo " + subj.0 + "  ·  about +\(subj.1 * (g.upgrades.contains(UP_STARLINK) ? 2 : 1) + g.cred / 4)" : "Come back tomorrow", x0 + 30, py + 13, 3, Col(0x6a6a6e), align: 1)
        if can { g.hits.append(Hit(id: 68, x: x0 + 6, y: py, w: pw - 12, h: 18)) }
        // the feed
        var fy = y0 + 80
        if g.posts.isEmpty { g.text("No posts yet. Landmarks, events and finds make good ones.", x0 + pw / 2, fy + 10, 3.4, Col(0x6a6a6e), wrap: pw - 16) }
        for p in g.posts.prefix(3) {
            c.RR(x0 + 6, fy + 0.8, pw - 12, 24, 4, Col(0x000000, 0.08))
            c.RR(x0 + 6, fy, pw - 12, 24, 4, Col(0xffffff))
            c.circ(x0 + 13, fy + 7, 3.6, Col(0x8ab4f8))
            c.dome(x0 + 13, fy + 10.4, 2.7, SHIRTS[k]); c.circ(x0 + 13, fy + 6.4, 1.7, SKINS[k]); c.dome(x0 + 13, fy + 5.6, 1.8, Col(0x5a3a22))
            g.text(dateText(p.day), x0 + 20, fy + 6, 3, Col(0x8a8a8e), align: 1)
            g.text(p.text.prefix(1).uppercased() + p.text.dropFirst(), x0 + 20, fy + 12.5, 3.8, Col(0x1c1c1e), align: 1, bold: true)
            g.text("♥ \(p.likes)   ·   \(p.comments) comments", x0 + 20, fy + 19, 3.2, Col(0xd9412e), align: 1)
            fy += 27
        }
        }
        }
        // tabs
        let tabs = ["Page", "Goals", "Log"]
        for (t, name) in tabs.enumerated() {
            let tx = x0 + 10 + Double(t) * (pw - 20) / 3, tw = (pw - 20) / 3 - 4
            c.RR(tx, y0 + ph - 13, tw, 10, 5, g.phoneTab == t ? Col(0x3b5bdb) : Col(0xd8d8dc))
            g.text(name, tx + tw / 2, y0 + ph - 8, 3.8, g.phoneTab == t ? CREAM : Col(0x3a3a3e), bold: true)
            g.hits.append(Hit(id: 72 + t, x: tx, y: y0 + ph - 16, w: tw, h: 15))
        }
        c.RR(x0 + pw / 2 - 14, y0 + ph - 2.4, 28, 1.1, 0.55, Col(0x1a1a1e, 0.45))
        c.poly(Col(0xffffff, 0.05), [x0 + pw * 0.62, y0 + 9, x0 + pw, y0 + 9, x0 + pw, y0 + ph * 0.5])
        g.text("tap outside to close", W / 2, y0 + ph + 1.6, 3.2, CREAM.alpha(0.7))
    }

    /// Inside a converted school bus: wood ceiling, a wood stove, a bed under the back windows, plants, string lights.
    private func tourOverlay() {
        g.hits.removeAll(keepingCapacity: true)
        g.texts.removeAll(keepingCapacity: true)
        c.R(0, 0, W, H, Col(0x0c0a08, 0.72))
        g.hits.append(Hit(id: -1, x: 0, y: 0, w: W, h: H))
        let wood = [Col(0xc89a62), Col(0x9a6a44), Col(0xd8b484)][g.tourBus]
        let paint = [Col(0x5a8a7a), Col(0xd9c9a8), Col(0x3a5a8a)][g.tourBus]
        // a school bus is narrow and low inside, so draw it big: 34 feet of home, cut away along its length
        let RW = 112.0, RH = 25.0
        let availW = W - g.safeL - g.safeR - 16
        let S = min(availW / RW, (H - 34) / (RH + 9))
        let ox = (W - RW * S) / 2, oy = H / 2 + (RH * 0.5 + 1) * S
        c.save()
        c.translate(ox, oy)
        c.scale(S, S)
        // the shell: steel below the windows, the curved roof lined in tongue-and-groove
        c.RR(-2, -RH - 2.4, RW + 4, RH + 9, 4, paint)
        c.RR(0, -RH, RW, RH, 2.4, Col(0xe8dcc4))
        c.RR(0, -RH, RW, 4.4, 2.4, wood)
        var k = 0.0
        while k < RW { c.R(k, -RH + 0.6, 0.15, 3.6, wood.shade(0.8)); k += 1.6 }
        c.R(0, -RH + 4.2, RW, 0.5, wood.shade(0.7))
        // wheel wells boxed in, and the floor
        c.R(0, 0, RW, 5, wood.shade(0.72))
        k = 0
        while k < RW { c.R(k, 0, 0.15, 5, wood.shade(0.55)); k += 4.2 }
        for q in 0..<12 { c.R(hashN(Double(q) + 9670) * RW, 0.6 + hashN(Double(q) + 9671) * 3.8, 2.2, 0.12, wood.shade(0.6)) }
        // the row of bus windows with the desert outside, curtains tied back
        for q in 0..<9 {
            let wx = 14 + Double(q) * 9.4
            c.RR(wx, -RH + 6, 7.6, 7, 0.5, Col(0x2a2a2e))
            c.vfill(wx + 0.5, -RH + 6.5, 6.6, 6, [(0, Col(0x8ac0e8)), (0.62, Col(0xe8c89a)), (0.63, Col(0xb88a62)), (1, Col(0xc89a6a))])
            c.R(wx + 0.5, -RH + 9.4, 6.6, 0.3, Col(0x2a2a2e))
            if q % 3 == 1 { c.R(wx + 4, -RH + 9.8, 0.5, 2, Col(0x4a7a3e)); c.R(wx + 3.4, -RH + 10.4, 0.5, 0.8, Col(0x4a7a3e)) }
            let cur = [Col(0xd9772e), Col(0x8a4aa8), Col(0xf2c14e)][g.tourBus]
            c.poly(cur, [wx - 0.4, -RH + 5.6, wx + 1.6, -RH + 5.6, wx + 0.4, -RH + 13.2, wx - 0.4, -RH + 13.2])
            c.poly(cur.shade(0.86), [wx + 8, -RH + 5.6, wx + 6, -RH + 5.6, wx + 7.2, -RH + 13.2, wx + 8, -RH + 13.2])
        }
        c.R(13, -RH + 5.3, 86, 0.4, Col(0x6a4a2e))
        // string lights swagged along the ceiling
        for q in 0..<30 {
            let t = Double(q) / 29
            c.circ(4 + t * (RW - 8), -RH + 4.9 + abs(sin(t * PI * 5)) * 0.8, 0.35, [Col(0xffd68a), Col(0xff8a6a), Col(0x8ad0ff)][q % 3])
        }
        // the bed across the back, on a platform with drawers, piled with quilts and pillows
        c.R(1.4, -9.4, 23, 9.4, wood.shade(0.9))
        for q in 0..<3 { c.RR(2.4 + Double(q) * 7.4, -7.4, 6.4, 6, 0.4, wood.shade(1.05)); c.circ(5.6 + Double(q) * 7.4, -4.4, 0.4, Col(0x3a2a1e)) }
        c.RR(1.4, -12.4, 23, 3.2, 1, Col(0xe8dcc4))
        let quilt = [Col(0xd9412e), Col(0xf2c14e), Col(0x3a6ea5), Col(0x3f8f6a)]
        for q in 0..<8 { c.R(8 + Double(q) * 2, -12.6, 2, 1.8, quilt[(q + g.tourBus) % 4]); c.R(8 + Double(q) * 2, -10.8, 2, 1.6, quilt[(q + g.tourBus + 2) % 4]) }
        c.RR(2, -14.4, 5, 2.4, 1, Col(0xf4f0e4)); c.RR(3.4, -15.4, 4.4, 2.2, 1, Col(0xb8d0e0))
        c.R(1.4, -19, 9, 0.5, wood); for q in 0..<8 { c.R(2 + Double(q) * 1, -19 - 2.2 - hashN(Double(q) + 9680), 0.8, 2.2 + hashN(Double(q) + 9680), quilt[q % 4].shade(0.85)) }
        // a guitar on the wall, a dreamcatcher, a hanging plant
        c.ell(28.4, -6.4, 1.8, 2.4, Col(0xb8742e)); c.circ(28.4, -6.6, 0.6, Col(0x2a1a14)); c.R(28.1, -13, 0.6, 5, Col(0x5a3a22))
        c.seg(34, -RH + 4.6, 34, -RH + 8, 0.12, Col(0x8a7a5a)); c.RR(32.8, -RH + 8, 2.4, 1.8, 0.5, Col(0xc85a3a))
        for q in 0..<5 { c.curve(34, -RH + 8.4, 33 + Double(q) * 0.7, -RH + 11, 32 + Double(q) * 1, -RH + 12.6 + sin(Double(q)) * 0.6, 0.3, Col(0x4f9a5a)) }
        // the wood stove on a tiled hearth, its pipe through the roof, kindling beside it
        let stx = 40.0
        c.R(stx - 4.4, -0.8, 8.8, 0.8, Col(0x8a8078)); c.R(stx - 4.4, -10, 0.5, 9.4, Col(0x9a9088))
        c.RR(stx - 2.8, -7, 5.6, 6, 0.5, Col(0x26262a)); c.R(stx - 2.4, -1.2, 0.6, 1.2, Col(0x26262a)); c.R(stx + 1.8, -1.2, 0.6, 1.2, Col(0x26262a))
        c.RR(stx - 1.8, -5.6, 3.6, 2.8, 0.3, Col(0xff8a2e, 0.6 + 0.3 * sin(NOW * 7)))
        c.R(stx - 0.6, -RH + 4, 1.2, RH - 11, Col(0x3a3a3e)); c.glow(stx, -4, 9, Col(0xffa040, 0.3), Col(0xffa040, 0))
        for q in 0..<4 { c.seg(stx + 4.6, -0.4 - Double(q) * 0.5, stx + 8, -0.4 - Double(q) * 0.5, 0.45, Col(0x8a6238)) }
        c.ell(stx + 1.4, -7.6, 1.2, 0.5, Col(0x3a6ea5)); c.curve(stx + 2.4, -7.6, stx + 3.4, -8.4, stx + 3, -9, 0.2, Col(0x3a6ea5))
        // the galley: butcher block, a bar sink, a two-burner stove, jars on a shelf, pans hanging, a small fridge
        c.R(50, -9.6, 26, 9.6, wood.shade(0.85)); c.R(49.6, -10.4, 26.8, 0.9, wood.shade(1.15))
        for q in 0..<4 { c.RR(51 + Double(q) * 6.3, -8.4, 5.4, 7.4, 0.3, wood.shade(0.98)); c.R(53.4 + Double(q) * 6.3, -7.4, 0.8, 0.3, Col(0x3a2a1e)) }
        c.RR(54, -10.6, 5, 0.6, 0.3, Col(0xb8bcc0)); c.curve(56.4, -10.6, 56.4, -13.2, 58, -12.2, 0.3, Col(0xb8bcc0))
        c.R(63, -10.9, 7, 0.6, Col(0x26262a)); c.circ(64.8, -11, 0.9, Col(0x4a4a4e)); c.circ(68.2, -11, 0.9, Col(0x4a4a4e)); c.RR(67, -12.6, 2.6, 1.6, 0.5, Col(0xc8281e))
        c.R(50, -15.6, 20, 0.5, wood); for q in 0..<8 { c.RR(50.8 + Double(q) * 2.4, -17.8, 1.6, 2.2, 0.3, [Col(0xe0c890), Col(0x9a5a3a), Col(0x7a9a5a), Col(0xe8e0d0)][q % 4]); c.R(50.8 + Double(q) * 2.4, -18.2, 1.6, 0.5, Col(0x8a8a88)) }
        for q in 0..<3 { c.seg(72 + Double(q) * 1.8, -15.4, 72 + Double(q) * 1.8, -14, 0.12, Col(0x3a3a3e)); c.circ(72 + Double(q) * 1.8, -12.8, 0.9 + Double(q) * 0.15, Col(0x3a3a3e)) }
        c.RR(77, -12.4, 5.6, 12.4, 0.5, Col(0xe4e4e0)); c.R(77, -7.4, 5.6, 0.2, Col(0xa8a8a4)); c.R(81.6, -11, 0.4, 2.4, Col(0x8a8a88))
        c.RR(77.6, -11.6, 1.8, 1.4, 0.2, Col(0xf2c14e)); c.RR(79.8, -10.4, 1.4, 1.8, 0.2, Col(0xd9412e))
        // the dinette: two benches and a fold-down table, a map spread out, a mug
        c.RR(84.4, -8, 3.6, 8, 0.6, paint.shade(0.8)); c.RR(84.4, -13, 1.2, 5.4, 0.5, paint.shade(0.8))
        c.RR(96, -8, 3.6, 8, 0.6, paint.shade(0.8)); c.RR(98.4, -13, 1.2, 5.4, 0.5, paint.shade(0.8))
        c.R(88.6, -8.6, 6.8, 0.7, wood.shade(1.1)); c.R(91.7, -8, 0.6, 8, Col(0x5a5a5a))
        c.poly(Col(0xf0e8d0), [89.2, -8.7, 93, -8.9, 93.4, -8.6, 89.4, -8.5]); c.RR(94, -9.9, 1, 1.3, 0.2, Col(0x3a6ea5))
        // the driver's seat and wheel up front, the big windshield
        c.poly(Col(0x8ac0e8, 0.85), [103, -RH + 5, RW - 1, -RH + 7, RW - 1, -11, 103, -11])
        c.poly(Col(0xe8c89a, 0.9), [103, -14, RW - 1, -14, RW - 1, -11, 103, -11])
        c.R(102.4, -RH + 4.6, 0.7, RH - 15.4, Col(0x2a2a2e))
        c.RR(102.6, -9, 3.4, 9, 0.8, Col(0x3a3a3e)); c.RR(102.6, -15.4, 1.3, 7, 0.6, Col(0x3a3a3e))
        c.seg(107.4, -8.4, 109.4, -4, 0.5, Col(0x26262a)); c.ellStroke(107, -9.4, 1, 2.6, 0.5, Col(0x26262a))
        c.R(108.6, -10.8, 2.8, 6, Col(0x4a4a4e)); c.circ(110, -9.4, 0.5, Col(0xffd68a))
        // a rug, a dog asleep on it, boots by the door
        c.ell(60, 2.6, 14, 1.4, Col(0xb5452f, 0.85)); c.ell(60, 2.6, 10, 0.9, Col(0xf2c14e, 0.6))
        c.ell(64, 1.6, 3.6, 1.5, Col(0x8a6a44)); c.circ(67.2, 1.4, 1.2, Col(0x8a6a44)); c.poly(Col(0x6a4e30), [66.6, 0.4, 67.2, -0.5, 67.6, 0.5])
        c.curve(60.6, 1.8, 59, 1.2 + sin(NOW * 3) * 0.3, 58.4, 2.2, 0.5, Col(0x8a6a44))
        c.RR(99.6, 2.2, 1.6, 2.2, 0.3, Col(0x5a3a22)); c.RR(101.4, 2.4, 1.6, 2, 0.3, Col(0x5a3a22))
        // sun slanting in through the windows with dust turning in it, a cat asleep on the quilt, the kettle on the stove steaming
        for q in 0..<9 where q % 2 == 0 {
            let lwx = 14 + Double(q) * 9.4
            c.poly(Col(0xfff0c0, 0.1), [lwx + 0.5, -RH + 12.5, lwx + 7.1, -RH + 12.5, lwx + 13, 0, lwx + 5, 0])
        }
        for q in 0..<24 {
            let md = Double(q)
            c.circ(10 + hashN(md + 9685) * 96 + sin(NOW * 0.4 + md) * 1.2, -RH + 8 + hashN(md + 9686) * 15 + sin(NOW * 0.3 + md * 2), 0.12 + hashN(md + 9687) * 0.1, Col(0xfff0c0, 0.25 + 0.3 * abs(sin(NOW * 0.9 + md))))
        }
        let catC = Col(0x3a3a3e)
        c.ell(16, -13.4, 2.4, 1 + sin(NOW * 1.2) * 0.06, catC); c.circ(18.1, -13.8, 0.9, catC)
        c.poly(catC, [17.5, -14.5, 17.8, -15.3, 18.1, -14.6]); c.poly(catC, [18.2, -14.6, 18.6, -15.3, 18.8, -14.4])
        c.curve(13.8, -13.2, 12.8, -12.6, 13.6, -12.2, 0.4, catC)
        for k in 0..<3 {
            let st = (NOW * 0.6 + Double(k) / 3).truncatingRemainder(dividingBy: 1)
            c.circ(41.4 + sin(st * 5) * 0.6, -8.6 - st * 5, 0.4 + st * 0.9, Col(0xffffff, (1 - st) * 0.35))
        }
        // the owners, glad to show it off
        person(47, 3.4, 300 + g.tourBus * 7, 1, 0, false)
        person(86.5, 3.6, 311 + g.tourBus * 5, -1, 0, false)
        c.restore()
        let owners = ["The Okafors' 1998 Thomas, converted in their driveway over two summers", "Dusty's 2004 Blue Bird: 40 feet, a wood stove and 1,200 watts of solar", "Tess's short bus: three dogs, one bed, zero regrets"]
        let cy = oy - (RH + 5.4) * S
        g.text(owners[g.tourBus], W / 2, max(7, cy), 4.4, CREAM, bold: true, plate: true)
        g.text("tap anywhere to step back outside", W / 2, min(H - 5, oy + 8.6 * S), 3.4, CREAM.alpha(0.7))
    }

    /// Inside the Gold Eye, cut away side on: daylight at the portal, then four levels of old workings going down,
    /// each more broken than the last. Caved backs, rubble slopes, sagging and snapped timbers, rotten planks over a
    /// winze, ladders with rungs gone and a rope down the last raise. Your lantern is the only light.
    private func mineOverlay() {
        g.hits.removeAll(keepingCapacity: true)
        g.texts.removeAll(keepingCapacity: true)
        g.hits.append(Hit(id: -1, x: 0, y: 0, w: W, h: H))
        let S = g.MINE_S, cx0 = g.mineCamX, cy0 = g.mineCamY
        let rooms = g.MINE_ROOMS
        func isOpen(_ u: Double, _ v: Double) -> Bool {
            for r in rooms where u > r[0] && u < r[2] && v > r[1] && v < r[3] { return true }
            return false
        }
        func floorAt(_ u: Double, _ v0: Double) -> Double {
            var best = v0 + 400
            for (k, f) in g.MINE_FLOORS.enumerated() where u >= f[0] && u <= f[2] && !(k == g.MINE_CRUMBLE && g.mineBroke) {
                let fy = f[1] + (f[3] - f[1]) * (u - f[0]) / max(0.001, f[2] - f[0])
                if fy >= v0 - 1 && fy < best { best = fy }
            }
            return best
        }
        let rockC: [Col] = [Col(0x5a4636), Col(0x4e3c2e), Col(0x645040), Col(0x4a3a2c), Col(0x56443a), Col(0x5e4a38)]
        c.R(0, 0, W, H, Col(0x2e241c))
        c.save()
        let shake = g.mineShake > 0 ? sin(NOW * 70) * g.mineShake * 1.6 : 0
        c.translate(shake, 0)
        c.scale(S, S)
        c.translate(-cx0, -cy0)
        let u0 = cx0 - 12, u1 = cx0 + W / S + 12, v0 = cy0 - 12, v1 = cy0 + H / S + 12
        // the rock: wavy bands of strata, cracks, and stones set in it
        var bk = floor(v0 / 16)
        while bk * 16 < v1 {
            let yy = bk * 16
            var pts: [Double] = []
            var u = floor(u0 / 20) * 20
            while u <= u1 + 20 { pts.append(u); pts.append(yy + 3 * sin(u / 60 + bk)); u += 20 }
            u = floor((u1 + 20) / 20) * 20
            while u >= floor(u0 / 20) * 20 { pts.append(u); pts.append(yy + 19 + 3 * sin(u / 60 + bk + 1)); u -= 20 }
            c.poly(rockC[Int(abs(bk)) % 6], pts)
            bk += 1
        }
        var sn = floor(u0 / 11)
        while sn * 11 < u1 {
            for row in 0..<3 {
                let d = sn * 3.7 + Double(row) * 131
                let sv = v0 + hashN(d + 1) * (v1 - v0)
                c.ell(sn * 11 + hashN(d) * 9, sv, 1 + hashN(d + 2) * 2.6, 0.8 + hashN(d + 3) * 1.4, Col(0x2a2018, 0.45))
                if hashN(d + 4) < 0.25 { c.seg(sn * 11, sv, sn * 11 + 6 + hashN(d + 5) * 8, sv + 3 + hashN(d + 6) * 5, 0.4, Col(0x1e1610, 0.6)) }
            }
            sn += 1
        }
        // outside: sky over the hillside, the ground at the portal, a saguaro
        if u0 < 40 && v0 < 0 {
            c.save()
            c.vfill(-200, -420, 260, 420, [(0, Col(0x8fbfe0)), (1, Col(0xf2dcb0))])
            c.restore()
            c.poly(Col(0xbfdcec), [-200, -420, 640, -420, 640, -260, 360, -196, 120, -122, 10, -64, -30, -48, -30, 0, -200, 0])
            c.vfill(-200, -160, 172, 160, [(0, Col(0xa8cce4)), (1, Col(0xf4dcae))])
            c.R(-200, 0, 170, 90, Col(0xc8a070))
            c.R(-200, 0, 170, 2, Col(0xe0c08a))
            saguaro(-112, 0, 30, 3, SAG, true); creosote(-70, 0, 4); creosote(-150, 0, 7)
            c.glow(-20, -24, 80, Col(0xffe8b0, 0.3), Col(0xffe8b0, 0))
        }
        // the workings, hacked out of the rock
        let hole = Col(0x1c1510)
        for r in rooms where r[2] > u0 && r[0] < u1 && r[3] > v0 && r[1] < v1 { c.R(r[0], r[1], r[2] - r[0], r[3] - r[1], hole) }
        // ragged edges: slabs of rock hanging from every back and biting into the walls, where they meet solid rock
        for (ri, r) in rooms.enumerated() where r[2] > u0 && r[0] < u1 && r[3] > v0 && r[1] < v1 {
            var u = r[0]
            while u < r[2] - 2 {
                let d = Double(ri) * 1000 + u
                let w = 4 + hashN(d + 1) * 7
                if !isOpen(u + w * 0.5, r[1] - 2) {
                    c.poly(rockC[Int(hashN(d + 2) * 6) % 6].shade(0.85), [u, r[1] - 0.5, min(r[2], u + w), r[1] - 0.5, u + w * (0.3 + hashN(d + 3) * 0.4), r[1] + 1.5 + hashN(d) * 5.5])
                }
                u += w * 0.8
            }
            var v = r[1]
            while v < r[3] - 2 {
                let d = Double(ri) * 1000 + v * 3.1 + 500
                let h = 4 + hashN(d + 1) * 6
                if !isOpen(r[0] - 2, v + h * 0.5) { c.poly(rockC[Int(hashN(d + 2) * 6) % 6].shade(0.82), [r[0] - 0.5, v, r[0] - 0.5, min(r[3], v + h), r[0] + 1 + hashN(d) * 4, v + h * 0.5]) }
                if !isOpen(r[2] + 2, v + h * 0.5) { c.poly(rockC[Int(hashN(d + 3) * 6) % 6].shade(0.82), [r[2] + 0.5, v, r[2] + 0.5, min(r[3], v + h), r[2] - 1 - hashN(d + 4) * 4, v + h * 0.5]) }
                v += h * 0.8
            }
        }
        // rubble: the cave-in slopes and the mound across the drift
        let rub = Col(0x5e4a3a)
        c.poly(rub, [470, 60, 540, 95, 470, 95]); c.poly(rub, [300, 200, 340, 230, 300, 230]); c.poly(rub, [148, 0.5, 170, -7, 192, 0.5])
        c.poly(rub.shade(0.85), [300, 158, 318, 166, 330, 200, 300, 200])
        // every floor: a bed of gravel and broken rock, boulders here and there
        for (k, f) in g.MINE_FLOORS.enumerated() where k != g.MINE_CRUMBLE && k != 10 && f[2] > u0 && f[0] < u1 && f[0] >= -30 {
            c.poly(Col(0x6a5644), [f[0], f[1], f[2], f[3], f[2], f[3] + 3, f[0], f[1] + 3])
            var u = f[0]
            while u < f[2] {
                let d = u * 1.7 + Double(k) * 77
                let fy = f[1] + (f[3] - f[1]) * (u - f[0]) / max(0.001, f[2] - f[0])
                c.ell(u, fy - 0.4, 0.8 + hashN(d) * 1.6, 0.6 + hashN(d + 1) * 1, rockC[Int(hashN(d + 2) * 6) % 6].shade(1.15))
                if hashN(d + 3) < 0.07 { c.poly(rockC[Int(hashN(d + 4) * 6) % 6].shade(1.08), [u - 4, fy, u - 2, fy - 4 - hashN(d + 5) * 3, u + 2, fy - 5 - hashN(d + 6) * 2, u + 4, fy]) }
                u += 2.6
            }
        }
        // rails: the drift and the second level, ties rotted, the rail bent down into the cave-in hole
        let tie = Col(0x4a3420), rail = Col(0x7a7a7e)
        for (r0, r1, ry) in [(0.0, 300.0, 0.0), (330.0, 410.0, 0.0), (495.0, 712.0, 150.0)] where r1 > u0 && r0 < u1 {
            var tu = r0
            while tu < r1 { if hashN(tu + ry) > 0.12 { c.R(tu, ry - 2.2, 4.4, 2.2, tie) }; tu += 7 }
            c.R(r0, ry - 3, r1 - r0, 0.8, rail)
        }
        c.seg(300, -2.6, 309, 10, 0.8, rail); c.seg(330, -2.6, 323, 14, 0.8, rail)
        for k in 0..<4 { let d = Double(k); c.seg(300 + d * 1.2, 0, 302 + d * 2, 5 + d * 3, 1.4, tie) }
        // timber sets: some square, some sagging, some snapped and down
        let tw = Col(0x8a6238)
        for ri in [0, 3, 4, 7, 10] {
            let r = rooms[ri]
            var tu = r[0] + 34
            while tu < r[2] - 16 {
                if tu > u0 - 20 && tu < u1 + 20 && !(ri == 0 && tu > 290 && tu < 340) {
                    let fy = floorAt(tu, r[1] + 10), fy2 = floorAt(tu + 26, r[1] + 10)
                    let st = hashN(tu * 1.3 + Double(ri))
                    if fy < r[3] + 2 && fy2 < r[3] + 2 {
                        if st < 0.55 {
                            c.R(tu, r[1], 3, fy - r[1], tw); c.R(tu + 26, r[1], 3, fy2 - r[1], tw.shade(0.9))
                            c.R(tu - 3, r[1], 35, 3.4, tw.shade(1.08)); c.R(tu + 0.6, r[1], 0.6, fy - r[1], Col(0xffffff, 0.07))
                        } else if st < 0.8 {
                            c.R(tu, r[1] + 2, 3, fy - r[1] - 2, tw); c.R(tu + 26, r[1] + 2, 3, fy2 - r[1] - 2, tw.shade(0.9))
                            c.poly(tw.shade(1.05), [tu - 3, r[1] + 1, tu + 32, r[1] + 1, tu + 32, r[1] + 4, tu + 14, r[1] + 8, tu - 3, r[1] + 4])
                            c.seg(tu + 13, r[1] + 7, tu + 15, r[1] + 3, 0.4, Col(0x3a2414))
                        } else {
                            // snapped: one leg kicked out, the cap down at an angle, splinters
                            c.R(tu, r[1], 3, fy - r[1], tw)
                            c.seg(tu + 28, fy, tu + 16, r[1] + 12, 3, tw.shade(0.85))
                            c.seg(tu + 1, r[1] + 2, tu + 34, fy - 1, 3, tw.shade(1.05))
                            for q in 0..<3 { let d = Double(q); c.seg(tu + 16 + d, r[1] + 12, tu + 13 + d * 2, r[1] + 8 - d, 0.5, tw.shade(1.2)) }
                        }
                    }
                }
                tu += 44
            }
        }
        // a lone fallen timber across the drift, and a pile of rock from the back above it
        c.seg(228, -44, 262, -1, 3.4, tw.shade(0.95)); c.seg(229, -43, 262, -2, 0.5, Col(0xffffff, 0.06))
        // the collapse hole in the drift floor: splintered boards hanging into it
        c.seg(300, 0, 305, 9, 1.6, tw); c.seg(330, 0, 326, 11, 1.6, tw.shade(0.9))
        // the timber ledge where somebody left a lantern
        c.R(646, 68.6, 48, 2.6, tw.shade(1.1)); c.R(650, 71, 2.4, 24, tw.shade(0.9)); c.R(688, 71, 2.4, 24, tw.shade(0.9))
        c.seg(652, 80, 670, 71, 1, tw)
        // the rotten planks over the winze
        if !g.mineBroke {
            let sag = g.mineCrumbleT * 6
            for q in 0..<5 {
                let px = 600 + Double(q) * 8.2
                let dy = sin(Double(q) / 4 * PI) * sag
                c.R(px, 94 + dy, 7.4, 2.4, Col(0x7a5a38).shade(0.9 + hashN(Double(q) + 3) * 0.2))
                c.seg(px + 1, 95 + dy, px + 6, 95.6 + dy, 0.3, Col(0x3a2414))
            }
        } else {
            c.seg(600, 95, 604, 108, 2.2, Col(0x7a5a38)); c.seg(640, 95, 637, 112, 2.2, Col(0x6a4a2a))
            for q in 0..<4 { let d = Double(q); c.R(604 + d * 7, 148, 6, 1.6, Col(0x6a4a2a)) }
        }
        // ladders, some rungs gone, and the rope down the last raise
        for L in g.MINE_LADDERS where L[0] > u0 - 10 && L[0] < u1 + 10 {
            if L[3] == 0 {
                c.R(L[0] - 4.6, L[1] - 6, 1.2, L[2] - L[1] + 6, tw.shade(1.05)); c.R(L[0] + 3.4, L[1] - 6, 1.2, L[2] - L[1] + 6, tw.shade(0.95))
                var ry = L[1] - 3
                while ry < L[2] - 2 {
                    if hashN(ry + L[0]) > 0.2 { c.R(L[0] - 4, ry, 8, 1, tw.shade(1.15)) } else { c.seg(L[0] - 4, ry, L[0] - 1, ry + 2.4, 0.8, tw.shade(1.15)) }
                    ry += 6
                }
            } else {
                c.R(L[0] - 10, L[1] - 6, 20, 3, tw)
                let sw = sin(NOW * 1.3) * 1.4
                c.curve(L[0], L[1] - 4, L[0] + sw, (L[1] + L[2]) / 2, L[0] + sw * 0.4, L[2] - 2, 1.1, Col(0xb89a6a))
                var ky = L[1] + 8
                while ky < L[2] - 4 { let t = (ky - L[1]) / (L[2] - L[1]); c.circ(L[0] + sw * (1 - abs(t - 0.5) * 2) * 0.8, ky, 1.1, Col(0x9a7a4a)); ky += 14 }
            }
        }
        // 0: the quartz vein the miners followed, white in the back wall
        let f0 = g.MINE_FINDS[0]
        let vein: [Double] = [f0[0] - 10, -46, f0[0] - 3, -32, f0[0] - 7, -20, f0[0] + 1, -8, f0[0] + 3, 0]
        for k in stride(from: 0, to: vein.count - 2, by: 2) { c.seg(vein[k], vein[k + 1], vein[k + 2], vein[k + 3], 2.6, Col(0xe8e0d0, 0.8)) }
        if !g.mineGot.contains(0) { for k in 0..<3 { if sin(NOW * 4 + Double(k) * 2) > 0.5 { c.circ(f0[0] - 4 + Double(k) * 2, -30 + Double(k) * 9, 0.9, Col(0xffffff)) } } }
        // 1: the lantern on its ledge
        let f1 = g.MINE_FINDS[1]
        if !g.mineGot.contains(1) {
            c.RR(f1[0] - 3, f1[1] - 9, 6, 8, 1.4, Col(0x8a6a3a)); c.R(f1[0] - 1.6, f1[1] - 11, 3.2, 2, Col(0x6a5a3a))
            c.circ(f1[0], f1[1] - 5, 1.4, Col(0xffd080, 0.5 + 0.3 * sin(NOW * 5)))
        }
        // 2: the ore cart, off the rails at one end
        let f2 = g.MINE_FINDS[2], ox = f2[0], oy = f2[1]
        c.save(); c.translate(ox, oy); c.rotate(-0.08)
        c.poly(Col(0x5a3a28), [-12, -16, 12, -16, 9, -5, -9, -5]); c.R(-12, -16.6, 24, 1.4, Col(0x6a4a34))
        c.ell(0, -16, 9, 2.4, Col(0x6a5a4a)); for k in 0..<5 { c.circ(-7 + Double(k) * 3.4, -17.4, 1.4, Col(0x7a6a5a)) }
        c.circ(-6, -3.6, 2.6, Col(0x2a2622)); c.circ(6, -3.6, 2.6, Col(0x2a2622))
        c.restore()
        if !g.mineGot.contains(2) && g.detector && sin(NOW * 6) > 0.6 { c.circ(ox + 2, oy - 18, 0.9, GOLD) }
        // 3: the bottom of the stope, bats hanging in the high back over the cave-in
        for k in 0..<7 {
            let bx = 318 + Double(k) * 8, sw = sin(NOW * 2 + Double(k)) * 0.6
            c.ell(bx + sw, 161.6, 1.3, 2.6, Col(0x0c0806)); c.poly(Col(0x0c0806), [bx - 2.4 + sw, 160, bx + sw, 163, bx + 2.4 + sw, 160])
        }
        for k in 0..<9 { let d = Double(k) + 77; c.poly(rub.shade(0.8 + hashN(d) * 0.4), [302 + hashN(d) * 34, 230 - hashN(d + 1) * 26, 306 + hashN(d) * 34, 226 - hashN(d + 1) * 26, 311 + hashN(d) * 34, 230 - hashN(d + 1) * 26]) }
        // water dripping from the back of the first level, and its puddle
        let dp = (NOW * 0.8).truncatingRemainder(dividingBy: 1)
        c.circ(252, 15 + dp * 44, 0.6, Col(0xbfe0f0, 0.7)); c.ell(252, 59.4, 6, 0.8, Col(0x5a7a8a, 0.5))
        // grit sifting down from a crack now and then
        for k in 0..<3 {
            let gx = [180.0, 520.0, 380.0][k], gy0 = [-46.0, 104.0, 184.0][k]
            let t = (NOW * 0.6 + Double(k) * 0.37).truncatingRemainder(dividingBy: 1)
            for q in 0..<3 { c.circ(gx + Double(q) * 1.2, gy0 + t * 30 + Double(q) * 4, 0.35, Col(0xb8a080, 0.6 * (1 - t))) }
        }
        // you, with your lantern
        let pu = g.mineX, pv = g.mineY
        c.glow(pu + 6 * g.mineFace, pv - 16, 70, Col(0xffb050, 0.24 + 0.03 * sin(NOW * 9)), Col(0xffb050, 0))
        // a few bats disturbed by the light, flickering off down the drift
        for k in 0..<3 {
            let bd = Double(k)
            let bu = pu + sin(NOW * (0.9 + bd * 0.3) + bd * 2) * 60, bv = pv - 30 + sin(NOW * (1.7 + bd * 0.4) + bd) * 10
            if isOpen(bu, bv) {
                let fl = sin(NOW * 20 + bd * 3) * 1.5
                c.poly(Col(0x0e0a08, 0.9), [bu - 3, bv - fl, bu - 1.3, bv + 0.5, bu, bv - 0.3, bu + 1.3, bv + 0.5, bu + 3, bv - fl, bu, bv + 1])
            }
        }
        // the air in the lantern light: dust hanging in the workings, and quartz glinting in the rock as you pass
        let cell0 = floor(pu / 120)
        for cq in -1...1 {
            let cellN = cell0 + Double(cq)
            for k in 0..<16 {
                let md = cellN * 17.3 + Double(k)
                let mu = cellN * 120 + hashN(md + 8400) * 120 + sin(NOW * 0.4 + md) * 4
                let mv = hashN(md + 8410) * 330 - 60 + sin(NOW * 0.3 + md * 2) * 3
                if abs(mv - pv + 14) < 70 && isOpen(mu, mv) { c.circ(mu, mv, 0.3 + hashN(md + 8420) * 0.3, Col(0xffe0a8, 0.18 + 0.2 * abs(sin(NOW * 0.9 + md)))) }
            }
        }
        var qn = floor((pu - 100) / 9)
        while qn * 9 < pu + 100 {
            let qd = qn * 5.3
            let qu = qn * 9 + hashN(qd + 8430) * 8, qv = hashN(qd + 8440) * 330 - 60
            if hashN(qd + 8450) < 0.5 && abs(qv - pv + 14) < 60 && !isOpen(qu, qv) {
                let tw = max(0, sin(NOW * 2.2 + qd))
                c.circ(qu, qv, 0.5, Col(0xfff8e0, 0.25 + 0.6 * tw))
                if tw > 0.8 { c.R(qu - 1.4, qv - 0.12, 2.8, 0.25, Col(0xfff8e0, 0.6)); c.R(qu - 0.12, qv - 1.4, 0.25, 2.8, Col(0xfff8e0, 0.6)) }
            }
            qn += 1
        }
        c.save(); c.translate(pu, pv)
        let moving = g.mineClimb ? g.mineGoal != nil : (g.mineGround && abs(g.mineVX) > 6)
        person(0, 0, g.look, g.mineClimb ? 1 : g.mineFace, g.mineWalkPh, moving)
        c.seg(3 * g.mineFace, -12, 7 * g.mineFace, -15, 0.8, Col(0x6a5a4a))
        c.RR(5.6 * g.mineFace - 1.7, -15, 3.4, 5, 1, Col(0xffd080))
        // the lantern itself: a wire bail, a dark cap and base, the bright mantle inside
        c.arcStroke(5.6 * g.mineFace, -15, 1.5, PI, PI * 2, 0.3, Col(0x3a3a3e))
        c.R(5.6 * g.mineFace - 1.9, -15.4, 3.8, 0.9, Col(0x3a3a3e)); c.R(5.6 * g.mineFace - 1.9, -10.6, 3.8, 0.9, Col(0x3a3a3e))
        c.RR(5.6 * g.mineFace - 0.8, -14, 1.6, 3, 0.7, Col(0xfffbe6))
        c.restore()
        c.restore()
        // the dark: the lantern only reaches so far, and it closes in the deeper you go
        let psx = (pu - cx0) * S + shake, psy = (pv - 12 - cy0) * S
        let deep = clampD((max(0, pu) + max(0, pv) * 2.2) / 420, 0, 1)
        c.lamp(psx, psy, 30 + 24 * (1 - deep), 170 + 60 * (1 - deep), Col(0x000000, 0.42 + 0.44 * deep), W, H)
        // what you can read: how deep you are, what you found, and the way out
        c.RR(g.safeL + 8, 6, 160, 20, 10, Col(0x000000, 0.6))
        g.text("GOLD EYE MINE  ·  \(pv < 2 ? "\(Int(max(0, pu) * 0.5)) ft in" : "\(Int(pv * 0.6)) ft down")", g.safeL + 16, 16, 5, GOLD, align: 1, bold: true)
        let r = W - g.safeR - 10
        c.RR(r - 50, 6, 50, 20, 10, Col(0x3a2a20))
        g.text("EXIT", r - 25, 16, 5.2, CREAM, bold: true)
        g.hits.append(Hit(id: 360, x: r - 56, y: 0, w: 62, h: 32))
        if !g.mineText.isEmpty { g.text(g.mineText, W / 2, 40, 4.6, CREAM, bold: true, wrap: W * 0.66, plate: true) }
        if g.mineMax < 2 && pu < 70 { g.text("Real abandoned mines kill people. Stay out of them. This one's only a game.", W / 2, 62, 3.6, CREAM.alpha(0.8), plate: true) }
        // where you're headed, and the one extra button in here: JUMP
        if let goal = g.mineGoal {
            let (tx, ty) = goal
            let sx = (tx - cx0) * S, sy = (ty - cy0) * S
            c.ellStroke(sx, sy, 5 + sin(NOW * 6), 5 + sin(NOW * 6), 0.9, GOLD.alpha(0.6))
        }
        pad(full: true)
        let jx = W - g.safeR - 34, jy = H - 26
        c.circ(jx, jy, 15, Col(0xffffff, g.mineGround ? 0.14 : 0.3))
        c.arcStroke(jx, jy, 15, 0, PI * 2, 1, Col(0xffffff, 0.45))
        g.text("JUMP", jx, jy, 4.6, CREAM.alpha(0.85), bold: true)
    }

    /// The community board up close: cork, pushpins, flyers with tear-off tabs.
    private func boardOverlay() {
        g.hits.removeAll(keepingCapacity: true)
        g.texts.removeAll(keepingCapacity: true)
        c.R(0, 0, W, H, Col(0x0c0a08, 0.6))
        g.hits.append(Hit(id: -1, x: 0, y: 0, w: W, h: H))
        let w = min(330.0, W - g.safeL - g.safeR - 20), h = 164.0
        let x0 = (W - w) / 2, y0 = (H - h) / 2
        c.poly(Col(0x5a3a22), [x0 - 18, y0 - 6, x0 + w / 2, y0 - 22, x0 + w + 18, y0 - 6])
        c.poly(Col(0x7a5232), [x0 - 18, y0 - 6, x0 + w / 2, y0 - 22, x0 + w / 2, y0 - 18, x0 - 12, y0 - 6])
        c.R(x0 - 7, y0 - 7, w + 14, h + 14, Col(0x6a4a2e))
        for q in 0..<6 { c.R(x0 - 7, y0 - 7 + Double(q) * (h + 14) / 6, w + 14, 0.5, Col(0x3a2412, 0.35)) }
        c.vfill(x0, y0, w, h, [(0, Col(0xc49462)), (1, Col(0xa87a4a))])
        for k in 0..<520 { let d = Double(k) + 300; c.circ(x0 + hashN(d) * w, y0 + hashN(d + 1) * h, 0.35 + hashN(d + 2) * 0.5, Col(hashN(d + 3) < 0.5 ? 0x8a6238 : 0xd8a878, 0.55)) }
        let job = JOBS[g.day % JOBS.count]
        let ev = g.nextEvent()
        let sale = ["SOLAR PANEL 100W, barely used", "Quiet 2200W generator, runs great", "Bike rack, fits two bikes", "Kayak, 10 ft, with paddle", "Cast iron dutch oven"][g.day % 5]
        var notes: [(String, String, Col)] = []
        notes.append((g.seen.contains(23) ? "HELP WANTED (taken)" : "HELP WANTED", job.0 + ". Pays \(job.1). Today only.", Col(0xfff2a8)))
        notes.append(("COMING UP", ev.map { $0.name + ", " + $0.when } ?? "Season's winding down. See you next winter!", Col(0xf4f1ea)))
        notes.append(("LOST DOG", "Little brown dog, answers to Biscuit. Last seen at La Posa South. Reward!", Col(0xffd0c8)))
        notes.append(("FOR SALE", sale + ". Ask at the board.", Col(0xd8f0ff)))
        notes.append(("SUNDAY POTLUCK", "Town Park, noon. Bring a dish and your own chair.", Col(0xd8f8d0)))
        if g.business > 0 {
            notes.append(("YOUR AD", BIZ[g.business - 1].name + (g.adDays > 0 ? ". Up \(g.adDays) more days." : ". Ad's down. Post a new one."), Col(0xffe0a8)))
        } else {
            notes.append(("QUARTZSITE CAMPFIRE", "Guide, map and classifieds for the season. qcampfire.com", Col(0xf8e8ff)))
        }
        // old staples, torn corners and tape left from notes long gone
        for k in 0..<26 {
            let d2 = Double(k) + 9500
            let sx = x0 + 4 + hashN(d2) * (w - 8), sy = y0 + 4 + hashN(d2 + 1) * (h - 8)
            let t = hashN(d2 + 2)
            if t < 0.45 { c.R(sx, sy, 3, 0.6, Col(0xb8b8b4)) }
            else if t < 0.75 { c.poly(Col(0xf4f0e4, 0.85), [sx, sy, sx + 5 + hashN(d2 + 3) * 6, sy + 1, sx + 2, sy + 4 + hashN(d2 + 4) * 4]) }
            else { c.R(sx, sy, 7, 2.4, Col(0xf0e8c8, 0.45)) }
        }
        // where each note sits: loose, overlapping, different sizes
        let layout: [(Double, Double, Double, Double)] = [(0.02, 0.04, 0.34, 0.5), (0.36, 0.02, 0.3, 0.42), (0.68, 0.05, 0.3, 0.5), (0.04, 0.55, 0.3, 0.42), (0.37, 0.47, 0.32, 0.5), (0.7, 0.58, 0.28, 0.38)]
        let paperKind = [0, 1, 3, 2, 4, 1]
        for (k, n) in notes.enumerated() where k < layout.count {
            let L2 = layout[k]
            let nx = x0 + L2.0 * w, ny = y0 + L2.1 * h, nw = L2.2 * w, nh = L2.3 * h
            let tilt = (hashN(Double(k) * 3.1 + Double(g.day) * 0.07) - 0.5) * 0.07
            let paper: Col
            switch paperKind[k] {
            case 0: paper = Col(0xfdf8e6)
            case 1: paper = Col(0xf8f6f0)
            case 2: paper = Col(0xffe9a8)
            case 3: paper = Col(0xf6f2ea)
            default: paper = n.2.shade(1.02)
            }
            c.save(); c.translate(nx + nw / 2, ny + nh / 2); c.rotate(tilt)
            let hx = -nw / 2, hy = -nh / 2
            c.R(hx + 1.6, hy + 2, nw, nh, Col(0x000000, 0.22))
            c.R(hx, hy, nw, nh, paper)
            // a curled bottom corner
            c.poly(paper.shade(0.86), [hx + nw - 7, hy + nh, hx + nw, hy + nh - 7, hx + nw, hy + nh])
            switch paperKind[k] {
            case 0:
                // a printed flyer: a bold header band and a border
                c.R(hx, hy, nw, 10, Col(0xc8402e)); c.R(hx + 2, hy + 12, nw - 4, 0.5, Col(0x2a1e14, 0.4))
            case 1:
                // notebook paper: blue lines, a red margin, holes down the side
                for q in 0..<Int(nh / 4.4) { c.R(hx, hy + 8 + Double(q) * 4.4, nw, 0.35, Col(0x7aa8d8, 0.55)) }
                c.R(hx + 6, hy, 0.5, nh, Col(0xd85a5a, 0.6))
                for q in 0..<3 { c.circ(hx + 2.6, hy + nh * (0.2 + Double(q) * 0.3), 1, Col(0xb88a58)) }
            case 2:
                // a sticky note, a bit of fold at the top
                c.R(hx, hy, nw, 3, paper.shade(0.95))
            case 3:
                // with a photo of the dog clipped on
                let px = hx + nw - 20, py = hy + 4
                c.R(px, py, 17, 14, Col(0xffffff)); c.R(px + 1.2, py + 1.2, 14.6, 10.4, Col(0x9ab88a))
                c.ell(px + 8.5, py + 8.6, 4.4, 2.6, Col(0x8a5a32)); c.circ(px + 12.4, py + 6.4, 2, Col(0x8a5a32)); c.poly(Col(0x5a3a1e), [px + 11.4, py + 4.8, px + 12.4, py + 3, px + 13, py + 5])
            default:
                c.R(hx + 3, hy + 3, nw - 6, nh - 6, Col(0x000000, 0))
                c.RR(hx + 2, hy + 2, nw - 4, nh - 4, 1, Col(0x000000, 0)); c.R(hx, hy, nw, 1.2, n.2.shade(0.8))
            }
            // tear-off phone tabs along the bottom of the for-sale and lost-dog notes, a couple already taken
            if k == 2 || k == 3 {
                let tn = 7, tw = (nw - 4) / Double(tn)
                for t in 0..<tn {
                    if hashN(Double(t) + Double(k) * 9 + Double(g.day % 7)) < 0.28 { continue }
                    c.R(hx + 2 + Double(t) * tw, hy + nh, tw - 0.6, 9, paper.shade(0.97))
                    for q in 0..<4 { c.R(hx + 2 + Double(t) * tw + tw / 2 - 0.3, hy + nh + 1.4 + Double(q) * 1.8, 0.6, 1.2, Col(0x2a2a3a, 0.6)) }
                }
            }
            // pinned with a push pin, or stapled, or taped at the corners
            switch k % 3 {
            case 0:
                let pc = [Col(0xd9412e), Col(0x3a6ea5), Col(0xf2c14e), Col(0x3f8f6a)][k % 4]
                c.circ(0.6, hy + 4.6, 2.2, Col(0x000000, 0.25)); c.circ(0, hy + 4, 2.2, pc); c.circ(-0.6, hy + 3.4, 0.7, Col(0xffffff, 0.6))
            case 1:
                c.R(hx + 3, hy + 2, 4, 0.7, Col(0x9a9a96)); c.R(hx + nw - 7, hy + 2, 4, 0.7, Col(0x9a9a96))
            default:
                c.R(hx - 2, hy - 1.4, 8, 3.6, Col(0xf4ecc8, 0.55)); c.R(hx + nw - 6, hy - 1.4, 8, 3.6, Col(0xf4ecc8, 0.55))
            }
            c.restore()
            let ink2 = paperKind[k] == 1 ? Col(0x1e3a7a) : Col(0x2a1e14)
            g.text(n.0, nx + nw / 2 - (paperKind[k] == 3 ? 10 : 0), ny + (paperKind[k] == 0 ? 5.4 : 9), paperKind[k] == 0 ? 4.6 : 4.8, paperKind[k] == 0 ? CREAM : ink2, bold: true)
            g.text(n.1, nx + nw / 2 - (paperKind[k] == 3 ? 10 : 0), ny + nh * 0.58, 3.9, ink2.alpha(0.9), wrap: nw - (paperKind[k] == 3 ? 30 : 10))
        }
        // a few business cards tucked along the frame
        for q in 0..<2 {
            let bx = q == 0 ? x0 + 4 : x0 + w - 26, by = y0 + h - 14
            c.R(bx + 1, by + 1, 22, 12, Col(0x000000, 0.2))
            c.R(bx, by, 22, 12, [Col(0xffffff), Col(0xf0e4c8), Col(0xd8e8f0)][q])
            c.R(bx + 2, by + 3, 14, 1.2, Col(0x2a4a7a, 0.7)); c.R(bx + 2, by + 6, 18, 0.6, Col(0x2a2a2a, 0.5)); c.R(bx + 2, by + 8, 12, 0.6, Col(0x2a2a2a, 0.5))
        }
        g.text("tap anywhere to step back", W / 2, y0 + h + 9, 3.4, CREAM.alpha(0.7))
    }

    /// A tiny weather glyph for the phone.
    private func weatherIcon(_ x: Double, _ y: Double, _ w: Int) {
        switch w {
        case 0:
            c.circ(x, y, 2.6, Col(0xf2b02e))
            for k in 0..<8 { let a = Double(k) * PI / 4 + NOW * 0.3; c.seg(x + cos(a) * 3.4, y + sin(a) * 3.4, x + cos(a) * (k % 2 == 0 ? 4.8 : 4.2), y + sin(a) * (k % 2 == 0 ? 4.8 : 4.2), 0.5, Col(0xf2b02e)) }
            // a hot core and a highlight, the rays turning slowly
            c.circ(x, y, 1.8, Col(0xffd860)); c.circ(x - 0.8, y - 0.8, 0.6, Col(0xffffff, 0.7))
        case 1:
            // gusts that curl over at the end, and grit carried along
            for k in 0..<3 {
                let ex = x + 3 - Double(k), gy = y - 2 + Double(k) * 2
                c.seg(x - 4, gy, ex, gy, 0.7, Col(0x8a8a8e)); c.arcStroke(ex, gy - 1, 1, -PI / 2, PI / 2, 0.7, Col(0x8a8a8e))
            }
            for k in 0..<3 { c.circ(x - 3 + (NOW * 4 + Double(k) * 2.6).truncatingRemainder(dividingBy: 8), y + 3.4 - Double(k) * 0.4, 0.35, Col(0xc8a070)) }
        case 2:
            // the sun behind a cloud that is lit on top and grey underneath
            c.circ(x + 3.2, y - 2.8, 1.7, Col(0xf2b02e))
            c.circ(x - 1.4, y, 2.2, Col(0xa8acb4)); c.circ(x + 1.6, y - 0.6, 2.6, Col(0xa8acb4)); c.R(x - 3.6, y, 7.6, 2.2, Col(0xa8acb4))
            c.circ(x + 1.2, y - 1.3, 1.6, Col(0xdcdfe6)); c.circ(x - 1.6, y - 0.6, 1.2, Col(0xdcdfe6)); c.R(x - 3.6, y + 1.7, 7.6, 0.5, Col(0x7a7e88))
        default:
            c.circ(x - 1.4, y - 1, 2.2, Col(0x8a8e98)); c.circ(x + 1.6, y - 1.6, 2.6, Col(0x8a8e98)); c.R(x - 3.6, y - 1, 7.6, 2, Col(0x8a8e98))
            c.circ(x + 1.2, y - 2.2, 1.5, Col(0xaeb2bc)); c.R(x - 3.6, y + 0.5, 7.6, 0.5, Col(0x5a5e68))
            // the rain itself coming down
            for k in 0..<3 {
                let fall = (NOW * 2 + Double(k) * 0.33).truncatingRemainder(dividingBy: 1)
                c.seg(x - 2 + Double(k) * 2 - fall * 1, y + 1.6 + fall * 2, x - 2.6 + Double(k) * 2 - fall * 1, y + 2.8 + fall * 2, 0.5, Col(0x3a6ea5, 1 - fall * 0.6))
            }
        }
    }

    private func browseOverlay() {
        g.hits.removeAll(keepingCapacity: true)
        g.texts.removeAll(keepingCapacity: true)
        c.R(0, 0, W, H, Col(0x0c0a08, 0.55))
        let x0 = g.safeL + 14, x1 = W - g.safeR - 14, y0 = 8.0, y1 = H - 8
        let ink = Col(0x2a1e14)
        c.RR(x0, y0, x1 - x0, y1 - y0, 6, Col(0x3a2c3a))
        c.vfill(x0, y0 + 20, x1 - x0, y1 - y0 - 20, [(0, Col(0x6a4e36)), (1, Col(0x4a3424))])
        for q in 0..<Int((y1 - y0) / 3) { c.R(x0 + 2, y0 + 20 + Double(q) * 3, x1 - x0 - 4, 0.5, Col(0x000000, 0.06)) }
        // the canopy edge: alternating stripes with scalloped valance
        let stripeW = 14.0
        var sx2 = x0
        var sk = 0
        c.save(); c.clipRect(x0, y0, x1 - x0, 24)
        while sx2 < x1 {
            let col = sk % 2 == 0 ? Col(0xf4f0e8) : (g.shop == 1 ? Col(0x2a6a8a) : Col(0xc8402e))
            c.R(sx2, y0, stripeW, 18, col)
            c.arcFill(sx2 + stripeW / 2, y0 + 18, stripeW / 2, 0, PI, col)
            sx2 += stripeW; sk += 1
        }
        c.restore()
        g.hits.append(Hit(id: 88, x: x0, y: y0, w: x1 - x0, h: y1 - y0))
        c.RR(x0 + 6, y0 + 3, 190, 14, 7, Col(0x1c1410, 0.82))
        g.text(g.shop == 1 ? "GEM WORLD" : "ON THE TABLES", x0 + 12, y0 + 10, 8, GOLD, align: 1, bold: true)
        g.text("\(Int(g.money)) coins  ·  pack \(g.rocks)/\(g.packCap)", x0 + 98, y0 + 10, 5.4, CREAM.alpha(0.85), align: 1, bold: true)
        c.circ(x1 - 11, y0 + 10, 7, Col(0x1c1410, 0.85))
        c.seg(x1 - 14, y0 + 7, x1 - 8, y0 + 13, 1.2, CREAM); c.seg(x1 - 8, y0 + 7, x1 - 14, y0 + 13, 1.2, CREAM)
        g.hits.append(Hit(id: 89, x: x1 - 22, y: y0, w: 22, h: 22))
        let cols = 3.0
        let cw = (x1 - x0 - 20 - 8 * (cols - 1)) / cols
        let ch = (y1 - y0 - 34 - 8) / 2
        let stones: [Col] = [Col(0x9a5ad0), Col(0xe2742e), Col(0xf0f0f4), Col(0xb48a5a), Col(0x8a5a3a), Col(0x2fa7a0), Col(0x3fb0a8), Col(0xd8b8a0), Col(0xc85a3a), Col(0xe8e0f0)]
        for (k, w) in g.wares.enumerated() {
            let cx = x0 + 10 + Double(k % 3) * (cw + 8), cy = y0 + 24 + Double(k / 3) * (ch + 8)
            c.RR(cx + 1, cy + 1.6, cw, ch, 4, Col(0x000000, 0.25))
            c.RR(cx, cy, cw, ch, 4, w.sold ? Col(0xffffff, 0.08) : Col(0xeadfc4))
            if !w.sold { c.ell(cx + 16, cy + ch * 0.5 + 3, 14, 10, Col(0x1e2a4a, 0.9)); c.ellStroke(cx + 16, cy + ch * 0.5 + 3, 14, 10, 0.6, Col(0xf2c14e, 0.6)) }
            // the stone itself
            let n = WARE_NAMES.firstIndex(of: w.name) ?? 0
            c.ell(cx + 16, cy + ch * 0.5 + 6, 11, 3, Col(0x000000, 0.18))
            if w.name.hasPrefix("Flat") {
                // a shallow tray full of small stones
                c.RR(cx + 3, cy + ch * 0.5 - 4, 26, 13, 1.5, Col(0x8a6238).shade(w.sold ? 0.5 : 1))
                c.R(cx + 4.5, cy + ch * 0.5 - 2.5, 23, 10, Col(0xb8925e).shade(w.sold ? 0.5 : 1))
                for q in 0..<12 { gem(cx + 7 + Double(q % 4) * 5.6, cy + ch * 0.5 + 0.5 + Double(q / 4) * 3.2, 1.6, stones[(q * 3 + k) % stones.count].shade(w.sold ? 0.5 : 1)) }
            } else {
                specimen(n, cx + 16, cy + ch * 0.5 + 6, 7, stones[n].shade(w.sold ? 0.5 : 1))
            }
            g.text(w.name, cx + 32, cy + 10, 4.8, w.sold ? CREAM.alpha(0.5) : ink, align: 1, bold: true, wrap: cw - 36)
            if w.sold {
                g.text("Yours", cx + 32, cy + ch - 8, 5, GOLD, align: 1, bold: true)
            } else {
                coin(cx + 35, cy + ch - 12, 3.2)
                g.text("\(w.price)", cx + 41, cy + ch - 12, 6.4, Double(w.price) > g.money ? REDC : Col(0x2f6a3a), align: 1, bold: true)
                g.text("sells for about \(w.lo)–\(w.hi) coins", cx + 32, cy + ch - 5, 3.4, ink.alpha(0.65), align: 1)
                g.hits.append(Hit(id: 90 + k, x: cx, y: cy, w: cw, h: ch))
                if !w.haggled {
                    c.RR(cx + cw - 30, cy + ch - 19, 27, 10, 5, Col(0x2a1e14, 0.85))
                    g.text("Haggle", cx + cw - 16.5, cy + ch - 14, 3.8, GOLD, bold: true)
                    g.hits.append(Hit(id: 100 + k, x: cx + cw - 36, y: cy + ch - 24, w: 36, h: 18))
                } else {
                    g.text("haggled", cx + cw - 16.5, cy + ch - 14, 3.4, ink.alpha(0.45))
                }
            }
        }
        if g.mapMsgT > 0 { g.text(g.mapMsg, x1 - 120, y0 + 10, 4.6, CREAM.alpha(clampD(g.mapMsgT, 0, 1)), bold: true, plate: true) }
    }

    private func card(_ title: String, _ body: String) -> (Double, Double, Double, Double) {
        g.hits.removeAll(keepingCapacity: true)
        g.texts.removeAll(keepingCapacity: true)
        c.R(0, 0, W, H, Col(0x0c0a08, 0.6))
        let w = min(260.0, W - g.safeL - g.safeR - 40), h = 120.0
        let x0 = (W - w) / 2, y0 = (H - h) / 2
        // a paper card: a drop shadow, a leather-brown edge, light falling from the top, a rule with a gold diamond under the title
        c.RR(x0 + 1.5, y0 + 3.5, w, h, 8, Col(0x000000, 0.35))
        c.RR(x0 - 1.2, y0 - 1.2, w + 2.4, h + 2.4, 9, Col(0x8a6a3a))
        c.RR(x0, y0, w, h, 8, Col(0xeadfc4))
        c.vfill(x0 + 3, y0 + 3, w - 6, h * 0.5, [(0, Col(0xfff8e4, 0.55)), (1, Col(0xfff8e4, 0))])
        c.R(x0 + 16, y0 + 28.4, w - 32, 0.5, Col(0x3a2c1e, 0.22))
        c.poly(Col(0xc89a3a), [W / 2 - 2.6, y0 + 28.6, W / 2, y0 + 26.6, W / 2 + 2.6, y0 + 28.6, W / 2, y0 + 30.6])
        // fibres in the paper stock, and a small gold bracket in each corner
        for q in 0..<36 {
            let pd = Double(q) + w * 0.37
            c.R(x0 + 6 + hashN(pd) * (w - 14), y0 + 6 + hashN(pd + 1) * (h - 12), 1.2 + hashN(pd + 2) * 1.6, 0.2, Col(0x8a6a3a, 0.1))
        }
        let corners: [(Double, Double, Double, Double)] = [(x0 + 6, y0 + 6, 1, 1), (x0 + w - 6, y0 + 6, -1, 1), (x0 + 6, y0 + h - 6, 1, -1), (x0 + w - 6, y0 + h - 6, -1, -1)]
        for cn in corners {
            c.R(min(cn.0, cn.0 + cn.2 * 7), cn.1 - 0.2, 7, 0.4, Col(0xc89a3a, 0.7)); c.R(cn.0 - 0.2, min(cn.1, cn.1 + cn.3 * 7), 0.4, 7, Col(0xc89a3a, 0.7))
            c.circ(cn.0, cn.1, 0.8, Col(0xc89a3a))
        }
        g.text(title, W / 2, y0 + 18, 10, Col(0x3a2c1e), bold: true)
        g.text(body, W / 2, y0 + 48, 5, Col(0x3a2c1e).alpha(0.85), wrap: w - 30)
        return (x0, y0, w, h)
    }
    /// A choice card: a short story and a row of real buttons.
    private func choiceOverlay() {
        guard let ch = g.choice else { return }
        g.texts.removeAll(keepingCapacity: true)
        let w = min(300.0, W - 30), h = 84.0
        let x0 = (W - w) / 2, y0 = max(6, GY - h - 16)
        c.R(0, 0, W, H, Col(0x0c0a08, 0.35))
        c.RR(x0, y0 + 2, w, h, 9, Col(0x000000, 0.25))
        c.RR(x0, y0, w, h, 9, Col(0xeadfc4))
        c.R(x0 + 12, y0 + 16, w - 24, 0.6, Col(0x8a5a3a, 0.4))
        g.text(ch.title, x0 + w / 2, y0 + 9, 6, Col(0x3a1e14), bold: true)
        g.text(ch.body, x0 + w / 2, y0 + 30, 4, INK.alpha(0.85), wrap: w - 24)
        let n = Double(ch.options.count)
        let bw = (w - 20 - (n - 1) * 6) / n
        for (k, opt) in ch.options.enumerated() { button(910 + k, opt, x0 + 10 + Double(k) * (bw + 6), y0 + h - 25, bw, true) }
    }
    /// The timing card: a bar with a green zone and a gold sweet spot, a swinging needle, a big TAP button.
    private func skillOverlay() {
        guard let s = g.skill else { return }
        // the card owns the screen: no place labels showing through
        g.texts.removeAll(keepingCapacity: true)
        let w = min(270.0, W - 40), h = 78.0
        let x0 = (W - w) / 2, y0 = max(8, GY - h - 18)
        c.R(0, 0, W, H, Col(0x0c0a08, 0.3))
        c.RR(x0, y0 + 2, w, h, 9, Col(0x000000, 0.25))
        c.RR(x0, y0, w, h, 9, Col(0xeadfc4))
        g.text(s.title, x0 + w / 2, y0 + 10, 6.4, Col(0x3a1e14), bold: true)
        g.text(s.tip, x0 + w / 2, y0 + 19, 3.6, INK.alpha(0.75), wrap: w - 20)
        let bx = x0 + 16, bw = w - 32, by = y0 + 28
        c.RR(bx, by, bw, 10, 5, Col(0x3a2c1e, 0.22))
        let z0 = max(0, s.zone - s.width), z1 = min(1, s.zone + s.width)
        c.RR(bx + bw * z0, by, bw * (z1 - z0), 10, 5, Col(0x3fb06a, 0.9))
        let p0 = max(0, s.zone - s.width * 0.3), p1 = min(1, s.zone + s.width * 0.3)
        c.RR(bx + bw * p0, by + 1, max(2, bw * (p1 - p0)), 8, 3, GOLD)
        let nx = bx + bw * g.needle
        c.R(nx - 0.9, by - 3, 1.8, 16, INK)
        c.poly(INK, [nx - 3.4, by - 6, nx + 3.4, by - 6, nx, by - 2])
        for k in 0..<s.tries {
            let q = k < s.got.count ? s.got[k] : -1
            c.circ(x0 + w / 2 - Double(s.tries - 1) * 6 + Double(k) * 12, by + 17, 3.4, q < 0 ? Col(0x3a2c1e, 0.18) : [REDC, GREEN, GOLD][q])
        }
        if g.skillShow > 0 { g.text(g.skillMsg, x0 + w / 2, by - 9, 5.4, g.skillMsg == "Perfect!" ? Col(0xb8862a) : (g.skillMsg == "Good" ? Col(0x2f6a3a) : REDC), bold: true) }
        g.hits.append(Hit(id: 901, x: 0, y: 0, w: W, h: H))
        button(900, "TAP!", x0 + w / 2 - 45, y0 + h - 24, 90, g.skillShow <= 0)
    }
    private func button(_ id: Int, _ label: String, _ x: Double, _ y: Double, _ w: Double, _ on: Bool) {
        // a raised gold button with a lit top edge; a flat grey one when it can't be pressed
        if on { c.RR(x, y + 1.6, w, 18, 9, Col(0x8a6218, 0.75)) }
        c.RR(x, y, w, 18, 9, on ? GOLD : Col(0x3a2c1e, 0.15))
        if on && w > 16 {
            c.RR(x + 5, y + 1.6, w - 10, 5, 2.5, Col(0xffffff, 0.3))
            c.RR(x + 5, y + 14, w - 10, 2.4, 1.2, Col(0xb8862a, 0.35))
        }
        g.text(label, x + w / 2, y + 9, 5.6, on ? INK : Col(0x3a2c1e, 0.45), bold: true)
        if on { g.hits.append(Hit(id: id, x: x, y: y - 4, w: w, h: 26)) }
    }

    /// April 15: head north or stay the summer.
    private func seasonOverlay() {
        let canStay = g.resident || g.house
        g.hits.removeAll(keepingCapacity: true)
        g.texts.removeAll(keepingCapacity: true)
        c.R(0, 0, W, H, Col(0x0c0a08, 0.6))
        let w = min(300.0, W - g.safeL - g.safeR - 30), h = 166.0
        let x0 = (W - w) / 2, y0 = (H - h) / 2
        let ink = Col(0x3a2c1e)
        c.RR(x0, y0, w, h, 8, Col(0xeadfc4))
        // a sunset strip across the top of the card
        c.vfill(x0, y0, w, 30, [(0, Col(0xf29a6a)), (1, Col(0xf2c88a))])
        c.circ(x0 + w * 0.78, y0 + 30, 9, Col(0xfff0c0))
        c.R(x0, y0 + 26, w, 4, Col(0x8a5a4a))
        saguaro(x0 + 24, y0 + 30, 20, 3, SAGD, false); saguaro(x0 + w - 22, y0 + 30, 14, 6, SAGD, false)
        c.save(); c.clipRect(x0, y0, w, 30)
        let rp = (NOW * 0.08).truncatingRemainder(dividingBy: 1)
        rig(g.rig, x0 - 30 + rp * (w + 60), y0 + 27, 0, 1, 0.2)
        c.restore()
        g.text("SEASON \(g.year) IS OVER", W / 2, y0 + 13, 9, Col(0x3a1e14), bold: true)
        let st = g.stats
        let coins = Int(g.money) - st[0]
        let sign: String = coins >= 0 ? "+" : ""
        let coinNote: String = "coins (" + sign + String(coins) + ")"
        let fol: String = "+" + String(g.followers - st[1])
        let credUp: String = "+" + String(g.cred - st[2])
        var tiles: [(String, String)] = []
        tiles.append((String(Int(g.money)), coinNote))
        tiles.append((fol, g.page ? "followers" : "no page yet"))
        tiles.append((credUp, "cred, now " + String(g.cred)))
        tiles.append((String(st[3]), "miles driven"))
        tiles.append((String(st[4]) + " · " + String(st[5]), "sold · found"))
        tiles.append((String(st[6]) + " · " + String(st[7]), "events · parties"))
        let tw = (w - 24 - 16) / 3
        for (k, t) in tiles.enumerated() {
            let tx = x0 + 12 + Double(k % 3) * (tw + 8), ty = y0 + 36 + Double(k / 3) * 30
            c.RR(tx, ty, tw, 26, 4, Col(0xffffff, 0.55))
            c.RR(tx, ty, 3, 26, 1.5, [Col(0xd8a03a), Col(0x3b5bdb), Col(0xf2c14e), Col(0x8a6a4a), Col(0x9a5ad0), Col(0xd85a4a)][k])
            let ix = tx + 10, iy = ty + 13
            switch k {
            case 0: coin(ix, iy, 3.4)
            case 1: c.RR(ix - 2.4, iy - 4, 4.8, 8, 1, Col(0x2a2a30)); c.R(ix - 1.6, iy - 3, 3.2, 5.6, Col(0x3b5bdb))
            case 2: var sp: [Double] = []; for q in 0..<10 { let a = -PI / 2 + Double(q) * PI / 5, rr = q % 2 == 0 ? 4.0 : 1.8; sp += [ix + cos(a) * rr, iy + sin(a) * rr] }; c.poly(Col(0xf2c14e), sp)
            case 3: c.poly(Col(0x6a6a66), [ix - 4, iy + 4, ix - 1, iy - 4, ix + 1, iy - 4, ix + 4, iy + 4]); c.R(ix - 0.3, iy - 2, 0.6, 1.6, Col(0xf2c14e)); c.R(ix - 0.3, iy + 1, 0.6, 1.6, Col(0xf2c14e))
            case 4: c.poly(Col(0x9a6ad8), [ix, iy - 4, ix + 3.4, iy - 1, ix, iy + 4, ix - 3.4, iy - 1])
            default: c.R(ix - 2.6, iy - 4, 0.8, 8, Col(0x5a4a3a)); c.poly(Col(0xd85a4a), [ix - 1.8, iy - 4, ix + 3.4, iy - 2.6, ix - 1.8, iy - 1.2])
            }
            g.text(t.0, tx + tw / 2 + 4, ty + 10, 7, Col(0x2f6a3a), bold: true)
            g.text(t.1, tx + tw / 2 + 4, ty + 20, 3.6, ink.alpha(0.75))
        }
        let body = "The snowbirds are pulling out and it's getting hot. You're \(g.age). " + (canStay ? "You have a place for the summer and your businesses keep paying." : "With no year-round site or house, it's time to head north until fall.")
        // the rest of the winter, in a line
        g.text("\(g.xv("sights\(g.year)")) sights  ·  \(g.xv("helped")) favors  ·  \(g.xv("fishcaught")) fish  ·  \(g.knownCount) of \(AREAS.count) places known", W / 2, y0 + 99, 3.6, Col(0x5a3e2a), bold: true)
        g.text(body, W / 2, y0 + 109, 4.4, ink.alpha(0.85), wrap: w - 30)
        let bw = (w - 40) / 2
        button(80, "Head north", x0 + 15, y0 + h - 28, bw, true)
        button(81, "Stay the summer", x0 + 25 + bw, y0 + h - 28, bw, canStay)
    }

    /// The end of a life in the desert.
    private func endOverlay() {
        g.hits.removeAll(keepingCapacity: true)
        g.texts.removeAll(keepingCapacity: true)
        // the last sunset: the sky going gold to violet, the sun on the ridge, your rig and a low fire at camp
        c.vfill(0, 0, W, H, [(0, Col(0x2a2048)), (0.45, Col(0x8a3a5a)), (0.72, Col(0xf08a48)), (0.82, Col(0xf8c070)), (1, Col(0x3a2216))])
        let sunY = H * 0.66
        // the first stars already out up high, long rays from the sun, a line of birds going home
        for q in 0..<34 { let sd = Double(q) + 9990; c.circ(hashN(sd) * W, hashN(sd + 1) * H * 0.32, 0.4 + hashN(sd + 2) * 0.5, Col(0xffffff, (0.3 + 0.5 * hashN(sd + 3)) * (0.6 + 0.4 * sin(NOW * 1.4 + sd)))) }
        for q in 0..<10 {
            let ra = PI + Double(q + 1) / 11 * PI
            c.poly(Col(0xfff0c0, 0.06), [W * 0.88, sunY, W * 0.88 + cos(ra - 0.04) * W, sunY + sin(ra - 0.04) * W, W * 0.88 + cos(ra + 0.04) * W, sunY + sin(ra + 0.04) * W])
        }
        for q in 0..<6 {
            let bq = Double(q), bx = W * 0.56 + bq * 8 - (NOW * 6).truncatingRemainder(dividingBy: W * 0.6), by = H * 0.5 + abs(bq - 2.5) * 3, fl = sin(NOW * 5 + bq) * 1.3
            c.seg(bx - 2.4, by - fl, bx, by, 0.5, Col(0x2a1828, 0.7)); c.seg(bx, by, bx + 2.4, by - fl, 0.5, Col(0x2a1828, 0.7))
        }
        c.glow(W * 0.88, sunY, 80, Col(0xfff0b0, 0.5), Col(0xfff0b0, 0))
        c.circ(W * 0.88, sunY, 13, Col(0xfff4d0))
        c.poly(Col(0x4a2a3a), [0, H, 0, H * 0.78, W * 0.12, H * 0.7, W * 0.24, H * 0.76, W * 0.38, H * 0.66, W * 0.5, H * 0.74, W * 0.62, H * 0.72, W * 0.76, H * 0.68, W * 0.9, H * 0.75, W, H * 0.71, W, H])
        c.R(0, H * 0.84, W, H * 0.16, Col(0x1e1410))
        let gy0 = H * 0.86
        rig(g.rig, W * 0.2, gy0, 0, 1, 0.8)
        fire(W * 0.2 + 52, gy0)
        c.glow(W * 0.2 + 52, gy0 - 6, 40, Col(0xffb050, 0.3), Col(0xffb050, 0))
        for q in 0..<4 { let sx = W * (0.4 + Double(q) * 0.16); saguaro(sx, gy0 + 2, 34 + Double(q % 2) * 10, 30 + Double(q) * 3, Col(0x1a120e), false) }
        let w = min(260.0, W - g.safeL - g.safeR - 40), h = 120.0
        let x0 = (W - w) / 2, y0 = H * 0.08
        c.RR(x0 - 2, y0 - 2, w + 4, h + 4, 9, Col(0x3a2c1e, 0.5))
        c.RR(x0 + 1.5, y0 + 3.5, w, h, 8, Col(0x000000, 0.3))
        c.RR(x0, y0, w, h, 8, Col(0xeadfc4, 0.96))
        c.vfill(x0 + 3, y0 + 3, w - 6, h * 0.45, [(0, Col(0xfff8e4, 0.5)), (1, Col(0xfff8e4, 0))])
        c.R(x0 + 20, y0 + 28.4, w - 40, 0.5, Col(0x3a2c1e, 0.22)); c.poly(Col(0xc89a3a), [W / 2 - 2.6, y0 + 28.6, W / 2, y0 + 26.6, W / 2 + 2.6, y0 + 28.6, W / 2, y0 + 30.6])
        g.text(g.endTitle.uppercased(), W / 2, y0 + 18, 10, Col(0x3a2c1e), bold: true)
        g.text(g.endText, W / 2, y0 + 48, 5, Col(0x3a2c1e).alpha(0.85), wrap: w - 30)
        button(82, "Start a new life", W / 2 - 50, y0 + h - 30, 100, true)
    }

    /// The Hi Jolly Parade: camels, floats, classic cars and side-by-sides rolling down Main Street.
    /// Townsfolk wandering a stretch of the world: some strolling, some stopped to talk.
    private func crowd(_ x0: Double, _ x1: Double, _ n: Int, _ seed: Double) {
        var folks: [(x: Double, b: Double, look: Int, face: Double, ph: Double, mv: Bool, d: Double)] = []
        for i in 0..<n {
            let d = seed * 31 + Double(i) * 7.3
            let home = x0 + hashN(d) * (x1 - x0)
            let still = hashN(d + 1) < 0.4
            let amp = still ? 0 : 20 + hashN(d + 2) * 70
            let t = NOW * (0.08 + hashN(d + 3) * 0.12) + hashN(d + 4) * 6.28
            let sx = home + sin(t) * amp - cam
            if sx < -20 || sx > W + 20 { continue }
            let face = still ? (hashN(d + 5) < 0.5 ? 1.0 : -1.0) : (cos(t) >= 0 ? 1.0 : -1.0)
            folks.append((sx, GY + 2 + hashN(d + 6) * 7, 4 + Int(hashN(d + 7) * 997), face, NOW * 7 + d, !still && abs(cos(t)) > 0.15, d))
        }
        folks.sort { $0.b < $1.b }
        let sh = 1 - dark * 0.45
        for f in folks {
            // what people carry or bring along: a dog on a leash, a cane, a rolling walker, a shopping bag
            let k = hashN(f.d + 8), hx = f.x + f.face * 3.2, hy = f.b - 10.5
            if k < 0.12 {
                let dx = f.x + f.face * 13
                dog(dx, f.b, f.face, f.ph, false)
                c.curve(hx, hy, (hx + dx) / 2, f.b - 4, dx - f.face * 2.4, f.b - 6.4, 0.3, Col(0xc8281e).shade(sh))
            }
            person(f.x, f.b, f.look, f.face, f.ph, f.mv)
            if k >= 0.12 && k < 0.2 {
                c.seg(hx, hy, f.x + f.face * 5.4, f.b, 0.55, Col(0x5a3a22).shade(sh)); c.seg(hx - f.face * 0.8, hy, hx + f.face * 0.8, hy, 0.6, Col(0x5a3a22).shade(sh))
            } else if k >= 0.2 && k < 0.25 {
                let wx = f.x + f.face * 6
                c.seg(wx, hy, wx + f.face * 1, f.b - 1, 0.5, Col(0xb8bcc0)); c.seg(wx + f.face * 5, hy, wx + f.face * 6, f.b - 1, 0.5, Col(0xb8bcc0))
                c.seg(wx, hy, wx + f.face * 5, hy, 0.5, Col(0xb8bcc0)); c.circ(wx + f.face * 1, f.b - 0.6, 0.7, Col(0x3a3a3e)); c.circ(wx + f.face * 6, f.b - 0.6, 0.7, Col(0x3a3a3e))
                c.circ(wx, f.b - 1.5, 0.6, Col(0x88b8d8)); c.circ(wx + f.face * 5, f.b - 1.5, 0.6, Col(0x88b8d8))
            } else if k >= 0.25 && k < 0.36 {
                let bc = [Col(0xf4f1ea), Col(0xb5651d), Col(0x3a6ea5), Col(0x7a9a5a)][Int(hashN(f.d + 9) * 4) % 4].shade(sh)
                c.RR(hx - 1.6, hy + 1, 3.4, 4, 0.5, bc); c.arcStroke(hx + 0.1, hy + 1, 1, PI, PI * 2, 0.3, bc.shade(0.7))
            } else if k >= 0.36 && k < 0.42 {
                // a paper cup of coffee
                c.RR(hx - 0.7, hy - 0.4, 1.4, 2.2, 0.3, Col(0xf4f1ea).shade(sh)); c.R(hx - 0.7, hy + 0.4, 1.4, 0.7, Col(0x7a4a2a).shade(sh))
            } else if k >= 0.42 && k < 0.47 {
                // pulling a little red wagon with the day's rock in it
                let gx = f.x - f.face * 9
                c.seg(f.x - f.face * 3.2, hy, gx + f.face * 4, f.b - 3, 0.35, Col(0x3a3a3e))
                c.RR(gx - 4, f.b - 4.4, 8, 3, 0.5, Col(0xc8281e).shade(sh)); c.circ(gx - 2.6, f.b - 0.9, 1, Col(0x1c1a1a)); c.circ(gx + 2.6, f.b - 0.9, 1, Col(0x1c1a1a))
                c.ell(gx - 1.4, f.b - 4.8, 1.6, 1, Col(0x8a6a8a).shade(sh)); c.ell(gx + 1.6, f.b - 4.9, 1.4, 0.9, Col(0xb8a890).shade(sh))
            } else if k >= 0.47 && k < 0.52 {
                // a camera on a strap
                c.seg(f.x - f.face * 1, f.b - 17, f.x + f.face * 1.6, f.b - 12.6, 0.25, Col(0x1c1a1a))
                c.RR(f.x + f.face * 1.6 - 1.2, f.b - 13, 2.4, 1.7, 0.3, Col(0x2a2a2e)); c.circ(f.x + f.face * 2.2, f.b - 12.2, 0.6, Col(0x5a7a9a))
            }
        }
    }

    /// A feather flag: the tall curved banners you see along every Quartzsite show aisle.
    private func featherFlag(_ x: Double, _ base: Double, _ k: Int, _ seed: Double) {
        if x < -20 || x > W + 20 { return }
        let cols = [Col(0xe0408a), Col(0x2f7ad0), Col(0xf28a1e), Col(0xf2c418), Col(0x3fb06a)]
        let col = cols[((k % 5) + 5) % 5].shade(1 - dark * 0.45)
        let sw = sin(NOW * 2.4 + seed) * 1.2
        c.seg(x, base, x + sw * 0.4, base - 30, 0.6, Col(0x6a6a6a))
        c.poly(col, [x, base - 8, x + sw * 0.4, base - 30, x + 4 + sw, base - 28.4, x + 5.6 + sw * 0.8, base - 22, x + 5 + sw * 0.5, base - 12, x + 2, base - 8])
        c.poly(col.shade(1.18), [x + 1, base - 26, x + 3.4 + sw, base - 26.4, x + 4.2 + sw * 0.8, base - 22, x + 1, base - 20])
        // white bars down the sail, a dark sleeve along the pole, a cross-foot stand pinned to the ground
        for q in 0..<3 { c.R(x + 1.2, base - 18.4 + Double(q) * 2.6, 2.8 + sw * 0.3, 0.9, Col(0xffffff, 0.75).shade(1 - dark * 0.45)) }
        c.seg(x + 0.3, base - 8, x + 0.3 + sw * 0.4, base - 30, 0.9, col.shade(0.6))
        c.seg(x - 3, base, x + 3, base, 0.7, Col(0x4a4a4a)); c.circ(x, base - 0.3, 0.8, Col(0x4a4a4a))
        c.ell(x + 2, base + 0.3, 3.4, 0.5, Col(0x000000, 0.12))
    }

    /// The RV show: shiny new rigs lined up with flags and show-price placards.
    private func rvShowLot() {
        let rows: [(Double, RigKind, Int)] = [(2215, .classB, 0), (2585, .classA, 1), (2900, .classC, 2)]
        for (k, r) in rows.enumerated() {
            let x = r.0 - cam
            if x < -90 || x > W + 90 { continue }
            c.ell(x, GY + 1, 46, 3, Col(0x000000, 0.12))
            rig(r.1, x, GY, 2, k % 2 == 0 ? 1 : -1, 0.9)
            // pennant string over the lot
            for j in 0..<9 {
                let fx = x - 44 + Double(j) * 11
                c.poly([Col(0xd9412e), Col(0xf2c14e), Col(0x3a6ea5)][j % 3], [fx, GY - 52, fx + 8, GY - 52, fx + 4, GY - 46 + sin(NOW * 3 + Double(j)) * 0.6])
            }
            c.seg(x - 46, GY - 52, x + 54, GY - 52, 0.4, Col(0x6a6a6a))
            c.R(x + 30, GY - 14, 1, 14, Col(0x8a8a88))
            c.RR(x + 20, GY - 24, 22, 11, 1, Col(0xf4f1ea))
            g.text("SHOW", x + 31, GY - 20.8, 2.8, REDC, bold: true)
            g.text("PRICE", x + 31, GY - 16.6, 2.8, REDC, bold: true)
            // a strip of red carpet to the door, a salesman waiting, balloons tied to the sign post, a starburst on the placard
            c.R(x - 12, GY + 0.6, 20, 1.6, Col(0xa8281e).shade(1 - dark * 0.4))
            person(x + 14, GY + 2, 870 + k, -1, 0, false)
            for j in 0..<3 {
                let bob = sin(NOW * 2 + Double(j + k)) * 0.8
                let bx0 = x + 28 + Double(j) * 2.6 + bob, by0 = GY - 33 - Double(j % 2) * 2
                c.seg(x + 30.5, GY - 24, bx0, by0 + 2, 0.2, Col(0x6a6a6a))
                c.ell(bx0, by0, 1.8, 2.2, [Col(0xd9412e), Col(0xf2c14e), Col(0x3a6ea5)][j]); c.circ(bx0 - 0.5, by0 - 0.8, 0.5, Col(0xffffff, 0.5))
            }
            for j in 0..<8 { let sa = Double(j) / 8 * PI * 2; c.seg(x + 40, GY - 23, x + 40 + cos(sa) * 2.2, GY - 23 + sin(sa) * 2.2, 0.5, Col(0xf2c14e)) }
            c.circ(x + 40, GY - 23, 1.3, Col(0xf2c14e))
        }
    }

    /// Show food: kettle corn, a taco truck, a barbecue smoker.
    private func foodTruck(_ wx: Double, _ kind: Int) {
        let x = wx - cam
        if x < -60 || x > W + 60 { return }
        switch kind {
        case 0:
            canopy(x, 20, Col(0xd9412e), Col(0xf4f1ea))
            c.R(x - 14, GY - 9, 28, 9, Col(0xf4f1ea).shade(1 - dark * 0.4))
            c.ell(x, GY - 12, 6, 4, Col(0x2a2a2e)); c.R(x - 1, GY - 9, 2, 9, Col(0x3a3a3e))
            for k in 0..<3 {
                let t = (NOW * 0.8 + Double(k) / 3).truncatingRemainder(dividingBy: 1)
                c.circ(x + sin(t * 6) * 2, GY - 16 - t * 16, 1.6 + t * 3, Col(0xffffff, (1 - t) * 0.4))
            }
            c.RR(x - 14, GY - 30, 28, 6, 1, Col(0xf2c14e))
            g.text("KETTLE CORN", x, GY - 27, 2.8, Col(0x7a2f1e), bold: true)
            // bags tied and lined up on the counter, a chalkboard out front
            for bx0 in [-12.6, -9.8, 7.8, 10.6] {
                c.RR(x + bx0, GY - 12.6, 2.2, 3.6, 0.5, Col(0xfff2c0).shade(1 - dark * 0.4)); c.R(x + bx0 + 0.6, GY - 13.4, 1, 0.9, Col(0xd9412e))
            }
            c.poly(Col(0x5a3a22), [x + 22, GY, x + 24.6, GY - 8.4, x + 27.2, GY]); c.poly(Col(0x24322a), [x + 22.9, GY - 0.8, x + 24.6, GY - 6.8, x + 26.3, GY - 0.8])
            c.R(x + 23.8, GY - 4.4, 1.6, 0.3, Col(0xf4f1ea, 0.8)); c.R(x + 23.4, GY - 2.8, 2.4, 0.3, Col(0xf4f1ea, 0.8))
        case 1:
            let body = Col(0xf4f1ea).shade(1 - dark * 0.4)
            c.RR(x - 24, GY - 24, 48, 20, 3, body)
            c.R(x - 24, GY - 10, 48, 3, Col(0x3f8f6a))
            c.R(x - 14, GY - 20, 24, 8, Col(0x2a2a2e))
            c.poly(Col(0x3f8f6a), [x - 16, GY - 21, x + 12, GY - 21, x + 15, GY - 25, x - 19, GY - 25])
            c.circ(x - 14, GY - 2, 3, TIRE); c.circ(x + 14, GY - 2, 3, TIRE)
            c.RR(x - 12, GY - 33, 24, 7, 1, Col(0x3f8f6a))
            g.text("TACOS", x, GY - 29.5, 3.4, CREAM, bold: true)
            // hubcaps, a striped awning, a counter with salsa bottles, the menu, a roof vent steaming, the window lit at night
            c.circ(x - 14, GY - 2, 1.2, HUB); c.circ(x + 14, GY - 2, 1.2, HUB)
            for q in 0..<4 {
                let ax = x - 14 + Double(q) * 7
                c.poly(Col(0xf4f1ea), [ax, GY - 21, ax + 3, GY - 21, ax + 3.4, GY - 25, ax - 0.4, GY - 25])
            }
            c.R(x - 15, GY - 12.4, 26, 1, Col(0xc8c4bc).shade(1 - dark * 0.4))
            for q in 0..<3 { c.R(x + 4 + Double(q) * 1.8, GY - 14.6, 1, 2.2, [Col(0xc8281e), Col(0x4f9a5a), Col(0xf2c14e)][q]) }
            c.RR(x + 13.4, GY - 21.4, 8.4, 10, 0.8, Col(0x24322a))
            for q in 0..<4 { c.R(x + 14.6, GY - 19.6 + Double(q) * 2.1, 6 - Double(q % 2) * 1.8, 0.4, Col(0xf4f1ea, 0.8)) }
            c.R(x + 17.6, GY - 27, 2.4, 3, Col(0x8a8a88))
            for k in 0..<3 {
                let st = (NOW * 0.7 + Double(k) / 3).truncatingRemainder(dividingBy: 1)
                c.circ(x + 18.8 + sin(st * 5) * 1.5, GY - 28 - st * 12, 1.2 + st * 2.4, Col(0xffffff, (1 - st) * 0.35))
            }
            if dark > 0.3 { c.glow(x - 2, GY - 16, 18, Col(0xffd890, 0.4 * dark), Col(0xffd890, 0)) }
            person(x + 2, GY - 11, 801, -1, 0, false)
        default:
            let iron = Col(0x2a2a2e)
            c.RR(x - 16, GY - 13, 26, 9, 4.5, iron)
            c.R(x + 6, GY - 26, 3, 14, iron)
            c.R(x - 14, GY - 4, 1.2, 4, iron); c.R(x + 6, GY - 4, 1.2, 4, iron)
            c.circ(x + 14, GY - 3, 3, TIRE)
            for k in 0..<5 {
                let t = (NOW * 0.5 + Double(k) / 5).truncatingRemainder(dividingBy: 1)
                c.circ(x + 7.5 + t * 10, GY - 28 - t * 24, 2 + t * 6, Col(0xc8c8c4, (1 - t) * 0.5))
            }
            c.RR(x - 30, GY - 30, 22, 7, 1, Col(0x7a2f1e))
            g.text("BBQ", x - 19, GY - 26.5, 3.4, CREAM, bold: true)
            // a firebox door with coals showing under it, a thermometer on the lid, a hubcap, split wood stacked alongside
            c.circ(x + 14, GY - 3, 1.2, HUB)
            c.RR(x - 12, GY - 11.4, 6, 4.6, 0.8, Col(0x3a3a3e)); c.R(x - 7.2, GY - 9.8, 0.6, 1.6, Col(0xc8c4bc))
            c.RR(x - 11.4, GY - 7.4, 4.8, 0.9, 0.4, Col(0xff7a2a, 0.6 + 0.3 * sin(NOW * 4)))
            c.circ(x + 1, GY - 10.6, 1.1, Col(0xe8e8e0)); c.seg(x + 1, GY - 10.6, x + 1.6, GY - 11.2, 0.25, Col(0xc8281e))
            for q in 0..<4 {
                let wx0 = x + 20 + Double(q % 2) * 0.8
                c.RR(wx0, GY - 2 - Double(q) * 1.7, 7, 1.6, 0.8, Col(0x7a5232).shade(1 - dark * 0.4)); c.circ(wx0 + 0.5, GY - 1.2 - Double(q) * 1.7, 0.6, Col(0xc8a070).shade(1 - dark * 0.4))
            }
            person(x - 22, GY + 3, 802, 1, 0, false)
        }
    }

    /// A brown BLM sign at the way in.
    private func blmSign(_ wx: Double, _ name: String, _ sub: String) {
        let x = wx - cam
        if x < -40 || x > W + 40 { return }
        let post = Col(0x5a4030).shade(1 - dark * 0.4)
        c.R(x - 14, GY - 22, 2, 22, post); c.R(x + 12, GY - 22, 2, 22, post)
        c.RR(x - 20, GY - 34, 40, 14, 1.5, Col(0x6a4a2e).shade(1 - dark * 0.4))
        c.RR(x - 19, GY - 33, 38, 12, 1, Col(0x5a3a22).shade(1 - dark * 0.4))
        // a routed board: a cream line cut round the edge, carriage bolts at the posts, post caps, weeds at the feet, a shadow behind
        c.ell(x + 3, GY + 0.4, 19, 1, Col(0x000000, 0.12))
        c.R(x - 17.6, GY - 31.8, 35.2, 0.3, Col(0xf2e8c8, 0.5)); c.R(x - 17.6, GY - 22.6, 35.2, 0.3, Col(0xf2e8c8, 0.5))
        c.R(x - 17.6, GY - 31.8, 0.3, 9.4, Col(0xf2e8c8, 0.5)); c.R(x + 17.3, GY - 31.8, 0.3, 9.4, Col(0xf2e8c8, 0.5))
        for bx0 in [-13.0, 13.0] {
            c.circ(x + bx0, GY - 31, 0.5, Col(0xb8b4ac)); c.circ(x + bx0, GY - 23.4, 0.5, Col(0xb8b4ac))
            c.R(x + bx0 - 1.4, GY - 22.6, 2.8, 0.8, post.shade(0.7))
            for q in 0..<4 { c.seg(x + bx0 - 1.5 + Double(q), GY, x + bx0 - 2.4 + Double(q) * 1.5, GY - 2.4 - Double(q % 2), 0.3, Col(0xa89a5a).shade(1 - dark * 0.4)) }
        }
        g.text(name, x, GY - 29, 3.4, Col(0xf2e8c8), bold: true)
        g.text(sub, x, GY - 24.5, 2.4, Col(0xf2e8c8, 0.85))
    }

    /// The people who turn up for whatever is on, sized to the event.
    private func eventCrowds(_ ar: Area) {
        let w = g.WORLD
        let day = g.dayT < 0.64
        func at(_ k: SpotKind) -> Double? { return g.spots.first(where: { $0.kind == k })?.x }
        switch ar {
        case .tyson:
            if g.on(EV_RV) { rvShowLot() }
            if day && (g.tysonShow() != nil || g.on(EV_RV)) {
                foodTruck(860, 0); foodTruck(1730, 1); foodTruck(2240, 2)
                crowd(160, w - 160, 110, 11)
            }
            else if day && g.on(EV_PAN), let x = at(.panorama) { crowd(x - 140, x + 140, 12, 12) }
        case .main:
            if day { crowd(0, w, 40, 16) }
            if day && g.on(EV_RTR), let x = at(.park) { crowd(x - 280, x + 280, 34, 13) }
            if day && g.on(EV_WESTERN), let x = at(.park) { crowd(x - 240, x + 240, 30, 14) }
            if day && g.on(EV_PARADE) { crowd(0, w, 160, 15) }
        case .skoolie:
            if g.on(EV_SKOOL) { crowd(140, w - 140, day ? 90 : 40, 17) }
        case .roadrunner:
            if g.on(EV_QFEST), let x = at(.radio) { crowd(x - 300, x + 300, day ? 26 : 12, 18) }
        default: break
        }
        // the party breaks up at 10 PM for quiet hours
        if ar == .dome { blmSign(90, "DOME ROCK", "BLM · 14-DAY LIMIT") }
        if ar == .roadrunner { blmSign(70, "ROAD RUNNER", "BLM · 14-DAY LIMIT") }
        if g.partyDay == g.day && g.partyArea == ar && g.dayT > 0.5 && g.hour() >= 12 && g.hour() < 22 { party() }
    }

    /// Your party: neighbors walk over with chairs and coolers, a couple of rigs pull in, lights go up.
    private func party() {
        let fx = g.partyX + 4 - cam
        let et = NOW - g.partyT
        if fx < -260 || fx > W + 260 { return }
        // rigs that pulled in, and string lights from a pole
        if et > 4 {
            rig(.van, fx + 150, GY - 1, 1, -1, 0.9)
            toy(4, fx + 205, GY, -1, -1, 0, carTint(g.partyX))
            rig(.skoolie, fx + 290, GY - 1, 2, -1, 0.9)
        }
        c.R(fx + 92, GY - 26, 1, 26, Col(0x7a6a5a).shade(1 - dark * 0.4))
        let bulbs = [Col(0xffd68a), Col(0xff8a6a), Col(0x8ad0ff), Col(0xb8ff8a)]
        for i in 0..<16 {
            let t = Double(i) / 15
            let lx = fx - 40 + 132 * t, ly = GY - 25 + sin(PI * t) * 5
            c.circ(lx, ly, 1, bulbs[i % 4].alpha(dark > 0.3 ? 1 : 0.6))
            if dark > 0.3 && i % 3 == 0 { lights.append((lx, ly, 12)) }
        }
        // cooler and a folding table
        c.RR(fx + 30, GY - 4, 9, 5, 1, Col(0x3a6ea5)); c.R(fx + 30, GY - 4.6, 9, 1, Col(0xf4f1ea))
        c.R(fx + 46, GY - 7, 18, 1.2, Col(0xe8e0d0)); c.R(fx + 47, GY - 6, 0.8, 6, Col(0x8a8a88)); c.R(fx + 62, GY - 6, 0.8, 6, Col(0x8a8a88))
        c.circ(fx + 50, GY - 8, 1.4, Col(0xd9412e)); c.R(fx + 55, GY - 9.6, 2, 2.6, Col(0xf2c14e)); c.circ(fx + 60, GY - 8, 1.2, Col(0x4f9a5a))
        // a checked cloth hanging off the table, a pie, a kettle grill smoking off to the side, a speaker thumping, paper lanterns on the string
        let psh = 1 - dark * 0.4
        for q in 0..<9 { c.R(fx + 46 + Double(q) * 2, GY - 5.8, 1, 1.6, Col(0xc8281e, q % 2 == 0 ? 0.75 : 0.3)) }
        c.ell(fx + 47.6, GY - 7.5, 1.8, 0.6, Col(0xc8a070).shade(psh)); c.ell(fx + 47.6, GY - 7.7, 1.2, 0.35, Col(0x8a3a2a).shade(psh))
        c.seg(fx - 94, GY - 4, fx - 95.4, GY, 0.4, Col(0x3a3a3e)); c.seg(fx - 90, GY - 4, fx - 88.6, GY, 0.4, Col(0x3a3a3e))
        c.arcFill(fx - 92, GY - 6, 3.6, 0, PI, Col(0x2e2a28)); c.dome(fx - 92, GY - 6, 3.6, Col(0x24211f)); c.R(fx - 92.6, GY - 10.6, 1.2, 1, Col(0x5a3a22))
        for k in 0..<3 {
            let st = (NOW * 0.5 + Double(k) / 3).truncatingRemainder(dividingBy: 1)
            c.circ(fx - 92 + sin(st * 5 + Double(k)) * 2, GY - 11 - st * 16, 1.4 + st * 2.6, Col(0xe8e4dc, (1 - st) * 0.3))
        }
        c.RR(fx - 108, GY - 9, 6, 9, 0.8, Col(0x24211f)); c.circ(fx - 105, GY - 3.2, 1.8 + sin(NOW * 12) * 0.25, Col(0x4a4a4e)); c.circ(fx - 105, GY - 7, 0.9, Col(0x4a4a4e))
        for q in 0..<2 {
            let wp = (NOW * 1.5 + Double(q) * 0.5).truncatingRemainder(dividingBy: 1)
            c.arcStroke(fx - 102, GY - 5, 3 + wp * 6, -0.6, 0.6, 0.4, CREAM.alpha(0.5 * (1 - wp)))
        }
        for q in 0..<4 {
            let lt = 0.14 + Double(q) * 0.24
            let lnx = fx - 40 + 132 * lt, lny = GY - 25 + sin(PI * lt) * 5 + 2.6
            let lc = [Col(0xf28a1e), Col(0xe25a8a), Col(0x4ab0c0), Col(0xf2d23a)][q]
            c.ell(lnx, lny, 1.9, 2.3, lc.alpha(dark > 0.3 ? 1 : 0.8)); c.R(lnx - 0.9, lny - 2.6, 1.8, 0.5, Col(0x3a2c1e)); c.R(lnx - 0.9, lny + 2.1, 1.8, 0.5, Col(0x3a2c1e))
            if dark > 0.3 { c.glow(lnx, lny, 7, lc.alpha(0.4), lc.alpha(0)) }
        }
        // the guests: chairs on the fire's left, people standing and talking on the right
        let seats: [(Double, Bool)] = [(-46, true), (-34, true), (-22, true), (-58, true), (16, false), (24, false), (68, false), (76, false), (84, false), (104, false), (112, false), (-70, false), (122, false), (40, true)]
        for (i, s) in seats.enumerated() {
            let arrive = Double(i) * 0.45
            let f = clampD((et - arrive) / 3, 0, 1)
            if f <= 0 { continue }
            let from = (i % 2 == 0 ? -1.0 : 1.0) * (W * 0.6 + 40)
            let tx = fx + s.0
            let gx = f < 1 ? tx + (1 - f) * from : tx
            let look = 300 + i * 37
            if f < 1 {
                person(gx, GY + 3, look, from < 0 ? 1 : -1, NOW * 8 + Double(i), true)
            } else if s.1 {
                let chair = [Col(0x2f6a8a), Col(0xb5452f), Col(0x3f8f6a), Col(0x7a4a8a)][i % 4].shade(1 - dark * 0.4)
                c.seg(tx - 2, GY + 2, tx + 4, GY - 3, 0.5, Col(0x5a5a5a)); c.seg(tx + 4, GY + 2, tx - 2, GY - 3, 0.5, Col(0x5a5a5a))
                c.R(tx - 3, GY - 4, 8, 1.4, chair); c.R(tx - 3.4, GY - 11, 1.4, 7.4, chair)
                seated(tx, GY - 4, look, sin(NOW * 1.5 + Double(i)) * 0.3)
            } else if i % 3 == 0 {
                // the dancers: stepping side to side in time, turning now and then
                let beat = NOW * 5 + Double(i)
                let turn = sin(NOW * 0.7 + Double(i)) > 0 ? 1.0 : -1.0
                person(tx + sin(beat * 0.5) * 2.4, GY + 3 - abs(sin(beat)) * 1.3, look, turn, beat, true)
            } else {
                person(tx, GY + 3, look, s.0 < 30 ? -1 : (i % 2 == 0 ? 1 : -1), 0, false)
            }
        }
        // somebody brought a guitar: sitting on the cooler, picking
        if et > 5 {
            seated(fx + 34, GY - 4, 777, 0.2)
            c.ell(fx + 37, GY - 7, 2.6, 1.9, Col(0xb8742e).shade(1 - dark * 0.4)); c.seg(fx + 38, GY - 8, fx + 44, GY - 12, 0.8, Col(0x6a4a2e))
        }
        // music in the air
        if et > 3 {
            for k in 0..<3 {
                let t2 = (NOW * 0.4 + Double(k) / 3 + 0.5).truncatingRemainder(dividingBy: 1)
                g.text("♫", fx + 40 + sin(t2 * 5 + Double(k)) * 10, GY - 30 - t2 * 24, 5, GOLD.alpha(1 - t2))
            }
            for k in 0..<3 {
                let t = (NOW * 0.5 + Double(k) / 3).truncatingRemainder(dividingBy: 1)
                g.text("♪", fx + 10 + sin(t * 6 + Double(k)) * 8, GY - 34 - t * 26, 5, CREAM.alpha(1 - t))
            }
        }
    }

    /// Dust behind a fast ride, your generator chugging, and a neighbor who has had enough.
    var passSX: Double? = nil
    /// The rig or ride passing on the near side of the road, and its dust, drawn in front of you.
    private func drawPassing() {
        guard let sx = passSX else { return }
        passSX = nil
        for i in 0..<8 {
            let u = (NOW * 1.6 + Double(i) / 8).truncatingRemainder(dividingBy: 1)
            c.circ(sx - passDir * (18 + u * 60), GY + 11 - u * 12, 2.4 + u * 9, Col(0xd8bc90, (1 - u) * 0.32).shade(1 - dark * 0.5))
        }
        // a rooster tail of grit thrown up off the back tyre, pebbles arcing out of it
        for i in 0..<10 {
            let u = (NOW * 2.4 + Double(i) / 10).truncatingRemainder(dividingBy: 1)
            let px = sx - passDir * (14 + u * 26), py = GY + 10 - sin(u * PI) * (6 + Double(i % 3) * 2.5)
            c.circ(px, py, 0.4 + Double(i % 2) * 0.2, Col(0x6a5240, 0.8 * (1 - u)))
        }
        c.poly(Col(0xd8bc90, 0.22).shade(1 - dark * 0.5), [sx - passDir * 12, GY + 12, sx - passDir * 30, GY - 4, sx - passDir * 40, GY + 2, sx - passDir * 20, GY + 13])
        if passRV { camper(0, sx, GY + 13, passDir, passSeed, 0.66) }
        else if passBike { toy(2, sx, GY + 13, passDir, 300 + Int(passSeed) % 40, NOW * 25) }
        else { sxs(sx, GY + 13, passDir, passBrand, passFour) }
    }
    private func manners() {
        if g.area == .intaglios && g.madT > 0 {
            let sx = g.madX - cam
            person(sx, GY + 1, 7, g.px < g.madX ? -1 : 1, NOW * 10, g.madT > 3)
            c.seg(sx, GY - 12, sx + (g.px < g.madX ? -5 : 5), GY - 19 + sin(NOW * 14) * 1.2, 1.4, Col(0x4a6a4a))
            g.text(g.madText, sx, GY - 30, 4.6, CREAM, bold: true, plate: true)
            return
        }
        // now and then someone else tears past on a side-by-side, dust and all
        // It is a real thing in the world now: it enters from one edge, keeps its own speed whatever you do, and only
        // goes away once it has driven off the far side.
        let pdt = max(0, min(0.1, NOW - passLast))
        passLast = NOW
        if passArea != g.area.rawValue { passArea = g.area.rawValue; passOn = false; passWait = 3 }
        let allowed = ![Area.main, .tyson, .palms, .intaglios].contains(g.area)
        if !passOn {
            passWait -= pdt
            if passWait <= 0 && allowed && g.dayT < 0.66 {
                passSeed += 1
                passOn = true
                passDir = hashN(passSeed + 31) < 0.5 ? 1 : -1
                passX = passDir > 0 ? cam - 80 : cam + W + 80
                passBike = hashN(passSeed * 3.1) > 0.78
                passRV = !passBike && hashN(passSeed * 5.3) > 0.62
                passBrand = Int(hashN(passSeed + 77) * 7) % 7
                passFour = hashN(passSeed + 78) < 0.35
                passSpeed = 46 + hashN(passSeed + 79) * 26
            }
        } else {
            passX += passDir * passSpeed * pdt
            let sx = passX - cam
            if (passDir > 0 && sx > W + 90) || (passDir < 0 && sx < -90) {
                passOn = false
                passWait = 4 + hashN(passSeed + 80) * 9
            } else {
                // it drives on the near side of the road, so it's drawn after you, in front
                passSX = sx
            }
        }
        if g.onToy && g.dustAmt > 0.12 {
            let len = TOYS[max(0, g.toy)].len
            for i in 0..<12 {
                let t = (NOW * 1.6 + Double(i) / 12).truncatingRemainder(dividingBy: 1)
                let a = g.dustAmt
                c.circ(g.px - cam - g.face * (len / 2 + t * 80 * a), GY - 1 - t * 16 * a, 2 + t * 12 * a, Col(0xd8bc90, (1 - t) * 0.5 * a).shade(1 - dark * 0.5))
            }
        }
        if g.genOn && g.rigHere {
            let gx = g.rigX - cam - g.rigFace * (RIGS[g.rig.rawValue].len / 2 + 12)
            c.RR(gx - 8, GY - 11, 16, 11, 2, Col(0x2a2a2e))
            c.RR(gx - 7, GY - 10, 14, 9, 1.6, Col(0xe8a020).shade(1 - dark * 0.25))
            c.R(gx - 5, GY - 7, 10, 3, Col(0x2a2a2e))
            c.R(gx - 6, GY - 12.6, 12, 1.4, Col(0x4a4a4e))
            c.circ(gx + 4.6, GY - 2.6, 0.8, Col(0x60ff70))
            for i in 0..<4 {
                let t = (NOW * 1.2 + Double(i) / 4).truncatingRemainder(dividingBy: 1)
                c.circ(gx + 5 + t * 6, GY - 6 - t * 14, 1 + t * 3, Col(0x8a8a88, (1 - t) * 0.4))
            }
            if dark > 0.3 { g.text("brrrr", gx + 4, GY - 14 - sin(NOW * 30) * 0.4, 3, CREAM.alpha(0.6)) }
        }
        if g.madT > 0 {
            let mx = g.madX - cam
            let f = g.px - cam > mx ? 1.0 : -1.0
            person(mx, GY + 3, 777, f, 0, false)
            let shake = sin(NOW * 22) * 1.4
            c.roundCaps(true)
            c.seg(mx + f * 1.4, GY - 11, mx + f * 3 + shake, GY - 19, 1.5, Col(0xd9a37a))
            c.roundCaps(false)
            c.circ(mx + f * 3 + shake, GY - 19.6, 1.2, Col(0xd9a37a))
            g.text(g.madText, mx, GY - 30, 4.6, Col(0xffb0a0), bold: true, plate: true)
        }
    }

    /// A roadrunner on a sign, running.
    private func roadrunnerSign(_ x: Double, _ y: Double, _ dir: Double, _ col: Col) {
        c.ell(x, y, 3, 1.3, col)
        c.seg(x - 2.4 * dir, y - 0.3, x - 7 * dir, y - 2.8, 0.9, col)
        c.circ(x + 3 * dir, y - 1.8, 1.2, col)
        c.seg(x + 4 * dir, y - 1.8, x + 6.6 * dir, y - 1.3, 0.5, col)
        c.seg(x + 2.6 * dir, y - 2.8, x + 1.8 * dir, y - 4.2, 0.5, col)
        c.seg(x, y + 1, x - 1.4 * dir, y + 3.4, 0.4, col); c.seg(x + 0.8 * dir, y + 1, x + 2 * dir, y + 3.2, 0.4, col)
    }

    /// Main Street furniture: street lights, and the signal at Central Boulevard (US 95).
    private func mainDecor() {
        let pole = Col(0x6a6a6c).shade(1 - dark * 0.4)
        var n = floor((cam - 40) / 320)
        while n * 320 < cam + W + 40 {
            let sx = n * 320 + 150 - cam
            // no lamp post planted in front of a shop sign
            if g.spots.contains(where: { abs($0.x - (n * 320 + 150)) < 46 }) { n += 1; continue }
            c.R(sx - 0.6, GY - 44, 1.2, 46, pole)
            c.seg(sx, GY - 44, sx + 7, GY - 45, 0.8, pole)
            if g.holidays {
                // a lit snowflake on every pole through the holidays
                let lit = dark > 0.3
                let fl = lit ? Col(0xcfeaff) : Col(0xe8eef4)
                for k in 0..<4 {
                    let a = Double(k) * PI / 4
                    c.seg(sx - cos(a) * 5, GY - 30 - sin(a) * 5, sx + cos(a) * 5, GY - 30 + sin(a) * 5, 0.6, fl)
                }
                if lit { lights.append((sx, GY - 30, 14)) }
            }
            c.RR(sx + 5, GY - 46, 5, 2, 0.8, pole)
            // a flared base bolted to the walk, a desert-sunset banner on its arms, and after dark the lamp's cone falling on the street
            c.RR(sx - 1.6, GY - 4, 3.2, 5, 0.6, pole.shade(0.85)); c.R(sx - 2.2, GY + 0.4, 4.4, 0.8, pole.shade(0.7))
            if !g.holidays {
                let bsh = 1 - dark * 0.45
                let bc = [Col(0xc8742e), Col(0x2f7f86), Col(0x8a3a5a)][Int(abs(n)) % 3].shade(bsh)
                c.R(sx - 6.4, GY - 36, 5.6, 0.5, pole); c.R(sx - 6.4, GY - 25, 5.6, 0.5, pole)
                c.R(sx - 6, GY - 35.6, 4.8, 10.6, bc); c.circ(sx - 3.6, GY - 32.4, 1.3, Col(0xf2c14e).shade(bsh))
                c.poly(Col(0x6a4a2e).shade(bsh), [sx - 6, GY - 27, sx - 4.6, GY - 29.4, sx - 3.2, GY - 27.6, sx - 2, GY - 29, sx - 1.2, GY - 27, sx - 1.2, GY - 25, sx - 6, GY - 25])
            }
            if dark > 0.3 {
                c.poly(Col(0xffe7a0, 0.07 * dark), [sx + 5.6, GY - 44, sx + 9.4, GY - 44, sx + 24, GY + 14, sx - 9, GY + 14])
                c.ell(sx + 7.5, GY + 11, 17, 2.6, Col(0xffe7a0, 0.1 * dark))
            }
            if dark > 0.3 { c.R(sx + 5.6, GY - 44.4, 3.8, 0.8, Col(0xffe7a0)); lights.append((sx + 7.5, GY - 40, 34)) }
            n += 1
        }
        // the intersection with Central Blvd / US 95
        let ix = 3930 - cam
        if ix > -60 && ix < W + 60 {
            for k in 0..<6 { c.R(ix - 12 + Double(k) * 4.4, GY + 6.4, 2.4, 10, Col(0xf4f4f0, 0.75)) }
            c.R(ix + 16, GY - 40, 1.6, 41, pole)
            c.RR(ix + 11.6, GY - 52.8, 10.4, 14.6, 2, Col(0xd9a81e))
            c.RR(ix + 12.4, GY - 52, 8.8, 13, 1.6, Col(0x2a2a2e))
            c.RR(ix + 14.8, GY - 4, 4, 5, 0.6, pole.shade(0.85))
            c.RR(ix + 18, GY - 20, 3.4, 3.4, 0.5, Col(0x2a2a2e)); c.circ(ix + 19.7, GY - 18.3, 1, (NOW + 3).truncatingRemainder(dividingBy: 14) < 6 ? Col(0xf4f4f0) : Col(0xff7030))
            let t = (NOW + 3).truncatingRemainder(dividingBy: 14)
            let lit = t < 6 ? 2 : (t < 7.6 ? 1 : 0)
            let on: [Col] = [Col(0xff4030), Col(0xffc030), Col(0x40e070)]
            for k in 0..<3 {
                let ly = GY - 49 + Double(k) * 3.8
                c.circ(ix + 16.8, ly, 1.4, k == lit ? on[k] : Col(0x3a3a3c))
                c.arcStroke(ix + 16.8, ly, 1.7, PI, PI * 2, 0.5, Col(0x1a1a1c))
                if k == lit { lights.append((ix + 16.8, ly, 10)) }
            }
            c.R(ix + 4, GY - 36, 26, 4, Col(0x1f6a3a)); g.text("MAIN ST", ix + 17, GY - 34, 2.6, CREAM, bold: true)
            c.R(ix + 4, GY - 31, 26, 4, Col(0x1f6a3a)); g.text("CENTRAL BLVD", ix + 17, GY - 29, 2.4, CREAM, bold: true)
            c.RR(ix + 22, GY - 26, 8, 8, 1, Col(0xf4f4f0)); g.text("95", ix + 26, GY - 22, 3, INK, bold: true)
        }
    }

    /// Cars and rigs rolling along the street, busier in show season.
    private func streetTraffic(_ ar: Area) {
        let span = g.WORLD + 400
        let busy = g.on(EV_GEM) || g.on(EV_RTR) || g.on(EV_RV) || g.on(EV_SELL) || g.on(EV_CRAFT)
        let n = busy ? 7 : 4
        let kinds: [RigKind] = [.classA, .minivan, .van, .classC, .skoolie, .classB]
        for k in 0..<n {
            let dir = k % 2 == 0 ? 1.0 : -1.0
            let sp = 36 + hashN(Double(k) + 60) * 22
            let run = NOW * sp + hashN(Double(k) + 61) * span
            var wx = run.truncatingRemainder(dividingBy: span)
            if dir < 0 { wx = span - wx }
            let sx = wx - 200 - cam
            if sx < -130 || sx > W + 130 { continue }
            let base = dir > 0 ? GY + 12 : GY + 17
            // each pass down the street is somebody different: trailers and fifth wheels behind pickups, motorhomes
            // towing a car, buses, vans, side-by-sides and plain old cars
            let seed = floor(run / span) * 7.3 + Double(k) * 31 + Double(ar.rawValue) * 5
            let pick = hashN(seed + 9100)
            if pick < 0.2 { toy(4, sx, base, dir, 4 + k * 13, NOW * sp * 0.1, carTint(seed)) }
            else if pick < 0.28 { toy(5, sx, base, dir, 3 + k * 7, NOW * sp * 0.1, carTint(seed + 1)) }
            else if pick < 0.38 && (ar == .main || ar == .tyson) { golfCart(sx, base, dir, seed) }
            else if pick < 0.6 {
                let styles = [0, 1, 2, 5, 10, 12, 16, 9, 11, 13, 14, 15, 3, 6]
                camper(styles[Int(hashN(seed + 9110) * Double(styles.count)) % styles.count], sx, base, dir, seed, 0.62)
            } else {
                let kd = kinds[Int(hashN(seed + 9120) * Double(kinds.count)) % kinds.count]
                rigPaintSeed = seed; rig(kd, sx, base, 0, dir, 0.62); rigPaintSeed = -1
                // a motorhome pulling its car behind it
                if kd == .classA && hashN(seed + 9130) < 0.6 { toy(4, sx - dir * 62, base, dir, -1, NOW * sp * 0.1, carTint(seed + 2)) }
            }
            if dark > 0.3 {
                // headlights throw a beam down the street; tail lights glow red behind
                c.glow(sx + dir * 26, base - 5, 16, Col(0xfff2c0, 0.3), Col(0xfff2c0, 0))
                c.poly(Col(0xfff2c0, 0.1 * dark), [sx + dir * 26, base - 6, sx + dir * 78, base - 9.5, sx + dir * 78, base + 1.5, sx + dir * 26, base - 3.6])
                c.ell(sx + dir * 60, base + 0.8, 20, 1.6, Col(0xfff2c0, 0.1 * dark))
                c.glow(sx - dir * 26, base - 5, 6, Col(0xff3020, 0.45 * dark), Col(0xff3020, 0))
            }
        }
    }

    /// Golf carts are everywhere in Quartzsite in season: a striped canopy, two snowbirds up front, a flag on a whip,
    /// and sometimes a little dog riding in back.
    private func golfCart(_ x: Double, _ base: Double, _ dir: Double, _ seed: Double) {
        let sd = 1 - dark * 0.5
        let body = [Col(0xf4f0e8), Col(0x2a6a9a), Col(0xc83a2a), Col(0x3a7a4a), Col(0xe8c84a)][Int(hashN(seed + 9200) * 5) % 5].shade(sd)
        let bob = sin(NOW * 9 + seed) * 0.3
        c.ell(x, base + 1, 15, 1.6, Col(0x000000, 0.18))
        c.RR(x - 13, base - 9 + bob, 26, 6, 2, body)
        c.circ(x - 8, base - 2, 2.6, Col(0x1e1e1e)); c.circ(x + 8, base - 2, 2.6, Col(0x1e1e1e))
        // hubcaps, a rub strip, a headlight, the bench seat, the wheel, and a basket on the back with the shopping in it
        c.circ(x - 8, base - 2, 1.1, Col(0xc8c8c4).shade(sd)); c.circ(x + 8, base - 2, 1.1, Col(0xc8c8c4).shade(sd))
        c.R(x - 13, base - 5 + bob, 26, 0.6, body.shade(0.7))
        c.circ(x + dir * 12.4, base - 7 + bob, 0.9, Col(0xfff2c0))
        if dark > 0.3 { c.glow(x + dir * 14, base - 7 + bob, 9, Col(0xfff2c0, 0.4 * dark), Col(0xfff2c0, 0)) }
        c.RR(x - dir * 5.6 - 1, base - 15.4 + bob, 2, 6.6, 0.8, Col(0xe8e0d0).shade(sd * 0.9))
        c.seg(x + dir * 9, base - 9 + bob, x + dir * 6.6, base - 13.6 + bob, 0.5, Col(0x2a2a2a)); c.seg(x + dir * 5.8, base - 14.6 + bob, x + dir * 7.4, base - 12.6 + bob, 0.6, Col(0x2a2a2a))
        c.R(x - dir * 15.5 - 2, base - 11.4 + bob, 4, 3.2, Col(0x8a8a88).shade(sd)); c.circ(x - dir * 15.5, base - 12.2 + bob, 1.4, Col(0xb89a6a).shade(sd)); c.R(x - dir * 15.5 - 0.3, base - 14.4 + bob, 0.6, 1.4, Col(0x5a9a4a).shade(sd))
        c.R(x - 11, base - 21 + bob, 0.8, 12, Col(0x8a8a88)); c.R(x + 10, base - 21 + bob, 0.8, 12, Col(0x8a8a88))
        let stripe = hashN(seed + 9201) < 0.5
        c.RR(x - 13, base - 23 + bob, 26, 3, 1, stripe ? Col(0xf4f0e8).shade(sd) : body)
        if stripe { for q in 0..<4 { c.R(x - 12 + Double(q) * 6.6, base - 23 + bob, 3, 3, Col(0x2a6a9a).shade(sd)) } }
        // two riders: white hair or a sun visor
        for q in 0..<2 {
            let px = x + dir * (Double(q) * 6 - 1)
            c.RR(px - 2, base - 15 + bob, 4, 6, 1.5, [Col(0xd85a6a), Col(0x5a8ad8), Col(0xe8e0d0), Col(0x6aa86a)][Int(hashN(seed + 9202 + Double(q)) * 4) % 4].shade(sd))
            c.circ(px, base - 17 + bob, 1.8, Col(0xe0b89a).shade(sd))
            c.R(px - 1.8, base - 19 + bob, 3.6, 1, hashN(seed + 9204 + Double(q)) < 0.5 ? Col(0xe8e8e8) : Col(0xf2c14e))
        }
        if hashN(seed + 9206) < 0.4 { c.ell(x - dir * 9, base - 11 + bob, 2.4, 1.6, Col(0x8a6a4a).shade(sd)); c.circ(x - dir * 11, base - 12.6 + bob, 1.2, Col(0x8a6a4a).shade(sd)) }
        let fx = x - dir * 12
        c.seg(fx, base - 9 + bob, fx - dir * 1.5, base - 34 + bob, 0.5, Col(0x8a8a88))
        c.poly(hashN(seed + 9207) < 0.5 ? Col(0xd8282e) : Col(0xf28a2a), [fx - dir * 1.5, base - 34 + bob, fx - dir * 8, base - 32.4 + bob + sin(NOW * 6 + seed), fx - dir * 1.5, base - 30.6 + bob])
    }

    /// Jets high over the desert on the Phoenix to Los Angeles run: a bright speck drawing a white line that slowly spreads and fades.
    /// Now and then a pair of fighters from the Yuma range crosses lower and faster.
    private func contrails() {
        for k in 0..<2 {
            let d2 = Double(k) * 37 + 9600
            let period = 70 + hashN(d2) * 40
            let p = (NOW + hashN(d2 + 1) * period).truncatingRemainder(dividingBy: period) / period
            let dir = k == 0 ? 1.0 : -1.0
            let y0 = GY * (0.12 + hashN(d2 + 2) * 0.18)
            let hx = dir > 0 ? -40 + p * (W + 80) : W + 40 - p * (W + 80)
            let hy = y0 + p * 10
            let tail = min(1, p * 3) * W * 0.55
            for s in 0..<56 {
                let t = Double(s) / 55
                let tx = hx - dir * tail * t, ty = hy - 10 * t * min(1, tail / (W * 0.55))
                c.ell(tx, ty, 3 + t * 6, 0.5 + t * 1.4, Col(0xffffff, (0.32 - t * 0.29) * (1 - dark)))
            }
            c.circ(hx, hy, 0.8, Col(0xf4f4f4, 0.9 * (1 - dark * 0.6)))
            // the airliner itself, far too high to hear: a sliver of fuselage, swept wings, a tail
            let jc = Col(0xf4f4f4, 0.9 * (1 - dark * 0.6))
            c.seg(hx - dir * 1.6, hy, hx + dir * 1.8, hy, 0.6, jc)
            c.poly(jc, [hx + dir * 0.4, hy, hx - dir * 1.2, hy - 1.7, hx - dir * 0.6, hy]); c.poly(jc, [hx + dir * 0.4, hy, hx - dir * 1.2, hy + 1.7, hx - dir * 0.6, hy])
            c.seg(hx - dir * 1.6, hy, hx - dir * 2.1, hy - 0.8, 0.35, jc)
            if dark > 0.5 { let bl = sin(NOW * 6) > 0.6; if bl { c.circ(hx, hy, 0.9, Col(0xff5a5a)) } }
        }
        let fc = (NOW + 41).truncatingRemainder(dividingBy: 95)
        if fc < 3 && dark < 0.4 {
            let fx = -30 + fc / 3 * (W + 60), fy = GY * 0.36
            for q in 0..<2 { let ox = fx - Double(q) * 9, oy = fy + Double(q) * 4; c.poly(Col(0x5a5e66), [ox + 5, oy, ox - 4, oy - 2, ox - 6, oy, ox - 4, oy + 2]); c.ell(ox - 8, oy, 3, 0.6, Col(0xd8d0c0, 0.4)) }
        }
    }

    /// Late February into March, after a wet winter the desert blooms: orange poppies, purple lupine, yellow
    /// desert dandelions and the brittlebush flowering gold, thickest in the washes.
    private func wildflowers(_ ar: Area) {
        let k = min(1, Double(g.day - 48) / 12) * min(1, Double(100 - g.day) / 10)
        let n = Int(320 * k)
        let cols = [Col(0xf28a1e), Col(0x8a5ad8), Col(0xf2d23a), Col(0xf4f0e8), Col(0xe85a8a)]
        for i in 0..<n {
            let d2 = Double(i) + 9700 + Double(ar.rawValue) * 13
            let sx = (hashN(d2) * g.WORLD) - cam
            if sx < -4 || sx > W + 4 { continue }
            let sy = GY + 1.5 + hashN(d2 + 1) * 14
            let cc = cols[Int(hashN(d2 + 2) * 5) % 5].shade(1 - dark * 0.6)
            let sway = sin(NOW * 1.6 + d2) * 0.4
            c.seg(sx, sy, sx + sway, sy - 2.4, 0.4, Col(0x5a7a3a).shade(1 - dark * 0.6))
            c.circ(sx + sway, sy - 2.8, 1.2 + hashN(d2 + 3) * 0.6, cc)
            if hashN(d2 + 4) < 0.4 { c.circ(sx + 1.4 + sway, sy - 1.8, 0.7, cc) }
            // a dark or golden eye to each flower, a leaf low on the stem, and here and there a bee working the bloom
            c.circ(sx + sway, sy - 2.8, 0.4, (hashN(d2 + 5) < 0.5 ? Col(0x3a2a14) : Col(0xf2d23a)).shade(1 - dark * 0.6))
            c.ell(sx + 0.8, sy - 0.8, 0.9, 0.35, Col(0x5a7a3a).shade(1 - dark * 0.6))
            if hashN(d2 + 6) < 0.05 && dark < 0.3 {
                let ba = NOW * 5 + d2
                c.circ(sx + sway + cos(ba) * 2.4, sy - 4.2 + sin(ba * 1.7) * 1.2, 0.4, Col(0xf2c14e)); c.circ(sx + sway + cos(ba) * 2.4 - 0.3, sy - 4.2 + sin(ba * 1.7) * 1.2, 0.25, INK)
            }
        }
    }

    private func parade() {
        let gap = 64.0
        let shift = (NOW * 12).truncatingRemainder(dividingBy: gap * 12)
        for i in 0..<60 {
            let wx = Double(i) * gap + shift - gap * 6
            let sx = wx - cam
            if sx < -60 || sx > W + 60 { continue }
            let y = GY + 12
            switch i % 6 {
            case 0, 3: camel(sx, y, Double(i) + NOW * 3)
            case 1:
                // a flatbed float with bunting and waving riders
                c.RR(sx - 24, y - 9, 48, 6, 1, Col(0xf2c14e))
                for j in 0..<6 { c.poly([Col(0xd9412e), Col(0xf4f4f0), Col(0x3a6ea5)][j % 3], [sx - 24 + Double(j) * 8, y - 3, sx - 16 + Double(j) * 8, y - 3, sx - 20 + Double(j) * 8, y + 1]) }
                for wx2 in [-16.0, 16.0] { c.circ(sx + wx2, y - 1, 2.6, TIRE); c.circ(sx + wx2, y - 1, 1.1, HUB) }
                // balloons tied along the deck, bobbing as it rolls
                for j in 0..<4 {
                    let bxx = sx - 21 + Double(j) * 14, bob = sin(NOW * 2.2 + Double(i + j)) * 1.2
                    c.seg(bxx, y - 9, bxx + bob, y - 18, 0.25, Col(0x6a6a6a))
                    c.ell(bxx + bob, y - 20.4, 2.2, 2.7, [Col(0xd9412e), Col(0x3a6ea5), Col(0xf2c14e), Col(0x3fb06a)][j]); c.circ(bxx + bob - 0.7, y - 21.4, 0.6, Col(0xffffff, 0.5))
                }
                person(sx - 8, y - 9, 0, 1, 0, false); person(sx + 8, y - 9, 3, 1, 0, false)
            case 2: toy(5, sx, y, 1, i % 4, 0)
            case 4:
                // a classic car
                c.poly(Col(0x3a8aaa), [sx - 18, y - 3, sx - 18, y - 9, sx - 8, y - 9, sx - 4, y - 14, sx + 8, y - 14, sx + 12, y - 9, sx + 19, y - 8, sx + 19, y - 3])
                c.poly(GLASS, [sx - 3, y - 13, sx + 7, y - 13, sx + 10, y - 9.4, sx - 6, y - 9.4])
                for wx2 in [-11.0, 12.0] { c.circ(sx + wx2, y - 3, 3.2, TIRE); c.ellStroke(sx + wx2, y - 3, 2.3, 2.3, 0.5, Col(0xf4f4f0)); c.circ(sx + wx2, y - 3, 1.4, Col(0xd8d8d4)) }
                // chrome bumpers and a spear down the side, a tail fin, a round headlight, a cream roof
                c.R(sx - 19.6, y - 5.4, 2, 1.4, Col(0xd8d8d4)); c.R(sx + 18, y - 5.4, 2.4, 1.4, Col(0xd8d8d4)); c.R(sx - 16, y - 7.4, 33, 0.5, Col(0xe8e8e4))
                c.poly(Col(0x3a8aaa), [sx - 18, y - 9, sx - 19.6, y - 11.4, sx - 13, y - 9]); c.circ(sx - 18.4, y - 8, 0.7, Col(0xd9412e))
                c.circ(sx + 18.2, y - 7.6, 0.9, Col(0xfff2c0)); c.poly(Col(0xf4f1ea), [sx - 4, y - 14, sx + 8, y - 14, sx + 8.6, y - 13.2, sx - 4.6, y - 13.2])
                c.ell(sx, y + 0.4, 20, 1, Col(0x000000, 0.14))
            default:
                // walkers with a banner
                person(sx - 9, y, 1, 1, NOW * 6 + Double(i), true); person(sx + 9, y, 2, 1, NOW * 6 + Double(i) + 1, true)
                c.seg(sx - 7, y - 10, sx - 7, y - 22, 0.6, Col(0x6a6a6a)); c.seg(sx + 11, y - 10, sx + 11, y - 22, 0.6, Col(0x6a6a6a))
                c.R(sx - 7, y - 22, 18, 6, Col(0xf4f1ea)); g.text("QZ", sx + 2, y - 19, 3.2, REDC, bold: true)
            }
        }
    }

    /// A dromedary in the Army Camel Corps tradition.
    private func camel(_ x: Double, _ base: Double, _ ph: Double) {
        let col = Col(0xb8885a).shade(1 - dark * 0.4)
        let sw = sin(ph) * 2.4
        c.roundCaps(true)
        for (lx, s) in [(-7.0, sw), (-4.0, -sw), (5.0, -sw), (8.0, sw)] { c.seg(x + lx, base - 12, x + lx + s, base, 1.4, col.shade(0.85)) }
        c.ell(x, base - 14, 11, 4.6, col)
        c.ell(x - 1, base - 18, 5, 4, col)
        c.curve(x + 9, base - 14, x + 13, base - 18, x + 13, base - 24, 2, col)
        c.ell(x + 15, base - 24.6, 3.2, 1.6, col)
        c.roundCaps(false)
        c.R(x - 4, base - 21, 7, 1.4, Col(0xd9412e))
        // a fringed saddle blanket, knobby knees, a tufted tail, an ear, a heavy-lidded eye, and its shadow on the street
        c.ell(x, base + 0.4, 12, 1, Col(0x000000, 0.14))
        c.RR(x - 5, base - 19.6, 9, 5.4, 1, Col(0x3a6ea5).shade(1 - dark * 0.4)); c.R(x - 5, base - 17.4, 9, 0.8, Col(0xf2c14e).shade(1 - dark * 0.4))
        for q in 0..<5 { c.R(x - 4.6 + Double(q) * 2, base - 14.2, 0.5, 1.4, Col(0xf2c14e).shade(1 - dark * 0.4)) }
        for lx in [-7.0, -4.0, 5.0, 8.0] { c.circ(x + lx + (lx == -7 || lx == 8 ? sw : -sw) * 0.5, base - 6, 0.95, col.shade(0.78)) }
        c.curve(x - 10.6, base - 14.6, x - 13, base - 12, x - 12.4 + sw * 0.2, base - 8.6, 0.6, col.shade(0.8)); c.circ(x - 12.4 + sw * 0.2, base - 8.2, 0.7, col.shade(0.6))
        c.circ(x + 13.2, base - 26, 0.7, col.shade(0.85)); c.circ(x + 15.6, base - 25, 0.35, INK); c.R(x + 15, base - 25.6, 1.2, 0.3, col.shade(0.7))
    }

    // MARK: weather

    private func clouds(_ wx: Int, _ haze: Col) {
        let count = [3, 4, 7, 9][max(0, min(3, wx))]
        for i in 0..<count {
            let d = Double(i)
            let sp = 3 + hashN(d + 300) * 5
            let cx = (hashN(d + 310) * (W + 200) + NOW * sp - cam * 0.05).truncatingRemainder(dividingBy: W + 200) - 100
            let cy = GY * (0.12 + hashN(d + 320) * 0.35)
            let r = 10 + hashN(d + 330) * 14
            let col = (wx >= 2 ? Col(0x8a909c) : Col(0xffffff)).alpha((wx >= 2 ? 0.85 : 0.5) * (1 - dark * 0.7))
            // a flat grey underside, a heaped top of several lobes, and sun on the upper edge
            let under = (wx >= 2 ? Col(0x5a606c) : Col(0xb8c4d8)).alpha((wx >= 2 ? 0.5 : 0.32) * (1 - dark * 0.7))
            c.ell(cx, cy + r * 0.2, r * 1.75, r * 0.4, under)
            c.ell(cx, cy, r * 1.8, r * 0.5, col)
            for q in 0..<5 {
                let t = Double(q) / 4, hq = hashN(d * 7 + Double(q) + 340)
                let rr = r * (0.42 + hq * 0.3)
                c.ell(cx + (t - 0.5) * r * 2.5, cy - sin(t * PI) * r * 0.42 - hq * r * 0.1, rr * 1.25, rr * 0.8, col)
            }
            c.ell(cx - r * 0.25, cy - r * 0.5, r * 0.8, r * 0.2, Col(0xffffff, (wx >= 2 ? 0.12 : 0.3) * (1 - dark)))
            // at sunrise and sunset the bellies catch pink and the tops go gold; at night a moonlit rim
            let ch = g.hour()
            let warm = max(clampD(1 - abs(ch - 7) / 1.3, 0, 1), clampD(1 - abs(ch - 17.3) / 1.3, 0, 1))
            if warm > 0 { c.ell(cx, cy + r * 0.18, r * 1.7, r * 0.34, Col(0xff8a6a, 0.38 * warm)); c.ell(cx - r * 0.2, cy - r * 0.42, r * 1.1, r * 0.22, Col(0xffd080, 0.35 * warm)) }
            if dark > 0.6 { c.ell(cx + r * 0.3, cy - r * 0.46, r * 0.9, r * 0.14, Col(0xdfe6ff, 0.18 * dark)) }
            // on grey days some clouds trail virga: rain that dries up before it reaches the desert
            if wx == 2 && hashN(d + 350) < 0.5 {
                for q in 0..<9 {
                    let vx = cx - r * 1.2 + Double(q) * r * 0.3
                    let vl = r * (0.8 + hashN(d * 3 + Double(q) + 360) * 0.9)
                    c.seg(vx, cy + r * 0.3, vx - vl * 0.25, cy + r * 0.3 + vl, 0.7, Col(0x7a808c, 0.16 * (1 - dark * 0.7)))
                }
            }
        }
        // high, thin cirrus drifting slowly the other way
        if wx < 2 {
            for i in 0..<4 {
                let d = Double(i)
                let sx = (hashN(d + 350) * (W + 300) - NOW * 1.2 - cam * 0.02).truncatingRemainder(dividingBy: W + 300)
                let x0 = sx < 0 ? sx + W + 300 - 150 : sx - 150
                let y0 = GY * (0.05 + hashN(d + 360) * 0.14)
                for q in 0..<3 { c.ell(x0 + Double(q) * 26, y0 + Double(q) * 1.6, 34, 1.1, Col(0xffffff, 0.2 * (1 - dark * 0.8))) }
            }
        }
    }
    private func rain() {
        for i in 0..<140 {
            let d = Double(i)
            let x = (hashN(d + 500) * (W + 40) + NOW * 30).truncatingRemainder(dividingBy: W + 40) - 20
            let y = (hashN(d + 510) * H + NOW * (220 + hashN(d + 520) * 80)).truncatingRemainder(dividingBy: H)
            c.seg(x, y, x - 2, y + 7, 0.5, Col(0xc8d4e4, 0.45))
        }
        c.R(0, GY, W, H - GY, Col(0x3a3440, 0.18))
        // grey curtains of rain walking across the far flats, and the wet ground shining back at the sky
        for q in 0..<4 {
            let vq = Double(q)
            let vx = (hashN(vq + 570) * (W + 200) + NOW * 3).truncatingRemainder(dividingBy: W + 200) - 100
            c.poly(Col(0x5a6478, 0.1), [vx, GY * 0.25, vx + 50, GY * 0.25, vx + 30, GY, vx - 26, GY])
        }
        c.vfill(0, GY, W, 8, [(0, Col(0xc8d4e4, 0.18)), (1, Col(0xc8d4e4, 0))])
        // puddles standing on the hardpan with rings spreading on them, splashes where drops land,
        // and now and then lightning far off over the ranges
        var pn = floor(cam / 90) - 1
        while pn * 90 < cam + W + 90 {
            let pdx = pn * 90 + hashN(pn + 540) * 60 - cam
            let pdy = GY + 19 + hashN(pn + 541) * max(1, H - GY - 23)
            let pw = 9 + hashN(pn + 542) * 10
            c.ell(pdx, pdy, pw, pw * 0.16, Col(0x6a7a8c, 0.5))
            c.ell(pdx - pw * 0.2, pdy - pw * 0.03, pw * 0.5, pw * 0.05, Col(0xc8d4e4, 0.35))
            let rp = (NOW * 1.3 + hashN(pn + 543)).truncatingRemainder(dividingBy: 1)
            let rid = floor(NOW * 1.3 + hashN(pn + 543))
            c.ellStroke(pdx + (hashN(pn + rid + 544) - 0.5) * pw, pdy, rp * 4, rp * 0.8, 0.25, Col(0xe8f0ff, 0.6 * (1 - rp)))
            pn += 1
        }
        for i in 0..<34 {
            let d = Double(i)
            let ph = (NOW * 3 + hashN(d + 550)).truncatingRemainder(dividingBy: 1)
            let id = floor(NOW * 3 + hashN(d + 550))
            let sx = hashN(d * 7 + id + 551) * W, sy = GY + 2 + hashN(d * 3 + id + 552) * (H - GY - 3)
            c.ellStroke(sx, sy, ph * 2.2, ph * 0.6, 0.25, Col(0xe8f0ff, 0.5 * (1 - ph)))
            if ph < 0.3 { c.seg(sx, sy, sx, sy - 1.6 * (1 - ph * 3), 0.3, Col(0xe8f0ff, 0.6)) }
        }
        let lt = (NOW + 5).truncatingRemainder(dividingBy: 11)
        if lt < 0.35 {
            let lid = floor((NOW + 5) / 11)
            let la = 1 - lt / 0.35
            var bx = W * (0.15 + hashN(lid + 560) * 0.7), by = 0.0
            while by < GY - 22 {
                let ex = bx + (hashN(lid + by + 561) - 0.5) * 11, ey = by + 8
                c.seg(bx, by, ex, ey, 0.8, Col(0xf4f0ff, 0.9 * la))
                if hashN(lid + by + 562) < 0.2 { c.seg(bx, by, bx + (hashN(lid + by + 563) - 0.5) * 22, by + 12, 0.4, Col(0xf4f0ff, 0.6 * la)) }
                bx = ex; by = ey
            }
            c.glow(bx, by, 40, Col(0xe8ecff, 0.3 * la), Col(0xe8ecff, 0))
            c.R(0, 0, W, H, Col(0xe8ecff, 0.16 * la))
        }
    }
    private func wind() {
        c.R(0, 0, W, H, Col(0xc8a070, 0.12))
        // things on the move: a grocery bag ballooning along, dry leaves spinning past
        let bgx = (NOW * 70).truncatingRemainder(dividingBy: W + 120) - 60, bgy = GY - 14 + sin(NOW * 3) * 8
        c.ell(bgx, bgy, 2.6 + sin(NOW * 9) * 0.6, 2 + cos(NOW * 7) * 0.5, Col(0xf4f4f0, 0.8)); c.seg(bgx - 2, bgy + 1.6, bgx - 4.4, bgy + 2.6 + sin(NOW * 11), 0.4, Col(0xf4f4f0, 0.7))
        for i in 0..<8 {
            let ld = Double(i)
            let lx0 = (hashN(ld + 650) * (W + 60) + NOW * (110 + ld * 14)).truncatingRemainder(dividingBy: W + 60) - 30
            let ly0 = GY - 4 - hashN(ld + 651) * 26 + sin(NOW * 5 + ld) * 4
            c.save(); c.translate(lx0, ly0); c.rotate(NOW * 8 + ld); c.R(-0.9, -0.3, 1.8, 0.6, Col(0xb8924a, 0.85)); c.restore()
        }
        // sand snaking low across the ground
        for i in 0..<18 {
            let d = Double(i)
            let gx = (hashN(d + 640) * (W + 80) + NOW * (90 + hashN(d + 641) * 60)).truncatingRemainder(dividingBy: W + 80) - 40
            let gy = GY + 3 + hashN(d + 642) * (H - GY - 5)
            c.curve(gx, gy, gx - 9, gy - 1.2 + sin(NOW * 3 + d) * 0.8, gx - 20, gy + 0.4, 0.5, Col(0xf0dcb4, 0.3))
        }
        for i in 0..<60 {
            let d = Double(i)
            let x = (hashN(d + 600) * (W + 60) + NOW * (160 + hashN(d + 610) * 120)).truncatingRemainder(dividingBy: W + 60) - 30
            let y = GY - 30 + hashN(d + 620) * (H - GY + 40)
            c.seg(x, y, x - 10 - hashN(d + 630) * 10, y + 0.6, 0.6, Col(0xe8d0a8, 0.35))
        }
        // a couple of tumbleweeds bouncing through
        for i in 0..<2 {
            let d = Double(i)
            let span = W + 120
            let x = (NOW * (70 + d * 25) + d * 200).truncatingRemainder(dividingBy: span) - 60
            let y = GY + 4 - abs(sin(NOW * 5 + d)) * 7
            let r = 4 + d * 1.5
            c.ell(x, GY + 4.8, r * 0.9, 0.9, Col(0x000000, 0.14))
            for k in 0..<6 {
                let a = NOW * 6 + Double(k) * 1.05
                c.arcStroke(x, y - r, r * (0.6 + Double(k % 3) * 0.2), a, a + 2.4, 0.5, Col(0x8a6a44, 0.9))
            }
        }
    }

    // MARK: desert life

    /// Burros, javelina, quail, roadrunners and coyotes, drifting through each place at the hours they keep.
    /// A desert bighorn, small and far off: tan body, white rump and muzzle, a ram's heavy curl or a ewe's short horns.
    private func bighorn(_ x: Double, _ y: Double, _ seed: Double, _ ram: Bool) {
        let sd = 1 - dark * 0.55
        let tan = Col(0xa8885e).shade(sd)
        let step = sin(NOW * 2 + seed)
        c.ell(x, y, 4.6, 2.4, tan)
        c.ell(x - 4, y + 0.2, 1.4, 1.6, Col(0xf0e8dc).shade(sd))
        for (lx, ph) in [(-3.0, 0.0), (-1.6, 1.0), (2.0, 0.5), (3.4, 1.5)] { c.seg(x + lx, y + 1.6, x + lx + sin(NOW * 2 + seed + ph) * 0.6, y + 5.4, 0.8, tan.shade(0.85)) }
        let hx = x + 5.2, hy = y - 2.6 + step * 0.3
        c.seg(x + 3.4, y - 0.8, hx, hy, 1.6, tan)
        c.ell(hx + 0.8, hy, 1.7, 1.1, tan); c.circ(hx + 2.2, hy + 0.4, 0.6, Col(0xf0e8dc).shade(sd))
        if ram { c.arcStroke(hx - 0.2, hy - 0.2, 1.6, PI * 0.9, PI * 2.4, 1, Col(0x7a6448).shade(sd)) } else { c.seg(hx, hy - 0.8, hx - 0.8, hy - 2.6, 0.6, Col(0x7a6448).shade(sd)) }
        // a pale belly, dark hooves, an eye, and growth ridges on the ram's curl
        c.ell(x - 0.4, y + 1.3, 3, 0.8, Col(0xf0e8dc).shade(sd))
        for lx in [-3.0, -1.6, 2.0, 3.4] { c.R(x + lx - 0.5, y + 5, 1, 0.6, Col(0x2a2018)) }
        c.circ(hx + 1, hy - 0.3, 0.28, INK)
        if ram { c.arcStroke(hx - 0.2, hy - 0.2, 1.1, PI * 0.9, PI * 2.2, 0.3, Col(0x5a4630).shade(sd)) }
    }

    private func critters(_ ar: Area) {
        // snowbirds on adult tricycles pedaling down the shoulder, a basket of groceries on the back
        if (ar == .main || ar == .tyson) && dark < 0.5 {
            for k in 0..<2 {
                let tc = (NOW * (k == 0 ? 1 : 0.8) + Double(k) * 13).truncatingRemainder(dividingBy: 29)
                if tc > 12 { continue }
                let dir: Double = k == 0 ? 1 : -1
                let tx = dir > 0 ? -20 + tc * (W + 40) / 12 : W + 20 - tc * (W + 40) / 12, tb = GY + 15 + Double(k) * 3
                let fc = [Col(0xc8281e), Col(0x2e6aa5)][k]
                c.ellStroke(tx + dir * 4, tb - 2.4, 2.4, 2.4, 0.6, Col(0x1c1a1a)); c.ellStroke(tx - dir * 4, tb - 2.4, 2.4, 2.4, 0.6, Col(0x1c1a1a)); c.ellStroke(tx - dir * 2.4, tb - 2.4, 2.4, 2.4, 0.5, Col(0x1c1a1a, 0.6))
                c.seg(tx + dir * 4, tb - 2.4, tx + dir * 1.4, tb - 8, 0.7, fc); c.seg(tx + dir * 1.4, tb - 8, tx - dir * 2, tb - 4, 0.7, fc); c.seg(tx - dir * 2, tb - 4, tx - dir * 4, tb - 2.4, 0.7, fc)
                c.R(tx - dir * 5 - 2.4, tb - 7, 4.8, 3, Col(0x9a9a98)); c.ell(tx - dir * 5, tb - 7.4, 1.4, 1, Col(0x4a9a3a))
                seated(tx, tb - 6, 700 + k, 1)
            }
        }
        if ar == .main || ar == .tyson { ravens(); return }
        let t = g.dayT
        let dusk = (t > 0.55 && t < 0.72) || t < 0.1
        let night = dark > 0.5
        let w = g.WORLD
        // desert bighorn up on the ledges in the Kofa and Castle Dome country, picking their way along and stopping to look down
        if (ar == .palms || ar == .crystal || ar == .castledome) && !night {
            let bx = W * 0.5 - cam * 0.35 + 140
            let rock = Col(0x7a5a46).shade(1 - dark * 0.6)
            c.poly(rock, [bx - 30, GY + 1, bx - 18, GY - 30, bx - 4, GY - 34, bx + 26, GY - 36, bx + 44, GY - 30, bx + 60, GY + 1])
            c.poly(rock.shade(0.85), [bx + 26, GY - 36, bx + 44, GY - 30, bx + 60, GY + 1, bx + 34, GY + 1])
            c.R(bx - 6, GY - 34.6, 48, 1.2, rock.shade(1.12))
            for k in 0..<3 { bighorn(bx + Double(k) * 13 + sin(NOW * 0.1 + Double(k)) * 3, GY - 40.4, Double(k) * 2.3, k == 0) }
        }
        // a small herd of wild burros grazing their way along
        if (ar == .dome || ar == .trail || ar == .scaddan || ar == .cibola || ar == .havasu) && !night {
            let hx = g.herdX() - 39
            for k in 0..<4 { burro(hx + Double(k) * 26 - cam, GY + 2 + Double(k % 2), Double(k) * 1.7) }
            if g.phase == .play { g.hits.append(Hit(id: 923, x: hx - cam - 14, y: GY - 22, w: 104, h: 28)) }
        }
        // javelina at dusk
        if (ar == .ltva || ar == .dome || ar == .scaddan) && dusk {
            let jx = w * 0.7 - (NOW * 9).truncatingRemainder(dividingBy: w * 0.8)
            for k in 0..<3 { javelina(jx + Double(k) * 12 - cam, GY + 3, NOW * 8 + Double(k)) }
            if g.phase == .play { g.hits.append(Hit(id: 924, x: jx - cam - 10, y: GY - 12, w: 44, h: 18)) }
        }
        // quail running in a line by day
        if !night && ar != .skoolie {
            let qx = (NOW * 22 + 420).truncatingRemainder(dividingBy: w + 600) - 300
            for k in 0..<5 { quail(qx - Double(k) * 6 - cam, GY + 6, NOW * 20 + Double(k)) }
            if g.phase == .play { g.hits.append(Hit(id: 925, x: qx - cam - 32, y: GY - 4, w: 40, h: 14)) }
        }
        // a roadrunner sprinting the road now and then
        if !night {
            let cyc = (NOW + 7).truncatingRemainder(dividingBy: 24)
            if cyc < 6 { let rrx = g.px - cam - W * 0.6 + cyc * (W * 1.2 / 6); roadrunner(rrx, GY + 8, NOW * 30); if g.phase == .play { g.hits.append(Hit(id: 920, x: rrx - 14, y: GY - 8, w: 28, h: 20)); if rrx > 20 && rrx < W - 20 && !g.overlay { g.hint("snaptip", "A roadrunner! Tap it to take its picture. Burros, quail, jackrabbits and hawks work too.") } } }
        }
        // a jackrabbit, all ears, bounding through by day
        if !night && ar != .skoolie {
            let jc = (NOW + 13).truncatingRemainder(dividingBy: 19)
            if jc < 5 { let jx = W + 30 - jc * (W + 60) / 5; jackrabbit(jx, GY + 5, NOW * 9); if g.phase == .play { g.hits.append(Hit(id: 921, x: jx - 14, y: GY - 10, w: 28, h: 20)) } }
        }
        // a chuckwalla basking on a boulder on a warm, still afternoon
        if !night && g.weather == 0 && t > 0.2 && t < 0.6 && (ar == .dome || ar == .palms || ar == .crystal || ar == .scaddan || ar == .castledome || ar == .roadrunner) {
            let kx = 760 - cam
            if kx > -30 && kx < W + 30 {
                let rk = Col(0x6a4a3a).shade(1 - dark * 0.5)
                c.poly(rk, [kx - 12, GY + 3, kx - 9, GY - 5, kx - 2, GY - 8, kx + 7, GY - 7, kx + 12, GY - 2, kx + 13, GY + 3])
                c.poly(rk.shade(1.15), [kx - 9, GY - 5, kx - 2, GY - 8, kx + 7, GY - 7, kx + 2, GY - 5])
                let puff = abs(g.px - (kx + cam)) < 40 ? 0.6 : 0.0
                c.ell(kx + 1, GY - 8.6 - puff * 0.4, 3.4, 1.1 + puff, Col(0x3a3230))
                c.ell(kx + 4.2, GY - 8.9, 1.3, 0.9, Col(0x2a2422))
                c.curve(kx - 2, GY - 8.4, kx - 6, GY - 8.2, kx - 8, GY - 6.4, 1, Col(0xc8a070))
                c.seg(kx - 1, GY - 8, kx - 2, GY - 7.2, 0.4, Col(0x2a2422)); c.seg(kx + 3, GY - 8, kx + 4, GY - 7.2, 0.4, Col(0x2a2422))
            }
        }
        // after dark: a kit fox trotting the edge of camp, big ears catching the lamplight
        if night && (ar == .ltva || ar == .scaddan || ar == .roadrunner || ar == .tysonwash || ar == .midland) {
            let fc = (NOW + 3).truncatingRemainder(dividingBy: 31)
            if fc < 9 {
                let fx = -20 + fc * (W + 40) / 9, fy = GY + 4
                let fur = Col(0x9a8a72).shade(0.7)
                let st = sin(NOW * 14)
                c.ell(fx, fy - 3, 3.4, 1.5, fur)
                c.circ(fx + 3.4, fy - 4, 1.3, fur); c.poly(fur, [fx + 2.8, fy - 4.6, fx + 2.6, fy - 7.4, fx + 3.6, fy - 5])
                c.poly(fur, [fx + 3.8, fy - 4.8, fx + 4.4, fy - 7.6, fx + 4.6, fy - 4.6]); c.seg(fx + 4.4, fy - 3.8, fx + 5.6, fy - 3.6, 0.6, fur)
                c.circ(fx + 4, fy - 4.2, 0.35, Col(0xf2e070, 0.9))
                c.curve(fx - 3.2, fy - 3.2, fx - 6, fy - 2.4, fx - 7, fy - 3.8, 0.9, fur); c.circ(fx - 7, fy - 3.8, 0.6, Col(0x1c1a1a))
                for k in 0..<4 { let lx = fx - 2 + Double(k % 2) * 3.6 + (k < 2 ? 0 : 0.6); c.seg(lx, fy - 2, lx + st * (k % 2 == 0 ? 0.8 : -0.8), fy, 0.4, fur) }
            }
            // a neighbor out with a UV flashlight; a scorpion glows blue-green in the beam
            let ux = 1180 - cam
            if ux > -20 && ux < W + 20 {
                c.poly(Col(0x9a6aff, 0.12), [ux, GY - 8, ux + 16, GY + 4, ux + 6, GY + 6])
                c.ell(ux + 9, GY + 4.6, 1.6, 0.6, Col(0x7affd0, 0.85))
                c.curve(ux + 7.6, GY + 4.4, ux + 6.4, GY + 2.6, ux + 7.8, GY + 2.2, 0.4, Col(0x7affd0, 0.85))
                c.seg(ux + 10.4, GY + 4.4, ux + 11.6, GY + 3.8, 0.3, Col(0x7affd0, 0.85)); c.seg(ux + 10.4, GY + 4.8, ux + 11.6, GY + 5.2, 0.3, Col(0x7affd0, 0.85))
                c.R(ux - 0.4, GY - 9, 0.8, 2.4, Col(0x2a2a2a)); c.circ(ux, GY - 8.6, 0.6, Col(0xb090ff))
            }
        }
        // a BLM ranger's white pickup rolling slowly through the long-term visitor areas, checking decals
        if !night && (ar == .ltva || ar == .tysonwash || ar == .midland || ar == .mulemtn || ar == .imperial) {
            let rc = (NOW + 11).truncatingRemainder(dividingBy: 47)
            if rc < 16 {
                let rx = W + 50 - rc * (W + 100) / 16, rb = GY + 12
                c.RR(rx - 14, rb - 7, 17, 5.4, 1.2, Col(0xf4f4f0)); c.RR(rx - 1, rb - 11, 10, 9, 1.6, Col(0xf4f4f0)); c.R(rx + 9, rb - 6.6, 5, 4.6, Col(0xf4f4f0))
                c.R(rx - 14, rb - 4.6, 28, 1, Col(0x3a7a4a)); c.RR(rx, rb - 10.2, 7.4, 3.4, 0.8, GLASS)
                c.R(rx + 1, rb - 11.8, 7, 0.8, Col(0x2a2a2e)); c.R(rx + 1.4, rb - 12.2, 2.4, 0.6, Col(0xff3a2a, 0.6)); c.R(rx + 5, rb - 12.2, 2.4, 0.6, Col(0x3a6aff, 0.6))
                g.text("BLM", rx - 6, rb - 4.4, 1.6, Col(0x3a7a4a), bold: true)
                wheelAt(rx - 9, rb, 2.6); wheelAt(rx + 9, rb, 2.6)
            }
        }
        // folks getting around the loop: a cyclist, and a quad going slow with the dog riding on the back
        if !night && (ar == .ltva || ar == .tysonwash || ar == .midland || ar == .roadrunner || ar == .scaddan) {
            let bc = (NOW * 0.9 + 9).truncatingRemainder(dividingBy: 23)
            if bc < 9 {
                let bx = -20 + bc * (W + 40) / 9, bb = GY + 16
                c.ellStroke(bx - 3.4, bb - 2.4, 2.4, 2.4, 0.5, Col(0x1c1a1a)); c.ellStroke(bx + 3.4, bb - 2.4, 2.4, 2.4, 0.5, Col(0x1c1a1a))
                c.seg(bx - 3.4, bb - 2.4, bx, bb - 6, 0.5, Col(0x3a8a5a)); c.seg(bx, bb - 6, bx + 3.4, bb - 2.4, 0.5, Col(0x3a8a5a)); c.seg(bx, bb - 6, bx + 2.6, bb - 7, 0.5, Col(0x3a8a5a))
                seated(bx - 0.6, bb - 6.4, 780, 1)
            }
            let qc = (NOW * 0.6 + 21).truncatingRemainder(dividingBy: 41)
            if qc < 14 {
                let qx = W + 30 - qc * (W + 60) / 14, qb = GY + 18
                c.RR(qx - 6, qb - 6, 12, 3.4, 1, Col(0x6a7a4a)); c.R(qx - 7, qb - 7.4, 4, 1, Col(0x2a2a2a)); c.R(qx + 3, qb - 7.4, 4, 1, Col(0x2a2a2a))
                wheelAt(qx - 4.4, qb, 2.6); wheelAt(qx + 4.4, qb, 2.6)
                seated(qx + 1, qb - 6, 790, 0)
                let pup = Col(0xc8a070)
                c.ell(qx - 4.6, qb - 8, 1.8, 1.1, pup); c.circ(qx - 6.4, qb - 9.2, 0.9, pup); c.ell(qx - 6.8, qb - 10.2, 0.35, 0.7, pup.shade(0.8))
            }
        }
        // the sunset walking group strung out along the road, Mondays, Wednesdays and Fridays
        if (ar == .ltva || ar == .tysonwash) && [1, 3, 5].contains(g.weekday) && t > 0.56 && t < 0.66 {
            let wc = (t - 0.56) / 0.1
            for k in 0..<6 {
                let px0 = -30 + wc * (W + 60) - Double(k) * 9
                person(px0, GY + 13 + Double(k % 2), 600 + k, 1, NOW * 7 + Double(k), true)
            }
        }
        // the lost heeler, peeking out of the brush where the flyer said
        if !g.inPast && g.xv("dogQ\(g.year)") == 1 && g.xv("dogArea") == ar.rawValue {
            if let sp = g.spots.first(where: { [SpotKind.wash, .cleanup, .rockhound, .detect, .hike, .mine, .cabin].contains($0.kind) }) {
                let dx = sp.x + 26 - cam
                if dx > -20 && dx < W + 20 {
                    creosote(dx + 3, GY + 2, 4410)
                    let fur = Col(0xc8a070).shade(1 - dark * 0.5)
                    let peek = sin(NOW * 0.9) > 0 ? 0.0 : 1.4
                    c.circ(dx - 2, GY - 3 + peek, 1.6, fur); c.ell(dx - 2.8, GY - 4.8 + peek, 0.5, 1, fur.shade(0.8)); c.ell(dx - 1.4, GY - 4.8 + peek, 0.5, 1, fur.shade(0.8))
                    c.circ(dx - 2.6, GY - 3.2 + peek, 0.3, Col(0x1c1a1a)); c.circ(dx - 3.4, GY - 2.6 + peek, 0.35, Col(0x1c1a1a))
                }
            }
        }
        // the old map's X: a little stone cairn with a rag tied on a stick
        if !g.inPast && g.xv("mapQ\(g.year)") == 1 && g.xv("mapArea") == ar.rawValue {
            if let sp = g.spots.first(where: { [SpotKind.wash, .cleanup, .rockhound, .detect, .hike, .mine, .cabin].contains($0.kind) }) {
                let mx = sp.x - 30 - cam
                if mx > -20 && mx < W + 20 {
                    for q in 0..<4 { c.ell(mx, GY - 1 - Double(q) * 2, 3 - Double(q) * 0.6, 1.2, Col(0x8a7a6a).shade(1 - dark * 0.5)) }
                    c.seg(mx, GY - 8, mx + 0.6, GY - 15, 0.4, Col(0x6a4a2a)); c.poly(Col(0xd9412e), [mx + 0.6, GY - 15, mx + 4 + sin(NOW * 3) * 0.6, GY - 14, mx + 0.6, GY - 12.6])
                }
            }
        }
        // after dark somebody on the loop points out the constellations with a green laser
        if night && (ar == .ltva || ar == .tysonwash || ar == .roadrunner) {
            let lc = (NOW + 7).truncatingRemainder(dividingBy: 23)
            if lc < 6 {
                let lx = W * 0.62, ly = GY - 2
                let a = -PI / 2 + 0.5 + sin(lc * 0.6) * 0.35
                c.seg(lx, ly, lx + cos(a) * GY, ly + sin(a) * GY, 0.4, Col(0x6aff6a, 0.45))
                c.circ(lx, ly, 0.8, Col(0x6aff6a, 0.8))
            }
        }
        // a cactus wren on top of a cholla, scolding
        if !night && (ar == .ltva || ar == .dome || ar == .scaddan || ar == .roadrunner || ar == .tysonwash) {
            let wx = 1380 - cam
            if wx > -20 && wx < W + 20 {
                cholla(wx, GY + 1, 1, 77)
                let bob = sin(NOW * 7) > 0.6 ? 0.6 : 0
                let wb = Col(0x8a6a4a).shade(1 - dark * 0.5)
                c.ell(wx + 0.4, GY - 15 - bob, 2.2, 1.4, wb)
                for k in 0..<3 { c.circ(wx - 0.4 + Double(k) * 0.9, GY - 14.4 - bob, 0.25, Col(0xf4f0e0)) }
                c.circ(wx + 2.2, GY - 16 - bob, 1, wb.shade(0.9)); c.R(wx + 1.6, GY - 16.4 - bob, 1.6, 0.3, Col(0xf4f0e0))
                c.seg(wx + 3, GY - 16 - bob, wx + 4.4, GY - 15.4 - bob, 0.35, Col(0x2a2a2a))
                c.seg(wx - 1.6, GY - 15.4 - bob, wx - 3.4, GY - 17 - bob, 0.8, wb.shade(0.8))
            }
        }
        // on the river: a bass boat or a pontoon idling by, wake spreading behind
        if !night && ar == .skoolie {
            let bc = (NOW + 5).truncatingRemainder(dividingBy: 37)
            if bc < 20 {
                let bx = -40 + bc * (W + 80) / 20, by = GY - 5
                let pontoon = g.day % 2 == 0
                if pontoon {
                    c.RR(bx - 12, by - 1.4, 24, 1.8, 0.9, Col(0xc8ccd0)); c.R(bx - 10, by - 6, 20, 4.6, Col(0xf4f1ea, 0.9)); c.R(bx - 11, by - 7, 22, 1, Col(0x2e6a8a))
                    for q in 0..<3 { seated(bx - 6 + Double(q) * 5, by - 2, 760 + q, 0.5) }
                } else {
                    c.poly(Col(0xc8281e), [bx - 9, by - 3, bx + 9, by - 3, bx + 12, by - 4.6, bx + 7, by, bx - 8, by]); c.R(bx - 9, by - 3.6, 18, 0.6, Col(0xf4f4f0))
                    c.R(bx - 11, by - 5, 2, 4, Col(0x2a2a2e)); seated(bx - 1, by - 3, 770, 0.6)
                }
                for q in 0..<4 { c.seg(bx - 14 - Double(q) * 6, by + 0.4 - Double(q) * 0.2, bx - 18 - Double(q) * 6, by + 0.4 + Double(q) * 0.4, 0.4, Col(0xffffff, 0.35 - Double(q) * 0.07)) }
            }
        }
        // far off on the hills, a dirt bike's dust plume crawling along a trail
        if !night && g.weather != 3 && (ar == .dome || ar == .scaddan || ar == .ltva || ar == .roadrunner || ar == .plomosa) {
            let dc = (NOW * 0.5 + 3).truncatingRemainder(dividingBy: 30)
            if dc < 16 {
                let dx = W * 0.15 + dc * W * 0.05, dy = GY - 30 + sin(dc * 0.6) * 2
                for q in 0..<8 { let t = Double(q) / 8; c.circ(dx - t * 22, dy - t * 3, 1.4 + t * 3, Col(0xd8c4a0, 0.28 * (1 - t))) }
                c.R(dx - 0.6, dy - 1.2, 1.4, 0.8, Col(0x2a2a2a, 0.8))
            }
        }
        // a long V of snow geese headed for the river fields, morning and evening
        if (t < 0.12 || (t > 0.58 && t < 0.7)) && g.day % 3 == 0 {
            let gc = (NOW + 17).truncatingRemainder(dividingBy: 40)
            if gc < 18 {
                let gx0 = W + 40 - gc * (W + 120) / 18, gy0 = GY * 0.28
                for k in 0..<11 {
                    let side: Double = k % 2 == 0 ? 1 : -1
                    let rank = Double((k + 1) / 2)
                    let bx = gx0 + rank * 6, by = gy0 + side * rank * 2.6
                    let fl = sin(NOW * 8 + Double(k)) * 0.8
                    c.seg(bx - 1.8, by - fl, bx, by, 0.4, Col(0xf4f4f0, 0.85)); c.seg(bx, by, bx + 1.8, by - fl, 0.4, Col(0xf4f4f0, 0.85))
                    c.circ(bx - 0.6, by, 0.35, Col(0x2a2a2a, 0.7))
                }
            }
        }
        // a red-tailed hawk circling high
        if !night && g.weather < 2 {
            let ha = NOW * 0.35
            hawk(W * 0.55 + cos(ha) * 60, GY * 0.42 + sin(ha) * 8, NOW)
            if g.phase == .play { g.hits.append(Hit(id: 922, x: W * 0.55 + cos(ha) * 60 - 14, y: GY * 0.42 + sin(ha) * 8 - 10, w: 28, h: 20)) }
        }
        // by day a Gila woodpecker works the same saguaro, tapping at a nest hole
        if !night && (ar == .ltva || ar == .dome || ar == .scaddan || ar == .roadrunner) {
            let ox = 520 - cam
            if ox > -20 && ox < W + 20 {
                saguaro(ox, GY + 1, 44, 77, SAG, true)
                let tap = sin(NOW * 14) > 0.5 ? 0.6 : 0
                c.ell(ox + 1.6 - tap * 0.3, GY - 30, 1.2, 2, Col(0x9a8a6a)); c.circ(ox + 1.2 - tap * 0.3, GY - 32, 0.9, Col(0xa8987a)); c.circ(ox + 1.3 - tap * 0.3, GY - 32.6, 0.4, Col(0xd02a2a))
                for q in 0..<3 { c.R(ox + 1.2, GY - 30.6 + Double(q) * 0.8, 1.4, 0.25, Col(0x2a2420)) }
                c.seg(ox + 0.4 - tap * 0.3, GY - 32, ox - 0.8 - tap * 0.6, GY - 31.8, 0.3, Col(0x2a2a2a))
                c.ell(ox - 0.6, GY - 26, 0.8, 1.1, Col(0x2a2420))
            }
        }
        // a great horned owl on a saguaro at night
        if night && (ar == .ltva || ar == .dome || ar == .scaddan || ar == .roadrunner) {
            let ox = 520 - cam
            if ox > -20 && ox < W + 20 {
                saguaro(ox, GY + 1, 44, 77, SAG, true)
                owl(ox, GY - 45, NOW)
            }
        }
        // tumbleweeds bounding across on a windy day, one after another
        if g.weather == 1 && ar != .main && ar != .tyson {
            for k in 0..<3 {
                let cyc = (NOW * 1.0 + Double(k) * 4.3).truncatingRemainder(dividingBy: 11)
                let tx = -20 + cyc * (W + 40) / 7
                if tx > W + 20 { continue }
                let hop = abs(sin(NOW * 3.2 + Double(k) * 2)) * 6
                let ty = GY + 4 - hop - Double(k) * 1.4
                let r = 2.6 + Double(k % 2) * 1.2
                let ang = NOW * 5 + Double(k)
                let tw = Col(0xb8a070).shade(1 - dark * 0.5)
                c.circ(tx, ty - r, r, tw.alpha(0.25))
                for q in 0..<7 {
                    let a = ang + Double(q) * 0.9
                    c.curve(tx + cos(a) * r, ty - r + sin(a) * r, tx + cos(a + 1.7) * r * 0.2, ty - r + sin(a + 1.7) * r * 0.2, tx + cos(a + 3) * r, ty - r + sin(a + 3) * r, 0.3, tw)
                }
            }
        }
        // a dust devil spinning across on windy days
        if g.weather == 1 && !night {
            let dc = (NOW + 5).truncatingRemainder(dividingBy: 26)
            if dc < 13 { dustDevil(-30 + dc * (W + 60) / 13, GY + 2) }
        }
        // a coyote trotting past at night
        if night {
            let cx = (NOW * 18).truncatingRemainder(dividingBy: w + 300) - 150
            coyote(cx - cam, GY + 4, NOW * 10)
            if g.phase == .play { g.hits.append(Hit(id: 926, x: cx - cam - 14, y: GY - 10, w: 28, h: 18)) }
        }
        // bats out at dusk, flickering after insects
        if dusk || (dark > 0.3 && dark < 0.75) {
            for k in 0..<5 {
                let bd = Double(k)
                let btx = W * (0.15 + hashN(bd + 9700) * 0.7) + sin(NOW * (1.1 + bd * 0.23) + bd * 2) * 40
                let bty = GY - 46 - hashN(bd + 9710) * 30 + sin(NOW * (2.3 + bd * 0.4) + bd) * 9
                let fl = sin(NOW * 18 + bd * 3) * 1.6
                c.poly(Col(0x1c1418, 0.85), [btx - 3.2, bty - fl, btx - 1.4, bty + 0.5, btx, bty - 0.4, btx + 1.4, bty + 0.5, btx + 3.2, bty - fl, btx, bty + 1.1])
            }
        }
        // butterflies on a still, sunny morning
        if !night && g.weather == 0 && t > 0.12 && t < 0.5 {
            for k in 0..<4 {
                let fd = Double(k)
                let fx = (hashN(fd + 9720) * w + NOW * (5 + fd)).truncatingRemainder(dividingBy: w) - cam
                if fx < -10 || fx > W + 10 { continue }
                let fy = GY - 6 - hashN(fd + 9730) * 10 + sin(NOW * 2.4 + fd * 2) * 3
                let flap = abs(sin(NOW * 14 + fd))
                let wc = [Col(0xf2a03a), Col(0xf4e06a), Col(0xf4f1ea), Col(0x8ab4f8)][k % 4]
                c.ell(fx - 0.9 * flap - 0.2, fy, 1.1 * flap + 0.2, 1.2, wc); c.ell(fx + 0.9 * flap + 0.2, fy, 1.1 * flap + 0.2, 1.2, wc)
                c.R(fx - 0.2, fy - 1, 0.4, 2, Col(0x2a1c14))
            }
        }
        // a lizard sunning on a rock, doing its push-ups
        if !night && t > 0.15 && t < 0.55 {
            var ln = floor(cam / 310) - 1
            while ln * 310 < cam + W + 310 {
                if hashN(ln + 9740) < 0.6 {
                    let lzx = ln * 310 + hashN(ln + 9741) * 250 - cam, lzy = GY + 21 + hashN(ln + 9742) * 6
                    rock(lzx, lzy, 3.2)
                    let up = max(0, sin(NOW * 5 + ln)) * (sin(NOW * 0.7 + ln) > 0.3 ? 0.8 : 0)
                    let lc = Col(0x8a7a5a)
                    c.seg(lzx - 2.6, lzy - 2.6, lzx + 1.6, lzy - 3 - up, 0.8, lc); c.seg(lzx - 2.6, lzy - 2.6, lzx - 5.4, lzy - 1.8, 0.35, lc)
                    c.circ(lzx + 2, lzy - 3.2 - up, 0.6, lc); c.seg(lzx + 1, lzy - 2.8 - up, lzx + 1.4, lzy - 1.9, 0.3, lc); c.seg(lzx - 1.6, lzy - 2.6, lzx - 1.8, lzy - 1.8, 0.3, lc)
                }
                ln += 1
            }
        }
        // moths circling the fires and lamps
        if night {
            for (li, l) in lights.prefix(5).enumerated() {
                for k in 0..<3 {
                    let md = Double(li * 3 + k)
                    let ma = NOW * (2.2 + hashN(md + 9750) * 2) + md * 2.1
                    let mr = 5 + hashN(md + 9751) * 7
                    c.circ(l.0 + cos(ma) * mr, l.1 - 2 + sin(ma * 1.3) * mr * 0.5, 0.45, Col(0xf4ecd8, 0.75))
                }
            }
        }
        ravens()
    }
    /// A black-tailed jackrabbit: lean, long hind legs, and enormous black-tipped ears.
    private func jackrabbit(_ x: Double, _ base: Double, _ ph: Double) {
        if x < -20 || x > W + 20 { return }
        let sh = 1 - dark * 0.5
        let col = Col(0x9a8a72).shade(sh), pale = Col(0xe8dcc4).shade(sh)
        let hop = abs(sin(ph)) * 5
        let air = hop > 2
        let y = base - hop
        c.ell(x, base + 0.2, 5 - hop * 0.3, 0.7 - hop * 0.05, Col(0x000000, 0.15))
        c.roundCaps(true)
        // hind leg folded when sitting, stretched back in the air
        if air { c.seg(x + 2.4, y - 3, x + 7, y - 1, 1.3, col.shade(0.86)); c.seg(x + 7, y - 1, x + 9.6, y - 0.4, 0.8, col.shade(0.86)) }
        else { c.ell(x + 2.6, y - 2.4, 2.6, 2.2, col.shade(0.9)); c.seg(x + 2, y - 0.5, x + 5.4, y - 0.4, 1, col.shade(0.86)) }
        c.ell(x, y - 4, 4.6, 2.5, col); c.ell(x, y - 2.8, 3.4, 1, pale)
        c.seg(x - 2.6, y - 3, x - 3.4 - (air ? 2 : 0), y - 0.4 + (air ? -0.6 : 0), 0.8, col.shade(0.9))
        c.ell(x - 4.4, y - 6.2, 2.1, 1.7, col); c.ell(x - 6, y - 5.6, 1, 0.8, pale)
        c.ell(x - 3.4, y - 11.2, 0.95, 4, col); c.ell(x - 3.4, y - 11, 0.42, 2.8, Col(0xd8a0a0, 0.7))
        c.ell(x - 4.9, y - 10.8, 0.95, 3.8, col.shade(0.88))
        c.circ(x - 3.4, y - 14.8, 0.75, INK); c.circ(x - 4.9, y - 14.2, 0.7, INK)
        c.circ(x - 5, y - 6.6, 0.55, Col(0x3a2a1e)); c.circ(x - 5.1, y - 6.7, 0.2, Col(0xf4f0e4)); c.circ(x - 6.8, y - 5.6, 0.25, INK)
        c.circ(x + 4.4, y - 4.6, 1.1, pale); c.circ(x + 4.6, y - 5.1, 0.6, INK)
        c.roundCaps(false)
    }
    // MARK: a thousand years ago

    /// The natural landforms only: mountains and canyon walls, without the camps and lots.
    private func pastBackground(_ ar: Area) {
        switch ar {
        case .desertbar:
            let bx = W * 0.5 + 200 - cam * 0.2
            massif([bx - 360, GY + 1, bx - 300, GY - 46, bx - 240, GY - 30, bx - 180, GY - 66, bx - 100, GY - 40, bx - 40, GY - 58, bx + 40, GY - 34, bx + 120, GY - 50, bx + 220, GY + 1], Col(0x9a5a3e).shade(1 - dark * 0.6))
        case .intaglios:
            let mx = W * 0.5 - cam * 0.15
            massif([mx - 400, GY + 1, mx - 300, GY - 36, mx - 200, GY - 28, mx - 100, GY - 50, mx, GY - 40, mx + 120, GY - 56, mx + 260, GY - 30, mx + 400, GY + 1], Col(0x7a5a52).shade(1 - dark * 0.6))
        case .crystal:
            let kx = W * 0.5 - cam * 0.18
            let kofa = Col(0x7a5a4a).shade(1 - dark * 0.6)
            massif([kx - 260, GY + 1, kx - 200, GY - 40, kx - 170, GY - 28, kx - 130, GY - 62, kx - 90, GY - 44, kx - 40, GY - 70, kx + 10, GY - 38, kx + 60, GY - 52, kx + 120, GY - 30, kx + 200, GY + 1], kofa)
        case .palms:
            canyonWall(W * 0.5 + 300 - cam * 0.3)
        default:
            break
        }
        // mesquite and ironwood bosques along the washes, thick where the town will be one day
        let par = 0.72
        var n = floor((cam * par - 60) / 70)
        while n * 70 < cam * par + W + 60 {
            if hashN(n + 4100 + Double(ar.rawValue)) < 0.55 {
                let sx = n * 70 + hashN(n + 4110) * 40 - cam * par
                if g.deep { palm(sx, GY + 1, 24 + hashN(n + 4125) * 14, n) }
                else if g.iceAge { if hashN(n + 4120) < 0.5 { juniper(sx, GY + 1, 0.8, n) } else { joshua(sx, GY + 1, 22, n + 3) } }
                else if hashN(n + 4120) < 0.6 { mesquite(sx, GY + 1, n + 4130, 0.55) } else { ironwood(sx, GY + 1, n + 4140, 0.55) }
            }
            n += 1
        }
    }


    /// A buff-ware pot, painted red in the river people's style.
    private func pot(_ x: Double, _ base: Double, _ s: Double) {
        let buff = Col(0xd8b88a).shade(1 - dark * 0.45)
        let red = Col(0x9a3a22).shade(1 - dark * 0.45)
        c.ell(x, base - 3.4 * s, 3.6 * s, 3.4 * s, buff)
        c.R(x - 1.8 * s, base - 8 * s, 3.6 * s, 2 * s, buff)
        c.seg(x - 3 * s, base - 4 * s, x - 1 * s, base - 2 * s, 0.5 * s, red)
        c.seg(x - 1 * s, base - 2 * s, x + 1 * s, base - 4.4 * s, 0.5 * s, red)
        c.seg(x + 1 * s, base - 4.4 * s, x + 3 * s, base - 2.4 * s, 0.5 * s, red)
        // the round of the pot: shadowed on one side, lit on the other, a rim lip, a band of dots, and its shadow on the ground
        c.ell(x + 0.6 * s, base + 0.2, 3.4 * s, 0.6 * s, Col(0x000000, 0.16))
        c.arcFill(x, base - 3.4 * s, 3.6 * s, -PI * 0.4, PI * 0.4, Col(0x000000, 0.12))
        c.ell(x - 1.4 * s, base - 4.6 * s, 0.8 * s, 1.4 * s, Col(0xffffff, 0.16))
        c.R(x - 2.1 * s, base - 8.4 * s, 4.2 * s, 0.6 * s, buff.shade(1.12))
        for q in 0..<5 { c.circ(x - 2 * s + Double(q) * s, base - 6.2 * s, 0.25 * s, red) }
    }

    /// One of the river people at work: rabbit-skin robe for the cold, a willow-bark skirt, long hair.
    /// pose 0 standing, 1 grinding on a metate, 2 shaping a pot, 3 a child walking
    /// A villager of 1026: cotton kilt or wrap, a woven sash, sandals, long black hair, a shell or turquoise necklace.
    private func villager(_ x: Double, _ base: Double, _ seed: Double, _ pose: Int) {
        if x < -20 || x > W + 20 { return }
        let sh = 1 - dark * 0.45
        let skin = Col(0x8a5a3a).shade(sh)
        let hair = Col(0x1a1412)
        let robe = (hashN(seed) < 0.5 ? Col(0xd8c8a8) : Col(0xb89a74)).shade(sh)
        let skirt = Col(0xc8a878).shade(sh)
        let sash = [Col(0xb5452f), Col(0x2f7f86), Col(0xc8902e)][Int(hashN(seed + 3) * 3) % 3].shade(sh)
        c.ell(x + 1, base + 0.3, 4.4, 0.6, Col(0x000000, 0.14))
        func head(_ hx: Double, _ hy: Double) {
            c.ell(hx - 1.2, hy + 1.8, 1.4, 3.4, hair)
            c.ell(hx - 0.6, hy - 0.1, 1.9, 2.2, hair)
            c.ell(hx, hy, 2.0, 2.3, skin)
            c.poly(skin, [hx + 1.7, hy - 0.3, hx + 2.5, hy + 0.7, hx + 1.6, hy + 0.9])
            c.R(hx + 0.7, hy - 0.5, 0.6, 0.6, hair); c.R(hx + 0.8, hy + 1.3, 0.8, 0.22, Col(0x6a3a2e))
            c.dome(hx - 0.2, hy - 0.5, 2.1, hair); c.R(hx - 2.1, hy - 0.9, 4.2, 0.5, sash)
        }
        if pose == 1 || pose == 2 {
            // kneeling at work: grinding at the metate, or shaping a pot
            let a = sin(NOW * 3 + seed) * 1.6
            c.ell(x, base - 2.6, 4.4, 2.8, skirt)
            c.poly(robe, [x - 3, base - 4, x - 2.6, base - 11.6, x + 2.6, base - 11.6, x + 3.4, base - 4])
            c.R(x - 3, base - 5.4, 6.4, 0.9, sash)
            c.arcStroke(x + 0.4, base - 11.4, 1.6, PI * 0.1, PI * 0.9, 0.35, Col(0x3aa8a0))
            c.roundCaps(true)
            c.seg(x + 1.6, base - 10, x + 4.4, base - 6.4, 1.4, skin); c.seg(x + 4.4, base - 6.4, x + 6.4 + a, base - 4, 1.2, skin); c.circ(x + 6.4 + a, base - 3.8, 0.8, skin)
            c.roundCaps(false)
            head(x + 0.6, base - 14.6)
            if pose == 1 {
                c.poly(Col(0x6a6460).shade(1 - dark * 0.4), [x + 4, base, x + 13, base, x + 12, base - 2.4, x + 5, base - 3])
                c.RR(x + 5 + a, base - 4.6, 4, 1.6, 0.8, Col(0x8a8480)); c.ell(x + 9, base - 2.8, 2.6, 0.5, Col(0xe8dcb8, 0.8))
            } else {
                pot(x + 8, base, 1)
            }
            return
        }
        let k = pose == 3 ? 0.7 : 1.0
        let sw = pose == 3 ? sin(NOW * 5 + seed) * 1.2 : sin(NOW * 5 + seed) * 0.0
        c.ell(x, base + 0.4, 3.6 * k, 0.9, Col(0x000000, 0.18))
        c.roundCaps(true)
        for (lx, a) in [(-1.0, sw), (1.0, -sw)] {
            c.seg(x + lx * k, base - 9 * k, x + lx * k + a * 0.5, base - 4.4 * k, 1.7 * k, skin); c.seg(x + lx * k + a * 0.5, base - 4.4 * k, x + lx * k + a, base - 0.5, 1.4 * k, skin)
            c.ell(x + lx * k + a + 0.6, base - 0.3, 1.4 * k, 0.6 * k, Col(0x7a5a3a))
        }
        c.roundCaps(false)
        c.poly(skirt, [x - 2.8 * k, base - 14 * k, x + 2.8 * k, base - 14 * k, x + 3.6 * k, base - 7 * k, x - 3.6 * k, base - 7 * k])
        for f in 0..<5 { let fx = x - 3.2 * k + Double(f) * 1.6 * k; c.seg(fx, base - 7 * k, fx, base - 6 * k, 0.4, skirt.shade(0.8)) }
        c.R(x - 3.4 * k, base - 8.4 * k, 6.8 * k, 0.5 * k, sash.alpha(0.8))
        c.poly(robe, [x - 2.6 * k, base - 20.4 * k, x - 1.6 * k, base - 21.4 * k, x + 1.6 * k, base - 21.4 * k, x + 2.6 * k, base - 20.4 * k, x + 2.4 * k, base - 13.6 * k, x - 2.4 * k, base - 13.6 * k])
        c.R(x - 2.6 * k, base - 14.6 * k, 5.2 * k, 1.1 * k, sash); c.R(x + 1.4 * k, base - 13.6 * k, 0.9 * k, 3 * k, sash)
        c.arcStroke(x + 0.4 * k, base - 21 * k, 1.6 * k, PI * 0.1, PI * 0.9, 0.35 * k, Col(0x3aa8a0))
        c.roundCaps(true)
        c.seg(x, base - 20.4 * k, x + 2.2 * k - sw * 0.6, base - 17 * k, 1.5 * k, skin); c.seg(x + 2.2 * k - sw * 0.6, base - 17 * k, x + 2.8 * k - sw, base - 13.8 * k, 1.2 * k, skin); c.circ(x + 2.8 * k - sw, base - 13.6 * k, 0.75 * k, skin)
        c.roundCaps(false)
        c.R(x - 0.4 * k, base - 22.6 * k, 1.4 * k, 1.6 * k, skin.shade(0.88))
        c.save(); c.translate(x + 0.5 * k, base - 24.4 * k); c.scale(k, k); head(0, 0); c.restore()
    }

    /// A village on the floodplain at Ehrenberg: an earth-covered winter house, a ramada, a granary, the fields resting till the floods.
    private func village(_ x: Double) {
        if x < -200 || x > W + 200 { return }
        let earth = Col(0xa8845a).shade(1 - dark * 0.5)
        let weed = Col(0xb8a070).shade(1 - dark * 0.5)
        let pole = Col(0x6a4a2e).shade(1 - dark * 0.45)
        // the fields: cleared plots with last year's stubble, waiting on the spring flood
        for k in 0..<4 {
            let fx = x - 190 + Double(k) * 30
            c.R(fx, GY + 2, 26, 6, Col(0x9a7a52, 0.6).shade(1 - dark * 0.5))
            for j in 0..<6 { c.seg(fx + 2 + Double(j) * 4, GY + 4, fx + 2 + Double(j) * 4, GY + 1.4, 0.6, Col(0xc8b070).shade(1 - dark * 0.5)) }
        }
        // the winter house: poles and arrowweed under a thick roof of sand and earth, door to the south
        c.poly(earth, [x - 90, GY + 1, x - 82, GY - 15, x - 34, GY - 17, x - 26, GY + 1])
        c.poly(earth.shade(1.08), [x - 82, GY - 15, x - 34, GY - 17, x - 40, GY - 19, x - 76, GY - 18])
        for k in 0..<5 { c.seg(x - 80 + Double(k) * 11, GY - 16, x - 81 + Double(k) * 11, GY - 19.4, 1, pole) }
        c.RR(x - 62, GY - 10, 9, 11, 1, Col(0x2a1e14))
        if dark > 0.3 { c.R(x - 61, GY - 8, 7, 8, Col(0xffa040, 0.5)); lights.append((x - 57, GY - 5, 16)) }
        // the ramada: four posts and a flat arrowweed roof for shade and work
        for k in 0..<3 { c.R(x - 12 + Double(k) * 26, GY - 22, 1.6, 22, pole) }
        c.R(x - 16, GY - 25, 60, 4, weed)
        for k in 0..<20 { c.seg(x - 15 + Double(k) * 3, GY - 21, x - 15.4 + Double(k) * 3, GY - 18.6, 0.6, weed.shade(0.85)) }
        villager(x - 4, GY + 1, 1, 1)
        villager(x + 22, GY + 1, 2, 2)
        pot(x + 36, GY + 1, 1.2)
        pot(x + 41, GY + 1, 0.8)
        // a granary basket of woven arrowweed up on a platform, full of mesquite beans and corn
        c.R(x + 60, GY - 9, 1.6, 9, pole); c.R(x + 76, GY - 9, 1.6, 9, pole)
        c.R(x + 58, GY - 10, 22, 2, pole)
        c.ell(x + 69, GY - 17, 10, 8, weed)
        for k in 0..<5 { c.seg(x + 61 + Double(k) * 4, GY - 23, x + 61 + Double(k) * 4, GY - 11, 0.5, weed.shade(0.8)) }
        c.ell(x + 69, GY - 24.4, 8, 2.2, weed.shade(1.1))
        // the cooking fire and the family around it
        fire(x + 100, GY + 3)
        pot(x + 108, GY + 3, 1)
        villager(x + 88, GY + 1, 3, 0)
        villager(x + 120, GY + 1, 4, 0)
        let walk = (NOW * 6).truncatingRemainder(dividingBy: 60)
        villager(x + 112 + (walk < 30 ? walk : 60 - walk), GY + 2, 5, 3)
        // a dog asleep by the fire
        c.ell(x + 132, GY + 1, 4, 1.8, Col(0x8a6a44).shade(1 - dark * 0.5))
        c.circ(x + 136, GY, 1.6, Col(0x8a6a44).shade(1 - dark * 0.5))
        g.text("River Village", x + 20, GY - 46, 3.8, CREAM, bold: true, plate: true)
    }

    /// Hoofed animals: kind 0 pronghorn, 1 bighorn, 2 mule deer doe, 3 mule deer buck.
    /// Pronghorn (0), desert bighorn (1), a horse (2) or a mule deer buck (3), drawn to the animal.
    private func hoofed(_ x: Double, _ base: Double, _ s: Double, _ kind: Int, _ ph: Double) {
        if x < -30 || x > W + 30 { return }
        if kind == 2 { grazer(x, base, s * 0.84, ph, false); return }
        let sh = 1 - dark * 0.5
        let coat = [Col(0xc08a50), Col(0x9a8064), Col(0x8a7a6a), Col(0x8f7c66)][kind].shade(sh)
        let dk = coat.shade(0.66)
        let white = Col(0xf2ece0).shade(sh)
        let heavy = kind == 1
        let sw = sin(NOW * 1.6 + ph)
        c.save(); c.translate(x, base); c.scale(s, s)
        c.ell(0, 0.3, 9, 0.9, Col(0x000000, 0.16))
        c.roundCaps(true)
        func leg(_ lx: Double, _ a: Double, _ col: Col) {
            c.seg(lx, -8.6, lx + a * 1.1, -4.2, heavy ? 1.7 : 1.3, col); c.seg(lx + a * 1.1, -4.2, lx + a * 2, -0.6, heavy ? 1.1 : 0.8, col); c.R(lx + a * 2 - 0.6, -0.9, 1.2, 0.9, Col(0x1c1612))
        }
        leg(-5, -sw, dk); leg(4.6, sw, dk)
        c.ell(-0.4, -10.8, 7.2, heavy ? 4 : 3.4, coat); c.ell(4.2, -11, 3.6, heavy ? 4.4 : 3.8, coat); c.ell(-5, -10.8, 3.4, 3.6, coat)
        c.ell(0, -8.8, 5.6, 1.3, kind == 0 ? white : coat.shade(1.14))
        c.ell(-7.5, -10.8, 1.1, 2.0, white)
        if kind == 3 { c.seg(-8.2, -11.6, -8.8, -8.6, 0.8, white); c.circ(-8.8, -8.4, 0.6, INK) } else { c.seg(-8, -11.6, -8.8, -9.6, 0.7, dk) }
        leg(-3.6, sw, coat); leg(6, -sw, coat)
        let graze = sin(NOW * 0.5 + ph) > 0.4
        let nx0 = 6.2, ny0 = -12.4
        let hx = graze ? 10.6 : 9.4, hy = graze ? -2.6 : -18.4
        c.curve(nx0, ny0, nx0 + 2, (ny0 + hy) / 2, hx, hy, heavy ? 3 : 2.3, coat)
        if kind == 0 { c.poly(white, [nx0 + 1, ny0 - 1.4, nx0 + 2.6, ny0 - 3.4, nx0 + 2.4, ny0 - 0.6]); c.poly(white, [nx0 + 1.6, ny0 - 3.8, nx0 + 3, ny0 - 5.4, nx0 + 3, ny0 - 3]) }
        let dip = graze ? 1.0 : 1.5
        c.seg(hx, hy, hx + 2.8, hy + dip, heavy ? 2.3 : 1.9, coat)
        c.circ(hx + 3.2, hy + dip + 0.1, 0.85, kind == 1 || kind == 3 ? white : dk)
        c.circ(hx + 3.7, hy + dip, 0.35, INK)
        c.circ(hx + 1.0, hy - 0.2, 0.36, INK)
        if kind == 0 {
            c.curve(hx - 0.2, hy - 1, hx - 0.8, hy - 4, hx + 0.6, hy - 5.6, 0.7, INK); c.seg(hx - 0.5, hy - 3.2, hx + 0.9, hy - 3.9, 0.55, INK)
            c.poly(coat.shade(0.84), [hx - 1.4, hy - 0.8, hx - 2, hy - 3, hx - 0.6, hy - 1.2])
            c.poly(INK, [hx + 0.2, hy + 0.6, hx + 1.6, hy + 1.6, hx + 0.2, hy + 1.8])
        } else if kind == 1 {
            let horn = Col(0xc8b898).shade(sh)
            c.arcStroke(hx - 1.2, hy - 0.4, 2.7, PI * 0.25, PI * 1.9, 1.5, horn)
            for q in 0..<5 { let a2 = PI * 0.4 + Double(q) * 0.42; c.seg(hx - 1.2 + cos(a2) * 2, hy - 0.4 + sin(a2) * 2, hx - 1.2 + cos(a2) * 3.4, hy - 0.4 + sin(a2) * 3.4, 0.2, horn.shade(0.7)) }
        } else {
            let ant = Col(0xd8c8a8).shade(sh)
            c.poly(coat.shade(0.84), [hx - 1.6, hy - 0.6, hx - 3.4, hy - 3.4, hx - 0.8, hy - 1.6])
            c.curve(hx - 0.2, hy - 1.2, hx - 2.4, hy - 5, hx - 0.4, hy - 8, 0.6, ant)
            c.seg(hx - 1.5, hy - 4.4, hx + 0.8, hy - 6, 0.5, ant); c.seg(hx - 1.2, hy - 6.4, hx + 1.4, hy - 8.4, 0.45, ant); c.seg(hx - 1, hy - 2.6, hx + 1.2, hy - 3.6, 0.45, ant)
        }
        c.roundCaps(false)
        c.restore()
    }

    /// A big bird riding the air: the condor shows white under its wings and a bare head.
    private func soar(_ x: Double, _ y: Double, _ span: Double, _ condor: Bool) {
        let col = Col(condor ? 0x1a1614 : 0x5a4030)
        let f = sin(NOW * 0.9) * span * 0.06
        let h = span / 2
        c.poly(col, [x - h, y - f, x - h * 0.3, y - 1.4, x, y - 2, x + h * 0.3, y - 1.4, x + h, y - f, x + h * 0.3, y + 1.6, x - h * 0.3, y + 1.6])
        if condor {
            let wh = Col(0xf0ece4, 0.8)
            c.poly(wh, [x - h * 0.85, y - f + 0.4, x - h * 0.3, y + 0.2, x - h * 0.3, y + 1.2])
            c.poly(wh, [x + h * 0.85, y - f + 0.4, x + h * 0.3, y + 0.2, x + h * 0.3, y + 1.2])
        }
        c.circ(x, y - 1.6, 1.3, condor ? Col(0xd88a6a) : col)
    }

    /// What you came to watch, drawn where you watch it.
    private func pastSight(_ arg: Int, _ x: Double) {
        let base = GY + 1
        if arg >= 200 { deepSight(arg - 200, x); return }
        if arg >= 100 { iceSight(arg - 100, x); return }
        switch arg {
        case 16:
            // tracks by day; at dusk the jaguar itself, head down at the water
            for q in 0..<5 { c.ell(x - 30 + Double(q) * 9, base + 3 + Double(q % 2), 1.2, 0.8, Col(0x6a5238, 0.7)) }
            if g.dayT >= 0.5 { cat(x + 24, base + 1, 1.1, Col(0xd8a850), false, true, true) }
        case 0:
            for k in 0..<4 { hoofed(x - 40 + Double(k) * 24, base + Double(k % 2), 0.9, 0, Double(k) * 1.3) }
        case 1:
            let rock = Col(0x7a6a5a).shade(1 - dark * 0.5)
            c.poly(rock, [x - 40, base, x - 26, base - 26, x - 4, base - 32, x + 18, base - 22, x + 36, base])
            hoofed(x - 10, base - 31, 0.8, 1, 0)
            hoofed(x + 14, base - 21, 0.7, 1, 2)
        case 2:
            let t = NOW * 0.25
            soar(x + cos(t) * 50, GY - 80 + sin(t) * 12, 26, true)
        case 3:
            let sh = Col(0x6a5a3e).shade(1 - dark * 0.5)
            c.dome(x, base - 0.6, 5.4, sh)
            c.seg(x - 3, base - 3, x + 2, base - 4.4, 0.5, sh.shade(0.7))
            c.circ(x + 6.4, base - 1.6 - abs(sin(NOW * 0.4)) * 0.8, 1.4, Col(0x8a7a5a))
        case 4:
            c.ell(x, base + 5, 46, 5, Col(0x4a7a8a, 0.85).shade(1 - dark * 0.5))
            c.dome(x - 26, base + 4, 10, Col(0x6a5030).shade(1 - dark * 0.5))
            for k in 0..<8 { let d = Double(k); c.seg(x - 34 + d * 2, base + 3, x - 30 + d * 2, base - 4, 0.6, Col(0x8a6a44)) }
            let bx = x + 10 + sin(NOW * 0.3) * 20
            c.ell(bx, base + 4, 3.4, 1.4, Col(0x5a3a22))
            c.seg(bx - 4, base + 5, bx - 12, base + 6.4, 0.5, Col(0xc8e0e8, 0.6))
            c.seg(bx - 4, base + 3.6, bx - 12, base + 2.4, 0.5, Col(0xc8e0e8, 0.6))
        case 5:
            hoofed(x - 14, base, 1, 3, 0)
            hoofed(x + 16, base + 1, 0.95, 2, 1.7)
        case 6:
            coyote(x - 12, base + 1, NOW * 3)
            coyote(x + 10, base + 2, NOW * 3 + 1.4)
        case 7:
            for k in 0..<7 { quail(x - 24 + Double(k) * 8, base + 1 + Double(k % 2), NOW * 6 + Double(k)) }
        case 8:
            for k in 0..<5 {
                let d = Double(k)
                saguaro(x - 60 + d * 30, base, 46 + hashN(d + 4300) * 30, d + 4310, SAG, true)
            }
        case 9:
            // a giant human figure scraped into the dark desert pavement, seen from close by
            c.ell(x, base + 8, 70, 7, Col(0x4a3a30).shade(1 - dark * 0.5))
            let ln = Col(0xe8d4b0).shade(1 - dark * 0.4)
            c.circ(x - 44, base + 8, 2.4, ln)
            c.seg(x - 41, base + 8, x + 20, base + 8, 1.4, ln)
            c.seg(x - 30, base + 8, x - 22, base + 4, 1, ln); c.seg(x - 30, base + 8, x - 22, base + 12, 1, ln)
            c.seg(x + 20, base + 8, x + 44, base + 5, 1, ln); c.seg(x + 20, base + 8, x + 44, base + 11, 1, ln)
        case 10:
            c.ell(x, base + 3, 18, 2.4, Col(0x5a8aa0, 0.8).shade(1 - dark * 0.5))
            palm(x - 16, base, 44, 4400)
            palm(x + 10, base, 52, 4401)
            palm(x + 28, base, 38, 4402)
        case 11:
            c.R(x - 70, base + 6, 140, 2, Col(0xe8d4b0, 0.6))
            for k in 0..<9 { let d = Double(k); c.circ(x - 60 + hashN(d + 4500) * 120, base + 5 + hashN(d + 4510) * 4, 0.9, Col(0xc89a6a)) }
            let rk = Col(0x6a5a4a).shade(1 - dark * 0.5)
            c.ell(x + 30, base, 7, 3, rk); c.ell(x + 30, base - 4, 5, 2.4, rk.shade(1.1)); c.circ(x + 30, base - 7, 2, rk)
        case 12:
            let rx = x + sin(NOW * 0.8) * 30
            let col = Col(0x6a5a44).shade(1 - dark * 0.5)
            c.seg(rx, base - 3, rx + 1, base, 0.6, col)
            c.ell(rx, base - 4, 3.6, 1.6, col)
            c.seg(rx - 3, base - 4.4, rx - 8, base - 6.4, 1, col)
            c.circ(rx + 3, base - 6, 1.2, col)
            c.seg(rx + 4, base - 6, rx + 6.4, base - 5.8, 0.5, INK)
        case 13:
            let blk = Col(0x2a2624).shade(1 - dark * 0.3)
            c.ell(x, base - 4, 16, 6, blk)
            let lz = Col(0x4a3a2e)
            c.ell(x + 2, base - 10.4, 5, 1.6 + abs(sin(NOW * 0.7)) * 0.6, lz)
            c.seg(x - 2, base - 10, x - 9, base - 9.4, 1, lz)
            c.circ(x + 7, base - 10.6, 1.4, lz)
        case 14:
            let snag = Col(0x6a5a4a).shade(1 - dark * 0.5)
            c.seg(x, base, x + 2, base - 40, 2.4, snag)
            c.seg(x + 2, base - 30, x + 12, base - 38, 1.2, snag)
            let e = Col(0x4a3420)
            c.ell(x + 2, base - 44, 2.6, 4.4, e)
            c.circ(x + 2.6, base - 49, 1.8, Col(0x8a6a3a))
            soar(x - 60 + sin(NOW * 0.2) * 40, GY - 90, 16, false)
        case 15:
            c.dome(x - 10, base + 1, 7, Col(0xc8a070).shade(1 - dark * 0.5))
            c.ell(x - 10, base, 2.4, 2, Col(0x2a1e14))
            let fox = Col(0xc8a880).shade(1 - dark * 0.4)
            c.ell(x + 6, base - 3, 4, 2, fox)
            c.circ(x + 10, base - 4.6, 1.6, fox)
            c.poly(fox, [x + 9, base - 5.6, x + 9.4, base - 9, x + 10.4, base - 5.8])
            c.poly(fox, [x + 10.6, base - 5.8, x + 11.6, base - 9, x + 11.8, base - 5.4])
            c.seg(x + 2, base - 3, x - 3, base - 1, 1.4, fox)
            c.circ(x - 3.4, base - 1, 1, INK)
        default:
            break
        }
    }

    /// The wild things moving through, a thousand years ago: pronghorn on the flats, condors overhead, quail in the brush.
    private func pastWild(_ ar: Area) {
        if g.deep { deepWild(ar); return }
        if g.iceAge { iceWild(ar); return }
        ravens()
        let night = dark > 0.5
        if night { return }
        if [Area.ltva, .hijolly, .plomosa, .main, .tyson, .roadrunner, .scaddan].contains(ar) {
            let hx = (NOW * 9).truncatingRemainder(dividingBy: g.WORLD + 400) - 200
            for k in 0..<5 { hoofed(hx + Double(k) * 22 - cam, GY + 2 + Double(k % 2), 0.85, 0, Double(k) * 1.1) }
        }
        if [Area.dome, .crystal, .palms, .desertbar, .intaglios].contains(ar) {
            let t = NOW * 0.18
            soar(W * 0.6 + cos(t) * W * 0.3, GY * 0.44 + sin(t * 1.3) * 8, 24, true)
        }
        for k in 0..<5 { quail(260 + Double(k) * 7 - cam + sin(NOW * 0.3) * 20, GY + 2 + Double(k % 2), NOW * 6 + Double(k)) }
        // people on the trail: traders walking between the river and the mountains, a runner now and then
        let span = g.WORLD + 240
        let tx = (NOW * 7 + Double(ar.rawValue) * 310).truncatingRemainder(dividingBy: span) - 120
        for k in 0..<3 {
            let vx = tx - Double(k) * 13 - cam
            let bob = abs(sin(NOW * 5 + Double(k) * 1.3)) * 0.8
            villager(vx, GY + 2 - bob, 40 + Double(k) + Double(ar.rawValue), k == 1 ? 1 : 0)
            if k != 1 { c.RR(vx - 3.6, GY - 15 - bob, 3.2, 5, 1, Col(0xb8925e).shade(1 - dark * 0.45)); c.seg(vx - 2, GY - 15 - bob, vx + 0.6, GY - 19 - bob, 0.3, Col(0x6a4a2e)) }
        }
        let rx = g.WORLD - (NOW * 16 + Double(ar.rawValue) * 170).truncatingRemainder(dividingBy: span * 1.6) + 100
        villager(rx - cam, GY + 2 - abs(sin(NOW * 9)) * 1.4, 77, 0)
        // the small animals that were always here
        var n = floor((cam - 60) / 230)
        while n * 230 < cam + W + 60 {
            let hk = hashN(n * 2.3 + Double(ar.rawValue) * 5 + 9980)
            let wx = n * 230 + hk * 150
            let sx = wx - cam
            n += 1
            if wx < 80 || wx > g.WORLD - 80 { continue }
            switch Int(hk * 100) % 6 {
            case 0: jackrabbit(sx, GY + 2, NOW + wx)
            case 1: roadrunner(sx + sin(NOW * 0.4 + wx) * 30, GY + 2, NOW * 8)
            case 2: coyote(sx + sin(NOW * 0.15 + wx) * 40, GY + 3, NOW * 2)
            case 3:
                // a trail shrine: a heap of stones every traveller adds to, and a broken pot
                for q in 0..<9 { c.ell(sx - 5 + hashN(Double(q) + wx) * 10, GY + 1 - hashN(Double(q) + wx + 3) * 5, 2 - hashN(Double(q) + wx + 3) * 1, 1.1, Col(0x7a6a5e).shade(1 - dark * 0.45 + hashN(Double(q)) * 0.12)) }
                c.arcStroke(sx + 10, GY + 1.4, 2, PI, PI * 1.8, 0.5, Col(0xb8704a)); c.poly(Col(0xb8704a), [sx + 13, GY + 2, sx + 14.6, GY + 1, sx + 15, GY + 2.2])
            case 4:
                // a grinding slick worn into a flat boulder, the handstone left on it
                c.poly(Col(0x8a7a6a).shade(1 - dark * 0.45), [sx - 9, GY + 2, sx - 6, GY - 3, sx + 6, GY - 4, sx + 10, GY + 2])
                c.ell(sx, GY - 3, 4, 0.9, Col(0xb0a290).shade(1 - dark * 0.45)); c.ell(sx + 1, GY - 3.6, 1.6, 0.8, Col(0x5a4e44))
            default:
                for k in 0..<4 { quail(sx + Double(k) * 6 + sin(NOW * 0.5 + wx) * 14, GY + 2 + Double(k % 2), NOW * 6 + Double(k)) }
            }
        }
        // cooking smoke standing up from a camp somewhere off toward the hills
        let smx = g.WORLD * 0.55 - cam * 0.3 - g.WORLD * 0.1
        for q in 0..<9 {
            let u = (NOW * 0.07 + Double(q) / 9).truncatingRemainder(dividingBy: 1)
            c.circ(smx + sin(u * 5 + Double(q)) * 3 + u * 14, GY - 6 - u * 44, 1.2 + u * 4, Col(0xe8e0d8, (1 - u) * 0.3))
        }
    }

    private func hawk(_ x: Double, _ y: Double, _ t: Double) {
        let col = Col(0x5a4030)
        let f = sin(t * 1.4) * 1.2
        c.poly(col, [x - 9, y - f, x - 2, y - 1, x, y - 2, x + 2, y - 1, x + 9, y - f, x + 2, y + 1, x - 2, y + 1])
        c.poly(Col(0xb8502e), [x - 1.2, y + 1, x + 1.2, y + 1, x + 1.6, y + 3.4, x - 1.6, y + 3.4])
        // a red-tail: fingered primaries at the wingtips, a pale belly, dark bars on the rust tail, the head and a yellow bill
        for q in 0..<4 {
            let dq = Double(q)
            c.seg(x - 8.4 + dq * 0.5, y - f * (1 - dq * 0.08), x - 10.6 + dq * 0.7, y - f - 0.8 + dq * 0.7, 0.35, col)
            c.seg(x + 8.4 - dq * 0.5, y - f * (1 - dq * 0.08), x + 10.6 - dq * 0.7, y - f - 0.8 + dq * 0.7, 0.35, col)
        }
        c.ell(x, y, 1.6, 0.9, Col(0xe8d8b8))
        c.R(x - 1.4, y + 2, 2.8, 0.35, Col(0x3a2a20)); c.R(x - 1.5, y + 2.9, 3, 0.35, Col(0x3a2a20))
        c.circ(x, y - 2.2, 0.9, col); c.poly(Col(0xf2c14e), [x - 0.3, y - 3, x + 0.3, y - 3, x, y - 3.7])
    }
    private func owl(_ x: Double, _ y: Double, _ t: Double) {
        let col = Col(0x6a5a48).shade(0.6)
        c.ell(x, y, 3.2, 4.4, col)
        c.circ(x, y - 4.4, 2.8, col)
        c.poly(col, [x - 2.6, y - 6, x - 2, y - 8.4, x - 0.8, y - 6.4])
        c.poly(col, [x + 2.6, y - 6, x + 2, y - 8.4, x + 0.8, y - 6.4])
        // a great horned owl: streaked breast, pale discs round the eyes, a hooked bill, feet gripping the perch
        for q in 0..<4 { c.seg(x - 1.5 + Double(q), y - 1.6, x - 1.5 + Double(q), y + 1.8, 0.25, col.shade(1.5)) }
        c.circ(x - 1.1, y - 4.6, 1.2, col.shade(1.4)); c.circ(x + 1.1, y - 4.6, 1.2, col.shade(1.4))
        c.poly(Col(0xc8a050), [x - 0.4, y - 4, x + 0.4, y - 4, x, y - 3])
        c.R(x - 1.8, y + 4, 1.3, 0.5, Col(0xc8a050)); c.R(x + 0.5, y + 4, 1.3, 0.5, Col(0xc8a050))
        let blink = sin(t * 0.9) > 0.97
        if !blink { c.circ(x - 1.1, y - 4.6, 0.8, Col(0xffd040)); c.circ(x + 1.1, y - 4.6, 0.8, Col(0xffd040)); c.circ(x - 1.1, y - 4.6, 0.35, INK); c.circ(x + 1.1, y - 4.6, 0.35, INK) }
        if (t.truncatingRemainder(dividingBy: 9)) < 1.6 { g.text("hoo-hoo", x + 10, y - 10, 3.2, CREAM.alpha(0.6)) }
    }
    private func dustDevil(_ x: Double, _ base: Double) {
        for i in 0..<16 {
            let f = Double(i) / 15
            let r = 2 + f * 9
            let sw = sin(NOW * 6 + f * 5) * f * 5
            c.ell(x + sw, base - f * 46, r, r * 0.35, Col(0xd8bc90, 0.22 * (1 - f * 0.5)).shade(1 - dark * 0.5))
        }
        for k in 0..<5 {
            let a = NOW * 7 + Double(k) * 1.3
            c.circ(x + cos(a) * 8, base - 10 - Double(k) * 7, 0.7, Col(0x8a6a44, 0.6))
        }
        // the ring it scours on the ground, its shadow, leaves and a scrap of paper caught spinning in it
        c.ellStroke(x, base + 0.6, 12 + sin(NOW * 3) * 1.5, 2, 0.6, Col(0xc8a070, 0.4)); c.ell(x + 4, base + 1, 9, 1.2, Col(0x000000, 0.08))
        for k in 0..<6 {
            let a = NOW * 6 + Double(k) * 1.05
            let ly = base - 6 - Double(k) * 6
            c.save(); c.translate(x + cos(a) * (4 + Double(k) * 1.2), ly); c.rotate(a * 2)
            c.R(-0.8, -0.3, 1.6, 0.6, k == 3 ? Col(0xf4f1ea, 0.8) : Col(0xb8924a, 0.8)); c.restore()
        }
    }
    private func ravens() {
        if dark > 0.5 { return }
        for i in 0..<2 {
            let d = Double(i)
            let x = (NOW * (14 + d * 6) + d * 260).truncatingRemainder(dividingBy: W + 80) - 40
            let y = GY * (0.44 + d * 0.1) + sin(NOW * 0.7 + d) * 6
            let f = sin(NOW * 6 + d * 2) * 2.2
            c.seg(x - 4, y - f, x, y, 0.8, INK); c.seg(x, y, x + 4, y - f, 0.8, INK)
            // a body under the wings, a wedge of tail behind, a heavy bill ahead
            c.ell(x, y + 0.4, 1.7, 0.8, INK)
            c.poly(INK, [x - 1.2, y + 0.1, x - 3.8, y - 0.1, x - 3.6, y + 1.1, x - 1.2, y + 0.8])
            c.seg(x + 1.4, y + 0.3, x + 2.9, y + 0.5, 0.5, INK)
        }
    }
    /// A wild burro: grey with a pale muzzle and belly, long dark-tipped ears, a stiff upright mane, the dark cross
    /// over the shoulders, a tufted tail.
    private func burro(_ x: Double, _ base: Double, _ ph: Double) {
        if x < -20 || x > W + 20 { return }
        let sh = 1 - dark * 0.5
        let coat = Col(0x8a7c6e).shade(sh), dk = Col(0x4a4038).shade(sh), pale = Col(0xe8e0d4).shade(sh)
        let sw = sin(NOW * 2 + ph)
        c.save(); c.translate(x, base)
        c.ell(0, 0.3, 8, 0.9, Col(0x000000, 0.16))
        c.roundCaps(true)
        func leg(_ lx: Double, _ a: Double, _ col: Col) {
            c.seg(lx, -6.4, lx + a * 0.9, -3.2, 1.5, col); c.seg(lx + a * 0.9, -3.2, lx + a * 1.6, -0.6, 1.0, col); c.R(lx + a * 1.6 - 0.6, -0.9, 1.2, 0.9, Col(0x1c1612))
        }
        leg(-4.2, -sw, coat.shade(0.74)); leg(3.6, sw, coat.shade(0.74))
        c.curve(-6.4, -9, -8, -6.6, -7.4 + sw * 0.4, -3.6, 0.7, dk); c.circ(-7.4 + sw * 0.4, -3.2, 0.7, dk)
        c.ell(0, -8.2, 6.4, 3.2, coat); c.ell(3.6, -8.4, 3.2, 3.6, coat); c.ell(-4, -8.2, 3, 3.2, coat)
        c.ell(0, -6.2, 5, 1.2, pale)
        c.R(-5, -11.3, 8.4, 0.4, dk); c.R(2.8, -11, 0.5, 3.4, dk)
        leg(-3, sw, coat); leg(4.8, -sw, coat)
        let graze = sin(NOW * 0.6 + ph) > 0.3
        let hx = graze ? 8.6 : 7.4, hy = graze ? -2.4 : -13
        c.curve(5, -9.6, 6.6, (hy - 9.6) / 2, hx, hy, 2.6, coat)
        if !graze { for q in 0..<5 { c.seg(5 + Double(q) * 0.5, -11 - Double(q) * 0.5, 4.6 + Double(q) * 0.5, -12.2 - Double(q) * 0.5, 0.4, dk) } }
        c.seg(hx, hy, hx + 2.8, hy + 1.3, 2.2, coat); c.circ(hx + 3.2, hy + 1.5, 1.05, pale); c.circ(hx + 3.8, hy + 1.4, 0.3, INK)
        c.circ(hx + 0.9, hy - 0.2, 0.6, pale); c.circ(hx + 0.9, hy - 0.2, 0.32, INK)
        c.seg(hx - 0.6, hy - 0.8, hx - 1.6, hy - 4.6, 0.9, coat); c.seg(hx + 0.2, hy - 0.9, hx + 0.4, hy - 4.8, 0.9, coat.shade(0.9))
        c.circ(hx - 1.6, hy - 4.6, 0.45, dk); c.circ(hx + 0.4, hy - 4.8, 0.45, dk)
        c.roundCaps(false)
        c.restore()
    }
    /// A javelina: bristly, salt-and-pepper, a pale collar over the shoulders, a big wedge of a head.
    private func javelina(_ x: Double, _ base: Double, _ ph: Double) {
        if x < -12 || x > W + 12 { return }
        let sh = 1 - dark * 0.4
        let col = Col(0x443c36).shade(sh), dk = Col(0x2a2420).shade(sh)
        let sw = sin(ph) * 0.8
        c.ell(x - 0.6, base + 0.2, 5, 0.6, Col(0x000000, 0.14))
        c.roundCaps(true)
        for (lx, a) in [(-1.6, sw), (2.4, -sw), (-2.6, -sw), (1.4, sw)] { c.seg(x + lx, base - 2.6, x + lx + a, base - 0.2, 0.75, dk) }
        c.ell(x + 0.4, base - 3.9, 4.2, 2.4, col)
        for q in 0..<9 { c.seg(x - 2.6 + Double(q) * 0.8, base - 5.8, x - 2.2 + Double(q) * 0.8, base - 6.8, 0.25, dk) }
        c.seg(x - 1.4, base - 5.8, x - 2.4, base - 2.2, 0.6, Col(0xc8c0b0, 0.75))
        c.poly(col, [x - 2.6, base - 5.6, x - 6.8, base - 3.2, x - 6.6, base - 2.2, x - 2.8, base - 2])
        c.circ(x - 6.7, base - 2.7, 0.55, Col(0x8a6a5e)); c.circ(x - 4.6, base - 4.1, 0.3, Col(0x1a1614))
        c.poly(dk, [x - 3.4, base - 5.4, x - 3.2, base - 6.6, x - 2.4, base - 5.6])
        c.seg(x - 5.6, base - 2.4, x - 5.4, base - 1.7, 0.25, Col(0xf0e8d8))
        c.roundCaps(false)
    }
    /// Gambel's quail: plump, grey, a chestnut cap, a black face edged in white, and the forward-curling topknot.
    private func quail(_ x: Double, _ base: Double, _ ph: Double) {
        if x < -6 || x > W + 6 { return }
        let sh = 1 - dark * 0.4
        let grey = Col(0x7a7e88).shade(sh)
        c.ell(x, base + 0.2, 2.4, 0.5, Col(0x000000, 0.14))
        let y = base - abs(sin(ph)) * 0.6
        c.seg(x - 0.4, y - 1, x - 0.4 + sin(ph) * 0.6, base, 0.3, Col(0x4a4a4a)); c.seg(x + 0.4, y - 1, x + 0.4 - sin(ph) * 0.6, base, 0.3, Col(0x4a4a4a))
        c.ell(x, y - 2.2, 2.3, 1.7, grey); c.poly(grey, [x - 2, y - 2.6, x - 3.6, y - 1.6, x - 1.6, y - 1.2])
        c.ell(x + 0.4, y - 1.5, 1.4, 0.9, Col(0xe8dcb8).shade(sh)); c.ell(x + 0.3, y - 1.3, 0.6, 0.4, Col(0x2a2420))
        for q in 0..<3 { c.seg(x - 1.4 + Double(q) * 0.8, y - 2.4, x - 0.8 + Double(q) * 0.8, y - 1.8, 0.2, Col(0x9a6a3a).shade(sh)) }
        c.circ(x + 1.7, y - 3.7, 1.0, Col(0x2a2420)); c.arcStroke(x + 1.7, y - 3.7, 1.0, PI * 0.9, PI * 2.1, 0.22, Col(0xf4f0e4)); c.dome(x + 1.6, y - 3.9, 0.95, Col(0x8a4a2a).shade(sh))
        c.poly(Col(0x3a3430), [x + 2.6, y - 3.8, x + 3.3, y - 3.5, x + 2.6, y - 3.3])
        c.curve(x + 1.7, y - 4.8, x + 2, y - 6.2, x + 2.9, y - 5.8, 0.35, INK); c.circ(x + 2.9, y - 5.8, 0.4, INK)
    }
    /// A roadrunner at a run: long body held level, a long tail for a rudder, a shaggy crest, streaked brown and buff.
    private func roadrunner(_ x: Double, _ base: Double, _ ph: Double) {
        if x < -12 || x > W + 12 { return }
        let sh = 1 - dark * 0.4
        let col = Col(0x6a5a4a).shade(sh), buff = Col(0xd8c8a4).shade(sh)
        let sw = sin(ph) * 1.8
        // its shadow racing under it, and puffs of dust kicked up behind
        c.ell(x, base + 0.2, 4.5, 0.6, Col(0x000000, 0.14))
        for q in 0..<3 { let dq = Double(q); c.circ(x - 6 - dq * 3, base - 0.6 - dq * 0.5, 0.8 + dq * 0.5, Col(0xe8d0a8, 0.3 - dq * 0.08)) }
        c.roundCaps(true)
        c.seg(x - 0.4, base - 3, x + sw, base - 0.2, 0.45, Col(0x5a6a7a)); c.seg(x + 0.4, base - 3, x - sw, base - 0.2, 0.45, Col(0x5a6a7a))
        c.seg(x + sw, base - 0.2, x + sw + 1, base - 0.1, 0.35, Col(0x5a6a7a)); c.seg(x - sw, base - 0.2, x - sw + 1, base - 0.1, 0.35, Col(0x5a6a7a))
        c.seg(x - 2.6, base - 4.4, x - 9.6, base - 6.2 + sin(ph * 0.5) * 0.6, 1.2, col); c.seg(x - 6, base - 5.2, x - 10, base - 6.4 + sin(ph * 0.5) * 0.6, 0.5, buff)
        c.ell(x, base - 4.2, 3.4, 1.6, col); c.ell(x + 0.6, base - 3.6, 2.6, 0.9, buff)
        for q in 0..<5 { c.seg(x - 2 + Double(q) * 0.9, base - 4.9, x - 1.5 + Double(q) * 0.9, base - 3.9, 0.22, buff) }
        c.seg(x + 2.4, base - 4.6, x + 3.6, base - 5.8, 1.5, col)
        c.ell(x + 4, base - 6, 1.3, 1.05, col)
        c.seg(x + 5, base - 6, x + 7.4, base - 5.7, 0.45, Col(0x2a2420))
        for q in 0..<4 { c.seg(x + 3.4 + Double(q) * 0.3, base - 6.8, x + 2.4 + Double(q) * 0.3, base - 8.2 + Double(q) * 0.2, 0.3, Col(0x3a2e26)) }
        c.circ(x + 4.4, base - 6.2, 0.36, Col(0xf0d060)); c.circ(x + 4.45, base - 6.2, 0.18, INK); c.seg(x + 3.6, base - 6, x + 2.8, base - 5.8, 0.3, Col(0xd8684a))
        c.roundCaps(false)
    }
    private func coyote(_ x: Double, _ base: Double, _ ph: Double) {
        if x < -16 || x > W + 16 { return }
        let sh = 1 - dark * 0.5
        canid(x, base, 0.6, 0.66, ph / 3, Col(0xa88a62).shade(sh), Col(0xe0d0b0).shade(sh), Col(0x5a4634).shade(sh))
    }

    // MARK: cinematics

    /// The current shot of a cinematic, with fades between shots and a caption.
    private func cinematic() {
        g.hits.removeAll(keepingCapacity: true)
        g.texts.removeAll(keepingCapacity: true)
        let i = min(g.cineShots.count - 1, Int(g.cineT / g.SHOT))
        let u = (g.cineT - Double(i) * g.SHOT) / g.SHOT
        c.R(0, 0, W, H, Col(0x000000))
        switch g.cineShots[i] {
        case 0: shotHighway(u)
        case 1: shotWide(u)
        case 2: shotFire(u)
        case 3: shotDawn(u)
        case 4: shotNorth(u)
        default: shotSummer(u)
        }
        // letterbox, caption, fades
        c.R(0, 0, W, 14, Col(0x000000)); c.R(0, H - 14, W, 14, Col(0x000000))
        let cap = g.cineCaps[min(i, g.cineCaps.count - 1)]
        let a = clampD(min(u * 4, (1 - u) * 4), 0, 1)
        if g.cineShots[i] == 3 {
            c.vfill(0, H * 0.36 - 30, W, 60, [(0, Col(0x1c1410, 0)), (0.5, Col(0x1c1410, 0.45 * a)), (1, Col(0x1c1410, 0))])
            g.text("QUARTZSITE", W / 2, H * 0.36, 26, CREAM.alpha(a), bold: true)
            g.text(cap, W / 2, H * 0.36 + 20, 7, GOLD.alpha(a), bold: true)
        } else {
            g.text(cap, W / 2, H - 26, 7, CREAM.alpha(a), bold: true)
        }
        g.text("tap to skip", W - g.safeR - 30, 7, 4, CREAM.alpha(0.4))
        let fade = clampD(1 - min(u, 1 - u) * 6, 0, 1)
        if fade > 0 { c.R(0, 0, W, H, Col(0x000000, fade)) }
    }

    @discardableResult
    private func cineSky(_ t: Double) -> Col {
        let sk = skyAt(t)
        c.vfill(0, 0, W, H, [(0, sk.0), (1, sk.1)])
        return sk.1
    }

    /// I-10 at sunset: your rig rolls past saguaros toward the Quartzsite exit sign.
    private func shotHighway(_ u: Double) {
        let haze = cineSky(0.61)
        dark = 0.15
        c.glow(W * 0.7, GY * 0.62, 70, Col(0xffd0a0, 0.6), Col(0xffd0a0, 0))
        c.circ(W * 0.7, GY * 0.62, 9, Col(0xfff0d0))
        let pan = u * 260
        cam = pan
        ridge(0.1, 2.2, GY - 4, 50, Col.mix(Col(0x6a4a6a), haze, 0.5))
        ridge(0.3, 6.1, GY, 22, Col.mix(Col(0x5a3a3a), haze, 0.3))
        c.R(0, GY, W, H - GY, Col(0x6a4a3a))
        c.R(0, GY + 6, W, 14, Col(0x3a3634))
        var lx = -(pan * 2).truncatingRemainder(dividingBy: 26)
        while lx < W { c.R(lx, GY + 12.6, 12, 0.9, Col(0xf2c14e, 0.9)); lx += 26 }
        // saguaros sliding past in silhouette
        for k in 0..<6 {
            let d = Double(k)
            let x = (d * 120 - pan * 1.6).truncatingRemainder(dividingBy: W + 200) + (d * 120 - pan * 1.6 < 0 ? W + 200 : 0) - 60
            saguaro(x, GY + 2, 50 + hashN(d + 40) * 30, d + 41, Col(0x2a2a24), false)
        }
        // the exit sign slides in
        let sx = W * 1.1 - u * W * 0.55
        c.R(sx - 1, GY - 40, 2, 46, Col(0x8a8f96)); c.R(sx + 50, GY - 40, 2, 46, Col(0x8a8f96))
        c.RR(sx - 6, GY - 66, 64, 28, 3, Col(0xf4f4f0)); c.RR(sx - 5, GY - 65, 62, 26, 2.6, Col(0x1f6b3a))
        g.text("EXIT 17", sx + 26, GY - 58, 5.6, CREAM, bold: true)
        g.text("QUARTZSITE", sx + 26, GY - 47.4, 6, CREAM, bold: true)
        // white edge lines on the interstate, and a skein of birds crossing the sunset
        c.R(0, GY + 6.8, W, 0.5, Col(0xf4f4f0, 0.6)); c.R(0, GY + 19, W, 0.5, Col(0xf4f4f0, 0.6))
        for q in 0..<7 {
            let bq = Double(q)
            let bvx = W * 0.3 + u * 40 + bq * 7, bvy = GY * 0.3 + abs(bq - 3) * 3, fl = sin(NOW * 5 + bq) * 1.2
            c.seg(bvx - 2.2, bvy - fl, bvx, bvy, 0.5, INK.alpha(0.7)); c.seg(bvx, bvy, bvx + 2.2, bvy - fl, 0.5, INK.alpha(0.7))
        }
        let rk = g.rig == .tent ? RigKind.minivan : g.rig
        rig(rk, W * 0.42, GY + 18, g.panels, 1)
        for k in 0..<4 { let d = Double(k); c.circ(W * 0.42 - RIGS[rk.rawValue].len / 2 - 6 - d * 8, GY + 16 - d, 3 + d * 1.6, Col(0xe8c8a0, 0.25 - d * 0.05)) }
    }

    /// The whole La Posa spread out at dusk: rows and rows of rigs, saguaros and cholla glowing in front.
    private func shotWide(_ u: Double) {
        let haze = cineSky(0.63)
        dark = 0.2
        c.glow(W * 0.25, GY * 0.75, 60, Col(0xffb070, 0.55), Col(0xffb070, 0))
        cam = u * 120
        ridge(0.08, 3.3, GY - 10, 46, Col.mix(Col(0x5a4a6a), haze, 0.55))
        c.R(0, GY - 14, W, H, Col(0x8a6a4e))
        for row in 0..<4 {
            let r = Double(row)
            let s = 0.22 + r * 0.08
            let y = GY - 12 + r * 9
            var x = -40.0 - (cam * (0.3 + r * 0.2)).truncatingRemainder(dividingBy: 40)
            var k = 0.0
            while x < W + 40 {
                let kinds: [RigKind] = [.classA, .classC, .classB, .van, .skoolie, .classA]
                rig(kinds[Int(hashN(k + r * 31) * 6) % 6], x, y, 0, hashN(k + r * 7) < 0.5 ? 1 : -1, s)
                x += 34 + r * 12 + hashN(k + r * 3) * 14
                k += 1
            }
        }
        // supper fires starting up along the rows: thin smoke standing in the still air, a few windows already lit
        for q in 0..<9 {
            let sq = Double(q)
            let smx = (hashN(sq + 880) * (W + 60) - cam * 0.4).truncatingRemainder(dividingBy: W + 60)
            let smx1 = smx < 0 ? smx + W + 60 : smx
            let smy = GY - 10 + hashN(sq + 881) * 26
            c.curve(smx1, smy, smx1 + 3 + sin(NOW * 0.5 + sq) * 2, smy - 14, smx1 + 9, smy - 30, 1.2, Col(0xe8dcd0, 0.16))
            c.R(smx1 + 12, smy - 2, 1.4, 1, Col(0xffd68a, 0.9)); c.glow(smx1 + 12.7, smy - 1.5, 5, Col(0xffd68a, 0.3), Col(0xffd68a, 0))
        }
        // the foreground garden, lit gold from the low sun
        dark = 0
        for k in 0..<5 {
            let d = Double(k)
            let x = d * W / 4 + 20 - u * 30
            if k % 2 == 0 { saguaro(x, H - 10, 70 + hashN(d) * 20, d + 9, Col(0x3a5a34), true) } else { cholla(x, H - 12, 2.2, d + 5) }
        }
    }

    /// Night at camp: the fire, the chairs, the stars.
    private func shotFire(_ u: Double) {
        cineSky(0.85)
        dark = 1
        for i in 0..<120 {
            let n = Double(i)
            c.R(hashN(n + 5) * W, hashN(n + 205) * H * 0.7, 0.9, 0.9, Col(0xffffff, 0.3 + 0.6 * hashN(n + 405) * (0.6 + 0.4 * sin(NOW * 2 + n))))
        }
        // the Milky Way standing up out of the horizon, and now and then a meteor
        for i in 0..<170 {
            let n = Double(i)
            let mu = hashN(n + 610)
            let mwx = W * (0.2 + mu * 0.6) + (hashN(n + 611) - 0.5) * 46, mwy = H * 0.66 * (1 - mu) + (hashN(n + 612) - 0.5) * 30
            c.circ(mwx, mwy, 0.4 + hashN(n + 613) * 1.6, Col(0xdfe6ff, 0.05 + hashN(n + 614) * 0.07))
        }
        let mt = (NOW * 0.2).truncatingRemainder(dividingBy: 1)
        if mt < 0.1 {
            let mp = mt / 0.1
            c.seg(W * 0.7 - mp * 60, H * 0.12 + mp * 24, W * 0.7 - mp * 60 + 18, H * 0.12 + mp * 24 - 7, 0.6, Col(0xffffff, 0.8 * (1 - mp)))
        }
        c.R(0, H * 0.68, W, H, Col(0x1a1418))
        let fx = W * 0.5, fy = H * 0.78
        c.glow(fx, fy - 10, 110 + sin(NOW * 9) * 6, Col(0xffa040, 0.55), Col(0xffa040, 0))
        c.save(); c.translate(fx, fy); c.scale(3, 3)
        fire(0, 0)
        c.restore()
        c.save(); c.translate(fx - 60, fy + 10); c.scale(2.6, 2.6); person(0, 0, 1, 1, 0, false); c.restore()
        c.save(); c.translate(fx + 64, fy + 10); c.scale(2.6, 2.6); person(0, 0, 3, -1, 0, false); c.restore()
        c.save(); c.translate(W * 0.86, H * 0.68); c.scale(1.4, 1.4); rig(.classB, 0, 0, 0, -1); c.restore()
        saguaro(W * 0.12, H * 0.7, 60, 3, Col(0x0e0c10), false)
    }

    /// Dawn over a cholla garden, the sun coming up behind the title.
    private func shotDawn(_ u: Double) {
        cineSky(0.02 + u * 0.06)
        dark = 0
        let sy = GY * 0.95 - u * 30
        c.glow(W * 0.5, sy, 90, Col(0xffe0a0, 0.6), Col(0xffe0a0, 0))
        // the first rays fanning up over the ridge, and doves leaving the roost
        for q in 0..<9 {
            let ra = -PI + Double(q + 1) / 10 * PI
            c.poly(Col(0xffe0a0, 0.07), [W * 0.5, sy, W * 0.5 + cos(ra - 0.05) * W, sy + sin(ra - 0.05) * W, W * 0.5 + cos(ra + 0.05) * W, sy + sin(ra + 0.05) * W])
        }
        c.circ(W * 0.5, sy, 10, Col(0xfff2d0))
        for q in 0..<5 {
            let bq = Double(q)
            let dvx = W * 0.2 + u * 120 + bq * 11, dvy = GY * 0.5 - u * 20 + sin(bq * 2) * 6, fl = sin(NOW * 9 + bq) * 1.4
            c.seg(dvx - 2, dvy - fl, dvx, dvy, 0.5, Col(0x3a2a30, 0.8)); c.seg(dvx, dvy, dvx + 2, dvy - fl, 0.5, Col(0x3a2a30, 0.8))
        }
        ridge(0.1, 1.7, GY - 2, 40, Col(0x6a4a5a))
        c.R(0, GY, W, H - GY, Col(0x9a7454))
        for k in 0..<7 { let d = Double(k); cholla(d * W / 6 + 10, H - 8 - hashN(d) * 10, 1.8 + hashN(d + 3) * 0.8, d + 20) }
        saguaro(W * 0.15, H - 4, 90, 31, Col(0x2e4a2c), true)
        saguaro(W * 0.86, H - 4, 76, 33, Col(0x2e4a2c), true)
    }

    /// April: a line of rigs heading up Highway 95 into the sunset.
    private func shotNorth(_ u: Double) {
        let haze = cineSky(0.64)
        dark = 0.25
        ridge(0.1, 5.2, GY - 6, 44, Col.mix(Col(0x5a3a5a), haze, 0.4))
        c.R(0, GY, W, H - GY, Col(0x7a5a44))
        // the road runs away from us toward the horizon
        c.poly(Col(0x3a3634), [W * 0.46, GY, W * 0.54, GY, W * 0.9, H, W * 0.1, H])
        c.seg(W * 0.5, GY, W * 0.5, H, 0.8, Col(0xf2c14e, 0.8))
        for k in 0..<6 {
            let d = Double(k)
            let t = ((d / 6 + u * 0.25).truncatingRemainder(dividingBy: 1))
            let y = H - 22 - t * (H - 22 - GY)
            let sc = 0.15 + (1 - t) * 0.6
            let x = W * 0.5 + (1 - t) * W * 0.12
            rig([RigKind.classA, .classC, .skoolie, .classB, .van, .classA][k], x, y, 0, 1, sc)
        }
        // the sun going down where the road meets the sky, power poles marching away beside it, tail lights in the dusk
        c.glow(W * 0.5, GY - 2, 60, Col(0xffc080, 0.5), Col(0xffc080, 0)); c.arcFill(W * 0.5, GY, 8, PI, PI * 2, Col(0xfff0c8))
        for k in 0..<9 {
            let t = Double(k) / 8
            let px = W * 0.56 + (1 - t) * W * 0.36, py = GY + (1 - t) * (H - GY), ph = 6 + (1 - t) * 40
            c.R(px - 0.4 - (1 - t) * 0.6, py - ph, 0.8 + (1 - t) * 1.2, ph, Col(0x2a1e1e)); c.R(px - 2 - (1 - t) * 5, py - ph + 1, 4 + (1 - t) * 10, 0.6 + (1 - t), Col(0x2a1e1e))
        }
        c.R(W * 0.2 - 1, GY - 20, 2, 26, Col(0x8a8f96)); c.RR(W * 0.2 - 14, GY - 30, 28, 12, 2, Col(0xf4f4f0))
        g.text("95 NORTH", W * 0.2, GY - 24, 4.4, INK, bold: true)
        saguaro(W * 0.88, H, 80, 51, Col(0x2a2a24), false)
    }

    /// Summer: heat shimmer and an empty desert.
    private func shotSummer(_ u: Double) {
        cineSky(0.3)
        dark = 0
        c.glow(W * 0.5, GY * 0.25, 120, Col(0xfff8e0, 0.7), Col(0xfff8e0, 0))
        c.circ(W * 0.5, GY * 0.25, 12, Col(0xffffff))
        ridge(0.1, 8.1, GY - 4, 40, Col(0xc0a090))
        c.R(0, GY, W, H - GY, Col(0xe0c49a))
        for k in 0..<10 {
            let y = GY - 6 + Double(k) * 1.6
            c.R(0, y + sin(NOW * 6 + Double(k)) * 0.8, W, 0.6, Col(0xffffff, 0.12))
        }
        saguaro(W * 0.3, GY + 20, 64, 61, SAG, true)
        if g.rig != .tent { rig(g.rig, W * 0.66, GY + 16, g.panels, -1) }
        // the ground cracked into plates, a vulture wheeling on the thermal, a tumbleweed stuck against nothing
        for q in 0..<16 {
            let cq = Double(q)
            let ckx = hashN(cq + 700) * W, cky = GY + 6 + hashN(cq + 701) * (H - GY - 10)
            c.seg(ckx, cky, ckx + 8 + hashN(cq + 702) * 8, cky + (hashN(cq + 703) - 0.5) * 3, 0.35, Col(0xa88a62, 0.7))
            c.seg(ckx + 5, cky, ckx + 7, cky + 3 + hashN(cq + 704) * 3, 0.3, Col(0xa88a62, 0.6))
        }
        let va = NOW * 0.4
        let vx = W * 0.22 + cos(va) * 34, vy = GY * 0.34 + sin(va) * 10, vt = sin(va) * 1.6
        c.seg(vx - 7, vy - 1.6 - vt, vx, vy, 0.9, INK.alpha(0.8)); c.seg(vx, vy, vx + 7, vy - 1.6 + vt, 0.9, INK.alpha(0.8))
        c.ell(W * 0.5, GY + 30.6, 4.4, 0.8, Col(0x000000, 0.12))
        for q in 0..<7 { let ta = Double(q) / 7 * PI * 2; c.arcStroke(W * 0.5 + cos(ta) * 1.2, GY + 27 + sin(ta) * 1.2, 2.6, ta, ta + 2.4, 0.3, Col(0x8a6a44)) }
        g.text("110°", W * 0.84, GY * 0.3, 14, Col(0xd9412e, 0.85), bold: true)
    }

    /// The town's camel sculptures, each made differently: wheel rims, scrap steel, painted plate.
    private func camelSculpture(_ x: Double, _ base: Double, _ k: Int) {
        let cols: [Col] = [Col(0x7a2a1e), Col(0x5a5a5e), Col(0xc8902e), Col(0x3a6ea5), Col(0x8a6a4a), Col(0xb5452f)]
        let col = cols[k % 6].shade(1 - dark * 0.4)
        c.R(x - 12, base - 2, 24, 2, Col(0x8a8580))
        // a concrete plinth with a lit edge and a bronze plaque, weeds at its foot, the sculpture's shadow thrown across
        c.R(x - 12, base - 2, 24, 0.5, Col(0xa8a49c)); c.RR(x - 3, base - 1.5, 6, 1.1, 0.2, Col(0x8a6a2a)); c.ell(x + 3, base + 0.4, 14, 0.9, Col(0x000000, 0.14))
        for q in 0..<4 { c.seg(x - 12.6 + Double(q) * 0.5, base, x - 13.6 + Double(q) * 0.9, base - 2.4 - Double(q % 2), 0.3, Col(0xa89a5a).shade(1 - dark * 0.4)) }
        if k == 0 {
            // the Red Ghost, built of wheel rims
            c.ellStroke(x, base - 15, 8, 5, 1.2, col); c.ellStroke(x - 2, base - 21, 3.2, 3.2, 1, col)
            c.seg(x + 7, base - 17, x + 12, base - 26, 1.2, col); c.ellStroke(x + 13, base - 27, 2.6, 1.6, 1, col)
            for q in [-6.0, -3.0, 3.0, 6.0] { c.seg(x + q, base - 11, x + q, base - 2, 1, col) }
            // spokes still in the rims, and weld beads where they meet
            for q in 0..<6 { let a = Double(q) / 6 * PI; c.seg(x - cos(a) * 8, base - 15 - sin(a) * 5, x + cos(a) * 8, base - 15 + sin(a) * 5, 0.3, col.shade(0.8)) }
            c.circ(x + 7, base - 17, 0.8, col.shade(1.3)); c.circ(x - 2, base - 18, 0.8, col.shade(1.3)); c.circ(x, base - 15, 1, col.shade(0.7))
            return
        }
        let sw = 0.0
        for (lx, s0) in [(-5.0, sw), (-2.4, sw), (3.0, sw), (5.6, sw)] { c.seg(x + lx, base - 12, x + lx + s0, base - 2, 1.3, col.shade(0.85)) }
        c.ell(x, base - 15, 9, 4.6, col)
        c.ell(x - 1, base - 19.6, 4.6, 3.8, col)
        if k % 2 == 0 { c.ell(x + 3.6, base - 19, 3, 3, col) }
        c.curve(x + 8, base - 15, x + 12, base - 20, x + 12, base - 26, 2, col)
        c.ell(x + 14, base - 26.6, 3, 1.6, col)
        if k == 3 { for j in 0..<4 { c.circ(x - 5 + Double(j) * 3.4, base - 15, 1, [Col(0xf2c14e), Col(0xd9412e), Col(0xf4f1ea), Col(0x4f9a5a)][j]) } }
        // plate steel: a row of rivets, a welded seam over the back, a sheen along the top, an eye and an ear
        for q in 0..<6 { c.circ(x - 6 + Double(q) * 2.4, base - 12.4, 0.3, col.shade(0.6)) }
        c.curve(x - 8, base - 15, x, base - 17, x + 8, base - 15, 0.3, col.shade(0.7))
        c.poly(Col(0xffffff, 0.14), [x - 7, base - 17.6, x + 2, base - 19, x + 2, base - 17.6, x - 7, base - 16.4])
        c.circ(x + 14.6, base - 27, 0.4, Col(0x1c1410)); c.circ(x + 12.2, base - 28, 0.6, col.shade(0.85))
    }

    /// A medium dog trotting along, tail going.
    func dog(_ x: Double, _ base: Double, _ dir: Double, _ ph: Double, _ limp: Bool) {
        if x < -12 || x > W + 12 { return }
        let col = Col(0xa8743e).shade(1 - dark * 0.4)
        let sw = sin(ph) * 1.4
        c.roundCaps(true)
        c.seg(x - 2.6 * dir, base - 3.4, x - 2.6 * dir + sw, base, 0.9, col.shade(0.85))
        c.seg(x + 2.6 * dir, base - 3.4, x + 2.6 * dir - (limp ? 0 : sw), base - (limp ? 1 : 0), 0.9, col.shade(0.85))
        c.ell(x, base - 4.2, 3.6, 1.8, col)
        c.seg(x - 3.4 * dir, base - 4.6, x - 5.4 * dir, base - 7 + sin(ph * 2) * 1, 0.7, col)
        c.circ(x + 3.6 * dir, base - 6.2, 1.7, col)
        c.ell(x + 5 * dir, base - 5.8, 1.2, 0.8, col.shade(0.9))
        c.poly(col.shade(0.7), [x + 2.8 * dir, base - 7.4, x + 3.4 * dir, base - 9, x + 4 * dir, base - 7.2])
        // its shadow under it, and paw prints in the dust behind
        c.ell(x, base + 0.3, 5, 0.6, Col(0x000000, 0.14))
        for q in 1..<5 { c.circ(x - dir * (4 + Double(q) * 3), base + 0.5 + Double(q % 2) * 0.5, 0.35, Col(0x7a5a3a, 0.3 - Double(q) * 0.05)) }
        // a pale belly, a red collar with a tag, an eye, a wet nose, the tongue out, a light tip to the tail
        c.ell(x, base - 3.3, 2.6, 0.7, col.shade(1.2))
        c.R(x + 2.3 * dir - 0.5, base - 5.9, 1, 1.9, Col(0xc8281e)); c.circ(x + 2.5 * dir, base - 4, 0.4, Col(0xf2c14e))
        c.circ(x + 4.1 * dir, base - 6.7, 0.32, Col(0x1c1410)); c.circ(x + 6.1 * dir, base - 5.9, 0.36, Col(0x1c1410))
        c.ell(x + 5.3 * dir, base - 4.9 + abs(sin(ph * 2)) * 0.3, 0.4, 0.7, Col(0xe07a8a))
        c.circ(x - 5.4 * dir, base - 7 + sin(ph * 2) * 1, 0.5, col.shade(1.25))
        c.roundCaps(false)
        if limp { c.circ(x - 1, base - 4.4, 1, Col(0xd8d4a0)) }
    }

    private func titleOverlay() {
        c.R(0, 0, W, 13, Col(0x000000))
        c.R(0, H - 13, W, 13, Col(0x000000))
        c.vfill(0, 13, W, 70, [(0, Col(0x1c0f1c, 0.55)), (1, Col(0x1c0f1c, 0))])
        // a skein of birds heading for the roost, and once in a while a meteor falling behind the ranges
        for q in 0..<7 {
            let bq = Double(q)
            let tbx = (NOW * 9).truncatingRemainder(dividingBy: W + 160) - 80 + bq * 7, tby = H * 0.24 + abs(bq - 3) * 3.2, fl = sin(NOW * 5 + bq) * 1.3
            c.seg(tbx - 2.4, tby - fl, tbx, tby, 0.5, Col(0x1c0f1c, 0.7)); c.seg(tbx, tby, tbx + 2.4, tby - fl, 0.5, Col(0x1c0f1c, 0.7))
        }
        let tmt = (NOW * 0.11).truncatingRemainder(dividingBy: 1)
        if tmt < 0.07 {
            let mp = tmt / 0.07
            c.seg(W * 0.78 - mp * 70, H * 0.1 + mp * 26, W * 0.78 - mp * 70 + 20, H * 0.1 + mp * 26 - 7.4, 0.6, Col(0xffffff, 0.8 * (1 - mp)))
        }
        // gold dust drifting in the low sun
        for i in 0..<26 {
            let md = Double(i)
            let mx = (hashN(md + 70) * W + NOW * (4 + hashN(md + 71) * 6)).truncatingRemainder(dividingBy: W)
            let my = 20 + hashN(md + 72) * (H - 44) + sin(NOW * 0.6 + md) * 4
            c.circ(mx, my, 0.5 + hashN(md + 73) * 0.6, Col(0xffe8b0, 0.12 + 0.2 * abs(sin(NOW * 0.8 + md))))
        }
        // the name with a shadow under it, and a rule with diamonds either side of the line below
        g.text("QUARTZSITE", W / 2 + 0.9, 43.4, 27, Col(0x1c0f1c, 0.6), bold: true)
        g.text("QUARTZSITE", W / 2, 42, 27, CREAM, bold: true)
        g.text("A DESERT WINTER", W / 2, 62, 8, GOLD, bold: true)
        for sgn in [-1.0, 1.0] {
            c.R(sgn > 0 ? W / 2 + 46 : W / 2 - 80, 61.7, 34, 0.6, GOLD.alpha(0.75))
            let dx0 = W / 2 + sgn * 84
            c.poly(GOLD, [dx0 - 2.4, 62, dx0, 60, dx0 + 2.4, 62, dx0, 64])
            c.circ(W / 2 + sgn * 43, 62, 0.9, GOLD)
        }
        let cy = H - 62.0
        c.RR(W / 2 - (g.hasSave ? 102 : 60), cy + 2, g.hasSave ? 96 : 120, 22, 11, Col(0x000000, 0.35))
        if g.hasSave {
            let bw = 96.0
            c.RR(W / 2 + 6, cy + 2, bw, 22, 11, Col(0x000000, 0.3))
            c.RR(W / 2 - bw - 6, cy, bw, 22, 11, GOLD)
            c.RR(W / 2 - bw, cy + 2, bw - 12, 6, 3, Col(0xffffff, 0.3))
            g.text("Back to camp", W / 2 - bw / 2 - 6, cy + 11, 7.5, INK, bold: true)
            g.hits.append(Hit(id: 1, x: W / 2 - bw - 6, y: cy - 4, w: bw, h: 30))
            c.RR(W / 2 + 6, cy, bw, 22, 11, Col(0x1c1410, 0.7))
            g.text("New camper", W / 2 + bw / 2 + 6, cy + 11, 7.5, CREAM, bold: true)
            g.hits.append(Hit(id: 2, x: W / 2 + 6, y: cy - 4, w: bw, h: 30))
        } else {
            let bw = 120.0
            c.RR(W / 2 - bw / 2, cy, bw, 22, 11, GOLD.alpha(0.85 + 0.15 * sin(NOW * 3)))
            c.RR(W / 2 - bw / 2 + 6, cy + 2, bw - 12, 6, 3, Col(0xffffff, 0.3))
            g.text("Tap to roll in", W / 2, cy + 11, 7.5, INK, bold: true)
        }
        // three small buttons in a row along the bottom
        let names = ["Preview areas", "Send feedback"]
        let ids = [88, 69]
        let pw = 76.0, gap = 8.0
        let rx = W / 2 - (pw * 2 + gap) / 2
        for k in 0..<2 {
            let bx = rx + Double(k) * (pw + gap)
            c.RR(bx - 0.6, H - 33.6, pw + 1.2, 15.2, 7.6, CREAM.alpha(0.25))
            c.RR(bx, H - 33, pw, 14, 7, Col(0x1c1410, 0.8))
            g.text(names[k], bx + pw / 2, H - 26, 4.6, CREAM, bold: true)
            g.hits.append(Hit(id: ids[k], x: bx - 3, y: H - 37, w: pw + 6, h: 22))
        }
        if g.rulesOpen { rulesOverlay() }
        if g.previewOpen { previewOverlay() }
    }

    /// Pick any place or event to walk around in. Nothing here touches the saved game.
    private func previewOverlay() {
        g.hits.removeAll(keepingCapacity: true)
        g.texts.removeAll(keepingCapacity: true)
        c.R(0, 0, W, H, Col(0x0c0a08, 0.6))
        let x0 = g.safeL + 16, x1 = W - g.safeR - 16, y0 = 8.0, y1 = H - 8
        let paper = Col(0xeadfc4), ink = Col(0x3a2c1e)
        c.RR(x0, y0, x1 - x0, y1 - y0, 6, paper)
        g.hits.append(Hit(id: -2, x: 0, y: 0, w: W, h: H))
        g.text("PREVIEW AREAS", x0 + 10, y0 + 10, 7, ink, align: 1, bold: true)
        g.text("Look around anywhere. Your saved game is not touched.", x1 - 10, y0 + 10, 4, ink.alpha(0.7), align: 2)
        let cols = 3
        let rows = (PREVIEWS.count + cols - 1) / cols
        let cw = (x1 - x0 - 20) / Double(cols)
        let rh = min(17.5, (y1 - y0 - 30) / Double(rows))
        for (k, pv) in PREVIEWS.enumerated() {
            let bx = x0 + 10 + Double(k % cols) * cw
            let by = y0 + 21 + Double(k / cols) * rh
            let old = pv.1.hasPrefix("past")
            c.RR(bx + 1, by + 2, cw - 2, rh - 2.4, 4, Col(0x000000, 0.12))
            c.RR(bx + 1, by + 1, cw - 2, rh - 2.4, 4, old ? Col(0xd8c9a0) : Col(0xf4ecd8))
            let tx0 = bx + 3.5, ty0 = by + 3, tw0 = 15.0, th0 = rh - 6.4
            let mood = Int(hashN(Double(k) * 3.7 + 11) * 3)
            let sky: [(Double, Col)] = old ? [(0, Col(0xc8a878)), (1, Col(0xe8d0a0))] : (mood == 0 ? [(0, Col(0x5aa8e0)), (1, Col(0xbfe0f4))] : (mood == 1 ? [(0, Col(0x6a3a6a)), (1, Col(0xf2a05a))] : [(0, Col(0x141a3a)), (1, Col(0x3a3a6a))]))
            c.save(); c.clipRect(tx0, ty0, tw0, th0)
            c.vfill(tx0, ty0, tw0, th0, sky)
            c.circ(tx0 + tw0 * 0.72, ty0 + th0 * (mood == 1 && !old ? 0.62 : 0.32), 1.8, mood == 2 && !old ? Col(0xf4f0e0) : Col(0xfff0b0))
            let hk = hashN(Double(k) + 31)
            c.poly(old ? Col(0x9a7a58) : Col(0x8a5a4a), [tx0, ty0 + th0, tx0, ty0 + th0 * 0.7, tx0 + tw0 * (0.2 + hk * 0.2), ty0 + th0 * 0.42, tx0 + tw0 * 0.55, ty0 + th0 * 0.68, tx0 + tw0 * 0.8, ty0 + th0 * 0.5, tx0 + tw0, ty0 + th0 * 0.66, tx0 + tw0, ty0 + th0])
            c.R(tx0, ty0 + th0 * 0.78, tw0, th0 * 0.22, old ? Col(0xb89a6a) : Col(0xd8b078))
            c.R(tx0 + 3, ty0 + th0 * 0.5, 1, th0 * 0.32, Col(0x2a4a2a)); c.R(tx0 + 2, ty0 + th0 * 0.6, 3, 0.8, Col(0x2a4a2a))
            c.restore()
            g.text(pv.0, bx + 22, by + rh / 2 - 0.4, 4.4, ink, align: 1, bold: true)
            g.hits.append(Hit(id: 200 + k, x: bx, y: by, w: cw, h: rh))
        }
        g.text("tap outside the list to close", x0 + 10, y1 - 5, 3.4, ink.alpha(0.55), align: 1)
    }

    /// The contest's official rules, always a tap away from the title screen.
    private func rulesOverlay() {
        g.hits.removeAll(keepingCapacity: true)
        g.texts.removeAll(keepingCapacity: true)
        c.R(0, 0, W, H, Col(0x0c0a08, 0.6))
        let x0 = g.safeL + 16, x1 = W - g.safeR - 16, y0 = 8.0, y1 = H - 8
        let paper = Col(0xeadfc4), ink = Col(0x3a2c1e)
        c.RR(x0, y0, x1 - x0, y1 - y0, 6, paper)
        c.save(); c.clipRect(x0, y0, x1 - x0, 20)
        c.RR(x0, y0, x1 - x0, 26, 6, Col(0xd8a03a))
        c.vfill(x0, y0, x1 - x0, 20, [(0, Col(0xf2c860, 0.9)), (1, Col(0xc8902a, 0.9))])
        c.restore()
        c.R(x0, y0 + 19, x1 - x0, 1.2, Col(0x8a5a1a))
        // a little ribbon medal at the right of the band
        let mx = x1 - 128.0
        c.poly(Col(0x2a6a9a), [mx - 4, y0 + 6, mx - 1, y0 + 6, mx - 3, y0 + 20, mx - 6, y0 + 18])
        c.poly(Col(0xc8402e), [mx + 1, y0 + 6, mx + 4, y0 + 6, mx + 6, y0 + 18, mx + 3, y0 + 20])
        c.circ(mx, y0 + 8, 5, Col(0xf8e08a)); c.circ(mx, y0 + 8, 3.4, Col(0xd8a03a))
        g.hits.append(Hit(id: -2, x: 0, y: 0, w: W, h: H))
        g.text("CRED CONTEST: OFFICIAL RULES", x0 + 10, y0 + 10, 7, Col(0x3a2008), align: 1, bold: true)
        g.text("Your best season: \(max(g.bestSeason, g.seasonCred)) cred", x1 - 10, y0 + 10, 4.6, ink.alpha(0.75), align: 2, bold: true)
        let rules: [String] = [
            "Two prizes of 150 US dollars. Contest 1 ends January 31, 2027. Contest 2 runs February 1 to March 31, 2027. Each ends at 11:59 PM Pacific time.",
            "To win, earn the most cred in a single season. A season counts toward a contest only when it is started and scored inside that contest's dates. Your score posts to the Game Center leaderboard each game morning.",
            "Free to enter. No purchase necessary. This is a game of skill. Open to legal residents of the United States who are 18 or older. Void where prohibited. One prize per person.",
            "Ties go to the player who posted the score first. Cheating, modified copies of the game, or more than one account disqualify a player. The sponsor's decisions are final.",
            "The winner must write to bward916@gmail.com within 14 days of the contest's end and prove the Game Center account is theirs. Prizes are paid by check or PayPal. Any taxes are the winner's responsibility.",
            "Sponsor: Brian Ward, Blythe, California. Apple is not a sponsor of this contest and is not involved in it in any way."
        ]
        var ry = y0 + 24
        let discs = [Col(0xd8a03a), Col(0x3b5bdb), Col(0x3f8f6a), Col(0x8a5ad0), Col(0xc8402e), Col(0x6a5a48)]
        for (i, line) in rules.enumerated() {
            let bh = i == 1 ? 18.0 : 15.0
            c.RR(x0 + 5, ry - bh / 2, x1 - x0 - 10, bh, 3.5, Col(0xffffff, i % 2 == 0 ? 0.5 : 0.28))
            c.RR(x0 + 5, ry - bh / 2, 2.4, bh, 1.2, discs[i])
            c.circ(x0 + 15, ry, 4.6, discs[i])
            g.text("\(i + 1)", x0 + 15, ry, 4.6, CREAM, bold: true)
            g.text(line, x0 + 24, ry, 4, ink, align: 1, wrap: x1 - x0 - 56)
            let ix = x1 - 17, iy = ry
            switch i {
            case 0:
                c.poly(discs[i], [ix - 4, iy - 4.5, ix + 4, iy - 4.5, ix + 2.6, iy + 0.5, ix - 2.6, iy + 0.5]); c.R(ix - 0.8, iy + 0.5, 1.6, 2.4, discs[i]); c.R(ix - 3, iy + 2.9, 6, 1.4, discs[i])
                c.arcStroke(ix - 4, iy - 2.4, 1.8, PI * 0.5, PI * 1.5, 0.8, discs[i]); c.arcStroke(ix + 4, iy - 2.4, 1.8, -PI * 0.5, PI * 0.5, 0.8, discs[i])
            case 1:
                var sp: [Double] = []; for q in 0..<10 { let a = -PI / 2 + Double(q) * PI / 5, rr = q % 2 == 0 ? 5.0 : 2.2; sp += [ix + cos(a) * rr, iy + sin(a) * rr] }; c.poly(Col(0xf2c14e), sp)
            case 2:
                c.RR(ix - 6.5, iy - 3.4, 13, 6.8, 1.4, discs[i]); g.text("FREE", ix, iy + 0.2, 3.2, CREAM, bold: true)
            case 3:
                c.circ(ix, iy + 0.6, 4.6, discs[i]); c.circ(ix, iy + 0.6, 3.4, CREAM); c.R(ix - 1, iy - 5.4, 2, 1.6, discs[i]); c.seg(ix, iy + 0.6, ix, iy - 2, 0.7, discs[i]); c.seg(ix, iy + 0.6, ix + 1.8, iy + 1.4, 0.7, discs[i])
            case 4:
                c.RR(ix - 6, iy - 3.8, 12, 7.6, 1, discs[i]); c.seg(ix - 6, iy - 3.4, ix, iy + 0.8, 0.8, CREAM); c.seg(ix + 6, iy - 3.4, ix, iy + 0.8, 0.8, CREAM)
            default:
                c.RR(ix - 1.4, iy - 5, 2.8, 10, 1.4, Col(0x4a7a3a)); c.RR(ix - 5, iy - 2.6, 2, 4, 1, Col(0x4a7a3a)); c.R(ix - 5, iy + 0.4, 4, 1.6, Col(0x4a7a3a)); c.RR(ix + 3, iy - 3.6, 2, 4.4, 1, Col(0x4a7a3a)); c.R(ix + 1, iy - 0.4, 4, 1.6, Col(0x4a7a3a))
            }
            ry += i == 1 ? 21 : 17
        }
        c.RR(x1 - 92, y1 - 22, 82, 15, 7.5, Col(0x3b5bdb))
        g.text("Leaderboard", x1 - 51, y1 - 14.5, 5, CREAM, bold: true)
        g.hits.append(Hit(id: 84, x: x1 - 98, y: y1 - 28, w: 94, h: 26))
        g.text("tap anywhere to close", x0 + 10, y1 - 14.5, 4, ink.alpha(0.6), align: 1)
    }

    private func card(_ id: Int, _ x: Double, _ y: Double, _ w: Double, _ h: Double, _ on: Bool) {
        if on { c.glow(x + w / 2, y + h / 2, max(w, h) * 0.7, GOLD.alpha(0.22), GOLD.alpha(0)); c.RR(x - 1.5, y - 1.5, w + 3, h + 3, 6, GOLD) }
        c.RR(x, y, w, h, 5, on ? Col(0x3a2418, 0.94) : Col(0x1a1220, 0.72))
        c.R(x + 4, y + 1, w - 8, 0.8, Col(0xffffff, on ? 0.18 : 0.08))
        g.hits.append(Hit(id: id, x: x, y: y, w: w, h: h))
    }

    private func pickOverlay() {
        // nothing from the scene behind should show through or be tappable
        g.texts.removeAll(keepingCapacity: true)
        g.hits.removeAll(keepingCapacity: true)
        // dusk over the desert: the sky going from night to the last orange, a far range, saguaros and a fire glow
        c.vfill(0, 0, W, H, [(0, Col(0x14122a)), (0.42, Col(0x3a2448)), (0.7, Col(0xa8483a)), (0.86, Col(0xe08a48)), (1, Col(0x3a2216))])
        for q in 0..<40 { let d2 = Double(q) + 9900; let tw = 0.5 + 0.5 * sin(NOW * 1.5 + d2); c.circ(hashN(d2) * W, hashN(d2 + 1) * H * 0.4, 0.4 + hashN(d2 + 2) * 0.5, Col(0xffffff, 0.35 + 0.4 * tw)) }
        c.poly(Col(0x3a2232), [0, H, 0, H - 34, W * 0.1, H - 46, W * 0.2, H - 38, W * 0.32, H - 58, W * 0.42, H - 44, W * 0.55, H - 50, W * 0.66, H - 36, W * 0.8, H - 52, W * 0.9, H - 40, W, H - 46, W, H])
        c.R(0, H - 18, W, 18, Col(0x1e140e))
        for q in 0..<5 {
            let sx = W * (0.08 + Double(q) * 0.21) + hashN(Double(q) + 9950) * 30, h = 26 + hashN(Double(q) + 9960) * 18
            c.RR(sx - 2.4, H - 18 - h, 4.8, h, 2.4, Col(0x120c0a)); c.RR(sx - 10, H - 18 - h * 0.62, 3.6, h * 0.3, 1.8, Col(0x120c0a)); c.R(sx - 10, H - 18 - h * 0.34, 9, 3, Col(0x120c0a))
            if q % 2 == 0 { c.RR(sx + 6.4, H - 18 - h * 0.7, 3.6, h * 0.36, 1.8, Col(0x120c0a)); c.R(sx + 2, H - 18 - h * 0.4, 8, 3, Col(0x120c0a)) }
        }
        // a thin moon over the range, a coyote on the high point singing at it, a meteor now and then
        moonDisc(W * 0.86, H * 0.17, 5, 0.3)
        let cyx = W * 0.32, cyy = H - 58
        c.poly(Col(0x120c0a), [cyx - 5, cyy + 0.4, cyx - 4.6, cyy - 3, cyx - 1, cyy - 4, cyx + 2.4, cyy - 4.4, cyx + 3.4, cyy - 8.6, cyx + 4.4, cyy - 9.4, cyx + 4.6, cyy - 7.6, cyx + 3.8, cyy - 5.2, cyx + 3.2, cyy - 2, cyx + 3.6, cyy + 0.4, cyx + 2.6, cyy + 0.4, cyx + 1.8, cyy - 2, cyx - 3, cyy - 1.6, cyx - 3.6, cyy + 0.4])
        c.curve(cyx - 4.8, cyy - 2.8, cyx - 7.4, cyy - 2, cyx - 8.6, cyy - 0.2, 1, Col(0x120c0a))
        let pmt = (NOW * 0.14).truncatingRemainder(dividingBy: 1)
        if pmt < 0.08 { let mp = pmt / 0.08; c.seg(W * 0.6 - mp * 60, H * 0.08 + mp * 20, W * 0.6 - mp * 60 + 16, H * 0.08 + mp * 20 - 6, 0.6, Col(0xffffff, 0.8 * (1 - mp))) }
        c.R(0, 0, W, H, Col(0x0c0a14, 0.28))
        let l = g.safeL + 14
        let uw = W - g.safeL - g.safeR - 28

        g.text("HOW DO YOU ROLL?", l, 11, 6, GOLD, align: 1, bold: true)
        let cw = (uw - 8) / 2
        let lifeName = ["NOMAD", "RVER"]
        let lifeSub = ["Vans, skoolies and friends. Starts with 5 cred and a bicycle.", "A snowbird with a check coming. Starts with 100 more coins and a side-by-side."]
        for i in 0..<2 {
            let x = l + Double(i) * (cw + 8)
            card(i, x, 17, cw, 38, g.life.rawValue == i)
            rig(i == 0 ? .skoolie : .classC, x + 27, 50, i == 0 ? 1 : 0, 1, 0.42)
            g.text(lifeName[i], x + 54, 26, 8, CREAM, align: 1, bold: true)
            g.text(lifeSub[i], x + 54, 42, 4.2, CREAM.alpha(0.85), align: 1, wrap: cw - 60)
        }

        g.text("YOUR FIRST RIG", l, 66, 6, GOLD, align: 1, bold: true)
        let rw = (uw - 16) / 3
        for i in 0..<3 {
            let x = l + Double(i) * (rw + 8)
            card(10 + i, x, 72, rw, 42, g.pickRig == i)
            let cash = Int(START_CASH[i]) + (g.life == .rver ? 100 : 0)
            g.text(RIGS[START_RIGS[i].rawValue].name, x + 7, 80, 5.6, CREAM, align: 1, bold: true)
            rig(START_RIGS[i], x + 30, 109, 0, 1, 0.66)
            g.text("you start with", x + rw - 6, 95, 3.2, CREAM.alpha(0.7), align: 2)
            coin(x + rw - 27, 103, 3)
            g.text("\(cash)", x + rw - 22, 103, 6.4, GOLD, align: 1, bold: true)
        }

        g.text("YOU", l, 124, 6, GOLD, align: 1, bold: true)
        for i in 0..<4 {
            let x = l + Double(i) * 34
            card(20 + i, x, 130, 28, 38, g.look == i)
            person(x + 14, 163, i, 1, 0, false)
        }
        let bw = 112.0
        let bx = l + uw - bw
        // you, by the fire next to the rig you picked
        let px0 = l + 146, px1 = bx - 6
        if px1 - px0 > 60 {
            let gy0 = 166.0, sw = min(1.0, (px1 - px0) / 110)
            c.ell((px0 + px1) / 2, gy0 + 1, (px1 - px0) / 2, 3.4, Col(0x2a1a10, 0.8))
            let fx = px1 - 8
            c.glow(fx, gy0 - 6, 40, Col(0xffb050, 0.3 + 0.06 * sin(NOW * 9)), Col(0xffb050, 0))
            rig(START_RIGS[g.pickRig], px0 + 30 * sw, gy0, 0, 1, 0.42 * sw)
            person(fx - 14, gy0, g.look, -1, 0, false)
            fire(fx, gy0)
        }
        c.glow(bx + bw / 2, 153, 70, GOLD.alpha(0.18), GOLD.alpha(0))
        c.RR(bx, 140, bw, 26, 13, GOLD)
        g.text("Hit the road", bx + bw / 2, 153, 9, INK, bold: true)
        g.hits.append(Hit(id: 99, x: bx, y: 134, w: bw, h: 38))
    }
}

let STRIPES: [Col] = [Col(0xffffff), Col(0xc8281e), Col(0x2e5a9a), Col(0x2fa7a0), Col(0xe8782e), Col(0x6a3a8a), Col(0x3a8a4a), Col(0x1c1a1a)]
let FLAGS: [(Col, Col)] = [(Col(0xffffff), Col(0xffffff)), (Col(0xc8281e), Col(0xf4f4f0)), (Col(0xf2c14e), Col(0xb5452f)), (Col(0x2fa7a0), Col(0xf4f4f0)), (Col(0x1c1a1a), Col(0xf4f4f0)), (Col(0x8a4aa8), Col(0xf2c14e)), (Col(0x3a8a4a), Col(0xf2c14e))]
