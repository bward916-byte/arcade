import Foundation

// The kinds of day to pick from.
enum Kind: String, CaseIterable, Codable, Identifiable, Hashable {
    case arms, legs, upper, total, core, cardio, yoga, stretch
    case booty, aaa, cardioCore, flow, roll

    var id: String { rawValue }

    var title: String {
        switch self {
        case .arms: return "Arm Day"
        case .legs: return "Leg Day"
        case .upper: return "Upper Body"
        case .total: return "Total Body"
        case .core: return "Core"
        case .cardio: return "Cardio"
        case .yoga: return "Yoga"
        case .stretch: return "Stretch"
        case .booty: return "Booty"
        case .aaa: return "Arms, Abs & Booty"
        case .cardioCore: return "Cardio Core"
        case .flow: return "Cardio Flow"
        case .roll: return "Foam Roll"
        }
    }

    var symbol: String {
        switch self {
        case .arms: return "dumbbell.fill"
        case .legs: return "figure.strengthtraining.functional"
        case .upper: return "figure.strengthtraining.traditional"
        case .total: return "figure.cross.training"
        case .core: return "figure.core.training"
        case .cardio: return "figure.run"
        case .yoga: return "figure.yoga"
        case .stretch: return "figure.flexibility"
        case .booty: return "figure.step.training"
        case .aaa: return "figure.mixed.cardio"
        case .cardioCore: return "figure.highintensity.intervaltraining"
        case .flow: return "figure.dance"
        case .roll: return "figure.rolling"
        }
    }

    var blurb: String {
        switch self {
        case .arms: return "Biceps, triceps, shoulders"
        case .legs: return "Quads, hamstrings, glutes"
        case .upper: return "Chest, back, shoulders"
        case .total: return "Head to toe"
        case .core: return "Abs and lower back"
        case .cardio: return "Intervals, no equipment"
        case .yoga: return "A steady flow"
        case .stretch: return "Loosen up and recover"
        case .booty: return "Glutes and hamstrings"
        case .aaa: return "Three in one"
        case .cardioCore: return "Sweat, then abs, repeat"
        case .flow: return "One move, then two, then three"
        case .roll: return "Work out the knots"
        }
    }

    var needs: String {
        switch self {
        case .arms, .legs, .upper, .total, .booty, .aaa: return "Dumbbells"
        case .core, .yoga, .stretch, .cardioCore: return "A mat"
        case .cardio, .flow: return "Nothing"
        case .roll: return "A foam roller"
        }
    }

    // Held poses done one after another, as opposed to sets or intervals.
    var isFlow: Bool { self == .yoga || self == .stretch || self == .roll }
    // Interval days, which get a little more rest between moves.
    var isCardio: Bool { self == .cardio || self == .cardioCore || self == .flow }

    // What each day of the week is for, Sunday first.
    static let week: [Kind] = [.yoga, .total, .booty, .cardioCore, .aaa, .legs, .flow]

    static func today(_ date: Date = Date()) -> Kind {
        week[(Calendar.current.component(.weekday, from: date) - 1) % 7]
    }

    // How the kinds are grouped on the home screen.
    static let groups: [(String, [Kind])] = [
        ("Strength", [.total, .booty, .aaa, .legs, .arms, .upper, .core]),
        ("Cardio", [.cardioCore, .flow, .cardio]),
        ("Recover", [.yoga, .stretch, .roll]),
    ]
}

// Extra kit a move may call for. Dumbbells are not listed; they are the default on strength days.
enum Gear: String {
    case none, band, slider, roller
}

enum Length: Int, CaseIterable, Identifiable {
    case short, medium, long
    var id: Int { rawValue }
    var title: String { ["Short", "Medium", "Long"][rawValue] }
}

// One exercise. Either counted in reps or held for seconds.
struct Move {
    let name: String
    let cue: String
    var reps = 15
    var seconds = 0
    var sides = false
    // A tougher move, only dealt out at the Advanced level.
    var hard = false
    var gear = Gear.none

    static func r(_ name: String, _ cue: String, reps: Int = 15, sides: Bool = false, hard: Bool = false, gear: Gear = .none) -> Move {
        Move(name: name, cue: cue, reps: reps, seconds: 0, sides: sides, hard: hard, gear: gear)
    }

    static func t(_ name: String, _ cue: String, _ seconds: Int = 40, sides: Bool = false, hard: Bool = false, gear: Gear = .none) -> Move {
        Move(name: name, cue: cue, reps: 0, seconds: seconds, sides: sides, hard: hard, gear: gear)
    }

    var amount: String {
        if seconds > 0 { return sides ? "\(seconds) sec each side" : "\(seconds) sec" }
        return sides ? "\(reps) each side" : "\(reps) reps"
    }
}

enum Library {
    static let warmup: [Move] = [
        .t("March in Place", "Easy pace. Swing your arms.", 30),
        .t("Arm Circles", "Big circles, forward then back.", 30),
        .t("Bodyweight Squats", "Slow and easy. Sit back into your heels.", 30),
    ]

