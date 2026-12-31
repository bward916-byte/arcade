#!/bin/sh
# Starts the app on each screen in the emulator and saves a picture of it.
set -x
adb install -r app/build/outputs/apk/debug/app-debug.apk
mkdir -p shots
for screen in feed story market directory explore history account; do
  adb shell am force-stop com.brianward.blythelocal
  adb shell am start -n com.brianward.blythelocal/.MainActivity --es demo $screen
  sleep 14
  adb exec-out screencap -p > shots/$screen.png
done
adb logcat -d -s AndroidRuntime:E | tail -n 60 > shots/crashes.txt
exit 0
