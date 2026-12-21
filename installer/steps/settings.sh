# shellcheck shell=bash
# shellcheck disable=SC2034,SC2154
# Step: desktop settings that GTK apps read (the old value is saved and restored by --uninstall).

STEP_DESC[settings]="Set desktop settings (cursor size)"

settings_run() {
  step "Desktop settings"
  local size
  # One source of truth: the size is written in the Hyprland config.
  size=$(sed -n 's/.*XCURSOR_SIZE", *"\([0-9][0-9]*\)".*/\1/p' "$REPO_DIR/config/hypr/modules/env.lua" | head -n1)
  size=${size:-20}
  gset org.gnome.desktop.interface cursor-size "$size"
}