    static let arms: [Move] = [
        .r("Biceps Curl", "Elbows pinned to your sides. Lower slowly."),
        .r("Hammer Curl", "Palms face each other the whole way."),
        .r("Wide Curl", "Elbows in, hands out wide. Curl to the shoulders."),
        .r("Zottman Curl", "Curl up palms up, turn them over, lower palms down.", reps: 12),
        .r("Triceps Kickback", "Hinge forward, elbows high, press back until straight."),
        .r("Overhead Triceps Extension", "One weight in both hands. Elbows point up."),
        .r("Skull Crusher", "On your back. Bend only at the elbows."),
        .r("Chair Dip", "Hands on a chair behind you. Elbows straight back.", reps: 12),
        .r("Close-Grip Push-Up", "Hands under shoulders, elbows brush your ribs.", reps: 10),
        .r("Shoulder Press", "Press straight up. Ribs down, no arching.", reps: 12),
        .r("Lateral Raise", "Lead with the elbows, stop at shoulder height.", reps: 12),
        .r("Front Raise", "Straight arms to shoulder height. No swinging.", reps: 12),
        .r("Arnold Press", "Start palms facing you, rotate as you press.", reps: 12),
        .r("Upright Row", "Pull to the chest. Elbows lead, higher than hands.", reps: 12),
        .r("Rear Delt Fly", "Hinge forward, soft elbows, squeeze the shoulder blades.", reps: 12),
        .r("Concentration Curl", "Seated, elbow braced on the inner thigh. Squeeze at the top.", reps: 12, sides: true),
        .r("Reverse Curl", "Palms down the whole way. Forearms will talk to you."),
        .r("Curl to Press", "Curl up, turn the palms, press overhead. One smooth move.", reps: 12),
        .r("Triceps Push-Up", "Elbows tight to the ribs, chest to the floor.", reps: 10, hard: true),
        .r("Diamond Push-Up", "Thumbs and fingers make a diamond under your chest.", reps: 8, hard: true),
        .r("Slow Curl", "Three counts up, three counts down. No rushing.", reps: 10, hard: true),
        .r("Bent-Over Lateral Raise", "Hinge forward, lift out to the sides, pause at the top.", reps: 12, hard: true),
        .r("Cross-Body Hammer Curl", "Curl each weight across toward the opposite shoulder.", reps: 12),
        .r("Drag Curl", "Drag the weights up your sides, elbows going back."),
        .r("Tate Press", "On your back, elbows wide. Lower the weights to your chest and press.", reps: 12),
        .r("Front-to-Side Raise", "Raise to the front, open to the sides, lower. Light weights.", reps: 10),
        .r("Around the World", "Sweep the weights in a big circle from hips to overhead.", reps: 10),
        .r("Scaption Raise", "Thumbs up, arms out at a slight angle. Lift to shoulder height.", reps: 12),
        .r("Banded Pull-Apart", "Loop in both hands, arms straight out. Pull it wide.", gear: .band),
        .r("Banded Triceps Press-Down", "One hand pins the loop at your chest, the other presses down.", reps: 12, sides: true, gear: .band),
    ]

    static let upper: [Move] = [
        .r("Push-Up", "Body in one line. Drop to the knees if you need to.", reps: 12),
        .r("Bent-Over Row", "Flat back. Pull the weights to your hips."),
        .r("Floor Chest Press", "On your back, press up over the chest."),
        .r("Floor Chest Fly", "Soft elbows. Open wide, squeeze back together.", reps: 12),
        .r("Renegade Row", "Plank on the weights. Row without rocking the hips.", reps: 8, sides: true),
        .r("Single-Arm Row", "One hand on a chair. Pull the elbow past your ribs.", reps: 12, sides: true),
        .r("Shoulder Press", "Press straight up. Ribs down, no arching.", reps: 12),
        .r("Pullover", "On your back, lower one weight behind your head, pull it back over.", reps: 12),
        .r("Reverse Fly", "Hinge forward and open the arms wide.", reps: 12),
        .r("Plank Shoulder Tap", "Feet wide. Tap each shoulder, hips still.", reps: 10, sides: true),
        .r("Push Press", "Small dip of the knees, then drive the weights overhead.", reps: 12),
        .r("W Raise", "Elbows bent at your sides, lift into a W. Squeeze.", reps: 12),
        .r("Superman Pull", "Face down, chest up, pull the elbows to your ribs.", reps: 12),
        .r("Incline Push-Up", "Hands on a chair or counter. Body in one line.", reps: 12),
        .r("Wide Push-Up", "Hands wider than the shoulders. Chest does the work.", reps: 12),
        .r("Dumbbell Shrug", "Shoulders straight up to the ears, slow on the way down."),
        .r("Pike Push-Up", "Hips high in an upside-down V. Lower the top of your head to the floor.", reps: 8, hard: true),
        .r("Decline Push-Up", "Feet up on a chair, hands on the floor.", reps: 8, hard: true),
        .r("Push-Up to Side Plank", "Push up, then turn and reach one arm to the ceiling.", reps: 6, sides: true, hard: true),
        .r("Dumbbell Snatch", "From the floor to overhead in one pull. Hips drive it.", reps: 8, sides: true, hard: true),
        .r("Chest Squeeze Press", "Press the weights together the whole way up and down.", reps: 12),
        .r("Single-Arm Chest Press", "One side at a time. Keep the hips flat on the floor.", reps: 12, sides: true),
        .r("Wide Row", "Hinge forward, elbows flare out to the sides as you pull.", reps: 12),
        .r("Reverse-Grip Row", "Palms forward, pull the weights to your waist."),
        .r("Slider Push-Up Reach", "Slide one hand forward as you lower, pull it back as you press.", reps: 6, sides: true, hard: true, gear: .slider),
    ]

