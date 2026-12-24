import SwiftUI
import AVFoundation
import AudioToolbox

// Runs a workout: which step is up, the clock, and the voice.
final class Session: ObservableObject {
    let workout: Workout
    @Published var index = 0
    @Published var left = 0
    @Published var paused = false
    @Published var elapsed = 0
    @Published var finished = false
    @Published var voice: Bool {
        didSet { UserDefaults.standard.set(voice, forKey: "voice") }
    }

    private var ticker: Timer?
    private let speaker = AVSpeechSynthesizer()
    private var quiet = false

    init(_ workout: Workout) {
        self.workout = workout
        voice = UserDefaults.standard.object(forKey: "voice") as? Bool ?? true
    }

    var step: Step { workout.steps[min(index, workout.steps.count - 1)] }
    var next: Step? { index + 1 < workout.steps.count ? workout.steps[index + 1] : nil }
    var progress: Double { Double(index) / Double(max(1, workout.steps.count)) }
    var minutes: Int { max(1, Int((Double(elapsed) / 60).rounded())) }

    func start() {
        guard ticker == nil else { return }
        // Lets the voice play over music and with the ring switch off.
        try? AVAudioSession.sharedInstance().setCategory(.playback, options: [.mixWithOthers])
        try? AVAudioSession.sharedInstance().setActive(true)
        enter(0)
        ticker = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { [weak self] _ in self?.tick() }
    }

    // Opens on a given step with the clock stopped, for pictures. A negative step shows the finish.
    func freeze(at step: Int) {
        quiet = true
        if step < 0 {
            elapsed = workout.minutes * 60
            finished = true
        } else {
            index = min(step, workout.steps.count - 1)
            left = max(1, self.step.seconds * 2 / 3)
            elapsed = 312
        }
    }

    func stop() {
        ticker?.invalidate()
        ticker = nil
        speaker.stopSpeaking(at: .immediate)
    }

    private func tick() {
        guard !paused, !finished else { return }
        elapsed += 1
        guard step.seconds > 0 else { return }
        left -= 1
        if left <= 0 {
            advance()
        } else if left <= 3 {
            AudioServicesPlaySystemSound(1104)
            UIImpactFeedbackGenerator(style: .light).impactOccurred()
        }
    }

    func advance() {
        if index + 1 >= workout.steps.count {
            finished = true
            stop()
            UINotificationFeedbackGenerator().notificationOccurred(.success)
            say("Workout complete. Nice work.")
        } else {
            enter(index + 1)
        }
    }

    func back() {
        guard index > 0 else { return }
        // From a move, step over the rest before it to the move itself.
        var to = index - 1
        if workout.steps[to].rest && to > 0 { to -= 1 }
        enter(to)
    }

    private func enter(_ i: Int) {
        index = i
        left = step.seconds
        paused = false
        UIImpactFeedbackGenerator(style: .medium).impactOccurred()
        if step.rest {
            say("Rest. \(step.cue)")
        } else if step.seconds > 0 {
            say(step.amount.isEmpty ? step.title : "\(step.title). \(step.amount)")
        } else {
            say("\(step.title). \(step.amount)")
        }
    }

    private func say(_ text: String) {
        guard voice, !quiet else { return }
        speaker.stopSpeaking(at: .immediate)
        let line = AVSpeechUtterance(string: text.replacingOccurrences(of: "sec", with: "seconds"))
        line.rate = 0.5
        speaker.speak(line)
    }
}

struct PlayerView: View {
    @StateObject private var session: Session
    @EnvironmentObject var log: Log
    @Environment(\.dismiss) private var dismiss
    @State private var asking = false
    @State private var saved = false
    private let demoStep: Int?

    init(workout: Workout, demoStep: Int? = nil) {
        _session = StateObject(wrappedValue: Session(workout))
        self.demoStep = demoStep
    }

    private var color: Color { session.workout.kind.color }

    var body: some View {
        ZStack {
            Look.page.ignoresSafeArea()
            if session.finished { done } else { running }
        }
        .onAppear {
            UIApplication.shared.isIdleTimerDisabled = true
            if let demoStep { session.freeze(at: demoStep) } else { session.start() }
        }
        .onDisappear {
            UIApplication.shared.isIdleTimerDisabled = false
            session.stop()
        }
        .onChange(of: session.finished) { finished in
            if finished && !saved && demoStep == nil {
                saved = true
                log.add(session.workout.kind, minutes: session.minutes)
            }
        }
        .confirmationDialog("End this workout?", isPresented: $asking, titleVisibility: .visible) {
            Button("End workout", role: .destructive) { dismiss() }
            Button("Keep going", role: .cancel) {}
        }
    }

