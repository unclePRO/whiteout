# shellcheck shell=bash
# shellcheck disable=SC2034,SC2154
# Step: install the glass kitty settings and make kitty read them plus the generated theme colors.

STEP_DESC[terminal]="Glass kitty settings, connected to the theme"

terminal_run() {
  step "Terminal (kitty)"
  install_file "$REPO_DIR/config/kitty/whiteout.conf" "$CONFIG_HOME/kitty/whiteout.conf" 0644
  ensure_line "$CONFIG_HOME/kitty/kitty.conf" "include $CONFIG_HOME/kitty/whiteout.conf" "whiteout/whiteout.conf"
  ensure_line "$CONFIG_HOME/kitty/kitty.conf" "include $STATE_DIR/kitty-colors.conf" "whiteout/kitty-colors.conf"
}
