import SwiftUI

@main
struct GymDayApp: App {
    @StateObject private var log = Log()

    var body: some Scene {
        WindowGroup {
            Root()
                .environmentObject(log)
                .preferredColorScheme(.dark)
        }
    }
}

// Colors and shared pieces.
enum Look {
    static let page = Color(red: 0.06, green: 0.06, blue: 0.08)
    static let card = Color(red: 0.12, green: 0.12, blue: 0.15)
    static let raised = Color(red: 0.19, green: 0.19, blue: 0.23)
    static let accent = Color(red: 1.0, green: 0.42, blue: 0.21)
    static let dim = Color.white.opacity(0.62)
}

extension Kind {
    var color: Color {
        switch self {
        case .arms: return Color(red: 1.0, green: 0.42, blue: 0.21)
        case .legs: return Color(red: 0.91, green: 0.25, blue: 0.42)
        case .upper: return Color(red: 0.96, green: 0.62, blue: 0.12)
        case .total: return Color(red: 0.62, green: 0.38, blue: 0.95)
        case .core: return Color(red: 0.18, green: 0.68, blue: 0.62)
        case .cardio: return Color(red: 0.92, green: 0.22, blue: 0.22)
        case .yoga: return Color(red: 0.27, green: 0.55, blue: 0.95)
        case .stretch: return Color(red: 0.32, green: 0.70, blue: 0.38)
        }
    }
}

// A solid button. Every action in the app uses one.
struct Filled: ButtonStyle {
    var color = Look.accent
    var tall = false

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: tall ? 20 : 17, weight: .bold, design: .rounded))
            .foregroundColor(.white)
            .frame(maxWidth: .infinity)
            .padding(.vertical, tall ? 18 : 14)
            .background(color.opacity(configuration.isPressed ? 0.7 : 1))
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
            .scaleEffect(configuration.isPressed ? 0.98 : 1)
    }
}

struct Root: View {
    @EnvironmentObject var log: Log
    // Set by the build machine to open straight onto one screen for a picture.
    private let demo = UserDefaults.standard.string(forKey: "demo") ?? ""

    var body: some View {
        Group {
            switch demo {
            case "plan":
                NavigationStack { PlanView(kind: .legs) }
            case "player":
                PlayerView(workout: Builder.make(.cardio, .short), demoStep: 5)
            case "done":
                PlayerView(workout: Builder.make(.arms, .medium), demoStep: -1)
            default:
                NavigationStack {
                    HomeView()
                        .navigationDestination(for: Kind.self) { PlanView(kind: $0) }
                }
            }
        }
        .tint(Look.accent)
        .onAppear { if !demo.isEmpty { log.fillForDemo() } }
    }
}

struct HomeView: View {
    @EnvironmentObject var log: Log
    private let columns = [GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12)]

    var body: some View {
        let pick = Kind.today()
        ScrollView {
            VStack(alignment: .leading, spacing: 22) {
                VStack(alignment: .leading, spacing: 4) {
                    Text(Date().formatted(.dateTime.weekday(.wide).month(.wide).day()).uppercased())
                        .font(.system(size: 13, weight: .bold, design: .rounded))
                        .foregroundColor(Look.dim)
                    Text("Gym Day")
                        .font(.system(size: 38, weight: .heavy, design: .rounded))
                }

                HStack(spacing: 12) {
                    stat("\(log.streak)", "day streak", "flame.fill")
                    stat("\(log.thisWeek)", "this week", "calendar")
                    stat("\(log.totalMinutes)", "minutes", "clock.fill")
                }

                // Today's pick.
                VStack(alignment: .leading, spacing: 14) {
                    HStack(alignment: .top) {
                        VStack(alignment: .leading, spacing: 6) {
                            Text("TODAY")
                                .font(.system(size: 13, weight: .heavy, design: .rounded))
                                .foregroundColor(.white.opacity(0.8))
                            Text(pick.title)
                                .font(.system(size: 32, weight: .heavy, design: .rounded))
                            Text(pick.blurb)
                                .font(.system(size: 16, weight: .medium))
                                .foregroundColor(.white.opacity(0.85))
                        }
                        Spacer()
                        Image(systemName: pick.symbol)
                            .font(.system(size: 54, weight: .bold))
                            .foregroundColor(.white.opacity(0.9))
                    }
                    NavigationLink(value: pick) {
                        Label("Start today's workout", systemImage: "play.fill")
                    }
                    .buttonStyle(Filled(color: .black.opacity(0.35), tall: true))
                }
                .padding(20)
                .background(
                    LinearGradient(colors: [pick.color, pick.color.opacity(0.65)], startPoint: .topLeading, endPoint: .bottomTrailing)
                )
                .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))

                Text("Pick a workout")
                    .font(.system(size: 22, weight: .heavy, design: .rounded))

                LazyVGrid(columns: columns, spacing: 12) {
                    ForEach(Kind.allCases) { kind in
                        NavigationLink(value: kind) { tile(kind) }
                            .buttonStyle(.plain)
                    }
                }

                if !log.entries.isEmpty {
                    Text("Done lately")
                        .font(.system(size: 22, weight: .heavy, design: .rounded))
                    VStack(spacing: 0) {
                        ForEach(Array(log.entries.prefix(14).enumerated()), id: \.element.id) { i, entry in
                            if i > 0 { Divider().overlay(Color.white.opacity(0.08)) }
                            HStack(spacing: 12) {
                                Image(systemName: entry.kind.symbol)
                                    .font(.system(size: 18, weight: .bold))
                                    .foregroundColor(.white)
                                    .frame(width: 40, height: 40)
                                    .background(entry.kind.color)
                                    .clipShape(RoundedRectangle(cornerRadius: 11, style: .continuous))
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(entry.kind.title).font(.system(size: 17, weight: .bold))
                                    Text(entry.date.formatted(.dateTime.weekday(.abbreviated).month(.abbreviated).day()))
                                        .font(.system(size: 14)).foregroundColor(Look.dim)
                                }
                                Spacer()
                                Text("\(entry.minutes) min")
                                    .font(.system(size: 16, weight: .semibold, design: .rounded))
                                    .foregroundColor(Look.dim)
                            }
                            .padding(.horizontal, 14).padding(.vertical, 10)
                        }
                    }
                    .background(Look.card)
                    .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                }
            }
            .padding(.horizontal, 18)
            .padding(.top, 8)
            .padding(.bottom, 30)
        }
        .background(Look.page.ignoresSafeArea())
        .toolbar(.hidden, for: .navigationBar)
    }

    private func stat(_ value: String, _ label: String, _ symbol: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Image(systemName: symbol)
                .font(.system(size: 15, weight: .bold))
                .foregroundColor(Look.accent)
            Text(value).font(.system(size: 26, weight: .heavy, design: .rounded))
            Text(label).font(.system(size: 13, weight: .medium)).foregroundColor(Look.dim)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(14)
        .background(Look.card)
        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
    }

    private func tile(_ kind: Kind) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Image(systemName: kind.symbol)
                .font(.system(size: 30, weight: .bold))
                .foregroundColor(.white)
                .frame(height: 36)
            VStack(alignment: .leading, spacing: 2) {
                Text(kind.title)
                    .font(.system(size: 20, weight: .heavy, design: .rounded))
                    .foregroundColor(.white)
                Text(kind.blurb)
                    .font(.system(size: 13, weight: .medium))
                    .foregroundColor(.white.opacity(0.85))
                    .lineLimit(2)
                    .multilineTextAlignment(.leading)
            }
        }
        .frame(maxWidth: .infinity, minHeight: 112, alignment: .topLeading)
        .padding(16)
        .background(kind.color)
        .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
    }
}

