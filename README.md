# Whiteout

**Blizzard-white or dark-forest black. One keybind. Hyprland + Quickshell for Fedora.**

Whiteout is a Hyprland desktop built on a Quickshell shell, with two modes you can switch live:

- **White** - a frozen Antarctic look: snow whites, ice greys, hard shadows.
- **Black** - a monster in a dense forest at night: deep black with a neon green accent.

> **Status: work in progress.** The theme engine comes first; the shell, configs and installer are being built after it. Nothing here is installable yet.

## Target

- Fedora 45 (KDE or Workstation), Wayland
- Hyprland, Quickshell

## Planned features

- Live white / black mode switching from one keybind, no restart
- One palette per mode, rendered into every app's config from templates
- Quickshell bar, launcher, notification center, control center and OSD
- A single installer script that backs up your existing configs, can be re-run safely, and can be undone

## Planned layout

```
themes/      palettes (white.json, black.json) and app templates
bin/         whiteout-theme, whiteout-doctor and other helper commands
config/      Hyprland, Quickshell, kitty and other app configs
installer/   install steps, run in order by install.sh
lib/         shared shell helpers
assets/      wallpapers, cursors
docs/        screenshots and guides
```

## Install

Coming soon. An installer with `--dry-run` support is planned.

## Credits

The previous version of this project is [fedora-hyprland-rice](https://github.com/unclepro/fedora-hyprland-rice).

## License

To be decided (MIT planned).
