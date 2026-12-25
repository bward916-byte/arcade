import SwiftUI
import AVFoundation
import AudioToolbox

// Runs a workout: which step is up, the clock, and the voice.
final class Session: ObservableObject {
    let workout: Workout
    @Published var index = 0
    @Published var left = 0
    @Published var paused = false { didSet { if paused != oldValue { tellWatch() } } }
    @Published var elapsed = 0
    @Published var finished = false
    // Seconds added to the current rest.
    @Published var bonus = 0
    // Pounds on the current move.
    @Published var weight = 10
    @Published var voice: Bool {
        didSet { UserDefaults.standard.set(voice, forKey: "voice") }
    }

    private var ticker: Timer?
    private let coach = Coach()
    private var quiet = false
    // The heaviest she went on each weighted move this workout, and the ones that set a new best.
    private var lifted: [String: Int] = [:]
    @Published var records: [String] = []
    // True once her watch says it is recording this workout, so the phone does not save a second copy to Health.
    var watchRecording = false
    private var saidHalf = false
    private var saidLast = false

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
        WatchLink.shared.onCommand = { [weak self] what in
            guard let self, !self.finished else { return }
            switch what {
            case "tracking": self.watchRecording = true
            case "next": self.advance()
            case "back": self.back()
            case "pause": if self.step.seconds > 0 { self.paused.toggle() }
            default: break
            }
        }
        enter(0)
        ticker = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { [weak self] _ in self?.tick() }
    }

    // Opens on one step with the clock stopped, for pictures.
    // -1 the finish, -2 a counted move, -3 a timed move, -4 a surprise move.
    func freeze(at code: Int) {
        quiet = true
        let steps = workout.steps
        switch code {
        case -1:
            elapsed = workout.minutes * 60
            finished = true
            return
        case -2: index = steps.firstIndex { !$0.rest && $0.seconds == 0 } ?? 0
        case -3: index = steps.lastIndex { !$0.rest && $0.seconds > 0 } ?? 0
        case -4: index = steps.firstIndex { $0.fun } ?? 0
        default: index = min(max(0, code), steps.count - 1)
        }
        left = max(1, step.seconds * 2 / 3)
        weight = Weights.get(step.title)
        elapsed = 312
    }

    func stop() {
        ticker?.invalidate()
        ticker = nil
        coach.stop()
        if !quiet {
            WatchLink.shared.onCommand = nil
            WatchLink.shared.send(finished ? ["on": true, "finished": true] : ["on": false])
        }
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
        if step.fun && !quiet {
            UserDefaults.standard.set(UserDefaults.standard.integer(forKey: "sillyDone") + 1, forKey: "sillyDone")
        }
        let weighted = !step.rest && !step.fun && step.seconds == 0 && workout.usesWeights
            && Moves.motion(for: step.title).weights && Moves.prop(for: step.title) == .none
        if weighted && !quiet && !UserDefaults.standard.bool(forKey: "simple") {
            lifted[step.title] = max(lifted[step.title] ?? 0, weight)
        }
        if index + 1 >= workout.steps.count {
            records = lifted.keys.sorted().filter { Lifts.add($0, lifted[$0] ?? 0) }.map { "\($0)  ·  \(lifted[$0] ?? 0) lb" }
            finished = true
            stop()
            UINotificationFeedbackGenerator().notificationOccurred(.success)
            say(era("Workout complete. Nice work.", "Workout complete. That was totally awesome!"))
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

    func setWeight(_ pounds: Int) {
        weight = min(200, max(0, pounds))
        Weights.set(step.title, weight)
    }

    // Tells the watch what is up now. Called on every change it would show.
    func tellWatch() {
        guard !quiet, !finished, ticker != nil || index == 0 else { return }
        WatchLink.shared.send([
            "on": true, "finished": false, "step": index,
            "title": step.title, "amount": step.amount, "label": step.label,
            "next": next.map { $0.rest ? "Rest" : $0.title } ?? "",
            "rest": step.rest, "paused": paused,
            "kind": workout.kind.isFlow ? "yoga" : (workout.kind.isCardio ? "cardio" : "strength"),
            "left": step.seconds > 0 ? left : 0,
            "ends": Date().addingTimeInterval(Double(left)).timeIntervalSince1970,
        ])
    }

    private func enter(_ i: Int) {
        withAnimation(.spring(response: 0.45, dampingFraction: 0.85)) { index = i }
        left = step.seconds
        bonus = 0
        weight = Weights.get(step.title)
        paused = false
        tellWatch()
        if step.fun {
            UINotificationFeedbackGenerator().notificationOccurred(.success)
            say(era("Surprise! \(step.title)!", "Party time! \(step.title)!"))
        } else {
            UIImpactFeedbackGenerator(style: .medium).impactOccurred()
            if step.rest {
                say(step.title == "Get Ready" ? era("Get ready. ", "Get pumped! ") + step.cue : era("Rest. ", "Take a chill pill. ") + step.cue)
            } else {
                say(cheer() + (step.amount.isEmpty ? step.title : "\(step.title). \(step.amount)"))
            }
        }
    }

    // A word of encouragement at the halfway mark and on the last move, once each.
    private func cheer() -> String {
        let steps = workout.steps
        if !saidLast, index == (steps.lastIndex { !$0.rest } ?? -1), steps.count > 6 {
            saidLast = true
            return (Era.on ? Lingo.radLast : Lingo.last).randomElement() ?? ""
        }
        if !saidHalf, index >= steps.count / 2, steps.count > 10 {
            saidHalf = true
            return (Era.on ? Lingo.radHalf : Lingo.half).randomElement() ?? ""
        }
        return ""
    }

    private func say(_ text: String) {
        guard voice, !quiet else { return }
        let line = AVSpeechUtterance(string: text.replacingOccurrences(of: " sec", with: " seconds"))
        line.rate = Era.on ? 0.53 : 0.5
        line.pitchMultiplier = Era.on ? 1.18 : 1.0
        coach.say(line)
    }
}

struct PlayerView: View {
    @StateObject private var session: Session
    @EnvironmentObject var log: Log
    @Environment(\.dismiss) private var dismiss
    @State private var asking = false
    @State private var saved = false
    @State private var breathe = false
    @State private var pop = false
    @State private var fresh: [Badge] = []
    @EnvironmentObject var shelf: Shelf
    @AppStorage("simple") private var simple = false
    private let demoStep: Int?
    private let oldPraise = [
        "You crushed it.", "Sweat looks good on you.", "The couch can wait a little longer.",
        "That's how it's done.", "Strong today, stronger tomorrow.", "Somebody get this woman a trophy.",
        "Nothing can stop you now. Except maybe stairs tomorrow.",
    ].randomElement() ?? ""
    private let praise = (Era.on ? Lingo.radPraise : Lingo.praise).randomElement() ?? ""

    init(workout: Workout, demoStep: Int? = nil) {
        _session = StateObject(wrappedValue: Session(workout))
        self.demoStep = demoStep
    }

    private var color: Color { session.step.fun && !session.finished ? Look.party : session.workout.color }

    var body: some View {
        ZStack {
            Look.page.ignoresSafeArea()
            if Era.on {
                Synthwave(horizon: session.finished ? 0.86 : 0.64).opacity(session.finished ? 0.7 : 0.5).ignoresSafeArea()
            }
            LinearGradient(colors: [color.opacity(session.step.rest && !session.finished ? 0.14 : 0.42), .clear], startPoint: .top, endPoint: .center)
                .ignoresSafeArea()
                .animation(.easeInOut(duration: 0.5), value: session.index)
            if session.finished {
                Confetti(colors: [color, .white, Look.party, Look.custom, Color(red: 0.27, green: 0.55, blue: 0.95)])
                done
            } else {
                if session.step.fun { Confetti(colors: [Look.party, .white, Look.custom]).opacity(0.55) }
                running
            }
        }
        .onAppear {
            UIApplication.shared.isIdleTimerDisabled = true
            if Stage.still { pop = true } else { breathe = true }
            if let demoStep { session.freeze(at: demoStep) } else { session.start() }
        }
        .onDisappear {
            UIApplication.shared.isIdleTimerDisabled = false
            session.stop()
            if demoStep == nil { WatchLink.shared.send(["on": false]) }
        }
        .onChange(of: session.finished) { finished in
            if finished && !saved && demoStep == nil {
                saved = true
                let had = Set(log.badges(designs: shelf.list.count).filter { $0.earned }.map { $0.id })
                log.add(session.workout, minutes: session.minutes)
                if let day = session.workout.challengeDay { Challenge.complete(day) }
                fresh = log.badges(designs: shelf.list.count).filter { $0.earned && !had.contains($0.id) }
                if !session.watchRecording { Health.save(session.workout, start: Date().addingTimeInterval(-Double(session.elapsed)), end: Date()) }
            }
        }
        .confirmationDialog("End this workout?", isPresented: $asking, titleVisibility: .visible) {
            Button("End workout", role: .destructive) { dismiss() }
            Button("Keep going", role: .cancel) {}
        }
    }

    private var running: some View {
        let step = session.step
        let timed = step.seconds > 0
        // During a rest the picture shows what is coming.
        let shown = step.rest ? (session.next?.title ?? step.title) : step.title
        let lifts = !simple && !timed && !step.rest && session.workout.usesWeights && Moves.motion(for: step.title).weights && Moves.prop(for: step.title) == .none
        let ring = min(Double(UIScreen.main.bounds.width) - 28, Double(UIScreen.main.bounds.height) * (lifts ? 0.36 : 0.40))
        let punch = (timed && !step.rest && session.left <= 3) ? 1.1 : (step.rest ? 0.82 : 1.0)
        let slide = AnyTransition.asymmetric(insertion: .move(edge: .trailing).combined(with: .opacity), removal: .opacity)
        return VStack(spacing: 0) {
            // Top row: close, progress, voice.
            HStack(spacing: 12) {
                RoundIcon(symbol: "xmark", fill: Look.raised) { asking = true }
                    .accessibilityLabel("End workout")
                VStack(spacing: 6) {
                    GeometryReader { geo in
                        ZStack(alignment: .leading) {
                            Capsule().fill(Color.white.opacity(0.14))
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
                RoundIcon(symbol: session.voice ? "speaker.wave.2.fill" : "speaker.slash.fill", fill: session.voice ? color : Look.raised) {
                    session.voice.toggle()
                }
                .accessibilityLabel(session.voice ? "Turn voice off" : "Turn voice on")
            }
            .padding(.horizontal, 18)
            .padding(.top, 10)

            Spacer(minLength: 10)

            Text(Lingo.label(step).uppercased())
                .font(.system(size: 14, weight: .heavy, design: .rounded))
                .foregroundColor(step.rest ? Look.dim : color)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 20)

            Text(Lingo.title(step))
                .font(Era.on ? .system(size: 32, weight: .black).italic() : .system(size: 32, weight: .heavy, design: .rounded))
                .neon(color)
                .multilineTextAlignment(.center)
                .minimumScaleFactor(0.6)
                .lineLimit(2)
                .padding(.horizontal, 20)
                .padding(.top, 4)
                .id(session.index)
                .transition(slide)

            Spacer(minLength: 10)

            // The move itself, inside the clock when there is one.
            ZStack {
                Circle().fill(
                    RadialGradient(colors: [color.opacity(step.rest ? 0.10 : 0.30), Color.white.opacity(0.04)], center: .center, startRadius: 4, endRadius: ring / 2)
                )
                Circle().stroke(Color.white.opacity(0.10), lineWidth: 12)
                Ticks().padding(14)
                if timed {
                    Circle()
                        .trim(from: 0, to: CGFloat(session.left) / CGFloat(max(1, step.seconds + session.bonus)))
                        .stroke(
                            step.rest
                                ? AngularGradient(colors: [Color.white.opacity(0.6), Color.white.opacity(0.6)], center: .center)
                                : AngularGradient(colors: [color, Era.on ? Era.cyan : Look.party, color], center: .center),
                            style: StrokeStyle(lineWidth: 12, lineCap: .round))
                        .rotationEffect(.degrees(-90))
                        .shadow(color: color.opacity(step.rest ? 0 : 0.7), radius: 8)
                        .animation(.linear(duration: 1), value: session.left)
                }
                Figure(motion: Moves.motion(for: shown), weights: session.workout.usesWeights, bar: Color(white: 0.78), top: color, prop: Moves.prop(for: shown))
                    .padding(ring * 0.01)
                    // A slow drift in and out while she works.
                    .scaleEffect(breathe ? 1.07 : 1.0)
                    .animation(.easeInOut(duration: 2.6).repeatForever(autoreverses: true), value: breathe)
                    // Push in for the last three seconds, pull back for a rest.
                    .scaleEffect(punch)
                    .animation(.spring(response: 0.45, dampingFraction: 0.6), value: punch)
                    .opacity(step.rest ? 0.45 : 1)
                    .id(shown)
                    // Each new move zooms in from small.
                    .transition(.scale(scale: 0.35).combined(with: .opacity))
            }
            .frame(width: ring, height: ring)
            // A little throb on the last three seconds.
            .scaleEffect(timed && !step.rest && session.left <= 3 && session.left % 2 == 1 ? 1.05 : 1)
            .animation(.easeInOut(duration: 0.35), value: session.left)

            Spacer(minLength: 8)

            if timed {
                HStack(alignment: .firstTextBaseline, spacing: 8) {
                    Text("\(session.left)")
                        .font(.system(size: 62, weight: .heavy, design: .rounded))
                        .monospacedDigit()
                        // The last five seconds each drop in large.
                        .id(session.left <= 5 ? session.left : -1)
                        .transition(.scale(scale: 1.6).combined(with: .opacity))
                    Text(step.amount.isEmpty ? "sec" : "sec  ·  \(step.amount)")
                        .font(.system(size: 18, weight: .bold, design: .rounded))
                        .foregroundColor(Look.dim)
                }
                .frame(height: 70)
                .animation(.easeOut(duration: 0.28), value: session.left)
            } else {
                Text(step.amount)
                    .font(.system(size: 46, weight: .heavy, design: .rounded))
                    .foregroundColor(color)
                    .minimumScaleFactor(0.6)
                    .lineLimit(1)
                    .padding(.horizontal, 24)
                    .frame(height: lifts ? 56 : 70)
                if lifts {
                    HStack(spacing: 14) {
                        Text("Weight")
                            .font(.system(size: 15, weight: .bold, design: .rounded))
                            .foregroundColor(Look.dim)
                        RoundIcon(symbol: "minus", fill: Look.raised, size: 40) { session.setWeight(session.weight - 5) }
                            .accessibilityLabel("Less weight")
                        Text(session.weight == 0 ? "None" : "\(session.weight) lb")
                            .font(.system(size: 22, weight: .heavy, design: .rounded))
                            .monospacedDigit()
                            .frame(minWidth: 74)
                        RoundIcon(symbol: "plus", fill: color, size: 40) { session.setWeight(session.weight + 5) }
                            .accessibilityLabel("More weight")
                    }
                    .padding(.bottom, 6)
                }
            }

            Text(step.cue)
                .font(.system(size: 18, weight: .medium))
                .foregroundColor(.white.opacity(0.9))
                .multilineTextAlignment(.center)
                .padding(.horizontal, 28)
                .frame(minHeight: 48)

            if !step.rest, let next = session.next, !next.rest, !next.fun {
                HStack(spacing: 10) {
                    Thumb(name: next.title, weights: session.workout.usesWeights)
                    Text("Then: \(next.title)")
                        .font(.system(size: 15, weight: .semibold, design: .rounded))
                        .foregroundColor(Look.dim)
                }
                .padding(.top, 6)
            } else if !step.rest, let next = session.next {
                Text(next.rest ? era("Then rest", "Then chill") : (next.fun ? era("Then: a surprise", "Then: party time") : "Then: \(next.title)"))
                    .font(.system(size: 15, weight: .semibold, design: .rounded))
                    .foregroundColor(Look.dim)
                    .padding(.top, 6)
            }

            Spacer(minLength: 10)

            // Bottom row: back, pause, on to the next.
            // A rest shows four buttons, so the small ones narrow to leave room for the words on the last.
            let small: CGFloat = step.rest ? 58 : 72
            HStack(spacing: step.rest ? 8 : 10) {
                Button { session.back() } label: { Image(systemName: "backward.fill") }
                    .buttonStyle(Filled(color: Look.raised, tall: true))
                    .frame(width: small)
                    .accessibilityLabel("Back")
                if step.rest {
                    Button { session.left += 15; session.bonus += 15; session.tellWatch() } label: { Text("+15s") }
                        .buttonStyle(Filled(color: Look.raised, tall: true))
                        .frame(width: 72)
                        .accessibilityLabel("Add 15 seconds of rest")
                }
                if timed {
                    Button { session.paused.toggle() } label: { Image(systemName: session.paused ? "play.fill" : "pause.fill") }
                        .buttonStyle(Filled(color: Look.raised, tall: true))
                        .frame(width: small)
                        .accessibilityLabel(session.paused ? "Resume" : "Pause")
                }
                Button { session.advance() } label: {
                    Label(timed ? era("Skip", "Bail") : era("Done", "Rad!"), systemImage: timed ? "forward.fill" : "checkmark")
                }
                .buttonStyle(Filled(color: timed ? Look.raised : color, tall: true))
            }
            .padding(.horizontal, 18)
            .padding(.bottom, 10)
        }
    }

    private var done: some View {
        VStack(spacing: 18) {
            Spacer()
            ZStack {
                Circle().fill(color.opacity(0.25)).frame(width: 230, height: 230)
                Circle().fill(color).frame(width: 186, height: 186).shadow(color: color.opacity(0.6), radius: 22)
                Figure(motion: Moves.named("jack"), bar: .white, top: .white, pants: Color(white: 0.15)).frame(width: 176, height: 176)
            }
            // She zooms in to celebrate.
            .scaleEffect(pop ? 1 : 0.2)
            .animation(.spring(response: 0.6, dampingFraction: 0.55), value: pop)
            .onAppear { pop = true }
            Text(era("Workout complete", "TOTALLY AWESOME!"))
                .font(Era.on ? .system(size: 34, weight: .black).italic() : .system(size: 34, weight: .heavy, design: .rounded))
                .neon(color)
            Text(session.workout.challengeDay.map { "Day \($0) of \(Challenge.days)  ·  \(session.workout.title)" } ?? session.workout.title)
                .font(.system(size: 20, weight: .semibold))
                .foregroundColor(Look.dim)
            Text(praise)
                .font(.system(size: 18, weight: .semibold, design: .rounded))
                .foregroundColor(color)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 30)
            ForEach(session.records, id: \.self) { line in
                HStack(spacing: 10) {
                    Image(systemName: "arrow.up.right").font(.system(size: 18, weight: .bold)).foregroundColor(.white)
                        .frame(width: 40, height: 40)
                        .background(color)
                        .clipShape(Circle())
                    VStack(alignment: .leading, spacing: 1) {
                        Text(era("New best", "New high score")).font(.system(size: 12, weight: .heavy, design: .rounded)).foregroundColor(color)
                        Text(line).font(.system(size: 17, weight: .heavy, design: .rounded))
                    }
                    Spacer()
                }
                .padding(12)
                .background(Look.card)
                .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                .padding(.horizontal, 24)
            }
            ForEach(fresh) { badge in
                HStack(spacing: 10) {
                    Image(systemName: badge.symbol).font(.system(size: 18, weight: .bold)).foregroundColor(.white)
                        .frame(width: 40, height: 40)
                        .background(LinearGradient(colors: [Look.party, Look.accent], startPoint: .topLeading, endPoint: .bottomTrailing))
                        .clipShape(Circle())
                    VStack(alignment: .leading, spacing: 1) {
                        Text(era("New badge", "Fresh badge, dude")).font(.system(size: 12, weight: .heavy, design: .rounded)).foregroundColor(Look.party)
                        Text(badge.title).font(.system(size: 17, weight: .heavy, design: .rounded))
                    }
                    Spacer()
                }
                .padding(12)
                .background(Look.card)
                .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                .plate(16)
                .padding(.horizontal, 18)
            }
            HStack(spacing: 12) {
                tally("\(session.minutes)", "minutes")
                tally("\(session.workout.moveCount)", "sets")
                tally("\(log.streak)", "day streak")
            }
            .padding(.horizontal, 18)
            .padding(.top, 8)
            Spacer()
            Button { dismiss() } label: { Label(era("Finish", "Later, dude"), systemImage: "checkmark") }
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
        .background(Look.card.opacity(0.92))
        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
    }

    private func clock(_ seconds: Int) -> String {
        String(format: "%d:%02d", seconds / 60, seconds % 60)
    }
}
