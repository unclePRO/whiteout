# shellcheck shell=bash
# shellcheck disable=SC2034,SC2154
# Step: enable the COPR if needed and install the packages from packages/*.list.

STEP_DESC[packages]="Install packages (asks for sudo)"

packages_record() { # remember which of these we installed, for --uninstall
  local p
  for p in "$@"; do
    if pkg_installed "$p"; then
      manifest_add pkg "$p"
    fi
  done
}

packages_run() {
  step "Packages"
  local required=("${MISSING_COPR[@]}" "${MISSING_FEDORA[@]}") p still=() need_copr=0

  if (( ${#required[@]} + ${#MISSING_OPTIONAL[@]} == 0 )); then
    ok "nothing to install"
    return 0
  fi
  if (( ${#MISSING_COPR[@]} > 0 )) && ! copr_enabled; then
    need_copr=1
  fi

  if (( ${#required[@]} > 0 )); then
    info "required: ${required[*]}"
  fi
  if (( ${#MISSING_OPTIONAL[@]} > 0 )); then
    info "optional: ${MISSING_OPTIONAL[*]}"
  fi
  if (( need_copr )); then
    warn "${COPR_OWNER}/${COPR_PROJECT} is a third-party COPR repository (not made by Fedora)."
    warn "It provides Hyprland and its tools, and its packages run with your full permissions."
  fi
  confirm "Install these with dnf? (it may ask for your sudo password)" || die "Cancelled. Nothing was installed."

  if (( ! DRY_RUN )); then
    sudo -v || die "sudo did not work."
  fi

  if (( need_copr )); then
    if ! dnf copr --help >/dev/null 2>&1; then
      run sudo dnf install -y dnf5-plugins # provides "dnf copr"
    fi
    run sudo dnf -y copr enable "${COPR_OWNER}/${COPR_PROJECT}" || die "Could not enable the COPR."
    manifest_add copr "${COPR_OWNER}/${COPR_PROJECT}"
  fi

  if (( ${#required[@]} > 0 )); then
    run sudo dnf install -y "${required[@]}" || die "dnf could not install the packages (its message is above)."
    if (( ! DRY_RUN )); then
      for p in "${required[@]}"; do
        if ! pkg_installed "$p"; then
          still+=("$p")
        fi
      done
      if (( ${#still[@]} > 0 )); then
        die "These packages are still missing: ${still[*]}"
      fi
      packages_record "${required[@]}"
      ok "installed: ${required[*]}"
    fi
  fi

  if (( ${#MISSING_OPTIONAL[@]} > 0 )); then
    if run sudo dnf install -y --skip-unavailable "${MISSING_OPTIONAL[@]}"; then
      if (( ! DRY_RUN )); then
        packages_record "${MISSING_OPTIONAL[@]}"
      fi
    else
      warn "Optional packages could not be installed (${MISSING_OPTIONAL[*]}). Whiteout still works."
    fi
  fi
}
