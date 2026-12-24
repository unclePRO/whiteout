# shellcheck shell=bash
# shellcheck disable=SC2034,SC2154
# Step: create the wallpaper and screenshot folders and add the default wallpapers.
# This must happen before the first login, or the wallpaper tool would warn that its folder is missing.
# Your own wallpapers are never touched: the defaults are only added to a folder that has no images.

STEP_DESC[wallpapers]="Create ~/Pictures/Wallpapers and ~/Pictures/Screenshots"

wallpapers_has_images() { # folder
  [[ -d $1 ]] && find "$1" -maxdepth 1 -type f \( -iname '*.png' -o -iname '*.jpg' -o -iname '*.jpeg' \
    -o -iname '*.webp' -o -iname '*.jxl' \) -print -quit | grep -q .
}

wallpapers_run() {
  step "Wallpapers and folders"
  local f
  ensure_dir "$WALLPAPER_DIR"
  if wallpapers_has_images "$WALLPAPER_DIR"; then
    ok "kept your wallpapers in $(tilde "$WALLPAPER_DIR")"
  else
    for f in "$REPO_DIR"/wallpapers/*.jpg; do
      if [[ -f $f ]]; then
        install_file "$f" "$WALLPAPER_DIR/$(basename -- "$f")" 0644
      fi
    done
  fi
  ensure_dir "$SCREENSHOT_DIR"
}
