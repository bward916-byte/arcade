import SwiftUI
import WatchConnectivity
import WatchKit
import HealthKit

// The wrist companion: shows the move the phone is on, taps the wrist when it changes, and sends Done back.
@main
struct GymDayWatchApp: App {
    @StateObject private var link = Link()

    var body: some Scene {
        WindowGroup {
            Face().environmentObject(link)
        }
    }
}

// What the phone last said about the workout.
struct Now: Equatable {
    var on = false
    var finished = false
    var title = ""
    var amount = ""
    var label = ""
    var next = ""
    var rest = false
    var paused = false
    // Seconds left on a timed move, and when it runs out. Zero for a move counted in reps.
    var left = 0
    var ends = Date()
    var step = -1
    var kind = "strength"

    init() {}

    init(_ d: [String: Any]) {
        on = d["on"] as? Bool ?? false
        finished = d["finished"] as? Bool ?? false
        title = d["title"] as? String ?? ""
        amount = d["amount"] as? String ?? ""
        label = d["label"] as? String ?? ""
        next = d["next"] as? String ?? ""
        rest = d["rest"] as? Bool ?? false
        paused = d["paused"] as? Bool ?? false
        left = d["left"] as? Int ?? 0
        ends = Date(timeIntervalSince1970: d["ends"] as? Double ?? 0)
        step = d["step"] as? Int ?? -1
        kind = d["kind"] as? String ?? "strength"
    }
}

final class Link: NSObject, ObservableObject, WCSessionDelegate {
    @Published var now = Now()
    @Published var heart = 0
    private let tracker = Tracker()

    override init() {
        super.init()
        tracker.onHeart = { [weak self] beats in self?.heart = beats }
        tracker.onStart = { WCSession.default.sendMessage(["do": "tracking"], replyHandler: nil, errorHandler: nil) }
        guard WCSession.isSupported() else { return }
        WCSession.default.delegate = self
        WCSession.default.activate()
    }

    func send(_ what: String) {
        WKInterfaceDevice.current().play(.click)
        WCSession.default.sendMessage(["do": what], replyHandler: nil, errorHandler: nil)
    }

    private func take(_ d: [String: Any]) {
        let fresh = Now(d)
        DispatchQueue.main.async {
            // A tap on the wrist for each new move, a different one for a rest, and one at the end.
            if fresh.on && fresh.finished && !self.now.finished {
                WKInterfaceDevice.current().play(.success)
            } else if fresh.on && fresh.step != self.now.step {
                WKInterfaceDevice.current().play(fresh.rest ? .stop : .start)
            }
            self.now = fresh
            // Recorded as a workout on the watch for as long as one is running on the phone.
            if fresh.on && !fresh.finished {
                self.tracker.begin(fresh.kind)
            } else {
                self.tracker.end(save: fresh.on && fresh.finished)
            }
        }
    }

    func session(_ session: WCSession, activationDidCompleteWith activationState: WCSessionActivationState, error: Error?) {
        take(session.receivedApplicationContext)
    }

    func session(_ session: WCSession, didReceiveApplicationContext applicationContext: [String: Any]) {
        take(applicationContext)
    }

    func session(_ session: WCSession, didReceiveMessage message: [String: Any]) {
        take(message)
    }
}

struct Face: View {
    @EnvironmentObject var link: Link
    private let accent = Color(red: 1.0, green: 0.42, blue: 0.21)
    private let calm = Color(red: 0.35, green: 0.78, blue: 0.98)

