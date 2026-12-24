import SwiftUI

// A body position: eleven joints on a square, 0 to 1 each way, with y running down.
// Order: head, neck, hip, far elbow, far hand, near elbow, near hand, far knee, far foot, near knee, near foot.
struct Pose {
    var p: [CGPoint]

    init(_ v: [Double]) {
        p = stride(from: 0, to: 22, by: 2).map { CGPoint(x: v[$0], y: v[$0 + 1]) }
    }

    init(points: [CGPoint]) { p = points }

    // The same position with a few joints moved.
    func with(_ changes: [Int: (Double, Double)]) -> Pose {
        var q = p
        for (i, v) in changes { q[i] = CGPoint(x: v.0, y: v.1) }
        return Pose(points: q)
    }

    func mix(_ other: Pose, _ t: Double) -> Pose {
        Pose(points: zip(p, other.p).map { a, b in
            CGPoint(x: a.x + (b.x - a.x) * t, y: a.y + (b.y - a.y) * t)
        })
    }
}

// A move shown as a swing between two positions.
struct Motion {
    let a: Pose
    let b: Pose
    var speed = 1.0
    var weights = false

    // Facing the viewer, as opposed to seen side-on.
    var front: Bool { abs(a.p[3].x - a.p[5].x) > 0.1 }
}

enum Moves {
    // Standing, seen from the front and from the side.
    static let stand = Pose([0.5, 0.14, 0.5, 0.24, 0.5, 0.52, 0.39, 0.38, 0.37, 0.52, 0.61, 0.38, 0.63, 0.52, 0.45, 0.71, 0.44, 0.90, 0.55, 0.71, 0.56, 0.90])
    static let side = Pose([0.48, 0.14, 0.48, 0.24, 0.48, 0.52, 0.47, 0.38, 0.47, 0.52, 0.49, 0.38, 0.49, 0.52, 0.47, 0.71, 0.46, 0.90, 0.49, 0.71, 0.50, 0.90])
    static let bent = Pose([0.25, 0.40, 0.33, 0.44, 0.56, 0.52, 0.35, 0.58, 0.36, 0.71, 0.36, 0.58, 0.37, 0.71, 0.52, 0.71, 0.50, 0.90, 0.56, 0.71, 0.55, 0.90])
    static let high = Pose([0.20, 0.57, 0.27, 0.62, 0.58, 0.71, 0.27, 0.75, 0.28, 0.88, 0.28, 0.75, 0.29, 0.88, 0.72, 0.79, 0.88, 0.88, 0.73, 0.79, 0.89, 0.88])
    static let flat = Pose([0.14, 0.86, 0.22, 0.88, 0.52, 0.88, 0.34, 0.88, 0.46, 0.88, 0.35, 0.88, 0.47, 0.88, 0.68, 0.86, 0.86, 0.86, 0.68, 0.87, 0.86, 0.87])
    static let knees = Pose([0.14, 0.86, 0.22, 0.88, 0.52, 0.88, 0.34, 0.88, 0.46, 0.88, 0.35, 0.88, 0.47, 0.88, 0.68, 0.68, 0.76, 0.88, 0.69, 0.68, 0.77, 0.88])
    static let fours = Pose([0.20, 0.56, 0.26, 0.60, 0.62, 0.60, 0.27, 0.74, 0.27, 0.88, 0.28, 0.74, 0.28, 0.88, 0.62, 0.88, 0.84, 0.88, 0.63, 0.88, 0.85, 0.88])
    static let sit = Pose([0.40, 0.42, 0.41, 0.52, 0.44, 0.84, 0.46, 0.66, 0.56, 0.72, 0.47, 0.66, 0.57, 0.72, 0.64, 0.84, 0.84, 0.86, 0.64, 0.85, 0.84, 0.87])

