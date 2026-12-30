<a id="top"></a>
<img alt="" src="images/strip-light.svg#gh-light-mode-only" width="100%">
<img alt="" src="images/strip-dark.svg#gh-dark-mode-only" width="100%">

<p align="center"><sub><b>WHITEOUT</b> &nbsp;/&nbsp; docs</sub></p>
<p align="center"><sub><a href="README.md">Docs</a> · <a href="installation.md">Install</a> · <a href="keybinds.md">Keys</a> · <a href="bar.md">Bar</a> · <a href="terminal.md">Terminal</a> · <a href="your-settings.md">Your settings</a> · <a href="theming.md">Theming</a> · <a href="wallpapers.md">Wallpapers</a> · <a href="screenshots.md">Screenshots</a> · <a href="lock-screen.md">Lock screen</a> · <a href="battery.md">Battery</a> · <a href="desktop.md">Desktop</a> · <a href="troubleshooting.md">Help</a> · <a href="contributing.md">Contribute</a></sub></p>

# Theming

*How the two modes work, the palettes, and how to add your own app.*

<p align="center"><img alt="The same desktop in both modes: white on the left, black on the right" src="images/modes-tiled.webp" width="860"></p>

One command changes everything at once. Each mode is a small file of colors. Templates turn those colors into the config file each app understands, and a script reloads the apps.

```
themes/white.json ─┐                         ┌─ terminal colors
                   ├─► templates/*.tpl ──►   ├─ Hyprland borders and glass
themes/black.json ─┘   (targets.json)        ├─ bar, launcher, notifications
                                             ├─ lock screen
                                             └─ GTK and KDE apps
```

## Commands

| Command | What it does |
| --- | --- |
| `whiteout-theme white` | Switch to white mode |
| `whiteout-theme black` | Switch to black mode |
| `whiteout-theme toggle` | Flip to the other mode (this is `Super` + `Shift` + `T`) |
| `whiteout-theme render` | Re-render the current mode, for example after editing a template |
| `whiteout-theme current` | Print the current mode |
| `whiteout-theme check` | Validate both palettes and every template |
| `--no-reload` | Add to any command to write files without reloading running apps |

## What a switch does

