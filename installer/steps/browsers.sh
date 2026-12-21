# shellcheck shell=bash
# shellcheck disable=SC2034,SC2154
# Step: keep Chromium-based browsers logged in when you come from KDE.
#
# Under KDE these browsers keep the key to your saved logins in KWallet. Under Hyprland they look somewhere
# else and you would appear logged out. The fix is to start them with --password-store=kwallet6.
# It is done with a per-user copy of the browser's launcher in ~/.local/share/applications; the system
# file is never edited. (Re-run the installer after a browser update to refresh the copy.)

STEP_DESC[browsers]="Keep browser logins working (KWallet)"

BROWSER_LAUNCHERS=(brave-browser google-chrome chromium-browser microsoft-edge vivaldi-stable)

browsers_run() {
  step "Browsers"
  local name src tmp found=() explained=0

  if ! have kwalletd6; then
    info "KWallet is not installed, so there is nothing to do"
    return 0
  fi
  for name in "${BROWSER_LAUNCHERS[@]}"; do
    if [[ -f $APPS_DIR/$name.desktop ]]; then
      found+=("$name")
    fi
  done
  if (( ${#found[@]} == 0 )); then
    info "no Chromium-based browser found"
    return 0
  fi

  for name in "${found[@]}"; do
    src=$APPS_DIR/$name.desktop
    if grep -q -- '--password-store' "$src"; then
      info "$name already chooses a password store"
      continue
    fi
    if (( ! explained )); then
      say "         Under KDE your browser logins are locked with a key in KWallet. Without this,"
      say "         the browser looks somewhere else under Hyprland and you would look logged out."
      explained=1
    fi
    if confirm "Make $name use KWallet here too?" y; then
      tmp=$(mktemp -p "$WORK_DIR")
      sed -E 's|^(Exec=[^ ]+)|\1 --password-store=kwallet6|' "$src" > "$tmp"
      install_file "$tmp" "$DATA_HOME/applications/$name.desktop" 0644
      rm -f -- "$tmp"
    else
      info "skipped $name"
    fi
  done
}
