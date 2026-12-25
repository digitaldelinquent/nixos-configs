#!/usr/bin/env bash
# Zellij's copy_command: puts the selection on the desktop clipboard on Wayland or macOS.

if [ -n "$WAYLAND_DISPLAY" ] && command -v wl-copy >/dev/null 2>&1; then
    exec wl-copy
elif command -v pbcopy >/dev/null 2>&1; then
    exec pbcopy
fi

cat >/dev/null