    var body: some View {
        let now = link.now
        let timed = now.left > 0
        if !now.on {
            VStack(spacing: 8) {
                Image(systemName: "figure.strengthtraining.traditional").font(.system(size: 34, weight: .bold)).foregroundColor(accent)
                Text("Start a workout on your phone").font(.system(size: 15, weight: .semibold)).multilineTextAlignment(.center)
            }
        } else if now.finished {
            VStack(spacing: 8) {
                Image(systemName: "checkmark.circle.fill").font(.system(size: 40, weight: .bold)).foregroundColor(accent)
                Text("Workout complete").font(.system(size: 17, weight: .heavy, design: .rounded))
            }
        } else {
            VStack(spacing: 4) {
                Text(now.rest ? now.label.uppercased() : now.title)
                    .font(.system(size: now.rest ? 13 : 18, weight: .heavy, design: .rounded))
                    .foregroundColor(now.rest ? calm : .white)
                    .multilineTextAlignment(.center)
                    .lineLimit(2)
                    .minimumScaleFactor(0.7)
                if timed {
                    if now.paused {
                        Text("\(now.left)").font(.system(size: 44, weight: .heavy, design: .rounded)).foregroundColor(.gray)
                    } else {
                        Text(timerInterval: Date()...max(Date(), now.ends), countsDown: true)
                            .font(.system(size: 44, weight: .heavy, design: .rounded))
                            .monospacedDigit()
                            .foregroundColor(now.rest ? calm : accent)
                    }
                } else {
                    Text(now.amount).font(.system(size: 30, weight: .heavy, design: .rounded)).foregroundColor(accent)
                        .minimumScaleFactor(0.6).lineLimit(1)
                }
                if link.heart > 0 {
                    Label("\(link.heart)", systemImage: "heart.fill").font(.system(size: 13, weight: .heavy, design: .rounded)).foregroundColor(.red)
                }
                if !now.next.isEmpty {
                    Text("Next: \(now.next)").font(.system(size: 12, weight: .medium)).foregroundColor(.gray).lineLimit(1)
                }
                Spacer(minLength: 2)
                HStack(spacing: 6) {
                    Button { link.send("back") } label: { Image(systemName: "backward.fill") }
                        .tint(.gray)
                        .accessibilityLabel("Back")
                    if timed {
                        Button { link.send("pause") } label: { Image(systemName: now.paused ? "play.fill" : "pause.fill") }
                            .tint(.gray)
                            .accessibilityLabel(now.paused ? "Resume" : "Pause")
                    }
                    Button { link.send("next") } label: { Image(systemName: timed ? "forward.fill" : "checkmark") }
                        .tint(now.rest ? calm : accent)
                        .accessibilityLabel(timed ? "Skip" : "Done")
                }
                .buttonStyle(.borderedProminent)
            }
            .padding(.horizontal, 4)
        }
    }
}

// Runs the workout on the watch itself: keeps the app on screen, reads her heart rate, and saves it to Health at the end.
final class Tracker: NSObject, HKWorkoutSessionDelegate, HKLiveWorkoutBuilderDelegate {
    var onHeart: ((Int) -> Void)?
    var onStart: (() -> Void)?
    private let store = HKHealthStore()
    private var session: HKWorkoutSession?
    private var builder: HKLiveWorkoutBuilder?
    private var asking = false

    func begin(_ kind: String) {
        if session != nil {
            // Said again on each move, in case the phone missed it the first time.
            onStart?()
            return
        }
        guard !asking, HKHealthStore.isHealthDataAvailable(),
              let rate = HKQuantityType.quantityType(forIdentifier: .heartRate),
              let energy = HKQuantityType.quantityType(forIdentifier: .activeEnergyBurned) else { return }
        asking = true
        store.requestAuthorization(toShare: [HKObjectType.workoutType(), energy], read: [rate, energy]) { ok, _ in
            DispatchQueue.main.async {
                self.asking = false
                if ok { self.open(kind) }
            }
        }
    }

    private func open(_ kind: String) {
        guard session == nil else { return }
        let setup = HKWorkoutConfiguration()
        setup.activityType = kind == "yoga" ? .yoga : (kind == "cardio" ? .highIntensityIntervalTraining : .traditionalStrengthTraining)
        setup.locationType = .indoor
        guard let made = try? HKWorkoutSession(healthStore: store, configuration: setup) else { return }
        let live = made.associatedWorkoutBuilder()
        live.dataSource = HKLiveWorkoutDataSource(healthStore: store, workoutConfiguration: setup)
        made.delegate = self
        live.delegate = self
        session = made
        builder = live
        let start = Date()
        made.startActivity(with: start)
        live.beginCollection(withStart: start) { began, _ in
            if began { DispatchQueue.main.async { self.onStart?() } }
        }
    }

    // A finished workout is saved. One she backed out of is thrown away.
    func end(save: Bool) {
        guard let made = session, let live = builder else { return }
        session = nil
        builder = nil
        onHeart?(0)
        made.end()
        live.endCollection(withEnd: Date()) { _, _ in
            if save { live.finishWorkout { _, _ in } } else { live.discardWorkout() }
        }
    }

    func workoutSession(_ workoutSession: HKWorkoutSession, didChangeTo toState: HKWorkoutSessionState, from fromState: HKWorkoutSessionState, date: Date) {}
    func workoutSession(_ workoutSession: HKWorkoutSession, didFailWithError error: Error) {}
    func workoutBuilderDidCollectEvent(_ workoutBuilder: HKLiveWorkoutBuilder) {}

    func workoutBuilder(_ workoutBuilder: HKLiveWorkoutBuilder, didCollectDataOf collectedTypes: Set<HKSampleType>) {
        guard let rate = HKQuantityType.quantityType(forIdentifier: .heartRate), collectedTypes.contains(rate),
              let latest = workoutBuilder.statistics(for: rate)?.mostRecentQuantity() else { return }
        let beats = Int(latest.doubleValue(for: HKUnit.count().unitDivided(by: .minute())).rounded())
        DispatchQueue.main.async { self.onHeart?(beats) }
    }
}
