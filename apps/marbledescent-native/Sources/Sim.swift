import Foundation
import simd

// The game rules: ball physics on the course, items, power-ups and the test bot. Mirrors the prototype.
struct Hit {
    var h: Float? = nil
    var i: Int = -1
    var s: Float = 0, u: Float = 0, yc: Float = 0
}

final class Ball {
    var x: Float = 0, y: Float = 0, z: Float = 0
    var vx: Float = 0, vy: Float = 0, vz: Float = 0
    var on = true
    var hint = 0
    var hx: Float = 0, hz: Float = 0
    var refY: Float = 0
    var s: Float = 0, u: Float = 0
    var dead: Float = 0
    var kind = ""
    var tube: Zone? = nil
    var ts: Float = 0, tsp: Float = 0
    var tu: Float = 0, tt: Float = 0, ty: Float = 0   // plunge: side offset, time falling, height at the lip
    var grip = false
    var landImpact: Float = 0     // for the squash animation, consumed by the view
    var spawnT: Float = 0
    var hold = false              // waits at the spawn point until the player steers
}

struct Crumb { var crT: Float; var gone: Bool; var goneT: Float }

enum Mode { case play, clear, over }

final class Game {
    let C: Course
    var t: Float = 0
    var crumble: [Int: Crumb] = [:]
    var resp: Float = 2
    var time: Float
    var slow: Float = 0, grip: Float = 0
    var shield = false
    var deaths = 0
    var mode: Mode = .play
    var events: [String] = []
    var ci = -1
    var b = Ball()
    var started = false
    var el: Float = 0

    init(_ C: Course) {
        self.C = C
        time = C.def.time
        spawn()
    }

    func spawn() {
        let p = C.at(resp, 0)
        let nb = Ball()
        nb.x = p.x; nb.z = p.z; nb.y = p.y + 0.05; nb.hint = C.idx(resp); nb.refY = p.y; nb.s = resp; nb.spawnT = 0.45; nb.hold = true
        b = nb
    }

    func ground(_ x: Float, _ z: Float, _ yq: Float, _ hint: Int) -> Hit {
        let S = C.S
        let i = C.nearest(x, z, yq, hint)
        if i < 0 { return Hit() }
        let c = S[i], f = frameOf(c), dx = x - c.x, dz = z - c.z
        let al = dx * f.t0 + dz * f.t1, u = dx * f.r0 + dz * f.r1
        let j = al >= 0 ? i + 1 : i - 1
        func ok(_ k: Int) -> Bool { return k >= 0 && k < S.count }
        var yc = c.y
        if ok(j) { yc = c.y + (S[j].y - c.y) * min(1, abs(al) / DS) }
        else { let k2 = al >= 0 ? i - 1 : i + 1; if ok(k2) { yc = c.y + (c.y - S[k2].y) * min(1, abs(al) / DS) } }
        let s = Float(i) * DS + al, au = abs(u), hw = c.w / 2
        var r = Hit(h: nil, i: i, s: s, u: u, yc: yc)
        if c.tube >= 0 { return r }
        if c.surf == .crumble, s.isFinite, let st = crumble[Int(floor(s))], st.gone { return r }
        if au <= hw { r.h = yc + C.prof(c, au) - (c.river ? 0.12 : 0) }
        else if au <= hw + SHO { let e = (au - hw) / SHO; r.h = yc + C.prof(c, hw) - SHO * (1 - sqrt(max(0, 1 - e * e))) }
        return r
    }

    func kill(_ kind: String) {
        if b.dead > 0 { return }
        if shield { shield = false; spawn(); events.append("shield"); return }
        b.dead = kind == "fell" ? 1.0 : 1.2; b.kind = kind; deaths += 1; events.append(kind)
    }

