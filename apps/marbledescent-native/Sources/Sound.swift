import AVFoundation
import Foundation

/// Everything you hear, made in code: effects, a per-world music loop, and waterfall rush.
final class Sound {
    private struct Voice {
        var wave: Int        // 0 sine, 1 triangle, 2 square, 3 saw, 4 noise
        var f: Double, f2: Double, dur: Double, vol: Double
        var t: Double
        var phase = 0.0
        var music = false
        var pad = false
        var pan = 0.0
    }
    private let engine = AVAudioEngine()
    private var node: AVAudioSourceNode?
    private var voices: [Voice] = []
    private let lock = NSLock()
    private let rate = 44100.0
    private var running = false
    var musicOn = true
    var sfxOn = true
    var theme = 0
    var slowmo = false
    var rush = 0.0
    var roll = 0.0
    var quiet = false
    /// Which world's air to play: 0 meadow, 1 forest, 2 desert, 3 coast, 4 ice, 5 lava.
    var ambience = 0
    private var wA = 0.0, wB = 0.0, rum = 0.0, ambT = 0.0, nextCall = 2.0
    private var rushNow = 0.0
    private var low = 0.0
    private var rollNow = 0.0
    private var rlow = 0.0
    private var rng: UInt32 = 0x9E3779B9
    private var sampleNo = 0, nextStep = 0, step = 0
    private var echo = [Float](repeating: 0, count: 13230)
    private var ei = 0

    private struct Score { let bpm: Double; let chords: [[Double]]; let arp: [Int]; let bass: [Int] }
    private let scores: [Score] = [
        Score(bpm: 104, chords: [[261.6, 329.6, 392, 523.3], [220, 261.6, 329.6, 440], [174.6, 220, 261.6, 349.2], [196, 246.9, 293.7, 392]], arp: [0, 1, 2, 3, 2, 1, 0, 2, 1, 2, 3, 2, 0, 1, 2, 1], bass: [0, 9, 9, 9, 0, 9, 0, 9, 0, 9, 9, 9, 0, 9, 0, 9]),
        Score(bpm: 92, chords: [[293.7, 349.2, 440, 587.3], [233.1, 293.7, 349.2, 466.2], [261.6, 329.6, 392, 523.3], [220, 277.2, 329.6, 440]], arp: [0, 2, 1, 3, 0, 2, 1, 3, 0, 2, 1, 3, 2, 1, 0, 1], bass: [0, 9, 9, 0, 9, 9, 0, 9, 0, 9, 9, 0, 9, 9, 0, 9]),
        Score(bpm: 118, chords: [[220, 261.6, 329.6, 440], [174.6, 220, 261.6, 349.2], [196, 246.9, 293.7, 392], [164.8, 196, 246.9, 329.6]], arp: [0, 9, 2, 9, 3, 9, 2, 1, 0, 9, 2, 9, 3, 2, 9, 1], bass: [0, 9, 0, 9, 0, 9, 0, 0, 0, 9, 0, 9, 0, 9, 0, 0])
    ]

    func start() {
        if running { return }
        let session = AVAudioSession.sharedInstance()
        try? session.setCategory(.ambient, options: [.mixWithOthers])
        try? session.setActive(true)
        guard let fmt = AVAudioFormat(standardFormatWithSampleRate: rate, channels: 2) else { return }
        let src = AVAudioSourceNode(format: fmt) { [weak self] _, _, frameCount, abl -> OSStatus in
            let list = UnsafeMutableAudioBufferListPointer(abl)
            guard let me = self, list.count > 0, let rl = list[0].mData else { return noErr }
            let L = rl.assumingMemoryBound(to: Float.self)
            var Rr = L
            if list.count > 1, let rr = list[1].mData { Rr = rr.assumingMemoryBound(to: Float.self) }
            me.render(L, Rr, Int(frameCount))
            return noErr
        }
        node = src
        engine.attach(src)
        engine.connect(src, to: engine.mainMixerNode, format: fmt)
        engine.mainMixerNode.outputVolume = 0.9
        do { try engine.start(); running = true } catch { running = false }
    }
    func resume() { if running && !engine.isRunning { try? engine.start() } }

    /// Cheap white noise for the audio thread.
    @inline(__always) private func noise() -> Double {
        rng ^= rng << 13; rng ^= rng >> 17; rng ^= rng << 5
        return Double(rng) / 2147483648.0 - 1
    }

