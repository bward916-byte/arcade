import Foundation
import CoreLocation
import UserNotifications
import BackgroundTasks

// Lets a notice show while the app is open, not only when it is closed.
final class NoticeShower: NSObject, UNUserNotificationCenterDelegate {
    static let shared = NoticeShower()
    func userNotificationCenter(_ center: UNUserNotificationCenter, willPresent notification: UNNotification,
                                withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void) {
        completionHandler([.banner, .list, .sound])
    }
}

// A notice when a wildfire that is not contained turns up within 25 miles of the phone or of a saved waypoint.
// It is checked whenever the app fetches fires (open, or recording a track), and about hourly in the background
// when iOS allows it; iOS decides how often that is, so a notice can run an hour or more behind.
enum FireWatch {
    static let taskID = "com.brianward.trailapp.firewatch"
    static let miles = 25.0
    static var on: Bool {
        get { UserDefaults.standard.bool(forKey: "fireAlerts") }
        set { UserDefaults.standard.set(newValue, forKey: "fireAlerts") }
    }

    // Called once as the app starts.
    static func start() {
        UNUserNotificationCenter.current().delegate = NoticeShower.shared
        BGTaskScheduler.shared.register(forTaskWithIdentifier: taskID, using: nil) { task in
            schedule()
            let job = Task {
                var ok = false
                if on, let data = await FireFeed.fetch(), let copy = FireFeed.read(data) {
                    check(copy, here: nil, all: false)
                    ok = true
                }
                task.setTaskCompleted(success: ok)
            }
            task.expirationHandler = { job.cancel() }
        }
        schedule()
    }

    static func schedule() {
        guard on else { return }
        let ask = BGAppRefreshTaskRequest(identifier: taskID)
        ask.earliestBeginDate = Date().addingTimeInterval(3600)
        try? BGTaskScheduler.shared.submit(ask)
    }

    // Asks iOS for leave to show notices. False when the person says no.
    static func enable() async -> Bool {
        let ok = (try? await UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound])) ?? false
        on = ok
        if ok { schedule() }
        return ok
    }

    static func remember(_ here: CLLocationCoordinate2D) {
        UserDefaults.standard.set([here.latitude, here.longitude], forKey: "lastHere")
    }

    // Tells about fires not told about before. With `all`, every one in range now, as when alerts are first switched on.
    static func check(_ copy: FireFeed.Copy, here: CLLocationCoordinate2D?, all: Bool) {
        guard on else { return }
        if let here { remember(here) }
        var places: [(name: String, at: CLLocation)] = []
        if let last = UserDefaults.standard.array(forKey: "lastHere") as? [Double], last.count == 2 {
            places.append(("you", CLLocation(latitude: last[0], longitude: last[1])))
        }
        let file = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0].appendingPathComponent("waypoints.json")
        if let data = try? Data(contentsOf: file), let pins = try? JSONDecoder().decode([Waypoint].self, from: data) {
            for pin in pins { places.append((pin.name, CLLocation(latitude: pin.lat, longitude: pin.lon))) }
        }
        let told = all ? [] : Set(UserDefaults.standard.stringArray(forKey: "firesTold") ?? [])
        var now: [String] = []
        var news: [(key: String, title: String, body: String, miles: Double)] = []
        for f in copy.points {
            guard let p = f["properties"] as? [String: Any], p["quiet"] as? Int == 0,
                  let at = (f["geometry"] as? [String: Any])?["coordinates"] as? [Double], at.count > 1 else { continue }
            let name = p["name"] as? String ?? "Wildfire"
            let key = name + String(format: "@%.2f,%.2f", at[1], at[0])
            let fire = CLLocation(latitude: at[1], longitude: at[0])
            guard let near = places.map({ (name: $0.name, miles: $0.at.distance(from: fire) / 1609.344) }).min(by: { $0.miles < $1.miles }), near.miles <= miles else { continue }
            now.append(key)     // only fires in range count as told, so one seen from far away still alerts when it is near
            if told.contains(key) { continue }
            let far = near.miles < 1 ? "Under a mile" : "\(Int(near.miles.rounded())) miles"
            news.append((key, name, far + " from " + (near.name == "you" ? "you" : "your waypoint " + near.name) + ". " + (p["info"] as? String ?? ""), near.miles))
        }
        UserDefaults.standard.set(now, forKey: "firesTold")
        for n in news.sorted(by: { $0.miles < $1.miles }).prefix(3) {
            let note = UNMutableNotificationContent()
            note.title = n.title
            note.body = n.body
            note.sound = .default
            UNUserNotificationCenter.current().add(UNNotificationRequest(identifier: n.key, content: note, trigger: nil))
        }
    }
}
