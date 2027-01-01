<a id="top"></a>
<img alt="" src="images/strip-light.svg#gh-light-mode-only" width="100%">
<img alt="" src="images/strip-dark.svg#gh-dark-mode-only" width="100%">

<p align="center"><sub><b>WHITEOUT</b> &nbsp;/&nbsp; docs</sub></p>
<p align="center"><sub><a href="README.md">Docs</a> · <a href="installation.md">Install</a> · <a href="keybinds.md">Keys</a> · <a href="bar.md">Bar</a> · <a href="terminal.md">Terminal</a> · <a href="your-settings.md">Your settings</a> · <a href="theming.md">Theming</a> · <a href="wallpapers.md">Wallpapers</a> · <a href="screenshots.md">Screenshots</a> · <a href="lock-screen.md">Lock screen</a> · <a href="battery.md">Battery</a> · <a href="desktop.md">Desktop</a> · <a href="troubleshooting.md">Help</a> · <a href="contributing.md">Contribute</a></sub></p>

# Contribute

*Repository layout, testing, commit style, and what comes next.*

## Layout

```
whiteout/
├── install.sh          entry point of the installer
├── lib/                installer helpers (messages, dnf, files that back up and record changes)
├── installer/          vars.sh, steps/ (one file per step), uninstall.sh, audit.py
├── packages/           copr.list, fedora.list, optional.list
├── bin/                whiteout-theme, -wallpaper, -screenshot, -clipboard, -doctor, -cpu-temp, -terminal, -ice, -osd, -launcher, -apps, -lock, -power, -battery, -sleep
├── themes/
│   ├── white.json      palette for white mode
│   ├── black.json      palette for black mode
│   ├── targets.json    where each template is written
│   └── templates/      *.tpl files rendered with the palette
├── config/
│   ├── hypr/           hyprland.lua, modules/, hypridle.conf, hyprpaper.conf
│   ├── hypr-user/      examples for the user's own settings (installed once, never updated)
│   ├── kitty/          whiteout.conf (font, cursor, keys; not tied to the mode)
│   ├── quickshell/whiteout/   the bar and notification popups (QML)
│   └── systemd/user/   whiteout-session.target
├── shell/              prompt.bash, the kitty prompt
├── assets/fonts/       fonts we ship, with their licenses
├── assets/glass/       the glass: a shader that whiteout-ice loads into Hyprland
├── wallpapers/         default wallpapers and their credits
├── extras/battery/     check.sh, measures the power use (run by hand, not installed)
├── docs/               these pages
└── .github/            the sponsor button, and the forms for Discussions
```

The commands in `bin/` are plain Python 3 or shell scripts and use only what Fedora ships. The installer is documented in `installer/README.md`.

## The Lua config in two minutes

Hyprland 0.57 is configured in Lua. If you know the old `.conf` format, the ideas map directly:

| Idea | In `.conf` | In Lua |
| --- | --- | --- |
| Comment | `# text` | `-- text` |
| A setting | `border_size = 1` | `hl.config({ general = { border_size = 1 } })` |
| A keybind | `bind = SUPER, Q, exec, kitty` | `hl.bind("SUPER + Q", hl.dsp.exec_cmd("kitty"))` |
| Run at start | `exec-once = hypridle` | `hl.on("hyprland.start", function() hl.exec_cmd("hypridle") end)` |
| A variable | `$term = kitty` | `local term = "kitty"` |
| Join text | n/a | `"a" .. "b"` |
| Split a config | `source = file` | `require("modules/file")` |

Lua also has loops, which is how `binds.lua` creates ten workspace shortcuts in five lines:

```lua
for i = 1, 10 do
    local key = i % 10
    hl.bind(mainMod .. " + " .. key, hl.dsp.focus({ workspace = i }))
end
```

`hyprland.lua` only loads the modules in `modules/`, in order. Add a feature by adding a module and one `require` line.

## Test before you send

```bash
whiteout-theme check                  # palettes and templates
whiteout-wallpaper check              # wallpaper folder and tools
python3 -I installer/audit.py         # every command the repo runs is in packages/*.list
shellcheck -x install.sh lib/*.sh installer/*.sh installer/steps/*.sh extras/battery/check.sh
shellcheck -s bash -e SC2154 shell/prompt.bash
bash install.sh --dry-run             # see what the installer would do
whiteout-doctor                       # check an existing install
```

