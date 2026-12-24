import SwiftUI
import UIKit

// The colours and the few shared pieces every screen uses.
enum Look {
    // Warm paper and terracotta, the same as the website. Colour is kept for the banners, the tiles and the sunset.
    static let green = Color(red: 0.71, green: 0.33, blue: 0.16)
    static let teal = Color(red: 0.71, green: 0.33, blue: 0.16)
    static let yellow = Color(red: 1.0, green: 0.80, blue: 0.0)
    static let clay = Color(red: 0.44, green: 0.39, blue: 0.33)
    static let page = Color(red: 0.98, green: 0.96, blue: 0.925)
    static let card = Color(red: 1.0, green: 0.992, blue: 0.973)
    static let ink = Color(red: 0.13, green: 0.10, blue: 0.08)
    static let soft = Color(red: 0.36, green: 0.32, blue: 0.27)
    static let line = Color(red: 0.86, green: 0.81, blue: 0.73)
    static let grey = Color(red: 0.95, green: 0.91, blue: 0.85)
    static let night = Color(red: 0.086, green: 0.051, blue: 0.027)   // the dark fade under white words on a photo
    static let barRoom: CGFloat = 120
}

// A text box in the app's own look: white on the warm page, a soft line and round corners.
struct WarmField: ViewModifier {
    func body(content: Content) -> some View {
        content
            .textFieldStyle(.plain)
            .font(.body)
            .foregroundColor(Look.ink)
            .padding(.vertical, 11).padding(.horizontal, 12)
            .frame(minHeight: 44)
            .background(Color.white)
            .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 10, style: .continuous).stroke(Look.line, lineWidth: 1))
    }
}

// A row that holds a date or a choice, so it sits in a box like the text boxes around it.
struct WarmRow: ViewModifier {
    func body(content: Content) -> some View {
        content
            .foregroundColor(Look.ink)
            .padding(.vertical, 6).padding(.horizontal, 12)
            .frame(minHeight: 44)
            .background(Color.white)
            .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 10, style: .continuous).stroke(Look.line, lineWidth: 1))
    }
}

extension View {
    func warmField() -> some View { modifier(WarmField()) }
    func warmRow() -> some View { modifier(WarmRow()) }
    // A Done key above the keyboard. The number pad has no return key, so without it the keyboard can't be put away.
    func keyboardDone() -> some View {
        toolbar {
            ToolbarItemGroup(placement: .keyboard) {
                Spacer()
                Button("Done") { UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil) }
                    .buttonStyle(SoftButton())
            }
        }
    }
}

extension Look {
    // The two-or-three way switch at the top of a list, in the app's colours instead of the system grey.
    static func dressSwitches() {
        let bar = UISegmentedControl.appearance()
        bar.backgroundColor = UIColor(red: 0.95, green: 0.91, blue: 0.85, alpha: 1)
        bar.selectedSegmentTintColor = UIColor(red: 0.71, green: 0.33, blue: 0.16, alpha: 1)
        bar.setTitleTextAttributes([.foregroundColor: UIColor.white, .font: UIFont.systemFont(ofSize: 14, weight: .semibold)], for: .selected)
        bar.setTitleTextAttributes([.foregroundColor: UIColor(red: 0.13, green: 0.10, blue: 0.08, alpha: 1), .font: UIFont.systemFont(ofSize: 14, weight: .medium)], for: .normal)
    }
}

// The main button.
struct MainButton: ButtonStyle {
    var color: Color = Look.green
    var words: Color = .white
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.headline)
            .foregroundColor(words)
            .padding(.vertical, 12).padding(.horizontal, 18)
            .frame(minHeight: 46)
            .background(
                ZStack {
                    color
                    LinearGradient(colors: [Color.white.opacity(0.30), Color.white.opacity(0.0), Color.black.opacity(0.10)], startPoint: .top, endPoint: .bottom)
                }
                .opacity(configuration.isPressed ? 0.8 : 1)
            )
            .clipShape(Capsule())
            .overlay(Capsule().stroke(Color.white.opacity(0.35), lineWidth: 1).padding(1))
            .shadow(color: color.opacity(configuration.isPressed ? 0 : 0.35), radius: 0, y: configuration.isPressed ? 0 : 3)
            .offset(y: configuration.isPressed ? 3 : 0)
            .animation(.easeOut(duration: 0.12), value: configuration.isPressed)
    }
}

