#!/usr/bin/env bash

NOTIFY_ID=9992
ACTION=$1

case "$ACTION" in
    up)   brightnessctl s 5%+ >/dev/null ;;
    down) brightnessctl s 5%- >/dev/null ;;
esac

BRIGHTNESS=$(( $(brightnessctl get) * 100 / $(brightnessctl max) ))

dunstify -a " " -r $NOTIFY_ID -h int:value:"$BRIGHTNESS" -h string:hlcolor:"#b18ef9" "Brightness" "$BRIGHTNESS%" -t 2000
