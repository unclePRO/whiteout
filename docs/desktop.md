<a id="top"></a>
<img alt="" src="images/strip-light.svg#gh-light-mode-only" width="100%">
<img alt="" src="images/strip-dark.svg#gh-dark-mode-only" width="100%">

<p align="center"><sub><b>WHITEOUT</b> &nbsp;/&nbsp; docs</sub></p>
<p align="center"><sub><a href="README.md">Docs</a> · <a href="installation.md">Install</a> · <a href="keybinds.md">Keys</a> · <a href="bar.md">Bar</a> · <a href="terminal.md">Terminal</a> · <a href="theming.md">Theming</a> · <a href="wallpapers.md">Wallpapers</a> · <a href="screenshots.md">Screenshots</a> · <a href="desktop.md">Desktop</a> · <a href="troubleshooting.md">Help</a> · <a href="contributing.md">Contribute</a></sub></p>

# Desktop

*Lock screen, idle, notifications, clipboard, glass, monitors, cursor, and the look.*

Most of these live in `config/hypr/` in the repository. After editing, run `bash install.sh --only config` to copy the files, then `hyprctl reload`.

## Lock screen

`Super` + `L` locks the screen with **hyprlock**: a blurred copy of what you were looking at, a clock, your username and a password box, in the colors of the current mode. The layout is `themes/templates/hyprlock-config.tpl`; it is generated into `~/.config/hypr/hyprlock.conf`.

> [!WARNING]
> If you are ever stuck on the lock screen, switch to a text console with `Ctrl` + `Alt` + `F3` (the desktop is on one of `F1` to `F4`), log in, and run `pkill -USR1 hyprlock`. Then switch back to the desktop.

## Idle

**hypridle** watches for inactivity. Settings are in `config/hypr/hypridle.conf`.

| After | What happens |
| --- | --- |
| 2.5 minutes | The screen dims to 10% (restored when you move) |
| 5 minutes | The screen locks |
| 5.5 minutes | The screen turns off (wakes when you move) |

Change the numbers in the `timeout = ...` lines (seconds). To apply without logging out:

```bash
pkill hypridle; setsid -f hypridle
```

The screen also locks before the computer suspends.

> [!NOTE]
> Automatic suspend is **off on purpose**. On some laptops, suspend can drop wifi and Bluetooth until reboot. To turn it on, add a block like this to `hypridle.conf`:
> ```
> listener {
>     timeout = 1800
>     on-timeout = systemctl suspend
> }
> ```

## Notifications

