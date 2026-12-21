# shellcheck shell=bash
# shellcheck disable=SC2034,SC2154
# Step: make kitty read the generated theme colors.

STEP_DESC[terminal]="Connect kitty to the theme"

terminal_run() {
  step "Terminal (kitty)"
  ensure_line "$CONFIG_HOME/kitty/kitty.conf" "include $STATE_DIR/kitty-colors.conf" "whiteout/kitty-colors.conf"
}