    private func stepBall(_ ax: Float, _ az: Float, _ dt: Float) -> String? {
        var ev: String? = nil
        let q = ground(b.x, b.z, b.y, b.hint)
        if q.i >= 0 { b.hint = q.i; b.refY = q.yc; b.s = q.s; b.u = q.u }
        var cx: Float = 0, cz: Float = 0
        if b.on {
            var fr: Float = 0.7, ctl: Float = 1
            let e: Float = 0.06, h0 = q.h ?? b.y
            func H(_ xx: Float, _ zz: Float) -> Float? { return ground(xx, zz, b.y, b.hint).h }
            func d1(_ pa: Float?, _ pb: Float?) -> Float {
                if let a = pa, let c = pb { return (a - c) / (2 * e) }
                if let a = pa { return (a - h0) / e }
                if let c = pb { return (h0 - c) / e }
                return 0
            }
            let hx = d1(H(b.x + e, b.z), H(b.x - e, b.z)), hz = d1(H(b.x, b.z + e), H(b.x, b.z - e))
            if q.i >= 0 {
                let c = C.S[q.i], f = frameOf(c)
                if c.surf == .ice { fr = 0.05; ctl = 0.28 }
                if c.surf == .slick { fr = 0.12; ctl = 0.5 }
                if c.surf == .mud { fr = 3.5 }
                if b.grip { fr = c.surf == .ice ? 1.4 : 2.6; ctl = 1.3 }
                if c.surf == .boost { b.vx += f.t0 * 26 * dt; b.vz += f.t1 * 26 * dt }
                if c.wind != 0 { b.vx += f.r0 * c.wind * 9 * dt; b.vz += f.r1 * c.wind * 9 * dt }
                let wk: Float = (c.water && b.grip) ? 0.4 : 1
                cx = (f.t0 * c.flowA + f.r0 * c.flowS) * wk; cz = (f.t1 * c.flowA + f.r1 * c.flowS) * wk
            } else if b.grip { fr = 2.6; ctl = 1.3 }
            b.vx += (ax * ctl - GS * hx) * dt; b.vz += (az * ctl - GS * hz) * dt
            let k = exp(-fr * dt); b.vx *= k; b.vz *= k
            let sp = sqrt(b.vx * b.vx + b.vz * b.vz), mv: Float = b.grip ? 5.5 : MAXV
            if sp > mv { b.vx *= mv / sp; b.vz *= mv / sp }
            b.hx = hx; b.hz = hz
        } else {
            b.vy -= GRAV * dt; b.vx += ax * 0.2 * dt; b.vz += az * 0.2 * dt
        }
        let lim = b.on ? b.y + STEP : b.y + 0.08
        var nx = b.x + (b.vx + cx) * dt, nz = b.z + (b.vz + cz) * dt
        func gq(_ xx: Float, _ zz: Float) -> Float { return ground(xx, zz, b.y, b.hint).h ?? -1e9 }
        if b.vx != 0 && gq(nx + (b.vx > 0 ? BR : -BR), b.z) > lim { if abs(b.vx) > 1.5 { ev = "bump" }; b.vx *= -0.45; nx = b.x }
        if b.vz != 0 && gq(nx, nz + (b.vz > 0 ? BR : -BR)) > lim { if abs(b.vz) > 1.5 { ev = "bump" }; b.vz *= -0.45; nz = b.z }
        b.x = nx; b.z = nz
        for o in C.obs where abs(o.s - b.s) <= 4 {
            let dx = b.x - o.x, dz = b.z - o.z, d = hypot(dx, dz), m = o.r + BR
            if d < m && d > 1e-5 && abs(b.y - o.y) < 1.2 {
                let n0 = dx / d, n1 = dz / d
                b.x = o.x + n0 * m; b.z = o.z + n1 * m
                let vn = b.vx * n0 + b.vz * n1
                if vn < 0 { b.vx -= 1.4 * vn * n0; b.vz -= 1.4 * vn * n1; if vn < -1.5 { ev = "bump" } }
            }
        }
        let g2 = ground(b.x, b.z, b.y, b.hint)
        if g2.i >= 0 { b.hint = g2.i; b.refY = g2.yc; b.s = g2.s; b.u = g2.u }
        if b.on {
            if let g = g2.h, g >= b.y - 0.3 { b.y = g } else { b.on = false; b.vy = b.vx * b.hx + b.vz * b.hz }
        } else {
            b.y += b.vy * dt
            if let g = g2.h, b.y <= g, b.y > g - 0.7 {
                let imp = -b.vy; b.y = g; b.on = true; b.vy = 0
                if imp > 13 { ev = "splat" } else if imp > 4 { ev = "land"; b.landImpact = imp }
            } else if b.y < b.refY - 2.9 { ev = "fell" }   // the ground beside the track
        }
        return ev
    }

    static func acidK(_ zn: Zone, _ t: Float) -> Float {
        let u = (t / zn.P).truncatingRemainder(dividingBy: 1)
        return u < 0.5 ? 0 : u < 0.6 ? (u - 0.5) / 0.1 : u < 0.9 ? 1 : (1 - u) / 0.1
    }

    // Moving parts that run on the title screen too.
    func tickWorld(_ dt: Float) {
        for h in C.hams {
            let c = C.sample(h.s), hw = c.w / 2, nu = hw * 0.95 * sin(2 * .pi * t / h.P)
            h.du = nu - h.u; h.u = nu; h.cd -= dt
        }
        for (k, st) in crumble {
            var s2 = st
            if s2.gone { s2.goneT -= dt; if s2.goneT <= 0 { crumble.removeValue(forKey: k); continue } }
            else { s2.crT -= dt; if s2.crT <= 0 { s2.gone = true; s2.goneT = 3.2 } }
            crumble[k] = s2
        }
    }

