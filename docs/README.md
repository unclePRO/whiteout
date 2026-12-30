<a id="top"></a>
<img alt="" src="images/strip-light.svg#gh-light-mode-only" width="100%">
<img alt="" src="images/strip-dark.svg#gh-dark-mode-only" width="100%">

<p align="center"><sub><b>WHITEOUT</b> &nbsp;/&nbsp; docs</sub></p>
<p align="center"><sub><a href="README.md">Docs</a> · <a href="installation.md">Install</a> · <a href="keybinds.md">Keys</a> · <a href="bar.md">Bar</a> · <a href="terminal.md">Terminal</a> · <a href="your-settings.md">Your settings</a> · <a href="theming.md">Theming</a> · <a href="wallpapers.md">Wallpapers</a> · <a href="screenshots.md">Screenshots</a> · <a href="lock-screen.md">Lock screen</a> · <a href="battery.md">Battery</a> · <a href="desktop.md">Desktop</a> · <a href="troubleshooting.md">Help</a> · <a href="contributing.md">Contribute</a></sub></p>

# Documentation

*Everything about installing, using and changing Whiteout.*

Whiteout is a Hyprland setup for Fedora with two modes: **white** (frozen Antarctica) and **black** (dense forest at night). These pages are written for Fedora 44 and 45 with Hyprland 0.57.

## I want to...

| I want to | Go to |
| --- | --- |
| Install Whiteout | [Install](installation.md) |
| See every keyboard shortcut | [Keys](keybinds.md) |
| Learn what each part of the bar does | [Bar](bar.md) |
| Change the terminal: cracked ice, font, colors, prompt | [Terminal](terminal.md) |
| Use another browser, change shortcuts, gaps or idle times | [Your settings](your-settings.md) |
| Change colors, or add a new app to the theme | [Theming](theming.md) |
| Change or add wallpapers | [Wallpapers](wallpapers.md) |
| Take screenshots | [Screenshots](screenshots.md) |
| Lock the screen, or change when it dims, locks, turns off and sleeps | [Lock screen](lock-screen.md) |
| Put my own picture on the lock screen | [Lock screen](lock-screen.md#your-picture) |
| Get more hours out of the battery, or limit the CPU | [Battery](battery.md) |
| Keep the computer awake, or see how well it slept | [Battery](battery.md#keep-awake) |
| Tune the glass, app colors, or use the power menu | [Desktop](desktop.md) |
| Fix something that is not working | [Help](troubleshooting.md) |
| Change the code or send a pull request | [Contribute](contributing.md) |

## Pages

**Start**
- [Install](installation.md): requirements, the installer and its options, updating and undoing
- [Keys](keybinds.md): every shortcut and how to change them
- [Bar](bar.md): the top bar, its dropdowns, calendar, notifications, volume popup and the processor chip

**Customize**
- [Terminal](terminal.md): glass and cracked ice, colors, font, the prompt
- [Your settings](your-settings.md): files for your own changes that updates never touch
- [Theming](theming.md): how the two modes work, palettes, adding your own app or color
- [Wallpapers](wallpapers.md): the wallpaper folder, the picker, per-mode wallpapers

**Everyday use**
- [Screenshots](screenshots.md): four ways to capture, the freeze, where files go
- [Lock screen](lock-screen.md): the growing frost, your picture, the way back in, idle timers
- [Battery](battery.md): savings on battery, refresh rates, sleep, keep awake, CPU limits, measuring the power use
- [Desktop](desktop.md): power menu, notifications, launcher, clipboard history, glass, app colors, monitors, cursor, look and feel

**Help**
- [Help](troubleshooting.md): problems we have hit and how to fix them, and `whiteout-doctor`
- [Contribute](contributing.md): repo layout, testing, commit style, roadmap

## Every command

Whiteout's commands start with `whiteout-`. Most of them already have a key or a button, so you rarely type them.

| Command | What it does | More |
| --- | --- | --- |
| `whiteout-theme` | Switch between white and black | [Theming](theming.md#commands) |
| `whiteout-wallpaper` | Pick and set wallpapers | [Wallpapers](wallpapers.md#commands) |
| `whiteout-screenshot` | Take screenshots | [Screenshots](screenshots.md#commands) |
| `whiteout-lock` | Lock the screen, draw or preview the frost | [Lock screen](lock-screen.md#commands) |
| `whiteout-battery` | Savings on battery, refresh rate, CPU limits | [Battery](battery.md) |
| `whiteout-sleep` | The last sleeps and how good they were, or stay awake | [Battery](battery.md#sleep) |
| `whiteout-power` | Open the power menu | [Desktop](desktop.md#power-menu) |
| `whiteout-launcher` | Open the app launcher | [Desktop](desktop.md#launcher) |
| `whiteout-clipboard` | Open the clipboard history | [Desktop](desktop.md#clipboard-history) |
| `whiteout-apps` | Give GTK apps the Whiteout look, or take it back | [Desktop](desktop.md#app-colors) |
| `whiteout-osd` | Change volume or brightness and show the popup | [Bar](bar.md#volume-and-brightness-popup) |
| `whiteout-terminal`, `whiteout-ice` | Open kitty with its own ice, and draw the ice | [Terminal](terminal.md#glass-and-ice) |
| `whiteout-doctor` | Check the installation | [Help](troubleshooting.md#check-everything-at-once) |
| `whiteout-cpu-temp` | Find the temperature sensor, for the bar | |

## How these pages are written

- Commands are meant to be copied as shown, and run from the repository folder unless a page says otherwise.
- Callouts mark what matters: **Note** for good-to-know, **Tip** for shortcuts, **Warning** for things that can cost you data or lock you out.
- Anything not finished yet is marked *planned*. If a page does not say planned, it works today.

---

<p align="center"><sub><a href="#top">Back to top</a> &nbsp;·&nbsp; <a href="installation.md">Install</a> →</sub></p>