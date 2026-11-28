#!/usr/bin/env bash

NOTIFY_ID=9991
ACTION=$1

case "$ACTION" in
    raise)    wpctl set-volume @DEFAULT_AUDIO_SINK@ 0.05+ ;;
    lower)    wpctl set-volume @DEFAULT_AUDIO_SINK@ 0.05- ;;
    mute)     wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle ;;
    mic-mute) wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle ;;
esac

if [ "$ACTION" = "mic-mute" ]; then
    if wpctl get-volume @DEFAULT_AUDIO_SOURCE@ | grep -q '\[MUTED\]'; then
        ICON="microphone-sensitivity-muted"
        LABEL="Mic Muted"
    else
        ICON="microphone-sensitivity-high"
        LABEL="Mic Active"
    fi
    dunstify -a "volume" -r $NOTIFY_ID -i "$ICON" "$LABEL" -t 2000
    exit 0
fi

VOL=$(wpctl get-volume @DEFAULT_AUDIO_SINK@ | awk '{printf "%d", $2 * 100}')

if wpctl get-volume @DEFAULT_AUDIO_SINK@ | grep -q '\[MUTED\]'; then
    LABEL="Muted"
else
    LABEL="Volume"
fi

dunstify -a " " -r $NOTIFY_ID -h int:value:"$VOL" -h string:hlcolor:"#b18ef9" "$LABEL" "$VOL%" -t 2000
