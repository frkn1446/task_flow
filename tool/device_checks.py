"""Device durability checks on the release build (DNT-33, 3c and 3d).

These checks need a real app process, an `adb install -r`, a killed process
and a rebooted device, which no in-process test (widget or Patrol) can do.
They drive the release APK through adb: deep links (`taskflow://<route>`),
the share intent and taps on what `uiautomator dump` reports.

  python tool/device_checks.py upgrade        # 3c: install -r keeps data
  python tool/device_checks.py process-death  # 3d: am kill, recents, reboot
  python tool/device_checks.py all

Options: --device emulator-5554, --skip-build (reuse build/dnt33/*.apk).
Every step prints one line; the exit code is 0 only when all checks pass.
Results go to logs/device-checks-<stamp>.md as well.
"""

from __future__ import annotations

import argparse
import re
import shutil
import subprocess
import sys
import time
import xml.etree.ElementTree as ET
from datetime import datetime
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
PACKAGE = "com.furkan.task_flow"
ACTIVITY = f"{PACKAGE}/.MainActivity"
OUT = ROOT / "build" / "dnt33"
LOGS = ROOT / "logs"

DEVICE = "emulator-5554"
REPORT: list[str] = []
FAILED: list[str] = []


# ----------------------------------------------------------------- adb ----


def adb(*args: str, check: bool = True, timeout: int = 120) -> str:
    result = subprocess.run(
        ["adb", "-s", DEVICE, *args],
        capture_output=True,
        text=True,
        encoding="utf-8",
        errors="replace",
        timeout=timeout,
    )
    if check and result.returncode != 0:
        raise RuntimeError(f"adb {' '.join(args)} failed: {result.stderr.strip()}")
    return result.stdout


def shell(command: str, check: bool = True, timeout: int = 120) -> str:
    return adb("shell", command, check=check, timeout=timeout)


def say(line: str) -> None:
    print(line, flush=True)
    REPORT.append(line)


def check(name: str, ok: bool, detail: str = "") -> bool:
    say(f"{'PASS' if ok else 'FAIL'} {name}{': ' + detail if detail else ''}")
    if not ok:
        FAILED.append(name)
    return ok


def pid() -> str:
    return shell(f"pidof {PACKAGE}", check=False).strip()


def open_route(route: str) -> None:
    shell(
        f"am start -W -a android.intent.action.VIEW -d taskflow://{route} {PACKAGE}",
    )
    time.sleep(2.5)


def launch() -> None:
    shell(f"am start -W -n {ACTIVITY}")
    time.sleep(3)


def wait_boot(limit: int = 300) -> None:
    adb("wait-for-device", timeout=limit)
    end = time.time() + limit
    while time.time() < end:
        if shell("getprop sys.boot_completed", check=False).strip() == "1":
            return
        time.sleep(3)
    raise RuntimeError("the device did not finish booting")


# ------------------------------------------------------------ screen ----


