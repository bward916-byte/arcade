import SwiftUI
import MessageUI
import UniformTypeIdentifiers

// The strip along the bottom: record, pause, mark a spot, stop, with the numbers while it runs.
struct RecordBar: View {
    @ObservedObject var tracker: Tracker
    let mark: () -> Void
    let finished: (Track?) -> Void

    var body: some View {
        VStack(spacing: 10) {
            if tracker.recording {
                HStack(spacing: 6) {
                    Tile(value: String(format: "%.2f", tracker.miles), label: "miles")
                    Tile(value: tracker.clock, label: tracker.paused ? "paused" : "time")
                    Tile(value: String(format: "%.0f", tracker.mph), label: "mph")
                    Tile(value: String(format: "%.0f", tracker.maxMph), label: "top mph")
                    Tile(value: String(format: "%.0f", tracker.climb * 3.28084), label: "climb ft")
                }
                HStack(spacing: 8) {
                    Button {
                        if tracker.paused { tracker.resume() } else { tracker.pause() }
                    } label: {
                        Label(tracker.paused ? "Resume" : "Pause", systemImage: tracker.paused ? "play.fill" : "pause.fill")
                            .font(.subheadline.weight(.semibold)).frame(maxWidth: .infinity).padding(.vertical, 6)
                    }
                    .buttonStyle(.bordered)
                    Button(action: mark) {
                        Label("Mark", systemImage: "mappin.and.ellipse")
                            .font(.subheadline.weight(.semibold)).frame(maxWidth: .infinity).padding(.vertical, 6)
                    }
                    .buttonStyle(.bordered)
                    Button { finished(tracker.stop()) } label: {
                        Label("Stop", systemImage: "stop.fill")
                            .font(.subheadline.weight(.semibold)).frame(maxWidth: .infinity).padding(.vertical, 6)
                    }
                    .buttonStyle(.borderedProminent).tint(.red)
                }
                if !tracker.elevationText.isEmpty {
                    Text(tracker.elevationText).font(.caption).foregroundStyle(.secondary).monospacedDigit()
                }
            } else {
                HStack {
                    Text(tracker.note.isEmpty ? "Ready to record a track" : tracker.note).font(.footnote).foregroundStyle(.secondary)
                    Spacer()
                    Button { tracker.start() } label: {
                        Label("Record", systemImage: "record.circle").font(.headline).padding(.horizontal, 18).padding(.vertical, 10)
                    }
                    .buttonStyle(.borderedProminent).tint(.green)
                }
            }
        }
        .padding(12)
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 16))
    }
}

// One number in its own rounded tile.
struct Tile: View {
    let value: String
    let label: String
    var body: some View {
        VStack(spacing: 1) {
            Text(value).font(.headline).monospacedDigit().lineLimit(1).minimumScaleFactor(0.6)
            Text(label).font(.caption2).foregroundStyle(.secondary).lineLimit(1)
        }
        .frame(maxWidth: .infinity).padding(.vertical, 7)
        .background(Color(.secondarySystemBackground), in: RoundedRectangle(cornerRadius: 10))
    }
}

// Mark a spot while recording: a name, and a photo if you want one.
struct MarkSheet: View {
    let save: (String, UIImage?) -> Void
    @Environment(\.dismiss) private var dismiss
    @State private var name = ""
    @State private var photo: UIImage?
    @State private var camera = false

    var body: some View {
        NavigationStack {
            Form {
                TextField("Name (gate, camp, turn…)", text: $name)
                Section {
                    if let photo { Image(uiImage: photo).resizable().scaledToFit().frame(maxHeight: 220) }
                    Button(photo == nil ? "Add a photo" : "Take another photo") { camera = true }
                }
            }
            .navigationTitle("Mark this spot")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) { Button("Save") { save(name, photo); dismiss() } }
            }
            .sheet(isPresented: $camera) { CameraPicker { photo = $0 }.ignoresSafeArea() }
        }
    }
}

