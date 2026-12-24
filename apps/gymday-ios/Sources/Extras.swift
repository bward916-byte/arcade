import WatchConnectivity
import WidgetKit
import AVFoundation
import Foundation
import HealthKit
import UserNotifications

// Saving finished workouts to Apple Health.
enum Health {
    private static let store = HKHealthStore()

    static var available: Bool { HKHealthStore.isHealthDataAvailable() }

    // Asks for permission to write workouts. Calls back on the main thread.
    static func ask(_ done: @escaping (Bool) -> Void) {
        guard available else { done(false); return }
        store.requestAuthorization(toShare: [HKObjectType.workoutType()], read: []) { ok, _ in
            DispatchQueue.main.async { done(ok) }
        }
    }

    private static func activity(_ workout: Workout) -> HKWorkoutActivityType {
        if workout.isCustom { return .functionalStrengthTraining }
        switch workout.kind {
        case .arms, .legs, .upper, .booty: return .traditionalStrengthTraining
        case .total, .aaa: return .functionalStrengthTraining
        case .core: return .coreTraining
        case .cardio, .cardioCore, .flow: return .highIntensityIntervalTraining
        case .yoga: return .yoga
        case .stretch, .roll: return .flexibility
        }
    }

    static func save(_ workout: Workout, start: Date, end: Date) {
        guard available, UserDefaults.standard.bool(forKey: "health") else { return }
        let setup = HKWorkoutConfiguration()
        setup.activityType = activity(workout)
        setup.locationType = .indoor
        let builder = HKWorkoutBuilder(healthStore: store, configuration: setup, device: .local())
        builder.beginCollection(withStart: start) { began, _ in
            guard began else { return }
            builder.endCollection(withEnd: end) { ended, _ in
                guard ended else { return }
                builder.finishWorkout { _, _ in }
            }
        }
    }
}

// A nudge once a day, at the time chosen in Settings.
enum Reminders {
    private static let ids = (1...7).map { "gymday.reminder.\($0)" }

    static func ask(_ done: @escaping (Bool) -> Void) {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound]) { ok, _ in
            DispatchQueue.main.async { done(ok) }
        }
    }

    static func cancel() {
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: ids)
    }

    // One for each day of the week, so each can name that day's workout.
    static func schedule(minutes: Int, rad: Bool) {
        cancel()
        let center = UNUserNotificationCenter.current()
        let week = Kind.week
        for weekday in 1...7 {
            let kind = week[weekday - 1]
            let content = UNMutableNotificationContent()
            content.title = rad ? "Gym Day, dude" : "Gym Day"
            content.body = rad
                ? "It's \(kind.title). Grab the leg warmers, it's time to get pumped."
                : "Today is \(kind.title). Ready when you are."
            content.sound = .default
            var when = DateComponents()
            when.weekday = weekday
            when.hour = minutes / 60
            when.minute = minutes % 60
            let trigger = UNCalendarNotificationTrigger(dateMatching: when, repeats: true)
            center.add(UNNotificationRequest(identifier: ids[weekday - 1], content: content, trigger: trigger))
        }
    }
}

// A copy of her history, workouts and settings in her iCloud, so a new phone or a reinstall starts where she left off.
enum Backup {
    static let restored = Notification.Name("backup.restored")
    private static let slot = "backup"
    // Left to be turned on again by hand, since each needs her permission on the phone in use.
    private static let skipped: Set<String> = ["remind", "health"]
    private static var watching = false
    // Opened only to have its picture taken: nothing is copied either way.
    private static var posing: Bool { UserDefaults.standard.string(forKey: "demo") != nil }

    // Called once at launch. Brings the copy back only when this phone has no history of its own.
    static func start() {
        guard !posing else { return }
        let cloud = NSUbiquitousKeyValueStore.default
        if !watching {
            watching = true
            NotificationCenter.default.addObserver(forName: NSUbiquitousKeyValueStore.didChangeExternallyNotification, object: cloud, queue: .main) { _ in
                if restore() { NotificationCenter.default.post(name: restored, object: nil) }
            }
        }
        cloud.synchronize()
        restore()
    }

