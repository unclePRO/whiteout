# shellcheck shell=bash
# shellcheck disable=SC2034,SC2154
# Step: copy the Hyprland configuration to ~/.config/hypr and the bar (Quickshell) to ~/.config/quickshell.
# A file of yours that differs from ours is backed up first; see ~/.local/state/whiteout/backups.

STEP_DESC[config]="Copy the Hyprland and Quickshell configuration"

config_run() {
  step "Hyprland and Quickshell configuration"
  install_tree "$REPO_DIR/config/hypr" "$CONFIG_HOME/hypr" 0644
  install_tree "$REPO_DIR/config/quickshell" "$CONFIG_HOME/quickshell" 0644
}
