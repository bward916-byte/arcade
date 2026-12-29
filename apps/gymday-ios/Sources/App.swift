import SwiftUI

@main
struct GymDayApp: App {
    @StateObject private var log = Log()
    @StateObject private var shelf = Shelf()
    @Environment(\.scenePhase) private var phase

    init() {
        Backup.start()
        WatchLink.shared.start()
    }

    var body: some Scene {
        WindowGroup {
            Root()
                .environmentObject(log)
                .environmentObject(shelf)
                .preferredColorScheme(.dark)
        }
        .onChange(of: phase) { now in
            if now != .active { Backup.save() }
        }
    }
}

// Colors and shared pieces.
enum Look {
    static var page: Color { Era.on ? Era.night : Color(red: 0.06, green: 0.06, blue: 0.08) }
    static var card: Color { Era.on ? Color(red: 0.14, green: 0.07, blue: 0.24) : Color(red: 0.12, green: 0.12, blue: 0.15) }
    static var raised: Color { Era.on ? Color(red: 0.24, green: 0.13, blue: 0.40) : Color(red: 0.19, green: 0.19, blue: 0.23) }
    static var accent: Color { Era.on ? Era.pink : Color(red: 1.0, green: 0.42, blue: 0.21) }
    static var custom: Color { Era.on ? Era.purple : Color(red: 0.90, green: 0.30, blue: 0.62) }
    static var party: Color { Era.on ? Era.yellow : Color(red: 0.98, green: 0.78, blue: 0.16) }
    static let danger = Color(red: 0.80, green: 0.20, blue: 0.22)
    static let dim = Color.white.opacity(0.62)
}

extension Kind {
    var color: Color {
        if Era.on {
            switch self {
            case .arms: return Color(red: 1.0, green: 0.18, blue: 0.58)
            case .legs: return Color(red: 0.56, green: 0.24, blue: 1.0)
            case .upper: return Color(red: 1.0, green: 0.42, blue: 0.10)
            case .total: return Color(red: 0.0, green: 0.66, blue: 0.82)
            case .core: return Color(red: 0.08, green: 0.68, blue: 0.42)
            case .cardio: return Color(red: 1.0, green: 0.14, blue: 0.30)
            case .yoga: return Color(red: 0.26, green: 0.38, blue: 1.0)
            case .stretch: return Color(red: 0.90, green: 0.52, blue: 0.0)
            case .booty: return Color(red: 0.92, green: 0.12, blue: 0.82)
            case .aaa: return Color(red: 0.0, green: 0.56, blue: 1.0)
            case .cardioCore: return Color(red: 1.0, green: 0.30, blue: 0.0)
            case .flow: return Color(red: 0.78, green: 0.18, blue: 1.0)
            case .roll: return Color(red: 0.0, green: 0.62, blue: 0.62)
            }
        }
        switch self {
        case .arms: return Color(red: 1.0, green: 0.42, blue: 0.21)
        case .legs: return Color(red: 0.91, green: 0.25, blue: 0.42)
        case .upper: return Color(red: 0.96, green: 0.62, blue: 0.12)
        case .total: return Color(red: 0.62, green: 0.38, blue: 0.95)
        case .core: return Color(red: 0.18, green: 0.68, blue: 0.62)
        case .cardio: return Color(red: 0.92, green: 0.22, blue: 0.22)
        case .yoga: return Color(red: 0.27, green: 0.55, blue: 0.95)
        case .stretch: return Color(red: 0.32, green: 0.70, blue: 0.38)
        case .booty: return Color(red: 0.84, green: 0.26, blue: 0.74)
        case .aaa: return Color(red: 0.16, green: 0.58, blue: 0.86)
        case .cardioCore: return Color(red: 0.94, green: 0.32, blue: 0.14)
        case .flow: return Color(red: 0.72, green: 0.32, blue: 0.90)
        case .roll: return Color(red: 0.36, green: 0.52, blue: 0.62)
        }
    }

    // A two-tone wash of the day's color.
    var wash: LinearGradient {
        LinearGradient(colors: [color, Era.on ? Era.purple : color.opacity(0.62)], startPoint: .topLeading, endPoint: .bottomTrailing)
    }
}

extension Workout {
    var color: Color { isCustom ? Look.custom : kind.color }
}

// A solid button. Every action in the app uses one.
struct Filled: ButtonStyle {
    var color = Look.accent
    var tall = false

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: tall ? 20 : 17, weight: .bold, design: .rounded))
            // Always one line: the words shrink a little before they would ever wrap.
            .lineLimit(1)
            .minimumScaleFactor(0.6)
            .foregroundColor(.white)
            .frame(maxWidth: .infinity)
            .padding(.vertical, tall ? 18 : 14)
            .background(color.opacity(configuration.isPressed ? 0.7 : 1))
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
            .scaleEffect(configuration.isPressed ? 0.98 : 1)
    }
}

// For big cards that act as buttons: they sink a little when pressed.
struct Press: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.95 : 1)
            .brightness(configuration.isPressed ? -0.06 : 0)
            .animation(.spring(response: 0.25, dampingFraction: 0.7), value: configuration.isPressed)
    }
}

// A solid round button holding one symbol.
struct RoundIcon: View {
    let symbol: String
    var fill = Look.raised
    var size: CGFloat = 46
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: symbol)
                .font(.system(size: size * 0.37, weight: .bold))
                .foregroundColor(.white)
                .frame(width: size, height: size)
                .background(fill)
                .clipShape(Circle())
        }
    }
}

// A small picture of a move for lists.
struct Thumb: View {
    let name: String
    var weights = true

    var body: some View {
        Figure(motion: Moves.motion(for: name), weights: weights, phase: 1, top: Look.accent, prop: Moves.prop(for: name))
            .padding(3)
            .frame(width: 40, height: 40)
            .background(Look.raised)
            .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
    }
}

// Where a tap on the home screen leads.
enum Route: Hashable {
    case kind(Kind)
    case custom(UUID)
    case design(UUID?)
    case settings
    case challenge
}

struct Root: View {
    @EnvironmentObject var log: Log
    @EnvironmentObject var shelf: Shelf
    // Set by the build machine to open straight onto one screen for a picture.
    private let demo = UserDefaults.standard.string(forKey: "demo") ?? ""
    @AppStorage("eighties") private var eighties = false

    init() {
        let demo = UserDefaults.standard.string(forKey: "demo") ?? ""
        Stage.still = !demo.isEmpty
        // Picture names that start with "rad" are taken in the 80s.
        if demo.hasPrefix("rad") { Era.on = true }
        // "man" and "big" in front of a picture's name choose the partner for it.
        if !demo.isEmpty {
            UserDefaults.standard.set(demo.contains("man"), forKey: "partnerMan")
            UserDefaults.standard.set(demo.contains("big") ? 2 : 1, forKey: "partnerBuild")
        }
        if !demo.isEmpty {
            UserDefaults.standard.set(true, forKey: "bands")
            UserDefaults.standard.set(true, forKey: "sliders")
            UserDefaults.standard.set(true, forKey: "challengeOn")
            UserDefaults.standard.set(11, forKey: "challengeDone")
            UserDefaults.standard.set(["Banded Squat": [10, 10, 15, 15, 20, 15, 20, 25]], forKey: "lifts")
        }
    }

