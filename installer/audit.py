#!/usr/bin/env python3
"""Audit: does packages/*.list cover every command that Whiteout runs?

Run it from the repository whenever you add a keybind, a script or an autostart line:

    python3 installer/audit.py

It reads the Hyprland Lua config, hypridle.conf, the Quickshell QML and the Python scripts in bin/, collects the external
commands they run, and checks that each one is either
  - declared in packages/*.list (second column onwards), or
  - part of the base system (BASE below), or
  - a command that is only used if present (OPTIONAL_PROBES below).
Anything else is reported, and the exit status is 1. Fix it by adding the package to a list.
This is a heuristic: it reads strings, it does not run anything.
"""
import ast
import re
import shlex
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent

# Always present on a Fedora desktop install (coreutils, util-linux, procps-ng, systemd, glib2, bash).
BASE = {
    "sudo",
    "sh", "bash", "sleep", "date", "cat", "touch", "cp", "mv", "rm", "mkdir", "rmdir", "ln", "chmod", "sed", "awk",
    "grep", "sort", "find", "tac", "tr", "cut", "head", "tail", "tee", "xargs", "dirname", "basename",
    "mktemp", "install", "timeout", "printf", "echo", "test", "true", "false",
    "systemctl", "loginctl", "busctl", "pgrep", "pkill", "pidof", "gsettings", "systemd-inhibit",
}
# Only used when installed (behind `command -v` or shutil.which), so a list entry is not required.
OPTIONAL_PROBES = {
    "hyprshutdown": "Super+M uses it if present, else exits Hyprland directly",
    "kdialog": "the wallpaper picker uses it when zenity is missing",
    "powerprofilesctl": "whiteout-ice asks the power mode over D-Bus first and this second; without it the glass stays on",
    "brave-browser": "Super+B opens it; it is not in the Fedora repos, so set `browser` in programs.lua to the one you use",
}
# Scripts that only look for commands (they check for them, they do not depend on them).
SKIP_SCRIPTS = {"whiteout-doctor"}
SHELL_KEYWORDS_SKIP = {"for", "while", "until", "if", "case", "in", "elif", "done", "fi", "esac", "[", "[[", "}"}
SHELL_PREFIXES = {"do", "then", "else", "exec", "time", "nohup", "!", "{"}
SEPARATORS = ("&&", "||", ";", "|", "\n")


def declared_commands() -> dict:
    """command -> 'packages/<list> (package)' from packages/*.list"""
    found = {}
    for path in sorted((ROOT / "packages").glob("*.list")):
        for line in path.read_text().splitlines():
            words = line.split()
            if words and not words[0].startswith("#"):
                for command in words[1:]:
                    found[command] = f"{path.name} ({words[0]})"
    return found


def split_shell(text: str) -> list:
    """Split a shell snippet on && || ; | and newlines that are not inside quotes."""
    parts, buf, quote, i = [], [], "", 0
    while i < len(text):
        ch = text[i]
        if quote:
            buf.append(ch)
            if ch == quote:
                quote = ""
        elif ch in "'\"":
            quote = ch
            buf.append(ch)
        else:
            sep = next((s for s in SEPARATORS if text.startswith(s, i)), None)
            if sep:
                parts.append("".join(buf))
                buf = []
                i += len(sep)
                continue
            buf.append(ch)
        i += 1
    parts.append("".join(buf))
    return [p.strip() for p in parts if p.strip()]


def shell_commands(snippet: str) -> list:
    """Command names a shell snippet runs: [(name, is_probe)]."""
    found = []
    for part in split_shell(snippet):
        try:
            words = shlex.split(part)
        except ValueError:
            words = part.split()
        while words:
            first = words[0]
            if re.fullmatch(r"[A-Za-z_][A-Za-z0-9_]*=.*", first) or first in SHELL_PREFIXES:
                words = words[1:]
                continue
            break
        if not words or words[0] in SHELL_KEYWORDS_SKIP:
            continue
        name = words[0]
        if name == "command" and len(words) >= 3 and words[1] == "-v":
            found.append((words[2], True))
            continue
        if name.startswith("$HOME/.local/bin/"):
            found.append((name.rsplit("/", 1)[1], False))
        elif not name.startswith(("$", "/", "~", ".", "-", ">", "<")):
            found.append((name, False))
    return found


def lua_sources() -> list:
    """[(command snippet, where)] from the Lua config."""
    out = []
    programs = {}
    prog_file = ROOT / "config/hypr/modules/programs.lua"
    if prog_file.is_file():
        for key, value in re.findall(r'(\w+)\s*=\s*"([^"]*)"', prog_file.read_text()):
            if key != "mainMod":
                programs[key] = value
                out.append((value, f"{prog_file.relative_to(ROOT)} ({key})"))
    for path in sorted((ROOT / "config").rglob("*.lua")):
        text = re.sub(r"(?m)^\s*--.*$", "", path.read_text())      # examples that are switched off do not count
        for snippet in re.findall(r'exec_cmd\(\s*"((?:[^"\\]|\\.)*)"', text):
            out.append((snippet.replace('\\"', '"'), str(path.relative_to(ROOT))))
    return out


