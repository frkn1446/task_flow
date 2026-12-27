"""Device durability checks on the release build (DNT-33 to DNT-36).

These checks need a real app process, an `adb install -r`, a killed process
and a rebooted device, which no in-process test (widget or Patrol) can do.
They drive the release APK through adb: deep links (`taskflow://<route>`),
the share intent and taps on what `uiautomator dump` reports.

  python tool/device_checks.py upgrade        # the new version over the old
  python tool/device_checks.py process-death  # am kill, recents, reboot
  python tool/device_checks.py outside        # taps with the app dead
  python tool/device_checks.py all

Options: --device emulator-5554, --skip-build (reuse build/dnt36/*.apk),
--old 1.0.0 (the version the upgrade starts from).
Every step prints one line; the exit code is 0 only when all checks pass.
Results go to logs/device-checks-<stamp>.md as well.
"""

from __future__ import annotations

import argparse
import json
import re
import shutil
import subprocess
import sys
import time
import xml.etree.ElementTree as ET
import zipfile
from datetime import datetime
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
PACKAGE = "com.furkan.task_flow"
ACTIVITY = f"{PACKAGE}/.MainActivity"
OUT = ROOT / "build" / "dnt36"
# Earlier releases, kept from the runs of these checks.
OLD_APKS = {
    "1.0.0": ROOT / "build" / "dnt33" / "task_flow-1.apk",
    "1.1.0": ROOT / "build" / "dnt34" / "task_flow-new.apk",
    "1.1.1": ROOT / "build" / "dnt35" / "task_flow-new.apk",
}
OLD_VERSION = "1.1.1"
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


def wait_calm(limit: int = 420) -> None:
    """An emulator that is busy (after a boot) drops taps and shows "System
    UI isn't responding"; the checks start once it has calmed down."""
    end = time.time() + limit
    while time.time() < end:
        load = re.search(r"load average: ([\d.]+)", shell("uptime"))
        if load and float(load.group(1)) < 3:
            return
        time.sleep(5)
    say("     (the device is still busy; going on)")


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
        # A failed dump leaves the file of the last one behind.
        raw = shell("rm -f /sdcard/tf_ui.xml; "
                    "uiautomator dump /sdcard/tf_ui.xml >/dev/null; "
                    "cat /sdcard/tf_ui.xml", check=False)
        start = raw.find("<?xml")
        if start >= 0:
            try:
                root = ET.fromstring(raw[start:])
                found = [Node(el) for el in root.iter("node")]
                wait = [n for n in found if n.label == "Wait"]
                if wait and any("isn't responding" in n.label for n in found):
                    x, y = wait[0].centre
                    shell(f"input tap {x} {y}")
                    say("     (the system asked to wait: "
                        f"{next(n.label for n in found if n.label)})")
                    time.sleep(5)
                    continue
                return found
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


def pubspec_version() -> tuple[str, str]:
    text = (ROOT / "pubspec.yaml").read_text(encoding="utf-8")
    m = re.search(r"^version: ([\d.]+)\+(\d+)", text, re.M)
    if m is None:
        raise RuntimeError("no version in pubspec.yaml")
    return m.group(1), m.group(2)


def build(skip: bool) -> tuple[Path, Path]:
    """An earlier release (OLD_VERSION; to make one again run `flutter build
    apk --release` at its commit) and this version, both signed with the
    permanent key."""
    old, new = OLD_APKS[OLD_VERSION], OUT / "task_flow-new.apk"
    if not old.exists():
        raise RuntimeError(f"the APK of {OLD_VERSION} is missing: {old}")
    if skip and new.exists():
        return old, new
    OUT.mkdir(parents=True, exist_ok=True)
    flutter = shutil.which("flutter.bat") or shutil.which("flutter") or "flutter"
    apk = ROOT / "build" / "app" / "outputs" / "flutter-apk" / "app-release.apk"
    say(f"     building release {'+'.join(pubspec_version())}")
    with open(LOGS / "device-build.log", "w", encoding="utf-8") as log:
        subprocess.run(
            [flutter, "build", "apk", "--release"],
            cwd=ROOT, stdout=log, stderr=subprocess.STDOUT, check=True,
        )
    shutil.copyfile(apk, new)
    return old, new


