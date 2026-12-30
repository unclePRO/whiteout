<a id="top"></a>
<img alt="" src="images/strip-light.svg#gh-light-mode-only" width="100%">
<img alt="" src="images/strip-dark.svg#gh-dark-mode-only" width="100%">

<p align="center"><sub><b>WHITEOUT</b> &nbsp;/&nbsp; docs</sub></p>
<p align="center"><sub><a href="README.md">Docs</a> · <a href="installation.md">Install</a> · <a href="keybinds.md">Keys</a> · <a href="bar.md">Bar</a> · <a href="terminal.md">Terminal</a> · <a href="your-settings.md">Your settings</a> · <a href="theming.md">Theming</a> · <a href="wallpapers.md">Wallpapers</a> · <a href="screenshots.md">Screenshots</a> · <a href="lock-screen.md">Lock screen</a> · <a href="battery.md">Battery</a> · <a href="desktop.md">Desktop</a> · <a href="troubleshooting.md">Help</a> · <a href="contributing.md">Contribute</a></sub></p>

# Install

*Set up Whiteout on Fedora 44 or 45 with one command.*

## Requirements

| | |
| --- | --- |
| OS | Fedora 44 or 45 |
| Compositor | Hyprland 0.57 or newer, from the `nett00n/hyprland` COPR (the installer enables it for you) |
| Bar | Quickshell, installed for you. A build from February 2026 or newer |
| Login | Any login manager that lists a Hyprland session. Do not use auto-login (see [Help](troubleshooting.md#kwallet-asks-for-a-password-at-every-login)). |
| Config format | Hyprland 0.57 reads only `hyprland.lua`. It no longer reads `hyprland.conf`. |

> [!WARNING]
> If you can, try Whiteout in a Fedora virtual machine first, not on the computer you rely on. The installer backs up what it replaces, but a VM costs nothing.

## Install

```bash
git clone https://github.com/unclepro/whiteout.git
cd whiteout
bash install.sh --dry-run    # shows what would happen, changes nothing
bash install.sh              # installs; asks before using sudo
```

Always start it with `bash`. If the repository sits on a partition shared with Windows, the executable bit is lost and `./install.sh` fails.

When it finishes, log out, choose **Hyprland** on the login screen, and sign in with your password. An empty desktop with the bar on top greets you:

<p align="center"><picture><source media="(prefers-color-scheme: dark)" srcset="images/desktop-black.webp"><img alt="The empty desktop with the bar at the top" src="images/desktop-white.webp" width="800"></picture></p>

Press `Super` + `Q` for a terminal and `Super` + `Shift` + `T` to switch the mode; the other shortcuts are in [Keys](keybinds.md). Then check that everything is in place:

```bash
whiteout-doctor
```

> [!TIP]
> If something looks wrong, open [Help](troubleshooting.md) before changing anything. Most first-run problems are covered there.

## What the installer does

It runs these steps in order. Each one is safe to run again.

| Step | What it does |
| --- | --- |
| `preflight` | Checks your Fedora version, Python, the COPR and which packages are missing |
| `packages` | Enables the COPR and installs the packages (asks first) |
| `commands` | Installs the `whiteout-*` commands into `~/.local/bin` |
| `wallpapers` | Creates `~/Pictures/Wallpapers` and `~/Pictures/Screenshots`, and adds the default wallpapers if you have no images there |
| `fonts` | Installs the bar's number font for you (the terminal's font, JetBrains Mono, comes from the package list) |
| `config` | Copies the Hyprland and Quickshell configuration, and creates the files for [your own settings](your-settings.md) if they are missing |
| `session` | Installs the systemd target that the desktop portals need |
| `terminal` | Makes kitty read the Whiteout settings and theme colors, and adds the [prompt](terminal.md#the-prompt) line to `~/.bashrc` (skip it with `WHITEOUT_NO_PROMPT=1`) |
| `theme` | Renders the colors for the first time |
| `settings` | Sets the cursor size for GTK apps |
| `browsers` | Keeps Chromium browsers logged in if you come from KDE |
| `finish` | Runs `whiteout-doctor` and shows what to do next |

## Options

| Option | Meaning |
| --- | --- |
| `-n`, `--dry-run` | Show what would happen; change nothing |
| `-y`, `--yes` | Do not ask questions (answers yes) |
| `--mode white` or `--mode black` | Start in this mode (default: keep the current one) |
| `--minimal` | Skip the optional packages (the file manager, the volume mixer and fastfetch) |
| `--no-packages` | Do not install packages; no sudo needed |
| `--config-only` | Only copy files: no packages, desktop settings or browser changes |
| `--skip LIST` | Skip steps, for example `--skip browsers,settings` |
| `--only LIST` | Run only these steps, for example `--only config,theme` |
| `--dev` | Run the commands straight from the repository folder (for development) |
| `--force` | Try a Fedora version that is not supported |
| `--uninstall` | Remove what was installed and restore your files |

## What Whiteout puts on your system

| Where | What |
| --- | --- |
| `~/.config/hypr/` | `hyprland.lua`, `modules/`, `hypridle.conf`, `hyprpaper.conf`, plus the generated `whiteout-colors.lua` and `hyprlock.conf` |
| `~/.config/hypr/user/` | [Your own settings](your-settings.md). Created once, never changed by an update |
| `~/.config/quickshell/whiteout/` | The bar and the notification popups |
| `~/.config/systemd/user/whiteout-session.target` | The session target that the desktop portals need |
| `~/.local/bin/` | The `whiteout-*` commands |
| `~/.local/share/whiteout/` | The scripts, themes, ice pictures (`assets/glass`) and prompt (`shell/`) the commands run from |
| `~/.local/share/fonts/whiteout/` | The bar's number font |
| `~/.config/kitty/` | `whiteout.conf`, and two `include` lines added to your `kitty.conf` |
| `~/.bashrc` | One line that loads the prompt in kitty. Removed by `--uninstall` |
| `~/.cache/whiteout/` | The ice pictures for your terminals and the frost for the lock screen (up to about 200 MB). Only a cache; `--uninstall` removes it |
| `~/.local/share/themes/Whiteout-*` | The GTK colors of the two modes |
| `~/.config/gtk-4.0/gtk.css` | One line that loads the colors, only while you are in Hyprland |
| `~/.config/autostart/whiteout-apps-off.desktop` | Puts your own app settings back when you log in to another desktop |
| `~/.local/state/whiteout/` | The current mode, the generated colors, your wallpaper for each mode, the install record and backups |
| `~/Pictures/Wallpapers/` | Your wallpapers |
| `~/Pictures/Screenshots/` | Your screenshots |

## Update

```bash
cd whiteout
git pull
bash install.sh
```

Before the installer replaces a file you edited, it saves your version under `~/.local/state/whiteout/backups/`. So put your own Hyprland changes in [`~/.config/hypr/user/`](your-settings.md): updates never touch that folder.

## Undo

```bash
bash install.sh --uninstall
```

This removes what the installer created, restores the files it replaced, and puts the desktop settings back. It never removes packages. It prints the `sudo dnf remove ...` command instead, so you decide. Your wallpapers and screenshots stay where they are. It is safe to run again if it was interrupted.

## Packages

The installer reads the lists in `packages/`:

| List | Contents |
| --- | --- |
| `copr.list` | Hyprland, hyprlock, hypridle, hyprpaper, the polkit agent, the portal, satty and Quickshell, from the COPR |
| `fedora.list` | kitty, JetBrains Mono, python3-pillow (ice, lock screen frost and screenshot freeze), the adw-gtk3 theme, Papirus icons, the Breeze cursor, fuzzel, grim, slurp, cliphist, brightnessctl, playerctl, upower, NetworkManager and the other tools the bar and scripts use |
| `optional.list` | The file manager (Dolphin), the Breeze style for it, the volume mixer (pavucontrol), and fastfetch for the [penguin](terminal.md#the-penguin). Skipped with `--minimal` |

> [!NOTE]
> `power-profiles-daemon` is not installed, because Fedora's own `tuned-ppd` replaces it. The bar's battery menu hides the power-mode buttons when no power-profile service is running.

## Not on Fedora 44 or 45?

The installer stops and tells you. `--force` tries anyway, but the COPR may not have builds for your version, and nothing is promised.

---

<p align="center"><sub>← <a href="README.md">Docs</a> &nbsp;·&nbsp; <a href="#top">Back to top</a> &nbsp;·&nbsp; <a href="keybinds.md">Keys</a> →</sub></p>