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
adb logcat -d -b crash > $O/crash.txt
adb logcat -d | grep -iE "campfire|maplibre|Mbgl|AndroidRuntime" | tail -300 > $O/log.txt
exit 0