def downloads() -> list[str]:
    return shell("ls /sdcard/Download").splitlines()


def database(name: str) -> dict[str, dict[str, dict[str, object]]]:
    """Every table row by row, out of a backup the app itself saves through
    the system's file dialog (the emulator image gives no root)."""
    # The Download folder may hold other people's files: only the file this
    # step adds is ever touched.
    there = set(downloads())
    open_route("backup")
    tap(r"^Yedek al$")
    time.sleep(2)
    tap(r"(?i)^(kaydet|save)$")
    time.sleep(3)
    added = [f for f in downloads() if f not in there]
    if len(added) != 1 or not added[0].endswith(".zip"):
        raise RuntimeError(f"expected one new backup, found {added}")
    path = f"/sdcard/Download/{added[0]}"
    local = LOGS / f"device-backup-{name}.zip"
    adb("pull", path, str(local))
    shell(f"rm '{path}'")
    out: dict[str, dict[str, dict[str, object]]] = {}
    with zipfile.ZipFile(local) as z:
        for entry in z.namelist():
            if not re.fullmatch(r"data/\w+\.json", entry):
                continue
            out[Path(entry).stem] = {
                str(r.get("id") or r.get("key")
                    or json.dumps(r, sort_keys=True)): r
                for r in json.loads(z.read(entry))
            }
    return out


def restore_old_backup() -> None:
    """The backup of the version before DNT-34, through the app's screen."""
    source = ROOT / "test" / "fixtures" / "backup" / "backup_schema_v14.zip"
    adb("push", str(source), "/sdcard/Download/eski_yedek.zip")
    shell("am broadcast -a android.intent.action.MEDIA_SCANNER_SCAN_FILE "
          "-d file:///sdcard/Download/eski_yedek.zip")
    open_route("backup")
    tap(r"^Yedekten geri yükle$")
    time.sleep(2)
    if find(r"^eski_yedek\.zip", wait=4) is None:
        # The dialog may open on another folder.
        tap(r"(?i)(kökleri göster|show roots)")
        tap(r"^(İndirilenler|Downloads?|İndirme)$")
    tap(r"^eski_yedek\.zip")
    time.sleep(2)
    tap(r"^Tam değiştir")
    # The dialog's button, not its title.
    tap(r"^Tam değiştir(\nTam değiştir)?$", wait=4)
    time.sleep(4)
    shell("rm /sdcard/Download/eski_yedek.zip")


def fresh_install(apk: Path) -> None:
    # What an earlier look at the device left open would cover the app; Do Not
    # Disturb would hide the notification.
    shell("cmd statusbar collapse")
    shell("cmd notification set_dnd off")
    adb("uninstall", PACKAGE, check=False)
    adb("install", str(apk), timeout=300)
    shell(f"pm grant {PACKAGE} android.permission.POST_NOTIFICATIONS", check=False)


def first_start() -> None:
    """Through the introduction with the sample data."""
    launch()
    for _ in range(6):
        if find(r"^(Örnek verilerle başla|İleri)$", wait=12) and find(
            r"^Örnek verilerle başla$", wait=1
        ):
            tap(r"^Örnek verilerle başla$")
            break
        if not tap(r"^(Atla|İleri)$", wait=4):
            break
    time.sleep(3)


def settle_carry_over() -> None:
    """"Dünden kalanlar" covers Bugün on the first start of a day."""
    if find(r"^Hepsini devret$", wait=3) is not None:
        tap(r"^Hepsini devret$")
        time.sleep(2)
        tap(r"^Kapat$")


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


# -------------------------------------------------------------- checks ----


# Device bookkeeping, not the user's data.
BOOKKEEPING = {"ui_state"}