// The workout laid out before starting: length, the blocks, shuffle and start.
struct PlanView: View {
    let kind: Kind
    @AppStorage("length") private var lengthRaw = Length.medium.rawValue
    @State private var workout: Workout?
    @State private var playing: Workout?
    @EnvironmentObject var log: Log

    private var length: Length { Length(rawValue: lengthRaw) ?? .medium }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                HStack(spacing: 14) {
                    Image(systemName: kind.symbol)
                        .font(.system(size: 30, weight: .bold))
                        .foregroundColor(.white)
                        .frame(width: 64, height: 64)
                        .background(kind.color)
                        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                    VStack(alignment: .leading, spacing: 3) {
                        Text(kind.title).font(.system(size: 30, weight: .heavy, design: .rounded))
                        if let w = workout {
                            Text("About \(w.minutes) min  ·  You need: \(kind.needs.lowercased())")
                                .font(.system(size: 15, weight: .medium)).foregroundColor(Look.dim)
                        }
                    }
                }

                VStack(alignment: .leading, spacing: 8) {
                    Text("Length")
                        .font(.system(size: 15, weight: .bold, design: .rounded))
                        .foregroundColor(Look.dim)
                    HStack(spacing: 8) {
                        ForEach(Length.allCases) { l in
                            Button(l.title) { lengthRaw = l.rawValue; build() }
                                .buttonStyle(Filled(color: l == length ? kind.color : Look.raised))
                        }
                    }
                }

                if let w = workout {
                    ForEach(w.blocks) { block in
                        VStack(alignment: .leading, spacing: 0) {
                            HStack {
                                Text(block.title).font(.system(size: 18, weight: .heavy, design: .rounded))
                                Spacer()
                                if block.rounds > 1 {
                                    Text("\(block.rounds) rounds")
                                        .font(.system(size: 14, weight: .bold, design: .rounded))
                                        .foregroundColor(kind.color)
                                }
                            }
                            .padding(.bottom, 8)
                            ForEach(Array(block.moves.enumerated()), id: \.offset) { _, move in
                                HStack {
                                    Text(move.name).font(.system(size: 16, weight: .medium))
                                    Spacer()
                                    Text(move.amount).font(.system(size: 15)).foregroundColor(Look.dim)
                                }
                                .padding(.vertical, 6)
                            }
                        }
                        .padding(16)
                        .background(Look.card)
                        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                    }
                }
            }
            .padding(.horizontal, 18)
            .padding(.top, 6)
            .padding(.bottom, 20)
        }
        .background(Look.page.ignoresSafeArea())
        .navigationBarTitleDisplayMode(.inline)
        .safeAreaInset(edge: .bottom) {
            HStack(spacing: 10) {
                if !kind.isFlow {
                    Button { build() } label: { Label("Shuffle", systemImage: "shuffle") }
                        .buttonStyle(Filled(color: Look.raised, tall: true))
                        .frame(maxWidth: 150)
                }
                Button { playing = workout } label: { Label("Start", systemImage: "play.fill") }
                    .buttonStyle(Filled(color: kind.color, tall: true))
            }
            .padding(.horizontal, 18)
            .padding(.top, 10)
            .padding(.bottom, 8)
            .background(Look.page)
        }
        .onAppear { if workout == nil { build() } }
        .fullScreenCover(item: $playing) { PlayerView(workout: $0).environmentObject(log) }
    }

    private func build() {
        workout = Builder.make(kind, length)
    }
}
