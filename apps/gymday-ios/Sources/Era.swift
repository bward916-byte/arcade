import SwiftUI

// The 80s switch. When it is on the colors go neon, the figure dresses for aerobics, and the words change.
enum Era {
    static var on = UserDefaults.standard.bool(forKey: "eighties")

    static let pink = Color(red: 1.0, green: 0.18, blue: 0.60)
    static let cyan = Color(red: 0.10, green: 0.85, blue: 0.95)
    static let yellow = Color(red: 1.0, green: 0.86, blue: 0.10)
    static let purple = Color(red: 0.50, green: 0.20, blue: 0.95)
    static let night = Color(red: 0.07, green: 0.03, blue: 0.14)
}

// Picks the plain wording or the 80s one.
func era(_ plain: String, _ rad: String) -> String {
    Era.on ? rad : plain
}

enum Lingo {
    static let praise = [
        "You crushed it.", "Sweat looks good on you.", "The couch can wait a little longer.",
        "That's how it's done.", "Strong today, stronger tomorrow.", "Somebody get this woman a trophy.",
        "Nothing can stop you now. Except maybe stairs tomorrow.",
    ]
    static let radPraise = [
        "Totally tubular, babe.", "That was bodacious to the max.", "Gnarly effort. Like, for sure.",
        "You are so choice right now.", "Radical. Go rewind a tape, you earned it.",
        "Feel that burn? That's, like, awesome.", "Wicked workout. Your leg warmers are smoking.",
        "Fresh! Somebody call the mall, a legend is coming.",
    ]
    static let half = ["Halfway there. ", "That's half. Keep it up. ", "Over the hump. "]
    static let radHalf = ["Halfway, dude. Feel the burn. ", "That's half. Totally awesome. ", "Like, halfway. No pain, no gain. "]
    static let last = ["Last one. ", "Final move. Finish strong. ", "This is the last one. Make it count. "]
    static let radLast = ["Last one. Go for it! ", "Final move. Make it radical. ", "One more, to the max! "]

    // What a step is called on screen.
    static func title(_ step: Step) -> String {
        guard Era.on else { return step.title }
        switch step.title {
        case "Rest": return "Take a Chill Pill"
        case "Get Ready": return "Get Pumped!"
        default: return step.title
        }
    }

    static func label(_ step: Step) -> String {
        guard Era.on else { return step.label }
        if step.fun { return "Party time! Bonus move" }
        if step.title == "Get Ready" { return "Kicking off in" }
        return step.label
    }
}

extension View {
    // A neon glow, only in the 80s.
    func neon(_ color: Color) -> some View {
        self.shadow(color: Era.on ? color.opacity(0.9) : .clear, radius: Era.on ? 7 : 0)
            .shadow(color: Era.on ? color.opacity(0.55) : .clear, radius: Era.on ? 16 : 0)
    }

    // A thin lit edge that lifts a card off the page.
    func plate(_ radius: CGFloat = 18) -> some View {
        overlay(
            RoundedRectangle(cornerRadius: radius, style: .continuous)
                .stroke(LinearGradient(colors: [Color.white.opacity(Era.on ? 0.45 : 0.16), Color.white.opacity(0.02)], startPoint: .top, endPoint: .bottom), lineWidth: 1)
        )
    }
}

// A sunset over a glowing grid that rolls toward you.
struct Synthwave: View {
    var horizon = 0.55

