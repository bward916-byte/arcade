// Generated from 03-env.js. Do not edit by hand.
import Foundation

var V = Ent.mk { $0.cx = 0.0; $0.s = 1.0; $0.w = 800.0; $0.h = 450.0; $0.gy = 340.0; $0.dpr = 1.0 }
var LIGHTS: [Ent] = []
var LC = mkc(8.0, 8.0)
var LX = LC.getContext("2d")
func setCam(_ c: Ctx, _ par: Double = 1.0, _ yo: Double = 0.0) {
  c.setTransform(V.s * V.dpr, 0.0, 0.0, V.s * V.dpr, (V.w / 2.0 - V.cx * par * V.s) * V.dpr, (V.gy + yo) * V.dpr)
}
func setScr(_ c: Ctx) {
  c.setTransform(V.dpr, 0.0, 0.0, V.dpr, 0.0, 0.0)
}
func sx(_ x: Double, _ par: Double = 1.0) -> Double {
  return V.w / 2.0 + (x - V.cx * par) * V.s
}
func sy(_ y: Double) -> Double {
  return V.gy + y * V.s
}
func light(_ x: Double, _ y: Double, _ r: Double, _ c: Double = 68719456352.0, _ k: Double = 1.0) {
  LIGHTS.append(Ent.mk { $0.x = sx(x); $0.y = sy(y); $0.r = r * V.s; $0.lc = c; $0.lk = k })
}
var SKYK: [[Double]] = [[0.0, 68707307660.0, 68718602359.0], [0.07, 68707913680.0, 68718877104.0], [0.16, 0.0, 0.0], [0.5, 0.0, 0.0], [0.585, 68707576488.0, 68718804344.0], [0.645, 68705725024.0, 68717536318.0], [0.71, 68703358764.0, 68704479312.0], [0.94, 68703358764.0, 68704479312.0], [0.985, 68705004124.0, 68713733973.0], [1.0, 68707307660.0, 68718602359.0]]
var SK = Ent.mk { $0.top = 68702699520.0; $0.bot = 68702699520.0; $0.night = 0.0; $0.sunx = 0.0; $0.suny = 0.0; $0.sunc = 68719476735.0; $0.u = 0.0; $0.amb = 68719476735.0 }
func skyNow() {
  var t = T.tod
  var tw = TOWNS[T.i]
  var i = 0.0
  while ((i < SKYK.length - 2.0) && (t >= SKYK[i + 1.0][0.0])) {
    i += 1.0
  }
  var a = SKYK[i]
  var b = SKYK[i + 1.0]
  var k = (t - a[0.0]) / (b[0.0] - a[0.0])
  var st = clamp(T.wx.storm + T.wx.dust * 0.6 + ((T.wx.twister !== NIL) ? 0.7 : 0.0), 0.0, 1.0)
  var top = mixh(or(a[1.0], tw.sky.d0), or(b[1.0], tw.sky.d0), k)
  var bot = mixh(or(a[2.0], tw.sky.d1), or(b[2.0], tw.sky.d1), k)
  var stc = ((T.wx.twister !== NIL) ? 68707768900.0 : ((T.wx.dust > 0.3) ? 68713216594.0 : 68707569244.0))
  SK.top = mixh(top, shade(stc, -0.35), st * 0.85)
  SK.bot = mixh(bot, stc, st * 0.8)
  SK.night = nightAmt(t)
  var day = t < NIGHT0
  var u = (day ? t / NIGHT0 : (t - NIGHT0) / (1.0 - NIGHT0))
  SK.u = u
  SK.day = (day ? 1.0 : 0.0)
  SK.sunx = V.w * (0.08 + 0.84 * u)
  SK.suny = V.gy - 18.0 * V.s - sin(u * Double.pi) * V.gy * 0.74
  var low = (day ? 1.0 - clamp(sin(u * Double.pi) * 2.2, 0.0, 1.0) : 0.0)
  SK.shx = (day ? ((u < 0.5) ? 1.0 : -1.0) * low * (1.0 - st) : 0.0)
  SK.dusk = min(1.0, clamp(1.0 - abs(t - 0.63) / 0.09, 0.0, 1.0) + clamp(1.0 - abs(t) / 0.06, 0.0, 1.0) + clamp(1.0 - abs(t - 1.0) / 0.05, 0.0, 1.0)) * (1.0 - st)
  SK.sunc = (day ? mixh(68719450698.0, 68719474392.0, clamp(sin(u * Double.pi) * 1.8, 0.0, 1.0)) : 68717965055.0)
}
var CLOUDS: [Ent] = []
var cloudSpr: [[Cv]] = []
func makeClouds() {
  cloudSpr = []
  for v in rng(0.0, 4.0) {
    var set: [Cv] = []
    for __e35_48 in [[68719476735.0, 68715927270.0], [68719461530.0, 68715767418.0], [68706650744.0, 68704806988.0], [68708358760.0, 68705595194.0]] {
      let body = __e35_48[0]
      let under = __e35_48[1]
      var c = mkc(420.0, 170.0)
      var x = c.getContext("2d")
      for pass in rng(0.0, 2.0) {
        for i in rng(0.0, 16.0) {
          var px = 60.0 + hash(v * 31.0 + i) * 300.0
          var py = 95.0 - hash(v * 17.0 + i * 3.0) * 52.0 * sin((px - 40.0) / 340.0 * Double.pi) + pass * 14.0
          var r = 30.0 + hash(v * 7.0 + i * 5.0) * 40.0
          var g = x.createRadialGradient(px, py, 0.0, px, py, r)
          g.addColorStop(0.0, ((pass != 0.0) ? body : under))
          g.addColorStop(0.6, rgba(((pass != 0.0) ? body : under), 0.75))
          g.addColorStop(1.0, rgba(((pass != 0.0) ? body : under), 0.0))
          x.fillStyle = g
          x.beginPath()
          x.arc(px, py - ((pass != 0.0) ? 12.0 : 0.0), r, 0.0, TAU)
          x.fill()
        }
      }
      set.append(c)
    }
    cloudSpr.append(set)
  }
  CLOUDS.length = 0.0
  for i in rng(0.0, 11.0) {
    CLOUDS.append(Ent.mk { $0.x = hash(i * 3.3) * 1.6 - 0.3; $0.y = 0.04 + hash(i * 7.7) * 0.36; $0.s = 0.5 + hash(i * 1.9) * 0.9; $0.sp = 0.003 + hash(i * 5.1) * 0.006; $0.v = i % 4.0; $0.st = (i > 6.0 ? 1.0 : 0.0) })
  }
}
var STARS: [[Double]] = []
func drawSky(_ c: Ctx) {
  setScr(c)
  var g = c.createLinearGradient(0.0, 0.0, 0.0, V.gy)
  g.addColorStop(0.0, SK.top)
  g.addColorStop(0.72, mixh(SK.top, SK.bot, 0.72))
  g.addColorStop(1.0, SK.bot)
  c.fillStyle = g
  c.fillRect(0.0, 0.0, V.w, V.gy + 2.0)
  var st = clamp(T.wx.storm + ((T.wx.twister !== NIL) ? 0.8 : 0.0) + T.wx.dust * 0.7, 0.0, 1.0)
  var n = SK.night
  if ((SK.day != 0.0) && (st < 0.9)) {
    var lowSun = 1.0 - clamp(sin(SK.u * Double.pi) * 2.2, 0.0, 1.0)
    var r = (26.0 + lowSun * 16.0) * V.s
    var gl = c.createRadialGradient(SK.sunx, SK.suny, 0.0, SK.sunx, SK.suny, r * 9.0)
    gl.addColorStop(0.0, rgba(SK.sunc, 0.55 * (1.0 - st)))
    gl.addColorStop(0.25, rgba(SK.sunc, 0.16 * (1.0 - st)))
    gl.addColorStop(1.0, rgba(SK.sunc, 0.0))
    c.fillStyle = gl
    c.fillRect(0.0, 0.0, V.w, V.gy)
    if (lowSun > 0.3) {
      c.save()
      c.globalCompositeOperation = "lighter"
      c.translate(SK.sunx, SK.suny)
      for i in rng(0.0, 9.0) {
        var a = -Double.pi * 0.5 + (i - 4.0) * 0.33 + sin(G.t * 0.07 + i) * 0.05
        var wd = 0.05 + 0.03 * hash(i)
        var rg = c.createLinearGradient(0.0, 0.0, cos(a) * V.w * 0.9, sin(a) * V.w * 0.9)
        rg.addColorStop(0.0, rgba(SK.sunc, 0.1 * lowSun * (1.0 - st)))
        rg.addColorStop(1.0, rgba(SK.sunc, 0.0))
        c.fillStyle = rg
        c.beginPath()
        c.moveTo(0.0, 0.0)
        c.lineTo(cos(a - wd) * V.w, sin(a - wd) * V.w)
        c.lineTo(cos(a + wd) * V.w, sin(a + wd) * V.w)
        c.fill()
      }
      c.restore()
    }
    c.fillStyle = SK.sunc
    c.beginPath()
    c.arc(SK.sunx, SK.suny, r, 0.0, TAU)
    c.fill()
  }
  var dusk = clamp(1.0 - abs(T.tod - 0.63) / 0.09, 0.0, 1.0) + clamp(1.0 - abs(T.tod - 0.0) / 0.06, 0.0, 1.0) + clamp(1.0 - abs(T.tod - 1.0) / 0.05, 0.0, 1.0)
  for cl in CLOUDS {
    var xx = ((cl.x + G.t * cl.sp * (1.0 + st * 6.0)) % 1.9 + 1.9) % 1.9 - 0.45
    var w = 420.0 * cl.s * V.s * 1.15
    var h = 170.0 * cl.s * V.s * 1.15
    var px = xx * V.w - V.cx * 0.02 * V.s % 50.0
    var py = cl.y * V.gy
    var base = ((cl.st != 0.0) ? st : 1.0)
    if (base < 0.02) {
      continue
    }
    var set = cloudSpr[cl.v]
    if (st > 0.0) {
      c.globalAlpha = base * st * 0.95
      c.drawImage(set[3.0], px, py - ((cl.st != 0.0) ? 20.0 : 0.0), w * ((cl.st != 0.0) ? 1.7 : 1.0), h * ((cl.st != 0.0) ? 1.5 : 1.0))
    }
    if !(cl.st != 0.0) {
      c.globalAlpha = (1.0 - st) * (1.0 - n) * (1.0 - min(1.0, dusk)) * 0.92
      if (c.globalAlpha > 0.01) {
        c.drawImage(set[0.0], px, py, w, h)
      }
      c.globalAlpha = (1.0 - st) * min(1.0, dusk) * 0.95
      if (c.globalAlpha > 0.01) {
        c.drawImage(set[1.0], px, py, w, h)
      }
      c.globalAlpha = (1.0 - st) * n * (1.0 - min(1.0, dusk)) * 0.85
      if (c.globalAlpha > 0.01) {
        c.drawImage(set[2.0], px, py, w, h)
      }
    }
  }
  c.globalAlpha = 1.0
  if ((SK.day != 0.0) && (st < 0.5)) {
    c.strokeStyle = rgba(68705460248.0, 0.55)
    c.lineWidth = 1.3 * V.s
    c.lineCap = "round"
    for i in rng(0.0, 6.0) {
      var bx2 = ((hash(i * 4.1) + G.t * 0.012 * (1.0 + hash(i) * 0.6)) % 1.2 - 0.1) * V.w
      var by2 = (0.14 + hash(i * 2.3) * 0.3) * V.gy + sin(G.t * 0.7 + i) * 6.0
      var fl = sin(G.t * 7.0 + i * 2.0) * 3.0 * V.s
      var wsp = 5.0 * V.s * (0.7 + hash(i * 9.0) * 0.6)
      c.beginPath()
      c.moveTo(bx2 - wsp, by2 - fl)
      c.quadraticCurveTo(bx2 - wsp * 0.4, by2 - fl * 0.2 - 1.0, bx2, by2)
      c.quadraticCurveTo(bx2 + wsp * 0.4, by2 - fl * 0.2 - 1.0, bx2 + wsp, by2 - fl)
      c.stroke()
    }
  }
}
func drawCirrus(_ c: Ctx) {
  var k = SK.day * (1.0 - clamp(T.wx.storm + T.wx.dust, 0.0, 1.0))
  if (k < 0.1) {
    return
  }
  setScr(c)
  c.fillStyle = 68719476735.0
  for i in rng(0.0, 7.0) {
    var x = (((hash(i * 2.3) + G.t * 0.0016 * (1.0 + hash(i))) % 1.4 + 1.4) % 1.4 - 0.2) * V.w
    var y = (0.05 + hash(i * 3.7) * 0.24) * V.gy
    var rx = (110.0 + hash(i * 5.1) * 170.0) * V.s
    c.globalAlpha = k * (0.1 + hash(i * 7.3) * 0.1)
    c.save()
    c.translate(x, y)
    c.rotate(-0.1 + hash(i) * 0.08)
    c.beginPath()
    c.ellipse(0.0, 0.0, rx, 2.6 * V.s, 0.0, 0.0, TAU)
    c.fill()
    c.beginPath()
    c.ellipse(rx * 0.3, 5.0 * V.s, rx * 0.6, 1.8 * V.s, 0.0, 0.0, TAU)
    c.fill()
    c.beginPath()
    c.ellipse(-rx * 0.4, -4.0 * V.s, rx * 0.45, 1.5 * V.s, 0.0, 0.0, TAU)
    c.fill()
    c.restore()
  }
  c.globalAlpha = 1.0
}
func drawNightSky(_ c: Ctx) {
  drawCirrus(c)
  var n = SK.night
  var st = clamp(T.wx.storm + ((T.wx.twister !== NIL) ? 1.0 : 0.0) + T.wx.dust, 0.0, 1.0)
  var a = n * (1.0 - st)
  if (a < 0.03) {
    return
  }
  setScr(c)
  do {
    c.save()
    c.translate(V.w * 0.56, V.gy * 0.36)
    c.rotate(-0.44)
    var bw = 70.0 * V.s
    var mg = c.createLinearGradient(0.0, -bw, 0.0, bw)
    mg.addColorStop(0.0, 9874175.0)
    mg.addColorStop(0.5, RGBA(170.0, 185.0, 255.0, 0.13 * a))
    mg.addColorStop(1.0, 9874175.0)
    c.fillStyle = mg
    c.fillRect(-V.w, -bw, V.w * 2.0, bw * 2.0)
    c.fillStyle = 68717833471.0
    for i in rng(0.0, 120.0) {
      var u = hash(i * 1.31) * 2.0 - 1.0
      var v = (hash(i * 2.17) + hash(i * 5.3) - 1.0) * 0.8
      var r = (0.5 + hash(i * 4.1) * 0.7) * V.s
      c.globalAlpha = a * (0.25 + hash(i * 3.7) * 0.45)
      c.fillRect(u * V.w, v * bw, r, r)
    }
    c.restore()
    c.globalAlpha = 1.0
    var sn = floor(G.t / 9.0)
    var st2 = G.t - sn * 9.0
    if ((st2 < 0.8) && (hash(sn * 3.3) > 0.35)) {
      var x0 = (0.15 + hash(sn * 1.7) * 0.7) * V.w
      var y0 = (0.06 + hash(sn * 2.9) * 0.3) * V.gy
      var dx = (120.0 + hash(sn) * 120.0) * V.s * ((hash(sn * 7.0) > 0.5) ? 1.0 : -1.0)
      var dy = 60.0 * V.s
      var u = st2 / 0.8
      c.strokeStyle = RGBA(255.0, 255.0, 255.0, a * (1.0 - u) * 0.9)
      c.lineWidth = 1.4 * V.s
      c.lineCap = "round"
      c.beginPath()
      c.moveTo(x0 + dx * u, y0 + dy * u)
      c.lineTo(x0 + dx * max(0.0, u - 0.25), y0 + dy * max(0.0, u - 0.25))
      c.stroke()
      c.lineCap = "butt"
    }
  }
  for s in STARS {
    var tw = 0.55 + 0.45 * sin(G.t * 1.7 + s[3.0])
    c.globalAlpha = a * tw * ((s[2.0] > 1.4) ? 1.0 : 0.7)
    var r = s[2.0] * V.s * 0.9
    var px = s[0.0] * V.w
    var py = s[1.0] * V.gy
    c.fillStyle = ((s[3.0] > 5.0) ? 68719468720.0 : ((s[3.0] < 1.2) ? 68714811647.0 : 68719476735.0))
    c.fillRect(px, py, r, r)
    if (s[2.0] > 1.55) {
      c.globalAlpha = a * tw * 0.5
      c.fillRect(px - r * 1.6, py + r * 0.35, r * 4.2, r * 0.3)
      c.fillRect(px + r * 0.35, py - r * 1.6, r * 0.3, r * 4.2)
    }
  }
  c.globalAlpha = a * 0.1
  c.save()
  c.translate(V.w * 0.5, V.gy * 0.3)
  c.rotate(-0.5)
  var mg = c.createLinearGradient(0.0, -V.gy * 0.22, 0.0, V.gy * 0.22)
  mg.addColorStop(0.0, 12503295.0)
  mg.addColorStop(0.5, 68715860735.0)
  mg.addColorStop(1.0, 12503295.0)
  c.fillStyle = mg
  c.fillRect(-V.w, -V.gy * 0.22, V.w * 2.0, V.gy * 0.44)
  c.restore()
  if !(SK.day != 0.0) {
    c.globalAlpha = a
    var mx = SK.sunx
    var my = SK.suny + V.gy * 0.08
    var r = 17.0 * V.s
    var gl = c.createRadialGradient(mx, my, 0.0, mx, my, r * 7.0)
    gl.addColorStop(0.0, 24054913023.0)
    gl.addColorStop(1.0, 13162495.0)
    c.fillStyle = gl
    c.fillRect(mx - r * 7.0, my - r * 7.0, r * 14.0, r * 14.0)
    c.fillStyle = 68718621951.0
    c.beginPath()
    c.arc(mx, my, r, 0.0, TAU)
    c.fill()
    c.fillStyle = 34369611213.0
    for __e80_105 in [[-0.3, -0.2, 0.22], [0.25, 0.2, 0.3], [-0.1, 0.45, 0.16], [0.4, -0.35, 0.13]] {
      let dx = __e80_105[0]
      let dy = __e80_105[1]
      let rr = __e80_105[2]
      c.beginPath()
      c.arc(mx + dx * r, my + dy * r, rr * r, 0.0, TAU)
      c.fill()
    }
  }
  if (TOWNS[T.i].land == "alpine") {
    c.save()
    c.globalCompositeOperation = "lighter"
    for rb in rng(0.0, 3.0) {
      for i in rng(0.0, 46.0) {
        var px = i / 46.0 * V.w * 1.1 - V.w * 0.05
        var wv = sin(i * 0.33 + G.t * 0.35 + rb * 2.0) + sin(i * 0.11 - G.t * 0.2 + rb)
        var h = (0.22 + 0.1 * wv) * V.gy
        var y0 = (0.1 + rb * 0.07 + 0.03 * sin(i * 0.21 + G.t * 0.25)) * V.gy
        var gr = c.createLinearGradient(0.0, y0, 0.0, y0 + h)
        gr.addColorStop(0.0, 5963690.0)
        gr.addColorStop(0.25, ((rb == 1.0) ? 61851990271.0 : 61846781866.0))
        gr.addColorStop(1.0, 3973375.0)
        c.fillStyle = gr
        c.globalAlpha = a * (0.05 + 0.05 * max(0.0, wv))
        c.fillRect(px, y0, V.w / 40.0, h)
      }
    }
    c.restore()
  }
  c.globalAlpha = 1.0
  if (hash(floor(G.t / 7.0)) > 0.7) {
    var k = G.t / 7.0 % 1.0
    if (k < 0.12) {
      var h0 = hash(floor(G.t / 7.0) * 3.3)
      var x0 = V.w * (0.2 + 0.6 * h0)
      var y0 = V.gy * (0.08 + 0.2 * h0)
      c.strokeStyle = RGBA(255.0, 255.0, 255.0, a * (1.0 - k / 0.12))
      c.lineWidth = 1.5 * V.s
      c.beginPath()
      c.moveTo(x0 + k * 900.0 * V.s, y0 + k * 360.0 * V.s)
      c.lineTo(x0 + k * 900.0 * V.s - 50.0 * V.s, y0 + k * 360.0 * V.s - 20.0 * V.s)
      c.stroke()
    }
  }
}
var LAND: Ent = NIL
func makeLand(_ i: Double) {
  var tw = TOWNS[i]
  var L = Ent.mk { $0.farA = []; $0.midA = []; $0.nearA = []; $0.deco = []; $0.fg = [] }
  var sd = i * 100.0
  if (tw.land == "mesa") {
    for k in rng(0.0, 22.0) {
      var h1 = hash(sd + k * 2.1)
      var big = h1 > 0.6
      L.farA.append(Ent.mk { $0.x = -900.0 + k * 330.0 + hash(sd + k) * 190.0; $0.w = (big ? 330.0 : 110.0) + hash(sd + k * 5.0) * 160.0; $0.h = (big ? 150.0 : 215.0) + hash(sd + k * 7.0) * 90.0; $0.sk = 0.16 + hash(sd + k * 9.0) * 0.2 })
    }
    for k in rng(0.0, 26.0) {
      L.midA.append(Ent.mk { $0.x = -1300.0 + k * 420.0 + hash(sd + k * 4.0) * 260.0; $0.w = 230.0 + hash(sd + k * 6.0) * 330.0; $0.h = 62.0 + hash(sd + k * 8.0) * 74.0; $0.sk = 0.3 + hash(sd + k * 3.0) * 0.25 })
    }
  } else if (tw.land == "alpine") {
    for k in rng(0.0, 26.0) {
      L.farA.append(Ent.mk { $0.x = -900.0 + k * 270.0 + hash(sd + k) * 160.0; $0.w = 380.0 + hash(sd + k * 5.0) * 300.0; $0.h = 230.0 + hash(sd + k * 7.0) * 190.0; $0.j = hash(sd + k * 11.0) })
    }
    for k in rng(0.0, 30.0) {
      L.midA.append(Ent.mk { $0.x = -1300.0 + k * 380.0 + hash(sd + k * 4.0) * 200.0; $0.w = 520.0 + hash(sd + k * 6.0) * 300.0; $0.h = 90.0 + hash(sd + k * 8.0) * 80.0; $0.j = hash(sd + k * 13.0) })
    }
  }
  for k in rng(0.0, 150.0) {
    L.deco.append(Ent.mk { $0.x = -1700.0 + k * 74.0 + hash(sd + k * 1.3) * 60.0; $0.s = 0.5 + hash(sd + k * 2.7) * 0.9; $0.v = hash(sd + k * 4.1); $0.y = hash(sd + k * 6.6) })
  }
  for k in rng(0.0, 90.0) {
    L.fg.append(Ent.mk { $0.x = -3600.0 + k * 84.0 + hash(sd + k * 3.1) * 60.0; $0.v = hash(sd + k * 5.9); $0.s = 0.7 + hash(sd + k * 8.3) * 0.8 })
  }
  LAND = L
}
func ridge(_ x: Double, _ f: Double, _ amp: Double, _ sd: Double) -> Double {
  return sin(x * f + sd) * amp + sin(x * f * 2.3 + sd * 2.0) * amp * 0.45 + sin(x * f * 5.1 + sd * 3.0) * amp * 0.18
}
func ridgePath(_ c: Ctx, _ par: Double, _ f: Double, _ amp: Double, _ base: Double, _ sd: Double, _ x0: Double, _ x1: Double) {
  c.beginPath()
  c.moveTo(x0, 60.0)
  do {
    var x = x0
    while (x <= x1 + 24.0) {
      c.lineTo(x, -base - ridge(x, f, amp, sd) - amp)
      x += 24.0
    }
  }
  c.lineTo(x1 + 24.0, 60.0)
  c.closePath()
}
func lgr(_ c: Ctx, _ y0: Double, _ y1: Double, _ c0: Double, _ c1: Double) -> Grad {
  var g = c.createLinearGradient(0.0, y0, 0.0, y1)
  g.addColorStop(0.0, c0)
  g.addColorStop(1.0, c1)
  return g
}
func jag(_ x: Double, _ f: Double, _ amp: Double, _ sd: Double) -> Double {
  return abs(sin(x * f + sd)) * amp + abs(sin(x * f * 2.7 + sd * 2.0)) * amp * 0.42 + sin(x * f * 7.0 + sd) * amp * 0.08
}
func jagPath(_ c: Ctx, _ f: Double, _ amp: Double, _ base: Double, _ sd: Double, _ x0: Double, _ x1: Double) {
  c.beginPath()
  c.moveTo(x0, 60.0)
  do {
    var x = x0
    while (x <= x1 + 12.0) {
      c.lineTo(x, -base - jag(x, f, amp, sd))
      x += 12.0
    }
  }
  c.lineTo(x1 + 12.0, 60.0)
  c.closePath()
}
func mesa(_ c: Ctx, _ m: Ent, _ col: Double, _ hz: Double, _ k: Double) {
  var sk = m.w * m.sk * 0.5
  var h = m.h
  func hc(_ cc: Double, _ kk: Double = 0.0) -> Double {
    return mixh(cc, hz, ((kk == 0.0) ? k : kk))
  }
  c.fillStyle = lgr(c, -h, 10.0, hc(col), hc(shade(col, 0.1), k + 0.14))
  c.beginPath()
  c.moveTo(m.x - sk * 0.9, 10.0)
  c.lineTo(m.x, -h * 0.42)
  c.lineTo(m.x + sk * 0.25, -h)
  c.lineTo(m.x + m.w - sk * 0.25, -h)
  c.lineTo(m.x + m.w, -h * 0.42)
  c.lineTo(m.x + m.w + sk * 0.9, 10.0)
  c.fill()
  c.fillStyle = hc(shade(col, 0.3))
  c.fillRect(m.x + sk * 0.25, -h, m.w - sk * 0.5, h * 0.045)
  c.fillStyle = hc(shade(col, 0.14))
  c.fillRect(m.x + sk * 0.25, -h * 0.955, m.w - sk * 0.5, h * 0.05)
  c.fillStyle = hc(shade(col, -0.2))
  c.fillRect(m.x + sk * 0.2, -h * 0.74, m.w - sk * 0.4, h * 0.04)
  c.fillRect(m.x + sk * 0.12, -h * 0.56, m.w - sk * 0.24, h * 0.03)
  c.fillStyle = hc(shade(col, 0.12))
  c.fillRect(m.x + sk * 0.16, -h * 0.66, m.w - sk * 0.32, h * 0.025)
  c.strokeStyle = rgba(mixh(shade(col, -0.22), hz, k), 0.5)
  c.lineWidth = 0.7
  c.beginPath()
  for q in rng(0.0, 9.0) {
    var yy = -h * (0.44 + q * 0.056 + hash(m.x + q * 7.0) * 0.02)
    var ins = sk * 0.25 * (1.0 - (-yy / h - 0.42) / 0.58)
    c.moveTo(m.x + ins + 2.0, yy)
    c.lineTo(m.x + m.w - ins - 2.0, yy + (hash(q + m.x) - 0.5) * 2.0)
  }
  c.stroke()
  c.strokeStyle = hc(shade(col, -0.3))
  c.lineWidth = 1.2
  c.beginPath()
  for q in rng(0.0, 8.0) {
    var fx = m.x + m.w * (0.07 + 0.11 * q + hash(m.x + q) * 0.05)
    var fl = h * (0.2 + hash(m.x * 2.0 + q) * 0.34)
    c.moveTo(fx, -h * 0.95)
    c.lineTo(fx + (hash(q + m.w) - 0.5) * 7.0, -h * 0.95 + fl)
  }
  c.stroke()
  c.fillStyle = hc(shade(col, -0.3))
  c.beginPath()
  c.moveTo(m.x + m.w * 0.64, -h)
  c.lineTo(m.x + m.w - sk * 0.25, -h)
  c.lineTo(m.x + m.w, -h * 0.42)
  c.lineTo(m.x + m.w + sk * 0.9, 10.0)
  c.lineTo(m.x + m.w * 0.72, 10.0)
  c.fill()
  for q in rng(0.0, 2.0) {
    if (hash(m.x * 1.3 + q * 4.1) < 0.45) {
      continue
    }
    var ax = m.x + m.w * (0.2 + 0.38 * q + hash(m.x + q * 9.0) * 0.1)
    var aw = m.w * 0.045 + 5.0
    var ah = h * 0.14
    c.fillStyle = hc(shade(col, -0.4))
    c.beginPath()
    c.moveTo(ax - aw, -h * 0.4)
    c.lineTo(ax - aw, -h * 0.4 - ah * 0.5)
    c.quadraticCurveTo(ax, -h * 0.4 - ah * 1.35, ax + aw, -h * 0.4 - ah * 0.5)
    c.lineTo(ax + aw, -h * 0.4)
    c.fill()
  }
  c.fillStyle = rgba(mixh(shade(col, 0.16), hz, k + 0.1), 0.75)
  c.beginPath()
  c.moveTo(m.x - sk * 0.9, 10.0)
  c.lineTo(m.x - sk * 0.05, -h * 0.4)
  for q in rng(0.0, 6.0 + 1.0) {
    c.lineTo(m.x + m.w * q / 6.0, -h * (0.4 - 0.05 * hash(m.x + q * 3.0) - q % 2.0 * 0.03))
  }
  c.lineTo(m.x + m.w + sk * 0.9, 10.0)
  c.fill()
  c.fillStyle = rgba(mixh(68708624954.0, hz, k + 0.1), 0.55)
  for q in rng(0.0, 14.0) {
    var tx = m.x - sk * 0.6 + hash(m.x * 3.0 + q) * (m.w + sk * 1.2)
    var ty = -h * 0.36 * hash(m.x + q * 5.0) * (1.0 - abs((tx - m.x - m.w / 2.0) / (m.w / 2.0 + sk)) * 0.8)
    c.beginPath()
    c.ellipse(tx, ty, 2.4, 1.3, 0.0, 0.0, TAU)
    c.fill()
  }
  if (hash(m.x * 0.7) > 0.62) {
    var px = m.x - sk - 30.0 - hash(m.x) * 30.0
    var pw = 14.0 + hash(m.x * 3.0) * 16.0
    var ph = h * (0.55 + hash(m.x * 5.0) * 0.3)
    c.fillStyle = lgr(c, -ph, 10.0, hc(col), hc(shade(col, 0.1), k + 0.14))
    c.beginPath()
    c.moveTo(px - pw, 10.0)
    c.lineTo(px - pw * 0.4, -ph * 0.5)
    c.lineTo(px - pw * 0.3, -ph)
    c.lineTo(px + pw * 0.3, -ph * 0.96)
    c.lineTo(px + pw * 0.5, -ph * 0.5)
    c.lineTo(px + pw, 10.0)
    c.fill()
    c.fillStyle = hc(shade(col, -0.28))
    c.beginPath()
    c.moveTo(px + pw * 0.05, -ph * 0.97)
    c.lineTo(px + pw * 0.3, -ph * 0.96)
    c.lineTo(px + pw * 0.5, -ph * 0.5)
    c.lineTo(px + pw, 10.0)
    c.lineTo(px + pw * 0.3, 10.0)
    c.fill()
  }
  if (SK.night > 0.2) {
    var ma = (SK.night - 0.2) * 0.75
    c.fillStyle = rgba(68713035496.0, ma * 0.24)
    c.beginPath()
    c.moveTo(m.x - sk * 0.9, 10.0)
    c.lineTo(m.x, -h * 0.42)
    c.lineTo(m.x + sk * 0.25, -h)
    c.lineTo(m.x + m.w * 0.64, -h)
    c.lineTo(m.x + m.w * 0.72, 10.0)
    c.fill()
    c.strokeStyle = rgba(68716651263.0, min(1.0, ma * 1.5))
    c.lineWidth = 1.7
    c.lineJoin = "round"
    c.beginPath()
    c.moveTo(m.x - sk * 0.4, -h * 0.2)
    c.lineTo(m.x, -h * 0.42)
    c.lineTo(m.x + sk * 0.25, -h)
    c.lineTo(m.x + m.w - sk * 0.25, -h)
    c.stroke()
  }
}
func hazeBand(_ c: Ctx, _ x0: Double, _ x1: Double, _ y0: Double, _ y1: Double, _ a: Double) {
  var g = c.createLinearGradient(0.0, y0, 0.0, y1)
  g.addColorStop(0.0, rgba(SK.bot, 0.0))
  g.addColorStop(1.0, rgba(mixh(SK.bot, 68719476735.0, 0.15 * (1.0 - SK.night)), a))
  c.fillStyle = g
  c.fillRect(x0, y0, x1 - x0, y1 - y0 + 30.0)
}
func drawBack(_ c: Ctx) -> Bool {
  var tw = TOWNS[T.i]
  var nm = ((tw.land == "plains") ? "back_plains" : ((tw.land == "alpine") ? "back_alpine" : "back_mesa"))
  var p = pic(nm, jround(V.w * V.dpr * 1.3))
  if (p.width < 4.0) {
    return false
  }
  setScr(c)
  var w = p.width / V.dpr
  var h = p.height / V.dpr
  var t = clamp((V.cx + HALF + 400.0) / (2.0 * HALF + 800.0), 0.0, 1.0)
  var hid = isHide()
  var bx = jround(-(w - V.w) * t * V.dpr) / V.dpr
  if hid {
    c.save()
    c.translate(V.w, 0.0)
    c.scale(-1.0, 1.0)
    c.drawImage(p, bx, V.gy - h + 1.5, w, h)
    c.restore()
  } else {
    c.drawImage(p, bx, V.gy - h + 1.5, w, h)
  }
  c.globalCompositeOperation = "source-atop"
  var dk = or(SK.dusk, 0.0)
  if hid {
    c.fillStyle = 20624056902.0
    c.fillRect(0.0, V.gy - h, V.w, h + 2.0)
  }
  if (SK.night < 0.9) {
    var hzA = 0.3 * (1.0 - SK.night) * (1.0 - SK.night) * (1.0 - or(SK.dusk, 0.0) * 0.6)
    c.fillStyle = RGBA(222.0, 212.0, 224.0, hzA)
    c.fillRect(0.0, V.gy - h, V.w, h + 2.0)
    var hg = c.createLinearGradient(0.0, V.gy - h * 0.45, 0.0, V.gy)
    hg.addColorStop(0.0, 15523542.0)
    hg.addColorStop(1.0, RGBA(236.0, 222.0, 214.0, hzA * 0.75))
    c.fillStyle = hg
    c.fillRect(0.0, V.gy - h * 0.45, V.w, h * 0.45 + 2.0)
  }
  if (dk > 0.03) {
    c.fillStyle = RGBA(255.0, 128.0, 64.0, 0.15 * dk * (1.0 - SK.night))
    c.fillRect(0.0, V.gy - h, V.w, h + 2.0)
  }
  if (SK.night > 0.2) {
    c.fillStyle = RGBA(60.0, 92.0, 190.0, 0.17 * SK.night)
    c.fillRect(0.0, V.gy - h, V.w, h + 2.0)
  }
  if (SK.night < 0.6) {
    for i in rng(0.0, 3.0) {
      var sx = (G.t * (5.0 + i * 2.0) + i * V.w * 0.45) % (V.w * 1.6) - V.w * 0.3
      var rx = V.w * (0.18 + i * 0.03)
      var sg = c.createRadialGradient(0.0, 0.0, 0.0, 0.0, 0.0, rx)
      sg.addColorStop(0.0, RGBA(20.0, 10.0, 30.0, 0.2 * (1.0 - SK.night)))
      sg.addColorStop(1.0, 1313310.0)
      c.save()
      c.translate(sx, V.gy - h * (0.28 + i * 0.14))
      c.scale(1.0, h * 0.26 / rx)
      c.fillStyle = sg
      c.beginPath()
      c.arc(0.0, 0.0, rx, 0.0, 6.283)
      c.fill()
      c.restore()
    }
  }
  c.globalCompositeOperation = "source-over"
  if (SK.night < 0.5) {
    for i in rng(0.0, 4.0) {
      c.fillStyle = RGBA(255.0, 236.0, 214.0, 0.055 * (1.0 - SK.night * 2.0))
      c.fillRect(0.0, V.gy - 7.0 - i * 6.0, V.w, 8.0 + i * 6.0)
    }
    var sp = G.t % 120.0 / 120.0
    if (sp < 0.6) {
      var cxx = V.w * (1.05 - sp * 1.9)
      var cy = V.gy - h * 0.1
      c.fillStyle = 48104220702.0
      c.fillRect(cxx, cy - 2.2, 5.0, 2.2)
      c.fillRect(cxx - 3.4, cy - 1.4, 3.0, 1.2)
      for i in rng(0.0, 5.0) {
        c.fillStyle = RGBA(226.0, 200.0, 166.0, 0.2 - i * 0.035)
        c.beginPath()
        c.arc(cxx + 7.0 + i * 5.0, cy - 1.5 - i * 0.7, 1.6 + i * 0.9, 0.0, 6.283)
        c.fill()
      }
    }
  } else {
    c.globalCompositeOperation = "lighter"
    for i in rng(0.0, 3.0) {
      var fx = V.w * (0.2 + i * 0.31)
      var fy = V.gy - h * (0.2 + i * 7.0 % 3.0 * 0.06)
      var fk = 0.6 + 0.4 * sin(G.t * (7.0 + i) + i * 2.0)
      c.fillStyle = RGBA(255.0, 170.0, 80.0, 0.75 * fk)
      c.beginPath()
      c.arc(fx, fy, 1.1, 0.0, 6.283)
      c.fill()
      c.fillStyle = RGBA(255.0, 140.0, 60.0, 0.12 * fk)
      c.beginPath()
      c.arc(fx, fy, 6.0, 0.0, 6.283)
      c.fill()
    }
    c.globalCompositeOperation = "source-over"
  }
  var gp = G.t % 52.0 / 52.0
  if ((gp < 0.5) && (SK.night < 0.5)) {
    var gx = -60.0 + gp * 2.0 * (V.w + 120.0)
    var gy = V.gy - h * 0.86 + sin(G.t * 0.4) * 6.0
    c.strokeStyle = 48102907432.0
    c.lineWidth = 1.0
    for i in rng(0.0, 7.0) {
      var k = i - 3.0
      var bx = gx - abs(k) * 9.0
      var by = gy + k * 5.0
      var fl = 2.0 + sin(G.t * 7.0 + i) * 1.4
      c.beginPath()
      c.moveTo(bx - 3.5, by - fl)
      c.lineTo(bx, by)
      c.lineTo(bx + 3.5, by - fl)
      c.stroke()
    }
  }
  return true
}
func drawCard(_ c: Ctx, _ name: String, _ a: Double) -> Bool {
  var p = pic(name, jround(W * DPR))
  if (p.width < 4.0) {
    return false
  }
  if (p.height < H * DPR - 2.0) {
    p = pic(name, ceil(W * DPR * H * DPR / p.height))
  }
  var w = p.width / DPR
  var h = p.height / DPR
  c.setTransform(DPR, 0.0, 0.0, DPR, 0.0, 0.0)
  c.globalAlpha = a
  var dy = max(0.0, (h - H) / 2.0) * 0.85 * sin(G.t * 0.11)
  var dx = max(0.0, (w - W) / 2.0) * 0.85 * sin(G.t * 0.09)
  c.drawImage(p, (W - w) / 2.0 + dx, (H - h) / 2.0 + dy, w, h)
  c.globalCompositeOperation = "lighter"
  c.fillStyle = RGBA(255.0, 170.0, 90.0, 0.035 + 0.03 * sin(G.t * 0.7))
  c.fillRect(0.0, 0.0, W, H)
  for i in rng(0.0, 10.0) {
    var sx = (hash(i * 9.1) * W + G.t * (3.0 + hash(i * 2.1) * 4.0)) % W
    var sy = (hash(i * 6.3) * H + sin(G.t * 0.4 + i) * 12.0 + H) % H
    c.fillStyle = RGBA(255.0, 244.0, 224.0, 0.16 + 0.1 * sin(G.t * 1.3 + i))
    c.beginPath()
    c.arc(sx, sy, 0.9, 0.0, 6.283)
    c.fill()
  }
  c.globalCompositeOperation = "source-over"
  var vg = c.createRadialGradient(W / 2.0, H / 2.0, min(W, H) * 0.5, W / 2.0, H / 2.0, hypot(W, H) * 0.6)
  vg.addColorStop(0.0, 525318.0)
  vg.addColorStop(1.0, 34360263686.0)
  c.fillStyle = vg
  c.fillRect(0.0, 0.0, W, H)
  c.globalAlpha = 1.0
  return true
}
func drawTitleFx(_ c: Ctx) {
  c.setTransform(DPR, 0.0, 0.0, DPR, 0.0, 0.0)
  c.globalCompositeOperation = "lighter"
  for i in rng(0.0, 16.0) {
    var sp = 7.0 + hash(i * 3.7) * 9.0
    var ph = (G.t * sp + hash(i * 1.9) * H) % (H * 0.7)
    var x = hash(i * 5.3) * W + sin(G.t * 0.6 + i) * 14.0
    var y = H - ph
    var a = 0.5 * (1.0 - ph / (H * 0.7))
    c.fillStyle = RGBA(255.0, 186.0, 104.0, a)
    c.beginPath()
    c.arc(x, y, 1.1 + hash(i) * 1.1, 0.0, 6.283)
    c.fill()
  }
  for i in rng(0.0, 9.0) {
    var a = 0.25 + 0.25 * sin(G.t * (1.2 + hash(i * 2.2)) + i * 1.7)
    c.fillStyle = RGBA(255.0, 246.0, 226.0, a)
    c.beginPath()
    c.arc(hash(i * 7.1) * W, hash(i * 4.3) * H * 0.22, 1.0, 0.0, 6.283)
    c.fill()
  }
  var pu = 0.5 + 0.5 * sin(G.t * 0.9)
  for i in rng(0.0, 3.0) {
    var sg = c.createRadialGradient(W * 0.906, H * 0.47, 0.0, W * 0.906, H * 0.47, H * (0.12 + i * 0.09))
    sg.addColorStop(0.0, RGBA(255.0, 196.0, 110.0, 0.07 + 0.05 * pu))
    sg.addColorStop(1.0, 16761966.0)
    c.fillStyle = sg
    c.beginPath()
    c.arc(W * 0.906, H * 0.47, H * (0.12 + i * 0.09), 0.0, 6.283)
    c.fill()
  }
  c.globalCompositeOperation = "source-over"
  for i in rng(0.0, 5.0) {
    var ph = (G.t * 0.11 + i * 0.2) % 1.0
    var px = W * 0.955 + ph * W * 0.05 + sin(G.t * 0.7 + i) * 4.0
    var py = H * 0.66 - ph * H * 0.22
    var pr = H * (0.03 + ph * 0.07)
    var pg = c.createRadialGradient(px, py, 0.0, px, py, pr)
    pg.addColorStop(0.0, RGBA(236.0, 226.0, 214.0, 0.2 * (1.0 - ph)))
    pg.addColorStop(1.0, 15524566.0)
    c.fillStyle = pg
    c.beginPath()
    c.arc(px, py, pr, 0.0, 6.283)
    c.fill()
  }
  var ss = G.t % 17.0 / 17.0
  if (ss < 0.07) {
    var k = ss / 0.07
    var x0 = W * (0.2 + hash(floor(G.t / 17.0) * 3.1) * 0.5)
    var y0 = H * 0.06
    c.strokeStyle = RGBA(255.0, 250.0, 236.0, 0.8 * (1.0 - k))
    c.lineWidth = 1.3
    c.beginPath()
    c.moveTo(x0 + k * W * 0.16, y0 + k * H * 0.1)
    c.lineTo(x0 + k * W * 0.16 - W * 0.04, y0 + k * H * 0.1 - H * 0.025)
    c.stroke()
  }
}
func drawLand(_ c: Ctx) {
  if drawBack(c) {
    return
  }
  var tw = TOWNS[T.i]
  var hz = mixh(mixh(SK.bot, tw.dirt, 0.24 * (1.0 - SK.night)), 68702699520.0, SK.night * 0.2)
  func haze(_ col: Double, _ k: Double) -> Double {
    return mixh(col, hz, k)
  }
  func span(_ par: Double) -> [Double] {
    var hw = V.w / 2.0 / V.s
    return [V.cx * par - hw - 40.0, V.cx * par + hw + 40.0]
  }
  var par = 0.07
  setCam(c, par, -16.0 * V.s)
  let __t145_40 = span(par)
  var x0 = __t145_40[0]
  var x1 = __t145_40[1]
  if (tw.land == "mesa") {
    c.fillStyle = lgr(c, -60.0, 10.0, haze(tw.far, 0.56), haze(tw.far, 0.72))
    ridgePath(c, par, 0.0021, 20.0, 18.0, 1.0, x0, x1)
    c.fill()
    for m in LAND.farA {
      if ((m.x + m.w < x0 - 140.0) || (m.x > x1 + 140.0)) {
        continue
      }
      mesa(c, m, tw.far, hz, 0.36)
    }
    hazeBand(c, x0, x1, -70.0, 10.0, 0.5)
  } else if (tw.land == "alpine") {
    c.fillStyle = lgr(c, -330.0, 0.0, haze(68712112324.0, 0.5), haze(68712112324.0, 0.8))
    jagPath(c, 0.0041, 150.0, 90.0, 3.0, x0, x1)
    c.fill()
    c.fillStyle = rgba(68718754047.0, 0.5 * (1.0 - SK.night * 0.5))
    c.beginPath()
    do {
      var x = x0
      while (x <= x1) {
        var y = -90.0 - jag(x, 0.0041, 150.0, 3.0)
        if (y < (-205.0)) {
          c.moveTo(x - 9.0, y + 26.0 + hash(x) * 14.0)
          c.lineTo(x, y)
          c.lineTo(x + 12.0, y + 30.0 + hash(x + 1.0) * 16.0)
        }
        x += 12.0
      }
    }
    c.fill()
    for m in LAND.farA {
      if ((m.x + m.w < x0 - 80.0) || (m.x > x1 + 80.0)) {
        continue
      }
      var ax = m.x + m.w * (0.4 + 0.2 * m.j)
      var h = m.h
      var w = m.w
      c.fillStyle = lgr(c, -h, 20.0, haze(shade(tw.far, 0.12), 0.42), haze(tw.far, 0.7))
      c.beginPath()
      c.moveTo(m.x, 20.0)
      c.lineTo(m.x + w * 0.2, -h * 0.45)
      c.lineTo(ax - w * 0.1, -h * 0.78)
      c.lineTo(ax, -h)
      c.lineTo(ax + w * 0.12, -h * 0.7)
      c.lineTo(m.x + w * 0.8, -h * 0.38)
      c.lineTo(m.x + w, 20.0)
      c.fill()
      c.fillStyle = lgr(c, -h, 20.0, haze(shade(tw.far, -0.3), 0.42), haze(shade(tw.far, -0.12), 0.68))
      c.beginPath()
      c.moveTo(ax, -h)
      c.lineTo(ax + w * 0.12, -h * 0.7)
      c.lineTo(m.x + w * 0.8, -h * 0.38)
      c.lineTo(m.x + w, 20.0)
      c.lineTo(ax + w * 0.1, 20.0)
      c.lineTo(ax + w * 0.02, -h * 0.4)
      c.lineTo(ax + w * 0.05, -h * 0.62)
      c.fill()
      c.fillStyle = haze(shade(tw.far, -0.2), 0.46)
      c.beginPath()
      c.moveTo(ax - w * 0.1, -h * 0.78)
      c.lineTo(ax - w * 0.16, -h * 0.3)
      c.lineTo(ax - w * 0.2, 20.0)
      c.lineTo(ax - w * 0.12, 20.0)
      c.lineTo(ax - w * 0.07, -h * 0.5)
      c.fill()
      c.beginPath()
      c.moveTo(m.x + w * 0.2, -h * 0.45)
      c.lineTo(m.x + w * 0.24, -h * 0.1)
      c.lineTo(m.x + w * 0.3, 20.0)
      c.lineTo(m.x + w * 0.22, 20.0)
      c.fill()
      c.fillStyle = haze(68718885375.0, 0.2)
      c.beginPath()
      c.moveTo(ax, -h)
      c.lineTo(ax - w * 0.1, -h * 0.78)
      c.lineTo(ax - w * 0.15, -h * 0.56)
      c.lineTo(ax - w * 0.105, -h * 0.63)
      c.lineTo(ax - w * 0.08, -h * 0.5)
      c.lineTo(ax - w * 0.04, -h * 0.62)
      c.lineTo(ax - w * 0.01, -h * 0.47)
      c.lineTo(ax + w * 0.02, -h * 0.6)
      c.fill()
      c.fillStyle = haze(68715598058.0, 0.25)
      c.beginPath()
      c.moveTo(ax, -h)
      c.lineTo(ax + w * 0.02, -h * 0.6)
      c.lineTo(ax + w * 0.05, -h * 0.5)
      c.lineTo(ax + w * 0.08, -h * 0.6)
      c.lineTo(ax + w * 0.11, -h * 0.46)
      c.lineTo(ax + w * 0.12, -h * 0.7)
      c.fill()
      c.fillStyle = haze(68718885375.0, 0.3)
      for q in rng(0.0, 5.0) {
        var sx2 = m.x + w * (0.24 + q * 0.035)
        var sy2 = -h * (0.42 + q * 0.07)
        c.beginPath()
        c.moveTo(sx2, sy2)
        c.lineTo(sx2 + w * 0.03, sy2 + h * 0.14)
        c.lineTo(sx2 + w * 0.012, sy2 + h * 0.1)
        c.fill()
      }
    }
    hazeBand(c, x0, x1, -110.0, 20.0, 0.75)
  } else {
    c.fillStyle = lgr(c, -150.0, 0.0, haze(68710729384.0, 0.55), haze(68710729384.0, 0.85))
    jagPath(c, 0.0013, 46.0, 62.0, 2.0, x0, x1)
    c.fill()
    c.fillStyle = lgr(c, -120.0, 10.0, haze(tw.far, 0.52), haze(tw.far, 0.72))
    ridgePath(c, par, 0.0016, 46.0, 30.0, 2.0, x0, x1)
    c.fill()
    c.fillStyle = haze(shade(tw.far, -0.35), 0.5)
    do {
      var x = floor(x0 / 46.0) * 46.0
      while (x < x1) {
        defer {
          x += 46.0
        }
        if (hash(x * 0.31) < 0.45) {
          continue
        }
        var y = -30.0 - ridge(x, 0.0016, 46.0, 2.0) - 46.0
        var r = 5.0 + hash(x) * 7.0
        c.beginPath()
        c.arc(x, y - r * 0.5, r, 0.0, TAU)
        c.arc(x + r, y - r * 0.2, r * 0.8, 0.0, TAU)
        c.arc(x - r * 0.9, y - r * 0.1, r * 0.7, 0.0, TAU)
        c.fill()
      }
    }
    c.fillStyle = lgr(c, -70.0, 10.0, haze(shade(tw.far, 0.1), 0.36), haze(tw.far, 0.6))
    ridgePath(c, par, 0.0031, 26.0, 8.0, 5.0, x0, x1)
    c.fill()
    hazeBand(c, x0, x1, -60.0, 10.0, 0.45)
  }
  par = 0.2
  setCam(c, par, -10.0 * V.s)
  let __a162_31 = span(par)
  x0 = __a162_31[0]
  x1 = __a162_31[1]
  if (tw.land == "mesa") {
    c.fillStyle = lgr(c, -40.0, 10.0, haze(tw.mid, 0.34), haze(tw.mid, 0.5))
    ridgePath(c, par, 0.0032, 13.0, 10.0, 7.0, x0, x1)
    c.fill()
    for m in LAND.midA {
      if ((m.x + m.w < x0 - 140.0) || (m.x > x1 + 140.0)) {
        continue
      }
      mesa(c, m, tw.mid, hz, 0.15)
    }
    hazeBand(c, x0, x1, -36.0, 10.0, 0.32)
  } else if (tw.land == "alpine") {
    c.fillStyle = lgr(c, -150.0, 10.0, haze(68706062399.0, 0.3), haze(68706062399.0, 0.52))
    ridgePath(c, par, 0.0026, 40.0, 50.0, 3.0, x0, x1)
    c.fill()
    c.fillStyle = haze(68705469236.0, 0.3)
    c.beginPath()
    do {
      var x = floor(x0 / 13.0) * 13.0
      while (x < x1) {
        var y = -50.0 - ridge(x, 0.0026, 40.0, 3.0) - 40.0
        var hh = 16.0 + hash(x * 0.77) * 20.0
        c.moveTo(x - 7.0, y + 5.0)
        c.lineTo(x, y - hh)
        c.lineTo(x + 7.0, y + 5.0)
        x += 13.0
      }
    }
    c.fill()
    c.fillStyle = rgba(68718754047.0, 0.32 * (0.4 + T.wx.snowCover * 0.6))
    c.beginPath()
    do {
      var x = floor(x0 / 13.0) * 13.0
      while (x < x1) {
        defer {
          x += 13.0
        }
        if (hash(x * 0.4) < 0.5) {
          continue
        }
        var y = -50.0 - ridge(x, 0.0026, 40.0, 3.0) - 40.0
        var hh = 16.0 + hash(x * 0.77) * 20.0
        c.moveTo(x - 3.0, y - hh * 0.55)
        c.lineTo(x, y - hh)
        c.lineTo(x + 3.0, y - hh * 0.55)
      }
    }
    c.fill()
    c.fillStyle = haze(68704876073.0, 0.22)
    c.beginPath()
    do {
      var x = floor(x0 / 19.0) * 19.0
      while (x < x1) {
        var y = -50.0 - ridge(x, 0.0026, 40.0, 3.0) - 40.0 + 26.0 + hash(x) * 26.0
        var hh = 20.0 + hash(x * 0.5) * 16.0
        c.moveTo(x - 8.0, y + 6.0)
        c.lineTo(x, y - hh)
        c.lineTo(x + 8.0, y + 6.0)
        x += 19.0
      }
    }
    c.fill()
    hazeBand(c, x0, x1, -70.0, 10.0, 0.5)
  } else {
    c.fillStyle = lgr(c, -60.0, 10.0, haze(tw.mid, 0.26), haze(shade(tw.mid, -0.1), 0.4))
    ridgePath(c, par, 0.0036, 22.0, 16.0, 9.0, x0, x1)
    c.fill()
    do {
      var x = floor(x0 / 150.0) * 150.0
      while (x < x1) {
        defer {
          x += 150.0
        }
        var v = hash(x * 0.13)
        if (v < 0.3) {
          continue
        }
        c.fillStyle = rgba(((v > 0.7) ? 68716902490.0 : ((v > 0.5) ? 68708956730.0 : 68714799178.0)), 0.5 * (1.0 - SK.night * 0.5))
        c.beginPath()
        var w2 = 90.0 + v * 50.0
        for q in rng(0.0, 6.0 + 1.0) {
          var xx = x + w2 * q / 6.0
          c.lineTo(xx, -16.0 - ridge(xx, 0.0036, 22.0, 9.0) - 22.0 + 4.0)
        }
        for q in rngDown(6.0, 0.0) {
          var xx = x + w2 * q / 6.0 + 12.0
          c.lineTo(xx, -16.0 - ridge(xx, 0.0036, 22.0, 9.0) - 22.0 + 17.0)
        }
        c.fill()
        c.strokeStyle = rgba(68706515488.0, 0.22)
        c.lineWidth = 0.8
        c.beginPath()
        for q in rng(1.0, 6.0) {
          var xx = x + w2 * q / 6.0
          c.moveTo(xx, -16.0 - ridge(xx, 0.0036, 22.0, 9.0) - 22.0 + 4.0)
          c.lineTo(xx + 12.0, -16.0 - ridge(xx + 12.0, 0.0036, 22.0, 9.0) - 22.0 + 17.0)
        }
        c.stroke()
      }
    }
    c.fillStyle = haze(shade(tw.mid, -0.4), 0.2)
    do {
      var x = floor(x0 / 90.0) * 90.0
      while (x < x1) {
        defer {
          x += 90.0
        }
        if (hash(x * 0.57) < 0.55) {
          continue
        }
        var y = -16.0 - ridge(x, 0.0036, 22.0, 9.0) - 22.0
        var r = 7.0 + hash(x) * 8.0
        c.fillRect(x - 1.0, y - r, 2.0, r)
        c.beginPath()
        c.arc(x, y - r * 1.4, r, 0.0, TAU)
        c.arc(x + r * 0.8, y - r, r * 0.7, 0.0, TAU)
        c.arc(x - r * 0.8, y - r * 0.9, r * 0.75, 0.0, TAU)
        c.fill()
      }
    }
    hazeBand(c, x0, x1, -34.0, 10.0, 0.3)
  }
  par = 0.45
  setCam(c, par, -6.0 * V.s)
  let __a176_31 = span(par)
  x0 = __a176_31[0]
  x1 = __a176_31[1]
  var ncol = haze(tw.near, 0.14)
  c.fillStyle = ncol
  ridgePath(c, par, 0.0052, 9.0, 12.0, 4.0, x0, x1)
  c.fill()
  var dcol = haze(shade(tw.near, -0.25), 0.1)
  c.fillStyle = dcol
  c.strokeStyle = dcol
  for d in LAND.deco {
    if ((d.x < x0 - 40.0) || (d.x > x1 + 40.0)) {
      continue
    }
    var by = -12.0 - ridge(d.x, 0.0052, 9.0, 4.0) - 9.0 + 3.0
    var s = d.s
    if (tw.plant == "saguaro") {
      var hi = haze(shade(tw.near, 0.05), 0.1)
      if (d.v < 0.3) {
        c.lineWidth = 5.0 * s
        c.lineCap = "round"
        c.beginPath()
        c.moveTo(d.x, by)
        c.lineTo(d.x, by - 34.0 * s)
        c.moveTo(d.x - 9.0 * s, by - 24.0 * s)
        c.lineTo(d.x - 9.0 * s, by - 12.0 * s)
        c.quadraticCurveTo(d.x - 9.0 * s, by - 9.0 * s, d.x, by - 9.0 * s)
        if (d.y > 0.4) {
          c.moveTo(d.x + 9.0 * s, by - 30.0 * s)
          c.lineTo(d.x + 9.0 * s, by - 18.0 * s)
          c.quadraticCurveTo(d.x + 9.0 * s, by - 15.0 * s, d.x, by - 15.0 * s)
        }
        c.stroke()
        c.strokeStyle = hi
        c.lineWidth = 0.8
        c.beginPath()
        c.moveTo(d.x - 1.2 * s, by - 2.0)
        c.lineTo(d.x - 1.2 * s, by - 33.0 * s)
        c.stroke()
        c.strokeStyle = dcol
        if (d.y > 0.8) {
          c.fillStyle = 68718553298.0
          c.fillRect(d.x - 1.4, by - 37.0 * s, 2.8, 1.6)
          c.fillStyle = dcol
        }
      } else if (d.v < 0.42) {
        for __e181_23 in [[0.0, -5.0, 5.0], [-6.0, -10.0, 4.4], [5.0, -12.0, 4.6], [-1.0, -17.0, 4.0], [9.0, -5.0, 3.6]] {
          let px = __e181_23[0]
          let py = __e181_23[1]
          let r = __e181_23[2]
          c.beginPath()
          c.ellipse(d.x + px * s, by + py * s, r * s * 0.8, r * s, px * 0.05, 0.0, TAU)
          c.fill()
        }
        c.fillStyle = 68715827306.0
        c.fillRect(d.x - 7.0 * s, by - 15.0 * s, 1.6, 1.6)
        c.fillRect(d.x + 5.0 * s, by - 18.0 * s, 1.6, 1.6)
        c.fillStyle = dcol
      } else if (d.v < 0.54) {
        c.lineWidth = 1.3
        c.beginPath()
        for q in rng(-4.0, 4.0 + 1.0) {
          c.moveTo(d.x, by)
          c.lineTo(d.x + q * 3.4 * s, by - (13.0 - abs(q) * 1.6) * s)
        }
        c.moveTo(d.x, by)
        c.lineTo(d.x + 1.0, by - 27.0 * s)
        c.stroke()
        c.fillStyle = 68717960384.0
        c.beginPath()
        c.ellipse(d.x + 1.0, by - 27.0 * s, 2.0 * s, 5.0 * s, 0.0, 0.0, TAU)
        c.fill()
        c.fillStyle = dcol
      } else if (d.v < 0.62) {
        c.lineWidth = 2.2 * s
        c.beginPath()
        c.moveTo(d.x, by)
        c.lineTo(d.x + 2.0 * s, by - 18.0 * s)
        c.lineTo(d.x - 6.0 * s, by - 30.0 * s)
        c.moveTo(d.x + 2.0 * s, by - 18.0 * s)
        c.lineTo(d.x + 10.0 * s, by - 27.0 * s)
        c.moveTo(d.x + 1.0 * s, by - 10.0 * s)
        c.lineTo(d.x - 8.0 * s, by - 16.0 * s)
        c.stroke()
      } else if (d.v < 0.7) {
        c.lineWidth = 1.2
        c.beginPath()
        for q in rng(0.0, 7.0) {
          c.moveTo(d.x, by)
          c.quadraticCurveTo(d.x + (q - 3.0) * 2.0 * s, by - 16.0 * s, d.x + (q - 3.0) * 5.0 * s, by - (24.0 + hash(q + d.x) * 8.0) * s)
        }
        c.stroke()
        c.fillStyle = 68715825710.0
        do {
          var q = 0.0
          while (q < 7.0) {
            c.fillRect(d.x + (q - 3.0) * 5.0 * s - 1.0, by - (26.0 + hash(q + d.x) * 8.0) * s, 2.0, 2.4)
            q += 2.0
          }
        }
        c.fillStyle = dcol
      } else {
        c.beginPath()
        c.ellipse(d.x, by - 3.0 * s, 12.0 * s, 6.0 * s, 0.0, 0.0, TAU)
        c.fill()
        c.fillStyle = hi
        c.beginPath()
        c.ellipse(d.x - 3.0 * s, by - 5.4 * s, 6.0 * s, 2.2 * s, -0.2, 0.0, TAU)
        c.fill()
        c.fillStyle = dcol
        if (d.y > 0.86) {
          c.fillStyle = 68717961424.0
          c.beginPath()
          c.ellipse(d.x + 16.0 * s, by - 2.0, 3.4, 2.4, 0.0, 0.0, TAU)
          c.fill()
          c.strokeStyle = 68717961424.0
          c.lineWidth = 1.0
          c.beginPath()
          c.moveTo(d.x + 13.0 * s, by - 3.0)
          c.quadraticCurveTo(d.x + 10.0 * s, by - 7.0, d.x + 12.0 * s, by - 9.0)
          c.moveTo(d.x + 19.0 * s, by - 3.0)
          c.quadraticCurveTo(d.x + 22.0 * s, by - 7.0, d.x + 20.0 * s, by - 9.0)
          c.stroke()
          c.fillStyle = dcol
          c.strokeStyle = dcol
        }
      }
    } else if (tw.plant == "pine") {
      var n = ((d.v < 0.75) ? 3.0 : 2.0)
      for k in rng(0.0, n) {
        var ww = (15.0 - k * 4.0) * s
        var yy = by - k * 13.0 * s
        c.beginPath()
        c.moveTo(d.x - ww, yy)
        c.lineTo(d.x, yy - 22.0 * s)
        c.lineTo(d.x + ww, yy)
        c.fill()
      }
      c.fillRect(d.x - 1.5 * s, by, 3.0 * s, 5.0 * s)
      if (T.wx.snowCover > 0.2) {
        c.fillStyle = rgba(68719476735.0, 0.5 * T.wx.snowCover)
        c.beginPath()
        c.moveTo(d.x - 6.0 * s, by - (n - 1.0) * 13.0 * s - 10.0 * s)
        c.lineTo(d.x, by - (n - 1.0) * 13.0 * s - 22.0 * s)
        c.lineTo(d.x + 6.0 * s, by - (n - 1.0) * 13.0 * s - 10.0 * s)
        c.fill()
        c.fillStyle = dcol
      }
    } else {
      if (d.v < 0.12) {
        c.lineWidth = 2.0
        c.beginPath()
        c.moveTo(d.x, by)
        c.lineTo(d.x, by - 46.0 * s)
        c.stroke()
        c.beginPath()
        c.moveTo(d.x - 6.0 * s, by)
        c.lineTo(d.x, by - 40.0 * s)
        c.lineTo(d.x + 6.0 * s, by)
        c.stroke()
        c.fillRect(d.x, by - 47.0 * s, 12.0 * s, 2.0)
        c.fillRect(d.x + 9.0 * s, by - 50.0 * s, 5.0 * s, 8.0 * s)
        c.save()
        c.translate(d.x, by - 46.0 * s)
        c.rotate(G.t * (1.5 + T.wx.storm * 6.0))
        for k in rng(0.0, 12.0) {
          c.rotate(TAU / 12.0)
          c.beginPath()
          c.moveTo(0.0, 0.0)
          c.lineTo(-1.6 * s, 8.0 * s)
          c.lineTo(1.6 * s, 8.0 * s)
          c.fill()
        }
        c.restore()
      } else if (d.v < 0.3) {
        c.fillRect(d.x - 1.5, by - 18.0 * s, 3.0, 18.0 * s)
        c.beginPath()
        c.arc(d.x, by - 24.0 * s, 13.0 * s, 0.0, TAU)
        c.arc(d.x + 8.0 * s, by - 18.0 * s, 9.0 * s, 0.0, TAU)
        c.fill()
      } else {
        c.lineWidth = 1.2
        var sw = sin(G.t * 2.0 + d.x * 0.05) * (2.0 + T.wx.storm * 5.0)
        for k in rng(-2.0, 2.0 + 1.0) {
          c.beginPath()
          c.moveTo(d.x + k * 3.0, by + 2.0)
          c.lineTo(d.x + k * 5.0 + sw, by - 9.0 * s)
          c.stroke()
        }
      }
    }
  }
  do {
    var k = floor(x0 / 760.0)
    while (k * 760.0 < x1 + 80.0) {
      defer {
        k += 1.0
      }
      if (hash(k * 3.3 + T.i) < 0.45) {
        continue
      }
      var hx = k * 760.0 + hash(k + T.i) * 300.0
      var hy = -12.0 - ridge(hx, 0.0052, 9.0, 4.0) - 9.0 + 2.0
      var wl = haze(((tw.land == "alpine") ? 68708615734.0 : 68711770700.0), 0.16)
      var rf = haze(((tw.land == "alpine") ? 68717965046.0 : 68708611112.0), 0.16)
      c.fillStyle = wl
      c.fillRect(hx, hy - 11.0, 22.0, 11.0)
      c.fillStyle = rf
      c.beginPath()
      c.moveTo(hx - 3.0, hy - 11.0)
      c.lineTo(hx + 11.0, hy - 19.0)
      c.lineTo(hx + 25.0, hy - 11.0)
      c.fill()
      c.fillStyle = ((SK.night > 0.4) ? 68719460448.0 : haze(68705460248.0, 0.1))
      c.fillRect(hx + 4.0, hy - 8.0, 4.0, 4.0)
      c.fillStyle = haze(68705460248.0, 0.1)
      c.fillRect(hx + 13.0, hy - 8.0, 4.4, 8.0)
      c.fillStyle = wl
      c.fillRect(hx + 17.0, hy - 22.0, 3.0, 6.0)
      c.strokeStyle = haze(68717962460.0, 0.2)
      c.lineWidth = 1.4
      c.globalAlpha = 0.5
      c.beginPath()
      c.moveTo(hx + 18.5, hy - 23.0)
      c.quadraticCurveTo(hx + 22.0 + sin(G.t * 0.8 + k) * 3.0, hy - 31.0, hx + 19.0 + sin(G.t * 0.6 + k) * 5.0, hy - 40.0)
      c.stroke()
      c.globalAlpha = 1.0
      c.strokeStyle = haze(68708615730.0, 0.14)
      c.lineWidth = 1.0
      c.beginPath()
      for q in rng(0.0, 6.0) {
        c.moveTo(hx + 30.0 + q * 7.0, hy)
        c.lineTo(hx + 30.0 + q * 7.0, hy - 7.0)
      }
      c.moveTo(hx + 30.0, hy - 5.4)
      c.lineTo(hx + 65.0, hy - 5.4)
      c.moveTo(hx + 30.0, hy - 2.4)
      c.lineTo(hx + 65.0, hy - 2.4)
      c.stroke()
      c.fillStyle = haze(68709664304.0, 0.14)
      c.fillRect(hx + 38.0, hy - 4.6, 6.0, 3.6)
      c.fillRect(hx + 50.0, hy - 4.2, 5.0, 3.2)
    }
  }
  if ((T.b.church.lvl > 0.0) || (T.b.station.lvl > 0.0)) {
    c.strokeStyle = haze(68706511392.0, 0.12)
    c.fillStyle = c.strokeStyle
    c.lineWidth = 1.0
    var step = 230.0
    var k0 = floor(x0 / step)
    do {
      var k = k0
      while (k * step < x1 + step) {
        var px = k * step
        var py = -12.0 - ridge(px, 0.0052, 9.0, 4.0) - 9.0
        var nx = px + step
        var ny = -12.0 - ridge(nx, 0.0052, 9.0, 4.0) - 9.0
        c.fillRect(px - 1.5, py - 58.0, 3.0, 62.0)
        c.fillRect(px - 10.0, py - 54.0, 20.0, 2.5)
        c.beginPath()
        c.moveTo(px - 9.0, py - 54.0)
        c.quadraticCurveTo((px + nx) / 2.0, (py + ny) / 2.0 - 38.0, nx - 9.0, ny - 54.0)
        c.moveTo(px + 9.0, py - 54.0)
        c.quadraticCurveTo((px + nx) / 2.0, (py + ny) / 2.0 - 36.0, nx + 9.0, ny - 54.0)
        c.stroke()
        k += 1.0
      }
    }
  }
}
var dirtTile: Cv = NOCV
var dirtFor = -1.0
func makeDirt(_ i: Double) {
  var tw = TOWNS[i]
  var c = mkc(1024.0, 260.0)
  var x = c.getContext("2d")
  dirtTile = c
  dirtFor = i
  var g = x.createLinearGradient(0.0, 0.0, 0.0, 260.0)
  g.addColorStop(0.0, shade(tw.dirt, 0.16))
  g.addColorStop(0.16, tw.dirt)
  g.addColorStop(0.6, mixh(tw.dirt, tw.dirt2, 0.6))
  g.addColorStop(1.0, shade(tw.dirt2, -0.25))
  x.fillStyle = g
  x.fillRect(0.0, 0.0, 1024.0, 260.0)
  for k in rng(0.0, 18.0) {
    var px = hash(k * 9.1 + i) * 1024.0
    var py = 20.0 + hash(k * 5.7 + i) * 220.0
    var rx = 70.0 + hash(k * 3.1) * 120.0
    var lt = k % 2.0 == 0.0
    var pg = x.createRadialGradient(0.0, 0.0, 0.0, 0.0, 0.0, rx)
    pg.addColorStop(0.0, (lt ? rgba(shade(tw.dirt, 0.42), 0.2) : rgba(shade(tw.dirt2, -0.5), 0.17)))
    pg.addColorStop(1.0, (lt ? rgba(shade(tw.dirt, 0.42), 0.0) : rgba(shade(tw.dirt2, -0.5), 0.0)))
    for ox in [0.0, -1024.0, 1024.0] {
      x.save()
      x.translate(px + ox, py)
      x.scale(1.0, 0.3)
      x.fillStyle = pg
      x.fillRect(-rx, -rx, rx * 2.0, rx * 2.0)
      x.restore()
    }
  }
  for k in rng(0.0, 2600.0) {
    var px = hash(k * 1.3 + i) * 1024.0
    var py = hash(k * 2.9 + i) * 260.0
    var d = py / 260.0
    x.fillStyle = ((hash(k * 7.7) > 0.5) ? rgba(shade(tw.dirt, 0.3), 0.22) : rgba(shade(tw.dirt2, -0.4), 0.2))
    x.fillRect(px, py, 1.0 + d * 3.0 * hash(k * 3.3), 1.0 + d * 1.5)
  }
  x.strokeStyle = rgba(shade(tw.dirt2, -0.35), 0.28)
  x.lineWidth = 3.0
  for yy in [44.0, 62.0, 96.0, 128.0] {
    x.beginPath()
    do {
      var px = 0.0
      while (px <= 1024.0) {
        x.lineTo(px, yy + sin(px / 1024.0 * TAU * 3.0 + yy) * 3.0 + sin(px / 1024.0 * TAU * 7.0) * 1.5)
        px += 16.0
      }
    }
    x.stroke()
  }
  x.strokeStyle = rgba(shade(tw.dirt, 0.3), 0.2)
  x.lineWidth = 1.0
  for yy in [42.0, 60.0, 94.0, 126.0] {
    x.beginPath()
    do {
      var px = 0.0
      while (px <= 1024.0) {
        x.lineTo(px, yy - 2.0 + sin(px / 1024.0 * TAU * 3.0 + yy) * 3.0 + sin(px / 1024.0 * TAU * 7.0) * 1.5)
        px += 16.0
      }
    }
    x.stroke()
  }
  for k in rng(0.0, 64.0) {
    var row = k % 2.0
    var px = (k * 16.0 + hash(k * 1.9 + i) * 6.0) % 1024.0
    var py = ((row != 0.0) ? 76.0 : 52.0) + sin(px / 1024.0 * TAU * 2.0 + row * 2.0) * 5.0 + hash(k * 4.3) * 3.0
    var r = 2.3 + row * 0.7
    x.strokeStyle = rgba(shade(tw.dirt2, -0.55), 0.34)
    x.lineWidth = 1.3
    x.beginPath()
    x.arc(px, py, r, Double.pi * 0.15, Double.pi * 0.85, true)
    x.stroke()
    x.strokeStyle = rgba(shade(tw.dirt, 0.4), 0.22)
    x.lineWidth = 0.8
    x.beginPath()
    x.arc(px, py + 1.1, r, Double.pi * 0.2, Double.pi * 0.8, true)
    x.stroke()
  }
  x.strokeStyle = rgba(shade(tw.dirt2, -0.5), 0.22)
  x.lineWidth = 0.8
  for k in rng(0.0, 26.0) {
    var px = hash(k * 3.7 + i) * 1000.0
    var py = 16.0 + hash(k * 6.1 + i) * 230.0
    x.beginPath()
    x.moveTo(px, py)
    for q in rng(0.0, 4.0) {
      px += 6.0 + hash(k + q) * 10.0
      py += (hash(k * 2.0 + q) - 0.5) * 7.0
      x.lineTo(px, py)
    }
    x.stroke()
  }
  for k in rng(0.0, 120.0) {
    var px = hash(k * 2.3 + i) * 1010.0
    var py = 14.0 + hash(k * 4.9 + i) * 110.0
    x.fillStyle = rgba(shade(tw.dirt2, -0.45), 0.22)
    x.beginPath()
    x.arc(px, py, 2.2, 0.3, Double.pi - 0.3, true)
    x.arc(px + 0.2, py + 0.4, 1.4, Double.pi - 0.3, 0.3)
    x.fill()
  }
  x.strokeStyle = rgba(((i == 2.0) ? 68711780218.0 : 68714799194.0), 0.55)
  x.lineWidth = 1.0
  for k in rng(0.0, 60.0) {
    var px = hash(k * 7.9 + i) * 1010.0
    var py = 10.0 + hash(k * 3.3 + i) * 240.0
    var d = 0.5 + py / 260.0
    for q in rng(-2.0, 2.0 + 1.0) {
      x.beginPath()
      x.moveTo(px + q, py)
      x.lineTo(px + q * 2.4 * d, py - (4.0 + hash(k + q) * 5.0) * d)
      x.stroke()
    }
  }
  for k in rng(0.0, 70.0) {
    var px = hash(k * 5.1 + i) * 1000.0 + 10.0
    var py = 20.0 + hash(k * 8.7 + i) * 230.0
    var r = 2.0 + hash(k * 2.2) * 5.0 * (py / 260.0 + 0.3)
    x.fillStyle = rgba(68702699520.0, 0.2)
    x.beginPath()
    x.ellipse(px + 1.0, py + r * 0.5, r * 1.2, r * 0.45, 0.0, 0.0, TAU)
    x.fill()
    x.fillStyle = shade(tw.dirt2, hash(k) * 0.3 - 0.1)
    x.beginPath()
    x.ellipse(px, py, r, r * 0.7, 0.0, 0.0, TAU)
    x.fill()
    x.fillStyle = rgba(68719476735.0, 0.18)
    x.beginPath()
    x.ellipse(px - r * 0.25, py - r * 0.25, r * 0.45, r * 0.25, 0.0, 0.0, TAU)
    x.fill()
  }
}
var PUD: [[Double]] = []
func drawGround(_ c: Ctx) {
  if (dirtFor != T.i) {
    makeDirt(T.i)
  }
  setCam(c)
  var hw = V.w / 2.0 / V.s
  var x0 = V.cx - hw - 10.0
  var x1 = V.cx + hw + 10.0
  var tw = TOWNS[T.i]
  var k0 = floor(x0 / 512.0)
  do {
    var k = k0
    while (k * 512.0 < x1) {
      c.drawImage(dirtTile, k * 512.0, -12.0, 513.0, (V.h - V.gy) / V.s + 14.0)
      k += 1.0
    }
  }
  var hz = c.createLinearGradient(0.0, -12.0, 0.0, 6.0)
  hz.addColorStop(0.0, rgba(mixh(SK.bot, tw.dirt, 0.5), 0.85))
  hz.addColorStop(1.0, rgba(tw.dirt, 0.0))
  c.fillStyle = hz
  c.fillRect(x0, -12.0, x1 - x0, 18.0)
  var sc = or(T.wx.snowCover, 0.0)
  if (sc > 0.02) {
    var sg = c.createLinearGradient(0.0, -12.0, 0.0, 90.0)
    sg.addColorStop(0.0, rgba(68718754047.0, 0.9 * sc))
    sg.addColorStop(1.0, rgba(68717373686.0, 0.75 * sc))
    c.fillStyle = sg
    c.fillRect(x0, -12.0, x1 - x0, 200.0)
    c.fillStyle = rgba(tw.dirt2, 0.35 * sc)
    for yy in [8.0, 26.0] {
      c.fillRect(x0, yy, x1 - x0, 5.0)
    }
  }
  if (T.rails > 0.0) {
    var rx0 = DEF.station.x + 90.0
    var rx1 = rx0 + (HALF + 300.0 - rx0) * T.rails
    var a = max(x0, rx0)
    var b = min(x1, rx1)
    if (b > a) {
      var bg = c.createLinearGradient(0.0, -12.0, 0.0, 3.0)
      bg.addColorStop(0.0, 7893096.0)
      bg.addColorStop(0.3, 58409381992.0)
      bg.addColorStop(0.8, 58408329306.0)
      bg.addColorStop(1.0, 6840410.0)
      c.fillStyle = bg
      c.fillRect(a, -12.0, b - a, 15.0)
      do {
        var px = ceil(a / 5.0) * 5.0
        while (px < b) {
          c.fillStyle = ((hash(px) > 0.5) ? 34372895932.0 : 27484368426.0)
          c.fillRect(px + hash(px * 3.0) * 3.0, -11.0 + hash(px * 7.0) * 12.0, 1.3, 1.0)
          px += 5.0
        }
      }
      c.fillStyle = 68708681268.0
      do {
        var px = ceil(a / 14.0) * 14.0
        while (px < b) {
          c.fillRect(px, -9.0, 6.0, 9.0)
          c.fillStyle = 68705461280.0
          c.fillRect(px + 2.4, -9.4, 1.2, 1.2)
          c.fillRect(px + 2.4, -2.6, 1.2, 1.2)
          c.fillStyle = 68708681268.0
          px += 14.0
        }
      }
      if (rx0 > a - 30.0) {
        c.fillStyle = 68708614192.0
        c.fillRect(rx0 - 4.0, -22.0, 4.0, 22.0)
        c.fillRect(rx0 - 10.0, -22.0, 4.0, 22.0)
        c.fillStyle = 68711752736.0
        c.fillRect(rx0 - 13.0, -20.0, 16.0, 6.0)
        c.fillStyle = 68718553298.0
        c.fillRect(rx0 - 9.0, -20.0, 3.0, 6.0)
        c.fillRect(rx0 - 2.0, -20.0, 3.0, 6.0)
      }
      c.fillStyle = 68711911320.0
      c.fillRect(a, -9.5, b - a, 2.0)
      c.fillStyle = 68715924692.0
      c.fillRect(a, -9.5, b - a, 0.7)
      c.fillStyle = 68711911320.0
      c.fillRect(a, -2.5, b - a, 2.4)
      c.fillStyle = 68716780000.0
      c.fillRect(a, -2.5, b - a, 0.8)
    }
  }
  if ((SK.day != 0.0) && (T.wx.storm < 0.4)) {
    for i in rng(0.0, 3.0) {
      var span2 = hw * 2.0 + 900.0
      var cx2 = x0 - 450.0 + (G.t * 16.0 + i * span2 / 3.0 + hash(i) * 300.0) % span2
      var g = c.createRadialGradient(cx2, 0.0, 0.0, cx2, 0.0, 300.0)
      g.addColorStop(0.0, RGBA(10.0, 10.0, 40.0, 0.13 * (1.0 - T.wx.storm * 2.5)))
      g.addColorStop(1.0, 657960.0)
      c.save()
      c.translate(0.0, 44.0)
      c.scale(1.0, 0.3)
      c.fillStyle = g
      c.fillRect(cx2 - 300.0, -300.0, 600.0, 600.0)
      c.restore()
    }
  }
  var wet = T.wx.wet
  if (wet > 0.03) {
    for p in PUD {
      if ((p[0.0] < x0 - 80.0) || (p[0.0] > x1 + 80.0)) {
        continue
      }
      var g = c.createRadialGradient(p[0.0], p[1.0], 0.0, p[0.0], p[1.0], p[2.0])
      g.addColorStop(0.0, rgba(mixh(SK.bot, 68719476735.0, G.flash * 0.6), 0.55 * wet))
      g.addColorStop(0.7, rgba(SK.top, 0.4 * wet))
      g.addColorStop(1.0, rgba(SK.top, 0.0))
      c.save()
      c.translate(p[0.0], p[1.0])
      c.scale(1.0, 0.22)
      c.translate(-p[0.0], -p[1.0])
      c.fillStyle = g
      c.beginPath()
      c.arc(p[0.0], p[1.0], p[2.0], 0.0, TAU)
      c.fill()
      if (T.wx.rain > 0.1) {
        c.strokeStyle = rgba(68719476735.0, 0.35 * T.wx.rain)
        c.lineWidth = 1.2
        for k in rng(0.0, 2.0) {
          var ph = (G.t * 1.6 + hash(p[0.0] + k)) % 1.0
          var rr = ph * p[2.0] * 0.5
          c.globalAlpha = 1.0 - ph
          c.beginPath()
          c.arc(p[0.0] + (hash(p[0.0] * k + floor(G.t * 1.6 + hash(p[0.0] + k))) - 0.5) * p[2.0], p[1.0], rr, 0.0, TAU)
          c.stroke()
        }
        c.globalAlpha = 1.0
      }
      c.restore()
    }
  }
}
func drawForeground(_ c: Ctx) {
  setCam(c, 1.3, V.h - V.gy + 2.0 * V.s)
  var hw = V.w / 2.0 / V.s
  var x0 = V.cx * 1.3 - hw - 60.0
  var x1 = V.cx * 1.3 + hw + 60.0
  var tw = TOWNS[T.i]
  var col = shade(tw.dirt2, -0.62)
  c.fillStyle = col
  c.strokeStyle = col
  for f in LAND.fg {
    if ((f.x < x0) || (f.x > x1)) {
      continue
    }
    var s = f.s
    if (f.v < 0.5) {
      c.lineWidth = 1.8
      var sw = sin(G.t * 2.2 + f.x) * (2.0 + T.wx.storm * 7.0 + T.wx.dust * 6.0)
      for k in rng(-3.0, 3.0 + 1.0) {
        c.beginPath()
        c.moveTo(f.x + k * 4.0, 8.0)
        c.quadraticCurveTo(f.x + k * 5.0, -6.0 * s, f.x + k * 7.0 + sw, -13.0 * s - hash(k + f.x) * 9.0)
        c.stroke()
      }
    } else if (f.v < 0.72) {
      c.beginPath()
      c.ellipse(f.x, 6.0, 24.0 * s, 11.0 * s, 0.0, Double.pi, 0.0)
      c.fill()
    } else if (f.v < 0.86) {
      c.fillRect(f.x - 3.0, -18.0 * s, 5.0, 30.0 * s)
      c.fillRect(f.x + 60.0, -16.0 * s, 5.0, 28.0 * s)
      c.lineWidth = 1.6
      c.beginPath()
      c.moveTo(f.x, -12.0 * s)
      c.lineTo(f.x + 63.0, -11.0 * s)
      c.moveTo(f.x, -3.0 * s)
      c.lineTo(f.x + 63.0, -2.0 * s)
      c.stroke()
    } else if (tw.plant == "saguaro") {
      c.lineWidth = 7.0 * s
      c.lineCap = "round"
      c.beginPath()
      c.moveTo(f.x, 8.0)
      c.lineTo(f.x, -22.0 * s)
      c.moveTo(f.x - 10.0 * s, -4.0 * s)
      c.lineTo(f.x - 10.0 * s, -14.0 * s)
      c.moveTo(f.x - 10.0 * s, -4.0 * s)
      c.lineTo(f.x, -4.0 * s)
      c.stroke()
    } else {
      c.beginPath()
      c.ellipse(f.x, 4.0, 14.0 * s, 9.0 * s, 0.0, Double.pi, 0.0)
      c.fill()
    }
  }
}
var DROPS: [[Double]] = []
func drawWeather(_ c: Ctx) {
  setScr(c)
  var w = T.wx
  do {
    var fk = SK.day * (1.0 - clamp(w.storm + w.dust, 0.0, 1.0))
    if ((((fk > 0.3) && (SK.suny < V.gy)) && (SK.sunx > 0.0)) && (SK.sunx < V.w)) {
      var dx = V.w / 2.0 - SK.sunx
      var dy = V.gy * 0.55 - SK.suny
      c.globalCompositeOperation = "lighter"
      for __e251_177 in [[0.45, 26.0, 0.05], [0.8, 12.0, 0.07], [1.25, 40.0, 0.035], [1.6, 18.0, 0.05]] {
        let u = __e251_177[0]
        let r = __e251_177[1]
        let al = __e251_177[2]
        var fx = SK.sunx + dx * u
        var fy = SK.suny + dy * u
        var g = c.createRadialGradient(fx, fy, 0.0, fx, fy, r * V.s)
        g.addColorStop(0.0, RGBA(255.0, 230.0, 180.0, al * fk))
        g.addColorStop(0.7, RGBA(255.0, 200.0, 150.0, al * fk * 0.6))
        g.addColorStop(1.0, 16763030.0)
        c.fillStyle = g
        c.beginPath()
        c.arc(fx, fy, r * V.s, 0.0, TAU)
        c.fill()
      }
      c.globalCompositeOperation = "source-over"
    }
  }
  if (((SK.night > 0.15) && (SK.night < 0.8)) && !isFinal()) {
    c.strokeStyle = 58402803224.0
    c.lineWidth = 1.2 * V.s
    c.lineJoin = "round"
    for i in rng(0.0, 6.0) {
      var bt = G.t * (0.5 + hash(i) * 0.4) + i * 9.0
      var x = (0.5 + 0.46 * sin(bt * 0.37 + i) + 0.06 * sin(bt * 2.3)) * V.w
      var y = (0.18 + 0.14 * sin(bt * 0.53 + i * 2.0) + 0.04 * sin(bt * 3.1)) * V.gy
      var wg = sin(G.t * 17.0 + i * 2.0) * 3.0 * V.s
      var s2 = (2.6 + hash(i * 3.0) * 1.4) * V.s
      c.beginPath()
      c.moveTo(x - s2 * 2.0, y - wg)
      c.lineTo(x - s2, y + wg * 0.3)
      c.lineTo(x, y - s2 * 0.3)
      c.lineTo(x + s2, y + wg * 0.3)
      c.lineTo(x + s2 * 2.0, y - wg)
      c.stroke()
    }
  }
  if (((SK.night > 0.5) && !isFinal()) && (w.storm < 0.3)) {
    c.globalCompositeOperation = "lighter"
    for i in rng(0.0, 16.0) {
      var bl = max(0.0, sin(G.t * (1.1 + hash(i) * 1.3) + i * 4.0))
      var x = ((hash(i * 4.7) + sin(G.t * 0.21 + i) * 0.03 - V.cx * 0.0006) % 1.0 + 1.0) % 1.0 * V.w
      var y = V.h - (8.0 + hash(i * 2.9) * 52.0 + sin(G.t * 0.8 + i * 3.0) * 5.0) * V.s
      var r = 3.4 * V.s
      if (bl < 0.05) {
        continue
      }
      var g = c.createRadialGradient(x, y, 0.0, x, y, r)
      g.addColorStop(0.0, RGBA(210.0, 255.0, 120.0, 0.8 * bl * SK.night))
      g.addColorStop(1.0, 10544720.0)
      c.fillStyle = g
      c.fillRect(x - r, y - r, r * 2.0, r * 2.0)
    }
    c.globalCompositeOperation = "source-over"
  }
  do {
    var mk2 = SK.day * (1.0 - clamp(w.storm + w.dust, 0.0, 1.0))
    if ((mk2 > 0.3) && !isFinal()) {
      c.fillStyle = 68719473352.0
      for i in rng(0.0, 26.0) {
        var x = ((hash(i * 6.1) + G.t * 0.006 * (1.0 + hash(i * 2.0))) % 1.0 + 1.0) % 1.0 * V.w
        var y = (hash(i * 3.9) * 0.9 + sin(G.t * 0.3 + i) * 0.02) * V.h
        var r = (0.8 + hash(i * 8.3) * 0.9) * V.s
        c.globalAlpha = mk2 * (0.06 + 0.1 * max(0.0, sin(G.t * 0.9 + i * 2.2)))
        c.fillRect(x, y, r, r)
      }
      c.globalAlpha = 1.0
    }
  }
  if isFinal() {
    for i in rng(0.0, 70.0) {
      var sp = 0.05 + hash(i * 1.7) * 0.07
      var y = (hash(i * 3.3) + G.t * sp) % 1.0 * V.h
      var x = ((hash(i * 5.1) + sin(G.t * 0.6 + i) * 0.01 + G.t * 0.008) % 1.0 + 1.0) % 1.0 * V.w
      var r = (1.0 + hash(i * 7.7) * 1.6) * V.s
      c.fillStyle = ((y > V.gy - 6.0 * V.s) ? 65271270575.0 : 61857595391.0)
      c.globalAlpha = 0.35 + hash(i) * 0.5
      c.beginPath()
      c.arc(x, y, r, 0.0, TAU)
      c.fill()
    }
    c.globalAlpha = 1.0
  }
  do {
    var t = T.tod
    var mk = ((t < 0.09) ? 1.0 - t / 0.09 : ((t > 0.97) ? (t - 0.97) / 0.03 : 0.0)) * (1.0 - w.storm) * (1.0 - w.dust)
    if (mk > 0.03) {
      var sp = puffSpr(68718619876.0)
      for i in rng(0.0, 12.0) {
        var fx = ((hash(i * 3.7) + G.t * 0.006 * (1.0 + hash(i)) - V.cx * 0.0004) % 1.3 + 1.3) % 1.3 - 0.15
        var r = (90.0 + hash(i * 5.1) * 110.0) * V.s
        c.globalAlpha = mk * (0.2 + 0.14 * hash(i * 9.0))
        c.drawImage(sp, fx * V.w - r, V.gy - r * 0.34 + hash(i * 2.2) * 26.0 * V.s, r * 2.0, r * 0.62)
      }
      c.globalAlpha = 1.0
    }
  }
  if (w.dust > 0.02) {
    c.fillStyle = rgba(68714859098.0, w.dust * 0.42)
    c.fillRect(0.0, 0.0, V.w, V.h)
    c.strokeStyle = rgba(68717822090.0, 0.22 * w.dust)
    c.lineWidth = 2.0 * V.s
    for i in rng(0.0, 46.0) {
      var y = hash(i * 3.1) * V.h
      var x = ((hash(i * 5.7) + G.t * (0.5 + hash(i) * 0.7)) % 1.3 - 0.15) * V.w
      var l = (50.0 + hash(i * 2.0) * 140.0) * V.s
      c.beginPath()
      c.moveTo(x, y)
      c.quadraticCurveTo(x + l * 0.5, y + sin(G.t * 3.0 + i) * 7.0, x + l, y + sin(G.t * 2.0 + i) * 4.0)
      c.stroke()
    }
  }
  if (w.rain > 0.02) {
    var n = floor(260.0 * w.rain)
    var wind = 0.25 + w.storm * 0.2
    c.strokeStyle = 34373229813.0
    c.lineWidth = 1.1 * V.s
    c.beginPath()
    for i in rng(0.0, n) {
      var d = DROPS[i]
      var y = (d[1.0] + G.t * 2.1 * d[2.0]) % 1.0 * V.h
      var x = ((d[0.0] + y / V.h * wind + G.t * 0.05) % 1.2 - 0.1) * V.w
      var l = 15.0 * V.s * d[2.0]
      c.moveTo(x, y)
      c.lineTo(x + l * wind, y + l)
    }
    c.stroke()
    c.fillStyle = 34374215935.0
    for i in rng(0.0, n / 5.0) {
      var ph = (G.t * 3.0 + hash(i)) % 1.0
      var x = hash(i * 7.3 + floor(G.t * 3.0 + hash(i))) * V.w
      var y = V.gy + hash(i * 3.7) * (V.h - V.gy)
      c.fillRect(x - ph * 4.0 * V.s, y - ph * 3.0 * V.s, 1.5, 1.5)
      c.fillRect(x + ph * 4.0 * V.s, y - ph * 3.0 * V.s, 1.5, 1.5)
    }
  }
  if (w.snow > 0.02) {
    c.fillStyle = 61857595391.0
    var n = floor(240.0 * w.snow)
    for i in rng(0.0, n) {
      var d = DROPS[i]
      var y = (d[1.0] + G.t * 0.16 * d[2.0]) % 1.0 * V.h
      var x = (d[0.0] + sin(G.t * 0.8 + i) * 0.012 + G.t * 0.03 * d[2.0]) % 1.0 * V.w
      var r = (1.0 + d[2.0] * 1.3) * V.s
      c.globalAlpha = 0.45 + 0.5 * hash(i)
      c.beginPath()
      c.arc(x, y, r, 0.0, TAU)
      c.fill()
    }
    c.globalAlpha = 1.0
  }
}
func drawDark(_ c: Ctx) {
  var n = SK.night
  var st = clamp(T.wx.storm * 0.42 + ((T.wx.twister !== NIL) ? 0.42 : 0.0), 0.0, 0.6)
  var fl = G.flash
  var a = clamp((1.0 - (1.0 - n * 0.78) * (1.0 - st)) * (1.0 - fl * 0.9), 0.0, 0.9)
  V.dark = a
  setScr(c)
  if (a > 0.02) {
    LX.setTransform(1.0 / 3.0, 0.0, 0.0, 1.0 / 3.0, 0.0, 0.0)
    LX.globalCompositeOperation = "source-over"
    LX.clearRect(0.0, 0.0, V.w, V.h)
    LX.fillStyle = ((n > 0.3) ? RGBA(6.0, 9.0, 30.0, a) : RGBA(22.0, 24.0, 36.0, a))
    LX.fillRect(0.0, 0.0, V.w, V.h)
    LX.globalCompositeOperation = "destination-out"
    for l in LIGHTS {
      if ((l.x < (-l.r)) || (l.x > V.w + l.r)) {
        continue
      }
      var g = LX.createRadialGradient(l.x, l.y, 0.0, l.x, l.y, l.r)
      g.addColorStop(0.0, RGBA(0.0, 0.0, 0.0, 0.92 * l.lk))
      g.addColorStop(0.45, RGBA(0.0, 0.0, 0.0, 0.5 * l.lk))
      g.addColorStop(1.0, 0.0)
      LX.fillStyle = g
      LX.fillRect(l.x - l.r, l.y - l.r, l.r * 2.0, l.r * 2.0)
    }
    c.globalCompositeOperation = "source-atop"
    c.drawImage(LC, 0.0, 0.0, V.w, V.h)
    c.globalCompositeOperation = "source-over"
  }
}
func drawGlow(_ c: Ctx) {
  var a = or(V.dark, 0.0)
  var fl = G.flash
  setScr(c)
  if (a > 0.02) {
    c.globalCompositeOperation = "lighter"
    for l in LIGHTS {
      if ((l.x < (-l.r)) || (l.x > V.w + l.r)) {
        continue
      }
      var r = l.r * 0.85
      var g = c.createRadialGradient(l.x, l.y, 0.0, l.x, l.y, r)
      g.addColorStop(0.0, rgba(l.lc, 0.26 * l.lk * a))
      g.addColorStop(1.0, rgba(l.lc, 0.0))
      c.fillStyle = g
      c.fillRect(l.x - r, l.y - r, r * 2.0, r * 2.0)
    }
    c.globalCompositeOperation = "source-over"
  }
  if (fl > 0.02) {
    c.fillStyle = RGBA(225.0, 235.0, 255.0, fl * 0.3)
    c.fillRect(0.0, 0.0, V.w, V.h)
  }
}
func __init_03_env() {
  for i in rng(0.0, 170.0) {
    STARS.append([hash(i * 1.7), hash(i * 3.9) * 0.74, 0.5 + hash(i * 9.1) * 1.3, hash(i * 5.3) * TAU])
  }
  for i in rng(0.0, 34.0) {
    PUD.append([-2500.0 + i * 152.0 + hash(i * 2.3) * 90.0, 12.0 + hash(i * 4.4) * 64.0, 26.0 + hash(i * 6.1) * 52.0])
  }
  for i in rng(0.0, 260.0) {
    DROPS.append([rnd01(), rnd01(), 0.7 + rnd01() * 0.6])
  }
}
