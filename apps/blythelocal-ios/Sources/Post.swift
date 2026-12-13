import SwiftUI

// Posting a listing in four short steps: what kind, what it is, the details, then a last look.
struct PostListingView: View {
    @EnvironmentObject var account: Account
    @EnvironmentObject var store: Store
    @Environment(\.dismiss) private var dismiss

    @State private var step = 0
    @State private var kind: String
    @State private var title = ""
    @State private var price = ""
    @State private var details = ""
    @State private var area = "Blythe"
    @State private var addr = ""
    @State private var hours = ""
    @State private var firstDay = Date()
    @State private var lastDay = Date()
    @State private var problem = ""
    @State private var wrong = ""
    @State private var busy = false
    @State private var done = false

    private let kinds: [[String]] = [
        ["sale", "For sale", "Something you are selling or giving away"],
        ["wanted", "Wanted", "Something you are looking for"],
        ["yardsale", "Garage sale", "A sale at your place, with days and hours"],
        ["services", "Service", "Work you do for hire"],
        ["needed", "Service wanted", "Work you need done"],
        ["oddjob", "Odd job", "A small one-time job you will pay for"]
    ]
    private let towns = ["Blythe", "Ehrenberg", "Ripley", "Palo Verde", "Mesa Verde", "Cibola"]