    static let legs: [Move] = [
        .r("Goblet Squat", "One weight at the chest. Sit down between your heels."),
        .r("Reverse Lunge", "Step back, both knees to ninety. Drive up through the front heel.", reps: 12, sides: true),
        .r("Romanian Deadlift", "Soft knees, hips back, weights close to your legs."),
        .r("Sumo Squat", "Wide stance, toes out. Chest tall."),
        .r("Glute Bridge", "Weight on the hips. Squeeze at the top for a beat."),
        .r("Single-Leg Bridge", "One foot in the air. Keep the hips level.", reps: 12, sides: true),
        .r("Curtsy Lunge", "Step back and across. Front knee tracks over the toes.", reps: 12, sides: true),
        .r("Side Lunge", "Step wide, sit into one hip, other leg straight.", reps: 12, sides: true),
        .r("Calf Raise", "All the way up, slow on the way down.", reps: 20),
        .r("Split Squat", "Staggered stance. Straight down and up.", reps: 12, sides: true),
        .r("Fire Hydrant", "On all fours. Lift the bent knee out to the side.", sides: true),
        .r("Donkey Kick", "On all fours. Press the heel to the ceiling.", sides: true),
        .r("Squat Pulse", "Stay low. Small pulses, no standing up.", reps: 20),
        .r("Good Morning", "Weight at the chest. Hinge at the hips with a flat back."),
        .t("Wall Sit", "Back on the wall, thighs level. Hold.", 45),
        .r("Walking Lunge", "Step forward into each lunge and keep travelling.", reps: 10, sides: true),
        .r("Step-Up", "Whole foot on the step. Stand tall at the top.", reps: 12, sides: true),
        .r("Hip Thrust", "Shoulders on a couch, weight on the hips. Drive up and squeeze.", reps: 15),
        .r("Sumo Deadlift", "Wide stance, weights between the feet, flat back."),
        .r("Bulgarian Split Squat", "Back foot up on a chair. Drop straight down.", reps: 10, sides: true, hard: true),
        .r("Single-Leg Deadlift", "Hinge on one leg, the other reaches back. Hips stay square.", reps: 10, sides: true, hard: true),
        .r("Jump Lunge", "Lunge, jump, land in the other lunge. Soft knees.", reps: 8, sides: true, hard: true),
        .r("Pistol Squat", "One leg out front, sit down on the other. Hold a chair if you need to.", reps: 5, sides: true, hard: true),
        .r("Cossack Squat", "Wide stance. Sink onto one heel, other leg long with toes up.", reps: 8, sides: true, hard: true),
        .r("Dumbbell Front Squat", "Weights racked on the shoulders, elbows up. Sit straight down.", reps: 12),
        .r("Suitcase Squat", "Weights at your sides like luggage. Chest tall."),
        .r("Heel-Elevated Squat", "Heels on a book or plate. Knees travel forward."),
        .r("Stiff-Leg Deadlift", "Legs nearly straight, weights slide down the shins."),
        .r("Staggered Deadlift", "One foot back on its toes. Hinge over the front leg.", reps: 12, sides: true),
        .r("Goblet Side Lunge", "Weight at the chest. Step wide and sit into the hip.", reps: 10, sides: true),
        .r("Weighted Step-Up", "A weight in each hand. Drive through the whole foot.", reps: 10, sides: true),
        .r("Weighted Calf Raise", "Weights at your sides. Pause at the top.", reps: 20),
        .r("Banded Squat", "Loop above the knees. Press them out all the way down.", gear: .band),
        .t("Banded Side Step", "Loop at the ankles, low stance. Step wide, follow slowly.", 40, gear: .band),
        .r("Slider Reverse Lunge", "Slide the back foot away and pull it home.", reps: 12, sides: true, gear: .slider),
        .r("Slider Side Lunge", "Slide one foot out to the side as you sit back.", reps: 12, sides: true, gear: .slider),
    ]

    static let core: [Move] = [
        .r("Crunch", "Chin off the chest. Lift the shoulder blades.", reps: 20),
        .r("Bicycle Crunch", "Elbow to opposite knee. Slow beats fast.", reps: 15, sides: true),
        .t("Plank", "Elbows under shoulders. Squeeze everything.", 45),
        .t("Side Plank", "Stack the feet, lift the hips. Hold.", 30, sides: true),
        .r("Leg Raise", "Low back pressed to the floor. Lower slowly."),
        .r("Russian Twist", "Lean back, feet up if you can. Turn the shoulders.", reps: 15, sides: true),
        .r("Dead Bug", "Opposite arm and leg reach away. Low back stays down.", reps: 10, sides: true),
        .t("Mountain Climbers", "Hands under shoulders. Drive the knees.", 30),
        .t("Flutter Kicks", "Legs low, small quick kicks.", 30),
        .r("Bird Dog", "Opposite arm and leg reach long. Pause at the top.", reps: 10, sides: true),
        .r("Reverse Crunch", "Curl the hips off the floor toward your chest."),
        .r("V-Up", "Hands and feet meet over the hips.", reps: 12),
        .r("Heel Taps", "Shoulders up. Reach side to side for the heels.", reps: 15, sides: true),
        .r("Toe Touch", "Legs straight up. Reach for your toes.", reps: 15),
        .r("Sit-Up", "All the way up, slow on the way down.", reps: 15),
        .t("Bear Hold", "On all fours, knees an inch off the floor. Hold.", 30),
        .t("Hollow Hold", "Low back down, arms and legs long and just off the floor.", 30, hard: true),
        .r("Plank Up-Down", "From elbows up to hands and back. Hips quiet.", reps: 8, sides: true, hard: true),
        .r("Side Plank Dip", "Side plank. Drop the hip to the floor and lift.", reps: 10, sides: true, hard: true),
        .r("Windshield Wipers", "Legs up, lower them side to side under control.", reps: 8, sides: true, hard: true),
        .r("Weighted Sit-Up", "One weight hugged to the chest. All the way up.", reps: 12),
        .r("Weighted Russian Twist", "One weight in both hands, tap it beside each hip.", reps: 12, sides: true),
        .r("Weighted Toe Touch", "Legs up, reach one weight to your toes.", reps: 12),
        .r("Dumbbell Side Bend", "One weight at your side. Slide it down the leg and back up.", reps: 15, sides: true),
        .r("Wood Chop", "One weight, from outside the knee up across to the far shoulder.", reps: 12, sides: true),
        .r("Halo", "Circle one weight around your head. Ribs stay down.", reps: 8, sides: true),
        .r("Plank Pull-Through", "In a plank, drag the weight across under your chest.", reps: 8, sides: true, hard: true),
        .t("Slider Mountain Climbers", "Feet on the sliders, glide the knees in and out.", 30, gear: .slider),
        .r("Slider Knee Tuck", "Plank on the sliders. Pull both knees to your chest.", reps: 12, gear: .slider),
        .r("Slider Pike", "Plank on the sliders. Hips to the ceiling, legs straight.", reps: 10, hard: true, gear: .slider),
        .t("Banded Mountain Climbers", "Loop around both feet. Drive the knees against it.", 30, gear: .band),
    ]