// A quieter filled button for second choices.
struct SoftButton: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.subheadline.weight(.semibold))
            .foregroundColor(Look.ink)
            .padding(.vertical, 9).padding(.horizontal, 14)
            .background(Look.grey.opacity(configuration.isPressed ? 0.7 : 1))
            .clipShape(Capsule())
            .scaleEffect(configuration.isPressed ? 0.95 : 1)
            .animation(.easeOut(duration: 0.12), value: configuration.isPressed)
    }
}

// Stands in for a feed card that is still finding out whether it has something to show. It takes no room.
// An empty view never appears, so without this the card's loading would never start.
struct CardWait: View {
    var body: some View { Color.clear.frame(height: 0).padding(.bottom, -12).accessibilityHidden(true) }
}

// A white card.
struct Card<Content: View>: View {
    let content: Content
    init(@ViewBuilder content: () -> Content) { self.content = content() }
    var body: some View {
        VStack(alignment: .leading, spacing: 8) { content }
            .padding(14)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Look.card)
            .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous).stroke(Look.line.opacity(0.9), lineWidth: 1))
            .shadow(color: .black.opacity(0.06), radius: 6, y: 3)
    }
}

// A small coloured square with a picture in it.
struct Chip: View {
    let symbol: String
    let color: Color
    var size: CGFloat = 34
    var body: some View {
        Image(systemName: symbol)
            .font(.system(size: size * 0.5, weight: .semibold))
            .foregroundColor(Look.ink)
            .frame(width: size, height: size)
            .background(Look.grey)
            .clipShape(RoundedRectangle(cornerRadius: size * 0.28, style: .continuous))
    }
}

// A small label, like "For sale" or "Traffic".
struct Tag: View {
    let words: String
    var symbol: String? = nil
    var color: Color = Look.green
    var body: some View {
        HStack(spacing: 4) {
            if let symbol = symbol { Image(systemName: symbol).font(.system(size: 10, weight: .bold)) }
            Text(verbatim: Spanish.say(words).uppercased()).font(.system(size: 11, weight: .bold))
        }
        .foregroundColor(Look.ink)
        .padding(.vertical, 3).padding(.horizontal, 7)
        .background(Look.grey)
        .clipShape(RoundedRectangle(cornerRadius: 5, style: .continuous))
    }
}

// What a list shows while it loads, when it fails, or when it is empty.
struct ListNote: View {
    let symbol: String
    let words: String
    var retry: (() -> Void)? = nil
    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: symbol).font(.system(size: 34)).foregroundColor(Look.clay)
                .frame(width: 76, height: 76).background(Look.grey).clipShape(Circle())
            Text(words).font(.body).foregroundColor(Look.soft).multilineTextAlignment(.center)
            if let retry = retry { Button("Try again", action: retry).buttonStyle(MainButton()) }
        }
        .frame(maxWidth: .infinity)
        .padding(24)
    }
}

// A page with the app's background and a scrolling column of cards.
struct Page<Content: View>: View {
    let content: Content
    init(@ViewBuilder content: () -> Content) { self.content = content() }
    var body: some View {
        ScrollView {
            LazyVStack(alignment: .leading, spacing: 12) { content }
                .padding(.horizontal, 14).padding(.top, 12)
                .padding(.bottom, Look.barRoom)   // the last card must clear the bar along the bottom
        }
        .background(Look.page.ignoresSafeArea())
    }
}

