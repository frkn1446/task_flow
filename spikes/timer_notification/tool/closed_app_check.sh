#!/usr/bin/env bash
# ROADMAP 0.2.2 / 0.2.3: a notification action tapped while the app process
# is dead runs the background isolate, which writes to the Drift database.
#
# Usage (from spikes/timer_notification, emulator running):
#   bash tool/closed_app_check.sh
# TAP is the centre of the "+5 min" action of the first notification in the
# expanded shade on a 1080x2400 screen (measured with uiautomator dump while
# the timer was paused; the shade cannot be dumped while a chronometer runs).
set -euo pipefail
export MSYS_NO_PATHCONV=1
PKG=com.furkan.timer_spike
DEV=${DEVICE:-emulator-5554}
TAP=${TAP:-"611 1041"}
OUT=${OUT:-../../tmp}
a() { adb -s "$DEV" "$@"; }

APK=build/app/outputs/flutter-apk/app-debug.apk
[ -f "$APK" ] || flutter build apk --debug > "$OUT/closed_build.log" 2>&1
a uninstall "$PKG" > /dev/null 2>&1 || true
a install -r "$APK" > /dev/null
a shell pm grant "$PKG" android.permission.POST_NOTIFICATIONS
a shell am start -n "$PKG/.MainActivity" --ez autostart true > /dev/null
sleep 8
a shell input keyevent KEYCODE_HOME
sleep 2
a shell am kill "$PKG"
sleep 2
if a shell pidof "$PKG" > /dev/null; then echo "FAIL: process still alive"; exit 1; fi
echo "app process killed; notification still posted:"
a shell dumpsys notification | grep -c "pkg=$PKG" || true

a shell cmd statusbar expand-notifications
sleep 2
a shell input tap $TAP
sleep 8
echo "process after tap: $(a shell pidof "$PKG" || echo none)"
a shell cmd statusbar collapse

mkdir -p "$OUT"
rm -f "$OUT"/closed_spike.sqlite*
for f in $(a shell run-as "$PKG" ls app_flutter | tr -d '\r' | grep '^spike.sqlite'); do
  a exec-out run-as "$PKG" cat "app_flutter/$f" > "$OUT/closed_$f"
done
python - "$OUT/closed_spike.sqlite" <<'PY'
import sqlite3, sys
c = sqlite3.connect(sys.argv[1])
ev = [f"{k}@{o}" for k, o in c.execute("select kind, origin from events order by id")]
kv = dict(c.execute("select k, v from kv"))
print("events:", ev)
ok = ev[:2] == ["start@main", "action:plus5@background"]
print("CLOSED-APP CHECK", "PASSED" if ok else "FAILED")
sys.exit(0 if ok else 1)
PY