    // Opens on the kind that fits the page it was started from.
    init(kind: String = "sale") { _kind = State(initialValue: kind) }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 12) {
                    if !account.signedIn {
                        Text("Sign in first. Then your listing posts right away, with no second code. Your email is never shown.").font(.subheadline).foregroundColor(Look.soft)
                        SignInView()
                    } else if done {
                        ListNote(symbol: "checkmark.circle.fill", words: "Posted. It is showing on Blythe Local now. To change it or mark it sold, open your account and tap My listings.")
                        Button { dismiss() } label: { Text("Done").frame(maxWidth: .infinity) }.buttonStyle(MainButton())
                    } else {
                        StepDots(step: step, of: 4)
                        Card {
                            switch step {
                            case 0: kindStep
                            case 1: whatStep
                            case 2: detailStep
                            default: lookStep
                            }
                            if !problem.isEmpty { Text(problem).font(.footnote).foregroundColor(.red) }
                        }
                        HStack(spacing: 10) {
                            if step > 0 {
                                Button { problem = ""; wrong = ""; withAnimation { step -= 1 } } label: { HStack { Image(systemName: "chevron.left"); Text("Back") } }.buttonStyle(SoftButton())
                            }
                            Spacer()
                            if step < 3 {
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

    private var whatStep: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(titleLabel).font(.subheadline.weight(.semibold)).foregroundColor(Look.ink)
            TextField("", text: $title).textFieldStyle(.roundedBorder).accessibilityLabel(titleLabel)
                .overlay(RoundedRectangle(cornerRadius: 6).stroke(wrong == "title" ? Color.red : Color.clear, lineWidth: 2))
            Text("A few words, like: Couch in good shape").font(.footnote).foregroundColor(Look.soft)
            if kind != "yardsale" {
                Text(kind == "services" ? "Price or rate (optional)" : "Price (optional)").font(.subheadline.weight(.semibold)).foregroundColor(Look.ink).padding(.top, 6)
                TextField("", text: $price).textFieldStyle(.roundedBorder).accessibilityLabel("Price, optional")
                    .overlay(RoundedRectangle(cornerRadius: 6).stroke(wrong == "price" ? Color.red : Color.clear, lineWidth: 2))
                Text("Like: $80, Free, or $40 an hour").font(.footnote).foregroundColor(Look.soft)
            }
        }
    }

    private var detailStep: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Details").font(.subheadline.weight(.semibold)).foregroundColor(Look.ink)
            TextEditor(text: $details)
                .frame(minHeight: 96)
                .padding(6)
                .overlay(RoundedRectangle(cornerRadius: 10, style: .continuous).stroke(wrong == "details" ? Color.red : Look.line, lineWidth: wrong == "details" ? 2 : 1))
                .accessibilityLabel("Details")
            Text("\(details.count) of 600 letters").font(.footnote).foregroundColor(details.count > 600 ? .red : Look.soft)
            Text("Town").font(.subheadline.weight(.semibold)).foregroundColor(Look.ink).padding(.top, 4)
            Picker("Town", selection: $area) { ForEach(towns, id: \.self) { Text($0).tag($0) } }
                .pickerStyle(.menu)
                .padding(.horizontal, 6)
                .background(Color(red: 0.86, green: 0.92, blue: 0.89))
                .clipShape(Capsule())
            if kind == "yardsale" {
                Text("Street address").font(.subheadline.weight(.semibold)).foregroundColor(Look.ink).padding(.top, 4)
                TextField("", text: $addr).textFieldStyle(.roundedBorder).textContentType(.streetAddressLine1).accessibilityLabel("Street address")
                    .overlay(RoundedRectangle(cornerRadius: 6).stroke(wrong == "addr" ? Color.red : Color.clear, lineWidth: 2))
                DatePicker("First day", selection: $firstDay, in: Date()..., displayedComponents: .date).font(.subheadline.weight(.semibold))
                DatePicker("Last day", selection: $lastDay, in: firstDay..., displayedComponents: .date).font(.subheadline.weight(.semibold))
                Text("Hours").font(.subheadline.weight(.semibold)).foregroundColor(Look.ink)
                TextField("", text: $hours).textFieldStyle(.roundedBorder).accessibilityLabel("Hours")
                Text("Like: 7 am to noon").font(.footnote).foregroundColor(Look.soft)
            }
        }
    }

    private var lookStep: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Does this look right?").font(.headline).foregroundColor(Look.ink)
            HStack(spacing: 8) {
                Tag(words: ListingLook.name(kind), color: ListingLook.color(kind))
                Text(area).font(.footnote).foregroundColor(Look.soft)
            }
            HStack(alignment: .firstTextBaseline) {
                Text(title).font(.title3.weight(.bold)).foregroundColor(Look.ink)
                Spacer(minLength: 6)
                if !price.isEmpty && kind != "yardsale" { Text(price).font(.headline).foregroundColor(Color(red: 0.76, green: 0.25, blue: 0.05)) }
            }
            if kind == "yardsale" {
                Text(saleLine).font(.subheadline.weight(.semibold)).foregroundColor(Look.ink)
                Text(addr).font(.subheadline).foregroundColor(Look.ink)
            }
            if !details.isEmpty { Text(details).font(.body).foregroundColor(Look.ink) }
            Text(kind == "yardsale" ? "It comes down by itself after the last day." : kind == "services" ? "It stays up until you remove it." : "It stays up for 30 days, or until you mark it sold.")
                .font(.footnote).foregroundColor(Look.soft)
        }
    }

    private var titleLabel: String {
        switch kind {
        case "wanted": return "What are you looking for?"
        case "yardsale": return "A name for your sale"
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
            if kind == "yardsale" && addr.trimmingCharacters(in: .whitespacesAndNewlines).count < 4 { wrong = "addr"; problem = "Add the street address so people can find the sale."; return }
            if lastDay < firstDay { lastDay = firstDay }
        }
        Haptic.tap()
        withAnimation { step += 1 }
    }

    private func post() {
        busy = true; problem = ""
        var fields: [String: Any] = ["title": title.trimmingCharacters(in: .whitespacesAndNewlines), "text": details.trimmingCharacters(in: .whitespacesAndNewlines),
                                     "area": area, "cat": kind, "photos": [String]()]
        if kind == "yardsale" {
            fields["price"] = ""
            fields["addr"] = addr.trimmingCharacters(in: .whitespacesAndNewlines)
            fields["hours"] = hours.trimmingCharacters(in: .whitespacesAndNewlines)
            fields["saleFrom"] = Site.dayString(firstDay)
            fields["run"] = "dates"; fields["from"] = Site.today(); fields["to"] = Site.dayString(lastDay)
        } else {
            fields["price"] = price.trimmingCharacters(in: .whitespacesAndNewlines)
            if kind == "services" { fields["run"] = "year" }
            else { fields["run"] = "dates"; fields["from"] = Site.today(); fields["to"] = Site.dayString(Date().addingTimeInterval(30 * 86400)) }
        }
        Task {
            do {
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
    @State private var loaded = false
    @State private var note = ""
    @State private var sure = ""

    var body: some View {
        Page {
            Banner(title: "My listings", line: "Mark one sold, or take it down", symbol: "tag.fill", color: Color(red: 0.76, green: 0.25, blue: 0.05))
            if !loaded { LoadingCards(count: 2) }
            else if rows.isEmpty { ListNote(symbol: "tag", words: note.isEmpty ? "You have not posted anything with this email yet." : note) }
            ForEach(rows) { item in
                Card {
                    HStack(alignment: .firstTextBaseline) {
                        Text(item.title).font(.headline).foregroundColor(Look.ink)
                        Spacer(minLength: 6)
                        if item.sold { Tag(words: "Sold", color: Look.soft) }
                    }
                    HStack(spacing: 10) {
                        Button(item.sold ? "Mark as not sold" : "Mark as sold") { change(item, item.sold ? "unsold" : "sold") }.buttonStyle(MainButton())
                        Button(sure == item.id ? "Tap again to remove" : "Remove") { remove(item) }.buttonStyle(SoftButton())
                    }
                }
            }
            if !note.isEmpty && !rows.isEmpty { Text(note).font(.footnote).foregroundColor(.red) }
        }
        .navigationTitle("")
        .navigationBarTitleDisplayMode(.inline)
        .task { await load() }
    }

    private func load() async {
        do { rows = try await Site.myListings(account.key); note = "" } catch { note = error.localizedDescription }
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