class Node:
    def __init__(self, el: ET.Element) -> None:
        self.text = el.get("text") or ""
        self.desc = el.get("content-desc") or ""
        self.package = el.get("package") or ""
        self.clickable = el.get("clickable") == "true"
        nums = [int(n) for n in re.findall(r"\d+", el.get("bounds") or "")]
        self.bounds = nums if len(nums) == 4 else [0, 0, 0, 0]

    @property
    def label(self) -> str:
        return (self.text or self.desc).strip()

    @property
    def centre(self) -> tuple[int, int]:
        x1, y1, x2, y2 = self.bounds
        return ((x1 + x2) // 2, (y1 + y2) // 2)


def nodes() -> list[Node]:
    for _ in range(5):
        raw = shell("uiautomator dump /sdcard/tf_ui.xml >/dev/null && cat /sdcard/tf_ui.xml",
                    check=False)
        start = raw.find("<?xml")
        if start >= 0:
            try:
                root = ET.fromstring(raw[start:])
                return [Node(el) for el in root.iter("node")]
            except ET.ParseError:
                pass
        time.sleep(1)
    raise RuntimeError("uiautomator dump failed")


def app_labels() -> list[str]:
    """The app's visible labels, top to bottom (system UI left out)."""
    return [n.label for n in nodes() if n.package == PACKAGE and n.label]


def find(pattern: str, wait: float = 10) -> Node | None:
    regex = re.compile(pattern)
    end = time.time() + wait
    while True:
        for n in nodes():
            if n.label and regex.search(n.label):
                return n
        if time.time() > end:
            return None
        time.sleep(1)


def tap(pattern: str, wait: float = 10) -> bool:
    node = find(pattern, wait)
    if node is None:
        say(f"     (not on screen: {pattern!r}; saw {app_labels()[:25]})")
        return False
    x, y = node.centre
    shell(f"input tap {x} {y}")
    time.sleep(1.5)
    return True


def screenshot(name: str) -> None:
    LOGS.mkdir(exist_ok=True)
    data = subprocess.run(
        ["adb", "-s", DEVICE, "exec-out", "screencap", "-p"], capture_output=True
    ).stdout
    (LOGS / f"device-{name}.png").write_bytes(data)


# ---------------------------------------------------------------- app ----


def build(skip: bool) -> tuple[Path, Path]:
    """Two release APKs, signed with the same key: 1.0.0+1 and 1.0.1+2."""
    OUT.mkdir(parents=True, exist_ok=True)
    old, new = OUT / "task_flow-1.apk", OUT / "task_flow-2.apk"
    if skip and old.exists() and new.exists():
        return old, new
    flutter = shutil.which("flutter.bat") or shutil.which("flutter") or "flutter"
    apk = ROOT / "build" / "app" / "outputs" / "flutter-apk" / "app-release.apk"
    for target, name, number in ((old, "1.0.0", "1"), (new, "1.0.1", "2")):
        say(f"     building release {name}+{number}")
        with open(LOGS / f"device-build-{number}.log", "w", encoding="utf-8") as log:
            subprocess.run(
                [flutter, "build", "apk", "--release", "--build-name", name,
                 "--build-number", number],
                cwd=ROOT, stdout=log, stderr=subprocess.STDOUT, check=True,
            )
        shutil.copyfile(apk, target)
    return old, new


def fresh_install(apk: Path) -> None:
    adb("uninstall", PACKAGE, check=False)
    adb("install", str(apk), timeout=300)
    shell(f"pm grant {PACKAGE} android.permission.POST_NOTIFICATIONS", check=False)


def first_start() -> None:
    """Through the introduction with the sample data."""
    launch()
    for _ in range(6):
        if find(r"^Örnek verilerle başla$", wait=2):
            tap(r"^Örnek verilerle başla$")
            break
        if not tap(r"^(Atla|İleri)$", wait=4):
            break
    time.sleep(3)


def share_text(text: str) -> None:
    shell(
        "am start -W -a android.intent.action.SEND -t text/plain "
        f"--es android.intent.extra.TEXT '{text}' -n {ACTIVITY}"
    )
    time.sleep(3)


def package_info() -> dict[str, str]:
    raw = shell(f"dumpsys package {PACKAGE}")
    info = {}
    for key in ("versionCode", "versionName", "firstInstallTime", "lastUpdateTime"):
        m = re.search(rf"{key}=([^\n]*?)(?:\s+\w+=|\n|$)", raw)
        info[key] = m.group(1).strip() if m else ""
    return info


def snapshot(routes: list[str]) -> dict[str, list[str]]:
    """The labels of each route; `projects:<Tab>` opens a tab of Projeler."""
    out = {}
    for route in routes:
        path, _, tab = route.partition(":")
        open_route(path)
        if tab:
            tap(rf"^{tab}")
        out[route] = app_labels()
    return out


# -------------------------------------------------------------- checks ----


# Screens whose text does not move with the clock.
STABLE_ROUTES = [
    "projects",
    "projects:Rutinler",
    "projects:Inbox",
    "settings",
    "calendar",
    "locked-days",
    "trash",
]


def upgrade(skip_build: bool) -> None:
    say("== 3c: update with adb install -r ==")
    old, new = build(skip_build)
    fresh_install(old)
    first_start()
    stamp = datetime.now().strftime("%H%M%S")
    title = f"Guncelleme testi {stamp}"
    share_text(title)
    # Settings the update must keep: the theme (Gece) in dark mode.
    open_route("themes")
    choose_theme("Gece")
    open_route("settings")
    tap(r"^Açık / koyu")
    tap(r"^Koyu$")
    before = snapshot(STABLE_ROUTES)
    info_before = package_info()
    check("1.0.0+1 installed", info_before["versionCode"].startswith("1"),
          str(info_before))
    check("the shared task is in Inbox before the update",
          title in before["projects:Inbox"])
    check("the theme and the mode are set",
          "Tema, Gece" in before["settings"]
          and "Açık / koyu, Koyu" in before["settings"])
    screenshot("upgrade-before")

    adb("install", "-r", str(new), timeout=300)
    info_after = package_info()
    check("1.0.1+2 installed over it", info_after["versionCode"].startswith("2"),
          str(info_after))
    check("same installation (first install time kept)",
          info_after["firstInstallTime"] == info_before["firstInstallTime"])
    launch()
    check("no introduction after the update", find(r"^Atla$", wait=3) is None)
    after = snapshot(STABLE_ROUTES)
    screenshot("upgrade-after")
    for route in STABLE_ROUTES:
        same = before[route] == after[route]
        detail = "" if same else f"before {before[route]} after {after[route]}"
        check(f"screen {route} identical after the update", same, detail)
    check("the shared task survived", title in after["projects:Inbox"])
    check("the theme and the mode survived",
          "Tema, Gece" in after["settings"]
          and "Açık / koyu, Koyu" in after["settings"])


def choose_theme(name: str) -> None:
    """Applies [name] from the theme gallery."""
    node = find(rf"^{name}", wait=8)
    if node is None:
        say(f"     theme {name} not found")
        return
    # The "Uygula" button of that theme's card is the next one below it.
    labels = [n for n in nodes() if n.package == PACKAGE]
    below = [n for n in labels if re.match(r"^Uygula", n.label)
             and n.bounds[1] >= node.bounds[1]]
    if below:
        x, y = below[0].centre
        shell(f"input tap {x} {y}")
        time.sleep(2)


PLANNED = 25 * 60  # the free timer's default length


def timer_left() -> int | None:
    """The time left on the timer screen, in seconds."""
    for label in app_labels():
        m = re.search(r"(?:(\d+):)?(\d{1,2}):(\d{2})", label)
        if m:
            h = int(m.group(1) or 0)
            return h * 3600 + int(m.group(2)) * 60 + int(m.group(3))
    return None


def check_timer(name: str, started: float, slack: int = 5) -> None:
    """The timer screen shows what is really left of the 25 minutes."""
    open_route("timer")
    left = timer_left()
    real = int(time.time() - started)
    check(name, left is not None and abs((PLANNED - left) - real) <= slack,
          f"shown {left}s left, {real}s really passed")


def device_now_ms() -> int:
    return int(shell("date +%s").strip()) * 1000


def app_alarms(after_ms: int = 0) -> list[str]:
    """The app's pending alarms ('action epoch-ms'), sorted; only those due
    after [after_ms]."""
    raw = shell("dumpsys alarm")
    start = raw.find("pending alarms:")
    stop = raw.find("LazyAlarmStore", start)
    section = raw[start:stop if stop > 0 else len(raw)]
    found = []
    for block in re.split(r"\n\s*(?=(?:RTC|ELAPSED)\S* #\d+:)", section):
        head = block.split("\n", 1)[0]
        if PACKAGE not in head:
            continue
        when = re.search(r"origWhen (\d+)", head)
        tag = re.search(r"tag=\*\w+\*:(\S+)", block)
        if when and int(when.group(1)) > after_ms:
            found.append(f"{tag.group(1) if tag else '?'} {when.group(1)}")
    return sorted(found)


def focus_minutes() -> int | None:
    open_route("stats")
    tap(r"^Gün$", wait=3)
    for label in app_labels():
        m = re.search(r"Odak süresi\n(?:(\d+) sa ?)?(\d+)? ?dk", label)
        if m:
            return int(m.group(1) or 0) * 60 + int(m.group(2) or 0)
    return None


def process_death(skip_build: bool) -> None:
    say("== 3d: process death and reboot ==")
    _, new = build(skip_build)
    fresh_install(new)
    first_start()
    open_route("timer")
    tap(r"^Serbest zamanlayıcı başlat$")
    started = time.time()
    time.sleep(5)
    check_timer("a 25 minute timer runs", started)

    # 1) am kill (what the system does to a background app).
    shell("input keyevent KEYCODE_HOME")
    time.sleep(2)
    shell(f"am kill {PACKAGE}")
    time.sleep(3)
    check("am kill ended the process", pid() == "", f"pid {pid()}")
    time.sleep(20)
    check_timer("after am kill the timer shows the right time", started)

    # 2) Swiped away from the recent apps.
    shell("input keyevent KEYCODE_APP_SWITCH")
    time.sleep(2.5)
    # `input swipe` is too quick for the launcher's card; a finger-like
    # sequence of moves throws the card away.
    moves = "; ".join(f"input motionevent MOVE 540 {y}" for y in range(1200, 100, -150))
    shell(f"input motionevent DOWN 540 1300; {moves}; input motionevent UP 540 150")
    time.sleep(3)
    shell("input keyevent KEYCODE_HOME")
    time.sleep(2)
    check("swiping it from the recent apps ended the process", pid() == "",
          f"pid {pid()}")
    time.sleep(20)
    check_timer("after the recent apps the timer shows the right time", started)

    # 3) Reboot: the timer alarms and the notification plan come back.
    shell("input keyevent KEYCODE_HOME")
    time.sleep(2)
    before = app_alarms()
    plan = [a for a in before if ".PLAN_ALARM_" in a]
    timer = [a for a in before if ".TIMER_ALARM_" in a]
    check("timer and plan alarms are set before the reboot",
          len(plan) > 0 and len(timer) > 0,
          f"{len(plan)} plan, {len(timer)} timer alarms")
    adb("reboot")
    wait_boot()
    # BOOT_COMPLETED reaches the apps one after the other; on the emulator
    # the app's receiver ran about 20 s after sys.boot_completed. The app is
    # not opened while waiting: only the receiver may put the alarms back.
    end = time.time() + 180
    while True:
        now = device_now_ms() + 5000
        after = app_alarms(now)
        due = [a for a in before if int(a.split()[1]) > now]
        if after == due or time.time() > end:
            break
        time.sleep(3)
    check("the same alarms after the reboot, before the app is opened",
          after == due,
          f"{len(after)} of {len(due)}; missing {sorted(set(due) - set(after))} "
          f"extra {sorted(set(after) - set(due))}")
    check_timer("after the reboot the timer shows the right time", started, 8)

    # 4) The record: finish and read today's focus time.
    open_route("timer")
    tap(r"^Bitir$")
    real_min = (time.time() - started) / 60
    minutes = focus_minutes()
    check("the finished session is stored with its real length",
          minutes is not None and abs(minutes - real_min) <= 1,
          f"focus {minutes} min, really {real_min:.1f} min")
    screenshot("process-death-end")


def main() -> int:
    global DEVICE
    sys.stdout.reconfigure(encoding="utf-8")
    parser = argparse.ArgumentParser()
    parser.add_argument("check", choices=["upgrade", "process-death", "all"])
    parser.add_argument("--device", default=DEVICE)
    parser.add_argument("--skip-build", action="store_true")
    args = parser.parse_args()
    DEVICE = args.device
    LOGS.mkdir(exist_ok=True)
    started = datetime.now()
    try:
        if args.check in ("upgrade", "all"):
            upgrade(args.skip_build)
        if args.check in ("process-death", "all"):
            process_death(args.skip_build or args.check == "all")
    except Exception as error:  # noqa: BLE001 - report and fail
        check("no unexpected error", False, repr(error))
    say(f"RESULT: {'PASS' if not FAILED else 'FAIL ' + ', '.join(FAILED)}")
    report = LOGS / f"device-checks-{started:%Y%m%d-%H%M%S}.md"
    report.write_text("\n".join(REPORT) + "\n", encoding="utf-8")
    return 0 if not FAILED else 1


if __name__ == "__main__":
    sys.exit(main())
