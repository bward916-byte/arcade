import SwiftUI
import MessageUI
import CoreLocation
import UniformTypeIdentifiers

// The strip along the bottom: record, pause, mark a spot, stop, with the numbers while it runs.
struct RecordBar: View {
    @ObservedObject var tracker: Tracker
    let mark: () -> Void
    var lock: () -> Void = {}
    var followBack: () -> Void = {}
    let finished: (Track?) -> Void
    @State private var confirming = false

    var body: some View {
        Group {
            if tracker.recording {
                VStack(spacing: 12) {
                    HStack(alignment: .firstTextBaseline) {
                        HStack(spacing: 6) {
                            Circle().fill(tracker.paused ? Color.orange : Theme.record).frame(width: 9, height: 9)
                            Text(tracker.paused ? "PAUSED" : "RECORDING").font(.caption.weight(.heavy)).tracking(1)
                                .foregroundStyle(tracker.paused ? Color.orange : Theme.record)
                        }
                        Spacer()
                        Button(action: lock) { Image(systemName: "lock.fill").font(.subheadline.weight(.bold)).frame(width: 34, height: 30) }
                            .buttonStyle(Filled(color: Theme.night))
                            .accessibilityLabel("Lock the screen")
                        Text(tracker.clock).font(.system(size: 28, weight: .bold, design: .rounded)).monospacedDigit()
                    }
                    HStack(spacing: 6) {
                        Tile(value: String(format: "%.2f", tracker.miles), label: "miles")
                        Tile(value: String(format: "%.0f", tracker.mph), label: "mph")
                        Tile(value: String(format: "%.0f", tracker.maxMph), label: "top mph")
                        Tile(value: String(format: "%.0f", tracker.climb * 3.28084), label: "climb ft")
                    }
                    HStack(spacing: 14) {
                        BarButton(title: tracker.paused ? "Resume" : "Pause", symbol: tracker.paused ? "play.fill" : "pause.fill") {
                            if tracker.paused { tracker.resume() } else { tracker.pause() }
                        }
                        RecordButton(recording: true) { confirming = true }
                        BarButton(title: "Mark", symbol: "mappin.and.ellipse", action: mark)
                    }
                    HStack(spacing: 10) {
                        if let back = tracker.backToStart {
                            BackToStart(miles: back.miles, bearing: back.bearing, heading: tracker.heading)
                            Button { followBack() } label: { Label("Lead me back", systemImage: "arrow.uturn.backward") }
                                .buttonStyle(Filled(color: Theme.sage))
                        }
                        Spacer(minLength: 0)
                        if !tracker.elevationText.isEmpty {
                            Label(tracker.elevationText, systemImage: "mountain.2.fill").font(.caption).foregroundStyle(.secondary).monospacedDigit()
                        }
                    }
                    HStack {
                        DaylightLine(place: tracker.points.last?.coordinate)
                        Spacer(minLength: 0)
                    }
                }
            } else {
                HStack(spacing: 12) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Field Guide").font(.system(size: 22, weight: .heavy, design: .rounded))
                        Text(tracker.note.isEmpty ? "Tap the red button to record your route" : tracker.note)
                            .font(.footnote).foregroundStyle(.secondary).lineLimit(2)
                    }
                    Spacer()
                    RecordButton(recording: false) { tracker.start() }
                }
            }
        }
        .padding(14)
        .glass(corner: 24)
        // One stray tap must not end a day's track.
        .confirmationDialog("Finish this track?", isPresented: $confirming, titleVisibility: .visible) {
            Button("Finish and save") { finished(tracker.stop()) }
            Button("Keep recording", role: .cancel) {}
        }
    }
}

// Which way and how far it is back to where the track began. The arrow turns with the phone when the compass is working;
// without it the arrow is drawn as on a map, north up.
struct BackToStart: View {
    let miles: Double
    let bearing: Double
    let heading: Double?
    var title = "Back to start"

