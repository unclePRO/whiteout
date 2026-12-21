# shellcheck shell=bash
# shellcheck disable=SC2034,SC2154
# Step: check that this machine can run Whiteout, and work out what is missing.

STEP_DESC[preflight]="Check your system"

MISSING_COPR=()
MISSING_FEDORA=()
MISSING_OPTIONAL=()

preflight_needs() { # which packages from the lists are not installed yet
  local p list
  MISSING_COPR=() MISSING_FEDORA=() MISSING_OPTIONAL=()
  list=$REPO_DIR/packages/copr.list
  while IFS= read -r p; do
    if ! pkg_satisfied "$list" "$p"; then MISSING_COPR+=("$p"); fi
  done < <(list_packages "$list")
  list=$REPO_DIR/packages/fedora.list
  while IFS= read -r p; do
    if ! pkg_satisfied "$list" "$p"; then MISSING_FEDORA+=("$p"); fi
  done < <(list_packages "$list")
  if (( ! MINIMAL )); then
    list=$REPO_DIR/packages/optional.list
    while IFS= read -r p; do
      if ! pkg_satisfied "$list" "$p"; then MISSING_OPTIONAL+=("$p"); fi
    done < <(list_packages "$list")
  fi
}

preflight_run() {
  step "Checking your system"

  if (( EUID == 0 )); then
    die "Run this as your normal user, not as root. It asks for sudo only when it installs packages."
  fi
  ok "running as $(id -un)"

  local f
  for f in bin/whiteout-theme themes/white.json themes/black.json config/hypr/hyprland.lua config/systemd/user wallpapers assets/fonts config/quickshell/whiteout/shell.qml config/kitty/whiteout.conf packages/copr.list; do
    [[ -e $REPO_DIR/$f ]] || die "Missing $f. Run install.sh from a complete copy of the Whiteout repository."
  done

  local id version arch
  id=$(os_field ID)
  version=$(os_field VERSION_ID)
  arch=$(cpu_arch)
  [[ $id == fedora ]] || die "Whiteout is made for Fedora (this system says: ${id:-unknown})."
  if [[ -e /run/ostree-booted ]]; then
    die "Atomic Fedora editions (Silverblue, Kinoite, ...) are not supported."
  fi
  if fedora_supported "$version"; then
    ok "Fedora $version ($arch)"
  elif (( FORCE )); then
    warn "Fedora $version is not tested. Continuing because of --force."
  else
    die "Fedora $version is not supported (supported: ${SUPPORTED_FEDORA[*]}). Use --force to try anyway."
  fi
  [[ $arch != unsupported ]] || die "Unsupported CPU: $(uname -m)."

  have python3 || die "python3 is required."
  python3 -c 'import sys; sys.exit(0 if sys.version_info >= (3, 10) else 1)' \
    || die "Python 3.10 or newer is required."
  ok "Python $(python3 -c 'import platform; print(platform.python_version())')"

  if [[ -L $CONFIG_HOME/hypr ]]; then
    warn "$(tilde "$CONFIG_HOME/hypr") is a symlink. Whiteout will write through it."
  fi

  if step_active packages; then
    have rpm || die "rpm not found."
    have dnf || die "dnf not found."
    have sudo || die "sudo is needed to install packages (or use --no-packages)."
    preflight_needs
    if (( ${#MISSING_COPR[@]} + ${#MISSING_FEDORA[@]} == 0 )); then
      ok "all required packages are installed"
    else
      info "$((${#MISSING_COPR[@]} + ${#MISSING_FEDORA[@]})) required packages are not installed yet"
    fi
    if (( ${#MISSING_COPR[@]} > 0 )) && ! copr_enabled; then
      local chroot="fedora-${version}-${arch}" rc=0
      copr_has_chroot "$chroot" || rc=$?
      case $rc in
        0) ok "COPR ${COPR_OWNER}/${COPR_PROJECT} has builds for $chroot" ;;
        1)
          if (( FORCE )); then
            warn "COPR ${COPR_OWNER}/${COPR_PROJECT} has no builds for $chroot. Continuing because of --force."
          else
            die "COPR ${COPR_OWNER}/${COPR_PROJECT} has no builds for $chroot yet, so Hyprland cannot be installed from it."
          fi
          ;;
        *) warn "Could not check the COPR (offline?). Continuing; dnf will report any problem." ;;
      esac
    fi
  fi
}
