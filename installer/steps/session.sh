# shellcheck shell=bash
# shellcheck disable=SC2034,SC2154
# Step: install the systemd user target that the desktop portals need (see docs/troubleshooting.md).

STEP_DESC[session]="Install the systemd session target"

session_run() {
  step "Systemd session target"
  install_tree "$REPO_DIR/config/systemd/user" "$CONFIG_HOME/systemd/user" 0644
  if have systemctl && systemctl --user show-environment >/dev/null 2>&1; then
    run systemctl --user daemon-reload
  else
    info "no user session reachable from here; systemd reads the file at your next login"
  fi
}