    private var shot: String {
        var name = demo
        for word in ["rad", "man", "big"] where name.hasPrefix(word) { name = String(name.dropFirst(word.count)) }
        return name
    }

    var body: some View {
        Group {
            switch shot {
            case "settings":
                NavigationStack { SettingsView() }
            case "progress":
                ScrollView { ProgressSection().padding(18) }.background(Look.page.ignoresSafeArea())
            case "plan":
                NavigationStack { PlanView(kind: .booty, customID: nil) }
            case "flow":
                NavigationStack { PlanView(kind: .flow, customID: nil) }
            case "challenge":
                NavigationStack { PlanView(kind: .total, customID: nil, challenge: true) }
            case "move":
                MoveSheet(target: Target(block: UUID(), index: 0, name: "Banded Squat"), color: Kind.booty.color, weights: true, canSwap: true, swap: {}, remove: {}, hide: {})
            case "player":
                PlayerView(workout: Builder.make(.legs, .short), demoStep: -2)
            case "timed":
                PlayerView(workout: Builder.make(.cardio, .short), demoStep: -3)
            case "fun":
                PlayerView(workout: Builder.make(.arms, .short, options: Options(funny: true)), demoStep: -4)
            case "done":
                PlayerView(workout: Builder.make(.arms, .medium), demoStep: -1)
            case "figures":
                FigureGallery()
            case "design":
                NavigationStack { DesignView(editing: Shelf.sample) }
            default:
                NavigationStack {
                    HomeView()
                        .navigationDestination(for: Route.self) { route in
                            switch route {
                            case .kind(let kind): PlanView(kind: kind, customID: nil)
                            case .custom(let id): PlanView(kind: .total, customID: id)
                            case .design(let id): DesignView(editing: shelf.find(id))
                            case .settings: SettingsView()
                            case .challenge: PlanView(kind: Challenge.plan(Challenge.next).kind ?? .roll, customID: nil, challenge: true)
                            }
                        }
                }
            }
        }
        .tint(Look.accent)
        .id(eighties)
        .onAppear {
            if !demo.isEmpty {
                log.fillForDemo()
                shelf.fillForDemo()
            }
        }
    }
}

