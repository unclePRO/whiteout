# Installer

`install.sh` sets up Whiteout on Fedora 44 or 45. It is safe to run again. Before it replaces one of your files it saves a copy, and `--uninstall` puts everything back.

```bash
bash install.sh --dry-run     # see what would happen, change nothing
bash install.sh               # install (asks before using sudo)
bash install.sh --uninstall   # undo
whiteout-doctor               # check that everything is in place
```

Run it with `bash`: the executable bit does not survive on a partition shared with Windows.

## Steps

They run in this order. Skip or pick them with `--skip` and `--only`.

| Step | What it does |
| --- | --- |
| `preflight` | checks Fedora version, Python, the COPR, and what is missing |
| `packages` | enables the COPR and installs from `packages/*.list` (asks first) |
| `commands` | copies the scripts, themes, ice pictures and `shell/` to `~/.local/share/whiteout` and puts a launcher for each in `~/.local/bin` |
| `wallpapers` | creates `~/Pictures/Wallpapers` and `~/Pictures/Screenshots`, adds the defaults if you have no images |
| `fonts` | installs the fonts in `assets/fonts` for you (`~/.local/share/fonts/whiteout`) |
| `config` | copies `config/hypr` to `~/.config/hypr` and `config/quickshell` to `~/.config/quickshell`, and adds the autostart entry that puts your app settings back on other desktops |
| `session` | installs the systemd user target that the portals need |
| `terminal` | makes kitty read the Whiteout settings and theme colors, and adds one prompt line to `~/.bashrc` (`WHITEOUT_NO_PROMPT=1` skips it; `--uninstall` removes it) |
| `theme` | renders the palette for the first time |
| `settings` | sets the cursor size for GTK apps |
| `browsers` | keeps Chromium browsers logged in when you come from KDE |
| `finish` | runs `whiteout-doctor` and shows what to do next |

## Layout

| Path | What it is |
| --- | --- |
| `install.sh` | entry point: options, then the steps in order |
| `lib/` | helpers: messages, dnf and COPR, and the file helpers that back up and record every change |
| `installer/vars.sh` | paths, supported Fedora versions, the order of the steps |
| `installer/steps/` | one file per step; each defines `<name>_run` |
| `installer/uninstall.sh` | what `--uninstall` does |
| `installer/audit.py` | checks that `packages/*.list` covers every command the repo runs |
| `packages/*.list` | what gets installed; `whiteout-doctor` reads the same lists |
| `assets/fonts` | fonts we ship, with their licenses |
| `extras/` | scripts to run by hand; the installer does not touch them |
| `shell/` | the kitty prompt, loaded by the line the `terminal` step adds to `~/.bashrc` |

## When we add something

| You added | Do this |
| --- | --- |
| a program that the config or a script runs | add `package command` to a list in `packages/`, then run `python3 installer/audit.py` |
| a file under `config/hypr` or `config/quickshell` | nothing, the whole folder is copied |
| an example for the user's own settings | a file in `config/hypr-user`. `install_once` creates it in `~/.config/hypr/user` and never replaces it, so people who have it do not get later examples |
| a font | put it in `assets/fonts` with its license; nothing else |
| a script in `bin/` | nothing, it gets a launcher automatically |
| a file that `whiteout-theme` renders | a template in `themes/templates/` and a line in `themes/targets.json` |
| something that must go in a new place | a new step in `installer/steps/<name>.sh` with `STEP_DESC[<name>]` and `<name>_run`, then add the name to `STEPS` in `installer/vars.sh` |

Lists: `copr.list` and `fedora.list` are required, `optional.list` is skipped by `--minimal`. One package per line, the commands it provides after it. No comments at the end of a line.

Rules for steps:

- Touch files in the home folder only through `lib/files.sh` (`install_file`, `install_tree`, `install_once`, `ensure_line`, `claim_generated`, `gset`). They back up, record, and respect `--dry-run`.
- Run anything else through `run`, so a dry run prints it instead of doing it.
- Scripts run with `set -e`: never write `((x++))`, and never end a function with `[[ ... ]] && command`.
- Run `shellcheck -x install.sh lib/*.sh installer/*.sh installer/steps/*.sh` before committing.

## The install record

Every change goes in `~/.local/state/whiteout/manifest`. Your originals are in `~/.local/state/whiteout/backups/<time>/`, and a file you edited after an install is saved under `edited/` before an update replaces it. `--uninstall` reads the record from the end: it removes what was created (unless you changed it), restores your originals, removes lines it added, and puts desktop settings back. It also clears what the commands noted in `~/.local/state/whiteout`, such as `whiteout-battery on`. It never removes packages; it prints the `dnf remove` command instead.

## Not covered yet

- A test on a clean Fedora virtual machine
- A choice of default file manager (Super+E opens Dolphin for now)
- Real screenshots
