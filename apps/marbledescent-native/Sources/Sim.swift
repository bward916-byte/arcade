import Foundation
import simd

/// Power-ups: each is earned by clearing a run, and one can be taken on a ride.
struct Perk { let name: String; let icon: String; let blurb: String; let need: Int }
let PERKS: [Perk] = [
    Perk(name: "ROCKET START", icon: "\u{1F680}", blurb: "Blast off the line at turbo speed", need: 1),
    Perk(name: "SHIELD", icon: "\u{1F6E1}", blurb: "Saves you from one wipeout", need: 3),
    Perk(name: "EXTRA TIME", icon: "\u{23F1}", blurb: "Ten more seconds on the clock", need: 6),
    Perk(name: "LONG TURBO", icon: "\u{26A1}", blurb: "Turbo rings burn almost twice as long", need: 10)
]

let GRAV: Float = 13
let DRAG0: Float = 0.30
let DRAG1: Float = 0.0015
let STEER: Float = 13
let BRAKE: Float = 11
let BLOB_R: Float = 0.42

enum Mode { case ready, play, wipe, clear, over }

/// The rules of a run: the blob sliding down the chute, the clock, and a bot that can drive it.
final class Game {
    let T: Track
    var mode: Mode = .ready
    var p = V3(0, 0, 0)
    var v = V3(0, 0, 0)
    var n = V3(0, 1, 0)
    var s: Float = 0
    var u: Float = 0
    var hint = 0
    var speed: Float = 0
    var el: Float = 0           // time on the clock since the gate dropped
    var left: Float = 0         // time left to reach the bottom
    var limit: Float = 0
    var countdown: Float = 3.2
    var wipeT: Float = 0
    var spawnT: Float = 0
    var falls = 0
    var gate = 0
    var splits: [Float] = []
    var inPatch = false
    var zone = 0                // 0 chute, 1 glass tube, 2 open panels
    private var wipeFall = false
    var perk = -1               // the power-up picked for this ride
    var shield = false          // a bubble that saves one wipeout
    var inWire = false          // carried along the wire ride
    var boostT: Float = 0       // turbo: seconds of rocket speed left
    private var boostIx = 0
    private var cooling = false
    private var graceT: Float = 0
    var wireD: Float = 0
    private var wireV: Float = 0
    private var wireFrom = V3(0, 0, 0)
    var inTube = false          // riding round the inside of a glass tube
    var theta: Float = 0        // angle round the tube: 0 the floor, pi the roof
    private var omega: Float = 0
    private var vs: Float = 0
    var streak = 0              // panels in a row taken down the centre line
    var noStreak = false
    private var panelIx = -1
    private var cave = false
    private var fallV: Float = 0
    var fastLane = false
    var scrape: Float = 0       // > 0 while grinding along a wall
    var braking = false
    var steerNow: Float = 0
    var events: [String] = []
    private var bumpCool: Float = 0
    private var lastBeep = 4

    init(_ t: Track) {
        T = t
        spawn(T.startS, 0, 0)
    }

    func spawn(_ at: Float, _ u0: Float, _ sp: Float) {
        let c = T.samp(at)
        let q = c.p + c.right * u0
        hint = Int(at)
        let g = T.ground(q.x, q.z, hint)
        p = V3(q.x, g.y, q.z); s = g.s; u = g.u
        hint = Int(g.s)
        v = V3(c.fwd.x * sp, -c.g * sp, c.fwd.z * sp)
        n = normal(p.x, p.z)
        speed = sp
    }

    func normal(_ x: Float, _ z: Float) -> V3 {
        let e: Float = 0.12
        let y0 = T.ground(x, z, hint).y
        let yx = T.ground(x + e, z, hint).y
        let yz = T.ground(x, z + e, hint).y
        return simd_normalize(V3(-(yx - y0) / e, 1, -(yz - y0) / e))
    }

    /// Skips the countdown (test shots and the title fly-through).
    func go(at: Float? = nil) {
        countdown = 0; mode = .play
        boostIx = 0; boostT = 0; cooling = false
        spawn(at ?? T.startS, 0, 8)
        shield = perk == 1
        if perk == 0 && at == nil { boostT = 2.3; events.append("boost") }
    }

    func update(_ dt: Float, _ steer: Float, _ brake: Bool) {
        var rem = min(dt, 0.05)
        while rem > 0.0001 {
            let h = min(rem, 1.0 / 120)
            step(h, steer, brake)
            rem -= h
        }
    }