The [bar](bar.md#notifications) shows notifications. Popups appear in the top-right corner and hide after about 6 seconds; urgent ones have a red border and stay until you close them. The bell on the bar keeps the history and has do-not-disturb. Colors follow the current mode.

```bash
notify-send "Hello" "A test notification"
notify-send -u critical "Urgent" "Stays until dismissed"
```

Only one program can show notifications at a time. If another one (mako, dunst, the KDE notification service) is running, the bar's popups will not appear. See [Help](troubleshooting.md#notifications-do-not-appear).

## Launcher

`Super` + `R` opens the app launcher, **fuzzel**, through `whiteout-launcher`: a rounded, slightly see-through list in the colors of the current mode, with the accent on the selected row. Type to search, `Enter` to open, `Esc` or `Super` + `R` again to close. The clipboard picker uses the same look. The style comes from the generated `~/.local/state/whiteout/fuzzel.ini`, so your own `~/.config/fuzzel/fuzzel.ini` is not used by Whiteout and not touched. To change the look, edit `themes/templates/fuzzel.ini.tpl`.

## Clipboard history

Press `Super` + `Shift` + `V` to see what you copied before, pick one, and it goes back on the clipboard. Text and images are both kept. The history is collected in the background from login.

```bash
cliphist wipe             # clear the whole history
```

> [!WARNING]
> The history stores **everything** you copy, including passwords. Clear it with `cliphist wipe` after copying something sensitive.

## Polkit agent and portals

Two small services run in the background so ordinary apps work:

- **hyprpolkitagent** shows the password box when an app needs administrator rights.
- **xdg-desktop-portal** (with the Hyprland and GTK backends) provides file pickers and screen sharing.

Portals need systemd's `graphical-session.target`, which Hyprland does not start by itself. Whiteout starts it through `whiteout-session.target` at login. See [Help](troubleshooting.md#file-pickers-or-screen-sharing-do-not-work) if the pickers do not appear.

## Glass

The frosted look comes from Hyprland blurring whatever is behind a see-through window.

| What | How it is made see-through | Where to change it |
| --- | --- | --- |
| The bar | Drawn translucent in white mode, solid in black mode | `shell.barOpacity` in the palettes |
| Notification popups | Translucent cards | `rules.lua` (layer rule) |
| kitty | Terminal opacity, plus a cracked-ice picture (see [Terminal](terminal.md)) | `glass.terminalOpacity` in the palettes (0.55 white, 0.62 black) |
| Launcher | A translucent fuzzel window | `glass.launcherAlpha` in the palettes |
| Other apps | A window rule per app | The `glass_apps` list in `config/hypr/modules/rules.lua` |

To make another app glassy, add its class to `glass_apps`. Find the class while the app is open:

```bash
hyprctl clients | grep class
```

```lua
local glass_apps = {
    ["org.kde.dolphin"] = 0.88,   -- 88% opaque, the rest shows blurred glass
    ["pavucontrol"]     = 0.88,
}
```

> [!WARNING]
> Do not add browsers or video players. Their pages would turn see-through too.

The blur itself (`size`, `passes`, `noise`, `contrast`) is in `config/hypr/modules/look.lua`. More passes and a larger size look softer but cost more graphics power. Hyprland 0.57 also has other blur looks; the `variant` line in `look.lua` lists them.

## Monitors

Display settings are in `config/hypr/modules/monitors.lua`. Whiteout uses the highest refresh rate your screen offers (`highrr`) at scale 1.25. List your screens and modes:

```bash
hyprctl monitors
```

To set one screen exactly:

```lua
hl.monitor({ output = "eDP-1", mode = "1920x1200@144", position = "0x0", scale = 1.25 })
```

## Cursor

The size is set in `config/hypr/modules/env.lua` (`XCURSOR_SIZE` and `HYPRCURSOR_SIZE`, both 20). It applies at the next login. To change it now:

```bash
THEME=$(gsettings get org.gnome.desktop.interface cursor-theme | tr -d "'")
hyprctl setcursor "$THEME" 20
gsettings set org.gnome.desktop.interface cursor-size 20
```

Apps that are already open keep the old size until restarted.

## Look and feel

`config/hypr/modules/look.lua` holds the numbers that give Whiteout its thin, flat look:

| Setting | Value | Meaning |
| --- | --- | --- |
| `border_size` | 1 | Window border thickness in pixels |
| `gaps_in` | 2 | Space between windows |
| `gaps_out` | 6 | Space between windows and the screen edge |
| `rounding` | 4 | Corner radius |
| `shadow` | range 8 | Soft shadow behind windows |

For a bolder look, raise `border_size` to 2 and `rounding` to 10. The border colors come from the theme, so they follow the mode.

**One window alone.** When a workspace has a single tiled window, it fills the screen with no gaps, border or rounded corners. As soon as a second window opens, they come back. Floating windows are not affected. The rules are in `rules.lua`.

**Animations.** `config/hypr/modules/animations.lua` has one number at the top, `SPEED`, that scales every animation. `1.0` is the default; `0.5` is twice as fast, `2.0` twice as slow.

---

<p align="center"><sub>← <a href="screenshots.md">Screenshots</a> &nbsp;·&nbsp; <a href="#top">Back to top</a> &nbsp;·&nbsp; <a href="troubleshooting.md">Help</a> →</sub></p>