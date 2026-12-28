// Generated from 075-gallery.js. Do not edit by hand.
import Foundation

var GALB: [Ent] = [Ent.mk { $0.k = "mansion"; $0.l = 3.0; $0.x = -360.0 }, Ent.mk { $0.k = "saloon"; $0.l = 4.0; $0.x = -152.0 }, Ent.mk { $0.k = "hall"; $0.l = 3.0; $0.x = 40.0 }, Ent.mk { $0.k = "store"; $0.l = 3.0; $0.x = 214.0 }, Ent.mk { $0.k = "bank"; $0.l = 3.0; $0.x = 384.0 }]
var GWAVE: [Ent] = [Ent.mk { $0.n = 8.0; $0.max = 2.0; $0.aim = 2.5; $0.gap = [0.7, 1.3] }, Ent.mk { $0.n = 12.0; $0.max = 3.0; $0.aim = 2.0; $0.gap = [0.5, 1.0] }, Ent.mk { $0.n = 16.0; $0.max = 4.0; $0.aim = 1.6; $0.gap = [0.35, 0.8] }]
func galSlots() -> [Ent] {
  var out: [Ent] = []
  for gb in GALB {
    var key = gb.k
    var lvl = gb.l
    var x = gb.x
    var sp = sprite(key, lvl)
    for w in sp.wins {
      if ((w.w >= 12.0) && (w.h >= 14.0)) {
        out.append(Ent.mk { $0.x = x + w.x; $0.y = w.y; $0.w = w.w; $0.h = w.h; $0.win = true })
      }
    }
    if (((key == "saloon") || (key == "store")) || (key == "bank")) {
      for dx in [-0.28, 0.28] {
        out.append(Ent.mk { $0.x = x + (sp.bx1 - sp.bx0) * dx - 8.0; $0.y = -sp.top - 21.0; $0.w = 16.0; $0.h = 21.0; $0.roof = (true ? 1.0 : 0.0) })
      }
    }
  }
  for bxx in [-262.0, -50.0, 128.0, 300.0] {
    out.append(Ent.mk { $0.x = bxx - 8.0; $0.y = -33.0; $0.w = 16.0; $0.h = 29.0; $0.cover = (true ? 1.0 : 0.0); $0.bx = bxx })
  }
  return out
}
func startGallery() {
  var fit = min(1.06, W / S / 960.0)
  G.mode = "gallery"
  G.gal = Ent.mk { $0.slots = galSlots(); $0.tg = []; $0.wave = 0.0; $0.left = GWAVE[0.0].n; $0.queueN = GWAVE[0.0].n; $0.spawnT = 1.6; $0.hearts = 5.0; $0.ammo = 6.0; $0.reload = 0.0; $0.t = 0.0; $0.banner = 2.6; $0.broken = []; $0.bossT = NIL; $0.bossHp = 6.0; $0.zoom = fit; $0.hint = 7.0; $0.over = 0.0; $0.kills = 0.0 }
  P.x = 40.0
  P.vx = 0.0
  P.face = 1.0
  P.posse = false
  G.cam.x = 0.0
  G.cam.tz = fit
  T.raiders = []
  uiGal(true)
}
func endGallery() {
  uiGal(false)
  G.gal = NIL
  G.cam.tz = 1.0
}
func galSpawn(_ kind: String) -> Ent {
  var g = G.gal
  var free = g.slots.jfilter({ s in return !g.tg.jsome({ t in return (t.slot === s) }) })
  if !(free.length != 0.0) {
    return NIL
  }
  var sl = ((kind == "boss") ? pick(free.jfilter({ s in return (s.win || (s.roof != 0.0)) })) : pick(free))
  var w = GWAVE[min(g.wave, 2.0)]
  var t = Ent.mk { $0.slot = sl; $0.kind = kind; $0.t = 0.0; $0.up = 0.0; $0.state = "rise"; $0.aim = ((kind == "boss") ? 1.25 : ((kind == "inn") ? 2.2 : w.aim * rnd(0.85, 1.15))); $0.seed = rnd01() * 99.0 }
  g.tg.append(t)
  return t
}
func galleryTap(_ px: Double, _ py: Double) {
  var g = G.gal
  if (((!(g !== NIL) || (g.over != 0.0)) || (g.banner > 1.2)) || (G.cine !== NIL)) {
    return
  }
  var s = S * G.cam.zoom
  var wx = G.cam.x + (px - W / 2.0) / s
  var wy = (py - GY) / s
  if (g.reload > 0.0) {
    return
  }
  if (g.ammo <= 0.0) {
    g.reload = 1.1
    tone(300.0, 0.05, "square", 0.05)
    return
  }
  g.ammo -= 1.0
  P.face = ((wx > P.x) ? 1.0 : -1.0)
  P.aimDir = P.face
  P.aimT = 0.3
  G.cam.shake = max(G.cam.shake, 1.4)
  var mx = P.x + P.face * 16.0
  var my = -58.0
  T.fx.append(Ent.mk { $0.k = "tracer"; $0.x = mx; $0.y = my; $0.tx = wx; $0.ty = wy; $0.t = 0.0; $0.max = 0.08 })
  puff(mx, my, "flash")
  puff(mx, my, "gsmoke", 2.0)
  T.muz = Ent.mk { $0.x = mx; $0.y = my; $0.t = 0.07 }
  SFX.shot(1.0)
  var hit: Ent = NIL
  for t in g.tg {
    if ((t.state != "rise") && (t.state != "aim")) {
      continue
    }
    var sl = t.slot
    if ((((wx > sl.x - 9.0) && (wx < sl.x + sl.w + 9.0)) && (wy > sl.y - 9.0)) && (wy < sl.y + sl.h + 9.0)) {
      hit = t
      break
    }
  }
  var sl2 = g.slots.jfind({ sl in return ((((sl.win && (wx > sl.x)) && (wx < sl.x + sl.w)) && (wy > sl.y)) && (wy < sl.y + sl.h)) })
  if ((sl2 !== NIL) && !g.broken.jincludes(sl2)) {
    g.broken.append(sl2)
    burst(0.22, 5200.0, "highpass", 0.2, 0.6)
    for i in rng(0.0, 8.0) {
      T.parts.append(Ent.mk { $0.x = wx; $0.y = wy; $0.kind = "chip"; $0.t = 0.0; $0.vx = rnd(-50.0, 50.0); $0.vy = rnd(-60.0, 20.0); $0.max = rnd(0.5, 0.9); $0.s = rnd(1.2, 2.4); $0.g = 260.0; $0.rot = rnd(6.0); $0.glass = 1.0 })
    }
  }
  if !(hit !== NIL) {
    puff(wx, wy, "chip", 3.0)
    puff(wx, wy, "dust", 1.0)
    if (g.ammo <= 0.0) {
      g.reload = 1.1
    }
    return
  }
  if (hit.kind == "inn") {
    hit.state = "gone"
    g.hearts -= 1.0
    SFX.hurt()
    say("That was one of the townsfolk", "idle")
    G.cam.shake = 6.0
  } else if (hit.kind == "boss") {
    g.bossHp -= 1.0
    hit.state = "hit"
    hit.t = 0.0
    SFX.hurt()
    puff(wx, wy, "chip", 6.0)
    if (g.bossHp <= 0.0) {
      g.over = 1.0
      G.slow = 0.25
      after(1.6, { 
        G.slow = 1.0
        finalWon()
      })
    }
  } else {
    hit.state = "hit"
    hit.t = 0.0
    g.left -= 1.0
    g.kills += 1.0
    puff(wx, wy, "chip", 5.0)
    tone(220.0, 0.12, "square", 0.08, 0.5)
    T.fx.append(Ent.mk { $0.k = "hat"; $0.x = hit.slot.x + hit.slot.w / 2.0; $0.y = hit.slot.y + 2.0; $0.vx = rnd(-40.0, 40.0); $0.vy = -rnd(70.0, 120.0); $0.t = 0.0; $0.max = 1.4; $0.col = 68705461794.0; $0.rot = rnd(6.0) })
  }
  if (g.ammo <= 0.0) {
    g.reload = 1.1
  }
  if (g.hearts <= 0.0) {
    galFail()
  }
}
func galFail() {
  var g = G.gal
  if (g.over != 0.0) {
    return
  }
  g.over = 2.0
  SFX.lose()
  G.fade = 1.6
  after(1.3, { 
    if !(G.gal !== NIL) {
      return
    }
    var w = g.wave
    g.tg = []
    g.hearts = 5.0
    g.ammo = 6.0
    g.reload = 0.0
    g.over = 0.0
    g.banner = 2.6
    g.spawnT = 1.8
    if (w < 3.0) {
      g.queueN = GWAVE[w].n; g.left = g.queueN
    } else {
      g.bossHp = 6.0
      g.bossT = NIL
    }
    say("Driven back. Go again", "raid")
  })
}
func galleryTick(_ dt: Double) {
  var g = G.gal
  if !(g !== NIL) {
    return
  }
  g.t += dt
  if (g.hint > 0.0) {
    g.hint -= dt
  }
  if (g.banner > 0.0) {
    g.banner -= dt
  }
  if (g.reload > 0.0) {
    g.reload -= dt
    if (g.reload <= 0.0) {
      g.ammo = 6.0
      SFX.slot()
    }
  }
  if ((g.over != 0.0) || (G.cine !== NIL)) {
    return
  }
  for i in rngDown(g.tg.length - 1.0, 0.0) {
    var t = g.tg[i]
    t.t += dt
    if (t.state == "rise") {
      t.up = min(1.0, t.up + dt * 4.5)
      if (t.up >= 1.0) {
        t.state = "aim"
        t.t = 0.0
      }
    } else if (t.state == "aim") {
      if (t.t >= t.aim) {
        if (t.kind == "inn") {
          t.state = "gone"
        } else {
          var sl = t.slot
          var sxx = sl.x + sl.w / 2.0
          var syy = sl.y + sl.h * 0.55
          T.fx.append(Ent.mk { $0.k = "tracer"; $0.x = sxx; $0.y = syy; $0.tx = P.x; $0.ty = -46.0; $0.t = 0.0; $0.max = 0.09 })
          puff(sxx, syy, "flash")
          T.muz = Ent.mk { $0.x = sxx; $0.y = syy; $0.t = 0.08 }
          SFX.shot(0.7)
          g.hearts -= 1.0
          P.hurt = 0.5
          G.cam.shake = 7.0
          SFX.hurt()
          puff(P.x, -40.0, "dust", 5.0)
          t.state = "gone"
          if (t.kind == "out") {
            g.queueN += 1.0
          }
          if (g.hearts <= 0.0) {
            galFail()
            return
          }
        }
      }
    } else if (t.state == "hit") {
      t.up = max(0.0, t.up - dt * 5.0)
      if (t.t > 0.35) {
        if ((t.kind == "boss") && (g.bossHp > 0.0)) {
          g.bossT = NIL
        }
        g.tg.splice(i, 1.0)
      }
    } else {
      t.up = max(0.0, t.up - dt * 5.0)
      if (t.up <= 0.0) {
        if (t.kind == "boss") {
          g.bossT = NIL
        }
        g.tg.splice(i, 1.0)
      }
    }
  }
  if (g.banner > 0.6) {
    return
  }
  if (g.wave < 3.0) {
    var w = GWAVE[g.wave]
    g.spawnT -= dt
    var live = g.tg.jfilter({ t in return ((t.kind == "out") && ((t.state == "rise") || (t.state == "aim"))) }).length
    if (((g.spawnT <= 0.0) && (live < w.max)) && (g.queueN > 0.0)) {
      g.spawnT = rnd(w.gap[0.0], w.gap[1.0])
      if ((rnd01() < 0.16) && !g.tg.jsome({ t in return (t.kind == "inn") })) {
        _ = galSpawn("inn")
      } else if (galSpawn("out") !== NIL) {
        g.queueN -= 1.0
      }
    }
    if ((g.left <= 0.0) && !g.tg.jsome({ t in return (t.kind == "out") })) {
      g.wave += 1.0
      g.tg = []
      g.banner = 2.8
      g.hearts = min(5.0, g.hearts + 1.0)
      SFX.done()
      if (g.wave < 3.0) {
        g.queueN = GWAVE[g.wave].n; g.left = g.queueN
        g.spawnT = 1.4
      } else {
        g.spawnT = 1.6
        SFX.bell()
      }
    }
  } else {
    g.spawnT -= dt
    if (!(g.bossT !== NIL) && (g.spawnT <= 0.0)) {
      g.bossT = galSpawn("boss")
      g.spawnT = rnd(0.5, 0.9)
      if ((rnd01() < 0.5) && !g.tg.jsome({ t in return (t.kind == "inn") })) {
        _ = galSpawn("inn")
      }
    }
  }
}
func finalWon() {
  var tw = TOWNS[T.i]
  endGallery()
  T.won = true
  for t in G.towns {
    t.won = true
  }
  G.mode = "play"
  SFX.win()
  T.fwT = 22.0
  T.tod = 0.6
  save()
  G.cine = Ent.mk { $0.steps = [Ent.mk { $0.d = 1.2; $0.x = 0.001; $0.z = 1.0 }, Ent.mk { $0.d = 5.0; $0.x = 0.001; $0.z = 1.0; $0.capS = tw.bossN + " is finished."; $0.big = 1.0 }, Ent.mk { $0.d = 5.5; $0.x = 0.001; $0.z = 1.0; $0.capS = "The line is open from end to end. They will say you built it."; $0.card = "story_victory" }]; $0.i = 0.0; $0.t = 0.0; $0.done = { 
    _ = showWon(true)
  } }
}
func drawBust(_ c: Ctx, _ t: Ent) {
  var sl = t.slot
  var cx = sl.x + sl.w / 2.0
  var by = sl.y + sl.h
  var k = sm(t.up)
  var aimK = (((t.state == "aim") && (t.kind != "inn")) ? clamp(t.t / t.aim, 0.0, 1.0) : 0.0)
  var sc = ((t.kind == "boss") ? 1.12 : 1.0)
  c.save()
  c.beginPath()
  c.rect(sl.x - (sl.win ? 0.0 : 4.0), sl.y - (sl.win ? 0.0 : 6.0), sl.w + (sl.win ? 0.0 : 8.0), sl.h + (sl.win ? 0.0 : 6.0))
  c.clip()
  if sl.win {
    c.fillStyle = 68703882250.0
    c.fillRect(sl.x, sl.y, sl.w, sl.h)
  }
  c.translate(cx, by + (1.0 - k) * 20.0 + ((t.state == "hit") ? t.t * 30.0 : 0.0))
  c.scale(sc, sc)
  if (t.state == "hit") {
    c.rotate(t.t * 2.2 * ((t.seed > 50.0) ? 1.0 : -1.0))
  }
  if (t.kind == "inn") {
    var fem = t.seed > 45.0
    c.fillStyle = (fem ? 68711770778.0 : 68716972451.0)
    c.fillRect(-5.0, -9.0, 10.0, 9.0)
    c.fillStyle = 68717424776.0
    c.beginPath()
    c.arc(0.0, -12.4, 3.6, 0.0, TAU)
    c.fill()
    for sx2 in [-7.4, 7.4] {
      c.strokeStyle = (fem ? 68711770778.0 : 68716972451.0)
      c.lineWidth = 2.4
      c.lineCap = "round"
      c.beginPath()
      c.moveTo(sx2 * 0.6, -7.0)
      c.lineTo(sx2, -13.0 + sin(G.t * 9.0 + t.seed) * 0.8)
      c.stroke()
      c.fillStyle = 68717424776.0
      c.beginPath()
      c.arc(sx2, -15.0 + sin(G.t * 9.0 + t.seed) * 0.8, 1.6, 0.0, TAU)
      c.fill()
    }
    if fem {
      c.fillStyle = 68718553298.0
      c.beginPath()
      c.arc(0.0, -13.4, 4.2, Double.pi * 0.95, Double.pi * 2.05)
      c.fill()
    } else {
      c.fillStyle = 68709665328.0
      c.beginPath()
      c.arc(0.0, -13.6, 3.6, Double.pi, 0.0)
      c.fill()
    }
    c.fillStyle = 68704539664.0
    c.fillRect(-1.8, -12.6, 1.0, 1.0)
    c.fillRect(0.9, -12.6, 1.0, 1.0)
  } else {
    var boss = t.kind == "boss"
    c.fillStyle = (boss ? 68704146202.0 : [68706511394.0, 68707564076.0, 68705724968.0][trunc(t.seed) % 3.0])
    c.beginPath()
    c.moveTo(-6.4, 0.0)
    c.lineTo(-5.6, -8.0)
    c.quadraticCurveTo(0.0, -10.6, 5.6, -8.0)
    c.lineTo(6.4, 0.0)
    c.fill()
    if boss {
      c.fillStyle = 68711752736.0
      c.fillRect(-5.8, -3.0, 11.6, 1.8)
      c.fillStyle = 68715847744.0
      for q in rng(0.0, 3.0) {
        c.fillRect(-0.6, -7.6 + q * 2.2, 1.2, 1.2)
      }
    }
    c.fillStyle = 68716372088.0
    c.beginPath()
    c.arc(0.0, -12.2, 3.7, 0.0, TAU)
    c.fill()
    c.fillStyle = (boss ? 68717962460.0 : 68711754530.0)
    c.beginPath()
    c.moveTo(-3.7, -11.6)
    c.lineTo(3.7, -11.6)
    c.lineTo(2.6, -7.6)
    c.lineTo(-2.6, -7.6)
    c.fill()
    c.fillStyle = 68704539664.0
    c.fillRect(-2.0, -13.2, 1.1, 1.0)
    c.fillRect(0.9, -13.2, 1.1, 1.0)
    c.fillRect(-2.6, -14.2, 2.0, 0.6)
    c.fillRect(0.6, -14.2, 2.0, 0.6)
    c.fillStyle = (boss ? 68704146202.0 : 68705461794.0)
    c.beginPath()
    c.ellipse(0.0, -15.2, (boss ? 8.0 : 6.8), 1.6, 0.0, 0.0, TAU)
    c.fill()
    c.beginPath()
    c.moveTo(-3.4, -15.2)
    c.quadraticCurveTo(-3.6, -20.4, 0.0, -20.0)
    c.quadraticCurveTo(3.6, -20.4, 3.4, -15.2)
    c.fill()
    if boss {
      c.fillStyle = 68715847744.0
      c.fillRect(-3.4, -16.6, 6.8, 1.0)
    }
    var ang = lerp(0.9, 0.0, sm(aimK * 1.6))
    c.save()
    c.translate(2.4, -6.4)
    c.rotate(ang)
    c.fillStyle = 68708612642.0
    c.fillRect(-4.0, -1.2, 6.0, 2.6)
    c.fillStyle = 68705726004.0
    c.fillRect(1.0, -1.0, 7.0 - aimK * 3.0, 1.8)
    c.fillStyle = 68703488522.0
    c.beginPath()
    c.arc(8.0 - aimK * 3.0, 0.0, 1.2 + aimK * 0.6, 0.0, TAU)
    c.fill()
    c.restore()
    if (aimK > 0.62) {
      var g2 = (aimK - 0.62) / 0.38
      c.fillStyle = RGBA(255.0, 250.0, 220.0, g2)
      c.beginPath()
      for q in rng(0.0, 8.0) {
        var a2 = q * TAU / 8.0 + G.t * 4.0
        var rr = ((q % 2.0 != 0.0) ? 1.0 : 3.0 + g2 * 4.5)
        c.lineTo(7.2 + cos(a2) * rr, -6.4 + sin(a2) * rr)
      }
      c.fill()
    }
  }
  c.restore()
  if sl.win {
    c.fillStyle = 6890509040.0
    c.fillRect(sl.x, sl.y, sl.w, sl.h)
  }
  if (((t.state == "aim") && (t.kind != "inn")) && (aimK > 0.4)) {
    var g3 = (aimK - 0.4) / 0.6
    c.strokeStyle = RGBA(255.0, 70.0, 50.0, 0.35 + 0.5 * g3)
    c.lineWidth = 1.2
    c.beginPath()
    c.arc(cx, sl.y + sl.h * 0.5, (sl.w * 0.5 + 9.0) * (1.5 - g3 * 0.5), 0.0, TAU)
    c.stroke()
  }
}
func drawGallery(_ c: Ctx) {
  setCam(c)
  var g = G.gal
  var K = bx(c)
  for gb in GALB {
    stamp(c, sprite(gb.k, gb.l), gb.x)
  }
  for sl in ((g !== NIL) ? g.broken : or(T.galBroken, [])) {
    c.fillStyle = 37782947848.0
    c.fillRect(sl.x, sl.y, sl.w, sl.h)
    c.strokeStyle = 48115413242.0
    c.lineWidth = 0.6
    c.beginPath()
    var cx = sl.x + sl.w * 0.5
    var cy = sl.y + sl.h * 0.5
    for q in rng(0.0, 7.0) {
      var a2 = q * 0.9 + sl.x
      c.moveTo(cx, cy)
      c.lineTo(cx + cos(a2) * sl.w * 0.6, cy + sin(a2) * sl.h * 0.6)
    }
    c.stroke()
  }
  if (g !== NIL) {
    for t in g.tg {
      if !(t.slot.cover != 0.0) {
        drawBust(c, t)
      }
    }
    T.galBroken = g.broken
  }
  for bxx in [-262.0, -50.0, 128.0, 300.0] {
    if (g !== NIL) {
      for t in g.tg {
        if ((t.slot.cover != 0.0) && (t.slot.bx == bxx)) {
          drawBust(c, t)
        }
      }
    }
    K.barrel(bxx - 5.0)
    K.barrel(bxx + 7.0, 0.9)
    K.crate(bxx - 22.0, 12.0)
  }
  if (SK.night > 0.2) {
    for gb in GALB {
      var key = gb.k
      var lvl = gb.l
      var x = gb.x
      var sp = sprite(key, lvl)
      for w in sp.wins {
        if (w.v < 0.3) {
          continue
        }
        c.fillStyle = RGBA(255.0, 196.0, 96.0, SK.night * 0.8)
        c.fillRect(x + w.x, w.y, w.w, w.h)
        if (w.w > 12.0) {
          light(x + w.x + w.w / 2.0, w.y + w.h / 2.0, 70.0, 68719457370.0, 0.7)
        }
      }
    }
  }
}
func drawGalHud(_ c: Ctx) {
  var g = G.gal
  if !(g !== NIL) {
    return
  }
  setScr(c)
  var u = clamp(W / 820.0, 0.72, 1.15)
  var pad = 10.0 * u
  c.textBaseline = "middle"
  pill(c, pad, pad, 5.0 * 22.0 * u + 14.0 * u, 30.0 * u, 49460809738.0)
  for i in rng(0.0, 5.0) {
    var hx = pad + 18.0 * u + i * 22.0 * u
    var hy = pad + 15.5 * u
    var r = 6.0 * u
    c.fillStyle = ((i < g.hearts) ? 68717397294.0 : 13756853448.0)
    c.beginPath()
    c.moveTo(hx, hy + r)
    c.bezierCurveTo(hx - r * 1.9, hy - r * 0.2, hx - r * 0.9, hy - r * 1.5, hx, hy - r * 0.5)
    c.bezierCurveTo(hx + r * 0.9, hy - r * 1.5, hx + r * 1.9, hy - r * 0.2, hx, hy + r)
    c.fill()
  }
  var lab = ((g.wave < 3.0) ? "Wave " + str(g.wave + 1.0) + " of 3" : TOWNS[T.i].bossN)
  c.font = "700 " + str(13.0 * u) + "px system-ui,sans-serif"
  var lw = c.measureText(lab).width + 30.0 * u
  var n = ((g.wave < 3.0) ? g.left : g.bossHp)
  var pw = n * 9.0 * u + 14.0 * u
  pill(c, (W - lw - pw - 6.0 * u) / 2.0, pad, lw, 30.0 * u, 49460809738.0)
  c.fillStyle = 68719013064.0
  c.textAlign = "center"
  c.fillText(lab, (W - lw - pw - 6.0 * u) / 2.0 + lw / 2.0, pad + 15.5 * u)
  if (n > 0.0) {
    var px0 = (W - lw - pw - 6.0 * u) / 2.0 + lw + 6.0 * u
    pill(c, px0, pad, pw, 30.0 * u, 49460809738.0)
    for i in rng(0.0, n) {
      c.fillStyle = ((g.wave < 3.0) ? 68719013064.0 : 68717397294.0)
      c.beginPath()
      c.arc(px0 + 11.0 * u + i * 9.0 * u, pad + 15.0 * u, 3.0 * u, 0.0, TAU)
      c.fill()
    }
  }
  var bw2 = 6.0 * 18.0 * u + 22.0 * u
  var bx0 = (W - bw2) / 2.0
  var by = H - 44.0 * u
  pill(c, bx0, by, bw2, 32.0 * u, 49460809738.0)
  for i in rng(0.0, 6.0) {
    var ax = bx0 + 20.0 * u + i * 18.0 * u
    var ay = by + 16.0 * u
    c.fillStyle = ((i < g.ammo) ? 68718610506.0 : 12381121736.0)
    c.beginPath()
    c.roundRect(ax - 3.4 * u, ay - 8.0 * u, 6.8 * u, 16.0 * u, 3.0 * u)
    c.fill()
    if (i < g.ammo) {
      c.fillStyle = 68714792490.0
      c.fillRect(ax - 3.4 * u, ay + 3.0 * u, 6.8 * u, 2.0 * u)
    }
  }
  if (g.reload > 0.0) {
    c.fillStyle = 68719465082.0
    c.beginPath()
    c.roundRect(bx0 + 8.0 * u, by + 27.0 * u, (bw2 - 16.0 * u) * (1.0 - g.reload / 1.1), 3.0 * u, 1.5 * u)
    c.fill()
  }
  if (g.banner > 0.0) {
    var a = clamp(g.banner / 0.4, 0.0, 1.0) * clamp((2.8 - g.banner) / 0.3, 0.0, 1.0)
    var txt = ((g.wave < 3.0) ? "WAVE " + str(g.wave + 1.0) : TOWNS[T.i].bossN.toUpperCase())
    c.globalAlpha = a
    c.textAlign = "center"
    c.font = str(38.0 * u) + "px " + FONT
    c.fillStyle = 41221619712.0
    c.fillText(txt, W / 2.0 + 2.0, H * 0.36 + 3.0)
    c.fillStyle = 68719469216.0
    c.fillText(txt, W / 2.0, H * 0.36)
    c.globalAlpha = 1.0
  }
  if ((g.hint > 0.0) && (g.banner <= 0.0)) {
    c.font = "700 " + str(13.0 * u) + "px system-ui,sans-serif"
    var ht = "Tap the gunmen before they fire. Leave the townsfolk be"
    var hw2 = c.measureText(ht).width + 28.0 * u
    c.globalAlpha = clamp(g.hint, 0.0, 1.0)
    pill(c, (W - hw2) / 2.0, pad + 38.0 * u, hw2, 26.0 * u, 59090931722.0)
    c.fillStyle = 68719013064.0
    c.textAlign = "center"
    c.fillText(ht, W / 2.0, pad + 51.5 * u)
    c.globalAlpha = 1.0
  }
}
