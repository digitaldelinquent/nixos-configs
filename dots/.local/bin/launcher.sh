#!/usr/bin/env bash

# Declare associative array
declare -A apps

# Get desktop applications and populate array
while IFS= read -r desktop_file; do
    # Extract the Name field
    name=$(grep "^Name=" "$desktop_file" | head -n1 | cut -d "=" -f2)
    
    # Skip if no name found or if it's hidden
    if [ -z "$name" ] || grep -q "^NoDisplay=true" "$desktop_file" 2>/dev/null; then
        continue
    fi
    
    # Store in associative array
    apps["$name"]="$desktop_file"
done < <(find ~/.local/share/applications ~/.local/share/applications/dotfiles \
    /etc/profiles/per-user/$(whoami)/share/applications /run/current-system/sw/share/applications \
    /usr/share/applications /var/lib/flatpak/exports/share/applications \
    -name "*.desktop" 2>/dev/null)

# Display only app names in fzf
selection=$(printf "%s\n" "${!apps[@]}" | sort | fzf --prompt="Launch: " --border)

if [ -z "$selection" ]; then
    exit 0
fi

# Get desktop file from array
desktop_file="${apps[$selection]}"

# Extract and clean the Exec line
exec_line=$(grep "^Exec=" "$desktop_file" | head -n1 | cut -d "=" -f2-)

# Remove field codes (%U, %F, %u, %f, etc.)
exec_clean=$(echo "$exec_line" | sed "s/%[a-zA-Z]//g")

# Launch in background, detached from terminal
setsid sh -c "$exec_clean >/dev/null 2>&1 &"
