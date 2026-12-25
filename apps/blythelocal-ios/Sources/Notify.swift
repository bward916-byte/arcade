import SwiftUI
import UIKit
import UserNotifications

// Notifications on this phone: messages and replies, and official city alerts. Nothing is asked until the person taps Turn on notifications.
@MainActor
final class Notify: ObservableObject {
    static let shared = Notify()
    @Published private(set) var on = UserDefaults.standard.bool(forKey: "pushOn")
    @Published private(set) var denied = false     // turned off for this app in the phone's own settings
    @Published private(set) var busy = false
    @Published private(set) var note = ""
    @Published var msgs = UserDefaults.standard.object(forKey: "pushMsgs") as? Bool ?? true
    @Published var city = UserDefaults.standard.object(forKey: "pushCity") as? Bool ?? true
    @Published var opened = ""                     // where a tapped notification leads, until the app has gone there
    private var token = UserDefaults.standard.string(forKey: "pushToken") ?? ""

    // Each time the app opens: Apple may have given the phone a new address, and the person may have changed the phone's settings.
    func check() async {
        let now = await UNUserNotificationCenter.current().notificationSettings().authorizationStatus
        denied = now == .denied
        if on && now == .authorized && !Keychain.read("memberKey").isEmpty { UIApplication.shared.registerForRemoteNotifications() }
    }

    func turnOn() {
        busy = true; note = ""
        Task {
            let yes = (try? await UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound])) ?? false
            if yes { keepOn(true); UIApplication.shared.registerForRemoteNotifications() } else { denied = true }
            busy = false
        }
    }

    private func keepOn(_ v: Bool) { on = v; UserDefaults.standard.set(v, forKey: "pushOn") }

    func got(_ address: Data) {
        token = address.map { String(format: "%02x", $0) }.joined()
        UserDefaults.standard.set(token, forKey: "pushToken")
        Task { await send() }
    }

    func failed(_ why: String) { note = why }

    func choose() {
        UserDefaults.standard.set(msgs, forKey: "pushMsgs")
        UserDefaults.standard.set(city, forKey: "pushCity")
        Task { await send() }
    }

    // Tells the site this phone's address and what it wants to hear about.
    func send(test: Bool = false) async {
        let key = Keychain.read("memberKey")
        if key.isEmpty || !on { return }
        if token.isEmpty { UIApplication.shared.registerForRemoteNotifications(); return }
        do {
            let got = try await Site.post("/api/me/phone", ["key": key, "token": token, "msgs": msgs, "city": city, "lang": Spanish.on ? "es" : "en", "test": test])
            note = got["note"] as? String ?? ""
        } catch { note = error.localizedDescription }
    }

    // Signing out: the site forgets this phone.
    func forget() {
        if on && !token.isEmpty { let t = token; Task { _ = try? await Site.post("/api/me/phone", ["token": t, "off": true]) } }
        keepOn(false); note = ""
    }
}

// The phone hands notifications to this object, which SwiftUI has no way to receive by itself.
final class PhoneEvents: NSObject, UIApplicationDelegate, UNUserNotificationCenterDelegate {
    func application(_ application: UIApplication, didFinishLaunchingWithOptions options: [UIApplication.LaunchOptionsKey: Any]? = nil) -> Bool {
        UNUserNotificationCenter.current().delegate = self
        return true
    }

    func application(_ application: UIApplication, didRegisterForRemoteNotificationsWithDeviceToken address: Data) {
        Task { @MainActor in Notify.shared.got(address) }
    }

    func application(_ application: UIApplication, didFailToRegisterForRemoteNotificationsWithError error: Error) {
        let why = error.localizedDescription
        Task { @MainActor in Notify.shared.failed(why) }
    }

    // Shown even while the app is open. The site sends nothing about a chat that is on the screen.
    func userNotificationCenter(_ center: UNUserNotificationCenter, willPresent notification: UNNotification, withCompletionHandler done: @escaping (UNNotificationPresentationOptions) -> Void) {
        done([.banner, .list, .sound])
    }

    func userNotificationCenter(_ center: UNUserNotificationCenter, didReceive response: UNNotificationResponse, withCompletionHandler done: @escaping () -> Void) {
        let go = response.notification.request.content.userInfo["go"] as? String ?? "feed"
        Task { @MainActor in Notify.shared.opened = go }
        done()
    }
}

// At the top of the messages, until notifications are on or the person taps Not now.
struct PhoneOffer: View {
    @ObservedObject private var phone = Notify.shared
    @AppStorage("pushOfferOff") private var off = false

    var body: some View {
        if !off && !phone.on && !phone.denied {
            Card {
                HStack(spacing: 10) {
                    Chip(symbol: "bell.badge.fill", color: Look.green)
                    Text("Know right away when someone writes to you").font(.headline).foregroundColor(Look.ink)
                }
                HStack(spacing: 10) {
                    Button("Turn on notifications") { phone.turnOn() }.buttonStyle(MainButton()).disabled(phone.busy)
                    Button("Not now") { Haptic.tap(); off = true }.buttonStyle(SoftButton())
                }
            }
            .task { await phone.check() }
        }
    }
}

// The choices, on the account screen.
struct PhoneCard: View {
    let owner: Bool
    @ObservedObject private var phone = Notify.shared

    var body: some View {
        Card {
            HStack(spacing: 10) {
                Chip(symbol: "bell.badge.fill", color: Look.green)
                Text("Notify this phone about").font(.headline).foregroundColor(Look.ink)
            }
            if phone.denied {
                Text("Notifications are off for Blythe Local in your phone's settings.").font(.footnote).foregroundColor(Look.soft)
                Button("Open Settings") { if let url = URL(string: UIApplication.openSettingsURLString) { UIApplication.shared.open(url) } }.buttonStyle(SoftButton())
            } else if phone.on {
                AlertSwitch(title: "Messages and replies to my posts", words: "Says who wrote. The words of a private message stay in the app.", on: $phone.msgs) { _ in phone.choose() }
                AlertSwitch(title: "Official city alerts", words: "Only alerts the City of Blythe sends out itself.", on: $phone.city) { _ in phone.choose() }
                if owner { Button("Send a test") { Task { await phone.send(test: true) } }.buttonStyle(SoftButton()) }
            } else {
                Text("Know right away when someone writes or replies to you, or when the city sends out an alert.").font(.footnote).foregroundColor(Look.soft)
                Button("Turn on notifications") { phone.turnOn() }.buttonStyle(MainButton()).disabled(phone.busy)
            }
            if !phone.note.isEmpty { Text(verbatim: Spanish.say(phone.note)).font(.footnote).foregroundColor(Look.soft) }
        }
        .task { await phone.check() }
    }
}
