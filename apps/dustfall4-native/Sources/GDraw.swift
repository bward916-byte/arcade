// Generated from 07-draw.js. Do not edit by hand.
import Foundation

func icon(_ c: Ctx, _ name: String, _ x: Double, _ y: Double, _ s: Double, _ col: Double = 68718749376.0) {
  c.save()
  c.translate(x, y)
  c.scale(s / 10.0, s / 10.0)
  c.fillStyle = col
  c.strokeStyle = col
  c.lineWidth = 1.8
  c.lineCap = "round"
  c.lineJoin = "round"
  if (name == "coin") {
    c.fillStyle = 68714792490.0
    c.beginPath()
    c.arc(0.0, 0.0, 9.0, 0.0, TAU)
    c.fill()
    c.fillStyle = 68718610506.0
    c.beginPath()
    c.arc(0.0, 0.0, 7.4, 0.0, TAU)
    c.fill()
    c.fillStyle = 68719472808.0
    c.beginPath()
    c.arc(-2.4, -2.6, 2.6, 0.0, TAU)
    c.fill()
    c.fillStyle = 68714792490.0
    c.fillRect(-1.0, -4.0, 2.0, 8.0)
  } else if ((name == "builder") || (name == "hammer")) {
    c.save()
    c.rotate(-0.7)
    c.fillRect(-1.2, -6.0, 2.4, 15.0)
    c.fillRect(-6.0, -9.0, 12.0, 5.0)
    c.restore()
  } else if (name == "deputy") {
    c.beginPath()
    for i in rng(0.0, 10.0) {
      var a = i * Double.pi / 5.0 - Double.pi / 2.0
      var r = ((i % 2.0 != 0.0) ? 4.0 : 9.5)
      c.lineTo(cos(a) * r, sin(a) * r)
    }
    c.fill()
  } else if (name == "rancher") {
    c.beginPath()
    c.ellipse(1.0, -3.0, 7.0, 4.5, -0.3, 0.0, TAU)
    c.stroke()
    c.beginPath()
    c.moveTo(-4.0, 0.0)
    c.quadraticCurveTo(-8.0, 5.0, -3.0, 9.0)
    c.stroke()
  } else if (name == "idle") {
    c.beginPath()
    c.arc(0.0, -5.0, 3.6, 0.0, TAU)
    c.fill()
    c.beginPath()
    c.moveTo(-6.0, 9.0)
    c.quadraticCurveTo(-6.0, 0.0, 0.0, 0.0)
    c.quadraticCurveTo(6.0, 0.0, 6.0, 9.0)
    c.fill()
  } else if (name == "build") {
    c.beginPath()
    c.moveTo(-9.0, 0.0)
    c.lineTo(0.0, -9.0)
    c.lineTo(9.0, 0.0)
    c.lineTo(6.0, 0.0)
    c.lineTo(6.0, 9.0)
    c.lineTo(-6.0, 9.0)
    c.lineTo(-6.0, 0.0)
    c.fill()
  } else if (name == "up") {
    c.beginPath()
    c.moveTo(0.0, -9.0)
    c.lineTo(8.0, 0.0)
    c.lineTo(3.0, 0.0)
    c.lineTo(3.0, 9.0)
    c.lineTo(-3.0, 9.0)
    c.lineTo(-3.0, 0.0)
    c.lineTo(-8.0, 0.0)
    c.fill()
  } else if ((name == "posse") || (name == "horse")) {
    c.lineWidth = 3.4
    c.beginPath()
    c.arc(0.0, -1.0, 6.5, Double.pi * 0.82, Double.pi * 0.18, false)
    c.stroke()
  } else if (name == "raid") {
    c.beginPath()
    c.arc(0.0, -2.0, 7.0, 0.0, TAU)
    c.fill()
    c.fillRect(-4.0, 3.0, 8.0, 5.0)
    c.fillStyle = 68705457168.0
    c.beginPath()
    c.arc(-3.0, -2.0, 2.0, 0.0, TAU)
    c.arc(3.0, -2.0, 2.0, 0.0, TAU)
    c.fill()
  } else if (name == "fire") {
    c.beginPath()
    c.moveTo(0.0, -10.0)
    c.quadraticCurveTo(9.0, -1.0, 5.0, 6.0)
    c.quadraticCurveTo(0.0, 11.0, -5.0, 6.0)
    c.quadraticCurveTo(-9.0, -1.0, -2.0, -3.0)
    c.quadraticCurveTo(-1.0, -6.0, 0.0, -10.0)
    c.fill()
  } else if (name == "rail") {
    c.fillRect(-9.0, -5.0, 18.0, 2.0)
    c.fillRect(-9.0, 3.0, 18.0, 2.0)
    do {
      var i = -7.0
      while (i < 8.0) {
        c.fillRect(i, -7.0, 2.0, 12.0)
        i += 5.0
      }
    }
  } else if (name == "moon") {
    c.beginPath()
    c.arc(0.0, 0.0, 8.0, 0.0, TAU)
    c.fill()
    c.globalCompositeOperation = "destination-out"
    c.beginPath()
    c.arc(4.0, -3.0, 7.0, 0.0, TAU)
    c.fill()
  } else if (name == "twister") {
    for i in rng(0.0, 4.0) {
      c.fillRect(-9.0 + i * 2.4, -8.0 + i * 4.6, 18.0 - i * 4.8, 2.6)
    }
  } else if (name == "dust") {
    for i in rng(0.0, 3.0) {
      c.beginPath()
      c.moveTo(-9.0, -5.0 + i * 5.0)
      c.quadraticCurveTo(0.0, -9.0 + i * 5.0, 9.0, -5.0 + i * 5.0)
      c.stroke()
    }
  } else if (name == "ufo") {
    c.beginPath()
    c.ellipse(0.0, 1.0, 9.0, 3.4, 0.0, 0.0, TAU)
    c.fill()
    c.beginPath()
    c.arc(0.0, -1.0, 4.0, Double.pi, 0.0)
    c.fill()
  } else if (name == "church") {
    c.fillRect(-1.3, -9.0, 2.6, 18.0)
    c.fillRect(-6.0, -4.0, 12.0, 2.6)
  } else if (name == "cattle") {
    c.beginPath()
    c.ellipse(0.0, 2.0, 5.0, 6.0, 0.0, 0.0, TAU)
    c.fill()
    c.beginPath()
    c.moveTo(-4.0, -2.0)
    c.quadraticCurveTo(-10.0, -4.0, -9.0, -9.0)
    c.moveTo(4.0, -2.0)
    c.quadraticCurveTo(10.0, -4.0, 9.0, -9.0)
    c.stroke()
  } else if (name == "gun") {
    c.fillRect(-9.0, -5.0, 15.0, 4.0)
    c.fillRect(3.0, -5.0, 6.0, 2.4)
    c.save()
    c.translate(-6.0, -1.0)
    c.rotate(0.25)
    c.fillRect(-2.0, 0.0, 5.0, 9.0)
    c.restore()
    c.fillRect(-2.0, -1.0, 3.0, 3.0)
  } else if (name == "sun") {
    c.beginPath()
    c.arc(0.0, 0.0, 5.0, 0.0, TAU)
    c.fill()
    for i in rng(0.0, 8.0) {
      var a = i * TAU / 8.0
      c.beginPath()
      c.moveTo(cos(a) * 7.0, sin(a) * 7.0)
      c.lineTo(cos(a) * 9.5, sin(a) * 9.5)
      c.stroke()
    }
  }
  c.restore()
}
func pill(_ c: Ctx, _ x: Double, _ y: Double, _ w: Double, _ h: Double, _ col: Double) {
  c.fillStyle = col
  c.beginPath()
  c.roundRect(x, y, w, h, h / 2.0)
  c.fill()
}
func coinAt(_ c: Ctx, _ x: Double, _ y: Double, _ r: Double, _ spin: Double = 0.0) {
  var k = abs(cos(spin)) * 0.85 + 0.15
  c.fillStyle = 68711768600.0
  c.beginPath()
  c.ellipse(x, y + 0.6, r * k, r, 0.0, 0.0, TAU)
  c.fill()
  c.fillStyle = 68718610506.0
  c.beginPath()
  c.ellipse(x, y, r * k * 0.88, r * 0.88, 0.0, 0.0, TAU)
  c.fill()
  c.fillStyle = 68719473584.0
  c.beginPath()
  c.ellipse(x - r * 0.25 * k, y - r * 0.3, r * 0.3 * k, r * 0.3, 0.0, 0.0, TAU)
  c.fill()
}
var PLOOK = Ent.mk { $0.skin = 68716963960.0; $0.shirt = 68715918986.0; $0.pant = 68706516818.0; $0.hatc = 68706576926.0; $0.vest = 68708612642.0 }
func drawEntities(_ c: Ctx) {
  setCam(c)
  var hw = V.w / 2.0 / V.s + 120.0
  var L: [Ent] = []
  for p in T.people {
    if (abs(p.x - V.cx) > hw) {
      continue
    }
    L.append(Ent.mk { $0.z = ((p.perch != 0.0) ? -50.0 : p.z); $0.f = { 
      if ((p.job == "deputy") && p.posse) {
        drawHorse(c, Ent.mk { $0.x = p.x; $0.z = p.z; $0.face = p.face; $0.ph = p.ph; $0.speed = or(p.speed, 0.0); $0.coat = or(p.coat, 2.0); $0.saddle = 1.0; $0.rider = riderOn(p.look, Ent.mk { $0.badge = 1.0; $0.aimOn = p.pose == "aim"; $0.aim = 0.0; $0.long = 1.0 }) })
        return
      }
      if ((((p.job == "rancher") && (T.cows.length != 0.0)) && !(p.stun != 0.0)) && (p.pose != "tip")) {
        drawHorse(c, Ent.mk { $0.x = p.x; $0.z = p.z; $0.face = p.face; $0.ph = p.ph * 0.8; $0.speed = ((p.moving != 0.0) ? 0.3 : 0.0); $0.coat = [4.0, 2.0, 5.0][p.id % 3.0]; $0.saddle = 1.0; $0.rider = riderOn(p.look, Ent.mk { $0.arm = ((p.pose == "lasso") ? G.t * 0.8 % 1.0 : 0.0) }) })
        if (p.pose == "lasso") {
          c.strokeStyle = 68716904592.0
          c.lineWidth = 1.0
          c.beginPath()
          c.ellipse(p.x + p.face * 10.0, -76.0, 11.0, 4.0, G.t * 8.0, 0.0, TAU)
          c.stroke()
        }
        return
      }
      p.z0 = p.z
      drawPerson(c, Ent.mk { $0.x = p.x; $0.z = ((p.perch != 0.0) ? p.perch : p.z * ((p.by < (-3.0)) ? 0.0 : 1.0) + or(p.by, 0.0)); $0.face = p.face; $0.ph = p.ph; $0.moving = p.moving; $0.look = p.look; $0.pose = p.pose; $0.run = p.run; $0.tool = p.tool; $0.badge = p.badge; $0.aim = p.aim; $0.noShadow = (p.perch != 0.0) || (p.by < (-3.0)) })
      if (((((p.job == "drifter") && !(p.moving != 0.0)) && (G.mode == "play")) && (G.coins > 0.0)) && (abs(p.x - P.x) < 260.0)) {
        var bb = sin(G.t * 4.0 + p.x) * 2.0
        c.globalAlpha = 0.85
        c.fillStyle = 41222934026.0
        c.beginPath()
        c.arc(p.x, -50.0 + bb, 6.0, 0.0, TAU)
        c.fill()
        coinAt(c, p.x, -50.0 + bb, 3.6)
        c.globalAlpha = 1.0
      }
    } })
  }
  for r in T.raiders {
    if (abs(r.x - V.cx) > hw) {
      continue
    }
    L.append(Ent.mk { $0.z = r.z; $0.f = { 
      if (r.sniper && !r.dead) {
        if (r.hurt > 0.0) {
          c.globalAlpha = 0.6
        }
        drawPerson(c, Ent.mk { $0.x = r.x; $0.z = r.perch; $0.face = r.face; $0.ph = 0.0; $0.look = r.look; $0.pose = r.pose; $0.tool = "rifle"; $0.aim = or(r.aim, 0.0); $0.noShadow = true })
        c.globalAlpha = 1.0
        if (r.sn > 1.1) {
          var k = (r.sn - 1.1) / 1.1
          c.strokeStyle = RGBA(255.0, 60.0, 40.0, 0.25 + 0.5 * k)
          c.lineWidth = 0.8
          c.setLineDash([5.0, 4.0])
          c.beginPath()
          c.moveTo(r.x + r.face * 14.0, r.perch - 26.0)
          c.lineTo(P.x, -44.0)
          c.stroke()
          c.setLineDash([])
          c.fillStyle = RGBA(255.0, 250.0, 220.0, k)
          c.beginPath()
          for q in rng(0.0, 8.0) {
            var a2 = q * TAU / 8.0 + G.t * 3.0
            var rr = ((q % 2.0 != 0.0) ? 1.2 : 4.0 + k * 4.0)
            c.lineTo(r.x + r.face * 14.0 + cos(a2) * rr, r.perch - 26.0 + sin(a2) * rr)
          }
          c.fill()
        }
        return
      }
      if ((r.`guard` && !r.dead) && (r.cover > 0.0)) {
        c.save()
        c.beginPath()
        c.rect(r.x - 50.0, -100.0, 100.0, 100.0 + r.z + 1.0)
        c.clip()
        if (r.hurt > 0.0) {
          c.globalAlpha = 0.6
        }
        drawPerson(c, Ent.mk { $0.x = r.x; $0.z = r.z + (r.hidden ? 17.0 : 0.0); $0.face = r.face; $0.ph = r.ph; $0.look = r.look; $0.pose = (r.hidden ? "" : r.pose); $0.tool = (r.dyn ? "" : "rifle"); $0.aim = 0.0; $0.noShadow = true })
        c.restore()
        drawCover(c, r.x + r.face * 8.0, r.z + 1.0, r.cover - 1.0)
        return
      }
      c.globalAlpha = (r.dead ? clamp(1.0 - (r.deadT - 2.0) / 1.5, 0.0, 1.0) : 1.0)
      if ((r.hurt > 0.0) && !r.dead) {
        c.globalAlpha = 0.6
      }
      if (r.mounted && !r.dead) {
        drawHorse(c, Ent.mk { $0.x = r.x; $0.z = r.z; $0.face = r.face; $0.ph = r.ph; $0.speed = ((r.moving != 0.0) ? ((r.state == "flee") ? 1.2 : 0.8) : 0.0); $0.coat = r.coat; $0.saddle = 1.0; $0.scale = (r.boss ? 1.12 : 1.0); $0.rider = riderOn(r.look, Ent.mk { $0.duster = (r.boss ? 68704146202.0 : 68706511394.0); $0.aimOn = r.pose == "aim"; $0.aim = 0.0; $0.long = 1.0 }) })
      } else {
        drawPerson(c, Ent.mk { $0.x = r.x; $0.z = r.z; $0.face = r.face; $0.ph = r.ph; $0.moving = r.moving; $0.look = r.look; $0.pose = (r.dead ? "down" : r.pose); $0.fall = (((r.dead && !r.boss) && !r.inDuel) ? max(0.001, r.deadT / 0.4) : 0.0); $0.tool = (((r.dead || (r.type == "torch")) || (r.type == "dyn")) ? "" : "rifle"); $0.aim = or(r.aim, 0.0); $0.run = ((r.type == "dyn") || (r.state == "flee") ? 1.0 : 0.0); $0.scale = (r.boss ? 1.15 : 1.0) })
      }
      if ((r.type == "torch") && !r.dead) {
        light(r.x, -34.0, 90.0, 68719446586.0, 0.9)
      }
      if ((r.type == "dyn") && !r.dead) {
        c.fillStyle = 68714771500.0
        c.fillRect(r.x + r.face * 5.0, -22.0, 3.0, 8.0)
        if (sin(G.t * 30.0) > 0.0) {
          c.fillStyle = 68719468682.0
          c.fillRect(r.x + r.face * 5.0 + 1.0, -25.0, 1.5, 3.0)
        }
      }
      c.globalAlpha = 1.0
      if ((r.boss && !r.dead) && !r.inDuel) {
        c.fillStyle = 34359738368.0
        c.fillRect(r.x - 20.0, -88.0, 40.0, 4.0)
        c.fillStyle = 68716873006.0
        c.fillRect(r.x - 19.5, -87.5, 39.0 * clamp(r.hp / (16.0 * (1.0 + RK() * 0.22)), 0.0, 1.0), 3.0)
      }
    } })
  }
  for cw in T.cows {
    if ((cw.air != 0.0) && !(cw.lift != 0.0)) {
      continue
    }
    if (abs(cw.x - V.cx) > hw) {
      continue
    }
    L.append(Ent.mk { $0.z = cw.z; $0.f = {  drawCow(c, Ent.mk { $0.x = cw.x; $0.z = cw.z - or(cw.lift, 0.0); $0.face = cw.face; $0.ph = cw.ph; $0.moving = cw.moving; $0.v = cw.v; $0.graze = cw.graze; $0.air = ((cw.lift != 0.0) ? 1.0 : 0.0); $0.scale = or(cw.scale, 1.0) }) } })
  }
  for h in T.wild {
    if (abs(h.x - V.cx) > hw) {
      continue
    }
    L.append(Ent.mk { $0.z = h.z; $0.f = { 
      drawHorse(c, Ent.mk { $0.x = h.x; $0.z = h.z; $0.face = h.face; $0.ph = h.ph; $0.speed = h.speed; $0.coat = h.coat })
      if h.roped {
        c.strokeStyle = 68716904592.0
        c.lineWidth = 1.2
        c.beginPath()
        c.moveTo(P.x, -52.0)
        c.quadraticCurveTo((P.x + h.x) / 2.0, -30.0, h.x + h.face * 24.0, -44.0)
        c.stroke()
      }
    } })
  }
  for g in T.ground {
    if (abs(g.x - V.cx) > hw) {
      continue
    }
    L.append(Ent.mk { $0.z = 11.0; $0.f = { 
      c.fillStyle = 17179869184.0
      c.beginPath()
      c.ellipse(g.x, 4.6, 4.0, 1.3, 0.0, 0.0, TAU)
      c.fill()
      coinAt(c, g.x, g.y + 1.0, 3.6, ((g.y < 0.0) ? g.spin : 0.5))
      if ((g.y >= 0.0) && (sin(G.t * 3.0 + g.x) > 0.92)) {
        c.fillStyle = 68719476735.0
        c.fillRect(g.x - 3.5, -0.6, 7.0, 0.9)
        c.fillRect(g.x - 0.45, -3.2, 0.9, 7.0)
      }
    } })
  }
  if (((!isHide() && (SK.day != 0.0)) && !(T.raiders.length != 0.0)) && (T.wx.rain < 0.3)) {
    var b = T.b.store
    if (((b.lvl > 0.0) && !b.build) && (abs(DEF.store.x - V.cx) < hw + 200.0)) {
      var sp2 = sprite("store", b.lvl)
      var kx = DEF.store.x + sp2.bx1 - 34.0 + sin(G.t * 0.35) * 9.0
      L.append(Ent.mk { $0.z = -1.0; $0.f = {  drawPerson(c, Ent.mk { $0.x = kx; $0.z = -1.0; $0.face = ((cos(G.t * 0.35) > 0.0) ? 1.0 : -1.0); $0.ph = G.t * 2.0; $0.moving = (false ? 1.0 : 0.0); $0.look = Ent.mk { $0.skin = 68716372088.0; $0.shirt = 68717961424.0; $0.pant = 68707564076.0; $0.hatc = 68706576926.0; $0.hat = 3.0; $0.hs = 1.0; $0.g = 1.1; $0.stache = true; $0.apron = true; $0.fem = false; $0.vest = 68708612642.0 }; $0.pose = "sweep" }) } })
      if (rnd01() < 0.08) {
        puff(kx + 8.0, 0.0, "dust")
      }
    }
    var sb = T.b.smith
    if (((sb.lvl > 0.0) && !sb.build) && (abs(DEF.smith.x - V.cx) < hw + 200.0)) {
      var sp3 = sprite("smith", sb.lvl)
      var ax2 = DEF.smith.x + sp3.bx0 + 26.0
      L.append(Ent.mk { $0.z = -2.0; $0.f = { 
        drawPerson(c, Ent.mk { $0.x = ax2 - 10.0; $0.z = -2.0; $0.face = 1.0; $0.ph = 0.0; $0.look = Ent.mk { $0.skin = 68714265170.0; $0.shirt = 68709669450.0; $0.pant = 68705724968.0; $0.hatc = 68705461794.0; $0.hat = 3.0; $0.hs = 1.05; $0.g = 1.3; $0.beard = true; $0.apron = false; $0.vest = 68706511390.0 }; $0.pose = "hammer" })
      } })
      var hk = (G.t * 3.2 + (ax2 - 10.0) * 0.1) % 1.0
      if ((hk > 0.58) && (hk < 0.64)) {
        puff(ax2 + 2.0, -12.0, "spark", 2.0)
        if ((abs(ax2 - P.x) < 420.0) && (rnd01() < 0.5)) {
          tone(rnd(1700.0, 1900.0), 0.18, "triangle", 0.035)
        }
      }
    }
  }
  do {
    var b = T.b.saloon
    var d = DEF.saloon
    if (((b.lvl > 0.0) && !b.build) && (abs(d.x - V.cx) < hw + 200.0)) {
      var sp2 = sprite("saloon", b.lvl)
      var rx = d.x + sp2.bx1 + 30.0
      L.append(Ent.mk { $0.z = -6.0; $0.f = { 
        c.fillStyle = 68709665328.0
        c.fillRect(rx - 20.0, -20.0, 3.0, 20.0)
        c.fillRect(rx + 17.0, -20.0, 3.0, 20.0)
        c.fillRect(rx - 23.0, -22.0, 46.0, 3.0)
        do {
          var i = 0.0
          while (i < min(2.0, b.lvl)) {
            drawHorse(c, Ent.mk { $0.x = rx - 8.0 + i * 22.0; $0.z = -3.0 + i * 3.0; $0.face = -1.0; $0.ph = 0.0; $0.speed = 0.0; $0.coat = [4.0, 3.0, 5.0, 2.0][(T.i + i) % 4.0]; $0.saddle = 1.0; $0.graze = (sin(G.t * 0.3 + i * 3.0) > 0.6 ? 1.0 : 0.0) })
            i += 1.0
          }
        }
      } })
    }
  }
  do {
    var b = T.b.store
    var d = DEF.store
    if ((b.lvl > 0.0) && (abs(d.x - V.cx) < hw + 300.0)) {
      for i in rng(0.0, 4.0) {
        var base = d.x - d.w / 2.0 - 34.0 + i * 17.0
        var wob = sin(G.t * 0.35 + i * 2.1) * 26.0 + sin(G.t * 0.9 + i) * 6.0
        var hx = base + wob
        var near = (abs(hx - P.x) < 46.0) && (abs(P.vx) > 40.0)
        var run = near || ((T.wx.twister !== NIL) && (abs(T.wx.twister.x - hx) < 300.0))
        if near {
          hx += ((hx > P.x) ? 1.0 : -1.0) * (46.0 - abs(hx - P.x))
        }
        var face = (run ? ((hx > P.x) ? 1.0 : -1.0) : ((cos(G.t * 0.35 + i * 2.1) > 0.0) ? 1.0 : -1.0))
        L.append(Ent.mk { $0.z = 6.0 + i * 2.0; $0.f = {  drawHen(c, hx, 6.0 + i * 2.0, face, !run && (sin(G.t * 2.3 + i * 1.7) > 0.55), run, i) } })
      }
    }
  }
  if ((((T.dog !== NIL) && (T !== TITLE_T)) && (G.mode != "title")) && (P.down <= 0.0)) {
    L.append(Ent.mk { $0.z = 17.0; $0.f = {  drawDog(c, T.dog) } })
  }
  if ((T !== TITLE_T) && (G.mode != "title")) {
    L.append(Ent.mk { $0.z = 14.0; $0.f = { 
      var sp = abs(P.vx) / 160.0
      var gs = gunStat()
      if ((P.hurt > 0.0) && (sin(G.t * 40.0) > 0.0)) {
        c.globalAlpha = 0.45
      }
      if (P.down > 0.0) {
        drawHorse(c, Ent.mk { $0.x = P.x + 30.0; $0.z = 14.0; $0.face = P.face; $0.ph = 0.0; $0.speed = 0.0; $0.coat = 0.0; $0.saddle = 1.0; $0.graze = 1.0 })
        drawPerson(c, Ent.mk { $0.x = P.x - 10.0; $0.z = 15.0; $0.face = P.face; $0.ph = 0.0; $0.look = assign(Ent.mk { $0.hat = 0.0; $0.hs = 1.0; $0.g = 1.0 }, PLOOK); $0.pose = "down" })
      } else {
        drawHorse(c, Ent.mk { $0.x = P.x; $0.z = 14.0; $0.face = P.face; $0.ph = P.ph; $0.speed = sp; $0.coat = 0.0; $0.saddle = 1.0; $0.rider = riderOn(PLOOK, Ent.mk { $0.duster = 68710718012.0; $0.scarf = 68714771500.0; $0.band = 68714771500.0; $0.arm = P.armT; $0.aimOn = (P.aimT > 0.0) || (G.mode == "duel") && (G.duel.dph == "won"); $0.aim = ((P.aimT > 0.0) ? ((P.aimDir == P.face) ? 0.0 : Double.pi) : 0.0); $0.long = gs.long }) })
      }
      c.globalAlpha = 1.0
      if (P.roping > 0.0) {
        c.strokeStyle = 68716904592.0
        c.lineWidth = 1.2
        c.beginPath()
        c.ellipse(P.x + P.face * 12.0, -78.0, 13.0, 5.0, G.t * 9.0, 0.0, TAU)
        c.stroke()
      }
      if ((P.wind < 0.98) && (G.mode == "play")) {
        c.fillStyle = 30920409088.0
        c.beginPath()
        c.roundRect(P.x - 18.0, 22.0, 36.0, 4.6, 2.3)
        c.fill()
        c.fillStyle = (P.winded ? 68716873006.0 : 68711796976.0)
        c.beginPath()
        c.roundRect(P.x - 17.2, 22.8, 34.4 * clamp(P.wind, 0.0, 1.0), 3.0, 1.5)
        c.fill()
      }
      if (SK.night > 0.4) {
        light(P.x, -30.0, 120.0, 68719466912.0, 0.42)
      }
    } })
  }
  if ((TOWNS[T.i].dustwind > 0.0) || (T.wx.storm > 0.3)) {
    for i in rng(0.0, 4.0) {
      var sp = 46.0 * (1.0 + T.wx.storm * 2.5 + T.wx.dust * 2.0) + i * 9.0
      var tx = (G.t * sp + i * 1370.0) % (2.0 * HALF + 600.0) - HALF - 300.0
      if (abs(tx - V.cx) > hw) {
        continue
      }
      L.append(Ent.mk { $0.z = i * 4.0 - 2.0; $0.f = { 
        var hop = abs(sin(G.t * 3.1 + i * 2.0)) * 9.0
        var r = 6.5 + i
        c.fillStyle = 12364808192.0
        c.beginPath()
        c.ellipse(tx, i * 4.0 - 1.0, r, 1.8, 0.0, 0.0, TAU)
        c.fill()
        c.save()
        c.translate(tx, i * 4.0 - 2.0 - r - hop)
        c.rotate(G.t * sp * 0.09)
        c.strokeStyle = 68711773008.0
        c.lineWidth = 0.9
        for q in rng(0.0, 7.0) {
          c.beginPath()
          c.ellipse(0.0, 0.0, r, r * (0.35 + 0.1 * q), q * 0.9, 0.0, TAU)
          c.stroke()
        }
        c.strokeStyle = 68714797674.0
        c.beginPath()
        c.arc(0.0, 0.0, r * 0.55, 0.0, TAU)
        c.stroke()
        c.restore()
      } })
    }
  }
  L = L.jsort({ (a, b) in return a.z - b.z })
  for e in L {
    e.f()
  }
  for f in T.fly {
    var tx = ((f.tx == NOXY) ? P.x : f.tx)
    var ty = ((f.ty == NOXY) ? -56.0 : f.ty)
    for q in rngDown(3.0, 0.0) {
      var k = clamp(f.t - q * 0.05, 0.0, 1.0)
      var x = lerp(f.sx, tx, k)
      var y = lerp(f.sy, ty, k) - sin(k * Double.pi) * 34.0
      if (q != 0.0) {
        c.fillStyle = RGBA(255.0, 226.0, 130.0, 0.28 - q * 0.07)
        c.beginPath()
        c.arc(x, y, 3.4 - q * 0.6, 0.0, TAU)
        c.fill()
      } else {
        coinAt(c, x, y, 3.8, k * 14.0)
      }
    }
  }
  for f in T.fx {
    if (f.k == "stick") {
      var k = f.t / f.max
      var x = lerp(f.x, f.tx, k)
      var y = lerp(f.y, -3.0, k) - sin(k * Double.pi) * 70.0
      c.save()
      c.translate(x, y)
      c.rotate(f.t * 14.0)
      c.fillStyle = 68714771500.0
      c.fillRect(-4.4, -1.3, 8.8, 2.6)
      c.fillStyle = 68717960384.0
      c.fillRect(-4.4, -1.3, 1.0, 2.6)
      c.restore()
      puff(x, y, "spark")
      c.fillStyle = RGBA(255.0, 90.0, 60.0, 0.25 + 0.4 * k)
      c.beginPath()
      c.ellipse(f.tx, 2.0, 22.0 * k + 6.0, 4.0 * k + 1.5, 0.0, 0.0, TAU)
      c.fill()
    }
  }
}
var PUFF: CvMap = CvMap()
func puffSpr(_ col: Double) -> Cv {
  if (PUFF[str(col)] !== NOCV) {
    return PUFF[str(col)]
  }
  var cv = mkc(64.0, 64.0)
  var x = cv.getContext("2d")
  var g = x.createRadialGradient(32.0, 32.0, 0.0, 32.0, 32.0, 32.0)
  g.addColorStop(0.0, rgba(col, 0.95))
  g.addColorStop(0.45, rgba(col, 0.55))
  g.addColorStop(1.0, rgba(col, 0.0))
  x.fillStyle = g
  x.fillRect(0.0, 0.0, 64.0, 64.0)
  PUFF[str(col)] = cv
  return PUFF[str(col)]
}
func softPuff(_ c: Ctx, _ col: Double, _ x: Double, _ y: Double, _ r: Double, _ a: Double) {
  c.globalAlpha = a
  c.drawImage(puffSpr(col), x - r, y - r, r * 2.0, r * 2.0)
  c.globalAlpha = 1.0
}
func drawParts(_ c: Ctx, _ glow: Bool) {
  setCam(c)
  for p in T.parts {
    var k = p.t / p.max
    if !glow {
      if (p.kind == "smoke") {
        softPuff(c, 68712831136.0, p.x, p.y, p.s * (1.5 + k * 4.0), 0.34 * (1.0 - k))
      } else if (p.kind == "loco") {
        softPuff(c, ((k < 0.3) ? 68706515520.0 : 68708620898.0), p.x, p.y, p.s * (1.5 + k * 4.2), 0.62 * (1.0 - k))
      } else if (p.kind == "gsmoke") {
        softPuff(c, 68717700330.0, p.x, p.y, p.s * (1.4 + k * 3.6), 0.55 * (1.0 - k))
      } else if ((p.kind == "steam") || (p.kind == "wsteam")) {
        softPuff(c, 68718753530.0, p.x, p.y, p.s * (1.5 + k * 3.2), 0.6 * (1.0 - k))
      } else if (p.kind == "dust") {
        softPuff(c, mixh(TOWNS[T.i].dirt, 68719476735.0, 0.18), p.x, p.y, p.s * (1.5 + k * 2.8), 0.5 * (1.0 - k))
      } else if (p.kind == "chip") {
        c.save()
        c.translate(p.x, p.y)
        c.rotate(p.rot + p.t * 9.0)
        c.fillStyle = ((p.glass != 0.0) ? 61855296762.0 : 68709666356.0)
        c.fillRect(-p.s, -p.s * 0.3, p.s * 2.0, p.s * 0.6)
        c.restore()
      }
    } else {
      if ((p.kind == "spark") || (p.kind == "ember")) {
        c.fillStyle = RGBA(255.0, trunc(200.0 - k * 120.0), 70.0, 1.0 - k)
        c.fillRect(p.x, p.y, p.s, p.s)
      } else if (p.kind == "fw") {
        c.fillStyle = rgba(p.col, 1.0 - k)
        c.fillRect(p.x, p.y, p.s + 1.0 - k, p.s + 1.0 - k)
        if (k < 0.2) {
          light(p.x, p.y, 60.0, p.col, 0.5)
        }
      } else if (p.kind == "flash") {
        c.fillStyle = RGBA(255.0, 236.0, 170.0, 1.0 - k)
        c.beginPath()
        for i in rng(0.0, 8.0) {
          var a = i * TAU / 8.0 + p.x
          var r = ((i % 2.0 != 0.0) ? p.s * 0.35 : p.s)
          c.lineTo(p.x + cos(a) * r, p.y + sin(a) * r)
        }
        c.fill()
      }
    }
  }
  if glow {
    for f in T.fx {
      var k = f.t / f.max
      if (f.k == "tracer") {
        c.strokeStyle = ((f.hot != 0.0) ? RGBA(255.0, 200.0, 90.0, 1.0 - k) : RGBA(255.0, 244.0, 210.0, 0.9 * (1.0 - k)))
        c.lineWidth = ((f.hot != 0.0) ? 1.6 : 1.2)
        c.beginPath()
        c.moveTo(lerp(f.x, f.tx, k * 0.6), lerp(f.y, f.ty, k * 0.6))
        c.lineTo(f.tx, f.ty)
        c.stroke()
      } else if (f.k == "boom") {
        var g = c.createRadialGradient(f.x, f.y, 0.0, f.x, f.y, 30.0 + k * 110.0)
        g.addColorStop(0.0, RGBA(255.0, 240.0, 190.0, 1.0 - k))
        g.addColorStop(0.4, RGBA(255.0, 150.0, 50.0, 0.8 * (1.0 - k)))
        g.addColorStop(1.0, 16732180.0)
        c.fillStyle = g
        c.beginPath()
        c.arc(f.x, f.y, 30.0 + k * 110.0, 0.0, TAU)
        c.fill()
      }
    }
    var w = T.wx
    if (w.boltT > 0.0) {
      var top = -(V.gy / V.s) - 10.0
      c.strokeStyle = RGBA(235.0, 240.0, 255.0, clamp(w.boltT / 0.12, 0.0, 1.0))
      c.lineWidth = 3.0
      c.shadowColor = 68715073791.0
      c.shadowBlur = 18.0
      c.beginPath()
      var bxx = w.boltX + hash(w.boltSeed) * 160.0 - 80.0
      c.moveTo(bxx, top)
      for i in rng(1.0, 12.0 + 1.0) {
        var yy = top * (1.0 - i / 12.0) - ((i == 12.0) ? 0.0 : 0.0)
        var nx = lerp(bxx, w.boltX, 0.3) + (hash(w.boltSeed + i * 3.1) - 0.5) * 70.0 * (1.0 - i / 12.0)
        c.lineTo(((i == 12.0) ? w.boltX : nx), ((i == 12.0) ? -40.0 : yy))
        bxx = nx
      }
      c.stroke()
      c.lineWidth = 1.2
      c.beginPath()
      var fy = top * 0.55
      c.moveTo(w.boltX + 20.0, fy)
      c.lineTo(w.boltX + 70.0, fy + 50.0)
      c.lineTo(w.boltX + 60.0, fy + 90.0)
      c.stroke()
      c.shadowBlur = 0.0
    }
  }
  if !glow {
    for f in T.fx {
      var k = f.t / f.max
      if (f.k == "hat") {
        c.save()
        c.translate(f.x + f.vx * f.t, min(-1.0, f.y + f.vy * f.t + 230.0 * f.t * f.t))
        c.rotate(f.rot + f.t * 7.0)
        c.fillStyle = f.col
        c.beginPath()
        c.ellipse(0.0, 0.0, 7.6, 1.7, 0.0, 0.0, TAU)
        c.fill()
        c.fillRect(-3.4, -5.0, 7.0, 5.0)
        c.restore()
      } else if (f.k == "ring") {
        c.strokeStyle = RGBA(255.0, 240.0, 200.0, 0.7 * (1.0 - k))
        c.lineWidth = 2.4 * (1.0 - k) + 0.4
        c.beginPath()
        c.ellipse(f.x, f.y, (f.w * 0.5 + 20.0) * (0.3 + k), ((f.air != 0.0) ? (f.w * 0.5 + 20.0) * (0.3 + k) : 9.0 * (0.3 + k)), 0.0, 0.0, TAU)
        c.stroke()
      }
    }
  }
  if (((glow && (SK.night > 0.5)) && (TOWNS[T.i].land != "alpine")) && !(T.wx.rain != 0.0)) {
    var hw2 = V.w / 2.0 / V.s
    for i in rng(0.0, 90.0) {
      var fx = hash(i * 1.31 + T.i) * 2.0 * HALF - HALF + sin(G.t * 0.4 + i) * 26.0
      if (abs(fx - V.cx) > hw2) {
        continue
      }
      var bl = sin(G.t * (1.2 + hash(i) * 1.5) + i * 4.0)
      if (bl < 0.2) {
        continue
      }
      var fy = -12.0 - hash(i * 5.7) * 58.0 + sin(G.t * 0.7 + i * 2.0) * 8.0
      c.fillStyle = RGBA(200.0, 255.0, 120.0, bl * 0.9)
      c.fillRect(fx, fy, 1.6, 1.6)
      c.fillStyle = RGBA(200.0, 255.0, 120.0, bl * 0.18)
      c.beginPath()
      c.arc(fx + 0.8, fy + 0.8, 5.0, 0.0, TAU)
      c.fill()
    }
  }
  if (!glow && (T.muz !== NIL)) {
    light(T.muz.x, T.muz.y, 210.0, 68719470240.0, 1.0)
  }
  if !glow {
    for f in T.fx {
      if (f.k == "boom") {
        light(f.x, f.y, 420.0, 68719456352.0, 1.0)
      }
    }
  }
}
func drawRacks(_ c: Ctx) {
  setCam(c)
  for k in ["store", "sheriff", "ranch"] {
    var b = T.b[k]
    var d = DEF[k]
    if (b.lvl == 0.0) {
      continue
    }
    var x = d.x + d.w / 2.0 + 40.0
    c.fillStyle = 17179869184.0
    c.fillRect(x - 17.0, 2.0, 36.0, 3.0)
    c.fillStyle = 68709665328.0
    c.fillRect(x - 15.0, -34.0, 3.0, 36.0)
    c.fillRect(x + 12.0, -34.0, 3.0, 36.0)
    c.fillRect(x - 17.0, -36.0, 34.0, 3.4)
    c.fillRect(x - 15.0, -17.0, 30.0, 2.2)
    for i in rng(0.0, or(T.tools[k], 0.0)) {
      c.fillStyle = 68706511390.0
      c.fillRect(x - 9.6 + i * 9.0, -33.0, 1.2, 5.0)
      icon(c, d.tool, x - 9.0 + i * 9.0, -23.0, 7.0, ((d.tool == "deputy") ? 68718480474.0 : ((d.tool == "rancher") ? 68716904592.0 : 68715859156.0)))
    }
  }
  if (T.b.sheriff.lvl >= 3.0) {
    var x = DEF.sheriff.x - DEF.sheriff.w / 2.0 - 44.0
    c.fillStyle = 68709665328.0
    c.fillRect(x - 22.0, -20.0, 3.0, 20.0)
    c.fillRect(x + 19.0, -20.0, 3.0, 20.0)
    c.fillRect(x - 25.0, -22.0, 50.0, 3.2)
    c.fillStyle = 13740539904.0
    c.fillRect(x - 24.0, 1.0, 50.0, 3.0)
  }
  var p = NEAR
  if (((((!(p !== NIL) || (G.mode != "play")) || (P.down > 0.0)) || (G.cine !== NIL)) || (V !== V)) || PIPING) {
    return
  }
  var d = abs(p.x - P.x)
  var a = clamp((150.0 - d) / 60.0, 0.0, 1.0)
  if (a <= 0.0) {
    return
  }
  c.globalAlpha = a
  var rows = ceil(p.price / 10.0)
  var per = min(10.0, p.price)
  var bw = max(per * 11.0 + 16.0, 92.0)
  var bh = rows * 12.0 + 10.0
  var by = p.y - (rows - 1.0) * 12.0 - 11.0 + sin(G.t * 2.0) * 1.2
  c.fillStyle = 20619198464.0
  c.beginPath()
  c.roundRect(p.x - bw / 2.0 + 1.5, by + 2.0, bw, bh, 5.0)
  c.fill()
  c.fillStyle = 68707562532.0
  c.beginPath()
  c.roundRect(p.x - bw / 2.0, by, bw, bh, 5.0)
  c.fill()
  c.fillStyle = 68709665842.0
  c.beginPath()
  c.roundRect(p.x - bw / 2.0 + 1.6, by + 1.6, bw - 3.2, bh - 3.2, 3.6)
  c.fill()
  c.strokeStyle = 24044378638.0
  c.lineWidth = 0.6
  c.beginPath()
  for q in rng(1.0, rows * 2.0 + 1.0) {
    var gy2 = by + q * bh / (rows * 2.0 + 1.0)
    c.moveTo(p.x - bw / 2.0 + 3.0, gy2)
    c.quadraticCurveTo(p.x, gy2 + ((q % 2.0 != 0.0) ? 1.2 : -1.2), p.x + bw / 2.0 - 3.0, gy2)
  }
  c.stroke()
  c.fillStyle = 68715859156.0
  for __e95_240 in [[-bw / 2.0 + 3.4, 3.4], [bw / 2.0 - 3.4, 3.4], [-bw / 2.0 + 3.4, bh - 3.4], [bw / 2.0 - 3.4, bh - 3.4]] {
    let qx = __e95_240[0]
    let qy = __e95_240[1]
    c.beginPath()
    c.arc(p.x + qx, by + qy, 0.9, 0.0, TAU)
    c.fill()
  }
  c.fillStyle = 68707562532.0
  c.fillRect(p.x - 1.2, by + bh, 2.4, ((max(0.0, -by - bh - 2.0) > 26.0) ? 26.0 : max(0.0, -by - bh)))
  var paid = or(T.payM[p.key], 0.0)
  for i in rng(0.0, p.price) {
    var s = slotPos(p, i)
    c.fillStyle = 68705459218.0
    c.beginPath()
    c.arc(s[0.0], s[1.0] + sin(G.t * 2.0) * 1.2, 4.4, 0.0, TAU)
    c.fill()
    if (i < paid) {
      coinAt(c, s[0.0], s[1.0] + sin(G.t * 2.0) * 1.2, 4.0)
    } else {
      c.strokeStyle = 34375649354.0
      c.lineWidth = 0.8
      c.beginPath()
      c.arc(s[0.0], s[1.0] + sin(G.t * 2.0) * 1.2, 3.2, 0.0, TAU)
      c.stroke()
    }
  }
  c.font = "9px " + FONT
  c.textAlign = "center"
  c.textBaseline = "middle"
  var nm = p.name
  var nw = c.measureText(nm).width + 30.0
  pill(c, p.x - nw / 2.0, by - 17.0, nw, 14.0, 68718551997.0)
  icon(c, p.icon, p.x - nw / 2.0 + 9.0, by - 10.0, 5.2, 68708608540.0)
  c.fillStyle = 68706508824.0
  c.fillText(nm, p.x + 6.0, by - 9.6)
  c.font = "600 7.5px system-ui,sans-serif"
  var tw = c.measureText(p.tip).width + 14.0
  pill(c, p.x - tw / 2.0, by + bh + 3.0, tw, 12.0, 53587742218.0)
  c.fillStyle = 68718749376.0
  c.fillText(p.tip, p.x, by + bh + 9.3)
  c.globalAlpha = 1.0
}
var MAINR = Ent.mk { $0.ctx = X; $0.wc = 0.0; $0.wx = NIL; $0.lc = 0.0 }
var WCV = mkc(8.0, 8.0)
var WX = WCV.getContext("2d")
func renderView(_ c: Ctx, _ cx: Double, _ s: Double, _ w: Double, _ h: Double, _ gy: Double, _ dpr: Double, _ wcv: Cv, _ wxx: Ctx) {
  V.cx = cx
  V.s = s
  V.w = w
  V.h = h
  V.gy = gy
  V.dpr = dpr
  LIGHTS.length = 0.0
  skyNow()
  drawSky(c)
  drawNightSky(c)
  wxx.setTransform(1.0, 0.0, 0.0, 1.0, 0.0, 0.0)
  wxx.clearRect(0.0, 0.0, wcv.width, wcv.height)
  drawLand(wxx)
  drawGround(wxx)
  drawSeam(wxx)
  drawCastShadows(wxx)
  setCam(wxx)
  drawCamps(wxx)
  var keys = BKEYS.slice().jsort({ (a, b) in return (a == "hall" ? 1.0 : 0.0) - (b == "hall" ? 1.0 : 0.0) })
  var late: [String] = ["towerE", "wallE"]
  for k in keys {
    if (!late.jincludes(k) && (abs(DEF[k].x - cx) < w / 2.0 / s + 260.0)) {
      drawBuilding(wxx, k)
    }
  }
  if isFinal() {
    drawGallery(wxx)
  }
  drawWayside(wxx)
  drawWayLife(wxx)
  drawWisps(wxx)
  drawStreetProps(wxx)
  drawTownLife(wxx)
  drawFlutter(wxx)
  drawDrifts(wxx)
  drawEdges(wxx)
  drawMore(wxx)
  drawRoadEast(wxx)
  if (T.train !== NIL) {
    drawTrain(wxx, T.train)
  }
  setCam(wxx)
  for k in late {
    if (abs(DEF[k].x - cx) < w / 2.0 / s + 260.0) {
      drawBuilding(wxx, k)
    }
  }
  drawLamps(wxx)
  drawRacksBase(wxx)
  drawEntities(wxx)
  drawParts(wxx, false)
  if (T.wx.twister !== NIL) {
    drawTwister(wxx, T.wx.twister)
  }
  drawForeground(wxx)
  drawDark(wxx)
  setScr(c)
  c.drawImage(wcv, 0.0, 0.0, w, h)
  drawGlow(c)
  drawParts(c, true)
  if (T.wx.ufo !== NIL) {
    setCam(c)
    drawUfo(c, T.wx.ufo)
  }
  drawRacks(c)
  drawWeather(c)
}
func drawRacksBase(_ c: Ctx) {
}
var GUNRECT: Ent = NIL
func drawHud(_ c: Ctx) {
  setScr(c)
  var u = clamp(W / 820.0, 0.72, 1.15)
  var pad = 10.0 * u
  var hh = 30.0 * u
  c.textBaseline = "middle"
  var x = pad + SAFE_L
  var cap = purseCap()
  var full = G.coins >= cap
  pill(c, x, pad, 96.0 * u, hh, 49460809738.0)
  icon(c, "coin", x + 16.0 * u, pad + hh / 2.0, 10.0 * u)
  c.fillStyle = (full ? 68719457370.0 : 68719013064.0)
  c.font = "700 " + str(15.0 * u) + "px system-ui,sans-serif"
  c.textAlign = "left"
  c.fillText(str(G.coins), x + 31.0 * u, pad + hh / 2.0 + 1.0)
  var cw = c.measureText(str(G.coins)).width
  c.fillStyle = 37798603976.0
  c.font = "600 " + str(10.5 * u) + "px system-ui,sans-serif"
  c.fillText("/ " + str(cap), x + 34.0 * u + cw, pad + hh / 2.0 + 2.0)
  x += 104.0 * u
  pill(c, x, pad, 92.0 * u, hh, 49460809738.0)
  var dx = x + 16.0 * u
  var dy = pad + hh / 2.0
  var n = isNight(T.tod)
  c.strokeStyle = 17196182728.0
  c.lineWidth = 2.4 * u
  c.beginPath()
  c.arc(dx, dy, 9.5 * u, 0.0, TAU)
  c.stroke()
  c.strokeStyle = (n ? 68712838399.0 : 68719465082.0)
  c.beginPath()
  var k = (n ? (T.tod - NIGHT0) / (NIGHT1 - NIGHT0) : ((T.tod < NIGHT0) ? T.tod / NIGHT0 : 1.0))
  c.arc(dx, dy, 9.5 * u, -Double.pi / 2.0, -Double.pi / 2.0 + TAU * clamp(k, 0.0, 1.0))
  c.stroke()
  icon(c, (n ? "moon" : "sun"), dx, dy, 5.2 * u, (n ? 68715861759.0 : 68719465082.0))
  c.fillStyle = 68719013064.0
  c.font = "700 " + str(12.5 * u) + "px system-ui,sans-serif"
  c.fillText("Day " + str(T.day), x + 32.0 * u, pad + hh / 2.0 + 1.0)
  x += 100.0 * u
  var jobs: [String] = ["idle", "builder", "deputy", "rancher"]
  var jcol: [Double] = [68719013064.0, 68715859156.0, 68718480474.0, 68716904592.0]
  var jw = jobs.length * 36.0 * u + 8.0 * u
  if (x + jw < W - 70.0 * u) {
    pill(c, x, pad, jw, hh, 49460809738.0)
    jobs.jforEach({ (j, i) in
      var col = jcol[i]
      var jx = x + 16.0 * u + i * 36.0 * u
      icon(c, j, jx, pad + hh / 2.0, 6.4 * u, col)
      c.fillStyle = 68719013064.0
      c.font = "700 " + str(12.0 * u) + "px system-ui,sans-serif"
      c.fillText(str(jobCount(j)), jx + 9.0 * u, pad + hh / 2.0 + 1.0)
    })
  }
  var mw = min(W * 0.56, 460.0 * u)
  var mx = (W - mw) / 2.0
  var my = pad + hh + 9.0 * u
  var mh = 9.0 * u
  func mapx(_ wx: Double) -> Double {
    return mx + (wx + HALF + 200.0) / (2.0 * HALF + 400.0) * mw
  }
  pill(c, mx - 6.0 * u, my - 3.0 * u, mw + 12.0 * u, mh + 6.0 * u, 42598928394.0)
  c.fillStyle = 12381121736.0
  c.fillRect(mx, my + mh / 2.0 - 1.0, mw, 2.0)
  if (T.rails > 0.0) {
    c.fillStyle = 68714806468.0
    c.fillRect(mapx(DEF.station.x), my + mh / 2.0 - 1.0, (mapx(HALF + 200.0) - mapx(DEF.station.x)) * T.rails, 2.0)
  }
  for kk in BKEYS {
    var b = T.b[kk]
    if ((b.lvl == 0.0) && !b.build) {
      continue
    }
    c.fillStyle = ((b.fire > 0.0) ? 68719442490.0 : ((b.dmg > 0.0) ? 68711776376.0 : (kk.startsWith("wall") ? 68715913322.0 : 68718551997.0)))
    var bw2 = (kk.startsWith("wall") ? 2.4 * u : max(3.0, DEF[kk].w / (2.0 * HALF + 400.0) * mw))
    c.fillRect(mapx(DEF[kk].x) - bw2 / 2.0, my + (kk.startsWith("wall") ? 0.0 : mh * 0.25), bw2, (kk.startsWith("wall") ? mh : mh * 0.5))
  }
  if T.hide.alive {
    c.fillStyle = 68716873006.0
    c.beginPath()
    c.moveTo(mapx(HIDEX), my)
    c.lineTo(mapx(HIDEX) + 5.0 * u, my + mh)
    c.lineTo(mapx(HIDEX) - 5.0 * u, my + mh)
    c.fill()
  }
  for cx in [CAMPW, CAMPE] {
    c.fillStyle = 68719457370.0
    c.beginPath()
    c.arc(mapx(cx), my + mh / 2.0, 2.0 * u, 0.0, TAU)
    c.fill()
  }
  if (T.train !== NIL) {
    c.fillStyle = 68719466570.0
    c.fillRect(mapx(T.train.x), my + 1.0, max(6.0, trainLen(T.train) / (2.0 * HALF + 400.0) * mw), mh - 2.0)
  }
  if (T.wx.twister !== NIL) {
    c.fillStyle = 68715859156.0
    c.beginPath()
    c.moveTo(mapx(T.wx.twister.x) - 5.0 * u, my - 2.0)
    c.lineTo(mapx(T.wx.twister.x) + 5.0 * u, my - 2.0)
    c.lineTo(mapx(T.wx.twister.x), my + mh + 2.0)
    c.fill()
  }
  for r in T.raiders {
    if (r.dead || r.`guard`) {
      continue
    }
    c.fillStyle = 68719430202.0
    c.beginPath()
    c.arc(mapx(r.x), my + mh / 2.0, (r.boss ? 3.6 : 2.4) * u * (1.0 + 0.2 * sin(G.t * 8.0)), 0.0, TAU)
    c.fill()
  }
  for h in T.wild {
    c.fillStyle = 68711796976.0
    c.fillRect(mapx(h.x) - 1.5, my + mh / 2.0 - 1.5, 3.0, 3.0)
  }
  if ((isHide() && !T.hide.alive) && (T.hide.burn <= 0.0)) {
    c.fillStyle = 68711776376.0
    c.fillRect(mapx(HIDEX) - 3.0 * u, my + 2.0, 6.0 * u, mh - 4.0)
  }
  if eastOpen() {
    var ex = mx + mw + 11.0 * u
    var bb = sin(G.t * 4.0) * 2.0 * u
    c.fillStyle = 68711800970.0
    c.beginPath()
    c.moveTo(ex + bb, my - 2.0 * u)
    c.lineTo(ex + 7.0 * u + bb, my + mh / 2.0)
    c.lineTo(ex + bb, my + mh + 2.0 * u)
    c.fill()
  }
  c.fillStyle = 68719476735.0
  c.beginPath()
  c.moveTo(mapx(P.x), my + mh + 1.0)
  c.lineTo(mapx(P.x) + 4.5 * u, my - 3.0 * u)
  c.lineTo(mapx(P.x) - 4.5 * u, my - 3.0 * u)
  c.fill()
  var ts = G.toast
  if (ts !== NIL) {
    ts.t += G.rdt
    var a = clamp(ts.t / 0.25, 0.0, 1.0) * clamp((4.2 - ts.t) / 0.5, 0.0, 1.0)
    if (ts.t > 4.2) {
      G.toast = NIL
    } else {
      c.globalAlpha = a
      c.font = "700 " + str(13.0 * u) + "px system-ui,sans-serif"
      var tw = c.measureText(ts.msg).width + 46.0 * u
      var ty = my + mh + 12.0 * u + (1.0 - a) * (-8.0)
      pill(c, (W - tw) / 2.0, ty, tw, 28.0 * u, 59090931722.0)
      icon(c, or(ts.ico, "coin"), (W - tw) / 2.0 + 17.0 * u, ty + 14.0 * u, 7.0 * u, (((ts.ico == "raid") || (ts.ico == "fire")) ? 68719442522.0 : 68719465082.0))
      c.fillStyle = 68719013064.0
      c.textAlign = "left"
      c.fillText(ts.msg, (W - tw) / 2.0 + 31.0 * u, ty + 14.5 * u)
      c.globalAlpha = 1.0
    }
  }
  var sm2 = G.summary
  if (sm2 !== NIL) {
    sm2.t += G.rdt
    var a = clamp(sm2.t / 0.4, 0.0, 1.0) * clamp((7.5 - sm2.t) / 0.6, 0.0, 1.0)
    if (sm2.t > 7.5) {
      G.summary = NIL
    } else {
      var items = keys(sm2.inc).jfilter({ k9 in return (sm2.inc[k9] > 0.0) })
      var cw2 = max(150.0 * u, items.length * 52.0 * u + 30.0 * u)
      var cx2 = W - cw2 - pad - SAFE_R
      var cy = pad + hh + 26.0 * u - (1.0 - a) * 20.0
      c.globalAlpha = a
      c.fillStyle = 60466663434.0
      c.beginPath()
      c.roundRect(cx2, cy, cw2, 64.0 * u, 10.0 * u)
      c.fill()
      c.fillStyle = 68719465082.0
      c.font = str(13.0 * u) + "px " + FONT
      c.textAlign = "left"
      c.fillText("Morning, day " + str(sm2.day), cx2 + 12.0 * u, cy + 15.0 * u)
      c.textAlign = "right"
      c.fillStyle = 68712128634.0
      c.fillText("+" + str(sm2.total) + " coins", cx2 + cw2 - 12.0 * u, cy + 15.0 * u)
      c.textAlign = "left"
      c.font = "700 " + str(12.0 * u) + "px system-ui,sans-serif"
      if !(items.length != 0.0) {
        c.fillStyle = 48116591816.0
        c.fillText("Nothing earned yet", cx2 + 12.0 * u, cy + 40.0 * u)
      }
      items.jforEach({ (kk, i) in
        var v = sm2.inc[kk]
        var ix = cx2 + 18.0 * u + i * 52.0 * u
        var shown = min(v, floor((sm2.t - 0.5 - i * 0.25) * 14.0))
        if (shown < 0.0) {
          return
        }
        icon(c, ((kk == "cattle") ? "cattle" : ((kk == "bounty") ? "deputy" : ((kk == "hands") ? "idle" : ((kk == "interest") ? "coin" : ((kk == "train") ? "rail" : ((kk == "wild") ? "horse" : "build")))))), ix, cy + 40.0 * u, 6.5 * u, 68718551997.0)
        c.fillStyle = 68711800970.0
        c.fillText("+" + str(shown), ix + 10.0 * u, cy + 41.0 * u)
        c.fillStyle = 42613664968.0
        c.font = "600 " + str(7.5 * u) + "px system-ui,sans-serif"
        c.fillText(((kk == "hands") ? "hands" : ((kk == "interest") ? "interest" : kk)), ix - 7.0 * u, cy + 55.0 * u)
        c.font = "700 " + str(12.0 * u) + "px system-ui,sans-serif"
      })
      c.globalAlpha = 1.0
    }
  }
  if ((GUNRECT !== NIL) && (G.mode == "play")) {
    var gs = gunStat()
    var gx = GUNRECT.x
    var gy = GUNRECT.y
    var gr = GUNRECT.r + 7.0
    for i in rng(0.0, gs.cap) {
      var a = -Double.pi * 0.95 + i * (Double.pi * 0.9 / (gs.cap - 1.0))
      c.fillStyle = ((i < P.ammo) ? 68718610506.0 : 15132585160.0)
      c.beginPath()
      c.arc(gx + cos(a) * gr, gy + sin(a) * gr, 2.6, 0.0, TAU)
      c.fill()
    }
    if (P.reload > 0.0) {
      c.strokeStyle = 68719465082.0
      c.lineWidth = 3.5
      c.beginPath()
      c.arc(gx, gy, GUNRECT.r + 1.0, -Double.pi / 2.0, -Double.pi / 2.0 + TAU * (1.0 - P.reload / gs.reload))
      c.stroke()
    }
  }
  if PAD.on {
    c.fillStyle = 8253926600.0
    c.strokeStyle = 27497393352.0
    c.lineWidth = 2.0
    c.beginPath()
    c.arc(PAD.x0, PAD.y0, 44.0, 0.0, TAU)
    c.fill()
    c.stroke()
    c.fillStyle = 41237933256.0
    c.beginPath()
    c.arc(PAD.x0 + clamp(PAD.dx, -44.0, 44.0), PAD.y0, 20.0, 0.0, TAU)
    c.fill()
  }
}
func drawPip(_ c: Ctx) {
  var p = G.pip
  if !(p !== NIL) {
    return
  }
  p.t += G.rdt
  if (p.t > p.dur) {
    G.pip = NIL
    return
  }
  var a = clamp(p.t / 0.3, 0.0, 1.0) * clamp((p.dur - p.t) / 0.4, 0.0, 1.0)
  var pw = min(W * 0.36, 340.0)
  var ph = pw * 0.5
  var px = ((p.side < 0.0) ? 12.0 + SAFE_L : W - pw - 12.0 - SAFE_R)
  var py = H * 0.2
  if (!(PIPC !== NOCV) || (PIPC.width != jround(pw * DPR))) {
    PIPC = mkc(pw * DPR, ph * DPR)
    PIPW = mkc(pw * DPR, ph * DPR)
  }
  var pc = PIPC.getContext("2d")
  var save: [Double] = [V.cx, V.s, V.w, V.h, V.gy, V.dpr]
  var sLC = LC
  var sLX = LX
  if !((PIPL !== NOCV) && (PIPL.width == ceil(pw / 3.0))) {
    PIPL = mkc(ceil(pw / 3.0), ceil(ph / 3.0))
  }
  var lc2 = PIPL
  LC = lc2
  LX = lc2.getContext("2d")
  PIPING = true
  var fx = p.x
  var lead = T.raiders.jfind({ r in return ((!r.dead && !r.`guard`) && (r.side == p.side)) })
  if (lead !== NIL) {
    fx = lead.x + -p.side * 60.0
  }
  p.fcx = ((p.fcx != 0.0) ? lerp(p.fcx, fx, 0.08) : fx)
  renderView(pc, p.fcx, S * 0.62, pw, ph, ph * 0.74, DPR, PIPW, PIPW.getContext("2d"))
  V.cx = save[0.0]
  V.s = save[1.0]
  V.w = save[2.0]
  V.h = save[3.0]
  V.gy = save[4.0]
  V.dpr = save[5.0]
  LC = sLC
  LX = sLX
  PIPING = false
  X.setTransform(DPR, 0.0, 0.0, DPR, 0.0, 0.0)
  X.globalAlpha = a
  X.fillStyle = 27481079808.0
  X.beginPath()
  X.roundRect(px - 5.0 + 2.0, py - 5.0 + 4.0, pw + 10.0, ph + 10.0, 10.0)
  X.fill()
  X.fillStyle = 68706509848.0
  X.beginPath()
  X.roundRect(px - 5.0, py - 5.0, pw + 10.0, ph + 10.0, 10.0)
  X.fill()
  X.save()
  X.beginPath()
  X.roundRect(px, py, pw, ph, 6.0)
  X.clip()
  X.drawImage(PIPC, px, py, pw, ph)
  X.restore()
  X.strokeStyle = 68716873006.0
  X.lineWidth = 2.0
  X.beginPath()
  X.roundRect(px, py, pw, ph, 6.0)
  X.stroke()
  X.font = "11px " + FONT
  X.textAlign = "center"
  X.textBaseline = "middle"
  pill(X, px + pw / 2.0 - 52.0, py - 13.0, 104.0, 18.0, 68716873006.0)
  X.fillStyle = 68719473632.0
  X.fillText(((p.side < 0.0) ? "WEST ROAD" : "EAST ROAD"), px + pw / 2.0, py - 3.4)
  X.globalAlpha = 1.0
}
var PIPC: Cv = NOCV
var PIPW: Cv = NOCV
var PIPL: Cv = NOCV
var PIPING = false
func drawCine(_ c: Ctx) {
  setScr(c)
  var ci = G.cine
  var d = G.duel
  var bar = clamp(G.barK, 0.0, 1.0) * H * 0.13
  if (bar > 1.0) {
    c.fillStyle = 68703356677.0
    c.fillRect(0.0, 0.0, W, bar)
    c.fillRect(0.0, H - bar, W, bar + 2.0)
  }
  if (ci !== NIL) {
    var s0 = ci.steps[ci.i]
    if ((s0 !== NIL) && (s0.card != "")) {
      var same0 = (ci.i > 0.0) && (ci.steps[ci.i - 1.0].card == s0.card)
      var same1 = (ci.i < ci.steps.length - 1.0) && (ci.steps[ci.i + 1.0].card == s0.card)
      _ = drawCard(c, s0.card, (same0 ? 1.0 : clamp(ci.t / 0.7, 0.0, 1.0)) * (same1 ? 1.0 : clamp((s0.d - ci.t) / 0.6, 0.0, 1.0)))
      setScr(c)
      if (bar > 1.0) {
        c.fillStyle = 68703356677.0
        c.fillRect(0.0, 0.0, W, bar * 0.28)
        c.fillRect(0.0, H - bar, W, bar + 2.0)
      }
    }
  }
  if (ci !== NIL) {
    var st = ci.steps[ci.i]
    if ((st !== NIL) && (st.capS != "")) {
      var a = clamp(ci.t / 0.6, 0.0, 1.0) * clamp((st.d - ci.t) / 0.5, 0.0, 1.0)
      c.globalAlpha = a
      c.textAlign = "center"
      c.textBaseline = "middle"
      var u = clamp(W / 820.0, 0.7, 1.2)
      if (st.big != 0.0) {
        if (st.card != "") {
          var pg = c.createLinearGradient(0.0, H * 0.34 - 48.0 * u, 0.0, H * 0.34 + 48.0 * u)
          pg.addColorStop(0.0, 525576.0)
          pg.addColorStop(0.5, 45349340424.0)
          pg.addColorStop(1.0, 525576.0)
          c.fillStyle = pg
          c.fillRect(0.0, H * 0.34 - 48.0 * u, W, 96.0 * u)
        }
        c.font = str(40.0 * u) + "px " + FONT
        c.fillStyle = 41221619712.0
        c.fillText(st.capS, W / 2.0 + 2.0, H * 0.34 + 3.0)
        c.fillStyle = 68719469216.0
        c.fillText(st.capS, W / 2.0, H * 0.34)
      } else {
        c.font = "600 " + str(17.0 * u) + "px Georgia,serif"
        var tw = c.measureText(st.capS).width
        if (tw > W * 0.9) {
          c.font = "600 " + str(17.0 * u * W * 0.9 / tw) + "px Georgia,serif"
        }
        c.fillStyle = 68718749376.0
        c.fillText(st.capS, W / 2.0, H - bar / 2.0)
      }
      c.globalAlpha = 1.0
    }
  }
  if (d !== NIL) {
    var u = clamp(W / 820.0, 0.75, 1.2)
    var bw = min(W * 0.62, 440.0)
    var bx0 = (W - bw) / 2.0
    var by = H * 0.2
    c.textAlign = "center"
    c.textBaseline = "middle"
    c.font = str(22.0 * u) + "px " + FONT
    c.fillStyle = 41221619712.0
    c.fillText(TOWNS[T.i].bossN, W / 2.0 + 2.0, by - 34.0 * u + 2.0)
    c.fillStyle = 68719469216.0
    c.fillText(TOWNS[T.i].bossN, W / 2.0, by - 34.0 * u)
    if ((d.dph == "draw") || (d.dph == "hit")) {
      pill(c, bx0 - 6.0, by - 6.0, bw + 12.0, 34.0 * u + 12.0, 58403065866.0)
      c.fillStyle = 68706511390.0
      c.beginPath()
      c.roundRect(bx0, by, bw, 34.0 * u, 8.0)
      c.fill()
      var zw = bw * d.zone
      c.fillStyle = 68716873006.0
      c.beginPath()
      c.roundRect(W / 2.0 - zw / 2.0, by, zw, 34.0 * u, 6.0)
      c.fill()
      c.fillStyle = 68719473632.0
      c.fillRect(W / 2.0 - 1.0, by, 2.0, 34.0 * u)
      var mx = bx0 + bw * d.m
      c.fillStyle = 68719466570.0
      c.beginPath()
      c.roundRect(mx - 5.0, by - 5.0, 10.0, 34.0 * u + 10.0, 4.0)
      c.fill()
      c.font = "700 " + str(14.0 * u) + "px system-ui,sans-serif"
      var lab = ((d.dph == "hit") ? "Missed. Again" : "Fire when the bar is on the red")
      var lw = c.measureText(lab).width + 28.0
      pill(c, W / 2.0 - lw / 2.0, by + 34.0 * u + 14.0, lw, 26.0 * u, ((d.dph == "hit") ? 68716873006.0 : 58403065866.0))
      c.fillStyle = 68719013064.0
      c.fillText(lab, W / 2.0, by + 34.0 * u + 14.0 + 13.0 * u)
      for i in rng(0.0, 3.0) {
        c.fillStyle = ((i < 3.0 - d.miss) ? 68718610506.0 : 13756853448.0)
        c.beginPath()
        c.arc(W / 2.0 - 16.0 + i * 16.0, by + 34.0 * u + 52.0 * u, 4.5, 0.0, TAU)
        c.fill()
      }
    }
  }
  if (G.fade > 0.0) {
    c.fillStyle = RGBA(8.0, 5.0, 4.0, clamp(G.fade, 0.0, 1.0))
    c.fillRect(0.0, 0.0, W, H)
  }
}
var VIG: Cv = NOCV
func drawGrade(_ c: Ctx) {
  setScr(c)
  if ((!(VIG !== NOCV) || (VIG.width != ceil(W / 2.0))) || (VIG.height != ceil(H / 2.0))) {
    VIG = mkc(ceil(W / 2.0), ceil(H / 2.0))
    var v = VIG.getContext("2d")
    var g = v.createRadialGradient(W / 4.0, H / 4.4, min(W, H) * 0.22, W / 4.0, H / 4.0, hypot(W, H) * 0.3)
    g.addColorStop(0.0, 656900.0)
    g.addColorStop(1.0, 31608931844.0)
    v.fillStyle = g
    v.fillRect(0.0, 0.0, VIG.width, VIG.height)
  }
  var d = or(SK.dusk, 0.0)
  var n = SK.night
  c.globalCompositeOperation = "soft-light"
  if (d > 0.03) {
    c.fillStyle = RGBA(255.0, 150.0, 70.0, 0.3 * d)
    c.fillRect(0.0, 0.0, W, H)
  }
  if (n > 0.05) {
    c.fillStyle = RGBA(60.0, 90.0, 200.0, 0.16 * n)
    c.fillRect(0.0, 0.0, W, H)
  }
  c.globalCompositeOperation = "source-over"
  c.drawImage(VIG, 0.0, 0.0, W, H)
}
