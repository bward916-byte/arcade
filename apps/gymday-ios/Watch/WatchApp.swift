import SwiftUI
import WatchConnectivity
import WatchKit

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
    }
}

final class Link: NSObject, ObservableObject, WCSessionDelegate {
    @Published var now = Now()

    override init() {
        super.init()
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
