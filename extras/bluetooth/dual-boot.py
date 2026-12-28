#!/usr/bin/env python3
"""Whiteout extra, optional: Bluetooth devices that work in Windows and Linux without pairing them again.

Windows and Linux share one Bluetooth chip, so a device such as earbuds takes them for the same computer and
remembers only one pairing key: that of the last pairing. This copies the key from Windows to Linux.

  sudo python3 extras/bluetooth/dual-boot.py          compare the keys, change nothing
  sudo python3 extras/bluetooth/dual-boot.py fix      copy the Windows key to Linux (asks for each device)
  sudo python3 extras/bluetooth/dual-boot.py undo     put the old Linux keys back

Add  --windows /path  if your Windows drive is not found by itself.
Windows is only ever read. Keys are secrets, so they are never shown.
"""
import contextlib
import json
import os
import re
import subprocess
import sys
import tempfile
from pathlib import Path

BLUEZ = Path(os.environ.get("WO_BLUEZ_DIR", "/var/lib/bluetooth"))
SAVED = Path(os.environ.get("WO_SAVED_KEYS", "/var/lib/whiteout-bluetooth/old-keys.json"))
KEY_LINE = re.compile(r"(^\[LinkKey\][^\[]*?^Key=)([0-9A-Fa-f]{32})[ \t]*$", re.M | re.S)


def stop(text):
    sys.exit(text)


def plain(address):
    return address.replace(":", "").lower()


# ---- Linux ----
def linux_devices():
    """{(adapter, device): {path, name, key}}; key is None for a device with another kind of key"""
    found = {}
    for info in sorted(BLUEZ.glob("*/*/info")):
        if not re.fullmatch(r"([0-9A-F]{2}:){5}[0-9A-F]{2}", info.parent.name):
            continue
        text = info.read_text(errors="surrogateescape")
        name = re.search(r"^Name=(.*)$", text, re.M)
        key = KEY_LINE.search(text)
        found[plain(info.parent.parent.name), plain(info.parent.name)] = {
            "path": info,
            "name": name.group(1) if name else info.parent.name,
            "key": key.group(2).upper() if key else None,
        }
    return found


def write_key(info, key):
    text = info.read_text(errors="surrogateescape")
    new, count = KEY_LINE.subn(lambda m: m.group(1) + key, text, count=1)
    if count != 1:
        raise ValueError(f"no key found in {info}")
    temp = info.with_name("info.whiteout-new")
    with contextlib.suppress(FileNotFoundError):
        temp.unlink()
    with os.fdopen(os.open(temp, os.O_WRONLY | os.O_CREAT | os.O_EXCL, 0o600), "w", errors="surrogateescape") as out:
        out.write(new)
        out.flush()
        os.fsync(out.fileno())
    os.replace(temp, info)


@contextlib.contextmanager
def bluetooth_stopped():
    """The Bluetooth service keeps the keys in memory, so it must not run while they change."""
    running = subprocess.run(["systemctl", "is-active", "--quiet", "bluetooth"]).returncode == 0
    if running:
        subprocess.run(["systemctl", "stop", "bluetooth"], check=True)
    try:
        yield
    finally:
        if running:
            subprocess.run(["systemctl", "start", "bluetooth"], check=False)


# ---- Windows ----
def registry_file(root):
    """<root>/Windows/System32/config/SYSTEM, in whatever upper and lower case"""
    here = Path(root)
    for part in ("windows", "system32", "config", "system"):
        try:
            here = next(p for p in here.iterdir() if p.name.lower() == part)
        except (StopIteration, OSError):
            return None
    return here


@contextlib.contextmanager
def windows(given):
    """Yields (Windows folder, registry file). Mounts the drive read-only when it is not mounted yet."""
    if given:
        file = registry_file(given)
        if not file:
            stop(f"No Windows in {given}. Give the folder that contains the folder Windows.")
        yield Path(given), file
        return

    out = subprocess.run(["lsblk", "-J", "-p", "-o", "PATH,FSTYPE,MOUNTPOINTS"], capture_output=True, text=True)
    parts, locked = [], False

    def walk(items):
        nonlocal locked
        for item in items:
            if item.get("fstype") == "ntfs":
                parts.append(item)
            if item.get("fstype") == "BitLocker" and not item.get("children"):
                locked = True
            walk(item.get("children") or [])

    walk(json.loads(out.stdout or "{}").get("blockdevices", []))
    for part in parts:
        for mount in filter(None, part.get("mountpoints") or []):
            file = registry_file(mount)
            if file:
                yield Path(mount), file
                return
    for part in parts:
        if any(part.get("mountpoints") or []):
            continue
        with tempfile.TemporaryDirectory(prefix="whiteout-windows-") as folder:
            for kind in ([], ["-t", "ntfs3"], ["-t", "ntfs-3g"]):
                done = subprocess.run(["mount", *kind, "-o", "ro,nosuid,nodev,noexec", part["path"], folder],
                                      capture_output=True)
                if done.returncode == 0:
                    break
            else:
                print(f"Could not open {part['path']}, skipped.")
                continue
            try:
                file = registry_file(folder)
                if file:
                    yield Path(folder), file
                    return
            finally:
                subprocess.run(["umount", folder], check=False)
    if locked:
        stop("Your Windows drive is locked with BitLocker. Open it once in your file manager (it asks for the\n"
             "recovery key, see https://aka.ms/myrecoverykey), then run this again.")
    stop("No Windows drive found. Open it in your file manager, then run this again with  --windows /its/folder")


