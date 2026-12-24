# Off-Road Field Guide for iPhone (home-screen name: Field Guide)

An offline-minded land map: USGS topo and satellite base maps, a public-land layer from BLM's Surface Management Agency
data, track recording and waypoints.

- Built the same way as the other native apps here: XcodeGen makes the project from `project.yml`, the "Trail iOS"
  workflow compiles it on a GitHub Mac and uploads to TestFlight, and the result lands on the `trail-ios-buildlog` branch.
- The map engine is MapLibre (Swift package). The map style is `Resources/style.json`.
- Tracks and waypoints are stored on the phone only.

Parcels and layers: `build.js` (kept with the data, not in this repo) turns pulled files into `.pmtiles`. They live in the private
`trail-data` repository and the app downloads them itself (Layers > downloads), using a read-only key added at build time.

Wildfires are live: `Fires.swift` asks the National Interagency Fire Center's public services every 15 minutes while the layer is
on, and keeps the last copy with its time. Hiking trails come from the USGS trails collection, one file per part of the country
(`probe/trails.py`, then `probe/build_trails.py`); they are listed in `hike.json` in the store, not `index.json`, so 1.0 ignores them.

Second set of layers: propane, long-term visitor areas, historic places, rock art, hot springs and past fires are files
(`probe/layers2.py` pulls, `probe/build_layers2.py` builds; listed in `hike.json`). Geology is drawn from Macrostrat's tiles and
stream gauges are read live from the USGS water data service (`Gauges.swift`). `rock_art_more` is left out of App Store copies.

Also in: downloads for offline use, Trips, trip replay, a 3D view, route planning and following, campsite finder,
safety check-in, weather alerts, and an optional emailed-code account shared with the Campfire site.

Simulator screenshots are only taken when the commit message contains `[shots]`.
