# shellcheck shell=bash
# shellcheck disable=SC2034,SC2154
# Step: put the whiteout-* commands on your PATH (~/.local/bin).
#
# Normal install: the scripts are copied to ~/.local/share/whiteout, so you can delete the repository.
# --dev:          the commands run straight from the repository (edit the repo, no re-install).

STEP_DESC[commands]="Install the whiteout-* commands"

install_wrapper() { # name  (one small launcher per script, so no executable bit is needed anywhere)
  local name=$1 target="$INSTALL_HOME/bin/$1" first interp
  first=$(head -n1 -- "$REPO_DIR/bin/$name")
  case $first in
    *python*) interp="python3 -I" ;;
    *bash*) interp=bash ;;
    *) interp="sh" ;;
  esac
  install_text "$BIN_DIR/$name" 0755 <<WRAPPER
#!/bin/sh
# Installed by the Whiteout installer. Runs $target
exec $interp "$target" "\$@"
WRAPPER
}

commands_run() {
  step "Commands"
  local script names=() n0=$COUNT_NEW u0=$COUNT_UPD s0=$COUNT_SAME
  if (( DEV_MODE )); then
    info "dev mode: the commands run straight from $(tilde "$REPO_DIR")"
  else
    install_tree "$REPO_DIR/bin" "$INSTALL_HOME/bin" 0755
    install_tree "$REPO_DIR/themes" "$INSTALL_HOME/themes" 0644
    install_tree "$REPO_DIR/wallpapers" "$INSTALL_HOME/wallpapers" 0644
    install_tree "$REPO_DIR/assets/glass" "$INSTALL_HOME/assets/glass" 0644 # the glass whiteout-ice loads into Hyprland
    install_tree "$REPO_DIR/packages" "$INSTALL_HOME/packages" 0644
    install_tree "$REPO_DIR/shell" "$INSTALL_HOME/shell" 0644 # the prompt kitty's shell loads
  fi

  ensure_dir "$BIN_DIR"
  n0=$COUNT_NEW u0=$COUNT_UPD s0=$COUNT_SAME
  TREE_QUIET=1
  for script in "$REPO_DIR"/bin/whiteout-*; do
    if [[ -f $script ]]; then
      install_wrapper "$(basename -- "$script")"
      names+=("$(basename -- "$script")")
    fi
  done
  TREE_QUIET=0
  info "$(tilde "$BIN_DIR"): $((COUNT_NEW - n0)) new, $((COUNT_UPD - u0)) updated, $((COUNT_SAME - s0)) unchanged (${names[*]})"

  case ":$PATH:" in
    *":$BIN_DIR:"*) ok "$(tilde "$BIN_DIR") is on your PATH" ;;
    *) warn "$(tilde "$BIN_DIR") is not on your PATH. Add it, or log out and in." ;;
  esac
}
