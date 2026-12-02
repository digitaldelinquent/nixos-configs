#!/usr/bin/env bash

DATETIME=$(date +"%r %a %d %B")

# First battery, if any (laptops expose BAT0/BAT1; desktops like the homelab have none)
BATTERY=$(ls -d /sys/class/power_supply/BAT* 2>/dev/null | head -n 1)

if [ -z "$BATTERY" ]; then
    dunstify -a " " "$DATETIME" -t 2000
    exit 0
fi

BATTERY_LEVEL=$(cat "$BATTERY/capacity")
CHARGING_STATUS=$(cat "$BATTERY/status")

if [ "$CHARGING_STATUS" != "Charging" ]; then
    dunstify -a " " -h int:value:"$BATTERY_LEVEL" -h string:hlcolor:"#b18ef9" "$DATETIME" "Battery: $BATTERY_LEVEL%" -t 2000
else
    dunstify -a " " -h int:value:"$BATTERY_LEVEL" -h string:hlcolor:"#b18ef9" "$DATETIME" "Battery: $BATTERY_LEVEL% (Charging...)" -t 2000
fi