    private var running: some View {
        let step = session.step
        return VStack(spacing: 0) {
            // Top row: close, progress, voice.
            HStack(spacing: 12) {
                chip("xmark", Look.raised) { asking = true }
                    .accessibilityLabel("End workout")
                VStack(spacing: 6) {
                    GeometryReader { geo in
                        ZStack(alignment: .leading) {
                            Capsule().fill(Look.raised)
                            Capsule().fill(color).frame(width: max(8, geo.size.width * session.progress))
                        }
                    }
                    .frame(height: 8)
                    HStack {
                        Text(clock(session.elapsed))
                        Spacer()
                        Text("\(session.index + 1) of \(session.workout.steps.count)")
                    }
                    .font(.system(size: 13, weight: .semibold, design: .rounded))
                    .foregroundColor(Look.dim)
                }
                chip(session.voice ? "speaker.wave.2.fill" : "speaker.slash.fill", session.voice ? color : Look.raised) {
                    session.voice.toggle()
                }
                .accessibilityLabel(session.voice ? "Turn voice off" : "Turn voice on")
            }
            .padding(.horizontal, 18)
            .padding(.top, 10)

            Spacer(minLength: 12)

            Text(step.label.uppercased())
                .font(.system(size: 14, weight: .heavy, design: .rounded))
                .foregroundColor(step.rest ? Look.dim : color)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 20)

            Text(step.title)
                .font(.system(size: 40, weight: .heavy, design: .rounded))
                .multilineTextAlignment(.center)
                .minimumScaleFactor(0.6)
                .lineLimit(2)
                .padding(.horizontal, 20)
                .padding(.top, 6)

            Spacer(minLength: 12)

            if step.seconds > 0 {
                ZStack {
                    Circle().stroke(Look.raised, lineWidth: 16)
                    Circle()
                        .trim(from: 0, to: CGFloat(session.left) / CGFloat(max(1, step.seconds)))
                        .stroke(step.rest ? Color.white.opacity(0.55) : color, style: StrokeStyle(lineWidth: 16, lineCap: .round))
                        .rotationEffect(.degrees(-90))
                        .animation(.linear(duration: 1), value: session.left)
                    VStack(spacing: 2) {
                        Text("\(session.left)")
                            .font(.system(size: 84, weight: .heavy, design: .rounded))
                            .monospacedDigit()
                        if !step.amount.isEmpty {
                            Text(step.amount)
                                .font(.system(size: 18, weight: .bold, design: .rounded))
                                .foregroundColor(Look.dim)
                        }
                    }
                }
                .frame(width: 240, height: 240)
            } else {
                Text(step.amount)
                    .font(.system(size: 54, weight: .heavy, design: .rounded))
                    .foregroundColor(color)
                    .multilineTextAlignment(.center)
                    .minimumScaleFactor(0.6)
                    .lineLimit(1)
                    .padding(.horizontal, 24)
                    .frame(height: 240)
            }

            Spacer(minLength: 12)

            Text(step.cue)
                .font(.system(size: 19, weight: .medium))
                .foregroundColor(.white.opacity(0.9))
                .multilineTextAlignment(.center)
                .padding(.horizontal, 28)
                .frame(minHeight: 52)

            if !step.rest, let next = session.next {
                Text(next.rest ? "Then rest" : "Then: \(next.title)")
                    .font(.system(size: 15, weight: .semibold, design: .rounded))
                    .foregroundColor(Look.dim)
                    .padding(.top, 8)
            }

            Spacer(minLength: 12)

            // Bottom row: back, pause, on to the next.
            HStack(spacing: 10) {
                Button { session.back() } label: { Image(systemName: "backward.fill") }
                    .buttonStyle(Filled(color: Look.raised, tall: true))
                    .frame(width: 72)
                    .accessibilityLabel("Back")
                if step.seconds > 0 {
                    Button { session.paused.toggle() } label: { Image(systemName: session.paused ? "play.fill" : "pause.fill") }
                        .buttonStyle(Filled(color: Look.raised, tall: true))
                        .frame(width: 72)
                        .accessibilityLabel(session.paused ? "Resume" : "Pause")
                }
                Button { session.advance() } label: {
                    Label(step.seconds > 0 ? "Skip" : "Done", systemImage: step.seconds > 0 ? "forward.fill" : "checkmark")
                }
                .buttonStyle(Filled(color: step.seconds > 0 ? Look.raised : color, tall: true))
            }
            .padding(.horizontal, 18)
            .padding(.bottom, 10)
        }
    }

    private var done: some View {
        VStack(spacing: 18) {
            Spacer()
            Image(systemName: "checkmark")
                .font(.system(size: 60, weight: .heavy))
                .foregroundColor(.white)
                .frame(width: 130, height: 130)
                .background(color)
                .clipShape(Circle())
            Text("Workout complete")
                .font(.system(size: 34, weight: .heavy, design: .rounded))
            Text(session.workout.kind.title)
                .font(.system(size: 20, weight: .semibold))
                .foregroundColor(Look.dim)
            HStack(spacing: 12) {
                tally("\(session.minutes)", "minutes")
                tally("\(session.workout.moveCount)", "sets")
                tally("\(log.streak)", "day streak")
            }
            .padding(.horizontal, 18)
            .padding(.top, 8)
            Spacer()
            Button { dismiss() } label: { Label("Finish", systemImage: "checkmark") }
                .buttonStyle(Filled(color: color, tall: true))
                .padding(.horizontal, 18)
                .padding(.bottom, 10)
        }
    }

    private func tally(_ value: String, _ label: String) -> some View {
        VStack(spacing: 4) {
            Text(value).font(.system(size: 30, weight: .heavy, design: .rounded))
            Text(label).font(.system(size: 13, weight: .medium)).foregroundColor(Look.dim)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 16)
        .background(Look.card)
        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
    }

    private func chip(_ symbol: String, _ fill: Color, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: symbol)
                .font(.system(size: 17, weight: .bold))
                .foregroundColor(.white)
                .frame(width: 46, height: 46)
                .background(fill)
                .clipShape(Circle())
        }
    }

    private func clock(_ seconds: Int) -> String {
        String(format: "%d:%02d", seconds / 60, seconds % 60)
    }
}