    private func step(_ h: Float, _ steerIn: Float, _ brakeIn: Bool) {
        if bumpCool > 0 { bumpCool -= h }
        if scrape > 0 { scrape -= h }
        if spawnT > 0 { spawnT -= h }
        switch mode {
        case .ready:
            countdown -= h
            let b = Int(ceil(countdown))
            if b != lastBeep && b >= 1 && b <= 3 { lastBeep = b; events.append("beep") }
            if countdown <= 0 { mode = .play; v = T.samp(s).fwd * 6; events.append("go") }
            return
        case .wipe:
            wipeT -= h
            // thrown clear: he arcs through the air, bounces and rolls to a stop
            v.y -= GRAV * 1.5 * h
            p += v * h
            var land = T.terrainY(p.x, p.z)
            if !wipeFall { land = max(land, T.ground(p.x, p.z, hint).y) }
            if p.y <= land {
                p.y = land
                if v.y < -3.5 {
                    v = V3(v.x * 0.6, -v.y * 0.42, v.z * 0.6)
                    events.append("thud")
                } else {
                    let kf = max(0, 1 - 5 * h)
                    v = V3(v.x * kf, 0, v.z * kf)
                }
            }
            n = V3(0, 1, 0)
            speed = simd_length(v)
            left -= h; el += h
            if wipeT <= 0 {
                let c = T.samp(s)
                var u0: Float = 0
                if c.fk > 0.5 { u0 = -c.fs * T.halfw(c) * 0.5 }
                spawn(s, u0, 4); spawnT = 0.45; mode = .play; events.append("respawn")
            }
            return
        case .play, .clear, .over:
            break
        }
        var steer = clampf(steerIn, -1, 1), brake = brakeIn
        if mode == .play {
            el += h; left -= h
            if left <= 0 { left = 0; mode = .over; events.append("over") }
        }
        if mode != .play { steer = 0; brake = mode == .over }
        braking = brake; steerNow = steer

        // a turbo ring: a few seconds of rocket speed, and nothing can throw him out
        while boostIx < T.boosts.count && s >= T.boosts[boostIx] {
            if s < T.boosts[boostIx] + 8 && mode == .play && !inWire { boostT = perk == 3 ? 4.0 : 2.3; cooling = false; events.append("boost") }
            boostIx += 1
        }
        if let w = T.wire, !inWire, !inTube, mode == .play, s >= w.s0, s < w.s0 + 4 {
            boostT = 0; cooling = false
            inWire = true; wireD = 0; wireV = clampf(speed, 17, 30); wireFrom = p
            zone = 0; streak = 0; inPatch = false; fastLane = false
            events.append("wire")
        }
        if inWire { stepWire(h); progress(); return }
        if !inTube && T.samp(s).gl > 0.9 { enterTube() }
        if inTube { stepTube(h, steer, brake); progress(); return }

        n = normal(p.x, p.z)
        let sp = simd_length(v)
        let vh = sp > 1e-4 ? v / sp : V3(0, 0, 0)
        // gravity along the surface
        let gv = V3(0, -GRAV, 0)
        var a = gv - n * simd_dot(gv, n)
        let c = T.samp(s)
        var drag = DRAG0 + DRAG1 * sp * sp
        fastLane = c.fk > 0.3 && ((u < 0) == (c.fs < 0))
        if fastLane { drag *= 0.45 }
        if c.gl > 0.5 { drag *= 0.55 }
        let z = c.gl > 0.5 ? 1 : (c.pn > 0.5 ? 2 : 0)
        if z != zone {
            zone = z
            if z == 1 { events.append("tube") } else if z == 2 { events.append("skyway") }
        }
        if (c.cv > 0.5) != cave {
            cave = c.cv > 0.5
            events.append(cave ? "cave" : "daylight")
        }
        // a panel taken down its centre line adds to the streak and gives a push; the glowing edge ends it
        if zone == 2 && mode == .play {
            let Hp = T.halfw(c)
            if abs(u) > Hp - 0.45 && streak > 0 {
                if streak >= 3 { events.append("streakLost") }
                streak = 0
            }
            let ix = Int(s / 6)
            if ix != panelIx {
                panelIx = ix
                if abs(u) < Hp * 0.45 && !noStreak {
                    streak += 1
                    v += c.fwd * (0.5 + 0.12 * Float(min(streak, 8)))
                    events.append("streak")
                }
            }
        } else if streak != 0 {
            streak = 0
        }
        var patch = false
        for pt in T.patches where s >= pt.s0 && s <= pt.s1 && u >= pt.u0 && u <= pt.u1 { patch = true }
        if patch && !inPatch { events.append("drift") }
        inPatch = patch
        if patch { drag = drag * 1.5 + 5 }
        if s > T.finishS { drag += 4 + 0.2 * sp }
        if boostT > 0 {
            boostT -= h
            drag = 0
            if sp < 48 { a += vh * 42 }
            if boostT <= 0 { cooling = true; events.append("boostEnd") }
        } else if cooling {
            if sp > 27 { drag += 7 } else { cooling = false; graceT = 2.0 }
        } else if graceT > 0 {
            graceT -= h
        }
        if sp > 0.05 {
            a -= vh * drag
            if brake && sp > 1 { a -= vh * BRAKE }
        }
        // steering pushes sideways across the surface without changing speed
        let side = simd_cross(vh, n)
        let auth = min(1, sp / 7) * (patch ? 0.45 : 1)
        a += side * (steer * STEER * auth)
        if sp < 4 && !brake && s < T.finishS && mode == .play { a += c.fwd * 3 }
        v += a * h
        var nsp = simd_length(v)
        if mode == .over && nsp < 0.6 { v = V3(0, 0, 0); nsp = 0 }
        if s > Float(T.L) - 6 { v = V3(0, 0, 0); nsp = 0 }
        p.x += v.x * h; p.z += v.z * h
        var g = T.ground(p.x, p.z, hint)
        hint = Int(g.s)
        let H = T.halfw(g.c)
        let op: Float = boostT > 0 || cooling || graceT > 0 ? 0 : T.openness(g.c, g.u)
        let lim = H - 0.35
        if op < 0.5 && abs(g.u) > lim {
            // an ice wall: slide along it and lose a little speed
            let sg: Float = g.u > 0 ? 1 : -1
            let r = g.c.right
            let push = abs(g.u) - lim
            p.x -= r.x * sg * push; p.z -= r.z * sg * push
            let vout = (v.x * r.x + v.z * r.z) * sg
            if vout > 0 {
                v.x -= r.x * sg * vout; v.z -= r.z * sg * vout
                if vout > 2.5 && bumpCool <= 0 { events.append("bump"); bumpCool = 0.5 }
                if vout > 1 { scrape = 0.15 }
                nsp *= 1 - min(0.5, vout * 0.02)
            }
            g = T.ground(p.x, p.z, hint)
        } else if abs(g.u) > H + (g.c.pn > 0.5 ? 0.3 : 1.5) && mode == .play {
            if shield {
                // the bubble bursts and sets him back in the middle
                shield = false
                events.append("shieldPop")
                var u0: Float = 0
                if g.c.fk > 0.5 { u0 = -g.c.fs * H * 0.5 }
                spawn(g.s, u0, max(10, nsp * 0.8))
                return
            }
            wipeFall = g.c.pn > 0.5; fallV = 0
            mode = .wipe; wipeT = 1.7; falls += 1; s = g.s; u = g.u
            p.y = g.y
            v = V3(v.x * 0.8, max(4.5, nsp * 0.24), v.z * 0.8)
            events.append("wipe")
            return
        }
        // boulders in the chute
        for rk in T.rocks where abs(rk.s - g.s) < 3 {
            let dx = p.x - rk.p.x, dz = p.z - rk.p.z
            let d = sqrt(dx * dx + dz * dz)
            if d < rk.r + BLOB_R && d > 1e-4 {
                if boostT > 0 {
                    // at rocket speed he goes straight through
                    if bumpCool <= 0 { events.append("smash"); bumpCool = 0.3 }
                    continue
                }
                let nx = dx / d, nz = dz / d
                p.x = rk.p.x + nx * (rk.r + BLOB_R); p.z = rk.p.z + nz * (rk.r + BLOB_R)
                let vn = v.x * nx + v.z * nz
                if vn < 0 {
                    v.x -= 1.4 * vn * nx; v.z -= 1.4 * vn * nz
                    nsp *= 0.55
                    if bumpCool <= 0 { events.append("clack"); bumpCool = 0.4 }
                }
                if nsp < 2.5 && mode == .play {
                    let sg: Float = g.u > 0 ? -1 : 1
                    let r = g.c.right
                    v.x += r.x * sg * 2.5; v.z += r.z * sg * 2.5
                    nsp = max(nsp, 2.5)
                }
                g = T.ground(p.x, p.z, hint)
            }
        }
        p.y = g.y; s = g.s; u = g.u
        // stay on the surface and keep the speed
        n = normal(p.x, p.z)
        v -= n * simd_dot(v, n)
        let l = simd_length(v)
        if l > 1e-4 { v *= nsp / l }
        speed = nsp
        progress()
    }

