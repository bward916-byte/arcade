import SwiftUI
import PhotosUI
import UIKit

// Posting a listing in five short steps: what kind, what it is, the details, photos, then a last look.
struct PostListingView: View {
    @EnvironmentObject var account: Account
    @EnvironmentObject var store: Store
    @Environment(\.dismiss) private var dismiss

    @State private var step = 0
    @State private var kind: String
    @State private var title = ""
    @State private var price = ""
    @State private var details = ""
    @State private var area = ""
    @State private var addr = ""
    @State private var hours = ""
    @State private var firstDay = Date()
    @State private var lastDay = Date()
    @State private var problem = ""
    @State private var wrong = ""
    @State private var busy = false
    @State private var done = false
    @State private var rough = ""
    @State private var helping = false
    @State private var helpNote = ""
    @State private var helpFailed = false
    @State private var beds = ""
    @State private var baths = ""
    @State private var size = ""
    @State private var link = ""
    @State private var picked: [PhotosPickerItem] = []
    @State private var photos: [UIImage] = []
    @State private var keepPhotos = false
    @State private var local: Bool
    private var photoLimit: Int { kind == "homes" ? 8 : 3 }

    private let kinds: [[String]] = [
        ["sale", "For sale", "Something you are selling or giving away"],
        ["wanted", "Wanted", "Something you are looking for"],
        ["services", "Service", "Work you do for hire"],
        ["needed", "Service wanted", "Work you need done, big or small"],
        ["rent", "Home for rent", "Your own house, apartment, room or trailer space"],
        ["rentgear", "Equipment for rent", "A loader, tractor, trailer, generator or tools"],
        ["space", "Commercial property", "A shop, office, lot or building, for lease or sale"]
    ]
    private let towns = ["Blythe", "Ehrenberg", "Ripley", "Palo Verde", "Mesa Verde", "Cibola"]

