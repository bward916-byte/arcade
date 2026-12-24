# Dustfall IV — native iOS

The web game (`dustfall-4/index.html`) as a native Swift app. No web view.

- `web-src/` holds the web game's modules. `tools/sync.sh` turns them into the `Sources/G*.swift` files, so the native game is the same rules and the same drawing code as the web game. Do not edit the `G*.swift` files by hand: change `web-src/` (or the tables in `tools/cfg.js` and the renames in `tools/prep.js`) and run the sync.
- Hand-written: `App.swift` (screen, touch, buttons, menus), `Canvas.swift` (the web canvas calls over CoreGraphics), `Prelude.swift` (JavaScript-shaped helpers), `Audio.swift` (tones and noise), `Host.swift` (screen size, saved game, which menu is up).
- Numbers are `Double`, colours are numbers (alpha above red, green, blue), and every game object is an `Ent`.
- Bundle ID `com.brianward.dustfall4`, team `55NAZA6UKE`. The Xcode project is generated from `project.yml` by XcodeGen.
- Build: the "Dustfall IV Native iOS" workflow runs on every push to the `dustfall4-native` branch that touches this folder. It compiles on a GitHub Mac, takes simulator screenshots, uploads to TestFlight, and writes the result to the `dustfall4-native-buildlog` branch.
- Test scenes: launch with `-demo-<name>` (title, start, build, town, night, raid, hideout, gallery, pause).
