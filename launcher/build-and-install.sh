#!/usr/bin/env bash
# Build the launcher APK, install it on the Fire TV, and make it the home screen.
#
# Never touches Amazon's launcher, which also hosts Settings. Instead it turns on the launcher's
# HomeRedirectService and its photo screensaver. See "Fire TV" in the README.
#
# Also sideloads every APK in apks/ at the repo root (TiviMate: apks/tivimate.apk). Those files stay
# out of git. Reinstalling an APK keeps the app's data.
set -euo pipefail
cd "$(dirname "$0")"
: "${TV_HOST:?set TV_HOST to the TV IP address, e.g. TV_HOST=192.168.1.50 $0}"
export JAVA_HOME="${JAVA_HOME:-/opt/homebrew/opt/openjdk@17}"
export ANDROID_HOME="${ANDROID_HOME:-/opt/homebrew/share/android-commandlinetools}"
export PATH="$JAVA_HOME/bin:$PATH"
[ -f local.properties ] || echo "sdk.dir=$ANDROID_HOME" > local.properties
PY=../tools/venv/bin/python
MAKER=$("$PY" -I ../tools/tv.py 'getprop ro.product.manufacturer' | tr -d '\r\n')
if [ "$MAKER" != "Amazon" ]; then
  echo "This launcher is set up for Fire TV only; the TV reports manufacturer '$MAKER'." >&2
  exit 1
fi
./gradlew assembleDebug -q --console=plain
for EXTRA in ../apks/*.apk; do
  [ -e "$EXTRA" ] || continue
  echo "Installing $(basename "$EXTRA")"
  "$PY" -I ../tools/b64push.py "$EXTRA" /data/local/tmp/extra.apk
  OUT=$(printf '%s\n' "pm install -r /data/local/tmp/extra.apk" "rm -f /data/local/tmp/extra.apk" \
    | "$PY" -I ../tools/tv.py --batch)
  echo "$OUT"
  case "$OUT" in *Success*) ;; *) echo "Installing $(basename "$EXTRA") failed." >&2; exit 1 ;; esac
done
APK=app/build/outputs/apk/debug/app-debug.apk
"$PY" -I ../tools/b64push.py "$APK" /data/local/tmp/tvhome.apk
printf '%s\n' \
  "pm install -r /data/local/tmp/tvhome.apk" \
  "rm -f /data/local/tmp/tvhome.apk" \
  "pm grant com.gathin.tvhome android.permission.WRITE_SECURE_SETTINGS" \
  "settings put secure enabled_accessibility_services com.gathin.tvhome/com.gathin.tvhome.HomeRedirectService" \
  "settings put secure accessibility_enabled 1" \
  "settings put secure screensaver_components com.gathin.tvhome/com.gathin.tvhome.PhotoDream" \
  "am start -n com.gathin.tvhome/.MainActivity" \
  | "$PY" -I ../tools/tv.py --batch
echo "Installed. Home opens the launcher. To go back to Amazon's home screen, press Menu on the"
echo "launcher's Settings button and choose Use Amazon Home Screen."