def windows_keys(file):
    """({(adapter, device): key}, {(adapter, device) with only a Bluetooth LE key})"""
    try:
        import hivex
    except ImportError:
        stop("A small library is missing. Install it, then run this again:\n  sudo dnf install python3-hivex")
    hive = hivex.Hivex(str(file))

    def go(node, *names):
        for name in names:
            node = node and hive.node_get_child(node, name)
        return node

    current = 1
    select = go(hive.root(), "Select")
    for value in hive.node_values(select) if select else []:
        if hive.value_key(value).lower() == "current":
            current = hive.value_dword(value)
    top = go(hive.root(), f"ControlSet{current:03d}", "Services", "BTHPORT", "Parameters", "Keys")
    keys, low_energy = {}, set()
    for adapter in hive.node_children(top) if top else []:
        address = hive.node_name(adapter).lower()
        for value in hive.node_values(adapter):
            name, data = hive.value_key(value).lower(), hive.value_value(value)[1]
            if re.fullmatch(r"[0-9a-f]{12}", name) and len(data) == 16:
                keys[address, name] = data.hex().upper()
        for device in hive.node_children(adapter):
            low_energy.add((address, hive.node_name(device).lower()))
    return keys, low_energy - set(keys)


def maybe_old(folder, file):
    """True when Windows may not have written its newest keys to the drive"""
    with open(file, "rb") as hive:
        head = hive.read(12)
    if head[4:8] != head[8:12]:
        return True
    try:
        with open(folder / "hiberfil.sys", "rb") as sleep:
            return sleep.read(4).lower() == b"hibr"
    except OSError:
        return False


# ---- commands ----
def compare(given):
    """Prints the state of every paired device; returns those whose Windows key is another one"""
    linux = linux_devices()
    if not linux:
        stop("No device is paired in Linux yet. Pair yours here first, then in Windows, then run this again.")
    with windows(given) as (folder, file):
        keys, low_energy = windows_keys(file)
        old = maybe_old(folder, file)
    different = []
    for where, device in linux.items():
        if where in keys and device["key"]:
            same = keys[where] == device["key"]
            print(f"  {device['name']}: " + ("same key in both, nothing to do" if same else "DIFFERENT KEYS"))
            if not same:
                different.append((device, keys[where]))
        elif where in keys or where in low_energy:
            print(f"  {device['name']}: uses Bluetooth LE keys, which this script cannot copy")
        else:
            print(f"  {device['name']}: not paired in Windows")
    if old:
        print("\nWindows was not fully shut down, so its newest key may be missing here."
              "\nStart Windows, choose Restart (not Shut down), come back to Linux and run this again.")
    return different


def check(given):
    if compare(given):
        print("\nDifferent keys are why a device has to be paired again. To repair it for good:"
              "\n  1. In Windows: remove the device, pair it again, then choose Restart (not Shut down)."
              "\n  2. In Linux: do not pair it. Run this script again with the word  fix  at the end.")


def fix(given):
    different = compare(given)
    if not different:
        print("\nNothing to copy.")
        return
    print("\nCopy a key only if you paired that device in Windows last, after Linux.")
    chosen = [(d, key) for d, key in different
              if input(f"Copy the Windows key of {d['name']}? [y/N] ").strip().lower() in ("y", "yes")]
    if not chosen:
        print("Nothing changed.")
        return
    saved = json.loads(SAVED.read_text()) if SAVED.exists() else {}
    SAVED.parent.mkdir(mode=0o700, parents=True, exist_ok=True)
    with bluetooth_stopped():
        # read again: the service may have written its files while it stopped
        now = {d["path"]: d["key"] for d in linux_devices().values()}
        saved.update({str(d["path"]): now.get(d["path"]) or d["key"] for d, _ in chosen})
        with os.fdopen(os.open(SAVED, os.O_WRONLY | os.O_CREAT | os.O_TRUNC, 0o600), "w") as out:
            json.dump(saved, out)
        for device, key in chosen:
            write_key(device["path"], key)
    print("Done. Take the device out of its case, or turn it on, and connect it. Do not pair it again."
          "\nIf it does not connect, run this script with  undo  and pair it as before.")


def undo():
    if not SAVED.exists():
        stop("Nothing to undo.")
    saved = json.loads(SAVED.read_text())
    with bluetooth_stopped():
        for path, key in saved.items():
            if Path(path).exists():
                write_key(Path(path), key)
    SAVED.unlink()
    print("The old Linux keys are back.")


def main():
    args, given = sys.argv[1:], None
    if "--windows" in args:
        at = args.index("--windows")
        if at + 1 >= len(args):
            stop("--windows needs a folder.")
        given = args[at + 1]
        del args[at:at + 2]
    command = args[0] if args else "check"
    if command in ("-h", "--help", "help") or command not in ("check", "fix", "undo") or len(args) > 1:
        print(__doc__.strip())
        sys.exit(0 if command in ("-h", "--help", "help") else 2)
    if os.geteuid() != 0:
        stop("Pairing keys are only readable for the administrator. Run it with sudo.")
    if command == "undo":
        undo()
    else:
        {"check": check, "fix": fix}[command](given)


if __name__ == "__main__":
    try:
        main()
    except (KeyboardInterrupt, EOFError):
        sys.exit("\nStopped.")