def upgrade(skip_build: bool) -> None:
    say("== the new version over the old one with adb install -r ==")
    old, new = build(skip_build)
    fresh_install(old)
    first_start()
    # Real data in every kind of table, and a paused timer.
    restore_old_backup()
    open_route("timer")
    # The backup brings timers of its own; 1.0.0 offers a new one only when
    # they are over.
    for _ in range(4):
        if find(r"^Serbest zamanlayıcı başlat$", wait=3) is not None:
            break
        tap(r"^Bitir$")
        time.sleep(2)
    tap(r"^Serbest zamanlayıcı başlat$")
    time.sleep(3)
    tap(r"^Duraklat$")
    title = f"Guncelleme testi {datetime.now():%H%M%S}"
    share_text(title)
    info_before = package_info()
    check(f"the old version {OLD_VERSION} is installed",
          info_before["versionName"].startswith(OLD_VERSION), str(info_before))
    screenshot("upgrade-before")
    before = database("before")
    check("the old version holds data",
          any(r["title"] == title for r in before["tasks"].values())
          and len(before["routines"]) > 0 and len(before["timer_sessions"]) > 0,
          ", ".join(f"{k} {len(v)}" for k, v in before.items() if v))

    adb("install", "-r", str(new), timeout=300)
    name, number = pubspec_version()
    info_after = package_info()
    check(f"{name}+{number} installed over it",
          info_after["versionName"].startswith(name)
          and info_after["versionCode"].startswith(number), str(info_after))
    check("same installation (first install time kept)",
          info_after["firstInstallTime"] == info_before["firstInstallTime"])
    launch()
    time.sleep(5)
    check("no introduction after the update", find(r"^Atla$", wait=3) is None)
    # "Dünden kalanlar" covers the tabs; closed, so that it changes nothing.
    if find(r"^Hepsini devret$", wait=3) is not None:
        tap(r"^Kapat$")
    check("the four tabs of the new version",
          all(find(rf"^{tab}", wait=5) for tab in
              ("Bugün", "Rutinler", "Projeler", "Diğer")))
    screenshot("upgrade-after")
    after = database("after")
    for table, rows in before.items():
        if table in BOOKKEEPING:
            continue
        if table == "timer_sessions":
            check("a paused timer is among them",
                  any(r["state"] == "paused" for r in rows.values()))
        lost = [k for k in rows if k not in after.get(table, {})]
        changed = [
            f"{k}: {c} {v!r} -> {after[table][k].get(c)!r}"
            for k, row in rows.items() if k not in lost
            for c, v in row.items() if after[table][k].get(c) != v
        ]
        check(f"table {table}: {len(rows)} rows unchanged",
              not lost and not changed, f"lost {lost}, changed {changed}"
              if lost or changed else "")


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


CHAIN = r"^Sabah(?!\w)"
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


def kill_app() -> bool:
    shell("input keyevent KEYCODE_HOME")
    time.sleep(2)
    # The headless engine keeps a finished process around for a moment.
    for _ in range(10):
        shell(f"am kill {PACKAGE}")
        time.sleep(1)
        if pid() == "":
            return True
    return False


def until(ok, limit: float = 15) -> float | None:
    """Seconds until [ok] holds, or None."""
    begin = time.time()
    while time.time() - begin < limit:
        if ok():
            return time.time() - begin
        time.sleep(0.1)
    return None


def timer_buttons() -> list[str]:
    """The buttons of the timer notification as the system keeps them.
    `uiautomator` cannot read the shade while the countdown ticks in it."""
    raw = shell("dumpsys notification --noredact")
    for record in raw.split("NotificationRecord(")[1:]:
        if f"pkg={PACKAGE}" in record[:200] and "channel=timer" in record[:600]:
            return re.findall(r'\[\d\] "([^"]+)" ->', record)
    return []


# Where the buttons are in the open shade of task_flow_telefon (1080×2400),
# with a free timer as the only notification. "Duraklatıldı" adds a line, so
# the buttons of a paused timer are lower; Bitir is pressed while it runs.
BUTTONS = {"Duraklat": (246, 1032), "Devam": (230, 1101), "Bitir": (420, 1032)}


def buttons_become(expected: list[str], limit: float = 20) -> float | None:
    begin = time.time()
    while time.time() - begin < limit:
        if timer_buttons()[:len(expected) or 1] == expected:
            return time.time() - begin
        time.sleep(0.2)
    return None


def shade_tap(label: str) -> None:
    """A real touch on a button of the notification."""
    shell("cmd statusbar expand-notifications")
    time.sleep(2.5)
    x, y = BUTTONS[label]
    shell(f"input tap {x} {y}")


