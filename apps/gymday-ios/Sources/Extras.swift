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
        case .arms, .legs, .upper: return .traditionalStrengthTraining
        case .total: return .functionalStrengthTraining
        case .core: return .coreTraining
        case .cardio: return .highIntensityIntervalTraining
        case .yoga: return .yoga
        case .stretch: return .flexibility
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
        let week: [Kind] = [.yoga, .total, .legs, .cardio, .arms, .upper, .core]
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
