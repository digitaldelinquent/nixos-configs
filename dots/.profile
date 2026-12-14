# Login environment shared by every shell (zsh sources it from its .zprofile) on
# NixOS and macOS. Interactive shell setup belongs in ~/.config/zsh/.zshrc instead.

# Keep tools' files in the XDG base directories instead of cluttering ~
export XDG_CONFIG_HOME="$HOME/.config"
export XDG_DATA_HOME="$HOME/.local/share"
export XDG_CACHE_HOME="$HOME/.cache"
export XDG_STATE_HOME="$HOME/.local/state"
export CCACHE_CONFIGPATH="$XDG_CONFIG_HOME/ccache.config"
export CCACHE_DIR="$XDG_CACHE_HOME/ccache"
export GTK2_RC_FILES="$XDG_CONFIG_HOME/gtk-2.0/gtkrc"
export DOCKER_CONFIG="$XDG_CONFIG_HOME/docker"
export CARGO_HOME="$XDG_DATA_HOME/cargo"
export RUSTUP_HOME="$XDG_DATA_HOME/rustup"
export GNUPGHOME="$XDG_DATA_HOME/gnupg"
export LESSHISTFILE=-

# PATH entries only for directories that exist, since the hosts differ.
# Homebrew goes first so its tools win over macOS's older system copies.
prepend_to_path_if_dir() { [ -d "$1" ] && PATH="$1:$PATH"; }
append_to_path_if_dir() { [ -d "$1" ] && PATH="$PATH:$1"; }
prepend_to_path_if_dir /opt/homebrew/sbin
prepend_to_path_if_dir /opt/homebrew/bin
append_to_path_if_dir /opt/homebrew/opt/openjdk@17/bin
append_to_path_if_dir "$HOME/.local/bin"
append_to_path_if_dir "$CARGO_HOME/bin"
append_to_path_if_dir "$HOME/.asdf/shims"
unset -f prepend_to_path_if_dir append_to_path_if_dir
export PATH

# Default apps and app settings
export EDITOR="nvim"
export TERMINAL="ghostty"
export BROWSER="brave"
export READER="mupdf"
export QT_QPA_PLATFORMTHEME="qt6ct"
export VBOX_USB=usbfs
