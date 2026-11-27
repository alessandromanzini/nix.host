#!/bin/sh

# conky-containers.sh: CONTAINERS header plus one line per running container.
# $1: the spacing between rows in px, from the panel's scale.

gap=${1:-2}

list=$(@docker@ ps --format '{{.Names}}|{{.Status}}' 2>/dev/null) || list=''
count=$(printf '%s' "$list" | grep -c .)

printf '${font2}${color1}CONTAINERS${font}${color}${alignr}${font1}%s${font} running\n' "$count"

[ "$count" -gt 0 ] || { printf '${voffset %s}${color2}none${color}\n' "$gap"; exit 0; }

printf '%s\n' "$list" | while IFS='|' read -r name status; do
  case $status in
    *unhealthy*) c='${color6}' ;;
    *healthy*)   c='${color4}' ;;
    *)           c='${color2}' ;;
  esac
  status=${status#Up }       # "Up 3 hours (healthy)" -> "3 hours (healthy)"
  status=${status% (*)}      # -> "3 hours"
  printf '${voffset %s}%s${alignr}%s${font1}%s${font}${color}\n' "$gap" "$name" "$c" "$status"
done