    static let compound: [Move] = [
        .r("Squat to Press", "Squat, then drive the weights overhead as you stand.", reps: 12),
        .r("Lunge with Curl", "Step back into a lunge and curl at the bottom.", reps: 10, sides: true),
        .r("Deadlift to Row", "Hinge down, row both weights, stand tall.", reps: 12),
        .r("Thruster", "Deep squat, one smooth drive to overhead.", reps: 12),
        .r("Man Maker", "Push-up, row each side, jump in, stand and press.", reps: 8),
        .r("Burpee", "Chest to the floor, jump the feet in, jump up.", reps: 10),
        .r("Dumbbell Swing", "Hike it back, snap the hips, float it to chest height.", reps: 15),
        .r("Squat Thrust", "Hands down, jump back to plank, jump in, stand.", reps: 10),
        .r("Clean and Press", "Pull from the floor to the shoulders, then press overhead.", reps: 10, hard: true),
        .r("Devil Press", "Burpee on the weights, then swing them overhead in one go.", reps: 6, hard: true),
        .r("Turkish Get-Up", "From lying to standing with one weight held overhead. Slow.", reps: 3, sides: true, hard: true),
        .r("Squat, Curl and Press", "Squat, stand and curl, then press overhead.", reps: 10),
        .r("Reverse Lunge to Press", "Step back, and press overhead as you stand.", reps: 10, sides: true),
        .r("Curtsy Lunge to Curl", "Curtsy down, curl at the bottom.", reps: 10, sides: true),
        .t("Farmer Carry", "Heavy weights at your sides. Walk tall, shoulders back.", 40),
    ]

    static let cardio: [Move] = [
        .t("Jumping Jacks", "Light on your feet. Full arm swing."),
        .t("High Knees", "Knees to hip height. Pump the arms."),
        .t("Butt Kicks", "Quick feet, heels to your seat."),
        .t("Skaters", "Leap side to side. Reach for the floor."),
        .t("Squat Jumps", "Land soft, straight into the next squat."),
        .t("Burpees", "Your pace. Keep moving."),
        .t("Mountain Climbers", "Hands under shoulders. Drive the knees."),
        .t("Fast Feet", "Low stance, feet as quick as you can."),
        .t("Invisible Jump Rope", "Small hops, wrists turning."),
        .t("Lateral Shuffle", "Stay low. Three steps and touch the floor."),
        .t("Plank Jacks", "Plank position. Jump the feet out and in."),
        .t("Tuck Jumps", "Knees up to the chest. Land soft."),
        .t("Boxer Shuffle", "Bounce and throw quick punches."),
        .t("Frog Jumps", "Deep squat, jump forward, shuffle back."),
        .t("Star Jumps", "Explode up into an X."),
        .t("Switch Lunges", "Jump and swap legs. Step it if you need to."),
        .t("Bear Crawl", "Knees an inch off the floor. Forward and back."),
        .t("Speed Squats", "Fast and full depth."),
        .t("Lateral Hops", "Feet together, hop side to side over a line."),
        .t("Step Jacks", "A jack without the jump. Step out, step in, arms up."),
        .t("Jump Lunges", "Switch legs in the air. Land soft.", hard: true),
        .t("Sprawls", "Hands down, kick back, chest low, pop up.", hard: true),
        .t("Broad Jumps", "Jump forward as far as you can, shuffle back.", hard: true),
        .t("Burpee Tuck Jumps", "A burpee with the knees pulled up on the jump.", hard: true),
        .t("Banded Jacks", "Loop at the ankles. Jacks get a lot harder.", 40, gear: .band),
        .t("Slider Skaters", "One foot on a slider. Glide it back and across, then switch.", 40, gear: .slider),
    ]

    // Flows run top to bottom, in this order.
    static let yoga: [Move] = [
        .t("Mountain Pose", "Stand tall. Slow breaths through the nose."),
        .t("Forward Fold", "Hang heavy. Bend the knees as much as you like."),
        .t("Halfway Lift", "Flat back, hands on shins. Long spine."),
        .t("Plank", "Shoulders over wrists. Strong legs."),
        .t("Low Cobra", "Elbows in. Lift the chest with your back, not your hands."),
        .t("Downward Dog", "Hips high, heels heavy. Pedal the feet."),
        .t("Low Lunge", "Back knee down. Sink the hips, reach up.", sides: true),
        .t("Warrior One", "Back heel down, hips square, arms overhead.", sides: true),
        .t("Warrior Two", "Open the hips. Front knee over the ankle.", sides: true),
        .t("Reverse Warrior", "Back hand slides down the leg, front arm reaches up.", sides: true),
        .t("Side Angle", "Front forearm on the thigh, top arm reaches over your ear.", sides: true),
        .t("Triangle", "Both legs straight. Reach forward, then down.", sides: true),
        .t("Chair Pose", "Sit back, arms up, weight in the heels."),
        .t("Crow Pose", "Hands down, knees on the backs of your arms, tip forward and float.", hard: true),
        .t("Boat Pose", "Balance on your seat, legs and chest lifted in a V."),
        .t("Tree Pose", "Foot on the calf or thigh, never the knee.", sides: true),
        .t("Pigeon", "Front shin across the mat. Fold forward and breathe.", sides: true),
        .t("Cat and Cow", "On all fours. Round up, then arch, with the breath."),
        .t("Child's Pose", "Knees wide, forehead down, arms long."),
        .t("Bridge", "Feet under knees. Lift the hips, clasp the hands."),
        .t("Supine Twist", "Knees drop one way, look the other.", sides: true),
        .t("Happy Baby", "Hold the feet. Rock side to side."),
        .t("Savasana", "Flat on your back. Let everything go."),
    ]