// The camera, or the photo library where there is no camera.
struct CameraPicker: UIViewControllerRepresentable {
    let picked: (UIImage) -> Void
    @Environment(\.dismiss) private var dismiss

    func makeUIViewController(context: Context) -> UIImagePickerController {
        let picker = UIImagePickerController()
        picker.sourceType = UIImagePickerController.isSourceTypeAvailable(.camera) ? .camera : .photoLibrary
        picker.delegate = context.coordinator
        return picker
    }
    func updateUIViewController(_ controller: UIImagePickerController, context: Context) {}
    func makeCoordinator() -> Coordinator { Coordinator(self) }

    final class Coordinator: NSObject, UIImagePickerControllerDelegate, UINavigationControllerDelegate {
        let parent: CameraPicker
        init(_ parent: CameraPicker) { self.parent = parent }
        func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey: Any]) {
            if let image = info[.originalImage] as? UIImage { parent.picked(image) }
            parent.dismiss()
        }
        func imagePickerControllerDidCancel(_ picker: UIImagePickerController) { parent.dismiss() }
    }
}

// An email with files attached, opened in Apple Mail's own screen. Nothing is sent until you tap Send there.
struct MailJob: Identifiable {
    let id = UUID()
    let to: String
    let subject: String
    let file: URL
}

struct MailSheet: UIViewControllerRepresentable {
    let job: MailJob
    @Environment(\.dismiss) private var dismiss

    func makeUIViewController(context: Context) -> MFMailComposeViewController {
        let mail = MFMailComposeViewController()
        mail.mailComposeDelegate = context.coordinator
        if !job.to.isEmpty { mail.setToRecipients([job.to]) }
        mail.setSubject(job.subject)
        mail.setMessageBody("Tracks from the Trail app. To bring them back, open the attached file on your iPhone and choose Trail.", isHTML: false)
        if let data = try? Data(contentsOf: job.file) {
            mail.addAttachmentData(data, mimeType: "application/gpx+xml", fileName: job.file.lastPathComponent)
        }
        return mail
    }
    func updateUIViewController(_ controller: MFMailComposeViewController, context: Context) {}
    func makeCoordinator() -> Coordinator { Coordinator(self) }

    final class Coordinator: NSObject, MFMailComposeViewControllerDelegate {
        let parent: MailSheet
        init(_ parent: MailSheet) { self.parent = parent }
        func mailComposeController(_ controller: MFMailComposeViewController, didFinishWith result: MFMailComposeResult, error: Error?) { parent.dismiss() }
    }
}

struct SavedSheet: View {
    @ObservedObject var store: Store
    let carryOn: (Track) -> Void
    let show: (Track) -> Void
    let goTo: (Waypoint) -> Void
    @AppStorage("backupEmail") private var savedEmail = ""
    @AppStorage("backupAtStop") private var backupAtStop = false
    @State private var asking = false
    @State private var typed = ""
    @State private var mail: MailJob?
    @State private var shareFile: URL?
    @State private var importing = false
    @State private var importNote = ""

