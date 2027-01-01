<a id="top"></a>
<img alt="" src="images/strip-light.svg#gh-light-mode-only" width="100%">
<img alt="" src="images/strip-dark.svg#gh-dark-mode-only" width="100%">

<p align="center"><sub><b>WHITEOUT</b> &nbsp;/&nbsp; docs</sub></p>
<p align="center"><sub><a href="README.md">Docs</a> · <a href="installation.md">Install</a> · <a href="keybinds.md">Keys</a> · <a href="bar.md">Bar</a> · <a href="terminal.md">Terminal</a> · <a href="your-settings.md">Your settings</a> · <a href="theming.md">Theming</a> · <a href="wallpapers.md">Wallpapers</a> · <a href="screenshots.md">Screenshots</a> · <a href="lock-screen.md">Lock screen</a> · <a href="battery.md">Battery</a> · <a href="desktop.md">Desktop</a> · <a href="troubleshooting.md">Help</a> · <a href="contributing.md">Contribute</a></sub></p>

# Desktop

*Power menu, notifications, launcher, clipboard, glass, app colors, monitors, cursor, and the look.*

For your own changes use [`~/.config/hypr/user/`](your-settings.md), which updates never touch. The numbers below show what Whiteout sets; they live in `config/hypr/` in the repository. If you change them there, run `bash install.sh --only config` to copy the files, then `hyprctl reload`. The lock screen and the idle timers have [their own page](lock-screen.md).

## Power menu

`Super` + `Escape`, or **Power** in the bar's apps menu, turns the whole screen to glass with five large tiles.

<p align="center"><picture><source media="(prefers-color-scheme: dark)" srcset="images/power-black.webp"><img alt="The power menu: lock, sleep, log out, restart, shut down" src="images/power-white.webp" width="800"></picture></p>

| Tile | Key | |
| --- | --- | --- |
| Lock | `L` | At once |
| Sleep | `S` | At once, and locks the screen first |
| Log out | `O` | Asks for a second press |
| Restart | `R` | Asks for a second press |
| Shut down | `P` | Asks for a second press |

Use the letters, the arrow keys and `Enter`, or the mouse. A tile that asks turns red and waits 4 seconds for the second press. `Esc`, a click beside the tiles, or `Super` + `Escape` closes the menu.

<p align="center"><picture><source media="(prefers-color-scheme: dark)" srcset="images/power-ask-black.webp"><img alt="The shut down tile is red and says: Press again" src="images/power-ask-white.webp" width="660"></picture></p>

