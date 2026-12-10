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

// The way into gatherings, at the top of the guide. Quartzsite only: the other towns' sites do not have them yet.
struct GatheringsRow: View {
    @State private var open = false

    var body: some View {
        if Region.current.id == "quartzsite" {
            Section {
                Button {
                    open = true
                } label: {
                    HStack(spacing: 12) {
                        Image(systemName: "flame.fill").font(.title2).foregroundColor(.white)
                            .frame(width: 46, height: 46).background(Theme.accent).clipShape(RoundedRectangle(cornerRadius: 12))
                        VStack(alignment: .leading, spacing: 2) {
                            Text("Gatherings").font(.headline).foregroundColor(.primary)
                            Text("Bonfires, potlucks and meetups near you. Post your own.").font(.footnote).foregroundColor(.secondary)
                        }
                        Spacer(minLength: 0)
                        Image(systemName: "chevron.right").font(.footnote.weight(.semibold)).foregroundColor(.secondary)
                    }
                    .padding(.vertical, 2)
                }
            }
            .fullScreenCover(isPresented: $open) {
                GatheringsView()
            }
        }
    }
}
