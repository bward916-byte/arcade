#!/bin/bash
# Regenerates the Swift game code in ../Sources from the web game's modules in ../web-src.
# Needs node with the acorn package (npm i acorn). Hand-written files (App, Canvas, Prelude, Audio, Host) are left alone.
set -e
cd "$(dirname "$0")"
mkdir -p nsrc out
node prep.js ../web-src/ nsrc/
node tj.js out nsrc/0[1-8]*.js nsrc/075-gallery.js
cp out/G*.swift ../Sources/
cat out/warn.txt
