<a id="top"></a>
<img alt="" src="images/strip-light.svg#gh-light-mode-only" width="100%">
<img alt="" src="images/strip-dark.svg#gh-dark-mode-only" width="100%">

<p align="center"><sub><b>WHITEOUT</b> &nbsp;/&nbsp; docs</sub></p>
<p align="center"><sub><a href="README.md">Docs</a> · <a href="installation.md">Install</a> · <a href="keybinds.md">Keys</a> · <a href="theming.md">Theming</a> · <a href="wallpapers.md">Wallpapers</a> · <a href="screenshots.md">Screenshots</a> · <a href="desktop.md">Desktop</a> · <a href="troubleshooting.md">Help</a> · <a href="contributing.md">Contribute</a></sub></p>

# Install

*Set up Whiteout on Fedora 44 or 45, step by step.*

> [!NOTE]
> The one-command installer is not written yet. These are the manual steps, and they are the same steps the installer will automate.

## Requirements

| | |
| --- | --- |
| OS | Fedora 44 or 45 |
| Compositor | Hyprland 0.57 or newer, from the `nett00n/hyprland` COPR |
| Login | Any login manager that lists a Hyprland session. Do not use auto-login (see [Help](troubleshooting.md#kwallet-asks-for-a-password-at-every-login)). |
| Config format | Hyprland 0.57 reads only `hyprland.lua`. It no longer reads `hyprland.conf`. |

> [!WARNING]
> Back up `~/.config/hypr` before you start (step 5 does it). If you can, try the setup in a Fedora virtual machine first, not on the computer you rely on.

## Steps

**1. Check your Fedora version**

```bash
cat /etc/fedora-release
```

**2. Enable the Hyprland COPR**

```bash
sudo dnf -y copr enable nett00n/hyprland
```

The `-y` answers the two confirmation prompts the COPR asks.

**3. Install the packages**

```bash
sudo dnf install hyprland hyprlock hypridle hyprpaper hyprpolkitagent \
  xdg-desktop-portal-hyprland xdg-desktop-portal-gtk \
  kitty fuzzel mako grim slurp satty cliphist wl-clipboard \
  brightnessctl playerctl
```

For the wallpaper picker you also need a file chooser: `zenity`, or `kdialog` (already there on KDE).

```bash
sudo dnf install zenity
```

If dnf says one package is not found, install the rest and open an issue so the list can be fixed.

**4. Get Whiteout**

```bash
git clone https://github.com/unclepro/whiteout.git
cd whiteout
```

**5. Install the commands**

This creates four small commands in `~/.local/bin`: `whiteout-theme`, `whiteout-wallpaper`, `whiteout-screenshot` and `whiteout-clipboard`.

```bash
mkdir -p ~/.local/bin
for s in whiteout-theme whiteout-wallpaper whiteout-screenshot whiteout-clipboard; do
  printf '#!/bin/sh\nexec python3 "%s/bin/%s" "$@"\n' "$PWD" "$s" > ~/.local/bin/$s
  chmod +x ~/.local/bin/$s
done
```

**6. Copy the configuration**

```bash
[ -d ~/.config/hypr ] && cp -a ~/.config/hypr ~/.config/hypr.bak
mkdir -p ~/.config/hypr ~/.config/systemd/user
cp -r config/hypr/. ~/.config/hypr/
cp config/systemd/user/whiteout-session.target ~/.config/systemd/user/
systemctl --user daemon-reload
```

**7. Connect your terminal to the theme**

```bash
mkdir -p ~/.config/kitty
echo "include $HOME/.local/state/whiteout/kitty-colors.conf" >> ~/.config/kitty/kitty.conf
```

**8. Pick a mode**

```bash
whiteout-theme black    # or: whiteout-theme white
```

This writes the color files for Hyprland, the lock screen, notifications and the terminal. Do it before the first login so Hyprland starts with the right colors.

**9. Log in to Hyprland**

Log out, choose **Hyprland** on the login screen, and sign in with your password. On the first start Whiteout copies the default wallpapers into `~/Pictures/Wallpapers`.

**10. Check that everything is in place**

```bash
whiteout-theme check
whiteout-wallpaper check
```

> [!TIP]
> If something looks wrong, open [Help](troubleshooting.md) before changing anything. Most first-run problems are covered there.

## What Whiteout puts on your system

| Where | What |
| --- | --- |
| `~/.config/hypr/` | `hyprland.lua`, `modules/`, `hypridle.conf`, `hyprpaper.conf`, plus generated `whiteout-colors.lua` and `hyprlock.conf` |
| `~/.config/mako/config` | Generated notification theme |
| `~/.config/systemd/user/whiteout-session.target` | Session target that the desktop portals need |
| `~/.local/bin/` | The four `whiteout-*` commands |
| `~/.local/state/whiteout/` | Current mode, `theme.json`, the terminal colors, the wallpaper chosen for each mode |
| `~/Pictures/Wallpapers/` | Your wallpapers |
| `~/Pictures/Screenshots/` | Your screenshots |

## Update

```bash
cd whiteout
git pull
cp -r config/hypr/. ~/.config/hypr/
whiteout-theme render
hyprctl reload
```

> [!WARNING]
> The copy step overwrites the files from `config/hypr/` in `~/.config/hypr/`. If you changed one of them, copy your change aside first.

## Undo

```bash
rm -rf ~/.config/hypr && mv ~/.config/hypr.bak ~/.config/hypr
rm -f ~/.config/mako/config ~/.config/systemd/user/whiteout-session.target
rm -f ~/.local/bin/whiteout-*
rm -rf ~/.local/state/whiteout
```

Remove the `include` line from `~/.config/kitty/kitty.conf` too. Your wallpapers and screenshots stay where they are.

---

<p align="center"><sub>← <a href="README.md">Docs</a> &nbsp;·&nbsp; <a href="#top">Back to top</a> &nbsp;·&nbsp; <a href="keybinds.md">Keys</a> →</sub></p>