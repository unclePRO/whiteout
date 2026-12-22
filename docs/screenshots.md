<a id="top"></a>
<img alt="" src="images/strip-light.svg#gh-light-mode-only" width="100%">
<img alt="" src="images/strip-dark.svg#gh-dark-mode-only" width="100%">

<p align="center"><sub><b>WHITEOUT</b> &nbsp;/&nbsp; docs</sub></p>
<p align="center"><sub><a href="README.md">Docs</a> · <a href="installation.md">Install</a> · <a href="keybinds.md">Keys</a> · <a href="bar.md">Bar</a> · <a href="theming.md">Theming</a> · <a href="wallpapers.md">Wallpapers</a> · <a href="screenshots.md">Screenshots</a> · <a href="desktop.md">Desktop</a> · <a href="troubleshooting.md">Help</a> · <a href="contributing.md">Contribute</a></sub></p>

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

After you press the key, drag a rectangle with the mouse. The selection box uses the accent color of the current mode. Press `Esc` to cancel.

## Drawing on a screenshot

`Alt` + `Print` copies the region to the clipboard first, then opens it fullscreen in **satty** so you can add arrows, boxes, text and highlights. Use the toolbar:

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

`grim`, `slurp` and `wl-clipboard`, plus `satty` for drawing. If one is missing, a notification and the terminal name the exact package to install.

## Taking screenshots for the project

Switch to each mode with `Super` + `Shift` + `T` and press `Shift` + `Print`. Save them in `docs/images/` as `white.png` and `black.png`. Use a clean desktop, one terminal and one file manager open.

---

<p align="center"><sub>← <a href="wallpapers.md">Wallpapers</a> &nbsp;·&nbsp; <a href="#top">Back to top</a> &nbsp;·&nbsp; <a href="desktop.md">Desktop</a> →</sub></p>