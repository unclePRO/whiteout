# shellcheck shell=bash
# shellcheck disable=SC2034,SC2154
# Step: copy the Hyprland configuration to ~/.config/hypr.
# A file of yours that differs from ours is backed up first; see ~/.local/state/whiteout/backups.

STEP_DESC[config]="Copy the Hyprland configuration to ~/.config/hypr"

config_run() {
  step "Hyprland configuration"
  install_tree "$REPO_DIR/config/hypr" "$CONFIG_HOME/hypr" 0644
}
