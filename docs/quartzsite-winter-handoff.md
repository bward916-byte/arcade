# Quartzsite Winter: handoff for the next chat

Native Swift iOS game set in Quartzsite, AZ during the winter season. Brian Ward tests on TestFlight (iPhone SE 3rd gen, landscape). Keep replies to him short.

## Next task

Make Main Street (and then other areas) match the real town, using:

1. **Google Maps satellite / overhead view in Chrome**: look at each Main Street business and how it sits on its lot.
2. **Brian's trail-mapping data**: his off-road tracker in Quartzsite Campfire and his LandMap app data. Ask him where it is before using it; don't guess its location or format.

Use those to redraw businesses as they really sit:

- **Gem World** is set back from the street behind its parking lot, not right at the curb. It is at `x: 550` on Main Street. Its drawing is `case .gemworld:` in `Draw.swift`.
- **The shop just west of Gem World** sells ammo and has fancy army trucks and ammo out front. It isn't in the game yet. Get its real name from Maps; don't make one up.
- In the same way, check the order, spacing and setback of the other Main Street businesses against the overhead view. Right now everything is drawn at the sidewalk line in a single row.

Ideas for setbacks, keeping the side-on view:

- Draw a parking lot band in front (a lighter asphalt strip with stall lines and parked cars).
- Draw the building smaller and higher on the screen, so it reads as farther back.
- Keep the tap ring and label tied to the spot's `x`.

Business order along Main Street now, west to east, by `x`:

| x | Business |
|---|---|
| 150 | Terrible's (gas station + EV charging) |
| 345 | Carl's Jr. (drive-thru; a cross street sits between it and Terrible's) |
| 550 | Gem World |
| … | others (see the `Main Street` AreaDef in `Game.swift`, around line 129) |
| 5250 | Solar Bill's |
| 5480 | Camelpalooza |

Brian's real-world notes so far:

- Carl's Jr. is catty-corner from Terrible's, and it never has ranch.
- Beer Belly's Adult Day Care is in Tyson Wells, behind K&B Tools.
- Rice Ranch RV Park has a new pool.
- Only show RV parks that are near major attractions or are long-lived icons.

## Repo and build

- **Repo:** `bward916-byte/arcade`
- **Branch:** `quartzsite-native`
- **App:** `apps/quartzsite-native` (XcodeGen `project.yml`; sources in `Sources/`: `Game.swift` for state and logic, `Draw.swift` for all drawing at about 9k lines, `App.swift` for touch and the screenshot key list, `Canvas.swift` for the CoreGraphics wrapper, `Sound.swift`).
- **CI:** `.github/workflows/quartzsite-native-ios.yml` on GitHub `macos-26`.
  - Every push to `apps/quartzsite-native/**` or the workflow file compiles, takes simulator screenshots and uploads to TestFlight.
  - A commit message containing `[no-tf]` compiles and screenshots but does not upload.
  - `concurrency` cancels a running build when a new push comes in, so wait for one build to finish before pushing the next.
  - An empty commit does **not** trigger a build. Use `gh workflow run quartzsite-native-ios.yml --ref quartzsite-native` instead.
  - On Dec 2 2026 GitHub had a macOS runner shortage: runs failed with "The job was not acquired by Runner". Start them again with `gh workflow run`.
  - A build takes 20–40 minutes when queued.
- **Screenshots:** the first `for shot in …; do` line in the workflow lists demo keys.
  - Each key is set up in `Game.swift` (`if key == "…" {` blocks).
  - Each key must also be added to the key list in `App.swift`.
  - The first shot after launch is sometimes blank, so start the list with `title`.
- **Results:** branch `quartzsite-native-buildlog`, squashed to the latest build only. Fetch it with `git fetch -q origin quartzsite-native-buildlog:refs/remotes/origin/qbl -f`, then:
  - `git show origin/qbl:log.txt` (line 1 is the run number; "UPLOAD SUCCEEDED" means it reached TestFlight)
  - `git show origin/qbl:<key>.png` (portrait; rotate 90° to view)
