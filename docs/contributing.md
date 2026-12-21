<a id="top"></a>
<img alt="" src="images/strip-light.svg#gh-light-mode-only" width="100%">
<img alt="" src="images/strip-dark.svg#gh-dark-mode-only" width="100%">

<p align="center"><sub><b>WHITEOUT</b> &nbsp;/&nbsp; docs</sub></p>
<p align="center"><sub><a href="README.md">Docs</a> · <a href="installation.md">Install</a> · <a href="keybinds.md">Keys</a> · <a href="theming.md">Theming</a> · <a href="wallpapers.md">Wallpapers</a> · <a href="screenshots.md">Screenshots</a> · <a href="desktop.md">Desktop</a> · <a href="troubleshooting.md">Help</a> · <a href="contributing.md">Contribute</a></sub></p>

# Contribute

*Repository layout, testing, commit style, and what comes next.*

## Layout

```
whiteout/
├── bin/            whiteout-theme, whiteout-wallpaper, whiteout-screenshot, whiteout-clipboard
├── themes/
│   ├── white.json  palette for white mode
│   ├── black.json  palette for black mode
│   ├── targets.json  where each template is written
│   └── templates/  *.tpl files rendered with the palette
├── config/
│   ├── hypr/       hyprland.lua, modules/, hypridle.conf, hyprpaper.conf
│   └── systemd/user/  whiteout-session.target
├── wallpapers/     default wallpapers
└── docs/           these pages
```

The four commands in `bin/` are plain Python 3 scripts that use only the standard library.

## The Lua config in two minutes

Hyprland 0.57 is configured in Lua. If you know the old `.conf` format, the ideas map directly:

| Idea | In `.conf` | In Lua |
| --- | --- | --- |
| Comment | `# text` | `-- text` |
| A setting | `border_size = 1` | `hl.config({ general = { border_size = 1 } })` |
| A keybind | `bind = SUPER, Q, exec, kitty` | `hl.bind("SUPER + Q", hl.dsp.exec_cmd("kitty"))` |
| Run at start | `exec-once = mako` | `hl.on("hyprland.start", function() hl.exec_cmd("mako") end)` |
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
python3 -c "import ast,sys; [ast.parse(open(f).read()) for f in sys.argv[1:]]" bin/whiteout-*
```

Then try it by hand: switch both modes twice, pick a wallpaper, lock and unlock, take each kind of screenshot. If you changed a Lua file, `hyprctl reload` shows any error as a bar at the top of the screen.

> [!TIP]
> Test installer or system changes in a Fedora virtual machine, not on the computer you use every day.

## Commit style

Short, lowercase, one change per commit, starting with a verb prefix:

| Prefix | Use for | Example |
| --- | --- | --- |
| `add:` | New feature or file | `add: wallpaper picker with per-mode wallpapers` |
| `update:` | Change to something that exists | `update: thinner borders and smaller gaps` |
| `fix:` | Bug fix | `fix: start session target so portals work` |
| `docs:` | Documentation only | `docs: add troubleshooting page` |

## Writing docs

Every page has the same shape: a one-line summary in italics, short sections, tables for reference, callouts for notes, tips and warnings, and commands in code blocks. Keep pages about what works today; mark anything unfinished as *planned*. Put images in `docs/images/`.

## Keep it original

Names, wallpapers and artwork in Whiteout are original. Do not add logos, characters or artwork from other brands or franchises.

## Pull request checklist

- [ ] `whiteout-theme check` passes
- [ ] Works in both white and black mode
- [ ] No hard-coded home folder (use `$HOME`)
- [ ] Docs updated if behavior or a key changed
- [ ] Commit messages follow the style above

## Roadmap

**Next**
- [ ] Quickshell shell: bar, launcher, volume and brightness popups, control center, notification center
- [ ] GTK, Qt, icon, cursor and font theming
- [ ] Real wallpapers, screenshots, and a license

**Installer** (`install.sh`)
- [ ] Safe to run twice (idempotent)
- [ ] `--dry-run`, `--yes`, `--minimal`, `--config-only`, `--no-packages`, `--uninstall`
- [ ] Timestamped backups with a manifest, so an uninstall can restore them
- [ ] Preflight checks: not root, supported Fedora, COPR build exists before enabling it
- [ ] `whiteout-doctor` to check an existing install
- [ ] CI: shellcheck, qmllint, a container dry run

---

<p align="center"><sub>← <a href="troubleshooting.md">Help</a> &nbsp;·&nbsp; <a href="#top">Back to top</a></sub></p>