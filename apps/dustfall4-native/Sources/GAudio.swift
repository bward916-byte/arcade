// Generated from 02-audio.js. Do not edit by hand.
import Foundation

func pluck(_ f: Double, _ vol: Double = 0.12, _ delay: Double = 0.0, _ dur: Double = 1.4) {
  tone(f, dur, "triangle", vol, 0.0, delay)
  tone(f * 2.005, dur * 0.5, "sine", vol * 0.35, 0.0, delay)
  burst(0.03, f * 3.0, "bandpass", vol * 0.7, 3.0, delay)
}
final class SFX_T {
  var K: SFX_T { return self }
  init() { }
  func coin() {
    tone(1900.0 + rnd(300.0), 0.12, "square", 0.05)
    tone(2850.0 + rnd(300.0), 0.2, "sine", 0.07, 0.0, 0.03)
  }
  func slot() {
    tone(1320.0, 0.09, "sine", 0.08)
    tone(1980.0, 0.16, "sine", 0.06, 0.0, 0.05)
  }
  func refund() {
    tone(1500.0, 0.1, "sine", 0.05, 0.7)
  }
  func shot(_ v: Double = 1.0) {
    burst(0.22, 1800.0, "lowpass", 0.5 * v, 0.7, 0.0, 0.2)
    burst(0.5, 300.0, "lowpass", 0.35 * v, 1.0, 0.0, 0.4)
    tone(140.0, 0.12, "square", 0.12 * v, 0.4)
  }
  func far() {
    burst(0.3, 700.0, "lowpass", 0.14, 0.7, 0.0, 0.3)
  }
  func hoof(_ v: Double = 0.1) {
    burst(0.05, rnd(260.0, 420.0), "bandpass", v, 2.0)
  }
  func saw() {
    burst(0.16, 1500.0, "bandpass", 0.06, 2.5)
    burst(0.14, 1100.0, "bandpass", 0.05, 2.5, 0.2)
  }
  func hammer() {
    burst(0.04, 2400.0, "bandpass", 0.12, 5.0)
    tone(rnd(520.0, 640.0), 0.06, "square", 0.03)
  }
  func done() {
    [392.0, 494.0, 587.0, 784.0].jforEach({ (f, i) in pluck(f, 0.13, i * 0.11) })
  }
  func hurt() {
    burst(0.18, 500.0, "lowpass", 0.35)
    tone(180.0, 0.2, "sawtooth", 0.12, 0.5)
  }
  func boom() {
    burst(1.4, 400.0, "lowpass", 0.9, 0.6, 0.0, 0.12)
    tone(60.0, 0.9, "sine", 0.5, 0.5)
  }
  func thunder(_ d: Double = 0.0) {
    burst(2.6, 260.0, "lowpass", 0.85, 0.4, d, 0.25)
    burst(0.25, 3000.0, "highpass", 0.25, 0.5, d)
    tone(48.0, 1.8, "sine", 0.35, 0.7, d)
  }
  func whistle() {
    [466.0, 554.0, 698.0].jforEach({ f in
      tone(f, 1.5, "sawtooth", 0.045, 0.98)
      tone(f * 1.01, 1.5, "square", 0.02, 0.98)
    })
    burst(1.5, 1800.0, "bandpass", 0.07, 2.0)
  }
  func chuff(_ v: Double = 0.2) {
    burst(0.16, 600.0, "bandpass", v, 0.8, 0.0, 0.5)
  }
  func bell() {
    tone(660.0, 1.8, "sine", 0.16)
    tone(1320.0, 1.2, "sine", 0.07)
    tone(1985.0, 0.7, "sine", 0.04)
  }
  func ui() {
    tone(700.0, 0.06, "square", 0.04)
  }
  func gat() {
    burst(0.06, 1500.0, "lowpass", 0.3, 0.8)
    tone(110.0, 0.05, "square", 0.08)
  }
  func cow() {
    tone(150.0, 0.7, "sawtooth", 0.06, 0.8)
    tone(226.0, 0.6, "sine", 0.04, 0.85)
  }
  func neigh() {
    tone(900.0, 0.5, "sawtooth", 0.05, 0.45)
    tone(1150.0, 0.35, "triangle", 0.04, 0.5, 0.05)
  }
  func ufo() {
    tone(320.0, 1.6, "sine", 0.07, 1.9)
    tone(326.0, 1.6, "sine", 0.07, 1.85)
  }
  func heart() {
    tone(58.0, 0.16, "sine", 0.5)
    tone(52.0, 0.2, "sine", 0.4, 0.0, 0.2)
  }
  func win() {
    [523.0, 659.0, 784.0, 1047.0, 784.0, 1047.0, 1319.0].jforEach({ (f, i) in pluck(f, 0.14, i * 0.14, 1.8) })
  }
  func lose() {
    [330.0, 294.0, 247.0, 196.0].jforEach({ (f, i) in pluck(f, 0.13, i * 0.25, 2.0) })
  }
  func whoosh() {
    burst(0.7, 500.0, "bandpass", 0.25, 0.7, 0.0, 3.0)
  }
}
let SFX = SFX_T()
var SCALES: [[Double]] = [[146.8, 174.6, 196.0, 220.0, 261.6, 293.7, 349.2, 392.0], [130.8, 155.6, 174.6, 196.0, 233.1, 261.6, 311.1, 349.2], [164.8, 185.0, 220.0, 246.9, 277.2, 329.6, 370.0, 440.0]]
func musicTick(_ dt: Double) {
  if (!(A.ac != 0.0) || ((G.mode == "title") && (G.t < 1.0))) {
    return
  }
  A.nextNote -= dt
  var raid = ((T !== NIL) && (T.raiders.length > 0.0)) && (G.mode == "play")
  var n = ((T !== NIL) ? nightAmt(T.tod) : 0.0)
  var sc = SCALES[G.town % 3.0]
  if raid {
    A.drumT -= dt
    if (A.drumT <= 0.0) {
      A.drumT = 0.42
      var s = postInc(&A.step, 1.0) % 8.0
      tone(((s % 4.0 == 0.0) ? 62.0 : ((s % 2.0 != 0.0) ? 90.0 : 74.0)), 0.22, "sine", ((s % 4.0 == 0.0) ? 0.4 : 0.16), 0.6)
      if (s % 4.0 == 2.0) {
        burst(0.08, 2000.0, "highpass", 0.06)
      }
      if (s == 7.0) {
        pluck(sc[0.0] / 2.0, 0.1)
      }
    }
    return
  }
  if (A.nextNote > 0.0) {
    return
  }
  var nearSaloon = ((T !== NIL) && (T.b.saloon.lvl > 0.0)) && (n > 0.6) && (abs(P.x - DEF.saloon.x) < 420.0)
  if nearSaloon {
    var s = postInc(&A.step, 1.0) % 16.0
    var pat: [Double] = [0.0, 4.0, 2.0, 4.0, 1.0, 4.0, 2.0, 5.0, 0.0, 4.0, 2.0, 4.0, 3.0, 5.0, 4.0, 2.0]
    var f = sc[pat[s]] * 2.0
    tone(f, 0.22, "square", 0.03)
    tone(f * 2.0, 0.2, "triangle", 0.035)
    if (s % 2.0 == 0.0) {
      tone(sc[[0.0, 0.0, 3.0, 3.0, 4.0, 4.0, 0.0, 0.0][trunc(s / 2.0)]] / 1.0, 0.3, "triangle", 0.05)
    }
    A.nextNote = 0.17
    return
  }
  var s = postInc(&A.step, 1.0)
  var mel: [Double] = [0.0, 2.0, 4.0, 7.0, 5.0, 4.0, 2.0, 4.0, 0.0, 3.0, 5.0, 7.0, 6.0, 4.0, 2.0, 0.0]
  var i = mel[s % 16.0]
  if (hash(s * 3.1 + G.town) > 0.22) {
    pluck(sc[i] * ((n > 0.5) ? 0.5 : 1.0), ((n > 0.5) ? 0.07 : 0.09), 0.0, 2.2)
  }
  if (s % 4.0 == 0.0) {
    pluck(sc[[0.0, 3.0, 4.0, 0.0][trunc(s / 4.0) % 4.0]] / 2.0, 0.08, 0.0, 2.6)
  }
  A.nextNote = ((n > 0.5) ? 0.95 : 0.52 + ((s % 8.0 == 7.0) ? 0.5 : 0.0))
}
func bedsTick() {
  if (!(A.ac != 0.0) || !(T !== NIL)) {
    return
  }
  var w = T.wx
  var n = nightAmt(T.tod)
  var tw = ((w.twister !== NIL) ? clamp(1.0 - abs(w.twister.x - P.x) / 1400.0, 0.0, 1.0) : 0.0)
  bedSet("wind", 0.04 + w.storm * 0.16 + w.dust * 0.2 + w.snow * 0.1 + tw * 0.2, 380.0 + w.storm * 300.0 + tw * 500.0)
  bedSet("rain", w.rain * 0.22)
  var fire = 0.0
  for k in BKEYS {
    if (T.b[k].fire > 0.0) {
      fire = max(fire, clamp(1.0 - abs(DEF[k].x - P.x) / 700.0, 0.0, 1.0))
    }
  }
  if (T.hide.burn > 0.0) {
    fire = max(fire, clamp(1.0 - abs(HIDEX - P.x) / 700.0, 0.0, 1.0))
  }
  bedSet("fire", fire * 0.3)
  bedSet("roar", tw * 0.9, 120.0 + tw * 80.0)
  var tr = T.train
  bedSet("train", (((tr !== NIL) && (abs(tr.v) > 5.0)) ? clamp(1.0 - abs(tr.x - P.x) / 1500.0, 0.0, 1.0) * 0.6 : 0.0))
  bedSet("crick", (((((n > 0.7) && !(w.rain != 0.0)) && !(w.snow != 0.0)) && (G.mode != "title")) ? 0.012 * (1.0 + 0.6 * sin(G.t * 9.0)) : 0.0))
  audioMute(G.mute)
}