    static let all: [(String, Motion)] = [
        ("stand", Motion(a: stand, b: stand.with([0: (0.5, 0.132), 1: (0.5, 0.232)]), speed: 0.4)),
        ("curl", Motion(a: stand, b: stand.with([3: (0.39, 0.40), 4: (0.38, 0.27), 5: (0.61, 0.40), 6: (0.62, 0.27)]), weights: true)),
        ("press", Motion(a: stand.with([3: (0.33, 0.33), 4: (0.35, 0.20), 5: (0.67, 0.33), 6: (0.65, 0.20)]),
                         b: stand.with([3: (0.40, 0.13), 4: (0.43, 0.03), 5: (0.60, 0.13), 6: (0.57, 0.03)]), weights: true)),
        ("raise", Motion(a: stand, b: stand.with([3: (0.30, 0.27), 4: (0.17, 0.27), 5: (0.70, 0.27), 6: (0.83, 0.27)]), weights: true)),
        ("squat", Motion(a: Pose([0.5, 0.14, 0.5, 0.24, 0.5, 0.52, 0.40, 0.37, 0.46, 0.33, 0.60, 0.37, 0.54, 0.33, 0.45, 0.71, 0.42, 0.90, 0.55, 0.71, 0.58, 0.90]),
                         b: Pose([0.5, 0.30, 0.5, 0.40, 0.5, 0.66, 0.40, 0.52, 0.46, 0.47, 0.60, 0.52, 0.54, 0.47, 0.34, 0.70, 0.40, 0.90, 0.66, 0.70, 0.60, 0.90]), weights: true)),
        ("lunge", Motion(a: side, b: Pose([0.46, 0.27, 0.46, 0.37, 0.47, 0.63, 0.45, 0.50, 0.45, 0.64, 0.48, 0.50, 0.48, 0.64, 0.30, 0.68, 0.30, 0.90, 0.60, 0.85, 0.76, 0.89]), weights: true)),
        ("hinge", Motion(a: side, b: bent, weights: true)),
        ("row", Motion(a: bent, b: bent.with([3: (0.46, 0.40), 4: (0.40, 0.52), 5: (0.47, 0.40), 6: (0.41, 0.52)]), weights: true)),
        ("kick", Motion(a: bent.with([3: (0.48, 0.42), 4: (0.42, 0.56), 5: (0.49, 0.42), 6: (0.43, 0.56)]),
                        b: bent.with([3: (0.48, 0.42), 4: (0.66, 0.38), 5: (0.49, 0.42), 6: (0.67, 0.38)]), weights: true)),
        ("pushup", Motion(a: high, b: Pose([0.17, 0.75, 0.24, 0.78, 0.58, 0.81, 0.36, 0.72, 0.28, 0.88, 0.37, 0.72, 0.29, 0.88, 0.72, 0.85, 0.88, 0.88, 0.73, 0.85, 0.89, 0.88]))),
        ("plank", Motion(a: Pose([0.17, 0.68, 0.24, 0.72, 0.58, 0.76, 0.25, 0.88, 0.13, 0.88, 0.26, 0.88, 0.14, 0.88, 0.72, 0.82, 0.88, 0.88, 0.73, 0.82, 0.89, 0.88]),
                         b: Pose([0.17, 0.68, 0.24, 0.72, 0.58, 0.75, 0.25, 0.88, 0.13, 0.88, 0.26, 0.88, 0.14, 0.88, 0.72, 0.815, 0.88, 0.88, 0.73, 0.815, 0.89, 0.88]), speed: 0.4)),
        ("sideplank", Motion(a: Pose([0.20, 0.52, 0.26, 0.58, 0.56, 0.72, 0.27, 0.86, 0.15, 0.87, 0.40, 0.60, 0.53, 0.67, 0.72, 0.80, 0.88, 0.88, 0.73, 0.80, 0.89, 0.88]),
                             b: Pose([0.20, 0.54, 0.26, 0.60, 0.56, 0.79, 0.27, 0.86, 0.15, 0.87, 0.40, 0.64, 0.53, 0.73, 0.72, 0.84, 0.88, 0.88, 0.73, 0.84, 0.89, 0.88]), speed: 0.8)),
        ("climb", Motion(a: high.with([7: (0.44, 0.78), 8: (0.56, 0.86)]), b: high.with([9: (0.44, 0.78), 10: (0.56, 0.86)]), speed: 2.2)),
        ("crunch", Motion(a: Pose([0.14, 0.84, 0.22, 0.86, 0.52, 0.88, 0.11, 0.76, 0.16, 0.82, 0.12, 0.76, 0.17, 0.82, 0.66, 0.66, 0.80, 0.88, 0.67, 0.66, 0.81, 0.88]),
                          b: Pose([0.25, 0.67, 0.31, 0.74, 0.52, 0.88, 0.25, 0.59, 0.27, 0.66, 0.26, 0.59, 0.28, 0.66, 0.66, 0.66, 0.80, 0.88, 0.67, 0.66, 0.81, 0.88]))),
        ("legs", Motion(a: flat, b: flat.with([7: (0.58, 0.68), 8: (0.64, 0.48), 9: (0.59, 0.68), 10: (0.65, 0.48)]))),
        ("floor", Motion(a: knees.with([3: (0.24, 0.86), 4: (0.24, 0.74), 5: (0.25, 0.86), 6: (0.25, 0.74)]),
                         b: knees.with([3: (0.24, 0.70), 4: (0.24, 0.56), 5: (0.25, 0.70), 6: (0.25, 0.56)]), weights: true)),
        ("bridge", Motion(a: knees, b: knees.with([2: (0.50, 0.68), 7: (0.68, 0.64), 9: (0.69, 0.64)]))),
        ("lying", Motion(a: flat, b: flat.with([4: (0.46, 0.875), 6: (0.47, 0.875)]), speed: 0.3)),
        ("jack", Motion(a: stand, b: Pose([0.5, 0.13, 0.5, 0.23, 0.5, 0.51, 0.34, 0.15, 0.30, 0.04, 0.66, 0.15, 0.70, 0.04, 0.38, 0.70, 0.30, 0.90, 0.62, 0.70, 0.70, 0.90]), speed: 2.0)),
        ("run", Motion(a: Pose([0.5, 0.14, 0.5, 0.24, 0.5, 0.52, 0.38, 0.38, 0.36, 0.50, 0.63, 0.37, 0.60, 0.27, 0.42, 0.56, 0.44, 0.72, 0.55, 0.71, 0.56, 0.90]),
                       b: Pose([0.5, 0.14, 0.5, 0.24, 0.5, 0.52, 0.37, 0.37, 0.40, 0.27, 0.62, 0.38, 0.64, 0.50, 0.45, 0.71, 0.44, 0.90, 0.58, 0.56, 0.56, 0.72]), speed: 2.4)),
        ("dog", Motion(a: Pose([0.31, 0.68, 0.35, 0.60, 0.52, 0.34, 0.26, 0.74, 0.18, 0.88, 0.27, 0.74, 0.19, 0.88, 0.64, 0.62, 0.76, 0.88, 0.65, 0.62, 0.77, 0.88]),
                       b: Pose([0.31, 0.69, 0.35, 0.61, 0.52, 0.325, 0.26, 0.74, 0.18, 0.88, 0.27, 0.74, 0.19, 0.88, 0.64, 0.61, 0.76, 0.88, 0.65, 0.61, 0.77, 0.88]), speed: 0.4)),
        ("cobra", Motion(a: Pose([0.16, 0.82, 0.22, 0.86, 0.52, 0.88, 0.24, 0.88, 0.30, 0.88, 0.25, 0.88, 0.31, 0.88, 0.70, 0.88, 0.88, 0.88, 0.70, 0.88, 0.88, 0.88]),
                         b: Pose([0.20, 0.60, 0.25, 0.68, 0.52, 0.88, 0.30, 0.80, 0.32, 0.88, 0.31, 0.80, 0.33, 0.88, 0.70, 0.88, 0.88, 0.88, 0.70, 0.88, 0.88, 0.88]), speed: 0.5)),
        ("warrior", Motion(a: Pose([0.5, 0.20, 0.5, 0.30, 0.5, 0.58, 0.34, 0.31, 0.18, 0.31, 0.66, 0.31, 0.82, 0.31, 0.32, 0.68, 0.30, 0.90, 0.64, 0.74, 0.76, 0.90]),
                           b: Pose([0.5, 0.22, 0.5, 0.32, 0.5, 0.60, 0.34, 0.33, 0.18, 0.33, 0.66, 0.33, 0.82, 0.33, 0.31, 0.69, 0.30, 0.90, 0.64, 0.75, 0.76, 0.90]), speed: 0.4)),
        ("tree", Motion(a: Pose([0.5, 0.14, 0.5, 0.24, 0.5, 0.52, 0.40, 0.16, 0.48, 0.04, 0.60, 0.16, 0.52, 0.04, 0.45, 0.71, 0.46, 0.90, 0.64, 0.62, 0.50, 0.66]),
                        b: Pose([0.51, 0.14, 0.505, 0.24, 0.5, 0.52, 0.41, 0.16, 0.49, 0.04, 0.61, 0.16, 0.53, 0.04, 0.45, 0.71, 0.46, 0.90, 0.64, 0.62, 0.50, 0.66]), speed: 0.4)),
        ("fours", Motion(a: fours, b: fours.with([9: (0.78, 0.58), 10: (0.92, 0.54)]))),
        ("child", Motion(a: fours, b: Pose([0.26, 0.84, 0.34, 0.80, 0.66, 0.74, 0.22, 0.86, 0.12, 0.88, 0.23, 0.86, 0.13, 0.88, 0.62, 0.88, 0.84, 0.88, 0.63, 0.88, 0.85, 0.88]), speed: 0.4)),
        ("sprinkler", Motion(a: stand.with([3: (0.36, 0.20), 4: (0.46, 0.13), 5: (0.68, 0.30), 6: (0.84, 0.28), 2: (0.48, 0.52)]),
                             b: stand.with([3: (0.36, 0.20), 4: (0.46, 0.13), 5: (0.61, 0.36), 6: (0.50, 0.38), 2: (0.52, 0.52)]), speed: 2.6)),
        ("disco", Motion(a: stand.with([2: (0.53, 0.52), 3: (0.36, 0.40), 4: (0.44, 0.50), 5: (0.66, 0.16), 6: (0.78, 0.04)]),
                         b: stand.with([2: (0.47, 0.52), 3: (0.36, 0.40), 4: (0.44, 0.50), 5: (0.58, 0.40), 6: (0.42, 0.54)]), speed: 1.8)),
        ("twist", Motion(a: Pose([0.48, 0.18, 0.49, 0.28, 0.46, 0.56, 0.37, 0.40, 0.44, 0.46, 0.60, 0.38, 0.66, 0.30, 0.38, 0.73, 0.42, 0.90, 0.50, 0.73, 0.56, 0.90]),
                         b: Pose([0.52, 0.18, 0.51, 0.28, 0.54, 0.56, 0.40, 0.38, 0.34, 0.30, 0.63, 0.40, 0.56, 0.46, 0.50, 0.73, 0.44, 0.90, 0.62, 0.73, 0.58, 0.90]), speed: 2.4)),
        ("seated", Motion(a: sit, b: sit.with([0: (0.56, 0.56), 1: (0.52, 0.62), 3: (0.62, 0.74), 4: (0.76, 0.80), 5: (0.63, 0.74), 6: (0.77, 0.80)]), speed: 0.4)),
    ]

