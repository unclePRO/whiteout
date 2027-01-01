<a id="top"></a>
<img alt="" src="images/strip-light.svg#gh-light-mode-only" width="100%">
<img alt="" src="images/strip-dark.svg#gh-dark-mode-only" width="100%">

<p align="center"><sub><b>WHITEOUT</b> &nbsp;/&nbsp; docs</sub></p>
<p align="center"><sub><a href="README.md">Docs</a> · <a href="installation.md">Install</a> · <a href="keybinds.md">Keys</a> · <a href="bar.md">Bar</a> · <a href="terminal.md">Terminal</a> · <a href="your-settings.md">Your settings</a> · <a href="theming.md">Theming</a> · <a href="wallpapers.md">Wallpapers</a> · <a href="screenshots.md">Screenshots</a> · <a href="lock-screen.md">Lock screen</a> · <a href="battery.md">Battery</a> · <a href="desktop.md">Desktop</a> · <a href="troubleshooting.md">Help</a> · <a href="contributing.md">Contribute</a></sub></p>

# Terminal

*Real glass, one fine crack, readable colors, and a prompt that tells you what matters.*

Whiteout's terminal is **kitty**. `Super` + `Q` opens it.

<p align="center"><picture><source media="(prefers-color-scheme: dark)" srcset="images/terminal-black.webp"><img alt="A glass terminal" src="images/terminal-white.webp" width="800"></picture></p>

## Glass and cracks

Every terminal is a pane of liquid glass. Hyprland draws it live, so it always shows what is really behind the window.

