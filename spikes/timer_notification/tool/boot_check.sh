#!/usr/bin/env bash
# ROADMAP 0.2.5: after a reboot (BOOT_COMPLETED) the ongoing timer
# notification is rebuilt from the database by the Dart entrypoint bootMain,
# and the exact alarm is re-registered by flutter_local_notifications.
#
# Usage (from spikes/timer_notification, emulator running):
#   bash tool/boot_check.sh
set -euo pipefail
export MSYS_NO_PATHCONV=1
PKG=com.furkan.timer_spike
DEV=${DEVICE:-emulator-5554}
ALARM_IN=${ALARM_IN:-180}
OUT=${OUT:-../../tmp}
a() { adb -s "$DEV" "$@"; }
has_title() { a shell dumpsys notification --noredact | grep -c "android.title=String ($1)" || true; }

APK=build/app/outputs/flutter-apk/app-debug.apk
[ -f "$APK" ] || flutter build apk --debug > "$OUT/boot_build.log" 2>&1
a uninstall "$PKG" > /dev/null 2>&1 || true
a install -r "$APK" > /dev/null
a shell pm grant "$PKG" android.permission.POST_NOTIFICATIONS
a shell am start -n "$PKG/.MainActivity" --ez autostart true --ei alarmIn "$ALARM_IN" > /dev/null
started=$(date +%s)
sleep 8
echo "before reboot: timer=$(has_title 'Deep work') pending alarms=$(a shell dumpsys alarm | grep -c "$PKG" || true)"

a reboot
a wait-for-device
until [ "$(a shell getprop sys.boot_completed | tr -d '\r')" = "1" ]; do sleep 2; done
echo "booted after $(( $(date +%s) - started ))s"
# BOOT_COMPLETED reaches apps some time after boot_completed=1 (~30 s on the
# emulator), so poll instead of sleeping a fixed time.
timer=0
for _ in $(seq 60); do
  timer=$(has_title 'Deep work')
  [ "$timer" -gt 0 ] && break
  sleep 2
done
echo "after reboot: timer notification=$timer pending alarms=$(a shell dumpsys alarm | grep -c "$PKG" || true)"

wait=$(( started + ALARM_IN + 10 - $(date +%s) ))
[ "$wait" -gt 0 ] && sleep "$wait"
alarm=$(has_title 'Time is up')
echo "alarm notification=$alarm"

mkdir -p "$OUT"
rm -f "$OUT"/boot_spike.sqlite*
for f in $(a shell run-as "$PKG" ls app_flutter | tr -d '\r' | grep '^spike.sqlite'); do
  a exec-out run-as "$PKG" cat "app_flutter/$f" > "$OUT/boot_$f"
done
python - "$OUT/boot_spike.sqlite" "$timer" "$alarm" <<'PY'
import sqlite3, sys
c = sqlite3.connect(sys.argv[1])
ev = [f"{k}@{o}" for k, o in c.execute("select kind, origin from events order by id")]
print("events:", ev)
ok = "restore@boot" in ev and int(sys.argv[2]) > 0 and int(sys.argv[3]) > 0
print("BOOT CHECK", "PASSED" if ok else "FAILED")
sys.exit(0 if ok else 1)
PY
