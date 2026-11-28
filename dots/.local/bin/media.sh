#!/usr/bin/env bash

NOTIFY_ID=9993
ACTION=$1

case "$ACTION" in
    play-pause) playerctl play-pause ;;
    stop)       playerctl stop ;;
    prev)       playerctl previous ;;
    next)       playerctl next ;;
esac

STATUS=$(playerctl status 2>/dev/null)

case "$STATUS" in
    Playing) STATUS_ICON="▶" ;;
    Paused)  STATUS_ICON="⏸" ;;
    Stopped)
        dunstify -a "media" -r $NOTIFY_ID -h string:hlcolor:"#b18ef9" -i "media-playback-stop" "Stopped" -t 2000
        exit 0
        ;;
    *) exit 0 ;;
esac

TITLE=$(playerctl metadata title 2>/dev/null)
ARTIST=$(playerctl metadata artist 2>/dev/null)

dunstify -a " " -r $NOTIFY_ID -h string:hlcolor:"#b18ef9" "$STATUS_ICON  $TITLE" "$ARTIST" -t 2000
