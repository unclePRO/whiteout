<div align="center">

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="docs/images/banner-dark.svg">
  <img alt="Whiteout" src="docs/images/banner-light.svg" width="100%">
</picture>

<br>

**Blizzard-white or dark-forest black. One keybind.**

<img alt="Fedora 44 | 45" src="https://img.shields.io/badge/Fedora-44%20%7C%2045-23699F?style=flat-square&logo=fedora&logoColor=white">
<img alt="Hyprland 0.57" src="https://img.shields.io/badge/Hyprland-0.57-0B1620?style=flat-square">
<img alt="Status: early development" src="https://img.shields.io/badge/status-early%20development-39FF14?style=flat-square&labelColor=0B1620">

</div>

<br>

## Two modes

|  | **White** | **Black** |
| --- | --- | --- |
| Mood | Frozen Antarctica | Dense forest at night |
| Accent | Glacier blue `#23699F` | Neon green `#39FF14` |
| Switch | <kbd>Super</kbd> + <kbd>Shift</kbd> + <kbd>T</kbd> | <kbd>Super</kbd> + <kbd>Shift</kbd> + <kbd>T</kbd> |

One keypress changes the colors, borders, terminal, notifications, lock screen and wallpaper together. Each mode remembers its own wallpaper.

<!-- Screenshots go here once taken:
| White | Black |
| --- | --- |
| ![White](docs/images/white.png) | ![Black](docs/images/black.png) |
-->

## What works now

- [x] Theme engine: one palette per mode, rendered into app configs
- [x] Hyprland config split into small modules
- [x] Wallpaper picker, separate wallpaper for each mode
- [x] Notifications, lock screen, idle handling
- [x] Screenshots with annotation, clipboard history
- [ ] Quickshell bar, launcher, control center
- [ ] GTK, Qt, icon and font theming
- [ ] One-command installer

## Keys

| Key | Action |
| --- | --- |
| <kbd>Super</kbd> + <kbd>Q</kbd> | Terminal |
| <kbd>Super</kbd> + <kbd>R</kbd> | Launcher |
| <kbd>Super</kbd> + <kbd>E</kbd> | Files |
| <kbd>Super</kbd> + <kbd>C</kbd> | Close window |
| <kbd>Super</kbd> + <kbd>Shift</kbd> + <kbd>T</kbd> | White / black mode |
| <kbd>Super</kbd> + <kbd>W</kbd> | Choose wallpaper |
| <kbd>Super</kbd> + <kbd>L</kbd> | Lock |
| <kbd>Super</kbd> + <kbd>Shift</kbd> + <kbd>V</kbd> | Clipboard history |
| <kbd>Print</kbd> | Screenshot a region (saved and copied) |
| <kbd>Alt</kbd> + <kbd>Print</kbd> | Screenshot a region and draw on it |
| <kbd>Shift</kbd> + <kbd>Print</kbd> | Screenshot the whole screen |

## Install

The one-command installer is not written yet. For now, follow the [manual steps](docs/installation.md). Whiteout is built for Fedora 44 and 45 with Hyprland from the [`nett00n/hyprland`](https://copr.fedorainfracloud.org/coprs/nett00n/hyprland/) COPR.

> [!NOTE]
> Wallpapers are read from `~/Pictures/Wallpapers`. Put your images there, or they will not show up in the picker.

## Documentation

| | |
| --- | --- |
| [Install](docs/installation.md) | Requirements, packages, step by step |
| [Keys](docs/keybinds.md) | Every shortcut |
| [Theming](docs/theming.md) | Palettes, modes, adding an app |
| [Wallpapers](docs/wallpapers.md) | The picker and per-mode wallpapers |
| [Screenshots](docs/screenshots.md) | Four ways to capture |
| [Desktop](docs/desktop.md) | Lock, idle, notifications, clipboard, monitors |
| [Help](docs/troubleshooting.md) | Problems and fixes |
| [Contribute](docs/contributing.md) | Layout, testing, roadmap |

## Layout

```
bin/        whiteout-theme, whiteout-wallpaper, whiteout-screenshot, whiteout-clipboard
themes/     white.json, black.json and the templates they render into
config/     Hyprland modules, hypridle, systemd session target
wallpapers/ default wallpapers
docs/       documentation
```

## Credits

Successor to [fedora-hyprland-rice](https://github.com/unclepro/fedora-hyprland-rice). Built on [Hyprland](https://hypr.land) and [Quickshell](https://quickshell.org).

License: to be decided.