    static let stretch: [Move] = [
        .t("Neck Rolls", "Slow half circles, ear to shoulder."),
        .t("Cross-Body Shoulder", "Pull the arm across the chest.", sides: true),
        .t("Triceps Stretch", "Elbow up by your ear, press gently.", sides: true),
        .t("Chest Opener", "Clasp the hands behind you and lift."),
        .t("Cat and Cow", "On all fours. Round up, then arch."),
        .t("Child's Pose", "Knees wide, forehead down, arms long."),
        .t("Thread the Needle", "On all fours. One arm slides under, shoulder to the floor.", sides: true),
        .t("Hamstring Fold", "Seated, legs long. Reach for the feet."),
        .t("Quad Stretch", "On your side. Pull the heel to your seat.", sides: true),
        .t("Figure Four", "On your back, ankle over the knee, pull in.", sides: true),
        .t("Hip Flexor", "Half kneeling. Tuck the tailbone and lean in.", sides: true),
        .t("Butterfly", "Soles together, knees wide. Sit tall."),
        .t("Seated Twist", "One knee up, turn toward it.", sides: true),
        .t("Calf Stretch", "Hands on a wall, back heel down.", sides: true),
        .t("Full-Body Reach", "On your back. Fingers and toes as far apart as they go."),
    ]

    // Glute work that only turns up on booty days.
    static let bootyOnly: [Move] = [
        .r("Butterfly Bridge", "On your back, soles together, knees wide. Lift and squeeze.", reps: 20),
        .r("Donkey Kick Pulse", "Heel at the ceiling. Tiny pulses at the top.", reps: 20, sides: true),
        .r("Rainbow Kick", "On all fours, sweep a straight leg in an arc from side to side.", reps: 12, sides: true),
        .r("Sumo Squat Pulse", "Wide stance, stay low, small pulses.", reps: 20),
        .r("Single-Leg Hip Thrust", "Shoulders on a couch, one foot down. Drive up.", reps: 10, sides: true, hard: true),
        .r("Banded Glute Bridge", "Loop above the knees. Press out as you lift.", reps: 20, gear: .band),
        .r("Banded Clamshell", "On your side, knees bent, feet together. Open the top knee.", reps: 15, sides: true, gear: .band),
        .r("Banded Donkey Kick", "Loop around both feet. Press one heel to the ceiling.", reps: 15, sides: true, gear: .band),
        .r("Banded Fire Hydrant", "Loop above the knees. Lift the bent knee out to the side.", reps: 15, sides: true, gear: .band),
        .t("Banded Monster Walk", "Loop above the knees. Wide steps forward and back.", 40, gear: .band),
        .r("Slider Hamstring Curl", "On your back, heels on sliders. Lift the hips and pull the heels in.", reps: 12, hard: true, gear: .slider),
    ]

    static var booty: [Move] {
        let borrowed = ["Glute Bridge", "Single-Leg Bridge", "Curtsy Lunge", "Fire Hydrant", "Donkey Kick", "Hip Thrust", "Romanian Deadlift",
                        "Sumo Squat", "Good Morning", "Step-Up", "Sumo Deadlift", "Single-Leg Deadlift", "Bulgarian Split Squat",
                        "Banded Squat", "Banded Side Step", "Slider Reverse Lunge", "Staggered Deadlift"]
        return bootyOnly + legs.filter { borrowed.contains($0.name) }
    }

    // Slow passes over a foam roller, top to bottom.
    static let roll: [Move] = [
        .t("Roll the Calves", "Sit with the roller under your calves. Lift the hips and glide.", 45, gear: .roller),
        .t("Roll the Hamstrings", "Roller under the backs of your thighs. Small slow passes.", 45, gear: .roller),
        .t("Roll the Glutes", "Sit on the roller, cross one ankle over the knee, lean into that side.", 40, sides: true, gear: .roller),
        .t("Roll the Outer Thigh", "On your side, roller under the outer thigh. Hip to knee.", 40, sides: true, gear: .roller),
        .t("Roll the Quads", "Face down on your elbows, roller under the thighs.", 45, gear: .roller),
        .t("Roll the Hip Flexors", "Face down, roller just under one hip bone. Breathe into it.", 30, sides: true, gear: .roller),
        .t("Roll the Upper Back", "Roller across the shoulder blades, hands behind your head.", 45, gear: .roller),
        .t("Roll the Lats", "On your side, arm overhead, roller under the armpit.", 30, sides: true, gear: .roller),
    ]

