# Marble Descent — native iOS (version 3.0)

A from-scratch rebuild in Swift + SceneKit: one long luge run down a mountain, summit to sea. You only steer and brake.

- `Sources/Track.swift` holds the six runs as lists of straights, bends and forks, and turns each into a chute: centre line, cross-section, the land around it.
- `Sim.swift` is the rules: the blob sliding on the chute surface, ice walls, open rims you can fly over, boulders, drifts, the clock, and the bot.
- `World.swift` builds the scene: chute, banks, land, trees and rocks, gates, sky and light, the chase camera and spray.
- `Blob.swift` is the jelly blob; `Hud.swift` the 2D layer; `Sound.swift` the synth; `Tex.swift` texture helpers.
- Bundle ID `com.brianward.marbledescent`, team `55NAZA6UKE`, iPhone only, portrait. Uploads as version 3.0, build = run number + 100.
- The Xcode project is generated from `project.yml` by XcodeGen.
- Build: the "Marble Descent Native iOS" workflow compiles on a GitHub Mac, takes simulator screenshots, runs the bot down every run, and uploads to TestFlight. Results go to the `marbledescent-native-buildlog` branch.

