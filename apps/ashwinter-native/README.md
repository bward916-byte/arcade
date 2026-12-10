# Ashwinter — native iOS

A rebuild in Swift + SpriteKit, in stages.

Playable: the five campaigns and their openings, the house by day, the night planned, a night out played by hand, raids played by hand, morning events, gear, the Relay Station ending.

Everything is drawn by hand in code, no pictures. Plain rectangles are sprites (cheap); only rounded and angled shapes are shape nodes.

- `House.swift` the house: rooms, furniture, stock you can see (wood, water, tins), and light by the hour. It also holds the drawing pen (`q`, `rr`, `dot`, `poly`, `tilt`) the other files use.
- `People.swift` every person. `ScavRooms.swift` the buildings searched at night. `Art.swift` the title, the campaign cards, the street on the walk.
- `Openings.swift` the openings: four pictures for each campaign, one under each line (`introShot`). A test shot `-shot intro2 heat` shows the third picture of that opening.
- `ScavActs.swift` what a night out is made of besides walking and searching: noise and who hears it, the throw, the take-down from behind, what the dead carry, glass underfoot, people who bolt, and whoever comes in by the street door later.
- `ScavSit.swift` the locked room and who is in it (a hostage, two men planning a raid, a hurt man), the look through the door, and the card that says what came of it. Test shots: `-shot peek_hostage ash`, `-shot room ash`.
- `Cards.swift` title cards: two bars close in with a few words and open again (the place you step into, the night, the first raid, the dead by name, the day, a newcomer, the radio bearing). They never block a tap and are skipped in test shots.
- Zoom: at home the camera sits close on the selected person and follows them (`camStep` in `Scene.swift`); the zoom button in the top bar switches between close and the whole house, a pinch sets anything between, a drag looks around. On a night out a pinch scales the building. A tap now counts when the finger lifts without moving, so a pinch or drag is never also a tap. Tapping the build number on the title screen shows a frame counter.
- Guns take ammunition (`GUNS` in `Model.swift`). On a night out, with a pistol or rifle and rounds, HIT becomes SHOOT for anyone hostile in range on the same floor; standing still nearly always hits, moving is a gamble, and the whole building hears it. Rounds found that night go first, then the house's. In a played raid a guard with a gun fires across the room. An empty gun counts as a club. The bot's third night out (`ash`, run 2) carries a pistol and six rounds.
- Choosing what to take: on a night out, tap a thing in the pack (bottom bar) to leave it. Standing at a container already searched but not emptied, the next thing in it goes into the pack in its place (`scavDrop` in `Scav.swift`); otherwise it is left at the place for another night.
- `ScavThreats.swift` the places dangerous in their own way: dogs loose at the Dog Pound (fast, bite, can't be talked down, nothing in their pockets), armed guards at the Military Post (helmet, vest, rifle; they stop and fire, and club you up close; the vest takes most of a hit; they carry rounds), and an alarm wired to one cupboard at the police post, bank, gun shop, pawnbroker, shelter, power station and jail (sneaking gives a chance to ease it open; otherwise the street hears it and people come sooner). Test shots: `-shot scav_kennel ash`, `-shot scav_military ash`.
- `WalkOut.swift` the walk to a night's place: BEGIN NIGHT now starts a street walk (longer for more dangerous places) with dead cars, people at burning drums, sometimes someone in the road (with a bat or better he steps back; without, he takes a swing), and the place's front at the end. Reaching the door, or "Skip to the door", starts the night out. Test shot: `-shot walkout ash`.
- `HomeLife.swift` notes, barter, moving house. Notes: the first thing searched at about three places in five holds a note left behind (12, from the web game); it shows on paper for a few seconds, goes in the morning report, and lifts morale a little. Barter: a morning trader offers one swap, something you have two or more of for something you are short of. Shelters: reaching the hardware store, school, police post or hospital finds a better roof (fire station, old library, water works, bank vault); the next morning offers the move; it starts with boarded windows, is warmer (or cooler in Runaway Heat), and its name shows in gold in the top bar.
- `Extras.swift` survivors say what is on their minds (a bubble every half minute, picked from hunger, tiredness, hurt, mood, cold, heat, storm); a stray cat on the ground floor from day 2 that sleeps by a lit stove; on a night out the screen's edge beats red with a heartbeat while someone is coming for you or you are badly hurt. More callers (`HomeLife.swift`): a man begging medicine, a frozen traveller, a gang on the street (raid likelier that night), and the ones who come back days later to repay a kindness or settle a grudge (a certain raid).
- Locked storerooms (`scavUnlock` in `ScavThreats.swift`): at places of danger 3 and up, the farthest container is locked (a padlock over it) and holds two extra things the first time. A lockpick (new recipe, 1 part) opens it quietly and slowly; a crowbar opens it fast and loud; without either it stays shut.
- On the walk out: flocks of pigeons go up when you come within reach (and warn anyone ahead), and now and then a parachute flare hangs over the street and lights it for a few seconds (`walkBirds`, `walkFlare` in `WalkOut.swift`).
- A helicopter searchlight sweeps the street on about half the nights from day 4 (`walkSearch`): moving in it for over half a second means the raiders know (raid likelier that night); standing still lets it pass.
- Also on the walk out: puddles in the road holding the drum fire, or iced and cracked on a cold dry night; falling stars on clear nights (`walkStars`).
- `Look.swift` the look, from the web game's extras: film grain and a soft dark edge over every screen but the title; a shadow under everyone's feet (dogs too); the torch beam in the air with dust in it on a night out; slow clouds over the house by day and the aurora on some clear nights; plaster dust down from the ceiling when raiders hit the boards; containers with something left catching the light; dark posts, fences and rubble sliding past close to the eye on the walk out; snow or ash out of focus near the lens.
- `Hud.swift` the bars with faces and pictures, the town map, and the small pictures of things made and worn. `Panels.swift` the morning report, the caller at the door, how to play.
- A push that changes no file under this folder starts no build. To build the branch as it stands, run the workflow by hand (it has a manual trigger); a manual run always uploads to TestFlight.
- `Sources/Data.swift` is generated from the web game by `gen.js` (places, roads, towns).
- `Model.swift` is the rules and the saved game; `Scene.swift` every screen; `Scav.swift`, `Raid.swift`, `Walk.swift` the played parts; `App.swift` the app shell.
- Bundle ID `com.brianward.ashwinter`, team `55NAZA6UKE`, iPhone only, landscape.
- Build: the "Ashwinter Native iOS" workflow. Results go to the `ashwinter-native-buildlog` branch. A commit message containing `[wip]` skips the TestFlight upload.

## Trying a build on a real phone (BrowserStack)

Each build is uploaded to BrowserStack under the custom id `ashwinter`. The game is one canvas, so a test is taps by position and screenshots.

- Taps are in points on an 852 x 393 landscape screen, y from the top; screenshots are three times that.
- A pause at the END of a tap sequence is dropped, so a screenshot straight after it shows the moment of the last tap. To wait, end the sequence with a pause and then a tap on a dead spot (the top bar of a night out, for one).
- In the house, tapping a thing the selected person already stands at uses it again (the wardrobe opens on the second tap, after it has been searched).
- A tap on a box upstairs sends the player to the ladder first, which may be off the screen. That is not a missed tap.
- Raids are random (about one night in four early on); set people to Guard and run nights until one comes.
- A long tap sequence has twice left the app on the phone's home screen, still running. Bring it back with launch_app and carry on with shorter sequences.