    private static let byName: [String: Motion] = Dictionary(uniqueKeysWithValues: all)

    static func named(_ name: String) -> Motion { byName[name] ?? all[0].1 }

    // Picks the closest picture for a move from words in its name. First match wins.
    private static let words: [(String, [String])] = [
        ("bridge", ["hamstring curl", "roll the", "butterfly bridge"]),
        ("fours", ["rainbow"]),
        ("lying", ["clamshell"]),
        ("squat", ["side step", "monster walk"]),
        ("dog", ["slider pike"]),
        ("climb", ["knee tuck"]),
        ("floor", ["tate", "squeeze press"]),
        ("raise", ["pull-apart", "around the world"]),
        ("curl", ["press-down"]),
        ("disco", ["wood chop"]),
        ("press", ["halo"]),
        ("run", ["carry"]),
        ("sprinkler", ["sprinkler"]),
        ("disco", ["disco", "roof", "lawnmower", "guitar", "shopping", "victory"]),
        ("twist", ["the twist", "chicken", "robot", "cabbage", "swim", "hula", "t-rex", "moonwalk", "worm", "hair flip"]),
        ("jack", ["step touch"]),
        ("disco", ["grapevine", "boombox"]),
        ("disco", ["bus driver", "fishing"]),
        ("run", ["running man", "slow-motion"]),
        ("climb", ["mountain climber", "plank jack", "bear crawl", "renegade", "shoulder tap"]),
        ("pushup", ["up-down", "to side plank"]),
        ("sideplank", ["side plank"]),
        ("plank", ["plank"]),
        ("pushup", ["push-up", "man maker", "burpee", "dip", "sprawl", "devil"]),
        ("warrior", ["warrior", "triangle", "side lunge", "side angle", "cossack"]),
        ("lunge", ["lunge", "split squat", "hip flexor", "step-up"]),
        ("squat", ["squat", "thruster", "wall sit", "chair pose", "frog", "broad jump"]),
        ("hinge", ["deadlift", "good morning", "forward fold", "halfway", "swing", "clean and"]),
        ("kick", ["kickback"]),
        ("curl", ["upright row"]),
        ("row", ["row", "reverse fly", "rear delt"]),
        ("bridge", ["bridge", "hip thrust"]),
        ("floor", ["skull", "chest press", "chest fly", "pullover", "get-up"]),
        ("legs", ["leg raise", "v-up", "flutter", "reverse crunch", "happy baby", "figure four", "hollow", "windshield", "boat", "toe touch"]),
        ("crunch", ["crunch", "russian", "dead bug", "heel taps", "sit-up"]),
        ("lying", ["savasana", "supine", "full-body", "quad stretch"]),
        ("press", ["press", "overhead", "snatch"]),
        ("curl", ["curl"]),
        ("jack", ["jack", "star jump"]),
        ("run", ["hops"]),
        ("run", ["knees", "butt kick", "fast feet", "jump rope", "boxer", "march", "skater", "shuffle", "tuck", "switch"]),
        ("dog", ["downward"]),
        ("cobra", ["cobra", "superman"]),
        ("tree", ["tree"]),
        ("child", ["child", "cat and cow", "thread the needle", "pigeon", "crow"]),
        ("fours", ["hydrant", "donkey", "bird dog", "bear hold"]),
        ("seated", ["butterfly", "seated", "hamstring"]),
        ("raise", ["raise", "arm circle", "cross-body", "triceps stretch", "chest opener"]),
    ]