    var body: some View {
        TimelineView(.animation(minimumInterval: 1.0 / 30, paused: Stage.still)) { timeline in
            let time = timeline.date.timeIntervalSinceReferenceDate
            Canvas { context, size in
                let w = Double(size.width), h = Double(size.height)
                let hy = h * horizon
                let dusk = Color(red: 0.45, green: 0.08, blue: 0.50)

                context.fill(Path(CGRect(x: 0, y: 0, width: w, height: hy)),
                             with: .linearGradient(Gradient(colors: [Color(red: 0.08, green: 0.02, blue: 0.20), dusk, Color(red: 1.0, green: 0.30, blue: 0.50)]),
                                                   startPoint: CGPoint(x: 0, y: 0), endPoint: CGPoint(x: 0, y: hy)))

                // The sun, sliced by bands near the bottom, sitting on the horizon.
                let r = w * 0.26
                let cx = w / 2, cy = hy - r * 0.25
                var sky = context
                sky.clip(to: Path(CGRect(x: 0, y: 0, width: w, height: hy)))
                sky.fill(Path(ellipseIn: CGRect(x: cx - r, y: cy - r, width: r * 2, height: r * 2)),
                         with: .linearGradient(Gradient(colors: [Era.yellow, Era.pink]), startPoint: CGPoint(x: 0, y: cy - r), endPoint: CGPoint(x: 0, y: cy + r)))
                for i in 0..<5 {
                    let y = cy + r * (0.05 + Double(i) * 0.19)
                    sky.fill(Path(CGRect(x: cx - r, y: y, width: r * 2, height: 2.0 + Double(i) * 1.6)), with: .color(dusk))
                }

                context.fill(Path(CGRect(x: 0, y: hy, width: w, height: h - hy)),
                             with: .linearGradient(Gradient(colors: [Color(red: 0.13, green: 0.02, blue: 0.26), Color(red: 0.04, green: 0.01, blue: 0.10)]),
                                                   startPoint: CGPoint(x: 0, y: hy), endPoint: CGPoint(x: 0, y: h)))

                var grid = Path()
                for i in -12...12 {
                    grid.move(to: CGPoint(x: cx + Double(i) * w * 0.012, y: hy))
                    grid.addLine(to: CGPoint(x: cx + Double(i) * w * 0.42, y: h))
                }
                let roll = (time * 0.35).truncatingRemainder(dividingBy: 1)
                for i in 0..<12 {
                    let z = (Double(i) + roll) / 12
                    let y = hy + (h - hy) * z * z
                    grid.move(to: CGPoint(x: 0, y: y))
                    grid.addLine(to: CGPoint(x: w, y: y))
                }
                context.stroke(grid, with: .color(Era.pink.opacity(0.7)), lineWidth: 1.2)

                var edge = Path()
                edge.move(to: CGPoint(x: 0, y: hy))
                edge.addLine(to: CGPoint(x: w, y: hy))
                context.stroke(edge, with: .color(Era.cyan), lineWidth: 2)
            }
        }
    }
}

// Scattered triangles, squiggles and dots, the way everything was decorated back then.
struct Memphis: View {
    var seed = 1

    private func rnd(_ i: Int, _ k: Double) -> Double {
        let v = sin(Double(i + seed * 31) * 12.9898 + k * 78.233) * 43758.5453
        return v - floor(v)
    }

    var body: some View {
        Canvas { context, size in
            let w = Double(size.width), h = Double(size.height)
            let colors = [Era.yellow, Era.cyan, Color.white, Era.pink]
            for i in 0..<9 {
                let x = rnd(i, 1) * w, y = rnd(i, 2) * h
                let s = 7 + rnd(i, 3) * 9
                let color = colors[i % colors.count].opacity(0.55)
                var piece = context
                piece.translateBy(x: x, y: y)
                piece.rotate(by: .radians(rnd(i, 4) * 6.28))
                switch i % 3 {
                case 0:
                    var tri = Path()
                    tri.move(to: CGPoint(x: 0, y: -s))
                    tri.addLine(to: CGPoint(x: s, y: s * 0.8))
                    tri.addLine(to: CGPoint(x: -s, y: s * 0.8))
                    tri.closeSubpath()
                    piece.stroke(tri, with: .color(color), lineWidth: 2.2)
                case 1:
                    var zig = Path()
                    zig.move(to: CGPoint(x: -s * 1.4, y: 0))
                    zig.addLine(to: CGPoint(x: -s * 0.7, y: -s * 0.6))
                    zig.addLine(to: CGPoint(x: 0, y: 0))
                    zig.addLine(to: CGPoint(x: s * 0.7, y: -s * 0.6))
                    zig.addLine(to: CGPoint(x: s * 1.4, y: 0))
                    piece.stroke(zig, with: .color(color), style: StrokeStyle(lineWidth: 2.4, lineCap: .round, lineJoin: .round))
                default:
                    piece.fill(Path(ellipseIn: CGRect(x: -s * 0.35, y: -s * 0.35, width: s * 0.7, height: s * 0.7)), with: .color(color))
                }
            }
        }
        .allowsHitTesting(false)
    }
}

// Minute marks around the clock ring.
struct Ticks: View {
    var body: some View {
        Canvas { context, size in
            let c = CGPoint(x: size.width / 2, y: size.height / 2)
            let r = Double(min(size.width, size.height)) / 2
            for i in 0..<60 {
                let a = Double(i) / 60 * 2 * Double.pi
                let long = i % 5 == 0
                let inner = r - (long ? 9 : 5)
                var mark = Path()
                mark.move(to: CGPoint(x: c.x + cos(a) * inner, y: c.y + sin(a) * inner))
                mark.addLine(to: CGPoint(x: c.x + cos(a) * r, y: c.y + sin(a) * r))
                context.stroke(mark, with: .color(Color.white.opacity(long ? 0.32 : 0.14)), lineWidth: long ? 2 : 1)
            }
        }
        .allowsHitTesting(false)
    }
}