If wifi or Bluetooth is gone after sleep, see [Help](troubleshooting.md#wifi-or-bluetooth-disappear-after-suspend). To hide the Sleep tile, set `sleepTile` to `false` in `config/quickshell/whiteout/PowerMenu.qml`. If the bar is not running, a plain list opens instead.

## Notifications

The [bar](bar.md#notifications) shows notifications. Popups appear in the top-right corner and hide after about 6 seconds; urgent ones have a red border and stay until you close them. The bell on the bar keeps the history and has do-not-disturb. Colors follow the current mode.

<p align="center"><picture><source media="(prefers-color-scheme: dark)" srcset="images/popups-black.webp"><img alt="Three notification popups, one with buttons" src="images/popups-white.webp" width="376"></picture></p>

```bash
notify-send "Hello" "A test notification"
notify-send -u critical "Urgent" "Stays until dismissed"
```

Only one program can show notifications at a time. If another one (mako, dunst, the KDE notification service) is running, the bar's popups will not appear. See [Help](troubleshooting.md#notifications-do-not-appear).

## Launcher

`Super` + `R` opens the app launcher, **fuzzel**, through `whiteout-launcher`: a rounded, slightly see-through list in the colors of the current mode, with the accent on the selected row. Type to search, `Enter` to open, `Esc` or `Super` + `R` again to close. The clipboard picker uses the same look. The style comes from the generated `~/.local/state/whiteout/fuzzel.ini`, so your own `~/.config/fuzzel/fuzzel.ini` is not used by Whiteout and not touched. To change the look, edit `themes/templates/fuzzel.ini.tpl`.

<p align="center"><picture><source media="(prefers-color-scheme: dark)" srcset="images/launcher-black.webp"><img alt="The launcher with a list of apps" src="images/launcher-white.webp" width="440"></picture></p>

## Clipboard history

Press `Super` + `Shift` + `V` to see what you copied before, pick one, and it goes back on the clipboard. Text and images are both kept. The history is collected in the background from login.

<p align="center"><picture><source media="(prefers-color-scheme: dark)" srcset="images/clipboard-black.webp"><img alt="The clipboard history" src="images/clipboard-white.webp" width="440"></picture></p>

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

Whiteout has its own liquid glass: what is behind a window is lightly frosted, and the polished edge bends it inwards like the rim of a thick pane. White mode tints the glass icy blue; black mode dims what is behind it, so text stays readable on a bright wallpaper. How it gets into Hyprland, and how to change it, is on the [Terminal](terminal.md#glass-and-cracks) page.

In the battery saver power mode the glass changes to a plain, cheaper blur by itself, and back when you leave saver. With [`whiteout-battery on`](battery.md) that also happens whenever you run on battery.

| What | How it is made see-through | Where to change it |
| --- | --- | --- |
| The bar | Slightly see-through in both modes | `shell.barOpacity` in the palettes |
| Notification popups | Translucent cards | `rules.lua` (layer rule) |
| kitty | Terminal opacity, and a [crack](terminal.md#glass-and-cracks) of its own in the glass | `glass.terminalOpacity` in the palettes (0.35) |
| Launcher | A translucent fuzzel window | `glass.launcherAlpha` in the palettes |
| Other apps | A window rule per app | The `glass_apps` list in `config/hypr/modules/rules.lua` |

To make another app glassy for yourself, see [Your settings](your-settings.md#other-things-people-change). To change it in Whiteout, add its class to `glass_apps`. Find the class while the app is open:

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

The blur is in `config/hypr/modules/look.lua`:

| Setting | Value | Meaning |
| --- | --- | --- |
| `size`, `passes` | 6, 2 | Softer when higher, but more work for the graphics chip |
| `clarity` | 0.25 | How much sharp background shows through the frost. 0 is only blur, 1 is clear glass |
| `refraction` | 48 | The farthest the glass may bend a ray, in pixels (48 is the most Hyprland allows) |
| `bulb` | 26 | How wide the polished round edge is, in pixels |
| `aberration` | 0.05 | The faint color split at the edge (0 to 0.25) |

For a plain frosted blur all the time, run `whiteout-ice glass off` (`on` brings the glass back).

## App colors

Inside Hyprland, other apps follow the mode too:

<p align="center"><picture><source media="(prefers-color-scheme: dark)" srcset="images/files-black.webp"><img alt="Dolphin in the colors of the mode" src="images/files-white.webp" width="800"></picture></p>

| Apps | What they get |
| --- | --- |
| GTK apps (3 and 4) | Whiteout colors, light or dark |
| Dolphin and other KDE apps | The "Whiteout" color scheme |
| Other Qt apps | Light or dark, icons and font from the GTK settings |
| Icons | Papirus, light or dark, also in the launcher |
| Cursor | Breeze, dark in white mode and light in black mode |

**Only Hyprland is changed.** GTK settings are shared between desktops, so Whiteout remembers yours and puts them back when you log in to KDE Plasma or GNOME. Qt and KDE apps are themed through variables that only Hyprland sets.

```bash
whiteout-apps status    # what is set right now
whiteout-apps off       # put your own settings back, until the next mode switch or login
```

> [!NOTE]
> Most apps change at once when you switch modes. KDE apps such as Dolphin keep the old colors until you open them again.

## Monitors

Display settings are in `config/hypr/modules/monitors.lua`. Whiteout uses the highest refresh rate your screen offers (`highrr`) at scale 1.25. [`whiteout-battery on`](battery.md#save-power-on-battery) lowers it on battery. List your screens and modes:

```bash
hyprctl monitors
```

To set one screen exactly, put this in your `~/.config/hypr/user/settings.lua`:

```lua
hl.monitor({ output = "eDP-1", mode = "1920x1200@144", position = "0x0", scale = 1.25 })
```

## Cursor

The cursor theme follows the mode (see [App colors](#app-colors)). The size is set in `config/hypr/modules/env.lua` (`XCURSOR_SIZE` and `HYPRCURSOR_SIZE`, both 20). It applies at the next login. To change it now:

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
| `rounding` | 10 | Corner radius. The glass bends light around the corners, which needs a real curve |
| `shadow` | range 8 | Soft shadow behind windows |

For a bolder look, raise `border_size` to 2. The border colors come from the theme, so they follow the mode.

**One window alone.** When a workspace has a single tiled window, it fills the screen with no gaps, border or rounded corners. As soon as a second window opens, they come back. Floating windows are not affected. The rules are in `rules.lua`.

**Animations.** `config/hypr/modules/animations.lua` has one number at the top, `SPEED`, that scales every animation. `1.0` is the default; `0.5` is twice as fast, `2.0` twice as slow.

---

<p align="center"><sub>← <a href="battery.md">Battery</a> &nbsp;·&nbsp; <a href="#top">Back to top</a> &nbsp;·&nbsp; <a href="troubleshooting.md">Help</a> →</sub></p>