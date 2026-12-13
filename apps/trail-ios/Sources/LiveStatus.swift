import ActivityKit
import Foundation

// Puts the recording on the lock screen: miles and time, kept current while the track records.
enum LiveStatus {
    private static var box: Any?
    private static var sent = Date.distantPast
    private static var sentMiles = -1.0

    static func begin(started: Date, miles: Double) {
        guard #available(iOS 16.2, *) else { return }
        clear()
        guard ActivityAuthorizationInfo().areActivitiesEnabled else { return }
        let state = TrailActivity.ContentState(miles: miles, started: started, paused: false, clock: "")
        box = try? Activity<TrailActivity>.request(attributes: TrailActivity(name: "Field Guide"), content: ActivityContent(state: state, staleDate: nil), pushType: nil)
        sent = Date()
        sentMiles = miles
    }

    // Called often; the lock screen is only told when the miles have changed and a few seconds have passed, or when asked to.
    static func update(started: Date, miles: Double, paused: Bool, clock: String, now: Bool = false) {
        guard #available(iOS 16.2, *), let live = box as? Activity<TrailActivity> else { return }
        if !now, Date().timeIntervalSince(sent) < 5 || abs(miles - sentMiles) < 0.01 { return }
        sent = Date()
        sentMiles = miles
        let state = TrailActivity.ContentState(miles: miles, started: started, paused: paused, clock: clock)
        Task { await live.update(ActivityContent(state: state, staleDate: nil)) }
    }

    // Takes the status off the lock screen, including one left behind if the app was closed while recording.
    static func clear() {
        guard #available(iOS 16.2, *) else { return }
        box = nil
        for old in Activity<TrailActivity>.activities {
            Task { await old.end(nil, dismissalPolicy: .immediate) }
        }
    }
}