    var body: some View {
        NavigationStack {
            List {
                Section("Tracks") {
                    if store.tracks.isEmpty { Text("No tracks yet. Tap Record on the map.").foregroundStyle(.secondary) }
                    ForEach(store.tracks) { track in
                        NavigationLink {
                            TrackDetail(store: store, id: track.id, carryOn: carryOn, show: show)
                        } label: {
                            VStack(alignment: .leading, spacing: 2) {
                                Text(track.name)
                                Text(String(format: "%.2f mi  ·  %@  ·  %@", track.miles, track.time, track.started.formatted(date: .abbreviated, time: .shortened)))
                                    .font(.footnote).foregroundStyle(.secondary)
                            }
                        }
                    }
                    .onDelete { store.removeTracks(at: $0) }
                }
                Section {
                    Button { backUp() } label: { Label("Back up all tracks by email", systemImage: "envelope.badge") }
                        .disabled(store.tracks.isEmpty && store.waypoints.isEmpty)
                    if let shareFile {
                        ShareLink(item: shareFile) { Label("Share the backup file", systemImage: "square.and.arrow.up") }
                    }
                    Button { importing = true } label: { Label("Load tracks from a GPX file", systemImage: "square.and.arrow.down") }
                    Toggle("Email a backup each time I stop", isOn: $backupAtStop)
                    if !savedEmail.isEmpty {
                        Button("Backups go to \(savedEmail) (change)") { typed = savedEmail; asking = true }.font(.footnote)
                    }
                } header: {
                    Text("Backup")
                } footer: {
                    Text(importNote.isEmpty ? "Tracks stay on this phone. A backup is one GPX file with every track and waypoint; open it on an iPhone and choose Trail to bring them back. onX, Gaia GPS and Google Earth open it too." : importNote)
                }
                Section("Waypoints") {
                    if store.waypoints.isEmpty { Text("Press and hold on the map to drop a waypoint.").foregroundStyle(.secondary) }
                    ForEach(store.waypoints) { pin in
                        Button { goTo(pin) } label: {
                            VStack(alignment: .leading, spacing: 2) {
                                Text(pin.name).foregroundStyle(.primary)
                                Text(String(format: "%.5f, %.5f", pin.lat, pin.lon)).font(.footnote).foregroundStyle(.secondary)
                            }
                        }
                    }
                    .onDelete { store.removeWaypoints(at: $0) }
                }
            }
            .navigationTitle("Saved")
            .navigationBarTitleDisplayMode(.inline)
            .fileImporter(isPresented: $importing, allowedContentTypes: [UTType(filenameExtension: "gpx") ?? .xml, .xml]) { result in
                guard case .success(let url) = result else { return }
                let (t, w) = store.importGPX(url)
                importNote = t + w == 0 ? "Nothing new in that file: no tracks, or they are already here." : "Loaded \(t) track\(t == 1 ? "" : "s") and \(w) waypoint\(w == 1 ? "" : "s")."
            }
            .alert("Where should backups go?", isPresented: $asking) {
                TextField("Email address", text: $typed).keyboardType(.emailAddress).textInputAutocapitalization(.never)
                Button("Save") {
                    savedEmail = typed.trimmingCharacters(in: .whitespaces)
                    if shareFile != nil, MFMailComposeViewController.canSendMail(), let file = shareFile { mail = job(file) }
                }
                Button("Cancel", role: .cancel) {}
            } message: {
                Text("Usually your own address. It is remembered for next time.")
            }
            .sheet(item: $mail) { MailSheet(job: $0).ignoresSafeArea() }
        }
    }

    private func job(_ file: URL) -> MailJob {
        let n = store.tracks.count
        return MailJob(to: savedEmail, subject: "Trail tracks backup (\(n) track\(n == 1 ? "" : "s"))", file: file)
    }

    // One tap: every track goes into one file and Mail opens with it attached. Without Apple Mail, the file is offered to share instead.
    private func backUp() {
        guard let file = store.backupFile() else { return }
        shareFile = file
        guard MFMailComposeViewController.canSendMail() else {
            importNote = "Apple Mail is not set up on this phone. Use \"Share the backup file\" to send it another way."
            return
        }
        if savedEmail.isEmpty { typed = ""; asking = true } else { mail = job(file) }
    }
}

// One saved track: its numbers, its marks and photos, and what you can do with it.
struct TrackDetail: View {
    @ObservedObject var store: Store
    let id: UUID
    let carryOn: (Track) -> Void
    let show: (Track) -> Void
    @Environment(\.dismiss) private var dismiss
    @AppStorage("backupEmail") private var savedEmail = ""
    @State private var renaming = false
    @State private var newName = ""
    @State private var deleting = false
    @State private var mail: MailJob?
    @State private var viewing: Waypoint?