    // Opens on the kind that fits the page it was started from.
    init(kind: String = "sale", local: Bool = false) {
        _kind = State(initialValue: kind); _local = State(initialValue: local)
        // Words and photos brought over from the post box.
        if !Nav.carryText.isEmpty || !Nav.carryPhotos.isEmpty {
            _details = State(initialValue: String(Nav.carryText.prefix(600))); _photos = State(initialValue: Array(Nav.carryPhotos.prefix(kind == "homes" ? 8 : 3)))
            Nav.carryText = ""; Nav.carryPhotos = []
        }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 12) {
                    if !account.signedIn {
                        Text("Sign in first. Then your listing posts right away, with no second code. Your email is never shown.").font(.subheadline).foregroundColor(Look.soft)
                        SignInView()
                    } else if done {
                        ListNote(symbol: "checkmark.circle.fill", words: "Posted. Others will see it once it has been checked, usually in under a minute. To change it or mark it sold, open your account and tap My listings.")
                        Button { dismiss() } label: { Text("Done").frame(maxWidth: .infinity) }.buttonStyle(MainButton())
                    } else {
                        StepDots(step: step, of: 5)
                        Card {
                            switch step {
                            case 0: kindStep
                            case 1: whatStep
                            case 2: detailStep
                            case 3: photoStep
                            default: lookStep
                            }
                            if !problem.isEmpty { Text(problem).font(.footnote).foregroundColor(.red) }
                        }
                        HStack(spacing: 10) {
                            if step > 0 {
                                Button { problem = ""; wrong = ""; withAnimation { step -= 1 } } label: { HStack { Image(systemName: "chevron.left"); Text("Back") } }.buttonStyle(SoftButton())
                            }
                            Spacer()
                            if step < 4 {
                                Button { next() } label: { HStack { Text("Next"); Image(systemName: "chevron.right") } }.buttonStyle(MainButton())
                            } else {
                                Button { post() } label: { HStack { Image(systemName: "checkmark"); Text(busy ? "Posting…" : "Post it") } }.buttonStyle(MainButton()).disabled(busy)
                            }
                        }
                    }
                }
                .padding(16)
            }
            .background(Look.page.ignoresSafeArea())
            .navigationTitle("Post a listing")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) { Button("Cancel") { dismiss() }.buttonStyle(SoftButton()) }
            }
            .keyboardDone()
        }
    }

    private var kindStep: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("What kind of listing?").font(.headline).foregroundColor(Look.ink)
            ForEach(kinds, id: \.self) { k in
                Button { Haptic.tap(); kind = k[0] } label: {
                    HStack(spacing: 12) {
                        Chip(symbol: ListingLook.symbol(k[0]), color: kind == k[0] ? .white.opacity(0.25) : ListingLook.color(k[0]), size: 38)
                        VStack(alignment: .leading, spacing: 1) {
                            Text(k[1]).font(.headline)
                            Text(k[2]).font(.footnote).opacity(0.85)
                        }
                        Spacer(minLength: 0)
                        if kind == k[0] { Image(systemName: "checkmark.circle.fill") }
                    }
                    .foregroundColor(kind == k[0] ? .white : Look.ink)
                    .padding(10)
                    .background(kind == k[0] ? ListingLook.color(k[0]) : ListingLook.color(k[0]).opacity(0.12))
                    .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                }
                .buttonStyle(PressStyle())
            }
        }
    }

    // Writes the title and details from a few rough words. The person can change anything it fills in.
    private func helpWrite() {
        let words = rough.trimmingCharacters(in: .whitespacesAndNewlines)
        if words.count < 2 { helpFailed = true; helpNote = "Type a few words first."; return }
        helping = true; helpFailed = false; helpNote = "Writing it for you…"
        Task {
            do {
                let got = try await Site.adHelp(words)
                if !got.title.isEmpty { title = String(got.title.prefix(80)) }
                if !got.text.isEmpty { details = String(got.text.prefix(600)) }
                helpNote = "Filled in the title and the details. Change anything you like."
            } catch {
                helpFailed = true; helpNote = (error as? SiteError)?.message ?? "That did not work. Please try again."
            }
            helping = false
        }
    }

    private var whatStep: some View {
        VStack(alignment: .leading, spacing: 8) {
            if kind != "homes" {
                Text("A few rough words (optional)").font(.subheadline.weight(.semibold)).foregroundColor(Look.ink)
                TextField("", text: $rough).warmField().accessibilityLabel("A few rough words, optional")
                Text("Like: mow lawns haul junk weekends cheap").font(.footnote).foregroundColor(Look.soft)
                Button { helpWrite() } label: { HStack { Image(systemName: "sparkles"); Text(helping ? "Writing…" : "Help me write it") } }
                    .buttonStyle(MainButton()).disabled(helping)
                if !helpNote.isEmpty { Text(helpNote).font(.footnote).foregroundColor(helpFailed ? .red : Look.soft) }
                Divider().padding(.vertical, 6)
            }
            Text(titleLabel).font(.subheadline.weight(.semibold)).foregroundColor(Look.ink)
            TextField("", text: $title).warmField().accessibilityLabel(titleLabel)
                .overlay(RoundedRectangle(cornerRadius: 10, style: .continuous).stroke(wrong == "title" ? Color.red : Color.clear, lineWidth: 2))
            Text(kind == "homes" ? "A short headline, like: 3 bedroom home on Chanslor Way" : "A few words, like: Couch in good shape").font(.footnote).foregroundColor(Look.soft)
            if kind == "homes" {
                HStack(spacing: 12) {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Bedrooms").font(.subheadline.weight(.semibold)).foregroundColor(Look.ink)
                        TextField("", text: $beds).warmField().keyboardType(.numberPad).accessibilityLabel("Bedrooms")
                    }
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Bathrooms").font(.subheadline.weight(.semibold)).foregroundColor(Look.ink)
                        TextField("", text: $baths).warmField().keyboardType(.decimalPad).accessibilityLabel("Bathrooms")
                    }
                }
                .padding(.top, 6)
            }
            if kind != "yardsale" {
                Text(kind == "rent" ? "Rent, like $900 a month" : kind == "rentgear" ? "Rate, like $60 a day" : kind == "homes" ? "Asking price" : kind == "services" ? "Price or rate (optional)" : "Price (optional)").font(.subheadline.weight(.semibold)).foregroundColor(Look.ink).padding(.top, 6)
                TextField("", text: $price).warmField().accessibilityLabel("Price, optional")
                    .overlay(RoundedRectangle(cornerRadius: 10, style: .continuous).stroke(wrong == "price" ? Color.red : Color.clear, lineWidth: 2))
                Text(kind == "homes" ? "Like: $189,000" : "Like: $80, Free, or $40 an hour").font(.footnote).foregroundColor(Look.soft)
            }
            if kind == "sale" {
                Toggle(isOn: $local) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Grown or made in the valley").font(.subheadline.weight(.semibold)).foregroundColor(Look.ink)
                        Text("Eggs, citrus, dates, honey, plants and things you make. It goes on the local shelf.").font(.footnote).foregroundColor(Look.soft)
                    }
                }
                .tint(Look.green)
                .padding(.top, 6)
            }
        }
    }

    private var detailStep: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Details").font(.subheadline.weight(.semibold)).foregroundColor(Look.ink)
            TextEditor(text: $details)
                .frame(minHeight: 96)
                .padding(6)
                .scrollContentBackground(.hidden).background(Color.white).clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                .overlay(RoundedRectangle(cornerRadius: 10, style: .continuous).stroke(wrong == "details" ? Color.red : Look.line, lineWidth: wrong == "details" ? 2 : 1))
                .accessibilityLabel("Details")
            Text("\(details.count) of 600 letters").font(.footnote).foregroundColor(details.count > 600 ? .red : Look.soft)
            if kind == "homes" {
                Text("Address of the home").font(.subheadline.weight(.semibold)).foregroundColor(Look.ink).padding(.top, 4)
                TextField("", text: $addr).warmField().textContentType(.streetAddressLine1).accessibilityLabel("Address of the home")
                    .overlay(RoundedRectangle(cornerRadius: 10, style: .continuous).stroke(wrong == "addr" ? Color.red : Color.clear, lineWidth: 2))
                Text("Size (optional)").font(.subheadline.weight(.semibold)).foregroundColor(Look.ink)
                TextField("", text: $size).warmField().accessibilityLabel("Size, optional")
                Text("Like: 1,400 sq ft on half an acre").font(.footnote).foregroundColor(Look.soft)
                Text("Link to your listing on another site (optional)").font(.subheadline.weight(.semibold)).foregroundColor(Look.ink)
                TextField("", text: $link).warmField().keyboardType(.URL).textInputAutocapitalization(.never).autocorrectionDisabled().accessibilityLabel("Link to your listing on another site, optional")
                    .overlay(RoundedRectangle(cornerRadius: 10, style: .continuous).stroke(wrong == "link" ? Color.red : Color.clear, lineWidth: 2))
                Text("Describe the home, not the buyer you want. Fair housing law does not allow wording about race, religion, family, disability and the like.").font(.footnote).foregroundColor(Look.soft)
            }
            if kind == "yardsale" {
                Text("Street address").font(.subheadline.weight(.semibold)).foregroundColor(Look.ink).padding(.top, 4)
                TextField("", text: $addr).warmField().textContentType(.streetAddressLine1).accessibilityLabel("Street address")
                    .overlay(RoundedRectangle(cornerRadius: 10, style: .continuous).stroke(wrong == "addr" ? Color.red : Color.clear, lineWidth: 2))
                DatePicker("First day", selection: $firstDay, in: Date()..., displayedComponents: .date).font(.subheadline.weight(.semibold)).warmRow()
                DatePicker("Last day", selection: $lastDay, in: firstDay..., displayedComponents: .date).font(.subheadline.weight(.semibold)).warmRow()
                Text("Hours").font(.subheadline.weight(.semibold)).foregroundColor(Look.ink)
                TextField("", text: $hours).warmField().accessibilityLabel("Hours")
                Text("Like: 7 am to noon").font(.footnote).foregroundColor(Look.soft)
            }
        }
    }

    private var photoStep: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Add photos (optional)").font(.headline).foregroundColor(Look.ink)
            Text("Up to \(photoLimit). Listings with a photo get more replies.").font(.footnote).foregroundColor(Look.soft)
            if !photos.isEmpty {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(Array(photos.enumerated()), id: \.offset) { n, image in
                            Image(uiImage: image).resizable().scaledToFill().frame(width: 96, height: 96).clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                                .overlay(alignment: .topTrailing) {
                                    Button { removePhoto(n) } label: {
                                        Image(systemName: "xmark").font(.caption.weight(.heavy)).foregroundColor(.white)
                                            .frame(width: 28, height: 28).background(Color(red: 0.73, green: 0.11, blue: 0.11)).clipShape(Circle())
                                            .overlay(Circle().stroke(Color.white, lineWidth: 2))
                                    }
                                    .padding(4)
                                    .accessibilityLabel("Remove photo \(n + 1)")
                                }
                        }
                    }
                }
            }
            PhotosPicker(selection: $picked, maxSelectionCount: photoLimit, matching: .images) {
                HStack { Image(systemName: "photo.on.rectangle.angled"); Text(photos.isEmpty ? "Choose photos" : "Change photos") }.frame(maxWidth: .infinity)
            }
            .buttonStyle(MainButton(color: Look.teal, words: .white))
            .onChange(of: picked) { items in
                if keepPhotos { keepPhotos = false; return }
                Task {
                    var loaded: [UIImage] = []
                    for item in items {
                        if let data = try? await item.loadTransferable(type: Data.self), let image = UIImage(data: data) { loaded.append(Self.shrink(image)) }
                    }
                    photos = loaded
                }
            }
            if !photos.isEmpty {
                Button { picked = []; photos = [] } label: { HStack { Image(systemName: "trash"); Text("Remove all photos") } }.buttonStyle(SoftButton())
            }
        }
    }

    // Takes one photo off. The picker's own list is trimmed to match without loading the rest again.
    private func removePhoto(_ n: Int) {
        guard photos.indices.contains(n) else { return }
        Haptic.tap()
        photos.remove(at: n)
        if picked.indices.contains(n) { keepPhotos = true; picked.remove(at: n) }
    }

    // Photos are sent no wider than 1600 points, which keeps each one small enough for the site.
    private static func shrink(_ image: UIImage) -> UIImage {
        let longest = max(image.size.width, image.size.height)
        if longest <= 1600 { return image }
        let scale = 1600 / longest
        let size = CGSize(width: image.size.width * scale, height: image.size.height * scale)
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        return UIGraphicsImageRenderer(size: size, format: format).image { _ in image.draw(in: CGRect(origin: .zero, size: size)) }
    }

    private var lookStep: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Does this look right?").font(.headline).foregroundColor(Look.ink)
            HStack(spacing: 8) {
                Tag(words: ListingLook.name(kind), color: ListingLook.color(kind))
                if !area.isEmpty { Text(area).font(.footnote).foregroundColor(Look.soft) }
            }
            HStack(alignment: .firstTextBaseline) {
                Text(title).font(.title3.weight(.bold)).foregroundColor(Look.ink)
                Spacer(minLength: 6)
                if !price.isEmpty && kind != "yardsale" { Text(price).font(.headline).foregroundColor(Look.ink) }
            }
            if kind == "yardsale" {
                Text(saleLine).font(.subheadline.weight(.semibold)).foregroundColor(Look.ink)
                Text(addr).font(.subheadline).foregroundColor(Look.ink)
            }
            if kind == "homes" {
                let line = [beds.isEmpty ? "" : beds + " bed", baths.isEmpty ? "" : baths + " bath", size].filter { !$0.isEmpty }.joined(separator: " · ")
                if !line.isEmpty { Text(line).font(.subheadline.weight(.semibold)).foregroundColor(Look.ink) }
                Text(addr).font(.subheadline).foregroundColor(Look.ink)
            }
            if !details.isEmpty { Text(details).font(.body).foregroundColor(Look.ink) }
            if !photos.isEmpty { Text(photos.count == 1 ? "1 photo" : "\(photos.count) photos").font(.footnote.weight(.semibold)).foregroundColor(Look.green) }
            Text(kind == "homes" ? "It stays up for 90 days, or until you mark it sold." : kind == "yardsale" ? "It comes down by itself after the last day." : kind == "services" ? "It stays up until you remove it." : "It stays up for 30 days, or until you mark it sold.")
                .font(.footnote).foregroundColor(Look.soft)
        }
    }

    private var titleLabel: String {
        switch kind {
        case "wanted": return "What are you looking for?"
        case "yardsale": return "A name for your sale"
        case "homes": return "A headline for your home"
        case "services": return "What do you do?"
        case "needed": return "What do you need done?"
        case "oddjob": return "What is the job?"
        default: return "What are you selling?"
        }
    }

    private var saleLine: String {
        let a = Site.dayString(firstDay), b = Site.dayString(lastDay)
        return (a == b ? Site.niceDay(a) : Site.niceDay(a) + " to " + Site.niceDay(b)) + (hours.isEmpty ? "" : " · " + hours)
    }

    // Checks the step you are on and marks the box that needs fixing.
    private func next() {
        problem = ""; wrong = ""
        if step == 1 {
            let t = title.trimmingCharacters(in: .whitespacesAndNewlines)
            if t.count < 2 || t.count > 80 { wrong = "title"; problem = "Give it a short title, 2 to 80 letters."; return }
            if price.count > 30 { wrong = "price"; problem = "Keep the price short."; return }
        }
        if step == 2 {
            if details.count > 600 { wrong = "details"; problem = "Keep the details under 600 letters."; return }
            if (kind == "yardsale" || kind == "homes") && addr.trimmingCharacters(in: .whitespacesAndNewlines).count < 4 { wrong = "addr"; problem = kind == "homes" ? "Add the address of the home." : "Add the street address so people can find the sale."; return }
            let web = link.trimmingCharacters(in: .whitespacesAndNewlines)
            if kind == "homes" && !web.isEmpty && !web.hasPrefix("https://") { wrong = "link"; problem = "The link should start with https://"; return }
            if lastDay < firstDay { lastDay = firstDay }
        }
        Haptic.tap()
        withAnimation { step += 1 }
    }

    private func post() {
        busy = true; problem = ""
        var fields: [String: Any] = ["title": title.trimmingCharacters(in: .whitespacesAndNewlines), "text": details.trimmingCharacters(in: .whitespacesAndNewlines),
                                     "area": area, "cat": kind == "sale" && local ? "produce" : kind, "photos": [String]()]
        if kind == "yardsale" {
            fields["price"] = ""
            fields["addr"] = addr.trimmingCharacters(in: .whitespacesAndNewlines)
            fields["hours"] = hours.trimmingCharacters(in: .whitespacesAndNewlines)
            fields["saleFrom"] = Site.dayString(firstDay)
            fields["run"] = "dates"; fields["from"] = Site.today(); fields["to"] = Site.dayString(lastDay)
        } else {
            fields["price"] = price.trimmingCharacters(in: .whitespacesAndNewlines)
            if kind == "services" { fields["run"] = "year" }
            else { fields["run"] = "dates"; fields["from"] = Site.today(); fields["to"] = Site.dayString(Date().addingTimeInterval((kind == "homes" ? 90 : 30) * 86400)) }
        }
        if kind == "homes" {
            fields["addr"] = addr.trimmingCharacters(in: .whitespacesAndNewlines)
            fields["beds"] = beds; fields["baths"] = baths; fields["size"] = size
            fields["link"] = link.trimmingCharacters(in: .whitespacesAndNewlines)
        }
        let pictures = Array(photos.prefix(photoLimit))
        let ready = fields
        Task {
            do {
                var ids: [String] = []
                for picture in pictures {
                    if let jpeg = picture.jpegData(compressionQuality: 0.8) { ids.append(try await Site.uploadPhoto(jpeg)) }
                }
                var fields = ready
                fields["photos"] = ids
                try await Site.postListing(account.key, fields)
                Haptic.done()
                done = true
                await store.load(force: true)
            } catch { problem = error.localizedDescription }
            busy = false
        }
    }
}

