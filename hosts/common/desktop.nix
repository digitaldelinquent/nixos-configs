# Graphical session shared by every host: niri on Wayland with PipeWire audio.
# The user-level config (niri, ghostty, dunst, ...) comes from home/default.nix;
# this module only provides what has to exist at the system level. The login
# screen (SDDM + theme) is in ./sddm.nix.
{ pkgs, ... }:

{
    # Enable hardware acceleration
    hardware.graphics.enable = true;

    # rtkit is optional but recommended for PipeWire
    security.rtkit.enable = true;

    programs = {
        # Enable Niri
        niri.enable = true;

        # Enable XWayland
        xwayland.enable = true;
    };

    services = {
        # Disable PulseAudio
        pulseaudio.enable = false;

        # Audio, so the volume keybinds in the niri config work
        pipewire = {
            enable = true;
            alsa.enable = true;
            alsa.support32Bit = true;
            pulse.enable = true;
        };
    };

    # Tools the niri config and helper scripts call
    environment.systemPackages = with pkgs; [
        niri # Scrollable-tiling Wayland compositor
        dunst # Notification daemon
        swaybg # Wallpaper setter for wayland
        swayidle # Idle management daemon for wayland
        swaylock # Screen locker for wayland
        xwayland-satellite # Xwayland integration for non-X compositors
        wl-clipboard # CLI clipboard tool for wayland
        brightnessctl # CLI tool to configure brightness of the screen
        wireplumber # PipeWire session manager (wpctl, used by volume.sh)
        playerctl # CLI tool to control media
        wiremix # TUI audio mixer (per-app volume, device selection)
    ];

    # Install fonts
    fonts.packages = with pkgs; [
        jetbrains-mono
        noto-fonts
        noto-fonts-cjk-sans
        noto-fonts-color-emoji
    ];
}
