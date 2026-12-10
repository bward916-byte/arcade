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

// Gatherings are not released. With the owner switch on, this row opens the app's own gatherings screens.
struct GatheringsRow: View {
    @AppStorage(OwnerMode.key) private var owner = false
    @State private var open = false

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
                Text("Only you see this row. Sign in as the owner on the next screen to post and to see the list.")
            }
            .sheet(isPresented: $open) {
                GatheringsView()
            }
        }
    }
}