struct HomeView: View {
    @EnvironmentObject var log: Log
    @EnvironmentObject var shelf: Shelf
    @AppStorage("simple") private var simple = false
    @AppStorage("challengeOn") private var challengeOn = false
    @AppStorage("challengeDone") private var challengeDone = 0
    @State private var lucky = [Kind.total, .booty, .aaa, .legs, .arms, .upper, .core, .cardioCore, .flow, .cardio].randomElement() ?? .total
    private let columns = [GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12)]

    var body: some View {
        let pick = Kind.today()
        ScrollView {
            VStack(alignment: .leading, spacing: 22) {
                HStack(alignment: .center) {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(Date().formatted(.dateTime.weekday(.wide).month(.wide).day()).uppercased())
                            .font(.system(size: 13, weight: .bold, design: .rounded))
                            .foregroundColor(Look.dim)
                        if Era.on {
                            Text("GYM DAY")
                                .font(.system(size: 42, weight: .black).italic())
                                .foregroundColor(.white)
                                .neon(Era.pink)
                            Text("TOTALLY TUBULAR EDITION")
                                .font(.system(size: 12, weight: .heavy).italic())
                                .foregroundColor(Era.cyan)
                                .neon(Era.cyan)
                        } else {
                            Text("Jami Fit")
                                .font(.system(size: 38, weight: .heavy, design: .rounded))
                        }
                    }
                    Spacer()
                    NavigationLink(value: Route.settings) {
                        Image(systemName: "gearshape.fill")
                            .font(.system(size: 19, weight: .bold))
                            .foregroundColor(.white)
                            .frame(width: 48, height: 48)
                            .background(Look.raised)
                            .clipShape(Circle())
                    }
                    .accessibilityLabel("Settings")
                }

                if !simple {
                    HStack(spacing: 12) {
                        stat("\(log.streak)", "day streak", "flame.fill")
                        stat("\(log.thisWeek)", "this week", "calendar")
                        stat("\(log.totalMinutes)", "minutes", "clock.fill")
                    }

                    week
                }

                // Today's pick.
                VStack(alignment: .leading, spacing: 14) {
                    HStack(alignment: .center) {
                        VStack(alignment: .leading, spacing: 6) {
                            Text(era("TODAY", "TODAY'S JAM"))
                                .font(.system(size: 13, weight: .heavy, design: .rounded))
                                .foregroundColor(.white.opacity(0.8))
                            Text(pick.title)
                                .font(.system(size: 32, weight: .heavy, design: .rounded))
                            Text(pick.blurb)
                                .font(.system(size: 16, weight: .medium))
                                .foregroundColor(.white.opacity(0.85))
                        }
                        Spacer()
                        Figure(motion: Moves.named(pick.signature), weights: true, bar: Color(white: 0.16), top: .white, pants: Color(white: 0.15))
                            .frame(width: 138, height: 138)
                    }
                    NavigationLink(value: Route.kind(pick)) {
                        Label(era("Start today's workout", "Let's jam!"), systemImage: "play.fill")
                    }
                    .buttonStyle(Filled(color: .black.opacity(0.35), tall: true))
                }
                .padding(20)
                .background(
                    ZStack {
                        pick.wash
                        Circle().fill(Color.white.opacity(0.10)).frame(width: 240, height: 240).offset(x: 120, y: -70)
                        Circle().fill(Color.black.opacity(0.10)).frame(width: 200, height: 200).offset(x: -150, y: 90)
                        if Era.on { Memphis(seed: 7) }
                    }
                )
                .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
                .plate(24)
                .shadow(color: pick.color.opacity(0.35), radius: 18, y: 8)

                challengeCard

                Text(era("Pick a workout", "Pick your jam"))
                    .font(.system(size: 22, weight: .heavy, design: .rounded))

                NavigationLink(value: Route.kind(lucky)) {
                    Label(era("Surprise me", "Spin the wheel"), systemImage: "dice.fill")
                }
                .buttonStyle(Filled(color: Look.raised, tall: true))

                ForEach(Array(Kind.groups.enumerated()), id: \.offset) { _, group in
                    VStack(alignment: .leading, spacing: 10) {
                        Text(group.0.uppercased())
                            .font(.system(size: 13, weight: .heavy, design: .rounded))
                            .foregroundColor(Look.dim)
                        LazyVGrid(columns: columns, spacing: 12) {
                            ForEach(group.1) { kind in
                                NavigationLink(value: Route.kind(kind)) { tile(kind) }
                                    .buttonStyle(Press())
                            }
                        }
                    }
                }

                Text(era("My workouts", "My mixtapes"))
                    .font(.system(size: 22, weight: .heavy, design: .rounded))

                ForEach(shelf.list) { custom in
                    NavigationLink(value: Route.custom(custom.id)) {
                        HStack(spacing: 14) {
                            Figure(motion: Moves.motion(for: custom.moves.first ?? ""), weights: true, bar: Color(white: 0.16), top: .white, pants: Color(white: 0.15))
                                .frame(width: 58, height: 58)
                            VStack(alignment: .leading, spacing: 3) {
                                Text(custom.name)
                                    .font(.system(size: 20, weight: .heavy, design: .rounded))
                                    .foregroundColor(.white)
                                Text("\(custom.moves.count) moves  ·  \(custom.rounds) \(custom.rounds == 1 ? "round" : "rounds")")
                                    .font(.system(size: 14, weight: .medium))
                                    .foregroundColor(.white.opacity(0.85))
                            }
                            Spacer()
                            Image(systemName: "play.fill").foregroundColor(.white)
                        }
                        .padding(14)
                        .background(LinearGradient(colors: [Look.custom, Look.custom.opacity(0.6)], startPoint: .leading, endPoint: .trailing))
                        .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
                    }
                    .buttonStyle(Press())
                }

                NavigationLink(value: Route.design(nil)) {
                    Label(era("Design a workout", "Make a mixtape"), systemImage: "plus")
                }
                .buttonStyle(Filled(color: Look.raised, tall: true))

                if !simple { ProgressSection() }

                if !simple && !log.entries.isEmpty {
                    Text(era("Done lately", "Recently rocked"))
                        .font(.system(size: 22, weight: .heavy, design: .rounded))
                    VStack(spacing: 0) {
                        ForEach(Array(log.entries.prefix(14).enumerated()), id: \.element.id) { i, entry in
                            if i > 0 { Divider().overlay(Color.white.opacity(0.08)) }
                            HStack(spacing: 12) {
                                Image(systemName: entry.name == nil ? entry.kind.symbol : "star.fill")
                                    .font(.system(size: 18, weight: .bold))
                                    .foregroundColor(.white)
                                    .frame(width: 40, height: 40)
                                    .background(entry.name == nil ? entry.kind.color : Look.custom)
                                    .clipShape(RoundedRectangle(cornerRadius: 11, style: .continuous))
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(entry.title).font(.system(size: 17, weight: .bold))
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
                    .plate(18)
                }
            }
            .padding(.horizontal, 18)
            .padding(.top, 8)
            .padding(.bottom, 30)
        }
        .background(
            ZStack(alignment: .top) {
                Look.page
                if Era.on {
                    Synthwave(horizon: 0.6)
                        .frame(height: 300)
                        .mask(LinearGradient(colors: [.black, .black, .clear], startPoint: .top, endPoint: .bottom))
                        .opacity(0.85)
                } else {
                    LinearGradient(colors: [pick.color.opacity(0.22), .clear], startPoint: .top, endPoint: .bottom).frame(height: 320)
                }
            }
            .ignoresSafeArea()
        )
        .toolbar(.hidden, for: .navigationBar)
    }

    // The 80-day challenge: where she is in it and what is up next.
    private var challengeCard: some View {
        let day = min(Challenge.days, challengeDone + 1)
        let plan = Challenge.plan(day)
        let finished = challengeDone >= Challenge.days
        let tint = Era.on ? Era.cyan : Look.party
        return VStack(alignment: .leading, spacing: 14) {
            HStack(spacing: 14) {
                ZStack {
                    Circle().stroke(Color.white.opacity(0.14), lineWidth: 8)
                    Circle().trim(from: 0, to: CGFloat(challengeOn ? challengeDone : 0) / CGFloat(Challenge.days))
                        .stroke(tint, style: StrokeStyle(lineWidth: 8, lineCap: .round))
                        .rotationEffect(.degrees(-90))
                    VStack(spacing: -2) {
                        Text("\(challengeOn ? challengeDone : 0)").font(.system(size: 22, weight: .heavy, design: .rounded))
                        Text("of 80").font(.system(size: 11, weight: .bold)).foregroundColor(Look.dim)
                    }
                }
                .frame(width: 74, height: 74)
                VStack(alignment: .leading, spacing: 4) {
                    Text(era("80-DAY CHALLENGE", "80 DAYS TO THE MAX"))
                        .font(.system(size: 13, weight: .heavy, design: .rounded))
                        .foregroundColor(tint)
                    if !challengeOn {
                        Text("Six workouts a week, three phases")
                            .font(.system(size: 19, weight: .heavy, design: .rounded))
                        Text("Each phase gets a little harder.")
                            .font(.system(size: 14, weight: .medium)).foregroundColor(Look.dim)
                    } else if finished {
                        Text(era("All 80 days done!", "80 days. Totally legendary."))
                            .font(.system(size: 21, weight: .heavy, design: .rounded))
                    } else {
                        Text("Day \(day): \(plan.kind?.title ?? "Rest day")")
                            .font(.system(size: 21, weight: .heavy, design: .rounded))
                            .lineLimit(1).minimumScaleFactor(0.7)
                        Text(plan.kind == nil ? "Phase \(plan.phase)  ·  Stretch or foam roll if you like" : "Phase \(plan.phase)  ·  \(plan.advanced ? "Advanced" : "Standard"), \(plan.length.title.lowercased())")
                            .font(.system(size: 14, weight: .medium)).foregroundColor(Look.dim)
                    }
                }
                Spacer(minLength: 0)
            }
            if !challengeOn {
                Button { challengeDone = 0; challengeOn = true } label: { Label("Start the challenge", systemImage: "flag.fill") }
                    .buttonStyle(Filled(color: Look.accent, tall: true))
            } else if finished {
                Button { challengeDone = 0 } label: { Label("Go again", systemImage: "arrow.counterclockwise") }
                    .buttonStyle(Filled(color: Look.accent, tall: true))
            } else if plan.kind == nil {
                Button { challengeDone = day } label: { Label("Rest day done", systemImage: "checkmark") }
                    .buttonStyle(Filled(color: Look.accent, tall: true))
            } else {
                NavigationLink(value: Route.challenge) { Label("Start day \(day)", systemImage: "play.fill") }
                    .buttonStyle(Filled(color: Look.accent, tall: true))
            }
        }
        .padding(18)
        .background(Look.card)
        .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
        .plate(24)
    }

    // This week at a glance: what each day is for, and which days are done.
    private var week: some View {
        let cal = Calendar.current
        let today = cal.startOfDay(for: Date())
        let start = cal.date(byAdding: .day, value: -(cal.component(.weekday, from: today) - 1), to: today) ?? today
        let days = (0..<7).compactMap { cal.date(byAdding: .day, value: $0, to: start) }
        return HStack(spacing: 6) {
            ForEach(days, id: \.self) { day in
                let kind = Kind.today(day)
                let done = log.did(on: day)
                let isToday = cal.isDate(day, inSameDayAs: today)
                VStack(spacing: 6) {
                    Text(day.formatted(.dateTime.weekday(.narrow)))
                        .font(.system(size: 12, weight: .heavy, design: .rounded))
                        .foregroundColor(isToday ? .white : Look.dim)
                    Image(systemName: done ? "checkmark" : kind.symbol)
                        .font(.system(size: 15, weight: .bold))
                        .foregroundColor(.white.opacity(done || isToday ? 1 : 0.55))
                        .frame(width: 38, height: 38)
                        .background(done ? kind.color : Look.raised)
                        .clipShape(Circle())
                        .overlay(Circle().stroke(isToday ? Color.white : Color.clear, lineWidth: 2))
                }
                .frame(maxWidth: .infinity)
                .accessibilityElement(children: .ignore)
                .accessibilityLabel("\(day.formatted(.dateTime.weekday(.wide))), \(kind.title)\(done ? ", done" : "")")
            }
        }
        .padding(.vertical, 12)
        .padding(.horizontal, 8)
        .background(Look.card.opacity(0.9))
        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
        .plate(18)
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
        .background(Look.card.opacity(0.9))
        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
        .plate(18)
    }

    private func tile(_ kind: Kind) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Spacer()
                Figure(motion: Moves.named(kind.signature), weights: true, bar: Color(white: 0.16), top: .white, pants: Color(white: 0.15))
                    .frame(width: 96, height: 96)
            }
            Text(kind.title)
                .font(.system(size: 20, weight: .heavy, design: .rounded))
                .foregroundColor(.white)
            Text(kind.blurb)
                .font(.system(size: 13, weight: .medium))
                .foregroundColor(.white.opacity(0.85))
                .lineLimit(1)
                .minimumScaleFactor(0.8)
        }
        .frame(maxWidth: .infinity, alignment: .topLeading)
        .padding(14)
        .background(
            ZStack {
                kind.wash
                Circle().fill(Color.white.opacity(0.12)).frame(width: 130, height: 130).offset(x: 50, y: -45)
                if Era.on { Memphis(seed: kind.rawValue.count + kind.title.count * 3) }
            }
        )
        .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
        .plate(20)
        .shadow(color: kind.color.opacity(Era.on ? 0.55 : 0.25), radius: Era.on ? 12 : 8, y: 4)
    }
}

