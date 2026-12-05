#!/usr/bin/env bash
# fzf app launcher (bound to Mod+Space): pick any visible .desktop app and run it
# detached, so closing the launcher terminal doesn't take the app down with it.

declare -A desktop_file_by_name

while IFS= read -r desktop_file; do
    name=$(grep "^Name=" "$desktop_file" | head -n1 | cut -d "=" -f2)

    if [ -z "$name" ] || grep -q "^NoDisplay=true" "$desktop_file" 2>/dev/null; then
        continue
    fi

    desktop_file_by_name["$name"]="$desktop_file"
done < <(find ~/.local/share/applications ~/.local/share/applications/dotfiles \
    /etc/profiles/per-user/$(whoami)/share/applications /run/current-system/sw/share/applications \
    /usr/share/applications /var/lib/flatpak/exports/share/applications \
    -name "*.desktop" 2>/dev/null)

selection=$(printf "%s\n" "${!desktop_file_by_name[@]}" | sort | fzf --prompt="Launch: " --border)

if [ -z "$selection" ]; then
    exit 0
fi

desktop_file="${desktop_file_by_name[$selection]}"
exec_line=$(grep "^Exec=" "$desktop_file" | head -n1 | cut -d "=" -f2-)
# Desktop entries use placeholders like %U/%f for files to open; we pass none.
exec_line_without_field_codes=$(echo "$exec_line" | sed "s/%[a-zA-Z]//g")

setsid sh -c "$exec_line_without_field_codes >/dev/null 2>&1 &"
