# shellcheck shell=bash
# shellcheck disable=SC2034,SC2154
# Step: render the theme for the first time (Hyprland borders, kitty, lock screen).

STEP_DESC[theme]="Apply the theme (white or black)"

theme_run() {
  step "Theme"
  local tool="$REPO_DIR/bin/whiteout-theme" mode=${MODE:-} f log="$WORK_DIR/theme-check.log"

  if ! python3 -I "$tool" check >"$log" 2>&1; then
    cat -- "$log" >&2
    die "The palettes or templates are not valid (see above)."
  fi
  ok "palettes and templates are valid"

  if [[ -z $mode ]]; then
    mode=$(python3 -I "$tool" current) # keeps your current mode on a re-install
  fi
  info "mode: $mode"

  while IFS= read -r f; do
    claim_generated "$f"
  done < <(python3 -I "$tool" targets)
  gset_snapshot org.gnome.desktop.interface color-scheme # the theme switch changes it

  if (( DRY_RUN )); then
    would "run: whiteout-theme $mode"
    return 0
  fi
  # left over from the first version of the app colors
  rm -f -- "$STATE_DIR/qt6ct-colors.conf" "$STATE_DIR"/hyprland/data/color-schemes/Breeze{Light,Dark}.colors
  local result
  export WHITEOUT_INSTALL_HOME="$INSTALL_HOME" # the rendered configs point at the installed pictures, not at this folder
  if [[ -n ${HYPRLAND_INSTANCE_SIGNATURE:-} ]]; then
    result=$(python3 -I "$tool" "$mode") # inside Hyprland: also reload the running desktop
  else
    result=$(python3 -I "$tool" "$mode" --no-reload)
  fi
  ok "${result##*$'\n'}"

  # The terminals draw a new random ice picture for every window. Draw the first few now, so the first terminal is instant.
  if python3 -c 'import PIL' 2>/dev/null; then
    info "drawing the first ice pictures for the terminal (a few seconds)"
    if python3 -I "$REPO_DIR/bin/whiteout-ice" fill --now; then
      ok "ice pictures ready"
    else
      warn "could not draw the ice pictures now; the terminal draws them when you open it"
    fi
  else
    warn "python3-pillow is not installed, so terminals will not get random ice cracks (sudo dnf install python3-pillow)"
  fi
}