// The workout laid out before starting: length, the blocks, shuffle and start.
struct PlanView: View {
    let kind: Kind
    let customID: UUID?
    var challenge = false
    @AppStorage("length") private var lengthRaw = Length.medium.rawValue
    @AppStorage("funny") private var funny = true
    @AppStorage("advanced") private var advanced = false
    @AppStorage("simple") private var simple = false
    @State private var workout: Workout?
    @State private var playing: Workout?
    @State private var target: Target?
    @EnvironmentObject var log: Log
    @EnvironmentObject var shelf: Shelf
    @Environment(\.dismiss) private var dismiss

    private var length: Length { challenge ? Challenge.plan(Challenge.next).length : (Length(rawValue: lengthRaw) ?? .medium) }
    // The saved choices, with the level set by the challenge when this is a challenge day.
    private var opts: Options {
        var o = Options.saved
        if challenge { o.advanced = Challenge.plan(Challenge.next).advanced }
        return o
    }
    private var custom: CustomWorkout? { shelf.find(customID) }
    private var color: Color { customID == nil ? kind.color : Look.custom }
    private var canSurprise: Bool { customID != nil || !kind.isFlow }
    private var badge: Motion {
        if let custom { return Moves.motion(for: custom.moves.first ?? "") }
        return Moves.named(kind.signature)
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                HStack(spacing: 14) {
                    Figure(motion: badge, weights: true, bar: Color(white: 0.16), top: .white, pants: Color(white: 0.15))
                        .padding(6)
                        .frame(width: 76, height: 76)
                        .background(LinearGradient(colors: [color, color.opacity(0.62)], startPoint: .topLeading, endPoint: .bottomTrailing))
                        .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
                    VStack(alignment: .leading, spacing: 3) {
                        Text(custom?.name ?? kind.title)
                            .font(.system(size: 30, weight: .heavy, design: .rounded))
                            .lineLimit(2).minimumScaleFactor(0.7)
                        Text(customID == nil ? kind.blurb : "Your own design")
                            .font(.system(size: 15, weight: .medium)).foregroundColor(Look.dim)
                    }
                }

                if let w = workout {
                    HStack(spacing: 8) {
                        chip("clock.fill", "\(w.minutes) min")
                        chip("list.bullet", "\(w.moveCount) sets")
                        chip(w.usesWeights ? "dumbbell.fill" : "figure.walk", customID == nil ? kind.needs : "Your mix")
                    }
                }

                if challenge {
                    HStack(spacing: 10) {
                        Image(systemName: "flag.fill").foregroundColor(Look.party)
                        Text("Day \(Challenge.next) of \(Challenge.days)  ·  Phase \(Challenge.phase(Challenge.next))")
                            .font(.system(size: 16, weight: .heavy, design: .rounded))
                        Spacer()
                    }
                    .padding(14)
                    .background(Look.card)
                    .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                    .plate(16)
                }

                if customID == nil && !challenge {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Length")
                            .font(.system(size: 15, weight: .bold, design: .rounded))
                            .foregroundColor(Look.dim)
                        HStack(spacing: 8) {
                            ForEach(Length.allCases) { l in
                                Button(l.title) { lengthRaw = l.rawValue; build() }
                                    .buttonStyle(Filled(color: l == length ? color : Look.raised))
                            }
                        }
                    }
                }

