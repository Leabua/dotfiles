#!/usr/bin/env bash
# weather and battery for hyprlock, printed as one pango line so the pair stays centred whatever its width.
# usage: lock-status.sh <accent hex>
accent="#${1:-86d4ea}"
glyph() { printf '<span font_family="Maple Mono NF">%b</span>' "\U000$1"; }
parts=()

# ----- weather: read from a cache, so locking never waits on the network. Refreshed behind the scenes every
# 15 minutes, retried every 2 while offline, and left out once it's over 3 hours old -----
cache="$HOME/.cache/hypr/weather" # "Partly cloudy|+12°C"
fresh() { [ -n "$(find "$1" -mmin "-$2" 2>/dev/null)" ]; }
if ! fresh "$cache" 15 && ! fresh "$cache.tried" 2; then
  touch "$cache.tried"
  (
    w=$(curl -sf --max-time 6 'wttr.in/?format=%C|%t') && [[ $w == *'|'*°* ]] && printf '%s' "$w" >"$cache.new" && mv "$cache.new" "$cache"
  ) >/dev/null 2>&1 &
fi
if fresh "$cache" 180; then
  IFS='|' read -r sky temp <"$cache"
  hour=$(date +%-H)
  case "${sky,,}" in
  *thunder* | *storm*) icon=f0593 ;;
  *snow* | *sleet* | *blizzard* | *ice*) icon=f0598 ;;
  *rain* | *drizzle* | *shower*) icon=f0597 ;;
  *fog* | *mist* | *haze* | *overcast*) icon=f0591 ;;
  *partly*) icon=f0595 ;;
  *clear* | *sunny*) ((hour >= 6 && hour < 19)) && icon=f0599 || icon=f0594 ;;
  *) icon=f0590 ;;
  esac
  parts+=("$(glyph $icon)   ${temp#+}")
fi

# ----- battery: tinted like the bar -> green charging past 80, amber at 20, red at 10, otherwise the accent -----
for bat in /sys/class/power_supply/BAT*; do
  [ -r "$bat/capacity" ] || continue
  level=$(<"$bat/capacity")
  tint=$accent
  if [ "$(<"$bat/status")" = Charging ]; then
    icon=f0084
    ((level >= 80)) && tint="#4fce74"
  else
    step=$((level / 10))
    case $step in
    0) icon=f008e ;;
    10) icon=f0079 ;;
    *) icon=$(printf %x $((0xf007a + step - 1))) ;;
    esac
    ((level <= 20)) && tint="#e5b96c"
    ((level <= 10)) && tint="#fb605c"
  fi
  parts+=("<span foreground=\"$tint\">$(glyph "$icon") $level%</span>")
  break
done

printf '<span font_weight="600">%s</span>\n' "${parts[0]}${parts[1]:+    ${parts[1]}}"
