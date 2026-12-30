<div align="center">

<img alt="Whiteout" src="docs/images/banner-light.svg#gh-light-mode-only" width="100%">
<img alt="Whiteout" src="docs/images/banner-dark.svg#gh-dark-mode-only" width="100%">

**Blizzard-white or dark-forest black. One keypress.**

<img alt="Fedora 44 | 45" src="https://img.shields.io/badge/Fedora-44%20%7C%2045-23699F?style=flat-square&logo=fedora&logoColor=white">
<img alt="Hyprland 0.57" src="https://img.shields.io/badge/Hyprland-0.57-0B1620?style=flat-square">
<img alt="Status: early development" src="https://img.shields.io/badge/status-early%20development-39FF14?style=flat-square&labelColor=0B1620">

<a href="https://github.com/settings/appearance"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/images/switch-black.svg"><img alt="The pictures follow your GitHub theme. Switch it to see the other mode." src="docs/images/switch-white.svg" width="594"></picture></a>

</div>

<p align="center"><img alt="The same desktop in both modes: white on the left, black on the right" src="docs/images/modes.webp" width="100%"></p>

Whiteout is a desktop for Fedora built on Hyprland and Quickshell. It has two looks, and one keypress switches everything between them: colors, borders, the bar, the terminal, notifications, app colors, the lock screen and the wallpaper.

|  | **White** | **Black** |
| --- | --- | --- |
| Mood | Frozen Antarctica | Dense forest at night |
| Accent | Glacier blue `#23699F` | Neon green `#39FF14` |

## What you get

- A thin top bar: apps menu, workspaces, the song that is playing, clock with a calendar and events, tray, CPU, Wi-Fi, Bluetooth (with pairing), sound, battery, brightness and a notification center
- Liquid glass on the bar, the terminal, the launcher and the notifications: frosted, with edges that bend what is behind them
- A glass terminal with its own random cracked ice in every window, readable colors and a prompt that shows git, errors and slow commands
- A themed launcher and a popup for volume and brightness keys
- A wallpaper picker, with a separate wallpaper for each mode
- A lock screen with your picture that slowly freezes over until the screen turns off, and melts when you touch something
- Colors, icons and cursor for GTK, Qt and KDE apps, only inside Hyprland
- Screenshots that freeze the screen first, with drawing, and a clipboard history
- A full-screen glass power menu that asks before it closes anything
- Draws nothing while the screen is still, sleeps on battery when nobody is there, and has optional savings: lower refresh rate, lighter glass, CPU limits
- Your own Hyprland settings in files that updates never touch
- An installer that backs up your files and can undo itself

## A closer look

These pictures follow your GitHub theme. [Switch it](https://github.com/settings/appearance) to see the other mode.

| Every terminal has its own cracks | The lock screen freezes over |
| :---: | :---: |
| <picture><source media="(prefers-color-scheme: dark)" srcset="docs/images/terminal-black.webp"><img alt="A terminal with cracked ice in its corners" src="docs/images/terminal-white.webp" width="400"></picture> | <picture><source media="(prefers-color-scheme: dark)" srcset="docs/images/lock-screen-black.webp"><img alt="Frost grows over the lock screen until it is dark" src="docs/images/lock-screen-white.webp" width="400"></picture> |
| **Apps follow the mode** | **Power menu** |
| <picture><source media="(prefers-color-scheme: dark)" srcset="docs/images/files-black.webp"><img alt="The file manager in the colors of the mode" src="docs/images/files-white.webp" width="400"></picture> | <picture><source media="(prefers-color-scheme: dark)" srcset="docs/images/power-black.webp"><img alt="The power menu with five glass tiles" src="docs/images/power-white.webp" width="400"></picture> |
| **Tiled windows** | **Launcher** |
| <picture><source media="(prefers-color-scheme: dark)" srcset="docs/images/tiling-black.webp"><img alt="An editor, a sound visualizer and system info side by side" src="docs/images/tiling-white.webp" width="400"></picture> | <picture><source media="(prefers-color-scheme: dark)" srcset="docs/images/launcher-black.webp"><img alt="The app launcher" src="docs/images/launcher-white.webp" width="400"></picture> |

Every part has a picture in the [documentation](docs/README.md).

## Install

On Fedora 44 or 45:

```bash
git clone https://github.com/unclepro/whiteout.git
cd whiteout
bash install.sh --dry-run    # look first, changes nothing
bash install.sh              # install
```

Then log out and choose **Hyprland** on the login screen. The [install guide](docs/installation.md) has the details and how to undo it.

## Documentation

| | |
| --- | --- |
| [Install](docs/installation.md) | Requirements, installer options, update, undo |
| [Keys](docs/keybinds.md) | Every shortcut |
| [Bar](docs/bar.md) | What each part of the bar does |
| [Terminal](docs/terminal.md) | Cracked ice, colors, font, the prompt |
| [Your settings](docs/your-settings.md) | Your browser, shortcuts, gaps and idle times, safe from updates |
| [Theming](docs/theming.md) | Palettes, modes, adding an app |
| [Wallpapers](docs/wallpapers.md) | The picker and per-mode wallpapers |
| [Screenshots](docs/screenshots.md) | Four ways to capture, with a freeze |
| [Lock screen](docs/lock-screen.md) | The frost, the way back in, idle timers |
| [Battery](docs/battery.md) | Longer battery life, sleep, keep awake, refresh rates, CPU limits |
| [Desktop](docs/desktop.md) | Power menu, notifications, launcher, clipboard, glass, app colors, monitors |
| [Help](docs/troubleshooting.md) | Problems and fixes |
| [Contribute](docs/contributing.md) | Layout, testing, roadmap |

## Questions and support

- **Questions, ideas, a picture of your own setup:** [Discussions](https://github.com/unclePRO/whiteout/discussions)
- **Something is broken:** look in [Help](docs/troubleshooting.md), then open an [issue](https://github.com/unclePRO/whiteout/issues)
- **You like it?** A star helps others find it, and a [Monster](https://ko-fi.com/unclepro) keeps the penguin awake

## Credits

Successor to [fedora-hyprland-rice](https://github.com/unclepro/fedora-hyprland-rice). Built on [Hyprland](https://hypr.land) and [Quickshell](https://quickshell.org).

## License

[MIT](LICENSE): use it, change it, share it, and keep the copyright line. Fonts and [wallpapers](wallpapers/CREDITS.md) have their own licenses.

## Notes

- This project was built with AI assistance.
- The design is inspired by Monster Energy White and Monster Energy Black. Whiteout is a fan project and is not connected to Monster Energy.
