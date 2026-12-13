import SwiftUI
import PhotosUI

// Post an ad from the phone. No account: the site emails a link that publishes it.
struct PostAdView: View {
    @Environment(\.dismiss) private var dismiss
    var service = false                  // a Camp Helpers service, not something for sale
    @ObservedObject private var account = TrackAccount.shared
    @State private var kind = "other"
    @State private var phone = ""
    @State private var live = false
    @State private var title = ""
    @State private var price = ""
    @State private var cat = "rv"
    @State private var wanted = false   // looking for something, not selling it
    @State private var area = "town"
    @State private var details = ""
    @State private var run = "dates"
    @State private var from = Date()
    @State private var to = Date().addingTimeInterval(30 * 86400)
    @State private var picks: [PhotosPickerItem] = []
    @State private var sending = false
    @State private var askTerms = false
    @State private var afterTerms: (() -> Void)?
    @State private var problem = ""
    @State private var done = false
    @State private var testLink: String?

    private let areaOrder = ["town", "lpsouth", "lpnorth", "lpwest", "lptyson", "hijolly", "plomosa", "domerock", "scaddan", "roadrunner", "other"]

    var body: some View {
        NavigationStack {
            Form {
                if done {
                    Section(live ? (service ? "Your service is posted" : "Your ad is posted") : "Almost done: check your email") {
                        if live {
                            Text(service ? "Your service is up." : "Your ad is up.")
                            Text("Change it, pause it or delete it any time: tap the person icon at the top of the Guide, then My ads and services.").font(.footnote).foregroundColor(.secondary)
                        } else if let link = testLink, let url = URL(string: link) {
                            Text("Email is not set up on the site yet, so nothing was sent. For testing, open this link to publish the ad.")
                            Link("Publish my ad", destination: url).buttonStyle(WideButton())
                        } else {
                            Text("We sent a link to \(account.email). Tap it to publish your ad.")
                            Text("Keep that email. The same link lets you edit the ad, mark it sold or remove it. Nothing in your inbox? Check spam.")
                                .font(.footnote).foregroundColor(.secondary)
                        }
                        Button("Done") { dismiss() }.buttonStyle(WideButton())
                    }
                } else {
                    if !service {
                        Section {
                            Picker("This ad is for", selection: $wanted) {
                                Text("Selling").tag(false)
                                Text("Wanted").tag(true)
                            }
                            .pickerStyle(.segmented)
                        }
                    }
                    Section {
                        TextField("", text: $title).textFieldStyle(.roundedBorder).labeled(service ? "What you offer" : wanted ? "What are you looking for" : "What are you selling", hint: service ? "Like: Water delivery to your camp" : "")
                        TextField("", text: $price).textFieldStyle(.roundedBorder).labeled(wanted ? "What you will pay (optional)" : "Price", hint: service ? "Like: $20 a fill, or ask" : wanted ? "" : "Like: $80, free, or trade")
                        if service {
                            Picker("Kind of service", selection: $kind) {
                                ForEach(ServiceKinds.all, id: \.0) { Text($0.1).tag($0.0) }
                            }
                            TextField("", text: $phone).textFieldStyle(.roundedBorder).labeled("Phone to show (optional)", hint: "Shown on the listing so campers can call or text.").keyboardType(.phonePad)
                        } else if !wanted {
                            Picker("Category", selection: $cat) {
                                ForEach(Site.cats.filter { $0.id != "wanted" }) { c in Text(c.name).tag(c.id) }
                            }
                        }
                        Picker("Where", selection: $area) {
                            ForEach(areaOrder, id: \.self) { id in Text(Site.areas[id] ?? id).tag(id) }
                        }
                    }
                    Section("Details") {
                        TextEditor(text: $details).frame(minHeight: 90).overlay(RoundedRectangle(cornerRadius: 8).stroke(Color(.systemGray4)))
                    }
                    Section("When should it show") {
                        Picker("Show it", selection: $run) {
                            if !service { Text("For a set time").tag("dates") }
                            Text("Winter season only").tag("winter")
                            Text("Year round").tag("year")
                        }
                        if run == "dates" {
                            DatePicker("First day", selection: $from, displayedComponents: .date)
                            DatePicker("Last day", selection: $to, in: from..., displayedComponents: .date)
                        } else if run == "winter" {
                            Text("September 15 to April 15, every year.").font(.footnote).foregroundColor(.secondary)
                        }
                    }
                    Section("Photos") {
                        PhotosPicker(selection: $picks, maxSelectionCount: 3, matching: .images) {
                            Label(picks.isEmpty ? "Add up to 3 photos" : "\(picks.count) chosen. Tap to change.", systemImage: "photo.on.rectangle")
                        }
                    }
                    Section {
                        AccountBox(why: "Messages from campers are forwarded to it.")
                    } footer: {
                        Text(.init("If you reply to a buyer, they will see your address. By posting you agree to the [terms](\(Region.current.base.absoluteString)/terms): honest, legal, nothing objectionable."))
                    }
                    if !problem.isEmpty {
                        Section { Text(problem).foregroundColor(Theme.accent) }
                    }
                    Section {
                        TermsLine()
                        Button(sending ? "Posting…" : service ? "Post my service" : "Post my ad") { Terms.check(&afterTerms, &askTerms) { send() } }.buttonStyle(WideButton())
                            .disabled(sending)
                    }
                }
            }
            .navigationTitle(service ? "Post a service" : "Post an ad")
            .termsGate($askTerms, $afterTerms)
            .navigationBarTitleDisplayMode(.inline)
            .onChange(of: account.key) { _ in problem = "" }
            .onAppear { if service && run == "dates" { run = "winter" } }      // a service runs for the season or all year
            .toolbar { ToolbarItemGroup(placement: .keyboard) { Spacer(); Button("Done") { UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil) } } }
            .toolbar {
                // On the right, clear of the first box, so a tap on "What are you selling" is never taken by this button.
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Close") { dismiss() }
                }
            }
        }
        .busy(sending, picks.isEmpty ? "Posting your ad…" : "Sending your photos and ad…")
    }

    private func send() {
        let name = title.trimmingCharacters(in: .whitespaces)
        let mail = account.email
        if name.count < 2 {
            problem = "Give it a short title."
            return
        }
        if !account.signedIn {
            problem = "Sign in with your email first: enter it above, then the code we send."
            return
        }
        sending = true
        problem = ""
        Task {
            do {
                var ids: [String] = []
                for pick in picks {
                    if let raw = try await pick.loadTransferable(type: Data.self), let small = Self.shrink(raw) {
                        ids.append(try await Site.upload(photo: small))
                    }
                }
                let day = DateFormatter()
                day.calendar = Calendar(identifier: .gregorian)
                day.locale = Locale(identifier: "en_US_POSIX")
                day.dateFormat = "yyyy-MM-dd"
                // The site counts days in Arizona time. "Starting today" means today there, even when this phone's date is already tomorrow.
                let arizona = DateFormatter()
                arizona.calendar = day.calendar; arizona.locale = day.locale; arizona.dateFormat = day.dateFormat
                arizona.timeZone = TimeZone(identifier: "America/Phoenix")
                var ad: [String: Any] = [
                    "title": name, "price": price.trimmingCharacters(in: .whitespaces), "cat": service ? "services" : wanted ? "wanted" : cat, "area": area,
                    "text": details.trimmingCharacters(in: .whitespacesAndNewlines), "run": run, "photos": ids, "email": mail
                ]
                if run == "dates" {
                    ad["from"] = Calendar.current.isDateInToday(from) || from < Date() ? arizona.string(from: Date()) : day.string(from: from)
                    ad["to"] = day.string(from: to)
                }
                if service { ad["kind"] = kind; ad["phone"] = phone.trimmingCharacters(in: .whitespaces) }
                if let amount = Self.amount(in: price) { ad["amount"] = amount }
                let sent = try await Site.post(ad: ad)
                testLink = sent.testLink
                live = sent.live
                if !sent.live, sent.testLink == nil, let id = sent.id { Waiting.add(id: id, title: name, email: mail) }
                done = true
            } catch {
                problem = error.localizedDescription
            }
            sending = false
        }
    }

    // The first number in the price, so ads can be sorted. "Free" counts as zero.
    private static func amount(in price: String) -> Double? {
        let cleaned = price.replacingOccurrences(of: ",", with: "")
        if let r = cleaned.range(of: #"\d+(\.\d+)?"#, options: .regularExpression) { return Double(cleaned[r]) }
        return cleaned.lowercased().contains("free") ? 0 : nil
    }

    // Photos are sent no larger than 1600 points on the long side.
    private static func shrink(_ data: Data) -> Data? {
        guard let image = UIImage(data: data) else { return nil }
        let longSide = max(image.size.width, image.size.height)
        let scale = min(1, 1600 / max(longSide, 1))
        let size = CGSize(width: image.size.width * scale, height: image.size.height * scale)
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        let small = UIGraphicsImageRenderer(size: size, format: format).image { _ in image.draw(in: CGRect(origin: .zero, size: size)) }
        return small.jpegData(compressionQuality: 0.8)
    }
}