    func update(_ dt0: Float, _ ix: Float, _ iz: Float) {
        var dt = dt0
        if mode == .play { if slow > 0 { slow -= dt; dt *= 0.45 }; if grip > 0 { grip -= dt } }
        t += dt
        tickWorld(dt)
        if mode != .play { return }
        let touching = ix != 0 || iz != 0
        if b.hold && touching && b.spawnT <= 0 { b.hold = false }
        if touching { started = true }
        if started && !b.hold { time -= dt; el += dt }
        if time <= 0 { time = 0; mode = .over; events.append("over"); return }
        if b.spawnT > 0 { b.spawnT -= dt }
        if b.hold && b.dead <= 0 { b.vx = 0; b.vy = 0; b.vz = 0; b.on = true; return }
        if b.dead > 0 {
            b.dead -= dt
            if b.dead <= 0 { spawn() }
            return
        }
        if let zn = b.tube, zn.type == "plunge" {
            // a long fall along a set arc, then carry on from the landing
            let T = max(0.5, sqrt(2 * zn.P / 22)), end = zn.s1 + 0.4
            b.tt += dt
            let f = min(1, b.tt / T)
            let cEnd = C.sample(end)
            let uEnd = max(-(cEnd.w / 2 - 0.8), min(cEnd.w / 2 - 0.8, b.tu))
            let cur = b.ts + (end - b.ts) * f
            let q = C.atSmooth(cur, b.tu + (uEnd - b.tu) * f)
            let yEnd = C.at(end, uEnd).y
            let y = b.ty + (yEnd - b.ty) * f * f
            if dt > 0 { b.vx = (q.x - b.x) / dt; b.vz = (q.z - b.z) / dt; b.vy = (y - b.y) / dt }
            b.x = q.x; b.z = q.z; b.y = y; b.hint = C.idx(cur); b.s = cur; b.refY = y; b.on = false
            if f >= 1 {
                b.tube = nil
                let fr = frameOf(cEnd)
                b.vx = fr.t0 * 5; b.vz = fr.t1 * 5; b.vy = 0; b.on = true
                events.append(zn.dir > 0 ? "plungewet" : "plungedry")
            }
            return
        }
        if let zn = b.tube {
            let a = C.atSmooth(b.ts, 0), a2 = C.atSmooth(b.ts + 0.5, 0), sl = (a2.y - a.y) / 0.5
            b.tsp = max(3.5, min(9, b.tsp - sl * GRAV * 0.45 * dt)); b.ts += b.tsp * dt
            let q = C.atSmooth(min(b.ts, zn.s1), 0)
            if dt > 0 { b.vx = (q.x - b.x) / dt; b.vz = (q.z - b.z) / dt }
            b.x = q.x; b.z = q.z; b.y = q.y; b.hint = C.idx(min(b.ts, zn.s1)); b.s = b.ts
            if b.ts >= zn.s1 {
                b.tube = nil
                let c = C.sample(zn.s1), f = frameOf(c), sp = min(b.tsp, 6)
                b.vx = f.t0 * sp; b.vz = f.t1 * sp
                let p2 = C.at(zn.s1 + 0.4, 0); b.x = p2.x; b.z = p2.z; b.y = p2.y; b.on = true; b.vy = 0
                events.append("tubeout")
            }
            return
        }
        b.grip = grip > 0
        for _ in 0..<2 {
            if let ev = stepBall(ix * ACC, iz * ACC, dt / 2) {
                if ev == "splat" || ev == "fell" { kill(ev); return }
                events.append(ev)
            }
        }
        let q = ground(b.x, b.z, b.y, b.hint)
        guard q.i >= 0 else { return }
        let c = C.S[q.i]
        if c.tube >= 0 && C.zones[c.tube].type == "plunge" {
            let zn = C.zones[c.tube]
            if b.y > C.sample(zn.s0).y - 1.5 {
                b.tube = zn; b.ts = max(zn.s0, min(zn.s1, q.s)); b.tu = q.u; b.tt = 0; b.ty = b.y; b.on = false
                events.append("plunge"); return
            }
        } else if c.tube >= 0 && b.y > q.yc - 1.5 && abs(q.u) < 0.75 && q.s < C.zones[c.tube].s0 + 1.5 {
            let zn = C.zones[c.tube]; b.tube = zn; b.ts = max(zn.s0, q.s); b.tsp = max(4, sqrt(b.vx * b.vx + b.vz * b.vz)); b.on = false
            events.append("tube"); return
        }
        if b.on && c.surf == .crumble && q.s.isFinite { let k = Int(floor(q.s)); if crumble[k] == nil { crumble[k] = Crumb(crT: 0.55, gone: false, goneT: 0); events.append("crack") } }
        for pw in C.pows where !pw.got {
            let p = C.at(pw.s, pw.u)
            if hypot(p.x - b.x, p.z - b.z) < 0.65 && abs(p.y - b.y) < 1.4 {
                pw.got = true
                if pw.type == "slow" { slow = 4 } else if pw.type == "grip" { grip = 9 } else if pw.type == "time" { time += 10 } else { shield = true }
                events.append("pow:" + pw.type)
            }
        }
        for h in C.hams {
            let p = C.at(h.s, h.u), dx = b.x - p.x, dz = b.z - p.z, d = hypot(dx, dz)
            if d < 0.75 && h.cd <= 0 && abs(b.y - p.y) < 0.9 {
                let f = frameOf(C.sample(h.s)), sg: Float = h.du >= 0 ? 1 : -1
                b.vx = f.r0 * sg * 7 + dx * 3; b.vz = f.r1 * sg * 7 + dz * 3; h.cd = 0.35; events.append("clack")
            }
        }
        if b.on && c.hz >= 0 {
            let zn = C.zones[c.hz]
            if q.s >= zn.s0 && q.s <= zn.s1 && abs(q.u) < c.w / 2 {
                if zn.type == "acid" && Game.acidK(zn, t) > 0.6 { kill("acid"); return }
            }
        }
        for k in 0..<C.checks.count where k > ci && b.s >= C.checks[k] && b.on && abs(b.y - q.yc) < 1.5 {
            ci = k; resp = C.checks[k]; events.append("check")
        }
        if b.on && b.s >= C.goalS && abs(b.y - q.yc) < 1.5 { mode = .clear; events.append("goal") }
    }

