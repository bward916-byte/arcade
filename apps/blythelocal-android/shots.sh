#!/bin/sh
# Starts the app on each screen in the emulator and saves a picture of it.
set -x
adb install -r app/build/outputs/apk/debug/app-debug.apk
mkdir -p shots
# The emulator's own home screen can put up a "not responding" box on a slow machine. It is given time to settle, and any box is closed before each picture.
sleep 30
adb shell settings put global hide_error_dialogs 1
for screen in feed story market history account post listing event; do
  adb shell am force-stop com.brianward.blythelocal
  adb shell am start -n com.brianward.blythelocal/.MainActivity --es demo $screen
  sleep 12
  adb shell am broadcast -a android.intent.action.CLOSE_SYSTEM_DIALOGS >/dev/null 2>&1
  sleep 2
  adb exec-out screencap -p > shots/$screen.png
done
adb logcat -d -s AndroidRuntime:E | tail -n 60 > shots/crashes.txt
exit 0