    func tone(_ f: Double, _ dur: Double, _ wave: Int, _ vol: Double, _ f2: Double = 0, delay: Double = 0, music: Bool = false, pad: Bool = false, pan: Double = 0) {
        lock.lock()
        if voices.count < 48 { voices.append(Voice(wave: wave, f: f, f2: f2, dur: dur, vol: vol, t: -delay, music: music, pad: pad, pan: pan)) }
        lock.unlock()
    }

    private func render(_ L: UnsafeMutablePointer<Float>, _ R: UnsafeMutablePointer<Float>, _ n: Int) {
        lock.lock()
        let dt = 1 / rate
        let sc = scores[theme % scores.count]
        let stepLen = Int(rate * 60 / (sc.bpm * (slowmo ? 0.62 : 1)) / 4)
        for i in 0..<n {
            sampleNo += 1
            if sampleNo >= nextStep {
                nextStep = sampleNo + stepLen
                if musicOn && !quiet { seq(sc) }
                step += 1
            }
            var l = 0.0, r = 0.0, wet = 0.0
            var k = 0
            while k < voices.count {
                var v = voices[k]
                v.t += dt
                if v.t > v.dur { voices.remove(at: k); continue }
                if v.t < 0 { voices[k] = v; k += 1; continue }
                let u = v.t / v.dur
                let env = v.pad ? v.vol * min(1, u / 0.2) * min(1, (1 - u) / 0.3) : v.vol * pow(0.001, u) * min(1, v.t / 0.004)
                let f = v.f2 > 0 ? v.f * pow(v.f2 / v.f, u) : v.f
                v.phase += f * dt
                let ph = v.phase - floor(v.phase)
                var x: Double
                switch v.wave {
                case 0: x = sin(2 * .pi * ph)
                case 1: x = 4 * abs(ph - 0.5) - 1
                case 2: x = ph < 0.5 ? 0.6 : -0.6
                case 3: x = (2 * ph - 1) * 0.6
                default: x = noise()
                }
                let s = x * env * (v.music ? (musicOn ? 1 : 0) : (sfxOn ? 1 : 0))
                l += s * (1 - max(0, v.pan)); r += s * (1 + min(0, v.pan))
                if v.music { wet += s }
                voices[k] = v
                k += 1
            }
            rushNow += (rush - rushNow) * 0.0004
            if rushNow > 0.001 && sfxOn {
                low += (noise() - low) * 0.08
                l += low * rushNow * 0.22; r += low * rushNow * 0.2
            }
            rollNow += (roll - rollNow) * 0.001
            if rollNow > 0.002 && sfxOn && !quiet {
                rlow += (noise() - rlow) * (0.02 + rollNow * 0.05)
                let rs = rlow * rollNow * 0.6
                l += rs; r += rs
            }
            if sfxOn {
                // the air of the place: wind in gusts, surf on the coast, a low rumble by the lava, and birds
                ambT += dt
                let k = min(5, max(0, ambience))
                wA += (noise() - wA) * 0.06; wB += (wA - wB) * 0.25
                let gust: Double = 0.5 + 0.5 * sin(ambT * 0.31) * sin(ambT * 0.13 + 1.3)
                let amt: [Double] = [0.16, 0.14, 0.3, 0.2, 0.42, 0.12]
                var a: Double = wB * (0.25 + 0.75 * gust) * amt[k]
                if k == 3 { let sw = max(0, sin(ambT * 0.5)); a += wB * sw * sw * sw * 0.55 }
                if k == 5 { rum += (noise() - rum) * 0.004; a += rum * 1.6; if rng & 0x3FFF == 0 { a += noise() * 0.25 } }
                l += a; r += a * 0.85
                if ambT >= nextCall {
                    nextCall = ambT + 1.2 + Double(rng % 5000) / 1000
                    let pan: Double = Double(rng % 200) / 100 - 1
                    if k == 0 || k == 1 {
                        let f0: Double = 2400 + Double(rng % 1900), n: Int = 2 + Int(rng % 4)
                        for q in 0..<n where voices.count < 48 {
                            let up = q % 2 == 0
                            let fa: Double = up ? f0 : f0 * 1.18, fb: Double = up ? f0 * 1.25 : f0 * 0.9
                            voices.append(Voice(wave: 0, f: fa, f2: fb, dur: 0.08, vol: 0.035, t: -Double(q) * 0.11, pan: pan))
                        }
                    } else if k == 3 {
                        for q in 0..<2 where voices.count < 48 {
                            voices.append(Voice(wave: 1, f: 1250, f2: 820, dur: 0.3, vol: 0.03, t: -Double(q) * 0.36, pan: pan))
                        }
                        nextCall += 3
                    }
                }
            }
            let e = Double(echo[ei])
            echo[ei] = Float(wet * 0.35 + e * 0.38)
            ei = (ei + 1) % echo.count
            l += e * 0.5; r += e * 0.5
            L[i] = Float(max(-1, min(1, l * 0.8)))
            R[i] = Float(max(-1, min(1, r * 0.8)))
        }
        lock.unlock()
    }