    // ---------- the test bot (also drives the title-screen demo)
    func botInput() -> (Float, Float) {
        let s = b.s, c = C.sample(s), ts = s + 2.2, tc = C.sample(ts), tp = C.at(ts, tc.lane)
        var sp: Float = tc.spd > 0 ? tc.spd : (c.spd > 0 ? c.spd : 3.2)
        if c.water || tc.water { sp = max(sp, 4.5) }
        var hold = false, minA: Float = 9
        for zn in C.zones {
            let ahead = zn.s0 - s
            if zn.type == "acid" {
                if ahead < -0.3 || ahead > 2 { zn.botGo = false }
                let u = (t / zn.P).truncatingRemainder(dividingBy: 1)
                let okGo = u > 0.9 && u < 0.97
                if ahead > -0.05 && ahead < 2.2 && !zn.botGo {
                    if okGo && ahead < 0.95 { zn.botGo = true } else if ahead > 0.95 { sp = min(sp, 1.5) } else { hold = true; minA = min(minA, ahead) }
                }
                if zn.botGo || (s >= zn.s0 && s <= zn.s1) { sp = max(sp, 5) }
            }
        }
        for h in C.hams {
            let ahead = h.s - s
            let away = (h.du >= 0) == (h.u - tc.lane >= 0)
            if ahead > 1.0 && ahead < 2.6 && !(away && abs(h.u - tc.lane) < 1.1) { hold = true; minA = min(minA, ahead - 0.6) }
            else if ahead > -0.5 && ahead <= 1.0 { sp = max(sp, 4.5) }
        }
        if hold { sp = minA < 0.7 ? -1.2 : 0 }
        var dx = tp.x - b.x, dz = tp.z - b.z
        let d = max(1e-6, hypot(dx, dz)); dx /= d; dz /= d
        var ax = (dx * sp - b.vx) * 2, az = (dz * sp - b.vz) * 2
        let m = hypot(ax, az); if m > 1 { ax /= m; az /= m }
        return (ax, az)
    }
}

/// Runs every level with the bot, as fast as possible; used by the build's self-test.
func runBotReport() -> String {
    let defs = parseLevels(LEVEL_TEXT)
    var lines = [String](repeating: "", count: defs.count)
    let lock = NSLock()
    // every level is independent, so they run side by side
    DispatchQueue.concurrentPerform(iterations: defs.count) { i in
        let d = defs[i]
        let C = Course(d), G = Game(C)
        G.time = 1e9
        var t: Float = 0
        while G.mode == .play && t < 1200 {
            let inp = G.botInput(); G.update(1.0 / 60, inp.0, inp.1); t += 1.0 / 60
            if G.events.count > 64 { G.events.removeAll() }
        }
        let line = String(format: "L%d %@ len=%.0f %@ t=%.1f deaths=%d\n", i + 1, d.name, C.len, G.mode == .clear ? "clear" : "FAIL", t, G.deaths)
        lock.lock(); lines[i] = line; lock.unlock()
    }
    return lines.joined()
}
