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

// Gatherings are not released. For now the owner opens the website's version here to try it on a phone.
struct GatheringsRow: View {
    @AppStorage(OwnerMode.key) private var owner = false
    @State private var open = false

    private var link: URL { URL(string: Site.base.absoluteString + "/#me") ?? Site.base }

    var body: some View {
        if owner && Region.current.id == "quartzsite" {
            Section {
                Button {
                    open = true
                } label: {
                    Label("Gatherings (not released)", systemImage: "flame")
                        .font(.subheadline.weight(.semibold))
                }
            } footer: {
                Text("Opens the website inside the app. Sign in as the owner, then tap Open gatherings on the Admin page.")
            }
            .sheet(isPresented: $open) {
                SafariView(url: link).ignoresSafeArea()
            }
        }
    }
}
