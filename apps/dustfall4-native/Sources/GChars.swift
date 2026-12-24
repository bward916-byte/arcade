// Generated from 05-chars.js. Do not edit by hand.
import Foundation

var SKIN: [Double] = [68717424776.0, 68715908966.0, 68713804878.0, 68718479520.0, 68711766588.0]
var SHIRT: [Double] = [68714383930.0, 68706855562.0, 68716972451.0, 68708629066.0, 68711770778.0, 68715907642.0, 68707568210.0, 68713750676.0, 68710709834.0, 68705806954.0]
var PANT: [Double] = [68707564076.0, 68706516818.0, 68708616762.0, 68705724968.0, 68709669444.0]
var HATC: [Double] = [68706576926.0, 68709666872.0, 68715918986.0, 68705461794.0, 68711774822.0, 68707562532.0]
func mkLook(_ sd: Double, _ kind: String) -> Ent {
  func h(_ i: Double) -> Double {
    return hash(sd * 7.13 + i * 3.7)
  }
  return Ent.mk { $0.skin = SKIN[trunc(h(1.0) * 5.0)]; $0.shirt = SHIRT[trunc(h(2.0) * 10.0)]; $0.pant = PANT[trunc(h(3.0) * 5.0)]; $0.hatc = HATC[trunc(h(4.0) * 6.0)]; $0.hat = ((kind == "raider") ? ((h(5.0) > 0.5) ? 1.0 : 2.0) : trunc(h(5.0) * 4.0)); $0.hs = 0.9 + h(6.0) * 0.2; $0.g = 0.85 + h(7.0) * 0.45; $0.fem = (kind != "raider") && (h(8.0) > 0.62); $0.beard = h(9.0) > 0.7; $0.vest = ((h(10.0) > 0.5) ? shade(PANT[trunc(h(11.0) * 5.0)], 0.15) : 0.0); $0.mask = (kind == "raider") && (h(12.0) > 0.3); $0.band = ((kind == "raider") && (h(18.0) > 0.4) ? 1.0 : 0.0); $0.susp = h(13.0) > 0.6; $0.ker = ((h(14.0) > 0.5) ? SHIRT[trunc(h(16.0) * 10.0)] : 0.0); $0.stache = h(15.0) > 0.55; $0.apron = h(17.0) > 0.6; $0.ragged = kind == "drifter" }
}
func drawPerson(_ c: Ctx, _ e: Ent) {
  var L = e.look
  var f = or(e.face, 1.0)
  var ph = or(e.ph, 0.0)
  var mv = ((e.moving != 0.0) ? 1.0 : 0.0)
  var pose = or(e.pose, "")
  var hs = L.hs * or(e.scale, 1.0)
  c.save()
  c.translate(e.x, or(e.z, 0.0))
  if !e.noShadow {
    var k = or(SK.shx, 0.0)
    c.fillStyle = RGBA(0.0, 0.0, 0.0, 0.26 - 0.08 * abs(k))
    c.beginPath()
    c.ellipse(k * 13.0, 0.5 + abs(k) * 1.5, 9.0 * L.g + abs(k) * 13.0, 2.4, 0.0, 0.0, TAU)
    c.fill()
  }
  if (pose == "down") {
    var k = ((e.fall == 0.0) ? 1.0 : sm(e.fall))
    c.rotate(-f * 1.45 * k)
    c.translate(-f * 2.0 * k, -3.0 * k - sin(k * Double.pi) * 5.0)
  }
  c.scale(f * hs, hs)
  var run = ((e.run != 0.0) ? 1.5 : 1.0)
  var sw = sin(ph) * 5.5 * mv * run
  var bob = ((mv != 0.0) ? abs(cos(ph)) * 1.1 : sin(G.t * 1.6 + e.x) * 0.35)
  c.translate(0.0, -bob)
  c.lineCap = "round"
  c.lineJoin = "round"
  var sit = (pose == "sit") || (pose == "ride")
  var hipY = (sit ? -13.0 : -15.0)
  var shY = hipY - 11.0
  var pant = (L.ragged ? shade(L.pant, -0.1) : L.pant)
  if (L.fem && !sit) {
    c.fillStyle = L.shirt
    c.beginPath()
    c.moveTo(-3.2 * L.g, hipY - 1.0)
    c.lineTo(3.2 * L.g, hipY - 1.0)
    c.lineTo(6.0 + abs(sw) * 0.3, -2.0)
    c.lineTo(-6.0 - abs(sw) * 0.3, -2.0)
    c.fill()
    c.fillStyle = shade(L.shirt, -0.25)
    c.fillRect(-6.0 - abs(sw) * 0.3, -4.0, 12.0 + abs(sw) * 0.6, 2.0)
    c.strokeStyle = 68705460248.0
    c.lineWidth = 2.6
    c.beginPath()
    c.moveTo(-1.5 - sw * 0.3, -2.0)
    c.lineTo(-1.5 - sw * 0.3, 0.0)
    c.moveTo(1.5 + sw * 0.3, -2.0)
    c.lineTo(1.5 + sw * 0.3, 0.0)
    c.stroke()
  } else if sit {
    c.strokeStyle = pant
    c.lineWidth = 3.6
    c.beginPath()
    c.moveTo(0.0, hipY)
    c.lineTo(5.0, hipY + 3.0)
    c.lineTo(4.0, hipY + 13.0)
    c.stroke()
    c.strokeStyle = 68705460248.0
    c.lineWidth = 3.2
    c.beginPath()
    c.moveTo(4.0, hipY + 12.0)
    c.lineTo(6.5, hipY + 13.5)
    c.stroke()
  } else {
    for s in [-1.0, 1.0] {
      var fx = s * sw
      var lift = ((mv != 0.0) ? max(0.0, -cos(ph) * s) * 2.6 * run : 0.0)
      var kx = fx * 0.45 + 1.2 * mv
      c.strokeStyle = ((s < 0.0) ? shade(pant, -0.22) : pant)
      c.lineWidth = 3.5
      c.beginPath()
      c.moveTo(s * 0.8, hipY)
      c.lineTo(kx, -7.5 - lift * 0.5)
      c.lineTo(fx, -1.2 - lift)
      c.stroke()
      c.strokeStyle = ((s < 0.0) ? 68705459218.0 : 68706510360.0)
      c.lineWidth = 3.8
      c.beginPath()
      c.moveTo(lerp(kx, fx, 0.5), lerp(-7.5 - lift * 0.5, -1.2 - lift, 0.5))
      c.lineTo(fx, -1.2 - lift)
      c.stroke()
      c.strokeStyle = 68704933390.0
      c.lineWidth = 3.2
      c.beginPath()
      c.moveTo(fx, -1.2 - lift)
      c.lineTo(fx + 2.6, -0.9 - lift)
      c.stroke()
      c.fillStyle = 68704933390.0
      c.fillRect(fx - 1.8, -0.4 - lift, 1.5, 1.2)
    }
  }
  var lean = ((pose == "hammer") ? 0.18 : ((pose == "saw") ? 0.3 : ((e.run != 0.0) ? 0.16 : 0.0)))
  c.save()
  c.translate(0.0, hipY)
  c.rotate(lean)
  c.translate(0.0, -hipY)
  func arm(_ sxx: Double, _ a: Double, _ b: Double, _ col: Double, _ hold: ((Double, Double, Double) -> Void)? = nil) {
    var ex = sxx + sin(a) * 6.5
    var ey = shY + 1.5 + cos(a) * 6.5
    var hx = ex + sin(a + b) * 6.0
    var hy = ey + cos(a + b) * 6.0
    c.strokeStyle = col
    c.lineWidth = 2.8
    c.beginPath()
    c.moveTo(sxx, shY + 1.5)
    c.lineTo(ex, ey)
    c.lineTo(hx, hy)
    c.stroke()
    c.fillStyle = L.skin
    c.beginPath()
    c.arc(hx, hy, 1.5, 0.0, TAU)
    c.fill()
    if (hold != nil) {
      hold?(hx, hy, a + b)
    }
  }
  var aF = -sw * 0.11
  var aB = sw * 0.11
  var bF = 0.25
  var bB = 0.25
  var hold: ((Double, Double, Double) -> Void)? = nil
  func rifle(_ hx: Double, _ hy: Double) {
    c.save()
    c.translate(hx, hy)
    c.rotate(or(e.aim, 0.0))
    c.fillStyle = 68708612642.0
    c.fillRect(-8.0, -1.2, 9.0, 2.8)
    c.fillStyle = 68705726004.0
    c.fillRect(0.0, -1.0, 15.0, 1.6)
    c.restore()
  }
  if (pose == "hammer") {
    var t = (G.t * 3.2 + e.x * 0.1) % 1.0
    var k = ((t < 0.6) ? t / 0.6 : 1.0 - (t - 0.6) / 0.4)
    aF = 2.4 - k * 1.9
    bF = 0.5
    hold = { (hx, hy, a) in
      c.save()
      c.translate(hx, hy)
      c.rotate(-a + 0.2)
      c.fillStyle = 68710718010.0
      c.fillRect(-0.8, -8.0, 1.6, 9.0)
      c.fillStyle = 68707568210.0
      c.fillRect(-3.0, -10.0, 6.0, 3.0)
      c.restore()
    }
  } else if (pose == "saw") {
    var k = sin(G.t * 9.0 + e.x)
    aF = 1.15 + k * 0.34
    bF = 0.55 - k * 0.3
    aB = 0.9
    bB = 0.5
    hold = { (hx, hy, _) in
      c.fillStyle = 68714806468.0
      c.beginPath()
      c.moveTo(hx, hy - 1.0)
      c.lineTo(hx + 11.0, hy + 0.6)
      c.lineTo(hx + 11.0, hy + 2.4)
      c.lineTo(hx, hy + 2.0)
      c.fill()
      c.fillStyle = 68709665328.0
      c.fillRect(hx - 2.4, hy - 1.6, 3.4, 4.0)
    }
  } else if (pose == "carry") {
    aF = 2.75
    bF = 0.5
    hold = { (hx, hy, _) in
      for q in rng(0.0, 2.0) {
        c.fillStyle = ((q != 0.0) ? 68713743180.0 : 68716967804.0)
        c.fillRect(hx - 15.0, hy - 2.4 + q * 1.6, 31.0, 1.6)
      }
    }
  } else if ((pose == "aim") || (pose == "shoot")) {
    aF = 1.45 - or(e.aim, 0.0)
    bF = 0.12
    aB = 1.1 - or(e.aim, 0.0)
    bB = 0.6
    hold = { (a0, a1, _) in rifle(a0, a1) }
  } else if (pose == "cheer") {
    aF = 2.7 + sin(G.t * 9.0 + e.x) * 0.3
    aB = -2.7 + sin(G.t * 9.0 + e.x) * 0.3
    bB = 0.1; bF = bB
  } else if (pose == "bucket") {
    aF = 1.1
    bF = 0.3
    hold = { (hx, hy, _) in
      c.fillStyle = 68711780248.0
      c.fillRect(hx - 2.5, hy, 5.0, 5.0)
    }
  } else if (pose == "torch") {
    aF = 2.2
    bF = 0.3
    hold = { (hx, hy, _) in
      c.strokeStyle = 68708612642.0
      c.lineWidth = 1.5
      c.beginPath()
      c.moveTo(hx, hy)
      c.lineTo(hx + 2.0, hy - 8.0)
      c.stroke()
      var fl = sin(G.t * 20.0 + e.x) * 1.2
      c.fillStyle = 68719446570.0
      c.beginPath()
      c.moveTo(hx - 0.5, hy - 7.0)
      c.quadraticCurveTo(hx + 2.0 + fl, hy - 17.0, hx + 4.5, hy - 7.0)
      c.fill()
      c.fillStyle = 68719468682.0
      c.beginPath()
      c.arc(hx + 2.0, hy - 9.0, 1.6, 0.0, TAU)
      c.fill()
    }
  } else if (pose == "lasso") {
    aF = 2.5
    bF = 0.2
    hold = { (hx, hy, _) in
      c.strokeStyle = 68716904592.0
      c.lineWidth = 1.0
      c.beginPath()
      c.ellipse(hx + 1.0, hy - 7.0, 7.0, 3.0, G.t * 8.0, 0.0, TAU)
      c.stroke()
    }
  } else if (pose == "warm") {
    aF = 1.3
    aB = 1.2
    bB = 0.2; bF = bB
  } else if (pose == "tip") {
    aF = 2.75
    bF = -0.75
  } else if (pose == "sweep") {
    var k = sin(G.t * 4.0 + e.x)
    aF = 0.75 + k * 0.3
    bF = 0.35
    aB = 0.95 + k * 0.3
    bB = 0.3
    hold = { (hx, hy, _) in
      c.strokeStyle = 68712823376.0
      c.lineWidth = 1.1
      c.beginPath()
      c.moveTo(hx - 3.0, hy - 9.0)
      c.lineTo(hx + 5.0 + k * 2.0, -3.0)
      c.stroke()
      c.fillStyle = 68716505686.0
      c.fillRect(hx + 2.4 + k * 2.0, -3.0, 5.4, 2.8)
    }
  } else if (pose == "talk") {
    var k = sin(G.t * 5.0 + e.x)
    aF = 1.0 + k * 0.5
    bF = 0.9 - k * 0.3
    aB = 0.25
  } else if (pose == "ride") {
    aF = 0.9
    bF = 0.6
    aB = 0.8
    bB = 0.7
  }
  if ((((e.tool == "rifle") && !(hold != nil)) && (pose != "down")) && (pose != "ride")) {
    hold = { (hx, hy, _) in
      c.save()
      c.translate(hx, hy)
      c.rotate(-1.2)
      c.fillStyle = 68708612642.0
      c.fillRect(-6.0, -1.2, 8.0, 2.6)
      c.fillStyle = 68705726004.0
      c.fillRect(1.0, -1.0, 13.0, 1.6)
      c.restore()
    }
  }
  arm(-0.5, aB, bB, shade(L.shirt, -0.25))
  var tw = 3.9 * L.g
  c.fillStyle = L.shirt
  c.beginPath()
  c.moveTo(-tw, shY + 2.0)
  c.quadraticCurveTo(-tw - 0.6, shY - 1.0, 0.0, shY - 1.0)
  c.quadraticCurveTo(tw + 0.6, shY - 1.0, tw, shY + 2.0)
  c.lineTo(tw * 0.9, hipY + 1.5)
  c.lineTo(-tw * 0.9, hipY + 1.5)
  c.fill()
  if ((L.vest != 0.0) && !L.fem) {
    c.fillStyle = L.vest
    c.fillRect(-tw, shY + 1.0, tw * 0.75, hipY - shY - 0.5)
    c.fillRect(tw * 0.3, shY + 1.0, tw * 0.7, hipY - shY - 0.5)
  }
  if (L.duster != 0.0) {
    var fl = sin(G.t * 2.4 + e.x) * 1.2 + ((mv != 0.0) ? sin(ph) * 2.0 : 0.0)
    c.fillStyle = L.duster
    c.beginPath()
    c.moveTo(-tw - 0.8, shY + 0.5)
    c.lineTo(-0.9, shY + 0.5)
    c.lineTo(-1.6, hipY + 2.0)
    c.lineTo(-2.4 - fl, -5.0)
    c.lineTo(-tw - 3.4 - fl, -4.4)
    c.fill()
    c.beginPath()
    c.moveTo(1.3, shY + 0.5)
    c.lineTo(tw + 0.8, shY + 0.5)
    c.lineTo(tw + 2.2, -5.0)
    c.lineTo(1.6, hipY + 2.0)
    c.fill()
    c.fillStyle = 5519704063.0
    c.fillRect(-tw - 0.8, shY + 0.5, 1.2, 11.0)
  }
  if L.ragged {
    c.fillStyle = 24045692952.0
    c.fillRect(-tw, shY + 4.0, tw * 0.8, 3.0)
    c.fillRect(0.0, hipY - 3.0, tw, 2.4)
  }
  c.fillStyle = 68705460248.0
  c.fillRect(-tw * 0.9, hipY - 0.4, tw * 1.8, 1.6)
  if !L.fem {
    c.fillStyle = 13740539904.0
    c.fillRect(tw * 0.25, shY, tw * 0.75, hipY - shY)
    if (L.susp && !(L.vest != 0.0)) {
      c.fillStyle = 68706511390.0
      c.fillRect(-tw * 0.55, shY, 1.0, hipY - shY)
      c.fillRect(tw * 0.4, shY, 1.0, hipY - shY)
    }
    c.fillStyle = 37783604746.0
    c.fillRect(0.3, shY + 2.6, 0.8, 0.8)
    c.fillRect(0.3, shY + 5.0, 0.8, 0.8)
    c.fillRect(0.3, shY + 7.4, 0.8, 0.8)
    c.fillStyle = 68716900448.0
    c.fillRect(-0.4, hipY - 0.6, 1.9, 1.9)
  } else {
    c.fillStyle = 10989076480.0
    c.fillRect(tw * 0.3, shY, tw * 0.7, hipY - shY)
    if (L.apron && !sit) {
      c.fillStyle = 63215824608.0
      c.beginPath()
      c.moveTo(-2.2, hipY - 4.0)
      c.lineTo(2.6, hipY - 4.0)
      c.lineTo(4.0, -4.0)
      c.lineTo(-3.4, -4.0)
      c.fill()
      c.fillStyle = 8237613056.0
      c.fillRect(-3.4, -5.0, 7.4, 1.0)
    }
  }
  c.fillStyle = shade(L.shirt, 0.3)
  c.beginPath()
  c.moveTo(-1.4, shY - 0.6)
  c.lineTo(0.6, shY + 2.0)
  c.lineTo(2.4, shY - 0.6)
  c.fill()
  if ((L.ker != 0.0) && !L.fem) {
    c.fillStyle = L.ker
    c.beginPath()
    c.moveTo(-2.6, shY - 0.8)
    c.lineTo(3.2, shY - 0.8)
    c.lineTo(0.6, shY + 3.4)
    c.fill()
  }
  if (L.band != 0.0) {
    c.strokeStyle = 68706510360.0
    c.lineWidth = 1.7
    c.beginPath()
    c.moveTo(-tw, shY + 1.0)
    c.lineTo(tw * 0.9, hipY)
    c.stroke()
    c.fillStyle = 68716900448.0
    for q in rng(0.0, 4.0) {
      c.fillRect(-tw + 1.0 + q * (tw * 1.7 / 4.0), shY + 1.4 + q * ((hipY - shY - 1.0) / 4.0), 0.9, 1.5)
    }
  }
  if ((e.badge != 0.0) || (e.tool == "rifle")) {
    c.fillStyle = 68705459218.0
    c.fillRect(-tw * 0.9, hipY + 0.8, tw * 1.8, 1.3)
    c.beginPath()
    c.moveTo(-2.6, hipY + 1.0)
    c.lineTo(0.4, hipY + 1.0)
    c.lineTo(-0.4, hipY + 6.4)
    c.lineTo(-2.4, hipY + 6.0)
    c.fill()
    c.fillStyle = 68712108184.0
    c.fillRect(-1.8, hipY, 1.3, 1.6)
  }
  if (e.badge != 0.0) {
    c.fillStyle = 68718480474.0
    c.beginPath()
    for q in rng(0.0, 10.0) {
      var a = q * Double.pi / 5.0 - Double.pi / 2.0
      var r = ((q % 2.0 != 0.0) ? 0.9 : 2.0)
      c.lineTo(1.8 + cos(a) * r, shY + 4.4 + sin(a) * r)
    }
    c.fill()
  }
  var hy = shY - 5.2
  c.fillStyle = L.skin
  c.beginPath()
  c.arc(0.4, hy, 4.1, 0.0, TAU)
  c.fill()
  c.fillStyle = 9613344768.0
  c.beginPath()
  c.arc(-0.8, hy + 0.4, 3.6, 0.6, 2.8)
  c.fill()
  c.fillStyle = shade(L.skin, -0.18)
  c.beginPath()
  c.arc(-2.2, hy + 0.3, 1.3, 0.0, TAU)
  c.fill()
  c.fillStyle = L.skin
  c.beginPath()
  c.moveTo(4.0, hy - 0.6)
  c.lineTo(5.5, hy + 1.1)
  c.lineTo(3.9, hy + 1.5)
  c.fill()
  c.fillStyle = 68718751718.0
  c.fillRect(1.7, hy - 1.2, 2.0, 1.6)
  c.fillStyle = 68704539664.0
  c.fillRect(2.6, hy - 1.1, 1.1, 1.4)
  c.fillStyle = 54964787728.0
  c.fillRect(1.5, hy - 2.2, 2.4, 0.7)
  c.fillStyle = 48108155432.0
  c.fillRect(2.6, hy + 2.3, 1.9, 0.6)
  if L.beard {
    c.fillStyle = 68708615734.0
    c.beginPath()
    c.arc(0.9, hy + 1.6, 3.4, 0.0, Double.pi)
    c.fill()
    c.fillRect(-2.6, hy - 0.4, 1.3, 2.4)
  } else if ((L.stache && !L.fem) && !L.mask) {
    c.fillStyle = 68707563046.0
    c.beginPath()
    c.moveTo(2.0, hy + 1.5)
    c.quadraticCurveTo(4.0, hy + 1.2, 5.0, hy + 2.6)
    c.lineTo(2.2, hy + 2.3)
    c.fill()
  }
  if L.mask {
    c.fillStyle = 68711754530.0
    c.beginPath()
    c.moveTo(-3.4, hy + 0.4)
    c.lineTo(4.4, hy + 0.4)
    c.lineTo(3.2, hy + 5.2)
    c.lineTo(-1.0, hy + 4.4)
    c.fill()
  }
  c.save()
  if (pose == "tip") {
    c.translate(1.5, -3.2)
    c.rotate(0.25)
  }
  if L.fem {
    c.fillStyle = 68707561504.0
    c.beginPath()
    c.arc(-0.6, hy - 0.6, 4.4, 2.2, 5.6)
    c.fill()
    c.beginPath()
    c.arc(-4.0, hy + 1.4, 2.2, 0.0, TAU)
    c.fill()
    c.fillStyle = L.hatc
    c.beginPath()
    c.arc(-0.3, hy - 1.0, 4.9, 2.9, 5.9)
    c.lineTo(5.2, hy - 2.2)
    c.fill()
    c.fillStyle = shade(L.hatc, -0.3)
    c.fillRect(-3.6, hy - 3.4, 6.6, 0.9)
    c.strokeStyle = shade(L.hatc, -0.2)
    c.lineWidth = 0.8
    c.beginPath()
    c.moveTo(-2.4, hy + 2.6)
    c.lineTo(-1.4, hy + 5.6)
    c.stroke()
  } else if ((L.hat == 0.0) || (L.hat == 1.0)) {
    c.fillStyle = L.hatc
    c.beginPath()
    c.ellipse(0.4, hy - 3.2, 7.6, 1.7, -0.06, 0.0, TAU)
    c.fill()
    c.beginPath()
    c.moveTo(-3.3, hy - 3.2)
    c.quadraticCurveTo(-3.6, hy - 8.8, 0.4, hy - 8.4)
    c.quadraticCurveTo(4.2, hy - 8.8, 4.0, hy - 3.2)
    c.fill()
    c.fillStyle = shade(L.hatc, -0.4)
    c.fillRect(-3.3, hy - 4.6, 7.3, 1.2)
    c.fillStyle = 9630121983.0
    c.fillRect(-2.4, hy - 8.0, 1.2, 3.0)
    c.fillStyle = 17179869184.0
    c.beginPath()
    c.ellipse(0.4, hy - 2.7, 6.8, 1.0, -0.06, 0.0, Double.pi)
    c.fill()
    c.fillStyle = 13740539904.0
    c.beginPath()
    c.moveTo(-0.6, hy - 8.5)
    c.lineTo(0.4, hy - 7.0)
    c.lineTo(1.6, hy - 8.5)
    c.fill()
  } else if (L.hat == 2.0) {
    c.fillStyle = L.hatc
    c.beginPath()
    c.ellipse(0.4, hy - 3.0, 5.6, 1.4, 0.0, 0.0, TAU)
    c.fill()
    c.beginPath()
    c.arc(0.4, hy - 3.4, 3.7, Double.pi, 0.0)
    c.fill()
  } else {
    c.fillStyle = 68707563046.0
    c.beginPath()
    c.arc(0.1, hy - 0.9, 4.3, 2.6, 6.1)
    c.fill()
  }
  c.restore()
  if ((T.wx.snowCover > 0.3) && (pose != "down")) {
    var k = ((G.t * 0.45 + e.x * 0.13) % 1.0 + 1.0) % 1.0
    if (k < 0.45) {
      c.fillStyle = RGBA(255.0, 255.0, 255.0, 0.4 * (1.0 - k / 0.45))
      c.beginPath()
      c.arc(5.0 + k * 9.0, hy + 1.0 - k * 3.0, 1.2 + k * 5.0, 0.0, TAU)
      c.fill()
    }
  }
  arm(0.8, aF, bF, L.shirt, hold)
  c.restore()
  c.restore()
}
var COATS: [[Double]] = [[68710713898.0, 68704670736.0, 68718553298.0], [68706511394.0, 68704079884.0, 68706511394.0], [68714269274.0, 68717960384.0, 68717960384.0], [68711778952.0, 68707568200.0, 68716910804.0], [68715913322.0, 68708612642.0, 68718553298.0], [68708611104.0, 68705458192.0, 68708611104.0], [68717961424.0, 68715921582.0, 68717961424.0]]
func drawHorse(_ c: Ctx, _ h: Ent) {
  let __t71_8 = COATS[or(h.coat, 0.0)]
  var coat = __t71_8[0]
  var mane = __t71_8[1]
  var sock = __t71_8[2]
  var sp = clamp(or(h.speed, 0.0), 0.0, 1.7)
  var gal = sm((sp - 0.75) / 0.4)
  var trot = sm(sp / 0.5) * (1.0 - gal)
  var ph = or(h.ph, 0.0)
  c.save()
  c.translate(h.x, or(h.z, 0.0))
  do {
    var k = or(SK.shx, 0.0)
    c.fillStyle = RGBA(0.0, 0.0, 0.0, 0.28 - 0.08 * abs(k))
    c.beginPath()
    c.ellipse(k * 26.0, 0.8 + abs(k) * 2.0, 27.0 + abs(k) * 26.0, 3.6 + abs(k), 0.0, 0.0, TAU)
    c.fill()
  }
  c.scale(or(h.face, 1.0), 1.0)
  var sc = or(h.scale, 1.0)
  c.scale(sc, sc)
  var bob = ((sp > 0.02) ? ((gal != 0.0) ? sin(ph * 2.0 + 0.6) * 2.6 : abs(sin(ph)) * 1.3 * trot + sin(ph * 2.0) * 0.5) : sin(G.t * 1.3 + h.x) * 0.3)
  var pitch = gal * sin(ph * 2.0) * 0.07
  c.translate(0.0, -bob - gal * 2.0)
  c.rotate(pitch)
  c.lineCap = "round"
  c.lineJoin = "round"
  func leg(_ hx: Double, _ hy: Double, _ phase: Double, _ front: Bool, _ far: Bool) {
    var p = ph + phase * TAU
    var amp = ((sp < 0.02) ? 0.0 : lerp(0.34, 0.95, gal) + trot * 0.12)
    var a = sin(p) * amp * (front ? 1.0 : 0.9) + (front ? 0.04 : -0.08)
    var lift = max(0.0, cos(p)) * ((sp < 0.02) ? 0.0 : lerp(0.5, 1.25, gal))
    var U = 13.5
    var Lw = 14.0
    var kx = hx + sin(a) * U
    var ky = hy + cos(a) * U
    var a2 = a + (front ? -lift * 1.1 : lift * 0.9) + (front ? 0.0 : 0.18)
    var fx = kx + sin(a2) * Lw
    var fy = ky + cos(a2) * Lw
    var col = (far ? shade(coat, -0.28) : coat)
    c.strokeStyle = col
    c.lineWidth = 5.2
    c.beginPath()
    c.moveTo(hx, hy)
    c.lineTo(kx, ky)
    c.stroke()
    c.lineWidth = 3.4
    c.beginPath()
    c.moveTo(kx, ky)
    c.lineTo(fx, fy)
    c.stroke()
    c.strokeStyle = (far ? shade(sock, -0.3) : sock)
    c.lineWidth = 3.4
    c.beginPath()
    c.moveTo(lerp(kx, fx, 0.6), lerp(ky, fy, 0.6))
    c.lineTo(fx, fy)
    c.stroke()
    c.fillStyle = 68704539664.0
    c.beginPath()
    c.ellipse(fx + 0.8, fy + 0.6, 2.7, 1.9, a2 * (-0.5), 0.0, TAU)
    c.fill()
  }
  var pF = ((gal != 0.0) ? [0.0, 0.09] : [0.0, 0.5])
  var pH = ((gal != 0.0) ? [0.46, 0.56] : ((trot > 0.5) ? [0.5, 0.0] : [0.25, 0.75]))
  leg(15.5, -27.0, pF[1.0], true, true)
  leg(-14.0, -27.5, pH[1.0], false, true)
  var tf = sp * 14.0 + sin(G.t * 3.0 + h.x) * 2.0
  c.strokeStyle = mane
  c.lineWidth = 4.6
  c.beginPath()
  c.moveTo(-21.0, -36.0)
  c.quadraticCurveTo(-30.0 - tf, -36.0 + gal * (-3.0), -31.0 - tf * 1.2, -22.0 + sp * 8.0 + sin(ph * 2.0) * 2.0)
  c.stroke()
  c.lineWidth = 2.6
  c.beginPath()
  c.moveTo(-21.0, -35.0)
  c.quadraticCurveTo(-27.0 - tf, -30.0, -28.0 - tf * 1.1, -17.0 + sp * 9.0)
  c.stroke()
  c.fillStyle = coat
  c.beginPath()
  c.moveTo(-21.0, -38.0)
  c.quadraticCurveTo(-25.0, -33.0, -21.0, -25.0)
  c.quadraticCurveTo(-10.0, -20.5, 2.0, -21.5)
  c.quadraticCurveTo(14.0, -21.0, 20.0, -26.0)
  c.quadraticCurveTo(24.0, -32.0, 20.0, -39.0)
  c.quadraticCurveTo(6.0, -42.5, -6.0, -40.5)
  c.quadraticCurveTo(-15.0, -42.0, -21.0, -38.0)
  c.fill()
  c.fillStyle = 10989076480.0
  c.beginPath()
  c.moveTo(-21.0, -27.0)
  c.quadraticCurveTo(-10.0, -20.5, 2.0, -21.5)
  c.quadraticCurveTo(14.0, -21.0, 20.0, -26.0)
  c.quadraticCurveTo(8.0, -25.0, -4.0, -25.5)
  c.quadraticCurveTo(-14.0, -25.0, -21.0, -27.0)
  c.fill()
  c.fillStyle = 6895435775.0
  c.beginPath()
  c.ellipse(-12.0, -37.0, 8.0, 3.0, -0.1, 0.0, TAU)
  c.ellipse(13.0, -37.0, 6.0, 3.0, 0.2, 0.0, TAU)
  c.fill()
  c.strokeStyle = 10989076480.0
  c.lineWidth = 1.1
  c.beginPath()
  c.arc(-13.0, -30.0, 8.0, -2.2, -0.5)
  c.moveTo(14.0, -38.0)
  c.quadraticCurveTo(9.0, -32.0, 13.0, -25.0)
  c.moveTo(18.0, -36.0)
  c.quadraticCurveTo(21.0, -31.0, 19.0, -27.0)
  c.stroke()
  c.fillStyle = 4831838207.0
  c.beginPath()
  c.ellipse(1.0, -36.0, 9.0, 2.4, 0.0, 0.0, TAU)
  c.fill()
  var nod = ((sp > 0.02) ? sin(ph * 2.0 + 1.0) * (1.5 + gal * 2.4) : ((h.graze != 0.0) ? 12.0 : sin(G.t * 0.8 + h.x) * 0.6 - pow(max(0.0, sin(G.t * 0.45 + h.x * 0.7)), 14.0) * 5.0))
  var hx = 31.0 + gal * 4.0
  var hy = -52.0 + nod + gal * 5.0 + ((h.graze != 0.0) ? 22.0 : 0.0)
  c.fillStyle = coat
  c.beginPath()
  c.moveTo(13.0, -40.0)
  c.quadraticCurveTo(20.0, -48.0, hx - 6.0, hy - 3.0)
  c.lineTo(hx + 1.0, hy + 4.0)
  c.quadraticCurveTo(24.0, -34.0, 21.0, -28.0)
  c.fill()
  c.save()
  c.translate(hx - 3.0, hy)
  c.rotate(0.62 + ((h.graze != 0.0) ? 0.5 : 0.0) + gal * 0.12)
  c.fillStyle = coat
  c.beginPath()
  c.moveTo(-4.0, -4.5)
  c.lineTo(9.0, -3.4)
  c.quadraticCurveTo(15.0, -2.5, 15.0, 1.2)
  c.quadraticCurveTo(14.0, 3.6, 9.0, 3.8)
  c.lineTo(-3.0, 5.5)
  c.quadraticCurveTo(-6.0, 0.0, -4.0, -4.5)
  c.fill()
  c.fillStyle = shade(coat, -0.35)
  c.beginPath()
  c.ellipse(13.2, 1.0, 2.3, 2.6, 0.0, 0.0, TAU)
  c.fill()
  c.fillStyle = 68703882248.0
  c.beginPath()
  c.arc(3.4, -1.4, 1.15, 0.0, TAU)
  c.fill()
  c.fillStyle = 51539607551.0
  c.fillRect(3.5, -2.0, 0.6, 0.6)
  c.fillStyle = 68703882248.0
  c.beginPath()
  c.ellipse(13.4, 0.4, 0.8, 1.1, 0.0, 0.0, TAU)
  c.fill()
  c.strokeStyle = 20619198464.0
  c.lineWidth = 0.7
  c.beginPath()
  c.moveTo(10.4, 2.4)
  c.lineTo(14.2, 2.6)
  c.stroke()
  c.strokeStyle = mane
  c.lineWidth = 1.6
  c.beginPath()
  c.moveTo(-2.0, -5.0)
  c.quadraticCurveTo(2.0, -5.4, 4.4, -3.4)
  c.stroke()
  if (sock != coat) {
    c.fillStyle = sock
    c.beginPath()
    c.moveTo(1.0, -3.8)
    c.lineTo(10.0, -3.0)
    c.lineTo(11.0, -1.4)
    c.lineTo(2.0, -2.2)
    c.fill()
  }
  c.fillStyle = coat
  c.beginPath()
  c.moveTo(-3.4, -4.0)
  c.lineTo(-5.2, -9.4)
  c.lineTo(-0.6, -5.0)
  c.fill()
  if (h.saddle != 0.0) {
    c.strokeStyle = 68705459220.0
    c.lineWidth = 1.0
    c.beginPath()
    c.moveTo(-3.0, 3.0)
    c.lineTo(9.0, -3.2)
    c.moveTo(8.0, -3.4)
    c.lineTo(9.0, 3.6)
    c.moveTo(-2.0, -4.4)
    c.lineTo(-1.0, 4.6)
    c.moveTo(-2.0, -4.2)
    c.lineTo(8.4, -3.4)
    c.stroke()
    c.fillStyle = 68715859156.0
    c.beginPath()
    c.arc(9.2, 3.0, 1.1, 0.0, TAU)
    c.fill()
    c.fillStyle = 68716900448.0
    c.fillRect(-2.6, -1.6, 1.4, 1.4)
  }
  c.restore()
  c.strokeStyle = mane
  c.lineWidth = 3.2
  c.beginPath()
  c.moveTo(13.0, -41.0)
  c.quadraticCurveTo(19.0, -50.0 - sp * 2.0, hx - 7.0, hy - 5.0)
  c.stroke()
  c.lineWidth = 1.6
  for i in rng(0.0, 5.0) {
    var k = i / 5.0
    var mx = lerp(14.0, hx - 8.0, k)
    var my = lerp(-42.0, hy - 5.0, k) - 3.0 * sin(k * 3.0)
    c.beginPath()
    c.moveTo(mx, my)
    c.lineTo(mx - 3.0 - sp * 4.0, my + 4.0 + sin(G.t * 6.0 + i) * sp * 1.5)
    c.stroke()
  }
  if (h.saddle != 0.0) {
    c.fillStyle = 68711754530.0
    c.beginPath()
    c.moveTo(-10.0, -41.5)
    c.lineTo(9.0, -42.0)
    c.lineTo(10.0, -31.0)
    c.lineTo(-11.0, -30.5)
    c.fill()
    c.fillStyle = 68717953882.0
    c.fillRect(-11.0, -31.6, 21.5, 1.2)
    c.fillStyle = 68707560474.0
    c.beginPath()
    c.moveTo(-8.0, -43.0)
    c.quadraticCurveTo(-9.0, -47.0, -5.0, -46.0)
    c.lineTo(5.0, -45.0)
    c.quadraticCurveTo(8.0, -47.0, 8.0, -42.5)
    c.lineTo(5.0, -36.0)
    c.lineTo(-6.0, -36.0)
    c.fill()
    c.strokeStyle = 68705459220.0
    c.lineWidth = 1.0
    c.beginPath()
    c.moveTo(6.0, -44.0)
    c.quadraticCurveTo(18.0, -42.0, hx - 2.0, hy + 3.5)
    c.stroke()
    c.fillStyle = 68718553298.0
    c.fillRect(-10.6, -39.0, 20.0, 0.9)
    c.fillRect(-10.8, -34.4, 20.6, 0.9)
    c.fillStyle = 68706063754.0
    c.fillRect(-10.7, -36.8, 20.4, 1.0)
    c.fillStyle = 68706509334.0
    c.beginPath()
    c.moveTo(4.4, -45.0)
    c.lineTo(5.4, -49.4)
    c.lineTo(7.4, -49.0)
    c.lineTo(7.4, -44.0)
    c.fill()
    c.fillStyle = 68708611104.0
    c.beginPath()
    c.moveTo(-8.4, -43.4)
    c.quadraticCurveTo(-10.4, -48.4, -6.6, -47.0)
    c.lineTo(-5.0, -44.0)
    c.fill()
    c.fillStyle = 68708612642.0
    c.beginPath()
    c.roundRect(-17.4, -37.0, 8.0, 9.0, 2.0)
    c.fill()
    c.fillStyle = 68706509334.0
    c.fillRect(-17.4, -34.4, 8.0, 1.1)
    c.fillStyle = 68715847744.0
    c.fillRect(-14.0, -33.6, 1.4, 1.8)
    c.fillStyle = 68711774810.0
    c.beginPath()
    c.ellipse(-13.4, -41.0, 4.4, 2.6, 0.0, 0.0, TAU)
    c.fill()
    c.fillStyle = 68714771500.0
    c.fillRect(-15.4, -43.4, 1.0, 4.8)
    c.fillRect(-12.4, -43.4, 1.0, 4.8)
    c.strokeStyle = 68705459220.0
    c.lineWidth = 1.3
    c.beginPath()
    c.moveTo(13.0, -33.0)
    c.quadraticCurveTo(19.0, -29.0, 22.0, -30.0)
    c.stroke()
    c.lineWidth = 1.0
    c.beginPath()
    c.moveTo(-2.0, -30.4)
    c.quadraticCurveTo(0.0, -23.6, 3.0, -22.4)
    c.stroke()
  }
  if (T.wx.snowCover > 0.3) {
    var k = ((G.t * 0.6 + h.x * 0.07) % 1.0 + 1.0) % 1.0
    if (k < 0.5) {
      c.fillStyle = RGBA(255.0, 255.0, 255.0, 0.45 * (1.0 - k / 0.5))
      c.beginPath()
      c.arc(hx + 13.0 + k * 12.0, hy + 5.0 - k * 3.0, 1.6 + k * 7.0, 0.0, TAU)
      c.fill()
    }
  }
  if (h.rider != nil) {
    h.rider?(c, sp, gal)
  }
  leg(-11.0, -27.5, pH[0.0], false, false)
  leg(17.5, -27.0, pF[0.0], true, false)
  if (h.saddle != 0.0) {
    c.strokeStyle = 68706511390.0
    c.lineWidth = 1.0
    c.beginPath()
    c.moveTo(0.0, -36.0)
    c.lineTo(1.0, -27.0)
    c.stroke()
  }
  c.restore()
}
func riderOn(_ L: Ent, _ o: Ent) -> ((Ctx, Double, Double) -> Void)? {
  return { (c, sp, gal) in
    var lean = gal * 0.22 + sp * 0.04
    c.save()
    c.translate(-1.0, -45.0)
    c.rotate(lean)
    if (o.duster != 0.0) {
      var fl = sp * 9.0
      var w = sin(G.t * 11.0) * sp * 2.2
      c.fillStyle = o.duster
      c.beginPath()
      c.moveTo(-3.5, -15.0)
      c.lineTo(3.0, -15.0)
      c.lineTo(3.4, 2.0)
      c.quadraticCurveTo(-4.0, 6.0 + w, -9.0 - fl, 4.0 + w * 1.6)
      c.quadraticCurveTo(-7.0 - fl * 0.5, -4.0, -3.5, -15.0)
      c.fill()
    }
    c.strokeStyle = L.pant
    c.lineWidth = 4.2
    c.lineCap = "round"
    c.beginPath()
    c.moveTo(0.0, 0.0)
    c.lineTo(6.0, 4.5)
    c.lineTo(4.0, 15.0)
    c.stroke()
    c.strokeStyle = 68705459220.0
    c.lineWidth = 3.6
    c.beginPath()
    c.moveTo(4.0, 14.0)
    c.lineTo(4.4, 17.5)
    c.lineTo(8.0, 18.0)
    c.stroke()
    c.fillStyle = L.shirt
    c.beginPath()
    c.moveTo(-4.0, -15.5)
    c.quadraticCurveTo(0.0, -17.5, 4.2, -15.5)
    c.lineTo(3.6, 1.0)
    c.lineTo(-3.6, 1.0)
    c.fill()
    if (L.vest != 0.0) {
      c.fillStyle = L.vest
      c.fillRect(-4.0, -15.0, 3.4, 15.6)
      c.fillRect(1.4, -15.0, 2.6, 15.6)
    }
    c.fillStyle = 12364808192.0
    c.fillRect(1.4, -15.0, 2.6, 15.6)
    c.fillStyle = 34361052682.0
    for q in rng(0.0, 4.0) {
      c.fillRect(0.5, -13.0 + q * 3.0, 0.8, 0.8)
    }
    c.fillStyle = 68705459218.0
    c.fillRect(-3.8, -0.8, 7.6, 1.8)
    c.fillStyle = 68716900448.0
    c.fillRect(0.2, -1.0, 2.0, 2.2)
    c.fillStyle = 68705459218.0
    c.beginPath()
    c.moveTo(-3.0, 0.6)
    c.lineTo(0.4, 0.8)
    c.lineTo(-0.4, 6.6)
    c.lineTo(-2.8, 6.0)
    c.fill()
    c.fillStyle = 68717961424.0
    c.fillRect(-2.2, -0.6, 1.5, 1.9)
    c.fillStyle = 68714806468.0
    c.beginPath()
    c.arc(3.4, 17.4, 1.2, 0.0, TAU)
    c.fill()
    if (o.badge != 0.0) {
      c.fillStyle = 68718480474.0
      c.beginPath()
      c.arc(2.0, -10.5, 1.6, 0.0, TAU)
      c.fill()
    }
    var hy = -21.5
    c.fillStyle = L.skin
    c.beginPath()
    c.arc(0.6, hy, 4.3, 0.0, TAU)
    c.fill()
    c.fillStyle = shade(L.skin, -0.18)
    c.beginPath()
    c.arc(-2.2, hy + 0.4, 1.3, 0.0, TAU)
    c.fill()
    c.fillStyle = L.skin
    c.beginPath()
    c.moveTo(4.4, hy - 0.6)
    c.lineTo(6.0, hy + 1.2)
    c.lineTo(4.2, hy + 1.6)
    c.fill()
    c.fillStyle = 68718751718.0
    c.fillRect(2.0, hy - 1.2, 2.1, 1.6)
    c.fillStyle = 68704539664.0
    c.fillRect(3.0, hy - 1.1, 1.1, 1.4)
    c.fillStyle = 54964787728.0
    c.fillRect(1.8, hy - 2.3, 2.6, 0.7)
    if !L.mask {
      c.fillStyle = 68707563046.0
      c.beginPath()
      c.moveTo(2.2, hy + 1.6)
      c.quadraticCurveTo(4.4, hy + 1.2, 5.6, hy + 2.8)
      c.lineTo(2.4, hy + 2.5)
      c.fill()
      c.fillRect(-2.4, hy - 1.0, 1.2, 2.6)
    }
    if L.mask {
      c.fillStyle = 68711754530.0
      c.beginPath()
      c.moveTo(-3.4, hy + 0.4)
      c.lineTo(4.8, hy + 0.4)
      c.lineTo(3.4, hy + 5.4)
      c.lineTo(-1.0, hy + 4.6)
      c.fill()
    } else if (o.scarf != 0.0) {
      c.fillStyle = o.scarf
      c.beginPath()
      c.moveTo(-3.6, hy + 3.2)
      c.lineTo(4.0, hy + 3.6)
      c.lineTo(1.0, hy + 7.0)
      c.fill()
      c.beginPath()
      c.moveTo(-3.0, hy + 4.0)
      c.lineTo(-9.0 - sp * 5.0, hy + 5.0 + sin(G.t * 12.0) * sp * 2.0)
      c.lineTo(-3.0, hy + 6.0)
      c.fill()
    }
    c.fillStyle = L.hatc
    c.beginPath()
    c.ellipse(0.5, hy - 3.2, 8.6, 1.9, -0.08, 0.0, TAU)
    c.fill()
    c.beginPath()
    c.moveTo(-3.6, hy - 3.2)
    c.quadraticCurveTo(-4.0, hy - 9.6, 0.4, hy - 9.0)
    c.quadraticCurveTo(4.8, hy - 9.6, 4.4, hy - 3.2)
    c.fill()
    c.fillStyle = or(o.band, shade(L.hatc, -0.4))
    c.fillRect(-3.6, hy - 4.8, 8.0, 1.4)
    var t = or(o.arm, 0.0)
    var aim = o.aim
    var a = 0.9
    var b = 0.7
    if o.aimOn {
      a = Double.pi / 2.0 - aim * 1.0 - lean
      b = 0.05
    } else if (t > 0.0) {
      var k = 1.0 - t
      a = ((k < 0.35) ? lerp(0.9, -2.4, k / 0.35) : lerp(-2.4, 1.5, (k - 0.35) / 0.65))
      b = 0.25
    }
    var sX = 0.8
    var sY = -13.5
    var ex = sX + sin(a) * 7.0
    var ey = sY + cos(a) * 7.0
    var hx = ex + sin(a + b) * 6.6
    var hy2 = ey + cos(a + b) * 6.6
    c.strokeStyle = or(o.duster, L.shirt)
    c.lineWidth = 3.1
    c.beginPath()
    c.moveTo(sX, sY)
    c.lineTo(ex, ey)
    c.lineTo(hx, hy2)
    c.stroke()
    c.fillStyle = L.skin
    c.beginPath()
    c.arc(hx, hy2, 1.7, 0.0, TAU)
    c.fill()
    if o.aimOn {
      c.save()
      c.translate(hx, hy2)
      c.rotate(-aim - lean)
      c.fillStyle = 68705726004.0
      if (o.long != 0.0) {
        c.fillRect(-6.0, -1.2, 20.0, 2.0)
        c.fillStyle = 68708612642.0
        c.fillRect(-9.0, -1.0, 7.0, 3.0)
      } else {
        c.fillRect(0.0, -1.6, 9.0, 2.2)
        c.fillStyle = 68708612642.0
        c.fillRect(-1.0, -0.4, 3.0, 4.0)
      }
      c.restore()
      o.muzP = [hx + cos(aim + lean) * 10.0, hy2 - sin(aim + lean) * 10.0 - 45.0]
    }
    c.restore()
  }
}
func drawCow(_ c: Ctx, _ e: Ent) {
  var f = or(e.face, 1.0)
  var ph = or(e.ph, 0.0)
  var mv = ((e.moving != 0.0) ? 1.0 : 0.0)
  var col = [68711762474.0, 68716906928.0, 68706511394.0, 68714262586.0][e.v % 4.0]
  var sp = [68718553298.0, 68711762474.0, 68718553298.0, 68718553298.0][e.v % 4.0]
  c.save()
  c.translate(e.x, or(e.z, 0.0))
  if (e.rot != 0.0) {
    c.rotate(e.rot)
  }
  c.fillStyle = 17179869184.0
  if !(e.air != 0.0) {
    c.beginPath()
    c.ellipse(0.0, 0.6, 19.0, 3.0, 0.0, 0.0, TAU)
    c.fill()
  }
  c.scale(f * or(e.scale, 1.0), or(e.scale, 1.0))
  c.lineCap = "round"
  for __e126_2 in [[11.0, 0.5, 1.0], [-10.0, 0.0, 1.0], [-13.0, 0.5, 0.0], [13.0, 0.0, 0.0]] {
    let lx = __e126_2[0]
    let phs = __e126_2[1]
    let far = __e126_2[2]
    var a = sin(ph + phs * TAU) * 0.45 * mv
    c.strokeStyle = ((far != 0.0) ? shade(col, -0.3) : col)
    c.lineWidth = 3.6
    c.beginPath()
    c.moveTo(lx, -13.0)
    c.lineTo(lx + sin(a) * 12.0, -13.0 + cos(a) * 12.5)
    c.stroke()
    c.strokeStyle = 68704539664.0
    c.lineWidth = 3.2
    c.beginPath()
    c.moveTo(lx + sin(a) * 10.6, -13.0 + cos(a) * 11.0)
    c.lineTo(lx + sin(a) * 12.0, -13.0 + cos(a) * 12.5)
    c.stroke()
  }
  c.fillStyle = col
  c.beginPath()
  c.moveTo(-18.0, -25.0)
  c.quadraticCurveTo(-21.0, -18.0, -17.0, -12.0)
  c.lineTo(15.0, -11.0)
  c.quadraticCurveTo(20.0, -16.0, 18.0, -25.0)
  c.quadraticCurveTo(0.0, -28.5, -18.0, -25.0)
  c.fill()
  c.fillStyle = sp
  c.beginPath()
  c.ellipse(-4.0, -20.0, 6.0, 4.0, 0.3, 0.0, TAU)
  c.ellipse(9.0, -15.0, 4.0, 2.6, 0.0, 0.0, TAU)
  c.fill()
  var hd = ((e.graze != 0.0) ? 9.0 : 0.0)
  c.fillStyle = col
  c.beginPath()
  c.moveTo(15.0, -25.0)
  c.lineTo(26.0, -24.0 + hd)
  c.lineTo(28.0, -17.0 + hd)
  c.lineTo(22.0, -15.0 + hd)
  c.lineTo(15.0, -17.0)
  c.fill()
  c.fillStyle = 68717953192.0
  c.fillRect(25.0, -19.5 + hd, 3.4, 3.4)
  c.fillStyle = 68703882248.0
  c.fillRect(22.0, -22.5 + hd, 1.2, 1.4)
  c.strokeStyle = 68718421712.0
  c.lineWidth = 1.8
  c.beginPath()
  c.moveTo(19.0, -25.0 + hd)
  c.quadraticCurveTo(10.0, -31.0 + hd, 7.0, -36.0 + hd)
  c.moveTo(22.0, -25.0 + hd)
  c.quadraticCurveTo(31.0, -30.0 + hd, 35.0, -35.0 + hd)
  c.stroke()
  c.strokeStyle = shade(col, -0.2)
  c.lineWidth = 1.6
  c.beginPath()
  c.moveTo(-18.0, -23.0)
  c.quadraticCurveTo(-23.0, -18.0, -21.0 + sin(G.t * 3.0 + e.x) * 2.0, -10.0)
  c.stroke()
  c.fillStyle = 68705459220.0
  c.beginPath()
  c.ellipse(-21.0 + sin(G.t * 3.0 + e.x) * 2.0, -8.6, 1.5, 2.4, 0.0, 0.0, TAU)
  c.fill()
  c.fillStyle = 10989076480.0
  c.beginPath()
  c.moveTo(-17.0, -13.5)
  c.lineTo(15.0, -12.4)
  c.quadraticCurveTo(0.0, -15.4, -17.0, -15.0)
  c.fill()
  c.fillStyle = 6895435775.0
  c.beginPath()
  c.ellipse(-2.0, -24.6, 12.0, 1.8, 0.0, 0.0, TAU)
  c.fill()
  c.fillStyle = shade(col, -0.25)
  c.beginPath()
  c.ellipse(16.4, -25.4 + hd, 2.6, 1.5, -0.5, 0.0, TAU)
  c.fill()
  c.fillStyle = 48117055487.0
  c.fillRect(22.2, -22.5 + hd, 0.5, 0.5)
  c.strokeStyle = 37786230288.0
  c.lineWidth = 0.8
  c.beginPath()
  c.arc(-11.0, -18.4, 2.2, 0.0, TAU)
  c.moveTo(-12.4, -18.4)
  c.lineTo(-9.6, -18.4)
  c.stroke()
  c.fillStyle = 68717951144.0
  if (e.v % 2.0 == 0.0) {
    c.beginPath()
    c.ellipse(-6.0, -11.6, 3.0, 1.6, 0.0, 0.0, Double.pi)
    c.fill()
  }
  c.restore()
}
var CARLEN: NumMap = NumMap.of([("loco", 150.0), ("tender", 70.0), ("pass", 126.0), ("cattle", 118.0), ("gat", 112.0), ("caboose", 86.0)])
func drawTrain(_ c: Ctx, _ tr: Ent) {
  var n = SK.night
  var roll = -tr.x / 15.0
  c.save()
  c.translate(tr.x, -10.0)
  var x = 0.0
  func wheel(_ wx: Double, _ r: Double, _ col: Double, _ drive: Double = 0.0) {
    c.fillStyle = 68704410142.0
    c.beginPath()
    c.arc(wx, -r, r, 0.0, TAU)
    c.fill()
    c.fillStyle = col
    c.beginPath()
    c.arc(wx, -r, r - 1.6, 0.0, TAU)
    c.fill()
    c.strokeStyle = 68704410142.0
    c.lineWidth = 1.3
    c.beginPath()
    var a0 = -tr.x / r
    for i in rng(0.0, ((drive != 0.0) ? 8.0 : 5.0)) {
      var a = a0 + i * TAU / ((drive != 0.0) ? 8.0 : 5.0)
      c.moveTo(wx, -r)
      c.lineTo(wx + cos(a) * (r - 1.6), -r + sin(a) * (r - 1.6))
    }
    c.stroke()
    c.fillStyle = 68704410142.0
    c.beginPath()
    c.arc(wx, -r, r * 0.22, 0.0, TAU)
    c.fill()
  }
  for car in tr.cars {
    var L = CARLEN[car]
    if (car == "loco") {
      c.fillStyle = 20619198464.0
      c.fillRect(x, -3.0, L, 5.0)
      c.fillStyle = 68709654042.0
      c.beginPath()
      c.moveTo(x - 12.0, -1.0)
      c.lineTo(x + 8.0, -22.0)
      c.lineTo(x + 16.0, -22.0)
      c.lineTo(x + 16.0, -1.0)
      c.fill()
      c.strokeStyle = 68705456144.0
      c.lineWidth = 1.2
      c.beginPath()
      for i in rng(0.0, 5.0) {
        c.moveTo(x + 8.0 + i * 1.6, -22.0)
        c.lineTo(x - 12.0 + i * 6.0, -1.0)
      }
      c.stroke()
      var g = c.createLinearGradient(0.0, -56.0, 0.0, -24.0)
      g.addColorStop(0.0, 68707568726.0)
      g.addColorStop(0.3, 68705068332.0)
      g.addColorStop(1.0, 68703620626.0)
      c.fillStyle = g
      c.fillRect(x + 14.0, -56.0, 92.0, 32.0)
      c.fillStyle = 68704146970.0
      c.fillRect(x + 8.0, -54.0, 8.0, 28.0)
      c.fillStyle = 68715914314.0
      for bxx in [34.0, 58.0, 82.0] {
        c.fillRect(x + bxx, -56.0, 2.2, 32.0)
      }
      c.fillStyle = 15133048831.0
      do {
        var px = x + 18.0
        while (px < x + 104.0) {
          c.fillRect(px, -54.6, 0.9, 0.9)
          c.fillRect(px, -26.6, 0.9, 0.9)
          px += 4.4
        }
      }
      c.strokeStyle = 68714806468.0
      c.lineWidth = 0.9
      c.beginPath()
      c.moveTo(x + 16.0, -46.0)
      c.lineTo(x + 103.0, -46.0)
      c.stroke()
      c.fillStyle = 68714806468.0
      for px in [x + 20.0, x + 48.0, x + 76.0, x + 100.0] {
        c.fillRect(px - 0.5, -46.0, 1.0, 3.0)
      }
      c.fillStyle = 68715914314.0
      c.beginPath()
      c.arc(x + 10.4, -40.0, 4.4, 0.0, TAU)
      c.fill()
      c.fillStyle = 68704146970.0
      c.beginPath()
      c.arc(x + 10.4, -40.0, 3.3, 0.0, TAU)
      c.fill()
      c.fillStyle = 68715914314.0
      c.font = "5px " + FONT
      c.textAlign = "center"
      c.textBaseline = "middle"
      c.fillText("4", x + 10.4, -39.6)
      c.fillStyle = 68706121022.0
      c.fillRect(x + 16.0, -23.0, 128.0, 2.0)
      c.fillStyle = 68705462832.0
      for px in [x + 106.0, x + 142.0] {
        c.fillRect(px, -18.0, 5.0, 1.4)
        c.fillRect(px, -13.0, 5.0, 1.4)
        c.fillRect(px, -18.0, 1.2, 10.0)
        c.fillRect(px + 3.8, -18.0, 1.2, 10.0)
      }
      c.fillStyle = 68704410142.0
      c.fillRect(x + 22.0, -78.0, 9.0, 22.0)
      c.beginPath()
      c.moveTo(x + 18.0, -78.0)
      c.lineTo(x + 13.0, -94.0)
      c.lineTo(x + 40.0, -94.0)
      c.lineTo(x + 35.0, -78.0)
      c.fill()
      c.fillStyle = 68705726006.0
      c.fillRect(x + 12.0, -97.0, 29.0, 3.5)
      c.fillStyle = 68715914314.0
      c.beginPath()
      c.arc(x + 54.0, -56.0, 8.0, Double.pi, 0.0)
      c.fill()
      c.fillRect(x + 46.0, -57.0, 16.0, 2.0)
      c.fillStyle = 68705068332.0
      c.beginPath()
      c.arc(x + 84.0, -56.0, 7.0, Double.pi, 0.0)
      c.fill()
      c.fillStyle = 68715914314.0
      c.beginPath()
      c.arc(x + 69.0, -63.0, 3.6, Double.pi, 0.0)
      c.lineTo(x + 73.5, -59.0)
      c.lineTo(x + 64.5, -59.0)
      c.fill()
      c.fillRect(x + 68.3, -68.0, 1.4, 5.0)
      c.fillStyle = 68705726006.0
      c.fillRect(x + 4.0, -68.0, 13.0, 12.0)
      c.fillStyle = ((n > 0.2) ? 68719473344.0 : 68715922088.0)
      c.beginPath()
      c.arc(x + 5.0, -62.0, 4.6, 0.0, TAU)
      c.fill()
      c.fillStyle = 68714806468.0
      c.fillRect(x + 90.4, -66.0, 1.2, 5.0)
      c.fillRect(x + 89.0, -67.4, 4.0, 1.6)
      c.fillStyle = 68710702618.0
      c.fillRect(x + 104.0, -72.0, 42.0, 54.0)
      c.strokeStyle = 68717953882.0
      c.lineWidth = 0.8
      c.strokeRect(x + 107.0, -44.0, 36.0, 12.0)
      c.fillStyle = 68717953882.0
      c.font = "6px " + FONT
      c.textAlign = "center"
      c.textBaseline = "middle"
      c.fillText("No. 4", x + 125.0, -37.6)
      if (n > 0.2) {
        c.fillStyle = RGBA(255.0, 120.0, 40.0, 0.55 * n)
        c.fillRect(x + 106.0, -22.0, 36.0, 3.0)
      }
      c.fillStyle = 68708603410.0
      c.fillRect(x + 104.0, -30.0, 42.0, 12.0)
      c.fillStyle = 68705726006.0
      c.beginPath()
      c.moveTo(x + 99.0, -72.0)
      c.quadraticCurveTo(x + 125.0, -80.0, x + 150.0, -72.0)
      c.lineTo(x + 150.0, -69.0)
      c.lineTo(x + 99.0, -69.0)
      c.fill()
      c.fillStyle = ((n > 0.3) ? 68719464320.0 : 68706059610.0)
      c.fillRect(x + 112.0, -64.0, 14.0, 16.0)
      c.fillRect(x + 130.0, -64.0, 10.0, 16.0)
      c.strokeStyle = 68717953882.0
      c.lineWidth = 1.0
      c.strokeRect(x + 111.5, -64.5, 15.0, 17.0)
      c.fillStyle = 68704410142.0
      c.fillRect(x + 12.0, -26.0, 134.0, 5.0)
      wheel(x + 26.0, 7.5, 68711752736.0)
      wheel(x + 44.0, 7.5, 68711752736.0)
      wheel(x + 82.0, 15.0, 68713196068.0, 1.0)
      wheel(x + 116.0, 15.0, 68713196068.0, 1.0)
      c.fillStyle = 68706121022.0
      c.fillRect(x + 16.0, -25.0, 24.0, 11.0)
      c.fillStyle = 68715914314.0
      c.fillRect(x + 16.0, -25.0, 24.0, 1.6)
      var cr = 9.5
      var cA = -tr.x / 15.0
      var p1x = x + 82.0 + cos(cA) * cr
      var p1y = -15.0 + sin(cA) * cr
      var p2x = x + 116.0 + cos(cA) * cr
      var p2y = -15.0 + sin(cA) * cr
      c.strokeStyle = 68714806468.0
      c.lineWidth = 2.6
      c.beginPath()
      c.moveTo(p1x, p1y)
      c.lineTo(p2x, p2y)
      c.stroke()
      c.lineWidth = 2.0
      c.beginPath()
      c.moveTo(x + 40.0, -19.5)
      c.lineTo(p1x, p1y)
      c.stroke()
      c.fillStyle = 68717437930.0
      c.beginPath()
      c.arc(p1x, p1y, 2.0, 0.0, TAU)
      c.arc(p2x, p2y, 2.0, 0.0, TAU)
      c.fill()
      if (n > 0.15) {
        light(tr.x + x + 5.0, -72.0, 130.0, 68719472832.0, 1.0)
        c.save()
        c.globalCompositeOperation = "lighter"
        var bg = c.createLinearGradient(x, 0.0, x - 360.0, 0.0)
        bg.addColorStop(0.0, RGBA(255.0, 240.0, 190.0, 0.34 * n))
        bg.addColorStop(1.0, 16773310.0)
        c.fillStyle = bg
        c.beginPath()
        c.moveTo(x + 2.0, -62.0)
        c.lineTo(x - 360.0, -124.0)
        c.lineTo(x - 360.0, 4.0)
        c.fill()
        c.restore()
        light(tr.x + x - 110.0, -40.0, 150.0, 68719470768.0, 0.75)
        light(tr.x + x - 240.0, -30.0, 150.0, 68719470768.0, 0.5)
        light(tr.x + x + 122.0, -56.0, 60.0, 68719457370.0, 0.8)
      }
    } else if (car == "tender") {
      c.fillStyle = 20619198464.0
      c.fillRect(x, -3.0, L, 5.0)
      c.fillStyle = 68704541730.0
      c.fillRect(x + 2.0, -52.0, L - 6.0, 34.0)
      c.fillStyle = 68710702618.0
      c.fillRect(x + 4.0, -50.0, L - 10.0, 26.0)
      c.strokeStyle = 68717953882.0
      c.lineWidth = 1.0
      c.strokeRect(x + 8.0, -46.0, L - 18.0, 18.0)
      c.fillStyle = 68717953882.0
      c.font = "9px " + FONT
      c.textAlign = "center"
      c.textBaseline = "middle"
      c.fillText("D & R", x + L / 2.0 - 1.0, -36.5)
      c.fillStyle = 68709665328.0
      for i in rng(0.0, 9.0) {
        c.fillRect(x + 8.0 + i * 6.0, -57.0 - i % 3.0 * 2.0, 5.4, 6.0 + i % 3.0 * 2.0)
      }
      c.fillStyle = 68704410142.0
      c.fillRect(x + 2.0, -20.0, L - 6.0, 4.0)
      wheel(x + 16.0, 8.0, 68711752736.0)
      wheel(x + 34.0, 8.0, 68711752736.0)
      wheel(x + 54.0, 8.0, 68711752736.0)
    } else if (car == "pass") {
      c.fillStyle = 20619198464.0
      c.fillRect(x, -3.0, L, 5.0)
      c.fillStyle = 68705802826.0
      c.fillRect(x + 3.0, -64.0, L - 6.0, 46.0)
      c.fillStyle = 68705076536.0
      c.fillRect(x + 3.0, -34.0, L - 6.0, 16.0)
      c.fillStyle = 68717953882.0
      c.fillRect(x + 3.0, -35.0, L - 6.0, 1.4)
      c.fillStyle = 68704937516.0
      c.beginPath()
      c.moveTo(x, -64.0)
      c.quadraticCurveTo(x + L / 2.0, -72.0, x + L, -64.0)
      c.lineTo(x + L, -62.0)
      c.lineTo(x, -62.0)
      c.fill()
      c.fillRect(x + 12.0, -72.0, L - 24.0, 5.0)
      for i in rng(0.0, 6.0) {
        var wx = x + 12.0 + i * ((L - 24.0) / 6.0)
        c.fillStyle = ((n > 0.2) ? RGBA(255.0, 205.0, 120.0, 0.5 + 0.5 * n) : 68706059610.0)
        c.fillRect(wx, -58.0, 12.0, 17.0)
        c.strokeStyle = 68717953882.0
        c.lineWidth = 0.8
        c.strokeRect(wx, -58.0, 12.0, 17.0)
        if ((n > 0.2) && (i % 2.0 == 0.0)) {
          light(tr.x + wx + 6.0, -44.0, 60.0, 68719460464.0, 0.7)
        }
        if (hash(i * 3.3 + tr.cars.length) > 0.4) {
          c.fillStyle = 51524801550.0
          c.beginPath()
          c.arc(wx + 6.0, -48.0, 3.0, 0.0, TAU)
          c.fill()
          c.fillRect(wx + 2.5, -45.0, 7.0, 4.0)
        }
      }
      c.fillStyle = 68717953882.0
      c.fillRect(x + 3.0, -61.0, L - 6.0, 0.9)
      c.fillStyle = 68704937516.0
      do {
        var px = x + 22.0
        while (px < x + L - 20.0) {
          c.fillRect(px, -75.0, 8.0, 3.0)
          px += 26.0
        }
      }
      c.fillStyle = 68706511390.0
      c.fillRect(x + 3.0, -58.0, 5.0, 40.0)
      c.fillRect(x + L - 8.0, -58.0, 5.0, 40.0)
      c.fillStyle = 68714806468.0
      c.fillRect(x + 1.0, -44.0, 1.0, 26.0)
      c.fillRect(x + L - 2.0, -44.0, 1.0, 26.0)
      c.fillStyle = 68704937516.0
      c.fillRect(x - 2.0, -18.0, 8.0, 2.0)
      c.fillRect(x + L - 6.0, -18.0, 8.0, 2.0)
      c.fillStyle = 68704410142.0
      c.fillRect(x + 2.0, -20.0, L - 4.0, 4.0)
      c.fillStyle = 68705462832.0
      c.fillRect(x + 8.0, -13.0, 30.0, 3.0)
      c.fillRect(x + L - 38.0, -13.0, 30.0, 3.0)
      wheel(x + 14.0, 8.0, 68706516036.0)
      wheel(x + 32.0, 8.0, 68706516036.0)
      wheel(x + L - 32.0, 8.0, 68706516036.0)
      wheel(x + L - 14.0, 8.0, 68706516036.0)
    } else if (car == "cattle") {
      c.fillStyle = 20619198464.0
      c.fillRect(x, -3.0, L, 5.0)
      c.fillStyle = 68705459220.0
      c.fillRect(x + 3.0, -60.0, L - 6.0, 42.0)
      for i in rng(0.0, tr.cattle) {
        var cx2 = x + 14.0 + i % 5.0 * 20.0
        c.fillStyle = [68711762474.0, 68716906928.0, 68714262586.0][i % 3.0]
        c.fillRect(cx2, -40.0, 17.0, 14.0)
        c.fillStyle = 68718421712.0
        c.fillRect(cx2 + 12.0, -46.0, 7.0, 2.0)
      }
      c.fillStyle = 68710715958.0
      do {
        var yy = -60.0
        while (yy < (-19.0)) {
          c.fillRect(x + 3.0, yy, L - 6.0, 3.6)
          yy += 6.5
        }
      }
      do {
        var px = x + 3.0
        while (px < x + L - 3.0) {
          c.fillRect(px, -60.0, 3.0, 42.0)
          px += 18.0
        }
      }
      c.fillStyle = 68707561504.0
      c.fillRect(x, -63.0, L, 4.0)
      c.fillStyle = 68704410142.0
      c.fillRect(x + 2.0, -20.0, L - 4.0, 4.0)
      wheel(x + 14.0, 8.0, 68706516036.0)
      wheel(x + 32.0, 8.0, 68706516036.0)
      wheel(x + L - 32.0, 8.0, 68706516036.0)
      wheel(x + L - 14.0, 8.0, 68706516036.0)
    } else if (car == "gat") {
      c.fillStyle = 20619198464.0
      c.fillRect(x, -3.0, L, 5.0)
      var g = c.createLinearGradient(0.0, -50.0, 0.0, -18.0)
      g.addColorStop(0.0, 68709674616.0)
      g.addColorStop(1.0, 68706121278.0)
      c.fillStyle = g
      c.fillRect(x + 3.0, -48.0, L - 6.0, 30.0)
      c.fillStyle = 68705463346.0
      do {
        var px = x + 8.0
        while (px < x + L - 6.0) {
          c.beginPath()
          c.arc(px, -44.0, 1.3, 0.0, TAU)
          c.arc(px, -22.0, 1.3, 0.0, TAU)
          c.fill()
          px += 12.0
        }
      }
      c.fillRect(x + 3.0, -34.0, L - 6.0, 1.5)
      for i in rng(0.0, 4.0) {
        c.fillStyle = 68703752212.0
        c.fillRect(x + 16.0 + i * 24.0, -42.0, 10.0, 4.0)
      }
      c.fillStyle = 68707568982.0
      c.fillRect(x + L / 2.0 - 22.0, -64.0, 44.0, 16.0)
      c.fillStyle = 68705463346.0
      c.fillRect(x + L / 2.0 - 24.0, -66.0, 48.0, 3.0)
      var ga = or(tr.gatAim, Double.pi)
      c.save()
      c.translate(x + L / 2.0, -58.0)
      c.rotate(ga)
      c.fillStyle = 68704410142.0
      c.fillRect(0.0, -3.0, 34.0, 6.0)
      c.fillStyle = 68714806468.0
      for i in rng(0.0, 3.0) {
        c.fillRect(6.0, -2.4 + i * 2.0, 30.0, 1.0)
      }
      c.fillStyle = 68715914314.0
      c.fillRect(0.0, -4.0, 8.0, 8.0)
      c.restore()
      c.fillStyle = 68704410142.0
      c.fillRect(x + 2.0, -20.0, L - 4.0, 4.0)
      wheel(x + 14.0, 8.0, 68706516036.0)
      wheel(x + 32.0, 8.0, 68706516036.0)
      wheel(x + L - 32.0, 8.0, 68706516036.0)
      wheel(x + L - 14.0, 8.0, 68706516036.0)
    } else {
      c.fillStyle = 20619198464.0
      c.fillRect(x, -3.0, L, 5.0)
      c.fillStyle = 68713196068.0
      c.fillRect(x + 3.0, -58.0, L - 6.0, 40.0)
      c.fillStyle = 68710702618.0
      do {
        var px = x + 3.0
        while (px < x + L - 3.0) {
          c.fillRect(px, -58.0, 0.9, 40.0)
          px += 7.0
        }
      }
      c.fillStyle = 68704937516.0
      c.fillRect(x, -61.0, L, 4.0)
      c.fillStyle = 68713196068.0
      c.fillRect(x + L / 2.0 - 14.0, -74.0, 28.0, 14.0)
      c.fillStyle = 68704937516.0
      c.fillRect(x + L / 2.0 - 17.0, -77.0, 34.0, 4.0)
      c.fillStyle = ((n > 0.2) ? 68719464320.0 : 68706059610.0)
      c.fillRect(x + L / 2.0 - 10.0, -71.0, 8.0, 8.0)
      c.fillRect(x + L / 2.0 + 2.0, -71.0, 8.0, 8.0)
      c.fillRect(x + 14.0, -50.0, 12.0, 14.0)
      c.fillRect(x + L - 26.0, -50.0, 12.0, 14.0)
      c.fillStyle = ((n > 0.2) ? 68719430202.0 : 68711752736.0)
      c.beginPath()
      c.arc(x + L - 2.0, -40.0, 2.6, 0.0, TAU)
      c.fill()
      if (n > 0.2) {
        light(tr.x + x + L, -40.0, 60.0, 68719427632.0, 0.8)
      }
      c.fillStyle = 68704410142.0
      c.fillRect(x + 2.0, -20.0, L - 4.0, 4.0)
      wheel(x + 16.0, 8.0, 68706516036.0)
      wheel(x + L - 16.0, 8.0, 68706516036.0)
    }
    c.fillStyle = 68704410142.0
    c.fillRect(x + L - 2.0, -16.0, 8.0, 3.0)
    x += L + 5.0
  }
  c.restore()
}
func trainLen(_ tr: Ent) -> Double {
  return tr.cars.jreduce({ (a, k) in return a + CARLEN[k] + 5.0 }, 0.0)
}
func drawTwister(_ c: Ctx, _ tw: Ent) {
  var top = -(V.gy / V.s) - 30.0
  var Hh = -top
  var x = tw.x
  var a = tw.a
  c.save()
  for i in rng(0.0, 34.0) {
    var k = i / 33.0
    var y = -k * Hh
    var r = (18.0 + pow(k, 1.7) * 210.0) * a * (1.0 + 0.08 * sin(G.t * 3.0 + i))
    var cx = x + sin(k * 4.2 + G.t * 1.7) * 30.0 * k * (1.0 - k * 0.4) + sin(G.t * 0.9) * 14.0 * k
    var sh = 0.5 + 0.5 * sin(G.t * 9.0 + i * 0.9)
    c.fillStyle = RGBA(trunc(52.0 + sh * 26.0), trunc(48.0 + sh * 22.0), trunc(42.0 + sh * 18.0), 0.52 * a)
    c.beginPath()
    c.ellipse(cx, y, r, r * 0.2 + 5.0, 0.0, 0.0, TAU)
    c.fill()
    c.strokeStyle = RGBA(225.0, 215.0, 195.0, 0.34 * a)
    c.lineWidth = 2.2
    var ph = G.t * (7.0 - k * 3.0) + i * 0.6
    c.beginPath()
    c.ellipse(cx, y, r, r * 0.2 + 5.0, 0.0, ph % TAU, ph % TAU + 1.1)
    c.stroke()
    c.strokeStyle = RGBA(20.0, 18.0, 16.0, 0.28 * a)
    c.beginPath()
    c.ellipse(cx, y, r * 0.96, r * 0.19 + 4.0, 0.0, (ph + 2.6) % TAU, (ph + 2.6) % TAU + 1.3)
    c.stroke()
  }
  for i in rng(0.0, 14.0) {
    var ph = G.t * 0.9 + i * 0.7
    var r = 40.0 + 22.0 * sin(ph * 2.0 + i)
    c.fillStyle = RGBA(150.0, 120.0, 88.0, 0.36 * a)
    c.beginPath()
    c.ellipse(x + cos(ph * 3.0 + i) * 70.0, -8.0 - i % 4.0 * 10.0, r * 1.7, r * 0.55, 0.0, 0.0, TAU)
    c.fill()
  }
  for d in tw.debris {
    var k = d.h / Hh
    var r = (24.0 + pow(k, 1.7) * 210.0) * a * 1.1
    var an = d.a
    var px = x + cos(an) * r + sin(k * 4.2 + G.t * 1.7) * 30.0 * k
    var py = -d.h + sin(an) * r * 0.2
    var front = sin(an) > 0.0
    c.globalAlpha = (front ? 1.0 : 0.5) * a
    if (d.kind == "cow") {
      drawCow(c, Ent.mk { $0.x = px; $0.z = py; $0.face = 1.0; $0.v = d.v; $0.rot = d.spin; $0.air = 1.0; $0.scale = (front ? 1.0 : 0.8) })
    } else {
      c.save()
      c.translate(px, py)
      c.rotate(d.spin)
      c.fillStyle = ((d.kind == "plank") ? 68710718012.0 : ((d.kind == "roof") ? 68709726762.0 : 68711774810.0))
      if (d.kind == "weed") {
        c.strokeStyle = 68711774810.0
        c.lineWidth = 1.0
        c.beginPath()
        c.arc(0.0, 0.0, 6.0, 0.0, TAU)
        c.arc(0.0, 0.0, 3.0, 0.0, TAU)
        c.stroke()
      } else {
        c.fillRect(-d.s, -1.6, d.s * 2.0, ((d.kind == "roof") ? 6.0 : 3.2))
      }
      c.restore()
    }
  }
  c.globalAlpha = 1.0
  c.restore()
}
func drawUfo(_ c: Ctx, _ u: Ent) {
  c.save()
  c.translate(u.x, u.y)
  var tl = sin(G.t * 2.0) * 0.05
  c.rotate(tl)
  if (u.beam > 0.0) {
    c.save()
    c.globalCompositeOperation = "lighter"
    var g = c.createLinearGradient(0.0, 0.0, 0.0, -u.y)
    g.addColorStop(0.0, RGBA(140.0, 255.0, 200.0, 0.5 * u.beam))
    g.addColorStop(1.0, RGBA(140.0, 255.0, 200.0, 0.12 * u.beam))
    c.fillStyle = g
    c.beginPath()
    c.moveTo(-12.0, 6.0)
    c.lineTo(12.0, 6.0)
    c.lineTo(46.0, -u.y)
    c.lineTo(-46.0, -u.y)
    c.fill()
    c.restore()
    light(u.x, -10.0, 170.0, 68711808968.0, u.beam)
  }
  var g = c.createLinearGradient(0.0, -10.0, 0.0, 10.0)
  g.addColorStop(0.0, 68715926240.0)
  g.addColorStop(1.0, 68707570278.0)
  c.fillStyle = g
  c.beginPath()
  c.ellipse(0.0, 0.0, 44.0, 10.0, 0.0, 0.0, TAU)
  c.fill()
  c.fillStyle = 51532726236.0
  c.beginPath()
  c.ellipse(0.0, -6.0, 17.0, 12.0, 0.0, Double.pi, 0.0)
  c.fill()
  c.fillStyle = 34376515583.0
  c.beginPath()
  c.ellipse(-6.0, -11.0, 5.0, 3.0, -0.4, 0.0, TAU)
  c.fill()
  for i in rng(0.0, 7.0) {
    var a = G.t * 3.0 + i * TAU / 7.0
    var px = cos(a) * 36.0
    var d = sin(a)
    if (d < (-0.2)) {
      continue
    }
    c.fillStyle = [68719434314.0, 68719466570.0, 68708663232.0][i % 3.0]
    c.beginPath()
    c.arc(px, 2.0 + d * 2.0, 2.2, 0.0, TAU)
    c.fill()
  }
  light(u.x, u.y, 150.0, 68711808968.0, 0.8)
  c.restore()
}
func drawDog(_ c: Ctx, _ d: Ent) {
  var sp = clamp(or(d.sp, 0.0), 0.0, 1.6)
  var ph = d.ph
  c.save()
  c.translate(d.x, d.z)
  c.fillStyle = 16492003328.0
  c.beginPath()
  c.ellipse(or(SK.shx, 0.0) * 8.0, 0.5, 9.0 + abs(or(SK.shx, 0.0)) * 8.0, 1.8, 0.0, 0.0, TAU)
  c.fill()
  c.scale(d.face, 1.0)
  c.lineCap = "round"
  var bob = ((sp > 0.05) ? abs(sin(ph)) * 1.2 : 0.0)
  var sit = (d.sit > 0.0) && (sp < 0.05)
  c.translate(0.0, -bob)
  if sit {
    c.fillStyle = 68714859090.0
    c.beginPath()
    c.moveTo(-5.0, 0.0)
    c.quadraticCurveTo(-7.0, -7.0, -1.0, -10.0)
    c.lineTo(4.0, -9.0)
    c.lineTo(3.0, 0.0)
    c.fill()
    c.strokeStyle = 68714859090.0
    c.lineWidth = 2.0
    c.beginPath()
    c.moveTo(3.0, -8.0)
    c.lineTo(3.5, 0.0)
    c.stroke()
  } else {
    for __e195_7 in [[5.0, 0.0, 1.0], [-5.0, 0.5, 1.0], [-6.0, 0.0, 0.0], [6.0, 0.5, 0.0]] {
      let lx = __e195_7[0]
      let o = __e195_7[1]
      let far = __e195_7[2]
      var a = sin(ph + o * TAU) * (0.3 + sp * 0.5) * ((sp > 0.05) ? 1.0 : 0.0)
      c.strokeStyle = ((far != 0.0) ? 68712098364.0 : 68714859090.0)
      c.lineWidth = 2.0
      c.beginPath()
      c.moveTo(lx, -6.0)
      c.lineTo(lx + sin(a) * 6.0, -6.0 + cos(a) * 6.0)
      c.stroke()
    }
    c.fillStyle = 68714859090.0
    c.beginPath()
    c.ellipse(0.0, -8.0, 8.5, 3.6, 0.0, 0.0, TAU)
    c.fill()
    c.fillStyle = 68718553298.0
    c.beginPath()
    c.ellipse(4.0, -6.6, 3.6, 1.8, 0.0, 0.0, TAU)
    c.fill()
  }
  var hx = (sit ? 4.0 : 9.0)
  var hy = (sit ? -13.0 : -11.5)
  c.fillStyle = 68714859090.0
  c.beginPath()
  c.ellipse(hx, hy, 3.6, 3.1, 0.0, 0.0, TAU)
  c.fill()
  c.beginPath()
  c.moveTo(hx + 2.0, hy - 1.4)
  c.lineTo(hx + 7.0, hy + 0.2)
  c.lineTo(hx + 6.6, hy + 2.0)
  c.lineTo(hx + 1.5, hy + 2.4)
  c.fill()
  c.fillStyle = 68704539664.0
  c.beginPath()
  c.arc(hx + 6.8, hy + 0.6, 0.9, 0.0, TAU)
  c.fill()
  c.fillRect(hx + 1.6, hy - 1.4, 1.0, 1.1)
  c.fillStyle = 68709665322.0
  c.beginPath()
  c.moveTo(hx - 2.6, hy - 2.4)
  c.lineTo(hx - 3.4, hy + 3.4 - ((d.bark > 0.0) ? 3.0 : 0.0))
  c.lineTo(hx - 0.4, hy - 1.4)
  c.fill()
  if (d.bark > 0.0) {
    c.strokeStyle = 48117055487.0
    c.lineWidth = 0.8
    c.beginPath()
    c.arc(hx + 10.0, hy, 3.0, -0.6, 0.6)
    c.arc(hx + 10.0, hy, 5.5, -0.5, 0.5)
    c.stroke()
  }
  var wag = sin(G.t * ((sit || (sp < 0.05)) ? 14.0 : 7.0)) * 0.5
  c.strokeStyle = 68714859090.0
  c.lineWidth = 1.8
  c.beginPath()
  c.moveTo((sit ? -5.0 : -8.0), (sit ? -3.0 : -9.0))
  c.quadraticCurveTo((sit ? -10.0 : -12.0), (sit ? -4.0 : -13.0), (sit ? -11.0 : -11.0) + wag * 3.0, (sit ? -8.0 : -17.0) + abs(wag))
  c.stroke()
  c.restore()
}
func drawHen(_ c: Ctx, _ x: Double, _ z: Double, _ face: Double, _ peck: Bool, _ run: Bool, _ v: Double) {
  c.save()
  c.translate(x, z)
  c.fillStyle = 13740539904.0
  c.beginPath()
  c.ellipse(0.0, 0.3, 4.5, 1.2, 0.0, 0.0, TAU)
  c.fill()
  c.scale(face, 1.0)
  var col = [68718553298.0, 68713732138.0, 68706513456.0, 68716900458.0][v % 4.0]
  var hop = (run ? abs(sin(G.t * 22.0 + x)) * 3.0 : 0.0)
  c.translate(0.0, -hop)
  c.strokeStyle = 68716896304.0
  c.lineWidth = 0.9
  c.beginPath()
  var lg = (run ? sin(G.t * 30.0) * 2.0 : 0.0)
  c.moveTo(-1.0, -3.0)
  c.lineTo(-1.0 + lg, 0.0)
  c.moveTo(1.4, -3.0)
  c.lineTo(1.4 - lg, 0.0)
  c.stroke()
  c.fillStyle = col
  c.beginPath()
  c.ellipse(0.0, -5.0, 4.4, 3.2, -0.2, 0.0, TAU)
  c.fill()
  c.beginPath()
  c.moveTo(-3.4, -6.0)
  c.lineTo(-7.0, -9.5)
  c.lineTo(-4.0, -4.0)
  c.fill()
  if run {
    c.beginPath()
    c.ellipse(-0.5, -7.5, 3.4, 1.6, -0.8 + sin(G.t * 40.0) * 0.6, 0.0, TAU)
    c.fill()
  }
  var hy = (peck ? -2.6 : -9.0)
  c.beginPath()
  c.arc(4.2, hy, 2.0, 0.0, TAU)
  c.fill()
  c.fillStyle = 68715820076.0
  c.fillRect(3.4, hy - 3.0, 1.8, 1.4)
  c.fillStyle = 68717420592.0
  c.beginPath()
  c.moveTo(6.0, hy - 0.5)
  c.lineTo(8.4, hy + 0.4)
  c.lineTo(6.0, hy + 1.0)
  c.fill()
  c.fillStyle = 68703882248.0
  c.fillRect(4.6, hy - 0.8, 0.8, 0.8)
  c.restore()
}