    // The kit to draw with a move, read from its name.
    static func prop(for title: String) -> Gear {
        let name = title.lowercased()
        if name.contains("banded") { return .band }
        if name.contains("slider") { return .slider }
        if name.contains("roll the") { return .roller }
        return .none
    }

    static func motion(for title: String) -> Motion {
        let name = title.lowercased()
        if name.contains("calf") { return named("stand") }
        for (key, list) in words where list.contains(where: { name.contains($0) }) {
            return named(key)
        }
        return named("stand")
    }
}

extension Kind {
    // The move that stands for this kind of day on the home screen.
    var signature: String {
        switch self {
        case .arms: return "curl"
        case .legs: return "squat"
        case .upper: return "pushup"
        case .total: return "lunge"
        case .core: return "crunch"
        case .cardio: return "jack"
        case .yoga: return "tree"
        case .stretch: return "seated"
        case .booty: return "bridge"
        case .aaa: return "kick"
        case .cardioCore: return "climb"
        case .flow: return "run"
        case .roll: return "bridge"
        }
    }
}

// Set when the app is opened only to have its picture taken, so nothing moves.
enum Stage {
    static var still = false
}

// Draws the figure. With no phase given it moves on its own.
struct Figure: View {
    let motion: Motion
    var weights = false
    var phase: Double? = nil
    var tint: Color = .white
    var bar: Color = Look.accent
    // The color of the top she is wearing. Leave out for a plain figure.
    var top: Color? = nil
    // A loop, sliders or a roller to draw along with her.
    var prop = Gear.none