- **The edge bends the light.** It is polished round, so it bends what is behind it inwards, like the rim of a thick pane. One lamp, up on the left of the screen, shines on it.
- **One crack, the way cold makes it.** Glass that cracks from cold gets a single fine line. It starts square to the edge, runs far, bends gently, and forks late or not at all. (The spider web comes from a hit.)
- **Nothing covers your text.** The glass is the same on both sides of the line. Where the crack leans over you see its face: a small mirror that glints only where it turns to the lamp.
- **Every window gets another crack,** most often at the bottom right, where a terminal stays empty the longest. At every login they are new.
- **Battery saver turns it off.** In the saver power mode (the leaf button in the bar's battery menu) there is only a plain blur, and the terminals get more solid so text stays readable. The glass comes back when you leave it.

```bash
whiteout-ice cracks off    # clean glass without cracks ("on" brings them back)
whiteout-ice new           # other cracks, also in the terminals that are open
whiteout-ice glass off     # only a plain blur, all the time, for a slow graphics chip
whiteout-ice status        # what is on right now, and why
```

### Make it quieter or stronger

The glass has its own block in each palette (`glass` in `themes/white.json` and `themes/black.json`):

| Key | Range | What it changes |
| --- | --- | --- |
| `cracks` | 0 to 1.5 | How strong the cracks are. `0` is clean glass in that mode |
| `edge` | 0 to 1.5 | How bright the polished edge is |
| `light` | `#rrggbb` | The color of the light on the edge and in the cracks |
| `terminalOpacity` | 0 to 1 | How solid the terminals are. Lower shows more of what is behind them |
| `plainOpacity` | 0 to 1 | The same when there is only a plain blur |
| `tint`, `tintAlpha` | `#rrggbb`, two hex digits | The color of the glass and how strong it is |
| `brightness` | 0 to 2 | How much of the light behind it gets through |

After a change, run `whiteout-theme render`. Terminals that are open follow at once.

`Ctrl` + `Shift` + `A` then `M` or `L` makes the current window more solid or more glassy; `1` resets.

### How it gets there

Hyprland draws glass with a small program for the graphics chip, a shader, and it can load changed shaders while it runs. At login `whiteout-ice` takes the glass shader out of your own Hyprland, replaces one function in it with [`assets/glass/whiteout.glsl`](../assets/glass/whiteout.glsl), lets your graphics driver test the result, and loads it. Nothing of Hyprland is changed on disk, and nothing keeps running.

If an update of Hyprland draws glass in another way, its own glass simply stays, and `whiteout-ice status` says why.

## Colors

The 16 terminal colors in both palettes (`terminal.color0` to `color15`) are chosen so that every color reads clearly on its own mode's glass: dark and saturated in white mode, bright in black mode. Directory names, errors, warnings, `git` output and programs like `cmatrix` all follow them. Highlight marks use the accent color.

## The prompt

In kitty, the prompt has two lines. Here after a failed command, a slow one, and in a Python environment:

<p align="center"><picture><source media="(prefers-color-scheme: dark)" srcset="images/prompt-black.webp"><img alt="The prompt with the folder, git state, an exit code, a time and a Python environment" src="images/prompt-white.webp" width="740"></picture></p>

| Part | Meaning |
| --- | --- |
| Folder | Where you are. Deep paths are shortened to the last three folders |
| Branch | The git branch. `+` staged files, `!` changed files, `?` new files, `=` conflicts, `⇡` commits to push, `⇣` commits to pull. Yellow when something is not committed |
| `✘ 130` | The exit code of the last command, only when it failed. The arrow turns red too |
| `⏱ 12s` | How long the last command took, only when it was 3 seconds or more |
| `(venv)` | The active Python virtual environment |
| `user@host` | Only over ssh (yellow) or as root (red). On your own machine you know who you are |

The colors are the terminal palette's own, so the prompt changes with the mode, even in a terminal that is already open. The prompt is plain bash and needs no extra program.

**How it is installed.** The `terminal` step adds one line to `~/.bashrc`. The line only does anything when the terminal is kitty, so other terminals and login shells keep your prompt. `bash install.sh --uninstall` removes the line again. To skip it, install with `WHITEOUT_NO_PROMPT=1 bash install.sh`.

**Settings.** Set these in `~/.bashrc` above the Whiteout line:

| Setting | Meaning |
| --- | --- |
| `WHITEOUT_PROMPT_SLOW=1.5` | Show the time of commands slower than this many seconds (default 3) |
| `WHITEOUT_PROMPT_PLAIN=1` | No icon glyphs, for a font that cannot draw them |

To go back to your old prompt in one window: `unset PROMPT_COMMAND; PS1='\u@\h:\w\$ '`.

## The penguin

The rockhopper in the pictures is **fastfetch**, which shows facts about the computer. Whiteout writes its settings in the colors of the mode:

```bash
fastfetch -c ~/.local/state/whiteout/fastfetch.jsonc
```

To greet you in every new terminal, add that line to `~/.bashrc`. The lines and their order are in `themes/templates/fastfetch.jsonc.tpl`.

## Font and settings

`config/kitty/whiteout.conf` is installed to `~/.config/kitty/whiteout.conf` and read by kitty. It sets:

- **Font:** JetBrains Mono 12.5, with a little extra line spacing. The prompt's icons come from kitty's built-in symbols, so no other font is needed.
- **Cursor trail:** a short comet when the cursor jumps (`cursor_trail 0` turns it off).
- **Shell integration:** kitty knows where each prompt starts. `Ctrl` + `Shift` + `Z` and `X` jump to the previous and next prompt, `Ctrl` + `Shift` + `G` shows the last command's output in a pager, and a notification appears when a command that ran for 30 seconds or more finishes in a window you are not looking at.
- **Copying:** selecting text copies it right away. Very large pastes ask first.
- **Text size:** `Ctrl` + `+`, `Ctrl` + `-` and `Ctrl` + `0`.
- **Tabs** (`Ctrl` + `Shift` + `T`) appear only when you have two or more.

<p align="center"><picture><source media="(prefers-color-scheme: dark)" srcset="images/tabs-black.webp"><img alt="A terminal with three tabs" src="images/tabs-white.webp" width="760"></picture></p>

To change a setting, put the same line in your own `kitty.conf` **below** the two `include` lines the installer added. Do not edit `whiteout.conf`: the installer replaces it on every update.

---

<p align="center"><sub>← <a href="bar.md">Bar</a> &nbsp;·&nbsp; <a href="#top">Back to top</a> &nbsp;·&nbsp; <a href="your-settings.md">Your settings</a> →</sub></p>