    var body: some View {
        if let track = store.tracks.first(where: { $0.id == id }) {
            List {
                Section {
                    HStack(spacing: 6) {
                        Tile(value: String(format: "%.2f", track.miles), label: "miles")
                        Tile(value: track.time, label: "time")
                        Tile(value: String(format: "%.0f", average(track)), label: "avg mph")
                    }
                    HStack(spacing: 6) {
                        Tile(value: track.maxMph.map { String(format: "%.0f", $0) } ?? "–", label: "top mph")
                        Tile(value: track.climb.map { String(format: "%.0f", $0 * 3.28084) } ?? "–", label: "climb ft")
                        Tile(value: "\(track.points.count)", label: "points")
                    }
                }
                .listRowSeparator(.hidden)
                Section {
                    Button { show(track) } label: { Label("Show on the map", systemImage: "map") }
                    Button { carryOn(track) } label: { Label("Continue recording this track", systemImage: "record.circle") }
                    if let file = store.gpxFile(for: track) {
                        ShareLink(item: file) { Label("Share as GPX", systemImage: "square.and.arrow.up") }
                        if MFMailComposeViewController.canSendMail() {
                            Button { mail = MailJob(to: savedEmail, subject: "Track: " + track.name, file: file) } label: { Label("Email this track", systemImage: "envelope") }
                        }
                    }
                    Button { newName = track.name; renaming = true } label: { Label("Rename", systemImage: "pencil") }
                    Button(role: .destructive) { deleting = true } label: { Label("Delete", systemImage: "trash") }
                }
                if let marks = track.marks, !marks.isEmpty {
                    Section("Marked spots") {
                        ForEach(marks) { m in
                            Button { viewing = m } label: {
                                HStack(spacing: 12) {
                                    if let image = Photos.image(m.photo) {
                                        Image(uiImage: image).resizable().scaledToFill().frame(width: 48, height: 48).clipShape(RoundedRectangle(cornerRadius: 8))
                                    } else {
                                        Image(systemName: "mappin.circle.fill").font(.title2).foregroundStyle(.orange).frame(width: 48)
                                    }
                                    VStack(alignment: .leading, spacing: 2) {
                                        Text(m.name).foregroundStyle(.primary)
                                        Text((m.t?.formatted(date: .omitted, time: .shortened) ?? "") + String(format: "  %.5f, %.5f", m.lat, m.lon))
                                            .font(.footnote).foregroundStyle(.secondary)
                                    }
                                }
                            }
                        }
                    }
                }
            }
            .navigationTitle(track.name)
            .navigationBarTitleDisplayMode(.inline)
            .alert("Rename track", isPresented: $renaming) {
                TextField("Name", text: $newName)
                Button("Save") { store.rename(track, to: newName) }
                Button("Cancel", role: .cancel) {}
            }
            .confirmationDialog("Delete this track?", isPresented: $deleting, titleVisibility: .visible) {
                Button("Delete", role: .destructive) { store.delete(track); dismiss() }
            }
            .sheet(item: $mail) { MailSheet(job: $0).ignoresSafeArea() }
            .sheet(item: $viewing) { m in
                NavigationStack {
                    VStack(spacing: 12) {
                        if let image = Photos.image(m.photo) { Image(uiImage: image).resizable().scaledToFit() }
                        Text(String(format: "%.5f, %.5f", m.lat, m.lon)).font(.footnote).foregroundStyle(.secondary)
                        Spacer()
                    }
                    .padding()
                    .navigationTitle(m.name)
                    .navigationBarTitleDisplayMode(.inline)
                    .toolbar { ToolbarItem(placement: .confirmationAction) { Button("Done") { viewing = nil } } }
                }
            }
        } else {
            Text("This track was deleted.").foregroundStyle(.secondary)
        }
    }

    private func average(_ t: Track) -> Double {
        var s = t.seconds ?? 0
        if t.seconds == nil, let a = t.points.first?.t, let b = t.points.last?.t { s = b.timeIntervalSince(a) }
        return s > 0 ? t.miles / (s / 3600) : 0
    }
}
