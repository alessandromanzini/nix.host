#!/bin/sh

# conky-containers.sh: CONTAINERS header plus one line per running container.

list=$(@docker@ ps --format '{{.Names}}|{{.Status}}' 2>/dev/null) || list=''
count=$(printf '%s' "$list" | grep -c .)

printf '${font @font@:bold:size=9}${color1}CONTAINERS${font}${color}${alignr}${font1}%s${font} running\n' "$count"

[ "$count" -gt 0 ] || { printf '${voffset 2}${color2}none${color}\n'; exit 0; }

printf '%s\n' "$list" | while IFS='|' read -r name status; do
  case $status in
    *unhealthy*) c='${color6}' ;;
    *healthy*)   c='${color4}' ;;
    *)           c='${color2}' ;;
  esac
  status=${status#Up }       # "Up 3 hours (healthy)" -> "3 hours (healthy)"
  status=${status% (*)}      # -> "3 hours"
  printf '${voffset 2}%s${alignr}%s${font1}%s${font}${color}\n' "$name" "$c" "$status"
done