    private func progress() {
        if mode == .play {
            if gate < T.gates.count && s >= T.gates[gate] { splits.append(el); gate += 1; events.append("gate") }
            if s >= T.finishS { mode = .clear; events.append("goal") }
        }
    }

    /// For test pictures: throw him out as if he had gone over the rim.
    func testWipe() {
        wipeFall = false
        mode = .wipe; wipeT = 1.7
        let r = T.samp(s).right
        v = V3(v.x + r.x * 5, 6, v.z + r.z * 5)
        events.append("wipe")
    }

    /// On the wire the marble is carried: no steering, faster downhill, slower over the top of a loop.
    private func stepWire(_ h: Float) {
        guard let w = T.wire else { inWire = false; return }
        let q = w.at(wireD)
        wireV = clampf(wireV - GRAV * 0.5 * q.t.y * h, 17, 32)
        wireD += wireV * h
        if wireD >= w.len - 0.05 {
            inWire = false
            spawn(w.s1, 0, wireV * 0.9)
            events.append("wireEnd")
            return
        }
        let r = w.at(wireD)
        p = wireFrom + (r.p - wireFrom) * sstep(0, 6, wireD)
        n = r.n
        v = r.t * wireV
        speed = wireV
        s = w.s0 + (w.s1 - w.s0) * wireD / w.len
        hint = Int(s)
        u = 0
    }