    var body: some View {
        let compass = ["N", "NE", "E", "SE", "S", "SW", "W", "NW"][Int((bearing + 22.5) / 45) % 8]
        let far = miles < 0.19 ? String(format: "%.0f ft", miles * 5280) : String(format: "%.1f mi", miles)
        HStack(spacing: 8) {
            Image(systemName: "location.north.fill").font(.system(size: 15, weight: .bold))
                .foregroundStyle(.white)
                .rotationEffect(.degrees(bearing - (heading ?? 0)))
                .frame(width: 30, height: 30)
                .background(Color(red: 0.13, green: 0.65, blue: 0.25), in: Circle())
                .animation(.easeOut(duration: 0.25), value: heading)
            VStack(alignment: .leading, spacing: 0) {
                Text(title).font(.caption2).foregroundStyle(.secondary)
                Text(far + " " + compass).font(.subheadline.weight(.bold)).monospacedDigit()
            }
        }
    }
}

// A labeled round button beside the record button.
struct BarButton: View {
    let title: String
    let symbol: String
    let action: () -> Void
    var body: some View {
        Button {
            UIImpactFeedbackGenerator(style: .light).impactOccurred()
            action()
        } label: {
            VStack(spacing: 4) {
                Image(systemName: symbol).font(.system(size: 18, weight: .semibold))
                    .frame(width: 50, height: 50)
                    .background(.thinMaterial, in: Circle())
                    .overlay(Circle().strokeBorder(Color.primary.opacity(0.08)))
                Text(title).font(.caption2.weight(.semibold)).foregroundStyle(.secondary)
            }
            .frame(maxWidth: .infinity)
        }
        .buttonStyle(PressStyle())
        .foregroundStyle(.primary)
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
        .frame(maxWidth: .infinity).padding(.vertical, 8)
        .background(Color.primary.opacity(0.06), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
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
                Section("Name (gate, camp, turn…)") { TextField("", text: $name) }
                Section {
                    if let photo { Image(uiImage: photo).resizable().scaledToFit().frame(maxHeight: 220) }
                    Button { camera = true } label: { Label(photo == nil ? "Add a photo" : "Take another photo", systemImage: "camera.fill") }
                        .buttonStyle(Filled(color: Theme.sage, wide: true))
                }
            }
            .navigationTitle("Mark this spot")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() }.buttonStyle(Filled(color: Theme.night)) }
                ToolbarItem(placement: .confirmationAction) { Button("Save") { save(name, photo); dismiss() }.buttonStyle(Filled()) }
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
        mail.setMessageBody("Tracks from the Off-Road Field Guide app. To bring them back, open the attached file on your iPhone and choose Field Guide.", isHTML: false)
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

// The Trips screen: this year's totals, every saved track by month, backups and waypoints.
struct TripsScreen: View {
    @ObservedObject var store: Store
    @Binding var path: [UUID]
    let carryOn: (Track) -> Void
    let show: (Track) -> Void
    let goTo: (Waypoint) -> Void
    var follow: (Track, Bool) -> Void = { _, _ in }
    @AppStorage("backupEmail") private var savedEmail = ""
    @AppStorage("backupAtStop") private var backupAtStop = false
    @State private var asking = false
    @State private var typed = ""
    @State private var mail: MailJob?
    @State private var shareFile: URL?
    @State private var importing = false
    @State private var importNote = ""
    @ObservedObject private var account = Account.shared

    // Tracks under the month they were recorded in, newest month first.
    private var months: [(String, [Track])] {
        let name = DateFormatter()
        name.dateFormat = "MMMM yyyy"
        var out: [(String, [Track])] = []
        for track in store.tracks.sorted(by: { $0.started > $1.started }) {
            let month = name.string(from: track.started)
            if out.last?.0 == month { out[out.count - 1].1.append(track) } else { out.append((month, [track])) }
        }
        return out
    }

    private func seconds(_ t: Track) -> Double {
        if let s = t.seconds { return s }
        if let a = t.points.first?.t, let b = t.points.last?.t { return b.timeIntervalSince(a) }
        return 0
    }

