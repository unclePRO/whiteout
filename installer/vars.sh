# shellcheck shell=bash
# shellcheck disable=SC2034
# Whiteout installer: constants and paths. Change things here, not in the steps.

COPR_OWNER=nett00n
COPR_PROJECT=hyprland
SUPPORTED_FEDORA=(44 45) # keep in sync with SUPPORTED_FEDORA in bin/whiteout-doctor

# The order the steps run in. Each name needs installer/steps/<name>.sh,
# and that file defines a function called <name>_run.
STEPS=(preflight packages commands wallpapers fonts config session terminal theme settings browsers finish)

# Where things come from. The environment can override these (the tests do).
OS_RELEASE_FILE=${WHITEOUT_OS_RELEASE:-/etc/os-release}
REPOS_DIR=${WHITEOUT_REPOS_DIR:-/etc/yum.repos.d}
APPS_DIR=${WHITEOUT_APPS_DIR:-/usr/share/applications}

# Where things go.
CONFIG_HOME=${XDG_CONFIG_HOME:-$HOME/.config}
DATA_HOME=${XDG_DATA_HOME:-$HOME/.local/share}
STATE_HOME=${XDG_STATE_HOME:-$HOME/.local/state}
CACHE_HOME=${XDG_CACHE_HOME:-$HOME/.cache}
BIN_DIR=$HOME/.local/bin
INSTALL_HOME_DEFAULT=$DATA_HOME/whiteout # scripts and themes are copied here (not with --dev)
STATE_DIR=$STATE_HOME/whiteout
ICE_CACHE=$CACHE_HOME/whiteout/ice # the ice pictures whiteout-ice draws for the terminals (a cache: safe to delete)
MANIFEST=$STATE_DIR/manifest
RUN_ID=$(date +%Y%m%d-%H%M%S)
BACKUP_DIR=$STATE_DIR/backups/$RUN_ID
WALLPAPER_DIR=${WHITEOUT_WALLPAPERS:-$HOME/Pictures/Wallpapers}
SCREENSHOT_DIR=${WHITEOUT_SCREENSHOTS:-$HOME/Pictures/Screenshots}
