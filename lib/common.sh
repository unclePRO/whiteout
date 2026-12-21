# shellcheck shell=bash
# Whiteout installer: shared helpers (messages, dry-run, questions).
# Source this file; do not run it.

if [[ -t 1 && -z ${NO_COLOR:-} ]]; then
  C_RESET=$'\033[0m' C_BOLD=$'\033[1m' C_DIM=$'\033[2m'
  C_RED=$'\033[31m' C_GREEN=$'\033[32m' C_YELLOW=$'\033[33m' C_CYAN=$'\033[36m'
else
  C_RESET='' C_BOLD='' C_DIM='' C_RED='' C_GREEN='' C_YELLOW='' C_CYAN=''
fi

DRY_RUN=${DRY_RUN:-0}
ASSUME_YES=${ASSUME_YES:-0}

say()   { printf '%s\n' "$*"; }
step()  { printf '\n%s==>%s %s%s%s\n' "$C_CYAN" "$C_RESET" "$C_BOLD" "$*" "$C_RESET"; }
ok()    { printf '  %sok%s     %s\n' "$C_GREEN" "$C_RESET" "$*"; }
info()  { printf '  %s..%s     %s\n' "$C_DIM" "$C_RESET" "$*"; }
would() { printf '  %s--%s     would %s\n' "$C_DIM" "$C_RESET" "$*"; }
warn()  { printf '  %s!!%s     %s\n' "$C_YELLOW" "$C_RESET" "$*" >&2; }
err()   { printf '  %sxx%s     %s\n' "$C_RED" "$C_RESET" "$*" >&2; }
die()   { err "$*"; exit 1; }

have() { command -v "$1" >/dev/null 2>&1; }

# Show a path with ~ instead of the home folder.
tilde() {
  if [[ $1 == "$HOME"* ]]; then
    printf '~%s' "${1#"$HOME"}"
  else
    printf '%s' "$1"
  fi
}

# Run a command, or only print it during --dry-run.
run() {
  if (( DRY_RUN )); then
    would "run: $*"
    return 0
  fi
  "$@"
}

# Ask a yes/no question. --yes and --dry-run answer yes for you.
# A second argument "y" makes yes the default (Enter = yes).
confirm() { # question [y]
  local q=$1 def=${2:-n} hint reply=""
  if (( ASSUME_YES || DRY_RUN )); then
    return 0
  fi
  [[ -t 0 ]] || die "I need to ask: \"$q\" but there is no terminal. Run again with --yes."
  if [[ $def == y ]]; then hint='[Y/n]'; else hint='[y/N]'; fi
  read -r -p "  ?      $q $hint " reply || reply=""
  reply=${reply,,}
  if [[ -z $reply ]]; then reply=$def; fi
  [[ $reply == y || $reply == yes ]]
}
