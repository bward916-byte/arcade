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
    // Lying or sitting the other way round, so the face and toes point the opposite way.
    var flip = false

    var flipped: Motion {
        var m = self
        m.flip = true
        return m
    }

    // Where she is part-way through the move. Joints are not simply slid from one end to the other,
    // which would shrink the limbs on the way: the elbows and knees are set so every bone keeps its length.
    func pose(_ t: Double) -> Pose {
        var p = a.mix(b, t).p
        let f = CGFloat(t)
        func dist(_ u: CGPoint, _ v: CGPoint) -> CGFloat {
            ((u.x - v.x) * (u.x - v.x) + (u.y - v.y) * (u.y - v.y)).squareRoot()
        }
        func settle(_ root: Int, _ mid: Int, _ end: Int) {
            let upper = dist(a.p[root], a.p[mid]) * (1 - f) + dist(b.p[root], b.p[mid]) * f
            let lower = dist(a.p[mid], a.p[end]) * (1 - f) + dist(b.p[mid], b.p[end]) * f
            let r = p[root], e = p[end]
            let d = dist(r, e)
            // Fully stretched or folded: nothing to solve.
            guard d > 0.0001, upper > 0.0001, lower > 0.0001, d < upper + lower, d > abs(upper - lower) else { return }
            let reach = (upper * upper - lower * lower + d * d) / (2 * d)
            let rise = max(0, upper * upper - reach * reach).squareRoot()
            let ux = (e.x - r.x) / d, uy = (e.y - r.y) / d
            let bx = r.x + ux * reach, by = r.y + uy * reach
            let one = CGPoint(x: bx - uy * rise, y: by + ux * rise)
            let two = CGPoint(x: bx + uy * rise, y: by - ux * rise)
            // Bend the same way the joint was already heading.
            p[mid] = dist(one, p[mid]) < dist(two, p[mid]) ? one : two
        }
        settle(1, 3, 4)
        settle(1, 5, 6)
        settle(2, 7, 8)
        settle(2, 9, 10)
        return Pose(points: p)
    }

    // The box both ends of the move fit in, used to frame her.
    var box: CGRect {
        let all = a.p + b.p
        let xs = all.map { $0.x }, ys = all.map { $0.y }
        let x0 = xs.min() ?? 0, x1 = xs.max() ?? 1, y0 = ys.min() ?? 0, y1 = ys.max() ?? 1
        return CGRect(x: x0, y: y0, width: x1 - x0, height: y1 - y0)
    }
}

extension Color {
    // A solid blend of two colors, so overlapping shapes show no seams.
    func mixed(with other: Color, _ t: Double) -> Color {
        var r1: CGFloat = 0, g1: CGFloat = 0, b1: CGFloat = 0, a1: CGFloat = 0
        var r2: CGFloat = 0, g2: CGFloat = 0, b2: CGFloat = 0, a2: CGFloat = 0
        UIColor(self).getRed(&r1, green: &g1, blue: &b1, alpha: &a1)
        UIColor(other).getRed(&r2, green: &g2, blue: &b2, alpha: &a2)
        let f = CGFloat(t)
        return Color(red: Double(r1 + (r2 - r1) * f), green: Double(g1 + (g2 - g1) * f), blue: Double(b1 + (b2 - b1) * f))
    }
}

// How she looks. Picked in Settings.
enum Avatar {
    static let skins: [Color] = [
        Color(red: 0.99, green: 0.87, blue: 0.77), Color(red: 0.93, green: 0.76, blue: 0.62),
        Color(red: 0.78, green: 0.58, blue: 0.44), Color(red: 0.55, green: 0.38, blue: 0.28),
    ]
    static let hairs: [Color] = [
        Color(red: 0.36, green: 0.23, blue: 0.14), Color(red: 0.62, green: 0.42, blue: 0.24),
        Color(red: 0.95, green: 0.80, blue: 0.45), Color(red: 0.76, green: 0.30, blue: 0.16),
        Color(red: 0.80, green: 0.80, blue: 0.84), Color(red: 0.14, green: 0.13, blue: 0.15),
    ]
    static var skin = UserDefaults.standard.integer(forKey: "skin")
    static var hair = UserDefaults.standard.integer(forKey: "hair")

    static var skinColor: Color { skins[min(max(0, skin), skins.count - 1)] }
    static var hairColor: Color { hairs[min(max(0, hair), hairs.count - 1)] }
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

