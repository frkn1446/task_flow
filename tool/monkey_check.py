"""Random taps on the release build (DNT-33, 5).

For every seed: clears logcat, runs
  adb shell monkey -p com.furkan.task_flow --pct-syskeys 0 --throttle 80 -s <seed> -v 15000
and then looks for trouble in three places:
  * the monkey's own output (// CRASH, // NOT RESPONDING, aborted),
  * logcat (FATAL EXCEPTION, ANR in, Flutter's "EXCEPTION CAUGHT BY" dumps,
    unhandled Dart exceptions),
  * the app's own error log (Ayarlar > Yedekleme > Hata günlüğü), where
    release builds put framework and platform errors ("E [tag]" lines).
Data the monkey creates stays on the device (allowed by DNT-33).

  python tool/monkey_check.py --apk build/app/outputs/flutter-apk/app-release.apk 101 202 303
  python tool/monkey_check.py --no-install 101          # reproduce one seed

Writes logs/monkey/<seed>-*.txt and logs/monkey/summary.md; exit 0 only
when no seed found anything.
"""

from __future__ import annotations

import argparse
import re
import subprocess
import sys
import time
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import device_checks as d  # noqa: E402

OUT = d.LOGS / "monkey"

LOGCAT_PATTERNS = {
    "FATAL EXCEPTION": r"FATAL EXCEPTION",
    "ANR": rf"ANR in {re.escape(d.PACKAGE)}",
    "Flutter error": r"EXCEPTION CAUGHT BY|Another exception was thrown",
    "Dart unhandled": r"Unhandled Exception|\[ERROR:flutter",
}


def app_error_log() -> list[str]:
    """Every line of the app's error log screen (scrolled through)."""
    d.open_route("logs")
    seen: list[str] = []
    for _ in range(25):
        fresh = [line for line in d.app_labels()
                 if re.match(r"^\d{4}-\d\d-\d\dT", line) and line not in seen]
        if not fresh:
            break
        seen.extend(fresh)
        d.shell("input swipe 540 1800 540 600 300")
        time.sleep(0.8)
    return seen


def run_seed(seed: int, events: int) -> list[str]:
    found: list[str] = []
    d.shell("logcat -c", check=False)
    d.launch()
    started = time.time()
    result = subprocess.run(
        ["adb", "-s", d.DEVICE, "shell",
         f"monkey -p {d.PACKAGE} --pct-syskeys 0 --throttle 80 -s {seed} -v {events}"],
        capture_output=True, text=True, encoding="utf-8", errors="replace",
        timeout=1800,
    )
    seconds = int(time.time() - started)
    out = result.stdout + result.stderr
    (OUT / f"{seed}-monkey.txt").write_text(out, encoding="utf-8")
    for name, pattern in {
        "monkey crash": r"// CRASH",
        "monkey ANR": r"// NOT RESPONDING",
        "monkey aborted": r"Monkey aborted",
    }.items():
        if re.search(pattern, out):
            found.append(name)
    if "Monkey finished" not in out:
        found.append("monkey did not finish")

    logcat = d.adb("logcat", "-d", "-b", "main,system,crash", timeout=120)
    (OUT / f"{seed}-logcat.txt").write_text(logcat, encoding="utf-8")
    for name, pattern in LOGCAT_PATTERNS.items():
        hits = [line for line in logcat.splitlines() if re.search(pattern, line)]
        if hits:
            found.append(f"{name}: {hits[0].strip()[:160]}")

    errors = [line for line in app_error_log() if re.search(r"T\S+ E \[", line)]
    (OUT / f"{seed}-applog.txt").write_text("\n".join(errors), encoding="utf-8")
    for line in errors:
        found.append(f"app log: {line[:160]}")
    d.say(f"seed {seed}: {events} events in {seconds}s, "
          f"{'nothing found' if not found else str(len(found)) + ' finding(s)'}")
    for f in found:
        d.say(f"     {f}")
    return found


def main() -> int:
    sys.stdout.reconfigure(encoding="utf-8")
    parser = argparse.ArgumentParser()
    parser.add_argument("seeds", nargs="+", type=int)
    parser.add_argument("--apk", default=str(d.ROOT / "build" / "app" / "outputs"
                                             / "flutter-apk" / "app-release.apk"))
    parser.add_argument("--no-install", action="store_true")
    parser.add_argument("--events", type=int, default=15000)
    parser.add_argument("--device", default=d.DEVICE)
    args = parser.parse_args()
    d.DEVICE = args.device
    OUT.mkdir(parents=True, exist_ok=True)
    if not args.no_install:
        d.fresh_install(Path(args.apk))
        d.first_start()
    rows = ["| Seed | Findings |", "|---|---|"]
    total = 0
    for seed in args.seeds:
        found = run_seed(seed, args.events)
        total += len(found)
        rows.append(f"| {seed} | {'<br>'.join(found) if found else '-'} |")
    (OUT / "summary.md").write_text("\n".join(rows) + "\n", encoding="utf-8")
    d.say(f"RESULT: {total} finding(s) in {len(args.seeds)} seed(s)")
    return 0 if total == 0 else 1


if __name__ == "__main__":
    sys.exit(main())