// Which step of how many.
struct StepDots: View {
    let step: Int
    let of: Int
    var body: some View {
        HStack(spacing: 6) {
            ForEach(0..<of, id: \.self) { n in
                Capsule().fill(n <= step ? Look.green : Look.line).frame(height: 6)
            }
        }
        .accessibilityLabel("Step \(step + 1) of \(of)")
    }
}

// The signed-in person's own listings, each with the ways to change it.
struct MyListingsView: View {
    @EnvironmentObject var account: Account
    @EnvironmentObject var store: Store
    @State private var rows: [OwnListing] = []
    @State private var editing: OwnListing?
    @State private var loaded = false
    @State private var note = ""
    @State private var sure = ""
    @State private var posted: [PostedItem] = []

    var body: some View {
        Page {
            Banner(title: "My posts", line: "Everything you have posted. Edit a listing, mark it sold, or take it down.", symbol: "clock.arrow.circlepath", color: Color(red: 0.76, green: 0.25, blue: 0.05))
            if !loaded { LoadingCards(count: 2) }
            else if rows.isEmpty && posted.isEmpty { ListNote(symbol: "tag", words: note.isEmpty ? "You have not posted anything with this email yet." : note) }
            if !rows.isEmpty { Text("Listings").font(.headline).foregroundColor(Look.ink) }
            ForEach(rows) { item in
                Card {
                    HStack(alignment: .firstTextBaseline) {
                        Text(item.title).font(.headline).foregroundColor(Look.ink)
                        Spacer(minLength: 6)
                        if item.sold { Tag(words: "Sold", color: Look.soft) }
                        if item.held { Tag(words: "Not shown to others", color: Color(red: 0.73, green: 0.11, blue: 0.11)) }
                        else if item.waiting { Tag(words: "Being checked", color: Look.soft) }
                    }
                    if store.listings.contains(where: { $0.id == item.id }) {
                        Button { editing = item } label: { HStack { Image(systemName: "pencil"); Text("Edit") }.frame(maxWidth: .infinity) }.buttonStyle(MainButton())
                    }
                    HStack(spacing: 10) {
                        Button(item.sold ? "Mark as not sold" : "Mark as sold") { change(item, item.sold ? "unsold" : "sold") }.buttonStyle(SoftButton())
                        Button(sure == item.id ? "Tap again to remove" : "Remove") { remove(item) }.buttonStyle(SoftButton())
                    }
                }
            }
            if !note.isEmpty && !rows.isEmpty { Text(note).font(.footnote).foregroundColor(.red) }
            if !posted.isEmpty { Text("Posts, events, reviews and notes").font(.headline).foregroundColor(Look.ink) }
            ForEach(posted) { item in
                if let story = store.news.first(where: { $0.id == "q" + item.id }), item.type == "post" {
                    NavigationLink { StoryView(story: story) } label: { postedRow(item, opens: true) }.buttonStyle(PressStyle())
                } else {
                    postedRow(item, opens: false)
                }
            }
        }
        .navigationTitle("")
        .navigationBarTitleDisplayMode(.inline)
        .sheet(item: $editing, onDismiss: { Task { await load() } }) { own in
            if let listing = store.listings.first(where: { $0.id == own.id }) { EditListingView(item: listing, own: own) }
        }
        .task { await store.load(); await load() }
    }

