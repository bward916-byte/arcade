# Gym Day for iPhone

Native SwiftUI workout app: pick a day (arms, legs, upper body, total body, core, cardio, yoga, stretch), get a workout, follow it move by move.

- `project.yml` makes the Xcode project with XcodeGen.
- The "Gym Day iOS" workflow compiles it on a GitHub Mac, takes simulator screenshots and uploads the build to TestFlight.
- All workouts are made on the phone from the lists in `Sources/Library.swift`. Nothing is sent anywhere.
