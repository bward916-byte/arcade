// Generated from 04-build.js. Do not edit by hand.
import Foundation

var SPR = Ent()
var SPR_R = 2.0
var FONT = "\"Rye\",\"Georgia\",serif"
func clearSprites() {
  for k in keys(SPR) {
    SPR.remove(k)
  }
  SPR_R = clamp(S * DPR * 1.15, 1.4, 3.0)
}
final class Kit {
  let c: Ctx
  var K: Kit { return self }
  init(_ c: Ctx) { self.c = c }
  func planks0(_ x: Double, _ y: Double, _ w: Double, _ h: Double, _ col: Double, _ vert: Bool, _ gap: Double = 6.0) {
    c.fillStyle = col
    c.fillRect(x, y, w, h)
    var n = ceil((vert ? w : h) / gap)
    for i in rng(0.0, n) {
      var hh = hash(x * 0.7 + y * 1.3 + i * 3.3)
      c.fillStyle = ((hh > 0.5) ? rgba(68719476735.0, 0.05 + hh * 0.06) : rgba(68702699520.0, 0.04 + hh * 0.07))
      if vert {
        c.fillRect(x + i * gap, y, min(gap, w - i * gap), h)
      } else {
        c.fillRect(x, y + i * gap, w, min(gap, h - i * gap))
      }
      c.fillStyle = 15116271616.0
      if vert {
        c.fillRect(x + i * gap, y, 0.7, h)
      } else {
        c.fillRect(x, y + i * gap, w, 0.7)
      }
    }
    var g = c.createLinearGradient(x, 0.0, x + w, 0.0)
    g.addColorStop(0.0, 6895435775.0)
    g.addColorStop(0.5, 0.0)
    g.addColorStop(1.0, 13740539904.0)
    c.fillStyle = g
    c.fillRect(x, y, w, h)
    var g2 = c.createLinearGradient(0.0, y, 0.0, y + h)
    g2.addColorStop(0.0, 12364808192.0)
    g2.addColorStop(0.18, 0.0)
    g2.addColorStop(0.8, 0.0)
    g2.addColorStop(1.0, 17870361605.0)
    c.fillStyle = g2
    c.fillRect(x, y, w, h)
  }
  func stone(_ x: Double, _ y: Double, _ w: Double, _ h: Double, _ col: Double) {
    c.fillStyle = col
    c.fillRect(x, y, w, h)
    do {
      var r = 0.0
      while (r * 9.0 < h) {
        do {
          var q = -1.0
          while (q * 17.0 < w) {
            var px = x + q * 17.0 + r % 2.0 * 8.0
            var hh = hash(px * 1.1 + r * 7.3 + y)
            c.fillStyle = ((hh > 0.5) ? rgba(68719476735.0, 0.04 + hh * 0.08) : rgba(68702699520.0, 0.03 + hh * 0.1))
            var a = max(x, px)
            var b = min(x + w, px + 16.0)
            if (b > a) {
              c.fillRect(a, y + r * 9.0, b - a, min(8.0, h - r * 9.0))
            }
            q += 1.0
          }
        }
        r += 1.0
      }
    }
    var g = c.createLinearGradient(x, 0.0, x + w, 0.0)
    g.addColorStop(0.0, 6895435775.0)
    g.addColorStop(1.0, 15116271616.0)
    c.fillStyle = g
    c.fillRect(x, y, w, h)
  }
  func win0(_ x: Double, _ y: Double, _ w: Double, _ h: Double, _ trim: Double = 68718092222.0, _ o: Ent = Ent()) {
    c.fillStyle = 17179869184.0
    c.fillRect(x - 2.0, y - 2.0, w + 5.0, h + 6.0)
    c.fillStyle = trim
    c.fillRect(x - 2.5, y - 2.5, w + 5.0, h + 5.0)
    var g = c.createLinearGradient(x, y, x + w, y + h)
    g.addColorStop(0.0, 68706717542.0)
    g.addColorStop(0.5, 68704610874.0)
    g.addColorStop(1.0, 68706059610.0)
    c.fillStyle = g
    c.fillRect(x, y, w, h)
    c.fillStyle = 8942256127.0
    c.beginPath()
    c.moveTo(x, y + h * 0.55)
    c.lineTo(x + w * 0.5, y)
    c.lineTo(x + w * 0.78, y)
    c.lineTo(x, y + h * 0.9)
    c.fill()
    c.fillStyle = trim
    if (o.bars != 0.0) {
      for i in rng(1.0, 5.0) {
        c.fillRect(x + w * i / 5.0 - 0.7, y, 1.4, h)
      }
    } else {
      c.fillRect(x + w / 2.0 - 0.8, y, 1.6, h)
      if !(o.plain != 0.0) {
        c.fillRect(x, y + h / 2.0 - 0.8, w, 1.6)
      }
    }
    c.fillRect(x - 4.0, y + h + 1.5, w + 8.0, 2.5)
    if (o.curt != 0.0) {
      c.fillStyle = rgba(o.curt, 0.85)
      c.beginPath()
      c.moveTo(x, y)
      c.lineTo(x + w * 0.42, y)
      c.quadraticCurveTo(x + w * 0.3, y + h * 0.5, x, y + h * 0.75)
      c.fill()
      c.beginPath()
      c.moveTo(x + w, y)
      c.lineTo(x + w * 0.58, y)
      c.quadraticCurveTo(x + w * 0.7, y + h * 0.5, x + w, y + h * 0.75)
      c.fill()
    }
    K.wins.append(Ent.mk { $0.x = x; $0.y = y; $0.w = w; $0.h = h; $0.v = hash(x * 3.7 + y) })
  }
  func door0(_ x: Double, _ w: Double, _ h: Double, _ col: Double = 68708612644.0, _ o: Ent = Ent()) {
    c.fillStyle = 20619198464.0
    c.fillRect(x - 2.5, -h - 3.0, w + 5.0, h + 3.0)
    c.fillStyle = shade(col, 0.35)
    c.fillRect(x - 2.0, -h - 2.5, w + 4.0, h + 2.5)
    if (o.bat != 0.0) {
      c.fillStyle = 68704408592.0
      c.fillRect(x, -h, w, h)
      c.fillStyle = col
      for dx in [0.0, w / 2.0 + 0.6] {
        c.fillRect(x + dx, -h * 0.72, w / 2.0 - 0.6, h * 0.42)
        c.fillStyle = shade(col, -0.2)
        for i in rng(1.0, 4.0) {
          c.fillRect(x + dx + i * (w / 2.0) / 4.0, -h * 0.72, 0.8, h * 0.42)
        }
        c.fillStyle = col
      }
      K.glow.append(Ent.mk { $0.x = x; $0.y = -h; $0.w = w; $0.h = h * 0.28; $0.door = 1.0 })
      K.glow.append(Ent.mk { $0.x = x; $0.y = -h * 0.3; $0.w = w; $0.h = h * 0.3; $0.door = 1.0 })
    } else if (o.open != 0.0) {
      c.fillStyle = 68704211213.0
      c.fillRect(x, -h, w, h)
      K.glow.append(Ent.mk { $0.x = x; $0.y = -h; $0.w = w; $0.h = h; $0.door = 1.0; $0.forge = o.forge })
    } else {
      c.fillStyle = col
      c.fillRect(x, -h, w, h)
      c.fillStyle = shade(col, -0.22)
      c.fillRect(x + w * 0.14, -h * 0.9, w * 0.72, h * 0.36)
      c.fillRect(x + w * 0.14, -h * 0.46, w * 0.72, h * 0.38)
      c.fillStyle = 68716900448.0
      c.beginPath()
      c.arc(x + w * 0.84, -h * 0.5, 1.3, 0.0, TAU)
      c.fill()
    }
  }
  func sign0(_ cx: Double, _ y: Double, _ w: Double, _ h: Double, _ txt: String, _ bg: Double, _ ink: Double, _ o: Ent = Ent()) {
    c.fillStyle = 20619198464.0
    c.fillRect(cx - w / 2.0 + 1.5, y + 2.0, w, h)
    c.fillStyle = shade(bg, -0.35)
    c.fillRect(cx - w / 2.0 - 1.5, y - 1.5, w + 3.0, h + 3.0)
    c.fillStyle = bg
    c.fillRect(cx - w / 2.0, y, w, h)
    c.strokeStyle = rgba(ink, 0.6)
    c.lineWidth = 0.8
    c.strokeRect(cx - w / 2.0 + 2.0, y + 2.0, w - 4.0, h - 4.0)
    c.fillStyle = ink
    c.textAlign = "center"
    c.textBaseline = "middle"
    var fs = h * 0.62
    c.font = str(fs) + "px " + FONT
    var tw = c.measureText(txt).width
    if (tw > w - 9.0) {
      fs *= (w - 9.0) / tw
      c.font = str(fs) + "px " + FONT
    }
    c.fillText(txt, cx, y + h / 2.0 + fs * 0.06)
    if (o.star != 0.0) {
      for sxx in [cx - w / 2.0 + h * 0.55, cx + w / 2.0 - h * 0.55] {
      }
    }
  }
  func cornice0(_ x: Double, _ y: Double, _ w: Double, _ col: Double) {
    c.fillStyle = shade(col, -0.3)
    c.fillRect(x - 4.0, y, w + 8.0, 5.0)
    c.fillStyle = shade(col, 0.25)
    c.fillRect(x - 5.0, y - 3.0, w + 10.0, 3.5)
    c.fillStyle = shade(col, -0.45)
    do {
      var px = x + 3.0
      while (px < x + w - 3.0) {
        c.fillRect(px, y + 5.0, 4.0, 4.0)
        px += 11.0
      }
    }
  }
  func porch0(_ x: Double, _ w: Double, _ y: Double, _ col: Double, _ posts: [Double], _ o: Ent = Ent()) {
    c.fillStyle = 21978152960.0
    c.fillRect(x, y + 5.0, w, or(o.deep, 16.0))
    if (o.stripe != 0.0) {
      do {
        var i = 0.0
        while (i * 10.0 < w) {
          c.fillStyle = ((i % 2.0 != 0.0) ? o.stripe : 68718553298.0)
          c.beginPath()
          c.moveTo(x + i * 10.0 + 3.0, y - 7.0)
          c.lineTo(x + min(w, i * 10.0 + 13.0) + 3.0 - 3.0, y - 7.0)
          c.lineTo(x + min(w, i * 10.0 + 10.0) - 0.0, y + 6.0)
          c.lineTo(x + i * 10.0 - 0.0, y + 6.0)
          c.fill()
          i += 1.0
        }
      }
      c.fillStyle = 10301210624.0
      c.fillRect(x, y + 3.0, w, 3.0)
    } else {
      c.fillStyle = shade(col, -0.18)
      c.beginPath()
      c.moveTo(x + 5.0, y - 7.0)
      c.lineTo(x + w - 5.0, y - 7.0)
      c.lineTo(x + w + 3.0, y + 4.0)
      c.lineTo(x - 3.0, y + 4.0)
      c.fill()
      c.fillStyle = shade(col, -0.4)
      c.fillRect(x - 3.0, y + 3.0, w + 6.0, 2.6)
      do {
        var px = x + 2.0
        while (px < x + w) {
          c.fillStyle = 8237613056.0
          c.fillRect(px, y - 7.0, 0.8, 10.0)
          px += 7.0
        }
      }
    }
    for p in posts {
      c.fillStyle = shade(col, 0.1)
      c.fillRect(x + p - 1.8, y + 5.0, 3.6, -y - 5.0)
      c.fillStyle = 17179869184.0
      c.fillRect(x + p + 0.6, y + 5.0, 1.2, -y - 5.0)
      c.fillStyle = shade(col, -0.2)
      c.beginPath()
      c.moveTo(x + p - 1.8, y + 5.0)
      c.lineTo(x + p - 7.0, y + 5.0)
      c.lineTo(x + p - 1.8, y + 12.0)
      c.fill()
      c.beginPath()
      c.moveTo(x + p + 1.8, y + 5.0)
      c.lineTo(x + p + 7.0, y + 5.0)
      c.lineTo(x + p + 1.8, y + 12.0)
      c.fill()
    }
  }
  func rail(_ x: Double, _ w: Double, _ y: Double, _ col: Double) {
    c.fillStyle = shade(col, 0.1)
    c.fillRect(x, y - 11.0, w, 2.2)
    c.fillRect(x, y - 2.0, w, 2.0)
    do {
      var px = x + 2.0
      while (px < x + w) {
        c.fillRect(px, y - 10.0, 1.3, 9.0)
        px += 5.0
      }
    }
    do {
      var px = x
      while (px <= x + w) {
        c.fillRect(px - 1.5, y - 14.0, 3.0, 14.0)
        px += w / max(1.0, jround(w / 40.0))
      }
    }
  }
  func walk0(_ w: Double) {
    c.fillStyle = 20619198464.0
    c.fillRect(-w / 2.0 - 9.0, 4.0, w + 18.0, 5.0)
    K.planks(-w / 2.0 - 8.0, -4.0, w + 16.0, 8.0, 68711770698.0, true, 7.0)
    c.fillStyle = 68708614704.0
    c.fillRect(-w / 2.0 - 8.0, 3.0, w + 16.0, 2.2)
  }
  func barrel(_ x: Double, _ s: Double = 1.0) {
    c.fillStyle = 17179869184.0
    c.beginPath()
    c.ellipse(x + 2.0, 0.0, 8.0 * s, 2.5 * s, 0.0, 0.0, TAU)
    c.fill()
    c.fillStyle = 68710715956.0
    c.beginPath()
    c.moveTo(x - 6.0 * s, 0.0)
    c.quadraticCurveTo(x - 8.5 * s, -9.0 * s, x - 6.0 * s, -18.0 * s)
    c.lineTo(x + 6.0 * s, -18.0 * s)
    c.quadraticCurveTo(x + 8.5 * s, -9.0 * s, x + 6.0 * s, 0.0)
    c.fill()
    c.fillStyle = 68706647104.0
    c.fillRect(x - 7.2 * s, -5.0 * s, 14.4 * s, 1.6 * s)
    c.fillRect(x - 7.2 * s, -14.0 * s, 14.4 * s, 1.6 * s)
    c.fillStyle = 9630121983.0
    c.fillRect(x - 4.0 * s, -17.0 * s, 2.0 * s, 16.0 * s)
  }
  func crate(_ x: Double, _ s: Double = 12.0) {
    c.fillStyle = 17179869184.0
    c.fillRect(x + 1.0, -1.0, s + 2.0, 2.0)
    c.fillStyle = 68713216588.0
    c.fillRect(x, -s, s, s)
    c.strokeStyle = 68709665836.0
    c.lineWidth = 1.2
    c.strokeRect(x + 0.6, -s + 0.6, s - 1.2, s - 1.2)
    c.beginPath()
    c.moveTo(x, -s)
    c.lineTo(x + s, 0.0)
    c.stroke()
  }
  func lantern(_ x: Double, _ y: Double) {
    c.fillStyle = 68705461280.0
    c.fillRect(x - 0.5, y - 6.0, 1.0, 6.0)
    c.fillRect(x - 2.5, y, 5.0, 1.2)
    c.fillRect(x - 2.5, y + 6.0, 5.0, 1.2)
    c.fillStyle = 68719466890.0
    c.fillRect(x - 2.0, y + 1.2, 4.0, 4.8)
    K.glow.append(Ent.mk { $0.x = x - 2.0; $0.y = y + 1.2; $0.w = 4.0; $0.h = 4.8; $0.lamp = 1.0 })
  }
  func shadow(_ w: Double) {
    var g = c.createLinearGradient(0.0, 2.0, 0.0, 14.0)
    g.addColorStop(0.0, 19243466752.0)
    g.addColorStop(1.0, 0.0)
    c.fillStyle = g
    c.fillRect(-w / 2.0 - 14.0, 4.0, w + 34.0, 12.0)
  }
  func shop(_ o: Ent) -> Double {
    var w = o.w
    var h1 = or(o.h, 46.0)
    var st = or(o.st, (o.two ? 2.0 : 1.0))
    var two = st > 1.0
    var H = h1 + (st - 1.0) * (h1 - 4.0)
    var x = -w / 2.0
    K.shadow(w)
    K.planks(x, -H, w, H, o.wall)
    if (o.stoneBase != 0.0) {
      K.stone(x, -14.0, w, 14.0, shade(o.wall, -0.3))
    }
    var ph = ((o.parapet == 0.0) ? 16.0 : o.parapet)
    if (ph != 0.0) {
      K.planks(x, -H - ph, w, ph, shade(o.wall, 0.06))
      K.cornice(x, -H - ph - 1.0, w, o.trim)
      if (o.crest != 0.0) {
        c.fillStyle = shade(o.wall, 0.06)
        c.beginPath()
        c.moveTo(-w * 0.28, -H - ph)
        c.quadraticCurveTo(0.0, -H - ph - o.crest * 1.7, w * 0.28, -H - ph)
        c.fill()
        c.strokeStyle = shade(o.trim, -0.2)
        c.lineWidth = 2.0
        c.stroke()
      }
    } else {
      c.fillStyle = o.roof
      c.beginPath()
      c.moveTo(x - 7.0, -H)
      c.lineTo(0.0, -H - or(o.gable, 24.0))
      c.lineTo(w / 2.0 + 7.0, -H)
      c.fill()
      c.fillStyle = 13740539904.0
      c.beginPath()
      c.moveTo(0.0, -H - or(o.gable, 24.0))
      c.lineTo(w / 2.0 + 7.0, -H)
      c.lineTo(0.0, -H)
      c.fill()
      c.fillStyle = shade(o.trim, 0.1)
      c.fillRect(x - 7.0, -H - 1.0, w + 14.0, 3.0)
    }
    c.fillStyle = o.trim
    c.fillRect(x, -H, 3.5, H)
    c.fillRect(-x - 3.5, -H, 3.5, H)
    if two {
      var n = or(o.upWins, 3.0)
      for f in rng(1.0, st) {
        var fy = -h1 - (f - 1.0) * (h1 - 4.0)
        for i in rng(0.0, n) {
          var wx = x + w * (i + 0.5) / n - 7.0
          K.win(wx, fy - (h1 - 4.0) + 11.0, 14.0, 22.0, o.trim, Ent.mk { $0.curt = o.curt })
        }
        if (f > 1.0) {
          c.fillStyle = shade(o.trim, -0.1)
          c.fillRect(x, fy - 1.5, w, 3.0)
          c.fillStyle = 12364808192.0
          c.fillRect(x, fy + 1.5, w, 1.5)
        }
      }
      if (o.balcony != 0.0) {
        c.fillStyle = 17179869184.0
        c.fillRect(x - 4.0, -h1 + 6.0, w + 8.0, 5.0)
        c.fillStyle = shade(o.trim, -0.1)
        c.fillRect(x - 6.0, -h1 + 2.0, w + 12.0, 4.5)
        K.rail(x - 5.0, w + 10.0, -h1 + 2.0, o.trim)
      }
    }
    if (o.signTxt != "") {
      K.sign(0.0, ((o.signY != 0.0) ? o.signY : ((ph != 0.0) ? -H - ph + 2.5 : -H + 3.0)), or(o.signW, w * 0.74), or(o.signH, 12.0), o.signTxt, or(o.signBg, 68718420670.0), or(o.signInk, 68706509848.0))
    }
    o.body(x, w, h1, H)
    if (o.porch != 0.0) {
      K.porch(x - 6.0, w + 12.0, -h1 + ((two && (o.balcony != 0.0)) ? 8.0 : 6.0), or(o.porchCol, o.trim), or(o.posts, [4.0, w + 8.0]), Ent.mk { $0.stripe = o.stripe })
    }
    K.walk(w)
    return H + ph
  }
  func planks(_ x: Double, _ y: Double, _ w: Double, _ h: Double, _ col: Double, _ vert: Bool = false, _ gap: Double = 6.0) {
    _ = planks0(x, y, w, h, col, vert, gap)
    var n = ceil((vert ? w : h) / gap)
    for i in rng(0.0, n) {
      var hh = hash(x * 1.9 + y * 0.7 + i * 5.1)
      var a = (vert ? x + i * gap + gap * 0.5 : y + i * gap + gap * 0.5)
      c.fillStyle = 34361052166.0
      if vert {
        if (h > 10.0) {
          c.fillRect(a - 0.4, y + 2.0, 0.8, 0.8)
          c.fillRect(a - 0.4, y + h - 3.0, 0.8, 0.8)
        }
        if ((hh > 0.62) && (h > 18.0)) {
          c.fillStyle = 20621169160.0
          c.beginPath()
          c.ellipse(a, y + h * (0.2 + hh * 0.5), 1.0, 1.7, 0.0, 0.0, TAU)
          c.fill()
        }
      } else {
        if (w > 14.0) {
          c.fillRect(x + 2.4, a - 0.4, 0.8, 0.8)
          c.fillRect(x + w - 3.2, a - 0.4, 0.8, 0.8)
        }
        if (w > 50.0) {
          var jx = x + w * (0.25 + hh * 0.5)
          c.fillStyle = 19243466752.0
          c.fillRect(jx, a - gap * 0.5, 0.7, gap)
          c.fillStyle = 30921722886.0
          c.fillRect(jx - 1.6, a - 0.4, 0.8, 0.8)
          c.fillRect(jx + 1.6, a - 0.4, 0.8, 0.8)
        }
        if ((hh > 0.7) && (w > 30.0)) {
          c.fillStyle = 20621169160.0
          c.beginPath()
          c.ellipse(x + w * (0.1 + hash(i + x) * 0.8), a, 1.8, 1.0, 0.0, 0.0, TAU)
          c.fill()
        }
      }
    }
    if ((h > 22.0) && (w > 22.0)) {
      for q in rng(0.0, 3.0) {
        var sx2 = x + w * (0.12 + hash(x + y + q * 3.3) * 0.76)
        var g = c.createLinearGradient(0.0, y, 0.0, y + h * 0.7)
        g.addColorStop(0.0, 10991705106.0)
        g.addColorStop(1.0, 2628626.0)
        c.fillStyle = g
        c.fillRect(sx2, y, 2.2 + hash(q + x) * 2.4, h * 0.7)
      }
    }
  }
  func win(_ x: Double, _ y: Double, _ w: Double, _ h: Double, _ trim: Double = 68718092222.0, _ o: Ent = Ent()) {
    _ = win0(x, y, w, h, trim, o)
    c.fillStyle = 20619198464.0
    c.fillRect(x, y, w, 1.6)
    c.fillStyle = shade(trim, -0.25)
    c.beginPath()
    c.moveTo(x - 3.0, y + h + 4.0)
    c.lineTo(x - 1.0, y + h + 4.0)
    c.lineTo(x - 3.0, y + h + 7.0)
    c.moveTo(x + w + 3.0, y + h + 4.0)
    c.lineTo(x + w + 1.0, y + h + 4.0)
    c.lineTo(x + w + 3.0, y + h + 7.0)
    c.fill()
    if ((((!(o.bars != 0.0) && !(o.plain != 0.0)) && !(o.curt != 0.0)) && (w >= 12.0)) && (hash(x * 2.3 + y) > 0.45)) {
      c.fillStyle = 58415696032.0
      c.fillRect(x, y + 1.6, w, h * 0.36)
      c.fillStyle = 54970049606.0
      c.fillRect(x, y + 1.6 + h * 0.36, w, 0.8)
      c.fillRect(x + w / 2.0 - 0.5, y + h * 0.36 + 2.0, 1.0, 2.4)
    }
    c.fillStyle = 27497857023.0
    c.fillRect(x + 1.0, y + h - 3.4, 2.6, 0.7)
    c.fillRect(x + 1.0, y + h - 3.4, 0.7, 2.4)
    if (o.box != 0.0) {
      c.fillStyle = 68708612642.0
      c.fillRect(x - 2.0, y + h + 3.6, w + 4.0, 3.4)
      c.fillStyle = 68707580474.0
      do {
        var q = 0.0
        while (q < w + 2.0) {
          c.fillRect(x - 1.0 + q, y + h + 1.2 + hash(q + x) * 1.4, 2.0, 2.6)
          q += 2.4
        }
      }
      do {
        var q = 1.0
        while (q < w) {
          c.fillStyle = [68716873006.0, 68718610506.0, 68717961456.0][trunc(q) % 3.0]
          c.fillRect(x + q, y + h + 0.8 + hash(q) * 1.2, 1.4, 1.4)
          q += 3.3
        }
      }
    }
  }
  func door(_ x: Double, _ w: Double, _ h: Double, _ col: Double = 68708612644.0, _ o: Ent = Ent()) {
    _ = door0(x, w, h, col, o)
    if (!(o.bat != 0.0) && !(o.open != 0.0)) {
      c.fillStyle = shade(col, 0.35)
      c.fillRect(x - 2.0, -h - 8.6, w + 4.0, 6.4)
      c.fillStyle = 68705466956.0
      c.fillRect(x, -h - 7.4, w, 4.0)
      c.fillStyle = 12381585407.0
      c.fillRect(x + 1.0, -h - 7.0, w * 0.4, 1.0)
      c.fillStyle = shade(col, 0.35)
      c.fillRect(x + w / 2.0 - 0.6, -h - 7.4, 1.2, 4.0)
      K.wins.append(Ent.mk { $0.x = x; $0.y = -h - 7.4; $0.w = w; $0.h = 4.0; $0.v = 0.6 })
      c.fillStyle = 68714801288.0
      c.fillRect(x - 3.4, -1.8, w + 6.8, 1.8)
      c.fillStyle = shade(col, -0.3)
      c.fillRect(x + w * 0.14, -h * 0.07 - 1.8, w * 0.72, 1.4)
      c.fillStyle = 68706515520.0
      c.fillRect(x + 0.8, -h * 0.82, 1.4, 2.2)
      c.fillRect(x + 0.8, -h * 0.22, 1.4, 2.2)
    } else if (o.bat != 0.0) {
      c.fillStyle = 68715847744.0
      for dx in [1.0, w - 2.2] {
        c.fillRect(x + dx, -h * 0.68, 1.2, 2.0)
        c.fillRect(x + dx, -h * 0.38, 1.2, 2.0)
      }
      c.fillStyle = 11005844630.0
      c.fillRect(x, -h, w, h * 0.26)
    }
  }
  func walk(_ w: Double) {
    _ = walk0(w)
    c.fillStyle = 30921722886.0
    do {
      var px = -w / 2.0 - 6.0
      while (px < w / 2.0 + 8.0) {
        c.fillRect(px + 0.2, -3.0, 0.8, 0.8)
        c.fillRect(px + 0.2, 2.0, 0.8, 0.8)
        px += 7.0
      }
    }
    c.fillStyle = 68712823382.0
    c.fillRect(-15.0, 4.4, 30.0, 2.6)
    c.fillStyle = 68709666872.0
    c.fillRect(-15.0, 6.6, 30.0, 1.2)
    c.fillStyle = 68707563560.0
    do {
      var px = -w / 2.0 - 6.0
      while (px < w / 2.0 + 8.0) {
        c.fillRect(px, 5.0, 3.0, 3.4)
        px += 22.0
      }
    }
    c.strokeStyle = 68710006600.0
    c.lineWidth = 0.9
    for ex in [-w / 2.0 - 10.0, w / 2.0 + 10.0] {
      for q in rng(0.0, 5.0) {
        var bxx = ex + (hash(ex + q) - 0.5) * 9.0
        c.beginPath()
        c.moveTo(bxx, 5.0)
        c.lineTo(bxx + (hash(q * 3.0 + ex) - 0.5) * 5.0, -2.0 - hash(q + ex * 2.0) * 6.0)
        c.stroke()
      }
    }
  }
  func sign(_ cx: Double, _ y: Double, _ w: Double, _ h: Double, _ txt: String, _ bg: Double, _ ink: Double, _ o: Ent = Ent()) {
    _ = sign0(cx, y, w, h, txt, bg, ink, o)
    if (w > 60.0) {
      c.fillStyle = rgba(ink, 0.7)
      for sx2 in [cx - w / 2.0 + 5.4, cx + w / 2.0 - 5.4] {
        c.save()
        c.translate(sx2, y + h / 2.0)
        c.rotate(Double.pi / 4.0)
        c.fillRect(-1.5, -1.5, 3.0, 3.0)
        c.restore()
      }
    }
    c.fillStyle = 11005853695.0
    c.fillRect(cx - w / 2.0, y, w, 1.2)
    c.fillStyle = 34361052166.0
    for sx2 in [cx - w / 2.0 + 1.6, cx + w / 2.0 - 2.4] {
      for sy2 in [y + 1.4, y + h - 2.2] {
        c.fillRect(sx2, sy2, 0.9, 0.9)
      }
    }
  }
  func cornice(_ x: Double, _ y: Double, _ w: Double, _ col: Double) {
    _ = cornice0(x, y, w, col)
    c.fillStyle = shade(col, -0.2)
    for __e67_90 in [[x - 4.0, 1.0], [x + w + 4.0, -1.0]] {
      let ex = __e67_90[0]
      let d2 = __e67_90[1]
      c.beginPath()
      c.moveTo(ex, y + 5.0)
      c.lineTo(ex + d2 * 6.0, y + 5.0)
      c.quadraticCurveTo(ex + d2 * 5.0, y + 12.0, ex, y + 13.0)
      c.fill()
    }
    c.fillStyle = 13757317119.0
    c.fillRect(x - 5.0, y - 3.0, w + 10.0, 0.9)
  }
  func porch(_ x: Double, _ w: Double, _ y: Double, _ col: Double, _ posts: [Double], _ o: Ent = Ent()) {
    _ = porch0(x, w, y, col, posts, o)
    if (o.stripe != 0.0) {
      do {
        var i = 0.0
        while (i * 10.0 < w) {
          c.fillStyle = ((i % 2.0 != 0.0) ? o.stripe : 68718553298.0)
          c.beginPath()
          c.arc(x + i * 10.0 + 5.0, y + 6.0, 4.6, 0.0, Double.pi)
          c.fill()
          i += 1.0
        }
      }
      c.fillStyle = 9613344768.0
      c.fillRect(x, y + 5.4, w, 1.0)
    } else {
      c.fillStyle = 10989076480.0
      do {
        var yy = y - 5.0
        while (yy < y + 3.0) {
          c.fillRect(x - 2.0, yy, w + 4.0, 0.6)
          yy += 2.6
        }
      }
      c.fillStyle = shade(col, 0.2)
      c.fillRect(x - 3.0, y + 2.6, w + 6.0, 0.8)
    }
  }
  func bench(_ x: Double) {
    c.fillStyle = 15116271616.0
    c.fillRect(x - 11.0, -0.6, 24.0, 1.4)
    c.fillStyle = 68709665328.0
    c.fillRect(x - 10.0, -9.0, 2.0, 9.0)
    c.fillRect(x + 9.0, -9.0, 2.0, 9.0)
    c.fillRect(x - 10.0, -18.0, 1.6, 9.0)
    c.fillRect(x + 9.4, -18.0, 1.6, 9.0)
    c.fillStyle = 68711770180.0
    c.fillRect(x - 11.0, -10.0, 23.0, 2.2)
    for q in rng(0.0, 3.0) {
      c.fillRect(x - 10.0, -18.0 + q * 2.7, 21.0, 1.7)
    }
  }
  func poster(_ x: Double, _ y: Double, _ big: Double = 0.0) {
    var w2 = ((big != 0.0) ? 9.0 : 7.4)
    var h2 = ((big != 0.0) ? 12.0 : 10.0)
    c.save()
    c.translate(x, y)
    c.rotate((hash(x + y) - 0.5) * 0.14)
    c.fillStyle = 17179869184.0
    c.fillRect(0.6, 0.8, w2, h2)
    c.fillStyle = 68717828278.0
    c.fillRect(0.0, 0.0, w2, h2)
    c.fillStyle = 68707561504.0
    c.fillRect(1.0, 1.0, w2 - 2.0, 1.6)
    c.fillStyle = 68711773272.0
    c.fillRect(1.6, 3.4, w2 - 3.2, h2 * 0.42)
    c.fillStyle = 68706511390.0
    c.beginPath()
    c.arc(w2 / 2.0, 3.4 + h2 * 0.18, 1.5, 0.0, TAU)
    c.fill()
    c.fillRect(w2 / 2.0 - 2.2, 3.4 + h2 * 0.26, 4.4, h2 * 0.16)
    c.fillStyle = 68707561504.0
    c.fillRect(1.4, h2 - 3.6, w2 - 2.8, 0.8)
    c.fillRect(2.0, h2 - 2.0, w2 - 4.0, 0.7)
    c.restore()
  }
  func sack(_ x: Double, _ s: Double = 1.0) {
    c.fillStyle = 15116271616.0
    c.beginPath()
    c.ellipse(x + 1.0, 0.0, 6.0 * s, 1.6, 0.0, 0.0, TAU)
    c.fill()
    c.fillStyle = 68715456632.0
    c.beginPath()
    c.moveTo(x - 5.0 * s, 0.0)
    c.quadraticCurveTo(x - 7.0 * s, -7.0 * s, x - 2.6 * s, -11.0 * s)
    c.lineTo(x + 2.6 * s, -11.0 * s)
    c.quadraticCurveTo(x + 7.0 * s, -7.0 * s, x + 5.0 * s, 0.0)
    c.fill()
    c.fillStyle = 68713745500.0
    c.fillRect(x - 2.6 * s, -12.6 * s, 5.2 * s, 2.0)
    c.fillStyle = 9613344768.0
    c.fillRect(x + 1.0 * s, -10.0 * s, 3.0 * s, 9.0 * s)
    c.fillStyle = 41227533342.0
    c.fillRect(x - 2.4 * s, -6.4 * s, 4.4 * s, 0.8)
    c.fillRect(x - 1.8 * s, -4.6 * s, 3.2 * s, 0.8)
  }
  func hay(_ x: Double, _ y: Double = 0.0) {
    c.fillStyle = 13740539904.0
    c.fillRect(x - 9.0, y, 19.0, 1.4)
    c.fillStyle = 68716967002.0
    c.fillRect(x - 9.0, y - 10.0, 18.0, 10.0)
    c.fillStyle = 34370254888.0
    for q in rng(0.0, 9.0) {
      c.fillRect(x - 8.0 + q * 2.0, y - 10.0, 0.7, 10.0)
    }
    c.fillStyle = 68711770682.0
    c.fillRect(x - 9.0, y - 7.4, 18.0, 0.8)
    c.fillRect(x - 9.0, y - 3.4, 18.0, 0.8)
    c.strokeStyle = 68717956218.0
    c.lineWidth = 0.6
    c.beginPath()
    for q in rng(0.0, 5.0) {
      c.moveTo(x - 8.0 + q * 4.0, y - 10.0)
      c.lineTo(x - 9.0 + q * 4.0 + hash(q + x) * 3.0, y - 12.4)
    }
    c.stroke()
  }
  func wheel(_ x: Double, _ r: Double = 11.0, _ lean: Double = 0.16) {
    c.save()
    c.translate(x, 0.0)
    c.fillStyle = 13740539904.0
    c.fillRect(-r * 0.7, -0.4, r * 1.5, 1.3)
    c.transform(1.0, 0.0, -lean, 1.0, 0.0, 0.0)
    c.strokeStyle = 68708614184.0
    c.lineWidth = 2.2
    c.beginPath()
    c.ellipse(0.0, -r, r * 0.82, r, 0.0, 0.0, TAU)
    c.stroke()
    c.strokeStyle = 68706515520.0
    c.lineWidth = 0.8
    c.beginPath()
    c.ellipse(0.0, -r, r * 0.82 + 1.2, r + 1.2, 0.0, 0.0, TAU)
    c.stroke()
    c.strokeStyle = 68710718010.0
    c.lineWidth = 1.2
    c.beginPath()
    for q in rng(0.0, 10.0) {
      var a = q * TAU / 10.0
      c.moveTo(0.0, -r)
      c.lineTo(cos(a) * r * 0.8, -r + sin(a) * r * 0.98)
    }
    c.stroke()
    c.fillStyle = 68706511390.0
    c.beginPath()
    c.arc(0.0, -r, 2.2, 0.0, TAU)
    c.fill()
    c.restore()
  }
  func broom(_ x: Double) {
    c.strokeStyle = 68712823376.0
    c.lineWidth = 1.2
    c.beginPath()
    c.moveTo(x, -4.0)
    c.lineTo(x + 5.0, -27.0)
    c.stroke()
    c.fillStyle = 68716505686.0
    c.beginPath()
    c.moveTo(x - 3.0, 0.0)
    c.lineTo(x + 2.0, 0.0)
    c.lineTo(x + 1.4, -6.0)
    c.lineTo(x - 1.6, -6.0)
    c.fill()
    c.fillStyle = 68711766570.0
    c.fillRect(x - 1.8, -6.6, 3.4, 1.0)
  }
  func planter(_ x: Double, _ s: Double = 1.0) {
    c.fillStyle = 13740539904.0
    c.fillRect(x - 4.5 * s, -0.4, 10.0 * s, 1.2)
    c.fillStyle = 68713731630.0
    c.beginPath()
    c.moveTo(x - 4.0 * s, -7.0 * s)
    c.lineTo(x + 4.0 * s, -7.0 * s)
    c.lineTo(x + 3.0 * s, 0.0)
    c.lineTo(x - 3.0 * s, 0.0)
    c.fill()
    c.fillStyle = 68715440698.0
    c.fillRect(x - 4.6 * s, -8.0 * s, 9.2 * s, 1.6 * s)
    c.fillStyle = 68707580474.0
    for q in rng(0.0, 6.0) {
      c.beginPath()
      c.ellipse(x + (q - 2.5) * 1.5 * s, -10.5 * s - hash(q + x) * 3.0 * s, 1.8 * s, 2.6 * s, (q - 2.5) * 0.25, 0.0, TAU)
      c.fill()
    }
    for q in rng(0.0, 4.0) {
      c.fillStyle = [68716873006.0, 68718610506.0, 68718487796.0, 68717935258.0][q]
      c.beginPath()
      c.arc(x + (q - 1.5) * 2.2 * s, -12.0 * s - hash(q * 3.0 + x) * 3.0 * s, 1.0 * s, 0.0, TAU)
      c.fill()
    }
  }
  func hang(_ x: Double, _ y: Double, _ txt: String, _ bg: Double, _ ink: Double, _ dir: Double = 1.0) {
    c.fillStyle = 68705724968.0
    c.fillRect(x, y, dir * 20.0, 1.6)
    c.strokeStyle = 68705724968.0
    c.lineWidth = 0.9
    c.beginPath()
    c.moveTo(x, y + 7.0)
    c.lineTo(x + dir * 9.0, y + 1.6)
    c.stroke()
    var bx2 = x + dir * 11.0 - 11.0
    c.strokeStyle = 68707568210.0
    c.lineWidth = 0.7
    c.beginPath()
    c.moveTo(bx2 + 3.0, y + 1.6)
    c.lineTo(bx2 + 3.0, y + 5.0)
    c.moveTo(bx2 + 19.0, y + 1.6)
    c.lineTo(bx2 + 19.0, y + 5.0)
    c.stroke()
    c.fillStyle = 17179869184.0
    c.fillRect(bx2 + 1.0, y + 6.0, 22.0, 9.4)
    c.fillStyle = shade(bg, -0.35)
    c.fillRect(bx2 - 0.8, y + 4.2, 23.6, 10.6)
    c.fillStyle = bg
    c.fillRect(bx2, y + 5.0, 22.0, 9.0)
    c.fillStyle = ink
    c.font = "5.4px " + FONT
    c.textAlign = "center"
    c.textBaseline = "middle"
    c.fillText(txt, bx2 + 11.0, y + 9.8)
  }
  func bunting(_ x0: Double, _ x1: Double, _ y: Double) {
    var n = max(2.0, jround((x1 - x0) / 26.0))
    for i in rng(0.0, n) {
      var a = x0 + i * (x1 - x0) / n
      var b2 = a + (x1 - x0) / n
      c.fillStyle = [68714771500.0, 68718553298.0, 68706063754.0][i % 3.0]
      c.beginPath()
      c.moveTo(a, y)
      c.quadraticCurveTo((a + b2) / 2.0, y + 13.0, b2, y)
      c.quadraticCurveTo((a + b2) / 2.0, y + 6.0, a, y)
      c.fill()
      c.fillStyle = 68718610506.0
      c.beginPath()
      c.arc(a, y, 1.4, 0.0, TAU)
      c.arc(b2, y, 1.4, 0.0, TAU)
      c.fill()
    }
  }
  func vane(_ x: Double, _ y: Double) {
    c.fillStyle = 68705724968.0
    c.fillRect(x - 0.5, y - 14.0, 1.0, 14.0)
    c.fillRect(x - 6.0, y - 10.0, 12.0, 0.9)
    c.beginPath()
    c.moveTo(x + 6.0, y - 12.0)
    c.lineTo(x + 10.0, y - 9.6)
    c.lineTo(x + 6.0, y - 7.4)
    c.fill()
    c.beginPath()
    c.moveTo(x - 6.0, y - 12.4)
    c.lineTo(x - 9.0, y - 12.4)
    c.lineTo(x - 8.0, y - 9.6)
    c.lineTo(x - 9.0, y - 7.0)
    c.lineTo(x - 6.0, y - 7.0)
    c.fill()
    c.beginPath()
    c.arc(x, y - 14.6, 1.5, 0.0, TAU)
    c.fill()
  }
  func stove(_ x: Double, _ y: Double, _ h2: Double = 16.0) {
    c.fillStyle = 68705725488.0
    c.fillRect(x - 2.0, y - h2, 4.0, h2)
    c.fillStyle = 11005853695.0
    c.fillRect(x - 2.0, y - h2, 1.0, h2)
    c.fillStyle = 68704541214.0
    c.beginPath()
    c.moveTo(x - 5.0, y - h2)
    c.lineTo(x, y - h2 - 4.4)
    c.lineTo(x + 5.0, y - h2)
    c.fill()
    c.fillRect(x - 3.0, y - 2.0, 6.0, 2.0)
    if !(K.chim !== NIL) {
      K.chim = Ent.mk { $0.x = x; $0.y = y - h2 - 6.0 }
    }
  }
  func trough(_ x: Double) {
    c.fillStyle = 15116271616.0
    c.fillRect(x - 13.0, -0.4, 28.0, 1.4)
    c.fillStyle = 68709667392.0
    c.fillRect(x - 13.0, -8.0, 26.0, 8.0)
    c.fillStyle = 68707563046.0
    c.fillRect(x - 13.0, -8.0, 26.0, 1.4)
    c.fillRect(x - 11.0, -1.4, 2.0, 1.4)
    c.fillRect(x + 9.0, -1.4, 2.0, 1.4)
    c.fillStyle = 68709686456.0
    c.fillRect(x - 11.6, -7.4, 23.2, 1.6)
    c.fillStyle = 27497857023.0
    c.fillRect(x - 8.0, -7.2, 6.0, 0.6)
  }
  func shoe(_ x: Double, _ y: Double) {
    c.strokeStyle = 68712108184.0
    c.lineWidth = 1.3
    c.beginPath()
    c.arc(x, y, 2.6, Double.pi * 0.2, Double.pi * 0.8, true)
    c.stroke()
  }
  func trunk(_ x: Double, _ w2: Double = 14.0, _ h2: Double = 9.0, _ col: Double = 68709661222.0) {
    c.fillStyle = 15116271616.0
    c.fillRect(x, -0.4, w2 + 1.4, 1.3)
    c.fillStyle = col
    c.fillRect(x, -h2, w2, h2)
    c.fillStyle = shade(col, 0.2)
    c.fillRect(x, -h2, w2, 1.6)
    c.fillStyle = 68715847744.0
    c.fillRect(x + 2.4, -h2, 1.2, h2)
    c.fillRect(x + w2 - 3.6, -h2, 1.2, h2)
    c.fillRect(x + w2 / 2.0 - 1.2, -h2 * 0.62, 2.4, 2.2)
  }
  func hedge(_ x: Double, _ w2: Double, _ h2: Double = 9.0) {
    c.fillStyle = 13740539904.0
    c.fillRect(x, -0.4, w2 + 1.0, 1.4)
    c.fillStyle = 68706855476.0
    c.beginPath()
    c.roundRect(x, -h2, w2, h2, 3.0)
    c.fill()
    for q in rng(0.0, w2 * 1.2) {
      c.fillStyle = ((hash(q + x) > 0.5) ? 34367646298.0 : 24043074068.0)
      c.fillRect(x + hash(q * 1.7 + x) * (w2 - 2.0), -h2 + 1.0 + hash(q * 2.9 + x) * (h2 - 3.0), 1.4, 1.4)
    }
  }
  func urn(_ x: Double) {
    c.fillStyle = 68716777408.0
    c.fillRect(x - 3.0, -6.0, 6.0, 6.0)
    c.fillRect(x - 4.0, -7.0, 8.0, 1.4)
    c.beginPath()
    c.moveTo(x - 3.4, -7.0)
    c.quadraticCurveTo(x - 5.0, -12.0, x - 2.4, -14.0)
    c.lineTo(x + 2.4, -14.0)
    c.quadraticCurveTo(x + 5.0, -12.0, x + 3.4, -7.0)
    c.fill()
    c.fillStyle = 10301210624.0
    c.fillRect(x + 0.6, -14.0, 2.4, 14.0)
    c.fillStyle = 68707580474.0
    c.beginPath()
    c.arc(x, -16.4, 3.6, 0.0, TAU)
    c.fill()
    c.fillStyle = 68716873006.0
    c.fillRect(x - 2.0, -18.6, 1.3, 1.3)
    c.fillRect(x + 1.0, -17.4, 1.3, 1.3)
  }
  var wins: [Ent] = []
  var glow: [Ent] = []
  var chim: Ent = NIL
  var mill: Ent = NIL
  var bell: Ent = NIL
  var perch: Double = 0.0
}
func bx(_ c: Ctx) -> Kit { return Kit(c) }
final class DETAIL_T {
  var K: DETAIL_T { return self }
  init() { }
  func hall(_ K: Kit, _ c: Ctx, _ l: Double, _ m: Ent) {
    if (l == 1.0) {
      K.sack(18.0, 0.8)
      K.trunk(-6.0, 12.0, 8.0)
      c.strokeStyle = 68706511906.0
      c.lineWidth = 1.2
      c.beginPath()
      c.moveTo(-14.0, 0.0)
      c.lineTo(-8.0, -17.0)
      c.lineTo(-2.0, 0.0)
      c.moveTo(-8.0, -17.0)
      c.lineTo(-8.0, -9.0)
      c.stroke()
      c.fillStyle = 68705724968.0
      c.beginPath()
      c.arc(-8.0, -7.0, 3.0, 0.0, Double.pi)
      c.fill()
      return
    }
    K.bunting(m.L + 8.0, m.R - 8.0, ((m.top > 80.0) ? -51.0 : -42.0))
    K.planter(-17.0, 0.9)
    K.planter(17.0, 0.9)
    K.bench(m.L + 26.0)
    var nx = m.R - 30.0
    c.fillStyle = 68708614192.0
    c.fillRect(nx - 9.0, -27.0, 18.0, 15.0)
    c.fillRect(nx - 8.0, -12.0, 1.6, 12.0)
    c.fillRect(nx + 6.4, -12.0, 1.6, 12.0)
    c.fillStyle = 68717828278.0
    c.fillRect(nx - 7.0, -25.4, 6.0, 7.4)
    c.fillRect(nx + 1.0, -25.0, 5.6, 5.0)
    c.fillRect(nx, -18.6, 6.4, 5.4)
    c.fillStyle = 68711773272.0
    for q in rng(0.0, 3.0) {
      c.fillRect(nx - 6.0, -24.0 + q * 1.8, 4.0, 0.6)
    }
    if (l >= 3.0) {
      K.vane(((l == 4.0) ? 0.0 : m.L + 16.0), ((l == 4.0) ? -m.h + 2.0 : -m.top))
    }
  }
  func store(_ K: Kit, _ c: Ctx, _ l: Double, _ m: Ent) {
    K.sack(m.L + 26.0)
    K.sack(m.L + 36.0, 0.85)
    K.sack(m.L + 31.0, 0.7)
    K.broom(m.R - 44.0)
    K.planter(m.R - 8.0, 0.85)
    K.hang(m.L + 2.0, -39.0, "GOODS", 68705798714.0, 68718485162.0)
    var px = m.L + 52.0
    c.fillStyle = 68710718010.0
    c.fillRect(px, -9.0, 22.0, 2.0)
    c.fillRect(px + 1.0, -7.0, 1.6, 7.0)
    c.fillRect(px + 19.4, -7.0, 1.6, 7.0)
    for q in rng(0.0, 8.0) {
      c.fillStyle = [68715820076.0, 68717420592.0, 68709685818.0][q % 3.0]
      c.beginPath()
      c.arc(px + 2.6 + q * 2.4, -10.6 - q % 2.0 * 1.6, 1.5, 0.0, TAU)
      c.fill()
    }
    K.poster(m.R - 40.0, -31.0)
    K.stove(m.R - 18.0, -m.top + 2.0, 13.0)
  }
  func sheriff(_ K: Kit, _ c: Ctx, _ l: Double, _ m: Ent) {
    K.poster(m.L + 29.0, -33.0, 1.0)
    K.poster(m.L + 40.0, -30.0)
    K.poster(m.L + 34.0, -20.0)
    K.bench(m.R - 34.0)
    K.hang(m.R - 2.0, -39.0, "JAIL", 68718092222.0, 68705203786.0, -1.0)
    c.fillStyle = 68708614192.0
    c.fillRect(m.R - 14.0, -25.0, 10.0, 2.0)
    for q in rng(0.0, 3.0) {
      c.fillStyle = 68708612642.0
      c.fillRect(m.R - 13.0 + q * 3.0, -24.0, 1.4, 5.0)
      c.fillStyle = 68705726004.0
      c.fillRect(m.R - 12.8 + q * 3.0, -34.0, 1.0, 11.0)
    }
    K.stove(m.L + 18.0, -m.top + 2.0, 13.0)
  }
  func saloon(_ K: Kit, _ c: Ctx, _ l: Double, _ m: Ent) {
    K.bench(m.L + 24.0)
    K.hang(m.R - 2.0, -40.0, "BEER 5c", 68718420670.0, 68711754530.0, -1.0)
    K.poster(m.L + 41.0, -32.0)
    K.stove(m.R - 20.0, -m.top + 2.0, 15.0)
    c.fillStyle = 68715847744.0
    c.beginPath()
    c.moveTo(m.R - 30.0, 0.0)
    c.lineTo(m.R - 27.0, -4.4)
    c.lineTo(m.R - 23.0, -4.4)
    c.lineTo(m.R - 20.0, 0.0)
    c.fill()
    c.fillStyle = 68711770656.0
    c.fillRect(m.R - 27.6, -5.2, 5.2, 1.0)
  }
  func smith(_ K: Kit, _ c: Ctx, _ l: Double, _ m: Ent) {
    K.shoe(m.R - 30.0, -40.0)
    K.shoe(m.R - 23.0, -40.0)
    K.shoe(m.R - 16.0, -40.0)
    K.wheel(m.R - 6.0, 10.0)
    K.trough(m.R + 20.0)
    c.fillStyle = 68704541214.0
    c.beginPath()
    c.ellipse(m.L + 8.0, 0.0, 9.0, 4.4, 0.0, Double.pi, 0.0)
    c.fill()
    c.fillStyle = 6895435775.0
    for q in rng(0.0, 6.0) {
      c.fillRect(m.L + 2.0 + q * 2.2, -2.0 - hash(q) * 2.0, 1.4, 1.2)
    }
    c.strokeStyle = 68706515520.0
    c.lineWidth = 1.0
    c.beginPath()
    c.moveTo(m.L + 50.0, -30.0)
    c.lineTo(m.L + 50.0, -20.0)
    c.moveTo(m.L + 53.0, -30.0)
    c.lineTo(m.L + 54.0, -21.0)
    c.moveTo(m.L + 56.0, -30.0)
    c.lineTo(m.L + 56.0, -19.0)
    c.stroke()
    c.fillStyle = 68708614192.0
    c.fillRect(m.L + 48.0, -31.4, 10.0, 1.6)
    K.hang(m.L + 2.0, -40.0, "IRON", 68705461794.0, 68717426784.0)
  }
  func bank(_ K: Kit, _ c: Ctx, _ l: Double, _ m: Ent) {
    for i in rng(0.0, 3.0) {
      c.fillStyle = ((i % 2.0 != 0.0) ? 68714605982.0 : 68716382392.0)
      c.fillRect(-17.0 - i * 3.0, -4.4 + i * 2.8, 34.0 + i * 6.0, 2.8)
    }
    K.urn(-22.0)
    K.urn(22.0)
    c.fillStyle = 68717953882.0
    c.beginPath()
    c.moveTo(-9.0, -m.top - 12.0)
    c.quadraticCurveTo(-3.0, -m.top - 17.0, 0.0, -m.top - 14.0)
    c.quadraticCurveTo(3.0, -m.top - 17.0, 9.0, -m.top - 12.0)
    c.quadraticCurveTo(3.0, -m.top - 13.0, 0.0, -m.top - 10.0)
    c.quadraticCurveTo(-3.0, -m.top - 13.0, -9.0, -m.top - 12.0)
    c.fill()
    c.fillStyle = 68718750934.0
    c.beginPath()
    c.arc(0.0, -40.0, 4.6, 0.0, TAU)
    c.fill()
    c.strokeStyle = 68706647110.0
    c.lineWidth = 0.8
    c.stroke()
    c.beginPath()
    c.moveTo(0.0, -40.0)
    c.lineTo(0.0, -43.4)
    c.moveTo(0.0, -40.0)
    c.lineTo(2.4, -39.0)
    c.stroke()
    K.lantern(-13.0, -36.0)
    K.lantern(13.0, -36.0)
  }
  func ranch(_ K: Kit, _ c: Ctx, _ l: Double, _ m: Ent) {
    K.hay(m.L - 16.0)
    K.hay(m.L - 34.0)
    K.hay(m.L - 25.0, -10.0)
    c.strokeStyle = 68708614184.0
    c.lineWidth = 1.1
    c.beginPath()
    c.moveTo(m.L - 4.0, 0.0)
    c.lineTo(m.L + 1.0, -26.0)
    c.moveTo(m.L, -22.0)
    c.lineTo(m.L - 1.4, -29.0)
    c.moveTo(m.L + 1.0, -26.0)
    c.lineTo(m.L + 1.4, -30.0)
    c.moveTo(m.L + 1.0, -26.0)
    c.lineTo(m.L + 3.4, -29.0)
    c.stroke()
    c.fillStyle = 68714806468.0
    for cx in [m.R - 8.0, m.R - 1.0] {
      c.fillRect(cx - 2.4, -9.0, 4.8, 9.0)
      c.fillRect(cx - 1.6, -11.4, 3.2, 2.4)
      c.fillStyle = 68712108184.0
      c.fillRect(cx + 0.8, -9.0, 1.6, 9.0)
      c.fillStyle = 68714806468.0
    }
    c.fillStyle = 68710718526.0
    for q in rng(0.0, 4.0) {
      c.fillRect(m.L - 74.0 + q * 14.0, -15.0, 2.4, 15.0)
    }
    c.fillRect(m.L - 76.0, -13.0, 44.0, 1.8)
    c.fillRect(m.L - 76.0, -7.0, 44.0, 1.8)
    c.fillStyle = 68708614192.0
    c.fillRect(-9.0, -m.top * 0.86, 2.0, 7.0)
    c.strokeStyle = 68716906656.0
    c.lineWidth = 0.7
    c.beginPath()
    c.moveTo(-8.0, -m.top * 0.86 + 7.0)
    c.lineTo(-8.0, -m.top * 0.58)
    c.stroke()
    K.vane(0.0, -m.top - 2.0)
  }
  func stable(_ K: Kit, _ c: Ctx, _ l: Double, _ m: Ent) {
    K.hay(m.R + 6.0 - 40.0)
    K.wheel(m.L - 8.0, 10.0, -0.16)
    K.trough(m.R + 18.0)
    K.shoe(0.0, -m.top + 22.0)
    c.fillStyle = 68710718526.0
    c.fillRect(m.L + 2.0, -13.0, 2.0, 13.0)
    c.fillRect(m.L + 22.0, -13.0, 2.0, 13.0)
    c.fillRect(m.L, -14.4, 26.0, 1.8)
    c.fillStyle = 68709659680.0
    c.beginPath()
    c.moveTo(m.L + 6.0, -14.0)
    c.quadraticCurveTo(m.L + 9.0, -20.0, m.L + 14.0, -19.0)
    c.quadraticCurveTo(m.L + 20.0, -20.0, m.L + 20.0, -14.0)
    c.lineTo(m.L + 17.0, -9.0)
    c.lineTo(m.L + 9.0, -9.0)
    c.fill()
    c.fillStyle = 68712108184.0
    c.fillRect(m.L + 12.0, -9.0, 1.0, 5.0)
    c.strokeStyle = 68712108184.0
    c.lineWidth = 0.9
    c.beginPath()
    c.arc(m.L + 12.5, -3.0, 1.8, 0.0, TAU)
    c.stroke()
    K.vane(0.0, -m.top - 18.0)
  }
  func church(_ K: Kit, _ c: Ctx, _ l: Double, _ m: Ent) {
    var gx = m.R + 8.0
    c.fillStyle = 68714803876.0
    for q in rng(0.0, 3.0) {
      var hx = gx + q * 13.0
      c.beginPath()
      c.moveTo(hx, 0.0)
      c.lineTo(hx, -8.0)
      c.quadraticCurveTo(hx + 3.2, -12.4, hx + 6.4, -8.0)
      c.lineTo(hx + 6.4, 0.0)
      c.fill()
      c.fillStyle = 12364808192.0
      c.fillRect(hx + 4.0, -9.0, 2.4, 9.0)
      c.fillStyle = 68714803876.0
    }
    c.fillStyle = 68709668422.0
    c.fillRect(gx + 40.0, -13.0, 1.8, 13.0)
    c.fillRect(gx + 36.6, -9.6, 8.6, 1.6)
    c.strokeStyle = 68705724968.0
    c.lineWidth = 0.9
    c.beginPath()
    for q in rng(0.0, 11.0 + 1.0) {
      c.moveTo(gx - 4.0 + q * 5.0, 2.0)
      c.lineTo(gx - 4.0 + q * 5.0, -6.4)
    }
    c.moveTo(gx - 4.0, -5.0)
    c.lineTo(gx + 51.0, -5.0)
    c.moveTo(gx - 4.0, -1.6)
    c.lineTo(gx + 51.0, -1.6)
    c.stroke()
    K.planter(m.L + 40.0, 0.8)
    c.strokeStyle = 68710006600.0
    c.lineWidth = 0.9
    for q in rng(0.0, 8.0) {
      c.beginPath()
      c.moveTo(gx + q * 6.0, 1.0)
      c.lineTo(gx + q * 6.0 + (hash(q) - 0.5) * 4.0, -4.0)
      c.stroke()
    }
  }
  func station(_ K: Kit, _ c: Ctx, _ l: Double, _ m: Ent) {
    K.trunk(m.L + 38.0, 15.0, 9.0)
    K.trunk(m.L + 41.0, 10.0, 6.0, 68706519642.0)
    c.save()
    c.translate(0.0, -9.0)
    K.trunk(m.L + 40.0, 11.0, 6.0, 68710717994.0)
    c.restore()
    K.bench(m.R - 60.0)
    K.sack(m.R - 36.0, 0.85)
    K.sack(m.R - 28.0, 0.75)
    c.fillStyle = 68705724968.0
    c.fillRect(-0.6, -m.top * 0.0 - 52.0, 1.2, 7.0)
    c.fillStyle = 68718750934.0
    c.beginPath()
    c.arc(0.0, -41.0, 5.4, 0.0, TAU)
    c.fill()
    c.strokeStyle = 68705724968.0
    c.lineWidth = 1.0
    c.stroke()
    c.lineWidth = 0.8
    c.beginPath()
    c.moveTo(0.0, -41.0)
    c.lineTo(0.0, -45.0)
    c.moveTo(0.0, -41.0)
    c.lineTo(2.8, -40.0)
    c.stroke()
    var bx2 = m.L + 68.0
    c.fillStyle = 68705466922.0
    c.fillRect(bx2, -33.0, 16.0, 13.0)
    c.fillStyle = 68717828278.0
    for q in rng(0.0, 4.0) {
      c.fillRect(bx2 + 1.6, -31.4 + q * 2.8, 12.8, 1.0)
    }
    var cx = m.R - 14.0
    c.fillStyle = 68709665328.0
    c.fillRect(cx - 12.0, -11.0, 22.0, 2.0)
    c.fillRect(cx - 12.0, -16.0, 1.6, 7.0)
    c.strokeStyle = 68709665328.0
    c.lineWidth = 1.2
    c.beginPath()
    c.moveTo(cx + 10.0, -10.0)
    c.lineTo(cx + 19.0, -17.0)
    c.stroke()
    c.strokeStyle = 68706511390.0
    c.lineWidth = 1.4
    c.beginPath()
    c.arc(cx - 3.0, -5.0, 4.6, 0.0, TAU)
    c.stroke()
    c.lineWidth = 0.7
    c.beginPath()
    for q in rng(0.0, 6.0) {
      c.moveTo(cx - 3.0, -5.0)
      c.lineTo(cx - 3.0 + cos(q * TAU / 6.0) * 4.6, -5.0 + sin(q * TAU / 6.0) * 4.6)
    }
    c.stroke()
    K.trunk(cx - 10.0, 9.0, 6.0, 68708608554.0)
  }
  func mansion(_ K: Kit, _ c: Ctx, _ l: Double, _ m: Ent) {
    K.hedge(m.L + 2.0, ((m.R - m.L > 150.0) ? 44.0 : 30.0), 9.0)
    K.hedge(m.R - ((m.R - m.L > 150.0) ? 46.0 : 32.0), ((m.R - m.L > 150.0) ? 44.0 : 30.0), 9.0)
    K.urn(-25.0)
    K.urn(25.0)
    for lx in [m.L - 12.0, m.R + 12.0] {
      c.fillStyle = 68704937516.0
      c.fillRect(lx - 1.0, -34.0, 2.0, 34.0)
      c.fillRect(lx - 2.6, -2.0, 5.2, 2.0)
      c.fillRect(lx - 3.0, -36.0, 6.0, 1.4)
      c.fillRect(lx - 2.4, -44.0, 4.8, 1.0)
      c.fillStyle = 68719470240.0
      c.fillRect(lx - 2.0, -43.0, 4.0, 7.0)
      K.glow.append(Ent.mk { $0.x = lx - 2.0; $0.y = -43.0; $0.w = 4.0; $0.h = 7.0; $0.lamp = 1.0 })
    }
    c.strokeStyle = 68704937516.0
    c.lineWidth = 0.8
    c.beginPath()
    for __e116_56 in [[m.L - 12.0, m.L + 2.0], [m.R - 2.0, m.R + 12.0]] {
      let a = __e116_56[0]
      let b2 = __e116_56[1]
      do {
        var px = a
        while (px <= b2) {
          c.moveTo(px, 0.0)
          c.lineTo(px, -9.0)
          px += 2.6
        }
      }
      c.moveTo(a, -7.4)
      c.lineTo(b2, -7.4)
      c.moveTo(a, -2.0)
      c.lineTo(b2, -2.0)
    }
    c.stroke()
    for q in rng(0.0, 9.0) {
      c.fillStyle = [68716873006.0, 68718487796.0, 68717935258.0][q % 3.0]
      c.fillRect(m.L + 5.0 + hash(q) * 36.0, -9.0 - hash(q * 3.0) * 2.0, 1.5, 1.5)
      c.fillRect(m.R - 42.0 + hash(q * 5.0) * 36.0, -9.0 - hash(q * 7.0) * 2.0, 1.5, 1.5)
    }
  }
  func towerW(_ K: Kit, _ c: Ctx, _ l: Double, _ m: Ent) {
    DETAIL.tower(K, c, l, m)
  }
  func towerE(_ K: Kit, _ c: Ctx, _ l: Double, _ m: Ent) {
    DETAIL.tower(K, c, l, m)
  }
  func tower(_ K: Kit, _ c: Ctx, _ l: Double, _ m: Ent) {
    K.barrel(-34.0, 0.8)
    c.strokeStyle = 68716906656.0
    c.lineWidth = 1.1
    for q in rng(0.0, 3.0) {
      c.beginPath()
      c.ellipse(30.0, -2.0 - q * 1.3, 5.0, 1.6, 0.0, 0.0, TAU)
      c.stroke()
    }
    c.fillStyle = 68709665328.0
    c.fillRect(-0.6, -m.h - 10.0, 1.2, 12.0)
    c.fillStyle = 68714771500.0
    c.beginPath()
    c.moveTo(0.6, -m.h - 10.0)
    c.lineTo(11.0, -m.h - 7.4)
    c.lineTo(0.6, -m.h - 4.6)
    c.fill()
    c.fillStyle = 68711774810.0
    for q in rng(0.0, 4.0) {
      c.beginPath()
      c.ellipse(-22.0 + q * 6.4, -m.h + 41.4 + 0.0, 3.6, 2.0, 0.0, 0.0, TAU)
      c.fill()
    }
  }
  func has(_ k: String) -> Bool { return ["hall", "store", "sheriff", "saloon", "smith", "bank", "ranch", "stable", "church", "station", "mansion", "towerW", "towerE", "tower"].contains(k) }
  func call(_ k: String, _ K: Kit, _ c: Ctx, _ l: Double, _ m: Ent) {
    switch k {
    case "hall": hall(K, c, l, m)
    case "store": store(K, c, l, m)
    case "sheriff": sheriff(K, c, l, m)
    case "saloon": saloon(K, c, l, m)
    case "smith": smith(K, c, l, m)
    case "bank": bank(K, c, l, m)
    case "ranch": ranch(K, c, l, m)
    case "stable": stable(K, c, l, m)
    case "church": church(K, c, l, m)
    case "station": station(K, c, l, m)
    case "mansion": mansion(K, c, l, m)
    case "towerW": towerW(K, c, l, m)
    case "towerE": towerE(K, c, l, m)
    case "tower": tower(K, c, l, m)
    default: break
    }
  }
}
let DETAIL = DETAIL_T()
func __unused() -> Double {
  return 0.0
}
final class PAINT_T {
  var K: PAINT_T { return self }
  init() { }
  func hall(_ K: Kit, _ c: Ctx, _ l: Double, _ tn: Double) -> Double {
    if (l == 1.0) {
      K.shadow(150.0)
      c.fillStyle = 68718026696.0
      c.beginPath()
      c.moveTo(-70.0, 0.0)
      c.lineTo(-34.0, -44.0)
      c.lineTo(2.0, 0.0)
      c.fill()
      c.fillStyle = 68715920802.0
      c.beginPath()
      c.moveTo(-34.0, -44.0)
      c.lineTo(2.0, 0.0)
      c.lineTo(-22.0, 0.0)
      c.fill()
      c.fillStyle = 68706511906.0
      c.beginPath()
      c.moveTo(-44.0, 0.0)
      c.lineTo(-34.0, -26.0)
      c.lineTo(-27.0, 0.0)
      c.fill()
      c.strokeStyle = 68708615730.0
      c.lineWidth = 1.0
      c.beginPath()
      c.moveTo(-34.0, -44.0)
      c.lineTo(-34.0, -50.0)
      c.moveTo(-70.0, 0.0)
      c.lineTo(-80.0, 4.0)
      c.moveTo(2.0, 0.0)
      c.lineTo(11.0, 4.0)
      c.stroke()
      c.fillStyle = 68709665328.0
      c.fillRect(58.0, -78.0, 2.6, 78.0)
      K.crate(24.0, 13.0)
      K.crate(38.0, 10.0)
      K.barrel(74.0, 0.8)
      return 80.0
    }
    var H = K.shop(Ent.mk { $0.w = [0.0, 0.0, 130.0, 160.0, 186.0][l]; $0.h = 50.0; $0.two = l >= 3.0; $0.wall = 68716972451.0; $0.trim = 68710718010.0; $0.roof = 68709726762.0; $0.parapet = ((l == 2.0) ? 0.0 : 14.0); $0.gable = 26.0; $0.crest = ((l == 4.0) ? 10.0 : 0.0); $0.porch = 1.0; $0.balcony = (l >= 3.0 ? 1.0 : 0.0); $0.posts = ((l >= 3.0) ? [4.0, 50.0, ((l == 4.0) ? 186.0 : 160.0) - 38.0, ((l == 4.0) ? 186.0 : 160.0) + 8.0] : [4.0, 138.0]); $0.upWins = ((l == 4.0) ? 5.0 : 3.0); $0.curt = 68713204282.0; $0.signTxt = "TOWN HALL"; $0.signW = ((l == 2.0) ? 80.0 : 96.0); $0.signY = ((l == 2.0) ? -48.0 : 0.0); $0.body = { (x, w, h1, _) in
      K.door(-9.0, 18.0, 30.0, 68709663272.0)
      K.win(x + 16.0, -34.0, 18.0, 22.0, 68710718010.0)
      K.win(-x - 34.0, -34.0, 18.0, 22.0, 68710718010.0)
      if (l >= 3.0) {
        K.lantern(-18.0, -40.0)
        K.lantern(18.0, -40.0)
      }
    } })
    if (l == 4.0) {
      c.fillStyle = 68716972451.0
      c.fillRect(-17.0, -H - 40.0, 34.0, 40.0)
      K.planks(-17.0, -H - 40.0, 34.0, 40.0, 68716972451.0)
      c.fillStyle = 68709726762.0
      c.beginPath()
      c.moveTo(-23.0, -H - 40.0)
      c.lineTo(0.0, -H - 66.0)
      c.lineTo(23.0, -H - 40.0)
      c.fill()
      c.fillStyle = 68718750934.0
      c.beginPath()
      c.arc(0.0, -H - 20.0, 11.0, 0.0, TAU)
      c.fill()
      c.strokeStyle = 68706511390.0
      c.lineWidth = 1.6
      c.stroke()
      c.beginPath()
      c.moveTo(0.0, -H - 20.0)
      c.lineTo(0.0, -H - 28.0)
      c.moveTo(0.0, -H - 20.0)
      c.lineTo(5.0, -H - 18.0)
      c.stroke()
      K.glow.append(Ent.mk { $0.x = -11.0; $0.y = -H - 31.0; $0.w = 22.0; $0.h = 22.0; $0.lamp = 1.0; $0.round = 1.0 })
      c.fillStyle = 68709665328.0
      c.fillRect(-1.0, -H - 92.0, 2.4, 28.0)
      return H + 92.0
    }
    c.fillStyle = 68709665328.0
    c.fillRect(((l == 2.0) ? 50.0 : -1.0), -H - ((l == 2.0) ? 4.0 : 34.0), 2.4, ((l == 2.0) ? 40.0 : 34.0))
    return H + ((l == 2.0) ? 40.0 : 36.0)
  }
  func store(_ K: Kit, _ c: Ctx, _ l: Double) -> Double {
    return K.shop(Ent.mk { $0.w = [0.0, 104.0, 128.0, 150.0][l]; $0.h = 46.0; $0.two = l == 3.0; $0.wall = 68711062150.0; $0.trim = 68718092222.0; $0.roof = 68713596218.0; $0.porch = 1.0; $0.stripe = 68714448956.0; $0.signTxt = ((l == 3.0) ? "GENERAL STORE" : "STORE"); $0.signBg = 68705798714.0; $0.signInk = 68718485162.0; $0.posts = [4.0, [0.0, 104.0, 128.0, 150.0][l] + 8.0]; $0.body = { (x, w, _, _) in
      K.door(-x - 26.0, 14.0, 28.0, 68708612644.0)
      K.win(x + 10.0, -33.0, w - 48.0, 22.0, 68718092222.0, Ent.mk { $0.plain = 1.0 })
      c.fillStyle = 68715907642.0
      for i in rng(0.0, 4.0) {
        c.fillRect(x + 14.0 + i * ((w - 56.0) / 4.0), -19.0, 7.0, 7.0)
      }
      c.fillStyle = 68711758378.0
      for i in rng(0.0, 3.0) {
        c.fillRect(x + 19.0 + i * ((w - 56.0) / 3.0), -28.0, 5.0, 8.0)
      }
      K.barrel(x - 2.0, 0.8)
      K.crate(-x - 8.0, 11.0)
      if (l > 1.0) {
        K.crate(-x + 2.0, 8.0)
      }
    } })
  }
  func sheriff(_ K: Kit, _ c: Ctx, _ l: Double) -> Double {
    return K.shop(Ent.mk { $0.w = [0.0, 98.0, 118.0, 140.0][l]; $0.h = 46.0; $0.two = l == 3.0; $0.wall = 68709220510.0; $0.trim = 68718092222.0; $0.roof = 68706059612.0; $0.porch = 1.0; $0.signTxt = "SHERIFF"; $0.signBg = 68718092222.0; $0.signInk = 68705203786.0; $0.posts = [4.0, [0.0, 98.0, 118.0, 140.0][l] + 8.0]; $0.stoneBase = (l > 1.0 ? 1.0 : 0.0); $0.upWins = 2.0; $0.body = { (x, w, _, _) in
      K.door(x + 12.0, 14.0, 28.0, 68707562532.0)
      K.win(x + 38.0, -34.0, w - 56.0, 20.0, 68718092222.0, Ent.mk { $0.bars = 1.0 })
      c.fillStyle = 68717953882.0
      c.beginPath()
      for i in rng(0.0, 10.0) {
        var a = i * Double.pi / 5.0 - Double.pi / 2.0
        var r = ((i % 2.0 != 0.0) ? 2.6 : 6.0)
        c.lineTo(x + 19.0 + cos(a) * r, -38.0 + sin(a) * r)
      }
      c.fill()
      K.lantern(x + 31.0, -40.0)
      c.fillStyle = 68709665328.0
      c.fillRect(-x - 12.0, -22.0, 10.0, 2.4)
      c.fillRect(-x - 11.0, -22.0, 2.0, 22.0)
      c.fillRect(-x - 5.0, -22.0, 2.0, 22.0)
    } })
  }
  func saloon(_ K: Kit, _ c: Ctx, _ l: Double) -> Double {
    var sw = [0.0, 124.0, 154.0, 180.0, 190.0][l]
    return K.shop(Ent.mk { $0.w = sw; $0.h = 48.0; $0.st = ((l >= 4.0) ? 3.0 : ((l >= 2.0) ? 2.0 : 1.0)); $0.wall = 68714261820.0; $0.trim = 68708939293.0; $0.roof = 68708939293.0; $0.porch = 1.0; $0.balcony = 1.0; $0.crest = ((l >= 3.0) ? 9.0 + (l - 3.0) * 3.0 : 0.0); $0.signTxt = ((l >= 4.0) ? "GRAND HOTEL" : "SALOON"); $0.signBg = 68718420670.0; $0.signInk = 68711754530.0; $0.signH = 14.0; $0.upWins = ((l >= 3.0) ? 4.0 : 3.0); $0.curt = 68711754554.0; $0.posts = [4.0, 46.0, sw - 34.0, sw + 8.0]; $0.body = { (x, w, _, _) in
      K.door(-9.0, 18.0, 30.0, 68710713898.0, Ent.mk { $0.bat = 1.0 })
      K.win(x + 14.0, -34.0, 22.0, 22.0, 68708939293.0, Ent.mk { $0.curt = 68711754554.0 })
      K.win(-x - 36.0, -34.0, 22.0, 22.0, 68708939293.0, Ent.mk { $0.curt = 68711754554.0 })
      K.lantern(-15.0, -40.0)
      K.lantern(15.0, -40.0)
      K.barrel(x + 2.0, 0.85)
      K.barrel(-x - 2.0, 0.85)
    } })
  }
  func smith(_ K: Kit, _ c: Ctx, _ l: Double) -> Double {
    var w = [0.0, 96.0, 112.0, 130.0][l]
    var H = K.shop(Ent.mk { $0.w = w; $0.h = 46.0; $0.two = false; $0.wall = 68709671512.0; $0.trim = 68716376176.0; $0.roof = 68706513968.0; $0.parapet = 14.0; $0.porch = (l > 1.0 ? 1.0 : 0.0); $0.signTxt = "GUNSMITH"; $0.signBg = 68705461794.0; $0.signInk = 68717426784.0; $0.posts = [4.0, w + 8.0]; $0.stoneBase = 1.0; $0.body = { (x, w, _, _) in
      K.door(x + 10.0, 30.0, 30.0, 68706511392.0, Ent.mk { $0.open = 1.0; $0.forge = 1.0 })
      c.fillStyle = 68705462830.0
      c.fillRect(x + 18.0, -9.0, 14.0, 3.0)
      c.fillRect(x + 22.0, -6.0, 6.0, 6.0)
      K.win(-x - 38.0, -34.0, 22.0, 18.0, 68716376176.0)
      c.fillStyle = 68707564074.0
      c.fillRect(-x - 40.0, -13.0, 26.0, 2.0)
      c.fillStyle = 68705726004.0
      for i in rng(0.0, 3.0) {
        c.fillRect(-x - 37.0 + i * 8.0, -12.0, 1.6, 9.0)
      }
    } })
    K.stone(-w / 2.0 + 6.0, -H - 20.0 - l * 6.0, 13.0, 22.0 + l * 6.0, 68708618826.0)
    c.fillStyle = 68706513968.0
    c.fillRect(-w / 2.0 + 4.0, -H - 23.0 - l * 6.0, 17.0, 4.0)
    K.chim = Ent.mk { $0.x = -w / 2.0 + 12.0; $0.y = -H - 24.0 - l * 6.0 }
    return H + 26.0
  }
  func bank(_ K: Kit, _ c: Ctx, _ l: Double) -> Double {
    var w = [0.0, 110.0, 130.0, 150.0][l]
    K.shadow(w)
    var H = ((l == 3.0) ? 92.0 : ((l == 2.0) ? 64.0 : 52.0))
    K.stone(-w / 2.0, -H, w, H, 68715922100.0)
    c.fillStyle = 68714605982.0
    c.fillRect(-w / 2.0 - 4.0, -H - 7.0, w + 8.0, 7.0)
    c.fillStyle = 68717435596.0
    c.fillRect(-w / 2.0 - 6.0, -H - 10.0, w + 12.0, 4.0)
    c.fillStyle = 68715132326.0
    c.beginPath()
    c.moveTo(-w / 2.0 - 6.0, -H - 10.0)
    c.lineTo(0.0, -H - 32.0)
    c.lineTo(w / 2.0 + 6.0, -H - 10.0)
    c.fill()
    c.strokeStyle = 68712106106.0
    c.lineWidth = 1.5
    c.stroke()
    K.sign(0.0, -H - 5.0, w * 0.5, 11.0, "BANK", 68706647110.0, 68717953882.0)
    var n = l + 1.0
    for i in rng(0.0, n + 1.0) {
      var px = -w / 2.0 + 8.0 + i * (w - 16.0) / n
      c.fillStyle = 68717830354.0
      c.fillRect(px - 4.0, -H + 4.0, 8.0, H - 8.0)
      c.fillStyle = 10989076480.0
      c.fillRect(px + 1.5, -H + 4.0, 2.5, H - 8.0)
      c.fillStyle = 68716513979.0
      c.fillRect(px - 5.5, -H + 2.0, 11.0, 3.0)
      c.fillRect(px - 5.5, -7.0, 11.0, 3.0)
    }
    K.door(-8.0, 16.0, 30.0, 68706643492.0)
    for i in rng(0.0, n) {
      var px = -w / 2.0 + 8.0 + (i + 0.5) * (w - 16.0) / n
      if (abs(px) > 14.0) {
        K.win(px - 7.0, -36.0, 14.0, 20.0, 68707568210.0, Ent.mk { $0.bars = 1.0 })
      }
      if (l == 3.0) {
        K.win(px - 7.0, -H + 14.0, 14.0, 20.0, 68707568210.0)
      }
    }
    K.planks(-w / 2.0 - 8.0, -4.0, w + 16.0, 8.0, 68713750676.0, true, 9.0)
    return H + 34.0
  }
  func ranch(_ K: Kit, _ c: Ctx, _ l: Double) -> Double {
    var w = [0.0, 120.0, 150.0, 170.0][l]
    var H = [0.0, 54.0, 64.0, 72.0][l]
    var x = -w / 2.0 - 10.0
    K.shadow(w)
    K.planks(x, -H * 0.62, w, H * 0.62, 68712941110.0, true, 7.0)
    c.fillStyle = 68712941110.0
    c.beginPath()
    c.moveTo(x, -H * 0.62)
    c.lineTo(x + w * 0.14, -H * 0.9)
    c.lineTo(x + w * 0.5, -H * 1.08)
    c.lineTo(x + w * 0.86, -H * 0.9)
    c.lineTo(x + w, -H * 0.62)
    c.fill()
    c.fillStyle = 68707560484.0
    c.beginPath()
    c.moveTo(x - 6.0, -H * 0.6)
    c.lineTo(x + w * 0.12, -H * 0.93)
    c.lineTo(x + w * 0.5, -H * 1.13)
    c.lineTo(x + w * 0.88, -H * 0.93)
    c.lineTo(x + w + 6.0, -H * 0.6)
    c.lineTo(x + w + 2.0, -H * 0.57)
    c.lineTo(x + w * 0.86, -H * 0.86)
    c.lineTo(x + w * 0.5, -H * 1.04)
    c.lineTo(x + w * 0.14, -H * 0.86)
    c.lineTo(x - 2.0, -H * 0.57)
    c.fill()
    var dw = w * 0.34
    c.fillStyle = 68705458708.0
    c.fillRect(x + w / 2.0 - dw / 2.0, -H * 0.56, dw, H * 0.56)
    c.fillStyle = 68718092222.0
    c.lineWidth = 2.0
    c.strokeStyle = 68718092222.0
    for s in [-1.0, 1.0] {
      var dx = x + w / 2.0 + s * dw * 0.5 - ((s > 0.0) ? -2.0 : dw * 0.42 + 2.0)
      c.fillStyle = 68714254912.0
      c.fillRect(dx, -H * 0.56, dw * 0.42, H * 0.56)
      c.strokeRect(dx + 1.0, -H * 0.56 + 1.0, dw * 0.42 - 2.0, H * 0.56 - 2.0)
      c.beginPath()
      c.moveTo(dx + 1.0, -H * 0.56 + 1.0)
      c.lineTo(dx + dw * 0.42 - 1.0, -1.0)
      c.moveTo(dx + dw * 0.42 - 1.0, -H * 0.56 + 1.0)
      c.lineTo(dx + 1.0, -1.0)
      c.stroke()
    }
    K.glow.append(Ent.mk { $0.x = x + w / 2.0 - dw * 0.08; $0.y = -H * 0.56; $0.w = dw * 0.16; $0.h = H * 0.56; $0.door = 1.0 })
    c.fillStyle = 68705458708.0
    c.fillRect(x + w / 2.0 - 8.0, -H * 0.9, 16.0, 13.0)
    c.strokeRect(x + w / 2.0 - 8.0, -H * 0.9, 16.0, 13.0)
    c.fillStyle = 68716967002.0
    c.fillRect(x + w / 2.0 - 6.0, -H * 0.9 + 7.0, 12.0, 6.0)
    c.fillStyle = 68716967002.0
    c.beginPath()
    c.ellipse(x + w + 16.0, -8.0, 15.0, 9.0, 0.0, 0.0, TAU)
    c.fill()
    c.strokeStyle = 68714269242.0
    c.lineWidth = 1.0
    for i in rng(0.0, 4.0) {
      c.beginPath()
      c.ellipse(x + w + 16.0, -8.0, 15.0 - i * 3.5, 9.0, 0.0, 0.0, TAU)
      c.stroke()
    }
    if (l == 3.0) {
      var mx = x + w + 52.0
      c.strokeStyle = 68708615730.0
      c.lineWidth = 2.0
      c.beginPath()
      c.moveTo(mx - 10.0, 0.0)
      c.lineTo(mx - 2.0, -86.0)
      c.moveTo(mx + 10.0, 0.0)
      c.lineTo(mx + 2.0, -86.0)
      c.moveTo(mx - 8.0, -22.0)
      c.lineTo(mx + 6.0, -46.0)
      c.moveTo(mx + 8.0, -22.0)
      c.lineTo(mx - 6.0, -46.0)
      c.stroke()
      K.mill = Ent.mk { $0.x = mx; $0.y = -88.0 }
    }
    return H * 1.13 + 4.0
  }
  func stable(_ K: Kit, _ c: Ctx, _ l: Double) -> Double {
    var w = [0.0, 140.0, 170.0][l]
    var H = ((l == 2.0) ? 56.0 : 46.0)
    var x = -w / 2.0
    K.shadow(w)
    K.planks(x, -H, w, H, 68713601588.0, true, 7.0)
    c.fillStyle = 68708216862.0
    c.beginPath()
    c.moveTo(x - 8.0, -H + 2.0)
    c.lineTo(x + w * 0.5, -H - 22.0)
    c.lineTo(x + w + 8.0, -H + 2.0)
    c.lineTo(x + w + 8.0, -H + 7.0)
    c.lineTo(x + w * 0.5, -H - 15.0)
    c.lineTo(x - 8.0, -H + 7.0)
    c.fill()
    c.fillStyle = 68713601588.0
    c.beginPath()
    c.moveTo(x, -H + 2.0)
    c.lineTo(x + w * 0.5, -H - 16.0)
    c.lineTo(x + w, -H + 2.0)
    c.fill()
    K.sign(0.0, -H + 4.0, 54.0, 11.0, "LIVERY", 68718092222.0, 68708608540.0)
    var n = ((l == 2.0) ? 4.0 : 3.0)
    for i in rng(0.0, n) {
      var px = x + 10.0 + i * (w - 20.0) / n
      var dw = (w - 20.0) / n - 8.0
      c.fillStyle = 68704933391.0
      c.fillRect(px, -32.0, dw, 32.0)
      c.fillStyle = 68711762474.0
      c.fillRect(px, -15.0, dw, 15.0)
      c.strokeStyle = 68718092222.0
      c.lineWidth = 1.4
      c.strokeRect(px + 0.7, -15.0, dw - 1.4, 14.3)
      c.beginPath()
      c.moveTo(px, -15.0)
      c.lineTo(px + dw, 0.0)
      c.moveTo(px + dw, -15.0)
      c.lineTo(px, 0.0)
      c.stroke()
      if (i % 2.0 == 0.0) {
        c.fillStyle = 68709664304.0
        c.beginPath()
        c.ellipse(px + dw * 0.5, -21.0, 4.5, 7.0, 0.3, 0.0, TAU)
        c.fill()
        c.fillStyle = 68705458706.0
        c.fillRect(px + dw * 0.5 - 5.0, -28.0, 3.0, 4.0)
      }
      K.glow.append(Ent.mk { $0.x = px; $0.y = -32.0; $0.w = dw; $0.h = 16.0; $0.door = 1.0 })
    }
    c.fillStyle = 68709669450.0
    c.fillRect(x + w + 6.0, -9.0, 26.0, 9.0)
    c.fillStyle = 68710740176.0
    c.fillRect(x + w + 8.0, -8.0, 22.0, 2.5)
    return H + 24.0
  }
  func church(_ K: Kit, _ c: Ctx, _ l: Double) -> Double {
    var w = ((l == 2.0) ? 120.0 : 100.0)
    var x = -w / 2.0 + 12.0
    var H = 54.0
    K.shadow(w)
    K.planks(x, -H, w - 24.0, H, 68718422232.0)
    c.fillStyle = 68708616768.0
    c.beginPath()
    c.moveTo(x - 6.0, -H)
    c.lineTo(x + (w - 24.0) / 2.0, -H - 30.0)
    c.lineTo(x + w - 18.0, -H)
    c.fill()
    c.fillStyle = 68718422232.0
    c.beginPath()
    c.moveTo(x + 3.0, -H)
    c.lineTo(x + (w - 24.0) / 2.0, -H - 23.0)
    c.lineTo(x + w - 27.0, -H)
    c.fill()
    for i in rng(0.0, 2.0) {
      var px = x + (w - 24.0) * ((i != 0.0) ? 0.75 : 0.25) - 6.0
      c.fillStyle = 68711774822.0
      c.beginPath()
      c.moveTo(px - 1.5, -14.0)
      c.lineTo(px - 1.5, -36.0)
      c.quadraticCurveTo(px + 6.0, -47.0, px + 13.5, -36.0)
      c.lineTo(px + 13.5, -14.0)
      c.fill()
      c.fillStyle = 68706523256.0
      c.beginPath()
      c.moveTo(px, -15.0)
      c.lineTo(px, -36.0)
      c.quadraticCurveTo(px + 6.0, -45.0, px + 12.0, -36.0)
      c.lineTo(px + 12.0, -15.0)
      c.fill()
      c.fillStyle = 68714254394.0
      c.fillRect(px, -30.0, 12.0, 3.0)
      c.fillStyle = 68716900432.0
      c.fillRect(px, -24.0, 12.0, 3.0)
      K.wins.append(Ent.mk { $0.x = px; $0.y = -38.0; $0.w = 12.0; $0.h = 23.0; $0.v = 0.9 })
    }
    var tw = 30.0
    var tx = -w / 2.0 - 6.0
    var th = ((l == 2.0) ? 120.0 : 92.0)
    K.planks(tx, -th, tw, th, 68718751456.0)
    c.fillStyle = 68704933903.0
    c.fillRect(tx + 7.0, -th + 8.0, 16.0, 18.0)
    c.fillStyle = 68715847744.0
    c.beginPath()
    c.moveTo(tx + 10.0, -th + 22.0)
    c.quadraticCurveTo(tx + 15.0, -th + 6.0, tx + 20.0, -th + 22.0)
    c.fill()
    K.bell = Ent.mk { $0.x = tx + 15.0; $0.y = -th + 17.0 }
    c.fillStyle = 68708616768.0
    c.beginPath()
    c.moveTo(tx - 5.0, -th)
    c.lineTo(tx + tw / 2.0, -th - ((l == 2.0) ? 52.0 : 38.0))
    c.lineTo(tx + tw + 5.0, -th)
    c.fill()
    c.fillStyle = 68717959584.0
    c.fillRect(tx + tw / 2.0 - 1.0, -th - ((l == 2.0) ? 66.0 : 52.0), 2.0, 16.0)
    c.fillRect(tx + tw / 2.0 - 5.0, -th - ((l == 2.0) ? 61.0 : 47.0), 10.0, 2.0)
    K.door(tx + 6.0, 18.0, 28.0, 68709665328.0)
    c.fillStyle = 68718422232.0
    c.beginPath()
    c.arc(tx + 15.0, -44.0, 7.0, 0.0, TAU)
    c.fill()
    c.fillStyle = 68706523256.0
    c.beginPath()
    c.arc(tx + 15.0, -44.0, 5.0, 0.0, TAU)
    c.fill()
    K.wins.append(Ent.mk { $0.x = tx + 10.0; $0.y = -49.0; $0.w = 10.0; $0.h = 10.0; $0.v = 0.9 })
    K.walk(w - 10.0)
    return th + ((l == 2.0) ? 68.0 : 54.0)
  }
  func mansion(_ K: Kit, _ c: Ctx, _ l: Double) -> Double {
    var w = [0.0, 150.0, 170.0, 190.0][l]
    var x = -w / 2.0
    var fh = 46.0
    var H = ((l >= 2.0) ? fh * 2.0 - 2.0 : fh)
    var BR = 68712811064.0
    var TR = 68718553816.0
    var SL = 68706649684.0
    K.shadow(w)
    K.stone(x, -H, w, H, BR)
    c.fillStyle = TR
    for qx in [x, -x - 7.0] {
      do {
        var yy = -H + 2.0
        while (yy < (-3.0)) {
          c.fillRect(qx + ((trunc(yy / 9.0) % 2.0 != 0.0) ? 0.0 : 1.5), yy, 5.5, 6.4)
          yy += 9.0
        }
      }
    }
    K.stone(x - 2.0, -6.0, w + 4.0, 6.0, 68714605982.0)
    c.fillStyle = TR
    c.fillRect(x - 3.0, -H - 3.0, w + 6.0, 4.5)
    c.fillStyle = 13740539904.0
    c.fillRect(x, -H + 1.5, w, 2.0)
    if (l >= 2.0) {
      c.fillStyle = TR
      c.fillRect(x, -fh - 1.0, w, 3.0)
    }
    var cols = ((l == 1.0) ? 4.0 : 6.0)
    func tall(_ wx: Double, _ wy: Double, _ ww: Double, _ wh: Double) {
      K.win(wx, wy, ww, wh, TR, Ent.mk { $0.curt = 68709654576.0 })
      c.fillStyle = 68705798714.0
      c.fillRect(wx - 6.5, wy - 1.0, 4.0, wh + 2.0)
      c.fillRect(wx + ww + 2.5, wy - 1.0, 4.0, wh + 2.0)
      c.fillStyle = TR
      c.beginPath()
      c.moveTo(wx - 4.0, wy - 3.0)
      c.lineTo(wx + ww / 2.0, wy - 8.0)
      c.lineTo(wx + ww + 4.0, wy - 3.0)
      c.fill()
    }
    for f in rng(0.0, ((l >= 2.0) ? 2.0 : 1.0)) {
      var fy = -f * (fh - 2.0)
      var n = ((l == 1.0) ? 4.0 : ((l == 2.0) ? 4.0 : 6.0))
      for i in rng(0.0, n) {
        var wx = x + 14.0 + i * (w - 28.0 - 12.0) / (n - 1.0)
        if ((f == 0.0) && (abs(wx + 6.0) < 17.0)) {
          continue
        }
        tall(wx, fy - 36.0, 12.0, 24.0)
      }
    }
    K.door(-10.0, 20.0, 31.0, 68706642464.0)
    c.fillStyle = 68716900448.0
    c.beginPath()
    c.arc(0.0, -31.0, 10.0, Double.pi, 0.0)
    c.fill()
    c.fillStyle = 68706059610.0
    c.beginPath()
    c.arc(0.0, -31.0, 8.0, Double.pi, 0.0)
    c.fill()
    c.strokeStyle = TR
    c.lineWidth = 1.0
    c.beginPath()
    for a in rng(1.0, 4.0) {
      c.moveTo(0.0, -31.0)
      c.lineTo(cos(Double.pi + a * Double.pi / 4.0) * 8.0, -31.0 + sin(Double.pi + a * Double.pi / 4.0) * 8.0)
    }
    c.stroke()
    K.wins.append(Ent.mk { $0.x = -8.0; $0.y = -39.0; $0.w = 16.0; $0.h = 8.0; $0.v = 0.9 })
    var pw = w * ((l == 1.0) ? 0.62 : 0.78)
    var px = -pw / 2.0
    c.fillStyle = 17867735040.0
    c.fillRect(px, -fh + 11.0, pw, 13.0)
    if (l >= 2.0) {
      c.fillStyle = TR
      c.fillRect(px - 4.0, -fh + 3.0, pw + 8.0, 4.4)
      K.rail(px - 3.0, pw + 6.0, -fh + 3.0, TR)
    } else {
      c.fillStyle = SL
      c.beginPath()
      c.moveTo(px + 6.0, -fh + 1.0)
      c.lineTo(px + pw - 6.0, -fh + 1.0)
      c.lineTo(px + pw + 4.0, -fh + 10.0)
      c.lineTo(px - 4.0, -fh + 10.0)
      c.fill()
    }
    c.fillStyle = TR
    c.fillRect(px - 4.0, -fh + 7.4, pw + 8.0, 3.6)
    for i in rng(0.0, cols) {
      var cx = px + 3.0 + i * (pw - 6.0) / (cols - 1.0)
      if (abs(cx) < 9.0) {
        continue
      }
      c.fillStyle = TR
      c.fillRect(cx - 2.2, -fh + 11.0, 4.4, fh - 17.0)
      c.fillStyle = 10301210624.0
      c.fillRect(cx + 0.6, -fh + 11.0, 1.6, fh - 17.0)
      c.fillStyle = 68717566662.0
      c.fillRect(cx - 3.4, -fh + 11.0, 6.8, 2.4)
      c.fillRect(cx - 3.4, -8.4, 6.8, 2.4)
    }
    K.stone(px - 6.0, -6.0, pw + 12.0, 6.0, 68715922100.0)
    for i in rng(0.0, 3.0) {
      c.fillStyle = ((i % 2.0 != 0.0) ? 68714605982.0 : 68715922100.0)
      c.fillRect(-16.0 - i * 3.0, -4.0 + i * 2.6, 32.0 + i * 6.0, 2.6)
    }
    K.lantern(-15.0, -40.0)
    K.lantern(15.0, -40.0)
    var top = H + 4.0
    if (l < 3.0) {
      c.fillStyle = SL
      c.beginPath()
      c.moveTo(x - 7.0, -H - 2.0)
      c.lineTo(x + w * 0.16, -H - 24.0)
      c.lineTo(-x - w * 0.16, -H - 24.0)
      c.lineTo(-x + 7.0, -H - 2.0)
      c.fill()
      c.fillStyle = 10989076480.0
      do {
        var px2 = x
        while (px2 < (-x)) {
          c.fillRect(px2, -H - 24.0, 0.9, 22.0)
          px2 += 9.0
        }
      }
      c.fillStyle = 5519704063.0
      c.fillRect(x + w * 0.16, -H - 24.0, w * 0.68, 2.0)
      top = H + 24.0
    } else {
      var mh = 40.0
      c.fillStyle = SL
      c.beginPath()
      c.moveTo(x - 6.0, -H - 2.0)
      c.lineTo(x + 7.0, -H - mh)
      c.lineTo(-x - 7.0, -H - mh)
      c.lineTo(-x + 6.0, -H - 2.0)
      c.fill()
      c.fillStyle = 12364808192.0
      do {
        var yy = -H - mh + 5.0
        while (yy < -H - 3.0) {
          c.fillRect(x - 4.0, yy, w + 8.0, 0.9)
          yy += 5.0
        }
      }
      c.fillStyle = 4831838207.0
      do {
        var px2 = x
        while (px2 < (-x)) {
          c.fillRect(px2, -H - mh, 0.8, mh - 2.0)
          px2 += 7.0
        }
      }
      for i in rng(0.0, 5.0) {
        var dx = x + 22.0 + i * (w - 44.0 - 13.0) / 4.0
        c.fillStyle = TR
        c.beginPath()
        c.moveTo(dx - 3.0, -H - 6.0)
        c.lineTo(dx - 3.0, -H - 24.0)
        c.quadraticCurveTo(dx + 6.5, -H - 36.0, dx + 16.0, -H - 24.0)
        c.lineTo(dx + 16.0, -H - 6.0)
        c.fill()
        c.fillStyle = 68706059610.0
        c.beginPath()
        c.moveTo(dx, -H - 8.0)
        c.lineTo(dx, -H - 23.0)
        c.quadraticCurveTo(dx + 6.5, -H - 32.0, dx + 13.0, -H - 23.0)
        c.lineTo(dx + 13.0, -H - 8.0)
        c.fill()
        c.fillStyle = TR
        c.fillRect(dx + 5.8, -H - 28.0, 1.4, 20.0)
        c.fillRect(dx, -H - 17.0, 13.0, 1.4)
        K.wins.append(Ent.mk { $0.x = dx; $0.y = -H - 25.0; $0.w = 13.0; $0.h = 17.0; $0.v = 0.3 + i * 0.15 })
      }
      c.fillStyle = TR
      c.fillRect(x + 4.0, -H - mh - 3.0, w - 8.0, 3.6)
      c.strokeStyle = 68704937516.0
      c.lineWidth = 1.0
      c.beginPath()
      do {
        var px2 = x + 8.0
        while (px2 < -x - 8.0) {
          c.moveTo(px2, -H - mh - 3.0)
          c.lineTo(px2, -H - mh - 10.0)
          c.moveTo(px2 - 2.0, -H - mh - 8.0)
          c.lineTo(px2, -H - mh - 11.0)
          c.lineTo(px2 + 2.0, -H - mh - 8.0)
          px2 += 6.0
        }
      }
      c.moveTo(x + 8.0, -H - mh - 7.0)
      c.lineTo(-x - 8.0, -H - mh - 7.0)
      c.stroke()
      K.planks(-15.0, -H - mh - 34.0, 30.0, 32.0, 68718422232.0)
      c.fillStyle = SL
      c.beginPath()
      c.moveTo(-20.0, -H - mh - 34.0)
      c.quadraticCurveTo(-14.0, -H - mh - 52.0, 0.0, -H - mh - 58.0)
      c.quadraticCurveTo(14.0, -H - mh - 52.0, 20.0, -H - mh - 34.0)
      c.fill()
      K.win(-6.0, -H - mh - 28.0, 12.0, 18.0, TR)
      c.fillStyle = 68709665328.0
      c.fillRect(-1.0, -H - mh - 80.0, 2.2, 24.0)
      top = H + mh + 80.0
    }
    for cx in [x + w * 0.2, -x - w * 0.2 - 10.0] {
      K.stone(cx, -top + ((l < 3.0) ? -2.0 : 44.0), 10.0, ((l < 3.0) ? 22.0 : 30.0), 68711759920.0)
      c.fillStyle = 68708608544.0
      c.fillRect(cx - 1.5, -top + ((l < 3.0) ? -5.0 : 41.0), 13.0, 3.4)
    }
    K.chim = Ent.mk { $0.x = x + w * 0.2 + 5.0; $0.y = -top + ((l < 3.0) ? -6.0 : 40.0) }
    K.walk(w)
    return top + ((l < 3.0) ? 8.0 : 0.0)
  }
  func station(_ K: Kit, _ c: Ctx, _ l: Double, _ tn: Double) -> Double {
    var w = [0.0, 170.0, 200.0, 230.0][l]
    var x = -w / 2.0
    var H = 44.0
    K.shadow(w)
    K.planks(x + 14.0, -H, w - 28.0, H, 68715847770.0)
    c.fillStyle = 68708612642.0
    c.fillRect(x + 14.0, -H, 3.5, H)
    c.fillRect(-x - 17.5, -H, 3.5, H)
    c.fillRect(x + 14.0, -16.0, w - 28.0, 2.5)
    c.fillStyle = 68710708264.0
    c.beginPath()
    c.moveTo(x - 12.0, -H + 6.0)
    c.lineTo(x + 18.0, -H - 18.0)
    c.lineTo(-x - 18.0, -H - 18.0)
    c.lineTo(-x + 12.0, -H + 6.0)
    c.fill()
    c.fillStyle = 12364808192.0
    do {
      var px = x - 6.0
      while (px < -x + 8.0) {
        c.fillRect(px, -H - 18.0, 1.0, 24.0)
        px += 8.0
      }
    }
    c.fillStyle = 68708608544.0
    c.fillRect(x - 12.0, -H + 5.0, w + 24.0, 3.5)
    c.fillStyle = 68711760436.0
    c.fillRect(x + 16.0, -H - 21.0, w - 32.0, 4.0)
    do {
      var px = x - 4.0
      while (px <= -x + 4.1) {
        c.fillStyle = 68708612642.0
        c.fillRect(px - 2.0, -H + 8.0, 4.0, H - 8.0)
        c.beginPath()
        c.moveTo(px - 2.0, -H + 8.0)
        c.lineTo(px - 11.0, -H + 8.0)
        c.lineTo(px - 2.0, -H + 18.0)
        c.fill()
        c.beginPath()
        c.moveTo(px + 2.0, -H + 8.0)
        c.lineTo(px + 11.0, -H + 8.0)
        c.lineTo(px + 2.0, -H + 18.0)
        c.fill()
        px += (w + 8.0) / 4.0
      }
    }
    K.door(-9.0, 18.0, 29.0, 68708612642.0)
    K.win(x + 30.0, -35.0, 20.0, 16.0, 68708612642.0)
    K.win(-x - 50.0, -35.0, 20.0, 16.0, 68708612642.0)
    if (l > 1.0) {
      K.win(x + 62.0, -35.0, 16.0, 16.0, 68708612642.0)
      K.win(-x - 78.0, -35.0, 16.0, 16.0, 68708612642.0)
    }
    K.sign(0.0, -H - 16.0, min(w * 0.56, 120.0), 12.0, TOWNS[tn].name, 68718553298.0, 68705458706.0)
    K.lantern(-22.0, -H + 12.0)
    K.lantern(22.0, -H + 12.0)
    c.fillStyle = 68709665328.0
    K.planks(x - 18.0, -6.0, w + 36.0, 10.0, 68711770698.0, true, 8.0)
    c.fillStyle = 68707562532.0
    c.fillRect(x - 18.0, 3.0, w + 36.0, 3.0)
    K.crate(x + 2.0, 12.0)
    K.crate(x - 8.0, 9.0)
    c.fillStyle = 68708614192.0
    c.fillRect(-x - 14.0, -13.0, 22.0, 3.0)
    c.fillRect(-x - 12.0, -10.0, 2.5, 8.0)
    c.fillRect(-x + 4.0, -10.0, 2.5, 8.0)
    if (l >= 2.0) {
      var tx = x - 44.0
      c.strokeStyle = 68707562532.0
      c.lineWidth = 3.0
      c.beginPath()
      c.moveTo(tx - 12.0, 0.0)
      c.lineTo(tx - 9.0, -54.0)
      c.moveTo(tx + 12.0, 0.0)
      c.lineTo(tx + 9.0, -54.0)
      c.moveTo(tx - 11.0, -8.0)
      c.lineTo(tx + 10.0, -40.0)
      c.moveTo(tx + 11.0, -8.0)
      c.lineTo(tx - 10.0, -40.0)
      c.stroke()
      K.planks(tx - 17.0, -92.0, 34.0, 38.0, 68710715958.0, true, 5.0)
      c.fillStyle = 68706515520.0
      c.fillRect(tx - 18.0, -84.0, 36.0, 2.5)
      c.fillRect(tx - 18.0, -64.0, 36.0, 2.5)
      c.fillStyle = 68707561504.0
      c.beginPath()
      c.moveTo(tx - 20.0, -92.0)
      c.lineTo(tx, -108.0)
      c.lineTo(tx + 20.0, -92.0)
      c.fill()
      c.strokeStyle = 68706515520.0
      c.lineWidth = 2.5
      c.beginPath()
      c.moveTo(tx + 16.0, -58.0)
      c.lineTo(tx + 40.0, -70.0)
      c.stroke()
    }
    if (l == 3.0) {
      var px = -x + 40.0
      c.fillStyle = 68706515520.0
      c.fillRect(px - 1.5, -84.0, 3.0, 84.0)
      c.fillStyle = 68715297067.0
      c.fillRect(px, -84.0, 22.0, 6.0)
      c.fillStyle = 68718553298.0
      c.fillRect(px + 14.0, -84.0, 3.0, 6.0)
      K.glow.append(Ent.mk { $0.x = px - 3.0; $0.y = -76.0; $0.w = 6.0; $0.h = 6.0; $0.lamp = 1.0; $0.red = 1.0 })
    }
    return ((l >= 2.0) ? 112.0 : 70.0)
  }
  func wallW(_ K: Kit, _ c: Ctx, _ l: Double) -> Double {
    return PAINT.wall(K, c, l, -1.0)
  }
  func wallE(_ K: Kit, _ c: Ctx, _ l: Double) -> Double {
    return PAINT.wall(K, c, l, 1.0)
  }
  func wall(_ K: Kit, _ c: Ctx, _ l: Double, _ dir: Double) -> Double {
    c.save()
    c.scale(dir, 1.0)
    if (l == 1.0) {
      c.fillStyle = 19243466752.0
      c.fillRect(-40.0, 2.0, 84.0, 5.0)
      c.fillStyle = 68710718012.0
      c.save()
      c.translate(-6.0, -14.0)
      c.rotate(-0.12)
      K.planks(-30.0, -12.0, 60.0, 20.0, 68711770696.0, true, 6.0)
      c.restore()
      c.fillStyle = 68707562532.0
      for wx in [-22.0, 14.0] {
        c.beginPath()
        c.arc(wx, -9.0, 10.0, 0.0, TAU)
        c.fill()
      }
      c.strokeStyle = 68711770696.0
      c.lineWidth = 2.0
      for wx in [-22.0, 14.0] {
        c.beginPath()
        c.arc(wx, -9.0, 8.0, 0.0, TAU)
        for a in rng(0.0, 6.0) {
          c.moveTo(wx, -9.0)
          c.lineTo(wx + cos(a * TAU / 6.0) * 8.0, -9.0 + sin(a * TAU / 6.0) * 8.0)
        }
        c.stroke()
      }
      K.barrel(34.0)
      K.barrel(-38.0, 0.9)
      K.crate(-58.0, 14.0)
      c.restore()
      return 44.0
    }
    var H = ((l == 2.0) ? 62.0 : 84.0)
    c.fillStyle = 20619198464.0
    c.fillRect(-36.0, 3.0, 78.0, 6.0)
    if (l == 2.0) {
      for i in rng(0.0, 9.0) {
        var px = -34.0 + i * 8.0
        var hh = H - i * 7.0 % 5.0 * 3.0
        c.fillStyle = ((i % 2.0 != 0.0) ? 68711770696.0 : 68710850112.0)
        c.beginPath()
        c.moveTo(px, 0.0)
        c.lineTo(px, -hh + 6.0)
        c.lineTo(px + 4.0, -hh)
        c.lineTo(px + 8.0, -hh + 6.0)
        c.lineTo(px + 8.0, 0.0)
        c.fill()
        c.fillStyle = 13740539904.0
        c.fillRect(px + 6.0, -hh + 6.0, 2.0, hh - 6.0)
      }
      c.fillStyle = 68707562532.0
      c.fillRect(-36.0, -H * 0.7, 76.0, 4.0)
      c.fillRect(-36.0, -H * 0.3, 76.0, 4.0)
    } else {
      K.stone(-34.0, -40.0, 72.0, 40.0, 68711776888.0)
      K.planks(-34.0, -H, 72.0, H - 40.0, 68711770696.0, true, 6.0)
      c.fillStyle = 68707562532.0
      c.fillRect(-38.0, -H - 4.0, 80.0, 5.0)
      c.fillRect(-38.0, -42.0, 80.0, 4.0)
      for i in rng(0.0, 4.0) {
        c.fillStyle = 68704408592.0
        c.fillRect(-26.0 + i * 17.0, -H + 12.0, 4.0, 13.0)
      }
      c.strokeStyle = 68714806468.0
      c.lineWidth = 1.0
      for k in rng(0.0, 2.0) {
        c.beginPath()
        do {
          var px = -78.0
          while (px < (-34.0)) {
            c.lineTo(px, -8.0 - k * 9.0 + sin(px * 0.9 + k) * 4.0)
            px += 1.0
          }
        }
        c.stroke()
      }
      c.fillStyle = 68708615730.0
      c.fillRect(-80.0, -22.0, 3.0, 22.0)
      c.fillRect(-58.0, -22.0, 3.0, 22.0)
    }
    c.fillStyle = 68708615730.0
    c.fillRect(40.0, -H - 18.0, 3.0, H + 18.0)
    K.lantern(41.5, -H - 12.0)
    c.restore()
    return H + 24.0
  }
  func towerW(_ K: Kit, _ c: Ctx, _ l: Double) -> Double {
    return PAINT.tower(K, c, l)
  }
  func towerE(_ K: Kit, _ c: Ctx, _ l: Double) -> Double {
    return PAINT.tower(K, c, l)
  }
  func tower(_ K: Kit, _ c: Ctx, _ l: Double) -> Double {
    var H = ((l == 2.0) ? 150.0 : 112.0)
    c.fillStyle = 19243466752.0
    c.fillRect(-26.0, 2.0, 56.0, 5.0)
    c.strokeStyle = 68709666356.0
    c.lineWidth = 4.0
    c.beginPath()
    c.moveTo(-22.0, 0.0)
    c.lineTo(-15.0, -H)
    c.moveTo(22.0, 0.0)
    c.lineTo(15.0, -H)
    c.stroke()
    c.lineWidth = 2.4
    c.strokeStyle = 68708614184.0
    c.beginPath()
    do {
      var y = 0.0
      while (y < H - 20.0) {
        var a = 22.0 - 7.0 * y / H
        var b = 22.0 - 7.0 * (y + 34.0) / H
        c.moveTo(-a, -y)
        c.lineTo(b, -y - 34.0)
        c.moveTo(a, -y)
        c.lineTo(-b, -y - 34.0)
        c.moveTo(-b, -y - 34.0)
        c.lineTo(b, -y - 34.0)
        y += 34.0
      }
    }
    c.stroke()
    c.strokeStyle = 68710718526.0
    c.lineWidth = 1.6
    c.beginPath()
    c.moveTo(4.0, 0.0)
    c.lineTo(4.0, -H)
    c.moveTo(11.0, 0.0)
    c.lineTo(11.0, -H)
    do {
      var y = 6.0
      while (y < H) {
        c.moveTo(4.0, -y)
        c.lineTo(11.0, -y)
        y += 7.0
      }
    }
    c.stroke()
    K.planks(-26.0, -H - 4.0, 52.0, 6.0, 68710718012.0, true, 6.0)
    K.planks(-26.0, -H - 20.0, 52.0, 16.0, 68711770696.0, true, 6.0)
    if (l == 2.0) {
      c.fillStyle = 68707568210.0
      c.fillRect(-27.0, -H - 21.0, 54.0, 3.0)
      c.fillRect(-27.0, -H - 8.0, 54.0, 2.0)
    }
    c.fillStyle = 68708614184.0
    c.fillRect(-24.0, -H - 46.0, 3.0, 28.0)
    c.fillRect(21.0, -H - 46.0, 3.0, 28.0)
    c.fillStyle = 68707560484.0
    c.beginPath()
    c.moveTo(-32.0, -H - 44.0)
    c.lineTo(0.0, -H - 62.0)
    c.lineTo(32.0, -H - 44.0)
    c.fill()
    K.lantern(0.0, -H - 42.0)
    K.perch = -H - 20.0
    return H + 64.0
  }
  func has(_ k: String) -> Bool { return ["hall", "store", "sheriff", "saloon", "smith", "bank", "ranch", "stable", "church", "mansion", "station", "wallW", "wallE", "wall", "towerW", "towerE", "tower"].contains(k) }
  func call(_ k: String, _ K: Kit, _ c: Ctx, _ l: Double, _ tn: Double) -> Double {
    switch k {
    case "hall": return hall(K, c, l, tn)
    case "store": return store(K, c, l)
    case "sheriff": return sheriff(K, c, l)
    case "saloon": return saloon(K, c, l)
    case "smith": return smith(K, c, l)
    case "bank": return bank(K, c, l)
    case "ranch": return ranch(K, c, l)
    case "stable": return stable(K, c, l)
    case "church": return church(K, c, l)
    case "mansion": return mansion(K, c, l)
    case "station": return station(K, c, l, tn)
    case "wallW": return wallW(K, c, l)
    case "wallE": return wallE(K, c, l)
    case "wall": return wall(K, c, l, tn)
    case "towerW": return towerW(K, c, l)
    case "towerE": return towerE(K, c, l)
    case "tower": return tower(K, c, l)
    default: return 0.0
    }
  }
}
let PAINT = PAINT_T()
func rubble(_ K: Kit, _ c: Ctx, _ key: String) -> Double {
  var w = DEF[key].w * 0.8
  var sd = DEF[key].x
  c.fillStyle = 13740539904.0
  c.beginPath()
  c.ellipse(0.0, 2.0, w * 0.55, 6.0, 0.0, 0.0, TAU)
  c.fill()
  for i in rng(0.0, 5.0) {
    var px = -w * 0.4 + hash(sd + i) * w * 0.8
    var hh = 12.0 + hash(sd + i * 3.0) * 26.0
    c.save()
    c.translate(px, 0.0)
    c.rotate((hash(sd + i * 5.0) - 0.5) * 0.5)
    c.fillStyle = shade(68709668422.0, hash(sd + i * 7.0) * 0.3 - 0.2)
    c.fillRect(-2.5, -hh, 5.0, hh)
    c.restore()
  }
  c.save()
  c.translate(-w * 0.1, -8.0)
  c.rotate(-0.16)
  c.fillStyle = 68708747836.0
  c.fillRect(-w * 0.3, 0.0, w * 0.6, 4.0)
  c.restore()
  c.save()
  c.translate(w * 0.1, -4.0)
  c.rotate(0.5)
  c.fillStyle = 68707893300.0
  c.fillRect(-w * 0.2, 0.0, w * 0.4, 3.5)
  c.restore()
  for i in rng(0.0, 12.0) {
    var px = -w * 0.5 + hash(sd + i * 2.2) * w
    var r = 3.0 + hash(sd + i * 4.1) * 7.0
    c.fillStyle = shade(68711775344.0, hash(sd + i * 9.0) * 0.3 - 0.25)
    c.beginPath()
    c.ellipse(px, -r * 0.4, r, r * 0.62, 0.0, 0.0, TAU)
    c.fill()
    c.fillStyle = 8254390271.0
    c.beginPath()
    c.ellipse(px - r * 0.3, -r * 0.6, r * 0.4, r * 0.2, 0.0, 0.0, TAU)
    c.fill()
  }
  c.strokeStyle = 68709677636.0
  c.lineWidth = 1.2
  for i in rng(0.0, 9.0) {
    var px = -w * 0.5 + hash(sd + i * 6.3) * w
    c.beginPath()
    c.moveTo(px, 0.0)
    c.lineTo(px - 3.0, -9.0)
    c.moveTo(px, 0.0)
    c.lineTo(px + 1.0, -12.0)
    c.moveTo(px, 0.0)
    c.lineTo(px + 4.0, -8.0)
    c.stroke()
  }
  return 46.0
}
func sprite(_ key: String, _ lvl: Double) -> Ent {
  var id = str(T.i) + "|" + key + "|" + str(lvl)
  if (SPR[id] !== NIL) {
    return SPR[id]
  }
  var d = DEF[key]
  var mw = d.w + 150.0
  var mh = 300.0
  var R = SPR_R
  var cv = mkc(mw * R, mh * R)
  var c = cv.getContext("2d")
  c.setTransform(R, 0.0, 0.0, R, mw / 2.0 * R, (mh - 20.0) * R)
  var K = bx(c)
  var h = ((lvl == 0.0) ? rubble(K, c, key) : PAINT.call(key, K, c, lvl, T.i))
  var bx0 = -d.w * 0.4
  var bx1 = d.w * 0.4
  var top = h * 0.8
  do {
    var row = c.getImageData(0.0, jround((mh - 20.0 - 15.0) * R), cv.width, 1.0).data
    var a = -1.0
    var b2 = -1.0
    for i in rng(0.0, cv.width) {
      if (row[i * 4.0 + 3.0] > 200.0) {
        if (a < 0.0) {
          a = i
        }
        b2 = i
      }
    }
    if (a >= 0.0) {
      bx0 = a / R - mw / 2.0
      bx1 = b2 / R - mw / 2.0
    }
    var cx = jround((mw / 2.0 + bx0 + (bx1 - bx0) * 0.3) * R)
    var col = c.getImageData(cx, 0.0, 1.0, cv.height).data
    for j in rng(0.0, cv.height) {
      if (col[j * 4.0 + 3.0] > 200.0) {
        top = mh - 20.0 - j / R
        break
      }
    }
  }
  if ((lvl > 0.0) && DETAIL.has(key)) {
    do {
      DETAIL.call(key, K, c, lvl, Ent.mk { $0.L = bx0; $0.R = bx1; $0.top = top; $0.h = h })
    }
  }
  SPR[id] = Ent.mk { $0.cv = cv; $0.mw = mw; $0.mh = mh; $0.h = h; $0.bx0 = bx0; $0.bx1 = bx1; $0.top = top; $0.wins = K.wins; $0.glow = K.glow; $0.chim = K.chim; $0.mill = K.mill; $0.bell = K.bell; $0.perch = K.perch }
  return SPR[id]
}
func stamp(_ c: Ctx, _ sp: Ent, _ x: Double, _ y: Double = 0.0) {
  c.drawImage(sp.cv, x - sp.mw / 2.0, y - (sp.mh - 20.0), sp.mw, sp.mh)
}
var WOOD = 68716967804.0
var WOOD2 = 68713743180.0
var POLE = 68711771724.0
func siteOf(_ key: String) -> Ent {
  var b = T.b[key]
  var nx = sprite(key, b.lvl + 1.0)
  var p = clamp(b.prog, 0.0, 1.0)
  var fr = sm((p - 0.06) / 0.3)
  var sh = clamp((p - 0.36) / 0.5, 0.0, 1.0)
  var down = clamp((p - 0.93) / 0.07, 0.0, 1.0)
  var Ht = nx.top
  var hh = (nx.h + 4.0) * sh
  var work = max(hh, Ht * 0.9 * fr)
  return Ent.mk { $0.nx = nx; $0.p = p; $0.fr = fr; $0.sh = sh; $0.down = down; $0.Ht = Ht; $0.hh = hh; $0.work = work; $0.L = nx.bx0; $0.R = nx.bx1; $0.top = max(26.0, min(work + 16.0, nx.h + 10.0)) * (1.0 - down); $0.deck = -min(floor(max(0.0, work - 6.0) / 24.0) * 24.0, floor((Ht - 4.0) / 24.0) * 24.0) * (1.0 - down); $0.pile = nx.bx0 - 62.0; $0.saw = nx.bx0 - 30.0 }
}
func drawConstruction(_ c: Ctx, _ key: String, _ b: Ent, _ d: Ent, _ cur: Ent, _ nx: Ent, _ x: Double) {
  var S2 = siteOf(key)
  let __o230_23 = S2
  var p = __o230_23.p
  var fr = __o230_23.fr
  var sh = __o230_23.sh
  var down = __o230_23.down
  var Ht = __o230_23.Ht
  var hh = __o230_23.hh
  var L = __o230_23.L
  var R = __o230_23.R
  var W2 = R - L
  var prep = clamp(p / 0.07, 0.0, 1.0)
  if (b.lvl > 0.0) {
    stamp(c, cur, x)
  } else {
    c.globalAlpha = 1.0 - prep
    if (prep < 1.0) {
      stamp(c, cur, x)
    }
    c.globalAlpha = 1.0
    c.fillStyle = 9613344768.0
    c.fillRect(x + L - 4.0, -1.0, W2 + 8.0, 5.0)
    if (p < 0.2) {
      c.fillStyle = POLE
      for sx2 in [L - 3.0, R + 3.0] {
        c.fillRect(x + sx2 - 1.0, -11.0, 2.0, 11.0)
      }
      c.strokeStyle = 54977947336.0
      c.lineWidth = 0.6
      c.beginPath()
      c.moveTo(x + L - 3.0, -9.0)
      c.lineTo(x + R + 3.0, -9.0)
      c.stroke()
    }
    var n = ceil(W2 / 11.0)
    var k = floor(n * clamp(p / 0.1, 0.0, 1.0))
    for i in rng(0.0, k) {
      var px = x + L + i * W2 / n
      c.fillStyle = shade(68712105852.0, hash(i + d.x) * 0.24 - 0.12)
      c.fillRect(px, -5.0, W2 / n - 0.8, 5.0)
      c.fillStyle = 9630121983.0
      c.fillRect(px, -5.0, W2 / n - 0.8, 1.2)
    }
  }
  if ((fr > 0.0) && (sh < 1.0)) {
    c.save()
    if (b.lvl > 0.0) {
      c.beginPath()
      c.rect(x - 400.0, -400.0, 800.0, 420.0)
      c.rect(x + cur.bx0, -cur.top, cur.bx1 - cur.bx0, cur.top + 10.0)
      c.clip("evenodd")
    }
    var n = max(4.0, jround(W2 / 12.0))
    var fh = Ht * 0.9
    func stud(_ px: Double, _ hg: Double, _ wd: Double = 2.4) {
      c.fillStyle = WOOD
      c.fillRect(px - wd / 2.0, -hg, wd, hg)
      c.fillStyle = WOOD2
      c.fillRect(px + wd / 2.0 - 0.8, -hg, 0.8, hg)
    }
    c.fillStyle = WOOD2
    c.fillRect(x + L, -7.5, W2, 2.6)
    var done = 0.0
    for i in rng(0.0, n + 1.0) {
      var k = clamp((fr * 1.5 - i / n * 0.5) / 0.5, 0.0, 1.0)
      if (k <= 0.0) {
        continue
      }
      var px = x + L + 1.5 + i * (W2 - 3.0) / n
      var hg = fh * k
      if (k >= 1.0) {
        done = i
      }
      if (k < 1.0) {
        c.save()
        c.translate(px, -5.0)
        c.rotate((1.0 - k) * ((i % 2.0 != 0.0) ? 0.5 : -0.5))
        stud(0.0, fh * max(0.5, k), ((i % 4.0 == 0.0) ? 3.4 : 2.4))
        c.restore()
      } else {
        stud(px, fh, (((i % 4.0 == 0.0) || (i == n)) ? 3.4 : 2.4))
      }
    }
    var dx = x + L + 1.5 + done * (W2 - 3.0) / n
    if (done > 0.0) {
      c.fillStyle = WOOD
      if (Ht > 66.0) {
        c.fillRect(x + L, -fh * 0.5, dx - x - L, 2.8)
        c.fillStyle = WOOD2
        c.fillRect(x + L, -fh * 0.5 + 2.0, dx - x - L, 0.8)
        c.fillStyle = WOOD
      }
      c.fillRect(x + L, -fh, dx - x - L + 1.5, 3.0)
      c.fillStyle = WOOD2
      c.fillRect(x + L, -fh + 2.2, dx - x - L + 1.5, 0.8)
      c.strokeStyle = WOOD
      c.lineWidth = 2.0
      c.beginPath()
      var bh = ((Ht > 66.0) ? fh * 0.5 : fh)
      c.moveTo(x + L + 2.0, -6.0)
      c.lineTo(x + L + min(bh * 0.7, W2 * 0.3), -bh + 2.0)
      if (done >= n) {
        c.moveTo(x + R - 2.0, -6.0)
        c.lineTo(x + R - min(bh * 0.7, W2 * 0.3), -bh + 2.0)
      }
      c.stroke()
      do {
        var i = 1.0
        while (i < n) {
          var px = x + L + 1.5 + (i + 0.5) * (W2 - 3.0) / n
          if (px < dx - 8.0) {
            c.fillStyle = WOOD2
            c.fillRect(px - 5.0, -fh * 0.28, 10.0, 2.0)
            if (Ht > 66.0) {
              c.fillRect(px - 5.0, -fh * 0.76, 10.0, 2.0)
            }
          }
          i += 3.0
        }
      }
    }
    var rf = clamp((fr - 0.86) / 0.14, 0.0, 1.0)
    if ((rf > 0.0) && (nx.h - Ht > 6.0)) {
      var pk = min(nx.h - 2.0, Ht + 28.0)
      var m = jround(W2 / 20.0)
      c.strokeStyle = WOOD
      c.lineWidth = 2.2
      c.beginPath()
      for i in rng(0.0, m * rf + 1.0) {
        var px = x + L + i * W2 / m
        c.moveTo(px, -fh)
        c.lineTo(px + (x + (L + R) / 2.0 - px) * 0.0, -fh - (pk - fh) * (1.0 - abs(i / m - 0.5) * 2.0))
      }
      c.moveTo(x + L, -fh)
      c.lineTo(x + L + W2 * 0.5 * rf, -fh - (pk - fh) * rf)
      if (rf >= 1.0) {
        c.lineTo(x + R, -fh)
      }
      c.stroke()
    }
    c.restore()
  }
  if (sh > 0.0) {
    var full = floor(hh / 6.0) * 6.0
    var frac = (hh - full) / 6.0
    c.save()
    c.beginPath()
    c.rect(x - nx.mw / 2.0, -full, nx.mw, full + 24.0)
    c.rect(x + L - 14.0, -full - 6.0, (W2 + 28.0) * frac, 6.2)
    c.clip()
    stamp(c, nx, x)
    c.restore()
    if (sh < 1.0) {
      c.fillStyle = 34376510654.0
      c.fillRect(x + L - 2.0, -full - 0.8, W2 + 4.0, 1.0)
      c.fillStyle = WOOD
      c.fillRect(x + L - 14.0 + (W2 + 28.0) * frac - 1.0, -full - 6.0, 9.0, 5.4)
    }
  }
  var s0 = x + L - 9.0
  var s1 = x + R + 9.0
  var top = S2.top
  if (top > 8.0) {
    var bays = max(2.0, jround((s1 - s0) / 46.0))
    var bw = (s1 - s0) / bays
    var lv = floor(top / 24.0)
    c.strokeStyle = 34363681820.0
    c.lineWidth = 1.0
    c.beginPath()
    for j in rng(0.0, lv) {
      do {
        var i = 0.0
        while (i < bays) {
          var xa = s0 + i * bw
          var xb = xa + bw
          c.moveTo(xa, -j * 24.0)
          c.lineTo(xb, -j * 24.0 - 24.0)
          c.moveTo(xb, -j * 24.0)
          c.lineTo(xa, -j * 24.0 - 24.0)
          i += 2.0
        }
      }
    }
    c.stroke()
    for i in rng(0.0, bays + 1.0) {
      var px = s0 + i * bw
      c.fillStyle = POLE
      c.fillRect(px - 1.3, -top, 2.6, top + 3.0)
      c.fillStyle = 12381585407.0
      c.fillRect(px - 1.3, -top, 0.8, top + 3.0)
      c.fillStyle = 68707563558.0
      c.fillRect(px - 2.6, 1.0, 5.2, 2.0)
    }
    for j in rng(1.0, lv + 1.0) {
      var y = -j * 24.0
      var isDeck = (-y <= -S2.deck + 0.5) || (j == 1.0)
      c.fillStyle = POLE
      c.fillRect(s0 - 3.0, y - 1.0, s1 - s0 + 6.0, 1.8)
      for i in rng(0.0, bays + 1.0) {
        c.fillStyle = 68716905626.0
        c.fillRect(s0 + i * bw - 2.0, y - 2.4, 4.0, 1.0)
        c.fillRect(s0 + i * bw - 2.0, y + 0.6, 4.0, 1.0)
      }
      if isDeck {
        c.fillStyle = 17179869184.0
        c.fillRect(s0 - 5.0, y + 2.6, s1 - s0 + 10.0, 1.4)
        for q in rng(0.0, bays * 2.0) {
          c.fillStyle = ((q % 2.0 != 0.0) ? 68715783272.0 : 68714795870.0)
          c.fillRect(s0 - 5.0 + q * (s1 - s0 + 10.0) / (bays * 2.0), y + 0.2, (s1 - s0 + 10.0) / (bays * 2.0) - 0.5, 2.6)
        }
      }
    }
    if (lv >= 1.0) {
      var gy = S2.deck - 11.0
      if (-S2.deck > 10.0) {
        c.fillStyle = POLE
        c.fillRect(s0 - 3.0, gy, s1 - s0 + 6.0, 1.3)
      }
      do {
        var j = 0.0
        while ((j < lv) && (-j * 24.0 > S2.deck - 1.0)) {
          var lx = ((j % 2.0 != 0.0) ? s1 - 16.0 : s0 + 6.0)
          var ly = -j * 24.0
          c.strokeStyle = 68712823376.0
          c.lineWidth = 1.4
          c.beginPath()
          c.moveTo(lx, ly)
          c.lineTo(lx + 7.0, ly - 26.0)
          c.moveTo(lx + 5.0, ly)
          c.lineTo(lx + 12.0, ly - 26.0)
          c.stroke()
          c.lineWidth = 1.0
          c.beginPath()
          for r in rng(1.0, 6.0) {
            c.moveTo(lx + r * 1.17, ly - r * 4.3)
            c.lineTo(lx + 5.0 + r * 1.17, ly - r * 4.3)
          }
          c.stroke()
          j += 1.0
        }
      }
      if ((down <= 0.0) && (p < 0.9)) {
        var hx = s1 + 13.0
        var ty = -top - 6.0
        var ph = (G.t * 0.16 + d.x * 0.01) % 1.0
        var ld = ((ph < 0.7) ? ph / 0.7 : 1.0)
        var ly = lerp(-9.0, S2.deck - 5.0, sm(ld)) + sin(G.t * 2.0) * 0.5
        c.fillStyle = POLE
        c.fillRect(s1 - 1.3, -top - 9.0, 2.6, 10.0)
        c.save()
        c.translate(s1, ty)
        c.rotate(-0.12)
        c.fillRect(-4.0, -1.3, 20.0, 2.6)
        c.restore()
        c.strokeStyle = 68709669444.0
        c.lineWidth = 1.0
        c.beginPath()
        c.moveTo(s1 - 2.0, ty + 2.0)
        c.lineTo(s1 + 10.0, ty - 6.0)
        c.stroke()
        c.fillStyle = 68706513968.0
        c.beginPath()
        c.arc(hx, ty, 2.4, 0.0, TAU)
        c.fill()
        c.strokeStyle = 68716906656.0
        c.lineWidth = 0.8
        c.beginPath()
        c.moveTo(hx, ty + 2.0)
        c.lineTo(hx + sin(G.t * 1.7) * 1.2, ly - 5.0)
        c.moveTo(hx - 1.5, ty)
        c.lineTo(hx - 6.0, 0.0)
        c.stroke()
        if (ph < 0.86) {
          var sw = sin(G.t * 1.7) * 1.2
          c.strokeStyle = 68716906656.0
          c.beginPath()
          c.moveTo(hx + sw, ly - 5.0)
          c.lineTo(hx + sw - 8.0, ly)
          c.moveTo(hx + sw, ly - 5.0)
          c.lineTo(hx + sw + 8.0, ly)
          c.stroke()
          for q in rng(0.0, 3.0) {
            c.fillStyle = ((q % 2.0 != 0.0) ? WOOD2 : WOOD)
            c.fillRect(hx + sw - 11.0, ly + q * 1.7, 22.0, 1.5)
          }
        }
      }
    }
  }
  var px = x + S2.pile
  var left = ceil(7.0 * (1.0 - p))
  c.fillStyle = 13740539904.0
  c.fillRect(px - 20.0, 1.0, 42.0, 3.0)
  c.fillStyle = 68708615730.0
  c.fillRect(px - 14.0, -2.4, 3.0, 2.4)
  c.fillRect(px + 11.0, -2.4, 3.0, 2.4)
  for r in rng(0.0, left) {
    for q in rng(0.0, ((r == left - 1.0) ? 2.0 : 3.0)) {
      c.fillStyle = (((q + r) % 2.0 != 0.0) ? WOOD : shade(WOOD, -0.1))
      c.fillRect(px - 19.0 + r % 2.0 * 1.5, -4.4 - r * 2.1 - q * 0.01 + q * 0.0, 38.0, 1.9)
      c.fillStyle = 9613344768.0
      c.fillRect(px - 19.0 + r % 2.0 * 1.5, -2.8 - r * 2.1, 38.0, 0.4)
      break
    }
  }
  for r in rng(0.0, left) {
    c.fillStyle = shade(WOOD, -0.25)
    c.fillRect(px + 19.5 + r % 2.0 * 1.5 - 1.4, -4.4 - r * 2.1, 1.4, 1.9)
  }
  var sxh = x + S2.saw
  c.strokeStyle = 68710718522.0
  c.lineWidth = 1.6
  c.beginPath()
  for o in [-9.0, 9.0] {
    c.moveTo(sxh + o - 3.0, 0.0)
    c.lineTo(sxh + o, -12.0)
    c.lineTo(sxh + o + 3.0, 0.0)
  }
  c.stroke()
  c.fillStyle = WOOD
  c.fillRect(sxh - 16.0, -14.2, 30.0, 2.2)
  c.fillStyle = WOOD2
  c.fillRect(sxh - 16.0, -12.4, 30.0, 0.6)
  c.fillStyle = 58416351382.0
  c.beginPath()
  c.ellipse(sxh + 12.0, 0.0, 7.0 * min(1.0, 0.3 + p), 1.8 * min(1.0, 0.3 + p) + 0.6, 0.0, Double.pi, 0.0)
  c.fill()
  for q in rng(0.0, 4.0) {
    c.fillStyle = WOOD
    c.save()
    c.translate(sxh + 16.0 + q * 4.0, -0.6)
    c.rotate(q)
    c.fillRect(-2.4, -0.6, 4.8, 1.2)
    c.restore()
  }
  var kx = x + R + 16.0
  c.fillStyle = 68709665328.0
  c.fillRect(kx - 3.4, -8.0, 6.8, 8.0)
  c.fillStyle = 68706515520.0
  c.fillRect(kx - 3.8, -6.4, 7.6, 1.0)
  c.fillRect(kx - 3.8, -2.6, 7.6, 1.0)
  c.fillStyle = 68714806468.0
  c.fillRect(kx - 2.4, -9.0, 4.8, 1.2)
  var wx2 = x + S2.pile - 36.0
  c.fillStyle = 68708616764.0
  c.beginPath()
  c.moveTo(wx2 - 9.0, -9.0)
  c.lineTo(wx2 + 9.0, -9.0)
  c.lineTo(wx2 + 6.0, -3.0)
  c.lineTo(wx2 - 6.0, -3.0)
  c.fill()
  c.fillStyle = 68712105852.0
  c.beginPath()
  c.ellipse(wx2, -9.0, 8.0, 2.2, 0.0, Double.pi, 0.0)
  c.fill()
  c.strokeStyle = 68708616764.0
  c.lineWidth = 1.3
  c.beginPath()
  c.moveTo(wx2 + 6.0, -5.0)
  c.lineTo(wx2 + 17.0, -8.0)
  c.moveTo(wx2 - 3.0, -3.0)
  c.lineTo(wx2 - 1.0, 0.0)
  c.stroke()
  c.fillStyle = 68705724968.0
  c.beginPath()
  c.arc(wx2 - 8.0, -2.6, 2.6, 0.0, TAU)
  c.fill()
}
func drawBuilding(_ c: Ctx, _ key: String) {
  var d = DEF[key]
  var b = T.b[key]
  var x = d.x + ((b.shake > 0.0) ? sin(G.t * 60.0) * b.shake * 2.0 : 0.0)
  var n = SK.night
  if ((isHide() || TOWNS[T.i].skip.jincludes(key)) || ((d.tier > T.b.hall.lvl) && (b.lvl == 0.0))) {
    return
  }
  var cur = sprite(key, b.lvl)
  var nx = (b.build ? sprite(key, b.lvl + 1.0) : NIL)
  if ((b.lvl == 0.0) && !(nx !== NIL)) {
    c.globalAlpha = 0.9
    stamp(c, cur, x)
    c.globalAlpha = 1.0
    return
  }
  if (nx !== NIL) {
    drawConstruction(c, key, b, d, cur, nx, x)
  } else if (b.dmg > 0.0) {
    c.save()
    c.beginPath()
    var hh = cur.h
    c.moveTo(x - d.w, 20.0)
    c.lineTo(x - d.w, -hh - 30.0)
    c.lineTo(x - d.w * 0.1, -hh - 30.0)
    c.lineTo(x + d.w * 0.05, -hh * 0.6)
    c.lineTo(x + d.w * 0.2, -hh * 0.72)
    c.lineTo(x + d.w * 0.32, -hh * 0.5)
    c.lineTo(x + d.w * 0.5, -hh * 0.62)
    c.lineTo(x + d.w, -hh * 0.45)
    c.lineTo(x + d.w, 20.0)
    c.clip()
    stamp(c, cur, x)
    c.restore()
    c.fillStyle = 21979467274.0
    c.fillRect(x - d.w * 0.5, -cur.h * 0.7, d.w, cur.h * 0.7)
  } else {
    stamp(c, cur, x)
  }
  var sp = (((nx !== NIL) && (b.prog > 0.95)) ? nx : cur)
  if (b.lvl == 0.0) {
    return
  }
  if ((n > 0.2) && (b.dmg <= 0.0)) {
    var tk = floor(G.t * 8.0)
    for w in cur.wins {
      if (w.v < 0.2) {
        continue
      }
      var fl = 0.82 + 0.18 * hash(w.x + tk * 0.37)
      c.fillStyle = RGBA(255.0, 196.0, 96.0, n * 0.82 * fl)
      c.fillRect(x + w.x, w.y, w.w, w.h)
      c.fillStyle = RGBA(255.0, 236.0, 170.0, n * 0.5 * fl)
      c.fillRect(x + w.x + w.w * 0.2, w.y + w.h * 0.2, w.w * 0.6, w.h * 0.6)
      if ((((((key == "saloon") || (key == "hall")) || (key == "mansion")) && (w.w >= 12.0)) && (w.h >= 14.0)) && (hash(w.x * 3.1 + w.y) > 0.35)) {
        var sxx = x + w.x + w.w / 2.0 + sin(G.t * (0.5 + hash(w.x) * 0.5) + w.x + w.y) * w.w * 0.28
        c.save()
        c.beginPath()
        c.rect(x + w.x, w.y, w.w, w.h)
        c.clip()
        c.fillStyle = RGBA(50.0, 24.0, 10.0, 0.6 * n)
        c.beginPath()
        c.arc(sxx, w.y + w.h * 0.42, 2.5, 0.0, TAU)
        c.fill()
        c.fillRect(sxx - 3.4, w.y + w.h * 0.55, 6.8, w.h * 0.5)
        if (hash(w.y + w.x) > 0.7) {
          c.beginPath()
          c.ellipse(sxx, w.y + w.h * 0.32, 4.2, 1.0, 0.0, 0.0, TAU)
          c.fill()
        }
        c.restore()
      }
      if (w.w > 12.0) {
        light(x + w.x + w.w / 2.0, w.y + w.h / 2.0, 70.0, 68719457370.0, 0.7)
      }
    }
    for g in cur.glow {
      if (g.lamp != 0.0) {
        c.fillStyle = ((g.red != 0.0) ? RGBA(255.0, 70.0, 50.0, n) : RGBA(255.0, 225.0, 150.0, n))
        c.fillRect(x + g.x, g.y, g.w, g.h)
        light(x + g.x + g.w / 2.0, g.y + g.h / 2.0, ((g.round != 0.0) ? 90.0 : 105.0), ((g.red != 0.0) ? 68719431744.0 : 68719460464.0), 0.95)
      } else {
        c.fillStyle = RGBA(255.0, 170.0, 80.0, n * 0.6)
        c.fillRect(x + g.x, g.y, g.w, g.h)
        light(x + g.x + g.w / 2.0, 6.0, 95.0, 68719454288.0, 0.8)
      }
    }
  }
  for g in cur.glow {
    if (g.forge != 0.0) {
      var f = 0.5 + 0.5 * sin(G.t * 7.0) * sin(G.t * 2.3)
      c.fillStyle = RGBA(255.0, trunc(110.0 + f * 60.0), 40.0, 0.55 + 0.25 * f)
      c.fillRect(x + g.x + g.w * 0.55, g.y + g.h * 0.45, g.w * 0.4, g.h * 0.55)
      light(x + g.x + g.w * 0.7, -10.0, 80.0 + f * 20.0, 68719442480.0, 0.9)
    }
  }
  if (cur.mill !== NIL) {
    c.save()
    c.translate(x + cur.mill.x, cur.mill.y)
    c.rotate(G.t * (1.2 + T.wx.storm * 5.0))
    c.fillStyle = 68715922100.0
    for k in rng(0.0, 10.0) {
      c.rotate(TAU / 10.0)
      c.beginPath()
      c.moveTo(0.0, 0.0)
      c.lineTo(-3.0, -22.0)
      c.lineTo(3.0, -22.0)
      c.fill()
    }
    c.restore()
  }
  if (((cur.chim !== NIL) && (rnd01() < 0.16)) && (abs(x - V.cx) < V.w / V.s)) {
    puff(x + cur.chim.x, cur.chim.y, "smoke")
  }
  if ((key == "hall") || ((key == "mansion") && (b.lvl == 3.0))) {
    var fx = x + ((key == "mansion") ? 1.2 : ((b.lvl == 1.0) ? 59.3 : ((b.lvl == 2.0) ? 51.2 : 0.2)))
    var fy = -(((key == "hall") && (b.lvl == 1.0)) ? 78.0 : cur.h)
    var wv = G.t * (3.0 + T.wx.storm * 6.0)
    c.fillStyle = 68714771500.0
    c.beginPath()
    c.moveTo(fx, fy)
    for i in rng(0.0, 8.0 + 1.0) {
      c.lineTo(fx + i * 3.4, fy + sin(wv + i * 0.7) * 1.8 * (i / 8.0))
    }
    for i in rngDown(8.0, 0.0) {
      c.lineTo(fx + i * 3.4, fy + 15.0 + sin(wv + i * 0.7 + 0.5) * 1.8 * (i / 8.0))
    }
    c.fill()
    c.fillStyle = 68718553298.0
    c.fillRect(fx, fy + 5.0, 27.0, 4.5)
    if ((key == "hall") && (b.lvl == 1.0)) {
      fire(c, x - 2.0, 0.0, 1.0)
    }
  }
  if (b.fire > 0.0) {
    for i in rng(0.0, 3.0) {
      fire(c, x + (hash(i + d.x) - 0.5) * d.w * 0.7, -cur.h * (0.55 + hash(i * 3.0 + d.x) * 0.3), 1.5 + b.fire * 0.4)
    }
  }
}
func fire(_ c: Ctx, _ x: Double, _ y: Double, _ s: Double) {
  c.fillStyle = 68705459218.0
  c.save()
  c.translate(x, y)
  c.rotate(0.3)
  c.fillRect(-6.0 * s, -1.6 * s, 12.0 * s, 2.4 * s)
  c.rotate(-0.6)
  c.fillRect(-6.0 * s, -1.6 * s, 12.0 * s, 2.4 * s)
  c.restore()
  do {
    var g = c.createRadialGradient(x, y - 4.0 * s, 0.0, x, y - 4.0 * s, 16.0 * s)
    g.addColorStop(0.0, 30937164348.0)
    g.addColorStop(1.0, 16742430.0)
    c.fillStyle = g
    c.fillRect(x - 16.0 * s, y - 20.0 * s, 32.0 * s, 32.0 * s)
  }
  for i in rng(0.0, 5.0) {
    var ph = G.t * (5.0 + i) + i * 2.0
    var h = (14.0 + 6.0 * sin(ph)) * s
    var w = (5.0 - i * 0.6) * s
    var dx = sin(ph * 0.7) * 2.0 * s
    c.fillStyle = [48117013012.0, 51539577886.0, 54978919996.0, 58418258296.0, 61857592776.0][i]
    c.beginPath()
    c.moveTo(x - w, y)
    c.quadraticCurveTo(x - w * 1.1 + dx, y - h * 0.5, x + dx * 1.5, y - h * (1.0 - i * 0.14))
    c.quadraticCurveTo(x + w * 1.1 + dx, y - h * 0.5, x + w, y)
    c.fill()
  }
  light(x, y - 10.0 * s, 120.0 * s, 68719446586.0, 1.0)
  if (rnd01() < 0.3 * s) {
    puff(x + rnd(-4.0, 4.0) * s, y - 14.0 * s, "spark")
  }
  if (rnd01() < 0.12 * s) {
    puff(x, y - 20.0 * s, "smoke")
  }
}
func drawLamps(_ c: Ctx) {
  var hl = T.b.hall.lvl
  if (hl < 2.0) {
    return
  }
  var reach = [0.0, 0.0, 700.0, 1250.0, 1620.0][hl]
  var n = SK.night
  do {
    var px = -reach
    while (px <= reach) {
      defer {
        px += 270.0
      }
      if (abs(px - V.cx) > V.w / V.s) {
        continue
      }
      var x = px + 35.0
      c.fillStyle = 68705724968.0
      c.fillRect(x - 1.5, -62.0, 3.0, 62.0)
      c.fillRect(x - 4.0, -4.0, 8.0, 4.0)
      c.fillRect(x - 1.5, -62.0, 12.0, 2.0)
      c.fillStyle = 68706513970.0
      c.fillRect(x + 6.0, -60.0, 8.0, 2.0)
      c.fillRect(x + 6.5, -50.0, 7.0, 1.5)
      c.fillStyle = ((n > 0.2) ? 68719470240.0 : 68715922088.0)
      c.fillRect(x + 7.0, -58.0, 6.0, 8.0)
      if ((n > 0.2) && (T.wx.wet > 0.15)) {
        var g = c.createLinearGradient(0.0, 6.0, 0.0, 70.0)
        g.addColorStop(0.0, RGBA(255.0, 205.0, 130.0, 0.4 * T.wx.wet * n))
        g.addColorStop(1.0, 16764290.0)
        c.fillStyle = g
        c.fillRect(x + 6.5 + sin(G.t * 3.0 + px) * 0.6, 6.0, 7.0, 64.0)
        c.fillRect(x + 2.0, 10.0, 16.0, 40.0)
      }
      if (n > 0.2) {
        light(x + 10.0, -40.0, 150.0, 68719460464.0, 1.0)
        light(x + 10.0, 2.0, 110.0, 68719458400.0, 0.6)
        c.fillStyle = 54978932936.0
        for i in rng(0.0, 3.0) {
          var a = G.t * (3.0 + i) + i * 2.0 + px
          c.fillRect(x + 10.0 + cos(a) * 9.0, -54.0 + sin(a * 1.3) * 7.0, 1.2, 1.2)
        }
      }
    }
  }
}
func drawCamps(_ c: Ctx) {
  if !isHide() {
    for cx in [CAMPW, CAMPE] {
      if (abs(cx - V.cx) > V.w / V.s + 200.0) {
        continue
      }
      for __e301_88 in [[-50.0, 1.0], [46.0, 0.8]] {
        let dx = __e301_88[0]
        let s = __e301_88[1]
        c.fillStyle = 13740539904.0
        c.beginPath()
        c.ellipse(cx + dx, 2.0, 34.0 * s, 5.0, 0.0, 0.0, TAU)
        c.fill()
        c.fillStyle = 68716183452.0
        c.beginPath()
        c.moveTo(cx + dx - 30.0 * s, 0.0)
        c.lineTo(cx + dx, -34.0 * s)
        c.lineTo(cx + dx + 30.0 * s, 0.0)
        c.fill()
        c.fillStyle = 68713748858.0
        c.beginPath()
        c.moveTo(cx + dx, -34.0 * s)
        c.lineTo(cx + dx + 30.0 * s, 0.0)
        c.lineTo(cx + dx + 10.0 * s, 0.0)
        c.fill()
        c.fillStyle = 68705723420.0
        c.beginPath()
        c.moveTo(cx + dx - 8.0 * s, 0.0)
        c.lineTo(cx + dx, -20.0 * s)
        c.lineTo(cx + dx + 6.0 * s, 0.0)
        c.fill()
      }
      for q in rng(0.0, 6.0) {
        var u = ((G.t * 0.16 + q / 6.0) % 1.0 + 1.0) % 1.0
        c.fillStyle = RGBA(200.0, 196.0, 190.0, 0.22 * (1.0 - u))
        c.beginPath()
        c.arc(cx + sin(u * 5.0 + q) * 5.0 + u * 14.0, -26.0 - u * 70.0, 3.0 + u * 9.0, 0.0, TAU)
        c.fill()
      }
      c.fillStyle = 68708616764.0
      c.fillRect(cx - 9.0, -3.0, 18.0, 3.0)
      for q in rng(0.0, 7.0) {
        c.fillStyle = shade(68711776888.0, hash(q + cx) * 0.3 - 0.15)
        c.beginPath()
        c.ellipse(cx - 10.0 + q * 3.4, -0.6, 2.2, 1.5, 0.0, 0.0, TAU)
        c.fill()
      }
      c.strokeStyle = 68705724968.0
      c.lineWidth = 1.1
      c.beginPath()
      c.moveTo(cx - 11.0, 0.0)
      c.lineTo(cx, -24.0)
      c.lineTo(cx + 11.0, 0.0)
      c.moveTo(cx, -24.0)
      c.lineTo(cx + 2.0, -1.0)
      c.moveTo(cx, -24.0)
      c.lineTo(cx, -13.0)
      c.stroke()
      c.fillStyle = 68704541214.0
      c.beginPath()
      c.arc(cx, -10.0, 4.0, 0.0, Double.pi)
      c.fill()
      c.fillRect(cx - 4.6, -11.0, 9.2, 1.4)
      for __e305_4 in [[cx - 24.0, 68710709802.0], [cx + 22.0, 68706523754.0]] {
        let bx2 = __e305_4[0]
        let bc = __e305_4[1]
        c.fillStyle = bc
        c.beginPath()
        c.roundRect(bx2 - 9.0, -3.4, 18.0, 3.4, 1.6)
        c.fill()
        c.fillStyle = 68716906912.0
        c.beginPath()
        c.arc(bx2 - 8.0, -2.0, 2.2, 0.0, TAU)
        c.fill()
      }
      c.strokeStyle = 68716906656.0
      c.lineWidth = 0.7
      c.beginPath()
      c.moveTo(cx - 50.0, -34.0)
      c.quadraticCurveTo(cx - 2.0, -22.0, cx + 46.0, -27.0)
      c.stroke()
      for q in rng(0.0, 4.0) {
        var lx = cx - 34.0 + q * 18.0
        var ly = -31.0 + abs(q - 1.5) * (-1.4) + 4.0
        var sw = sin(G.t * 1.6 + q) * 0.8
        c.fillStyle = [68714383930.0, 68717961424.0, 68706855562.0, 68716972451.0][q]
        c.beginPath()
        c.moveTo(lx, ly)
        c.lineTo(lx + 7.0, ly + 0.6)
        c.lineTo(lx + 6.4 + sw, ly + 9.0)
        c.lineTo(lx + 0.6 + sw, ly + 8.4)
        c.fill()
      }
      do {
        var K2 = bx(c)
        K2.wheel(cx - 86.0, 11.0, 0.2)
        K2.sack(cx + 70.0, 0.8)
        K2.barrel(cx - 70.0, 0.7)
        c.fillStyle = 68712108184.0
        c.beginPath()
        c.moveTo(cx + 14.0, -1.0)
        c.lineTo(cx + 15.0, -6.0)
        c.lineTo(cx + 19.0, -6.0)
        c.lineTo(cx + 20.0, -1.0)
        c.fill()
        c.fillRect(cx + 19.6, -5.0, 2.4, 1.0)
      }
      fire(c, cx, -2.0, 0.8)
      c.fillStyle = 68709665328.0
      c.fillRect(cx + 84.0, -30.0, 3.0, 30.0)
      c.fillStyle = 68716906912.0
      c.fillRect(cx + 76.0, -30.0, 20.0, 12.0)
      c.fillStyle = 68711754530.0
      c.font = "7px " + FONT
      c.textAlign = "center"
      c.fillText("CAMP", cx + 86.0, -21.5)
    }
  }
  if (TOWNS[T.i].kind != "hideout") {
    return
  }
  do {
    var wx2 = -720.0
    var tw2 = TOWNS[T.i]
    if (abs(wx2 - V.cx) < V.w / V.s + 100.0) {
      c.fillStyle = 68709665328.0
      c.fillRect(wx2 - 2.0, -50.0, 4.0, 50.0)
      c.fillStyle = 17179869184.0
      c.fillRect(wx2 - 21.0, -78.0, 44.0, 40.0)
      c.fillStyle = 68717828278.0
      c.fillRect(wx2 - 22.0, -80.0, 44.0, 40.0)
      c.fillStyle = 68706509848.0
      c.textAlign = "center"
      c.textBaseline = "middle"
      c.font = "8px " + FONT
      c.fillText("WANTED", wx2, -73.0)
      c.fillStyle = 68711773272.0
      c.fillRect(wx2 - 10.0, -68.0, 20.0, 14.0)
      c.fillStyle = 68705459220.0
      c.beginPath()
      c.arc(wx2, -62.0, 3.4, 0.0, TAU)
      c.fill()
      c.fillRect(wx2 - 5.0, -58.6, 10.0, 4.6)
      c.beginPath()
      c.ellipse(wx2, -65.0, 6.4, 1.4, 0.0, 0.0, TAU)
      c.fill()
      c.fillStyle = 68706509848.0
      c.font = "5px " + FONT
      c.fillText(tw2.bossN.toUpperCase(), wx2, -49.4)
      c.fillStyle = 68711754530.0
      c.font = "6.4px " + FONT
      c.fillText(str(tw2.bounty) + " COINS", wx2, -43.4)
      if T.won {
        c.save()
        c.translate(wx2, -60.0)
        c.rotate(-0.3)
        c.strokeStyle = 68713196068.0
        c.lineWidth = 1.6
        c.strokeRect(-17.0, -6.0, 34.0, 12.0)
        c.fillStyle = 68713196068.0
        c.font = "9px " + FONT
        c.fillText("PAID", 0.0, 0.6)
        c.restore()
      }
    }
  }
  var h = T.hide
  var x = HIDEX
  if (abs(x - V.cx) > V.w / V.s + 300.0) {
    return
  }
  var rk = mixh(shade(TOWNS[T.i].near, -0.3), 68713400876.0, 0.62)
  var rk2 = mixh(shade(TOWNS[T.i].near, -0.48), 68709658402.0, 0.62)
  var rk3 = mixh(shade(TOWNS[T.i].near, -0.14), 68716293180.0, 0.62)
  c.fillStyle = rk
  c.beginPath()
  c.moveTo(x - 230.0, 0.0)
  c.lineTo(x - 214.0, -74.0)
  c.lineTo(x - 176.0, -96.0)
  c.lineTo(x - 150.0, -150.0)
  c.lineTo(x - 108.0, -164.0)
  c.lineTo(x - 84.0, -120.0)
  c.lineTo(x - 58.0, -132.0)
  c.lineTo(x - 34.0, -70.0)
  c.lineTo(x - 4.0, -40.0)
  c.lineTo(x + 14.0, 0.0)
  c.fill()
  c.fillStyle = rk2
  c.beginPath()
  c.moveTo(x - 108.0, -164.0)
  c.lineTo(x - 84.0, -120.0)
  c.lineTo(x - 58.0, -132.0)
  c.lineTo(x - 34.0, -70.0)
  c.lineTo(x - 4.0, -40.0)
  c.lineTo(x + 14.0, 0.0)
  c.lineTo(x - 76.0, 0.0)
  c.lineTo(x - 92.0, -70.0)
  c.fill()
  c.fillStyle = rk3
  c.beginPath()
  c.moveTo(x - 214.0, -74.0)
  c.lineTo(x - 176.0, -96.0)
  c.lineTo(x - 150.0, -150.0)
  c.lineTo(x - 140.0, -150.0)
  c.lineTo(x - 166.0, -90.0)
  c.lineTo(x - 200.0, -66.0)
  c.fill()
  c.strokeStyle = rk2
  c.lineWidth = 1.4
  c.beginPath()
  c.moveTo(x - 150.0, -150.0)
  c.lineTo(x - 136.0, -80.0)
  c.lineTo(x - 150.0, -30.0)
  c.moveTo(x - 180.0, -94.0)
  c.lineTo(x - 170.0, -40.0)
  c.stroke()
  c.strokeStyle = 15133032076.0
  c.lineWidth = 1.6
  for i in rng(0.0, 6.0) {
    var yy = -18.0 - i * 22.0
    var xa = x - 226.0 + i * 10.0
    var xb = x - 112.0 - i * 2.0
    c.beginPath()
    c.moveTo(xa, yy)
    c.lineTo((xa + xb) / 2.0, yy - 3.0)
    c.lineTo(xb, yy + 1.0)
    c.stroke()
  }
  c.strokeStyle = 17182494218.0
  c.lineWidth = 1.2
  for i in rng(0.0, 5.0) {
    var yy = -12.0 - i * 24.0
    c.beginPath()
    c.moveTo(x - 88.0 + i * 4.0, yy)
    c.lineTo(((x - 30.0 - i * 8.0 > x - 88.0 + i * 4.0) ? x - 30.0 - i * 8.0 : x - 80.0), yy + 3.0)
    c.stroke()
  }
  c.save()
  c.beginPath()
  c.moveTo(x - 230.0, 0.0)
  c.lineTo(x - 214.0, -74.0)
  c.lineTo(x - 176.0, -96.0)
  c.lineTo(x - 150.0, -150.0)
  c.lineTo(x - 108.0, -164.0)
  c.lineTo(x - 84.0, -120.0)
  c.lineTo(x - 58.0, -132.0)
  c.lineTo(x - 34.0, -70.0)
  c.lineTo(x - 4.0, -40.0)
  c.lineTo(x + 14.0, 0.0)
  c.clip()
  for q in rng(0.0, 13.0) {
    var yy = -12.0 - q * 12.0 - hash(q * 3.1) * 4.0
    var tk = 1.2 + hash(q * 5.3) * 2.6
    c.fillStyle = ((q % 3.0 == 0.0) ? rgba(shade(rk, 0.28), 0.3) : rgba(shade(rk2, -0.25), 0.28))
    c.beginPath()
    c.moveTo(x - 240.0, yy)
    c.lineTo(x + 20.0, yy - 7.0)
    c.lineTo(x + 20.0, yy - 7.0 + tk)
    c.lineTo(x - 240.0, yy + tk)
    c.fill()
  }
  var rg = c.createLinearGradient(0.0, -170.0, 0.0, 0.0)
  rg.addColorStop(0.0, rgba(shade(rk, 0.4), 0.3))
  rg.addColorStop(0.5, rgba(rk, 0.0))
  rg.addColorStop(1.0, 20620511750.0)
  c.fillStyle = rg
  c.fillRect(x - 240.0, -170.0, 260.0, 170.0)
  c.restore()
  c.strokeStyle = rgba(shade(rk3, 0.35), 0.8)
  c.lineWidth = 1.3
  c.lineJoin = "round"
  c.beginPath()
  c.moveTo(x - 214.0, -74.0)
  c.lineTo(x - 176.0, -96.0)
  c.lineTo(x - 150.0, -150.0)
  c.lineTo(x - 108.0, -164.0)
  c.stroke()
  for q in rng(0.0, 16.0) {
    var rx = x - 244.0 + q * 17.0 + hash(q * 2.7) * 9.0
    var rr = 2.5 + hash(q * 4.1) * 5.5
    c.fillStyle = 13740539904.0
    c.beginPath()
    c.ellipse(rx + 1.0, 0.8, rr * 1.2, rr * 0.4, 0.0, 0.0, TAU)
    c.fill()
    c.fillStyle = ((q % 2.0 != 0.0) ? rk : rk3)
    c.beginPath()
    c.ellipse(rx, -rr * 0.5, rr, rr * 0.7, 0.0, 0.0, TAU)
    c.fill()
    c.fillStyle = 8254390271.0
    c.beginPath()
    c.ellipse(rx - rr * 0.25, -rr * 0.78, rr * 0.4, rr * 0.2, 0.0, 0.0, TAU)
    c.fill()
  }
  c.fillStyle = 68707563046.0
  c.fillRect(x - 292.0, -13.0, 2.4, 13.0)
  c.fillRect(x - 262.0, -13.0, 2.4, 13.0)
  c.fillRect(x - 294.0, -12.0, 36.0, 2.2)
  c.fillStyle = 68709658146.0
  c.beginPath()
  c.ellipse(x - 276.0, -14.0, 6.0, 3.0, 0.0, Double.pi, TAU)
  c.fill()
  c.fillStyle = 68705723420.0
  c.fillRect(x - 283.0, -13.5, 14.0, 1.4)
  c.fillStyle = 68707563046.0
  c.fillRect(x - 331.0, -26.0, 2.4, 26.0)
  c.fillStyle = 68716972451.0
  c.fillRect(x - 342.0, -27.0, 24.0, 10.0)
  c.fillStyle = 68710702100.0
  c.fillRect(x - 339.0, -24.0, 18.0, 1.3)
  c.fillRect(x - 339.0, -21.0, 12.0, 1.3)
  c.fillStyle = 68718027472.0
  c.beginPath()
  c.ellipse(x - 330.0, -31.0, 3.4, 2.6, 0.0, 0.0, TAU)
  c.fill()
  c.fillStyle = 68704539664.0
  c.fillRect(x - 331.8, -31.6, 1.2, 1.2)
  c.fillRect(x - 329.4, -31.6, 1.2, 1.2)
  c.fillStyle = 68705724968.0
  c.fillRect(x + 24.0, -40.0, 2.0, 40.0)
  c.fillRect(x + 24.0, -40.0, 9.0, 1.6)
  c.fillStyle = ((SK.night > 0.2) ? 68719466890.0 : 68714866026.0)
  c.fillRect(x + 30.0, -38.0, 4.4, 6.0)
  if ((SK.night > 0.2) && h.alive) {
    light(x + 32.0, -34.0, 120.0, 68719458400.0, 0.9)
  }
  c.fillStyle = rk
  c.beginPath()
  c.moveTo(x + 170.0, 0.0)
  c.lineTo(x + 182.0, -34.0)
  c.lineTo(x + 210.0, -46.0)
  c.lineTo(x + 232.0, -20.0)
  c.lineTo(x + 240.0, 0.0)
  c.fill()
  c.fillStyle = rk2
  c.beginPath()
  c.moveTo(x + 210.0, -46.0)
  c.lineTo(x + 232.0, -20.0)
  c.lineTo(x + 240.0, 0.0)
  c.lineTo(x + 206.0, 0.0)
  c.fill()
  if (h.alive && (SK.day != 0.0)) {
    c.strokeStyle = 54964131346.0
    c.lineCap = "round"
    for i in rng(0.0, 3.0) {
      var a = G.t * (0.32 + i * 0.05) + i * 2.1
      var vx = x + 70.0 + cos(a) * (90.0 + i * 24.0)
      var vy = -250.0 - i * 16.0 + sin(a) * 22.0
      var dz = 0.7 + 0.3 * sin(a)
      var wg = (11.0 + sin(G.t * 1.3 + i) * 1.5) * dz
      c.lineWidth = 1.8 * dz
      c.beginPath()
      c.moveTo(vx - wg, vy - 3.0 * dz)
      c.quadraticCurveTo(vx - wg * 0.4, vy + 1.0, vx, vy)
      c.quadraticCurveTo(vx + wg * 0.4, vy + 1.0, vx + wg, vy - 3.0 * dz)
      c.stroke()
    }
  }
  if h.alive {
    var K = bx(c)
    c.fillStyle = 17179869184.0
    c.fillRect(x - 40.0, 2.0, 200.0, 5.0)
    c.fillStyle = 68707564076.0
    c.fillRect(x - 136.0, -196.0, 3.0, 34.0)
    c.fillRect(x - 106.0, -196.0, 3.0, 34.0)
    K.planks(x - 142.0, -176.0, 46.0, 10.0, 68708616766.0, true, 6.0)
    c.fillStyle = 68705723422.0
    c.beginPath()
    c.moveTo(x - 146.0, -196.0)
    c.lineTo(x - 119.0, -210.0)
    c.lineTo(x - 92.0, -196.0)
    c.fill()
    c.fillStyle = ((SK.night > 0.3) ? 68719466890.0 : 68711774810.0)
    c.fillRect(x - 121.0, -192.0, 4.0, 5.0)
    if (SK.night > 0.3) {
      light(x - 119.0, -188.0, 90.0, 68719457370.0, 0.8)
    }
    c.fillStyle = 68705723422.0
    c.fillRect(x - 119.6, -230.0, 1.4, 21.0)
    c.fillStyle = 68704014354.0
    c.beginPath()
    c.moveTo(x - 118.0, -229.0)
    for q in rng(1.0, 6.0 + 1.0) {
      c.lineTo(x - 118.0 + q * 3.4, -229.0 + sin(G.t * 4.0 + q * 0.9) * 1.3 * q / 6.0)
    }
    for q in rngDown(6.0, 0.0) {
      c.lineTo(x - 118.0 + q * 3.4, -218.0 + sin(G.t * 4.0 + q * 0.9 + 0.5) * 1.3 * q / 6.0)
    }
    c.fill()
    c.fillStyle = 68718027472.0
    c.beginPath()
    c.arc(x - 108.0 + sin(G.t * 4.0 + 2.6) * 0.5, -223.5, 2.0, 0.0, TAU)
    c.fill()
    for i in rng(0.0, 7.0) {
      var px = x - 36.0 + i * 7.0
      var hh = 44.0 - i * 5.0 % 4.0 * 3.0
      c.fillStyle = ((i % 2.0 != 0.0) ? 68708747834.0 : 68707893300.0)
      c.beginPath()
      c.moveTo(px, 0.0)
      c.lineTo(px, -hh + 5.0)
      c.lineTo(px + 3.5, -hh)
      c.lineTo(px + 7.0, -hh + 5.0)
      c.lineTo(px + 7.0, 0.0)
      c.fill()
    }
    K.planks(x + 18.0, -46.0, 78.0, 46.0, 68708616766.0, true, 7.0)
    c.fillStyle = 68705723422.0
    c.beginPath()
    c.moveTo(x + 10.0, -44.0)
    c.lineTo(x + 52.0, -66.0)
    c.lineTo(x + 104.0, -44.0)
    c.fill()
    c.fillStyle = 13740539904.0
    c.beginPath()
    c.moveTo(x + 52.0, -66.0)
    c.lineTo(x + 104.0, -44.0)
    c.lineTo(x + 52.0, -44.0)
    c.fill()
    c.fillStyle = 68704211213.0
    c.fillRect(x + 30.0, -29.0, 15.0, 29.0)
    c.fillStyle = 68706511906.0
    c.fillRect(x + 28.0, -31.0, 19.0, 2.5)
    c.fillStyle = 68706511906.0
    c.fillRect(x + 60.0, -36.0, 20.0, 16.0)
    c.fillStyle = ((SK.night > 0.3) ? 68719457370.0 : 68705461792.0)
    c.fillRect(x + 62.0, -34.0, 16.0, 12.0)
    c.fillStyle = 68706511906.0
    c.fillRect(x + 69.3, -34.0, 1.4, 12.0)
    if (SK.night > 0.3) {
      light(x + 70.0, -28.0, 80.0, 68719457370.0, 0.75)
    }
    c.fillStyle = 68705461280.0
    c.fillRect(x + 84.0, -78.0, 7.0, 14.0)
    c.fillStyle = 68707564076.0
    c.beginPath()
    c.moveTo(x + 100.0, -40.0)
    c.lineTo(x + 150.0, -30.0)
    c.lineTo(x + 150.0, -27.0)
    c.lineTo(x + 100.0, -37.0)
    c.fill()
    c.fillRect(x + 146.0, -30.0, 3.0, 30.0)
    c.fillStyle = 68711774810.0
    c.fillRect(x + 108.0, -9.0, 30.0, 9.0)
    c.fillStyle = 68709669444.0
    c.fillRect(x + 108.0, -9.0, 30.0, 2.0)
    c.fillStyle = 68707564076.0
    c.fillRect(x + 160.0, -84.0, 3.0, 84.0)
    var wv = G.t * 3.0
    c.fillStyle = 68704146202.0
    c.beginPath()
    c.moveTo(x + 163.0, -84.0)
    for i in rng(0.0, 6.0 + 1.0) {
      c.lineTo(x + 163.0 + i * 4.4, -84.0 + sin(wv + i * 0.8) * 2.0 * (i / 6.0))
    }
    for i in rngDown(6.0, 0.0) {
      c.lineTo(x + 163.0 + i * 4.4, -66.0 + sin(wv + i * 0.8) * 2.0 * (i / 6.0))
    }
    c.fill()
    c.fillStyle = 68717961424.0
    c.beginPath()
    c.arc(x + 175.0, -77.0, 3.6, 0.0, TAU)
    c.fill()
    c.fillRect(x + 172.6, -74.5, 4.8, 3.0)
    c.fillStyle = 68704146202.0
    c.fillRect(x + 173.4, -78.0, 1.4, 1.6)
    c.fillRect(x + 175.6, -78.0, 1.4, 1.6)
    c.fillStyle = 68708615730.0
    c.fillRect(x + 196.0, -18.0, 2.5, 18.0)
    c.fillRect(x + 226.0, -18.0, 2.5, 18.0)
    c.fillRect(x + 193.0, -20.0, 39.0, 2.6)
    fire(c, x + 128.0, -2.0, 1.1)
    K.barrel(x + 6.0)
    K.barrel(x - 6.0, 0.85)
    K.crate(x + 152.0, 13.0)
    K.crate(x + 164.0, 9.0)
    if (h.hp < h.max) {
      c.fillStyle = 37782290432.0
      c.beginPath()
      c.roundRect(x + 14.0, -84.0, 86.0, 7.0, 3.5)
      c.fill()
      c.fillStyle = 68716873006.0
      c.beginPath()
      c.roundRect(x + 15.0, -83.0, 84.0 * clamp(h.hp / h.max, 0.0, 1.0), 5.0, 2.5)
      c.fill()
    }
  } else {
    c.fillStyle = 68704540178.0
    for i in rng(0.0, 9.0) {
      c.save()
      c.translate(x + 6.0 + i * 16.0, 0.0)
      c.rotate((hash(i) - 0.5) * 0.7)
      c.fillRect(-2.0, -18.0 - hash(i * 3.0) * 26.0, 4.0, 44.0)
      c.restore()
    }
    c.fillStyle = 34361052682.0
    c.beginPath()
    c.ellipse(x + 70.0, 2.0, 90.0, 7.0, 0.0, 0.0, TAU)
    c.fill()
    if (h.burn > 0.0) {
      for i in rng(0.0, 5.0) {
        fire(c, x + 10.0 + i * 26.0, -6.0, 1.7)
      }
    }
  }
}
func drawCastShadows(_ c: Ctx) {
  var k = SK.shx
  if ((abs(k) < 0.12) || isHide()) {
    return
  }
  setCam(c)
  c.fillStyle = RGBA(24.0, 14.0, 34.0, 0.2 * abs(k))
  for key in BKEYS {
    var b = T.b[key]
    if (((b.lvl == 0.0) || TOWNS[T.i].skip.jincludes(key)) || (abs(DEF[key].x - V.cx) > V.w / V.s + 200.0)) {
      continue
    }
    var sp = sprite(key, b.lvl)
    var x = DEF[key].x
    var len = sp.top * 1.1 * k
    var dp = min(70.0, sp.top * 0.3 * abs(k) + 8.0)
    c.beginPath()
    c.moveTo(x + sp.bx0, 5.0)
    c.lineTo(x + sp.bx1, 5.0)
    c.lineTo(x + sp.bx1 + len, 5.0 + dp)
    c.lineTo(x + sp.bx0 + len, 5.0 + dp)
    c.fill()
  }
}
func boulder(_ c: Ctx, _ x: Double, _ y: Double, _ r: Double, _ col: Double, _ sd: Double) {
  c.fillStyle = col
  c.beginPath()
  for i in rng(0.0, 8.0) {
    var a = i / 8.0 * 6.283
    var rr = r * (0.8 + hash(sd + i * 3.1) * 0.3)
    var px = x + cos(a) * rr
    var py = y - r * 0.8 + sin(a) * rr * 0.82
    if (i == 0.0) {
      c.moveTo(px, py)
    } else {
      c.lineTo(px, py)
    }
  }
  c.closePath()
  c.fill()
  c.fillStyle = 11693714632.0
  c.beginPath()
  c.ellipse(x - r * 0.22, y - r * 1.2, r * 0.5, r * 0.24, -0.3, 0.0, 6.283)
  c.fill()
  c.fillStyle = 15116271616.0
  c.beginPath()
  c.ellipse(x + r * 0.15, y - r * 0.3, r * 0.66, r * 0.26, 0.15, 0.0, 6.283)
  c.fill()
  c.strokeStyle = 17179869184.0
  c.lineWidth = 0.7
  c.beginPath()
  c.moveTo(x - r * 0.5, y - r * 0.9)
  c.lineTo(x - r * 0.1, y - r * 0.55)
  c.lineTo(x + r * 0.3, y - r * 0.7)
  c.stroke()
}
func drawEdges(_ c: Ctx) {
  var tw = TOWNS[T.i]
  var hw = V.w / 2.0 / V.s + 60.0
  setCam(c)
  if (((T.i == 0.0) && !isHide()) && (-HALF - 62.0 > V.cx - hw - 300.0)) {
    var x1 = -HALF - 62.0
    var x0 = x1 - 250.0
    c.fillStyle = lgr(c, 0.0, 120.0, 68708611364.0, 68703553029.0)
    c.beginPath()
    c.moveTo(x0, -1.0)
    c.lineTo(x0 + 16.0, 38.0)
    c.lineTo(x0 + 7.0, 84.0)
    c.lineTo(x0 + 26.0, 150.0)
    c.lineTo(x0 + 20.0, 300.0)
    c.lineTo(x1 - 22.0, 300.0)
    c.lineTo(x1 - 30.0, 150.0)
    c.lineTo(x1 - 9.0, 92.0)
    c.lineTo(x1 - 18.0, 40.0)
    c.lineTo(x1, -1.0)
    c.closePath()
    c.fill()
    c.fillStyle = rgba(tw.dirt2, 0.55)
    c.beginPath()
    c.moveTo(x0, -1.0)
    c.lineTo(x0 + 16.0, 38.0)
    c.lineTo(x0 + 7.0, 84.0)
    c.lineTo(x0 + 26.0, 150.0)
    c.lineTo(x0 + 20.0, 300.0)
    c.lineTo(x0 + 56.0, 300.0)
    c.lineTo(x0 + 62.0, 150.0)
    c.lineTo(x0 + 40.0, 84.0)
    c.lineTo(x0 + 48.0, 36.0)
    c.lineTo(x0 + 30.0, -1.0)
    c.closePath()
    c.fill()
    c.fillStyle = 27481079808.0
    c.beginPath()
    c.moveTo(x1, -1.0)
    c.lineTo(x1 - 18.0, 40.0)
    c.lineTo(x1 - 9.0, 92.0)
    c.lineTo(x1 - 30.0, 150.0)
    c.lineTo(x1 - 22.0, 300.0)
    c.lineTo(x1 - 70.0, 300.0)
    c.lineTo(x1 - 64.0, 150.0)
    c.lineTo(x1 - 44.0, 92.0)
    c.lineTo(x1 - 52.0, 40.0)
    c.lineTo(x1 - 40.0, -1.0)
    c.closePath()
    c.fill()
    c.fillStyle = 15133038250.0
    for i in rng(0.0, 4.0) {
      c.fillRect(x0 + 18.0 + i * 6.0, 30.0 + i * 27.0, 22.0 - i * 3.0, 2.2)
    }
    c.strokeStyle = 11005838486.0
    c.lineWidth = 1.2
    for i in rng(0.0, 5.0) {
      var yy = 12.0 + i * 22.0
      c.beginPath()
      c.moveTo(x1 - 4.0 - i * 3.0, yy)
      c.lineTo(x1 - 13.0 - i * 3.4, yy + 9.0)
      c.stroke()
      c.beginPath()
      c.moveTo(x0 + 4.0 + i * 3.0, yy + 5.0)
      c.lineTo(x0 + 12.0 + i * 3.2, yy + 13.0)
      c.stroke()
    }
    c.fillStyle = 34367647950.0
    c.fillRect(x0 + 58.0, 96.0, x1 - x0 - 124.0, 2.6)
    c.fillStyle = 37797426943.0
    for i in rng(0.0, 5.0) {
      var gx = x0 + 64.0 + (i * 37.0 + G.t * 9.0) % (x1 - x0 - 140.0)
      c.fillRect(gx, 96.6, 7.0, 1.0)
    }
    c.strokeStyle = 54964130834.0
    c.lineWidth = 1.1
    for i in rng(0.0, 3.0) {
      var a = G.t * (0.32 + i * 0.07) + i * 2.1
      var bx = (x0 + x1) / 2.0 + cos(a) * (70.0 + i * 22.0)
      var by = -118.0 - i * 16.0 + sin(a) * 14.0
      var fl = 3.0 + sin(G.t * 2.0 + i) * 0.8
      c.beginPath()
      c.moveTo(bx - 7.0, by - fl)
      c.quadraticCurveTo(bx - 3.0, by - fl * 0.2, bx, by)
      c.quadraticCurveTo(bx + 3.0, by - fl * 0.2, bx + 7.0, by - fl)
      c.stroke()
    }
    c.fillStyle = tw.dirt2
    c.fillRect(x1 - 3.0, -1.5, 9.0, 3.0)
    c.fillRect(x0 - 6.0, -1.5, 9.0, 3.0)
    func post(_ px: Double, _ h: Double) {
      c.fillStyle = 68707693090.0
      c.fillRect(px - 2.2, -h, 4.4, h + 2.0)
      c.fillStyle = 17179869184.0
      c.fillRect(px + 0.6, -h, 1.6, h + 2.0)
      c.fillStyle = 68709665328.0
      c.fillRect(px - 3.0, -h - 2.0, 6.0, 2.4)
    }
    post(x1 + 8.0, 34.0)
    post(x1 + 40.0, 34.0)
    post(x0 - 8.0, 30.0)
    post(x0 - 38.0, 30.0)
    c.fillStyle = 68709993779.0
    c.fillRect(x1 - 34.0, -3.4, 78.0, 3.4)
    c.fillRect(x0 - 42.0, -3.4, 62.0, 3.4)
    c.fillStyle = 19243466752.0
    for i in rng(0.0, 9.0) {
      c.fillRect(x1 - 34.0 + i * 8.6, -3.4, 0.9, 3.4)
    }
    for i in rng(0.0, 7.0) {
      c.fillRect(x0 - 42.0 + i * 8.6, -3.4, 0.9, 3.4)
    }
    c.save()
    c.translate(x1 - 34.0, -2.0)
    c.rotate(-1.05)
    c.fillStyle = 68708745002.0
    c.fillRect(-26.0, -1.6, 26.0, 3.2)
    c.restore()
    c.save()
    c.translate(x1 - 36.0, -1.0)
    c.rotate(-1.4 + sin(G.t * 1.7) * 0.13)
    c.fillStyle = 68709993779.0
    c.fillRect(-18.0, -1.4, 18.0, 2.8)
    c.restore()
    c.strokeStyle = 68711770696.0
    c.lineWidth = 1.0
    c.beginPath()
    c.moveTo(x1 + 40.0, -33.0)
    c.lineTo(x1 + 8.0, -33.0)
    c.quadraticCurveTo(x1 - 20.0, -26.0, x1 - 30.0, 18.0 + sin(G.t * 1.3) * 3.0)
    c.stroke()
    c.beginPath()
    c.moveTo(x0 - 38.0, -29.0)
    c.lineTo(x0 - 8.0, -29.0)
    c.quadraticCurveTo(x0 + 12.0, -20.0, x0 + 16.0, 10.0 + sin(G.t * 1.1 + 2.0) * 3.0)
    c.stroke()
    var sx = x1 + 92.0
    c.fillStyle = 68709665328.0
    c.fillRect(sx - 2.0, -46.0, 4.0, 46.0)
    c.fillStyle = 17179869184.0
    c.fillRect(sx - 31.0, -57.4, 66.0, 13.0)
    c.fillStyle = 68713196068.0
    c.fillRect(sx - 33.0, -59.0, 66.0, 13.0)
    c.strokeStyle = 41237671126.0
    c.lineWidth = 0.8
    c.strokeRect(sx - 31.0, -57.0, 62.0, 9.0)
    c.fillStyle = 68718750934.0
    c.font = "7px " + FONT
    c.textAlign = "center"
    c.textBaseline = "middle"
    c.fillText("BRIDGE OUT", sx, -52.1)
    c.strokeStyle = 68706511390.0
    c.lineWidth = 0.8
    c.beginPath()
    c.moveTo(sx + 2.0, -40.0)
    c.lineTo(sx + 9.0, -40.0)
    c.lineTo(sx + 9.0, -36.0)
    c.stroke()
    c.fillStyle = 68705722392.0
    c.fillRect(sx + 6.6, -36.0, 4.8, 6.4)
    c.fillStyle = ((SK.night > 0.25) ? 68719466890.0 : 68715918474.0)
    c.fillRect(sx + 7.4, -35.2, 3.2, 4.6)
    if (SK.night > 0.25) {
      light(sx + 9.0, -33.0, 120.0, 68719456352.0, 0.95)
      light(x1 - 30.0, -4.0, 90.0, 68719456352.0, 0.45)
      c.globalCompositeOperation = "lighter"
      var fk = 0.8 + 0.2 * sin(G.t * 9.0)
      for i in rng(0.0, 3.0) {
        c.fillStyle = RGBA(255.0, 170.0, 70.0, 0.1 * SK.night * fk)
        c.beginPath()
        c.arc(sx + 9.0, -33.0, 10.0 + i * 12.0, 0.0, 6.283)
        c.fill()
      }
      c.globalCompositeOperation = "source-over"
    }
  }
  if ((!isFinal() && eastOpen()) && !isHide()) {
    var cx0 = EASTX() - 58.0
    if (abs(cx0 - V.cx) < hw + 140.0) {
      var rk = mixh(tw.mid, 68706511394.0, 0.35)
      for i in rng(0.0, 6.0) {
        boulder(c, cx0 - 78.0 + i * 30.0 + hash(i * 4.4) * 8.0, -1.0, 4.0 + hash(i * 8.2) * 5.0, rk, i * 11.0 + 7.0)
      }
    }
  }
  if (!isFinal() && !eastOpen()) {
    var bx0 = EASTX() - 58.0
    if (abs(bx0 - V.cx) < hw + 140.0) {
      c.fillStyle = 15116271616.0
      c.beginPath()
      c.ellipse(bx0, 2.0, 64.0, 5.0, 0.0, 0.0, 6.283)
      c.fill()
      if isHide() {
        func log(_ lx: Double, _ a: Double, _ l: Double) {
          c.save()
          c.translate(lx, 0.0)
          c.rotate(a)
          c.fillStyle = 68708613416.0
          c.fillRect(-l, -3.0, l, 6.0)
          c.fillStyle = 17179869184.0
          c.fillRect(-l, 0.6, l, 2.4)
          c.fillStyle = 68716905370.0
          c.beginPath()
          c.moveTo(-l, -3.0)
          c.lineTo(-l - 9.0, 0.0)
          c.lineTo(-l, 3.0)
          c.fill()
          c.restore()
        }
        for i in rng(0.0, 5.0) {
          log(bx0 - 36.0 + i * 18.0, 0.95, 58.0)
          log(bx0 - 36.0 + i * 18.0 + 10.0, 2.2, 58.0)
        }
        c.fillStyle = 68707693090.0
        c.fillRect(bx0 - 48.0, -17.0, 104.0, 5.0)
        c.fillStyle = 20619198464.0
        c.fillRect(bx0 - 48.0, -14.0, 104.0, 2.0)
        for i in rng(0.0, 2.0) {
          var tx = bx0 - 52.0 + i * 112.0
          var fk = sin(G.t * 11.0 + i * 2.0) * 1.2
          c.fillStyle = 68706511390.0
          c.fillRect(tx - 1.2, -44.0, 2.4, 44.0)
          c.fillStyle = 68719450682.0
          c.beginPath()
          c.moveTo(tx - 3.4, -44.0)
          c.quadraticCurveTo(tx + fk, -58.0 - fk, tx + 3.4, -44.0)
          c.fill()
          c.fillStyle = 68719468682.0
          c.beginPath()
          c.arc(tx, -45.5, 1.8, 0.0, 6.283)
          c.fill()
          if (SK.night > 0.25) {
            light(tx, -47.0, 105.0, 68719450682.0, 0.9)
          }
          c.globalCompositeOperation = "lighter"
          c.fillStyle = RGBA(255.0, 150.0, 60.0, 0.08 + 0.1 * SK.night)
          c.beginPath()
          c.arc(tx, -47.0, 16.0, 0.0, 6.283)
          c.fill()
          c.globalCompositeOperation = "source-over"
        }
      } else {
        var rk = mixh(tw.mid, 68706511394.0, 0.35)
        var rk2 = mixh(tw.far, 68705459222.0, 0.3)
        for i in rng(0.0, 7.0) {
          boulder(c, bx0 - 46.0 + i * 15.0 + hash(i * 7.7) * 6.0, -16.0 - hash(i * 2.3) * 16.0, 13.0 + hash(i * 5.1) * 8.0, ((i % 2.0 != 0.0) ? rk : rk2), i * 13.0 + 3.0)
        }
        for i in rng(0.0, 9.0) {
          boulder(c, bx0 - 58.0 + i * 14.5 + hash(i * 4.1) * 5.0, 1.0, 12.0 + hash(i * 9.3) * 10.0, ((i % 2.0 != 0.0) ? rk2 : rk), i * 17.0 + 40.0)
        }
        for i in rng(0.0, 10.0) {
          boulder(c, bx0 - 70.0 + hash(i * 3.3) * 150.0, 2.0, 3.0 + hash(i * 6.1) * 3.5, rk, i * 5.0 + 90.0)
        }
        for i in rng(0.0, 3.0) {
          var ph = (G.t * 0.22 + i * 0.37) % 1.0
          var px = bx0 - 30.0 + i * 26.0 + ph * 14.0 * ((i % 2.0 != 0.0) ? 1.0 : -1.0)
          var py = -34.0 + ph * ph * 34.0
          if (ph < 0.9) {
            c.fillStyle = rk2
            c.beginPath()
            c.arc(px, py, 1.6, 0.0, 6.283)
            c.fill()
          } else {
            c.fillStyle = RGBA(214.0, 186.0, 150.0, 0.4 * (1.0 - (ph - 0.9) * 10.0))
            c.beginPath()
            c.arc(px, -1.0, 4.0 + (ph - 0.9) * 40.0, 0.0, 6.283)
            c.fill()
          }
        }
      }
    }
  }
}
func eastOpen() -> Bool {
  return (T.i < TOWNS.length - 1.0) && (isHide() ? T.won : T.b.hall.lvl >= TOWNS[T.i].hallMax)
}
func drawRoadEast(_ c: Ctx) {
  if isFinal() {
    return
  }
  var EX = EASTX()
  var x = EX - 150.0
  if (abs(x - V.cx) > V.w / V.s + 200.0) {
    return
  }
  setCam(c)
  var last = T.i == TOWNS.length - 1.0
  var open = eastOpen()
  var K = bx(c)
  c.fillStyle = 15116271616.0
  c.fillRect(x - 3.0, 1.0, 30.0, 3.0)
  c.fillStyle = 68709665328.0
  c.fillRect(x - 2.0, -58.0, 4.0, 58.0)
  c.fillStyle = 13740539904.0
  c.fillRect(x + 0.6, -58.0, 1.4, 58.0)
  func board(_ y: Double, _ txt: String, _ bg: Double, _ ink: Double, _ arrow: Bool) {
    c.fillStyle = 17179869184.0
    c.fillRect(x - 30.0 + 1.4, y + 1.6, (arrow ? 74.0 : 66.0), 13.0)
    c.fillStyle = bg
    c.beginPath()
    c.moveTo(x - 30.0, y)
    c.lineTo(x + 36.0, y)
    if arrow {
      c.lineTo(x + 46.0, y + 6.5)
    }
    c.lineTo(x + 36.0, y + 13.0)
    c.lineTo(x - 30.0, y + 13.0)
    c.fill()
    c.strokeStyle = rgba(ink, 0.6)
    c.lineWidth = 0.8
    c.strokeRect(x - 28.0, y + 2.0, 62.0, 9.0)
    c.fillStyle = ink
    c.font = "7px " + FONT
    c.textAlign = "center"
    c.textBaseline = "middle"
    c.fillText(txt, x + 3.0, y + 6.9)
    c.fillStyle = 41222933510.0
    c.fillRect(x - 1.0, y + 2.4, 1.2, 1.2)
    c.fillRect(x - 1.0, y + 9.6, 1.2, 1.2)
  }
  if last {
    board(-56.0, "END OF THE LINE", 68718420670.0, 68706509848.0, false)
  } else {
    board(-56.0, (isHide() ? TOWNS[T.i + 1.0].name : "EAST ROAD"), 68718420670.0, 68706509848.0, true)
    board(-40.0, (open ? "ROAD OPEN" : "ROAD CLOSED"), (open ? 68706855476.0 : 68713196068.0), 68718750934.0, false)
  }
  var bxp = EX - 96.0
  c.fillStyle = 68708614192.0
  c.fillRect(bxp - 3.0, -26.0, 6.0, 26.0)
  c.fillRect(bxp + 66.0, -18.0, 4.0, 18.0)
  c.fillStyle = 68706513968.0
  c.fillRect(bxp - 6.0, -30.0, 12.0, 6.0)
  if !last {
    G.barA = ((G.barA == 0.0) ? 0.0 : G.barA) + ((open ? -1.25 : 0.0) - or(G.barA, 0.0)) * 0.06
    c.save()
    c.translate(bxp, -24.0)
    c.rotate(G.barA)
    for q in rng(0.0, 8.0) {
      c.fillStyle = ((q % 2.0 != 0.0) ? 68718553298.0 : 68714771500.0)
      c.fillRect(q * 9.0, -2.0, 9.0, 4.0)
    }
    c.fillStyle = 68706513968.0
    c.fillRect(-12.0, -3.0, 12.0, 6.0)
    c.restore()
  }
  K.barrel(bxp - 18.0, 0.8)
  K.crate(bxp + 78.0, 11.0)
  if (open && (G.mode == "play")) {
    var bob = sin(G.t * 4.0) * 4.0
    c.fillStyle = RGBA(255.0, 226.0, 160.0, 0.6 + 0.3 * sin(G.t * 4.0))
    for q in rng(0.0, 3.0) {
      c.beginPath()
      c.moveTo(x + 70.0 + q * 16.0 + bob, -34.0)
      c.lineTo(x + 80.0 + q * 16.0 + bob, -26.0)
      c.lineTo(x + 70.0 + q * 16.0 + bob, -18.0)
      c.lineTo(x + 74.0 + q * 16.0 + bob, -26.0)
      c.fill()
    }
  }
}
func drawWayside(_ c: Ctx) {
  if isFinal() {
    return
  }
  setCam(c)
  var hw = V.w / 2.0 / V.s + 140.0
  var a0 = V.cx - hw
  var a1 = V.cx + hw
  var hide = isHide()
  var tw = TOWNS[T.i]
  func open(_ x: Double) -> Bool {
    return (hide ? (abs(x - HIDEX) > 560.0) && (x > (-1250.0)) : ((x < (-1660.0)) || (x > 1840.0)) && (abs(x - CAMPW) > 190.0) && (abs(x - CAMPE) > 190.0) && (abs(x) < HALF - 90.0))
  }
  var dk = shade(tw.dirt2, -0.45)
  var wood = 68708614192.0
  c.strokeStyle = 48102250002.0
  c.lineWidth = 0.8
  do {
    var px = floor(a0 / 240.0) * 240.0
    while (px < a1) {
      defer {
        px += 240.0
      }
      if (!open(px) || !open(px + 240.0)) {
        continue
      }
      for wy in [-70.0, -66.0] {
        c.beginPath()
        c.moveTo(px - 7.0, wy)
        c.quadraticCurveTo(px + 120.0, wy + 13.0, px + 233.0, wy)
        c.stroke()
        c.beginPath()
        c.moveTo(px + 7.0, wy)
        c.quadraticCurveTo(px + 124.0, wy + 15.0, px + 247.0, wy)
        c.stroke()
      }
    }
  }
  do {
    var px = floor(a0 / 240.0) * 240.0
    while (px < a1 + 240.0) {
      defer {
        px += 240.0
      }
      if !open(px) {
        continue
      }
      var ln = (hash(px * 0.31) - 0.5) * 0.05
      c.save()
      c.translate(px, 0.0)
      c.rotate(ln)
      c.fillStyle = 13740539904.0
      c.beginPath()
      c.ellipse(3.0, 0.6, 9.0, 2.0, 0.0, 0.0, TAU)
      c.fill()
      c.fillStyle = wood
      c.fillRect(-1.6, -76.0, 3.2, 77.0)
      c.fillStyle = shade(wood, 0.25)
      c.fillRect(-1.6, -76.0, 1.0, 77.0)
      c.fillStyle = wood
      c.fillRect(-9.0, -71.0, 18.0, 2.4)
      c.fillRect(-9.0, -67.0, 18.0, 2.0)
      c.fillStyle = 68713169588.0
      for ix in [-8.0, 6.0] {
        c.fillRect(ix, -73.4, 2.0, 2.6)
        c.fillRect(ix, -69.2, 2.0, 2.4)
      }
      c.restore()
    }
  }
  do {
    var gx = floor(a0 / 170.0) * 170.0
    while (gx < a1) {
      defer {
        gx += 170.0
      }
      var h1 = hash(gx * 0.173 + T.i * 3.1)
      var x = gx + 40.0 + hash(gx * 0.71) * 90.0
      if (!open(x) || (h1 < 0.22)) {
        continue
      }
      var kind = floor(hash(gx * 0.37 + 1.7) * 6.0)
      var s = 0.8 + hash(gx * 0.53) * 0.5
      c.save()
      c.translate(x, 0.0)
      c.scale(s, s)
      c.fillStyle = 13740539904.0
      c.beginPath()
      c.ellipse(2.0, 0.8, 13.0, 2.4, 0.0, 0.0, TAU)
      c.fill()
      if (kind == 0.0) {
        for q in rng(0.0, 4.0) {
          var rx = -10.0 + q * 6.0 + hash(gx + q) * 3.0
          var rr = 4.0 + hash(gx * 2.0 + q) * 5.0
          c.fillStyle = shade(tw.dirt2, -0.15 + hash(q + gx) * 0.2)
          c.beginPath()
          c.ellipse(rx, -rr * 0.55, rr, rr * 0.7, 0.0, 0.0, TAU)
          c.fill()
          c.fillStyle = 9630121983.0
          c.beginPath()
          c.ellipse(rx - rr * 0.25, -rr * 0.8, rr * 0.45, rr * 0.22, 0.0, 0.0, TAU)
          c.fill()
        }
      } else if (kind == 1.0) {
        c.strokeStyle = 68707563562.0
        c.lineCap = "round"
        c.lineWidth = 3.0
        c.beginPath()
        c.moveTo(0.0, 0.0)
        c.lineTo(1.0, -20.0)
        c.stroke()
        c.lineWidth = 1.8
        c.beginPath()
        c.moveTo(1.0, -13.0)
        c.lineTo(-9.0, -25.0)
        c.moveTo(1.0, -18.0)
        c.lineTo(10.0, -30.0)
        c.moveTo(-5.0, -20.0)
        c.lineTo(-11.0, -21.0)
        c.moveTo(6.0, -25.0)
        c.lineTo(8.0, -33.0)
        c.stroke()
        c.lineCap = "butt"
      } else if (kind == 2.0) {
        c.strokeStyle = 68708614192.0
        c.lineWidth = 2.0
        c.beginPath()
        c.ellipse(0.0, -9.0, 9.0, 9.0, 0.0, 0.0, TAU)
        c.stroke()
        c.lineWidth = 1.1
        for q in rng(0.0, 4.0) {
          var a = q * Double.pi / 4.0 + 0.3
          c.beginPath()
          c.moveTo(-cos(a) * 9.0, -9.0 - sin(a) * 9.0)
          c.lineTo(cos(a) * 9.0, -9.0 + sin(a) * 9.0)
          c.stroke()
        }
        c.fillStyle = 68706511390.0
        c.beginPath()
        c.arc(0.0, -9.0, 2.0, 0.0, TAU)
        c.fill()
        c.fillStyle = wood
        c.fillRect(8.0, -4.0, 16.0, 2.2)
        c.fillRect(10.0, -7.0, 2.0, 7.0)
      } else if (kind == 3.0) {
        c.fillStyle = 68718027472.0
        c.beginPath()
        c.ellipse(0.0, -4.0, 5.0, 3.6, 0.0, 0.0, TAU)
        c.fill()
        c.fillRect(-2.4, -2.6, 4.8, 3.4)
        c.fillStyle = dk
        c.beginPath()
        c.arc(-1.8, -4.4, 1.1, 0.0, TAU)
        c.arc(1.8, -4.4, 1.1, 0.0, TAU)
        c.fill()
        c.strokeStyle = 68718027472.0
        c.lineWidth = 1.3
        c.beginPath()
        c.moveTo(-4.4, -5.4)
        c.quadraticCurveTo(-9.0, -7.0, -9.5, -11.0)
        c.moveTo(4.4, -5.4)
        c.quadraticCurveTo(9.0, -7.0, 9.5, -11.0)
        c.stroke()
      } else if (kind == 4.0) {
        c.fillStyle = wood
        c.fillRect(-1.2, -24.0, 2.4, 24.0)
        c.fillStyle = 68716972451.0
        c.beginPath()
        c.moveTo(-13.0, -23.0)
        c.lineTo(9.0, -23.0)
        c.lineTo(13.0, -19.5)
        c.lineTo(9.0, -16.0)
        c.lineTo(-13.0, -16.0)
        c.fill()
        c.fillStyle = 68706511390.0
        c.fillRect(-9.0, -20.6, 14.0, 1.1)
        c.fillRect(-9.0, -18.4, 9.0, 1.0)
      } else {
        c.strokeStyle = 68712102474.0
        c.lineWidth = 1.0
        for q in rng(0.0, 9.0) {
          var a = -Double.pi / 2.0 + (q - 4.0) * 0.24
          c.beginPath()
          c.moveTo(0.0, 0.0)
          c.quadraticCurveTo(cos(a) * 6.0, -7.0, cos(a) * 13.0, sin(a) * 13.0 - 1.0)
          c.stroke()
        }
        c.fillStyle = wood
        c.fillRect(14.0, -11.0, 1.8, 11.0)
        c.fillRect(27.0, -10.0, 1.8, 10.0)
        c.fillRect(12.0, -9.0, 19.0, 1.6)
        c.fillRect(12.0, -5.0, 19.0, 1.6)
      }
      c.restore()
    }
  }
}
var WLH = 0.0
var WLB = 0.0
func drawWayLife(_ c: Ctx) {
  if isFinal() {
    return
  }
  setCam(c)
  var hw = V.w / 2.0 / V.s + 140.0
  var a0 = V.cx - hw
  var a1 = V.cx + hw
  var hide = isHide()
  func open(_ x: Double) -> Bool {
    return (hide ? (abs(x - HIDEX) > 560.0) && (x > (-1250.0)) : ((x < (-1660.0)) || (x > 1840.0)) && (abs(x - CAMPW) > 190.0) && (abs(x - CAMPE) > 190.0) && (abs(x) < HALF - 90.0))
  }
  var FC: [Double] = [68718600762.0, 68717957194.0, 68714265304.0, 68717931130.0]
  do {
    var gx = floor(a0 / 110.0) * 110.0
    while (gx < a1) {
      defer {
        gx += 110.0
      }
      var x = gx + hash(gx * 0.91) * 80.0
      if (!open(x) || (hash(gx * 0.47 + 2.2) < 0.5)) {
        continue
      }
      var col = FC[floor(hash(gx * 0.29) * 4.0)]
      var n = 4.0 + floor(hash(gx * 0.13) * 5.0)
      for q in rng(0.0, n) {
        var fx = x + (hash(gx + q * 1.7) - 0.5) * 26.0
        var fh = 3.0 + hash(gx + q * 3.3) * 4.0
        var sw = sin(G.t * 1.6 + fx) * 0.8
        c.strokeStyle = 68708956730.0
        c.lineWidth = 0.7
        c.beginPath()
        c.moveTo(fx, 0.0)
        c.lineTo(fx + sw, -fh)
        c.stroke()
        c.fillStyle = col
        c.beginPath()
        c.arc(fx + sw, -fh, 1.3, 0.0, TAU)
        c.fill()
      }
    }
  }
  if (SK.night < 0.5) {
    do {
      var gx = floor(a0 / 430.0) * 430.0
      while (gx < a1) {
        defer {
          gx += 430.0
        }
        var bx0 = gx + 120.0 + hash(gx * 0.61) * 200.0
        if (!open(bx0) || (hash(gx * 0.83 + 4.4) < 0.45)) {
          continue
        }
        var d = bx0 - P.x
        var near = clamp((150.0 - abs(d)) / 150.0, 0.0, 1.0)
        var dir = ((d >= 0.0) ? 1.0 : -1.0)
        var x = bx0 + dir * near * 90.0
        var hop = ((near > 0.02) ? abs(sin(G.t * 13.0)) * 6.0 * min(1.0, near * 3.0) : 0.0)
        var f = ((near > 0.02) ? dir : ((hash(gx) > 0.5) ? 1.0 : -1.0))
        c.fillStyle = 13740539904.0
        c.beginPath()
        c.ellipse(x, 0.6, 5.0, 1.2, 0.0, 0.0, TAU)
        c.fill()
        c.save()
        c.translate(x, -hop)
        c.scale(f, 1.0)
        c.fillStyle = 68714470008.0
        c.beginPath()
        c.ellipse(0.0, -3.0, 4.2, 2.8, 0.0, 0.0, TAU)
        c.fill()
        c.beginPath()
        c.ellipse(3.6, -5.4, 2.0, 1.7, 0.0, 0.0, TAU)
        c.fill()
        c.fillStyle = 68712957028.0
        c.beginPath()
        c.ellipse(3.0, -9.0, 0.8, 2.8, -0.25, 0.0, TAU)
        c.fill()
        c.beginPath()
        c.ellipse(4.3, -8.8, 0.8, 2.6, 0.1, 0.0, TAU)
        c.fill()
        c.fillStyle = 68718421718.0
        c.beginPath()
        c.arc(-4.0, -3.4, 1.3, 0.0, TAU)
        c.fill()
        c.fillStyle = 68704539664.0
        c.fillRect(4.3, -5.9, 0.7, 0.7)
        c.restore()
      }
    }
  }
  if (SK.night < 0.6) {
    do {
      var px = floor(a0 / 240.0) * 240.0
      while (px < a1) {
        defer {
          px += 240.0
        }
        if ((!open(px) || !open(px + 240.0)) || (hash(px * 0.57 + 9.1) < 0.55)) {
          continue
        }
        var n = 2.0 + floor(hash(px * 0.33) * 4.0)
        var ck = floor(G.t / 3.7) + 1.0
        if (((WLB != ck) && (G.mode == "play")) && (abs(px + 120.0 - P.x) < 420.0)) {
          WLB = ck
          if (hash(ck * 1.7) > 0.4) {
            var f0 = 2500.0 + hash(ck) * 900.0
            tone(f0, 0.07, "sine", 0.022, 1.25, 0.0)
            tone(f0 * 1.2, 0.06, "sine", 0.02, 0.85, 0.11)
            tone(f0, 0.07, "sine", 0.02, 1.2, 0.24)
          }
        }
        for q in rng(0.0, n) {
          var u = 0.25 + q * 0.09 + hash(px + q) * 0.03
          var bx0 = px - 7.0 + u * 240.0
          var by = -70.0 + 26.0 * u * (1.0 - u)
          var fl = clamp((120.0 - abs(bx0 - P.x)) / 120.0, 0.0, 1.0)
          var x = bx0 + ((q % 2.0 != 0.0) ? 1.0 : -1.0) * fl * 34.0
          var y = by - fl * 52.0
          if (fl > 0.03) {
            var wg = sin(G.t * 22.0 + q) * 3.0
            c.strokeStyle = 68704672284.0
            c.lineWidth = 1.1
            c.beginPath()
            c.moveTo(x - 4.0, y - wg)
            c.lineTo(x, y)
            c.lineTo(x + 4.0, y - wg)
            c.stroke()
          } else {
            c.fillStyle = 68704672284.0
            c.beginPath()
            c.ellipse(x, y - 2.0, 1.5, 2.1, 0.0, 0.0, TAU)
            c.fill()
            c.beginPath()
            c.arc(x + 0.6, y - 4.2, 1.1, 0.0, TAU)
            c.fill()
          }
        }
      }
    }
  }
  if (SK.night > 0.55) {
    do {
      var gx = floor(a0 / 900.0) * 900.0
      while (gx < a1) {
        defer {
          gx += 900.0
        }
        var x = gx + 300.0 + hash(gx * 0.21) * 300.0
        if (!open(x) || (abs(x - P.x) < 170.0)) {
          continue
        }
        var howl = sin(G.t * 0.5 + gx) > 0.3
        var hk = gx * 7.0 + floor((G.t * 0.5 + gx) / TAU) + 1.0
        if ((howl && (WLH != hk)) && (G.mode == "play")) {
          WLH = hk
          tone(430.0, 1.2, "sine", 0.045, 1.85, 0.0)
          tone(790.0, 1.0, "sine", 0.035, 0.62, 1.15)
        }
        c.save()
        c.translate(x, -1.0)
        c.fillStyle = 68704409120.0
        c.beginPath()
        c.moveTo(-6.0, 0.0)
        c.lineTo(-5.0, -8.0)
        c.lineTo(-1.0, -12.0)
        c.lineTo(2.0, -12.0)
        c.lineTo(3.0, 0.0)
        c.fill()
        c.beginPath()
        c.moveTo(-6.0, 0.0)
        c.quadraticCurveTo(-12.0, -1.0, -11.0, -5.0)
        c.lineTo(-9.0, -4.0)
        c.quadraticCurveTo(-9.0, -1.0, -5.0, -2.0)
        c.fill()
        c.save()
        c.translate(1.0, -12.0)
        c.rotate((howl ? -0.9 : -0.1))
        c.beginPath()
        c.moveTo(-2.0, 1.0)
        c.lineTo(-1.5, -4.0)
        c.lineTo(0.0, -2.6)
        c.lineTo(1.2, -4.2)
        c.lineTo(2.0, -1.0)
        c.lineTo(7.0, 0.6)
        c.lineTo(2.0, 2.4)
        c.fill()
        c.restore()
        if howl {
          c.strokeStyle = 24054913023.0
          c.lineWidth = 0.7
          for q in rng(0.0, 3.0) {
            var r = 5.0 + q * 3.0 + G.t * 6.0 % 3.0
            c.beginPath()
            c.arc(4.0, -20.0, r, -1.3, -0.3)
            c.stroke()
          }
        }
        c.restore()
      }
    }
  }
}
func drawWisps(_ c: Ctx) {
  var w = T.wx
  var k = SK.day * (1.0 - clamp(w.storm + w.dust, 0.0, 1.0))
  if ((k < 0.05) || isFinal()) {
    return
  }
  setCam(c)
  var span = V.w / V.s + 300.0
  c.fillStyle = rgba(shade(TOWNS[T.i].dirt, 0.45), 0.1 * k)
  for i in rng(0.0, 9.0) {
    var u = ((hash(i * 2.9) + G.t * (0.012 + hash(i) * 0.012)) % 1.0 + 1.0) % 1.0
    var x = V.cx - span / 2.0 + u * span
    var y = 2.0 - hash(i * 4.1) * 7.0
    var l = 60.0 + hash(i * 6.3) * 90.0
    c.beginPath()
    c.ellipse(x, y, l, 1.6 + hash(i) * 1.4, 0.0, 0.0, TAU)
    c.fill()
  }
}
func drawTownLife(_ c: Ctx) {
  if (isHide() || isFinal()) {
    return
  }
  setCam(c)
  var hw = V.w / 2.0 / V.s + 160.0
  func vis(_ x: Double) -> Bool {
    return abs(x - V.cx) < hw
  }
  var hl = T.b.hall.lvl
  var n = SK.night
  if (hl >= 3.0) {
    var FL: [Double] = [68715558700.0, 68718551997.0, 68705803658.0]
    do {
      var px = -540.0
      while (px < 540.0) {
        defer {
          px += 270.0
        }
        if !vis(px + 170.0) {
          continue
        }
        var x0 = px + 47.0
        var x1 = px + 305.0
        c.strokeStyle = 54964788760.0
        c.lineWidth = 0.7
        c.beginPath()
        c.moveTo(x0, -61.0)
        c.quadraticCurveTo((x0 + x1) / 2.0, -45.0, x1, -61.0)
        c.stroke()
        for q in rng(1.0, 14.0) {
          var u = q / 14.0
          var fx = x0 + (x1 - x0) * u
          var fy = -61.0 + 32.0 * u * (1.0 - u)
          var sw = sin(G.t * 3.0 + q + px) * 1.2
          c.fillStyle = FL[q % 3.0]
          c.beginPath()
          c.moveTo(fx - 4.0, fy)
          c.lineTo(fx + 4.0, fy)
          c.lineTo(fx + sw, fy + 8.0)
          c.fill()
        }
      }
    }
  }
  if (n < 0.5) {
    for gx in [-150.0, 160.0, 640.0, -650.0] {
      if (!vis(gx) || ((abs(gx) > 300.0) && (hl < 3.0))) {
        continue
      }
      for q in rng(0.0, 4.0) {
        var bx0 = gx + q * 9.0 + hash(gx + q) * 5.0
        var fl = clamp((95.0 - abs(bx0 - P.x)) / 95.0, 0.0, 1.0)
        var x = bx0 + ((q % 2.0 != 0.0) ? 1.0 : -1.0) * fl * 46.0
        var y = 5.0 + q % 2.0 * 2.0 - fl * 70.0
        if (fl > 0.03) {
          var wg = sin(G.t * 24.0 + q) * 3.4
          c.strokeStyle = 68708754544.0
          c.lineWidth = 1.3
          c.beginPath()
          c.moveTo(x - 4.5, y - wg)
          c.lineTo(x, y)
          c.lineTo(x + 4.5, y - wg)
          c.stroke()
        } else {
          var pk = ((sin(G.t * 5.0 + q * 2.0 + gx) > 0.5) ? 1.6 : 0.0)
          var f = ((hash(gx * 3.0 + q) > 0.5) ? 1.0 : -1.0)
          c.fillStyle = 12364808192.0
          c.beginPath()
          c.ellipse(x, y + 0.5, 3.0, 0.8, 0.0, 0.0, TAU)
          c.fill()
          c.fillStyle = 68710268040.0
          c.beginPath()
          c.ellipse(x, y - 2.0, 2.8, 1.9, 0.0, 0.0, TAU)
          c.fill()
          c.fillStyle = 68708359786.0
          c.beginPath()
          c.arc(x + f * 2.4, y - 3.6 + pk, 1.3, 0.0, TAU)
          c.fill()
          c.fillStyle = 68716896826.0
          c.fillRect(x + f * 3.4, y - 3.4 + pk, f * 1.2, 0.7)
        }
      }
    }
  }
  if ((T.b.store.lvl >= 1.0) && vis(-212.0)) {
    var x = -212.0
    var tl = sin(G.t * 1.4) * 2.5
    c.fillStyle = 13740539904.0
    c.beginPath()
    c.ellipse(x, 0.5, 6.0, 1.3, 0.0, 0.0, TAU)
    c.fill()
    c.strokeStyle = 68715903034.0
    c.lineWidth = 1.5
    c.lineCap = "round"
    c.beginPath()
    c.moveTo(x - 3.4, -1.0)
    c.quadraticCurveTo(x - 9.0, -1.0, x - 8.0 + tl * 0.4, -6.0 - abs(tl) * 0.4)
    c.stroke()
    c.lineCap = "butt"
    c.fillStyle = 68716954943.0
    c.beginPath()
    c.ellipse(x, -4.0, 3.6, 4.4, 0.0, 0.0, TAU)
    c.fill()
    c.beginPath()
    c.arc(x + 0.6, -9.6, 2.7, 0.0, TAU)
    c.fill()
    c.beginPath()
    c.moveTo(x - 1.6, -11.0)
    c.lineTo(x - 1.2, -13.6)
    c.lineTo(x + 0.2, -11.6)
    c.fill()
    c.beginPath()
    c.moveTo(x + 1.2, -11.6)
    c.lineTo(x + 2.6, -13.6)
    c.lineTo(x + 3.0, -11.0)
    c.fill()
    c.fillStyle = 68718551997.0
    c.beginPath()
    c.ellipse(x + 0.8, -3.6, 1.6, 2.6, 0.0, 0.0, TAU)
    c.fill()
    c.fillStyle = ((n > 0.4) ? 68716920714.0 : 68705459732.0)
    c.fillRect(x - 0.4, -10.2, 0.9, 0.9)
    c.fillRect(x + 1.5, -10.2, 0.9, 0.9)
  }
  if ((T.b.church.lvl >= 1.0) && vis(-1127.0)) {
    var x = -1127.0
    c.fillStyle = 12364808192.0
    c.beginPath()
    c.ellipse(x, 1.0, 26.0, 3.0, 0.0, 0.0, TAU)
    c.fill()
    c.fillStyle = 68711773013.0
    for dx in [-14.0, 0.0, 13.0] {
      c.beginPath()
      c.ellipse(x + dx, -0.4, 6.0, 1.8, 0.0, 0.0, TAU)
      c.fill()
    }
    c.fillStyle = 68716974784.0
    c.fillRect(x - 15.0, -13.0, 2.0, 13.0)
    c.fillRect(x - 18.5, -10.0, 9.0, 2.0)
    c.fillRect(x + 12.0, -11.0, 2.0, 11.0)
    c.fillRect(x + 9.0, -8.6, 8.0, 1.8)
    c.fillStyle = 68712830604.0
    c.beginPath()
    c.moveTo(x - 4.0, 0.0)
    c.lineTo(x - 4.0, -8.0)
    c.quadraticCurveTo(x, -12.5, x + 4.0, -8.0)
    c.lineTo(x + 4.0, 0.0)
    c.fill()
    c.fillStyle = 68709672542.0
    c.fillRect(x - 2.2, -7.0, 4.4, 0.8)
    c.fillRect(x - 2.2, -5.2, 3.0, 0.8)
    c.strokeStyle = 68708615734.0
    c.lineWidth = 1.0
    c.beginPath()
    c.moveTo(x - 24.0, -5.0)
    c.lineTo(x + 23.0, -5.0)
    c.stroke()
    for q in rng(0.0, 5.0) {
      c.fillRect(x - 24.0 + q * 11.6, -7.0, 1.2, 7.0)
    }
    var fl = clamp((90.0 - abs(x - 15.0 - P.x)) / 90.0, 0.0, 1.0)
    var cx2 = x - 14.0 - fl * 40.0
    var cy2 = -14.5 - fl * 60.0
    c.fillStyle = 68704080410.0
    if (fl > 0.03) {
      var wg = sin(G.t * 20.0) * 4.0
      c.strokeStyle = 68704080410.0
      c.lineWidth = 1.5
      c.beginPath()
      c.moveTo(cx2 - 6.0, cy2 - wg)
      c.lineTo(cx2, cy2)
      c.lineTo(cx2 + 6.0, cy2 - wg)
      c.stroke()
    } else if (n < 0.6) {
      c.beginPath()
      c.ellipse(cx2, cy2, 3.0, 2.0, 0.0, 0.0, TAU)
      c.fill()
      c.beginPath()
      c.arc(cx2 + 2.6, cy2 - 1.6, 1.5, 0.0, TAU)
      c.fill()
      c.fillRect(cx2 + 3.6, cy2 - 1.8, 2.0, 0.8)
    }
  }
  if ((T.b.station.lvl >= 1.0) && vis(1392.0)) {
    var x = 1392.0
    var on = ((T.train !== NIL) ? 1.0 : 0.0)
    c.fillStyle = 13740539904.0
    c.beginPath()
    c.ellipse(x + 2.0, 0.6, 8.0, 1.6, 0.0, 0.0, TAU)
    c.fill()
    c.fillStyle = 68705724968.0
    c.fillRect(x - 1.4, -50.0, 2.8, 50.0)
    c.fillRect(x - 4.0, -3.0, 8.0, 3.0)
    c.save()
    c.translate(x, -46.0)
    c.rotate(((on != 0.0) ? 0.75 : 0.0))
    c.fillStyle = 68715558700.0
    c.fillRect(0.0, -2.4, 17.0, 4.8)
    c.fillStyle = 68718551997.0
    c.fillRect(11.0, -2.4, 2.4, 4.8)
    c.restore()
    c.fillStyle = 68704541212.0
    c.fillRect(x - 4.4, -40.0, 4.0, 9.0)
    c.fillStyle = ((on != 0.0) ? 68719430202.0 : 68706507800.0)
    c.beginPath()
    c.arc(x - 2.4, -37.6, 1.5, 0.0, TAU)
    c.fill()
    c.fillStyle = ((on != 0.0) ? 68704025116.0 : 68708663162.0)
    c.beginPath()
    c.arc(x - 2.4, -33.4, 1.5, 0.0, TAU)
    c.fill()
    if (n > 0.2) {
      light(x - 2.4, ((on != 0.0) ? -37.6 : -33.4), 46.0, ((on != 0.0) ? 68719434304.0 : 68709711754.0), 0.6)
    }
  }
  if ((T.b.ranch.lvl >= 1.0) && vis(-872.0)) {
    var x = -872.0
    var a = G.t * 1.7
    c.fillStyle = 13740539904.0
    c.beginPath()
    c.ellipse(x + 3.0, 0.8, 13.0, 2.2, 0.0, 0.0, TAU)
    c.fill()
    c.strokeStyle = 68708615734.0
    c.lineWidth = 1.3
    c.beginPath()
    c.moveTo(x - 8.0, 0.0)
    c.lineTo(x - 1.6, -66.0)
    c.moveTo(x + 8.0, 0.0)
    c.lineTo(x + 1.6, -66.0)
    c.moveTo(x - 6.6, -14.0)
    c.lineTo(x + 5.2, -30.0)
    c.moveTo(x + 6.6, -14.0)
    c.lineTo(x - 5.2, -30.0)
    c.moveTo(x - 5.0, -30.0)
    c.lineTo(x + 3.6, -46.0)
    c.moveTo(x + 5.0, -30.0)
    c.lineTo(x - 3.6, -46.0)
    c.moveTo(x - 6.6, -14.0)
    c.lineTo(x + 6.6, -14.0)
    c.moveTo(x - 5.0, -30.0)
    c.lineTo(x + 5.0, -30.0)
    c.moveTo(x - 3.6, -46.0)
    c.lineTo(x + 3.6, -46.0)
    c.stroke()
    c.fillStyle = 68711770698.0
    c.beginPath()
    c.moveTo(x, -67.0)
    c.lineTo(x - 17.0, -71.0)
    c.lineTo(x - 17.0, -63.0)
    c.fill()
    c.save()
    c.translate(x + 1.0, -67.0)
    c.rotate(a)
    c.fillStyle = 68714869410.0
    for q in rng(0.0, 10.0) {
      c.rotate(TAU / 10.0)
      c.beginPath()
      c.moveTo(1.5, -0.6)
      c.lineTo(13.0, -2.6)
      c.lineTo(13.0, 2.2)
      c.lineTo(1.5, 0.6)
      c.fill()
    }
    c.fillStyle = 68707565624.0
    c.beginPath()
    c.arc(0.0, 0.0, 2.0, 0.0, TAU)
    c.fill()
    c.restore()
    c.fillStyle = 68709667392.0
    c.fillRect(x + 12.0, -15.0, 16.0, 15.0)
    c.fillStyle = 68707564076.0
    c.fillRect(x + 11.0, -16.0, 18.0, 2.0)
    c.fillRect(x + 11.0, -8.0, 18.0, 1.4)
  }
  do {
    var k = SK.day * (1.0 - clamp(T.wx.storm + T.wx.dust, 0.0, 1.0))
    if ((k > 0.3) && (hl >= 1.0)) {
      var span = V.w / V.s + 260.0
      for i in rng(0.0, 4.0) {
        var u = ((hash(i * 3.3) + G.t * (0.03 + hash(i) * 0.02)) % 1.0 + 1.0) % 1.0
        var x = V.cx - span / 2.0 + u * span
        var y = 3.0 - abs(sin(G.t * 2.2 + i * 2.0)) * (5.0 + i * 2.0)
        if (abs(x) > 1600.0) {
          continue
        }
        c.save()
        c.translate(x, y)
        c.rotate(G.t * (2.4 + i) + i)
        c.fillStyle = ((i % 2.0 != 0.0) ? 68718026692.0 : 68716183452.0)
        c.fillRect(-2.2, -1.5, 4.4, 3.0)
        c.restore()
      }
    }
  }
}
func drawFlutter(_ c: Ctx) {
  if (((SK.night > 0.35) || isFinal()) || (T.wx.storm > 0.3)) {
    return
  }
  setCam(c)
  var hw = V.w / 2.0 / V.s + 100.0
  var BC: [Double] = [68718608954.0, 68718463546.0, 68718751974.0, 68711793904.0]
  do {
    var gx = floor((V.cx - hw) / 380.0) * 380.0
    while (gx < V.cx + hw) {
      defer {
        gx += 380.0
      }
      if (hash(gx * 0.19 + 6.6) < 0.4) {
        continue
      }
      var t = G.t * 0.7 + gx
      var x = gx + 190.0 + sin(t * 0.9) * 46.0 + sin(t * 2.3) * 9.0
      var y = -16.0 - abs(sin(t * 1.3)) * 18.0 - sin(t * 3.1) * 3.0
      var fl = abs(sin(G.t * 15.0 + gx))
      c.fillStyle = BC[floor(hash(gx * 0.7) * 4.0)]
      c.beginPath()
      c.moveTo(x, y)
      c.lineTo(x - 3.2 * fl, y - 2.6)
      c.lineTo(x - 2.6 * fl, y + 1.8)
      c.fill()
      c.beginPath()
      c.moveTo(x, y)
      c.lineTo(x + 3.2 * fl, y - 2.6)
      c.lineTo(x + 2.6 * fl, y + 1.8)
      c.fill()
      c.fillStyle = 68705459732.0
      c.fillRect(x - 0.3, y - 1.6, 0.6, 3.2)
    }
  }
}
func drawStreetProps(_ c: Ctx) {
  if isHide() {
    return
  }
  setCam(c)
  var hl = T.b.hall.lvl
  var hw = V.w / 2.0 / V.s + 120.0
  func vis(_ x: Double) -> Bool {
    return abs(x - V.cx) < hw
  }
  var K = bx(c)
  if vis(-1400.0) {
    var x = -1408.0
    var pop = T.people.jfilter({ p in return (p.job != "drifter") }).length
    c.fillStyle = 68709665328.0
    c.fillRect(x - 22.0, -34.0, 3.0, 34.0)
    c.fillRect(x + 19.0, -34.0, 3.0, 34.0)
    c.fillStyle = 17179869184.0
    c.fillRect(x - 27.0 + 1.4, -45.0 + 1.6, 54.0, 22.0)
    c.fillStyle = 68718420670.0
    c.fillRect(x - 27.0, -45.0, 54.0, 22.0)
    c.strokeStyle = 68708612642.0
    c.lineWidth = 1.0
    c.strokeRect(x - 25.0, -43.0, 50.0, 18.0)
    c.fillStyle = 68706509848.0
    c.textAlign = "center"
    c.textBaseline = "middle"
    c.font = "7.4px " + FONT
    c.fillText(TOWNS[T.i].name, x, -37.4)
    c.font = "5.4px " + FONT
    c.fillStyle = 68711754530.0
    c.fillText("POP. " + str(pop), x, -29.4)
  }
  if (hl < 2.0) {
    return
  }
  if vis(-150.0) {
    var x = -150.0
    c.fillStyle = 16492003328.0
    c.beginPath()
    c.ellipse(x, 2.0, 17.0, 3.0, 0.0, 0.0, TAU)
    c.fill()
    K.stone(x - 13.0, -12.0, 26.0, 12.0, 68712105852.0)
    c.fillStyle = 68713750676.0
    c.fillRect(x - 14.4, -13.6, 28.8, 2.4)
    c.fillStyle = 68709665328.0
    c.fillRect(x - 12.0, -36.0, 2.4, 24.0)
    c.fillRect(x + 9.6, -36.0, 2.4, 24.0)
    c.fillStyle = 68708611112.0
    c.beginPath()
    c.moveTo(x - 17.0, -35.0)
    c.lineTo(x, -46.0)
    c.lineTo(x + 17.0, -35.0)
    c.fill()
    c.fillStyle = 12364808192.0
    c.beginPath()
    c.moveTo(x, -46.0)
    c.lineTo(x + 17.0, -35.0)
    c.lineTo(x, -35.0)
    c.fill()
    c.fillStyle = 68707562532.0
    c.fillRect(x - 11.0, -31.0, 22.0, 2.0)
    c.strokeStyle = 68706513968.0
    c.lineWidth = 1.2
    c.beginPath()
    c.moveTo(x + 11.0, -30.0)
    c.lineTo(x + 15.0, -30.0)
    c.lineTo(x + 15.0, -26.0)
    c.stroke()
    var sw = sin(G.t * 1.4) * 1.2
    c.strokeStyle = 68716906656.0
    c.lineWidth = 0.8
    c.beginPath()
    c.moveTo(x, -29.0)
    c.lineTo(x + sw, -19.0)
    c.stroke()
    c.fillStyle = 68710718010.0
    c.fillRect(x - 2.6 + sw, -19.0, 5.2, 5.0)
    c.fillStyle = 68706515520.0
    c.fillRect(x - 2.8 + sw, -17.4, 5.6, 0.8)
  }
  if vis(160.0) {
    var x = 160.0
    c.fillStyle = 16492003328.0
    c.fillRect(x - 26.0, 1.0, 56.0, 3.0)
    K.wheel(x - 16.0, 9.0, 0.0)
    K.wheel(x + 16.0, 10.0, 0.0)
    c.fillStyle = 68710718010.0
    c.fillRect(x - 28.0, -19.0, 54.0, 4.0)
    K.planks(x - 28.0, -27.0, 54.0, 8.0, 68711770180.0, true, 6.0)
    c.fillStyle = 68708614192.0
    c.fillRect(x - 28.0, -28.0, 54.0, 1.6)
    c.fillRect(x + 14.0, -36.0, 14.0, 2.4)
    c.fillRect(x + 15.0, -34.0, 2.0, 8.0)
    c.fillRect(x + 25.0, -34.0, 2.0, 8.0)
    c.fillRect(x + 26.0, -17.0, 24.0, 1.8)
    K.sack(x - 18.0, 0.7)
    c.save()
    c.translate(0.0, -27.0)
    K.crate(x - 8.0, 9.0)
    K.sack(x - 20.0, 0.75)
    c.restore()
  }
  for x in [410.0, -425.0] {
    if !vis(x) {
      continue
    }
    c.fillStyle = 13740539904.0
    c.fillRect(x - 20.0, 1.0, 42.0, 2.4)
    c.fillStyle = 68709665328.0
    c.fillRect(x - 18.0, -19.0, 3.0, 19.0)
    c.fillRect(x + 15.0, -19.0, 3.0, 19.0)
    c.fillRect(x - 21.0, -21.0, 42.0, 3.0)
    c.fillStyle = 9630121983.0
    c.fillRect(x - 21.0, -21.0, 42.0, 0.9)
  }
  if vis(640.0) {
    K.barrel(634.0)
    K.barrel(646.0, 0.85)
    K.crate(656.0, 12.0)
    c.save()
    c.translate(0.0, -12.0)
    K.crate(658.0, 8.0)
    c.restore()
  }
  var sb = T.b.saloon
  if (((sb.lvl > 0.0) && !sb.build) && vis(DEF.saloon.x)) {
    var sp = sprite("saloon", sb.lvl)
    var x = DEF.saloon.x + sp.bx0 + 44.0
    var rk = sin(G.t * 1.5) * 0.1
    c.save()
    c.translate(x, -3.0)
    c.rotate(rk)
    c.strokeStyle = 68708612642.0
    c.lineWidth = 1.6
    c.beginPath()
    c.arc(0.0, -18.0, 19.0, Double.pi * 0.36, Double.pi * 0.64)
    c.stroke()
    c.fillStyle = 68709665328.0
    c.fillRect(-7.0, -11.0, 13.0, 2.0)
    c.fillRect(-7.6, -26.0, 2.0, 16.0)
    c.fillRect(4.6, -10.0, 1.6, 9.0)
    c.fillRect(-7.0, -10.0, 1.6, 9.0)
    for q in rng(0.0, 3.0) {
      c.fillRect(-7.0, -25.0 + q * 4.0, 2.4, 1.2)
    }
    drawPerson(c, Ent.mk { $0.x = -1.0; $0.z = 2.0; $0.face = 1.0; $0.ph = 0.0; $0.look = Ent.mk { $0.skin = 68716372088.0; $0.shirt = 68711777400.0; $0.pant = 68707564076.0; $0.hatc = 68709666872.0; $0.hat = 0.0; $0.hs = 0.95; $0.g = 1.0; $0.beard = true; $0.susp = true }; $0.pose = "sit"; $0.noShadow = true })
    c.restore()
  }
  if ((((((hl >= 3.0) && (SK.day != 0.0)) && !(T.raiders.length != 0.0)) && !(T.wx.twister !== NIL)) && (T.wx.rain < 0.3)) && vis(60.0)) {
    for q in rng(0.0, 2.0) {
      var t = G.t * 0.55 - q * 0.5
      var kx = 60.0 + sin(t) * 130.0
      var dir = ((cos(t) > 0.0) ? 1.0 : -1.0)
      drawPerson(c, Ent.mk { $0.x = kx; $0.z = 12.0 + q * 3.0; $0.face = dir; $0.ph = G.t * 13.0 + q; $0.moving = (true ? 1.0 : 0.0); $0.run = (true ? 1.0 : 0.0); $0.scale = 0.6; $0.look = Ent.mk { $0.skin = SKIN[q * 3.0]; $0.shirt = SHIRT[((q != 0.0) ? 5.0 : 1.0)]; $0.pant = PANT[q]; $0.hatc = 68709666872.0; $0.hat = ((q != 0.0) ? 3.0 : 2.0); $0.hs = 1.0; $0.g = 0.9; $0.fem = q == 1.0; $0.apron = false } })
    }
    var hx2 = 60.0 + sin(G.t * 0.55 + 0.35) * 130.0
    var hd = ((cos(G.t * 0.55 + 0.35) > 0.0) ? 1.0 : -1.0)
    c.strokeStyle = 68711770682.0
    c.lineWidth = 1.2
    c.beginPath()
    c.arc(hx2 + hd * 10.0, -1.0, 6.4, 0.0, TAU)
    c.stroke()
  }
}
func drawCover(_ c: Ctx, _ x: Double, _ z: Double, _ v: Double) {
  var K = bx(c)
  c.save()
  c.translate(0.0, z)
  if (v == 0.0) {
    K.barrel(x - 6.0)
    K.barrel(x + 7.0, 0.9)
  } else if (v == 1.0) {
    K.crate(x - 12.0, 13.0)
    K.crate(x + 1.0, 11.0)
    c.save()
    c.translate(0.0, -12.0)
    K.crate(x - 7.0, 10.0)
    c.restore()
  } else if (v == 2.0) {
    var rk = shade(TOWNS[T.i].near, -0.3)
    c.fillStyle = 15116271616.0
    c.beginPath()
    c.ellipse(x, 1.0, 17.0, 3.0, 0.0, 0.0, TAU)
    c.fill()
    c.fillStyle = rk
    c.beginPath()
    c.moveTo(x - 16.0, 0.0)
    c.lineTo(x - 12.0, -14.0)
    c.lineTo(x - 3.0, -22.0)
    c.lineTo(x + 9.0, -19.0)
    c.lineTo(x + 15.0, -8.0)
    c.lineTo(x + 17.0, 0.0)
    c.fill()
    c.fillStyle = 15116271616.0
    c.beginPath()
    c.moveTo(x + 2.0, -21.0)
    c.lineTo(x + 9.0, -19.0)
    c.lineTo(x + 15.0, -8.0)
    c.lineTo(x + 17.0, 0.0)
    c.lineTo(x + 5.0, 0.0)
    c.fill()
    c.fillStyle = 8254390271.0
    c.beginPath()
    c.moveTo(x - 12.0, -14.0)
    c.lineTo(x - 3.0, -22.0)
    c.lineTo(x, -18.0)
    c.lineTo(x - 8.0, -11.0)
    c.fill()
  } else {
    K.planks(x - 15.0, -21.0, 30.0, 19.0, 68709668422.0, true, 6.0)
    c.fillStyle = 68707564076.0
    c.fillRect(x - 16.0, -22.0, 32.0, 2.4)
    c.fillRect(x - 13.0, -2.0, 3.0, 2.0)
    c.fillRect(x + 10.0, -2.0, 3.0, 2.0)
    c.fillStyle = 68704540178.0
    c.beginPath()
    c.arc(x - 5.0, -12.0, 1.3, 0.0, TAU)
    c.arc(x + 6.0, -8.0, 1.1, 0.0, TAU)
    c.fill()
  }
  c.restore()
}
var MXO = 0.0
var MXC = 0.0
var MXW = 0.0
var MXS = 0.0
var MXG = 0.0
func drawMore(_ c: Ctx) {
  if (isHide() || isFinal()) {
    return
  }
  setCam(c)
  var hw = V.w / 2.0 / V.s + 140.0
  func vis(_ x: Double) -> Bool {
    return abs(x - V.cx) < hw
  }
  var n = SK.night
  var t = G.t
  var tw = TOWNS[T.i]
  var day = n < 0.4
  if ((T.b.stable.lvl > 0.0) && vis(DEF.stable.x + 90.0)) {
    var x = DEF.stable.x + 90.0
    c.fillStyle = 68708613416.0
    c.fillRect(x - 16.0, -9.0, 32.0, 9.0)
    c.fillStyle = 68706707996.0
    c.fillRect(x - 14.0, -9.0, 3.0, 11.0)
    c.fillRect(x + 11.0, -9.0, 3.0, 11.0)
    c.fillStyle = 58409398478.0
    c.fillRect(x - 14.0, -8.0, 28.0, 2.2)
    c.fillStyle = 41237084415.0
    c.fillRect(x - 10.0 + sin(t * 1.3) * 6.0, -7.6, 6.0, 0.8)
  }
  if ((T.b.saloon.lvl > 0.0) && vis(DEF.saloon.x + 100.0)) {
    var x = DEF.saloon.x + 100.0
    c.fillStyle = 68718027472.0
    c.fillRect(x - 2.2, -30.0, 4.4, 24.0)
    for i in rng(0.0, 5.0) {
      var yy = -30.0 + (i * 6.0 + t * 5.0) % 22.0
      c.fillStyle = ((i % 2.0 != 0.0) ? 68714440222.0 : 68705669018.0)
      c.fillRect(x - 2.2, yy, 4.4, 2.2)
    }
    c.fillStyle = 68715913767.0
    c.fillRect(x - 3.0, -32.0, 6.0, 2.4)
    c.fillRect(x - 3.0, -6.4, 6.0, 2.4)
    c.fillStyle = 68707693090.0
    c.fillRect(x - 1.0, -4.0, 2.0, 4.0)
  }
  if ((T.b.store.lvl > 0.0) && vis(DEF.store.x - 84.0)) {
    c.save()
    c.translate(DEF.store.x - 84.0, -2.0)
    c.rotate(sin(t * 1.6) * 0.12)
    c.strokeStyle = 68708613416.0
    c.lineWidth = 1.4
    c.beginPath()
    c.moveTo(-6.0, 0.0)
    c.quadraticCurveTo(0.0, 2.4, 7.0, 0.0)
    c.stroke()
    c.fillStyle = 68709993779.0
    c.fillRect(-4.5, -7.0, 8.0, 1.6)
    c.fillRect(-4.8, -16.0, 1.6, 16.0)
    c.fillRect(2.6, -7.0, 1.4, 7.0)
    c.fillRect(-4.8, -16.0, 6.0, 1.4)
    c.restore()
  }
  if ((T.b.store.lvl > 0.0) && vis(DEF.store.x + 72.0)) {
    var x = DEF.store.x + 72.0
    c.fillStyle = 68710716982.0
    c.fillRect(x - 10.0, -9.0, 11.0, 9.0)
    c.fillRect(x - 7.0, -17.0, 10.0, 8.0)
    c.strokeStyle = 20619198464.0
    c.lineWidth = 0.7
    c.strokeRect(x - 10.0, -9.0, 11.0, 9.0)
    c.strokeRect(x - 7.0, -17.0, 10.0, 8.0)
    c.fillStyle = 68708745002.0
    c.fillRect(x + 4.0, -11.0, 8.0, 11.0)
    c.fillStyle = 68711976333.0
    c.fillRect(x + 4.0, -9.0, 8.0, 1.0)
    c.fillRect(x + 4.0, -4.0, 8.0, 1.0)
  }
  if ((T.b.sheriff.lvl > 0.0) && vis(DEF.sheriff.x - 76.0)) {
    var x = DEF.sheriff.x - 76.0
    c.fillStyle = 68706513456.0
    c.fillRect(x - 4.5, -11.0, 9.0, 11.0)
    c.fillStyle = 68708290636.0
    c.fillRect(x - 4.5, -8.0, 9.0, 1.0)
    if (n > 0.3) {
      light(x, -13.0, 95.0, 68719446586.0, 0.9)
      var fk = sin(t * 12.0) * 1.2
      c.fillStyle = 68719450682.0
      c.beginPath()
      c.moveTo(x - 3.6, -11.0)
      c.quadraticCurveTo(x + fk, -21.0 - fk, x + 3.6, -11.0)
      c.fill()
      c.globalCompositeOperation = "lighter"
      c.fillStyle = RGBA(255.0, 150.0, 60.0, 0.14 * n)
      c.beginPath()
      c.arc(x, -13.0, 18.0, 0.0, 6.283)
      c.fill()
      c.globalCompositeOperation = "source-over"
    }
  }
  if ((T.b.church.lvl > 0.0) && vis(DEF.church.x - 85.0)) {
    var x = DEF.church.x - 85.0
    c.fillStyle = 68707693090.0
    c.fillRect(x - 9.0, -20.0, 2.0, 20.0)
    c.fillRect(x + 7.0, -20.0, 2.0, 20.0)
    c.fillStyle = 68718027472.0
    c.fillRect(x - 10.0, -24.0, 20.0, 12.0)
    c.fillStyle = 68709993779.0
    c.beginPath()
    c.moveTo(x - 12.0, -24.0)
    c.lineTo(x, -29.0)
    c.lineTo(x + 12.0, -24.0)
    c.closePath()
    c.fill()
    c.fillStyle = 68706511390.0
    for i in rng(0.0, 3.0) {
      c.fillRect(x - 7.0, -21.5 + i * 3.0, 14.0 - i * 3.0, 0.9)
    }
  }
  if ((T.b.smith.lvl > 0.0) && vis(DEF.smith.x + 84.0)) {
    var x = DEF.smith.x + 84.0
    c.fillStyle = 68708613416.0
    c.fillRect(x - 4.0, -7.0, 8.0, 7.0)
    c.fillStyle = 68705725488.0
    c.fillRect(x - 7.0, -11.0, 14.0, 4.0)
    c.fillRect(x - 10.0, -11.0, 4.0, 2.0)
    if day {
      var ph = t * 1.1 % 1.0
      if (ph < 0.25) {
        for i in rng(0.0, 5.0) {
          c.fillStyle = RGBA(255.0, 170.0 + i * 14.0, 80.0, 1.0 - ph * 4.0)
          c.fillRect(x + ph * 40.0 * (hash(i * 3.1) - 0.5) * 2.0, -12.0 - ph * 30.0 * hash(i * 5.7), 1.3, 1.3)
        }
      }
      if (((abs(P.x - x) < 170.0) && (t > MXS)) && (G.mode == "play")) {
        MXS = t + 0.9 + hash(t) * 1.6
        tone(1900.0, 0.05, "triangle", 0.02, 0.0, 0.0)
      }
    }
    for i in rng(0.0, 3.0) {
      var ph = (t * 0.16 + i * 0.33) % 1.0
      c.fillStyle = RGBA(90.0, 84.0, 80.0, 0.22 * (1.0 - ph))
      c.beginPath()
      c.arc(DEF.smith.x + ph * 16.0 + sin(t + i) * 3.0, -78.0 - ph * 46.0, 4.0 + ph * 8.0, 0.0, 6.283)
      c.fill()
    }
  }
  if ((T.b.bank.lvl > 0.0) && vis(DEF.bank.x + 80.0)) {
    var x = DEF.bank.x + 80.0
    c.fillStyle = 68705725488.0
    c.fillRect(x - 1.2, -34.0, 2.4, 34.0)
    c.fillRect(x - 4.0, -36.0, 8.0, 2.0)
    c.fillStyle = ((n > 0.25) ? 68719466890.0 : 68715918474.0)
    c.fillRect(x - 2.4, -42.0, 4.8, 6.0)
    c.strokeStyle = 68705725488.0
    c.lineWidth = 0.8
    c.strokeRect(x - 2.4, -42.0, 4.8, 6.0)
    if (n > 0.25) {
      light(x, -39.0, 90.0, 68719460464.0, 0.85)
      c.globalCompositeOperation = "lighter"
      c.fillStyle = RGBA(255.0, 190.0, 90.0, 0.12 * n)
      c.beginPath()
      c.arc(x, -39.0, 20.0, 0.0, 6.283)
      c.fill()
      c.globalCompositeOperation = "source-over"
    }
  }
  if ((T.b.mansion.lvl > 0.0) && vis(DEF.mansion.x + 113.0)) {
    var x = DEF.mansion.x + 113.0
    c.fillStyle = 68714869412.0
    c.fillRect(x - 13.0, -5.0, 26.0, 5.0)
    c.fillRect(x - 2.0, -15.0, 4.0, 10.0)
    c.fillRect(x - 6.0, -16.5, 12.0, 2.0)
    c.fillStyle = 54970069198.0
    c.fillRect(x - 11.0, -5.6, 22.0, 1.6)
    c.strokeStyle = 51536981754.0
    c.lineWidth = 0.9
    for i in rng(0.0, 2.0) {
      var sg = ((i != 0.0) ? 1.0 : -1.0)
      var w = 7.0 + sin(t * 3.0) * 0.8
      c.beginPath()
      c.moveTo(x, -16.5)
      c.quadraticCurveTo(x + sg * w * 0.6, -25.0, x + sg * w, -5.6)
      c.stroke()
    }
  }
  if ((T.b.station.lvl > 0.0) && vis(DEF.station.x - 104.0)) {
    var x = DEF.station.x - 104.0
    c.fillStyle = 68707693090.0
    c.fillRect(x - 13.0, -5.0, 26.0, 2.0)
    c.fillStyle = 68705725488.0
    c.beginPath()
    c.arc(x - 9.0, -2.0, 2.4, 0.0, 6.283)
    c.arc(x + 9.0, -2.0, 2.4, 0.0, 6.283)
    c.fill()
    c.fillStyle = 68710713898.0
    c.fillRect(x - 11.0, -12.0, 11.0, 7.0)
    c.fillStyle = 68706193514.0
    c.fillRect(x + 1.0, -11.0, 10.0, 6.0)
    c.fillStyle = 68711755562.0
    c.fillRect(x - 7.0, -17.0, 9.0, 5.0)
    c.fillStyle = 68715913767.0
    c.fillRect(x - 6.5, -9.0, 2.0, 1.4)
    c.fillRect(x + 5.0, -8.4, 2.0, 1.4)
  }
  if ((T.b.ranch.lvl > 0.0) && (vis(DEF.ranch.x) || vis(-1620.0))) {
    var x = DEF.ranch.x - 84.0
    c.fillStyle = 68715914570.0
    c.fillRect(x - 12.0, -8.0, 12.0, 8.0)
    c.fillRect(x + 1.0, -8.0, 12.0, 8.0)
    c.fillRect(x - 6.0, -16.0, 12.0, 8.0)
    c.strokeStyle = 30926322708.0
    c.lineWidth = 0.7
    for i in rng(0.0, 3.0) {
      c.beginPath()
      c.moveTo(x - 12.0, -2.0 - i * 2.4)
      c.lineTo(x + 13.0, -2.0 - i * 2.4)
      c.stroke()
    }
    var gx = DEF.ranch.x + 84.0
    var nod = ((sin(t * 1.4) > 0.2) ? 2.2 : 0.0)
    c.fillStyle = 68707693090.0
    c.fillRect(gx - 16.0, -6.0, 1.4, 6.0)
    c.strokeStyle = 68711770696.0
    c.lineWidth = 0.6
    c.beginPath()
    c.moveTo(gx - 15.4, -5.0)
    c.lineTo(gx - 5.0, -8.0)
    c.stroke()
    c.fillStyle = 68717830354.0
    c.fillRect(gx - 5.0, -10.0, 11.0, 5.0)
    c.fillRect(gx - 4.0, -5.0, 1.5, 5.0)
    c.fillRect(gx + 3.5, -5.0, 1.5, 5.0)
    c.fillRect(gx + 5.0, -13.0 + nod, 4.4, 4.0)
    c.fillStyle = 68709669450.0
    c.fillRect(gx + 7.4, -15.0 + nod, 0.9, 2.4)
    c.fillRect(gx + 7.6, -9.0 + nod, 0.8, 2.2)
    if (T.i == 0.0) {
      for i in rng(0.0, 14.0) {
        var cx = -1672.0 + i * 8.0
        var hh = 13.0 + hash(i * 2.9) * 7.0
        var sw = sin(G.t * 1.3 + i * 0.7) * 1.2
        c.strokeStyle = 68710862652.0
        c.lineWidth = 1.1
        c.beginPath()
        c.moveTo(cx, 0.0)
        c.quadraticCurveTo(cx + sw * 0.4, -hh * 0.5, cx + sw, -hh)
        c.stroke()
        c.strokeStyle = 68712835146.0
        c.lineWidth = 0.9
        c.beginPath()
        c.moveTo(cx + sw * 0.4, -hh * 0.5)
        c.lineTo(cx + sw * 0.4 + 4.0, -hh * 0.5 - 3.0)
        c.moveTo(cx + sw * 0.6, -hh * 0.7)
        c.lineTo(cx + sw * 0.6 - 4.0, -hh * 0.7 - 3.0)
        c.stroke()
        c.fillStyle = 68716902474.0
        c.fillRect(cx + sw - 0.8, -hh - 2.4, 1.6, 3.0)
      }
    }
    c.fillStyle = 24046349338.0
    c.fillRect(-1678.0, -0.6, 118.0, 1.6)
    var sx = ((T.i == 0.0) ? -1620.0 : -99999.0)
    c.fillStyle = 68708613416.0
    c.fillRect(sx - 1.0, -30.0, 2.0, 30.0)
    c.fillRect(sx - 11.0, -23.0, 22.0, 1.8)
    c.fillStyle = 68713727278.0
    c.fillRect(sx - 5.0, -24.0, 10.0, 12.0)
    c.fillStyle = 68716970122.0
    c.beginPath()
    c.arc(sx, -28.0, 3.6, 0.0, 6.283)
    c.fill()
    c.fillStyle = 68707564074.0
    c.fillRect(sx - 5.0, -32.4, 10.0, 1.6)
    c.fillRect(sx - 2.6, -36.0, 5.2, 4.0)
    if day {
      var hop = abs(sin(t * 2.1)) * 1.2
      c.fillStyle = 68704212250.0
      c.beginPath()
      c.ellipse(sx + 9.0, -25.4 - hop, 2.6, 1.6, 0.0, 0.0, 6.283)
      c.fill()
      c.fillRect(sx + 10.6, -26.6 - hop, 2.0, 1.0)
    }
  }
  if ((T.b.hall.lvl > 0.0) && vis(DEF.hall.x)) {
    var hx = DEF.hall.x
    for i in rng(0.0, 2.0) {
      var px = hx + ((i != 0.0) ? 74.0 : -74.0)
      c.fillStyle = 68711762480.0
      c.fillRect(px - 4.0, -5.0, 8.0, 5.0)
      c.fillStyle = 68706859578.0
      c.fillRect(px - 4.5, -8.0, 9.0, 3.0)
      for k in rng(0.0, 3.0) {
        c.fillStyle = ((k == 1.0) ? 68718019130.0 : 68716741978.0)
        c.beginPath()
        c.arc(px - 3.0 + k * 3.0, -9.0 + sin(t * 1.5 + k + i) * 0.4, 1.2, 0.0, 6.283)
        c.fill()
      }
    }
    var bx = hx - 104.0
    c.fillStyle = 68709993779.0
    c.fillRect(bx - 10.0, -6.0, 20.0, 1.6)
    c.fillRect(bx - 10.0, -12.0, 20.0, 1.4)
    c.fillStyle = 68707693090.0
    c.fillRect(bx - 9.0, -6.0, 1.4, 6.0)
    c.fillRect(bx + 7.6, -6.0, 1.4, 6.0)
    c.fillRect(bx - 9.6, -12.0, 1.2, 7.0)
    c.fillRect(bx + 8.4, -12.0, 1.2, 7.0)
  }
  if ((T.b.saloon.lvl > 0.0) && vis(DEF.saloon.x - 115.0)) {
    var x0 = DEF.saloon.x - 136.0
    var x1 = DEF.saloon.x - 94.0
    c.fillStyle = 68707693090.0
    c.fillRect(x0 - 1.0, -26.0, 2.0, 26.0)
    c.fillRect(x1 - 1.0, -26.0, 2.0, 26.0)
    c.strokeStyle = 68716316336.0
    c.lineWidth = 0.6
    c.beginPath()
    c.moveTo(x0, -25.0)
    c.quadraticCurveTo((x0 + x1) / 2.0, -22.0, x1, -25.0)
    c.stroke()
    for i in rng(0.0, 4.0) {
      var px = x0 + 6.0 + i * 9.0
      var fl = sin(t * 2.2 + i * 1.3) * 1.6
      c.fillStyle = [68718027472.0, 68710735040.0, 68715829066.0, 68718027472.0][i]
      c.beginPath()
      c.moveTo(px, -23.6)
      c.lineTo(px + 6.0, -23.6)
      c.lineTo(px + 6.0 + fl, -14.0)
      c.lineTo(px + fl, -14.0)
      c.closePath()
      c.fill()
    }
  }
  if ((day && (T.b.hall.lvl > 0.0)) && vis(DEF.hall.x + 450.0)) {
    var k0 = DEF.hall.x + 450.0
    var kx = k0 + sin(t * 0.5) * 26.0
    var ky = -150.0 + sin(t * 0.8) * 10.0
    c.strokeStyle = 34363683368.0
    c.lineWidth = 0.5
    c.beginPath()
    c.moveTo(k0 - 20.0, -12.0)
    c.quadraticCurveTo(k0 - 14.0, -80.0, kx, ky)
    c.stroke()
    c.fillStyle = 68716741978.0
    c.beginPath()
    c.moveTo(kx, ky - 7.0)
    c.lineTo(kx + 5.0, ky)
    c.lineTo(kx, ky + 8.0)
    c.lineTo(kx - 5.0, ky)
    c.closePath()
    c.fill()
    c.strokeStyle = 68718019130.0
    c.lineWidth = 0.8
    c.beginPath()
    c.moveTo(kx, ky + 8.0)
    c.quadraticCurveTo(kx + 4.0 + sin(t * 3.0) * 3.0, ky + 14.0, kx - 2.0, ky + 20.0)
    c.stroke()
  }
  if vis(-1720.0) {
    for i in rng(0.0, 4.0) {
      var px = -1730.0 + i * 9.0
      var py = -4.0 - hash(i * 2.7) * 7.0
      c.fillStyle = 68707912266.0
      c.beginPath()
      c.ellipse(px, py, 4.4, 5.6, (hash(i) - 0.5) * 0.8, 0.0, 6.283)
      c.fill()
      c.fillStyle = 68716741978.0
      c.beginPath()
      c.arc(px + 1.0, py - 5.4, 1.1, 0.0, 6.283)
      c.fill()
    }
  }
  if vis(-2300.0) {
    var x = -2300.0
    c.fillStyle = 68717830092.0
    c.beginPath()
    c.ellipse(x, -3.4, 4.6, 3.0, 0.0, 0.0, 6.283)
    c.fill()
    c.fillRect(x - 1.6, -2.0, 3.2, 3.4)
    c.strokeStyle = 68717830092.0
    c.lineWidth = 1.3
    c.beginPath()
    c.moveTo(x - 4.0, -4.6)
    c.quadraticCurveTo(x - 9.0, -6.0, x - 9.0, -10.0)
    c.moveTo(x + 4.0, -4.6)
    c.quadraticCurveTo(x + 9.0, -6.0, x + 9.0, -10.0)
    c.stroke()
    c.fillStyle = 68706511390.0
    c.fillRect(x - 2.6, -4.4, 1.4, 1.4)
    c.fillRect(x + 1.2, -4.4, 1.4, 1.4)
  }
  if vis(-2050.0) {
    var x = -2050.0
    c.save()
    c.translate(x, 0.0)
    c.rotate(-0.09)
    c.fillStyle = 68709665328.0
    c.fillRect(-18.0, -13.0, 36.0, 6.0)
    c.fillStyle = 68707693090.0
    c.fillRect(-18.0, -15.0, 36.0, 2.0)
    c.strokeStyle = 68706707996.0
    c.lineWidth = 1.3
    c.beginPath()
    c.arc(12.0, -5.0, 6.0, 0.0, 6.283)
    c.stroke()
    for i in rng(0.0, 4.0) {
      c.beginPath()
      c.moveTo(12.0, -5.0)
      c.lineTo(12.0 + cos(i * 0.785) * 6.0, -5.0 + sin(i * 0.785) * 6.0)
      c.moveTo(12.0, -5.0)
      c.lineTo(12.0 - cos(i * 0.785) * 6.0, -5.0 - sin(i * 0.785) * 6.0)
      c.stroke()
    }
    c.restore()
    c.strokeStyle = 68706707996.0
    c.lineWidth = 1.2
    c.beginPath()
    c.ellipse(x - 20.0, -1.6, 6.0, 2.0, 0.0, 0.0, 6.283)
    c.stroke()
  }
  if vis(2150.0) {
    for i in rng(0.0, 5.0) {
      c.fillStyle = ((i % 2.0 != 0.0) ? 68712106624.0 : 68713421966.0)
      c.beginPath()
      c.ellipse(2150.0 + (hash(i * 3.3) - 0.5) * 3.0, -2.4 - i * 3.4, 7.0 - i * 1.1, 2.3, 0.0, 0.0, 6.283)
      c.fill()
    }
  }
  for i in rng(0.0, 2.0) {
    var x = 1900.0 + i * 400.0
    if vis(x) {
      c.fillStyle = 68714869412.0
      c.fillRect(x - 3.4, -11.0, 6.8, 11.0)
      c.beginPath()
      c.arc(x, -11.0, 3.4, 3.1416, 6.283)
      c.fill()
      c.fillStyle = 68706511390.0
      c.font = "5px " + FONT
      c.textAlign = "center"
      c.textBaseline = "middle"
      c.fillText(str(String(i + 1.0)), x, -6.4)
    }
  }
  var tp = t * 0.021 % 1.0
  var tx = -1900.0 + tp * 3800.0
  if (day && vis(tx)) {
    var hop = abs(sin(t * 3.1)) * 5.0
    c.save()
    c.translate(tx, -5.0 - hop)
    c.rotate(t * 3.4)
    c.strokeStyle = 58411349062.0
    c.lineWidth = 0.8
    for i in rng(0.0, 5.0) {
      c.beginPath()
      c.ellipse(0.0, 0.0, 5.0, 2.2 + i * 0.5, i * 0.63, 0.0, 6.283)
      c.stroke()
    }
    c.restore()
  }
  var dp = (t * 0.013 + 0.4) % 1.0
  var dx = 1500.0 - dp * 2600.0
  if ((day && (dp < 0.6)) && vis(dx)) {
    for i in rng(0.0, 7.0) {
      var yy = -i * 7.0
      var ww = 3.0 + i * 2.2
      var ox = sin(t * 5.0 + i * 0.9) * (1.0 + i * 0.8)
      c.fillStyle = RGBA(214.0, 186.0, 150.0, 0.2 - i * 0.02)
      c.beginPath()
      c.ellipse(dx + ox, yy - 3.0, ww, 3.4, 0.0, 0.0, 6.283)
      c.fill()
    }
  }
  if day {
    for i in rng(0.0, 2.0) {
      var a = t * (0.21 + i * 0.05) + i * 3.0
      var hx = V.cx + cos(a) * (120.0 + i * 60.0)
      var hy = -232.0 - i * 18.0 + sin(a) * 22.0
      var fl = 1.4 + sin(t * 1.2 + i) * 0.6
      c.strokeStyle = 51525458968.0
      c.lineWidth = 1.2
      c.beginPath()
      c.moveTo(hx - 9.0, hy - fl)
      c.quadraticCurveTo(hx - 4.0, hy - 1.0, hx, hy)
      c.quadraticCurveTo(hx + 4.0, hy - 1.0, hx + 9.0, hy - fl)
      c.stroke()
    }
  }
  if ((T.i == 0.0) && vis(-HALF - 200.0)) {
    var gx1 = -HALF - 62.0
    var gx0 = gx1 - 250.0
    var x = gx0 - 46.0
    c.strokeStyle = 68706707996.0
    c.lineWidth = 3.0
    c.beginPath()
    c.moveTo(x, 0.0)
    c.lineTo(x + 2.0, -30.0)
    c.stroke()
    c.lineWidth = 1.6
    c.beginPath()
    c.moveTo(x + 1.4, -20.0)
    c.lineTo(x + 16.0, -34.0)
    c.moveTo(x + 2.0, -28.0)
    c.lineTo(x - 12.0, -42.0)
    c.moveTo(x + 10.0, -29.0)
    c.lineTo(x + 13.0, -40.0)
    c.stroke()
    var bob = ((sin(t * 0.9) > 0.75) ? 1.4 : 0.0)
    c.fillStyle = 68704540440.0
    c.beginPath()
    c.ellipse(x + 15.0, -38.0, 3.0, 4.4, 0.2, 0.0, 6.283)
    c.fill()
    c.fillStyle = 68714780490.0
    c.beginPath()
    c.arc(x + 13.4, -43.0 + bob, 1.5, 0.0, 6.283)
    c.fill()
    c.strokeStyle = 68716316336.0
    c.lineWidth = 0.7
    c.beginPath()
    c.moveTo(gx1 + 8.0, -22.0)
    c.quadraticCurveTo(gx1 + 24.0, -17.0, gx1 + 40.0, -22.0)
    c.stroke()
    for i in rng(0.0, 3.0) {
      var rx = gx1 + 14.0 + i * 9.0
      var fl = sin(t * 2.6 + i) * 1.2
      c.fillStyle = 68714440222.0
      c.beginPath()
      c.moveTo(rx, -19.4)
      c.lineTo(rx + 3.4, -19.6)
      c.lineTo(rx + 1.7 + fl, -13.4)
      c.closePath()
      c.fill()
    }
    if ((((P.x < -HALF - 24.0) && (t > MXW)) && (G.mode == "play")) && !(G.cine !== NIL)) {
      MXW = t + 14.0
      say("The bridge is out. No way across", "dust")
    }
  }
  if (!eastOpen() && vis(EASTX() - 150.0)) {
    var x = EASTX() - 142.0
    c.fillStyle = 68708619616.0
    c.beginPath()
    c.moveTo(x - 9.0, -10.0)
    c.lineTo(x + 9.0, -10.0)
    c.lineTo(x + 6.0, -4.0)
    c.lineTo(x - 6.0, -4.0)
    c.closePath()
    c.fill()
    c.fillStyle = 68705725488.0
    c.beginPath()
    c.arc(x + 8.0, -2.4, 2.4, 0.0, 6.283)
    c.fill()
    c.strokeStyle = 68709993779.0
    c.lineWidth = 1.2
    c.beginPath()
    c.moveTo(x - 6.0, -5.0)
    c.lineTo(x - 16.0, -9.0)
    c.stroke()
    c.beginPath()
    c.moveTo(x - 22.0, 0.0)
    c.lineTo(x - 26.0, -18.0)
    c.stroke()
    c.strokeStyle = 68708290636.0
    c.lineWidth = 1.6
    c.beginPath()
    c.moveTo(x - 31.0, -16.0)
    c.quadraticCurveTo(x - 26.0, -20.0, x - 21.0, -16.5)
    c.stroke()
    if ((((P.x > EASTX() - 118.0) && (t > MXW)) && (G.mode == "play")) && !(G.cine !== NIL)) {
      MXW = t + 14.0
      say("The road east is closed. Build up the Town Hall", "build")
    }
  }
  if ((G.mode == "play") && !(G.cine !== NIL)) {
    if ((n > 0.7) && (t > MXO)) {
      MXO = t + 34.0 + hash(t) * 40.0
      tone(330.0, 0.28, "sine", 0.035, 0.0, 0.0)
      tone(330.0, 0.2, "sine", 0.03, 0.0, 0.4)
      tone(294.0, 0.5, "sine", 0.035, 0.0, 0.66)
    }
    if ((n > 0.6) && (t > MXC)) {
      MXC = t + 2.6 + hash(t * 1.3) * 3.0
      for i in rng(0.0, 3.0) {
        tone(4200.0, 0.03, "sine", 0.008, 0.0, i * 0.07)
      }
    }
    if (day && (t > MXG)) {
      MXG = t + 50.0 + hash(t * 0.7) * 60.0
      burst(2.4, 420.0, "lowpass", 0.035, 0.7, 0.0, 1.6)
    }
  }
}
func drawSeam(_ c: Ctx) {
  var tw = TOWNS[T.i]
  var col = ((tw.land == "plains") ? 68715914568.0 : ((tw.land == "alpine") ? 68717833717.0 : 68714518330.0))
  if (pic(((tw.land == "plains") ? "back_plains" : ((tw.land == "alpine") ? "back_alpine" : "back_mesa")), jround(V.w * V.dpr * 1.3)).width < 4.0) {
    return
  }
  setScr(c)
  var zf = max(0.5, V.s / S)
  var g = c.createLinearGradient(0.0, V.gy - 13.0 * zf, 0.0, V.gy + 10.0 * zf)
  g.addColorStop(0.0, rgba(col, 0.95))
  g.addColorStop(0.5, rgba(col, 0.8))
  g.addColorStop(1.0, rgba(col, 0.0))
  c.fillStyle = g
  c.fillRect(0.0, V.gy - 13.0 * zf, V.w, 23.0 * zf)
  if (tw.land == "plains") {
    c.strokeStyle = rgba(68713743406.0, 0.7)
    c.lineWidth = 1.0
    var off = V.cx * V.s % 14.0
    do {
      var x = -off
      while (x < V.w) {
        var hh = 3.0 + hash(jround((x + V.cx * V.s) / 14.0) * 1.7) * 5.0
        c.beginPath()
        c.moveTo(x, V.gy + 4.0)
        c.lineTo(x - 1.5, V.gy + 4.0 - hh)
        c.moveTo(x + 5.0, V.gy + 6.0)
        c.lineTo(x + 6.5, V.gy + 6.0 - hh * 0.8)
        c.stroke()
        x += 14.0
      }
    }
  }
}
func drawDrifts(_ c: Ctx) {
  var tw = TOWNS[T.i]
  if (tw.land != "alpine") {
    return
  }
  setCam(c)
  var hw = V.w / 2.0 / V.s + 80.0
  var x0 = floor((V.cx - hw) / 38.0) * 38.0
  do {
    var x = x0
    while (x < V.cx + hw) {
      var k = jround(x / 38.0)
      var r = 24.0 + hash(k * 1.7) * 16.0
      var hh = 4.0 + hash(k * 3.3) * 5.5
      var ox = hash(k * 5.1) * 14.0
      c.fillStyle = 24051624648.0
      c.beginPath()
      c.ellipse(x + ox + 2.0, 1.6, r, hh * 0.55, 0.0, 0.0, 6.283)
      c.fill()
      c.fillStyle = 68718688251.0
      c.beginPath()
      c.ellipse(x + ox, 0.6, r, hh, 0.0, 3.1416, 6.283)
      c.fill()
      c.fillRect(x + ox - r, 0.4, r * 2.0, 2.4)
      x += 38.0
    }
  }
}