Then try it by hand: switch both modes twice, pick a wallpaper, lock and unlock, take each kind of screenshot, send a test notification, open every dropdown in the bar, press the volume keys, and open a few terminals in both modes. If you changed a Lua file, `hyprctl reload` shows any error as a bar at the top of the screen. If you changed the bar, start it in a terminal with `quickshell -c whiteout` and read the log: any `TypeError` or `ReferenceError` is a bug.

> [!TIP]
> Test installer or system changes in a Fedora virtual machine, not on the computer you use every day.

### Quickshell rules we learned the hard way

- Singletons (`pragma Singleton`) expose properties only. Do not call functions on a singleton from another file; they failed at runtime.
- Draw icons by name through `Icon.qml`.
- Never name a function for `quickshell ipc call` after one of its own commands (`show`, `call`, `wait`, `listen`, `prop`). Our volume popup did, and `ipc call osd show ...` was refused without a word.
- **People have different Quickshell builds.** Check with `rpm -q quickshell`, and read the source of that build, not only the newest docs. Builds from before April 2026 have no wired network devices, no `connectWithPsk`, and other names for some enums (so use the number, for example `2` for connected). If something is missing in an older build, ask the system instead, as `NetworkButton.qml` does with `nmcli`.
- **Nothing may move on a quiet desktop.** Every change of color or size redraws the bar and the glass behind it. A fade that followed each CPU reading once cost 2.4 W, a third of an idle laptop's power. Round values before you animate them, and compare `bash extras/battery/check.sh` before and after.
- Test with the real `quickshell -c whiteout` log. A fake test setup passes things the real one rejects.

## Commit style

Short, lowercase, one change per commit, starting with a verb prefix:

| Prefix | Use for | Example |
| --- | --- | --- |
| `add:` | New feature or file | `add: wallpaper picker with per-mode wallpapers` |
| `update:` | Change to something that exists | `update: thinner borders and smaller gaps` |
| `fix:` | Bug fix | `fix: start session target so portals work` |
| `docs:` | Documentation only | `docs: add troubleshooting page` |

## Writing docs

Every page has the same shape: a one-line summary in italics, short sections, tables for reference, callouts for notes, tips and warnings, and commands in code blocks. Keep pages about what works today; mark anything unfinished as *planned*. Put images in `docs/images/` ([how](screenshots.md#pictures-for-these-pages)).

## Keep it original

Names and artwork in Whiteout are original. The default wallpapers are free photos, listed in [`wallpapers/CREDITS.md`](../wallpapers/CREDITS.md); a new one needs a license that allows sharing, and a line there. Do not add logos, characters or artwork from other brands or franchises.

## Pull request checklist

- [ ] `whiteout-theme check` and `python3 -I installer/audit.py` pass
- [ ] `quickshell -c whiteout` prints no `TypeError` or `ReferenceError`
- [ ] A new program is added to `packages/*.list`
- [ ] Works in both white and black mode
- [ ] No hard-coded home folder (use `$HOME`)
- [ ] Docs updated if behavior or a key changed
- [ ] Commit messages follow the style above

## Roadmap

**Done**
- [x] Theme engine, Hyprland config in modules, wallpaper picker, screenshots, clipboard, lock screen and idle
- [x] Installer with dry-run, backups, an install record, `--uninstall`, and `whiteout-doctor`
- [x] Bar: apps menu, workspaces, clock, tray, processor chip, Wi-Fi, Bluetooth, sound, battery with brightness, theme toggle, notification center
- [x] Glass for the bar, kitty and chosen apps; one window alone has no gaps or border
- [x] Bar: clock calendar with events, Bluetooth pairing, volume and brightness popup, launcher styling
- [x] Terminal: contrast-fitted colors, prompt, a fine crack of its own in every window
- [x] Screenshots that freeze the screen first
- [x] Liquid glass from our own shader, with a plain blur in battery saver; bar colors that match the ice in both modes
- [x] GTK, Qt, KDE, icon and cursor theming, only inside Hyprland
- [x] Lock screen with frost that grows until the screen turns off
- [x] Full-screen glass power menu, and the rockhopper logo
- [x] Song widget in the bar
- [x] No redrawing while idle, optional battery savings and CPU limits, a power check
- [x] MIT license, and free photos as default wallpapers
- [x] Files for your own Hyprland settings that updates never touch
- [x] Sleep on battery with a record of each sleep, and a Keep awake switch
- [x] Real screenshots on every page

**Next**
- [ ] Clean install test in a Fedora virtual machine
- [ ] CI: shellcheck, qmllint, a container dry run

---

<p align="center"><sub>← <a href="troubleshooting.md">Help</a> &nbsp;·&nbsp; <a href="#top">Back to top</a></sub></p>