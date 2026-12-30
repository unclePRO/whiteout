# shellcheck shell=bash
# shellcheck disable=SC2034,SC2154
# Step: summary and next steps.

STEP_DESC[finish]="Show what to do next"

finish_run() {
  step "Done"
  if (( DRY_RUN )); then
    say "  This was a dry run: nothing was changed."
    say "  Run it again without --dry-run to install."
    return 0
  fi
  local mode
  mode=$(python3 -I "$REPO_DIR/bin/whiteout-theme" current)
  ok "Whiteout is installed ($mode mode)"
  if (( BACKED_UP )); then
    info "your original files are saved in $(tilde "$BACKUP_DIR")"
  fi
  if [[ -f $BIN_DIR/whiteout-doctor ]]; then
    "$BIN_DIR/whiteout-doctor" --brief || true
  fi
  say ""
  say "  Next:"
  if [[ -n ${HYPRLAND_INSTANCE_SIGNATURE:-} ]]; then
    say "    - Log out and back in once, so the new autostart entries run."
  else
    say "    - Log out, then pick \"Hyprland\" on the login screen."
  fi
  say "    - Super + Shift + T switches white/black. Super + W picks a wallpaper."
  if compgen -G "/sys/class/power_supply/BAT*" >/dev/null; then
    say "    - Longer battery life (optional): whiteout-battery on"
  fi
  say "    - Check your setup any time with:  whiteout-doctor"
  say "    - Undo everything with:            bash install.sh --uninstall"
}
