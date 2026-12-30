<a id="top"></a>
<img alt="" src="images/strip-light.svg#gh-light-mode-only" width="100%">
<img alt="" src="images/strip-dark.svg#gh-dark-mode-only" width="100%">

<p align="center"><sub><b>WHITEOUT</b> &nbsp;/&nbsp; docs</sub></p>
<p align="center"><sub><a href="README.md">Docs</a> · <a href="installation.md">Install</a> · <a href="keybinds.md">Keys</a> · <a href="bar.md">Bar</a> · <a href="terminal.md">Terminal</a> · <a href="your-settings.md">Your settings</a> · <a href="theming.md">Theming</a> · <a href="wallpapers.md">Wallpapers</a> · <a href="screenshots.md">Screenshots</a> · <a href="lock-screen.md">Lock screen</a> · <a href="battery.md">Battery</a> · <a href="desktop.md">Desktop</a> · <a href="troubleshooting.md">Help</a> · <a href="contributing.md">Contribute</a></sub></p>

# Help

*Problems we have hit, and how to fix them.*

Find your symptom, run the fix. If nothing here helps, jump to [Reporting a problem](#reporting-a-problem).

## Hyprland shows an error bar after a reload

The message names the file and line. It is usually a typo in your own `~/.config/hypr/user/settings.lua` or `programs.lua`. Fix that line. If it is a file under `modules/`, put Whiteout's own files back from the repository folder:

```bash
bash install.sh --only config && hyprctl reload
```

Files you edited are saved under `~/.local/state/whiteout/backups/` first.

## Hyprland ignores my `hyprland.conf`

Hyprland 0.57 no longer reads `hyprland.conf`. Its configuration is `~/.config/hypr/hyprland.lua`. See [Contribute](contributing.md#the-lua-config-in-two-minutes).

## I am stuck on the lock screen

Press `Ctrl` + `Alt` + `F3`, log in, run `pkill -USR1 -x hyprlock`, then switch back to the desktop (`Ctrl` + `Alt` + `F1` to `F4`; one of them is your session). Your open work is still there.

## The lock screen has no frost

Run `whiteout-lock status`, then look at the record of the last lock:

```bash
cat ~/.local/state/whiteout/lock.log
```

| You see | What to do |
| --- | --- |
| `frost pictures  not drawn yet` | `whiteout-lock prepare`. If it says Pillow is missing: `sudo dnf install python3-pillow` |
| `idle signal  none yet` | hypridle is not running, or runs with old settings: `pkill hypridle; sleep 1; setsid -f hypridle` |
| In the log, `no input for` keeps going back to 0 | Something sends input by itself, such as a restless touchpad or mouse. Try with the mouse unplugged |
| Everything looks right | Wait. After `Super` + `L` the first ice takes about 30 seconds, and any touch starts it again |

## My picture is not on the lock screen

Lock and unlock once after you change it. If the simple figure stays:

```bash
ls -l ~/.face                  # is it there, and may you read it?
file -L ~/.face                # it must be an image, such as JPEG or PNG
rm -f ~/.local/state/whiteout/lock-avatar*   # makes it again at the next lock
```

HEIC photos from an iPhone do not work; save them as JPG first. See [Your picture](lock-screen.md#your-picture).

## The clock is missing on the lock screen for a moment

On a scaled screen, hyprlock can lose a text while it starts. Whiteout sends every text again after a few seconds, so it comes back by itself.

## The screen does not dim, lock or turn off by itself

An app can ask the system to stay awake, and a browser playing a video does. That is on purpose. If it happens without one, check that hypridle runs (`pgrep -a hypridle`) and start it with `setsid -f hypridle`.

## An app has the wrong colors

| App | What to do |
| --- | --- |
| Dolphin or another KDE app, after a mode switch | Close all its windows and open it again |
| Dolphin has mixed light and dark colors | `whiteout-theme render`, log out and back in, then open it again. The variables it needs are set at login |
| GTK apps look plain | `whiteout-apps status`. If the theme is missing: `sudo dnf install adw-gtk3-theme`, then `whiteout-theme render` |
| KDE Plasma or GNOME looks like Whiteout | Run `whiteout-apps off` there, and please [report it](#reporting-a-problem) |

## `whiteout-theme: command not found`

`~/.local/bin` is not on your path, or the install was skipped. Run `ls ~/.local/bin/whiteout-*`. If the files exist, log out and back in; if not, run `bash install.sh --only commands`.

## Check everything at once

```bash
whiteout-doctor            # full report
whiteout-doctor --brief    # only problems and a summary
```

It checks the Fedora version, packages, commands, config files, the running services and the theme, and says what to fix.

## The bar is missing, or an icon is blank

Start the bar in a terminal to see what it complains about:

```bash
pkill quickshell; quickshell -c whiteout
```

(To read the log of a bar that is already running, use `quickshell log -c whiteout`.)

| You see | What it means and what to do |
| --- | --- |
| Nothing starts, `no such config` | The bar is not installed. Run `bash install.sh --only config` |
| `TypeError` or `ReferenceError` in the log | A bug. Please [report it](#reporting-a-problem) with those lines |
| A warning that Quickshell was built against another Qt version | Usually harmless. If the bar crashes, run `sudo dnf upgrade --refresh quickshell` |
| Warnings with `overrides a member`, or `Failed to register with host portal` | Harmless, not from Whiteout |
| No Bluetooth, battery or brightness icon | Hidden on purpose when there is no Bluetooth adapter, battery or backlight |
| The processor chip never changes color | Normal on a quiet computer: it starts to warm at 30% CPU load. If it stays calm under heavy load, the temperature sensor may be missing. Run `cat $(~/.local/bin/whiteout-cpu-temp)`; if that prints nothing, report your `cat /sys/class/hwmon/hwmon*/name` |
| Nothing shimmers through the bar | Hyprland's blur is off, or the layer rule did not load. Run `hyprctl reload` |
| A tray app has a letter instead of an icon | The app's icon could not be loaded. The app still works |

Quickshell restarts at login. To restart it by hand: `pkill quickshell; quickshell -c whiteout &`.

## The network icon or menu is wrong

The bar shows a cable when one is connected, also while Wi-Fi is on. Compare it with what the system says:

```bash
nmcli device status
```

| You see | What to do |
| --- | --- |
| The cable is `connected` there, but the bar shows Wi-Fi | Update Whiteout and restart the bar. Quickshell builds from before April 2026 do not know cables, so older versions of the bar missed them |
| `unmanaged` | NetworkManager does not control this device, so the bar leaves it out |
| `unavailable` | No cable, or the adapter gets no signal |
| A new Wi-Fi network does not connect | Usually a wrong password. Try it in a terminal, which shows the error: `nmcli --ask device wifi connect "NAME"` |

## No sound

Check the output device and volume:

```bash
wpctl status
wpctl set-mute @DEFAULT_AUDIO_SINK@ 0
wpctl set-volume @DEFAULT_AUDIO_SINK@ 70%
```

If the wrong device is the default, open `pavucontrol` and pick the right one under Output Devices.

## Brave or Chrome lost all my logins

**Cause.** Chromium-based browsers keep their encryption key in a different place depending on the desktop. Under KDE they use KWallet; under Hyprland they pick another store, cannot decrypt the old cookies, and you are logged out.

**Fix.** Tell the browser to use KWallet. For Brave:

```bash
mkdir -p ~/.local/share/applications
cp /usr/share/applications/brave-browser.desktop ~/.local/share/applications/
sed -i -E 's|^(Exec=[^ ]+)|\1 --password-store=kwallet6|' ~/.local/share/applications/brave-browser.desktop
grep ^Exec ~/.local/share/applications/brave-browser.desktop
```

Run the `sed` line only once. Other Chromium browsers work the same way with their own `.desktop` file. Passwords saved in the browser usually survive; login cookies may need one fresh sign-in.

> [!WARNING]
> Do not click "reset sync" in Brave to fix this. It removes the sync data on the server.

## KWallet asks for a password at every login

KWallet can unlock by itself with your login password. For that:

- The wallet is named `kdewallet` and its password is **exactly your login password**. Change it in `kwalletmanager6` (Change Password).
- You log in by typing your password. **Auto-login cannot unlock it.**
- The unlock helper runs at login. Whiteout starts it in `modules/autostart.lua`.
- The login manager loads the KWallet module. Check:

```bash
grep -ril kwallet /etc/pam.d /usr/lib/pam.d
journalctl -b | grep -iE "pam_kwallet|kwalletd6" | tail
```

Make a copy before changing the wallet: `cp -a ~/.local/share/kwalletd ~/kwalletd-backup`. A wrong password does not delete the wallet.

## File pickers or screen sharing do not work

Check the services:

```bash
systemctl --user is-active graphical-session.target xdg-desktop-portal
```

If `graphical-session.target` says `inactive`, the portal cannot start ("dependency failed"). Whiteout starts the target at login. To start it now:

```bash
mkdir -p ~/.config/systemd/user
cp config/systemd/user/whiteout-session.target ~/.config/systemd/user/
systemctl --user daemon-reload
systemctl --user start whiteout-session.target
```

Also make sure `xdg-desktop-portal-hyprland` and `xdg-desktop-portal-gtk` are installed.

## Notifications do not appear

The bar shows notifications, and only one program can own them at a time. Find out who does:

```bash
busctl --user status org.freedesktop.Notifications | grep -E "^(PID|Comm)"
```

| It says | Do this |
| --- | --- |
| `quickshell` | The bar owns them, which is right. Check that the bar is running and do-not-disturb is off (the bell icon has a slash when it is on) |
| `mako`, `dunst`, `plasma` or anything else | Stop that program, and stop it from starting under Hyprland. For mako: `pkill mako`, then `sudo dnf remove mako` and delete `~/.config/mako` |
| Nothing | The bar is not running. Start it (see above) |

Then test with `notify-send "Hello" "test"`.

## The terminal has no cracked ice

Run `whiteout-ice status`. It tells you the mode, the power profile and whether the ice is on.

| It says | Do this |
| --- | --- |
| `ice is off (battery saver)` | Intended: the saver power mode turns the ice off. Choose balanced in the bar's battery menu |
| Pillow is missing (also in `whiteout-doctor`) | `sudo dnf install python3-pillow`, then `bash install.sh --only theme` |
| `ice is on`, but still nothing | `grep -E "include\|background_image" ~/.config/kitty/kitty.conf ~/.local/state/whiteout/kitty-colors.conf`. Make sure `kitty.conf` includes both Whiteout files and has no `background_image none` of your own. Open the terminal with `Super` + `Q`; a kitty started another way (a launcher entry, `kitty` in a shell) gets the stored picture instead of its own |

The cracks are too strong or cover your text? Lower `strength` and `sheen` in `glass.ice` (see [Terminal](terminal.md#make-it-quieter-or-stronger)).

## The prompt shows boxes, or is not there

- **Boxes instead of icons:** kitty draws the icons from its built-in symbols. If you changed `font_family` to a font that replaces them, or run another terminal, set `WHITEOUT_PROMPT_PLAIN=1` in `~/.bashrc` above the Whiteout line.
- **Your old prompt appears:** the prompt loads only in kitty (`TERM=xterm-kitty`) and only in a new window. Check that `~/.bashrc` has the line ending in `# whiteout prompt`; `whiteout-doctor` checks it too. If another tool in `.bashrc` (starship, oh-my-posh) sets `PS1` after it, move the Whiteout line to the end.
- **Remove it:** delete that line, or `bash install.sh --uninstall`.

## The screen does not freeze for a screenshot

The freeze is drawn by the bar, so the bar must be running (`pgrep quickshell`) and `python3-pillow` installed. Without them the screenshot is still taken, just without freezing. If the screen stays frozen, it lets go by itself after two minutes; or restart the bar: `pkill quickshell; quickshell -c whiteout &`.

## The volume popup does not show

The popup is drawn by the bar. Start the bar if it is not running. Test it by hand: `whiteout-osd volume up`. If the volume changes but no popup appears, restart the bar.

## The power menu does not open

It is drawn by the bar. Without the bar a plain list opens instead. If nothing opens at all, run `whiteout-power` in a terminal and read `quickshell log -c whiteout | tail -n 20`.

## My changes to Hyprland are gone after an update

Updates replace the files in `~/.config/hypr/modules/`. Your version is saved: `find ~/.local/state/whiteout/backups -path '*edited*'`. Copy your lines into `~/.config/hypr/user/settings.lua`, where they stay (see [Your settings](your-settings.md)).

## The Hyprland mascot flashes during a mode switch

`force_default_wallpaper` in `modules/look.lua` must be `0`. Run `bash install.sh --only config`, then `hyprctl reload`.

## The cursor size did not change

Environment variables only apply at login. Use the live commands in [Desktop](desktop.md#cursor).

## `Super` + `W` does nothing

There is no file chooser. Run `whiteout-wallpaper check`; if it reports `NONE`, run `sudo dnf install zenity`.

## The wallpaper does not change

```bash
pgrep -a hyprpaper
whiteout-wallpaper apply
```

If it prints `could not reach hyprpaper`, check that hyprpaper is installed (`sudo dnf install hyprpaper`) and that you are running this inside a Hyprland session.

## Window borders do not change color after a switch

```bash
ls ~/.config/hypr/whiteout-colors.lua
whiteout-theme render
hyprctl reload
```

If the file is missing, run `whiteout-theme black` or `white` once. If the file exists and the borders still do not follow the mode after a switch, please report it.

## The battery drains fast

Run the check on the [Battery](battery.md#see-where-the-power-goes) page. It shows the power use and the programs behind it.

| You see | What to do |
| --- | --- |
| `NOT MEASURED` | The charger is plugged in. Unplug it, wait a minute and run it again |
| `quickshell` or `Hyprland` at the top, on a still screen | The bar keeps redrawing. Update Whiteout; if it stays, please [report it](#reporting-a-problem) with the report |
| `setroubleshootd` at the top | SELinux keeps blocking something. See what: `sudo journalctl -t setroubleshoot --since "1 hour ago"` |
| Another program at the top | Close it, or stop its service from starting at boot |

## The refresh rate does not follow the charger

Run `whiteout-battery status`.

| You see | What to do |
| --- | --- |
| `Battery savings: off` | `whiteout-battery on` |
| `performance mode` | Intended: performance keeps full speed on battery. Choose balanced in the bar's battery menu |
| `Active now: light glass`, without a screen | Your screen has only one rate, or you chose its highest one. `whiteout-battery hz auto` goes back to the default |
| The right rate, but `hyprctl monitors` shows another | Your own `settings.lua` sets this screen, and it wins |
| `Active now: nothing`, on battery in balanced mode | The bar reports the change, so it must be running: see [The bar is missing](#the-bar-is-missing-or-an-icon-is-blank) |

## Wifi or Bluetooth disappear after suspend

Some laptops with a Realtek RTL8852BE card lose wifi and Bluetooth after waking from sleep, until a reboot. This is not caused by Whiteout, but Whiteout does put the computer to sleep on battery after 10 minutes. Until your wifi survives it, set `$sleep_after = 0` in `~/.config/hypr/user/idle.conf` ([how](lock-screen.md#idle)).

The author of Whiteout had the same problem and wrote a small separate tool for it: [wifi-suspend-fix](https://github.com/unclePRO/wifi-suspend-fix). It has a check that tells you whether it can help on your laptop, and an uninstaller. Whiteout does not install it for you.

## Reporting a problem

Not sure it is a bug? Ask in [Discussions](https://github.com/unclePRO/whiteout/discussions). For a bug, open an [issue](https://github.com/unclePRO/whiteout/issues) with the output of:

```bash
whiteout-doctor
rpm -q quickshell hyprland
quickshell log -c whiteout | tail -n 40
journalctl --user -b --no-pager | tail -n 40
```

Add what you pressed and what you expected. A screenshot helps. The logs can hold names of your files, networks and programs, so read them before you post.

---

<p align="center"><sub>← <a href="desktop.md">Desktop</a> &nbsp;·&nbsp; <a href="#top">Back to top</a> &nbsp;·&nbsp; <a href="contributing.md">Contribute</a> →</sub></p>