    private static let raw: [(String, Motion)] = [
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

    private static let turned: Set<String> = ["crunch", "legs", "floor", "bridge", "lying", "seated"]

    static let all: [(String, Motion)] = raw.map { ($0.0, turned.contains($0.0) ? $0.1.flipped : $0.1) }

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
    // The color of her leggings. Leave out for a darker shade of the top.
    var pants: Color? = nil

    var body: some View {
        if let phase {
            drawing(phase)
        } else {
            TimelineView(.animation(minimumInterval: 1.0 / 30, paused: Stage.still)) { timeline in
                let now = timeline.date.timeIntervalSinceReferenceDate
                drawing((1 - cos(now * motion.speed * 2.6)) / 2, time: Stage.still ? 0 : now)
            }
        }
    }

    private func drawing(_ raw: Double, time: Double = 0) -> some View {
        // Ease in and out a little harder so each end of the move reads.
        let t = raw * raw * (3 - 2 * raw)
        let pose = motion.pose(t)
        let showWeights = weights && motion.weights
        let front = motion.front
        let flip = motion.flip
        let rad = Era.on
        let skin = Avatar.skinColor
        let hair = Avatar.hairColor
        let bar = self.bar
        let shirt: Color = rad ? Era.pink : (self.top ?? Look.accent)
        let pants = self.pants
        let trim: Color = rad ? Era.yellow : shirt
        let prop = self.prop
        let box = motion.box
        // Solid shades for the far side of her and for her leggings.
        let skinShade = Color(red: 0.42, green: 0.17, blue: 0.08)
        let skinFar = front ? skin : skin.mixed(with: skinShade, 0.3)
        let legNear: Color = rad ? Era.cyan : (pants ?? shirt.mixed(with: .black, 0.42))
        let legFar = front ? legNear : legNear.mixed(with: .black, 0.3)
        let trimFar = front ? trim : trim.mixed(with: .black, 0.28)
        let shoeFar = front ? Color(white: 0.97) : Color(white: 0.72)
        // Small signs of life: breathing, a swaying ponytail, a blink now and then.
        let breath = time == 0 ? 0 : sin(time * 1.7) * 0.004
        let sway = time == 0 ? 0 : sin(time * 2.3 + 1) * 0.012 + (raw - 0.5) * 0.02
        let blink = time != 0 && time.truncatingRemainder(dividingBy: 3.7) < 0.13
        // Down on the floor, she gets a mat.
        let onFloor = pose.p[2].y > 0.74 && pose.p[0].y > 0.5
        return Canvas { context, size in
            let g = context
            let side = Double(min(size.width, size.height))
            // Frame her: scale and center on the room the whole move takes up.
            let k = min(1.45, min(1 / (Double(box.width) + 0.26), 1 / (Double(box.height) + 0.24)))
            let s = side * k
            let cx = Double(box.midX), cy = Double(box.midY)
            let midX = Double(size.width) / 2, midY = Double(size.height) / 2
            func place(_ p: CGPoint) -> CGPoint {
                CGPoint(x: midX + (Double(p.x) - cx) * s, y: midY + (Double(p.y) - cy) * s)
            }
            func along(_ a: CGPoint, _ b: CGPoint, _ f: Double) -> CGPoint {
                CGPoint(x: a.x + (b.x - a.x) * f, y: a.y + (b.y - a.y) * f)
            }
            func unit(_ a: CGPoint, _ b: CGPoint) -> CGPoint {
                let dx = b.x - a.x, dy = b.y - a.y
                let len = max(0.001, (dx * dx + dy * dy).squareRoot())
                return CGPoint(x: dx / len, y: dy / len)
            }
            func off(_ p: CGPoint, _ d: CGPoint, _ amount: Double) -> CGPoint {
                CGPoint(x: p.x + d.x * amount * s, y: p.y + d.y * amount * s)
            }
            func neg(_ d: CGPoint) -> CGPoint { CGPoint(x: -d.x, y: -d.y) }
            func dot(_ c: CGPoint, _ r: Double) -> Path {
                Path(ellipseIn: CGRect(x: c.x - r * s, y: c.y - r * s, width: r * 2 * s, height: r * 2 * s))
            }
            func stroke(_ a: CGPoint, _ b: CGPoint, _ width: Double, _ color: Color) {
                var path = Path()
                path.move(to: a)
                path.addLine(to: b)
                g.stroke(path, with: .color(color), style: StrokeStyle(lineWidth: width * s, lineCap: .round))
            }
            // A limb segment that narrows from one end to the other, with rounded ends.
            // Traced as a single outline, so the ends cannot cut holes in the middle.
            func taper(_ a: CGPoint, _ b: CGPoint, _ wa: Double, _ wb: Double) -> Path {
                let dx = Double(b.x - a.x), dy = Double(b.y - a.y)
                // A piece with no length is a disc, traced the same way round as the rest.
                let flat = dx * dx + dy * dy < 0.25
                let u = unit(a, b)
                let ux = flat ? 1 : Double(u.x), uy = flat ? 0 : Double(u.y)
                let nx = -uy, ny = ux
                let ra = (flat ? max(wa, wb) : wa) / 2 * s, rb = (flat ? max(wa, wb) : wb) / 2 * s
                let steps = 12
                var path = Path()
                for i in 0...steps {
                    let turn = Double.pi * Double(i) / Double(steps)
                    let c = cos(turn), q = sin(turn)
                    let p = CGPoint(x: Double(b.x) + (nx * c + ux * q) * rb, y: Double(b.y) + (ny * c + uy * q) * rb)
                    if i == 0 { path.move(to: p) } else { path.addLine(to: p) }
                }
                for i in 0...steps {
                    let turn = Double.pi * Double(i) / Double(steps)
                    let c = cos(turn), q = sin(turn)
                    path.addLine(to: CGPoint(x: Double(a.x) - (nx * c + ux * q) * ra, y: Double(a.y) - (ny * c + uy * q) * ra))
                }
                path.closeSubpath()
                return path
            }

            let pts0 = pose.p.map { place($0) }
            let hip = pts0[2]
            // Breathing lifts the chest and head a touch along the spine.
            let lift = unit(hip, pts0[1])
            let neck = off(pts0[1], lift, breath)
            let head = off(pts0[0], lift, breath * 1.4)
            let pts = pts0
            let floorY = place(CGPoint(x: 0, y: 0.915)).y

            // Light falls from the upper left.
            let light = CGPoint(x: -0.55, y: -0.83)

            // Paints a shape, darker when it is on the far side of her.
            func paint(_ path: Path, _ color: Color) {
                g.fill(path, with: .color(color))
            }
            // Rounds a shape: a lit rim toward the light and a shaded rim away from it,
            // both cut to the shape itself so nothing piles up at the joints.
            func form(_ path: Path, _ color: Color, shade: Color = .black, depth: Double = 1) {
                // Shade first, then the lit part, then the plain middle, each cut a little further in.
                let d = 0.012 * s * depth
                g.fill(path, with: .color(color.mixed(with: shade, 0.2)))
                var inner = g
                inner.clip(to: path)
                inner.clip(to: path.offsetBy(dx: light.x * d, dy: light.y * d))
                inner.fill(path, with: .color(color.mixed(with: .white, 0.14)))
                inner.clip(to: path.offsetBy(dx: -light.x * d * 0.6, dy: -light.y * d * 0.6))
                inner.fill(path, with: .color(color))
            }
            // The same rounding for a limb built from several pieces. Each layer is every piece drawn a little
            // thinner and nudged toward the light, so the layers nest and no piece shows a line inside another.
            func limb(_ bones: [(CGPoint, CGPoint, Double, Double)], _ color: Color, shade: Color = .black, depth: Double = 1) {
                func layer(_ thin: Double, _ nudge: Double) -> Path {
                    var path = Path()
                    for (a, b, wa, wb) in bones {
                        let scale = min(1, min(wa, wb) / 0.05)
                        path.addPath(taper(off(a, light, nudge * scale), off(b, light, nudge * scale), wa - thin * scale, wb - thin * scale))
                    }
                    return path
                }
                let e = 0.012 * depth, e2 = e * 0.6
                g.fill(layer(0, 0), with: .color(color.mixed(with: shade, 0.2)))
                g.fill(layer(e, e / 2), with: .color(color.mixed(with: .white, 0.14)))
                g.fill(layer(e + e2, (e - e2) / 2), with: .color(color))
            }
            func weight(_ hand: CGPoint, _ color: Color) {
                let a = CGPoint(x: hand.x - 0.055 * s, y: hand.y), b = CGPoint(x: hand.x + 0.055 * s, y: hand.y)
                g.fill(taper(a, b, 0.03, 0.03), with: .color(color))
                for end in [a, b] {
                    let plate = CGRect(x: end.x - 0.022 * s, y: end.y - 0.04 * s, width: 0.044 * s, height: 0.08 * s)
                    g.fill(Path(roundedRect: plate, cornerRadius: 0.012 * s), with: .color(color))
                    g.fill(Path(roundedRect: CGRect(x: plate.minX + 0.006 * s, y: plate.minY + 0.008 * s, width: 0.01 * s, height: 0.064 * s), cornerRadius: 0.005 * s), with: .color(Color.white.opacity(0.28)))
                }
            }
            func leg(_ top: CGPoint, _ knee: CGPoint, _ foot: CGPoint, far: Bool) {
                // One shape for the whole leg. The calf swells below the knee and narrows to the ankle.
                limb([(top, knee, 0.084, 0.058), (knee, foot, 0.054, 0.036),
                      (along(knee, foot, 0.08), along(knee, foot, 0.55), 0.064, 0.044)], far ? legFar : legNear)
                if rad {
                    // Leg warmers, bunched over the shoe.
                    paint(taper(along(knee, foot, 0.42), along(knee, foot, 0.96), 0.07, 0.066), far ? trimFar : trim)
                    for f in [0.52, 0.66, 0.8] {
                        let c = along(knee, foot, f), n = CGPoint(x: -unit(knee, foot).y, y: unit(knee, foot).x)
                        stroke(off(c, n, 0.03), off(c, n, -0.03), 0.006, Color.black.opacity(0.16))
                    }
                } else {
                    // A short sock above the shoe.
                    paint(taper(along(knee, foot, 0.9), along(knee, foot, 0.99), 0.04, 0.04), far ? shoeFar : Color(white: 0.97))
                }
                // A trainer, toes pointing the way she faces.
                let shoe = far ? shoeFar : Color(white: 0.97)
                if front {
                    // Seen toe-on: a rounded toe box over a thin sole.
                    g.fill(Path(roundedRect: CGRect(x: foot.x - 0.034 * s, y: foot.y + 0.02 * s, width: 0.068 * s, height: 0.012 * s), cornerRadius: 0.006 * s), with: .color(shirt))
                    paint(Path(roundedRect: CGRect(x: foot.x - 0.032 * s, y: foot.y - 0.014 * s, width: 0.064 * s, height: 0.04 * s), cornerRadius: 0.018 * s), shoe)
                    stroke(CGPoint(x: foot.x - 0.01 * s, y: foot.y - 0.002 * s), CGPoint(x: foot.x + 0.01 * s, y: foot.y - 0.002 * s), 0.004, Color.black.opacity(0.22))
                    stroke(CGPoint(x: foot.x - 0.01 * s, y: foot.y + 0.008 * s), CGPoint(x: foot.x + 0.01 * s, y: foot.y + 0.008 * s), 0.004, Color.black.opacity(0.22))
                } else {
                    let v = unit(knee, foot)
                    var toe = CGPoint(x: -v.y, y: v.x)
                    if flip { toe = neg(toe) }
                    let heel = off(foot, toe, -0.016), tip = off(foot, toe, 0.064)
                    // Sole first, then the upper, then a toe cap and laces.
                    g.fill(taper(off(heel, v, 0.018), off(tip, v, 0.014), 0.016, 0.014), with: .color(shirt.opacity(far ? 0.6 : 1)))
                    paint(taper(heel, tip, 0.046, 0.032), shoe)
                    paint(dot(off(tip, toe, -0.004), 0.017), far ? Color(white: 0.64) : Color(white: 0.86))
                    stroke(off(foot, toe, 0.012), off(off(foot, toe, 0.012), v, -0.016), 0.005, Color.black.opacity(0.28))
                    stroke(off(foot, toe, 0.026), off(off(foot, toe, 0.026), v, -0.014), 0.005, Color.black.opacity(0.28))
                }
            }
            func arm(_ shoulder: CGPoint, _ elbow: CGPoint, _ hand: CGPoint, far: Bool, holding: Bool) {
                // Shoulder, upper arm, forearm.
                let tone = far ? skinFar : skin
                var bones = [(shoulder, shoulder, 0.062, 0.062), (shoulder, elbow, 0.052, 0.04), (elbow, hand, 0.04, 0.027)]
                // A fist around a weight, or an open hand with a thumb.
                let reach = unit(elbow, hand)
                if holding {
                    bones.append((hand, hand, 0.056, 0.056))
                } else {
                    let thumb = off(off(hand, reach, 0.008), CGPoint(x: -reach.y, y: reach.x), 0.015)
                    bones.append((hand, off(hand, reach, 0.03), 0.03, 0.02))
                    bones.append((thumb, thumb, 0.018, 0.018))
                }
                limb(bones, tone, shade: skinShade)
                if rad {
                    // Sweatband on the wrist.
                    paint(taper(along(elbow, hand, 0.68), along(elbow, hand, 0.84), 0.042, 0.038), far ? trimFar : trim)
                }
            }

            // A pool of light on the floor, so she stands somewhere.
            let pool = CGRect(x: midX - side * 0.47, y: floorY - side * 0.06, width: side * 0.94, height: side * 0.15)
            g.fill(Path(ellipseIn: pool), with: .radialGradient(Gradient(colors: [Color.white.opacity(0.13), Color.white.opacity(0)]),
                                                                 center: CGPoint(x: pool.midX, y: pool.midY), startRadius: 0, endRadius: side * 0.47))

            // Shadow, mat and roller sit on the floor under her.
            let xs = pts.map { $0.x }
            let left = (xs.min() ?? 0) - 0.04 * s
            let right = (xs.max() ?? s) + 0.04 * s
            g.fill(Path(ellipseIn: CGRect(x: left - 0.03 * s, y: floorY - 0.004 * s, width: right - left + 0.06 * s, height: 0.06 * s)), with: .color(.black.opacity(0.16)))
            g.fill(Path(ellipseIn: CGRect(x: left + 0.03 * s, y: floorY + 0.004 * s, width: right - left - 0.06 * s, height: 0.036 * s)), with: .color(.black.opacity(0.26)))
            if onFloor {
                let mat = CGRect(x: left - 0.03 * s, y: floorY - 0.01 * s, width: right - left + 0.06 * s, height: 0.032 * s)
                g.fill(Path(roundedRect: mat, cornerRadius: 0.016 * s), with: .color((rad ? Era.purple : shirt).opacity(0.6)))
                g.fill(Path(roundedRect: CGRect(x: mat.minX + 0.01 * s, y: mat.minY + 0.004 * s, width: mat.width - 0.02 * s, height: 0.008 * s), cornerRadius: 0.004 * s), with: .color(Color.white.opacity(0.22)))
            }
            if prop == .roller {
                g.fill(dot(CGPoint(x: hip.x, y: floorY - 0.05 * s), 0.055), with: .color(trim.opacity(0.9)))
                g.fill(dot(CGPoint(x: hip.x, y: floorY - 0.05 * s), 0.022), with: .color(Color.black.opacity(0.35)))
            }

            // Seen from the front the shoulders and hips have width; from the side they sit on the spine.
            let spine = unit(neck, hip)
            let across = CGPoint(x: -spine.y, y: spine.x)
            let sw = front ? 0.082 : 0.0
            let hw = front ? 0.052 : 0.0
            let farShoulder = off(off(neck, across, sw), spine, 0.028)
            let nearShoulder = off(off(neck, across, -sw), spine, 0.028)
            let farHip = off(hip, across, hw)
            let nearHip = off(hip, across, -hw)
            // The way her chest and face point when seen from the side.
            let up = unit(neck, head)
            var face = CGPoint(x: up.y, y: -up.x)
            if flip { face = neg(face) }
            let back = neg(face)
            var chestWay = CGPoint(x: -spine.y, y: spine.x)
            if flip { chestWay = neg(chestWay) }

            // The side away from the viewer goes down first.
            // From the front both arms lie over the body, and a leg goes under it unless the knee is lifted.
            if !front { arm(farShoulder, pts[3], pts[4], far: true, holding: showWeights) }
            leg(farHip, pts[7], pts[8], far: true)
            let nearLegUnder = front && pts[9].y > hip.y + 0.03 * s
            if nearLegUnder { leg(nearHip, pts[9], pts[10], far: false) }
            if showWeights && !front { weight(pts[4], bar.opacity(0.7)) }

            if front {
                // Her ponytail falls behind one shoulder, so it is drawn before the body.
                let wide = CGPoint(x: -up.y, y: up.x)
                let tailTop = off(off(head, wide, -0.036), up, 0.0)
                let tailTip = CGPoint(x: tailTop.x - (0.034 - sway) * s, y: tailTop.y + (rad ? 0.1 : 0.15) * s)
                g.fill(taper(tailTop, tailTip, rad ? 0.07 : 0.046, rad ? 0.06 : 0.02), with: .color(hair))
            }

            // Body: a fitted top that narrows at the waist, over the hips.
            if front {
                func rim(_ f: Double, _ half: Double) -> CGPoint { off(along(neck, hip, f), across, half) }
                var torso = Path()
                torso.move(to: rim(0.05, 0.09))
                torso.addQuadCurve(to: rim(0.62, 0.058), control: rim(0.36, 0.074))
                torso.addQuadCurve(to: rim(1.04, 0.074), control: rim(0.86, 0.06))
                torso.addLine(to: rim(1.04, -0.074))
                torso.addQuadCurve(to: rim(0.62, -0.058), control: rim(0.86, -0.06))
                torso.addQuadCurve(to: rim(0.05, -0.09), control: rim(0.36, -0.074))
                torso.closeSubpath()
                form(torso, shirt, depth: 1.5)
                // A soft line under the bust.
                var bust = Path()
                bust.move(to: rim(0.36, 0.05))
                bust.addQuadCurve(to: rim(0.36, -0.05), control: rim(0.44, 0))
                g.stroke(bust, with: .color(Color.black.opacity(0.12)), style: StrokeStyle(lineWidth: 0.008 * s, lineCap: .round))
                // A scooped neckline shows the collarbone.
                var scoop = Path()
                scoop.move(to: rim(0.03, 0.05))
                scoop.addQuadCurve(to: rim(0.03, -0.05), control: rim(0.3, 0))
                scoop.closeSubpath()
                g.fill(scoop, with: .color(skin))
                stroke(rim(0.075, 0.034), rim(0.095, 0.008), 0.005, skinShade.opacity(0.3))
                stroke(rim(0.075, -0.034), rim(0.095, -0.008), 0.005, skinShade.opacity(0.3))
                // Hips, in the leggings, with a waistband.
                var seat = Path()
                seat.move(to: rim(0.8, 0.063))
                seat.addQuadCurve(to: rim(1.06, 0.078), control: rim(0.92, 0.066))
                seat.addLine(to: rim(1.06, -0.078))
                seat.addQuadCurve(to: rim(0.8, -0.063), control: rim(0.92, -0.066))
                seat.closeSubpath()
                g.fill(seat, with: .color(legNear))
                stroke(rim(0.815, 0.058), rim(0.815, -0.058), 0.008, Color.white.opacity(0.14))
                if rad { g.fill(taper(rim(0.78, 0.064), rim(0.78, -0.064), 0.026, 0.026), with: .color(trim)) }
            } else {
                // From the side: chest forward, seat back, a dip at the waist.
                let bust = off(along(neck, hip, 0.3), chestWay, 0.026)
                limb([(off(neck, spine, 0.02), along(neck, hip, 0.78), 0.1, 0.082), (bust, bust, 0.08, 0.08)], shirt, depth: 1.4)
                let rear = off(hip, neg(chestWay), 0.024)
                limb([(along(neck, hip, 0.78), hip, 0.084, 0.094), (rear, rear, 0.1, 0.1)], legNear, depth: 1.3)
                stroke(off(along(neck, hip, 0.78), chestWay, 0.04), off(along(neck, hip, 0.78), chestWay, -0.04), 0.008, Color.white.opacity(0.14))
                if rad { g.fill(taper(along(neck, hip, 0.72), along(neck, hip, 0.78), 0.086, 0.086), with: .color(trim)) }
            }

            // Neck.
            paint(taper(neck, off(head, up, -0.03), 0.04, 0.035), skin)
            g.fill(taper(off(neck, up, 0.012), off(head, up, -0.04), 0.036, 0.03), with: .color(skinShade.opacity(0.16)))
            let r = 0.054
            let eye = Color(red: 0.16, green: 0.10, blue: 0.10)
            let lips = Color(red: 0.78, green: 0.32, blue: 0.34)
            if front {
                let wide = CGPoint(x: -up.y, y: up.x)
                // Hair behind the head, then the face.
                // Kept high, so none of it shows below the jaw.
                g.fill(dot(off(head, up, 0.03), r + 0.006), with: .color(hair))
                if rad { g.fill(dot(off(off(head, wide, -0.066), up, 0.02), 0.046), with: .color(hair)) }
                // The neck again, over the hair behind it, so no hair shows under the jaw.
                g.fill(taper(neck, off(head, up, -0.03), 0.04, 0.035), with: .color(skin))
                g.fill(taper(off(neck, up, 0.012), off(head, up, -0.04), 0.036, 0.03), with: .color(skinShade.opacity(0.16)))
                // Ears, then an oval face with a chin.
                g.fill(dot(off(head, wide, r - 0.006), 0.012), with: .color(skin))
                g.fill(dot(off(head, wide, -(r - 0.006)), 0.012), with: .color(skin))
                var oval = Path()
                oval.move(to: off(off(head, wide, r - 0.008), up, 0.012))
                oval.addQuadCurve(to: off(head, up, -(r + 0.012)), control: off(off(head, wide, r - 0.008), up, -(r + 0.004)))
                oval.addQuadCurve(to: off(off(head, wide, -(r - 0.008)), up, 0.012), control: off(off(head, wide, -(r - 0.008)), up, -(r + 0.004)))
                oval.addQuadCurve(to: off(off(head, wide, r - 0.008), up, 0.012), control: off(head, up, r + 0.01))
                oval.closeSubpath()
                form(oval, skin, shade: skinShade, depth: 0.9)
                // Hair swept from a side part across the forehead.
                var fringe = Path()
                fringe.move(to: off(off(head, wide, r - 0.004), up, 0.006))
                fringe.addQuadCurve(to: off(off(head, wide, -(r - 0.004)), up, 0.012), control: off(off(head, wide, 0.012), up, r + 0.03))
                fringe.addQuadCurve(to: off(off(head, wide, 0.02), up, 0.034), control: off(off(head, wide, -0.02), up, 0.05))
                fringe.addQuadCurve(to: off(off(head, wide, r - 0.004), up, 0.006), control: off(off(head, wide, 0.04), up, 0.03))
                fringe.closeSubpath()
                g.fill(fringe, with: .color(hair))
                // Brows, eyes, a hint of a nose, a small smile.
                for sideways in [0.021, -0.021] {
                    let at = off(off(head, wide, sideways), up, -0.004)
                    stroke(off(off(at, up, 0.014), wide, -0.008), off(off(at, up, 0.016), wide, 0.008), 0.0045, hair.opacity(0.9))
                    if blink {
                        stroke(off(at, wide, -0.006), off(at, wide, 0.006), 0.004, eye)
                    } else {
                        g.fill(dot(at, 0.0068), with: .color(eye))
                        g.fill(dot(off(off(at, wide, 0.002), up, 0.002), 0.002), with: .color(Color.white.opacity(0.9)))
                    }
                }
                stroke(off(head, up, -0.016), off(off(head, up, -0.024), wide, 0.003), 0.004, skinShade.opacity(0.35))
                var smile = Path()
                smile.move(to: off(off(head, wide, -0.012), up, -0.036))
                smile.addQuadCurve(to: off(off(head, wide, 0.012), up, -0.036), control: off(head, up, -0.046))
                g.stroke(smile, with: .color(lips), style: StrokeStyle(lineWidth: 0.0055 * s, lineCap: .round))
                g.fill(dot(off(off(head, wide, 0.03), up, -0.024), 0.009), with: .color(Color(red: 0.95, green: 0.45, blue: 0.45).opacity(0.22)))
                g.fill(dot(off(off(head, wide, -0.03), up, -0.024), 0.009), with: .color(Color(red: 0.95, green: 0.45, blue: 0.45).opacity(0.22)))
            } else {
                // Hair over the top and back of the head; the ponytail hangs with gravity and sways.
                let knot = off(off(head, back, 0.042), up, 0.02)
                let drop = (rad ? 0.08 : 0.13) * s
                let hangs = knot.y + drop < floorY - 0.01 * s
                // Near the floor it trails along the mat instead of dropping through it.
                let tip = hangs ? CGPoint(x: knot.x + (back.x * 0.035 + sway) * s, y: knot.y + drop) : CGPoint(x: knot.x + up.x * drop * 0.9, y: min(floorY - 0.014 * s, knot.y + 0.03 * s))
                g.fill(taper(knot, tip, rad ? 0.07 : 0.044, rad ? 0.06 : 0.018), with: .color(hair))
                if rad { g.fill(dot(off(knot, back, 0.03), 0.046), with: .color(hair)) }
                g.fill(dot(off(off(head, back, 0.012), up, 0.008), r + 0.006), with: .color(hair))
                g.fill(taper(off(off(head, back, 0.02), up, 0.046), off(off(head, face, 0.012), up, 0.05), 0.008, 0.008), with: .color(Color.white.opacity(0.2)))
                // Skull, jaw and chin, nose, ear.
                g.fill(dot(off(off(head, face, 0.012), up, -0.004), r - 0.007), with: .color(skin))
                g.fill(taper(off(off(head, face, 0.016), up, -0.022), off(off(head, face, 0.03), up, -0.046), 0.05, 0.024), with: .color(skin))
                g.fill(taper(off(off(head, face, r - 0.004), up, -0.004), off(off(head, face, r + 0.014), up, -0.016), 0.02, 0.008), with: .color(skin))
                g.fill(dot(off(off(head, back, 0.004), up, -0.01), 0.012), with: .color(skin))
                g.fill(dot(off(off(head, back, 0.004), up, -0.01), 0.006), with: .color(skinShade.opacity(0.3)))
                // Fringe over the brow and a strand in front of the ear.
                g.fill(taper(off(off(head, face, 0.03), up, 0.042), off(off(head, back, 0.004), up, 0.05), 0.018, 0.026), with: .color(hair))
                g.fill(taper(off(off(head, back, 0.0), up, 0.02), off(off(head, back, 0.006), up, -0.004), 0.022, 0.012), with: .color(hair))
                // Brow, eye, mouth.
                let at = off(off(head, face, 0.032), up, 0.0)
                stroke(off(off(at, up, 0.015), face, -0.004), off(off(at, up, 0.016), face, 0.008), 0.004, hair.opacity(0.85))
                if blink {
                    stroke(off(at, face, -0.005), off(at, face, 0.005), 0.004, eye)
                } else {
                    g.fill(dot(at, 0.0065), with: .color(eye))
                }
                stroke(off(off(head, face, 0.034), up, -0.035), off(off(head, face, 0.044), up, -0.031), 0.005, lips)
                if !rad { g.fill(dot(knot, 0.017), with: .color(shirt)) }
            }
            if rad {
                // Headband across the brow.
                let brow = off(head, up, 0.026)
                let wide = CGPoint(x: -up.y, y: up.x)
                var band = Path()
                band.move(to: off(brow, wide, r + 0.004))
                band.addLine(to: off(brow, wide, -(r + 0.004)))
                g.stroke(band, with: .color(trim), style: StrokeStyle(lineWidth: 0.024 * s, lineCap: .butt))
            }

            // The side toward the viewer.
            if !nearLegUnder { leg(nearHip, pts[9], pts[10], far: false) }
            if prop == .band {
                // A loop around both legs, just above the knees.
                let a = along(pts[7], farHip, 0.18), b = along(pts[9], nearHip, 0.18)
                let mid = CGPoint(x: (a.x + b.x) / 2, y: (a.y + b.y) / 2)
                let half = max(0.06 * s, ((a.x - b.x) * (a.x - b.x) + (a.y - b.y) * (a.y - b.y)).squareRoot() / 2 + 0.045 * s)
                g.stroke(Path(ellipseIn: CGRect(x: mid.x - half, y: mid.y - 0.03 * s, width: half * 2, height: 0.06 * s)),
                         with: .color(rad ? Era.yellow : Look.party), lineWidth: 0.022 * s)
            }
            if prop == .slider {
                for foot in [pts[8], pts[10]] {
                    g.fill(Path(ellipseIn: CGRect(x: foot.x - 0.065 * s, y: foot.y + 0.03 * s, width: 0.13 * s, height: 0.028 * s)), with: .color(rad ? Era.yellow : Look.party))
                }
            }
            if front {
                arm(farShoulder, pts[3], pts[4], far: true, holding: showWeights)
                if showWeights { weight(pts[4], bar) }
            }
            arm(nearShoulder, pts[5], pts[6], far: false, holding: showWeights)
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