// Running text with a clear gap between its paragraphs. Each line break in the words starts a new paragraph.
struct Paragraphs: View {
    let words: String
    var body: some View {
        let parts = words.components(separatedBy: "\n").map { $0.trimmingCharacters(in: .whitespaces) }.filter { !$0.isEmpty }
        VStack(alignment: .leading, spacing: 12) {
            ForEach(Array(parts.enumerated()), id: \.offset) { _, part in
                Text(part).font(.body).foregroundColor(Look.ink).lineSpacing(2)
                    .fixedSize(horizontal: false, vertical: true)
                    .textSelection(.enabled)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

// A picture from the web that simply is not shown when it cannot load.
struct WebPhoto: View {
    let url: URL
    var height: CGFloat = 180
    var body: some View {
        AsyncImage(url: url) { phase in
            switch phase {
            case .success(let image):
                image.resizable().scaledToFill().frame(maxWidth: .infinity).frame(height: height).clipped()
                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
            case .empty:
                RoundedRectangle(cornerRadius: 12, style: .continuous).fill(Look.line.opacity(0.5)).frame(height: height)
            default:
                EmptyView()
            }
        }
    }
}

// A filled pill that marks a card as something to tap. The whole card is the button; this shows where it leads.
struct Pill: View {
    let words: String
    var symbol: String? = nil
    var color: Color = Look.green
    var ink: Color = .white
    var body: some View {
        HStack(spacing: 5) {
            Text(words).font(.subheadline.weight(.semibold))
            if let symbol = symbol { Image(systemName: symbol).font(.caption.weight(.bold)) }
        }
        .foregroundColor(ink)
        .padding(.vertical, 6).padding(.horizontal, 12)
        .background(color)
        .clipShape(Capsule())
    }
}

// The coloured band at the top of each section, with its picture and a line about what is there.
struct Banner: View {
    let title: String
    let line: String
    let symbol: String
    let color: Color
    var photo = ""   // the name of a picture in the website's app-banners.json; empty means the plain coloured band
    @State private var sheen = false
    @State private var pic: BannerPhoto?

    var body: some View {
        if photo.isEmpty { band } else { picture }
    }

    // The same look as the website: a photo, a dark fade, and the name over it. Until the photo arrives the band's own colour shows.
    private var picture: some View {
        VStack(alignment: .leading, spacing: 3) {
            Text(title).font(.title2.weight(.heavy)).foregroundColor(.white)
            Text(line).font(.subheadline).foregroundColor(.white.opacity(0.94))
        }
        .fixedSize(horizontal: false, vertical: true)
        .padding(16)
        .frame(maxWidth: .infinity, minHeight: 164, alignment: .bottomLeading)
        .background {
            ZStack {
                LinearGradient(colors: [color, color.opacity(0.78)], startPoint: .topLeading, endPoint: .bottomTrailing)
                if let p = pic {
                    p.ground
                    Color.clear.overlay(alignment: p.side) {
                        AsyncImage(url: p.url, transaction: Transaction(animation: .easeOut(duration: 0.35))) { phase in
                            if let image = phase.image { image.resizable().scaledToFill() } else { Color.clear }
                        }
                        .scaleEffect(p.zoom, anchor: p.side == .center ? .center : .bottomLeading)
                        .offset(y: -p.up)
                    }
                }
                LinearGradient(stops: [.init(color: Look.night.opacity(0), location: 0.22), .init(color: Look.night.opacity(0.74), location: 0.66), .init(color: Look.night.opacity(0.92), location: 1)], startPoint: .top, endPoint: .bottom)
            }
            .accessibilityHidden(true)
            .allowsHitTesting(false)   // the photo is larger than the banner and must not catch taps meant for the buttons under it
        }
        .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
        .overlay(alignment: .topTrailing) {
            // Some photos may only be shown with the photographer's name beside them.
            if let p = pic, !p.by.isEmpty, let link = p.link {
                Link(destination: link) {
                    Text(verbatim: p.by).font(.system(size: 10, weight: .medium)).foregroundColor(.white)
                        .padding(.vertical, 4).padding(.horizontal, 9).background(Look.night.opacity(0.62)).clipShape(Capsule())
                }
                .padding(10)
            }
        }
        .shadow(color: Look.night.opacity(0.22), radius: 8, y: 5)
        .task { pic = await BannerPhoto.named(photo) }
    }

    private var band: some View {
        HStack(spacing: 12) {
            Image(systemName: symbol).font(.system(size: 24, weight: .bold)).foregroundColor(color)
                .frame(width: 50, height: 50).background(Color.white).clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
            VStack(alignment: .leading, spacing: 2) {
                Text(title).font(.title2.weight(.heavy)).foregroundColor(.white)
                Text(line).font(.subheadline).foregroundColor(.white.opacity(0.9))
            }
            Spacer(minLength: 0)
        }
        .padding(14)
        .background(alignment: .trailing) {
            Image(systemName: symbol).font(.system(size: 96, weight: .bold)).foregroundColor(.white.opacity(0.13)).rotationEffect(.degrees(-10)).offset(x: 18, y: 10)
        }
        .background(
            ZStack {
                LinearGradient(colors: [color, color.opacity(0.78)], startPoint: .topLeading, endPoint: .bottomTrailing)
                Circle().fill(Color.white.opacity(0.10)).frame(width: 150, height: 150).offset(x: -120, y: -50)
                Circle().fill(Color.black.opacity(0.08)).frame(width: 110, height: 110).offset(x: 60, y: 60)
                LinearGradient(colors: [.clear, Color.white.opacity(0.28), .clear], startPoint: .leading, endPoint: .trailing)
                    .frame(width: 90).rotationEffect(.degrees(18)).offset(x: sheen ? 320 : -320)
            }
        )
        .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
        .shadow(color: color.opacity(0.35), radius: 8, y: 5)
        .onAppear { withAnimation(.easeInOut(duration: 1.1).delay(0.25)) { sheen = true } }
    }
}

// A banner picture. The list lives on the website, so a photo can be changed there without a new version of the app.
struct BannerPhoto {
    let url: URL
    var by = ""          // the credit line, where the photo's license asks for one
    var link: URL?
    var side = Alignment.center
    var zoom: CGFloat = 1
    var up: CGFloat = 0
    var ground = Color.clear

    @MainActor private static var list: [String: BannerPhoto] = [:]

    @MainActor static func named(_ name: String) async -> BannerPhoto? {
        if let hit = list[name] { return hit }
        guard let at = URL(string: Site.base.absoluteString + "/app-banners.json"), let (data, _) = try? await URLSession.shared.data(from: at),
              let rows = try? JSONSerialization.jsonObject(with: data) as? [String: [String: Any]] else { return nil }
        for (key, row) in rows {
            guard let src = row["src"] as? String, let url = URL(string: src, relativeTo: Site.base)?.absoluteURL, url.scheme == "https" else { continue }
            var p = BannerPhoto(url: url)
            p.by = row["by"] as? String ?? ""
            p.link = URL(string: row["link"] as? String ?? "")
            switch row["side"] as? String ?? "" {
            case "top": p.side = .top
            case "bottom": p.side = .bottomLeading
            default: p.side = .center
            }
            p.zoom = CGFloat(min(3, max(1, row["zoom"] as? Double ?? 1)))
            p.up = CGFloat(min(120, max(0, row["up"] as? Double ?? 0)))
            if row["dark"] as? Bool == true { p.ground = Look.night }
            list[key] = p
        }
        return list[name]
    }
}

// A picture with words on it, used wherever a screen is split into parts. The pictures live on the website, so they match it.
struct PicTile: View {
    let words: String
    let photo: String   // a path under /img on the website, without ".webp"
    var chosen = false
    var height: CGFloat = 74
    var body: some View {
        ZStack(alignment: .bottomLeading) {
            Color(red: 0.17, green: 0.13, blue: 0.10)
            GeometryReader { box in
                AsyncImage(url: URL(string: Site.base.absoluteString + "/img/" + photo + ".webp")) { phase in
                    if let image = phase.image {
                        image.resizable().scaledToFill().frame(width: box.size.width, height: box.size.height).clipped()
                    }
                }
            }
            LinearGradient(colors: [Color.black.opacity(0.85), Color.black.opacity(0.08)], startPoint: .bottom, endPoint: .top)
            Text(words).font(.footnote.weight(.bold)).foregroundColor(.white).lineLimit(2).multilineTextAlignment(.leading)
                .padding(.horizontal, 9).padding(.bottom, 7)
        }
        .frame(maxWidth: .infinity)
        .frame(height: height)
        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous).stroke(Color(red: 0.71, green: 0.33, blue: 0.16), lineWidth: chosen ? 3 : 0))
        .contentShape(Rectangle())
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text(words))
        .accessibilityAddTraits(chosen ? .isSelected : [])
    }
}

// A filled choice chip, used for filters. The chosen one is solid; the rest are a light fill.
struct ChoiceChip: View {
    let words: String
    var symbol: String? = nil
    var color: Color = Look.green
    let chosen: Bool
    let action: () -> Void
    var body: some View {
        Button { Haptic.tap(); withAnimation(.easeInOut(duration: 0.2)) { action() } } label: {
            HStack(spacing: 5) {
                if let symbol = symbol { Image(systemName: symbol).font(.caption.weight(.bold)) }
                Text(words).font(.subheadline.weight(.semibold))
            }
            .foregroundColor(chosen ? .white : Look.ink)
            .padding(.vertical, 8).padding(.horizontal, 13)
            .background(chosen ? Look.green : Look.grey)
            .clipShape(Capsule())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(chosen ? .isSelected : [])
    }
}

// A heading for a group of cards.
struct SectionTitle: View {
    let words: String
    var body: some View {
        Text(words).font(.title3.weight(.bold)).foregroundColor(Look.green).padding(.top, 4)
    }
}

// How a card or tile reacts to a finger: it sinks a little and springs back.
struct PressStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.97 : 1)
            .opacity(configuration.isPressed ? 0.88 : 1)
            .animation(.spring(response: 0.25, dampingFraction: 0.7), value: configuration.isPressed)
    }
}