    // Silly ones, dropped into a workout as a surprise.
    static let funny: [Move] = [
        .t("The Sprinkler", "One hand behind your head, the other arm out. Tick, tick, tick across the lawn.", 20),
        .t("The Lawnmower", "Pull the cord a few times, then push it around the yard.", 20),
        .t("The Shopping Cart", "Push the cart, grab things off the shelf, toss them in.", 20),
        .t("Disco Fever", "Point to the sky, point to the floor. Hips are required.", 20),
        .t("The Running Man", "Slide the feet, pump the arms. It is 1990 again.", 20),
        .t("Raise the Roof", "Palms up, push that ceiling. Bounce the knees.", 20),
        .t("Air Guitar Solo", "Knees bent, big windmill arm. Face of pure effort.", 20),
        .t("The Chicken Dance", "Beak, wings, tail feathers, clap. You know the rest.", 20),
        .t("The Twist", "Squash a bug with each foot. Get low.", 20),
        .t("The Robot", "Stiff arms, sharp turns. Beep boop.", 20),
        .t("The Cabbage Patch", "Fists together, stir the big pot.", 20),
        .t("Victory Lap", "Jog a little circle with your arms in the air. You earned it.", 20),
        .t("The Swim", "Freestyle, backstroke, then hold your nose and sink.", 20),
        .t("Hula Hoop", "No hoop needed. Big circles with the hips.", 20),
        .t("Bus Driver", "Big wheel, honk the horn, wave to the passengers.", 20),
        .t("Slow-Motion Replay", "Run in slow motion. Finish-line face. Slowest time wins.", 20),
        .t("T-Rex Stomp", "Tiny arms, big stomps. Roar if you must.", 20),
        .t("Fishing Reel", "Cast the line, reel in the big one. It is a fighter.", 20),
    ]

    // Extra silly ones that only turn up in the 80s.
    static let radFunny: [Move] = [
        .t("The Grapevine", "Step, cross behind, step, clap. Big aerobics smile.", 20),
        .t("Step Touch and Clap", "Side to side, clap on every touch. Class is in session.", 20),
        .t("The Moonwalk", "Slide backward like the floor is glass.", 20),
        .t("The Worm", "Or just think about it very hard while wiggling.", 20),
        .t("Big Hair Flip", "Whip it side to side. Hairspray will hold.", 20),
        .t("Boombox Strut", "Boombox on the shoulder, strut like you own the block.", 20),
    ]

    // The silly moves in play right now.
    static var sillies: [Move] { Era.on ? funny + radFunny : funny }

    // The lists as shown when designing a workout.
    static let categories: [(String, [Move])] = [
        ("Arms", arms), ("Upper Body", upper), ("Legs", legs), ("Booty", bootyOnly), ("Core", core), ("Full Body", compound),
        ("Cardio", cardio), ("Yoga", yoga), ("Stretch", stretch), ("Foam Roll", roll), ("Just for Fun", funny + radFunny),
    ]

    static func find(_ name: String) -> Move? {
        for (_, list) in categories {
            if let move = list.first(where: { $0.name == name }) { return move }
        }
        return nil
    }

    static func pool(_ kind: Kind) -> [Move] {
        switch kind {
        case .arms: return arms
        case .legs: return legs
        case .upper: return upper
        case .core: return core
        case .cardio: return cardio
        case .yoga: return yoga
        case .stretch: return stretch
        case .booty: return booty
        case .roll: return roll
        case .flow: return cardio
        case .aaa:
            return Array(arms.shuffled().prefix(6)) + Array(core.shuffled().prefix(6)) + Array(booty.shuffled().prefix(6))
        case .cardioCore:
            return Array(cardio.shuffled().prefix(9)) + Array(core.shuffled().prefix(9))
        case .total:
            // Some of everything, with the big compound moves always in the mix.
            return Array(arms.shuffled().prefix(3)) + Array(upper.shuffled().prefix(3))
                + Array(legs.shuffled().prefix(4)) + Array(core.shuffled().prefix(3)) + compound
        }
    }
}

// A group of moves done for a number of rounds.
struct Block: Identifiable {
    let id = UUID()
    let title: String
    let rounds: Int
    let moves: [Move]
    // Done straight through with no rests, like a stretch.
    var flow = false
}

// One screen of the workout: a move, one side of a move, or a rest.
struct Step: Identifiable {
    let id = UUID()
    let title: String
    let amount: String
    let cue: String
    let label: String
    let seconds: Int
    let rest: Bool
    let block: Int
    // True when the next step follows straight on, with no rest between.
    var flows = false
    // True for a surprise silly move.
    var fun = false
}

// A workout the owner of the phone put together.
struct CustomWorkout: Codable, Identifiable, Hashable {
    var id = UUID()
    var name: String
    var moves: [String]
    var rounds: Int
}

struct Workout: Identifiable {
    let id = UUID()
    let kind: Kind
    let title: String
    let isCustom: Bool
    let blocks: [Block]
    let steps: [Step]
    // Set when this is the day's workout in the 80-day challenge.
    var challengeDay: Int? = nil

    var minutes: Int {
        let total = steps.reduce(0) { $0 + ($1.seconds > 0 ? $1.seconds : ($1.amount.contains("each") ? 70 : 40)) }
        return max(1, Int((Double(total) / 60).rounded()))
    }

    var moveCount: Int { steps.filter { !$0.rest }.count }
    var surprises: Int { steps.filter { $0.fun }.count }
    // Dumbbells are drawn only on days that use them.
    var usesWeights: Bool { isCustom || kind.needs == "Dumbbells" }
}

// Eighty days, six workouts a week and a rest day, in three phases that get harder.
enum Challenge {
    static let days = 80
    private static let rotation: [Kind?] = [.total, .booty, .cardioCore, .aaa, .legs, .flow, nil]

    static var done: Int { UserDefaults.standard.integer(forKey: "challengeDone") }
    // The day that is up next, 1 to 80.
    static var next: Int { min(days, done + 1) }
    static var finished: Bool { done >= days }

    static func phase(_ day: Int) -> Int { day <= 26 ? 1 : (day <= 52 ? 2 : 3) }

    // What a given day calls for. No kind means a rest day.
    static func plan(_ day: Int) -> (kind: Kind?, phase: Int, length: Length, advanced: Bool) {
        let p = phase(day)
        return (rotation[(max(1, day) - 1) % 7], p, p == 3 ? .long : .medium, p >= 2)
    }

