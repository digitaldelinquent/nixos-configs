#!/usr/bin/env bash
# (Re)start dunst at niri startup, waiting for any old instance to exit first.

killall -q dunst

while pgrep -u $UID -x dunst >/dev/null; do sleep 1; done

dunst &
