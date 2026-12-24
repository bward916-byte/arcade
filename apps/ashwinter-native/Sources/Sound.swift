import AVFoundation
import Foundation
import UIKit

// Every sound is made in code: short voices mixed on the audio thread.
final class Sound {
  static let shared = Sound()
  private struct Voice { var wave: Int; var f: Double; var f2: Double; var dur: Double; var vol: Double; var t = 0.0; var phase = 0.0; var np = 1.0; var hold = 0.0 }
  private let engine = AVAudioEngine()
  private var node: AVAudioSourceNode?
  private var voices: [Voice] = []
  private let lock = NSLock()
  private let rate = 44100.0
  private var running = false
  private var rng: UInt32 = 0x9E3779B9
  var on = true
  func start() {
    if running { if !engine.isRunning { try? AVAudioSession.sharedInstance().setActive(true); try? engine.start() }; return }   // a call, an alarm or unplugged headphones stops the engine: the next sound starts it again
    let session = AVAudioSession.sharedInstance()
    try? session.setCategory(.ambient, options: [.mixWithOthers]); try? session.setActive(true)
    guard let fmt = AVAudioFormat(standardFormatWithSampleRate: rate, channels: 2) else { return }
    let src = AVAudioSourceNode(format: fmt) { [weak self] _, _, frameCount, abl -> OSStatus in
      let list = UnsafeMutableAudioBufferListPointer(abl)
      guard let me = self, list.count > 0, let rl = list[0].mData else { return noErr }
      let L = rl.assumingMemoryBound(to: Float.self); var R = L
      if list.count > 1, let rr = list[1].mData { R = rr.assumingMemoryBound(to: Float.self) }
      me.render(L, R, Int(frameCount)); return noErr
    }
    node = src; engine.attach(src); engine.connect(src, to: engine.mainMixerNode, format: fmt); engine.mainMixerNode.outputVolume = 0.9
    do { try engine.start(); running = true } catch { running = false }
  }
  private func render(_ L: UnsafeMutablePointer<Float>, _ R: UnsafeMutablePointer<Float>, _ n: Int) {
    lock.lock(); var vs = voices; let taken = vs.count; lock.unlock()
    let dt = 1.0 / rate
    for i in 0..<n {
      var s = 0.0
      for k in vs.indices {
        if vs[k].t >= vs[k].dur { continue }
        let u = vs[k].t / vs[k].dur, f = vs[k].f + (vs[k].f2 - vs[k].f) * u
        vs[k].phase += f * dt; let p = vs[k].phase - floor(vs[k].phase)
        var w = 0.0
        switch vs[k].wave {
        case 1: w = 4 * abs(p - 0.5) - 1
        case 2: w = p < 0.5 ? 0.6 : -0.6
        case 3: w = 2 * p - 1
        case 4: vs[k].np += f * 4 * dt; if vs[k].np >= 1 { vs[k].np -= floor(vs[k].np); rng = rng &* 1664525 &+ 1013904223; vs[k].hold = Double(rng >> 8) / 8388608.0 - 1.0 }; w = vs[k].hold   // noise with a pitch: a new value four times per cycle of f, held between, so thunder is low and rain is high
        default: w = sin(p * 2 * Double.pi)
        }
        let env = min(1, vs[k].t / 0.008) * (1 - u) * (1 - u)
        s += w * env * vs[k].vol; vs[k].t += dt
      }
      let o = Float(max(-1, min(1, s))); L[i] = o; R[i] = o
    }
    lock.lock(); let fresh = Array(voices.dropFirst(taken)); voices = vs.filter { $0.t < $0.dur } + fresh; lock.unlock()
  }
  private func add(_ wave: Int, _ f: Double, _ f2: Double, _ dur: Double, _ vol: Double) { if !on { return }; start(); lock.lock(); if voices.count < 24 { voices.append(Voice(wave: wave, f: f, f2: f2, dur: dur, vol: vol)) }; lock.unlock() }
  private var mt = 1.5, mi = 0
  func music(_ dt: Double, _ mood: Int) { guard extraOn("music") else { return };   // a few slow notes under everything: calm at home, low and held outside, a pulse in a raid
    if !on { return }; mt -= dt; if mt > 0 { return }
    let scale: [Double] = [110, 130.8, 146.8, 164.8, 196, 220, 261.6]
    switch mood {
    case 2: mt = 3.4; add(0, 55, 55, 3.2, 0.09); if mi % 3 == 0 { let a = scale[(mi * 5) % 7] * 2; add(1, a, a, 1.6, 0.022) }
    case 3: mt = 0.55; add(0, 73.4, 65, 0.4, 0.15); if mi % 4 == 3 { add(4, 200, 200, 0.05, 0.05) }
    default: mt = 2.6; let a = scale[(mi * 3) % 7]; add(0, a, a, 3.4, 0.045); add(0, a * 1.5, a * 1.5, 3.0, 0.028); if mi % 2 == 0 { add(1, a * 4, a * 4, 1.2, 0.016) }
    }
    mi += 1
  }
  func tap() { add(1, 520, 420, 0.05, 0.12) }
  func buzz(_ heavy: Bool) { if !on { return }; DispatchQueue.main.async { UIImpactFeedbackGenerator(style: heavy ? .heavy : .light).impactOccurred() } }
  func found() { buzz(false); add(1, 520, 660, 0.12, 0.16); add(0, 780, 990, 0.2, 0.1) }
  func shot() { buzz(true); add(4, 900, 300, 0.16, 0.5); add(0, 140, 40, 0.3, 0.55); add(4, 300, 120, 0.45, 0.12) }
  func alarm() { add(2, 880, 860, 0.2, 0.09); add(2, 660, 650, 0.2, 0.05) }
  func beat(_ v: Double) { add(0, 54, 40, 0.12, 0.05 + 0.12 * v); add(0, 46, 34, 0.14, 0.03 + 0.08 * v) }
  func flap() { for k in 0..<6 { add(4, 600, 400, 0.05 + Double(k) * 0.04, 0.05) } }
  func flareHiss() { add(4, 1800, 900, 1.2, 0.04) }
  func rotor() { for k in 0..<10 { add(4, 90, 80, 0.08 + Double(k) * 0.12, 0.05) } }
  func squeak() { add(1, 3200, 4200, 0.06, 0.05); add(1, 3600, 2800, 0.05, 0.04) }
  func siren() { for k in 0..<3 { DispatchQueue.main.asyncAfter(deadline: .now() + Double(k) * 1.1) { self.add(0, 620, 880, 0.55, 0.018); DispatchQueue.main.asyncAfter(deadline: .now() + 0.55) { self.add(0, 880, 620, 0.55, 0.018) } } } }   // far off, rising and falling
  func cicadas() { for k in 0..<10 { DispatchQueue.main.asyncAfter(deadline: .now() + Double(k) * 0.09) { self.add(2, 4200, 4100, 0.05, 0.012) } } }   // the insects that sing through a hot night
  func cough() { for k in 0..<2 { DispatchQueue.main.asyncAfter(deadline: .now() + Double(k) * 0.28) { self.add(4, 340, 180, 0.14, 0.07); self.add(0, 150, 110, 0.12, 0.05) } } }   // a dry cough, twice
  func farShot() { add(4, 500, 200, 0.12, 0.05); add(0, 90, 50, 0.3, 0.05) }
  func bark() { for k in 0..<2 { add(3, 420 - Double(k) * 30, 300, 0.09 + Double(k) * 0.16, 0.035) } }
  func thunder(_ far: Double) { add(4, 70, 30, 1.6 + far * 0.4, 0.3 / (0.6 + far * 0.4)); add(0, 48, 30, 1.2, 0.18 / (0.6 + far * 0.3)) }
  func radioStatic() { add(4, 3000, 2000, 1.8, 0.05); add(4, 1200, 900, 1.2, 0.03); add(1, 880, 760, 0.3, 0.03) }
  func rain(_ v: Double) { add(4, 5200, 4200, 1.9, 0.022 * v); add(4, 2400, 2000, 1.9, 0.012 * v) }
  func wind(_ v: Double) { add(4, 220, 380, 1.4, 0.03 * v); add(4, 380, 200, 1.4, 0.025 * v); add(2, 160, 210, 2.6, 0.012 * v) }
  func gust() { add(4, 300, 140, 2.4, 0.03) }
  func violin() { for (k, f) in [440.0, 494, 523, 494, 440, 392, 440].enumerated() { DispatchQueue.main.asyncAfter(deadline: .now() + Double(k) * 0.45) { self.add(1, f, f * 1.004, 0.55, 0.045) } } }   // a few slow notes from across the street, not quite in tune
  func drip() { add(0, 1400, 600, 0.06, 0.04) }
  func creak() { add(3, 180, 130, 0.35, 0.05); add(1, 360, 300, 0.25, 0.03) }
  func click() { add(1, 1800, 1500, 0.03, 0.1) }
  func thud() { buzz(true); add(4, 200, 200, 0.12, 0.3); add(0, 90, 50, 0.18, 0.4) }
  func glass() { add(4, 2400, 1800, 0.09, 0.14); add(1, 3100, 2500, 0.06, 0.07) }
  func knock() { add(0, 110, 70, 0.14, 0.5); add(4, 200, 200, 0.05, 0.2) }
  func seen() { add(3, 62, 46, 0.9, 0.22); add(0, 124, 92, 0.9, 0.2) }
  func dawn() { add(0, 220, 220, 1.4, 0.1); add(0, 330, 330, 1.6, 0.08); add(0, 440, 440, 1.8, 0.06) }
  func bad() { add(0, 180, 110, 0.5, 0.2) }
  func step() { add(4, 100, 100, 0.03, 0.05) }
  func tick(_ wave: Int, _ f: Double, _ f2: Double, _ dur: Double, _ vol: Double) { add(wave, f, f2, dur, vol) }   // for sounds made elsewhere (Footsteps.swift)
}
