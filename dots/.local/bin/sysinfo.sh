#!/usr/bin/env bash

DATETIME=$(date +"%r %a %d %B")
BATTERY_LEVEL=$(grep "POWER_SUPPLY_CAPACITY=" /sys/class/power_supply/BAT1/uevent | sed "s/POWER_SUPPLY_CAPACITY=//g")
CHARGING_STATUS=$(cat /sys/class/power_supply/BAT1/status)

if [ $CHARGING_STATUS != "Charging" ]; then
    dunstify -a " " -h int:value:"$BATTERY_LEVEL" -h string:hlcolor:"#b18ef9" "$DATETIME" "Battery: $BATTERY_LEVEL%" -t 2000
else
    dunstify -a " " -h int:value:"$BATTERY_LEVEL" -h string:hlcolor:"#b18ef9" "$DATETIME" "Battery: $BATTERY_LEVEL% (Charging...)" -t 2000
fi