// A small tap you can feel.
enum Haptic {
    static func tap() { UIImpactFeedbackGenerator(style: .light).impactOccurred() }
    static func done() { UINotificationFeedbackGenerator().notificationOccurred(.success) }
}

// Cards rise into place one after another the first time a list shows.
struct RiseIn: ViewModifier {
    let order: Int
    @State private var shown = false
    func body(content: Content) -> some View {
        content
            .opacity(shown ? 1 : 0)
            .offset(y: shown ? 0 : 14)
            .onAppear {
                if shown { return }
                withAnimation(.easeOut(duration: 0.35).delay(Double(min(order, 8)) * 0.05)) { shown = true }
            }
    }
}
extension View {
    func riseIn(_ order: Int = 0) -> some View { modifier(RiseIn(order: order)) }
}

// Grey cards with a moving sheen, shown while a list loads.
struct LoadingCards: View {
    var count = 4
    @State private var slide = false
    var body: some View {
        VStack(spacing: 12) {
            ForEach(0..<count, id: \.self) { _ in
                VStack(alignment: .leading, spacing: 10) {
                    RoundedRectangle(cornerRadius: 5).fill(Look.line).frame(width: 90, height: 14)
                    RoundedRectangle(cornerRadius: 5).fill(Look.line).frame(height: 16)
                    RoundedRectangle(cornerRadius: 5).fill(Look.line).frame(width: 200, height: 12)
                }
                .padding(14)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Color.white)
                .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
            }
        }
        .overlay(
            LinearGradient(colors: [.clear, Color.white.opacity(0.7), .clear], startPoint: .leading, endPoint: .trailing)
                .frame(width: 140)
                .offset(x: slide ? 260 : -260)
                .blendMode(.plusLighter)
                .allowsHitTesting(false)
        )
        .clipped()
        .onAppear { withAnimation(.linear(duration: 1.2).repeatForever(autoreverses: false)) { slide = true } }
        .accessibilityLabel("Loading")
    }
}

