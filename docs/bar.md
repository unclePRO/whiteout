<a id="top"></a>
<img alt="" src="images/strip-light.svg#gh-light-mode-only" width="100%">
<img alt="" src="images/strip-dark.svg#gh-dark-mode-only" width="100%">

<p align="center"><sub><b>WHITEOUT</b> &nbsp;/&nbsp; docs</sub></p>
<p align="center"><sub><a href="README.md">Docs</a> · <a href="installation.md">Install</a> · <a href="keybinds.md">Keys</a> · <a href="bar.md">Bar</a> · <a href="terminal.md">Terminal</a> · <a href="your-settings.md">Your settings</a> · <a href="theming.md">Theming</a> · <a href="wallpapers.md">Wallpapers</a> · <a href="screenshots.md">Screenshots</a> · <a href="lock-screen.md">Lock screen</a> · <a href="battery.md">Battery</a> · <a href="desktop.md">Desktop</a> · <a href="troubleshooting.md">Help</a> · <a href="contributing.md">Contribute</a></sub></p>

# Bar

*The top bar, and everything in its dropdowns.*

The bar is a thin strip along the top of the screen, drawn by [Quickshell](https://quickshell.org). It is a pane of tinted ice: deep glacier blue with pale text in white mode, near-black with green in black mode, slightly see-through in both, with a thin bright lower edge and a soft shadow. It is 30 pixels high. It follows the current mode and recolors the moment you switch.

<p align="center"><picture><source media="(prefers-color-scheme: dark)" srcset="images/bar-black.webp"><img alt="The bar from left to right: apps menu, workspaces, song, clock, then tray, processor, network, Bluetooth, sound, battery, mode switch and notifications" src="images/bar-white.webp" width="834"></picture></p>

The bar lives in `config/quickshell/whiteout/`. Its settings are described at the end of this page.

## Left

| Part | What it does |
| --- | --- |
| Penguin | Opens the apps menu: launcher, wallpaper picker, screenshot, lock, and the [power menu](desktop.md#power-menu) |
| Workspaces | Click a number to go to that workspace. The one you are on is in the accent color |
| Song | Cover, title and artist of what is playing. See [The song](#the-song) |

<p align="center"><picture><source media="(prefers-color-scheme: dark)" srcset="images/apps-menu-black.webp"><img alt="The apps menu under the penguin" src="images/apps-menu-white.webp" width="214"></picture></p>

### The song

It appears when something plays and is gone when nothing does. After a pause it stays for 20 seconds, so you can press play again. It works with every player that supports MPRIS, such as Spotify, mpv or a browser tab.

<p align="center"><picture><source media="(prefers-color-scheme: dark)" srcset="images/song-black.webp"><img alt="The three buttons in the bar and the open song card below them" src="images/song-white.webp" width="400"></picture></p>

| Do this | What happens |
| --- | --- |
| Hover it | The words make room for three buttons: previous, play / pause, next |
| Click the empty space left or right of the buttons | A card opens with the cover, the time and a progress bar. Click or drag on the progress bar to jump |
| Click there again, or anywhere else | The card closes. A click outside only closes it; click once more to reach the window below |

## Center

A two-line clock: the time in 24-hour format, and the day and date below it. Click it for the calendar.

<p align="center"><picture><source media="(prefers-color-scheme: dark)" srcset="images/calendar-black.webp"><img alt="The calendar with today's events" src="images/calendar-white.webp" width="372"></picture></p>

- Pick a day, move between months with the arrows, press **Today** to come back. A dot under a day means it has events.
- To add an event, type a title, optionally a time (`18:30`), and press `Enter` or the **+** button. Leave the time empty for an all-day event.
- Hover an event and press the bin to delete it.
- An event with a time sends a notification when it is due. Events are saved in `~/.local/state/whiteout/events.json`.

## Right

Click an icon to open its dropdown. Click away to close it.

| Icon | Click | Other actions |
| --- | --- | --- |
| Chevron (tray) | Background apps such as Steam, OBS or Discord. Left-click an icon to open the app, right-click for its menu | A dot appears when an app wants your attention |
| Processor chip | Nothing to click: hover it for CPU load, memory and temperature | The chip turns yellow, then red, as things heat up ([limits](#the-processor-chip)) |
| Network | Wi-Fi switch, wired connections, and the 8 strongest networks. Click a network to connect or disconnect; a new secured one asks for its password in the menu | One icon for the connection in use: a cable when one is connected (also with Wi-Fi on), else Wi-Fi with its signal, else offline |
| Bluetooth | On/off switch and your paired devices, connected ones first, with their battery. Click a device to connect or disconnect; hover it for a bin that forgets it. **Add device** looks for nearby devices and pairs the one you click | Scans only while the Add device view is open. Hidden when there is no adapter |
| Sound | Output and microphone sliders, and the media player's previous, play/pause and next | Mouse wheel changes volume by 5%. Right-click mutes |
| Battery | Percent, state, time left, health, a brightness slider and three power-mode buttons, each just an icon: leaf (saver), scale (balanced), gauge (performance). Saver also turns the [glass](terminal.md#glass-and-cracks) into a plain blur. **Keep awake** stops the dimming, the lock and sleep. More in [Battery](battery.md) | Hidden on a desktop PC. Turns red at 15% or less. A small dot means Keep awake is on |
| Sun / moon | Switches between white and black mode | Same as `Super` + `Shift` + `T` |
| Bell | Notification history, do-not-disturb and Clear all | Right-click toggles do-not-disturb. A badge counts unread notifications |

| Network | Bluetooth | Add device |
| :---: | :---: | :---: |
| <picture><source media="(prefers-color-scheme: dark)" srcset="images/network-black.webp"><img alt="The network menu with nearby networks" src="images/network-white.webp" width="270"></picture> | <picture><source media="(prefers-color-scheme: dark)" srcset="images/bluetooth-black.webp"><img alt="The Bluetooth menu with paired devices" src="images/bluetooth-white.webp" width="270"></picture> | <picture><source media="(prefers-color-scheme: dark)" srcset="images/bluetooth-add-black.webp"><img alt="Nearby devices that can be paired" src="images/bluetooth-add-white.webp" width="270"></picture> |
| **Sound** | **Battery** | **Tray** |
| <picture><source media="(prefers-color-scheme: dark)" srcset="images/sound-black.webp"><img alt="The sound menu with speaker, microphone and player" src="images/sound-white.webp" width="270"></picture> | <picture><source media="(prefers-color-scheme: dark)" srcset="images/battery-black.webp"><img alt="The battery menu with brightness, power mode and keep awake" src="images/battery-white.webp" width="246"></picture> | <picture><source media="(prefers-color-scheme: dark)" srcset="images/tray-black.webp"><img alt="The tray with four background apps" src="images/tray-white.webp" width="230"></picture> |

## The processor chip

The chip is one icon for the whole machine. It shows the worst of three readings:

| Reading | Starts to warm at | Yellow at | Red at |
| --- | --- | --- | --- |
| CPU load | 30% | 50% | 90% |
| Memory | 70% | 80% | 90% |
| Temperature | 70 °C | 85 °C | 95 °C |

<p align="center"><picture><source media="(prefers-color-scheme: dark)" srcset="images/processor-black.webp"><img alt="Processor load, memory and temperature under the chip" src="images/processor-white.webp" width="236"></picture></p>

The chip looks every 4 seconds, and more often while you hover it. Below those limits its color does not change at all, which saves battery.

The temperature limits are higher than you might expect. Modern laptop processors are rated for around 100 °C and often sit in the 80s under heavy load, so 80 °C is normal work, not a problem. Change the limits at the top of `CpuButton.qml` (`cpuWarn`, `cpuCrit`, `ramWarn`, `ramCrit`, `tempWarn`, `tempCrit`).

## Notifications

Whiteout's bar is the notification daemon, so there is no separate program such as mako.

| Popups | The bell |
| :---: | :---: |
| <picture><source media="(prefers-color-scheme: dark)" srcset="images/popups-black.webp"><img alt="Three notification popups below the bar" src="images/popups-white.webp" width="376"></picture> | <picture><source media="(prefers-color-scheme: dark)" srcset="images/notifications-black.webp"><img alt="The notification history with do not disturb and clear all" src="images/notifications-white.webp" width="376"></picture> |

- Popups appear in the top-right corner under the bar, slide in, and hide after about 6 seconds. Hover a popup to keep it open.
- Urgent notifications get a red border and stay until you close them.
- Action buttons in a notification work. Clicking the card runs its default action.
- With do-not-disturb on, only urgent notifications show. Everything is still saved in the bell's history.

```bash
notify-send "Hello" "A test notification"
notify-send -u critical "Urgent" "Stays until dismissed"
```

## Volume and brightness popup

Pressing a volume, microphone or brightness key shows a small popup with a bar, an icon and the new value, centered near the bottom of the screen, and it fades after about a second and a half. It is drawn by the bar, so it also appears above fullscreen windows.

<p align="center"><picture><source media="(prefers-color-scheme: dark)" srcset="images/volume-black.webp"><img alt="The volume popup" src="images/volume-white.webp" width="400"></picture></p>

The keys call `whiteout-osd`, which changes the value and tells the bar what to show:

```bash
whiteout-osd volume up        # up, down or mute (5% a step)
whiteout-osd mic mute
whiteout-osd brightness down  # up or down (5% a step)
```

## Brightness

The brightness slider is in the battery dropdown and uses `brightnessctl`. It is hidden on a computer without a backlight.

## Settings

| Setting | Where |
| --- | --- |
| Bar height, fonts, colors | `Theme.qml`, which reads the generated colors. Edit the palette, not the file (see [Theming](theming.md)) |
| Bar opacity, edge and shadow | `shell` block in `themes/white.json` and `themes/black.json` |
| The bar's own colors | `bar` block in the same files. Dropdowns use the normal palette |
| Apps menu entries | `LogoButton.qml` |
| The logo | `rockhopper` and `rockhopperGlow` in `Icon.qml` |
| The song: width, time it stays after a pause | `NowPlaying.qml` (`fullWidth`, `pauseStay`) |
| Processor chip look and limits | `CpuButton.qml` |
| Notification time on screen | `NotificationPopups.qml` |

After editing, install and restart the bar:

```bash
bash install.sh --only config
pkill quickshell; quickshell -c whiteout &
```

If a part of the bar is missing or blank, see [Help](troubleshooting.md#the-bar-is-missing-or-an-icon-is-blank).

---

<p align="center"><sub>← <a href="keybinds.md">Keys</a> &nbsp;·&nbsp; <a href="#top">Back to top</a> &nbsp;·&nbsp; <a href="terminal.md">Terminal</a> →</sub></p>