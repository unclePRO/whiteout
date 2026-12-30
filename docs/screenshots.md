<a id="top"></a>
<img alt="" src="images/strip-light.svg#gh-light-mode-only" width="100%">
<img alt="" src="images/strip-dark.svg#gh-dark-mode-only" width="100%">

<p align="center"><sub><b>WHITEOUT</b> &nbsp;/&nbsp; docs</sub></p>
<p align="center"><sub><a href="README.md">Docs</a> · <a href="installation.md">Install</a> · <a href="keybinds.md">Keys</a> · <a href="bar.md">Bar</a> · <a href="terminal.md">Terminal</a> · <a href="your-settings.md">Your settings</a> · <a href="theming.md">Theming</a> · <a href="wallpapers.md">Wallpapers</a> · <a href="screenshots.md">Screenshots</a> · <a href="lock-screen.md">Lock screen</a> · <a href="battery.md">Battery</a> · <a href="desktop.md">Desktop</a> · <a href="troubleshooting.md">Help</a> · <a href="contributing.md">Contribute</a></sub></p>

# Screenshots

*Four ways to capture, all saved to one folder.*

| Keys | What you get | File saved | On clipboard |
| --- | --- | --- | --- |
| `Print` | Select a region | Yes | Yes |
| `Alt` + `Print` | Select a region, then draw on it | Only if you press Save | Yes, and again when you press Copy |
| `Ctrl` + `Print` | Select a region | No | Yes |
| `Shift` + `Print` | Whole screen | Yes | Yes |

Screenshots are saved to `~/Pictures/Screenshots` as `screenshot-YYYYMMDD-HHMMSS.png`. A notification tells you where the file went.

## Selecting a region

The moment you press the key, the screen **freezes**: Whiteout takes the picture first and shows it still, so a video, a clock or an animation stops exactly where you saw it, like the Windows snipping tool. Drag a rectangle with the mouse. The selection box uses the accent color of the current mode. Press `Esc` to cancel; the screen unfreezes either way.

<p align="center"><picture><source media="(prefers-color-scheme: dark)" srcset="images/screenshot-select-black.webp"><img alt="The frozen, dimmed screen with a bright selected region" src="images/screenshot-select-white.webp" width="760"></picture></p>

The picture is cut from the frozen copy, so the selection box and the dimming never end up in your screenshot. If the bar is not running or Pillow is missing, there is no freeze: the picture is taken right after you select, as a fallback.

## Drawing on a screenshot

`Alt` + `Print` copies the region to the clipboard first, then opens it fullscreen in **satty** so you can add arrows, boxes, text and highlights.

<p align="center"><picture><source media="(prefers-color-scheme: dark)" srcset="images/screenshot-draw-black.webp"><img alt="A screenshot with a red box, an arrow and a note drawn on it" src="images/screenshot-draw-white.webp" width="760"></picture></p>

Use the toolbar:

- **Save** writes the annotated image to `~/Pictures/Screenshots`.
- **Copy** replaces the clipboard with the annotated version.

You never lose the plain screenshot: it is on the clipboard before the editor opens.

## Commands

```bash
whiteout-screenshot area       # select a region: save + copy
whiteout-screenshot annotate   # select a region: copy, then open the editor
whiteout-screenshot copy       # select a region: clipboard only
whiteout-screenshot full       # whole screen: save + copy
```

Set `WHITEOUT_SCREENSHOTS` to save somewhere other than `~/Pictures/Screenshots`.

## Requirements

`grim`, `slurp` and `wl-clipboard`, plus `satty` for drawing. The freeze needs the Quickshell bar running and `python3-pillow`. If one is missing, a notification and the terminal name the exact package to install.

## Pictures for these pages

The pictures in `docs/images/` come in pairs, `name-white.webp` and `name-black.webp`, and GitHub shows the one that fits the reader's theme. To replace one, press `Print`, select the part, do the same in the other mode, and convert both (`sudo dnf install libwebp-tools`):

```bash
cwebp -q 85 screenshot.png -o docs/images/name-white.webp
```

Use example names on them, not your own files, networks or messages.

---

<p align="center"><sub>← <a href="wallpapers.md">Wallpapers</a> &nbsp;·&nbsp; <a href="#top">Back to top</a> &nbsp;·&nbsp; <a href="lock-screen.md">Lock screen</a> →</sub></p>