    // One line of the history: what kind of thing it was, its first words, when, and how many replies.
    private func postedRow(_ item: PostedItem, opens: Bool) -> some View {
        let kinds: [String: (String, String)] = ["post": ("Post", "text.bubble.fill"), "event": ("Event", "calendar"), "review": ("Review", "star.fill"), "note": ("Note", "pencil")]
        let kind = item.type == "post" && item.kind == "pets" ? ("Lost pet", "pawprint.fill") : item.type == "post" && item.kind == "jobs" ? ("Job", "briefcase.fill") : kinds[item.type] ?? ("Post", "text.bubble.fill")
        return Card {
            HStack(spacing: 8) {
                Tag(words: kind.0, symbol: kind.1)
                Text(Site.stamp(item.ts)).font(.footnote).foregroundColor(Look.soft)
                Spacer(minLength: 0)
                if item.waiting { Tag(words: "Being checked", color: Look.soft) }
                if opens { Image(systemName: "chevron.right").font(.footnote.weight(.bold)).foregroundColor(Look.soft) }
            }
            Text(item.title).font(.subheadline.weight(.semibold)).foregroundColor(Look.ink).multilineTextAlignment(.leading).frame(maxWidth: .infinity, alignment: .leading)
            if item.replies > 0 { Text(item.replies == 1 ? "1 reply" : "\(item.replies) replies").font(.footnote).foregroundColor(Look.soft) }
        }
    }

    private func load() async {
        do { rows = try await Site.myListings(account.key); note = "" } catch { note = error.localizedDescription }
        if let list = try? await Site.history(account.key) { posted = list }
        loaded = true
    }

    private func change(_ item: OwnListing, _ action: String) {
        Task {
            do { try await Site.manage(item, action: action); Haptic.done(); await load(); await store.load(force: true) }
            catch { note = error.localizedDescription }
        }
    }

    private func remove(_ item: OwnListing) {
        if sure != item.id { sure = item.id; return }
        change(item, "delete")
    }
}
