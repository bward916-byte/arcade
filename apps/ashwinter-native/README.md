# Ashwinter — native iOS

A rebuild in Swift + SpriteKit, in stages.

Stage 1 (this): title, the five campaigns, each opening, the house by day (search, board, build, cook, rest, radio), the night planned and resolved, the town map, each campaign's rules, winning at the Relay Station and losing.
Not yet: scavenging played by hand inside the buildings, raids played by hand, the 3D people, sound.

- `Sources/Data.swift` is generated from the web game by `gen.js` (places, roads, towns).
- `Model.swift` is the rules and the saved game; `Scene.swift` every screen; `App.swift` the app shell.
- Bundle ID `com.brianward.ashwinter`, team `55NAZA6UKE`, iPhone only, landscape.
- Build: the "Ashwinter Native iOS" workflow. Results go to the `ashwinter-native-buildlog` branch. A commit message containing `[wip]` skips the TestFlight upload.

## Trying a build on a real phone (BrowserStack)

Each build is uploaded to BrowserStack under the custom id `ashwinter`. The game is one canvas, so a test is taps by position and screenshots.

- Taps are in points on an 852 x 393 landscape screen, y from the top; screenshots are three times that.
- A pause at the END of a tap sequence is dropped, so a screenshot straight after it shows the moment of the last tap. To wait, end the sequence with a pause and then a tap on a dead spot (the top bar of a night out, for one).
- A tap on a box upstairs sends the player to the ladder first, which may be off the screen. That is not a missed tap.
- Raids are random (about one night in four early on); set people to Guard and run nights until one comes.