    static func complete(_ day: Int) {
        if day == done + 1 { UserDefaults.standard.set(day, forKey: "challengeDone") }
    }
}

// The choices that shape a workout, as set on the phone.
struct Options {
    var funny = true
    var advanced = false
    var cooldown = false
    // 0 short, 1 normal, 2 long.
    var rest = 1
    var bands = false
    var sliders = false

    static var saved: Options {
        let d = UserDefaults.standard
        return Options(funny: d.object(forKey: "funny") as? Bool ?? true,
                       advanced: d.bool(forKey: "advanced"),
                       cooldown: d.bool(forKey: "cooldown"),
                       rest: d.object(forKey: "rest") as? Int ?? 1,
                       bands: d.bool(forKey: "bands"),
                       sliders: d.bool(forKey: "sliders"))
    }

    var restSeconds: Int { [8, 15, 25][min(2, max(0, rest))] }

    // Whether a move may be dealt, given the kit she has and the moves she has hidden.
    func allows(_ move: Move) -> Bool {
        if move.gear == .band && !bands { return false }
        if move.gear == .slider && !sliders { return false }
        return !Hidden.names.contains(move.name)
    }
}

// Moves she never wants to see again.
enum Hidden {
    private static let key = "hiddenMoves"

    static var names: Set<String> {
        Set(UserDefaults.standard.stringArray(forKey: key) ?? [])
    }

    static func add(_ name: String) {
        var all = names
        all.insert(name)
        UserDefaults.standard.set(Array(all).sorted(), forKey: key)
    }

    static func clear() {
        UserDefaults.standard.removeObject(forKey: key)
    }
}

// The weight last used for each move, in pounds.
enum Weights {
    private static let key = "weights"

    static func get(_ move: String) -> Int {
        (UserDefaults.standard.dictionary(forKey: key)?[move] as? Int) ?? 10
    }

    static func set(_ move: String, _ pounds: Int) {
        var all = UserDefaults.standard.dictionary(forKey: key) ?? [:]
        all[move] = pounds
        UserDefaults.standard.set(all, forKey: key)
    }
}

// What she has lifted on each move, one entry a workout, oldest first. The last twelve are kept.
enum Lifts {
    private static let key = "lifts"

    static func history(_ move: String) -> [Int] {
        (UserDefaults.standard.dictionary(forKey: key)?[move] as? [Int]) ?? []
    }

    // Adds an entry and says whether it beat every one before it.
    @discardableResult
    static func add(_ move: String, _ pounds: Int) -> Bool {
        guard pounds > 0 else { return false }
        var all = UserDefaults.standard.dictionary(forKey: key) ?? [:]
        var list = (all[move] as? [Int]) ?? []
        let record = !list.isEmpty && pounds > (list.max() ?? 0)
        list.append(pounds)
        all[move] = Array(list.suffix(12))
        UserDefaults.standard.set(all, forKey: key)
        return record
    }
}

enum Builder {
    // The moves to deal from. Standard leaves the tough ones out; Advanced leads with them.
    static func picks(_ kind: Kind, _ options: Options) -> [Move] {
        let all = Library.pool(kind).filter { options.allows($0) }
        let easy = all.filter { !$0.hard }.shuffled()
        guard options.advanced else { return easy }
        let hard = all.filter { $0.hard }.shuffled()
        var out: [Move] = []
        for i in 0..<max(easy.count, hard.count) {
            if i < hard.count { out.append(hard[i]) }
            if i < easy.count { out.append(easy[i]) }
        }
        return out
    }

    static func make(_ kind: Kind, _ length: Length, options: Options = .saved) -> Workout {
        let n = length.rawValue
        var blocks: [Block] = []

        if kind.isFlow {
            // The whole flow, top to bottom. Length sets how long each one is held.
            let scale: Double = [0.7, 1.0, 1.4][n]
            func hold(_ move: Move) -> Int {
                let base: Int = kind == .yoga ? 45 : (kind == .stretch ? 30 : move.seconds)
                return Int(Double(base) * scale)
            }
            let kept = Library.pool(kind).filter { options.allows($0) && (options.advanced || !$0.hard) }
            let moves = kept.map { Move(name: $0.name, cue: $0.cue, reps: 0, seconds: hold($0), sides: $0.sides, hard: $0.hard, gear: $0.gear) }
            blocks = [Block(title: kind == .yoga ? "Flow" : (kind == .roll ? "Roll" : "Stretch"), rounds: 1, moves: moves)]
        } else if kind == .flow {
            // One move, then that move and the next, and so on up the ladder.
            blocks.append(Block(title: "Warm-Up", rounds: 1, moves: Library.warmup))
            let count = [5, 7, 9][n]
            let ladder = Array(picks(kind, options).prefix(count)).map { Move(name: $0.name, cue: $0.cue, reps: 0, seconds: 30, sides: false, hard: $0.hard, gear: $0.gear) }
            for k in 1...max(1, ladder.count) {
                blocks.append(Block(title: "Build \(k) of \(ladder.count)", rounds: 1, moves: Array(ladder.prefix(k)), flow: true))
            }
            if options.cooldown { blocks.append(cooldown) }
        } else {
            blocks.append(Block(title: "Warm-Up", rounds: 1, moves: Library.warmup))
            var pool = picks(kind, options)
            let count = [2, 3, 4][n]
            let size = kind.isCardio ? 4 : 3
            let rounds = kind.isCardio ? 2 : [2, 3, 3][n]
            for i in 0..<count {
                if pool.count < size { pool += picks(kind, options) }
                guard pool.count >= size else { break }
                blocks.append(Block(title: "Block \(i + 1)", rounds: rounds, moves: Array(pool.prefix(size))))
                pool.removeFirst(size)
            }
            if options.cooldown { blocks.append(cooldown) }
        }
        return assemble(kind, blocks, length, options)
    }

