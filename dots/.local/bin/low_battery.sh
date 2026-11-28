#!/usr/bin/env bash

BATTERY_LEVEL=$(cat /sys/class/power_supply/BAT1/capacity)
CHARGING_STATUS=$(cat /sys/class/power_supply/BAT1/status)

if [ $BATTERY_LEVEL -le 15 ] && [ $CHARGING_STATUS != "Charging" ]; then
    dunstify -a "Low Battery" "LOW BATTERY" "Battery charge is low ($BATTERY_LEVEL%)"
fi