    var body: some View {
        if let phase {
            drawing(phase)
        } else {
            TimelineView(.animation(minimumInterval: 1.0 / 30, paused: Stage.still)) { timeline in
                let t = timeline.date.timeIntervalSinceReferenceDate * motion.speed * 2.6
                drawing((1 - cos(t)) / 2)
            }
        }
    }

    private func drawing(_ raw: Double) -> some View {
        // Ease in and out a little harder so each end of the move reads.
        let t = raw * raw * (3 - 2 * raw)
        let pose = motion.a.mix(motion.b, t)
        let showWeights = weights && motion.weights
        let front = motion.front
        let rad = Era.on
        let skin = self.tint
        let bar = self.bar
        // With no top given, and outside the 80s, the figure is one plain color.
        let dressed = rad || self.top != nil
        let shirt: Color = rad ? Era.pink : (self.top ?? self.tint)
        let legs: Color = rad ? Era.cyan : skin
        let trim: Color = rad ? Era.yellow : shirt
        let prop = self.prop
        // Down on the floor, she gets a mat.
        let onFloor = dressed && pose.p[2].y > 0.74 && pose.p[0].y > 0.5
        return Canvas { context, size in
            let g = context
            let s = min(size.width, size.height)
            let ox = (size.width - s) / 2
            let oy = (size.height - s) / 2
            let pts = pose.p.map { CGPoint(x: ox + $0.x * s, y: oy + $0.y * s) }
            let head = pts[0], neck = pts[1], hip = pts[2]

            func line(_ points: [CGPoint]) -> Path {
                var path = Path()
                path.move(to: points[0])
                for p in points.dropFirst() { path.addLine(to: p) }
                return path
            }
            func stroke(_ width: Double) -> StrokeStyle {
                StrokeStyle(lineWidth: width * s, lineCap: .round, lineJoin: .round)
            }
            func dot(_ c: CGPoint, _ r: Double) -> Path {
                Path(ellipseIn: CGRect(x: c.x - r * s, y: c.y - r * s, width: r * 2 * s, height: r * 2 * s))
            }
            func along(_ a: CGPoint, _ b: CGPoint, _ f: Double) -> CGPoint {
                CGPoint(x: a.x + (b.x - a.x) * f, y: a.y + (b.y - a.y) * f)
            }
            func weight(_ hand: CGPoint, _ color: Color) {
                g.stroke(line([CGPoint(x: hand.x - 0.055 * s, y: hand.y), CGPoint(x: hand.x + 0.055 * s, y: hand.y)]), with: .color(color), style: stroke(0.05))
                g.fill(dot(CGPoint(x: hand.x - 0.055 * s, y: hand.y), 0.036), with: .color(color))
                g.fill(dot(CGPoint(x: hand.x + 0.055 * s, y: hand.y), 0.036), with: .color(color))
            }
            // One leg, from the hip down, with whatever it is wearing.
            func leg(_ top: CGPoint, _ knee: CGPoint, _ foot: CGPoint, _ width: Double, _ fade: Double) {
                g.stroke(line([top, knee, foot]), with: .color(legs.opacity(fade)), style: stroke(width))
                guard dressed else { return }
                if rad {
                    // Leg warmers, bunched over the shoe.
                    g.stroke(line([along(knee, foot, 0.38), along(knee, foot, 0.94)]), with: .color(trim.opacity(fade)), style: stroke(width + 0.03))
                    g.fill(dot(foot, 0.04), with: .color(Color.white.opacity(fade)))
                } else {
                    // Shorts, a shade darker than the top, and a shoe.
                    let hem = along(top, knee, 0.5)
                    g.stroke(line([top, hem]), with: .color(shirt.opacity(fade)), style: stroke(width + 0.008))
                    g.stroke(line([top, hem]), with: .color(Color.black.opacity(0.3 * fade)), style: stroke(width + 0.008))
                    g.fill(dot(foot, 0.04), with: .color(shirt.opacity(fade)))
                }
            }
            func arm(_ shoulder: CGPoint, _ elbow: CGPoint, _ hand: CGPoint, _ width: Double, _ fade: Double) {
                g.stroke(line([shoulder, elbow, hand]), with: .color(skin.opacity(fade)), style: stroke(width))
                g.fill(dot(hand, 0.036), with: .color(skin.opacity(fade)))
                if rad {
                    // Sweatband on the wrist.
                    g.stroke(line([along(elbow, hand, 0.66), along(elbow, hand, 0.8)]), with: .color(trim.opacity(fade)), style: stroke(width + 0.014))
                }
            }

            // Shadow on the floor.
            let xs = pts.map { $0.x }
            let left = (xs.min() ?? 0) - 0.04 * s
            let right = (xs.max() ?? s) + 0.04 * s
            g.fill(Path(ellipseIn: CGRect(x: left, y: oy + 0.915 * s, width: right - left, height: 0.05 * s)), with: .color(.black.opacity(0.28)))
            if onFloor {
                let mat = CGRect(x: ox + 0.04 * s, y: oy + 0.905 * s, width: 0.92 * s, height: 0.034 * s)
                g.fill(Path(roundedRect: mat, cornerRadius: 0.017 * s), with: .color((rad ? Era.purple : shirt).opacity(0.5)))
            }
            if prop == .roller {
                g.fill(dot(CGPoint(x: hip.x, y: oy + 0.865 * s), 0.055), with: .color(trim.opacity(0.9)))
                g.fill(dot(CGPoint(x: hip.x, y: oy + 0.865 * s), 0.022), with: .color(Color.black.opacity(0.35)))
            }

            // Seen from the front the shoulders and hips have width; from the side they sit on the spine.
            let sw = front ? 0.082 * s : 0
            let hw = front ? 0.05 * s : 0
            let farShoulder = CGPoint(x: neck.x - sw, y: neck.y + 0.02 * s)
            let nearShoulder = CGPoint(x: neck.x + sw, y: neck.y + 0.02 * s)
            let farHip = CGPoint(x: hip.x - hw, y: hip.y)
            let nearHip = CGPoint(x: hip.x + hw, y: hip.y)
            let fade = front ? 0.88 : 0.5

            // The side away from the viewer goes down first.
            arm(farShoulder, pts[3], pts[4], 0.056, fade)
            leg(farHip, pts[7], pts[8], 0.07, fade)
            if showWeights { weight(pts[4], bar.opacity(front ? 1 : 0.6)) }

            // Body.
            if front {
                var torso = Path()
                torso.move(to: farShoulder)
                torso.addLine(to: nearShoulder)
                torso.addLine(to: nearHip)
                torso.addLine(to: farHip)
                torso.closeSubpath()
                g.fill(torso, with: .color(shirt))
                g.stroke(torso, with: .color(shirt), style: stroke(0.06))
                if rad { g.stroke(line([along(farShoulder, farHip, 0.78), along(nearShoulder, nearHip, 0.78)]), with: .color(trim), style: stroke(0.03)) }
            } else {
                g.stroke(line([neck, hip]), with: .color(shirt), style: stroke(0.12))
                if rad { g.stroke(line([along(neck, hip, 0.74), along(neck, hip, 0.8)]), with: .color(trim), style: stroke(0.12)) }
            }

            // Head and hair.
            let dx = head.x - neck.x, dy = head.y - neck.y
            let len = max(0.001, (dx * dx + dy * dy).squareRoot())
            let ux = dx / len, uy = dy / len
            if rad {
                // Big hair in a side ponytail, held by a scrunchie, under a headband.
                let tail = CGPoint(x: head.x + (ux * 0.045 - uy * 0.085) * s, y: head.y + (uy * 0.045 + ux * 0.085) * s)
                g.fill(dot(tail, 0.05), with: .color(skin))
                g.fill(dot(CGPoint(x: tail.x + (-uy * 0.04) * s, y: tail.y + (ux * 0.04 + 0.03) * s), 0.036), with: .color(skin))
                g.fill(dot(along(head, tail, 0.62), 0.024), with: .color(Era.pink))
                g.fill(dot(head, 0.07), with: .color(skin))
                let mid = CGPoint(x: head.x + ux * 0.022 * s, y: head.y + uy * 0.022 * s)
                g.stroke(line([CGPoint(x: mid.x - (-uy) * 0.064 * s, y: mid.y - ux * 0.064 * s), CGPoint(x: mid.x + (-uy) * 0.064 * s, y: mid.y + ux * 0.064 * s)]),
                         with: .color(trim), style: StrokeStyle(lineWidth: 0.028 * s, lineCap: .butt))
            } else {
                let bun = CGPoint(x: head.x + ux * 0.078 * s, y: head.y + uy * 0.078 * s)
                g.fill(dot(bun, 0.034), with: .color(skin))
                g.fill(dot(head, 0.066), with: .color(skin))
            }

            // The side toward the viewer.
            leg(nearHip, pts[9], pts[10], 0.072, 1)
            if prop == .band {
                // A loop around both legs, just above the knees.
                let a = along(pts[7], farHip, 0.18), b = along(pts[9], nearHip, 0.18)
                let mid = CGPoint(x: (a.x + b.x) / 2, y: (a.y + b.y) / 2)
                let half = max(0.06 * s, ((a.x - b.x) * (a.x - b.x) + (a.y - b.y) * (a.y - b.y)).squareRoot() / 2 + 0.045 * s)
                g.stroke(Path(ellipseIn: CGRect(x: mid.x - half, y: mid.y - 0.03 * s, width: half * 2, height: 0.06 * s)),
                         with: .color(rad ? Era.yellow : Look.party), lineWidth: 0.024 * s)
            }
            if prop == .slider {
                for foot in [pts[8], pts[10]] {
                    g.fill(Path(ellipseIn: CGRect(x: foot.x - 0.06 * s, y: foot.y + 0.022 * s, width: 0.12 * s, height: 0.03 * s)), with: .color(rad ? Era.yellow : Look.party))
                }
            }
            arm(nearShoulder, pts[5], pts[6], 0.058, 1)
            if showWeights { weight(pts[6], bar) }
        }
    }
}

