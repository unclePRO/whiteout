#!/usr/bin/env bash
# Whiteout installer.
#
#   bash install.sh --dry-run     see what would happen (changes nothing)
#   bash install.sh               install (asks before using sudo)
#   bash install.sh --help        all options
#
# Safe to run again: it only changes what changed, and it saves your own files before replacing them.
# shellcheck disable=SC2034 # some variables are only used by the sourced files
set -Eeuo pipefail

REPO_DIR=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)

declare -A STEP_DESC=()
MODE="" MINIMAL=0 FORCE=0 DEV_MODE=0 UNINSTALL=0
SKIP=() ONLY=()
WORK_DIR=""
INSTALL_HOME=""
PHASE="" # install or uninstall, once real work has started

# shellcheck source=lib/common.sh
source "$REPO_DIR/lib/common.sh"
# shellcheck source=lib/fedora.sh
source "$REPO_DIR/lib/fedora.sh"
# shellcheck source=lib/files.sh
source "$REPO_DIR/lib/files.sh"
# shellcheck source=installer/vars.sh
source "$REPO_DIR/installer/vars.sh"
# shellcheck source=installer/uninstall.sh
source "$REPO_DIR/installer/uninstall.sh"
for _step in "${STEPS[@]}"; do
  [[ -f $REPO_DIR/installer/steps/$_step.sh ]] || die "Missing installer step: installer/steps/$_step.sh"
  # shellcheck source=/dev/null
  source "$REPO_DIR/installer/steps/$_step.sh"
done
unset _step

usage() {
  cat <<USAGE
Whiteout installer

Usage: bash install.sh [options]

  -n, --dry-run      show what would happen; change nothing
  -y, --yes          do not ask questions (answers yes)
      --mode MODE    start in white or black mode (default: keep the current one)
      --minimal      skip the optional packages
      --no-packages  do not install packages (no sudo needed)
      --config-only  only copy files: no packages, desktop settings or browser changes
      --skip LIST    skip steps (comma separated, see below)
      --only LIST    run only these steps (comma separated)
      --dev          run the commands straight from this folder (for development)
      --force        try an unsupported Fedora version
      --uninstall    remove what was installed and restore your files
  -h, --help         show this help

Steps, in the order they run:
USAGE
  local s
  for s in "${STEPS[@]}"; do
    printf '  %-11s %s\n' "$s" "${STEP_DESC[$s]:-}"
  done
}

split_list() { # "a,b" -> sets REPLY_LIST
  REPLY_LIST=()
  IFS=',' read -r -a REPLY_LIST <<< "$1"
}

parse_args() {
  while (( $# )); do
    case $1 in
      -n | --dry-run) DRY_RUN=1 ;;
      -y | --yes) ASSUME_YES=1 ;;
      --mode)
        [[ $# -ge 2 ]] || die "--mode needs white or black"
        MODE=$2
        shift
        ;;
      --mode=*) MODE=${1#*=} ;;
      --minimal) MINIMAL=1 ;;
      --no-packages) SKIP+=(packages) ;;
      --config-only) ONLY=(commands wallpapers fonts config session terminal theme) ;;
      --skip)
        [[ $# -ge 2 ]] || die "--skip needs a list of steps"
        split_list "$2"
        SKIP+=("${REPLY_LIST[@]}")
        shift
        ;;
      --skip=*)
        split_list "${1#*=}"
        SKIP+=("${REPLY_LIST[@]}")
        ;;
      --only)
        [[ $# -ge 2 ]] || die "--only needs a list of steps"
        split_list "$2"
        ONLY+=("${REPLY_LIST[@]}")
        shift
        ;;
      --only=*)
        split_list "${1#*=}"
        ONLY+=("${REPLY_LIST[@]}")
        ;;
      --dev) DEV_MODE=1 ;;
      --force) FORCE=1 ;;
      --uninstall) UNINSTALL=1 ;;
      -h | --help)
        usage
        exit 0
        ;;
      *) die "Unknown option: $1 (try --help)" ;;
    esac
    shift
  done
}

is_step() { # name
  local s
  for s in "${STEPS[@]}"; do
    if [[ $s == "$1" ]]; then
      return 0
    fi
  done
  return 1
}

validate_args() {
  local s
  if [[ -n $MODE && $MODE != white && $MODE != black ]]; then
    die "--mode must be white or black (got: $MODE)"
  fi
  for s in "${SKIP[@]}" "${ONLY[@]}"; do
    is_step "$s" || die "Unknown step: $s (steps: ${STEPS[*]})"
  done
  for s in "${SKIP[@]}"; do
    if [[ $s == preflight ]]; then
      die "The system check (preflight) cannot be skipped."
    fi
  done
}

step_active() { # name
  local s
  for s in "${SKIP[@]}"; do
    if [[ $s == "$1" ]]; then
      return 1
    fi
  done
  if (( ${#ONLY[@]} == 0 )) || [[ $1 == preflight ]]; then
    return 0
  fi
  for s in "${ONLY[@]}"; do
    if [[ $s == "$1" ]]; then
      return 0
    fi
  done
  return 1
}

cleanup() {
  if [[ -n $WORK_DIR && -d $WORK_DIR ]]; then
    rm -rf -- "$WORK_DIR"
  fi
}

on_error() { # line command: an unexpected failure (die messages explain themselves)
  err "Stopped at line $1: $2"
}

on_exit() {
  local code=$?
  cleanup
  if (( code != 0 )) && [[ -n $PHASE ]]; then
    if (( BACKED_UP )); then
      err "Your original files are saved in $(tilde "$BACKUP_DIR")"
    fi
    if [[ $PHASE == install ]]; then
      err "It is safe to run the installer again."
    else
      err "It is safe to run --uninstall again."
    fi
  fi
  exit "$code"
}

main() {
  parse_args "$@"
  validate_args
  if (( DEV_MODE )); then
    INSTALL_HOME=$REPO_DIR
  else
    INSTALL_HOME=$INSTALL_HOME_DEFAULT
  fi
  WORK_DIR=$(mktemp -d)
  trap on_exit EXIT
  trap 'on_error "$LINENO" "$BASH_COMMAND"' ERR

  if (( EUID == 0 )); then
    die "Run this as your normal user, not as root. It asks for sudo only when it installs packages."
  fi

  if (( UNINSTALL )); then
    PHASE=uninstall
    uninstall_run
    return 0
  fi

  say "${C_BOLD}Whiteout installer${C_RESET}"
  say "  repository  $(tilde "$REPO_DIR")"
  if (( DEV_MODE )); then
    say "  commands    run from the repository (dev mode)"
  else
    say "  commands    copied to $(tilde "$INSTALL_HOME")"
  fi
  if (( DRY_RUN )); then
    say "  ${C_YELLOW}dry run: nothing will be changed${C_RESET}"
  fi

  PHASE=install
  local s
  for s in "${STEPS[@]}"; do
    if step_active "$s"; then
      "${s}_run"
    else
      info "skipped: ${STEP_DESC[$s]}"
    fi
  done
}

main "$@"