                if !simple && customID == nil && !kind.isFlow && !challenge {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Level")
                            .font(.system(size: 15, weight: .bold, design: .rounded))
                            .foregroundColor(Look.dim)
                        HStack(spacing: 8) {
                            Button { advanced = false; build() } label: { Text("Standard") }
                                .buttonStyle(Filled(color: advanced ? Look.raised : color))
                            Button { advanced = true; build() } label: { Label("Advanced", systemImage: "flame.fill") }
                                .buttonStyle(Filled(color: advanced ? color : Look.raised))
                        }
                    }
                }

                if canSurprise && !simple {
                    VStack(alignment: .leading, spacing: 8) {
                        HStack(spacing: 10) {
                            Label(era("Surprise moves", "Bonus party moves"), systemImage: "party.popper.fill")
                                .font(.system(size: 16, weight: .bold, design: .rounded))
                                .foregroundColor(funny ? color : Look.dim)
                            Spacer(minLength: 0)
                            Toggle(era("Surprise moves", "Bonus party moves"), isOn: Binding(get: { funny }, set: { funny = $0; refresh() }))
                                .labelsHidden()
                                .tint(color)
                        }
                        if funny, let w = workout, w.surprises > 0 {
                            Text("\(w.surprises) silly \(w.surprises == 1 ? "move is" : "moves are") hidden in this one. No peeking.")
                                .font(.system(size: 14, weight: .medium)).foregroundColor(Look.dim)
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
                                        .foregroundColor(color)
                                }
                            }
                            .padding(.bottom, 8)
                            ForEach(Array(block.moves.enumerated()), id: \.offset) { i, move in
                                HStack(spacing: 12) {
                                    Thumb(name: move.name, weights: w.usesWeights)
                                    Text(move.name).font(.system(size: 16, weight: .medium))
                                    if move.hard {
                                        Image(systemName: "flame.fill").font(.system(size: 12, weight: .bold)).foregroundColor(Look.accent)
                                            .accessibilityLabel("Advanced move")
                                    }
                                    Spacer()
                                    Text(move.amount).font(.system(size: 15)).foregroundColor(Look.dim)
                                    RoundIcon(symbol: "ellipsis", fill: Look.raised, size: 34) {
                                        let editable = !simple && customID == nil && kind != .flow && !block.flow && block.title != "Warm-Up"
                                        target = Target(block: block.id, index: i, name: move.name, editable: editable)
                                    }
                                    .accessibilityLabel("More about \(move.name)")
                                }
                                .padding(.vertical, 5)
                            }
                        }
                        .padding(16)
                        .padding(.leading, 4)
                        .background(Look.card)
                        .overlay(alignment: .leading) { Rectangle().fill(block.flow || block.title == "Warm-Up" ? Color.white.opacity(0.25) : color).frame(width: 5) }
                        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                    }
                }
            }
            .padding(.horizontal, 18)
            .padding(.top, 6)
            .padding(.bottom, 20)
        }
        .background(
            ZStack(alignment: .top) {
                Look.page
                LinearGradient(colors: [color.opacity(0.25), .clear], startPoint: .top, endPoint: .bottom).frame(height: 300)
            }
            .ignoresSafeArea()
        )
        .navigationBarTitleDisplayMode(.inline)
        .safeAreaInset(edge: .bottom) {
            HStack(spacing: 10) {
                if let id = customID {
                    NavigationLink(value: Route.design(id)) { Label("Edit", systemImage: "pencil") }
                        .buttonStyle(Filled(color: Look.raised, tall: true))
                        .frame(maxWidth: 130)
                } else if !kind.isFlow {
                    Button { build() } label: { Label(era("Shuffle", "Remix"), systemImage: "shuffle") }
                        .buttonStyle(Filled(color: Look.raised, tall: true))
                        .frame(maxWidth: 150)
                }
                Button {
                    var w = workout
                    w?.challengeDay = challenge ? Challenge.next : nil
                    playing = w
                } label: { Label(era("Start", "Hit it!"), systemImage: "play.fill") }
                    .buttonStyle(Filled(color: color, tall: true))
            }
            .padding(.horizontal, 18)
            .padding(.top, 10)
            .padding(.bottom, 8)
            .background(Look.page)
        }
        .onAppear {
            // A design that was deleted from the editor has nothing left to show.
            if customID != nil && custom == nil {
                dismiss()
            } else if workout == nil || customID != nil {
                build()
            }
        }
        .fullScreenCover(item: $playing) { item in
            PlayerView(workout: item).environmentObject(log).environmentObject(shelf)
        }
        .sheet(item: $target) { t in
            MoveSheet(
                target: t, color: color, weights: workout?.usesWeights ?? true, canSwap: !kind.isFlow,
                swap: { change { Builder.swap($0, block: t.block, move: t.index, length, opts) } },
                remove: { change { Builder.remove($0, block: t.block, move: t.index, length, opts) } },
                hide: {
                    Hidden.add(t.name)
                    change { kind.isFlow ? Builder.remove($0, block: t.block, move: t.index, length, opts) : Builder.swap($0, block: t.block, move: t.index, length, opts) }
                }
            )
        }
    }

    private func change(_ edit: (Workout) -> Workout) {
        guard let w = workout else { return }
        withAnimation(.easeInOut(duration: 0.2)) { workout = edit(w) }
    }

    // Same moves, with the surprises put in or taken out.
    private func refresh() {
        if customID == nil, let w = workout {
            workout = Builder.assemble(kind, w.blocks, length, opts)
        } else {
            build()
        }
    }

    private func chip(_ symbol: String, _ text: String) -> some View {
        HStack(spacing: 6) {
            Image(systemName: symbol).font(.system(size: 12, weight: .bold)).foregroundColor(color)
            Text(text).font(.system(size: 13, weight: .bold, design: .rounded)).lineLimit(1).minimumScaleFactor(0.8)
        }
        .padding(.horizontal, 12).padding(.vertical, 8)
        .frame(maxWidth: .infinity)
        .background(Look.card)
        .clipShape(Capsule())
    }

    private func build() {
        if let custom {
            workout = Builder.make(custom)
        } else if customID == nil {
            workout = Builder.make(kind, length, options: opts)
        }
    }
}

// The move a swap-or-remove choice is about.
struct Target: Identifiable {
    let id = UUID()
    let block: UUID
    let index: Int
    let name: String
    var editable = true
}

// A closer look at one move: how to do it, and buttons to swap, remove or hide it.
struct MoveSheet: View {
    let target: Target
    let color: Color
    let weights: Bool
    let canSwap: Bool
    let swap: () -> Void
    let remove: () -> Void
    let hide: () -> Void
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        let move = Library.find(target.name) ?? Library.warmup.first { $0.name == target.name }
        ScrollView {
            VStack(spacing: 14) {
                ZStack {
                    Circle().fill(RadialGradient(colors: [color.opacity(0.35), Color.white.opacity(0.04)], center: .center, startRadius: 4, endRadius: 100))
                    Mover(motion: Moves.motion(for: target.name), weights: weights, bar: Color(white: 0.78), top: color, prop: Moves.prop(for: target.name))
                        .padding(6)
                }
                .frame(width: 230, height: 230)
                Text(target.name)
                    .font(.system(size: 26, weight: .heavy, design: .rounded))
                    .multilineTextAlignment(.center)
                if let move {
                    Text(move.hard ? "\(move.amount)  ·  advanced" : move.amount)
                        .font(.system(size: 16, weight: .bold, design: .rounded)).foregroundColor(color)
                    Text(move.cue)
                        .font(.system(size: 17, weight: .medium))
                        .multilineTextAlignment(.center)
                        .foregroundColor(.white.opacity(0.9))
                }
                let lifts = Lifts.history(target.name)
                if let top = lifts.max(), let last = lifts.last {
                    // What she has lifted on this move, oldest to newest.
                    VStack(spacing: 8) {
                        HStack {
                            Text("Best \(top) lb").font(.system(size: 16, weight: .heavy, design: .rounded)).foregroundColor(color)
                            Spacer()
                            Text("Last \(last) lb").font(.system(size: 16, weight: .heavy, design: .rounded))
                        }
                        HStack(alignment: .bottom, spacing: 5) {
                            ForEach(Array(lifts.enumerated()), id: \.offset) { _, pounds in
                                RoundedRectangle(cornerRadius: 3, style: .continuous)
                                    .fill(pounds == top ? color : Color.white.opacity(0.3))
                                    .frame(height: max(6, 44 * CGFloat(pounds) / CGFloat(max(1, top))))
                            }
                        }
                        .frame(height: 44, alignment: .bottom)
                    }
                    .padding(14)
                    .background(Look.card)
                    .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                }
                if target.editable {
                    if canSwap {
                        Button { swap(); dismiss() } label: { Label("Swap for another move", systemImage: "arrow.triangle.2.circlepath") }
                            .buttonStyle(Filled(color: color))
                    }
                    Button { remove(); dismiss() } label: { Label("Remove from this workout", systemImage: "minus.circle.fill") }
                        .buttonStyle(Filled(color: Look.raised))
                    Button { hide(); dismiss() } label: { Label("Never show this move again", systemImage: "eye.slash.fill") }
                        .buttonStyle(Filled(color: Look.danger))
                }
                Button { dismiss() } label: { Text("Close") }
                    .buttonStyle(Filled(color: Look.raised))
            }
            .padding(20)
        }
        .background(Look.page.ignoresSafeArea())
        .presentationDetents([.medium, .large])
        .preferredColorScheme(.dark)
    }
}