    private func enterTube() {
        let c = T.samp(s)
        let R = T.halfw(c)
        theta = asin(clampf(u / R, -0.95, 0.95))
        vs = min(34, max(2, simd_dot(v, c.fwd)))
        boostT = 0; cooling = false
        omega = simd_dot(v, c.right) / (R * max(0.3, cos(theta)))
        inTube = true
        inPatch = false; fastLane = false
        if zone != 1 { zone = 1; events.append("tube") }
    }

    /// Inside a glass tube the blob can ride all the way round: steering carries him up the wall and over the roof.
    private func stepTube(_ h: Float, _ steer: Float, _ brake: Bool) {
        var c = T.samp(s)
        let R = T.halfw(c)
        var a = GRAV * c.g - (DRAG0 + DRAG1 * vs * vs) * 0.55
        if brake && vs > 1 { a -= BRAKE }
        if vs < 4 && !brake && mode == .play { a += 3 }
        vs = max(0, vs + a * h)
        if mode == .over && vs < 0.6 { vs = 0 }
        let leaving = T.samp(s + 26).gl < 0.9
        if leaving {
            // settle back to the floor before the tube ends
            theta = atan2(sin(theta), cos(theta))
            omega += (-50 * theta - 10 * omega) * h
        } else {
            let auth = min(1, vs / 7)
            let push: Float = steer * STEER * 1.3 * auth
            let fling: Float = -c.k * vs * vs * 0.6 * cos(theta)
            let fall: Float = -GRAV * 0.55 * sin(theta)
            omega += (push + fling + fall) / R * h
            omega *= max(0, 1 - 1.2 * h)
        }
        theta += omega * h
        s += vs * h
        hint = Int(s)
        c = T.samp(s)
        let R2 = T.halfw(c)
        if c.gl <= 0.9 || s >= Float(T.L) - 8 {
            inTube = false
            let th = clampf(atan2(sin(theta), cos(theta)), -1.2, 1.2)
            let q = c.p + c.right * (R2 * sin(th))
            let g = T.ground(q.x, q.z, hint)
            p = V3(q.x, g.y, q.z); s = g.s; u = g.u
            hint = Int(g.s)
            v = c.fwd * vs + c.right * (omega * R2 * cos(th))
            n = normal(p.x, p.z)
            speed = simd_length(v)
            theta = 0; omega = 0
            return
        }
        let sn = sin(theta), ct = cos(theta)
        p = c.p + c.right * (R2 * sn) + V3(0, R2 - R2 * ct, 0)
        n = simd_normalize(V3(0, ct, 0) - c.right * sn)
        let around = c.right * ct + V3(0, sn, 0)
        v = c.fwd * vs + V3(0, -c.g * vs, 0) + around * (omega * R2)
        speed = simd_length(v)
        u = R2 * sn
    }

