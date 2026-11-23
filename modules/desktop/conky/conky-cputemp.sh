#!/bin/sh

# Prints the CPU temperature in °C. Matches the sensor by driver name, because
# the hwmon numbers can change between boots.

for dir in /sys/class/hwmon/hwmon*; do
  case "$(cat "$dir/name" 2>/dev/null)" in
    coretemp|k10temp|zenpower)
      [ -r "$dir/temp1_input" ] || continue
      read -r milli < "$dir/temp1_input"
      echo "$((milli / 1000))"
      exit 0
      ;;
  esac
done
echo "n/a"