// Putting together a workout of your own: a name, rounds, and moves picked from the lists.
struct DesignView: View {
    let editing: CustomWorkout?
    @EnvironmentObject var shelf: Shelf
    @Environment(\.dismiss) private var dismiss
    @State private var name = ""
    @State private var rounds = 3
    @State private var picked: [String] = []
    @State private var category = 0
    @State private var loaded = false
    @State private var confirming = false

    private var ready: Bool { !name.trimmingCharacters(in: .whitespaces).isEmpty && !picked.isEmpty }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                Text(editing == nil ? "Design a workout" : "Edit workout")
                    .font(.system(size: 30, weight: .heavy, design: .rounded))

                VStack(alignment: .leading, spacing: 8) {
                    heading("Name")
                    TextField("", text: $name)
                        .font(.system(size: 18, weight: .semibold))
                        .padding(14)
                        .background(Look.card)
                        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                        .plate(14)
                        .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous).stroke(Color.white.opacity(0.14), lineWidth: 1))
                        .submitLabel(.done)
                        .accessibilityLabel("Name")
                }

                VStack(alignment: .leading, spacing: 8) {
                    heading("Rounds")
                    HStack(spacing: 14) {
                        RoundIcon(symbol: "minus", fill: Look.raised) { rounds = max(1, rounds - 1) }
                            .accessibilityLabel("Fewer rounds")
                        Text("\(rounds)")
                            .font(.system(size: 30, weight: .heavy, design: .rounded))
                            .frame(minWidth: 40)
                        RoundIcon(symbol: "plus", fill: Look.custom) { rounds = min(6, rounds + 1) }
                            .accessibilityLabel("More rounds")
                        Text("Every move, in order, this many times.")
                            .font(.system(size: 14, weight: .medium)).foregroundColor(Look.dim)
                    }
                }

                VStack(alignment: .leading, spacing: 8) {
                    heading("Your moves (\(picked.count))")
                    if picked.isEmpty {
                        Text("Nothing yet. Add moves from the lists below.")
                            .font(.system(size: 15, weight: .medium)).foregroundColor(Look.dim)
                            .padding(16)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .background(Look.card)
                            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                            .plate(16)
                    } else {
                        VStack(spacing: 0) {
                            ForEach(Array(picked.enumerated()), id: \.offset) { i, move in
                                HStack(spacing: 10) {
                                    Thumb(name: move)
                                    Text(move).font(.system(size: 16, weight: .semibold))
                                    Spacer()
                                    if i > 0 {
                                        RoundIcon(symbol: "arrow.up", fill: Look.raised, size: 36) { picked.swapAt(i, i - 1) }
                                            .accessibilityLabel("Move \(move) up")
                                    }
                                    RoundIcon(symbol: "xmark", fill: Look.danger, size: 36) { picked.remove(at: i) }
                                        .accessibilityLabel("Remove \(move)")
                                }
                                .padding(.horizontal, 12).padding(.vertical, 7)
                            }
                        }
                        .background(Look.card)
                        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                        .plate(16)
                    }
                }

                VStack(alignment: .leading, spacing: 10) {
                    heading("Add moves")
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            ForEach(Array(Library.categories.enumerated()), id: \.offset) { i, item in
                                Button { category = i } label: {
                                    Text(item.0)
                                        .font(.system(size: 16, weight: .bold, design: .rounded))
                                        .foregroundColor(.white)
                                        .padding(.horizontal, 16).padding(.vertical, 12)
                                        .background(i == category ? Look.custom : Look.raised)
                                        .clipShape(Capsule())
                                }
                            }
                        }
                    }
                    VStack(spacing: 0) {
                        ForEach(Array(Library.categories[category].1.enumerated()), id: \.offset) { _, move in
                            HStack(spacing: 10) {
                                Thumb(name: move.name)
                                VStack(alignment: .leading, spacing: 1) {
                                    Text(move.name).font(.system(size: 16, weight: .semibold))
                                    Text(move.hard ? "\(move.amount)  ·  advanced" : move.amount).font(.system(size: 13)).foregroundColor(move.hard ? Look.accent : Look.dim)
                                }
                                Spacer()
                                RoundIcon(symbol: "plus", fill: Look.custom, size: 38) { picked.append(move.name) }
                                    .accessibilityLabel("Add \(move.name)")
                            }
                            .padding(.horizontal, 12).padding(.vertical, 7)
                        }
                    }
                    .background(Look.card)
                    .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                    .plate(16)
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
                if let editing {
                    Button { confirming = true } label: { Label("Delete", systemImage: "trash.fill") }
                        .buttonStyle(Filled(color: Look.danger, tall: true))
                        .frame(maxWidth: 140)
                }
                Button {
                    shelf.put(CustomWorkout(id: editing?.id ?? UUID(), name: name.trimmingCharacters(in: .whitespaces), moves: picked, rounds: rounds))
                    dismiss()
                } label: { Label("Save", systemImage: "checkmark") }
                    .buttonStyle(Filled(color: ready ? Look.custom : Look.raised, tall: true))
                    .disabled(!ready)
            }
            .padding(.horizontal, 18)
            .padding(.top, 10)
            .padding(.bottom, 8)
            .background(Look.page)
        }
        .confirmationDialog("Delete this workout?", isPresented: $confirming, titleVisibility: .visible) {
            Button("Delete", role: .destructive) {
                if let editing { shelf.remove(editing.id) }
                dismiss()
            }
            Button("Keep it", role: .cancel) {}
        }
        .onAppear {
            guard !loaded else { return }
            loaded = true
            if let editing {
                name = editing.name
                rounds = editing.rounds
                picked = editing.moves
            }
        }
    }

    private func heading(_ text: String) -> some View {
        Text(text)
            .font(.system(size: 15, weight: .bold, design: .rounded))
            .foregroundColor(Look.dim)
    }
}

// Badges earned and minutes per week.
struct ProgressSection: View {
    @EnvironmentObject var log: Log
    @EnvironmentObject var shelf: Shelf

