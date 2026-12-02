# Marble Descent — native iOS (version 2.0)

A Swift + SceneKit rewrite of `marble-descent/index.html` in real 3D. No web view.

- `Sources/Levels.swift` holds all thirteen courses as text (one op per line); `Course.swift` turns them into a downhill track.
- `Sim.swift` is the rules: ball physics on the track, power-ups, hazards and the test bot.
- `World.swift` builds the scene: track with rounded edges, rock cliffs down to a valley floor, rivers with waterfalls, tubes, moving parts, lighting, fog and weather.
- `Blob.swift` is the round smoosh guy; `Hud.swift` the 2D layer; `Sound.swift` the synth; `Tex.swift` themes and generated textures.
- Bundle ID `com.brianward.marbledescent`, team `55NAZA6UKE`, iPhone only, portrait. Uploads as version 2.0, build = run number + 100.
- The Xcode project is generated from `project.yml` by XcodeGen.
- Build: the "Marble Descent Native iOS" workflow compiles on a GitHub Mac, takes simulator screenshots, runs the bot through every level, and uploads to TestFlight. Results go to the `marbledescent-native-buildlog` branch.
