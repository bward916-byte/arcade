// Generated from 06-sim.js. Do not edit by hand.
import Foundation

var TIMERS: [Ent] = []
func after(_ s: Double, _ fn: @escaping () -> Void) {
  TIMERS.append(Ent.mk { $0.t = s; $0.fn = fn; $0.twn = T })
}
func timersTick(_ rdt: Double) {
  for i in rngDown(TIMERS.length - 1.0, 0.0) {
    var m = TIMERS[i]
    m.t -= rdt
    if (m.t <= 0.0) {
      TIMERS.splice(i, 1.0)
      if (m.twn === T) {
        m.fn()
      }
    }
  }
}
func puff(_ x: Double, _ y: Double, _ kind: String, _ n: Double = 1.0) {
  for i in rng(0.0, n) {
    var p = Ent.mk { $0.x = x; $0.y = y; $0.kind = kind; $0.t = 0.0 }
    if (kind == "smoke") {
      p.vx = rnd(-4.0, 10.0) + 18.0 * T.wx.storm
      p.vy = rnd(-26.0, -14.0)
      p.max = rnd(2.2, 3.6)
      p.s = rnd(4.0, 7.0)
    } else if (kind == "loco") {
      p.vx = rnd(-6.0, 14.0)
      p.vy = rnd(-70.0, -40.0)
      p.max = rnd(2.6, 4.2)
      p.s = rnd(9.0, 14.0)
    } else if (kind == "gsmoke") {
      p.vx = rnd(-10.0, 10.0)
      p.vy = rnd(-16.0, -6.0)
      p.max = rnd(0.7, 1.2)
      p.s = rnd(2.5, 4.0)
    } else if (kind == "wsteam") {
      p.vx = rnd(4.0, 22.0)
      p.vy = rnd(-80.0, -50.0)
      p.max = rnd(0.6, 1.0)
      p.s = rnd(4.0, 7.0)
    } else if (kind == "steam") {
      p.vx = rnd(-50.0, -10.0)
      p.vy = rnd(-12.0, 2.0)
      p.max = rnd(0.7, 1.3)
      p.s = rnd(5.0, 9.0)
    } else if ((kind == "spark") || (kind == "ember")) {
      p.vx = rnd(-22.0, 22.0)
      p.vy = rnd(-70.0, -25.0)
      p.max = rnd(0.5, 1.3)
      p.s = rnd(0.8, 1.6)
    } else if (kind == "dust") {
      p.vx = rnd(-20.0, 20.0)
      p.vy = rnd(-16.0, -4.0)
      p.max = rnd(0.5, 1.1)
      p.s = rnd(3.0, 6.0)
    } else if (kind == "chip") {
      p.vx = rnd(-60.0, 60.0)
      p.vy = rnd(-110.0, -30.0)
      p.max = rnd(0.5, 1.0)
      p.s = rnd(1.5, 3.5)
      p.g = 260.0
      p.rot = rnd(6.0)
    } else if (kind == "fw") {
      var a = rnd(TAU)
      var v = rnd(40.0, 150.0)
      p.vx = cos(a) * v
      p.vy = sin(a) * v
      p.max = rnd(0.9, 1.6)
      p.s = 1.6
      p.g = 60.0
      p.col = or(T.fwCol, 68719466570.0)
    } else if (kind == "flash") {
      p.vy = 0.0; p.vx = p.vy
      p.max = 0.09
      p.s = 14.0
    }
    T.parts.append(p)
  }
  if (T.parts.length > 520.0) {
    T.parts.splice(0.0, T.parts.length - 520.0)
  }
}
func partsTick(_ dt: Double) {
  for i in rngDown(T.parts.length - 1.0, 0.0) {
    var p = T.parts[i]
    p.t += dt
    if (p.t >= p.max) {
      T.parts.splice(i, 1.0)
      continue
    }
    p.x += p.vx * dt
    p.y += p.vy * dt
    if (p.g != 0.0) {
      p.vy += p.g * dt
      if ((p.y > 2.0) && (p.kind == "chip")) {
        p.y = 2.0
        p.vy *= -0.3
        p.vx *= 0.5
      }
    } else if (p.kind != "flash") {
      p.vx *= 1.0 - dt * 0.6
      p.vy *= 1.0 - dt * 0.5
    }
  }
}
func flyCoin(_ sx0: Double, _ sy0: Double, _ tx: Double, _ ty: Double, _ done: @escaping () -> Void, _ dur: Double = 0.42) {
  T.fly.append(Ent.mk { $0.sx = sx0; $0.sy = sy0; $0.tx = tx; $0.ty = ty; $0.t = 0.0; $0.dur = dur; $0.done = done })
}
func dropCoin(_ x: Double, _ own: Bool = true, _ vx: Double = 0.0) {
  T.ground.append(Ent.mk { $0.x = x; $0.t = 0.0; $0.own = own; $0.vx = vx; $0.y = -rnd(18.0, 30.0); $0.vy = -rnd(40.0, 90.0); $0.spin = rnd(6.0) })
}
func give(_ n: Double, _ fromX: Double, _ fromY: Double = -30.0) {
  for i in rng(0.0, n) {
    after(i * 0.07, { 
      flyCoin(fromX + rnd(-8.0, 8.0), fromY, NOXY, NOXY, { 
        if (G.coins < purseCap()) {
          G.coins += 1.0
          SFX.coin()
        } else {
          dropCoin(P.x + rnd(-30.0, 30.0))
        }
      }, 0.5)
    })
  }
}
func posts() -> [Ent] {
  var out: [Ent] = []
  var hl = T.b.hall.lvl
  var tw = TOWNS[T.i]
  if isHide() {
    return out
  }
  for k in BKEYS {
    var d = DEF[k]
    var b = T.b[k]
    if ((d.tier > hl) || tw.skip.jincludes(k)) {
      continue
    }
    if (((((!b.build && (b.lvl < d.cost.length)) && (((k == "hall") ? b.lvl < tw.hallMax : b.lvl < hl))) && (d.cost[b.lvl] > 0.0)) && (b.dmg <= 0.0)) && !(T.won && k.startsWith("wall"))) {
      out.append(Ent.mk { $0.key = k; $0.x = d.x; $0.price = d.cost[b.lvl]; $0.name = d.name; $0.tip = ((b.lvl == 0.0) ? d.tip : "Raise it"); $0.icon = ((b.lvl == 0.0) ? "build" : "up"); $0.lvl = b.lvl; $0.y = -min(150.0, sprite(k, b.lvl).h) - 26.0; $0.full = { 
        b.build = true
        b.prog = 0.0
        T.queue.append(k)
        SFX.done()
        if (!(jobCount("builder") != 0.0) && !(jobCount("idle") != 0.0)) {
          say("No hands to build. Toss a coin to a drifter", "idle")
        }
      } })
    }
    if ((d.tool != "") && (b.lvl > 0.0)) {
      var id = "tool_" + k
      var have = or(T.tools[k], 0.0)
      if (have < 3.0) {
        out.append(Ent.mk { $0.key = id; $0.x = d.x + d.w / 2.0 + 40.0; $0.price = d.toolCost; $0.name = (["builder": "HAMMER", "deputy": "BADGE", "rancher": "LASSO"][d.tool] ?? ""); $0.tip = (["builder": "One citizen becomes a builder", "deputy": "One citizen becomes a deputy", "rancher": "One citizen becomes a rancher"][d.tool] ?? ""); $0.icon = d.tool; $0.y = -66.0; $0.rack = k; $0.full = { 
          T.tools[k] = or(T.tools[k], 0.0) + 1.0
          SFX.done()
          if !(jobCount("idle") != 0.0) {
            say("No free hands. Toss a coin to a drifter", "idle")
          }
        } })
      }
    }
  }
  if (((((((T.b.sheriff.lvl >= 3.0) && eastOpen()) && !T.won) && !P.posse) && !isNight(T.tod)) && (T.tod < 0.5)) && (jobCount("deputy") > 0.0)) {
    out.append(Ent.mk { $0.key = "posse"; $0.x = DEF.sheriff.x - DEF.sheriff.w / 2.0 - 44.0; $0.price = 4.0; $0.name = "POSSE"; $0.tip = "Your deputies ride east with you to the hideout"; $0.icon = "posse"; $0.y = -66.0; $0.full = { 
      startPosse()
    } })
  }
  return out
}
var POSTS: [Ent] = []
var NEAR: Ent = NIL
func toss(_ fresh: Bool) {
  if (((P.tossCd > 0.0) || (G.coins <= 0.0)) || (P.down > 0.0)) {
    return
  }
  var hx = P.x + P.face * 6.0
  var hy = -66.0
  var best: Ent = NIL
  var bd = 78.0
  for p in POSTS {
    var need = p.price - or(T.payM[p.key], 0.0) - or(T.inc[p.key], 0.0)
    if (need <= 0.0) {
      continue
    }
    var d = abs(p.x - P.x)
    if (d < bd) {
      bd = d
      best = p
    }
  }
  if (!(best !== NIL) && !fresh) {
    return
  }
  P.tossCd = 0.17
  P.armT = 1.0
  G.coins -= 1.0
  SFX.coin()
  if (best !== NIL) {
    var slot = or(T.payM[best.key], 0.0) + or(T.inc[best.key], 0.0)
    var sp = slotPos(best, slot)
    T.inc[best.key] = or(T.inc[best.key], 0.0) + 1.0
    flyCoin(hx, hy, sp[0.0], sp[1.0], { 
      T.inc[best.key] -= 1.0
      var cur = posts().jfind({ q in return (q.key == best.key) })
      if !(cur !== NIL) {
        dropCoin(best.x)
        return
      }
      T.payM[best.key] = or(T.payM[best.key], 0.0) + 1.0
      SFX.slot()
      if (T.payM[best.key] >= cur.price) {
        T.payM[best.key] = 0.0
        puff(cur.x, cur.y, "spark", 16.0)
        T.fx.append(Ent.mk { $0.k = "ring"; $0.x = cur.x; $0.y = cur.y; $0.t = 0.0; $0.max = 0.5; $0.w = 60.0; $0.air = 1.0 })
        cur.full()
      }
    })
  } else {
    T.ground.append(Ent.mk { $0.x = P.x + P.face * rnd(30.0, 46.0); $0.t = 0.0; $0.own = true; $0.vx = P.vx * 0.4; $0.y = -60.0; $0.vy = -60.0; $0.spin = 0.0 })
  }
}
func slotPos(_ p: Ent, _ i: Double) -> [Double] {
  var per = min(p.price, 10.0)
  var rows = ceil(p.price / 10.0)
  var r = trunc(i / 10.0)
  var inRow = ((r == rows - 1.0) ? p.price - r * 10.0 : 10.0)
  var c = i % 10.0
  return [p.x + (c - (inRow - 1.0) / 2.0) * 11.0, p.y - (rows - 1.0 - r) * 12.0]
}
func coinsTick(_ dt: Double) {
  for i in rngDown(T.fly.length - 1.0, 0.0) {
    var f = T.fly[i]
    f.t += dt / f.dur
    if (f.t >= 1.0) {
      T.fly.splice(i, 1.0)
      f.done()
    }
  }
  for id in keys(T.payM) {
    if (T.payM[id] > 0.0) {
      var p = POSTS.jfind({ q in return (q.key == id) })
      if (!(p !== NIL) || (abs(p.x - P.x) > 190.0)) {
        var n = T.payM[id]
        var px = ((p !== NIL) ? p.x : P.x)
        var py = ((p !== NIL) ? p.y : -40.0)
        T.payM[id] = 0.0
        for k in rng(0.0, n) {
          after(k * 0.06, { 
            SFX.refund()
            flyCoin(px + rnd(-10.0, 10.0), py, NOXY, NOXY, { 
              if (G.coins < purseCap()) {
                G.coins += 1.0
              } else {
                dropCoin(P.x)
              }
            }, 0.5)
          })
        }
      }
    }
  }
  for i in rngDown(T.ground.length - 1.0, 0.0) {
    var g = T.ground[i]
    g.t += dt
    if ((g.y < 0.0) || (g.vy < 0.0)) {
      g.vy += 420.0 * dt
      g.y += g.vy * dt
      g.x += g.vx * dt
      g.spin += dt * 14.0
      if (g.y >= 0.0) {
        g.y = 0.0
        if (g.vy > 70.0) {
          g.vy *= -0.35
          g.y = -0.1
        } else {
          g.vy = 0.0
          g.vx = 0.0
        }
      }
    }
    if (((((g.t > (g.own ? 1.1 : 0.5)) && (abs(g.x - P.x) < 26.0)) && (G.coins < purseCap())) && (P.down <= 0.0)) && (G.mode == "play")) {
      T.ground.splice(i, 1.0)
      G.coins += 1.0
      SFX.coin()
      puff(g.x, -8.0, "spark", 2.0)
    } else if (g.t > 150.0) {
      T.ground.splice(i, 1.0)
    }
  }
}
var PID = 1.0
func addPerson(_ job: String, _ x: Double) -> Ent {
  var sd = rnd01() * 1000.0
  var p = Ent.mk { $0.id = postInc(&PID, 1.0); $0.job = job; $0.x = x; $0.z = rnd(-3.0, 9.0); $0.face = 1.0; $0.ph = rnd(6.0); $0.tx = x; $0.look = mkLook(sd, ((job == "drifter") ? "drifter" : "cit")); $0.hp = 2.0; $0.cd = rnd(1.0); $0.wait = rnd(2.0); $0.side = 0.0; $0.pose = "" }
  T.people.append(p)
  return p
}
func setJob(_ p: Ent, _ job: String) {
  p.job = job
  p.look.ragged = job == "drifter"
  p.badge = (job == "deputy" ? 1.0 : 0.0)
  p.tool = ((job == "deputy") ? "rifle" : "")
  p.hp = ((job == "deputy") ? 3.0 : 2.0)
  p.posse = false
  p.side = 0.0
  if (job == "rancher") {
    p.look.hat = 0.0
  }
}
func knock(_ p: Ent, _ from: Double = 0.0) {
  if ((p.job == "drifter") || (p.gone != 0.0)) {
    return
  }
  puff(p.x, -20.0, "dust", 5.0)
  SFX.hurt()
  if (((T.b.church.lvl > 0.0) && (rnd01() < 0.3 * T.b.church.lvl)) && (p.job != "deputy")) {
    p.stun = 3.0
    return
  }
  if (p.job == "deputy") {
    say("A deputy is down. His badge is lost", "deputy")
  }
  setJob(p, "drifter")
  p.flee = true
  p.tx = ((p.x < 0.0) ? CAMPW + rnd(-60.0, 60.0) : CAMPE + rnd(-60.0, 60.0))
  p.posse = false
}
func walkTo(_ p: Ent, _ dt: Double, _ speed: Double) -> Bool {
  var d = p.tx - p.x
  if (abs(d) < 3.0) {
    p.moving = (false ? 1.0 : 0.0)
    return true
  }
  p.face = ((d > 0.0) ? 1.0 : -1.0)
  p.x += p.face * min(abs(d), speed * dt)
  p.ph += dt * speed * 0.21
  p.moving = (true ? 1.0 : 0.0)
  return false
}
func deputyPost(_ p: Ent, _ i: Double, _ list: [Ent]) -> Double {
  var side = ((i % 2.0 != 0.0) ? 1.0 : -1.0)
  var wk = ((side < 0.0) ? "wallW" : "wallE")
  var tk = ((side < 0.0) ? "towerW" : "towerE")
  var rank = trunc(i / 2.0)
  var tw = T.b[tk]
  p.side = side
  p.perch = 0.0
  if ((((tw.lvl > 0.0) && !tw.build) && (tw.dmg <= 0.0)) && (rank < tw.lvl + 1.0)) {
    p.perch = sprite(tk, tw.lvl).perch
    return DEF[tk].x + (rank - 0.5 * tw.lvl) * 14.0
  }
  var base = ((T.b[wk].lvl > 0.0) ? DEF[wk].x - side * (60.0 + rank * 26.0) : side * (520.0 + rank * 30.0))
  return base
}
func peopleTick(_ dt: Double) {
  var night = isNight(T.tod)
  var deps = T.people.jfilter({ p in return (p.job == "deputy") })
  var fires = BKEYS.jfilter({ k in return (T.b[k].fire > 0.0) })
  var hurt = BKEYS.jfilter({ k in return ((T.b[k].dmg > 0.0) && (T.b[k].lvl > 0.0)) })
  for k in keys(T.tools) {
    if (T.tools[k] > 0.0) {
      var rx = DEF[k].x + DEF[k].w / 2.0 + 40.0
      var claimed = T.people.jfilter({ p in return (p.claim == k) }).length
      while (claimed < T.tools[k]) {
        var best: Ent = NIL
        var bd = 1000000000.0
        for p in T.people {
          if (((p.job == "idle") && !(p.claim != "")) && !(p.stun != 0.0)) {
            var d = abs(p.x - rx)
            if (d < bd) {
              bd = d
              best = p
            }
          }
        }
        if !(best !== NIL) {
          break
        }
        best.claim = k
        best.tx = rx + rnd(-8.0, 8.0)
        claimed += 1.0
      }
    }
  }
  var di = 0.0
  var crew = 0.0
  var nBuild = jobCount("builder")
  var bw = T.queue[0.0]
  var range = (300.0 + T.b.sheriff.lvl * 40.0) * ((T.wx.dust > 0.4) ? 0.6 : 1.0)
  for i in rngDown(T.people.length - 1.0, 0.0) {
    var p = T.people[i]
    p.cd -= dt
    p.pose = ""
    p.run = (false ? 1.0 : 0.0)
    if (p.stun > 0.0) {
      p.stun -= dt
      p.pose = "down"
      p.moving = (false ? 1.0 : 0.0)
      continue
    }
    if (p.tipCd > 0.0) {
      p.tipCd -= dt
    }
    if (p.tipT > 0.0) {
      p.tipT -= dt
      if (((p.job != "drifter") && !p.posse) && !(p.by < (-3.0))) {
        p.pose = "tip"
        p.moving = (false ? 1.0 : 0.0)
        p.face = ((P.x > p.x) ? 1.0 : -1.0)
        continue
      }
    } else if ((((((((!(p.tipCd > 0.0) && (p.job != "drifter")) && (p.job != "deputy")) && !(p.claim != "")) && !(T.raiders.length != 0.0)) && (abs(p.x - P.x) < 44.0)) && (abs(P.vx) > 30.0)) && (abs(P.vx) < 200.0)) && (G.mode == "play")) {
      p.tipT = 1.0
      p.tipCd = rnd(14.0, 26.0)
    }
    if (((T.wx.twister !== NIL) && (abs(T.wx.twister.x - p.x) < 70.0)) && !(p.perch != 0.0)) {
      p.stun = 3.0
      puff(p.x, -10.0, "dust", 4.0)
      continue
    }
    if (p.job == "drifter") {
      var best: Ent = NIL
      var bd = (p.flee ? 0.0 : 340.0)
      for g in T.ground {
        var d = abs(g.x - p.x)
        if ((d < bd) && (g.y >= (-1.0))) {
          bd = d
          best = g
        }
      }
      if (best !== NIL) {
        p.tx = best.x
        p.run = (true ? 1.0 : 0.0)
        if walkTo(p, dt, 105.0) {
          var gi = T.ground.jindexOf(best)
          if (gi >= 0.0) {
            T.ground.splice(gi, 1.0)
            setJob(p, "idle")
            p.tx = rnd(-200.0, 200.0)
            p.cheer = 1.2
            SFX.done()
            puff(p.x, -30.0, "spark", 6.0)
          }
        }
      } else {
        if walkTo(p, dt, (p.flee ? 120.0 : 30.0)) {
          p.flee = false
          p.wait -= dt
          p.pose = "warm"
          var camp = ((p.x < 0.0) ? CAMPW : CAMPE)
          p.face = ((camp > p.x) ? 1.0 : -1.0)
          if (p.wait < 0.0) {
            p.wait = rnd(4.0, 10.0)
            p.tx = camp + rnd(-100.0, 100.0)
          }
        } else {
          p.run = (p.flee ? 1.0 : 0.0)
        }
      }
    } else if (p.job == "idle") {
      if (p.cheer > 0.0) {
        p.cheer -= dt
        p.pose = "cheer"
        p.moving = (false ? 1.0 : 0.0)
        continue
      }
      if (p.claim != "") {
        if !(T.tools[p.claim] > 0.0) {
          p.claim = ""
        } else if walkTo(p, dt, 78.0) {
          T.tools[p.claim] -= 1.0
          setJob(p, DEF[p.claim].tool)
          p.claim = ""
          p.cheer = 0.0
          SFX.slot()
          puff(p.x, -30.0, "spark", 5.0)
        }
      } else if ((((bw != "") && !(nBuild != 0.0)) && (T.queue[0.0] == bw)) && T.b[bw].build) {
        var d = DEF[bw]
        var b = T.b[bw]
        var S2 = siteOf(bw)
        p.tx = d.x + S2.L + 6.0 + p.id * 37.0 % 100.0 / 100.0 * (S2.R - S2.L - 12.0)
        if walkTo(p, dt, 70.0) {
          p.face = ((p.id % 2.0 != 0.0) ? 1.0 : -1.0)
          p.pose = ((p.id % 3.0 == 0.0) ? "saw" : "hammer")
          if (p.pose == "saw") {
            p.tx = d.x + S2.saw - 8.0
          }
          if (p.cd < 0.0) {
            p.cd = 0.42
            SFX.hammer()
            puff(p.x + 8.0, -22.0 - rnd(20.0), "dust")
          }
          b.prog += dt * 0.55 / (6.0 + d.cost[b.lvl] * 0.85)
          if (b.prog >= 1.0) {
            finishBuild(bw)
          }
        }
      } else if (night && (T.raiders.length != 0.0)) {
        p.tx = clamp(p.x, -160.0, 160.0)
        p.run = (true ? 1.0 : 0.0)
        _ = walkTo(p, dt, 90.0)
      } else if walkTo(p, dt, 30.0) {
        p.wait -= dt
        var o = ((((((p.pal !== NIL) && T.people.jincludes(p.pal)) && (p.pal.job == "idle")) && !(p.pal.moving != 0.0)) && (abs(p.pal.x - p.x) < 26.0)) ? p.pal : NIL)
        if (o !== NIL) {
          p.face = ((o.x > p.x) ? 1.0 : -1.0)
          if (floor(G.t / 2.4 + p.id) % 2.0 == 0.0) {
            p.pose = "talk"
          }
        }
        if (p.wait < 0.0) {
          p.wait = rnd(3.0, 8.0)
          var others = T.people.jfilter({ q in return ((q !== p) && (q.job == "idle")) })
          if ((others.length != 0.0) && (rnd01() < 0.6)) {
            p.pal = pick(others)
            p.tx = clamp(p.pal.tx + ((p.id % 2.0 != 0.0) ? 16.0 : -16.0), -300.0, 300.0)
            p.wait = rnd(5.0, 10.0)
          } else {
            p.pal = NIL
            p.tx = rnd(-260.0, 260.0)
          }
        }
      }
    } else if (p.job == "builder") {
      var site: String = ""
      var mode = ""
      if (fires.length != 0.0) {
        site = fires[p.id % fires.length]
        mode = "bucket"
      } else if (((bw != "") && (T.queue[0.0] == bw)) && T.b[bw].build) {
        site = bw
        mode = "hammer"
      } else if (hurt.length != 0.0) {
        site = hurt[0.0]
        mode = "fix"
      }
      if ((site != "") && (mode == "hammer")) {
        var d = DEF[site]
        var b = T.b[site]
        var S2 = siteOf(site)
        var role = (postInc(&crew, 1.0) + floor(G.t / 14.0)) % 5.0
        var span = S2.R - S2.L
        var slot = S2.L + 6.0 + p.id * 37.0 % 100.0 / 100.0 * (span - 12.0)
        var want = 0.0
        var pose = "hammer"
        if (role == 1.0) {
          p.tx = d.x + S2.saw - 8.0
          pose = "saw"
        } else if (role == 2.0) {
          if ((p.leg != "site") && (p.leg != "pile")) {
            p.leg = "pile"
          }
          p.tx = ((p.leg == "pile") ? d.x + S2.pile + 6.0 : d.x + slot)
          pose = ""
        } else {
          p.tx = d.x + slot
          want = ((role == 0.0) ? S2.deck : ((role == 4.0) ? min(0.0, S2.deck + 24.0) : 0.0))
        }
        var here = walkTo(p, dt, 82.0)
        if (((role == 2.0) && (p.leg == "site")) && !here) {
          p.pose = "carry"
        }
        if here {
          if (role == 2.0) {
            p.leg = ((p.leg == "pile") ? "site" : "pile")
            p.pose = ((p.leg == "site") ? "carry" : "")
            if (p.leg == "pile") {
              puff(p.x, -20.0, "dust")
            }
          } else {
            p.face = ((role == 1.0) ? 1.0 : ((p.id % 2.0 != 0.0) ? 1.0 : -1.0))
            p.pose = pose
            if (p.cd < 0.0) {
              if (pose == "saw") {
                p.cd = 0.45
                SFX.saw()
                puff(p.x + 12.0, -12.0, "chip")
              } else {
                p.cd = rnd(0.26, 0.4)
                SFX.hammer()
                puff(p.x + p.face * 8.0, or(p.by, 0.0) - 20.0 - rnd(8.0), "dust")
              }
            }
          }
        }
        p.by = or(p.by, 0.0) + (((here || (role == 2.0)) ? want : 0.0) - or(p.by, 0.0)) * min(1.0, dt * 2.4)
        if (abs(p.x - d.x) < span / 2.0 + 90.0) {
          b.prog += dt / (6.0 + d.cost[b.lvl] * 0.85)
          if (rnd01() < dt * 3.0) {
            puff(d.x + rnd(S2.L, S2.R), -S2.work, "dust")
          }
          if (b.prog >= 1.0) {
            finishBuild(site)
            for q in T.people {
              q.by = 0.0
            }
          }
        }
      } else if (site != "") {
        p.by = 0.0
        var d = DEF[site]
        var off = (p.id * 37.0 % 100.0 / 100.0 - 0.5) * d.w * 0.8
        p.tx = d.x + off
        p.run = (mode == "bucket" ? 1.0 : 0.0)
        if walkTo(p, dt, ((mode == "bucket") ? 120.0 : 82.0)) {
          p.face = 1.0
          var b = T.b[site]
          if (mode == "bucket") {
            p.pose = "bucket"
            b.fire -= dt * 0.16
            if (rnd01() < dt * 3.0) {
              puff(p.x + 6.0, -34.0, "steam")
            }
            if (b.fire <= 0.0) {
              b.fire = 0.0
            }
          } else {
            p.pose = "hammer"
            if (p.cd < 0.0) {
              p.cd = 0.31
              SFX.hammer()
              puff(p.x + 8.0, -22.0 - rnd(20.0), "dust")
            }
            do {
              b.dmg -= dt / 9.0
              if (b.dmg <= 0.0) {
                b.dmg = 0.0
                if site.startsWith("wall") {
                  b.hp = wallMax(site)
                }
                SFX.done()
              }
            }
          }
        }
      } else {
        p.by = 0.0
        if walkTo(p, dt, 30.0) {
          p.wait -= dt
          if (p.wait < 0.0) {
            p.wait = rnd(3.0, 8.0)
            p.tx = DEF.store.x + rnd(-150.0, 150.0)
          }
        }
      }
    } else if (p.job == "rancher") {
      if walkTo(p, dt, 34.0) {
        p.wait -= dt
        if ((T.cows.length != 0.0) && (p.wait < 1.0)) {
          p.pose = "lasso"
        }
        if (p.wait < 0.0) {
          p.wait = rnd(3.0, 8.0)
          p.tx = DEF.ranch.x + rnd(-230.0, 170.0)
        }
      }
    } else if (p.job == "deputy") {
      var idx = postInc(&di, 1.0)
      if p.posse {
        p.tx = P.x - P.face * (46.0 + idx * 40.0)
        var d = p.tx - p.x
        var sp = min(abs(d) * 2.4, 290.0)
        if (abs(d) > 4.0) {
          p.face = ((d > 0.0) ? 1.0 : -1.0)
          p.x += p.face * sp * dt
          p.ph += dt * (4.0 + sp * 0.06)
          p.speed = sp / 160.0
        } else {
          p.speed = 0.0
          p.face = P.face
        }
        p.perch = 0.0
      } else {
        p.speed = 0.0
        var hx = deputyPost(p, idx, deps)
        p.tx = hx
        if !walkTo(p, dt, 88.0) {
          p.perch = 0.0
        } else {
          p.face = or(p.side, 1.0)
        }
      }
      var tg: Ent = NIL
      var bd = range + ((p.perch != 0.0) ? 170.0 : 0.0) + (p.posse ? 40.0 : 0.0)
      for r in T.raiders {
        if (r.dead || r.hidden) {
          continue
        }
        var d = abs(r.x - p.x)
        if (d < bd) {
          bd = d
          tg = r
        }
      }
      if (((tg !== NIL) && !(p.moving != 0.0)) || ((tg !== NIL) && p.posse)) {
        p.face = ((tg.x > p.x) ? 1.0 : -1.0)
        p.pose = "aim"
        var dy = or(p.perch, 0.0)
        p.aim = ((p.perch != 0.0) ? atan2(-p.perch - 4.0, abs(tg.x - p.x)) : 0.0)
        if (p.cd < 0.0) {
          p.cd = rnd(1.5, 2.3) - T.b.sheriff.lvl * 0.12
          shotFx(p.x + p.face * 14.0, or(p.perch, 0.0) - 26.0, tg.x, -24.0, false)
          if (rnd01() < 0.42 + T.b.sheriff.lvl * 0.07 + (((SK.night > 0.5) && (T.b.hall.lvl < 2.0)) ? -0.1 : 0.0)) {
            hitRaider(tg, 1.0)
          }
        }
      } else if (((p.posse && T.hide.alive) && (abs(p.x - HIDEX) < 420.0)) && !T.hide.def.jsome({ r in return !r.dead })) {
        p.face = ((HIDEX + 30.0 > p.x) ? 1.0 : -1.0)
        p.pose = "aim"
        p.aim = 0.0
        if (p.cd < 0.0) {
          p.cd = rnd(0.9, 1.5)
          shotFx(p.x + p.face * 14.0, -56.0, HIDEX + rnd(-20.0, 40.0), -rnd(10.0, 40.0), false)
          hideHit(2.2)
        }
      }
    }
    p.x = clamp(p.x, -HALF - 80.0, HALF + 80.0)
  }
}
func finishBuild(_ k: String) {
  var b = T.b[k]
  var d = DEF[k]
  b.lvl += 1.0
  b.build = false
  b.prog = 0.0
  _ = T.queue.shift()
  if k.startsWith("wall") {
    b.hp = wallMax(k)
  }
  SFX.done()
  puff(d.x, -40.0, "dust", 16.0)
  G.cam.shake = max(G.cam.shake, 2.0)
  if (!k.startsWith("wall") && !k.startsWith("tower")) {
    give(1.0 + b.lvl, d.x, -70.0)
    say("The town chips in " + str(1.0 + b.lvl) + " coins", "coin")
  }
  for p in T.people {
    if (((abs(p.x - d.x) < 260.0) && (p.job != "drifter")) && (p.job != "deputy")) {
      p.cheer = 1.6
      if (p.job == "idle") {
        continue
      }
    }
  }
  T.fwCol = pick([68719466570.0, 68719442522.0, 68711799039.0])
  puff(d.x, -sprite(k, b.lvl).h - 20.0, "fw", 26.0)
  if (k == "hall") {
    say(["", "", "New lots are open", "More of the town is open", "The town stands whole"][b.lvl], "build")
  }
  if ((k == "station") && (b.lvl == 1.0)) {
    say("Rails are going down", "rail")
  }
  if (k == "smith") {
    P.ammo = gunStat().cap
  }
  T.fx.append(Ent.mk { $0.k = "ring"; $0.x = d.x; $0.y = 2.0; $0.t = 0.0; $0.max = 0.9; $0.w = d.w })
  save()
}
func wallMax(_ k: String) -> Double {
  return or([0.0, 45.0, 100.0, 175.0][T.b[k].lvl], 0.0)
}
func gunStat() -> Ent {
  var l = ((T !== NIL) ? T.b.smith.lvl : 0.0)
  return Ent.mk { $0.cap = [6.0, 6.0, 8.0, 10.0][l]; $0.reload = [2.0, 1.5, 1.25, 1.0][l]; $0.dmg = [1.0, 1.5, 2.0, 2.5][l]; $0.long = (l >= 2.0 ? 1.0 : 0.0); $0.rate = [0.42, 0.36, 0.3, 0.24][l] }
}
func shotFx(_ x: Double, _ y: Double, _ tx: Double, _ ty: Double, _ mine: Bool) {
  T.fx.append(Ent.mk { $0.k = "tracer"; $0.x = x; $0.y = y; $0.tx = tx; $0.ty = ty; $0.t = 0.0; $0.max = 0.09 })
  puff(x, y, "flash")
  puff(x, y, "gsmoke", 2.0)
  if (ty > (-60.0)) {
    puff(tx + rnd(-18.0, 18.0), -1.0, "dust", 2.0)
  }
  T.muz = Ent.mk { $0.x = x; $0.y = y; $0.t = 0.07 }
  if (abs(x - P.x) < 900.0) {
    if mine {
      SFX.shot(1.0)
    } else {
      if (abs(x - P.x) < 400.0) {
        SFX.shot(0.45)
      } else {
        SFX.far()
      }
    }
  }
}
func hitRaider(_ r: Ent, _ dmg: Double) {
  if r.dead {
    return
  }
  r.hp -= dmg
  r.hurt = 0.2
  puff(r.x, -22.0, "chip", 3.0)
  puff(r.x, -22.0, "dust", 2.0)
  if (r.hp <= 0.0) {
    r.dead = true
    r.deadT = 0.0
    if (r.mounted && !r.boss) {
      r.mounted = false
      T.wild.append(Ent.mk { $0.x = r.x; $0.dir = or(r.side, 1.0); $0.v = 235.0; $0.ph = r.ph; $0.coat = r.coat; $0.z = r.z; $0.face = or(r.side, 1.0) })
    }
    if ((r.`guard` && isHide()) && !T.hide.def.jsome({ q in return !q.dead })) {
      G.slow = 0.3
      after(0.9, { 
        G.slow = 1.0
      })
      say("The yard is clear. Bring the shack down", "raid")
    }
    T.fx.append(Ent.mk { $0.k = "hat"; $0.x = r.x; $0.y = (r.mounted ? -70.0 : -36.0); $0.vx = rnd(-50.0, 50.0); $0.vy = -rnd(90.0, 150.0); $0.t = 0.0; $0.max = 1.6; $0.col = r.look.hatc; $0.rot = rnd(6.0) })
    puff(r.x, -4.0, "dust", 6.0)
    if (rnd01() < 0.4) {
      T.ground.append(Ent.mk { $0.x = r.x; $0.t = 0.0; $0.own = false; $0.vx = rnd(-30.0, 30.0); $0.y = -20.0; $0.vy = -90.0; $0.spin = 0.0 })
    }
    if r.boss {
      bossDown()
    }
  }
}
func shoot() {
  var gs = gunStat()
  if (((P.shootCd > 0.0) || (P.reload > 0.0)) || (P.down > 0.0)) {
    return
  }
  if (P.ammo <= 0.0) {
    P.reload = gs.reload
    return
  }
  P.shootCd = gs.rate
  P.ammo -= 1.0
  var tg: Ent = NIL
  var bd = 470.0
  for r in T.raiders {
    if (r.dead || r.hidden) {
      continue
    }
    var d = abs(r.x - P.x)
    if (d < bd) {
      bd = d
      tg = r
    }
  }
  var nearHide = T.hide.alive && (abs(P.x - HIDEX - 30.0) < 460.0)
  var dir = ((tg !== NIL) ? ((tg.x > P.x) ? 1.0 : -1.0) : (nearHide ? ((HIDEX + 30.0 > P.x) ? 1.0 : -1.0) : P.face))
  P.aimDir = dir
  P.aimT = 0.32
  var mx = P.x + dir * 16.0
  var my = -58.0
  G.cam.shake = max(G.cam.shake, 1.6)
  if (tg !== NIL) {
    shotFx(mx, my, tg.x, -26.0, true)
    if (rnd01() < (tg.sniper ? 0.42 : 0.86 - bd / 2200.0)) {
      hitRaider(tg, gs.dmg)
    } else if tg.`guard` {
      puff(tg.x + rnd(-10.0, 10.0), or(tg.perch, 0.0) - 20.0, "chip", 3.0)
      tone(rnd(1500.0, 2400.0), 0.2, "sine", 0.04, 0.4)
    }
  } else if nearHide {
    var hid = T.raiders.jfilter({ r in return (((r.`guard` && !r.dead) && r.hidden) && (abs(r.x - P.x) < 470.0)) })
    if ((hid.length != 0.0) && (rnd01() < 0.55)) {
      var r = pick(hid)
      var cx = r.x + r.face * 8.0
      shotFx(mx, my, cx, -14.0 - rnd(8.0), true)
      puff(cx, -18.0, "chip", 5.0)
      puff(cx, -18.0, "spark", 3.0)
      tone(rnd(1500.0, 2400.0), 0.22, "sine", 0.05, 0.4)
    } else {
      shotFx(mx, my, HIDEX + rnd(10.0, 90.0), -rnd(8.0, 40.0), true)
      hideHit(3.0 * gs.dmg)
    }
  } else {
    shotFx(mx, my, P.x + dir * 520.0, -58.0 + rnd(-14.0, 14.0), true)
  }
  if (P.ammo <= 0.0) {
    P.reload = gs.reload
  }
}
func addRaider(_ type: String, _ x: Double, _ o: Ent = Ent()) -> Ent {
  var mounted = (type == "rider") || (type == "boss")
  var r = assign(Ent.mk { $0.type = type; $0.x = x; $0.z = rnd(2.0, 12.0); $0.face = ((x < 0.0) ? 1.0 : -1.0); $0.ph = rnd(6.0); $0.hp = (["foot": 2.0, "rider": 3.5, "torch": 2.0, "dyn": 2.0, "boss": 16.0][type] ?? 0.0) * (1.0 + RK() * 0.22); $0.cd = rnd(1.0, 2.2); $0.look = mkLook(rnd01() * 999.0, "raider"); $0.mounted = mounted; $0.coat = (mounted ? 1.0 + trunc(rnd01() * 2.0) * 4.0 : 0.0); $0.speed = (["foot": 56.0, "rider": 118.0, "torch": 74.0, "dyn": 82.0, "boss": 92.0][type] ?? 0.0); $0.state = "in"; $0.side = ((x < 0.0) ? -1.0 : 1.0) }, o)
  if (type == "boss") {
    r.boss = true
    r.look.hatc = 68704146202.0
    r.look.shirt = 68709654042.0
    r.look.pant = 68704541216.0
    r.look.mask = false
    r.look.hat = 0.0
    r.look.beard = true
    r.look.fem = false
    r.look.duster = 68704146202.0
    r.look.hs = 1.08
    r.look.g = 1.15
    r.coat = 1.0
  }
  T.raiders.append(r)
  return r
}
func planRaid() {
  var tw = TOWNS[T.i]
  if (T.won || isHide()) {
    T.raidLeft = []
    return
  }
  var n = jround((1.2 + T.day * 1.15) * tw.raid)
  if ((T.day == 1.0) && (T.i == 0.0)) {
    n = 2.0
  }
  var both = T.day >= ((T.i == 0.0) ? 4.0 : 2.0)
  var list: [Ent] = []
  for i in rng(0.0, n) {
    var side = ((both && (i % 3.0 == 2.0)) ? -1.0 : 1.0)
    var r = rnd01()
    var type = (((T.day >= 5.0) && (r < 0.14)) ? "dyn" : (((T.day >= 3.0) && (r < 0.3)) ? "torch" : (((T.day >= 2.0) && (r < 0.55 + RK() * 0.08)) ? "rider" : "foot")))
    list.append(Ent.mk { $0.t = 4.0 + i * rnd(2.2, 4.2) + ((i > n / 2.0) ? 8.0 : 0.0); $0.type = type; $0.side = side })
  }
  T.raidLeft = list.jsort({ (a, b) in return a.t - b.t })
  T.raidT = 0.0
  T.raidWarned = false
}
func raidTick(_ dt: Double) {
  if (isNight(T.tod) && (T.raidLeft.length != 0.0)) {
    T.raidT += dt
    while ((T.raidLeft.length != 0.0) && (T.raidLeft[0.0].t <= T.raidT)) {
      var s = T.raidLeft.shift()
      var x = ((s.side < 0.0) ? ((T.i == 0.0) ? -HALF - 44.0 - rnd(12.0) : -(HALF + 70.0 + rnd(60.0))) : (eastOpen() ? HALF + 70.0 + rnd(60.0) : EASTX() - 58.0 - rnd(10.0)))
      puff(x, -10.0, "dust", 3.0)
      _ = addRaider(s.type, x)
      if !T.raidWarned {
        T.raidWarned = true
        G.pip = Ent.mk { $0.x = ((s.side < 0.0) ? -HALF + 60.0 : HALF - 60.0); $0.t = 0.0; $0.dur = 5.2; $0.side = s.side }
        say("Raiders on the " + ((s.side < 0.0) ? "west" : "east") + " road", "raid")
        if (T.b.church.lvl != 0.0) {
          SFX.bell()
        } else {
          SFX.neigh()
        }
      }
    }
  }
  var dawn = !isNight(T.tod)
  for i in rngDown(T.raiders.length - 1.0, 0.0) {
    var r = T.raiders[i]
    if (r.hurt > 0.0) {
      r.hurt -= dt
    }
    if r.dead {
      r.deadT += dt
      if (r.deadT > 3.5) {
        T.raiders.splice(i, 1.0)
      }
      continue
    }
    if r.`guard` {
      r.cd -= dt
      r.moving = (false ? 1.0 : 0.0)
      var d = abs(P.x - r.x)
      var tg: Ent = NIL
      var bd = 340.0
      for p in T.people {
        if ((p.job == "deputy") && p.posse) {
          var dd = abs(p.x - r.x)
          if (dd < bd) {
            bd = dd
            tg = p
          }
        }
      }
      var alert = ((d < 520.0) || (tg !== NIL)) || (T.hide.hp < T.hide.max)
      if !alert {
        r.hidden = false
        r.pose = (r.sniper ? "" : "warm")
        r.face = (r.sniper ? -1.0 : ((r.x < HIDEX + 120.0) ? 1.0 : -1.0))
        continue
      }
      if r.sniper {
        r.hidden = false
        r.face = ((P.x > r.x) ? 1.0 : -1.0)
        r.pose = "aim"
        r.aim = atan2(-r.perch - 30.0, max(40.0, d))
        if (d < 620.0) {
          r.sn = or(r.sn, 0.0) + dt
          if (r.sn > 2.2) {
            r.sn = -rnd(0.6, 1.4)
            shotFx(r.x + r.face * 14.0, r.perch - 26.0, P.x, -44.0, false)
            SFX.shot(0.8)
            if (rnd01() < ((abs(P.vx) < 110.0) ? 0.6 : 0.14)) {
              hurtPlayer(3.0, r.x)
            } else {
              puff(P.x + rnd(-20.0, 20.0), -2.0, "dust", 4.0)
            }
          }
        } else {
          r.sn = 0.0
        }
        continue
      }
      r.covT = or(r.covT, 0.0) - dt
      if (r.covT <= 0.0) {
        r.up = (!(r.up != 0.0) ? 1.0 : 0.0)
        r.covT = ((r.up != 0.0) ? rnd(1.3, 2.1) : rnd(1.2, 2.6))
        if (r.up != 0.0) {
          r.cd = rnd(0.25, 0.6)
        }
      }
      r.hidden = !(r.up != 0.0)
      r.face = (((((tg !== NIL) && (bd < d)) ? tg.x : P.x) > r.x) ? 1.0 : -1.0)
      r.pose = ((r.up != 0.0) ? (r.dyn ? "torch" : "aim") : "")
      r.aim = 0.0
      if ((((r.up != 0.0) && (r.cd < 0.0)) && r.dyn) && (d < 360.0)) {
        r.cd = rnd(3.0, 4.4)
        var tx = clamp(P.x + P.vx * 0.9, r.x - 340.0, r.x + 340.0)
        T.fx.append(Ent.mk { $0.k = "stick"; $0.x = r.x + r.face * 8.0; $0.y = -34.0; $0.tx = tx; $0.t = 0.0; $0.max = 1.25 })
        tone(900.0, 0.25, "sawtooth", 0.03, 0.5)
        after(1.25, { 
          boomFx(tx)
          if (abs(P.x - tx) < 50.0) {
            hurtPlayer(3.0, tx)
          }
          for p in T.people {
            if (p.posse && (abs(p.x - tx) < 44.0)) {
              p.hp -= 2.0
              if (p.hp <= 0.0) {
                knock(p)
              }
            }
          }
        })
      } else if ((((r.up != 0.0) && (r.cd < 0.0)) && !r.dyn) && ((d < 430.0) || (tg !== NIL))) {
        r.cd = rnd(0.9, 1.5)
        var atP = (d < 430.0) && (!(tg !== NIL) || (rnd01() < 0.45))
        var t2 = (atP ? P : tg)
        if (t2 !== NIL) {
          shotFx(r.x + r.face * 14.0, -26.0, t2.x, (atP ? -50.0 : -40.0), false)
          if (rnd01() < 0.2 + RK() * 0.03) {
            if atP {
              hurtPlayer(2.0, r.x)
            } else {
              tg.hp -= 1.0
              if (tg.hp <= 0.0) {
                knock(tg)
              }
            }
          }
        }
      }
      continue
    }
    if r.inDuel {
      r.moving = (false ? 1.0 : 0.0)
      r.pose = ""
      r.face = ((P.x > r.x) ? 1.0 : -1.0)
      continue
    }
    if ((dawn && (r.state != "flee")) && !r.boss) {
      r.state = "flee"
    }
    r.cd -= dt
    var dir = -r.side
    var blocked = false
    r.pose = ((r.type == "torch") ? "torch" : "")
    if (r.state == "flee") {
      dir = r.side
      r.x += dir * r.speed * 1.35 * dt
      r.face = dir
      r.ph += dt * (r.mounted ? 9.0 : r.speed * 0.2)
      r.moving = (true ? 1.0 : 0.0)
      if (abs(r.x) > HALF + 150.0) {
        T.raiders.splice(i, 1.0)
      }
      continue
    }
    var wk = ((r.side < 0.0) ? "wallW" : "wallE")
    var wb = T.b[wk]
    var wx = DEF[wk].x
    if ((((wb.lvl > 0.0) && (wb.dmg <= 0.0)) && !wb.build) && (((r.side < 0.0) ? r.x < wx - 30.0 : r.x > wx + 30.0))) {
      var stop = wx + r.side * (46.0 + r.z % 3.0 * 9.0)
      if (((r.side < 0.0) ? r.x >= stop : r.x <= stop)) {
        blocked = true
        if (r.type == "dyn") {
          boom(r.x, 70.0)
          wb.hp -= 70.0
          r.dead = true
          r.deadT = 3.0
        } else if (r.cd < 0.0) {
          r.cd = (r.mounted ? 0.8 : 1.0)
          wb.hp -= ((r.type == "boss") ? 9.0 : (r.mounted ? 4.5 : 3.2))
          wb.shake = 0.25
          puff(wx + r.side * 30.0, -rnd(10.0, 40.0), "chip", 3.0)
          SFX.hammer()
        }
        if (wb.hp <= 0.0) {
          wb.dmg = 1.0
          wb.hp = 0.0
          boomFx(wx)
          say(((r.side < 0.0) ? "West" : "East") + " gate is down", "raid")
        }
      }
    }
    if ((r.type != "torch") && (r.type != "dyn")) {
      var tg: Ent = NIL
      var bd = 250.0
      for p in T.people {
        if (p.job == "deputy") {
          var d = abs(p.x - r.x) + ((p.perch != 0.0) ? 80.0 : 0.0)
          if (d < bd) {
            bd = d
            tg = p
          }
        }
      }
      var dp = abs(P.x - r.x)
      if (((tg !== NIL) || (dp < 250.0)) && (r.shootCd == 0.0)) {
        r.shootCd = rnd(1.0, 2.0)
      }
      if (r.shootCd != 0.0) {
        r.shootCd -= dt
        if ((r.shootCd < 0.0) && ((tg !== NIL) || (dp < 250.0))) {
          r.shootCd = rnd(2.2, 3.4)
          var atP = (dp < 250.0) && (!(tg !== NIL) || (rnd01() < 0.4))
          r.pose = "aim"
          r.aimT = 0.4
          shotFx(r.x - r.side * 14.0, (r.mounted ? -56.0 : -26.0), (atP ? P.x : tg.x), (atP ? -50.0 : or(tg.perch, 0.0) - 24.0), false)
          if (rnd01() < (r.boss ? 0.4 : 0.2)) {
            if atP {
              hurtPlayer((r.boss ? 4.0 : 2.0), r.x)
            } else {
              tg.hp -= 1.0
              tg.stun = 0.5
              if (tg.hp <= 0.0) {
                knock(tg)
              }
            }
          }
        }
      }
    }
    if (r.aimT > 0.0) {
      r.aimT -= dt
      r.pose = "aim"
      r.aim = 0.0
    }
    if !blocked {
      if (r.loot != "") {
        r.lootT -= dt
        r.moving = (false ? 1.0 : 0.0)
        if (r.lootT <= 0.0) {
          var b = T.b[r.loot]
          if (r.type == "torch") {
            b.fire = 1.0
            say(DEF[r.loot].name + " is on fire", "fire")
          } else {
            b.dmg = 1.0
            if (r.loot == "hall") {
              var lost = ceil(G.coins / 2.0)
              G.coins -= lost
              say("The hall is robbed. " + str(lost) + " coins gone", "raid")
            } else {
              say(DEF[r.loot].name + " is wrecked", "raid")
            }
          }
          puff(DEF[r.loot].x, -30.0, "chip", 12.0)
          r.state = "flee"
          r.loot = ""
        }
        continue
      }
      for p in T.people {
        if ((((p.job != "drifter") && (p.job != "deputy")) && !(p.stun != 0.0)) && (abs(p.x - r.x) < 16.0)) {
          knock(p)
          break
        }
        if ((((p.job == "deputy") && !(p.perch != 0.0)) && (abs(p.x - r.x) < 12.0)) && (r.cd < 0.0)) {
          r.cd = 1.0
          p.hp -= 1.0
          if (p.hp <= 0.0) {
            knock(p)
          }
        }
      }
      if (((abs(P.x - r.x) < 20.0) && (r.cd < 0.0)) && (P.down <= 0.0)) {
        r.cd = 1.1
        hurtPlayer(3.0, r.x)
      }
      for g in rngDown(T.ground.length - 1.0, 0.0) {
        if ((abs(T.ground[g].x - r.x) < 12.0) && (T.ground[g].y >= (-1.0))) {
          T.ground.splice(g, 1.0)
          r.got = or(r.got, 0.0) + 1.0
        }
      }
      for k in BKEYS {
        var b = T.b[k]
        var d = DEF[k]
        if (((((k.startsWith("wall") || k.startsWith("tower")) || (b.lvl == 0.0)) || (b.dmg > 0.0)) || (b.fire > 0.0)) || ((k == "hall") && (b.lvl == 1.0))) {
          continue
        }
        if (((abs(d.x - r.x) < 14.0) && !T.raiders.jsome({ q in return (q.loot == k) })) && ((r.type == "torch") || (rnd01() < 0.5))) {
          r.loot = k
          r.lootT = ((r.type == "torch") ? 1.6 : 3.2)
          break
        }
      }
      if ((r.got >= 3.0) && !r.boss) {
        r.state = "flee"
      }
      r.x += dir * r.speed * dt
      r.face = dir
      r.ph += dt * (r.mounted ? 8.5 : r.speed * 0.2)
      r.moving = (true ? 1.0 : 0.0)
      if (abs(r.x) < 30.0) {
        if r.boss {
          r.side = -r.side
          r.x += dir * 40.0
        } else {
          r.state = "flee"
        }
      }
    } else {
      r.moving = (false ? 1.0 : 0.0)
      r.face = dir
      if (r.type != "torch") {
        r.pose = "aim"
        r.aim = 0.3
      }
    }
  }
  for k in ["wallW", "wallE"] {
    if (T.b[k].shake > 0.0) {
      T.b[k].shake -= dt
    }
  }
}
func boomFx(_ x: Double) {
  SFX.boom()
  G.cam.shake = 9.0
  puff(x, -20.0, "chip", 30.0)
  puff(x, -20.0, "spark", 24.0)
  puff(x, -30.0, "smoke", 12.0)
  T.fx.append(Ent.mk { $0.k = "boom"; $0.x = x; $0.y = -20.0; $0.t = 0.0; $0.max = 0.5 })
  G.flash = max(G.flash, 0.5)
}
func boom(_ x: Double, _ rad: Double) {
  boomFx(x)
  for r in T.raiders {
    if ((!r.dead && (abs(r.x - x) < rad)) && !r.boss) {
      hitRaider(r, 3.0)
    }
  }
  if (abs(P.x - x) < rad * 0.7) {
    hurtPlayer(3.0, x)
  }
}
func hurtPlayer(_ n: Double, _ fromX: Double) {
  if (((P.hurt > 0.0) || (P.down > 0.0)) || (G.mode != "play")) {
    return
  }
  P.hurt = 1.1
  SFX.hurt()
  G.cam.shake = 6.0
  puff(P.x, -40.0, "dust", 6.0)
  if (G.coins <= 0.0) {
    P.down = 1.0
    return
  }
  var lost = min(G.coins, n)
  G.coins -= lost
  for i in rng(0.0, lost) {
    T.ground.append(Ent.mk { $0.x = P.x; $0.t = 0.0; $0.own = false; $0.vx = ((fromX < P.x) ? 1.0 : -1.0) * rnd(20.0, 90.0) + rnd(-30.0, 30.0); $0.y = -50.0; $0.vy = -rnd(60.0, 160.0); $0.spin = 0.0 })
  }
}
func startPosse() {
  P.posse = true
  var n = 0.0
  for p in T.people {
    if (p.job == "deputy") {
      p.posse = true
      p.coat = [0.0, 2.0, 3.0, 4.0, 5.0][postInc(&n, 1.0) % 5.0]
    }
  }
  SFX.neigh()
  SFX.done()
  say("Posse is up. Ride east, off the end of the road", "posse")
}
func endPosse() {
  if !P.posse {
    return
  }
  P.posse = false
  for p in T.people {
    p.posse = false
  }
}
func hideHit(_ d: Double) {
  var d = d
  var h = T.hide
  if !h.alive {
    return
  }
  if T.hide.def.jsome({ r in return !r.dead }) {
    d *= 0.25
  }
  h.hp -= d
  if (!h.blown && (h.hp < h.max * 0.5)) {
    h.blown = true
    var kx = HIDEX + 150.0
    boomFx(kx)
    after(0.25, {  boomFx(kx + 34.0) })
    G.slow = 0.35
    after(0.8, { 
      G.slow = 1.0
    })
    say("The powder store went up. Riders coming from the east", "fire")
    for r in T.raiders {
      if (((r.`guard` && !r.dead) && !r.sniper) && (abs(r.x - kx) < 80.0)) {
        hitRaider(r, 9.0)
      }
    }
    after(3.5, { 
      if !h.alive {
        return
      }
      var n = 2.0 + RK()
      for q in rng(0.0, n) {
        var r = addRaider("rider", HIDEX + 820.0 + q * 90.0)
        r.side = 1.0
      }
      G.pip = Ent.mk { $0.x = HIDEX + 700.0; $0.t = 0.0; $0.dur = 4.4; $0.side = 1.0 }
    })
  }
  puff(HIDEX + rnd(-20.0, 50.0), -rnd(10.0, 40.0), "chip", 2.0)
  if (h.hp <= 0.0) {
    h.alive = false
    h.burn = 40.0
    boomFx(HIDEX + 10.0)
    G.slow = 0.25
    after(0.9, { 
      G.slow = 1.0
    })
    for r in T.raiders {
      if (r.`guard` && !r.dead) {
        r.`guard` = false
        r.state = "flee"
      }
    }
    after(2.6, { 
      if (G.mode == "play") {
        startDuel()
      }
    })
  }
}
func startDuel() {
  var tw = TOWNS[T.i]
  endPosseKeep()
  G.mode = "duel"
  G.duel = Ent.mk { $0.dph = "walk"; $0.t = 0.0; $0.m = 0.0; $0.dir = 1.0; $0.speed = 0.95 + RK() * 0.28; $0.zone = 0.15 - RK() * 0.025; $0.miss = 0.0; $0.res = 0.0; $0.bx = HIDEX - 330.0 }
  P.x = HIDEX - 610.0
  P.vx = 0.0
  P.face = 1.0
  G.cam.tz = 1.55
  G.pip = NIL
  T.raiders = T.raiders.jfilter({ r in return r.dead })
  G.duelBoss = addRaider("boss", G.duel.bx, Ent.mk { $0.`guard` = false; $0.mounted = false; $0.face = 1.0; $0.state = "duel"; $0.inDuel = true })
  SFX.bell()
}
func endPosseKeep() {
}
func duelTap() {
  var d = G.duel
  if (!(d !== NIL) || (d.dph != "draw")) {
    return
  }
  var off = abs(d.m - 0.5)
  if (off < d.zone / 2.0) {
    d.dph = "won"
    d.t = 0.0
    G.slow = 0.2
    shotFx(P.x + 16.0, -58.0, d.bx, -26.0, true)
    G.duelBoss.dead = true
    G.duelBoss.deadT = -6.0
    G.flash = 0.5
    after(1.3, { 
      G.slow = 1.0
    })
  } else {
    d.miss += 1.0
    d.dph = "hit"
    d.t = 0.0
    shotFx(d.bx - 14.0, -26.0, P.x, -50.0, false)
    SFX.hurt()
    G.cam.shake = 8.0
    var lost = min(G.coins, 4.0)
    G.coins -= lost
    P.hurt = 0.8
    d.speed *= 1.12
  }
}
func duelTick(_ dt: Double) {
  var d = G.duel
  d.t += dt
  P.vx = 0.0
  if (d.dph == "walk") {
    if (floor(d.t / 0.8) != floor((d.t - dt) / 0.8)) {
      SFX.heart()
    }
    if (d.t > 3.4) {
      d.dph = "draw"
      d.t = 0.0
      d.m = 0.0
    }
  } else if (d.dph == "draw") {
    d.m += d.dir * dt * d.speed
    if (d.m > 1.0) {
      d.m = 1.0
      d.dir = -1.0
    }
    if (d.m < 0.0) {
      d.m = 0.0
      d.dir = 1.0
    }
    if (floor(d.t / 0.6) != floor((d.t - dt) / 0.6)) {
      SFX.heart()
    }
  } else if (d.dph == "hit") {
    if (d.t > 1.3) {
      if (d.miss >= 3.0) {
        d.dph = "lost"
        d.t = 0.0
      } else {
        d.dph = "draw"
        d.t = 0.0
      }
    }
  } else if (d.dph == "lost") {
    if ((d.t > 0.2) && !d.fled) {
      d.fled = true
      var b = G.duelBoss
      b.inDuel = false
      b.state = "flee"
      b.boss = false
      b.speed = 190.0
      b.side = 1.0
      SFX.lose()
      say(TOWNS[T.i].bossN + " broke for the hills. Here he comes again, mounted", "raid")
      T.hide.alive = false
      after(5.0, { 
        if !T.won {
          var nb = addRaider("boss", HIDEX + 760.0)
          nb.side = 1.0
          G.pip = Ent.mk { $0.x = HIDEX + 600.0; $0.t = 0.0; $0.dur = 4.0; $0.side = 1.0 }
        }
      })
    }
    if (d.t > 2.6) {
      G.mode = "play"
      G.duel = NIL
      G.cam.tz = 1.0
      endPosse()
    }
  } else if (d.dph == "won") {
    if (d.t > 2.4) {
      G.duel = NIL
      G.cam.tz = 1.0
      endPosse()
      townWon()
    }
  }
}
func bossDown() {
  if ((G.mode == "play") && !T.won) {
    G.slow = 0.25
    after(1.4, { 
      G.slow = 1.0
      townWon()
    })
  }
}
func townWon() {
  if T.won {
    return
  }
  T.won = true
  G.pip = NIL
  T.raidLeft = []
  for r in T.raiders {
    if !r.dead {
      r.state = "flee"
    }
  }
  SFX.win()
  var tw = TOWNS[T.i]
  var last = T.i == TOWNS.length - 1.0
  G.opened = max(G.opened, min(TOWNS.length, T.i + 2.0))
  if (T.i > 0.0) {
    G.towns[T.i - 1.0].won = true
  }
  for p in T.people {
    if (p.job != "drifter") {
      p.cheer = 6.0
    }
  }
  T.fwT = 10.0
  G.mode = "play"
  var bx2 = HIDEX - 330.0
  boomFx(HIDEX + 60.0)
  for i in rng(0.0, tw.bounty) {
    after(0.4 + i * 0.05, {  T.ground.append(Ent.mk { $0.x = bx2 + rnd(-150.0, 150.0); $0.t = 0.0; $0.own = true; $0.vx = rnd(-40.0, 40.0); $0.y = -rnd(20.0, 60.0); $0.vy = -rnd(60.0, 160.0); $0.spin = 0.0 }) })
  }
  T.income = NumMap.of([("bounty", tw.bounty)])
  save()
  G.cine = Ent.mk { $0.steps = [Ent.mk { $0.d = 1.4; $0.x = P.x; $0.z = 1.25 }, Ent.mk { $0.d = 4.6; $0.x = bx2; $0.z = 1.1; $0.capS = tw.bossN + " is finished."; $0.big = 1.0 }, Ent.mk { $0.d = 4.6; $0.x = bx2; $0.z = 1.0; $0.capS = "Bounty: " + str(tw.bounty) + " coins. Pick it up, then ride on east to " + TOWNS[T.i + 1.0].name + "." }]; $0.i = 0.0; $0.t = 0.0; $0.done = { 
    say(TOWNS[T.i - 1.0].name + " is free. The road east is open", "up")
  } }
}
func trainCars() -> [String] {
  var l = T.b.station.lvl
  var c: [String] = ["loco", "tender", "pass", "cattle"]
  if (l >= 2.0) {
    c.splice(2.0, 0.0, "pass")
  }
  if ((l >= 3.0) && T.trainNight) {
    c.splice(2.0, 0.0, "gat")
  }
  c.append("caboose")
  return c
}
func callTrain(_ night: Bool) {
  T.trainNight = night
  var cars = trainCars()
  T.train = Ent.mk { $0.x = HALF + 500.0; $0.v = -330.0; $0.cars = cars; $0.state = "in"; $0.t = 0.0; $0.cattle = 0.0; $0.stopX = DEF.station.x + DEF.station.w / 2.0 + 34.0; $0.night = (night ? 1.0 : 0.0); $0.gatCd = 0.0; $0.gatAim = Double.pi }
  if (abs(P.x - DEF.station.x) < 1700.0) {
    SFX.whistle()
  }
  T.train.wh = 1.4
  if !T.trainSeen {
    T.trainSeen = true
    G.cine = Ent.mk { $0.steps = [Ent.mk { $0.d = 1.0; $0.x = P.x; $0.z = 1.0 }, Ent.mk { $0.d = 7.5; $0.follow = "train"; $0.z = 0.86; $0.capS = "The first train into " + TOWNS[T.i].name + "." }, Ent.mk { $0.d = 1.2; $0.x = P.x; $0.z = 1.0 }]; $0.i = 0.0; $0.t = 0.0 }
  }
}
func trainTick(_ dt: Double) {
  var st = T.b.station
  if ((st.lvl > 0.0) && (T.rails < 1.0)) {
    T.rails = min(1.0, T.rails + dt / 26.0)
    var hx = DEF.station.x + 90.0 + (HALF + 300.0 - DEF.station.x - 90.0) * T.rails
    if (rnd01() < dt * 5.0) {
      puff(hx, -6.0, "spark", 2.0)
      if (abs(hx - P.x) < 700.0) {
        SFX.hammer()
      }
    }
    if (T.rails >= 1.0) {
      say("The line is open", "rail")
      T.trainDue = 0.02
    }
  }
  var tr = T.train
  if !(tr !== NIL) {
    if ((T.trainDue != 0.0) && (T.rails >= 1.0)) {
      T.trainDue -= dt / DAYLEN
      if (T.trainDue <= 0.0) {
        T.trainDue = 0.0
        callTrain(T.trainDueNight)
      }
    }
    return
  }
  tr.t += dt
  var sp = abs(tr.v)
  tr.stack = [tr.x + 26.0, -116.0]
  tr.cyl = [tr.x + 18.0, -32.0]
  do {
    var off = 0.0
    tr.gatP = []
    for k in tr.cars {
      if (k == "gat") {
        tr.gatP = [tr.x + off + CARLEN["gat"] / 2.0, -76.0]
      }
      off += CARLEN[k] + 5.0
    }
  }
  if (true && (sp > 4.0)) {
    tr.chuffT = or(tr.chuffT, 0.0) - dt
    if (tr.chuffT <= 0.0) {
      tr.chuffT = clamp(34.0 / sp, 0.09, 0.6)
      puff(tr.stack[0.0], tr.stack[1.0], "loco", 2.0)
      if (abs(tr.x - P.x) < 900.0) {
        SFX.chuff(0.16 * clamp(1.0 - abs(tr.x - P.x) / 900.0, 0.0, 1.0))
      }
    }
  }
  if (tr.wh > 0.0) {
    tr.wh -= dt
    if (rnd01() < dt * 30.0) {
      puff(tr.x + 112.0, -86.0, "wsteam")
    }
  }
  if (tr.state == "in") {
    var d = tr.x - tr.stopX
    if (((d < 280.0) && (d > 6.0)) && (rnd01() < dt * 26.0)) {
      puff(tr.x + [26.0, 44.0, 82.0, 116.0][trunc(rnd01() * 4.0)] + rnd(-3.0, 3.0), -11.0, "spark")
    }
    tr.v = -clamp(d * 0.9 + 14.0, 14.0, 330.0)
    tr.x += tr.v * dt
    if ((abs(tr.x - P.x) < 700.0) && (sp > 80.0)) {
      G.cam.shake = max(G.cam.shake, 1.5)
    }
    if ((true && (d < 300.0)) && (rnd01() < dt * 14.0)) {
      puff(tr.cyl[0.0], tr.cyl[1.0], "steam")
    }
    if (d < 2.0) {
      tr.state = "stop"
      tr.v = 0.0
      tr.t = 0.0
      SFX.bell()
      for i in rng(0.0, 8.0) {
        puff(tr.cyl[0.0], tr.cyl[1.0], "steam")
      }
      var pay = st.lvl * 3.0
      var sold = T.cows.length
      var price = 3.0 + ((T.b.ranch.lvl >= 3.0) ? 1.0 : 0.0)
      if !(tr.night != 0.0) {
        for i in rng(0.0, pay) {
          dropCoin(DEF.station.x + rnd(-90.0, 90.0))
        }
        tr.cattle = sold
        if (sold != 0.0) {
          for cw in T.cows {
            puff(cw.x, -14.0, "dust", 3.0)
          }
          T.cows = []
          for i in rng(0.0, sold * price) {
            dropCoin(DEF.station.x + rnd(-110.0, 110.0))
          }
          SFX.cow()
        }
        T.income["train"] = or(T.income["train"], 0.0) + pay + sold * price
        var n = min(st.lvl, 2.0)
        for i in rng(0.0, n) {
          var p = addPerson("idle", DEF.station.x + 60.0 + i * 24.0)
          p.tx = rnd(-200.0, 200.0)
        }
        say("Train is in: payroll" + ((sold != 0.0) ? ", " + str(sold) + " head sold" : "") + ", " + str(n) + " new hands", "rail")
      } else {
        say("The night train holds the east road", "rail")
      }
    }
  } else if (tr.state == "stop") {
    var leave = ((tr.night != 0.0) ? !isNight(T.tod) && (T.tod > 0.02) && (T.tod < 0.5) : tr.t > 24.0)
    if (tr.cars.jincludes("gat") && true) {
      tr.gatCd -= dt
      var tg: Ent = NIL
      var bd = 760.0
      for r in T.raiders {
        if (r.dead || r.`guard`) {
          continue
        }
        var d = abs(r.x - tr.gatP[0.0])
        if (d < bd) {
          bd = d
          tg = r
        }
      }
      if (tg !== NIL) {
        var want = atan2(-24.0 - tr.gatP[1.0] + 10.0, tg.x - tr.gatP[0.0])
        tr.gatAim = want
        if (tr.gatCd <= 0.0) {
          tr.gatCd = 0.085
          var mx = tr.gatP[0.0] + cos(want) * 34.0
          var my = tr.gatP[1.0] + sin(want) * 34.0
          T.fx.append(Ent.mk { $0.k = "tracer"; $0.x = mx; $0.y = my; $0.tx = tg.x + rnd(-14.0, 14.0); $0.ty = -rnd(4.0, 40.0); $0.t = 0.0; $0.max = 0.06; $0.hot = 1.0 })
          puff(mx, my, "flash")
          T.muz = Ent.mk { $0.x = mx; $0.y = my; $0.t = 0.05 }
          if (abs(mx - P.x) < 1000.0) {
            SFX.gat()
          }
          if (rnd01() < 0.3) {
            hitRaider(tg, 1.0)
          }
        }
      }
    }
    if leave {
      tr.state = "out"
      tr.t = 0.0
      tr.wh = 1.2
      if (abs(tr.x - P.x) < 1500.0) {
        SFX.whistle()
      }
    }
  } else {
    tr.v = min(300.0, tr.v + dt * 46.0)
    tr.x += tr.v * dt
    if ((true && (tr.t < 3.0)) && (rnd01() < dt * 16.0)) {
      puff(tr.cyl[0.0], tr.cyl[1.0], "steam")
    }
    if (tr.x > HALF + 700.0) {
      T.train = NIL
    }
  }
}
func herdTick(_ dt: Double) {
  for cw in T.cows {
    if (cw.air != 0.0) {
      continue
    }
    cw.wait -= dt
    if (abs(cw.tx - cw.x) > 3.0) {
      cw.face = ((cw.tx > cw.x) ? 1.0 : -1.0)
      var sp = ((cw.scare > 0.0) ? 120.0 : 16.0)
      cw.x += cw.face * sp * dt
      cw.ph += dt * ((cw.scare > 0.0) ? 14.0 : 4.0)
      cw.moving = (true ? 1.0 : 0.0)
      cw.graze = (false ? 1.0 : 0.0)
    } else {
      cw.moving = (false ? 1.0 : 0.0)
      cw.graze = (cw.wait > 2.0 ? 1.0 : 0.0)
      if (cw.wait < 0.0) {
        cw.wait = rnd(4.0, 12.0)
        cw.tx = DEF.ranch.x + rnd(-260.0, 200.0)
      }
    }
    if (cw.scare > 0.0) {
      cw.scare -= dt
    }
  }
  for i in rngDown(T.wild.length - 1.0, 0.0) {
    var h = T.wild[i]
    if h.roped {
      var d = P.x - P.face * 54.0 - h.x
      h.face = ((abs(d) > 6.0) ? ((d > 0.0) ? 1.0 : -1.0) : P.face)
      var sp = min(abs(d) * 3.0, 300.0)
      if (abs(d) > 6.0) {
        h.x += h.face * sp * dt
        h.ph += dt * (4.0 + sp * 0.05)
      }
      h.speed = sp / 160.0
      if (abs(P.x - ((T.b.stable.lvl != 0.0) ? DEF.stable.x : 0.0)) < 110.0) {
        T.wild.splice(i, 1.0)
        var n = 5.0 + T.b.stable.lvl * 2.0
        give(n, h.x, -40.0)
        SFX.neigh()
        say("Mustang sold: " + str(n) + " coins", "horse")
        T.income["wild"] = or(T.income["wild"], 0.0) + n
      }
      continue
    }
    h.x += h.dir * h.v * dt
    h.face = h.dir
    h.ph += dt * (4.0 + h.v * 0.05)
    h.speed = h.v / 160.0
    var d = abs(h.x - P.x)
    if ((d < 230.0) && (h.v < 215.0)) {
      h.v += dt * 120.0
    }
    if (((d < 46.0) && (abs(P.vx) > 150.0)) && !T.wild.jsome({ w in return w.roped })) {
      h.rope = or(h.rope, 0.0) + dt
      P.roping = 0.2
      if (h.rope > 0.9) {
        h.roped = true
        SFX.neigh()
        say("Roped. Lead it home", "horse")
      }
    } else {
      h.rope = max(0.0, or(h.rope, 0.0) - dt)
    }
    if (abs(h.x) > HALF + 300.0) {
      T.wild.splice(i, 1.0)
    }
  }
}
func weatherTick(_ dt: Double) {
  var w = T.wx
  var tw = TOWNS[T.i]
  w.next -= dt
  if (((w.next <= 0.0) && !(w.ev != "")) && (G.mode == "play")) {
    w.next = rnd(70.0, 130.0)
    var r = rnd01()
    var night = isNight(T.tod)
    if (((r < tw.twisterP * 0.5) && !night) && (T.day >= 2.0)) {
      w.ev = "twister"
      w.evT = 0.0
      say("The sky is going green", "twister")
    } else if (r < tw.twisterP * 0.5 + tw.storm) {
      w.ev = "storm"
      w.evT = 0.0
      w.dur = rnd(34.0, 52.0)
    } else if ((r < tw.twisterP * 0.5 + tw.storm + tw.dustwind) && !night) {
      w.ev = "dust"
      w.evT = 0.0
      say("Dust wall coming", "dust")
    } else if ((r < tw.twisterP * 0.5 + tw.storm + tw.dustwind + tw.snow) && (tw.snow > 0.0)) {
      w.ev = "snow"
      w.evT = 0.0
      w.dur = rnd(40.0, 70.0)
    } else if (((night && (T.cows.length != 0.0)) && (rnd01() < 0.5)) && !(w.ufo !== NIL)) {
      var cw = pick(T.cows)
      w.ufo = Ent.mk { $0.x = cw.x - 900.0; $0.y = -330.0; $0.cow = cw; $0.st = 0.0; $0.t = 0.0; $0.beam = 0.0 }
      SFX.ufo()
    } else if (((!night && (T.wild.length == 0.0)) && (T.tod > 0.08)) && (T.tod < 0.5)) {
      var dir = ((rnd01() < 0.5) ? 1.0 : -1.0)
      for i in rng(0.0, 3.0) {
        T.wild.append(Ent.mk { $0.x = -dir * (HALF + 200.0 + i * 70.0); $0.dir = dir; $0.v = 150.0 + i * 8.0; $0.ph = rnd(6.0); $0.coat = [2.0, 3.0, 4.0, 5.0, 6.0, 0.0][trunc(rnd01() * 6.0)]; $0.z = rnd(-2.0, 10.0); $0.face = dir })
      }
      say("Mustangs on the run. Gallop alongside to rope one", "horse")
    }
  }
  var stT = 0.0
  var rainT = 0.0
  var dustT = 0.0
  var snowT = 0.0
  if (w.ev == "storm") {
    w.evT += dt
    var k = w.evT / w.dur
    stT = ((k < 0.18) ? k / 0.18 : ((k > 0.85) ? (1.0 - k) / 0.15 : 1.0))
    rainT = clamp((k - 0.12) / 0.12, 0.0, 1.0) * ((k > 0.88) ? (1.0 - k) / 0.12 : 1.0)
    if (tw.land == "alpine") {
      snowT = rainT
      rainT = 0.0
    }
    if (stT > 0.7) {
      w.bolt -= dt
      if (w.bolt <= 0.0) {
        w.bolt = rnd(2.2, 7.0)
        lightning()
      }
    }
    if (k >= 1.0) {
      w.ev = ""
    }
  } else if (w.ev == "dust") {
    w.evT += dt
    dustT = ((w.evT < 6.0) ? w.evT / 6.0 : ((w.evT > 26.0) ? max(0.0, (32.0 - w.evT) / 6.0) : 1.0))
    if (w.evT > 32.0) {
      w.ev = ""
    }
  } else if (w.ev == "snow") {
    w.evT += dt
    var k = w.evT / w.dur
    snowT = ((k < 0.1) ? k / 0.1 : ((k > 0.9) ? (1.0 - k) / 0.1 : 1.0))
    stT = snowT * 0.4
    if (k >= 1.0) {
      w.ev = ""
    }
  } else if (w.ev == "twister") {
    w.evT += dt
    stT = clamp(w.evT / 8.0, 0.0, 1.0)
    if (((w.evT > 8.0) && !(w.twister !== NIL)) && !w.twDone) {
      var dir = ((rnd01() < 0.5) ? 1.0 : -1.0)
      w.twister = Ent.mk { $0.x = -dir * (HALF + 260.0); $0.dir = dir; $0.a = 0.0; $0.debris = []; $0.hit = NumMap() }
      for i in rng(0.0, 26.0) {
        w.twister.debris.append(Ent.mk { $0.kind = pick(["plank", "plank", "weed", "roof", "plank"]); $0.h = rnd(10.0, 300.0); $0.a = rnd(TAU); $0.w = rnd(3.0, 6.0); $0.spin = rnd(6.0); $0.s = rnd(4.0, 9.0); $0.v = 0.0 })
      }
      if (T.b.church.lvl != 0.0) {
        SFX.bell()
      }
      say("Twister! Get clear of it", "twister")
      G.cam.tz = 0.82
    }
    var t = w.twister
    if (t !== NIL) {
      t.x += t.dir * (78.0 + T.i * 6.0) * dt
      t.a = min(1.0, t.a + dt * 0.4)
      var dP = abs(t.x - P.x)
      G.cam.shake = max(G.cam.shake, clamp(1.0 - dP / 700.0, 0.0, 1.0) * 5.0)
      for d in t.debris {
        d.a += d.w * dt
        d.spin += dt * 5.0
        d.h += sin(G.t + d.s) * 12.0 * dt
      }
      if (rnd01() < dt * 10.0) {
        puff(t.x + rnd(-60.0, 60.0), -4.0, "dust")
      }
      for k in BKEYS {
        var b = T.b[k]
        var d = DEF[k]
        if (!(t.hit[k] != 0.0) && (abs(d.x - t.x) < 24.0)) {
          t.hit[k] = 1.0
          if ((((b.lvl > 0.0) && (k != "hall")) && !k.startsWith("wall")) && (rnd01() < 0.5)) {
            b.dmg = 1.0
            b.shake = 1.0
            puff(d.x, -50.0, "chip", 26.0)
            SFX.boom()
            say(d.name + " is torn open", "twister")
            for i in rng(0.0, 4.0) {
              t.debris.append(Ent.mk { $0.kind = ((i % 2.0 != 0.0) ? "roof" : "plank"); $0.h = rnd(40.0, 200.0); $0.a = rnd(TAU); $0.w = rnd(3.0, 6.0); $0.spin = 0.0; $0.s = rnd(5.0, 10.0); $0.v = 0.0 })
            }
          }
        }
      }
      for i in rngDown(T.cows.length - 1.0, 0.0) {
        var cw = T.cows[i]
        if ((!(cw.air != 0.0) && (abs(cw.x - t.x) < 50.0)) && (t.debris.jfilter({ d in return (d.kind == "cow") }).length < 4.0)) {
          cw.air = (true ? 1.0 : 0.0)
          SFX.cow()
          t.debris.append(Ent.mk { $0.kind = "cow"; $0.h = 20.0; $0.a = rnd(TAU); $0.w = 4.0; $0.spin = 0.0; $0.s = 0.0; $0.v = cw.v; $0.cow = cw; $0.rise = 1.0 })
        }
      }
      for d in t.debris {
        if ((d.rise != 0.0) && (d.h < 220.0)) {
          d.h += 50.0 * dt
        }
      }
      if (((dP < 56.0) && (P.down <= 0.0)) && (P.hurt <= 0.0)) {
        hurtPlayer(3.0, t.x)
        P.vx = ((P.x > t.x) ? 1.0 : -1.0) * 420.0
        say("Thrown clear", "twister")
      }
      if (abs(t.x) > HALF + 320.0) {
        for d in t.debris {
          if (d.cow !== NIL) {
            d.cow.air = (false ? 1.0 : 0.0)
            d.cow.x = clamp(t.x - t.dir * rnd(500.0, 1400.0), -HALF + 200.0, HALF - 200.0)
            d.cow.tx = d.cow.x
            d.cow.scare = 0.0
          }
        }
        w.twister = NIL
        w.twDone = true
        G.cam.tz = 1.0
      }
    }
    if (w.twDone && !(w.twister !== NIL)) {
      w.evT2 = or(w.evT2, 0.0) + dt
      stT = clamp(1.0 - w.evT2 / 8.0, 0.0, 1.0)
      rainT = stT * 0.6
      if (w.evT2 > 8.0) {
        w.ev = ""
        w.twDone = false
        w.evT2 = 0.0
      }
    }
  }
  w.storm += (stT - w.storm) * dt * 0.9
  w.rain += (rainT - w.rain) * dt * 0.8
  w.dust += (dustT - w.dust) * dt * 0.8
  w.snow += (snowT - w.snow) * dt * 0.6
  if (w.rain > 0.2) {
    w.wet = min(1.0, w.wet + dt * 0.07)
  } else {
    w.wet = max(0.0, w.wet - dt * 0.012)
  }
  if (w.snow > 0.2) {
    w.snowCover = min(1.0, w.snowCover + dt * 0.035)
  } else {
    w.snowCover = max(((tw.land == "alpine") ? 0.18 : 0.0), w.snowCover - dt * 0.004)
  }
  if (G.flash > 0.0) {
    G.flash = max(0.0, G.flash - dt * 3.2)
  }
  for k in BKEYS {
    var b = T.b[k]
    if (b.fire > 0.0) {
      b.fire += dt * 0.02
      if (w.rain > 0.4) {
        b.fire -= dt * 0.08
      }
      if (b.fire > 1.6) {
        b.fire = 0.0
        b.dmg = 1.0
        say(DEF[k].name + " burned", "fire")
      }
      if (b.fire < 0.0) {
        b.fire = 0.0
      }
    }
    if ((b.shake > 0.0) && !k.startsWith("wall")) {
      b.shake = max(0.0, b.shake - dt)
    }
  }
  if (T.hide.burn > 0.0) {
    T.hide.burn -= dt
  }
  var u = w.ufo
  if (u !== NIL) {
    u.t += dt
    if (u.st == 0.0) {
      u.x += (u.cow.x - u.x) * dt * 1.4
      u.y += (-250.0 - u.y) * dt
      if (abs(u.x - u.cow.x) < 6.0) {
        u.st = 1.0
        u.t = 0.0
        SFX.ufo()
      }
    } else if (u.st == 1.0) {
      u.beam = min(1.0, u.t)
      if (u.t > 1.0) {
        u.cow.air = (true ? 1.0 : 0.0)
        u.cow.lift = or(u.cow.lift, 0.0) + dt * 60.0
        u.cow.scale = clamp(1.0 - u.cow.lift / 260.0, 0.15, 1.0)
        if (u.cow.lift > 230.0) {
          var i = T.cows.jindexOf(u.cow)
          if (i >= 0.0) {
            T.cows.splice(i, 1.0)
          }
          u.st = 2.0
          u.t = 0.0
          SFX.ufo()
          say("Something took a cow", "ufo")
        }
      }
    } else {
      u.beam = max(0.0, 1.0 - u.t * 2.0)
      u.x += dt * (200.0 + u.t * 900.0)
      u.y -= dt * (40.0 + u.t * 300.0)
      if (u.t > 2.4) {
        w.ufo = NIL
      }
    }
  }
}
func lightning() {
  var w = T.wx
  var near = rnd01() < 0.5
  var x = (near ? P.x + rnd(-700.0, 700.0) : P.x + rnd(-1600.0, 1600.0))
  G.flash = 1.0
  w.boltX = x
  w.boltT = 0.22
  w.boltSeed = rnd01() * 100.0
  SFX.thunder((near ? 0.12 : 0.5 + rnd01()))
  if near {
    G.cam.shake = max(G.cam.shake, 4.0)
  }
  if (rnd01() < 0.16) {
    var k: String = ""
    var bd = 260.0
    for q in BKEYS {
      var b = T.b[q]
      if ((((((b.lvl > 0.0) && (b.fire <= 0.0)) && (b.dmg <= 0.0)) && (q != "hall")) && !q.startsWith("wall")) && (abs(DEF[q].x - x) < bd)) {
        bd = abs(DEF[q].x - x)
        k = q
      }
    }
    if (k != "") {
      w.boltX = DEF[k].x
      T.b[k].fire = 0.6
      say("Lightning hit the " + DEF[k].name.toLowerCase(), "fire")
      puff(DEF[k].x, -60.0, "spark", 20.0)
    }
  }
  for cw in T.cows {
    if (abs(cw.x - x) < 500.0) {
      cw.scare = 2.5
      cw.tx = cw.x + ((cw.x > x) ? 1.0 : -1.0) * rnd(80.0, 200.0)
    }
  }
}
func dawn() {
  if isHide() {
    T.day += 1.0
    save()
    return
  }
  T.day += 1.0
  var inc: NumMap = NumMap()
  var total = 0.0
  for k in BKEYS {
    var b = T.b[k]
    var d = DEF[k]
    if (((b.lvl > 0.0) && (b.dmg <= 0.0)) && (d.pay != 0.0)) {
      var n = d.pay * b.lvl + 1.0
      inc[k] = n
      total += n
      give(n, d.x, -60.0)
    }
  }
  if ((T.b.bank.lvl > 0.0) && (T.b.bank.dmg <= 0.0)) {
    var n = min(2.0 + T.b.bank.lvl * 2.0, floor(G.coins / 8.0) * T.b.bank.lvl)
    if (n > 0.0) {
      inc["interest"] = n
      total += n
      give(n, DEF.bank.x)
    }
  }
  var odd = min(6.0, jobCount("idle"))
  if (odd != 0.0) {
    inc["hands"] = odd
    total += odd
    give(odd, DEF.hall.x + 60.0)
  }
  var rn = jobCount("rancher")
  var cap = min(14.0, rn * 2.0 * max(1.0, T.b.ranch.lvl))
  if (T.cows.length != 0.0) {
    var n = ceil(T.cows.length * 0.5)
    inc["cattle"] = n
    total += n
    give(n, DEF.ranch.x)
  }
  do {
    var i = 0.0
    while ((i < rn) && (T.cows.length < cap)) {
      T.cows.append(Ent.mk { $0.x = DEF.ranch.x + rnd(-240.0, 180.0); $0.tx = DEF.ranch.x + rnd(-240.0, 180.0); $0.z = rnd(-4.0, 6.0); $0.face = 1.0; $0.ph = rnd(6.0); $0.v = trunc(rnd01() * 4.0); $0.wait = rnd(5.0) })
      i += 1.0
    }
  }
  for cx in [CAMPW, CAMPE] {
    var have = T.people.jfilter({ p in return ((p.job == "drifter") && (abs(p.x - cx) < 400.0)) }).length
    var want = 2.0 + ((T.b.saloon.lvl > 0.0) ? 1.0 : 0.0) + ((T.day > 4.0) ? 1.0 : 0.0)
    do {
      var i = have
      while (i < min(want, have + 2.0)) {
        _ = addPerson("drifter", cx + rnd(-90.0, 90.0))
        i += 1.0
      }
    }
  }
  if ((T.b.station.lvl > 0.0) && (T.rails >= 1.0)) {
    T.trainDue = 0.03
    T.trainDueNight = false
  }
  tone(620.0, 0.1, "sawtooth", 0.028, 1.25, 0.0)
  tone(780.0, 0.1, "sawtooth", 0.028, 1.1, 0.14)
  tone(780.0, 0.1, "sawtooth", 0.028, 1.1, 0.28)
  tone(930.0, 0.5, "sawtooth", 0.03, 0.72, 0.42)
  if (T.day % 5.0 == 0.0) {
    give(5.0, DEF.hall.x, -80.0)
    for p in T.people {
      p.cheer = 2.2
    }
    after(9.0, {  say("Founders Day: the town gives you 5 coins", "coin") })
  } else if ((T.i == 0.0) && (T.day == 2.0)) {
    after(9.0, {  say("Hold the coin button by a building to build it up", "up") })
  } else if ((T.i == 0.0) && (T.day == 3.0)) {
    after(9.0, {  say("Toss a coin to a drifter to give the town a new hand", "idle") })
  } else if ((T.i == 0.0) && (T.day == 4.0)) {
    after(9.0, {  say("Build the Town Hall all the way up to open the road east", "build") })
  }
  if (total > 0.0) {
    tone(880.0, 0.12, "triangle", 0.11, 0.0, 0.25)
    tone(1175.0, 0.12, "triangle", 0.11, 0.0, 0.36)
    tone(1568.0, 0.22, "triangle", 0.11, 0.0, 0.47)
  }
  endPosse()
  T.income = inc
  G.summary = Ent.mk { $0.t = 0.0; $0.inc = inc; $0.total = total; $0.day = T.day }
  T.wx.twDone = false
  save()
}
func dusk() {
  if isHide() {
    return
  }
  planRaid()
  if (T.raidLeft.length != 0.0) {
    say("Night is coming", "moon")
  }
  if ((((T.b.station.lvl >= 3.0) && (T.rails >= 1.0)) && !(T.train !== NIL)) && (T.raidLeft.length != 0.0)) {
    T.trainDue = 0.012
    T.trainDueNight = true
  }
  endPosse()
}
func playerTick(_ dt: Double, _ ax: Double) {
  P.tossCd -= dt
  P.shootCd -= dt
  if (P.armT > 0.0) {
    P.armT -= dt * 3.2
  }
  if (P.aimT > 0.0) {
    P.aimT -= dt
  }
  if (P.hurt > 0.0) {
    P.hurt -= dt
  }
  if (P.roping > 0.0) {
    P.roping -= dt
  }
  if (P.reload > 0.0) {
    P.reload -= dt
    if (P.reload <= 0.0) {
      P.ammo = gunStat().cap
      SFX.slot()
    }
  }
  if (P.down > 0.0) {
    P.down += dt
    P.vx *= 0.9
    if ((P.down > 3.2) && isHide()) {
      P.down = 0.0
      P.x = -950.0
      P.vx = 0.0
      G.fade = 1.0
      T.hide.hp = min(T.hide.max, T.hide.hp + T.hide.max * 0.25)
      say("You came to back down the trail", "church")
      return
    }
    if (P.down > 3.2) {
      P.down = 0.0
      P.x = 0.0
      P.vx = 0.0
      G.fade = 1.0
      T.tod = 0.9995
      T.raidLeft = []
      T.raiders = T.raiders.jfilter({ r in return (r.`guard` || r.boss) })
      var ks = BKEYS.jfilter({ k in return ((((T.b[k].lvl > 0.0) && (T.b[k].dmg <= 0.0)) && (k != "hall")) && !k.startsWith("wall")) })
      if (ks.length != 0.0) {
        T.b[pick(ks)].dmg = 1.0
      }
      say("Shot down. They carried you to the hall", "church")
    }
    return
  }
  var st = T.b.stable.lvl
  var trot = 150.0 * (1.0 + st * 0.07)
  var gal = 255.0 * (1.0 + st * 0.09)
  var want = ax != 0.0
  if want {
    P.face = ax
    P.ride += dt
  } else {
    P.ride = 0.0
  }
  var galloping = want && (P.ride > 0.75) && (P.wind > 0.02) && !P.winded
  if galloping {
    P.wind -= dt / (9.0 + st * 4.0)
    if (P.wind <= 0.0) {
      P.winded = true
      SFX.neigh()
    }
  } else {
    P.wind = min(1.0, P.wind + dt / (want ? 14.0 : 5.0))
    if (P.wind > 0.4) {
      P.winded = false
    }
  }
  var top = (galloping ? gal : trot)
  var tv = ax * top * ((T.wx.snowCover > 0.5) ? 0.92 : 1.0)
  P.vx += (tv - P.vx) * min(1.0, dt * (want ? (((sgn(tv) != sgn(P.vx)) && (abs(P.vx) > 20.0)) ? 7.0 : 3.2) : 6.5))
  P.x = clamp(P.x + P.vx * dt, -HALF - 40.0, HALF + 40.0)
  var sp = abs(P.vx)
  P.ph += dt * (3.6 + sp * 0.047)
  if (sp > 30.0) {
    P.hoofT = or(P.hoofT, 0.0) - dt
    if (P.hoofT <= 0.0) {
      P.hoofT = ((sp > 190.0) ? 0.115 : 0.2)
      SFX.hoof(0.05 + sp / 3200.0)
      if (rnd01() < 0.7) {
        puff(P.x - P.face * 14.0, -2.0, "dust")
      }
      if (sp > 190.0) {
        puff(P.x - P.face * 22.0, -3.0, "dust", 2.0)
        if (rnd01() < 0.5) {
          puff(P.x - P.face * 18.0, -2.0, "chip")
        }
      }
    }
  }
  if !(T.dog !== NIL) {
    T.dog = Ent.mk { $0.x = P.x - 60.0; $0.z = 17.0; $0.ph = 0.0; $0.face = 1.0; $0.sit = 0.0; $0.bark = 0.0; $0.sp = 0.0 }
  }
  var dg = T.dog
  var want2 = P.x - P.face * 36.0
  var dd = want2 - dg.x
  if (abs(dd) > 9.0) {
    var v = min(abs(dd) * 3.4, 300.0)
    dg.face = ((dd > 0.0) ? 1.0 : -1.0)
    dg.x += dg.face * v * dt
    dg.ph += dt * (6.0 + v * 0.09)
    dg.sp = v / 160.0
    dg.sit = 0.0
  } else {
    dg.sp = 0.0
    dg.sit += dt
    dg.face = P.face
  }
  if (dg.bark > 0.0) {
    dg.bark -= dt
  } else if (T.raiders.jsome({ r in return ((!r.dead && !r.`guard`) && (abs(r.x - dg.x) < 380.0)) }) && (rnd01() < dt * 1.4)) {
    dg.bark = 0.22
    dg.face = ((T.raiders.jfind({ r in return (!r.dead && !r.`guard`) }).x > dg.x) ? 1.0 : -1.0)
    tone(520.0, 0.07, "square", 0.05, 0.7)
    tone(430.0, 0.08, "square", 0.04, 0.7, 0.09)
  }
}
func townTick(_ dt: Double) {
  var t0 = T.tod
  if !(isFinal() && !T.won) {
    T.tod += dt / DAYLEN
  }
  if (T.tod >= 1.0) {
    T.tod -= 1.0
    dawn()
  }
  if ((t0 < 0.6) && (T.tod >= 0.6)) {
    dusk()
  }
  POSTS = posts()
  NEAR = NIL
  var bd = 150.0
  for p in POSTS {
    var d = abs(p.x - P.x)
    if (d < bd) {
      bd = d
      NEAR = p
    }
  }
  coinsTick(dt)
  peopleTick(dt)
  raidTick(dt)
  trainTick(dt)
  herdTick(dt)
  weatherTick(dt)
  partsTick(dt)
  for i in rngDown(T.fx.length - 1.0, 0.0) {
    T.fx[i].t += dt
    if (T.fx[i].t >= T.fx[i].max) {
      T.fx.splice(i, 1.0)
    }
  }
  if (T.muz !== NIL) {
    T.muz.t -= dt
    if (T.muz.t <= 0.0) {
      T.muz = NIL
    }
  }
  if (T.wx.boltT > 0.0) {
    T.wx.boltT -= dt
  }
  if (T.fwT > 0.0) {
    T.fwT -= dt
    if (rnd01() < dt * 2.2) {
      T.fwCol = pick([68719466570.0, 68719438426.0, 68710750463.0, 68714269439.0, 68711808922.0])
      puff(P.x + rnd(-420.0, 420.0), -rnd(170.0, 300.0), "fw", 34.0)
      if (rnd01() < 0.6) {
        burst(0.25, 900.0, "bandpass", 0.2, 1.0, rnd(0.1))
      }
    }
  }
  if ((P.posse && isNight(T.tod)) && !isHide()) {
    endPosse()
  }
  if ((((G.mode == "play") && (T !== TITLE_T)) && !(G.cine !== NIL)) && !G.leaving) {
    var E = EASTX()
    var Wx = WESTX()
    if eastOpen() {
      if !T.eastSaid {
        T.eastSaid = true
        G.opened = max(G.opened, T.i + 2.0)
        if !isHide() {
          say("The road east is open. Something is out there", "up")
        }
      }
      if (P.x > E + 24.0) {
        G.leaving = true
        travel(T.i + 1.0, "west")
      }
    } else if (!isFinal() && (P.x > E - 112.0)) {
      P.x = E - 112.0
      P.vx = min(0.0, P.vx)
      if !(T.eastCd > 0.0) {
        T.eastCd = 6.0
        say(((T.i == TOWNS.length - 1.0) ? "End of the line" : (isHide() ? "Finish it here first" : "Road closed. Raise the town hall all the way to open it")), "build")
      }
    }
    if ((T.i > 0.0) && (P.x < Wx - 24.0)) {
      G.leaving = true
      travel(T.i - 1.0, "east")
    } else if ((T.i == 0.0) && (P.x < -HALF - 30.0)) {
      P.x = -HALF - 30.0
      P.vx = max(0.0, P.vx)
    }
    if (T.eastCd > 0.0) {
      T.eastCd -= dt
    }
  }
}