1. Writes the generated config files (table below).
2. Reloads the terminal (kitty) and gives every open terminal the ice picture of the new mode, reloads Hyprland and the bar (the bar watches its color file and recolors itself).
3. Applies the wallpaper saved for the new mode, and draws the [lock screen](lock-screen.md) frost for it in the background if it is not there yet.
4. Gives GTK apps the colors, icons and cursor of the new mode (`whiteout-apps on`, see [App colors](desktop.md#app-colors)).

## Generated files

| Template (`themes/templates/`) | Written to |
| --- | --- |
| `kitty-colors.conf.tpl` | `~/.local/state/whiteout/kitty-colors.conf` |
| `whiteout-colors.lua.tpl` | `~/.config/hypr/whiteout-colors.lua` |
| `hyprlock-config.tpl` | `~/.config/hypr/hyprlock.conf` |
| `quickshell-colors.json.tpl` | `~/.local/state/whiteout/quickshell-colors.json` (the bar reads this) |
| `fuzzel.ini.tpl` | `~/.local/state/whiteout/fuzzel.ini` (the launcher reads this) |
| `fastfetch.jsonc.tpl` | `~/.local/state/whiteout/fastfetch.jsonc` (the [penguin](terminal.md#the-penguin) with the system info) |
| `gtk3.css.tpl` | `~/.local/share/themes/Whiteout-white` and `Whiteout-black` (always both) |
| `gtk4.css.tpl` | `~/.local/state/whiteout/gtk4.css`, loaded by one line in `~/.config/gtk-4.0/gtk.css` |
| `kde.colors.tpl`, `kdeglobals.tpl` | `~/.local/state/whiteout/hyprland/` (only apps started in Hyprland look there) |

The destinations are listed in `themes/targets.json`. A template that is not listed there is written to `~/.local/state/whiteout/`.

> [!WARNING]
> Generated files are overwritten on every switch. Never edit them. Change the template or the palette instead.

## The palettes

Both palettes have the same keys, so every color exists in both modes. White-mode accent, success and warning colors are darkened so text stays readable on the light background (contrast at least 4.5:1).

| Key | White | Black | Used for |
| --- | --- | --- | --- |
| `bg` | ![#F4F8FB](https://img.shields.io/badge/%20%20%20%20%20-F4F8FB?style=flat-square) `#F4F8FB` | ![#050806](https://img.shields.io/badge/%20%20%20%20%20-050806?style=flat-square) `#050806` | Window and screen background |
| `surface` | ![#E8F0F6](https://img.shields.io/badge/%20%20%20%20%20-E8F0F6?style=flat-square) `#E8F0F6` | ![#0B120D](https://img.shields.io/badge/%20%20%20%20%20-0B120D?style=flat-square) `#0B120D` | Panels, notification cards, input boxes |
| `surfaceAlt` | ![#DCE7F0](https://img.shields.io/badge/%20%20%20%20%20-DCE7F0?style=flat-square) `#DCE7F0` | ![#121C15](https://img.shields.io/badge/%20%20%20%20%20-121C15?style=flat-square) `#121C15` | Hover and raised surfaces |
| `border` | ![#C3D3E0](https://img.shields.io/badge/%20%20%20%20%20-C3D3E0?style=flat-square) `#C3D3E0` | ![#1E2D22](https://img.shields.io/badge/%20%20%20%20%20-1E2D22?style=flat-square) `#1E2D22` | Thin outlines and inactive window borders |
| `text` | ![#0B1620](https://img.shields.io/badge/%20%20%20%20%20-0B1620?style=flat-square) `#0B1620` | ![#E6F2E8](https://img.shields.io/badge/%20%20%20%20%20-E6F2E8?style=flat-square) `#E6F2E8` | Main text |
| `textMuted` | ![#566C7F](https://img.shields.io/badge/%20%20%20%20%20-566C7F?style=flat-square) `#566C7F` | ![#7F9585](https://img.shields.io/badge/%20%20%20%20%20-7F9585?style=flat-square) `#7F9585` | Secondary text |
| `accent` | ![#23699F](https://img.shields.io/badge/%20%20%20%20%20-23699F?style=flat-square) `#23699F` | ![#39FF14](https://img.shields.io/badge/%20%20%20%20%20-39FF14?style=flat-square) `#39FF14` | Active window border, highlights, links |
| `onAccent` | ![#FFFFFF](https://img.shields.io/badge/%20%20%20%20%20-FFFFFF?style=flat-square) `#FFFFFF` | ![#04110A](https://img.shields.io/badge/%20%20%20%20%20-04110A?style=flat-square) `#04110A` | Text drawn on top of the accent color |
| `success` | ![#177A4C](https://img.shields.io/badge/%20%20%20%20%20-177A4C?style=flat-square) `#177A4C` | ![#39FF14](https://img.shields.io/badge/%20%20%20%20%20-39FF14?style=flat-square) `#39FF14` | Positive states |
| `warning` | ![#8F5600](https://img.shields.io/badge/%20%20%20%20%20-8F5600?style=flat-square) `#8F5600` | ![#FFB020](https://img.shields.io/badge/%20%20%20%20%20-FFB020?style=flat-square) `#FFB020` | Caution states |
| `danger` | ![#C0392B](https://img.shields.io/badge/%20%20%20%20%20-C0392B?style=flat-square) `#C0392B` | ![#FF5252](https://img.shields.io/badge/%20%20%20%20%20-FF5252?style=flat-square) `#FF5252` | Errors and urgent notifications |

Each palette also has these blocks. Open `themes/white.json` to see the full file.

| Block | Holds |
| --- | --- |
| `terminal` | The 16 terminal colors (`color0` to `color15`), fitted for contrast on each mode's glass |
| `meta` | Name, light or dark, and the GTK theme, icons and cursor of the mode |
| `shell` | The bar: `barOpacity`, `shadowColor`, `shadowOpacity`, `edgeColor`, `edgeOpacity` |
| `bar` | The bar's own colors: `top` and `bottom` of the pane, text, accent and status colors. The lock screen uses them too |
| `glass` | `tint`, `tintAlpha` and `brightness` of the liquid glass (see [Desktop](desktop.md#glass)), `terminalOpacity` (how see-through kitty is), `launcherAlpha` (the launcher), and the `ice` block with the cracks' colors, `strength`, `plates` and `sheen` (see [Terminal](terminal.md#make-it-quieter-or-stronger)) |

To make the bar more or less see-through, change `barOpacity` in `shell` (0.86 in white mode, 0.93 in black mode; 1.0 is solid).

## Add a color

1. Add the key to **both** `themes/white.json` and `themes/black.json`, with a `#rrggbb` value.
2. Run `whiteout-theme check`. It fails if the two files do not have identical keys or a value is not a valid color.

## Add an app

Say you want to theme an app called `foo`, which reads `~/.config/foo/colors.conf`.

1. Create `themes/templates/foo-colors.conf.tpl` and write the config with placeholders (below).
2. Add the destination to `themes/targets.json`:
   ```json
   "foo-colors.conf": "{config}/foo/colors.conf"
   ```
   `{config}` is `~/.config`, `{data}` is `~/.local/share` and `{state}` is `~/.local/state/whiteout`. The key is the template name without `.tpl`.
3. Run `whiteout-theme check`, then `whiteout-theme render`.
4. If the app needs a nudge to reload, add one line to `reload_apps()` in `bin/whiteout-theme`.

### Placeholders

| Write | Result (accent in white mode) |
| --- | --- |
| `{{ colors.accent }}` | `#23699F` |
| `{{ colors.accent \| nohash }}` | `23699f` |
| `{{ colors.accent \| rgb }}` | `35, 105, 159` |
| `{{ terminal.color4 }}` | a terminal palette color |
| `{{ meta.mode }}` | `light` or `dark` |

An unknown key stops the render with a clear message instead of writing a broken file.

## How Hyprland gets the colors

`config/hypr/modules/look.lua` loads `whiteout-colors.lua` and builds the border colors and the tint of the glass from it. If that file does not exist yet, it falls back to Hyprland's stock border colors, so a fresh install never breaks.

## Quickshell

Along with the config files, a switch writes `~/.local/state/whiteout/quickshell-colors.json` (colors, mode, the `shell` and `glass` values). The bar watches that file and recolors itself instantly, without restarting. `Theme.qml` lists the colors the bar uses, named like the palette keys. To use a new palette color in the bar, add a property for it there.

---

<p align="center"><sub>← <a href="your-settings.md">Your settings</a> &nbsp;·&nbsp; <a href="#top">Back to top</a> &nbsp;·&nbsp; <a href="wallpapers.md">Wallpapers</a> →</sub></p>