    var body: some View {
        let badges = log.badges(designs: shelf.list.count)
        let weeks = log.weekly(8)
        let top = max(1, weeks.max() ?? 1)
        VStack(alignment: .leading, spacing: 22) {
            VStack(alignment: .leading, spacing: 10) {
                HStack {
                    Text("Badges").font(.system(size: 22, weight: .heavy, design: .rounded))
                    Spacer()
                    Text("\(badges.filter { $0.earned }.count) of \(badges.count)")
                        .font(.system(size: 15, weight: .bold, design: .rounded)).foregroundColor(Look.dim)
                }
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 10) {
                        ForEach(badges) { badge in
                            VStack(spacing: 6) {
                                Image(systemName: badge.earned ? badge.symbol : "lock.fill")
                                    .font(.system(size: 24, weight: .bold))
                                    .foregroundColor(.white.opacity(badge.earned ? 1 : 0.4))
                                    .frame(width: 62, height: 62)
                                    .background(
                                        badge.earned
                                            ? LinearGradient(colors: [Look.party, Look.accent], startPoint: .topLeading, endPoint: .bottomTrailing)
                                            : LinearGradient(colors: [Look.raised, Look.raised], startPoint: .top, endPoint: .bottom)
                                    )
                                    .clipShape(Circle())
                                    .shadow(color: badge.earned ? Look.party.opacity(0.45) : .clear, radius: 8)
                                Text(badge.title)
                                    .font(.system(size: 13, weight: .bold, design: .rounded))
                                    .foregroundColor(badge.earned ? .white : Look.dim)
                                Text(badge.detail)
                                    .font(.system(size: 11, weight: .medium))
                                    .foregroundColor(Look.dim)
                            }
                            .frame(width: 104)
                            .padding(.vertical, 12)
                            .background(Look.card)
                            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                            .plate(16)
                            .accessibilityElement(children: .ignore)
                            .accessibilityLabel("\(badge.title), \(badge.detail), \(badge.earned ? "earned" : "not yet earned")")
                        }
                    }
                }
            }

            VStack(alignment: .leading, spacing: 10) {
                Text("Minutes per week").font(.system(size: 22, weight: .heavy, design: .rounded))
                HStack(alignment: .bottom, spacing: 8) {
                    ForEach(Array(weeks.enumerated()), id: \.offset) { i, minutes in
                        VStack(spacing: 5) {
                            Text(minutes > 0 ? "\(minutes)" : " ")
                                .font(.system(size: 12, weight: .bold, design: .rounded))
                                .foregroundColor(Look.dim)
                            RoundedRectangle(cornerRadius: 6, style: .continuous)
                                .fill(i == weeks.count - 1
                                      ? LinearGradient(colors: [Look.party, Look.accent], startPoint: .top, endPoint: .bottom)
                                      : LinearGradient(colors: [Look.accent.opacity(0.75), Look.accent.opacity(0.4)], startPoint: .top, endPoint: .bottom))
                                .frame(height: max(4, 96 * CGFloat(minutes) / CGFloat(top)))
                            Text(i == weeks.count - 1 ? "Now" : "-\(weeks.count - 1 - i)w")
                                .font(.system(size: 11, weight: .semibold))
                                .foregroundColor(Look.dim)
                        }
                        .frame(maxWidth: .infinity)
                    }
                }
                .frame(height: 140, alignment: .bottom)
                .padding(14)
                .background(Look.card)
                .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                .plate(18)
            }
        }
    }
}

// The few switches the app has, all in one place.
struct SettingsView: View {
    @AppStorage("simple") private var simple = false
    @AppStorage("realistic") private var realistic = true
    @AppStorage("partnerMan") private var partnerMan = false
    @AppStorage("partnerBuild") private var partnerBuild = 1
    @AppStorage("voice") private var voice = true
    @AppStorage("funny") private var funny = true
    @AppStorage("cooldown") private var cooldown = false
    @AppStorage("rest") private var rest = 1
    @AppStorage("eighties") private var eighties = false
    @AppStorage("remind") private var remind = false
    @AppStorage("remindAt") private var remindAt = 8 * 60
    @AppStorage("health") private var health = false
    @AppStorage("bands") private var bands = false
    @AppStorage("sliders") private var sliders = false
    @State private var note = ""
    @State private var hiddenCount = Hidden.names.count
    @AppStorage("challengeOn") private var challengeOn = false
    @AppStorage("challengeDone") private var challengeDone = 0
    @State private var resetting = false
    @AppStorage("skin") private var skin = 0
    @AppStorage("hair") private var hair = 0

    // The reminder time as a clock time today.
    private var remindTime: Binding<Date> {
        Binding(
            get: { Calendar.current.date(bySettingHour: remindAt / 60, minute: remindAt % 60, second: 0, of: Date()) ?? Date() },
            set: { new in
                let parts = Calendar.current.dateComponents([.hour, .minute], from: new)
                remindAt = (parts.hour ?? 8) * 60 + (parts.minute ?? 0)
                if remind { Reminders.schedule(minutes: remindAt, rad: eighties) }
            }
        )
    }

    private func setReminder(_ on: Bool) {
        note = ""
        guard on else { remind = false; Reminders.cancel(); return }
        Reminders.ask { ok in
            remind = ok
            if ok { Reminders.schedule(minutes: remindAt, rad: eighties) } else { note = "Notifications are turned off for Jami Fit. Turn them on in the iPhone's Settings app, then try again." }
        }
    }

