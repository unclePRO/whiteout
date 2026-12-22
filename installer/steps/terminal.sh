# shellcheck shell=bash
# shellcheck disable=SC2034,SC2154
# Step: install the glass kitty settings and make kitty read them plus the generated theme colors.

STEP_DESC[terminal]="Glass kitty settings, connected to the theme"

terminal_run() {
  step "Terminal (kitty)"
  install_file "$REPO_DIR/config/kitty/whiteout.conf" "$CONFIG_HOME/kitty/whiteout.conf" 0644
  ensure_line "$CONFIG_HOME/kitty/kitty.conf" "include $CONFIG_HOME/kitty/whiteout.conf" "whiteout/whiteout.conf"
  ensure_line "$CONFIG_HOME/kitty/kitty.conf" "include $STATE_DIR/kitty-colors.conf" "whiteout/kitty-colors.conf"
  # The prompt: one line in ~/.bashrc, and it only does anything inside kitty. Other terminals keep your own prompt.
  # --uninstall removes this line again (it is in the install record).
  if [[ ${WHITEOUT_NO_PROMPT:-0} == 1 ]]; then
    info "WHITEOUT_NO_PROMPT=1: your bash prompt is left alone"
  else
    local pf="$INSTALL_HOME/shell/prompt.bash"
    ensure_line "$HOME/.bashrc" "[[ \$TERM == xterm-kitty && -r \"$pf\" ]] && . \"$pf\" # whiteout prompt" "whiteout prompt"
  fi
}