    var body: some View {
        NavigationStack(path: $path) {
            List {
                Section {
                    let year = Calendar.current.component(.year, from: Date())
                    let mine = store.tracks.filter { Calendar.current.component(.year, from: $0.started) == year }
                    HStack(spacing: 6) {
                        Tile(value: String(format: "%.0f", mine.reduce(0) { $0 + $1.miles }), label: "miles")
                        Tile(value: String(format: "%.0f", mine.reduce(0) { $0 + seconds($1) } / 3600), label: "hours")
                        Tile(value: "\(mine.count)", label: mine.count == 1 ? "trip" : "trips")
                    }
                } header: {
                    Text("This year")
                }
                .listRowSeparator(.hidden)
                if store.tracks.isEmpty {
                    Section {
                        VStack(spacing: 8) {
                            Image(systemName: "point.topleft.down.curvedto.point.bottomright.up")
                                .font(.system(size: 34, weight: .semibold)).foregroundStyle(Theme.rust.gradient)
                            Text("No trips yet").font(.headline)
                            Text("Tap the red button on the map to record your route.").font(.footnote).foregroundStyle(.secondary).multilineTextAlignment(.center)
                        }
                        .frame(maxWidth: .infinity).padding(.vertical, 18)
                    }
                }
                ForEach(months, id: \.0) { month, tracks in
                    Section(month) {
                        ForEach(tracks) { track in
                            NavigationLink(value: track.id) {
                                HStack(spacing: 12) {
                                    RoutePicture(points: track.points, dots: false)
                                        .frame(width: 52, height: 52)
                                    VStack(alignment: .leading, spacing: 3) {
                                        Text(track.name).font(.body.weight(.semibold)).lineLimit(1)
                                        Text(String(format: "%.2f mi  ·  %@", track.miles, track.time)).font(.footnote.weight(.medium)).monospacedDigit()
                                        Text(track.started.formatted(date: .abbreviated, time: .shortened)).font(.caption).foregroundStyle(.secondary)
                                    }
                                }
                                .padding(.vertical, 2)
                            }
                        }
                        .onDelete { rows in for i in rows { store.delete(tracks[i]) } }
                    }
                }
                AccountSection(account: account, store: store)
                Section {
                    Button { backUp() } label: { Label("Back up all tracks by email", systemImage: "envelope.badge") }
                        .disabled(store.tracks.isEmpty && store.waypoints.isEmpty)
                    if let shareFile {
                        ShareLink(item: shareFile) { Label("Share the backup file", systemImage: "square.and.arrow.up") }
                    }
                    Button { importing = true } label: { Label("Load tracks from a GPX file", systemImage: "square.and.arrow.down") }
                    Toggle("Email a backup each time I stop", isOn: $backupAtStop)
                    if !savedEmail.isEmpty {
                        Text("Backups go to \(savedEmail)").font(.footnote).foregroundStyle(.secondary)
                        Button { typed = savedEmail; asking = true } label: { Label("Change the backup address", systemImage: "at") }
                    }
                } header: {
                    Text("Backup")
                } footer: {
                    Text(importNote.isEmpty ? "Tracks stay on this phone. A backup is one GPX file with every track and waypoint; open it on an iPhone and choose Field Guide to bring them back. onX, Gaia GPS and Google Earth open it too." : importNote)
                }
                .buttonStyle(Filled(color: Theme.sage, wide: true))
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
            .navigationTitle("Trips")
            .task { await account.sync(store) }
            .navigationDestination(for: UUID.self) { id in
                TrackDetail(store: store, id: id, carryOn: carryOn, show: show, follow: follow)
            }
            .fileImporter(isPresented: $importing, allowedContentTypes: [UTType(filenameExtension: "gpx") ?? .xml, .xml]) { result in
                guard case .success(let url) = result else { return }
                let (t, w) = store.importGPX(url)
                importNote = t + w == 0 ? "Nothing new in that file: no tracks, or they are already here." : "Loaded \(t) track\(t == 1 ? "" : "s") and \(w) waypoint\(w == 1 ? "" : "s")."
            }
            .alert("Where should backups go?", isPresented: $asking) {
                TextField("", text: $typed).keyboardType(.emailAddress).textInputAutocapitalization(.never)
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
        return MailJob(to: savedEmail, subject: "Field Guide tracks backup (\(n) track\(n == 1 ? "" : "s"))", file: file)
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
    var follow: (Track, Bool) -> Void = { _, _ in }
    @Environment(\.dismiss) private var dismiss
    @AppStorage("backupEmail") private var savedEmail = ""
    @State private var renaming = false
    @State private var newName = ""
    @State private var deleting = false
    @State private var mail: MailJob?
    @State private var viewing: Waypoint?
    @State private var touched: Int?        // the point under the finger on the elevation chart
    @State private var replaying = false
    @State private var photoNote = ""
    @State private var gettingPhotos = false

    var body: some View {
        if let track = store.tracks.first(where: { $0.id == id }) {
            List {
                Section {
                    RoutePicture(points: track.points, dots: true, spot: touched)
                        .frame(height: 170)
                        .listRowInsets(EdgeInsets())
                }
                if ElevationChart.worthShowing(track.points) {
                    Section {
                        ElevationChart(points: track.points, touched: $touched)
                            .frame(height: 150)
                    } header: {
                        Text("Elevation")
                    } footer: {
                        Text("Slide a finger along the chart: the blue dot above shows where on the route that was.")
                    }
                }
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
                if !track.speedBands.isEmpty {
                    Section("Colours on the map and in the replay") {
                        HStack(spacing: 10) {
                            ForEach(0..<speedNames.count, id: \.self) { i in
                                HStack(spacing: 4) {
                                    Circle().fill(Color(speedColors[i])).frame(width: 9, height: 9)
                                    Text(speedNames[i]).font(.caption2.weight(.semibold)).lineLimit(1).minimumScaleFactor(0.7)
                                }
                            }
                        }
                    }
                }
                Section {
                    if track.points.count > 1 {
                        Button { replaying = true } label: { Label("Replay this trip", systemImage: "play.circle.fill") }
                            .buttonStyle(Filled(color: Theme.rust, wide: true))
                    }
                    Button { show(track) } label: { Label("Show on the map", systemImage: "map") }
                    if track.points.count > 1 {
                        Button { follow(track, false) } label: { Label("Follow this route", systemImage: "location.north.line.fill") }
                        Button { follow(track, true) } label: { Label("Follow it back to the start", systemImage: "arrow.uturn.backward") }
                    }
                    if let a = track.points.first?.t, let b = track.points.last?.t, b > a {
                        Button {
                            gettingPhotos = true
                            photoNote = ""
                            Task {
                                let found = await TripPhotos.find(for: track)
                                gettingPhotos = false
                                if let found {
                                    store.add(marks: found, to: track)
                                    photoNote = found.isEmpty ? "No new photos from the time of this trip." : "Added \(found.count) photo\(found.count == 1 ? "" : "s") to this trip."
                                } else {
                                    photoNote = "Field Guide can't see your photos. Allow it in Settings, Privacy, Photos."
                                }
                            }
                        } label: { Label(gettingPhotos ? "Looking for photos…" : "Add photos from this trip", systemImage: "photo.on.rectangle.angled") }
                            .disabled(gettingPhotos)
                        if !photoNote.isEmpty { Text(photoNote).font(.footnote).foregroundStyle(.secondary) }
                    }
                    Button { carryOn(track) } label: { Label("Continue recording this track", systemImage: "record.circle") }
                    if let file = store.gpxFile(for: track) {
                        ShareLink(item: file) { Label("Share as GPX", systemImage: "square.and.arrow.up") }
                        if MFMailComposeViewController.canSendMail() {
                            Button { mail = MailJob(to: savedEmail, subject: "Track: " + track.name, file: file) } label: { Label("Email this track", systemImage: "envelope") }
                        }
                    }
                    Button { newName = track.name; renaming = true } label: { Label("Rename", systemImage: "pencil") }
                    Button(role: .destructive) { deleting = true } label: { Label("Delete", systemImage: "trash") }
                        .buttonStyle(Filled(color: Theme.record, wide: true))
                }
                .buttonStyle(Filled(color: Theme.sage, wide: true))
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
                TextField("", text: $newName)
                Button("Save") { store.rename(track, to: newName) }
                Button("Cancel", role: .cancel) {}
            }
            .confirmationDialog("Delete this track?", isPresented: $deleting, titleVisibility: .visible) {
                Button("Delete", role: .destructive) { store.delete(track); dismiss() }
            }
            .sheet(item: $mail) { MailSheet(job: $0).ignoresSafeArea() }
            .fullScreenCover(isPresented: $replaying) { ReplayView(track: track) }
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
                    .toolbar { ToolbarItem(placement: .confirmationAction) { Button("Done") { viewing = nil }.buttonStyle(Filled()) } }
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

// The shape of a track, drawn small on a sand tile: a list thumbnail, or a header with start and end dots.
struct RoutePicture: View {
    let points: [TrackPoint]
    let dots: Bool
    var spot: Int? = nil        // a point to mark with a blue dot

    var body: some View {
        GeometryReader { geo in
            let shape = fitted(in: geo.size, inset: dots ? 22 : 8)
            ZStack {
                LinearGradient(colors: [Theme.sand, Color(red: 0.90, green: 0.84, blue: 0.72)], startPoint: .topLeading, endPoint: .bottomTrailing)
                // A faint grid, like a topo map's section lines.
                Path { p in
                    let step: CGFloat = dots ? 28 : 13
                    var x: CGFloat = 0
                    while x < geo.size.width { p.move(to: CGPoint(x: x, y: 0)); p.addLine(to: CGPoint(x: x, y: geo.size.height)); x += step }
                    var y: CGFloat = 0
                    while y < geo.size.height { p.move(to: CGPoint(x: 0, y: y)); p.addLine(to: CGPoint(x: geo.size.width, y: y)); y += step }
                }
                .stroke(Color.brown.opacity(0.08), lineWidth: 1)
                Path { p in p.addLines(shape) }
                    .stroke(Color.white.opacity(0.9), style: StrokeStyle(lineWidth: dots ? 7 : 4, lineCap: .round, lineJoin: .round))
                Path { p in p.addLines(shape) }
                    .stroke(Color.black.opacity(0.85), style: StrokeStyle(lineWidth: dots ? 3 : 2, lineCap: .round, lineJoin: .round, dash: [0.1, dots ? 6 : 4]))
                if dots, let first = shape.first, let last = shape.last {
                    Circle().fill(Color(red: 0.13, green: 0.65, blue: 0.25)).frame(width: 14, height: 14)
                        .overlay(Circle().stroke(.white, lineWidth: 3)).position(first)
                    Circle().fill(Theme.record).frame(width: 14, height: 14)
                        .overlay(Circle().stroke(.white, lineWidth: 3)).position(last)
                }
                if let spot, points.indices.contains(spot), let at = fitted(in: geo.size, inset: 22, only: points[spot]).first {
                    Circle().fill(Color.blue).frame(width: 16, height: 16)
                        .overlay(Circle().stroke(.white, lineWidth: 3)).shadow(radius: 2).position(at)
                }
            }
        }
        .clipShape(RoundedRectangle(cornerRadius: dots ? 0 : 12, style: .continuous))
    }

    // Lat/lon squeezed into the box, keeping the track's real proportions.
    private func fitted(in size: CGSize, inset: CGFloat, only: TrackPoint? = nil) -> [CGPoint] {
        let step = max(1, points.count / 400)
        let pts = stride(from: 0, to: points.count, by: step).map { points[$0] }
        guard let minLat = pts.map(\.lat).min(), let maxLat = pts.map(\.lat).max(),
              let minLon = pts.map(\.lon).min(), let maxLon = pts.map(\.lon).max() else { return [] }
        let squash = cos(((minLat + maxLat) / 2) * .pi / 180)
        let w = max((maxLon - minLon) * squash, 1e-9), h = max(maxLat - minLat, 1e-9)
        let scale = min((size.width - inset * 2) / w, (size.height - inset * 2) / h)
        let ox = (size.width - w * scale) / 2, oy = (size.height - h * scale) / 2
        return (only.map { [$0] } ?? pts).map { CGPoint(x: ox + ($0.lon - minLon) * squash * scale, y: oy + (maxLat - $0.lat) * scale) }
    }
}

// Height along a track: miles across, feet up. A finger on it picks a point, which the route picture marks.
struct ElevationChart: View {
    let points: [TrackPoint]
    @Binding var touched: Int?

    // A track with no heights (some imported files) or a dead-flat one has nothing to draw.
    static func worthShowing(_ points: [TrackPoint]) -> Bool {
        guard points.count > 2, let low = points.map(\.ele).min(), let high = points.map(\.ele).max() else { return false }
        return high - low > 3
    }

    // Up to 300 samples: each one's place in the track, miles from the start, and feet.
    private var samples: [(index: Int, miles: Double, feet: Double)] {
        guard points.count > 1 else { return [] }
        var miles = [0.0]
        for i in 1..<points.count {
            let a = CLLocation(latitude: points[i - 1].lat, longitude: points[i - 1].lon), b = CLLocation(latitude: points[i].lat, longitude: points[i].lon)
            miles.append(miles[i - 1] + b.distance(from: a) / 1609.344)
        }
        let step = max(1, points.count / 300)
        var picks = Array(stride(from: 0, to: points.count, by: step))
        if picks.last != points.count - 1 { picks.append(points.count - 1) }
        return picks.map { (index: $0, miles: miles[$0], feet: points[$0].ele * 3.28084) }
    }

    var body: some View {
        let data = samples
        let total = max(data.last?.miles ?? 0, 0.0001)
        let low = data.map(\.feet).min() ?? 0, high = max(data.map(\.feet).max() ?? 1, low + 1)
        let picked = touched.flatMap { t in data.min(by: { abs($0.index - t) < abs($1.index - t) }) }
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                if let picked {
                    Text(String(format: "%.2f mi  ·  %.0f ft", picked.miles, picked.feet)).font(.footnote.weight(.semibold)).monospacedDigit()
                } else {
                    Text(String(format: "Low %.0f ft  ·  high %.0f ft", low, high)).font(.footnote.weight(.semibold)).monospacedDigit()
                }
                Spacer()
                Text(String(format: "%.1f mi", total)).font(.footnote).foregroundStyle(.secondary).monospacedDigit()
            }
            GeometryReader { geo in
                let w = geo.size.width, h = geo.size.height
                let place = { (s: (index: Int, miles: Double, feet: Double)) in
                    CGPoint(x: CGFloat(s.miles / total) * w, y: h - CGFloat((s.feet - low) / (high - low)) * (h - 6) - 2)
                }
                ZStack {
                    Path { p in
                        p.move(to: CGPoint(x: 0, y: h))
                        for s in data { p.addLine(to: place(s)) }
                        p.addLine(to: CGPoint(x: w, y: h))
                        p.closeSubpath()
                    }
                    .fill(LinearGradient(colors: [Theme.rust.opacity(0.45), Theme.rust.opacity(0.05)], startPoint: .top, endPoint: .bottom))
                    Path { p in p.addLines(data.map(place)) }
                        .stroke(Theme.rust, style: StrokeStyle(lineWidth: 2, lineCap: .round, lineJoin: .round))
                    if let picked {
                        let at = place(picked)
                        Path { p in p.move(to: CGPoint(x: at.x, y: 0)); p.addLine(to: CGPoint(x: at.x, y: h)) }
                            .stroke(Color.blue.opacity(0.6), lineWidth: 1)
                        Circle().fill(Color.blue).frame(width: 12, height: 12).overlay(Circle().stroke(.white, lineWidth: 2)).position(at)
                    }
                }
                .contentShape(Rectangle())
                .gesture(DragGesture(minimumDistance: 0).onChanged { drag in
                    let miles = Double(min(max(drag.location.x / w, 0), 1)) * total
                    touched = data.min(by: { abs($0.miles - miles) < abs($1.miles - miles) })?.index
                })
            }
        }
        .padding(.vertical, 4)
    }
}
