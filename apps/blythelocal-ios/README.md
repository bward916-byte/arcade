# Blythe Local for iPhone

Native SwiftUI app that reads the live site (blythelocal.com).

- `project.yml` makes the Xcode project with XcodeGen.
- The "iPhone app" workflow compiles it on a GitHub Mac, takes simulator screenshots and, uploads the build to TestFlight.
- The directory and our own events come from `app-data.json` on the website (made in the blythe-local repo by `node tools/app-data.js`).
