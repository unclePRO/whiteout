<a id="top"></a>
<img alt="" src="images/strip-light.svg#gh-light-mode-only" width="100%">
<img alt="" src="images/strip-dark.svg#gh-dark-mode-only" width="100%">

<p align="center"><sub><b>WHITEOUT</b> &nbsp;/&nbsp; docs</sub></p>
<p align="center"><sub><a href="README.md">Docs</a> · <a href="installation.md">Install</a> · <a href="keybinds.md">Keys</a> · <a href="bar.md">Bar</a> · <a href="terminal.md">Terminal</a> · <a href="your-settings.md">Your settings</a> · <a href="theming.md">Theming</a> · <a href="wallpapers.md">Wallpapers</a> · <a href="screenshots.md">Screenshots</a> · <a href="lock-screen.md">Lock screen</a> · <a href="battery.md">Battery</a> · <a href="desktop.md">Desktop</a> · <a href="troubleshooting.md">Help</a> · <a href="contributing.md">Contribute</a></sub></p>

# Battery

*Longer battery life, sleep, CPU limits, and a way to see where the power goes.*

The biggest rule is built in: when nothing happens on the screen, Whiteout draws nothing, so the laptop's screen and processor can rest. It also sleeps on battery when nobody is there. Everything else on this page is optional and **off until you turn it on**.

## Save power on battery

```bash
whiteout-battery on
```

From then on it follows the charger and the [power mode](bar.md#right) by itself:

| Situation | Laptop screen | Glass |
| --- | --- | --- |
| On the charger | Highest refresh rate | Full liquid glass |
| On battery, performance mode | Highest refresh rate | Full liquid glass |
| On battery, balanced or saver mode | 60 Hz | Plain, cheaper blur |

The screen may blink for a moment when it switches. It helps most while things move, such as scrolling, typing and video. On a still screen it saves very little.

`whiteout-battery off` turns it off again, and `whiteout-battery status` shows what is active now.

## Another refresh rate

Nothing is tied to one kind of screen: the command reads which rates yours offers.

| Your screen | On battery |
| --- | --- |
| 120, 144, 165, 240 Hz or more | The slowest rate from 60 Hz up, nearly always 60 |
| No 60 Hz mode | The slowest one it has, for example 120 on a 240 Hz screen |
| Only 60 Hz | No change |
| External monitors | Never touched |

```bash
whiteout-battery hz 120     # the nearest rate your screen has
whiteout-battery hz auto    # back to the default
```

> [!NOTE]
> If your own `settings.lua` sets the laptop screen with `hl.monitor`, your line wins and the refresh rate does not change. See [Your settings](your-settings.md#other-things-people-change).

## Sleep

On battery, the computer sleeps after **10 minutes** without a touch, and locks the screen first. It waits while the charger is in, while music plays, and while [Keep awake](#keep-awake) is on. Change the time in `~/.config/hypr/user/idle.conf` with `$sleep_after`, in seconds; `0` means never ([how](lock-screen.md#idle)).

To see how good a sleep was, wake the computer and run:

```bash
whiteout-sleep
```

```
Sleeps by itself: on battery, after 10 min without input
Keep awake:       off

started       asleep        deep sleep   battery used
29 Dec 23:52  7 h 41 min    97%          4.6%  (0.6% per hour)
30 Dec 13:05  52 min        95%          0.7%  (0.8% per hour)

Good: deep sleep above 90% and about 1% per hour or less, over an hour or more.
```

| If you see | Then |
| --- | --- |
| Deep sleep far below 90% | Something keeps part of the laptop awake. Unplug USB devices and docks, turn Bluetooth off for one night, and compare |
| `unknown` | Your laptop does not count its deep sleep. The battery column still tells you enough |
| No line for a night | It did not sleep: the charger was in, music played, or Keep awake was on |

Wifi gone after sleep? See [Help](troubleshooting.md#wifi-or-bluetooth-disappear-after-suspend).

## Keep awake

For a long download, a talk or a recipe: open the battery menu and turn on **Keep awake**. The screen does not dim, lock or turn off, and the computer does not sleep. A small dot on the battery icon reminds you. It ends when you turn it off, log out or restart the bar.

<p align="center"><picture><source media="(prefers-color-scheme: dark)" srcset="images/keep-awake-black.webp"><img alt="Keep awake is on in the battery menu, with a dot on the battery icon" src="images/keep-awake-white.webp" width="296"></picture></p>

In a terminal, `whiteout-sleep hold` does the same until you press `Ctrl` + `C`.

## CPU limits

For a cooler, quieter laptop. These ask for your password.

| Command | What it does |
| --- | --- |
| `whiteout-battery turbo off` | Turns CPU boost off. `turbo on` turns it on |
| `whiteout-battery max 60` | Limits the CPU to 60% of its highest speed (20 to 100) |
| `whiteout-battery reset` | Full speed again |

The limits are gone after a restart, and changing the power mode can reset them too. They work with the usual Intel and AMD drivers; if yours has no such setting, the command says so.

## See where the power goes

A separate script measures the whole laptop. Run it from the repository folder, on battery:

```bash
bash extras/battery/check.sh
cat ~/battery-report.txt
```

Leave the laptop alone for about three minutes, until it says `Done`. It measures three times: normal, with the bar paused, and with Intel's `intel_lpmd` service stopped if you have it. The bar freezes for a minute; that is part of the test. Everything is put back at the end, also when you stop it with `Ctrl` + `C`.

| In the report | Meaning |
| --- | --- |
| `whole laptop` | Power in watts, and how many hours that gives from a full battery and from your charge limit |
| `processor chip` | The part of it that the processor uses |
| `deepest sleep` | How much of the time the processor and the whole system rested. More is better |
| `busiest programs` | What kept the processor awake. On a quiet desktop, nothing should be above a few percent |

The hours are for a laptop nobody touches, so real use gives fewer. For more detail, the script also uses `turbostat` when you have it (`sudo dnf install /usr/bin/turbostat`).

## More ideas

- **Brightness** counts more than most settings.
- **Quiet services.** A database or VPN that starts at boot also works on battery. The report shows it under `busiest programs`.
- **Fans.** Many laptops only offer the three power modes, not a fan curve. The report lists what yours has.
- **TLP** does a similar job to Fedora's `tuned`. Do not run both.

---

<p align="center"><sub>← <a href="lock-screen.md">Lock screen</a> &nbsp;·&nbsp; <a href="#top">Back to top</a> &nbsp;·&nbsp; <a href="desktop.md">Desktop</a> →</sub></p>