- **Editing:** there's no Swift compiler locally. Edit with small Python scripts that assert each old string appears exactly once, then check brace and paren balance.
- **Helper scripts** from the last chat, in `/home/claude/qw/` (may not survive into a new session):
  - `push.sh "<msg>" "<shots>"` sets the shot list, commits and pushes.
  - `fetch.sh "<shots>" <dir>` waits for the run, prints the log and stacks screenshots.

## Rules Brian has set

- No `Co-Authored-By` / Claude attribution lines in commits, and no "Claude" in code comments.
- No "$" anywhere in the game; money is coins.
- "N rounds" means N separate passes, each its own build.
- Keep replies short. When unsure which of his browsers is signed in, try both; his second "Chrome" is Microsoft Edge.
- Use real places and facts. Don't invent business names or claims about real businesses.

## How the game is built (what you need to edit it)

- **Coordinates:** world units with ground line `GY`, a person about 22 units tall, and the world drawn zoomed (`ZOOM = 1.28`). Labels go through `g.text(...)`, which always draws on top. Plated centred labels are pushed apart automatically so they don't stack.
- **Spots:** each area is an `AreaDef` with a list of `Spot(kind:x:name:arg:)`. Each spot kind has its own drawing in `Draw.swift` under `case .kind:` (set `top` for the ring height and `label = false` to hide the auto label), its offer in `Game.swift` (`Offer(label:cost:earn:dur:)`), its decline text, and its action. Three `switch sp.kind` blocks in `Game.swift` and one in `Draw.swift` have no `default`, so a new `SpotKind` must be added to all of them. Reusing a kind with a new `arg` (as `.hike` does) avoids that.
- **Drawing helpers:** `facade`, `doorway`, `pane`, `rig(kind,x,base,…)`, `camper`, `toy(k,…,tint)`, `sxs`, `person(x,base,look,dir,ph,moving)`, `palm`, `saguaro`, `creosote`, `ocotillo`, `barrel`, `cholla`, `mesquite`, `brittlebush`, `form(...)` (light-and-shadow shading over a body, built on `Canvas.formShade`), `hair(...)` and `carTint(seed)`.

## What's in the game now (latest TestFlight build 156)

- **Areas:** La Posa South LTVA (camp), Main Street, Tyson Wells, Dome Rock (Gold Eye mine, Gold Nugget Road), Pipeline Trail, Scaddan Wash, Road Runner, Hi Jolly, Plomosa Road, Crystal Hill, Palm Canyon, The Desert Bar, Blythe Intaglios and Ehrenberg / Skooliepalooza.
- **Past eras:** 1026, the ice age and 5 million years ago.
- **Recent additions:**
  - pool at Silly Al's
  - a walkable Gold Eye mine
  - the off-road run for side-by-sides, the dirt bike and the quad: hills, jumps, a sand wash, a tortoise crossing and oncoming riders
  - the Camel Express shuttle
  - a star party at La Posa
  - Holiday Palms shuffleboard and a golf cart
  - crowds with dogs, canes and walkers
  - three kinds of palm
  - the Dome Rock mountain trails (Dome Rock Trail on foot at `x 430`; Ridgeline Jeep Trail on foot or riding at `x 2670`), where quartz is found only in white seams in the rock
  - realistic rockhounding odds and drawings
  - shaded ice-age and 5-million-year animals
- **Pushed but not yet on TestFlight when this was written:** commit `2c58bfd` (realistic rockhounding drawings, trail messages kept on screen). Check its run.

## Open items

- The contest (best season by cred, Game Center leaderboards) isn't set up. Its rules text is an unapproved draft that shows in TestFlight.
- The starting minivan and the Camel Express were reworked; check them on a phone.
- The screenshot gallery artifact is "Quartzsite Winter Screenshots" (slug `0078fef0-6738-4b39-94ec-2b7d1d70e40a`). It's rebuilt by `/home/claude/qwshots2/build.py` from a full screenshot sweep.
