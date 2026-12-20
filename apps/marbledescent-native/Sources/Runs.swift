// Runs of the first two tours. Laid out by a generator and checked so that no run crosses itself.

let RUNS_NEW: [RunDef] = [
    RunDef(name: "Powder Bowl", theme: "glacier", seed: 100, rockEvery: 0, driftEvery: 0, factor: 1.5, relief: 26, pieces: [
        st(50, 0.13), tn(-35, 80), tn(45, 55), st(50, 0.16), tn(80, 80), st(40, 0.16), tn(-65, 65), st(45, 0.15), tn(80, 65), st(55, 0.16),
        tn(-40, 65), st(75, 0.14)
    ], wide: 1.24, open: 0, mood: 2),
    RunDef(name: "Fir Hollow", theme: "pines", seed: 103, rockEvery: 0, driftEvery: 0, factor: 1.465, relief: 22, pieces: [
        st(50, 0.13), tn(-70, 80), tn(40, 80), st(45, 0.17), tn(-40, 60), tn(35, 60), st(55, 0.15), tn(65, 80), tn(-80, 60), st(50, 0.18), tn(75, 70),
        st(75, 0.14)
    ], wide: 1.215, open: 0, mood: 2),
    RunDef(name: "Mill Creek", theme: "timber", seed: 106, rockEvery: 0, driftEvery: 0, factor: 1.43, relief: 18, pieces: [
        st(50, 0.13), tn(70, 55, o: "o"), tn(-40, 60), st(55, 0.17), tn(50, 80, o: "o"), st(40, 0.15), tn(-60, 55), tn(45, 60, o: "o"), st(55, 0.15),
        fo(120, 1, deg: 25), st(45, 0.16), tn(-50, 60), st(50, 0.15), tn(-75, 60), st(75, 0.14)
    ], wide: 1.19, open: 0.4, mood: 2),
    RunDef(name: "Dusty Gulch", theme: "canyon", seed: 109, rockEvery: 126, driftEvery: 195, factor: 1.395, relief: 24, pieces: [
        st(50, 0.13), tn(55, 60), st(45, 0.15), tn(-55, 75), st(60, 0.15), tn(55, 80, o: "o"), st(55, 0.17), tn(-50, 60), tn(70, 60), st(30, 0.17),
        tn(-65, 80, o: "o"), tn(55, 80), st(60, 0.17), tn(-40, 80, o: "o"), st(75, 0.14)
    ], wide: 1.165, open: 0.4, mood: 2),
    RunDef(name: "Cinder Path", theme: "lava", seed: 112, rockEvery: 108, driftEvery: 0, factor: 1.36, relief: 22, pieces: [
        st(50, 0.13), tn(70, 80), tn(-45, 65), st(35, 0.16), tn(70, 65, o: "o"), tn(-45, 80), st(30, 0.16), fo(120, -1, deg: -20), st(50, 0.18),
        tn(-35, 55, o: "o"), st(60, 0.18), tn(55, 80), tn(-55, 75, o: "o"), tn(40, 60, o: "o"), tn(-80, 60, o: "o"), st(75, 0.14)
    ], wide: 1.14, open: 0.6, mood: 2),
    RunDef(name: "Palm Cove", theme: "coast", seed: 115, rockEvery: 99, driftEvery: 180, factor: 1.325, relief: 16, pieces: [
        st(50, 0.13), tn(-55, 60), st(50, 0.17), tn(55, 80), st(35, 0.16), fo(110, 1, deg: -30), st(50, 0.17), tn(-50, 60), st(60, 0.17),
        tn(45, 80, o: "o"), st(35, 0.15), tn(-55, 75, o: "o"), tn(60, 75), tn(-45, 75), st(45, 0.17), tn(-55, 60), st(50, 0.15), st(75, 0.14)
    ], wide: 1.115, open: 0.7, mood: 2),
    RunDef(name: "Night Market", theme: "neon", seed: 118, rockEvery: 0, driftEvery: 0, factor: 1.29, relief: 6, pieces: [
        st(50, 0.13), tn(-45, 65), st(40, 0.14), tn(35, 75), st(50, 0.16), fo(110, -1, deg: 20), st(60, 0.18), tn(-65, 65), tn(75, 80),
        tn(-70, 70, o: "o"), st(55, 0.17), tn(-35, 70, o: "o"), st(35, 0.15), tn(60, 70, o: "o"), tn(-55, 65, o: "o"), tn(75, 60), st(60, 0.15),
        st(75, 0.14)
    ], wide: 1.09, open: 0.8, mood: 2),
    RunDef(name: "Ice Fall", theme: "glacier", seed: 157, rockEvery: 0, driftEvery: 0, factor: 1.28, relief: 26, pieces: [
        st(50, 0.16), tn(-95, 52, o: "b"), st(40, 0.17, hw: 3.3), tn(90, 62), st(45, 0.20, hw: 3.2), tn(55, 60, o: "o"), st(35, 0.19), tn(-120, 54),
        tn(115, 44, o: "o"), st(30, 0.17), tn(50, 56), st(50, 0.19), tn(-85, 54, o: "o"), tn(70, 52), st(60, 0.15), tn(-90, 58, o: "o"), tn(75, 48),
        st(30, 0.17), st(75, 0.14)
    ], wide: 1.06, open: 0.85, mood: 1),
    RunDef(name: "Wolf Ridge", theme: "pines", seed: 160, rockEvery: 0, driftEvery: 114, factor: 1.267, relief: 22, pieces: [
        st(50, 0.16), tn(-60, 40, o: "o"), st(35, 0.19), tn(-65, 40), st(30, 0.19, hw: 3.3), tn(45, 42), st(30, 0.18, hw: 3.2), tn(55, 48),
        st(60, 0.17), tn(100, 56, o: "o"), st(35, 0.20, hw: 3.2), tn(-105, 58), st(55, 0.15), tn(-60, 62), st(50, 0.19), tn(45, 54, o: "o"),
        st(55, 0.15, hw: 3.4), tn(120, 50), st(60, 0.16), tn(-100, 50, o: "o"), st(60, 0.14), st(75, 0.14)
    ], wide: 1.05, open: 0.875, mood: 1),
    RunDef(name: "Log Jam", theme: "timber", seed: 163, rockEvery: 102, driftEvery: 0, factor: 1.254, relief: 18, pieces: [
        st(50, 0.16), tn(-120, 52), st(55, 0.20, hw: 3.2), tn(115, 52), st(30, 0.15), tn(105, 40, o: "b"), st(45, 0.19), tn(-85, 40, o: "o"),
        tn(115, 48, o: "b"), st(35, 0.15), tn(-55, 60, o: "o"), st(45, 0.18, hw: 3.3), fo(120, -1, deg: -25), st(45, 0.19), tn(60, 58, o: "b"),
        tn(-105, 42), tn(45, 56, o: "b"), tn(-65, 46, o: "o"), tn(80, 58, o: "o"), st(40, 0.16), st(75, 0.14)
    ], wide: 1.04, open: 0.9, mood: 1),
    RunDef(name: "Mesa Drop", theme: "canyon", seed: 166, rockEvery: 84, driftEvery: 156, factor: 1.241, relief: 24, pieces: [
        st(50, 0.16), tn(105, 44, o: "b"), tn(-45, 62, o: "o"), tn(-80, 54), st(55, 0.16), tn(75, 52, o: "o"), tn(-70, 50, o: "o"), st(40, 0.15),
        tn(-55, 42, o: "o"), st(40, 0.18), tn(115, 48), tn(-60, 46), tn(120, 52, o: "o"), st(50, 0.16, hw: 3.2), fo(120, 1, deg: -25),
        st(30, 0.15, hw: 3.4), fo(120, 1, deg: 30), tn(-75, 56, o: "o"), st(45, 0.18, hw: 3.4), tn(-105, 44, o: "o"), st(75, 0.14)
    ], wide: 1.03, open: 0.925, mood: 1),
    RunDef(name: "Ember Ridge", theme: "lava", seed: 169, rockEvery: 72, driftEvery: 0, factor: 1.228, relief: 22, pieces: [
        st(50, 0.16), tn(-50, 62, o: "o"), tn(90, 54, o: "o"), tn(-55, 54), tn(85, 42, o: "b"), st(55, 0.14), tn(-45, 58, o: "o"), st(55, 0.20),
        tn(-85, 52), tn(100, 60, o: "b"), tn(-45, 58, o: "o"), st(60, 0.19, hw: 3.3), tn(75, 46), st(50, 0.16, hw: 3.3), tn(-70, 42), tn(70, 44),
        st(40, 0.20, hw: 3.2), tn(-70, 56), st(60, 0.17), tn(110, 40), tn(-65, 56), st(60, 0.16), tn(-70, 52, o: "o"), st(75, 0.14)
    ], wide: 1.02, open: 0.95, mood: 1),
    RunDef(name: "Breaker Bay", theme: "coast", seed: 172, rockEvery: 66, driftEvery: 144, factor: 1.215, relief: 16, pieces: [
        st(50, 0.16), tn(45, 40, o: "o"), st(40, 0.19), tn(-120, 40, o: "o"), tn(110, 40), st(55, 0.15), tn(-110, 48, o: "b"), tn(75, 44),
        st(35, 0.15), tn(95, 42, o: "o"), st(45, 0.15), tn(-70, 58, o: "o"), st(55, 0.14), tn(-70, 56, o: "b"), st(45, 0.19), tn(-70, 40, o: "o"),
        st(35, 0.17, hw: 3.4), fo(110, 1, deg: 30), tn(90, 44, o: "b"), st(30, 0.18), tn(-95, 42), tn(115, 50), tn(-65, 46, o: "o"),
        st(55, 0.16, hw: 3.3), st(75, 0.14)
    ], wide: 1.01, open: 0.975, mood: 1),
    RunDef(name: "Uptown Loop", theme: "neon", seed: 175, rockEvery: 0, driftEvery: 0, factor: 1.202, relief: 6, pieces: [
        st(50, 0.16), tn(60, 56, o: "o"), st(60, 0.19), tn(-120, 58), tn(60, 42, o: "o"), st(60, 0.15, hw: 3.4), tn(-45, 40, o: "o"), tn(115, 58),
        st(55, 0.17), tn(-45, 56), tn(80, 54), tn(-65, 52), st(50, 0.14), tn(-50, 44), st(60, 0.19, hw: 3.2), tn(-55, 46), tn(90, 50), st(50, 0.15),
        tn(-105, 48, o: "o"), st(55, 0.15), tn(45, 54, o: "b"), st(35, 0.16), fo(110, 1, deg: 30), st(45, 0.19), tn(-70, 40, o: "o"), st(75, 0.14)
    ], wide: 1.0, open: 1.0, mood: 1)
]