def outside(skip_build: bool) -> None:
    say("== notification buttons with the app dead; stepped routine over a reboot ==")
    _, new = build(skip_build)
    fresh_install(new)
    first_start()
    wait_calm()
    open_route("timer")
    tap(r"^Serbest zamanlayıcı başlat$")
    started = time.time()
    time.sleep(3)

    for button, then in (("Duraklat", "Devam"), ("Devam", "Duraklat"),
                         ("Bitir", None)):
        before = timer_buttons()
        dead = kill_app()
        shade_tap(button)
        took = buttons_become([then] if then else [])
        check(f"{button} in the notification with the app dead",
              dead and button in before and took is not None,
              f"process dead {dead}, buttons {before} -> {timer_buttons()}, "
              f"{took or 0:.1f} s")
        screenshot(f"shade-after-{button}")
        shell("cmd statusbar collapse")
        # The headless engine writes the database.
        time.sleep(6)
        open_route("timer")
        shown = {None: r"^Serbest zamanlayıcı başlat$", "Devam": r"^Devam$",
                 "Duraklat": r"^Duraklat$"}[then]
        check(f"the app agrees after {button}", find(shown, wait=8) is not None)

    # The old backup, then its stepped routine through a reboot.
    restore_old_backup()
    open_route("projects")
    check("the old backup is loaded", find("Tez yazımı", wait=8) is not None)
    screenshot("old-backup")
    open_route("today")
    settle_carry_over()
    node = find(CHAIN, wait=8)
    if not check("its stepped routine is on Bugün", node is not None):
        return
    starts = [n for n in nodes() if n.package == PACKAGE and n.label == "Başlat"
              and abs(n.centre[1] - node.centre[1]) < 60]
    x, y = starts[0].centre
    shell(f"input tap {x} {y}")
    started = time.time()
    time.sleep(3)
    first = step_left()
    kill_app()
    adb("reboot")
    wait_boot()
    time.sleep(25)
    wait_calm()
    open_route("today")
    tap(CHAIN)
    time.sleep(2)
    left = step_left()
    real = int(time.time() - started)
    check("the step shows the right time after the reboot",
          first is not None and left is not None
          and abs((first + 3 - left) - real) <= 10,
          f"{first} s at the start, {left} s now, {real} s passed")
    screenshot("stepped-after-reboot")


def step_left() -> int | None:
    """The time of the step on the run page; negative when it is over."""
    for label in app_labels():
        m = re.search(r"(\+?)(\d{1,3}):(\d{2})(?!\d)", label)
        if m:
            value = int(m.group(2)) * 60 + int(m.group(3))
            return -value if m.group(1) else value
    return None


def main() -> int:
    global DEVICE, OLD_VERSION
    sys.stdout.reconfigure(encoding="utf-8")
    parser = argparse.ArgumentParser()
    parser.add_argument("check", choices=["upgrade", "process-death", "outside", "all"])
    parser.add_argument("--device", default=DEVICE)
    parser.add_argument("--skip-build", action="store_true")
    parser.add_argument("--old", choices=sorted(OLD_APKS), default=OLD_VERSION,
                        help="the version the upgrade starts from")
    args = parser.parse_args()
    DEVICE = args.device
    OLD_VERSION = args.old
    LOGS.mkdir(exist_ok=True)
    started = datetime.now()
    wait_calm()
    try:
        if args.check in ("upgrade", "all"):
            upgrade(args.skip_build)
        if args.check in ("process-death", "all"):
            process_death(args.skip_build or args.check == "all")
        if args.check in ("outside", "all"):
            outside(args.skip_build or args.check == "all")
    except Exception as error:  # noqa: BLE001 - report and fail
        check("no unexpected error", False, repr(error))
    say(f"RESULT: {'PASS' if not FAILED else 'FAIL ' + ', '.join(FAILED)}")
    report = LOGS / f"device-checks-{started:%Y%m%d-%H%M%S}.md"
    report.write_text("\n".join(REPORT) + "\n", encoding="utf-8")
    return 0 if not FAILED else 1


if __name__ == "__main__":
    sys.exit(main())
