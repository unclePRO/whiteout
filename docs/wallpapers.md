<a id="top"></a>
<img alt="" src="images/strip-light.svg#gh-light-mode-only" width="100%">
<img alt="" src="images/strip-dark.svg#gh-dark-mode-only" width="100%">

<p align="center"><sub><b>WHITEOUT</b> &nbsp;/&nbsp; docs</sub></p>
<p align="center"><sub><a href="README.md">Docs</a> · <a href="installation.md">Install</a> · <a href="keybinds.md">Keys</a> · <a href="bar.md">Bar</a> · <a href="terminal.md">Terminal</a> · <a href="your-settings.md">Your settings</a> · <a href="theming.md">Theming</a> · <a href="wallpapers.md">Wallpapers</a> · <a href="screenshots.md">Screenshots</a> · <a href="lock-screen.md">Lock screen</a> · <a href="battery.md">Battery</a> · <a href="desktop.md">Desktop</a> · <a href="troubleshooting.md">Help</a> · <a href="contributing.md">Contribute</a></sub></p>
# Wallpapers

*Pick a wallpaper with a click. Each mode remembers its own.*

Wallpapers are drawn by hyprpaper. You never edit its config: `whiteout-wallpaper` sets the wallpaper and remembers your choice.

> [!WARNING]
> **Whiteout only looks for wallpapers in `~/Pictures/Wallpapers`.** Put your images there, or they will not show up in the picker. If the folder is deleted, Whiteout recreates it with the two default wallpapers and shows a red warning in the terminal and a desktop notification.

## Choose a wallpaper

Press `Super` + `W`. A file chooser opens in `~/Pictures/Wallpapers`. Pick an image and it is applied right away.

<p align="center"><picture><source media="(prefers-color-scheme: dark)" srcset="images/wallpaper-picker-black.webp"><img alt="The file chooser with the wallpapers" src="images/wallpaper-picker-white.webp" width="740"></picture></p>

The choice belongs to the **current mode**. If you pick a wallpaper in white mode, black mode keeps its own wallpaper. When you switch modes, the wallpaper switches with the colors. The [lock screen](lock-screen.md) uses the same wallpaper, blurred.

## Add your own

Copy images into `~/Pictures/Wallpapers`. Supported formats: `png`, `jpg`, `jpeg`, `webp`, `jxl`. Images fill the screen (cropped, not stretched) and the same image is used on every monitor.

## What happens when no wallpaper is chosen

Whiteout picks the wallpaper for a mode in this order:

| Order | Wallpaper |
| --- | --- |
| 1 | The one you picked for this mode, if the file still exists |
| 2 | `whiteout-white.jpg` (white mode) or `whiteout-black.jpg` (black mode) from the folder |
| 3 | The first image in the folder, alphabetically, for white mode; the second for black mode (the same one if there is only one image) |

So if you delete both defaults and add three new images, `a.jpg` is used for white mode and `b.jpg` for black mode until you pick your own. If you rename or delete a wallpaper you had chosen, that mode quietly falls back down this list.

## Commands

| Command | What it does |
| --- | --- |
| `whiteout-wallpaper pick` | Open the file chooser (`Super` + `W`) |
| `whiteout-wallpaper set FILE` | Set a wallpaper for the current mode |
| `whiteout-wallpaper apply` | Re-apply the saved wallpaper (runs at login and on a mode switch) |
| `whiteout-wallpaper check` | Check the folder, the tools and the file chooser |

## Where things live

| What | Where |
| --- | --- |
| Your wallpapers | `~/Pictures/Wallpapers` (change it with the `WHITEOUT_WALLPAPERS` environment variable) |
| Default wallpapers in the repo | `wallpapers/` (copied to your folder when missing), with [credits](../wallpapers/CREDITS.md) |
| Your choice per mode | `~/.local/state/whiteout/wallpaper-white` and `wallpaper-black` |
| hyprpaper settings | `~/.config/hypr/hyprpaper.conf` (only turns the splash text off) |

## If it does not work

- **Nothing happens on `Super` + `W`:** you need a file chooser. Run `whiteout-wallpaper check`; if it says `NONE`, run `sudo dnf install zenity`.
- **The wallpaper does not change:** run `whiteout-wallpaper apply` in a terminal and read the message. See [Help](troubleshooting.md).

---

<p align="center"><sub>← <a href="theming.md">Theming</a> &nbsp;·&nbsp; <a href="#top">Back to top</a> &nbsp;·&nbsp; <a href="screenshots.md">Screenshots</a> →</sub></p>