# shellcheck shell=bash
# shellcheck disable=SC2034,SC2154
# Step: render the theme for the first time (Hyprland borders, kitty, mako, lock screen).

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
  local result
  if [[ -n ${HYPRLAND_INSTANCE_SIGNATURE:-} ]]; then
    result=$(python3 -I "$tool" "$mode") # inside Hyprland: also reload the running desktop
  else
    result=$(python3 -I "$tool" "$mode" --no-reload)
  fi
  ok "${result##*$'\n'}"
}
