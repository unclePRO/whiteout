# shellcheck shell=bash
# shellcheck disable=SC2034,SC2154
# Step: install the fonts Whiteout ships (assets/fonts) for the current user.
# They go in ~/.local/share/fonts/whiteout; nothing system-wide is touched.

STEP_DESC[fonts]="Install the bar's number font"

fonts_run() {
  step "Fonts"
  local before=$((COUNT_NEW + COUNT_UPD))
  install_tree "$REPO_DIR/assets/fonts" "$DATA_HOME/fonts/whiteout" 0644
  if (( COUNT_NEW + COUNT_UPD == before )); then
    return 0
  fi
  if have fc-cache; then
    run fc-cache -f "$DATA_HOME/fonts/whiteout" || warn "fc-cache failed: log out and in so the new font is found"
  else
    warn "fc-cache not found: log out and in so the new font is found"
  fi
}