    // called with the lock held
    private func seq(_ sc: Score) {
        let bar = (step / 16) % sc.chords.count, st = step % 16, ch = sc.chords[bar]
        let a = sc.arp[st]
        if a < 9 { voices.append(Voice(wave: 1, f: ch[a] * 2, f2: 0, dur: 0.32, vol: 0.05, t: 0, music: true, pad: false, pan: st % 2 == 0 ? -0.3 : 0.3)) }
        if sc.bass[st] == 0 { voices.append(Voice(wave: 1, f: ch[0] / 2, f2: 0, dur: 0.3, vol: 0.12, t: 0, music: true)) }
        if st == 0 { for f in ch.prefix(3) { voices.append(Voice(wave: 0, f: f, f2: 0, dur: 2.2, vol: 0.022, t: 0, music: true, pad: true)) } }
        if st % 4 == 0 { voices.append(Voice(wave: 0, f: 120, f2: 45, dur: 0.16, vol: 0.12, t: 0, music: true)) }
        if st % 4 == 2 { voices.append(Voice(wave: 4, f: 1, f2: 0, dur: 0.05, vol: 0.025, t: 0, music: true)) }
    }

    /// A rising note for each panel of a streak.
    func note(_ step: Int) {
        tone(523.25 * pow(2.0, Double(min(step, 14)) / 12.0), 0.12, 0, 0.11)
    }

    func sfx(_ n: String) {
        switch n {
        case "bump": tone(160, 0.08, 2, 0.08)
        case "land": tone(110, 0.12, 1, 0.2); tone(240, 0.08, 0, 0.08, 90)
        case "clack": tone(900, 0.05, 2, 0.1, 400)
        case "splat": tone(300, 0.25, 3, 0.12, 60); tone(140, 0.3, 4, 0.08)
        case "fell": tone(700, 0.8, 0, 0.14, 80)
        case "acid": tone(300, 0.6, 3, 0.12, 50)
        case "check": tone(660, 0.12, 0, 0.15); tone(990, 0.16, 0, 0.15, delay: 0.09)
        case "goal": for (k, f) in [523.0, 659, 784, 1047].enumerated() { tone(f, 0.25, 1, 0.18, delay: Double(k) * 0.11) }
        case "pow": tone(1320, 0.09, 0, 0.14); tone(1760, 0.14, 0, 0.12, delay: 0.06)
        case "crack": tone(240, 0.12, 3, 0.08, 90)
        case "tick": tone(1000, 0.04, 2, 0.05)
        case "over": tone(220, 0.8, 3, 0.12, 55)
        case "tube": tone(300, 0.5, 0, 0.12, 900)
        case "pop": tone(700, 0.08, 0, 0.12, 300)
        case "splash": tone(520, 0.12, 1, 0.1, 140); tone(1, 0.15, 4, 0.05)
        case "shield": tone(500, 0.2, 0, 0.14, 1200)
        case "tap": tone(880, 0.05, 0, 0.08)
        case "beep": tone(660, 0.14, 0, 0.16)
        case "boom": tone(110, 0.7, 3, 0.3, 32); tone(1, 0.6, 4, 0.22); tone(440, 0.9, 0, 0.12, 1760)
        case "go": tone(990, 0.4, 0, 0.2); tone(1320, 0.4, 0, 0.12)
        case "wipe": tone(420, 0.5, 3, 0.12, 70); tone(1, 0.45, 4, 0.12)
        case "drift": tone(1, 0.3, 4, 0.08)
        case "scrape": tone(1, 0.12, 4, 0.06); tone(180, 0.1, 2, 0.05)
        default: break
        }
    }
}