// Paper falling down the screen when a workout is finished.
struct Confetti: View {
    let colors: [Color]
    @State private var start = Date()

    private func rnd(_ i: Int, _ k: Double) -> Double {
        let v = sin(Double(i) * 12.9898 + k * 78.233) * 43758.5453
        return v - floor(v)
    }

    var body: some View {
        TimelineView(.animation(minimumInterval: 1.0 / 30, paused: Stage.still)) { timeline in
            let t = timeline.date.timeIntervalSince(start) + 3
            Canvas { context, size in
                for i in 0..<80 {
                    let fall = 90 + rnd(i, 1) * 150
                    let span = size.height + 60
                    let y = (rnd(i, 2) * span + t * fall).truncatingRemainder(dividingBy: span) - 30
                    let x = rnd(i, 3) * size.width + sin(t * 2 + Double(i)) * 14
                    var piece = context
                    piece.translateBy(x: x, y: y)
                    piece.rotate(by: .radians(t * (1 + rnd(i, 4) * 3) + Double(i)))
                    let w = 7 + rnd(i, 5) * 7
                    let color = (Era.on ? [Era.pink, Era.cyan, Era.yellow, Color.white][i % 4] : colors[i % colors.count]).opacity(0.9)
                    if Era.on && i % 3 == 0 {
                        var tri = Path()
                        tri.move(to: CGPoint(x: 0, y: -w * 0.7))
                        tri.addLine(to: CGPoint(x: w * 0.7, y: w * 0.5))
                        tri.addLine(to: CGPoint(x: -w * 0.7, y: w * 0.5))
                        tri.closeSubpath()
                        piece.stroke(tri, with: .color(color), lineWidth: 2)
                    } else if Era.on && i % 3 == 1 {
                        piece.fill(Path(ellipseIn: CGRect(x: -w / 3, y: -w / 3, width: w / 1.5, height: w / 1.5)), with: .color(color))
                    } else {
                        piece.fill(Path(roundedRect: CGRect(x: -w / 2, y: -w / 4, width: w, height: w / 2), cornerRadius: 1.5), with: .color(color))
                    }
                }
            }
        }
        .allowsHitTesting(false)
        .ignoresSafeArea()
    }
}

// Every picture side by side at both ends of its swing. Only used to check the drawings.
struct FigureGallery: View {
    private let columns = Array(repeating: GridItem(.flexible(), spacing: 8), count: 4)

    var body: some View {
        ScrollView {
            LazyVGrid(columns: columns, spacing: 8) {
                ForEach(Array(Moves.all.enumerated()), id: \.offset) { _, item in
                    VStack(spacing: 2) {
                        HStack(spacing: 2) {
                            Figure(motion: item.1, weights: true, phase: 0)
                            Figure(motion: item.1, weights: true, phase: 1)
                        }
                        .frame(height: 44)
                        Text(item.0).font(.system(size: 11, weight: .bold)).foregroundColor(Look.dim)
                    }
                    .padding(6)
                    .background(Look.card)
                    .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                }
            }
            .padding(10)
        }
        .background(Look.page.ignoresSafeArea())
    }
}
