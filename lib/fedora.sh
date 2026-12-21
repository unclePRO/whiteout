# shellcheck shell=bash
# shellcheck disable=SC2034,SC2154
# Whiteout installer: Fedora, dnf and COPR helpers.
# Needs lib/common.sh and the variables from installer/vars.sh.

os_field() { # NAME -> value from os-release (quotes removed)
  awk -F= -v k="$1" '$1 == k { v = $2; gsub(/^"|"$/, "", v); print v; exit }' "$OS_RELEASE_FILE" 2>/dev/null
}

cpu_arch() {
  case $(uname -m) in
    x86_64) echo x86_64 ;;
    aarch64 | arm64) echo aarch64 ;;
    *) echo unsupported ;;
  esac
}

fedora_supported() { # version
  local v
  for v in "${SUPPORTED_FEDORA[@]}"; do
    [[ $v == "$1" ]] && return 0
  done
  return 1
}

# Package names from a list file (first word of every non-comment line).
list_packages() {
  tr -d '\r' < "$1" | awk '!/^[[:space:]]*(#|$)/ { print $1 }'
}

# Is this package installed, under its own name or as something another package provides?
pkg_installed() {
  rpm -q --quiet "$1" 2>/dev/null || rpm -q --quiet --whatprovides "$1" 2>/dev/null
}

# The commands a package line promises (the words after the package name).
list_commands() { # list-file package
  tr -d '\r' < "$1" | awk -v p="$2" '!/^[[:space:]]*(#|$)/ && $1 == p { for (i = 2; i <= NF; i++) print $i }'
}

# Is this package's job already done? Either it is installed, or every command it is there for
# already works because a differently named package supplies it (for example a COPR build of playerctl
# called 5mdt-playerctl, which Fedora's playerctl would refuse to install next to).
pkg_satisfied() { # list-file package
  local c n=0
  if pkg_installed "$2"; then
    return 0
  fi
  while IFS= read -r c; do
    n=$((n + 1))
    have "$c" || return 1
  done < <(list_commands "$1" "$2")
  [[ $n -gt 0 ]]
}

# Is the COPR repo file present and switched on?
copr_enabled() {
  local f
  for f in "$REPOS_DIR"/_copr*"${COPR_OWNER}"*"${COPR_PROJECT}"*.repo; do
    if [[ -f $f ]] && grep -qs '^enabled=1' "$f"; then
      return 0
    fi
  done
  return 1
}

# Does the COPR project publish builds for this Fedora release and CPU?
# Returns 0 = yes, 1 = no, 2 = could not find out (offline, API change).
copr_has_chroot() { # chroot-name
  local json
  json=$(curl -fsSL --max-time 20 \
    "https://copr.fedorainfracloud.org/api_3/project/?ownername=${COPR_OWNER}&projectname=${COPR_PROJECT}") || return 2
  printf '%s' "$json" | python3 -c '
import json, sys
try:
    repos = json.load(sys.stdin).get("chroot_repos")
except ValueError:
    sys.exit(2)
if not isinstance(repos, dict):
    sys.exit(2)
sys.exit(0 if sys.argv[1] in repos else 1)
' "$1"
}
