import ActivityKit
import Foundation

// What the lock screen shows while a track records. Used by the app and by the lock screen extension.
@available(iOS 16.1, *)
struct TrailActivity: ActivityAttributes {
    struct ContentState: Codable, Hashable {
        var miles: Double
        var started: Date       // moved forward by any time spent paused, so "now minus started" is the recorded time
        var paused: Bool
        var clock: String       // the time to show while paused, when the clock stands still
    }
    var name: String
}
