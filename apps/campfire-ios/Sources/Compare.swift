import SwiftUI
import UIKit

// Free camping against the permit area. Every "BLM", "LTVA" and "Long Term Visitor Area" in the guide's text is a link to this.

enum CampWords {
    static let note = Notification.Name("campCompare")
    private static let pattern = try! NSRegularExpression(pattern: "\\b(BLM|LTVAs?|Long[- ]Term Visitor Areas?)\\b")

    // The text with those words turned into links. The link is handled inside the app, not opened in a browser.
    static func linked(_ text: String) -> AttributedString {
        var out = AttributedString(text)
        let whole = NSRange(text.startIndex..., in: text)
        for m in pattern.matches(in: text, range: whole) {
            guard let r = Range(m.range, in: text), let lo = AttributedString.Index(r.lowerBound, within: out), let hi = AttributedString.Index(r.upperBound, within: out) else { continue }
            out[lo..<hi].link = URL(string: "campfire://compare")
            out[lo..<hi].underlineStyle = Text.LineStyle(pattern: .dot)
            out[lo..<hi].foregroundColor = Theme.primary
        }
        return out
    }
}

struct CompareView: View {
    @Environment(\.dismiss) private var dismiss
    private var rows: [(String, String, String)] { Region.current.compareRows }

    var body: some View {
        NavigationStack {
            List {
                Section {
                    Text(Region.current.compareIntro)
                }
                ForEach(rows, id: \.0) { row in
                    Section(row.0) {
                        HStack(alignment: .top, spacing: 12) {
                            side("Free 14-day areas", row.1, Theme.accent)
                            Divider()
                            side(Region.current.compareSide, row.2, Theme.primary)
                        }
                    }
                }
                Section {
                    Button {
                        dismiss()
                        LandAsk.go()
                    } label: {
                        Label("Am I on BLM land?", systemImage: "location.fill").font(.headline)
                    }
                } footer: {
                    Text(Region.current.compareNote)
                }
            }
            .navigationTitle(Region.current.compareTitle)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .topBarTrailing) { Button("Close") { dismiss() } } }
        }
    }

    private func side(_ head: String, _ text: String, _ color: Color) -> some View {
        VStack(alignment: .leading, spacing: 3) {
            Text(head).font(.caption.weight(.bold)).foregroundColor(color)
            Text(text).font(.subheadline)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

// Shown above every Post button: posting means agreeing to the terms.
struct TermsLine: View {
    var verb = "posting"
    var body: some View {
        Text(.init("By \(verb) you agree to the [terms of use](\(Region.current.base.absoluteString)/terms): be kind, nothing objectionable. Posts are checked, and anyone can report one."))
            .font(.footnote).foregroundColor(.secondary)
    }
}

// The first time someone posts anything, they are asked to agree to the terms. The answer is remembered on the phone.
enum Terms {
    static var agreed: Bool {
        get { UserDefaults.standard.bool(forKey: "agreedTerms") }
        set { UserDefaults.standard.set(newValue, forKey: "agreedTerms") }
    }
    // Runs the post now if they already agreed; otherwise holds it and raises the question.
    static func check(_ pending: inout (() -> Void)?, _ asking: inout Bool, _ go: @escaping () -> Void) {
        if agreed { go() } else { pending = go; asking = true }
    }
}

extension View {
    func termsGate(_ asking: Binding<Bool>, _ pending: Binding<(() -> Void)?>) -> some View {
        alert("Before you post", isPresented: asking) {
            Button("I agree") { Terms.agreed = true; pending.wrappedValue?(); pending.wrappedValue = nil }
            Button("Read the terms") { pending.wrappedValue = nil; UIApplication.shared.open(Site.termsPage) }
            Button("Cancel", role: .cancel) { pending.wrappedValue = nil }
        } message: {
            Text("Posting means you agree to the terms of use. Be kind. No nudity, hate, threats, scams or anything illegal. Posts are checked, anyone can report one, and people who break the rules are blocked.")
        }
    }
}