let SPECIAL_NEW: [String: [Int: Int]] = [
    "Powder Bowl": [1: 1, 2: 1, 3: 1],
    "Fir Hollow": [3: 1, 4: 1],
    "Mill Creek": [1: 1, 2: 1, 4: 3, 5: 3],
    "Dusty Gulch": [1: 3, 2: 3, 4: 1, 5: 1, 8: 2],
    "Cinder Path": [1: 1, 2: 1, 3: 1, 4: 1, 8: 3, 9: 3, 12: 2, 13: 2],
    "Palm Cove": [2: 1, 3: 1, 4: 1, 6: 1, 7: 1, 9: 2, 10: 2, 14: 3, 15: 3],
    "Night Market": [2: 1, 3: 1, 8: 1, 9: 1, 10: 1, 12: 2, 13: 2],
    "Ice Fall": [1: 1, 2: 1, 3: 1, 5: 1, 6: 1, 9: 2, 12: 2, 13: 2, 15: 3, 16: 3],
    "Wolf Ridge": [1: 2, 3: 1, 4: 1, 7: 3, 8: 3, 11: 2, 12: 2, 17: 1, 18: 1],
    "Log Jam": [1: 1, 2: 1, 3: 1, 6: 1, 7: 1, 8: 1, 10: 3, 11: 3, 13: 2, 18: 2],
    "Mesa Drop": [1: 1, 2: 1, 3: 1, 6: 1, 7: 1, 9: 3, 10: 3, 12: 2, 13: 2, 17: 3, 18: 3],
    "Ember Ridge": [1: 3, 2: 3, 5: 1, 6: 1, 7: 1, 9: 1, 10: 1, 15: 3, 16: 3, 18: 2, 19: 2, 20: 2],
    "Breaker Bay": [1: 2, 2: 2, 4: 1, 5: 1, 6: 1, 9: 3, 10: 3, 14: 3, 15: 3, 18: 1, 19: 1, 20: 1, 22: 2],
    "Uptown Loop": [1: 1, 2: 1, 3: 1, 6: 3, 7: 3, 10: 2, 11: 2, 14: 1, 15: 1, 17: 2, 18: 2, 20: 3, 21: 3]
]

let WIRES_NEW: [String: (Int, Int, Float)] = [
    "Powder Bowl": (6, 8, 15),
    "Fir Hollow": (6, 8, 15),
    "Mill Creek": (6, 8, 15),
    "Dusty Gulch": (8, 10, 15),
    "Cinder Path": (10, 12, 15),
    "Palm Cove": (11, 13, 15),
    "Night Market": (12, 14, 15),
    "Ice Fall": (11, 13, 15),
    "Wolf Ridge": (9, 11, 15),
    "Log Jam": (15, 17, 15),
    "Mesa Drop": (11, 13, 15),
    "Ember Ridge": (17, 19, 15),
    "Breaker Bay": (11, 13, 15),
    "Uptown Loop": (17, 19, 15)
]
