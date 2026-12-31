#!/bin/bash
# Opens the app's screens one by one on the virtual phone and saves a picture of each.
adb() { timeout 40 "$(which adb)" "$@"; }
P=com.brianward.quartzsitecampfire.test
O=/tmp/out
timeout 120 "$(which adb)" install -r $O/campfire-test.apk
adb shell pm grant $P android.permission.ACCESS_FINE_LOCATION
adb shell pm grant $P android.permission.ACCESS_COARSE_LOCATION
adb shell settings put secure location_mode 3
adb emu geo fix -114.2168 33.7097
adb logcat -c
snap() { adb exec-out screencap -p > /tmp/screen.png; python3 -c "from PIL import Image; i=Image.open('/tmp/screen.png').convert('RGB'); i.resize((480, i.height*480//i.width)).save('$O/$1.jpg', quality=86)"; }
open() { adb shell am start -n $P/com.brianward.quartzsitecampfire.MainActivity -e demo "$1" > /dev/null; sleep "$3"; snap "$2"; }
pip install --quiet pillow 2>/dev/null || pip install --quiet --break-system-packages pillow
open guide 01-guide 14
adb shell input swipe 540 1800 540 500 300; sleep 2; snap 02-guide-lower
open eat 03-eat 6
open eat.map 04-eat-map 14
open camping 05-camping 6
open emergency 06-emergency 5
open weather 07-weather 5
open search 08-search 4
open late 09-late 9
open shows 10-shows 5
open calendar 11-calendar 7
open alerts 12-alerts 9
open map 13-map 18
open land 14-land 12
open map.tap 15-map-tap 8
open layers 16-layers 4
open map.sat 21-satellite 15
open map.routes 22-routes 15
open compare 17-compare 4
open suggest 18-suggest 4
open about 19-about 4
open track 20-track 4
open address 23-address 16
open find 24-find 5
open far 25-far 16
open trackmap 26-trackmap 4
open topo 27-topo 16
open replay 28-replay 12
open account 29-account 4
open gather 34-gather 8
open host 35-host 5
open questions 36-questions 8
open helpers 37-helpers 8
open postservice 38-post-service 4
open photos 39-photos 9
open addphoto 40-add-photo 4
open host.map 41-host-map 14
open guest 42-guest 12
open hosting 43-hosting 8
adb shell input swipe 540 1900 540 300 300; sleep 2; snap 44-hosting-lower
adb shell input swipe 540 1900 540 300 300; sleep 2; snap 45-hosting-end
# A short drive: the position moves while the app records, once with the screen off.
adb shell pm grant $P android.permission.POST_NOTIFICATIONS
open record 30-record-start 5
for i in $(seq 1 14); do adb emu geo fix -114.2168 $(python3 -c "print(33.7097+$i*0.0006)") > /dev/null; sleep 2; done
snap 31-recording
adb shell input keyevent KEYCODE_SLEEP
for i in $(seq 15 34); do adb emu geo fix $(python3 -c "print(-114.2168-($i-14)*0.0006)") 33.7181 > /dev/null; sleep 2; done
adb shell input keyevent KEYCODE_WAKEUP; adb shell wm dismiss-keyguard; sleep 4
snap 32-after-screen-off
adb shell dumpsys activity services $P | grep -E "ServiceRecord|isForeground" > $O/service.txt
open record.stop 33-saved-track 9
adb logcat -d -b crash > $O/crash.txt
adb logcat -d | grep -iE "campfire|maplibre|Mbgl|AndroidRuntime" | tail -300 > $O/log.txt
exit 0