    private func setHealth(_ on: Bool) {
        note = ""
        guard on else { health = false; return }
        guard Health.available else { note = "Apple Health is not available on this device."; return }
        Health.ask { ok in
            health = ok
            if !ok { note = "Jami Fit could not get permission to save to Apple Health." }
        }
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 22) {
                Text("Settings")
                    .font(.system(size: 30, weight: .heavy, design: .rounded))

                row(era("80s mode", "80s mode. Like, totally."), "Leg warmers, neon, a headband and the lingo to match.",
                    ["On", "Off"], eighties ? 0 : 1) { on in
                    Era.on = on == 0
                    eighties = on == 0
                    if remind { Reminders.schedule(minutes: remindAt, rad: on == 0) }
                }
                VStack(alignment: .leading, spacing: 10) {
                    Text("Partner's look").font(.system(size: 18, weight: .heavy, design: .rounded))
                    HStack(spacing: 14) {
                        Mover(motion: Moves.named("curl"), weights: true, bar: Color(white: 0.78))
                            .frame(width: 104, height: 130)
                            .id(skin * 10 + hair)
                        VStack(alignment: .leading, spacing: 10) {
                            Text("Skin").font(.system(size: 14, weight: .bold, design: .rounded)).foregroundColor(Look.dim)
                            HStack(spacing: 8) {
                                ForEach(Array(Avatar.skins.enumerated()), id: \.offset) { i, color in
                                    Button { Avatar.skin = i; skin = i } label: {
                                        Circle().fill(color).frame(width: 38, height: 38)
                                            .overlay(Circle().stroke(Color.white, lineWidth: i == skin ? 3 : 0))
                                    }
                                    .accessibilityLabel("Skin tone \(i + 1)")
                                }
                            }
                            Text("Hair").font(.system(size: 14, weight: .bold, design: .rounded)).foregroundColor(Look.dim)
                            HStack(spacing: 8) {
                                ForEach(Array(Avatar.hairs.enumerated()), id: \.offset) { i, color in
                                    Button { Avatar.hair = i; hair = i } label: {
                                        Circle().fill(color).frame(width: 32, height: 32)
                                            .overlay(Circle().stroke(Color.white, lineWidth: i == hair ? 3 : 0))
                                    }
                                    .accessibilityLabel("Hair color \(i + 1)")
                                }
                            }
                        }
                    }
                }
                .padding(16)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Look.card)
                .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                .plate(18)
                Group {
                    row("Figure", "Realistic is a 3D person. Drawn is the flat cartoon, with loops, sliders and rollers shown.",
                        ["Realistic", "Drawn"], realistic ? 0 : 1) { realistic = $0 == 0 }
                    if realistic {
                        row("Workout partner", "Who does the moves with you.",
                            ["Woman", "Man"], partnerMan ? 1 : 0) { partnerMan = $0 == 1 }
                        row("Partner's build", "Skin and hair are picked above, under Partner's look.",
                            Partner.builds, partnerBuild) { partnerBuild = $0 }
                    }
                    row("Simple mode", "Just pick a workout and go. Hides levels, swapping, weights, badges and stats.",
                        ["On", "Off"], simple ? 0 : 1) { simple = $0 == 0 }
                }
                row("Voice coach", "Calls out each move and counts you in.",
                    ["On", "Off"], voice ? 0 : 1) { voice = $0 == 0 }
                row("Surprise moves", "A few silly ones hidden in each workout.",
                    ["On", "Off"], funny ? 0 : 1) { funny = $0 == 0 }
                row("Cool-down stretch", "Two minutes of easy stretches at the end.",
                    ["On", "Off"], cooldown ? 0 : 1) { cooldown = $0 == 0 }
                row("Rest between moves", "How long to catch your breath.",
                    ["Short", "Normal", "Long"], rest) { rest = $0 }
                row("Resistance loops", "Adds banded moves to the mix.",
                    ["I have them", "No"], bands ? 0 : 1) { bands = $0 == 0 }
                row("Sliders", "Adds sliding lunges, tucks and climbers.",
                    ["I have them", "No"], sliders ? 0 : 1) { sliders = $0 == 0 }
                VStack(alignment: .leading, spacing: 8) {
                    Text("Hidden moves").font(.system(size: 18, weight: .heavy, design: .rounded))
                    Text(hiddenCount == 0 ? "None. Use the three dots beside a move to hide one for good." : "\(hiddenCount) \(hiddenCount == 1 ? "move is" : "moves are") hidden from every workout.")
                        .font(.system(size: 14, weight: .medium)).foregroundColor(Look.dim)
                    if hiddenCount > 0 {
                        Button { Hidden.clear(); hiddenCount = 0 } label: { Label("Bring them all back", systemImage: "arrow.uturn.backward") }
                            .buttonStyle(Filled(color: Look.accent))
                    }
                }
                .padding(16)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Look.card)
                .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                .plate(18)
                if challengeOn {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("80-Day Challenge").font(.system(size: 18, weight: .heavy, design: .rounded))
                        Text("\(challengeDone) of 80 days done.")
                            .font(.system(size: 14, weight: .medium)).foregroundColor(Look.dim)
                        Button { resetting = true } label: { Label("Stop and reset the challenge", systemImage: "arrow.counterclockwise") }
                            .buttonStyle(Filled(color: Look.danger))
                    }
                    .padding(16)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(Look.card)
                    .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                    .plate(18)
                    .confirmationDialog("Reset the 80-day challenge?", isPresented: $resetting, titleVisibility: .visible) {
                        Button("Reset", role: .destructive) { challengeDone = 0; challengeOn = false }
                        Button("Keep going", role: .cancel) {}
                    }
                }
                row("Daily reminder", "A nudge each day that names the day's workout.",
                    ["On", "Off"], remind ? 0 : 1) { setReminder($0 == 0) }
                if remind {
                    HStack {
                        Text("Reminder time").font(.system(size: 18, weight: .heavy, design: .rounded))
                        Spacer()
                        DatePicker("Reminder time", selection: remindTime, displayedComponents: .hourAndMinute)
                            .labelsHidden()
                    }
                    .padding(16)
                    .background(Look.card)
                    .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                    .plate(18)
                }
                row("Apple Health", "Saves each finished workout to the Health app.",
                    ["On", "Off"], health ? 0 : 1) { setHealth($0 == 0) }
                VStack(alignment: .leading, spacing: 8) {
                    Label("iCloud backup", systemImage: "checkmark.icloud.fill").font(.system(size: 18, weight: .heavy, design: .rounded))
                    Text("History, streak, weights and your own workouts are saved to iCloud on their own, and come back on a new phone or after a reinstall.")
                        .font(.system(size: 14, weight: .medium)).foregroundColor(Look.dim)
                }
                .padding(16)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Look.card)
                .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                .plate(18)
                if !note.isEmpty {
                    Text(note)
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundColor(Look.party)
                        .padding(.horizontal, 4)
                }
            }
            .padding(.horizontal, 18)
            .padding(.top, 6)
            .padding(.bottom, 30)
        }
        .background(Look.page.ignoresSafeArea())
        .navigationBarTitleDisplayMode(.inline)
    }

    private func row(_ title: String, _ detail: String, _ options: [String], _ selected: Int, pick: @escaping (Int) -> Void) -> some View {
        // A plain yes-or-no setting is a switch, with no words beside it. Anything else is a row of choices.
        let yesNo = options.count == 2 && (options[1] == "Off" || options[1] == "No")
        return VStack(alignment: .leading, spacing: 8) {
            if yesNo {
                HStack(alignment: .center, spacing: 12) {
                    VStack(alignment: .leading, spacing: 6) {
                        Text(title).font(.system(size: 18, weight: .heavy, design: .rounded))
                        Text(detail).font(.system(size: 14, weight: .medium)).foregroundColor(Look.dim)
                    }
                    Spacer(minLength: 0)
                    Toggle(title, isOn: Binding(get: { selected == 0 }, set: { pick($0 ? 0 : 1) }))
                        .labelsHidden()
                        .tint(Look.accent)
                }
            } else {
                Text(title).font(.system(size: 18, weight: .heavy, design: .rounded))
                Text(detail).font(.system(size: 14, weight: .medium)).foregroundColor(Look.dim)
                HStack(spacing: 8) {
                    ForEach(Array(options.enumerated()), id: \.offset) { i, name in
                        Button(name) { pick(i) }
                            .buttonStyle(Filled(color: i == selected ? Look.accent : Look.raised))
                            .accessibilityLabel("\(title): \(name)")
                    }
                }
            }
        }
        .padding(16)
        .background(Look.card)
        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
        .plate(18)
    }
}
