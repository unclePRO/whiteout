# shellcheck shell=bash
# shellcheck disable=SC2034,SC2154
# Step: copy the Hyprland configuration to ~/.config/hypr and the bar (Quickshell) to ~/.config/quickshell.
# A file of yours that differs from ours is backed up first; see ~/.local/state/whiteout/backups.

STEP_DESC[config]="Copy the Hyprland and Quickshell configuration"

config_run() {
  step "Hyprland and Quickshell configuration"
  install_tree "$REPO_DIR/config/hypr" "$CONFIG_HOME/hypr" 0644
  local f edited=$BACKED_UP
  for f in "$REPO_DIR"/config/hypr-user/*; do
    install_once "$f" "$CONFIG_HOME/hypr/user/${f##*/}"
  done
  if (( edited )); then
    info "tip: changes in $(tilde "$CONFIG_HOME/hypr/user/") are never replaced by an update"
  fi
  install_tree "$REPO_DIR/config/quickshell" "$CONFIG_HOME/quickshell" 0644
  # Hyprland switches GTK apps, icons and the cursor to Whiteout. Other desktops share those settings,
  # so they put yours back when they start.
  install_text "$CONFIG_HOME/autostart/whiteout-apps-off.desktop" 0644 <<DESKTOP
[Desktop Entry]
Type=Application
Name=Whiteout: put app settings back
Comment=Restores your GTK theme, icons and cursor when you log in to a desktop other than Hyprland
Exec="$BIN_DIR/whiteout-apps" off
NotShowIn=Hyprland;
NoDisplay=true
X-KDE-autostart-phase=1
DESKTOP
}
