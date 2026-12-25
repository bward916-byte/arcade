# Ashwinter native: working tools

Kept here so another workspace can pick the work up. Paths inside the scripts point at the workspace they were written in
(`/home/claude/arcade`, `/home/claude/tools`, `/home/claude/mh/work`); change them to suit.

- `rep.py FILE` — exact text replacement in a file. Reads JSON `[[old, new], ...]` on stdin; each `old` must match once. Nothing is written if any one is missing.
- `ck.sh "message"` — checks brackets and stray mid-line comments in the Swift sources (`bal.py`, `cmt.py`), then commits everything.
- `getshots.sh DIR name...` — pulls the named test pictures from the `ashwinter-native-buildlog` branch into a folder.
- `stage.sh "layers" "message"` — re-exports the six made bodies with the given `LAYERS`, copies the `mh_*.bin` files into `Art/`, commits.
- `build.py`, `export.py`, `all.sh`, `rb.py` — the MakeHuman pipeline: base mesh and targets to the rig's bind pose, clothing layers and face parts, the MHB2 file; `rb.py OUT.png a.bin,b.bin` renders bins locally. Needs the MakeHuman source (CC0) beside it.
- `icons/paint.py` — paints the item pictures (`Art/ic2_<id>@3x.png`) with cairo.
- `weather/weather.py K name...` — the worn-in pass for prop pictures (reads each from git HEAD, so it does not stack); `weather/sheet.py OUT.png name...` makes a before/after sheet.

Commit tags the workflow reads: `[wip]` compile only, `[figs]` test pictures, neither `[wip]` nor a failed build: upload to TestFlight.
- `pine.py`, `cones.py`, `street.py`, `street2.py`, `street3.py`, `walls.py`, `walls2.py` — cairo painters for the street pines and cones, the street furniture (hydrant, mailbox, sign, bins, bench, dumpster, barrier, fire drum, tyres, woodpile, bus shelter) and what hangs on walls (clocks, frames, first-aid plates, pin boards, chalkboards, notices, town maps). Each takes the `Art` folder and rewrites its pictures at the same sizes: `python3 street.py ../Art`.
- `dress.py` (with `dress2.py`) — repaints room dressing in points at the size the code uses and saves it as `dress_<name>@3x.png`, removing the old `@2x` file. `python3 dress.py ../Art` does every piece it knows; `python3 dress.py ../Art barrel tv` only those. Add a piece with `@piece(name, w, h, ax, ay)` using the numbers from its `PropInfo`.
- `dress5.py` — more room pieces for `dress.py` (gym, garage, bar room, gun shop, arcade, pet shop, barber).
- `dress6.py`, `dress7.py` — further room pieces for `dress.py` (clinic, lab, cinema, toy shop, observatory; plant and machinery).
- `dress8.py`, `dress9.py` — further room pieces (fairground, museum, church, diner, boatyard; the big pieces: docks, scrapyard, site, lighthouse, hospital, bank, post office).
- `aircraft.py` — paints the aircraft (`air_*@3x.png`): `python3 aircraft.py ../Art`. Sizes must match `Sources/Aircraft.swift`.
- `dress10.py` — the last of the room pieces.
- 24 Dec: on the Xcode 27 build machine a `[figs]` build compiled, then sat in the simulator pictures step for over 35 minutes without finishing. Not looked into yet; plain and `[wip]` builds are fine.
- `more1.py`, `more2.py` — new room objects for `dress.py` (not repaints). `more2.py` paints each thing twice, shut and open (`<name>` and `<name>_open`). Sizes must match `Sources/MoreProps.swift`.
- `more3.py` — six more things to search, shut and open (suitcase, cash register, roll-top desk, arms locker, larder, car boot). The open pictures are painted bare: only what the game really puts in them shows.
- `[look]` in a commit message: compile, then a short list of simulator pictures of what is being worked on (the crash on the walk, three yards, rooms, and rooms with everything standing open). The list is in the workflow. `steps.txt` on the build log branch says how far the simulator got and when.
- 25 Dec: the simulator pictures now run as their own job on the older Mac image and land on branch `ashwinter-native-shots` (pictures, `steps.txt`, `bot.txt`, `auto.txt`), not on the build log branch. The build and TestFlight upload stay on the Xcode 27 machine.
