// Generated from 08-ui.js. Do not edit by hand.
import Foundation

func enterTown(_ i: Double, _ fresh: Bool, _ from: String = "") {
  T = G.towns[i]
  G.town = i
  makeLand(i)
  var hide = TOWNS[i].kind == "hideout"
  HIDEX = (hide ? 420.0 : 99999.0)
  P.posse = false
  P.vx = 0.0
  P.down = 0.0
  P.hurt = 0.0
  P.wind = 1.0
  P.ammo = gunStat().cap
  P.reload = 0.0
  G.pip = NIL
  G.duel = NIL
  G.summary = NIL
  G.toast = NIL
  T.dog = NIL
  T.people = T.people.jfilter({ p in return !p.temp })
  for p in T.people {
    p.posse = false
    p.by = 0.0
  }
  if (TOWNS[i].kind == "final") {
    if !T.started {
      T.started = true
      T.tod = 0.57
      T.wx.snowCover = 0.85
    }
    T.wx.next = 99999.0
    P.x = 40.0
    P.face = 1.0
    G.cam.x = 0.0
    G.cam.tz = 1.0; G.cam.zoom = G.cam.tz
    return
  }
  if !T.started {
    T.started = true
    T.tod = (hide ? 0.2 : 0.035)
    if hide {
      var n = TOWNS[i].guards
      var xs: [Double] = [-250.0, -170.0, -90.0, 70.0, 130.0, 190.0, 250.0, 310.0, -330.0, 360.0]
      for q in rng(0.0, n) {
        var r = addRaider("foot", HIDEX + xs[q % xs.length] + rnd(-8.0, 8.0), Ent.mk { $0.`guard` = true; $0.mounted = false; $0.cover = q % 4.0 + 1.0; $0.up = (false ? 1.0 : 0.0); $0.covT = rnd(1.0, 2.0) })
        r.z = rnd(4.0, 12.0)
        r.hp = 3.0 * (1.0 + floor(i / 2.0) * 0.25)
        if ((q == 2.0) || (q == 6.0)) {
          r.dyn = true
        }
        T.hide.def.append(r)
      }
      var sn = addRaider("foot", HIDEX - 119.0, Ent.mk { $0.`guard` = true; $0.mounted = false; $0.sniper = true; $0.perch = -176.0; $0.up = (true ? 1.0 : 0.0) })
      sn.hp = 2.0
      sn.look.hat = 0.0
      sn.look.hatc = 68704146202.0
      T.hide.def.append(sn)
    } else {
      for cx in [CAMPW, CAMPE] {
        for q in rng(0.0, 3.0) {
          _ = addPerson("drifter", cx + rnd(-100.0, 100.0))
        }
      }
      for q in rng(0.0, 2.0) {
        _ = addPerson("idle", rnd(-120.0, 120.0))
      }
      for q in rng(0.0, 9.0) {
        T.ground.append(Ent.mk { $0.x = ((q % 2.0 != 0.0) ? 1.0 : -1.0) * rnd(140.0, 1150.0); $0.t = 9.0; $0.own = true; $0.vx = 0.0; $0.y = 0.0; $0.vy = 0.0; $0.spin = 0.0 })
      }
      T.wx.snowCover = ((TOWNS[i].land == "alpine") ? 0.35 : 0.0)
    }
  }
  if (from == "east") {
    P.x = EASTX() - 230.0
    P.face = -1.0
  } else {
    P.x = (hide ? -1000.0 : (fresh ? -760.0 : -420.0))
    P.face = 1.0
  }
  G.cam.x = P.x
  G.cam.tz = 1.0; G.cam.zoom = G.cam.tz
}
func newGame() {
  G.towns = TOWNS.jmap({ (_, i) in return newTown(i) })
  G.coins = 16.0
  G.opened = 1.0
  enterTown(0.0, true)
  G.mode = "play"
  G.cine = Ent.mk { $0.steps = [Ent.mk { $0.d = 5.0; $0.x = 0.001; $0.z = 1.12; $0.capS = "Crane is gone. The towns he bled are still dying."; $0.card = "story_intro" }, Ent.mk { $0.d = 5.0; $0.x = 1250.0; $0.z = 1.0; $0.capS = "The railroad is coming. It only stops where a town is alive."; $0.card = "story_intro" }, Ent.mk { $0.d = 5.0; $0.x = 2250.0; $0.z = 1.05; $0.capS = "And every gang in the territory wants what it brings." }, Ent.mk { $0.d = 3.4; $0.x = -420.0; $0.z = 1.0; $0.capS = "REDEMPTION"; $0.big = 1.0; $0.ride = -420.0 }]; $0.i = 0.0; $0.t = 0.0; $0.done = { 
    say("Toss coins to raise the store", "coin")
  } }
  G.cam.x = 0.0
  G.barK = 1.0
}
func travel(_ i: Double, _ from: String) {
  G.fade = 1.4
  afterReal(0.45, { 
    G.leaving = false
    G.barA = 0.0
    save()
    var riders = ((P.posse && (TOWNS[i].kind == "hideout")) ? T.people.jfilter({ p in return ((p.job == "deputy") && p.posse) }).jmap({ p in return Ent.mk { $0.look = p.look; $0.coat = p.coat } }) : [])
    var first = !G.towns[i].started
    var tw = TOWNS[i]
    var hide = tw.kind == "hideout"
    enterTown(i, true, from)
    hideAll()
    G.mode = "play"
    riders.jforEach({ (r, q) in
      var p = addPerson("idle", P.x - 60.0 - q * 40.0)
      setJob(p, "deputy")
      p.look = r.look
      p.coat = r.coat
      p.posse = true
      p.temp = true
    })
    if (riders.length != 0.0) {
      P.posse = true
    }
    if (tw.kind == "final") {
      if !T.won {
        G.cine = Ent.mk { $0.steps = [Ent.mk { $0.d = 3.6; $0.x = 0.001; $0.z = 1.0; $0.capS = tw.name; $0.big = 1.0; $0.card = "story_whitewater" }, Ent.mk { $0.d = 5.0; $0.x = 0.001; $0.z = 1.04; $0.capS = tw.bossN + " and the last of the gangs hold the whole town. Shoot them out of it."; $0.card = "story_whitewater" }]; $0.i = 0.0; $0.t = 0.0; $0.done = { 
          startGallery()
        } }
      }
      save()
      return
    }
    var steps: [Ent] = [Ent.mk { $0.d = 3.6; $0.x = P.x; $0.z = 1.0; $0.capS = tw.name; $0.big = 1.0; $0.card = (first ? (hide ? "story_hideout" : "story_copperhead") : "") }]
    if (first && hide) {
      steps.append(Ent.mk { $0.d = 4.6; $0.x = HIDEX + 40.0; $0.z = 1.05; $0.capS = tw.gang[0.0].toUpperCase() + tw.gang.slice(1.0) + " are holed up here. " + str(tw.bounty) + " coins on " + tw.bossN + "." })
    } else if first {
      steps.append(Ent.mk { $0.d = 4.2; $0.x = 0.001; $0.z = 1.05; $0.capS = "A small town on the line. Build it up and the road runs on." })
    }
    if !((from != "") && !first) {
      G.cine = Ent.mk { $0.steps = steps; $0.i = 0.0; $0.t = 0.0 }
    }
    save()
  })
}
var TITLE_T: Ent = NIL
func makeTitle() {
  HIDEX = 99999.0
  var t = newTown(0.0)
  TITLE_T = t
  T = t
  t.won = true
  t.hide.alive = false
  t.trainSeen = true
  t.rails = 1.0
  t.tod = 0.5
  t.day = 9.0
  t.started = true
  var lv: NumMap = NumMap.of([("hall", 4.0), ("mansion", 3.0), ("store", 3.0), ("sheriff", 2.0), ("saloon", 4.0), ("ranch", 2.0), ("smith", 2.0), ("stable", 2.0), ("bank", 2.0), ("church", 2.0), ("station", 2.0), ("wallW", 2.0), ("wallE", 2.0), ("towerW", 1.0), ("towerE", 2.0)])
  for k in keys(lv) {
    t.b[k].lvl = lv[k]
    if k.startsWith("wall") {
      t.b[k].hp = 100.0
    }
  }
  for q in rng(0.0, 9.0) {
    _ = addPerson("idle", rnd(-700.0, 900.0))
  }
  for q in rng(0.0, 3.0) {
    setJob(addPerson("idle", rnd(-300.0, 300.0)), "builder")
  }
  for q in rng(0.0, 4.0) {
    setJob(addPerson("idle", rnd(-300.0, 300.0)), "deputy")
  }
  for q in rng(0.0, 2.0) {
    setJob(addPerson("idle", DEF.ranch.x + rnd(-100.0, 100.0)), "rancher")
  }
  for q in rng(0.0, 6.0) {
    t.cows.append(Ent.mk { $0.x = DEF.ranch.x + rnd(-240.0, 180.0); $0.tx = DEF.ranch.x + rnd(-240.0, 180.0); $0.z = rnd(-4.0, 6.0); $0.face = 1.0; $0.ph = rnd(6.0); $0.v = q % 4.0; $0.wait = rnd(5.0) })
  }
  for cx in [CAMPW, CAMPE] {
    _ = addPerson("drifter", cx + 30.0)
  }
  makeLand(0.0)
  t.wx.next = 26.0
}
func titleTick(_ dt: Double) {
  T = TITLE_T
  P.x = G.cam.x
  POSTS = []
  NEAR = NIL
  T.tod = (T.tod + dt / 70.0) % 1.0
  T.day = 9.0
  timersTick(dt)
  peopleTick(dt)
  trainTick(dt)
  herdTick(dt)
  weatherTick(dt)
  partsTick(dt)
  coinsTick(dt)
  for i in rngDown(T.fx.length - 1.0, 0.0) {
    T.fx[i].t += dt
    if (T.fx[i].t >= T.fx[i].max) {
      T.fx.splice(i, 1.0)
    }
  }
  if (T.wx.boltT > 0.0) {
    T.wx.boltT -= dt
  }
  T.ground.length = 0.0
  if !(T.train !== NIL) {
    T.ttT = or(T.ttT, 6.0) - dt
    if (T.ttT <= 0.0) {
      T.ttT = 30.0
      callTrain(false)
      G.cine = NIL
    }
  } else if ((T.train.state == "stop") && (T.train.t > 7.0)) {
    T.train.state = "out"
    T.train.t = 0.0
  }
  if ((T.wx.next <= 0.0) && !(T.wx.ev != "")) {
    T.wx.ev = "storm"
    T.wx.evT = 0.0
    T.wx.dur = 26.0
    T.wx.next = 60.0
  }
  G.cam.x = 520.0 + sin(G.t * 0.045) * 640.0
  G.cam.zoom = 1.0
  G.toast = NIL
  G.summary = NIL
}
var HOLD = Ent.mk { $0.coinB = false; $0.gunB = false }
var PRESS = Ent.mk { $0.coinB = false; $0.gunB = false }
var PAD = Ent.mk { $0.on = false; $0.id = 0.0; $0.x0 = 0.0; $0.y0 = 0.0; $0.dx = 0.0 }
func skipCine() {
  var ci = G.cine
  if ((ci !== NIL) && (ci.t > 0.7)) {
    ci.t = ci.steps[ci.i].d
  }
}
var lastT = 0.0
func frame(_ now: Double) {
  var rdt = min(0.05, or((now - lastT) / 1000.0, 0.0))
  lastT = now
  G.rdt = rdt
  var dt = rdt * G.slow
  G.dt = dt
  if (G.mode == "title") {
    G.t += dt
    titleTick(dt)
  } else if (((G.mode == "play") || (G.mode == "duel")) || (G.mode == "gallery")) {
    G.t += dt
    var ax = 0.0
    if (PAD.on && (abs(PAD.dx) > 12.0)) {
      ax = sgn(PAD.dx)
    }
    var ci = G.cine
    if (ci !== NIL) {
      ci.t += rdt
      var st = ci.steps[ci.i]
      ax = 0.0
      if ((st.ride != 0.0) && (abs(st.ride - P.x) > 20.0)) {
        ax = sgn(st.ride - P.x)
      }
      if (ci.t >= st.d) {
        ci.i += 1.0
        ci.t = 0.0
        if (ci.i >= ci.steps.length) {
          G.cine = NIL
          if (ci.done != nil)/*TODO truthy F*/ {
            ci.done()
          }
        }
      }
    }
    if (G.mode == "duel") {
      duelTick(rdt)
      ax = 0.0
    } else if (G.mode == "gallery") {
      galleryTick(rdt)
      ax = 0.0
    } else if !(G.cine !== NIL) {
      if (PRESS.coinB || HOLD.coinB) {
        toss(PRESS.coinB)
      }
      if (PRESS.gunB || HOLD.gunB) {
        shoot()
      }
    }
    PRESS.gunB = false; PRESS.coinB = PRESS.gunB
    timersTick(rdt)
    playerTick(dt, ax)
    townTick(dt)
    var c = G.cam
    var st = ((G.cine !== NIL) ? G.cine.steps[G.cine.i] : NIL)
    var tx = P.x + P.face * 70.0 * clamp(abs(P.vx) / 150.0, 0.0, 1.0)
    var tz = c.tz
    var k = 3.0
    if (st !== NIL) {
      tz = ((G.gal !== NIL) ? G.gal.zoom : or(st.z, 1.0))
      k = 1.5
      tx = (((st.follow == "train") && (T.train !== NIL)) ? T.train.x + 230.0 : ((st.x != 0.0) ? ((st.ride != 0.0) ? P.x : st.x) : tx))
    } else if (G.duel !== NIL) {
      tx = (P.x + G.duel.bx) / 2.0
      k = 2.0
    } else if (G.gal !== NIL) {
      tx = 0.0
      tz = G.gal.zoom
      k = 2.0
    }
    c.x += (tx - c.x) * min(1.0, rdt * k)
    c.x = clamp(c.x, -HALF - 120.0, HALF + 120.0)
    c.zoom += (tz - c.zoom) * min(1.0, rdt * 1.8)
  }
  var c = G.cam
  c.shake = max(0.0, c.shake - rdt * 14.0)
  c.ox = (rnd01() - 0.5) * c.shake * 2.0
  G.barK += ((((G.cine !== NIL) || (G.duel !== NIL)) ? 1.0 : 0.0) - G.barK) * min(1.0, rdt * 4.0)
  if (G.fade > 0.0) {
    G.fade -= rdt * 1.1
  }
  if !((G.mode == "title") && drawCard(X, "title", 1.0)) {
    renderView(X, c.x + c.ox, S * c.zoom, W, H, GY + (rnd01() - 0.5) * c.shake, DPR, WCV, WX)
    drawGrade(X)
  } else {
    drawTitleFx(X)
  }
  if (G.gal !== NIL) {
    if (!(G.cine !== NIL) && (G.mode == "gallery")) {
      drawGalHud(X)
    }
  } else if (G.mode != "title") {
    if (!(G.cine !== NIL) && !(G.duel !== NIL)) {
      drawHud(X)
    }
    drawPip(X)
  }
  drawCine(X)
  musicTick(rdt)
  bedsTick()
  uiCine(((G.cine !== NIL) || (G.duel !== NIL)))
}
