import SwiftUI
import SafariServices

// Features still being tried out. They show only after the hidden switch on the About screen is turned on.
enum OwnerMode {
    static let key = "ownerMode"
}

// A web page inside the app, with Safari's own controls.
struct SafariView: UIViewControllerRepresentable {
    let url: URL
    func makeUIViewController(context: Context) -> SFSafariViewController { SFSafariViewController(url: url) }
    func updateUIViewController(_ controller: SFSafariViewController, context: Context) {}
}

// The guide's way to the Events tab.
enum GatherAsk {
    static let note = Notification.Name("gatherAsk")       // a tile or button on the guide asks for the Events tab
}