// Shown while the feed loads: the sun coming up over the valley, with a line that changes, then grey cards.
struct FeedLoader: View {
    @State private var up = false
    @State private var n = 0
    private let lines: [LocalizedStringKey] = ["Checking the roads", "Reading the local news", "Looking for lost pets", "Seeing what is for sale", "Asking the neighbors", "Checking the sky"]

    var body: some View {
        VStack(spacing: 12) {
            ZStack(alignment: .bottom) {
                LinearGradient(colors: [Color(red: 0.99, green: 0.82, blue: 0.55), Color(red: 0.95, green: 0.52, blue: 0.31)], startPoint: .top, endPoint: .bottom)
                Circle().fill(Color(red: 1.0, green: 0.94, blue: 0.66)).frame(width: 56, height: 56)
                    .shadow(color: Color(red: 1.0, green: 0.9, blue: 0.5).opacity(0.8), radius: 14)
                    .offset(y: up ? -52 : 20)
                Ellipse().fill(Color(red: 0.56, green: 0.30, blue: 0.20)).frame(width: 320, height: 80).offset(x: -90, y: 34)
                Ellipse().fill(Color(red: 0.42, green: 0.21, blue: 0.14)).frame(width: 360, height: 76).offset(x: 100, y: 42)
                Text(lines[n]).font(.subheadline.weight(.bold)).foregroundColor(.white).padding(.bottom, 9)
                    .id(n).transition(.opacity)
            }
            .frame(height: 130).frame(maxWidth: .infinity)
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
            LoadingCards(count: 2)
        }
        .onAppear { withAnimation(.easeInOut(duration: 2.4).repeatForever(autoreverses: true)) { up = true } }
        .task {
            while !Task.isCancelled {
                try? await Task.sleep(nanoseconds: 1_100_000_000)
                withAnimation(.easeInOut(duration: 0.3)) { n = (n + 1) % lines.count }
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Loading")
    }
}

// A Report button that asks twice, then says thank you. Used wherever a neighbor's words are shown.
struct ReportButton: View {
    let send: () async throws -> Void
    @State private var state = ""
    var body: some View {
        Button {
            if state == "" { state = "sure"; return }
            if state != "sure" { return }
            state = "sending"
            Task {
                do { try await send(); state = "done"; Haptic.done() } catch { state = "" }
            }
        } label: {
            HStack { Image(systemName: "flag.fill"); Text(state == "sure" ? "Tap again to report" : state == "done" ? "Reported. Thank you." : "Report") }
        }
        .buttonStyle(SoftButton())
        .disabled(state == "done" || state == "sending")
    }
}