    // A few easy stretches to finish on.
    static var cooldown: Block {
        let names = ["Child's Pose", "Hamstring Fold", "Chest Opener", "Full-Body Reach"]
        let moves = names.compactMap { Library.find($0) }.map { Move(name: $0.name, cue: $0.cue, reps: 0, seconds: 30, sides: false) }
        return Block(title: "Cool-Down", rounds: 1, moves: moves, flow: true)
    }

    // Turns a set of blocks into a workout. Also used to rebuild one after a change.
    static func assemble(_ kind: Kind, _ blocks: [Block], _ length: Length, _ options: Options = .saved) -> Workout {
        let rest = kind.isFlow ? 0 : (kind.isCardio ? options.restSeconds + 5 : options.restSeconds)
        let canSurprise = options.funny && !kind.isFlow && kind != .flow
        let steps = layout(blocks, restShort: rest, restLong: kind == .flow ? 25 : 40, surprises: canSurprise ? length.rawValue + 1 : 0)
        return Workout(kind: kind, title: kind.title, isCustom: false, blocks: blocks, steps: steps)
    }

    // The same workout with one move traded for another of its kind that is not already in it.
    static func swap(_ workout: Workout, block: UUID, move index: Int, _ length: Length, _ options: Options = .saved) -> Workout {
        let used = Set(workout.blocks.flatMap { $0.moves.map { $0.name } })
        guard let fresh = picks(workout.kind, options).first(where: { !used.contains($0.name) }) else { return workout }
        let blocks = workout.blocks.map { b -> Block in
            guard b.id == block, index < b.moves.count else { return b }
            var moves = b.moves
            moves[index] = fresh
            return Block(title: b.title, rounds: b.rounds, moves: moves, flow: b.flow)
        }
        return assemble(workout.kind, blocks, length, options)
    }

    // The same workout with one move taken out. A block left empty goes too.
    static func remove(_ workout: Workout, block: UUID, move index: Int, _ length: Length, _ options: Options = .saved) -> Workout {
        let blocks = workout.blocks.compactMap { b -> Block? in
            guard b.id == block, index < b.moves.count else { return b }
            var moves = b.moves
            moves.remove(at: index)
            return moves.isEmpty ? nil : Block(title: b.title, rounds: b.rounds, moves: moves, flow: b.flow)
        }
        return assemble(workout.kind, blocks, length, options)
    }

    static func make(_ custom: CustomWorkout, options: Options = .saved) -> Workout {
        let moves = custom.moves.compactMap { Library.find($0) }
        var blocks = [
            Block(title: "Warm-Up", rounds: 1, moves: Library.warmup),
            Block(title: custom.name, rounds: max(1, custom.rounds), moves: moves),
        ]
        if options.cooldown { blocks.append(cooldown) }
        let steps = layout(blocks, restShort: options.restSeconds, restLong: 40, surprises: options.funny ? min(3, max(1, moves.count * custom.rounds / 5)) : 0)
        return Workout(kind: .total, title: custom.name, isCustom: true, blocks: blocks, steps: steps)
    }

    private static func layout(_ blocks: [Block], restShort: Int, restLong: Int, surprises: Int) -> [Step] {
        // Lay the blocks out as one list of moves.
        var work: [Step] = []
        for (b, block) in blocks.enumerated() {
            for round in 1...max(1, block.rounds) {
                let label = block.rounds > 1 ? "\(block.title)  ·  Round \(round) of \(block.rounds)" : block.title
                for move in block.moves {
                    if move.seconds > 0 && move.sides {
                        work.append(Step(title: move.name, amount: "Left side", cue: move.cue, label: label, seconds: move.seconds, rest: false, block: b, flows: true))
                        work.append(Step(title: move.name, amount: "Right side", cue: move.cue, label: label, seconds: move.seconds, rest: false, block: b, flows: block.flow))
                    } else {
                        work.append(Step(title: move.name, amount: move.seconds > 0 ? "" : move.amount, cue: move.cue, label: label, seconds: move.seconds, rest: false, block: b, flows: block.flow))
                    }
                }
            }
        }
        guard !work.isEmpty else { return [] }
        // The last move of a run-through block is followed by a rest like any other.
        for i in work.indices where work[i].flows && (i == work.count - 1 || work[i + 1].block != work[i].block) {
            work[i].flows = false
        }

        // Slip the silly moves in at random spots after the warm-up.
        if surprises > 0 && work.count > 5 {
            let spots = (4..<work.count).filter { !work[$0 - 1].flows }.shuffled().prefix(surprises).sorted(by: >)
            var silly = Library.sillies.shuffled()
            for spot in spots {
                let move = silly.removeFirst()
                work.insert(Step(title: move.name, amount: "", cue: move.cue, label: "Surprise move!", seconds: move.seconds, rest: false, block: work[spot - 1].block, fun: true), at: spot)
            }
        }

        // A short count-in, then the moves with the rests in between.
        var steps: [Step] = [Step(title: "Get Ready", amount: "", cue: "First: \(work[0].title)", label: "Starting in", seconds: 5, rest: true, block: 0)]
        for (i, step) in work.enumerated() {
            steps.append(step)
            guard i < work.count - 1, !step.flows else { continue }
            let next = work[i + 1]
            let pause = next.block != step.block ? restLong : restShort
            if pause > 0 && restShort > 0 {
                let cue = next.fun ? "Next: a surprise" : "Next: \(next.title)"
                steps.append(Step(title: "Rest", amount: "", cue: cue, label: next.block != step.block ? "Next up: \(blocks[next.block].title)" : step.label, seconds: pause, rest: true, block: step.block))
            }
        }
        return steps
    }
}