    private func mustBrake(_ sp: Float) -> Bool {
        var d: Float = 4
        let far = max(12, sp * 1.3)
        while d < far {
            let q = T.samp(s + d)
            let k = abs(q.k)
            if k > 0.004 && q.gl < 0.5 {
                let outer = (q.k > 0 ? q.wl : q.wr) > 0.4 || q.fk > 0.3
                let safe = sqrt((STEER * 0.55 + GRAV * 0.55) / k) * (q.pn > 0.5 ? 0.85 : 1)
                if outer && sp > safe { return true }
            }
            d += 4
        }
        return false
    }

    /// What a careful rider would do here: steering between -1 and 1, and whether to brake.
    func botInput() -> (Float, Bool) {
        let sp = speed
        if inWire { return (0, false) }
        if inTube {
            let th = atan2(sin(theta), cos(theta))
            return (clampf(-th * 1.5 - omega * 0.6, -1, 1), mustBrake(sp))
        }
        let c = T.samp(s)
        let H = T.halfw(c)
        let la = T.samp(s + clampf(sp * 0.6, 6, 26))
        var tu = clampf(la.k * 55, -0.5, 0.5) * (H - 0.8)
        if c.pn > 0.3 || la.pn > 0.3 { tu *= 0.3 }
        if la.fk > 0.15 { tu = -la.fs * T.halfw(la) * 0.52 }
        for rk in T.rocks {
            let ds = rk.s - s
            if ds > 0 && ds < max(14, sp * 1.1) && abs(rk.u - tu) < rk.r + 1.5 {
                let dir: Float = tu >= rk.u ? 1 : -1
                var cand = rk.u + (rk.r + 1.7) * dir
                if abs(cand) > T.halfw(T.samp(rk.s)) - 1.0 { cand = rk.u - (rk.r + 1.7) * dir }
                tu = cand
            }
        }
        for pt in T.patches where s < pt.s1 && pt.s0 - s < max(14, sp) {
            if tu > pt.u0 - 0.7 && tu < pt.u1 + 0.7 {
                let mid = (pt.u0 + pt.u1) / 2
                let Hp = T.halfw(T.samp(pt.s0))
                var cand = tu >= mid ? pt.u1 + 1.0 : pt.u0 - 1.0
                if abs(cand) > Hp - 1.0 { cand = tu >= mid ? pt.u0 - 1.0 : pt.u1 + 1.0 }
                tu = cand
            }
        }
        let r = c.right
        let vu = v.x * r.x + v.z * r.z
        let steer = clampf((tu - u) * 0.55 - vu * 0.28, -1, 1)
        var brake = false
        var d: Float = 4
        let far = max(12, sp * 1.3)
        while d < far {
            let q = T.samp(s + d)
            let k = abs(q.k)
            if k > 0.004 {
                let outer = (q.k > 0 ? q.wl : q.wr) > 0.4 || q.fk > 0.3
                let safe = sqrt((STEER * 0.55 + GRAV * 0.55) / k) * (q.pn > 0.5 ? 0.85 : 1)
                if outer && sp > safe { brake = true }
            }
            d += 4
        }
        return (steer, brake)
    }
}

/// How long the bot takes on a run, and how often it wipes out.
func botRun(_ def: RunDef) -> (time: Float, falls: Int, top: Float) {
    let g = Game(Track(def))
    g.left = 9999
    g.noStreak = true
    g.go()
    var top: Float = 0
    var t: Float = 0
    while g.mode != .clear && t < 600 {
        let i = g.botInput()
        g.update(1.0 / 60, i.0, i.1)
        t += 1.0 / 60
        top = max(top, g.speed)
    }
    return (g.el, g.falls, top)
}

func runBotReport() -> String {
    var out = ""
    for (k, d) in RUNS.enumerated() {
        let t = Track(d)
        let r = botRun(d)
        let lim = (r.time * runFactor(d)).rounded(.up)
        let head = "R\(k + 1) \(d.name) len=\(t.L) drop=\(Int(-t.S[t.L].p.y)) rocks=\(t.rocks.count) drifts=\(t.patches.count) boosts=\(t.boosts.count)"
        let tail = String(format: " bot=%.1fs falls=%ld top=%.0f m/s limit=%.0fs", r.time, r.falls, r.top, lim)
        out += head + tail + "\n"
    }
    return out
}