def conf_sources() -> list:
    out = []
    for path in sorted((ROOT / "config").rglob("*.conf")):
        for line in path.read_text().splitlines():
            m = re.match(r"\s*(lock_cmd|before_sleep_cmd|after_sleep_cmd|on-timeout|on-resume)\s*=\s*(.*)", line)
            if m:
                out.append((re.sub(r"\s+#.*$", "", m.group(2)), str(path.relative_to(ROOT))))
    return out


def qml_sources() -> list:
    """[(command snippet, where)] from execDetached([...]) and `command: [...]` in the Quickshell QML."""
    out = []
    string = r'"((?:[^"\\]|\\.)*)"'
    lists = re.compile(r"(?:execDetached\(\s*|command:\s*)\[((?:\s*" + string + r"\s*,?)+)\s*\]")
    for path in sorted((ROOT / "config" / "quickshell").rglob("*.qml")):
        where = str(path.relative_to(ROOT))
        for m in lists.finditer(path.read_text()):
            words = [w.replace('\\"', '"') for w in re.findall(string, m.group(1))]
            if len(words) >= 3 and words[0] in ("sh", "bash") and words[1] == "-c":
                out.append((words[2], where))
            elif words:
                out.append((words[0], where))
    return out


def first_string(node):
    """First element of a list expression such as ["grim"] + [...], else None."""
    while isinstance(node, ast.BinOp):
        node = node.left
    if isinstance(node, (ast.List, ast.Tuple)) and node.elts:
        head = node.elts[0]
        if isinstance(head, ast.Constant) and isinstance(head.value, str):
            return head.value
    return None


def python_sources() -> list:
    """[(command name, where)] from subprocess calls and shutil.which in bin/*."""
    out = []
    for path in sorted((ROOT / "bin").glob("whiteout-*")):
        if path.name in SKIP_SCRIPTS or not path.read_text().startswith("#!/usr/bin/env python"):
            continue
        tree = ast.parse(path.read_text())
        assigned = {}  # variable name -> first command words assigned to it
        for node in ast.walk(tree):
            if isinstance(node, ast.Assign) and len(node.targets) == 1 and isinstance(node.targets[0], ast.Name):
                head = first_string(node.value)
                if head:
                    assigned.setdefault(node.targets[0].id, []).append(head)
        rel = str(path.relative_to(ROOT))
        for node in ast.walk(tree):
            if not isinstance(node, ast.Call):
                continue
            func = node.func
            name = func.attr if isinstance(func, ast.Attribute) else getattr(func, "id", "")
            if name in {"run", "Popen", "call", "check_call", "check_output", "run_quiet"} and node.args:
                arg = node.args[0]
                head = first_string(arg)
                if head:
                    out.append((head, rel))
                elif isinstance(arg, ast.Name):
                    out.extend((h, rel) for h in assigned.get(arg.id, []))
            elif name in {"which", "need"}:
                for arg in node.args:
                    if isinstance(arg, ast.Constant) and isinstance(arg.value, str):
                        out.append((arg.value, rel))
    return out


def main() -> int:
    declared = declared_commands()
    internal = {p.name for p in (ROOT / "bin").glob("whiteout-*")}
    used = {}  # command -> set of places
    probes = set()
    for snippet, where in lua_sources() + conf_sources() + qml_sources():
        for command, is_probe in shell_commands(snippet):
            used.setdefault(command, set()).add(where)
            if is_probe:
                probes.add(command)
    for command, where in python_sources():
        used.setdefault(command, set()).add(where)

    unaccounted = {}
    print(f"{len(used)} commands are used by the config and scripts:\n")
    for command in sorted(used):
        if command in internal:
            status = "whiteout (bin/)"
        elif command in declared:
            status = f"packages/{declared[command]}"
        elif command in BASE:
            status = "base system"
        elif command in OPTIONAL_PROBES:
            status = f"optional: {OPTIONAL_PROBES[command]}"
        else:
            status = None
        if status is None:
            unaccounted[command] = used[command]
            print(f"  MISSING  {command}")
        else:
            print(f"  ok       {command:<34} {status}")

    if unaccounted:
        print("\nNot covered by any package list:")
        for command, places in sorted(unaccounted.items()):
            print(f"  {command}  <-  {', '.join(sorted(places))}")
        print("\nAdd each one to packages/fedora.list, copr.list or optional.list "
              "(<package> <command>), or to BASE / OPTIONAL_PROBES in installer/audit.py.")
        return 1
    print("\nEvery command is accounted for.")
    return 0


if __name__ == "__main__":
    sys.exit(main())
