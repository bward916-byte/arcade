import Foundation
#if canImport(AVFoundation)
import AVFoundation
#endif

// Sound: every tone and burst of noise is made here, as in the web game. Nothing is loaded.

final class AudioState {
    var ac = 0.0
    var nextNote = 0.0
    var step = 0.0
    var drumT = 0.0
}
let A = AudioState()

final class Synth {
    static let shared = Synth()
    private struct Voice {
        var kind: Int          // 0 sine, 1 square, 2 triangle, 3 sawtooth, 4 noise
        var f: Double
        var slide: Double      // the pitch at the end, as a share of the start
        var dur: Double
        var vol: Double
        var t: Double
        var phase = 0.0
        var low = 0.0
        var band = 0.0
        var q = 1.0
        var filt = 0           // 0 lowpass, 1 highpass, 2 bandpass
    }
    private struct Bed {
        var gain = 0.0
        var want = 0.0
        var f: Double
        var q: Double
        var filt: Int
        var low = 0.0
        var band = 0.0
    }
    private var voices: [Voice] = []
    private var beds: [String: Bed] = [
        "wind": Bed(f: 420, q: 0.6, filt: 2), "rain": Bed(f: 2400, q: 0.3, filt: 1), "fire": Bed(f: 900, q: 0.8, filt: 2),
        "roar": Bed(f: 160, q: 0.9, filt: 0), "train": Bed(f: 240, q: 0.7, filt: 0), "crick": Bed(f: 4300, q: 14, filt: 2)]
    private let lock = NSLock()
    private let rate = 44100.0
    private var master = 0.8
    private var wantMaster = 0.8
    private var running = false
    #if canImport(AVFoundation)
    private let engine = AVAudioEngine()
    private var node: AVAudioSourceNode?
    #endif

    func start() {
        #if canImport(AVFoundation)
        if running { if !engine.isRunning { try? engine.start() }; return }
        let session = AVAudioSession.sharedInstance()
        try? session.setCategory(.playback, options: [.mixWithOthers])
        try? session.setActive(true)
        guard let fmt = AVAudioFormat(standardFormatWithSampleRate: rate, channels: 1) else { return }
        let src = AVAudioSourceNode(format: fmt) { [weak self] _, _, frameCount, audioBufferList -> OSStatus in
            let list = UnsafeMutableAudioBufferListPointer(audioBufferList)
            let n = Int(frameCount)
            guard let me = self, list.count > 0, let raw = list[0].mData else { return noErr }
            me.render(raw.assumingMemoryBound(to: Float.self), n)
            return noErr
        }
        node = src
        engine.attach(src)
        engine.connect(src, to: engine.mainMixerNode, format: fmt)
        do { try engine.start(); running = true } catch { running = false }
        #endif
    }
    func setMaster(_ v: Double) { lock.lock(); wantMaster = v; lock.unlock() }
    func tone(_ f: Double, _ dur: Double, _ type: String, _ vol: Double, _ slide: Double, _ delay: Double) {
        if !running || f <= 0 || dur <= 0 { return }
        let k = type == "square" ? 1 : (type == "triangle" ? 2 : (type == "sawtooth" ? 3 : 0))
        add(Voice(kind: k, f: f, slide: slide > 0 ? max(20 / f, slide) : 1, dur: dur, vol: vol, t: -delay))
    }
    func burst(_ dur: Double, _ f: Double, _ type: String, _ vol: Double, _ q: Double, _ delay: Double, _ slide: Double) {
        if !running || dur <= 0 { return }
        var v = Voice(kind: 4, f: max(30, f), slide: slide > 0 ? slide : 1, dur: dur, vol: vol, t: -delay)
        v.q = 1 / max(0.3, q)
        v.filt = type == "highpass" ? 1 : (type == "bandpass" ? 2 : 0)
        add(v)
    }
    func bed(_ name: String, _ v: Double, _ f: Double) {
        lock.lock()
        if var b = beds[name] { b.want = v; if f > 0 { b.f = f }; beds[name] = b }
        lock.unlock()
    }
    private func add(_ v: Voice) {
        lock.lock()
        if voices.count < 56 { voices.append(v) }
        lock.unlock()
    }
    private func render(_ out: UnsafeMutablePointer<Float>, _ n: Int) {
        lock.lock()
        let dt = 1 / rate
        var bedList = Array(beds.values), bedKeys = Array(beds.keys)
        for i in 0..<n {
            var s = 0.0
            let white = Double.random(in: -1...1)
            for k in 0..<voices.count {
                var v = voices[k]
                v.t += dt
                if v.t < 0 || v.t > v.dur { voices[k] = v; continue }
                let u = v.t / v.dur
                let env = (v.t < 0.008 ? v.t / 0.008 : 1) * v.vol * pow(0.0008 / max(v.vol, 0.001), u)
                let f = v.slide != 1 ? v.f * pow(v.slide, u) : v.f
                var x = 0.0
                if v.kind == 4 {
                    let w = Double.random(in: -1...1)
                    let fc = 2 * sin(Double.pi * min(f, 7000) / rate)
                    v.low += fc * v.band
                    let high = w - v.low - v.q * v.band
                    v.band += fc * high
                    x = (v.filt == 0 ? v.low : (v.filt == 1 ? high : v.band)) * 1.5
                } else {
                    v.phase += f * dt
                    if v.phase >= 1 { v.phase -= 1 }
                    let p = v.phase
                    switch v.kind {
                    case 0: x = sin(2 * Double.pi * p)
                    case 1: x = p < 0.5 ? 0.6 : -0.6
                    case 2: x = 4 * abs(p - 0.5) - 1
                    default: x = (2 * p - 1) * 0.7
                    }
                }
                s += x * env
                voices[k] = v
            }
            for k in 0..<bedList.count {
                var b = bedList[k]
                b.gain += (b.want - b.gain) * 0.00009
                if b.gain > 0.0005 {
                    let fc = 2 * sin(Double.pi * min(b.f, 7000) / rate), dq = 1 / max(0.3, b.q)
                    b.low += fc * b.band
                    let high = white - b.low - dq * b.band
                    b.band += fc * high
                    s += (b.filt == 0 ? b.low : (b.filt == 1 ? high : b.band)) * b.gain * 1.4
                }
                bedList[k] = b
            }
            master += (wantMaster - master) * 0.0003
            out[i] = Float(max(-1, min(1, tanh(s * master * 1.2))))
        }
        for k in 0..<bedList.count { beds[bedKeys[k]] = bedList[k] }
        voices.removeAll { $0.t > $0.dur }
        lock.unlock()
    }
}

func audioStart() { A.ac = 1; Synth.shared.start() }
func audioMute(_ m: Bool) { Synth.shared.setMaster(m ? 0 : 0.8) }
func tone(_ f: Double, _ dur: Double, _ type: String = "sine", _ vol: Double = 0.2, _ slide: Double = 0, _ delay: Double = 0) {
    Synth.shared.tone(f, dur, type, vol, slide, delay)
}
func burst(_ dur: Double, _ f: Double, _ type: String = "lowpass", _ vol: Double = 0.4, _ q: Double = 1, _ delay: Double = 0, _ slide: Double = 1) {
    Synth.shared.burst(dur, f, type, vol, q, delay, slide)
}
func bedSet(_ name: String, _ v: Double, _ f: Double = 0) { Synth.shared.bed(name, v, f) }
