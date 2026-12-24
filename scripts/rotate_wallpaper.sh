#!/usr/bin/env bash
WALLPAPER_DIR="$HOME/Wallpapers"
STATE_FILE="$HOME/.cache/awww_current_wallpaper"

# one change at a time: pressing the key twice used to run two of these at once, and the slower one could finish
# last and leave the previous wallpaper's colours behind
exec 9>"${XDG_RUNTIME_DIR:-/tmp}/rotate_wallpaper.lock"
flock 9

shopt -s nullglob
PICS=("$WALLPAPER_DIR"/*.{jpg,jpeg,png,gif})

if [ ${#PICS[@]} -eq 0 ]; then
  notify-send "Wallpaper" "No wallpapers found in $WALLPAPER_DIR"
  exit 1
fi

# Only (re)start the daemon if it isn't already running
if ! pgrep -x awww-daemon &>/dev/null; then
  awww-daemon &>/dev/null 9>&- & # it outlives this script, so it mustn't hold the lock
  disown
  sleep 0.5
fi

# Read current wallpaper from state file
CURRENT_WALLPAPER=""
[ -f "$STATE_FILE" ] && read -r CURRENT_WALLPAPER <"$STATE_FILE"

# Find index of current wallpaper
INDEX=-1
for i in "${!PICS[@]}"; do
  if [[ "${PICS[$i]}" == "$CURRENT_WALLPAPER" ]]; then
    INDEX=$i
    break
  fi
done

# Next wallpaper
NEXT_INDEX=$(((INDEX + 1) % ${#PICS[@]}))
NEXT_WALLPAPER="${PICS[$NEXT_INDEX]}"

# Set wallpaper via awww — no -o/--outputs flag means it targets ALL active
# monitors by default, which is what fixes the single-monitor problem.
if ! awww img "$NEXT_WALLPAPER" --transition-type fade --transition-duration 1; then
  notify-send "Wallpaper" "Failed to set wallpaper via awww"
  exit 1
fi

# Persist current wallpaper to state file
echo "$NEXT_WALLPAPER" >"$STATE_FILE"

# Recolour the shell, window borders and hyprlock, which takes its wallpaper from here too
matugen image "$NEXT_WALLPAPER"

# Re-read the freshly generated border-colors.lua into the live window borders.
# (quickshell + hyprlock pick up their colours on their own; only hyprland's config
# needs a reload to swap the matugen border gradient.)
hyprctl reload >/dev/null 2>&1

notify-send "Wallpaper Updated" "$(basename "$NEXT_WALLPAPER")"
