<a id="top"></a>
<picture>
  <source media="(prefers-color-scheme: dark)" srcset="images/strip-dark.svg">
  <img alt="" src="images/strip-light.svg" width="100%">
</picture>

<p align="center"><sub><b>WHITEOUT</b> &nbsp;/&nbsp; docs</sub></p>
<p align="center"><sub>[Docs](README.md) · [Install](installation.md) · [Keys](keybinds.md) · [Theming](theming.md) · [Wallpapers](wallpapers.md) · [Screenshots](screenshots.md) · [Desktop](desktop.md) · [Help](troubleshooting.md) · [Contribute](contributing.md)</sub></p>

# Keys

*Every shortcut, and how to change them.*

`Super` is the Windows key. Shortcuts are defined in `config/hypr/modules/binds.lua`.

## Apps

| Keys | Action |
| --- | --- |
| `Super` + `Q` | Open the terminal (kitty) |
| `Super` + `R` | Open the launcher (fuzzel) |
| `Super` + `E` | Open the file manager (dolphin) |
| `Super` + `Shift` + `V` | Clipboard history |

## Windows

| Keys | Action |
| --- | --- |
| `Super` + `C` | Close the window |
| `Super` + `V` | Float or tile the window |
| `Super` + `P` | Pseudo-tile (dwindle layout) |
| `Super` + `J` | Switch the split direction (dwindle layout) |
| `Super` + arrow keys | Move focus left, right, up, down |
| `Super` + left mouse drag | Move a window |
| `Super` + right mouse drag | Resize a window |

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
| `Super` + `L` | Lock the screen |
| `Super` + `M` | Exit Hyprland |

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
| Volume up, down | Change volume by 5% |
| Mute, mic mute | Toggle output or microphone |
| Brightness up, down | Change screen brightness by 5% |
| Play, pause, next, previous | Control the media player (playerctl) |

## Change a shortcut

Edit `config/hypr/modules/binds.lua` in the repository, then copy it to `~/.config/hypr/modules/` and run `hyprctl reload`. A shortcut is one line:

```lua
hl.bind(mainMod .. " + B", hl.dsp.exec_cmd("brave-browser"))
```

- `mainMod .. " + B"` means `Super` + `B`. Use a full name such as `"SHIFT + Print"` for keys without `Super`.
- `hl.dsp.exec_cmd("...")` runs a command. Other actions live under `hl.dsp.window` and `hl.dsp.focus`; look at the existing lines for examples.
- A third argument sets options, for example `{ locked = true, repeating = true }` makes a key work on the lock screen and repeat while held. The media keys use this.

To change which apps open, edit `config/hypr/modules/programs.lua` (terminal, file manager, launcher).

> [!NOTE]
> Hyprland 0.57 configuration is written in Lua. If you know the old `.conf` format, see [Contribute](contributing.md#the-lua-config-in-two-minutes).

---

<p align="center"><sub>← [Install](installation.md) &nbsp;·&nbsp; [Back to top](#top) &nbsp;·&nbsp; [Theming](theming.md) →</sub></p>
