<a id="top"></a>
<img alt="" src="images/strip-light.svg#gh-light-mode-only" width="100%">
<img alt="" src="images/strip-dark.svg#gh-dark-mode-only" width="100%">

<p align="center"><sub><b>WHITEOUT</b> &nbsp;/&nbsp; docs</sub></p>
<p align="center"><sub><a href="README.md">Docs</a> · <a href="installation.md">Install</a> · <a href="keybinds.md">Keys</a> · <a href="bar.md">Bar</a> · <a href="terminal.md">Terminal</a> · <a href="your-settings.md">Your settings</a> · <a href="theming.md">Theming</a> · <a href="wallpapers.md">Wallpapers</a> · <a href="screenshots.md">Screenshots</a> · <a href="lock-screen.md">Lock screen</a> · <a href="battery.md">Battery</a> · <a href="desktop.md">Desktop</a> · <a href="troubleshooting.md">Help</a> · <a href="contributing.md">Contribute</a></sub></p>

# Keys

*Every shortcut, and how to change them.*

`Super` is the Windows key. Shortcuts are defined in `config/hypr/modules/binds.lua`.

## Apps

| Keys | Action |
| --- | --- |
| `Super` + `Q` | Open the terminal (kitty) |
| `Super` + `R` | Open the launcher (fuzzel in the Whiteout colors). Press it again to close it |
| `Super` + `E` | Open the file manager (dolphin) |
| `Super` + `B` | Open the browser ([use another one](your-settings.md#another-browser)) |
| `Super` + `Shift` + `V` | Clipboard history |

## Windows

| Keys | Action |
| --- | --- |
| `Super` + `C` | Close the window |
| `Super` + `V` | Float or tile the window |
| `Super` + `F` | Fullscreen |
| `Super` + `Shift` + `F` | Maximize: fill the screen but keep the bar and gaps |
| `Super` + `Ctrl` + `F` | Fake fullscreen: the app thinks it is fullscreen, the window is not |
| `Super` + `Space` | Swap with the next window |
| `Alt` + `Tab`, `Alt` + `Shift` + `Tab` | Cycle through windows |
| `Super` + `Ctrl` + arrow keys | Move the window |
| `Super` + `Alt` + arrow keys | Resize the window (hold to keep going) |
| `Super` + `G` | Turn the window into a tabbed group |
| `Super` + `Tab` | Next tab in the group |
| `Super` + `N` | Minimize: hide the window |
| `Super` + `Shift` + `N` | Bring minimized windows back |
| `Super` + `Delete` | Kill a frozen window: press it, then click the window |
| `Super` + `P` | Pseudo-tile (dwindle layout) |
| `Super` + `J` | Switch the split direction (dwindle layout) |
| `Super` + arrow keys | Move focus left, right, up, down |
| `Super` + left mouse drag | Move a window |
| `Super` + right mouse drag | Resize a window |

Windows share the screen by themselves. Every new one takes half of the space of the window you are in:

<p align="center"><picture><source media="(prefers-color-scheme: dark)" srcset="images/tiling-black.webp"><img alt="Three tiled windows" src="images/tiling-white.webp" width="800"></picture></p>

A group (`Super` + `G`) keeps several windows in one place, with a tab for each. New windows join it while it is active:

<p align="center"><picture><source media="(prefers-color-scheme: dark)" srcset="images/groups-black.webp"><img alt="Two of three tabs above a terminal" src="images/groups-white.webp" width="740"></picture></p>

## Workspaces

| Keys | Action |
| --- | --- |
| `Super` + `1`…`0` | Go to workspace 1…10 |
| `Super` + `Shift` + `1`…`0` | Move the window to workspace 1…10 |
| `Super` + mouse wheel | Next or previous workspace |
| `Super` + `S` | Show or hide the scratchpad |
| `Super` + `Shift` + `S` | Send the window to the scratchpad |
| Three-finger swipe left or right | Switch workspace (touchpad) |

## Whiteout

| Keys | Action |
| --- | --- |
| `Super` + `Shift` + `T` | Switch between white and black mode |
| `Super` + `W` | Choose a wallpaper |
| `Super` + `Escape` | [Power menu](desktop.md#power-menu): lock, sleep, log out, restart, shut down |
| `Super` + `L` | Lock the screen (see [Lock screen](lock-screen.md)) |
| `Super` + `Shift` + `R` | Reload the Hyprland config |
| `Super` + `M` | Exit Hyprland at once, without asking |

## Screenshots

| Keys | Action |
| --- | --- |
| `Print` | Select a region: saved and copied |
| `Alt` + `Print` | Select a region, then draw on it |
| `Ctrl` + `Print` | Select a region: copied only |
| `Shift` + `Print` | Whole screen: saved and copied |

## Keyboard media keys

| Keys | Action |
| --- | --- |
| Volume up, down | Change volume by 5%, with an on-screen popup |
| Mute, mic mute | Toggle output or microphone, with an on-screen popup |
| Brightness up, down | Change screen brightness by 5%, with an on-screen popup |
| Play, pause, next, previous | Control the media player (playerctl) |

## Copilot key

On laptops with a Copilot key, it works as a media key:

| Keys | Action |
| --- | --- |
| Tap Copilot | Play or pause |
| Hold Copilot, press `←` | Previous track |
| Hold Copilot, press `→` | Next track |

The key sends `Super` + `Shift` + a key code (201), so `Super` + `Shift` + `←` and `→` do the same on any keyboard.

## In the terminal

| Keys | Action |
| --- | --- |
| `Ctrl` + `+`, `Ctrl` + `-`, `Ctrl` + `0` | Bigger, smaller, normal text |
| `Ctrl` + `Shift` + `Z`, `Ctrl` + `Shift` + `X` | Jump to the previous, next prompt |
| `Ctrl` + `Shift` + `G` | Show the last command's output in a pager |
| `Ctrl` + `Shift` + `A`, then `M` or `L` | More opaque or more glassy window (`1` resets) |

More in [Terminal](terminal.md).

## Change a shortcut

Write it in `~/.config/hypr/user/settings.lua`, which updates never touch, and run `hyprctl reload`. A shortcut is one line:

```lua
hl.bind("SUPER + SHIFT + D", hl.dsp.exec_cmd("discord"))
```

- To change one of ours, unbind it first with `hl.unbind("SUPER + B")`, or both actions run.
- `hl.dsp.exec_cmd("...")` runs a command. Other actions live under `hl.dsp.window` and `hl.dsp.focus`; look at the lines in `config/hypr/modules/binds.lua` for examples.
- A third argument sets options, for example `{ locked = true, repeating = true }` makes a key work on the lock screen and repeat while held. The media keys use this.

To change which apps open, see [Your settings](your-settings.md#another-browser).

> [!NOTE]
> Hyprland 0.57 configuration is written in Lua. If you know the old `.conf` format, see [Contribute](contributing.md#the-lua-config-in-two-minutes).

---

<p align="center"><sub>← <a href="installation.md">Install</a> &nbsp;·&nbsp; <a href="#top">Back to top</a> &nbsp;·&nbsp; <a href="bar.md">Bar</a> →</sub></p>