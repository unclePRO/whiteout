<a id="top"></a>
<img alt="" src="images/strip-light.svg#gh-light-mode-only" width="100%">
<img alt="" src="images/strip-dark.svg#gh-dark-mode-only" width="100%">

<p align="center"><sub><b>WHITEOUT</b> &nbsp;/&nbsp; docs</sub></p>
<p align="center"><sub><a href="README.md">Docs</a> · <a href="installation.md">Install</a> · <a href="keybinds.md">Keys</a> · <a href="bar.md">Bar</a> · <a href="terminal.md">Terminal</a> · <a href="your-settings.md">Your settings</a> · <a href="theming.md">Theming</a> · <a href="wallpapers.md">Wallpapers</a> · <a href="screenshots.md">Screenshots</a> · <a href="lock-screen.md">Lock screen</a> · <a href="battery.md">Battery</a> · <a href="desktop.md">Desktop</a> · <a href="troubleshooting.md">Help</a> · <a href="contributing.md">Contribute</a></sub></p>

# Lock screen

*Frost that slowly closes in until the screen turns off, and the timers behind it.*

`Super` + `L` locks the screen. So does the apps menu in the bar, five minutes without input, and going to sleep.

The layout follows KDE Plasma: the clock and date, then your picture, your name and a password box, on your softly blurred wallpaper of the current mode. The song that is playing is at the bottom left, the battery at the bottom right. Your open windows are never shown.

<p align="center"><picture><source media="(prefers-color-scheme: dark)" srcset="images/lock-screen-black.webp"><img alt="Frost grows from the edges, the screen gets dark, and everything melts away again" src="images/lock-screen-white.webp" width="800"></picture></p>
<p align="center"><sub>Seven minutes in six seconds.</sub></p>

> [!WARNING]
> **The way back in, if you are ever stuck:** press `Ctrl` + `Alt` + `F3`, log in, and run `pkill -USR1 -x hyprlock`. Then go back to the desktop, which is on one of `Ctrl` + `Alt` + `F1` to `F4`. Your open work is still there.

## The frost

Ice grows in from the edges, closes around the clock, and ends in black about two seconds before the screen turns off. Its speed comes from the screen-off time, so there is only one number to set (see [Idle](#idle)).

| Situation | What the frost does |
| --- | --- |
| You press `Super` + `L` and leave | Takes the whole screen-off time, 7 minutes. The first ice shows at the edges after about 30 seconds |
| The screen locks by itself after 5 minutes | Takes what is left, 2 minutes |
| You touch a key, the mouse or the touchpad | Melts in one smooth motion of under a second, then starts again. It can take up to a second to begin, because hyprlock looks for a new picture once a second |
| Music or a video keeps the screen on | Still grows and ends in black, but the screen stays on and the clock stays visible |

## Your picture

If you chose a picture in the user settings of KDE or GNOME, it is used. To set or change it yourself, copy a photo to `~/.face`:

```bash
cp ~/Pictures/me.jpg ~/.face
```

It shows at the next lock. JPG and PNG work, in any size; the middle is cut out as a circle, so a square photo with your face in the center looks best.

| | |
| --- | --- |
| Which one is used | The first of `~/.face`, `~/.face.icon`, and the one from the KDE or GNOME settings |
| No picture | A simple figure in the colors of the mode |
| Remove yours | `rm ~/.face` |
| Your name | The full name of your account, or the login name if there is none. Change it with `sudo usermod -c "Your Name" $USER` |

## The password box

| It shows | Meaning |
| --- | --- |
| "Password", thin pale edge | Ready |
| Dots | Typing |
| Accent-colored edge | Checking the password |
| Red edge, "Wrong password" | Try again |
| "Caps Lock is on" below it | Caps Lock is on |

<p align="center"><picture><source media="(prefers-color-scheme: dark)" srcset="images/password-box-black.webp"><img alt="The password box when it is ready, while typing, and after a wrong password" src="images/password-box-white.webp" width="760"></picture></p>

There are no buttons, because the mouse pointer is hidden on the lock screen. To sleep, use the [power menu](desktop.md#power-menu) before you lock; it locks the screen by itself.

## Idle

**hypridle** watches for inactivity. Set your own times in `~/.config/hypr/user/idle.conf`.

| After | What happens |
| --- | --- |
| 2.5 minutes | The screen dims to half of its current brightness. It comes back when you touch something |
| 5 minutes | The screen locks |
| 7 minutes | The screen turns off. It wakes when you touch something |
| 10 minutes | The computer sleeps, on battery only. See [Sleep](battery.md#sleep) |

Remove the `#` in front of a line to use it. The numbers are seconds. Then restart hypridle:

```bash
pkill hypridle; sleep 1; setsid -f hypridle
```

The **Keep awake** switch in the bar's [battery menu](battery.md#keep-awake) stops all of these until you turn it off. To sleep now, press `Super` + `Escape`, then `S`.

## Commands

| Command | What it does |
| --- | --- |
| `whiteout-lock` | Lock now |
| `whiteout-lock status` | Mode, wallpaper, whether the frost is drawn, how long it takes |
| `whiteout-lock prepare` | Draw the frost for the current mode and wallpaper now |
| `whiteout-lock preview --at 0.6 --out frost.png` | Save one picture of the frost to look at, without locking (`0` is clear, `1` is dark) |

`~/.local/state/whiteout/lock.log` holds a short record of the last lock.

## How it works

**hyprlock** does the locking and checks your password. `whiteout-lock` only hands it pictures and small texts.

- The frost is 60 pictures, drawn in the background at the lowest priority when you switch mode or change the wallpaper. They are kept in `~/.cache/whiteout/lock`, roughly 50 to 100 MB for each mode.
- While the screen is locked, `whiteout-lock` works out how far the frost should be and hyprlock blends from one picture to the next.
- If `whiteout-lock` stops, the screen **stays locked** with the last picture. If hyprlock crashes, it is started again and the screen stays locked meanwhile.
- Your picture is made ready in `~/.local/state/whiteout/lock-avatar.png`, again only when it or the mode changes.
- Without `python3-pillow` there is no frost and no picture of you, but locking works the same.

## Change the look

The layout (clock, picture, texts, positions, password box) is `themes/templates/hyprlock-config.tpl`. It is generated into `~/.config/hypr/hyprlock.conf`, so change the template, not the result. Colors come from the `bar` block of the [palettes](theming.md#the-palettes).

The frost itself is set at the top of `bin/whiteout-lock`, in `STYLE`: `light` is the brightness your wallpaper is brought to (0 to 255), `toned` is how strongly it is tinted, `fog` and `ferns` are how strong the haze and the ice crystals are. Look at a change with `whiteout-lock preview`.

If the frost does not appear, see [Help](troubleshooting.md#the-lock-screen-has-no-frost).

---

<p align="center"><sub>← <a href="screenshots.md">Screenshots</a> &nbsp;·&nbsp; <a href="#top">Back to top</a> &nbsp;·&nbsp; <a href="battery.md">Battery</a> →</sub></p>