    @discardableResult
    private static func restore() -> Bool {
        let local = UserDefaults.standard
        guard local.data(forKey: "log.entries") == nil,
              let copy = NSUbiquitousKeyValueStore.default.dictionary(forKey: slot), !copy.isEmpty else { return false }
        for (name, value) in copy where !skipped.contains(name) { local.set(value, forKey: name) }
        return true
    }

    // Called whenever the app is put away.
    static func save() {
        guard !posing, let name = Bundle.main.bundleIdentifier,
              let all = UserDefaults.standard.persistentDomain(forName: name) else { return }
        let cloud = NSUbiquitousKeyValueStore.default
        // An empty phone never overwrites a copy that has history in it.
        if all["log.entries"] == nil, cloud.dictionary(forKey: slot)?["log.entries"] != nil { return }
        cloud.set(all, forKey: slot)
        cloud.synchronize()
    }
}

// The line to her watch. The phone says which move is up; the watch can say Done, Back or Pause.
final class WatchLink: NSObject, WCSessionDelegate {
    static let shared = WatchLink()
    // Set by the workout that is running.
    var onCommand: ((String) -> Void)?

    func start() {
        guard WCSession.isSupported() else { return }
        WCSession.default.delegate = self
        WCSession.default.activate()
    }

    func send(_ state: [String: Any]) {
        guard WCSession.isSupported(), WCSession.default.activationState == .activated, WCSession.default.isPaired else { return }
        // Kept for when the watch app is next opened, and sent straight over when it is already open.
        try? WCSession.default.updateApplicationContext(state)
        if WCSession.default.isReachable {
            WCSession.default.sendMessage(state, replyHandler: nil, errorHandler: nil)
        }
    }

    func session(_ session: WCSession, activationDidCompleteWith activationState: WCSessionActivationState, error: Error?) {
        // Nothing is running when the app has just opened, whatever the watch was last told.
        if onCommand == nil { send(["on": false]) }
    }
    func sessionDidBecomeInactive(_ session: WCSession) {}
    func sessionDidDeactivate(_ session: WCSession) { session.activate() }

    func session(_ session: WCSession, didReceiveMessage message: [String: Any]) {
        guard let what = message["do"] as? String else { return }
        DispatchQueue.main.async { self.onCommand?(what) }
    }
}

// Speaks the coach's lines. Her music dips while a line is spoken and comes back up after.
final class Coach: NSObject, AVSpeechSynthesizerDelegate {
    private let speaker = AVSpeechSynthesizer()

    override init() {
        super.init()
        speaker.delegate = self
    }

    func say(_ line: AVSpeechUtterance) {
        speaker.stopSpeaking(at: .immediate)
        let audio = AVAudioSession.sharedInstance()
        try? audio.setCategory(.playback, mode: .voicePrompt, options: [.duckOthers, .interruptSpokenAudioAndMixWithOthers])
        try? audio.setActive(true)
        speaker.speak(line)
    }

    func stop() {
        speaker.stopSpeaking(at: .immediate)
        release()
    }

    func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didFinish utterance: AVSpeechUtterance) {
        release()
    }

    private func release() {
        try? AVAudioSession.sharedInstance().setActive(false, options: .notifyOthersOnDeactivation)
    }
}

// What the Home Screen widget shows. Written whenever the app is put away or a workout is finished.
enum WidgetFeed {
    static func write(streak: Int, lastDone: Date?) {
        guard let shared = UserDefaults(suiteName: "group.com.brianward.gymday") else { return }
        shared.set(Kind.week.map { $0.title }, forKey: "widget.titles")
        shared.set(Kind.week.map { $0.symbol }, forKey: "widget.symbols")
        shared.set(streak, forKey: "widget.streak")
        shared.set(lastDone?.timeIntervalSince1970 ?? 0, forKey: "widget.lastDone")
        WidgetCenter.shared.reloadAllTimelines()
    }
}
