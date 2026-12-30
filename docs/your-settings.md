<a id="top"></a>
<img alt="" src="images/strip-light.svg#gh-light-mode-only" width="100%">
<img alt="" src="images/strip-dark.svg#gh-dark-mode-only" width="100%">

<p align="center"><sub><b>WHITEOUT</b> &nbsp;/&nbsp; docs</sub></p>
<p align="center"><sub><a href="README.md">Docs</a> · <a href="installation.md">Install</a> · <a href="keybinds.md">Keys</a> · <a href="bar.md">Bar</a> · <a href="terminal.md">Terminal</a> · <a href="your-settings.md">Your settings</a> · <a href="theming.md">Theming</a> · <a href="wallpapers.md">Wallpapers</a> · <a href="screenshots.md">Screenshots</a> · <a href="lock-screen.md">Lock screen</a> · <a href="battery.md">Battery</a> · <a href="desktop.md">Desktop</a> · <a href="troubleshooting.md">Help</a> · <a href="contributing.md">Contribute</a></sub></p>

# Your settings

*Change Hyprland to your taste, in files that updates never touch.*

An update replaces everything in `~/.config/hypr/`, except one folder: **`~/.config/hypr/user/`**. The installer creates three files there once, full of examples that are switched off, and never changes them again.

| File | For | Apply with |
| --- | --- | --- |
| `programs.lua` | Your browser, file manager and terminal | `hyprctl reload` |
| `settings.lua` | Keyboard, touchpad, gaps, monitors, shortcuts, autostart | `hyprctl reload` |
| `idle.conf` | When the screen dims, locks and turns off, and when the computer sleeps | `pkill hypridle; sleep 1; setsid -f hypridle` |

To use an example, remove the `--` in front of it (`#` in `idle.conf`).

## Another browser

In `programs.lua`:

```lua
return {
    browser = "firefox",      -- Super+B
}
```

## Shortcuts

In `settings.lua`, which is loaded last:

```lua
-- a new one
hl.bind("SUPER + SHIFT + D", hl.dsp.exec_cmd("discord"))

-- change one of ours: unbind it first, or both actions run
hl.unbind("SUPER + M")
hl.bind("SUPER + M", hl.dsp.exec_cmd("$HOME/.local/bin/whiteout-power"))
```

## Other things people change

```lua
-- keyboard and touchpad
hl.config({ input = { kb_layout = "us,in", touchpad = { natural_scroll = true } } })

-- gaps, borders and corners
hl.config({ general = { gaps_in = 4, gaps_out = 10, border_size = 2 }, decoration = { rounding = 14 } })

-- one screen exactly (names and modes: hyprctl monitors)
hl.monitor({ output = "eDP-1", mode = "1920x1200@144", position = "0x0", scale = 1.25 })

-- glass for one more app (its class: hyprctl clients | grep class)
hl.window_rule({ match = { class = "^org.gnome.Nautilus$" }, opacity = "0.88 override 0.88 override" })
```

A screen you set here keeps that refresh rate, also with [`whiteout-battery on`](battery.md#another-refresh-rate).

## Idle times

In `idle.conf`, in seconds without touching anything. Keep them in this order. The [lock screen's frost](lock-screen.md#the-frost) is finished when the screen turns off.

```
$dim_after = 150
$lock_after = 300
$screen_off_after = 420
$sleep_after = 600         # on battery only; 0 = never
```

## Good to know

- **A mistake breaks only that file.** Hyprland shows the line at the top of the screen, and the rest of the config still loads. In `settings.lua`, nothing after the mistake is used.
- **You changed a file in `modules/` before?** The installer saves your version in `~/.local/state/whiteout/backups/` when it replaces it. Copy your lines from there into `settings.lua`.
- **`--uninstall` keeps these files** if you changed them.
- **Colors, the bar and the terminal** are not in here. See [Theming](theming.md), [Bar](bar.md#settings) and [Terminal](terminal.md). For kitty, your own `~/.config/kitty/kitty.conf` stays yours.

---

<p align="center"><sub>← <a href="terminal.md">Terminal</a> &nbsp;·&nbsp; <a href="#top">Back to top</a> &nbsp;·&nbsp; <a href="theming.md">Theming</a> →</sub></p>
