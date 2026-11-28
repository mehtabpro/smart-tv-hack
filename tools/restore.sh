#!/usr/bin/env bash
# Re-enable every package listed in a debloat file and reset animation scales. Pass the same list
# you used with tools/disable.sh. Amazon's home screen is never disabled, so there is no launcher to
# restore: to go back to it, press Menu on the launcher's Settings button and choose Use Amazon Home Screen.
#
# Usage: TV_HOST=192.168.1.50 tools/restore.sh examples/hisense-fire-tv-AFTOLCBC82/debloat.txt
set -euo pipefail
cd "$(dirname "$0")/.."
LIST="${1:?usage: restore.sh <debloat list>}"
PY=tools/venv/bin/python
{
  grep -vE '^\s*(#|$)' "$LIST" | sed -E 's/\s+#.*$//' | awk '{print "pm enable " $1}'
  echo "settings put global window_animation_scale 1.0"
  echo "settings put global transition_animation_scale 1.0"
  echo "settings put global animator_duration_scale 1.0"
  echo "pm list packages -d"
} | "$PY" -I tools/tv.py --batch
