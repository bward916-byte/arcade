# Ashwinter — native iOS

A rebuild in Swift + SpriteKit, in stages.

Stage 1 (this): title, the five campaigns, each opening, the house by day (search, board, build, cook, rest, radio), the night planned and resolved, the town map, each campaign's rules, winning at the Relay Station and losing.
Not yet: scavenging played by hand inside the buildings, raids played by hand, the 3D people, sound.

- `Sources/Data.swift` is generated from the web game by `gen.js` (places, roads, towns).
- `Model.swift` is the rules and the saved game; `Scene.swift` every screen; `App.swift` the app shell.
- Bundle ID `com.brianward.ashwinter`, team `55NAZA6UKE`, iPhone only, landscape.
- Build: the "Ashwinter Native iOS" workflow. Results go to the `ashwinter-native-buildlog` branch. A commit message containing `[wip]` skips the TestFlight upload.
